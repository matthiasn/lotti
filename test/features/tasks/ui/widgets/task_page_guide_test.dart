import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/tasks/ui/widgets/task_page_guide.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  TaskPageGuide? guide() => container.read(taskPageGuideProvider);
  TaskPageGuideController controller() =>
      container.read(taskPageGuideProvider.notifier);

  Widget first(BuildContext _) => const Text('first');
  Widget second(BuildContext _) => const Text('second');

  group('TaskPageGuideController', () {
    test('no guide stands on any task until one is shown', () {
      expect(guide(), isNull);
    });

    test('show stands the guide on its task, drawn by its builder', () {
      controller().show(taskId: 'task-1', builder: first);

      expect(guide()?.taskId, 'task-1');
      expect(guide()?.builder, first);
    });

    test('a second guide takes the place of the first', () {
      controller()
        ..show(taskId: 'task-1', builder: first)
        ..show(taskId: 'task-2', builder: second);

      expect(guide()?.taskId, 'task-2');
      expect(guide()?.builder, second);
    });

    test('dismiss takes the guide off its own task', () {
      controller()
        ..show(taskId: 'task-1', builder: first)
        ..dismiss('task-1');

      expect(guide(), isNull);
    });

    test('a dismissal for another task leaves the guide standing, so a late '
        'one never removes its successor', () {
      controller()
        ..show(taskId: 'task-2', builder: second)
        ..dismiss('task-1');

      expect(guide()?.taskId, 'task-2');
    });

    test('dismissing with no guide standing changes nothing', () {
      controller().dismiss('task-1');

      expect(guide(), isNull);
    });
  });

  group('watchTaskPageGuide', () {
    /// Pumps a probe for [taskId] that renders its guide, or "none", and
    /// counts its builds.
    Future<List<int>> pumpProbe(WidgetTester tester, String taskId) async {
      final builds = [0];
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Consumer(
              builder: (context, ref, _) {
                builds[0]++;
                final guide = watchTaskPageGuide(ref, taskId);
                return guide == null
                    ? const Text('none')
                    : Builder(builder: guide.builder);
              },
            ),
          ),
        ),
      );
      return builds;
    }

    testWidgets('gives a page its own guide and follows it leaving', (
      tester,
    ) async {
      await pumpProbe(tester, 'task-1');
      expect(find.text('none'), findsOneWidget);

      controller().show(taskId: 'task-1', builder: first);
      await tester.pump();
      expect(find.text('first'), findsOneWidget);

      controller().dismiss('task-1');
      await tester.pump();
      expect(find.text('none'), findsOneWidget);
    });

    testWidgets("a guide on another task is not this page's, and does not "
        'rebuild it', (tester) async {
      final builds = await pumpProbe(tester, 'task-1');
      expect(builds.single, 1);

      controller().show(taskId: 'task-2', builder: second);
      await tester.pump();

      expect(find.text('none'), findsOneWidget);
      expect(find.text('second'), findsNothing);
      expect(builds.single, 1);
    });
  });
}
