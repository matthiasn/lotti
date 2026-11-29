# ADR 0172: A Cut or Collapsed Log Summary Is Refused

- Status: Accepted
- Date: 2026-11-29
- Concepts: [agent memory and compaction](../../knowledge/features/agents/memory-and-compaction.md)
- Amends: [ADR 0017](./0017-deterministic-log-compaction.md) — what a fold may
  store

## Context

A summary checkpoint replaces the log prefix it covers: the folded entries
are not read again (ADR 0017). `AgentLogLlmSummarizer` wrote it with a
completion capped at 2,048 tokens and refused one thing only, an empty
response.

Driven through twelve folds of a busy log on three models
([the run](../evaluations/agent_log_summarizer.md)), that lost history on all
three. Mistral Large 4 returned no text from the second fold on, so nothing
was compacted. DeepSeek Flash v4.1 stored a summary that had collapsed from
355 words to 129, and once to nine. `glm-5.3` let the summary grow to 1,067
words and then stored it cut at the cap, losing the newest four folds.

The cap covers the reasoning of a model that reasons before it answers; the
summary has no bound of its own; and nothing told a cut completion from a
whole one.

## Decision

1. **The completion cap is 8,000 tokens.** Room for a reasoning model to
   think and still write the summary. All three models keep every decision
   through twelve folds at it.
2. **A completion the provider cut at the cap is refused.**
   `generateTextChecked` reports a finish reason of `length`; the summarizer
   throws on it. A cut summary is not a shorter summary: it is the whole of
   the agent's older history with its end missing. Every provider says so:
   Melious and Mistral pass the provider's own finish reason through, and the
   Gemini and Ollama adapters now turn `MAX_TOKENS` and a `done_reason` of
   `length` into the same finish.
3. **A summary under half of what it was given is refused.** A fold adds to
   the running summary. One that comes back at less than half the words of
   the summary it was handed has dropped history, not condensed it.
4. **A refused fold stores nothing.** It is the existing "no compaction this
   wake": the entries stay in the verbatim tail, the earlier checkpoint stays
   active, and the next wake tries again.

## Consequences

- A fold may spend up to 8,000 completion tokens where it spent 2,048.
- Compaction can stall where it used to lose: a summary that has outgrown the
  cap is refused on every wake, and the tail grows past its trigger. On the
  run's log that is some fifty folds away. It is the visible form of a limit
  the single running summary has always had; bounding the summary is not
  decided here.
- The half rule would refuse a fold that rightly dropped most of a summary —
  a log whose notes were nearly all superseded at once. None was seen; the
  cost of refusing one is a wake's compaction.
- `generateText` is unchanged for its other callers. The goal check-in
  summary and digest calls keep their caps and do not yet ask whether they
  were cut.
