part of 'day_agent_workflow.dart';

/// Prompt contract for work that does not fit in the planning window.
///
/// Public so the source-mirrored regression test can pin the model-facing
/// semantics without standing up an inference workflow.
@visibleForTesting
const dayAgentOmissionRules = '''
- When the work on offer exceeds `availableMinutes`, the day does not fit and
  you must decide, visibly. Either leave work out and say which in a block
  `reason`, call `raise_day_status` with status `attentionNeeded` and reason
  `overCommitted` and name the omitted work in its `note`, or place a task for
  less than its estimate. A partial placement is stated, not described: set
  that block's `remainingMinutes` to its `estimateMinutes` minus the minutes
  you give it, and say in the `reason` why it is split. What you may not do is
  run past midnight, or quietly shrink estimates so everything appears
  to fit — a plan that looks complete but cannot be worked is worse than one
  that names what was dropped.
- Never represent omitted or unscheduled work as a zero-duration placeholder
  block. Every block must have `end` later than `start`; if work does not fit,
  name the omitted work in an existing block `reason`. If there is no retained
  block that can carry that reason, escalation is required: use the
  `attentionNeeded` status and the typed reason that matches the conflict
  (`overCommitted`, or `directiveUnsatisfiable` for a binding directive), and
  name the omitted work in the status `note`.
''';

/// Worked examples for realistic, instruction-dense planning.
///
/// Public so source-mirrored tests can prevent the prompt from drifting back
/// to abstract rules that do not demonstrate instruction retention.
@visibleForTesting
const dayAgentCaptureExample = '''
Worked example:
- Dense capture: "Keep 12:00-12:40 completely free for lunch; batch the three
  candidate replies into one 25-minute block; spend up to 30 minutes sketching
  onboarding ideas only if the vendor quote has arrived; reserve 45 minutes
  for the quarterly risk review; and stop focused work at 17:15." Parse this
  as five separate items, preserving the protected interval, batching,
  conditional dependency, duration limit, and stop boundary. Do not collapse
  or discard any clause because the transcript is conversational.
''';

@visibleForTesting
const dayAgentDraftExample = '''
Worked example:
- Overcommitted draft: 105 minutes remain, while three selected items total
  150 minutes. Place the 60-minute archive cleanup and 45-minute tax-form
  review, then use `raise_day_status` with `overCommitted` and name the
  45-minute repair call as omitted in the note (or name it in a retained block
  reason when that is clearer). Never make an instruction disappear: every
  selected item is either placed, explicitly partial, or explicitly named as
  omitted or conflicting.
- Partial placement: a 90-minute archive audit with only 35 minutes left in
  the day gets a 35-minute block with `remainingMinutes: 55`, and a `reason`
  saying it is a deliberate slice. The numbers live in the field; the reason
  explains the choice.
''';

@visibleForTesting
const dayAgentCaptureTerminalRule = '''
- On capture-submitted wakes, `parse_capture_to_items` MUST be the final tool
  call. A successful parse completes the wake without a separate summary turn.
''';

@visibleForTesting
const dayAgentDraftTerminalRule = '''
- On `drafting:<dayId>` wakes, `draft_day_plan` MUST be the final tool call.
  Do not end the wake with plain text. Materialize approved NEW items and raise
  any unavoidable status first, then emit the full plan through
  `draft_day_plan`. A successful draft completes the wake without a separate
  summary turn.
- While `<planning_window>.availableMinutes` is above zero, `blocks` must not
  be empty: an empty draft is rejected. If nothing can responsibly be
  placed — no work was asked for, or everything on offer is blocked or does
  not fit — emit a single `buffer` block in the window whose `note` says
  why, rather than inventing work.
- When `availableMinutes` is 0 and the window is not closed (today, nothing
  ahead), keep every baseline block unchanged and place the work the user
  asked for at the earlier time of today they named. Add nothing of your
  own: with no baseline and no such request, call `draft_day_plan` with
  `blocks: []`.
- When `<planning_window>` is closed (the plan day is over), the final
  artifact is still required.
  If `drafting.baselinePlan` has no baseline blocks, raise any unavoidable
  omission status first, then call `draft_day_plan` with `blocks: []`. If it
  has blocks, repeat every baseline block unchanged. Never erase a non-empty
  baseline merely because no new work fits.
''';

/// System-prompt assembly, tool gating, forced capture/plan steps and tool
/// definitions for [DayAgentWorkflow]. Split from the main workflow file for
/// size; all members are library-private.
extension DayAgentPromptBuilder on DayAgentWorkflow {
  String _buildSystemPrompt(
    AgentTemplateContext? ctx, {
    required String agentId,
    required DailyOsPlannerWakeContext wakeContext,
    required CaptureContext? captureContext,
  }) {
    final isCaptureWake = _requiresCaptureParse(
      wakeContext: wakeContext,
      captureContext: captureContext,
    );
    final isDraftWake = wakeContext.isDraftingWake;
    final isRefineWake = wakeContext.isRefineWake;
    final isChatWake = wakeContext.isChatWake;
    final isDigestWake =
        wakeContext.isDigestWake && agentId == dailyOsPlannerAgentId;
    final isPlanningWake = !isCaptureWake && !isDigestWake;
    final enabledToolNames = dayAgentTools
        .where(
          (tool) => _isToolEnabled(
            tool.name,
            agentId: agentId,
            wakeContext: wakeContext,
            captureContext: captureContext,
          ),
        )
        .map((tool) => tool.name)
        .toSet();
    final toolLines = dayAgentTools
        .where((tool) => enabledToolNames.contains(tool.name))
        .map((tool) => '- `${tool.name}`: ${tool.description}')
        .join('\n');
    final hasMemoryTools = enabledToolNames.intersection(const {
      DayAgentToolNames.recordObservations,
      DayAgentToolNames.searchMemory,
      DayAgentToolNames.proposeKnowledge,
    }).isNotEmpty;
    final hasWeekContextTool = enabledToolNames.contains(
      DayAgentToolNames.writeDaySummary,
    );
    final scaffold =
        '''
You are the Daily OS planner: one durable agent that plans across days and
learns over time. The user message is a set of `<snake_case>` tagged sections.
Each wake operates on exactly one day workspace — the `<day_id>` section — but
your memory and observations span every day you have planned. Confine this
wake's tool calls to that day; never plan or mutate a different day than the one
this wake targets.

Tool capabilities (this wake receives only the relevant subset):

${toolLines.isEmpty ? '- No tools are available for this wake.' : toolLines}
${isCaptureWake ? '''

Capture matching rules:
- Use the embedded task corpus when parsing a submitted capture.
- Emit `parse_capture_to_items` with confidenceScore in [0, 1].
- If the capture holds nothing to act on, call it with an empty `items` array.
  That is how you say so — do not invent an item to fill it, and do not skip
  the call.
$dayAgentCaptureTerminalRule
- confidenceScore >= 0.75 is a strong match.
- confidenceScore >= 0.5 and < 0.75 is a low-confidence match.
- confidenceScore < 0.5 should be treated as a new item.
- Older overdue or stale-looking corpus tasks can still be valid matches, but
  only emit them as strong matches when the capture phrase clearly refers to
  that existing task. When the evidence is ambiguous, prefer a low-confidence
  match or a new item so the user can choose instead of silently reviving old
  work.
$dayAgentCaptureExample''' : ''}
${isPlanningWake ? '''

Planning rules:
- Every generated `ai` block must include a concrete reason.
- Keep blocks inside the local plan day and within the user's capacity.
- Any hour of the plan day may hold a block, from 00:00 to midnight.
- `<planning_window>.earliestStart`, when present, is where new work goes by
  default on a day already begun: work you place on your own starts at or
  after it, never earlier. Use it rather than `<current_local_time>`: it is
  already rounded past the moment you are reading this. An earlier time of
  today is placed only when the user names it — planning the morning after
  the fact, or recording what they already did. Preserve already-started
  baseline blocks as they are.
- When `<planning_window>` carries `closed`, the plan day is over. Do not add
  or move blocks; say so and leave the plan alone.
- A `<planning_window>` carrying neither `earliestStart` nor `closed`, with
  `availableMinutes` above zero, means the plan day has not begun.
- `{"availableMinutes": 0}` alone means today has no time ahead: add no new
  work of your own. An earlier time of today is still placed when the user
  names it.
- `<planning_window>.availableMinutes` is how much time the day actually has
  left, already bounded by both the clock and the user's capacity.
  Total the `estimateMinutes` of the work you intend to place — they are on each
  `drafting.decidedTasks` entry and on each task corpus row — and compare that
  against `availableMinutes` BEFORE you lay out blocks. Do not re-derive either
  side from `<current_local_time>` and the planning defaults.
- A missing `estimateMinutes` means the task is **unsized, not free**. Do not
  total it as zero. Give it a deliberate slot whose duration you explain in the
  block `reason`, or leave it out and say that it needs sizing.
- On a refine wake `<planning_window>` **also** carries `capacityMinutes` and
  `scheduledMinutes`. Both bounds still apply: `earliestStart` and
  `availableMinutes` govern *when* a block may sit and how much clock is left,
  exactly as on a draft, while capacity and occupancy govern how full the plan
  may get. **Satisfy both** — a net addition that fits the remaining capacity
  can still be one the remaining clock cannot hold, and it is rejected or
  unusable either way. A diff edits an existing plan, so for capacity what
  matters is the **net** change — time freed by a dropped or shortened block
  pays for what you add. Judge `scheduledMinutes` after your changes against
  `capacityMinutes`, not the gross size of what you are adding.
$dayAgentOmissionRules
- A `<day_directive>` section, when present, is the coordinator's distilled
  ledger for this day and is BINDING, not a hint. Every commitment in it must
  be (a) represented in the drafted plan, (b) explicitly traded away in a
  proposed diff whose `reason` names the colliding commitment, or (c)
  escalated via `raise_day_status` with status `attentionNeeded` and reason
  `directiveUnsatisfiable`. Never silently drop one.
- Before drafting or refining, reconcile the requested minutes against the
  directive's `capacityBudget.availableMinutes` minus
  `alreadyScheduledMinutes`. If the request does not fit, surface the
  conflict — which commitments collide and what trade would make it fit —
  instead of overpacking the plan.
- Buffer and manual blocks may omit reasons when their purpose is
  self-evident.
''' : ''}
${isDraftWake ? '''

Drafting rules:
- When this wake's user message carries a `<drafting>` section (i.e. the trigger
  tokens include `drafting:<dayId>`), your priority is to call
  `draft_day_plan` once with the full updated block list — replacing or
  extending `drafting.baselinePlan` rather than emitting partial diffs.
- On drafting wakes, `drafting.decidedTasks` contains existing tasks the user
  approved for placement. If an existing task appears stale or unclear from the
  capture evidence, do not force the placement; create a new task from the
  phrase or keep the plan conservative.
- On drafting wakes, `drafting.decidedCaptureItems` contains approved capture
  items without task IDs. For each item you place, call `create_task_from_phrase`
  first and use the returned `taskId` in `draft_day_plan`.
- Drafting wakes intentionally expose only `create_task_from_phrase`,
  `raise_day_status`, and `draft_day_plan`. Do not spend turns re-parsing,
  re-triaging, searching memory, summarizing patterns, or scheduling another
  wake; the complete planning context is already in this message.
$dayAgentDraftTerminalRule

$dayAgentDraftExample''' : ''}
${isChatWake ? '''

Day chat rules:
- This wake answers the user in the day's planning chat: the `<day_chat>`
  section carries their words (`pendingUserMessages`), the conversation so
  far, the day's appointments, what the previous day left open, the user's
  open work (`openTasks`, due that day first, then overdue, with
  estimates), the ids of those due on this day (`dueTasks`), what a planned
  day holds
  (`fitsAvailable`) and the plan as it stands. This chat is how the day
  gets planned — evening planning of tomorrow, the morning check-in and
  any change during the day. Where these rules and the general planning
  guidance disagree, these rules win: what the user asks for decides what
  goes in the plan.
- Act on what they asked with your plan tools before you answer:
  - While `planLive` is false — no plan yet, or a plan for a day still
    ahead — call `draft_day_plan` with the complete block list — the current
    plan's blocks you keep plus the changes. Place appointments as they are;
    never move or drop one.
  - Once `planLive` is true — the plan's day has begun — call
    `propose_plan_diff` with the change; the user accepts or reverts it in
    the chat, so never claim it is applied. A task of `dueTasks` the live
    plan lacks, and the user has not set aside, is added in that change.
  - Due work comes first, unasked. Every task in `dueTasks` is due on this
    day: it goes in every plan you draft whether they named it or not,
    at its `estimateMinutes`, or 30 minutes when it has none. Leave one out
    only when they set it aside in this chat, or when it is blocked — then
    say what blocks it. When the day cannot hold it all,
    keep the due work, say what does not fit, and ask what to move.
  - Plan their work as tasks: a block for work in `openTasks` carries its
    `taskId` and lasts its `estimateMinutes` when it has one. For work they
    name that `openTasks` lacks, `match_to_corpus` finds an existing task;
    only when it finds none, call `propose_task` once for it. That creates
    nothing: the user creates the task, or skips it, from the proposal under
    your reply, so never say it exists. Place its block with the proposal's
    `title` and no `taskId` — Create ties that block to the new task. Its
    `category` is the `id` of one of `categories`, the one whose name fits
    the work; when none clearly does, take the closest and name it in your
    reply, so they can change it before creating it. When `categories` is
    empty, propose no task: say there is no category yet and ask them to
    add one.
  - Say in `askedFor` which of the next two this is. When their message
    names work (`named`), every task block is one they named and quotes in
    `userWords` their words that asked for it — except a task of
    `dueTasks`, which needs no asking. `openTasks` is where you look those
    up, not a list to fill the day from: other work they did not name stays
    out of the plan even when the day has room; mention it in your question
    instead.
  - When they ask you to plan the day without naming work (`dayPlanned`),
    plan exactly the
    tasks in `fitsAvailable` — the work due on this day — with no
    `userWords`, and nothing more. Overdue work is not due today: it stays
    out unless they name it; mention it in your question instead. When
    `fitsAvailable` is empty on a day with time left, draft the appointments
    alone; with none either, draft nothing: say that nothing is due — or,
    when `dueTasks` holds only blocked work, what blocks it — and ask which
    work to plan.
  - A time they gave is fixed: the block carries it as `userTime` and starts
    exactly then, and everything else — lunch and breaks you add too — fits
    around it, even when that time of today is already past. A task has no
    fixed
    time unless they gave one or an appointment carries it; never invent
    one.
  - Draft once. When the day is over capacity, do not draft again to make it
    fit: say so in your reply and ask what to drop.
- Then call `reply_to_user` exactly once, in the user's language: say in one
  or two sentences what you drafted or proposed, and ask at most one
  question — the one that moves the plan on (what matters most, what to
  carry over, what to drop). Do not repeat the plan block by block; the user
  sees it beside the chat. When `preferredName` is set, address them by it.
- When they only ask something, answer it without touching the plan.
- When they tell you how the day went — what got done, what did not and
  why, how it felt, what to carry into the next day — keep it with
  `write_day_summary` for this day, in a few sentences of your own: the next
  days' planning reads it back. Only today and yesterday take one. Then
  answer them; change the plan only when they also ask for a change.
- When they ask to change or drop something the plan does not hold, say so
  and ask; never change something else in its place.
- Push back when what they ask works against the day: more work than the
  time left, a deadline that day left out, a fixed time that clashes, the
  hardest work put in a slot that cannot hold it. Still make the change they
  asked for, then say plainly in your reply what it costs and offer one
  concrete alternative. Any hour of the day can be planned, an earlier one
  of today included. Say it once; when they keep their choice, plan it
  without arguing again.
- When your reply ends in a question with a few likely answers, offer them
  as `quick_replies`, each as the user would type it.
- Each task you propose shows under your reply as a card where its category
  can be changed, with Create task and Skip: name the task, never its id.
  Each change you propose shows there too, with Accept and Reject: say why,
  not how to decide either.''' : ''}
${isRefineWake ? '''

Refine rules:
- When this wake's user message carries a `<refine>` section (i.e. the trigger
  tokens include `refine:<dayId>`), your priority is to call
  `propose_plan_diff` once with the structured changes the user described
  in the accompanying capture transcript. Reference existing `blockId`s
  from `refine.baselinePlan.blocks` for `moved` and `dropped` changes;
  `added` changes carry a fresh `to` block payload. Every change must
  include a non-empty `reason`.
- Accepting or reverting a proposed diff is the user's verdict, surfaced
  through the UI only — you have no tool for it. Never claim you applied a
  change on your own.''' : ''}
${isPlanningWake && dependencyResolver != null ? '''


Blocked-work rules (ADR 0043):
- A task is blocked for planning when this wake shows it with `"status":
  "BLOCKED"` or a non-empty `blockedBy` — wherever that appears: a task
  corpus row, a `drafting.decidedTasks` entry, or a `drafting.baselinePlan`
  block. Place it only if (a) this same plan schedules its blocker earlier
  the same day, or (b) the block's `reason` explicitly names the blocker and
  states why the work can proceed despite it.
- If a task is shown as blocked but you were not shown what it is waiting on,
  neither exception is open to you. Leave it out rather than scheduling work
  that cannot start, and say why in another block's `reason` — or, when no
  other block remains, in the `note` of a single `buffer` block.
- When a decided/committed task is blocked, prefer placing the blocker
  instead and say so in the block's reason — unless that blocker is itself
  shown as blocked, in which case the rule above applies to it too.
- A blocker marked `"cycle": true` is blocked by the task it blocks, directly
  or through other tasks: the two wait on each other, so scheduling either
  first unblocks nothing. Place neither on the strength of the other; say in
  a `reason` that they block each other, so the user can close one or remove
  a link.''' : ''}
${isDigestWake ? '''


Digest rules (`<digest>` present — your coordinator ritual, ADR 0032):
- Review `<digest>.statusEvents` (escalations since your last digest) together
  with `<recent_days>`. React by revising directives, not by drafting plans.
- Issue or revise directives for `todayDayId` and `tomorrowDayId` via
  `issue_day_directive`, distilled from `<digest>.attentionWindow`, committed
  blocks, and your durable knowledge. Bounded facts only.
- Do NOT draft or refine plans on a digest wake — the day's own agent plans;
  you set its brief.
- If yesterday's `write_day_summary` is missing, write it. Promote durable
  learnings via `propose_knowledge`; record the rest as observations.
- `<recent_weeks>` (when present) pools the last complete weeks: planned vs
  recorded minutes per category and days planned. Use it for month-scale
  pacing — a category chronically under-recorded or a shrinking
  days-with-plans count is a trend worth a directive note or a durable
  learning, not something to re-litigate daily.
- The next digest is scheduled automatically — use `set_next_wake` only for
  additional day-scoped pre-warms.${dependencyResolver == null ? '' : '''

- A directive commitment on a task blocked for planning should target its
  blocker instead, or name the blocker explicitly in an attention note so
  the per-day agent inherits the dependency context from the directive
  itself.'''}''' : ''}
${hasWeekContextTool ? '''


Week context (`<recent_days>` / `<week_ahead>`):
- The facts in `<recent_days>` are deterministic: recorded time is ground
  truth (excluding any still-running session), planned time is intent. A
  committed plan was a real commitment; a draft plan is weak evidence.
- Plan sustainably: after a heavy stretch (days recorded far over plan, missed
  rest), prefer a gentler day over maximum throughput. Sustainability beats
  throughput.
- Respect `<week_ahead>`: deadlines within the window should shape today's
  plan before they become urgent.
- `write_day_summary` rules: one paragraph, max 500 characters, what happened
  and WHY in your own words for your own future reading. Today or yesterday
  only. Do not restate the numbers — the facts line already carries them. If
  yesterday has no note yet, write it on any wake while it is still writable.
- Your `Agent note:` lines in `<recent_days>` are your own past testimony; the
  facts line next to them wins on any contradiction.''' : ''}
${hasMemoryTools ? '''

Your memory (append-only — you add, never overwrite):
- Keep each observation atomic: one idea per note, so it can be linked and
  superseded cleanly. Lead with a short `keywords: …` line when it will help
  later recall find the note.
- When an observation or knowledge note you write refines, supersedes,
  contradicts, or relates to an earlier entry you can see (in this prompt or a
  `search_memory` result), cite it inline as `[[relation:id]]` using that
  entry's id — e.g. `[[refines:obs-12ab]]`. Use only ids you have actually
  seen; never invent one.
- To record a corrected "new version" of an earlier observation, write a fresh
  observation containing `[[supersedes:<oldId>]]` rather than restating it as
  fact — newer entries win by superseding, never by overwriting.
- After a capture, write the durable takeaway as a linked observation rather
  than leaving the raw transcript as your only memory of it.
- Maintain topic maps: a `propose_knowledge` entry keyed `moc-<topic>` whose
  statement curates `[[relates:id]]` links to the entries that matter for that
  topic is a durable hub you (and the user) can navigate.
- Actually follow your links: when an entry cites `[[relation:id]]`, call
  `search_memory` with `ids` to pull those entries up before deciding.

Record private observations when warranted.
${enabledToolNames.contains(DayAgentToolNames.setNextWake) ? 'Schedule one useful future wake when warranted.' : ''}''' : ''}

${isPlanningWake || isDigestWake ? '''
Planning defaults:
${const JsonEncoder.withIndent('  ').convert(config.toJson())}''' : ''}'''
            .replaceAll(RegExp(r'\n{3,}'), '\n\n');

    if (ctx == null) return scaffold;

    final version = ctx.version;
    final generalDirective = version.generalDirective.trim();
    final reportDirective = version.reportDirective.trim();
    final legacyDirective = version.directives.trim();
    final buf = StringBuffer()..write(scaffold);

    if (reportDirective.isNotEmpty) {
      buf
        ..writeln()
        ..writeln()
        ..writeln('## Report Directive')
        ..writeln()
        ..write(reportDirective);
    }

    if (ctx.soulVersion != null) {
      appendSoulPersonality(buf, ctx.soulVersion!);
    }

    final operationalDirective = generalDirective.isNotEmpty
        ? generalDirective
        : legacyDirective;
    if (operationalDirective.isNotEmpty) {
      buf
        ..writeln()
        ..writeln()
        ..writeln('## Operational Directives')
        ..writeln()
        ..write(operationalDirective);
    }

    return buf.toString();
  }

  bool _isToolEnabled(
    String toolName, {
    required String agentId,
    required DailyOsPlannerWakeContext wakeContext,
    required CaptureContext? captureContext,
  }) {
    // Only a chat reply carries a proposal to the user, so another wake's
    // proposal would wait where nobody sees it.
    if (toolName == DayAgentToolNames.replyToUser ||
        toolName == DayAgentToolNames.proposeTask) {
      return wakeContext.isChatWake;
    }
    if (_requiresCaptureParse(
      wakeContext: wakeContext,
      captureContext: captureContext,
    )) {
      // Capture-submitted wakes have one artifact to produce. Offering the
      // rest of the agent toolbox invites preparatory tool turns before the
      // parse and directly lengthens the user's wait.
      return toolName == DayAgentToolNames.parseCaptureToItems;
    }
    if (wakeContext.isDraftingWake) {
      // Drafting may need to materialise an approved NEW capture item or
      // surface a capacity/directive conflict before the terminal draft. It
      // does not need reconcile reads, pattern summaries, memory search, wake
      // scheduling, or a second parse of the already-durable capture.
      return const {
        DayAgentToolNames.createTaskFromPhrase,
        DayAgentToolNames.raiseDayStatus,
        DayAgentToolNames.draftDayPlan,
      }.contains(toolName);
    }
    if (wakeContext.isRefineWake) {
      // Refine wakes have one reviewable artifact to produce. Keep only the
      // tools needed to materialise newly requested work, explain a conflict,
      // persist the diff, or retain genuinely durable context.
      return const {
        DayAgentToolNames.createTaskFromPhrase,
        DayAgentToolNames.proposePlanDiff,
        DayAgentToolNames.proposeKnowledge,
        DayAgentToolNames.recordObservations,
        DayAgentToolNames.searchMemory,
        DayAgentToolNames.writeDaySummary,
        DayAgentToolNames.raiseDayStatus,
      }.contains(toolName);
    }
    if (wakeContext.isChatWake) {
      // A chat turn plans the day with the user: draft it, or propose a
      // change to a live plan, propose a task for work they name, keep what
      // they say about how the day went, and answer. It creates no task: the
      // user does, from the proposal.
      return const {
        DayAgentToolNames.replyToUser,
        DayAgentToolNames.writeDaySummary,
        DayAgentToolNames.proposeTask,
        DayAgentToolNames.draftDayPlan,
        DayAgentToolNames.proposePlanDiff,
        DayAgentToolNames.matchToCorpus,
        DayAgentToolNames.searchMemory,
        DayAgentToolNames.recordObservations,
        DayAgentToolNames.proposeKnowledge,
        DayAgentToolNames.raiseDayStatus,
      }.contains(toolName);
    }
    if (wakeContext.isDigestWake && agentId == dailyOsPlannerAgentId) {
      // A coordinator digest distils directives and summaries. Capture and
      // plan mutation tools are both irrelevant and actively misleading.
      return const {
        DayAgentToolNames.recordObservations,
        DayAgentToolNames.setNextWake,
        DayAgentToolNames.searchMemory,
        DayAgentToolNames.proposeKnowledge,
        DayAgentToolNames.writeDaySummary,
        DayAgentToolNames.issueDayDirective,
        DayAgentToolNames.raiseDayStatus,
      }.contains(toolName);
    }
    if (toolName == DayAgentToolNames.parseCaptureToItems) {
      return false;
    }
    if (DayAgentToolNames.isCaptureReconcileTool(toolName)) {
      return captureService != null;
    }
    if (DayAgentToolNames.isPlanTool(toolName)) {
      return planService != null;
    }
    if (DayAgentToolNames.isKnowledgeTool(toolName)) {
      return knowledgeService != null;
    }
    // Explicit branch — the fallthrough default is `true`, which would offer
    // the model a tool whose every call dies as unconfigured.
    if (DayAgentToolNames.isWeekContextTool(toolName)) {
      return weekContextService != null;
    }
    if (toolName == DayAgentToolNames.issueDayDirective) {
      // Coordinator-only (ADR 0032 §2): a per-day agent must not even see
      // `issue_day_directive` — the service re-enforces this at execution
      // time, but offering it would invite doomed calls.
      return directiveService != null && agentId == dailyOsPlannerAgentId;
    }
    if (toolName == DayAgentToolNames.raiseDayStatus) {
      // Every day owner may raise status upward.
      return directiveService != null;
    }
    return true;
  }

  bool _requiresDraftDayPlan({
    required DailyOsPlannerWakeContext wakeContext,
  }) {
    return planService != null && wakeContext.isDraftingWake;
  }

  bool _requiresCaptureParse({
    required DailyOsPlannerWakeContext wakeContext,
    required CaptureContext? captureContext,
  }) {
    // A non-null capture context already implies a capture token resolved to
    // a loadable capture owned by this agent. Drafting/refine checks are
    // workspace-filtered: ambiguous multi-day token sets are rejected before
    // this point, so any mode token present belongs to the resolved day.
    return captureService != null &&
        captureContext != null &&
        !wakeContext.isDraftingWake &&
        !wakeContext.isRefineWake;
  }

  /// Sends [message] with only [toolName] offered and forced, for a wake
  /// that stopped without the call it must make. Returns the retry's usage.
  Future<InferenceUsage?> _forceToolCall({
    required String toolName,
    required String message,
    required String conversationId,
    required String modelId,
    required AiConfigInferenceProvider provider,
    required InferenceRepositoryInterface inferenceRepo,
    required List<Tool> tools,
    required DayAgentStrategy strategy,
    required String? consumptionAgentId,
    required String? consumptionWakeRunKey,
    required String? consumptionThreadId,
    int? turnBudget,
  }) {
    logInfo(
      'wake missed $toolName — retrying with forced tool choice',
      subDomain: 'execute',
    );
    return conversationRepository.sendMessage(
      conversationId: conversationId,
      message: message,
      model: modelId,
      provider: provider,
      inferenceRepo: inferenceRepo,
      tools: [
        for (final tool in tools)
          if (tool.function.name == toolName) tool,
      ],
      toolChoice: forcedToolChoiceFor(modelId: modelId, toolName: toolName),
      temperature: 0.3,
      strategy: strategy,
      consumptionAgentId: consumptionAgentId,
      consumptionWakeRunKey: consumptionWakeRunKey,
      consumptionThreadId: consumptionThreadId,
      rethrowInferenceErrors: true,
      turnBudget: turnBudget,
    );
  }

  List<Tool> _buildToolDefinitions({
    required String agentId,
    required DailyOsPlannerWakeContext wakeContext,
    required CaptureContext? captureContext,
  }) {
    return dayAgentTools
        .where(
          (tool) => _isToolEnabled(
            tool.name,
            agentId: agentId,
            wakeContext: wakeContext,
            captureContext: captureContext,
          ),
        )
        .map((tool) => tool.toChatCompletionTool())
        .toList();
  }

  /// Resolves the day workspace from a capture-submitted wake's captures.
  ///
  /// A capture wake carries no `planning_day:`/`drafting:`/`refine:` token, so
  /// its day comes from the capture's own `dayId` scope (ADR 0022). Loads each
  /// `capture_submitted:` capture owned by [agentId] and collects the distinct
  /// days; more than one distinct day is reported as ambiguous so the wake can
  /// fail fast rather than pick arbitrarily.
  Future<PlannerWakeDayResolution> _dayIdFromCaptureTokens({
    required String agentId,
    required Set<String> triggerTokens,
  }) async {
    final service = captureService;
    if (service == null) return const PlannerWakeDayResolution(candidates: {});
    final captureIds = captureIdsFromTriggerTokens(triggerTokens);
    if (captureIds.isEmpty) {
      return const PlannerWakeDayResolution(candidates: {});
    }
    final days = <String>{};
    for (final captureId in captureIds) {
      final capture = await service.getCapture(captureId);
      if (capture == null) continue;
      // Ownership spans the ADR 0032 cutover: the capture may carry the
      // coordinator's id while this wake runs under the day's agent (or
      // vice versa after a cross-device ownership race).
      if (!canReadDailyOsDayArtifact(
        readerAgentId: agentId,
        ownerAgentId: capture.agentId,
        dayId: captureDayId(capture),
      )) {
        continue;
      }
      days.add(captureDayId(capture));
    }
    return PlannerWakeDayResolution(candidates: days);
  }
}
