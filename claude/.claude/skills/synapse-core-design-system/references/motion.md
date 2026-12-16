# Motion tokens — one set of roles for UI and video

Load when a run touches animation in any medium. UI motion and video motion share **roles** (the same
names, the same feel) and differ only in **binding**: milliseconds + CSS easing for web, frames + the
editor's bezier for video. A brand that feels snappy in the app and floaty on YouTube has two motion
languages; this file keeps it one.

## Duration roles

Defaults below are neutral starting points; the brand's motion temperament (an intake answer) may
scale them. Frames are `round(ms × fps / 1000)`.

| Role | ms | 24 fps | 25 fps | 30 fps | 60 fps | Use |
|---|---|---|---|---|---|---|
| `duration-fast` | 120 | 3 | 3 | 4 | 7 | hover, press, small state change |
| `duration-base` | 200 | 5 | 5 | 6 | 12 | most UI transitions, element exits |
| `duration-slow` | 320 | 8 | 8 | 10 | 19 | panels, lower-third entrances |
| `duration-emphasis` | 480 | 12 | 12 | 14 | 29 | hero/title reveals, logo resolve |
| `duration-scene` | 800 | 19 | 20 | 24 | 48 | video scene/title-card transitions only |

Rules:
- **Exit faster than enter** (exit ≈ 60–70% of the enter duration). Applies to UI and on-screen graphics.
- **UI never uses `duration-scene`.** Anything over ~500 ms in an interface reads as lag.
- **Video holds are not motion.** Text must stay on screen long enough to read: hold ≥ max(2 s, words ÷ 3)
  seconds (≈180 wpm heuristic), lower thirds ≥ 4 s, after the entrance completes.

## Easing roles

| Role | Default curve | Use |
|---|---|---|
| `ease-standard` | `cubic-bezier(0.2, 0, 0, 1)` | element moves within the frame/viewport |
| `ease-enter` | `cubic-bezier(0, 0, 0, 1)` (decelerate) | things arriving |
| `ease-exit` | `cubic-bezier(0.3, 0, 1, 1)` (accelerate) | things leaving |
| `ease-emphasis` | brand knob — default `cubic-bezier(0.2, 0, 0, 1)` with `duration-emphasis` | the brand's signature move; the identity primitive `ease-emphasis` the digest census checks |

- **Web binding:** these roles reach the package through the `ThemeSeed` `motion` slot (Stage 3) and are
  consumed via the package's emitted easing/duration tokens — read the real token names from
  `theme.generated.css`, don't assume them. `ease-emphasis` is a required identity primitive when the
  digest lists it.
- **Video binding:** enter the same four beziers as custom curves in the editor (After Effects
  "graph editor", Premiere/DaVinci bezier keyframes) and save them as presets named by role. Never use
  the editor's default "ease in/out" — it is a different curve and the two mediums drift apart.
- **Linear** is for continuous motion only (progress bars, tickers, rotation loops), never for
  something that starts and stops.

## Reduced motion and safety

- **Web:** under `prefers-reduced-motion: reduce`, replace movement/scale with an opacity crossfade at
  `duration-base` or less; keep state changes, drop parallax, autoplaying loops, and large zooms.
- **Video cannot honor user preferences,** so it must be safe by default: no strobing, ≤ 3 flashes in
  any 1-second window (details in `video-youtube.md` → Accessibility), and no full-frame zoom/shake
  pulses on beat.

## Checklist

- [ ] Every animated element names a duration role and an easing role — no ad-hoc values.
- [ ] Exits are shorter than entrances.
- [ ] Video presets saved under the role names and match the web curves.
- [ ] Web: reduced-motion path exists and was checked.
- [ ] Video: text holds meet the reading-time rule.
