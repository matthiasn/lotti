import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/service/project_creation.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/project_lookup_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/picker/entity_picker_sheet.dart';
import 'package:lotti/widgets/projects/project_status_attributes.dart';
import 'package:lotti/widgets/projects/project_status_chip.dart';
import 'package:material_ui/material_ui.dart';

/// Sentinel id for the "No project" row, which unlinks the task. Namespaced
/// so it can never collide with a real project id.
const String _kProjectPickerNoneSentinel = '__project_picker_none__';

/// Modal content for selecting a privacy-compatible project within a category.
///
/// Watches the category's projects and keeps only those whose privacy matches
/// the task's, so the picker never offers a link
/// `ProjectRepository.linkTaskToProject` would refuse. While the Projects tab
/// can be reached ([watchProjectsReachable]) every project row also offers to
/// open that project's page.
///
/// A typed title no project in the category carries offers to create one:
/// the new project takes the category and the privacy of the task, gets its
/// project agent like one made on the Projects tab, and is linked at once.
class ProjectSelectionModalContent extends ConsumerWidget {
  const new({
    required this.categoryId,
    required this.taskIsPrivate,
    required this.onProjectSelected,
    required this.onPicked,
    this.onLinkAfterDismiss,
    this.currentProjectId,
    super.key,
  });

  final String categoryId;
  final bool taskIsPrivate;
  final Future<bool> Function(ProjectEntry? project) onProjectSelected;

  /// See [ProjectSelectionModalBody.onPicked].
  final VoidCallback onPicked;

  /// See [ProjectSelectionModalBody.onLinkAfterDismiss].
  final Future<void> Function(ProjectEntry project)? onLinkAfterDismiss;
  final String? currentProjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `when` with `skipLoadingOnReload`, not `whenData`: a refresh (the
    // provider invalidating itself on a project notification, which the
    // pick's own link write fires) already keeps the rows, but a reload from a
    // dependency change goes through `whenData` as a bare loading state, which
    // would swap the sheet for a spinner and lose the typed query. The body
    // keeps its last rows through either, which is the no-flash rule.
    final projectsAsync = ref
        .watch(projectsForCategoryProvider(categoryId))
        .when<AsyncValue<List<ProjectEntry>>>(
          skipLoadingOnReload: true,
          data: (projects) => AsyncData(
            projects
                .where(
                  (project) => (project.meta.private ?? false) == taskIsPrivate,
                )
                .toList(),
          ),
          error: AsyncError.new,
          loading: AsyncLoading.new,
        );
    final navService = ref.watch(navServiceProvider);
    return ProjectSelectionModalBody(
      projectsAsync: projectsAsync,
      onProjectSelected: onProjectSelected,
      onPicked: onPicked,
      onLinkAfterDismiss: onLinkAfterDismiss,
      currentProjectId: currentProjectId,
      onCreateProject: (title) => createProjectWithAgent(
        ref,
        title: title,
        categoryId: categoryId,
        isPrivate: taskIsPrivate,
      ),
      onOpenProject: watchProjectsReachable(ref)
          ? (project) => navService.beamToNamed('/projects/${project.meta.id}')
          : null,
    );
  }
}

/// The project adapter over [EntityPickerSheet] — the testable core shared by
/// every project-picker entry point.
///
/// It composes the same sheet the category and label pickers do, so the three
/// look and behave alike: a design-system search field filters the category's
/// projects by title, the project the task is in is pinned at the top with a
/// "No project" row under it to unlink, and every project row carries its
/// status chip. Tapping a row hands the project (or `null` for "No project")
/// to [onProjectSelected] and closes the picker when the write is accepted;
/// a rejected or failed write keeps the picker open and explains itself in an
/// inline callout above the search field.
///
/// With [onCreateProject] set, a typed title that no listed project carries
/// (compared whole, ignoring case) adds a create row: it makes the project and
/// picks it, so the task is linked in the same tap. The row for it is there
/// the next time the picker opens, with its open action.
///
/// With [onOpenProject] set, each project row carries an open action at its
/// trailing edge: it closes the whole sheet without writing a link, then hands
/// the project to [onOpenProject].
class ProjectSelectionModalBody extends StatefulWidget {
  const new({
    required this.projectsAsync,
    required this.onProjectSelected,
    required this.onPicked,
    this.onLinkAfterDismiss,
    this.currentProjectId,
    this.onOpenProject,
    this.onCreateProject,
    this.updateFailedText,
    super.key,
  });

  final AsyncValue<List<ProjectEntry>> projectsAsync;

  /// Writes the pick. `null` unlinks the task. Resolves to whether the write
  /// was accepted; a `false` or a throw keeps the picker open.
  final Future<bool> Function(ProjectEntry? project) onProjectSelected;

  /// Closes the picker once a pick is settled.
  final VoidCallback onPicked;

  /// Links a project that was created here after the picker had already been
  /// dismissed, when the sheet can no longer pick it. It is the caller's to
  /// say whether the task may still take it: the user may have chosen another
  /// project in the meantime, and that choice wins. Null leaves such a project
  /// unlinked.
  final Future<void> Function(ProjectEntry project)? onLinkAfterDismiss;

  /// The project the task is linked to, pinned and selected at the top.
  final String? currentProjectId;

  /// Navigates to a project's page, after the picker has closed. Null hides
  /// the open action.
  final ValueChanged<ProjectEntry>? onOpenProject;

  /// Creates a project titled as typed, in the task's category and privacy.
  /// Resolves to `null` when it was refused. Null hides the create row.
  final Future<ProjectEntry?> Function(String title)? onCreateProject;

  /// What the callout says when a pick was refused, for something other than a
  /// task.
  final String? updateFailedText;

  @override
  State<ProjectSelectionModalBody> createState() =>
      _ProjectSelectionModalBodyState();
}

class _ProjectSelectionModalBodyState extends State<ProjectSelectionModalBody> {
  /// The last pick was refused or failed; the callout explaining it is shown.
  bool _selectionRejected = false;

  /// The last create was refused or threw; its callout is shown.
  bool _createRejected = false;

  /// Projects made from this sheet, by id. The category's list reloads on its
  /// own schedule — possibly after the link that follows a create — so the
  /// pick has to find its project here, not mistake the missing id for "No
  /// project", and a failed link can be retried from the new project's row.
  final Map<String, ProjectEntry> _created = {};

  /// [projects] plus what this sheet created that the list has not caught up
  /// with, so rows, the create offer and picks all see the same set.
  ///
  /// A created project the list carries is dropped from `_created`: the list
  /// is the authority from then on, so a later deletion or sync removes the
  /// row instead of the cache resurrecting it.
  List<ProjectEntry> _withCreated(List<ProjectEntry> projects) {
    if (_created.isEmpty) return projects;
    final known = {for (final p in projects) p.meta.id};
    _created.removeWhere((id, _) => known.contains(id));
    return [...projects, ..._created.values];
  }

  /// A pick's write is in flight. Rows stay hit-testable across that await,
  /// so without this a second tap would start a second link write.
  bool _picking = false;

  /// The rows for [query]: the pinned current project, the "No project" row,
  /// then every other matching project in the order the category lists them.
  List<PickerItem> _entries(List<ProjectEntry> projects, String query) {
    final q = query.toLowerCase();
    final filtered = q.isEmpty
        ? projects
        : projects
              .where((p) => p.data.title.toLowerCase().contains(q))
              .toList();

    final currentId = widget.currentProjectId;
    ProjectEntry? current;
    if (currentId != null) {
      for (final project in filtered) {
        if (project.meta.id == currentId) {
          current = project;
          break;
        }
      }
    }

    // The pinned current is rendered first, so drop it from the main list to
    // avoid showing it twice.
    final listed = current == null
        ? filtered
        : filtered.where((p) => p.meta.id != currentId).toList();

    return [
      if (current != null) _projectItem(current),
      // "No project" belongs with the canonical (empty-query) list or alongside
      // the still-visible pinned current — and only while there is a project
      // to unlink. When a search has filtered the current project out, it is
      // suppressed so it never appears orphaned. The empty-query branch keeps
      // it available even when the current project is absent from the list
      // (its privacy or category no longer matches the task's), so such a
      // link can still be removed.
      if (currentId != null && (q.isEmpty || current != null)) _noneItem(),
      for (final project in listed) _projectItem(project),
    ];
  }

  PickerItem _projectItem(ProjectEntry project) {
    final tokens = context.designTokens;
    final (statusLabel, _, _) = projectStatusAttributes(
      context,
      project.data.status,
    );
    return PickerItem(
      id: project.meta.id,
      rowKey: ValueKey('project-${project.meta.id}'),
      leading: Icon(
        LottiIcons.folder,
        color: tokens.colors.text.mediumEmphasis,
        size: IconSizes.l,
      ),
      title: project.data.title,
      // The status chip is a visual-only badge, so fold its state into the
      // row's accessible name.
      semanticLabel: '${project.data.title}, $statusLabel',
      badges: [ProjectStatusChip(status: project.data.status)],
      action: switch (widget.onOpenProject) {
        null => null,
        final open => DesignSystemSelectionRowAction(
          key: ValueKey('project-open-${project.meta.id}'),
          label: context.messages.projectPickerOpenProject(project.data.title),
          onPressed: () => _onOpen(project, open),
        ),
      },
    );
  }

  /// Closes the sheet the picker is in, then opens [project]. No link is
  /// written: opening a project is not picking it.
  void _onOpen(ProjectEntry project, ValueChanged<ProjectEntry> open) {
    Navigator.pop(context);
    open(project);
  }

  PickerItem _noneItem() => PickerItem(
    id: _kProjectPickerNoneSentinel,
    rowKey: const ValueKey('project-none'),
    leading: Icon(
      LottiIcons.block,
      color: context.designTokens.colors.text.mediumEmphasis,
      size: IconSizes.l,
    ),
    title: context.messages.projectPickerUnassigned,
  );

  Future<void> _onPick(List<ProjectEntry> projects, String id) async {
    if (_picking) return;

    final project = id == _kProjectPickerNoneSentinel
        ? null
        // The sheet's closure may predate the create, so `_created` answers
        // for a project the list has not carried yet.
        : projects.where((p) => p.meta.id == id).firstOrNull ?? _created[id];
    // A tap on the row that is already selected changes nothing: close without
    // a write rather than re-linking the task to the project it is in.
    if (project?.meta.id == widget.currentProjectId) {
      widget.onPicked();
      return;
    }

    setState(() {
      _picking = true;
      _selectionRejected = false;
      _createRejected = false;
    });
    var accepted = false;
    try {
      accepted = await widget.onProjectSelected(project);
    } catch (_) {
      accepted = false;
    }
    if (!mounted) return;
    if (!accepted) {
      setState(() {
        _picking = false;
        _selectionRejected = true;
      });
      return;
    }
    widget.onPicked();
  }

  /// Whether [query] — already trimmed — names a project that is not there
  /// yet.
  bool _shouldShowCreate(List<ProjectEntry> projects, String query) {
    if (query.isEmpty) return false;
    final q = query.toLowerCase();
    return !projects.any((p) => p.data.title.trim().toLowerCase() == q);
  }

  /// Creates the project for the create row and hands its id back to the
  /// sheet, which picks it. Null keeps the picker open with the callout.
  Future<String?> _createFromQuery(String query) async {
    final create = widget.onCreateProject;
    if (create == null || _picking) return null;
    setState(() {
      _picking = true;
      _createRejected = false;
      _selectionRejected = false;
    });
    ProjectEntry? created;
    try {
      created = await create(query);
    } catch (_) {
      created = null;
    }
    if (!mounted) {
      // Dismissed while the project was being made: the sheet will not pick
      // it, so link it here rather than leave a saved project unlinked.
      if (created != null) {
        try {
          await widget.onLinkAfterDismiss?.call(created);
        } catch (_) {
          // Nothing on screen to explain it; the project stays pickable.
        }
      }
      return null;
    }
    if (created == null) {
      setState(() {
        _picking = false;
        _createRejected = true;
      });
      return null;
    }
    _created[created.meta.id] = created;
    // `_onPick` takes over from here and sets the flag again for the link.
    setState(() => _picking = false);
    return created.meta.id;
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final tokens = context.designTokens;

    return widget.projectsAsync.when(
      loading: () => Padding(
        padding: EdgeInsets.all(tokens.spacing.step7),
        child: const Center(child: DesignSystemSpinner(size: IconSizes.xl)),
      ),
      error: (_, _) => Padding(
        padding: EdgeInsets.all(tokens.spacing.step6),
        child: Center(
          child: Text(
            messages.projectErrorLoadProjects,
            style: tokens.typography.styles.body.bodyMedium.copyWith(
              color: tokens.colors.alert.error.ink,
            ),
          ),
        ),
      ),
      data: (List<ProjectEntry> listed) => _body(
        context,
        _withCreated(listed),
      ),
    );
  }

  Widget _body(BuildContext context, List<ProjectEntry> projects) {
    final messages = context.messages;
    final tokens = context.designTokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_selectionRejected || _createRejected)
          Padding(
            // No bottom inset: the sheet's own top inset is the gap between
            // the callout and the search field.
            padding: EdgeInsets.only(
              left: tokens.spacing.step5,
              top: tokens.spacing.step5,
              right: tokens.spacing.step5,
            ),
            child: DesignSystemInlineCallout(
              key: const ValueKey('project-picker-rejected'),
              icon: LottiIcons.error,
              tone: tokens.colors.alert.error.defaultColor,
              text: _createRejected
                  ? messages.projectErrorCreateFailed
                  : widget.updateFailedText ??
                        messages.projectPickerUpdateFailed,
              announce: true,
            ),
          ),
        EntityPickerSheet(
          mode: PickerMode.single,
          entriesBuilder: (query) => _entries(projects, query),
          searchHintText: messages.projectShowcaseSearchHint,
          // A category without projects says so, rather than reporting a
          // search that found nothing.
          emptyMessage: projects.isEmpty
              ? messages.projectNoProjects
              : messages.filterSelectionNoMatches,
          selectedId: widget.currentProjectId,
          // The selected band marks the current project; a check would push
          // its status chip out of line with every other row's.
          showSelectedMarker: false,
          onPick: (id) => _onPick(projects, id),
          createFromQuery: widget.onCreateProject == null
              ? null
              : _createFromQuery,
          shouldShowCreate: (query) => _shouldShowCreate(projects, query),
          createRowKey: const ValueKey('project-picker-create'),
          createLabel: messages.projectPickerCreateLabel,
          createSemanticsLabel: messages.projectPickerCreateLabel,
        ),
      ],
    );
  }
}
