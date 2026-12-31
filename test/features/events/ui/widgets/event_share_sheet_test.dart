import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_edit.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_frame.dart';
import 'package:lotti/features/events/ui/widgets/event_share_options.dart';
import 'package:lotti/features/events/ui/widgets/event_share_preview.dart';
import 'package:lotti/features/events/ui/widgets/event_share_proposal.dart';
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

  group('what the user says', () {
    const window = Rect.fromLTWH(0.125, 0.125, 0.25, 0.25);

    Finder named(String label) => find.byWidgetPredicate(
      (it) => it is DesignSystemButton && it.label == label,
    );
    VoidCallback? onTap(WidgetTester tester, String label) =>
        tester.widget<DesignSystemButton>(named(label)).onPressed;

    Future<EventShareBench> say(
      WidgetTester tester,
      List<EventShareEdit> edits, {
      EventShareSource? source,
    }) async {
      final bench = EventShareBench(tester);
      bench.instructor.answer = () async => edits;
      await bench.open(source: source);
      tester
              .widget<DesignSystemChatInput>(find.byType(DesignSystemChatInput))
              .controller
              .text =
          'Change it';
      await tester.pump();
      tester
          .widget<DesignSystemChatInput>(find.byType(DesignSystemChatInput))
          .onSend!();
      await bench.settle();
      return bench;
    }

    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(EventShareSheet)));
    EventShareChoice choice(WidgetTester tester) =>
        containerOf(tester).read(eventShareChoiceProvider('gala'))!;

    testWidgets('is shown, and shared only once they agree', (tester) async {
      final bench = await say(tester, const [
        TickPhotos({'square-1'}, on: true),
        TickPhotos({'quay-1', 'quay-2'}, on: false),
        ShowReport(on: false),
      ]);
      // The pages are as they will be, what is ticked is not.
      expect(find.text('3 changes'), findsOneWidget);
      expect(find.text('“Change it”'), findsOneWidget);
      expect(
        find.textContaining(RegExp('^Preview · .* · 3 photos')),
        findsOneWidget,
      );
      expect(choice(tester).photos, contains('quay-1'));
      // There is no way around the decision.
      expect(named('Share…'), findsNothing);
      expect(named('Save…'), findsNothing);
      expect(find.byType(EventShareStopSection), findsNothing);

      // One is taken off, and put back, and taken off.
      final remove = find.byTooltip('Remove Remove 2 photos');
      await bench.tap(remove);
      expect(find.textContaining('· 5 photos'), findsOneWidget);
      expect(find.text('2 changes'), findsOneWidget);
      await bench.tap(named('Add'));
      expect(find.textContaining('· 3 photos'), findsOneWidget);
      await bench.tap(remove);

      await bench.tap(named('Apply'));
      expect(find.textContaining('Preview'), findsNothing);
      expect(choice(tester).photos, containsAll(['square-1', 'quay-1']));
      expect(choice(tester).hasReport, isFalse);
      expect(
        tester
            .widget<DesignSystemChatInput>(find.byType(DesignSystemChatInput))
            .controller
            .text,
        isEmpty,
      );
      await bench.tap(_button);
      expect(bench.made.single.photos, contains('square-1'));
    });

    testWidgets('can be left, and taken back', (tester) async {
      final bench = await say(tester, const [ShowReport(on: false)]);
      await bench.tap(named('Cancel'));
      expect(choice(tester).hasReport, isTrue);
      expect(find.byType(EventShareProposal), findsNothing);
      expect(named('Undo'), findsNothing);
      final input = tester.widget<DesignSystemChatInput>(
        find.byType(DesignSystemChatInput),
      );
      expect(input.controller.text, 'Change it', reason: 'to say it better');

      input.onSend!();
      await bench.settle();
      await bench.tap(named('Apply'));
      expect(choice(tester).hasReport, isFalse);
      await bench.tap(named('Undo'));
      expect(choice(tester).hasReport, isTrue);
      expect(named('Undo'), findsNothing);
    });

    testWidgets('says which words come in, and which they did not write', (
      tester,
    ) async {
      final bench = await say(tester, const [
        TickTexts({'square-said', 'later-note'}, on: true),
        ShowPeople(on: true),
      ]);
      expect(find.text('What a band.'), findsOneWidget);
      expect(find.text('Said or imported'), findsOneWidget);
      expect(find.text('Recorded after the event'), findsOneWidget);
      expect(find.text('Pip, Oona'), findsOneWidget);
      // None is in before it is added by itself.
      expect(named('Add'), findsNWidgets(3));
      expect(onTap(tester, 'Apply'), isNull);
      await bench.tap(named('Add').first);
      await bench.tap(named('Apply'));
      expect(choice(tester).texts, {'quay-note', 'square-said'});
      expect(choice(tester).hasPeople, isFalse);
    });

    testWidgets('waits for the photo and the spot that are meant', (
      tester,
    ) async {
      final bench = await say(tester, [
        AskWhichPhoto(
          const ['quay-1', 'hall-1'],
          (id) => FramePhoto(id, isCrop: false, name: 'the clock'),
        ),
      ]);
      expect(find.text('Which photo?'), findsOneWidget);
      expect(find.text('Zoom in: the clock'), findsOneWidget);
      expect(onTap(tester, 'Apply'), isNull);

      await bench.tap(find.bySemanticsLabel('Photo, 20:10'));
      expect(find.text('Zoom in: the clock'), findsOneWidget);
      expect(onTap(tester, 'Apply'), isNull);

      await bench.tap(named('Choose the spot'));
      final frame = tester.widget<EventPhotoFrame>(
        find.byType(EventPhotoFrame),
      );
      expect(frame.path, '/photos/hall-1.jpg');
      expect((frame.canSwitch, frame.canUnframe), (false, false));
      Navigator.of(
        tester.element(find.byType(EventPhotoFrame)),
      ).pop<EventPhotoFramed>((isCrop: false, window: window));
      await bench.settle();
      expect(named('Change the spot'), findsOneWidget);
      await bench.tap(named('Apply'));
      expect(choice(tester).details, {'hall-1': window});
    });

    testWidgets('names each kind of change', (tester) async {
      await say(tester, const [
        TickPhotos({'square-1'}, on: true),
        TickTexts({'quay-note'}, on: false),
        ShowMap(on: false),
        ShowMap(on: true),
        ShowReport(on: false),
        ShowReport(on: true),
        ShowPeople(on: true),
        ShowPeople(on: false),
        FramePhoto('quay-1', isCrop: true),
        FramePhoto('quay-1', isCrop: true, name: 'the crane', window: window),
        FramePhoto('quay-2', isCrop: false),
        ShowWhole('quay-1'),
        MoveStop('hall-1', before: 'square-1'),
        MoveStop('hall-1', before: 'quay-1'),
        MoveStop('hall-1'),
      ]);
      final titles = tester
          .widgetList<Text>(
            find.descendant(
              of: find.byType(EventShareProposal),
              matching: find.byType(Text),
            ),
          )
          .map((it) => it.data)
          .toSet();
      expect(
        titles,
        containsAll([
          'Add 1 photo',
          'Remove 1 text',
          'Crop',
          'Crop: the crane',
          'Zoom in',
          'Show the whole photo',
          'Move 20:10 to the start',
          'Move 20:10 before 17:30',
          'Move 20:10 to the end',
        ]),
      );
      expect(titles.where((it) => it!.contains('map')), hasLength(2));
      expect(titles.where((it) => it!.contains('report')), hasLength(2));
      expect(titles.where((it) => it!.contains('who was there')), hasLength(1));
    });

    testWidgets('an answer after they went to share is too late', (
      tester,
    ) async {
      final answer = Completer<List<EventShareEdit>?>();
      final tiles = Completer<void>();
      final bench = EventShareBench(tester);
      bench.instructor.answer = () => answer.future;
      await bench.open();
      tester
              .widget<DesignSystemChatInput>(find.byType(DesignSystemChatInput))
              .controller
              .text =
          'All of them';
      await tester.pump();
      tester
          .widget<DesignSystemChatInput>(find.byType(DesignSystemChatInput))
          .onSend!();
      await bench.settle();
      bench.hold = tiles;
      await bench.tap(_button);
      answer.complete(const [
        TickPhotos({'square-1'}, on: true),
      ]);
      await bench.settle();
      expect(find.byType(EventShareProposal), findsNothing);
      tiles.complete();
      await bench.settle();
      expect(bench.made.single.photos, isNot(contains('square-1')));
    });
  });

  testWidgets('a photo is framed by hand, and whole again', (tester) async {
    const window = Rect.fromLTWH(0, 0, 0.5, 0.5);
    final bench = EventShareBench(tester);
    await bench.open(size: const Size(1280, 900));
    ProviderContainer container() =>
        ProviderScope.containerOf(tester.element(find.byType(EventShareSheet)));
    EventShareChoice choice() =>
        container().read(eventShareChoiceProvider('gala'))!;

    Future<EventPhotoFrame> frame(EventPhotoFramed? framed) async {
      await bench.tap(find.byTooltip('Zoom in or crop').first);
      final frame = tester.widget<EventPhotoFrame>(
        find.byType(EventPhotoFrame),
      );
      Navigator.of(tester.element(find.byType(EventPhotoFrame))).pop(framed);
      await bench.settle();
      return frame;
    }

    expect((await frame((isCrop: true, window: window))).isCrop, isFalse);
    expect(choice().crops, {'quay-1': window});
    final again = await frame((isCrop: false, window: window));
    expect((again.isCrop, again.crop), (true, window));
    expect(choice().details, {'quay-1': window});
    // Closed without a word nothing changes.
    await frame(null);
    expect(choice().details, {'quay-1': window});
    await frame((isCrop: true, window: null));
    expect(choice().crops, isEmpty);

    for (var i = 0; i < 3; i++) {
      await bench.tap(find.text('Undo'));
    }
    expect({...choice().crops, ...choice().details}, isEmpty);
    expect(find.text('Undo'), findsNothing);
  });
}
