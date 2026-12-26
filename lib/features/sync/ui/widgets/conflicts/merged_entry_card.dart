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
import 'package:lotti/features/labels/ui/widgets/label_chip.dart';
import 'package:lotti/features/sync/state/conflict_decision.dart';
import 'package:lotti/features/sync/state/conflict_passages.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_card_fields.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_detail_value.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_device.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_field_value.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_passage.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_swap.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_text_editing.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_details.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/seen_region.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/category_color.dart';
import 'package:material_ui/material_ui.dart';

/// The width of the other versions' values beside the card.
const double _otherColumnWidth = 304;

/// The entry exactly as a save writes it ([ConflictDecision.merged]), with
/// what the other versions say beside — on a phone below — every part that
/// differs, each value once.
class MergedEntryCard extends ConsumerWidget {
  const new({
    required this.decision,
    required this.sources,
    required this.isWide,
    required this.onPick,
    required this.onPickPassage,
    required this.onSeen,
    required this.onSeePassage,
    required this.regions,
    this.textActions,
    super.key,
  });

  final ConflictDecision decision;

  /// Where each version comes from.
  final List<ConflictSource> sources;

  /// Whether the other values stand in a column of their own.
  final bool isWide;

  /// Takes a part from another version; `null` on a page for reading only.
  final void Function(EntryField field, int version)? onPick;

  /// Takes a passage of the text from another version, like [onPick].
  final void Function(int slot, int version)? onPickPassage;
  final void Function(Set<EntryField> fields) onSeen;
  final ValueChanged<int> onSeePassage;

  /// By [EntryField], and by [passageRegion] for the passages of a text.
  final SeenRegions<Object> regions;

  /// Editing the text and keeping all; `null` on a page for reading only.
  final ConflictTextActions? textActions;

  /// What names the passage in [slot] among [regions]: another version to
  /// start from cuts the text anew.
  static Object passageRegion(ConflictDecision decision, int slot) =>
      (decision.start, slot);

  JournalEntity get _entity => decision.merged;

  /// Whether [field] is one of the parts to decide.
  bool _differs(EntryField field) =>
      decision.question == ConflictQuestion.parts &&
      decision.values.containsKey(field);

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

  Widget _region(_Part part, Widget child) {
    if (part.slot case final slot?) {
      return regions.region(
        fields: {passageRegion(decision, slot)},
        isSeen: decision.isPassageSeen(slot),
        onSeen: (_) => onSeePassage(slot),
        child: child,
      );
    }
    return part.fields.isEmpty
        ? child
        : regions.region(
            fields: part.fields,
            isSeen: part.fields.every(decision.seen.contains),
            onSeen: (_) => onSeen(part.fields),
            child: child,
          );
  }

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
    final titleDiffers = _differs(EntryField.title);
    final bodyDiffers = _differs(EntryField.body);
    final muted = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.lowEmphasis,
    );
    final headline = title.isNotEmpty
        ? title
        : !titleDiffers && !hasBody && !bodyDiffers
        // A measurement, say, has neither name nor text.
        ? conflictEntryTypeLabel(entity, messages)
        : null;

    return [
      if (_differs(EntryField.category))
        _valuePart(context, ref, EntryField.category, _category(context, ref))
      else if (categoryId != null)
        _Part(shown: _category(context, ref)),
      if (headline != null || titleDiffers)
        _Part(
          fields: {if (titleDiffers) EntryField.title},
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
            for (final group in _others(EntryField.title))
              _otherText(context, ref, EntryField.title, group),
          ],
        ),
      for (final field in conflictPictureFields)
        if (_differs(field)) _picturePart(context, ref, field),
      ..._values(context, ref),
      for (final field in conflictLongFields)
        if (_differs(field) || _shows(field)) _longPart(context, ref, field),
      if (_differs(EntryField.labels))
        _Part(
          fields: const {EntryField.labels},
          shown: _labels(context, ref),
          others: _otherValues(context, ref, EntryField.labels),
        )
      else if (entryFieldValue(EntryField.labels, entity) != null)
        _Part(shown: _labels(context, ref)),
      if ((decision.passages, textActions?.editor)
          case (
            final passages?,
            null,
          )
          when bodyDiffers)
        ..._passageParts(context, passages)
      else if (hasBody || bodyDiffers || decision.editedText != null)
        _bodyPart(context, ref, hasBody: hasBody, muted: muted),
    ];
  }

  /// The text: that of a version with the others' beside it, all of them, or
  /// what the user makes of them.
  _Part _bodyPart(
    BuildContext context,
    WidgetRef ref, {
    required bool hasBody,
    required TextStyle muted,
  }) {
    final messages = context.messages;
    final differs = _differs(EntryField.body);
    final isEdited = decision.editedText != null;
    final canEdit =
        decision.question == ConflictQuestion.parts && (differs || isEdited);
    final actions = canEdit ? textActions : null;
    final editor = actions?.editor;
    final others = _others(EntryField.body);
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
        ? ConflictFormattedText(_entity.entryText)
        : Text(messages.conflictListTextMissing, style: muted);
    return _Part(
      fields: {if (differs) EntryField.body},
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
              for (final group in others.isEmpty ? [_picked] : others)
                if (decision.versions[group.first].entryText case final text?
                    when text.plainText.trim().isNotEmpty)
                  _otherText(
                    context,
                    ref,
                    EntryField.body,
                    group,
                    onAdd: () => editor.add(text),
                  ),
            ]
          : decision.usesAllTexts
          ? const []
          : [
              // Where the versions say the same by now, one is enough.
              if (isEdited) _otherText(context, ref, EntryField.body, _picked),
              for (final group in others)
                _otherText(context, ref, EntryField.body, group),
            ],
      below: actions == null
          ? null
          : ConflictTextButtons(
              actions: actions,
              textCount: isEdited ? 0 : decision.textCount,
              usesAll: decision.usesAllTexts,
            ),
    );
  }

  /// A long text in pieces: what all versions share, and between it every
  /// passage they do not, with what the others have in its place.
  List<_Part> _passageParts(BuildContext context, TextPassages passages) {
    final stretches = passages.stretchesOf(decision.passageSideOf);
    final onPick = onPickPassage;
    List<Widget> othersAt(int slot) {
      final values = passages.slots[slot];
      final taken = values.valueOf(decision.passageSideOf(slot));
      return [
        for (final value in values.values)
          if (value != taken)
            ConflictOtherPassage(
              passages: passages,
              value: value,
              taken: taken,
              sources: sources,
              onTap: onPick == null
                  ? null
                  : () => onPick(slot, value.versions.first),
            ),
      ];
    }

    return [
      for (final (i, (:slot, :text, :numbers)) in stretches.indexed)
        _Part(
          slot: slot,
          shown: text != null
              ? ConflictFormattedText(text, numbers: numbers)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: context.designTokens.spacing.step3,
                  children: othersAt(slot!),
                ),
          others: slot == null || text == null ? const [] : othersAt(slot),
          below: i < stretches.length - 1 || textActions == null
              ? null
              : ConflictTextButtons(
                  actions: textActions!,
                  textCount: 0,
                  usesAll: false,
                ),
        ),
    ];
  }

  /// The short values: the ones that differ each with the other values, and
  /// the ones all share in between. Beside a column they are all one line.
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
      for (final field in conflictValueFields)
        if (_differs(field) || _shows(field)) field,
    ];
    if (shown.isEmpty) return const [];
    if (isWide) {
      final differing = [
        for (final field in shown)
          if (_differs(field)) field,
      ];
      return [
        _Part(
          fields: differing.toSet(),
          fitsInPairs: _fitInPairs(context, [
            for (final field in differing)
              for (final group in _others(field))
                conflictPartValue(context, ref, field, _rawOf(field, group)),
          ]),
          shown: wrap([for (final field in shown) _pill(context, ref, field)]),
          others: [
            for (final field in differing) ..._otherValues(context, ref, field),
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
      if (!_differs(field)) {
        shared.add(pill);
      } else {
        flush();
        parts.add(_valuePart(context, ref, field, pill));
      }
    }
    flush();
    return parts;
  }

  /// Whether a value all versions share says anything: not that a task is
  /// not starred.
  bool _shows(EntryField field) {
    final value = entryFieldValue(field, _entity);
    return switch (field) {
      EntryField.starred || EntryField.private => value == 'true',
      EntryField.flag => value != null && value != EntryFlag.none.name,
      // A task's own dates say when it was created.
      EntryField.dateFrom => _entity is! Task,
      _ => value != null && !conflictAsides.contains(field),
    };
  }

  _Part _longPart(BuildContext context, WidgetRef ref, EntryField field) {
    final tokens = context.designTokens;
    final raw = entryFieldValue(field, _entity);
    return _Part(
      fields: {if (_differs(field)) field},
      shown: ConflictLabelledValue(
        label: conflictFieldLabel(field, context.messages),
        child: Text(
          conflictFieldValue(context, ref, field, raw),
          style: tokens.typography.styles.body.bodyMedium.copyWith(
            color: raw == null
                ? tokens.colors.text.lowEmphasis
                : tokens.colors.text.highEmphasis,
          ),
        ),
      ),
      others: _otherValues(context, ref, field),
    );
  }

  _Part _picturePart(BuildContext context, WidgetRef ref, EntryField field) =>
      _Part(
        fields: {field},
        shown: ConflictLabelledValue(
          label: conflictFieldLabel(field, context.messages),
          child: ConflictPicture(entryFieldValue(field, _entity)),
        ),
        others: _otherValues(context, ref, field),
      );

  /// What to say of [raw] where it reads like the value the entry has, though
  /// it is another one: the crop of a picture, a goal counted over other days.
  String? _noteOn(
    BuildContext context,
    WidgetRef ref,
    EntryField field,
    String? raw,
  ) {
    String read(String? raw) => conflictPartValue(context, ref, field, raw);
    if (!entryDetailFields.contains(field) ||
        read(raw) != read(entryFieldValue(field, _entity))) {
      return null;
    }
    final messages = context.messages;
    return messages.conflictListFieldsDiffer(2, messages.conflictFieldOther);
  }

  /// A value that differs, on a phone: the others stand in line with it, one
  /// below the other, or below it when one is a sentence.
  _Part _valuePart(
    BuildContext context,
    WidgetRef ref,
    EntryField field,
    Widget shown,
  ) {
    final others = _others(field);
    final isSentence =
        (field == EntryField.status || field == EntryField.projectStatus) &&
        [
          entryFieldValue(field, _entity),
          for (final group in others) _rawOf(field, group),
        ].any(
          (value) => value?.contains(statusReasonSeparator) ?? false,
        );
    return _Part(
      fields: {field},
      shown: shown,
      others: _otherValues(context, ref, field),
      inline: isWide || isSentence
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final group in others)
                  _inlineValue(context, ref, field, group),
              ],
            ),
    );
  }

  /// What [group] says in [field], as a pill with its devices beside it.
  Widget _inlineValue(
    BuildContext context,
    WidgetRef ref,
    EntryField field,
    List<int> group,
  ) {
    final raw = _rawOf(field, group);
    final note = _noteOn(context, ref, field, raw);
    return ConflictNamedPill(
      place: [sources.namesOf(group), ?note].join('. '),
      pill: ConflictSwapPill(
        label: conflictPartValue(context, ref, field, raw),
        semanticsLabel: [
          _semantics(context, ref, field, raw, group),
          ?note,
        ].join('. '),
        onTap: _tapFor(field, group),
      ),
    );
  }

  List<Widget> _otherValues(
    BuildContext context,
    WidgetRef ref,
    EntryField field,
  ) => [
    for (final group in _others(field))
      ConflictSwapBlock(
        source: sources.namesOf(group),
        semanticsLabel: _semantics(
          context,
          ref,
          field,
          _rawOf(field, group),
          group,
        ),
        note: conflictPictureFields.contains(field)
            ? null
            : _noteOn(context, ref, field, _rawOf(field, group)),
        onTap: _tapFor(field, group),
        child: conflictPictureFields.contains(field)
            ? ConflictPicture(_rawOf(field, group))
            : ConflictOtherText(
                switch (_rawOf(field, group)) {
                  final raw? when field == EntryField.labels => _labelRuns(
                    context,
                    ref,
                    raw,
                  ),
                  final raw when conflictLongFields.contains(field) => [
                    (conflictFieldValue(context, ref, field, raw), false),
                  ],
                  final raw => [
                    (conflictPartValue(context, ref, field, raw), false),
                  ],
                },
              ),
      ),
  ];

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

  /// The text [group] has for [field], to swap in, or with [onAdd] to add to
  /// the one being written.
  Widget _otherText(
    BuildContext context,
    WidgetRef ref,
    EntryField field,
    List<int> group, {
    VoidCallback? onAdd,
  }) {
    final messages = context.messages;
    final raw = _rawOf(field, group);
    // The text picked is only among the others while the user's own is shown:
    // it stands against the first of them.
    final against = group.contains(decision.sideOf(field))
        ? _others(field).firstOrNull?.first
        : decision.sideOf(field);
    final difference = against == null
        ? null
        : decision.differenceBetween(field, group.first, against);
    final words = against == null
        ? null
        : decision.versions.wordsOf(field, group.first, against: against);
    final isFormattingOnly = difference?.isFormattingOnly ?? false;
    final source = onAdd == null
        ? sources.labelOf(group)
        : '${messages.conflictAddToText}, ${sources.namesOf(group)}';
    return ConflictSwapBlock(
      source: source,
      semanticsLabel: onAdd == null
          ? _semantics(context, ref, field, raw, group)
          : '$source: ${raw ?? messages.conflictListTextMissing}',
      note: isFormattingOnly || (difference?.formattingDiffers ?? false)
          ? messages.conflictFormattingDiffers
          : null,
      isAddition: onAdd != null,
      onTap: onAdd ?? _tapFor(field, group),
      // The same words: only drawn does the difference show.
      child: isFormattingOnly
          ? IgnorePointer(
              child: ConflictFormattedText(
                decision.versions[group.first].entryText,
              ),
            )
          : ConflictOtherText(
              raw == null || raw.trim().isEmpty
                  ? [(messages.conflictListTextMissing, false)]
                  : words == null
                  ? [(raw.trim(), false)]
                  : markDifferences(raw.trim(), words),
            ),
    );
  }

  /// What the versions say in [field] that the entry does not take, the
  /// versions of each value together.
  List<List<int>> _others(EntryField field) =>
      _differs(field) ? decision.otherValuesOf(field) : const [];

  /// The versions that say what the entry's text was picked from.
  List<int> get _picked {
    final picked = decision.sideOf(EntryField.body);
    return decision.values[EntryField.body]?.firstWhere(
          (group) => group.contains(picked),
        ) ??
        decision.candidates;
  }

  String? _rawOf(EntryField field, List<int> group) =>
      entryFieldValue(field, decision.versions[group.first]);

  VoidCallback? _tapFor(EntryField field, List<int> group) {
    final onPick = this.onPick;
    // An audio's duration follows the version the page starts from, a goal its
    // coach.
    final canPick =
        decision.picks.containsKey(field) ||
        (field == EntryField.body && decision.editedText != null);
    if (onPick == null || !canPick) return null;
    return () => onPick(field, group.first);
  }

  String _semantics(
    BuildContext context,
    WidgetRef ref,
    EntryField field,
    String? raw,
    List<int> group,
  ) {
    final messages = context.messages;
    final label = conflictPartLabel(field, messages, isTask: _entity is Task);
    final value = switch (field) {
      EntryField.title || EntryField.body =>
        raw == null || raw.isEmpty ? messages.conflictListTextMissing : raw,
      _ => conflictFieldValue(context, ref, field, raw),
    };
    final device = sources.namesOf(group);
    return _tapFor(field, group) == null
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
    if (field == EntryField.projectStatus) {
      final [name, ...reason] = label.split(statusReasonSeparator);
      if (reason.isNotEmpty) {
        return ConflictLabelledValue(
          label: name,
          child: Text(
            reason.join(statusReasonSeparator),
            style: _captionStyle(context),
          ),
        );
      }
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
      leading: isUnset || entryDetailFields.contains(field)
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

/// One line of the card: a part of the entry, and the other versions' values
/// of it where they differ.
class _Part {
  const new({
    required this.shown,
    this.fields = const {},
    this.slot,
    this.others = const [],
    this.inline,
    this.below,
    this.fitsInPairs = false,
  });

  /// The differences this line shows.
  final Set<EntryField> fields;

  /// The passage that differs, where the line is one of a long text.
  final int? slot;
  final Widget shown;

  /// The other values, as blocks.
  final List<Widget> others;

  /// The other values in line with [shown], where a phone has room for them.
  final Widget? inline;

  /// What can be done with [shown], under it and [others].
  final Widget? below;

  /// Whether two of [others] have room beside each other in their column.
  final bool fitsInPairs;
}
