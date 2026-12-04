import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/ui/task_document_restore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late MockTaskDocumentRepository repository;

  /// What each call to the helper returned, in order.
  late List<bool> results;

  void stub(TaskDocumentWriteStatus status) => when(
    () => repository.restore(
      versionId: any(named: 'versionId'),
      baseVersionId: any(named: 'baseVersionId'),
    ),
  ).thenAnswer((_) async => (status: status, version: null));

  setUp(() {
    repository = MockTaskDocumentRepository();
    results = [];
  });

  /// Pumps a button that restores version-1 over [baseVersionId].
  Future<void> pump(
    WidgetTester tester, {
    String? baseVersionId = 'version-2',
  }) => tester.pumpWidget(
    makeTestableWidgetWithScaffold(
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => results.add(
            await restoreTaskDocumentVersion(
              context,
              repository,
              versionId: 'version-1',
              baseVersionId: baseVersionId,
            ),
          ),
          child: const Text('restore'),
        ),
      ),
    ),
  );

  Future<void> restore(WidgetTester tester) async {
    await tester.tap(find.text('restore'));
    await tester.pump();
    await tester.pump();
  }

  DesignSystemToast toast(WidgetTester tester) =>
      tester.widget<DesignSystemToast>(find.byType(DesignSystemToast));

  testWidgets('asks the repository to restore the version over the one the '
      'document shows', (tester) async {
    stub(TaskDocumentWriteStatus.written);
    await pump(tester);

    await restore(tester);

    verify(
      () => repository.restore(
        versionId: 'version-1',
        baseVersionId: 'version-2',
      ),
    ).called(1);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('passes on that the document shows no version', (tester) async {
    stub(TaskDocumentWriteStatus.written);
    await pump(tester, baseVersionId: null);

    await restore(tester);

    verify(
      () => repository.restore(versionId: 'version-1', baseVersionId: null),
    ).called(1);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a written restore answers true and says so, as a success', (
    tester,
  ) async {
    stub(TaskDocumentWriteStatus.written);
    await pump(tester);

    await restore(tester);

    expect(results, [true]);
    expect(toast(tester).title, 'Version restored');
    expect(toast(tester).tone, DesignSystemToastTone.success);
    await tester.pump(const Duration(seconds: 5));
  });

  for (final (status, message) in [
    (
      TaskDocumentWriteStatus.stale,
      'A newer version arrived meanwhile. Look at it, then restore again.',
    ),
    (TaskDocumentWriteStatus.missing, "That didn't save — please try again."),
    (TaskDocumentWriteStatus.failed, "That didn't save — please try again."),
  ]) {
    testWidgets('a restore that comes back ${status.name} answers false and '
        'says why, as an error', (tester) async {
      stub(status);
      await pump(tester);

      await restore(tester);

      expect(results, [false]);
      expect(toast(tester).title, message);
      expect(toast(tester).tone, DesignSystemToastTone.error);
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testWidgets('says nothing until the write has come back', (tester) async {
    final pending = Completer<TaskDocumentWriteResult>();
    when(
      () => repository.restore(
        versionId: any(named: 'versionId'),
        baseVersionId: any(named: 'baseVersionId'),
      ),
    ).thenAnswer((_) => pending.future);
    await pump(tester);

    await restore(tester);
    expect(find.byType(DesignSystemToast), findsNothing);
    expect(results, isEmpty);

    pending.complete((status: TaskDocumentWriteStatus.written, version: null));
    await tester.pump();
    await tester.pump();
    expect(find.byType(DesignSystemToast), findsOneWidget);
    expect(results, [true]);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets("a second restore replaces the first one's toast rather than "
      'queueing behind it', (tester) async {
    stub(TaskDocumentWriteStatus.stale);
    await pump(tester);
    await restore(tester);

    stub(TaskDocumentWriteStatus.written);
    await restore(tester);
    await tester.pump(const Duration(milliseconds: 500));

    expect(results, [false, true]);
    expect(find.text('Version restored'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  group('Undo', () {
    final restored = taskDocumentVersionEntry(number: 3, id: 'version-3');

    /// Every restore is written, as the next version, `version-3`.
    void stubWritten() =>
        when(
          () => repository.restore(
            versionId: any(named: 'versionId'),
            baseVersionId: any(named: 'baseVersionId'),
          ),
        ).thenAnswer(
          (_) async =>
              (status: TaskDocumentWriteStatus.written, version: restored),
        );

    Future<void> undo(WidgetTester tester) async {
      // The toast has slid in before its button is pressed.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('Undo'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('a written restore offers Undo on its toast, counting down', (
      tester,
    ) async {
      stubWritten();
      await pump(tester);

      await restore(tester);

      expect(toast(tester).action?.label, 'Undo');
      expect(toast(tester).countdownDuration, isNotNull);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('Undo puts back the version the document showed, over the '
        'one just written', (tester) async {
      stubWritten();
      await pump(tester);
      await restore(tester);

      await undo(tester);

      verify(
        () => repository.restore(
          versionId: 'version-2',
          baseVersionId: 'version-3',
        ),
      ).called(1);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('the undo says how it went, and offers no Undo of its own', (
      tester,
    ) async {
      stubWritten();
      await pump(tester);
      await restore(tester);

      await undo(tester);

      expect(toast(tester).title, 'Version restored');
      expect(toast(tester).action, isNull);
      expect(toast(tester).countdownDuration, isNull);
      // The helper answered once: the undo is not the caller's restore.
      expect(results, [true]);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('an undo refused because yet another version landed says so', (
      tester,
    ) async {
      stubWritten();
      await pump(tester);
      await restore(tester);
      stub(TaskDocumentWriteStatus.stale);

      await undo(tester);

      expect(
        toast(tester).title,
        'A newer version arrived meanwhile. Look at it, then restore again.',
      );
      expect(toast(tester).tone, DesignSystemToastTone.error);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('Undo works once: a second tap while the first write runs '
        'starts no second restore', (tester) async {
      stubWritten();
      await pump(tester);
      await restore(tester);
      final pending = Completer<TaskDocumentWriteResult>();
      when(
        () => repository.restore(
          versionId: 'version-2',
          baseVersionId: 'version-3',
        ),
      ).thenAnswer((_) => pending.future);
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Undo'));
      await tester.pump();
      // Still on screen while the write runs.
      await tester.tap(find.text('Undo'), warnIfMissed: false);
      await tester.pump();

      verify(
        () => repository.restore(
          versionId: 'version-2',
          baseVersionId: 'version-3',
        ),
      ).called(1);
      pending.complete((
        status: TaskDocumentWriteStatus.written,
        version: restored,
      ));
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('an undo whose write throws says it did not save, instead '
        'of failing unheard', (tester) async {
      stubWritten();
      await pump(tester);
      await restore(tester);
      when(
        () => repository.restore(
          versionId: any(named: 'versionId'),
          baseVersionId: any(named: 'baseVersionId'),
        ),
      ).thenThrow(Exception('the database is closed'));

      await undo(tester);

      expect(tester.takeException(), isNull);
      expect(toast(tester).title, "That didn't save — please try again.");
      expect(toast(tester).tone, DesignSystemToastTone.error);
      expect(toast(tester).action, isNull);
      await tester.pump(const Duration(seconds: 5));
    });

    for (final status in [
      TaskDocumentWriteStatus.stale,
      TaskDocumentWriteStatus.missing,
      TaskDocumentWriteStatus.failed,
    ]) {
      testWidgets('a restore that comes back ${status.name} has nothing to '
          'undo', (tester) async {
        stub(status);
        await pump(tester);

        await restore(tester);

        expect(toast(tester).action, isNull);
        expect(find.text('Undo'), findsNothing);
        await tester.pump(const Duration(seconds: 5));
      });
    }

    testWidgets('a restore over a document that showed no version has '
        'nothing to go back to, and offers no Undo', (tester) async {
      stubWritten();
      await pump(tester, baseVersionId: null);

      await restore(tester);

      expect(toast(tester).title, 'Version restored');
      expect(toast(tester).action, isNull);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a written restore that comes back without its version '
        'offers no Undo', (tester) async {
      stub(TaskDocumentWriteStatus.written);
      await pump(tester);

      await restore(tester);

      expect(toast(tester).title, 'Version restored');
      expect(toast(tester).action, isNull);
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
