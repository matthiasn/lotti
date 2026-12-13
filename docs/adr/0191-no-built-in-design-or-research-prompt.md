# ADR 0191: No Built-in Design or Research Prompt

- Status: Proposed
- Date: 2026-12-13
- Amends: [ADR 0190](0190-documents-replace-the-prompt-menu.md), decision 3
- Concepts: [AI overview](../../knowledge/features/ai/overview.md), [AI execution paths](../../knowledge/features/ai/execution-paths.md)

## Context

[ADR 0190](0190-documents-replace-the-prompt-menu.md) took the coding and
image prompts out of the entry header's AI menu and kept the design and
research prompts there, and in the writing-skill library. Those two were
shipped without real use behind them, and the library now lets a user write
any writing skill they need, a design or research brief included.

## Decision

1. **The design and research prompt skills no longer ship.** They leave the
   built-in skills and the writing-skill library's defaults.
2. **The AI menu runs no prompt skill.** It offers transcription, image
   analysis, the audio summary and cover art only. A prompt skill that
   reaches the trigger anyway logs why and starts no run. The menu's prompt
   model picker, its task-image selector and the runner's entry-based prompt
   run are removed with them.
3. **Stored prompts keep rendering.** Coding, image, design and research
   prompts older builds stored as AI responses keep their cards; design and
   research ones keep their own titles through the retired skill ids.

## Consequences

- A prompt is written only as a task document, through a writing skill.
- A user who customized the design or research default in the library keeps
  their own copy only if they saved it as a skill of their own; the default
  itself is gone.
