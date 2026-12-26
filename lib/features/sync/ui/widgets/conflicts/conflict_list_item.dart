import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_node_profile.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/sync/state/synced_audio_inference_providers.dart';
import 'package:lotti/features/sync/ui/view_models/conflict_group.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_device.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_field_value.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_details.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// From this width on, what the devices say stands beside the entry's name.
const conflictListWideBreakpoint = 600.0;

/// Above this text size a device stands over what it says, not beside it.
const _stackedTextScale = 1.3;

/// A row of the conflicts list: the entry's name and what each device says.
/// A private entry shows only its devices while private entries are hidden.
class ConflictListItem extends ConsumerWidget {
  const new({
    required this.group,
    this.onTap,
    super.key,
  });

  final ConflictGroup group;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    final hidden =
        group.isPrivate &&
        !(ref.watch(configFlagProvider(privateFlag)).value ?? false);
    final nodes = ref.watch(knownSyncNodesProvider).value ?? const [];

    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        // A `level02` fill with a `decorative.level01` hairline (the shared
        // design-system card treatment, e.g. the dashboard chart cards) lifts
        // each conflict off the near-black `level01` scaffold. The border
        // rides on the Material's shape so the ink splash clips to it.
        child: Material(
          color: colors.background.level02,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radii.m),
            side: BorderSide(color: colors.decorative.level01),
          ),
          child: InkWell(
            hoverColor: colors.surface.hover,
            onTap: onTap,
            child: LayoutBuilder(
              builder: (context, constraints) => _Content(
                group: group,
                hidden: hidden,
                nodes: nodes,
                isWide: constraints.maxWidth >= conflictListWideBreakpoint,
                hasTap: onTap != null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const new({
    required this.group,
    required this.hidden,
    required this.nodes,
    required this.isWide,
    required this.hasTap,
  });

  final ConflictGroup group;
  final bool hidden;
  final List<SyncNodeProfile> nodes;
  final bool isWide;
  final bool hasTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    final showsVersions = hidden || group.status == ConflictStatus.unresolved;
    final name = Text(
      _name(context),
      style: tokens.typography.styles.subtitle.subtitle1.copyWith(
        color: tokens.colors.text.highEmphasis,
      ),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
    final note = _note(context);
    final noteText = note == null
        ? null
        : Text(
            note,
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.lowEmphasis,
            ),
          );
    final versions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, version) in group.summary.versions.indexed) ...[
          if (i > 0) SizedBox(height: spacing.step2),
          _VersionRow(
            device: conflictDeviceOf(
              context,
              host: version.host,
              ownHost: group.ownHost,
              nodes: nodes,
            ),
            time: isWide && !hidden
                ? conflictTimeLabel(context, version.entity.meta.updatedAt)
                : null,
            value: hidden ? null : _value(context, ref, version),
            isDeleted: version.isDeleted,
          ),
        ],
      ],
    );
    final chevron = Icon(
      LottiIcons.chevronRight,
      size: spacing.step5,
      color: tokens.colors.text.lowEmphasis,
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? spacing.step6 : spacing.step5,
        vertical: isWide ? spacing.step5 : spacing.step4,
      ),
      child: isWide && showsVersions
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      name,
                      if (noteText != null) ...[
                        SizedBox(height: spacing.step2),
                        noteText,
                      ],
                    ],
                  ),
                ),
                SizedBox(width: spacing.step6),
                Expanded(flex: 3, child: versions),
                if (hasTap) ...[SizedBox(width: spacing.step5), chevron],
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: name),
                    if (hasTap) ...[SizedBox(width: spacing.step3), chevron],
                  ],
                ),
                if (showsVersions) ...[
                  SizedBox(height: spacing.step3),
                  versions,
                ],
                if (noteText != null) ...[
                  SizedBox(
                    height: showsVersions ? spacing.step3 : spacing.step2,
                  ),
                  noteText,
                ],
              ],
            ),
    );
  }

  String _name(BuildContext context) {
    if (hidden) return context.messages.conflictListPrivateEntry;
    return conflictEntryName(context, group.summary.named);
  }

  /// The line below: what else differs, or when a resolved conflict arose.
  String? _note(BuildContext context) {
    if (hidden) return null;
    final messages = context.messages;
    if (group.status == ConflictStatus.resolved) {
      return messages.conflictListConflictFrom(
        conflictTimeLabel(context, group.createdAt),
      );
    }
    final summary = group.summary;
    if (summary.isIdentical) {
      return summary.joinsLists
          ? messages.conflictListsJoined
          : messages.conflictListVersionsAgree;
    }
    final rest = summary.rest;
    if (rest.isEmpty) return null;

    final showsValues = summary.versions.any(
      (v) => v.values.isNotEmpty || v.passage != null,
    );
    return conflictFieldsSentence(
      messages,
      rest,
      isTask: summary.named is Task,
      besidesValues: showsValues,
    );
  }

  String _value(BuildContext context, WidgetRef ref, ConflictVersion version) {
    final messages = context.messages;
    if (version.isDeleted) return messages.conflictVersionDeleted;
    if (group.summary.typesDiffer) {
      return conflictEntryTypeLabel(version.entity, messages);
    }
    if (version.passage case final passage?) {
      return passage.isEmpty ? messages.conflictListTextMissing : passage;
    }
    if (version.values.isEmpty) return messages.conflictVersionEdited;

    final parts = [
      for (final (field, raw) in version.values)
        (
          field,
          raw,
          conflictFieldValue(context, ref, field, raw),
          raw != null && raw.isNotEmpty,
        ),
    ];
    return [
      for (final (i, (field, raw, value, isSet)) in parts.indexed)
        switch (field) {
          EntryField.priority when i > 0 => lowerFirst(value),
          EntryField.status || EntryField.priority => value,
          EntryField.category when isSet => value,
          _ when entryDetailFields.contains(field) => conflictPartValue(
            context,
            ref,
            field,
            isSet ? raw : null,
          ),
          // A bare "Yes" or a bare date would not say what it is.
          _ => '${conflictFieldLabel(field, messages)}: $value',
        },
    ].join(', ');
  }
}

class _VersionRow extends StatelessWidget {
  const new({
    required this.device,
    required this.time,
    required this.value,
    required this.isDeleted,
  });

  final ConflictDevice device;
  final String? time;

  /// What the device says; `null` for a private entry that is hidden.
  final String? value;
  final bool isDeleted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final deviceStyle = tokens.typography.styles.others.caption.copyWith(
      color: colors.text.lowEmphasis,
    );
    final deviceLabel = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          device.icon,
          size: spacing.step5,
          color: colors.text.lowEmphasis,
        ),
        SizedBox(width: spacing.step2),
        Expanded(
          child: Text(
            time == null ? device.name : '${device.name}, $time',
            style: deviceStyle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
    final value = this.value;
    if (value == null) return deviceLabel;

    final valueText = Text(
      value,
      style: tokens.typography.styles.body.bodySmall.copyWith(
        color: isDeleted ? colors.alert.error.ink : colors.text.highEmphasis,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
    if (MediaQuery.textScalerOf(context).scale(1) > _stackedTextScale) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [deviceLabel, valueText],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            // Centres the caption on the value's taller first line.
            padding: EdgeInsets.only(top: spacing.step1),
            child: deviceLabel,
          ),
        ),
        SizedBox(width: spacing.step3),
        Expanded(child: valueText),
      ],
    );
  }
}
