# Goals

The deterministic core of **goal-driven agents**: the vocabulary a long-term
personal goal is written in, and the pure-Dart evaluation that decides — at
zero inference cost — whether the user is on track.

This feature is landing in phases (see the ADR cluster below). What exists
today:

- The **vocabulary lives in `lib/classes/`** (`goal_criterion.dart`,
  `goal_window.dart`, `goal_enums.dart`, `goal_progress_models.dart`) — the
  shared-vocabulary rule that lets the agent entity union embed these types
  without `features/agents` depending on a feature (the `day_plan.dart`
  precedent). The banner-nudge vocabulary moved out of this feature
  entirely in ADR 0059 and is now the kind-agnostic `nudge_models.dart`.
- `evaluation/` — `GoalSignalReader`, which loads leaf series through the
  shared `lib/logic/signals/` helpers, `GoalProgressEvaluator`, a pure fold over a
  `GoalSignalWindow` of daily aggregates, and `GoalTrackPolicy`, which turns
  attainment, pace, grace, and data coverage into a `GoalTrackStatus`.
  Quantitative and user-defined measurable leaves share the existing journal
  ingestion paths; category-time leaves reuse Insights attribution, support
  minimum/maximum hours and optional local time bands, and give Phase B the
  bounded raw session evidence needed to discuss timing patterns. Label-time
  leaves select tracked entries by stable label id across categories by
  default (with an optional category scope), aggregate their interval-unioned
  hours per local day, and expose bounded entry markdown to Phase B so it can
  reason about what the time contained rather than only its duration. Tracked-time
  mutations mark the standing report out of date without waking the agent for
  every timer edit; the daily cadence consumes accumulated evidence into the
  deterministic progress register, while only a report-producing transition
  or Update now can clear the stale report. Update now first refreshes the
  deterministic register from the same evidence snapshot used for prose, and a
  report rendered while a watched timer is still running remains stale until a
  settled wake. Habit and measured-data observations remain immediate.
  Supported weight and blood-pressure levels also get a bounded 28-day trend
  projection:
  a favorable trajectory can be on-track while remaining explicitly unmet.
- `GoalSpecValidator` (in `lib/classes/goal_spec_validator.dart`, beside
  the vocabulary it validates) — the decode-boundary gate, invoked from
  `AgentDomainEntity.fromJson` so every path (Matrix sync, storage reads)
  passes it: raw-JSON checks (fractional counts a decode would silently
  truncate) plus structural checks (empty composites, unsatisfiable
  quotas, blank identifiers, duplicate criterion ids).

The deterministic runtime RUNS (Phase A of ADR 0054): `runtime/` holds the
per-tick executor (`GoalAgentPhaseA`) and startup maintenance, `sync/` the
synced-signal dispatcher, `service/` transactional goal creation, and
`state/` the providers that plug the `goal_agent` kind into the shared
agent runtime (merged in `app_bootstrap.dart`). Persistence entities live
on `AgentDomainEntity` (`goalSpecVersion`/`goalSpecHead`/`goalProgress`/
`goalNudge`) with `GoalSpecValidator` gating every decode path.
The status is about what the user does. Weight and blood pressure have a verdict
of their own beside it, and a habit marked as a medicine is taken or skipped,
without streaks
([ADR 0208](../../../docs/adr/0208-measurements-apart-from-actions.md)).
Each goal-progress period retains one `GoalCriterionProgress` result per stable
criterion id, so multi-dimensional goals remain accountable beneath the
composite health result. Subjective daily ratings are deliberately not written
into those recomputed rows: Met/Improving/Mixed/Missed assessments are
append-only agent-log actions bound to the active spec version, with optional
notes and per-dimension ratings. Every day in the seven-day strip opens its own
reflection, past days included, and a recorded verdict decides that day's
colour in place of the measured state. The sheet arrives on a verdict derived
from the day's evidence, which the user can override.

A goal can follow another goal: the day the followed goal's part is done wakes
the follower's agent, which acts only while its own day is still open. The
follow is a synced link, and what the follower does is registered by the
feature that wants it — today the evening plan, which offers "Plan tomorrow"
once the journal goal is done. The mechanism is in the
[concept](../../../knowledge/features/goals.md#goals-that-follow-goals).

The LLM tier (Phase B) runs too: `workflow/` holds the lease-elected
escalation workflow, its code-owned contract, the tool dispatcher, and the
revision flow that turns an approved `propose_goal_revision_v2` change set
into a new spec version only while its originating immutable version is still
current. The versioned tool name is a mixed-client capability fence: older
clients cannot execute the newer base-version contract, while newer clients
retire legacy v1 proposals instead of applying them. User-authored chat turns
take the same fact-grounded
workflow through a throttle-bypassing manual wake: `GoalChatService` persists
the source turn only after rechecking that the goal identity is active, then
enqueues it; it reconciles a committed message when a later
sync-outbox flush reports failure, and the workflow persists a sanitized answer as a
payload-bearing `reply_to_user` action that the shared bounded chat projection
can display without exposing thoughts or tool bookkeeping. Each wake also
receives a token-bounded tail of the recent user/assistant exchange, and reply
rows link back to their durable source message. Startup maintenance, pre-wake
scans, and the goal wake router recover the oldest source message that still
has no reply across the complete durable conversation. A queued explicit chat
wake rechecks that its source remains unanswered before inference, so an
earlier cadence wake cannot make it process the same turn twice. Reply rows use
stable per-wake ids, so a transaction that commits before its deferred outbox
flush fails is recognized as complete instead of rerunning inference. A mixed
interactive tool batch is all-or-nothing: if any call is rejected, a later
accepted call to that same tool cannot hide it, and its optimistic reply and
sibling mutations are not published. The visible layer is on by default
(`enable_unified_goals`, ADR 0197): procedural text banners (ADR 0058) on the day
and habits pages — rendered through the kind-agnostic banner substrate in
`lib/features/nudges/` since ADR 0059, with `ui/goal_banner_card.dart` as
the goal-owned surface — and the unified Goals tab (`ui/pages/`,
route root `/goals`)
with per-goal health at a glance, deterministic rolling-window progress,
proposal approval, goal creation/deletion, and durable conversation as a
pushed phone page or the shared desktop side sheet over the page (the §4b detail
dashboard: full-width hero stack of This-week + timestamped Agent's read —
the read carrying its automation controls; the agent's cost sits in Agent
internals — Habits and
Signals sections, and a completion-rate chart for a goal that is one habit). Agent replies retain their Markdown
structure, while long replies start compact and can be expanded in place.
The detail grid follows each habit's authored day, rolling, week, or month
window and can record success, skip, miss, or clear on any day inside the
habit's active lifetime through the normal habit-completion path while the goal
remains active. Clear appends a latest completion with an empty outcome, so the
older same-day completion stack remains intact. Current and past edits wake the
  deterministic evaluator, mark the standing
  report out of date, and start a visible two-minute refresh countdown. Further
  edits join that countdown without postponing it. The shared agent controls let
  the user update immediately, skip the pending run once, or turn automatic
  report updates off, while future calendar cells remain read-only. The detail
  page leads with the standing report and this goal's active
banners directly under the goal definition, with the habit cards and charts
below. A habit card states one thing per row — identity and reading, then the
cadence against how far off the habit is, then the span, the days, and the
six-week reliability tail that closes it. Day tracks narrow their columns to
FIT the card (weekday captions shortening to one letter when squeezed) and
only pan when even the narrowest column overflows, so a fortnight no longer
opens with its first days cut off the left edge. A leading gutter is reserved
only where a value axis is actually drawn.
A completed day whose window target was not yet met renders as a lighter
wash of the kept fill; nothing is drawn inside a square. Each tappable square
carries its weekday initial above it and its concrete date in tooltip and
outcome-menu header, and a blank habit day with a name-matching data
observation recorded today offers a one-tap check-off.
On the detail page the banner CTA opens a one-tap logging sheet
(`GoalLogTodaySheet`) instead of navigating to the page it is on.
On phones a goal's own pages — detail, chat, check-in history, and the create
and edit wizards — take the whole screen: the bottom navigation bar slides away, so the day
sheet's record button and the wizards' Continue band dock at the bottom edge
instead of sitting under it.
A goal that is about checking in, such as "Audio journal every day", has its
whole daily check-in in one card at the top of its page: the last seven days to
pick from, yesterday included, and under them the one thing the chosen day asks
for. The user records there with the day and the running take in view, reviews
the recording after Stop, and confirms it. Only then does the day count, its
habit is marked, and the coach reads it. The card then shows a summary of at
most one paragraph, or how the user's own words begin, and opens the full
recording. A recording can be moved to another day, taken back or discarded; one
left unconfirmed is kept, and the Goals page names the day it waits for
([ADR 0251](../../../docs/adr/0251-a-daily-check-in-counts-once-it-is-confirmed.md)).
Such a goal has no Today or week card, no reflect row and no mic in the bar.
An active goal's page docks the capture bar a task's, an event's and a
project's page have: the round mic records a check-in right in the bar — the
mic becomes the Stop of a recording row with the level, the running time and
pause — a pencil writes one, and *+* logs a day, reflects on it, or adds
photos, a next step, a promise or words about the goal. Photos, chosen or
pasted, stand on the timeline as evidence for the user; the agent never sees
them and they count as no check-in. The
agent's open question floats over the bar in its violet-edged card until the user
answers it, by checking in or in the chat. The check-in history carries the
same bar. A recording is never deleted because its transcription failed or it
could not be attached to the goal: it is saved to the journal, and the
message says so. Should the journal itself refuse a dictated take, its audio
file is left on the device rather than deleted, and the message then says
only that transcribing failed. The check-ins sit
on the page as a section under the read, one card per day.
A recording is shown under the day it is about. Each recording's row has a
day control for the day it was made and the three days before it. The agent
files a recording itself only when its words name exactly one of those
earlier days and nobody chose a day before. A goal that counts a habit also
gets an offer from the agent to mark the habit done for a day the user
named. The offer waits as a row in the agent's card on the goal page, with
the same confirm and dismiss controls as a task agent's proposals, and is
recorded only when the user accepts it. *Earlier day* on the card at the top of the page
marks one of the last three days done by hand through the same write.
The agent's read may open with up to two blocks, a one-line callout and the
week's progress, drawn from an A2UI v1.0 surface the app builds. The card
then shows the summary and the first action, with the rest behind *more*
([ADR 0201](../../../docs/adr/0201-a-check-in-is-about-a-day-and-the-agent-offers-to-mark-it.md)).
Asking the agent in chat to change its report — shorter, sectioned, less
repetitive — rewrites the standing report itself rather than only answering in
chat, and an explicit refusal to change it is respected.
The report answers what the user said: a "From your check-ins" reflection
sits behind the card's *more*, names the days of the check-ins it answers, and a
wake that has check-ins the report never answered must answer at least one
of them by name; the rest stay waiting for the next report (ADR 0152). For
a goal whose check-ins are the point — a journal, whether measured by
check-in time or ticked off as a habit — they are compacted for what they
say rather than that they happened, and a transcript landing after its
recording refreshes the report minutes later (ADR 0143).
A spoken check-in — from the check-in sheet or a reflection's voice note — is
filed in the goal's category and transcribes through the goal agent's
profile, else that category's profile, else the system default profile,
whichever first can transcribe — the same rule a person's check-ins follow,
and the one dictating into the goal's chat or its charter uses.
The goal form's "I'll answer what you tell me" switch says which goals those
are; left alone, it follows whether the goal measures check-in time
(ADR 0151).
When a check-in leaves something open, the agent may ask one question in the
goal chat, at most once a day and never while its last one is unanswered,
optionally with a banner that only says a question is waiting and opens the
chat. It keeps observations it marks critical in view however old they are,
and long chat turns are compacted into the goal's history like check-ins
(ADR 0146).
A goal holding a criterion kind this version of the app cannot read is shown
but not evaluated, reported on or edited here, with a note to update the app
(ADR 0145). Time leaves show their unit: minutes for check-in time, hours for
category and label time.
Signal charts carry one legend entry per mark drawn, each with its threshold
as a quiet annotation, and tooltips name the day once above their values.
A dimension with no readings shows no plot rather than an empty frame, and the
hand-painted tracked-time bars have a value axis, a date row, a key, and a
tap-to-read value. Opening the Goals list or a goal page re-imports the health
signals that goal watches, so the cards are never a day behind the phone's
health store (see the health-freshness section of the concept; automatic
health-linked habit check-off is a separate, deliberate follow-up).
Blood-pressure and weight headers quote the latest reading while their
verdicts stay on the rolling-average target. When today's latest sample meets
its target, the card celebrates that today's logging is on target even if the
rolling average is above it; otherwise the card shows the average's own verdict.
Agent FACTS carry the newest 100
exact samples per supported health criterion plus total and omitted counts,
anchored to the same evaluation instant as the rolling aggregate. The latest
sample also carries today's completion state and its direction since the
previous sample, while a daily-action index keeps completed health logging
separate from rolling habits that remain behind. Delayed prior-day wakes name
their evaluated date instead of presenting it as today's state. Standing
reports use separate evaluated-period, rolling, change, coverage, and action
slots that the app assembles into the visible summary. A structured current
action is shown only when its criterion id appears in deterministic
health-logging-needed guidance; a lagging rolling habit alone cannot create a
"do this today" action item.
Banner
freshness hashes only those model-facing window samples, so older backfills do
not invalidate copy that could not cite them. Goal Agents
list rows share one silhouette — reserved week-strip footprint, shared trend
chip, right-aligned data block on wide rows inside a centered reading-measure
column.

The **unified Goals page** is on by default (`enable_unified_goals`; Phase 1 of
the Habits + Goal Agents merge; `ui/pages/unified_goals_page.dart`, `/goals`
route in the Habits nav slot): the title and the Due/Later/Done/All filter
tabs stay put above the list, and under them one centered column carries the
coach's card (her one line about today, and *Play aloud*), the goals grouped
under *Today*, *Any day this week* and *Not today*
(`ui/unified/unified_goal_row.dart` — the title, one slot per time the goal
asks for with the count in words, what today asks for beside *Mark done* or
*Undo*, and the next step with its day, ticked on the row once it is due;
placement in `logic/goal_home.dart`;
the same row heads the day's briefing on the Agenda as a goal block,
`ui/a2ui/goal_block_catalog.dart`),
the reused Done-today card, a "not in a goal"
group for unclaimed habits with their one-tap quick-complete, and the
aggregate consistency heatmap and completion-rate chart (whose dashed line is
now labeled *Target*, never "Goal", to avoid colliding with this entity). The
four-status vocabulary and the criterion→habit-id join live in
`ui/unified/unified_goal_status.dart`. A goal's own page opens with the same
count and *Mark done* (`ui/unified/goal_today_block.dart`). Under its next
step the page shows the goal's **promise** (`ui/goal_promise_card.dart`): a
situation and what the user does then, stored as a habit with a `cue`
(`logic/goal_promise.dart`, `service/goal_promise_service.dart`), kept at most
once a day and listed on no Habits surface. A new goal is made in the
**guided setup** at `/goals/new` (`ui/pages/goal_setup_page.dart`): up to
four questions that follow from the answers
(`service/goal_setup_questions.dart`), one proposal
(`service/goal_setup_writer.dart`), and one acceptance that writes the goal,
its habits with the days already done, targets, promise and next step
(`service/goal_setup_service.dart`). A target counts only if the user said the
number, what is a suggestion says so, what fits nowhere is listed, and a
change of medicine the model reports is kept out of the plan (ADR 0205). The
model sees only the measurables the user picks. **Habits** are proposed the same
way in the setup, a wake, a check-in and the chat
(`model/goal_habit_proposal.dart`, `workflow/goal_habit_tool.dart`,
`ui/goal_habit_sheet.dart`), matched with the user's own on the device and
written by `service/goal_habit_proposal_service.dart` once accepted (ADR 0215). The form stays at `/goals/create`. While a goal still needs the user today, the
coach's card and the Agenda, under its goals, offer **Go through goals**
(`ui/pages/goal_today_session_page.dart`): she asks about each such goal in
turn, and the answers are *Mark done*, *Later today* and *Skip today*, one
at a time. "Done" is saved only for something marked done in the session.
On the Agenda it is offered once a day (`state/goal_today_session_providers.dart`); on Goals it opens again. A goal page that
cannot show its goal
says why — loading, a failed read with Try again, or a goal that is gone —
and the check-in rail never calls a history empty before it has read it.
Habit completions count only real successes for goals (goal criteria ignore
skips), and the page reads the category-unfiltered habit buckets so it never
inherits the Habits tab's hidden category filter. `GoalsLocation` is the
sole host of the detail, chat and wizard pages under `/goals/...`, built by
the plain path helpers in `lib/utils/goal_routes.dart`. A check-in tapped on
the goal page or in its history opens its entry there too, over that page,
so back returns to the goal rather than to the Logbook. (The never-released Goal
Agents tab that hosted the same pages under `/agents/...` behind
`enable_agents_page` was removed after the unified surface landed.)
Typed dimension cards preserve the evaluator's configured aggregation
rather than treating every daily contribution as a standalone target;
composite details retain every metric and measurable leaf that contributes to
health, show the authored composite rule, and keep per-dimension evidence
visible when one source needs attention. Their compact cells combine
accomplishment and rolling success: a day
is green when the rolling criterion was satisfied then, or when the authored
routine was fully completed on that day. Goal creation now follows the designed
intention → observable mapping → confirmation flow. Each watched habit has its
own rolling-seven-day cadence, unobservable intentions receive an honest
refusal instead of a fictional measurement, and the user names both the goal
and its conversational persona. The goal name is an explicit labelled field on
the mapping step — derived from the selected habits' names (emoji-free),
falling back to the steps label or the intention text when no habit is
selected, until the user types their own — and reappears on the
confirmation step as the same field rendered read-only behind a pencil
affordance. Editing is one page: *Your goal* — the statement in your words, the goal's
name and its category, under a line naming the version the save starts —
then the signals, then *Your agent* — whether it answers what you tell it,
its name, and the language it writes its briefings in (*Automatic* follows the
goal's category language; a language picked by hand stands, and the page
suggests the journal's when they drift apart) — above *Cancel* and one *Save
new version* on the app's sticky action bar; leaving with unsaved changes asks first, as the person editor
does. The goal page names the goal's category above its title with the person
page's selector, so a goal moves to another category in two taps. The automatic step count
is an always-visible signal row rather than an intention-gated one, and an
intention that names a health capability (blood pressure, weight) arrives
with that signal pre-selected and seeded (130/80 mmHg, at-most), while a
habit that is nothing but a record of that reading — its whole name is the
reading's own words plus a measurement verb in the app's language, as in
"Measure blood pressure" — is demoted to an unchecked suggestion. A signal
the user deselects stays deselected across intention back-edits. Every signal is one kind of row in one signals card — provenance
icon, plain-language subtitle, targets on the row's secondary line (blood
pressure is a single row with paired systolic/diastolic inputs sharing one
direction) — grouped as the user's signals above a Suggested caption, with
the row order frozen per step entry so toggling never reorders under the
finger. Picked health and tracked-time signals seed sensible default
targets, a missing target errors inline on its own input and scrolls into
view, back-edits of the intention only add matched signals (never clearing
shaped targets, and a re-checked habit restores its remembered cadence), and
every signal is added through one multi-select picker (steps included). The
confirmation step leads with the agent's name and restates the goal as prose
in which only the signals carry emphasis. The same flow edits an active goal from its
detail menu. Owner edits preserve criterion identities where possible, retain
unsupported or out-of-range criterion trees read-only, keep already-authored
habit criteria when privacy hides them from the picker, and mint a new
immutable spec version before re-registering signals and waking the agent. A
stale editor returns to the refreshed goal instead of offering a retry that
cannot succeed. The mapping stage can add linked measurables with their own
rolling-week target, or add Weight and Blood pressure from the existing health
catalog. Blood pressure expands to separate systolic and diastolic targets;
each health leaf supports `at least` or `no more than`. Creation and owner
editing share these controls and can author `all`, `any`, or `at least N`
composites without flattening stable criterion ids. Goal chat stays
purpose-bound: unrelated general-assistant requests are redirected to the goal
rather than answered.
When a user message explicitly names a positive quantity and unit belonging to
a measurable linked to that goal, chat offers a review card rather than writing
silently. The user can edit estimated per-day splits, reject individual rows,
record the accepted rows through the normal measurement path, or dismiss the
offer durably. Recorded entries retain their source-message decision and agent
provenance, and the progress card marks them with a quill.
Weekly reliability is shown only for authored rolling-seven-day habits rather
than reinterpreting day, rolling-N, or calendar periods. Health and direction are separate signals, the standing report stays visible
beside active banners, and lifetime AI consumption uses the same governance
pill as Task Details. Invocation duration remains in attribution detail rather
than competing with goal status in the card footer. A banner needs no gesture
once today's part of its goal is done — today's check-ins recorded, today's
steps logged, today's habit ticked: it retires on its own, on every device, and
no new one is raised until the next day, even while the week is still behind.
Otherwise banner visibility is snooze-first: the
prominent action offers 1, 3, 6, or 8 hours in context, while Dismiss for today
is the tertiary final choice and there is no direct X or swipe dismissal. Both
choices persist on the nudge, and provider deadlines plus app-resume checks
restore the exact banner after snooze expiry or the next local day even across
restarts. Every snooze and day dismissal appends its activation, local offset,
start, and requested return boundary; snoozes also preserve the selected or
exact duration. The FACTS renderer gives the agent bounded timing summaries so
repeated snooze-return and dismissal hours can inform future initial display
times without shifting a requested return across timezone or daylight-saving
boundaries. Chat can also snooze the current banner until any requested future time;
the just-committed snooze is suppressed locally while its durable projection
reloads. Dismissal cooldown applies to automatic banners only: a direct request
for a banner, a missing-banner report, or a short affirmative reply to the
agent's banner offer can create or re-run a banner immediately without the
follow-up wake retiring it, including positive or recovery copy when the goal
is not behind. Localized requests use the model's typed banner action as the
language-independent authorization at persistence. A new at-risk goal receives
its first banner without waiting for a multi-day decline. When an active banner
ages out — or its stamped evidence fingerprint no longer matches the current
derivation because new data arrived — while the goal still qualifies for
automatic copy, the next deterministic tick expires it and re-arms Phase B
for a replacement; healthy expiry remains model-free, and new evidence after
today's earlier tick also marks the standing report out of date. The desktop banner tenant fills the dock's available
width.
Voice input in the goal chat composer lets the user record, transcribe,
and fill the text field from speech. Paging beyond the newest fifty visible
turns, search, and inline nudge cards remain later conversation increments;
the plan of record is
`docs/implementation_plans/2026-08-08_goal_agents_design.md`.

**Check-ins** are the free-form counterpart to the daily reflection: the user
telling the goal what is actually going on, in their own words, whenever it is
worth saying. Audio first — one tap on the goal bar's mic records in place,
in the bar's own recording row, or for a named day in the check-in card — with
the bar's pencil, or a banner whose CTA asks for a check-in, opening the written
one. A check-in is an ordinary journal entry
linked to the goal, so it inherits sync, privacy, categories, export and
transcription rather than owning any of them, and the recording is saved
before it is transcribed so nothing is lost waiting for words. The transcript
is asked for by the recorder's own stop path, not by this feature: the
app-wide post-recording automation gates on the linked subject's category,
and a goal has none, so for a goal-linked recording it falls back to the goal
agent's automatic-updates switch as the consent signal. That happens wherever
the recording ends — the bar's Stop, the sidebar's, or the floating
indicator's — which is why it cannot live in the bar that started the
recorder. When the switch is off the decline is recorded rather than skipped,
so the beat offers Retry instead of looking like it is still being
transcribed. Tapping a beat opens the journal entry behind it.

They appear as dated rows on the goal's timeline, one card per day — the
design system's `DesignSystemTimelineRow`, the same row People and Events use —
merged with the standing daily
reflections so both halves of "what I've said about this goal" read as one
story. The rail is the reflections' only surface — the dashboard renders no
separate history card — and each reflection is one tight row: the verdict
pill rides the beat header's trailing slot, the row itself reopens the day's
reflection sheet, and no provenance text is shown. A wide window renders the rail as a second column beside the dashboard
(the conversation drawer keeps overlaying both); a phone previews three beats
in a card after This week, with the full history at
`/goals/details/<id>/timeline`. The reflection sheet's note gained a voice row,
whose transcript is deliberately never merged into the typed note.

The agent reads a **compacted** form: on automatic report
wakes, each check-in is distilled into what happened, what the user committed
to, blockers, mood and asks. A chat turn compacts nothing, so a compaction
cannot delay a reply. Failed compactions write
a durable retry marker with bounded backoff and stop after three failed
attempts for the same source digest until the transcript changes. A check-in
that has words and no summary — a failed compaction, or a chat turn — is
read as the user said it, cut to a budget, and a recording with no transcript
yet is named as one the agent cannot read, never as an empty check-in. The
recent check-ins ride into the wake through the
`userVoice` FACTS section under a token budget. Those words inform coaching and record
commitments; they never override deterministic criterion results. Checking in
marks the standing report stale rather than waking the agent per recording.

A check-in is also **time spent**. A recording counts its length; a written
check-in counts its writing session, which the user can pause or set by hand;
and every beat on the timeline shows its minutes and can be corrected there.
A goal can make that time a target of its own — *check-in time*, at least N
minutes a day — added from the editor's signal picker and evaluated like any
other criterion, so "three minutes of reflection a day" sits beside the walks
and the blood pressure it is about. For such a goal a check-in moves the card
at once instead of waiting for the day's tick.

Each goal's agent writes a **daily briefing**: the day's first standing report,
written on the morning tick whether or not anything changed (one inference a
day at most, and only with automatic updates on). It keeps where things stand
to a sentence or two and leads with what comes next — concrete steps grounded
in the goal's evidence and the user's check-ins — following up on the steps
it recommended the day before. The goal page shows those steps under *What's
next*. The Goals page opens with **Today**, showing goals that are behind
first. People can log an unfinished habit or answer an open question by
voice or in writing. After logging, Today acknowledges the outcome and
holds back older advice.

**About this goal** is the goal's **charter**: what the user writes the goal
is *for* and how its agent should coach — "this is my journal for the season",
"ask me one guided question each morning". It sits on the goal page under the
agent's read, written and edited in a sheet that takes typing or dictation —
or recorded, kept as a playable recording whose transcript the agent reads —
never in the chat. The agent reads it word for word on every wake, the daily
briefing included, so a goal with soft criteria still has somewhere to say
what it is about. A charter shapes focus, questions and tone; it never changes
the measured status. Charter entries are ordinary journal notes, never
check-ins: they do not count toward check-in time and are not summarized away,
and the page says when a charter has grown longer than the agent can read in
one go.

**Tasks serve goals.** A task's details name the goals it is for, and any
task can be tied to one or more goals there. The goal page shows the **next
step**: the open task due soonest, with how many more are open and done, and
a button to add one. The agent sees those tasks, judges effort from them, and
when a goal has no open step it may propose one small task; nothing is
created until the user accepts it. Editing a linked task marks the agent's
read out of date but never wakes it.

The agent can also **recall**: asked about something said months ago, or
writing a briefing that needs it, it searches every check-in in the user's
own words, the whole chat and its own notes — not only the recent slice each
wake carries — and reads the matches before it answers.

And it **remembers**: tell it in the chat "I only walk after dinner" and it
keeps that as a fact read on every wake from then on. Something it only
inferred — or picked up from a check-in — waits under *What I've learned* on
the goal page for the user to confirm, and every fact there can be edited or
forgotten.

Runtime map: [knowledge/features/goals.md](../../../knowledge/features/goals.md).

Decisions: ADRs
[0053](../../../docs/adr/0053-goal-driven-agents-per-goal-producers.md),
[0054](../../../docs/adr/0054-deterministic-first-two-tier-wakes.md),
[0055](../../../docs/adr/0055-banner-nudge-attention-channel.md),
[0056](../../../docs/adr/0056-need-to-know-visual-brief-boundary.md),
[0057](../../../docs/adr/0057-decade-scale-agent-memory.md),
[0058](../../../docs/adr/0058-procedural-text-banners-no-generative-imagery.md),
[0140](../../../docs/adr/0140-a-goal-is-constituted-by-its-charter-entries.md),
[0141](../../../docs/adr/0141-a-goal-agent-keeps-a-fact-only-from-the-users-own-turn.md),
[0194](../../../docs/adr/0194-a-goal-link-ties-a-task-to-the-goal-it-serves.md),
[0195](../../../docs/adr/0195-a-promise-is-a-habit-with-a-cue.md),
[0201](../../../docs/adr/0201-a-check-in-is-about-a-day-and-the-agent-offers-to-mark-it.md),
[0251](../../../docs/adr/0251-a-daily-check-in-counts-once-it-is-confirmed.md).
The runtime's knowledge concept is
[knowledge/features/goals.md](../../../knowledge/features/goals.md).
