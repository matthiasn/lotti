# ADR 0237: A Chat on a Task Is Part of the Task

- Status: Proposed
- Date: 2026-12-29
- Concepts: [Scoped query conversations](../../knowledge/features/agents/query-chat.md),
  [Task documents](../../knowledge/features/documents.md),
  [Agent memory](../../knowledge/features/agents/memory-and-compaction.md)

## Context

A proposed document showed a title and a request, and the only answers to it were
**Generate** and **Dismiss**. What was missing or unclear surfaced after the text had
been written. The task's chat could have settled it, but it was an experiment
behind a switch: it did not read the task's notes and recordings, it could not ask
anything properly, and what was said there reached neither the task agent nor
the model that writes the document. Saying it again in a voice note was the
only way to make it count.

## Decision

1. **The user's words in a task's chat count like a note.** The task agent's log and
   the context a document is written from hold every line of the task's chats. The
   agent's replies are there too, marked as its own words, so that a "yes" can be
   understood. They are never treated as something the user said.
2. **The agent catches up once, when the chat has gone quiet** for a minute, not
   after every message. Its usual rules on automatic updates apply from there.
3. **What the chat proposed is decided in the chat.** The agent is told what waits
   there and proposes none of it again.
4. **The chat reads the task's own notes before it asks.** It asks only what would
   visibly change the document and what no note answers, one thing at a time. There is
   no number of questions to reach and none that ends the conversation. Most
   documents need none. It knows what each writing skill needs settled, and what the user
   leaves open goes to the writer as open, never decided for them.
5. **A question comes with replies to tap where it has clear ones**, and with
   *Write it now* when it is about a document. Anything else is typed or spoken. A
   tapped reply is sent as the user's words and leaves the draft alone.
6. **Discuss on a proposed document opens the chat about it.** The document written from there
   replaces the one on the card, which is withdrawn once the chat's own is written.
   Until then both can be decided.
7. **Speaking in the chat works as in every other agent chat**: the task's
   transcription profile, the speech dictionary's corrections and *Send when I
   finish speaking*.
8. **The chat is on by default.** The switch stays, and a choice already made after
   this change is kept. With the chat off, nothing said in it is read.

## Alternatives considered

- **Questions on the proposal card.** Rejected by the owner: a card is no place to
  answer, least of all by voice, and an answer can raise the next question.
- **A fixed or limited number of questions.** Rejected: it asks too much of a simple
  document and cuts off a hard one.
- **Copying the chat into a note at the end.** The same words would be stored
  twice, and deleting or hiding the chat would leave the copy.

## Consequences

- What is said in a task's chat is sent to the task agent's model and the writing model,
  as the task's notes are. The empty chat says that it counts as part of the task.
- Deleting a chat takes its lines out of the context on the next run. An archived
  chat stays in it.
- Visibility is decided for a whole chat. One that drew on an entry which is now hidden is
  left out of the context entirely, as it is hidden from the chat list.
- Long chats are shortened with the rest of the agent's log.
- A request may now hold up to 64,000 bytes for planning a change in chat, twice as much as
  before, since it carries the task's notes. Notes take at most half of what is free.
