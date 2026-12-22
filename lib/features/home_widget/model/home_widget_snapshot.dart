import 'package:flutter/foundation.dart';

/// One task row of the "tasks due" home screen widget.
@immutable
class HomeWidgetTask {
  const new({required this.id, required this.overdue, required this.title});

  final String id;
  final bool overdue;
  final String title;

  Map<String, Object?> toJson() => {
    'id': id,
    'overdue': overdue,
    'title': title,
  };
}

/// What the widgets show on one calendar day.
@immutable
class HomeWidgetDay {
  const new({
    required this.day,
    required this.tasks,
    required this.dueCount,
    required this.overdueCount,
    required this.habitsDone,
    required this.habitsTotal,
    this.more,
  });

  /// `yyyy-MM-dd` the counts are for.
  final String day;

  /// The tasks due longest, at most as many as the widget has rows for.
  /// Empty unless the user lets widgets show task titles: without them the
  /// widgets draw counts only, and no single task leaves the app.
  final List<HomeWidgetTask> tasks;

  /// Every open task due on or before [day], the overdue ones included.
  final int dueCount;

  /// How many of [dueCount] were due before [day].
  final int overdueCount;
  final int habitsDone;
  final int habitsTotal;

  /// The localized "+2 more" line, when [tasks] leaves some out.
  final String? more;

  Map<String, Object?> toJson() => {
    'day': day,
    'tasks': [for (final task in tasks) task.toJson()],
    'dueCount': dueCount,
    'overdueCount': overdueCount,
    'habitsDone': habitsDone,
    'habitsTotal': habitsTotal,
    'more': ?more,
  };
}

/// Everything the home screen widgets show, written as one JSON document into
/// the storage the app shares with the widget extension. That storage is read
/// outside the app, so it holds counts and, only if the user opted in, titles:
/// never entry text.
@immutable
class HomeWidgetSnapshot {
  const new({
    required this.days,
    required this.labels,
    this.enabled = true,
  });

  /// Today and tomorrow. The widget draws the one for the day it is, so the
  /// first look after midnight has numbers without the app having run, and it
  /// says so instead of showing an older day's numbers as today's.
  final List<HomeWidgetDay> days;

  /// Widget strings in the app's language, keyed by the names the widget reads.
  final Map<String, String> labels;

  /// False while the user has the widgets switched off: there are no [days]
  /// then, and the widgets say where to switch them on.
  final bool enabled;

  Map<String, Object?> toJson() => {
    'days': [for (final day in days) day.toJson()],
    'labels': labels,
    if (!enabled) 'enabled': false,
  };
}
