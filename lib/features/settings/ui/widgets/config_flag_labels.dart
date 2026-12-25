import 'package:flutter/widgets.dart';
import 'package:lotti/classes/config_flag_placement.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves a [ConfigFlag] into a localized (title, subtitle) pair.
///
/// Lives here rather than on a page so the search filter, the Config Flags
/// list and the Sections list all read the same labels — a flag that moves
/// between those surfaces keeps its wording without a second edit.
typedef FlagLabelResolver = ({String title, String subtitle}) Function(
  ConfigFlag flag,
);

/// The presentation catalog for config flags: one glyph, one localized title
/// and one localized description per flag name.
///
/// Every surface that renders a toggle for a stored [ConfigFlag] goes through
/// here, except Settings → Notifications, which words its own rows as one
/// master switch and the kinds beneath it. The raw `ConfigFlag.description`
/// written by `initConfigFlags` is an English developer string and must never
/// reach a user — it survives only as the fallback for a flag this catalog has
/// no entry for, which in practice means a flag no surface lists.
abstract final class ConfigFlagLabels {
  static IconData iconFor(String flagName) {
    switch (flagName) {
      case privateFlag:
        return LottiIcons.lock;
      case recordLocationFlag:
        return LottiIcons.map;
      case enableTooltipFlag:
        return LottiIcons.info;
      case enableAiStreamingFlag:
        return LottiIcons.bolt;
      case enableAiSummaryTtsFlag:
        return LottiIcons.volume;
      case enableQueryChatFlag:
        return LottiIcons.chat;
      case enableCompanionFlag:
        return LottiIcons.moodGood;
      case enableFrontAgentFlag:
        return LottiIcons.assistant;
      case enableTimeTunnelFlag:
        return LottiIcons.route;
      case enableTimeTunnelFlightFlag:
        return LottiIcons.route;
      case enableYearInSpaceFlag:
        return LottiIcons.night;
      case enableLoggingFlag:
        return LottiIcons.bug;
      case enableMatrixFlag:
        return LottiIcons.sync;
      case resendAttachments:
        return LottiIcons.refresh;
      case enableHabitsPageFlag:
        return LottiIcons.repeat;
      case enableDashboardsPageFlag:
        return LottiIcons.dashboard;
      case enableUnifiedGoalsFlag:
        return LottiIcons.focus;
      case enableDailyOsPageFlag:
        return LottiIcons.today;
      case enableHomeWidgetsFlag:
      case homeWidgetTitlesFlag:
        return LottiIcons.dashboard;
      case enableVoiceNoteInboxFlag:
        return LottiIcons.mic;
      case enableEventsFlag:
        return LottiIcons.calendar;
      case enableRelationshipsFlag:
        return LottiIcons.people;
      case enableSessionRatingsFlag:
        return LottiIcons.star;
      case enableProjectsFlag:
        return LottiIcons.folder;
      case enableWhatsNewFlag:
        return LottiIcons.verified;
      case dailyOsOnboardingEnabledFlag:
        return LottiIcons.tip;
      case enableTaskDocumentsFlag:
        return LottiIcons.description;
      case enableForkHealingFlag:
        return LottiIcons.merge;
      default:
        return LottiIcons.settings;
    }
  }

  static String titleFor(BuildContext context, ConfigFlag flag) {
    switch (flag.name) {
      case privateFlag:
        return context.messages.configFlagPrivate;
      case recordLocationFlag:
        return context.messages.configFlagRecordLocation;
      case enableTooltipFlag:
        return context.messages.configFlagEnableTooltip;
      case enableAiStreamingFlag:
        return context.messages.configFlagEnableAiStreaming;
      case enableAiSummaryTtsFlag:
        return context.messages.configFlagEnableAiSummaryTts;
      case enableQueryChatFlag:
        return context.messages.configFlagEnableQueryChat;
      case enableCompanionFlag:
        return context.messages.configFlagEnableCompanion;
      case enableFrontAgentFlag:
        return context.messages.configFlagEnableFrontAgent;
      case enableTimeTunnelFlag:
        return context.messages.configFlagEnableTimeTunnel;
      case enableTimeTunnelFlightFlag:
        return context.messages.configFlagEnableTimeTunnelFlight;
      case enableYearInSpaceFlag:
        return context.messages.yearInSpaceTitle;
      case enableLoggingFlag:
        return context.messages.configFlagEnableLogging;
      case enableMatrixFlag:
        return context.messages.configFlagEnableMatrix;
      case enableHomeWidgetsFlag:
        return context.messages.configFlagEnableHomeWidgets;
      case homeWidgetTitlesFlag:
        return context.messages.configFlagHomeWidgetTitles;
      case enableVoiceNoteInboxFlag:
        return context.messages.configFlagEnableVoiceNoteInbox;
      case resendAttachments:
        return context.messages.configFlagResendAttachments;
      case enableHabitsPageFlag:
        return context.messages.configFlagEnableHabitsPage;
      case enableDashboardsPageFlag:
        return context.messages.configFlagEnableDashboardsPage;
      case enableUnifiedGoalsFlag:
        return context.messages.configFlagEnableUnifiedGoals;
      case enableDailyOsPageFlag:
        return context.messages.configFlagEnableDailyOs;
      case enableEventsFlag:
        return context.messages.configFlagEnableEvents;
      case enableRelationshipsFlag:
        return context.messages.configFlagEnableRelationships;
      case enableSessionRatingsFlag:
        return context.messages.configFlagEnableSessionRatings;
      case enableProjectsFlag:
        return context.messages.configFlagEnableProjects;
      case enableWhatsNewFlag:
        return context.messages.configFlagEnableWhatsNew;
      case dailyOsOnboardingEnabledFlag:
        return context.messages.configFlagDailyOsOnboardingEnabled;
      case enableTaskDocumentsFlag:
        return context.messages.configFlagEnableTaskDocuments;
      case enableForkHealingFlag:
        return context.messages.configFlagEnableForkHealing;
      default:
        return flag.name;
    }
  }

  static String subtitleFor(BuildContext context, ConfigFlag flag) {
    switch (flag.name) {
      case privateFlag:
        return context.messages.configFlagPrivateDescription;
      case recordLocationFlag:
        return context.messages.configFlagRecordLocationDescription;
      case enableTooltipFlag:
        return context.messages.configFlagEnableTooltipDescription;
      case enableAiStreamingFlag:
        return context.messages.configFlagEnableAiStreamingDescription;
      case enableAiSummaryTtsFlag:
        return context.messages.configFlagEnableAiSummaryTtsDescription;
      case enableQueryChatFlag:
        return context.messages.configFlagEnableQueryChatDescription;
      case enableCompanionFlag:
        return context.messages.configFlagEnableCompanionDescription;
      case enableFrontAgentFlag:
        return context.messages.configFlagEnableFrontAgentDescription;
      case enableTimeTunnelFlag:
        return context.messages.configFlagEnableTimeTunnelDescription;
      case enableTimeTunnelFlightFlag:
        return context.messages.configFlagEnableTimeTunnelFlightDescription;
      case enableYearInSpaceFlag:
        return context.messages.configFlagEnableYearInSpaceDescription;
      case enableLoggingFlag:
        return context.messages.configFlagEnableLoggingDescription;
      case enableMatrixFlag:
        return context.messages.configFlagEnableMatrixDescription;
      case enableHomeWidgetsFlag:
        return context.messages.configFlagEnableHomeWidgetsDescription;
      case homeWidgetTitlesFlag:
        return context.messages.configFlagHomeWidgetTitlesDescription;
      case enableVoiceNoteInboxFlag:
        return context.messages.configFlagEnableVoiceNoteInboxDescription;
      case resendAttachments:
        return context.messages.configFlagResendAttachmentsDescription;
      case enableHabitsPageFlag:
        return context.messages.configFlagEnableHabitsPageDescription;
      case enableDashboardsPageFlag:
        return context.messages.configFlagEnableDashboardsPageDescription;
      case enableUnifiedGoalsFlag:
        return context.messages.configFlagEnableUnifiedGoalsDescription;
      case enableDailyOsPageFlag:
        return context.messages.configFlagEnableDailyOsDescription;
      case enableEventsFlag:
        return context.messages.configFlagEnableEventsDescription;
      case enableRelationshipsFlag:
        return context.messages.configFlagEnableRelationshipsDescription;
      case enableSessionRatingsFlag:
        return context.messages.configFlagEnableSessionRatingsDescription;
      case enableProjectsFlag:
        return context.messages.configFlagEnableProjectsDescription;
      case enableWhatsNewFlag:
        return context.messages.configFlagEnableWhatsNewDescription;
      case dailyOsOnboardingEnabledFlag:
        return context.messages.configFlagDailyOsOnboardingEnabledDescription;
      case enableTaskDocumentsFlag:
        return context.messages.configFlagEnableTaskDocumentsDescription;
      case enableForkHealingFlag:
        return context.messages.configFlagEnableForkHealingDescription;
      default:
        return flag.description;
    }
  }

  /// The resolver [FlagLabelResolver] callers pass to the search filter and
  /// the row builders — one closure over the active locale's catalog.
  static FlagLabelResolver resolverFor(BuildContext context) =>
      (flag) => (
        title: titleFor(context, flag),
        subtitle: subtitleFor(context, flag),
      );

  /// The navigation label a section flag switches on, or `null` for a flag
  /// that adds no destination.
  ///
  /// *Settings → Sections* is a list of the app's parts, so a row is titled
  /// with the part rather than with "Enable … page" — on a page where every
  /// row is a switch, the verb is noise and the trailing "page" is only on
  /// some of them. Reusing the `navTabTitle*` strings instead of minting new
  /// ones is the point: the row cannot end up worded differently from the
  /// destination it produces, and no catalog needed a new entry.
  ///
  /// Dashboards is the case that proves the rule rather than breaking it. Its
  /// navigation entry reads **Insights**, so that is what the row says; a row
  /// labelled "Dashboards" that produced an "Insights" tab would be the worse
  /// of the two mismatches. The flag's own description still says Dashboards —
  /// that inconsistency predates this page and lives in the ARB catalogs.
  static String? sectionTitleFor(BuildContext context, String flagName) {
    final m = context.messages;
    switch (flagName) {
      case enableDailyOsPageFlag:
        return m.navTabTitleCalendar;
      case enableTimeTunnelFlag:
        return m.timeTunnelTitle;
      case enableProjectsFlag:
        return m.navTabTitleProjects;
      case enableUnifiedGoalsFlag:
        return m.navTabTitleGoals;
      case enableHabitsPageFlag:
        return m.navTabTitleHabits;
      case enableDashboardsPageFlag:
        return m.navTabTitleInsights;
      case enableRelationshipsFlag:
        return m.navTabTitlePeople;
      case enableEventsFlag:
        return m.navTabTitleEvents;
      default:
        return null;
    }
  }

  /// [resolverFor] with section rows titled by their navigation label. A flag
  /// with no destination falls back to its Config Flags title, so a row can
  /// never render blank if [sectionFlags] and this switch drift apart.
  static FlagLabelResolver sectionResolverFor(BuildContext context) =>
      (flag) => (
        title: sectionTitleFor(context, flag.name) ?? titleFor(context, flag),
        subtitle: subtitleFor(context, flag),
      );
}
