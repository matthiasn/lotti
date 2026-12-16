import assert from 'node:assert/strict';
import {chmod, mkdtemp, readFile, rm, writeFile} from 'node:fs/promises';
import {spawnSync} from 'node:child_process';
import {tmpdir} from 'node:os';
import {resolve} from 'node:path';
import test from 'node:test';
import {fileURLToPath} from 'node:url';

const script = fileURLToPath(
  new URL('../scripts/wait-for-run-artifact.sh', import.meta.url),
);

/// Runs the script against a fake `gh` that answers from `replies`, one per
/// call and repeating the last, where each reply is the artifact names the
/// listing holds ('FAIL' makes the call exit non-zero like an unreachable API).
async function run(replies, {attempts = 6} = {}) {
  const dir = await mkdtemp(resolve(tmpdir(), 'lotti-wait-artifact-'));
  try {
    const counter = resolve(dir, 'calls');
    await writeFile(counter, '0');
    await writeFile(
      resolve(dir, 'replies.json'),
      JSON.stringify(replies),
    );
    const gh = resolve(dir, 'gh');
    await writeFile(
      gh,
      `#!/usr/bin/env bash
n=$(( $(cat '${counter}') + 1 )); echo "$n" > '${counter}'
reply=$(node -e '
  const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
  const x = r[Math.min(Number(process.argv[2]), r.length) - 1];
  process.stdout.write(x === "FAIL" ? "FAIL" : x.join("\\n"));
' '${resolve(dir, 'replies.json')}' "$n")
[[ "$reply" == FAIL ]] && { echo boom >&2; exit 1; }
printf '%s\\n' "$reply"
`,
    );
    await chmod(gh, 0o755);
    const result = spawnSync('bash', [script, 'github-pages-1'], {
      encoding: 'utf8',
      env: {
        ...process.env,
        PATH: `${dir}:${process.env.PATH}`,
        GITHUB_REPOSITORY: 'o/r',
        GITHUB_RUN_ID: '1',
        WAIT_ATTEMPTS: String(attempts),
        WAIT_SECONDS: '0',
      },
    });
    return {...result, calls: Number(await readFile(counter, 'utf8'))};
  } finally {
    await rm(dir, {recursive: true, force: true});
  }
}

test('succeeds once the artifact is listed twice in a row', async () => {
  const r = await run([[], [], ['github-pages-1']]);
  assert.equal(r.status, 0, r.stderr);
  assert.equal(r.calls, 4);
});

test('a listing that flickers does not count as listed', async () => {
  const r = await run([['github-pages-1'], [], ['github-pages-1']]);
  assert.equal(r.status, 0, r.stderr);
  assert.equal(r.calls, 4);
});

test('an unreachable API is retried, not fatal', async () => {
  const r = await run(['FAIL', 'FAIL', ['github-pages-1']]);
  assert.equal(r.status, 0, r.stderr);
});

test('only an exact name counts', async () => {
  const r = await run([['github-pages-10', 'xgithub-pages-1']], {attempts: 3});
  assert.equal(r.status, 1);
  assert.match(r.stdout, /not listed/);
  assert.equal(r.calls, 3);
});

test('a timeout caused by an API error reports that error', async () => {
  const r = await run(['FAIL'], {attempts: 2});
  assert.equal(r.status, 1);
  assert.match(r.stdout, /Last API error: boom/);
});

test('fails with an error once the budget is spent', async () => {
  const r = await run([[]], {attempts: 4});
  assert.equal(r.status, 1);
  assert.match(r.stdout, /::error::Artifact github-pages-1 was still not listed/);
  assert.equal(r.calls, 4);
});
