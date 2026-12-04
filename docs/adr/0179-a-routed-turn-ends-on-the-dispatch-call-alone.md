# ADR 0179: A Routed Turn Ends on the Dispatch Call Alone

- Status: Accepted
- Date: 2026-12-04
- Concepts: [front agent](../../knowledge/features/front_agent.md)
- Amends: [ADR 0164](0164-the-companion-writes-her-answer-ui-blocks-then-prose.md), for a turn that routes

## Context

After ADR 0164 a turn that routes had three outputs in one model message:
the `dispatch` tool call, her line about it as prose beside the call, and
one `InboxWays` UI block per part that waits for the user's tap. The
routing eval (21 scenarios, 3 runs each, on the Mistral API, 2026-12-04)
showed that none of the companion's three models wrote all three reliably.

| Model | Passed | What went wrong |
|---|---|---|
| DeepSeek V4.1 Flash | 48 / 63 | Sent the call and nothing else: no line in 45 of 45 dispatches, no ways |
| Mistral Large 4 | 40 / 63 | Wrote the block and the prose first, then the call as text, or no call |
| GLM 5.3 Flash | 43 / 63 | The same, and arguments flattened or sent as JSON strings |

A model that has started writing prose rarely goes on to a tool call, and
one that calls a tool rarely writes beside it. Three smaller causes sat
behind the first:

- The validator refused dispatches that were right in substance: no
  `confidence`, miscounted offsets, a nested value sent as a string.
- After a `match_to_corpus` that found nothing, the next call was told to
  *call dispatch now*. Asked about a closed task, a model then sent its
  words to the nearest open one.
- One continuation per turn: a lookup followed by a refused dispatch got
  no repair, with a call still left.

## Decision

1. **The `dispatch` call carries everything a routed turn produces.** Its
   `say` is her one line about where things went. Each segment's `ways`
   are what a waiting part could become. No message is written beside it.
2. **`say` and `ways` are required by the schema.** A model fills what a
   schema requires far more reliably than what a prompt asks for. `ways`
   are kept only on a part that waits for the tap.
3. **The words place a segment.** The schema has no offsets; `text` is
   found in the pending message after the previous segment. `confidence`
   may be left out and then means a strong match.
4. **What a model evidently meant is read.** A flat single segment, a
   value sent as a JSON string, `type` for `kind`, an id copied with its
   kind prefix, arguments whose tail arrived inside `segments`, and one
   call per part in a single round are all one valid dispatch. A dispatch
   that names an unknown destination is still refused.
5. **A tool call written as text is not an answer.** It is logged, counts
   as a dispatch to repair, and is never shown or spoken.
6. **Every call left of the three gets an instruction** that fits what the
   last one did: the repair after a refused dispatch or no call, her
   answer after an answer lookup, otherwise only *go on from what the
   lookup returned*. An empty corpus match says what it means: the named
   task is closed or never existed.
7. **She no longer writes `InboxWays`.** The app composes it for an inbox
   card from the ways the dispatch stored. ADR 0164 stands for her answers.

## Consequences

- Same eval after the change, 29 scenarios (8 written after the rules were
  tuned and quoted nowhere in the prompt), 9 runs each: DeepSeek V4.1 Flash
  261 / 261, Mistral Large 4 259 / 261, GLM 5.3 Flash 257 / 261. The six
  misses are single runs: a category or a way left off a new task, a
  question where a new task was asked for, a task made ready without her
  line, a passing thought filed instead of answered, and one message with
  two owners sent as a call per part, which point 4 has read as one
  dispatch since.
- DeepSeek and Mistral Large now say a line with every dispatch. GLM 5.3
  Flash still leaves `say` out of about one dispatch in six: such a turn
  shows its cards without her words, as every DeepSeek turn did before.
- Her line beside a dispatch arrives as a tool argument, so it cannot be
  spoken while it streams. A routed line is one sentence; her answers, the
  long form, are still the message she writes.
- The prompt prefix changed (tool schema and rules), so provider caches
  start cold once.
- Dispatch records written before this change keep their offsets and read
  as before.
