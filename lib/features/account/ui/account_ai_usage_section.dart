import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/account/state/account_ai_controller.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How much of the month's AI the account has used, when it starts again, and
/// where the requests go. Empty while the service has not said, and for a
/// service without AI.
class AccountAiUsageSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usage = ref.watch(accountAiControllerProvider).value;
    if (usage == null) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final messages = context.messages;
    final resetsOn = DateFormat.yMMMMd(
      Localizations.localeOf(context).toString(),
    ).format(usage.resetsAt.toLocal());
    final note = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );

    return Padding(
      padding: EdgeInsets.only(
        left: tokens.spacing.step5,
        top: tokens.spacing.step6,
        right: tokens.spacing.step5,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            messages.aiProviderLottiName,
            style: tokens.typography.styles.subtitle.subtitle2.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
          SizedBox(height: tokens.spacing.step3),
          DesignSystemProgressBar(
            value: usage.usedPercent / 100,
            semanticsLabel: messages.accountAiUsed(usage.usedPercent),
          ),
          SizedBox(height: tokens.spacing.step3),
          Text(
            usage.usedUp
                ? messages.accountAiUsedUp(resetsOn)
                : '${messages.accountAiUsed(usage.usedPercent)}\n'
                      '${messages.accountAiResets(resetsOn)}',
            style: note,
          ),
          SizedBox(height: tokens.spacing.step3),
          Text(messages.accountAiNote, style: note),
        ],
      ),
    );
  }
}
