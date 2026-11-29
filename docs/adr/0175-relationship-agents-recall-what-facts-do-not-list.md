# ADR 0175: Relationship Agents Recall What FACTS Do Not List

- Status: Accepted
- Date: 2026-11-29
- Concepts: [relationships](../../knowledge/features/relationships.md),
  [agent memory and compaction](../../knowledge/features/agents/memory-and-compaction.md)
- Implements: [ADR 0057](./0057-decade-scale-agent-memory.md) decision 1, for
  relationship agents; follows [ADR 0173](./0173-task-and-project-agents-recall-their-own-log.md)

## Context

A relationship agent reads a person through `RelationshipFactsRenderer`: the
newest ten check-ins, the newest notes, voice notes and photos of the
timeline, the pinned notes, and its own newest twenty observations. Everything
older stays stored and was never read again. A person followed for a year has
most of their history outside the prompt, and nothing in the prompt said so:
asked what was promised last winter, the agent could only answer from the ten
it saw.

Goal agents (ADR 0057, 0169), then task and project agents (ADR 0173), got a
bounded keyword-and-period recall over their whole record, and an index line
saying how much is not shown. Relationship agents were the kind left out, and
their contract is different: one response per wake, no turn after tool
results.

## Decision

1. **`search_relationship_memory`.** The shared schema, matching and rendering
   (`memory_search.dart`, `agentMemoryRecall`): by keyword, by a `from`/`to`
   period, or by id. Its corpus is the person's every check-in — how it
   happened, what the user set on it, its text and the words of its comments,
   recordings and photos — every timeline note, voice note and photo that has
   words, and the agent's own observations. A photo's words are its image
   analysis and its caption, as in FACTS. Meetings are not in it: FACTS
   already carry the plan.
2. **Offered only when there is history beyond FACTS**: more check-ins,
   notes, pinned notes, voice notes or photos than their section lists. With
   none, a recall could only return what the agent is already reading.
3. **FACTS say what is not listed.** After the check-in list: how many older
   check-ins there are and the date of the first. Without the count a model
   has no reason to look.
4. **One more turn, only after a recall.** The single-response contract keeps
   one exception: a batch that recalled memory gets one continuation turn to
   read the result. The system prompt names the exception in one clause and
   the tool description tells the model to call it alone first.
5. **The corpus is read when asked for.** The entries of every check-in and
   the image analysis of every photo are loaded on the first recall of a
   wake, not on every wake.
6. **A recalled check-in is evidence.** `create_and_link_task` accepts any of
   the person's check-ins as its `sourceCheckInId`, not only the listed ten.
   The dispatcher already resolved the source among all of them; the strategy
   was the narrower of the two, and refused the task a recall most naturally
   leads to — an old promise found unkept.
7. **Bounded as the other recalls are** (ADR 0173 decision 3): three calls a
   wake, a hit cut to 250 tokens and read whole by id, 1,500 tokens a result;
   every outcome is an answer, never an error that fails the batch.

## Consequences

- **Privacy.** Older check-ins and notes about a third party now reach the
  inference provider when the agent searches. It is the same provider, under
  the same consent, that already receives the newest ten on every wake; what
  changes is how far back a wake can reach, not who reads it. Contact
  channels stay out: the corpus is built from check-ins and timeline entries,
  never from `RelationshipData.contactChannels` (ADR 0041 §5).
- A wake that recalls costs one more model turn and up to three results of
  1,500 tokens.
- Only check-ins are counted in FACTS. Older notes, voice notes and photos
  are searchable and open the tool, but no line says how many there are.
- Nothing is digested yet: there is no summary of the older years, so the
  agent learns about them only by searching. Checked digests of its notes are
  the next step and need their own decision.

## Evaluation

Policy rule R22 and scenario `rc_recall_older_checkin`
([relationship-agent evaluations](../evaluations/relationship_agent_models/README.md)):
twelve check-ins, ten listed, and a question only the oldest answers. Run
live on 2026-11-29, three times each on `glm-5.3-flash`,
`deepseek-v4.1-flash-1017` and `mistral-large-4-0`: nine of nine searched the
winter by period, answered with the promise, and proposed the task from the
recalled check-in. The other 28 scenarios, run once per model with the changed
system prompt, are reported in that document.
