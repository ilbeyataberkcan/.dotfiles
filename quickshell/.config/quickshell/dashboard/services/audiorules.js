// Pure rule matching for Audio.qml, kept apart so it can be checked outside Quickshell (audiorules.test.mjs).
// rule:   { app, keys, icon, part?, input, target }   part: narrows the rule to some of the app's streams
// stream: { input, names, name, url }                 names: who is playing, name + url: what is playing

function bare(url) { return (url || "").trim().toLowerCase().replace(/^[a-z][a-z\d+.-]*:\/\//, "").replace(/^www\./, "").replace(/\/+$/, "") }

// "youtube.com" covers its pages and subdomains, "youtube.com/shorts" only what is below that path.
function inSite(url, site) {
    if (!/^[^\s\/]+\.[^\s\/]+(\/\S*)?$/.test(site)) return false
    const at = url.indexOf(site)
    return (at === 0 || (at > 0 && url[at - 1] === "." && !/[\/?#]/.test(url.slice(0, at)))) && /^([\/?#:]|$)/.test(url.slice(at + site.length))
}
function partMatches(part, stream) { return (stream.name || "").toLowerCase().includes(part.trim().toLowerCase()) || inSite(bare(stream.url), bare(part)) }

// The rule that decides a stream, or null. The narrowest wins: the longest matching part, then the app's own rule.
function find(rules, stream, sameApp) {
    const depth = r => bare(r.part).length
    return rules.filter(r => r.input === stream.input && r.keys.some(k => stream.names.some(n => sameApp(k, n))) && (!r.part || partMatches(r.part, stream)))
        .sort((a, b) => depth(b) - depth(a))[0] ?? null
}

// Rules are JSON copies, so they are told apart by what they match, never by object identity.
function same(a, b) { return a.input === b.input && a.app === b.app && bare(a.part) === bare(b.part) }
// Adds a rule, or replaces the one for the same streams in place.
function put(rules, rule) { return rules.some(r => same(r, rule)) ? rules.map(r => same(r, rule) ? rule : r) : rules.concat([rule]) }
function drop(rules, rule) { return rules.filter(r => !same(r, rule)) }
