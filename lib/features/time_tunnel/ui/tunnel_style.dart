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
    required this.quietBar,
    required this.richBar,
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
      quietBar: tokens.colors.text.lowEmphasis,
      richBar: Color.lerp(
        TunnelSceneHues.cool,
        tokens.colors.text.highEmphasis,
        0.6,
      )!,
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

  /// The year strip's bars: a routine week, and a week with something in it.
  final Color quietBar;
  final Color richBar;

  /// The light of a week at [level]: cool and thin when low, warm when
  /// strong.
  Color ambient(double level, {double gain = 1.15}) =>
      Color.lerp(cool, warm, tunnelSmoothStep(level * gain))!;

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
