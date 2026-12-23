// node services/audiorules.test.mjs
import { readFileSync } from "node:fs"
import assert from "node:assert/strict"

const src = readFileSync(new URL("./audiorules.js", import.meta.url), "utf8")
const { find, put, drop } = new Function(src + "; return { find, put, drop }")()
const eq = (a, b) => a.toLowerCase() === b.toLowerCase()

const app = { app: "Zen Browser", keys: ["zen"], input: false, target: "Multimedia" }
const site = { ...app, part: "https://www.youtube.com/", target: "Main" }
const shorts = { ...app, part: "youtube.com/shorts", target: "Voice" }
const title = { ...app, part: "WhatsApp", target: "Voice" }
const mic = { ...app, input: true, target: "Mic" }
const rules = [app, site, shorts, title, mic]
const hit = (name, url, more) => find(rules, { input: false, names: ["Zen"], name, url, ...more }, eq)

assert.equal(hit("a - YouTube", "https://www.youtube.com/watch?v=1"), site)
assert.equal(hit("a", "https://music.youtube.com/x"), site)
assert.equal(hit("a", "https://www.youtube.com/shorts/1"), shorts) // deeper wins
assert.equal(hit("(3) WhatsApp", ""), title)
assert.equal(hit("a", "https://notyoutube.com/"), app)
assert.equal(hit("a", "https://youtube.com.evil.net/"), app)
assert.equal(hit("a", "https://x.net/?u=.youtube.com"), app)
assert.equal(hit("a", "https://x.net/"), app) // no rule of its own: the app's
assert.equal(hit("a", "", { input: true }), mic)
assert.equal(hit("a", "", { names: ["mpv"] }), null) // the caller's fallback

// The state file hands out copies: editing one replaces it, removing one removes it.
const copy = r => JSON.parse(JSON.stringify(r))
const edited = put(copy(rules), { ...copy(site), target: "Other" })
assert.equal(edited.length, rules.length)
assert.equal(edited[1].target, "Other")
assert.deepEqual(drop(copy(rules), copy(app)), copy([site, shorts, title, mic]))
console.log("ok")
