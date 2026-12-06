# ADR 0181: The Evening Plan Agent Leads a Chat of Planning Cards

- Status: Proposed
- Date: 2026-12-06
- Concepts: [evening plan](../../knowledge/features/daily_os_next/evening-plan.md)
- Supersedes: point 3 of [ADR 0180](0180-evening-plan-is-a-register-filled-by-taps.md), the half that makes the agent's questions fixed copy

## Context

ADR 0180 made the evening plan a register that taps fill: the app asked
fixed questions in a fixed order, and the agent only read spoken or typed
answers into the plan behind the scenes. That holds up as a register, but it
reads as a form with a voice field, not a conversation. The owner asked for
a real chat, in which the agent leads and puts the right cards in front of
the user, the way the companion's answers carry A2UI blocks
([ADR 0163](0163-chat-surfaces-are-a2ui-drawn-by-a2ui-flutter.md)).

Three things from ADR 0180 are worth keeping and are kept: a tap costs no
model call, the next step is a function of the register, and a session can
end only through the cards that settle it.

## Decision

1. **The chat is the record's `turns`, in order.** A turn is what the user
   said, the agent's words, or the app's own question. A turn may carry
   planning cards, stored as an A2UI v1.0 `createSurface` message of the
   planning catalog (`evening_plan.json`), so a draft reopens as the same
   conversation.
2. **The agent writes its turn.** The one pinned tool call of a spoken or
   typed answer gains `say`, the agent's words ending in the next question,
   and `show`, the cards drawn under them. `say` replaces the reply and the
   counted follow-up questions. `show` is checked against the plan the way
   every other field is: an unknown card, an estimate of no plan item and
   quick replies without words are dropped one by one.
3. **One tool call, not Express.** The companion writes Express in prose
   ([ADR 0164](0164-the-companion-writes-her-answer-ui-blocks-then-prose.md))
   so her words can be spoken while they stream. Here the plan fields need
   the tool call regardless, and a turn is short, so the cards ride in the
   same call: no second format, no second parse, one request.
4. **A card carries no data.** It names a component and at most an item id
   or reply words, and draws the plan as it stands. Only the latest showing
   of a step card is live: open while unanswered or opened again, folded to
   its answered line otherwise. An earlier showing reads as answered, without
   the way back in.
5. **The app asks what the agent leaves out.** After a tap, after a model
   turn and on open, `askOpenCard` appends the app's own turn with the open
   step's card when the chat has not shown that card last. The app's words
   are the step's localized question. Taps stay free, and no turn of the
   model can skip a step. Reopening a step whose card the chat never showed
   (a plan saved by words alone) asks that card at the end.
6. **New cards answer questions the steps do not.** `DayShape` shows the
   working day with its appointments, `PlanSoFar` shows the plan compactly,
   `Budget` shows the meter alone, and `QuickReplies` offers up to three
   short answers that are sent as the user's words, so each one is a model
   turn. Quick replies never stand beside a step card: two controls for one
   answer, one free and one not, would be the same choice twice.
7. **It is the front chat, not a copy of it.** The page draws its turns
   with the front chat's `AgentChatView` and its cards on the front chat's
   `FrontReplySurfaces`, with the planning catalog; quick replies are the
   front catalog's component. The page therefore lives in `front_agent`,
   which only the shell routes to; the planning logic stays in
   `daily_os_next`. A first build had its own thread, composer, surface host
   and quick-reply row, and was a second chat to maintain.
8. **A decision is on screen as a fact.** A model turn that changed the plan
   but showed no card shows `PlanSoFar`; the agent's paraphrase is not the
   record.

## Consequences

- A stored surface is immutable. A draft re-read after sync recreates a turn
  whose surface changed, and a surface the processor refuses is logged by
  its error code only and leaves the turn its words.
- The opener stays the app's own question: opening a session asks no model
  and works without one.
- A quick reply costs a model call, like typing the same words would. The
  card taps beside it do not.
- The model's history now shows which cards each turn showed, so it can tell
  what the user has in front of them.
- `isFollowUp` and its limit are gone from the record. An old draft's
  follow-up turns read as ordinary agent turns.
