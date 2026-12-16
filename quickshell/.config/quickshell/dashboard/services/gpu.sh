#!/bin/sh
# One line per second: "gpu <util%> <temp C> <clock MHz> <vram used MiB> <vram total MiB> <name>".
# Prints "hybrid" first on laptops whose NVIDIA GPU may power down, so the caller polls only while the
# dashboard is open, and "off" instead of waking a sleeping GPU.
nv=
for d in /sys/bus/pci/devices/*; do
    [ "$(cat "$d/vendor")" = 0x10de ] && case "$(cat "$d/class")" in 0x03*) nv=$d; break ;; esac
done
query() { nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,clocks.gr,memory.used,memory.total,name --format=csv,noheader,nounits "$@"; }
if [ -n "$nv" ] && command -v nvidia-smi >/dev/null; then
    if [ "$(cat "$nv/power/control" 2>/dev/null)" = auto ]; then
        echo hybrid
        while :; do
            if [ "$(cat "$nv/power/runtime_status")" = suspended ]; then echo off; else query | head -n1 | sed 's/^/gpu /; s/,//g'; fi
            sleep 2
        done
    fi
    exec nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,clocks.gr,memory.used,memory.total,name --format=csv,noheader,nounits -i 0 -lms 1000
fi
for d in /sys/class/drm/card[0-9]*/device; do
    [ -r "$d/gpu_busy_percent" ] || continue
    h=$(echo "$d"/hwmon/hwmon*)
    while :; do
        echo "gpu $(cat "$d/gpu_busy_percent") $(($(cat "$h/temp1_input") / 1000)) $(($(cat "$h/freq1_input" 2>/dev/null || echo 0) / 1000000)) $(($(cat "$d/mem_info_vram_used") >> 20)) $(($(cat "$d/mem_info_vram_total") >> 20)) AMD Radeon"
        sleep 1
    done
done
echo none
