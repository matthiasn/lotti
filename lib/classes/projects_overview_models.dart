import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';

/// How the Projects-tab text query is interpreted.
///
/// [disabled] short-circuits text matching (empty query); [localText] does an
/// in-memory substring match against each project's [ProjectListItemData.searchableText].
enum ProjectsSearchMode {
  disabled,
  localText,
}

/// User-selectable ordering for projects within each category group.
enum ProjectsSortMode { actionable, targetDate, recent, name }

/// Stable string identifiers for the six project statuses, used as filter
/// option IDs in the filter sheet and persisted in [ProjectsFilter].
///
/// These are decoupled from the `ProjectStatus` runtime types so a status
/// rename doesn't invalidate stored filter selections; map back via
/// `projectStatusKindFromFilterId`.
abstract final class ProjectStatusFilterIds {
  static const open = 'open';
  static const active = 'active';
  static const monitoring = 'monitoring';
  static const onHold = 'on-hold';
  static const completed = 'completed';
  static const archived = 'archived';
}

/// The default working set. Completed and archived projects remain available
/// through the explicit All scope without competing for daily attention.
const currentProjectStatusFilterIds = <String>{
  ProjectStatusFilterIds.open,
  ProjectStatusFilterIds.active,
  ProjectStatusFilterIds.monitoring,
  ProjectStatusFilterIds.onHold,
};

/// Repository-layer scope for the overview rollup: which categories to load.
///
/// Distinct from [ProjectsFilter] (the UI-layer filter applied to the loaded
/// snapshot). An empty [categoryIds] means "all categories". Value equality is
/// defined so the watch stream only re-fetches when the scope actually changes.
@immutable
class ProjectsQuery {
  const new({
    this.categoryIds = const <String>{},
  });

  final Set<String> categoryIds;

  /// Returns `true` if [categoryId] is in scope. An empty query matches every
  /// category (including the `null`/unassigned group).
  bool matchesCategory(String? categoryId) {
    if (categoryIds.isEmpty) {
      return true;
    }
    return categoryId != null && categoryIds.contains(categoryId);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ProjectsQuery &&
            const SetEquality<String>().equals(
              other.categoryIds,
              categoryIds,
            );
  }

  @override
  int get hashCode => const SetEquality<String>().hash(categoryIds);
}

/// The user-facing filter state for the Projects tab: status + category
/// selections plus a text query and its [ProjectsSearchMode], and the
/// [showInferenceProfile] display switch.
///
/// Held by `ProjectsFilterController` and applied to a loaded
/// [ProjectsOverviewSnapshot] via [applyProjectsFilter]. Value equality lets
/// Riverpod skip recomputes when the filter is unchanged.
@immutable
class ProjectsFilter {
  const new({
    this.selectedStatusIds = const <String>{},
    this.selectedCategoryIds = const <String>{},
    this.textQuery = '',
    this.searchMode = ProjectsSearchMode.disabled,
    this.sortMode = ProjectsSortMode.actionable,
    this.showInferenceProfile = false,
    this.onlyOutOfDate = false,
  });

  final Set<String> selectedStatusIds;
  final Set<String> selectedCategoryIds;
  final String textQuery;
  final ProjectsSearchMode searchMode;
  final ProjectsSortMode sortMode;

  /// Display-only: whether each row shows its project agent's inference
  /// profile as a pill. It narrows nothing, so it never counts as an active
  /// filter. Off by default.
  final bool showInferenceProfile;

  /// Narrows the list to projects whose agent summary is out of date — the
  /// ones waiting for their next update slot.
  final bool onlyOutOfDate;

  ProjectsFilter copyWith({
    Set<String>? selectedStatusIds,
    Set<String>? selectedCategoryIds,
    String? textQuery,
    ProjectsSearchMode? searchMode,
    ProjectsSortMode? sortMode,
    bool? showInferenceProfile,
    bool? onlyOutOfDate,
  }) {
    return ProjectsFilter(
      selectedStatusIds: selectedStatusIds ?? this.selectedStatusIds,
      selectedCategoryIds: selectedCategoryIds ?? this.selectedCategoryIds,
      textQuery: textQuery ?? this.textQuery,
      searchMode: searchMode ?? this.searchMode,
      sortMode: sortMode ?? this.sortMode,
      showInferenceProfile: showInferenceProfile ?? this.showInferenceProfile,
      onlyOutOfDate: onlyOutOfDate ?? this.onlyOutOfDate,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ProjectsFilter &&
            const SetEquality<String>().equals(
              other.selectedStatusIds,
              selectedStatusIds,
            ) &&
            const SetEquality<String>().equals(
              other.selectedCategoryIds,
              selectedCategoryIds,
            ) &&
            other.textQuery == textQuery &&
            other.searchMode == searchMode &&
            other.sortMode == sortMode &&
            other.showInferenceProfile == showInferenceProfile &&
            other.onlyOutOfDate == onlyOutOfDate;
  }

  @override
  int get hashCode => Object.hash(
    const SetEquality<String>().hash(selectedStatusIds),
    const SetEquality<String>().hash(selectedCategoryIds),
    textQuery,
    searchMode,
    sortMode,
    showInferenceProfile,
    onlyOutOfDate,
  );
}

/// Maps a concrete [ProjectStatus] to its stable [ProjectStatusFilterIds]
/// string, used to test a project against the selected status filter.
String projectStatusFilterId(ProjectStatus status) {
  return switch (status) {
    ProjectOpen() => ProjectStatusFilterIds.open,
    ProjectActive() => ProjectStatusFilterIds.active,
    ProjectMonitoring() => ProjectStatusFilterIds.monitoring,
    ProjectOnHold() => ProjectStatusFilterIds.onHold,
    ProjectCompleted() => ProjectStatusFilterIds.completed,
    ProjectArchived() => ProjectStatusFilterIds.archived,
  };
}

/// Aggregated task counts and tracked time for a single project, shown as the
/// progress ring, count and total in each list row.
@immutable
class ProjectTaskRollupData {
  const new({
    this.totalTaskCount = 0,
    this.completedTaskCount = 0,
    this.timeSpent = Duration.zero,
  });

  final int totalTaskCount;
  final int completedTaskCount;

  /// Time tracked on the project's tasks. Overlapping time counts once, so
  /// this is below the sum of the tasks' own values when two of them overlap.
  final Duration timeSpent;

  double get completionRatio {
    if (totalTaskCount == 0) {
      return 0;
    }
    return completedTaskCount / totalTaskCount;
  }

  int get completionPercent => (completionRatio * 100).round();
}

/// One project as displayed in an overview list row: the project entity, its
/// resolved category, aggregated task counts, a stable agent summary, and the
/// project agent's assigned inference profile.
///
/// [hasProjectAgent] says whether a project agent is linked at all;
/// [inferenceProfileName] is the name of the profile that agent is explicitly
/// assigned, or `null` when it has none or it is not known.
/// [inferenceProfileMissing] marks an agent assigned a profile that no longer
/// resolves to one, which its wakes cannot run on. The profile fields are only
/// resolved while the list shows them; [inferenceProfileLoaded] says whether
/// they were, so a row loaded without them never passes their empty values off
/// as "no inference profile".
///
/// [searchableText] is the haystack used by the Projects-tab local text filter
/// (title + entry plain text + category name + visible agent one-liner).
@immutable
class ProjectListItemData {
  const new({
    required this.project,
    required this.category,
    required this.taskRollup,
    this.oneLiner,
    this.hasProjectAgent = false,
    this.inferenceProfileName,
    this.inferenceProfileMissing = false,
    this.inferenceProfileLoaded = false,
    this.reportStale = false,
  });

  final ProjectEntry project;
  final CategoryDefinition? category;
  final ProjectTaskRollupData taskRollup;
  final String? oneLiner;
  final bool hasProjectAgent;
  final String? inferenceProfileName;
  final bool inferenceProfileMissing;
  final bool inferenceProfileLoaded;

  /// Whether the project agent's summary is out of date: a change landed
  /// after its last update, and the next update slot has not run yet.
  final bool reportStale;

  /// Replaces the agent-derived sidecar fields, keeping the project data.
  ///
  /// All of them are set together because they come from one agent lookup: a
  /// row either carries that lookup's full result or none of it.
  ProjectListItemData withAgentSidecar({
    required String? oneLiner,
    required bool hasProjectAgent,
    required String? inferenceProfileName,
    required bool inferenceProfileMissing,
    required bool inferenceProfileLoaded,
    required bool reportStale,
  }) {
    return ProjectListItemData(
      project: project,
      category: category,
      taskRollup: taskRollup,
      oneLiner: oneLiner,
      hasProjectAgent: hasProjectAgent,
      inferenceProfileName: inferenceProfileName,
      inferenceProfileMissing: inferenceProfileMissing,
      inferenceProfileLoaded: inferenceProfileLoaded,
      reportStale: reportStale,
    );
  }

  String get categoryName => category?.name ?? '';

  ProjectStatus get status => project.data.status;

  DateTime? get targetDate => project.data.targetDate;

  String get searchableText => [
    project.data.title,
    project.entryText?.plainText ?? '',
    categoryName,
    oneLiner ?? '',
  ].where((segment) => segment.trim().isNotEmpty).join(' ');
}

/// A category header plus the projects under it, the unit the overview list
/// renders as a section. A `null` [categoryId]/[category] is the
/// unassigned/uncategorised bucket.
@immutable
class ProjectCategoryGroup {
  const new({
    required this.categoryId,
    required this.category,
    required this.projects,
  });

  final String? categoryId;
  final CategoryDefinition? category;
  final List<ProjectListItemData> projects;

  int get projectCount => projects.length;

  ProjectCategoryGroup copyWith({
    List<ProjectListItemData>? projects,
  }) {
    return ProjectCategoryGroup(
      categoryId: categoryId,
      category: category,
      projects: projects ?? this.projects,
    );
  }
}

/// The full set of category groups for the overview, as produced by the
/// repository rollup before any [ProjectsFilter] is applied.
@immutable
class ProjectsOverviewSnapshot {
  const new({
    required this.groups,
    this.timeSourceIds = const <String>{},
  });

  final List<ProjectCategoryGroup> groups;

  /// The tasks and tracked entries behind every [ProjectTaskRollupData.timeSpent]:
  /// a change to one of them makes the snapshot stale.
  final Set<String> timeSourceIds;
}

/// Applies [filter] to a loaded [overview], returning only the matching groups.
///
/// Filtering is layered: groups are first kept by selected category (empty =
/// all), then each surviving group's projects are kept by selected status
/// (empty = all), when the search mode is `localText` with a non-empty
/// query, by a case-insensitive substring match against
/// [ProjectListItemData.searchableText], and with
/// [ProjectsFilter.onlyOutOfDate] by a stale summary. Groups left with no
/// projects are
/// dropped. This is the pure model behind `visibleProjectGroupsProvider`.
List<ProjectCategoryGroup> applyProjectsFilter(
  ProjectsOverviewSnapshot overview,
  ProjectsFilter filter,
) {
  final selectedStatusIds = filter.selectedStatusIds;
  final selectedCategoryIds = filter.selectedCategoryIds;
  final normalizedQuery = filter.textQuery.trim().toLowerCase();
  final shouldApplyTextQuery =
      normalizedQuery.isNotEmpty &&
      filter.searchMode == ProjectsSearchMode.localText;

  return overview.groups
      .where(
        (group) =>
            selectedCategoryIds.isEmpty ||
            (group.categoryId != null &&
                selectedCategoryIds.contains(group.categoryId)),
      )
      .map((group) {
        final filteredProjects =
            group.projects.where((project) {
              final matchesStatus =
                  selectedStatusIds.isEmpty ||
                  selectedStatusIds.contains(
                    projectStatusFilterId(project.status),
                  );
              final matchesQuery =
                  !shouldApplyTextQuery ||
                  project.searchableText.toLowerCase().contains(
                    normalizedQuery,
                  );
              final matchesFreshness =
                  !filter.onlyOutOfDate || project.reportStale;
              return matchesStatus && matchesQuery && matchesFreshness;
            }).toList()..sort(
              (left, right) => _compareProjects(left, right, filter.sortMode),
            );
        return group.copyWith(projects: filteredProjects);
      })
      .where((group) => group.projects.isNotEmpty)
      .toList(growable: false);
}

int _compareProjects(
  ProjectListItemData left,
  ProjectListItemData right,
  ProjectsSortMode mode,
) {
  final order = switch (mode) {
    ProjectsSortMode.actionable => _compareActionable(left, right),
    ProjectsSortMode.targetDate => _compareNullableDates(
      left.targetDate,
      right.targetDate,
    ),
    ProjectsSortMode.recent => right.project.meta.updatedAt.compareTo(
      left.project.meta.updatedAt,
    ),
    ProjectsSortMode.name => left.project.data.title.toLowerCase().compareTo(
      right.project.data.title.toLowerCase(),
    ),
  };
  if (order != 0) return order;
  return left.project.data.title.toLowerCase().compareTo(
    right.project.data.title.toLowerCase(),
  );
}

int _compareActionable(ProjectListItemData left, ProjectListItemData right) {
  final statusOrder = _projectStatusRank(left.status).compareTo(
    _projectStatusRank(right.status),
  );
  if (statusOrder != 0) return statusOrder;
  final targetOrder = _compareNullableDates(left.targetDate, right.targetDate);
  if (targetOrder != 0) return targetOrder;
  return right.project.meta.updatedAt.compareTo(left.project.meta.updatedAt);
}

int _compareNullableDates(DateTime? left, DateTime? right) {
  if (left == null && right == null) return 0;
  if (left == null) return 1;
  if (right == null) return -1;
  return left.compareTo(right);
}

int _projectStatusRank(ProjectStatus status) => switch (status) {
  ProjectActive() => 0,
  ProjectOpen() => 1,
  ProjectMonitoring() => 2,
  ProjectOnHold() => 3,
  ProjectCompleted() => 4,
  ProjectArchived() => 5,
};
