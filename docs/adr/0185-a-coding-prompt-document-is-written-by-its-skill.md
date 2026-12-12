# ADR 0185: A Coding Prompt Document Is Written by Its Skill

- Status: Proposed
- Date: 2026-12-12
- Concepts: [task documents](../../knowledge/features/documents.md), [task agents](../../knowledge/features/agents/task-agents.md), [attribution](../../knowledge/features/ai/attribution.md)

## Context

[ADR 0167](0167-task-documents-are-journal-entries-the-agent-writes-directly.md) lets the
task agent write a task document when the user asks. The agent writes the
text itself, inside its wake, with the wake's model. A coding prompt is a
document with a known shape: the built-in Coding Prompt skill already asks a
high-end model for it, with the whole task, its log and its pull requests in
context, and its output carries a short summary beside the prompt. Written by
the wake instead, it lost both: the shape and the stronger model.

Moving the wake itself onto the high-end model for that one call would
re-read the whole conversation with a cold cache. The plan for document skills
(`docs/implementation_plans/2026-12-12_document_skills.md`) settles that the
agent chooses the skill and a dedicated call writes the text. The owner
decided that when the request is explicit, the skill is Coding Prompt and the
profile names a high-end model, the document is written at once, with nothing
to confirm first.

## Decision

1. **The agent asks; the skill writes.** A wake may call `write_coding_prompt`
   with a title and the user's request. It never writes the prompt's text. The
   strategy runs the Coding Prompt skill as one call on the profile's high-end
   thinking model (`SkillInferenceRunner.generateTaskDocument`), and writes
   the result as a new document, the agent's version, through the same
   dispatcher and port as `write_document_version`.
2. **No high-end model, no prompt.** When the profile names no high-end
   thinking model the call is refused before anything is paid for. The agent
   tells the user in its report and does not write the prompt itself.
3. **The version remembers its skill.** `TaskDocumentVersionData` carries the
   skill's `skillId` and its `summary` of the whole text. A later version
   written over it keeps the skill and drops the summary, which described the
   text it was written for.
4. **Revisions keep to the skill.** A change to such a document is an ordinary
   `write_document_version`: `read_document` returns the skill's instructions
   after the text, so the agent revises to them.
5. **The cost names the version.** The call is attributed before the write,
   with the version's id, derived from a key the strategy chose, as its
   intended output. A write that then fails leaves the cost recorded: the call
   was paid for.

## Consequences

- A coding prompt reads the same whether the user generated it from the task
  or the agent wrote it, and the document page says "Coding prompt by the
  agent" and shows the skill's summary on the agent's card.
- A rerun of a wake runs the call again; nothing deduplicates paid calls
  across runs, as for every other wake call.
- Other document skills and an editor for skills are later steps of the plan.
