import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/photo_chrome_tokens.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/service/event_story_video.dart';
import 'package:lotti/features/journal/ui/widgets/entry_image_widget.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/video/slide_video.dart';
import 'package:material_ui/material_ui.dart';

/// Plays a story over the whole screen before its video is made: of the same
/// pictures, moved in the same way.
class EventStoryView extends StatefulWidget {
  const new({
    required this.slides,
    required this.first,
    required this.draw,
    required this.painterOf,
    super.key,
  });

  final List<EventSummaryPage> slides;

  /// The slide it starts with.
  final int first;
  final EventPageDrawer draw;

  /// Paints a moment of the way over a map or into a photo, for which there is
  /// no time to draw it before.
  final CustomPainter Function(EventSummaryPage page) painterOf;

  @override
  State<EventStoryView> createState() => _EventStoryViewState();
}

typedef _Layers = ({ui.Image back, ui.Image? words});

class _EventStoryViewState extends State<EventStoryView>
    with SingleTickerProviderStateMixin {
  late final List<int> _frames = widget.slides.map(storyFrames).toList();

  /// The frame each slide begins to come in at.
  late final List<int> _starts = () {
    var at = 0;
    return [
      for (final frames in _frames)
        (at += frames - videoFade) - frames + videoFade,
    ];
  }();
  late final AnimationController _time = AnimationController(
    vsync: this,
    duration: storyLength(widget.slides),
    // Who wants no movement and still plays it wants it at its own speed.
    animationBehavior: AnimationBehavior.preserve,
  );
  final Map<int, _Layers> _drawn = {};
  final Set<int> _asked = {};
  final Set<int> _failed = {};
  bool _isPlaying = false;

  int get _frame => (_time.value * (videoLength(_frames) - 1)).round();

  int _slideAt(int frame) {
    var slide = 0;
    while (slide + 1 < _starts.length &&
        frame >= _starts[slide + 1] + videoFade) {
      slide++;
    }
    return slide;
  }

  /// For how many frames [slide] goes over into the next, or less than none.
  int _fadeOf(int slide) =>
      _frame - (_starts[slide] + _frames[slide] - videoFade);

  /// Whether what is seen now, and what it goes over into, is drawn.
  bool get _isReady {
    final slide = _slideAt(_frame);
    return _drawn.containsKey(slide) &&
        (slide + 1 == _frames.length ||
            _fadeOf(slide) < 0 ||
            _drawn.containsKey(slide + 1));
  }

  @override
  void initState() {
    super.initState();
    _seek(widget.first);
    _time
      ..addListener(_follow)
      ..addStatusListener((status) {
        if (status.isCompleted) setState(() => _isPlaying = false);
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Who wants no movement starts it.
    if (_asked.isEmpty) {
      _isPlaying = !MediaQuery.disableAnimationsOf(context);
      _follow();
    }
  }

  @override
  void dispose() {
    _time.dispose();
    _drawn.values.forEach(_forget);
    super.dispose();
  }

  void _forget(_Layers layers) {
    layers.back.dispose();
    layers.words?.dispose();
  }

  void _seek(int slide) {
    // Where it is all there is to see.
    final frame = slide == 0 ? 0 : _starts[slide] + videoFade;
    _time.value = frame / (videoLength(_frames) - 1);
  }

  /// Draws what comes next, forgets what is over, and waits if it has to.
  void _follow() {
    final slide = _slideAt(_frame);
    bool isOver(int i) => i < slide || i > slide + 1;
    for (var i = slide; i < _frames.length && !isOver(i); i++) {
      // It shows itself what goes wrong.
      if (_asked.add(i)) _draw(i).ignore();
    }
    for (final i in _drawn.keys.toList()) {
      if (!isOver(i)) continue;
      _forget(_drawn.remove(i)!);
      _asked.remove(i);
    }
    _again(_failed.where(isOver).toSet());
    if (_isPlaying && _isReady) {
      if (!_time.isAnimating) _time.forward();
    } else if (_time.isAnimating) {
      _time.stop();
      setState(() {});
    }
    if (_isPlaying && !_isReady && _failed.isNotEmpty) {
      setState(() => _isPlaying = false);
    }
  }

  /// Lets [slides] that could not be drawn be tried once more.
  void _again(Set<int> slides) {
    _asked.removeAll(slides);
    _failed.removeAll(slides);
  }

  Future<void> _draw(int slide) async {
    final page = widget.slides[slide];
    try {
      final back = await widget.draw(page.back);
      final front = page.front;
      final words = front == null ? null : await widget.draw(front);
      final layers = (back: back, words: words);
      if (!mounted || !_asked.contains(slide) || _drawn.containsKey(slide)) {
        return _forget(layers);
      }
      setState(() => _drawn[slide] = layers);
      _follow();
    } on Object {
      if (!mounted) return;
      setState(() => _failed.add(slide));
      _follow();
    }
  }

  void _toggle() {
    if (!_isPlaying && _time.isCompleted) _seek(0);
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) _again(_failed.toSet());
    });
    _follow();
  }

  void _go(int by) {
    _seek((_slideAt(_frame) + by).clamp(0, _frames.length - 1));
    // Setting the time stops it.
    _follow();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return Scaffold(
      backgroundColor: PhotoScrim.color,
      body: Stack(
        children: [
          Center(
            child: AspectRatio(
              aspectRatio: eventSlideSize.aspectRatio,
              child: AnimatedBuilder(
                animation: _time,
                builder: (context, _) {
                  final slide = _slideAt(_frame);
                  final fade = _fadeOf(slide);
                  return Semantics(
                    image: true,
                    label: messages.eventShareSlideNumber(
                      slide + 1,
                      _frames.length,
                    ),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTap: _toggle,
                      child: _failed.contains(slide)
                          ? const Icon(LottiIcons.imageBroken)
                          : _drawn.containsKey(slide)
                          ? CustomPaint(
                              size: Size.infinite,
                              painter: _StoryPainter(
                                painterOf: widget.painterOf,
                                now: _shown(slide),
                                next: fade >= 0 && _drawn.containsKey(slide + 1)
                                    ? _shown(slide + 1)
                                    : null,
                                fade: fade,
                              ),
                            )
                          : const Center(child: DesignSystemSpinner()),
                    ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.step3),
              child: Row(
                spacing: tokens.spacing.step2,
                children: [
                  ImageViewerIconButton(
                    tooltip: messages.imageViewerPreviousTooltip,
                    icon: LottiIcons.chevronLeft,
                    onPressed: () => _go(-1),
                  ),
                  ImageViewerIconButton(
                    tooltip: _isPlaying
                        ? messages.eventSharePause
                        : messages.eventSharePlay,
                    icon: _isPlaying ? LottiIcons.pause : LottiIcons.play,
                    onPressed: _toggle,
                  ),
                  ImageViewerIconButton(
                    tooltip: messages.imageViewerNextTooltip,
                    icon: LottiIcons.chevronRight,
                    onPressed: () => _go(1),
                  ),
                  const Spacer(),
                  ImageViewerIconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    icon: LottiIcons.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  _Shown _shown(int slide) {
    final layers = _drawn[slide]!;
    final page = widget.slides[slide];
    final spare = (page.spare * eventSlideScale).round();
    final frame = _frame - _starts[slide];
    final flown = storyFlightFrames(page);
    // It moves past once it is there.
    final moved = videoOffset(
      math.max(0, frame - flown),
      _frames[slide] - flown,
      spare,
    );
    return (
      layers: layers,
      offset: page.isLeftwards ? spare - moved : moved,
      flight: frame < flown ? storyFlightAt(page, frame) : null,
    );
  }
}

/// The `flight` is what is seen in place of the layers on the way over the map or
/// into the photo.
typedef _Shown = ({_Layers layers, int offset, EventSummaryPage? flight});

class _StoryPainter extends CustomPainter {
  const new({
    required this.painterOf,
    required this.now,
    required this.next,
    required this.fade,
  });

  final CustomPainter Function(EventSummaryPage page) painterOf;

  final _Shown now;
  final _Shown? next;

  /// How many frames it has been going over into the next one, less than none
  /// before.
  final int fade;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..scale(size.width / (eventSlideSize.width * eventSlideScale));
    _back(canvas, now, 1);
    final next = this.next;
    if (next == null) return _words(canvas, now, 1);
    final share = videoShare(fade);
    final (:leaving, :coming) = videoWords(share);
    _back(canvas, next, share);
    _words(canvas, now, leaving);
    _words(canvas, next, coming);
  }

  void _back(Canvas canvas, _Shown slide, double strength) {
    if (slide.flight case final flight?) {
      return _page(canvas, flight.back, strength);
    }
    canvas.drawImage(
      slide.layers.back,
      Offset(-slide.offset.toDouble(), 0),
      _paint(strength),
    );
  }

  void _words(Canvas canvas, _Shown slide, double strength) {
    if (slide.flight case final flight?) {
      return _page(canvas, flight.front, strength);
    }
    if (slide.layers.words case final words?) {
      canvas.drawImage(words, Offset.zero, _paint(strength));
    }
  }

  void _page(Canvas canvas, EventSummaryPage? page, double strength) {
    if (page == null || strength == 0) return;
    final size = eventSlideSize * eventSlideScale;
    canvas.saveLayer(Offset.zero & size, _paint(strength));
    painterOf(page).paint(canvas, size);
    canvas.restore();
  }

  static Paint _paint(double strength) => Paint()
    ..filterQuality = FilterQuality.medium
    ..color = PhotoScrim.color.withValues(alpha: strength);

  @override
  bool shouldRepaint(_StoryPainter old) => true;
}
