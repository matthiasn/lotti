# ADR 0181: Each Day's Plan Is a Chat With Its Planner

- Status: Proposed
- Date: 2026-12-06
- Supersedes: [ADR 0180](./0180-evening-plan-is-a-register-filled-by-taps.md)
- Concepts: [planning chat](../../knowledge/features/daily_os_next/planning-chat.md), [UI surfaces](../../knowledge/features/daily_os_next/ui-surfaces.md), [capture and planning](../../knowledge/features/daily_os_next/capture-and-planning.md)

## Context

Daily OS had two ways to plan a day and neither was a conversation with the
planner:

- **The check-in ritual.** Words typed or spoken into the Day footer became a
  capture, the capture was parsed into items, the user reconciled the items in
  a sheet, and only then did the planner draft — four steps, three of them
  screens. A change to a committed day went through a separate Refine sheet.
- **The evening plan (ADR 0180).** A second record per day, filled by taps and
  by one pinned model call per answer, with its own page and its own model
  prompt — a planner beside the planner. A plan confirmed there was not on the
  day: nothing landed on the agenda.

Each was a parallel path to the same outcome, the day plan the per-day agent
(ADR 0032) already owns, and each had its own model prompt and failure modes.
The user who tried them asked for one thing: talk to the planner, and see the
plan change beside the talk.

## Decision

1. **A day's plan is a conversation with that day's agent.** The per-day agent
   `day_agent:dayplan-YYYY-MM-DD` owns the chat. A user turn is a durable
   `agentMessage` of kind `user`; the planner's answer is the
   `reply_to_user` action row, as in the goal and front chats. The chat is
   rendered by the shared `AgentChatView`, never a parallel chat widget.
2. **Every turn wakes the planner, which plans with its own tools.** The turn
   enqueues a manual wake with the token `day_chat_message:<id>` in the day's
   workspace. The wake sees the conversation, the day's appointments, what the
   previous day left open and the plan as it stands (`<day_chat>`), and writes
   the plan itself: `draft_day_plan` while the day is a draft,
   `propose_plan_diff` once it is committed, then exactly one
   `reply_to_user`.
3. **A committed day only changes by the user's verdict.** Proposed changes
   wait under the chat, one card per change, for Accept or Reject.
4. **The chat sits beside the day.** On a wide window it docks in a right
   column so the plan stays in view; on a narrow one it opens as its own page
   over the day. The route `/calendar/plan/:date` selects the day and opens its
   chat.
5. **Evening planning is tomorrow's chat; the check-in continues today's.**
   There is no separate evening session or record. The "Plan tomorrow" banner
   and the Front door's day action open the chat of the day they mean.
6. **The old interfaces go.** The capture, reconcile, drafting and refine
   screens, the check-in composer, the evening plan page, its service and its
   tool are removed. Synced evening-plan rows keep decoding — older devices
   may still send them — but nothing writes them.
7. **The planning goal counts a day plan.** "Tomorrow is planned" is checked
   off when the planned day has a day plan after a chat turn, and the offer to
   plan it comes down.

## Consequences

- One prompt, one record and one surface plan a day; the model prompt grows a
  chat section rather than a second agent.
- A turn costs a full planner wake, seconds rather than the instant taps of
  ADR 0180. The plan's speed is the planner's speed.
- The durable capture → parse → draft → refine outbox jobs no longer have a
  producer in the app. Jobs already queued on a device still drain, and the
  planner evaluation harness still drives them; removing them, or moving the
  evaluation to chat wakes, is follow-up work.
- A turn whose wake failed shows Retry on the device it was typed on. There is
  no lease-elected recovery as the goal chat has (ADR 0069); a turn left
  unanswered on one device is not answered by another.
- The category exclusion filter only ever shaped the deleted reconcile step,
  so it is removed with it. The preferred name, which only the deleted
  greeting read, now reaches the planner in the chat context.
- Onboarding's Daily OS walkthrough still points at the removed check-in
  surfaces and needs adapting.
