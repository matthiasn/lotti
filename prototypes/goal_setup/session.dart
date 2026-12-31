/// One run through the prototype, from the first word to the goal page.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'coach.dart';
import 'phone.dart';
import 'plan.dart';

/// Something the user said, with the parts of it that are in the plan.
typedef Statement = ({String text, List<Heard> heard});

/// One example resolution: what the simulated microphone hears, in turn.
typedef Example = ({String name, List<String> says});

const List<Example> examples = [
  (
    name: 'Walking',
    says: [
      'I want to walk more. A morning walk on five days a week and an evening walk on three days a week.',
      'I already did the morning walk on Monday, Tuesday and Wednesday.',
      'Make the evening walk twice a week.',
    ],
  ),
  (
    name: 'No sugar',
    says: [
      'I want to cut out sugar this year. No sweets or sugary drinks from Monday to Friday.',
      'When the craving comes in the afternoon, I eat an apple.',
    ],
  ),
  (
    name: 'Flossing',
    says: [
      'My dentist told me off. I want healthy gums, so I want to floss five times a week.',
      'Usually I am too tired in the evening.',
    ],
  ),
  (
    name: 'Push-ups',
    says: [
      'I want to get fitter. 30 push-ups every day, and I want to see the number go up.',
      'Make it five times a week.',
    ],
  ),
];

class Session extends ChangeNotifier {
  new({
    this.example = 0,
    bool returning = true,
    this.coachFails = false,
  }) : phone = Phone(returning: returning);

  final int example;
  Phone phone;
  Plan plan = Plan();

  /// Whether the next thing said finds the coach out of reach, once.
  bool coachFails;

  final List<Statement> statements = [];

  /// The measurables the user let the coach see, by name and unit.
  final Set<String> shown = {};

  /// What the real app would have sent to the model, request by request.
  /// The prototype itself sends nothing.
  final List<({String words, List<String> measurables})> sent = [];

  /// Whether the plan began as a ready-made one and not in the user's words.
  bool picked = false;

  Reply? lastReply;
  bool thinking = false;
  String? failedWords;
  int _heardExamples = 0;
  Timer? _timer;

  Plan? _before;
  List<Statement> _saidBefore = [];
  bool get canUndo => _before != null;

  /// The line the simulated microphone hears next.
  String get nextLine {
    if (picked) {
      return plan.habits.length > 1
          ? examples.first.says.last
          : 'Make it three times a week.';
    }
    final says = examples[example].says;
    return says[_heardExamples.clamp(0, says.length - 1)];
  }

  /// Changes the plan, so that one [undo] takes it back.
  void edit(void Function(Plan plan) change) {
    _before = plan.copy();
    _saidBefore = [
      for (final said in statements) (text: said.text, heard: [...said.heard]),
    ];
    change(plan);
    plan.linkSameNames(phone);
    notifyListeners();
  }

  /// Begins with [ready]; [putBack] returns to the choice.
  void pick(Plan ready) {
    picked = true;
    plan = ready..linkSameNames(phone);
    notifyListeners();
  }

  void putBack() {
    picked = false;
    plan = Plan();
    _before = null;
    statements.clear();
    notifyListeners();
  }

  void undo() {
    if (_before case final before?) {
      plan = before;
      statements
        ..clear()
        ..addAll(_saidBefore);
    }
    _before = null;
    notifyListeners();
  }

  void show(String measurableId, {required bool shown}) {
    shown ? this.shown.add(measurableId) : this.shown.remove(measurableId);
    notifyListeners();
  }

  /// Hands [words] to the simulated coach.
  void say(String words) {
    if (thinking || words.trim().isEmpty) return;
    thinking = true;
    failedWords = null;
    sent.add((
      words: words.trim(),
      measurables: [
        for (final measurable in phone.measurables)
          if (shown.contains(measurable.id))
            '${measurable.displayName} (${measurable.unitName})',
      ],
    ));
    notifyListeners();
    _timer = Timer(const Duration(milliseconds: 900), () {
      thinking = false;
      if (coachFails) {
        coachFails = false;
        failedWords = words;
        notifyListeners();
        return;
      }
      _heardExamples++;
      late Reply reply;
      edit((plan) {
        reply = listen(words, plan, phone.today);
      });
      lastReply = reply;
      final now = {for (final part in reply.heard) ?part.sets};
      for (final said in statements) {
        said.heard.removeWhere((part) => now.contains(part.sets));
      }
      statements.add((text: words.trim(), heard: reply.heard));
      notifyListeners();
    });
  }

  Phone? _phoneBefore;

  void start() {
    _phoneBefore = phone.copy();
    phone.start(
      plan,
      // What was said to a ready-made plan is a change, not the reason.
      words: picked ? null : statements.firstOrNull?.text,
    );
    notifyListeners();
  }

  /// Takes the whole start back: what it made is gone, what was there stays,
  /// and the plan is as it was.
  void undoStart() {
    phone = _phoneBefore ?? phone;
    _phoneBefore = null;
    notifyListeners();
  }

  void changePhone(void Function(Phone phone) change) {
    change(phone);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
