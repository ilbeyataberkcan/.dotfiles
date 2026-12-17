// node services/cameras.test.mjs
import { readFileSync } from "node:fs"
import assert from "node:assert/strict"

const src = readFileSync(new URL("./cameras.js", import.meta.url), "utf8")
const { parse, args, sizes, sizeLabel, cameraLabel, zooms } = new Function(src + "; return { parse, args, sizes, sizeLabel, cameraLabel, zooms }")()

// Shape of scrcpy 5's LogUtils output.
const listing = `[server] INFO: List of cameras:
    --camera-id=0    (back, 4000x3000, fps=[15, 24, 30, 60], zoom-range=[1.00, 10.00])
        - 4000x3000
        - 3840x2160
        - 1920x1080
        - 1280x720
      High speed capture (--camera-high-speed):
        - 1920x1080 (fps=[120, 240])
    --camera-id=1    (front, 3264x2448, fps=[15, 30])
        - 3264x2448
        - 1920x1440
    --camera-id=2    (back, 4000x3000, fps=[30], zoom-range=[0.60, 1.00])
        - 1920x1080`

const cams = parse(listing)
assert.equal(cams.length, 3)
assert.deepEqual(cams[0], { id: "0", facing: "back", sizes: ["4000x3000", "3840x2160", "1920x1080", "1280x720"], fps: [15, 24, 30, 60], zoom: [1, 10] })
assert.deepEqual(cams[1].zoom, [])
assert.deepEqual(sizes(cams[0]), ["3840x2160", "1920x1080", "1280x720"])
assert.deepEqual(sizes(cams[1]), ["3264x2448", "1920x1440"])
assert.equal(sizeLabel("3840x2160"), "4K")
assert.equal(sizeLabel("1920x1080"), "1080p")
assert.equal(sizeLabel("1920x1440"), "1920×1440")
assert.deepEqual(cams.map(c => cameraLabel(cams, c)), ["Back 1", "Front", "Back 2"])
assert.deepEqual(zooms(cams[0]), [1, 2, 4])
assert.deepEqual(zooms(cams[2]), [0.6, 1])
assert.deepEqual(parse("No phone found"), [])

assert.deepEqual(args({ id: "", size: "1920x1080", fps: 0, zoom: 1, torch: false, mirror: false, rotation: 0, bitrate: 8 }),
    ["--camera-size=1920x1080", "--video-bit-rate=8M"])
assert.deepEqual(args({ id: "1", size: "1280x720", fps: 60, zoom: 2, torch: true, mirror: true, rotation: 90, bitrate: 16 }),
    ["--camera-id=1", "--camera-size=1280x720", "--camera-fps=60", "--camera-zoom=2.00", "--camera-torch", "--capture-orientation=flip90", "--video-bit-rate=16M"])
// A tampered state file can't smuggle in other options.
assert.deepEqual(args({ id: "0 --record=/tmp/x", size: "big", rotation: 45, bitrate: 0 }), [])
console.log("cameras.js: all checks passed")
