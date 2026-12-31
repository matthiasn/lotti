import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kMinFlingVelocity;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/query/query_chat_pane.dart';
import 'package:lotti/features/design_system/components/navigation/resizable_divider.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/keyboard/ui/keyboard_focus_region.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the owning detail mounted while its discussion is open.
///
/// Two readable columns dock side by side; on a smaller host the chat is a
/// page of its own that slides in over the whole detail and back out. The
/// detail's parent never changes. Chat is reparented with its key when the
/// window changes mode, and its scroll bucket survives Close.
/// Closing unmounts chat so a hidden composer cannot consume another chat's
/// recording result. Drafts and running requests remain controller-owned.
class QueryCompanion extends ConsumerStatefulWidget {
  const new({
    required this.scope,
    required this.child,
    required this.entryViewBuilder,
    super.key,
  });

  final QueryScope scope;
  final Widget child;

  /// Builds the view of a source entry for the chat pane; see
  /// `QueryChatPane.entryViewBuilder`.
  final Widget Function(String entryId) entryViewBuilder;

  /// Whether the chat [context] is in lies over the page it belongs to, which
  /// is then not to be seen, instead of standing beside it.
  static bool isOverPage(BuildContext context) {
    RenderBox? companion;
    context.visitAncestorElements((element) {
      if (element.widget is! QueryCompanion) return true;
      companion = element.renderObject as RenderBox?;
      return false;
    });
    final width = companion?.size.width;
    return width != null && width < minimumDockedWidth(context);
  }

  /// Reuses the existing chat and detail reading measures at the active text
  /// scale. Hosts use the same budget before deciding to hide their task list.
  static double minimumDockedWidth(BuildContext context) =>
      minimumChatWidth(context) +
      kActionListContentMaxWidth * _textScale(context) +
      context.designTokens.spacing.step2;

  static double minimumChatWidth(BuildContext context) =>
      kAgentChatSheetWidth * _textScale(context);

  static double _textScale(BuildContext context) {
    final size =
        context.designTokens.typography.styles.body.bodySmall.fontSize!;
    return math.max(1, MediaQuery.textScalerOf(context).scale(size) / size);
  }

  @override
  ConsumerState<QueryCompanion> createState() => _QueryCompanionState();
}

class _QueryCompanionState extends ConsumerState<QueryCompanion>
    with SingleTickerProviderStateMixin {
  final GlobalKey<State<StatefulWidget>> _chatKey = GlobalKey();
  final _storage = PageStorageBucket();
  final _panelFocus = FocusNode(debugLabel: 'query-companion');

  /// Where the chat's page is: 0 off the trailing edge, 1 over the detail.
  /// The docked chat has no motion and ignores it.
  late final _page = AnimationController(
    vsync: this,
    duration: MotionDurations.medium2,
    value: ref.read(queryPaneOpenProvider(widget.scope)) ? 1 : 0,
  );
  FocusNode? _returnFocus;
  ChatRecorderController? _recorder;
  double _preferredWidth = kAgentChatSheetWidth;

  @override
  void dispose() {
    // Navigation away must not leave an invisible recording behind.
    if (_recorder != null) unawaited(_recorder!.cancel());
    _page.dispose();
    _panelFocus.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    final recorder = _recorder;
    _recorder = null;
    await recorder?.cancel();
    if (!mounted) return;
    ref.read(queryPaneOpenProvider(widget.scope).notifier).open = false;
    final restore = _returnFocus;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && restore?.context != null && restore!.canRequestFocus) {
        restore.requestFocus();
      }
    });
  }

  /// The iPhone's own way back: a drag from the leading edge takes the page
  /// with it. The route below cannot offer it while the chat holds its back.
  Widget _edgeSwipe(BuildContext context, double width) => Positioned(
    left: 0,
    top: 0,
    bottom: 0,
    width:
        MediaQuery.paddingOf(context).left + context.designTokens.spacing.step5,
    child: GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: (details) =>
          _page.value -= details.primaryDelta! / width,
      onHorizontalDragCancel: _page.forward,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity!;
        final back = velocity.abs() > kMinFlingVelocity
            ? velocity > 0
            : _page.value < .5;
        // Settles back unless the chat closes: with a source open, back leads
        // to the conversation.
        _page.forward();
        if (back) Navigator.maybePop(context);
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final open = ref.watch(queryPaneOpenProvider(widget.scope));
    ref.listen(queryPaneOpenProvider(widget.scope), (previous, next) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _page.value = next ? 1 : 0;
      } else {
        next ? _page.forward() : _page.reverse();
      }
      if (!next && previous == true) {
        final recorder = _recorder;
        _recorder = null;
        unawaited(recorder?.cancel());
      }
      if (next && previous != true) {
        _returnFocus = FocusManager.instance.primaryFocus;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && ref.read(queryPaneOpenProvider(widget.scope))) {
            _panelFocus.requestFocus();
          }
        });
      }
    });
    if (open) {
      _recorder = ref.watch(chatRecorderControllerProvider.notifier);
    }
    final tokens = context.designTokens;
    final platform = Theme.of(context).platform;
    return LayoutBuilder(
      builder: (context, constraints) {
        final docked =
            constraints.maxWidth >= QueryCompanion.minimumDockedWidth(context);
        final minimum = QueryCompanion.minimumChatWidth(context);
        final maximum = math.max(
          minimum,
          math.min(
            kUnifiedGoalsContentMaxWidth,
            constraints.maxWidth -
                (QueryCompanion.minimumDockedWidth(context) - minimum),
          ),
        );
        final width = _preferredWidth.clamp(minimum, maximum);
        final chat = KeyboardFocusRegion(
          debugLabel: 'task-query-chat',
          preferredFocusNode: _panelFocus,
          child: Focus(
            focusNode: _panelFocus,
            child: QueryChatPane(
              key: _chatKey,
              scope: widget.scope,
              onClose: _close,
              companion: docked,
              storageBucket: _storage,
              entryViewBuilder: widget.entryViewBuilder,
            ),
          ),
        );

        return ListenableBuilder(
          listenable: _page,
          builder: (context, _) => Stack(
            children: [
              Positioned.fill(
                right: open && docked ? width + tokens.spacing.step2 : 0,
                child: ExcludeFocus(
                  excluding: open && !docked,
                  child: ExcludeSemantics(
                    excluding: open && !docked,
                    child: widget.child,
                  ),
                ),
              ),
              if (docked ? open : !_page.isDismissed)
                Positioned.fill(
                  left: docked ? constraints.maxWidth - width : 0,
                  child: IgnorePointer(
                    // On its way out the page is only seen.
                    ignoring: !open,
                    child: FractionalTranslation(
                      translation: Offset(
                        docked
                            ? 0
                            : 1 - MotionCurves.standard.transform(_page.value),
                        0,
                      ),
                      child: RepaintBoundary(child: chat),
                    ),
                  ),
                ),
              if (open && !docked && platform == TargetPlatform.iOS)
                _edgeSwipe(context, constraints.maxWidth),
              if (open && docked)
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: width,
                  width: tokens.spacing.step2,
                  child: ResizableDivider(
                    currentValue: width,
                    minValue: minimum,
                    maxValue: maximum,
                    reverse: true,
                    onDrag: (delta) => setState(
                      () => _preferredWidth = (width + delta).clamp(
                        minimum,
                        maximum,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
