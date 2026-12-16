# Learnings ledger

The skill's self-improvement record. Each entry: the lesson (`## L<N> — <title>`), why it bit
(**Bit us:**), and how the skill encodes/enforces it (**Encode:**). Stage 9 (`learn/SKILL.md`) appends
here via `scripts/learn/append-learning.ts`; the L-numbers are cited across every sub-skill.
## L1 — A theme is not a palette
**Bit us:** `ThemeSeed` carries color + fonts + mode only; `generateTheme()` hardcodes
radius/shadow/motion/spacing/scale to Synapsys defaults (`oklch.ts:56–91`, `:698–705`). Color
looked themed, so nobody noticed corners/shadows/motion/rhythm were a different brand.
**Encode:** the interview must elicit geometry (corner character), elevation (flat↔lofted),
motion (punch↔soft, ceiling), spatial rhythm (base unit), and type rhythm — and the token
contract must let a brand express them, with neutral defaults, not constants.

## L2 — Intent that isn't a token must become an explicit, enforced artifact
**Bit us:** red-budget ≤8%, 90% neutral ink, uppercase-condensed display, tabular-nums,
octagon/chain-link motifs, hairline treatment, 100vh rhythm — all lived in DS prose +
mockup CSS, ingested nowhere. **Encode:** the skill writes a human-authored context file
(à la `.impeccable.md`) capturing usage policies + motif inventory + voice, and an
audit/normalize step that *checks* against them on every component/screen.

## L3 — Components must reach for the intent primitives, or a correct theme never shows
**Bit us:** tmmaf correctly emits `--font-display: Barlow Condensed`, but **0** components use
`font-display`; `uppercase` in 2, `tabular-nums` in 1, sharp radii in 7 vs round in 35. The
seeded identity was dead on arrival. **Encode:** component conventions + a lint/index that
verifies primitives (display face, tabular-nums, sharp radius, uppercase/tracking,
sharp easing, hairline) are actually applied where the design system says they must be.

## L4 — Algorithmic ramp-from-one-hex is lossy vs a curated ramp
**Bit us:** the red ramp derived from `#d81e0b` came out non-monotonic in chroma
(400:0.219 / 500:0.188 / 600:0.249) and muted at the anchor. **Encode:** color utilities
(Hex→OKLCH + ramp derivation) must preserve monotonic chroma and let the brand anchor a
curated ramp; flag non-monotonic output.

## L5 — Patch vs systematic; never patch a brand into a neutral package
**Bit us (almost):** the naive fix "make cve-design-system red+Barlow" would break Synapsys
and violate `INDUSTRY-NEUTRALITY-AUDIT`. **Encode:** placement rule — brand specifics go in
host theme/overrides; the neutral package gains *capability*, never *brand*. The skill must
classify every change as widen-neutral-contract vs host-brand-override.

## L6 — The handoff must own the mockup→implementation translation seam
**Bit us:** the impl brief said "design system not under review, use as-is" and parked "how
Claude Design screen outputs cross into runnable trees" as an open question. The one place
interpretation had to happen was named and skipped. **Encode:** the skill defines the
translation procedure (mockup composition → token-bound component recomposition) as a
first-class step, not an afterthought.

## L7 — Diagnose from ground truth (emitted output), not package defaults
**Bit us (almost):** both survey passes compared the package *default* theme to TMMAF and
concluded "wrong brand," missing that the host re-themed correctly. Reading
`theme.generated.css` (the resolved output) corrected it. **Encode:** any audit step resolves
and inspects the *emitted* theme/render, never just the library defaults.

## L8 — Silent token failures: components reference tokens that don't exist
**Bit us:** `text-status-error-fg` is used 36× across the host, but `--color-status-error-fg`
exists in neither preset.css nor the generated theme → it silently falls back to inherited
graphite, so the brand-red required-marker just vanishes. Same shape: `--shadow-brand` is
referenced in intent but has no token, so every CTA degrades to a dark `shadow-sm`.
**Encode:** a token-reference audit — every `var(--…)` / Tailwind token utility a component
uses MUST resolve to a defined token; unresolved references are a hard lint failure, not a
visual surprise.

## L9 — Seed and codegen must move together
**Bit us:** widening the `ThemeSeed` *type* alone would do nothing — `generateTheme()` and the
`normalizeThemeSeed` back-compat path are hardwired to `DEFAULT_*`, so new fields are silently
ignored unless threaded all the way through. **Encode:** when the skill widens a token
contract, it changes the type, the generator, AND the back-compat path as one unit, with a test
proving a seeded value reaches the emitted CSS.

## L10 — Components must OWN the identity-defining application, not delegate it to hosts
**Bit us:** ~67% of page drift was host-block *composition* reaching for the wrong utilities
(`text-2xl font-semibold` headlines instead of `font-display uppercase`). When the brand's
signature (condensed-uppercase display, mono tabular numerics) is left to per-host composition,
every host gets it wrong. **Encode:** the package provides a `display` heading variant, a
tabular numeric, a mono eyebrow, etc. so a host gets fidelity by DEFAULT; the design-intent
application lives in the component, not in host discipline.

## L11 — The shell/chrome contract must expose every structural slot the brand needs
**Bit us:** `TakeoverShell.schemas.ts` was `{ device }` only — no logo, save-&-exit, kicker,
title, sub, or footer slots — so half the takeover design (brand mark, save-&-resume, the
standardized 40px headline, the focal footer CTA) was simply unexpressible, and hosts re-baked
degraded versions inline. **Encode:** a layout/shell primitive's contract must enumerate the
full slot inventory the reference design uses; a too-thin schema is a silent capability cap.

## L12 — Distinguish "capability-present-but-unwired" from "capability-missing"
**Bit us (almost):** the desktop aside/eventLock LOOKED missing, but `TakeoverShell` already
supports `contextAside`/`eventLock` — the host just never passed them. Misattributing this as a
component gap would send the fix to the wrong layer. **Encode:** every gap finding states
whether the primitive supports it (→ host composition fix) or not (→ widen the package), and
resolves Tailwind→token before judging rendered appearance.

## L13 — Green gates validate existence, not paint or leaks
**Bit us:** build + `tsc` + 1635 tests all passed while two `cva` radius variants painted the wrong corner (base radius beat the variant in Tailwind v4 cascade order) and a "neutral" component baked `tr-TR`/`₺`. Type/existence gates cannot see computed CSS cascade or brand-default leaks. **Encode:** the skill's audit must add (a) a cascade-paint check (a sharp-variant must not co-exist with a base radius), and (b) a brand/locale-leak grep — no `tr-TR`, currency glyph, brand hex, or brand font in any package default.

## L14 — Neutrality leaks hide in formatters
**Bit us:** `toLocaleString('tr-TR')` + `currency: '₺'` defaults in PriceDisplay/ProductCard/LineItemsCard — a brand+locale value smuggled into a "neutral" package via number formatting. **Encode:** neutral packages format with host-fed locale/currency (`Intl.NumberFormat(undefined)`, no baked symbol); locale/currency are host-override values, never package defaults.

## L15 — Verify "still live" review claims before acting
**Bit us (almost):** an adversarial reviewer flagged the Wave-1 radius cascade as "still live in the working tree" — but it was already fixed and committed; the agent carried the prior-wave note forward without re-checking. **Encode:** any finding that references a prior fix is re-verified against current committed source (a grep) before it drives work — a stale "blocker" wastes a fix cycle.

## L16 — Sub-agent visual analyzers are not trustworthy for design fidelity
**Bit us (repeatedly):** screenshot-reading sub-agents returned "PASS" / "PASS-WITH-NITS" on media that the operator's eye rejected as not matching the reference ("fails to analyze the images correctly"). Vision-by-subagent is weak at faithful reference-comparison (proportions, image handling, composition, the dramatic photo treatment). The first card/outline correction and this media-fidelity miss are the same failure. **Encode:** the skill must NOT gate visual fidelity on a sub-agent verdict. Design-fidelity confirmation requires **(a) impeccable** (the `critique`/`polish` skill) AND **(b) the operator** in the loop — presented through **(c) an interactive HTML review surface** that renders each component BOTH in isolation AND composed into a constructed mockup page, so impeccable and the human review the real rendered thing side-by-side with the reference. Sub-agents may CAPTURE renders (mechanical); they do not JUDGE them.

## L17 — Host-level custom CSS is sanctioned when Tailwind can't express the design
**Clarified by operator:** the "compose Tailwind, no new CSS classes" rule is a PACKAGE constraint (packages stay Tailwind-composition + the `[data-cve-look]` escape-hatch). The HOST app (tmmaf) MAY introduce custom CSS classes when Tailwind utilities cannot express a provided design. **Encode:** keep package primitives generic/Tailwind/token-driven; when a host needs a look Tailwind can't reach, host-side custom CSS is allowed (host-owned, like locale/brand policy) — do not contort a package to avoid it.
