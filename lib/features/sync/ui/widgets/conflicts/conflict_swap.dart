import 'package:lotti/features/design_system/components/ds_dashed_border.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/title_diff.dart';
import 'package:material_ui/material_ui.dart';

/// Above this text size each value of the merged entry takes a line of its
/// own.
const conflictStackedTextScale = 1.3;

bool conflictStacksValues(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > conflictStackedTextScale;

/// What another version says in the place of a part of the merged entry,
/// one tap away: the arrows, the value and where it comes from. Without
/// [onTap] it is there to read only.
class ConflictSwapBlock extends StatelessWidget {
  const new({
    required this.child,
    required this.source,
    required this.semanticsLabel,
    required this.onTap,
    this.note,
    this.isAddition = false,
    this.isAbsent = false,
    super.key,
  });

  final Widget child;

  /// The device, and the time of its edit.
  final String source;
  final String semanticsLabel;
  final VoidCallback? onTap;

  /// What cannot be told from [child], such as that its formatting differs.
  final String? note;

  /// Whether a tap adds [child] instead of swapping it in.
  final bool isAddition;

  /// Whether the entry has nothing in this place: a frame instead of a block.
  final bool isAbsent;

  /// What the block takes of its width beside [child].
  static double chromeWidth(BuildContext context) =>
      3 * context.designTokens.spacing.step4 + IconSizes.s;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final colors = tokens.colors;
    final caption = tokens.typography.styles.others.caption;
    final block = Semantics(
      button: onTap != null,
      label: [semanticsLabel, ?note].join('. '),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: isAbsent ? Colors.transparent : colors.surface.enabled,
        borderRadius: BorderRadius.circular(tokens.radii.m),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: colors.surface.hover,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: spacing.step9),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.step4,
                vertical: spacing.step3,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (onTap != null) ...[
                    _SwapGlyph(
                      isAddition ? LottiIcons.add : LottiIcons.compare,
                    ),
                    SizedBox(width: spacing.step4),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        child,
                        SizedBox(height: spacing.step1),
                        if (note case final note?)
                          Text(
                            note,
                            style: caption.copyWith(
                              color: colors.text.mediumEmphasis,
                            ),
                          ),
                        Text(
                          source,
                          style: caption.copyWith(
                            color: colors.text.lowEmphasis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!isAbsent) return block;
    return DsDashedBorder(
      color: colors.text.lowEmphasis,
      radius: tokens.radii.m,
      child: block,
    );
  }
}

/// [ConflictSwapBlock] for a short value, in line with the value it replaces,
/// or for leaving a passage out; its device stands beside it.
class ConflictSwapPill extends StatelessWidget {
  const new({
    required this.label,
    required this.semanticsLabel,
    required this.onTap,
    this.icon = LottiIcons.compare,
    super.key,
  });

  final String label;
  final String semanticsLabel;
  final VoidCallback? onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final radius = BorderRadius.circular(tokens.radii.badgesPills);
    return Semantics(
      button: onTap != null,
      label: semanticsLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            // The target; the pill drawn in it is smaller.
            constraints: BoxConstraints(minHeight: spacing.step9),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              child: Ink(
                decoration: BoxDecoration(
                  color: tokens.colors.surface.enabled,
                  borderRadius: radius,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.step4,
                  vertical: spacing.step3,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onTap != null) ...[
                      _SwapGlyph(icon),
                      SizedBox(width: spacing.step2),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: tokens.typography.styles.others.caption.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A [ConflictSwapPill] with the device it is about, which the pill already
/// says to a screen reader.
class ConflictNamedPill extends StatelessWidget {
  const new({required this.pill, required this.place, super.key});

  /// `null` where there is nothing to tap.
  final ConflictSwapPill? pill;
  final String place;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: spacing.step3,
      children: [
        ?pill,
        ExcludeSemantics(
          excluding: pill != null,
          child: Padding(
            // Where it has to wrap below the pill.
            padding: EdgeInsets.symmetric(vertical: spacing.step2),
            child: Text(
              place,
              style: tokens.typography.styles.others.caption.copyWith(
                color: tokens.colors.text.lowEmphasis,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SwapGlyph extends StatelessWidget {
  const new(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Icon(
    icon,
    size: IconSizes.s,
    color: context.designTokens.colors.interactive.enabled,
  );
}

/// A text of another version, in runs: what the merged entry does not say is
/// heavier than what they share.
class ConflictOtherText extends StatelessWidget {
  const new(this.runs, {super.key});

  final List<(String text, bool differs)> runs;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final style = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final heavy = style.copyWith(
      fontWeight: tokens.typography.weight.semiBold,
      color: tokens.colors.text.highEmphasis,
    );
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (final (text, differs) in runs)
            TextSpan(text: text, style: differs ? heavy : null),
        ],
      ),
    );
  }
}

/// [text] cut into the runs [segments] — its own side of a word diff — mark
/// as shared or not, with its line breaks, which the diff does not keep.
List<(String text, bool differs)> markDifferences(
  String text,
  List<TitleDiffSegment> segments,
) {
  final words = RegExp(r'\S+').allMatches(text).toList();
  final runs = <(String, bool)>[];
  var word = 0;
  for (final segment in segments) {
    // Words only the other side has stand in the diff, not in the text.
    if (segment.kind == TitleDiffKind.removed) continue;
    final next = word + segment.text.split(' ').length;
    final run = text.substring(
      word == 0 ? 0 : words[word].start,
      next < words.length ? words[next].start : text.length,
    );
    final differs = segment.kind != TitleDiffKind.common;
    if (runs.isNotEmpty && runs.last.$2 == differs) {
      runs.last = (runs.last.$1 + run, differs);
    } else {
      runs.add((run, differs));
    }
    word = next;
  }
  return runs;
}
