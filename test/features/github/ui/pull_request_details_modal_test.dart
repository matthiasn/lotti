import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/github/domain/pull_request_summary.dart';
import 'package:lotti/features/github/service/pull_request_summarizer.dart';
import 'package:lotti/features/github/state/github_providers.dart';
import 'package:lotti/features/github/ui/pull_request_details_modal.dart';
import 'package:lotti/features/github/ui/pull_request_image.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../pull_request_fixtures.dart';
import 'pull_request_image_test.dart' show onePixelPng;

void main() {
  const taskId = 'task-1';
  final now = prFixtureEpoch.add(const Duration(minutes: 3));
  const summary = PullRequestSummary(
    oneLiner: 'Tracks pull requests on tasks.',
    tldr: 'Links pull requests to tasks. Merged after one review round.',
  );
  final entry = prEntry(
    clock: {'a': 1},
    snapshot: prSnapshot(status: PullRequestStatus.merged).copyWith(
      mergedAt: prFixtureEpoch,
      additions: 444,
      deletions: 221,
      body: '## Why\n\nTasks should know their pull requests.',
    ),
  );

  late MockPullRequestSummarizer summarizer;
  // The refresh controller starts from the service's last observation.
  final service = MockPullRequestService();

  setUpAll(() {
    registerFallbackValue(FakeLaunchOptions());
  });

  setUp(() {
    summarizer = MockPullRequestSummarizer();
  });

  Future<void> pump(
    WidgetTester tester, {
    PullRequestEntry? shown,
    PullRequestSummary? summarized = summary,
    PullRequestSummaryOutcome? blocker,
    MockPullRequestImageFetcher? fetcher,
  }) async {
    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          SingleChildScrollView(
            child: PullRequestDetails(taskId: taskId, entry: shown ?? entry),
          ),
          overrides: [
            pullRequestSummaryProvider.overrideWith(
              (ref, id) => Stream.value(summarized),
            ),
            pullRequestSummarizerProvider.overrideWithValue(summarizer),
            pullRequestServiceProvider.overrideWithValue(service),
            pullRequestAutomaticSummaryBlockerProvider.overrideWith(
              (ref, id) => Stream.value(blocker),
            ),
            pullRequestHoldersProvider.overrideWith(
              (ref, pr) => Stream.value(const {taskId}),
            ),
            if (fetcher != null)
              pullRequestImageFetcherProvider.overrideWithValue(fetcher),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();
    });
  }

  testWidgets(
    'shows the title, status with size, the one-liner, the TL;DR and the '
    'description',
    (tester) async {
      await pump(tester);

      expect(find.text('#42 Track pull requests'), findsOneWidget);
      expect(
        find.textContaining(
          // As a screen reader hears it: the size's spoken label stands in
          // for its signs.
          'Merged ·\u00A03 min ago ·\u00A0444 lines added, 221 removed',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text(summary.oneLiner!), findsOneWidget);
      expect(find.text('TL;DR'), findsOneWidget);
      expect(find.text(summary.tldr), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
      expect(
        find.textContaining(
          'Tasks should know their pull requests.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text('Summarize again'), findsOneWidget);
    },
  );

  testWidgets('the description loads its images, for this task', (
    tester,
  ) async {
    const url = 'https://pub-example.r2.dev/shots/desktop-dark.png';
    final fetcher = MockPullRequestImageFetcher();
    when(() => fetcher.cached(any())).thenReturn(null);
    when(() => fetcher.fetch(url)).thenAnswer((_) async => onePixelPng);
    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          SingleChildScrollView(
            child: PullRequestDetails(
              taskId: taskId,
              entry: entry.copyWith(
                data: entry.data.copyWith(
                  snapshot: entry.data.snapshot!.copyWith(
                    body:
                        '## Screenshots\n\n'
                        '| Surface | Shot |\n|---|---|\n'
                        '| Desktop dark | ![desktop dark]($url) |',
                  ),
                ),
              ),
            ),
          ),
          overrides: [
            pullRequestSummaryProvider.overrideWith(
              (ref, id) => Stream.value(summary),
            ),
            pullRequestSummarizerProvider.overrideWithValue(summarizer),
            pullRequestServiceProvider.overrideWithValue(service),
            pullRequestAutomaticSummaryBlockerProvider.overrideWith(
              (ref, id) => Stream.value(null),
            ),
            pullRequestHoldersProvider.overrideWith(
              (ref, pr) => Stream.value(const {taskId}),
            ),
            pullRequestImageFetcherProvider.overrideWithValue(fetcher),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();
    });

    final image = tester.widget<PullRequestImage>(
      find.byType(PullRequestImage),
    );
    expect(image.taskId, taskId);
    // Bounded by the width the description has to lay out in — the card's
    // width within its inset; the text itself takes only what it needs —
    // because a table cell would give the image none.
    final details = find.byType(PullRequestDetails);
    final tokens = tester.element(details).designTokens;
    final bound = tester
        .widget<PullRequestDescriptionWidth>(
          find.byType(PullRequestDescriptionWidth),
        )
        .maxWidth;
    expect(bound, tester.getSize(details).width - 2 * tokens.spacing.step4);
    // And within a table row, the row's equal share: this one has two cells.
    expect(
      tester
          .widget<PullRequestDescriptionWidth>(
            find.byType(PullRequestDescriptionWidth),
          )
          .shares,
      {url: 2},
    );
    // The text is stretched to that width too, so the card stays as wide as
    // the summary's whatever the description takes.
    expect(bound, tester.getSize(find.byType(AgentMarkdownView)).width);
    // Decoded at its shown size, from the fetched bytes.
    final provider = tester.widget<Image>(find.byType(Image)).image;
    expect(
      ((provider as ResizeImage).imageProvider as MemoryImage).bytes,
      onePixelPng,
    );
    expect(find.textContaining('not loaded'), findsNothing);
    expect(find.text('Desktop dark'), findsOneWidget);
  });

  testWidgets('images written as HTML tags are shown, not their tags', (
    tester,
  ) async {
    const before = 'https://pub-example.r2.dev/shots/before.png';
    const after = 'https://pub-example.r2.dev/shots/after.png';
    final fetcher = MockPullRequestImageFetcher();
    when(() => fetcher.cached(any())).thenReturn(null);
    when(() => fetcher.fetch(any())).thenAnswer((_) async => onePixelPng);
    await pump(
      tester,
      shown: entry.copyWith(
        data: entry.data.copyWith(
          snapshot: entry.data.snapshot!.copyWith(
            body:
                '## Screenshots\n\n'
                '| Surface | Before | After |\n|---|---|---|\n'
                '| Desktop dark | <img src="$before" width="320"> '
                '| <img src="$after" width="320"> |',
          ),
        ),
      ),
      fetcher: fetcher,
    );

    final images = tester
        .widgetList<PullRequestImage>(find.byType(PullRequestImage))
        .toList();
    expect(images.map((image) => image.url), [before, after]);
    // The tag's width carried over, as GitHub shows it.
    expect(images.map((image) => image.width), [320, 320]);
    expect(find.textContaining('<img', findRichText: true), findsNothing);
    verify(() => fetcher.fetch(before)).called(1);
    verify(() => fetcher.fetch(after)).called(1);
  });

  testWidgets(
    'without a summary or a description it says so, and offers to summarize',
    (tester) async {
      await pump(
        tester,
        summarized: null,
        shown: entry.copyWith(
          data: entry.data.copyWith(
            snapshot: entry.data.snapshot!.copyWith(body: null),
          ),
        ),
      );

      expect(find.text('Not summarized yet.'), findsOneWidget);
      expect(
        find.text('This pull request has no description.'),
        findsOneWidget,
      );
      expect(find.text('Summarize'), findsOneWidget);
    },
  );

  for (final (blocker, why) in [
    (
      PullRequestSummaryOutcome.notAllowed,
      "Automatic summaries are off for this task's category. Tap Summarize "
          'to write one.',
    ),
    (
      PullRequestSummaryOutcome.noModel,
      "There's no model set up for this task's agent, so nothing can write "
          'the summary.',
    ),
    (
      PullRequestSummaryOutcome.coolingDown,
      "The summary couldn't be written. Try again.",
    ),
    (
      null,
      'A summary is written the next time this pull request is refreshed, '
          'or summarize it now.',
    ),
  ]) {
    testWidgets(
      'without a summary it says why: ${blocker?.name ?? 'next refresh'}',
      (tester) async {
        await pump(tester, summarized: null, blocker: blocker);

        expect(find.text('Not summarized yet.'), findsOneWidget);
        expect(find.text(why), findsOneWidget);
      },
    );
  }

  testWidgets(
    'with a summary there is no reason to give',
    (tester) async {
      await pump(tester, blocker: PullRequestSummaryOutcome.notAllowed);
      expect(
        find.textContaining('Automatic summaries are off'),
        findsNothing,
      );
    },
  );

  testWidgets('a pull request gone says only that it is not summarized', (
    tester,
  ) async {
    await pump(
      tester,
      summarized: null,
      blocker: PullRequestSummaryOutcome.missing,
    );
    expect(find.text('Not summarized yet.'), findsOneWidget);
    expect(find.textContaining('summary'), findsNothing);
  });

  for (final (outcome, toast) in [
    (PullRequestSummaryOutcome.stored, null),
    (PullRequestSummaryOutcome.upToDate, null),
    (
      PullRequestSummaryOutcome.noModel,
      "There's no model set up for this task's agent, so nothing can write "
          'the summary.',
    ),
    (
      PullRequestSummaryOutcome.failed,
      "The summary couldn't be written. Try again.",
    ),
    (PullRequestSummaryOutcome.busy, 'A summary is already being written.'),
  ]) {
    testWidgets(
      'summarizing asks as the user; ${outcome.name} '
      '${toast == null ? 'says nothing' : 'is told'}',
      (tester) async {
        when(
          () => summarizer.summarize(entry.id, manual: true),
        ).thenAnswer((_) async => outcome);
        await pump(tester);

        await tester.tap(find.byKey(PullRequestDetailsKeys.summarize));
        await tester.pump();
        await tester.pump();

        verify(() => summarizer.summarize(entry.id, manual: true)).called(1);
        if (toast == null) {
          expect(find.textContaining('summary'), findsNothing);
        } else {
          expect(find.text(toast), findsOneWidget);
        }
      },
    );
  }

  testWidgets('the row opens the details, and they open the pull request', (
    tester,
  ) async {
    final launcher = MockUrlLauncher();
    final original = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = original);
    when(() => launcher.launchUrl(any(), any())).thenAnswer((_) async => true);

    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showPullRequestDetailsModal(
                context,
                taskId: taskId,
                entry: entry,
              ),
              child: const Text('open'),
            ),
          ),
          overrides: [
            pullRequestSummaryProvider.overrideWith(
              (ref, id) => Stream.value(summary),
            ),
            pullRequestSummarizerProvider.overrideWithValue(summarizer),
            pullRequestServiceProvider.overrideWithValue(service),
            pullRequestHoldersProvider.overrideWith(
              (ref, pr) => Stream.value(const {taskId}),
            ),
          ],
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    });

    // The bar names the repository; the number leads the title.
    expect(find.text('matthiasn/lotti'), findsOneWidget);
    // Most of the window on a desktop surface, so a description's
    // screenshots sit side by side; the standard dialog is half of it.
    final surface = tester.getSize(find.byType(Scaffold).first).width;
    expect(
      tester.getSize(find.byType(PullRequestDetails)).width,
      greaterThan(surface * 0.7),
    );
    // The action at its own width, not the dialog's.
    final open = find.byKey(PullRequestDetailsKeys.openOnGitHub);
    expect(tester.getSize(open).width, lessThan(surface * 0.4));
    await tester.tap(open);
    await tester.pump();

    verify(
      () => launcher.launchUrl(
        'https://github.com/matthiasn/lotti/pull/42',
        any(),
      ),
    ).called(1);
  });

  testWidgets('on a phone the details are a bottom sheet', (tester) async {
    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showPullRequestDetailsModal(
                context,
                taskId: taskId,
                entry: entry,
              ),
              child: const Text('open'),
            ),
          ),
          mediaQueryData: phoneMediaQueryData,
          overrides: [
            pullRequestSummaryProvider.overrideWith(
              (ref, id) => Stream.value(summary),
            ),
            pullRequestSummarizerProvider.overrideWithValue(summarizer),
            pullRequestServiceProvider.overrideWithValue(service),
            pullRequestHoldersProvider.overrideWith(
              (ref, pr) => Stream.value(const {taskId}),
            ),
          ],
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    });

    final sheet = find.byWidgetPredicate((w) => w is WoltModalSheet);
    final modalType = tester
        .widget<WoltModalSheet<dynamic>>(sheet)
        .modalTypeBuilder!(tester.element(sheet));
    expect(modalType, isA<WoltBottomSheetType>());
  });

  for (final (layout, media) in [
    ('dialog', null),
    ('bottom sheet', phoneMediaQueryData),
  ]) {
    testWidgets(
      'scrolled to its end, the description clears the action bar in the '
      '$layout',
      (tester) async {
        final long = entry.copyWith(
          data: entry.data.copyWith(
            snapshot: entry.data.snapshot!.copyWith(
              body: [
                for (var i = 0; i < 40; i++) 'Paragraph $i of the description.',
                'The last line of the description.',
              ].join('\n\n'),
            ),
          ),
        );
        await withClock(Clock.fixed(now), () async {
          await tester.pumpWidget(
            makeTestableWidgetWithScaffold(
              Builder(
                builder: (context) => TextButton(
                  onPressed: () => showPullRequestDetailsModal(
                    context,
                    taskId: taskId,
                    entry: long,
                  ),
                  child: const Text('open'),
                ),
              ),
              mediaQueryData: media,
              overrides: [
                pullRequestSummaryProvider.overrideWith(
                  (ref, id) => Stream.value(summary),
                ),
                pullRequestSummarizerProvider.overrideWithValue(summarizer),
                pullRequestServiceProvider.overrideWithValue(service),
                pullRequestHoldersProvider.overrideWith(
                  (ref, pr) => Stream.value(const {taskId}),
                ),
              ],
            ),
          );
          await tester.tap(find.text('open'));
          await tester.pumpAndSettle();
        });

        final scrollable = find
            .ancestor(
              of: find.byType(PullRequestDetails),
              matching: find.byType(Scrollable),
            )
            .first;
        final position = tester.state<ScrollableState>(scrollable).position;
        expect(position.maxScrollExtent, greaterThan(0));
        position.jumpTo(position.maxScrollExtent);
        await tester.pumpAndSettle();

        final bar = tester.getRect(find.byType(DesignSystemModalActionBar));
        final description = tester.getRect(find.byType(AgentMarkdownView));
        // The whole description, its last line included, sits above the
        // bar that floats over the page, not behind it.
        expect(description.bottom, lessThanOrEqualTo(bar.top));
        expect(bar.height, greaterThan(0));
      },
    );
  }

  test('a pull request never read is opened by its reference', () {
    expect(
      pullRequestWebUrl(prEntry(clock: {'a': 1})),
      'https://github.com/matthiasn/lotti/pull/42',
    );
  });
}
