import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/documents/logic/markdown_block_diff.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';

/// One step of a document's history: a version and what it changed against the
/// one it was written over.
typedef DocumentTrailStep = ({
  TaskDocumentVersionEntry version,

  /// It has nothing before it.
  bool isFirst,

  /// How much of the text changed; null when nothing did, or when the version
  /// before it is not on this device.
  MarkdownBlockDiffStats? stats,

  /// The number of the version it brought back.
  int? restoredNumber,

  /// How many entries it was written from that the one before it was not.
  int addedSources,

  /// How many sentences without a source the user said are right.
  int confirmed,
});

/// The steps of [versions], in their order. Pure.
List<DocumentTrailStep> documentTrail(List<TaskDocumentVersionEntry> versions) {
  final byId = {for (final version in versions) version.id: version};
  return [
    for (final version in versions) _step(version, byId),
  ];
}

DocumentTrailStep _step(
  TaskDocumentVersionEntry version,
  Map<String, TaskDocumentVersionEntry> byId,
) {
  final data = version.data;
  final base = byId[data.baseVersionId]?.data;
  final isChanged = base != null && base.markdown != data.markdown;
  int confirmedIn(TaskDocumentVersionEntry? it) =>
      it?.data.passages?.where((passage) => passage.confirmed).length ?? 0;
  final confirmed =
      confirmedIn(version) - confirmedIn(byId[data.baseVersionId]);
  return (
    version: version,
    isFirst: data.baseVersionId == null,
    stats: isChanged
        ? MarkdownBlockDiffStats.of(
            alignMarkdownBlocks(
              splitMarkdownBlocks(base.markdown),
              splitMarkdownBlocks(data.markdown),
            ),
          )
        : null,
    restoredNumber: byId[data.restoredFromVersionId]?.data.number,
    addedSources: base == null
        ? 0
        : {...?data.sourceIds}.difference({...?base.sourceIds}).length,
    confirmed: confirmed > 0 ? confirmed : 0,
  );
}

/// The versions the text of version [currentId] came from, oldest first: each
/// over the one before it. Going back to an earlier version leaves out what
/// was undone by it, and is itself nobody's text. Pure.
List<TaskDocumentVersionEntry> documentLineage(
  List<TaskDocumentVersionEntry> versions,
  String? currentId,
) {
  final byId = {for (final version in versions) version.id: version};
  final lineage = <TaskDocumentVersionEntry>[];
  final seen = <String>{};
  var version = byId[currentId];
  while (version != null && seen.add(version.id)) {
    final restored = version.data.restoredFromVersionId;
    if (restored != null && byId.containsKey(restored)) {
      version = byId[restored];
      continue;
    }
    lineage.add(version);
    version = byId[version.data.baseVersionId];
  }
  return lineage.reversed.toList();
}

/// The history of a document, newest first, worked out once for the versions
/// it has.
final FutureProviderFamily<List<DocumentTrailStep>, TaskDocumentKey>
documentTrailProvider = FutureProvider.autoDispose
    .family<List<DocumentTrailStep>, TaskDocumentKey>(
      (ref, key) async => documentTrail(
        await ref.watch(taskDocumentVersionsProvider(key).future),
      ),
      name: 'documentTrailProvider',
    );
