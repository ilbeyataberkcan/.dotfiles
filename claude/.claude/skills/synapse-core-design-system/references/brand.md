# Brand foundations — what the brand skill owns, how it flows into every medium

Load when a run needs brand values (any medium) or when the medium is not web. This file does **not**
restate the brand: the values live in the brand skill and are read from there, so there is one source
of truth.

## Source of truth

**`synapsys-brand-guidelines`** (invoke `Skill → anthropic-skills:synapsys-brand-guidelines`) owns:
company name + tagline + tone line, the core palette (primary / secondary / accent), the neutral ramp
(100–900), semantic colors, the typeface (Gantari, Google Fonts, 300–700), the type scale, spacing,
and radii. Read it; never copy hex values into a package default (Rule 3 — brand is fed through the
seed, `hard-rules.md`).

**It does not cover** (ask the operator; never invent): logo files, logo variants, clear space,
minimum size and misuse rules · a voice/tone guide beyond one line · a display or secondary typeface ·
motion · sonic brand (audio logo, music) · a light-mode palette · photography/illustration style ·
YouTube channel name, handle, and visual references. When a run needs one of these and it is missing,
record it as a `known-limitation (filed)` (`completeness-contract.md`) rather than improvising.

## Three token tiers (medium-agnostic)

| Tier | Owns | Examples | Lives in |
|---|---|---|---|
| **Brand** | identity values | palette, typeface, logo, voice | the brand skill |
| **Semantic** | roles, the same in every medium | `surface` ladder, `accent`, `signal`, text roles, `ease-*`, `duration-*`, spacing unit | this skill (`ThemeSeed` for web; the spec sheets below for video) |
| **Medium binding** | role → medium unit | CSS vars / Tailwind (web) · px at 1080p + frames (video) · px at 1280×720 (thumbnail) | web: `color/`, `host/` stages · video: `video-youtube.md` |

A role is decided once at the semantic tier and bound per medium. If a video graphic needs a value no
role covers, add a role (and its web binding), don't hardcode a one-off.

## Mapping brand → `ThemeSeed` (web)

Fed at Stage 3 (`color/SKILL.md`) from the brand skill's values: core accent → `accents.primary`;
semantic colors → `status`; Gantari → `fonts.sans` with `source:'google'` (and mount `ThemeFontLinks` —
named ≠ loaded); radii → `borderRadius`; spacing → `spacing`; type scale → `typography.scale`. The brand
has no motion, elevation, or display face yet — those slots take the package defaults until the
operator supplies them (`motion.md` gives the shared motion roles).

## Known conflicts between the brand skill and this skill's hard rules

Raise these with the operator; do not silently pick a side.

- **Resting borders.** The brand skill's card, secondary-button, and input patterns use 1px resting
  borders. In Synapse-Core packages Rule 1 (elevation, no hairlines) holds unless the operator opts in
  per element with `cve-allow-hairline`. Inputs are the likeliest legitimate opt-in.
- **Dark-only.** The brand skill "enforces dark theme"; Rule 5 makes light and dark first-class for
  UI. Light values must be derived (Stage 3 ramps) and operator-approved. Video frames are single-mode
  and default to the dark brand canvas.

## Contrast facts for the core palette (WCAG, computed with `scripts/color/contrast.ts`)

| Foreground on background | Ratio | Use |
|---|---|---|
| neutral-100 on primary (near-black) | 16.6 | body text, captions |
| neutral-100 on secondary | 13.3 | text on cards / panels |
| neutral-300 on primary | 8.6 | muted text |
| white on accent | 5.9 | text on an accent fill (buttons, caption highlight box) |
| neutral-100 on accent | 4.8 | text on an accent fill |
| accent on primary | 3.4 | **large/bold only** (≥ 24px, or ≥ 18.66px bold); never body text |
| accent on secondary | 2.8 | **fails** for any text — use accent as a fill, not as text, on cards |

Re-run the script whenever the palette changes; these numbers are evidence, not constants.
