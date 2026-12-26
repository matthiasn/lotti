import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/design_system/components/badges/design_system_badge.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/speech/state/recording_origin.dart';
import 'package:lotti/features/speech/ui/widgets/recording/strip/recording_strip_leading.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'strip_test_bench.dart';

void main() {
  group('isOnRecordingOrigin', () {
    const origin = RecordingOrigin(route: '/tasks/task-1');

    for (final (route, expected) in [
      ('/tasks/task-1', true),
      ('/tasks/task-1/', true),
      ('/tasks/task-1?tab=checklist', true),
      ('/tasks/task-2', false),
      ('/tasks', false),
      ('/calendar', false),
    ]) {
      test('$route is ${expected ? '' : 'not '}the origin', () {
        expect(isOnRecordingOrigin(route, origin), expected);
      });
    }

    test('the root route survives normalisation', () {
      expect(
        isOnRecordingOrigin('/', const RecordingOrigin(route: '/')),
        isTrue,
      );
    });

    test('no origin is never here', () {
      expect(isOnRecordingOrigin('/tasks/task-1', null), isFalse);
    });
  });

  group('RecordingStripLeading', () {
    late StripBench bench;

    setUp(() => bench = StripBench());
    tearDown(() => bench.dispose());

    Future<void> pump(WidgetTester tester) => bench.pump(
      tester,
      const Center(child: RecordingStripLeading()),
    );

    Finder back() => find.byKey(RecordingStripLeading.backKey);

    testWidgets('away from the origin it is the way back: ← alone in a '
        'full tap target, named for where it goes', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      await bench.startTake(tester);

      expect(find.byIcon(LottiIcons.back), findsOneWidget);
      expect(find.byType(Text), findsNothing);
      expect(
        tester.getSize(back()),
        Size.square(tester.element(back()).designTokens.spacing.step9),
      );
      expect(
        find.bySemanticsLabel('Back to ${stripSubject.data.title}'),
        findsOneWidget,
      );
      final node = tester.getSemantics(back());
      expect(node.value, 'Recording for');
      expect(node.flagsCollection.isLiveRegion, isTrue);

      await tester.tap(back());
      await tester.pump();
      await tester.pump();
      verify(() => bench.nav.beamToNamed(stripSubjectRoute)).called(1);
      semantics.dispose();
    });

    testWidgets('paused, a reader hears so', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      await bench.startTake(tester);
      await bench.recorder.pause();
      await tester.pump();

      expect(tester.getSemantics(back()).value, 'Paused');
      semantics.dispose();
    });

    testWidgets('on the origin it is the red dot, labelled "Recording here", '
        'and not a button', (tester) async {
      bench.route = stripSubjectRoute;
      await pump(tester);
      await bench.startTake(tester);

      expect(find.byType(Text), findsNothing);
      expect(find.bySemanticsLabel('Recording here'), findsOneWidget);
      expect(find.byType(DesignSystemBadge), findsOneWidget);
      expect(back(), findsNothing);
      expect(find.byIcon(LottiIcons.back), findsNothing);
    });

    testWidgets('paused on the origin: the pause glyph, labelled '
        '"Paused here"', (tester) async {
      bench.route = stripSubjectRoute;
      await pump(tester);
      await bench.startTake(tester);
      await bench.recorder.pause();
      await tester.pump();

      expect(find.bySemanticsLabel('Paused here'), findsOneWidget);
      expect(find.byIcon(LottiIcons.pause), findsOneWidget);
      expect(find.byType(DesignSystemBadge), findsNothing);
    });

    testWidgets('it follows the route on screen: arriving at the origin '
        'turns the way back into "here", and leaving turns it back', (
      tester,
    ) async {
      await pump(tester);
      await bench.startTake(tester);
      expect(back(), findsOneWidget);

      bench.route = stripSubjectRoute;
      await tester.pump();
      expect(find.bySemanticsLabel('Recording here'), findsOneWidget);
      expect(back(), findsNothing);

      bench.route = '/journal';
      await tester.pump();
      expect(back(), findsOneWidget);
    });

    testWidgets('a voice note reads "Voice note" and is never a button, '
        'wherever the user is', (tester) async {
      await pump(tester);
      await bench.startTake(tester, voiceNote: true, route: '/journal');

      expect(find.bySemanticsLabel('Voice note'), findsOneWidget);
      expect(back(), findsNothing);

      bench.route = '/journal';
      await tester.pump();
      expect(find.bySemanticsLabel('Voice note'), findsOneWidget);
    });

    testWidgets('a subject deleted mid-take reads as a voice note, with no '
        'way back', (tester) async {
      when(
        () => bench.db.journalEntityById(stripSubjectId),
      ).thenAnswer((_) async => null);
      await pump(tester);
      await bench.startTake(tester);

      expect(find.bySemanticsLabel('Voice note'), findsOneWidget);
      expect(back(), findsNothing);
    });

    testWidgets('a take on a month, which is no entry, has its way back', (
      tester,
    ) async {
      final monthId = tunnelMonthNotesId(DateTime(2026, 11));
      when(
        () => bench.db.journalEntityById(monthId),
      ).thenAnswer((_) async => null);
      await pump(tester);
      const november = '/tunnel?months=2026-11';
      await bench.startTake(tester, subjectId: monthId, route: november);

      expect(back(), findsOneWidget);
      expect(find.bySemanticsLabel('Voice note'), findsNothing);

      // All months have one path, and only one of them is where it started.
      bench.route = '/tunnel?months=2026-10';
      await tester.pump();
      expect(back(), findsOneWidget);
      bench.route = november;
      await tester.pump();
      expect(back(), findsNothing);
      expect(find.bySemanticsLabel('Recording here'), findsOneWidget);
    });

    testWidgets('a subject with no words to name it by still has its way '
        'back', (tester) async {
      when(() => bench.db.journalEntityById(stripSubjectId)).thenAnswer(
        (_) async =>
            stripSubject.copyWith(data: stripSubject.data.copyWith(title: '')),
      );
      await pump(tester);
      await bench.startTake(tester);

      expect(back(), findsOneWidget);
      expect(find.bySemanticsLabel('Voice note'), findsNothing);
    });

    testWidgets('a take with no origin names its subject but offers no '
        'way back', (tester) async {
      await pump(tester);
      await bench.recorder.record(linkedId: stripSubjectId);
      await tester.pump();
      await tester.pump();

      expect(back(), findsNothing);
      expect(find.byType(DesignSystemBadge), findsOneWidget);
      expect(
        find.bySemanticsLabel(stripSubject.data.title),
        findsOneWidget,
      );
    });
  });
}
