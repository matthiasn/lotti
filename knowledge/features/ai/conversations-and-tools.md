---
type: Feature Module
title: Conversations and tool calling
description: The reusable multi-turn loop behind every agent workflow — its turn limit, history trimming, tool-call ids and the streaming quirks it absorbs.
resource: ../../../lib/features/ai/conversation
tags: [ai, conversation, tool-calling, streaming, tla]
status: stable
generated: { by: codex/gpt-6, at: 2026-12-14T15:59:37Z }
stale_after: 2027-03-13
sources:
  - id: conversation
    resource: ../../../lib/features/ai/conversation
    title: ConversationRepository and ConversationManager
    last_modified: 2026-12-14
  - id: cache-key
    resource: ../../../lib/features/agents/workflow/agent_prompt_cache_key.dart
    title: Mistral prompt cache key scope
    last_modified: 2026-12-13
  - id: gemini-replay
    resource: ../../../lib/features/ai/repository/gemini_utils.dart
    title: Gemini request building and thought-signature replay
    last_modified: 2026-09-26
  - id: spec
    resource: ../../../specs/tla/ConversationLoop.tla
    title: The ConversationLoop TLA+ model
    last_modified: 2026-09-26
---

`ConversationRepository` and `ConversationManager` provide the reusable
multi-turn loop used by every agent-style tool-calling workflow: task, project,
event, day, goal and relationship wakes, and the template and soul evolution
chats.

![conversations and tools](diagrams/conversations-and-tools-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Caller as Agent workflow
  participant Repo as ConversationRepository
  participant Manager as ConversationManager
  participant Inference as InferenceRepositoryInterface
  participant Strategy as ConversationStrategy

  Caller->>Repo: sendMessage(...)
  Note over Repo: waits for any earlier send on this conversation
  Repo->>Manager: addUserMessage() (trims, counts the turn)
  loop while the strategy continues and canContinue()
    Repo->>Inference: generateTextWithMessages(history, turnIndex)
    Inference-->>Repo: streamed text, tool chunks, usage
    Repo->>Manager: addAssistantMessage(tool calls, signatures)
    Repo->>Strategy: processToolCalls(...)
    Strategy->>Manager: addToolResponse() per call
    Strategy-->>Repo: continue / wait / complete
    Repo->>Manager: addUserMessage(continuation prompt)
  end
  Repo->>Manager: answerPendingToolCalls()
```

</details>

## Context budgets

Before every opening, tool continuation and forced retry, the loop uses
[`ContextBudget.resolve`](../../../lib/features/ai/conversation/context_budget.dart)
to check whether the provider, endpoint and model have a measured window.
The loop estimates the JSON for the actual turn, including system and user
messages, tool pairs, the selected schemas, tool choice and thought signatures.
The estimate accounts for UUIDs and CJK text embedded in prose. AI domain
logging compares it with reported input and logs capacity, reserve, margin
and remaining tokens without prompt content. Unknown routes, including
local servers and moving aliases, only estimate when that log is enabled.

Verified routes leave 10% of the window for estimation error and provider
framing. An explicit positive completion limit also goes to the provider.
Otherwise, the loop sets aside 16,384 tokens for reasoning and the answer
without imposing a new output cap. The day agent supplies its effective
per-mode cap through its outer tracing wrapper.

A request that fits exactly can run. Above the limit,
`ContextBudgetExceeded` stops dispatch before opening an attribution session
or counting an attempt. The loop retains the assembled messages and the
usage from earlier calls. It records a content-free diagnostic in
`lastError` and propagates the error for workflows that own recovery.
The budget check never removes an approval, splits a tool round or switches
providers. The existing message-count limit still applies independently.

Each provider turn contributes one usage snapshot. `sendMessage` retains
the latest reported values within the stream for both the per-call
consumption event and the returned usage. A final accounting chunk can
have empty choices. A response containing only usage adds no assistant
message. [`InferenceUsage.sumCalls`](../../../lib/features/ai/model/inference_usage.dart)
counts each dispatched request once. A send blocked by the turn limit or
aborted before dispatch returns `InferenceUsage.skipped()` and leaves prior
measurements intact. A dispatched request without any usage returns null.
If any dispatched request lacks a cache count, the combined cache count
is unknown. Other reported totals and individual events remain available.

Task document and related report reads use `ToolResultPager` with 3,000
estimated tokens per response. Task and project memory recall use 1,500
and retain the three-call limit. Short results keep their original format.
Long results return a JSON `userData` fragment and, until the last page,
a `next` value to pass as `cursor` on the same read. A wake keeps only the
continuation digest and offset. A changed result invalidates the cursor.
On a verified route, the tool batch also shares the remaining allowance
through a Dart zone. Each page accounts for JSON escaping, the assistant
message and results already appended in the batch, leaving 256 tokens for
framing and the continuation. Earlier pages remain in the conversation.
The next request checks the actual tools and continuation again.

`CloudInferenceWrapper` adapts `CloudInferenceRepository` to
`InferenceRepositoryInterface`, so cloud and local providers participate in the
same loop without the loop knowing which is which.

## Mistral prompt cache routing

The Mistral message route forwards the wrapper's optional
`prompt_cache_key`. Project, event, day, goal and relationship workflows
compute it once per wake with
[`agentPromptCacheKey`](../../../lib/features/agents/workflow/agent_prompt_cache_key.dart).
The local profile's sync host ID keys an HMAC over the provider configuration
ID, resolved inference profile ID (null on direct routes) and agent ID.
Only the digest goes in the field. This separates even fixed planner IDs
across local profiles. If the host is unavailable, the wake proceeds without
a key. Other providers skip this lookup.

Tool continuations and report retries reuse the wrapper. Changes to wake
IDs, trigger tokens and prompt content leave the key stable, though reuse
still depends on a matching prefix and the provider's cache. Task and front
agents retain their existing agent ID keys.

# One send, as a state machine

![One send, as a state machine](diagrams/conversations-and-tools-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["RunningTools"]}
  [*] --> Queued: sendMessage
  Queued --> [*]: turn added, canContinue() false (lastError set)
  Queued --> Done: wake aborted before dispatch
  Queued --> Requesting: turn allowed and wake active
  Requesting --> [*]: stream error, rethrowInferenceErrors
  Requesting --> Done: stream error stored in lastError
  Requesting --> Done: usage only, no assistant message
  Requesting --> Done: reply without tool calls, or no strategy
  Requesting --> RunningTools: reply with tool calls
  RunningTools --> Done: strategy throws, completes or waits
  RunningTools --> Done: no continuation prompt
  RunningTools --> Done: continuation turn added, canContinue() false
  RunningTools --> Requesting: continuation turn added
  Done --> [*]: open tool calls answered, send returns
```

</details>

`Queued` waits until every earlier `sendMessage` on the same conversation has
returned; sends run one at a time, in the order they were made. Without that, a
second message could land between an assistant's tool calls and their results
while the tools run, which strict providers reject for the rest of the
conversation.

# The turn limit and trimming

- **`turnCount` counts the user turns ever added**, the opening message and
  every continuation prompt, since `initialize`. It never goes back.
  `canContinue()` is `turnCount < maxTurns`, checked after each user turn is
  added, so one send makes at most `maxTurns - 1` requests after its opening
  turn. Wakes pass `maxTurnsPerWake` (10 by default); evolution sessions keep
  the default of 20. The count is per conversation, so a send made after the
  loop used every turn would be refused at once. The task and event agents'
  forced `update_report` retry therefore passes `turnBudget: 1`: its own limit,
  counted from its own message, in place of `maxTurns`.
- **The history is trimmed to `maxHistorySize`** (100) whenever a user turn is
  added: the system prompt, a truncation notice, and the newest messages,
  cut so the retained tail opens on a user turn. A cut inside a tool round
  would otherwise leave tool results whose call was dropped, or an assistant
  tool call with no user turn before it, which Gemini rejects.
- Before the turn count was independent of trimming it counted the user
  messages left in the trimmed history. A round with `k` tool calls adds
  `k + 2` messages, so that count stopped growing and a wake calling nine tools
  a round never reached its limit; a task strategy continues until
  `update_report`, so the wake kept calling the model.

# Tool calls and their ids

- **Tool-call arguments are buffered per call** so streamed JSON is reassembled
  safely rather than parsed per chunk. A chunk with an id continues the call
  with that id, or starts a new call when the id is new (some providers number
  every call 0); a chunk without an id, or with an empty one, continues the call
  at its index.
- **Ids the loop synthesizes are turn-scoped**, `tool_turn<turn>_<n>` from
  `turnCount`: for Gemini-style multi-call chunks, which arrive complete and
  without ids, and for an OpenAI-style call without one. The Gemini adapters
  synthesize the same format from the turn index the loop passes them. Because
  the turn never goes back, no id repeats in a conversation.
- **Gemini thought signatures are stored in `ConversationManager`, keyed by
  tool-call id, and replayed on later turns** — that is why the ids must not
  repeat: a reused id overwrites an earlier call's signature, and Gemini's
  request builder maps each tool result back to its function name by id.
  Signatures of trimmed turns stay in the map but are no longer sent.
- **Every tool call gets a result.** When the loop ends with calls of its last
  round unanswered — a strategy threw part-way, returned without answering, or
  there was no strategy — `answerPendingToolCalls` records an error result for
  each, so the next message on the conversation is still well-formed.

The protocol is model-checked in
[`ConversationLoop`](../../../specs/tla/README.md#conversationloop--the-multi-turn-tool-calling-loop):
bounded rounds, termination, unique tool-call ids, and that every request opens
on a user turn with each tool call and result paired.

The strategy layer is what makes the loop reusable: `TaskAgentStrategy`,
`ProjectAgentStrategy`, `EventAgentStrategy` and `EvolutionStrategy` each decide
which tools short-circuit locally, which are deferred as proposals, and when the
conversation is complete. See [task agents](../agents/task-agents.md) for the
richest example.
