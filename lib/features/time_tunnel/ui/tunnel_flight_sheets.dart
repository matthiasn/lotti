import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_calm_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_goal_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_posts_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_tick_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_goal_picker.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_trail.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:lotti/widgets/settings/settings_switch_row.dart';
import 'package:material_ui/material_ui.dart';

/// The rows of the sheets keep their own distance from the sides.
final EdgeInsets _rowsOnly = EdgeInsets.symmetric(
  vertical: dsTokensDark.spacing.step5,
);

Widget _inset(Widget child) => Padding(
  padding: EdgeInsets.symmetric(horizontal: dsTokensDark.spacing.step5),
  child: ConstrainedBox(
    constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
    child: child,
  ),
);

/// How the flight looks and feels: each choice with a line that says what it
/// does. [quiet] and [hours] hold for this visit.
Future<void> showTunnelViewOptions(
  BuildContext context, {
  required ValueNotifier<bool> quiet,
  required ValueNotifier<bool> hours,
}) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: context.messages.timeTunnelViewOptions,
  padding: _rowsOnly,
  builder: (_) => TunnelViewOptions(quiet: quiet, hours: hours),
);

class TunnelViewOptions extends ConsumerWidget {
  const new({required this.quiet, required this.hours, super.key});

  final ValueNotifier<bool> quiet;
  final ValueNotifier<bool> hours;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final calm = ref.watch(tunnelCalmProvider);
    final tick = ref.watch(tunnelTickProvider);
    final goals = ref.watch(tunnelGoalChoicesProvider).value ?? const [];
    final light = ref.watch(tunnelGoalProvider);
    final lit = goals.where((goal) => goal.meta.id == light).firstOrNull;
    Widget visit(ValueNotifier<bool> choice, String title, String hint) =>
        ValueListenableBuilder(
          valueListenable: choice,
          builder: (context, value, _) => _inset(
            SettingsSwitchRow(
              title: title,
              subtitle: hint,
              value: value,
              onChanged: (value) => choice.value = value,
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.designTokens.spacing.step3,
      children: [
        _inset(
          SettingsSwitchRow(
            title: messages.timeTunnelCalmFlight,
            subtitle: messages.timeTunnelCalmHint,
            value: calm,
            onChanged: (_) => ref.read(tunnelCalmProvider.notifier).toggle(),
          ),
        ),
        // Only a phone can be felt.
        if (platform.isMobile)
          _inset(
            SettingsSwitchRow(
              title: messages.timeTunnelTick,
              subtitle: messages.timeTunnelTickHint,
              value: tick && !calm,
              enabled: !calm,
              onChanged: (_) => ref.read(tunnelTickProvider.notifier).toggle(),
            ),
          ),
        visit(
          quiet,
          messages.timeTunnelShowQuiet,
          messages.timeTunnelShowQuietHint,
        ),
        _inset(
          SettingsSwitchRow(
            title: messages.timeTunnelShowPosts,
            subtitle: messages.timeTunnelShowPostsHint,
            value: ref.watch(tunnelPostsProvider),
            onChanged: (_) => ref.read(tunnelPostsProvider.notifier).toggle(),
          ),
        ),
        _inset(
          SettingsSwitchRow(
            title: messages.timeTunnelPicturedPosts,
            subtitle: messages.timeTunnelPicturedPostsHint,
            value: ref.watch(tunnelPicturedPostsProvider),
            enabled: ref.watch(tunnelPostsProvider),
            onChanged: (_) =>
                ref.read(tunnelPicturedPostsProvider.notifier).toggle(),
          ),
        ),
        visit(
          hours,
          messages.timeTunnelShowTime,
          messages.timeTunnelShowTimeHint,
        ),
        if (goals.isNotEmpty)
          DesignSystemListItem(
            key: const ValueKey('timeTunnelLight'),
            title: messages.timeTunnelLightTitle,
            subtitle: messages.timeTunnelLightHint(
              lit?.data.title ?? messages.goalChartStepsDaily,
            ),
            subtitleMaxLines: 3,
            trailing: const Icon(LottiIcons.chevronRight),
            onTap: () => showTunnelGoalPicker(context, ref, goals),
          ),
      ],
    );
  }
}

/// Where to fly and what to fly through: the years with something in them, and
/// everybody and everything the tunnel can be narrowed to.
Future<void> showTunnelPlaces(
  BuildContext context, {
  required TunnelYear year,
  required int inView,
  required ValueChanged<int> onYear,

  /// Who and what the memory in view is about: they come first.
  required List<TunnelAbout> about,
  required TunnelFilter? filter,
  required ValueChanged<TunnelFilter>? onFilter,
  required VoidCallback onAll,

  /// The way to what it is narrowed to, and all of that week. Null where it is
  /// not narrowed.
  Widget Function(VoidCallback close)? trail,
  VoidCallback? onWeek,
}) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: context.messages.timeTunnelGoTo,
  padding: _rowsOnly,
  builder: (sheetContext) {
    void close() => Navigator.of(sheetContext).pop();
    void then(VoidCallback go) {
      close();
      go();
    }

    return TunnelPlaces(
      years: year.lifeYears,
      inView: inView,
      onYear: (year) => then(() => onYear(year)),
      about: about,
      filter: filter,
      onFilter: onFilter == null
          ? null
          : (filter) => then(() => onFilter(filter)),
      onAll: () => then(onAll),
      trail: trail?.call(close),
      onWeek: onWeek == null ? null : () => then(onWeek),
    );
  },
);

class TunnelPlaces extends ConsumerWidget {
  const new({
    required this.years,
    required this.inView,
    required this.onYear,
    required this.about,
    required this.filter,
    required this.onFilter,
    required this.onAll,
    this.trail,
    this.onWeek,
    super.key,
  });

  /// Newest first.
  final List<int> years;
  final int inView;
  final ValueChanged<int> onYear;
  final List<TunnelAbout> about;
  final TunnelFilter? filter;
  final ValueChanged<TunnelFilter>? onFilter;
  final VoidCallback onAll;
  final Widget? trail;
  final VoidCallback? onWeek;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final format = DateFormat.y(Localizations.localeOf(context).toString());
    ref.watch(tunnelYearControllerProvider);
    final places = ref.read(tunnelYearControllerProvider.notifier).places;
    final near = {for (final it in about) it.filter};
    final rows = [
      ...places.where((it) => near.contains(it.about.filter)),
      ...places.where((it) => !near.contains(it.about.filter)),
    ];
    Icon? chosen({required bool isChosen}) =>
        isChosen ? const Icon(LottiIcons.confirm) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _inset(
          Wrap(
            spacing: tokens.spacing.step3,
            runSpacing: tokens.spacing.step3,
            children: [
              for (final year in years)
                DesignSystemChip(
                  label: format.format(DateTime(year)),
                  selected: year == inView,
                  outlined: true,
                  size: DesignSystemChipSize.touch,
                  onPressed: () => onYear(year),
                ),
            ],
          ),
        ),
        if (trail case final trail?) ...[
          SizedBox(height: tokens.spacing.step4),
          _inset(
            Align(alignment: AlignmentDirectional.centerStart, child: trail),
          ),
          if (onWeek case final onWeek?)
            DesignSystemListItem(
              key: const ValueKey('timeTunnelWeek'),
              title: messages.timeTunnelShowThatWeek,
              titleMaxLines: 2,
              leading: const Icon(LottiIcons.calendar),
              onTap: onWeek,
            ),
        ],
        if (onFilter case final onFilter?) ...[
          SizedBox(height: tokens.spacing.step3),
          _inset(
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Semantics(
                header: true,
                child: Text(
                  messages.timeTunnelFlyThrough,
                  style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                    color: tokens.colors.text.highEmphasis,
                  ),
                ),
              ),
            ),
          ),
          DesignSystemListItem(
            title: messages.timeTunnelEverything,
            leading: const Icon(LottiIcons.timeline),
            trailing: chosen(isChosen: filter == null),
            selected: filter == null,
            onTap: onAll,
          ),
          for (final (about: (:filter, :name, :color), :count) in rows)
            DesignSystemListItem(
              key: ValueKey(filter),
              title: name,
              titleMaxLines: 2,
              subtitle: messages.timeTunnelMemories(count),
              leading: Icon(tunnelFilterIcon(filter.kind), color: color),
              trailing: chosen(isChosen: filter == this.filter),
              selected: filter == this.filter,
              onTap: () => onFilter(filter),
            ),
        ],
      ],
    );
  }
}
