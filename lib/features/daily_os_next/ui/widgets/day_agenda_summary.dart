import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_panel.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// What the Agenda opens on, scrolling with it: the day briefing, one quiet
/// line whose words unfold under it ([DayBriefingPanel]). Nothing else stands
/// between the page's tabs and its lists.
class DayAgendaSummary extends ConsumerWidget {
  const new({required this.draft, super.key});

  final DraftPlan draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final open = ref.watch(
      dayBriefingControllerProvider(draft.dayDate).select((s) => s.open),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DayBriefingButton(draft: draft),
        ),
        if (open) ...[
          DsRowsCard(
            rows: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  DayRowScaffold.inset(context),
                  tokens.spacing.step4,
                  DayRowScaffold.inset(context),
                  // The footer's buttons bring their own room.
                  tokens.spacing.step2,
                ),
                child: DayBriefingPanel(draft: draft),
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.step4),
        ],
      ],
    );
  }
}
