# ADR 0202: The User Decides Each Transcript Correction

- Status: Proposed
- Date: 2026-12-22
- Concepts: [Speech dictionary](../../knowledge/features/speech/dictionary.md#correcting-a-speech-to-text-transcript)
- Amends: the correction step of
  [ADR 0124](./0124-speech-dictionary-entity-and-composite-correction.md) and
  the second text write of
  [ADR 0168](./0168-a-stopped-recording-shows-its-words-at-once.md)

## Context

A speech-to-text transcript was checked against the speech dictionary and the
result was written over the text without asking. With "Opus 4.5" in the
dictionary, a spoken "Opus 5.6" became "Opus 4.5".

Three things made that worse than one wrong word.

1. **The wrong pair was learned.** Each applied correction was added to the
   term's misheard spellings, and the next prompt listed it as known. One
   mistake made the same mistake more likely.
2. **The summary repeated it as fact.** The summary comes from the same model
   call as the corrections, and the prompt told it to write as if the
   transcript was already corrected.
3. **Nothing showed it.** The words as heard stayed in the transcript
   history, but no surface said that a word had been replaced.

Dictation into a chat or a charter and Daily OS captures had the same
problem through their own correction call.

## Decision

1. **A correction is a proposal.** `AudioTranscript.corrections` holds each
   one with the words heard, the term, where they are and a status:
   `pending`, `accepted` or `rejected`. Only the user moves it, once. The
   transcript and the entry text hold the words as heard until then.
2. **Each is decided alone.** Accepting one changes the text at its own
   place. The others stay pending.
3. **Pending and rejected terms are not facts.** Every reader of a recording
   reads its text, which holds neither.
4. **The summary waits.** While a correction is pending no summary is
   written, and one that exists is deleted. The last decision starts it, from
   the settled text and without the dictionary in the prompt.
5. **A summary written in the same call as proposals is dropped.** So is one
   that uses a dictionary term nobody said, even if the model did not report
   the correction. It is written again without the dictionary.
6. **The dictionary learns from decisions only.** Accepting teaches the pair.
   Rejecting removes it if it was learned before.
7. **Dictation without a recording asks beside the field.** The words land as
   heard with the proposals above them. Sending the message ends the
   question.

## Consequences

- A recording with a doubtful word has no summary until someone answers.
  This is intended: no summary is better than one that states the wrong thing.
- A recording with proposals costs a second summary call.
- The fields are optional and sync with the entry. Stored recordings need no
  migration. An older app version that rewrites the entry drops them; the
  text it keeps is the words as heard.
- Text rewritten before this change stays as it is. Its transcript history
  still holds the words as heard.
- A multimodal model reads the dictionary while it listens. If it writes a
  term nobody said, there is no other version to compare with. The prompts
  now say never to write a term in place of a different word, number or
  version, but nothing checks it.

## Alternatives considered

- **A switch that turns corrections off.** It gives up the useful ones and
  still does not ask.
- **Correct at once, with undo.** The wrong word would reach summaries and
  agents before anyone looked.
- **Refuse corrections that change a number.** It covers this case and not
  the next one. The user knows what was said.
