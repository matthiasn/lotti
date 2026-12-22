# Daily OS

The day-planning runtime: a coordinator plus per-day agents, a durable device-local
processing outbox, and the voice-first Capture → Reconcile → Draft → Refine ritual.

* [Overview](overview.md) - the surface, the module shape, inference settings and preferences.
* [Day-agent identities](agent-identities.md) - coordinator versus per-day agents, and the day-forward cutover.
* [Wake context and prompt](wake-prompt.md) - tagged plaintext sections, the task corpus, knowledge tiers, week context, memory links.
* [Capture and planning](capture-and-planning.md) - the tool surface, batch-first voice capture, the review fence.
* [Processing outbox](processing-outbox.md) - the job table, claim priority, retention, the job executor.
* [Coordinator and day-agent protocol](coordination-protocol.md) - directives, status events, the digest wake, week rollups.
* [Task lines of a day](task-lines.md) - what was done on each task of a past day: when it is written, from what, and who may be asked.
* [Dependency-aware planning](dependency-aware-planning.md) - how typed `blocks` links reach the planner.
* [UI surfaces](ui-surfaces.md) - the Day page, voice template, timeline editing, briefing strip, onboarding walkthrough.
* [Planning chat](planning-chat.md) - each day's plan as a conversation with its planner: the turn and its wake, the pane beside the day, proposals, the evening banner and the planning goal.
* [Evaluation and benchmarks](evaluation.md) - measuring what the model plans, and that storage does not degrade.

# Related

* [Agents](../agents/) - the shared runtime this builds on.
* [AI](../ai/) - transcription and inference routing.
