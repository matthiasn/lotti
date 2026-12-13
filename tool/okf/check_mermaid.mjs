// Parses every ```mermaid block in the knowledge bundle with Mermaid itself.
//
// The Dart validator cannot do this: Mermaid has no Dart parser, so a diagram
// that never renders is invisible to `make okf_check`. Three broken diagrams
// shipped that way before this existed. One trap caused all three: **`;`
// terminates a statement**, so a semicolon in a label ends it there and the
// remainder is reparsed. (`:=` was once blamed for this and is innocent —
// `A --> B: id := joinId` parses fine against the pinned mermaid.)
//
// Parsing alone is not enough for that trap, which is why this script also
// inspects the built diagram: in a state diagram the split usually *succeeds*,
// silently rendering the remainder as extra state nodes. One real label —
// `dedupe payload by contentDigest; append messagePayload link; retract
// vanished sources` — parsed clean and produced six nodes instead of one.
//
// Usage: node tool/okf/check_mermaid.mjs [path...]
// Defaults to `knowledge`. Each path is a directory to scan or a single `.md`
// file to check; anything else is rejected rather than silently scanning
// nothing. Several roots can be given, because the same trap is invisible in
// any markdown the build does not parse: two broken ADR diagrams shipped while
// this gate watched only the knowledge bundle, and twelve more sat under
// `docs/`.
// Exits 0 when every block parses and renders the nodes it declares, 1 otherwise.
import { markdownFiles, mermaidBlocks } from './mermaid_blocks.mjs';
import { JSDOM } from 'jsdom';

// Mermaid needs a DOM even to parse. jsdom is enough — no browser, no headless
// Chromium, so this stays runnable in CI without a 150 MB download.
const dom = new JSDOM('<!doctype html><html><body></body></html>', {
  pretendToBeVisual: true,
});
globalThis.window = dom.window;
globalThis.document = dom.window.document;
globalThis.SVGElement = dom.window.SVGElement;
globalThis.Element = dom.window.Element;
// Node 25 exposes `navigator` as a getter-only global, so assignment throws.
Object.defineProperty(globalThis, 'navigator', {
  value: dom.window.navigator,
  configurable: true,
});

const { default: mermaid } = await import('mermaid');
mermaid.initialize({ startOnLoad: false, securityLevel: 'loose' });

const roots = process.argv.slice(2);
if (roots.length === 0) roots.push('knowledge');

// A bad root is a usage error, not a crash: report it the way every other
// failure here is reported rather than as a raw Node stack trace.
let targets;
try {
  targets = roots.flatMap((dir) => markdownFiles(dir));
} catch (error) {
  console.error(`\nmermaid: ${error.message}`);
  process.exit(1);
}

const blocks = [];
let unclosed = 0;
for (const file of targets) {
  const result = mermaidBlocks(file);
  blocks.push(...result.blocks);
  // **Every** unclosed fence is reported, not only a mermaid one: an unclosed
  // ordinary fence swallows the rest of the file as literal code, so any
  // diagram below it is never extracted.
  for (const open of result.unclosed) {
    const kind = open.isMermaid ? 'mermaid' : 'code';
    console.error(
      `unclosed ${kind} fence: ${open.file}:${open.line}` +
        (open.isMermaid ? '' : ' — hides any diagram below it'),
    );
    unclosed++;
  }
}

/// Node ids that only exist because a statement was split.
///
/// A `;` in an unquoted label ends the statement, and the remainder is reparsed —
/// in a state diagram it usually becomes extra *states*, so the block parses
/// clean and renders wrongly. Any id carrying a `;` is that split, and nothing
/// legitimate produces one: a real id cannot contain the separator, and a
/// semicolon inside a quoted label or a `note` body never reaches the node list.
export function phantomNodes(diagram) {
  let data;
  try {
    data = diagram.db?.getData?.();
  } catch {
    return []; // diagram types without a node view (sequence, etc.)
  }
  return (data?.nodes ?? [])
    .map((n) => String(n.id ?? n.label ?? ''))
    .filter((id) => id.includes(';'));
}

/// State ids that are built without a shape, which GitHub's renderer rejects
/// with "No such shape: undefined".
///
/// A `note right of X` that comes before any line declaring `X` creates the
/// state from the note alone, and a state created that way never gets its
/// shape: the block parses clean and the checker saw nothing, while GitHub
/// showed an error box. Declaring the state first — a transition, or a `state`
/// line — fixes it.
export function shapelessNodes(diagram) {
  let data;
  try {
    data = diagram.db?.getData?.();
  } catch {
    return [];
  }
  return (data?.nodes ?? [])
    .filter((n) => !n.isGroup && n.shape === undefined)
    .map((n) => String(n.id ?? n.label ?? ''));
}

let failed = 0;
for (const block of blocks) {
  const where = `${block.file}:${block.line}`;
  try {
    await mermaid.parse(block.code);
  } catch (error) {
    failed++;
    const detail = String(error?.message ?? error)
      .split('\n')
      .slice(0, 6)
      .join('\n      ');
    console.error(`\nFAIL ${where}\n      ${detail}`);
    continue;
  }
  // Parsed — now check it renders what it declares.
  try {
    const diagram = await mermaid.mermaidAPI.getDiagramFromText(block.code);
    const phantoms = phantomNodes(diagram);
    if (phantoms.length > 0) {
      failed++;
      console.error(
        `\nFAIL ${where}\n      a \`;\` split a statement: this parses but ` +
          `renders phantom node(s) ${phantoms.map((p) => `\`${p}\``).join(', ')}` +
          `\n      Use a comma. A semicolon terminates the statement.`,
      );
    }
    const shapeless = shapelessNodes(diagram);
    if (shapeless.length > 0) {
      failed++;
      console.error(
        `\nFAIL ${where}\n      state(s) ` +
          `${shapeless.map((s) => `\`${s}\``).join(', ')} have no shape, ` +
          `which GitHub renders as "No such shape: undefined"` +
          `\n      A note must come after a line that declares its state.`,
      );
    }
  } catch {
    // Building the diagram can fail for reasons parse tolerates; parse is the
    // contract this gate promises, so do not fail the run on it.
  }
}

console.log(
  `\nmermaid: parsed ${blocks.length} block(s) in ${roots.join(', ')} — ` +
    `${failed} failed, ${unclosed} unclosed`,
);
process.exit(failed + unclosed === 0 ? 0 : 1);
