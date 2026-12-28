import 'dart:convert';
import 'dart:io';

import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/utils/file_utils.dart';

/// Abstraction for loading journal entities and related attachments when
/// processing sync messages.
abstract class SyncJournalEntityLoader {
  Directory? get documentsDirectory;

  Future<JournalEntity> load({
    required String jsonPath,
    VectorClock? incomingVectorClock,
    String? attachmentEventId,
  });

  /// Fetches the media [entity] refers to when it is missing here, as [load]
  /// does, for an entity that arrived inside its message. Never throws for a
  /// failed download: the entry applies without its media.
  Future<void> ensureMedia(JournalEntity entity);
}

/// Loads journal entities from the documents directory on disk.
class FileSyncJournalEntityLoader implements SyncJournalEntityLoader {
  const new({this.documentsDirectory});

  @override
  final Directory? documentsDirectory;

  @override
  Future<JournalEntity> load({
    required String jsonPath,
    VectorClock? incomingVectorClock,
    String? attachmentEventId,
  }) async {
    final documentsDirectory =
        this.documentsDirectory ?? getDocumentsDirectory();
    final candidateFile = resolveJsonCandidateFileInDirectory(
      jsonPath,
      documentsDirectory,
    );
    final jsonString = await candidateFile.readAsString();
    return JournalEntity.fromJson(
      jsonDecode(jsonString) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> ensureMedia(JournalEntity entity) async {}
}
