import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/model/event_view_data.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The project the event belongs to: a chip with its name, which opens it, then
/// one that changes it. Without a project there is only the *Add to project*
/// chip. With [onEdit] null the row is read-only, and without a project nothing.
class EventProjectRow extends StatelessWidget {
  const new({required this.project, this.onOpen, this.onEdit, super.key});

  final EventProject? project;

  /// Opens the project's page. Null while that cannot be reached.
  final VoidCallback? onOpen;

  /// Opens the picker for the project.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final spacing = context.designTokens.spacing;
    final messages = context.messages;
    return Wrap(
      spacing: spacing.step2,
      runSpacing: spacing.step2,
      children: [
        if (project case final project?)
          DesignSystemChip(
            key: const ValueKey('event-project'),
            label: project.title,
            leadingIcon: LottiIcons.folder,
            onPressed: onOpen,
          ),
        if (onEdit case final edit?)
          DesignSystemChip(
            key: const ValueKey('event-project-edit'),
            label: project == null
                ? messages.eventsProjectAdd
                : messages.eventsProjectEdit,
            leadingIcon: project == null ? LottiIcons.folder : LottiIcons.edit,
            onPressed: edit,
          ),
      ],
    );
  }
}
