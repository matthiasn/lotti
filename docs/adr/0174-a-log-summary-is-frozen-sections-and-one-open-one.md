# ADR 0174: A Log Summary Is Frozen Sections and One Open One

- Status: Accepted
- Date: 2026-11-29
- Concepts: [agent memory and compaction](../../knowledge/features/agents/memory-and-compaction.md)
- Amends: [ADR 0017](./0017-deterministic-log-compaction.md) — the shape of a
  checkpoint's text; its coverage and selection are untouched
- Replaces, for the event log: the hierarchy
  [ADR 0057](./0057-decade-scale-agent-memory.md) decision 3 proposed

## Context

A summary checkpoint held one running text. Every fold handed the whole of it
back to the model, with the newly folded entries, to be written again.

Two things follow, and the long-log run measured both
([agent log summary](../evaluations/agent_log_summarizer.md)). The text grows
with the log — 56 to 97 words a fold on a busy one, with nothing to stop it —
and a rewrite of everything is where history is lost: cut at the completion
cap, or collapsed to a fraction of what it was given. ADR 0172 refuses those
results, which turns loss into a stall: a summary that has outgrown the cap
is refused on every wake and nothing more is compacted.

ADR 0057 proposed a hierarchy above the running summary: quarters folded into
epoch summaries, epochs into years. That is more rewriting of summaries by
models, which is the step that fails.

## Decision

1. **A summary is sections.** Frozen ones, oldest first, and one open
   section. A checkpoint's payload stores them (`summarySections`,
   `summaryOpen`, `summaryOpenFrom`) beside the text a prompt shows.
2. **A fold rewrites only the open section.** The model is given the open
   section's text and the folded entries, a batch of at most 12,000 tokens at
   a time. Frozen sections are carried from checkpoint to checkpoint by code.
   No model is handed one again, so it cannot be cut, collapsed or drift.
3. **An open section past 600 words is frozen**, with the days its entries
   entered the log, and the next fold starts a new one from the entries
   alone. 600 is the size every model in the run rewrote without loss. The
   days are capture time, not when an entry was written: that is what
   `search_memory` filters a period by, so a section's days are days a recall
   can ask for, and they never run backwards when an old note is captured
   late.
4. **A prompt shows the newest sections it has room for.** Frozen sections
   newest first within 3,000 tokens — the newest always — then the open one,
   each under its days. When older ones do not fit, one line says how many
   there are, what days they cover, and that `search_memory` reaches
   everything in them (ADR 0173).
5. **Nothing changes until a section is frozen.** With none, the summary is
   its open text, byte for byte the single running summary it was.
6. **One checkpoint, as before.** A checkpoint still covers a log prefix up
   to a cutoff, is still selected by the longest valid prefix, and still dies
   when a late event sorts before its cutoff (ADRs 0017, 0071). Only its text
   has structure. `summaryText` remains the rendered text, so a build from
   before this reads a new checkpoint as it always has, and a checkpoint from
   before this is one open section of its whole text.

## Consequences

- What a wake reads of its older history is bounded: about 3,000 tokens of
  frozen sections, an open section of at most 600 words and a fold's growth,
  and one line. Before, it grew without limit.
- A fold costs the same however old the log is: it reads one section, not
  the whole summary.
- **Old sections leave the prompt.** A decision from a section no longer
  shown is in the agent's view only if it searches. The index line tells it
  there is something to search; nothing keeps an early decision always in
  view. If that proves to matter, the answer is a small keyed store of
  standing decisions (ADR 0057 decision 1 has one for goal agents), not a
  summary of summaries.
- A checkpoint invalidated by a late arrival is rebuilt from the whole log,
  as before, and its sections with it: a batch at a time, freezing as they
  fill. Rebuilding only the sections after the late event would be cheaper
  and is not done.
- The stall ADR 0172 left is gone: the model never rewrites more than one
  section, so the summary cannot outgrow the completion cap.
- Run on three models, twelve folds and 120 planted decisions each: every
  model holds all 120, with the first section frozen at the seventh to tenth
  fold. Twelve folds freeze one section, which fits the prompt, so sections
  leaving the prompt is held by unit tests, not by a live run.
