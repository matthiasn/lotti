import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/journal/utils/entry_type_gating.dart';
import 'package:lotti/features/journal/utils/entry_types.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/utils/consts.dart';
import 'package:rxdart/rxdart.dart';

/// Callback record for config-flag changes.
typedef JournalConfigFlags = ({
  bool events,
  bool habits,
  bool dashboards,
  bool projects,
  bool relationships,
});

/// Manages the reactive stream subscriptions for the journal page controller,
/// keeping the subscription wiring out of the controller class.
class JournalPageSubscriptions {
  new({
    required this._db,
    required this._updateNotifications,
  });

  final JournalDb _db;
  final UpdateNotifications _updateNotifications;

  StreamSubscription<JournalConfigFlags>? _configFlagsSub;
  StreamSubscription<bool>? _privateFlagSub;
  StreamSubscription<Set<String>>? _updatesSub;

  /// Starts listening to config flags, the private-entries flag, and
  /// update notifications.
  ///
  /// [onPrivateFlagChanged] is called when the show-private toggle changes.
  /// [onJournalConfigFlagsChanged] is called when any feature flag changes.
  /// [onUpdateNotification] is called with affected IDs when entities change.
  void setup({
    required bool showTasks,
    required void Function(bool showPrivate) onPrivateFlagChanged,
    required void Function(JournalConfigFlags flags)
    onJournalConfigFlagsChanged,
    required Future<void> Function(Set<String> affectedIds)
    onUpdateNotification,
  }) {
    _privateFlagSub = _db
        .watchConfigFlag('private')
        .listen(
          onPrivateFlagChanged,
        );

    _configFlagsSub =
        Rx.combineLatest5<bool, bool, bool, bool, bool, JournalConfigFlags>(
          _db.watchConfigFlag(enableEventsFlag),
          _db.watchConfigFlag(enableHabitsPageFlag),
          _db.watchConfigFlag(enableDashboardsPageFlag),
          _db.watchConfigFlag(enableProjectsFlag),
          _db.watchConfigFlag(enableRelationshipsFlag),
          (
            events,
            habits,
            dashboards,
            projects,
            relationships,
          ) => (
            events: events,
            habits: habits,
            dashboards: dashboards,
            projects: projects,
            relationships: relationships,
          ),
        ).listen(onJournalConfigFlagsChanged);

    _updatesSub = _updateNotifications.updateStream.listen(
      onUpdateNotification,
    );
  }

  void dispose() {
    _configFlagsSub?.cancel();
    _privateFlagSub?.cancel();
    _updatesSub?.cancel();
  }

  /// Applies config-flag changes, updating the mutable fields and returning
  /// actions the controller should take.
  ///
  /// This is a pure helper — it reads the previous state, computes the new
  /// state, and returns a result record. The controller applies the mutations.
  static ConfigFlagResult applyJournalConfigFlags({
    required JournalConfigFlags flags,
    required bool enableEvents,
    required bool enableHabits,
    required bool enableDashboards,
    required bool enableRelationships,
    required bool enableProjects,
    required Set<String> selectedEntryTypes,
    required Set<String> selectedProjectIds,
  }) {
    final oldAllowed = computeAllowedEntryTypes(
      events: enableEvents,
      habits: enableHabits,
      dashboards: enableDashboards,
      relationships: enableRelationships,
    ).toSet();

    var shouldRefresh = false;
    var newProjectIds = selectedProjectIds;

    if (!flags.projects && selectedProjectIds.isNotEmpty) {
      newProjectIds = {};
      shouldRefresh = true;
    }

    final newAllowed = computeAllowedEntryTypes(
      events: flags.events,
      habits: flags.habits,
      dashboards: flags.dashboards,
      relationships: flags.relationships,
    ).toSet();

    final hadAllPreviouslySelected =
        oldAllowed.isNotEmpty &&
        setEquals(
          selectedEntryTypes.difference(quietEntryTypes),
          oldAllowed.difference(quietEntryTypes),
        );

    Set<String> newEntryTypes;
    if (selectedEntryTypes.isEmpty || hadAllPreviouslySelected) {
      // Of the quiet ones only what was chosen.
      newEntryTypes = newAllowed.difference(
        quietEntryTypes.difference(selectedEntryTypes),
      );
    } else {
      newEntryTypes = selectedEntryTypes.intersection(newAllowed);
    }

    return ConfigFlagResult(
      enableEvents: flags.events,
      enableHabits: flags.habits,
      enableDashboards: flags.dashboards,
      enableRelationships: flags.relationships,
      enableProjects: flags.projects,
      selectedEntryTypes: newEntryTypes,
      selectedProjectIds: newProjectIds,
      shouldRefresh: shouldRefresh,
    );
  }
}

/// Result of applying config-flag changes.
class ConfigFlagResult {
  const new({
    required this.enableEvents,
    required this.enableHabits,
    required this.enableDashboards,
    required this.enableRelationships,
    required this.enableProjects,
    required this.selectedEntryTypes,
    required this.selectedProjectIds,
    required this.shouldRefresh,
  });

  final bool enableEvents;
  final bool enableHabits;
  final bool enableDashboards;
  final bool enableRelationships;
  final bool enableProjects;
  final Set<String> selectedEntryTypes;
  final Set<String> selectedProjectIds;
  final bool shouldRefresh;
}
