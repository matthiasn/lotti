# ADR 0189: Every New Document Goes Through Its Review Card

- Status: Proposed
- Date: 2026-12-13
- Supersedes: the direct writes of [ADR 0185](0185-a-coding-prompt-document-is-written-by-its-skill.md) and [ADR 0186](0186-writing-skills-are-a-library-the-agent-chooses-from.md)
- Concepts: [task documents](../../knowledge/features/documents.md), [task agents](../../knowledge/features/agents/task-agents.md)

## Context

The task agent could create a document three ways. `write_document_with_skill`
had a writing skill write it at once when the skill was clear and a model
resolved ([ADR 0185](0185-a-coding-prompt-document-is-written-by-its-skill.md),
[ADR 0186](0186-writing-skills-are-a-library-the-agent-chooses-from.md));
`write_document_version` with a `newTitle` let the agent write one itself;
and `propose_document` put it on a review card where the user picks the
skill, the model and, since [ADR 0188](0188-a-generated-version-says-what-it-is-and-what-wrote-it.md),
the sources the call reads, and presses Generate
([ADR 0187](0187-a-proposed-document-is-generated-on-its-card.md)).

The two direct paths skip the one place where the user decides what a paid
call reads and which model it is sent to. A clear skill does not make that
choice the agent's: which sources leave the device is the user's call every
time. And a document the agent writes in its own words is the one path that
does not use a skill at all.

## Decision

1. **The agent never creates a document.** `write_document_with_skill` is
   removed. Every new document the agent is asked for is a `propose_document`
   naming the skill that fits — the general writing skill when no other does
   — and the user starts the writing on its card.
2. **`write_document_version` only revises.** Its schema takes a required
   `documentId` and no `newTitle`. A wake's call without a listed document is
   refused and pointed at `propose_document`, and the tool is not offered on
   a task that holds no document.
3. **A clear choice costs one tap.** The card opens with the agent's skill,
   the skill's model or else the profile's high-end thinking model, and every
   source ticked, so accepting it is a single Generate.
4. **What stays direct.** The agent's revision of a document the task holds,
   and the user's own writing, editing and restoring, are unchanged.

## Consequences

- A new document always waits for the user. An agent asked for a document
  while the user is away leaves a proposal, not a document.
- The writing call no longer runs from inside a wake, so the task agent no
  longer needs the skill runner; the generation runs only in Documents
  ([`TaskDocumentSkillGenerator`](../../lib/features/documents/service/task_document_skill_generator.dart)).
- The apply handler still reads a saved `newTitle` write, and task chat still
  creates one that way when the user saves the answer. Routing chat through
  the card is the next step of the cutover.
- Versions written by the removed tool keep their `skillId`, summary and
  metadata, and read as before.
