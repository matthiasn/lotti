import 'dart:io';

import 'package:intl/intl.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/atomic_write.dart';
import 'package:lotti/utils/audio_utils.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

Uuid uuid = const Uuid();

String folderForJournalEntity(JournalEntity journalEntity) {
  return journalEntity.map(
    habitCompletion: (_) => 'habit_completion',
    journalAudio: (_) => 'audio',
    journalEntry: (_) => 'text_entries',
    event: (_) => 'events',
    aiResponse: (_) => 'ai_responses',
    journalImage: (_) => 'images',
    journalVideo: (_) => 'videos',
    measurement: (_) => 'measurement',
    quantitative: (_) => 'quantitative',
    workout: (_) => 'workout',
    survey: (_) => 'surveys',
    task: (_) => 'tasks',
    checklist: (_) => 'checklist',
    checklistItem: (_) => 'checklist_item',
    dayPlan: (_) => 'day_plans',
    rating: (_) => 'ratings',
    project: (_) => 'projects',
    relationship: (_) => 'relationships',
    checkIn: (_) => 'check_ins',
    goal: (_) => 'goals',
    pullRequest: (_) => 'pull_requests',
    taskDocument: (_) => 'task_documents',
    taskDocumentVersion: (_) => 'task_document_versions',
    socialPost: (_) => 'social_posts',
    listen: (_) => 'listens',
  );
}

String typeSuffix(JournalEntity journalEntity) {
  return journalEntity.map(
    habitCompletion: (_) => 'habit_completion',
    journalAudio: (_) => 'audio',
    journalEntry: (_) => 'text',
    journalImage: (_) => 'image',
    journalVideo: (_) => 'video',
    measurement: (_) => 'measurement',
    quantitative: (_) => 'quantitative',
    workout: (_) => 'workout',
    survey: (_) => 'survey',
    task: (_) => 'task',
    event: (_) => 'event',
    aiResponse: (_) => 'ai_response',
    checklist: (_) => 'checklist',
    checklistItem: (_) => 'checklist_item',
    dayPlan: (_) => 'day_plan',
    rating: (_) => 'rating',
    project: (_) => 'project',
    relationship: (_) => 'relationship',
    checkIn: (_) => 'check_in',
    goal: (_) => 'goal',
    pullRequest: (_) => 'pull_request',
    taskDocument: (_) => 'task_document',
    taskDocumentVersion: (_) => 'task_document_version',
    socialPost: (_) => 'social_post',
    listen: (_) => 'listen',
  );
}

String entityPath(JournalEntity journalEntity, Directory docDir) {
  return '${docDir.path}${relativeEntityPath(journalEntity)}';
}

String relativeEntityPath(JournalEntity journalEntity) {
  return journalEntity.maybeMap(
    journalImage: (JournalImage journalImage) =>
        '${getRelativeImagePath(journalImage)}.json',
    journalAudio: (journalAudio) =>
        '${AudioUtils.getRelativeAudioPath(journalAudio)}.json',
    journalVideo: (video) => '${getRelativeVideoPath(video)}.json',
    orElse: () {
      final df = DateFormat('yyyy-MM-dd');
      final dateSubFolder = df.format(journalEntity.meta.createdAt);
      final folder = folderForJournalEntity(journalEntity);
      final entityType = typeSuffix(journalEntity);
      final fileName = '${journalEntity.meta.id}.$entityType.json';
      return '/$folder/$dateSubFolder/$fileName';
    },
  );
}

/// Resolves a user-provided [jsonPath] against the app's documents directory,
/// ensuring it does not escape the sandbox. Returns a [File] pointing to the
/// normalized candidate path or throws [FileSystemException] if the resolved
/// path is outside the documents directory.
File resolveJsonCandidateFile(String jsonPath) {
  return resolveJsonCandidateFileInDirectory(
    jsonPath,
    getDocumentsDirectory(),
  );
}

/// Resolves [jsonPath] against an explicit [documentsDirectory].
///
/// Production callers normally use [resolveJsonCandidateFile]. The explicit
/// variant supports multi-sandbox integration harnesses while preserving the
/// same traversal guard.
File resolveJsonCandidateFileInDirectory(
  String jsonPath,
  Directory documentsDirectory,
) {
  final normalized = normalize(jsonPath);
  final relative = normalized.startsWith(separator)
      ? normalized.substring(1)
      : normalized;
  final candidate = normalize(join(documentsDirectory.path, relative));
  final docPath = normalize(documentsDirectory.path);
  if (!isWithin(docPath, candidate) && docPath != candidate) {
    throw FileSystemException(
      'jsonPath resolves outside documents directory',
      jsonPath,
    );
  }
  return File(candidate);
}

Future<void> saveJson(String path, String json) async {
  // Ensure parent directory exists
  final target = File(path);
  await target.parent.create(recursive: true);
  // Use shared atomic writer; logging is optional to avoid hard dependency in tests
  final logger = getIt.isRegistered<DomainLogger>()
      ? getIt<DomainLogger>()
      : null;
  await atomicWriteString(
    text: json,
    filePath: path,
    logging: logger,
    subDomain: 'file_utils.saveJson',
  );
}

/// Creates an attachment directory below the app documents directory.
///
/// Persisted attachment paths may carry a metadata-only leading separator;
/// stripping it before [join] prevents both absolute-path resolution and the
/// legacy missing-separator sibling-directory bug.
Future<String> createAssetDirectory(String relativePath) async {
  final docDir = getDocumentsDirectory();
  final normalizedRelativePath = relativePath
      .replaceAll(r'\', '/')
      .replaceFirst(RegExp('^/+'), '');
  final directory = await Directory(
    join(docDir.path, normalizedRelativePath),
  ).create(recursive: true);
  return directory.path;
}

Directory getDocumentsDirectory() {
  return getIt<Directory>();
}

Future<Directory> findDocumentsDirectory() async {
  final docDir = await getApplicationDocumentsDirectory();
  final appSupportDir = await getApplicationSupportDirectory();

  if (Platform.isWindows || Platform.isLinux) {
    return appSupportDir;
  } else {
    return docDir;
  }
}

/// Normalizes a relative path into a canonical attachment index key.
///
/// Coerces backslashes to forward slashes, strips leading separators,
/// and ensures a single leading '/'.
String normalizeAttachmentIndexKey(String rawPath) {
  final normalized = rawPath.replaceAll(r'\', '/');
  final trimmed = normalized.replaceFirst(RegExp('^/+'), '');
  return '/$trimmed';
}

/// Path segment for agent entity files.
const agentEntitiesSegment = '/agent_entities/';

/// Path segment for agent link files.
const agentLinksSegment = '/agent_links/';

/// Segment under which dequeue-time outbox bundle payloads are stored.
/// Each bundle gets a fresh UUID-named file because the bundle has no
/// persistent identity — it's a transport-time aggregate built by
/// `OutboxProcessor`.
const outboxBundlesSegment = '/outbox_bundles/';

/// Path segment for synced notification payload files.
const notificationsSegment = '/notifications/';

/// Segment under which deep-backfill inventory and request record lists are
/// uploaded. Like outbox bundles they have no persistent identity: each
/// upload gets a fresh UUID-named path.
const deepBackfillSegment = '/deep_backfill/';

/// Returns the documents-directory-relative path for the record lists of a
/// deep-backfill message, including a leading `/`. Uses
/// `/deep_backfill/<uploadId>.json`.
String relativeDeepBackfillPath(String uploadId) {
  return '$deepBackfillSegment${Uri.encodeComponent(uploadId)}.json';
}

/// Returns `true` if [relativePath] points to an agent sync payload file.
///
/// Entity/link payloads use the entity ID in the path and can be legitimately
/// updated in-place (e.g. a ChangeSetEntity moving from pending to resolved).
bool isAgentPayloadPath(String relativePath) =>
    relativePath.contains(agentEntitiesSegment) ||
    relativePath.contains(agentLinksSegment);

/// Returns the documents-directory-relative path for an agent entity JSON
/// file, including a leading `/`. Uses `/agent_entities/<id>.json`.
String relativeAgentEntityPath(String entityId) {
  return '$agentEntitiesSegment$entityId.json';
}

/// Returns the documents-directory-relative path for an agent link JSON
/// file, including a leading `/`. Uses `/agent_links/<id>.json`.
String relativeAgentLinkPath(String linkId) {
  return '$agentLinksSegment$linkId.json';
}

/// Returns the documents-directory-relative path for a dequeue-time outbox
/// bundle payload file, including a leading `/`. Uses
/// `/outbox_bundles/<bundleId>.json`.
///
/// The path describes the on-disk cache shape (plain JSON, post-decode);
/// the wire upload adds `.gz` to the display name and signals compression
/// via `extraContent.encoding = "gzip"`, mirroring the convention agent
/// payloads use (`agent_entities/<id>.json` on disk; `<id>.json.gz` on the
/// wire). The bundle is a single gzipped JSON manifest carrying the full
/// payload of every child the receiver needs to apply (envelopes plus the
/// database content for file-backed types).
String relativeOutboxBundlePath(String bundleId) {
  return '$outboxBundlesSegment${Uri.encodeComponent(bundleId)}.json';
}

/// Returns the documents-directory-relative path for a notification JSON file,
/// including a leading `/`. Uses `/notifications/<id>.json`.
String relativeNotificationPath(String notificationId) {
  return '$notificationsSegment${Uri.encodeComponent(notificationId)}.json';
}

/// Segment under which synced embedding-vector attachments are stored.
const embeddingVectorsSegment = '/embedding_vectors/';

/// Returns the documents-directory-relative path for the vectors attachment
/// of one register version, including a leading `/`:
/// `/embedding_vectors/<entityId>/<modelId>/<hostId>-<counter>.json`.
///
/// One path per version, never reused: a receiver that already holds the
/// file of one version can never mistake it for another's.
String relativeEmbeddingVectorsPath({
  required String entityId,
  required String modelId,
  required String hostId,
  required int counter,
}) =>
    '$embeddingVectorsSegment${Uri.encodeComponent(entityId)}/'
    '${Uri.encodeComponent(modelId)}/'
    '${Uri.encodeComponent(hostId)}-$counter.json';
