# ADR 0190: Documents Replace the Prompt Menu

- Status: Proposed
- Date: 2026-12-13
- Completes: the cutover begun in [ADR 0189](0189-every-new-document-goes-through-its-review-card.md)
- Amended by: [ADR 0191](0191-no-built-in-design-or-research-prompt.md), which removes the design and research prompts
- Concepts: [task documents](../../knowledge/features/documents.md), [task agents](../../knowledge/features/agents/task-agents.md), [front agent](../../knowledge/features/front_agent.md)

## Context

After [ADR 0189](0189-every-new-document-goes-through-its-review-card.md) the
task agent proposed every new document on its review card. Four other ways of
getting a written prompt or document still bypassed that card or the
document model:

- the task chat created a document by saving an answer whose
  `write_document_version` carried a `newTitle`;
- the entry header's AI menu ran the coding-prompt and image-prompt skills,
  which stored an AI response rather than a document;
- the companion's "Task with a coding prompt" ran the coding-prompt skill
  the same way;
- a user who wanted a skill to write a document had to ask an agent for it.

Task documents were also still off by default, so the documents a skill
writes had nowhere to show for most installs.

## Decision

1. **The chat proposes, its card generates.** The task chat offers
   `propose_document` and its `write_document_version` only revises a
   supplied document. A proposal shows the same review card inside the chat
   answer; only that card's Generate decides the item, passing the skill, the
   model and the sources the user chose, and the profile the card showed.
   A Generate the app died in is recorded on the device, so the card comes
   back to finish it, never starting a call by itself. A set-level Accept never starts the
   writing call.
2. **A user's own request writes at once.** "Write with a skill", in the
   task's Add menu and in its Documents header, opens a sheet with the
   card's controls plus a title and a request. Generate writes the document
   at once, through the same handler and saved-draft retry as the card, and
   needs no task agent. The user asked; there is nothing to review first.
3. **The coding and image prompts leave the entry menu.** They are
   documents now, so the AI popup no longer offers those two skills
   (`documentOnlySkillIds`). The design and research prompts, which share the
   coding prompt's response type, stay, as do transcription, image analysis,
   cover art and the audio summary. Prompts stored as AI responses by older
   builds keep their cards.
4. **The companion's coding prompt is a proposal.** A task made with a coding
   prompt gets a Coding Prompt proposal on its card, titled as the task and
   asking for what the user's words said. A task with no agent has no card,
   so its prompt is written at once with its profile's model, as the sheet
   writes one. The option is offered only while documents are on.
5. **Documents are on by default.** New installs seed the flag on. An
   install that seeded it off and never changed it is switched on once; a
   value someone set, here or on a synced device, is kept.

## Consequences

- No path but the user's own (the sheet, editing, restoring) and an agent's
  revision writes a document without the review card.
- The chat's saved-answer write of a new document is gone; the handler that
  applied it remains for revisions and for stored change sets.
- The companion's chat preview reads the coding-prompt document's one-liner,
  and says the prompt waits on the task while its proposal is pending. The
  "writing" and "could not be written" lines, which followed the old skill
  run, are gone.
- Turning the flag on once relies on its version stamp: a stamp means a
  choice was made, so the rollout writes only an unstamped `false`, and its
  own write stamps the row so it runs once.
