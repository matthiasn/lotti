import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/projects/ui/model/project_task_list_options.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/local_preferences.dart';

/// SettingsDb key prefix for a project's task-list grouping and ordering;
/// the project id follows it.
const projectTaskListOptionsSettingsKeyPrefix = 'PROJECT_TASK_LIST_OPTIONS_';

String projectTaskListOptionsSettingsKey(String projectId) =>
    '$projectTaskListOptionsSettingsKeyPrefix$projectId';

/// Remembers how one project's task list is grouped and ordered.
///
/// Loads once from [SettingsDb], holds the choice in memory and persists
/// every change. SettingsDb writes emit no `UpdateNotifications` token, so
/// the list must watch this provider rather than re-read the database. A
/// missing, unreadable or unreachable preference yields the defaults, a
/// failed write keeps the in-memory choice, and a still-in-flight initial
/// load never clobbers a choice the user has just made.
class ProjectTaskListOptionsController
    extends Notifier<ProjectTaskListOptions> {
  new(this.projectId);

  final String projectId;
  ProjectTaskListOptions? _choice;

  @override
  ProjectTaskListOptions build() {
    if (_choice case final choice?) return choice;
    if (!getIt.isRegistered<SettingsDb>()) {
      return ProjectTaskListOptions.defaults;
    }
    final raw = ref.watchInitialSetting(
      projectTaskListOptionsSettingsKey(projectId),
      source: 'projectTaskListOptions',
    );
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return ProjectTaskListOptions.fromJson(decoded);
        }
      } on FormatException {
        // A corrupt preference leaves the defaults in place.
      }
    }
    return ProjectTaskListOptions.defaults;
  }

  /// Applies [options] immediately. A failed save keeps the session choice.
  Future<void> update(ProjectTaskListOptions options) async {
    _choice = options;
    state = options;
    if (!getIt.isRegistered<SettingsDb>()) return;
    await ref.savePreference(
      projectTaskListOptionsSettingsKey(projectId),
      jsonEncode(options.toJson()),
      source: 'projectTaskListOptions',
    );
  }
}

/// The remembered grouping and ordering of one project's task list.
final NotifierProviderFamily<
  ProjectTaskListOptionsController,
  ProjectTaskListOptions,
  String
>
projectTaskListOptionsProvider =
    NotifierProvider.family<
      ProjectTaskListOptionsController,
      ProjectTaskListOptions,
      String
    >(
      ProjectTaskListOptionsController.new,
      name: 'projectTaskListOptionsProvider',
    );
