# ADR 0186: Writing Skills Are a Library the Agent Chooses From

- Status: Proposed
- Date: 2026-12-13
- Concepts: [task documents](../../knowledge/features/documents.md), [task agents](../../knowledge/features/agents/task-agents.md), [attribution](../../knowledge/features/ai/attribution.md)

## Context

[ADR 0185](0185-a-coding-prompt-document-is-written-by-its-skill.md) let the
task agent have one skill, Coding Prompt, write a task document on the
profile's high-end model. The plan for document skills
(`docs/implementation_plans/2026-12-12_document_skills.md`) widens that to a
library: more default skills, skills the user edits and adds, a model per
skill, and the agent choosing among them. Skills are `AiConfigSkill` rows and
sync with the AI settings, which constrains what may change in their shape:
an older client must still decode and re-save what a newer one writes.

## Decision

1. **The library is the defaults plus the user's rows.** The defaults live in
   code (`documentSkillDefaults`): General writing, the four prompt skills the
   entry menu already offers (reused by id), Meeting summary, Status report,
   Follow-up email and One-pager. A default the user changes is stored under
   an id derived from it (`document-skill-custom-<default id>`); a skill of the
   user's own under `document-skill-<uuid>`. No new `SkillType`: an unknown
   enum value would break decoding on older peers, so a writing skill is told
   apart by its id. The new defaults stay out of `builtInSkills`, so the
   entry menu does not offer them.
2. **A version records the default's id.** A customized default is still that
   skill: the version's `skillId` is the default's, so the page names it and a
   reset keeps the name true.
3. **Reset and delete.** Resetting a default deletes the user's row and the
   code's text applies again; a skill of the user's own is deleted outright.
   Documents written with either are unchanged.
4. **A skill may name its own model.** `AiConfigSkill.preferredModelId`
   names the model a skill writes with; null writes with the task profile's
   high-end thinking model. An older client drops the field when it re-saves
   the row, and the skill then writes with the profile's model. A copy an
   older client merely relays keeps its stamp; when two copies share a stamp,
   the one carrying more fields wins (`AiConfigDb.applyConfigVersion`), so a
   relayed copy that lost the field never replaces the one that has it.
5. **An unusable model refuses, never substitutes.** A skill whose assigned
   model or its provider is gone, or with none assigned and a profile without
   a high-end model, is refused before any call (`DocumentModelUnavailable`).
   The agent tells the user and does not write the document itself.
6. **The summary and layout are code's, not the skill's.** The runner appends
   one output format (`## Summary`, then `## Document`) to every skill's
   instructions, and it overrides any format the instructions name. A user
   editing a skill writes only how the document is written.
7. **The agent chooses from a directory.** When the wake can write with
   skills, the Documents section lists each skill's id, name and when to use
   it. The agent calls `write_document_with_skill` with the skill it chose, a
   title and the request; an unknown id is refused. It writes a document no
   skill fits itself, and uses General writing only when the user asks for
   it.
8. **Settings → AI → Writing skills** lists the library and edits a skill:
   its name, when to use it, its instructions and its model. Editing runs no
   AI.

## Consequences

- Revisions read the user's own instructions: `read_document` resolves a
  version's skill through the library, customization included.
- A default whose text changes in a later release reaches every user who has
  not customized it; a customized one keeps the user's text until reset.
- Asking every time, and a card that proposes the skill and model when the
  choice is not clear, are the plan's next step.
