import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The localized label for a check-in cadence — shared by the form and the
/// detail page. Values outside the presets (possible via sync, since the
/// data model keeps a free integer) get an honest "every N days" label
/// instead of being lumped into the nearest preset.
String relationshipCadenceLabel(BuildContext context, int days) =>
    switch (days) {
      7 => context.messages.relationshipCadenceWeekly,
      14 => context.messages.relationshipCadenceFortnightly,
      30 => context.messages.relationshipCadenceMonthly,
      90 => context.messages.relationshipCadenceQuarterly,
      final other => context.messages.relationshipCadenceEveryNDays(other),
    };

/// The localized label for a contact channel type — shared by the form's
/// channel editor and the detail page's channel list.
String contactChannelTypeLabel(BuildContext context, ContactChannelType type) =>
    switch (type) {
      ContactChannelType.phone => context.messages.contactChannelTypePhone,
      ContactChannelType.mobile => context.messages.contactChannelTypeMobile,
      ContactChannelType.email => context.messages.contactChannelTypeEmail,
      ContactChannelType.messaging =>
        context.messages.contactChannelTypeMessaging,
    };

/// The localized label for an interaction type — shared by the capture sheet
/// and the detail page's check-in rows.
String checkInInteractionLabel(
  BuildContext context,
  CheckInInteractionType type,
) => switch (type) {
  CheckInInteractionType.inPerson =>
    context.messages.checkInInteractionInPerson,
  CheckInInteractionType.call => context.messages.checkInInteractionCall,
  CheckInInteractionType.videoCall =>
    context.messages.checkInInteractionVideoCall,
  CheckInInteractionType.message => context.messages.checkInInteractionMessage,
  CheckInInteractionType.other => context.messages.checkInInteractionOther,
};

/// The localized label for a sentiment — shared by the capture sheet and the
/// detail page's check-in rows.
String checkInSentimentLabel(
  BuildContext context,
  CheckInSentiment sentiment,
) => switch (sentiment) {
  CheckInSentiment.delightful => context.messages.checkInSentimentDelightful,
  CheckInSentiment.good => context.messages.checkInSentimentGood,
  CheckInSentiment.neutral => context.messages.checkInSentimentNeutral,
  CheckInSentiment.strained => context.messages.checkInSentimentStrained,
  CheckInSentiment.difficult => context.messages.checkInSentimentDifficult,
};

/// [novelty] in the user's language.
String eventNoveltyLabel(BuildContext context, EventNovelty novelty) =>
    switch (novelty) {
      EventNovelty.routine => context.messages.eventsNoveltyRoutine,
      EventNovelty.different => context.messages.eventsNoveltyDifferent,
      EventNovelty.firstTime => context.messages.eventsNoveltyFirstTime,
    };

/// [intensity] in the user's language.
String eventIntensityLabel(BuildContext context, EventIntensity intensity) =>
    switch (intensity) {
      EventIntensity.light => context.messages.eventsIntensityLight,
      EventIntensity.clear => context.messages.eventsIntensityClear,
      EventIntensity.deep => context.messages.eventsIntensityDeep,
    };

/// Localized authored cadence used by progress and Watching surfaces.
String goalWindowLabel(BuildContext context, GoalWindow window) =>
    switch (window) {
      GoalWindowDay() => context.messages.goalWindowSingleDay,
      GoalWindowRollingDays(:final count) =>
        context.messages.goalWindowRollingDays(count),
      GoalWindowCalendarWeek() => context.messages.goalWindowCalendarWeek,
      GoalWindowCalendarMonth() => context.messages.goalWindowCalendarMonth,
    };
