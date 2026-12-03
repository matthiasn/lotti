---
name: maintain-knowledge
description: Keep the OKF knowledge bundle under knowledge/ true to the code — find the concepts a code change made wrong and fix them in the same change, or re-read a batch of concepts whose stale_after is coming due before it fails CI. Use when asked to "update the knowledge folder", "check the concepts for drift", "re-read the expiring concepts", "clear the OKF gate", or after changing runtime behaviour in lib/.
argument-hint: "[optional: 'due' for the coming-due batch, a base ref, or a path scope]"
---

# Maintain the knowledge bundle

The rules — frontmatter, staleness windows, the one-fact-one-home split, what the
validator enforces — live in
[knowledge/conventions/knowledge-bundle.md](../../../knowledge/conventions/knowledge-bundle.md).
**Read it first, every time.** This skill is only the workflow; it repeats none of
those rules, so where they seem to disagree, the convention wins.

There are two jobs. Pick by the argument: `due` means job 2, anything else (or
nothing) means job 1 against `origin/main`.

## Job 1 — a code change made concepts wrong

1. List what changed, outside the bundle — committed, staged, unstaged and
   untracked alike, since the concepts belong in the same change as the code:

   ```bash
   changed() {
     git diff --name-only "$(git merge-base origin/main HEAD)" -- "$@"
     git ls-files --others --exclude-standard -- "$@"
   }
   changed . ':!knowledge' ':!*.g.dart' ':!*.freezed.dart' | sort -u
   ```

2. Find every concept that cites a changed path or its directory — in `sources`,
   `resource` or a body link (all are relative paths that contain the repo path):

   ```bash
   for f in $(changed lib tool test | sort -u); do
     grep -rlF --include='*.md' "$f" knowledge
     grep -rlF --include='*.md' "$(dirname "$f")" knowledge
   done | sort -u
   ```

   Also look the feature up in the code-to-concept map in
   [knowledge/index.md](../../../knowledge/index.md): a concept can describe
   behaviour without citing the exact file that changed.

3. For each hit, read the concept against the **new** code, claim by claim. Fix
   every sentence the change made false, add what it made missing (a new state
   means the `stateDiagram-v2` gains it; never draw a state the code lacks), and
   delete what it removed. Do not touch claims you have not checked.
4. A renamed or deleted file is the case the validator catches; a changed
   *behaviour* behind an unchanged path is the case it cannot. Job 1 exists for
   the second.
5. Finish with the checklist below.

## Job 2 — a batch is coming due

1. List the concepts due within 14 days (the validator starts warning then):

   ```bash
   cutoff=$(date -d '+14 days' +%F 2>/dev/null || date -v+14d +%F)
   grep -rH --include='*.md' '^stale_after:' knowledge \
     | awk -v c="$cutoff" '{ if ($2 <= c) print $2, $1 }' | sort
   ```

   Siblings share a date on purpose — take the whole batch for that date, not
   one file.

2. Re-read each concept **against the code, claim by claim**: every class name,
   path, count, state, ordering and invariant. Grep for each named symbol; read
   the function before agreeing with a sentence about it. Use read-only Explore
   subagents for the sweep if the batch is large — one per concept — but make
   the edits yourself.
3. Correct the drift you find. **Moving the date without re-reading is not a
   re-read**; if a concept is genuinely unchanged, say so in the commit body.
4. Commit as `docs(knowledge): re-read the <batch> concepts against the code`,
   with a body listing per concept what was corrected — `e9b750333d` is the model.

## Checklist before committing (both jobs)

- `generated` bumped on every concept you rewrote — `by` is you (e.g.
  `claude-code/opus-5.5`), `at` is now in UTC. Never add `verified`.
- `stale_after` pushed out by the subject's window, **to the date its siblings
  carry** — never a fresh date of your own.
- `sources[].last_modified` refreshed for each source you re-read:
  `git log -1 --format=%ad --date=short -- <path>`. Add a source for any file
  your new prose now depends on.
- A structural change (concept added, removed, split, moved) gets a
  `knowledge/log.md` entry; a routine edit does not.
- A feature README that drifted into runtime detail is moved here, not
  duplicated.
- `make knowledge_check` passes — validator **and** Mermaid parse.
