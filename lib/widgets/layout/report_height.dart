import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Reports the height its child was laid out at, after the frame.
class ReportHeight extends SingleChildRenderObjectWidget {
  const new({required this.onChanged, required super.child, super.key});

  final ValueChanged<double> onChanged;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReportHeight(onChanged);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderReportHeight).onChanged = onChanged;
}

class _RenderReportHeight extends RenderProxyBox {
  new(this.onChanged);

  ValueChanged<double> onChanged;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _reported) return;
    _reported = height;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChanged(height));
  }
}
