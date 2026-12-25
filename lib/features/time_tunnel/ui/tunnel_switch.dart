import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The two ways to look back: flying through the memories, or month by month.
class TunnelSwitch extends StatelessWidget {
  const new({required this.isMonths, required this.onSwitch, super.key});

  final bool isMonths;

  /// Goes to the other one.
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) => FittedBox(
    // Long words in large text get smaller before they run over.
    fit: BoxFit.scaleDown,
    child: DsSegmentedToggle<bool>(
      segments: [
        DsSegment(false, context.messages.timeTunnelFlight),
        DsSegment(true, context.messages.timeTunnelMonths),
      ],
      selected: isMonths,
      touch: true,
      onChanged: (value) {
        if (value != isMonths) onSwitch();
      },
    ),
  );
}
