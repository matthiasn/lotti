import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/ai/util/profile_resolver.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/service/task_document_agent_source.dart';
import 'package:lotti/features/documents/service/task_document_skill_generator.dart';
import 'package:lotti/features/documents/service/task_document_summarizer.dart';
import 'package:lotti/features/documents/state/document_trail.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';

/// Whether task documents are switched on (`enable_task_documents`): the
/// task's Documents section, "Write a document", and the document tools of
/// the task agent and the task's chat. False until the flag is read, so
/// nothing of the feature shows before the user's choice is known.
final Provider<bool> taskDocumentsEnabledProvider = Provider.autoDispose<bool>(
  (ref) =>
      ref.watch(configFlagProvider(enableTaskDocumentsFlag)).value ?? false,
  name: 'taskDocumentsEnabledProvider',
);

/// The [TaskDocumentRepository] over the app's journal. A version the user
/// writes by hand is handed to [taskDocumentSummarizerProvider], which says
/// what its text is; the write never waits for that.
final Provider<TaskDocumentRepository> taskDocumentRepositoryProvider =
    Provider<TaskDocumentRepository>(
      (ref) => TaskDocumentRepository(
        journalDb: ref.watch(journalDbProvider),
        persistenceLogic: ref.read(persistenceLogicProvider),
        journalRepository: ref.watch(journalRepositoryProvider),
        onHandWritten: (version) => ref
            .read(taskDocumentSummarizerProvider)
            .summarize(version)
            .ignore(),
      ),
      name: 'taskDocumentRepositoryProvider',
    );

/// A model that wrote a version: what it is called, and whether it runs on
/// this device — null when it is no longer in the AI settings, which are what
/// says so.
typedef TaskDocumentModel = ({String name, bool? runsOnThisDevice});

/// The model that wrote a version without the user's hand: as the version
/// carries it ([TaskDocumentVersionData.modelId]), else as the usage record of
/// its writing call does. A model no longer in the AI settings goes by its
/// provider's id. Null where neither is on record.
final FutureProviderFamily<
  TaskDocumentModel?,
  ({String versionId, String? modelId})
>
taskDocumentModelProvider = FutureProvider.autoDispose
    .family<TaskDocumentModel?, ({String versionId, String? modelId})>((
      ref,
      key,
    ) async {
      final id =
          key.modelId ??
          await ref.watch(
            aiArtifactModelIdProvider(
              AiArtifactReference(
                type: AiArtifactType.journalEntry,
                id: key.versionId,
              ),
            ).future,
          );
      if (id == null) return null;
      final models = await ref.watch(
        aiConfigByTypeControllerProvider(AiConfigType.model).future,
      );
      final known = models
          .whereType<AiConfigModel>()
          .where((model) => model.providerModelId == id)
          .toList();
      if (known.isEmpty) return (name: id, runsOnThisDevice: null);
      final providers = await ref.watch(
        aiConfigByTypeControllerProvider(AiConfigType.inferenceProvider).future,
      );
      // The record has no provider, and two may offer the same model: where it
      // ran is said only when all of them agree.
      final places = {
        for (final model in known)
          switch (providers
              .whereType<AiConfigInferenceProvider>()
              .where((provider) => provider.id == model.inferenceProviderId)
              .firstOrNull) {
            final provider? => ProviderConfig.runsOnThisDevice(provider),
            null => null,
          },
      };
      return (
        name: known.first.name,
        runsOnThisDevice: places.length == 1 ? places.single : null,
      );
    }, name: 'taskDocumentModelProvider');

/// Describes a hand-written version with the model of the profile that
/// drives its task — the agent's, else the category's — where the task's
/// category has automatic inference switched on. Without that switch, or on
/// a task no profile drives, nothing is described and nothing is sent.
final Provider<TaskDocumentSummarizer> taskDocumentSummarizerProvider =
    Provider<TaskDocumentSummarizer>(
      (ref) => TaskDocumentSummarizer(
        runner: ref.watch(skillInferenceRunnerProvider),
        repository: ref.watch(taskDocumentRepositoryProvider),
        allowsAutomaticInference: (taskId) =>
            ref.read(categoryAutomationLookupProvider)(taskId),
        resolveProfile: (taskId) => ref
            .read(profileAutomationResolverProvider)
            .resolveForSubject(taskId),
        logger: ref.watch(domainLoggerProvider),
      ),
      name: 'taskDocumentSummarizerProvider',
    );

/// The documents feature's `TaskDocumentSource` for the task agent; the
/// composition root wires it into `taskDocumentSourceProvider`.
final taskDocumentAgentSourceProvider = Provider<TaskDocumentAgentSource>(
  (ref) => TaskDocumentAgentSource(ref.watch(taskDocumentRepositoryProvider)),
  name: 'taskDocumentAgentSourceProvider',
);

/// The documents feature's `TaskDocumentGenerator`, which writes a proposed
/// document once the user starts it; the composition root wires it into
/// `taskDocumentGeneratorProvider` (ADR 0187).
final taskDocumentSkillGeneratorProvider = Provider<TaskDocumentSkillGenerator>(
  (ref) {
    final resolver = ProfileResolver(
      aiConfigRepository: ref.watch(aiConfigRepositoryProvider),
      domainLogger: ref.watch(domainLoggerProvider),
    );
    return TaskDocumentSkillGenerator(
      runner: ref.watch(skillInferenceRunnerProvider),
      skills: ref.watch(documentSkillLibraryProvider),
      resolveProfile: (profileId) => profileId == null
          ? resolver.resolveDefaultProfile()
          : resolver.resolveByProfileId(profileId),
    );
  },
  name: 'taskDocumentSkillGeneratorProvider',
);

/// The live documents linked from a task, oldest first, so a new one joins
/// the end of the section and none moves. Follows the task's links and every
/// linked entry, so a new document, a rename or a version that lands — here
/// or by sync — shows at once, without a reload.
final ProviderFamily<List<TaskDocumentEntry>, String> taskDocumentsProvider =
    Provider.autoDispose.family<List<TaskDocumentEntry>, String>(
      (ref, taskId) => liveTaskDocuments(
        ref.watch(resolvedOutgoingLinkedEntriesProvider(taskId)),
      ),
      name: 'taskDocumentsProvider',
    );

/// Which document of which task: the family key of the providers that follow
/// one document.
typedef TaskDocumentKey = ({String taskId, String documentId});

/// Document `documentId` of task `taskId` as stored now — live, like
/// [taskDocumentsProvider] — or null once it is deleted.
final ProviderFamily<TaskDocumentEntry?, TaskDocumentKey> taskDocumentProvider =
    Provider.autoDispose.family<TaskDocumentEntry?, TaskDocumentKey>(
      (ref, key) => ref
          .watch(taskDocumentsProvider(key.taskId))
          .where((document) => document.id == key.documentId)
          .firstOrNull,
      name: 'taskDocumentProvider',
    );

/// Whether document `documentId` is known to be gone from task `taskId` —
/// deleted, or never one of its documents — as opposed to not read yet.
///
/// [taskDocumentProvider] is null in both cases: the task's links and each
/// linked entry load one after the other. A page that took null for
/// "deleted" would say so on every cold open, and would close a review the
/// route had just asked for. False while anything that could still produce
/// the document is loading.
final ProviderFamily<bool, TaskDocumentKey> taskDocumentGoneProvider = Provider
    .autoDispose
    .family<bool, TaskDocumentKey>((ref, key) {
      if (ref.watch(taskDocumentProvider(key)) != null) return false;
      final links = ref
          .watch(linkedEntriesControllerProvider(key.taskId))
          .value;
      if (links == null) return false;
      if (!links.any((link) => link.toId == key.documentId)) return true;
      return ref.watch(entryControllerProvider(key.documentId)).hasValue;
    }, name: 'taskDocumentGoneProvider');

/// The version a document shows, or null before its first one. Read again
/// only when the document moves to another version — a rename alone reads
/// nothing — and, being a future, keeps the version it had while the next
/// one loads, so the text on screen is replaced in place, never blanked.
final FutureProviderFamily<TaskDocumentVersionEntry?, TaskDocumentKey>
taskDocumentCurrentVersionProvider = FutureProvider.autoDispose
    .family<TaskDocumentVersionEntry?, TaskDocumentKey>((ref, key) async {
      ref.watch(
        taskDocumentProvider(key).select((document) => document?.data.current),
      );
      final document = ref.read(taskDocumentProvider(key));
      if (document == null) return null;
      return ref.read(taskDocumentRepositoryProvider).currentVersion(document);
    }, name: 'taskDocumentCurrentVersionProvider');

/// Every version of a document, newest first, read again whenever the
/// document moves to another version.
final FutureProviderFamily<List<TaskDocumentVersionEntry>, TaskDocumentKey>
taskDocumentVersionsProvider = FutureProvider.autoDispose
    .family<List<TaskDocumentVersionEntry>, TaskDocumentKey>((ref, key) {
      ref.watch(
        taskDocumentProvider(key).select((document) => document?.data.current),
      );
      return ref.read(taskDocumentRepositoryProvider).versions(key.documentId);
    }, name: 'taskDocumentVersionsProvider');

/// Who the text of a document is from: its first writer, and whoever changed
/// it after. A null `writer` or `changer` with its flag set is a model that is
/// not on record.
typedef TaskDocumentAuthors = ({
  /// The user wrote the first text themselves.
  bool isWrittenByUser,
  TaskDocumentModel? writer,

  /// Another model than the writer changed it since; the last one that did.
  bool isChangedByModel,
  TaskDocumentModel? changer,

  /// The user edited what a model wrote.
  bool isEditedByUser,

  /// Whether every model that wrote any of it runs here; false as soon as one
  /// does not, null while that is not known of one, or where none wrote.
  bool? stayedOnThisDevice,
});

/// The [TaskDocumentAuthors] of the text a document shows, along the versions
/// it came from ([documentLineage]); null before its first version.
final FutureProviderFamily<TaskDocumentAuthors?, TaskDocumentKey>
taskDocumentAuthorsProvider = FutureProvider.autoDispose
    .family<TaskDocumentAuthors?, TaskDocumentKey>((ref, key) async {
      final current = ref.watch(
        taskDocumentProvider(
          key,
        ).select((document) => document?.data.current?.id),
      );
      final lineage = documentLineage(
        await ref.watch(taskDocumentVersionsProvider(key).future),
        current,
      );
      if (lineage.isEmpty) return null;
      Future<TaskDocumentModel?> modelOf(TaskDocumentVersionEntry version) =>
          ref.watch(
            taskDocumentModelProvider((
              versionId: version.id,
              modelId: version.data.modelId,
            )).future,
          );
      bool byModel(TaskDocumentVersionEntry version) =>
          version.data.author == TaskDocumentAuthor.agent;
      final first = lineage.first;
      final writer = byModel(first) ? await modelOf(first) : null;
      var isChangedByModel = false;
      TaskDocumentModel? changer;
      final places = {if (byModel(first)) writer?.runsOnThisDevice};
      for (final version in lineage.skip(1).where(byModel)) {
        final model = await modelOf(version);
        places.add(model?.runsOnThisDevice);
        if (byModel(first) && model == writer) continue;
        isChangedByModel = true;
        changer = model;
      }
      return (
        isWrittenByUser: !byModel(first),
        writer: writer,
        isChangedByModel: isChangedByModel,
        changer: changer,
        isEditedByUser:
            byModel(first) && lineage.any((version) => !byModel(version)),
        stayedOnThisDevice: places.contains(false)
            ? false
            : places.length == 1
            ? places.single
            : null,
      );
    }, name: 'taskDocumentAuthorsProvider');
