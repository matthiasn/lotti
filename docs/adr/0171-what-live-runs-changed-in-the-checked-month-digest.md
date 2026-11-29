# ADR 0171: What Live Runs Changed in the Checked Month Digest

- Status: Accepted
- Date: 2026-11-29
- Concepts: [goal agents](../../knowledge/features/goals.md#recall)
- Amends: [ADR 0170](./0170-a-month-digest-is-checked-against-what-the-person-said.md)
  decisions 1 and 3 and its consequences on cost and on edited check-ins

## Context

ADR 0170 writes a goal agent's month digest against what the person said that
month. It was accepted on one live case, on one model. Five cases on three
models — `glm-5.3`, `deepseek-v4.1-flash-1017` and `mistral-large-4-0`, three
samples each, recorded in the
[goal agent evaluations](../evaluations/goal_agent_models/README.md) — found
what that one case could not:

- **A model that reasons first returned nothing.** The digest call capped its
  completion at 400 tokens, as the other digest calls do. A reasoning model is
  charged for the reasoning: Mistral Large 4 spent 650 to 1,400 tokens
  thinking this check through and returned no text at 400, nor at 1,200;
  DeepSeek failed now and then at 400. A failed call reads as "not yet
  digested", so on Large 4 no month was ever digested.
- **A corrected transcript never reached the digest.** ADR 0170 keyed the
  record of the check on a check-in's id and named the gap. A misheard name is
  the commonest wrong note, and correcting the transcript is how a person
  fixes it.
- **A running month's digest grew.** Every rewrite folded the earlier text
  in, "keeping what it says". After ten rewrites `glm-5.3` wrote 178 words
  against a limit of 120, a line per note.
- **A month with no notes left picked up what no note was about.** Rewritten
  from its earlier text and the month's words, two models appended a remark
  from the check-ins in three samples of three.
- **Evidence was read oldest first.** Past the budget, the newest check-ins of
  a talkative month were the ones left out.

## Decision

1. **The completion may spend 4,000 tokens; the stored text is cut to 400.**
   The cap bounds what the call may think and write together; the text has
   its own bound, the one the cap used to be.
2. **The check is recorded as a check-in's id and a hash of its words.** A
   check-in whose words change is a check-in the digest has not been checked
   against. A rewrite records the month's check-ins as they read now, not the
   earlier keys.
3. **The earlier digest is folded in only for notes that are gone.** With
   every note of the month still listed, the digest is written from the
   notes. Ten rewrites and one fresh write are then the same call.
4. **A month with no notes left is its earlier digest written again**,
   changed only where the person's words contradict it, with no new sentence.
5. **Evidence is shared evenly.** 6,000 tokens across the month's check-ins,
   at most 300 each and never less than 40; past that floor the newest are
   counted, not listed. A month of daily check-ins of about 150 words reads
   whole.
6. **The digest states the fact.** It names neither the notes nor a
   correction, and it condenses rather than keeping a line for every note.

## Consequences

- A digest call reads up to 6,000 input tokens of the person's words and may
  spend up to 4,000 on its completion, on wakes that bring a note or a
  check-in the month has not seen.
- Every digest written under ADR 0170's id-only record is checked once more,
  since no stored key matches the new form.
- The check-in summary and check-in digest calls keep their caps of 500 and
  400. They reason less — about 200 tokens on Large 4 for a two-sentence
  summary — and were not seen to fail; they were not measured either.
- On all three models the five cases pass in three samples of three, with no
  call returning nothing. One known miss: `glm-5.3` writes a correction in a
  talkative month as "I noted… but they said…" where decision 6 asks for the
  plain fact.
- Seen once each and not explained: on an earlier prompt, Large 4 returned no
  text at caps of 4,000 and 8,000 through the app while its API answered the
  same kind of prompt directly. A failed digest is tried again on the next
  wake.
