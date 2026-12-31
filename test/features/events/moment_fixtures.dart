import 'package:lotti/logic/apple_moments.dart';

/// An evening of the penguins, as Apple would suggest it.
final launchPadMoment = AppleMoment(
  title: 'Evening at the launch pad',
  from: DateTime(2026, 7, 16, 18, 30),
  to: DateTime(2026, 7, 16, 21),
  photos: [
    (path: '/nowhere/late.jpg', at: DateTime(2026, 7, 16, 20), isVideo: false),
    (path: '/nowhere/early.jpg', at: DateTime(2026, 7, 16, 19), isVideo: false),
  ],
  places: const ['Ice pad 4'],
  coordinates: (latitude: 64.18, longitude: -51.72),
  people: const ['Pip', 'dr. skua brightwing', 'Oona'],
  steps: 8214,
);

const questionMoment = AppleMoment(
  title: 'Reflection',
  question: 'What made this week easier?',
);
