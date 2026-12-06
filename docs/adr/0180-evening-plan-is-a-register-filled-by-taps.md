# ADR 0180: The Evening Plan Is a Register That Taps Fill

- Status: Superseded by [ADR 0181](./0181-each-days-plan-is-a-chat-with-its-planner.md)
- Date: 2026-12-04
- Concepts: [evening plan](../../knowledge/features/daily_os_next/evening-plan.md), [goal agents](../../knowledge/features/goals.md), [banner nudges](../../knowledge/features/nudges.md)

## Context

The evening planning chat asks short questions and takes answers by voice,
by text or by tapping a card. It must end in a confirmed plan for the next
day in about three minutes, with an agent turn of about three seconds, a
reduced tool set, and the cost of every request visible.

The obvious build is an agent conversation: every answer, taps included, is
a message to a model that decides what to ask next. Measured against the
requirements it fails on its own terms:

- A tap would cost a model call and a wait, for an answer the app already
  has in typed form.
- The order of the six steps is fixed. A model that decides the order can
  only get it wrong.
- A session that is a message history has to be replayed to be resumed.

The spec also left seven questions open. This ADR answers them with
defaults, each of which is one constant or one provider to change.

## Decision

1. **The plan is one synced register per planned day, and the session's
   state is in it.** `AgentDomainEntity.eveningPlan`, id
   `evening_plan:<dayId>`, owned by the Daily OS planner agent, newest
   `updatedAt` wins. It holds the plan and what the session has settled.
   A draft is the same row without `confirmedAt`.
2. **The next step is a pure function of the register**
   (`eveningPlanStep`). There is no stored step and no step the model
   chooses. Resuming a draft and continuing a session are one computation;
   a step the user's words already answered is skipped because its answer
   is in the plan.
3. **A tap writes the register directly and calls no model.** The agent's
   questions are fixed localized copy composed when the page renders.
4. **Spoken or typed words cost exactly one model call**: a one-shot
   generation with a static system message and one pinned tool,
   `record_planning_turn`, whose arguments are every card's answer as a
   typed field. It is not an agent wake. What the model names is resolved
   against the plan before it is believed.
5. **The turn runs on the Daily OS planner template's profile**, its
   thinking model, and is billed to the planner agent under the plan's
   session id.
6. **A draft changes no task.** Carry-over decisions reach their tasks only
   at confirmation, before the confirmed row is written, and are safe to
   repeat. Every later change to a confirmed plan is a new confirmed
   revision of the same register.
7. **Banners are nudge rows owned by the planner**, one per day and kind,
   with ids every device derives alike. The planning goal does not own
   them: its own sweep would retire them when its day is done, and a goal
   banner opens the goal, not the chat.
8. **"Goal A's completion wakes goal B's agent" is a link, not a special
   case.** `AgentLink.goalFollows` from follower to followed; Phase A
   announces a persisted done day, `GoalFollowService` wakes the followers
   with a `goal-followed-done:<agentId>` token, and the follower's Phase A
   hands that to whatever the composition root registered. Goals know
   nothing of the evening plan.
9. **The planning goal exists only on opt-in.** A plan can be made and used
   without a goal, a habit or a reminder.

### Defaults for the spec's open questions

| Question | Default | Where to change it |
|---|---|---|
| Opener by default, or straight to cards? | The broad question first, with "Skip to cards" beside it | `EveningPlanPage` |
| Fallback time | 20:30, from five fixed times | `eveningPlanDefaultReminderMinutes`, `eveningPlanReminderChoices` |
| Where do appointments come from? | Journal events on the plan day that have a start and an end | `EveningPlanService._appointments` |
| How many optional chips? | Three, with a place kept for a goal | `eveningPlanSuggestionLimit` |
| Which agent runs the chat? | No new agent: the Daily OS planner's profile, as a one-shot call | `dayAgentProfileProvider` |
| Is the journal entry the opener's answer? | No. The journal goal only raises the prompt | — |
| Non-working days | Planned like any day; free time reads from working hours, and is left out when they cannot be read | `EveningPlanService._freeMinutes` |

## Consequences

- A session made of taps costs nothing and never waits. Its cost is the
  number of times the user chose to speak or type.
- The model cannot reorder, skip or repeat a step, and cannot write a task.
  The worst a bad turn does is fill a field wrongly, which the confirm card
  shows before anything is saved.
- The chat reads less like a conversation than an agent thread would: the
  agent's lines are the same every evening. That is the price of decision 3.
- Enable and reminder time are per device; the follow link and the plan
  sync. A second device shows the plan and its banners but prompts on its
  own schedule.
- `onTodayPortionMet` runs on every persisted tick of a done day, so what
  it starts must be idempotent. `raiseStart` is, per evening.
- Goals in a circle of follows would wake each other on every done-day
  tick, so `GoalFollowService.follow` refuses a follow that would close one,
  and a tick woken by a followed goal wakes no follower — which also holds
  for a circle two devices wrote half each.

## Not decided here

- A measured median turn time on a hosted model. The call is shaped for it
  (static prefix, one tool, 700 tokens, thinking down) and unmeasured.
- A free time picker for the reminder. The app has none; five fixed times
  stand in.
