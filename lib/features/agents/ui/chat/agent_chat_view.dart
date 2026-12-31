import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/spoken_take.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/voice_auto_send_controller.dart';
import 'package:lotti/features/agents/ui/chat/agent_typing_indicator.dart';
import 'package:lotti/features/agents/ui/chat/chat_glide_scroll_activity.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_error_message.dart';
import 'package:lotti/features/agents/ui/chat/dictation_review.dart';
import 'package:lotti/features/agents/ui/chat/voice_auto_send_toggle.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';

part 'agent_chat_view_collapsible_markdown_part.dart';
part 'agent_chat_view_transcription_progress_state_part.dart';
part 'agent_chat_view_voice_first_part.dart';

class _AgentChatViewState extends ConsumerState<AgentChatView> {
  late final TextEditingController _controller;
  final _scrollController = ScrollController();
  late final ProviderSubscription<ChatRecorderState> _recorderSubscription;
  String? _lastMessageId;
  bool _wasSending = false;

  /// Whether the draft came from what was said: sent, it goes out as a
  /// spoken turn ([AgentChatView.onSendSpoken]). Cleared once the field is
  /// emptied or the draft is sent.
  bool _draftSpoken = false;

  /// The corrections proposed for what was dictated into the field.
  late final DictationReview _review;

  /// The field's words to the host, as they change — typed, dictated or
  /// completed by `@`.
  void _onTyped() {
    final text = _controller.text;
    if (text.isEmpty) _draftSpoken = false;
    if (text != widget.draft) widget.onDraftChanged(text);
  }

  /// Sends the draft: as a spoken turn when it came from what was said —
  /// here, or by the host's record ([AgentChatView.draftSpoken]).
  void _send() {
    final spoken = widget.draftSpoken ?? _draftSpoken;
    _draftSpoken = false;
    final sendSpoken = widget.onSendSpoken;
    if (spoken && sendSpoken != null) {
      sendSpoken();
    } else {
      widget.onSend();
    }
  }

  /// Whether the thread keeps to its latest message as it grows: set by
  /// the reader's own turn, cleared once the user scrolls away from the
  /// bottom, set again when they come back. A reply's cards, a door's
  /// answer and a lazily built list's real height all arrive after the
  /// reply's own frame; following the growth keeps the newest in view
  /// where a single jump landed short of it.
  bool _followLatest = true;

  /// Whether the thread holds its end while it settles after opening:
  /// rows laid out, cards and answers loaded — each growth lands at once,
  /// never glides. Opening is no arrival to watch; a chat opens at its
  /// bottom. Let go once the reader touches the thread or scrolls it up,
  /// once any scroll ends away from the end, or once a new message
  /// arrives, which is followed as usual.
  bool _pinnedToEnd = false;

  /// The glide toward the latest, while one runs ([_glideToLatest]).
  ChatGlideScrollActivity? _glide;

  /// Pointers down on the thread: while the reader holds it, nothing
  /// starts a glide under their finger.
  int _pointersDown = 0;

  /// What arrives below glides into view at about the pace it is read, in
  /// logical pixels a second — never a jump.
  static const _readingPace = 80.0;

  /// The reader's own turn is caught up with within about this long,
  /// however far up they were.
  static const _catchUpSeconds = 0.6;

  /// How far beyond the viewport, each way, the thread keeps its items
  /// built: about three phone screens instead of the 250 px default.
  ///
  /// An item rebuilt after eviction lays out before its async content (a
  /// task card, a chart, a measured reply) lands, so it re-enters at a
  /// different height and the offset is corrected under the reader's
  /// finger. Messages are cheap to keep; a jumping thread is not.
  static const _scrollCacheExtent = ScrollCacheExtent.pixels(2000);

  /// Laid-out reply heights, keyed by message id, owned by the LIST rather
  /// than by the item.
  ///
  /// `ListView.builder` disposes an item's State once it scrolls past the
  /// cache extent. A collapsible reply that lost its measurement renders at
  /// FULL height for the frame before the measurement lands, so every
  /// re-entry of a long reply grew the content above the viewport and the
  /// scroll machinery yanked the offset to compensate — the flashing and
  /// bouncing seen while scrolling a chat that contains a long reply.
  /// Surviving the item, the measurement lets a rebuilt reply lay out
  /// collapsed on its first frame.
  final _measuredHeights = <String, double>{};

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.draft)
      ..addListener(_onTyped);
    _review = DictationReview(_controller);
    _wasSending = widget.isSending;
    if (widget.composerEnabled && (widget.takeListenOnOpen?.call() ?? false)) {
      // After the first frame: the recorder's state change rebuilds the
      // composer, which is not built yet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startRecording().ignore();
      });
    }
    // A host that keeps replies where they start (query chat, which steps
    // away to a cited source and back) has its conversation restored where
    // it was left: what is already there is no new turn to bring down. A
    // chat that follows its replies opens at its bottom instead.
    if (widget.conversationId != null && !widget.scrollOnReplies) {
      _lastMessageId = widget.history?.value?.lastOrNull?.id;
      _followLatest = false;
    }
    _recorderSubscription = ref.listenManual<ChatRecorderState>(
      chatRecorderControllerProvider,
      (previous, next) {
        // Under a route that covers it (the companion's stage over her
        // chat, a task opened from it) the result is left pending: the view
        // in front takes it, or this one does once it is in front again
        // ([didChangeDependencies]) — never both, which would land the
        // words twice.
        if (!mounted || !_inFront) return;
        _takeRecorderResult(previous, next);
      },
    );
  }

  /// Whether this view is where anything is said: it has a composer, and
  /// no route covers it.
  bool get _inFront =>
      widget.composerEnabled && (ModalRoute.isCurrentOf(context) ?? true);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Back in front: a recording that finished while a route covered this
    // view lands now. After the frame — taking it writes the field and the
    // recorder, which a build must not.
    if (!_inFront) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _inFront) {
        _takeRecorderResult(null, ref.read(chatRecorderControllerProvider));
      }
    });
  }

  /// Acts on the shared recorder's finished result: an error as a toast, a
  /// transcript into the field. Either is then cleared, so it is taken once.
  void _takeRecorderResult(
    ChatRecorderState? previous,
    ChatRecorderState next,
  ) {
    // Said into a field on the page this lies over: it lands there.
    if (ref.read(chatRecorderControllerProvider.notifier).isForField) return;
    final error = next.error?.trim();
    if (error != null && error.isNotEmpty && error != previous?.error) {
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: context.messages.commonError,
        description: chatRecorderErrorMessage(
          context,
          next.errorKind,
          keptInJournal: next.keptInJournal,
        ),
        duration: const Duration(seconds: 8),
        replaceCurrent: true,
      );
      Future.microtask(() {
        if (mounted) {
          ref.read(chatRecorderControllerProvider.notifier).clearResult();
        }
      });
      return;
    }
    if (next.transcript != null && next.transcript != previous?.transcript) {
      final transcript = next.transcript!.trim();
      if (transcript.isNotEmpty) {
        // What was said lands in the field, after anything already
        // there, to be read and corrected before Send — nothing goes
        // out by itself, unless the switch under the field says so.
        final before = _controller.text.trimRight();
        final text = before.isEmpty ? transcript : '$before $transcript';
        _controller.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
        _review.add(transcript, next.corrections);
        _draftSpoken = true;
        widget.onDraftSpoken?.call();
        // The finished transcript only, once: it is cleared below. A
        // correction to decide on, or a turn still being answered, waits
        // for Send.
        if (widget.offersAutoSend &&
            (ref.read(voiceAutoSendProvider).value ?? false) &&
            !widget.isSending &&
            _review.pending.isEmpty) {
          _send();
        }
      }
      ref.read(chatRecorderControllerProvider.notifier).clearResult();
    }
  }

  @override
  void didUpdateWidget(covariant AgentChatView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another thread in the same view (the day planner's next day) opens
    // like a first one: at its end.
    if (oldWidget.agentId != widget.agentId ||
        oldWidget.conversationId != widget.conversationId) {
      _lastMessageId = null;
      _wasSending = widget.isSending;
    }
    if (_controller.text != widget.draft) {
      _controller
        ..text = widget.draft
        ..selection = TextSelection.collapsed(offset: widget.draft.length);
    }
  }

  /// Starts dictation with the host's transcription setup: the microphone's
  /// tap, and the chat opened already listening.
  Future<void> _startRecording() => ref
      .read(chatRecorderControllerProvider.notifier)
      .start(
        resolveTranscriptionTarget: widget.resolveTranscriptionTarget,
        proposeCorrections: widget.proposeCorrections,
        resolveDictionaryCategory: widget.resolveDictionaryCategory,
        onTake: widget.onSpokenTake,
      );

  @override
  void dispose() {
    _review.dispose();
    _controller.dispose();
    _scrollController.dispose();
    _recorderSubscription.close();
    super.dispose();
  }

  /// Scrolls the thread by a wheel event that landed on
  /// [AgentChatView.threadOverlay], unless the overlay claimed it first
  /// (Ctrl/⌘ + scroll on the companion's card).
  void _scrollThread(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_scrollController.hasClients) return;
    GestureBinding.instance.pointerSignalResolver.register(
      event,
      (event) => _scrollController.position.pointerScroll(
        (event as PointerScrollEvent).scrollDelta.dy,
      ),
    );
  }

  /// Keeps the thread at its latest message while [_followLatest] holds,
  /// whenever the content grows. The thread's own list only (depth 0
  /// here), never a scroll nested inside a message or the composer.
  Widget _followThread(Widget list, {required double nearBottom}) {
    return NotificationListener<Notification>(
      onNotification: (notification) {
        switch (notification) {
          // The reader turning back up lets go at once: a slow drag still
          // within [nearBottom] of the end would otherwise be pulled back
          // by every metrics change under it — each row laid out above
          // corrects the list's extent — and never get away.
          case UserScrollNotification(
            depth: 0,
            direction: ScrollDirection.forward,
          ):
            _pinnedToEnd = false;
            _followLatest = false;
          // Where a scroll leaves the reader decides whether to follow
          // again: every scroll — a drag, a wheel, a fling, a jump to the
          // latest — where it ends. Content growing is no scroll.
          case ScrollEndNotification(depth: 0, :final metrics):
            _followLatest = metrics.extentAfter <= nearBottom;
            // A scroll that leaves the thread away from its end — the
            // reader's, or a host's jump — lets go of the opening's pin.
            if (!_followLatest) _pinnedToEnd = false;
          // A host that keeps replies where they start (query chat, whose
          // reader reads an answer and its evidence from the top) is not
          // followed as they grow.
          case ScrollMetricsNotification(depth: 0, :final metrics)
              when widget.scrollOnReplies &&
                  _pinnedToEnd &&
                  metrics.extentAfter > 0:
            _jumpToEnd(whilePinned: true);
          case ScrollMetricsNotification(depth: 0, :final metrics)
              when widget.scrollOnReplies &&
                  _followLatest &&
                  metrics.extentAfter > 0:
            _glideToLatest();
        }
        return false;
      },
      // Any touch or click on the thread is the reader taking over: the
      // glide stops where it is. A touch also holds the list on its own;
      // a mouse click does not.
      child: Listener(
        onPointerDown: (_) {
          _pointersDown++;
          _pinnedToEnd = false;
          if (_glide?.isActive ?? false) {
            _scrollController.jumpTo(_scrollController.offset);
          }
        },
        onPointerUp: (_) => _pointersDown--,
        onPointerCancel: (_) => _pointersDown--,
        child: list,
      ),
    );
  }

  /// Glides to the latest: at reading pace as the thread grows under a
  /// reader who follows it, or quickly enough to catch up with the
  /// reader's own turn ([catchUp]). Nothing starts one under the reader's
  /// finger or cuts into a scroll of theirs; only a catch-up replaces a
  /// running glide (growth is followed by it anyway). A host that
  /// keeps replies where they start has its catch-up hold the end once it
  /// is laid out, so an answer growing under it is not followed. Under reduced motion
  /// the thread goes there at once instead.
  void _glideToLatest({bool catchUp = false}) {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position is! ScrollPositionWithSingleContext) return;
    final distance = position.maxScrollExtent - position.pixels;
    if (distance <= 0) return;
    final gliding = _glide?.isActive ?? false;
    if (_pointersDown > 0 ||
        (position.isScrollingNotifier.value && !gliding) ||
        (gliding && !catchUp)) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _jumpToEnd();
      return;
    }
    position.beginActivity(
      _glide = ChatGlideScrollActivity(
        position,
        speed: catchUp
            ? math.max(_readingPace, distance / _catchUpSeconds)
            : _readingPace,
        followGrowth: widget.scrollOnReplies,
      ),
    );
  }

  /// Reduced motion turned on while a glide runs: it lands where it was
  /// heading, at once.
  void _landGlideWithoutMotion() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final glide = _glide;
      if (!mounted || glide == null || !glide.isActive) return;
      // Short of the end only when the glide holds an end it saw laid out.
      if (glide.destination < _scrollController.position.maxScrollExtent) {
        _scrollController.jumpTo(glide.destination);
      } else {
        _jumpToEnd();
      }
    });
  }

  /// Lands on the end without motion. From far up, the end is the list's
  /// estimate; the jump's own layout reaches the real one, so a landing
  /// that this shows short is jumped once more — for the opening's hold
  /// ([whilePinned]) only while it still holds, so a reader who took over
  /// in between is not pulled back down.
  void _jumpToEnd({bool whilePinned = false}) {
    final target = _scrollController.position.maxScrollExtent;
    _scrollController.jumpTo(target);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !_scrollController.hasClients ||
          _pointersDown > 0 ||
          (whilePinned && !_pinnedToEnd)) {
        return;
      }
      final position = _scrollController.position;
      if (position.maxScrollExtent > target &&
          !position.isScrollingNotifier.value) {
        position.jumpTo(position.maxScrollExtent);
      }
    });
  }

  /// Brings the thread to its latest after the frame: at once when it has
  /// just opened ([instant]) — opening is no arrival to watch — and with a
  /// catch-up glide for the reader's own turn.
  void _scrollToLatest({required bool instant}) {
    _followLatest = true;
    _pinnedToEnd = instant;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (instant) {
        if (_pinnedToEnd) _jumpToEnd(whilePinned: true);
      } else {
        _glideToLatest(catchUp: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final historyAsync =
        widget.history ??
        ref.watch<AsyncValue<List<AgentChatMessage>>>(
          agentChatProjectionProvider(widget.agentId),
        );
    final messages = historyAsync.value;
    final latestMessageId = messages?.lastOrNull?.id;
    final changed = messages != null && _lastMessageId != latestMessageId;
    // The thread's first content opens at its end. After that only the
    // reader's own turn pulls it down; a reply arriving is followed as
    // growth ([_followThread]), so a reader scrolled up keeps their place.
    final opened = changed && _lastMessageId == null;
    final ownTurn =
        messages != null &&
        ((changed && messages.lastOrNull?.role == AgentChatRole.user) ||
            (!_wasSending && widget.isSending));
    // What arrives after the opening is followed as an arrival again.
    if (changed && !opened) _pinnedToEnd = false;
    _lastMessageId = latestMessageId;
    _wasSending = widget.isSending;
    if (ownTurn || (opened && widget.scrollOnReplies)) {
      _scrollToLatest(instant: opened);
    }
    if (MediaQuery.disableAnimationsOf(context) &&
        (_glide?.isActive ?? false)) {
      _landGlideWithoutMotion();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // In a reading column the side gutter grows with the window, so the
        // messages keep to the composer's width while the whole pane
        // scrolls; never under the usual gutter on a narrow one.
        final maxWidth = widget.contentMaxWidth;
        final gutter = maxWidth == null
            ? tokens.spacing.step5
            : math.max(
                tokens.spacing.step5,
                (constraints.maxWidth - maxWidth) / 2,
              );
        final thread = switch (messages) {
          null when historyAsync.hasError => Center(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.step5),
              child: Text(
                context.messages.goalChatHistoryError,
                style: tokens.typography.styles.body.bodyMedium.copyWith(
                  color: tokens.colors.alert.error.ink,
                ),
              ),
            ),
          ),
          null => const Center(child: CircularProgressIndicator()),
          final history =>
            history.isEmpty && !widget.isSending
                ? widget.emptyState ??
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(tokens.spacing.step5),
                          child: Text(
                            widget.emptyMessage ??
                                context.messages.goalChatEmpty(
                                  widget.agentName,
                                ),
                            textAlign: TextAlign.center,
                            style: tokens.typography.styles.body.bodyMedium
                                .copyWith(
                                  color: tokens.colors.text.mediumEmphasis,
                                ),
                          ),
                        ),
                      )
                // Half the thread at most: however big the overlay, the end
                // of the thread still stops in view.
                : LayoutBuilder(
                    builder: (context, area) => _followThread(
                      nearBottom: tokens.spacing.step9,
                      ListView.builder(
                        key: widget.conversationId == null
                            ? null
                            : PageStorageKey(widget.conversationId),
                        controller: _scrollController,
                        scrollCacheExtent: _scrollCacheExtent,
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          tokens.spacing.step5,
                          gutter,
                          tokens.spacing.step5 +
                              math.min(
                                widget.threadBottomInset,
                                area.maxHeight / 2,
                              ),
                        ),
                        itemCount: history.length + (widget.isSending ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == history.length) {
                            return widget.activity ??
                                _ThinkingBubble(
                                  conversational: widget.conversational,
                                  label:
                                      widget.sendingLabel ??
                                      context.messages.goalChatResponding(
                                        widget.agentName,
                                      ),
                                );
                          }
                          final message = history[index];
                          final groupAttachment =
                              widget.groupAttachmentsWithReply &&
                              message.role == AgentChatRole.agent;
                          final attachment = widget.attachmentBuilder?.call(
                            context,
                            message,
                          );
                          final divider = widget.dividerBuilder?.call(
                            context,
                            message,
                            index == 0 ? null : history[index - 1],
                          );
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: tokens.spacing.cardItemSpacing,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (divider != null) ...[
                                  KeyedSubtree(
                                    key: ValueKey(
                                      'goal-chat-divider-${message.id}',
                                    ),
                                    child: divider,
                                  ),
                                  SizedBox(height: tokens.spacing.step3),
                                ],
                                _MessageBubble(
                                  key: ValueKey(
                                    'goal-chat-message-${message.id}',
                                  ),
                                  message: message,
                                  agentName: widget.agentName,
                                  measuredHeights: _measuredHeights,
                                  conversational: widget.conversational,
                                  replyTextStyle: widget.replyTextStyle,
                                  replyBodyBuilder: widget.replyBodyBuilder,
                                  userMessageDecorator:
                                      widget.userMessageDecorator,
                                  onLinkTap: widget.onLinkTap == null
                                      ? null
                                      : (url, title) => widget.onLinkTap!(
                                          message,
                                          url,
                                          title,
                                        ),
                                  attachment: groupAttachment
                                      ? attachment
                                      : null,
                                ),
                                if (attachment != null && !groupAttachment) ...[
                                  SizedBox(height: tokens.spacing.step2),
                                  KeyedSubtree(
                                    key: ValueKey(
                                      'goal-chat-attachment-${message.id}',
                                    ),
                                    child: attachment,
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
        };
        return Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: thread),
                  if (widget.threadOverlay case final overlay?)
                    Positioned.fill(
                      // The overlay takes the pointer where it paints; a
                      // plain wheel there still scrolls the thread.
                      child: Listener(
                        onPointerSignal: _scrollThread,
                        child: overlay,
                      ),
                    ),
                ],
              ),
            ),
            if (widget.isSending && widget.pinnedActivity != null)
              widget.pinnedActivity!,
            if (widget.hasFailedTurn)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spacing.step5,
                  vertical: tokens.spacing.step2,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        widget.failedTurnLabel ??
                            context.messages.goalChatFailed,
                        style: tokens.typography.styles.others.caption.copyWith(
                          color: tokens.colors.alert.error.ink,
                        ),
                      ),
                    ),
                    SizedBox(width: tokens.spacing.step2),
                    DesignSystemButton(
                      label: context.messages.aiInferenceErrorRetryButton,
                      onPressed: widget.onRetry,
                      variant: DesignSystemButtonVariant.dangerTertiary,
                      size: DesignSystemButtonSize.dense,
                    ),
                  ],
                ),
              ),
            ?widget.footer,
            if (widget.composerEnabled)
              _ChatComposer(
                textStyle: widget.replyTextStyle,
                contentMaxWidth: maxWidth,
                controller: _controller,
                review: _review,
                offersAutoSend: widget.offersAutoSend,
                leading: widget.composerLeading,
                above: widget.composerAbove,
                mentionOptions: widget.mentionOptions,
                hintText:
                    widget.composerHint ??
                    context.messages.goalChatPlaceholder(widget.agentName),
                isSending: widget.isSending,
                allowDraftWhileSending: widget.allowDraftWhileSending,
                sendingLabel:
                    widget.sendingLabel ??
                    context.messages.goalChatResponding(widget.agentName),
                onSend: _send,
                onStop: widget.onStop,
                voiceFirst: widget.voiceFirst,
                onStartRecording: _startRecording,
              ),
          ],
        );
      },
    );
  }
}
