import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/home_widget/model/home_widget_link.dart';

void main() {
  HomeWidgetLink? parse(String url) => HomeWidgetLink.parse(Uri.parse(url));

  test('each capture button has its own link', () {
    for (final kind in CaptureKind.values) {
      final link = parse('lotti://capture/${kind.name}?homeWidget');
      expect((link! as CaptureLink).kind, kind);
    }
  });

  test('a task row names its task, the header names the list', () {
    expect((parse('lotti://tasks/abc?homeWidget')! as TasksLink).taskId, 'abc');
    expect((parse('lotti://tasks?homeWidget')! as TasksLink).taskId, isNull);
  });

  test('the habits widget opens the habits', () {
    expect(parse('lotti://habits?homeWidget'), isA<HabitsLink>());
  });

  test('anything else leads nowhere', () {
    expect(HomeWidgetLink.parse(null), isNull);
    expect(parse('https://tasks/abc'), isNull);
    expect(parse('lotti://capture/video'), isNull);
    expect(parse('lotti://capture'), isNull);
    expect(parse('lotti://settings'), isNull);
  });
}
