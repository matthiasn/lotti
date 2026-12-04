// What the front agent's turn asks the app to look up; each result becomes a
// valid destination for the rest of the turn.

import 'package:lotti/features/front_agent/model/front_pull_requests.dart';
import 'package:lotti/features/front_agent/model/front_routing_index.dart';

/// Finds open tasks for a phrase the index does not show; the rows it
/// returns become valid destinations for the rest of the turn.
typedef FrontCorpusMatcher = Future<List<FrontIndexRow>> Function(
  String phrase,
);

/// Lists the open tasks in one due window — today, overdue, upcoming, or
/// all of them — narrowed to the categories the query names; the rows
/// become valid destinations for the rest of the turn.
typedef FrontDueTaskLister = Future<FrontDueTasks> Function(
  FrontDueQuery query,
);

/// Sums the time logged in one period, per category, inside the turn's
/// scope — the categories the query names by name, the rest as one — and
/// lists the tasks it went to, which become valid destinations for the rest
/// of the turn.
typedef FrontLoggedTimeSummarizer = Future<FrontLoggedTime> Function(
  FrontTimeQuery query,
);

/// Lists every task completed or rejected in one window of days inside the
/// turn's scope, narrowed to the categories named; the rows become valid
/// destinations for the rest of the turn.
typedef FrontClosedTaskLister = Future<FrontClosedTasks> Function(
  FrontPullRequestQuery window,
  Set<String> categoryIds,
);

/// Counts the pull requests opened and merged in one window of days
/// through the tasks inside the turn's scope, from what the device stores.
typedef FrontPullRequestSummarizer = Future<FrontPullRequests> Function(
  FrontPullRequestQuery query,
);
