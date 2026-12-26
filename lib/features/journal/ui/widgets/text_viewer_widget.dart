import 'package:delta_markdown/delta_markdown.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_quill/flutter_quill.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_styles.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_tools.dart';
import 'package:lotti/features/journal/ui/widgets/editor/embed_builders.dart';
import 'package:material_ui/material_ui.dart';

/// Read-only renderer for an entry's rich text: builds a scrollable Quill
/// editor in `readOnly` mode (capped at `maxHeight`) from the entry's stored
/// Quill JSON, falling back to markdown/plain text when no delta is present.
///
/// Use `TextViewerWidgetNonScrollable` instead for list cards, where a fixed
/// height with a fade-out is wanted rather than internal scrolling.
class TextViewerWidget extends StatefulWidget {
  const new({
    required this.entryText,
    required this.maxHeight,
    this.numbers = const {},
    super.key,
  });

  final EntryText? entryText;
  final double maxHeight;

  /// How far a numbered list has counted by level, for a text that goes on
  /// with one.
  final Map<int, int> numbers;

  @override
  State<TextViewerWidget> createState() => _TextViewerWidgetState();
}

class _TextViewerWidgetState extends State<TextViewerWidget> {
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();

  /// The viewer as it was built, kept while it would be the same: reading and
  /// laying out a long text again takes time.
  Widget? _viewer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _viewer = null;
  }

  @override
  void didUpdateWidget(TextViewerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entryText != widget.entryText ||
        oldWidget.maxHeight != widget.maxHeight ||
        !mapEquals(oldWidget.numbers, widget.numbers)) {
      _viewer = null;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _viewer ??= _build(context);

  Widget _build(BuildContext context) {
    final serializedQuill = widget.entryText?.quill;
    final markdown =
        widget.entryText?.markdown ?? widget.entryText?.plainText ?? '';
    final quill = serializedQuill ?? markdownToDelta(markdown);
    final controller = makeController(serializedQuill: quill)..readOnly = true;

    return LimitedBox(
      maxHeight: widget.maxHeight,
      child: QuillEditor(
        controller: controller,
        scrollController: _scrollController,
        focusNode: _focusNode,
        config: QuillEditorConfig(
          embedBuilders: const [
            DividerEmbedBuilder(),
            ImageEmbedBuilder(),
          ],
          unknownEmbedBuilder: const UnknownEmbedBuilder(),
          // Quill's own numbers, counted from where the list was left.
          // ignore: experimental_member_use
          customLeadingBlockBuilder: (node, config) {
            if (node.documentOffset == 0 && widget.numbers.isNotEmpty) {
              config.indentLevelCounts
                ..clear()
                ..addAll(widget.numbers);
            }
            return null;
          },
          customStyles: customEditorStyles(
            themeData: Theme.of(context),
            tokens: context.designTokens,
          ),
        ),
      ),
    );
  }
}
