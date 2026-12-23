---
type: Feature Module
title: Relationships
description: A personal CRM carried by two journal variants — why check-ins are bound to a person twice, how the People list orders by recency without an N+1, what the delete cascade reaches, how the deterministic agent tier tracks cadence at zero inference cost, how the LLM tier turns a fired escalation into a briefing, a banner and chat without ever seeing a contact channel, how a spoken check-in reaches a transcript now that automated transcription resolves any subject entity rather than only tasks, and how the same cadence verdict is projected onto an OS alarm for the case a banner cannot reach.
resource: ../../lib/features/relationships
tags: [relationships, check-ins, journal-entity, privacy]
status: stable
generated: { by: claude-code/opus-5.5, at: 2026-12-13T22:39:31Z }
stale_after: 2027-03-01
sources:
  - id: tla-lifecycle
    resource: ../../specs/tla/RelationshipAgentLifecycle.tla
    title: The person, their agent and every writer of its lifecycle, model-checked
    last_modified: 2026-09-30
  - id: tla-cadence
    resource: ../../specs/tla/RelationshipCadence.tla
    title: The check-in cadence derived on devices in different time zones, model-checked
    last_modified: 2026-10-02
  - id: adr-0111
    resource: ../../docs/adr/0111-a-tracked-person-keeps-their-agent.md
    title: ADR 0111 — a tracked person keeps their agent
    last_modified: 2026-09-30
  - id: adr-0114
    resource: ../../docs/adr/0114-every-device-reads-a-stored-time-the-same-way.md
    title: ADR 0114 — every device reads a stored time the same way
    last_modified: 2026-10-02
  - id: calendar
    resource: ../../lib/features/relationships/model/relationship_calendar.dart
    title: How a stored journal time is read, the same on every device
    last_modified: 2026-10-02
  - id: tla-wake-outcome
    resource: ../../specs/tla/AgentWakeOutcome.tla
    title: The outcome of the last wake, on every device, model-checked
    last_modified: 2026-10-02
  - id: adr-0115
    resource: ../../docs/adr/0115-the-last-wake-outcome-is-two-watermarks.md
    title: ADR 0115 — the last wake's outcome is two watermarks
    last_modified: 2026-10-02
  - id: reconciliation
    resource: ../../lib/features/relationships/runtime/relationship_agent_reconciliation.dart
    title: reconcileRelationshipAgent and markStampAfter — where the user's latest word puts the agent, and how a mark is stamped
    last_modified: 2026-10-02
  - id: sync-runtime
    resource: ../../lib/features/sync/matrix/sync_event_processor_agent_handlers.dart
    title: Runtime restoration after synced relationship prerequisites arrive
    last_modified: 2026-09-12
  - id: adr-0138
    resource: ../../docs/adr/0138-a-persons-timeline-is-their-relationship-links.md
    title: ADR 0138 — a person's timeline is their relationship links
    last_modified: 2026-10-15
  - id: adr-0200
    resource: ../../docs/adr/0200-an-event-with-a-person-counts-as-contact.md
    title: ADR 0200 — an event with a person counts as contact
    last_modified: 2026-12-19
  - id: adr-0175
    resource: ../../docs/adr/0175-relationship-agents-recall-what-facts-do-not-list.md
    title: ADR 0175 — relationship agents recall what FACTS do not list
    last_modified: 2026-11-29
  - id: relationship-memory
    resource: ../../lib/features/relationships/workflow/relationship_memory.dart
    title: The recall tool, its gate and its corpus
    last_modified: 2026-11-30
  - id: adr-0176
    resource: ../../docs/adr/0176-relationship-agents-digest-their-notes-before-they-are-pruned.md
    title: ADR 0176 — relationship agents digest their notes before they are pruned
    last_modified: 2026-11-30
  - id: relationship-observation-memory
    resource: ../../lib/features/relationships/workflow/relationship_observation_memory.dart
    title: The notes a wake reads — newest verbatim, older ones digested by month
    last_modified: 2026-11-30
  - id: timeline-repo
    resource: ../../lib/features/relationships/repository/person_timeline_repository.dart
    title: PersonTimelineRepository — the timeline's links and notes
    last_modified: 2026-10-15
  - id: timeline-model
    resource: ../../lib/features/relationships/model/person_timeline.dart
    title: buildPersonTimeline — sections, photo days, filters, About
    last_modified: 2026-10-16
  - id: src
    resource: ../../lib/features/relationships
    title: Relationships feature source
    last_modified: 2026-10-28
  - id: queries
    resource: ../../lib/database/database_relationship_queries.dart
    title: Relationship and check-in queries
    last_modified: 2026-09-06
  - id: model
    resource: ../../lib/classes/relationship_data.dart
    title: RelationshipData, RelationshipStatus, ContactChannel, AvatarCrop
    last_modified: 2026-09-09
  - id: persona-avatar
    resource: ../../lib/features/relationships/ui/shared/persona_avatar.dart
    title: PersonaAvatar — the four faces of a person
    last_modified: 2026-09-09
  - id: image-resolver
    resource: ../../lib/features/journal/ui/widgets/journal_image_resolver.dart
    title: JournalImageResolver — file, stand-in or nothing, and when that changes
    last_modified: 2026-09-09
  - id: avatar-actions
    resource: ../../lib/features/relationships/ui/widgets/person_photo_actions.dart
    title: PersonPhotoActions — choose, paste, re-crop, remove, with the surfaces injected
    last_modified: 2026-09-09
  - id: crop-geometry
    resource: ../../lib/features/relationships/ui/shared/cover_crop_geometry.dart
    title: CoverCropGeometry — the renderer's model, for the surface that edits it
    last_modified: 2026-09-09
  - id: photo-card
    resource: ../../lib/features/relationships/ui/widgets/person_photo_card.dart
    title: PersonPhotoCard — face and banner in the person form
    last_modified: 2026-09-09
  - id: list-model
    resource: ../../lib/features/relationships/ui/model/people_list_model.dart
    title: The People list's bands, pills and summary — pure logic
    last_modified: 2026-11-22
  - id: capture-sheet
    resource: ../../lib/features/relationships/ui/widgets/check_in_capture_sheet.dart
    title: The check-in composer, its form handle and pinned actions
    last_modified: 2026-09-13
  - id: speech-state
    resource: ../../lib/features/relationships/ui/widgets/check_in_speech_state.dart
    title: CheckInSpeechPhase — the composer's speech phases and the save rule
    last_modified: 2026-09-13
  - id: narrative-field
    resource: ../../lib/features/relationships/ui/widgets/check_in_narrative_field.dart
    title: CheckInNarrativeField — every phase rendered in place of the text
    last_modified: 2026-09-13
  - id: inline-recorder
    resource: ../../lib/features/relationships/ui/widgets/check_in_inline_recorder.dart
    title: CheckInInlineRecorder — the shared InlineRecorder in the check-in's words
    last_modified: 2026-11-22
  - id: shared-inline-recorder
    resource: ../../lib/features/speech/ui/widgets/recording/inline_recorder.dart
    title: InlineRecorder — the app's recorder, embedded and started on mount
    last_modified: 2026-11-22
  - id: person-action-bar
    resource: ../../lib/features/relationships/ui/widgets/relationship_action_bar.dart
    title: RelationshipActionBar — the mic on the shared recording row, and +
    last_modified: 2026-11-30
  - id: timeline-card
    resource: ../../lib/features/design_system/components/timeline/design_system_timeline_card.dart
    title: Timeline card header and slices — a card per section of a lazy timeline
    last_modified: 2026-11-30
  - id: composer-header
    resource: ../../lib/features/relationships/ui/widgets/check_in_composer_header.dart
    title: CheckInComposerHeader — the pinned heading with its status line
    last_modified: 2026-09-13
  - id: context-pickers
    resource: ../../lib/features/relationships/ui/widgets/check_in_pickers.dart
    title: The check-in pickers — how, when and how it felt, for the form and the page
    last_modified: 2026-10-10
  - id: meta-summary-line
    resource: ../../lib/features/relationships/ui/widgets/check_in_meta_summary_line.dart
    title: CheckInMetaSummaryLine — a saved check-in's facts in the task header's grammar
    last_modified: 2026-10-10
  - id: duration-picker
    resource: ../../lib/features/relationships/ui/widgets/check_in_duration_picker.dart
    title: The check-in duration picker — ranked chips over the shared wheel
    last_modified: 2026-09-06
  - id: duration-ranking
    resource: ../../lib/features/relationships/state/check_in_duration_suggestions_controller.dart
    title: checkInDurationSuggestionsControllerProvider
    last_modified: 2026-09-06
  - id: shared-duration-picker
    resource: ../../lib/features/design_system/components/time_pickers/duration_picker_modal.dart
    title: showDurationPicker — the design-system duration modal both hosts share
    last_modified: 2026-09-06
  - id: person-form
    resource: ../../lib/features/relationships/ui/widgets/relationship_form.dart
    title: The add/edit person form — its sections, driven through a handle
    last_modified: 2026-11-04
  - id: person-editor-page
    resource: ../../lib/features/relationships/ui/pages/relationship_editor_page.dart
    title: The person editor page — /people/new and /people/<id>/edit
    last_modified: 2026-11-04
  - id: agent-editor-scaffold
    resource: ../../lib/features/agents/ui/agent_editor_scaffold.dart
    title: AgentEditorScaffold — the page both the goal and the person editor are
    last_modified: 2026-11-04
  - id: chat-pane
    resource: ../../lib/features/relationships/ui/widgets/relationship_chat_pane.dart
    title: The per-person chat pane and its agent header
    last_modified: 2026-09-06
  - id: contact-import
    resource: ../../lib/features/relationships/ui/pages/contact_import_page.dart
    title: Contact import and its review step
    last_modified: 2026-09-09
  - id: adr-0038
    resource: ../../docs/adr/0038-relationship-domain-model.md
    title: ADR 0038 — Relationship domain model
    last_modified: 2026-08-19
  - id: runtime
    resource: ../../lib/features/relationships/runtime/relationship_agent_phase_a.dart
    title: RelationshipAgentPhaseA — the deterministic tier
    last_modified: 2026-09-16
  - id: workflow
    resource: ../../lib/features/relationships/workflow/relationship_agent_workflow.dart
    title: RelationshipAgentWorkflow — the LLM tier
    last_modified: 2026-10-28
  - id: adr-0059
    resource: ../../docs/adr/0059-relationship-agent-runtime-and-nudge-generalization.md
    title: ADR 0059 — Relationship agents on the shared runtime
    last_modified: 2026-08-19
  - id: subject-agent
    resource: ../../lib/features/agents/service/subject_agent_lookup.dart
    title: SubjectAgentResolver — the kind-agnostic agent lookup
    last_modified: 2026-08-26
  - id: briefing-card
    resource: ../../lib/features/relationships/ui/widgets/relationship_briefing_card.dart
    title: RelationshipBriefingCard — the briefing on the shared AI panel
    last_modified: 2026-09-13
  - id: ai-card-chrome
    resource: ../../lib/features/agents/ui/widgets/ai_card_chrome.dart
    title: aiCardDecoration — the chrome every agent report card shares
    last_modified: 2026-12-04
  - id: transcript-wait
    resource: ../../lib/features/relationships/service/check_in_transcription_service.dart
    title: CheckInTranscriptionService — waiting for a spoken check-in's transcript
    last_modified: 2026-09-13
  - id: runner
    resource: ../../lib/features/ai/services/skill_inference_runner.dart
    title: SkillInferenceRunner — why a failed transcription never throws
    last_modified: 2026-09-12
  - id: automation
    resource: ../../lib/features/ai/helpers/profile_automation_resolver.dart
    title: ProfileAutomationResolver — subject-shaped profile resolution
    last_modified: 2026-08-19
  - id: reminders
    resource: ../../lib/features/relationships/service/relationship_reminder_service.dart
    title: RelationshipReminderService — the OS-reminder projection
    last_modified: 2026-09-16
  - id: adr-0039
    resource: ../../docs/adr/0039-relationship-check-in-reminders.md
    title: ADR 0039 — Relationship check-in reminders
    last_modified: 2026-08-19
  - id: contacts
    resource: ../../lib/features/relationships/service/contacts_service.dart
    title: ContactsService — the flutter_contacts boundary
    last_modified: 2026-08-19
  - id: mapper
    resource: ../../lib/features/relationships/service/contact_import_mapper.dart
    title: The only file that knows the plugin's types
    last_modified: 2026-08-19
  - id: pending
    resource: ../../lib/features/relationships/service/pending_interaction_store.dart
    title: PendingInteractionStore — the device-local post-call marker
    last_modified: 2026-08-19
  - id: adr-0041
    resource: ../../docs/adr/0041-relationship-contact-linking.md
    title: ADR 0041 — Relationship contact linking
    last_modified: 2026-08-24
---

A person the user deliberately tracks is a `JournalEntity.relationship`; each
logged interaction with them is a `JournalEntity.checkIn`. Both ride the journal
table, so sync, categories, the `private` flag, export and purge apply with **no
new infrastructure and no schema change** (ADR 0038 decision 4).

**The visible experience is gated by `enableRelationshipsFlag`.** With it off,
`NavService` yields no People destination and the `/people` beamer delegate is
never mounted; the entities and their queries still exist, so a device that
syncs relationships in with the flag off stores them and shows nothing.

**Check-ins are in the Logbook; people are not** (ADR 0064, amending
ADR 0038 Decision 2). `entryTypes` lists `CheckIn`, gated on `enableRelationshipsFlag`
like events and habits (`computeAllowedEntryTypes`), so it is a filter chip
of its own and the feed shows a check-in at its time. `JournalCard` names
the row for its person — "Check-in with {name}", read through
`relationshipNameProvider`, falling back to "Check-in" while the name loads
or for a person hidden as private, and re-read on the person's own and the
private-toggle notifications — puts the note it was logged with below,
and opens `/people/<relationshipId>/check-ins/<checkInId>` with the
opens-elsewhere glyph, as an event row does. `Relationship` is not in
`entryTypes`; its card branch exists only because the switch over the
sealed union is exhaustive. A Logbook selection saved before `CheckIn`
existed gains it once (see [browse and linking](journal/browse-and-linking.md)).
**Search returns them** like any entry (ADR 0139, superseding ADR 0064
decision 3): a Logbook text search queries `CheckIn` with the other selected
types, and the full-text index carries a check-in's note, its topics and its
*Pay attention to* / *Avoid* lines (`Fts5Db.insertText`). Search runs on the
device for its own user, so hiding them protected nothing; the `private`
flag a check-in inherits from its person hides it in search as in the feed.
Check-ins are not embedded — vector search resolves its hits to tasks only.
A person is still not a Logbook type, so a name alone is not a search term:
the People list has its own search for that (see *The People list and the
desktop split*).

# Bound twice, on purpose

A check-in is tied to its relationship through **two independent mechanisms**,
and neither is redundant:

| Binding | Written by | Read by |
|---------|-----------|---------|
| `RelationshipLink` row in `linked_entries` | `PersistenceLogic.createLink` | the generic linked-entries machinery, and future link-only consumers |
| `CheckInData.relationshipId`, denormalized into the journal `subtype` column by `toDbEntity` | `RelationshipRepository.createCheckIn` | every query this feature runs, and `affectedIds` |

The denormalized copy is what makes "check-ins for this person" an **indexed
`type` + `subtype` filter** instead of a link traversal — the
`HabitCompletionData.habitId` precedent. It is also what lets a check-in's
`affectedIds` emit the relationship id as a precise token, so the detail
provider reloads on a check-in write without subscribing to anything else.

The link row is the part that will matter later, and the part the delete cascade
deliberately leaves behind — see [what the cascade does not
reach](#what-the-cascade-does-not-reach).

**One `RelationshipLink` type serves two endpoint kinds.** The same type binds a
relationship to its check-ins *and* to its linked tasks, so a link row alone does
not say which it is. `RelationshipRepository.getLinkedTasks` therefore reads the
typed link rows, then resolves the task subset through
`JournalDb.getLiveTasksByIds`, which filters on the indexed journal `type`
column — a person's whole check-in history is never deserialized only to be
discarded. Scoping the read to `RelationshipLink` also keeps it in step with
`unlinkTask`, which removes exactly that type: a task surfaced through some
other link type would render an unlink action that could never succeed.

# What a check-in holds

A check-in is a container (ADR 0062). Its comments, recordings and photos
are entries of their own — `JournalEntry`, `JournalAudio`, `JournalImage`
(`isCheckInEntryKind`) — each linked check-in → entry with a `BasicLink` and
inheriting the check-in's category and privacy. The text a check-in was
saved with before it held entries stays in its `entryText` and is shown, and
given to the agent, as its first entry: the migration happens at read time,
nothing is rewritten.

![What a check-in holds](diagrams/relationships-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["C"]}
  P[RelationshipEntry] -->|RelationshipLink| C[CheckInEntry<br/>entryText = legacy narrative]
  C -->|BasicLink| T[JournalEntry<br/>comment]
  C -->|BasicLink| A[JournalAudio<br/>transcript in entryText]
  C -->|BasicLink| I[JournalImage]
```

</details>

| Read | Filter | Used by |
|---|---|---|
| `getAllEntriesForCheckIns(ids)` | none — private entries included | the agent's FACTS, Phase A, the delete cascade |
| `getCheckInEntries(id)` | the private-entry display preference | the UI |

Both return entries in the order they were added — by the link's creation,
not the entry's own date, so a photo taken last week and attached today is
today's addition — and leave out deleted entries, hidden links and anything
linked from a check-in that is not a comment, recording or photo. Every write that changes what a check-in holds saves the check-in
again (`touchCheckIn`), because its `updatedAt` is the agent's "evidence
changed" signal — see the deterministic tier below. A rejected touch (a
synced edit of the same check-in landed in between) is read and saved once
more, and a second rejection is logged. Deleting a check-in, or its person,
tombstones the entries the check-ins alone hold; one that also belongs to
something still live is left alone, while a link from something already
deleted — another check-in removed earlier — no longer keeps it. The person counts as one of the owners: a
dictation is recorded against the person before its check-in exists, so its
recording carries a link from the person as well.

## Opening a check-in

A check-in row opens the check-in itself, not its edit sheet, laid out like
a task's detail page (design panel 2026-09-19; aligned tier for tier with
the task header on 2026-10-10).
[`CheckInDetailView`](../../lib/features/relationships/ui/widgets/check_in_detail_view.dart)
centres its content at `kDetailContentMaxWidth`, the task page's reading
width, and reads top to bottom:

* **The header** is the task header's tiers. The task's own
  `TaskHierarchyCrumb` names the person's category (its colour square and
  name, from `entitiesCacheServiceProvider`) and the person in full; the
  person segment leads back to their page. The title (*Check-in with Pip*)
  wears `detailPageTitleStyle`, the task title's tier. Under it,
  [`CheckInMetaSummaryLine`](../../lib/features/relationships/ui/widgets/check_in_meta_summary_line.dart)
  draws type · start · length · feeling in its read-out form
  (`readOut: true`): the facts as words with their glyphs, no tag around
  any — the feeling's glyph in its `sentimentColor`, its word in the fact
  ink — and an unset length or feeling as the muted dashed offer, the one
  shape that means "nothing here yet". Each fact edits only its field in
  place through the composer's pickers (`showCheckInTypePicker`,
  `pickCheckInStart`, `showCheckInDurationPicker`,
  `showCheckInSentimentPicker`) and saves the check-in at once; the topics
  follow, folded the way a task folds its labels (two named, the rest as
  "+N"), and open the edit sheet where they change. *Edit check-in* lives
  in the top bar's ⋮ (`check-in-detail-menu`), opening the composer for
  everything no read-out edits: a dashed pill at the end of the facts read
  as one more empty fact. The form keeps the tag lane, its last lever
  folding out the details. The top bar's back is a
  `DesignSystemIconAction` with the chevron a task's page and the person
  hero lead back with.
* **A faint rule, then the logged note** on the page itself, where a task
  keeps its description (`TaskForm`'s `decorative.level01` divider): the
  user's own words, not boxed under a caption.
* **Next time** in the person page's own card,
  [`PersonBriefCard`](../../lib/features/relationships/ui/widgets/person_brief_card.dart)
  with `showProvenance: false` — the note to bring up as its headline, what
  to avoid under it — so the two pages draw the same notes one way. It
  follows the logged note rather than preceding it (a reader opens a
  check-in for what was said; the derived notes come after) and wears the
  linked entry cards' horizontal `step2` margin, so the page has one card
  edge.
* **Leaving while a take is live asks first.** The view sits in a
  `PopScope` that holds the route while `_recording`; the system back and
  the bar's back both run `_confirmLeaveRecording` — the recorder's own
  Discard question, since only the audio is at stake — and Discard cancels
  the take before leaving. A page torn down another way (a route change,
  the desktop pane swapping people) hands the take to the recording strip
  in `dispose` (`setInlineHostVisible(visible: false)`) — through the recorder held in `_recorder` since
  Dictate was pressed, because `ref` may not be touched in `dispose` — so
  an escaped take can still be stopped; and the header's read-outs and its
  Edit are held while `_recording` — shown at the low ink, taking no tap —
  since an edit sheet or a
  picker over a running recorder was the same leak through another door. Before this, going back mid-take left a
  recording running with nothing on screen to stop it.
* **One rail, one tier.** The list's gutter is the person page's `step5`
  rail less the `step2` every card adds as its margin, and the crumb, the
  title, the read-outs, the rule and the note sit on that same `step2`
  edge, so the three People pages put their text on one left edge; the
  Next time card takes the design system's own card inset, as every card
  on the person page does, and the person page's `PersonCardHeader`; the
  title names
  the nickname where there is one (`Check-in with Pip`, as the composer
  says — and the person hero's one-liner says `Pip`, bare, not `"Pip"` in
  ASCII quotes); and the bar's Add comment is a speech bubble
  (`LottiIcons.chat`), so the page's one pencil is Edit.
* **The timeline**: what the check-in holds, through the journal's own
  `LinkedEntriesWidget`; the text it was logged with sits above, under the
  rule. The Timer / Audio
  / Images filters appear only from the fifth entry
  (`CheckInDetailView.filtersFrom`, via `showActivityFilters`): a short
  timeline has nothing to filter, and without the bar the list applies no
  filter at all, so one set earlier cannot strand cards out of reach.
* **A floating glass action bar** (`DesignSystemGlassStrip` with the shared
  glass pill and round buttons) adds to the timeline: *Dictate* as the
  primary pill — a recording made with the check-in as its `linkedId`, the
  bar becoming the recorder meanwhile — then *Comment*, which starts an
  empty comment card the way a task's text entry starts
  (`startCommentOnCheckIn`) and brings it into view with its editor focused
  — one left blank is removed when the view closes
  (`discardCommentIfBlank`), and never counted as a comment — *Photo*
  through `importImagesForPlatform`, and last the *Add* plus a logbook
  entry's bar carries: the shared `CreateEntryModal`, opened through
  `EntryCreationService.showCreateEntryModal` with the check-in as host, for
  the long tail — a note, a voice note, a linked task, a timer, an image
  imported, captured or pasted from the clipboard. The sheet decides its rows
  by host type, so the task-only ones (a checklist, pull request tracking)
  stay out; its image rows take the check-in's own
  `CheckInPhotoAnalysisTrigger` (`imageAnalysisTrigger`), so a picture added
  there is analysed exactly like one from *Photo*. The bar wraps rather than overflows at large text on a narrow
  phone.

Each change to what the check-in holds touches it, so the briefing catches
up: a recording at once; a comment once it has words (an empty one is no
evidence); photos only when the picker actually added one, since a cancelled
picker changed no evidence. What the Add sheet creates is caught by the
view instead (`_touchIfEntriesChanged`): the detail and the link list reload
on the link, and a held entry newer than the check-in saves it once. An entry
counts from the later of its own last change and its link's creation, so a
picture imported long ago — its entity reused, its date old — is new evidence
when it is attached now. A note, a timer, a
voice note or an image from the sheet is a `JournalEntry`, `JournalAudio` or
`JournalImage` and so is held like the bar's own; a task started from the
sheet is not (`isCheckInEntryKind`): it is linked from the check-in and
listed in its timeline — which shows whenever anything is linked, not only
when something is held — but the agent does not read it and the delete
cascade leaves it alone. On phones the route hides the bottom navigation
(`peopleRouteHidesBottomNav`), as the chat does, so the bar is not covered.
The row in the log says what the check-in holds on its meta line
(`checkInHoldsLabelOf`: *1 recording · 1 comment*), fed by `RelationshipDetail.checkInEntries`, the
display-filtered `getEntriesForCheckIns`.

![Opening a check-in](diagrams/relationships-2.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["DetailPane"]}
    [*] --> Person: /people/<id>
    Person --> DetailPage: /people/<id>/check-ins/<checkInId> on a phone — CheckInDetailPage stacks
    Person --> DetailPane: the same path on desktop — the pane's third face
    DetailPage --> Person: back beams to the person
    DetailPane --> Person: back beams to the person
```

</details>

`RelationshipsLocation` writes `NavService.desktopRelationshipCheckInId`
from the `/check-ins/<id>` segment, exactly as it writes the chat flag, so
the pane shows the person, the chat or one check-in and never disagrees with
the address bar. A check-in deleted while open says so (*This check-in no
longer exists*) instead of rendering empty, and a detail that fails to load
says *Error* rather than spinning.

# A person's two images

`RelationshipData` carries an **avatar** (`avatarImageId` + `avatarCrop`) and a
**banner** (`bannerImageId` + `bannerCropX`). Both ids point at ordinary
`JournalImage` entries.

**The avatar renders.** `PersonaAvatar` has four faces, decided by
`avatarImageId` and what its file is doing: no photo (the tinted initial,
pixel-for-pixel what shipped before); the photo inside a ring of the persona
accent; the ThumbHash stand-in inside the ring while the file is still
syncing; and the initial inside the ring when the id is known but nothing can
be drawn yet. Nothing ever shows an empty circle, and the accent is the same
hash as before, so a photo never changes anyone's colour. Every surface that
draws a person — the People row, the person hero, the import review — goes
through this one widget, so all three got the photograph at once. The ring is
`spacing.step1` at every size: the design's 3 px at 80 would have needed a
token spacing does not have.

The photograph decodes at the slot's size times its *stored* zoom, rounded up
to a point: the zoom magnifies whatever was decoded, so a decode capped to the
circle itself would draw a zoomed face as a blur of its own pixels — but a
bound fixed at the deepest zoom would make every row at the default zoom hold
sixteen times the pixels it shows. The key changes only when a crop is
re-saved. The crop surface is the one exception (`AvatarCropPicture.decodeZoom`):
its zoom moves live under a pinch, so it bounds at `maxAvatarCropScale` from
the start and never re-decodes mid-gesture.

**Choosing the avatar.** Tapping the hero avatar (only while the band is
open — a folded hero's faded avatar takes no taps) opens the avatar sheet:
the privacy line, *Choose from library*, and once there is a photo *Adjust
crop* and *Remove photo*. A row pops the sheet with the flow it stands for
and `showPersonAvatarSheet` runs that flow over the page once the sheet is
gone, so the picker and the crop surface never stack on the sheet and it
never reappears under them as they close. The flows live in
`PersonPhotoActions`, whose only dependencies are the two repositories and
the two surfaces it opens, handed in as functions — so pick → crop → write,
and backing out at either step, is a plain unit test. Three rules are
load-bearing:

- **Cancelling writes nothing, even after the picker ran.** The picker has to
  import the picture before the crop surface can show it, so an entry already
  exists when the user sees *Use photo*; cancelling there deletes that entry
  again — but only when the import *created* it. A gallery asset's entry id
  is deterministic (`JournalRepository.createImageEntryTracked`), so picking a
  photo imported before lands on the row that already exists, which is the
  journal's and stays. The same discard follows a write that is refused or
  throws. `PersonPhotoActions.chooseAvatar` and `chooseBanner` own this, over
  the `ImportedImage` the picker returns.
- **The crop surface commits nothing.** `showAvatarCropSheet` resolves to the
  framing or null; the caller writes. Its preview *is* a `PersonaAvatar`, so
  the preview and the list cannot disagree, and its gesture arithmetic is
  `CoverCropGeometry` — the renderer's model written out — whose "the circle
  is never empty" invariant is a property test. The picture's size, which a
  drag moves against, comes from the file's header (`FileImageSize` over
  `readImageFileSize`), never from decoding the photograph; and the wheel
  registers with the pointer-signal resolver, so a notch over the picture
  zooms it without also scrolling the sheet. The viewport's scale recognizer
  claims touch and trackpad gestures on pointer-down so the surrounding sheet
  cannot win a vertical drag before the photo starts panning. One-finger and
  trackpad translation use the existing clamped crop geometry.
- **Removing clears the reference and keeps the entry**, the task cover-art
  precedent (`setCoverArt(null)`): taking a picture off a person is not
  deleting it from the journal.

**The banner renders.** With `bannerImageId` set, the photograph is the
whole hero above the avatar's midline — the toolbar and the band — and there
is no wash at all: the avatar sits across the picture's lower edge, its lower
half over the page. `PersonHeroAppBar` resolves the
banner *above* its sliver through `JournalImageResolver` (a component in a
sliver slot returns the sliver), so the file's arrival rebuilds the hero; the
ThumbHash stand-in shows under the same scrim meanwhile, and an id with
nothing to show is the wash exactly as without a banner. Three things are
fixed on purpose:

- **The chrome goes photo-neutral** (`PhotoNeutralGlass`, hand-authored in
  `photo_chrome_tokens.dart`): the theme's ink is near-black in the light
  theme and would vanish on a picture, so every glass action, the back
  button and the kebab take black-at-45 % glass and a white glyph whenever a
  banner is drawn — in both themes.
- **The scrim's extent is pixels, not a fraction of the current strip.**
  `PhotoScrim` darkens the top 70 % of the strip *at rest*; folding, the
  strip shrinks with the band down to the toolbar — and the scrim, fixed,
  still covers the toolbar row, which is what keeps the swapped-in name and
  the actions legible over an arbitrary picture at every scroll position.
- **The decode is bounded to the strip at rest**, so scrolling never re-keys
  the picture through the image cache.

**Choosing the banner — and the face again — is the form's Photo card**
(`PersonPhotoCard`, edit only). Face: the avatar at the import review's size
with Change · Adjust crop · Remove. Banner: a strip the hero's own height,
dragged left or right by `CoverCropGeometry` over the strip's viewport — the
arithmetic the hero renders with — with the write made once, when the finger
lifts. While the clipboard holds an image the banner row also offers *Paste*
(`PersonPhotoActions.pasteBanner`): the same write as choosing one, with the
clipboard's picture imported in place of the picker's, and the same discard
when the write is refused. Its actions are the same `PersonPhotoActions` the sheet uses, built by
`productionPersonPhotoActions` for both, and they write **immediately**, not on
Save: a picture exists the moment the picker returns, so commit-on-Save would
mean tracking orphans to delete on Cancel, and every profile editor treats a
photo change as its own act. The form therefore carries a refreshable
`_person`, re-read after every card write, and builds Save from *that* — a
Save built from the entry the form opened with would write the old photo back
over the new one, and a test pins that it does not.

The field they replaced, `coverArtId`, was declared with the rest of the model
and never written by anything, so it was **removed rather than migrated** — no
payload on any device carries the key, and a field whose name says "cover art"
would have lied about a person's portrait.

Three properties are load-bearing and easy to break:

- **The image must be *linked* to the person.** `JournalRepository`'s image
  delete finds referencing entities with `getLinkedToEntities(imageId)`, so an
  avatar created without `linkedId` set to the relationship would survive its
  own image's deletion as a dangling id. The link is also what makes the image
  inherit a private person's `private` flag through `createDbEntity`.
- **Framing is clamped on both sides.** `AvatarCrop.fromJson` and
  `cropFractionFromJson` clamp what sync delivers; `RelationshipImageFraming`
  clamps what this device writes, applied by `RelationshipRepository`'s create
  and update paths. Neither side alone is enough: a peer can send anything, and
  a local gesture can compute anything.
- **The bytes arrive after the entity.** An id syncs in one message and its file
  in another, so every surface that draws one of these needs a defined
  appearance for "id known, file not here yet". `JournalImageResolver` owns
  that loop — resolve the entry, watch the filesystem, hand the host the file
  or the ThumbHash or nothing — for every picture-of-an-entry surface:
  `PersonaAvatar`, the hero banner, the task cover thumbnail and background,
  and — through its file half, `JournalImageFileResolver`, because the list
  hands it the entry — the journal card image.

Neither image ever enters agent context, for the same reason contact channels
do not — see [Privacy](#privacy).

# Recency without an N+1

The People list sorts by "most recently interacted with", falling back to
`meta.dateFrom` (when tracking started) for a person with no check-in yet, so a
freshly added person lands at the top rather than the bottom.

Computing that naively is one query per person. Instead
`JournalDb.latestCheckInTimes` runs **a single `GROUP BY subtype` aggregate**
over `type = 'CheckIn'` rows, returning `relationshipId → MAX(dateFrom)` for the
whole table at once. The list also needs *what* the last contact was, so
`latestCheckIns` resolves that aggregate to its rows in **one further query** —
the ids and the instants as `IN` lists, the exact `(subtype, dateFrom)` pair
kept on the raw row before deserialising — and `getRelationshipsByRecency`
joins the result in Dart as `RelationshipListItem.lastCheckIn`. Every half
routes through `_queryWithPrivateFilter`, so a hidden check-in does not leak
into recency ordering or into the status line.

An event the person was added to is contact too, once it has begun and took
place ([ADR 0200](../../docs/adr/0200-an-event-with-a-person-counts-as-contact.md)).
`getRelationshipsByRecency` reads every person's live `RelationshipLink`s in one
query (`typedLinksForTaskIds`), then the events among their targets in one
more (`getLiveEntitiesOfTypesByIds`, private filter applied), and keeps each
person's newest that happened (`relationshipLastMeeting`) as
`RelationshipListItem.lastMeeting`. `lastContactAt` is the later of the two,
and it orders the list, dates the status line and the cadence. A row whose
last contact is an event reads *In person*. The list re-reads on any event
write (`eventNotification`) and any link write (`linkNotification`), so
adding a person to an event, or cancelling one, moves their row at once.

# The People list and the desktop split

The list (design 2026-09-06 §2–3) is three bands in display order — **Due**
(enrolled, cadence lapsed), **On track** (enrolled, not lapsed), **Not
enrolled** (not important, or dormant/archived) — **each ordered by what
that band is about**: Due by the longest lapse, On track by the nearest
deadline, Not enrolled by recency (`_orderWithin`, detailed below), under a
summary card that counts the due against the enrolled, names
who lapses next and on which day, and counts the not-enrolled. *Enrolled*
means `important` **and** active: the consent switch alone does not enrol a
dormant person (ADR 0039).

All of that is pure logic in
[`ui/model/people_list_model.dart`](../../lib/features/relationships/ui/model/people_list_model.dart)
— bands, the truthful pill (`{n} days over` when lapsed, `Due {weekday}`
within seven days, `On track`, `Not enrolled`, `Dormant`, `Archived`), the
summary — covered by Glados properties (partition, per-band order,
order-invariance, band⇔pill agreement, summary⇔bands agreement). The widgets
(`PeopleListRow`, `PeopleSummaryCard`) only render what the model says; the
row's status line composes the interaction label, the timestamp and the
cadence label, and never "Tracking since …".

**The row has the task row's two tiers** (DESIGN.md *People Row*): the
name in Subtitle 1 on a line of its own, wrapping to two lines rather than
truncating — the one string on the row a reader cannot reconstruct from
anything else on it — and one caption line under it. That line opens with
the person's state **only when it says something the band heading has
not**: `peopleCadencePillRestatesBand` suppresses the `onTrack` and
`notEnrolled` faces, because each occurs in exactly one band and repeats its
heading word for word, while `overdue`, `dueSoon`, `dormant` and `archived`
carry a time or a status no heading does. The status line follows. The state
used to be a tag on the name's line, where it took the name's width — on a
phone *Commander Pip Frostbeak* wrapped beside *5 days overdue* — so it is
now a glyph and a word, the way a task row carries its status and due date
(People V2, 2026-11-22). Overdue keeps `LottiIcons.warning`, now with its
word, in `alert.warning.ink`: the same ink the timeline's overdue task line
uses, so "needs attention" is drawn one way across the feature. The state
and the status line sit in a `Wrap`: when they do not share a line the
status line takes the next one whole, and at `TextScales.large` it may take
two. No marker sits beside the name: the band the row is in already says
whether reminders are on. A long press on a row opens *Speak about Pip*
already recording (`showPersonCaptureSheet`, see *Speak your mind*).

**The row is a `GroupedCardRowSurface`, and each band is one rows card.**
The surface gives the shared hover and focus fill, `selected` on the row
whose page fills the desktop detail pane, and one button node, whose label
is the name, the state and the status line in one sentence
(`MergeSemantics` over the surface, the long press and that label). In the
split the row also takes the `AppCommandScope` expand handler task and
project rows have: it opens the person and moves focus into the page. The
card is `DsRowsCard`'s surface — `background.level02`, `radii.l`, a
`DesignSystemDivider` between rows, no border — drawn one row at a time by
`PeopleRowsCardSegment`
([`people_list_view.dart`](../../lib/features/relationships/ui/widgets/people_list_view.dart)):
the first row takes the top corners, the last the bottom ones. That keeps
the list lazy. `PeopleListSliver` builds the summary card, the band headings
and the rows as keyed slots of one `SliverList.builder` with a
`findChildIndexCallback`, so an imported address book of hundreds builds only
the rows on screen, and a person who changes band keeps their row's element.

**Search keeps its full width.** `PeopleListHeader` is the title row (title,
count, contact-import door) over a `DesignSystemSearch` that spans the pane,
shown once there is at least one person. It is not `TabSectionHeader`, which
sets a filter button beside its field: nothing narrows a search field, and
People has no filters. A query matches the name or the nickname, ignoring
case (`personMatchesQuery`, which the person picker shares). While it holds
one, each band keeps only its matches and the summary card steps aside,
since its counts describe everyone; a query that matches nobody shows
*Nobody matches “walrus”* with *Clear search*.

**The list turns over at midnight.** Bands, the due state and
Today/Yesterday are functions of the date as well as the data, and nothing
writes at midnight to say someone due today is now overdue. The list (and
the person page) watch `taskDueDayProvider`, the timer to the next local
midnight the task list uses, and rebuild when the day turns.

**A first load that failed says so.** With no list yet and an error, the
page shows *Your people didn't load.* and *Try again*, which invalidates the
list provider; a failed background reload keeps the rows it has.

**Each band orders by what that band is about** (`_orderWithin`): *Due* by
the longest lapse, *On track* by the nearest deadline, *Not enrolled* by
recency, with ties broken on recency and then id so the order is total and
rows cannot swap between rebuilds. Ordering everything by recency made the
list argue with its own summary card — the card named who lapses next and
the band under it led with someone whose deadline was later. A Glados
property pins the card and the band to the same date.

The summary also carries `mostOverdue`, kept separate from `nextDue`: the
card says *Next due {name}*, and a card that says *next due* while pointing
at someone already overdue is lying in order to be useful. Two facts, two
doors — the count opens the longest lapse, the sentence opens the person it
names, and a half with nobody behind it draws no chevron and takes no tap.

**The enrolment axis is named in plain words, not in its own noun.**
`important` is the stored boolean and `isEnrolled` the runtime predicate,
but no user-facing string says either: the bands, the pills, the summary and
the control all speak of **reminders on** / **no reminders**. It went
through an "enrolled" register first, which was at least consistent — the
state, the marker and the verb finally agreed — but consistent jargon is
still jargon to a second-language reader, and every non-English catalog had
already reached for a plainer verb of its own. The rule that survives is the
one that mattered: *one phrase for the state, the marker and the control*.

**Tabular figures are confined to dates — and there is no mono.**
`RelationshipLineWithDate`
([`ui/shared/relationship_timestamps.dart`](../../lib/features/relationships/ui/shared/relationship_timestamps.dart))
splits a line so only the timestamp wears `relationshipTimestampStyle` **at
the size of the prose around it** — the style takes the host style as its
base and changes figures and colour only, because pinning the span to the
caption tier dropped the date a size mid-sentence. The design plan first set
every date in Inconsolata; a monospace face spliced into Inter sentences was
the single most foreign thing on the feature, where the journal and the task
timer keep the UI face and stabilise digits with `numericBadgeFontFeatures`.
The dates now do the same, the recorder's running clock included. Time-only
labels (`relationshipTimeLabel`: the *Started* value, the post-call offer)
are the same 24h `HH:mm` every other People timestamp ends in — they used
to follow the device's clock like the time wheel does, and on a twelve-hour
device the check-in page read `Sat 1 Aug · 12:44 PM` on the chip over
`Sat 1 Aug 12:44` on the note. The split locates the date by searching for
its own substring — each
line is one catalog message, and a locale may put the date first, last or in
the middle. A line with no date, or one whose date does not occur in it,
renders whole in the base style. Tabular figures line a timestamp up down a
column; the mono face on `Call`, `Weekly` and `last spoke`
only cost measure, which is what wrapped `Every two / weeks` onto a ragged
second line in the desktop column.

On desktop `RelationshipsPage` is the Tasks/Projects list-detail split:
`RelationshipsLocation` mirrors the URL's person id into
`NavService.desktopSelectedRelationshipId` and pushes no detail page, the list
pane takes the shared pane-width controller, and the right pane hosts the
person's page or the empty state. The route stays the single source of truth —
tapping a row still beams to `/people/<id>`, and the page's back control
beams to `/people` to clear the selection (on a phone it pops). While the
list pane is folded away, the page's hero carries the control that brings it
back, so nothing is overlaid on the page's own chrome. The chat stacks as
its own page on every layout. Phones keep the list alone.

Adding a person is the page's bottom action, as adding a task is, never a
header control: on desktop the list pane floats a worded "Add person"
`DesignSystemFloatingActionButton`, on phones the mobile navigation launcher
docks the same action (`peopleTabDockAction`) in the bottom-trailing corner,
opposite the menu button — see
[navigation](../architecture/navigation.md#the-launchers-row-and-the-page-action-docked-on-it).
It is the one add control on every state of the list, the empty one
included: the empty state adds no second one. It does say what the tab is
for in one sentence, and where an address book exists it offers contact import
in words — the header's door is a glyph (`DesignSystemIconAction`, so it has a
full touch target and a spoken label) whose only name is a tooltip a phone
never shows. Both doors go through `_openContactImport`. The header keeps the
title, the count, that door and the search field under them.

Both doors beam to `/people/new`, the person editor page. A save there beams
to `/people/<id>` of the person it created, the way the task list opens the
task it just created: the page they arrive on is where the first check-in is
logged. Leaving it beams back to `/people`, and a refused write keeps the
editor open with its toast. The person page's menu *Edit* beams to
`/people/<id>/edit`, which returns to the person either way.

The editor is a page on every screen size, as the goal editor is — the same
[`AgentEditorScaffold`](../../lib/features/agents/ui/agent_editor_scaffold.dart)
(app bar with the way back, the scaffold's canvas, a reading column capped at
the action-list measure, the app's sticky glass action bar with *Cancel* and
the primary as large design-system buttons). The page rebuilds under the form
handle, so the primary's label and whether it can save follow the form. It
was a modal sheet on a different surface colour while goals edited on a page,
which made the two editors look like two products.
[`RelationshipEditorPage`](../../lib/features/relationships/ui/pages/relationship_editor_page.dart)
reads the person through `relationshipDetailControllerProvider` (the person
page's own read, so arriving from it costs nothing) and shows its title and
back over a spinner only until that first value lands. A read that resolves
to no one (the person was deleted, here or on another device) says *This
person is no longer tracked*, and a failed read says so, as the person page
does — neither spins forever. On a desktop the
person stays selected in the split behind the editor; `/people/new` selects
no one, since nobody is called "new".

![The People list and the desktop split](diagrams/relationships-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Split"]}
  URL["/people/&lt;id&gt;"] --> Loc[RelationshipsLocation]
  Loc -->|phone| Push[push RelationshipDetailsPage]
  Loc -->|desktop| Sel[desktopSelectedRelationshipId = id]
  Sel --> Split[RelationshipsPage split: list pane · divider · detail pane]
  Split -->|row wears surface.selected| Row[PeopleListRow]
  Split --> Pane[detail pane: RelationshipDetailsPage or empty state]
  New["/people/new"] --> Loc
  Edit["/people/&lt;id&gt;/edit"] --> Loc
  Loc -->|every size| Editor[push RelationshipEditorPage]
  Editor -->|saved| URL
  Editor -->|left, editing| URL
  Editor -->|left, adding| List["/people"]
```

</details>

# The person page

`RelationshipDetailsPage` is the person's timeline with what to know before
the next conversation set beside it (design panel 2026-10-15). A person's
timeline **is** their `RelationshipLink` targets plus their check-ins
([ADR 0138](../../docs/adr/0138-a-persons-timeline-is-their-relationship-links.md)):
notes, voice notes, photos, tasks and meetings are ordinary journal entries
linked from the person, so nothing new is stored and every one of them still
lives in the Logbook, the task list and the calendar where it always did.

![The person page](diagrams/relationships-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["M"]}
  P[RelationshipEntry] -- RelationshipLink --> N[JournalEntry note]
  P -- RelationshipLink --> A[JournalAudio voice note]
  P -- RelationshipLink --> I[JournalImage photo]
  P -- RelationshipLink --> T[Task]
  P -- RelationshipLink --> E[JournalEvent meeting]
  C[CheckInEntry] -- subtype = person id --> P
  R[PersonTimelineRepository] --> DB[(JournalDb.getLiveEntitiesOfTypesByIds)]
  DB --> D[RelationshipDetail.timelineEntries]
  D --> M[buildPersonTimeline]
  M --> V[PersonTimelineSliver]
```

</details>

[`PersonTimelineRepository`](../../lib/features/relationships/repository/person_timeline_repository.dart)
owns the writes — `addToTimeline`, `removeFromTimeline`, `createNote` (a note
pinned *About* the person is a starred one, `meta.starred`), `createMeeting`
(a planned `JournalEvent` over the chosen slot), `setPinned`, `updateNote`,
`deleteNote` — and resolves the link targets in one query of the
types a timeline holds (`personTimelineEntryTypes`). Read the other way,
the same links say who an entry is with: `JournalDb.relationshipLinkSources`
and `getPeopleOn` answer the people whose timeline holds an entry, and
`setPeopleOn` writes the difference to a chosen set — that is an event's
*People* row ([events](events.md#who-it-was-with)) and a task's *People*
row ([task detail](tasks/detail-composition.md#one-section-two-hosts)), both
picked through `editPeopleOnEntry` in
[`person_picker_sheet.dart`](../../lib/features/relationships/ui/widgets/person_picker_sheet.dart):
`showPersonPicker`, the shared multi-select over the People list, then the
diff write and a toast when it did not land. Tasks rank below this feature,
so the task's read and editor are seams
([`task_people_ports.dart`](../../lib/features/tasks/state/task_people_ports.dart))
filled at the composition root by
[`task_people_wiring.dart`](../../lib/beamer/task_people_wiring.dart) —
empty and absent while `enable_relationships` is off. A task confirmed from a
relationship suggestion is linked by the dispatcher, so it opens with its
person already shown. The detail controller
loads them with the check-ins and the tasks, and watches their ids, so an edit
to any of them refreshes the page. The pure
[`buildPersonTimeline`](../../lib/features/relationships/model/person_timeline.dart)
turns that into sections — *Upcoming*, *Today*, *This week*, then one per
month — groups a day's photos into one row, applies the filter, and lifts the
pinned notes out into *About*. An open task with a due date sits at its due
date, a closed one at when it was closed, a meeting at its start. Meetings
always show on a person, whatever the Events flag says — and on the Daily OS
Day view too: `loadRecordedTimeInputs` reads the `RelationshipLink`s pointing
at a day's events, and `resolveTimeEntries` keeps an event linked from a live
person with the flag off.

Every create writes the entry first, in the person's category and privacy,
then links it. **Changing the person's category moves everything they hold**:
the form — or the header's category selector — saves it through
`EntryCategoryMove`, which takes their check-ins
and what each holds, their notes, voice notes, photos and meetings with them,
across a crash, while a task linked to them keeps its own category and
project (see the journal's
[detail and saving](journal/detail-and-saving.md)). On create, an entry whose link is refused or throws is deleted again, so
a retry never leaves a second copy, nor the first where the person's page
cannot reach it.

![The person page](diagrams/relationships-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant S as Meeting sheet
  participant R as PersonTimelineRepository
  participant P as PersistenceLogic
  S->>R: createMeeting(person, title, start, duration)
  R->>P: createDbEntity(planned JournalEvent, start..start+duration)
  R->>P: createLink(person -> event, RelationshipLink)
  alt link refused or throws
    R->>P: updateDbEntity(event, deletedAt)
    R-->>S: null (the sheet says it could not plan it)
  else linked
    R-->>S: the event (the sheet closes)
  end
```

</details>

## Layout

| Region | Widget | Notes |
|---|---|---|
| Hero | [`PersonHeroAppBar`](../../lib/features/relationships/ui/widgets/person_header.dart) | A pinned `SliverPersistentHeader`: the avatar hangs half its diameter below it, inside the sliver's own extent so all of it is tappable. Back, *Talk to agent* (labelled, the agent's violet) and the ⋮ menu — Edit, contact linking, the agent's internals, Delete. The avatar is gone by half the fold; the folded bar names the person by `shortName`. |
| Header block | `PersonHeaderBlock` (same file) | Category · name · one-liner — the category a selector ([`CategoryCrumb`](../../lib/features/categories/ui/widgets/category_crumb.dart), the one the goal page carries too: its icon, name and a down chevron on a touch-height target, *Set category* when there is none) that opens the shared `showCategoryPicker`, moves the person through `EntryCategoryMove` as the editor does, and confirms *Moved to …* with an Undo — then one row of actions: [`PersonContactRow`](../../lib/features/relationships/ui/widgets/person_contact_row.dart) — Call, Message, Email as dense labelled buttons, a call always confirming first — with `personHeaderPills` flowing after them: the cadence fact, [`PersonRemindersPill`](../../lib/features/relationships/ui/widgets/person_reminders_pill.dart) and the next due day. A lapsed cadence shows its overdue pill whether or not a meeting is booked — the list says it either way, and one rule serves both; here the pill is also the way out, a trailing chevron saying so: a tap opens the meeting sheet (`onPlanMeeting`). A person without reminders shows none, the offer card says it once. |
| Callouts | `PostInteractionPrompt`, the paused-reminder callout | Where the user lands coming back from a call. |
| Before you talk | [`PersonBriefCard`](../../lib/features/relationships/ui/widgets/person_brief_card.dart), `RelationshipBriefingCard`, [`PersonAboutSection`](../../lib/features/relationships/ui/widgets/person_timeline_view.dart) | One card with one thing that leads: the note to bring up, from the newest check-in that has notes (`PersonBriefCard.sourceOf`), set as a `heading3` headline; what to avoid under it in the quiet ink, marked by its glyph rather than a second label; a link into that check-in; and on a phone the next meeting as a row that opens it. With a meeting booked the label over the headline names its day — *Bring up before Sun 18 Oct* — on every width, rail included. Then the agent's briefing, then what the user pinned *About* the person. On a phone, when the user's notes lead, the briefing's calm faces (current, writing) fold to their header row (`RelationshipBriefingCard.folded`) and *About* to its heading — each opening in place — so the timeline starts on the first screen; a face that asks something is never folded. A wide pane shows the first three *About* notes, the rest behind `personDisclosure`. |
| Timeline | [`PersonTimelineSliver`](../../lib/features/relationships/ui/widgets/person_timeline_view.dart) | The heading, the filter pills once there is enough to filter (a filter that matches nothing says *Nothing under this filter yet.* with *Show all*, never a blank space), then a card per section — its heading on [`DesignSystemTimelineCardHeader`](../../lib/features/design_system/components/timeline/design_system_timeline_card.dart), the task page's section material drawn a slice per slot (`DesignSystemTimelineCardSlice`: the rounded top on the heading, the rounded bottom on the section's last row), because the lazy list builds one row at a time and no one widget can hold a section — and in it the section's rows on [`DesignSystemTimelineRow`](../../lib/features/design_system/components/timeline/design_system_timeline_row.dart): a tile on a continuous rail, the meta line (when · what · how long) shedding segments from the end on a narrow width, the words capped at the prose measure, and for a check-in a caption line of how it felt and its topics. A task row unlinks on a long press. Lazily built: the history grows without bound. |
| Bar | [`RelationshipActionBar`](../../lib/features/relationships/ui/widgets/relationship_action_bar.dart) — the bar a task's, an event's, a project's and a goal's page dock | The round mic ([`GlassRecordButton`](../../lib/features/speech/ui/widgets/recording/glass_record_button.dart)) records about the person in place: the take starts through `RecordingSession.start` (linked to the person, in their category, `transcriptionHandledByCaller`), and while it runs the mic becomes the Stop of [`ActionBarRecording`](../../lib/features/speech/ui/widgets/recording/action_bar_recording.dart)'s row. When the take is saved — wherever it was stopped — *Speak about Pip* opens on it (`showPersonCaptureSheet(recordedAudioId:)`), see *Speak your mind*; a page left before then still puts it on the timeline, marks it for the sort and starts its words (`placePersonCapture`). Then **+**, whose [menu](../../lib/features/relationships/ui/widgets/person_create_menu.dart) offers a check-in, a meeting, a note, a task and photos, each naming the person. A meeting is planned in [its own sheet](../../lib/features/relationships/ui/widgets/person_meeting_sheet.dart): a title prefilled *Meet {name}*, then when and how long as the composer's own fact tags (`FactTag`) — tomorrow at the next full hour for an hour until changed — each opening its picker (`pickMeetingStart`, which looks ahead from today and moves a time already past to the next full hour, and the check-in duration picker). While the meeting is being written the sheet holds — Cancel off, and a `PopScope` the modal's close respects — so it never closes on a write that then lands anyway. |

On a pane at least `kDesktopBreakpoint` wide the page splits half and half
through
[`DetailSplitView`](../../lib/features/design_system/components/layout/detail_split_view.dart),
as a goal's page does: the person on the left — hero, header and *Before you
talk*, in a column that is its own Scaffold so the bar docks under it, as a
goal's bar docks under the goal — and the timeline on the right, scrolling on
its own from the top of the page. *Before you talk* leaves the next meeting to
the timeline's *Upcoming* row right next to it. On a phone it is one column:
the person first, the timeline last.

Every section and the bar sit on `detailContentInsets`, measured with a
`LayoutBuilder` because on the split the detail pane is narrower than the
window. The timeline sliver is outdented by its rows' own inset, so a row's
tile sits on the page's text edge and its hover fill reaches into the gutter.

With no detail to show, the page says which state it is in, under its own
back control: *This person's page didn't load.* with *Try again* when the
read failed, *This person is no longer tracked.* when it resolved to no one,
and a spinner only while a first read is on its way. The error is checked
before loading, as the editor does: while Riverpod retries a failed read the
state is loading *and* errored, and the retry's backoff must not read as a
load still coming. The page also watches `taskDueDayProvider`, so the
timeline's sections, the cadence pill and Today/Yesterday turn over at
midnight.

The page reloads on every write that touches the person — a check-in alone
writes the check-in, moves each recording into it, lands the transcript and
its summary — and keeps what it shows through each: the detail is read with
`.value`, so the loading shell is the first load's only. Blocks and rows also
keep their *elements*: the timeline's builder list finds each slot again by
its key (`findChildIndexCallback`), and every block above it carries a
`person-block-*` key, since the brief card appears above the agent's card as
soon as a check-in brings notes for next time. Without both, every row below
a new check-in, and on a phone the agent's card, was torn down and rebuilt on
each of those writes, and the page flickered after every check-in.

Rows are also laid out at their final height the first time: the line a
spoken row leads with — the newest audio summary's one-liner — is read with
the detail (`RelationshipDetail.recordingSummaries`, from
`PersonTimelineRepository.getRecordingSummaries`, two bulk reads), and the
detail watches those summaries' ids. The row used to look its line up in a
per-recording `autoDispose` provider, so a row the lazy list dropped and built
again — on every reload, and every time it scrolled back into view — was laid
out three lines tall and shrank when the line arrived. With rows shrinking
above and below the viewport the scroll extent moved under the reader on
every flick: the history seemed endless and its rows seemed replaced. The
rule is [stay while reload](../conventions/stay-while-reload.md).

Two quieter breaks of the same rule, fixed after the first round: the
header's [`PersonContactRow`](../../lib/features/relationships/ui/widgets/person_contact_row.dart)
compares the reload's copy of the person's channels by value (`listEquals`),
not identity — each reload reads the person again and hands the row a new
list of the same channels, and compared by identity every write emptied the
Call, Message and Email buttons and asked the platform again. And a row's
words opened with *Show more* (the shared `FoldedWords`) keep the row alive in the
lazy list while open (`AutomaticKeepAliveClientMixin`), so a jump down the
history and back does not build it again folded and shorter.

The page's scroll view keeps 2,000 px built either side of the screen
(`ScrollCacheExtent.pixels(2000)`, the chat's figure). At the default 250 a
row was dropped as soon as it left the screen and built again on the way
back up, its photos resolved and decoded again in front of the reader; now
the rows a couple of screens behind are the same elements when they return.

The blocks above the timeline — the header, the paused-reminder callout, the
post-call offer, the unsorted-capture offer and, on a phone, the briefing — are
one always-built box (`SliverToBoxAdapter` over a `Column`), never a lazy
list. A list dropped them once they were a cache extent behind the reader and
built them again, bottom-up, on the way back. Most of them read something on
being built, so they came back at one height and settled at another; the list
then corrected the scroll offset around its first child, which put the block
outside the cache again — dropped, rebuilt, corrected, on every frame of a
slow scroll up. The history snapped back to one place about a cache extent
below the header, and only a fling got past it. Do not put a block whose
height can change after it is built into a lazy sliver above the timeline.

An opened row is also why the timeline estimates its own length. A lazy list
guesses the rows it has not built as the average height of the rows laid out
right now times the rows left, and a recording's opened words are twenty to
thirty rows tall: with one on stage — the newest, at the top, as the reader
scrolled back up to it — the list claimed up to twenty-five times its real
length, so the scrollbar thumb shrank and leapt and a thumb drag or a jump to
the end overshot. Each slot now reports the height it is laid out at, the
list keeps the least height each was seen at — an opened row still counts as
the folded row it was — and its delegate (`TimelineChildDelegate`, in
[`person_timeline_extent.dart`](../../lib/features/relationships/ui/widgets/person_timeline_extent.dart))
extrapolates the rows left from the mean of those, kept across rebuilds. That
is a guess, not a bound: it is exact once the end is laid out and within a
few rows' height before, and a row that grows for good, its words arriving,
counts at its earlier height. The heights belong to the width and text scale
they were measured at, and are forgotten when either changes: every row is a
different height then. A row that is open at that moment is measured open —
its folded height at the new width is not known until it is folded — so it
weighs on the guess, as one row among those measured, until then.

The page sets four type sizes: the title for the name (23), `heading3` for
the one headline the brief card leads with (20), 16 for section and card
titles (`subtitle1`, semibold) and everything the user reads (`bodyMedium`),
and the caption for dates and meta (12) — with labels (the category,
the timeline's sections, the next-time fields) in `captionLabelStyle`, the
caption's size told apart by weight. Dates in running text use
`dateFigureFontFeatures`: open digits, proportional spacing.

# Status lifecycle

`RelationshipStatus` mirrors `ProjectStatus` in shape: a sealed union whose
variants each carry their own `id`, `createdAt` and `utcOffset`, with the
replaced instance appended to `statusHistory`. The form mints a new instance
**only when the kind actually changed**, so re-saving a person without touching
the status picker does not grow the history.

![Status lifecycle](diagrams/relationships-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Active"]}
  [*] --> Active: relationship created
  Active --> Dormant: kept, not currently nurtured
  Dormant --> Active
  Active --> Archived
  Archived --> Active
  Dormant --> Archived
  Archived --> Dormant
  Active --> [*]: soft-deleted
  Dormant --> [*]: soft-deleted
  Archived --> [*]: soft-deleted

  note right of Dormant
    Excluded from cadence
    reminders and nudges
    (ADR 0039)
  end note
```

</details>

The picker offers all three kinds in every direction, so every transition above
is reachable; there is no ordering constraint in the model. `important` is a
**separate** switch — the single consent gate for proactive behaviour — and
`checkInCadenceDays` is only meaningful alongside it.

# Deleting a person

Deletion is a soft delete, like everywhere else in the journal, and it
**cascades to the person's check-ins** so no orphaned record of a third party
survives (ADR 0037 §5).

![Deleting a person](diagrams/relationships-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant UI as RelationshipDetailsPage
  participant R as RelationshipRepository
  participant DB as JournalDb
  participant P as PersistenceLogic

  UI->>R: deleteRelationship(id)
  R->>DB: journalEntityById(id)
  alt not a relationship
    R-->>UI: false
  else
    R->>DB: getCheckInsForRelationship(id)
    R->>P: tombstone the relationship
    alt write rejected
      R-->>UI: false
      Note over UI: stays on the page, shows an error
    else
      loop each check-in
        R->>P: tombstone the check-in
        Note over R: a rejected tombstone is logged,<br/>not surfaced — the person is<br/>already unreachable
      end
      R-->>UI: true
      Note over UI: beams back to /people
    end
  end
```

</details>

**The relationship is tombstoned first, deliberately.** An interruption
mid-cascade then reads as "gone" rather than "live with a partially deleted
timeline" — and because check-ins are resolved through `subtype` rather than
link traversal, once the relationship is gone no list or detail query reaches
them.

Every tombstone checks its result. `PersistenceLogic.updateDbEntity` answers
`false` when the vector-clock comparison loses to a concurrent sync and `null`
when it swallowed an exception, and neither may be reported to the caller as a
deletion — the page would navigate away from a person who is still there.

The cascade reaches the person's **timeline notes, voice notes and photos**
too (`allPersonTimelineEntries`): they are about this one person and would
otherwise survive as fragments of someone the user removed. **Tasks and
meetings survive** — they belong to the user's own work and calendar — and
their `RelationshipLink` rows to the person are left as they are, like every
other link (below): each reader already skips a link whose person is gone.

## What the cascade does not reach

- **The `RelationshipLink` rows.** The app's generic delete model leaves link
  rows to consumers, which already filter on the endpoint's `deletedAt`. A
  future link-only consumer would have to handle these tombstones itself.
- ~~Anything from later phases.~~ Since plan v2 phase 4 the cascade HAS an
  agent leg: the delete handler fires
  `RelationshipAgentService.handleRelationshipDeleted`, which destroys the
  agent identity through the shared `destroyAgent` lifecycle, cancels its
  pending and running wakes, and drops its subscriptions. The agent's own
  rows (registers, later reports and nudges) remain under the destroyed
  identity for audit, like every destroyed agent. The leg is fire-and-forget
  and contained — a failed teardown never fails the delete the user watched
  succeed.

  That "runtime maintenance repairs the rest" is a real mechanism, not a
  hope: `RelationshipRuntimeMaintenance.beforeWakeScan` resolves each active
  relationship agent's watched person before healing anything, and tears the
  identity down when this device holds the person's **tombstone**, purged or
  not (`isRelationshipDeleted`). It has to, because the delete surfaces are
  not the only path — the generic journal delete (a deep link to the entry,
  the journal detail page) reaches `RelationshipRepository.deleteRelationship`
  without the agent leg at all. A missing agent→relationship link is the
  creation race, not a deletion, and never reaps; nor does a person with no
  row at all. The agent and its link sync apart from the journal and can
  arrive first, and reaping on "not found" once destroyed a tracked person's
  agent on every device (ADR 0111).
- ~~Pending OS reminders.~~ Since plan v2 phase 8 the delete surface also
  retracts them (ADR 0037 §5). This one cannot be left to the next Phase A
  tick the way the eligibility cases are, because destroying the agent is
  precisely what stops those ticks — an alarm armed weeks ago would otherwise
  still fire, naming someone the user deleted.

# In-app refresh: no private notification channel

Neither provider needs a feature-specific notification token. `affectedIds`
already carries **the entity's own id** plus a per-kind constant, and
`updateDbEntity` emits that set unconditionally:

| Write | Tokens emitted | Woken by |
|-------|----------------|----------|
| relationship create/edit/delete | `{relationshipId, RELATIONSHIP}` | list via `RELATIONSHIP`, detail via the id |
| check-in create/edit/delete | `{checkInId, relationshipId, CHECK_IN}` | list via `CHECK_IN`, detail via the relationship id |
| link/unlink task | `{relationshipId, taskId, LINK}` | detail via the relationship id |
| entry linked from a check-in | `{checkInId, entryId, LINK_CHANGED}` | detail via the check-in id |

That holds for synced writes too, which is the reason it is worth stating: a
manual notification emitted next to the repository call would be redundant on
the local device and absent on the remote one. `RelationshipDetailController`
additionally remembers the ids of the tasks its last build saw, so a title or
status edit **on the task side** refreshes the section without a relationship
write; the ids of its check-ins' entries, so a transcript landing on one
refreshes the row; and the ids of its check-ins, because the generic link
write — an entry added through the logbook's Add sheet, which knows nothing of
check-ins — notifies the check-in and the entry but never the person.

`unlinkTask` removes every live `RelationshipLink` between the person and the
task, in either direction, as a synced tombstone through
`JournalRepository.updateLink`. That notifies both endpoints per removed link,
and a no-op unlink writes and notifies nothing
([entry links](../domain/entry-links.md#a-removal-is-a-synced-tombstone)).

# The deterministic agent tier (plan v2 phase 4)

Marking a person `important` is the consent switch AND the creation trigger:
every door that turns reminders on — the form's save path, the person page's
card and contact import — goes through `ensureRelationshipAgentInBackground`,
which lazily mints one durable `relationship_agent` per person
with a **deterministic id** (`relationship_agent:<relationshipId>`), so two
devices marking the same person converge on one agent instead of duplicates.
Identity, `agentRelationship` link and the first cadence wake land in one
transaction; the agent leaves creation subscribed and with one immediate €0
evaluation queued. Re-entry on an existing agent is a fast path with one
write-through: a renamed person's title refreshes the identity's
`displayName` (the chat page titles itself from the stored identity), while
everything else is returned untouched. The rename leaves the identity's
lifecycle stamp alone, so it cannot overturn a concurrent destroy. An agent
this device deleted (`deleted_agents`) is created again here only for a mark
newer than the delete, read from the stored person, or for *Brief me*, which
records the user's resume (`askedByUser`) — see
[the agent follows the user's latest word](#the-agent-follows-the-users-latest-word).

# The agent follows the user's latest word

The person and the agent sync on different paths that nothing orders
against each other, and several writers set the agent's lifecycle. ADR 0111
settles what the lifecycle should be as a rule over recorded intent, and
`specs/tla/RelationshipAgentLifecycle.tla` checks it on two devices:

- **The ask.** `RelationshipData.importantSince`, stamped by the repository
  on the off→on switch of `important` and never by a caller, past every
  decision the device holds about the agent (`markStampAfter`); and the
  identity's `userResumedAt`, from the agent controls' resume.
- **The stop.** The identity's `userStoppedAt` and `userStopLifecycle`, from
  the agent controls' destroy, pause or delete (`byUser: true`). A teardown
  the app decides — a deleted person, a retired project agent — is not the
  user's stop.
- **The rule.** A stop newer than every ask keeps the agent stopped;
  otherwise an important person's agent is active; an unimportant person's
  agent is left as it is (`reconcileRelationshipAgent`).

The maintenance pass applies the rule to every live person on every scan
(`RelationshipAgentService.reconcileAgent`). It creates a missing agent — a
lost background ensure, a peer's creation not yet arrived, a delete older
than the last mark — and writes the target over whatever the merge, the
reaper or the cascade left. While the person has an open sync conflict it
only ever stops the agent. A hard delete by the user first syncs the user's
stop, so no other device brings the agent back.

Every stamp only grows along a causal chain — a decision built on a stamp
from a peer whose clock ran ahead lands a microsecond past it
(`decisionStampAfter`) — and identities merge field by field
(`joinIdentityDecisions`): the lifecycle by `lifecycleUpdatedAt`, the stop
and resume by their stamps. Every device therefore reaches the same stamps,
computes the same target, and converges. A mark and a stop are still
compared by wall clock: a mark made after the stop arrived lands past it,
but two made on different devices within their clock skew, before either
received the other, can be ordered the wrong way round.

![The agent follows the user's latest word](diagrams/relationships-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["active"]}
  [*] --> active: mark (ensure) or maintenance create
  active --> dormant: user pause, or reconcile to a pause
  dormant --> active: user resume, or a mark newer than the pause
  active --> destroyed: user destroy, cascade, reaper (tombstone), reconcile to a destroy
  dormant --> destroyed: user destroy, cascade, reconcile to a destroy
  destroyed --> active: reconcile, when the destroy was the app's or older than the last ask
  destroyed --> dormant: reconcile, when a user pause is newer than every ask
  destroyed --> deleted: user delete (syncs the stop first)
  deleted --> active: a mark newer than the delete (ensure or maintenance create), or Brief me
```

</details>

An agent destroyed by a build from before ADR 0111 carries no stop, so a
person still marked important gets it back on the first scan.

![The agent follows the user's latest word](diagrams/relationships-9.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["A"]}
  T["daily cadence wake (07:00 local) / check-in saved / manual wake"] --> A[RelationshipAgentPhaseA]
  A --> L{agent link?}
  L -->|none| OK1[no-op]
  L --> G{"person still there?<br/>(unfiltered read)"}
  G -->|"tombstone / not arrived"| STOP["nothing to the agent store — not even the tick;<br/>open OS reminders retracted.<br/>maintenance reaps only over a tombstone"]
  G --> R[re-arm daily cadence wake<br/>skip if unchanged]
  R --> E{"important AND the person active?"}
  E -->|no| OK2["retire active banners, clear OS reminders —<br/>the tick keeps checking"]
  E --> D["derive: newest contact — check-in or event that happened<br/>(unfiltered) ?? tracking start, + cadenceDays<br/>(default 30) → ok | due"]
  D --> SW["sweep nudges: expire past staleAt,<br/>retire actives when cadence is ok<br/>(deterministic, skip-if-no-op)"]
  SW --> REG["recompute relationshipHealth register<br/>ONE row per agent, skip-if-identical"]
  REG --> N{"newly due?"}
  N -->|yes| ESC["arm relationship-escalation:&lt;dueDayKey&gt;<br/>lease-elected, idempotent per episode,<br/>baseline token = pre-transition status"]
  N -->|no| ST{"evidence changed after<br/>current briefing?"}
  ST -->|no| OK3[€0 no-write no-op]
  ST -->|yes| REF["arm relationship-escalation:refresh-&lt;evidenceKey&gt;<br/>deadline = evidence + 2 min settle,<br/>or a pending transcript's timeout"]
```

</details>

Four decisions keep multi-device runs convergent (ADR 0059 Decision 2):

- **Every runtime read ignores the private-display filter** — the check-ins
  (`getAllCheckInsForRelationship`) and the person herself
  (`getRelationshipByIdUnfiltered`): hiding an entry is a display
  preference, and devices with different settings must derive the same
  register. The gated `getRelationshipById` is the UI's read, and using it
  in the runtime silently un-tracks a private person on whichever device
  hides private entries. The dispatcher's apply-time reads are runtime reads
  too: a confirmation is applied over what the agent proposed from, and a
  dispatch failure on "is the check-in still there" is permanent, so the
  display gate once retracted a hidden check-in's proposal on every device.
- **Every stored time is read in one of two ways, the same on every
  device** (ADR 0114, `relationship_calendar.dart`). A journal time is the
  writer's wall-clock components without an offset, beside the entry's
  `utcOffset`; `.toUtc()` parses the components in the reader's zone and is
  never used on one. Its *calendar day* is the day the components name
  (`relationshipCalendarDay`), and its *instant* is the components rebuilt
  through the stored offset (`storedInstant` in `lib/utils/stored_instant.dart`). The due day is
  the newest contact's calendar day plus `cadenceDays` — a check-in, or an
  event with the person that happened (ADR 0200) — counted on day
  keys (`relationshipDueDay`) rather than by adding hours, so DST moves
  nothing; the register's `referenceAt` and `lastCheckInAt` are stored
  instants, and the facts the model reads take the check-in's day from its
  day key (`lastCheckInDay`), never from the instant; the lapse is detected
  at UTC midnight of the due day, one instant for every device. This is not cosmetic: derived through the
  reader's zone, a check-in near midnight gave two devices two due days,
  the register's `dueAt` differed per device so the two rewrote it at each
  other on every sync, and the episode key below minted one escalation per
  zone and paid for the same lapse twice.
  `specs/tla/RelationshipCadence.tla` has the counterexamples
  (`DueDayAgreed`, `EscalationKeyIsTheDueDay`, `RegisterStable`), and
  `relationship_cadence_model_conformance.dart` replays it against the real
  tick on two devices in Berlin and Tokyo. The same rule covers the other
  stamps devices compare: `updateMetadata` writes the device's own offset
  beside the new `updatedAt`, so a touch from another zone names the
  instant the toucher meant; the briefing's `createdAt`, the head's
  in-period stamp and the cadence tick's deadline are written in UTC. The
  people list's due date and overdue count use the same day arithmetic
  (`cadenceDueDate`, `cadenceOverdueDays`).
- **The register is recomputed wholesale, never accumulated**, carries the
  vector clock of the row it read, and is skipped entirely when identical —
  so the uneventful daily tick is a true no-write no-op.
- **Escalations are per-episode** (`relationship-escalation:<dueDayKey>`,
  lease-elected via the shared `requiresLease` predicate): devices arming
  the same lapse write identical records, a consumed episode is never
  re-armed, and a check-in landing mid-episode moves the due day into a NEW
  episode. The baseline trigger token preserves "newly due" vs. "still
  due" — unreconstructable from storage once Phase A's own register write
  lands in the same transaction.

The agent's subscription is a single token: check-ins carry a denormalized
`relationshipId` that `affectedIds` emits (the table above), so one
`matchEntityIds = {relationshipId}` covers the person and every check-in,
draining immediately because the tier is free.

Escalation arms on **two facts, not one**, and each fact has its own
episode family. The cadence newly lapsing arms
`relationship-escalation:<dueDayKey>` at the due day (already past). The
evidence changing after the current briefing (`reportStale`, via
`relationshipEvidenceNewerThan`) arms
`relationship-escalation:refresh-<evidenceMs>`. The families are
deliberately separate: an early-fired refresh consuming the lapse episode's
record would let per-episode idempotence suppress the real lapse escalation.
When a tick sees both facts, only the lapse episode arms — its run
regenerates the briefing anyway.

**"Evidence changed" is a check-in's `updatedAt`, not its date** (ADR 0062).
`deriveCadenceFacts` reports `lastEvidenceAt`, the newest `updatedAt` among
the person's check-ins, and a check-in is saved again whenever what it holds
changes: `RelationshipRepository.attachEntriesToCheckIn` touches it, the
check-in's detail view does once a comment written there has words or a
recording is made there, and so does
`CheckInTranscriptionService` once a recording's transcript lands — read
back from the entry, since a run can end without an error and without words —
independently of the composer, which may be long closed, and
`CheckInPhotoAnalysisTrigger` once a photo's analysis lands, both through
`touchCheckInsHolding`. Keyed by the check-in's date, as it used to be, a
check-in logged after the briefing but dated before it (yesterday's call,
logged this morning) never made the briefing stale, and a second check-in
on the same UTC day shared the first one's consumed episode. Now each
distinct change is its own episode, keyed by `relationshipEvidenceKey`: the
stored date and time to the millisecond, taken from the components rather
than the instant — journal times are stored as wall-clock values without an
offset, so a peer in another zone reads the same components as a different
instant, and only the components give every device the identical record
(`lastEvidenceKey`). The deadlines, by contrast, are instants:
`storedInstant` rebuilds each one from the stored components and
the entry's own `utcOffset`, so every device schedules the same moment. A
refresh armed for a change that has since been overtaken stands down before
inference (`relationshipRefreshSuperseded`), even while the cadence is due;
the newer change's own refresh briefs on everything. The deadline is the change plus `relationshipEvidenceSettle` (2 min,
matching `WakeOrchestrator.throttleWindow`, which coalesces bursty edits
for the subscription-triggered wakes a refresh is not),
so a burst — a dictation, then a photo, then a comment — is briefed once;
and while a changed check-in holds a recording whose transcript has not
arrived, the deadline moves to that recording's `checkInTranscriptTimeout`,
so the agent never briefs on a check-in that says nothing yet. A transcript
that does arrive touches the check-in, minting an earlier refresh; the
deferred one then finds the briefing fresh and ends at €0.

# The LLM tier (plan v2 phase 5)

The wake router (`relationship_agent_providers.dart`) splits three ways: a
`relationship-chat-message:<id>` token runs
`RelationshipAgentWorkflow.executeUserMessage`, a fired escalation or
`relationship-report-refresh` token runs the full workflow, and everything
else stays in Phase A. The workflow is the goal Phase B shape with the goal
machinery it does not need (spec versions, revisions, proposal review)
removed:

- **€0 gates before inference.** A non-interactive run re-derives the armed
  fact and returns success without touching a provider when it no longer
  holds — the wake fired, the world moved on, nothing to say. A missing
  provider re-arms the escalation instead of consuming the episode.
- **`RelationshipFactsRenderer` is the whole ground truth.** Bounded (last
  10 check-ins; per check-in its saved narrative and up to
  `relationshipCheckInEntryLookback` (8) of its entries, oldest first —
  comments, recordings with their transcript or "transcript not available
  yet", photos with their description and caption or "no description yet" —
  each a 400-char excerpt; the entries are read unfiltered by
  `RelationshipRepository.getAllEntriesForCheckIns`, and a photo's
  description is its newest image analysis — an `AiResponseEntry` linked
  photo → response, its `tldr` where the model wrote one, else its body —
  read for the window's photos in one batch by
  `RelationshipRepository.getImageDescriptions`) and — the ADR 0041 §5 boundary
  — its `render` signature has **no channel parameter**, so contact
  channels are structurally absent from model context, not filtered out. The
  user-set sentiments in that window also emit the allowed health verdicts in
  plain language (`relationshipHealthBandConstraint`): the newest rating sets
  the bound — good/delightful allow thriving or steady, neutral allows steady
  or needs attention, strained/difficult allow needs attention or strained —
  and a positive newest rating additionally allows needs attention when the
  cadence is due or an older rating in the window was strained or difficult.
  Narrative may explain the verdict but cannot improve that deterministic
  bound. The workflow passes the same allowed set into
  `RelationshipAgentStrategy`, which rejects an out-of-range report call before
  it can persist. The exact enum stays confined to the `healthBand` tool field
  so it cannot leak into user-facing prose.

  **The goal and the timeline ride along.** Under the person, a
  `RELATIONSHIP GOAL` block states what the user set — stay in touch every
  *n* days with reminders (paused while the person is not active), or no
  contact goal when reminders are off — and the status (active, dormant,
  archived); a person has no free-text goal
  field. After the linked tasks come the timeline sections (ADR 0138):
  notes, voice notes and photos, then `PAST MEETINGS` — the newest
  `relationshipPastMeetingLookback` (10) `JournalEvent`s that have begun
  and took place (`eventTookPlace`: not cancelled, missed or postponed),
  each with its own words and — only when the event has an agent with a
  `current` report — its **recap**: that newest report's TLDR, or its body
  when the TLDR is blank, read for exactly those meetings in two batched
  calls (`getLinksToMultiple` over `agent_event` links, then
  `getLatestReportsByAgentIds`); a failed read is logged and the wake goes
  on without recaps — then the upcoming meetings. A past meeting
  is contact: the cadence counts from the newest one as from a check-in
  (ADR 0200), and `CADENCE` names it as `lastMeeting` with
  `daysSinceLastMeeting` beside `lastCheckIn`. The system prompt tells the
  model a meeting is time spent together, so a person seen last week no
  longer reads as one with nothing on record.

  **A photo added to a check-in is described the way a photo dropped on a
  task is.** `CheckInPhotoAnalysisTrigger` runs the shared profile automation
  with the **person** as the subject — their agent's profile, falling back to
  their category — so it describes a photo only where an image-analysis skill
  is assigned, and not at all otherwise. It then reads the description back
  and, only if one was written, touches the check-in: a description landing
  later is new evidence, exactly as a late transcript is (ADR 0062
  Decision 3), while a run that wrote nothing must not buy another briefing
  over unchanged evidence. Nothing awaits the trigger, so a failed read or
  write is logged rather than left as an unhandled asynchronous error.
- **What FACTS do not list can be recalled**
  ([ADR 0175](../../docs/adr/0175-relationship-agents-recall-what-facts-do-not-list.md)).
  After the ten listed check-ins FACTS say how many older ones there are and
  the date of the first. When the person has more check-ins, notes, pinned
  notes, voice notes or photos than their section lists
  (`relationshipHasHistoryBeyondFacts`), the wake is also offered
  `search_relationship_memory`
  ([`relationship_memory.dart`](../../lib/features/relationships/workflow/relationship_memory.dart)):
  the shared keyword, period and id recall over every check-in with the words
  of its entries, every timeline note, voice note and photo that has words,
  and the agent's own observations — meetings and contact channels are not in
  it. A photo's words are its image analysis and its caption. The entries of
  all check-ins and the photos' image analyses are read on the first recall
  of a wake, not on every wake. A batch that recalled gets one continuation turn, the
  one exception to the single-response contract; and a recalled check-in may
  be the `sourceCheckInId` of a task proposal, as any of the person's
  check-ins may.
- **Older notes are digested by month, and pruned only once digested**
  ([ADR 0176](../../docs/adr/0176-relationship-agents-digest-their-notes-before-they-are-pruned.md)).
  `relationshipObservationMemory`
  ([`relationship_observation_memory.dart`](../../lib/features/relationships/workflow/relationship_observation_memory.dart))
  reads up to 1,000 notes once the wake's model is resolved: the newest
  twenty go to FACTS verbatim, and the months behind them are condensed by
  the shared `ObservationDigestService` — at most two written per wake, with
  the wake's model, stored as `relationship_observation_digest` actions.
  Each digest is checked against that month's check-ins, read with the words
  of their entries and a photo's image analysis; a correction the user made stands over the check-in it
  corrects and is kept as a correction, because the mishearing will be
  recorded again. FACTS show the digests under `YOUR OLDER NOTES, CONDENSED
  BY MONTH`, then how many months have no room; the recall reads every
  stored digest and is offered when months are not shown. A wake whose notes
  all fit FACTS, with no stored digest, reads no entries and calls no model.
  A read that fails is logged and costs the wake its older notes only. The
  recall is offered whenever there are notes past the listed twenty, digested
  yet or not.
  The retention sweep deletes an aged note of a relationship agent only when
  a stored digest lists it (`observationDigestToolNamesByKind`).
- **Outputs accumulate, then persist once.** The contract requires visible
  chat through `reply_to_user`. On an interactive wake, the workflow accepts
  plain assistant content as a defensive visible-reply fallback and forces one
  more inference when neither carrier contains an answer. On a scheduled wake,
  plain assistant content remains an internal thought. Only the exact
  `PENDING USER MESSAGE:` header, followed by its explicit reply requirement,
  marks an interactive request; the rendered facts block is data and is never
  itself a user request. Multi-turn eval follow-ups carry that same header and
  each exchange must independently produce its own visible reply.
  A pending message requires exactly one reply, and the same assistant
  response must also carry every briefing, banner, snooze, and deferred task
  proposal the rendered facts explicitly trigger. The conversation loop does
  not continue after tool results (`getContinuationPrompt` returns null), so a
  rejected call is not retried in-conversation; the workflow's only extra
  inferences are its pinned retries for a required briefing, a required
  banner, and a missing interactive reply. When nothing is triggered, no tool
  runs; any plain completion is persisted only as an internal thought, never
  as a user reply. The contract never creates work merely because a tool is
  available.
  A briefing is triggered when it is missing, a check-in is newer, cadence is
  due, or the user explicitly requests a refresh.
  `reply_to_user`, `update_relationship_report`, `create_relationship_ad`,
  `snooze_relationship_ad`, `record_relationship_observations` and
  `create_and_link_task` accumulate in the strategy; `persistOutputs` writes
  one transaction. Deletion is always fenced;
  `important` and active status are fenced for automatic wakes, while chat and
  explicit briefing requests may still persist their reply, briefing and
  banner after unmarking because the user directly requested them.
  **A banner needs a due cadence, on every wake, chat included.** The
  contract's "only when DUE" used to be prompt text alone, and the refresh
  wake a check-in arms — a fresh conversation, briefing on a person the user
  contacted minutes ago — could come back with a "check in" banner and, through
  `AgentAlertCopy`, re-word the OS reminder too. So the strategy is built with
  `bannerAllowed` (the cadence is due) and rejects `create_relationship_ad`
  in-conversation otherwise, and `persistOutputs` re-derives the cadence
  inside its transaction before writing one, because a check-in can land while
  the model is thinking. The dock's source
  (`activeRelationshipNudgesProvider`) applies the same rule on render through
  `relationshipCadenceOkUntil`: while the person's register names a due day
  still ahead, no banner of theirs speaks, so one raised by a peer on an older
  version, or still active in the minutes before Phase A retires it, never
  reaches the dock; the provider re-reads on its own when that day comes.
  Deferred
  task proposals are written only while the person is still important and
  active, on every wake. Briefings cite relevant linked tasks with their
  stored status. The health band follows the user's sentiment labels;
  positive narrative cannot improve that verdict. Private narrative details
  may inform a briefing, while banner copy excludes contact details, addresses,
  diagnoses, health details, and third-party names. The briefing lands as an
  `AgentReportEntity` whose
  provenance carries the health band and its rationale
  (`RelationshipReportProvenanceKeys`, parsed fail-closed by
  `relationship_health_metrics.dart`). It carries **no confidence**: the
  project agent reports one and its card renders it as a percentage, but a
  briefing does not ask for one, because a model's stated confidence about a
  person is a number it generates about its own guess, and a percentage under
  a verdict about someone you know reads as a measurement. Briefings written
  before it was retired still carry the key; it is simply not read.
- **The agent keeps private observations, and reads them back.** FACTS hold
  what the user logged; they cannot hold what the agent learned about the
  record itself — that a name was misheard, that the user found a briefing
  wrong, how the user feels about the relationship. Without a place for that,
  a correction check-in was narrated once and forgotten, and the
  *Observations* tab under *Agent details* stayed empty because the agent
  had no tool that writes there. `record_relationship_observations` takes
  notes with the shared priority and category (a complaint about the agent
  is category `grievance`); `persistOutputs` writes them as observation
  messages with ids derived from the agent, run and position, so a retried
  transaction rewrites rather than duplicates. The next wake reads the
  newest `relationshipObservationLookback` (20) back through
  `recallAgentObservations` and renders them under `YOUR OBSERVATIONS`,
  after the previous briefing, with an exact status: a correction the user
  made overrides the check-in or fact it corrects — FACTS are otherwise
  authoritative, so a note saying a name was misheard would lose to the
  misheard check-in — and every other note is context, never evidence. They sit behind the same deletion and consent fences as every
  other output. The parsing, recall and persistence live in
  [`agent_observations.dart`](../../lib/features/agents/workflow/agent_observations.dart),
  the contract every agent kind shares (see
  [agents overview](agents/overview.md)).
- **The standing head advances by DUE DAY, not by wall clock.** Report rows
  accumulate as history; the `agentReportHead` row is what the UI reads. It
  is stamped with the due day's last instant once that day is over (the
  wall clock while the day still runs), so two lease-elected devices
  finishing different overdue episodes resolve under generic LWW by the
  episode rather than by who wrote last — and it refuses to advance at all
  when the currently published briefing carries a NEWER `dueDayKey`, which
  LWW alone cannot prevent for a delayed escalation running locally. This
  mirrors `GoalAgentWorkflow`'s `_headTimestamp` / `headMayAdvance` pair.
- **Everything through the outbox is inside the failure path.** The
  non-interactive FACTS message is persisted inside the guarded region, so
  a failed outbox flush returns `WakeResult(success: false)` like any other
  failure — the conversation is deleted, the attribution envelope closed,
  and the consumed escalation re-armed, rather than the exception escaping
  `execute` past all three.
- **At most one banner per wake, deterministically.** The ad id is
  `relationshipAdId(agentId, runKey)` (uuid v5), so a retried wake
  overwrites rather than duplicates; a dismissal today opens a quiet
  window the workflow refuses to post into, and a live banner is never
  doubled. Active banners surface through the kind-agnostic nudge channel
  (`activeRelationshipNudgesProvider`, registered at bootstrap) on all
  surfaces, tapping through to `/people/<id>` — the resolved ADR 0059 open
  question. The tap also pauses the reminder for an hour, recorded as
  *opened* (ADR 0063): the person page then shows *Reminder paused until
  15:40* with *Snooze longer* (`PausedReminderCallout`, fed by
  `pausedRelationshipReminderProvider`), and FACTS render the banner as
  "opened by the user, paused until …" rather than as snoozed.
- **Chat turns are durable before the wake.** `RelationshipChatService`
  persists the user turn, then enqueues a manual wake whose trigger token
  carries the message id; a failed wake surfaces that id so retry
  re-enqueues the same turn instead of re-persisting it. The awaited
  completion is bounded at both ends: the orchestrator closing its
  completion stream (shutdown, runtime teardown) fails the turn rather than
  leaving the caller on a future that can no longer complete, which would
  strand the composer disabled.
- **One resolution chain for runtime and status.**
  `resolveRelationshipAgentModel` honors a typed setup the user chose in the
  shared model picker (origin `user`), including direct thinking-model
  overrides; disabled or broken user setups do not fall through. A person's
  agent is created with the profile their category names at the time
  snapshotted as its typed setup (`categorySnapshotSetup`), and *Use category
  default* writes the same `categorySnapshot` origin — but for a person's
  agent that copy is **not** authoritative: it follows the person's category
  as it is now, so moving the person (from the header's category selector or
  the editor) or changing the category's profile moves the agent with it.
  The chain for every setup that is not the user's own is: the person's own
  profile, the agent's legacy profile (ignored when it is the snapshot's
  mirror), the category's profile, then the device's Settings default. The
  validated GLM built-in is used only if no Settings default was selected.
  A selected Settings default that cannot resolve is an error. The generic
  fallback contract is in [profile resolution](ai/profile-resolution.md).
  `relationshipAgentResolvedSetupProvider` follows the agent's relationship
  link and uses this same resolver. The setup sheet (`AgentModelSheet`)
  selects, for a person's agent the user has not set up, the profile this
  chain resolves to rather than the stored copy, and the agent internals'
  Stats tab shows the route with a way into that sheet whenever it is opened
  for the person (`subjectEntityId`). The shared setup provider dispatches
  relationship identities there before asking for a task template. The card
  and configuration sheet therefore show the route that will actually run,
  including the Settings default, and refresh on identity, default-profile,
  catalog, relationship and category changes.
- **Missing configuration backs off without orphaning the episode.**
  Escalation retries keep their original workspace and trigger tokens, with
  delays of 1, 2, 4, 8, 16, then 24 hours based on the failure streak. Transient
  inference failures retain their immediate retry. Before each scheduled scan,
  maintenance checks future retries belonging to failed agents; if their route
  now resolves, it advances the pending deadline and clears the old lease.
  The normal scheduled manager still elects a device before inference. A
  concurrent consume/replacement observed during resolution is left alone;
  the final check and reschedule share a transaction.
  Saving the Settings default, changing profile/model/provider catalogs,
  editing a person's profile/category or its category default, and receiving
  an active relationship identity through sync all request a scan. The shared
  inference picker emits `AgentNotificationScopes.inferenceSetup` after a
  changed setup commits; maintenance listens to that scope rather than ordinary
  agent writes, so its own repairs cannot create a scan loop. An unchanged
  setup emits no route notification. Sync re-offers the identity after a
  relationship link, scheduled-wake record, or failed agent state arrives,
  covering creation bundles whose identity precedes those prerequisites.
  A repaired route need not wait out the backoff. Cadence
  repair runs independently before the configuration check. Configuration read
  exceptions also re-arm the episode; an unreadable failure counter uses the
  initial one-hour delay rather than discarding the retry.
- **The provider is named on the card, not confirmed per tap** (ADR 0061,
  refining ADR 0037 Decision 3). The card's model row — `{model} · via
  {provider}`, on every enrolled face before and during a run — is the
  disclosure; *Update now* calls `requestBriefing` at once,
  with no consent sheet and no acknowledgement toast (the running face is the
  acknowledgement). A failure to enqueue still toasts. There is no pre-tap
  route resolution any more: a wake whose route resolves to nothing is
  stamped failed, and the failed face points at the model row, which opens
  `AgentModelSheet`.

## The briefing wears the shared AI panel

`RelationshipBriefingCard` is not a relationship-shaped card; it is the
**same "intelligence" panel** as the task agent's section on Task Details and
the goal agent's read — `aiCardDecoration` chrome, `TldrHeader` identity
(sparkle badge, title, agent display name, tap → `AgentInternalsPanel`), and
`TldrBody` for the report prose. Three consequences follow from that reuse
rather than from any relationship-specific code:

* The briefing renders as **Markdown** (`AgentMarkdownView` → `GptMarkdown`).
  Phase B writes headings, bold and lists; before the panel was shared, the
  card printed them as literal `##` and `**`. The card passes `TldrBody` its
  own body tier (`bodyMedium`), so the reading faces sit at the same size as
  the waiting faces' prose; the task and goal cards keep the compact
  default.
* *Read more* / *Show less* and *Agent details* are the same control,
  in the same place, with the same behaviour as on a task. `TldrBody` takes a
  `disclosureKey` so a failing expectation still names the surface it fired
  on; everything else is shared verbatim.
* Retuning the fill, border or radius happens once in `ai_card_chrome.dart`
  and lands on all three surfaces together.

The footer is the task card's one line on every enrolled face:
`AgentAutomationRow.compact` with the shared model identity row
(`model · via provider`, opening `AgentModelSheet`) in its `leading` slot and
the shared *Update now* trigger on the trailing edge. Above the large-text bar
(`TextScales.large`) the model row takes its own line over the trigger. The
card shows no token count; usage lives in the agent internals. Report freshness
describes the stored report; model availability describes the current
configuration and is a separate signal.

New relationship reports carry `ReportInferenceProvenance`, captured from the
resolved route used by the wake, alongside health and consumption metadata.
Model and provider names remain attributable after configuration changes.
Older reports without that snapshot honestly retain "Attribution unavailable"
until a new briefing is generated; changing the current setup cannot identify
which model authored historical text.

The health band has no pill anywhere (design 2026-09-13, revised
2026-09-20): it is the first word on the card's own status line — `Thriving ·
as of 3 h ago`, the judgement before its timestamp. The person header above
the card used to carry an undated copy of the same word, which is the less
truthful form — a band keeps reading as current long after the briefing it
came from stopped being so — so the header now carries the cadence fact
alone and the page no longer watches the report at all. The band's colour
rides the design system's presence dot (`DesignSystemBadge.dot`, toned by
`relationshipHealthBandTone`) in the status line's glyph slot, so the
judgement is carried by more than its word (*steady* is the hueless
`neutral` tone, never the accent that means pressable on the same card);
every status glyph — icon, spinner, or the dot in an `IconSizes.s` box — is
centred on the first line by a computed offset, so at 1.6× it still sits on
the words, and the status word starts at one x on every face.

**The band says why.** Inside the expanded reading of a current briefing, a
meta footnote above *Show less* renders `RelationshipHealthMetrics.rationale` — the one sentence the contract
requires of the model ("One sentence tracing the band to specific check-in
evidence"), stored as report provenance under
`relationship_health_rationale`. It had been required, produced and persisted
since the band existed, and read by nothing, so a verdict on a person arrived
with no way to check it. It sits with the sources line, through `TldrBody`'s
`trailing` slot, as one footnote block a paragraph below the prose, and is
capped at three lines so a model that writes an essay cannot push the
briefing itself off the card. Only
the current face carries it: out of date, the status line drops the band for
its warning, so the sentence would explain something no longer on screen. The not-enrolled
face wears `TldrHeader`'s plain badge — a neutral tile, not the AI accent it
disclaims — and its privacy note rides the action row's leading slot. An out-of-date
briefing a day old or more says its age as the status line's last segment
(`Out of date · new check-in Wed 12 Aug · 6 days old`), not in a tag beside
it. The status line is
a `DsTieredText` that is a live region on the transitions only — running,
failed and out of date, announced as the state word without the age behind
it, so a resting "as of" never re-reads its own ticking — and one that
survives the shared header, which excludes only its badge and title from
semantics so the status can speak for itself. Every face uses one ink
grammar: the state word in reading ink, the detail after the separator
(`· 20 min ago`, `· new check-in Thursday`) in the meta ink through
`DsTieredText.tailStyle`, and an alert colour only on the glyph — as the task
card's freshness cluster does.
It sheds its date or time before it
wraps (`Out of date · new check-in Thursday` → `Out of date · new check-in`
→ `Out of date`; `Last run failed · 19 min ago` → `Last run failed` — a past
event in the same relative grammar as *as of*, never a clock time that
reads as an appointment), and only
the narrowest wording may take a second line, glyph top-aligned, so the
state's non-colour carrier never clips.

Three small seams made the reuse possible rather than a fork:

* `TldrHeader` grew an optional `title` — the briefing is the same panel
  wearing a different noun, not a second header widget — and its trailing
  slot is named `trailing`, since two of its three hosts put meta there
  rather than a TTS control.
* `TldrHeader` also takes a `subtitle` widget in place of the agent-name
  caption, and an `icon` for the badge: the briefing's status line carries a
  glyph or a spinner and a semantic colour the plain caption cannot, and the
  unenrolled person's plain card wears the people glyph rather than the
  sparkle. The `agentName` string is then only what the semantics announce.
* `resolveReportTldr` / `resolveReportAdditional` live beside `TldrBody` and
  answer "what is the summary" and "what goes behind Read more" once, for
  every report card. They were duplicated per card before, and the copies had
  already drifted: only one of them suppressed a Read more whose full text
  merely repeated the TLDR.

The briefing agent is **named after the person it watches**
(`RelationshipAgentService` sets `displayName` to the relationship title and
keeps it in sync on rename), and the card sits under an app bar already
carrying that name — so the header suppresses the subtitle when the two are
equal. A name that has diverged is still shown: there it carries information
the app bar does not.

## The relationship agent card

The card on the person page (design 2026-09-06 §4, rebuilt to the
2026-09-13 state matrix) is the same AI panel as the task agent's section
and the goal agent's read — `aiCardDecoration`, `TldrHeader` (tapping it
opens the internals), `TldrBody` for the prose — in one of six faces, on
one skeleton: header with **one status line** under the title and an
optional pill on the trailing rail, body, the proposals band, then a footer
with one quiet text action on the leading edge, one primary on the trailing
edge, and the meta lines beneath (model · provider · tokens; sources where
there is a briefing). The face is a pure function of the runtime's own
signals,
[`relationshipAgentCardStateOf`](../../lib/features/relationships/ui/widgets/relationship_briefing_card_relationship_briefing_card_state_part.dart),
so the decision is a table rather than a widget tree:

| Face | When | Status line · body · footer |
|---|---|---|
| Not enrolled | not `important`, or dormant/archived | plain section card, people glyph · `No reminders` — the band's and the pill's own words — (or the status word while paused) · what reminders turn on · the *How often?* interval pills (not while paused) · **Remind me about {name}** |

The not-enrolled card carries **no privacy caption**. It used to read
`Only what you start yourself uses AI` in the footer's leading slot, beside
the control that starts an agent which wakes on a cadence and writes
briefings without being asked each time — so the one privacy claim on the
surface described the state the reader was one tap from leaving and said
nothing about the one they were entering. What the agent sends belongs
somewhere it can be explained, not in a caption that expires on tap.
| No briefing | enrolled, no current report | `Agent watching · next look {day}` · how many check-ins *Update now* would read, and that it never sees a channel · the footer line |
| Running | `agentIsRunningProvider` | with a briefing on file, the current face's `{band} · as of {ago}` and that briefing, still readable; before the first — and on a folded card, whose footer is not on screen — a spinner and `Writing the briefing…` — never a duration estimate · the footer line, its trigger reading *Thinking…*, disabled |
| Failed | `lastWakeFailed` — the state row's failed watermark is newer than its completed one — and newer than the report | error glyph · `Last run failed · {ago}` · the provider returned an error, your check-ins are unchanged — or that no model is set up, choose one in the model row — as a caption above the briefing it failed to replace, if there is one, which keeps its age · the footer line |
| Current | report, not stale | band dot · `{band} · as of {ago}` · TL;DR + *Read more* + *Agent details* · the footer line · the band's reason and the sources line as one footnote with the full briefing: behind *Read more*, or at once when the TL;DR is the whole of it |
| Out of date | `AgentStateEntity.isReportStale` | warning glyph · `Out of date · new check-in {day}`, ` · {n} days old` once a day old · body · the footer line — no sources line, since the count would include the check-in it missed |

**The footer line** is the same on every enrolled face, the task card's:
`AgentAutomationRow.compact`, the model row (`model · via provider`, ADR 0061)
leading where the task card has its freshness word, and *Update now*
(tertiary, dense, refresh glyph) trailing — *Thinking…* while a briefing is
written, disabled while no model is set up. The proposals band follows it, as
on the task card.

Open task proposals are counted once, by the proposals band beneath the
body (`2 pending`), never again in the header: a state said twice is a
state said badly, and the band is where the proposals are acted on. The
sources line (`Sources: 6 check-ins · contact details never sent`) is part
of the full reading — it appears with the whole briefing, behind *Read more*
or at once when the TL;DR is all there is — so the folded card stays status ·
TL;DR · one next step. Logging a check-in and calling are the page's verbs,
held by its sticky action bar, not the card's. No face has a menu or a
*See activity* button: the header and *Agent details* beside *Read
more* open the agent's activity, as on the task card, and the model row opens
the model setup.

![The relationship agent card](diagrams/relationships-10.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Current"]}
  [*] --> NotEnrolled
  NotEnrolled --> NoBriefing: Remind me about {name} (agent created)
  NoBriefing --> Running: Update now / wake
  Running --> Current: report written
  Running --> Failed: wake failed
  Failed --> Running: Update now / a model chosen in the model row, then wake
  Current --> OutOfDate: check-in newer than the report (reportStaleAt)
  OutOfDate --> Running: Update now / refresh wake
  note right of OutOfDate : unreachable today — nothing writes reportStaleAt for a relationship agent
  Current --> Running: Update now
  Current --> NotEnrolled: important off, dormant, archived
  OutOfDate --> NotEnrolled: important off, dormant, archived
```

</details>

**The out-of-date face is unreachable today.** It is derived from
`AgentStateEntity.isReportStale`, a watermark pair on the state row, and
nothing in the relationship feature writes `reportStaleAt`: Phase A decides
"evidence newer than the briefing" locally (`relationshipEvidenceNewerThan`)
to arm the refresh wake and never persists it, and the generic writers — a
`reportStaleOnly` subscription, automatic updates switched off, a task
cadence window — are set by the task, goal and project services only. A new
check-in therefore shows as a refresh wake and then a new briefing, never as
the warning face between the two. The running face, on the other hand, shows
more than briefings: a Phase A tick holds the same device-local run lock, so
a €0 tick wears *Writing the briefing…* on the device running it.

Two runtime details keep the faces honest. Every briefing run — the LLM
tier's wake, once it has its person and has not stood down — stamps its
outcome on the state row when it ends (`_stampWakeOutcome` in the workflow,
through `relationshipWakeOutcome`): `lastWakeAt` on success,
`lastWakeFailedAt` on failure — including a wake that found no model to run
on and returned before inference — and the failure streak reset or bumped
beside them. A wake that returns before that (no linked person, a deleted
one, an escalation standing down) stamps nothing, and a Phase A tick never
does. The two stamps are watermarks every device joins by latest
instant (`mergeAgentStateCounters`), stamped in UTC and a microsecond past
the stamps the row already holds (`decisionStampAfter`) — the row's own
`updatedAt` stays the wall clock, since it decides last-writer-wins for the
fields the join does not cover — so the failed face is the same on every
device: a failure counts while nothing newer completed. It was read from `consecutiveFailureCount`, last-writer-wins
with the row, stamped with the wake's *start*: a short failure elsewhere
that began after a long success began outranked it, and a later unrelated
write of the row carried one device's stale count over another's good
briefing (`specs/tla/AgentWakeOutcome.tla`, ADR 0115). The count still
feeds the configuration backoff and the Stats tab, and still marks a row
no failed wake has stamped since the watermark existed as backed off for
the maintenance pass and the sync handler's re-offer
(`lastWakeMayHaveFailed`), which only shorten a retry's deadline. A row
written before the watermark existed (1.1.35) therefore shows no failure
until its next wake, but a config repair still brings its retry forward.
And the card arms one timer at the next minute/hour/day boundary of the
briefing's age (`untilNextAgeBucket`, shared with the goal page), so "as of
just now" does not stay on screen for hours. *Remind me about {name}* on the plain
card also mints the agent through `ensureRelationshipAgentInBackground`, the
same lazy-create call the edit form and contact import make — and stores the
interval its pills show as selected, so the one tap never schedules a rhythm
nobody saw. A stored interval outside the presets (a synced 45 days) is offered
as its own pill by `relationshipCadenceChoices` rather than leaving nothing
selected beside a save that would store it.

**Reminders that are on always show, and store, an interval.**
`relationshipShownCadenceDays` (beside `relationshipDefaultCadenceDays` in the
runtime) is the one place the "stored, else 30 days" substitution is written:
the deterministic tier schedules from it and the list model reads it, and the
three places reminders are turned on — the form, the import review and this
card — show it as the selected pill and save it. `relationshipCadencePresets`
has no "none": an enrolled person with a null cadence ran monthly anyway, so
"No cadence" was a choice the app overrode, shown selected in the editor while
the list row said *Monthly*. A null `checkInCadenceDays` still reads correctly
— older and synced records have it — it is just no longer written for someone
whose reminders are on. With reminders off the form leaves a stored interval
untouched, and a row with neither reminders nor an interval leaves the cadence
out of its status line: its band already says *No reminders*.

The chat entry lives in the page's hero. There is no *Automatic updates*
switch, because the relationship runtime never reads
`AgentConfig.automaticUpdatesEnabled`. Task proposals appear below the TL;DR
and above the footer, including when a later wake fails. Their scope and
confirmation path are described below.

The header's pills are its own: [`relationshipCadencePill`](../../lib/features/relationships/ui/widgets/person_header.dart)
renders the list model's cadence fact, and the next-due day follows it. The
card names the band on its status line (its dot through the badge tones of
`relationshipHealthBandTone`) and draws no pill for it; nor does the header.
The token cost sums
`agentTokenUsageSummariesProvider` onto the model row; the "as of" status
uses the shared [`relativeAgoLabel`](../../lib/utils/relative_age_label.dart).

## Deferred task suggestions

[`relationship_agent_contract.dart`](../../lib/features/relationships/workflow/relationship_agent_contract.dart)
exposes `create_and_link_task` as a deferred tool. It requires a title, an
explicit commitment quoted as the description, a structured `sourceCheckInId`,
and a reason; `dueDate` is optional and must be a real calendar date. The renderer includes
check-in IDs in its ten-entry window and the relationship-scoped `PROPOSALS`
ledger. Pending, confirmed and rejected decisions therefore feed the next wake;
contact channels remain outside FACTS. The strategy accepts only IDs from that
rendered window, deduplicates source/title pairs, and queues at most three tasks.

**The user's confirmation decides a proposal; no text is matched.** A
proposal is grounded by its `sourceCheckInId`, which must name a check-in the
wake rendered, and the card shows that check-in beside the quoted commitment.
Nothing compares the quote with the check-in's text. The dispatcher used to
demand an exact substring at confirmation and withdrew the suggestion on a
miss — but the model reads narratives whitespace-collapsed and cut at 400
characters, and quotes a name a later check-in corrected, so suggestions the
user had read and confirmed failed with *Failed to apply change* and no task.
A proposal-time check would not help either: the conversation ends after tool
results (`getContinuationPrompt` returns null), so a rejected proposal is
silently dropped rather than quoted again.

The workflow persists those items inside its existing output transaction,
rechecking that the person is live, important and active. A deterministic
agent/run change-set ID prevents a retry overwriting decisions. A fresh ledger
read suppresses structural and display duplicates. The historic `taskId` column
stores the relationship ID: the ledger already supports arbitrary subjects,
so no schema migration is involved. Paraphrase suppression remains an LLM
policy; deterministic dedup cannot recognize every equivalent commitment.

![Deferred task suggestions](diagrams/relationships-11.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["confirmed"]}
  [*] --> pending: validated proposal persisted
  pending --> confirmed: user confirms
  pending --> rejected: user rejects
  confirmed --> pending: retryable dispatch failure
  confirmed --> retracted: permanent dispatch failure
  rejected --> pending: undo rejection
  confirmed --> pending: undo tombstones untouched task and cleans up link
```

</details>

[`relationship_tool_dispatcher.dart`](../../lib/features/relationships/workflow/relationship_tool_dispatcher.dart)
is the only apply path. It rechecks, through the agent's unfiltered reads and
never the display preference's, that the source check-in is still live and
still the person's, and current consent — not the quote; creates a task
with the person's category, inherited privacy (also preserving private evidence), evidence link and proposed due
date; then links it to the person. A link failure tombstones the new task only
if it is unchanged and has no live links. A refused compensation is
non-retryable, preserving tasks already edited or linked by another writer. The shared
category-default assignment helper provisions its task agent. The task has a
stable UUID derived from the person, source check-in, title and quoted
commitment, so the same synced proposal confirmed on two devices converges on
one journal row despite different clocks. The task-creation facade accepts
this explicit identity and refuses to overwrite a *live* row under it; a
tombstoned row counts as absent and is overwritten. A live task found under
that identity is linked without overwriting it or creating a fresh undo
receipt from potentially edited data. **A re-confirmation after an Undo creates the task under the next generation of the id.** The dispatcher reads the identity through `journalEntityByIdIncludingDeleted` and passes over any deleted row — the task the Undo removed, or the tombstone a purge compacted it to — as it does a row that is no task, trying the seed plus a generation number, up to sixteen. It decides on whether the row is deleted, which replicates, not on its shape, which a purge changes on one device only, so every replica picks the same id and the task is a plain creation everywhere
([ADR 0128](../../docs/adr/0128-deletions-stick-across-purges-retypes-restores-and-backfill.md)). The Undo's
reopen names no effect key either, so the generic guard against a later
decision ([ADR 0097](../../docs/adr/0097-idempotent-effects-for-every-change-set-tool.md))
does not run for a relationship proposal; the revert's snapshot comparison is
its only protection. An active, visible relationship link in either direction
turns a duplicate refusal or a thrown post-write error into success without a
new undo receipt.

[`relationship_proposal_service.dart`](../../lib/features/relationships/service/relationship_proposal_service.dart)
wraps the generic confirmation service. The exact creation snapshot is stored
under `_relationshipTaskReceipt` on the user decision's args, leaving immutable
proposal args and fingerprints unchanged. It supplies the durable task
navigation destination and guards undo against task edits. Undo checks the
task and additional journal links before removal. The dispatcher repeats the
exact snapshot and allowed-link checks inside the journal write transaction,
then tombstones the untouched task; the service cleans up its relationship
link afterward. Undo allows only the originating person’s relationship links;
compensation allows no live links, including hidden links. Link changes do not
advance the task’s vector clock, so clock comparison alone cannot guard this
operation. This protects local writes and peer changes already received, not
changes still offline on another device. A refused deletion leaves the live task
linked. Failed link cleanup is logged and leaves only a link to a tombstoned
task, which relationship task queries exclude; it does not undo the successful
deletion or reopen an unsafe compensation path.
The removal is retry-safe: an Undo whose revert tombstoned the task but whose
reopen then failed (the agent database threw) leaves the item confirmed with
the task gone, and its retry finds no live task. It reads the row with deleted
ones included and, when that tombstone is the receipt as the removal leaves
it — equal apart from `deletedAt`, `updatedAt` and the vector clock — takes
the task as removed, cleans up the link again and reopens the item. A purge
between the two attempts compacts that tombstone to a type-erased row marked
`purgedAt` ([ADR 0095](../../docs/adr/0095-a-purge-keeps-the-deletion.md)),
whose content can no longer be compared; it still proves the task is gone, so
it counts as removed too. A task edited before it was deleted, or missing
altogether, still refuses
([ADR 0097](../../docs/adr/0097-idempotent-effects-for-every-change-set-tool.md)).
Malformed or absent receipts disable confirmed-task undo. A receipt write
failure after successful creation is logged and keeps confirmation successful;
the local receipt remains usable, but its destination/undo may be unavailable
after restart until a durable receipt exists. Cross-database confirmation and
journal writes are not one atomic transaction.

[`relationship_proposal_providers.dart`](../../lib/features/relationships/state/relationship_proposal_providers.dart)
reads the agent/person ledger and receipt decisions. Ledger entries carry their
originating run key from the existing query, avoiding a per-history-row read. The band retains previous
async data and resolving rows while their shared task-card animations finish.
It folds after three pending rows, offers bulk confirmation only for a single
kind, keeps per-row buttons and swipes inert during bulk writes, links evidence
to the check-in editor, and provides handled history and
undo. Confirmation briefly highlights the created task in the Tasks card.
A bulk confirmation runs in the proposal service (`confirmAll`), not in the
band: the chat host builds the band lazily, so scrolling away disposes it
mid-batch, and the loop that once lived in the band stopped there with the
remaining proposals still pending. The band updates its rows while it is
mounted; the confirmations happen either way, and the person's other surfaces
are notified of each. The service publishes the items being confirmed —
in flight or queued — into `relationshipConfirmingItemsProvider`, a notifier
with no dependencies of its own, and every band watches it: a band built
again mid-batch keeps the batch's rows inert, with no second *Confirm all*,
until the batch ends, and the person's card and docked chat, which each hold
a band, learn of each other's batch at once. A press that reaches the service
while another batch holds some of its rows confirms only the rest; the
service leaves an item another batch holds to that batch, and releases only
its own when it ends.
It does not use the task-specific `ChangeSetNotificationService`.

The shared chat projection carries each reply's `runKey`.
[`relationship_chat_pane.dart`](../../lib/features/relationships/ui/widgets/relationship_chat_pane.dart)
uses the existing attachment slot to render the same band filtered to that
run, including its handled history. Card and chat act on the same decisions.
Call scheduling and task-note proposals remain separate follow-up work; this
tool does not create Daily OS blocks or OS reminders.

## The check-in composer

`showCheckInCaptureSheet` and `showCheckInEditSheet` ([check_in_capture_sheet.dart](../../lib/features/relationships/ui/widgets/check_in_capture_sheet.dart))
open **one composer** (design 2026-09-13) in a responsive modal — a bottom
sheet on a phone, a dialog on desktop — straight onto the narrative. There
is no Write-or-Record choice first: *Dictate* is a button inside the field,
so audio stays an explicit choice without a detour, and `startSpeaking` (the
page's microphone) presses it after the first frame. A dictation is not
merged into the note: each recording is a **take** (`CheckInTake`) shown
under the note with its own words, and saving makes it one of the check-in's
entries (ADR 0062) — so the agent reads the words once, and Save never waits
for them. Editing is the same composer prefilled, without *Dictate*
(`offersDictation` is false for a saved check-in): a saved check-in is added
to from its timeline, where a recording becomes its entry at once, and the
edit sheet edits the check-in's own fields.

The composer's parts, top to bottom:

* [`CheckInComposerHeader`](../../lib/features/relationships/ui/widgets/check_in_composer_header.dart)
  in the sheet's pinned toolbar slot: the person's avatar, the title and one
  status line — `with Pip · last spoke Sat 1 Aug` at rest, read through
  `relationshipDetailControllerProvider`, and while a take runs what the
  recorder is doing, still with the person (`● Recording · with Pip`,
  `Paused · with Pip` — `checkInComposerStatusOf` knows only idle,
  preparing, recording and paused). The glyph alone carries the tone (the
  red dot is the design system's `danger` presence dot, *Paused* wears a
  pause glyph) and the words stay in the quiet ink, so accent on text means
  only pressable. Where a take's words are is the take's own line to say,
  and a failure is its callout's, so the header never repeats either; the
  line is a live region for the recorder only. While a take runs the
  header's ✕ steps aside (`Visibility` keeping its size, so the title does
  not move): the recorder's own discard is the way out a finger away, and
  the back gesture still asks the sheet's question. Editing an existing
  check-in, the ladder starts at `with Pip`: the *Started* row is the one
  source of its date. The close control is a `DesignSystemIconAction`, as
  is the edit sheet's delete (in the error tone). The status line is
  **tiered**, not truncated: a `DsTieredText` shows the widest of its
  wordings that fits (`with Pip · last spoke Sat 1 Aug` → `with Pip`), so a
  narrow phone or a large text scale sheds the date before the person — a
  check-in is *with* someone — and assistive technology hears the full
  first wording whatever the screen shows. Above `TextScales.large` (1.3×)
  the avatar steps aside for the text, and the toolbar's height is
  computed from the styles' own line heights plus the number of lines the
  title actually needs at the modal's real width (`titleLinesFor`, a
  `TextPainter` measurement, capped at two) — Wolt reserves the slot up
  front, so the sheet and the header must agree on the number rather than
  guess it.
* [`CheckInNarrativeField`](../../lib/features/relationships/ui/widgets/check_in_narrative_field.dart):
  the takes, then the note, then one caption row (`5 words`, and on desktop
  the save shortcut) with *Dictate* in its footer — before any take, the
  note alone. What was said leads: beside a take the empty note is an
  invitation (*Add a note…*), not the heading of the words beneath it, and
  its placeholder keeps the typed text's tier in every state, so it never
  changes size when a take lands — only the copy changes. The recorder
  renders **in place of the text**; a take never does. Each take is a
  `CheckInTakeRow` on the next surface up (`surface.enabled`, a lift, not a
  darker well), step4 from the next take and a card's own inset (step5)
  above the note, so the note reads as the field's and not as the card's
  last line; one inset on every side — the remove action's own 48 px
  target sets the header row, and the leading glyph, the body's end and the
  bottom keep the same step5. Its header line is the recording: the
  waveform glyph, then its length — a `DsTieredText` ladder that sheds the
  route first while the words are on their way (`00:23 · Whisper large v3 ·
  via Groq` → `00:23`) — and *Remove recording* (a circled minus, not the
  sheet's ✕) at its end. Beneath it at the card's full width, where its
  words are, drawn by the shared `RecordingTranscript` exactly as a goal's
  rail and the person timeline draw it
  ([Recording UI](speech/recording-ui.md#the-words-under-a-recording)): the
  words themselves, whole (`folded: false`); *Transcribing…* with *You can
  save now — the words follow* as its detail; or, when they never came,
  *Transcription failed* with the provider's own reason, or *Not
  transcribed* with *Your recording is saved in the journal…*, and *Retry*,
  which asks for the **same** recording's words (`CheckInTakeRow.statusOf`
  maps a take onto the shared status). The status line is the take's live
  region. The note's word count is
  the note's, so beside a take it is not shown at all, and the shortcut
  hint is offered
  with no words typed, since a take alone is enough to save. Once a take
  is in, *Dictate* steps down to the `tertiary` text action at the `dense`
  size — still the action ink, so it never reads as part of the caption
  beside it — ink-tight and ending on the field's content edge
  (`alignsLabelToTrailingEdge`), so the footer stays a caption line tall —
  Save, not another recording, is the next thing to do — and so it does
  while a removed take's slot stands (the slot counts as a take for the
  footer, so removing one and putting it back never reshapes it).
  **Removing a take** leaves it out of the check-in — its audio stays in
  the journal, linked to the person, as the discard question says — and
  what dictation filled is read again from the takes that remain
  (`_refillFromTakes`: every dictated fact back to the composer's opening
  value, then `fillCheckInContextFromTakes` over the takes there are), so a
  fact only that take named goes and one another take names stays; a fact
  the user chose is never touched. The slot it left offers it back — the
  take's trace without its card, so without a card's inset — on the
  field's own edges: its glyph faded to low emphasis on the note's edge,
  *Recording removed*, and a dense `tertiary` *Undo* with its glyph ending
  on *Dictate*'s edge,
  where it stood rather than a toast the sheet would cover — until the next
  removal, the next take or the save. Undo keeps only the removed take and
  its index and puts it back among the takes there are **now**, then reads
  them again: a sibling's words that landed in between stay (the snapshot
  it once restored wound them back). A take whose words were still on their
  way listens for them again through `CheckInTranscriptionService.watch` —
  its request is still running, and asking again would run inference
  twice.
  The failure callouts — the recorder could not record — sit **above** the
  field frame, one bordered object at a time, the field below them the way
  out; the field starts one line short under one, and typing a word under
  one is choosing to type instead, so the card goes on its own (the form's
  `_onNarrativeChanged`). The cards are the design system's
  `DesignSystemInlineCallout` with a title and two actions on the trailing
  rail, quietest first — *Type instead* in the `quiet` variant (the way out,
  not a second accent) and the recommended secondary pill, so the alert tone
  is the card's one colour, the pill its one shape, and the filled accent
  stays Save's — and they announce themselves once, whole
  (`announce: true`). A card's title is the *next step*, short enough for
  one phone line (`Allow microphone access`). Retrying has one owner: a
  card that offers its own *Try again* (a failed start, a take not saved,
  someone else's recording) has the field show no *Dictate*; under the
  refused microphone the field's *Dictate* is the retry, in its resting
  outlined shape even beside a take, and the body says so (`…then tap
  Dictate`); with no transcription model (`transcriptionUnavailable`) there
  is no *Dictate* at all — recording again would only lead back to the
  card, so typing is the one way forward until it goes. The caption row is a `DsTieredText` ladder too (`5 words · ⌘↩ to
  save` sheds the count before the shortcut), and the caption and *Dictate*
  share one corner: beside each other when they fit a line, else *Dictate*
  on its own line at the trailing edge (`_CaptionAndActions`), always so
  above `TextScales.large`. The keyboard-shortcut hint joins the caption
  only once there is something to save — beside a held Save it would be a
  promise the footer contradicts. The empty field rests two lines tall in
  the desktop dialog and three on the phone (`restMinLines`), and one line
  beside a take or the slot one left — the decorator sizes for its hint
  even when the hint is hidden, so a hidden hint may claim no more lines
  than the field asks for (`hintMaxLines`). The field paints no well of its
  own — the sheet's surface shows through, as in the app's other form
  sheets — and its frame is the shared `designSystemFieldBorderColor`
  hairline, the accent (at 2 px) meaning keyboard focus and nothing else;
  while the recorder owns the box the frame and its inset step back
  entirely, so the recorder sits on the sheet like the recording strip's
  tray.
  The `TextField` inside silences every border the app's
  `InputDecorationTheme` would fill in (its 2.5 px focused outline used to
  ring the text inside the hairline): the red dot, the visualizer and the
  red Stop say "live". The phases swap in place rather than through an
  `AnimatedSize`: the tiered captions lay themselves out with a
  `LayoutBuilder`, which re-dirties an animating size box in its own layout
  pass.
* **The facts as the check-in page's own lane** —
  [`CheckInMetaSummaryLine`](../../lib/features/relationships/ui/widgets/check_in_meta_summary_line.dart),
  the very widget the saved check-in shows, so what is set here is what the
  page will show: set facts as square tags (the interaction's icon and kind,
  the start from `checkInStartedLabelOf`, the duration, the feeling's
  `sentimentGlyph` in its `sentimentColor`), unset ones offered as dashed
  round pills in their own words (*Duration*, *How did it feel?*), and the
  topics as the page's topics tag (`check-in-topics-tag`). That the feeling
  is optional and never the agent's is said in its picker, under the
  options, where it is chosen. Each fact opens the picker the check-in page
  uses
  ([`check_in_pickers.dart`](../../lib/features/relationships/ui/widgets/check_in_pickers.dart):
  `showCheckInTypePicker`, `pickCheckInStart`, `showCheckInDurationPicker`,
  `showCheckInSentimentPicker`), and each is held — no tap — while the
  recorder or a save owns the sheet. Opened from the post-call offer the
  facts are prefilled, and a caption over them says where the numbers came
  from.
* **Topics and next time**: the lane's last lever (`leverLabel` /
  `leverIcon` / `leverKey`, here *Topics and next time* with a chevron,
  key `check-in-more`) where the page's lever reads *Edit check-in*. It
  folds out the three text details, and starts open when editing, or when
  the draft already holds any. Each detail is the design system's own
  labelled field (`DesignSystemTextInput(label:, filled: false)`), one
  `step5` apart under a `sectionGap`.
* **While a take runs the recorder is the sheet**: the lane and the
  details wait under it until it stops, as the recording strip's tray shows
  nothing but its take, rather than standing greyed out beneath it.
* [`CheckInStickyActions`](../../lib/features/relationships/ui/widgets/check_in_capture_sheet.dart)
  in the modal's sticky bar: *Save check-in* visible whenever saving is the
  next thing the user could do, at its own width on the trailing edge
  (`compactPrimary`: stretched across a phone it read as a banner, not a
  button), and when it is held, why — on two lines
  when the bar is stacked above `TextScales.large`, reserved by
  `CheckInStickyActions.height`. While the recorder is up
  (`CheckInSaveBlock.recording`) the bar keeps only that reason line
  (`check-in-actions-recording`, a zero-size box): the recorder carries
  its own discard ✕ · pause · Stop, and
  a second row of Cancel and a held Save beneath it was two action bars on
  one screen, Cancel and Discard a finger apart with different fates. Not
  even the reason line survives — a strip holding only "Stop recording to
  save" read as a hollow bar with a second Stop instruction — so
  `blockLabel` answers null for `recording`, and the one settle when Stop
  brings the actions back is accepted. Cancel is
  the button's `quiet` variant on both viewports, so the one bright shape in
  the bar is Save's even while Save is held — and when the bar stacks, Save
  leads and Cancel sits centred beneath it, the design system's rule for
  every stacked bar; on the phone Cancel's label sits on the content column
  (`alignsLabelToLeadingEdge`), like the card's quiet actions. The
  recorder's transport row is the recording strip tray's own
  (`RecordingTransportControls`): a grey ✕ that discards, an accent-tinted
  pause, and the red Stop pill. The clock
  reads to assistive technology in words (`checkInSpokenClockLabel`: "23
  seconds"), as do the saved-audio captions. A held Save carries its reason
  as a semantics hint, so a reader landing on the control hears the next
  step. Discarding asks in this
  composer's own words (`checkInDiscardRecordingBody`: the audio is
  deleted, the check-in stays open). On the
  desktop dialog the field takes focus as the composer opens (the form's
  `dialog` flag), so the typed common case is open → type → ⌘↩; a phone
  waits for the first tap rather than raise its keyboard over the sheet. On a
  phone the reason sits under the bar; on the desktop dialog it takes the
  leading edge with Cancel and Save together on the trailing edge. The room
  under the last field for the bar is the form's own (`_BarReserve`), not
  the modal page's padding, because only the form knows when the bar is
  gone: the bar's predicted height for its layout
  (`CheckInStickyActions.height`, the actions row — stacked above
  `TextScales.large` — plus, on the phone, the reason line), so the dialog
  carries no blank band above its footer; or the rendered height the bar
  reports through the handle (`reportBarHeight`) when it came out taller —
  a long-label locale stacking Cancel and Save on a narrow phone — so the
  last field always clears it. While a take runs the bar is a zero-size box
  and the reserve is one `sectionGap` under the recorder's controls: a
  page padding held for the hidden bar once left a bar's height of empty
  sheet beneath the recorder.
  With the field focused on a phone — the keyboard up; the sheet
  removes the keyboard inset from what the bar can see, so focus is the
  signal — the bar slims to the context summary chip (`Call · Now · no
  duration`, tapping it drops the keyboard) and a short *Save*. On desktop
  ⌘↩ / Ctrl+↩ saves, and the field's footer says so.

**Leaving asks only when it would lose something.** Cancel, the header's
close and the back gesture all go through the form's `_dismiss`: when the
draft is clean — the narrative, the *Type* · *Started* · *Duration* rows and
every detail match what the composer opened with, and no take is in flight
— it simply pops; when it is dirty it
asks first, with a wording that says what happens to the audio: a running
take is deleted with the draft — confirming cancels it through the handle's
recorder, because a button labelled Discard must discard rather than leave
a recorder running behind a closed sheet — and a recording already in the
journal stays there. The back gesture is caught by a `PopScope` whose `canPop` is the same
`_isDirty` rule, read at build time — which is why the detail fields under
*More* rebuild the form as they change — so no path around the question
exists. (A take can still
outlive its sheet when a route change pops the composer around the guard,
which is why *Dictate* adopts a running take for this person rather than
toggling it off.)

The form has no actions of its own: after each frame it publishes the save
and delete intents, the dismiss intent, the save block, the header status,
the summary and the field's focus through a `CheckInFormHandle` (a
`ChangeNotifier`), and the header and the bar render from it. The handle also carries the recorder a
recording was started on, so the sheet can hand a running take to the
recording strip once it has closed — and only then, and only if a recording was ever
started.

![The check-in composer](diagrams/relationships-12.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant F as CheckInCaptureForm
  participant H as CheckInFormHandle
  participant Hd as CheckInComposerHeader
  participant B as CheckInStickyActions
  F->>H: publish(save, delete, dismiss, block, status, summary, fieldFocused) — post-frame
  H-->>Hd: notifyListeners → status line
  H-->>B: notifyListeners → Save, its reason, the keyboard bar
  B->>H: save() / delete() / dismiss() / unfocus() on tap
  H->>F: the published callback runs
```

</details>

The *Started* row reads its time through `relationshipTimeLabel`, a pure
function of the time that always emits the feature's 24h `HH:mm` — the
same clock every other People timestamp ends in, so the row and the note
stamp under it agree. It used to follow the device's twelve- or
twenty-four-hour preference as `DesignSystemTimeWheel` does; the wheel is a
transient editor, and on a twelve-hour device the page read two dialects a
few lines apart. The post-call offer goes through the same helper.

**Save waits for words, and only words.** The rule is one pure function,
`checkInSaveBlockOf` in
[check_in_speech_state.dart](../../lib/features/relationships/ui/widgets/check_in_speech_state.dart):
held while the preflight, the recorder or the transcript wait is up, held
with *Add a few words to save* while the narrative is blank, held with *Type
or retry to save* when a transcript went missing and nothing was typed, and
free otherwise. A check-in is user-authored (ADR 0038), and the composer's
premise is that one line is enough — so a type or a duration alone never
saves, in create or edit mode.

*Started* opens the date picker, then `DesignSystemTimeWheel`, the same control
used by the journal date/time editor. It inherits the device's 12/24-hour
preference and labels its semantics with the localized Started label. The
chosen time preserves the selected day and is clamped to the current minute
on today's date. The row reads
`Now · HH:mm` while the value is the current minute and the relative day plus
the time otherwise. *Duration* opens `showCheckInDurationPicker`
([check_in_duration_picker.dart](../../lib/features/relationships/ui/widgets/check_in_duration_picker.dart)):
ranked quick picks over the shared wheel, *Clear* meaning no duration. The
ranking ([`checkInDurationSuggestionsControllerProvider`](../../lib/features/relationships/state/check_in_duration_suggestions_controller.dart))
reads `getRankedCheckInDurations` — `dateTo − dateFrom` in whole minutes over
the last 90 days, private check-ins excluded while private entries are
hidden, most-used first and ties shortest first — tops a thin ranking up from
the design's positions (5 · 10 · 15 · 20 · 30 · 45 min · 1 h · 1 h 30 · 2 h ·
3 h) without repeating a value, and sorts the six chips shortest-first; the
wheel is the design's *Custom*. The length persists as the end time (no
schema change), which is what the log row shows. A dictated note's length
never fills the duration: it is how long the note took, not how long the
call did.

The picker is design-system property: [`showDurationPicker`](../../lib/features/design_system/components/time_pickers/duration_picker_modal.dart)
and [`DurationQuickPickChips`](../../lib/features/design_system/components/chips/duration_quick_pick_chips.dart)
carry the shape — a host-named title, host-worded chips, Done committing a
*changed* wheel, Clear committing zero, a chip popping before it writes — and
the task estimate picker is the other host (see the
[tasks data model](tasks/data-model.md#pickers)).

## The person form, the import review and the chat

Three surfaces finish the redesign (design 2026-09-06 §6), and all three say
the same thing in the same words: what *important* turns on, and where a
phone number does not go.

**The form** ([relationship_form.dart](../../lib/features/relationships/ui/widgets/relationship_form.dart))
is the goal editor's `AgentFormSection`s — **Who** (name, nickname and the
category), **How to reach them** (the channel editor, under a line saying the
channels stay on this device and are never shared with the AI), **Your
agent** (the consent switch — labelled as the request it grants, *Remind me
to stay in touch*, so it reads true while off — one line saying what it
enables, the cadence presets *only* once it is on, the status while editing,
and the names that come up with them in the speech dictionary's semicolon
format, parsed by the same `parseSpeechTerms`), and while editing **Photo**.
Clearing the category goes through the picker's own no-category row, so one
component owns what the choices are. Like the capture sheet, the form draws
no actions: it publishes `save`, `dismiss` and `canSave` to a
`RelationshipFormHandle`, and the editor page renders them in the shared
footer, which keeps Save reachable over every section. What a save or a
leave does next is the host's — `onSaved` and `onDismissed` — so the form
knows nothing of routes.

Leaving asks first. Cancel, the app bar's back and the system back all route
through the form's `_dismiss`, which compares every field against what the
form opened with and shows `showConfirmationModal` only when something would
be lost; an untouched form still leaves on the first tap. The `PopScope`
around the form sets `canPop: false` unconditionally rather than `!_isDirty`,
because the fields are plain controllers with no `onChanged`: the form does
not rebuild while you type, so a dirtiness captured at build time would still
read "clean" for the name just entered. The Photo card is deliberately outside
the comparison — its actions write immediately, so there is never a pending
picture to lose.

*Add channel · or from contacts* is one row with two doors. The manual one is
on every platform (ADR 0041 §2); the address book appears only where there is
one, and it **picks without persisting** — `ContactsService.pickSingle` hands
back an `ImportedContact` whose channels become ordinary editable draft rows,
deduplicated against what is already typed. That is the difference between it
and the detail page's *Link contact*, which writes: a form that saved behind
its own Save button would lose the edits still in its fields.

**The import review** ([contact_import_page.dart](../../lib/features/relationships/ui/pages/contact_import_page.dart))
names the count and the boundary in its subtitle ("2 selected · numbers stay
on this device"), gives each chosen contact a persona avatar, and reveals the
cadence presets under a person only once they are marked important — a
cadence on an unimportant person is never evaluated — with the default
interval already on the draft (`setImportant` seeds it), so what is reviewed
is what is imported. Its switch copy says
what importance turns on, never that leaving it off keeps the person out of
AI entirely: a chat, an explicit briefing and a dictated check-in all reach a
model for anyone. Each avatar is coloured by the id the person will be
created under: `ContactImportController` mints it the moment the contact is
ticked, keeps it on the draft through the review decisions, and hands it to
`createRelationship`, so the accent in the review is the accent the People
row shows next. (The review once hashed the OS contact id, and everyone
changed colour the moment they were imported.)

**The chat** is a pane, not only a page.
[`RelationshipChatPane`](../../lib/features/relationships/ui/widgets/relationship_chat_pane.dart)
is the shared `AgentChatView` under an identity header — sparkle, "<name> ·
briefing agent", and the line naming the boundary the agent works within
(ADR 0041 §5) — with *Agent details* labelled where there is room and an
icon where there is not. The agent is named after the person, but the person
is never the one addressed: the pane passes `AgentChatView` the localized
*Briefing agent* as its `agentName`, so replies are signed by the agent, and
its own `emptyMessage` and `composerHint` — *Start a conversation with the
briefing agent about {name}* and *Talk to the agent about {nickname or
name}…* — replace the defaults that would address the agent's display name.

**Only an active `relationship_agent` is a chat.**
[`usableRelationshipAgent`](../../lib/features/relationships/model/relationship_agent_identity.dart)
is the one predicate: the pane renders its *unavailable* state for anything
else, and the person hero's *Talk to agent* is hidden unless that predicate
holds — enrolment stands in for it only while no identity row exists yet (the
window before the agent has named itself). Destroying or pausing an agent
preserves its identity row, and `ensureAgentForRelationship` keeps the
lifecycle on re-enrolment, so "a row exists" is not "there is an agent to talk
to" and neither is "the person is enrolled" — the hero once treated either as
one and led straight to the unavailable screen.

It has two hosts, and the layout decides which:

![The person form, the import review and the chat](diagrams/relationships-13.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["ChatPage"]}
    [*] --> Page: /people/<id> on a phone
    [*] --> Pane: /people/<id> on desktop
    Page --> ChatPage: /people/<id>/chat — RelationshipChatPage stacks
    ChatPage --> Page: back beams to the person
    Pane --> ChatSheet: Talk to agent — showRelationshipChatSheet
    Pane --> ChatSheet: a /chat address — the pane beams back to the person and opens the sheet
    ChatSheet --> Pane: close, Esc or a tap on the scrim pops the sheet
    note right of ChatSheet
      The shared side sheet over the dimmed page:
      list and page keep their room, keyed and
      mounted; the sheet is kAgentChatSheetWidth wide.
    end note
```

</details>

On a phone the chat is a route: `RelationshipsLocation` pushes
`RelationshipChatPage` for `/people/<id>/chat`, which offers *Back*
(`onBack`). On desktop it is the shared side sheet
([`showRelationshipChatSheet`](../../lib/features/relationships/ui/widgets/relationship_chat_sheet.dart),
over `showSideSheetPane` in
[`side_sheet.dart`](../../lib/widgets/modal/side_sheet.dart)) — the same
panel a goal's conversation opens in. It slides in over the dimmed person
page, so what the agent is asked about stays in view without either being
squeezed: the earlier docked sidebar shrank the page to a strip on a laptop
and had to push the People list aside to make room. The hero's *Talk to agent*
opens the sheet directly. A `/chat` address on desktop — a deep link or a
restored route — still lands in it: `RelationshipsLocation` mirrors the
segment into `NavService.desktopRelationshipChatOpen`, and the detail pane
answers by beaming back to `/people/<id>` and opening the sheet, so the
address never claims a chat the screen is not showing. The sheet offers
*Close* (`onClose`) and the internals action. The pane carries no `Scaffold`
of its own — the phone route and the sheet each supply one, which the
composer's field needs.

The person hero's overflow menu offers *Agent details* whenever the person
has an agent, opening `AgentInternalsPanel` in the same side sheet — reports,
conversations, activity, the agent's lifetime cost and its AI setup (the
route that runs, one tap from `AgentModelSheet`), without a trip to Settings.
The menu is `AgentSurfaceMenuButton`, the one the goal page uses: the
design-system menu surface opened in a popup route over the shared modal
scrim, the page's own actions first, the agent's next, delete last, each
group opened by a hairline.

# Voice check-ins (plan v2 phase 6)

The post-call offer's *Yes, log it* opens the composer with `startSpeaking`,
which presses *Dictate* after the first frame (the bar's mic records in
place and hands the take to *Speak your mind* instead). From there the recorder is a small
state machine, `CheckInSpeechPhase` in
[check_in_speech_state.dart](../../lib/features/relationships/ui/widgets/check_in_speech_state.dart),
each phase drawn in place of the note; a finished recording leaves the
machine as a take:

![Voice check-ins (plan v2 phase 6)](diagrams/relationships-14.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Recording"]}
  [*] --> Idle
  Idle --> Preparing: Dictate / startSpeaking
  Preparing --> Recording: person read, default profile can transcribe — adopting this person's take if one is still running
  Preparing --> Failed: no transcription slot (transcriptionUnavailable), the reads threw (recordingFailed), or someone else's recording is running (recorderBusy)
  Recording --> Idle: Stop → audio entry saved, a take added
  Recording --> Idle: Discard (confirmed)
  Recording --> Failed: microphone refused (microphoneDenied), start failed (recordingFailed), stop could not save (recordingNotSaved)
  Failed --> Idle: Type instead, or typing a word
  Failed --> Preparing: Dictate again
```

</details>

Each take then has its own words state, `CheckInTakeWords`:

![Voice check-ins (plan v2 phase 6)](diagrams/relationships-15.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["heard"]}
  [*] --> transcribing: Stop → CheckInTranscriptionService.transcribe
  transcribing --> heard: words landed
  transcribing --> missing: no words — timeout, a reported inference failure, or a run that never started
  missing --> transcribing: Try again — the same recording, never a second one
  transcribing --> [*]: Remove recording (the wait is cancelled)
  heard --> [*]: Remove recording
  missing --> [*]: Remove recording
```

</details>

Saving does not look at that state. `_handleSave` creates the check-in with
the note, then `RelationshipRepository.attachEntriesToCheckIn` links every
take in the order it was made and touches the check-in once; a link that
fails is logged and the others go on, since a "save failed" would be
answered with a duplicate check-in. Words still on their way land on the
recording after the sheet has closed: the service's run is not the sheet's,
and once the words are read back it touches the check-in holding them
(`touchCheckInsHolding`), so the briefing catches up.

The recorder is [`CheckInInlineRecorder`](../../lib/features/relationships/ui/widgets/check_in_inline_recorder.dart)
— the speech feature's shared
[`InlineRecorder`](../../lib/features/speech/ui/widgets/recording/inline_recorder.dart),
which a goal's check-in sheet uses too, with its failures mapped onto the
composer's `CheckInSpeechFailureKind` —
embedded in the field (and in the check-in page's action bar) rather than
pushed as a sheet, and it wears the anatomy of the recording strip's tray
— the recorder a task's microphone opens — from
[`recording_controls.dart`](../../lib/features/speech/ui/widgets/recording/recording_controls.dart):
the level line, the transport row (`RecordingTransportControls`: discard ✕
asking in this surface's words, pause ⏸ / resume ▶, and the red Stop pill
carrying the running time, read to assistive technology in words) — and no
footer, where the tray keeps its one option. Every control is inert — no
tap — before `record` has landed, after a refused start, and while a stop
or a discard is in flight. A Capture-shaped recorder — the Daily OS orb
doubling as Stop over Discard · Pause in words — read as a second app's
recorder beside the tray. The stage runs no ticker of its own — its level
line repaints only when the recorder reports a sample — so a test with a
mounted recorder settles. It drives the app-wide
`AudioRecorderController` the way the recording strip does — `record` on
mount with the person as `linkedId` and `transcriptionHandledByCaller`,
`stop` handing back the entry id and the length the clock stood at — and
hides the recording strip while it is up
(`setInlineHostVisible(visible: true)`). Being dismissed with the sheet does
not stop the recording: the composer's sheet hands the take to the strip
once it has closed, and the user can stop it from there, the audio landing in the journal linked to the
person without a transcript. Reopening the composer while that take is
still running **adopts** it — the recorder attaches without calling
`record()`, which on a running recorder toggles it *off* — and a take
running for anyone else is refused with the *recorder busy* card, because
stopping it here would save someone else's audio wordless.

The recorder's typed refusal (`AudioRecordingFailure`) maps onto the
composer's own vocabulary, `CheckInSpeechFailure.fromRecorder`: a denied
microphone is the error card with *Open settings* (through
`checkInSettingsOpenerProvider`, which reads the speech feature's
`appSettingsOpenerProvider`, the seam over `openAppSettings`) and
*Dismiss*; a failed start is the same card with *Try again*. Preparation
reads have a 15-second deadline and land in the same failed phase as
everything else.

A take's first line names the route while its words are on their way —
`Whisper large v3 · via Groq` — from `CheckInTranscriptionService.route()`,
model and provider names only, resolved after the wait has started so a
slow read never holds the transcript.
Spoken check-ins transcribe through the
[transcription profile](ai/profile-resolution.md#the-transcription-profile)
for the person: `CheckInTranscriptionService` reads the person's
`categoryId` and asks `ProfileAutomationResolver.resolveTranscriptionProfile`
with the person as the subject, which takes the person's agent profile, else
their own `profileId`, else the category's profile, else the device's
Settings default — whichever first owns a transcription slot, the same rule
a goal's check-ins follow. The transcription model and provider must both
resolve. There is no provider ranking, model discovery, or fallback on
failure. A person whose category cannot be read is treated as filed under no
category, so the remaining tiers still transcribe. Preflight refuses
recording when no profile can transcribe. `canTranscribe` takes the
person's id for that reason. A take's line in the composer gives its length
and nothing else: the model and provider that make its words are never named
beside a recording.

Dictation into the person's agent chat follows the same rule:
`RelationshipChatPane` hands `AgentChatView` the person's
`subjectDictationProvider` route and its dictionary correction, so a spoken
chat message never reaches `AudioTranscriptionService.discoverTarget`, whose
ranking used to pick the seeded Melious Whisper.

![Voice check-ins (plan v2 phase 6)](diagrams/relationships-16.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
  participant Sheet as CheckInCaptureForm
  participant Inline as CheckInInlineRecorder
  participant Rec as AudioRecorderController
  participant Svc as CheckInTranscriptionService
  participant Profile as ProfileAutomationResolver
  participant Runner as SkillInferenceRunner
  Sheet->>Svc: canTranscribe(person)
  Svc->>Profile: resolveTranscriptionProfile(person, person's category)
  Profile-->>Svc: agent, own, category or Settings default profile, or null
  Svc-->>Sheet: transcription slot available
  Sheet->>Inline: mounted in place of the text
  Inline->>Rec: record(linkedId: person, transcriptionHandledByCaller: true)
  Rec-->>Inline: stop() saves audio without automation
  Inline-->>Sheet: audio entry id, length
  Sheet->>Svc: transcribe(audioEntryId)
  Svc->>Profile: resolveTranscriptionProfile(person, person's category)
  Svc->>Runner: runTranscription(resolved profile, explicit skill)
  Runner-->>Svc: returns after the correction, or onError ends the wait
  Svc->>Svc: read the recording's text back
  Svc-->>Sheet: corrected transcript or null
  Sheet->>Sheet: the take is heard, or missing
```

</details>

`transcriptionHandledByCaller` belongs to the recording, survives dismissal of
its sheet, and resets on stop/cancel. It suppresses the recorder's automatic
trigger without changing the shared speech-recognition preference. The service
owns the single explicit transcription request and passes no automated skill
assignment or linked task id, so it cannot start an automatic summary skill.
Ordinary audio keeps its existing automation policy. A new recording also
clears the previous category when its category is null.

`transcribe` answers from its own finished run, not from the first text that
lands: a speech-to-text transcript writes its words at once and stores the
corrections proposed for them after the summary call
([ADR 0168](../../docs/adr/0168-a-stopped-recording-shows-its-words-at-once.md)),
so the take's row can ask about them from the start. A check-in sorts and
keeps the words as heard; the row on its timeline asks about each correction,
and `correctionsSettled` marks the check-in changed after the last answer and
summarizes the recording when no other run does. Once `runTranscription`
returns it reads the recording's text back. The wait ends on those words, on a
run that left none, missing configuration, inference failure, cancellation, or
the five-minute `checkInTranscriptTimeout`.

`watch` — for a take whose request is already running — cannot see that run
end. It subscribes to `UpdateNotifications.updateStream` before its first read
and re-reads the audio entry on notifications carrying its id, so it answers
with the first words that land; blank text means no transcript yet, and
database or notification failure and stream closure end it too. Disposing the
form cancels either wait.

`SkillInferenceRunner` catches provider failures and reports them through its
`onError` callback and inference error controller. The callback ends the wait
promptly; the form also observes `inferenceErrorControllerProvider` with
`fireImmediately: true` to show the provider's error detail, including one
published before the listener was installed. The form keeps one wait and one
error watch per take, keyed by the audio entry id. A thrown resolution error
is also caught and ends the wait. No failure retries with another model or
provider.

Four invariants hold regardless of what comes back:

* **Nothing auto-saves.** A take is shown under the note; the check-in
  exists only once the user presses save. This is the same rule that keeps
  `CheckInSentiment` user-set (ADR 0038).
* **Speaking never touches typing.** The words are the take's, never merged
  into the note, so nothing typed is ever replaced and the agent reads each
  word once.
* **Save never waits for words.** `checkInSaveBlockOf` holds Save only for
  the recorder at work, an empty composer (no words and no take) or a save
  in flight. A transcript that is slow, or never comes, cannot cost the
  check-in.
* **Words fill only the facts nobody chose.** See below.

## Words that fill the facts

When a take's words land while the composer is open, `_fillFromDictation`
hands the facts to
[`fillCheckInContextFromTakes`](../../lib/features/relationships/model/check_in_dictation_fill.dart),
a pure function that reads every take that has words, oldest first, for the
check-in's start,
length and channel — each field taking the newest take that names it, so a
correction in a later take wins whichever transcript arrives first — and sets
each one into its row — *Type* · *Started* · *Duration* — unless that fact is
*held*.
Nothing is read from the typed note, and sentiment is never filled (ADR
0038).

The reading is
[`extractCheckInDictationFacts`](../../lib/features/relationships/model/check_in_dictation_facts.dart):
rule-based and on the device — no model is asked, so nothing leaves the
device for it. Each language is a lexicon
([English](../../lib/features/relationships/model/check_in_dictation_lexicon_en.dart),
[German](../../lib/features/relationships/model/check_in_dictation_lexicon_de.dart)).
The transcript carries no usable language tag (`AudioTranscript.detectedLanguage`
is always `-`), so every lexicon reads every take, and a field two lexicons
answer differently is left alone. Dictation in another language fills
nothing. What each field needs:

| Field | Filled from | Left alone |
|---|---|---|
| Started | a clock time — "at 3 pm", "um 15 Uhr", "half past two", "from 2 to 3" — placed by a day word ("yesterday at noon"), otherwise on its most recent past occurrence | a part of the day or a day alone ("this morning", "yesterday"); a time still to come; two different times |
| Duration | a number and a unit — "45 minutes", "an hour and a half", "eine halbe Stunde" — or, with none, a clock range | a when rather than a how long ("ten minutes ago", "in an hour", "20 minutes late"); anything under two minutes or over twelve hours; two different lengths |
| Type | a past-tense channel phrase — "met up", "called", "on the phone", "video call", "over Zoom" | a plan ("I should call her"); in person and a call in one take. A call that was also on video is a video call |

An unmarked hour reads as the hours people keep: 1–7 in the afternoon or
evening, 8–12 as said, unless the part of the day or a 24-hour form ("08:30",
"15 Uhr") says otherwise.

![Words that fill the facts](diagrams/relationships-17.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Dictated"]}
  [*] --> Free: composer opens
  [*] --> Held: opened on a call placed from this page
  Free --> Dictated: a take's words name the field
  Dictated --> Dictated: a later take names it again
  Free --> Held: the user picks it
  Dictated --> Held: the user picks it
```

</details>

A fact is held once the user picks it through its picker. A composer opened
on a call or message placed from the person's page starts with the values
`showCheckInForInteraction` handed in held: the start, the elapsed time, and
the channel that came with that start — each measured, so each held only when
it was handed in. A type the composer merely started from — how the two of you
last connected, handed in without a start — is not held. While any row holds a dictated value, a caption
over the facts says so (`checkInSourceDictation`), as the post-call strip
does for a call. Words that land after the composer closed fill nothing: the
check-in was saved with the values the user had when they pressed Save.

Name accuracy comes from **proposed corrections**, because the route
most people use cannot be biased: Melious' Whisper endpoints accept a
vocabulary `prompt` and ignore it (see
[speech dictionaries](ai/provider-routing.md#speech-dictionaries)).
`CheckInTranscriptionService.transcribe` takes the person's id and, while the
profile resolves, builds their known terms with
[`relationshipKnownTerms`](../../lib/features/relationships/model/relationship_speech_terms.dart):
the name, the nickname, the person's own `knownTerms` ("Names that come up" in
the form), then the names and nicknames of the other people in the same
category. Another person marked private contributes nothing, because the
terms leave the device with the recording; the subject always does. The
runner puts these ahead of the speech dictionary terms that reach the
recording (by the audio entry's category, which the recording inherits from
the person; see [speech dictionary](speech/dictionary.md)) and
proposes corrections against both — by sound and spelling, and,
on a speech-to-text engine, in the post-processing that follows every such
transcription, framed by the person and their relationship briefing
([execution paths](ai/execution-paths.md#audio-summaries)). Each waits for the
user ([the life of a correction](speech/dictionary.md#the-life-of-a-correction)).
That step also summarizes the recording, and the names it proposes are never
learned into the dictionary. A failed read of the terms costs the proposals,
never the transcript.
# Reaching a user who has not opened the app (plan v2 phase 8)

A banner needs the app running. The case a check-in reminder exists for is the
opposite one — five weeks of not opening Lotti — so the OS has to be holding
the alarm before the app closes.

That makes the reminder a **projection of Phase A's verdict, not a second
producer**. Phase A already derives the cadence on the daily tick, on every
check-in write and on every relationship save; a separate event-driven service
(what ADR 0039 Decision 3 originally proposed) would have been a second source
of truth for "when is this person due", free to disagree with the banner and
the briefing. `RelationshipReminderSink` is the seam — Phase A's alias for the
shared `NotificationEpisodeSink` contract, bound to its own subject and
derivation and declared in Phase A's own file so the dependency runs one way:
the service imports Phase A, and Phase A never learns that
`features/notifications` exists. The service itself is a
`NotificationEpisodeProducer` supplying only the check-in specifics — the
kind, the due day as episode key, the reminder hour, the copy — and the
choreography below is the
[producer contract's](notifications.md#producers-share-one-episode-contract).
Phase B touches the reminder in one way only: once its transaction has
committed a banner, `AgentAlertCopy` may re-word the armed reminder with that
banner's brief, if the user allows it — never arm or retract one
([ADR 0074](../../docs/adr/0074-agent-worded-alerts-restate-an-armed-episode.md),
[the notifications concept](notifications.md#the-agent-may-re-word-an-armed-alert)).

![Reaching a user who has not opened the app (plan v2 phase 8)](diagrams/relationships-18.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["ARM"]}
  A[RelationshipAgentPhaseA] --> E{eligible?}
  E -->|"no — unimportant, dormant,<br/>archived, deleted, unresolvable"| C["clearFor(relationshipId)<br/>retract every open reminder"]
  E -->|yes| TX["agent transaction:<br/>sweep · register · escalation"]
  TX --> NUDGE["ScheduledWakeManager.requestCheck<br/>AFTER the commit"]
  TX --> ARM["arm(subject, derivation)<br/>AFTER the commit"]
  ARM --> ID["id = uuid5(kind, relationshipId, dueDayKey)"]
  ID --> EX{"row for this episode<br/>already exists?"}
  EX -->|yes| NOOP["no write — the daily tick stays €0,<br/>and a dismissal is never resurrected"]
  EX -->|no| PAST{"due day still ahead?"}
  PAST -->|"no — already lapsed"| RET
  PAST -->|yes| ROW["durable inbox row,<br/>scheduledFor = due day 09:00 local"]
  ROW --> OS["NotificationScheduler → zonedSchedule"]
  ROW --> RET["retract superseded episodes<br/>(the old due day means nothing now)"]
```

</details>

**The wake-manager nudge also waits for the commit.** `requestCheck` starts a
scan pass that runs un-awaited across many agent-database queries. Drift routes
a query to the transaction executor of the zone it is issued in, so a nudge
fired from inside the transaction closure hands the pass a transaction that has
closed by the time its later queries run — every before-scan maintenance hook
then fails with drift's "used after being closed" `StateError` in one burst.
Phase A therefore records whether an escalation was armed and nudges after
`runInTransaction` returns; the manager additionally runs every pass in the
zone it was started in (see [agents overview](agents/overview.md)).

**A due day already behind us earns no alarm.** `NotificationScheduler.schedule`
routes a past `scheduledFor` to `showNotificationNow`, so arming a lapsed
person would fire an OS banner on the spot — and the tick that first evaluates
a set of overdue people would fire one *per person*, duplicating the in-app
nudges that same tick raises. The banner channel already covers a device the
user is holding; this channel exists for the device they are not. The
retraction still runs on that path: whether or not an episode earns an alarm,
the ones it superseded must stop being armed.

Four properties carry the design:

- **The arm happens after the transaction commits, deliberately.** The row
  lives in `notifications.sqlite` behind its own vector-clock scope and outbox
  enqueue; running it inside the agent database's transaction zone would buffer
  a notification's sync messages against the commit of an unrelated store.
- **Identity is per episode, not per person.** The three lifecycle marks are
  monotonic and cannot be cleared, so one row per person would let an August
  dismissal permanently silence September. A check-in moves the due day, which
  mints a new episode and retracts the old one — which is also what cancels its
  OS alarm.
- **An existing episode is left exactly alone.** The producer runs on every
  tick; a plain upsert would bump `updatedAt`, enqueue an outbox message and
  re-notify listeners each time, and would resurrect a row the user dismissed.
  Everything derived from the episode key is already pinned by it, so an
  existing row is correct by construction — only the person's display name
  could drift mid-episode, and the next episode picks that up.
- **The sink never throws.** By the time it runs, the wake's real work — the
  cadence register — has already committed. Letting a notification-store
  failure escape would fail a wake that succeeded and schedule a retry of it,
  to fix an alarm the next daily tick re-derives anyway.

**Nothing fires the day before.** The cadence lapses on the due day — the
newest contact's calendar day plus the cadence — so a weekly person called on
a Monday is due the next Monday, and a daily one the day after the call. On the
day before, the register says `ok`, no escalation arms and no banner may
speak; the OS reminder was armed for the due day's 09:00 when the check-in
landed, and that same alarm is the one that fires — the episode key is the due
day, so a later tick never arms a second. A check-in the evening before the due
day mints the next episode and retracts this one as soon as Phase A runs for
it, which the check-in's own signal triggers. The Phase A tests pin this
boundary for a daily, a weekly and a monthly cadence.

**One reminder per episode means an ignored person is reminded once.** The
episode key is the due day, and the due day only moves when a check-in lands —
so if the user never checks in, no second reminder is ever armed for that
person. That is the same anti-nag ceiling the banner escalation has, applied to
the OS channel, and it is deliberate: a reminder that repeats until obeyed is
the thing that trains people to switch reminders off. It is worth stating
because "reminder" reads as recurring, and the next person to touch this will
assume it is. Making it recur would mean rolling the episode key forward on
elapsed cadences rather than on check-ins.

The due day is a DST-safe *day key* (UTC midnight standing for a local calendar
day), not an instant, so the reminder hour is rebuilt from its calendar
components — reading it as an instant would fire the reminder at the user's UTC
offset instead of in their morning.

Withdrawing consent reaches the OS: un-marking `important`, going dormant or
archived, or a relationship that no longer resolves all retract the pending
rows on the next tick. Deletion cannot wait for that tick — destroying the
agent is what stops the ticks — so `RelationshipDetailsPage` fires the reminder
leg of the cascade directly, beside the agent leg.

Everything about how those rows then reach the OS — the Android story, startup
re-arming, why a reminder stays out of the bell until its due day, and why its
copy is baked at write time — is in [notifications](notifications.md).

# Privacy

Relationship data is the most sensitive class the app holds, because it
describes **third parties who never consented to being in it** (ADR 0037). It
stays on-device and syncs only through the user's own end-to-end encrypted
Matrix rooms.

`ContactChannel` values and `contactRefs` are **excluded from AI context**
(ADR 0041 §5) — they are plain snapshot data, entered manually on every platform
or copied from an OS contact, and no inference path reads them. `CheckInSentiment`
is likewise **user-set and never AI-filled** (ADR 0038); the executive briefing
grounds its health band in those explicit values first and treats prose as
secondary evidence.

The channel exclusion extends to logs: `UrlLauncherContactLauncher` reports a
failed quick action by **scheme only**, never the URI, because the URI *is*
the phone number.

# Contacts, quick actions and the post-call loop

Phase 7 (ADR 0041), Android and iOS only. Three invariants carry it:

- **One plugin boundary.** `contact_import_mapper.dart` is the only file that
  knows `flutter_contacts` types; everything above it works in
  `ImportedContact`, a plain record. That is what lets the import screen, the
  link action and their tests run in the pure-Dart VM. The mapper is also
  where a phone label becomes a channel *type*: mobile/iPhone/Apple Watch/MMS
  become `mobile` (call + message), everything else `phone` (call only), so a
  message composer is never opened onto a landline or a fax machine.
- **Copying is a union, never a replacement.** `mergeContactChannels` compares
  on type plus a punctuation- and case-stripped value, so `+1 (555) 010-9999`
  does not land beside `+15550109999`. A hand-typed handle the address book
  does not hold survives a re-link, and the person's `title` is never touched —
  someone renamed to "Mum" stays "Mum".
- **The two read paths differ in reach, and the wording has to.** "Link
  contact" calls `pickSingle()`, an OS picker that hands back exactly the one
  contact the user chose. The multi-select import calls `readAll()` — the
  whole address book, loaded into the app to render the selection list, with
  only the selected people persisted. Both are gated behind the runtime
  permission and neither reads in the background, but user-facing copy must
  say "reads your address book while the import screen is open" rather than
  "reads only the contacts you choose", which is true of the picker alone.
- **`contactRefs` are per-device.** The same person carries a different id in
  each address book — even on two phones running the same OS — so a ref
  written on one device reads as *unlinked* everywhere else rather than
  resolving to a stranger. The key is the platform plus this device's sync
  host id (`contactRefKeyForHost`), resolved via `contactRefKeyProvider`;
  the link action, the import and `refreshFromContact` all go through it,
  and a device whose host id is not yet provisioned stores no ref at all.

**The import screen is pushed above the shell, not into the tab.** It docks
its Import action in a `bottomNavigationBar`, and the mobile shell paints the
nav pill *over* each tab's page stack — so a plain `Navigator.of(context)`
push would leave the screen's primary action sitting behind the pill.
`bottomNavSafeNavigatorOf` is the existing seam for that (it returns the root
navigator on mobile and the nested one on desktop, where a sidebar drives
navigation and these pages overlay only their panel).

The post-call loop is a resume heuristic, not telephony (ADR 0041 D4). A
launched quick action writes one marker to `settings.sqlite` — **device-local
by construction**, since a call placed on a phone is not something the desktop
should prompt about, and the marker describes a device's behavior rather than
anything about the person. Exactly one marker is kept (most recent departure
wins) and it expires after `pendingInteractionTtl`, so a call from yesterday
does not greet the user the next morning. `PostInteractionPrompt` re-resolves
the person through the repository rather than trusting the marker: a person
deleted, or hidden while private entries are off, produces no prompt, because
naming them would leak that they exist. It only offers the marker of the
person whose page it is on. The offer asks rather than asserts — the marker
proves the dialer or the mail app opened, not that anyone answered — and names
its evidence under the question (`Did you reach Pip?` · `started 12:33 · about
11 min`). It is a section card in the page's grammar, and its *Yes, log it*
is its primary: the minute after a call is what the card exists for, so the
answer opens the composer already recording. The
minutes it quotes travel into the capture sheet as `prefilledDuration` and
are persisted as the check-in's end time (`dateTo − dateFrom`, no schema
change), so the log's row shows the duration the offer promised; editing a
check-in keeps its length when the start time moves.

Both doors into the composer — the offer's answer and the *+ Add* menu's
check-in — go through `openCheckInForPerson`, which claims the marker with
`PendingInteractionClaims.claimFor` (exclusive: two taps landing together get
one marker between them) and opens the composer describing the call, so it is
logged as that call whichever control the user reaches for. The elapsed
minutes are read before the claim, so clearing the marker cannot move them off
what the offer quoted. A composer closed without saving hands the claim back
(`release`, which writes the marker as it was, original start included), so a
stray swipe on a prefilled sheet does not lose the call; the offer returns
until it is logged, dismissed or expired. The offer
listens to the claim count and re-reads, which is how it stops asking (the
store is plain settings, with nothing to listen to). A marker about someone
else is neither used nor cleared. With no marker the composer starts from the
latest check-in's interaction type rather than always *In person*. Declining
is a quiet *Not this time*, an answer to the question asked; it clears the
marker for good. A composer opened speaking onto a recorder that will not
start (busy with another take) holds nothing, and closes without asking.

![Contacts, quick actions and the post-call loop](diagrams/relationships-19.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Capturing"]}
  [*] --> NoMarker
  NoMarker --> Pending: quick action launched
  Pending --> Pending: another action (replaces)
  Pending --> NoMarker: expired on read (TTL)
  Pending --> NoMarker: unreadable on read (cleared)
  Pending --> NoMarker: declined
  Pending --> Capturing: claimed by the offer or + Add (same person)
  Capturing --> NoMarker: saved
  Capturing --> Pending: closed without saving (released as it was)
```

</details>

Two traps this code exists around, both found by test rather than review:
a provider written from `initState` (Riverpod rejects writes during build —
the import load is deferred a frame), and a `fullWidth` `DesignSystemButton`
in a `bottomNavigationBar`, whose content `Center` has no height factor and
silently fills loose constraints, collapsing the list above it. A `Row` is
not enough — its cross-axis constraints are merely loose; a vertical `Flex`
passes unbounded main-axis constraints, under which the same `Center`
shrink-wraps.

## Speak your mind

A long press on a People row opens *Speak about Pip*
([person_capture_sheet.dart](../../lib/features/relationships/ui/widgets/person_capture_sheet.dart))
recording, and the person page's bar opens it on a take the bar already
saved, past the recorder (`recordedAudioId`). Recording, it is the recorder
and nothing else — no hint, and no model or provider name:
where the words are sorted is the person's AI profile, shown in its
settings. While the take is listened back and sorted the sheet shows the
app's AI-running bars (`AiThinkingShaderPresence`) over the one line saying
which, not a spinner. The capture is driven by a pure machine,
`personCaptureNext` in
[person_capture_flow.dart](../../lib/features/relationships/model/person_capture_flow.dart),
table-tested like `CheckInSpeechPhase`:

![Speak your mind](diagrams/relationships-20.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Review"]}
  [*] --> Recording: a long press on a People row, or a take the bar saved
  Recording --> Discarded: Discard (confirmed)
  Discarded --> [*]
  Recording --> Transcribing: saved, and something can transcribe
  Recording --> VoiceNote: saved, nothing can transcribe
  Transcribing --> Sorting: words arrive
  Transcribing --> VoiceNote: no words, or none in time
  Sorting --> Review: items to file
  Sorting --> VoiceNote: no model, a failed sort, or nothing to file
  Review --> Review: an item set aside, edited, or not filed
  Review --> Filed: every accepted item filed
  Review --> VoiceNote: Keep as a voice note
  VoiceNote --> Sorting: Sort this on its timeline row
  Filed --> [*]
  VoiceNote --> [*]
```

</details>

- **Saved means kept.** The moment the recorder stops, the audio is a voice
  note on the person's timeline (`addToTimeline`, a `RelationshipLink`), so a
  closed sheet, a crash or a failed step always leaves it there; every later
  phase only offers to file it as something more specific. A recording the
  timeline will not take stops the capture there, saying it is in the
  journal: sorting and filing what the person's page would never show helps
  no one.
- **Words.** `CheckInTranscriptionService` transcribes it, and
  corrections of the person's names are proposed on its row. The transcript becomes the voice note's own words
  (`entryText`).
- **Its line on the timeline.** A voice note's row
  ([`FoldedWords`](../../lib/widgets/transcript/folded_words.dart))
  leads with the recording's newest audio summary (`audioSummaryOneLiner`),
  else the first three lines of the transcript, and opens to the whole
  transcript in place with *Show more*. A recording with no words yet says
  where they are through the shared `RecordingTranscript` — *Transcribing…*
  inside `kTranscriptGrace` of its start, *Not transcribed* after, the row
  waking itself at that deadline (`TranscriptGraceRebuild`) — so a recording
  whose transcription failed last week no longer claims to be transcribing.
  A check-in's row folds the same way, and its newest recording governs it
  (`checkInSummaryOf`, `newestRecordingOf`): the row plays that recording,
  leads with its summary and words (after the check-in's own text), and
  while it has none shows its status and *Retry* under whatever words the
  check-in has — an older recording's words never stand in for it. A spoken check-in's recording gets that
  summary when its words land: the composer and the check-in page ask
  `CheckInTranscriptionService.transcribe(summarize: true)`, which hands the
  words to `PersonRecordingSummarizer`
  ([person_recording_summarizer.dart](../../lib/features/relationships/service/person_recording_summarizer.dart))
  — one forced `summarize_person_recording` call on the person's briefing
  route, saved with `saveRecordingSummary`; the call names the recording's
  [best moment](speech/best-moment.md) too. Only for a person with an active
  relationship agent (`usableRelationshipAgent`): that agent's route already
  reads every check-in about them, and the fallback chain a person without
  one would resolve to never has. One two-minute deadline covers the call and
  its retry, and a failing summary is logged apart from the transcript, whose
  wait it never cancels. It skips words short enough to be their own summary
  and a recording that already has one (a speech-to-text engine's
  post-processing writes one). Typed check-ins are never summarized (product
  owner, 2026-10-17); a capture asks for none, since its sort writes the
  line. The sort writes that summary: the
  tool's `oneLiner`, saved as an ordinary audio-summary response linked from
  the recording (`saveRecordingSummary`) before the review opens, so it
  stands whatever the review does — and costs no second model call.
- **Sort.** `PersonCaptureSorter`
  ([person_capture_sorter.dart](../../lib/features/relationships/service/person_capture_sorter.dart))
  makes one forced call to the `sort_person_capture` tool
  ([person_capture_sort_tool.dart](../../lib/features/relationships/service/person_capture_sort_tool.dart)),
  on the thinking slot of the route the briefing names
  (`resolveRelationshipAgentModel`), with one retry that says what was wrong
  and a two-minute bound per call. The prompt carries the time with its
  weekday and zone, the person's names and the words, each inside its own
  tag (`<person_name>`, `<capture>`) so nothing spoken can pass for the
  prompt's own — never a contact channel. The tool has no field for how a conversation felt: sentiment stays
  the user's (ADR 0038).
- **Checked items.** At most three: `checkIn` (kind, start, length, topics,
  what to bring up and avoid, a summary), `note`, `meeting` (title, start,
  length) and `task` (title, due day). Every date is local time, round-tripped
  (`parsePersonCaptureLocalTime`, `parsePersonCaptureDay`), so 30 February is
  refused rather than moved. A field that fails its check drops; an item
  without the words it is about drops; an unreadable call is retried.
- **Review.** *Here's what I heard*: the words in two quiet lines, then one
  card per item ([person_capture_review.dart](../../lib/features/relationships/ui/widgets/person_capture_review.dart)).
  Its words lead; its facts are the composer's tags and open the composer's
  and the meeting sheet's pickers. Every item is accepted until set aside, and
  nothing is ever filed without the user's Save.
- **File.** `PersonCaptureFiler`
  ([person_capture_filer.dart](../../lib/features/relationships/service/person_capture_filer.dart))
  files check-ins first, since they decide where the recording lives:
  - a check-in holds the recording (`attachEntriesToCheckIn`), and the voice
    note leaves the timeline (`removeFromTimeline`), so the timeline shows it
    once;
  - the first note is the voice note itself while the recording is on the
    timeline; a second note, or any note once a check-in took the recording,
    is written as a note of its own. Where the recording lives is read from
    the timeline (`isOnTimeline`), not remembered, so a retry decides the same
    way;
  - a meeting is planned (`createMeeting`), an untimed one in the meeting
    sheet's default slot; a task is written through the shared `createTask`
    and linked to the person; both also link to the recording.
  Each item is filed on its own. One that could not be written is handed
  back and stays in review, said so. Once written, an item is filed whatever
  happens to the links after it — attaching the recording, a task's person
  link — since a retry would write it twice; those misses are logged.
- **Sort this.** A voice note on the timeline with words carries *Sort this*,
  which opens the same sheet straight on sorting those words.
- **Cut short.** The words, the sort and the review live only in the sheet,
  so a capture the app was closed on — or the sheet swiped away — before an
  ending stayed a plain voice note, and no check-in was offered for it again.
  The sheet now marks the voice note as it lands on the timeline
  ([`UnsortedCaptures`](../../lib/features/relationships/state/unsorted_capture_providers.dart),
  `{audioId: personId}` in `settings.sqlite`, device-local like the post-call
  marker) and clears the mark on an ending the user saw: filed, *Keep as a
  voice note*, nothing to file, nothing to transcribe or sort with — and as
  soon as any item is filed, since a re-sort of the whole recording would
  file it twice (what is left stays in the open review). Words that never
  came and a failed sort keep it, since both may yet work. A mark changes
  only once settings stored it, so a failed write leaves the offer to
  answer again. While
  marked, and once the voice note has words, the person's page shows
  [`UnsortedCaptureOffer`](../../lib/features/relationships/ui/widgets/unsorted_capture_offer.dart)
  under the post-call offer — *Sort this* reopens the sheet on sorting, *Keep
  as a voice note* drops the mark. A recording killed before its words stays
  on the row's *Retry*; the offer appears when they land.

The post-call offer keeps the composer: it knows the call it is about, its
kind and its minutes, and a sort would only guess them.

# Related

* [JournalEntity](../domain/journal-entity.md) - the union both variants join, and the `subtype` denormalization pattern.
* [Entry links](../domain/entry-links.md) - the `RelationshipLink` variant and why one type can span two endpoint kinds.
* [Projects](projects.md) - the feature this one mirrors in status shape, flag gating and tab structure.
* [Persistence](../architecture/persistence.md) - how `updateDbEntity` writes, notifies and enqueues sync.
