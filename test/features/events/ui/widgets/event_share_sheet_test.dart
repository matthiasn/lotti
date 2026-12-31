import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/ui/widgets/event_share_options.dart';
import 'package:lotti/features/events/ui/widgets/event_share_preview.dart';
import 'package:lotti/features/events/ui/widgets/event_share_sheet.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../event_share_fixtures.dart';
import '../event_share_ui_bench.dart';

final Finder _button = find.byType(DesignSystemButton).last;

bool _canShare(WidgetTester tester) =>
    tester.widget<DesignSystemButton>(_button).onPressed != null;

void main() {
  testWidgets('what is ticked is what is made, and only after the button', (
    tester,
  ) async {
    final bench = EventShareBench(tester);
    await bench.open();
    expect(find.text('Share summary'), findsOneWidget);
    expect(find.textContaining('pages · 4 photos'), findsOneWidget);
    expect(bench.made, isEmpty);
    expect(bench.origins, isEmpty);

    await bench.tap(_button);

    expect(bench.made.single.format, EventShareFormat.pdf);
    expect(bench.made.single.title, 'Waddle Launch Gala');
    expect(bench.made.single.photos.toSet(), {
      'quay-1',
      'quay-2',
      'square-2',
      'hall-1',
    });
    expect(bench.origins.single!.width, greaterThan(100));
    // It has closed and says where the file is.
    expect(find.byType(EventShareSheet), findsNothing);
    expect(find.text('Saved: Gala.pdf'), findsOneWidget);
  });

  testWidgets('a story is made of the same choice', (tester) async {
    final bench = EventShareBench(tester);
    await bench.open();
    await bench.tap(find.text('Story').last);
    expect(find.textContaining(RegExp(r'^0:\d\d · 4 photos$')), findsOneWidget);
    await bench.tap(_button);
    expect(bench.made.single.format, EventShareFormat.story);
  });

  testWidgets('the button names what the device does with it', (tester) async {
    final isMobile = platform.isMobile;
    addTearDown(() => platform.isMobile = isMobile);
    for (final (mobile, label) in [(true, 'Share…'), (false, 'Save…')]) {
      platform.isMobile = mobile;
      final bench = EventShareBench(tester);
      await bench.open();
      expect(find.text(label), findsWidgets);
      await bench.tap(find.byTooltip('Close'));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('backing out of the dialog leaves the sheet as it was', (
    tester,
  ) async {
    final bench = EventShareBench(tester)
      ..outcome = (isDone: false, name: null);
    await bench.open();
    await bench.tap(_button);
    expect(bench.origins, hasLength(1));
    expect(find.byType(EventShareSheet), findsOneWidget);
    expect(_canShare(tester), isTrue);
    expect(find.textContaining('Saved'), findsNothing);
  });

  testWidgets('a failure is said in the sheet and can be tried again', (
    tester,
  ) async {
    final bench = EventShareBench(tester)..hold = Completer();
    await bench.open();
    await bench.tap(_button);
    expect(_canShare(tester), isFalse, reason: 'it is busy');
    expect(
      tester
          .widget<DesignSystemProgressBar>(find.byType(DesignSystemProgressBar))
          .value,
      0.5,
    );

    bench.hold!.completeError(const FileSystemException('disk full'));
    await bench.settle();
    expect(find.text("That didn't work. Try again."), findsOneWidget);
    verify(
      () => bench.logger.error(
        LogDomain.persistence,
        any<Object>(that: isA<FileSystemException>()),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'eventShare',
      ),
    ).called(1);

    bench.hold = null;
    await bench.tap(_button);
    expect(bench.made, hasLength(1));
    expect(find.byType(EventShareSheet), findsNothing);
  });

  testWidgets('pages that cannot be laid out are not a silent spinner', (
    tester,
  ) async {
    final bench = EventShareBench(tester);
    await bench.open(read: () => Future.error(StateError('no memory')));
    expect(find.text("That didn't work. Try again."), findsOneWidget);
    expect(_canShare(tester), isFalse);
  });

  testWidgets('closed while the files are made, nothing goes out', (
    tester,
  ) async {
    final bench = EventShareBench(tester)..hold = Completer();
    await bench.open();
    await bench.tap(_button);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await bench.settle();
    expect(find.byType(EventShareSheet), findsNothing);

    bench.hold!.complete();
    await bench.settle();
    expect(bench.wasCancelled, isTrue);
    expect(bench.origins, isEmpty);
  });

  testWidgets('closed by accident, it opens again as it was left', (
    tester,
  ) async {
    final bench = EventShareBench(tester);
    await bench.open();
    await bench.tap(find.text('Your report'));
    await bench.tap(find.byTooltip('Close'));
    expect(find.byType(EventShareSheet), findsNothing);
    await bench.show();
    final switches = tester.widget<EventShareSwitches>(
      find.byType(EventShareSwitches),
    );
    expect(switches.choice.hasReport, isFalse);
  });

  testWidgets('numbers its stops as the pages do, without what is unreadable', (
    tester,
  ) async {
    final source = EventShareSource(
      title: 'Gala',
      when: 'Thu',
      stops: [
        for (final (name, place) in [('a', quay), ('b', hall)])
          EventShareStop([shareItem(name, photo: true, place: place)]),
      ],
    );
    for (final (isTorn, second) in [
      (false, findsOneWidget),
      (true, findsNothing),
    ]) {
      final bench = EventShareBench(tester);
      var count = 0;
      await bench.open(
        source: source,
        size: const Size(400, 1600),
        read: () async => isTorn && count++ == 0 ? null : bench.photo.clone(),
      );
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), second);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('with nothing in it there is nothing to share', (tester) async {
    final bench = EventShareBench(tester);
    await bench.open(
      source: const EventShareSource(
        title: 'Gala',
        when: 'Thu',
        report: 'A draft.',
        stops: [],
      ),
    );
    expect(_canShare(tester), isFalse);
    await bench.tap(find.text('Your report'));
    expect(_canShare(tester), isTrue);
  });

  testWidgets('without a connection the map is off, and says why', (
    tester,
  ) async {
    final bench = EventShareBench(tester);
    await bench.open(
      tiles: (_) => Future<Uint8List>.error(const SocketException('offline')),
    );
    expect(find.text('Needs a connection'), findsOneWidget);
    expect(_canShare(tester), isTrue);
  });

  testWidgets('on a wide window the pages are beside the list', (tester) async {
    await EventShareBench(tester).open(size: const Size(1400, 900));
    final list = tester.getRect(find.byType(EventShareSwitches));
    final pages = tester.getRect(find.byType(EventSharePages));
    expect(pages.left, greaterThanOrEqualTo(list.right));
    expect(pages.width, greaterThan(list.width));
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a low screen the pages scroll with the list', (tester) async {
    final bench = EventShareBench(tester);
    await bench.open(size: const Size(800, 390));
    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('list')),
        matching: find.byType(EventSharePages),
      ),
      findsOneWidget,
    );
    expect(_canShare(tester), isTrue);
  });
}
