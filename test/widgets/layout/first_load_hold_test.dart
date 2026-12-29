import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/widgets/layout/first_load_hold.dart';

class _Ready extends Notifier<bool> {
  @override
  bool build() => false;

  // ignore: use_setters_to_change_properties, reads as an event in the tests
  void answer({required bool ready}) => state = ready;
}

final _ready = NotifierProvider<_Ready, bool>(_Ready.new);

void main() {
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester, {String subject = 'a'}) =>
      tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: FirstLoadHold(
              subject: subject,
              ready: _ready,
              loading: const Text('loading'),
              child: Text('page $subject'),
            ),
          ),
        ),
      );

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  void expectHeld() {
    expect(find.text('loading'), findsOneWidget);
    expect(find.textContaining('page'), findsNothing);
  }

  void expectOpen(String subject) {
    expect(find.text('page $subject'), findsOneWidget);
    expect(find.text('loading'), findsNothing);
  }

  testWidgets('opens once everything is read, and a reload does not close it', (
    tester,
  ) async {
    await pump(tester);
    expectHeld();

    container.read(_ready.notifier).answer(ready: true);
    await tester.pump();
    expectOpen('a');

    container.read(_ready.notifier).answer(ready: false);
    await tester.pump();
    expectOpen('a');
  });

  testWidgets('opens after its limit when a read does not end', (tester) async {
    await pump(tester);
    await tester.pump(
      FirstLoadHold.limit - const Duration(milliseconds: 1),
    );
    expectHeld();

    await tester.pump(const Duration(milliseconds: 1));
    expectOpen('a');
  });

  testWidgets('another subject is a first load again, with its own limit', (
    tester,
  ) async {
    await pump(tester);
    await tester.pump(FirstLoadHold.limit);
    expectOpen('a');

    await pump(tester, subject: 'b');
    expectHeld();
    await tester.pump(FirstLoadHold.limit);
    expectOpen('b');
  });
}
