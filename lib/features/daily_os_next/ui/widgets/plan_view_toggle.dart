import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Which read-only projection of the day is currently being shown.
enum PlanView { agenda, day, activity, map }

/// Pill-shaped segmented control that swaps between the Agenda (intent), Day
/// (mechanics), Activity (what the planner was told) and Map (all that was recorded,
/// and where) projections. A thin wrapper over the shared
/// [DsSegmentedToggle] so it speaks the same visual language as the Time
/// Analysis chart-mode toggle. Mirrors the toggle in
/// `prototype/screens/plan.jsx → PlanDesktop`.
class PlanViewToggle extends StatelessWidget {
  const new({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final PlanView selected;
  final ValueChanged<PlanView> onChanged;

  /// The largest text the four words fit side by side with on a phone.
  static const double maxTextScale = 1.5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // On a phone it has a row of its own, and fills it.
        final fills = !isDesktopLayout(context);
        // Words say what each view is; glyphs stand in only where large text
        // or a narrow pane leaves no room for all the labels.
        final useIcons =
            !fills &&
            (MediaQuery.textScalerOf(context).scale(1) > 1.3 ||
                constraints.maxWidth < 340);
        final toggle = DsSegmentedToggle<PlanView>(
          expand: fills,
          selected: selected,
          onChanged: onChanged,
          segments: [
            DsSegment(
              PlanView.agenda,
              context.messages.dailyOsNextPlanViewAgenda,
              icon: useIcons ? LottiIcons.list : null,
              activeIcon: useIcons ? LottiIcons.list : null,
            ),
            DsSegment(
              PlanView.day,
              context.messages.dailyOsNextPlanViewDay,
              // The Day view is the block timeline, so it takes the timeline
              // glyph; Activity's stacked cards take the rows glyph.
              icon: useIcons ? LottiIcons.timeline : null,
              activeIcon: useIcons ? LottiIcons.timeline : null,
            ),
            DsSegment(
              PlanView.activity,
              context.messages.dailyOsNextPlanViewActivity,
              icon: useIcons ? LottiIcons.viewRows : null,
              activeIcon: useIcons ? LottiIcons.viewRows : null,
            ),
            DsSegment(
              PlanView.map,
              context.messages.dailyOsNextPlanViewMap,
              icon: useIcons ? LottiIcons.map : null,
              activeIcon: useIcons ? LottiIcons.map : null,
            ),
          ],
        );
        if (fills) {
          // The four words grow as far as they fit side by side.
          return MediaQuery.withClampedTextScaling(
            maxScaleFactor: maxTextScale,
            child: toggle,
          );
        }
        // A little smaller where the words of a language are a few pixels too wide.
        return FittedBox(fit: BoxFit.scaleDown, child: toggle);
      },
    );
  }
}
