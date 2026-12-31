import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/features/account/api/account_api.dart';
import 'package:lotti/features/account/state/account_ai_controller.dart';
import 'package:lotti/features/account/ui/account_sign_in_fields.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/progress_bars/design_system_progress_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How much of the month's AI the account has used, when it starts again, and
/// where the requests go. When the service could not be asked, or the AI not be
/// set up, why, and a way to try again. Empty while it is being asked for the
/// first time, and for a service without AI.
class AccountAiUsageSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ai = ref.watch(accountAiControllerProvider);
    final usage = ai.value;
    if (usage == null && !ai.hasError) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final messages = context.messages;
    final gap = SizedBox(height: tokens.spacing.step3);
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
          gap,
          if (usage == null) ...[
            Text(accountAiFailureMessage(messages, ai.error), style: note),
            gap,
            DesignSystemButton(
              label: messages.aiInferenceErrorRetryButton,
              variant: DesignSystemButtonVariant.secondary,
              leadingIcon: LottiIcons.refresh,
              isLoading: ai.isLoading,
              onPressed: ref.read(accountAiControllerProvider.notifier).refresh,
            ),
          ] else ...[
            DesignSystemProgressBar(
              value: usage.usedPercent / 100,
              semanticsLabel: messages.accountAiUsed(usage.usedPercent),
            ),
            gap,
            Text(_standing(context, usage), style: note),
            gap,
            Text(messages.accountAiNote, style: note),
          ],
        ],
      ),
    );
  }

  static String _standing(BuildContext context, AccountAiUsage usage) {
    final messages = context.messages;
    final resetsOn = DateFormat.yMMMMd(
      Localizations.localeOf(context).toString(),
    ).format(usage.resetsAt.toLocal());
    return usage.usedUp
        ? messages.accountAiUsedUp(resetsOn)
        : '${messages.accountAiUsed(usage.usedPercent)}\n'
              '${messages.accountAiResets(resetsOn)}';
  }
}
