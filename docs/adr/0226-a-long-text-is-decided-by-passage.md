# ADR 0226: A Long Text in a Conflict Is Decided by Passage

- Status: Accepted — implemented. `TextPassages`
  (`lib/features/sync/state/conflict_passages.dart`) compares the texts,
  `ConflictDecision` holds the picks.
- Date: 2026-12-26
- Amends: [ADR 0224](0224-a-conflict-is-decided-on-the-entry-itself.md), which
  swaps the text as one part.

## Context

The page swapped the whole text. In a transcript of thirty paragraphs one
device adds a sentence to, the user saw the transcript twice, had to find the
difference in it, and could keep the sentence and an edit of their own only by
writing. Every screen of the text had to be scrolled past before a save.

## Decision

1. **A passage is a paragraph or a list item**, with its formatting. Lines of
   code that follow each other are one. Empty lines are no passages: they come
   with the passages around them.
2. **Passages are compared first, words only within a pair.** Comparing takes
   the product of both lengths, so the words of two whole transcripts are never
   compared. Two passages between the same neighbours belong together when they
   share at least half of their words; else they are two passages, and both can
   be kept.
3. **The version started from is complete.** Each other version is compared with
   it. A passage a version lacks can be left out; one it has more stands at its
   place, to be added. A passage in another place is one that can be left out
   here and added there, and the page says so.
4. **Every passage that differs is a difference of its own**: it is seen and
   counted by itself, and *Show next difference* leads past what is shared.
5. **All picks from one version are its text, as it was stored.** Any other mix
   is one finished text, like a joined or an edited one.
6. **The whole text stays the choice where passages do not help**: with fewer
   than two passages on a side, less than a third of the shorter text shared,
   nothing but empty lines different, or more than a million pairs of passages
   to compare.

The third was checked on the documents of this repository: 911 pairs of two
revisions of one document, and 139 of two different ones. No unrelated pair
shared more than 30 percent of the shorter text, and 92 percent of the revisions
shared at least a third. Measured against the longer text the rule would also
refuse a note that one device made five times as long. No two unrelated passages
of 4,000 pairs shared half their words.

## Consequences

- *Use both texts* is not offered for a text decided by passage: it would repeat
  what they share.
- Two different additions at the same place that share half their words count as
  one changed passage, also where the version started from has neither. Keeping
  both takes *Edit text*.
- Texts that differ in passages and in empty lines keep the empty lines of the
  version each passage came from; the page does not point them out.
- A pick survives a refused save when its passage is still found in the text
  read again.
- The resolution protocol does not change: the text goes in as a finished one,
  under the same clock and precondition.

## Related

- [ADR 0225](0225-one-save-settles-every-version-of-a-conflict.md)
