import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// What shows before the first year has loaded: open dark space, or one
/// quiet line when the year could not be read.
class TunnelPlaceholder extends StatelessWidget {
  const new({required this.failed, required this.onClose, super.key});

  final bool failed;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Stack(
      children: [
        if (failed)
          Center(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.step7),
              child: Text(
                context.messages.timeTunnelLoadError,
                textAlign: TextAlign.center,
                style: tokens.typography.styles.body.bodyMedium.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            ),
          ),
        if (onClose != null)
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.step2),
              child: IconButton(
                icon: const Icon(LottiIcons.close),
                color: tokens.colors.text.mediumEmphasis,
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onClose,
              ),
            ),
          ),
      ],
    );
  }
}
