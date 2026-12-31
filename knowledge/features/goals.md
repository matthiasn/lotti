---
type: Feature Module
title: Goal Agents — Runtime
description: Goal-driven agents — the deterministic Phase A tier evaluating criteria into convergent daily registers, and the lease-elected Phase B LLM tier consuming escalation wakes through the eval-graduated contract.
resource: ../../lib/features/goals
tags: [goals, agents, runtime, wake, evaluation]
status: draft
generated: { by: claude-code/opus-5.6, at: 2026-12-31T14:45:00Z }
stale_after: 2027-06-13
sources:
  - id: goals-src
    resource: ../../lib/features/goals
    title: Goals feature source
    last_modified: 2026-12-13
  - id: off-track-alert
    resource: ../../lib/features/goals/service/goal_off_track_alert_service.dart
    title: GoalOffTrackAlertService — the OS-alert projection of a slip
    last_modified: 2026-09-16
  - id: adr-0073
    resource: ../../docs/adr/0073-goal-off-track-alerts-on-the-os-channel.md
    title: ADR 0073 — Goal off-track alerts on the OS channel
    last_modified: 2026-09-16
  - id: phase-a
    resource: ../../lib/features/goals/runtime/goal_agent_phase_a.dart
    title: GoalAgentPhaseA — the deterministic tick
    last_modified: 2026-08-17
  - id: signal-reader
    resource: ../../lib/features/goals/evaluation/goal_signal_reader.dart
    title: GoalSignalReader — journal-backed daily aggregates
    last_modified: 2026-10-14
  - id: daily-briefing
    resource: ../../lib/features/goals/workflow/goal_daily_briefing.dart
    title: The daily briefing — due rule, previous-briefing facts, instruction
    last_modified: 2026-10-14
  - id: today-briefing
    resource: ../../lib/features/goals/logic/goal_today_briefing.dart
    title: The stored next-steps reader and the report-to-spec rule
    last_modified: 2026-12-16
  - id: goal-home
    resource: ../../lib/features/goals/logic/goal_home.dart
    title: Where a goal sits on the Goals page today, and its count
    last_modified: 2026-12-17
  - id: goal-surface
    resource: ../../lib/features/goals/model/goal_surface.dart
    title: A goal surface — the A2UI message that names goals by block
    last_modified: 2026-12-17
  - id: goal-block-catalog
    resource: ../../lib/features/goals/ui/a2ui/goal_block_catalog.dart
    title: The goal blocks, each with a drawn and a spoken form
    last_modified: 2026-12-17
  - id: goal-today-session
    resource: ../../lib/features/goals/ui/pages/goal_today_session_page.dart
    title: Go through goals — one question per goal that needs the user
    last_modified: 2026-12-17
  - id: goal-today-session-rules
    resource: ../../lib/features/goals/logic/goal_today_session.dart
    title: Which goals the session asks about, and when it is offered
    last_modified: 2026-12-17
  - id: charter
    resource: ../../lib/features/goals/logic/goal_charter.dart
    title: The charter — selection under budget, FACTS section, policy
    last_modified: 2026-10-18
  - id: briefing-language
    resource: ../../lib/features/goals/logic/goal_briefing_language.dart
    title: The briefing language — chosen, else the journal's, and the FACTS line
    last_modified: 2026-11-06
  - id: adr-0158
    resource: ../../docs/adr/0158-goal-agents-write-in-a-language-the-goal-names.md
    title: ADR 0158 — Goal agents write in a language the goal names
    last_modified: 2026-11-06
  - id: charter-card
    resource: ../../lib/features/goals/ui/charter/goal_charter_card.dart
    title: About this goal — the charter on the goal page, and its sheet
    last_modified: 2026-10-18
  - id: adr-0140
    resource: ../../docs/adr/0140-a-goal-is-constituted-by-its-charter-entries.md
    title: ADR 0140 — A goal is constituted by its charter entries
    last_modified: 2026-10-18
  - id: goal-knowledge
    resource: ../../lib/features/goals/workflow/goal_knowledge.dart
    title: Goal facts — remember_goal_fact, the confirm rule, the FACTS section
    last_modified: 2026-10-19
  - id: adr-0141
    resource: ../../docs/adr/0141-a-goal-agent-keeps-a-fact-only-from-the-users-own-turn.md
    title: ADR 0141 — A goal agent keeps a fact only from the user's own turn
    last_modified: 2026-10-19
  - id: memory-search
    resource: ../../lib/features/goals/workflow/goal_memory_search.dart
    title: GoalMemorySearch — recall over check-ins, chat and observations
    last_modified: 2026-12-20
  - id: user-voice
    resource: ../../lib/features/goals/logic/goal_user_voice.dart
    title: The userVoice block — selection, own-words stand-in and history line
    last_modified: 2026-12-20
  - id: goal-repository
    resource: ../../lib/features/goals/repository/goal_repository.dart
    title: GoalRepository — the journal reads a goal's agent wakes with
    last_modified: 2026-12-20
  - id: shared-memory-search
    resource: ../../lib/features/agents/memory/memory_search.dart
    title: The shared memory-search tool — schema, parsing, rendering
    last_modified: 2026-10-18
  - id: checkin-sheet
    resource: ../../lib/features/goals/ui/checkins/goal_checkin_composer.dart
    title: GoalCheckInComposer — the written check-in sheet
    last_modified: 2026-11-29
  - id: checkins-section
    resource: ../../lib/features/goals/ui/checkins/goal_checkins_section.dart
    title: GoalCheckInsSection — the page's check-ins, heading and rail preview
    last_modified: 2026-11-29
  - id: goal-create-menu
    resource: ../../lib/features/goals/ui/goal_create_menu.dart
    title: showGoalCreateMenu — the bar's + menu
    last_modified: 2026-11-29
  - id: goal-action-bar
    resource: ../../lib/features/goals/ui/goal_action_bar.dart
    title: GoalActionBar — mic, write and + on the shared recording row, with the agent's question
    last_modified: 2026-11-29
  - id: action-bar-recording
    resource: ../../lib/features/speech/ui/widgets/recording/action_bar_recording.dart
    title: ActionBarRecording — the sticky bars' recording row
    last_modified: 2026-11-29
  - id: checkin-duration
    resource: ../../lib/features/goals/ui/checkins/goal_checkin_duration.dart
    title: A check-in's time — label, picker, beat chip
    last_modified: 2026-10-14
  - id: evaluator
    resource: ../../lib/features/goals/evaluation/goal_progress_evaluator.dart
    title: GoalProgressEvaluator — pure criteria-tree fold
    last_modified: 2026-08-16
  - id: policy
    resource: ../../lib/features/goals/evaluation/goal_track_policy.dart
    title: GoalTrackPolicy — status derivation rules
    last_modified: 2026-08-12
  - id: vocabulary
    resource: ../../lib/classes/goal_criterion.dart
    title: GoalCriterion tree (shared vocabulary in lib/classes)
    last_modified: 2026-08-17
  - id: trigger-tokens
    resource: ../../lib/classes/goal_trigger_tokens.dart
    title: Goal trigger tokens — cadence, escalation, baseline, report-refresh
    last_modified: 2026-08-13
  - id: goal-service
    resource: ../../lib/features/goals/service/goal_agent_service.dart
    title: GoalAgentService — lifecycle, subscriptions and report automation
    last_modified: 2026-08-18
  - id: progress-vocabulary
    resource: ../../lib/classes/goal_progress_models.dart
    title: Persisted per-dimension progress vocabulary
    last_modified: 2026-08-09
  - id: workflow
    resource: ../../lib/features/goals/workflow/goal_agent_workflow.dart
    title: GoalAgentWorkflow — the Phase B LLM tier
    last_modified: 2026-12-20
  - id: spec-revision
    resource: ../../lib/features/goals/service/goal_spec_revision_service.dart
    title: GoalSpecRevisionService — spec revisions and banner retirement
    last_modified: 2026-12-13
  - id: contract
    resource: ../../lib/features/goals/workflow/goal_agent_contract.dart
    title: Goal-agent contract (eval-graduated prompt + tools)
    last_modified: 2026-12-18
  - id: strategy
    resource: ../../lib/features/goals/workflow/goal_agent_strategy.dart
    title: GoalAgentStrategy — Phase B conversation and tool dispatch
    last_modified: 2026-12-18
  - id: announced-actions
    resource: ../../lib/features/goals/workflow/goal_announced_actions.dart
    title: GoalAnnouncedActions — the extra turn for calls a reply announced
    last_modified: 2026-12-18
  - id: facts-renderer
    resource: ../../lib/features/goals/workflow/goal_facts_renderer.dart
    title: GoalFactsRenderer — the JSON fence Phase B consumes
    last_modified: 2026-12-20
  - id: chat-service
    resource: ../../lib/features/goals/service/goal_chat_service.dart
    title: GoalChatService — durable turns and lease-elected recovery
    last_modified: 2026-09-24
  - id: tla-chat
    resource: ../../specs/tla/GoalChatReply.tla
    title: TLA+ model of who answers a goal chat message
    last_modified: 2026-09-24
  - id: adr-0069
    resource: ../../docs/adr/0069-model-checked-scheduled-wake-leases.md
    title: ADR 0069 — Model-checked scheduled-wake leases and chat recovery
    last_modified: 2026-09-24
  - id: chat-history
    resource: ../../lib/features/goals/service/goal_chat_history_service.dart
    title: GoalChatHistoryService — bounded dialogue and orphan recovery
    last_modified: 2026-08-18
  - id: checkin-compactor
    resource: ../../lib/features/goals/service/goal_checkin_compactor.dart
    title: GoalCheckInCompactor — bounded user-voice distillation
  - id: checkin-weight
    resource: ../../lib/features/goals/model/goal_checkin_weight.dart
    title: GoalCheckInWeight — check-ins as context or as the goal's substance
  - id: checkin-reflection
    resource: ../../lib/features/goals/workflow/goal_check_in_reflection.dart
    title: Which shown check-ins the standing report has not reflected
  - id: report-instructions
    resource: ../../lib/features/goals/workflow/goal_report_instructions.dart
    title: Why a wake must report — refresh cause, appended text, forced retry
  - id: adr-0143
    resource: ../../docs/adr/0143-a-goal-agent-answers-what-the-user-said.md
    title: ADR 0143 — A goal agent answers what the user said
    last_modified: 2026-08-18
  - id: adr-0151
    resource: ../../docs/adr/0151-the-user-says-whether-a-goals-check-ins-are-its-substance.md
    title: ADR 0151 — The user says whether a goal's check-ins are its substance
  - id: checkin-weight-switch
    resource: ../../lib/features/agents/ui/agent_switch_row.dart
    title: AgentSwitchRow — the goal form's "I'll answer what you tell me" switch
  - id: adr-0152
    resource: ../../docs/adr/0152-a-reflection-names-the-check-ins-it-answers.md
    title: ADR 0152 — A reflection names the check-ins it answers
  - id: adr-0145
    resource: ../../docs/adr/0145-a-goal-holding-an-unknown-criterion-is-fenced-not-judged.md
    title: ADR 0145 — A goal holding an unknown criterion is fenced, not judged
  - id: adr-0146
    resource: ../../docs/adr/0146-a-goal-agent-asks-and-keeps-what-matters.md
    title: ADR 0146 — A goal agent asks, and keeps what matters
  - id: adr-0147
    resource: ../../docs/adr/0147-a-question-banner-names-its-subject-behind-the-private-switch.md
    title: ADR 0147 — A question banner names its subject behind the private switch
  - id: goal-question
    resource: ../../lib/features/goals/workflow/goal_question.dart
    title: The agent's own question — when it may ask, and how it lands
  - id: observation-recall
    resource: ../../lib/features/goals/workflow/goal_observation_recall.dart
    title: Which observations a wake reads — recent plus critical
  - id: checkin-compaction-strategy
    resource: ../../lib/features/goals/logic/goal_checkin_compaction_strategy.dart
    title: GoalCheckInCompactionStrategy — the seam the compaction eval measures across
    last_modified: 2026-09-04
  - id: compaction-eval
    resource: ../../docs/evaluations/goal_agent_models/compaction.md
    title: Check-in compaction evaluation — full vs truncate vs hierarchical
    last_modified: 2026-08-27
  - id: goal-agent-evals
    resource: ../../docs/evaluations/goal_agent_models/README.md
    title: Goal-agent model evaluation run book and results
    last_modified: 2026-08-27
  - id: tool-dispatcher
    resource: ../../lib/features/goals/workflow/goal_tool_dispatcher.dart
    title: GoalToolDispatcher — proposal persistence and spec revision routing
    last_modified: 2026-08-12
  - id: create-edit
    resource: ../../lib/features/goals/ui/pages/create_goal_agent_page.dart
    title: Goal create/edit flow — three-step creation, one-page editing
    last_modified: 2026-09-05
  - id: unified-goals-page
    resource: ../../lib/features/goals/ui/pages/unified_goals_page.dart
    title: UnifiedGoalsPage — flag-gated Goals + Habits merge (phase 1)
    last_modified: 2026-12-04
  - id: health-refresh
    resource: ../../lib/features/goals/service/goal_health_refresh_service.dart
    title: GoalHealthRefreshService — pulling health signals forward on entry
    last_modified: 2026-08-31
  - id: progress-card
    resource: ../../lib/features/goals/ui/goal_progress_card.dart
    title: GoalProgressCard — habit grids, signal series and the day-track grid
    last_modified: 2026-09-05
  - id: metric-series
    resource: ../../lib/features/goals/logic/goal_metric_series.dart
    title: Goal metric day-series maths, shared by the cards and the sheet
    last_modified: 2026-08-31
  - id: goal-routes
    resource: ../../lib/utils/goal_routes.dart
    title: goal route helpers — every goal page path under /goals
    last_modified: 2026-08-18
  - id: measurable-capture
    resource: ../../lib/features/goals/service/goal_measurable_capture_service.dart
    title: Approval-gated measurable capture from goal chat
    last_modified: 2026-08-12
  - id: assessments
    resource: ../../lib/features/goals/service/goal_assessment_service.dart
    title: Separate daily assessment ledger
    last_modified: 2026-08-29
  - id: sync-dispatcher
    resource: ../../lib/features/goals/sync/goal_signal_sync_dispatcher.dart
    title: GoalSignalSyncDispatcher — the sync blind-spot bridge
    last_modified: 2026-11-07
  - id: adr-0054
    resource: ../../docs/adr/0054-deterministic-first-two-tier-wakes.md
    title: "ADR 0054: Deterministic-First Two-Tier Wakes"
    last_modified: 2026-08-08
  - id: chat-composer
    resource: ../../lib/features/agents/ui/chat/agent_chat_view.dart
    title: AgentChatView — voice-enabled goal chat composer
    last_modified: 2026-09-12
  - id: recorder-controller
    resource: ../../lib/features/agents/ui/chat/chat_recorder_controller.dart
    title: ChatRecorderController — shared voice recorder
    last_modified: 2026-09-12
  - id: adr-0068
    resource: ../../docs/adr/0068-model-checked-agent-convergence.md
    title: ADR 0068 — Model-checked convergence of synced agent entities
    last_modified: 2026-09-24
  - id: version-heads-spec
    resource: ../../specs/tla/VersionHeads.tla
    title: TLA+ model of version rows and their head
    last_modified: 2026-09-24
  - id: goal-follow
    resource: ../../lib/features/goals/service/goal_follow_service.dart
    title: GoalFollowService — one goal's done day wakes the goals that follow it
    last_modified: 2026-12-04
  - id: goal-tasks
    resource: ../../lib/features/goals/repository/goal_task_repository.dart
    title: GoalTaskRepository — the tasks serving a goal, and the goals a task serves
    last_modified: 2026-12-16
  - id: goal-next-step
    resource: ../../lib/features/goals/service/goal_next_step_service.dart
    title: GoalNextStepService — the task added on the goal page, and the accepted proposal
    last_modified: 2026-12-16
  - id: adr-0194
    resource: ../../docs/adr/0194-a-goal-link-ties-a-task-to-the-goal-it-serves.md
    title: ADR 0194 — A goal link ties a task to the goal it serves
    last_modified: 2026-12-16
  - id: adr-0196
    resource: ../../docs/adr/0196-goal-blocks-are-one-catalog-seen-and-heard.md
    title: ADR 0196 — Goal blocks are one catalog, seen and heard
    last_modified: 2026-12-17
  - id: adr-0201
    resource: ../../docs/adr/0201-a-check-in-is-about-a-day-and-the-agent-offers-to-mark-it.md
    title: ADR 0201 — A check-in is about a day, and the agent offers to mark it
  - id: adr-0251
    resource: ../../docs/adr/0251-a-daily-check-in-counts-once-it-is-confirmed.md
    title: ADR 0251 — A daily check-in counts once it is confirmed
    last_modified: 2026-12-31
  - id: goal-checkin-panel
    resource: ../../lib/features/goals/logic/goal_checkin_panel.dart
    title: The daily check-in panel — its days, its stage and what waits
    last_modified: 2026-12-31
  - id: adr-0203
    resource: ../../docs/adr/0203-a-goal-is-behind-only-on-what-it-missed.md
    title: ADR 0203 — A goal is behind only on what it missed
  - id: adr-0204
    resource: ../../docs/adr/0204-a-reply-takes-back-what-the-wake-could-not-do.md
    title: ADR 0204 — A reply takes back what the wake could not do
    last_modified: 2026-12-21
---

# Goal Agents — Runtime

One long-lived agent per user goal (ADR 0053), built deterministic-first
(ADR 0054): the invariant is that **a tick that changes nothing costs €0
and writes no messages**. Phase A is the model-free tier that runs on
every wake; Phase B is the lease-elected LLM tier that consumes the
escalation wakes Phase A arms, speaking the contract that was validated
in the eval harness *before* this runtime existed (the prompt and tool
definitions live in `goal_agent_contract.dart` and the eval suite imports
them — one artifact, zero drift). A Phase B wake is **one response**: after its tool calls the loop sends no further turn (`GoalAgentStrategy.getContinuationPrompt`, [ADR 0199](../../docs/adr/0199-a-goal-wake-makes-the-calls-its-reply-announces.md)), and the prompt's closing lines say so, since a model that makes one call per turn otherwise makes the first of several and loses the rest (Mistral 5, [evaluation](../../docs/evaluations/2026-12-18_mistral_5_nano_flash.md)). The exceptions take one more turn each: a batch that searched memory, to read what it recalled, and a reply whose `announcedActions` names a write tool the wake offered but has not made, to make it (`GoalAnnouncedActions`, once a wake). A reply that names a tool the wake did not offer gets that turn to send the whole reply again without the claim, and the first is dropped at once with any text beside it: if no new one comes, the reply is forced as for a silent wake ([ADR 0204](../../docs/adr/0204-a-reply-takes-back-what-the-wake-could-not-do.md)); banner tools are left out. A reply that announces nothing missing ends the wake with no added request. The banner surface, unified Goals tab,
rolling progress detail, and the first durable two-way chat slice are
on by default; the `enable_unified_goals` flag (Settings → Sections) hides
them ([ADR 0197](../../docs/adr/0197-goal-coaching-is-on-by-default.md)).

## Runtime flow

![Runtime flow](diagrams/goals-1.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["PA","PB"]}
    subgraph triggers [Triggers — every device]
        SIG[localUpdateStream signals\nleaf dataTypes, habitIds,\nmeasurable ids] --> ORCH[WakeOrchestrator\nsubscription match]
        LOCALTIME[local tracked-time mutation] --> STALE[advance report-stale watermark\nno wake]
        SYNC[syncUpdateStream] --> DISP[GoalSignalSyncDispatcher]
        CAD[cadence ScheduledWakeEntity\nworkspace goal-cadence,\ndaily at 06:00 local,\ntrigger token goal-cadence] --> MGR[ScheduledWakeManager]
        CHAT[Goal chat composer] --> STORE[persist user message + payload]
        STORE --> USERWAKE[manual userMessage wake\nmessage id trigger token]
        STORE --> RECOVER[recovery record goal-chat:messageId\ndue in 30 min, lease-elected,\nconsumed by the answering wake]
        RECOVER --> MGR
        STORE --> OFFER{explicit linked\nmeasurable quantity?}
        OFFER -- yes --> REVIEW[editable record offer\naccept rows or dismiss]
        REVIEW -- accept --> MEASURE[existing MeasurementEntry path]
        REVIEW --> CAPTURELOG[durable capture decision\nsource message + entry ids]
        REFLECT[detail day reflection] --> ASSESS[append assessment action\nspec id + overall/per-dimension rating]
        DAYEDIT[Goal detail day cell\nsuccess or missed] --> HABITWRITE[existing habit completion\npersistence path]
        HABITWRITE --> SIG
        REFRESH[Update now\ngoal-report-refresh] --> REFREG[persist deterministic register\nwithout duplicate escalation]
        MEASURE --> SIG
    end
    ORCH --> PA[GoalAgentPhaseA.execute]
    DISP --> SYNCROUTE{bounded signal — incl. the goal row\nof a check-in-time goal — or\ntracked-time mutation?}
    SYNCROUTE -- bounded --> PA
    SYNCROUTE -- tracked time --> STALE
    MGR --> PA
    MGR -- unanswered chat recovery,\none elected device --> PB
    PA --> HEAD[spec head → active version\nno head = clean no-op]
    HEAD --> REARM[re-arm cadence\nrecurrence by re-arm]
    REARM --> READ[GoalSignalReader\njournal → GoalSignalWindow]
    READ --> EVAL[GoalProgressEvaluator\n+ GoalTrackPolicy]
    EVAL --> REG[upsert goalProgress register\ngoal_progress:agent:evaluation-day\nrecompute, never accumulate]
    REG --> ALERT{persisted status\ntransition, or\ntoday's part done?}
    ALERT -- "into a slip" --> ARM[GoalOffTrackSink.arm\nafter the transaction — one\nalert per slip, next 09:00]
    ALERT -- "out of one,\nor today's part done" --> CLEAR[GoalOffTrackSink.clearFor\nretracts the open alert]
    REG --> MATERIAL{a status the standing report\ndoes not state, a register change,\neligible banner expiry, a write to\nthe goal row of a check-in-time goal,\nor the cadence tick with no report\nfor the day — the daily briefing?}
    MATERIAL -- no --> DONE[return — the €0 no-op]
    MATERIAL -- yes --> STALE2[advance report-stale watermark]
    STALE2 --> AUTO{automatic report\nupdates enabled?}
    AUTO -- no --> DONE
    AUTO -- "status, banner\nor daily briefing" --> ESC[arm escalation wake\ngoal-escalation:periodKey,\nperiod-derived UTC deadline,\nlease-elected, same txn\nas the register]
    AUTO -- "evidence only" --> DEFER[local goal-report-refresh job\n120-second visible countdown\nfirst deadline wins]
    DEFER --> DPA[GoalAgentPhaseA\ndeferred refresh trigger]
    DPA --> ESC
    ESC --> NUDGE[nudge ScheduledWakeManager\nrequestCheck on arming device]
    NUDGE --> ROUTE{escalation trigger token\non the wake?}
    ROUTE -- no --> PA
    ROUTE -- yes --> PB[GoalAgentWorkflow — Phase B\nsame derivation as Phase A]
    USERWAKE --> PB
    REFREG --> PB
    CHECKIN[check-in linked to the goal\nJournalAudio / JournalEntry] --> CHECKINSTALE[mark report stale\nGoalCheckInNotifier — a wake only\nfor a substance goal, below]
    CHECKIN -- "goal measures check-in time or its\ncheck-ins are its substance:\nits goal row is an immediate token;\na substance goal's Phase A refreshes\nthe report even when no number moved\n(ADRs 0143, 0151)" --> ORCH
    PB --> COMPACT[automatic report wake only:\ncompact pending check-ins\nminimal reasoning, ≤500 output tokens,\nkeyed by agentId+entryId]
    COMPACT --> FACTS[GoalFactsRenderer\nJSON fence: language, goal, charter, evaluation,\nreporting, ads, personaTone,\nrecent dialogue + userVoice, new\ncheck-ins marked sinceLastReport\ntarget ≤6k tokens; a check-in with no\nsummary as said, ≤300 tokens]
    FACTS --> INPUT{Existing chat turn?}
    INPUT -- yes --> CONV[one bounded conversation\nexplicit setup, Settings fallback,\ntemperature 0, 10-tool contract]
    INPUT -- no --> INPUT_HEAD{Spec still valid inside\nthe input transaction?}
    INPUT_HEAD -- no --> DONE
    INPUT_HEAD -- yes --> SAVE[Save FACTS payload and system message together]
    SAVE -- "write or outbox failure\non a consumed escalation" --> RETRY[Try to re-arm the escalation\nLog any scheduling failure]
    SAVE -- success --> CONV
    CONV --> OUT[one transaction:\nreport+head, goalNudge writes,\nobservations, revision ChangeSet,\nvisible reply_to_user carrier]
    OUT --> REWORD[AgentAlertCopy.restate — after the txn,\nonly for a banner this wake created:\nthe armed alert in the banner's words,\nopt-in, ADR 0074]
    OUT --> FRESH{current report head advanced\nand no watched timer active?}
    FRESH -- yes --> REPORTDONE[clear report-stale watermark]
    FRESH -- no --> STAY[keep report stale]
```

</details>

For non-chat wakes, `_persistFacts` reads the head inside the transaction
that saves the prompt. The output transaction repeats the same check after
inference. A missing head stops all writes in either transaction. An active
version must still be the head. A delayed escalation can record history for
the superseded version that armed it while the goal still exists. A rejected
head check ends the wake successfully. If the FACTS transaction or deferred
outbox flush fails, the wake stops before starting a conversation and tries
to re-arm any consumed escalation. If the scheduling write also fails,
`rearmConsumedEscalation` logs that error and the retry is not guaranteed.

Goal workflow execution and model summaries share `ProfileResolver.resolveStandalone`:
typed setup, legacy agent profile, then the device's Settings default. The
validated `glm-5.2` built-in remains only when no Settings default was selected.
See [profile resolution](ai/profile-resolution.md) for failure and precedence rules.


## The OS alert for a slipped goal

The banner dock is the goal's primary attention channel (ADR 0055) and needs
the app open. ADR 0073 adds the case it cannot cover — the device the user is
not holding — the way ADR 0059 did for people: a durable inbox row that the
notifications feature projects to an OS alarm, produced by the deterministic
tier on the [producer contract](notifications.md#producers-share-one-episode-contract).

- **Phase A is the producer, and only a persisted status transition — or a
  day whose part is done — projects.** After `persistDerivation` commits —
  never inside its transaction, since the alert row lives in
  `notifications.sqlite` behind its own vector-clock scope — a transition
  *into* a slip calls `GoalOffTrackSink.arm`; a transition out of one calls
  `clearFor`, and so does every tick on which today's part is done
  (`GoalWakeFacts.todayPortionMet`). A slip is `automaticGoalAdEligible`, the
  banner's own predicate, so the two channels never disagree. An unchanged
  slip projects nothing (one alert per slip), and a fenced write projects
  nothing (the revision's tick judges again).
- **The episode is the transition day and the baseline it left.**
  `GoalOffTrackAlertService` keys the row by the derivation's `periodKey` of
  the tick that transitioned plus the status it slipped *from*, links it
  to the *agent* (what the goal detail route is keyed by), and arms it for
  the next 09:00 local — calendar components, not a Duration. Recovery,
  achievement, a data gap and `deleteGoalAgent` all reach `clearFor`, which
  is what cancels the alarm.
- **Copy is deterministic and content-minimal by default**: the goal's title
  and a fixed line, from the ARB catalogs, baked in the arming device's
  locale. With `notify_agent_copy` on, the wake that created the banner may
  restate the armed row in the banner's own words afterwards (ADR 0074, the
  `REWORD` step above); the deterministic row is what exists until then and
  what stays when the switch is off.

**A banner dismissal does not cancel an already-armed alert.** "Not today" is
written to the nudge row, which wakes no goal tick, so an alert armed at 06:00
for 09:00 still fires after an 08:00 dismissal. The sink is where a dismissal
handler would retract it; that wiring is a follow-up.

## Invariants

- **Convergence over coordination.** The register row id is deterministic
  per `(agentId, evaluation-day)`; every device recomputes the same
  content from the same journal, so concurrent Phase A runs converge
  instead of duplicating. A recompute over a synced row carries that
  row's vector clock forward — dropping it would make the write causally
  concurrent with its own input. Carrying the clock means a write dominates
  the row it builds on, so four rules keep that from burying evidence,
  each model-checked in `specs/tla/GoalRegister.tla` ([ADR 0082](../../docs/adr/0082-model-checked-goal-registers.md)):
  - **Runs of one goal take turns on a device** (`GoalAgentPhaseA.runExclusive`,
    shared by the orchestrator, the sync dispatcher and Phase B's report
    refresh). Interleaved, a run that read the journal first could commit
    last, over a later run that saw a fresh check-off.
  - **A commit builds only on the row and report its derivation read.** A
    peer's row that synced in mid-run, or a report published since, makes
    `persistDerivation` report `GoalPersistOutcome.stale`, and the run derives
    again (up to `goalPersistAttempts` times, then leaves the write to the next
    trigger; Phase B's report refresh ends without inference instead of
    publishing from a snapshot nobody committed).
  - **A run that would reproduce the row writes nothing**, and the cadence
    re-arm skips a record already pending for that tick: an unchanged run
    stamps no clock and syncs nothing.
  - **Startup recomputes every active goal**: `GoalRuntimeMaintenance` runs
    Phase A directly, not through the wake orchestrator, whose manual wake
    would clear the pending refresh deadline being restored beside it. Not
    awaited, so startup does not wait on every goal. The sync dispatcher's queue
    lives in memory, so a synced row applied just before a crash is otherwise
    evaluated by nobody that day.

  The residual is a device that recomputes from a journal still missing
  evidence and **never comes back**: its row dominates the better one it built
  on, and no peer can tell. A synced row is deliberately **not** a trigger:
  devices whose views legitimately differ — a private entry one device hides,
  a time zone that moves an entry to another day — would answer each other's
  rows forever, and every answer that escalates is a paid Phase B run. A
  device that returns heals the row by its startup recompute and the evidence
  that syncs in.
- **Transitions compare against the last persisted status** — today's own
  earlier row first, yesterday's otherwise — so an escalation wake that
  re-runs Phase A is a no-op, not a self-re-arming loop. **A report for today
  that states another status escalates too** (`GoalWakeFacts.reportContradicted`):
  a device whose journal was behind can run Phase B and report a status the
  day no longer has, while every register already carries the true one, so no
  device would ever see a transition. It needs a report written today under
  the same spec, so a Phase B that failed to write one is not retried on every
  tick.
- **Banner expiry can be LLM-worthy without a status transition.** Phase A's
  deterministic staleness sweep records an overdue active banner as expired.
  When the unchanged goal still qualifies for automatic copy (off track, or
  at risk on the initial/worsening path), that expiry re-arms the period's
  escalation so Phase B creates or reuses a replacement. Healthy expiry stays
  a EUR0 maintenance event.
- **A day whose part is done stands every status banner down for the rest
  of that day.** `goalTodayPortionMet` (`evaluation/goal_today_portion.dart`)
  re-runs the evaluator over today's slice of each leaf: a per-day target
  (`dailySumThenAverage`, `max`) against today's own value, a period total
  (`sum`) against its even per-day share, `count` against any value today, a
  habit quota against a credited day (the whole quota on a one-day window).
  A leaf whose window is already satisfied is done too; an `atMost` leaf
  never is, because a ceiling cannot vouch for a day that is not over.
  `automaticGoalAdEligible` is false while it holds, so the status — still
  window-driven — keeps reading off track or at risk, but Phase A's sweep
  retires every active status banner (`retireReason: "today's part done"`,
  question banners excepted, an overdue banner still expires), an expiry asks
  for no replacement, Phase B's persistence refuses creates and re-runs and
  its recovery retire names the same reason, and the OS alert is cleared.
  This is the relationship sweep's rule — a check-in satisfies the cadence and
  its banner retires — applied to goals. The next day starts a fresh part with
  nothing recorded, so the goal is eligible again. Phase B rebuilds
  `GoalWakeFacts` field by field from the derivation; the fact must be carried
  there, or `_adRequired` would force the model to write the banner Phase A
  just retired. An overdue escalation evaluates its own past day, yet the
  banners it retires or raises are the actual day's: `_deriveForWake`
  replaces the fact with `GoalAgentPhaseA.todayPortionMetAt` for the wake's
  real `now`, so a finished yesterday never takes down a day still open.
  Check-in minutes add up across devices, so the device that receives the
  recording which finishes today's part must judge it: for a goal that
  counts check-in time, `GoalSignalSyncDispatcher` treats the goal's own
  journal row — which a synced check-in's link notifies — as a bounded
  signal and runs Phase A, as a local check-in does through the
  subscription.
- **A reply with nobody to answer is unofferable too.** A wake with no
  pending user message is not handed `reply_to_user`. On such a wake
  `persistOutputs` reads only plain final prose and ignores the reply tool, so
  a call was paid for and discarded — and a model that took the offer posted
  the unsolicited status update the contract calls nagging. Interactive wakes
  keep it, including for `userAskedForBanner`. The eval runner mirrors the
  narrowing (`GoalAgentEvalScenario.replyToolOffered`), and its scorer already
  allowed the tool only when a message was pending, so the offered surface and
  the judged one now agree.
- **A blocked banner is unofferable, not merely forbidden.** Before the first
  inference of a scheduled wake, `GoalAgentWorkflow` drops `create_goal_ad` and
  `rerun_goal_ad` from the tool list whenever the deterministic tier has already
  ruled a banner out — `automaticGoalAdEligible` false, or a dismissal cooldown
  active. A tool absent from the wire cannot be called, so the prohibition needs
  no prompt compliance. The override is keyed on the deterministic request
  detector (`isExplicitGoalAdReplacementRequest`), not on "a message exists":
  merely being spoken to is not a request for a banner, and treating it as one
  left the ad tools on the wire for every dialogue turn — calls persistence
  discards anyway, since `interactiveAdRequested` gates the write on the same
  signal. A non-English request that the English heuristic misses is carried
  instead as data, by `reply_to_user(userAskedForBanner: true)`. The forced-ad
  repair path receives every tool, since it runs only where an ad is REQUIRED.
  The measurement that motivated this is
  in `docs/evaluations/goal_agent_models/README.md`: prompt wording could only
  trade ad over-creation against skipping ads policy demands, because the model
  was being asked to re-derive a decision the runtime had already made.
- **Banners are dirty-tracked against their evidence.** Phase B stamps a
  `factsDigest` (coarse status plus each dimension's actual value and
  satisfaction plus a hash of the exact health timestamps and values that the
  criterion's authored window can render at that evaluation reference,
  `goalFactsDigest`) into every minted or re-run banner's provenance. Phase A's
  sweep — which runs after derivation for exactly this reason — expires an
  active banner whose stamped digest no longer matches the current derivation,
  so a banner quoting "129/94" dies when a new reading or same-value backfill
  lands inside that model-facing window, and the expiry re-arms the escalation
  for replacement copy. A prior-period backfill that FACTS cannot expose leaves
  valid copy alone. Health
  signal subscriptions also advance the standing-report stale watermark
  directly because the persisted progress register intentionally contains
  aggregates rather than the full raw series.
  Two deliberate limits: the digest comparison only runs when the goal
  qualifies for automatic copy (never strip a banner that will not be
  re-minted), and same-day banners are exempt (their replacement would
  collide with the day's deterministic creation id in Phase B, and one
  automatic banner per day is the ceiling anyway). Banners minted before the
  stamp existed keep deadline-only expiry.
- **The report is dirty-tracked before inference.** A status transition,
  eligible banner expiry, or derivation that differs from today's persisted
  register (`goalRegisterDigest` vs `goalAggregateFactsDigest`) makes Phase A
  advance the durable report-stale watermark immediately. With automatic
  updates enabled, a status change or an eligible banner expiry arms the
  escalation in the register's own transaction (below); evidence that leaves
  the status alone queues one local `goal-report-refresh` job behind the shared
  120-second agent countdown instead. Bursts merge into the first job and keep
  its original deadline; they cannot postpone inference forever. The read
  card's menu exposes that deadline, *Update now* and *Skip next update* (which
  skips only the countdown); the page's menu holds the persisted
  automatic-updates switch. The first
  tick of a day is not "new data" (the window slid), and identical
  recomputation keeps the report fresh.
  **A direct identity write must ping `UpdateNotifications` itself.**
  `AgentSyncService.upsertEntity` does not notify; the wake path only appears
  to, because `WakeOutputWriter` pings separately after its own commit. So a
  user-initiated identity write — `GoalAgentService.updateAutomaticUpdates`
  toggling that switch — pings after its transaction commits, or
  `agentIdentityProvider` keeps its cached value and the switch renders the old
  state until the page is rebuilt from scratch, which reads as a switch that
  does not work.
- **An escalation commits with its register.** A status the report does not
  state arms the forced report-refresh escalation in the transaction that
  writes the register. It used to wait behind the device-local countdown, and
  a device that died in those two minutes took the escalation with it: its
  peers compared against the synced register, which already carried the new
  status, and saw no transition. When the countdown for evidence-only changes
  fires, its dedicated trigger re-enters Phase A and does the same. The
  escalation deadline is derived from the period (its UTC day key), never from
  the arming device's wall clock, so every device arming the same logical
  escalation writes an identical record and the concurrent resolver's
  later-deadline preference cannot resurrect a consumed wake. The scheduled
  wake's existing lease still elects the single device that spends inference.
  The record id is per period, so a second escalation the same day finds the
  first one's row (ADR 0069). Over a *pending* row it writes nothing — that
  escalation has not run yet, and rewriting it would drop a peer's claim and
  the baseline token. Over a *consumed* row it opens the next window: the
  consumed row's vector clock carried forward, due one millisecond after it.
  Both halves matter. A row rebuilt from a null clock at the period's fixed
  instant was concurrent with the peers' consumed copy and lost to it on every
  one of them, so the second escalation ran on the arming device alone, and on
  none if that device died; and a carried clock alone, at the same instant,
  still lost to a peer's late takeover claim of the first window, which is
  concurrent with it — the later deadline is what outranks every version of
  the consumed window (`specs/tla/ScheduledWakeLease.tla`).
- **Grace history is a consecutive, same-spec-version streak**: prior-row
  collection stops at the first missing day and at the first row computed
  under a superseded spec version.
- **Every criterion leaf is an accountable dimension.** A composite goal can
  combine any number of titled metric, measurable, habit, category-time, or
  label-time
  leaves through `allOf`, `anyOf`, or `atLeastCount`. Stable `criterionId`
  values connect each leaf to its persisted `GoalCriterionProgress` result in
  every period register: actual, target, ratio, satisfaction, sample count,
  pace feasibility, and coverage remain inspectable instead of disappearing
  into one overall score. The composite of the actions controls goal health,
  while its children retain the evidence for which dimension carried or missed
  it.
- **Measurements stand beside the status, never in it** ([ADR 0208](../../docs/adr/0208-measurements-apart-from-actions.md)).
  In an `allOf`, weight and blood pressure do not move the status
  ([rules](../architecture/success-semantics.md#actions-and-measurements)). Each
  has its own `GoalReadingVerdict`, worded by `ui/unified/goal_reading_words.dart`.
  Every surface that shows the status shows the reading worth saying as its
  `readingHint` ("On track · Blood pressure: above target"): the goal row, the
  goal page's header and the chat. A new place that shows the status needs the
  hint too, or it hides a high reading. There is no combined percentage. The
  completion rate chart appears only for a goal that is one habit.
- **A medicine is taken or skipped** (`HabitDefinition.isMedicine`,
  [habits](habits.md#a-medicine)). Its card has no weeks in a row, no days to
  recover and no "Missed", and no recovery hint shows on a goal that holds one.
- **Borrowed data semantics.** Leaf loading and day bucketing are delegated
  to the neutral [signals logic](../architecture/signals.md) (`SignalReader`,
  `signal_day_buckets.dart` in `lib/logic/signals/`), which habits share. Quantitative day totals follow the health
  charts' per-type aggregation (`cumulative_step_count` day total is the
  daily max), point-sample types keep the day's latest sample, habit days
  follow the habits UI's latest-completion-per-day collapse with
  success-only counting, measurable leaves reuse their authored data-type ids,
  and category time reuses the same category-attributed timer rows as Insights.
  Choice occurrence markers are excluded from numeric measurable evidence, so
  changing a measurable to choices cannot accidentally satisfy an older numeric
  goal with the stored marker value of one.
  A category-time leaf can enforce an `atLeast` or `atMost` number of hours and
  can clip every local day to an optional time band; a crossing band such as
  `21:30 → 07:00` spans midnight. Evaluation clips the current day at the
  evaluation instant, so future-dated entries never count as time already
  tracked. A live timer resolves category attribution through the same linked-
  task query as Insights and replaces its persisted prefix by entry id. Day
  keys re-stamp the local calendar date as midnight UTC. The goal agent must
  never disagree with the chart the user is looking at.
  A label-time leaf instead selects normalized `labeled` rows by stable
  `labelId`, across every category unless its optional `categoryId` narrows the
  match. It uses the same privacy, linked-task category attribution, overlap
  clipping, local-day splitting, optional daily time band, and interval-union
  rules as category time. Its daily aggregate is keyed by `criterionId`, so
  two criteria may watch the same label with different scopes or windows
  without sharing results.
- **Health FACTS preserve observations, not only aggregates.** Weight and
  systolic/diastolic blood-pressure criterion results keep `actual` as the
  deterministic rolling aggregate — quantized with the card's own display
  rule (`roundGoalAggregate` in `logic/goal_aggregate_rounding.dart`, shared
  with `formatGoalAggregate`) so the agent's report and the dimension card
  cannot quote two precisions of one number — and add a bounded
  `healthSeries` for the
  criterion's authored window and evaluation reference. Its ordered
  `observations` contain the newest 100 exact journal timestamps and values,
  `observationCount` and `observationsOmitted` disclose the wider series, and
  `latest` repeats the newest reading with deterministic `onTarget` and
  `isToday` flags relative to that evaluation day. It also classifies the
  reading as `completeOnTarget`, `measuredOffTarget`, or `notMeasuredToday`,
  while `latestChange` labels only the previous-to-latest movement relative to
  the authored direction. `evaluation.todayGuidance` indexes health logging
  complete today, health logging still needed today, and rolling habits behind,
  so Phase B does not have to infer today's actionability from unrelated
  aggregates. `evaluation.referenceIsCurrentDay` distinguishes a live
  evaluation from a delayed prior-day escalation; only the live case may call
  the evaluated day "today". Future samples and samples outside the criterion window are
  excluded. A delayed escalation therefore
  evaluates at the final representable microsecond before the encoded day's
  next local midnight: fractional-second samples at the boundary remain in the
  period, while its raw evidence cannot slide beyond the aggregate it explains.
  Phase B can
  describe the latest reading, direction and sparsity without inventing an
  intermediate measured value or overflowing a provider context; high-volume
  quantitative types such as steps remain aggregate-only.
  The journal query may reach the next local midnight for complete historical
  days, but the reader clips both quantitative aggregation and raw observations
  to the captured evaluation instant before either projection is built. A
  concurrent same-day write therefore appears in both representations on the
  next wake, never in only one side of the current FACTS.
- **Health level trends can be green before the threshold is crossed.** Weight
  and systolic/diastolic blood-pressure leaves use their latest observation per
  day and a rolling seven-day average. An unmet leaf with at least four sampled
  days is projected by a deterministic least-squares daily trend. When both the
  fitted slope and the earlier-vs-later sample means move in the authored
  direction and reach the target within 28 days, the leaf is on-track. This
  changes only the coarse status to green: `satisfied` remains false and a
  passed target date still resolves to off-track. Flat, wrong-way, slower,
  under-sampled, and unsupported metric trends receive no projection. FACTS
  includes the bounded projected days so Phase B can explain the verdict
  without recomputing it.
- **Pattern evidence is richer than the threshold.** Phase A reads only the
  bounded evaluation/lookback range. When Phase B actually runs, the same
  reader additionally loads every valid attributed session for a watched
  category since the goal agent was created, including sessions outside an
  optional cutoff band. FACTS unions overlaps per category and preserves
  sub-minute precision while summarizing the complete lifetime into bounded
  local-hour and weekday distributions. When that summary slice is full, the
  categories with the most tracked minutes are retained and the selected rows
  return to stable category-id order. FACTS then considers at most the 200
  most recent raw sessions with category, local start/end and duration before
  enforcing a serialized token slice. The raw session count
  remains available separately from the unioned duration. The coach can
  therefore notice late-night or clustering patterns without allowing one
  current model message to grow forever. Those signals are evidence only: the
  model may discuss them but cannot replace the deterministic per-dimension
  result.
  Label-time criteria add a parallel bounded evidence interface:
  `GoalSignalWindow.labelTimeEntriesByCriterion` carries counted entry
  segments with entry id, label id, resolved category, local start/end, and
  `entryText.markdown` (falling back to plain text for legacy entries).
  `GoalFactsRenderer` considers at most the newest 200 segments, then enforces
  a token slice over the serialized tail and clips each markdown field to its
  own allowance. Category raw sessions and lifetime summaries have separate
  slices, and the complete known high-volume FACTS payload targets 6,000 input
  tokens so the system prompt, tools and dialogue retain room in the wake
  budget. Total/omitted counts disclose the wider evidence. Their markdown is
  model-facing semantic evidence, so content changes
  participate in the facts digest even when the aggregate duration is
  unchanged.
- **Subjective assessment is a separate governance layer.** Deterministic
  `goalProgress` registers are recomputed from source and never carry a mutable
  opinion. `GoalAssessmentService` appends a durable action and payload for a
  user's Met/Improving/Mixed/Missed reflection, bound to the immutable spec
  version that was visible when it was recorded. Optional ratings use stable
  criterion ids; corrections append another record instead of rewriting
  measurement history. The payload also preserves whether the user rated
  directly or accepted a suggestion.

  **A recorded verdict outranks the measurement wherever both are shown.** The
  seven-day strip colours a day from `latestRatingsByDay`, falling back to the
  measured `DayMarkState` only where no verdict exists — the
  measurement is evidence about a day, the reflection is the user's ruling on
  it. Those lookups are scoped to the active `specVersionId`: spec versions are
  immutable and the history keeps them all, so an unscoped map would let a
  judgement of retired criteria colour a day under the current ones. Ties on
  `createdAt` break by record id so two devices cannot disagree.

  The same ruling reaches the habit cells. `latestDimensionRatingsByDay`
  reads a habit's own row (`dimensionRatings[criterionId]`) out of the
  latest record per day, and the detail page hands `GoalProgressCard` the
  history plus the spec id so each habit square wears its verdict over the
  measured outcome. Habits outside the goal pages get there through
  `goal_habit_watchers.dart` (see [day
  indicators](../architecture/day-indicators.md)).

  `improving` is the verdict a three-way split could not express — some of it
  missed, but the day moved the right way. It is newer than the shipped wire
  format, so `rating` carries the nearest legacy-decodable verdict (`mixed`)
  and `ratingV2` carries the real one: a client predating it discards any
  record whose rating it cannot decode, taking the note and per-dimension
  verdicts with it.

  `suggestedDayVerdict` proposes a starting point from the day's own evidence
  — deterministic, never a model call, because a suggestion that disagreed
  with the numbers printed above it in the same sheet would be worse than
  none. A day with no observations at all suggests nothing rather than
  Missed.
- **Conversation capture is offer-first and linked-source-only.**
  `parseGoalMeasurableRecordOffer` only recognizes an explicit positive
  quantity/unit pair for a `GoalCriterionMeasurable` in the active criteria
  tree. It does not infer from silence or from unlinked measurables. Ambiguous
  totals over multiple named recent days become editable estimated splits.
  `GoalRecordOfferCard` checks the journal for same-source/day conflicts before
  enabling a write; accepted rows go through `PersistenceLogic` as ordinary
  `MeasurementEntry` rows, while both acceptance and dismissal append a durable
  decision keyed by source message. The decision payload retains entry ids and
  agent name; progress maps those ids back to measured days and shows the quill
  provenance without creating a second measurement store.
- **Automatic Phase B is reachable only through the lease; direct chat and
  detail-page refreshes are explicit user wakes.** The orchestrator listens
  local-only. On sync, bounded habit/measured signals run Phase A directly,
  while category-time mutations only advance the receiving agent's durable
  report-stale watermark. Meaningful bounded evidence first becomes a local,
  workspace-scoped `goal-report-refresh` countdown. When it fires, its deferred
  trigger makes Phase A arm the synced `goal-escalation:<periodKey>` scheduled
  wake whose lease election picks exactly one device. Restart hydration
  reconstructs the local job with that trigger and workspace; Skip once clears
  only this pending refresh. Turning automation off cancels it but leaves the
  deterministic signal subscription live, and turning it back on schedules one
  catch-up when the standing report is absent or stale. A durable source chat
  turn instead carries a `goal-chat-message:<messageId>` trigger on a manual
  `userMessage` wake. The source exists before enqueue, the wake bypasses
  throttling, and no chat UI owns an inference loop. Once the turn is durable,
  `GoalChatService` sends `notifyUiOnly({agentId, agentNotification})` before
  it enqueues: the chat projection refreshes on the agent's notifications, and
  the wake sends one only after the reply is written, so waiting for it showed
  the user's own words late. Visible reply rows name
  that source through `AgentMessageMetadata.operationId`. Only the typing
  device answers a turn on sight (ADR 0069, `specs/tla/GoalChatReply.tla`).
  Before its wake it arms the turn's recovery record — a lease-elected
  `goal-chat:<messageId>` scheduled wake due `goalChatRecoveryGrace` (30
  minutes, three run caps) later — and the wake that answers the turn consumes
  it. If none does — the wake failed, the device died — the record falls due
  and the lease picks one device to answer. On startup, sync arrival and every
  pre-wake scan, runtime maintenance only makes sure the oldest source turn
  without a linked reply has such a record: it arms a missing one, or, after
  a recovery that did not answer, the next window, due when the last one's
  lease lapses (the same UTC instant on every replica) or a grace past a
  deadline the author consumed. It enqueues nothing itself, and the router
  answers a turn only on a wake carrying that turn's own
  `goal-chat-message:` token. Before this, maintenance on every device
  re-enqueued the turn and every goal wake answered the oldest pending one, so
  a peer's cadence tick answered a turn its author was still answering, with a
  second reply. Recovery scans the complete
  durable user/reply conversation rather than independently capped kind
  slices, which cannot omit only one side of an old pair. A chat wake whose
  turn is already answered does nothing — no inference and no writes — so a
  queued duplicate, or a recovery that fires after the reply synced in,
  cannot bill or mutate for the same turn again. Only content-bearing reply actions
  count as answers; payload-less `reply_to_user` tool traces remain internal.
  Legacy visible reply rows are paired to the nearest preceding unmatched user
  turn so upgrading does not replay already-answered messages. Update now uses
  a manual wake in the same report-refresh workspace, supersedes the pending
  countdown, persists the deterministic register from the prose snapshot, and
  routes to Phase B immediately even when the coarse status did not change.
- **Phase B re-derives, never trusts.** The workflow calls the same
  `deriveWakeFacts` Phase A used to arm the escalation and renders every
  number into the FACTS block; the prompt forbids the model to recompute.
  FACTS names a criterion by its `title` and never by the habit or measurable
  id behind it — those are UUIDs, and a model handed one writes it into prose.
  A criterion authored without a title (an older or hand-written spec) is
  titled after its entity at render time: the workflow collects the habit and
  data-type ids under the tree (`goalCriterionEntityIds`) and resolves them
  through the injected `GoalCriterionNameReader` (`GoalRepository.criterionNames`
  via `goalCriterionNameReaderProvider`; null without a journal stack). The
  read is contained like the user voice: a failure leaves the criterion
  unnamed, never fails the wake. Backfilling titles onto specs was rejected —
  it would write a new spec version per goal to fix a presentation gap.
  For supported health criteria, it explicitly distinguishes the rolling
  `actual` from the timestamped `healthSeries` anchored to
  `evaluation.reference`: when the latest reading is on target for that day,
  copy says the evaluated day's logging is complete, describes any lagging
  rolling average separately, and does not ask for another reading. A delayed
  wake names the evaluated date and makes no claim about current-day actions.
  `evaluation.measurements` (`goal_measurement_facts.dart`) carries each
  measurement's verdict, average, target and days with readings, with the policy
  to say them apart from the status. FACTS hold no `ratio`, and the contract
  forbids quoting attainment. A medicine in `habitDays` carries its own policy,
  no advice on a dose, and its criterion has no `daysToRecover`. When the habits
  cannot be read, no criterion has. Past the target date the status counts the
  measurements, and their policy says so
  ([ADR 0208](../../docs/adr/0208-measurements-apart-from-actions.md)).
  `update_goal_report` collects evaluated-period state, rolling standing,
  latest change, coverage, and actions as separate required slots; the strategy
  parses the same complete shape used by the eval classifier and assembles the
  localized model-authored sentences without injecting English headings.
  For multi-criterion goals, every applicable slot must cover every criterion:
  current values, rolling aggregates, previous-to-latest changes, and sample
  counts stay in their corresponding sections instead of being scattered.
  Evaluated-period and rolling-standing slots must be non-empty. Completeness
  is judged strictly, but the *rules* read a lenient view
  (`GoalStructuredReport.lenient`) so a report the parser refused is still
  checked for status tokens in prose (only the camelCase identifiers —
  `onTrack`, `atRisk`, `offTrack`, `insufficientData`; `recovering` and
  `achieved` are ordinary words a report may use) and for quoting the deterministic
  aggregates — a wake gets one forced report retry, and a rejection naming
  only the shape would let those rules ambush it. A status-token rejection
  quotes the sentence the token sits in rather than naming the token alone:
  across seven prose slots a model told only that `atRisk` was not prose
  resubmitted the identical report, so the retry fixed nothing. The token is
  still never sanitized away, since mapping it to English words would put
  English into every other catalog.

  Before parsing, a section the model wrote **beside** `report` instead of
  inside it is moved in, and `now`/`later` written beside `nextActions` inside
  the report are moved into it. Models split the report this way with every
  section present and correct, and the all-or-nothing parser refused the lot —
  9 of 30 compaction wakes on one model. A value already in the right place
  wins. A prose section missing from both places is still refused. An action
  list missing from both places counts as empty: `now` is a filter over
  authorized criteria and no rule requires an item, so an omitted list and
  `[]` persist the same report — and treating omission as refusal cost 4 of 30
  compaction wakes. `oneLiner`, which belongs beside `report`, is read from
  inside it when absent where it belongs. Structured
  current actions carry a criterion id and survive only when deterministic
  `healthLoggingNeededCriterionIds` authorizes that id, so a lagging rolling
  habit cannot create a current action item; delayed overdue evaluations expose
  no current-action ids at all.
  Policy rows P16 and
  P17 regress this distinction with the six-dimensional BP fixture; model
  results and context-shape experiments live in the goal-agent eval run book.
  After retiring a stale banner, the prompt asks the model to re-evaluate
  eligibility in the same wake, excluding the retired banner. If replacement
  is still required, reuse an eligible top-rated banner before generating one.
  The inference eval measures compliance before workflow recovery; the
  outcome eval exercises the production workflow, including its forced retry.
  A wake with zero tool calls is legal (the no-op policy row) — the
  strategy never nags for output. Two deterministic exceptions are forced
  with one forced retry each (`forcedToolChoiceFor` decides whether that retry
  may also pin `tool_choice`: DeepSeek answers a pinned choice with prose and
  an empty `tool_calls`, so for those models the retry sends the single tool
  and no pin): a wake missing its report where the status
  transitioned, the detail page requested a refresh, **or the pending chat
  message asked for the standing report itself to be rewritten**; and policy
  row P5 (offTrack, no fresh ad, no cooldown) or an explicit new-banner
  request missing its ad. The chat-rewrite path is deliberately NOT the
  detail page's refresh token: that token also persists the derivation and
  re-bases `previousStatus`, neither of which a rewrite of the standing text
  may do. Its trigger mirrors the banner path — an English intent heuristic
  over the pending message (plus a short affirmation following the agent's own
  offer to rewrite), a matching FACTS-block instruction, and the model's own
  tool call as the language-independent carrier — and an explicit refusal
  ("don't make the report shorter") suppresses it, because forcing a rewrite
  over a refusal destroys the report the user asked to keep. A first evaluation
  that lands at risk is also ad-eligible, so a newly created goal does not wait
  for a three-day trend before receiving its initial banner. The inference
  catalog carries a dedicated first-evaluation case; established restraint
  fixtures carry non-empty, non-worsening prior history.
  Interactive batches have a stricter publication fence: if any tool call is
  rejected, the wake fails before `persistOutputs`, including when the same
  model turn also supplied a plausible `reply_to_user` or a later accepted call
  to the same tool. A corrected call clears that rejection only in a later
  conversation turn. This keeps the retry state visible and prevents an
  accepted sentence from claiming that a rejected mutation succeeded.
- **Report freshness follows the durable standing head.** Producing report
  material or writing a historical report row is insufficient: the shared
  drain clears the stale watermark only when this wake actually advances the
  current report head. A report that includes a watched category or label
  timer's live
  elapsed prefix also remains stale, because in-memory timer ticks continue
  changing evidence without journal notifications.
- **The escalation carries its own baseline and period.** The wake record
  encodes the PRE-transition status as a `goal-baseline:<status>` trigger
  token (Phase A's register write hides it from any re-derivation, and a
  same-day double transition makes the prior-day row an insufficient
  reconstruction) and is evaluated at ITS period — a stale escalation
  resolves the spec version its register row recorded, and an older
  period never advances the current report head. A failed Phase B wake
  re-arms its escalation with a later deadline (the resolver's supported
  reschedule-beats-consume path), so a transient failure cannot orphan
  the period. Completed historical periods read category time through the next
  local midnight as an exclusive bound, so their final second is not lost;
  live periods remain clipped at the evaluation instant.
- **Ad contracts are enforced at persistence, not just in the prompt.**
  `persistOutputs` re-reads the nudge rows (a dismissal during inference
  must count), and suppresses creates/re-runs during the same-day dismissal
  cooldown, while a fresh active ad exists (ads retired in the same wake
  don't count — the P14 swap stays legal), and for duplicate brief
  digests. Automatic transition ads keep their period/baseline identity;
  chat-created replacements add the durable source message id so a retired
  transition ad cannot silently collide with the requested replacement.
  An affirmative chat request for a new banner is recognized from direct
  want/need/show language, replacement language, or a missing-banner report in
  the durable user message before inference. A short affirmation also qualifies
  when the immediately preceding visible assistant reply offered a banner.
  For every language, a typed create/re-run tool action on an interactive turn
  is the structured intent carrier and upgrades the same permission before
  persistence; the English heuristic is only the early force-action path.
  These interactive requests override
  the automatic dismissal cooldown and automatic health gates, and remain
  ad-eligible for the whole wake, so a recovering or healthy goal can serve
  explicitly requested positive copy without its persistence pass retiring the
  banner it just created. Negated
  requests, unrelated courtesy, and explanation prompts do not trigger that
  exception. The current active banner
  retires only after a sanitized, non-duplicate create or valid retired-ad rerun
  has been identified,
  so a replayed/invalid candidate cannot leave the goal bannerless. If the
  primary model replies with a cooldown refusal and omits the tool, the workflow
  forces `create_goal_ad` and withholds the now-contradictory refusal. A
  temporary-hide request instead calls `snooze_goal_ad` with any future instant
  carrying an explicit UTC marker or numeric offset, and an id from the
  active-ad subset (a retired reusable ad is not a snooze target): the same active nudge
  keeps its activation and rating history, stores typed current snooze state,
  appends timing evidence, disappears from the SHELL banner surfaces (the
  rotating dock and its reserved lane — the goal's own detail page keeps the
  banner with a return countdown, see the banner-surface invariant below),
  and returns to the dock
  when the active-banner provider reaches the deadline or reloads after it.
  Snooze extends the
  activation's `staleAt` past that reveal instant so the hidden interval cannot
  consume its remaining visible lifetime. A day dismissal likewise extends
  staleness past the next local midnight. A re-run clears current snooze and
  day-dismissal state but retains the historical timing evidence. Legacy
  provenance deadlines remain readable and are dual-written with typed snooze
  and day-dismissal state so mixed-version devices preserve the quiet period;
  a re-run clears that compatibility deadline. After a chat wake commits, the controller reads the persisted
  snooze deadlines into a short-lived local suppression map before invalidating
  the async projection; retained stale-while-revalidate data therefore cannot
  flash the hidden banner, and unrelated active banners remain visible.
  The three-day worsening requirement remains the automatic `atRisk` gate;
  an interactive `atRisk` wake that emits a structured create/rerun action
  honors the user's request while still enforcing duplicate-copy and stale-spec
  guards. Report prose passes
  `sanitizeAgentReportText`.
- **The goal spec never mutates in a wake.** `propose_goal_revision_v2`
  lands as a pending ChangeSet for user approval and persists the originating
  immutable spec version in its tool arguments; ad state is validated
  in-conversation against the ids the FACTS offered, and all outputs
  commit in one transaction.
- **Revision is approval-gated and conservative.** Accepting the proposal
  (`goalChangeSetConfirmationServiceProvider` → `GoalToolDispatcher` →
  `GoalSpecRevisionService`) applies the changes to the criteria tree via
  `applyGoalRevisionChanges` — which REJECTS anything ambiguous (two
  candidate leaves and no name, unparseable period/cadence, free-form
  `successCriteria` alone) rather than guessing — then supersedes every
  version still active (the current one, and any twin a disconnected device
  minted at the same ordinal), mints `v(n+1)` with full provenance (`authoredBy:
  goal_agent`, `diffFromVersionId`, the proposal's rationale) and moves
  the head in one transaction. Approval refuses the item when that persisted
  base version is no longer the current head, including proposals that arrive
  late from an offline peer. The v2 tool name is also the capability fence for
  mixed client versions: an older client does not recognize or apply it, while
  a current client rejects and auto-retracts legacy v1 proposals. Malformed or
  stale v2 proposals are deterministic failures and are likewise retracted,
  rather than restored to a pending state that can never succeed. A missing
  spec head or a head whose immutable version has not synced yet is transient,
  so that approval stays retryable instead of being retracted. Grace history
  resets naturally: Phase A's
  prior-row streak breaks at the version change. The revision service rechecks
  that the identity is still an active goal inside the serialized path;
  inactive details hide the approval card as well. After acceptance the
  signal subscription re-registers from the NEW criteria; on other
  devices the synced-in head triggers the same re-registration through
  the sync processor's identity re-offer. In the same transaction, the
  revision moves `draft`, `ready`, `active` and reusable `retired` banners
  to `superseded` when their `specVersionId` belongs to a version this
  revision supersedes. Untagged legacy banners follow the old head.
  Other tagged banners survive because sync can deliver a banner before
  its version arrives. Every pending
  `goal-escalation` wake is consumed, so a wake armed under the old spec
  cannot later spend inference on a transition the new goal never made.
  The immediate post-acceptance evaluation re-arms anything genuinely due.
- **Owner edits are versioned, never in-place.** The explicit edit route uses
  `GoalSpecRevisionService.reviseFromOwner` with the complete user-authored
  title, intention, persona name and criteria tree. It serializes against the
  current head, refuses a no-op or a save whose loaded base version is no
  longer the head, supersedes the current version and mints `v(n+1)` with
  `authoredBy: user` and `diffFromVersionId`. The create/edit UI
  rewrites rolling-seven-day habit and measurable leaves, the supported
  at-least rolling-average steps metric, and rolling-average weight plus
  systolic/diastolic blood-pressure leaves with either target direction. It
  also creates and edits category-time sums with a rolling-seven-day hour
  target and either direction, plus label-time sums with a daily hour target
  and either direction. The label-time category selector defaults to all
  categories and can narrow the criterion to one category; an existing
  optional category scope round-trips unchanged;
  `all`, `any`, and `atLeastCount` wrappers round-trip through an explicit
  composite-rule picker. Category-time leaves with a local time band, other
  health leaves, and opposite-direction step
  criteria are retained exactly and shown read-only. Supported trees retain
  authored leaf titles, composite wrappers and stable collision-free node ids.
  Manual mapping choices survive back-navigation while the intention is
  unchanged. A category-stream refresh adds newly available intention matches
  without resetting other manual signals or targets, and a manually removed
  category match stays suppressed until the user reselects it.
  **An edited intention re-maps additively, and an explicit deselection
  outranks the re-map.** Health signals the user unticked are remembered for
  the lifetime of the form: a re-map still offers them as unchecked
  suggestions but never re-seeds their targets, and re-selecting one clears
  the memory and restores its default target. The same rule already governs
  category- and label-time matches, so no back-edit of the statement can silently
  resurrect a signal the user removed.
  When an edited goal references a measurable that is now choice-based, save
  waits for the current measurable definitions and removes that obsolete
  numeric leaf and target before rebuilding criteria; the measurable is also
  excluded from numeric record offers.
  Signals added through the picker likewise stay on the card as unchecked rows
  once unticked, until the step is re-entered and the row order is re-frozen —
  deselecting is never a deletion the user has to undo through the picker. Saving validates
  category-time selections through a direct database snapshot that includes
  hidden rows, retaining an active private category if it disappears from the
  discovery stream while removing newly selected inactive or deleted
  categories. It likewise
  reconciles selected habits against the latest active-habit stream so a paused
  or removed habit cannot be minted into a dead criterion. After a minted edit,
  the runtime re-registers the new signal set and enqueues an immediate `goal
  revised` wake so the report and health do not describe the old spec.
- **Nudge accumulators are CRDTs.** Terminal retirement is monotonic in the
  concurrent resolver, and exposure counters (per-host G-counters),
  rating histories, append-only snooze and day-dismissal histories, and shown-at
  watermarks merge losslessly on concurrent sync — the labeled ad library and
  its timing evidence must survive whole-row LWW. Concurrent snoozes for the
  same activation keep the later quiet deadline while retaining both events;
  their staleness extensions merge by the later deadline so the selected
  reveal cannot immediately disappear as stale. Successive snooze requests in
  one model turn fold over the just-written row rather than the turn's initial
  snapshot. Both the choice-time and requested-return offsets are retained, so
  a daylight-saving transition cannot shift learned return-hour evidence;
  interaction-event ids deterministically de-duplicate the append-only
  histories across peers.
- **Calendar arithmetic is component-based** (`DateTime(y, m, d ± n)`),
  never `Duration` math, so DST transitions cannot shift the cadence hour,
  skip a prior-day register key, or truncate a 25-hour day's query range.
- **The cadence re-arm needs no carried clock; the escalation re-arm does.**
  A local write is resolved against the persisted row (ADR 0068), and one
  built from a null clock is concurrent with it. The cadence tick is re-armed
  from `now` after the last one fired, so its deadline is always later than
  the consumed tick's, and the later deadline wins. The escalation's next
  window shares the period's id and, before ADR 0069, its instant too — at
  one instant `consumed` wins, which is why it carries the consumed row's
  clock and moves one millisecond on.

## The visible layer (PR 5)

- **Banners**: procedural text banners per ADR 0058 — model-authored copy,
  code-owned animation presets (all degrade to plain text under reduced motion)
  and accent presets bound to design-system tokens. Since ADR 0059 the
  substrate itself is kind-agnostic and lives in `lib/features/nudges/`;
  `ui/goal_banner_card.dart` is the goal-owned surface on top of it. The
  register TINTS the accent (`nudgeBannerStyle`):
  one hue at graded washes (`SurfaceAlphas.washBorder/washChip/washControl`
  plus the `tint` fill) for the card fill, border, persona chip and CTA
  pill, so the banner's state reads before a word is (celebrate green,
  restart teal, nudge ember, roast the hand-authored `GoalAccentHues.neon`
  lime). Rendered in a single **shell-level dock** (`NudgeBannerDock`,
  mounted in `beamer_app.dart`) — one rotating slot at the bottom of the
  content region on desktop (beside the sidebar) and above the bottom nav
  on mobile. **Goal** banners appear on the main working tabs only (Tasks,
  DailyOS, Habits); the dock itself is kind-agnostic and other kinds carry
  their own surface gate, so the list here is goal-specific rather than the
  dock's — see [nudges](nudges.md) for `nudgeKindShowsOn` and the rotation
  state machine. One
  shared rotation state cycles every standing banner ~15s each; a fresh
  acknowledgment (a re-run) jumps the queue;
  hover/touch and app-backgrounding pause the cycle; the dock collapses to
  nothing when no tenant is speaking on the current surface. Every dock
  tenant NAMES its subject — the
  persona chip and a subject-title caption above the headline, on the desktop
  and compact (phone) docks alike, so the voice is never anonymous. The dock
  is mounted at the TOP of the shell, above the sidebar and the content, so it
  displaces what is below it rather than overlaying it. The goal detail page shows that goal's
  banners uncycled via `GoalBannerCard` directly — and applies NO snooze
  filter: snoozes, day dismissals and the optimistic local echo quiet the
  SHELL dock only (`nudgeBannerShellHiddenUntil`), while the page keeps the
  banner captioned with a live countdown until it returns to the bar
  (`goal-banner-shell-return-countdown`, the shared `WakeCountdownState`
  tick). Tapping a banner opens
  its goal's detail page (the banner→conversation flow); the star button
  — rendered only while an outcome is due — opens the per-activation
  rating prompt (one outcome per activation, skips count). Snooze is the
  prominent visibility action and opens fixed 1/3/6/8-hour choices as
  compact secondary duration chips. The
  de-emphasized final action dismisses the banner only for the current local
  calendar day; there is no direct X or swipe-to-dismiss shortcut.

  **The channel itself is not this feature's.** ADR 0059 generalized the dock,
  its rotation, the shared visibility contract, the snooze/rating sheets,
  exposure metering and the concurrent-merge rules into the kind-agnostic
  substrate at `lib/features/nudges/` — read
  [Nudges](nudges.md) for how any of that works. Goals is one *producer*: it
  registers `activeGoalNudgesProvider` as a banner source, and
  `nudgeKindShowsOn` keeps goal banners on exactly the main working tabs
  (Tasks, DailyOS, Habits).

  What remains goal-owned:

  - `ui/goal_banner_card.dart` — the full detail card. The goal detail page
    lists that goal's banners uncycled through it rather than through the
    shell dock, passing a CTA override that anchor-scrolls to the evidence the
    page already hosts. The card keeps `cardPadding` on its lateral and bottom
    edges but uses `spacing.step2` above the fixed-height action header,
    preventing the rating and snooze tap targets from creating a visually
    double-padded top edge.
  - Tapping a banner opens **its goal's** detail page — the
    banner→conversation flow, carried as the entry's `tapRoute`.
  - A **chat-requested snooze** accepts an arbitrary future duration or
    date/time and automatically restores the exact banner at that deadline;
    successive requests in one model turn fold over the just-written row
    rather than the turn's initial snapshot.
  - `GoalFactsRenderer` turns the append-only interaction histories into wake
    evidence: duration, local start, requested-return hour, weekday and recent
    choices under `ads.snoozeBehavior`; day-dismissal local hours, weekdays and
    recent quiet intervals under `ads.dismissalBehavior`. Repeated interaction
    hours are evidence for future initial display timing, not an automatic
    scheduling command.

  Every visibility choice persists on the `GoalNudgeEntity`: the effective
  `snoozedUntil`, `lastSnoozeDuration`, and `dismissedForDayAt` drive current
  projection state. Each snooze appends a `GoalNudgeSnooze` carrying its
  activation, start/deadline, exact duration in minutes, and the offset at the
  time of the choice. Each day dismissal likewise appends a
  `GoalNudgeDayDismissal` with its activation, start, local-midnight deadline,
  and local offset. Both histories are stable-id, append-only sync
  accumulators. The provider checks persisted state on every load and app
  resume, and also invalidates itself at the next snooze or local-midnight
  boundary, so expiry while the app is closed is handled without trusting a
  timer that did not run. Interaction writes return the exact persisted quiet
  deadline to optimistic local suppression, so a transaction crossing midnight
  cannot extend a day dismissal into the following day. That temporary local
  suppression is activation-scoped: a concurrent re-run of the same row id is
  immediately visible instead of inheriting the prior activation's quiet
  interval. Synchronized snooze
  and day-dismissal histories accept only timestamps with explicit UTC markers
  or numeric offsets, keeping expiry and learned local-hour evidence
  replica-independent. `GoalFactsRenderer` summarizes duration, local start,
  requested-return hour, weekday, and recent choices under
  `ads.snoozeBehavior`, and summarizes day-dismissal local hours, weekdays, and
  recent quiet intervals under `ads.dismissalBehavior`. Repeated interaction
  hours are evidence for future initial display timing, not an automatic
  scheduling command.
  Exposure is measured in visibility episodes by
  `NudgeBannerExposureTracker` on top of the design system's
  `OnScreenTickerMode`, gated on THREE signals — the tracker's stopwatch
  runs only while the app lifecycle is `resumed`, `TickerMode` reports the
  host tab on screen, AND the banner intersects its enclosing viewport
  (rechecked on every drawn frame, scroll event, lifecycle change and
  rebuild; a still page runs nothing; the dock and other non-scrollable
  hosts use the other two signals alone). Every
  visible→hidden transition — backgrounding, tab switch, scroll-out,
  unmount — flushes its own episode into the per-host G-counters, so
  returning starts a new episode. Writes per nudge are serialized in
  `NudgeInteractions` so a rapid flush/visibility-action pair cannot lose an
  update to a stale read.
  The dock and the full detail card both render the selected animation through
  `NudgeBannerAnimatedText`; the dock and its animated tenant span their host,
  and both desktop and compact docks show the complete authored headline with
  no avatar, secondary tagline, or line cap; compact snooze remains at the
  trailing edge. A chat-requested snooze accepts an arbitrary future duration
  or date/time and automatically restores the exact banner at that deadline.
  The card keeps `cardPadding` on its lateral and bottom edges but uses
  `spacing.step2` above the fixed-height action header, preventing the rating
  and snooze tap targets from creating a visually double-padded top edge.
- **The goal detail surface** (hosted by the unified Goals tab under
  `/goals/details/:agentId`): per-goal health at a glance — the same status
  mark used by the Goals list and chat (`UnifiedGoalStatusMark`), the report one-liner, a pending-proposal badge and a trend
  arrow (`GoalHealthDirection`, computed in `goalAgentHealthProvider` from the
  two most-recent non-deleted registers for the ACTIVE spec version with a
  0.02 deadband — withheld when either register is insufficient-data, and only
  for rolling-window goals, since calendar/day windows reset attainment each
  period and a consecutive-register delta there is a boundary reset, not a
  decline). The detail header surfaces that independent direction as a second
  semantic pill, allowing combinations such as Behind + Trending up and
  On track + Trending down. The row shows a status chip rather than a raw attainment
  percentage; the one-liner is the agent's own prose, so keeping percentages
  out of it is a matter for the agent's instructions, not widget-level
  filtering. Below the one-liner a rolling-window habit goal shows a
  deterministic hint — successful days needed to recover when At risk, Behind or Getting back on pace
  (`deficit`), explicitly phrased as effort rather than a countdown, or the buffer
  before the oldest success ages out when exactly at rate (`buffer`; surplus
  completions do not receive an aging warning) — lifted from the
  root leaf to `GoalEvaluation`, persisted on the `goalProgress` register, and
  surfaced through `goalAgentHealthProvider`. A row whose per-agent
  health has not resolved shows no chip rather than a false "Not enough data",
  and the settled-empty state is a first-run explainer whose CTA is the sole
  creation affordance (the global FAB hides). When a spec is available,
  `goalAgentProgressViewProvider` reads the evaluator's daily aggregates and
  adds a seven-cell compact strip to the list — at the detail page's day-cell
  size, so the two surfaces draw the same instrument at the same scale (the
  strip's earlier 12px list default read as illegible dots). The detail page
  is the §4b dashboard: a centered column capped at the unified-Goals
  measure (`kUnifiedGoalsContentMaxWidth`, 760 — deliberately narrower than
  the Habits dashboard's effective ~900 after design review of the goal
  cards; shared by the goals list) whose hero stack leads with the
  timestamped Agent's-read card, the deterministic This-week card
  (`GoalThisWeekCard` — whole-goal strip under a title row whose trailing
  button IS Reflect-on-today, with the yesterday tally centered beneath)
  beneath it, both at the full content width on every viewport,
  with the Habits and Signals sections beneath, a goal-scoped completion-rate chart (`HabitsChartCard(habitIds: …)` — the shared card
  computed on the goal's slice of the habits day maps via
  `scopeHabitsStateToHabits`, same range tabs — in scoped mode the chart
  drops its own headline row and the card header carries the rate, its goal
  verdict and the week-over-week move as one stacked corner block, the same
  grammar every other card on the page uses), and the automation plumbing
  riding the read card itself. Daily reflections have NO
  main-column card: they render only in the check-ins rail, each as one
  tight row whose verdict pill rides the row's trailing slot and whose row
  tap reopens the same reflection sheet the day strip uses; provenance
  ("Rated by you" / "suggested, you accepted") stays on the record but is
  not rendered. The retired-banner list ("Interactions" — past ads with
  Superseded/Dismissed outcomes) is gone from the dashboard entirely;
  `goalNudgeHistoryProvider` remains for bookkeeping but no page surface
  reads it. Each dimension card pins one stacked corner element top-right:
  the key reading over its status caption (semantic ink), replacing the
  old inline title-row pair. The reading names its window CONCRETELY
  ("1 of 3 · calendar week") because the track below can show several
  windows' worth of days; the cadence line is gone for every window type,
  and the window line carries only the date span it covers, with the
  rolling-week reliability tail on its trailing edge. Signal cards carry NO
  one-sentence summary: the corner's status caption is the card's only
  verdict, and the sentence restated it — the no-data case is the one
  exception, because "Not enough data" alone says nothing about why. Where
  a card plots a trailing seven-day average, the corner states the LATEST
  reading — never the period aggregate, which for an "average steps per day"
  criterion IS that same mean, so the card printed one number twice — with
  the mean set BESIDE it on the same baseline as "Ø 10,777", a type tier down
  and in the average line's own hue. One reading line and one verdict line,
  the same two-line corner every other card on the page uses; the mean folds
  onto a second line, and the block leaves the title row altogether, only
  when the reading is MEASURED not to fit (`goalTextWidth`) — a fixed
  breakpoint stacked the corner away on every phone while the figures
  occupied a third of the row. Off the title row, the status caption sits on
  the reading's own row at the trailing edge whenever the two are measured
  to fit, and drops beneath only when they do not; the habit row's deficit
  note likewise takes its whole fallback row rather than a capped fraction
  of it. The legend entry naming that series wears the hue too
  (`DashboardLegendEntry.labelWearsSeriesColor`), since colour is the only
  thing resolving the symbol to a mark on the chart. The target stays in the
  keyed legend entry ("Goal ≤ 88", or a compact "Goal 10K" for steps) rather
  than being named twice. Legends center under the charts they annotate. Chip shape encodes affordance on every goal
  surface: clickable elements are fully rounded (`radii.badgesPills`);
  informative chips — status/trend/verdict/cost — take the fixed
  `radii.smallChips` corner. The read card is
  [`AgentCardShell`](agents/ui-surfaces.md#the-shared-card), the card of every
  other agent, so its look changes in one place for all of them. The goal's
  status is its verdict pill, by the Goals list's rule and glyph
  (`unifiedGoalStatusChip`, `unifiedGoalStatusGlyph`): none until the health
  has resolved, and none for "no data". The read and its sections are set in
  `bodySmall`, the size of every other AI card and of the check-ins in the
  timeline. What the agent has cost is not on the card: it lives in Agent
  internals (`AgentTokenUsageSection`) with the rest of its bookkeeping. The
  companion holds the goal's pose (`goalCompanionPose`, as on the Goals list)
  and speaks the read under `goalReportSpeechSourceId`. It reads what the card
  shows (`goalReportSpokenText`, `goals/ui/pages/goal_report_sections.dart`):
  the read's blocks, the TL;DR (else the full text, else the health
  one-liner) and the first action under *What's next*, and — while *Read
  more* is open — the other actions, *From your check-ins* with the
  reflection and the sections under their headings (or the full text of a
  report without sections), each heading spoken as a sentence of its own
  (ADR 0201; [the compact read](#the-compact-read)). The read card holds the *more* state so the
  voice and the body never disagree; the same parsers
  (`goalReportSections`, `goalReportExpandable`) drive both. A refresh that DIES
  (provider out of credits, network down, the executor timeout) says so on
  the card: it watches `goalReportWakeOutcomeProvider` — report-refresh and
  escalation wakes only, so a failed chat run or a passing Phase A
  subscription tick can neither raise nor clear the line — and renders the
  last failure's reason in an error line under the read. The line
  hides while a report wake runs (`goalReportWakeInFlightProvider`: the
  refresh workspace or any `goal-escalation:` workspace — never the
  agent-wide flag, which every chat and subscription tick flips). The line clears on
  the next completed report wake, and yields to durable evidence newer than
  the failure's start: a `reportFreshAt` watermark (a successful refresh,
  local or synced) or a displayed report published later — a timed-out
  executor is allowed to finish late, and its report must not sit beside
  its own stale timeout error. Fourteen silent 429s once read
  as a dead button. The page has ONE time
  range: a picker on the first evidence heading (Habits, or Signals for a
  signal-only goal; backed by the habits controller's shared
  `timeSpanDays`) keys `goalAgentProgressViewForSpanProvider`, which
  DEFAULTS to auto-fit — until the user picks a preset on this page, the
  page drives the shared span to the day count that fits the content width
  at the authored day-cell density (`_fitSpanDays`), so the default fills
  the card with days instead of dead space, without stretching cells or
  gutters and without a scroller; no picker segment highlights in auto
  mode, and the completion chart and heatmap data follow the same fitted
  span. It
  renders the whole-goal strip and every habit and signal day track over
  the same span ending today. Switching ranges preserves the last rendered
  progress while the replacement span loads, so established content never
  flashes back to a loading shell. If the replacement span fails, the picker
  returns to the last settled span and the shared-controller chart stays hidden
  until that rollback lands; old evidence is never relabelled as the failed
  range. The retained snapshot is scoped to the active spec version and only
  promoted from a settled provider value, so a spec reload cannot relabel
  prior-spec evidence. A day track never resizes its
  squares: `dayTrackMetrics` is one `daySquareSize` square plus `step2`
  per column, and a span wider than the width it was given becomes a
  trailing-anchored (`reverse: true`) scroller joined to one
  `LinkedScrollGroup`, where every track then pans in unison. The habit
  squares and the whole-goal strip carry no label row — a square names its
  date in its tooltip and semantics and says its weekday, or its outcome's
  glyph, inside itself; only the hand-painted metric bars keep a caption
  axis (`_WeekdayTrack`, one-letter at this pitch), below the bars. Every tappable element on these cards carries the
  design system's `surface.hover` fill on its own transparent `Material` —
  ink painted on the Scaffold's Material sits under the opaque cards and
  never shows, which is why the day grids and rail rows previously had no
  hover feedback. One policy
  (`fitOrScrollDayTrack`), by WIDTH, for all three tracks: deciding by day count
  wrapped a span that provably fitted, and a fortnight at the authored pitch
  is wider than a phone card, so the scroller opened with the first days of
  the span cut in half off the left edge. A gutter is reserved where a VALUE
  AXIS is drawn and nowhere else — the time-series plots and the hand-painted
  metric bars take `kChartLeftAxisWidth`, the habit grids and the whole-goal
  strip start on the card's own rail with their span caption above them.
  That gutter is ONE constant rather than a per-chart measurement on purpose:
  a chart and the date axis beneath it are separate widgets, so a measured
  gutter has to be threaded to both by hand, and every card pairing them would
  have to re-derive the chart's own axis rule to do it — buying ~10px of plot
  at the price of the exact misalignment the width exists to prevent.
  Aggregates never fold the rendered list — the
  evaluator's numbers win — so a longer rendering cannot change a verdict,
  and the ages-out ring anchors at the window's own first day rather than
  the list head. The
  reading measure applies to the content *inside* the scroll view, never to
  the scroll view itself. The detail page builds **eagerly** — a `Column`
  in a `SingleChildScrollView`, never a lazy list: its section count is
  small and bounded, lazy mounting made scrolling janky, and a scrolled-away
  lazy section could unmount the `ensureVisible` anchor the banner CTA
  scrolls to. The detail page expands the
  same source into a habit grid or metric series using each leaf criterion's
  actual day/rolling/week/month range, CLAMPED to today (`_historyEnd`): a
  calendar window's `periodRange` covers its WHOLE week or month, and rendered
  unclipped a Tuesday's habit track ran on through Sunday — empty cells for
  days that have not happened, a period caption dated into the future, and,
  because the column pitch is the available width divided by the day count,
  squares smaller than the whole-goal strip drawn from the same span one card
  above. Canonical weight and daily-step data use
  a two-series time-series treatment: the observed values plus a trailing
  seven-calendar-day average. Daily steps render as discrete bars, while weight
  keeps the shared actual-value area treatment; both overlay the average as a
  dashed blue line. The average is drawn from the FIRST rendered day, not from
  the seventh: metrics carry a run-up (`GoalMetricProgressView.warmupValues`)
  of the six days before the visible span, which the signal reader already
  fetches (`historyDays + 7`) and used to discard. Where no run-up exists the
  series still waits for a full seven rendered days rather than averaging two
  and calling it a week. Both the series
  (`goalMetricSevenDayAverage`) and the single-day helper the reflection sheet
  reads (`goalMetricSevenDayAverageOn`) consume that run-up, so the sheet can
  never omit — or disagree about — a day the chart plots. It folds only
  observed samples inside each window, so a missing day does not become a
  false zero. It stops at the goal
  view's deterministic `today` and is available only for
  `dailySumThenAverage` criteria; future calendar days and period-level
  aggregations therefore cannot produce a fabricated per-day trend or target.
  Step cards name the observed series "Steps per day" while retaining "Average
  steps per day" as the aggregate being judged, and the reflection sheet names
  ONE day's figure "Steps" — 9,950 steps printed under the word "Average" is
  simply false — with the trailing average that day belongs to on its own
  correctly labelled, unratable line. **A legend has one entry per mark
  drawn.** Each names a series or a rule and may carry a quiet threshold
  annotation ("Target ≤ 125"); it never carries a reading of the data. The
  above/below-average direction line was removed for exactly that reason: it
  was a sentence wearing a swatch that matched no mark on the chart, in a hue
  whose meaning contradicted every other hue on the card. Paired systolic and
  diastolic dimensions render as one dual-line blood-pressure chart with both
  authored targets under TWO legend entries, each annotated with its own
  threshold; a partial blood-pressure import remains two separate cards so the
  available component is not hidden. A dimension with no observation at all
  renders no plot — an empty full-height frame under a header that already
  reads "Not enough data" looks like a chart that failed rather than a goal
  nobody has fed yet. Singleton health series render a visible point until
  a second observation can form a line. These daily health charts format their
  canonical midnight-UTC keys as date-only values, so devices west of UTC do
  not shift a goal day backward in tooltips or the shared date axis. Other
  numeric dimensions retain the progress-bar series. Rolling habit projections keep the
  immediately preceding slipped day separate from active-period arithmetic,
  and periods longer than seven days scroll horizontally instead of being
  relabelled as a trailing week. Every surface that marks a single metric day
  — the bars, the compact strip cells, the reflection sheet's per-dimension
  marks, and the composite card's met-yesterday tally — shares one policy
  (`GoalMetricProgressView.dayMark`): where the target is a per-day quantity
  (`dailySumThenAverage` and the point samples) the day is met by its own
  value clearing the target — and, for the rolling average only, by the
  evaluator's verdict for the window ending that day — so a 12,400-step day
  beats a 10,000 target even inside a weak week, and an 8,000-step day inside
  a week averaging above target is not painted as a miss. A `max` verdict
  opens no such door: it says one day in the window reached the target, not
  that the others did. Every day has a winnable condition while
  the average recovers (recovery-door principle); the goal's own status stays
  average-driven, because day-state and goal-state are deliberately different
  layers. Where the target belongs to the whole period (`sum`, `count`) the
  mark is the evaluator's verdict for the window ending that day alone,
  because a single day's contribution cannot be judged against a period
  total.
  Composite detail keeps every metric and measurable
  leaf instead of silently collapsing the evidence to the first one. The compact
  strip combines that per-day policy with daily accomplishment: a metric cell
  is green when `dayMark` holds, and a habit-composite cell when the authored
  `allOf`, `anyOf`, or `atLeastCount` tree folds
  to true over that day's habit completions. A fully completed routine day can
  therefore be green while the current goal remains Behind or At risk.
  Numeric leaves still respect `atLeast` versus `atMost` direction, and missing
  samples never count as successful days. Both the compact strip and the
  detail day cells draw with the shared day-indicator cells and styles
  ([day indicators](../architecture/day-indicators.md)), whose measured states
  (`DayMarkState`) render as: the
  `alert.success` family at full strength when the goal requirement held as
  of that day, the same hue at `SurfaceAlphas.muted` (no new token) plus a
  full-strength inner dot — the non-color cue — for a partial success (the
  routine was kept while the window target was still building), and neutral
  otherwise. Day states never wear the interactive teal: data-that-happened
  and things-you-tap are different greens, recovery uses a success glyph, the ages-out ring is a quiet
  `text.lowEmphasis` outline (never warning orange on an on-track row), and
  the deterministic successful-days-needed-to-recover effort is neutral prose — the
  header's verdict caption alone carries warning ink. The habit squares carry
  no key: their glyphs and tooltips explain them (see [day
  indicators](../architecture/day-indicators.md)). The
  hand-painted metric bars carry their own three-fill key plus the threshold
  their rule marks, and answer a tap with the day's value in the same tooltip
  vocabulary the fl_chart series use. Each day square
  shows its concrete date in a hover/long-press tooltip (the same localized
  string as its semantics), and the Success/Skip/Missed/No entry menu opens
  with the selected day's date as a quiet header row. Its edge-to-edge action
  bands share one clipped rounded surface, so the last hover fill reaches the
  bottom corners; a day cell's visual stays at
  the compact chip size while its interactive slot meets
  `TapTargets.minimum` vertically. Weekday labels render directly above
  their squares inside ONE shared horizontal scroller, so labels and cells
  cannot drift apart; the reliability tail is captioned in weeks ("N / 6
  weeks") and rides the trailing edge of the window line, sharing that row
  with the date span it qualifies.
  A habit card states one thing per row: identity and reading, then the
  window (its span leading, its reliability tail trailing, the recovery
  deficit folded in where it fits), then the days. A quota already passed reads as a
  count with its target named beside it ("6 this window · target 3"), because
  "6 of 3" parses as a broken fraction; a habit AT its rate says nothing here
  at all, since the header's own status already says "On track". Where a
  sibling dimension recorded matching evidence today, the check-off offer is a
  tinted, bordered callout with a primary action — it is the one thing the card
  is asking the user to do, and at caption weight between two other caption
  rows it read as more fine print. The composite "whole goal" card labels its strip's time frame
  ("Last 7 days") and its summary counts dimensions with an explicit
  "Yesterday:" frame, so the day-dots and the dimension arithmetic stop
  reading as one contradictory statistic. Point-sample health headers (weight, blood pressure — the
  `GoalHealthDataTypes.supported` set) quote the LATEST observation with the
  average beside it, while the persisted evaluator result stays on its
  rolling-average basis. If the latest observation was recorded today and meets
  the target, the card uses a positive daily status; otherwise it shows the
  measurement's own verdict. One sentence under the plot gives the average, the
  days it rests on and the target, or says that there are too few readings.
  Aggregate dimensions keep quoting their period aggregate. When a
  health/measurable
  dimension records an observation today and a habit whose name shares a
  distinctive whole word with it (generic words excluded — see
  `_genericNameTokens` in `goal_progress_view.dart`) has no outcome for
  today, the habit card offers a one-tap "Mark done" through the same
  completion service; category-time dimensions never trigger the suggestion
  because their days are observed by definition.
  The provider invalidates itself at the next local midnight so Today,
  ages-out and window boundaries cannot remain stuck on yesterday. Progress
  projections and active-banner reads register disposal before their first
  asynchronous read. Each computation stops before further provider access or
  timer registration when invalidated, including the interval before Riverpod
  replaces its ref. Existing deadline timers are cancelled on disposal.
  Banners watch `activeGoalAgentsProvider.future` so the goal list and banner
  share one identity query. Banner-only and per-agent refreshes retain that
  identity result; global agent notifications invalidate it. App resume
  explicitly refreshes the shared identities as well as banner deadlines.
  The data
  dimensions render under a Signals heading whose footnote states the
  deterministic freshness contract (live within seconds, bounded to what is
  listed). A reliability tail is shown
  only for an authored rolling-seven-day habit; other windows do not reinterpret
  their period as weekly reliability. Every
  habit day in that grid — including previous days — opens success, skip,
  missed, and no-entry actions only when the selected day lies inside the habit's active lifetime
  and is not in the future; future calendar cells stay read-only and the
  persistence service enforces the same boundary.
  Both the detail callback and persistence service gate edits on an active goal
  identity, so a dormant or destroyed direct route cannot mutate habit history.
  Selecting the already-recorded outcome is a no-op. The write goes through
  `GoalHabitCompletionService` into the existing habit-completion path, so
  privacy, sync and reminder behavior remain shared. Historical corrections
  keep the selected calendar day but use the current wall-clock fields so
  deterministic entry ids do not collide when an outcome is changed back.
  No entry is also a correction: it appends a newest completion with a null
  outcome, which the goal signal reader omits while the older same-day stack
  remains available in journal history.
  The resulting local journal signal wakes Phase A immediately. When the
  register changes, Phase A marks the report stale and joins the shared
  two-minute fact-grounded refresh countdown; the progress evidence therefore
  updates immediately while model work remains coalesced. The card's menu
  keeps *Update now* available beside *Skip next update*, which leaves later
  automatic updates on, and the freshness pill shows the running state while
  the active agent works. They are absent after the goal leaves the active
  lifecycle.
  The detail page groups the agent's voice at the top: the standing report
  and this goal's active banners (`_AgentSayingSection`) sit directly under
  the goal definition header, then — only while active and only when something waits —
  the agent's proposals (a revision, a habit check-off for a named day) as
  rows inside the read card itself (`GoalSuggestionsBand`), so a decision
  the agent asks for is not below the fold, and the progress evidence —
  habit cards first, then charts — further down.

  *more* is the last words of the summary, the card's only control
  inside the prose. "Ask why" is gone: the page already offers its bar's mic for a check-in and a
  chat doorway, so a third entrance set mid-paragraph was the least
  discoverable of the three. The set-once automatic-update preference lives
  in the page's own menu and in Agent details.
  The report card hides its *more* when the full text is identical
  to the TLDR **and** the report carries no renderable structured sections.
  Sections live in provenance rather than in `content`, so a report whose
  flat text happens to equal its TLDR would otherwise lose the toggle and
  make its sections unreachable. The header carries the title, pill and
  trend only — the goal statement does not repeat there (the title already
  identifies the goal; the full definition lives behind Edit goal) EXCEPT
  on a dormant goal, where no Edit doorway exists and the header is the
  statement's only remaining surface. The
  persona chip
  anchors to the title's first line, the app bar reveals the goal name only
  after the header scrolls away (no doubled title in one viewport), and
  phones get a persistent chat action in the app bar; every chat doorway is
  labelled "Talk to your coach" rather than repeating the goal's name. On the detail page a
  banner's CTA performs its verb instead of navigating to the current route:
  `GoalBannerCard.onCtaPressed` opens `GoalLogTodaySheet` — one-tap Mark
  done per habit through the shared completion path, read-only rows naming
  the update source for data dimensions — falling back to an anchor-scroll
  to the evidence for goals without habit dimensions. The chat pane's
  subtitle is the coarse-health label, current state rather than the
  aspiration statement. Mobile opens durable conversation
  at `/goals/details/:agentId/chat`; desktop hosts the same
  `GoalAgentChatPane` in the shared **side sheet** (`showSideSheetPane`,
  `kAgentChatSideSheet`, `kAgentChatSheetWidth` wide — the panel the Daily OS
  check-in and a person's conversation open in): it slides over the dimmed
  dashboard without reflow — the dashboard keeps its width and position —
  and closes on Esc, ×, or a tap on the scrim. The draft lives in the
  keep-alive `goalChatControllerProvider`, so closing the sheet loses
  nothing. The sheet header carries the same `UnifiedGoalStatusPill` as the
  page so the two can never disagree: the sheet is its own route and does
  not rebuild with the page, so the page republishes the header (status,
  standing-assessment flag, recovery hint) through a `ValueNotifier` the
  sheet listens to, after each frame in which it changed. The
  Agent's-read card's Ask-why link opens that conversation pre-filled with
  the computed status (never clobbering an existing draft); the card also
  carries the read's "as of" age, self-demoting to the out-of-date notice
  when the runtime marks the report stale. The mobile route mounts the composer only
  for an active goal identity, shows the coarse-health label (current state,
  never the aspiration statement) in its compact
  chat header, and persists the detail
  route after system/gesture back. **Every one of a goal's own pages — detail,
  chat, create and edit — slides the mobile bottom nav away**
  (`goalsRouteHidesBottomNav`; the `/goals` list root keeps it), because each
  docks its own surface at the bottom edge: the day-assessment sheet's record
  button and the wizards' pinned Continue band. Hiding the bar also stops it
  being reserved, so those surfaces reach the edge instead of floating above a
  bar-sized gutter — see
  [navigation](../architecture/navigation.md#chrome-rules-are-pure-functions-of-router-state).
  The visible reply list owns its measured heights
  (`_AgentChatViewState._measuredHeights`, keyed by message id): a collapsible
  reply's clamp is height-measured, `ListView.builder` disposes an item's State
  once it leaves the cache extent, and an item that came back without its
  measurement rendered full-height for one frame — which grew the content above
  the viewport and made the list jump on every re-entry. The list also keeps
  2,000 px beyond the viewport built each way
  (`_AgentChatViewState._scrollCacheExtent`, against the 250 px default), so
  a message scrolled a few screens away and back is the element it was, not
  one rebuilt before its async content lands.
  `agentChatProjectionProvider`
  filters and sorts the log first, retains the latest fifty durable visible
  candidates, and only then reads their payloads (no automatic `runKey`);
  projected turns are user messages and content-bearing `reply_to_user` actions;
  thoughts, system FACTS, legacy run-scoped FACTS rows, and tool bookkeeping
  never enter the visible history. Visible replies pass through the report
  sanitizer before persistence, so internal ids and annotations cannot leak
  into chat. Draft state is keep-alive per agent, waiting comes from the wake
  completion, and failure keeps the source turn available for retry by
  re-enqueueing its existing message id rather than duplicating it. Startup
  recovery fences each orphan while its wake is in flight; a terminal
  completion or a five-minute missing-completion timeout releases that fence
  for the next maintenance pass. A failure
  before the durable append returns an id retries by sending the retained draft
  as a new durable turn. The chat service rechecks active goal identity before
  writing that source turn. Payload ownership is checked before inference, chat failures
  cannot re-arm scheduled escalations, and a user wake cannot complete without
  a visible reply. Agent turns render through `AgentMarkdownView`; a long
  reply starts collapsed to a bounded-height clipped viewport with a bottom
  fade and a localized Show more / Show less control, while user turns stay
  literal. The collapse is HEIGHT-measured, never `maxLines`-based:
  `GptMarkdown` renders block elements as `WidgetSpan`s that each count as
  one "line", so a line clamp never bites on markdown-heavy replies — the
  toggle appears exactly when the laid-out content overflows the collapsed
  viewport, so it can never be a visible no-op. Goal FACTS end with the clock so a
  minute change preserves the preceding prompt prefix. The final fields
  include the local timestamp, UTC offset, and time-zone name
  beside their canonical UTC generation time, allowing relative snooze requests
  to be interpreted against the user's clock. A successful chat wake explicitly
  invalidates the visible-chat, active-banner, and history projections because
  workflow writes bypass the
  interaction notifier; the colored card therefore appears in the mounted
  desktop split without a route round-trip. Interactive reply payload/message
  ids are deterministic per `(agentId, runKey)`; if the output transaction
  committed and only the deferred outbox flush failed, the reply is re-read as
  the commit marker and the turn completes without another billed inference.
  Before the current message, FACTS carries at most twelve recent visible
  user/assistant turns under a 900-token budget, keeping the newest context
  under pressure; only payloads that can enter that tail are loaded. Reply
  actions are filtered by `reply_to_user` before the database limit, so newer
  compaction/tool bookkeeping cannot displace visible dialogue. If this
  additive history read fails, the wake continues without history rather than
  losing the user's current turn. The pending source also populates
  `unansweredUserMessages`.
  Thoughts, tool traces and system rows never enter this dialogue context. New
  goal observations carry `recordedAt`; legacy undated observations remain
  readable as text-only objects instead of being assigned invented dates.
  Creation and owner editing share one route through the same controls.
  Creation is a three-stage intention → mapping → confirmation flow; owner
  editing is one page: *Your goal* (an `AgentFormSection` holding the
  single-line statement — *In your words*, with no example pills, since one
  tap would replace a real goal's statement and leave its signals as they
  were — the goal's name and its category, filed where the goal page's
  header names it; the intro says which version the save starts) opens it,
  the signals follow — their combination rule a `DesignSystemPickerField`
  like any other picked value — and *Your agent* closes it: whether the
  check-ins are the goal itself (an `AgentSwitchRow`, the person editor's
  reminders row, which creation shows under the signals), the agent's
  name (the section the person editor ends on too) and the language it
  briefs in (see [the briefing language](#the-briefing-language)). One
  *Save new version* runs the mapping's checks, then saves;
  *Cancel*, the back button and the system back leave at once when nothing
  changed and ask first when something did (`_GoalEditLeave`, an order-free
  fingerprint baselined as soon as the goal is on the form and moved along with what the app fills in by itself — the goal row's category, catalog clean-ups — only while the form was still untouched). The
  step indicator shows only when there is more than one step to walk, and
  the page absorbs input while a save is in flight. The mapping stage matches observable active habits and
  the supported steps metric, gives every selected habit its own one-to-seven
  rolling-week cadence, can add a searchable existing measurable with a
  numeric rolling-week target, and offers Weight or one Blood pressure source
  that expands to separate systolic and diastolic targets. Every health target
  chooses `at least` or `no more than` and uses a rolling seven-day average.
  Both renderings sit in
  [`AgentEditorScaffold`](../../lib/features/agents/ui/agent_editor_scaffold.dart),
  the page the person editor uses too; its sticky action bar is the app's
  (large design-system buttons on the glass strip, the body scrolling behind
  it), and the scaffold builds the primary from its label, so the goal form
  passes *Continue*, *Create goal* or *Save new version* and a callback, not
  a button.
  The same controls load during owner editing, retain existing criterion ids,
  and expose `all`, `any`, or `at least N` when multiple dimensions are
  selected. The combination sheet applies every choice to the page
  immediately while rendering from local mirrors, and stays open until the
  explicit Done (or a dismiss gesture) — the at-least stepper adjusts the
  count on its own full-width line without dismissing the sheet. An empty measurable library links to the
  existing measurable setup flow. Mapping waits for the active-habit snapshot before caching a
  match, uses whole-word matching that excludes generic cadence terms, and
  offers habits, measurements and check-in time when nothing matches.
  The Gym example carries a two-day target across translations. A manual
  adjustment survives revisiting the intention. Confirmation pairs the
  original words with each signal’s cadence, including mixed daily and
  rolling targets.
  **Both word lists the matcher subtracts — the generic cadence terms and the
  bookkeeping verbs — come from the ARB catalogs
  (`goalFormGenericIntentionWords`, `goalFormMeasurementVerbs`), not from Dart
  constants.** They are matched against text the user wrote in their own
  language, so an English-only list silently disables matching in every other
  locale. An intention naming a health capability pre-selects that signal, and
  a habit whose entire name is the health label plus a bookkeeping verb
  ("Measure blood pressure", "Gewicht messen") is demoted to an unchecked
  suggestion so the goal never watches one reading twice; a habit with any
  other distinctive word left over ("Weight training") is a real habit and
  keeps its selection.
  Existing criteria outside the form's representable range stay losslessly
  read-only. Before creation or editing saves, every selected habit is checked
  through an unfiltered integrity lookup. This retains an active private habit
  already authored into the goal without exposing it in discovery, while any
  selected habit confirmed deleted or inactive is removed before save.
  Confirmation names the goal and its
  conversational persona and states the inference-cost contract. Editing opens
  only for active goal agents, preloads the current values, explains the next
  immutable version, and preserves version history. A successful owner edit
  exhaustively retracts pending and partially-resolved agent-authored
  goal-revision proposals based on the old version and invalidates the mounted
  proposal-card projection. The persisted base-version fence independently
  prevents a proposal synced in later from overwriting the owner's newer
  intent. If disconnected replicas independently mint the same successor
  ordinal, revision ids mark direct owner authorship and the type-specific head
  resolver deterministically chooses owner intent over an agent-proposal
  approval; a genuinely higher spec ordinal still wins. A supported MULTI-habit
  routine is stored as an `allOf` composite;
  when another writer moves the spec head first, the stale editor returns to
  the refreshed goal details instead of retrying against the obsolete base;
  deletion cancels queued work, aborts an in-flight local wake, and soft-retires
  the whole agent through
  `GoalAgentService.deleteGoalAgent`. The shared drain lifecycle guard rejects
  any queued non-active goal wake that survives a race or arrives from sync and
  emits an aborted completion, so an interactive caller never waits forever for
  a lifecycle-dropped request. Every explicit cancellation or superseding queue
  removal emits the same aborted completion, so a waiting interactive caller
  also terminates. A source-message append that committed before an outbox error
  is reconciled by id and reused rather than duplicated. Deletion first performs
  the durable lifecycle transition; only a successful transition cancels queued
  work, aborts an in-flight wake, and removes the goal's in-memory signal
  subscription, preventing future matching journal updates from
  repeatedly enqueueing work that the lifecycle guard would only discard.
  Goal-list rows and banner semantics resolve the active spec title; the
  identity display name remains the conversational persona used by chat.
  The current form represents rolling habit quotas, linked measurable targets,
  weight and blood-pressure targets, tracked category hours, daily tracked
  label hours, composite rules, and the supported steps metric. Category-time criteria with an optional
  local time band and other quantitative health criteria remain read-only when
  already authored; they still render as typed dimension cards. Direct daily
  assessment is available on detail, while an
  agent-suggested assessment still needs its approval UI.
- **Tracked time invalidates without churning wakes.** Category- and
  label-time leaves observe the journal, link, task, category and privacy
  notifications used by Insights; label-time also observes label-definition
  and label-assignment notifications. Those mutations only advance the durable report-stale
  watermark. They do not queue Phase A or inference for every timer edit. The
  existing 06:00 cadence evaluates accumulated changes automatically, while
  Update now remains the explicit immediate report path. A deterministic
  cadence pass may refresh progress registers but does not clear the stale
  badge unless a report-producing wake durably replaces the standing report.
  Synced tracked-time journal facts re-advance the watermark on their receiving
  device, including when they arrive after an earlier Update now. Habit and
  measured-data signals stay immediate because each write is a bounded
  observation.
- **Conversation scope is the goal.** The contract identifies the agent as a
  dedicated coach rather than a general assistant. Coding, trivia and other
  unrelated requests receive a short purpose reminder and a redirect to the
  goal; the agent does not attempt the off-topic answer. Chat entry points are
  mounted only for active goal agents. If the spec head moves while an
  interactive inference is running, output fencing fails the wake so the
  durable user turn remains retryable instead of completing without a reply.
  The chat composer reuses the shared `chatRecorderControllerProvider` (the
  same recorder the task-agent evolution chat uses) for voice input, on the
  goal's transcription profile: `goalDictationProvider` hands the composer the
  goal entry's `subjectDictationProvider` route and its correction proposals,
  so spoken words never go to a discovered model. The charter sheet's Dictate
  uses the same pair. Voice input is the shared chat input
  (`DesignSystemChatInput`, see
  [chat input](agents/chat-input-and-reasoning.md)): the mic always, the
  voice across the row while it records, a streaming partial transcript,
  and on Done the words in the field to be read before sending. The
  waveform (`DesignSystemVoiceWaveform`, which the charter sheet's Dictate
  row uses too) is the recorder's own: thin accent bars over a hairline,
  newest on the right, nothing drawn before the take, on the one loudness
  scale (`normaliseDbfs`) — see
  [the chat input](design_system/component-contracts.md#one-chat-input-for-typing-and-talking).
  The recorder watch lives inside `_ChatComposer`
  (a `ConsumerWidget`) so the 10 Hz amplitude stream rebuilds only the
  composer subtree, not the full message list.

  ![The visible layer (PR 5)](diagrams/goals-2.svg)

  <details>
  <summary>Mermaid source</summary>

  ```mermaid
  stateDiagram-v2
    %% draw: {"focal":["recording"]}
      [*] --> idle
      idle --> recording: tap mic (no text)
      recording --> processing: stop
      recording --> idle: cancel
      processing --> idle: transcript ready (auto-fills draft)
      processing --> idle: error (localized toast)
  ```

  </details>

- **Standing reports remain visible.** The detail page always
  renders the report referenced by the authoritative current-scope report head;
  a delayed historical row cannot displace it merely by carrying a later local
  timestamp. Active banner interactions appear after the report rather than
  replacing it. The agent's lifetime cost is not on the page: Agent
  Internals shows it, querying the AI-consumption ledger by `agentId` over
  the full recorded lifetime, through the same pill Task Details uses: provider-reported Melious credits,
  energy and carbon when available, otherwise tokens, with water and the full
  breakdown and localized compute duration in the tooltip. Recorded invocation
  duration stays in attribution detail rather than becoming a second lifetime
  pill. No model price table or invented monetary estimate is involved.
- **Agent Internals attributes only actual inference.** Conversation wake rows
  resolve their model from persisted token usage first, then the wake-run
  snapshot. A source-only user-message thread has no model label: it did not run
  Gemini (or any model), while the separately enqueued goal wake can correctly
  show GLM. Live agent config is never projected backward onto a source turn.
- **Interaction writes bypass the notifier by design** (they go through
  the sync service): the banner handlers invalidate
  `activeGoalNudgesProvider` after snooze/day-dismiss/rate.

- **The unified Goals surface (flag `enable_unified_goals`, on by default)**:
  `ui/pages/unified_goals_page.dart` merges the Habits and Goal Agents
  tabs into one goal-centric list at `/goals`, in the Habits nav slot —
  the title stays pinned in a `DsPageHeaderBand`. Due, Later, Recorded and
  All filter only habits outside goals. Their controls stay with that group
  even if a filter matches zero rows. The list uses the Habits page's visual language
  (Done-today card, consistency heatmap, completion-rate chart)
  under the goals themselves. The coach opens the page (`GoalCoachCard`,
  drawn by `CoachCard`):
  her one line about today and a control that says it aloud. Under her the
  goals are grouped by what they ask for today — *Today*, *Any day this
  week*, *Not today* (`GoalHomeGroup`) — each group one rows card
  (`DsRowsCard` on `dsCardSurface`, a step lighter than the page in both
  themes, no border, a divider between goals) of `UnifiedGoalRow`s
  (`ui/unified/unified_goal_row.dart`, DESIGN.md *Goal Row*): the title
  alone on its line with a chevron, then one slot per time the goal asks
  for with the count in words, the status mark only where it speaks up,
  then what today asks for beside the button that records it, and the next
  step with the day it is due. See *What needs you today* below for the
  rules. Each row is a `GroupedCardRowSurface`: one button whose label is
  the title, the count, the status and the next step, with Done and Undo as
  buttons of their own. A health read that failed says so on the caption
  line instead of leaving the row blank. Archived goals keep their own rows
  card inside the archive and only name their goal. The rows carry no
  figure: with `enable_companion` on the companion is one, in the coach's
  card. The shared
  [status mark](../../lib/features/goals/ui/unified/unified_goal_status.dart)
  distinguishes a recent return to pace (upward arrow with remaining effort)
  from At risk (clock), and Goal reached (flag) from On track (check).
  Behind carries a warning glyph. Not enough data appears as text alone.
  A goal measured by one habit shows its count; a goal with several
  dimensions has no single number, so it keeps the status mark and the
  templated summary (or the standing report's one-liner) in the count's
  place. The goal's detail page owns its habit records.
  Only the "Not in a goal" group embeds `HabitActionRow`. The summary
  names the counted unit (for example, habits done today), the first-run state
  explains Goals and offers the sole creation CTA, and completed/dormant goals
  remain reachable through a collapsed archive section.
  The daily summary counts successes across all visible, recordable habits.
  It subtracts skipped and missed days from the remaining count and lists
  them separately. Only success fills the progress bar or ticks a row.
  The page reads the category-unfiltered
  buckets (`openNowAll` etc.) so it cannot inherit the Habits tab's
  hidden category filter, and every filter branch intersects with
  `GoalHabitCompletionService.isRecordableDay` — the recording path's own
  lifecycle gate (active flag plus the activeFrom/activeUntil window) — so
  no orphan row offers a quick-complete the service would reject. Habits that no goal's criteria tree claims
  (`goalCriterionHabitIds`) render in a "not in a goal" group — gated on
  every per-goal health having resolved, so cached habits never flash in
  as ungrouped. `GoalsLocation` is the sole host of the detail/chat/wizard
  pages, all under `/goals/...` paths built by the plain helpers in
  `goal_routes.dart` (see [navigation](../architecture/navigation.md)); the
  never-released `/agents` twin tab was removed after this surface landed.
  A first load of the goals that failed says *Your goals didn't load.* with
  *Try again*, which reads the active and archived goals again; a failed
  background reload keeps the goals it has.
- **What needs you today.** `goalHomeRow` (`logic/goal_home.dart`, pure)
  places one goal from its week of progress
  (`goalAgentProgressViewForSpanProvider` with `goalHomeProgressRequest`,
  seven days so a daily habit's week can be counted), the habits the
  recording path would accept today (`goalRecordableHabitIdsProvider`:
  lockdown plus `GoalHabitCompletionService.isRecordableDay`) and the first
  of `goalOpenTasks`. `goalHomeRowProvider` is the one reading behind the
  Goals row and the goal page's own today block, so the two cannot disagree.

  In order: a habit that is open and recordable today puts the goal under
  *Today* when it is daily, a rolling week that counts every day included, or when the days left in its period no longer
  exceed what is still to do, under *Today* as a catch-up when only the
  goal being behind makes today the day, and under *Any day this week*
  when it can still wait; a next step due today or overdue puts it under
  *Today*; a habit done today keeps counting toward the group as it did
  this morning, so marking one never moves the row; everything else is
  *Not today*. Undo is offered when exactly one habit was done today and
  none is open: with several done, one Undo could not say which it takes
  back, and each habit's record is on the goal's page. A habit that can
  wait, still open beside one already done under *Today*, is shown by its
  bare name and is not counted as waiting (`openCanWait`); one that cannot
  wait keeps its *Today:* label and counts. A goal that today's entry
  completed stays where it was; an entry that leaves its own habit short
  cannot have completed the goal and does not hold it under *Today*. A tap after midnight on a row not yet read
  again writes nothing. Each row keeps one `GlobalKey`,
  so a goal that changes group keeps its element, state and focus.

  A daily habit is counted over its calendar week ("3 of 7"); every other
  window counts as the evaluator does. A skip or a miss settles the day
  without filling a slot. A goal the evaluator already counts as met offers
  nothing. Done records through `markGoalHabitDoneToday`, Undo clears the
  day through the same service (`clearGoalHabitToday`); a tap waits for the
  re-read progress before the button offers anything again, and the row
  stays mounted meanwhile. Done on a next step is not offered here: the row
  opens the goal, whose *Next step* card opens the task. *Behind* in the
  coach's line is the status the row marks *Behind* (`offTrack`).
- **Seen and heard from the same words.** `ui/unified/goal_home_words.dart`
  words the count, today's item, the next step and the coach's line
  (`goalCoachLine`: how many goals still wait, plus at most one clause
  about a goal that is behind) and joins them into what *Play aloud* says
  (`goalCoachSpokenText`: her line, then each waiting goal by name with
  what it asks for, one goal's sentence being `goalTodaySpoken`). No model is asked, so the line changes in the frame a
  row is marked. The page never speaks by itself; the control and a tap on
  her figure (her stage) do, under the utterance `goals-coach`, with the
  first goal agent's read-aloud voice, else the on-device one. Her line
  waits for every goal's first read rather than counting up. The agents'
  one-liners and their open questions are read on each goal's own page.
- **A goal's page opens with the same block.** `GoalTodayCard`
  (`ui/unified/goal_today_block.dart`) heads an active goal's page: its
  slots and count, today's item and the filled Done, above the agent's
  read. A goal with a habit also gets a quiet *Earlier day* button there
  ([marking an earlier day](#marking-an-earlier-day)). A goal with no single
  count, nothing to record and no habit takes no room.
- **A goal page with nothing to show says which state it is in.** The detail,
  timeline and chat pages and the editor's load shell share `GoalPageState`
  (`ui/pages/goal_page_state.dart`): the page's own way back over the design
  system's spinner on a first load, *This goal's page didn't load.* with *Try
  again* when the read failed, or *This goal agent no longer exists.* when it
  resolved to no goal. The error is read before the loading flag, because a
  Riverpod retry is loading and errored at once. The detail page and the chat
  watch `taskDueDayProvider`, so their day words and this-week figures turn
  over at midnight.
- **The Goals list is built whole and stays resident.** Its body is one
  `Column` in a `SliverToBoxAdapter`, not a lazy `SliverList`: the page is a
  bounded stack of heavy cards, and the lazy list built the bottom ones (the
  multi-year heatmap, the chart) mid-scroll — a stall on a phone — while
  disposing the goal cards that scrolled off, whose card-only providers
  (the progress view above all) are `autoDispose`, so every goal reloaded
  on the way back. Now everything builds once when the page opens and stays
  until the page itself is disposed, and each card paints in its own
  `RepaintBoundary` (what the lazy list used to give it), so a scroll frame
  only moves layers. The rows hold no animation of their own; a hidden tab
  is paused by the app shell's `TickerMode`, never unloaded. The
  phone-viewport tests in `unified_goals_page_test.dart` pin both: built at
  open, and nothing disposed or reloaded across a full scroll.

### A page that stays put

The page opens in one step, and nothing written again above the reader moves
what they read ([stay while reload](../conventions/stay-while-reload.md#moving-what-is-being-read)):
`FirstLoadHold` waits for `goalPageReadyProvider`, and every section is a keyed
child of one `ViewportStableColumn`. The coach's card shows with nothing in it
only while a run that writes a read is in flight, not on every wake. The Goals
list holds its groups until every goal is read once (`goalsListReadyProvider`),
because a goal's group is not known before.

### A new goal's page

For its first seven days (`isNew`, from the spec's `createdAt`) a goal's page
shows what was agreed instead of what is missing. The habits lead. One with
something recorded gets its card, with how often instead of a verdict; the
others are rows with their title and cadence that open to the card
([`goal_progress_card_starting_part.dart`](../../lib/features/goals/ui/goal_progress_card_starting_part.dart)).
The day strip and the completion chart wait until they have something to draw.
At any age a card with nothing in it is not built: the coach's read before its
first report, the next step, the promise and *About this goal*.

## Health signals are only as fresh as the last import

A goal that watches steps, weight or blood pressure reads `QuantitativeEntry`
rows, and those rows exist only for samples
[health import](health_import.md) has already pulled out of Apple Health or
Health Connect. Nothing else on the goal surfaces triggers an import: the wake
tiers *evaluate* what is stored, they do not fetch. Left alone, a goal page can
therefore show yesterday's weight beside today's date and be entirely correct
about the database while wrong about the user.

`GoalHealthRefreshService` closes that gap at the doorway. Entering the Goals
list or a goal's detail page resolves the platform-backed data types out of the
goals' criteria trees (`goalCriterionMetricDataTypes` →
`GoalHealthDataTypes.isPlatformHealthImported`) and queues one delta import
each.

![Health signals are only as fresh as the last import](diagrams/goals-3.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["Queue"]}
  Enter["Goals list / goal detail<br/>first build"] --> Types["importRequestsFor(criteria)"]
  Types -->|"platform-owned only"| Queue["HealthImport.fetchHealthDataDelta"]
  Types -->|"habit · measurable · tracked time"| Skip(["skipped — written in Lotti,<br/>current by construction"])
  Queue --> Journal["QuantitativeEntry rows"]
  Journal --> Notify["UpdateNotifications"] --> Cards["signal cards repaint"]
```

</details>

Four properties are contract:

- **Once per visit, post-frame.** The pages rebuild on every provider tick; a
  fetch per rebuild would hammer the health store. The request set is
  remembered per page state and fired after the frame — the import is a side
  effect of *arriving*, not of painting.
- **Fire-and-forget.** `fetchHealthDataDelta` returns as soon as the type is
  queued. The page paints from what is stored; the delta lands through the
  ordinary journal notification.
- **The blood-pressure pair collapses to one request.** One reading is two
  samples, and asking for the halves separately queues two imports for what
  the user authorized once.
- **A failure is contained.** An unavailable sensor must leave the page it was
  opened from working, showing whatever was already stored.

Only platform-owned types are refreshed. A habit, a measurable, or tracked time
is written inside Lotti and is current by construction — importing it would be
meaningless.

**Deliberately not here:** automatically checking off a habit because matching
health data exists (ticking "Measure Blood Pressure" when a reading arrives, or
a steps habit when the day clears 10k). That writes habit completions on the
user's behalf, which is a different decision from keeping evidence fresh, and
is tracked as its own change. Today the card *offers* the check-off and the
user takes it.

## Check-ins: the user's own voice

A **check-in** is free-form, anytime, and audio-first — the counterpart to the
daily reflection, which can only answer honestly in the evening. The two stores
that hold them are deliberately different, and the split is the point.

![Check-ins: the user's own voice](diagrams/goals-4.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["S"]}
  subgraph Journal["journal database — required, durable"]
    G["GoalEntry"]
    A["JournalAudio / JournalEntry"]
    G -- "EntryLink.basic" --> A
  end
  subgraph Agent["agent database — optional, disposable"]
    R["reflections<br/>(agent log)"]
    S["GoalCheckInSummary<br/>≤500 tokens"]
    F["userVoice section<br/>in FACTS"]
  end
  A -. "AutomaticPromptTrigger goal fallback<br/>→ triggerSkillProvider" .-> T["transcript<br/>(on the audio entry)"]
  T -. "automatic report wake:<br/>compact with minimal reasoning" .-> S
  S -- "token-bounded by planCompaction" --> F
  R --> TL["goal timeline"]
  A --> TL
  T -. "no summary stored:<br/>as said, ≤300 tokens" .-> F
  A -. "no transcript yet:<br/>counted, never quoted" .-> F
```

</details>

**The recording is the user's; the summary is the agent's.** A check-in
reaches the agent as its summary, not as its transcript — a daily check-in is
~150 words, so verbatim they would cost roughly 100k tokens a year against a
wake budgeted at 8k input tokens (ADR 0057). The user's words stay in the
journal in full and remain playable.

**A check-in with words is never a count with nothing behind it.** A summary
can be missing while the transcript is there: its compaction failed and is
backing off, three failures stopped it for those words, or the wake is a chat
turn, which compacts nothing. `_reconcileCheckIns` then carries the check-in
as said — `goalOwnWordsCheckIn` builds a stand-in for the wake, never stored
as a summary, cut to `goalOwnWordsTokenBudget` (300 tokens) and rendered with
`ownWords` in place of `whatHappened`. An automatic wake saves the FACTS it
was sent (`_persistFacts`), so that record keeps the excerpt, as it keeps the
charter and the recent dialogue word for word. It takes the id and source digest its summary will
carry, so it rides the same token-bounded selection, is marked
`sinceLastReport` like any other, and a report that answered it is not held
to it again when the summary lands. A span digest is keyed apart for a
stand-in (`goalCheckInDigestSourceKey`), so one written from the cut words is
rewritten once the summary lands. Chat turns get no stand-in: the dialogue
already carries them. Before this the block showed `history.checkIns` and no
entry, and the report called a check-in the user could read on the timeline
empty.

**A recording without a transcript is said to exist.**
`GoalRepository.checkInSources` follows the timeline's rule
(`goalCheckInFrom`): a recording counts from the moment it is saved, one
made in the daily check-in panel once it is confirmed. One
with no transcript comes back with empty text, is never compacted, recalled
or quoted, and is counted apart in `userVoice.history` as
`recordingsWithoutTranscript` (how many, and when the latest was made). The
block's interpretation policy tells the agent it was made and cannot be read
yet — not that it is empty, and not that the user did not check in.

**A photo is evidence for the user, not a check-in.** The bar's **+** adds
photos from the picker or the clipboard (`addGoalPhotos`), linked to the goal
row like a check-in, and a day's photos stand on the timeline as one
`GoalPhotosItem` under the day they were taken. The coach never gets them:

- The import is given no image-analysis trigger, so nothing about them goes
  to a model.
- `goalCheckInFrom` answers null for a photo, so it reaches neither the
  coach's FACTS nor check-in minutes nor the time tunnel, and it does not
  answer the coach's open question.
- Linking one notifies the goal's row as a check-in does.
  `GoalRepository.onlyUncounted` tells the two apart by reading what the
  batch names among the goal's links, so a photo neither marks the report out
  of date (`GoalCheckInNotifier`) nor, once synced, runs Phase A
  (`GoalSignalSyncDispatcher`). The local wake decides without a read, in the
  goal subscription's `predicate`: a photo's write also announces
  `linkedPhotoNotification(goalId)`, and `goalRowOnlyUncounted` looks for
  that, and for `linkedUnconfirmedNotification(goalId)` of a recording that
  waits to be confirmed. Whatever stays unclear counts as news. An unrelated photo in the same
  batch never hides a check-in.

Key pieces:

- `lib/features/goals/logic/goal_timeline_projection.dart` — pure merge of
  linked journal entries, standing reflections and photos, newest first. Reflection
  history deliberately survives spec revisions: the rail is the goal's only
  reflection surface, so records judged under superseded criteria stay
  readable there (only the day strip's colouring stays spec-scoped).
  Reflections are withheld entirely while the active spec is unknown. Full history renders in bounded pages instead of eagerly
  mounting every audio player; the page's inline section remains a short
  preview.
- `lib/features/speech/helpers/automatic_prompt_trigger.dart` — the
  recorder's post-stop automation; its goal fallback asks the shared skill
  pipeline to transcribe a goal-linked recording, gated on the goal agent's
  automatic-updates switch.
- `lib/features/goals/service/goal_checkin_compactor.dart` — one structured
  summary per check-in, keyed `(agentId, entryId)` so retries and second
  devices converge instead of appending; deterministic failure rows carry the
  source digest, attempt count and next retry time.
- `lib/features/goals/logic/goal_user_voice.dart` — selection under a token
  budget via `planCompaction`; the oldest fall away first and the newest is
  always kept. Also the own-words stand-in, the history line and the
  interpretation policy that rides with the block.
- `lib/features/goals/logic/goal_checkin_compaction_strategy.dart` — the
  seam above that selection: a `GoalCheckInCompactionStrategy` turns the
  summary list into `userVoice` entries. `TruncatingCheckInCompaction` wraps
  the token-bounded selection, the wake's fallback; `FullContextCheckInCompaction` is the unbounded
  oracle; `HierarchicalCheckInCompaction` keeps the same verbatim tail and
  folds older check-ins into calendar-aligned digests — monthly inside six
  months, quarterly inside eighteen, yearly inside thirty-six, one
  "earlier" span beyond — through a
  `GoalCheckInDigestWriter`, with a per-layer word cap that falls as the
  span ages, so the block is bounded by the number of live layers rather
  than by the goal's age. This is what the wake uses when a
  `GoalCheckInDigestService` is wired (it is, via
  `goalCheckInDigestServiceProvider`); without one, or when digesting fails,
  the wake falls back to the truncating selection.
- `lib/features/goals/service/goal_checkin_digest_service.dart` — writes
  and stores one digest per calendar span as an agent action message keyed
  `(agentId, periodLabel)`, with a source key over the span's members so a
  late-synced or re-transcribed check-in rewrites its span. Inference runs
  only on wakes that also compact check-ins (never interactive turns), at
  most `goalCheckInDigestsPerWake` spans per wake; other spans read their
  stored digest or a short placeholder naming what is not yet digested.
  The full-context strategy exists for the evaluation only.
- `lib/features/goals/service/goal_mirror_service.dart` — keeps the
  journal-side `GoalEntry` in step with the agent-side spec chain.

### Check-ins as the goal's substance (ADRs 0143, 0151)

For most goals a check-in is commentary on progress measured elsewhere. For a
journal or a reflective practice the check-ins are the substance, and the
agent's job is to answer them. `GoalCheckInWeight.of(spec)` decides which a
goal is: the user's say in `GoalSpecVersionEntity.checkInsAreSubstance` when
they gave one, otherwise `substance` exactly when a criterion measures
check-in time. The goal form's "I'll answer what you tell me" switch
(an `AgentSwitchRow`) shows that value and stores it only where it
departs from what the criteria imply, so a goal nobody decided for keeps
following its criteria. Owner revisions compare it like any other field;
agent proposals carry it over unchanged — an agent never decides what the
check-ins are. Four mechanisms follow the weight:

- **Compaction.** The same answer names the recording's
  [best moment](speech/best-moment.md). `GoalCheckInCompactor` and `GoalCheckInDigestService` pick
  their prompt by weight. A `substance` summary keeps up to five sentences of
  themes, insights, decisions and questions; a `substance` digest keeps themes
  and their movement rather than numbers. The weight is folded into
  `goalCheckInSourceDigest` and `goalCheckInDigestSourceKey`, so a goal that
  becomes measured by its check-ins re-reads them once; `context` hashes the
  bare text, leaving every other goal's stored summaries current.
  `_reconcileCheckIns` redoes at most `goalCheckInRecompactionsPerWake` stale
  summaries per wake, newest first; a check-in with no summary is always read.
- **The reflection.** `update_goal_report` has a `reflection` slot — the one
  prose slot that is not a restatement of FACTS — rendered with its own
  heading behind the card's *more* (ADR 0201 moved it off the first
  screen).
- **What is new.** `goalCheckInReflection` compares the wake's verbatim
  check-ins against the standing report's record under
  `GoalReportProvenanceKeys.checkInsReflected`; on an automatic wake the new
  ones are marked `sinceLastReport`, counted in
  `reporting.newCheckInsSinceLastReport`, and make
  `materialChangeSinceLastReport` true.
- **What was answered (ADR 0152).** The report names the check-ins its
  reflection answers in `report.reflectedCheckIns`. While any are new, the
  strategy refuses an empty reflection and one that names none of them. The
  report records every shown check-in except the new ones it left out
  (`GoalCheckInReflection.recordedFor`), so an unanswered one stays new for
  the next report, and stores the recording times of the named, shown ones
  under `GoalReportProvenanceKeys.checkInsAnswered` — the days the card
  names under "From your check-ins". A chat turn records the same way but is
  not held to reflecting.
- **The wake.** `registerSignalSubscription` makes the goal row an immediate
  token when a criterion counts check-in minutes *or* the goal is
  `substance`, so a check-in time goal the user says is not a journal still
  evaluates its minutes. Phase A sees the row among its trigger tokens and,
  on a `substance` goal only, queues the coalesced refresh even when the
  register is unchanged — the transcript that lands after a recording moves
  no number.
- **The tail is not widened.** Longer summaries fit fewer check-ins in the
  1,200-token verbatim tail, but the substance digests carry what it drops:
  measured on two journals, the shipped tail recalls 99% of what the full
  history holds, and 2,400- or 3,600-token tails show no material gain at
  three samples per fixture ([compaction evaluation](../../docs/evaluations/goal_agent_models/compaction.md),
  fifth run). `goalUserVoiceTokenBudget` stays one value for every weight.

![Check-ins as the goal's substance (ADRs 0143, 0151)](diagrams/goals-5.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["PB"]}
  W["check-in recorded,<br/>transcribed or edited"] --> PA["Phase A: goal row in<br/>the trigger tokens"]
  PA -- "substance goal" --> R["coalesced report refresh"]
  R --> PB["Phase B: compact for substance<br/>(newest first, ≤8 redone a wake)"]
  PB --> C{"verbatim check-ins absent from<br/>the standing report's record?"}
  C -- yes --> M["mark sinceLastReport,<br/>material change,<br/>reflection must name one"]
  C -- no --> N["reflection optional"]
  M --> REP["report persists what it was<br/>shown, less new ones it skipped,<br/>and the days it answered"]
  N --> REP
```

</details>

**A wake names its own reason.** `GoalReportRefreshCause.of` reads the refresh
token against the escalation period: none means the user asked from the goal
page, one means Phase A armed the wake. The appended text and
`goalForcedReportInstruction` follow that cause, so an armed wake is never told
the user requested it, and its retry names the transition, the briefing, or an
out-of-date report — never a habit-day edit nobody made.

### Compaction layers and their evaluation

![Compaction layers and their evaluation](diagrams/goals-6.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["S"]}
  T["transcript"] -- "Layer 1: GoalCheckInCompactor<br/>≤500 tokens, per check-in" --> S["GoalCheckInSummary"]
  S -- "verbatim tail<br/>1,200 tokens (today)" --> V["userVoice: recent"]
  S -. "Layer 2: monthly digest<br/>inside 6 months, ≤120 words" .-> M["userVoice: month"]
  S -. "Layer 3: quarterly digest<br/>6–18 months, ≤80 words" .-> Q["userVoice: quarter"]
  S -. "Layer 4: yearly digest<br/>18–36 months, ≤80 words" .-> Y["userVoice: year"]
  S -. "Layer 5: one earlier span<br/>beyond 36 months, ≤80 words" .-> E["userVoice: earlier"]
```

</details>

Before the digest layers, the selection was truncation: the 1,200-token
slice holds roughly the last three months, and a two-year goal's
redefinition, injury or best-ever streak was invisible to the wake. Whether
hierarchical digests close that gap without inventing history was a measured
question, not an assumed one —
[the compaction evaluation](../../docs/evaluations/goal_agent_models/compaction.md)
runs five seeded two-year step goals and two journals through the full,
truncating and hierarchical strategies — the last at three verbatim-tail sizes,
digesting by each goal's `GoalCheckInWeight` — on the real renderer and
contract, and scores status accuracy, dated fact recall by age,
recommendation agreement with the full-context arm, and the token growth
curve. The pass bar is written down there and was met before the digest
layer was wired in (third run, 2026-08-27); re-run it as the gate for any
change to the layering or the digest prompt.

Invariants worth not breaking:

- **User voice never outranks measurement.** The `userVoice` block ships with
  an interpretation policy saying so. A cheerful check-in cannot turn a missed
  week into on-track.
- **A check-in marks the report stale; on most goals it does not wake the
  agent.** Three check-ins in a morning are one refresh, not three inference
  runs. The exception is a goal measured by its check-ins (below): a write to
  its goal row queues the same coalesced refresh, because the words are what
  that goal is about.
- **The date survives compaction.** "You said on Tuesday you would walk after
  lunch" is only sayable because `recordedAt` is the moment the user spoke,
  not the moment the summary was written.
- **Compaction is non-fatal and bounded.** Interactive turns never run it.
  Automatic report wakes omit an unreadable summary, log the failure, and
  persist a deterministic marker. The same source digest retries after 6 and
  12 hours, then the third failure is terminal until the transcript changes;
  reaching that ceiling emits a dedicated operator-visible log event. It never
  fails the wake or the recording.
- **A check-in is transcribed on the recorder's stop path, not by the
  composer.** The app-wide post-recording automation
  (`AutomaticPromptTrigger`) runs for any *subject* the recording is linked
  to, but gates on **that subject's category** — and a goal has none, so the
  gate reads "nothing opted in". When the category gate declines and the
  subject's agent is a goal agent, the trigger falls back to that agent's
  automatic-updates switch — the consent signal a goal actually has — and
  calls `triggerSkillProvider` with no task context. Without that fallback a
  check-in saved, played back, and was never transcribed, which also left the
  compactor with nothing to distill: a recording without a transcript
  reaches the wake as a count alone. The call asks for the task-context transcription skill, whose
  `fullTask` policy the trigger's task guard once refused without a task —
  logging a line and skipping, so the fallback reached nothing until the
  guard let a recording's own transcription and summary skills through. On a
  speech-to-text engine the check-in is then post-processed like every
  recording, framed by the goal and its report for the active spec, so the
  text the compactor distils arrives corrected and written once. The fallback lives on the stop path because that is the only
  place every recording passes: the goal composer once asked for the
  transcript itself after awaiting the recorder, and missed every recording
  stopped from the recording strip after the
  sheet was dismissed — those reach `AudioRecorderController.stop` without the
  composer ever hearing back.
- **A check-in transcribes through a profile the user chose.** The recording
  inherits the goal's category — the composer and the reflection's voice
  note both read it from `goalCategoryIdProvider` — and when no automated
  skill owns its transcription it takes the
  [transcription profile](ai/profile-resolution.md#the-transcription-profile)
  for the goal: the goal agent's profile, else the category's, else the
  device's Settings default, whichever first owns a transcription slot
  (`ProfileAutomationService.resolveTranscriptionFallback` on the trigger's
  path, which finds the goal as the entry linking to the recording; the same
  rule inside `tryTranscribe`). When none can transcribe, the check-in
  declines visibly; no model is picked outside a profile. Until the rule had
  the agent tier, a goal in no category reached only the Settings default, so
  a goal agent set to Mistral had its check-ins heard by the default's
  Whisper. Before, every check-in whose category automated nothing went to a
  fallback whose provider ranking put the on-device engine first —
  minutes per recording and the reported crashes, on a model the user never
  picked.
- **A declined run is a failed run, visibly — including a run never started.**
  `triggerSkillProvider` writes both halves of the failed state before
  returning: the live inference status and a localized message, and a failed
  `AiWorkAttribution` on the audio entry. `recordTranscriptionDecline` is the
  same thing for a caller that decides *not* to start — a goal whose automatic
  updates are switched off records the decline rather than skipping quietly,
  because on the rail "switched off" and "still transcribing" are otherwise
  the same picture. A profile that resolves but owns no transcription slot
  declines here too: `runTranscription` returns before it starts tracking
  status, so letting it through would stall invisibly all the same.
  The user-facing message comes from the ARB catalogs via
  `lib/l10n/device_messages.dart` — it is rendered in a toast, so it is a
  label; the English reason stays on the log line and the attribution, where a
  support export needs it stable.
- **A recording nobody picked up is not "in progress".** No transcript, no
  running job and no failure record is the normal first minutes after a
  recording — and, past `kTranscriptGrace` (10 minutes), the
  signature of a recording that was never handed to the pipeline at all. The
  rail renders the second case as `TranscriptStatus.notTranscribed`: "Not
  transcribed", with the same Retry the failed state offers — the shared rule
  and look every check-in surface uses
  ([Recording UI](speech/recording-ui.md#the-words-under-a-recording)). The
  rail arms a timer for the soonest grace expiry among its visible beats
  (`TranscriptGraceRebuild`) and rebuilds itself when it fires — nothing else would, because a recording nobody picked
  up produces no transcript, no status change and no database notification, so
  the state exists precisely where no other rebuild is coming. It is a separate
  status from `failed` on purpose — nothing ran, so naming it a failure sends
  the user looking for a provider error that does not exist. This is what
  recovers every check-in recorded before transcription was wired, since the
  retry used to appear only on a failed run.
- **Transcription failure is visible and recoverable.** A failed timeline item
  stops showing progress, announces the failure, and retries the built-in
  transcription skill on request. The timeline combines the live inference
  state with the latest durable audio-transcription attribution, so the failure
  and Retry action survive provider disposal and app restart.

## Saying something: the goal bar and the written check-in

**The bar every subject page docks.** An active goal's page docks
[`GoalActionBar`](../../lib/features/goals/ui/goal_action_bar.dart) under its
dashboard column — the glass strip and round buttons of a task's, an event's,
an entry's and a project's bar. The column is its own `Scaffold`
(`extendBody`), so on a split pane the bar sits under the goal's own column
and never covers the check-ins; the list reads the bar's reserved height
back as its bottom inset (`MediaQuery.paddingOf`), which is what lets the
last card scroll clear of the glass. A dormant goal takes nothing new and has
no bar. The check-in history route (`GoalTimelinePage`) docks the same bar
without its **+**, and hides the app's bottom navigation as the detail page
does, so recording and writing stay one tap away from a long history. Left
to right:

- **The mic** — the shared
  [`GlassRecordButton`](../../lib/features/speech/ui/widgets/recording/glass_record_button.dart).
  It records in place: the take is linked to the goal row from
  `goalCaptureTargetProvider` — the bar waits for it rather than link to a
  derived id whose row is not written yet, and says *This goal's page didn't
  load.* when there is none — and filed in the goal's category, through
  `EntryCreationService.startRecording`, as every other bar starts one. While
  the take runs, [`ActionBarRecording`](../../lib/features/speech/ui/widgets/recording/action_bar_recording.dart)
  turns the mic into the Stop of the bar's recording row — the live dot, the
  level, the running time, pause — beside the buttons when the bar has the
  room, under them when not ([Recording UI](speech/recording-ui.md)). With no
  goal row reachable at all (the journal stack is down) there is no mic, and
  none for a goal with the [daily check-in panel](#the-daily-check-in-panel),
  which records for a named day.
- **Write a check-in** — opens the written check-in sheet.
- **+** ([`showGoalCreateMenu`](../../lib/features/goals/ui/goal_create_menu.dart))
  is the one place to add something to a goal: *Log today*, *Earlier day* and
  *Reflect on today* when the goal has a habit or a day to judge — for a goal
  with the check-in panel *Record another for …* the day it shows, in place of
  the reflection — then a next
  step, a promise while the goal has none, and words about the goal, written or
  spoken. The cards themselves carry no add buttons. The page opens the chosen
  flow once the menu is gone, so no sheet stacks on another.
- A **banner's CTA** on a goal with nothing to tick off opens the written
  check-in: a banner must not turn the microphone on for the user.

**The agent's question rides the bar.** Over the strip, in the agent's
violet-edged card (`aiCardDecoration`), floats the goal agent's open question
(`goalOpenQuestionProvider`): the latest `ask_goal_question`
([ADR 0146](../../docs/adr/0146-a-goal-agent-asks-and-keeps-what-matters.md))
in the goal chat, while nothing the user said came after it — no chat turn,
no check-in linked to the goal. It sits on the bar's top edge, so it stays
above the bar however tall the recording row makes it, and the user answers
it the way they check in. Its close button puts it away while the page is
open; a new question shows again. It is never the read card's summary, which
the page already shows.

**The written check-in** ([`GoalCheckInComposer`](../../lib/features/goals/ui/checkins/goal_checkin_composer.dart),
opened through `DsActionModal` — a sheet on a phone, a dialog on a wide
window) is titled with the goal's own name and opens ready to write: the text
field, and the time the check-in counts for, running from the moment the
sheet opens, pausable and settable by hand. It saves to the goal row from
`goalCaptureTargetProvider` in the goal's category, and waits for both: a
goal row that could not be read says *This goal's page didn't load.* with
*Try again*, never an endless spinner. While it saves, the time controls
wait, so no picker opens over the save; a failed save keeps the sheet open
with the text intact.

Closing or backgrounding the composer checkpoints the words, original
start, counted time, pause or manual correction and clock visibility under
`goal.checkIn.draft.<agentId>` in the profile's local `SettingsDb`. This is
part of a profile backup. It has no preference sync group and creates no
journal link, agent evidence or progress. Reopening restores the draft
without counting time away. A hidden clock still counts active time.
A pending save blocks a second submission across sheet dismissals. Explicit
discard, clearing the words on exit or a successful journal save clears the
checkpoint. A failed save keeps the draft for another attempt.

## The check-in rail, and where a goal is filed

The page's check-ins
([`GoalCheckInsSection`](../../lib/features/goals/ui/checkins/goal_checkins_section.dart))
are a heading carrying the count, on the page itself and flush with the cards
below it, over a three-beat preview with *See all check-ins* on a phone, and
the whole loaded history in the desktop rail.

**How wide the rail is.** A pane at least `kDesktopBreakpoint` wide is split
half and half by
[`DetailSplitView`](../../lib/features/design_system/components/layout/detail_split_view.dart),
the split a person's page uses too: the goal's column on the left — its app
bar, the dashboard and the docked bar — and the check-ins on the right, on
their own scroll axis and running from the top of the page beside the goal's
app bar. Both pages read the same rule (`DetailSplitView.fits`, the pane's own
width rather than the window's), so whoever knows one finds the other laid out
the same way. Narrower, the check-ins come last in the single column, after
everything about the goal — the order a person's phone page keeps.

The rail (`GoalCheckInTimeline`) draws one card per day — the task page's
section material, `DesignSystemSectionCard` — headed by the day on a line of
its own (*Today*, *Yesterday*, then the date; sentence case, never upper case,
cut short rather than wrapped) and how many check-ins it holds. Inside it the
person timeline's rows — the design system's `DesignSystemTimelineRow`, their
rail ending with the day — so a goal's check-ins and a person's rows look
alike. Each row is a neutral tile
(mic, note, or the day's verdict glyph), the time and kind on one caption line,
and in its body:

- a recording: *Play audio* (`RecordingPlayback`), which opens the waveform
  player in place only while it plays, then the words through the shared
  `RecordingTranscript` — the status rule and look of
  [Recording UI](speech/recording-ui.md#the-words-under-a-recording);
- a written check-in: its words in the same `FoldedWords` tier and fold;
- a reflection: its note, the verdict pill as the trailing control and the
  per-dimension count as the footer.

A recording sits under the day it is about, which is the day it was made
unless it carries another one
([a check-in is about a day](#a-check-in-is-about-a-day)). A row filed under
another day says *Recorded* with the date and time it was made, and every
recording's row has the day control.

A check-in row opens its journal entry inside the Goals tab, stacked over the
page it was tapped on (`goalCheckInPath`: `.../entries/<entry>` over the goal
page, `.../timeline/entries/<entry>` over the full history), so back returns
there rather than to the Logbook; a reflection reopens its day's sheet.
The time chip (`GoalCheckInTimeChip`) is the check-in rows' trailing control.
A row speaks as the person rows do — kind, time and the words, in one
catalog message (`goalTimelineRowLabel`). Day headings past *Yesterday* come
from a localized skeleton (`DateFormat.MMMMEEEEd`), so each locale orders and
separates them its own way, and the rail watches `taskDueDayProvider`, so
*Today* becomes *Yesterday* at midnight.

**An empty rail is empty only once it has been read.** The rail's items are a
plain list over the shared linked-entries projection, which turns a first load
and a failure alike into `[]`. `goalCheckInsLoadProvider` reads the goal's
links, each linked entry and the assessments: while any is on its way the rail
shows a quiet spinner, a failed read says *Your check-ins didn't load.* with
*Try again*, and only a settled empty history shows the invitation
(with the person timeline's empty glyph, not the slashed mic) — words alone,
with no button: making a check-in is the page bar's. An entry that
resolved to nothing does not hold the rail.

**A goal is filed in a category.** The goal page names it above the title
with the person page's selector (`CategoryCrumb`), which moves the goal row
through `EntryCategoryMove`, re-reads `goalCategoryIdProvider`, and confirms
*Moved to …* with an Undo that moves it back. The title starts on the gutter
under it — the agent's persona is named on its card, not as a letter disc
beside the title — and a phone carries the person page's labelled *Talk to
agent* pill. The goal
form's *meet your agent* step (and, editing, its *Your goal* section) has
the person form's category field (`CategoryFieldRow`; the form's
`_GoalFormCategory` mixin holds its state). Editing, the row cannot be
changed until the goal row's own category has read, so a late read never
overwrites a pick, and a changed category with no goal row to move fails the
save rather than reporting success. On create,
`GoalAgentService.createGoalAgent(categoryId:)` mirrors the goal row into it —
so every check-in recorded against the goal takes it
(`goalCategoryIdProvider` feeds both composers) — and writes the profile
the category names into the agent's setup (`categorySnapshotSetup`, origin
`categorySnapshot`), as a task's agent takes its category default. That setup
follows the category: every run resolves what the category names then, else
the Settings default ([agents that follow their category](ai/profile-resolution.md#agents-that-follow-their-category)).
A category naming no profile gives the agent the same following setup, so it
runs on the Settings default until the category names one. On
edit, a changed category goes through `EntryCategoryMove`, which takes the goal
row, everything linked from it and its charter (linked *into* the goal) along,
across a crash, and never a task it links to. The agent internals panel opened
from the goal passes the goal row (`subjectEntityId`), so the setup sheet's
*Copy category default* reads the goal's category.

## A check-in is about a day

Someone who says on Tuesday "I walked on Sunday" means Sunday. A recording
can carry that day, and the agent can offer to mark the habit for it
(ADR 0201).

**The day on the recording.** `AudioData.referencedDay` is an optional
calendar day at UTC midnight. `meta.dateFrom` stays the moment the recording
was made. A recording without the field is about the day it was made, so
older entries read as before. `GoalTimelineItem.day` is what the rail and
the reflection sheet's voice notes group by; for a recording it is the
referenced day when there is one. `GoalCheckInSource.filedDay` carries it to
the agent. A written check-in has no day of its own.

**Who files it.** `goalCheckInDayChoices` (`model/goal_checkin_day.dart`)
is the recording day and the three days before it
(`goalCheckInBackfillDays`).

- By hand: *Change day* on the row's play line (`GoalCheckInDayAction`,
  `ui/checkins/goal_checkin_day.dart`, handed to `RecordingPlayback` as its
  `trailing`; not in the row's trailing slot, where it would take width
  from the words) opens a picker over those four days
  and writes through `JournalRepository.setAudioReferencedDay`. Choosing the
  recording day for a recording nobody filed stores it as well, so the entry
  counts as decided and the agent does not move it later. Picking the day it
  is already filed under writes nothing and reports no failure. Both that
  and the reach of the pick are asked of the recording as stored, in the
  write's `onlyIf`, not of the row as it was when the picker opened, so a
  recording time that synced in while the picker was open cannot leave it
  filed out of reach; a refused pick shows the save-failed toast.
  `setAudioReferencedDay` answers
  true only when it stored the day: a declined write (not a recording, or a
  day already chosen under `onlyIfUnset`) answers false.
- By the agent: `_fileCheckIn` files the recording under
  `goalCheckInDayToFile`, which answers a day only when the words name
  exactly one day and it is one of the three earlier ones. The write
  (`goalCheckInDayFilerProvider`) passes `onlyIfUnset`, so a day somebody
  chose is never replaced, and an `onlyIf` that compares the stored entry
  with the check-in the wake read (`GoalCheckInSource.sameWordsAndDay`)
  inside the update. A recording whose words or day were edited while the
  model ran is therefore not filed from the old words; the next wake files
  it from its own summary. It runs when a
  wake compacts a check-in, and every wake, a reply to the user included,
  runs it again for each recording whose summary is current, so a filing
  that failed after the summary was stored is retried without paying for
  the summary again. A summary is current while its words stand (the
  digest) and the recording is still on the local calendar day the summary
  was made from (`goalCheckInSameDay`, the basis `goalCheckInDayChoices`
  counts back from). A recording moved to another day is summarised again on the
  next quiet wake before anything is filed, because its `aboutDays` were
  worked out from the old day. The comparison is by day and not by instant:
  a stored time carries no zone. Goal-chat turns are never filed.

**How the days are worked out.** The compaction prompt carries a
`Recorded: YYYY-MM-DD (Weekday)` line in local time, and the JSON it asks
for has `aboutDays`. `GoalCheckInCompactor` keeps the named days unless one
of them is after the recording day. A day ahead means the days were worked
out wrong ("Saturday" as next week), so none is kept and the agent asks;
dropping only that one would leave an earlier day named beside it as the
single day, and the recording would be filed under it. A day further back
than the three is kept for the same reason: words about last week and about
yesterday are about two days. The
stored summary's `aboutDays` reach FACTS as `aboutLocalDays` on the
`userVoice` entry. `GoalCheckInSummary.filedUnder` adds the day the person
chose. Summaries written before this have no `aboutDays` and are not
compacted again for it.

![A check-in is about a day](diagrams/goals-7.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  rec["Recording linked to the goal"] --> hand{"Day chosen on the row?"}
  hand -- yes --> filed["referencedDay stored"]
  hand -- no --> wake["Wake compacts the check-in"]
  wake --> days{"aboutDays"}
  days -- "one earlier day within three" --> auto["Filed with onlyIfUnset"]
  days -- "none, several, or the recording day" --> stay["Stays on the recording day"]
  auto --> filed
  filed --> rail["Rail and reflection sheet show it under that day"]
  stay --> rail
```

</details>

### The habit check-off proposal

A goal that counts a habit gets `habitDays` in FACTS: per habit criterion
its title and the same four days, each `open`, `done`, `skipped`, `missed`,
`closed`, `proposed` or `declined` (`goalHabitDays`,
`workflow/goal_habit_done_proposal.dart`). Outcomes and closed days come
from `GoalRepository.habitOutcomes`, and the last two states from the
goal's proposal ledger. `habitOutcomes` reads completions in private
categories too, because a private completion still makes the day done, and
marks a day `closed` when the habit takes no completion for it
(`GoalHabitCompletionService.isRecordableDay`: before it began, after it
ended, paused, or a habit this device does not hold). A recorded outcome
wins over `closed`, and `closed` over what was asked. Both ledger reads for
the habit days go back `goalHabitLedgerDecisions` (200) decisions instead of
the 50 a card lists, so a refusal is not forgotten behind newer decisions
inside the four days. `_habitDays` contains a failed read: the wake goes on
without the section and without the tool.

`propose_goal_habit_done` (`goalHabitDoneTool`, defined beside the
proposal) takes `criterionId` and `day`. `GoalAgentStrategy` (the handler is
in its part `goal_agent_strategy_proposals.dart`) keeps one proposal per habit and day and refuses a day
that is not `open`, a day outside the four, and a criterion that is not a
habit of the goal. A wake that was shown no `habitDays` is told the goal has
no habit to mark and to say so. That answer is an accepted call that keeps
nothing, not a rejected one: an interactive turn with an unresolved rejected
tool fails, and the reply that tells the person would be lost with it.
Persistence writes the proposals as one pending change set on the goal with
`{habitId, day, title}` per item. Before it writes, `_habitProposalsStillOpen`
reads the ledger again and drops a day that got a proposal or a refusal
while the model ran. If that read fails, none is stored. No habit entry is
written by the wake.

The goal page shows each as a row in the agent's own card, in the grammar
the task card uses for its agent: *Habit · Mark done: title, weekday and
date* with ✕ and ✓ on the row and *Confirm all* under them
(`GoalSuggestionsBand`, `ui/goal_suggestions_band.dart`, built from the
shared `ProposalsSection` and `ProposalRow`). *Confirm all* says so when a
row could not be applied and leaves that row for another try. Rows come from
`selfTargetedSuggestionListProvider`, the goal's own proposal ledger with
one row per identical proposal. What was decided is listed under the rows
once the read is expanded. The band is absent for a goal that is not
active. Accepting reaches `GoalToolDispatcher`, which checks
`GoalHabitCompletionService.canRecord` and calls `markDoneIfOpen` for the
proposed day. A day that got an outcome meanwhile keeps it and the proposal
is settled. A day the habit does not take is refused for good, with two
exceptions that leave the proposal for another try: a day that is still
ahead on this device's clock, and a habit this device does not hold yet
(`knowsHabit`), since both pass once the clock or sync catches up. A failed
write leaves it pending. Without a journal stack the dispatcher has no
habit service and the proposal stays for another try.

![The habit check-off proposal](diagrams/goals-8.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> open
  open --> proposed: agent proposes the day
  proposed --> done: person accepts
  proposed --> declined: person declines
  open --> done: marked on the page
  open --> skipped: skipped on the page
  open --> missed: missed on the page
```

</details>

A check-in on a goal that counts a habit wakes the agent at once
(`goalCriteriaCountHabit` in `GoalAgentPhaseA`), as one on a goal whose
check-ins are the substance does.

### Marking an earlier day

*Earlier day* on `GoalTodayCard` opens `GoalEarlierDaysSheet`
(`ui/goal_earlier_days_sheet.dart`): per habit of the goal the three days
before today, each with what is recorded and a *Mark done* button for an
open day. It calls `markGoalHabitDone`, the day-taking form of the Today
card's own write, so the sheet, the Today card and an accepted proposal all
end in `GoalHabitCompletionService.markDoneIfOpen`. A day marked in the
sheet can be undone there. A day the habit cannot take, or a locked
category, disables the button. The sheet reads the week span
(`goalAgentProgressViewForSpanProvider`), because a calendar-week reading
on a Monday does not hold the days before it.

### The compact read

`update_goal_report` takes up to two `blocks` (`goalReportMaxBlocks`):

- `callout`: one line of at most 120 characters with a tone of `celebrate`,
  `steady` or `nudge`, drawn by `GoalCalloutBlock` as a
  `DesignSystemInlineCallout`.
- `progress`: no text. `GoalProgressBlock` draws the week's day marks and a
  progress bar from the goal's own count, and nothing for a goal without a
  single count.

`parseGoalReportBlocks` (`model/goal_surface.dart`) validates them, and a
block that does not parse refuses the report with the reason. Persistence
builds the A2UI v1.0 surface with `goalReportSurface` and stores its message
under `GoalReportProvenanceKeys.surface`, the callout line sanitized like
the rest of the read. `_GoalReportSummary` draws it through `GoalSurfaceView`
above the summary. The card then shows the summary and the first action.
The other actions, the reflection and the sections are behind *more*.
A report without blocks stores no surface, and a surface the A2UI processor
refuses draws nothing, so the words are the fallback either way.

## Timed check-ins and check-in time

A check-in is also a **measurable activity**: the time the user spends on it is
the span stored on its own journal entry, so "at least 3 minutes of reflection
a day" is an ordinary criterion over ordinary evidence.

- **Spoken:** the recorder already stores the recording's span on the
  `JournalAudio` entry.
- **Written:** the composer counts a writing session from the moment the user
  switches to writing — a running clock they can pause and resume, or replace
  by hand with a picked length — and `saveCheckInText` stores
  `dateFrom` = session start, `dateTo` = start + time counted. Closing the sheet stops
  the writing clock. A recording is its own session.
- **Corrected later:** every check-in beat on the timeline carries a time
  chip (`GoalCheckInTimeChip`). Picking a length rewrites the entry's
  `dateTo` through `JournalRepository.updateJournalEntityDate`, keeping its
  start, so the beat stays where it is.

`goalCheckInFrom` (`model/goal_timeline_item.dart`) is the one rule for what
counts as a check-in — not deleted; audio from the moment it is saved, or once
confirmed when it was recorded in the daily check-in panel; a written entry only
with words — shared by the timeline and the criterion, so
what the rail shows is what the goal counts. `goalCheckInTimeSpent` is the
span, never negative.

**`GoalCriterion.checkInTime`** (`targetMinutes`, window, aggregation,
`atLeast` by default) is a leaf like the tracked-time ones, in minutes:

![Timed check-ins and check-in time](diagrams/goals-9.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["EV"]}
  CI["check-ins linked to the goal row<br/>(goalCheckInFrom)"] --> RD["GoalSignalReader.read(goalEntryId)<br/>minutes per day it is about,<br/>in range, not after reference"]
  RD --> W["GoalSignalWindow.checkInDailyMinutes<br/>(one series per goal)"]
  W --> EV["GoalProgressEvaluator<br/>zero-filled like tracked time"]
  EV --> REGI["register · FACTS checkInTime leaf ·<br/>progress card in min"]
```

</details>

- The reader needs the goal's journal row, so `read` takes `goalEntryId`;
  Phase A and the progress view pass `GoalRepository.goalIdForAgent`. Without
  it the leaf reads no check-ins.
- A check-in write notifies the goal row (the two are linked), so a goal whose
  criteria measure check-in time (`goalCriteriaMeasureCheckInTime`) adds that
  row to its **immediate** subscription tokens: a check-in re-runs the €0
  evaluator at once, the habit check-off precedent. Goals that do not measure
  it keep the stale-only `GoalCheckInNotifier` path.
- The validator treats it like the hour leaves (no `count` aggregation, a
  finite non-negative target); a revision may move its minute target or
  window; the FACTS leaf names `targetMinutes` and points the agent at
  `userVoice` for what was said.
- The goal editor offers it from the *Add signal* picker, not as an
  always-suggested row: a daily window, summed minutes, at least N (3 by
  default), round-tripped by `GoalFormMapping`. Other shapes stay read-only.
- The card titles the dimension from the criterion's `title` (written in the
  author's language by the editor) and reads it in a localized minutes unit,
  resolved at render time because the state layer has no locale.

## The daily check-in panel

A goal that is about checking in has its whole daily check-in in one card,
[`GoalCheckInPanelCard`](../../lib/features/goals/ui/checkins/goal_checkin_panel_card.dart)
(ADR 0251). `goalJournalOf` says which goals: the check-ins are their substance
(`GoalCheckInWeight`) and the one criterion is a habit or check-in time. For
those the page draws no Today card, no week card and no reflect row, and the bar
has no mic. `goalJournalProvider` is null for every other goal and for one that
takes nothing new.

`goalCheckInDays` builds the last seven days from the goal's linked entries and
the habit's recorded days. A day is counted by the habit, or, for a goal that
measures time, by having a check-in. A day before the week is kept only while a
recording waits on it. `goalCheckInPanelProvider` adds the chosen day and the
stage:

![The daily check-in panel](diagrams/goals-10.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["review"]}
    [*] --> record: the day is empty
    record --> recording: Record for the day
    recording --> record: Discard, confirmed, or the take failed
    recording --> review: Stop
    review --> read: Confirm
    review --> record: Discard, confirmed
    read --> review: Don't count
    read --> recording: Record another
```

</details>

- **The day is fixed before the take starts.** `InlineRecorder` hands
  `checkInDay` to the recorder, and `SpeechRepository` stores it as
  `referencedDay` with `unconfirmed: true`. While it runs the panel stays on
  the take's day. A tap on another day is answered in words and moves nothing,
  and the mark beside them still says whether it records or is paused.
- **An unconfirmed recording counts for nothing.** `goalCheckInFrom` returns
  null for it, so the timeline, the criterion, compaction and the wake facts do
  not see it. `AutomaticPromptTrigger` transcribes it without waking the coach,
  and `GoalRepository.onlyUncounted` keeps its write from marking the
  report stale. Its writes announce `linkedUnconfirmedNotification`, so the
  local goal subscription does not wake for them either.
- **A take ends the request to record**, also with no card open
  (`GoalCheckInPanelController`). A card that opens later never starts one by
  itself, and one that opens on a running take sees it through to its review.
- **Confirming** (`GoalCheckInConfirmationService`) clears the flag, marks the
  habit through `markDoneIfOpen` and requests a content wake. It reports whether
  it marked the habit, and *Don't count* takes the habit back only then,
  not while another check-in counts for the day, and wakes the coach itself.
- **Confirm waits a moment after Stop.** It appears where Stop was, so the
  second tap of a double tap must not confirm what nobody has looked at.
- **Moving** a recording (`moveGoalCheckIn`) reaches the days the panel shows,
  and the moved one stays in front where another waits on the new day.
  A counted one takes its habit day along, whoever marked that day. The day it
  leaves keeps its mark while any other check-in of the goal counts there.
- **Undoing and moving are all or nothing.** The entry is written first; when
  the habit's day then cannot be written, the entry is put back and the panel
  says that nothing was saved. Both go by the day as stored, since another may
  have synced in, and confirming refuses a day other than the one shown.
- **What waits is always reachable.** The panel opens on the day of a waiting
  recording, every other day leads back to it, and the goal's row on the Goals
  page names it. An empty day also offers to take the recording.
- **The words.** The coach's compaction of the check-in is the summary. Without
  one the panel shows how the user's words begin, or that they are being
  transcribed, or that this failed with *Try again*. A summary is announced only
  right after confirming, while the coach may run by itself and has a model, and
  no longer once a run ended without one.

## The daily briefing

The briefing is not a new artifact: it is the **day's first standing report**,
written whether or not anything transitioned, with its weight on what comes
next.

![The daily briefing](diagrams/goals-11.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["PB"]}
  TICK["cadence tick (goal-cadence token)"] --> COV{a report already covers\nthe period under this spec?\nGoalWakeFacts.periodReported}
  COV -- yes --> NOOP["no briefing — at most one a day"]
  COV -- no --> AU{automatic updates on?}
  AU -- no --> NOOP
  AU -- yes --> ARM["arm the period's escalation\n(same path as a transition)"]
  ARM --> PB["Phase B: goalDailyBriefingDue\n(no pending chat message)"]
  PB --> FACTS["FACTS reporting:\ndailyBriefing, materialChange=true,\npreviousBriefing {tldr, nextSteps}\n+ appended DAILY BRIEFING instruction"]
  FACTS --> REP{report written?}
  REP -- no --> RETRY["one pinned retry:\nupdate_goal_report only"]
  REP -- yes --> OUTB["report: tldr + nextActions\n(later leads with concrete steps)"]
  RETRY --> OUTB
  OUTB --> PAGE["goal page: summary, then\n'What's next' and its steps"]
```

</details>

- **Only the cadence tick asks.** A tick without a report for the day arms
  the briefing; signal wakes never do, so a Phase B that fails is retried by
  tomorrow's tick rather than by every check-off. The cadence record carries
  `goal-cadence` as a trigger token for this (`goalCadenceTickRequested`);
  records written before re-arm with it on their next run.
- **The rule rides the wake, not the system prompt.** The prompt is at its
  hard ceiling and holds only rules every turn needs; the briefing's
  instruction (`goalDailyBriefingInstruction`) is appended to FACTS on the
  wakes it applies to. `materialChangeSinceLastReport` is true for a new
  period without its report, so prompt rule 5 never tells the model to stay
  silent on the morning read.
- **Continuity.** `goalPreviousBriefingFacts` hands the wake the previous
  period's report as stored — its `tldr`, and `nextSteps` from the persisted
  `nextActions` list (the steps the user actually saw). Today's briefing says
  which of them the evidence shows happened.
- **Chat is never the briefing.** A turn answering the user does not take the
  briefing instruction or its forced retry, even before the day has a report.
- **Where it reads.** The goal page's summary is followed by a *What's next*
  heading over the report's steps. The Goals page does not quote the
  reports: its rows are counted from progress (see *What needs you today*).
- **Acting on Today.** A live question offers the linked voice and written
  check-ins. Otherwise a single habit criterion with a current, visible,
  recordable and unfinished habit names the habit beside *Mark done*. A
  composite opens `GoalLogTodaySheet` filtered to those eligible habits.
  Report prose never selects a write target. Linked data and ambiguous
  suggestions retain navigation to the goal. The leading card carries
  the primary action. A goal can be on track by trend while still needing
  its next step. Today retires that advice on achievement or the evaluator's
  actual `rootSatisfied` verdict for the current goal.
- **Freshness.** A stale agent state suppresses the quote. A confirmed
  write, the overview's outcomes or today's projection can establish that
  a habit is recorded, including skips and misses. The row acknowledges
  the outcome immediately and withholds the report until its creation
  time follows the winning edit's `writtenAt` for every relevant outcome.
  The overview also updates the open sheet. If it sees a newer edit while
  a save is pending, that edit takes precedence when the save returns.
  Quick actions recheck the day's winning outcome, including private
  entries, inside the [journal insert transaction](../architecture/persistence.md#conditional-journal-writes).
  A settled day refreshes progress and shows *Recorded today* without a
  success check or retry error. In goal details, the open sheet follows
  today's winning habit records. A new edit takes precedence over the
  sheet's initial snapshot and any pending acknowledgement. Explicit
  corrections in goal details can still replace an outcome. Only
  successes, skips and misses count here. A clear
  leaves a null row in the [habits](habits.md) heatmap's `allByDay` map
  and reopens the action on Today.

## The briefing language

Every word a goal agent writes — the daily briefing, the standing report, a
banner, a question, a chat reply — is in **one language the wake names**
(ADR 0158). The system prompt says *FACTS language in prose*; FACTS always
carry `language`.

![The briefing language](diagrams/goals-12.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart TD
  %% draw: {"focal":["FACTS"]}
  CFG["AgentConfig.languageCode\n(the goal's agent identity)"] --> PICK{a supported\nlanguage picked?}
  PICK -- yes --> CHOSEN["chosen: e.g. fr (French)"]
  PICK -- "no / unknown code" --> READ["GoalRepository.journalLanguage:\ngoal row → its category →\ndefaultLanguageCode"]
  READ --> JOUR{a supported\nlanguage?}
  JOUR -- yes --> JOURNAL["journal: e.g. de (German)"]
  JOUR -- "no / read failed (logged)" --> UNSET["unset: the language of the user's\nown words; English when none"]
  CHOSEN --> FACTS["FACTS language"]
  JOURNAL --> FACTS
  UNSET --> FACTS
```

</details>

- **Where it lives.** `AgentConfig.languageCode`, on the identity, synced with
  it. It is the agent's setting, not part of the goal: a spec revision would
  supersede the banners and retract proposals over a change that left the goal
  as it was, so the edit page saves it with
  `GoalAgentService.updateBriefingLanguage` beside the revision, and a
  language-only edit mints no version. The change applies from the next
  report; nothing is re-run for it.
- **Null follows the journal** — the default language of the category the goal
  is filed in, which is the category its check-ins are recorded into. The
  workflow reads it at wake time through the injected
  `GoalJournalLanguageReader` (`goalJournalLanguageReaderProvider`), so a
  category whose language changes, or a goal moved to another category, is
  briefed in the new language on its next wake. A picked language is not
  second-guessed: the journal is not read at all.
- **Contained like the charter.** A journal that cannot be read costs the wake
  only its fallback, and is logged as *goal journal language unavailable for
  this wake*; the wake still runs.
- **The edit page.** *Briefing language* sits in *Your agent* under the agent's
  name: *Automatic · German* while the goal follows a journal that names a
  language, *Automatic* when it names none, the language's name once one is
  picked. The language picker's *Clear* returns it to Automatic. The journal
  language shown is the one of the category picked **on the form**, read from
  the watched category list, so a category edited in Settings — or picked
  above — reaches the field live. When a picked language and the journal's
  differ, `goalBriefingLanguageSuggestion` offers the journal's under the
  field (*Your journal is in German now.* / *Use German*), applied only when
  taken. The language is part of the edit fingerprint, so leaving with a
  changed one asks first.
- **Unknown codes read as unset.** `goalSupportedLanguage` accepts only
  `SupportedLanguage` codes; anything else (a newer client's code) falls
  through to the journal and is never overwritten by an untouched form.

## The charter

A goal says what it is *for* in its **charter** (ADR 0140): text entries the
user writes under *About this goal* on the goal page. The criteria say what is
measured; the charter says what the goal is about and how to coach, which is
the only definition a journaling or purpose goal really has. The card sits under
the progress, shows three lines of each entry with *Show more*, and is absent
while there is none; the bar's **+** adds one.

![The charter](diagrams/goals-13.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["SEL"]}
  subgraph Journal["journal database"]
    G["GoalEntry (goal row)"]
    C["JournalEntry / JournalAudio — charter entry"]
    K["JournalEntry / JournalAudio — check-in"]
    C -- "CharterLink\n(entry → goal)" --> G
    G -- "BasicLink\n(goal → entry)" --> K
  end
  SHEET["About this goal sheet\ntext or dictation"] --> C
  REC["recording strip, no parent\nsaved at Stop\nthen attachCharterRecording\nthen transcription"] --> C
  G -. "outgoing links only" .-> READERS["check-in readers:\ntimeline, checkInSources,\ncheck-in minutes"]
  C --> CL["JournalDb.charterLinksToGoal\n(to_id, type)"]
  CL --> SEL["goalCharterSelection\nwritten order, 1,200 tokens"]
  SEL --> F["FACTS charter section\n+ interpretationPolicy"]
  SEL --> WARN["page: over-budget notice"]
```

</details>

- **The direction is the invariant.** A check-in is linked *from* the goal
  (`createDbEntity(linkedId:)`); a charter entry links *to* it
  (`EntryLink.charter`, `fromId` = entry). Every check-in reader starts from
  the goal's outgoing links, so a charter entry is never a check-in — not on
  the timeline, not in check-in time, not compacted — without any reader
  filtering by type. An older build folds `CharterLink` into a `BasicLink`
  that still points into the goal, so it shows a plain note there and never
  a check-in. It stores the folded row as basic and keeps the charter-derived
  id, so once that device upgrades `charterLinksToGoal` recognizes the row by
  its id (`entryLinkId` with the charter type) — sync will not replay it.
- **Writes go through `GoalRepository`.** `createCharterEntry` writes the note
  in the goal's category and privacy, then the link, and deletes the note
  again if the link is refused. Edits and deletes pass the goal id as
  `linkedId`: the goal is not the entry's parent, so without it neither the
  page (`goalCharterEntriesProvider`) nor `GoalCheckInNotifier` would hear of
  the change. A new entry notifies the goal through its link.
- **Dictation, or a recording kept.** The sheet drives the shared
  `ChatRecorderController` and adds the transcript to the field, answering
  only to a take it started — the goal chat shares that recorder. A
  recording made from the bar's **+** (`recordGoalCharterEntry`) is a take on the
  recording strip (`RecordingSession.start`) with **no parent**, and the
  user stays on the goal; its id arrives once the take is saved at Stop,
  then it is linked by `GoalRepository.attachCharterRecording` and transcribed by
  the caller, since the recorder's own automation keys on a parent. A
  recording whose link is refused or throws **stays in the journal**,
  unlinked, and the toast says so: a written note that fails to link is
  deleted again because its words are still in the sheet, but a recording
  exists nowhere else. Dictation into the sheet saves a take whose
  transcription failed to the journal too; should the journal refuse it,
  the audio file is left on disk rather than deleted and the message claims
  nothing about the recording
  ([chat input](agents/chat-input-and-reasoning.md)). Its
  transcript is what the agent reads, so `charter()` leaves a recording out
  until it has words; the card plays it and shows the transcript state with
  the check-in rail's rule (`transcriptStatusOf`) and Retry, drawn by the
  shared `RecordingTranscript`; heard words stay its own tap-to-edit text. The chat
  has no write path and the agent no tool for the charter.
- **A transcript landing marks nothing stale.** It is written to the
  recording, whose parents do not include the goal; linking the recording
  already marked the report stale. `goalCharterEntriesProvider` listens on
  its entries' own ids as well as the goal's for that reason.
- **Every wake reads it.** `GoalAgentWorkflow` reads it through the injected
  `GoalCharterReader` and renders `charter` right after `goal` — briefings,
  escalations and chat turns alike. A goal without one renders exactly as
  before, and a read that throws is logged and costs only the charter.
- **Bounded, and honest about it.** `goalCharterSelection` keeps entries in
  written order until the next would exceed `goalCharterTokenBudget` (1,200
  of the wake's 8k); a first entry larger than the budget is cut rather than
  dropped. FACTS carry `omittedEntries` / `firstEntryTruncated`, and the page
  runs the same selection (`goalCharterFitsBudget`) to say when the agent
  cannot read it all.
- **Coaching, not measurement.** The section's `interpretationPolicy` lets
  the charter set focus, framing, questions (into `nextActions.later`) and
  tone, and never the track status, the criteria or the contract's rules. The
  system prompt is unchanged; the rule rides with the data, as `userVoice`'s
  does.
- **A charter edit marks the report stale; it does not wake the agent.** For
  a goal that measures check-in time it also re-runs the €0 evaluator, since
  any write notifying the goal row is that goal's immediate token.

## Recall

A wake carries a bounded slice of the past: the check-in summaries that fit
`userVoice`, the long-range digests, the twelve newest observations and the
older ones the agent filed `critical` (ADR 0146). The system prompt's
*Memory* step asks for an observation whenever the user's message or a
`sinceLastReport` check-in in `userVoice` shows something new about them —
circumstances, mood, obstacles, what helps, how coaching lands — and not
already in `observations`, since check-ins stay in `userVoice` across wakes;
the closing "call no tools" step yields to it; a prompt
that said only what observations were *not* for got next to none.

**Older observations are digested by month (ADR 0156).** On automatic wakes,
the shared `ObservationDigestService`
(`agents/memory/observation_digest_service.dart`, ADR 0176 — with the goal
prompts and stored names of `goals/service/goal_observation_digest.dart`,
reached through the check-in digest service's `observationDigests`) condenses
each finished local calendar month of notes into one digest with the wake's
model, under a prompt for the goal's `GoalCheckInWeight` — a journal keeps
themes, open questions and how thinking moved; a measured goal keeps
constraints and patterns. At most two months a wake, newest first, stored as
`goal_observation_digest` actions keyed by `(agentId, YYYY-MM)` with the note
ids they cover. A digest is rewritten only when a note it has not seen syncs
in, folding its earlier text in, so the 180-day observation prune never loses
what a digest already holds. **A digest is checked against what the person said (ADR 0170).** The notes
are the agent's reading and can be wrong from the start; condensed alone, a
wrong note is kept faithfully and outlives the evidence. The digest call
therefore also reads that month's check-ins and substantive chat turns —
the wake's own `_reconcileCheckIns` sources, oldest first, within 6,000
tokens shared evenly (at most 300 a check-in, so a busy month is read in
part rather than its newest not at all) — as evidence: a claim their words contradict is written
as what they said, repeated notes are said once, a claim their words do not
touch stays, and nothing no note is about is added. Each digest records the
check-ins it was checked against (`checkedCheckInIds`, each an id and a hash
of its words), so a digest written before the check, a check-in that turns
up later, or one whose transcript is corrected has it written again —
also for a month whose notes are long pruned, from its earlier text, changed
only where their words contradict it. Live runs on three models set the
rest (ADR 0171): the earlier text is folded in only for
notes that are gone; with every note still listed the digest is written from
the notes, so a rewrite never drifts. The call may spend 4,000 completion
tokens, because a model that reasons first is charged for the reasoning, and
the text it stores is cut to 400. The
running month is digested the same way on every automatic wake that brings a
note or a check-in it has not seen, once it holds notes the wake does not
show verbatim; a finished month is written whether shown or not.

![Recall](diagrams/goals-14.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["Digested"]}
    [*] --> Undigested: first note of the month
    Undigested --> Digested: automatic wake, month finished\nor notes beyond the verbatim ones
    Digested --> Outdated: a note it has not seen\nor a check-in it was not checked against
    Outdated --> Digested: automatic wake rewrites it\nfrom notes, earlier text and the month's words
    Digested --> Digested: notes pruned after 180 days\n(text and ids stay)
```

</details>

`goalObservationMemory`
(`goals/workflow/goal_observation_recall.dart`) reads the window once (1,000
notes with digests wired, 200 without) and FACTS carries `observationDigests`
— month, note count, text — newest first within 600 tokens, skipping a month
whose every note is already listed verbatim. `search_goal_memory`
reaches the rest (ADR 0057 decision 1): every check-in in the user's own
words, the whole chat, the agent's observations, and every stored month
digest of them (ADR 0169). Three full-length digests fill the 600 tokens, so
a wake shows about the newest three months; an older month, whose notes the
sweep has pruned, is reachable only because recall reads its digest
(`readGoalObservationDigests`) as an `observationDigest` entry dated the last
day of its month. FACTS names the months left out in
`observationDigestsNotShown` — how many, and the first and last — so the
agent knows there is something older to recall and which period to ask for.

![Recall](diagrams/goals-15.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
    participant M as model
    participant S as GoalAgentStrategy
    participant R as GoalMemorySearch
    participant C as AgentLogCompactor
    M->>S: search_goal_memory {query | ids}
    S->>R: searcher(args) — at most 3 per wake
    R->>R: read check-ins (full text) and allDialogue
    R->>R: read stored month digests
    R->>C: inline events beside the agent's observations
    C-->>R: hits, newest first
    R-->>S: formatMemorySearchResult — 250 tokens a hit, 1,500 in all
    S-->>M: tool result, then one continuation turn
    M->>S: the calls the wake still needs
```

</details>

- **A date goes in the period, never in the words.** Keywords match an
  entry's text, so "March ice shelf" finds nothing written in March unless
  it says so. `from` / `to` take local days (`YYYY-MM-DD`, both inclusive)
  with keywords or alone — a period alone reads what was said then. A bound
  that is not a day on the calendar (`March`, `2026-02-30`) is dropped, and
  the result names the period it searched.
- **The wake says how far back there is to recall.** `userVoice.history`
  (`goalUserVoiceHistory`, `goals/logic/goal_user_voice.dart`) carries the
  number of check-ins and the first and last local day they span, ahead of
  the entries: the block shows a slice, and without the span the agent
  cannot tell a short history from a long one it should search. It counts
  every live check-in with words `_reconcileCheckIns` read, summarised or
  not — a recall reaches them all. Recordings without a transcript are
  counted apart, as `recordingsWithoutTranscript`; the block renders with
  the line alone when they are all the goal has.
- **One helper, two agents.** The tool's schema, parsing and rendering are
  `lib/features/agents/memory/memory_search.dart`, shared with the day
  agent's `search_memory`; the goal supplies its corpus
  (`goalMemoryEvents`) and the wake budget it renders within.
- **Read on demand, nothing captured.** The sources are read when a recall
  runs: `GoalRepository.checkInSources` — the reader every automatic wake's
  check-in compaction already uses — and `GoalChatHistoryService.allDialogue`,
  unbounded and read by recall alone.
  Each is contained — one that cannot be read costs the recall that source,
  logged, never the wake.
- **The loop takes one more turn, and only then.** The strategy's
  `getContinuationPrompt` stays null — the contract's "never nags" — except
  right after a batch that recalled, so the model reads what it asked for.
- **Every outcome is an answer.** No recall wired, the per-wake cap reached,
  a search that failed: each is returned as the tool's answer, never a
  rejection. A rejected call stays unresolved, and an unresolved interactive
  batch withholds its reply — a search must never cost the user their answer.
- **Bounded output.** A keyword hit is cut to `goalMemoryHitTokenBudget`
  (250); pulling it up by id reads it whole, up to
  `goalMemoryResultTokenBudget` (1,500) less a 200-token reserve for the
  entry's details and links, so the whole response stays inside the budget
  every recall's result also stops at, counting what it left out.
- **The evals.** The outcome evals tolerate a recall like an observation; the
  compaction eval withholds the tool, because its probes measure what each
  compaction arm leaves in `userVoice`. The system prompt is unchanged — the
  tool's description says when to recall.

## Durable facts

What the user tells the agent about themselves and the goal — a constraint,
a preference, how they want to be coached — outlives the conversation it was
said in through `remember_goal_fact` (ADR 0057 decision 1, ADR 0141). The
facts are the shared knowledge store's entries (`PlannerKnowledgeEntity`,
`lib/features/agents/knowledge/`) under the goal agent's id.

![Durable facts](diagrams/goals-16.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["confirmed"]}
    [*] --> proposed: remember_goal_fact,\nany other wake or inferred
    [*] --> confirmed: remember_goal_fact, userStated on the\nuser's own chat turn, grounded in their words
    proposed --> confirmed: Confirm on the goal page
    proposed --> retracted: Forget
    confirmed --> confirmed: Edit (re-confirms)
    confirmed --> retracted: Forget
    retracted --> [*]
```

</details>

- **The caller vouches, never the model.** `goalFactIsUserConfirmed` keeps a
  fact only when its `source` is `userStated`, the wake answers the user's
  own chat message, *and* at least `goalFactGroundingShare` (half) of the
  content words of both its statement and its hook appear in that message
  — the hook too, since a wake past the knowledge budget reads it in place
  of the statement. `GoalAgentStrategy` decides
  once, from the pending message, and both answers the model and hands the
  decision to persistence (`rememberedFacts`), which passes it as
  `userConfirmed` to `AgentKnowledgeService.propose`. A briefing that reads a
  check-in quoting someone can therefore only propose, and so can a chat
  turn whose "ok" the model pairs with a sentence it read elsewhere. Re-using a key supersedes (recency
  wins in `activePlannerKnowledge`).
- **Written with the wake's outputs.** Facts are stored in the output
  transaction beside observations. A fact the store refuses — or cannot read
  the prior version of — is logged and dropped, never the rest of the
  output; like a recall, every outcome of the tool is an answer, so a
  remembered fact never withholds the user's reply.
- **Read on every wake.** `goalKnowledgeFacts` renders the confirmed facts as
  FACTS' `knowledge` section after `charter`, in key order within
  `goalKnowledgeTokenBudget` (600) — a fact past the budget reads as its
  hook, and past even that it is counted. Its policy keeps measured FACTS
  above it.
- **Reviewed on the goal page.** `GoalKnowledgeSection` shows the shared
  `AgentKnowledgePanel` under *About this goal* once there is anything to
  show. A proposal is the agent asking — an agent-toned callout under "Did
  I get this right?" with Confirm and Forget; a confirmed fact is plain text
  with Edit and Forget behind its menu, and a fact past `reviewAfter` asks
  "Still true?" in place, where confirming renews it (clears `reviewAfter`).
  A wake's completion notifies the agent id, which refreshes it.

## Questions

An automatic wake may ask the user one question in the goal chat
(`ask_goal_question`, ADR 0146) — the one way the agent opens a conversation.
`goalQuestionAllowed` decides whether the tool is offered at all, so the
model is never shown a tool it may not use:

- never on a chat turn — the user is already talking;
- only when `reporting.newCheckInsSinceLastReport` is above zero, the
  question following up something in a `sinceLastReport` entry;
- not while the agent's previous question is unanswered
  (`GoalChatHistoryService.latestAgentQuestion`), and not twice on one day.

The question is an agent message with tool name `reply_to_user` and operation
id `goal-question:<runKey>`. A reply without an operation id is paired with
the nearest unanswered user turn, so the marker is what keeps a question from
being read as an answer.

It may raise a banner, in the model's words — which may name what the user
wrote — and shown only while private entries are (ADR 0147). The stored
brief holds the localised generic headline and call to action from
`deviceMessages()`; the model's headline and tagline ride in provenance and
`nudgeDisplayBrief` shows them while the `private` config flag is on. Tone is
never roast. It is a `goalNudge` whose tap route is the goal chat, and its
lifecycle is its own:

![Questions](diagrams/goals-17.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["active"]}
    [*] --> active: wake persists the question\n(dismissal cooldown off)
    active --> retired: the user's next chat turn\n("answered in chat")
    active --> dismissed: the user dismisses it
    active --> expired: its lifetime runs out
    retired --> [*]
    dismissed --> [*]
    expired --> [*]
```

</details>

The status sweep that retires ad banners a status no longer permits, the
sweep that retires them once today's part is done, and the
48-hour freshness rule all skip it. It is not an ad either:
`_specScopedNudges` leaves an undismissed question banner out of everything
ad-facing — the P5 requirement, the FACTS ad sections, the ids retire and
rerun may name — so it never stands in for the status banner an off-track
goal needs. With a dismissal cooldown running, the
question is still asked; only its banner is withheld.

## Tasks that serve a goal

A goal is tied to the tasks that move it by `GoalLink`s from the goal's
journal row to each task (ADR 0194). `GoalTaskRepository` reads and writes
them: `tasksOf(goalId)`, `goalsOf(taskId)`, `link`, `unlink` and `setGoals`,
which writes only the difference to a chosen set. `link` and `unlink` answer
for the outcome, not the write: a link that is already live stands, and a
removal that left the link live did not land. A task may serve several
goals. The task page's *Goals* row reaches it through two ports the
composition root fills
([task detail](tasks/detail-composition.md#one-section-two-hosts)), and
`showGoalPicker` in
[`goal_picker_sheet.dart`](../../lib/features/goals/ui/goal_picker_sheet.dart)
is the multi-select over the active goals; a goal the task serves that is no
longer active stays selected through Apply.

**The next step is derived.** `goalOpenTasks` orders a goal's open tasks by
due date, then newest first, and its first element is the next step. Nothing
stores it, so finishing the task promotes the next one. `GoalNextStepCard`
shows it on the goal page, with how many more are open and done, and is absent
while no task serves the goal; *Add next step* in the bar's **+** makes a task in the goal's category, as private as the
goal, linked before it opens.

**The agent reads the work.** `goalWorkFacts` renders the FACTS section
`work`: `nextStep`, up to five `otherOpenTasks`, `openTaskCount`, up to five
`recentlyDone` and `doneTaskCount`, titles cut at 120 characters. A read that
fails costs the wake its `work` section and is logged; it never fails the
wake.

**The agent may propose one.** `propose_goal_next_step` (`title`, optional
`due`) is on the wire only while no earlier proposal waits and either
`work.nextStep` is null or the wake answers a user message
(`goalNextStepAllowed`, `asking`; [ADR 0204](../../docs/adr/0204-a-reply-takes-back-what-the-wake-could-not-do.md)), and the strategy takes it once per
wake. On a wake nobody asked for the same check runs again before the proposal
is stored, so a step the user added while the model ran drops it. One the user
asked for is stored regardless, since the reply says it waits there. Its rules live in the tool description, because the system prompt is at
its size cap.

![Tasks that serve a goal](diagrams/goals-18.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  %% draw: {"focal":["pending"]}
    [*] --> offered: no proposal waits, and no open task\nserves the goal or the user is asking
    offered --> pending: a wake calls\npropose_goal_next_step
    pending --> offered: the user rejects it
    pending --> open: the user confirms it\n(task made and linked)
    open --> offered: the task is done or rejected
```

</details>

A proposal is a self-targeted pending change set, shown in the goal page's
pending changes. Confirming it runs `GoalToolDispatcher` →
`GoalNextStepService.accept`, which derives the task's id from the change
item's `ChangeEffect`: the same proposal accepted on two devices makes one
task, a second acceptance only writes a missing link again, and a task the
user deleted since is neither brought back nor relinked.

**A task's edit does not wake the goal.** `parentLinkedEntityIds` leaves
`GoalLink` rows out, and `updateDbEntity` drops the goals of a link an older
build stored as a `BasicLink` (ADR 0194), so editing a linked task never
notifies the goal's row, which the agent reads as a check-in.
`goalTasksProvider` watches every linked task id for the same reason, the
ones the private filter hides included. `GoalCheckInNotifier` keeps each watched
goal's task ids instead, re-read when the goal's row is written, and marks
the goal's report out of date when one of them changes. Linking or unlinking
still notifies both ends once.

## Unknown criterion kinds

A criterion kind this build does not know decodes as
`GoalCriterion.unsupported` instead of dropping the goal (ADR 0145). It keeps
the node it arrived as under `unsupportedSource`, because the inbound sync
persists what it decoded; `GoalCriterion.fromJson` reads that source rather
than the stub, so an updated build recovers the criterion. `goalCriterionHasUnsupported` then fences the
goal on this device:

- Phase A re-arms the cadence and returns before the register write, so a
  device that cannot evaluate a leaf never overwrites the register a newer
  device wrote.
- Phase B skips the automatic wake; a chat turn fails with "goal holds a
  criterion this version cannot read".
- `applyGoalRevisionChanges` rejects with a request to update the app, and
  `GoalSpecValidator.authoringIssues` refuses the tree on every authoring
  route.
- The detail page hides editing and shows one callout at the top.

Every other switch treats the leaf as unreadable rather than failed — no
samples, no attainment, no validation issue — and FACTS render it as
`{"criterionId", "unsupported": true}`.

## Goals that follow goals

One goal can follow another: the day the followed goal's part is done is a wake
for the follower's agent, which then decides what that means for it.

- **The follow is a link**, `AgentLink.goalFollows`, from the follower's agent
  to the followed goal's agent, with an id derived from the pair
  (`goalFollowsLinkId`) so two devices that set the same follow write the same
  row. `GoalFollowService.follow` keeps a goal following at most one other:
  setting a follow soft-deletes any other, and null ends it.
- **Phase A announces a done day after its transaction commits.** When a tick
  persisted and `facts.todayPortionMet` holds, it calls `onTodayPortionMet`,
  which the provider wires to `GoalFollowService.wakeFollowers`.
- **The follower is woken beside its own pending wakes**, never in their place
  (`supersede: false`), with the trigger token
  `goal-followed-done:<followedAgentId>`.
- **The follower reacts only while its own day is still open.** Its Phase A
  reads the token (`goalFollowedDoneFromTriggerTokens`) and, when its own
  `todayPortionMet` is false, calls `onFollowedGoalDone`, which reads
  `goalFollowedDoneHandlerProvider`.
- **Goals do not know who reacts.** That provider is null by default; the
  composition root registers the handler. Today there is one: the
  [planning chat](daily_os_next/planning-chat.md)'s evening prompt, which
  offers to plan tomorrow.

![Goals that follow goals](diagrams/goals-19.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
sequenceDiagram
    participant A as followed goal — Phase A
    participant S as GoalFollowService
    participant O as WakeOrchestrator
    participant B as follower — Phase A
    participant H as goalFollowedDoneHandlerProvider
    A->>A: tick persisted, todayPortionMet
    A->>S: wakeFollowers(agentId)
    S->>O: enqueueManualWake per goalFollows link
    O->>B: wake with goal-followed-done token
    B->>H: own day still open: handler(agentId, followedAgentId)
```

</details>

Both hooks sit at the end of the tick, after its persist step, so the provider
wraps each in a guard that logs a failure under `goalFollow` and lets the wake
succeed. Their conditions differ:

- `onTodayPortionMet` needs a tick that **persisted** a done day and was
  **not** itself woken by a followed goal. It runs on every such tick, not
  only the first, so whatever a handler starts must be idempotent.
- `onFollowedGoalDone` needs the `goal-followed-done` trigger token and an own
  day that is still open (`!todayPortionMet`). It does not ask whether this
  tick persisted anything.
- `GoalFollowService.follow` refuses a follow that would close a circle — a
  goal following itself, or one that already follows it directly or through
  others — with an `ArgumentError`, inside the transaction and before any
  write. That check sees this device's links only: two devices can each
  write half of a circle, and sync keeps both links. The tick is what holds
  then — one woken by a followed goal passes nothing on, so a circle wakes
  each goal once and stops. The price: a goal whose own day becomes done in
  the very tick a followed goal woke announces it on its next tick instead.

## The promise

A promise is the goal's answer to the moment it usually fails: a situation
and what the user does then. It is a `HabitDefinition` with a `cue` (the
situation) and a `goalAgentId` (ADR 0195); the habit's name is the answer.
[`goal_promise.dart`](../../lib/features/goals/logic/goal_promise.dart)
holds the rules: `isGoalPromise` is "has a cue", `goalPromiseOf` picks the
goal's active, undeleted promise changed last (one per goal; the greater id
when two were changed at the same instant, so devices agree), and
`goalPromiseKept` counts the days of this calendar week, up to today, with a
`success` completion.

`GoalPromiseService` writes it. `save` rewrites the promise the goal has or
creates a daily habit in the goal's category, as private as the goal, and
writes nothing while either part is empty; `remove` sets `deletedAt` on
every live promise of the goal, so a copy a second device made does not take
its place. The service reads past the private-entry gate
(`getAllHabitDefinitionsAllPrivate`): a private goal's promise is private,
and a write that could not see it would make a second one.
`GoalPromiseCard` sits under the next step on the goal page: the situation,
the answer as the dominant line, the count, and *I kept it today* or *Undo*,
which write through `GoalHabitCompletionService` for today's goal day. Tapping
the words edits them. A goal without a promise has no card; an active one is
offered a promise in the bar's **+**. A dormant goal shows its promise without
any control. While private entries are hidden a private promise shows no card
and is not offered again, which would rewrite the hidden one. The count
(`goalPromiseKeptProvider`) is read again when a habit is checked off and at
midnight.

A promise is not a criterion and never moves the verdict. The Habits
surfaces leave it out ([Habits](habits.md#what-the-tab-controller-derives)).
The goal's agent reads it as `promise` inside the `work` facts: `when`,
`then` and `keptDaysThisWeek`.

## Habits the coach proposes

A habit is proposed, edited and written one way, wherever it comes from
([ADR 0215](../../docs/adr/0215-a-habit-is-proposed-one-way-everywhere.md)).

![Habits the coach proposes](diagrams/goals-20.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
flowchart LR
  %% draw: {"focal":["APPLY"]}
  SETUP["guided setup\npropose_goal_setup"] --> PARSE["parseGoalHabit\ndays need the user's words"]
  WAKE["wake, check-in or chat\npropose_goal_habit"] --> PARSE
  PARSE --> MATCH["matchGoalHabits\non the device"]
  MATCH --> REVIEW["row, and the sheet\nhabit, count, days, check-off"]
  REVIEW -- "the user accepts" --> APPLY["GoalHabitProposalService"]
  APPLY --> HABIT["HabitDefinition\nmade or linked"]
  APPLY --> COUNT["GoalCriterion.habit"]
  APPLY --> DAYS["days done\nwhere none is recorded"]
```

</details>

- **The proposal** is a `GoalHabitProposal`
  ([`goal_habit_proposal.dart`](../../lib/features/goals/model/goal_habit_proposal.dart)):
  title, times a week, the habit it stands for, days already done with the words
  they came from, and an `AutoCompleteRule`. `goalHabitFields` is the schema both
  tools share.
- **Days need the user's words.** `parseGoalHabit` keeps the days, single ones or
  a stretch, only when `doneQuote` stands in what the user said, and only inside
  the last `goalHabitBackfillDays` (90). The sheet shows them on a calendar under
  *Worked out from "…". Please check.*
- **Matching is local.** `matchGoalHabits`
  ([`goal_habit_matching.dart`](../../lib/features/goals/logic/goal_habit_matching.dart))
  compares the title and the model's `searchWords` with the habits on the device.
  The same words in any order are the same habit, so accepting links it. A
  partial match only the user can settle (`goalHabitNeedsChoice`): accepting the
  row opens the sheet, with how often each candidate was done lately, and
  *Confirm all* leaves it. The model is never told of a match.
- **The tool.** `propose_goal_habit`
  ([`goal_habit_tool.dart`](../../lib/features/goals/workflow/goal_habit_tool.dart))
  is offered in every wake. `GoalHabitAsk` keeps one proposal per habit
  in a wake, says so when one already waits, and drops one the user declined
  unless they are asking for it now. It is stored as a pending change item on the
  goal and shown in `GoalSuggestionsBand`, in the coach's card.
- **Applying** is `GoalHabitProposalService.apply`: the habit (`ensureHabit`), its
  count in the goal (`GoalSpecRevisionService.linkHabit`) and the days
  (`backfill`, through `GoalHabitCompletionService.markDoneIfOpen`). A new
  habit's id comes from the setup session or from the item's `ChangeEffect`, so a
  second try and a second device find the same one. A day with an outcome keeps
  it. A day that could not be saved throws, which leaves the proposal open.

## The guided setup

`/goals/new` (`goalSetupPath`) is how a goal is made from the Goals list: a
short talk, one proposal, one acceptance. The form stays at `/goals/create` and
is reached from the session with *Fill it in myself*, which carries the first
answer along.

![The guided setup](diagrams/goals-21.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> asking: the first question
  asking --> following: answer
  following --> asking: the model asked one more
  following --> thinking: enough is known, the fourth\nanswer, no question in 15 s
  asking --> thinking: That's all
  following --> thinking: That's all
  thinking --> proposal: the model proposed
  thinking --> failed: no model, error or 40 s
  failed --> thinking: Try again
  failed --> asking: Change my last answer
  proposal --> proposal: a part changed, or the write failed
  proposal --> [*]: accepted, the goal's page opens
```

</details>

`GoalSetupController`
([`goal_setup_controller.dart`](../../lib/features/goals/state/goal_setup_controller.dart))
holds the step, the questions asked with their answers, and the measurables the
user picked. `back()` returns to the last question answered, with its answer in
the field; what a model sends after the user moved on is dropped. Nothing is
written before *Yes, start*.

**The questions follow from the answers.** The first is fixed.
`askGoalSetupQuestion`
([`goal_setup_questions.dart`](../../lib/features/goals/service/goal_setup_questions.dart))
asks the model for each later one through a forced tool, up to
`goalSetupQuestionLimit` (4) in all. Its rule is to find out first whether the
work is under way: then it asks what to count, how often, and on which recent
days it was done, never for a small first step. No usable question, one asked
before, or one that takes too long means that the proposal comes next.

**What leaves the device** is `goalSetupPrompt`
([`goal_setup_input.dart`](../../lib/features/goals/model/goal_setup_input.dart)),
the only builder both calls use: today's date, the questions and answers, the
name and unit of each measurable the user picked under *Show the coach my
measurements*, and the name of each habit whose name stands in what they said
(`GoalHabitProposalService.spokenOf`), with how often it was done lately. No id
and no reading is in it, nothing says that there are other measurables or
habits, and a private habit or a medicine is left out even when it was named.

**The proposal.** `writeGoalSetup`
([`goal_setup_writer.dart`](../../lib/features/goals/service/goal_setup_writer.dart))
sends the same prompt with one forced tool, `propose_goal_setup`, on the profile
`ProfileResolver.resolveDefaultProfile` returns. Without one the session says
that no model is set up and offers the form; it never picks a model itself. The
call asks for minimal thinking and allows `goalSetupMaxTokens`: some models
otherwise spend the whole answer on thinking and return no proposal.
`parseGoalSetupToolCall` refuses a proposal without a title and drops what is
half there: a habit without a name, a promise missing either part.

**What the user said is decided in code**
([ADR 0205](../../docs/adr/0205-setup-keeps-what-the-user-said.md)), because
`parseGoalSetupToolCall` also gets the answers. A `GoalSetupMeasurement`
(blood pressure, weight, steps) keeps its target only when the number stands in
them, read as either language writes it (`10,000`, `10.000`); pounds become
kilograms. A part whose words do not stand in them (`isGroundedIn`, the rule
that also guards remembered facts) goes into `suggested`, and so does a habit
whose count the model cannot quote from them, or whose quote holds another
count. A `not_included` item with a word that does not stand in the answers is
kept in `reworded` and remembered as `agentInferred`. When the model sets
`changes_medicine`, its step, habits, promise and left-out list are thrown away,
and what the user said is listed instead.

**The review** (`GoalSetupProposalView`) shows the goal, each habit, the next
step, what is watched and the promise as rows the user taps to change. Only what
is not the user's is captioned, *My suggestion*. A habit's row says how often,
how many days are already done, and whether it is one the user has. Changing a
part makes it the user's; changing the step drops the day the model gave it. *I
will also remember* lists what no row holds. `goalSetupSpokenLine` is what the
coach says there. Habits are edited, matched and written as
[every proposed habit is](#habits-the-coach-proposes).

**Acceptance converges on one goal.** `GoalSetupService.accept` derives the
goal's agent id and each new habit's id from the session id, and the session
keeps its id across retries. Each part is written only while it is missing: the
habits, the goal agent when no agent has that id, the goal's journal row when the
agent is there without it (`GoalMirrorService.mirrorHead`), the days the habits
were already done, why the goal matters as a charter entry when the goal has
none, the promise when it has none, the next step when no task serves the goal.
The charter entry is only what the user said about why, so the page does not
open with the whole transcript. A next step made by an earlier try whose link
failed is linked, not made again (`GoalNextStepService.add` looks the derived id
up first). Each habit is a `GoalCriterion.habit` over a calendar week, and each
target adds a `GoalCriterion.metric` over a rolling seven days, joined by
`allOf` when there is more than one criterion. Without a habit
`checkInsAreSubstance` is set, and without any criterion three minutes of
check-ins a week are counted. What was left out is written last, as confirmed
knowledge under `said-at-setup-not-counted-<n>`: the left-out items, except
after a change of medicine, and each reading that has no target yet.
`GoalFormMapping` reads both the calendar week of a guided goal and the rolling
week of the form, and writes each back as it was.

A part the write layer refuses without an error of its own (a charter entry
or promise that comes back null, a next step that was not made or whose link
did not land) fails the acceptance with a `StateError`, so the session never
opens a goal whose words or next step are missing. After a failed write the
proposal is fixed: `edit` is refused and the rows no longer open, because
parts of it may already be written and *Try again* finishes them, it does
not rewrite them.

**Seen and heard.** With the companion on, the coach figure stands beside
the question. With *Sound* on she says each new line once
(`goalSetupSpeechSourceId`); the switch is remembered
(`goalSetupSoundSettingsKey`) and shown only where a voice is set up. She waits for
the remembered choice before her first line. The
microphone, sending an answer, skipping, going back and every exit, a system
back included, stop her at once. A take belongs to the question it was
started on: moving to another question cancels it. The first question says
where the answers go (`GoalPrivacyLine`), and the check-in sheet says it above
*Save check-in* for the profile the goal's coach runs on
(`goalAgentProfileProvider`). With a screen reader the app's voice stays silent, since the line
is a live region. Answers are typed or dictated into the shared chat input.
Dictated words land in the field for the user to check, unless *Send when I
finish speaking* under it is on ([auto-send](agents/chat-input-and-reasoning.md#sending-when-the-user-stops-speaking)).

## Goal blocks

What a goal asks for today is also drawn outside the Goals page, at the head
of the day's briefing
([Daily OS UI surfaces](daily_os_next/ui-surfaces.md#the-written-day-briefing)).
Both read the same thing through one catalog (ADR 0196).

- **A block is drawn and heard.** `GoalBlock`
  (`ui/a2ui/goal_block_catalog.dart`) is a component name, the widget for a
  goal id and the sentence for it. `goalBlocks` is the one list; the A2UI
  `goalBlockCatalog` and `goalSurfaceSpokenText` are derived from it. There
  are three blocks. `GoalToday`: `GoalTodayBlock` draws the Goals page's
  own `UnifiedGoalRow` in a card of its own, and `goalTodaySpoken` says it.
  `GoalCallout` and `GoalProgress` belong to the agent's read
  ([the compact read](#the-compact-read)); a callout also carries its line
  and tone.
- **A surface names goals, never their numbers.** A callout adds only its
  own line and tone. `goalTodaySurface`
  (`model/goal_surface.dart`) builds an A2UI v1.0 message with one block
  per goal id under the shared `Reply` root. A component's id is derived
  from the goal id, since A2UI ids must be identifiers and goal ids are
  UUIDs. The id is stable per goal, so a surface that changes keeps the
  rows it still names mounted. `GoalSurfaceView` hosts it on
  `AgentReplySurfaces`.
- **A block reads live.** It takes its goal from `activeGoalAgentsProvider`
  and its place from `goalHomeRowProvider`, as the page's row does. A goal
  that is no longer active draws nothing.
- **The goals for another surface.** `goalHomeEntriesProvider`
  (`state/goal_home_providers.dart`) lists the active goals in the page's
  order with each one's place today, hides those outside a locked category,
  and reports `resolved` once every goal was read: its health, its tasks
  (a due next step is something it asks for) and, with a spec, its
  progress. A failed read counts as read. Watching it also
  re-reads the goals' progress when a habit is recorded anywhere. That
  listener sits in a provider of its own that watches nothing: inside a
  provider that rebuilds, it is closed from the moment the provider is
  marked for its rebuild until the rebuild runs.
- **The day's planner offers a goal that is behind.** It reads the same
  entries; see [planning chat](daily_os_next/planning-chat.md#a-goal-that-is-behind).
- **The last whole reading is kept.** `goalHomeSettledEntriesProvider`
  returns the entries as last read whole. While a goal is read again (a new
  goal arrived, a sync landed) every surface on it keeps its rows and its
  words. The kept reading belongs to the lockdown scope it was made in and
  is dropped when the locked categories change, so a goal lockdown now
  hides is never shown from it.
- **The app builds the message.** The day briefing's surface is arranged by
  the app. The agent's read names its blocks in a tool argument and the app
  builds the message from them, so a model never writes A2UI itself.

## Go through goals

A short session in which the coach asks about each goal that still needs
the user today, one at a time
([`goal_today_session_page.dart`](../../lib/features/goals/ui/pages/goal_today_session_page.dart)).
It has two doors: the coach's card on the Goals page and, on the Agenda, the
place under the day's goals. Both draw the same `GoalTodaySessionButton`.

![Go through goals](diagrams/goals-22.svg)

<details>
<summary>Mermaid source</summary>

```mermaid
stateDiagram-v2
  [*] --> asking: Go through goals
  asking --> asking: answered or skipped, another goal waits
  asking --> finished: answered or skipped, it was the last
  asking --> [*]: closed
  finished --> [*]: Back to your goals or Back to your day
```

</details>

- **Who is asked.** `goalTodayAsks`
  ([`goal_today_session.dart`](../../lib/features/goals/logic/goal_today_session.dart))
  keeps the entries whose row `needsYou`: a habit open today that cannot
  wait, or a next step that is due. The list is fixed when the session
  opens, so an answer does not reshuffle the questions.
- **The question.** Her line is the goal's spoken form (`goalTodaySpoken`,
  the block's own sentence) and one question. Under it stands the goal as
  it is now, read through `goalHomeRowProvider`: its count, a due next step
  with its *Mark done* (`GoalStepDue`) and the habit's `GoalTodayAction`.
- **The answers.** *Mark done* is the row's own write. *Later today*
  writes nothing. *Skip today* is offered for a goal with one open habit
  and records a `skip` outcome (`skipGoalHabitToday`): the day is settled
  and the count is untouched. A due next step has no skip. *Skip this
  question* moves on and saves nothing. A write that fails stays on the
  question.
- **One answer at a time.** The row's buttons, and the *Log today* sheet
  of a goal with several open habits, run their write through the page
  (`GoalRowWrite`, the `onWrite` of `GoalTodayAction`, `GoalStepDue` and
  `GoalLogTodaySheet`). While a write is under way, and after one that
  went through until the row shows something else, every other answer is
  disabled. So a skip cannot land on a completion that is still being
  written, and nobody moves on past a write that then succeeds. The row is
  compared by what the write changes, because a write first makes the row
  read again from the progress it had: a habit write waits for the habits
  to change, a write to the step for the step, so an edit to the task does
  not answer a habit write. The answer buttons also check the hold and
  their own question when they are pressed: a second tap in the frame of
  the first still reaches the button as it was drawn, and must not answer
  the next goal unseen.
- **Only an open day is skipped.** `GoalHabitCompletionService.skipIfOpen`
  checks the day inside the insert transaction, as `markDoneIfOpen` does. A
  day that already has an outcome keeps it; the session then saves nothing
  and waits for the row.
- **"Done" needs a write made here.** When the row stops needing the user
  the session moves on. It saves "Done" only if a *Mark done* in this
  session answered `saved`. One that found the day or the task already
  settled (`alreadyRecorded`) wrote nothing and saves nothing. A goal that
  stops asking for another reason (its step moved to another day or lost
  its link, a skip synced from another device) is passed over with nothing
  saved, and so is a goal that settled before its turn came. A completion
  written here is kept when the rest of the goal is passed on with *Skip
  this question*; *Later today* stays the answer the user gave. An Undo
  takes back a habit marked done here, never a step that was marked done.
- **The day it opened on.** The questions are about the day the session
  opened on. Past midnight any answer closes the session instead of
  writing on the new day; the day is not marked as gone through. The row's
  own buttons leave their day check to the page when it runs their writes,
  so the tap reaches the session.
- **The end.** The last screen lists what was saved per goal. From the day
  door her last line also counts the tasks due that day and not done, planned
  or not, but for the ones that are a goal's step
  (`dayOpenDueCountProvider`, read when that screen is shown, so a task
  done during the session is not counted), and the button is named for its
  door. The count is null while the due tasks are being read, and she
  waits with that line until the first one is known: a step just marked
  done leaves its goal's row before the list of due tasks is read again.
  A count the line has shown stays while a later change is read.
- **Offered once a day on the Agenda, and as long as a goal needs the user on
  Goals.** `goalTodaySessionOffered` asks for a goal that needs the user, and
  on the day page that the stored day is not today. On Goals it can be opened
  again for what was left for later.
  `goalTodaySessionDayProvider`
  ([`goal_today_session_providers.dart`](../../lib/features/goals/state/goal_today_session_providers.dart))
  keeps that day in the settings database under `goal_today_session_day`
  and sets it when the last screen is reached, from either door. Closing early
  leaves it offered.
  The day is stored per device and is not synced. Until it has been read
  the button is not drawn.
- **Her voice.** `CoachSessionVoice`
  ([`coach_session_voice.dart`](../../lib/features/goals/ui/coach_session_voice.dart))
  is shared with the guided setup: each new line is said once while Sound
  is on, an answer or leaving ends it, and one Sound choice
  (`goal_setup_sound`) holds for both sessions. The choice is
  `coachSoundProvider` in the speech feature, so the speech settings offer
  the same switch (see [read-aloud](tts.md)). A session left open follows
  a switch made there; switched on from there, she starts with the next
  line. A line is new by its words
  and by the question it belongs to, so two goals with the same words are
  each asked aloud. A new line takes the voice from whatever is playing,
  such as a page that was reading aloud when the session opened; an answer
  and leaving only end her own line. A Sound choice that cannot be saved
  still holds for the session. With a screen reader she stays silent and
  the line is a live region.

### A due next step is one item

A task that is a goal's next step and due is shown as that goal's row and
marked done there. `GoalStepDue` (`ui/unified/goal_today_block.dart`) is
the step's line with *Mark done*, which sets the task to done through
`markGoalNextStepDone`; a task that was done or rejected before the write
reached it is left as it is and answers `alreadyRecorded`. The button waits from the tap until the row shows
another step. If the same task comes back changed (reopened elsewhere
before the row was read again), it can be marked again: at once when the
write had gone through, else as soon as the write ends. In `UnifiedGoalRow` it stands outside the row's one semantic
label, so the button can be reached with a screen reader; a step that is
not due stays a line inside the label.

On the Agenda such a task is under Plan or Due like any other; the goal's row
there only says how far the goal is. `dayGoalStepIdsProvider`
(`daily_os_next/state/day_goal_steps_provider.dart`) names these tasks, so
that the due tasks *Go through goals* ends on do not count a step again that
it already offered with its goal. The goals are those under Today that are
still active; each one's step is read from `goalHomeRowProvider`, the row as
it stands now.

## Gotchas

- `agent_wiring.dart` silently routes unregistered kinds to the
  task-agent workflow; the bootstrap merges the Daily OS and Goals runner
  maps, and `test/app_bootstrap_test.dart` pins both registrations — do
  not turn that merge back into a replacement.
- Subscriptions are in-memory: `GoalRuntimeMaintenance.restoreSubscriptions`
  rebuilds them at startup, and `onIdentityReceived` (the
  `AgentRuntimeMaintenance` hook the sync processor and the shared agent
  controls offer every contributor) mirrors a goal agent synced in or
  resumed mid-session.
- Imported workout rules currently produce metric leaves whose dataTypes
  only match `QuantitativeEntry` rows; workout-entry signals are a
  documented follow-up.
- The goal's journal entity and its agent identity are two rows in two
  databases. Creation is agent-first and mirrors afterwards, so a failed
  mirror leaves a working goal that the next launch's backfill repairs —
  never an orphaned agent. Do not make the mirror throw at its caller.
- Goal *lifecycle* (active/paused/retired) still lives only agent-side. The
  definition was moved to the journal; the lifecycle was not, so losing the
  agent database still loses which goals were retired.
- The OS alert is armed per *transition day*, so two devices that first see
  the same slip on different days write two rows; the later arm retracts the
  earlier open one through the producer's own supersession, which is the
  intended convergence rather than a duplicate alert.

## Related

- [Success semantics](../architecture/success-semantics.md) — the evaluator and
  policy as definitions, with the theorems they satisfy.
- [Agents](agents/) — the shared runtime this plugs into.
- [Daily OS](daily_os_next/) — the reference plug-in implementation.
- ADRs 0053–0058 in `docs/adr/` — the decision record for this feature.
- [Entry links](../domain/entry-links.md) — the `goal` variant and why it
  does not propagate a task's edits.
- [Habits](habits.md) — what a promise is stored as, and why no Habits
  surface lists it.
