import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/tasks/state/task_goal_ports.dart';

void main() {
  test('until the goals feature is wired, a task serves no goal and offers '
      'no editor', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final sub = container.listen(taskGoalsProvider('task-1'), (_, _) {});
    addTearDown(sub.close);

    expect(await container.read(taskGoalsProvider('task-1').future), isEmpty);
    expect(container.read(taskGoalEditorProvider), isNull);
  });
}
