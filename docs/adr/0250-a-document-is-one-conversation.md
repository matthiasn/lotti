# ADR 0250: A Document Is One Conversation, and Is Changed on Its Page

- Status: Proposed
- Date: 2026-12-31
- Concepts: [Task documents](../../knowledge/features/documents.md),
  [Scoped query conversations](../../knowledge/features/agents/query-chat.md)
- Supersedes: the New document sheet of
  [ADR 0190](0190-documents-replace-the-prompt-menu.md), and point 6 of
  [ADR 0237](0237-a-chat-on-a-task-is-part-of-the-task.md) as the only way into the
  chat about a document

## Context

A new document was started in a form: a title, what it should cover, a skill, a model,
its sources. A change to it was asked for somewhere else, in a chat that did not know
which document was meant, and what a version changed was read on a second page. Editing
by hand opened the raw Markdown in a sheet with a scroll bar inside a scroll bar. Every
text said it was "written by the agent", which names nobody.

Two panels looked at it. Nine reviewers graded the old flow C or C+. Seven compared four
routes without knowing which was whose, and six chose the one that shows a change in the
text itself. The owner then settled how a document starts: always in the chat, and the
same chat is there for every change after it.

## Decision

1. **A new document starts in a chat of its own on the task.** It asks one thing: what do you need? The
   agent asks back only when an answer would visibly change the text. A task without an
   agent, or with the chat off, opens an empty document to write in.
2. **Every document has one chat, to come back to for changes.** It is the chat the
   document came from. A document's id follows from the answer that proposed it, so both
   sides find each other with nothing stored. A chat belongs to the first document written
   in it and keeps it: a second one written there, like a document from elsewhere, gets a
   chat of its own when it is first asked about. In that chat a request means this
   document.
3. **A change is made at once and shown where it happened.** The page marks the words that
   went and the words that came, says in a sentence what is different, and offers *Undo*.
   Undoing writes the earlier text as the next version.
4. **The page itself is where a change is asked for.** Its field takes a request for the
   whole text, or for a line the user tapped. The request goes to the document's chat.
5. **Editing by hand happens on the page.** The text stays where it was read and looks as
   it did. What is stored is the Markdown the user edits: nothing is converted and written
   back, so an untouched line stays as it was, byte for byte.
6. **A text says which model wrote it,** and each model that changed it since. A model
   that was not recorded is said to be unknown. The version records the model's id.
7. **The user picks who writes and who answers** where the work is started, and reads
   there where the words go. The choice for a task's chats stays on this device.
8. **A point left open is marked in the text** (`> [!question]`) and can be decided from
   there. Other Markdown readers show it as a quote.

## Alternatives considered

- **A document that is a list of answers** (one route): clear for a spec, wrong for a letter.
- **Changes as suggestions to accept one by one:** the reviewers found it slow, and
  [ADR 0167](0167-task-documents-are-journal-entries-the-agent-writes-directly.md)
  already made going back one tap.
- **A required round of questions:** rejected again, as in ADR 0237. The chat always
  opens; it does not always ask.
- **A rich text editor over a document model:** it would rewrite Markdown it does not know.
- **A source view beside the text:** the page holds the Markdown already, and *Copy as
  Markdown* hands it out.

## Consequences

- Starting with a form is gone. Kind, sources and images are set on the proposal, behind
  *How it is written*.
- The task's Documents section shows documents proposed by the agent, and stands on every
  task that is set up, so it can be the place where one is started.
- While the page's field shows Markdown as it reads, a table stays in its raw form and a
  wrapped list item does not hang.
- The first writing call cannot be stopped once started. A change can.
