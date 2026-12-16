import { expect, test } from 'bun:test';
import { spawnSync } from 'bun';

const S = new URL('./contrast.ts', import.meta.url).pathname;
const run = (...a: string[]) => spawnSync(['bun', S, ...a], { stdout: 'pipe', stderr: 'pipe' });

test('white on black is 21:1 and passes', () => {
  const r = run('#ffffff', '#000000', '--json');
  expect(r.exitCode).toBe(0);
  expect(JSON.parse(r.stdout.toString()).ratio).toBe(21);
});

test('fails below --min with exit 1', () => {
  const r = run('#777777', '#888888', '--min', '4.5', '--json');
  expect(r.exitCode).toBe(1);
  expect(JSON.parse(r.stdout.toString()).pass).toBe(false);
});

test('bad input exits 2', () => {
  expect(run('nope', '#000').exitCode).toBe(2);
});
