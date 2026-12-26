import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/task_list_items/design_system_priority_glyph.dart';
import 'package:lotti/features/design_system/components/task_list_items/design_system_task_list_item.dart';
import 'package:lotti/features/design_system/components/task_list_items/design_system_task_status_glyph.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/ui/widgets/text_viewer_widget.dart';
import 'package:lotti/features/labels/ui/widgets/label_chip.dart';
import 'package:lotti/features/sync/state/conflict_decision.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflict_detail_shared.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_device.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_field_value.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_swap.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_text_editing.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/seen_region.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/category_color.dart';
import 'package:material_ui/material_ui.dart';

/// Where a version comes from, as the page names it: its device, told apart
/// by the time when both have the same name, and that time.
typedef ConflictSource = ({
  ConflictDevice device,
  ConflictDeviceKind kind,
  String name,
  String time,
});

extension ConflictSourceLabel on ConflictSource {
  /// "Mission Control Mac, 10:19".
  String get label => name.endsWith(time) ? name : '$name, $time';
}

/// The width of the other version's values beside the card.
const double _otherColumnWidth = 304;

/// The short values of an entry, in the order the card shows them.
const List<EntryField> _valueFields = [
  EntryField.status,
  EntryField.priority,
  EntryField.dueDate,
  EntryField.estimate,
  EntryField.starred,
  EntryField.private,
  EntryField.flag,
  EntryField.dateFrom,
  EntryField.dateTo,
  EntryField.audioDuration,
];

/// The entry exactly as a save writes it ([ConflictDecision.merged]), with
/// what the other version says beside — on a phone below — every part that
/// differs.
class MergedEntryCard extends ConsumerWidget {
  const new({
    required this.decision,
    required this.sources,
    required this.isWide,
    required this.onPick,
    required this.onSeen,
    required this.regions,
    this.textActions,
    super.key,
  });

  final ConflictDecision decision;
  final Map<ConflictSide, ConflictSource> sources;

  /// Whether the other values stand in a column of their own.
  final bool isWide;

  /// Takes a part from the other version; `null` on a page for reading only.
  final void Function(EntryField field, ConflictSide side)? onPick;
  final void Function(Set<EntryField> fields) onSeen;

  final SeenRegions<EntryField> regions;

  /// Editing the text and keeping both; `null` on a page for reading only.
  final ConflictTextActions? textActions;

  JournalEntity get _entity => decision.merged;

  FieldDiff? _diffOf(EntryField field) =>
      decision.question == ConflictQuestion.parts
      ? decision.diff.fields.firstWhereOrNull((d) => d.field == field)
      : null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final parts = _parts(context, ref);
    final inset = isWide ? spacing.step6 : spacing.step5;
    final edge = isWide ? inset : spacing.step4;
    final rows = Padding(
      // The target of a text button brings its own room.
      padding: EdgeInsets.only(
        top: edge,
        bottom: parts.lastOrNull?.below == null ? edge : 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, part) in parts.indexed) ...[
            // A line to tap keeps its distance by the height of its target.
            if (i > 0 && part.inline == null && parts[i - 1].inline == null)
              SizedBox(height: spacing.step3),
            _region(part, _row(context, part, inset)),
          ],
        ],
      ),
    );
    final card = BoxDecoration(
      color: tokens.colors.background.level02,
      borderRadius: BorderRadius.circular(tokens.radii.l),
    );
    if (!isWide) return DecoratedBox(decoration: card, child: rows);
    return Stack(
      children: [
        // The card lies under the rows, so that each part lines up with the
        // values beside it.
        Positioned.fill(
          right: _otherColumnWidth + spacing.step6,
          child: DecoratedBox(decoration: card),
        ),
        rows,
      ],
    );
  }

  Widget _region(_Part part, Widget child) => part.fields.isEmpty
      ? child
      : regions.region(
          fields: part.fields,
          isSeen: part.fields.every(decision.seen.contains),
          onSeen: onSeen,
          child: child,
        );

  Widget _row(BuildContext context, _Part part, double inset) {
    final spacing = context.designTokens.spacing;
    final shown = Align(
      alignment: AlignmentDirectional.centerStart,
      child: part.shown,
    );
    final below = part.below;
    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: inset),
              child: below == null
                  ? shown
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [shown, below],
                    ),
            ),
          ),
          SizedBox(width: spacing.step6),
          SizedBox(width: _otherColumnWidth, child: _beside(context, part)),
        ],
      );
    }
    // The room a target has around its pill, also on a line of its own.
    final inlineShown = Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.step3),
      child: part.shown,
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: part.inline == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                shown,
                for (final other in part.others) ...[
                  SizedBox(height: spacing.step3),
                  other,
                ],
                ?below,
              ],
            )
          : conflictStacksValues(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [inlineShown, part.inline!],
            )
          : Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: spacing.step3,
              children: [inlineShown, part.inline!],
            ),
    );
  }

  /// The other values of [part] in their column, short ones two to a line.
  Widget _beside(BuildContext context, _Part part) {
    final gap = context.designTokens.spacing.step3;
    final inPairs = part.others.length > 1 && part.fitsInPairs;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final other in part.others)
          SizedBox(
            width: inPairs ? _pairWidth(context) : _otherColumnWidth,
            child: other,
          ),
      ],
    );
  }

  double _pairWidth(BuildContext context) =>
      (_otherColumnWidth - context.designTokens.spacing.step3) / 2;

  /// Whether the longest word of every one of [values] fits a block of half
  /// the column: a German "Fälligkeitsdatum" does not.
  bool _fitInPairs(BuildContext context, Iterable<String> values) {
    final room = _pairWidth(context) - ConflictSwapBlock.chromeWidth(context);
    return values.every((value) {
      final painter = TextPainter(
        text: TextSpan(
          text: value,
          style: context.designTokens.typography.styles.body.bodySmall,
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final fits = painter.minIntrinsicWidth <= room;
      painter.dispose();
      return fits;
    });
  }

  List<_Part> _parts(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final entity = _entity;
    final categoryId = entity.meta.categoryId;
    final title = entryFieldValue(EntryField.title, entity) ?? '';
    final hasBody = entryFieldValue(EntryField.body, entity) != null;
    final titleDiff = _diffOf(EntryField.title);
    final bodyDiff = _diffOf(EntryField.body);
    final muted = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.lowEmphasis,
    );
    final headline = title.isNotEmpty
        ? title
        : titleDiff == null && !hasBody && bodyDiff == null
        // A measurement, say, has neither name nor text.
        ? conflictEntryTypeLabel(entity, messages)
        : null;

    return [
      if (_diffOf(EntryField.category) != null)
        _valuePart(context, ref, EntryField.category, _category(context, ref))
      else if (categoryId != null)
        _Part(shown: _category(context, ref)),
      if (headline != null || titleDiff != null)
        _Part(
          fields: {if (titleDiff != null) EntryField.title},
          shown: Semantics(
            header: true,
            child: Text(
              headline ?? messages.conflictListTextMissing,
              style: headline == null
                  ? muted
                  : (isWide
                            ? tokens.typography.styles.heading.heading2
                            : tokens.typography.styles.heading.heading3)
                        .copyWith(color: tokens.colors.text.highEmphasis),
            ),
          ),
          others: [
            if (titleDiff != null)
              _otherText(
                context,
                ref,
                EntryField.title,
                _otherSide(EntryField.title),
                diff: titleDiff,
              ),
          ],
        ),
      ..._values(context, ref),
      if (_diffOf(EntryField.labels) case final labels?)
        _Part(
          fields: const {EntryField.labels},
          shown: _labels(context, ref),
          others: [_otherValue(context, ref, labels.field)],
        )
      else if (entryFieldValue(EntryField.labels, entity) != null)
        _Part(shown: _labels(context, ref)),
      if (hasBody || bodyDiff != null || decision.editedText != null)
        _bodyPart(context, ref, bodyDiff, hasBody: hasBody, muted: muted),
    ];
  }

  /// The text: that of a version with the other one's beside it, both, or
  /// what the user makes of them.
  _Part _bodyPart(
    BuildContext context,
    WidgetRef ref,
    FieldDiff? diff, {
    required bool hasBody,
    required TextStyle muted,
  }) {
    final messages = context.messages;
    final isEdited = decision.editedText != null;
    final canEdit =
        decision.question == ConflictQuestion.parts &&
        (diff != null || isEdited);
    final actions = canEdit ? textActions : null;
    final editor = actions?.editor;
    final other = _otherSide(EntryField.body);
    final text = editor != null
        ? ConflictTextField(
            editor: editor,
            scrollController: actions!.scrollController,
            label: conflictPartLabel(
              EntryField.body,
              messages,
              isTask: _entity is Task,
            ),
          )
        : hasBody
        ? _FormattedText(entity: _entity)
        : Text(messages.conflictListTextMissing, style: muted);
    return _Part(
      fields: {if (diff != null) EntryField.body},
      shown: isEdited && editor == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: context.designTokens.spacing.step2,
              children: [
                text,
                Text(
                  messages.conflictEditedByYou,
                  style: _captionStyle(context),
                ),
              ],
            )
          : text,
      others: !canEdit
          ? const []
          : editor != null
          ? [
              if (decision.pair.sideOf(other).entryText case final text?
                  when text.plainText.trim().isNotEmpty)
                _otherText(
                  context,
                  ref,
                  EntryField.body,
                  other,
                  diff: diff,
                  onAdd: () => editor.add(text),
                ),
            ]
          : decision.usesBothTexts
          ? const []
          : [
              // Where the versions say the same by now, one is enough.
              if (isEdited && diff != null)
                _otherText(
                  context,
                  ref,
                  EntryField.body,
                  decision.sideOf(EntryField.body),
                  diff: diff,
                ),
              _otherText(context, ref, EntryField.body, other, diff: diff),
            ],
      below: actions == null
          ? null
          : ConflictTextButtons(
              actions: actions,
              canUseBoth: !isEdited && decision.canUseBothTexts,
              usesBoth: decision.usesBothTexts,
            ),
    );
  }

  /// The short values: the ones that differ each with the other value, and
  /// the ones both share in between. Beside a column they are all one line.
  List<_Part> _values(BuildContext context, WidgetRef ref) {
    final spacing = context.designTokens.spacing;
    Widget wrap(List<Widget> pills) => conflictStacksValues(context)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: spacing.step2,
            children: pills,
          )
        : Wrap(
            spacing: spacing.step2,
            runSpacing: spacing.step2,
            children: pills,
          );

    final shown = [
      for (final field in _valueFields)
        if (_diffOf(field) != null || _shows(field)) field,
    ];
    if (shown.isEmpty) return const [];
    if (isWide) {
      final differing = [
        for (final field in shown)
          if (_diffOf(field) != null) field,
      ];
      return [
        _Part(
          fields: differing.toSet(),
          fitsInPairs: _fitInPairs(context, [
            for (final field in differing)
              conflictPartValue(
                context,
                ref,
                field,
                entryFieldValue(
                  field,
                  decision.pair.sideOf(_otherSide(field)),
                ),
              ),
          ]),
          shown: wrap([for (final field in shown) _pill(context, ref, field)]),
          others: [
            for (final field in differing) _otherValue(context, ref, field),
          ],
        ),
      ];
    }
    final parts = <_Part>[];
    var shared = <Widget>[];
    void flush() {
      if (shared.isNotEmpty) parts.add(_Part(shown: wrap(shared)));
      shared = [];
    }

    for (final field in shown) {
      final pill = _pill(context, ref, field);
      if (_diffOf(field) == null) {
        shared.add(pill);
      } else {
        flush();
        parts.add(_valuePart(context, ref, field, pill));
      }
    }
    flush();
    return parts;
  }

  /// Whether a value both versions share says anything: not that a task is
  /// not starred.
  bool _shows(EntryField field) {
    final value = entryFieldValue(field, _entity);
    return switch (field) {
      EntryField.starred || EntryField.private => value == 'true',
      EntryField.flag => value != null && value != EntryFlag.none.name,
      // A task's own dates say when it was created.
      EntryField.dateFrom => _entity is! Task,
      EntryField.dateTo => false,
      _ => value != null,
    };
  }

  /// A value that differs, on a phone: the other one stands in line with it,
  /// or below when it is a sentence.
  _Part _valuePart(
    BuildContext context,
    WidgetRef ref,
    EntryField field,
    Widget shown,
  ) {
    final other = _otherSide(field);
    final raw = entryFieldValue(field, decision.pair.sideOf(other));
    final isSentence =
        field == EntryField.status &&
        [raw, entryFieldValue(field, _entity)].any(
          (value) => value?.contains(statusReasonSeparator) ?? false,
        );
    return _Part(
      fields: {field},
      shown: shown,
      others: [_otherValue(context, ref, field)],
      inline: isWide || isSentence
          ? null
          : Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: context.designTokens.spacing.step3,
              children: [
                ConflictSwapPill(
                  label: conflictPartValue(context, ref, field, raw),
                  semanticsLabel: _semantics(context, ref, field, raw),
                  onTap: _tapFor(field),
                ),
                ExcludeSemantics(
                  child: Padding(
                    // Where it has to wrap below the pill.
                    padding: EdgeInsets.symmetric(
                      vertical: context.designTokens.spacing.step2,
                    ),
                    child: Text(
                      sources[other]!.name,
                      style: _captionStyle(context),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _otherValue(BuildContext context, WidgetRef ref, EntryField field) {
    final other = _otherSide(field);
    final raw = entryFieldValue(field, decision.pair.sideOf(other));
    return ConflictSwapBlock(
      source: sources[other]!.name,
      semanticsLabel: _semantics(context, ref, field, raw),
      onTap: _tapFor(field),
      child: ConflictOtherText(
        field == EntryField.labels && raw != null
            ? _labelRuns(context, ref, raw)
            : [(conflictPartValue(context, ref, field, raw), false)],
      ),
    );
  }

  /// The names of the labels in [raw], marked where the entry has them not.
  List<(String, bool)> _labelRuns(
    BuildContext context,
    WidgetRef ref,
    String raw,
  ) {
    final shown = conflictLabels(
      ref,
      entryFieldValue(EntryField.labels, _entity),
    ).map((label) => label?.id).toSet();
    return [
      for (final (i, label) in conflictLabels(ref, raw).indexed) ...[
        if (i > 0) (', ', false),
        (
          label?.name ?? context.messages.conflictLabelUnavailable,
          !shown.contains(label?.id),
        ),
      ],
    ];
  }

  /// The text [side] has for [field], to swap in, or with [onAdd] to add to
  /// the one being written.
  Widget _otherText(
    BuildContext context,
    WidgetRef ref,
    EntryField field,
    ConflictSide side, {
    required FieldDiff? diff,
    VoidCallback? onAdd,
  }) {
    final messages = context.messages;
    final version = decision.pair.sideOf(side);
    final raw = entryFieldValue(field, version);
    final segments = side == ConflictSide.local
        ? diff?.wordDiff?.local
        : diff?.wordDiff?.remote;
    final isFormattingOnly = diff?.isFormattingOnly ?? false;
    final source = onAdd == null
        ? sources[side]!.label
        : '${messages.conflictAddToText}, ${sources[side]!.name}';
    return ConflictSwapBlock(
      source: source,
      semanticsLabel: onAdd == null
          ? _semantics(context, ref, field, raw, side: side)
          : '$source: ${raw ?? messages.conflictListTextMissing}',
      note: isFormattingOnly || (diff?.formattingDiffers ?? false)
          ? messages.conflictFormattingDiffers
          : null,
      isAddition: onAdd != null,
      onTap: onAdd ?? _tapFor(field, side: side),
      // The same words: only drawn does the difference show.
      child: isFormattingOnly
          ? IgnorePointer(child: _FormattedText(entity: version))
          : ConflictOtherText(
              raw == null || raw.trim().isEmpty
                  ? [(messages.conflictListTextMissing, false)]
                  : segments == null
                  ? [(raw.trim(), false)]
                  : markDifferences(raw.trim(), segments),
            ),
    );
  }

  ConflictSide _otherSide(EntryField field) =>
      decision.sideOf(field) == ConflictSide.local
      ? ConflictSide.remote
      : ConflictSide.local;

  VoidCallback? _tapFor(EntryField field, {ConflictSide? side}) {
    final onPick = this.onPick;
    // An audio's duration follows the version the page starts from.
    final canPick =
        decision.picks.containsKey(field) ||
        (field == EntryField.body && decision.editedText != null);
    if (onPick == null || !canPick) return null;
    return () => onPick(field, side ?? _otherSide(field));
  }

  String _semantics(
    BuildContext context,
    WidgetRef ref,
    EntryField field,
    String? raw, {
    ConflictSide? side,
  }) {
    final messages = context.messages;
    final label = conflictPartLabel(field, messages, isTask: _entity is Task);
    final value = switch (field) {
      EntryField.title || EntryField.body =>
        raw == null || raw.isEmpty ? messages.conflictListTextMissing : raw,
      _ => conflictFieldValue(context, ref, field, raw),
    };
    final device = sources[side ?? _otherSide(field)]!.name;
    return _tapFor(field) == null
        ? '$label: $value, $device'
        : messages.conflictSwapSemantics(
            messages.localeName.startsWith('en') ? lowerFirst(label) : label,
            value,
            device,
          );
  }

  TextStyle _captionStyle(BuildContext context) {
    final tokens = context.designTokens;
    return tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.lowEmphasis,
    );
  }

  Widget _category(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final id = _entity.meta.categoryId;
    final color = ref
        .watch(categoriesStreamProvider)
        .value
        ?.firstWhereOrNull((category) => category.id == id)
        ?.color;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (color != null) ...[
          SizedBox.square(
            dimension: tokens.spacing.step4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: categoryColorFromHex(color),
                borderRadius: BorderRadius.circular(tokens.radii.xs),
              ),
            ),
          ),
          SizedBox(width: tokens.spacing.step3),
        ],
        Flexible(
          child: Text(
            conflictPartValue(context, ref, EntryField.category, id),
            style: _captionStyle(context).copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        ),
      ],
    );
  }

  Widget _labels(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final gap = context.designTokens.spacing.step2;
    final labels = conflictLabels(
      ref,
      entryFieldValue(EntryField.labels, _entity),
    );
    if (labels.isEmpty) {
      return DsPill(
        variant: DsPillVariant.muted,
        shape: DsPillShape.tag,
        label: messages.conflictValueNoLabels,
      );
    }
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final label in labels)
          if (label == null)
            DsPill(
              variant: DsPillVariant.muted,
              shape: DsPillShape.tag,
              label: messages.conflictLabelUnavailable,
            )
          else
            LabelChip(label: label),
      ],
    );
  }

  Widget _pill(BuildContext context, WidgetRef ref, EntryField field) {
    final tokens = context.designTokens;
    final entity = _entity;
    final raw = entryFieldValue(field, entity);
    final label = conflictPartValue(context, ref, field, raw);
    if (field == EntryField.status && entity is Task) {
      final status = entity.data.status;
      final name = status.localizedLabel(context);
      final pill = DsPill(
        variant: DsPillVariant.tinted,
        shape: DsPillShape.tag,
        color: taskStatusAccent(tokens, status),
        labelColor: tokens.colors.text.highEmphasis,
        leading: DesignSystemTaskStatusGlyph(status: status),
        label: name,
      );
      if (label == name) return pill;
      // The reason is a sentence, which a pill would cut short.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.spacing.step2,
        children: [
          pill,
          Text(
            label.substring(name.length + statusReasonSeparator.length),
            style: _captionStyle(context),
          ),
        ],
      );
    }
    final isUnset = switch (field) {
      EntryField.starred || EntryField.private => raw != 'true',
      EntryField.flag => raw == null || raw == EntryFlag.none.name,
      _ => raw == null,
    };
    return DsPill(
      variant: isUnset ? DsPillVariant.muted : DsPillVariant.filled,
      shape: DsPillShape.tag,
      bordered: true,
      label: label,
      leading: isUnset
          ? null
          : field == EntryField.priority && entity is Task
          ? DesignSystemPriorityGlyph(
              priority: _priorityMark(entity.data.priority),
            )
          : Icon(
              switch (field) {
                EntryField.dueDate => LottiIcons.calendar,
                EntryField.starred => LottiIcons.star,
                EntryField.private => LottiIcons.lock,
                EntryField.flag => LottiIcons.flag,
                EntryField.dateFrom || EntryField.dateTo => LottiIcons.schedule,
                _ => LottiIcons.timer,
              },
              size: IconSizes.s,
              color: tokens.colors.text.mediumEmphasis,
            ),
    );
  }
}

DesignSystemTaskPriority _priorityMark(TaskPriority priority) =>
    switch (priority) {
      TaskPriority.p0Urgent => DesignSystemTaskPriority.p0,
      TaskPriority.p1High => DesignSystemTaskPriority.p1,
      TaskPriority.p2Medium => DesignSystemTaskPriority.p2,
      TaskPriority.p3Low => DesignSystemTaskPriority.p3,
    };

/// One line of the card: a part of the entry, and the other version's value
/// of it where the two differ.
class _Part {
  const new({
    required this.shown,
    this.fields = const {},
    this.others = const [],
    this.inline,
    this.below,
    this.fitsInPairs = false,
  });

  /// The differences this line shows.
  final Set<EntryField> fields;
  final Widget shown;

  /// The other values, as blocks.
  final List<Widget> others;

  /// The other value in line with [shown], where a phone has room for it.
  final Widget? inline;

  /// What can be done with [shown], under it and [others].
  final Widget? below;

  /// Whether two of [others] have room beside each other in their column.
  final bool fitsInPairs;
}

/// An entry's text with its formatting.
class _FormattedText extends StatelessWidget {
  const new({required this.entity});

  final JournalEntity entity;

  @override
  Widget build(BuildContext context) => TextViewerWidget(
    entryText: entity.entryText,
    maxHeight: double.infinity,
  );
}
