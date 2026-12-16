#!/usr/bin/env python3
"""Every 2 s, print the top apps by CPU and by memory as one JSON line.

Processes are grouped by app, so a browser's 40 processes count once. Memory is resident minus shared,
which avoids counting shared libraries once per process."""
import json, os, re, sys, time

TICK, CORES, PAGE = os.sysconf("SC_CLK_TCK"), os.cpu_count(), os.sysconf("SC_PAGE_SIZE")
BOOT = next(int(l.split()[1]) for l in open("/proc/stat") if l.startswith("btime"))
RUNTIMES = re.compile(r"^(python|node|electron|bash|sh|zsh|fish|dash|perl|ruby|java|bun|deno)[\d.]*$")
names = {}  # (pid, start) -> app name


def app_name(pid, comm):
    try:
        exe = os.path.basename(os.readlink(f"/proc/{pid}/exe").removesuffix(" (deleted)"))
    except OSError:
        return comm  # another user's process
    if RUNTIMES.match(exe):  # name the script or app it runs, not the interpreter
        with open(f"/proc/{pid}/cmdline", "rb") as f:
            args = f.read().decode(errors="replace").split("\0")[1:]
        target = next((a for a in args if "/" in a and not a.startswith("-")), "")
        if target.endswith(".asar"):
            return os.path.basename(os.path.dirname(target))
        return os.path.splitext(os.path.basename(target))[0] or exe
    return re.sub(r"[-.]bin$", "", exe)


def scan():
    procs = {}
    for pid in filter(str.isdigit, os.listdir("/proc")):
        try:
            with open(f"/proc/{pid}/stat") as f:
                head, rest = f.read().rsplit(")", 1)
            with open(f"/proc/{pid}/statm") as f:
                mem = f.read().split()
            f = rest.split()
            key = (int(pid), int(f[19]))
            if key not in names:
                names[key] = app_name(pid, head.split("(", 1)[1])
            procs[key] = (int(f[1]), int(f[11]) + int(f[12]), (int(mem[1]) - int(mem[2])) * PAGE, os.stat(f"/proc/{pid}").st_uid)
        except (OSError, IndexError):
            continue  # exited while we were reading it
    for key in names.keys() - procs.keys():
        del names[key]
    return procs


def report(old, new, seconds):
    groups = {}
    for key, (ppid, ticks, mem, uid) in new.items():
        g = groups.setdefault(names[key], {"name": names[key], "cpu": 0, "mem": 0, "count": 0, "keys": []})
        g["cpu"] += max(0, ticks - old.get(key, (0, ticks))[1]) / TICK / seconds / CORES
        g["mem"] += mem
        g["count"] += 1
        g["keys"].append(key)

    def finish(g):
        pid, start = min(g["keys"], key=lambda k: k[1])  # the app's first process is its main one
        return {**{k: g[k] for k in ("name", "cpu", "mem", "count")}, "pid": pid, "start": start,
                "uid": new[(pid, start)][3], "mine": new[(pid, start)][3] == os.getuid(), "since": BOOT + start / TICK}

    real = [g for g in groups.values() if g["mem"] > 0]  # drops kernel threads
    return {by: [finish(g) for g in sorted(real, key=lambda g: -g[by])[:4]] for by in ("cpu", "mem")}


if __name__ == "__main__":
    if sys.argv[1:] == ["--test"]:
        names.update({(10, 5): "a", (11, 9): "a", (12, 1): "b"})
        out = report({(10, 5): (1, 0, 0, 0)}, {(10, 5): (1, TICK * CORES, 100, 7), (11, 9): (10, 50, 50, 7), (12, 1): (1, 0, 500, 7)}, 2)
        assert [g["name"] for g in out["cpu"]] == ["a", "b"] and out["cpu"][0]["cpu"] == 0.5, out
        assert out["mem"][0]["name"] == "b" and out["mem"][1]["pid"] == 10 and out["mem"][1]["count"] == 2, out
        sys.exit(print("ok"))
    old, at, wait = scan(), time.monotonic(), 0.4  # a short first interval, so numbers show at once
    while True:
        time.sleep(wait)
        new, now = scan(), time.monotonic()
        print(json.dumps(report(old, new, now - at)), flush=True)
        old, at, wait = new, now, 2
