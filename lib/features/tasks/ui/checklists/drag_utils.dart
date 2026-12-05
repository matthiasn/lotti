import 'package:flutter/foundation.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/state/checklist_controller.dart';
import 'package:material_ui/material_ui.dart';

/// What a dragged checklist item carries: the map
/// [ChecklistController.dropChecklistItem] reads.
typedef ChecklistItemDragData = Map<String, String>;

/// The drag payload for checklist item [itemId] of [checklistId].
ChecklistItemDragData checklistItemDragData({
  required String itemId,
  required String checklistId,
}) => {'checklistItemId': itemId, 'checklistId': checklistId};

/// Makes [child] a draggable checklist row carrying [data], shown under the
/// pointer as a lifted card with [title].
///
/// With a mouse (desktop) the drag starts as soon as the pointer moves; on
/// touch it takes a long press, so a finger still scrolls and swipes the row.
Widget checklistItemDraggable({
  required ChecklistItemDragData data,
  required String title,
  required Widget child,
}) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final tokens = context.designTokens;
      final feedback = SizedBox(
        width: constraints.maxWidth,
        child: buildDragDecorator(
          context,
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spacing.step5,
              vertical: tokens.spacing.step4,
            ),
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.styles.body.bodyMedium.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          ),
        ),
      );
      return switch (defaultTargetPlatform) {
        TargetPlatform.macOS ||
        TargetPlatform.linux ||
        TargetPlatform.windows => Draggable<ChecklistItemDragData>(
          data: data,
          feedback: feedback,
          child: child,
        ),
        _ => LongPressDraggable<ChecklistItemDragData>(
          data: data,
          feedback: feedback,
          child: child,
        ),
      };
    },
  );
}

/// Creates a styled container for dragged items in checklists.
///
/// Matches the inner [ReorderableListView]'s proxy decorator: a level-02
/// elevation surface with rounded corners and no border, so the dragged row
/// reads as a lifted version of itself rather than a special boxed object.
Widget buildDragDecorator(BuildContext context, Widget child) {
  final tokens = context.designTokens;
  return Material(
    elevation: 4,
    borderRadius: BorderRadius.circular(8),
    color: tokens.colors.background.level02,
    child: child,
  );
}
