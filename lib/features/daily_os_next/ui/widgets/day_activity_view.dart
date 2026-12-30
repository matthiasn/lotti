import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/ai/util/lotti_ai_refusal.dart';
import 'package:lotti/features/ai/util/lotti_ai_refusal_message.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/services/day_activity_repository.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_job.dart';
import 'package:lotti/features/daily_os_next/state/day_activity_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_processing_runtime_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/time_spent_card.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_widget.dart';
import 'package:lotti/features/journal/ui/widgets/recording_corrections.dart';
import 'package:lotti/features/speech/ui/widgets/audio_player.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// What the day has heard and done, from the top: the recordings that still
/// need the user, as rows on one card; the day's tracked
/// time; then everything already handled — plans, summaries, check-ins and
/// used recordings — on a card of their own, oldest first.
class DayActivityView extends ConsumerWidget {
  const new({
    required this.date,
    required this.hasPlan,
    required this.onUseEntry,
    required this.actualBlocks,
    this.header,
    super.key,
  });

  /// Scrolls in above the activity — the page's briefing on a phone.
  final Widget? header;

  final DateTime date;
  final bool hasPlan;
  final ValueChanged<DayActivityEntry> onUseEntry;
  final List<TimeBlock> actualBlocks;

  /// Whether [entry] still waits on the user: a recording not yet used for
  /// the day — ready, waiting or failed.
  static bool needsAction(DayActivityEntry entry) =>
      !entry.isSubmitted && entry.kind == DayActivityEntryKind.recording;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activity = ref.watch(dayActivityProvider(date));
    final tokens = context.designTokens;
    return activity.when(
      skipLoadingOnReload: true,
      skipError: true,
      data: (entries) {
        if (entries.isEmpty && actualBlocks.isEmpty) {
          return Column(
            children: [
              ?header,
              Expanded(
                child: DayEmptyState(
                  icon: LottiIcons.viewRows,
                  label: context.messages.dailyOsNextActivityEmpty,
                ),
              ),
            ],
          );
        }
        // What can be used now leads what is still waiting.
        final open = [
          ...entries.where((e) => needsAction(e) && e.transcript != null),
          ...entries.where((e) => needsAction(e) && e.transcript == null),
        ];
        final handled = entries.where((e) => !needsAction(e)).toList();
        Widget card(List<DayActivityEntry> rows) => DsRowsCard(
          rows: [
            for (final entry in rows)
              _ActivityRow(
                key: ValueKey(entry.id),
                entry: entry,
                hasPlan: hasPlan,
                onUse: () => onUseEntry(entry),
                onRetry: entry.processingJob == null
                    ? null
                    : () => _retry(ref, entry.processingJob!.id),
                onDelete:
                    entry.kind != DayActivityEntryKind.recording ||
                        entry.isSubmitted
                    ? null
                    : () => _delete(context, ref, entry),
              ),
          ],
        );
        final messages = context.messages;
        final sections = [
          // What still needs the user leads, then the day's tracked time,
          // then everything already handled — each group named.
          if (open.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DaySectionHeader(
                  label: messages.dailyOsNextActivityNeedsYou,
                  summary: messages.dailyOsNextActivityWaitingCount(
                    open.length,
                  ),
                ),
                card(open),
              ],
            ),
          if (actualBlocks.isNotEmpty) TimeSpentCard(blocks: actualBlocks),
          if (handled.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DaySectionHeader(
                  label: messages.dailyOsNextActivityHandled,
                  summary: messages.dailyOsNextActivityHandledCount(
                    handled.length,
                  ),
                ),
                card(handled),
              ],
            ),
        ];
        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: tokens.spacing.step10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?header,
              Padding(
                // The agenda's insets: step5 on the rail, step4 below the
                // briefing.
                padding: EdgeInsets.only(
                  left: tokens.spacing.step5,
                  top: tokens.spacing.sectionGap,
                  right: tokens.spacing.step5,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, section) in sections.indexed) ...[
                      if (index > 0)
                        SizedBox(height: tokens.spacing.sectionGap),
                      section,
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
      error: (_, _) => DayLoadFailedState(
        onRetry: () => ref.invalidate(dayActivityProvider(date)),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Future<void> _retry(WidgetRef ref, String jobId) async {
    await ref.read(dayProcessingOutboxRepositoryProvider).retryNow(jobId);
    await ref.read(dayProcessingRuntimeProvider).nudge();
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    DayActivityEntry entry,
  ) async {
    final messages = context.messages;
    final confirmed = await showConfirmationModal(
      context: context,
      title: messages.dailyOsNextActivityDeleteDialogTitle,
      message: messages.dailyOsNextActivityDeleteDialogBody,
      cancelLabel: messages.dailyOsNextDayDeleteDialogCancel,
      confirmLabel: messages.dailyOsNextDayDeleteDialogConfirm,
    );
    if (!confirmed) return;
    // Cancel first so a background worker cannot attach a transcript to an
    // entry that is about to disappear; the journal soft delete then hides
    // the recording from every day projection.
    final jobId = entry.processingJob?.id;
    if (jobId != null) {
      await ref.read(dayProcessingOutboxRepositoryProvider).cancel(jobId);
    }
    final audioId = entry.audio?.meta.id ?? entry.processingJob?.audioId;
    if (audioId != null) {
      await ref.read(journalRepositoryProvider).deleteJournalEntity(audioId);
    }
    ref.invalidate(dayActivityProvider);
  }
}

/// A tab of the day whose entries could not be read.
class DayLoadFailedState extends StatelessWidget {
  const new({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.step7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.messages.dailyOsNextActivityLoadFailed,
              textAlign: TextAlign.center,
              style: tokens.typography.styles.body.bodyMedium,
            ),
            SizedBox(height: tokens.spacing.step4),
            DesignSystemButton(
              label: context.messages.dailyOsNextActivityRetryLoad,
              onPressed: onRetry,
              variant: DesignSystemButtonVariant.secondary,
              leadingIcon: LottiIcons.refresh,
            ),
          ],
        ),
      ),
    );
  }
}

/// A tab of the day with nothing on it, under the glyph it has on the view toggle.
class DayEmptyState extends StatelessWidget {
  const new({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.step7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: tokens.colors.text.lowEmphasis,
            ),
            SizedBox(height: tokens.spacing.step3),
            Text(
              label,
              textAlign: TextAlign.center,
              style: tokens.typography.styles.body.bodyMedium.copyWith(
                color: tokens.colors.text.lowEmphasis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One entry of the day's activity, as a row on the activity's one card:
/// the time in a column of its own, then what the entry is — a quiet glyph
/// for its kind and its state — over its words, and whatever it offers below
/// them (its recording, its editable transcript, retry, set up, use, delete).
class _ActivityRow extends StatelessWidget {
  const new({
    required this.entry,
    required this.hasPlan,
    required this.onUse,
    this.onRetry,
    this.onDelete,
    super.key,
  });

  final DayActivityEntry entry;
  final bool hasPlan;
  final VoidCallback onUse;
  final Future<void> Function()? onRetry;
  final Future<void> Function()? onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final transcript = entry.transcript;
    final status = _status(context, entry);
    // Unsubmitted recordings edit their text in place through the shared
    // journal editor; the editor renders the saved wording itself, so the
    // plain transcript line only appears while there is nothing to edit yet.
    final inlineEditorEntryId =
        entry.kind == DayActivityEntryKind.recording && !entry.isSubmitted
        ? entry.audio?.meta.id
        : null;
    final editorShowsText =
        inlineEditorEntryId != null &&
        (entry.audio?.entryText?.plainText.trim().isNotEmpty ?? false);
    // A recording still waiting for its words is named as what it is; the
    // wait itself is explained beneath.
    final pendingRecording =
        transcript == null && entry.kind == DayActivityEntryKind.recording;
    final name = pendingRecording
        ? context.messages.dailyOsNextActivityVoiceNote
        : _body(context, entry, transcript);
    final statusLine = Text(
      status,
      style: captionLabelStyle(tokens, color: _captionInk(tokens, entry)),
    );
    // The page's shared row grid: the time, the entry's state as its mark,
    // its name on the first line — the agenda's anatomy — and below it,
    // full width, where it stands and what it offers. With the editor open
    // the editor shows the words, and the status leads instead.
    return DayRowScaffold(
      time: formatClock(context, entry.createdAt.toLocal()),
      leading: Icon(
        _glyph(entry),
        size: tokens.typography.size.caption,
        color: _statusInk(tokens, entry),
      ),
      firstLine: editorShowsText
          ? tokens.typography.lineHeight.caption
          : tokens.typography.lineHeight.bodySmall,
      below: _details(
        context,
        tokens,
        transcript,
        statusLine,
        pendingRecording,
        inlineEditorEntryId,
        editorShowsText,
      ),
      child: editorShowsText
          ? statusLine
          : Text(
              name,
              // On a phone the words are a preview — three lines, enough to
              // judge them before Use — so the groups below stay in view; a
              // wide pane has room for them all.
              maxLines: isDesktopLayout(context) ? null : 3,
              overflow: isDesktopLayout(context) ? null : TextOverflow.ellipsis,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                fontWeight: tokens.typography.weight.semiBold,
                color: tokens.colors.text.highEmphasis,
              ),
            ),
    );
  }

  Widget _details(
    BuildContext context,
    DsTokens tokens,
    String? transcript,
    Widget statusLine,
    bool pendingRecording,
    String? inlineEditorEntryId,
    bool editorShowsText,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!editorShowsText) ...[
          SizedBox(height: tokens.spacing.step1),
          statusLine,
        ],
        if (pendingRecording && !editorShowsText) ...[
          SizedBox(height: tokens.spacing.step1),
          Text(
            _body(context, entry, transcript),
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.lowEmphasis,
            ),
          ),
        ],
        if (entry.processingJob case final job?
            when job.lastError != null &&
                job.status != DayProcessingJobStatus.succeeded) ...[
          SizedBox(height: tokens.spacing.step2),
          Text(
            job.lastError!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.lowEmphasis,
            ),
          ),
        ],
        if (entry.audio case final audio?
            when entry.audioAvailableLocally != false) ...[
          SizedBox(height: tokens.spacing.step4),
          AudioPlayerWidget(audio),
        ],
        if (entry.audio case final audio?) RecordingCorrections(audio),
        if (inlineEditorEntryId != null) ...[
          SizedBox(height: tokens.spacing.step3),
          EditorWidget(
            entryId: inlineEditorEntryId,
            margin: EdgeInsets.zero,
          ),
        ],
        if (onDelete != null ||
            entry.processingJob?.lastFailureClass ==
                DayProcessingFailureClass.setupRequired ||
            _canRetry(entry) ||
            transcript != null) ...[
          SizedBox(height: tokens.spacing.step2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  spacing: tokens.spacing.step3,
                  runSpacing: tokens.spacing.step3,
                  children: [
                    if (_canRetry(entry))
                      _AsyncActivityButton(
                        label: context.messages.dailyOsNextActivityRetry,
                        action: onRetry!,
                        variant: DesignSystemButtonVariant.secondary,
                        leadingIcon: LottiIcons.refresh,
                      ),
                    if (entry.processingJob?.lastFailureClass ==
                        DayProcessingFailureClass.setupRequired)
                      DesignSystemButton(
                        label: context.messages.dailyOsNextActivityOpenSetup,
                        // The account's own AI is put right in the account.
                        onPressed: () => nav_service.beamToNamed(
                          LottiAiRefusal.of(entry.processingJob?.lastError) ==
                                  null
                              ? '/settings/ai'
                              : '/settings/account',
                        ),
                        variant: DesignSystemButtonVariant.secondary,
                        size: DesignSystemButtonSize.dense,
                        leadingIcon: LottiIcons.settings,
                      ),
                    if (transcript != null)
                      DesignSystemButton(
                        label: hasPlan
                            ? context.messages.dailyOsNextActivityUseToRefine
                            : context.messages.dailyOsNextActivityUseToPlan,
                        onPressed: onUse,
                        // Secondary: the footer's next step is the page's one
                        // filled button.
                        variant: DesignSystemButtonVariant.secondary,
                        size: DesignSystemButtonSize.dense,
                        // It sends the words on: the spark stays the companion's.
                        leadingIcon: LottiIcons.send,
                      ),
                  ],
                ),
              ),
              // Delete keeps to the far end, apart from the actions that move
              // the entry on — never the easy tap beside them. It asks first.
              if (onDelete != null) ...[
                SizedBox(width: tokens.spacing.step3),
                _AsyncActivityButton(
                  label: context.messages.dailyOsNextActivityDeleteRecording,
                  action: onDelete!,
                  variant: DesignSystemButtonVariant.quiet,
                  leadingIcon: LottiIcons.delete,
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  /// The row's glyph says where the entry stands, not only what it is: a
  /// failed transcription is an error, a recording waiting
  /// for the network is offline, one being transcribed is a waveform.
  IconData _glyph(DayActivityEntry entry) {
    if (_needsAttention(entry)) return LottiIcons.error;
    return switch (entry.processingJob?.status) {
      DayProcessingJobStatus.waitingForNetwork => LottiIcons.cloudOff,
      DayProcessingJobStatus.running => LottiIcons.waveform,
      _ => switch (entry.kind) {
        DayActivityEntryKind.plan => LottiIcons.aiSpark,
        DayActivityEntryKind.summary => LottiIcons.summarize,
        DayActivityEntryKind.checkIn => LottiIcons.note,
        DayActivityEntryKind.recording => LottiIcons.mic,
      },
    };
  }

  /// The status caption's ink. Attention goes where the user can act: a
  /// failed recording in error ink, a recording ready to use in high emphasis;
  /// a wait on the network is the glyph's to signal, so its words stay in
  /// medium emphasis like everything at rest.
  Color _captionInk(DsTokens tokens, DayActivityEntry entry) {
    if (_needsAttention(entry)) return tokens.colors.alert.error.ink;
    if (entry.transcript != null && !entry.isSubmitted) {
      return tokens.colors.text.highEmphasis;
    }
    return tokens.colors.text.mediumEmphasis;
  }

  /// The glyph's ink: error for what needs the user, warning for what waits
  /// on the network, medium emphasis for everything at rest.
  Color _statusInk(DsTokens tokens, DayActivityEntry entry) {
    if (_needsAttention(entry)) return tokens.colors.alert.error.ink;
    if (entry.processingJob?.status ==
        DayProcessingJobStatus.waitingForNetwork) {
      return tokens.colors.alert.warning.ink;
    }
    return tokens.colors.text.mediumEmphasis;
  }

  bool _needsAttention(DayActivityEntry entry) =>
      !entry.isSubmitted &&
      switch (entry.processingJob?.status) {
        DayProcessingJobStatus.waitingForUser ||
        DayProcessingJobStatus.failed => true,
        _ => false,
      };

  /// The row's main line: the entity's own wording when it has one, else an
  /// explanation of what this row is waiting on, in the user's language.
  String _body(
    BuildContext context,
    DayActivityEntry entry,
    String? transcript,
  ) {
    final dayLabel = entry.plan?.data.dayLabel;
    if (dayLabel != null) return dayLabel;
    final summary = entry.summary?.text;
    if (summary != null) return summary;
    if (entry.kind == DayActivityEntryKind.plan) {
      return context.messages.dailyOsNextActivityPlanAvailable;
    }
    return switch (entry.processingJob?.lastFailureClass) {
      DayProcessingFailureClass.missingAsset =>
        context.messages.dailyOsNextActivityMissingAudio,
      DayProcessingFailureClass.setupRequired =>
        lottiAiRefusalMessage(
              context.messages,
              entry.processingJob?.lastError,
            ) ??
            context.messages.dailyOsNextActivitySetupRequired,
      _ => transcript ?? context.messages.dailyOsNextActivityTranscriptPending,
    };
  }

  bool _canRetry(DayActivityEntry entry) {
    // Queued jobs sit under exponential backoff; the user must always be
    // able to force the next attempt instead of waiting it out.
    return switch (entry.processingJob?.status) {
      DayProcessingJobStatus.queued ||
      DayProcessingJobStatus.waitingForNetwork ||
      DayProcessingJobStatus.waitingForUser ||
      DayProcessingJobStatus.failed => true,
      _ => false,
    };
  }

  String _status(BuildContext context, DayActivityEntry entry) {
    if (entry.kind == DayActivityEntryKind.plan) {
      return context.messages.dailyOsNextActivityPlanCreated;
    }
    if (entry.kind == DayActivityEntryKind.summary) {
      return context.messages.dailyOsNextActivityDaySummary;
    }
    if (entry.isSubmitted) {
      return context.messages.dailyOsNextActivitySubmitted;
    }
    return switch (entry.processingJob?.status) {
      DayProcessingJobStatus.running =>
        context.messages.dailyOsNextActivityTranscribing,
      DayProcessingJobStatus.waitingForNetwork =>
        context.messages.dailyOsNextActivityWaitingForNetwork,
      DayProcessingJobStatus.waitingForUser || DayProcessingJobStatus.failed =>
        context.messages.dailyOsNextActivityNeedsAttention,
      DayProcessingJobStatus.succeeded =>
        context.messages.dailyOsNextActivityReady,
      _ => context.messages.dailyOsNextActivitySaved,
    };
  }
}

class _AsyncActivityButton extends StatefulWidget {
  const new({
    required this.label,
    required this.action,
    required this.variant,
    required this.leadingIcon,
  });

  final String label;
  final Future<void> Function() action;
  final DesignSystemButtonVariant variant;
  final IconData leadingIcon;

  @override
  State<_AsyncActivityButton> createState() => _AsyncActivityButtonState();
}

class _AsyncActivityButtonState extends State<_AsyncActivityButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => DesignSystemButton(
    label: widget.label,
    onPressed: _run,
    isLoading: _busy,
    variant: widget.variant,
    size: DesignSystemButtonSize.dense,
    leadingIcon: widget.leadingIcon,
  );

  Future<void> _run() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.messages.dailyOsNextActivityActionFailed,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
