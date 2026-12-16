---
name: synapse-core-design-system-learn
description: Stage 9 closing module of synapse-core-design-system, Read-loaded by the parent at the end of a run. Extract what generalized, append it to the skill's learnings ledger via script, and turn each lesson into a gate or knob. Not separately invokable.
---

# learn — Stage 9, capture what generalized

> Closing module, Read-loaded by the parent at the end of a run (or via mode `learn`). Not a top-level
> skill. `SKILL="$HOME/.claude/skills/synapse-core-design-system"`.

**Responsibility.** Every L-number cited across this skill (L1–L17) is a lesson that cost an
engagement. This stage keeps that list growing: what bit *this* run becomes a ledger entry, and —
where it can — an enforced gate, script flag, or recipe knob for the next run. A lesson that stays in
chat scrollback is lost (the L2 failure, applied to the skill itself).

**In → Out.** the run's operator deltas (`feedback.json` ❌/⚠️), audit findings, and anything the
gates missed → new entries in `$SKILL/references/learnings.md` + a skill-delta list the operator
approves (C9).

## Steps

1. **Collect the deltas** *(LLM)*. Gather every operator ❌/⚠️ from Stage 6/8, every CRITICAL/HIGH from
   Stage 7, and every moment a gate was green while the result was wrong. For each, state whether it
   was **fixed** this run or must be filed as a **known limitation** (completeness contract — no third
   state).
2. **Separate generalized from engagement-specific** *(LLM, the one judgment)*. A lesson generalizes if
   it would bite a different brand/host/medium the same way. "The fight-card badge was too small" is
   engagement-specific; "status badges dissolve in light mode at small sizes" generalizes. Check the
   ledger first — if an existing L-entry already covers it, extend that entry's evidence in the delta
   list rather than adding a near-duplicate.
3. **Append each generalized lesson** *(SCRIPT — fixed format, idempotent)*:

       bun "$SKILL/scripts/learn/append-learning.ts" --ledger "$SKILL/references/learnings.md" \
         --title "<lesson, one line>" --bit "<what happened, with evidence>" --encode "<the gate/knob that prevents it>"

   Run with `--dry-run` first to preview the assigned L-number. A duplicate title is a no-op.
4. **Write the skill-delta list** *(LLM)*. For each new entry, name the concrete change to the skill:
   which script gains a check, which sub-skill gains a step, which recipe gains a knob. Deltas the
   operator approves are applied to the skill in the same session or filed in the ledger's `Encode:`
   line — never left implicit.
5. **Operator checkpoint C9** *(lightweight)*. Present the new entries + delta list; the operator
   approves, edits, or drops them.

## Hard gate out (G9)

The ledger is updated (or the run explicitly produced no generalizable lesson), and every operator
delta from the run is either fixed or filed as a known limitation.

## Deterministic outputs vs nudge-knobs

**Deterministic outputs.** Ledger entries in the fixed `## L<N> — title / **Bit us:** / **Encode:**`
shape, appended by script; a skill-delta list; checkpoint C9 raised.

**Nudge-knobs.** Which lessons rise to "generalized" vs "engagement-specific" (LLM judgment, approved
by the operator at C9).

References: `../references/learnings.md`, `../references/determinism.md`,
`../references/completeness-contract.md`.
