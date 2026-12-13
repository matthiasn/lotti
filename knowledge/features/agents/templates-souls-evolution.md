---
type: Feature Module
title: Templates, souls and evolution
description: What an agent does (template skills) versus who it is (soul personality), and the ritual loop that evolves both from user feedback.
resource: ../../../lib/features/agents/workflow/template_evolution_workflow.dart
tags: [agents, templates, souls, evolution, improver]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-10-03T12:00:00Z }
stale_after: 2027-04-03
sources:
  - id: seeding
    resource: ../../../lib/features/agents/service/agent_template_seeding.dart
    title: Seeded default templates
    last_modified: 2026-09-27
  - id: evolution
    resource: ../../../lib/features/agents/workflow/template_evolution_workflow.dart
    title: TemplateEvolutionWorkflow
    last_modified: 2026-07-21
  - id: genui-bridge
    resource: ../../../lib/features/agents/genui/genui_bridge.dart
    title: GenUiBridge — render_surface tool calls into A2UI v1.0 surfaces of the evolution catalog
    last_modified: 2026-11-11
  - id: improver
    resource: ../../../lib/features/agents/workflow/improver_agent_workflow.dart
    title: ImproverAgentWorkflow
    last_modified: 2026-06-01
  - id: soul-ops
    resource: ../../../lib/features/agents/service/soul_template_ops.dart
    title: Soul document service operations
    last_modified: 2026-09-27
  - id: adr-0012
    resource: ../../../docs/adr/0012-recursive-self-improvement-depth-policy.md
    title: ADR 0012 — Recursive self-improvement depth policy
    last_modified: 2026-03-01
  - id: adr-0052
    resource: ../../../docs/adr/0052-agent-directive-constitution.md
    title: ADR 0052 — An agent's constitution is code, not an evolvable directive
    last_modified: 2026-08-08
  - id: prompt-builder
    resource: ../../../lib/features/agents/workflow/task_agent_prompt_builder.dart
    title: TaskAgentPromptBuilder — scaffold constants and effective directives
    last_modified: 2026-08-08
  - id: version-heads-spec
    resource: ../../../specs/tla/VersionHeads.tla
    title: TLA+ model of version rows and their head
    last_modified: 2026-09-24
  - id: adr-0068
    resource: ../../../docs/adr/0068-model-checked-agent-convergence.md
    title: ADR 0068 — Model-checked convergence of synced agent entities
    last_modified: 2026-09-24
  - id: adr-0081
    resource: ../../../docs/adr/0081-model-checked-evolution-sessions-and-agent-links.md
    title: ADR 0081 — Model-checked evolution sessions and agent links
    last_modified: 2026-09-25
  - id: session-spec
    resource: ../../../specs/tla/EvolutionSession.tla
    title: TLA+ model of an evolution session and the version it adopts
    last_modified: 2026-09-25
---

# Two axes: skills and personality

The feature separates **what an agent does** from **who it is**:

| | Owns | Versioned as |
|---|------|--------------|
| **Template** | Operational directives — skills | Template row + version rows + head pointer |
| **Soul** | `voiceDirective`, `toneBounds`, `coachingStyle`, `antiSycophancyPolicy` | Soul row + version rows + head pointer |

Neither axis is the whole prompt. A third, **unversioned and unrewritable**
layer sits above both: the constitution in `TaskAgentPromptBuilder`'s scaffold
constants — role, wake-finishing contract, tool authority boundaries, user
sovereignty, no-op rules, checklist sovereignty, input handling. Evolution
cannot reach it, it changes only when the app ships, and a template directive is
rendered *after* it, so a directive adds to the constitution and never replaces
it (ADR 0052).

That is why a stock task-agent template contributes **nothing** to its own
prompt: `TaskAgentPromptBuilder.effectiveGeneralDirective` resolves the seeded
`taskAgentGeneralDirective` to empty, because the scaffold already states those
rules and two wordings of one rule — one of them editable — is a drift risk paid
for on every wake. The seeded constant is kept byte-for-byte stable as the
compatibility sentinel that recognises templates seeded on earlier versions, the
same arrangement as `taskAgentReportDirective`.

![Two axes: skills and personality](diagrams/templates-souls-evolution-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
erDiagram
    SoulDocument ||--o{ SoulDocumentVersion : "has versions"
    SoulDocument ||--|| SoulDocumentHead : "active version pointer"
    AgentTemplate }o--|| SoulDocument : "SoulAssignmentLink"
    AgentTemplate ||--o{ AgentTemplateVersion : "has versions (skills only)"
```

</details>

**Key invariant: one active soul per template.** Multiple templates can share a
soul. Instances inherit their soul through their template assignment. On one
device a partial unique index enforces it; two devices that reassign a
template's soul concurrently can still end with each other's choice, a
residual recorded in ADR 0081.

At wake time, `TaskAgentWorkflow` and `ProjectAgentWorkflow` resolve the active
soul and inject personality under `## Your Personality`, while skills go under
`## Your Operational Directives`. Templates without a soul assignment fall back
to the legacy combined `## Your Personality & Directives` format.

# Seeded defaults

`AgentTemplateService.seedDefaults()` seeds seven named templates:

| Template | Kind |
|----------|------|
| `Laura` | `taskAgent` |
| `Tom` | `taskAgent` |
| `Project Analyst` | `projectAgent` |
| `Scribe` | `eventAgent` |
| `Shepherd` | `dayAgent` (Daily OS) |
| `Template Improver` | improver |
| `Meta Improver` | improver |

`Scribe` is what makes event recaps usable out of the box: a category opts in by
pointing `Category.defaultEventTemplateId` at it (or at any other
`eventAgent`-kind template). Without a seeded event template the category picker
would have nothing to offer.

Six seeded souls form a personality palette — Laura, Tom, Max, Iris, Sage and
Kit — with three default assignments: Laura soul → Laura task template, Tom soul
→ Tom task template, Laura soul → Project Analyst. Max, Iris, Sage and Kit are
available for manual assignment.

**A deleted default stays deleted** (ADR 0100). Seeding runs at every start,
but it never undoes what the user did with a default:

- A default template or soul is created only when no row is stored under
  its id, **a tombstone included** (`getEntityIncludingDeleted`). A default a
  later release adds has no row yet and is seeded as usual.
- A default assignment is made only for a template that has never had a soul
  assignment — a removed one counts (`AgentRepository.hasAnyLinkFrom`) — and
  only while the template and the soul both exist. A soul the user
  unassigned or replaced stays that way; the seed no longer repairs
  assignments.
- The template row, the soul document row and the assignment link are
  stamped at `agentSeedInstant` (the epoch), and the assignment has the
  deterministic id `seededSoulAssignmentLinkId(templateId)`. A device that
  seeds before a peer's deletion, unassignment or rename has reached it
  writes a version concurrent with that change, and last-writer-wins gives
  the change the later instant on every device.
- The seeded assignment yields to any other assignment row of its template
  (`AgentRepoLinks.upsertLink`): an older build's assignment under a random
  id, live or removed, keeps a received seed from being stored, and any
  other assignment written retires a live seed at the epoch.
- Each check and its write run in one transaction, so a peer's deletion
  received meanwhile is never overwritten.

![Seeded defaults](diagrams/templates-souls-evolution-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Edited"]}
  [*] --> Absent
  Absent --> Seeded: start, no row stored (stamped at the epoch)
  Seeded --> Edited: the user edits it
  Seeded --> Deleted: the user deletes it
  Edited --> Deleted: the user deletes it
  Deleted --> Deleted: start — the tombstone is a stored row, the seed skips
  Seeded --> Deleted: a peer's deletion arrives (it wins the later instant)
  Deleted --> Edited: a peer's edit made concurrently at a later instant arrives
  note right of Deleted
    A default a device seeded before the
    deletion reached it loses to it too.
  end note
```

</details>

The checked model is the seeded kind of `specs/tla/AgentReplication.tla`.

`SoulDocumentService` manages the lifecycle: `createSoul()` (entity + initial
version + head), `createVersion()` (archive every non-archived version, create
the new active one), `assignSoulToTemplate()`, `resolveActiveSoulForTemplate()`
(link → head → version chain), and `getTemplatesUsingSoul()` for reverse lookup.

The head is what makes a version active; the status field only mirrors it.
Two devices editing offline can leave two versions marked active, or a head
naming a version the other device archived — each row is its own synced
entity. Every read resolves through the head, so all devices agree on the
active version, and the next edit archives the rest
(`specs/tla/VersionHeads.tla`, ADR 0068).

# The evolution session

`TemplateEvolutionWorkflow` is the multi-turn session runtime, handling both
template evolution (skill changes) and soul evolution (personality changes):

1. Gather template context, metrics and soul context.
2. Create an `EvolutionSessionEntity`.
3. Start a conversation with `EvolutionStrategy`.
4. Record evolution notes, structured ritual recap state and proposal state.
5. Create a new template version **only after approval** (`propose_directives`).
6. Optionally create a new soul version (`propose_soul_directives`) — this
   affects **all** templates sharing the soul.
7. Persist an `EvolutionSessionRecapEntity` from the explicit
   `publish_ritual_recap` tool payload plus the approved-change rationale,
   ratings and transcript snapshot.

![The evolution session](diagrams/templates-souls-evolution-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Completed"]}
  [*] --> Active: startSession()
  Active --> Completed: approveProposal() / completeSoulSession()
  Active --> Abandoned: abandonSession() / a stale-session sweep
  Abandoned --> Completed: the owner approves after a peer's sweep
  Completed --> [*]
  Abandoned --> [*]
  note right of Completed
    never left: a concurrent sweep loses to it on every device
  end note
```

</details>

**Only one active evolution session per template** at a time, and only on the
device that started it: the conversation lives in that device's memory, so
only that device approves. Any device abandons a session it reads as active —
`startSession` and every approval sweep stale ones
(`_abandonStaleActiveSessions`), and the chat page abandons its session when
the user leaves.

**An approval is one transaction.** `approveProposal` and
`completeSoulSession` create the version, persist the notes and the recap and
complete the session together. A failure part-way leaves nothing behind, so a
retry creates exactly one version. An approval of a session that is already
completed returns the version the row names. That is the case where the
transaction committed and then the outbox flush failed. Across devices, a
completed session outranks a concurrent abandonment, and an abandonment
outranks `active` (`resolveConcurrentAgentEntityOverride`). Without that rule
a peer's sweep a minute after the approval recorded the adopted proposal as
abandoned everywhere, and the feedback extraction read it as a negative
signal. The session row is also received in one transaction
(`specs/tla/EvolutionSession.tla`, ADR 0081).

**A proposal is a whole rewrite, so the session must be shown what is in
effect.** `propose_directives` carries complete `general_directive` and
`report_directive` strings and approval writes them verbatim, so whatever the
context builder displays is the baseline that gets adopted. For task agents
`EvolutionContextBuilder` therefore renders the *effective* directives rather
than the stored ones — the substituted report contract, and nothing at all where
a stock template's seeded directive used to appear.

Every task-agent session also gets a `## What The Wake Already Carries` block,
whether or not the template adds anything: the built-in prompt is framed as
**default behaviour the directive may change**, with only two limits that are not
preferences (no fabrication; the agent never undoes the user's own actions on its
own judgement). It asks the session to **declare** each override — *"Default: X.
Here: Y, because Z."* — because the wake receives both texts, and a declared
departure is followed exactly where an unexplained contradiction makes the agent
record a conflict instead. Without that block a session looking at an evolved
directive has no idea a code-owned layer exists, and restates or contradicts it.

The UI splits into two surfaces: `EvolutionReviewPage` (a history-first ritual
home) and `EvolutionChatPage` (the active negotiation loop). Session history
cards prefer the persisted recap `tldr`, falling back to
`session.feedbackSummary` when it is absent or empty.

The home is **three blocks in one order** — what you can do now, what the agent
has been doing since you last spoke, and what the two of you decided last time —
and the first block is state-correct: a start card when nothing is pending, the
proposal card when a session is waiting. There is deliberately no hero banner;
the app bar carries the agent's own name, so the bare string `1-on-1`
(`agentRitualReviewTitle`) is not rendered on the home at all. The phrase still
occurs inside labels that need it — *Start a 1-on-1*, *Past 1-on-1s*, *Wakes
since last 1-on-1* — the removed repetition was the title being restated as
decoration, not the words themselves.

Both surfaces hold their content to `DetailContentWidth` so prose keeps one
reading measure on a desktop window. The composer is the exception and uses
`EvolutionComposerWidth`: `DetailContentWidth` centres on *both* axes, and a
both-axes centre in a `bottomNavigationBar` slot expands to the full window
height, leaving the transcript zero height.

`EvolutionMessageList` is shared by the template and soul chats; only the
system-token resolver differs (`resolveTemplateSystemText` /
`resolveSoulSystemText`). Turn roles are separated by position and containment
rather than by two competing fills: assistant prose is unbubbled, the user's
turn is contained and narrower than the measure, and a system note is a quiet
centred line. Until a session exists the chat shows `EvolutionSessionOpening`
rather than a transcript, and `AgentTypingIndicator` marks the agent
composing — it animates perpetually, so a test that reaches either must `pump`
rather than `pumpAndSettle`.

**Rich cards in the chat are A2UI surfaces the model asks for by tool.**
The model calls `render_surface(surfaceId, rootType, data)`; `GenUiBridge`
turns it into one A2UI v1.0 `createSurface` message for the session's
`EvolutionSurfaces` — an `a2ui_core` `MessageProcessor` of the evolution
catalog (`buildEvolutionCatalog`) — and `EvolutionMessageList` draws each
as `a2ui_flutter`'s `A2uiSurface`. The model never writes A2UI itself. The
processor checks the component against its type's schema before anything
is created: a `rootType` the catalog does not have, `data` that is not an
object, or properties the schema refuses draw nothing. The bridge throws a
`GenUiBridgeException` and `EvolutionStrategy` answers the call with its
reason (`Error: surface not drawn — …`, naming each property), so a
surface is never drawn as a type the model did not ask for. A null property
counts as not given, which the app's own proposal surfaces rely on. A
surface the model did not name gets an id of its own
(`surface-unnamed-<n>`); one it names again is updated in place, and an
update the schema refuses leaves the card already on screen as it was. An
updated surface is not announced to the chat again: its card redraws
itself. A card's widgets
send the user's choice as an A2UI action on the surface
(`evolutionAction`, through `EvolutionSurfaceScope`), what was chosen in
the action's `context`; `GenUiEventHandler` routes it from the processor's
`onAction`.

**Both review pages hang off a `/review` sub-route, declared once.** The
template detail page beams to `/settings/agents/templates/<templateId>/review`
(souls use `/settings/agents/souls/<soulId>/review`). Each is a
`SettingsSubRoute` on the `agents/templates` / `agents/souls` entry in
[`settings_routes.dart`](../../../lib/features/settings/routing/settings_routes.dart),
beside the detail route it extends. On mobile `SettingsLocation` stacks the
review above the detail page, so Back returns to the template or soul; on
desktop the URL reaches the settings detail pane, whose panel host resolves it
against the same entry. The resolver prefers the deeper `…/:templateId/review`
match over `…/:templateId`, so the review can never be mistaken for the detail
body.

`EvolutionMessageInput` reuses the chat recorder controller for batch voice
input. Successful transcripts populate the composer; failures render the
provider's diagnostic detail in an error toast and clear the consumed recorder
result so the same failure is not replayed on rebuild.

`ritualSummaryMetricsProvider` exposes only the retained signals: lifetime wake
count, wakes since the last completed ritual, token usage since the last
completed ritual, and 30-day wake activity buckets.

# Improver agents

An improver is a scheduled agent whose job is to open evolution sessions with
richer context.

![Improver agents](diagrams/templates-souls-evolution-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Approval"]}
  Wake["Scheduled improver wake"] --> Feedback["FeedbackExtractionService.extract()"]
  Feedback --> Threshold{"At least 3 feedback items?"}
  Threshold -->|No| Reschedule["Update watermark and schedule next ritual"]
  Threshold -->|Yes| Context["RitualContextBuilder.buildRitualContext()"]
  Context --> Session["TemplateEvolutionWorkflow.startSession()"]
  Session --> Home["EvolutionReviewPage shows pending card and history"]
  Home --> Chat["EvolutionChatPage negotiation loop"]
  Chat --> Approval{"Proposal approved?"}
  Approval -->|Yes| Recap["Persist EvolutionSessionRecapEntity"]
  Approval -->|No, abandoned| Reschedule
  Recap --> Reschedule
```

</details>

`ImproverAgentWorkflow` loads `activeTemplateId`, extracts classified feedback
since the last watermark, **skips the ritual when fewer than 3 feedback items
exist**, builds ritual context from feedback, reports, observations, versions and
metrics, starts the session, then updates the feedback scan watermark and
schedules the next ritual.

Meta-improvers reuse the same workflow, distinguished only by
`recursionDepth > 0` (ADR 0012).

# Standalone soul evolution

Soul personality evolves two ways:

1. **During a template ritual** — the evolution agent can opportunistically
   propose soul changes via `propose_soul_directives` alongside skill changes.
2. **A standalone soul session** — a dedicated 1-on-1 focused exclusively on
   personality.

![Standalone soul evolution](diagrams/templates-souls-evolution-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["Approve"]}
  SoulDetail["Soul detail page"] --> Review["SoulEvolutionReviewPage"]
  Review --> Chat["SoulEvolutionChatPage"]
  Chat --> Start["startSoulSession(soulId)"]
  Start --> Feedback["FeedbackExtractionService.extractForSoul()"]
  Feedback --> T1["extract(template1)"]
  Feedback --> T2["extract(template2)"]
  T1 --> Merge["Merged feedback by template"]
  T2 --> Merge
  Merge --> Context["SoulEvolutionContextBuilder"]
  Context --> LLM["Conversation with personality evolution agent"]
  LLM --> Approve{"Soul proposal approved?"}
  Approve -->|Yes| Version["Create SoulDocumentVersionEntity"]
  Approve -->|No| Continue["Continue conversation or abandon"]
```

</details>

`startSoulSession(soulId)` aggregates feedback from **all templates sharing the
soul**, `SoulEvolutionContextBuilder` builds personality-focused context with
cross-template feedback grouped by source template, only
`propose_soul_directives` is available (no `propose_directives`), and
`completeSoulSession()` creates a new `SoulDocumentVersionEntity`.

Session entities reuse `EvolutionSessionEntity` with `agentId = soulId` and
`templateId = soulId`.
