import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:material_ui/material_ui.dart';

/// The years that hold something, the newest at the end where the strip has it.
/// A tap goes to the last day of one. The one the traveller is in is lit and
/// kept in sight.
class TunnelYearLabels extends StatefulWidget {
  const new({
    required this.year,
    required this.motion,
    required this.onYear,
    super.key,
  });

  final TunnelYear year;
  final TunnelMotionController motion;
  final ValueChanged<int> onYear;

  @override
  State<TunnelYearLabels> createState() => _TunnelYearLabelsState();
}

class _TunnelYearLabelsState extends State<TunnelYearLabels> {
  final Map<int, GlobalKey> _keys = {};
  late int _current = _yearInFocus;

  int get _yearInFocus => widget.year.dayAt(widget.motion.tau).year;

  @override
  void initState() {
    super.initState();
    widget.motion.addListener(_follow);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  @override
  void didUpdateWidget(TunnelYearLabels oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motion == widget.motion) return;
    oldWidget.motion.removeListener(_follow);
    widget.motion.addListener(_follow);
  }

  @override
  void dispose() {
    widget.motion.removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    final year = _yearInFocus;
    if (year == _current) return;
    setState(() => _current = year);
    _reveal();
  }

  void _reveal() {
    if (_keys[_current]?.currentContext case final label?) {
      Scrollable.ensureVisible(label, alignment: 0.5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final format = DateFormat.y(Localizations.localeOf(context).toString());
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        child: Row(
          children: [
            for (final year in widget.year.lifeYears.reversed)
              Semantics(
                key: _keys.putIfAbsent(year, GlobalKey.new),
                button: true,
                selected: year == _current,
                child: InkWell(
                  onTap: () => widget.onYear(year),
                  borderRadius: BorderRadius.circular(tokens.radii.s),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.spacing.step3,
                      vertical: tokens.spacing.step4,
                    ),
                    child: Text(
                      format.format(DateTime(year)),
                      style: tokens.typography.styles.others.caption.copyWith(
                        color: year == _current
                            ? tokens.colors.interactive.enabled
                            : tokens.colors.text.mediumEmphasis,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
