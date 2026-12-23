import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/speech/ui/widgets/recording_playback.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_quote_player.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/spoken_passage.dart';
import 'package:material_ui/material_ui.dart';

/// What a check-in says once it is opened: the best moment, to be heard in
/// the owner's own voice, the short summary, and all of their own words. The
/// moment can be swapped for another passage, or taken away; the recording
/// stays as it is.
class TunnelCheckInWords extends ConsumerStatefulWidget {
  const new({required this.moment, required this.onHighlight, super.key});

  final TunnelMoment moment;

  /// Saves another best moment and answers whether it was saved.
  final Future<bool> Function(AudioHighlight highlight) onHighlight;

  @override
  ConsumerState<TunnelCheckInWords> createState() => _TunnelCheckInWordsState();
}

class _TunnelCheckInWordsState extends ConsumerState<TunnelCheckInWords> {
  /// The best moment that is stored, which a failed save goes back to.
  late AudioHighlight? _stored =
      widget.moment.checkIn!.recording?.data.highlight;

  /// The one that is shown.
  late AudioHighlight? _highlight = _stored;
  bool _choosing = false;
  bool _unfolded = false;
  bool _saving = false;

  TunnelCheckIn get _checkIn => widget.moment.checkIn!;

  Future<void> _choose(AudioHighlight highlight) async {
    setState(() {
      _saving = true;
      _highlight = highlight;
      _choosing = false;
    });
    final saved = await widget.onHighlight(highlight);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (saved) _stored = highlight;
      _highlight = _stored;
    });
  }

  /// The best moment as the year has it.
  AudioHighlight? _highlightIn(AsyncValue<TunnelYear> year) => year
      .value
      ?.moments
      .firstWhereOrNull((moment) => moment.id == widget.moment.id)
      ?.checkIn
      ?.recording
      ?.data
      .highlight;

  @override
  Widget build(BuildContext context) {
    // One saved from before this card was opened lands here.
    ref.listen(tunnelYearControllerProvider.select(_highlightIn), (_, next) {
      if (next == null) return;
      _stored = next;
      if (!_saving) setState(() => _highlight = next);
    });
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final messages = context.messages;
    final recording = _checkIn.recording;
    final ownWords = _checkIn.ownWords;
    final spoken = recording?.entryText?.plainText.trim() ?? '';
    final quote = _highlight?.quote;
    final summary = _checkIn.summary;
    final gap = SizedBox(height: tokens.spacing.step4);
    final body = styles.body.bodyMedium.copyWith(
      color: tokens.colors.text.highEmphasis,
    );
    if (_choosing && recording != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(messages.timeTunnelChooseQuoteHint, style: body),
          gap,
          for (final sentence in spokenSentences(spoken))
            InkWell(
              onTap: () {
                final chosen = spokenHighlight(
                  recording,
                  quote: sentence,
                  source: AudioHighlightSource.user,
                );
                if (chosen != null) _choose(chosen);
              },
              borderRadius: BorderRadius.circular(tokens.radii.s),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
                child: Text(
                  sentence,
                  style: body.copyWith(
                    fontStyle: FontStyle.italic,
                    color: sentence == quote ? TunnelSceneHues.warm : null,
                  ),
                ),
              ),
            ),
          gap,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: DesignSystemButton(
              label: messages.cancelButton,
              variant: DesignSystemButtonVariant.tertiary,
              alignsLabelToLeadingEdge: true,
              onPressed: () => setState(() => _choosing = false),
            ),
          ),
        ],
      );
    }
    // What leads, and what of the rest it does not say already.
    final lead = quote ?? summary ?? (ownWords == null ? _checkIn.name : null);
    final showsSummary = quote != null && summary != null;
    final showsWords = ownWords != null && ownWords != lead;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lead != null)
          Row(
            children: [
              if (recording != null &&
                  TunnelQuotePlayer.canPlay(_highlight)) ...[
                TunnelQuotePlayer(recording: recording, highlight: _highlight!),
                SizedBox(width: tokens.spacing.step4),
              ],
              Expanded(
                child: Text(
                  quote == null ? lead : '“$quote”',
                  style: styles.subtitle.subtitle1.copyWith(
                    color: tokens.colors.text.highEmphasis,
                    fontStyle: quote == null ? null : FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        if (showsSummary) ...[gap, Text(summary, style: body)],
        if (showsWords) ...[
          if (lead != null) ...[
            gap,
            Text(
              messages.timeTunnelOwnWords,
              style: styles.others.caption.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
            SizedBox(height: tokens.spacing.step1),
          ],
          // A long one unfolds on a tap.
          Semantics(
            button: !_unfolded,
            child: InkWell(
              borderRadius: BorderRadius.circular(tokens.radii.s),
              onTap: () => setState(() => _unfolded = !_unfolded),
              child: Text(
                ownWords,
                maxLines: _unfolded ? null : 5,
                overflow: _unfolded ? null : TextOverflow.ellipsis,
                style: lead == null
                    ? body
                    : styles.body.bodySmall.copyWith(
                        color: tokens.colors.text.mediumEmphasis,
                      ),
              ),
            ),
          ),
        ],
        if (recording != null) ...[
          gap,
          RecordingPlayback(
            recording,
            label: messages.timeTunnelPlayRecording,
          ),
          if (spoken.isNotEmpty)
            Wrap(
              spacing: tokens.spacing.step4,
              children: [
                DesignSystemButton(
                  key: const ValueKey('timeTunnelChooseQuote'),
                  label: messages.timeTunnelChooseQuote,
                  variant: DesignSystemButtonVariant.tertiary,
                  size: DesignSystemButtonSize.dense,
                  alignsLabelToLeadingEdge: true,
                  onPressed: _saving
                      ? null
                      : () => setState(() => _choosing = true),
                ),
                if (quote != null)
                  DesignSystemButton(
                    key: const ValueKey('timeTunnelRemoveQuote'),
                    label: messages.timeTunnelRemoveQuote,
                    variant: DesignSystemButtonVariant.tertiary,
                    size: DesignSystemButtonSize.dense,
                    alignsLabelToLeadingEdge: true,
                    onPressed: _saving
                        ? null
                        : () => _choose(
                            const AudioHighlight(
                              source: AudioHighlightSource.user,
                            ),
                          ),
                  ),
              ],
            ),
        ],
      ],
    );
  }
}
