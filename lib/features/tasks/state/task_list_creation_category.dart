import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/journal/state/journal_page_controller.dart';

/// The one real value in [selections], or null when the filter names none,
/// several, or only the empty id the UI uses for "Unassigned".
String? singleRealSelection(Set<String> selections) {
  if (selections.length != 1) return null;
  final selection = selections.single;
  return selection.isEmpty ? null : selection;
}

/// Reads the category a task made *away from* the task list starts in: the
/// one category the task list is narrowed to, as the user last left it.
///
/// A task made on the task list inherits its filter there. One made from
/// outside the app — a home screen widget — has no page to read, and after a
/// cold start the list's controller still holds its defaults, so this waits
/// for the saved filter first. Only the category is inherited: a status or a
/// project the user cannot see from the home screen would be a surprise.
final taskListCreationCategoryProvider = Provider<Future<String?> Function()>(
  (ref) => () async {
    await ref
        .read(journalPageControllerProvider(true).notifier)
        .persistedFiltersLoaded;
    if (!ref.mounted) return null;
    return singleRealSelection(
      ref.read(journalPageControllerProvider(true)).selectedCategoryIds,
    );
  },
);
