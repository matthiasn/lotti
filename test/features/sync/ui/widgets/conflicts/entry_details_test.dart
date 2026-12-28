import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_details.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';

import 'conflict_test_entities.dart';

const _place = <String, Object>{
  'createdAt': '2024-03-15T09:00:00.000',
  'latitude': -77.85,
  'longitude': 166.67,
  'geohashString': 'p',
};

Map<String, dynamic> _status(String type, {String? reason}) => {
  'id': 's2',
  'createdAt': '2024-03-16T09:00:00.000',
  'utcOffset': 0,
  'runtimeType': type,
  'reason': ?reason,
};

const _approval = <String, String>{
  'approvedBy': 'user',
  'approvalHost': 'a',
  'approvedAt': '2024-03-15T09:00:00.000',
  'approvalMode': 'individual',
  'originatingMessageId': 'm',
  'conversationId': 'c',
  'changeSetId': 'cs',
  'decisionId': 'd',
  'agentId': 'ag',
};

/// Differences a resolution settles without a choice: it joins them, or they
/// only say who set a value and when.
const Set<EntryField> _settled = {};

/// For every type, another value for each field of its data and the parts of
/// the page the difference is shown as.
final Map<String, Map<String, (Object?, Set<EntryField>)>> _changes =
    <String, Map<String, (Object?, Set<EntryField>)>>{
      'Task': {
        'title': ('Other', {EntryField.title}),
        'status': (_status('done'), {EntryField.status}),
        'dateFrom': ('2024-03-16T09:00:00.000', {EntryField.other}),
        'dateTo': ('2024-03-16T09:00:00.000', {EntryField.other}),
        'statusHistory': ([_status('done')], _settled),
        'due': ('2024-03-20T00:00:00.000', {EntryField.dueDate}),
        'estimate': (60000000, {EntryField.estimate}),
        'checklistIds': (['c'], _settled),
        'languageCode': ('de', {EntryField.language}),
        'languageSource': ('agent', _settled),
        'aiSuppressedLabelIds': (['l'], _settled),
        'priority': ('p0Urgent', {EntryField.priority}),
        'coverArtId': ('img', {EntryField.coverImage}),
        'coverArtCropX': (0.2, _settled),
        'profileId': ('p', {EntryField.aiProfile}),
        'appliedChangeEffects': (['e'], _settled),
        'tracksPullRequests': (true, _settled),
      },
      'Event': {
        'title': ('Other', {EntryField.title}),
        'stars': (4.0, {EntryField.stars}),
        'status': ('completed', {EntryField.eventStatus}),
        'coverArtId': ('img', {EntryField.coverImage}),
        'coverArtCropX': (0.2, _settled),
        'languageCode': ('de', {EntryField.language}),
        'languageSource': ('agent', _settled),
        'novelty': ('firstTime', {EntryField.novelty}),
        'intensity': ('deep', {EntryField.intensity}),
      },
      'Project': {
        'title': ('Other', {EntryField.title}),
        'status': (
          _status('onHold', reason: 'Ice is thin'),
          {EntryField.projectStatus},
        ),
        'dateFrom': ('2024-03-16T00:00:00.000', {EntryField.other}),
        'dateTo': ('2024-03-16T00:00:00.000', {EntryField.other}),
        'statusHistory': ([_status('completed')], _settled),
        'targetDate': ('2024-04-01T00:00:00.000', {EntryField.targetDate}),
        'profileId': ('p', {EntryField.aiProfile}),
        'coverArtId': ('img', {EntryField.coverImage}),
        'coverArtCropX': (0.2, _settled),
      },
      'Checklist': {
        'title': ('Other', {EntryField.title}),
        'linkedChecklistItems': (['i'], _settled),
        'linkedTasks': (['t'], {EntryField.other}),
      },
      'To Do': {
        'title': ('Other', {EntryField.title}),
        'isChecked': (true, {EntryField.checked}),
        'linkedChecklists': (['c'], {EntryField.other}),
        'isArchived': (true, {EntryField.archived}),
        'id': ('i', {EntryField.other}),
        'checkedBy': ('agent', _settled),
        'checkedAt': ('2024-03-16T09:00:00.000', _settled),
        'approvalHistory': ([_approval], _settled),
        'titleSetAt': ('2024-03-16T09:00:00.000', _settled),
        'archivedSetAt': ('2024-03-16T09:00:00.000', _settled),
      },
      'Audio': {
        'dateFrom': ('2022-07-08T13:00:00.000', {EntryField.other}),
        'dateTo': ('2022-07-08T13:00:00.000', {EntryField.other}),
        'audioFile': ('b.m4a', {EntryField.other}),
        'audioDirectory': ('/b', {EntryField.other}),
        'duration': (1000000, {EntryField.audioDuration}),
        'autoTranscribeWasActive': (true, {EntryField.other}),
        'language': ('de', {EntryField.language}),
        'transcripts': (
          [
            {
              'created': '2024-03-15T09:00:00.000',
              'library': 'l',
              'model': 'm',
              'detectedLanguage': 'en',
              'transcript': 'Hello',
            },
          ],
          {EntryField.transcripts},
        ),
      },
      'Photo': {
        'capturedAt': ('2024-03-16T10:30:00.000', {EntryField.other}),
        'imageId': ('i', {EntryField.other}),
        'imageFile': ('f', {EntryField.other}),
        'imageDirectory': ('d', {EntryField.other}),
        'geolocation': (_place, {EntryField.other}),
        'thumbHash': ('h', {EntryField.other}),
      },
      'Health': {
        'value': (90.5, {EntryField.health}),
        'dateTo': ('2022-07-07T16:00:00.000', {EntryField.health}),
      },
      'Measured': {
        'value': (120, {EntryField.measurement}),
        'dataTypeId': ('other', {EntryField.measurement}),
        'dateFrom': ('2022-07-07T16:00:00.000', {EntryField.measurement}),
      },
      'Workout': {
        'energy': (1.0, {EntryField.workout}),
        'distance': (1.0, {EntryField.workout}),
        'workoutType': ('swimming', {EntryField.workout}),
        'dateTo': ('2022-07-01T22:00:00.000', {EntryField.workout}),
      },
      'Habit': {
        'habitId': ('other', {EntryField.habitOutcome}),
        'completionType': ('skip', {EntryField.habitOutcome}),
        'source': ('auto', _settled),
        'autoCompleteReason': ('10,000 steps', _settled),
      },
      'Survey': {
        'calculatedScores': ({'Calm': 4}, {EntryField.surveyScores}),
        'scoreDefinitions': (
          {
            'Calm': ['q1'],
          },
          {EntryField.surveyScores},
        ),
      },
      'Day plan': {
        'planDate': ('2024-03-16T00:00:00.000', {EntryField.other}),
        'status': (
          {'runtimeType': 'agreed', 'agreedAt': '2024-03-15T09:00:00.000'},
          {EntryField.dayPlan},
        ),
        'dayLabel': ('Ice day', {EntryField.dayPlan}),
        'agreedAt': ('2024-03-15T09:00:00.000', {EntryField.dayPlan}),
        'completedAt': ('2024-03-15T09:00:00.000', {EntryField.dayPlan}),
        'plannedBlocks': (
          [
            {
              'id': 'b',
              'categoryId': 'c',
              'startTime': '2024-03-15T09:00:00.000',
              'endTime': '2024-03-15T10:00:00.000',
            },
          ],
          {EntryField.dayPlan},
        ),
        'pinnedTasks': (
          [
            {'taskId': 't', 'categoryId': 'c'},
          ],
          {EntryField.dayPlan},
        ),
        'leftOpenTaskIds': (['t'], {EntryField.dayPlan}),
        'askedGoalId': ('g', {EntryField.dayPlan}),
      },
      'Rating': {
        'timeEntryId': ('t', {EntryField.other}),
        'dimensions': (
          [
            {'key': 'focus', 'value': 0.2},
          ],
          {EntryField.ratingAnswers},
        ),
        'catalogId': ('c', {EntryField.other}),
        'schemaVersion': (2, _settled),
        'note': ('Too warm', {EntryField.ratingNote}),
      },
      'Person': {
        'title': ('Other', {EntryField.title}),
        'status': (_status('dormant'), {EntryField.personStatus}),
        'nickname': ('Skipper', {EntryField.nickname}),
        'knownTerms': (['krill'], {EntryField.knownTerms}),
        'important': (true, {EntryField.important}),
        'importantSince': ('2024-03-15T09:00:00.000', _settled),
        'statusHistory': ([_status('dormant')], _settled),
        'checkInCadenceDays': (30, {EntryField.cadence}),
        'birthday': ('1990-01-01T00:00:00.000', {EntryField.birthday}),
        'profileId': ('p', {EntryField.aiProfile}),
        'languageCode': ('de', {EntryField.language}),
        'avatarImageId': ('img', {EntryField.avatar}),
        'avatarCrop': ({'x': 0.1, 'y': 0.2, 'scale': 1.5}, _settled),
        'bannerImageId': ('img', {EntryField.banner}),
        'bannerCropX': (0.1, _settled),
        'contactChannels': (
          [
            {'type': 'email', 'value': 'anna@example.com'},
          ],
          {EntryField.contactChannels},
        ),
        'contactRefs': ({'a': 'ref'}, _settled),
      },
      'Check-in': {
        'relationshipId': ('r2', {EntryField.other}),
        'interactionType': ('inPerson', {EntryField.interaction}),
        'sentiment': ('good', {EntryField.sentiment}),
        'topics': (['fish'], {EntryField.topics}),
        'payAttentionTo': ('The egg', {EntryField.payAttentionTo}),
        'avoid': ('The seal', {EntryField.avoid}),
      },
      'Goal': {
        'title': ('Other', {EntryField.title}),
        'statement': ('Six hauls a week', {EntryField.goal}),
        'criteria': (
          {
            'criterionId': 'c',
            'habitId': 'h',
            'window': {'count': 7, 'runtimeType': 'rollingDays'},
            'targetCount': 6,
            'runtimeType': 'habit',
          },
          {EntryField.goal},
        ),
        'specVersion': (2, _settled),
        'specVersionId': ('v2', _settled),
        'startDate': ('2024-03-15T00:00:00.000', {EntryField.goal}),
        'targetDate': ('2024-06-15T00:00:00.000', {EntryField.goal}),
        'rationale': ('Winter is long', {EntryField.goal}),
        'snapshotOf': ('g', {EntryField.other}),
      },
    };

/// The fields that stay together, so that one row stands for a type's data.
const _wholeData = <String>{'Health', 'Measured', 'Workout', 'Habit', 'Survey'};

JournalEntity _entry(String type) => entriesOfEveryType[type]!.$1;

JournalEntity _with(JournalEntity entity, String path, Object? value) {
  final json = jsonDecode(jsonEncode(entity.toJson())) as Map<String, dynamic>;
  final [first, ...rest] = path.split('.');
  if (rest.isEmpty) {
    json[first] = value;
  } else {
    (json[first] as Map<String, dynamic>)[rest.single] = value;
  }
  return JournalEntity.fromJson(json);
}

Set<EntryField> _shownBetween(JournalEntity a, JournalEntity b) => {
  for (final field in computeEntryDiff(a, b).fields) field.field,
};

void main() {
  group('a difference in one field of the data is shown as what it is', () {
    for (final MapEntry(key: type, value: changes) in _changes.entries) {
      for (final MapEntry(key: name, value: (value, shown))
          in changes.entries) {
        test('$type: $name', () {
          final entry = _entry(type);
          final other = _with(entry, 'data.$name', value);
          expect(
            other,
            isNot(entry),
            reason: 'the table has to change the field',
          );
          expect(_shownBetween(entry, other), shown);
          expect(_shownBetween(other, entry), shown);
        });
      }

      // A field added to a type has to be given a place on the page.
      if (!_wholeData.contains(type)) {
        test('$type: every field is in the table', () {
          final data = entityJson(_entry(type))['data'] as Map;
          expect(
            data.keys.toSet().difference(changes.keys.toSet()),
            switch (type) {
              'Audio' => {'transcriptTimings', 'dayContext'},
              'Photo' => {'aiAttribution'},
              _ => isEmpty,
            },
          );
        });
      }
    }
  });

  test('a mark as a memory and a place are shown for any type', () {
    for (final MapEntry(key: type, value: (entry, _))
        in entriesOfEveryType.entries) {
      expect(
        _shownBetween(entry, _with(entry, 'meta.memoryMark', 'mattered')),
        {EntryField.memoryMark},
        reason: type,
      );
      if (entry.geolocation == null) {
        expect(
          _shownBetween(entry, _with(entry, 'geolocation', _place)),
          {EntryField.place},
          reason: type,
        );
      }
    }
  });

  test('a place measured again within the same coordinates is the same', () {
    final entry = _with(_entry('Event'), 'geolocation', _place);
    final again = _with(entry, 'geolocation', {
      ..._place,
      'createdAt': '2024-03-15T10:00:00.000',
      'accuracy': 5.0,
    });
    expect(_shownBetween(entry, again), isEmpty);
  });

  group('taking a value over', () {
    for (final MapEntry(key: type, value: changes) in _changes.entries) {
      test('$type: gives the other version its shown value, and only that', () {
        for (final MapEntry(key: name, value: (value, shown))
            in changes.entries) {
          final field = shown.singleOrNull;
          if (field == null || !entryDetailFields.contains(field)) continue;
          final entry = _entry(type);
          final other = _with(entry, 'data.$name', value);

          final merged = buildMergedEntity(
            versions: [entry, other],
            base: 0,
            choices: {field: 1},
          );
          expect(_shownBetween(merged, other), isEmpty, reason: name);
          expect(_shownBetween(merged, entry), {field}, reason: name);

          final kept = buildMergedEntity(
            versions: [entry, other],
            base: 0,
            choices: {field: 0},
          );
          expect(_shownBetween(kept, entry), isEmpty, reason: name);
        }
      });
    }

    test('brings along who set it and when', () {
      final entry = _entry('To Do');
      final at = DateTime(2024, 3, 16, 9);
      final other = (entry as ChecklistItem).copyWith(
        data: entry.data.copyWith(
          isChecked: true,
          checkedBy: ChangeSource.agent,
          checkedAt: at,
        ),
      );
      final merged = buildMergedEntity(
        versions: [entry, other],
        base: 0,
        choices: {EntryField.checked: 1},
      ) as ChecklistItem;
      expect(merged.data.isChecked, isTrue);
      expect(merged.data.checkedBy, ChangeSource.agent);
      expect(merged.data.checkedAt, at);
      expect(merged.data.title, entry.data.title);
    });

    test("a checklist item's title brings when it was set", () {
      final entry = _entry('To Do') as ChecklistItem;
      final at = DateTime(2024, 3, 16, 9);
      final other = entry.copyWith(
        data: entry.data.copyWith(title: 'Herring', titleSetAt: at),
      );
      final merged = buildMergedEntity(
        versions: [entry, other],
        base: 0,
        choices: {EntryField.title: 1},
      ) as ChecklistItem;
      expect((merged.data.title, merged.data.titleSetAt), ('Herring', at));
    });

    test('a goal moves with the stored version of its definition', () {
      final entry = _entry('Goal') as GoalEntry;
      final other = entry.copyWith(
        data: entry.data.copyWith(
          statement: 'Six hauls a week',
          specVersion: 2,
          specVersionId: 'v2',
        ),
      );
      final merged = buildMergedEntity(
        versions: [entry, other],
        base: 0,
        choices: {EntryField.goal: 1},
      ) as GoalEntry;
      expect(merged.data, other.data);
    });

    test('of several versions each value comes from the one picked for it', () {
      final entry = _entry('Event') as JournalEvent;
      final stars = entry.copyWith(data: entry.data.copyWith(stars: 5));
      final novelty = entry.copyWith(
        data: entry.data.copyWith(novelty: EventNovelty.firstTime),
      );
      final merged = buildMergedEntity(
        versions: [entry, stars, novelty],
        base: 0,
        choices: {EntryField.stars: 1, EntryField.novelty: 2},
      ) as JournalEvent;
      expect(merged.data.stars, 5);
      expect(merged.data.novelty, EventNovelty.firstTime);
    });
  });

  group('a list that only grows keeps what every version has', () {
    DateTime at(int day) => DateTime(2024, 3, day);

    test("a project's statuses, in the order they were set", () {
      ProjectStatus status(int day) =>
          ProjectStatus.active(id: 's$day', createdAt: at(day), utcOffset: 0);
      final entry = _entry('Project') as ProjectEntry;
      ProjectEntry having(List<int> days) => entry.copyWith(
        data: entry.data.copyWith(statusHistory: [...days.map(status)]),
      );
      for (final base in [0, 1]) {
        final merged = buildMergedEntity(
          versions: [
            having([1, 3]),
            having([1, 2]),
          ],
          base: base,
          choices: const {},
        ) as ProjectEntry;
        expect(
          [for (final status in merged.data.statusHistory) status.id],
          ['s1', 's2', 's3'],
        );
      }
    });

    test("a person's statuses and links to an address book", () {
      final entry = _entry('Person') as RelationshipEntry;
      RelationshipEntry having(int day, Map<String, String> refs) =>
          entry.copyWith(
            data: entry.data.copyWith(
              contactRefs: refs,
              statusHistory: [
                RelationshipStatus.active(
                  id: 's$day',
                  createdAt: at(day),
                  utcOffset: 0,
                ),
              ],
            ),
          );
      final merged = resolveToVersion([
        having(2, {'phone': '1'}),
        having(1, {'laptop': '2'}),
      ], 0) as RelationshipEntry;
      expect(
        [for (final status in merged.data.statusHistory) status.id],
        ['s1', 's2'],
      );
      expect(merged.data.contactRefs, {'phone': '1', 'laptop': '2'});
    });

    test("a checklist item's approvals", () {
      final item = _with(_entry('To Do'), 'data.approvalHistory', [_approval]);
      final kept =
          resolveToVersion([_entry('To Do'), item], 0) as ChecklistItem;
      expect(kept.data.approvalHistory.single.decisionId, 'd');
    });

    test('the timings of a transcript are a difference, and come with it', () {
      final (transcripts, _) = _changes['Audio']!['transcripts']!;
      final plain = _with(_entry('Audio'), 'data.transcripts', transcripts);
      final timed = _with(plain, 'data.transcriptTimings', {
        '2024-03-15T09:00:00.000': {
          'createdAt': '2024-03-15T09:00:00.000',
          'audioSha256': 'a',
          'sourceFingerprint': 'f',
          'sourceVersion': 'v',
          'providerId': 'p',
          'model': 'm',
          'segments': <Object>[],
        },
      });
      expect(_shownBetween(plain, timed), {EntryField.transcripts});
      expect(
        withEntryDetails(plain, {EntryField.transcripts: timed}),
        timed,
      );
    });

    test('but a deleted transcript stays deleted', () {
      final (transcripts, _) = _changes['Audio']!['transcripts']!;
      final without = _entry('Audio');
      final audio = _with(without, 'data.transcripts', transcripts);
      final [deleted, kept] = [
        for (final keep in [0, 1])
          resolveToVersion([without, audio], keep) as JournalAudio,
      ];
      expect(deleted.data.transcripts, isNull);
      expect(kept.data.transcripts?.single.transcript, 'Hello');
    });

    test('the labels taken off a task, but not one the result has', () {
      Task having(Set<String> off, List<String> labels) {
        final task = _entry('Task') as Task;
        return task.copyWith(
          meta: task.meta.copyWith(labelIds: labels),
          data: task.data.copyWith(aiSuppressedLabelIds: off),
        );
      }

      final merged = buildMergedEntity(
        versions: [
          having({'a'}, ['b']),
          having({'b', 'c'}, const []),
        ],
        base: 0,
        choices: const {},
      ) as Task;
      expect(merged.meta.labelIds, ['b']);
      expect(merged.data.aiSuppressedLabelIds, {'a', 'c'});
    });

    test('one entry that says two things is still a difference to show', () {
      final entry = _entry('Person') as RelationshipEntry;
      JournalEntity having(String ref) => entry.copyWith(
        data: entry.data.copyWith(contactRefs: {'phone': ref}),
      );
      expect(_shownBetween(having('1'), having('2')), {EntryField.other});
    });
  });

  test('different members of a checklist are said, for all of them stay', () {
    final list = _entry('Checklist');
    final more = _with(list, 'data.linkedChecklistItems', ['i']);
    expect(listDifferentMembers(list, more), isTrue);
    expect(listDifferentMembers(more, more), isFalse);
    expect(
      listDifferentMembers(_entry('Event'), _entry('Event')),
      isFalse,
      reason: 'an event lists none',
    );
    expect(
      listDifferentMembers(more, _entry('Event')),
      isFalse,
      reason: 'of two types there is one to choose, not a list to join',
    );
  });

  test('a text beside other values is still a part of its own', () {
    final event = _entry('Event') as JournalEvent;
    final other = event.copyWith(
      entryText: const EntryText(plainText: 'The ice held.'),
      data: event.data.copyWith(stars: 3),
    );
    expect(_shownBetween(event, other), {EntryField.body, EntryField.stars});
  });
}
