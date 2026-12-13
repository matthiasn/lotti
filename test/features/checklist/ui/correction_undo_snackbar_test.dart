import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/checklist/services/correction_capture_service.dart';
import 'package:lotti/features/checklist/ui/correction_undo_snackbar.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../test_helper.dart';

void main() {
  final expiredDate = DateTime(2024, 3, 15);
  final content = find.byType(CorrectionUndoSnackbarContent);
  final listener = find.byType(CorrectionCaptureToastListener);

  PendingCorrection edit({
    String before = 'Buy bred',
    String after = 'Buy bread',
  }) => PendingCorrection(before: before, after: after, createdAt: clock.now());

  group('CorrectionUndoSnackbarContent', () {
    Future<void> pumpCorrection(WidgetTester tester, DateTime createdAt) =>
        tester.pumpWidget(
          WidgetTestBench(
            child: Scaffold(
              body: CorrectionUndoSnackbarContent(
                pending: PendingCorrection(
                  before: 'test flight',
                  after: 'TestFlight',
                  createdAt: createdAt,
                ),
                onUndo: () {},
              ),
            ),
          ),
        );

    void expectCountdown(WidgetTester tester, int seconds, double fraction) {
      final messages = tester.element(content).messages;
      expect(
        find.text(messages.correctionExamplePending(seconds)),
        findsOneWidget,
      );
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(fraction, 0.001));
    }

    testWidgets('counts down to zero while keeping Cancel in place', (
      tester,
    ) async {
      await pumpCorrection(tester, clock.now());
      expect(find.text('"test flight" → "TestFlight"'), findsOneWidget);
      final cancel = find.text(
        tester.element(content).messages.correctionExampleCancel,
      );
      final initialRect = tester.getRect(cancel);
      expectCountdown(tester, 5, 1);

      await tester.pump(const Duration(milliseconds: 1500));
      expectCountdown(tester, 4, 0.7);
      expect(tester.getRect(cancel), initialRect);

      await tester.pump(const Duration(seconds: 3));
      expectCountdown(tester, 1, 0.1);
      await tester.pump(const Duration(milliseconds: 500));
      expectCountdown(tester, 0, 0);
      expect(tester.getRect(cancel), initialRect);
    });

    testWidgets(
      'a late toast starts with only the remaining time and progress',
      (tester) async {
        await pumpCorrection(
          tester,
          clock.now().subtract(const Duration(milliseconds: 2500)),
        );
        expectCountdown(tester, 3, 0.5);

        // Unmount while both the ticker and the refresh timer are active.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(kCorrectionSaveDelay);
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('an expired toast still shows the edit but has no bar', (
      tester,
    ) async {
      await pumpCorrection(tester, expiredDate);
      final messages = tester.element(content).messages;
      expect(find.text(messages.correctionExamplePending(0)), findsOneWidget);
      expect(find.text('"test flight" → "TestFlight"'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });
  });

  group('CorrectionCaptureToastListener', () {
    Future<CorrectionCaptureNotifier> pumpListener(
      WidgetTester tester, {
      GlobalKey<ScaffoldMessengerState>? messengerKey,
      bool active = true,
    }) async {
      await tester.pumpWidget(
        WidgetTestBench(
          child: TickerMode(
            enabled: active,
            child: ScaffoldMessenger(
              key: messengerKey,
              child: const Scaffold(
                body: CorrectionCaptureToastListener(child: SizedBox.shrink()),
              ),
            ),
          ),
        ),
      );
      return ProviderScope.containerOf(
        tester.element(listener),
        listen: false,
      ).read(correctionCaptureProvider.notifier);
    }

    testWidgets(
      'shows the correction once through the nearest scoped messenger',
      (tester) async {
        final detailsMessengerKey = GlobalKey<ScaffoldMessengerState>();
        final notifier = await pumpListener(
          tester,
          messengerKey: detailsMessengerKey,
        );
        notifier.setPending(pending: edit(), onSave: () async {});
        await tester.pump();

        expect(content, findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(detailsMessengerKey),
            matching: find.text('"Buy bred" → "Buy bread"'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('tapping Cancel dismisses the toast and prevents saving', (
      tester,
    ) async {
      final notifier = await pumpListener(tester);
      var saves = 0;
      notifier.setPending(
        pending: edit(),
        onSave: () async {
          saves++;
        },
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(
        find.text(tester.element(content).messages.correctionExampleCancel),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(content, findsNothing);
      await tester.pump(kCorrectionSaveDelay);
      expect(saves, 0);
    });

    testWidgets('a new edit replaces the visible correction without queueing', (
      tester,
    ) async {
      final notifier = await pumpListener(tester);
      final saves = <String>[];
      notifier.setPending(
        pending: edit(),
        onSave: () async => saves.add('first'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('"Buy bred" → "Buy bread"'), findsOneWidget);

      notifier.setPending(
        pending: edit(before: 'Get melk', after: 'Get milk'),
        onSave: () async => saves.add('second'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.text('"Buy bred" → "Buy bread"'), findsNothing);
      expect(find.text('"Get melk" → "Get milk"'), findsOneWidget);

      await tester.pump(kCorrectionSaveDelay);
      expect(saves, ['second']);
    });

    testWidgets('ignores corrections while its tab is inactive', (
      tester,
    ) async {
      final notifier = await pumpListener(tester, active: false);
      var saves = 0;
      notifier.setPending(
        pending: edit(),
        onSave: () async {
          saves++;
        },
      );
      await tester.pump();
      expect(content, findsNothing);
      await tester.pump(kCorrectionSaveDelay);
      expect(saves, 1);
    });

    testWidgets('does not suppress an independent global toast', (
      tester,
    ) async {
      final detailsMessengerKey = GlobalKey<ScaffoldMessengerState>();

      final notifier = await pumpListener(
        tester,
        messengerKey: detailsMessengerKey,
      );

      tester
          .stateList<ScaffoldMessengerState>(
            find.byType(ScaffoldMessenger),
          )
          .singleWhere((state) => state != detailsMessengerKey.currentState)
          .showSnackBar(
            const SnackBar(content: Text('Global action succeeded')),
          );
      notifier.setPending(pending: edit(), onSave: () async {});
      await tester.pump();

      expect(find.text('Global action succeeded'), findsOneWidget);
      expect(find.byType(CorrectionUndoSnackbarContent), findsOneWidget);
    });
  });
}
