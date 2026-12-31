# Knowledge Bundle Update Log

## 2026-12-31
* **Update**: [Goal agents](features/goals.md) and
  [Recording UI](features/speech/recording-ui.md) — a goal that is about checking in has
  one panel for it: a take is recorded for a chosen day and counts once it is confirmed
  (ADR 0251).
* **Update**: [Social import](features/social_import.md) and
  [Device location](architecture/device-location.md) — imported posts get their town from
  the downloaded files too; the list in the app is gone.
* **Update**: [Goals](features/goals.md) and
  [Daily OS UI surfaces](features/daily_os_next/ui-surfaces.md) — *Go through today* is
  called *Go through goals*.
* **Update**: [Device location](architecture/device-location.md) and
  [Persistence](architecture/persistence.md) — every entry with coordinates gets its town,
  region and country on each device, from files downloaded once (ADR 0249).
* **Update**: [Daily OS UI surfaces](features/daily_os_next/ui-surfaces.md) — the week
  strip follows the finger, the tabs fill a phone's row, the count and the switch head
  the lists, finished items fold last, and the written briefing holds only what the lists
  cannot say (ADR 0248).
* **Update**: [Navigation](architecture/navigation.md),
  [Events](features/events.md) and
  [Daily OS UI surfaces](features/daily_os_next/ui-surfaces.md) — back from a task
  returns to the tab it was opened from, as from an event, a task in the written
  briefing is one row that opens it, and the Agenda shows each task's own one-liner
  (ADR 0247). On a phone a row's time stands above its words.

## 2026-12-30
* **Update**: [Daily OS UI surfaces](features/daily_os_next/ui-surfaces.md) — the written
  briefing covers tasks and goals, unfolds in the Agenda's first card and is stored with
  the day (ADR 0241).
* **Update**: [Daily OS UI surfaces](features/daily_os_next/ui-surfaces.md),
  [Capture and planning](features/daily_os_next/capture-and-planning.md) and
  [Events](features/events.md) — a planned block can hold an event, which the planner
  leaves on its block and the Agenda lists once (ADR 0239).

## 2026-12-29
* **Update**: [Social import](features/social_import.md) — Spotify's listening history
  becomes entries, one per play, with a page of its own (ADR 0234).
* **Update**: [Browse and linking](features/journal/browse-and-linking.md) — quiet entry
  types stay out of the Logbook until they are chosen.
* **Update**: [Scoped query conversations](features/agents/query-chat.md) — a task's
  chat is part of the task: the agent's log and every document written read it. The chat
  asks what is unclear with replies to tap, and is on by default (ADR 0237).

## 2026-12-28
* **Update**: [Daily OS UI surfaces](features/daily_os_next/ui-surfaces.md) — the Map tab
  leaves rough places out on a day that has precise ones, with a switch in the settings.

## 2026-12-27
* **Update**: [Typed relationships](features/tasks/relationships.md) — one sheet creates
  or finds a linked task, a link is changed or removed in the same list of relations, and
  a task that is linked already stays in the sheet and says how.
* **Creation**: [Videos](features/journal/videos.md) — a video is an entry of its own:
  import, the preview picture each device makes, the player, sync and purge (ADR 0229).
* **Creation**: [Social import](features/social_import.md) — how a Facebook export becomes
  entries, what makes a second import harmless, and why no AI reads them (ADR 0230).

## 2026-12-26
* **Update**: [Events](features/events.md) — the overview filters by status and by a
  missing final report, the map shows all places when none is from during the event, and
  an event can be completed without a report (ADR 0228).
* **Update**: [Time tunnel](features/time_tunnel.md) — the flight from memory to memory is
  the only way through it. Travel by depth and the ride are left to the year in space.
* **Update**: [Task documents](features/documents.md) — a document's row always says when
  it was created and what it holds, and has no controls of its own.
* **Update**: [Recording UI](features/speech/recording-ui.md) — the action bar knows it
  is on screen from the tree rather than the URL, and the floating tray is gone: discard
  is on the strip and the sidebar's card, and a failure is said in a dialog or a toast.

## 2026-12-25
* **Update**: [Time tunnel](features/time_tunnel.md) — a map beside the flight shows
  where each memory was, and the traveller on the way between them. The app draws it from
  OpenStreetMap's vector tiles, and from its own coastlines where there are none.
* **Update**: [Events](features/events.md) — a report is made of what the user says
  about the event, about as long as that, and changed by what they say of it; nothing
  else that was recorded goes in, and no photo (ADR 0221).
* **Update**: [Time tunnel](features/time_tunnel.md) — a biographer asks about a month
  and makes a short chapter of what the user says; it counts once they confirm it
  (ADR 0223).

## 2026-12-24
* **Update**: [Time tunnel](features/time_tunnel.md) — behind a flag, travel goes from
  memory to memory, through all years, and at speed only the strongest come up
  close. At rest one large card holds the memory, with what came before and after
  around it (ADR 0220).
* **Update**: [Events](features/events.md) — an event belongs to a project without
  a task in between (ADR 0219). The [time tunnel](features/time_tunnel.md) hangs it
  on that project, and [the project's agent](features/agents/project-and-event-agents.md)
  tells it in the closing paragraph.
* **Update**: [Events](features/events.md) and
  [Daily OS UI surfaces](features/daily_os_next/ui-surfaces.md) — closing its report is
  what completes an event, and the Agenda lists the day's events with their status
  (ADR 0218).
* **Update**: [Shared widgets](architecture/shared-widgets.md) — how a map in a
  scrolling page is moved with a mouse, a trackpad and fingers.
* **Update**: [Events](features/events.md) — the report: the user's own account of
  an event, drafted from what was recorded with a source for every sentence, and
  confirmed and closed by them (ADR 0217). [Task documents](features/documents.md) —
  an event holds one too, and the history says what each version changed.
  [Time tunnel](features/time_tunnel.md) — the closed report on an event's card, and
  a tunnel of its own for every event.

## 2026-12-23
* **Update**: [Time tunnel](features/time_tunnel.md) — it goes back to the first
  entry, a year at a time, with scales of its own for each, and a switch shows
  the memories that are kept quiet (ADR 0214).
* **Update**: [Project and event agents](features/agents/project-and-event-agents.md)
  — an event and a finished project are told in one paragraph, the episode,
  which the [time tunnel](features/time_tunnel.md) shows (ADR 0213).
* **Update**: [Time tunnel](features/time_tunnel.md) and
  [Nudges](features/nudges.md) — a month that is over says so once in the banner
  dock, and leads to its last day in the tunnel (ADR 0212).
* **Update**: [Events](features/events.md) — a map of where the event was, by
  default only from what was recorded while it ran.
  [Shared widgets](architecture/shared-widgets.md) — the map, its tiles and
  what OpenStreetMap's usage policy asks of it.
* **Update**: [Time tunnel](features/time_tunnel.md) — a narrowed year widens in
  steps and keeps a trail, every name on a card leads to its own view, and a
  person's year opens at today (ADR 0211).
* **Update**: [Time tunnel](features/time_tunnel.md) — a tab of its own that
  other pages lead into; originals open over the scene, the year can be narrowed
  to a person, a project or a category, and a goal of the user's choice lights it
  (ADR 0210). Its controls are one row on the year strip, and play goes on from
  where the traveller is. [Navigation](architecture/navigation.md) — eleven stacks, one of
  them empty until it is active. [Settings](features/settings.md) — the tunnel's
  row is gone.
* **Creation**: [Best moment of a recording](features/speech/best-moment.md) —
  one passage in the user's own words, chosen in the call that summarizes the
  recording (ADR 0209). [Time tunnel](features/time_tunnel.md) — check-ins on
  goals, with people and about the day.
  [Planning chat](features/daily_os_next/planning-chat.md) — what was said
  about the day keeps its audio.
* **Update**: [Events](features/events.md) and
  [Time tunnel](features/time_tunnel.md) — an event carries how new it was;
  in the tunnel that is its room and the stars are its light (ADR 0207).
  [Project and event agents](features/agents/project-and-event-agents.md) —
  no agent sets it.

## 2026-12-22
* **Creation**: [Task lines of a day](features/daily_os_next/task-lines.md) —
  what was done on each task of a past day, written once the day is over
  (ADR 0206). [Time tunnel](features/time_tunnel.md) shows them.
* **Update**: [Time tunnel](features/time_tunnel.md) — the day in focus opens
  above the year strip, and the strip's bars are the tracked time per category.
* **Update**: [Time tunnel](features/time_tunnel.md) — categories are threads
  as wide as their tracked time, with projects and trips branching off them;
  a thread's place is stored.
  [Entity definitions](domain/entity-definitions.md) — `tunnelPlace`.
* **Update**: [Speech dictionary](features/speech/dictionary.md),
  [AI execution paths](features/ai/execution-paths.md),
  [Batch transcription](features/ai/batch-transcription.md),
  [Inference backfill](features/ai/inference-backfill.md) and
  [Relationships](features/relationships.md) — a transcript correction is a
  proposal the user accepts or rejects; the text stays as heard until then
  and the summary waits for the last decision (ADR 0202).
* **Creation**: [Home screen widgets](features/home_widget.md) — the snapshot
  the app writes into the App Group for the iOS WidgetKit extension, and how
  widget taps come back into the app.
* **Update**: [Time tunnel](features/time_tunnel.md) — depth is the date
  alone, crowded memories stay points, a ride shows only its stops and fades
  home, the year strip is tracked time, and a card leads to its event.
* **Update**: [Time tunnel](features/time_tunnel.md) — the ride through the
  year, what a flick lands on, which memory takes the screen, quiet memories,
  and how the year is walked without motion.
  [JournalEntity](domain/journal-entity.md) — the second memory mark is
  `quiet`.

## 2026-12-21
* **Creation**: [Time tunnel](features/time_tunnel.md) — one year as a scene:
  the schema behind each drawn thing, depth in memory and calendar time, what
  is painted, and the memory mark.
* **Update**: [JournalEntity](domain/journal-entity.md) — `Metadata` gained
  `memoryMark`. [Settings](features/settings.md) — a third action leaf opens
  the time tunnel.

## 2026-12-18
* **Update**: [Processing outbox](features/daily_os_next/processing-outbox.md),
  [Capture and planning](features/daily_os_next/capture-and-planning.md),
  [Wake prompt](features/daily_os_next/wake-prompt.md),
  [Evaluation](features/daily_os_next/evaluation.md),
  [Notifications](features/notifications.md) and
  [Wake orchestration](features/agents/wake-orchestration.md) — the capture →
  parse → draft → refine path is gone: its wakes, tools and outbox job kinds,
  the planning time limit, the day plan results switch, and the eval runners
  that measured it. Rows of the retired job kinds are deleted at start.

## 2026-12-13
* **Update**: Every Mermaid diagram in the bundle and in `docs/architecture/` —
  432 of them across 111 documents — is now drawn as an SVG in the
  [diagram-design](https://github.com/cathrynlavery/diagram-design) style, with
  the Mermaid folded underneath as the source of truth. `make diagrams` draws;
  the `mermaid` CI job fails on a drawing older than its block. The rules are in
  [drawn diagrams](conventions/knowledge-bundle.md#drawn-diagrams).

## 2026-12-08
* **Removal**: Daily OS Shutdown (`features/daily_os_next/shutdown.md`) — the
  page, the tomorrow note and the sign-off are gone (ADR 0184); how the day
  went is told in the day chat and kept with `write_day_summary`.
* **Update**: [UI surfaces](features/daily_os_next/ui-surfaces.md),
  [Planning chat](features/daily_os_next/planning-chat.md),
  [Wake prompt](features/daily_os_next/wake-prompt.md),
  [Daily OS](features/daily_os_next/overview.md) and
  [Navigation](architecture/navigation.md) — `planLive` replaces the commit
  step; on a phone "Plan" docks on the launcher row, the summary
  scrolls with the timeline and the chat covers the navigation.

## 2026-12-06
* **Creation**: [Planning chat](features/daily_os_next/planning-chat.md) —
  each day's plan as a conversation with that day's planner (ADR 0181): the
  turn and the wake that answers it, the pane beside the day, proposals, the
  "Plan tomorrow" banner and the planning goal. It replaces the evening plan
  concept.
* **Update**: [Daily OS](features/daily_os_next/overview.md),
  [UI surfaces](features/daily_os_next/ui-surfaces.md),
  [Capture and planning](features/daily_os_next/capture-and-planning.md),
  [Front agent](features/front_agent.md), [Nudges](features/nudges.md) and
  [Goal agents](features/goals.md) — the check-in ritual, the category filter
  and the evening plan page are gone; the day door says its words in today's
  chat.

## 2026-12-04
* **Creation**: Evening plan (`features/daily_os_next/evening-plan.md`,
  replaced on 2026-12-06 by [Planning chat](features/daily_os_next/planning-chat.md)) — the
  evening planning chat: the per-day plan register, the session as a function
  of it, the one model call a spoken answer costs, the three banners and the
  planning goal (ADR 0180).
* **Update**: [Goal agents](features/goals.md) — goals that follow goals: the
  `goalFollows` link, the two post-commit Phase A hooks and the handler the
  composition root registers. [Nudges](features/nudges.md) — the evening plan
  as a third banner source.

## 2026-12-03
* **Update**: [Task documents](features/documents.md) and
  [Vector clocks and conflicts](features/sync/vector-clocks-and-conflicts.md)
  — a deleted version-row copy now wins the merge and `writeVersion` no longer
  takes its copy back, so version rows converge (#5255).

* **Update**: [Vector clocks and conflicts](features/sync/vector-clocks-and-conflicts.md),
  [GitHub pull requests](features/github.md),
  [Task documents](features/documents.md) and
  [Testing](conventions/testing.md) — realistic-history convergence properties
  for journal entries, definitions, notifications and AI configs (#5239); a
  pull request tie goes to the later edit before content; the version-row
  merge does not converge on a concurrent deletion (#5255).

## 2026-12-01
* **Update**: [Vector clocks and conflicts](features/sync/vector-clocks-and-conflicts.md)
  — a realistic-history convergence property for agent entities (#5239) and
  what it found: local writes stamped strictly after the row they replace,
  nudge quiet state derived from Lamport-ordered events, activation-scoped
  nudge fields from the merged activation, nudge and identity ties broken by
  content rather than clocks; the nudge tie residual is gone.

* **Update**: [Vector clocks and conflicts](features/sync/vector-clocks-and-conflicts.md)
  — change-set items merge by proposal (position written at, tool, summary),
  not by index: two wakes that appended at one position keep both, a moved
  item keeps its origin and effect key, appended proposals get keys of their
  content, and decisions resolve the proposal the user saw
  ([ADR 0177](../docs/adr/0177-change-set-items-merge-by-proposal-not-position.md)).

## 2026-11-30
* **Update**: [Task documents](features/documents.md),
  [GitHub pull requests](features/github.md) and
  [Vector clocks and conflicts](features/sync/vector-clocks-and-conflicts.md)
  — a merge of two concurrent versions breaks a same-instant tie by
  `concurrentContentKey`, never by the joined clock. A document or pull
  request keeps the earlier deletion; a version row keeps a live copy over
  a deleted one, and otherwise the kept copy's own deletion time. Two
  concurrent deletions of any entry go by `updatedAt`, then content, not
  by clock. `updateMetadata` never stamps an edit at or before what it
  edits, which the receive path needs to converge. Lean proofs under `specs/lean/` cover the merge laws and the
  clock join, next to the TLA+ models.

## 2026-11-27
* **Changed**: [Task documents](features/documents.md) — the agent writes a
  document version directly, with no confirmation; the earlier versions are
  the way back. The proposal lifecycle and the draft sheet are gone, "How a
  version is made" and "Writing an agent version" describe the read-first
  and compare-and-set guards that stand in for a confirmation, and the
  side-by-side review now compares a written version with the one before it
  and offers going back
  ([ADR 0167](../docs/adr/0167-task-documents-are-journal-entries-the-agent-writes-directly.md),
  revised before it was accepted).
  [Task agents](features/agents/task-agents.md) and
  [Query chat](features/agents/query-chat.md) follow: `write_document_version`
  is an immediate tool in a wake, and chat applies it once the answer is
  saved.

## 2026-11-22
* **New**: [Task documents](features/documents.md), a draft concept for a
  feature not built yet: journal-stored documents with append-only versions,
  agent versions only through proposals, the side-by-side review and how it
  borrows width
  ([ADR 0167](../docs/adr/0167-task-documents-are-journal-entries-the-agent-writes-directly.md)).
  The two journal variants and their merge have landed;
  [Journal entity](domain/journal-entity.md) and
  [Vector clocks and conflicts](features/sync/vector-clocks-and-conflicts.md)
  list them.
## 2026-11-03
* **Update**: [GitHub pull requests](features/github.md) — the settings page
  opens GitHub's token form pre-filled with Lotti's read-only permissions
  (`gitHubTokenTemplateUri`); [Settings](features/settings.md) — the GitHub
  page is behind no flag; [Security and privacy](architecture/security-and-privacy.md)
  — a write the keystore refuses leaves the key as it was: the previous
  value put back, the new one never cached.
## 2026-11-02
* **Update**: [Task agents](features/agents/task-agents.md) — linked tasks
  reach the wake as one-liners within a budget (`LinkedTaskDirectory`: 30
  rows, 12,000 characters, open and newest first, an `omitted` count), and
  `get_task_tldr` / `get_task_report` read a linked or found task deeper,
  replacing `get_related_task_details`
  ([ADR 0157](../docs/adr/0157-linked-tasks-reach-the-wake-as-one-liners.md)).
## 2026-11-01
* **Update**: [Task agents](features/agents/task-agents.md) — related tasks
  are fetched on demand: `find_related_tasks` and `get_related_task_details`
  ([ADR 0155](../docs/adr/0155-the-task-agent-finds-related-tasks-on-demand.md));
  [Embeddings and semantic search](features/ai/embeddings-and-search.md) —
  `RelatedTaskFinder` and its measured cutoff;
  [Agent UI surfaces](features/agents/ui-surfaces.md) — a link proposal's
  title in the reader's language, as a link to a preview of the task;
  [Typed relationships](features/tasks/relationships.md) — where the agent's
  search fits.
## 2026-10-28
* **New**: [History](features/history.md) — the device-local log of opened
  entities: what counts as a visit, the recorder's three signals, live
  titles, id-keyset paging and search over live titles, the page's load
  states. **Update**: [Keyboard](features/keyboard.md) — per-platform
  bindings; [Persistence](architecture/persistence.md),
  [Backup and restore](features/backup-and-restore.md),
  [Bootstrap and DI](architecture/bootstrap-and-di.md) and
  [Navigation](architecture/navigation.md) — `history.sqlite`.
* **Update**: [Provider routing](features/ai/provider-routing.md) — Mistral
  sends `reasoning_effort` (`none`/`high`) to its adjustable-reasoning models,
  driven by the model page's *Think before answering* switch; Mistral thinking
  chunks reach agent internals as `<think>` blocks; Mistral reasoning keeps
  its normal temperature instead of `1.0`; one-shot results drop reasoning
  before they are stored, as conversation history already did.
* **Update**: [Text-to-speech](features/tts.md) — which voice speaks: a
  profile's read-aloud model as a cloud voice (Voxtral TTS), else the
  on-device voice; the voice catalog cache, per-language voices, and why cloud
  voices are never prepared;
  [Profile resolution](features/ai/profile-resolution.md) — the Read aloud
  slot, and why it stays out of `profileIsLocal`;
  [Provider routing](features/ai/provider-routing.md) — Voxtral TTS kept off
  the transcription route.

## 2026-10-23
* **New**: [Front agent](features/front_agent.md) — the one agent the user
  talks to in one place: the turn path, the routing index, the dispatch
  contract and its validator, the capped lookups and repair round, the
  deterministic records, and the registry contributions.
* **Update**: [Agents overview](features/agents/overview.md) — the
  `front_agent` kind and the open-task corpus shared with the day agent;
  [Model evaluation](features/ai/model-evaluation.md) — the routing harness
  excluded from the Gym until it has an adapter.

## 2026-10-15
* **Update**: [Onboarding](features/onboarding.md) — the companion: her beats,
  her lines as the captions, and why her voice writes run after the frame;
  [Companion](features/companion.md) — her third host, `CompanionView.holding`.
* **Update**: [Text-to-speech](features/tts.md) — `listenForPlaybackFailure`,
  the one error toast every host shows;
  [Daily OS UI surfaces](features/daily_os_next/ui-surfaces.md) —
  the day briefing: the companion as a bust in the Day header, the facts
  `DayBriefing` computes from the plan, and one utterance per day;
  [Companion](features/companion.md) — her two hosts and their framings.
* **Update**: [Companion](features/companion.md) — how she speaks with the
  on-device voice (`CompanionSpeaker`, the clip read once, the playhead clock),
  the full-length framing, and her new rank just above `tts`.
* **Update**: [Text-to-speech](features/tts.md) — `clip`, the clip and its
  words a listener may read while an utterance plays;
  [agents UI surfaces](features/agents/ui-surfaces.md) — the companion beside
  the AI summary; [architecture overview](architecture/overview.md) — the
  companion's place in the layer order.

## 2026-10-14
* **New**: [Companion](features/companion.md) — the animated character rig:
  the frame loop, the gesture and speaking state machines, playhead-timed
  mouth tracks, and why only her edges are supersampled, and only on Linux by
  default.

## 2026-10-10
* **Update**: [AI consumption](features/ai_consumption.md) — a Melious
  speech-to-text transcription reports no cost, so it is ledgered without
  credits and its pill is hidden; the post-processing that follows is costed
  and task-attributed.
* **Update**: [batch transcription](features/ai/batch-transcription.md) —
  the Daily OS model correction is recorded into the transcription's own
  work, and events recorded into a supplied session carry its task and
  category.

## 2026-10-09
* **Update**: [batch transcription](features/ai/batch-transcription.md),
  [speech dictionary](features/speech/dictionary.md) — transcripts handed
  straight back get the speech dictionary: an engine hint and a correction by
  sound and spelling everywhere, and a model's correction for Daily OS
  captures heard by a speech-to-text engine.

## 2026-10-08
* **Update**: [AI execution paths](features/ai/execution-paths.md),
  [speech dictionary](features/speech/dictionary.md),
  [profile resolution](features/ai/profile-resolution.md),
  [relationships](features/relationships.md), [goals](features/goals.md) —
  every speech-to-text transcription is post-processed, framed by what the
  recording belongs to; check-ins lose their separate name pass; the direct
  fallback borrows the Settings default's post-processing route; goal
  check-ins transcribe again.

## 2026-10-07
* **Update**: [AI execution paths](features/ai/execution-paths.md),
  [profile resolution](features/ai/profile-resolution.md) — the recording
  summary runs on the profile's optional audio post-processing model, falling
  back to Thinking only when none is set, and a one-liner longer than the
  schema asks for is persisted rather than rejected.
* **Update**: [AI execution paths](features/ai/execution-paths.md),
  [speech dictionary](features/speech/dictionary.md) — the task-context
  transcription on a speech-to-text engine chains its correcting summary
  however it was started, automation included.
* **Addition**: [Definition clocks](features/sync/definition-clocks.md) — every
  definition version under a vector clock, concurrent edits settled
  last-writer-wins under the joined clock, sequence-log and deep backfill for
  definitions, and the manual migration of rows from before clocks.
* **Update**: [Vector clocks and conflicts](features/sync/vector-clocks-and-conflicts.md),
  [sequence log and backfill](features/sync/sequence-and-backfill.md),
  [message model](features/sync/message-model.md),
  [speech dictionary](features/speech/dictionary.md),
  [entity definitions](domain/entity-definitions.md) — definitions reserve
  counters and are backfilled; the dictionary's content tie-break is now every
  definition's.

## 2026-10-06
* **Addition**: [Speech dictionary](features/speech/dictionary.md) — one synced
  entry per term with its categories and misheard spellings, the migration out
  of the categories' lists, and the correction of a speech-to-text transcript
  in its bounded summary call.
* **Update**: [AI execution paths](features/ai/execution-paths.md),
  [inference backfill](features/ai/inference-backfill.md),
  [entity definitions](domain/entity-definitions.md),
  [categories](features/categories.md) — the composite step, the summary's
  bounded context, the suggestions' grace period, and the sixth definition.

## 2026-10-04
* **Addition**: [Backend services](architecture/backend-services.md) — the
  three kinds of service under `services/`, which the app depends on, which CI
  builds or tests, and the AI-proxy, credits and dashboard proof of concept
  that is reachable only as an optional generic provider, with no CI and no
  deployment record.
* **Update**: [System overview](architecture/overview.md) — the intended
  dependency directions, the four the architecture test enforces, and how far
  the tree is from the rest; the GetIt/Riverpod split described as the ratchet
  it is.
* **Update**: [Provider routing](features/ai/provider-routing.md) — reasoning
  and thinking on every provider besides Gemini, recorded as deliberate
  per-provider policy.

## 2026-10-03
* **Addition**: Daily OS Shutdown (`features/daily_os_next/shutdown.md`,
  removed on 2026-12-08 with ADR 0184) —
  closing a day from measured facts (recorded time, the plan, session
  ratings), carryover decisions written through triage, the per-day reflection
  entry, and the fingerprint-cached tomorrow note that the next day's draft
  reads.
* **Addition**: [GitHub pull requests](features/github.md) — pull requests
  linked to tasks as journal entries: the snapshot and its server-time order,
  the refresh and its write rules, the concurrent-version merge, the token
  and client, and the task-context wiring, designed against the
  `PullRequestSnapshot` TLA+ model before most of the code exists.

## 2026-09-25
* **Addition**: [Success semantics](architecture/success-semantics.md) — the
  goal evaluator, track policy, habit rules and completion collapse written as
  definitions, with each theorem linked to the exhaustive, property or directed
  check that discharges it.

## 2026-09-22
* **Addition**: [Device location](architecture/device-location.md) — how a new
  entry gets its geolocation without Google Play Services: CoreLocation via
  `geolocator_apple`, the in-app AOSP `LottiLocationPlugin` on Android, the
  Linux portal and GeoClue backends, and the IP fallback.
* **Addition**: [Recent searches](features/recent_searches.md) — the
  device-local list of searches from Tasks, the Logbook, Projects and Habits,
  its flag gate and its settle-timer lifecycle, feeding the mobile sidebar
  navigation's Recents section.

## 2026-09-11
* **Addition**: [Scoped query conversations](features/agents/query-chat.md) —
  bounded retrieval, verified quotes, synced chats, shared conclusions and live
  privacy gates on task, project and category discussions.

## 2026-09-10
* **Reorganisation**: Removed the obsolete AI chat module. Its active primitives
  now belong to [agent chat input and reasoning](features/agents/chat-input-and-reasoning.md)
  and [AI batch transcription](features/ai/batch-transcription.md), preserving
  agent improvement, goal/relationship chat, and Daily OS audio processing.

## 2026-08-20
* **Correction**: [Screenshots](conventions/screenshots.md) — R2 is the **only**
  destination for captured images, for the manual catalog and for pull-request
  review evidence alike. The concept still carried a sibling docs repository as a
  third destination ("legacy archive"), and `AGENTS.md` still instructed agents to
  commit PR pairs there; both now say R2 and `make pr_screenshots_publish`. The
  stale instruction was load-bearing — it was followed. The Makefile's legacy
  `manual_screenshots_macos` / `manual_screenshots_linux` targets wrote into that
  sibling repo too and now stage under the gitignored `build/manual_capture/`.
* **Addition**: [Task detail composition](features/tasks/detail-composition.md) —
  the metadata section's two hosts (fly-out and the persistent details column),
  the density that separates them, the pane-constraint gate the column mounts on,
  and the one-tree-shape rule that keeps the task page's state across a collapse.

## 2026-08-16
* **Addition**: New feature concept [Nudges](features/nudges.md) — the banner
  channel generalized out of the goal feature by ADR 0059: the `NudgeEntityView`
  seam over the two entity variants, the per-kind source registry, the single
  visibility contract the shell's reserved lane shares with the dock, the dock's
  rotation state machine, and the two-stage concurrent-sync resolution.
* **Migration**: Moved the banner substrate's architecture out of
  [Goal agents](features/goals.md), which now describes only the goal-owned
  surface and links to the new concept.

## 2026-08-06
* **Addition**: New feature concept
  [Backup and restore](features/backup-and-restore.md) — the authoritative
  profile-root inventory, include/rebuild/exclude/reject path policy, strict
  manifest invariants, privacy boundary, and the lifecycle separation between
  migration copies, complete profile capture, and rollback-safe restore.
* **Implementation**: Extended [Backup and restore](features/backup-and-restore.md)
  with the verified quiesced staging lifecycle: double source validation,
  SQLite integrity and schema checks, staged manifest verification, fail-closed
  cleanup, and atomic publication.

## 2026-08-05
* **Correction**: [Demo mode](features/demo.md) — the fixture-ownership rule
  is now "additive only" rather than "never grow the fixture". The penguin
  world is one shared world for the manual and the production demo; it grew
  to 28 linked tasks so the knowledge graph has somewhere to walk, with
  semantic (`DemoDates`) due dates. Existing ids, names and list order stay
  byte-stable, which is what keeps the screenshot suites reproducible.
* **Addition**: New architecture concept
  [Profiles and demo mode](architecture/profiles-and-demo-mode.md) — the
  registry, the guest-world isolation contract, capability-gated sync, and the
  in-app switch — alongside [ADR 0049](../docs/adr/0049-profile-scoped-storage-and-demo-mode.md)
  for the storage-scoping decision.
* **Addition**: New feature concept [Demo mode](features/demo.md) — the seed
  manifest lifecycle, exit copy-over closure semantics and v1 exclusions, the
  real-AI nudge, and the fixture-ownership rule that keeps the manual's
  screenshot suites pixel-identical.

## 2026-07-29
* **Removal**: Removed the Character animation concept after its unused
  implementation was deleted, so the bundle no longer describes or links to a
  feature that is absent from the repository.
* **Correction**: Clarified that explicit sync bridge calls await every
  single-flight rerun coalesced onto the active pass, while attachment downloads
  retain their independent queue and drain point.
* **Correction**: Documented the bootstrap ordering contract for freshly
  decrypted attachment descriptors: they enter the bounded attachment worker
  pool before queue classification drops the non-payload event.

## 2026-07-26
* **Enforcement**: The metadata that makes drift detectable now fails the build
  instead of being reported and ignored — a missing or empty `title`,
  `description`, `resource`, `tags`, `status`, `generated`, `stale_after` or
  `sources`, a source set that never leaves the bundle, an unclosed fenced block,
  and a `stale_after` that has passed (with a warning for the fortnight before).
  What stays advisory is the narrow set OKF is deliberately permissive about, plus
  the `Attested Computation` fields nothing here uses. An unrecognised CLI flag is
  rejected rather than ignored.
* **Enforcement**: Mermaid is parsed in CI by mermaid itself
  ([`tool/okf/check_mermaid.mjs`](../tool/okf/check_mermaid.mjs), 15 tests), since
  there is no Dart parser. It accepts every CommonMark fence form, treats a
  four-space-indented fence as the literal it is, and inspects the built diagram —
  a `;` in an unquoted label parses clean while rendering phantom nodes. Three
  diagrams that never rendered and one closing fence with prose welded to it were
  repaired. `make knowledge_check` runs the validator and this together.
* **Reorganisation**: Collapsed 23 feature directories holding a single
  sub-200-line concept into one file each, and moved the projection kernel under
  the agents tree. 24 index files gone, concept count unchanged.
* **Update**: Staggered `stale_after` by subsystem — 15 review dates instead of
  one shared cliff, at most eleven concepts each.
* **Fix**: Corrected roughly thirty claims against the code. The load-bearing ones,
  in their final form: the `private` gate is reached **three** ways and nine of the
  ten query-bearing mixins use one, while **single-entity journal reads** skip
  filtering; `PROPAGATED::` is **additive**, so matching the bare token alone is
  complete, and the wake deferral it enables is opt-in per subscription;
  `DerivedAgentState` **is** on the wake critical path via
  `AgentSyncService.reconciledAgentState`, while UI and service reads stay on the
  raw cache; CI runs `very_good test`
  with its optimizer on, so a leak reaches other files **in the same shard**;
  `TaskStatus` has **seven** variants; an error reaches **two to four** files
  including the PII-safe `error-safe-<date>.log`; and the build-runner
  `--build-filter` trap **does** show in `git status`, which is the only signal
  there is.
* **Fix**: Recomputed every `sources[].last_modified` from `git log` — 162 of 229
  were written as "about today" rather than asked of history, some off by six
  weeks. All 238 match now.
* **Creation**: Documented what had no home: the `private` visibility gate, the
  `UpdateNotifications` routing-key vocabulary and its `PROPAGATED::` semantics,
  `DerivedAgentState` with the shadow comparison, the error-log mirrors including
  the PII-safe sink, the slow-query second tier, `TaskStatus` and the fact that
  nothing constrains its transitions, and which nine of `lib/widgets/`'s sixteen
  groups the shared-widgets concept omits.
* **Creation**: Added [screenshots](conventions/screenshots.md) — where captured
  images live (the sibling `lotti-docs` repo, never here), its three destinations
  and their lifecycles, and the before/after pair a UI pull request carries. The
  practice held ~1,100 files across 37 topics and was documented nowhere.
* **Update**: Gave [the root index](index.md) a reading order, an authority
  hierarchy, and a code-to-concept map for the shared trees under `lib/`; added
  diagrams to seven concepts, so 69 of 89 carry at least one.

## 2026-07-25
* **Initialization**: Established the OKF v0.2 bundle at `knowledge/`, with the
  conformance validator in `tool/okf/`, the `make okf_check` target, a CI
  workflow, and the maintenance rules in
  [How this bundle is maintained](conventions/knowledge-bundle.md).
* **Creation**: Mapped the cross-cutting runtime in
  [architecture](architecture/) — overview, bootstrap and dependency injection,
  persistence, navigation, security and privacy, logging, platform and release,
  shared widgets.
* **Creation**: Mapped the [domain model](domain/) — the `JournalEntity` union
  and its `Metadata` envelope, entry links, and entity definitions.
* **Migration**: Moved the architecture out of all 40 feature READMEs under
  `lib/` into [feature concepts](features/), leaving each README as a product
  description that links here. 19,269 README lines became 1,654; the
  architecture they carried became 88 concepts.
* **Creation**: Recorded the repository's own rules as
  [conventions](conventions/) — testing, localization, code style.
* **Update**: Moved `lib/features/sync/current_architecture.md` to
  `docs/architecture/sync_current_architecture.md`; an investigation log is not
  product documentation.
