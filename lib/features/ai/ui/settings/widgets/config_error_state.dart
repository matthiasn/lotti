import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A reusable error state widget for configuration lists
///
/// Displays error information with an optional retry button.
/// Designed to provide a consistent error UI across the AI settings module.
///
/// The widget shows:
/// - An error icon
/// - A title explaining that an error occurred
/// - The error message
/// - An optional retry button if a callback is provided
///
/// Example:
/// ```dart
/// ConfigErrorState(
///   error: 'Network connection failed',
///   onRetry: () => refetchData(),
/// )
/// ```
class ConfigErrorState extends StatelessWidget {
  const new({
    required this.error,
    this.onRetry,
    super.key,
  });

  /// The error object or message to display
  final Object error;

  /// Optional callback for retry functionality
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildErrorIcon(context),
          const SizedBox(height: 16),
          _buildTitle(context),
          const SizedBox(height: 8),
          _buildErrorMessage(context),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            _buildRetryButton(context),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorIcon(BuildContext context) {
    return Icon(
      LottiIcons.error,
      size: 64,
      color: context.colorScheme.error,
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      'Error loading configurations',
      style: context.textTheme.titleMedium?.copyWith(
        color: context.colorScheme.error,
      ),
    );
  }

  Widget _buildErrorMessage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Text(
        error.toString(),
        style: context.textTheme.bodyMedium,
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildRetryButton(BuildContext context) {
    return DesignSystemButton(
      onPressed: onRetry,
      leadingIcon: LottiIcons.refresh,
      label: context.messages.aiProviderConnectionRetryButton,
      size: DesignSystemButtonSize.large,
    );
  }
}
