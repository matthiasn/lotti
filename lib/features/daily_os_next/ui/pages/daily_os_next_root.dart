import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/selected_date_provider.dart';
import 'package:lotti/features/daily_os_next/ui/pages/day_page.dart';
import 'package:lotti/features/daily_os_next/ui/pages/day_page_header.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/daily_os_date_strip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Entry point for the Daily OS Next surface.
///
/// Shows the [DayPage] for the selected date: the real plan when one
/// exists, otherwise the empty Day surface (its timeline still reflects
/// any tracked time), where the day's planning chat drafts one. The page's
/// masthead and week strip pick the day ([DayNavigation]).
class DailyOsNextRoot extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DailyOsNextRoot> createState() => _DailyOsNextRootState();
}

class _DailyOsNextRootState extends ConsumerState<DailyOsNextRoot> {
  DateTime get _today {
    final now = clock.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Opens the design-system date picker.
  ///
  /// Opens the shared Daily OS date picker and applies the pick. The
  /// picker window and its own Today quick action are documented on
  /// [showDailyOsDayPicker].
  Future<void> _pickDate() async {
    final selected = ref.read(dailyOsNextSelectedDateProvider);
    final date = await showDailyOsDayPicker(context, selected: selected);
    // The surface can be torn down while the sheet is up (tab switch,
    // sign-out); a `ref.read` on a disposed state would throw.
    if (!mounted) return;
    if (date != null) {
      ref.read(dailyOsNextSelectedDateProvider.notifier).select(date);
    }
  }

  void _goToToday() {
    ref.read(dailyOsNextSelectedDateProvider.notifier).goToToday();
  }

  @override
  Widget build(BuildContext context) {
    // Day selection lives in a provider so the desktop sidebar's
    // month calendar can drive it.
    final selectedDate = ref.watch(dailyOsNextSelectedDateProvider);
    final asyncPlan = ref.watch(currentDraftPlanProvider(selectedDate));
    if (asyncPlan.hasValue) {
      return _buildSurface(selectedDate, asyncPlan.requireValue);
    }
    if (asyncPlan.hasError) return _ErrorShell(error: '${asyncPlan.error}');
    return const _LoadingShell();
  }

  Widget _buildSurface(DateTime selectedDate, DraftPlan? plan) {
    final navigation = DayNavigation(
      today: _today,
      onSelect: ref.read(dailyOsNextSelectedDateProvider.notifier).select,
      onPick: _pickDate,
      onToday: _goToToday,
    );
    // One key for the day with and without a plan: the plan the chat drafts
    // replaces the empty day in place, chat and all, instead of a new page.
    return DayPage(
      key: ValueKey(selectedDate.toIso8601String()),
      draft: plan ?? DraftPlan.emptyForDay(selectedDate),
      hasPlan: plan != null,
      navigation: navigation,
    );
  }
}

class _LoadingShell extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Scaffold(
      backgroundColor: tokens.colors.background.level01,
      body: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorShell extends StatelessWidget {
  const new({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Scaffold(
      backgroundColor: tokens.colors.background.level01,
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(tokens.spacing.step6),
          child: Text(
            error,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.alert.error.ink,
            ),
          ),
        ),
      ),
    );
  }
}
