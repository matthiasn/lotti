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
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_leftovers.dart';
import 'package:lotti/utils/daily_os_preferences_keys.dart';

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
  });

  /// The day this chat plans; with none, nothing counts as due.
  final DateTime? planDate;

  /// The open tasks of [openTasks] due on [planDate] or before it, in that
  /// order: the day's non-negotiables, which go in every plan the chat
  /// drafts without being asked for, unless the user set one aside.
  List<Map<String, Object?>> get dueTasks {
    final day = planDate;
    if (day == null) return const [];
    final end = localDay(day);
    return [
      for (final task in openTasks)
        if (task['due'] case final String due)
          if (DateTime.tryParse(due) case final parsed?
              when !localDay(parsed.toLocal()).isAfter(end))
            task,
    ];
  }

  /// The user's words this wake answers, oldest first.
  final List<String> pendingMessages;

  /// The conversation before them, oldest first.
  final List<AgentChatMessage> dialogue;

  /// The day's events that are still on, by start.
  final List<({String title, DateTime start, DateTime end})> appointments;

  /// Open tasks the previous day planned or had due.
  final List<({String taskId, String title})> leftovers;

  /// The user's open work — overdue and due first, then in progress — with
  /// estimates, as the capture wake's task corpus carries it: what the
  /// planner plans from when the user names nothing, and sizes blocks by.
  final List<Map<String, Object?>> openTasks;

  /// The categories a task the planner creates may go in, by name: the
  /// live, active ones this agent may touch.
  final List<({String id, String name})> categories;

  /// The working minutes left in the day, before [appointments]; null when
  /// the day has none left to plan.
  final int? availableMinutes;

  /// What a "plan my day" request drafts: first every unblocked task of
  /// [dueTasks], whether the day has room or not (an unsized one for
  /// [dueTaskDefaultMinutes]), then the ids of the rest of [openTasks], in
  /// their order, whose estimates fit the time [availableMinutes] leaves
  /// once [appointments] and the due work are taken out. Worked out here
  /// because the model, left to add up estimates itself, overfills the
  /// day. Beyond the due work, a blocked or unsized task is skipped, since
  /// neither can be placed with confidence.
  List<String> get fitsAvailable {
    // A closed day reports 0: its plan must stay empty, due work or not.
    final available = availableMinutes;
    if (available == null || available <= 0) return const [];
    var left = available;
    for (final appointment in appointments) {
      left -= appointment.end.difference(appointment.start).inMinutes;
    }
    final fits = <String>[];
    for (final task in dueTasks) {
      if (task['blockedBy'] != null) continue;
      fits.add(task['taskId']! as String);
      left -= switch (task['estimateMinutes']) {
        final int minutes => minutes,
        _ => dueTaskDefaultMinutes,
      };
    }
    for (final task in openTasks) {
      if (fits.contains(task['taskId'])) continue;
      if (task['blockedBy'] != null) continue;
      if (task['estimateMinutes'] case final int minutes when minutes <= left) {
        fits.add(task['taskId']! as String);
        left -= minutes;
      }
    }
    return fits;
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
    final blocks = [
      for (final block in all)
        if (block['taskId'] is String) block,
    ];
    final said = [
      for (final text in pendingMessages) _words(text),
      for (final message in dialogue)
        if (message.role == AgentChatRole.user) _words(message.text),
    ];
    // Due work needs no asking: it goes in unless the user set it aside —
    // named it in the chat ("not the tax return today") — or it is blocked.
    final due = {for (final task in dueTasks) task['taskId']};
    final planned = {for (final block in blocks) block['taskId']};
    final missing = [
      if ((availableMinutes ?? 0) > 0)
        for (final task in dueTasks)
          if (task['blockedBy'] == null &&
              !planned.contains(task['taskId']) &&
              !said.any((words) => _names(words, _words(task['title']))))
            '"${task['title']}"',
    ];
    if (missing.isNotEmpty) {
      return 'Error: ${missing.join(', ')} is due by this day and missing '
          'from the draft. Due work goes in every plan unless the user set '
          'it aside in this chat: place it — at its estimate, or '
          '$dueTaskDefaultMinutes minutes when it has none — and call '
          'draft_day_plan again. When the day cannot hold everything, keep '
          'the due work and say in your reply what does not fit.';
    }
    final fits = fitsAvailable.toSet();
    final unasked = [
      for (final block in blocks)
        if (!due.contains(block['taskId']) &&
            (named
                ? !_quotes(said, _words(block['userWords'])) ||
                      !_names(_words(block['userWords']), _titleOf(block))
                : !fits.contains(block['taskId'])))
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
      'planLive': planLive,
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
                    'start': block.startTime.toIso8601String(),
                    'end': block.endTime.toIso8601String(),
                    'type': block.type.name,
                    'state': block.state.name,
                  },
              ],
            },
    };
  }
}

/// Reads a [DayChatContext] for one planner wake.
class DayAgentChatContextService {
  new({
    required this.agentRepository,
    required this.journalDb,
    required this.settingsDb,
  });

  final AgentRepository agentRepository;
  final JournalDb journalDb;
  final SettingsDb settingsDb;

  /// The chat context of the day agent [agentId] for [planDate], answering
  /// the user turns [pendingMessageIds], around the current [plan] and the
  /// user's [openTasks].
  Future<DayChatContext> load({
    required String agentId,
    required DateTime planDate,
    required DateTime now,
    required List<String> pendingMessageIds,
    required DayPlanEntity? plan,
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
      openTasks: openTasks,
      categories: await _categories(allowedCategoryIds),
      availableMinutes: availableMinutes,
      preferredName: await _preferredName(),
      plan: plan,
      planDate: planDate,
      // Once its day has begun a plan is the one being lived, so the chat
      // proposes changes to it rather than redrafting it.
      planLive:
          plan != null &&
          (!localDay(planDate).isAfter(localDay(now)) ||
              plan.data.status is DayPlanStatusCommitted),
    );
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
