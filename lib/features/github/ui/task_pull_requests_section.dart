import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/cards/ds_edge_action_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/github/state/github_providers.dart';
import 'package:lotti/features/github/ui/link_pull_request_modal.dart';
import 'package:lotti/features/github/ui/pull_request_row.dart';
import 'package:lotti/features/github/ui/pull_requests_card.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the section's controls by.
abstract final class TaskPullRequestsKeys {
  static const link = Key('pull-requests-link');
}

/// The task's pull requests, in their own card after its linked tasks.
///
/// `TaskForm` includes it once the task tracks pull requests, or while one
/// is linked (`taskShowsPullRequestsProvider`). "Link a pull request" on the
/// card's top border names the card and is its one control
/// ([DsEdgeActionCard]); with none linked, that button stands alone.
class TaskPullRequestsSection extends ConsumerWidget {
  const new({required this.taskId, super.key});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(taskPullRequestsProvider(taskId));
    final messages = context.messages;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: context.designTokens.spacing.step3,
      ),
      child: DsEdgeActionCard(
        actionKey: TaskPullRequestsKeys.link,
        label: messages.githubLinkPullRequestTitle,
        onTap: () => showLinkPullRequestModal(context, taskId: taskId),
        child: entries.isEmpty
            ? null
            : Semantics(
                container: true,
                explicitChildNodes: true,
                label: '${messages.githubPullRequestsTitle}, ${entries.length}',
                child: PullRequestRowList(
                  rows: [
                    for (final entry in entries)
                      PullRequestRow(
                        key: ValueKey(entry.id),
                        taskId: taskId,
                        entry: entry,
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
