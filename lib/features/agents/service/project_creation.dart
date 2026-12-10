import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/features/agents/service/agent_template_service.dart';
import 'package:lotti/features/agents/service/project_agent_service.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/project_agent_providers.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/file_utils.dart';

/// Creates an open project titled [title] in [categoryId] and gives it a
/// project agent, as the create form and the task's project picker both do.
///
/// [isPrivate] must match the task a picker creates it for: the picker only
/// lists, and `ProjectRepository.linkTaskToProject` only accepts, projects of
/// the task's own privacy.
///
/// Resolves to the project, or `null` when the write was refused. Throws what
/// the metadata or the write throws; the agent is provisioned on a best-effort
/// basis, so a missing template or a failed agent write is logged and leaves
/// the project in place.
///
/// Every service is read from [ref] before the first await, so the agent is
/// still provisioned when the caller's widget is gone by the time the write
/// returns.
Future<ProjectEntry?> createProjectWithAgent(
  WidgetRef ref, {
  required String title,
  required String? categoryId,
  DateTime? targetDate,
  bool isPrivate = false,
}) async {
  final repository = ref.read(projectRepositoryProvider);
  final templateService = ref.read(agentTemplateServiceProvider);
  final agentService = ref.read(projectAgentServiceProvider);
  final persistence = ref.read(persistenceLogicProvider);
  final logger = ref.read(domainLoggerProvider);
  final categoryProfileId = ref
      .read(entitiesCacheServiceProvider)
      ?.getCategoryById(categoryId)
      ?.defaultProfileId;

  final now = DateTime.now();
  final meta = await persistence.createMetadata(
    dateFrom: now,
    dateTo: now,
    categoryId: categoryId,
    private: isPrivate ? true : null,
  );
  final project = JournalEntity.project(
    meta: meta,
    data: ProjectData(
      title: title,
      status: ProjectStatus.open(
        id: uuid.v1(),
        createdAt: now,
        utcOffset: now.timeZoneOffset.inMinutes,
      ),
      dateFrom: now,
      dateTo: now,
      targetDate: targetDate,
    ),
  ) as ProjectEntry;

  final created = await repository.createProject(project: project);
  if (created == null) return null;

  await _provisionProjectAgent(
    logger: logger,
    templateService: templateService,
    agentService: agentService,
    projectId: created.meta.id,
    displayName: title,
    categoryId: categoryId,
    categoryProfileId: categoryProfileId,
  );
  return created;
}

/// Finds the first available projectAgent template and provisions an agent.
///
/// Accepts pre-captured service references so that provisioning succeeds
/// even if the caller's widget was closed during the preceding async gap
/// (e.g., the user dismissed the form or picker while `createProject` was
/// in-flight).
///
/// Prefers category-scoped templates when a category ID is available,
/// falling back to the global template list — consistent with the
/// task-agent flow in `task_agent_report_section.dart`.
/// Silently skips if no template exists — agent creation is non-fatal, and
/// a failure is reported to [logger].
///
/// The agent takes the category's default inference profile
/// ([categoryProfileId]), the same default a new task's agent gets, so a
/// project agent never silently runs on the template's built-in model when
/// the category says otherwise. A category without a default passes no
/// profile, and the agent keeps the template's profile or model — unlike a
/// task agent, which is created disabled in that case.
Future<void> _provisionProjectAgent({
  required DomainLogger logger,
  required AgentTemplateService templateService,
  required ProjectAgentService agentService,
  required String projectId,
  required String displayName,
  required String? categoryId,
  required String? categoryProfileId,
}) async {
  try {
    // Prefer category-scoped templates; fall back to global templates if
    // category lookup fails or yields no projectAgent template.
    var categoryTemplates = <AgentTemplateEntity>[];
    if (categoryId != null) {
      try {
        categoryTemplates = await templateService.listTemplatesForCategory(
          categoryId,
        );
      } catch (_) {
        // Continue with global fallback.
      }
    }
    var projectTemplate = categoryTemplates
        .where((t) => t.kind == AgentTemplateKind.projectAgent)
        .firstOrNull;
    if (projectTemplate == null) {
      final globalTemplates = await templateService.listTemplates();
      projectTemplate = globalTemplates
          .where(
            (t) =>
                t.kind == AgentTemplateKind.projectAgent &&
                t.categoryIds.isEmpty,
          )
          .firstOrNull;
    }
    if (projectTemplate == null) return;

    await agentService.createProjectAgent(
      projectId: projectId,
      templateId: projectTemplate.id,
      displayName: displayName,
      allowedCategoryIds: {?categoryId},
      profileId: categoryProfileId,
      setupOrigin: AgentInferenceSetupOrigin.categorySnapshot,
      setupOriginEntityId: categoryId,
    );
  } catch (e, s) {
    logger.error(
      LogDomain.tasks,
      e,
      stackTrace: s,
      subDomain: 'ProjectCreation',
      message: 'Failed to provision project agent',
    );
  }
}
