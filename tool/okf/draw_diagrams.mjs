// Draws every mermaid block in the given markdown as an SVG in the
// diagram-design house style (https://github.com/cathrynlavery/diagram-design),
// and keeps the markdown pointing at it.
//
// The mermaid block stays the source of truth: it is what agents read and what
// check_mermaid.mjs parses. It moves into a folded <details> under the drawing,
// and the drawing carries the hash of the block it was drawn from, so
// `--check` fails the build when a block changes and its drawing does not.
//
// Mermaid parses the block — the same model GitHub renders — and elkjs lays it
// out with orthogonal edges; this file only owns the look. Per-diagram editorial
// choices ride inside the block as a mermaid comment, which mermaid ignores:
//
//   %% draw: {"focal": ["Inbox"], "dir": "LR", "title": "Front door routing"}
//
// focal  ids drawn in the accent, at most two (diagram-design's focal rule)
// dir    TB or LR, overriding the block's own direction for the drawing
// title  the figure's name: alt text and SVG title (default: nearest heading)
// store  ids drawn as stores, beside cylinders, which already are
//
// Usage: node draw_diagrams.mjs [--check] [--force] [path...]
// Paths are directories or .md files; the default is the drawn set below.
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync, existsSync } from 'node:fs';
import { basename, dirname, join, relative } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { JSDOM } from 'jsdom';
import ELK from 'elkjs/lib/elk.bundled.js';
import { markdownFiles, mermaidBlocks } from './mermaid_blocks.mjs';

/// The trees whose diagrams are drawn. ADRs and implementation plans are
/// point-in-time records and keep their plain mermaid.
export const DRAWN_ROOTS = [
  'knowledge',
  'docs/architecture',
  'docs/ARCHITECTURE.md',
];

const SUMMARY = '<summary>Mermaid source</summary>';

// ---------------------------------------------------------------------------
// Skin. Every colour is a class, so one file serves GitHub's light and dark
// themes through prefers-color-scheme. The accent is Lotti's teal.
// ---------------------------------------------------------------------------

const SANS =
  '-apple-system, BlinkMacSystemFont, "Segoe UI", "Noto Sans", Helvetica, Arial, sans-serif';
const MONO =
  'ui-monospace, SFMono-Regular, "SF Mono", Menlo, Consolas, "Liberation Mono", monospace';
const SERIF = 'Georgia, "Times New Roman", serif';

const STYLE = `
text{font-family:${SANS}}
.mono{font-family:${MONO}}
.serif{font-family:${SERIF};font-style:italic}
.bg{fill:#f6f5f1}
.mask{fill:#f6f5f1}
.zone{stroke:rgba(31,35,40,.22);stroke-width:1}
.l1,.node.l1{fill:#eeede9}
.l2,.node.l2{fill:#e7e6e1}
.l3,.node.l3{fill:#e0dfda}
.zone-label{fill:#59636e;font-size:12px;font-weight:600}
.node{fill:#ffffff;stroke:#2d333b;stroke-width:1.5}
.node.focal{fill:#e3f1ec;stroke:#1f7963;stroke-width:2.25}
.node.store{fill:#eceef1;stroke:#59636e}
.node.note{fill:#fbfaf6;stroke:rgba(31,35,40,.35);stroke-width:1;stroke-dasharray:4 3}
.node.frag{stroke:rgba(31,35,40,.3);stroke-width:1}
.node.band{stroke:none}
.band-bar{fill:#1f7963}
.tab{fill:#f6f5f1;stroke:rgba(31,35,40,.3);stroke-width:1}
.name{fill:#1f2328;font-size:14px;font-weight:600}
.sub{fill:#59636e;font-size:12px}
.label{fill:#4d5660;font-size:12px}
.note-text{fill:#4d5660;font-size:13px}
.guard{fill:#59636e;font-size:12px}
.edge{fill:none;stroke:#68717c;stroke-width:1.5}
.edge.thick{stroke:#2d333b;stroke-width:2.5}
.edge.dash{stroke-dasharray:6 4}
.edge.focal{stroke:#1f7963;stroke-width:2}
.edge.link{stroke:rgba(31,35,40,.35);stroke-width:1;stroke-dasharray:3 3}
.life{stroke:rgba(31,35,40,.25);stroke-width:1;stroke-dasharray:4 4}
.head{fill:#68717c}
.head.focal{fill:#1f7963}
.head-open{fill:none;stroke:#68717c;stroke-width:1.5}
.dot{fill:#1f2328}
.ring{fill:none;stroke:#1f2328;stroke-width:1.5}
.bar{fill:#2d333b}
.act{fill:#e3e6ea;stroke:#68717c;stroke-width:1}
.num{fill:#1f7963}
.num-text{fill:#ffffff;font-size:10px;font-weight:700}
@media (prefers-color-scheme: dark){
.bg,.mask,.tab{fill:#161b22}
.zone{stroke:rgba(230,237,243,.22)}
.l1,.node.l1{fill:#1d232b}
.l2,.node.l2{fill:#242a33}
.l3,.node.l3{fill:#2b323b}
.zone-label{fill:#9198a1}
.node{fill:#0d1117;stroke:#d1d7e0}
.node.focal{fill:#10302a;stroke:#5ed4b7}
.node.store{fill:#1f252d;stroke:#9198a1}
.node.note{fill:#1b2028;stroke:rgba(230,237,243,.35)}
.node.frag{stroke:rgba(230,237,243,.3)}
.band-bar{fill:#5ed4b7}
.tab{stroke:rgba(230,237,243,.3)}
.name{fill:#e6edf3}
.sub,.guard,.zone-label{fill:#9198a1}
.label,.note-text{fill:#b1bac4}
.edge{stroke:#8b949e}
.edge.thick{stroke:#d1d7e0}
.edge.focal{stroke:#5ed4b7}
.edge.link{stroke:rgba(230,237,243,.35)}
.life{stroke:rgba(230,237,243,.25)}
.head{fill:#8b949e}
.head.focal{fill:#5ed4b7}
.head-open{stroke:#8b949e}
.dot,.bar{fill:#e6edf3}
.ring{stroke:#e6edf3}
.act{fill:#262c36;stroke:#8b949e}
.num{fill:#5ed4b7}
.num-text{fill:#0d1117}
}`;

// ---------------------------------------------------------------------------
// Text. No browser measures anything here, so widths come from a per-glyph
// estimate that errs wide: a box a little loose beats a label clipped on
// someone else's font.
// ---------------------------------------------------------------------------

function glyph(c) {
  if (c === ' ') return 0.3;
  if ('il.,:;|!\'`'.includes(c)) return 0.3;
  if ('fjrt()[]{}/-'.includes(c)) return 0.4;
  if ('mwMW@%'.includes(c)) return 0.92;
  if (/[A-Z]/.test(c)) return 0.7;
  if (/[0-9]/.test(c)) return 0.58;
  if (/[a-z]/.test(c)) return 0.58;
  return 0.62;
}

/// The drawn width of [text] at [size] px.
export function textWidth(text, size, { mono = false, bold = false } = {}) {
  if (mono) return text.length * size * 0.61;
  let w = 0;
  for (const c of text) w += glyph(c);
  return w * size * (bold ? 1.05 : 1);
}

/// Whether [line] is code — an identifier, a call, a path — and so set in
/// mono, the way diagram-design keeps technical content apart from names.
export function isCode(line) {
  const t = line.trim();
  if (t.length === 0 || /\s/.test(t)) return false;
  return /[._()/]|[a-z][A-Z]|^[a-z]+_[a-z_]+$/.test(t);
}

const ENTITIES = { quot: '"', amp: '&', lt: '<', gt: '>', '#39': "'" };

/// Mermaid's escapes and the HTML entities a label may carry, decoded in one
/// pass so `&amp;lt;` stays the text `&lt;`. Mermaid writes `#35;` in the
/// source; its sequence parser hands it on as the placeholder `ﬂ°°35¶ß`.
export function decode(text) {
  return String(text ?? '').replace(/ﬂ°°(\d+)¶ß|ﬂ°(\w+)¶ß|[#&](quot|amp|lt|gt|#39|\d+);/g, (m, code, named, name) => {
    if (code) return String.fromCodePoint(Number(code));
    if (named) return ENTITIES[named] ?? m;
    if (/^\d+$/.test(name)) return m[0] === '#' ? String.fromCodePoint(Number(name)) : m;
    if (m[0] === '#' && name !== 'quot') return m;
    return ENTITIES[name];
  });
}

// The inline HTML Mermaid labels use. Anything else in angle brackets — a
// placeholder such as `<entity>` — is text and is kept.
const INLINE_TAGS = /<\/?(?:a|b|big|code|del|em|font|i|ins|mark|s|small|span|strong|sub|sup|u)(?:\s[^<>]*)?>/gi;

/// [text] without inline html tags, stripped until none is left, so removing
/// one cannot join the pieces of another.
function stripTags(text) {
  let prev;
  do {
    prev = text;
    text = text.replace(INLINE_TAGS, '');
  } while (text !== prev);
  return text;
}

/// The width a zone needs for its one-line [title] heading, set from x+14.
function headingRoom(title, kind) {
  // The glyph table runs ~10% narrow for bold 12px text; a heading must not overrun.
  return Math.ceil(textWidth(title, kind === 'state' ? 14 : 12, { bold: true, mono: isCode(title) }) * 1.12) + 28;
}

/// [raw] label as plain lines: html breaks and markdown newlines split it,
/// markdown emphasis and backticks are dropped.
export function labelLines(raw) {
  // Tags go before entities are decoded, so `&lt;b&gt;` stays text.
  return decode(stripTags(String(raw ?? '').replace(/<br\s*\/?>/gi, '\n').replace(/\\n/g, '\n')))
    .replace(/\*\*|__|`/g, '')
    .split('\n')
    .map((l) => l.trim())
    .filter((l) => l.length > 0);
}

/// Breaks [line] into pieces no wider than [max] px at [size].
export function wrap(line, max, size, opts = {}) {
  const mono = opts.mono ?? isCode(line);
  if (textWidth(line, size, { ...opts, mono }) <= max) return [line];
  // Code breaks after a dot or before a paren; prose at spaces.
  const parts = mono ? line.split(/(?<=[.,])|(?=\()/) : line.split(/(?<= )/);
  const out = [];
  let cur = '';
  for (const p of parts) {
    if (cur && textWidth(cur + p, size, { ...opts, mono }) > max) {
      out.push(cur.trimEnd());
      cur = p.trimStart();
    } else {
      cur += p;
    }
  }
  if (cur) out.push(cur.trimEnd());
  return out;
}

/// [s] without one pair of surrounding double quotes.
function unquote(s) {
  return String(s).replace(/^"(.*)"$/s, '$1');
}

function esc(s) {
  return String(s)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

const r4 = (n) => Math.ceil(n / 4) * 4;

/// The surface class under point (x, y): the deepest zone containing it, so a
/// label mask is the colour of what it sits on rather than a patch of page.
function surface(boxes, x, y) {
  let level = 0;
  for (const b of boxes) {
    if (x >= b.x && x <= b.x + b.w && y >= b.y && y <= b.y + b.h) level = Math.max(level, b.level);
  }
  return level ? ` l${level}` : '';
}
const fmt = (n) => Math.round(n * 10) / 10;

/// A text block: lines of [kind] ('name', 'sub', 'label', 'note-text',
/// 'guard') with their size, mono flag and line height.
function block(lines, cls, size, lh, max, opts = {}) {
  const out = [];
  for (const l of lines) {
    // Code-ness belongs to the whole line: a wrapped tail such as `cards)`
    // must not switch face on its own.
    const mono = opts.mono ?? isCode(l);
    for (const w of wrap(l, max, size, { ...opts, mono })) {
      out.push({ text: w, cls, size, lh, mono });
    }
  }
  return out;
}

function measure(rows) {
  let w = 0;
  let h = 0;
  for (const r of rows) {
    w = Math.max(w, textWidth(r.text, r.size, { mono: r.mono, bold: r.cls === 'name' }));
    h += r.lh;
  }
  return { w, h };
}

/// SVG <text> for [rows], centred on [cx] (or left-aligned at [x] when
/// [anchor] is 'start'), first baseline derived from [top].
function textSvg(rows, cx, top, anchor = 'middle') {
  let y = top;
  return rows
    .map((r) => {
      y += r.lh;
      const cls = r.mono ? `${r.cls} mono` : r.cls;
      const size = r.mono ? ` style="font-size:${r.size - 1}px"` : '';
      return `<text class="${cls}"${size} x="${fmt(cx)}" y="${fmt(y - r.lh * 0.3)}" text-anchor="${anchor}">${esc(r.text)}</text>`;
    })
    .join('');
}

// ---------------------------------------------------------------------------
// Graph diagrams: flowchart, state, class, ER.
// ---------------------------------------------------------------------------

const elk = new ELK();

const MARKERS = `
<marker id="ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="10" markerHeight="10" markerUnits="userSpaceOnUse" orient="auto-start-reverse"><path class="head" d="M0,1 L10,5 L0,9 z"/></marker>
<marker id="ahf" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="11" markerHeight="11" markerUnits="userSpaceOnUse" orient="auto-start-reverse"><path class="head focal" d="M0,1 L10,5 L0,9 z"/></marker>
<marker id="aho" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="10" markerHeight="10" markerUnits="userSpaceOnUse" orient="auto-start-reverse"><path class="head-open" d="M1,1 L9,5 L1,9"/></marker>
<marker id="ahx" viewBox="0 0 10 10" refX="5" refY="5" markerWidth="10" markerHeight="10" markerUnits="userSpaceOnUse" orient="auto"><path class="head-open" d="M1,1 L9,9 M9,1 L1,9"/></marker>
<marker id="ahc" viewBox="0 0 10 10" refX="5" refY="5" markerWidth="9" markerHeight="9" markerUnits="userSpaceOnUse" orient="auto"><circle class="head" cx="5" cy="5" r="4"/></marker>
<marker id="ahe" viewBox="0 0 12 12" refX="11" refY="6" markerWidth="13" markerHeight="13" markerUnits="userSpaceOnUse" orient="auto-start-reverse"><path class="tab" d="M1,1 L11,6 L1,11 z"/></marker>
<marker id="ahd" viewBox="0 0 14 10" refX="13" refY="5" markerWidth="15" markerHeight="11" markerUnits="userSpaceOnUse" orient="auto-start-reverse"><path class="head" d="M1,5 L7,1 L13,5 L7,9 z"/></marker>
<marker id="er1" viewBox="0 0 20 16" refX="19" refY="8" markerWidth="20" markerHeight="16" markerUnits="userSpaceOnUse" orient="auto-start-reverse"><path class="head-open" d="M8,2 V14 M13,2 V14"/></marker>
<marker id="er01" viewBox="0 0 24 16" refX="23" refY="8" markerWidth="24" markerHeight="16" markerUnits="userSpaceOnUse" orient="auto-start-reverse"><circle class="tab" cx="7" cy="8" r="4"/><path class="head-open" d="M16,2 V14"/></marker>
<marker id="er1n" viewBox="0 0 24 16" refX="23" refY="8" markerWidth="24" markerHeight="16" markerUnits="userSpaceOnUse" orient="auto-start-reverse"><path class="head-open" d="M8,2 V14 M12,8 L23,2 M12,8 L23,14 M12,8 H23"/></marker>
<marker id="er0n" viewBox="0 0 28 16" refX="27" refY="8" markerWidth="28" markerHeight="16" markerUnits="userSpaceOnUse" orient="auto-start-reverse"><circle class="tab" cx="7" cy="8" r="4"/><path class="head-open" d="M16,8 L27,2 M16,8 L27,14 M16,8 H27"/></marker>
<marker id="aho2" viewBox="0 0 14 10" refX="13" refY="5" markerWidth="15" markerHeight="11" markerUnits="userSpaceOnUse" orient="auto-start-reverse"><path class="tab" d="M1,5 L7,1 L13,5 L7,9 z"/></marker>`;

/// Marker id for a mermaid arrow type, or null for none.
function markerFor(type, focal) {
  switch (type) {
    case 'arrow_point':
    case 'arrow_barb':
    case 'dependency':
    case 'normal':
      return focal ? 'ahf' : 'ah';
    case 'arrow_open':
    case 'lollipop':
      return 'aho';
    case 'arrow_cross':
      return 'ahx';
    case 'arrow_circle':
      return 'ahc';
    case 'extension':
      return 'ahe';
    case 'composition':
      return 'ahd';
    case 'aggregation':
      return 'aho2';
    case 'none':
    case undefined:
    case null:
    case '':
      return null;
    default:
      // ER cardinalities, crow's foot; anything new keeps a plain head.
      if (type === 'only_one') return 'er1';
      if (type === 'zero_or_one') return 'er01';
      if (type === 'one_or_more') return 'er1n';
      if (type === 'zero_or_more') return 'er0n';
      return 'ah';
  }
}

/// A rounded orthogonal path through [pts] with corner radius [r].
export function roundedPath(pts, r = 8) {
  const p = pts.filter(
    (q, i) => i === 0 || Math.abs(q.x - pts[i - 1].x) + Math.abs(q.y - pts[i - 1].y) > 0.5,
  );
  if (p.length < 2) return '';
  let d = `M${fmt(p[0].x)},${fmt(p[0].y)}`;
  for (let i = 1; i < p.length - 1; i++) {
    const a = p[i - 1];
    const b = p[i];
    const c = p[i + 1];
    const l1 = Math.hypot(b.x - a.x, b.y - a.y);
    const l2 = Math.hypot(c.x - b.x, c.y - b.y);
    const rr = Math.min(r, l1 / 2, l2 / 2);
    const p1 = { x: b.x - ((b.x - a.x) / l1) * rr, y: b.y - ((b.y - a.y) / l1) * rr };
    const p2 = { x: b.x + ((c.x - b.x) / l2) * rr, y: b.y + ((c.y - b.y) / l2) * rr };
    d += ` L${fmt(p1.x)},${fmt(p1.y)} Q${fmt(b.x)},${fmt(b.y)} ${fmt(p2.x)},${fmt(p2.y)}`;
  }
  const last = p[p.length - 1];
  return `${d} L${fmt(last.x)},${fmt(last.y)}`;
}

/// The outline of a decision or choice laid out at [p]: a hexagon pointed at
/// the sides, or a rhombus for a state choice.
function outline(s, p) {
  const cx = p.x + p.w / 2;
  const cy = p.y + p.h / 2;
  if (s.kind === 'choice') return [[cx, p.y], [p.x + p.w, cy], [cx, p.y + p.h], [p.x, cy]];
  const k = Math.min(20, p.h / 2);
  return [[p.x + k, p.y], [p.x + p.w - k, p.y], [p.x + p.w, cy], [p.x + p.w - k, p.y + p.h], [p.x + k, p.y + p.h], [p.x, cy]];
}

function polygonPath(points) {
  return `M${points.map(([x, y]) => `${fmt(x)},${fmt(y)}`).join(' L')} z`;
}

/// Moves point [i] of [pts] along the segment towards point [j] until it meets
/// the outline of shape [s] at [p], when the shape is narrower than its box.
function clipEnd(pts, i, j, s, p) {
  if (!s || !p || (s.kind !== 'diamond' && s.kind !== 'choice')) return;
  const a = pts[i];
  const b = pts[j];
  const poly = outline(s, p);
  let best = null;
  for (let k = 0; k < poly.length; k++) {
    const [x1, y1] = poly[k];
    const [x2, y2] = poly[(k + 1) % poly.length];
    // Intersect segment a→b with edge (x1,y1)→(x2,y2).
    const d = (b.x - a.x) * (y2 - y1) - (b.y - a.y) * (x2 - x1);
    if (Math.abs(d) < 1e-9) continue;
    const t = ((x1 - a.x) * (y2 - y1) - (y1 - a.y) * (x2 - x1)) / d;
    const u = ((x1 - a.x) * (b.y - a.y) - (y1 - a.y) * (b.x - a.x)) / d;
    if (t >= 0 && t <= 1 && u >= 0 && u <= 1 && (best === null || t < best)) best = t;
  }
  if (best !== null) pts[i] = { x: a.x + (b.x - a.x) * best, y: a.y + (b.y - a.y) * best };
}

const NODE_MAX = 200;
const LABEL_MAX = 150;

/// GitHub's content column. A drawing wider than this is scaled down, and its
/// type with it.
const COLUMN = 960;

/// The drawable pieces of one mermaid node: its kind, text rows and size.
function shapeNode(n, hints) {
  const shape = n.shape;
  if (shape === 'stateStart') return { kind: 'start', w: 16, h: 16 };
  if (shape === 'stateEnd') return { kind: 'end', w: 20, h: 20 };
  if (shape === 'choice') return { kind: 'choice', w: 28, h: 28 };
  if (shape === 'fork' || shape === 'join') {
    return { kind: 'bar', w: hints.lr ? 8 : 88, h: hints.lr ? 88 : 8 };
  }
  if (shape === 'classBox') return classBox(n);
  if (shape === 'erBox') return erBox(n);
  const lines = labelLines(n.label ?? n.id);
  const description = (n.description ?? []).flatMap(labelLines);
  const head = lines.length > 0 ? [lines[0]] : [n.id];
  const rest = [...lines.slice(1), ...description];
  if (shape === 'note') {
    const rows = block(lines, 'note-text', 13, 18, 220, { mono: false });
    const m = measure(rows);
    return { kind: 'note', rows, w: r4(m.w + 28), h: r4(m.h + 18) };
  }
  const rows = [
    ...block(head, 'name', 14, 19, hints.nodeMax, { bold: true }),
    ...block(rest, 'sub', 12, 16, hints.nodeMax),
  ];
  const m = measure(rows);
  if (shape === 'diamond' || shape === 'question') {
    // A decision is a hexagon, not a diamond: the question stays on a few
    // wide lines instead of being squeezed into a rhombus twice its size.
    return { kind: 'diamond', rows, w: r4(m.w + 56), h: r4(Math.max(m.h + 24, 44)) };
  }
  const store = shape === 'cylinder' || shape === 'datastore' || hints.store.has(n.id);
  return {
    kind: store ? 'store' : 'box',
    rows,
    w: r4(Math.max(m.w + 32, 64)),
    h: r4(Math.max(m.h + 20, 40)),
  };
}

function classBox(n) {
  const name = labelLines(n.label ?? n.id)[0] ?? n.id;
  const ann = (n.annotations ?? []).map((a) => `«${a}»`);
  const fields = [...(n.members ?? []), ...(n.methods ?? [])].map((m) =>
    decode(m.text).replace(/^\\/, ''),
  );
  const head = [...block(ann, 'sub', 12, 16, NODE_MAX), ...block([name], 'name', 14, 19, NODE_MAX, { bold: true })];
  const body = block(fields, 'sub', 12, 17, NODE_MAX, { mono: true });
  const m = measure([...head, ...body]);
  return { kind: 'table', head, body, w: r4(Math.max(m.w + 32, 96)), h: r4(measure(head).h + 16 + (body.length ? measure(body).h + 12 : 0)) };
}

function erBox(n) {
  const name = n.alias || n.label || n.id;
  const fields = (n.attributes ?? []).map((a) =>
    [a.type, a.name, (a.keys ?? []).join(',')].filter(Boolean).join(' '),
  );
  const head = block([name], 'name', 14, 19, NODE_MAX, { bold: true, mono: false });
  const body = block(fields, 'sub', 12, 17, NODE_MAX, { mono: true });
  const m = measure([...head, ...body]);
  return { kind: 'table', head, body, w: r4(Math.max(m.w + 32, 96)), h: r4(measure(head).h + 16 + (body.length ? measure(body).h + 12 : 0)) };
}

/// Lays out and draws a graph diagram from mermaid's layout data.
///
/// Without a `dir` hint both directions are laid out, and the one that keeps
/// the type largest in GitHub's column wins; the block's own direction wins a
/// near tie. Mermaid's direction was chosen for mermaid's renderer, and a
/// top-down chain of wide nodes is often unreadable once scaled to fit.
async function drawGraph(data, hints, kind) {
  const own = /^(LR|RL)$/.test(data.direction ?? '');
  const copy = () => JSON.parse(JSON.stringify(data));
  if (hints.dir) return drawGraphIn(copy(), hints, kind, hints.dir === 'LR', hints.wrap === true);
  const candidates = [await drawGraphIn(copy(), hints, kind, own, false)];
  if (candidates[0].width > COLUMN) {
    // Every direction, unwrapped and wrapped into rows, at the usual text
    // widths and at narrower ones: a wide label widens a whole layer.
    for (const compact of [false, true]) {
      for (const [dir, rows] of [[own, false], [!own, false], [own, true], [!own, true]]) {
        if (!compact && dir === own && !rows) continue;
        candidates.push(await drawGraphIn(copy(), hints, kind, dir, rows, compact));
      }
    }
  }
  // The type size a reader gets once GitHub scales the drawing into its column,
  // less a penalty for a drawing too tall to see whole.
  const score = (d) => Math.min(1, COLUMN / d.width) - Math.max(0, d.height * Math.min(1, COLUMN / d.width) - 1400) / 4000;
  return candidates.reduce((best, c) => (score(c) > score(best) + 0.05 ? c : best));
}

async function drawGraphIn(data, hints, kind, lr, wrapRows, compact = false) {
  const focal = new Set(hints.focal ?? []);
  // A hint naming a node the block no longer has is drift: say so.
  const known = new Set(data.nodes.map((n) => n.id));
  for (const id of focal) {
    if (!known.has(id)) throw new Error(`focal names \`${id}\`, which is not a node of this diagram`);
  }
  const shaped = new Map();
  const ctx = { store: new Set(hints.store ?? []), lr, nodeMax: compact ? 150 : NODE_MAX };
  const labelMax = compact ? 110 : LABEL_MAX;

  // Notes hang off their state: drop mermaid's wrapper group, link the note.
  const nodes = data.nodes.filter((n) => n.shape !== 'noteGroup');
  const noteLinks = [];
  for (const n of nodes) {
    if (n.shape === 'note') {
      n.parentId = data.nodes.find((g) => g.id === n.parentId)?.parentId;
      const target = n.id.split('----')[0];
      // Mermaid usually links the note itself; draw that link only once.
      const own = data.edges.find((e) => (e.start === n.id && e.end === target) || (e.end === n.id && e.start === target));
      if (own) own.note = true;
      else noteLinks.push({ start: n.id, end: target, note: true });
    }
  }
  const groups = new Set(nodes.filter((n) => n.isGroup).map((n) => n.id));
  const children = new Map();
  for (const n of nodes) {
    const key = n.parentId && groups.has(n.parentId) ? n.parentId : '__root';
    if (!children.has(key)) children.set(key, []);
    children.get(key).push(n);
  }

  const degree = new Map();
  for (const e of data.edges) {
    degree.set(`${e.start}>`, (degree.get(`${e.start}>`) ?? 0) + 1);
    degree.set(`>${e.end}`, (degree.get(`>${e.end}`) ?? 0) + 1);
  }
  const elkNode = (n) => {
    if (groups.has(n.id)) {
      const title = labelLines(n.label ?? n.id).join(' ');
      const kids = (children.get(n.id) ?? []).map(elkNode);
      shaped.set(n.id, { kind: 'zone', title, state: kind === 'state' });
      return {
        id: n.id,
        children: kids,
        layoutOptions: {
          'elk.padding': `[top=${title ? 40 : 20},left=20,bottom=20,right=20]`,
          // The heading is one line from x+14, so the zone is at least that wide.
          // ELK reads a compound node's minimum transposed in a vertical layout.
          'elk.nodeSize.constraints': 'MINIMUM_SIZE',
          'elk.nodeSize.minimum': lr ? `(${headingRoom(title, kind)},20)` : `(20,${headingRoom(title, kind)})`,
          'elk.nodeLabels.placement': 'INSIDE V_TOP H_LEFT',
        },
      };
    }
    const s = shapeNode(n, ctx);
    // A hub grows along the side its edges attach to, so each edge gets its
    // own attach point at least 14px from the next (diagram-design rule 4).
    if (s.rows || s.head) {
      const ends = Math.max(degree.get(`${n.id}>`) ?? 0, degree.get(`>${n.id}`) ?? 0);
      if (lr) s.h = Math.max(s.h, r4((ends + 1) * 14));
      else s.w = Math.max(s.w, r4((ends + 1) * 16));
    }
    shaped.set(n.id, s);
    return { id: n.id, width: s.w, height: s.h };
  };

  const ids = new Set(nodes.map((n) => n.id));
  const edges = [...data.edges, ...noteLinks]
    .filter((e) => ids.has(e.start) && ids.has(e.end))
    .map((e, i) => {
      const lines = labelLines(e.label);
      const rows = block(lines, 'label', 12, 16, labelMax, {});
      const m = measure(rows);
      return {
        src: e,
        id: `e${i}`,
        sources: [e.start],
        targets: [e.end],
        rows,
        labels: rows.length ? [{ id: `l${i}`, text: rows.map((r) => r.text).join(' '), width: r4(m.w + 10), height: r4(m.h + 4) }] : [],
      };
    });

  const graph = {
    id: 'root',
    layoutOptions: {
      'elk.algorithm': 'layered',
      'elk.direction': lr ? 'RIGHT' : 'DOWN',
      'elk.edgeRouting': 'ORTHOGONAL',
      'elk.hierarchyHandling': 'INCLUDE_CHILDREN',
      'elk.json.edgeCoords': 'ROOT',
      'elk.json.shapeCoords': 'ROOT',
      'elk.padding': '[top=24,left=24,bottom=24,right=24]',
      'elk.spacing.nodeNode': '24',
      'elk.layered.spacing.nodeNodeBetweenLayers': '44',
      'elk.spacing.edgeNode': '20',
      'elk.spacing.edgeEdge': '14',
      'elk.layered.spacing.edgeEdgeBetweenLayers': '14',
      'elk.layered.spacing.edgeNodeBetweenLayers': '20',
      'elk.spacing.edgeLabel': '6',
      'elk.spacing.nodeSelfLoop': '18',
      'elk.spacing.labelNode': '8',
      'elk.layered.nodePlacement.strategy': 'NETWORK_SIMPLEX',
      'elk.layered.considerModelOrder.strategy': 'NODES_AND_EDGES',
      'elk.layered.edgeLabels.sideSelection': 'SMART_DOWN',
      'elk.edgeLabels.inline': 'false',
      ...(wrapRows
        ? {
            'elk.layered.wrapping.strategy': 'MULTI_EDGE',
            'elk.aspectRatio': lr ? '1.6' : '2.4',
            'elk.layered.wrapping.additionalEdgeSpacing': '12',
          }
        : {}),
    },
    children: (children.get('__root') ?? []).map(elkNode),
    edges: edges.map(({ id, sources, targets, labels }) => ({ id, sources, targets, labels })),
  };
  const laid = await elk.layout(graph);

  const pos = new Map();
  const walk = (n, depth) => {
    for (const c of n.children ?? []) {
      pos.set(c.id, { x: c.x, y: c.y, w: c.width, h: c.height, depth });
      walk(c, depth + 1);
    }
  };
  walk(laid, 0);

  const zones = [];
  const zoneBoxes = [];
  const lines = [];
  const labels = [];
  const shapes = [];

  for (const [id, s] of shaped) {
    if (s.kind !== 'zone') continue;
    const p = pos.get(id);
    zoneBoxes.push({ ...p, level: Math.min(p.depth + 1, 3) });
    zones.push({ depth: p.depth, svg: `<rect class="zone l${Math.min(p.depth + 1, 3)}" x="${fmt(p.x)}" y="${fmt(p.y)}" width="${fmt(p.w)}" height="${fmt(p.h)}" rx="8"/>` + (s.title ? `<text class="${s.state ? 'name' : 'zone-label'}" x="${fmt(p.x + 14)}" y="${fmt(p.y + 24)}">${esc(s.title)}</text>` : '') });
  }
  zones.sort((a, b) => a.depth - b.depth);

  for (const le of laid.edges ?? []) {
    const e = edges.find((x) => x.id === le.id);
    const src = e.src;
    const isFocal = focal.has(src.start) && focal.has(src.end);
    const cls = ['edge'];
    if (src.note) cls.push('link');
    else if (src.pattern === 'thick' || src.thickness === 'thick') cls.push('thick');
    else if (src.pattern === 'dotted' || src.pattern === 'dashed' || src.type === 'dependency' && src.pattern !== 'solid' || src.style === 'dashed') cls.push('dash');
    if (isFocal) cls.push('focal');
    for (const sec of le.sections ?? []) {
      const pts = [sec.startPoint, ...(sec.bendPoints ?? []), sec.endPoint];
      // ELK ends an edge on the bounding box; a decision is narrower than its
      // box, so pull each end onto the outline it actually touches.
      clipEnd(pts, 0, 1, shaped.get(src.start), pos.get(src.start));
      clipEnd(pts, pts.length - 1, pts.length - 2, shaped.get(src.end), pos.get(src.end));
      const endM = src.note ? null : markerFor(src.arrowTypeEnd ?? (kind === 'state' ? 'arrow_barb' : 'none'), isFocal);
      const startM = src.note ? null : src.arrowTypeStart && src.arrowTypeStart !== 'none' ? markerFor(src.arrowTypeStart, isFocal) : null;
      lines.push(`<path class="${cls.join(' ')}" d="${roundedPath(pts)}"${endM ? ` marker-end="url(#${endM})"` : ''}${startM ? ` marker-start="url(#${startM})"` : ''}/>`);
    }
    for (const l of le.labels ?? []) {
      labels.push(`<rect class="mask${surface(zoneBoxes, l.x + l.width / 2, l.y + l.height / 2)}" x="${fmt(l.x)}" y="${fmt(l.y)}" width="${fmt(l.width)}" height="${fmt(l.height)}" rx="3"/>` + textSvg(e.rows, l.x + l.width / 2, l.y + 2));
    }
  }

  for (const [id, s] of shaped) {
    if (s.kind === 'zone') continue;
    const p = pos.get(id);
    const cx = p.x + p.w / 2;
    const cy = p.y + p.h / 2;
    const f = focal.has(id) ? ' focal' : '';
    switch (s.kind) {
      case 'start':
        shapes.push(`<circle class="dot" cx="${fmt(cx)}" cy="${fmt(cy)}" r="7"/>`);
        break;
      case 'end':
        shapes.push(`<circle class="ring" cx="${fmt(cx)}" cy="${fmt(cy)}" r="9"/><circle class="dot" cx="${fmt(cx)}" cy="${fmt(cy)}" r="5"/>`);
        break;
      case 'choice':
        shapes.push(`<path class="node${f}" d="${polygonPath(outline(s, p))}"/>`);
        break;
      case 'bar':
        shapes.push(`<rect class="bar" x="${fmt(p.x)}" y="${fmt(p.y)}" width="${fmt(p.w)}" height="${fmt(p.h)}" rx="2"/>`);
        break;
      case 'diamond':
        shapes.push(`<path class="node${f}" d="${polygonPath(outline(s, p))}"/>` + textSvg(s.rows, cx, cy - measure(s.rows).h / 2));
        break;
      case 'note':
        shapes.push(`<rect class="node note" x="${fmt(p.x)}" y="${fmt(p.y)}" width="${fmt(p.w)}" height="${fmt(p.h)}" rx="4"/>` + textSvg(s.rows.map((r) => ({ ...r, cls: 'note-text serif' })), cx, cy - measure(s.rows).h / 2));
        break;
      case 'table': {
        const hh = measure(s.head).h + 16;
        shapes.push(`<rect class="node${f}" x="${fmt(p.x)}" y="${fmt(p.y)}" width="${fmt(p.w)}" height="${fmt(p.h)}" rx="6"/>` + textSvg(s.head, cx, p.y + 8) + (s.body.length ? `<line class="edge" x1="${fmt(p.x)}" y1="${fmt(p.y + hh)}" x2="${fmt(p.x + p.w)}" y2="${fmt(p.y + hh)}" style="stroke-width:1"/>` + textSvg(s.body, p.x + 14, p.y + hh + 6, 'start') : ''));
        break;
      }
      default: {
        const store = s.kind === 'store' ? ' store' : '';
        const rim = s.kind === 'store' ? `<line class="edge" x1="${fmt(p.x)}" y1="${fmt(p.y + 6)}" x2="${fmt(p.x + p.w)}" y2="${fmt(p.y + 6)}" style="stroke-width:1"/>` : '';
        shapes.push(`<rect class="node${store}${f}" x="${fmt(p.x)}" y="${fmt(p.y)}" width="${fmt(p.w)}" height="${fmt(p.h)}" rx="6"/>${rim}` + textSvg(s.rows, cx, cy - measure(s.rows).h / 2));
      }
    }
  }

  return {
    width: r4(laid.width),
    height: r4(laid.height),
    body: [...zones.map((z) => z.svg), ...lines, ...labels, ...shapes].join('\n'),
    names: [...shaped.entries()].filter(([, s]) => s.rows || s.head).map(([id]) => {
      const n = nodes.find((x) => x.id === id);
      return labelLines(n.label ?? id)[0] ?? id;
    }),
  };
}

// ---------------------------------------------------------------------------
// Sequence diagrams: laid out here, top to bottom, no graph engine needed.
// ---------------------------------------------------------------------------

function drawSequence(db, hints) {
  const L = db.LINETYPE;
  const P = db.PLACEMENT;
  const focal = new Set(hints.focal ?? []);
  const actors = [...db.getActors().values()];
  const names = new Set(actors.map((a) => a.name));
  for (const f of focal) {
    if (!f.split('->').every((n) => names.has(n))) {
      throw new Error(`focal names \`${f}\`, which is not an actor or From->To message of this diagram`);
    }
  }
  const index = new Map(actors.map((a, i) => [a.name, i]));
  const heads = actors.map((a) => {
    const rows = block(labelLines(unquote(a.description || a.name)), 'name', 14, 19, 180, { bold: true });
    const m = measure(rows);
    return { rows, w: r4(Math.max(m.w + 28, 88)), h: r4(m.h + 20) };
  });
  const msgs = db.getMessages();
  const arrows = new Set([L.SOLID, L.DOTTED, L.SOLID_CROSS, L.DOTTED_CROSS, L.SOLID_OPEN, L.DOTTED_OPEN, L.SOLID_POINT, L.DOTTED_POINT, L.BIDIRECTIONAL_SOLID, L.BIDIRECTIONAL_DOTTED]);

  // Column gaps: wide enough for the actor boxes, then for every label that
  // spans them.
  const gaps = actors.slice(1).map((_, i) => Math.max(heads[i].w / 2 + heads[i + 1].w / 2 + 32, 136));
  let rightPad = heads.length ? heads[heads.length - 1].w / 2 : 0;
  let leftPad = heads.length ? heads[0].w / 2 : 0;
  const need = [];
  for (const m of msgs) {
    if (arrows.has(m.type)) {
      const rows = block(labelLines(m.message), 'label', 12, 16, 200, {});
      m.rows = rows;
      const a = index.get(m.from);
      const b = index.get(m.to);
      const w = measure(rows).w + 36;
      if (a === b) need.push({ a, b: a + 1, w: w + 40 });
      else need.push({ a: Math.min(a, b), b: Math.max(a, b), w });
    } else if (m.type === L.NOTE) {
      m.rows = block(labelLines(m.message), 'note-text', 13, 18, 240, { mono: false });
      const w = measure(m.rows).w + 36;
      const a = index.get(m.from);
      const b = index.get(m.to ?? m.from);
      if (m.placement === P.RIGHTOF) need.push({ a, b: a + 1, w: w + 24 });
      else if (m.placement === P.LEFTOF) need.push({ a: a - 1, b: a, w: w + 24 });
      else if (a === b) {
        need.push({ a: a - 1, b: a, w: w / 2 + 16 });
        need.push({ a, b: a + 1, w: w / 2 + 16 });
      }
    }
  }
  need.sort((x, y) => x.b - x.a - (y.b - y.a));
  for (const { a, b, w } of need) {
    // A note left of the first actor needs room before the first column.
    if (a < 0) {
      leftPad = Math.max(leftPad, w);
      continue;
    }
    if (b > gaps.length) {
      rightPad = Math.max(rightPad, w);
      continue;
    }
    let have = 0;
    for (let i = a; i < b; i++) have += gaps[i];
    if (have < w) for (let i = a; i < b; i++) gaps[i] += (w - have) / (b - a);
  }
  const xs = [24 + r4(leftPad)];
  for (const g of gaps) xs.push(xs[xs.length - 1] + r4(g));
  const headH = Math.max(...heads.map((h) => h.h));
  const out = { boxes: [], frames: [], lines: [], top: [] };
  let y = 24 + headH + 28;
  const top = 24;

  // `box` groupings sit behind their actors.
  const boxes = db.getBoxes?.() ?? [];

  const stack = [];
  const acts = new Map();
  let number = null;
  let numbered = 0;

  const span = (fr) => {
    const lo = Math.min(...fr.cols);
    const hi = Math.max(...fr.cols);
    return { x: xs[lo] - Math.max(heads[lo].w / 2, 48) - 8 + fr.inset, x2: xs[hi] + Math.max(heads[hi].w / 2, 48) + 8 - fr.inset };
  };
  const touch = (...cols) => {
    for (const fr of stack) fr.cols.push(...cols.filter((c) => c !== undefined));
  };
  const frameKind = {
    [L.LOOP_START]: 'loop', [L.ALT_START]: 'alt', [L.OPT_START]: 'opt', [L.PAR_START]: 'par',
    [L.PAR_OVER_START]: 'par', [L.CRITICAL_START]: 'critical', [L.BREAK_START]: 'break', [L.RECT_START]: 'rect',
  };
  const frameEnd = new Set([L.LOOP_END, L.ALT_END, L.OPT_END, L.PAR_END, L.CRITICAL_END, L.BREAK_END, L.RECT_END]);
  const frameMid = new Set([L.ALT_ELSE, L.PAR_AND, L.CRITICAL_OPTION]);

  for (const m of msgs) {
    if (m.type === L.AUTONUMBER) {
      number = m.message?.visible === false ? null : (m.message?.start ?? 1);
      numbered = m.message?.step ?? 1;
      continue;
    }
    if (frameKind[m.type] !== undefined) {
      const kind = frameKind[m.type];
      const guard = labelLines(m.message).join(' ');
      stack.push({ kind, guard, y, cols: [], dividers: [], inset: stack.length * 8, level: Math.min(stack.length + 1, 3) });
      y += kind === 'rect' ? 12 : 40;
      continue;
    }
    if (frameMid.has(m.type)) {
      const fr = stack[stack.length - 1];
      if (fr) {
        y += 4;
        fr.dividers.push({ y, guard: labelLines(m.message).join(' ') });
        y += 32;
      }
      continue;
    }
    if (frameEnd.has(m.type)) {
      const fr = stack.pop();
      if (fr) {
        y += 4;
        if (fr.cols.length === 0) fr.cols.push(0, actors.length - 1);
        const { x, x2 } = span(fr);
        if (stack.length) stack[stack.length - 1].cols.push(...fr.cols);
        let svg;
        if (fr.kind === 'rect') {
          svg = `<rect class="node band l${fr.level}" x="${fmt(x)}" y="${fmt(fr.y)}" width="${fmt(x2 - x)}" height="${fmt(y - fr.y)}" rx="6"/>` +
            `<rect class="band-bar" x="${fmt(x)}" y="${fmt(fr.y + 6)}" width="3" height="${fmt(y - fr.y - 12)}" rx="1.5"/>`;
        } else {
          const tw = r4(textWidth(fr.kind, 12, { mono: true }) + 16);
          svg = `<rect class="node frag l${fr.level}" x="${fmt(x)}" y="${fmt(fr.y)}" width="${fmt(x2 - x)}" height="${fmt(y - fr.y)}" rx="6"/>` +
            `<path class="tab" d="M${fmt(x)},${fmt(fr.y + 20)} L${fmt(x)},${fmt(fr.y + 6)} Q${fmt(x)},${fmt(fr.y)} ${fmt(x + 6)},${fmt(fr.y)} L${fmt(x + tw)},${fmt(fr.y)} L${fmt(x + tw)},${fmt(fr.y + 14)} L${fmt(x + tw - 6)},${fmt(fr.y + 20)} z"/>` +
            `<text class="guard mono" style="font-size:11px;font-weight:600" x="${fmt(x + 8)}" y="${fmt(fr.y + 14)}">${esc(fr.kind)}</text>` +
            (fr.guard ? `<text class="guard" x="${fmt(x + tw + 10)}" y="${fmt(fr.y + 15)}">${esc(fr.guard)}</text>` : '');
          for (const d of fr.dividers) {
            svg += `<line class="life" x1="${fmt(x)}" y1="${fmt(d.y)}" x2="${fmt(x2)}" y2="${fmt(d.y)}"/>` +
              (d.guard ? `<text class="guard" x="${fmt(x + 10)}" y="${fmt(d.y + 18)}">${esc(d.guard)}</text>` : '');
          }
        }
        out.frames.push({ depth: stack.length, svg });
        y += 16;
      }
      continue;
    }
    if (m.type === L.ACTIVE_START || m.type === L.ACTIVE_END) {
      const a = m.from;
      if (m.type === L.ACTIVE_START) {
        if (!acts.has(a)) acts.set(a, []);
        acts.get(a).push({ y: y - 20 });
      } else {
        const open = acts.get(a)?.filter((o) => o.end === undefined).pop();
        if (open) open.end = y - 16;
      }
      continue;
    }
    if (m.type === L.NOTE) {
      const a = index.get(m.from);
      const b = index.get(m.to ?? m.from);
      const mm = measure(m.rows);
      const w = r4(mm.w + 28);
      const h = r4(mm.h + 16);
      let x;
      if (m.placement === P.RIGHTOF) x = xs[a] + 16;
      else if (m.placement === P.LEFTOF) x = xs[a] - 16 - w;
      else {
        const lo = Math.min(xs[a], xs[b]);
        const hi = Math.max(xs[a], xs[b]);
        const ww = Math.max(w, hi - lo + 64);
        x = (lo + hi) / 2 - ww / 2;
        touch(a, b);
        out.lines.push(`<rect class="node note" x="${fmt(x)}" y="${fmt(y)}" width="${fmt(ww)}" height="${h}" rx="4"/>` + textSvg(m.rows.map((r) => ({ ...r, cls: 'note-text serif' })), x + ww / 2, y + 8));
        y += h + 20;
        continue;
      }
      touch(a);
      out.lines.push(`<rect class="node note" x="${fmt(x)}" y="${fmt(y)}" width="${fmt(w)}" height="${h}" rx="4"/>` + textSvg(m.rows.map((r) => ({ ...r, cls: 'note-text serif' })), x + w / 2, y + 8));
      y += h + 20;
      continue;
    }
    if (!arrows.has(m.type)) continue;
    const a = index.get(m.from);
    const b = index.get(m.to);
    touch(a, b);
    const lh = measure(m.rows).h;
    const dashed = [L.DOTTED, L.DOTTED_CROSS, L.DOTTED_OPEN, L.DOTTED_POINT, L.BIDIRECTIONAL_DOTTED].includes(m.type);
    const head = [L.SOLID_CROSS, L.DOTTED_CROSS].includes(m.type) ? 'ahx'
      : [L.SOLID_POINT, L.DOTTED_POINT].includes(m.type) ? 'aho'
      : [L.SOLID_OPEN, L.DOTTED_OPEN].includes(m.type) ? null : 'ah';
    const both = [L.BIDIRECTIONAL_SOLID, L.BIDIRECTIONAL_DOTTED].includes(m.type);
    const isFocal = focal.has(`${m.from}->${m.to}`);
    const cls = `edge${dashed ? ' dash' : ''}${isFocal ? ' focal' : ''}`;
    const hd = head && isFocal && head === 'ah' ? 'ahf' : head;
    let numSvg = '';
    if (number !== null) {
      numSvg = `<circle class="num" cx="${fmt(xs[a])}" cy="${fmt(y + lh + 4)}" r="9"/><text class="num-text" x="${fmt(xs[a])}" y="${fmt(y + lh + 7.5)}" text-anchor="middle">${number}</text>`;
      number += numbered;
    }
    if (a === b) {
      const x = xs[a];
      const y1 = y + 4;
      const y2 = y1 + Math.max(lh, 16) + 12;
      out.lines.push(`<path class="${cls}" d="${roundedPath([{ x: x + 4, y: y1 }, { x: x + 40, y: y1 }, { x: x + 40, y: y2 }, { x: x + 6, y: y2 }], 6)}"${hd ? ` marker-end="url(#${hd})"` : ''}/>` +
        textSvg(m.rows, x + 50, y1 + (y2 - y1) / 2 - lh / 2, 'start') + numSvg);
      y = y2 + 24;
    } else {
      const ay = y + lh + 8;
      const dir = b > a ? 1 : -1;
      const x1 = xs[a] + dir * 5;
      const x2 = xs[b] - dir * 6;
      out.lines.push(`<rect class="mask${stack.length ? ` l${stack[stack.length - 1].level}` : ''}" x="${fmt((xs[a] + xs[b]) / 2 - measure(m.rows).w / 2 - 4)}" y="${fmt(y)}" width="${fmt(measure(m.rows).w + 8)}" height="${fmt(lh + 2)}" rx="3"/>` +
        textSvg(m.rows, (xs[a] + xs[b]) / 2, y) +
        `<line class="${cls}" x1="${fmt(x1)}" y1="${fmt(ay)}" x2="${fmt(x2)}" y2="${fmt(ay)}"${hd ? ` marker-end="url(#${hd})"` : ''}${both ? ' marker-start="url(#ah)"' : ''}/>` + numSvg);
      y = ay + 24;
    }
    // `->>+` also arrives as its own ACTIVE_START record, which opens the bar.
  }
  const bottom = y + 8;
  for (const [a, list] of acts) {
    for (const o of list) {
      const x = xs[index.get(a)];
      out.top.push(`<rect class="act" x="${fmt(x - 5)}" y="${fmt(o.y)}" width="10" height="${fmt((o.end ?? bottom - 8) - o.y)}" rx="2"/>`);
    }
  }
  const lifelines = actors.map((_, i) => `<line class="life" x1="${fmt(xs[i])}" y1="${top + headH}" x2="${fmt(xs[i])}" y2="${fmt(bottom)}"/>`);
  const headSvg = actors.map((a, i) => {
    const h = heads[i];
    const x = xs[i] - h.w / 2;
    const f = focal.has(a.name) ? ' focal' : '';
    return `<rect class="node${f}" x="${fmt(x)}" y="${top + (headH - h.h)}" width="${h.w}" height="${h.h}" rx="6"/>` + textSvg(h.rows, xs[i], top + (headH - h.h) + 10);
  });
  const boxSvg = boxes.map((bx) => {
    const cols = bx.actorKeys.map((k) => index.get(k));
    const lo = Math.min(...cols);
    const hi = Math.max(...cols);
    const x = xs[lo] - heads[lo].w / 2 - 12;
    const x2 = xs[hi] + heads[hi].w / 2 + 12;
    return `<rect class="zone" x="${fmt(x)}" y="${top - 16}" width="${fmt(x2 - x)}" height="${fmt(bottom - top + 24)}" rx="8"/>` +
      (bx.name ? `<text class="zone-label" x="${fmt(x + 10)}" y="${top - 4}">${esc(bx.name)}</text>` : '');
  });
  const width = r4(xs[xs.length - 1] + Math.max(rightPad, 60) + 24);
  out.frames.sort((p, q) => p.depth - q.depth);
  return {
    width,
    height: r4(bottom + 24),
    shift: boxes.some((b) => b.name) ? 16 : 0,
    // Lifelines run over the opaque frames, as UML draws them.
    body: [...boxSvg, ...out.frames.map((f) => f.svg), ...lifelines, ...out.top, ...headSvg, ...out.lines].join('\n'),
    names: actors.map((a) => labelLines(unquote(a.description || a.name))[0]),
  };
}

// ---------------------------------------------------------------------------
// Blocks, hashes and the markdown wrapper.
// ---------------------------------------------------------------------------

let mermaid;
async function loadMermaid() {
  if (mermaid) return mermaid;
  const dom = new JSDOM('<!doctype html><html><body></body></html>', { pretendToBeVisual: true });
  globalThis.window = dom.window;
  globalThis.document = dom.window.document;
  globalThis.Option = dom.window.Option;
  Object.defineProperty(globalThis, 'navigator', { value: dom.window.navigator, configurable: true });
  ({ default: mermaid } = await import('mermaid'));
  mermaid.initialize({ startOnLoad: false, securityLevel: 'loose' });
  return mermaid;
}

/// The hash a drawing records for the block it was drawn from.
export function sourceHash(code) {
  return createHash('sha256').update(code.replace(/\s+$/, '')).digest('hex').slice(0, 16);
}

/// The `%% draw: {...}` hints inside [code], or {}.
export function drawHints(code) {
  const m = /^\s*%%\s*draw:\s*(\{.*\})\s*$/m.exec(code);
  if (!m) return {};
  return JSON.parse(m[1]);
}

const KIND_WORDS = {
  flowchart: 'Flowchart',
  state: 'State machine',
  sequence: 'Sequence diagram',
  class: 'Class diagram',
  er: 'Entity relationship diagram',
};

/// Draws one mermaid [code] block as a complete SVG document.
export async function drawSvg(code, { slug, title }) {
  const m = await loadMermaid();
  const hints = drawHints(code);
  const diagram = await m.mermaidAPI.getDiagramFromText(code);
  const type = diagram.type;
  let kind;
  let drawn;
  if (type === 'sequence') {
    kind = 'sequence';
    drawn = drawSequence(diagram.db, hints);
  } else {
    kind = /state/.test(type) ? 'state' : /class/.test(type) ? 'class' : /^er/.test(type) ? 'er' : 'flowchart';
    const data = diagram.db.getData();
    data.direction = diagram.db.getDirection?.() ?? (/^\s*(flowchart|graph)\s+(\w+)/m.exec(code)?.[2]);
    const dirLine = /^\s*direction\s+(\w+)/m.exec(code)?.[1];
    if (!hints.dir && dirLine) data.direction = dirLine;
    drawn = await drawGraph(data, hints, kind);
  }
  const name = hints.title ?? title;
  const listed = drawn.names.filter(Boolean).slice(0, 6);
  const desc = `${KIND_WORDS[kind]}${listed.length ? ` covering ${listed.join(', ')}${drawn.names.length > listed.length ? ' and more' : ''}` : ''}.`;
  const shift = drawn.shift ?? 0;
  const w = drawn.width;
  const h = drawn.height + shift;
  return [
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 ${-shift} ${w} ${h}" width="${w}" height="${h}" role="img" aria-labelledby="${slug}-title ${slug}-desc" data-source-hash="${sourceHash(code)}">`,
    `<title id="${slug}-title">${esc(name)}</title>`,
    `<desc id="${slug}-desc">${esc(desc)}</desc>`,
    `<defs><style>${STYLE}</style>${MARKERS}</defs>`,
    `<rect class="bg" x="0" y="${-shift}" width="${w}" height="${h}" rx="10"/>`,
    drawn.body,
    '</svg>',
    '',
  ].join('\n');
}

/// The nearest markdown heading above line [line] of [lines], or the file name.
/// A `#` line inside a code fence is not a heading.
function headingAbove(lines, line, file) {
  let heading = null;
  let fence = null;
  for (let i = 0; i < line; i++) {
    const f = /^\s*(`{3,}|~{3,})/.exec(lines[i]);
    if (fence) {
      if (f && f[1][0] === fence[0] && f[1].length >= fence.length && /^\s*[`~]+\s*$/.test(lines[i])) fence = null;
      continue;
    }
    if (f) {
      fence = f[1];
      continue;
    }
    const h = /^#{1,6}\s+(.*?)\s*#*\s*$/.exec(lines[i]);
    if (h) heading = h[1];
  }
  if (heading === null) return basename(file, '.md').replace(/[-_]/g, ' ');
  return heading.replace(/[`*_]/g, '').replace(/\[([^\]]*)\]\([^)]*\)/g, '$1');
}

/// [title] as markdown image alt text.
function altText(title) {
  return title.replace(/[\\[\]]/g, '\\$&');
}

/// The hash recorded by the drawing at [svgPath], or null when there is none
/// or it is not a whole SVG document — a truncated file is redrawn.
function recordedHash(svgPath) {
  if (!existsSync(svgPath)) return null;
  const text = readFileSync(svgPath, 'utf8');
  try {
    const root = new JSDOM(text, { contentType: 'image/svg+xml' }).window.document.documentElement;
    return root.localName === 'svg' ? root.getAttribute('data-source-hash') : 'invalid';
  } catch {
    return 'invalid'; // not well-formed XML
  }
}

/// Where the drawing of block [n] (1-based) of [file] lives.
export function drawingPath(file, n) {
  return join(dirname(file), 'diagrams', `${basename(file, '.md')}-${n}.svg`);
}

/// The wrapper lines above a drawn block, or null when [lines] has none at
/// [fenceIndex] (0-based index of the opening fence). A block indented into
/// a list item carries its wrapper at the same indent.
function wrapperAbove(lines, fenceIndex) {
  // ![alt](path) / blank / <details> / summary / blank / ```mermaid
  const i = fenceIndex;
  const at = (k) => (lines[i - k] ?? '').trim();
  if (at(1) !== '' || at(2) !== SUMMARY || at(3) !== '<details>' || at(4) !== '') return null;
  const img = /^!\[(.*)\]\((.*)\)$/.exec(at(5));
  if (!img) return null;
  return { start: i - 5, alt: img[1], src: img[2] };
}

/// Checks (or, with [write], draws and rewrites) every block in [files].
/// Returns a list of problems; empty means every block has a current drawing.
export async function processFiles(files, { write = false, force = false, log = () => {} } = {}) {
  const problems = [];
  for (const file of files) {
    const { blocks, unclosed } = mermaidBlocks(file);
    for (const u of unclosed) {
      problems.push(`${file}:${u.line}: this fence is never closed, so no diagram below it can be drawn`);
    }
    if (blocks.length === 0) continue;
    let lines = readFileSync(file, 'utf8').split('\n');
    let offset = 0;
    let changed = false;
    for (const [i, b] of blocks.entries()) {
      const n = i + 1;
      const svgPath = drawingPath(file, n);
      const src = relative(dirname(file), svgPath);
      const hash = sourceHash(b.code);
      const fence = b.line - 1 + offset;
      const wrapper = wrapperAbove(lines, fence);
      const recorded = recordedHash(svgPath);
      const where = `${file}:${b.line}`;
      if (b.depth > 0) {
        problems.push(`${where}: a diagram inside a blockquote cannot be drawn — move it to the top level`);
        continue;
      }
      const title = drawHints(b.code).title ?? headingAbove(lines, fence, file);
      const stale = recorded !== hash;
      const alt = altText(title);
      const closeAt = b.end - 1 + offset; // closing fence, 0-based
      const unwrapped = wrapper === null || wrapper.src !== src || wrapper.alt !== alt;
      const unclosedDetails = wrapper !== null && (lines[closeAt + 1] !== '' || (lines[closeAt + 2] ?? '').trim() !== '</details>');
      if (!write) {
        if (recorded === null) problems.push(`${where}: no drawing at ${svgPath}`);
        else if (recorded === 'invalid') problems.push(`${where}: ${svgPath} is not a whole SVG document`);
        else if (stale) problems.push(`${where}: ${svgPath} was drawn from an older version of this block`);
        if (unwrapped) problems.push(`${where}: the block is not wrapped as ![${alt}](${src}) + <details>`);
        else if (unclosedDetails) problems.push(`${where}: the <details> around this block is not closed after its fence`);
        continue;
      }
      if (stale || force) {
        const slug = basename(svgPath, '.svg').replace(/[^a-z0-9-]/gi, '-').toLowerCase();
        try {
          const svg = await drawSvg(b.code, { slug, title });
          mkdirSync(dirname(svgPath), { recursive: true });
          writeFileSync(svgPath, svg);
          log(`drew ${svgPath}`);
        } catch (error) {
          problems.push(`${where}: could not draw: ${error.message}`);
          continue;
        }
      }
      const indent = /^ */.exec(lines[fence])[0];
      if (wrapper && unclosedDetails) {
        lines.splice(closeAt + 1, 0, '', `${indent}</details>`);
        offset += 2;
        changed = true;
      }
      if (unwrapped) {
        const wrapperLines = [`![${alt}](${src})`, '', '<details>', SUMMARY, ''].map((l) => (l ? indent + l : l));
        if (wrapper) {
          lines.splice(wrapper.start, 1, wrapperLines[0]);
        } else {
          lines.splice(closeAt + 1, 0, '', `${indent}</details>`);
          // A blank line must separate the opening wrapper from preceding text.
          const lead = lines[fence - 1] === '' ? [] : [''];
          lines.splice(fence, 0, ...lead, ...wrapperLines);
          offset += lead.length + wrapperLines.length + 2;
        }
        changed = true;
      }
    }
    if (changed) {
      writeFileSync(file, lines.join('\n'));
      log(`wrapped ${file}`);
    }
  }
  return problems;
}

/// The markdown files under [roots], each a directory or a .md file.
export function filesUnder(roots) {
  return roots.flatMap((r) => markdownFiles(r));
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const args = process.argv.slice(2);
  const write = !args.includes('--check');
  const force = args.includes('--force');
  const roots = args.filter((a) => !a.startsWith('--'));
  const repo = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
  const targets = roots.length ? roots : DRAWN_ROOTS.map((r) => join(repo, r));
  const problems = await processFiles(filesUnder(targets), { write, force, log: (s) => console.log(s) });
  for (const p of problems) console.error(p);
  if (problems.length) {
    console.error(`\ndiagrams: ${problems.length} problem(s). Run \`make diagrams\` to redraw.`);
    process.exit(1);
  }
  console.log(write ? 'diagrams: drawn' : 'diagrams: every block has a current drawing');
}
