import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/badges/design_system_badge.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/state/recording_start_guard.dart';
import 'package:lotti/features/speech/ui/widgets/recording/recording_controls.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// A recording's length in words for a screen reader: "23 seconds", not
/// "zero colon two three".
String spokenClockLabel(AppLocalizations messages, Duration length) {
  final total = length.inSeconds.clamp(0, 1 << 31);
  final minutes = total ~/ 60;
  final seconds = total % 60;
  return [
    if (minutes > 0) messages.checkInSpokenMinutes(minutes),
    if (seconds > 0 || minutes == 0) messages.checkInSpokenSeconds(seconds),
  ].join(' ');
}

/// The recorder a check-in draws in place — a person's check-in, a goal's —
/// wearing the app's one recorder anatomy (`recording_controls.dart`): the
/// level line, and discard ✕ · the red Stop carrying the running clock ·
/// pause ⏸. Every other microphone starts its take on the recording strip.
///
/// It starts recording the moment it is mounted — the user already pressed
/// *Speak* or *Dictate* — and reports one of three outcomes:
///
/// - [onRecorded] with the audio entry the recording became and how long it
///   ran;
/// - [onDiscarded] after a confirmed Discard, with nothing written;
/// - [onFailed] with the reason, so the host can draw the right card rather
///   than a toast.
///
/// **It never takes over another subject's take.** Before starting it asks
/// [decideRecordingStart], the rule the recording strip's session applies
/// too: a take already running for [linkedId] is adopted (a screen closed
/// mid-take and reopened simply attaches to it), and a take running for
/// anything else is left alone and reported as
/// [InlineRecordingFailure.recorderBusy]. The subject is compared on every
/// start, whatever the host believed when it mounted this.
///
/// It drives the app-wide [AudioRecorderController] and marks the take as
/// drawn in place, which hides the recording strip while it is on screen.
/// Being unmounted does *not* stop the recording, so each host decides what
/// leaving means. A take that escapes — the host closed, or its page muted
/// behind another tab — is handed to the strip, so none ever runs unseen and
/// the user can stop it from there; the audio then lands in the journal
/// linked to the subject. Back on screen, the take is drawn here again. The
/// take's origin — the route on screen when it started — is captured here,
/// so the strip knows its way back.
class InlineRecorder extends ConsumerStatefulWidget {
  const new({
    required this.linkedId,
    required this.onRecorded,
    required this.onDiscarded,
    required this.onFailed,
    this.categoryId,
    this.showStatus = false,
    this.transcriptionHandledByCaller = true,
    this.discardMessage,
    this.checkInDay,
    this.footer,
    super.key,
  });

  /// The entry the recording is linked to; null for a recording that
  /// stands on its own.
  final String? linkedId;

  /// Its category, so the audio entry files where its other entries do.
  final String? categoryId;

  final void Function(String audioEntryId, Duration length) onRecorded;
  final VoidCallback onDiscarded;
  final void Function(InlineRecordingFailure failure) onFailed;

  /// Whether the recorder says *Recording* / *Paused* itself — for a host
  /// with no status line of its own — in the header's own grammar: the red
  /// dot, or the pause glyph.
  final bool showStatus;

  /// True when the host transcribes the take itself; false leaves it to the
  /// recorder's own post-recording automation, which also covers a take
  /// stopped from the recording strip after the host is gone.
  final bool transcriptionHandledByCaller;

  /// What the discard confirmation says is lost, where the host has words
  /// of its own for it; the recorder's otherwise.
  final String? discardMessage;

  /// The day a goal check-in is recorded for: the take is saved waiting for
  /// the user to confirm it.
  final DateTime? checkInDay;

  /// An option under the controls, such as *Transcribe*.
  final Widget? footer;

  @override
  ConsumerState<InlineRecorder> createState() => _InlineRecorderState();
}

class _InlineRecorderState extends ConsumerState<InlineRecorder> {
  late final AudioRecorderController _controller;
  bool _busy = false;

  /// Whether the host's page is the one on screen, as the tree says it
  /// ([TickerMode]); null before the first build.
  bool? _onScreen;

  /// Whether this host drew the take, which is then its to hand over.
  bool _hosted = false;

  /// Whether this subject's take runs, for [dispose], where no provider can
  /// be read any more.
  bool _takeRuns = false;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(audioRecorderControllerProvider.notifier);
    // After the first frame, not in initState: the recorder is a provider,
    // and a provider may not change while the tree is building.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) await _start();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onScreen = TickerMode.valuesOf(context).enabled;
    final changed = _onScreen != null && _onScreen != onScreen;
    _onScreen = onScreen;
    if (!changed) return;
    // After the frame: a provider may not change while the tree builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _hosted && _takeRuns) {
        _controller.setInlineHostVisible(visible: onScreen);
      }
    });
  }

  @override
  void dispose() {
    if (_hosted && _takeRuns) {
      final controller = _controller;
      scheduleMicrotask(() {
        try {
          controller.setInlineHostVisible(visible: false);
        } on Object {
          // The app went with the host: no strip is left to show the take.
        }
      });
    }
    super.dispose();
  }

  Future<void> _start() async {
    // A host dismissed while this is still starting is on its way out but
    // mounted until its exit animation ends. It must neither hide the
    // recording strip of a running take nor start a take behind a sheet
    // that is already gone, with nothing left to stop it.
    final route = ModalRoute.of(context);
    bool leaving() => !mounted || (route != null && !route.isCurrent);
    if (leaving()) return;
    final decision = decideRecordingStart(
      ref.read(audioRecorderControllerProvider),
      linkedId: widget.linkedId,
    );
    if (decision == RecordingStartDecision.busy) {
      // Someone else's take: calling `record()` would stop it and file it
      // under this subject.
      widget.onFailed(InlineRecordingFailure.recorderBusy);
      return;
    }
    _hosted = true;
    _controller.setInlineHostVisible(visible: _onScreen ?? true);
    if (decision == RecordingStartDecision.attach) return;
    _controller.setCategoryId(widget.categoryId);
    final failure = await _controller.record(
      linkedId: widget.linkedId,
      transcriptionHandledByCaller: widget.transcriptionHandledByCaller,
      shouldCancel: leaving,
      // Captured on start, so a take this screen hands over to the
      // recording strip when it closes still knows its way back.
      origin: captureRecordingOrigin(ref.read, subjectId: widget.linkedId),
      checkInDay: widget.checkInDay,
    );
    // A start that failed, or that its host left before it was under way,
    // has no take drawn in place: give the flag back, or the recording
    // strip would stay hidden for the next take wherever it starts. A host
    // that left after its take did start hands that take to the strip the
    // same way, and so does one that went behind another tab meanwhile.
    if (failure != null || leaving() || !(_onScreen ?? true)) {
      _controller.setInlineHostVisible(visible: false);
    }
    if (!mounted || failure == null) return;
    widget.onFailed(failureOfStart(failure));
  }

  Future<void> _stop() async {
    if (_busy) return;
    setState(() => _busy = true);
    // Read before stopping: stop resets the elapsed time to zero.
    final length = ref.read(audioRecorderControllerProvider).progress;
    String? createdId;
    try {
      createdId = await _controller.stop();
    } catch (_) {
      createdId = null;
    }
    if (!mounted) return;
    if (createdId == null) {
      setState(() => _busy = false);
      widget.onFailed(InlineRecordingFailure.notSaved);
      return;
    }
    widget.onRecorded(createdId, length);
  }

  Future<void> _discard() async {
    if (_busy) return;
    final messages = context.messages;
    // Nothing is recorded while the question stands, and an answer of no
    // carries on where it stopped.
    final wasLive =
        ref.read(audioRecorderControllerProvider).status ==
        AudioRecorderStatus.recording;
    if (wasLive) await _controller.pause();
    if (!mounted) return;
    final confirmed = await showConfirmationModal(
      context: context,
      title: messages.audioRecordingDiscardDialogTitle,
      message:
          widget.discardMessage ?? messages.audioRecordingDiscardDialogBody,
      cancelLabel: messages.audioRecordingDiscardDialogCancel,
      confirmLabel: messages.audioRecordingDiscardDialogConfirm,
    );
    if (!confirmed) {
      if (wasLive) await _controller.resume();
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      await _controller.cancel();
    } finally {
      if (mounted) widget.onDiscarded();
    }
  }

  Future<void> _togglePause(AudioRecorderStatus status) =>
      status == AudioRecorderStatus.paused
      ? _controller.resume()
      : _controller.pause();

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final state = ref.watch(audioRecorderControllerProvider);
    final paused = state.status == AudioRecorderStatus.paused;
    final live = state.status == AudioRecorderStatus.recording;
    _takeRuns = state.isTakeActive && state.linkedId == widget.linkedId;

    return RecordingStage(
      key: const ValueKey('check-in-inline-recorder'),
      state: state,
      notice: widget.showStatus
          ? Semantics(
              liveRegion: true,
              child: Row(
                key: const ValueKey('check-in-recorder-status'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (paused)
                    Icon(
                      LottiIcons.pause,
                      size: IconSizes.s,
                      color: tokens.colors.text.mediumEmphasis,
                    )
                  else
                    const DesignSystemBadge.dot(
                      tone: DesignSystemBadgeTone.danger,
                      excludeFromSemantics: true,
                    ),
                  SizedBox(width: tokens.spacing.step2),
                  Text(
                    paused
                        ? messages.checkInStatusPaused
                        : messages.checkInStatusRecording,
                    // The composer header's own tier, so the two status lines
                    // read alike.
                    style: tokens.typography.styles.body.bodySmall.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                ],
              ),
            )
          : null,
      // Live only where no status line announces recording and paused, so a
      // reader hears each transition once.
      announceLevel: !widget.showStatus,
      footer: widget.footer,
      levelSemanticsLabel: live
          ? messages.audioRecordingLive
          : paused
          ? messages.checkInStatusPaused
          : null,
      controls: RecordingTransportControls(
        paused: paused,
        progress: state.progress,
        // In words for a reader: "23 seconds", not "zero colon two three".
        progressSemanticsLabel: spokenClockLabel(messages, state.progress),
        // Inert while a stop or discard is in flight, and until the take is
        // actually running: before `record` lands, or after a refused
        // start, there is nothing to pause or stop.
        busy: _busy || !(live || paused),
        onDiscard: _discard,
        onTogglePause: () => _togglePause(state.status),
        onStop: _stop,
      ),
    );
  }
}
