import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/history/state/history_title_resolver.dart';
import 'package:lotti/features/sync/state/conflict_decision.dart';
import 'package:lotti/features/sync/state/conflict_page_controller.dart';
import 'package:lotti/features/sync/state/synced_audio_inference_providers.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflict_detail_shared.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflicts_page.dart';
import 'package:lotti/features/sync/ui/view_models/conflict_group.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_device.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_field_value.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_swap.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_text_editing.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/merged_entry_card.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/seen_region.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/widgets/app_bar/title_app_bar.dart';
import 'package:lotti/widgets/layout/empty_scaffold.dart';
import 'package:lotti/widgets/settings/settings_page_layout.dart';
import 'package:material_ui/material_ui.dart';

/// From this pane width on, the other version's values stand beside the card.
const conflictPageWideBreakpoint = 768.0;

/// A conflict, decided on the merged entry: the page shows the entry as it
/// will be saved, starting from the newest version, and beside each part that
/// differs what the other version says, one tap away (ADR 0224).
///
/// An entry can hold several concurrent versions at once, one conflict row
/// each (ADR 0092). The page shows the one [versionKey] names; without it, or
/// once that one is resolved, the oldest still unresolved.
class ConflictDetailRoute extends ConsumerStatefulWidget {
  const new({
    required this.conflictId,
    this.versionKey,
    super.key,
  });

  /// The conflicted entry's id.
  final String conflictId;

  /// The conflict row's `version_key`, when a link named one.
  final String? versionKey;

  @override
  ConsumerState<ConflictDetailRoute> createState() =>
      _ConflictDetailRouteState();
}

class _ConflictDetailRouteState extends ConsumerState<ConflictDetailRoute> {
  late final ConflictPageKey _key = (
    entryId: widget.conflictId,
    versionKey: widget.versionKey,
  );

  final _regions = SeenRegions<EntryField>();
  final _scroll = ScrollController();

  /// The editor open on the text, and the version it was opened against: it
  /// closes once the page moves on to another.
  ({ConflictTextEditor editor, JournalEntity remote})? _editing;

  /// Every editor opened, kept to the end: the sheet with more formatting
  /// can still be open on one that was closed.
  final _editors = <ConflictTextEditor>[];

  @override
  void dispose() {
    for (final editor in _editors) {
      editor.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _startEditing(ConflictDecision decision) {
    final controller = ref.read(conflictPageControllerProvider(_key).notifier);
    _editing?.editor.stop();
    final editor = ConflictTextEditor(
      text: decision.merged.entryText ?? const EntryText(plainText: ''),
      onChanged: controller.edit,
    )..focusNode.requestFocus();
    _editors.add(editor);
    setState(() => _editing = (editor: editor, remote: decision.pair.remote));
  }

  void _stopEditing() {
    final editing = _editing;
    if (editing == null) return;
    editing.editor.stop();
    setState(() => _editing = null);
  }

  /// Closes the editor when the entry was read again and the text in it is no
  /// longer the one a save would write. What the user wrote is, always.
  void _closeOverMovedText(ConflictPageState? before, ConflictPageState now) {
    if (before is! ConflictPageReady || now is! ConflictPageReady) return;
    final (was, next) = (before.decision, now.decision);
    if (!identical(was.pair, next.pair) &&
        !sameEntryText(was.merged.entryText, next.merged.entryText)) {
      _stopEditing();
    }
  }

  ConflictTextActions _textActions(ConflictPageReady page) {
    final controller = ref.read(conflictPageControllerProvider(_key).notifier);
    final editing = _editing;
    final editor =
        editing != null && identical(editing.remote, page.decision.pair.remote)
        ? editing.editor
        : null;
    editor?.isReadOnly = page.isSaving;
    return ConflictTextActions(
      editor: editor,
      scrollController: _scroll,
      onUseBoth: controller.useBothTexts,
      onEdit: () {
        if (!page.isSaving) _startEditing(page.decision);
      },
      onDone: _stopEditing,
    );
  }

  void _beamTo(String path) => ref
      .read(navServiceProvider)
      .settingsDelegate
      .beamToReplacementNamed(path);

  void _open(String? entryId) =>
      _beamTo(entryId == null ? conflictsPath : conflictDetailPath(entryId));

  /// The open conflict after this one, in the order of the list.
  String? _nextOf(List<String> open) =>
      nextConflictAfter(widget.conflictId, open);

  Future<void> _settle(
    Future<ConflictSaveOutcome> Function() write, {
    required SettledConflict settled,
  }) async {
    final next = _nextOf(
      ref.read(openConflictEntriesProvider).value ?? const [],
    );
    final messages = context.messages;
    final ConflictSaveOutcome outcome;
    try {
      outcome = await write();
    } on Object catch (e) {
      if (!mounted) return;
      context.showToast(
        tone: DesignSystemToastTone.error,
        title: messages.conflictApplyFailedTitle,
        description: '$e',
      );
      return;
    }
    if (!mounted) return;
    switch (outcome) {
      case ConflictSaveOutcome.saved:
        ref.read(lastSettledConflictProvider.notifier).settle(settled);
        _open(next);
      case ConflictSaveOutcome.savedNextVersion:
        ref.read(lastSettledConflictProvider.notifier).settle(settled);
        _toTop();
      case ConflictSaveOutcome.changed:
        // Said on the page, above the entry.
        _toTop();
      case ConflictSaveOutcome.failed:
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: messages.conflictApplyFailedTitle,
        );
    }
  }

  /// Opens the next conflict without deciding this one.
  void _skipTo(String entryId) {
    ref.read(lastSettledConflictProvider.notifier).clear();
    _open(entryId);
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    ref.listen(conflictPageControllerProvider(_key), _closeOverMovedText);
    final state = ref.watch(conflictPageControllerProvider(_key));
    final nodes = ref.watch(knownSyncNodesProvider);
    // Longer device names move the parts down: what a first frame without
    // them had on screen would count as seen.
    final isNaming = nodes.isLoading && !nodes.hasValue;
    const loading = Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
    return switch (state) {
      ConflictPageLoading() => loading,
      ConflictPageFailed(:final error) => EmptyScaffoldWithTitle(
        messages.conflictDetailLoadErrorTitle,
        body: _ErrorBody(error: error),
      ),
      ConflictPageNotFound() => EmptyScaffoldWithTitle(
        messages.conflictDetailNotFoundTitle,
      ),
      ConflictPageEntryNotFound() => EmptyScaffoldWithTitle(
        messages.conflictDetailEntryNotFoundTitle,
      ),
      ConflictPageReady() when isNaming => loading,
      final ConflictPageReady ready => _buildReady(context, ready),
    };
  }

  Widget _buildReady(BuildContext context, ConflictPageReady page) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final open = ref.watch(openConflictEntriesProvider).value ?? const [];
    final position = page.isResolved ? -1 : open.indexOf(widget.conflictId);
    final next = position < 0 ? null : _nextOf(open);
    final sources = _sourcesOf(context, page);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= conflictPageWideBreakpoint;
        final body = _Body(
          page: page,
          sources: sources,
          isWide: isWide,
          regions: _regions,
          controller: ref.read(conflictPageControllerProvider(_key).notifier),
          textActions: page.isResolved ? null : _textActions(page),
          onStartFrom: (side) {
            _stopEditing();
            ref
                .read(conflictPageControllerProvider(_key).notifier)
                .startFrom(side);
          },
        );
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            // The list, whichever conflicts were settled on the way here.
            leading: BackWidget(
              onPressed: () => _open(null),
              enabled: !page.isSaving,
            ),
            centerTitle: false,
            titleSpacing: 0,
            title: Text(messages.conflictPageTitle, style: appBarTextStyleNew),
            actions: [
              if (position >= 0)
                Text(
                  messages.conflictPosition(position + 1, open.length),
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.lowEmphasis,
                  ),
                ),
              if (next != null)
                IconButton(
                  tooltip: messages.conflictNext,
                  icon: const Icon(LottiIcons.chevronRight),
                  onPressed: page.isSaving ? null : () => _skipTo(next),
                )
              else
                SizedBox(width: tokens.spacing.step5),
            ],
          ),
          body: SingleChildScrollView(
            controller: _scroll,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: tokens.spacing.step4),
              child: _gutter(context, isWide: isWide, child: body),
            ),
          ),
          bottomNavigationBar: page.isResolved
              ? null
              : DesignSystemGlassStrip(
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: tokens.spacing.step4,
                      ),
                      child: _gutter(
                        context,
                        isWide: isWide,
                        child: _footer(context, page, sources, isWide: isWide),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }

  /// The page's side edges, which its body and its footer share.
  Widget _gutter(
    BuildContext context, {
    required bool isWide,
    required Widget child,
  }) => isWide
      ? SettingsContentArea(child: child)
      : Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.designTokens.spacing.step5,
          ),
          child: child,
        );

  Map<ConflictSide, ConflictSource> _sourcesOf(
    BuildContext context,
    ConflictPageReady page,
  ) {
    final nodes = ref.watch(knownSyncNodesProvider).value ?? const [];
    final pair = page.decision.pair;
    final versions = [pair.local, pair.remote];
    final [local, remote] = [
      for (final version in versions)
        (
          device: conflictDeviceOf(
            context,
            host: conflictHost(version, versions),
            ownHost: page.ownHost,
            nodes: nodes,
          ),
          time: conflictTimeLabel(context, version.meta.updatedAt),
        ),
    ];
    // Two devices that cannot be told apart by name are by their time.
    final isAmbiguous = local.device.name == remote.device.name;
    ConflictSource sourceOf(({ConflictDevice device, String time}) version) => (
      device: version.device,
      kind: isAmbiguous ? ConflictDeviceKind.named : version.device.kind,
      name: isAmbiguous
          ? '${version.device.name}, ${version.time}'
          : version.device.name,
      time: version.time,
    );
    return {
      ConflictSide.local: sourceOf(local),
      ConflictSide.remote: sourceOf(remote),
    };
  }

  Widget _footer(
    BuildContext context,
    ConflictPageReady page,
    Map<ConflictSide, ConflictSource> sources, {
    required bool isWide,
  }) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final decision = page.decision;
    final controller = ref.read(conflictPageControllerProvider(_key).notifier);
    final entity = decision.merged;
    final isTask = entity is Task;
    final name = conflictEntryName(context, entity);

    DesignSystemButton button(
      String label,
      VoidCallback onPressed, {
      DesignSystemButtonVariant variant = DesignSystemButtonVariant.primary,
    }) => DesignSystemButton(
      label: label,
      variant: variant,
      size: DesignSystemButtonSize.large,
      tapTargetSize: MaterialTapTargetSize.padded,
      fullWidth: !isWide,
      isLoading: page.isSaving && variant == DesignSystemButtonVariant.primary,
      onPressed: page.isSaving ? null : onPressed,
    );

    void save() => _settle(
      controller.save,
      settled: (name: name, isDeletion: entity.isDeleted),
    );

    final unseen = decision.unseen.length;
    final summary = switch (decision.question) {
      _ when unseen > 0 => messages.conflictDifferencesUnseen(unseen),
      ConflictQuestion.parts => _summary(context, decision, sources),
      _ => null,
    };
    // The way forward last, where the thumb and the eye end.
    final actions = switch (decision.question) {
      _ when unseen > 0 => [
        button(
          messages.conflictShowNextDifference,
          () => _regions.show(decision.unseen.first),
          variant: DesignSystemButtonVariant.constructiveOutlined,
        ),
      ],
      ConflictQuestion.deletion => [
        button(
          messages.conflictDeleteEverywhere,
          () => _settle(
            controller.deleteEverywhere,
            settled: (name: name, isDeletion: true),
          ),
          variant: DesignSystemButtonVariant.dangerSecondary,
        ),
        button(
          isTask ? messages.conflictKeepTask : messages.conflictKeepEntry,
          save,
        ),
      ],
      ConflictQuestion.none => [button(messages.conflictSettle, save)],
      ConflictQuestion.parts || ConflictQuestion.type => [
        button(
          isTask ? messages.conflictSaveTask : messages.conflictSaveEntry,
          save,
        ),
      ],
    };
    final summaryText = summary == null
        ? null
        : Semantics(
            liveRegion: true,
            child: Text(
              summary,
              textAlign: isWide ? TextAlign.start : TextAlign.center,
              style: tokens.typography.styles.others.caption.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          );
    if (isWide) {
      return Row(
        spacing: tokens.spacing.step3,
        children: [
          Expanded(child: summaryText ?? const SizedBox()),
          ...actions,
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step3,
      children: [?summaryText, ...actions.reversed],
    );
  }

  /// How many of the differences come from which device.
  String _summary(
    BuildContext context,
    ConflictDecision decision,
    Map<ConflictSide, ConflictSource> sources,
  ) {
    final messages = context.messages;
    final counts = {
      for (final side in ConflictSide.values)
        if (decision.countFrom(side) case final count when count > 0)
          side: count,
    };
    final ownText = decision.editedText != null
        ? messages.conflictPartEditedByYou
        : decision.usesBothTexts
        ? messages.conflictPartBothTexts
        : null;
    final summary = [
      for (final MapEntry(key: side, value: count) in counts.entries)
        (counts.length == 1 && ownText == null
            ? messages.conflictPartsAllFrom
            : messages.conflictPartsFrom)(
          count,
          sources[side]!.kind.name,
          sources[side]!.name,
        ),
      ?ownText,
    ].join(', ');
    return toBeginningOfSentenceCase(summary, messages.localeName) ?? summary;
  }
}

/// Everything above the footer: what happened, where to start from, the entry
/// and what else there is to know about it.
class _Body extends ConsumerWidget {
  const new({
    required this.page,
    required this.sources,
    required this.isWide,
    required this.regions,
    required this.controller,
    required this.textActions,
    required this.onStartFrom,
  });

  final ConflictPageReady page;
  final Map<ConflictSide, ConflictSource> sources;
  final bool isWide;
  final SeenRegions<EntryField> regions;
  final ConflictPageController controller;
  final ConflictTextActions? textActions;
  final ValueChanged<ConflictSide> onStartFrom;

  ConflictDecision get _decision => page.decision;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final question = _decision.question;
    final settled = page.isResolved
        ? null
        : ref.watch(lastSettledConflictProvider);
    final canStart =
        !page.isResolved &&
        (question == ConflictQuestion.parts ||
            question == ConflictQuestion.type);
    final lead = Text(
      _lead(context),
      style: tokens.typography.styles.body.bodySmall.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.step3,
      children: [
        if (settled != null) _SettledLine(settled: settled),
        if (_decision.moved case final moved?)
          DesignSystemInlineCallout(
            icon: LottiIcons.warning,
            announce: true,
            text: _changedText(context, ref, moved),
          ),
        if (isWide && canStart)
          Row(
            spacing: spacing.step6,
            children: [
              Expanded(child: lead),
              Flexible(child: _StartFrom(body: this)),
            ],
          )
        else ...[
          lead,
          if (canStart) _StartFrom(body: this),
        ],
        // A purge leaves nothing of an entry to show (ADR 0095).
        if (!_decision.merged.isPurgedTombstone)
          MergedEntryCard(
            decision: _decision,
            sources: sources,
            isWide: isWide && question == ConflictQuestion.parts,
            regions: regions,
            onPick: page.isResolved || page.isSaving ? null : controller.pick,
            onSeen: controller.see,
            textActions: textActions,
          ),
        if (question == ConflictQuestion.type) _otherEntry(context),
        ..._details(context),
      ],
    );
  }

  String _lead(BuildContext context) {
    final messages = context.messages;
    if (page.isResolved) {
      return _decision.merged.isDeleted
          ? messages.conflictLeadResolvedDeleted
          : messages.conflictLeadResolved;
    }
    switch (_decision.question) {
      case ConflictQuestion.parts:
        return messages.conflictLeadParts;
      case ConflictQuestion.type:
        return messages.conflictLeadTypes;
      case ConflictQuestion.none:
        return _decision.merged.isDeleted
            ? messages.conflictLeadBothDeleted
            : messages.conflictLeadSame;
      case ConflictQuestion.deletion:
        final live = _decision.liveSide;
        final deleted = _otherOf(live);
        return messages.conflictLeadDeletion(
          sources[live]!.device.name,
          sources[live]!.time,
          sources[deleted]!.device.name,
          conflictTimeLabel(
            context,
            _decision.pair.sideOf(deleted).meta.deletedAt!,
          ),
        );
    }
  }

  /// Names what moved in the stored row, with the values it holds now.
  String _changedText(
    BuildContext context,
    WidgetRef ref,
    List<FieldDiff> moved,
  ) {
    final messages = context.messages;
    if (moved.isEmpty) return messages.conflictEntryChangedTitle;
    final isTask = _decision.pair.local is Task;
    return messages.conflictChangedWhileDeciding(
      [
        for (final FieldDiff(:field, :remoteValue) in moved)
          switch (field) {
            EntryField.title ||
            EntryField.body ||
            EntryField.other => conflictPartLabel(
              field,
              messages,
              isTask: isTask,
            ),
            _ =>
              '${conflictFieldLabel(field, messages)}: '
                  '${conflictFieldValue(context, ref, field, remoteValue)}',
          },
      ].join(', '),
    );
  }

  /// The version of another type, which cannot be taken in parts.
  Widget _otherEntry(BuildContext context) {
    final messages = context.messages;
    final other = _otherOf(_decision.start);
    final entity = _decision.pair.sideOf(other);
    final type = conflictEntryTypeLabel(entity, messages);
    final title = historyTitleOf(entity);
    final text = title.isEmpty ? type : '$type: $title';
    return regions.region(
      fields: const {EntryField.other},
      isSeen: _decision.unseen.isEmpty,
      onSeen: controller.see,
      child: ConflictSwapBlock(
        source: sources[other]!.label,
        semanticsLabel: '$text, ${sources[other]!.name}',
        onTap: page.isResolved ? null : () => controller.startFrom(other),
        child: ConflictOtherText([(text, false)]),
      ),
    );
  }

  /// What the card does not show: how much is the same, and what follows the
  /// version the page starts from.
  List<Widget> _details(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    Widget line(String text) => Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? tokens.spacing.step6 : tokens.spacing.step5,
      ),
      child: Text(
        text,
        style: tokens.typography.styles.others.caption.copyWith(
          color: tokens.colors.text.lowEmphasis,
        ),
      ),
    );
    if (_decision.question == ConflictQuestion.deletion) {
      return [if (!page.isResolved) line(messages.conflictNothingRemoved)];
    }
    if (_decision.question != ConflictQuestion.parts) return const [];

    final same = _decision.diff.identicalFieldCount;
    final following = [
      for (final field in _decision.differences)
        // The card shows an audio's length, though it cannot be picked.
        if (field != EntryField.audioDuration &&
            !_decision.picks.containsKey(field))
          field,
    ];
    final differ = following.isEmpty
        ? null
        : conflictFieldsSentence(
            messages,
            following,
            isTask: _decision.merged is Task,
            besidesValues: _decision.picks.isNotEmpty,
          );
    return [
      if (same > 0) line(messages.conflictDetailsSame(same)),
      if (differ != null)
        regions.region(
          fields: following.toSet(),
          isSeen: following.every(_decision.seen.contains),
          onSeen: controller.see,
          child: line(
            page.isResolved ? differ : messages.conflictDetailsFollow(differ),
          ),
        ),
    ];
  }
}

ConflictSide _otherOf(ConflictSide side) =>
    side == ConflictSide.local ? ConflictSide.remote : ConflictSide.local;

/// Puts every part on one version.
class _StartFrom extends StatelessWidget {
  const new({required this.body});

  final _Body body;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.spacing.step3,
      children: [
        Text(
          context.messages.conflictCombineStartFrom,
          style: tokens.typography.styles.others.caption.copyWith(
            color: tokens.colors.text.lowEmphasis,
          ),
        ),
        for (final MapEntry(key: side, value: source) in body.sources.entries)
          DesignSystemChip(
            label: source.name,
            size: DesignSystemChipSize.pillTouch,
            outlined: true,
            selected: body._decision.start == side,
            onPressed: body.page.isSaving ? null : () => body.onStartFrom(side),
          ),
      ],
    );
  }
}

/// Names what the conflict before this one kept.
class _SettledLine extends StatelessWidget {
  const new({required this.settled});

  final SettledConflict settled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final ink = tokens.colors.alert.success.ink;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.spacing.step3,
        children: [
          Icon(LottiIcons.confirm, size: IconSizes.s, color: ink),
          Expanded(
            child: Text(
              settled.isDeletion
                  ? messages.conflictDeletedName(settled.name)
                  : messages.conflictSavedName(settled.name),
              style: tokens.typography.styles.others.caption.copyWith(
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const new({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.all(tokens.spacing.step4),
      child: Text(
        '$error',
        style: tokens.typography.styles.body.bodyMedium.copyWith(
          color: tokens.colors.alert.error.ink,
        ),
      ),
    );
  }
}
