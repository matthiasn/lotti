import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/model/read_along_passage.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// [passage] to read along with the voice speaking it under [sourceId]: the
/// sentence being spoken stands out, the ones already spoken step back, and
/// the view keeps the current sentence in sight as the reading moves on.
///
/// Once the reader scrolls away, it stops following and offers "Follow
/// along" to scroll back; tapping a sentence does not move the voice.
///
/// It knows the sentence from the voice's playhead and the mouth track
/// ([spokenTrackProvider]): when the clip's character at a sentence's first
/// offset is spoken. Only a clip of the same words is followed, so another
/// reading under the same source never lights a sentence it does not say.
class ReadAlongView extends ConsumerStatefulWidget {
  const new({
    required this.sourceId,
    required this.passage,
    this.padding = EdgeInsets.zero,
    this.controller,
    super.key,
  });

  final String sourceId;
  final ReadAlongPassage passage;
  final EdgeInsets padding;

  /// The scroll position, for a host that reacts to it (folds a header).
  final ScrollController? controller;

  @override
  ConsumerState<ReadAlongView> createState() => _ReadAlongViewState();
}

class _ReadAlongViewState extends ConsumerState<ReadAlongView> {
  bool _following = true;
  int _shownSentence = -1;

  /// Each block's text, to find a sentence's line in.
  late List<GlobalKey> _textKeys = _keys();

  List<GlobalKey> _keys() => [
    for (final _ in widget.passage.blocks) GlobalKey(),
  ];

  @override
  void didUpdateWidget(ReadAlongView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.passage.text != widget.passage.text) {
      _textKeys = _keys();
      _shownSentence = -1;
    }
  }

  int _sentence() {
    final playback = ref.watch(ttsPlaybackControllerProvider);
    final clip = playback.clip;
    final speaking =
        playback.sourceId == widget.sourceId &&
        (playback.status == TtsPlaybackStatus.playing ||
            playback.status == TtsPlaybackStatus.paused);
    if (!speaking || clip == null || clip.text != widget.passage.text) {
      return -1;
    }
    final track = ref.watch(spokenTrackProvider(clip)).value;
    if (track == null) return -1;
    return widget.passage.sentenceAt(playback.position, track.timeOf);
  }

  int _blockOf(int sentence) {
    final start = widget.passage.sentences[sentence].start;
    return widget.passage.blocks.lastIndexWhere((b) => b.start <= start);
  }

  /// Scrolls the line [sentence] starts on to the reader's eye line — the
  /// line, not its block, so a block taller than the pane is followed too.
  void _show(int sentence) {
    final block = _blockOf(sentence);
    final target = _textKeys[block].currentContext;
    final paragraph = target?.findRenderObject();
    final position = target == null
        ? null
        : Scrollable.maybeOf(target)?.position;
    if (paragraph is! RenderParagraph || position == null) return;
    final at =
        widget.passage.sentences[sentence].start -
        widget.passage.blocks[block].start;
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: at, extentOffset: at + 1),
    );
    final offset = RenderAbstractViewport.of(paragraph)
        .getOffsetToReveal(
          paragraph,
          0.3,
          rect: boxes.isEmpty ? null : boxes.first.toRect(),
        )
        .offset
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      position.jumpTo(offset);
    } else {
      position.animateTo(
        offset,
        duration: MotionDurations.medium2,
        curve: MotionCurves.standard,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final sentence = _sentence();
    if (sentence >= 0 && sentence != _shownSentence && _following) {
      _shownSentence = sentence;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _show(sentence);
      });
    }
    final passage = widget.passage;
    return Stack(
      children: [
        NotificationListener<UserScrollNotification>(
          onNotification: (n) {
            if (n.direction != ScrollDirection.idle && _following) {
              setState(() => _following = false);
            }
            return false;
          },
          child: SingleChildScrollView(
            controller: widget.controller,
            padding: widget.padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: tokens.spacing.step3,
              children: [
                for (var i = 0; i < passage.blocks.length; i++)
                  _Block(
                    textKey: _textKeys[i],
                    passage: passage,
                    block: passage.blocks[i],
                    current: sentence,
                  ),
              ],
            ),
          ),
        ),
        if (!_following && sentence >= 0)
          Positioned(
            left: 0,
            right: 0,
            bottom: tokens.spacing.step3,
            child: Center(
              child: DesignSystemButton(
                key: const ValueKey('readAlongFollow'),
                variant: DesignSystemButtonVariant.secondary,
                leadingIcon: LottiIcons.arrowDown,
                label: context.messages.readAloudFollow,
                onPressed: () {
                  setState(() => _following = true);
                  _show(sentence);
                },
              ),
            ),
          ),
      ],
    );
  }
}

/// One line of the passage, its sentences told apart by whether the voice
/// has spoken them ([current] is the one it is on, -1 for none yet).
class _Block extends StatelessWidget {
  const new({
    required this.passage,
    required this.block,
    required this.current,
    required this.textKey,
  });

  final ReadAlongPassage passage;
  final ReadAlongBlock block;
  final int current;
  final GlobalKey textKey;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final text = tokens.colors.text;
    final styles = tokens.typography.styles;
    final base = switch (block.kind) {
      ReadAlongBlockKind.heading => styles.subtitle.subtitle1,
      _ => styles.body.bodyLarge,
    }.copyWith(color: text.highEmphasis);
    final spans = <TextSpan>[];
    var at = block.start;
    for (var i = 0; i < passage.sentences.length; i++) {
      final s = passage.sentences[i];
      if (s.start < block.start || s.start >= block.end) continue;
      if (s.start > at) {
        spans.add(TextSpan(text: passage.text.substring(at, s.start)));
      }
      spans.add(
        TextSpan(
          text: passage.text.substring(s.start, s.end),
          style: i == current
              ? base.copyWith(backgroundColor: tokens.colors.aiCard.accentSoft)
              : i < current
              ? base.copyWith(color: text.mediumEmphasis)
              : null,
        ),
      );
      at = s.end;
    }
    final line = passage.text.substring(block.start, block.end);
    final bullet =
        block.kind == ReadAlongBlockKind.item && !RegExp(r'^\d').hasMatch(line);
    final body = Text.rich(
      key: textKey,
      TextSpan(style: base, children: spans),
    );
    if (!bullet) return body;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.spacing.step2,
      children: [
        Text('•', style: base),
        Expanded(child: body),
      ],
    );
  }
}
