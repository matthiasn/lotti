import 'dart:convert';

import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_reconcile_models.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_reads.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_corpus_service.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:lotti/features/tasks/repository/task_dependency_resolver.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:lotti/utils/day_agent_capture_helpers.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Task creation seam for plan blocks the user turns into tasks.
typedef DayAgentTaskFactory = Future<Task?> Function({
  required String title,
  required String categoryId,
  required DateTime now,
  int? estimateMinutes,
  DateTime? due,
  String? profileId,
  String? id,
});

/// The day agent's view of the user's tasks: the bounded corpus a wake is
/// shown and the `match_to_corpus` lookup, both delegated to
/// [DayAgentCorpusService].
class DayAgentCaptureService {
  new({
    required AgentRepository agentRepository,
    required JournalDb journalDb,
    required Fts5Db fts5Db,
    required this.domainLogger,
  }) : _corpus = DayAgentCorpusService(
         journalDb: journalDb,
         fts5Db: fts5Db,
         reads: DayAgentCaptureReads(agentRepository: agentRepository),
       );

  /// Structured logger.
  final DomainLogger domainLogger;

  final DayAgentCorpusService _corpus;

  /// Executes `match_to_corpus`, the one tool this service owns.
  Future<DayAgentDirectToolResult> executeTool({
    required String agentId,
    required String threadId,
    required String runKey,
    required String toolName,
    required Map<String, dynamic> args,
  }) async {
    try {
      if (toolName != DayAgentToolNames.matchToCorpus) {
        throw DayAgentCaptureException('unknown tool "$toolName"');
      }
      final matches = await matchToCorpus(
        agentId: agentId,
        phrase: _requiredString(args, 'phrase'),
        categoryHint: _optionalString(args['categoryHint']),
      );
      return DayAgentDirectToolResult.success({
        'candidates': [for (final match in matches) match.toJson()],
        'best': matches.isEmpty ? null : matches.first.toJson(),
      });
    } on DayAgentCaptureException catch (e) {
      return DayAgentDirectToolResult.failure(e.message);
    } catch (e, s) {
      domainLogger.error(
        LogDomain.agentWorkflow,
        e,
        message: 'day-agent corpus tool failed',
        stackTrace: s,
      );
      return DayAgentDirectToolResult.failure(e.toString());
    }
  }

  /// Builds the bounded task corpus a wake is shown; see
  /// [DayAgentCorpusService].
  Future<List<Map<String, Object?>>> buildTaskCorpusSnapshot({
    required Set<String> allowedCategoryIds,
    required DateTime day,
    int limit = DayAgentCorpusService.maxCorpusTasks,
    TaskDependencyResolver? dependencyResolver,
  }) => _corpus.buildTaskCorpusSnapshot(
    allowedCategoryIds: allowedCategoryIds,
    day: day,
    limit: limit,
    dependencyResolver: dependencyResolver,
  );

  /// Finds existing tasks that may match a phrase; see
  /// [DayAgentCorpusService].
  Future<List<DayAgentCorpusMatch>> matchToCorpus({
    required String agentId,
    required String phrase,
    String? categoryHint,
  }) => _corpus.matchToCorpus(
    agentId: agentId,
    phrase: phrase,
    categoryHint: categoryHint,
  );
}

/// JSON-string result for direct day-agent tools.
class DayAgentDirectToolResult {
  const new _({
    required this.success,
    required this.output,
  });

  /// Successful result.
  factory success(Map<String, Object?> data) {
    return DayAgentDirectToolResult._(
      success: true,
      output: const JsonEncoder.withIndent('  ').convert(data),
    );
  }

  /// Failed result.
  factory failure(String error) {
    return DayAgentDirectToolResult._(
      success: false,
      output: 'Error: $error',
    );
  }

  /// Whether the tool completed successfully.
  final bool success;

  /// Tool response text.
  final String output;
}

/// Validation failure for a day-agent tool's arguments.
class DayAgentCaptureException implements Exception {
  /// Creates a validation failure.
  const new(this.message);

  /// User/model-visible message.
  final String message;
}

String _requiredString(Map<String, dynamic> args, String key) {
  final value = _optionalString(args[key]);
  if (value == null) {
    throw DayAgentCaptureException('$key must not be empty');
  }
  return value;
}

String? _optionalString(Object? value) {
  if (value is! String) return null;
  return blankToNull(value);
}

/// The due date a `dueAnchor` names — `today`, `tomorrow` or an ISO-8601
/// date-time — relative to [now]; null for none. Throws
/// [DayAgentCaptureException] for anything else.
DateTime? dueFromAnchor(String? raw, DateTime now) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  final due = switch (trimmed.toLowerCase()) {
    'today' => endOfDay(now),
    'tomorrow' => endOfDay(now.dateOnly.addCalendarDays(1)),
    _ => _parseDueDate(trimmed),
  };
  if (due == null) {
    // Surfacing this as a structured failure (rather than silently dropping
    // the anchor) keeps a malformed `dueAnchor` from becoming an undated
    // task.
    throw DayAgentCaptureException(
      'dueAnchor must be "today", "tomorrow", or a valid ISO-8601 '
      'date-time; got "$raw"',
    );
  }
  return due;
}

// DateTime.tryParse normalizes impossible dates. Check the original calendar
// fields before an explicit offset can shift the result to a different day.
final _isoCalendarDate = RegExp(r'^([+-]?\d{4,6})-?(\d\d)-?(\d\d)(?=[ T]|$)');

DateTime? _parseDueDate(String value) {
  final fields = _isoCalendarDate.firstMatch(value);
  if (fields == null) return null;
  final year = int.parse(fields[1]!);
  final month = int.parse(fields[2]!);
  final day = int.parse(fields[3]!);
  // Midnight UTC can be outside Dart's range even when the instant after
  // applying the supplied offset is representable.
  // Extreme six-digit years can wrap in Dart's microsecond conversion.
  // Leave the exact boundary instant to the offset-aware parser.
  if (year < -271821 || year > 275760) return null;
  final leap = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
  final lastDay = switch (month) {
    2 => leap ? 29 : 28,
    4 || 6 || 9 || 11 => 30,
    >= 1 && <= 12 => 31,
    _ => 0,
  };
  if (day < 1 || day > lastDay) return null;
  return DateTime.tryParse(value);
}

/// The production [DayAgentTaskFactory]: an open task through
/// [PersistenceLogic.createTaskEntry].
Future<Task?> defaultDayAgentTaskFactory({
  required String title,
  required String categoryId,
  required DateTime now,
  int? estimateMinutes,
  DateTime? due,
  String? profileId,
  String? id,
}) {
  return getIt<PersistenceLogic>().createTaskEntry(
    id: id,
    data: TaskData(
      status: TaskStatus.open(
        id: _uuid.v4(),
        createdAt: now,
        utcOffset: now.timeZoneOffset.inMinutes,
      ),
      title: title,
      statusHistory: const [],
      dateTo: now,
      dateFrom: now,
      estimate: Duration(minutes: estimateMinutes ?? 0),
      due: due,
      profileId: profileId,
    ),
    entryText: EntryText(plainText: title, markdown: title),
    categoryId: categoryId,
  );
}
