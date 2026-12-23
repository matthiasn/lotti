import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/audio_player_state.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/audio_player_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/audio_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

/// How long the voice takes to come up at the start of a passage and to go
/// at its end, so it does not begin or end in a click.
const Duration tunnelQuoteFade = Duration(milliseconds: 350);

/// How far a passage from [start] to [end] has played at [position].
double tunnelQuoteProgress(Duration position, Duration start, Duration end) {
  final length = (end - start).inMilliseconds;
  if (length <= 0) return 0;
  return ((position - start).inMilliseconds / length).clamp(0.0, 1.0);
}

/// The volume at [position], 0 to 100: short fades at both ends.
double tunnelQuoteVolume(Duration position, Duration start, Duration end) {
  final near = math.min(
    (position - start).inMilliseconds,
    (end - position).inMilliseconds,
  );
  return 100 * (near / tunnelQuoteFade.inMilliseconds).clamp(0.0, 1.0);
}

/// Plays the best moment of [recording] in the owner's own voice, with a ring
/// that shows how far it is. It has a player of its own, because the app's
/// plays whole recordings only; it stops with the card it sits on.
class TunnelQuotePlayer extends ConsumerStatefulWidget {
  const new({required this.recording, required this.highlight, super.key});

  final JournalAudio recording;

  /// A passage with times.
  final AudioHighlight highlight;

  /// Whether [highlight] says where in the recording it is.
  static bool canPlay(AudioHighlight? highlight) =>
      highlight?.quote != null &&
      highlight?.startMilliseconds != null &&
      highlight?.endMilliseconds != null;

  @override
  ConsumerState<TunnelQuotePlayer> createState() => _TunnelQuotePlayerState();
}

class _TunnelQuotePlayerState extends ConsumerState<TunnelQuotePlayer> {
  Player? _player;
  final List<StreamSubscription<Object>> _subscriptions = [];
  double _progress = 0;

  Duration get _start =>
      Duration(milliseconds: widget.highlight.startMilliseconds!);
  Duration get _end =>
      Duration(milliseconds: widget.highlight.endMilliseconds!);

  @override
  void didUpdateWidget(TunnelQuotePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.highlight != widget.highlight) _release();
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  void _release() {
    final player = _player;
    _player = null;
    _progress = 0;
    for (final subscription in _subscriptions) {
      subscription.cancel().ignore();
    }
    _subscriptions.clear();
    player?.dispose().ignore();
  }

  Future<void> _toggle() async {
    if (_player != null) {
      setState(_release);
      return;
    }
    final player = ref.read(playerFactoryProvider)();
    // Read now: the card may have closed by the time something fails.
    final logging = ref.read(loggingServiceProvider);
    setState(() => _player = player);
    try {
      if (ref.read(audioPlayerControllerProvider).status ==
          AudioPlayerStatus.playing) {
        await ref.read(audioPlayerControllerProvider.notifier).pause();
      }
      final path = await AudioUtils.getFullAudioPath(widget.recording);
      // Tapped again, or the card closed, while it was getting ready.
      if (_player != player) return;
      _subscriptions
        ..add(player.stream.position.listen(_onPosition))
        ..add(
          player.stream.completed.listen((done) {
            if (done && mounted && _player == player) setState(_release);
          }),
        );
      await player.setVolume(0);
      if (_player != player) return;
      await player.open(Media(path, start: _start, end: _end));
    } on Object catch (error, stackTrace) {
      logging.captureException(
        error,
        domain: 'TIME_TUNNEL',
        subDomain: 'playQuote',
        stackTrace: stackTrace,
      );
      if (mounted && _player == player) setState(_release);
    }
  }

  void _onPosition(Duration position) {
    final player = _player;
    if (!mounted || player == null) return;
    // A missed step of a fade is not worth stopping for.
    player.setVolume(tunnelQuoteVolume(position, _start, _end)).ignore();
    setState(() => _progress = tunnelQuoteProgress(position, _start, _end));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final playing = _player != null;
    // The whole recording, played from the same card, takes over.
    ref.listen(audioPlayerControllerProvider.select((it) => it.status), (
      _,
      status,
    ) {
      if (status == AudioPlayerStatus.playing && _player != null) {
        setState(_release);
      }
    });
    return SizedBox.square(
      dimension: tokens.spacing.step9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: _progress,
            strokeWidth: tokens.spacing.step1,
            color: TunnelSceneHues.warm,
            backgroundColor: TunnelSceneHues.warm.withValues(alpha: 0.25),
          ),
          IconButton(
            key: const ValueKey('timeTunnelPlayQuote'),
            icon: Icon(playing ? LottiIcons.pause : LottiIcons.play),
            color: tokens.colors.text.highEmphasis,
            tooltip: playing
                ? context.messages.audioPlayerPause
                : context.messages.audioPlayerPlay,
            onPressed: _toggle,
          ),
        ],
      ),
    );
  }
}
