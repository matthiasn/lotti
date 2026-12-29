import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/query/query_journal_crawler.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';

/// Dictation into a scope's chat, through the profile its recordings
/// transcribe through (`subjectDictationProvider`), whatever model the agent
/// thinks with.
///
/// The words go to a provider, so the scope is checked around every take: one
/// that is hidden, or moved, or whose transcription model changed while the
/// model was looked up, sends no audio anywhere.
final ProviderFamily<SubjectDictation, QueryScope> queryDictationProvider =
    Provider.family<SubjectDictation, QueryScope>((ref, scope) {
      final access = ref.watch(querySourceAccessProvider);
      final dictation = ref.watch(
        scope.kind == QueryScopeKind.category
            ? categoryDictationProvider(scope.id)
            : subjectDictationProvider(scope.id),
      );
      return SubjectDictation(
        proposeCorrections: dictation.proposeCorrections,
        dictionaryCategory: dictation.dictionaryCategory,
        resolveTarget: () async {
          final initial = await access.load([scope.id]);
          final categoryId = _categoryId(initial, scope);
          final target = await dictation.resolveTarget();
          final again = await dictation.resolveTarget();
          final current = await access.load([scope.id]);
          if (_categoryId(current, scope) != categoryId ||
              again.model.id != target.model.id ||
              again.provider.id != target.provider.id ||
              (initial.showPrivate && !current.showPrivate)) {
            throw const QueryScopeUnavailable();
          }
          return target;
        },
      );
    }, name: 'queryDictationProvider');

String? _categoryId(QueryAccessSnapshot snapshot, QueryScope scope) {
  if (scope.kind == QueryScopeKind.category) {
    if (!snapshot.allowsCategory(scope.id)) {
      throw const QueryScopeUnavailable();
    }
    return scope.id;
  }
  final home = snapshot.entries[scope.id];
  if (home == null || !snapshot.allowsEntry(home)) {
    throw const QueryScopeUnavailable();
  }
  return home.meta.categoryId;
}
