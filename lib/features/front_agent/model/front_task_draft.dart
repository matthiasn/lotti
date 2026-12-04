import 'package:flutter/foundation.dart';
import 'package:lotti/classes/task.dart';

/// The longest title a draft keeps.
const int frontTaskTitleMaxLength = 200;

/// The longest instructions a draft keeps.
const int frontTaskInstructionsMaxLength = 4000;

/// The largest estimate a draft accepts, in minutes: a working fortnight.
const int frontTaskMaxEstimateMinutes = 80 * 60;

/// How far back a dictated timer may start, in minutes: one day.
const int frontTaskMaxStartedMinutesAgo = 24 * 60;

/// The status a task can be made in: what the user can choose before it is
/// made. Blocked, on hold and the closed statuses are left to the task
/// page — the first two ask a reason, and nothing is made done.
enum FrontTaskStart {
  open('OPEN'),
  groomed('GROOMED'),
  inProgress('IN PROGRESS');

  const FrontTaskStart(this.dbStatus);

  /// The status as `taskStatusFromString` reads it.
  final String dbStatus;
}

/// What is generated for a task made from the user's words, once it is
/// made: each a skill run on the words filed under it, in the background.
enum FrontTaskExtra {
  /// Cover art, drawn from the words and set as the task's cover.
  coverArt,

  /// A coding prompt, written from the words and filed under the task.
  codingPrompt;

  /// The extras a record stored, in the enum's order; a name this build
  /// does not know is left out.
  static Set<FrontTaskExtra> fromNames(Object? names) => {
    if (names is List)
      for (final extra in values)
        if (names.contains(extra.name)) extra,
  };
}

/// What the user set on an inbox item before making it a task: its status,
/// its priority, its due day (none for no due day) and whether cover art is
/// generated for it. Seeded from what the router read from their words
/// ([FrontTaskChoices.of]), so a tap on create alone makes the task as she
/// understood it.
@immutable
class FrontTaskChoices {
  const FrontTaskChoices({
    required this.start,
    required this.priority,
    this.due,
    this.coverArt = false,
  });

  /// What [draft] says, or the defaults for a task made of bare words:
  /// open, medium priority, no due day, no cover art.
  factory FrontTaskChoices.of(FrontTaskDraft? draft) => FrontTaskChoices(
    start: draft?.status ?? FrontTaskStart.open,
    priority: draft?.priority ?? TaskPriority.p2Medium,
    due: draft?.due,
    coverArt: draft?.coverArt ?? false,
  );

  final FrontTaskStart start;
  final TaskPriority priority;

  /// A local calendar day.
  final DateTime? due;

  /// Whether cover art is generated for the task once it is made.
  final bool coverArt;

  FrontTaskChoices copyWith({
    FrontTaskStart? start,
    TaskPriority? priority,
    DateTime? Function()? due,
    bool? coverArt,
  }) => FrontTaskChoices(
    start: start ?? this.start,
    priority: priority ?? this.priority,
    due: due == null ? this.due : due(),
    coverArt: coverArt ?? this.coverArt,
  );

  @override
  bool operator ==(Object other) =>
      other is FrontTaskChoices &&
      other.start == start &&
      other.priority == priority &&
      other.due == due &&
      other.coverArt == coverArt;

  @override
  int get hashCode => Object.hash(start, priority, due, coverArt);
}

/// The task a `new` segment would become, as the router read it from the
/// user's words: every field the agent fills at creation. What the draft
/// leaves out — and the project, checklist and agent's proposals — stays
/// for the user to set on the task page.
///
/// [startedAt] is absolute: a dictated "started ten minutes ago" is
/// resolved against the routing turn's clock — the `<current_local_time>`
/// the model counted back from — so neither a slow inference nor a tap
/// hours later moves when the user said the work began.
class FrontTaskDraft {
  const FrontTaskDraft({
    required this.title,
    this.instructions,
    this.categoryId,
    this.priority,
    this.due,
    this.estimate,
    this.inProgress = false,
    this.startedAt,
    this.followsUpTaskId,
    this.start,
    this.coverArt = false,
  });

  final String title;

  /// What to do and how, from the user's words: the task's body.
  final String? instructions;
  final String? categoryId;
  final TaskPriority? priority;

  /// A local calendar day.
  final DateTime? due;
  final Duration? estimate;

  /// Whether the user said the work is in progress: the task is made
  /// in progress, with no timer — a status is not a start.
  final bool inProgress;

  /// When the work began: set, the task is in progress and a timer runs
  /// from here. Only a start the user said, or a timer they asked for,
  /// sets it.
  final DateTime? startedAt;

  /// The task this one follows up on: linked `followsUp` when it is made.
  final String? followsUpTaskId;

  /// The status the user chose before it was made; null where they chose
  /// none, and [status] follows the words. Only [withChoices] sets it, on
  /// the draft handed straight to the maker — never one that is stored.
  final FrontTaskStart? start;

  /// Whether the user asked for cover art with the task: generated from
  /// their words once the task is made.
  final bool coverArt;

  /// The status it is made in: the one chosen, else in progress when the
  /// words say so or a timer runs, else open.
  FrontTaskStart get status =>
      start ??
      (inProgress || startedAt != null
          ? FrontTaskStart.inProgress
          : FrontTaskStart.open);

  /// Whether the words set any of the status, priority, due day or cover
  /// art — what she can say she heard, rather than defaults she filled in.
  bool get namesChoices =>
      start != null ||
      priority != null ||
      due != null ||
      inProgress ||
      startedAt != null ||
      coverArt;

  /// This draft as the user set it up: their status, priority, due day and
  /// cover art over what the words said. A timer runs only in a task made in
  /// progress — one chosen open is not being worked on.
  FrontTaskDraft withChoices(FrontTaskChoices choices) => FrontTaskDraft(
    title: title,
    instructions: instructions,
    categoryId: categoryId,
    priority: choices.priority,
    due: choices.due,
    estimate: estimate,
    inProgress: choices.start == FrontTaskStart.inProgress,
    startedAt: choices.start == FrontTaskStart.inProgress ? startedAt : null,
    followsUpTaskId: followsUpTaskId,
    start: choices.start,
    coverArt: choices.coverArt,
  );

  /// Reads the model's `task` object. Null without a title; any other field
  /// the model got wrong is left out rather than failing the dispatch — a
  /// misheard due date must not lose the task. [categoryExists] decides
  /// which category ids stand, [followUpExists] which task ids a follow-up
  /// may name; [now] is the routing turn's clock.
  static FrontTaskDraft? fromModel(
    Map<String, dynamic> args, {
    required bool Function(String id) categoryExists,
    required DateTime now,
    bool Function(String taskId)? followUpExists,
  }) {
    final title = _text(args['title'], frontTaskTitleMaxLength);
    if (title == null) return null;
    // The index lists a category as `category:<id>`, and Mistral Large 4
    // copies the prefix along; likewise `task:<id>` below.
    final categoryId = _text(args['categoryId'], 200)?.replaceFirst(
      RegExp('^category:'),
      '',
    );
    final minutesAgo = _intIn(
      args['startedMinutesAgo'],
      0,
      frontTaskMaxStartedMinutesAgo,
    );
    final followsUp = _text(
      args['followsUpTaskId'],
      200,
    )?.replaceFirst(RegExp('^task:'), '');
    final estimate = _intIn(
      args['estimateMinutes'],
      1,
      frontTaskMaxEstimateMinutes,
    );
    return FrontTaskDraft(
      title: title,
      instructions: _text(args['instructions'], frontTaskInstructionsMaxLength),
      categoryId: categoryId != null && categoryExists(categoryId)
          ? categoryId
          : null,
      priority: _priority(args['priority']),
      due: _day(args['due']),
      estimate: estimate == null ? null : Duration(minutes: estimate),
      inProgress: args['inProgress'] == true,
      startedAt: minutesAgo == null
          ? null
          : now.subtract(Duration(minutes: minutesAgo)),
      followsUpTaskId:
          followsUp != null && (followUpExists?.call(followsUp) ?? false)
          ? followsUp
          : null,
      coverArt: args['coverArt'] == true,
    );
  }

  Map<String, Object?> toJson() => {
    'title': title,
    if (instructions != null) 'instructions': instructions,
    if (categoryId != null) 'categoryId': categoryId,
    if (priority != null) 'priority': priority!.short,
    if (due != null) 'due': _isoDay(due!),
    if (estimate != null) 'estimateMinutes': estimate!.inMinutes,
    if (inProgress) 'inProgress': true,
    if (startedAt != null) 'startedAt': startedAt!.toUtc().toIso8601String(),
    if (followsUpTaskId != null) 'followsUpTaskId': followsUpTaskId,
    if (coverArt) 'coverArt': true,
  };

  /// Reads a stored draft; null when it is not one [toJson] wrote.
  static FrontTaskDraft? fromJson(Object? json) {
    if (json is! Map) return null;
    final title = json['title'];
    if (title is! String || title.isEmpty) return null;
    final estimate = json['estimateMinutes'];
    return FrontTaskDraft(
      title: title,
      instructions: _string(json['instructions']),
      categoryId: _string(json['categoryId']),
      priority: _priority(json['priority']),
      due: _day(json['due']),
      estimate: estimate is int ? Duration(minutes: estimate) : null,
      inProgress: json['inProgress'] == true,
      startedAt: switch (json['startedAt']) {
        final String iso => DateTime.tryParse(iso)?.toLocal(),
        _ => null,
      },
      followsUpTaskId: _string(json['followsUpTaskId']),
      coverArt: json['coverArt'] == true,
    );
  }
}

String? _string(Object? value) => value is String ? value : null;

String? _text(Object? value, int maxLength) {
  if (value is! String) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return trimmed.length <= maxLength
      ? trimmed
      : trimmed.substring(0, maxLength);
}

int? _intIn(Object? value, int min, int max) {
  final number = value is num ? value.round() : null;
  return number != null && number >= min && number <= max ? number : null;
}

TaskPriority? _priority(Object? value) => value is String
    ? TaskPriority.values
          .where((p) => p.short == value.trim().toUpperCase())
          .firstOrNull
    : null;

final RegExp _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

DateTime? _day(Object? value) {
  final match = value is String ? _isoDate.firstMatch(value.trim()) : null;
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final date = DateTime(year, month, day);
  // DateTime rolls 2026-02-30 over into March: such a day was never said.
  return date.month == month && date.day == day ? date : null;
}

String _isoDay(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';
