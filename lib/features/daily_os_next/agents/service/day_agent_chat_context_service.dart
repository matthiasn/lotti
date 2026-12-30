import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_diff.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_drafts.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_leftovers.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_offer.dart';
import 'package:lotti/features/daily_os_next/logic/day_missed_blocks.dart';
import 'package:lotti/features/daily_os_next/logic/recorded_time.dart';
import 'package:lotti/utils/daily_os_preferences_keys.dart';
import 'package:lotti/utils/day_agent_capture_helpers.dart' show isClosedTask;

/// A block as a planner call would leave it; `touched` when the call names it.
typedef _PlannedSpan = ({
  String title,
  DateTime start,
  DateTime end,
  bool buffer,
  bool touched,
});

/// How much of a day's planning chat a wake replays besides the turn it
/// answers.
const dayChatDialogueLimit = 20;

/// How long a due task with no estimate is planned for: due work goes in
/// the plan sized or not, and half an hour is a block the user can stretch.
const dueTaskDefaultMinutes = 30;

/// What a planner wake answering the day's planning chat sees beyond the
/// usual day context: the user's words, the conversation so far, the name
/// to address them by, the day's fixed appointments, what the previous day
/// left open, and the day plan as it stands.
class DayChatContext {
  const new({
    required this.pendingMessages,
    required this.dialogue,
    required this.appointments,
    required this.leftovers,
    this.openTasks = const [],
    this.categories = const [],
    this.availableMinutes,
    this.preferredName,
    this.plan,
    this.planLive = false,
    this.planDate,
    this.missedTasks = const [],
    this.goalsBehind = const [],
    this.draft,
  });

  /// The day drafted in this chat that the user has not saved yet.
  final ChangeSetEntity? draft;

  /// The tasks the user decided to leave out of the day: left open when they
  /// saved the plan, or taken off a draft's card.
  Set<String> get _leftOut => {
    ...?plan?.data.leftOpenTaskIds,
    if (draft case final draft?)
      for (final gone in DayAgentPlanDrafts.setAsideIn(draft)) ?gone.taskId,
  };

  /// The day this chat plans; with none, nothing counts as due.
  final DateTime? planDate;

  /// The open tasks of [openTasks] due on [planDate]'s local day, in that
  /// order: the day's non-negotiables, which go in every plan the chat
  /// drafts without being asked for. One the user left out of the day is not
  /// among them ([_leftOut]): that is decided, and asked for again only by
  /// them. Work that fell due before the day is overdue, not due today: it
  /// goes in only when the user names it.
  List<Map<String, Object?>> get dueTasks {
    final day = planDate;
    if (day == null) return const [];
    final planDay = localDay(day);
    final leftOut = _leftOut;
    return [
      for (final task in openTasks)
        if (task['due'] case final String due
            when !leftOut.contains(
              task['taskId'],
            ))
          if (DateTime.tryParse(due) case final parsed?
              when localDay(parsed.toLocal()) == planDay)
            task,
    ];
  }

  /// The open tasks whose time on today's plan went by with no time recorded
  /// on them ([missedTaskIds]), in plan order.
  final List<({String taskId, String title})> missedTasks;

  /// The goals that are behind and that today can still move, as the Goals
  /// page reads them; none on any day but today.
  final List<DayGoalBehind> goalsBehind;

  /// When the user leaves, as the plan says it.
  DateTime? get leaveAt => leaveTimeOf(
    planBlocksAfter(
      plan?.data.plannedBlocks ?? const [],
      draft?.items ?? const [],
    ),
  );

  /// The user's words this wake answers, oldest first.
  final List<String> pendingMessages;

  /// The conversation before them, oldest first.
  final List<AgentChatMessage> dialogue;

  /// The day's events that are still on, by start.
  final List<({String title, DateTime start, DateTime end})> appointments;

  /// Open tasks the previous day planned or had due.
  final List<({String taskId, String title})> leftovers;

  /// The user's open work — due that day first, then overdue, then in progress — with
  /// estimates, as the capture wake's task corpus carries it: what the
  /// planner plans from when the user names nothing, and sizes blocks by.
  final List<Map<String, Object?>> openTasks;

  /// The categories a task the planner creates may go in, by name: the
  /// live, active ones this agent may touch.
  final List<({String id, String name})> categories;

  /// The working minutes left in the day, before [appointments]; null when
  /// the day has none left to plan.
  final int? availableMinutes;

  /// What a "plan my day" request drafts: every unblocked task of
  /// [dueTasks], whether the day has room or not. Nothing else: overdue,
  /// undated and in-progress work from [openTasks] goes in only when the
  /// user names it, so a long backlog never fills the day on its own.
  List<String> get fitsAvailable {
    // A closed day reports 0: its plan must stay empty, due work or not.
    final available = availableMinutes;
    if (available == null || available <= 0) return const [];
    return [
      for (final task in dueTasks)
        if (task['blockedBy'] == null) task['taskId']! as String,
    ];
  }

  /// Why a `draft_day_plan` call in this chat must be refused, or null when
  /// it may be written.
  ///
  /// A model plans a task that is due but was never named, and moves a time
  /// the user gave to make room for a break of its own, however plainly the
  /// prompt forbids either. So both rules are held here:
  ///
  /// - the draft says in `askedFor` whether they named their work (`named`)
  ///   or asked to have the day planned (`dayPlanned`), so a named day cannot
  ///   pass as a planned one by quoting nothing;
  /// - for `named`, a task block quotes, in `userWords`, the user's words
  ///   that asked for it, and those words name the task — share a word with
  ///   its title — so "let's plan tomorrow" cannot carry any task in; for
  ///   `dayPlanned`, it comes from [fitsAvailable];
  /// - a block with a `userTime`, the time they gave it, starts then.
  ///
  /// Liveness is checked again against the clock here, since a wake that
  /// loaded tomorrow's draft before midnight can try to replace it after.
  String? checkDraft(Map<String, dynamic> args) {
    final plan = this.plan;
    if (planLive ||
        (plan != null &&
            !localDay(plan.planDate).isAfter(localDay(clock.now())))) {
      return 'Error: this plan is live (`planLive` is true): change it with '
          'propose_plan_diff, which the user accepts in the chat. Do not '
          'redraft it.';
    }
    // Read as the writer reads it — models send the array JSON-encoded in a
    // string too. What it cannot read, the writer refuses in its own words.
    final List<Object?> raw;
    try {
      raw = objectListArg(args['blocks'], 'blocks');
    } on DayAgentCaptureException {
      return null;
    }
    final all = [
      for (final block in raw)
        if (block is Map) block,
    ];
    final moved = [
      for (final block in all)
        if (_clock(block['userTime']) case final given?)
          if (_clock(block['start']) != given)
            '"${block['title'] ?? block['taskId']}" ($given)',
    ];
    if (moved.isNotEmpty) {
      return 'Error: the user gave the time for ${moved.join(', ')} and this '
          'draft starts it elsewhere. Start it then, fit everything else — '
          'lunch and breaks you add too — around it, and call draft_day_plan '
          'again.';
    }
    final askedFor = args['askedFor'];
    if (askedFor != 'named' && askedFor != 'dayPlanned') {
      return 'Error: in this chat, say in `askedFor` whether the user named '
          'their work ("named") or asked you to plan the day without naming '
          'it ("dayPlanned"), and call draft_day_plan again.';
    }
    final named = askedFor == 'named';
    // The writer keeps a day with time left from an empty plan; with no
    // unblocked work due and no appointment to place, an unnamed day has
    // nothing to draft, and the planner asks instead.
    if (all.isEmpty &&
        fitsAvailable.isEmpty &&
        appointments.isEmpty &&
        (availableMinutes ?? 0) > 0) {
      return 'Error: no unblocked work is due on this day and the user named '
          'none, so there is nothing to draft. Do not call draft_day_plan: '
          'in reply_to_user say so — and what blocks any task of `dueTasks` '
          '— and ask which work to plan.';
    }
    final blocks = [
      for (final block in all)
        if (block['taskId'] is String) block,
    ];
    final said = [
      for (final text in pendingMessages) _words(text),
      for (final message in dialogue)
        if (message.role == AgentChatRole.user) _words(message.text),
    ];
    final due = {for (final task in dueTasks) task['taskId']};
    final fits = fitsAvailable.toSet();
    final unasked = [
      for (final block in blocks)
        // A due task needs no quote in a named plan; a planned day takes
        // only what fits, so a blocked due task stays out of it too.
        if (named
            ? !due.contains(block['taskId']) &&
                  (!_quotes(said, _words(block['userWords'])) ||
                      !_names(_words(block['userWords']), _titleOf(block)))
            : !fits.contains(block['taskId']))
          '"${block['title'] ?? block['taskId']}"',
    ];
    if (unasked.isEmpty) return null;
    return named
        ? 'Error: when they named their work, every task block quotes in '
              "`userWords` the user's own words that asked for it, and "
              '${unasked.join(', ')} does not. Leave out work they did not '
              'ask for, offer it in your reply instead, and call '
              'draft_day_plan again.'
        : 'Error: when they asked you to plan the day, its task blocks come '
              'from `fitsAvailable`, and ${unasked.join(', ')} does not. '
              'Offer the rest in your reply instead, and call draft_day_plan '
              'again.';
  }

  /// What a `draft_day_plan` or `propose_plan_diff` call gets wrong about the
  /// time the user leaves, or null: work planned past it, or a draft that
  /// forgets it. Work the call leaves alone counts only when the call sets a
  /// leaving time. The wake raises it once and then lets the call pass, since
  /// the user may well plan something for after they left.
  String? checkLeaving(String toolName, Map<String, dynamic> args) {
    final isDraft = toolName == DayAgentToolNames.draftDayPlan;
    final List<Object?> raw;
    try {
      raw = isDraft
          ? objectListArg(args['blocks'], 'blocks')
          : objectListArg(args['changes'], 'changes');
    } on DayAgentCaptureException {
      return null; // The writer refuses it in its own words.
    }
    final standing = leaveAt;
    final after = <String, _PlannedSpan>{
      if (!isDraft)
        for (final block in plan?.data.plannedBlocks ?? const <PlannedBlock>[])
          if (block.state != PlannedBlockState.dropped)
            block.id: (
              title: block.title ?? '',
              start: block.startTime,
              end: block.endTime,
              buffer: block.type == PlannedBlockType.buffer,
              touched: false,
            ),
    };
    for (final (index, entry) in raw.indexed) {
      if (entry is! Map) continue;
      final id = entry[isDraft ? 'id' : 'blockId'] as Object?;
      // An addition is a new block, whatever id the call puts on it.
      final key = id is String && entry['action'] != 'added' ? id : '#$index';
      if (isDraft && entry['state'] == PlannedBlockState.dropped.name) continue;
      if (!isDraft && entry['action'] == 'dropped') {
        after.remove(key);
        continue;
      }
      final to = isDraft ? entry : entry['to'];
      if (to is! Map) continue;
      final before = after[key];
      final start = _time(to['start']) ?? before?.start;
      final end = _time(to['end']) ?? before?.end;
      if (start == null || end == null) continue;
      after[key] = (
        title: to['title'] is String
            ? to['title'] as String
            : before?.title ?? '',
        start: start,
        end: end,
        buffer: to['type'] is String
            ? to['type'] == PlannedBlockType.buffer.name
            : before?.buffer ?? false,
        touched: true,
      );
    }
    _PlannedSpan? leaving;
    for (final span in after.values) {
      if (!span.buffer || !runsToDayEnd(span.start, span.end)) continue;
      if (leaving == null || span.start.isBefore(leaving.start)) leaving = span;
    }
    if (isDraft && leaving == null && standing != null) {
      return 'Error: the plan says the user leaves at ${_hm(standing)} and '
          'this draft forgets it. Keep that `buffer` block until the end of '
          'the day and plan around it. Only when they took it back in this '
          'chat, make the same call again.';
    }
    if (leaving == null) return null;
    final leaves = leaving.start;
    final late = [
      for (final span in after.values)
        if (!span.buffer &&
            span.end.isAfter(leaves) &&
            (span.touched || leaving.touched))
          '"${span.title}"',
    ];
    if (late.isEmpty) return null;
    return 'Error: the user leaves at ${_hm(leaves)} and ${late.join(', ')} '
        'runs past it. Move each before then or drop it, in this same call. '
        'Only when they asked for that time in this chat, make the same call '
        'again.';
  }

  static DateTime? _time(Object? text) =>
      text is String ? DateTime.tryParse(text)?.toLocal() : null;

  static String _hm(DateTime time) =>
      '${'${time.hour}'.padLeft(2, '0')}:${'${time.minute}'.padLeft(2, '0')}';

  /// Why a draft should be tried once more: it lacks work due on the day, and
  /// does not say with `dueLeftOpen` that this is meant. Null when nothing is
  /// missing.
  ///
  /// Asked once per wake and never insisted on. The planner may be right —
  /// the user said to leave it, in words no check can recognize — and the
  /// draft's card shows what has no slot and lets the user decide.
  String? missingDueWork(Map<String, dynamic> args) {
    if (args['dueLeftOpen'] == true || (availableMinutes ?? 0) <= 0) {
      return null;
    }
    final List<Object?> raw;
    try {
      raw = objectListArg(args['blocks'], 'blocks');
    } on DayAgentCaptureException {
      return null;
    }
    final planned = {
      for (final block in raw)
        if (block is Map) block['taskId'],
    };
    final missing = [
      for (final task in dueTasks)
        if (task['blockedBy'] == null && !planned.contains(task['taskId']))
          '"${task['title']}"',
    ];
    if (missing.isEmpty) return null;
    return 'Error: ${missing.join(', ')} is due on this day and missing from '
        'the draft. Place it — at its estimate, or $dueTaskDefaultMinutes '
        'minutes when it has none — and call draft_day_plan again. When the '
        'user said to leave due work out, or the day cannot hold it, send '
        'the draft again with `dueLeftOpen`: true; its card shows them what '
        'has no slot.';
  }

  /// "HH:mm" from an ISO-8601 time or an "H:mm" clock reading, or null.
  static String? _clock(Object? text) {
    if (text is! String) return null;
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(
      text.contains('T') ? text.substring(text.indexOf('T')) : text,
    );
    return match == null ? null : '${match[1]!.padLeft(2, '0')}:${match[2]}';
  }

  /// The task's own title, not the one the model wrote on the block.
  String _titleOf(Map<dynamic, dynamic> block) {
    for (final task in openTasks) {
      if (task['taskId'] == block['taskId']) return _words(task['title']);
    }
    return _words(block['title']);
  }

  /// Whether [words] share a word with [title], by its first four letters so
  /// "migrate" names "migration"; shorter words name nothing.
  static bool _names(String words, String title) {
    Set<String> stems(String text) => {
      for (final word in text.split(' '))
        if (word.length >= 4) word.substring(0, 4),
    };
    return stems(words).intersection(stems(title)).isNotEmpty;
  }

  static bool _quotes(List<String> said, String words) =>
      words.isNotEmpty && said.any((text) => text.contains(words));

  /// Lowercase words only, so a quote matches whatever its punctuation.
  static String _words(Object? text) => text is String
      ? text
            .toLowerCase()
            .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
            .trim()
      : '';

  /// The name the user asked to be addressed by (*Settings → Daily OS*),
  /// when they set one.
  final String? preferredName;

  /// The day plan as it stands, when there is one.
  final DayPlanEntity? plan;

  /// Whether the plan is the one being lived — its day has begun, or it was
  /// committed before sign-off was removed — so the chat changes it only
  /// through a proposal the user accepts, never by redrafting it.
  final bool planLive;

  Map<String, Object?> toJson() {
    final plan = this.plan;
    return {
      'pendingUserMessages': pendingMessages,
      'preferredName': ?preferredName,
      'dialogue': [
        for (final message in dialogue)
          {
            'from': message.role == AgentChatRole.user ? 'user' : 'you',
            'text': message.text,
          },
      ],
      'appointments': [
        for (final appointment in appointments)
          {
            'title': appointment.title,
            'start': appointment.start.toIso8601String(),
            'end': appointment.end.toIso8601String(),
          },
      ],
      'leftovers': [
        for (final leftover in leftovers)
          {'taskId': leftover.taskId, 'title': leftover.title},
      ],
      'openTasks': openTasks,
      'dueTasks': [for (final task in dueTasks) task['taskId']],
      'fitsAvailable': fitsAvailable,
      'categories': [
        for (final category in categories)
          {'id': category.id, 'name': category.name},
      ],
      'missedTasks': [
        for (final task in missedTasks)
          {'taskId': task.taskId, 'title': task.title},
      ],
      'goalsBehind': [
        for (final goal in goalsBehind)
          {
            'goal': goal.title,
            if (goal.count case (:final done, :final target, :final window))
              'count': {
                'done': done,
                'target': target,
                'periodDays': window.lengthInDays(planDate ?? clock.now()),
              },
            if (goal.task case final task?)
              'nextStep': {
                'taskId': task.meta.id,
                'title': goal.item,
                if (task.data.estimate case final estimate?
                    when estimate > Duration.zero)
                  'estimateMinutes': estimate.inMinutes,
              }
            else
              'habit': goal.item,
          },
      ],
      if (_leftOut.isNotEmpty) 'leftOut': [..._leftOut],
      if (draft case final draft?) 'unsavedDraft': _draftJson(draft),
      'planLive': planLive,
      'leaveAt': ?leaveAt?.toIso8601String(),
      'plan': plan == null
          ? null
          : {
              'planId': plan.id,
              'capacityMinutes': plan.capacityMinutes,
              'scheduledMinutes': plan.scheduledMinutes,
              'blocks': [
                for (final block in plan.data.plannedBlocks)
                  {
                    'id': block.id,
                    'title': block.title,
                    'taskId': block.taskId,
                    'eventId': ?block.eventId,
                    'start': block.startTime.toIso8601String(),
                    'end': block.endTime.toIso8601String(),
                    'type': block.type.name,
                    'state': block.state.name,
                  },
              ],
            },
    };
  }

  /// The day as the waiting draft's card would save it, and what the user
  /// took off it.
  Map<String, Object?> _draftJson(ChangeSetEntity draft) => {
    'blocks': [
      for (final block in planBlocksAfter(
        plan?.data.plannedBlocks ?? const [],
        draft.items,
      ))
        {
          'title': block.title,
          'taskId': block.taskId,
          'eventId': ?block.eventId,
          'start': block.startTime.toIso8601String(),
          'end': block.endTime.toIso8601String(),
          'type': block.type.name,
        },
    ],
    'userTookOff': [
      for (final gone in DayAgentPlanDrafts.setAsideIn(draft)) gone.title,
    ],
  };
}

/// Reads a [DayChatContext] for one planner wake.
class DayAgentChatContextService {
  new({
    required this.agentRepository,
    required this.journalDb,
    required this.settingsDb,
    this.goalsBehind,
  });

  final AgentRepository agentRepository;
  final JournalDb journalDb;
  final SettingsDb settingsDb;

  /// Reads today's [DayChatContext.goalsBehind].
  final List<DayGoalBehind> Function()? goalsBehind;

  /// The chat context of the day agent [agentId] for [planDate], answering
  /// the user turns [pendingMessageIds], around the current [plan] and the
  /// user's [openTasks].
  Future<DayChatContext> load({
    required String agentId,
    required DateTime planDate,
    required DateTime now,
    required List<String> pendingMessageIds,
    required DayPlanEntity? plan,
    ChangeSetEntity? draft,
    List<Map<String, Object?>> openTasks = const [],
    Set<String>? allowedCategoryIds,
    int? availableMinutes,
  }) async {
    final pendingIds = pendingMessageIds.toSet();
    final messages = await loadAgentChatMessages(
      agentRepository,
      agentId,
      limit: dayChatDialogueLimit + pendingIds.length,
    );
    return DayChatContext(
      pendingMessages: [
        for (final message in messages)
          if (pendingIds.contains(message.id)) message.text,
      ],
      dialogue: [
        for (final message in messages)
          if (!pendingIds.contains(message.id)) message,
      ],
      appointments: await _appointments(planDate),
      leftovers: await _leftovers(planDate, now),
      missedTasks: await _missedTasks(
        plan,
        planDate,
        now,
        allowedCategoryIds,
      ),
      goalsBehind: [
        if (localDay(planDate) == localDay(now))
          for (final goal in goalsBehind?.call() ?? const <DayGoalBehind>[])
            if (goal.task == null ||
                categoryAllowed(goal.task!.meta.categoryId, allowedCategoryIds))
              goal,
      ],
      openTasks: openTasks,
      categories: await _categories(allowedCategoryIds),
      availableMinutes: availableMinutes,
      preferredName: await _preferredName(),
      plan: plan,
      draft: draft,
      planDate: planDate,
      // Once its day has begun a plan is the one being lived, so the chat
      // proposes changes to it rather than redrafting it.
      planLive:
          plan != null &&
          (!localDay(planDate).isAfter(localDay(now)) ||
              plan.data.status is DayPlanStatusCommitted),
    );
  }

  /// See [DayChatContext.missedTasks]; none on any day but today.
  Future<List<({String taskId, String title})>> _missedTasks(
    DayPlanEntity? plan,
    DateTime planDate,
    DateTime now,
    Set<String>? allowed,
  ) async {
    final day = localDay(planDate);
    if (plan == null || day != localDay(now)) return const [];
    final recorded = await loadRecordedTimeInputs(
      journalDb,
      rangeStart: day,
      rangeEnd: DateTime(day.year, day.month, day.day + 1),
    );
    final missed = missedTaskIds(
      [
        for (final block in plan.data.plannedBlocks)
          if (block.state != PlannedBlockState.dropped &&
              block.state != PlannedBlockState.completed)
            (taskId: block.taskId, end: block.endTime),
      ],
      recordedTaskIds: {
        // No event is recorded on a task, so the Events flag makes no odds.
        for (final entry in recorded.resolve(eventsEnabled: false))
          ?entry.taskId,
      },
      now: now,
    );
    if (missed.isEmpty) return const [];
    final tasks = {
      for (final entity in await journalDb.getJournalEntitiesForIdsUnordered(
        missed.toSet(),
      ))
        if (entity is Task &&
            entity.meta.deletedAt == null &&
            !isClosedTask(entity) &&
            // It may have moved out of the planner's reach since it was planned.
            categoryAllowed(entity.meta.categoryId, allowed))
          entity.meta.id: entity.data.title,
    };
    return [
      for (final id in missed)
        if (tasks[id] case final title?) (taskId: id, title: title),
    ];
  }

  Future<List<({String title, DateTime start, DateTime end})>> _appointments(
    DateTime day,
  ) async {
    final entries = await journalDb.sortedCalendarEntries(
      rangeStart: DateTime(day.year, day.month, day.day),
      rangeEnd: DateTime(day.year, day.month, day.day + 1),
    );
    return [
      for (final entry in entries)
        if (entry is JournalEvent &&
            entry.meta.deletedAt == null &&
            !entry.isHeldFromModels &&
            entry.meta.dateTo.isAfter(entry.meta.dateFrom) &&
            entry.data.status != EventStatus.cancelled &&
            entry.data.status != EventStatus.postponed &&
            entry.data.status != EventStatus.rescheduled)
          (
            title: entry.data.title,
            start: entry.meta.dateFrom,
            end: entry.meta.dateTo,
          ),
    ]..sort((a, b) => a.start.compareTo(b.start));
  }

  /// The live, active categories in [allowed] (every one when it is null or
  /// empty), by name. Private ones follow this device's privacy toggle, as
  /// everywhere the user's categories are shown.
  Future<List<({String id, String name})>> _categories(
    Set<String>? allowed,
  ) async {
    final categories = await journalDb.getAllCategories();
    return [
      for (final category in categories)
        if (category.deletedAt == null &&
            category.active &&
            categoryAllowed(category.id, allowed))
          (id: category.id, name: category.name),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  Future<String?> _preferredName() async {
    final name = (await settingsDb.itemByKey(
      dailyOsUserNameSettingsKey,
    ))?.trim();
    return name == null || name.isEmpty ? null : name;
  }

  /// What the day before [planDate] left open — only once that day has
  /// begun, since a future day has nothing left over yet.
  Future<List<({String taskId, String title})>> _leftovers(
    DateTime planDate,
    DateTime now,
  ) async {
    final previous = DateTime(planDate.year, planDate.month, planDate.day - 1);
    if (previous.isAfter(now)) return const [];
    return dayLeftovers(
      agentRepository: agentRepository,
      journalDb: journalDb,
      day: previous,
    );
  }
}
