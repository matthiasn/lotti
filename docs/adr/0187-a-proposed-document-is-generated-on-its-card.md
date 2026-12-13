# ADR 0187: A Proposed Document Is Generated on Its Card

- Status: Proposed
- Date: 2026-12-13
- Concepts: [task documents](../../knowledge/features/documents.md), [task agents](../../knowledge/features/agents/task-agents.md), [agent UI surfaces](../../knowledge/features/agents/ui-surfaces.md)

## Context

[ADR 0186](0186-writing-skills-are-a-library-the-agent-chooses-from.md) let
the task agent write a document with a skill when the choice is clear. When
it is not — it is unclear which skill fits, or no model resolves — the agent
could only refuse, and the user had no way to pick a skill and a model and
start the writing. A document written by a skill is a paid call to a model
the user may not have chosen, so unlike the agent's other proposals it should
not be confirmed in bulk, and a crash or a second device must not make the
user pay for the same draft twice. Task documents are journal entries the
agent writes directly ([ADR 0167](0167-task-documents-are-journal-entries-the-agent-writes-directly.md));
a change set's effects are idempotent ([ADR 0075](0075-idempotent-change-set-tools.md),
[ADR 0097](0097-idempotent-effects-for-every-change-set-tool.md)), and a
confirmed change is finished after a crash
([ADR 0121](0121-a-confirmed-change-is-finished-after-a-crash.md)).

## Decision

1. **The agent proposes; the user generates.** `propose_document` queues a
   proposal with a title, the request and, when the agent has one, a skill.
   Nothing is written or charged until the user presses Generate. The agent
   calls it when a skill may fit but it is unclear which, or when
   `write_document_with_skill` refuses for want of a model; a document no
   skill fits it still writes itself.
2. **A card of its own.** The proposal is shown on a review card in the
   task's AI summary, apart from the rows Confirm all reaches and apart from
   the status changes: its title, request, the writing skill and model —
   both changeable there — what it is written from, Generate and Dismiss.
   The model defaults to the skill's own, else the profile's high-end model;
   with neither, the card asks for one. There is no swipe.
3. **The choices travel with the claim.** Generate confirms the item with the
   user's skill and model (`confirmItem(choices:)`), which are written into
   the item's arguments in the same claim that confirms it, so every device
   sees what was generated with. Only the arguments a tool lists in
   `AgentToolRegistry.confirmTimeChoices` may be chosen.
4. **The draft is saved before it is stored.** The dispatch makes the paid
   call, saves the text on this device (`ProposedDocumentDrafts`, never
   synced), then stores it as the document's first version under a version
   id derived from the effect and the draft. A restart stores a saved draft
   without calling again.
5. **A restart never pays on its own.** A resumed dispatch
   (`ChangeEffect.resumed`) that finds no saved draft and no document does
   not call the model: it marks the outcome unknown and fails retryably, so
   the proposal reads pending again and its card warns that generating again
   may cost again.
6. **Two devices keep both drafts.** A first draft is stored over nothing.
   When another device's first draft of the same document is there already,
   this one joins the document's history beside it and the document keeps
   showing what it shows. A document deleted since is not brought back.

## Consequences

- `specs/tla/ProposedDocumentRecovery.tla` checks that every paid call
  answers a Generate press, that a saved draft is never lost, and that what
  the document shows never changes under it.
- Sources are shown but not editable yet; a one-liner, the skill's revision
  and the source references on the version are the plan's next step.
- A crash between the paid call and the save loses that text; the card's
  warning is the honest answer, not a silent second charge.
