import 'package:collection/collection.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_node_profile.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:material_ui/material_ui.dart';

/// A device as a conflict names it: a glyph and a name.
typedef ConflictDevice = ({IconData icon, String name});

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
        name: isTablet
            ? messages.settingsSyncNodeProfileTitle
            : messages.conflictDeviceThisPhone,
      );
    }
    return platform.isMacOS
        ? (icon: LottiIcons.laptop, name: messages.conflictDeviceThisMac)
        : (
            icon: LottiIcons.computer,
            name: messages.conflictDeviceThisComputer,
          );
  }
  final node = nodes.firstWhereOrNull((node) => node.hostId == host);
  if (node == null) {
    return (icon: LottiIcons.devices, name: messages.conflictDeviceOther);
  }
  return (
    icon: switch (node.platform) {
      'macos' => LottiIcons.laptop,
      'ios' || 'android' => LottiIcons.phone,
      _ => LottiIcons.computer,
    },
    name: node.displayName,
  );
}

/// What kind of entry [entity] is, for one that has no name of its own.
String conflictEntryTypeLabel(
  JournalEntity entity,
  AppLocalizations messages,
) => switch (entity) {
  JournalEntry() => messages.entryTypeLabelJournalEntry,
  JournalImage() => messages.entryTypeLabelJournalImage,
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
};
