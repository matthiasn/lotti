import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/retired_tool_calls.dart';
import 'package:lotti/classes/concurrent_content_key.dart';

part 'change_set.freezed.dart';
part 'change_set.g.dart';

/// A single proposed mutation within a change set.
///
/// Each item represents one atomic change the agent wants to make — e.g., a
/// single checklist item to add, a status transition, or an estimate update.
/// Batch tool calls (like `add_multiple_checklist_items`) are exploded into
/// individual [ChangeItem] entries so the user can confirm or reject each one
/// independently.
@freezed
abstract class ChangeItem with _$ChangeItem {
  const factory ChangeItem({
    /// The tool name for this mutation (e.g., `add_checklist_item`).
    required String toolName,

    /// The arguments to pass to the tool handler.
    required Map<String, dynamic> args,

    /// A user-facing plain-text description of what this change does.
    required String humanSummary,

    /// Current status of this item within the change set.
    @Default(ChangeItemStatus.pending) ChangeItemStatus status,

    /// Optional group identifier for related items (e.g., a task-split
    /// operation produces a create + N migrate items sharing the same group).
    /// Used by the approval UI to visually group related items.
    String? groupId,

    /// How many times this item has changed — its status, or its arguments
    /// when a follow-up task's placeholder is resolved. Every write bumps it
    /// by one on top of the version it read, so when two devices change the
    /// set concurrently, the resolver keeps, item by item, the version that
    /// changed the item last (`mergeConcurrentChangeSets`,
    /// `specs/tla/ChangeSetLifecycle.tla`).
    ///
    /// `null` for an item no build that knows the field has changed — and
    /// for every item an older build wrote, since it drops the field when it
    /// rewrites a set. Such an item carries no ordering, so a merge judges it
    /// by status alone rather than as revision 0, which would lose a
    /// decision an older build made to any newer-build change.
    int? revision,

    /// The identity of this proposal's effect, when it differs from its
    /// position — see [ChangeItemEffect.effectKeyIn]. Set on a copy a wake
    /// consolidates into a newer set, to its original's key, so that
    /// confirming the copy on one device and the original on another
    /// creates one entity, not two; on an item a wake appends to a set that
    /// already exists, to a key of its position and [proposalId]
    /// ([ChangeItemAppend.appendedAt]), so that two devices appending
    /// different items at one position do not share a key; and on an item a
    /// merge moved, to the key of the position it was written at ([origin]).
    String? effectKey,

    /// A digest of the proposal as a wake appended it to a set that already
    /// exists — its tool, summary and arguments then — and never changed
    /// after, though a placeholder resolution rewrites the arguments. Part of
    /// the item's identity ([ChangeItemIdentity.identityKey]): two devices
    /// can append proposals with one tool and summary at one position that
    /// edit different entities, and the merge keeps both. The same proposal
    /// appended on two devices has one digest, and stays one item. `null` on
    /// an item written with its set, which no other write shares a position
    /// with (ADR 0177).
    String? proposalId,

    /// The index this item was first written at, while it no longer sits
    /// there. Two devices that append different items at one position both
    /// keep theirs: the merge orders items by this position and then by
    /// [ChangeItemIdentity.identityKey], so one of the two, and every item
    /// after it, moves (`mergeConcurrentChangeSets`, ADR 0177). `null` while
    /// the item is where it was written.
    int? origin,

    /// The task fields this proposal was made against, keyed as in
    /// `TaskMetadataSnapshot` (`title`, `status`, `priority`,
    /// `estimateMinutes`, `dueDate`, `languageCode`). Confirming applies the
    /// change only while the task still holds these values, so a late second
    /// application — the same item confirmed on two devices — cannot
    /// overwrite an edit the user made after the first. `null` when nothing
    /// was recorded; the change then applies unconditionally.
    Map<String, dynamic>? base,

    /// The fields of the entity this proposal edits, when that entity is not
    /// the task — a checklist item, a time entry, a project — as the proposal
    /// saw them, keyed as the tool's own arguments (`isChecked`, `title`,
    /// `startTime`, `endTime`, `summary`, `status`). Only the fields the
    /// proposal changes are recorded. Confirming applies the change only
    /// while the entity still holds them, as [base] does for the task
    /// (ADR 0097). Kept apart from [base] because a build that predates this
    /// field compares every entry of [base] with the task and would take an
    /// entry it does not know as an edit, applying nothing; such a build
    /// drops this field and applies the change unconditionally, as before.
    Map<String, dynamic>? targetBase,
  }) = _ChangeItem;

  factory ChangeItem.fromJson(Map<String, dynamic> json) =>
      _$ChangeItemFromJson(json);

  static final RegExp _whitespaceRegExp = RegExp(r'\s+');

  static const _updateTimeEntryToolName = 'update_time_entry';
  static const _createTimeEntryToolName = 'create_time_entry';

  /// Structural fingerprint from raw parts, without requiring a [ChangeItem].
  ///
  /// Useful when reconstructing fingerprints from persisted decision records
  /// that store `toolName` and `args` separately.
  ///
  /// The tool, then 64 bits of a SHA-256 over the args as sorted JSON: short
  /// enough for the agent to quote back when it retracts a proposal, and
  /// equal only for equal args. The collection hash it replaced summed each
  /// entry's hash, so two proposals swapping values between keys
  /// (`{title: A, body: B}` and `{title: B, body: A}`) shared one, and the
  /// second was dropped as a duplicate or inherited the first's rejection.
  static String fingerprintFromParts(
    String toolName,
    Map<String, dynamic> args,
  ) =>
      '$toolName:'
      '${sha256.convert(utf8.encode(sortedJsonEncode(args))).toString().substring(0, 16)}';

  /// Structural fingerprint based on `toolName` and `args`.
  ///
  /// Ignores `status` and `humanSummary` so that two items proposing the
  /// same mutation are considered equal regardless of presentation.
  static String fingerprint(ChangeItem item) =>
      fingerprintFromParts(item.toolName, item.args);

  /// User-visible duplicate key based on the mutation tool and the rendered
  /// proposal text.
  ///
  /// Structural fingerprints catch identical tool arguments. This key catches
  /// the companion case where different argument shapes render the exact same
  /// suggestion to the user (for example two checklist item ids resolving to
  /// `Check off: "Address CodeRabbit review comments"`).
  static String? displayDuplicateKey(ChangeItem item) =>
      displayDuplicateKeyFromParts(
        item.toolName,
        item.humanSummary,
        args: item.args,
      );

  /// User-visible duplicate key from raw parts, without requiring a
  /// [ChangeItem].
  ///
  /// A time-entry edit is keyed per target entry as well: two entries given
  /// the same new text render the same line, yet are two different edits. A
  /// new time entry is keyed by its full start and end: its line shows only
  /// `HH:mm`, so the same hours on two days read identically, yet are two
  /// sessions. A proposal under a retired tool name is keyed as its successor.
  static String? displayDuplicateKeyFromParts(
    String toolName,
    String humanSummary, {
    Map<String, dynamic>? args,
  }) {
    final normalizedSummary = humanSummary
        .trim()
        .replaceAll(_whitespaceRegExp, ' ')
        .toLowerCase();
    if (normalizedSummary.isEmpty) return null;

    final call = upgradeRetiredTaskAgentToolCall(toolName, args ?? const {});
    final buffer = StringBuffer('${call.toolName}:$normalizedSummary');
    final entryId = call.toolName == _updateTimeEntryToolName
        ? _trimmedId(call.args['entryId'])
        : null;
    if (entryId != null) buffer.write('|entry:$entryId');
    if (call.toolName == _createTimeEntryToolName) {
      buffer.write(
        '|start:${call.args['startTime']}|end:${call.args['endTime']}',
      );
    }
    return buffer.toString();
  }

  static String? _trimmedId(Object? id) {
    if (id is! String) return null;
    final trimmed = id.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Derives the overall `ChangeSetStatus` from a list of item statuses.
  ///
  /// Mirrors the contract enforced by both `ChangeSetConfirmationService`
  /// (user confirm/reject) and `SuggestionRetractionService` (agent
  /// retraction): when every item is resolved the set is resolved; when
  /// some are still pending the set is partiallyResolved; when none have
  /// been touched the set stays pending.
  static ChangeSetStatus deriveSetStatus(List<ChangeItem> items) {
    final anyResolved = items.any((i) => i.status != ChangeItemStatus.pending);
    if (!anyResolved) return ChangeSetStatus.pending;
    final allResolved = items.every(
      (i) => i.status != ChangeItemStatus.pending,
    );
    return allResolved
        ? ChangeSetStatus.resolved
        : ChangeSetStatus.partiallyResolved;
  }

  /// How final [status] is, for two concurrent versions of one item at the
  /// same [revision]: a confirmed change took effect, so it outranks every
  /// status that says it did not, and any decision outranks `pending`.
  static int statusRank(ChangeItemStatus status) => switch (status) {
    ChangeItemStatus.pending => 0,
    ChangeItemStatus.deferred => 1,
    ChangeItemStatus.retracted => 2,
    ChangeItemStatus.rejected => 3,
    ChangeItemStatus.confirmed => 4,
  };

  /// The set's `resolvedAt` after a write moves it to [newStatus]: the
  /// latest time the set was resolved, which only moves forward.
  ///
  /// Resolving an open set stamps [now], or just after an earlier
  /// resolution that a clock behind it would otherwise stamp before; an
  /// idempotent re-resolve keeps the original time. Any other status keeps
  /// the value. Clearing it on a reopen dropped a time the row it replaced
  /// held, so a device that merged instead of replacing kept it, and devices
  /// disagreed under one clock. Read it only while the set is resolved.
  static DateTime? deriveResolvedAt({
    required ChangeSetStatus newStatus,
    required ChangeSetStatus existingStatus,
    required DateTime? existingResolvedAt,
    required DateTime now,
  }) {
    if (newStatus != ChangeSetStatus.resolved) return existingResolvedAt;
    if (existingStatus == ChangeSetStatus.resolved) {
      return existingResolvedAt ?? now;
    }
    if (existingResolvedAt == null || now.isAfter(existingResolvedAt)) {
      return now;
    }
    return existingResolvedAt.add(const Duration(microseconds: 1));
  }
}

/// Writes of a [ChangeItem] that count as a change of it.
extension ChangeItemRevision on ChangeItem {
  /// This item moved to [newStatus], one [ChangeItem.revision] later.
  ChangeItem withStatus(ChangeItemStatus newStatus) =>
      copyWith(status: newStatus, revision: (revision ?? 0) + 1);

  /// This item with [newArgs], one [ChangeItem.revision] later.
  ChangeItem withArgs(Map<String, dynamic> newArgs) =>
      copyWith(args: newArgs, revision: (revision ?? 0) + 1);
}

/// Which proposal a [ChangeItem] is, wherever a merge has moved it.
extension ChangeItemIdentity on ChangeItem {
  /// The position this item was written at, as the item at [index].
  int originAt(int index) => origin ?? index;

  /// The proposal this item is, as the item at [index]: the position it was
  /// written at, its tool, its summary and its [ChangeItem.proposalId] —
  /// what a merge treats as one proposal. Not its current arguments, which a
  /// placeholder resolution rewrites. Ordered as the merge orders items: by
  /// position, then by the rest.
  String identityKey(int index) =>
      '${originAt(index).toString().padLeft(_originDigits, '0')}'
      '\u0000$toolName\u0000$humanSummary\u0000${proposalId ?? ''}';

  static const _originDigits = 10;

  /// Whether a decision recorded for the item at [decisionIndex] with
  /// [decidedTool] and [decidedSummary] is about this item, as the item at
  /// [index]. A decision records the position its item was written at
  /// ([originAt]), so it still names the item after a merge moved it; the
  /// tool and the summary — what [identityKey] holds besides the position —
  /// tell apart two items written at one position. A decision without a
  /// summary (an older row) is matched by position and tool alone.
  bool isDecidedBy(
    int index, {
    required int decisionIndex,
    required String decidedTool,
    String? decidedSummary,
  }) =>
      decisionIndex == originAt(index) &&
      decidedTool == toolName &&
      (decidedSummary == null || decidedSummary == humanSummary);

  /// This item placed at [index] of the change set [changeSetId], having
  /// been written at [originIndex]: where it moved, it records that position
  /// and the key of it, so that its effect stays the one it had; where it did
  /// not, neither is recorded. Two devices that hold the same item therefore
  /// write it the same way.
  ChangeItem placedAt(String changeSetId, int index, int originIndex) {
    final positional = '$changeSetId:$originIndex';
    final key = effectKey == positional ? null : effectKey;
    return index == originIndex
        ? copyWith(origin: null, effectKey: key)
        : copyWith(origin: originIndex, effectKey: key ?? positional);
  }
}

/// Proposals a wake appends to a change set that already exists.
extension ChangeItemAppend on ChangeItem {
  /// This proposal appended at [index] of the existing change set
  /// [changeSetId]: with a [ChangeItem.proposalId] digest of its tool,
  /// summary and arguments, and an effect key of its position and that
  /// digest. The same proposal appended on two devices has one identity and
  /// one key; proposals that differ in anything — an entry they edit, say —
  /// have their own, where the position alone gave them one (ADR 0177).
  ChangeItem appendedAt(String changeSetId, int index) {
    final digest = sha256
        .convert(utf8.encode(sortedJsonEncode([toolName, humanSummary, args])))
        .toString();
    return copyWith(
      proposalId: digest,
      effectKey: '$changeSetId:$index:$digest',
    );
  }
}

/// The identity of what confirming a [ChangeItem] does.
extension ChangeItemEffect on ChangeItem {
  /// The key every device derives this item's effect from, as the item at
  /// [index] of the change set [changeSetId]: its [ChangeItem.effectKey]
  /// when it carries one, otherwise its position. Both are the same on every
  /// device — the set is one synced row — and neither depends on who
  /// decided it, so two devices that confirm the item before they sync apply
  /// one effect (`lib/features/agents/tools/change_effect.dart`).
  String effectKeyIn(String changeSetId, int index) =>
      effectKey ?? '$changeSetId:$index';

  /// This item, reopened by an Undo that removes its effect, under a key of
  /// its own: confirming it again is a new effect, not a second application
  /// of the one the user took back — whose entity is a tombstone now, which
  /// the old key would find and create nothing. A late application of the
  /// undone decision, on a device that confirmed it before they synced,
  /// still carries the old key and still finds that tombstone (ADR 0097).
  ///
  /// Derived from the key and the revision the Undo read, so two devices
  /// that undo the same decision concurrently arrive at the same key.
  ChangeItem undoneIn(String changeSetId, int index) => copyWith(
    effectKey: '${effectKeyIn(changeSetId, index)}/undone@${revision ?? 0}',
  );
}
