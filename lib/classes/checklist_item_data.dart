import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/change_source.dart';

export 'package:lotti/classes/change_source.dart';

part 'checklist_item_data.freezed.dart';
part 'checklist_item_data.g.dart';

@freezed
abstract class ChecklistItemData with _$ChecklistItemData {
  const factory({
    required String title,
    required bool isChecked,
    required List<String> linkedChecklists,
    @Default(false) bool isArchived,
    String? id,
    @Default(ChangeSource.user)
    @JsonKey(unknownEnumValue: ChangeSource.user)
    ChangeSource checkedBy,
    DateTime? checkedAt,
    @Default([]) List<ChecklistItemProvenance> approvalHistory,
    // When the title and the archived state last changed — the counterparts
    // of [checkedAt] that let a later edit supersede an approval even when
    // it lands back on the approved value. Stamped by [stampedAfter].
    DateTime? titleSetAt,
    DateTime? archivedSetAt,
  }) = _ChecklistItemData;

  factory fromJson(Map<String, dynamic> json) =>
      _$ChecklistItemDataFromJson(json);
  const new _();

  /// Approval backing the current checked state, independent of chat retention.
  /// Later title edits preserve it; a later direct toggle supersedes it.
  ChecklistItemProvenance? get checkedStateApproval {
    if (checkedBy != ChangeSource.user || checkedAt == null) return null;
    return _currentApproval((a) => a.isChecked, isChecked, checkedAt);
  }

  /// Approval backing the current title. Any later rename — direct or
  /// agent-applied, even one back to the approved title — supersedes it.
  ChecklistItemProvenance? get titleApproval {
    return _currentApproval((a) => a.title, title, titleSetAt);
  }

  /// Approval backing the current archived state. Any later archive or
  /// restore supersedes it, even one back to the approved state.
  ChecklistItemProvenance? get archivedStateApproval {
    return _currentApproval((a) => a.isArchived, isArchived, archivedSetAt);
  }

  /// This data as written over [previous] (null for a new item) at [now]:
  /// a field set by a receipt added in this write takes its approval time,
  /// and a field changed without one takes [now]. The one place title and
  /// archival times are kept, so no writer can forget them.
  ChecklistItemData stampedAfter(ChecklistItemData? previous, DateTime now) {
    final added = approvalHistory.skip(previous?.approvalHistory.length ?? 0);
    DateTime? stamp(
      Object? Function(ChecklistItemProvenance approval) approvedValue, {
      required bool changed,
      required DateTime? current,
    }) =>
        added.where((a) => approvedValue(a) != null).lastOrNull?.approvedAt ??
        (changed ? now : current);
    return copyWith(
      titleSetAt: stamp(
        (a) => a.title,
        changed: previous?.title != title,
        current: titleSetAt,
      ),
      archivedSetAt: stamp(
        (a) => a.isArchived,
        changed: previous == null
            ? isArchived
            : previous.isArchived != isArchived,
        current: archivedSetAt,
      ),
    );
  }

  /// The newest chat approval still backing any part of the current state —
  /// what the checklist row credits to the user rather than the agent.
  ChecklistItemProvenance? get currentChatApproval =>
      [
        checkedStateApproval,
        titleApproval,
        archivedStateApproval,
      ].nonNulls.fold(
        null,
        (newest, approval) =>
            newest == null || approval.approvedAt.isAfter(newest.approvedAt)
            ? approval
            : newest,
      );

  /// The newest receipt that approved a value for one field, provided it came
  /// from a user-approved chat suggestion and still matches [current].
  ChecklistItemProvenance? _currentApproval<T extends Object>(
    T? Function(ChecklistItemProvenance approval) approvedValue,
    T current,
    DateTime? setAt,
  ) {
    // The one the value was set by, which need not be the newest: a resolved
    // sync conflict keeps the approvals of every version (ADR 0227).
    for (final approval in approvalHistory.reversed) {
      if (approval.approvedAt != setAt) continue;
      final value = approvedValue(approval);
      if (value != null) {
        return approval.source == 'chat_suggestion' &&
                approval.approvedBy == 'user' &&
                value == current
            ? approval
            : null;
      }
    }
    return null;
  }
}

/// The actual confirmation gesture, rather than the number of changes in it.
@JsonEnum(fieldRename: FieldRename.snake)
enum ChecklistApprovalMode { individual, confirmAll }

/// Trusted approval receipt written with the checklist mutation, never parsed
/// from model tool arguments. Lotti's human actor is the local user; the host
/// identifies their approving device, not a fabricated account identity.
@freezed
abstract class ChecklistItemProvenance with _$ChecklistItemProvenance {
  const factory({
    required String approvedBy,
    required String approvalHost,
    required DateTime approvedAt,
    required ChecklistApprovalMode approvalMode,
    required String originatingMessageId,
    required String conversationId,
    required String changeSetId,
    required String decisionId,
    required String agentId,
    @Default('chat_suggestion') String source,
    @Default('task_agent') String appliedBy,
    // The values this approval set; null for a field the change left alone.
    bool? isChecked,
    String? title,
    bool? isArchived,
  }) = _ChecklistItemProvenance;

  factory fromJson(Map<String, dynamic> json) =>
      _$ChecklistItemProvenanceFromJson(json);
}
