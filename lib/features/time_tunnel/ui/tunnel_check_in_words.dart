import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/speech/ui/widgets/recording_playback.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_quote_player.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/spoken_passage.dart';
import 'package:material_ui/material_ui.dart';

/// What a check-in says once it is opened: the best moment, to be heard in
/// the owner's own voice, the short summary, and all of their own words. The
/// moment can be swapped for another passage, or taken away; the recording
/// stays as it is.
class TunnelCheckInWords extends StatefulWidget {
  const new({required this.moment, required this.onHighlight, super.key});

  final TunnelMoment moment;

  /// Saves another best moment and answers whether it was saved.
  final Future<bool> Function(AudioHighlight highlight) onHighlight;

  @override
  State<TunnelCheckInWords> createState() => _TunnelCheckInWordsState();
}

class _TunnelCheckInWordsState extends State<TunnelCheckInWords> {
  late AudioHighlight? _highlight =
      widget.moment.checkIn!.recording?.data.highlight;
  bool _choosing = false;
  bool _unfolded = false;
  bool _saving = false;

  TunnelCheckIn get _checkIn => widget.moment.checkIn!;

  Future<void> _choose(AudioHighlight highlight) async {
    if (_saving) return;
    _saving = true;
    final before = _highlight;
    setState(() {
      _highlight = highlight;
      _choosing = false;
    });
    final saved = await widget.onHighlight(highlight);
    _saving = false;
    if (!saved && mounted) setState(() => _highlight = before);
  }

  @override
  Widget build(BuildContext context) {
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
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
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
                  onPressed: () => setState(() => _choosing = true),
                ),
                if (quote != null)
                  DesignSystemButton(
                    key: const ValueKey('timeTunnelRemoveQuote'),
                    label: messages.timeTunnelRemoveQuote,
                    variant: DesignSystemButtonVariant.tertiary,
                    size: DesignSystemButtonSize.dense,
                    alignsLabelToLeadingEdge: true,
                    onPressed: () => _choose(
                      const AudioHighlight(source: AudioHighlightSource.user),
                    ),
                  ),
              ],
            ),
        ],
      ],
    );
  }
}
