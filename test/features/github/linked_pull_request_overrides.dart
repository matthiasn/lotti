import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/features/github/service/pull_request_service.dart';
import 'package:lotti/features/github/state/github_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks/mocks.dart';
import 'pull_request_fixtures.dart';

/// Links one pull request to task [taskId] in a widget test that shows the
/// task's page but is not about GitHub: its row refreshes from nowhere.
List<Override> linkedPullRequestOverrides(String taskId) {
  registerFallbackValue(prEntry(clock: {'a': 1}));
  final service = MockPullRequestService();
  when(
    () => service.refresh(any()),
  ).thenAnswer((_) async => PullRequestRefreshed(prSnapshot()));
  return [
    taskPullRequestsProvider(taskId).overrideWithValue([
      prEntry(clock: {'a': 1}, snapshot: prSnapshot()),
    ]),
    pullRequestServiceProvider.overrideWithValue(service),
    pullRequestHoldersProvider.overrideWith(
      (ref, pr) => Stream.value(const {}),
    ),
  ];
}
