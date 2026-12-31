/// Plays the four prototype routes from the launcher to the goal page.
///
/// With `LOTTI_SCREENSHOT_DIR` set, each step is also written there as an
/// image, on a phone and, for the main steps, a desktop window.
library;

import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/widgets/day_indicators/day_mark_cell.dart';
import 'package:material_ui/material_ui.dart';

import '../../../prototypes/goal_setup/main.dart';
import '../../features/daily_os_next/screenshot_harness.dart';

final bool _shoot = Platform.environment.containsKey('LOTTI_SCREENSHOT_DIR');

void main() {
  // The app's own fonts, always: the test font is so wide that rows leave the
  // screen that are on it for a user.
  setUpAll(loadScreenshotFonts);

  late String route;
  var step = 0;

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (!_shoot) return;
    step++;
    await captureScreenshot(
      tester,
      '${route}_${step.toString().padLeft(2, '0')}_$name',
    );
  }

  Future<void> open(
    WidgetTester tester,
    String name, {
    String? example,
    bool newPhone = false,
    bool coachFails = false,
    Size size = const Size(402, 874),
  }) async {
    route = name.split(' ').first.toLowerCase();
    if (example != null) route = '${route}_${example.toLowerCase()}';
    if (size.width > 600) route = '${route}_desktop';
    step = 0;
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const RepaintBoundary(
        key: screenshotBoundaryKey,
        child: GoalSetupPrototype(),
      ),
    );
    await settle(tester);
    if (route == 'talk_walking') await shot(tester, 'launcher');
    if (example != null) {
      await tester.scrollUntilVisible(find.text(example), 200);
      await tester.tap(find.text(example));
      await settle(tester);
    }
    for (final (on, label) in [
      (newPhone, 'Phone already has habits and numbers'),
      (coachFails, 'Coach is out of reach the first time'),
    ]) {
      if (!on) continue;
      await tester.scrollUntilVisible(find.text(label), 200);
      await tester.tap(find.text(label));
      await settle(tester);
    }
    await tester.drag(find.byType(ListView), const Offset(0, 3000));
    await settle(tester);
    await tester.scrollUntilVisible(find.text(name), 200);
    await tester.tap(find.text(name));
    await settle(tester);
  }

  /// Taps what reads [text], scrolled to where a thumb would reach it.
  Future<void> tap(WidgetTester tester, String text, {int at = 0}) async {
    final target = find.text(text).hitTestable().evaluate().isNotEmpty
        ? find.text(text).hitTestable().at(at)
        : find.text(text).at(at);
    await tester.ensureVisible(target);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(target);
    await settle(tester);
  }

  /// Speaks the example's next line into the simulated microphone.
  Future<void> speak(WidgetTester tester, {String? shoot}) async {
    await tester.tap(find.byKey(DesignSystemChatInputKeys.mic));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));
    if (shoot != null) await shot(tester, shoot);
    await tester.tap(find.byKey(DesignSystemChatInputKeys.done));
    await settle(tester);
    await settle(tester);
  }

  Future<void> top(WidgetTester tester) async {
    await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
    await settle(tester);
  }

  bool canStart(WidgetTester tester) =>
      tester
          .widget<DesignSystemButton>(find.byKey(const ValueKey('start')))
          .onPressed !=
      null;

  testWidgets('talk: two walks, one kept, one new, days as said', (
    tester,
  ) async {
    await open(tester, 'Talk it through', example: 'Walking');
    await shot(tester, 'first_question');
    await speak(tester, shoot: 'speaking');
    expect(find.textContaining('Morning walk, 5 times a week'), findsOne);
    expect(find.textContaining('Evening walk, 3 times a week'), findsOne);
    expect(find.byKey(const ValueKey('start')), findsNothing);
    await shot(tester, 'same_habit');
    await speak(tester);
    await tap(tester, 'Yes, use “Walk”');
    await shot(tester, 'when');
    // The one Walk is taken, so the evening walk asks nothing.
    await tap(tester, 'After coffee');
    await shot(tester, 'plan');
    expect(
      find.text(
        'This makes 1 habit, goes on with 1 habit you have, '
        'marks 1 day done. You can undo it.',
      ),
      findsOne,
    );
    expect(
      find.text('Goes on from “Walk”, with its 57 times so far'),
      findsOne,
    );
    expect(find.text('Mon, Tue and Wed already count'), findsOne);
    await speak(tester);
    expect(find.text('Noted. Evening walk: 2 times a week.'), findsOne);
    expect(find.text('2 times a week'), findsOne);
    await tap(tester, 'Coach sees');
    expect(find.textContaining('I already did the morning walk'), findsWidgets);
    await shot(tester, 'sent');
    await tester.tap(find.byTooltip('Close').last);
    await settle(tester);
    await tap(tester, 'Start this goal');
    expect(find.text('Started. Your plan is in place.'), findsOne);
    // Three days named, two of them recorded before: one is new.
    expect(find.text('58'), findsOne);
    expect(find.text('Aim: 5 times a week, after coffee'), findsOne);
    await shot(tester, 'goal');
    // Taking the start back leaves the plan as it was.
    await tap(tester, 'Undo');
    expect(find.byKey(const ValueKey('start')), findsOne);
    expect(canStart(tester), isTrue);
  });

  testWidgets('talk: the obstacle changes what is offered', (tester) async {
    await open(tester, 'Talk it through', example: 'Flossing');
    await speak(tester);
    await speak(tester);
    expect(find.textContaining('find a better moment'), findsOne);
    expect(find.text('Before bed'), findsNothing);
    await shot(tester, 'better_moment');
    await tap(tester, 'After breakfast');
    await tap(tester, 'Start this goal');
    expect(find.text('The first one can be now.'), findsOne);
    expect(find.text('Just one tooth'), findsOne);
    // Only today: the days before the goal are not shown as empty.
    expect(find.byType(DayMarkCell), findsOne);
    await shot(tester, 'goal');
  });

  testWidgets('talk: a coach out of reach keeps the words', (tester) async {
    await open(
      tester,
      'Talk it through',
      example: 'No sugar',
      coachFails: true,
    );
    await speak(tester);
    expect(find.textContaining('Your words are kept'), findsOne);
    await shot(tester, 'out_of_reach');
    await tester.tap(find.byKey(DesignSystemChatInputKeys.retry));
    await settle(tester);
    await settle(tester);
    expect(find.textContaining('already have “No sweets”'), findsOne);
  });

  testWidgets('pick: push-ups kept in Press-ups, nothing sent', (tester) async {
    await open(tester, 'Pick and fit');
    await shot(tester, 'shelf');
    await tap(tester, 'Get stronger');
    await shot(tester, 'fit');
    await tester.tap(find.byTooltip('Aim higher'));
    await settle(tester);
    await tap(tester, 'After getting up');
    await tap(tester, 'Check it');
    expect(find.text('Number kept in “Press-ups”'), findsOne);
    expect(find.textContaining('aim for 15 reps, every bit counts'), findsOne);
    await shot(tester, 'check');
    await tester.tap(find.byTooltip('Change Push-ups'));
    await settle(tester);
    await shot(tester, 'habit_sheet');
    await tap(tester, 'More');
    await shot(tester, 'habit_sheet_more');
    await tap(tester, 'Save');
    await tap(tester, 'Coach sees');
    expect(
      find.text('Nothing yet. Everything so far happened on this phone.'),
      findsOne,
    );
    await shot(tester, 'nothing_sent');
    await tester.tap(find.byTooltip('Close').last);
    await settle(tester);
    await tap(tester, 'Start this goal');
    expect(find.text('0 reps today · 30 in all · aim 15'), findsOne);
    await tap(tester, '5 reps');
    expect(find.text('5 reps today · 35 in all · aim 15'), findsOne);
    expect(find.text('Done today'), findsOne);
    // The three days with press-ups on them count as well.
    expect(find.text('4'), findsOne);
    await shot(tester, 'goal');
  });

  testWidgets('pick: only the walk that is switched on is made', (
    tester,
  ) async {
    await open(tester, 'Pick and fit', newPhone: true);
    expect(find.text('You already do this'), findsNothing);
    await tap(tester, 'Walk more');
    await tester.tap(find.bySemanticsLabel('Evening walk').last);
    await settle(tester);
    await shot(tester, 'one_walk');
    await tap(tester, 'Check it');
    expect(find.text('This makes 1 habit. You can undo it.'), findsOne);
    await tap(tester, 'Start this goal');
    expect(find.text('Evening walk'), findsNothing);
  });

  testWidgets('say: every word’s place on one page, open questions first', (
    tester,
  ) async {
    await open(tester, 'Say it once', example: 'Push-ups');
    await shot(tester, 'say');
    await speak(tester);
    expect(
      find.text('Every day · aim for 30 reps, every bit counts'),
      findsOne,
    );
    // Where the number is kept is said, not asked.
    expect(find.text('Number kept in “Press-ups”'), findsOne);
    await shot(tester, 'check');
    expect(canStart(tester), isTrue);
    await speak(tester);
    expect(
      find.text('5 times a week · aim for 30 reps, every bit counts'),
      findsOne,
    );
    await top(tester);
    await shot(tester, 'corrected');
    await tap(tester, 'Undo last change');
    expect(
      find.text('Every day · aim for 30 reps, every bit counts'),
      findsOne,
    );
    await tap(tester, 'Start this goal');
    await shot(tester, 'goal');
  });

  testWidgets('say: a shown number is used and is the only one sent', (
    tester,
  ) async {
    await open(tester, 'Say it once', example: 'Push-ups');
    await tap(tester, 'Share my numbers');
    await shot(tester, 'picker');
    await tap(tester, 'Press-ups');
    await tap(tester, 'Done');
    expect(find.text('Shared: Press-ups'), findsOne);
    await speak(tester);
    expect(canStart(tester), isTrue);
    await tap(tester, 'Coach sees');
    expect(find.text('Numbers you picked: Press-ups (reps)'), findsOne);
    expect(find.textContaining('Low mood'), findsNothing);
  });

  testWidgets('say: sugar keeps Monday to Friday and the promise', (
    tester,
  ) async {
    await open(tester, 'Say it once', example: 'No sugar');
    await speak(tester);
    await speak(tester);
    await top(tester);
    expect(find.text('Monday to Friday'), findsOne);
    expect(find.text('I eat an apple'), findsOne);
    await shot(tester, 'check');
    await tap(tester, 'Yes, use “No sweets”');
    await tap(tester, 'Start this goal');
    expect(find.textContaining('I eat an apple'), findsOne);
  });

  testWidgets('say: an obstacle offers another moment, and never blocks', (
    tester,
  ) async {
    await open(tester, 'Say it once', example: 'Flossing');
    await speak(tester);
    await speak(tester);
    await top(tester);
    expect(find.textContaining('a better moment for “Floss”'), findsOne);
    expect(canStart(tester), isTrue);
    await shot(tester, 'better_moment');
    await tap(tester, 'After breakfast');
    expect(find.text('5 times a week · After breakfast'), findsOne);
    expect(find.textContaining('a better moment'), findsNothing);
  });

  testWidgets('both: a picked habit and a spoken change share one page', (
    tester,
  ) async {
    await open(tester, 'Say it or pick it');
    route = 'both_pick';
    await shot(tester, 'start');
    await tap(tester, 'Get stronger');
    expect(find.text('Make it yours'), findsOne);
    expect(canStart(tester), isTrue);
    await top(tester);
    await shot(tester, 'plan');
    await tap(tester, 'After getting up');
    expect(canStart(tester), isTrue);
    await tap(tester, 'Coach sees');
    expect(
      find.text('Nothing yet. Everything so far happened on this phone.'),
      findsOne,
    );
    await tester.tap(find.byTooltip('Close').last);
    await settle(tester);
    // The microphone goes on from the picked plan.
    await speak(tester);
    expect(
      find.text(
        '3 times a week · After getting up · aim for 10 reps, every bit counts',
      ),
      findsOne,
    );
    await top(tester);
    await shot(tester, 'spoken_change');
    await tap(tester, 'Start this goal');
    expect(find.text('0 reps today · 30 in all · aim 10'), findsOne);
    expect(find.textContaining('Make it three times'), findsNothing);
    await shot(tester, 'goal');
  });

  testWidgets('both: a picked habit can be put back for another', (
    tester,
  ) async {
    await open(tester, 'Say it or pick it');
    expect(find.text('Walk more'), findsNothing, reason: 'Walk is there');
    await tap(tester, 'More ideas');
    await tap(tester, 'Walk more');
    expect(find.text('Evening walk'), findsNothing, reason: 'one to begin');
    expect(find.textContaining('already have “Walk”'), findsOne);
    expect(canStart(tester), isFalse);
    expect(find.text('One question left above'), findsOne);
    await tap(tester, 'Yes, use “Walk”');
    expect(canStart(tester), isTrue);
    expect(find.text('When does it fit into your day?'), findsOne);
    await tap(tester, 'After coffee');
    await top(tester);
    route = 'both_walk';
    await shot(tester, 'plan');
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('What do you want this year?'), findsOne);
    await tap(tester, 'Healthy gums');
    expect(find.text('Floss'), findsOne);
    expect(find.text('Morning walk'), findsNothing);
  });

  testWidgets('both: own words, with only the picked number sent', (
    tester,
  ) async {
    await open(tester, 'Say it or pick it', example: 'Push-ups');
    await tap(tester, 'Coach sees');
    route = 'both_say';
    await shot(tester, 'coach_sees');
    await tap(tester, 'Share my numbers');
    await shot(tester, 'picker');
    await tap(tester, 'Press-ups');
    await tap(tester, 'Done');
    await speak(tester);
    expect(find.text('Is this what you mean?'), findsOne);
    await shot(tester, 'plan');
    expect(
      find.text('Every day · aim for 30 reps, every bit counts'),
      findsOne,
    );
    expect(canStart(tester), isTrue);
    await tap(tester, 'Coach sees');
    expect(find.text('Numbers you picked: Press-ups (reps)'), findsOne);
    await tester.tap(find.byTooltip('Close').last);
    await settle(tester);
    await tap(tester, 'Start this goal');
    expect(find.text('0 reps today · 30 in all · aim 30'), findsOne);
  });

  testWidgets('goal: a milestone, a quiet month and a smaller plan', (
    tester,
  ) async {
    await open(tester, 'Say it once', example: 'Walking');
    await speak(tester);
    await tap(tester, 'Yes, use “Walk”');
    await tap(tester, 'Start this goal');
    for (final next in ['99', '149', '249']) {
      await tap(tester, 'Just before a milestone');
      expect(find.text(next), findsOne);
      await tap(tester, 'Mark done');
      await tap(tester, 'Next day');
    }
    await tap(tester, 'Next day');
    await top(tester);
    expect(find.text('250'), findsOne);
    route = 'later';
    step = 0;
    await tap(tester, 'A month away');
    await top(tester);
    expect(find.text('250'), findsOne, reason: 'a total never starts again');
    expect(find.textContaining('0 of'), findsNothing);
    expect(
      find.text('All of them still count. What suits you now?'),
      findsOne,
    );
    expect(find.text('To the corner and back'), findsOne);
    expect(find.byType(DayMarkCell), findsNothing);
    await shot(tester, 'after_a_month');
    for (final word in ['streak', 'behind', 'risk', 'missed', 'attention']) {
      expect(find.textContaining(word), findsNothing);
    }
    await tap(tester, 'Make it 3 a week');
    expect(find.text('251'), findsOne);
    expect(find.text('Aim: 3 times a week'), findsWidgets);
  });

  testWidgets('a closed setup can be gone on with', (tester) async {
    await open(tester, 'Say it once', example: 'Flossing');
    await speak(tester);
    await tester.tap(find.byTooltip('Close'));
    await settle(tester);
    await tap(tester, 'Go on with “Healthy gums”');
    expect(find.text('Floss'), findsOne);
  });

  testWidgets('own words the coach does not know still make a plan', (
    tester,
  ) async {
    await open(tester, 'Say it once');
    await tester.enterText(
      find.byType(EditableText),
      'I want to play the cello three times a week',
    );
    await tester.testTextInput.receiveAction(TextInputAction.newline);
    await tester.pump();
    await tester.tap(find.byKey(DesignSystemChatInputKeys.send));
    await settle(tester);
    await settle(tester);
    expect(find.text('Play the cello'), findsWidgets);
    expect(canStart(tester), isTrue);
  });

  testWidgets('both: days without sweets, by day, and how the craving does', (
    tester,
  ) async {
    await open(tester, 'Say it or pick it', newPhone: true);
    await tap(tester, 'Less sugar');
    await tap(tester, 'I eat an apple');
    await tap(tester, 'Start this goal');
    expect(find.text('Yesterday'), findsNothing, reason: 'before the goal');
    await tap(tester, 'Today');
    expect(find.text('1'), findsOne);
    // Saturday: no day of this plan, but Friday can still be corrected.
    await tap(tester, 'Next day');
    expect(find.text('Today'), findsNothing);
    await tap(tester, 'Yesterday');
    expect(find.text('The first day can be today.'), findsOne);
    await tap(tester, 'Yesterday');
    expect(find.text('1'), findsOne);
    expect(find.textContaining('Cravings'), findsNothing);
    await tap(tester, 'Two weeks later');
    await top(tester);
    route = 'both_sugar';
    await shot(tester, 'two_weeks');
    expect(find.byType(DayMarkCell), findsNWidgets(5));
    await tap(tester, 'Less');
    expect(
      find.text('Cravings, compared with last week? Less.'),
      findsOne,
    );
  });

  testWidgets('both: nothing is cut off at double text size', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    void nothingCut() {
      for (final text in tester.renderObjectList<RenderParagraph>(
        find.byType(RichText),
      )) {
        expect(
          text.didExceedMaxLines,
          isFalse,
          reason: text.text.toPlainText(),
        );
      }
    }

    await open(tester, 'Say it or pick it');
    nothingCut();
    route = 'both_large';
    await shot(tester, 'start');
    await tap(tester, 'Get stronger');
    await top(tester);
    nothingCut();
    await shot(tester, 'plan');
    await tap(tester, 'After getting up');
    await tap(tester, 'Start this goal');
    nothingCut();
    expect(find.text('Started. Your plan is in place.'), findsOne);
    await shot(tester, 'goal');
  });

  if (_shoot) {
    testWidgets('captures the milestone', (tester) async {
      await open(tester, 'Say it once', example: 'Walking');
      await speak(tester);
      await tap(tester, 'Yes, use “Walk”');
      await tap(tester, 'Start this goal');
      for (var i = 0; i < 3; i++) {
        await tap(tester, 'Just before a milestone');
        if (i < 2) {
          await tap(tester, 'Mark done');
          await tap(tester, 'Next day');
        }
      }
      route = 'milestone';
      await top(tester);
      await shot(tester, 'before');
      await tester.tap(find.text('Mark done').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await shot(tester, 'at_150');
      await settle(tester);
    });

    testWidgets('captures the desktop width', (tester) async {
      await open(
        tester,
        'Say it once',
        example: 'Walking',
        size: const Size(1100, 860),
      );
      await speak(tester);
      await top(tester);
      await shot(tester, 'check');
    });
  }
}
