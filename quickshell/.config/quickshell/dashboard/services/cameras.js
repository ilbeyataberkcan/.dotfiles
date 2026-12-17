// Pure helpers for PhoneCam.qml, kept apart so they can be checked outside Quickshell (cameras.test.mjs).

// `scrcpy --list-camera-sizes` output -> [{ id, facing, sizes: ["1920x1080", …], fps: [30, …], zoom: [min, max] }].
// High-speed sizes are skipped: they need --camera-high-speed and fixed frame rates.
function parse(text) {
    const out = []
    let cam = null, highSpeed = false
    for (const line of text.split("\n")) {
        const head = line.match(/--camera-id=([\w.:-]+)\s+\((\w+), (\d+)x(\d+)/)
        if (head) {
            const fps = line.match(/fps=\[([^\]]*)\]/), zoom = line.match(/zoom-range=\[?([\d.]+)\D+([\d.]+)/)
            cam = { id: head[1], facing: head[2], sizes: [],
                    fps: fps ? fps[1].split(",").map(Number).filter(n => n > 0) : [],
                    zoom: zoom ? [parseFloat(zoom[1]), parseFloat(zoom[2])] : [] }
            highSpeed = false
            out.push(cam)
        } else if (cam && /High speed/.test(line)) {
            highSpeed = true
        } else if (cam && !highSpeed) {
            const size = line.match(/^\s+- (\d+x\d+)\s*$/)
            if (size) cam.sizes.push(size[1])
        }
    }
    return out
}

// Saved settings -> scrcpy arguments. Values come from the state file, so each one is checked before use.
function args(s) {
    const a = []
    if (/^[\w.:-]+$/.test(s.id || "")) a.push("--camera-id=" + s.id)
    if (/^\d+x\d+$/.test(s.size || "")) a.push("--camera-size=" + s.size)
    if (s.fps > 0) a.push("--camera-fps=" + Math.round(s.fps))
    if (s.zoom > 0 && s.zoom !== 1) a.push("--camera-zoom=" + Number(s.zoom).toFixed(2))
    if (s.torch) a.push("--camera-torch")
    const turn = [0, 90, 180, 270].includes(s.rotation) ? s.rotation : 0
    if (s.mirror || turn) a.push("--capture-orientation=" + (s.mirror ? "flip" : "") + turn)
    if (s.bitrate > 0) a.push("--video-bit-rate=" + Math.round(s.bitrate) + "M")
    return a
}

// The sizes worth offering: the usual video ones the camera has, else its first few.
function sizes(cam) {
    const usual = ["3840x2160", "2560x1440", "1920x1080", "1280x720"].filter(s => cam.sizes.includes(s))
    return usual.length ? usual : cam.sizes.slice(0, 4)
}
function sizeLabel(size) {
    const [w, h] = size.split("x").map(Number)
    return w === 3840 && h === 2160 ? "4K" : Math.abs(w / h - 16 / 9) < 0.01 ? h + "p" : size.replace("x", "×")
}
// "Back", "Front", and "Back 2" when a phone has two of a kind.
function cameraLabel(cams, cam) {
    const same = cams.filter(c => c.facing === cam.facing)
    const name = cam.facing.charAt(0).toUpperCase() + cam.facing.slice(1)
    return same.length > 1 ? name + " " + (same.indexOf(cam) + 1) : name
}
function zooms(cam) {
    if (cam.zoom.length !== 2) return []
    const [lo, hi] = cam.zoom
    return [lo < 1 ? lo : null, 1, 2, 4].filter(z => z !== null && z >= lo && z <= hi)
}
