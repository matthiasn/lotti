// Finds the mermaid blocks in markdown. Shared by the parse gate
// (check_mermaid.mjs) and the drawing tool (draw_diagrams.mjs), so both read
// exactly the same blocks.
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';

/// Every markdown file under `target`, which may be a directory or a single
/// file. The file form is not a convenience: handing this a path used to throw
/// a raw ENOTDIR stack trace, and checking one document at a time is exactly
/// what you want while fixing the diagrams it reports.
export function markdownFiles(target) {
  if (!statSync(target).isDirectory()) {
    // Returning [] here would let `check_mermaid.mjs README.txt` report
    // "0 blocks, 0 failed" and exit 0 — a false green in the one tool that
    // exists to prevent them.
    if (!target.endsWith('.md')) {
      throw new Error(
        `not a directory or a markdown file: ${target}\n` +
          'Pass a directory to scan, or a .md file to check on its own.',
      );
    }
    return [target];
  }
  return readdirSync(target).flatMap((entry) => {
    const path = join(target, entry);
    return statSync(path).isDirectory()
      ? markdownFiles(path)
      : path.endsWith('.md')
        ? [path]
        : [];
  });
}

// CommonMark fence forms, not just the canonical one. Matching `'```mermaid'`
// exactly meant a `~~~mermaid` or ````` ````mermaid ````` block was skipped in
// silence while the CI step claimed to have parsed every diagram — a false green
// in the one check that exists to prevent false greens.
// The leading-indent group is load-bearing: CommonMark allows a fence to be
// indented by at most **three** spaces. At four it is an indented code block — a
// literal example of a fence, not a fence — so trimming the indent away made a
// documented mermaid snippet indistinguishable from a real diagram.
const FENCE = /^( {0,3})(`{3,}|~{3,})\s*(\S*)/;

/// Whether `line` closes a block opened by `opener`: indented at most three
/// spaces, a **uniform** run of the opener's delimiter, at least as long, and
/// nothing else on the line.
///
/// The run must be uniform, not merely start with the right character: a mixed
/// `` `~~ `` after a ``` opener satisfied "first character matches, length is
/// enough" and closed the block, so the rest of the concept still rendered as
/// code while the checker reported success.
function closesFence(line, opener) {
  const match = /^ {0,3}(`+|~+)\s*$/.exec(line);
  if (match === null) return false;
  const run = match[1];
  return run[0] === opener[0] && run.length >= opener.length;
}

// One blockquote marker: up to three spaces of indent, `>`, and an *optional*
// single space or tab. The trailing space is optional in CommonMark, which is why
// the container is tracked as a **depth** rather than as literal prefix text — a
// body line may write `>flowchart TD` under an opener that wrote `> `.
const MARKER = /^ {0,3}>(?: |\t)?/;

/// How many blockquote markers `line` opens with.
function containerDepth(line) {
  let rest = line;
  let depth = 0;
  for (;;) {
    const match = MARKER.exec(rest);
    if (match === null) return depth;
    rest = rest.slice(match[0].length);
    depth += 1;
  }
}

/// Removes `depth` blockquote markers from `line`, whatever their spacing.
///
/// Tied to the opener's depth on purpose. Stripping `>` unconditionally meant a
/// **top-level** fence whose body contained a literal `` > ``` `` had that marker
/// stripped and then read as the close — so an unclosed fence was reported as a
/// clean block. CommonMark treats content inside a fence as literal; only the
/// container the fence was opened *under* is removed from its body.
///
/// **List-item containers are not modelled**: a fence indented past three spaces
/// inside a list item reads as an indented code block, so keep diagrams at the
/// top level of a document.
function stripDepth(line, depth) {
  let rest = line;
  for (let i = 0; i < depth; i++) {
    const match = MARKER.exec(rest);
    if (match === null) return rest;
    rest = rest.slice(match[0].length);
  }
  return rest;
}

/// Every top-level mermaid block in [file] — its file, the 1-based lines of its
/// opening and closing fence, its blockquote depth and its body — plus every
/// fence left open, which hides any diagram below it.
export function mermaidBlocks(file) {
  const blocks = [];
  const unclosed = [];
  const lines = readFileSync(file, 'utf8').split('\n');
  let opener = null;
  let openedAt = 0;
  let isMermaid = false;
  let depth = 0;
  const record = (end) => {
    if (isMermaid) {
      blocks.push({
        file,
        line: openedAt + 1,
        end: end + 1,
        depth,
        // Unwrap the container on the body too, or mermaid is handed `> > A --> B`
        // and reports "no diagram type detected" for a diagram that renders fine.
        code: lines
          .slice(openedAt + 1, end)
          .map((l) => stripDepth(l, depth))
          .join('\n'),
      });
    }
    opener = null;
    isMermaid = false;
    depth = 0;
  };
  for (let index = 0; index < lines.length; index++) {
    const line = lines[index];
    const trimmedEnd = line.replace(/\s+$/, '');
    // A fence opened inside a blockquote ends where the blockquote does: a
    // line without the opener's markers is outside both, so read it again
    // as the first line after the fence.
    if (opener !== null && depth > 0 && containerDepth(trimmedEnd) < depth) {
      record(index);
      index -= 1;
      continue;
    }
    if (opener === null) {
      // Outside a fence, a blockquote marker is a container: strip it, and
      // remember it so the body and the close are read in the same context.
      const candidate = containerDepth(trimmedEnd);
      const match = FENCE.exec(stripDepth(trimmedEnd, candidate));
      if (match) {
        opener = match[2];
        depth = candidate;
        openedAt = index;
        // Only the *outermost* fence counts: a mermaid fence shown as an example
        // inside a ````markdown block is documentation, not a diagram to parse.
        isMermaid = match[3].toLowerCase() === 'mermaid';
      }
      continue;
    }
    // Inside a fence, only the opener's own container is removed.
    if (closesFence(stripDepth(trimmedEnd, depth), opener)) record(index);
  }
  if (opener !== null) {
    // **Every** unclosed fence is reported, not only a mermaid one. An
    // unclosed ordinary fence swallows the rest of the file as literal code,
    // so any diagram below it is never extracted — and reporting only mermaid
    // openers meant that silently exited 0. That was survivable while the Dart
    // validator (which flags any unclosed fence) covered the same tree, but it
    // only runs over knowledge/, so docs/ had no such backstop.
    unclosed.push({ file, line: openedAt + 1, isMermaid });
  }
  return { blocks, unclosed };
}
