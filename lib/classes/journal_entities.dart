import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/day_audio_context.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/goal_data.dart';
import 'package:lotti/classes/health.dart';
import 'package:lotti/classes/listen_data.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/pull_request_data.dart';
import 'package:lotti/classes/rating_data.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:research_package/model.dart';

part 'journal_entities.freezed.dart';
part 'journal_entities.g.dart';

enum EntryFlag {
  none,
  import,
  followUpNeeded,
}

/// What the owner said about an entry as a memory in the time tunnel: one
/// that mattered gets more room and comes up first, a quiet one never comes
/// up by itself. Unset on almost every entry.
enum MemoryMark {
  mattered,

  /// Stored under the name it had in 1.1.145, so marks set there stay and that
  /// build keeps the ones set here.
  @JsonValue('shrink')
  quiet,
}

@freezed
abstract class Metadata with _$Metadata {
  const factory({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime dateFrom,
    required DateTime dateTo,
    String? categoryId,
    List<String>? labelIds,
    int? utcOffset,
    String? timezone,
    VectorClock? vectorClock,
    DateTime? deletedAt,
    EntryFlag? flag,
    bool? starred,
    bool? private,

    /// When `JournalDb.purgeDeleted` compacted this deleted entry to a
    /// tombstone ([JournalEntityTombstone]). Null on every entry that holds
    /// its own fields. Left out of the JSON while null, so every other
    /// entry serializes as it did before the field existed.
    @JsonKey(includeIfNull: false) DateTime? purgedAt,

    /// The owner's mark on this entry as a memory, set from an opened card
    /// in the time tunnel. Left out of the JSON while null, like
    /// [purgedAt]; a value a newer build wrote and this one does not know
    /// reads as unset.
    @JsonKey(
      includeIfNull: false,
      unknownEnumValue: JsonKey.nullForUndefinedEnumValue,
    )
    MemoryMark? memoryMark,
  }) = _Metadata;

  factory fromJson(Map<String, dynamic> json) => _$MetadataFromJson(json);
}

/// The tombstone a purge leaves of a deleted entry (ADR 0095).
///
/// A purge removes a deleted entry's files and fields but keeps its id, its
/// dates, its vector clock and its deletion, so the deletion stays a version
/// like any other: backfill still serves it to a device that missed it, and a
/// late copy of an older version is still refused. [Metadata.purgedAt] marks
/// it. The tombstone is a [JournalEntry], the one variant with no required
/// fields to keep — except for an image or an audio recording, which keeps
/// its variant and the fields that name its file (ADR 0131). A build before
/// #4534 purges a deleted row together with its file, and finds that file
/// through those fields; a plain entry in its place left the file behind.
extension JournalEntityTombstone on JournalEntity {
  /// Whether this is a purge's tombstone rather than an entry with fields.
  bool get isPurgedTombstone => meta.purgedAt != null;

  /// This deleted entry reduced to its tombstone, purged at [purgedAt]: the
  /// id, dates, clock and deletion, and for media the path of its file.
  JournalEntity toPurgedTombstone(DateTime purgedAt) {
    final tombstoneMeta = Metadata(
      id: meta.id,
      createdAt: meta.createdAt,
      updatedAt: meta.updatedAt,
      dateFrom: meta.dateFrom,
      dateTo: meta.dateTo,
      vectorClock: meta.vectorClock,
      deletedAt: meta.deletedAt ?? purgedAt,
      purgedAt: purgedAt,
    );
    return switch (this) {
      JournalImage(:final data) => JournalEntity.journalImage(
        meta: tombstoneMeta,
        data: ImageData(
          capturedAt: data.capturedAt,
          imageId: data.imageId,
          imageFile: data.imageFile,
          imageDirectory: data.imageDirectory,
        ),
      ),
      JournalAudio(:final data) => JournalEntity.journalAudio(
        meta: tombstoneMeta,
        data: AudioData(
          dateFrom: data.dateFrom,
          dateTo: data.dateTo,
          audioFile: data.audioFile,
          audioDirectory: data.audioDirectory,
          duration: data.duration,
        ),
      ),
      JournalVideo(:final data) => JournalEntity.journalVideo(
        meta: tombstoneMeta,
        data: VideoData(
          capturedAt: data.capturedAt,
          videoFile: data.videoFile,
          videoDirectory: data.videoDirectory,
        ),
      ),
      _ => JournalEntity.journalEntry(meta: tombstoneMeta),
    };
  }
}

extension JournalAudioCorrections on JournalAudio {
  /// The transcript made last, whose corrections are the ones that count.
  AudioTranscript? get newestTranscript {
    final transcripts = data.transcripts;
    if (transcripts == null || transcripts.isEmpty) return null;
    return transcripts.reduce((a, b) => b.created.isAfter(a.created) ? b : a);
  }

  /// The proposals waiting for the user. While there are any, no summary of
  /// this recording is written.
  List<TranscriptCorrection> get pendingCorrections => [
    ...?newestTranscript?.corrections?.where((c) => c.isPending),
  ];
}

/// The one definition of "this entry carries the user-facing flag".
///
/// [EntryFlag] is three-valued and is *cleared by writing* [EntryFlag.none],
/// never by writing null — so `flag != null` does not answer this question.
/// Null means the flag was never set, [EntryFlag.none] means it was set and
/// then cleared, and both are off.
///
/// It lives here because the predicate had been spelled out at every reader —
/// the detail header, both list cards, the linked-entries filter and the
/// `•••` menu's toggle chip — and an unnamed concept copied six times is a
/// concept one copy can drift away from. One did: the chip asked
/// `flag != null` and so stayed lit for the rest of the life of any entry that
/// had ever been flagged.
extension MetadataFlag on Metadata {
  bool get isFlagged => flag == EntryFlag.import;
}

@freezed
abstract class ImageData with _$ImageData {
  const factory({
    required DateTime capturedAt,
    required String imageId,
    required String imageFile,
    required String imageDirectory,
    Geolocation? geolocation,
    AiWorkAttribution? aiAttribution,

    /// Base64 ThumbHash of the picture: a few dozen bytes that decode into a
    /// blurred stand-in, drawn until the file itself is on disk. A rendering
    /// hint only — absent for everything but the demo catalog today, and
    /// never required.
    String? thumbHash,

    /// When the photo was taken by the satellite clock in its own EXIF (UTC),
    /// read at import. Null when the file carried none — a screenshot, a
    /// picture a messenger stripped — and for every photo imported before
    /// this was read. Never derived from [geolocation], and it says nothing
    /// about where; [capturedAt] can be when the file was saved.
    @JsonKey(includeIfNull: false) DateTime? gpsTimestamp,
  }) = _ImageData;

  factory fromJson(Map<String, dynamic> json) => _$ImageDataFromJson(json);
}

@freezed
abstract class VideoData with _$VideoData {
  const factory({
    required DateTime capturedAt,
    required String videoFile,

    /// Documents-relative, with a leading and a trailing slash, like
    /// [ImageData.imageDirectory].
    required String videoDirectory,

    /// Null when the file does not say, or no player has opened it yet.
    Duration? duration,
  }) = _VideoData;

  factory fromJson(Map<String, dynamic> json) => _$VideoDataFromJson(json);
}

@freezed
abstract class AudioData with _$AudioData {
  const factory({
    required DateTime dateFrom,
    required DateTime dateTo,
    required String audioFile,
    required String audioDirectory,
    required Duration duration,
    @Default(false) bool autoTranscribeWasActive,
    String? language,
    List<AudioTranscript>? transcripts,
    @Default(<String, AudioTranscriptTiming>{})
    Map<String, AudioTranscriptTiming> transcriptTimings,
    DayAudioContext? dayContext,

    /// The calendar day the recording is about, as that day's UTC midnight
    /// (`GoalWindow.dayUtc`), when someone said so: the user on the
    /// recording's row, or a goal's coach from a recording that names one
    /// earlier day. Never derived from when it was made, which `dateFrom`
    /// keeps. Null for a recording nobody filed, which reads as its own day.
    @JsonKey(includeIfNull: false) DateTime? referencedDay,

    /// True while a goal check-in recorded for [referencedDay] waits for the
    /// user to confirm it (ADR 0251): it is kept, synced and transcribed, and
    /// counts for nothing. Null for every other recording.
    @JsonKey(includeIfNull: false) bool? unconfirmed,

    /// The passage worth hearing again, chosen by an agent or the user. Null
    /// while nobody has looked for one.
    @JsonKey(includeIfNull: false) AudioHighlight? highlight,
  }) = _AudioData;

  factory fromJson(Map<String, dynamic> json) => _$AudioDataFromJson(json);
}

@freezed
abstract class AudioTranscript with _$AudioTranscript {
  const factory({
    required DateTime created,
    required String library,
    required String model,
    required String detectedLanguage,
    required String transcript,
    Duration? processingTime,
    String? id,
    AiWorkAttribution? aiAttribution,
    String? processingJobId,

    /// Proposed replacements for words of [transcript], which itself stays
    /// as heard. Left out of the JSON while there are none.
    @JsonKey(includeIfNull: false) List<TranscriptCorrection>? corrections,

    /// Set while the recording's summary is held back for the pending
    /// [corrections]: deciding the last one writes it.
    @JsonKey(includeIfNull: false) bool? summaryAwaitsReview,
  }) = _AudioTranscript;

  factory fromJson(Map<String, dynamic> json) =>
      _$AudioTranscriptFromJson(json);
}

@freezed
abstract class SurveyData with _$SurveyData {
  const factory({
    required RPTaskResult taskResult,
    required Map<String, Set<String>> scoreDefinitions,
    required Map<String, int> calculatedScores,
  }) = _SurveyData;

  factory fromJson(Map<String, dynamic> json) => _$SurveyDataFromJson(json);
}

@freezed
sealed class JournalEntity with _$JournalEntity {
  const factory journalEntry({
    required Metadata meta,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = JournalEntry;

  const factory journalImage({
    required Metadata meta,
    required ImageData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = JournalImage;

  const factory journalVideo({
    required Metadata meta,
    required VideoData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = JournalVideo;

  const factory journalAudio({
    required Metadata meta,
    required AudioData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = JournalAudio;

  const factory task({
    required Metadata meta,
    required TaskData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = Task;

  const factory event({
    required Metadata meta,
    required EventData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = JournalEvent;

  const factory checklistItem({
    required Metadata meta,
    required ChecklistItemData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = ChecklistItem;

  const factory checklist({
    required Metadata meta,
    required ChecklistData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = Checklist;

  const factory quantitative({
    required Metadata meta,
    required QuantitativeData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = QuantitativeEntry;

  const factory measurement({
    required Metadata meta,
    required MeasurementData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = MeasurementEntry;

  const factory aiResponse({
    required Metadata meta,
    required AiResponseData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = AiResponseEntry;

  const factory workout({
    required Metadata meta,
    required WorkoutData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = WorkoutEntry;

  const factory habitCompletion({
    required Metadata meta,
    required HabitCompletionData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = HabitCompletionEntry;

  const factory survey({
    required Metadata meta,
    required SurveyData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = SurveyEntry;

  const factory dayPlan({
    required Metadata meta,
    required DayPlanData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = DayPlanEntry;

  const factory rating({
    required Metadata meta,
    required RatingData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = RatingEntry;

  const factory project({
    required Metadata meta,
    required ProjectData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = ProjectEntry;

  const factory relationship({
    required Metadata meta,
    required RelationshipData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = RelationshipEntry;

  const factory checkIn({
    required Metadata meta,
    required CheckInData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = CheckInEntry;

  /// A long-term goal the user authored, and the container its check-ins
  /// hang from. Also the shape of each immutable spec snapshot — see
  /// [GoalData.snapshotOf].
  const factory goal({
    required Metadata meta,
    required GoalData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = GoalEntry;

  /// A GitHub pull request linked to a task, with the snapshot of it the
  /// last successful refresh observed — see [PullRequestData].
  const factory pullRequest({
    required Metadata meta,
    required PullRequestData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = PullRequestEntry;

  /// A markdown document a task holds: its title and which version it
  /// shows — see [TaskDocumentData] and ADR 0167.
  const factory taskDocument({
    required Metadata meta,
    required TaskDocumentData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = TaskDocumentEntry;

  /// One immutable version of a task document's text — see
  /// [TaskDocumentVersionData].
  const factory taskDocumentVersion({
    required Metadata meta,
    required TaskDocumentVersionData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = TaskDocumentVersionEntry;

  /// A post imported from the user's own export of a social platform — see
  /// [SocialPostData].
  const factory socialPost({
    required Metadata meta,
    required SocialPostData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = SocialPostEntry;

  /// A song or an episode the user listened to, imported from their Spotify
  /// history.
  const factory listen({
    required Metadata meta,
    required ListenData data,
    EntryText? entryText,
    Geolocation? geolocation,
  }) = ListenEntry;

  factory fromJson(Map<String, dynamic> json) => _$JournalEntityFromJson(json);
}

extension JournalEntityExtension on JournalEntity {
  /// A photo has it in its data as well.
  JournalEntity get withoutGeolocation => switch (this) {
    final JournalImage photo => photo.copyWith(
      geolocation: null,
      data: photo.data.copyWith(geolocation: null),
    ),
    final other => other.copyWith(geolocation: null),
  };

  /// Whether this is an event no model may read yet
  /// ([EventDataHold.isHeldFromModels]).
  bool get isHeldFromModels => switch (this) {
    JournalEvent(:final data) => data.isHeldFromModels,
    _ => false,
  };

  String get id => meta.id;
  String? get categoryId => meta.categoryId;
  bool get isDeleted => meta.deletedAt != null;

  /// Whether a task shows this entry in a section of its own — Linked
  /// tasks, Pull requests, Documents — so its history of linked entries
  /// leaves it out.
  bool get hasOwnTaskSection =>
      this is Task || this is PullRequestEntry || this is TaskDocumentEntry;

  /// What a write of this entry tells [parentId], an entry it is linked to,
  /// when it is nothing that counts there: a photo, or a recording not
  /// confirmed yet.
  String? uncountedNotification(String parentId) => switch (this) {
    JournalImage() => linkedPhotoNotification(parentId),
    JournalAudio(:final data) when data.unconfirmed ?? false =>
      linkedUnconfirmedNotification(parentId),
    _ => null,
  };

  Set<String> get affectedIds {
    final ids = <String>{id};

    switch (this) {
      case final HabitCompletionEntry habitCompletion:
        ids
          ..add(habitCompletion.data.habitId)
          ..add(habitCompletionNotification);

      case final Checklist checklist:
        ids
          ..addAll(checklist.data.linkedChecklistItems)
          ..addAll(checklist.data.linkedTasks);

      case final ChecklistItem checklistItem:
        ids.addAll(checklistItem.data.linkedChecklists);

      case final QuantitativeEntry quantitative:
        ids.add(quantitative.data.dataType);

      case SurveyEntry():
        ids.add(surveyNotification);

      case JournalEvent():
        ids.add(eventNotification);

      case JournalImage():
        ids.add(imageNotification);

      case JournalVideo():
        ids.add(videoNotification);

      case JournalAudio():
        ids.add(audioNotification);

      case Task():
        ids.add(taskNotification);

      case AiResponseEntry():
        ids.add(aiResponseNotification);

      case JournalEntry():
        ids.add(textEntryNotification);

      case final WorkoutEntry workout:
        ids
          ..add(workoutNotification)
          ..add(workout.data.workoutType);

      case final MeasurementEntry measurement:
        ids.add(measurement.data.dataTypeId);

      case DayPlanEntry():
        ids.add(dayPlanNotification);

      case RatingEntry():
        ids.add(ratingNotification);

      case ProjectEntry():
        ids.add(projectNotification);

      case RelationshipEntry():
        ids.add(relationshipNotification);

      case final CheckInEntry checkIn:
        ids
          ..add(checkIn.data.relationshipId)
          ..add(checkInNotification);

      // A spec snapshot also wakes its goal: the version history is part of
      // what the goal surface renders, so writing one must refresh the goal
      // that owns it, not only the snapshot row.
      case final GoalEntry goal:
        ids
          ..addAll([?goal.data.snapshotOf])
          ..add(goalNotification);

      case PullRequestEntry():
        ids.add(pullRequestNotification);

      case TaskDocumentEntry():
        ids.add(taskDocumentNotification);

      // A new version also wakes its document: the document page and the
      // task's section render the current text, so writing a version must
      // refresh the document that owns it, not only the version row.
      case final TaskDocumentVersionEntry version:
        ids
          ..add(version.data.documentId)
          ..add(taskDocumentNotification);

      case SocialPostEntry():
        ids.add(socialPostNotification);

      case ListenEntry():
        ids.add(listenNotification);
    }

    return ids;
  }
}
