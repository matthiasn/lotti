import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_shutdown_service.dart';
import 'package:lotti/utils/daily_os_preferences_keys.dart';

/// How much of a day's planning chat a wake replays besides the turn it
/// answers.
const dayChatDialogueLimit = 20;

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
    this.availableMinutes,
    this.preferredName,
    this.plan,
  });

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

  /// The working minutes left in the day, before [appointments]; null when
  /// the day has none left to plan.
  final int? availableMinutes;

  /// The ids of [openTasks], in their order, whose estimates fit the time
  /// [availableMinutes] leaves once [appointments] are taken out: what a
  /// "plan my day" request drafts. Worked out here because the model, left
  /// to add up estimates itself, overfills the day. A blocked or unsized
  /// task is skipped, since neither can be placed with confidence.
  List<String> get fitsAvailable {
    final available = availableMinutes;
    if (available == null) return const [];
    var left = available;
    for (final appointment in appointments) {
      left -= appointment.end.difference(appointment.start).inMinutes;
    }
    final fits = <String>[];
    for (final task in openTasks) {
      if (task['blockedBy'] != null) continue;
      if (task['estimateMinutes'] case final int minutes when minutes <= left) {
        fits.add(task['taskId']! as String);
        left -= minutes;
      }
    }
    return fits;
  }

  /// The name the user asked to be addressed by (*Settings → Daily OS*),
  /// when they set one.
  final String? preferredName;

  /// The day plan as it stands, when there is one.
  final DayPlanEntity? plan;

  /// Whether the plan is committed, so changes go through a proposal.
  bool get planCommitted => plan?.data.status is DayPlanStatusCommitted;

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
      'fitsAvailable': fitsAvailable,
      'planCommitted': planCommitted,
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
    required this.shutdownService,
  });

  final AgentRepository agentRepository;
  final JournalDb journalDb;
  final SettingsDb settingsDb;
  final DayAgentShutdownService shutdownService;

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
      availableMinutes: availableMinutes,
      preferredName: await _preferredName(),
      plan: plan,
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
    final day = await shutdownService.shutdownDay(previous);
    return [
      for (final item in day.carryover)
        (taskId: item.taskId, title: item.title),
    ];
  }
}
