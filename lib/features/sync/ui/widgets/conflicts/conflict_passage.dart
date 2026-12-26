import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/text_viewer_widget.dart';
import 'package:lotti/features/sync/state/conflict_passages.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_device.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_swap.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// What other versions have in the place of a passage of the merged text, one
/// tap away: another wording to swap in, a passage to add where the text has
/// none, or none, to leave out the one it has.
class ConflictOtherPassage extends StatelessWidget {
  const new({
    required this.passages,
    required this.value,
    required this.taken,
    required this.sources,
    required this.onTap,
    super.key,
  });

  final TextPassages passages;
  final PassageValue value;

  /// What the merged text has there.
  final PassageValue taken;
  final List<ConflictSource> sources;

  /// `null` on a page for reading only.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final (passage, shown) = (value.passage, taken.passage);
    if (passage == null) {
      final label = messages.conflictPassageLeaveOut;
      final place = _placeOf(context, taken);
      return ConflictNamedPill(
        place: place,
        pill: onTap == null
            ? null
            : ConflictSwapPill(
                icon: LottiIcons.close,
                label: label,
                semanticsLabel: '$label: ${shown!.text}, $place',
                onTap: onTap,
              ),
      );
    }
    final drawn = IgnorePointer(
      child: ConflictFormattedText(passage.entryText),
    );
    if (shown == null) {
      final place = _placeOf(context, value);
      return ConflictSwapBlock(
        source: place,
        semanticsLabel: onTap == null
            ? '${passage.text}, $place'
            : '${messages.conflictPassageAdd}: ${passage.text}, $place',
        isAddition: true,
        isAbsent: true,
        onTap: onTap,
        child: passage.text.isEmpty
            ? drawn
            : ConflictOtherText([(passage.text, false)]),
      );
    }
    final names = sources.namesOf(value.versions);
    final words = passages.wordsOf(passage, against: shown);
    return ConflictSwapBlock(
      source: sources.labelOf(value.versions),
      semanticsLabel: onTap == null
          ? '${passage.text}, $names'
          : messages.conflictSwapSemantics(
              messages.conflictPassage,
              passage.text,
              names,
            ),
      note: textFormattingDiffers(passage.entryText, shown.entryText)
          ? messages.conflictFormattingDiffers
          : null,
      onTap: onTap,
      // The same words: only drawn does the difference show.
      child: passage.hasWordsOf(shown)
          ? drawn
          : ConflictOtherText(
              words == null
                  ? [(passage.text, false)]
                  : markDifferences(passage.text, words),
            ),
    );
  }

  /// Which devices have [value] in this place. Others can have it in another.
  String _placeOf(BuildContext context, PassageValue value) {
    final messages = context.messages;
    final group = value.versions;
    return (passages.isElsewhere(value)
        ? messages.conflictPassageHereOn
        : messages.conflictPassageOnlyOn)(
      (group.length == 1
              ? sources[group.single].kind
              : ConflictDeviceKind.named)
          .name,
      sources.namesOf(group),
    );
  }
}

/// A text, or a piece of one, with its formatting.
class ConflictFormattedText extends StatelessWidget {
  const new(this.text, {this.numbers = const {}, super.key});

  final EntryText? text;

  /// How far a numbered list has counted that the piece goes on with.
  final Map<int, int> numbers;

  @override
  Widget build(BuildContext context) => TextViewerWidget(
    entryText: text,
    numbers: numbers,
    maxHeight: double.infinity,
  );
}
