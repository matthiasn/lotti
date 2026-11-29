# ADR 0173: Task and Project Agents Recall Their Own Log

- Status: Accepted
- Date: 2026-11-29
- Concepts: [agent memory and compaction](../../knowledge/features/agents/memory-and-compaction.md),
  [task agents](../../knowledge/features/agents/task-agents.md),
  [project and event agents](../../knowledge/features/agents/project-and-event-agents.md)
- Implements: [ADR 0057](./0057-decade-scale-agent-memory.md) decision 1, for
  the agents it left out

## Context

A task or project agent reads its history as a summary of the oldest part of
its log and the newest entries verbatim (ADR 0017). The folded entries stay
stored — compaction is never destructive — and are never read again. The
summary is the only thing that stands for them, and the long-log run
([agent log summary](../evaluations/agent_log_summarizer.md)) showed what
that is worth: at best a sentence for a decision, and until ADR 0172 sometimes
nothing.

`AgentLogCompactor.searchLog` already reads the whole log, folded part
included. The day agent's `search_memory` and the goal agents'
`search_goal_memory` use it (ADR 0057 decision 1). Task and project agents —
the two kinds whose prompt *is* the compacted log, and the two that run for
months on one subject — had no way to ask.

## Decision

1. **Task and project agents get `search_memory`.** The shared tool, schema
   and rendering (`memory_search.dart`), over the agent's own log: captured
   entries, its observations and — for a task agent — the resolved proposal
   verdicts its wake renders. By keyword, by a `from`/`to` period, or by id.
2. **Offered only when there is folded history.** The fact is the active
   summary checkpoint: with none, the whole log is in the prompt and a recall
   could only return what the agent is reading. For a task agent it is a
   `TaskAgentWakeFacts` gate decided on every wake, like the related-task
   tools; for a project agent a flag on its tool list.
3. **Bounded as the goal agents' recall is.** Three calls a wake; a hit cut
   to 250 tokens, read whole by id; 1,500 tokens a result.
4. **Every outcome is an answer.** Nothing found, the cap reached, a search
   that failed: each is the tool's result, never an error that fails the
   batch.
5. **No continuation rule is added.** Both agents already take further turns
   until they report, so the next turn reads what the recall returned.

## Consequences

- One more tool in the prompt of a wake whose log has been folded, and up to
  three recalls of 1,500 tokens on a wake that uses them.
- The agent decides when to look. Nothing tells it which older periods
  exist; that index belongs with bounding the summary, which this precedes.
- Not run live: no evaluation scenario gives a task or project agent a folded
  log and a question the summary cannot answer.
