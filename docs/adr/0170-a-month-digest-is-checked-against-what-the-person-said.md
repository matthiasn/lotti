# ADR 0170: A Month Digest Is Checked Against What the Person Said

- Status: Accepted
- Date: 2026-11-29
- Concepts: [goal agents](../../knowledge/features/goals.md#recall)
- Amends: [ADR 0156](./0156-goal-agents-digest-their-older-observations.md)
  decisions 1 and 4

## Context

ADR 0156 condenses each finished month of a goal agent's observations into a
digest, and lets the retention sweep prune a note once a digest lists it. The
digest was written from the notes alone. A note is the agent's reading of the
person, and a reading can be wrong from the start: a misheard name, a
preference inferred from one evening. Condensed alone, a wrong note is kept
faithfully, and after 180 days the digest is all that is left of it. ADR 0156
names the drift of a digest from its notes as a consequence; it has no answer
to a note that was wrong.

The evidence is on the device. The person's check-ins and chat turns of the
same month are what the notes were written about, they are never pruned, and
the wake has already read them.

A live run on `glm-5.3` (three samples, one month, five notes of which two are
contradicted by the month's check-ins and one repeats a wrong one): written
from the notes alone, every digest carried both wrong claims — "mornings
confirmed twice as their best writing time". Written against the check-ins,
every digest stated what the person said, kept the two notes their words did
not contradict, and added nothing no note was about.

Two further gaps in the same place. The running month was never digested, so
in a month with more notes than a wake shows verbatim, the older ones were out
of view until the month ended. And nothing ever looked at a digest again
unless a late note synced in.

## Decision

1. **The digest call reads the month's own words as evidence.** The
   check-ins and substantive chat turns `_reconcileCheckIns` already holds,
   those recorded in the digest's month, oldest first, within 6,000 tokens
   shared evenly — at most 300 a check-in, never less than 40 — so a busy
   month is read in part rather than its newest not at all. Their full text, not the compacted summary: a summary is the
   model's reading too.
2. **Evidence corrects; it does not add.** A claim their words contradict is
   written as what they said, as the plain fact; repeated notes are said
   once; a claim their words neither support nor contradict stays; something
   they said that no note is about stays out, because the check-ins have
   their own digests (ADR 0143).
3. **A digest records what it was checked against.** `checkedCheckInIds` on
   the stored digest. A digest is outdated when a note of its month is not in
   `noteIds` (ADR 0156) or a check-in of its month is not in
   `checkedCheckInIds`. So every digest written before this decision is
   written once more against its month's words — also a month whose notes are
   pruned, from its earlier text — and a check-in that syncs in or is
   transcribed later has its month checked again.
4. **The running month is digested as it goes.** On every automatic wake
   that brings a note or a check-in it has not seen, once the month holds
   notes the wake does not show verbatim. Until then nothing would read it.
   A finished month is written whether shown or not, as before.
5. **The cadence and the caps are unchanged.** Only on automatic wakes, at
   most two months a wake, newest first, with the wake's own model.
6. **The earlier digest is folded in only for notes that are gone.** With
   every note of the month still listed, the digest is written from the
   notes; its earlier text reaches the call only when it holds notes pruned
   since. A running month's digest therefore never drifts from one rewrite
   to the next. A month with no notes left is the earlier digest written
   again, changed only where the person's words contradict it.
7. **The stored text is bounded apart from the completion.** 400 tokens of
   text, whatever the call was allowed to spend.

## Consequences

- A digest call grows by up to 6,000 input tokens. A goal with history
  rewrites each stored month once, two a wake.
- The person's words in full reach a one-shot inference call they did not
  reach before, on the provider the goal's profile names. A wake's own
  context is unchanged, and `search_goal_memory` already returns the same
  words to the same provider.
- A wrong note the wake still shows verbatim is not corrected: the digest
  replaces a note only once it scrolls out of the newest twelve. Correcting a
  note in place needs the agent to supersede it, which this does not add.
- The check is keyed on a check-in's id and a hash of its words, so a
  transcript corrected afterwards checks its month again.
- The cap on the digest call's completion is 4,000 tokens, not the 400 the
  other digest calls use: a model that reasons before it answers spends the
  cap on the reasoning first. At 400 and at 1,200 Mistral Large 4 returned no
  text for the check; the 120-word limit in the prompt bounds the digest.
- The prune guarantee of ADR 0156 holds: a note is pruned only when a digest
  lists it, and a rewrite never shrinks `noteIds`.
