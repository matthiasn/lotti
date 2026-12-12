import 'package:flutter/services.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/helpers/generated_prompt_summary.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/features/ai/ui/ai_response_card.dart';
import 'package:lotti/features/ai/ui/ai_response_summary_modal.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Specialized card for displaying AI-generated prompts (coding or image),
/// rendered on the shared [AiResponseCard] surface so a generated prompt reads
/// as the same kind of AI output as an analysis or summary.
///
/// Features:
/// - Brief summary visible by default
/// - Prominent copy button
/// - Expandable full prompt view
/// - Read-only (no editing)
/// - Read-aloud control beside the expanded copy button, when the host
///   supplies one ([readAloud])
/// - Supports both promptGeneration and imagePromptGeneration types
class GeneratedPromptCard extends StatefulWidget {
  const new(
    this.aiResponse, {
    this.framed = true,
    this.compact = false,
    this.readAloud,
    super.key,
  });

  final AiResponseEntry aiResponse;

  /// Whether to draw the AI card surface; see [AiResponseCard.framed].
  final bool framed;

  /// Keep copy available beside a single-line preview in a task recording.
  final bool compact;

  /// Builds the control that reads the full prompt aloud, shown beside the
  /// expanded view's copy button; none when null. The host supplies it
  /// because the voice lives in features ranked above this one.
  final Widget Function(String fullPrompt)? readAloud;

  // Static regex patterns compiled once for performance.
  // Public so they can be reused by other widgets (e.g., UnifiedAiProgressView).
  static final promptSectionRegex = RegExp(
    r'##\s*Prompt\s*\n+([\s\S]*)',
    caseSensitive: false,
  );

  @override
  State<GeneratedPromptCard> createState() => _GeneratedPromptCardState();
}

class _GeneratedPromptCardState extends State<GeneratedPromptCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _expandAnimation;
  bool _isExpanded = false;
  late String _summary;
  late String _fullPrompt;

  /// Returns true if this is an image prompt generation response
  bool get _isImagePrompt =>
      widget.aiResponse.data.type == AiResponseType.imagePromptGeneration;

  /// Resolves the title shown in the card header.
  ///
  /// When the response carries a `skillId` for a known built-in skill, use
  /// the skill's own name so sibling skills that share an [AiResponseType]
  /// (coding / design / research, all `promptGeneration`) get distinct
  /// titles. Falls back to the legacy localized type label.
  String _cardTitle(BuildContext context) {
    final skillId = widget.aiResponse.data.skillId;
    if (skillId != null) {
      final skill = findBuiltInSkill(skillId);
      if (skill != null) return skill.name;
    }
    return _isImagePrompt
        ? context.messages.imagePromptGenerationCardTitle
        : context.messages.promptGenerationCardTitle;
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: MotionDurations.medium2,
      vsync: this,
    );
    // Standard expand/collapse caret: collapsed → right (-0.25 turns
    // from the natural downward `LottiIcons.expand`), expanded → down.
    _rotationAnimation =
        Tween<double>(
          begin: -0.25,
          end: 0,
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: MotionCurves.standard,
          ),
        );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: MotionCurves.standard,
    );

    _parseContent();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(GeneratedPromptCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.aiResponse.meta.id != widget.aiResponse.meta.id ||
        oldWidget.aiResponse.data.response != widget.aiResponse.data.response) {
      _parseContent();
    }
  }

  void _parseContent() {
    final response = widget.aiResponse.data.response;

    // Parse the structured response format using static regex patterns
    // Expected format:
    // ## Summary
    // <summary text>
    //
    // ## Prompt
    // <full prompt>

    final promptMatch = GeneratedPromptCard.promptSectionRegex.firstMatch(
      response,
    );

    // Fallback: if no Summary section found, use first line as summary.
    // If no Prompt section found, use entire response as the prompt.
    // This handles malformed or non-standard AI responses gracefully.
    _summary = generatedPromptSummary(response);
    _fullPrompt = promptMatch?.group(1)?.trim() ?? response;
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  Future<void> _copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _fullPrompt));
    if (mounted) {
      context.showToast(
        tone: DesignSystemToastTone.success,
        title: _isImagePrompt
            ? context.messages.imagePromptGenerationCopiedSnackbar
            : context.messages.promptGenerationCopiedSnackbar,
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Keep the full horizontal target in the compact row while letting the
  /// padded text set its height. Card headers use one card inset on each side.
  static ButtonStyle _headerButtonStyle(
    DsTokens tokens, {
    bool compact = false,
  }) => IconButton.styleFrom(
    padding: EdgeInsets.symmetric(
      horizontal: tokens.spacing.step4,
      vertical: compact ? tokens.spacing.step3 : tokens.spacing.step4,
    ),
    minimumSize: Size.zero,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final bodyStyle = AiResponseCard.bodyStyle(context);
    final compact = widget.compact && !_isExpanded;
    final copy = IconButton(
      icon: Icon(LottiIcons.copy, color: ai.accent, size: IconSizes.s),
      style: _headerButtonStyle(tokens, compact: compact),
      tooltip: _isImagePrompt
          ? context.messages.imagePromptGenerationCopyTooltip
          : context.messages.promptGenerationCopyTooltip,
      onPressed: _copyToClipboard,
    );
    final icon = _isImagePrompt
        ? AiResponseType.imagePromptGeneration.icon
        : AiResponseType.promptGeneration.icon;
    if (compact) {
      return CompactAiResponseRow(
        icon: icon,
        label: _cardTitle(context),
        preview: _summary,
        copyAction: copy,
        onOpen: _toggleExpanded,
      );
    }
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        copy,
        // Expand/collapse button
        RotationTransition(
          turns: _rotationAnimation,
          child: IconButton(
            icon: Icon(
              LottiIcons.expand,
              color: ai.metaText,
              size: IconSizes.s,
            ),
            style: _headerButtonStyle(tokens),
            tooltip: _isImagePrompt
                ? context.messages.imagePromptGenerationExpandTooltip
                : context.messages.promptGenerationExpandTooltip,
            onPressed: _toggleExpanded,
          ),
        ),
      ],
    );
    return AiResponseCard(
      aiResponse: widget.aiResponse,
      framed: widget.framed,
      // Framed, the controls sit in the card's corner and the title row is
      // only as tall as its text, level with a sibling summary's title.
      // Unframed, the entry card is the frame and they ride in the row.
      header: Padding(
        padding: widget.framed
            ? EdgeInsetsDirectional.only(
                end: AiResponseCard.actionsReserve(tokens, count: 2),
                bottom: tokens.spacing.step2,
              )
            : EdgeInsets.zero,
        child: Row(
          children: [
            Icon(
              icon,
              color: ai.accent,
              size: IconSizes.s,
            ),
            SizedBox(width: tokens.spacing.step2),
            Expanded(
              child: Text(
                _cardTitle(context),
                style: tokens.typography.styles.subtitle.subtitle2.copyWith(
                  color: ai.accent,
                  fontWeight: tokens.typography.weight.semiBold,
                ),
              ),
            ),
            if (!widget.framed) actions,
          ],
        ),
      ),
      headerActions: widget.framed ? actions : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary (always visible)
          GestureDetector(
            onDoubleTap: () {
              ModalUtils.showSinglePageModal<void>(
                context: context,
                builder: (BuildContext _) {
                  return AiResponseSummaryModalContent(
                    widget.aiResponse,
                  );
                },
              );
            },
            child: SelectionArea(
              child: AgentMarkdownView(_summary, style: bodyStyle),
            ),
          ),
          // Expandable full prompt
          AnimatedBuilder(
            animation: _expandAnimation,
            builder: (context, child) {
              if (_expandAnimation.value == 0) {
                return const SizedBox.shrink();
              }
              return ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: _expandAnimation.value,
                  child: child,
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // One step either side of a hairline. A bare `Divider`
                // reserves 16 of height around its line, which with the gap
                // above it opened a hole under the summary.
                SizedBox(height: tokens.spacing.step3),
                Divider(height: 1, color: ai.rowBorder),
                SizedBox(height: tokens.spacing.step3),
                Row(
                  spacing: tokens.spacing.step2,
                  children: [
                    Expanded(
                      child: Text(
                        _isImagePrompt
                            ? context
                                  .messages
                                  .imagePromptGenerationFullPromptLabel
                            : context.messages.promptGenerationFullPromptLabel,
                        style: tokens.typography.styles.others.caption.copyWith(
                          color: ai.metaText,
                        ),
                      ),
                    ),
                    ?widget.readAloud?.call(_fullPrompt),
                    DesignSystemButton(
                      onPressed: _copyToClipboard,
                      leadingIcon: LottiIcons.copy,
                      label: _isImagePrompt
                          ? context.messages.imagePromptGenerationCopyButton
                          : context.messages.promptGenerationCopyButton,
                    ),
                  ],
                ),
                SizedBox(height: tokens.spacing.step2),
                // The full prompt sits on the raised AI surface: a quiet
                // inset that separates the copyable text from the summary.
                Container(
                  padding: EdgeInsets.all(tokens.spacing.step3),
                  decoration: BoxDecoration(
                    color: ai.backgroundRaised,
                    borderRadius: BorderRadius.circular(tokens.radii.m),
                    border: Border.all(color: ai.borderSoft),
                  ),
                  child: SelectionArea(
                    child: AgentMarkdownView(_fullPrompt, style: bodyStyle),
                  ),
                ),
                SizedBox(height: tokens.spacing.step2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
