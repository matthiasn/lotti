import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/home_widget/model/home_widget_snapshot.dart';

void main() {
  test('the JSON the widget reads leaves out what it was not given', () {
    const snapshot = HomeWidgetSnapshot(
      days: [
        HomeWidgetDay(
          day: '2024-03-15',
          tasks: [
            HomeWidgetTask(id: 'a', overdue: true, title: 'Count the chicks'),
            HomeWidgetTask(id: 'b', overdue: false, title: 'Order herring'),
          ],
          dueCount: 5,
          overdueCount: 1,
          habitsDone: 1,
          habitsTotal: 3,
          more: '+3 more',
        ),
        HomeWidgetDay(
          day: '2024-03-16',
          tasks: [],
          dueCount: 0,
          overdueCount: 0,
          habitsDone: 0,
          habitsTotal: 3,
        ),
      ],
      labels: {'due': 'Tasks due'},
    );

    expect(snapshot.toJson(), {
      'days': [
        {
          'day': '2024-03-15',
          'tasks': [
            {'id': 'a', 'overdue': true, 'title': 'Count the chicks'},
            {'id': 'b', 'overdue': false, 'title': 'Order herring'},
          ],
          'dueCount': 5,
          'overdueCount': 1,
          'habitsDone': 1,
          'habitsTotal': 3,
          'more': '+3 more',
        },
        {
          'day': '2024-03-16',
          'tasks': <Object?>[],
          'dueCount': 0,
          'overdueCount': 0,
          'habitsDone': 0,
          'habitsTotal': 3,
        },
      ],
      'labels': {'due': 'Tasks due'},
    });
  });

  test('switched off, it says so and carries no day', () {
    const snapshot = HomeWidgetSnapshot(
      days: [],
      labels: {'off': 'Turn on widgets in Lotti'},
      enabled: false,
    );

    expect(snapshot.toJson(), {
      'days': <Object?>[],
      'labels': {'off': 'Turn on widgets in Lotti'},
      'enabled': false,
    });
  });
}
