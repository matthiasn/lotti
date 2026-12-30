import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_data.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/health.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/classes/rating_data.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:research_package/model.dart';

import '../features/agents/query/query_audio_test_utils.dart';
import '../features/github/pull_request_fixtures.dart';
import '../helpers/entity_factories.dart';
import '../test_data/test_data.dart';
import 'listen_fixtures.dart';
import 'social_post_fixtures.dart';
import 'task_document_fixtures.dart';

void main() {
  test(
    'audio timing sync round trip preserves existing wording and legacy data',
    () {
      final original = testAudioEntryWithTranscripts;
      final enriched = original.copyWith(
        data: original.data.copyWith(
          transcriptTimings: {audioTiming().sourceFingerprint: audioTiming()},
        ),
      );
      final json = jsonDecode(jsonEncode(enriched)) as Map<String, dynamic>;
      final decoded = JournalEntity.fromJson(json) as JournalAudio;
      expect(
        decoded.data.transcriptTimings[audioTiming().sourceFingerprint],
        audioTiming(),
      );
      expect(decoded.data.transcripts, original.data.transcripts);
      expect(decoded.entryText, original.entryText);
      (json['data'] as Map<String, dynamic>).remove('transcriptTimings');
      final legacy = JournalEntity.fromJson(json) as JournalAudio;
      expect(legacy.data.transcriptTimings, isEmpty);
      expect(legacy.data.transcripts, original.data.transcripts);
    },
  );
  final fixedDate = DateTime(2024, 3, 15, 10);
  final meta = TestMetadataFactory.create(
    id: 'entity-1',
    categoryId: 'cat-1',
  );

  group('AudioTranscript.fromJson', () {
    test('round-trips all fields through JSON', () {
      final transcript = AudioTranscript(
        created: fixedDate,
        library: 'whisper',
        model: 'large-v3',
        detectedLanguage: 'en',
        transcript: 'hello world',
        processingTime: const Duration(seconds: 12),
      );

      final decoded = AudioTranscript.fromJson(
        jsonDecode(jsonEncode(transcript.toJson())) as Map<String, dynamic>,
      );

      expect(decoded.created, fixedDate);
      expect(decoded.library, 'whisper');
      expect(decoded.model, 'large-v3');
      expect(decoded.detectedLanguage, 'en');
      expect(decoded.transcript, 'hello world');
      expect(decoded.processingTime, const Duration(seconds: 12));
      expect(decoded, transcript);
    });

    test('parses minimal JSON with null optional processingTime', () {
      final decoded = AudioTranscript.fromJson(<String, dynamic>{
        'created': fixedDate.toIso8601String(),
        'library': 'lib',
        'model': 'm',
        'detectedLanguage': 'de',
        'transcript': 'hallo',
      });

      expect(decoded.processingTime, isNull);
      expect(decoded.detectedLanguage, 'de');
      expect(decoded.transcript, 'hallo');
    });
  });

  group('Metadata.memoryMark', () {
    final meta = Metadata(
      id: 'event-1',
      createdAt: DateTime(2026, 5, 13),
      updatedAt: DateTime(2026, 5, 13),
      dateFrom: DateTime(2026, 5, 13),
      dateTo: DateTime(2026, 5, 13),
    );

    Map<String, dynamic> wire(Metadata value) =>
        jsonDecode(jsonEncode(value.toJson())) as Map<String, dynamic>;

    test(
      'an unmarked entry serializes exactly as before the field existed',
      () {
        expect(meta.memoryMark, isNull);
        expect(wire(meta).containsKey('memoryMark'), isFalse);
        expect(Metadata.fromJson(wire(meta)), meta);
      },
    );

    test('both marks survive a round trip', () {
      // 'shrink' is what 1.1.145 wrote: its marks stay readable, and it can
      // read the ones written here.
      for (final (mark, name) in [
        (MemoryMark.mattered, 'mattered'),
        (MemoryMark.quiet, 'shrink'),
      ]) {
        final marked = meta.copyWith(memoryMark: mark);
        expect(wire(marked)['memoryMark'], name);
        expect(Metadata.fromJson(wire(marked)).memoryMark, mark);
      }
    });

    test('a mark is cleared by setting it to null', () {
      final marked = meta.copyWith(memoryMark: MemoryMark.mattered);
      expect(marked.copyWith(memoryMark: null), meta);
      // Any other change keeps it.
      expect(marked.copyWith(starred: true).memoryMark, MemoryMark.mattered);
    });

    test('a mark this build does not know reads as unset, not as an error', () {
      final fromNewerBuild = wire(meta)..['memoryMark'] = 'treasured';
      expect(Metadata.fromJson(fromNewerBuild).memoryMark, isNull);
    });
  });

  group('JournalEntityTombstone', () {
    final deletedAt = DateTime(2024, 3, 15, 9);
    final purgedAt = DateTime(2024, 4, 1, 10);

    test('a tombstone keeps the id, dates, clock and deletion of the task, '
        'and nothing else', () {
      final task = testTask.copyWith(
        meta: testTask.meta.copyWith(
          deletedAt: deletedAt,
          labelIds: const ['label-1'],
          categoryId: 'category-1',
          starred: true,
        ),
      );

      final tombstone = task.toPurgedTombstone(purgedAt);

      expect(tombstone, isA<JournalEntry>());
      expect(tombstone.entryText, isNull);
      expect(tombstone.isPurgedTombstone, isTrue);
      expect(task.isPurgedTombstone, isFalse);
      expect(
        tombstone.meta,
        Metadata(
          id: task.meta.id,
          createdAt: task.meta.createdAt,
          updatedAt: task.meta.updatedAt,
          dateFrom: task.meta.dateFrom,
          dateTo: task.meta.dateTo,
          vectorClock: task.meta.vectorClock,
          deletedAt: deletedAt,
          purgedAt: purgedAt,
        ),
      );
    });

    test('an image tombstone stays an image and keeps only what names its '
        'file, so an older build can find the file to delete', () {
      final image = testImageEntry.copyWith(
        meta: testImageEntry.meta.copyWith(deletedAt: deletedAt),
        data: testImageEntry.data.copyWith(
          imageId: 'img-1',
          imageFile: 'photo.jpg',
          imageDirectory: '/images/2024-03-15/',
          thumbHash: 'hash',
        ),
      );

      final tombstone = image.toPurgedTombstone(purgedAt);

      expect(tombstone, isA<JournalImage>());
      expect(tombstone.isPurgedTombstone, isTrue);
      expect(tombstone.entryText, isNull);
      expect(tombstone.meta.starred, isNull);
      expect(
        (tombstone as JournalImage).data,
        ImageData(
          capturedAt: image.data.capturedAt,
          imageId: 'img-1',
          imageFile: 'photo.jpg',
          imageDirectory: '/images/2024-03-15/',
        ),
      );
    });

    test('a video tombstone keeps the path of its file', () {
      final data = VideoData(
        capturedAt: DateTime(2024, 3, 15),
        videoFile: 'clip.mp4',
        videoDirectory: '/videos/2024-03-15/',
      );
      final tombstone = JournalVideo(
        meta: testImageEntry.meta.copyWith(deletedAt: deletedAt),
        data: data.copyWith(duration: const Duration(seconds: 8)),
        entryText: testImageEntry.entryText,
      ).toPurgedTombstone(purgedAt);

      expect(tombstone.isPurgedTombstone, isTrue);
      expect(tombstone.entryText, isNull);
      expect((tombstone as JournalVideo).data, data);
      expect(
        JournalEntity.fromJson(
          jsonDecode(jsonEncode(tombstone)) as Map<String, dynamic>,
        ),
        tombstone,
      );
      expect(tombstone.affectedIds, {tombstone.id, videoNotification});
    });

    test('an audio tombstone keeps its file and duration, not its '
        'transcripts', () {
      final audio = testAudioEntryWithTranscripts.copyWith(
        meta: testAudioEntryWithTranscripts.meta.copyWith(deletedAt: deletedAt),
        data: testAudioEntryWithTranscripts.data.copyWith(
          audioFile: 'memo.m4a',
          audioDirectory: '/audio/2024-03-15/',
        ),
      );

      final tombstone = audio.toPurgedTombstone(purgedAt) as JournalAudio;

      expect(tombstone.isPurgedTombstone, isTrue);
      expect(tombstone.entryText, isNull);
      expect(tombstone.data.transcripts, isNull);
      expect(tombstone.data.audioFile, 'memo.m4a');
      expect(tombstone.data.audioDirectory, '/audio/2024-03-15/');
      expect(tombstone.data.duration, audio.data.duration);
    });

    test('purgedAt round-trips through JSON and is left out while null', () {
      final tombstone = testTask
          .copyWith(meta: testTask.meta.copyWith(deletedAt: deletedAt))
          .toPurgedTombstone(purgedAt);

      final json = jsonDecode(jsonEncode(tombstone)) as Map<String, dynamic>;
      final meta =
          jsonDecode(jsonEncode(testTask.meta)) as Map<String, dynamic>;

      expect(JournalEntity.fromJson(json), tombstone);
      expect(meta.containsKey('purgedAt'), isFalse);
    });
  });

  test('ImageData.gpsTimestamp round-trips through JSON as an instant, and a '
      'photo stored without one has none', () {
    final data = ImageData(
      capturedAt: fixedDate,
      imageId: 'img-1',
      imageFile: 'photo.jpg',
      imageDirectory: '/photos',
      gpsTimestamp: DateTime.utc(2026, 12, 19, 14, 4, 31),
    );
    final json = jsonDecode(jsonEncode(data.toJson())) as Map<String, dynamic>;

    expect(ImageData.fromJson(json), data);
    expect(ImageData.fromJson(json).gpsTimestamp!.isUtc, isTrue);

    json.remove('gpsTimestamp');
    expect(ImageData.fromJson(json).gpsTimestamp, isNull);
  });

  group('ImageData.thumbHash', () {
    const hash = 'EMYFFIIHmId8iIZwh4a1kF0J6A==';

    test('round-trips through JSON', () {
      final data = ImageData(
        capturedAt: fixedDate,
        imageId: 'img-1',
        imageFile: 'photo.jpg',
        imageDirectory: '/photos',
        thumbHash: hash,
      );

      final json =
          jsonDecode(jsonEncode(data.toJson())) as Map<String, dynamic>;

      expect(json['thumbHash'], hash);
      expect(ImageData.fromJson(json), data);
    });

    test('is optional: an image written before the field existed still '
        'parses, without a hint', () {
      final json = <String, dynamic>{
        'capturedAt': fixedDate.toIso8601String(),
        'imageId': 'img-1',
        'imageFile': 'photo.jpg',
        'imageDirectory': '/photos',
      };

      final data = ImageData.fromJson(json);

      expect(data.thumbHash, isNull);
      expect(ImageData.fromJson(data.toJson()).thumbHash, isNull);
    });
  });

  group('JournalEntityExtension simple getters', () {
    test('id, categoryId and isDeleted reflect metadata', () {
      final entry = JournalEntity.journalEntry(meta: meta);
      expect(entry.id, 'entity-1');
      expect(entry.categoryId, 'cat-1');
      expect(entry.isDeleted, isFalse);

      final deleted = JournalEntity.journalEntry(
        meta: TestMetadataFactory.create(id: 'gone').copyWith(
          deletedAt: fixedDate,
        ),
      );
      expect(deleted.isDeleted, isTrue);
    });
  });

  group('JournalEntityExtension affectedIds', () {
    test('checklistItem includes id and linked checklists (line 244)', () {
      final entity = JournalEntity.checklistItem(
        meta: meta,
        data: const ChecklistItemData(
          title: 'Buy milk',
          isChecked: false,
          linkedChecklists: ['cl-a', 'cl-b'],
        ),
      );

      expect(
        entity.affectedIds,
        <String>{'entity-1', 'cl-a', 'cl-b'},
      );
    });

    test('dayPlan includes id and dayPlanNotification (line 279)', () {
      final entity = JournalEntity.dayPlan(
        meta: meta,
        data: DayPlanData(
          planDate: fixedDate,
          status: const DayPlanStatus.draft(),
        ),
      );

      expect(
        entity.affectedIds,
        <String>{'entity-1', dayPlanNotification},
      );
    });

    test('checklist includes linked items and linked tasks', () {
      final entity = JournalEntity.checklist(
        meta: meta,
        data: const ChecklistData(
          title: 'Groceries',
          linkedChecklistItems: ['item-1', 'item-2'],
          linkedTasks: ['task-1'],
        ),
      );

      expect(
        entity.affectedIds,
        <String>{'entity-1', 'item-1', 'item-2', 'task-1'},
      );
    });

    test('journalEntry includes textEntryNotification', () {
      final entity = JournalEntity.journalEntry(meta: meta);

      expect(
        entity.affectedIds,
        <String>{'entity-1', textEntryNotification},
      );
    });

    test('journalImage includes imageNotification', () {
      final entity = JournalEntity.journalImage(
        meta: meta,
        data: ImageData(
          capturedAt: fixedDate,
          imageId: 'img-1',
          imageFile: 'photo.jpg',
          imageDirectory: '/photos',
        ),
      );
      expect(
        entity.affectedIds,
        <String>{'entity-1', imageNotification},
      );
    });

    test('journalAudio includes audioNotification', () {
      final entity = JournalEntity.journalAudio(
        meta: meta,
        data: AudioData(
          dateFrom: fixedDate,
          dateTo: fixedDate,
          audioFile: 'recording.m4a',
          audioDirectory: '/audio',
          duration: const Duration(seconds: 30),
        ),
      );
      expect(
        entity.affectedIds,
        <String>{'entity-1', audioNotification},
      );
    });

    test('task includes taskNotification', () {
      final taskStatus = TaskStatus.open(
        id: 'status-1',
        createdAt: fixedDate,
        utcOffset: 0,
      );
      final entity = JournalEntity.task(
        meta: meta,
        data: TaskData(
          status: taskStatus,
          dateFrom: fixedDate,
          dateTo: fixedDate,
          statusHistory: [],
          title: 'Test task',
        ),
      );
      expect(
        entity.affectedIds,
        <String>{'entity-1', taskNotification},
      );
    });

    test('event includes eventNotification', () {
      final entity = JournalEntity.event(
        meta: meta,
        data: const EventData(
          title: 'Meeting',
          stars: 4.5,
          status: EventStatus.completed,
        ),
      );
      expect(
        entity.affectedIds,
        <String>{'entity-1', eventNotification},
      );
    });

    test('quantitative includes its dataType', () {
      const dataType = 'HealthDataType.STEPS';
      final entity = JournalEntity.quantitative(
        meta: meta,
        data: QuantitativeData.discreteQuantityData(
          dateFrom: fixedDate,
          dateTo: fixedDate,
          value: 8000,
          dataType: dataType,
          unit: 'count',
        ),
      );
      expect(
        entity.affectedIds,
        containsAll(<String>{'entity-1', dataType}),
      );
      expect(
        entity.affectedIds.length,
        2,
        reason: 'only entity id and dataType',
      );
    });

    test('survey includes surveyNotification', () {
      final entity = JournalEntity.survey(
        meta: meta,
        data: SurveyData(
          taskResult: RPTaskResult(identifier: 'test-survey'),
          scoreDefinitions: {},
          calculatedScores: {},
        ),
      );
      expect(
        entity.affectedIds,
        <String>{'entity-1', surveyNotification},
      );
    });

    test(
      'habitCompletion includes habitId and habitCompletionNotification',
      () {
        const habitId = 'habit-42';
        final entity = JournalEntity.habitCompletion(
          meta: meta,
          data: HabitCompletionData(
            dateFrom: fixedDate,
            dateTo: fixedDate,
            habitId: habitId,
          ),
        );
        expect(
          entity.affectedIds,
          <String>{'entity-1', habitId, habitCompletionNotification},
        );
      },
    );

    test('workout includes workoutNotification and workoutType', () {
      const workoutType = 'HKWorkoutActivityTypeRunning';
      final entity = JournalEntity.workout(
        meta: meta,
        data: WorkoutData(
          dateFrom: fixedDate,
          dateTo: fixedDate,
          id: 'workout-1',
          workoutType: workoutType,
          energy: 350,
          distance: 5000,
          source: 'Apple Watch',
        ),
      );
      expect(
        entity.affectedIds,
        <String>{'entity-1', workoutNotification, workoutType},
      );
    });

    test('measurement includes its dataTypeId', () {
      const dataTypeId = 'dt-weight';
      final entity = JournalEntity.measurement(
        meta: meta,
        data: MeasurementData(
          dateFrom: fixedDate,
          dateTo: fixedDate,
          value: 80.5,
          dataTypeId: dataTypeId,
        ),
      );
      expect(
        entity.affectedIds,
        <String>{'entity-1', dataTypeId},
      );
    });

    test('aiResponse includes aiResponseNotification', () {
      final entity = JournalEntity.aiResponse(
        meta: meta,
        data: const AiResponseData(
          model: 'claude-3',
          systemMessage: 'sys',
          prompt: 'prompt',
          thoughts: '',
          response: 'response text',
        ),
      );
      expect(
        entity.affectedIds,
        <String>{'entity-1', aiResponseNotification},
      );
    });

    test('rating includes ratingNotification', () {
      final entity = JournalEntity.rating(
        meta: meta,
        data: const RatingData(
          targetId: 'target-1',
          dimensions: [],
        ),
      );
      expect(
        entity.affectedIds,
        <String>{'entity-1', ratingNotification},
      );
    });

    test('project includes projectNotification', () {
      final projectStatus = ProjectStatus.active(
        id: 'proj-status-1',
        createdAt: fixedDate,
        utcOffset: 0,
      );
      final entity = JournalEntity.project(
        meta: meta,
        data: ProjectData(
          title: 'My Project',
          status: projectStatus,
          dateFrom: fixedDate,
          dateTo: fixedDate,
        ),
      );
      expect(
        entity.affectedIds,
        <String>{'entity-1', projectNotification},
      );
    });

    test('relationship includes relationshipNotification', () {
      final entity = JournalEntity.relationship(
        meta: meta,
        data: RelationshipData(
          title: 'Anna Example',
          status: RelationshipStatus.active(
            id: 'rel-status-1',
            createdAt: fixedDate,
            utcOffset: 0,
          ),
        ),
      );
      expect(
        entity.affectedIds,
        <String>{'entity-1', relationshipNotification},
      );
    });

    test(
      'checkIn includes its relationshipId as a wake token '
      'plus checkInNotification',
      () {
        final entity = JournalEntity.checkIn(
          meta: meta,
          data: const CheckInData(
            relationshipId: 'rel-001',
            interactionType: CheckInInteractionType.call,
          ),
        );
        expect(
          entity.affectedIds,
          <String>{'entity-1', 'rel-001', checkInNotification},
        );
      },
    );

    test(
      'a goal notifies goalNotification, and a spec snapshot also wakes the '
      'goal it belongs to',
      () {
        GoalData data({String? snapshotOf}) => GoalData(
          title: 'Waddle more',
          statement: 'Waddle to the ice shelf five days a week.',
          criteria: const GoalCriterion.habit(
            criterionId: 'waddle-daily',
            habitId: 'habit-waddle',
            targetCount: 5,
            window: GoalWindow.rollingDays(count: 7),
          ),
          specVersion: 1,
          specVersionId: 'goal-1:spec-v1',
          snapshotOf: snapshotOf,
        );

        expect(
          JournalEntity.goal(meta: meta, data: data()).affectedIds,
          <String>{'entity-1', goalNotification},
        );
        expect(
          JournalEntity.goal(
            meta: meta,
            data: data(snapshotOf: 'goal-1'),
          ).affectedIds,
          <String>{'entity-1', 'goal-1', goalNotification},
        );
      },
    );

    test(
      'a pull request notifies pullRequestNotification, never its task: a '
      'refresh must not look like an edit of the task',
      () {
        expect(
          JournalEntity.pullRequest(
            meta: meta,
            data: const PullRequestData(owner: 'o', repo: 'r', number: 1),
          ).affectedIds,
          <String>{'entity-1', pullRequestNotification},
        );
      },
    );

    test(
      'tasks, pull requests and documents have a task section of their own; '
      'a text entry and a document version do not',
      () {
        expect(testTask.hasOwnTaskSection, isTrue);
        expect(prEntry(clock: {'a': 1}).hasOwnTaskSection, isTrue);
        expect(taskDocumentEntry(clock: {'a': 1}).hasOwnTaskSection, isTrue);
        expect(testTextEntry.hasOwnTaskSection, isFalse);
        expect(taskDocumentVersionEntry().hasOwnTaskSection, isFalse);
      },
    );

    test('an imported post notifies socialPostNotification', () {
      expect(
        socialPostEntry(id: 'entity-1').affectedIds,
        <String>{'entity-1', socialPostNotification},
      );
    });

    test('a listen notifies listenNotification', () {
      expect(
        listenEntry(id: 'entity-1').affectedIds,
        <String>{'entity-1', listenNotification},
      );
    });

    test('a task document notifies taskDocumentNotification', () {
      expect(
        taskDocumentEntry(clock: {'a': 1}, id: 'entity-1').affectedIds,
        <String>{'entity-1', taskDocumentNotification},
      );
    });

    test(
      'a document version also notifies its document, so the document page '
      'and the task section refresh when a version is written',
      () {
        expect(
          taskDocumentVersionEntry(
            id: 'entity-1',
            documentId: 'doc-1',
          ).affectedIds,
          <String>{'entity-1', 'doc-1', taskDocumentNotification},
        );
      },
    );
  });
}
