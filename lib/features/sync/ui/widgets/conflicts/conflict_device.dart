import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_node_profile.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/history/state/history_title_resolver.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:material_ui/material_ui.dart';

/// How a conflict refers to a device. The names are the cases of
/// `conflictPartsFrom`, whose sentence inflects "this phone" where a language
/// does.
enum ConflictDeviceKind {
  thisPhone,
  thisDevice,
  thisMac,
  thisComputer,
  unknown,
  named,
}

/// A device as a conflict names it: a glyph and a name.
typedef ConflictDevice = ({
  IconData icon,
  String name,
  ConflictDeviceKind kind,
});

/// From this shortest side on, a mobile device is a tablet.
const _tabletShortestSide = 600.0;

/// The device behind [host], as the versions of a conflict name it: this
/// device by its kind, another by the name in its profile among [nodes], and
/// one that is not known — no single [host], or no profile — as another
/// device.
ConflictDevice conflictDeviceOf(
  BuildContext context, {
  required String? host,
  required String? ownHost,
  required List<SyncNodeProfile> nodes,
}) {
  final messages = context.messages;
  if (host != null && host == ownHost) {
    if (platform.isMobile) {
      final isTablet =
          MediaQuery.sizeOf(context).shortestSide >= _tabletShortestSide;
      return (
        icon: LottiIcons.phone,
        kind: isTablet
            ? ConflictDeviceKind.thisDevice
            : ConflictDeviceKind.thisPhone,
        name: isTablet
            ? messages.settingsSyncNodeProfileTitle
            : messages.conflictDeviceThisPhone,
      );
    }
    return platform.isMacOS
        ? (
            icon: LottiIcons.laptop,
            name: messages.conflictDeviceThisMac,
            kind: ConflictDeviceKind.thisMac,
          )
        : (
            icon: LottiIcons.computer,
            name: messages.conflictDeviceThisComputer,
            kind: ConflictDeviceKind.thisComputer,
          );
  }
  final node = nodes.firstWhereOrNull((node) => node.hostId == host);
  if (node == null) {
    return (
      icon: LottiIcons.devices,
      name: messages.conflictDeviceOther,
      kind: ConflictDeviceKind.unknown,
    );
  }
  return (
    icon: switch (node.platform) {
      'macos' => LottiIcons.laptop,
      'ios' || 'android' => LottiIcons.phone,
      _ => LottiIcons.computer,
    },
    name: node.displayName,
    kind: ConflictDeviceKind.named,
  );
}

/// The clock of a [moment] today; date and clock of any other.
String conflictTimeLabel(BuildContext context, DateTime moment) =>
    DateUtils.isSameDay(moment.toLocal(), clock.now().toLocal())
    ? deviceClockLabel(context, moment)
    : deviceTimestampLabel(context, moment);

/// What the page and the list call [entity]: its title, the first line of its
/// text, or else what it is and when it was made.
String conflictEntryName(BuildContext context, JournalEntity entity) {
  final title = historyTitleOf(entity);
  return title.isNotEmpty
      ? title
      : '${conflictEntryTypeLabel(entity, context.messages)}, '
            '${deviceTimestampLabel(context, entity.meta.dateFrom)}';
}

/// What kind of entry [entity] is, for one that has no name of its own.
String conflictEntryTypeLabel(
  JournalEntity entity,
  AppLocalizations messages,
) => switch (entity) {
  JournalEntry() => messages.entryTypeLabelJournalEntry,
  JournalImage() => messages.entryTypeLabelJournalImage,
  JournalVideo() => messages.entryTypeLabelJournalVideo,
  JournalAudio() => messages.entryTypeLabelJournalAudio,
  Task() => messages.entryTypeLabelTask,
  JournalEvent() => messages.entryTypeLabelJournalEvent,
  ChecklistItem() => messages.entryTypeLabelChecklistItem,
  Checklist() => messages.entryTypeLabelChecklist,
  QuantitativeEntry() => messages.entryTypeLabelQuantitativeEntry,
  MeasurementEntry() => messages.entryTypeLabelMeasurementEntry,
  AiResponseEntry() => messages.entryTypeLabelAiResponse,
  WorkoutEntry() => messages.entryTypeLabelWorkoutEntry,
  HabitCompletionEntry() => messages.entryTypeLabelHabitCompletionEntry,
  SurveyEntry() => messages.entryTypeLabelSurveyEntry,
  DayPlanEntry() => messages.entryTypeLabelDayPlan,
  RatingEntry() => messages.knowledgeGraphNodeTypeRating,
  ProjectEntry() => messages.knowledgeGraphNodeTypeProject,
  RelationshipEntry() => messages.entryTypeLabelPerson,
  CheckInEntry() => messages.entryTypeLabelCheckIn,
  GoalEntry() => messages.goalSetupPartGoal,
  PullRequestEntry() => messages.entryTypeLabelPullRequest,
  TaskDocumentEntry() ||
  TaskDocumentVersionEntry() => messages.entryTypeLabelDocument,
  SocialPostEntry() => messages.entryTypeLabelSocialPost,
  ListenEntry() => messages.entryTypeLabelListen,
};

/// Where a version comes from, as the page names it: its device, told apart
/// by the time when both have the same name, and that time.
typedef ConflictSource = ({
  ConflictDevice device,
  ConflictDeviceKind kind,
  String name,
  String time,
});

extension ConflictSourceLabel on ConflictSource {
  /// "Mission Control Mac, 10:19".
  String get label => name.endsWith(time) ? name : '$name, $time';
}

extension ConflictSourceNames on List<ConflictSource> {
  /// The devices of [versions], by name.
  String namesOf(List<int> versions) =>
      versions.map((version) => this[version].name).join(', ');

  /// The device of [versions] with the time of its edit; of several only the
  /// names, more would be a list of times.
  String labelOf(List<int> versions) =>
      versions.length == 1 ? this[versions.single].label : namesOf(versions);
}
