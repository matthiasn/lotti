import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/events/state/event_project_providers.dart';
import 'package:lotti/features/tasks/ui/header/project_selection_modal_content.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/event_project_repository.dart';
import 'package:lotti/providers/project_lookup_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the picker for the project of the event [eventId]: the one tasks have,
/// over the projects of every category, those of [categoryId] first. A pick
/// that could not be saved keeps it open and says so.
Future<void> showEventProjectPicker({
  required BuildContext context,
  required String eventId,
  required String? categoryId,
  required String? currentProjectId,
}) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: context.messages.projectPickerLabel,
  padding: EdgeInsets.zero,
  builder: (_) => Consumer(
    builder: (context, ref, _) {
      final navService = ref.watch(navServiceProvider);
      return ProjectSelectionModalBody(
        projectsAsync: ref.watch(eventProjectChoicesProvider(categoryId)),
        currentProjectId: currentProjectId,
        updateFailedText: context.messages.eventsProjectSaveFailed,
        onPicked: () => Navigator.of(context).pop(),
        onProjectSelected: (project) => ref
            .read(eventProjectRepositoryProvider)
            .setProjectOf(eventId, project?.meta.id),
        onOpenProject: watchProjectsReachable(ref)
            ? (project) =>
                  navService.beamToNamed('/projects/${project.meta.id}')
            : null,
      );
    },
  ),
);
