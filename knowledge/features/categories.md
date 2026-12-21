---
type: Feature Module
title: Categories
description: The app's primary scoping unit — its repository, its picker surfaces, and the stored defaults every downstream feature reads.
resource: ../../lib/features/categories
tags: [categories, scoping, defaults, consent]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-11-01T21:00:00Z }
stale_after: 2027-02-22
sources:
  - id: src
    resource: ../../lib/features/categories
    title: Categories feature source
    last_modified: 2026-07-26
  - id: definitions
    resource: ../../lib/classes/entity_definitions.dart
    title: CategoryDefinition
    last_modified: 2026-07-26
---

Categories are persisted `CategoryDefinition` entities. The feature does three
concrete jobs: power the settings UI for creating, editing and browsing
categories; provide the reusable category-picking UI other features embed; and
store the category-scoped defaults and vocabulary that downstream task, AI and
speech code consumes.

![categories](diagrams/categories-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Cache"]}
  UI["Settings pages and picker widgets"] --> Repo["CategoryRepository"]
  Repo --> Persist["PersistenceLogic"]
  Repo --> DB["JournalDb"]
  Repo --> CacheRead["EntitiesCacheService.getCategoryById()"]

  Notify["UpdateNotifications"] --> RepoStreams["notificationDrivenStream()"]
  Notify --> Cache["EntitiesCacheService"]
  DB --> Notify

  RepoStreams --> List["CategoriesListPage / CategoryDetailsController"]
  Cache --> Pickers["CategoryPickerSheet"]
  Cache --> Create["createTask() / autoAssignCategoryAgent()"]
  Cache --> ProjectTools["ProjectToolDispatcher / FollowUpTaskHandler"]
  Cache --> Prompts["PromptBuilderHelper"]
```

</details>

**Two read paths, on purpose.** List and detail surfaces read
`notificationDrivenStream()` so they stay live; hot paths — pickers, task
creation, agent auto-assign, prompt building — read
`EntitiesCacheService.getCategoryById()` synchronously, because they run inside
gestures and prompt assembly where an async round trip would be visible.

# What it owns

- `CategoryRepository` — create, update, soft delete, stream reads, task counts.
- Settings surfaces: `CategoriesListPage`, `CategoryDetailsPage`, create mode.
- Reusable pickers: `CategoryPickerSheet`, `CategoryCreateModal`.
- Presentation metadata (`name`, `color`, `icon`) and flags (`private`, `active`,
  `favorite`, `isAvailableForDayPlan`, `automaticInferenceEnabled`,
  `automaticAgentWakesEnabled`) and the live `agentWakeCadence`.
- Stored defaults: `defaultLanguageCode`, `defaultProfileId`, `defaultTemplateId`,
  `defaultEventTemplateId`.
- Category-scoped AI context: `correctionExamples`, `knowledgeBrief`. The
  legacy `speechDictionary` list is read only by the migration into the
  [speech dictionary](speech/dictionary.md), whose entries name the categories
  they apply to.
- The GitHub repository its tasks work in, `githubRepository` (`owner/repo`),
  offered while this device holds a GitHub token GitHub accepts — see
  [GitHub pull requests](github.md#repositories).

# The knowledge brief

`knowledgeBrief` is free text the user writes about the category — what it is,
where the code lives, conventions, known pitfalls — and it reaches every AI
prompt for a task in the category **verbatim**. It is the manual answer to
"the agent keeps rediscovering the same domain facts": written once by a
person, corrected in seconds, at no inference cost.

![The knowledge brief](diagrams/categories-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Field"]}
  Field["CategoryKnowledgeBrief<br/>(details page)"] -->|"as typed"| Ctl["CategoryDetailsController.updateKnowledgeBrief()"]
  Ctl -->|"blank → null"| Def["CategoryDefinition.knowledgeBrief"]
  Def --> DB["JournalDb.getCategoryByIdForIntegrity()"]
  DB --> Seam["AiInputRepository.buildCategoryKnowledge(taskId)"]
  Seam -->|"trimmed, or null"| Wake["Task-agent wake<br/>## Category Knowledge"]
  Seam -->|"trimmed, or null"| Coding["Coding prompt<br/>**Category Knowledge:**"]
```

</details>

Four rules keep it honest:

- **One seam, two injectors.** Both the task-agent wake
  (`TaskAgentContextBuilder.buildUserMessage`) and a task document's writing
  call (`SkillInferenceRunner.generateTaskDocument` → `SkillPromptBuilder`) read the
  brief through `AiInputRepository.buildCategoryKnowledge`, so they can never
  disagree on what it says. The lookup itself is
  `categoryKnowledgeBriefOf` in `domain/category_knowledge_brief.dart`.
- **Blank is absent.** The controller stores whitespace-only as `null`, the seam
  trims and returns `null` for an empty result, and both injectors omit the
  section entirely — an emptied field never leaves an empty heading in a prompt.
- **Verbatim, bounded.** The field reports text as typed and never reflows it;
  the only limit is `categoryKnowledgeBriefMaxLength` (4000 characters),
  enforced by the field, because the brief is prefill on every wake and every
  coding prompt.
- **Private is not hidden from the agent.** The seam reads the category with
  `JournalDb.getCategoryByIdForIntegrity`, past the private-entries gate that
  `getCategoryById` and the entities cache apply. The task itself reaches a
  wake through the unfiltered `journalEntityById`, so a task in a private
  category would otherwise lose its brief whenever private entries happened to
  be hidden on screen — the toggle hides things from a screen, not from an
  agent that already holds the task.

The task-agent scaffold tells the agent the brief is the user's own words and
outranks inference about the domain — see
[task agents](agents/task-agents.md#prompt-composition).

# The consent flag

`automaticInferenceEnabled` is the category's explicit opt-in to running
inference **without a user gesture**. It is nullable, and **an absent value means
off** — including for categories that already carry a `defaultProfileId`.

Seeded inference profiles ship `automate: true` skill assignments, so selecting a
profile alone would otherwise start spending tokens silently.
`ProfileAutomationService` consults this flag before **every** automatic path, so
the flag — not the profile — is the switch.

Two callers set it. The category settings form owns it from then on — a
`SettingsSwitchRow` bound to `CategoryDetailsController
.setAutomaticInferenceEnabled`, which stages the change on the pending category
like any other field and saves with the form. That row is **conditional**: it
renders when `categoryAutomationAvailableProvider(defaultProfileId)` resolves
true — something the flag governs could run: the profile automates a skill,
the profile resolves (transcription, and pull request summaries on its
thinking model), or the Settings default resolves — **or while the flag is
on**. An off switch that controls nothing is not shown; an on switch always
is, so consent given earlier stays revocable whatever is configured now.

Onboarding is the other, and the only one that sets it **without the user
touching a switch**: at the moment it creates the areas, having just connected a
provider and picked those areas *is* the consent. It is written **before** the
first capture is recorded, not because of it — otherwise the flow would go on
teaching "speak and it transcribes" while the app stopped doing so the next day.

**Reused categories are the exception.** An existing `false` is the user having
switched automation off, so onboarding only fills in a `null`.

See [AI execution paths](ai/execution-paths.md) for where the gate sits in the
chain, and [entity definitions](../domain/entity-definitions.md) for the model.

# The agent-wake seed

`automaticAgentWakesEnabled` seeds `AgentConfig.automaticUpdatesEnabled` on the
task agents this category auto-creates — whether each one wakes on task changes or
only when asked.

**It is a seed, not a gate.** The per-task switch in the agent's internals panel
owns the preference afterwards, so turning this on later does **not** reach back
into tasks that already exist. A task moved into the category is re-seeded,
as if its agent had been created there
([task agents](agents/task-agents.md#the-category-seeds-automatic-updates)).

`agentWakeCadence`, the picker under that switch, is the opposite: **live**. It
decides how often enabled task agents in the category wake on their own — every
task that has not chosen its own cadence follows it, existing ones included, and
an unset category follows the device default. See
[task-agent wake cadence](agents/wake-orchestration.md#task-agent-wake-cadence). The service mirrors the value into the wake orchestrator as
well as persisting it, so a seeded-on agent wakes in the session it was created in
rather than after the next restart.

Two boundaries keep it honest:

- **The details-page row is hidden without a `defaultTemplateId`**, since no agent
  is created there for it to govern.
- **It is independent of `automaticInferenceEnabled`** — switching wakes off leaves
  automatic transcription and image analysis running.

See [task agents](agents/task-agents.md) for the creation paths that forward it.

# Model boundaries

- `CategoryDefinition` does **not** contain prompt allowlists such as
  `allowedPromptIds`.
- The old `automaticPrompts` concept is **not** part of the current model.
- `defaultLanguageCode` is referenced by this feature's model, controller and UI,
  but a code sweep found **no downstream consumer outside the feature**.
