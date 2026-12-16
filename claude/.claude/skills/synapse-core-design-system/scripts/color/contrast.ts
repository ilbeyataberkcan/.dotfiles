#!/usr/bin/env bun
// contrast — WCAG 2.x contrast ratio for one fg/bg pair (hex or oklch()).
// Any medium: UI text, video captions, lower thirds, thumbnails. Reuses the
// audit's own luminance math (_lib/contrast.ts) so numbers match audit-all.
//
// CLI: contrast <fg> <bg> [--min 4.5] [--json]
// Out: ratio + pass/fail vs --min (default 4.5). Exit 0 pass, 1 fail, 2 bad input.

import { parseArgs, flagStr } from '../_lib/cli.ts';
import { contrastRatio } from '../_lib/contrast.ts';

const { _, flags } = parseArgs(Bun.argv.slice(2));
const [fg, bg] = _;
const min = Number(flagStr(flags, 'min') ?? 4.5);
const ratio = fg && bg ? contrastRatio(fg, bg) : null;
if (ratio === null || Number.isNaN(min)) {
  console.error('contrast: usage: contrast <fg> <bg> [--min 4.5] [--json]  (colors: #hex or oklch())');
  process.exit(2);
}
const out = { tool: 'contrast', fg, bg, ratio: Math.round(ratio * 100) / 100, min, pass: ratio >= min };
console.log(flags.json === true ? JSON.stringify(out, null, 2) : `${fg} on ${bg}: ${out.ratio}:1 ${out.pass ? 'PASS' : 'FAIL'} (min ${min})`);
process.exit(out.pass ? 0 : 1);
