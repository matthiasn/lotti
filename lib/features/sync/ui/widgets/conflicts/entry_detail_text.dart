import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/health.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/rating_data.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/supported_language.dart';
import 'package:lotti/features/ai/state/inference_profile_controller.dart';
import 'package:lotti/features/ratings/ui/rating_utils.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:lotti/widgets/misc/entry_value_labels.dart';
import 'package:material_ui/material_ui.dart';

/// What each field of `entry_details.dart` is called.
String entryDetailLabel(EntryField field, AppLocalizations messages) =>
    switch (field) {
      EntryField.checked => messages.conflictFieldChecked,
      EntryField.archived => messages.conflictFieldArchived,
      EntryField.measurement ||
      EntryField.health ||
      EntryField.workout ||
      EntryField.surveyScores => messages.conflictFieldValue,
      EntryField.habitOutcome => messages.conflictFieldOutcome,
      EntryField.stars => messages.conflictFieldStars,
      EntryField.novelty => messages.conflictFieldNovelty,
      EntryField.intensity => messages.conflictFieldIntensity,
      EntryField.eventStatus ||
      EntryField.projectStatus ||
      EntryField.personStatus => messages.conflictFieldStatus,
      EntryField.targetDate => messages.projectTargetDateLabel,
      EntryField.nickname => messages.relationshipNicknameLabel,
      EntryField.knownTerms => messages.relationshipKnownTermsLabel,
      EntryField.important => messages.conflictFieldImportant,
      EntryField.cadence => messages.conflictFieldCadence,
      EntryField.birthday => messages.relationshipBirthdayLabel,
      EntryField.contactChannels => messages.relationshipFormReachTitle,
      EntryField.avatar => messages.relationshipPhotoCardTitle,
      EntryField.banner => messages.relationshipPhotoBanner,
      EntryField.interaction => messages.conflictFieldInteraction,
      EntryField.sentiment => messages.checkInMoreCaptionFeeling,
      EntryField.topics => messages.checkInTopicsLabel,
      EntryField.payAttentionTo => messages.checkInPayAttentionLabel,
      EntryField.avoid => messages.checkInAvoidLabel,
      EntryField.goal => messages.goalSetupPartGoal,
      EntryField.dayPlan => messages.conflictFieldDayPlan,
      EntryField.transcripts => messages.conflictFieldTranscripts,
      EntryField.ratingAnswers => messages.conflictFieldRatingAnswers,
      EntryField.ratingNote => messages.eventsTimelineNote,
      EntryField.coverImage => messages.conflictFieldCover,
      EntryField.language => messages.taskLanguageLabel,
      EntryField.aiProfile => messages.taskAgentInferenceProfileLabel,
      EntryField.memoryMark => messages.conflictFieldMemory,
      EntryField.place => messages.conflictFieldPlace,
      _ => messages.conflictFieldOther,
    };

/// The fields whose value says by itself what it is.
const _selfExplaining = <EntryField>{
  EntryField.measurement,
  EntryField.health,
  EntryField.workout,
  EntryField.surveyScores,
  EntryField.habitOutcome,
  EntryField.eventStatus,
  EntryField.projectStatus,
  EntryField.personStatus,
  EntryField.stars,
  EntryField.interaction,
  EntryField.memoryMark,
};

/// What [raw] says without the name of its field beside it, given how it
/// reads with it, [text].
String entryDetailPhrase(
  EntryField field,
  AppLocalizations messages,
  String? raw,
  String text,
) => switch (field) {
  EntryField.checked when raw == null => messages.conflictValueNotChecked,
  EntryField.archived when raw == null => messages.conflictValueNotArchived,
  EntryField.important when raw == null => messages.conflictValueNotImportant,
  EntryField.checked ||
  EntryField.archived ||
  EntryField.important => entryDetailLabel(field, messages),
  _ when raw != null && _selfExplaining.contains(field) => text,
  _ => '${entryDetailLabel(field, messages)}: $text',
};

/// [raw], a value of `entryDetailValue`, as its own page words it.
String entryDetailText(
  BuildContext context,
  WidgetRef ref,
  EntryField field,
  String raw,
) {
  final messages = context.messages;
  final cache = ref.watch(entitiesCacheServiceProvider);
  Map<String, dynamic> map() => jsonDecode(raw) as Map<String, dynamic>;
  List<dynamic> list() => jsonDecode(raw) as List<dynamic>;
  String day(String iso) => switch (DateTime.tryParse(iso)) {
    null => iso,
    final date => deviceDateLabel(context, date),
  };
  switch (field) {
    case EntryField.checked:
    case EntryField.archived:
    case EntryField.important:
      return messages.conflictValueYes;
    case EntryField.measurement:
      final data = MeasurementData.fromJson(map());
      final type = cache?.getDataTypeById(data.dataTypeId);
      return type == null
          ? '${messages.measurableNotFound}: ${nf.format(data.value)}'
          : entryTextForMeasurable(
              data,
              type,
              removedChoiceLabel: messages.measurableChoiceNotFound,
            );
    case EntryField.health:
      // To two decimals, not the one of the health page: a small difference is
      // to be seen here.
      final data = QuantitativeData.fromJson(map());
      return '${humanHealthTypeName(data.dataType)}: ${nf.format(data.value)} '
          '${humanHealthUnit(data)}';
    case EntryField.workout:
      return entryTextForWorkout(
        WorkoutData.fromJson(map()),
      ).split('\n').join(' · ');
    case EntryField.surveyScores:
      final scores = map()['calculatedScores'] as Map<String, dynamic>;
      return scores.isEmpty
          ? messages.conflictValueAbsent
          : [
              for (final MapEntry(:key, :value) in scores.entries)
                '$key: $value',
            ].join(', ');
    case EntryField.habitOutcome:
      final data = map();
      final habit = cache?.getHabitById(data['habitId'] as String?)?.name;
      final outcome = switch (data['completionType']) {
        'success' => messages.habitCompletionStatusCompleted,
        'skip' => messages.habitCompletionStatusSkipped,
        'fail' => messages.habitCompletionStatusFailed,
        _ => messages.habitCompletionStatusOpen,
      };
      return habit == null ? outcome : '$habit: $outcome';
    case EntryField.stars:
      return messages.conflictValueStars(nf.format(num.parse(raw)));
    case EntryField.novelty:
      final value = EventNovelty.values.asNameMap()[raw];
      return value == null ? raw : eventNoveltyLabel(context, value);
    case EntryField.intensity:
      final value = EventIntensity.values.asNameMap()[raw];
      return value == null ? raw : eventIntensityLabel(context, value);
    case EntryField.eventStatus:
      return EventStatus.values.asNameMap()[raw]?.localizedLabel(context) ??
          raw;
    case EntryField.projectStatus:
      final [name, ...reason] = raw.split(statusReasonSeparator);
      return [
        switch (name) {
          'open' => messages.projectStatusOpen,
          'active' => messages.projectStatusActive,
          'monitoring' => messages.projectStatusMonitoring,
          'onHold' => messages.projectStatusOnHold,
          'completed' => messages.projectStatusCompleted,
          'archived' => messages.projectStatusArchived,
          _ => name,
        },
        ...reason,
      ].join(statusReasonSeparator);
    case EntryField.personStatus:
      return switch (raw) {
        'active' => messages.relationshipStatusActive,
        'dormant' => messages.relationshipStatusDormant,
        'archived' => messages.relationshipStatusArchived,
        _ => raw,
      };
    case EntryField.targetDate:
    case EntryField.birthday:
      return day(raw);
    case EntryField.knownTerms:
    case EntryField.topics:
      return list().join(', ');
    case EntryField.cadence:
      return relationshipCadenceLabel(context, int.parse(raw));
    case EntryField.contactChannels:
      return [
        for (final json in list())
          if (ContactChannel.fromJson(json as Map<String, dynamic>)
              case final channel)
            _channelLine(context, channel),
      ].join('\n');
    case EntryField.interaction:
      final value = CheckInInteractionType.values.asNameMap()[raw];
      return value == null ? raw : checkInInteractionLabel(context, value);
    case EntryField.sentiment:
      final value = CheckInSentiment.values.asNameMap()[raw];
      return value == null ? raw : checkInSentimentLabel(context, value);
    case EntryField.goal:
      final data = map();
      return [
        data['statement'],
        ..._criteria(
          context,
          ref,
          GoalCriterion.fromJson(data['criteria'] as Map<String, dynamic>),
        ),
        if (data['startDate'] case final String date)
          '${messages.conflictFieldStart}: ${day(date)}',
        if (data['targetDate'] case final String date)
          '${messages.projectTargetDateLabel}: ${day(date)}',
        ?data['rationale'],
      ].join('\n');
    case EntryField.dayPlan:
      final data = map();
      final blocks = [
        for (final json in data['plannedBlocks'] as List<dynamic>? ?? const [])
          PlannedBlock.fromJson(json as Map<String, dynamic>),
      ].sortedBy((block) => block.startTime);
      return [
        ?data['dayLabel'],
        if (blocks.isEmpty) messages.conflictValueAbsent,
        for (final block in blocks)
          [
            '${deviceClockLabel(context, block.startTime)}–${deviceClockLabel(context, block.endTime)}',
            block.title ??
                cache?.getCategoryById(block.categoryId)?.name ??
                messages.projectsUnavailableCategory,
          ].join(' '),
      ].join('\n');
    case EntryField.ratingAnswers:
      return [
        for (final json in list())
          if (RatingDimension.fromJson(json as Map<String, dynamic>)
              case final answer)
            [
              answer.question ?? answer.key,
              findOptionLabel(
                answer.value,
                answer.optionLabels ?? const [],
                values: answer.optionValues,
              ),
            ].join(' '),
      ].join('\n');
    case EntryField.transcripts:
      return [
        for (final json in map()['transcripts'] as List<dynamic>)
          if (AudioTranscript.fromJson(json as Map<String, dynamic>)
              case final transcript)
            [
              deviceTimestampLabel(context, transcript.created),
              '${transcript.model}: ${transcript.transcript.trim()}',
            ].join(' · '),
      ].join('\n');
    case EntryField.language:
      return SupportedLanguage.fromCode(raw)?.localizedName(context) ?? raw;
    case EntryField.aiProfile:
      final profiles = ref.watch(inferenceProfileControllerProvider).value;
      return profiles == null
          ? '…'
          : profiles.firstWhereOrNull((profile) => profile.id == raw)?.name ??
                messages.inferenceProfileDetailNotFound;
    case EntryField.coverImage:
    case EntryField.avatar:
    case EntryField.banner:
      return messages.entryTypeLabelJournalImage;
    case EntryField.memoryMark:
      return raw == MemoryMark.mattered.name
          ? messages.timeTunnelMattered
          : messages.timeTunnelQuietMemory;
    case EntryField.place:
      final place = map();
      return [
        for (final key in const ['latitude', 'longitude'])
          (place[key] as num).toStringAsFixed(5),
      ].join(', ');
    // A text, as it is.
    // ignore: no_default_cases
    default:
      return raw;
  }
}

String _channelLine(BuildContext context, ContactChannel channel) {
  final kind = [
    contactChannelTypeLabel(context, channel.type),
    ?channel.label,
  ].join(', ');
  return '$kind: ${channel.value}';
}

/// What a goal counts, a line for each thing: its name, its target and the
/// time that is for.
Iterable<String> _criteria(
  BuildContext context,
  WidgetRef ref,
  GoalCriterion criterion,
) {
  final messages = context.messages;
  final cache = ref.watch(entitiesCacheServiceProvider);
  String line(
    String name,
    GoalDirection direction,
    num target,
    String? unit,
    GoalWindow window,
  ) => [
    criterion.title ?? name,
    if (direction == GoalDirection.atLeast) '≥' else '≤',
    nf.format(target),
    if (unit != null && unit.isNotEmpty) unit,
    '· ${goalWindowLabel(context, window)}',
  ].join(' ');
  return switch (criterion) {
    GoalCriterionHabit(:final habitId, :final targetCount, :final window) => [
      line(
        cache?.getHabitById(habitId)?.name ??
            messages.entryTypeLabelHabitCompletionEntry,
        GoalDirection.atLeast,
        targetCount,
        null,
        window,
      ),
    ],
    GoalCriterionMetric(
      :final dataType,
      :final direction,
      :final target,
      :final window,
    ) =>
      [line(humanHealthTypeName(dataType), direction, target, null, window)],
    GoalCriterionMeasurable(
      :final dataTypeId,
      :final direction,
      :final target,
      :final window,
    ) =>
      [
        if (cache?.getDataTypeById(dataTypeId) case final type)
          line(
            type?.displayName ?? messages.measurableNotFound,
            direction,
            target,
            type?.unitName,
            window,
          ),
      ],
    GoalCriterionCategoryTime(
      :final categoryId,
      :final direction,
      :final targetHours,
      :final window,
    ) =>
      [
        line(
          cache?.getCategoryById(categoryId)?.name ??
              messages.projectsUnavailableCategory,
          direction,
          targetHours,
          'h',
          window,
        ),
      ],
    GoalCriterionLabelTime(
      :final labelId,
      :final direction,
      :final targetHours,
      :final window,
    ) =>
      [
        line(
          cache?.getLabelById(labelId)?.name ??
              messages.conflictLabelUnavailable,
          direction,
          targetHours,
          'h',
          window,
        ),
      ],
    GoalCriterionCheckInTime(
      :final direction,
      :final targetMinutes,
      :final window,
    ) =>
      [
        line(
          messages.relationshipCheckInsLabel,
          direction,
          targetMinutes,
          'min',
          window,
        ),
      ],
    GoalCriterionAllOf(:final criteria) ||
    GoalCriterionAnyOf(:final criteria) ||
    GoalCriterionAtLeastCount(:final criteria) => criteria.expand(
      (one) => _criteria(context, ref, one),
    ),
    GoalCriterionUnsupported() => [messages.conflictFieldOther],
  };
}
