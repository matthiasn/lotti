import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/agents/change_set.dart';

part 'query_chat_models.freezed.dart';
part 'query_chat_models.g.dart';

/// What a query conversation is about.
///
/// [journal] spans the page's category selection, or every category the
/// reader may see without one; it has no home entry.
/// [unknown] is what a kind added by a newer build decodes to: such a chat is
/// unavailable rather than undecodable, so a synced chat of a future kind is
/// never skipped for good.
enum QueryScopeKind { task, project, category, journal, unknown }

enum QuerySourceKind { text, recording, task, project, checklist }

/// Stable home association. Category and visibility are resolved afresh.
@freezed
abstract class QueryScope with _$QueryScope {
  const factory({
    @JsonKey(unknownEnumValue: QueryScopeKind.unknown)
    required QueryScopeKind kind,
    required String id,
  }) = _QueryScope;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$QueryScopeFromJson(json);

  /// The journal-wide scope over the categories [categoryIds] — the page's
  /// category selection, where `''` is the uncategorized bucket — or over
  /// every visible category when the selection is empty. The selection is
  /// part of the id, so each selection keeps its own chats.
  factory journalIn(Set<String> categoryIds) => categoryIds.isEmpty
      ? journal
      : QueryScope(
          kind: QueryScopeKind.journal,
          id: '${journal.id}:${(categoryIds.toList()..sort()).join(',')}',
        );

  /// The journal-wide conversation scope over every category the reader may
  /// see.
  static const journal = QueryScope(
    kind: QueryScopeKind.journal,
    id: 'journal',
  );

  /// Whether the scope is anchored on a home entry (a task or a project).
  bool get hasHome =>
      kind == QueryScopeKind.task || kind == QueryScopeKind.project;

  /// Whether the scope reaches past a single category: the journal, over
  /// the page's category selection or every visible category.
  bool get spansCategories => kind == QueryScopeKind.journal;

  /// For a journal-wide scope narrowed to a category selection, that
  /// selection (`''` for uncategorized); null for every other scope, and for
  /// the journal over every visible category.
  Set<String>? get journalCategoryIds {
    if (!spansCategories) return null;
    final prefix = '${journal.id}:';
    return id.startsWith(prefix)
        ? id.substring(prefix.length).split(',').toSet()
        : null;
  }
}

/// Visibility provenance survives source deletion. Current source metadata
/// takes precedence whenever it is available.
@freezed
abstract class QuerySourceRef with _$QuerySourceRef {
  const factory({
    required String id,
    required bool private,
    required bool categoryPrivate,
    String? categoryId,
  }) = _QuerySourceRef;

  factory fromJson(Map<String, dynamic> json) => _$QuerySourceRefFromJson(json);
}

/// A verified contiguous passage in one identified stored text version.
/// Offsets address [sourceText], the saved surrounding text window, using Dart
/// string offsets. They are neither whole-document offsets nor audio timestamps.
@freezed
abstract class QueryEvidence with _$QueryEvidence {
  const factory({
    required QuerySourceRef source,
    required QuerySourceKind kind,
    required String label,
    required DateTime sourceDate,
    required String textVersion,
    required String fingerprint,
    required String sourceText,
    required int start,
    required int end,
    required String summary,
    DateTime? textVersionDate,
    @Default([]) List<String> affiliations,
    @Default(false) bool outsideHome,
    @Default('') String relevance,
  }) = _QueryEvidence;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$QueryEvidenceFromJson(json);

  bool get hasValidPassage =>
      start >= 0 && end > start && end <= sourceText.length;

  String get quote => hasValidPassage ? sourceText.substring(start, end) : '';
}

@freezed
abstract class QueryCoverage with _$QueryCoverage {
  const factory({
    @Default(0) int checked,
    @Default(0) int missingTranscripts,
    @Default(false) bool incomplete,
    @Default(false) bool expanded,
    // Null denotes historical answers that did not record scope-layer counts.
    int? homeChecked,
    int? categoryChecked,
    @Default([]) List<QuerySourceRef> unreadableSources,
  }) = _QueryCoverage;

  factory fromJson(Map<String, dynamic> json) => _$QueryCoverageFromJson(json);
}

/// One question an answer asks instead of proposing: the agent needs the
/// user's reply before it can propose the change. [options] are the short
/// replies offered to tap, empty when only the user can know the answer;
/// [forDocument] when the change is a document, which the user may have
/// written without answering.
@freezed
abstract class QueryClarification with _$QueryClarification {
  const factory({
    @Default([]) List<String> options,
    @Default(false) bool forDocument,
  }) = _QueryClarification;

  factory fromJson(Map<String, dynamic> json) =>
      _$QueryClarificationFromJson(json);
}

/// Immutable chat events. They are stored outside the agent's
/// working-message DAG, which keeps a crawler's rejected candidates out of
/// it. What is said in a task's chats — not proposals still waiting there —
/// reaches the task's agent as sources of its log, like a note
/// (`TaskChatLog`, ADR 0237).
@freezed
sealed class QueryChatEventData with _$QueryChatEventData {
  const factory created({
    required QueryScope scope,
    required String title,
    @Default(false) bool private,
    // The document proposal on the task's card this chat was opened to talk
    // through. Once a document is written here, that one is withdrawn.
    ChangeItem? discusses,
    // The document this chat is about: a request in it changes that one.
    @JsonKey(includeIfNull: false) String? documentId,
  }) = QueryChatCreated;

  const factory renamed({
    required String title,
    @Default(false) bool private,
  }) = QueryChatRenamed;

  const factory archived({required bool archived}) = QueryChatArchived;

  const factory deleted({required bool forget}) = QueryChatDeleted;

  const factory read({required String throughEventId}) = QueryChatRead;

  const factory question({
    required String text,
    @Default(false) bool private,
    @Default([]) List<QuerySourceRef> dependencies,
  }) = QueryChatQuestion;

  const factory answer({
    required String questionId,
    required String text,
    required QueryCoverage coverage,
    // Summary owners stay live and in scope after save, sync, and reload.
    @Default(false) bool summaryBased,
    // Validated answer attributions, distinct from broader privacy dependencies.
    @Default([]) List<String> summaryOwnerIds,
    @Default(false) bool private,
    @Default([]) List<QueryEvidence> evidence,
    @Default([]) List<QuerySourceRef> dependencies,
    @Default([]) List<String> recalledMemoryIds,
    // Draft tool arguments belong to this chat; no executable change set
    // exists until the user accepts the inline review.
    @Default([]) List<ChangeItem> proposedActions,
    // Set when the answer asks the user something before it can propose.
    QueryClarification? clarification,
  }) = QueryChatAnswer;

  const factory actionDecision({
    required String questionId,
    required bool approved,
  }) = QueryChatActionDecision;

  const factory failed({required String questionId}) = QueryChatFailed;

  const factory cancelled({required String questionId}) = QueryChatCancelled;

  const factory memory({
    required String questionId,
    required String text,
    @Default(false) bool private,
    @Default([]) List<QuerySourceRef> dependencies,
    @Default([]) List<String> recalledMemoryIds,
  }) = QueryChatMemory;

  factory fromJson(Map<String, dynamic> json) =>
      _$QueryChatEventDataFromJson(json);
}
