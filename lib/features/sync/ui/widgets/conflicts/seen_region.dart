import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/rendering.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Reports once its child has been on screen in full: its first and its last
/// line, at the same time or, for one taller than the screen, one after the
/// other. Lives in the scroll view it is measured against.
class SeenRegion extends StatefulWidget {
  const new({
    required this.isSeen,
    required this.onSeen,
    required this.child,
    super.key,
  });

  /// Whether it has been reported. Turned back to false, it has to be on
  /// screen once more.
  final bool isSeen;
  final VoidCallback onSeen;
  final Widget child;

  @override
  State<SeenRegion> createState() => SeenRegionState();
}

class SeenRegionState extends State<SeenRegion> {
  ScrollPosition? _position;
  bool _topSeen = false;
  bool _bottomSeen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    _position = Scrollable.of(context).position..addListener(_check);
  }

  @override
  void didUpdateWidget(SeenRegion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isSeen && !widget.isSeen) _topSeen = _bottomSeen = false;
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  /// Where the region stands in the scroll view, in the view's own offsets.
  ({double top, double bottom})? _extent(ScrollPosition position) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !position.hasViewportDimension) {
      return null;
    }
    final top = RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
    return (top: top, bottom: top + box.size.height);
  }

  void _check() {
    final position = _position;
    if (widget.isSeen || position == null) return;
    final extent = _extent(position);
    if (extent == null) return;
    // Half a pixel of slack: offsets are not whole.
    final start = position.pixels - 0.5;
    final end = position.pixels + position.viewportDimension + 0.5;
    _topSeen |= extent.top >= start && extent.top <= end;
    _bottomSeen |= extent.bottom >= start && extent.bottom <= end;
    if (_topSeen && _bottomSeen) widget.onSeen();
  }

  /// Scrolls to the region, or on through one taller than the screen.
  void show() {
    final position = _position;
    final extent = position == null ? null : _extent(position);
    if (position == null || extent == null) return;
    final height = position.viewportDimension;
    final target = _topSeen
        ? math.min(position.pixels + height, extent.bottom - height)
        : extent.top;
    final offset = target.clamp(0.0, position.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      position.jumpTo(offset);
    } else {
      position.animateTo(
        offset,
        duration: MotionDurations.medium2,
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Its place is known once this frame is laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _check();
    });
    return widget.child;
  }
}

/// The [SeenRegion]s of a page, by the [T]s each one shows, so that the page
/// can scroll to the one that shows a given [T].
class SeenRegions<T> {
  final _keys = <({Set<T> fields, GlobalKey<SeenRegionState> key})>[];

  /// [child] as the region that shows [fields].
  Widget region({
    required Set<T> fields,
    required bool isSeen,
    required void Function(Set<T> fields) onSeen,
    required Widget child,
  }) {
    var entry = _keys.firstWhereOrNull(
      (entry) => setEquals(entry.fields, fields),
    );
    if (entry == null) {
      entry = (fields: fields, key: GlobalKey<SeenRegionState>());
      _keys.add(entry);
    }
    return SeenRegion(
      key: entry.key,
      isSeen: isSeen,
      onSeen: () => onSeen(fields),
      child: child,
    );
  }

  /// Scrolls to the region that shows [field].
  void show(T field) => _keys
      .where((entry) => entry.fields.contains(field))
      .map((entry) => entry.key.currentState)
      .nonNulls
      .firstOrNull
      ?.show();
}
