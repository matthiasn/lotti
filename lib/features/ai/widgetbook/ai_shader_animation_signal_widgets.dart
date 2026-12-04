part of 'ai_shader_animations_widgetbook.dart';

class _RoutePreview extends StatelessWidget {
  const _RoutePreview({
    required this.label,
    required this.width,
    required this.child,
  });

  final String label;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;

    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
          SizedBox(height: tokens.spacing.step3),
          Center(child: child),
        ],
      ),
    );
  }
}

class _WidgetbookCanvas extends StatelessWidget {
  const _WidgetbookCanvas({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;

    return DecoratedBox(
      decoration: BoxDecoration(color: tokens.colors.background.level01),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.sectionGap),
        child: child,
      ),
    );
  }
}
