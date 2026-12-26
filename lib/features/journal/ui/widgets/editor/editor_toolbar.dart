// flutter_quill's API takes the SDK's own material types.
// ignore: deprecated_member_use, migrate_design_widgets
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/save_button_controller.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_tools.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/color.dart';
import 'package:material_ui/material_ui.dart';

/// The editor's formatting toolbar, shown while an entry is being edited.
///
/// Layout: formatting controls on the left and a pinned save button on the
/// right (always present while editing — quiet/disabled until there are unsaved
/// changes, then a clear accent). The formatting set is width-adaptive: when the
/// toolbar is wide enough ([fullToolbarMinWidth]) every control is shown inline;
/// on narrower widths it trims to the essentials plus a "…" overflow that opens
/// the advanced controls in a sheet. The whole bar animates open the first time
/// it appears.
class ToolbarWidget extends ConsumerWidget {
  const new({
    required this.controller,
    required this.entryId,
    super.key,
  });

  final QuillController controller;
  final String entryId;

  static const double height = 48;

  /// Above this content width the full formatting set fits inline, so the "…"
  /// overflow is dropped — on a roomy (desktop) editor every control is one
  /// click away. Measured: the full row needs ~870px, so 900 leaves a margin.
  static const double fullToolbarMinWidth = 900;

  /// At or below this content width the trailing save control drops its "Save"
  /// text and runs icon-only (the glyph it already carries), keeping its
  /// accessible name.
  ///
  /// On a phone the labelled pill costs roughly a formatting button's worth of
  /// width in a row that has none to give — the whole complaint behind the
  /// crowded mobile toolbar. Above this width the label is affordable and
  /// stays: an icon-only primary action is a worse control when there is room
  /// to name it.
  static const double compactActionsMaxWidth = 600;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(entryControllerProvider(entryId).notifier);
    const duration = Duration(milliseconds: 400);
    const curve = Curves.easeInOutQuint;

    final toolbar = FormattingToolbar(
      controller: controller,
      focusNode: notifier.focusNode,
      trailing: (compact) => _ToolbarActions(
        entryId: entryId,
        compact: compact,
      ),
    );
    if (notifier.animationCompleted) {
      return SizedBox(height: height, child: toolbar);
    }
    return toolbar
        .animate(onComplete: (_) => notifier.animationCompleted = true)
        .scaleY(
          duration: duration,
          curve: curve,
          begin: 0,
          end: 1,
          alignment: Alignment.topCenter,
        )
        .custom(
          duration: duration,
          curve: curve,
          builder: (context, value, child) =>
              SizedBox(height: height * value, child: child),
        );
  }
}

/// The formatting controls of a rich text [controller], for any editor: which
/// ones stand in the row follows its width, the rest are behind the "…".
class FormattingToolbar extends StatelessWidget {
  const new({
    required this.controller,
    required this.focusNode,
    this.trailing,
    super.key,
  });

  final QuillController controller;

  /// The editor's, which a pressed control hands the focus back to.
  final FocusNode focusNode;

  /// What is pinned at the end of the row, given whether it is narrow.
  final Widget Function(bool compact)? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;

    // The toolbar shares the editor card's surface so the strip and the text
    // area read as one continuous panel rather than a brighter bar bolted onto a
    // darker box (no brightness jump, no shadow, no divider — the icon row alone
    // signals the toolbar). QuillSimpleToolbar paints its own background, so this
    // colour is also threaded into each config.
    final toolbarColor = context.colorScheme.surface.brighten();

    return LayoutBuilder(
      builder: (context, constraints) {
        // Adaptive: show every control inline when there is room; only trim to
        // essentials + a "…" overflow on narrow widths where the full row would
        // clip.
        final showAll =
            constraints.maxWidth >= ToolbarWidget.fullToolbarMinWidth;

        return Material(
          // No elevation and no divider: the toolbar shares the editor card's
          // surface so the strip and the text area read as one continuous panel.
          color: toolbarColor,
          surfaceTintColor: Colors.transparent,
          child: SizedBox(
            height: ToolbarWidget.height,
            child: Row(
              children: [
                Expanded(
                  child: QuillSimpleToolbar(
                    controller: controller,
                    config: showAll
                        ? _fullConfig(
                            context,
                            controller,
                            focusNode.requestFocus,
                            tokens,
                            toolbarColor,
                          )
                        : _essentialsConfig(
                            focusNode.requestFocus,
                            tokens,
                            toolbarColor,
                          ),
                  ),
                ),
                if (!showAll)
                  _MoreFormattingButton(
                    controller: controller,
                    refocus: focusNode.requestFocus,
                  ),
                if (trailing case final trailing?) ...[
                  // A deterministic gap fences the discard/save pair off from the
                  // formatting controls so the pair reads as the pinned, primary
                  // cluster and an overshoot can't land on it (no orphan divider
                  // glyph).
                  SizedBox(width: tokens.spacing.step3),
                  trailing(
                    constraints.maxWidth <=
                        ToolbarWidget.compactActionsMaxWidth,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Shared button options for every config: brighten the icons toward white so
/// they are legible on the toolbar strip (low-vision), light a toggled-on
/// control teal so the active state is perceivable, and give code-block and
/// checklist distinct glyphs so they don't collide with inline code / the
/// bulleted list.
///
/// The selected state carries the *ink* token, never the accent: Quill renders
/// a toggled-on control as an `IconButton.filled`, whose disc is already the
/// accent. Painting the glyph with the accent too made every active control
/// (the bulleted/numbered list above all) a solid teal disc with no readable
/// glyph — teal on teal. Both the fill and the glyph are pinned to tokens here
/// rather than left to `colorScheme`, so the pair stays a deliberate contrast
/// pair in light and dark alike.
///
/// `color` *and* `style` both carry the ink on purpose. Quill's icon buttons
/// take the foreground from `style`, but the header-style buttons paint their
/// text glyph straight from `iconButtonSelectedData.color` — setting only one
/// of the two leaves the other family invisible when active.
QuillSimpleToolbarButtonOptions _buttonOptions(
  VoidCallback refocus,
  DsTokens tokens,
) {
  final activeInk = tokens.colors.text.onInteractiveAlert;
  return QuillSimpleToolbarButtonOptions(
    base:
        QuillToolbarBaseButtonOptions<
          dynamic,
          QuillToolbarBaseButtonExtraOptions
        >(
          afterButtonPressed: refocus,
          iconTheme: QuillIconTheme(
            iconButtonUnselectedData: IconButtonData(
              color: tokens.colors.text.highEmphasis,
            ),
            iconButtonSelectedData: IconButtonData(
              color: activeInk,
              style: legacy.IconButton.styleFrom(
                backgroundColor: tokens.colors.interactive.enabled,
                foregroundColor: activeInk,
              ),
            ),
          ),
        ),
    codeBlock: const QuillToolbarToggleStyleButtonOptions(
      iconData: LottiIcons.code,
    ),
    toggleCheckList: const QuillToolbarToggleCheckListButtonOptions(
      iconData: LottiIcons.checkAll,
    ),
  );
}

/// The full formatting set, shown inline when the toolbar is wide enough.
QuillSimpleToolbarConfig _fullConfig(
  BuildContext context,
  QuillController controller,
  VoidCallback refocus,
  DsTokens tokens,
  Color toolbarColor,
) {
  return QuillSimpleToolbarConfig(
    toolbarSize: 44,
    toolbarSectionSpacing: 0,
    toolbarIconAlignment: WrapAlignment.start,
    color: toolbarColor,
    multiRowsDisplay: false,
    // Hidden everywhere (rarely used in notes).
    showUndo: false,
    showRedo: false,
    showFontFamily: false,
    showFontSize: false,
    showUnderLineButton: false,
    showSubscript: false,
    showSuperscript: false,
    showIndent: false,
    showLeftAlignment: false,
    showCenterAlignment: false,
    showRightAlignment: false,
    showJustifyAlignment: false,
    showSearchButton: false,
    // Glyph buttons (N / H1 / H2 / H3), not the default dropdown. The dropdown
    // paints a full word ("Normal") inside a fixed 44px icon button, so it
    // clips to "Nor▸" at every toolbar width — a truncation no amount of room
    // fixes. The glyph row is legible and costs no more space here.
    headerStyleType: HeaderStyleType.buttons,
    customButtons: [
      QuillToolbarCustomButtonOptions(
        icon: const Icon(LottiIcons.divider),
        tooltip: context.messages.editorInsertDivider,
        onPressed: () => insertDividerEmbed(controller),
      ),
    ],
    buttonOptions: _buttonOptions(refocus, tokens),
  );
}

/// The essential, always-visible formatting controls.
QuillSimpleToolbarConfig _essentialsConfig(
  VoidCallback refocus,
  DsTokens tokens,
  Color toolbarColor,
) {
  return QuillSimpleToolbarConfig(
    toolbarSize: 44,
    toolbarSectionSpacing: 0,
    toolbarIconAlignment: WrapAlignment.start,
    color: toolbarColor,
    multiRowsDisplay: false,
    // Everything else lives behind the "…" overflow.
    showUndo: false,
    showRedo: false,
    showFontFamily: false,
    showFontSize: false,
    showColorButton: false,
    showBackgroundColorButton: false,
    showUnderLineButton: false,
    showStrikeThrough: false,
    showInlineCode: false,
    showClearFormat: false,
    showSubscript: false,
    showSuperscript: false,
    showCodeBlock: false,
    showQuote: false,
    // The header control moves into the "…" sheet on narrow widths. It is the
    // widest formatting control and the least used of the essentials, so it is
    // the right thing to spend first when the row has no room.
    showHeaderStyle: false,
    showIndent: false,
    showLeftAlignment: false,
    showCenterAlignment: false,
    showRightAlignment: false,
    showJustifyAlignment: false,
    showSearchButton: false,
    buttonOptions: _buttonOptions(refocus, tokens),
  );
}

/// The advanced formatting controls, surfaced in the "…" overflow sheet.
QuillSimpleToolbarConfig _advancedConfig(
  BuildContext context,
  QuillController controller,
  VoidCallback refocus,
  DsTokens tokens,
  Color toolbarColor,
) {
  return QuillSimpleToolbarConfig(
    toolbarSize: 44,
    toolbarSectionSpacing: 0,
    color: toolbarColor,
    // Hidden everywhere / already inline.
    showUndo: false,
    showRedo: false,
    showBoldButton: false,
    showItalicButton: false,
    showUnderLineButton: false,
    // Displaced from the narrow inline row (see `_essentialsConfig`), so the
    // sheet is where it lives — as glyph buttons, never the clipping dropdown.
    headerStyleType: HeaderStyleType.buttons,
    showListNumbers: false,
    showListBullets: false,
    showListCheck: false,
    showLink: false,
    showFontFamily: false,
    showFontSize: false,
    showSubscript: false,
    showSuperscript: false,
    showIndent: false,
    showSearchButton: false,
    customButtons: [
      QuillToolbarCustomButtonOptions(
        icon: const Icon(LottiIcons.divider),
        tooltip: context.messages.editorInsertDivider,
        onPressed: () => insertDividerEmbed(controller),
      ),
    ],
    buttonOptions: _buttonOptions(refocus, tokens),
  );
}

/// The "…" button that opens the advanced-formatting sheet.
class _MoreFormattingButton extends StatelessWidget {
  const new({
    required this.controller,
    required this.refocus,
  });

  final QuillController controller;
  final VoidCallback refocus;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return IconButton(
      icon: const Icon(LottiIcons.more),
      color: tokens.colors.text.mediumEmphasis,
      tooltip: context.messages.editorMoreFormatting,
      padding: EdgeInsets.zero,
      // No `VisualDensity.compact` here: the tight constraints below already
      // pin the box to _trailingControlSize with no slack around the glyph,
      // and the density adjustment on top of them shaved the tap target to
      // 40px — under the accessible floor the rest of the row keeps.
      constraints: const BoxConstraints.tightFor(
        width: _trailingControlSize,
        height: _trailingControlSize,
      ),
      onPressed: () {
        final toolbarColor = context.colorScheme.surface.brighten();
        showModalBottomSheet<void>(
          context: context,
          backgroundColor: toolbarColor,
          showDragHandle: true,
          builder: (sheetContext) => SafeArea(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.step4),
              child: QuillSimpleToolbar(
                controller: controller,
                config: _advancedConfig(
                  sheetContext,
                  controller,
                  refocus,
                  tokens,
                  toolbarColor,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Size for the trailing icon controls (discard, more) — matches the formatting
/// buttons' `toolbarSize` so the whole row shares one tap-target rhythm and the
/// controls don't float in oversized 48px boxes.
const double _trailingControlSize = 44;

/// The pinned trailing cluster: a discard control that appears only when there
/// are unsaved changes, followed by the always-present save control.
///
/// The discard slot is reserved (a fixed-width box) in both states so the
/// toolbar never reflows the moment editing begins — only the icon inside it
/// appears/disappears. A single watch of the save state drives both controls.
class _ToolbarActions extends ConsumerWidget {
  const new({required this.entryId, required this.compact});

  final String entryId;

  /// Narrow-toolbar mode: the save control runs icon-only.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unsaved =
        ref.watch(saveButtonControllerProvider(entryId)).value ?? false;
    final tokens = context.designTokens;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Reserved, fixed-width discard slot. Discarding only makes sense when
        // there are edits to throw away, but reserving the width in both states
        // keeps the formatting controls from shifting when editing begins. The
        // slot matches the formatting buttons' 44px size (a comfortable tap
        // target) with a compact icon button so the X sits tight to Save rather
        // than floating in a wide, centred box.
        SizedBox(
          width: _trailingControlSize,
          child: unsaved
              ? IconButton(
                  icon: const Icon(LottiIcons.close),
                  color: tokens.colors.text.mediumEmphasis,
                  tooltip: context.messages.editorDiscardChanges,
                  padding: EdgeInsets.zero,
                  // See _MoreFormattingButton: the tight constraints alone
                  // give the 44px target; adding a density adjustment on top
                  // shrinks it below the accessible floor.
                  constraints: const BoxConstraints.tightFor(
                    width: _trailingControlSize,
                    height: _trailingControlSize,
                  ),
                  onPressed: () => ref
                      .read(entryControllerProvider(entryId).notifier)
                      .discard(),
                )
              : null,
        ),
        Padding(
          // No leading inset: the discard slot's own padding already spaces the
          // save off the X, so they read as one tight pair. The trailing inset
          // (== the card's corner radius) keeps the pill clear of the rounded
          // corner instead of pinching it.
          padding: EdgeInsets.only(right: tokens.spacing.step4),
          child: _ToolbarSaveButton(
            entryId: entryId,
            unsaved: unsaved,
            compact: compact,
          ),
        ),
      ],
    );
  }
}

/// Pinned save control: always present while editing, quiet/disabled until there
/// are unsaved changes, then a clear accent.
class _ToolbarSaveButton extends ConsumerWidget {
  const new({
    required this.entryId,
    required this.unsaved,
    required this.compact,
  });

  final String entryId;
  final bool unsaved;

  /// Narrow-toolbar mode: render the glyph alone, with the label carried as the
  /// button's accessible name instead of as visible text.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;

    // A persistent pill container with an always-visible outline (matching the
    // button's corner radius) gives the control a perceivable shape in BOTH
    // states. So the clean→dirty change is figure-ground (the outline fills with
    // teal) plus a leading save glyph — never carried by the teal hue alone, and
    // the clean state never has a near-invisible (1:1) boundary. The small size
    // keeps the pill clear of the panel frame (a medium pill nearly filled the
    // toolbar height and crowded the top/right border).
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radii.l),
        border: Border.all(
          color: unsaved ? Colors.transparent : tokens.colors.text.lowEmphasis,
        ),
      ),
      child: DesignSystemButton(
        // Icon-only on a narrow toolbar. The empty label hides the text; the
        // semantics label keeps the control named for assistive tech, and the
        // glyph is the same one the labelled state already leads with, so the
        // two states read as one control at different widths.
        label: compact ? '' : context.messages.saveLabel,
        semanticsLabel: context.messages.saveLabel,
        // Always present (greyed when clean) so the chip keeps a fixed width and
        // the narrow toolbar never reflows between clean and dirty states.
        leadingIcon: LottiIcons.save,
        // null onPressed → the button renders its disabled (quiet) state.
        onPressed: unsaved
            ? () {
                ref.read(saveButtonControllerProvider(entryId).notifier).save();
                FocusManager.instance.primaryFocus?.unfocus();
              }
            : null,
      ),
    );
  }
}
