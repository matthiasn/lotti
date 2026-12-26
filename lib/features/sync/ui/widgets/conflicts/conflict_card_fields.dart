import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';

/// The short values of an entry, in the order the card shows them.
const List<EntryField> conflictValueFields = [
  EntryField.status,
  EntryField.eventStatus,
  EntryField.projectStatus,
  EntryField.personStatus,
  EntryField.checked,
  EntryField.archived,
  EntryField.measurement,
  EntryField.health,
  EntryField.habitOutcome,
  EntryField.interaction,
  EntryField.sentiment,
  EntryField.stars,
  EntryField.novelty,
  EntryField.intensity,
  EntryField.priority,
  EntryField.dueDate,
  EntryField.targetDate,
  EntryField.estimate,
  EntryField.nickname,
  EntryField.important,
  EntryField.cadence,
  EntryField.birthday,
  EntryField.language,
  EntryField.aiProfile,
  EntryField.memoryMark,
  EntryField.place,
  EntryField.starred,
  EntryField.private,
  EntryField.flag,
  EntryField.dateFrom,
  EntryField.dateTo,
  EntryField.audioDuration,
];

/// The values that take lines of their own under their name.
const List<EntryField> conflictLongFields = [
  EntryField.workout,
  EntryField.surveyScores,
  EntryField.goal,
  EntryField.dayPlan,
  EntryField.ratingAnswers,
  EntryField.ratingNote,
  EntryField.topics,
  EntryField.payAttentionTo,
  EntryField.avoid,
  EntryField.knownTerms,
  EntryField.contactChannels,
  EntryField.transcripts,
];

/// The values that are pictures.
const List<EntryField> conflictPictureFields = [
  EntryField.coverImage,
  EntryField.avatar,
  EntryField.banner,
];

/// What is no part of what an entry says at a glance: it is shown only where
/// the versions differ in it.
const Set<EntryField> conflictAsides = {
  EntryField.dateTo,
  EntryField.novelty,
  EntryField.intensity,
  EntryField.nickname,
  EntryField.cadence,
  EntryField.birthday,
  EntryField.language,
  EntryField.aiProfile,
  EntryField.memoryMark,
  EntryField.place,
  EntryField.ratingNote,
  EntryField.topics,
  EntryField.payAttentionTo,
  EntryField.avoid,
  EntryField.knownTerms,
  EntryField.contactChannels,
  EntryField.transcripts,
  ...conflictPictureFields,
};
