# ADR 0231: The Planner Chat Knows the Day It Opens On

- Status: Proposed
- Date: 2026-12-27
- Concepts: [Daily OS planning chat](../../knowledge/features/daily_os_next/planning-chat.md)

## Context

The planner chat opened the same way whatever the day held: with a plan in
place it still asked whether it should make one. Work whose time had gone by
was never mentioned. "I have to leave at six" was forgotten by the next
message, and an accepted change could not be taken back.

## Decision

1. **The opening is counted, not written.** What is planned now and next and
   the counts under it come from the plan, the due tasks, the goals and the
   recorded time. No model is called to open a chat, so it is there at once,
   costs nothing and cannot claim what the records do not show.
2. **Missed means: open, its time over, no time recorded on it that day.** It
   is worded "No time recorded", because time spent without a recording cannot
   be seen. The app and the planner use one rule (`missedTaskIds`).
3. **The leaving time is a `buffer` block until the end of the day.** A field
   on the plan would need its own sync, display and approval; a block has all
   three, and older builds show it as the buffer it is. It takes no capacity.
4. **Planning past it is refused once per wake.** The model gets the reason
   and one chance to correct itself; a second identical call passes, since
   the user may want exactly that.
5. **Undo returns a change to waiting.** Accepting keeps the block before and
   after in the change item. Undo works only while the block is still as
   accepted, so it never overwrites a later edit, and it removes the decision
   the planner would otherwise learn from.

## Consequences

- An evening that really is one long buffer until midnight reads as leaving.
- A build before this one counts the leaving block as planned time.
- Changes accepted before this have no Undo.

## Related

- [ADR 0181](0181-each-days-plan-is-a-chat-with-its-planner.md)
- [ADR 0184](0184-a-day-plan-needs-no-sign-off.md)
