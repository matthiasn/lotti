---
type: Feature Module
title: Daily OS Planning Chat
description: Each day's plan as one persisted conversation with that day's planner agent — the turn, the wake that answers it, the pane beside the day, the card a draft or a change waits on until it is saved, and the evening banner and planning goal around it.
resource: ../../../lib/features/daily_os_next/agents/service/day_planner_chat_service.dart
tags: [daily-os, planning-chat, day-agent, evening-plan, banner, goal-follow]
status: draft
generated: { by: claude-code/opus-5.6, at: 2026-12-29T23:50:00Z }
stale_after: 2027-03-06
sources:
  - id: service
    resource: ../../../lib/features/daily_os_next/agents/service/day_planner_chat_service.dart
    title: DayPlannerChatService — a turn and the wake that answers it
    last_modified: 2026-12-29
  - id: context
    resource: ../../../lib/features/daily_os_next/agents/service/day_agent_chat_context_service.dart
    title: DayChatContext — what a chat wake sees
    last_modified: 2026-12-27
  - id: controller
    resource: ../../../lib/features/daily_os_next/state/day_planner_chat_controller.dart
    title: DayPlannerChatController and the open state
    last_modified: 2026-12-29
  - id: pane
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_planner_chat_pane.dart
    title: DayPlannerChatPane, DayPlannerChatPage and the proposals
    last_modified: 2026-12-29
  - id: opener
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_planner_opener.dart
    title: DayPlannerOpener — the planner speaks first in an empty chat
    last_modified: 2026-12-27
  - id: briefing
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_planner_briefing.dart
    title: DayPlannerBriefing — the day at the head of the chat
    last_modified: 2026-12-27
  - id: missed
    resource: ../../../lib/features/daily_os_next/state/day_missed_work_provider.dart
    title: dayMissedWorkProvider — work whose time went by unrecorded
    last_modified: 2026-12-27
  - id: goal-offer
    resource: ../../../lib/features/daily_os_next/logic/day_goal_offer.dart
    title: goalOfferFor — the goal that is behind and its place on the day
    last_modified: 2026-12-28
  - id: adr-0233
    resource: ../../../docs/adr/0233-the-planner-offers-a-goal-that-is-behind.md
    title: ADR 0233 — The planner offers a place for a goal that is behind
    last_modified: 2026-12-28
  - id: adr-0232
    resource: ../../../docs/adr/0232-the-planner-chat-knows-the-day.md
    title: ADR 0232 — The planner chat knows the day
    last_modified: 2026-12-27
  - id: task-row
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_chat_task_row.dart
    title: DayChatTaskRow — a task the planner made, with its category selector
    last_modified: 2026-12-07
  - id: plan-card
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_plan_card.dart
    title: DayPlanCard — a draft or changes, saved as one
    last_modified: 2026-12-27
  - id: plan-drafts
    resource: ../../../lib/features/daily_os_next/agents/service/day_agent_plan_drafts.dart
    title: DayAgentPlanDrafts — a drafted day stored until it is saved
    last_modified: 2026-12-27
  - id: adr-0231
    resource: ../../../docs/adr/0231-a-drafted-day-waits-for-save.md
    title: ADR 0231 — A day drafted in the chat waits until the user saves it
    last_modified: 2026-12-27
  - id: reply-catalog
    resource: ../../../lib/features/agents/ui/a2ui/agent_reply_catalog.dart
    title: The shared agent reply catalog the chat draws its replies from
    last_modified: 2026-12-07
  - id: strategy
    resource: ../../../lib/features/daily_os_next/agents/workflow/day_agent_strategy.dart
    title: reply_to_user in the day agent's strategy
    last_modified: 2026-12-27
  - id: persistence
    resource: ../../../lib/features/daily_os_next/agents/workflow/day_agent_persistence.dart
    title: The reply row a chat wake writes
    last_modified: 2026-12-07
  - id: prompts
    resource: ../../../lib/features/daily_os_next/services/evening_plan_prompts.dart
    title: EveningPlanPrompts — the banner and the planning goal
    last_modified: 2026-12-06
  - id: prompt-providers
    resource: ../../../lib/features/daily_os_next/state/evening_plan_prompt_providers.dart
    title: Settings, the evening reminder and the banner source
    last_modified: 2026-12-06
  - id: record
    resource: ../../../lib/classes/evening_plan.dart
    title: The retired evening-plan record, still decoded
    last_modified: 2026-12-04
  - id: adr-0181
    resource: ../../../docs/adr/0181-each-days-plan-is-a-chat-with-its-planner.md
    title: ADR 0181 — Each day's plan is a chat with its planner
    last_modified: 2026-12-06
  - id: task-proposals
    resource: ../../../lib/features/daily_os_next/agents/service/day_agent_task_proposals.dart
    title: DayAgentTaskProposals — a task the chat proposes, created on Create
    last_modified: 2026-12-07
  - id: task-proposal-card
    resource: ../../../lib/features/daily_os_next/ui/widgets/day_chat_task_proposal.dart
    title: DayChatTaskProposal — Create task or Skip, and the category before it
    last_modified: 2026-12-07
  - id: adr-0182
    resource: ../../../docs/adr/0182-day-chat-proposes-tasks-for-the-user-to-create.md
    title: ADR 0182 — The day chat proposes tasks for the user to create
    last_modified: 2026-12-07
---

A day's plan is a conversation with that day's agent
(`day_agent:dayplan-YYYY-MM-DD`, see [agent identities](agent-identities.md)).
The user says what the day needs; the planner answers in the chat with a draft
or with changes, and [a card](#the-plan-card) holds them until the user saves. Evening planning is tomorrow's chat; a check-in during the day
is one more message in today's. ADR 0181 records the decision; ADR 0182
has a new task proposed for the user to create rather than made; ADR 0231 has a
drafted day wait for Save.

# A turn

![A turn](diagrams/planning-chat-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
    participant U as Pane / controller
    participant S as DayPlannerChatService
    participant R as agent repository (sync)
    participant W as WakeOrchestrator
    participant A as DayAgentWorkflow
    U->>S: send(day, text)
    S->>R: agentMessagePayload + agentMessage(kind user)
    S->>U: notifyUiOnly — the turn shows at once
    S->>W: enqueueManualWake(day_chat_message:<id>, planning_day:<dayId>)
    W->>A: chat wake
    A->>A: DayChatContext → <day_chat>
    A->>R: draft_day_plan or propose_plan_diff
    A->>R: reply_to_user row (operationId = the turn)
    W-->>S: runCompletions(runKey)
    S-->>U: done, or DayChatTurnException
```

</details>

- **The turn is durable before the answer.** The controller empties the
  composer when the user sends. `send` stores the payload and the `user`
  message, notifies the UI, then waits for the wake's `runCompletions` event
  with its own run key. Meanwhile the thread shows the turn as the user's
  bubble, with the typing dots under it.
- **A failed wake keeps the turn.** `DayChatTurnException` carries the stored
  `messageId` and the wake's `cause`. The controller shows Retry, which
  answers that stored turn again (`answer`) rather than storing it twice.
  The stored turn is already in the thread, so its words stay out of the
  composer. A turn that never got stored goes back into an empty composer,
  and Retry sends it again.
- **A failed turn says why.** Beside Retry the pane names what the user can act
  on: no finished answer (`MissingChatReplyException`, or the output limit), no
  model (`DayAgentNoModelException`), a planner that is paused or ended (`WakeRefusedError`), no
  chat for the day (`DayHasNoChatException`). Everything else goes through
  `agentTurnFailureLabel`, which every agent chat shares: the provider's own
  words, a timeout, no connection, or null for the generic line. The log gets the
  exception's type only, since its text can hold the user's words.
- **After every successful turn** the controller calls
  `EveningPlanPrompts.onDayPlanned(day)`; it does nothing unless the day has a
  plan now.
- **A past day kept by the coordinator has no chat.** Its owner is
  `daily_os_planner`, whose log spans every day; `chatAgentIdFor` refuses it.
  Today and the days ahead always have
  [an agent of their own](agent-identities.md#day-forward-cutover-no-migration).

# What a chat wake sees and does

`DailyOsPlannerWakeContext.isChatWake` is true when the trigger tokens carry
`day_chat_message:` ids. The workflow then loads `DayChatContext` and adds it
as the `<day_chat>` prompt section:

| Field | From |
|-------|------|
| `pendingUserMessages` | the turns this wake answers |
| `dialogue` | up to `dayChatDialogueLimit` (20) earlier turns, through `loadAgentChatMessages` |
| `preferredName` | the name set in *Settings → Daily OS*, when there is one |
| `appointments` | the day's events still on, by start |
| `leftovers` | the previous day's carry-over, once that day has begun |
| `openTasks` | the user's open work as the capture wake's corpus has it — due on the plan day first, so the limit cannot drop it, then overdue, then in progress — with estimates and blockers (`buildTaskCorpusSnapshot`, `readOpenTaskCorpus`) |
| `dueTasks` | the ids of the `openTasks` due on the plan day's local date (`planDate`), without those the user left out (`leftOut`): the day's non-negotiables. A task that fell due earlier is overdue, not due ([ADR 0198](../../../docs/adr/0198-overdue-work-is-not-due-today.md)) |
| `fitsAvailable` | every unblocked task of `dueTasks`, whether the day has room or not, and nothing else: overdue, undated and in-progress work goes in only when the user names it; empty when the day has no time left |
| `categories` | the live, active categories the agent may touch (`allowedCategoryIds`; all when empty), `{id, name}` by name; private ones follow the device's privacy toggle (`getAllCategories`) |
| `missedTasks` | the open tasks of today's plan whose every block has ended with no time recorded on them that day (`missedTaskIds`), `{taskId, title}` in plan order; empty for any other day |
| `goalsBehind` | today only: the goals that are behind and that today can still move, least time left first ([below](#a-goal-that-is-behind)): title, count, and the open next step or habit; no check-in and no note. One whose next step sits in a category the agent may not see is left out |
| `leaveAt` | when the user leaves, read from the plan and the unsaved draft ([below](#when-the-user-leaves)); absent when it does not say |
| `leftOut` | the tasks the user decided to leave out: left open at a save (`leftOpenTaskIds`), or taken off a waiting draft's card |
| `planLive`, `plan` | the day plan as saved; live once its day has begun, or when a legacy plan was committed |
| `unsavedDraft` | the draft waiting on its card, as saving it would leave the day (`blocks`), and what the user took off (`userTookOff`) |

The prompt's day-chat rules tell the planner to act before it answers:
`draft_day_plan` with the complete block list while `planLive` is false,
`propose_plan_diff` once it is true — `draft_day_plan` on a live plan is refused
and says so — then `reply_to_user` exactly once. Neither changes the plan: both
return a `changeSetId`, and a change asked of an unsaved draft is a new draft
that replaces it. When the user says how the day went, the planner keeps it with
`write_day_summary` — for today or yesterday only, by the wall clock, so an
older day's chat cannot rewrite its note; there is no sign-off and
no Shutdown ([ADR 0184](../../../docs/adr/0184-a-day-plan-needs-no-sign-off.md)).
What the user dictated for it stays as a recording
([below](#what-was-said-about-the-day)).
Where they disagree with the general planning guidance, the chat rules win:

- **Work is planned as tasks.** A block for work in `openTasks` carries its
  `taskId` and lasts its estimate; `match_to_corpus` (whose matches carry
  `estimateMinutes` too) finds what the list lacks, and only then
  `propose_task` proposes one, in the `categories` entry whose name fits;
  the closest when none clearly does, named in the reply so the user can
  change it. It creates nothing (see [A proposed task](#a-proposed-task)), so
  the reply never says the task exists, and the planner places its block by
  title with no `taskId`. The tool refuses a category id that is not allowed
  or does not exist (deleted, or never synced to this device), so no task is
  proposed in a category nobody sees. No day-agent tool creates a task.
- **Due work comes first, unasked.** Every task of `dueTasks` goes in every
  plan the chat drafts, named or not, at its estimate or 30 minutes. It is
  left out only when the user said to, in whatever words, when the day cannot
  hold it, or when it is blocked (the reply says by what). The planner then
  sets `dueLeftOpen` on the draft, and the card shows what has no slot. On a
  live plan, a due task the plan lacks is added in the planner's proposed
  change.
- **Otherwise, what the user names is the plan.** Other open work goes in
  the reply's one question rather than in the plan. When they name nothing,
  the planner plans exactly `fitsAvailable`, which is the due work alone. A
  long overdue backlog never fills the day by itself.
- **No invented times, no redrafting to fit.** A task has a fixed time only
  when the user gave one or an appointment carries it; a day over capacity is
  said in the reply, not redrafted.
- **A change to what the plan lacks is asked about**, never made to
  something else in its place.
- **Pushback, once.** A request that works against the day — more work than
  the time left, a deadline left out, a clashing fixed time — is still made,
  and the reply says what it costs and offers one alternative; when the user
  keeps their choice, the planner does not argue again. Any hour of the day
  can be planned, earlier ones of today included: a time the user names is
  kept even when it has passed, so they can plan the morning late or record
  what they did ([ADR 0183](../../../docs/adr/0183-any-hour-of-the-day-can-be-planned.md)).
  With no categories at all it proposes no task and asks the user to add one.
- **Missed work gets a decision.** Asked to replan the rest of the day, the
  planner moves or drops every one of `missedTasks` and leaves the work still
  ahead where it is. Nothing recorded is not the same as not done, so it asks
  rather than says so.
- **A goal is planned only when asked.** `goalsBehind` is there for a yes to
  the app's offer. The planner never raises a goal itself, adds one block for
  it — the next step's task, or a block titled like the habit, with no task —
  and neither judges nor counts planning it as progress.

The model broke these rules however plainly the prompt put them, so a chat
draft is checked before it is written (`DayChatContext.checkDraft`, called by
`DayAgentStrategy`, which refuses the call with the reason):

- `askedFor` says which request the draft answers: `named` or `dayPlanned`.
- For `named`, every task block but a due one quotes in `userWords` the
  user's words that asked for it. The quote must occur in one of their chat turns and share a
  word (by its first four letters) with the task's own title, so "let's plan
  tomorrow" carries nothing in.
- For `dayPlanned`, every task block comes from `fitsAvailable`, so a draft
  that pulls overdue or undated work forward is refused, and so is a blocked
  due task. With no unblocked work due, no appointment and time left, an
  empty draft is refused too, since the writer would reject it. The planner replies without a draft, names what blocks
  any due task, and asks which work to plan. That reply is held once, then
  stands.
- A block with a `userTime` — the time the user gave it — starts then.

A draft or a proposed change that runs past the time the user leaves, or a
draft that forgets that time, is refused once per wake with the reason
(`DayChatContext.checkLeaving`); the same call then passes, since the user may
have asked for just that. Late work a proposed change does not touch is left
alone, unless the change is what sets the leaving time.

Due work is asked for apart from these rules (`missingDueWork`), **once per
wake and never insisted on**: a draft that lacks an unblocked task of `dueTasks`
goes back a single time, unless it says `dueLeftOpen` or the day has no time
left to plan (`availableMinutes` null, or 0 once its planning window has
closed). No check can tell that "leave the rest open" covers a task, so the
card shows what has no slot and the user decides.

`blocks` is read as the writer reads it (`objectListArg`, so a JSON-encoded
string counts); what it cannot read is left for the writer to refuse.

A reply that follows no plan change in the wake — no draft, no proposal — is
held once rather than delivered: the model is told to make the change first if
one was asked for, and a later `reply_to_user` replaces it; if it only
answered a question, the held reply stands. It is held, not refused, so a
forced last request cannot end the wake with no answer.

The strategy keeps one reply (a held one may be replaced once) as its
`chatReply`: the words, the up to three `quick_replies` the model offered for a
question with a few likely answers (`dayChatQuickReplies`: trimmed, each once),
and the ids of the change sets and task proposals it proposed this wake, of
which one at most is a draft: the last.
The workflow writes it as an
`action` row with `toolName: reply_to_user`, the wake's run key and
`operationId` set to the first answered turn, under ids derived from the run
(`dayChatReplyId`), so a retried write lands once. Its payload holds the words
(`text`) and the surface that draws them (`surface`, `dayChatReplySurface`): an
A2UI `createSurface` of the shared agent reply catalog — `Text`, then
`Proposals` with the change sets and task proposals the turn proposed, then
`QuickReplies` — each left out when the turn has none. (Replies written before
ADR 0182 also carry `MadeTasks`, the ids of tasks the chat made; they still
draw.) The app writes the ids; the model only names options. A chat wake that stops
without `reply_to_user` is asked once more with only that tool offered and
forced, as a drafting wake is for `draft_day_plan`; if it still does not
answer, the wake fails (`MissingChatReplyException`) and the turn shows Retry
instead of passing as answered.

A chat wake is never skipped as a stale planning day: the user asked.

# The pane

![The pane](diagrams/planning-chat-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Docked"]}
    [*] --> Docked: wide window, no choice yet
    [*] --> Closed: narrow window, or no inference route
    Closed --> Docked: Plan, wide window
    Closed --> Page: Plan, narrow window
    Docked --> Closed: close
    Page --> Closed: back
```

</details>

For today and the days ahead the pane is headed by `DayPlannerBriefing`: the
companion (when she is switched on), what is planned now and next, and a line
of counts — leaving time, due work done, recorded time, goals met. It is
counted from the plan, `dayTallyProvider` and the recorded time, never written
by a model, and is rewritten when a block starts or ends. It is large in an
empty chat and small once there are messages; then the bust shows only on a
phone, where the chat covers the day's own companion, and she gives way to
large text. Its height is capped and it scrolls within that.

![The pane](diagrams/planning-chat-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
    state "Asks about fixed appointments" as Unplanned
    state "Asks where missed work should go" as Missed
    state "Offers a place for a goal that is behind" as Goal
    state "Asks about leaving, or what to change" as Planned
    state "Conversation" as Thread
    [*] --> Unplanned: no plan
    [*] --> Missed: a plan with missed work
    [*] --> Goal: a plan with a goal behind
    [*] --> Planned: any other plan
    Goal --> Planned: "Not today"
    Goal --> Thread: yes, or another message
    Unplanned --> Thread: first message
    Missed --> Thread: first message
    Planned --> Thread: first message
```

</details>

An empty chat for today or a day ahead opens with the planner speaking
first, drawn at once from local data with no wake: `DayPlannerOpener`, the
view's `emptyState`. What it asks follows the plan. With a plan it says how
full the day is, in the figures of the day's own summary, and asks whether the
user has to leave at a set time; that answer needs a time, so its reply starts
in the composer instead of being sent. When work was missed
(`dayMissedWorkProvider`, the same rule the planner is told) it names that work
and offers "Replan the rest of today" (`DayPlannerMissedWork`). Once there are
messages, the same question appears under the thread for work whose time ended
after the last one. The Agenda marks the same tasks "No time recorded".
With nothing missed and a goal behind, it offers that goal a place instead of
asking about leaving.

Without a plan it names the open tasks due on the day
(`dayOpenDueTasksProvider`, earliest due first; five, then a count), says it plans
those in first, and asks about fixed appointments. "No fixed appointments,
plan my day" is one tap away as a suggested quick reply, sent as the user's
own first turn — which the planner answers with a `dayPlanned` draft; typed
appointments are the other answer. A past day keeps the plain empty line.

`DayPlannerChatPane` is the shared `AgentChatView` over the day agent's turns
(`voiceFirst`, so the composer is the recorder; its takes go through
`settingsDefaultDictationTargetProvider`, the Settings default profile's
transcription slot, never a discovered on-device engine), headed by the title, an internals button
(`AgentInternalsPanel` for the day's agent, `perDayAgentIdForDate`) and, when
it can close itself, a close button. Each planner reply has a read-aloud
button (`SummaryReadAloudButton`) beside its words, put there by
`_SpokenReply` around the `prose` of the view's `replyBodyBuilder`,
while read-aloud is switched on and a voice can speak: the planner profile's
read-aloud model, as the day briefing uses, else the on-device voice.

A reply with a stored surface (`AgentChatMessage.surface`, read by the chat
projection) is drawn through the front chat's own pieces: one
`AgentReplySurfaces` of `agentReplyCatalog` over the thread, and the view's
`replyBodyBuilder` putting each reply's `A2uiSurface` in an
`AgentReplyScope`. A created task proposal, and an older reply's `MadeTasks`,
draw as `DayChatTaskRow`s: the task's
category as the shared `CategoryCrumb`, so a task filed in the wrong category
moves right there (and gets the new category's agent if it has none), over the
task's `LinkedTaskRow`, which opens it; the row reads the task live and reads
it again after a move; the pane keeps every made task's preview watched while
it is open, so a row scrolled back draws at once instead of collapsing while it
reloads. A tapped quick reply is sent as the user's next turn in
its own words, not while a turn is in flight. The replies are drawn only while
theirs is the thread's last message (`AgentReplyScope.showQuickReplies`): once
the user has answered, the history keeps the words alone.
`Proposals` lists what the turn proposed (the strategy reads each
`changeSetId` from the output of `draft_day_plan` and `propose_plan_diff` and each `proposalId` from
`propose_task`'s): each is a `DayChatProposal`. An id with the `day_task:`
prefix is a task proposal and draws as a `DayChatTaskProposal` (below); any
other is a draft or a plan change, read by id through `planDiffProvider`,
decided or not, and drawn as a [`DayPlanCard`](#the-plan-card) under the reply
that made it. Under the thread, `_ProposedChanges` shows the card of each
pending set no reply carries (proposed outside the chat), capped at a third of
the screen so the thread keeps the pane. `propose_plan_diff` drops a move that
leaves its block as it is, so no card asks about nothing, and refuses a proposal
made only of such moves. `PlanDiffChange.itemIndex` is the change's index among
the stored set's items, and `pendingPlanDiffsForDay` keeps decided items in
place for that reason: renumbering would change the wrong one.

`dayPlannerChatOpenProvider` holds whether the user opened or closed the
chat — in memory, and across days, so stepping to tomorrow keeps it. Until
they do either it is null, and the Day page reads that as open where the chat
docks and Daily OS has an inference route, closed otherwise. The Day page docks the pane
in a right column when the window is wide enough and pushes
`DayPlannerChatPage` otherwise; see [UI surfaces](ui-surfaces.md#the-planning-chat).

Ways in:

- the Day footer's **Plan**;
- the route `/calendar/plan/:date`, which selects the day, opens the chat and
  goes back to `/calendar` — the banner, the Day menu's "Plan tomorrow" and
  the settings section use it;
- a retained recording's **Use** on the Day page, which sends its words;
- the Front door's day action, which sends the words to today's chat and opens
  it (see [front agent](../front_agent.md)).

# A goal that is behind

`dayGoalOfferProvider` picks at most one goal for today's plan, from the
reading the Goals page uses (`goalHomeSettledEntriesProvider`), so the two
cannot disagree. `goalsBehind` keeps the goals that are behind and that today
can still move — an open next step, or a habit open today — and puts the one
with the least time left first: a period's last day or the step's due date; a
rolling window has no last day. `goalOfferFor` takes the first that no block of
the plan holds yet and finds its place: after the first block still ahead with
room behind it, or else the next free start. It needs the step's estimate, or
`goalOfferMinutes`; work, the leaving time and the day's capacity all bound it.
Without room, the offer says so.

`DayPlannerGoalOffer` draws it, in the opener or under the thread. It waits
while work was missed, a draft or change is to be saved, a turn is on its way
or failed, or the last reply has replies to tap. A question in its words alone
does not hold it back: most replies end in "Anything else?". Either answer is
stored first (`DayPlanData.askedGoalId`, through `settleGoalOffer`): no goal is
offered again that day, on any device. A "Not today" that cannot be stored says
so and stays; an accepted offer is sent either way. "Yes, add it" then sends "Add … after …" as the
user's own turn, and the planner's change waits on its card; "Not today" sends
nothing. Saving the block records nothing on the goal.

The planner reads the goals as the open chat holds them
(`dayAgentWorkflowProvider`), so a turn answered without the chat open may be
told of none. [ADR 0233](../../../docs/adr/0233-the-planner-offers-a-goal-that-is-behind.md)
says why the app asks and not the model.

# When the user leaves

The plan remembers it as an ordinary block: a `buffer` from that time until the
day ends (`PlannedBlockX.isLeaving`, `leaveTimeOf`). So it syncs, shows on the
timeline, and is drafted, taken off, saved and undone like any block. In a draft
that still waits it counts already (`planBlocksAfter`), until its row is taken
off. It is no work:
it takes no capacity in the day's totals or `scheduledMinutes`, the time left
to plan ends at it, and only its first hour stays open on the timeline.
[ADR 0232](../../../docs/adr/0232-the-planner-chat-knows-the-day.md) says why
it is not a field of its own.

# The plan card

![The plan card](diagrams/planning-chat-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Saved"]}
    [*] --> Waiting: draft_day_plan or propose_plan_diff
    Waiting --> Waiting: row taken off, put back, or slot filled
    Waiting --> Saved: Save
    Waiting --> Discarded: Discard, every row off
    Waiting --> Replaced: a newer draft
    Saved --> Waiting: Undo
    Discarded --> Waiting: Undo
    Replaced --> [*]
```

</details>

`DayAgentPlanDrafts.propose` stores a chat's draft as a change set with the id
prefix `plan_draft:`, on the plan's id. Its items are the `add_block`,
`move_block` and `drop_block` changes from the saved plan (nothing, on an
unplanned day) to the drafted one, so a draft and `propose_plan_diff` share
their storage, their merge between devices and the card. The first item also
carries the drafted day's capacity, label and energy bands
(`PlanItemArgs.draft`), and what the user had taken off the draft it replaces.
There is one waiting draft per day; the older ones' items are retracted.

- **A row** is one change by the clock: its time, with the old one struck above
  a move, and its title. On a draft, a time the user did not give reads "Time
  suggested" (`PlanItemArgs.userTimed`, from the block's `userTime`). × sets
  `PlanItemArgs.removed` on the stored item, so another device sees it too; the
  row stays, struck, with *Put back*.
- **Due work without a slot** (drafts only) is counted from
  `dayOpenDueTasksProvider` minus the tasks of `PlanDiff.resultingBlocks` and
  the plan's `leftOpenTaskIds`. The strip names two of them. *Fill* offers the
  first free stretch of 15 minutes or more between two blocks, from now on, that
  one of them fits, and lists those that do; a pick adds an item
  (`fillSlot`).
- **Save** (`acceptPlanDiff`) applies every row still on the card in one
  transaction, rejects the others, creates the plan when the day has none, and
  writes the counted tasks to `DayPlanData.leftOpenTaskIds`. It then calls
  `EveningPlanPrompts.onDayPlanned`.
- **Undo** puts back the plan and the items. Saving records on each item the
  block as it was (`before`) and as it left it (`after`). On the first it
  records the ids it left open, those left open earlier that it gave a slot, and
  whether it created the plan, so undoing the save of a first draft removes the
  plan. `canUndo` is false for sets without that record, while a newer draft
  waits, and once a block it changed is no longer as `after` says: Undo never
  overwrites a later save or edit.
- **A device on an older build** decides the rows one by one, which leaves the
  set `partiallyResolved`. A draft in that state still waits:
  `pendingPlanDiffsForDay` returns it, its open rows can be edited, and a newer
  draft retires them.
- **Keep as draft** folds the card (`keptPlanCardsProvider`, in memory). It
  writes nothing.

The Day page draws the kept `added` rows of every waiting set on its timeline
as blocks with `TimeBlock.unsaved`: a dashed outline with no fill or stripe that
cannot be edited, renamed or moved. They are in no total, no agenda and no
briefing. A moved or dropped block stays as saved, because two of it on one lane
could not be read. While the chat is closed, a pinned row above the tabs says
"Draft not saved", with *Review* opening the chat. The head of the chat says the
same while the day has no saved plan.

# A proposed task

![A proposed task](diagrams/planning-chat-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Created"]}
    [*] --> Pending: propose_task
    Pending --> Pending: category changed
    Pending --> Created: Create task
    Pending --> Skipped: Skip
    Created --> [*]
    Skipped --> [*]
```

</details>

`propose_task` (`DayAgentTaskProposals.propose`) writes one change set keyed
to the day, not the plan: id `day_task:<uuid>`, `taskId` the day id
(`dayplan-YYYY-MM-DD`), one item with tool `create_task` and the title,
category id and, when given, estimate, due date and reason as its args.
Plan-diff reads filter on the plan's id, so they never see it.

**The task is due on the day being planned**, by its end, unless the planner
passes `dueDate` for another date the user named. Only a calendar date is
accepted: in a chat on the 29th about the 31st, "today" can mean either, so the
tool refuses it and the planner names the date. Work proposed while looking back
on a day gets none by default, or it would be overdue from the start; a date the
user named still counts.

`DayChatTaskProposal` reads it through `taskProposalProvider` and draws it as
a `TaskProposalCard` — "New task", the title, the category and why — with
Create task and Skip. While it waits, its category is a chip that opens
the category picker, without its Clear row; the pick rewrites the item's
`categoryId` (`recategorize`, refused for a category the day agent may not
use, once decided, or once a failed Create already made the task). While a
verdict or a category is being saved the chip is no control and the card
sends no second write. `propose_task` is offered to chat wakes only.

Create (`resolve` with `create: true`) checks the category again — it may
have been deleted while the proposal waited — then creates the task through
`DayAgentBlockActions.createTask`, the same path as making a block a task.
The task's id is derived from the proposal's (UUID v5 of its id), and
`createTask` returns a task that already has that id as it is, so a Create
retried after its verdict failed to save makes no second task and starts no
second agent; a task of that id the user deleted meanwhile is refused, not
brought back. A new task gets
the category's default profile, then the category's default agent started on
it (`assignCategoryDefaultTaskAgent`, not awaited for content). Create then ties
every block of the plan with no task whose title matches the proposal's
(trimmed, case ignored) to the new task — never one the user linked meanwhile
— and writes the task id into each pending `add_block` of that title, so
a save after Create links it, records the task id in the item's
`createdTaskId`, and the card becomes that task's `DayChatTaskRow`. Skip
creates nothing. Either verdict sets the item confirmed or rejected and
writes a `changeDecision` in the same transaction; a decided proposal is
refused a second verdict.

# The evening banner

The "Plan tomorrow" banner is a `goalNudge` row owned by the planner agent,
id `evening_plan_nudge:<dayId>:start` — one per plan day, the same on every
device. It is not the planning goal's banner: that goal's own sweep would
retire it the moment its day is done, and a goal banner opens the goal rather
than the chat.

![The evening banner](diagrams/planning-chat-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
    [*] --> Raised: raiseStart — reminder time, or a followed goal done
    Raised --> [*]: the plan day has a day plan (onDayPlanned)
    Raised --> [*]: stale at plan-day midnight (04:00 when raised after midnight)
```

</details>

- **One prompt per evening.** `raiseStart` does nothing when the plan day
  already has a day plan or the banner exists.
- A tap opens `/calendar/plan/<date>`.
- Rows of the retired `resume` and `morning` kinds may still arrive by sync
  from an older device; they open the same chat and fade at their stale time.

`activeEveningPlanNudgesProvider` is the third entry of
`nudgeBannerSourcesProvider`, registered in `app_bootstrap.dart` — see
[banner nudges](../nudges.md).

# What was said about the day

Most of what is dictated here is an instruction. Some of it is how the day
went, and that is worth hearing again. Only the planner can tell the two
apart, so the audio waits for its answer in `DayRecapKeeper`
([day_recap_keeper.dart](../../../lib/features/daily_os_next/services/day_recap_keeper.dart)).

![What was said about the day](diagrams/planning-chat-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> InDraft: dictated into the box
  InDraft --> Deleted: the box is cleared
  InDraft --> Waiting: sent
  Waiting --> Recording: write_day_summary keeps it
  Waiting --> Unsaved: it could not be stored
  Unsaved --> Unsaved: the next try fails too
  Unsaved --> Recording: tried again as a turn starts or ends
  Waiting --> Deleted: answered without keeping it
  Waiting --> Deleted: another message instead of Retry
  Waiting --> Waiting: the turn failed, Retry
```

</details>

- **It is kept** when `write_day_summary` says `toldByUser`, or quotes a
  `bestMoment` that was spoken in it. The recording is an ordinary
  `JournalAudio` with its transcript, filed under the day (`referencedDay`)
  and linked from the day's plan id. That id is an agent entity and not a
  journal entry, so the keeper writes the link itself.
- **A reply tapped instead of typed** (`sendText`) leaves the draft and its
  audio alone.
- **Another message in place of Retry lets the failed turn's audio go**, before
  its own takes wait, so a recap never takes in what an earlier turn said.
- **A recap that could not be stored keeps its audio** and is tried again when
  a turn starts or ends. One that only missed its link to the day gets the
  link, not a second recording.
- **Waiting and unsaved audio is in memory only.** After a restart a failed
  turn can be sent again, without its audio.

# What raises the prompt

![What raises the prompt](diagrams/planning-chat-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
    participant J as followed goal (Phase A)
    participant F as GoalFollowService
    participant W as WakeOrchestrator
    participant P as planning goal (Phase A)
    participant E as eveningPlanFollowedGoalDone
    J->>F: onTodayPortionMet(agentId)
    F->>W: enqueueManualWake(follower, token goal-followed-done:<agentId>)
    W->>P: wake
    P->>E: onFollowedGoalDone, only while its own day is open
    E->>E: prompt enabled? raiseStart(now)
```

</details>

Two triggers, both ending in `EveningPlanPrompts.raiseStart`:

1. **A followed goal's day is done.** The planning goal follows another goal —
   the journal goal, typically — through an `AgentLink.goalFollows`; see
   [goal agents](../goals.md#goals-that-follow-goals).
2. **The evening reminder.** `eveningPlanReminderProvider` arms a timer for the
   configured time (default 20:30) and re-arms for the next evening. An app
   opened after that time raises the prompt at once.

The plan day of an evening is `eveningPlanDateFor(now)`: tomorrow, or today
while the clock is before `eveningPlanEveningEndHour` (04:00).

# The planning goal

`EveningPlanPrompts.setUp` creates, once, a habit (`evening_planning_habit`,
daily) and a goal agent (`evening_planning_goal`) whose single criterion is
that habit, with automatic report updates off. The ids are fixed so every
device sets up the same goal. It is created only on opt-in, from the toggle in
Daily OS settings.

`onDayPlanned(planDate)` checks the habit off for the evening the plan was
made on — the day before the plan day, or today for a plan made further ahead
— once: an evening already recorded is left alone.

# Settings

| Setting | Where it lives | Synced |
|---------|----------------|--------|
| Prompt on or off | settings DB, `DAILY_OS_EVENING_PLAN_ENABLED` | no — per device |
| Reminder time, minutes after midnight | settings DB, `DAILY_OS_EVENING_PLAN_REMINDER_MINUTES` | no — per device |
| The goal the planning goal follows | `AgentLink.goalFollows` | yes |

# Gotchas

- **No cross-device recovery of an unanswered turn.** Unlike the goal chat
  (ADR 0069) there is no lease-elected recovery record: a turn whose wake
  failed shows Retry only on the device it was typed on.
- **`onTodayPortionMet` fires on every persisted tick of a done day.** It is
  safe because `raiseStart` is idempotent per evening.
- **The banner is a goal-kind banner, so it shows where those do**: on the
  Tasks, Daily OS and Habits surfaces (`nudgeKindShowsOn`).
- **`EveningPlanEntity` still decodes.** The retired evening-plan register
  (`lib/classes/evening_plan.dart`) may arrive from an older device by sync;
  nothing writes or reads it any more.
- **The durable draft and refine jobs have no producer.** The capture → parse
  → draft → refine outbox jobs of [capture and planning](capture-and-planning.md)
  are no longer enqueued by the app; queued ones still drain, and the planner
  evaluation still drives them.
- **A proposed task's block is tied by title, once.** Create ties the plan's
  task-less blocks and pending added blocks of the same title; a block added
  or renamed after Create is not tied. The planner also does not see its
  earlier pending proposals, so only the prompt keeps it from proposing the
  same task twice.

# Related

- [UI surfaces](ui-surfaces.md) — the Day page the chat docks beside.
- [Wake context and prompt](wake-prompt.md) — where `<day_chat>` sits.
- [Goal agents](../goals.md) — Phase A, and goals that follow goals.
- [Banner nudges](../nudges.md) — the dock the banner shows in.
- [Evaluation](evaluation.md#the-planning-chat-runner) — the live runner and
  the Gym's `day-chat` suite.
