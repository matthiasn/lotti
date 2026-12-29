import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/navigation/resizable_divider.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/app_bar/title_app_bar.dart'
    show liesOverItsOrigin;
import 'package:material_ui/material_ui.dart';

/// The narrowest a task may be beside its document, and a document beside
/// its task, at the text size in use.
({double task, double document}) documentBesideTaskMinWidths(
  BuildContext context,
) {
  final textScale = math.max<double>(
    1,
    MediaQuery.textScalerOf(context).scale(1),
  );
  return (
    task: kActionListContentMaxWidth * textScale,
    document: kDocumentPaneMinWidth * textScale,
  );
}

/// The width that holds a task and its document side by side, the divider
/// between them included. Every pane that decides whether they fit — the
/// detail pane, the task list and the day column that step aside for them —
/// asks here.
double documentBesideTaskMinWidth(BuildContext context) {
  final widths = documentBesideTaskMinWidths(context);
  return widths.task + ResizableDivider.layoutWidth + widths.document;
}

/// Opens document [documentId] of task [taskId] where the task is shown —
/// the same rule `openLinkedTaskDetail` follows for a linked task.
///
/// Desktop: the detail pane shows the document
/// (`NavService.desktopTaskDocument`) beside its task where both fit
/// ([documentBesideTaskMinWidth]), else over it, the task page kept mounted
/// beneath so closing the document returns to it as it was.
///
/// Mobile, or a task page that itself lies over another surface
/// ([liesOverItsOrigin]): pushes
/// the document page onto the navigator, so back lands on the task.
void openTaskDocument(
  BuildContext context, {
  required String taskId,
  required String documentId,
}) {
  if (isDesktopLayout(context) && !liesOverItsOrigin(context)) {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(navServiceProvider).desktopTaskDocument.value = (
      taskId: taskId,
      documentId: documentId,
    );
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => TaskDocumentPage(taskId: taskId, documentId: documentId),
    ),
  );
}
