# Video & YouTube — formats, layout tokens, graphics, color, accessibility

Load for any video, Shorts, thumbnail, or channel-art work. Pair with `brand.md` (values) and
`motion.md` (timing). The hard rules still apply where they make sense: Rule 1 (separate by surface and
shadow, no hairline boxes around lower thirds or cards), Rule 2/3 (templates use roles, brand values
come from the brand skill). Rule 5 (light + dark) applies to thumbnails, not to frames.

Contents: 1 Formats · 2 Safe areas · 3 Type sizes · 4 Graphics (titles, lower thirds, captions,
stings, end screens) · 5 Thumbnails · 6 Color · 7 Accessibility · 8 Delivery · 9 Checklists

## 1 · Formats

| Deliverable | Canvas | Notes |
|---|---|---|
| Long-form (master) | 1920×1080, 16:9 | design all graphics at 1080p; scale ×2 for 4K |
| Long-form (4K) | 3840×2160 | every px value in this file doubles |
| Shorts | 1080×1920, 9:16 | up to 3 min; heavy UI overlays (see §2) |
| Thumbnail | 1280×720, 16:9 | min width 640; JPG/PNG; ≤ 2 MB is the long-standing limit — confirm in Studio |
| End screen | last 5–20 s of a video ≥ 25 s | up to 4 elements on 16:9; placed in Studio, not baked |

Pick one frame rate per project (24, 25, 30, or 60) before animating — motion presets are per-fps
(`motion.md`). Screen recordings of UI: 30 or 60.

## 2 · Safe areas (px at 1080p)

| Zone | 16:9 1920×1080 | Rule |
|---|---|---|
| Action safe (93%) | inset 67 x / 38 y | nothing important outside it |
| **Title safe (90%)** | inset **96 x / 54 y** | all text, logos, lower thirds |
| Player chrome | bottom 120 px when paused/hovered | keep captions and lower thirds above it when possible |

**Shorts 1080×1920.** YouTube publishes no pixel spec; third-party estimates disagree. Use this
conservative composite and verify in the Shorts preview before publishing:
top 240 px (status/search), bottom 480 px (title, channel, audio, CTA), right 180 px (like / comment /
share column), left 60 px → **text-safe box x 60–900, y 240–1440 (840×1200)**. Faces and captions go
in the upper-middle of that box.

## 3 · Type sizes (font-size px at 1080p, brand typeface from `brand.md`)

| Role | Size | Weight | Notes |
|---|---|---|---|
| Title card display | 120–180 | 700 | ≤ 6 words |
| Section title | 72–96 | 600–700 | |
| Lower third — name | 56–64 | 600 | |
| Lower third — role/line 2 | 36–40 | 400–500 | |
| Captions (burned-in) | 48–56 | 600 | ≤ 2 lines, ≤ 42 chars/line |
| On-screen labels / callouts | 40–48 | 500–600 | |
| **Floor** | **32** | — | nothing smaller — most viewers watch 16:9 on a phone |

Shorts: same roles, ×1.0 at 1080 width (the canvas is the same width), captions 56–72.

## 4 · Graphics

**Title cards.** Brand dark canvas (brand `primary`), display type in neutral-100, accent used as one
element (a bar, a word on an accent fill), not as the text color of body copy — accent-on-black is only
3.4:1 (`brand.md`). Enter `ease-enter` + `duration-emphasis`, hold per reading-time rule, exit
`ease-exit` + `duration-base`.

**Lower thirds.** Anchored to title safe bottom-left (x 96, baseline ≥ 54 px above bottom, raised above
the caption zone when captions are burned in). Two lines max (name / role). Separation by a `secondary`
surface panel at 85–90% opacity or a soft shadow — no outline box (Rule 1). Enter `duration-slow`
`ease-enter`, hold ≥ 4 s, exit `duration-base` `ease-exit`. One lower third on screen at a time.

**Captions.** Prefer uploaded closed captions (SRT/VTT): user-toggleable, translatable, searchable.
Burn in only for Shorts/social or stylized emphasis, and then: neutral-100 or white text, on a
75%-opacity black box or heavy shadow so contrast is ≥ 4.5:1 over the *worst* frame behind it; keyword
highlight = accent *box* behind white text (5.9:1), never accent-colored text; stay in title safe /
the Shorts text-safe box; never collide with a lower third.

**Intro / outro stings.** Logo sting ≤ 3 s; open with the content hook (cold open) and place the sting
after it, not before. Outro flows into the end screen. Stings use `duration-emphasis`/`duration-scene`
and `ease-emphasis` — the same signature move as the UI. Audio logo: operator-supplied (`brand.md`).

**End screens.** Bake only a branded backdrop (dark canvas, logo top-left inside title safe, optional
"watch next" label); add the video/playlist/subscribe/link elements in Studio so they are clickable and
correctly sized. Leave the area where elements will sit visually empty — no fake baked buttons. Design
for the full last 20 s; cards and watermark are suppressed during it.

## 5 · Thumbnails (1280×720)

- **Legibility at small size is the test.** Check at 100% and at ~168×94 (sidebar) and ~360×202
  (mobile feed). If the message is not readable at 168×94, cut words or enlarge.
- ≤ 4 words, display weight 700, cap height ≥ ~72 px; one focal subject (face or object) at high
  contrast; one accent element.
- Keep the bottom-right ~ 200×80 px free — YouTube overlays the duration badge there.
- Effective contrast ≥ 4.5:1 for text (3:1 only for very large display text) — verify with
  `scripts/color/contrast.ts` against the sampled background color.
- **Both UI modes:** preview on YouTube's light (#FFFFFF) and dark (#0F0F0F) page backgrounds; a
  near-black thumbnail edge dissolves into dark mode — give it a tonal edge or subject that breaks it.
- Series consistency: same layout grid and type role across a series; vary subject and words only.

## 6 · Color in video

- sRGB (web brand hex) and **Rec.709** share primaries and D65 white, so brand hex values carry over
  directly. Grade and deliver **SDR Rec.709**, tagged (BT.709 primaries / transfer / matrix). HDR is out
  of scope unless the operator asks.
- **Legal (broadcast-safe) range:** 8-bit luma 16–235 (10-bit 64–940). Let the export map full-range
  RGB graphics to legal range (white → 235); check the waveform for overshoot from glows, sharpening,
  or grading pushes.
- **Near-black gradients band** after YouTube compression; the brand canvas (#070708-class) is safest as
  a flat fill or with light grain/dither.
- **4:2:0 chroma subsampling** smears thin saturated strokes: use the accent for fills and large shapes,
  never for thin text, 1–2 px lines, or small icons on dark.
- Screen-recorded UI: record in sRGB, no color management surprises — check the recording's accent
  against the brand hex once per setup.

## 7 · Accessibility

- **Flashing:** ≤ 3 flashes in any 1-second window, and avoid saturated-red flashes entirely (WCAG
  2.3.1). Rapid cuts, strobe transitions, and beat-synced full-frame flashes need a photosensitive check
  (e.g. the free PEAT tool) before publishing.
- **Captions on every video** (closed captions minimum), accurate — not raw auto-captions.
- Text contrast ≥ 4.5:1 against the worst frame behind it; don't convey meaning by color alone.
- Audio: speech intelligible over music (duck music under VO); describe key on-screen visuals in VO
  when they carry information.

## 8 · Delivery (YouTube upload)

MP4 · H.264 High profile · progressive · 4:2:0 · VBR · Rec.709 tagged. Video bitrate SDR: 1080p 8 Mbps
(24–30 fps) / 12 Mbps (48–60 fps); 4K 35–45 / 53–68 Mbps. Audio AAC-LC stereo 48 kHz, 384 kbps; mix to
about −14 LUFS integrated, true peak ≤ −1 dBTP (YouTube normalizes loud mixes down).

## 9 · Checklists (operator signs off — the honesty contract applies to video too)

**Per video**
- [ ] One fps chosen; motion presets match `motion.md` roles.
- [ ] All text inside title safe (or the Shorts text-safe box); nothing below the 32 px floor.
- [ ] Lower thirds/captions never collide; holds meet reading time.
- [ ] Accent used as fill/emphasis, not thin or body text; no hairline boxes.
- [ ] Flash check passed; closed captions uploaded.
- [ ] Waveform within legal range; export tagged Rec.709; loudness ≈ −14 LUFS.
- [ ] End-screen backdrop leaves element areas clear; last 20 s designed.

**Per thumbnail**
- [ ] Readable at 168×94; ≤ 4 words; one focal subject.
- [ ] Contrast checked with the script; duration-badge corner clear.
- [ ] Previewed on light and dark YouTube backgrounds.
