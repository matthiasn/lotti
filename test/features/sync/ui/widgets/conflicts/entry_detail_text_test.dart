import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/state/inference_profile_controller.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_field_value.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_details.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../mocks/mocks.dart';
import '../../../../../test_data/test_data.dart';
import '../../../../../widget_test_utils.dart';
import 'conflict_test_entities.dart';

class _Profiles extends InferenceProfileController {
  @override
  Stream<List<AiConfig>> build() => Stream.value([
    AiConfig.inferenceProfile(
      id: 'krill',
      name: 'Krill mix',
      thinkingModelId: 'm',
      createdAt: DateTime(2024, 3, 15),
    ),
  ]);
}

JournalEntity _with(String type, Map<String, Object?> data) {
  final entity = entriesOfEveryType[type]!.$1;
  final json = jsonDecode(jsonEncode(entity.toJson())) as Map<String, dynamic>;
  for (final MapEntry(key: path, :value) in data.entries) {
    final [first, ...rest] = path.split('.');
    rest.isEmpty
        ? json[first] = value
        : (json[first] as Map<String, dynamic>)[rest.single] = value;
  }
  return JournalEntity.fromJson(json);
}

Map<String, Object?> _status(String type, [String? reason]) => {
  'id': 's',
  'createdAt': '2024-03-15T09:00:00.000',
  'utcOffset': 0,
  'runtimeType': type,
  'reason': ?reason,
};

Map<String, Object?> _block(String id, int hour, {String? title}) => {
  'id': id,
  'categoryId': id,
  'startTime': DateTime(2024, 3, 15, hour).toIso8601String(),
  'endTime': DateTime(2024, 3, 15, hour + 1).toIso8601String(),
  'title': title,
};

/// A field, the type of entry that has it, what its data holds, and how the
/// page says it.
final List<(EntryField, String, Map<String, Object?>, String)> _values = [
  (EntryField.checked, 'To Do', {'data.isChecked': true}, 'Done'),
  (EntryField.checked, 'To Do', {}, 'Not done'),
  (EntryField.archived, 'To Do', {'data.isArchived': true}, 'Archived'),
  (EntryField.archived, 'To Do', {}, 'Not archived'),
  (EntryField.measurement, 'Measured', {}, 'Chocolate: 100 g'),
  (
    EntryField.measurement,
    'Measured',
    {'data.dataTypeId': 'gone'},
    'Measurable not found: 100',
  ),
  (EntryField.health, 'Health', {}, 'Weight: 94.49 kg'),
  (EntryField.workout, 'Workout', {}, 'Running · Energy: 632 kcal · '),
  (EntryField.surveyScores, 'Survey', {}, 'Not set'),
  (
    EntryField.surveyScores,
    'Survey',
    {
      'data.calculatedScores': {'Calm': 4, 'Focus': 2},
    },
    'Calm: 4, Focus: 2',
  ),
  (
    EntryField.habitOutcome,
    'Habit',
    {'data.completionType': 'success'},
    'Flossing: Completed',
  ),
  (
    EntryField.habitOutcome,
    'Habit',
    {'data.completionType': 'skip', 'data.habitId': 'gone'},
    'Skipped',
  ),
  (
    EntryField.habitOutcome,
    'Habit',
    {'data.completionType': 'fail'},
    'Flossing: Failed',
  ),
  (EntryField.habitOutcome, 'Habit', {}, 'Flossing: Open'),
  (EntryField.stars, 'Event', {'data.stars': 4.5}, '4.5 of 5 stars'),
  (EntryField.stars, 'Event', {}, 'Stars: Not set'),
  (
    EntryField.novelty,
    'Event',
    {'data.novelty': 'firstTime'},
    'How new: First time',
  ),
  (
    EntryField.intensity,
    'Event',
    {'data.intensity': 'deep'},
    'How strongly felt: Deep',
  ),
  (EntryField.eventStatus, 'Event', {'data.status': 'completed'}, 'Completed'),
  for (final (type, name) in [
    ('open', 'Open'),
    ('active', 'Active'),
    ('monitoring', 'Monitoring'),
    ('completed', 'Completed'),
    ('archived', 'Archived'),
  ])
    (
      EntryField.projectStatus,
      'Project',
      {'data.status': _status(type)},
      name,
    ),
  (
    EntryField.projectStatus,
    'Project',
    {'data.status': _status('onHold', 'Ice is thin')},
    'On Hold: Ice is thin',
  ),
  (
    EntryField.targetDate,
    'Project',
    {'data.targetDate': '2024-04-01T00:00:00.000'},
    'Target Date: 4/1/2024',
  ),
  for (final (type, name) in [
    ('active', 'Active'),
    ('dormant', 'Dormant'),
    ('archived', 'Archived'),
  ])
    (EntryField.personStatus, 'Person', {'data.status': _status(type)}, name),
  (
    EntryField.nickname,
    'Person',
    {'data.nickname': 'Skipper'},
    'Nickname: Skipper',
  ),
  (
    EntryField.knownTerms,
    'Person',
    {
      'data.knownTerms': ['krill', 'sled'],
    },
    'Names that come up: krill, sled',
  ),
  (EntryField.important, 'Person', {'data.important': true}, 'Important'),
  (EntryField.important, 'Person', {}, 'Not marked important'),
  (
    EntryField.cadence,
    'Person',
    {'data.checkInCadenceDays': 7},
    'How often to check in: Weekly',
  ),
  (
    EntryField.birthday,
    'Person',
    {'data.birthday': '1990-01-01T00:00:00.000'},
    'Birthday: 1/1/1990',
  ),
  (
    EntryField.contactChannels,
    'Person',
    {
      'data.contactChannels': [
        {'type': 'email', 'value': 'anna@example.com', 'label': 'Work'},
        {'type': 'phone', 'value': '555'},
      ],
    },
    'Email, Work: anna@example.com\nPhone: 555',
  ),
  (EntryField.avatar, 'Person', {'data.avatarImageId': 'i'}, 'Photo: Photo'),
  (EntryField.banner, 'Person', {}, 'Banner: Not set'),
  (EntryField.interaction, 'Check-in', {}, 'Call'),
  (
    EntryField.sentiment,
    'Check-in',
    {'data.sentiment': 'good'},
    'Good',
  ),
  (
    EntryField.topics,
    'Check-in',
    {
      'data.topics': ['fish', 'ice'],
    },
    'fish, ice',
  ),
  (
    EntryField.payAttentionTo,
    'Check-in',
    {'data.payAttentionTo': 'The egg'},
    'The egg',
  ),
  (EntryField.avoid, 'Check-in', {'data.avoid': 'The seal'}, 'The seal'),
  (EntryField.dayPlan, 'Day plan', {'data.dayLabel': 'Ice day'}, 'Ice day'),
  (
    EntryField.dayPlan,
    'Day plan',
    {
      'data.plannedBlocks': [
        _block('late', 14),
        _block('early', 9, title: 'Check the airlock'),
      ],
    },
    '9:00 AM–10:00 AM Check the airlock\n'
        '2:00 PM–3:00 PM Unavailable category',
  ),
  (
    EntryField.ratingAnswers,
    'Rating',
    {
      'data.dimensions': [
        {'key': 'focus', 'value': 0.4},
        {
          'key': 'energy',
          'question': 'How awake?',
          'value': 1.0,
          'optionLabels': ['Asleep', 'Awake'],
        },
      ],
    },
    'focus 40%\nHow awake? Awake',
  ),
  (EntryField.ratingNote, 'Rating', {}, 'Note: Good session'),
  (EntryField.coverImage, 'Task', {}, 'Cover image: Not set'),
  (EntryField.language, 'Task', {'data.languageCode': 'de'}, 'German'),
  (EntryField.language, 'Task', {'data.languageCode': 'tlh'}, 'tlh'),
  (EntryField.aiProfile, 'Task', {'data.profileId': 'krill'}, 'Krill mix'),
  (
    EntryField.aiProfile,
    'Task',
    {'data.profileId': 'gone'},
    'Profile not found',
  ),
  (
    EntryField.memoryMark,
    'Event',
    {'meta.memoryMark': 'mattered'},
    'This one mattered',
  ),
  (
    EntryField.memoryMark,
    'Event',
    {'meta.memoryMark': 'shrink'},
    'Quiet memory',
  ),
  (
    EntryField.place,
    'Event',
    {
      'geolocation': {
        'createdAt': '2024-03-15T09:00:00.000',
        'latitude': -77.85,
        'longitude': 166.67,
        'geohashString': 'p',
      },
    },
    'Place: -77.85000, 166.67000',
  ),
  (EntryField.goal, 'Goal', {}, 'Five hauls a week'),
  (
    EntryField.transcripts,
    'Audio',
    {
      'data.transcripts': [
        {
          'created': '2024-03-15T09:00:00.000',
          'library': 'l',
          'model': 'voxtral',
          'detectedLanguage': 'en',
          'transcript': ' The ice held. ',
        },
      ],
    },
    '3/15/2024, 9:00 AM · voxtral: The ice held.',
  ),
];

void main() {
  Future<String> read(
    WidgetTester tester,
    EntryField field,
    String? raw,
  ) async {
    final cache = MockEntitiesCacheService();
    when(() => cache.getCategoryById(any())).thenReturn(null);
    when(() => cache.getLabelById(any())).thenReturn(null);
    when(() => cache.getHabitById(any())).thenReturn(null);
    when(
      () => cache.getHabitById(habitFlossing.id),
    ).thenReturn(habitFlossing);
    when(() => cache.getDataTypeById(any())).thenReturn(null);
    when(
      () => cache.getDataTypeById(measurableChocolate.id),
    ).thenReturn(measurableChocolate);
    late String text;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Consumer(
          builder: (context, ref, _) {
            text = conflictPartValue(context, ref, field, raw);
            return const SizedBox.shrink();
          },
        ),
        overrides: [
          entitiesCacheServiceProvider.overrideWithValue(cache),
          categoriesStreamProvider.overrideWith((ref) => Stream.value([])),
          inferenceProfileControllerProvider.overrideWith(_Profiles.new),
        ],
      ),
    );
    await tester.pump();
    return text.replaceAll('\u202f', ' ');
  }

  for (final (field, type, data, expected) in _values) {
    testWidgets('$type, ${field.name}: "$expected"', (tester) async {
      final raw = entryFieldValue(field, _with(type, data));
      expect(await read(tester, field, raw), contains(expected));
    });
  }

  test('every value has a wording here', () {
    expect(
      entryDetailFields.difference({for (final v in _values) v.$1}),
      <EntryField>{},
    );
  });

  test('every field has a name of its own', () {
    final messages = AppLocalizationsEn();
    for (final field in entryDetailFields) {
      expect(
        conflictFieldLabel(field, messages),
        isNot(messages.conflictFieldOther),
        reason: field.name,
      );
    }
  });

  testWidgets('a goal says what it counts, when and why', (tester) async {
    const window = GoalWindow.rollingDays(count: 7);
    final criteria = GoalCriterion.allOf(
      criterionId: 'all',
      criteria: [
        GoalCriterion.habit(
          criterionId: 'h',
          habitId: habitFlossing.id,
          targetCount: 5,
          window: window,
        ),
        GoalCriterion.measurable(
          criterionId: 'm',
          dataTypeId: measurableChocolate.id,
          aggregation: GoalAggregation.sum,
          direction: GoalDirection.atMost,
          target: 100,
          window: window,
        ),
        const GoalCriterion.categoryTime(
          criterionId: 'c',
          categoryId: 'gone',
          aggregation: GoalAggregation.sum,
          title: 'Ice time',
          direction: GoalDirection.atLeast,
          targetHours: 2.5,
          window: window,
        ),
        const GoalCriterion.labelTime(
          criterionId: 'l',
          labelId: 'gone',
          aggregation: GoalAggregation.sum,
          targetHours: 1,
          window: GoalWindow.day(),
        ),
        const GoalCriterion.metric(
          criterionId: 's',
          dataType: 'HealthDataType.WEIGHT',
          aggregation: GoalAggregation.dailySumThenAverage,
          direction: GoalDirection.atMost,
          target: 5,
          window: window,
        ),
        const GoalCriterion.unsupported(criterionId: 'u'),
        const GoalCriterion.checkInTime(
          criterionId: 't',
          aggregation: GoalAggregation.sum,
          targetMinutes: 30,
          window: window,
        ),
      ],
    );
    final goal = _with('Goal', {
      'data.criteria': jsonDecode(jsonEncode(criteria.toJson())),
      'data.startDate': '2024-03-01T00:00:00.000',
      'data.targetDate': '2024-06-01T00:00:00.000',
      'data.rationale': 'Winter is long',
    });
    expect(
      (await read(
        tester,
        EntryField.goal,
        entryFieldValue(EntryField.goal, goal),
      )).split('\n'),
      [
        'Goal: Five hauls a week',
        'Flossing ≥ 5 · rolling 7 days',
        'Chocolate ≤ 100 g · rolling 7 days',
        'Ice time ≥ 2.5 h · rolling 7 days',
        'Unavailable label ≥ 1 h · a single day',
        'Weight ≤ 5 · rolling 7 days',
        'Other details',
        'Check-ins ≥ 30 min · rolling 7 days',
        'Start: 3/1/2024',
        'Target Date: 6/1/2024',
        'Winter is long',
      ],
    );
  });
}
