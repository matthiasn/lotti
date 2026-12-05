import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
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
/// With a mouse the drag starts as soon as the pointer moves; a finger or
/// stylus needs a long press, so it still scrolls and swipes the row — chosen
/// by the pointer, not the platform.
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
      // Each recognizer answers only its own pointer kinds, so a touchscreen
      // laptop gets the long press under a finger and the immediate drag
      // under its mouse.
      return _TouchDraggable(
        data: data,
        feedback: feedback,
        child: _MouseDraggable(data: data, feedback: feedback, child: child),
      );
    },
  );
}

const Set<PointerDeviceKind> _touchKinds = {
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
};

/// Starts a drag as soon as a mouse moves; ignores every other pointer.
class _MouseDraggable extends Draggable<ChecklistItemDragData> {
  const new({
    required super.data,
    required super.feedback,
    required super.child,
  });

  @override
  MultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) => ImmediateMultiDragGestureRecognizer(
    allowedButtonsFilter: allowedButtonsFilter,
    supportedDevices: PointerDeviceKind.values.toSet().difference(_touchKinds),
  )..onStart = onStart;
}

/// Starts a drag after a long press of a finger or stylus; ignores a mouse.
class _TouchDraggable extends LongPressDraggable<ChecklistItemDragData> {
  const new({
    required super.data,
    required super.feedback,
    required super.child,
  });

  @override
  DelayedMultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) =>
      DelayedMultiDragGestureRecognizer(
          delay: delay,
          allowedButtonsFilter: allowedButtonsFilter,
          supportedDevices: _touchKinds,
        )
        ..onStart = (Offset position) {
          final result = onStart(position);
          if (result != null && hapticFeedbackOnStart) {
            HapticFeedback.selectionClick();
          }
          return result;
        };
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
