import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';

/// Whether [task] still has work in it: neither done nor rejected.
bool goalTaskIsOpen(Task task) => switch (task.data.status) {
  TaskDone() || TaskRejected() => false,
  _ => true,
};

/// The open tasks among those serving a goal, the next step first: by due
/// date, soonest first, then the tasks without one, newest first. An empty
/// list is the cue for the coach to suggest a step.
///
/// Derived, never stored: a second device linking another task, or the user
/// finishing one, reorders the list without anything to reconcile.
List<Task> goalOpenTasks(Iterable<Task> tasks) =>
    tasks.where(goalTaskIsOpen).toList()..sort(_nextFirst);

/// The finished tasks among those serving a goal, latest first.
List<Task> goalDoneTasks(Iterable<Task> tasks) =>
    tasks.where((task) => task.data.status is TaskDone).toList()..sort(
      (a, b) => b.data.status.createdAt.compareTo(a.data.status.createdAt),
    );

int _nextFirst(Task a, Task b) {
  final dueA = a.data.due;
  final dueB = b.data.due;
  if (dueA != null && dueB != null && dueA != dueB) {
    return dueA.compareTo(dueB);
  }
  if ((dueA == null) != (dueB == null)) return dueA != null ? -1 : 1;
  final byCreation = b.meta.createdAt.compareTo(a.meta.createdAt);
  // The id settles an exact tie, so two devices agree on the same task.
  return byCreation != 0 ? byCreation : a.meta.id.compareTo(b.meta.id);
}
