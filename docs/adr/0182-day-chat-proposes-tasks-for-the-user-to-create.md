# ADR 0182: The Day Chat Proposes Tasks for the User to Create

- Status: Proposed
- Date: 2026-12-07
- Amends: [ADR 0181](./0181-each-days-plan-is-a-chat-with-its-planner.md)
- Concepts: [planning chat](../../knowledge/features/daily_os_next/planning-chat.md)

## Context

When the user named work in the day planning chat that no task held, the
planner made the task at once with `create_task_from_phrase`, in the category
it judged closest, and the category's default agent started on it. The user
saw the task only afterwards, as a card under the reply, and could move its
category but not take the task back.

The app's stance is that agents propose and the user approves: a committed
day already changes only by Accept or Reject (ADR 0181, point 3). A task, and
the agent that starts with it, should not be the exception.

## Decision

1. **The chat proposes a task; it makes none.** A chat wake has
   `propose_task` (title, category, estimate, due, reason) in place of
   `create_task_from_phrase`. It writes a one-item change set keyed to the
   day — id `day_task:<uuid>`, `taskId` the day id, item tool `create_task` —
   and creates nothing. Plan-diff reads never see it: they read the sets of
   the plan's id.
2. **The user decides under the reply.** The reply surface carries the
   proposal's id in its `Proposals`; it draws as a `DiffRow` of kind
   `newTask` with Create task and Skip, and a category the user can change
   while it waits.
3. **Create makes the task through the same path as "make this block a
   task".** Create checks the category again (it may have been deleted
   while the proposal waited), then `DayAgentBlockActions.createTask`
   creates the task in it and starts the category's default agent. The
   task's id is derived from the proposal's (UUID v5), and a task that
   already has it is reused, so a Create retried after its verdict failed to
   save makes no second task and starts no second agent; a task with that id
   the user has since deleted is not brought back. Once a failed Create has
   made the task, the category can no longer be changed. Create then ties
   every task-less block of the plan with the proposal's title to the new
   task — and every pending added block of that title, so Accept after Create
   brings the task along — and the card becomes the task's row. Skip records
   the rejection. Either verdict is a `changeDecision`, saved only while the
   proposal is still pending inside the same transaction, so the first
   verdict stands.
4. **Only a chat turn proposes.** `propose_task` is offered to chat wakes
   alone, since only a chat reply shows the card; a chat turn that names
   `create_task_from_phrase` anyway is refused before it runs.
5. **Capture triage keeps `create_task_from_phrase`.** Items the user
   reconciled have already been approved.

## Consequences

- No task and no agent exist until the user says so; a skipped proposal
  leaves nothing behind.
- The planner places a block for the proposed work by title, without a task;
  the block gains its task on Create, or on Accept when its change still
  waited at Create.
- The planner does not see its earlier pending proposals, so the prompt alone
  keeps it from proposing the same task twice.
- Create on two devices at once makes the same task — both derive its id
  from the proposal — but each device that has not yet seen the other's
  task starts the category's agent on it: there is no lease.
- "Make this block a task" now starts the category's default agent too,
  which it did not before.
