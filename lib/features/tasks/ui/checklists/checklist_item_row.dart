import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_item_row_state.dart';
import 'package:material_ui/material_ui.dart';

/// Duration for the archive SnackBar countdown.
const kChecklistArchiveDuration = Duration(seconds: 2);

/// Duration for the delete SnackBar countdown.
const kChecklistDeleteDuration = Duration(seconds: 5);

/// Which of a checklist's items a row stands among.
enum ChecklistSection {
  /// Items still to do: a row leaves shortly after its item is done.
  open,

  /// Checked and archived items.
  done,
}

/// One item of a checklist: its checkbox and its words.
///
/// - Tapping the words edits them in place.
/// - Swipe right archives or restores; swipe left deletes with undo.
/// - Dragging the row (a long press under a finger) moves it, within the list
///   or to another checklist, via `checklistItemDraggable`.
/// - In a [section], shows only while its item belongs there.
class ChecklistItemRow extends ConsumerStatefulWidget {
  const new({
    required this.itemId,
    required this.checklistId,
    required this.taskId,
    required this.index,
    this.section,
    this.onEditingChanged,
    super.key,
  });

  final String itemId;
  final String checklistId;
  final String taskId;

  /// The item's place among all of the checklist's items.
  final int index;

  /// Null for an item shown on its own, which always shows.
  final ChecklistSection? section;

  /// Tells when typing in the row starts and ends, so that whoever shows it
  /// does not take it away with unsaved words in it.
  final ValueChanged<bool>? onEditingChanged;

  @override
  ConsumerState<ChecklistItemRow> createState() => ChecklistItemRowState();
}

/// The columns every line of a checklist card keeps to: [leading] in a tap
/// target's width, then [child].
class ChecklistRowFrame extends StatelessWidget {
  const new({
    required this.leading,
    required this.child,
    this.isEditing = false,
    super.key,
  });

  final Widget leading;
  final Widget child;

  /// Tints the row that is being typed in.
  final bool isEditing;

  /// The room above and below a line's words, which makes one line of them as
  /// tall as the checkbox's tap target.
  static EdgeInsets textPadding(DsTokens tokens) =>
      EdgeInsets.symmetric(vertical: tokens.spacing.step4);

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return ColoredBox(
      color: isEditing ? tokens.colors.surface.selected : Colors.transparent,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: tokens.spacing.step2,
          end: tokens.spacing.step5,
        ),
        child: Row(
          // A title that wraps keeps its checkbox at the first line.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox.square(
              dimension: TapTargets.compact,
              child: Center(child: leading),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
