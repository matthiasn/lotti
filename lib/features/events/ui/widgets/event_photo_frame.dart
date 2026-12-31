import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/ds_segmented_toggle.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/events/logic/photo_window.dart';
import 'package:lotti/features/events/service/event_share_exporter.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// What the user framed: only that is seen from now on, or that as well. Without
/// a `window` it is all of the photo again.
typedef EventPhotoFramed = ({bool isCrop, Rect? window});

/// Lets the user draw what is to be seen of a photo. Lotti does not look for it.
class EventPhotoFrame extends StatefulWidget {
  const new({
    required this.path,
    required this.read,
    this.title,
    this.isCrop = false,
    this.canSwitch = false,
    this.canUnframe = true,
    this.crop,
    this.detail,
    super.key,
  });

  final String path;
  final EventPhotoReader read;

  /// What the user said they want to see.
  final String? title;
  final bool isCrop;

  /// Whether the user can choose between zooming in and cropping.
  final bool canSwitch;

  /// Whether there is a way back to the whole photo.
  final bool canUnframe;

  /// The frames there are.
  final Rect? crop;
  final Rect? detail;

  static Future<EventPhotoFramed?> show(
    BuildContext context,
    EventPhotoFrame frame,
  ) => Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(fullscreenDialog: true, builder: (_) => frame),
  );

  @override
  State<EventPhotoFrame> createState() => _EventPhotoFrameState();
}

class _EventPhotoFrameState extends State<EventPhotoFrame> {
  /// As much of the photo as it takes for its smallest window to be sharp.
  static const _longest = 3600;

  ui.Image? _photo;
  bool _hasFailed = false;

  late bool _isCrop = widget.isCrop;
  late Rect _window = _first;

  /// Whether it would have to be closer than the photo is sharp.
  bool _isBlurred = false;

  Rect? get _before => _isCrop ? widget.crop : widget.detail;

  /// What there is of the photo: only what is not cut off can be zoomed into.
  Rect get _bounds => _isCrop ? wholePhoto : widget.crop ?? wholePhoto;
  Rect get _first =>
      _before ??
      Rect.fromCenter(
        center: _bounds.center,
        width: _bounds.width / 2,
        height: _bounds.height / 2,
      );

  @override
  void initState() {
    super.initState();
    _read().ignore();
  }

  Future<void> _read() async {
    final photo = await widget.read(widget.path, _longest);
    if (!mounted) return photo?.dispose();
    setState(() {
      _photo = photo;
      _hasFailed = photo == null;
      if (photo != null) _set(_window);
      _isBlurred = false;
    });
  }

  @override
  void dispose() {
    _photo?.dispose();
    super.dispose();
  }

  Size get _pixels => Size(_photo!.width.toDouble(), _photo!.height.toDouble());

  /// With a [corner] held, the one across stays where it is.
  void _set(Rect window, {Offset corner = Offset.zero}) {
    var sharp = clampedWindow(window, bounds: _bounds, pixels: _pixels);
    if (corner != Offset.zero) {
      final Size(:width, :height) = sharp.size;
      sharp = movedInto(
        Rect.fromLTWH(
          corner.dx > 0 ? window.left : window.right - width,
          corner.dy > 0 ? window.top : window.bottom - height,
          width,
          height,
        ),
        _bounds,
      );
    }
    _isBlurred =
        sharp.width > clampedWindow(window, bounds: _bounds).width + 1e-9;
    _window = sharp;
  }

  void _scale(double by) => setState(
    () => _set(
      Rect.fromCenter(
        center: _window.center,
        width: _window.width * by,
        height: _window.height * by,
      ),
    ),
  );

  void _stretch(double x, double y) => setState(
    () => _set(
      Rect.fromLTWH(
        _window.left,
        _window.top,
        _window.width + x,
        _window.height + y,
      ),
    ),
  );

  void _move(double x, double y) =>
      setState(() => _set(_window.translate(x, y)));

  void _use() => Navigator.of(
    context,
  ).pop<EventPhotoFramed>((isCrop: _isCrop, window: _window));

  /// Arrows move the frame, with shift they change its shape, and plus and minus
  /// its size.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _photo == null) return KeyEventResult.ignored;
    const step = 0.02;
    final go = HardwareKeyboard.instance.isShiftPressed ? _stretch : _move;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        go(-step, 0);
      case LogicalKeyboardKey.arrowRight:
        go(step, 0);
      case LogicalKeyboardKey.arrowUp:
        go(0, -step);
      case LogicalKeyboardKey.arrowDown:
        go(0, step);
      case LogicalKeyboardKey.add ||
          LogicalKeyboardKey.equal ||
          LogicalKeyboardKey.numpadAdd:
        _scale(1.1);
      case LogicalKeyboardKey.minus || LogicalKeyboardKey.numpadSubtract:
        _scale(1 / 1.1);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter:
        _use();
      case LogicalKeyboardKey.escape:
        Navigator.of(context).pop();
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Rect _from = Rect.zero;
  Offset _start = Offset.zero;

  /// The corner that is held, from -1 to 1. Zero when it is the whole frame.
  Offset _corner = Offset.zero;

  void _begin(ScaleStartDetails details, Rect frame) {
    _from = _window;
    _start = details.localFocalPoint;
    _corner = Offset.zero;
    if (details.pointerCount > 1) return;
    // How far off a corner still is on it.
    final reach = context.designTokens.spacing.step7;
    for (final (at, corner) in [
      (frame.topLeft, const Offset(-1, -1)),
      (frame.topRight, const Offset(1, -1)),
      (frame.bottomLeft, const Offset(-1, 1)),
      (frame.bottomRight, const Offset(1, 1)),
    ]) {
      if ((at - _start).distance <= reach) _corner = corner;
    }
  }

  void _follow(ScaleUpdateDetails details, Size shown) {
    final by = details.localFocalPoint - _start;
    final x = by.dx / shown.width * _bounds.width;
    final y = by.dy / shown.height * _bounds.height;
    setState(() {
      if (_corner == Offset.zero) {
        return _set(
          Rect.fromCenter(
            center: _from.center.translate(x, y),
            width: _from.width * details.scale,
            height: _from.height * details.scale,
          ),
        );
      }
      const least = leastPhotoWindow;
      final Rect(:left, :top, :right, :bottom) = _from;
      final all = _bounds;
      // A crop can be as small as a window may be, or by rounding a little less.
      final drawn = Rect.fromLTRB(
        _corner.dx < 0
            ? (left + x).clamp(all.left, math.max(all.left, right - least))
            : left,
        _corner.dy < 0
            ? (top + y).clamp(all.top, math.max(all.top, bottom - least))
            : top,
        _corner.dx > 0
            ? (right + x).clamp(math.min(left + least, all.right), all.right)
            : right,
        _corner.dy > 0
            ? (bottom + y).clamp(math.min(top + least, all.bottom), all.bottom)
            : bottom,
      );
      _set(drawn, corner: _corner);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return Scaffold(
      backgroundColor: tokens.colors.background.level01,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacing.step5,
                tokens.spacing.step3,
                tokens.spacing.step3,
                tokens.spacing.step3,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ModalUtils.modalTitle(
                      context,
                      widget.title ?? messages.eventShareFrameTitle,
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    icon: const Icon(LottiIcons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            if (widget.canSwitch)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DsSegmentedToggle<bool>(
                    touch: true,
                    segments: [
                      DsSegment(false, messages.eventShareZoomIn),
                      DsSegment(true, messages.eventShareCrop),
                    ],
                    selected: _isCrop,
                    onChanged: (isCrop) => setState(() {
                      _isCrop = isCrop;
                      _window = _first;
                      if (_photo != null) _set(_window);
                      _isBlurred = false;
                    }),
                  ),
                ),
              ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(tokens.spacing.step5),
                child: Center(child: _framed(context)),
              ),
            ),
            // It has its place before it is needed, for the photo not to jump.
            Visibility.maintain(
              visible: _isBlurred,
              child: Semantics(
                liveRegion: true,
                child: Text(
                  messages.eventShareFrameBlurred,
                  textAlign: TextAlign.center,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(tokens.spacing.step5),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: tokens.spacing.step3,
                runSpacing: tokens.spacing.step3,
                children: [
                  if (widget.canUnframe && _before != null)
                    DesignSystemButton(
                      label: messages.eventShareWholePhoto,
                      size: DesignSystemButtonSize.large,
                      variant: DesignSystemButtonVariant.tertiary,
                      onPressed: () =>
                          Navigator.of(context).pop<EventPhotoFramed>((
                            isCrop: _isCrop,
                            window: null,
                          )),
                    ),
                  DesignSystemButton(
                    label: messages.doneButton,
                    size: DesignSystemButtonSize.large,
                    onPressed: _photo == null ? null : _use,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _framed(BuildContext context) {
    final photo = _photo;
    if (photo == null) {
      return _hasFailed
          ? const Icon(LottiIcons.imageBroken)
          : const DesignSystemSpinner();
    }
    final messages = context.messages;
    String share(double by) =>
        '${(math.min(_window.width * by, _bounds.width) * 100).round()} %';
    return AspectRatio(
      aspectRatio: _pixels.aspectRatio * _bounds.width / _bounds.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final shown = constraints.biggest;
          final frame = Rect.fromLTWH(
            (_window.left - _bounds.left) / _bounds.width * shown.width,
            (_window.top - _bounds.top) / _bounds.height * shown.height,
            _window.width / _bounds.width * shown.width,
            _window.height / _bounds.height * shown.height,
          );
          return Focus(
            autofocus: true,
            onKeyEvent: _onKey,
            child: Semantics(
              image: true,
              slider: true,
              label: widget.title ?? messages.eventShareFrameTitle,
              value: share(1),
              increasedValue: share(1.1),
              decreasedValue: share(1 / 1.1),
              onIncrease: () => _scale(1.1),
              onDecrease: () => _scale(1 / 1.1),
              // The way the finger goes.
              onScrollLeft: () => _move(-0.05, 0),
              onScrollRight: () => _move(0.05, 0),
              onScrollUp: () => _move(0, -0.05),
              onScrollDown: () => _move(0, 0.05),
              child: GestureDetector(
                excludeFromSemantics: true,
                behavior: HitTestBehavior.opaque,
                onScaleStart: (details) => _begin(details, frame),
                onScaleUpdate: (details) => _follow(details, shown),
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _FramePainter(
                    spacing: context.designTokens.spacing,
                    photo: photo,
                    part: _bounds,
                    frame: frame,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  const new({
    required this.photo,
    required this.part,
    required this.frame,
    required this.spacing,
  });

  final ui.Image photo;
  final Rect part;
  final Rect frame;

  final DsSpacing spacing;

  static const double _line = BorderWidths.emphasis;
  double get _handle => spacing.step2;
  double get _arm => spacing.step6;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas
      ..drawImageRect(
        photo,
        Rect.fromLTRB(
          part.left * photo.width,
          part.top * photo.height,
          part.right * photo.width,
          part.bottom * photo.height,
        ),
        all,
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(all)
          ..addRect(frame),
        Paint()..color = PhotoScrim.color.withValues(alpha: 0.6),
      )
      ..drawRect(frame.deflate(_line / 2), _stroke(_line));
    // The corners can be held.
    final inner = frame.deflate(_handle / 2);
    for (final (at, x, y) in [
      (inner.topLeft, 1.0, 1.0),
      (inner.topRight, -1.0, 1.0),
      (inner.bottomLeft, 1.0, -1.0),
      (inner.bottomRight, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(at.dx + x * _arm, at.dy)
          ..lineTo(at.dx, at.dy)
          ..lineTo(at.dx, at.dy + y * _arm),
        _stroke(_handle),
      );
    }
  }

  static Paint _stroke(double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = PhotoNeutralGlass.glyph;

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.frame != frame || old.photo != photo || old.part != part;
}
