import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/github/service/pull_request_service.dart';
import 'package:lotti/features/github/state/github_providers.dart';
import 'package:lotti/features/github/ui/link_pull_request_item.dart';
import 'package:lotti/features/github/ui/link_pull_request_modal.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../pull_request_fixtures.dart';

void main() {
  const taskId = 'task-1';
  const url = 'https://github.com/penguins/habitat/pull/7';
  late MockPullRequestRepository repository;
  late MockPullRequestService service;
  late ProviderContainer container;

  setUp(() {
    repository = MockPullRequestRepository();
    service = MockPullRequestService();
    container = ProviderContainer(
      overrides: withServiceOverrides([
        pullRequestRepositoryProvider.overrideWithValue(repository),
        pullRequestServiceProvider.overrideWithValue(service),
        taskGitHubRepositoryProvider(
          taskId,
        ).overrideWith((ref) => Stream.value(null)),
      ]),
    );
    addTearDown(container.dispose);
    // The page keeps the intent alive; here a listener stands in for it.
    container.listen(taskFocusControllerProvider(taskId), (_, _) {});
  });

  /// Opens a sheet holding the row, as the Add sheet does, and taps the row.
  Future<void> tapRow(WidgetTester tester, {required bool tracks}) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: makeTestableWidget2(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => LinkPullRequestItem(taskId, tracks: tracks),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(
      find.text(tracks ? 'Link a pull request' : 'Pull request tracking'),
      findsOneWidget,
    );
    await tester.tap(find.byType(LinkPullRequestItem));
    await tester.pumpAndSettle();
    expect(find.byType(LinkPullRequestItem), findsNothing);
  }

  testWidgets('leads to the link sheet and scrolls to the section once a pull '
      'request is linked', (tester) async {
    when(
      () => service.linkPasted(taskId: taskId, input: url),
    ).thenAnswer((_) async => PullRequestLinked(prEntry(clock: {'a': 1})));
    await tapRow(tester, tracks: true);
    verifyNever(() => repository.track(any()));
    // Nothing to scroll to until one is linked.
    expect(container.read(taskFocusControllerProvider(taskId)), isNull);

    await tester.enterText(find.byKey(LinkPullRequestKeys.urlField), url);
    await tester.pump();
    await tester.tap(find.byKey(LinkPullRequestKeys.linkButton));
    await tester.pumpAndSettle();

    expect(find.byKey(LinkPullRequestKeys.urlField), findsNothing);
    final intent = container.read(taskFocusControllerProvider(taskId));
    expect(intent?.target, TaskFocusTarget.pullRequests);
    expect(intent?.taskId, taskId);
  });

  testWidgets('asks for no scroll when the link sheet is closed', (
    tester,
  ) async {
    await tapRow(tester, tracks: true);

    Navigator.of(
      tester.element(find.byKey(LinkPullRequestKeys.urlField)),
    ).pop();
    await tester.pumpAndSettle();

    expect(container.read(taskFocusControllerProvider(taskId)), isNull);
  });

  testWidgets('turns tracking on first where the task does not track pull '
      'requests yet', (tester) async {
    when(() => repository.track(taskId)).thenAnswer((_) async => true);

    await tapRow(tester, tracks: false);

    verify(() => repository.track(taskId)).called(1);
    expect(find.byKey(LinkPullRequestKeys.urlField), findsOneWidget);
  });

  testWidgets('opens no link sheet when tracking could not be turned on', (
    tester,
  ) async {
    when(() => repository.track(taskId)).thenAnswer((_) async => false);

    await tapRow(tester, tracks: false);

    expect(find.byKey(LinkPullRequestKeys.urlField), findsNothing);
    expect(container.read(taskFocusControllerProvider(taskId)), isNull);
  });
}
