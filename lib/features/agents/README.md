# Agents

Agents are Lotti's background assistants. Each one watches a specific thing —
a task, a project, an event, a day — and keeps a short, current summary of it,
proposing concrete changes the user can accept or reject.

The defining rule: **an agent never silently changes the user's data.** Almost
every mutation it wants to make arrives as a proposal in the UI, and nothing is
applied until the user confirms it.

## What it does for the user

- **Keeps a live summary of each task.** A task agent reads the task, its
  checklists, linked entries, voice notes and time entries, and maintains a short
  report: what the goal is, what has been achieved, what is next, what was
  learned.
- **Proposes changes instead of making them.** Add checklist items, set a due
  date, adjust priority or status, assign labels, log a work session, relate the
  task to another ("this is blocked by X", "this supersedes Y"), move it into
  one of its category's projects after reading each project's summary, link the
  open pull request that implements it, or spin
  off a follow-up task carrying such a relationship — each arrives as a row the
  user can accept, dismiss, or swipe away. *Confirm all* takes the whole batch
  at once — except status changes, which sit apart in a warning band below it
  and are confirmed one at a time, because a task set to DONE leaves the open
  task lists.
- **Finds the task a note means.** When a note speaks of other work — a
  blocker, earlier work, a duplicate — the task agent searches the user's
  other tasks by meaning, on the device, reads the summary of a likely match,
  and proposes the link. It looks only when a note calls for it, never at
  private tasks or outside its categories.
- **Updates itself when things change**, if the user wants it to. Automatic
  updates are off by default and per-agent; with them off the report is simply
  marked out of date and an *Update now* button appears.
- **Never runs without bound.** A project agent may wake at most a set number of
  times a day (ten by default, chosen in its internals and synced), counted
  across all devices; past it, automatic updates wait for tomorrow and the
  internals say so. Pausing an agent stops its queued and running work at once.
- **Withdraws its own stale suggestions.** When a proposal no longer makes sense,
  the agent retracts it rather than leaving it in the list.
- **Summarizes at other scopes too.** A project agent's report goes out of date
  when the project or a linked task changes. With automatic updates on it
  refreshes in its next update slot — hourly by default, on one device, and
  the next day once the daily limit is reached — and at once with *Update
  now* either way; an
  event agent writes a recap of a trip or gathering from its photos and notes,
  and the paragraph the time tunnel shows of it;
  the Daily OS planner plans a day.
- **Learns from feedback.** Agents periodically hold a "one-on-one" — a
  conversation where the user's accumulated feedback is reviewed and the agent's
  own instructions are revised, with every change approved by the user first.
- **Supports text and voice conversations.** Shared chat components serve goal
  and relationship discussions and agent improvement, including recording,
  words that appear while the user speaks (with TinyASR), and expandable
  reasoning in improvement replies.
- **Answers questions about earlier notes and meetings.** Ask from a task,
  project or category, inspect saved verbatim quotes, and keep separate chats.
  Discovery stays within the same category; hidden private sources also hide
  derived answers and chat metadata. Deleting a chat asks whether to keep its
  shared conclusions. Recording quotes can play a timed excerpt after explicit
  preparation; answers can be read aloud using local text-to-speech when enabled.
  The [query conversation
  concept](../../../knowledge/features/agents/query-chat.md) defines the scope,
  evidence and privacy contract.
- **Prepares task changes in chat.** Ask for checklist items, time recordings,
  or other supported task changes, then accept or dismiss the proposed changes
  directly inside the conversation. Nothing is applied before acceptance. The
  agent asks what is unclear about a document before it proposes one, and
  *Discuss* on a proposed document opens the chat about it. What is said in a
  task's chat counts as part of the task, like a note.
- **Shows its work.** An internals panel exposes the agent's reports,
  conversations, observations, token usage and activity, so its behaviour is
  inspectable rather than opaque. While the agent runs, the panel, its page
  and the live conversation each show a stop control, which ends a hung or
  unwanted run at once. Messages it has already saved stay; the reply in
  progress is dropped.
- **Says when it could not do what you asked.** A task agent whose wake
  finished but whose request did not — a tool too narrow for what you
  dictated, a capability it lacks — says so on the task card, above the
  summary, until you clear it, with a way straight to the observations it
  filed about it.

## What it owns

The persisted agent runtime: agent identities and state, wake scheduling,
throttling and crash recovery, the agent's own memory log, change proposals and
the review gates in front of them, template and personality versioning, and the
operator surfaces under *Settings → Agents*. Shared conversation UI and voice-input state also
live here; batch transcription is supplied by the AI feature.

It does **not** implement inference. Providers, models, prompts and profiles
belong to the [AI feature](../ai/README.md). It also does not own the user's
data: tasks, projects, checklists and time entries live in the journal database,
and agents read them on demand.

## Where the code lives

```text
lib/features/agents/
├── wake/         # orchestrator, queue, runner, scheduling, durable wake intents,
│                 # the daily wake budget and its audit trail,
│                 # cross-device wake coordination
├── workflow/     # one per agent kind, plus evolution and improver
├── service/      # creation, change-set confirmation, souls, templates
├── query/        # scoped conversations, retrieval, evidence and shared conclusions
├── memory/       # author-time memory links
├── projection/   # the event log's pure fold, capture and checkpoint selection
├── database/     # agent.sqlite
├── sync/         # vector-clock stamping and outbox buffering
├── model/        # entities, links, enums
├── state/        # Riverpod providers and wiring
└── ui/           # summary card, internals, settings, shared chat and voice input
```

## What the store forgets, and what it never forgets

**The user's own material is never deleted by retention** — captures, plans, day
summaries, directives, saved knowledge, reports and personalities are kept for
good, as are weekly totals, run history and ratings, and the record behind every
suggestion accepted or rejected.

What the app does forget is the machine's own working residue. Today that means
day-status events older than ninety days (keeping each day's last one) and the
assistant's own working notes older than six months. Deleting
an agent, or forgetting one of those events, now also removes the copy the sync
pipeline kept on disk — previously those files outlived the delete. Tidying runs
in the background after start-up and is safe to interrupt.

The policy, what is deliberately kept and why, how it behaves across devices,
and why pruning the agent's own observations takes more than a `DELETE` are in
[agent persistence and sync](../../../knowledge/features/agents/persistence-and-sync.md).

## How it works

Design decisions behind the runtime are recorded in
[docs/adr/](../../../docs/adr).

The runtime architecture — wake orchestration, the append-only memory log and its
compaction, per-kind workflows, tool policy, the proposal lifecycle, and the UI
choreography — is documented in the knowledge bundle:

**→ [knowledge/features/agents/](../../../knowledge/features/agents/)**
