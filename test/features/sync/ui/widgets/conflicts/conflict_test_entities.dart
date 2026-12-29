import 'dart:convert';

import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_data.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/database.dart';
import 'package:research_package/model.dart';

import '../../../../../classes/listen_fixtures.dart';
import '../../../../../classes/social_post_fixtures.dart';
import '../../../../../classes/task_document_fixtures.dart';
import '../../../../../test_data/test_data.dart';

/// Shared entity builders for the conflict-resolution unit tests (diff engine
/// and merge assembler). Deterministic dates; only the parts that vary between
/// tests are parameters.

Metadata metaOf({
  String id = 'e1',
  String? categoryId,
  bool? starred,
  bool? private,
  EntryFlag? flag,
  DateTime? deletedAt,
  DateTime? dateFrom,
  DateTime? dateTo,
  DateTime? updatedAt,
  VectorClock? vectorClock,
  List<String>? labelIds,
}) => Metadata(
  id: id,
  createdAt: DateTime(2024, 3, 15, 8),
  updatedAt: updatedAt ?? DateTime(2024, 3, 15, 10),
  dateFrom: dateFrom ?? DateTime(2024, 3, 15, 9),
  dateTo: dateTo ?? DateTime(2024, 3, 15, 11),
  categoryId: categoryId,
  starred: starred,
  private: private,
  flag: flag,
  deletedAt: deletedAt,
  vectorClock: vectorClock ?? const VectorClock({'a': 1}),
  labelIds: labelIds,
);

JournalEntity entryOf({
  String text = 'baseline note',
  String? categoryId,
  bool? starred,
  bool? private,
  EntryFlag? flag,
  DateTime? deletedAt,
  DateTime? dateFrom,
  DateTime? dateTo,
  DateTime? updatedAt,
  VectorClock? vectorClock,
  List<String>? labelIds,
}) => JournalEntry(
  meta: metaOf(
    categoryId: categoryId,
    starred: starred,
    private: private,
    flag: flag,
    deletedAt: deletedAt,
    dateFrom: dateFrom,
    dateTo: dateTo,
    updatedAt: updatedAt,
    vectorClock: vectorClock,
    labelIds: labelIds,
  ),
  entryText: text.isEmpty ? null : EntryText(plainText: text),
);

JournalEntity taskOf({
  String title = 'Baseline task',
  String text = 'task notes',
  Duration? estimate,
  VectorClock? vectorClock,
  Set<String>? appliedChangeEffects,
  List<TaskStatus> statusHistory = const [],
  List<String>? checklistIds,
  TaskStatus? status,
  TaskPriority priority = TaskPriority.p2Medium,
  DateTime? due,
  String? languageCode,
  bool tracksPullRequests = false,
}) => Task(
  meta: metaOf(id: 'task-1', starred: true, vectorClock: vectorClock),
  data: TaskData(
    title: title,
    dateFrom: DateTime(2024, 3, 15, 9),
    dateTo: DateTime(2024, 3, 15, 11),
    statusHistory: statusHistory,
    status:
        status ??
        (statusHistory.isEmpty
            ? TaskStatus.open(
                id: 'st-1',
                createdAt: DateTime(2024, 3, 15, 9),
                utcOffset: 0,
              )
            : statusHistory.last),
    estimate: estimate,
    appliedChangeEffects: appliedChangeEffects,
    checklistIds: checklistIds,
    priority: priority,
    due: due,
    languageCode: languageCode,
    tracksPullRequests: tracksPullRequests,
  ),
  entryText: EntryText(plainText: text),
);

JournalEntity audioOf({required Duration duration}) => JournalAudio(
  meta: metaOf(id: 'audio-1'),
  data: AudioData(
    dateFrom: DateTime(2024, 3, 15, 9),
    dateTo: DateTime(2024, 3, 15, 11),
    audioFile: 'a.m4a',
    audioDirectory: '/audio',
    duration: duration,
  ),
);

/// A row of the conflicts table that holds [version].
Conflict conflictOf(
  JournalEntity version, {
  ConflictStatus status = ConflictStatus.unresolved,
  DateTime? createdAt,
}) => Conflict(
  id: version.meta.id,
  versionKey: version.meta.vectorClock?.canonicalKey ?? '',
  createdAt: createdAt ?? DateTime(2024, 3, 15, 12),
  updatedAt: createdAt ?? DateTime(2024, 3, 15, 12),
  serialized: jsonEncode(version.toJson()),
  schemaVersion: 1,
  status: status.index,
);

/// One entry of every type without a text, by the label its type goes by, with
/// the name of its own it has — empty for a type that has none.
final Map<String, (JournalEntity, String)> entriesOfEveryType = {
  'Text': (JournalEntry(meta: metaOf()), ''),
  'Photo': (testImageEntry.copyWith(entryText: null), ''),
  'Video': (
    JournalVideo(
      meta: metaOf(),
      data: VideoData(
        capturedAt: DateTime(2024, 3, 15),
        videoFile: 'launch.mp4',
        videoDirectory: '/videos/2024-03-15/',
      ),
    ),
    '',
  ),
  'Social media post': (socialPostEntry(text: null), ''),
  'Music': (listenEntry(), ''),
  'Audio': (testAudioEntry.copyWith(entryText: null), ''),
  'Task': (taskOf(title: 'Ship'), 'Ship'),
  'Event': (testRehearsalEvent, testRehearsalEvent.data.title),
  'Checklist': (
    Checklist(
      meta: metaOf(),
      data: const ChecklistData(
        title: 'Packing',
        linkedChecklistItems: [],
        linkedTasks: [],
      ),
    ),
    'Packing',
  ),
  'To Do': (
    ChecklistItem(
      meta: metaOf(),
      data: const ChecklistItemData(
        title: 'Sardines',
        isChecked: false,
        linkedChecklists: [],
      ),
    ),
    'Sardines',
  ),
  'Health': (testWeightEntry, ''),
  'Measured': (testMeasurementChocolateEntry.copyWith(entryText: null), ''),
  'AI Response': (
    AiResponseEntry(
      meta: metaOf(),
      data: const AiResponseData(
        model: 'm',
        systemMessage: '',
        prompt: '',
        thoughts: '',
        response: '',
      ),
    ),
    '',
  ),
  'Workout': (testWorkoutRunning, ''),
  'Habit': (testHabitCompletionEntry.copyWith(entryText: null), ''),
  'Survey': (
    SurveyEntry(
      meta: metaOf(),
      data: SurveyData(
        taskResult: RPTaskResult(identifier: 's'),
        scoreDefinitions: const {},
        calculatedScores: const {},
      ),
    ),
    '',
  ),
  'Day plan': (
    DayPlanEntry(
      meta: metaOf(),
      data: DayPlanData(
        planDate: DateTime(2024, 3, 15),
        status: const DayPlanStatus.draft(),
      ),
    ),
    '',
  ),
  'Rating': (testRatingEntry, ''),
  'Project': (
    ProjectEntry(
      meta: metaOf(),
      data: ProjectData(
        title: 'Habitat',
        status: ProjectStatus.active(
          id: 'p',
          createdAt: DateTime(2024, 3, 15),
          utcOffset: 0,
        ),
        dateFrom: DateTime(2024, 3, 15),
        dateTo: DateTime(2024, 3, 15),
      ),
    ),
    'Habitat',
  ),
  'Person': (testRelationship, testRelationship.data.title),
  'Check-in': (
    CheckInEntry(
      meta: metaOf(),
      data: const CheckInData(
        relationshipId: 'r',
        interactionType: CheckInInteractionType.call,
      ),
    ),
    '',
  ),
  'Goal': (
    GoalEntry(
      meta: metaOf(),
      data: const GoalData(
        title: 'Herring haul',
        statement: 'Five hauls a week',
        criteria: GoalCriterion.habit(
          criterionId: 'c',
          habitId: 'h',
          targetCount: 5,
          window: GoalWindow.rollingDays(count: 7),
        ),
        specVersion: 1,
        specVersionId: 'v1',
      ),
    ),
    'Herring haul',
  ),
  'Pull request': (
    PullRequestEntry(
      meta: metaOf(),
      data: PullRequestData(
        owner: 'penguins',
        repo: 'habitat',
        number: 1,
        snapshot: PullRequestSnapshot(
          observedAt: DateTime(2024, 3, 15),
          title: 'Seal the airlock',
          status: PullRequestStatus.open,
          htmlUrl: '',
          headSha: '',
          headRef: '',
          baseRef: '',
        ),
      ),
    ),
    'Seal the airlock',
  ),
  'Document': (taskDocumentEntry(clock: {'a': 1}), 'Client one-pager'),
};

/// [entity] with [title] as its `data.title`, whatever its type.
JournalEntity withTitle(JournalEntity entity, String title) {
  final json = jsonDecode(jsonEncode(entity.toJson())) as Map<String, dynamic>;
  (json['data'] as Map<String, dynamic>)['title'] = title;
  return JournalEntity.fromJson(json);
}
