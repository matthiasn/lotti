import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_task_proposal.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_plan_card.dart';
import 'package:material_ui/material_ui.dart';

/// What a planner reply proposed under [proposalId], as that reply's card:
/// a drafted day or changes to the plan ([DayPlanCard]), or a new task
/// ([DayChatTaskProposal]). Read by id, decided or not, so a decision shows
/// where it was made; nothing once it is gone.
class DayChatProposal extends ConsumerWidget {
  const new({required this.day, required this.proposalId, super.key});

  final DateTime day;
  final String proposalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isDayTaskProposalId(proposalId)) {
      return DayChatTaskProposal(day: day, proposalId: proposalId);
    }
    final diff = ref.watch(planDiffProvider((day, proposalId))).value;
    if (diff == null || diff.changes.isEmpty) return const SizedBox.shrink();
    return DayPlanCard(day: day, diff: diff);
  }
}
