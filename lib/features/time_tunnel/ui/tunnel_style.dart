import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:material_ui/material_ui.dart';

/// The colours and type of the scene, resolved from tokens once so the
/// painter never needs a `BuildContext`.
@immutable
class TunnelStyle {
  const new({
    required this.space,
    required this.cool,
    required this.warm,
    required this.light,
    required this.nameStyle,
    required this.monthStyle,
  });

  /// The scene is dark whatever the app theme, so it reads the dark tokens.
  factory fromTokens(DsTokens tokens) {
    final caption = tokens.typography.styles.others.caption;
    return TunnelStyle(
      space: TunnelSceneHues.space,
      cool: TunnelSceneHues.cool,
      warm: TunnelSceneHues.warm,
      light: tokens.colors.text.highEmphasis,
      nameStyle: caption.copyWith(
        fontWeight: tokens.typography.weight.semiBold,
        shadows: const [
          Shadow(color: TunnelSceneHues.space, blurRadius: 8),
          Shadow(color: TunnelSceneHues.space, blurRadius: 3),
        ],
      ),
      monthStyle: caption.copyWith(color: tokens.colors.text.mediumEmphasis),
    );
  }

  final Color space;
  final Color cool;
  final Color warm;

  /// The neutral light: what colours are lifted toward, and the tint of a
  /// moment that hangs on no current.
  final Color light;
  final TextStyle nameStyle;
  final TextStyle monthStyle;

  /// The light of a week at [level]: cool and thin when low, warm when
  /// strong.
  Color ambient(double level, {double gain = 1.15}) =>
      Color.lerp(cool, warm, tunnelSmoothStep(level * gain))!;

  /// The colours of the walls on [date]: each season's own in its middle,
  /// blended in between.
  ({Color body, Color crest}) season(DateTime date) {
    const seasons = TunnelSceneHues.seasons;
    final day = date.difference(DateTime(date.year)).inHours / 24;
    // The first season peaks in mid-January.
    final at = (day - 15) / 365 * seasons.length;
    final from = seasons[at.floor() % seasons.length];
    final to = seasons[(at.floor() + 1) % seasons.length];
    final f = tunnelSmoothStep(at - at.floor());
    return (
      body: _alongTheHues(from.body, to.body, f),
      crest: _alongTheHues(from.crest, to.crest, f),
    );
  }

  /// Blends the short way around the colour wheel, so the colours between
  /// two seasons are as clear as the seasons; a plain blend goes grey.
  static Color _alongTheHues(Color from, Color to, double t) {
    final a = HSVColor.fromColor(from);
    final b = HSVColor.fromColor(to);
    final turn = (b.hue - a.hue + 540) % 360 - 180;
    return HSVColor.fromAHSV(
      1,
      (a.hue + turn * t) % 360,
      a.saturation + (b.saturation - a.saturation) * t,
      a.value + (b.value - a.value) * t,
    ).toColor();
  }

  /// [color] lifted the share [amount] toward white light.
  Color lifted(Color color, double amount) => Color.lerp(color, light, amount)!;
}

/// The text the painter draws, laid out once: month names and the names of
/// the currents. Owned by the page, which disposes it.
class TunnelLabels {
  new({
    required TunnelScene scene,
    required TunnelStyle style,
    required String Function(DateTime month) formatMonth,
    required String Function(DateTime month) formatStripMonth,
    required TextScaler textScaler,
    required TextDirection textDirection,
  }) {
    TextPainter layout(String text, TextStyle textStyle) => TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    months = [
      for (final month in scene.monthStarts)
        layout(formatMonth(month.date), style.monthStyle),
    ];
    stripMonths = [
      for (final month in scene.monthStarts)
        layout(formatStripMonth(month.date), style.monthStyle),
    ];
    names = {
      for (final path in scene.paths.values)
        path.current.id: layout(
          path.current.name,
          style.nameStyle.copyWith(color: path.current.color),
        ),
    };
  }

  /// Indexed like `TunnelScene.monthStarts`.
  late final List<TextPainter> months;

  /// The short month names under the year strip, indexed the same way.
  late final List<TextPainter> stripMonths;

  /// By current id.
  late final Map<String, TextPainter> names;

  void dispose() {
    for (final painter in [...months, ...stripMonths, ...names.values]) {
      painter.dispose();
    }
  }
}

/// Soft dark over the scene behind the controls at its top or its bottom, for
/// a stack. Drags go through it.
class TunnelShade extends StatelessWidget {
  const new({required this.top, required this.height, super.key});

  final bool top;
  final double height;

  @override
  Widget build(BuildContext context) => Positioned(
    top: top ? 0 : null,
    bottom: top ? null : 0,
    left: 0,
    right: 0,
    height: height,
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: top ? Alignment.topCenter : Alignment.bottomCenter,
            end: top ? Alignment.bottomCenter : Alignment.topCenter,
            colors: [
              TunnelSceneHues.space.withValues(alpha: 0.92),
              TunnelSceneHues.space.withValues(alpha: 0),
            ],
            stops: const [0.4, 1],
          ),
        ),
      ),
    ),
  );
}
