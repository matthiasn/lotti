// Tests for the diagram drawing tool. Run with `node --test tool/okf/`.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, writeFileSync, readFileSync, rmSync, existsSync, copyFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import {
  decode,
  drawSvg,
  processFiles,
  drawingPath,
  sourceHash,
  drawHints,
  isCode,
  labelLines,
  wrap,
  roundedPath,
} from './draw_diagrams.mjs';

const STATE = '```mermaid\nstateDiagram-v2\n  [*] --> Idle\n  Idle --> Busy: start\n  Busy --> [*]\n```';

/// Runs [body] against a throwaway concept holding [content].
async function withConcept(content, body) {
  const dir = mkdtempSync(join(tmpdir(), 'draw-diagrams-'));
  try {
    const file = join(dir, 'concept.md');
    writeFileSync(file, content);
    await body(file);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

test('an undrawn block fails the check, naming the missing drawing', async () => {
  await withConcept(`# Lifecycle\n\n${STATE}\n`, async (file) => {
    const problems = await processFiles([file]);
    assert.equal(problems.length, 2);
    assert.match(problems[0], /no drawing at .*concept-1\.svg/);
    assert.match(problems[1], /not wrapped as !\[Lifecycle\]\(diagrams\/concept-1\.svg\)/);
  });
});

test('drawing wraps the block under its image and then checks clean', async () => {
  await withConcept(`# Lifecycle\n\nIntro.\n${STATE}\n\nAfter.\n`, async (file) => {
    assert.deepEqual(await processFiles([file], { write: true }), []);
    const md = readFileSync(file, 'utf8');
    assert.equal(
      md,
      '# Lifecycle\n\nIntro.\n\n![Lifecycle](diagrams/concept-1.svg)\n\n<details>\n<summary>Mermaid source</summary>\n\n' +
        `${STATE}\n\n</details>\n\nAfter.\n`,
    );
    const svg = readFileSync(drawingPath(file, 1), 'utf8');
    assert.match(svg, /role="img" aria-labelledby="concept-1-title concept-1-desc"/);
    assert.match(svg, /<title id="concept-1-title">Lifecycle<\/title>/);
    assert.match(svg, />Idle</);
    assert.match(svg, />start</);
    assert.deepEqual(await processFiles([file]), []);
    // Drawing again changes nothing: the wrapper is recognised, not repeated.
    await processFiles([file], { write: true });
    assert.equal(readFileSync(file, 'utf8'), md);
  });
});

test('editing a drawn block fails the check until it is redrawn', async () => {
  await withConcept(`# Lifecycle\n\n${STATE}\n`, async (file) => {
    await processFiles([file], { write: true });
    writeFileSync(file, readFileSync(file, 'utf8').replace('start', 'begin'));
    const problems = await processFiles([file]);
    assert.equal(problems.length, 1);
    assert.match(problems[0], /drawn from an older version of this block/);
    assert.deepEqual(await processFiles([file], { write: true }), []);
    assert.match(readFileSync(drawingPath(file, 1), 'utf8'), />begin</);
    assert.deepEqual(await processFiles([file]), []);
  });
});

test('a title hint names the figure and its alt text', async () => {
  const block = STATE.replace('stateDiagram-v2', 'stateDiagram-v2\n  %% draw: {"title": "Worker states", "focal": ["Busy"]}');
  await withConcept(`# Lifecycle\n\n${block}\n`, async (file) => {
    await processFiles([file], { write: true });
    assert.match(readFileSync(file, 'utf8'), /!\[Worker states\]\(diagrams\/concept-1\.svg\)/);
    const svg = readFileSync(drawingPath(file, 1), 'utf8');
    assert.match(svg, /<title id="concept-1-title">Worker states<\/title>/);
    assert.match(svg, /class="node focal"/);
  });
});

test('a diagram inside a blockquote is reported, not rewritten', async () => {
  const quoted = STATE.split('\n').map((l) => `> ${l}`).join('\n');
  await withConcept(`# Quote\n\n${quoted}\n`, async (file) => {
    const problems = await processFiles([file], { write: true });
    assert.equal(problems.length, 1);
    assert.match(problems[0], /inside a blockquote/);
    assert.equal(existsSync(drawingPath(file, 1)), false);
  });
});

test('sequence diagrams draw frames, notes and dashed returns', async () => {
  const seq = '```mermaid\nsequenceDiagram\n  participant A as "Client"\n  A->>B: ask\n  alt ok\n    B-->>A: answer\n  end\n  Note over A,B: done\n```';
  await withConcept(`# Talk\n\n${seq}\n`, async (file) => {
    await processFiles([file], { write: true });
    const svg = readFileSync(drawingPath(file, 1), 'utf8');
    assert.match(svg, />Client</, 'quotes around a participant name are dropped');
    assert.match(svg, />alt</);
    assert.match(svg, /class="edge dash"/);
    assert.match(svg, /class="node note"/);
  });
});

test('the source hash ignores trailing whitespace only', () => {
  assert.equal(sourceHash('A --> B\n\n'), sourceHash('A --> B'));
  assert.notEqual(sourceHash('A --> B'), sourceHash('A --> C'));
});

test('draw hints are read from a mermaid comment', () => {
  assert.deepEqual(drawHints('flowchart TD\n  %% draw: {"dir": "LR"}\n  A --> B'), { dir: 'LR' });
  assert.deepEqual(drawHints('flowchart TD\n  %% a plain comment\n  A --> B'), {});
});

test('code is set apart from prose', () => {
  assert.equal(isCode('FrontChatService.sendMessage'), true);
  assert.equal(isCode('ScheduledWakeManager'), true);
  assert.equal(isCode('goal_progress'), true);
  assert.equal(isCode('persist user message'), false);
  assert.equal(isCode('Inbox'), false);
});

test('labels split on html breaks and lose markdown emphasis', () => {
  assert.deepEqual(labelLines('**first**<br/>second\\nthird'), ['first', 'second', 'third']);
  assert.deepEqual(labelLines('#quot;quoted#quot;'), ['"quoted"']);
});

test('wrap keeps every word and breaks code after dots', () => {
  const prose = 'a long label that certainly needs more than one line here';
  const lines = wrap(prose, 120, 12);
  assert.ok(lines.length > 1);
  assert.equal(lines.join(' '), prose);
  assert.deepEqual(wrap('VeryLongClassName.someMethodName', 120, 12), ['VeryLongClassName.', 'someMethodName']);
});

test('rounded paths bend with quadratic corners and keep their ends', () => {
  const d = roundedPath([{ x: 0, y: 0 }, { x: 0, y: 40 }, { x: 40, y: 40 }]);
  assert.equal(d, 'M0,0 L0,32 Q0,40 8,40 L40,40');
});

test('a focal hint naming no node is reported', async () => {
  const block = STATE.replace('stateDiagram-v2', 'stateDiagram-v2\n  %% draw: {"focal": ["Gone"]}');
  await withConcept(`# Lifecycle\n\n${block}\n`, async (file) => {
    const problems = await processFiles([file], { write: true });
    assert.equal(problems.length, 1);
    assert.match(problems[0], /focal names `Gone`, which is not a node/);
  });
});

test('a block indented into a list item is wrapped at its indent', async () => {
  const item = STATE.split('\n').map((l) => `  ${l}`).join('\n');
  await withConcept(`# Steps\n\n- First step:\n\n${item}\n`, async (file) => {
    assert.deepEqual(await processFiles([file], { write: true }), []);
    const md = readFileSync(file, 'utf8');
    assert.match(md, /\n {2}!\[Steps\]\(diagrams\/concept-1\.svg\)\n\n {2}<details>\n {2}<summary>Mermaid source<\/summary>\n\n {2}```mermaid/);
    assert.match(md, /\n {2}```\n\n {2}<\/details>\n/);
    assert.deepEqual(await processFiles([file]), []);
  });
});

test('decode unescapes once, and labelLines strips nested tags', () => {
  assert.equal(decode('a &amp;lt; b'), 'a &lt; b');
  assert.equal(decode('#quot;x#quot; #35;#35; &lt;y&gt; &#39;z&#39;'), '"x" ## <y> \'z\'');
  assert.equal(decode('#lt; &amp;35;'), '#lt; &35;');
  assert.deepEqual(labelLines('<<b>i>bold</i>'), ['bold']);
});

test('labels keep angle-bracket text that is not an inline tag', () => {
  assert.deepEqual(labelLines('List&lt;HabitResult&gt;<br/><handoff-dir>'), ['List<HabitResult>', '<handoff-dir>']);
  assert.deepEqual(labelLines('&lt;b&gt; stays text'), ['<b> stays text']);
  assert.deepEqual(labelLines('<span class="x">kept</span> <i>words</i>'), ['kept words']);
});

test('a sequence note shows #35; as #', async () => {
  assert.equal(decode('ﬂ°°35¶ßﬂ°°35¶ß Project'), '## Project');
  const svg = await drawSvg('sequenceDiagram\n  A->>B: x\n  Note over B: "#35;#35; Project" lists', { slug: 's', title: 't' });
  assert.match(svg, /## Project/);
  assert.doesNotMatch(svg, /ﬂ°/);
});

test('an activation with + draws one bar, closed by -', async () => {
  const svg = await drawSvg('sequenceDiagram\n  A->>+B: hi\n  B-->>-A: ok\n  A->>B: later\n  A->>B: later2', { slug: 's', title: 't' });
  const bars = [...svg.matchAll(/class="act"[^>]*height="([\d.]+)"/g)].map((m) => Number(m[1]));
  assert.equal(bars.length, 1);
  assert.ok(bars[0] < 80, `bar runs to ${bars[0]}`);
});

test('a heading inside a code fence does not title the diagram', async () => {
  await withConcept(`# Lifecycle\n\n\`\`\`text\n# not a heading\n\`\`\`\n\n${STATE}\n`, async (file) => {
    await processFiles([file], { write: true });
    assert.match(readFileSync(file, 'utf8'), /!\[Lifecycle\]\(diagrams\/concept-1\.svg\)/);
  });
});

for (const dir of ['TD', 'LR']) {
  test(`a subgraph is as wide as its heading, and no taller than needed (${dir})`, async () => {
    const title = 'A long subgraph heading that outgrows its small nodes';
    const svg = await drawSvg(`flowchart ${dir}\n  subgraph G["${title}"]\n    A --> B\n  end`, { slug: 's', title: 't' });
    const zone = /<rect class="zone[^"]*" x="([\d.]+)" y="[\d.]+" width="([\d.]+)" height="([\d.]+)"/.exec(svg);
    const text = new RegExp(`<text class="zone-label" x="([\\d.]+)"[^>]*>${title}<`).exec(svg);
    assert.ok(zone && text, svg);
    const room = Number(zone[1]) + Number(zone[2]) - Number(text[1]);
    assert.ok(room >= 340, `heading has ${room}px`);
    assert.ok(Number(zone[3]) < 200, `zone is ${zone[3]}px tall`);
  });
}

test('an unclosed fence is reported by the drawer', async () => {
  await withConcept('# Lifecycle\n\n```mermaid\nflowchart TD\n  A --> B\n', async (file) => {
    const problems = await processFiles([file], { write: true });
    assert.equal(problems.length, 1);
    assert.match(problems[0], /never closed/);
  });
});

test('a truncated drawing fails the check and is redrawn', async () => {
  await withConcept(`# Lifecycle\n\n${STATE}\n`, async (file) => {
    await processFiles([file], { write: true });
    const svgPath = drawingPath(file, 1);
    const whole = readFileSync(svgPath, 'utf8');
    writeFileSync(svgPath, whole.slice(0, whole.indexOf('<defs>')));
    const problems = await processFiles([file]);
    assert.equal(problems.length, 1);
    assert.match(problems[0], /not a whole SVG document/);
    assert.deepEqual(await processFiles([file], { write: true }), []);
    assert.equal(readFileSync(svgPath, 'utf8'), whole);
  });
});

test('a lost </details> fails the check and is restored once', async () => {
  await withConcept(`# Lifecycle\n\n${STATE}\n\nAfter.\n`, async (file) => {
    await processFiles([file], { write: true });
    const drawn = readFileSync(file, 'utf8');
    writeFileSync(file, drawn.replace('\n\n</details>', ''));
    const problems = await processFiles([file]);
    assert.equal(problems.length, 1);
    assert.match(problems[0], /<details> around this block is not closed/);
    await processFiles([file], { write: true });
    assert.equal(readFileSync(file, 'utf8'), drawn);
  });
});

test('a title with brackets is escaped in the image alt text', async () => {
  const block = STATE.replace('stateDiagram-v2', 'stateDiagram-v2\n  %% draw: {"title": "Queue ] health"}');
  await withConcept(`# Lifecycle\n\n${block}\n`, async (file) => {
    await processFiles([file], { write: true });
    assert.match(readFileSync(file, 'utf8'), /!\[Queue \\\] health\]\(diagrams\/concept-1\.svg\)/);
    assert.match(readFileSync(drawingPath(file, 1), 'utf8'), /<title id="concept-1-title">Queue \] health<\/title>/);
    assert.deepEqual(await processFiles([file]), []);
  });
});

test('the command runs from a path with a space in it', () => {
  const here = dirname(fileURLToPath(import.meta.url));
  const dir = mkdtempSync(join(here, 'cli space-'));
  try {
    for (const f of ['draw_diagrams.mjs', 'mermaid_blocks.mjs']) copyFileSync(join(here, f), join(dir, f));
    writeFileSync(join(dir, 'concept.md'), `# Lifecycle\n\n${STATE}\n`);
    let output;
    try {
      execFileSync('node', [join(dir, 'draw_diagrams.mjs'), '--check', join(dir, 'concept.md')], { encoding: 'utf8', stdio: 'pipe' });
      output = 'passed';
    } catch (error) {
      output = `${error.stdout}${error.stderr}`;
    }
    assert.match(output, /no drawing at/);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});
