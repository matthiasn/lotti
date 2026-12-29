/// Plays the three prototype routes from the launcher to the goal page.
///
/// With `LOTTI_SCREENSHOT_DIR` set, each step is also written there as an
/// image, on a phone and, for the main steps, a desktop window.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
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
    await tester.scrollUntilVisible(find.text(name), -200);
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
      find.text('Goes on from “Walk”, with its 11 times so far'),
      findsOne,
    );
    expect(find.text('Mon, Tue and Wed already count'), findsOne);
    await speak(tester);
    expect(find.text('Noted. Evening walk: 2 times a week.'), findsOne);
    expect(find.text('2 times a week'), findsOne);
    await tap(tester, 'What was sent');
    expect(find.textContaining('I already did the morning walk'), findsWidgets);
    await shot(tester, 'sent');
    await tester.tap(find.byTooltip('Close').last);
    await settle(tester);
    await tap(tester, 'Start this goal');
    expect(find.text('Started. Your plan is in place.'), findsOne);
    expect(find.text('12'), findsOne);
    expect(find.text('4 of 5 in 7 days'), findsOne);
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
    expect(find.text('The first one: after breakfast.'), findsOne);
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
    await tap(tester, 'Yes, in “Press-ups”');
    await tester.tap(find.byTooltip('Aim higher'));
    await settle(tester);
    await tap(tester, 'After getting up');
    await tap(tester, 'Check it');
    expect(find.text('Number kept in “Press-ups”'), findsOne);
    expect(find.textContaining('aim for 15 reps'), findsOne);
    await shot(tester, 'check');
    await tester.tap(find.byTooltip('Change Push-ups'));
    await settle(tester);
    await shot(tester, 'habit_sheet');
    await tap(tester, 'More');
    await shot(tester, 'habit_sheet_more');
    await tap(tester, 'Save');
    await tap(tester, 'What was sent');
    expect(
      find.text('Nothing. Everything so far happened on this phone.'),
      findsOne,
    );
    await shot(tester, 'nothing_sent');
    await tester.tap(find.byTooltip('Close').last);
    await settle(tester);
    await tap(tester, 'Start this goal');
    expect(find.text('0 reps today · 30 in all · aim 15'), findsOne);
    await tap(tester, '3 reps');
    expect(find.text('3 reps today · 33 in all · aim 15'), findsOne);
    expect(find.text('Done today'), findsOne);
    expect(find.text('First one done.'), findsOne);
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
    expect(find.text('Every day · aim for 30 reps'), findsOne);
    expect(canStart(tester), isFalse);
    expect(find.text('One question is still open above.'), findsOne);
    await shot(tester, 'check');
    await tap(tester, 'Yes, in “Press-ups”');
    expect(canStart(tester), isTrue);
    await speak(tester);
    expect(find.text('5 times a week · aim for 30 reps'), findsOne);
    await top(tester);
    await shot(tester, 'corrected');
    await tap(tester, 'Undo last change');
    expect(find.text('Every day · aim for 30 reps'), findsOne);
    await tap(tester, 'Start this goal');
    await shot(tester, 'goal');
  });

  testWidgets('say: a shown number is used and is the only one sent', (
    tester,
  ) async {
    await open(tester, 'Say it once', example: 'Push-ups');
    await tap(tester, 'Show the coach a number I record');
    await shot(tester, 'picker');
    await tap(tester, 'Press-ups');
    await tap(tester, 'Done');
    expect(find.text('Coach sees: Press-ups'), findsOne);
    await speak(tester);
    expect(canStart(tester), isTrue);
    await tap(tester, 'What was sent');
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
    await tap(tester, 'After lunch');
    expect(find.text('5 times a week · After lunch'), findsOne);
    expect(find.textContaining('a better moment'), findsNothing);
  });

  testWidgets('goal: a milestone, a quiet month and a smaller plan', (
    tester,
  ) async {
    await open(tester, 'Say it once', example: 'Walking');
    await speak(tester);
    await tap(tester, 'Yes, use “Walk”');
    await tap(tester, 'Start this goal');
    for (final next in ['49', '99', '149']) {
      await tap(tester, 'Just before a milestone');
      expect(find.text(next), findsOne);
      await tap(tester, 'Mark done');
      await tap(tester, 'Next day');
    }
    await tap(tester, 'Next day');
    await top(tester);
    expect(find.text('150'), findsOne);
    route = 'later';
    step = 0;
    await tap(tester, 'A month away');
    await top(tester);
    expect(find.text('150'), findsOne, reason: 'a total never starts again');
    expect(find.textContaining('0 of'), findsNothing);
    expect(
      find.text('All of them still count. What suits you now?'),
      findsWidgets,
    );
    await shot(tester, 'after_a_month');
    for (final word in ['streak', 'behind', 'risk', 'missed', 'attention']) {
      expect(find.textContaining(word), findsNothing);
    }
    await tap(tester, 'Make it 3 a week');
    expect(find.text('151'), findsOne);
    expect(find.text('1 of 3 in 7 days'), findsOne);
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
