import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';

/// Where each child of [ActionBarRecordingLayout] goes.
enum ActionBarRecordingSlot { actions, between, row }

/// Lays out a sticky action bar's [actions] and its recording [row]: on one
/// line when the room beside the actions is at least
/// [kActionBarRecordingRowMinWidth], the row taking that room up to
/// [kActionBarRecordingRowMaxWidth]; otherwise
/// stacked, the row under the actions across the bar's width. [between] sits
/// under the actions when stacked, under the line when not.
///
/// The actions are laid out loose at the bar's width, so a bar that drops
/// buttons by width still sees the whole bar.
class ActionBarRecordingLayout
    extends
        SlottedMultiChildRenderObjectWidget<ActionBarRecordingSlot, RenderBox> {
  const ActionBarRecordingLayout({
    required this.actions,
    required this.gap,
    this.between,
    this.row,
    super.key,
  });

  final Widget actions;
  final Widget? between;
  final Widget? row;

  /// The space between the actions and the row, either way.
  final double gap;

  @override
  Iterable<ActionBarRecordingSlot> get slots => ActionBarRecordingSlot.values;

  @override
  Widget? childForSlot(ActionBarRecordingSlot slot) => switch (slot) {
    ActionBarRecordingSlot.actions => actions,
    ActionBarRecordingSlot.between => between,
    ActionBarRecordingSlot.row => row,
  };

  @override
  RenderActionBarRecordingLayout createRenderObject(BuildContext context) =>
      RenderActionBarRecordingLayout(gap: gap);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderActionBarRecordingLayout renderObject,
  ) => renderObject.gap = gap;
}

class RenderActionBarRecordingLayout extends RenderBox
    with SlottedContainerRenderObjectMixin<ActionBarRecordingSlot, RenderBox> {
  RenderActionBarRecordingLayout({required this._gap});

  double _gap;
  double get gap => _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  /// Whether the last layout put the row beside the actions.
  @visibleForTesting
  bool inline = false;

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final actions = childForSlot(ActionBarRecordingSlot.actions)!;
    final between = childForSlot(ActionBarRecordingSlot.between);
    final row = childForSlot(ActionBarRecordingSlot.row);

    actions.layout(BoxConstraints(maxWidth: width), parentUsesSize: true);
    final room = width - actions.size.width - _gap;
    inline = row != null && room >= kActionBarRecordingRowMinWidth;

    var y = 0.0;
    if (row != null && inline) {
      final rowWidth = math.min(room, kActionBarRecordingRowMaxWidth);
      row.layout(
        BoxConstraints.tightFor(width: rowWidth),
        parentUsesSize: true,
      );
      final lineHeight = math.max(actions.size.height, row.size.height);
      final left = (width - actions.size.width - _gap - rowWidth) / 2;
      _place(actions, left, (lineHeight - actions.size.height) / 2);
      _place(
        row,
        left + actions.size.width + _gap,
        (lineHeight - row.size.height) / 2,
      );
      y = lineHeight;
    } else {
      _place(actions, (width - actions.size.width) / 2, 0);
      y = actions.size.height;
    }

    if (between != null) {
      between.layout(
        BoxConstraints.tightFor(width: width),
        parentUsesSize: true,
      );
      _place(between, 0, y);
      y += between.size.height;
    }

    if (row != null && !inline) {
      row.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      _place(row, 0, y + _gap);
      y += _gap + row.size.height;
    }

    size = constraints.constrain(Size(width, y));
  }

  void _place(RenderBox child, double x, double y) =>
      (child.parentData! as BoxParentData).offset = Offset(x, y);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      final offset = (child.parentData! as BoxParentData).offset;
      final hit = result.addWithPaintOffset(
        offset: offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}
