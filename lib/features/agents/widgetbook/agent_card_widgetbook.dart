import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_shell.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/companion/model/companion_customization.dart';
import 'package:lotti/features/companion/state/companion_customization_controller.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/engine/tts_engine.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// The shared agent card in each of its states, one use case per width.
WidgetbookFolder buildAgentsWidgetbookFolder() => WidgetbookFolder(
  name: 'Agents',
  children: [
    WidgetbookComponent(
      name: 'Agent card',
      useCases: [
        for (final (name, width) in const [
          ('Desktop', 720.0),
          ('Phone (393)', 393.0),
          ('Small phone (320)', 320.0),
        ])
          WidgetbookUseCase(
            name: name,
            builder: (context) => AgentCardStates(width: width),
          ),
      ],
    ),
  ],
);

/// Every state of [AgentCardShell], one under the other, at [width].
class AgentCardStates extends StatelessWidget {
  const new({required this.width, super.key});

  final double width;

  static const _playing = 'playing';

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final now = clock.now();
    AgentCardFreshness freshness({
      bool hasReport = true,
      bool isRunning = false,
      bool isStale = false,
      bool alwaysOffersUpdate = false,
      DateTime? nextWakeAt,
    }) => AgentCardFreshness(
      hasReport: hasReport,
      isRunning: isRunning,
      isStale: isStale,
      alwaysOffersUpdate: alwaysOffersUpdate,
      updatedAt: now.subtract(const Duration(minutes: 20)),
      nextWakeAt: nextWakeAt,
      onUpdate: () {},
      onSkip: () async => true,
    );
    final states = <(String, Widget)>[
      ('Current', _DemoCard(freshness: freshness())),
      ('Out of date', _DemoCard(freshness: freshness(isStale: true))),
      (
        'Out of date, update scheduled',
        _DemoCard(
          freshness: freshness(
            nextWakeAt: now.add(const Duration(minutes: 2)),
          ),
        ),
      ),
      ('Updating', _DemoCard(freshness: freshness(isRunning: true))),
      (
        'Reading aloud',
        _DemoCard(
          sourceId: _playing,
          freshness: freshness(isStale: true),
        ),
      ),
      (
        'With a verdict',
        _DemoCard(
          freshness: freshness(isStale: true),
          tag: AgentCardTag(
            icon: LottiIcons.warning,
            color: tokens.colors.alert.warning.ink,
            label: 'At risk',
          ),
        ),
      ),
      (
        'Freshness unknown',
        _DemoCard(freshness: freshness(alwaysOffersUpdate: true)),
      ),
      (
        'No summary yet',
        _DemoCard(hasReport: false, freshness: freshness(hasReport: false)),
      ),
      (
        'Companion off',
        _DemoCard(companion: false, freshness: freshness(isStale: true)),
      ),
    ];
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step6),
      child: Center(
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (label, card) in states) ...[
                Text(
                  label,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
                card,
                SizedBox(height: tokens.spacing.step6),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoCard extends StatefulWidget {
  const new({
    required this.freshness,
    this.sourceId = 'idle',
    this.hasReport = true,
    this.companion = true,
    this.tag,
  });

  final AgentCardFreshness freshness;
  final String sourceId;
  final bool hasReport;
  final bool companion;
  final AgentCardTag? tag;

  @override
  State<_DemoCard> createState() => _DemoCardState();
}

class _DemoCardState extends State<_DemoCard> {
  bool _expanded = false;

  static const _summary =
      'The feeder is calibrated and the penguins eat on time. One task is '
      'left: confirm the sardine cargo pods before Friday.';

  @override
  Widget build(BuildContext context) {
    final card = AgentCardShell(
      name: 'AI summary',
      voice: AgentCardVoice(
        sourceId: widget.sourceId,
        text: widget.hasReport ? _summary : '',
      ),
      freshness: widget.freshness,
      tag: widget.tag,
      onOpenDetails: () {},
      summary: widget.hasReport
          ? TldrBody(
              tldr: _summary,
              disclosureKey: ValueKey('demo-${widget.key}'),
              expanded: _expanded,
              onToggle: () => setState(() => _expanded = !_expanded),
            )
          : Text(
              'No summary yet.',
              style: agentReportBodyStyle(context),
            ),
      bands: [
        if (_expanded)
          const AgentReportDetail(
            report: '## Next\n\n- Confirm the sardine cargo pods',
          ),
      ],
    );
    // One scope a card: a flag overridden in a nested scope would reach the
    // cards outside it too.
    return ProviderScope(
      overrides: [
        configFlagProvider.overrideWith(
          (ref, flag) => Stream.value(widget.companion),
        ),
        queryChatEnabledProvider.overrideWithValue(true),
        ttsEngineProvider.overrideWithValue(const _SilentEngine()),
        ttsPlaybackControllerProvider.overrideWith(_DemoPlayback.new),
        companionCustomizationProvider.overrideWithBuild(
          (ref, notifier) => const CompanionCustomization(),
        ),
      ],
      child: card,
    );
  }
}

/// Says a voice is there; nothing in the book speaks.
class _SilentEngine implements TtsEngine {
  const new();

  @override
  bool get isSupported => true;

  @override
  Future<File> synthesizeToFile({
    required String text,
    required String voiceId,
    required String modelDirectory,
    required String language,
  }) => throw UnsupportedError('The book does not speak');

  @override
  Future<void> dispose() async {}
}

/// One card mid-reading, held there.
class _DemoPlayback extends TtsPlaybackController {
  @override
  TtsPlaybackState build() => const TtsPlaybackState(
    status: TtsPlaybackStatus.playing,
    sourceId: AgentCardStates._playing,
    position: Duration(seconds: 42),
    duration: Duration(seconds: 130),
  );
}
