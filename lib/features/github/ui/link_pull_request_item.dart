import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/github/state/github_providers.dart';
import 'package:lotti/features/github/ui/link_pull_request_modal.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:material_ui/material_ui.dart';

/// The "Add" sheet's row that links a pull request to task [taskId]: it closes
/// the sheet, opens [showLinkPullRequestModal] and scrolls the page to the
/// Pull requests section once one is linked.
///
/// On a task that does not track pull requests yet the row says so, and turns
/// tracking on first.
class LinkPullRequestItem extends ConsumerWidget {
  const new(this.taskId, {required this.tracks, super.key});

  final String taskId;

  /// Whether the task tracks pull requests already.
  final bool tracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    return DsActionRow(
      tone: DsActionRowTone.accent,
      icon: LottiIcons.merge,
      title: tracks
          ? messages.githubLinkPullRequestTitle
          : messages.githubTrackPullRequests,
      subtitle: tracks ? null : messages.githubTrackPullRequestsHint,
      trailing: DsActionRowTrailing.chevron,
      onTap: () async {
        // Read before the sheet closes and this row's ref with it.
        final focus = ref.read(taskFocusControllerProvider(taskId).notifier);
        final tracked =
            tracks ||
            await ref.read(pullRequestRepositoryProvider).track(taskId);
        if (!context.mounted) return;
        Navigator.of(context).pop();
        if (!tracked) return;
        final linked = await showLinkPullRequestModal(context, taskId: taskId);
        if (linked ?? false) focus.publishPullRequestsFocus();
      },
    );
  }
}

/// The github feature's create-entry action for a task (wired into
/// `JournalDetailSlots.taskCreateActions`): offered on a task that tracks pull
/// requests, and on any other while this device may start tracking them.
Widget? linkPullRequestAction(WidgetRef ref, String taskId) {
  final tracks = ref.watch(taskTracksPullRequestsProvider(taskId));
  return tracks || ref.watch(gitHubTrackingAvailableProvider)
      ? LinkPullRequestItem(taskId, tracks: tracks)
      : null;
}
