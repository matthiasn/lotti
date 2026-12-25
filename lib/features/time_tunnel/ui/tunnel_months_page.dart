import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_month_providers.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/month_biographer_pane.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_moment_opening.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_chapter_section.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_covers.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_notes_section.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_placeholder.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_switch.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Looking back month by month: all months of a year as covers, or the page of
/// one. Where there is room the months stand beside the page.
///
/// It shows the years the tunnel has read, so going from one to the other reads
/// nothing again, and an older year is read when it is asked for.
class TunnelMonthsPage extends ConsumerStatefulWidget {
  const new({
    required this.months,
    required this.goTo,
    required this.onMonths,
    required this.onFlight,
    required this.onFilter,
    this.onClose,
    super.key,
  });

  final TunnelMonths months;
  final TunnelGoTo goTo;
  final ValueChanged<TunnelMonths> onMonths;

  /// Goes back to flying through all of it.
  final VoidCallback onFlight;

  /// Flies through what the filter leaves.
  final ValueChanged<TunnelFilter> onFilter;

  /// Leaves the tunnel. Null where something else does, such as a sidebar.
  final VoidCallback? onClose;

  @override
  ConsumerState<TunnelMonthsPage> createState() => _TunnelMonthsPageState();
}

class _TunnelMonthsPageState extends ConsumerState<TunnelMonthsPage> {
  /// From here on the months stand beside the page.
  static const double _wide = 760;

  /// From here on the conversation has room beside the page.
  static const double _wideTalk = 820;

  TunnelYear? _year;
  TunnelMonthBook? _book;

  /// The month whose conversation is open.
  DateTime? _talksAbout;

  @override
  void initState() {
    super.initState();
    _monthSeen();
    // Years that the tunnel shows cannot change while this is built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(tunnelYearControllerProvider.notifier)
        ..narrow(null)
        ..showQuiet(value: false);
    });
    ref.listenManual(
      tunnelYearControllerProvider,
      (_, _) => _reach(),
      fireImmediately: true,
    );
  }

  @override
  void didUpdateWidget(TunnelMonthsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.months == widget.months) return;
    _monthSeen();
    _reach();
  }

  DateTime? get _month => switch (widget.months) {
    (:final year, month: final month?) => DateTime(year, month),
    _ => null,
  };

  /// Its banner has done its work, wherever the user came from.
  void _monthSeen() {
    if (_month case final month?) {
      ref.read(tunnelMonthBannersProvider).opened(month).ignore();
    }
  }

  /// Reads on until all of the year is there.
  void _reach() {
    final year = ref.read(tunnelYearControllerProvider).value;
    if (year == null) return;
    ref
        .read(tunnelYearControllerProvider.notifier)
        .reach(year.weeksBack(DateTime(widget.months.year)))
        .ignore();
  }

  void _goToMonth(DateTime month) =>
      widget.onMonths((year: month.year, month: month.month));

  void _goToYear(int year) => widget.onMonths((year: year, month: null));

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final async = ref.watch(tunnelYearControllerProvider);
    final year = async.value;
    // Still narrowed, it is on its way out of the tunnel.
    if (year != null && year.litWeeks == null && !identical(year, _year)) {
      _year = year;
      _book = TunnelMonthBook(year);
    }
    final book = _book;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: context.messages.timeTunnelMonths,
      child: Scaffold(
        backgroundColor: tokens.colors.background.level01,
        body: book == null
            ? TunnelPlaceholder(
                failed: async.hasError,
                onClose: widget.onClose,
              )
            : SafeArea(
                child: Column(
                  children: [
                    _header(context),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) => _content(
                          context,
                          book,
                          isWide: constraints.maxWidth >= _wide,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _header(BuildContext context) => Padding(
    padding: EdgeInsets.all(context.designTokens.spacing.step2),
    child: Row(
      children: [
        SizedBox.square(
          dimension: kMinInteractiveDimension,
          child: switch (widget.onClose) {
            null => null,
            final onClose => IconButton(
              icon: const Icon(LottiIcons.close),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: onClose,
            ),
          },
        ),
        Expanded(
          child: Center(
            child: TunnelSwitch(isMonths: true, onSwitch: widget.onFlight),
          ),
        ),
        const SizedBox.square(dimension: kMinInteractiveDimension),
      ],
    ),
  );

  Widget _content(
    BuildContext context,
    TunnelMonthBook book, {
    required bool isWide,
  }) {
    final year = widget.months.year;
    final asked = _month;
    final month = asked != null && book.has(asked)
        ? asked
        : isWide
        ? book.openingOf(year)
        : null;
    if (!isWide) {
      return month == null
          ? TunnelMonthCovers(
              book: book,
              year: year,
              onYear: _goToYear,
              onMonth: _goToMonth,
            )
          : _page(context, book, month, isWide: false);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TunnelMonthList(
          book: book,
          year: year,
          shown: month,
          onYear: _goToYear,
          onMonth: _goToMonth,
        ),
        VerticalDivider(
          width: 1,
          color: context.designTokens.colors.decorative.level01,
        ),
        Expanded(
          child: month == null
              ? const SizedBox.shrink()
              : _page(context, book, month, isWide: true),
        ),
      ],
    );
  }

  Widget _page(
    BuildContext context,
    TunnelMonthBook book,
    DateTime month, {
    required bool isWide,
  }) => LayoutBuilder(
    builder: (context, constraints) {
      final isTalking = _talksAbout == month;
      // Without room for both, the conversation takes the page's place.
      final isBeside = isWide && constraints.maxWidth >= _wideTalk;
      final isCovered = isTalking && !isBeside;
      void close() => setState(() => _talksAbout = null);
      return PopScope<void>(
        canPop: !isTalking,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) close();
        },
        child: Stack(
          children: [
            // Stays where it was while it is covered.
            PositionedDirectional(
              start: 0,
              end: isTalking && isBeside ? constraints.maxWidth / 2 : 0,
              top: 0,
              bottom: 0,
              child: Offstage(
                offstage: isCovered,
                child: ExcludeFocus(
                  excluding: isCovered,
                  child: _monthPage(
                    context,
                    book,
                    month,
                    // Covered it stays as it is, too.
                    hasNotesBeside: isWide && !(isTalking && isBeside),
                    isWide: isWide,
                    isTalking: isTalking,
                  ),
                ),
              ),
            ),
            if (isTalking)
              PositionedDirectional(
                start: isBeside ? constraints.maxWidth / 2 : 0,
                end: 0,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: isBeside
                        ? BorderDirectional(
                            start: BorderSide(
                              color: context
                                  .designTokens
                                  .colors
                                  .decorative
                                  .level01,
                            ),
                          )
                        : null,
                  ),
                  child: MonthBiographerPane(
                    key: ValueKey(month),
                    month: book[month],
                    isBeside: isBeside,
                    onClose: close,
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );

  Widget _monthPage(
    BuildContext context,
    TunnelMonthBook book,
    DateTime month, {
    required bool hasNotesBeside,
    required bool isWide,
    required bool isTalking,
  }) => Column(
    children: [
      Expanded(
        child: TunnelMonthView(
          // Another month begins at its top.
          key: ValueKey(month),
          month: book[month],
          isRead: book.isRead(month),
          isWide: hasNotesBeside,
          goTo: widget.goTo,
          onAll: isWide ? null : () => _goToYear(month.year),
          chapter: TunnelMonthChapterSection(
            month: month,
            // It is told of all of the month, or of none.
            onTalk: isTalking || !book.isRead(month)
                ? null
                : () {
                    setState(() => _talksAbout = month);
                    // Beside the list it can be shown without having been asked
                    // for, and would be gone in a narrower window.
                    if (_month == null) _goToMonth(month);
                  },
          ),
          notes: TunnelMonthNotesSection(month: month, goTo: widget.goTo),
        ),
      ),
      _footer(context, book, month),
    ],
  );

  /// In larger text than this the neighbours are chevrons alone.
  static const double _namesUpTo = 1.3;

  Widget _footer(BuildContext context, TunnelMonthBook book, DateTime month) {
    final tokens = context.designTokens;
    final locale = Localizations.localeOf(context).toString();
    final hasNames = MediaQuery.textScalerOf(context).scale(1) <= _namesUpTo;
    Widget beside(int by) {
      final other = DateTime(month.year, month.month + by);
      final format = other.year == month.year
          ? DateFormat('LLL', locale)
          : DateFormat('LLL y', locale);
      // Keeps its place, so that the way on stays where it is.
      return Visibility(
        visible: book.has(other),
        maintainState: true,
        maintainAnimation: true,
        maintainSize: true,
        child: DesignSystemButton(
          key: ValueKey(by < 0 ? 'tunnelMonthBefore' : 'tunnelMonthAfter'),
          label: hasNames
              ? toBeginningOfSentenceCase(format.format(other))
              : '',
          semanticsLabel: tunnelMonthName(context, other),
          leadingIcon: by < 0 ? LottiIcons.chevronLeft : null,
          trailingIcon: by > 0 ? LottiIcons.chevronRight : null,
          variant: DesignSystemButtonVariant.quiet,
          size: DesignSystemButtonSize.medium,
          tapTargetSize: MaterialTapTargetSize.padded,
          onPressed: () => _goToMonth(other),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: tokens.colors.decorative.level01),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.step3,
          vertical: tokens.spacing.step2,
        ),
        child: Row(
          children: [
            beside(-1),
            Expanded(
              child: book[month].count == 0
                  ? const SizedBox.shrink()
                  // A long name gets smaller before it is cut off.
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: DesignSystemButton(
                        key: const ValueKey('tunnelMonthFly'),
                        label: context.messages.timeTunnelFlyThroughMonth(
                          DateFormat('LLLL', locale).format(month),
                        ),
                        size: DesignSystemButtonSize.medium,
                        tapTargetSize: MaterialTapTargetSize.padded,
                        onPressed: () =>
                            widget.onFilter(TunnelFilter.month(month)),
                      ),
                    ),
            ),
            beside(1),
          ],
        ),
      ),
    );
  }
}
