# Features

One concept per module under `lib/features` — a directory of parts once the
module's knowledge outgrows a single file. Each module's `README.md` describes
what it does for a user; these describe how it runs.

# Agent runtime and AI

* [Agents](agents/) - the persisted agent runtime: wake scheduling, memory, proposals, review gates.
* [AI](ai/) - the shared inference plumbing: configuration, provider routing, conversations, embeddings.
* [Daily OS](daily_os_next/) - the day-planning runtime: coordinator and per-day agents, durable outbox, the capture ritual.
* [Front agent](front_agent.md) - the one agent the user talks to in one place: a byte-stable routing index, a dispatch validated in code, count-capped lookups, one repair round, deterministic records.
* [Nudges](nudges.md) - the kind-agnostic banner channel: one view over two entity variants, one visibility contract, one rotating dock.
* [AI consumption](ai_consumption.md) - the receipt for every piece of AI work.

# Entries and work

* [Journal](journal/) - the shared entry substrate: detail, browse, search, linking.
* [Tasks](tasks/) - the task layer on the journal substrate: checklists, relationships, filters.
* [Speech](speech/) - audio capture, playback, waveforms, transcripts.
* [Task documents](documents.md) - markdown documents a task holds, written and revised by its agent when asked and edited by hand, every version kept; partly built.
* [Events](events.md) - a first-class destination for meaningful moments.
* [Habits](habits.md) - recurring definitions reconciled with completion entries.
* [Ratings](ratings.md) - catalog-driven structured judgments.
* [Surveys](surveys.md) - predefined questionnaires scored at submission.
* [Social import](social_import.md) - a social media export or a Spotify history as journal entries: ZIPs read from disk, one parser per platform, a second import that adds only what is new.

# Organising and insight

* [Categories](categories.md) - the app's primary scoping unit and its stored defaults.
* [Projects](projects.md) - grouping between categories and tasks, with agent-authored health.
* [GitHub pull requests](github.md) - pull requests linked to tasks: a server-stamped snapshot, refreshed on every task context, merged across devices without a conflict, shown on a task once it tracks pull requests, offered while a GitHub token works.
* [Relationships](relationships.md) - a personal CRM on two journal variants: check-ins bound twice, recency without an N+1, and a cascade delete.
* [Labels](labels.md) - the lightweight taxonomy and its AI-suggestion coupling.
* [Insights](insights.md) - time analysis over the journal.
* [Dashboards](dashboards.md) - user-built chart views over journal data.
* [Health import](health_import.md) - reading Apple Health / Health Connect samples into the journal: one queue, one authorization sheet at a time.

# Replication and delivery

* [Account](account.md) - the optional Lotti account: an email address and a one-time code, a sign-in kept in the keystore, shown only by builds that name its service.
* [Sync](sync/) - single-user multi-device replication over end-to-end encrypted Matrix.
* [Notifications](notifications.md) - durable alerts that converge across devices.
* [Provenance](provenance.md) - the cryptographic core of record provenance: canonical JSON, domain-separated hashing, commitments, Ed25519 and the signed envelope.
* [Backup and restore](backup-and-restore.md) - the independent recovery artifact: profile inventory, integrity manifest, and safe capture/restore boundary.

# Shell, settings and look

* [Settings](settings.md) - one flag-gated tree for what exists, one route registry for where it leads: how a URL becomes a mobile page stack or a desktop panel, why every page names its pop target, and the shared editor kit.
* [Time tunnel](time_tunnel.md) - the journal back to its first entry as a scene to travel through: where each drawn thing comes from, how older years come in, how a date becomes a depth in memory time and calendar time, what is painted and what is a widget, and how a memory mark is stored.
* [System health](system_health.md) - the on-demand log report: daily files in, redaction, a bucketed digest, and a model's top three findings out.
* [Design system](design_system/) - tokens, theming, and the component contracts.
* [Theming](theming.md) - theme selection and construction.
* [History](history.md) - the device-local log of opened tasks, entries and other entities, searchable by their current titles.
* [Keyboard](keyboard.md) - the desktop command layer.
* [Lockdown](lockdown.md) - the hidden logo menu that narrows the desktop app to one category for demos.
* [Home screen widgets](home_widget.md) - the iOS widgets, the snapshot they read and how their taps come back.
* [Onboarding](onboarding.md) - the first-run path and its measurement substrate.
* [Demo mode](demo.md) - the seeded penguin-logistics play world: manifest lifecycle, exit copy-over, the real-AI nudge.
* [Recent searches](recent_searches.md) - the device-local list of searches from every section that the mobile sidebar drawer offers again.
* [What's New](whats_new.md) - remote release notes with local gating.

# Supporting

* [User activity gate](user_activity.md) - the idle gate background work waits on.
* [Checklist corrections](checklist.md) - learning from title edits.
* [Text-to-speech](tts.md) - on-device spoken summaries.

# Exploratory

* [Companion](companion.md) - the animated character rig, widgetbook only: a spring-driven animator, playhead-timed mouth tracks, supersampling only where the renderer needs it.
* [Knowledge-graph explorer](knowledge_graph.md) - a walkable ego-centric graph view.

# Related

* [Architecture](../architecture/) - the cross-cutting layers these modules sit on.
* [Conventions](../conventions/) - the rules the repository holds itself to.
