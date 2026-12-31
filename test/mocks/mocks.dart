import 'dart:async';
import 'dart:io' as io;

import 'package:audio_session/audio_session.dart';
import 'package:beamer/beamer.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:drift/drift.dart' as drift;
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:http/http.dart' as http;
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/health.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/day_processing_db.dart';
import 'package:lotti/database/editor_db.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/database/history_db.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/database/maintenance.dart';
import 'package:lotti/database/notifications_db.dart';
import 'package:lotti/database/onboarding_metrics_db.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge_service.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/model/task_document_generator.dart';
import 'package:lotti/features/agents/query/query_answer_builder.dart';
import 'package:lotti/features/agents/query/query_chat_action_service.dart';
import 'package:lotti/features/agents/query/query_chat_store.dart';
import 'package:lotti/features/agents/service/agent_log_llm_summarizer.dart';
import 'package:lotti/features/agents/service/agent_service.dart';
import 'package:lotti/features/agents/service/agent_sidecar_reclaimer.dart';
import 'package:lotti/features/agents/service/agent_template_service.dart';
import 'package:lotti/features/agents/service/change_set_confirmation_service.dart';
import 'package:lotti/features/agents/service/event_agent_service.dart';
import 'package:lotti/features/agents/service/feedback_extraction_service.dart';
import 'package:lotti/features/agents/service/improver_agent_service.dart';
import 'package:lotti/features/agents/service/project_activity_monitor.dart';
import 'package:lotti/features/agents/service/project_agent_service.dart';
import 'package:lotti/features/agents/service/project_proposal_service.dart';
import 'package:lotti/features/agents/service/project_recommendation_service.dart';
import 'package:lotti/features/agents/service/project_update_cadence.dart';
import 'package:lotti/features/agents/service/proposed_document_drafts.dart';
import 'package:lotti/features/agents/service/soul_document_service.dart';
import 'package:lotti/features/agents/service/subject_agent_lookup.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/service/task_agent_retirement.dart';
import 'package:lotti/features/agents/service/task_agent_service.dart';
import 'package:lotti/features/agents/state/agent_runtime_registry.dart';
import 'package:lotti/features/agents/sync/agent_log_compactor.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/tools/agent_tool_executor.dart';
import 'package:lotti/features/agents/wake/agent_wake_coordinator.dart';
import 'package:lotti/features/agents/wake/scheduled_wake_manager.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/agents/workflow/change_set_builder.dart';
import 'package:lotti/features/agents/workflow/event_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/improver_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/project_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/related_task_lookup.dart';
import 'package:lotti/features/agents/workflow/task_agent_strategy.dart';
import 'package:lotti/features/agents/workflow/task_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/task_tool_dispatcher.dart';
import 'package:lotti/features/agents/workflow/template_evolution_workflow.dart';
import 'package:lotti/features/ai/backfill/inference_backfill_detector.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/database/ai_config_db.dart';
import 'package:lotti/features/ai/database/embedding_store.dart';
import 'package:lotti/features/ai/database/objectbox_ops.dart';
import 'package:lotti/features/ai/embedding_sync/embedding_share.dart';
import 'package:lotti/features/ai/embedding_sync/synced_embedding_sink.dart';
import 'package:lotti/features/ai/helpers/automatic_image_analysis_trigger.dart';
import 'package:lotti/features/ai/helpers/profile_automation_resolver.dart';
import 'package:lotti/features/ai/helpers/prompt_builder_helper.dart';
import 'package:lotti/features/ai/model_files/pinned_model_files.dart';
import 'package:lotti/features/ai/on_device_embedding/gemma_embedder.dart';
import 'package:lotti/features/ai/on_device_embedding/on_device_embedding_repository.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/ai_input_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/dashscope_inference_repository.dart';
import 'package:lotti/features/ai/repository/gemini_inference_repository.dart';
import 'package:lotti/features/ai/repository/inference_repository_interface.dart';
import 'package:lotti/features/ai/repository/melious_inference_repository.dart';
import 'package:lotti/features/ai/repository/mistral_inference_repository.dart';
import 'package:lotti/features/ai/repository/ollama_inference_repository.dart';
import 'package:lotti/features/ai/repository/omlx_inference_repository.dart';
import 'package:lotti/features/ai/repository/task_summary_resolver.dart';
import 'package:lotti/features/ai/repository/unified_ai_inference_repository.dart';
import 'package:lotti/features/ai/repository/vector_search_repository.dart';
import 'package:lotti/features/ai/service/embedding_reconciler.dart';
import 'package:lotti/features/ai/service/embedding_service.dart';
import 'package:lotti/features/ai/services/audio_transcription_service.dart';
import 'package:lotti/features/ai/services/auto_checklist_service.dart';
import 'package:lotti/features/ai/services/profile_automation_service.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/services/transcript_correction_service.dart';
import 'package:lotti/features/ai/speech/sherpa_model_repository.dart';
import 'package:lotti/features/ai/speech/sherpa_transcription_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_follower.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_transcription_repository.dart';
import 'package:lotti/features/ai/speech/tiny_asr_worker.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/ai/ui/settings/services/provider_prompt_setup_service.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai/util/profile_resolver.dart';
import 'package:lotti/features/ai_consumption/database/consumption_database.dart';
import 'package:lotti/features/ai_consumption/repository/consumption_repository.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_identity_resolver.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/features/ai_consumption/sync/consumption_sync_service.dart';
import 'package:lotti/features/categories/repository/categories_repository.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_chat_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_directive_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_knowledge_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_drafts.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_task_proposals.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_week_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_planner_chat_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_task_notes_service.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_workflow.dart';
import 'package:lotti/features/daily_os_next/services/day_audio_transcript_writer.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_job.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_processor.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_repository.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_runtime.dart';
import 'package:lotti/features/daily_os_next/services/day_recap_keeper.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_prompts.dart';
import 'package:lotti/features/demo/state/demo_mode_gateway.dart';
import 'package:lotti/features/demo/state/live_world_services.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/service/task_document_summarizer.dart';
import 'package:lotti/features/events/service/event_report_writer.dart';
import 'package:lotti/features/events/service/moment_maker.dart';
import 'package:lotti/features/front_agent/service/front_agent_service.dart';
import 'package:lotti/features/front_agent/service/front_chat_service.dart';
import 'package:lotti/features/front_agent/service/front_conversation_service.dart';
import 'package:lotti/features/front_agent/service/front_filing_service.dart';
import 'package:lotti/features/github/api/github_client.dart';
import 'package:lotti/features/github/context/pull_request_context_service.dart';
import 'package:lotti/features/github/repository/github_token_storage.dart';
import 'package:lotti/features/github/repository/pull_request_repository.dart';
import 'package:lotti/features/github/service/pull_request_image_attacher.dart';
import 'package:lotti/features/github/service/pull_request_image_fetcher.dart';
import 'package:lotti/features/github/service/pull_request_service.dart';
import 'package:lotti/features/github/service/pull_request_summarizer.dart';
import 'package:lotti/features/goals/repository/goal_repository.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/runtime/goal_agent_phase_a.dart';
import 'package:lotti/features/goals/service/goal_agent_service.dart';
import 'package:lotti/features/goals/service/goal_chat_service.dart';
import 'package:lotti/features/goals/service/goal_checkin_compactor.dart';
import 'package:lotti/features/goals/service/goal_checkin_digest_service.dart';
import 'package:lotti/features/goals/service/goal_checkin_notifier.dart';
import 'package:lotti/features/goals/service/goal_follow_service.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/service/goal_habit_proposal_service.dart';
import 'package:lotti/features/goals/service/goal_mirror_service.dart';
import 'package:lotti/features/goals/service/goal_next_step_service.dart';
import 'package:lotti/features/goals/service/goal_promise_service.dart';
import 'package:lotti/features/goals/service/goal_setup_service.dart';
import 'package:lotti/features/goals/service/goal_spec_revision_service.dart';
import 'package:lotti/features/habits/repository/habits_repository.dart';
import 'package:lotti/features/habits/service/habit_auto_completion_notifier.dart';
import 'package:lotti/features/habits/service/habit_auto_completion_service.dart';
import 'package:lotti/features/history/state/history_recorder.dart';
import 'package:lotti/features/insights/repository/insights_repository.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/journal/service/image_path_migration_service.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/state/linked_from_entries_controller.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/labels/repository/labels_repository.dart';
import 'package:lotti/features/labels/services/label_assignment_processor.dart';
import 'package:lotti/features/notifications/preferences/notification_preference_effects.dart';
import 'package:lotti/features/notifications/producer/agent_alert_copy.dart';
import 'package:lotti/features/notifications/repository/notification_repository.dart';
import 'package:lotti/features/notifications/routing/notification_tap_router.dart';
import 'package:lotti/features/notifications/scheduler/notification_scheduler.dart';
import 'package:lotti/features/nudges/service/nudge_interactions.dart';
import 'package:lotti/features/onboarding/services/onboarding_first_task_service.dart';
import 'package:lotti/features/profiles/service/profile_switcher.dart';
import 'package:lotti/features/profiles/service/world_handle.dart';
import 'package:lotti/features/projects/service/project_lifecycle_service.dart';
import 'package:lotti/features/ratings/repository/rating_repository.dart';
import 'package:lotti/features/recent_searches/state/recent_searches_repository.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/runtime/relationship_agent_phase_a.dart';
import 'package:lotti/features/relationships/service/person_photo_timeline_trigger.dart';
import 'package:lotti/features/relationships/service/person_recording_summarizer.dart';
import 'package:lotti/features/relationships/service/relationship_agent_service.dart';
import 'package:lotti/features/relationships/service/relationship_chat_service.dart';
import 'package:lotti/features/relationships/service/relationship_proposal_service.dart';
import 'package:lotti/features/relationships/service/relationship_reminder_service.dart';
import 'package:lotti/features/relationships/workflow/relationship_agent_workflow.dart';
import 'package:lotti/features/speech/helpers/automatic_prompt_trigger.dart';
import 'package:lotti/features/speech/repository/audio_recorder_repository.dart';
import 'package:lotti/features/speech/services/audio_waveform_service.dart';
import 'package:lotti/features/speech/services/speech_dictionary_service.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech_dictionary/repository/speech_dictionary_repository.dart';
import 'package:lotti/features/sync/backfill/backfill_request_service.dart';
import 'package:lotti/features/sync/backfill/backfill_response_handler.dart';
import 'package:lotti/features/sync/deep_backfill/deep_backfill_service.dart';
import 'package:lotti/features/sync/embedding_vectors/embedding_vectors_sync.dart';
import 'package:lotti/features/sync/gateway/matrix_sdk_gateway.dart';
import 'package:lotti/features/sync/gateway/matrix_sync_gateway.dart';
import 'package:lotti/features/sync/isolate/isolate_apply_loop.dart';
import 'package:lotti/features/sync/isolate/isolate_sync_service.dart';
import 'package:lotti/features/sync/isolate/sync_isolate_host.dart';
import 'package:lotti/features/sync/matrix/key_verification_runner.dart';
import 'package:lotti/features/sync/matrix/matrix_message_sender.dart';
import 'package:lotti/features/sync/matrix/matrix_service.dart';
import 'package:lotti/features/sync/matrix/pipeline/matrix_stream_consumer.dart';
import 'package:lotti/features/sync/matrix/pipeline/matrix_stream_processor.dart';
import 'package:lotti/features/sync/matrix/sent_event_registry.dart';
import 'package:lotti/features/sync/matrix/session_manager.dart';
import 'package:lotti/features/sync/matrix/sync_attachment_fetcher.dart';
import 'package:lotti/features/sync/matrix/sync_descriptor_fetcher.dart';
import 'package:lotti/features/sync/matrix/sync_descriptor_recovery.dart';
import 'package:lotti/features/sync/matrix/sync_engine.dart';
import 'package:lotti/features/sync/matrix/sync_envelope.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/matrix/sync_event_trust.dart';
import 'package:lotti/features/sync/matrix/sync_lifecycle_coordinator.dart';
import 'package:lotti/features/sync/matrix/sync_room_manager.dart';
import 'package:lotti/features/sync/media/media_request_handler.dart';
import 'package:lotti/features/sync/onboarding/onboarding_sync_service.dart';
import 'package:lotti/features/sync/outbox/outbox_processor.dart';
import 'package:lotti/features/sync/outbox/outbox_repository.dart';
import 'package:lotti/features/sync/queue/bridge_coordinator.dart';
import 'package:lotti/features/sync/queue/inbound_event_queue.dart';
import 'package:lotti/features/sync/queue/inbound_worker.dart';
import 'package:lotti/features/sync/queue/queue_marker_seeder.dart';
import 'package:lotti/features/sync/queue/queue_pipeline_coordinator.dart';
import 'package:lotti/features/sync/repository/sync_maintenance_repository.dart';
import 'package:lotti/features/sync/repository/sync_node_profile_repository.dart';
import 'package:lotti/features/sync/sequence/purged_entry_guard.dart';
import 'package:lotti/features/sync/sequence/sync_sequence_log_service.dart';
import 'package:lotti/features/sync/services/definition_clock_stamper.dart';
import 'package:lotti/features/sync/services/historical_sync_service.dart';
import 'package:lotti/features/sync/services/sync_node_profile_broadcaster.dart';
import 'package:lotti/features/sync/services/synced_audio_inference_dispatcher.dart';
import 'package:lotti/features/sync/subscription/sync_subscription_api.dart';
import 'package:lotti/features/tasks/repository/task_dependency_resolver.dart';
import 'package:lotti/features/tasks/state/checklist_controller.dart';
import 'package:lotti/features/tts/cloud/cloud_tts_client.dart';
import 'package:lotti/features/tts/cloud/cloud_voice_catalog_repository.dart';
import 'package:lotti/features/tts/engine/supertonic_tts_session.dart';
import 'package:lotti/features/user_activity/state/user_activity_gate.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/features/whats_new/model/whats_new_release.dart';
import 'package:lotti/features/whats_new/repository/whats_new_service.dart';
import 'package:lotti/logic/apple_medications.dart';
import 'package:lotti/logic/apple_moments.dart';
import 'package:lotti/logic/health_import.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/logic/repositories/entry_category_move.dart';
import 'package:lotti/logic/repositories/event_project_repository.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/onboarding_metrics_repository.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/logic/repositories/saved_task_filters_repository.dart';
import 'package:lotti/logic/repositories/speech_repository.dart';
import 'package:lotti/logic/repositories/task_progress_repository.dart';
import 'package:lotti/logic/services/geolocation_service.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/logic/sleep_asleep_backfill_service.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/map/place_files.dart';
import 'package:lotti/providers/audio_player_controller.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/health_service.dart';
import 'package:lotti/services/link_service.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:lotti/services/native_location.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/secure_storage.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:lotti/services/window_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/location.dart';
import 'package:lotti/utils/screenshots.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matrix/encryption.dart';
import 'package:matrix/encryption/cross_signing.dart';
import 'package:matrix/encryption/key_verification_manager.dart';
import 'package:matrix/encryption/utils/session_key.dart';
import 'package:matrix/matrix.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:record/record.dart' as record;
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;
import 'package:tinyasr/tinyasr.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

/// Generic mock for drift Selectable queries used in widget tests.
class MockSelectable<T> extends Mock implements drift.Selectable<T> {
  new(List<T> values) : _read = (() async => values);

  /// Reads its rows only when [get] is called — for a stub whose rows depend
  /// on other stubs at that time.
  new lazy(this._read);

  final Future<List<T>> Function() _read;
  @override
  Future<List<T>> get() => _read();
}

class MockJournalDb extends Mock implements JournalDb {
  Future<void> deleteLoggingDatabase() async {}

  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) => action();

  Stream<Set<String>> watchActiveConfigFlagNames() {
    try {
      final result = super.noSuchMethod(
        Invocation.method(#watchActiveConfigFlagNames, []),
      );
      if (result is Stream<Set<String>>) {
        return result;
      }
    } catch (_) {
      // ignore and fall back
    }
    return Stream<Set<String>>.value(<String>{}).asBroadcastStream();
  }

  /// Unstubbed, a flag reads as off — the same answer [watchConfigFlag]
  /// falls back to, so a service that gates on a feature flag (the Daily OS
  /// week context reads `enable_events`) sees a consistent default instead
  /// of a null `Future<bool>`.
  @override
  Future<bool> getConfigFlag(String flagName) {
    try {
      final result = super.noSuchMethod(
        Invocation.method(#getConfigFlag, [flagName]),
      );
      if (result is Future<bool>) {
        return result;
      }
    } catch (_) {
      // ignore and fall back
    }
    return Future<bool>.syncValue(false);
  }

  /// Unstubbed, no version of the link is stored — so every
  /// `PersistenceLogic.createLink` behind a mocked database (and every entry
  /// created with a `linkedId`) mints a fresh link instead of failing on a
  /// null `Future`, and a removal finds nothing to tombstone.
  @override
  Future<List<EntryLink>> linksBetween(
    String fromId,
    String toId, {
    String? type,
  }) {
    try {
      final result = super.noSuchMethod(
        Invocation.method(#linksBetween, [fromId, toId], {#type: type}),
      );
      if (result is Future<List<EntryLink>>) {
        return result;
      }
    } catch (_) {
      // ignore and fall back
    }
    return Future<List<EntryLink>>.syncValue(const <EntryLink>[]);
  }

  /// Unstubbed, no link has the id — so a link created behind a mocked
  /// database takes the id derived from its triple (`linkCreationBase`)
  /// instead of failing on a null `Future`.
  @override
  Future<EntryLink?> entryLinkById(String id) {
    try {
      final result = super.noSuchMethod(
        Invocation.method(#entryLinkById, [id]),
      );
      if (result is Future<EntryLink?>) {
        return result;
      }
    } catch (_) {
      // ignore and fall back
    }
    return Future<EntryLink?>.value();
  }

  @override
  Stream<bool> watchConfigFlag(String flagName) {
    try {
      final result = super.noSuchMethod(
        Invocation.method(#watchConfigFlag, [flagName]),
      );
      if (result is Stream<bool>) {
        return result;
      }
    } catch (_) {
      // ignore and fall back
    }

    return Stream<bool>.multi((controller) {
      StreamSubscription<Set<ConfigFlag>>? subscription;

      try {
        subscription = watchConfigFlags().listen(
          (flags) {
            controller.add(
              flags.any((flag) => flag.name == flagName && flag.status),
            );
          },
          onError: controller.addError,
          onDone: controller.close,
        );
      } catch (_) {
        controller
          ..add(false)
          ..close();
      }

      controller.onCancel = () => subscription?.cancel();
    }, isBroadcast: true);
  }
}

class MockRoom extends Mock implements Room;

class MockTimeline extends Mock implements Timeline;

/// One mock serves the live ingestion paths and the Room-free apply path
/// alike. The SDK types `roomId` as `RoomId?` and [SyncEnvelope] as
/// `String`, so the mock narrows it to `RoomId`, which satisfies both.
class MockEvent extends Mock implements Event, SyncEnvelope {
  new() {
    // Default stub so tests that don't care about originServerTs still get a
    // non-null DateTime — MatrixStreamSignalBinder reads it for Phase 0
    // `onTimelineEvent.ordering` diagnostics on every timeline event.
    when(() => originServerTs).thenReturn(DateTime(2026, 4, 20));
    // Likewise a room id: `AttachmentDescriptor.fromEvent` reads it for every
    // descriptor a test records, and the combined signature is non-nullable.
    when(() => roomId).thenReturn(const RoomId('!mock-room:example.org'));
  }

  @override
  RoomId get roomId;
}

class MockSyncAttachmentFetcher extends Mock implements SyncAttachmentFetcher;

class MockSyncDescriptorFetcher extends Mock implements SyncDescriptorFetcher;

class MockSyncDescriptorRecovery extends Mock implements SyncDescriptorRecovery;

class MockMatrixClient extends Mock implements Client;

class MockLoginResponse extends Mock implements LoginResponse;

class MockMatrixFile extends Mock implements MatrixFile;

class MockGetVersionsResponse extends Mock implements GetVersionsResponse;

class MockSyncMaintenanceRepository extends Mock
    implements SyncMaintenanceRepository;

class MockSyncedAudioInferenceDispatcher extends Mock
    implements SyncedAudioInferenceDispatcher;

class MockMatrixSyncGateway extends Mock implements MatrixSyncGateway {
  /// Unstubbed, the room already carries a retention policy.
  @override
  Future<bool> ensureRoomRetention(String roomId) {
    try {
      final result = super.noSuchMethod(
        Invocation.method(#ensureRoomRetention, [roomId]),
      );
      if (result is Future<bool>) {
        return result;
      }
    } catch (_) {
      // ignore and fall back
    }
    return Future<bool>.syncValue(false);
  }
}

class MockMatrixMessageSender extends Mock implements MatrixMessageSender;

class MockSentEventRegistry extends Mock implements SentEventRegistry;

class MockMatrixSessionManager extends Mock implements MatrixSessionManager;

class MockSyncRoomManager extends Mock implements SyncRoomManager;

class MockMatrixStreamConsumer extends Mock implements MatrixStreamConsumer;

class MockSyncEngine extends Mock implements SyncEngine;

class MockSyncLifecycleCoordinator extends Mock
    implements SyncLifecycleCoordinator;

class MockKeyVerification extends Mock implements KeyVerification {
  // Default stubs, not fields: `canceled` and `state` are now read by
  // `keyVerificationOutcome`, so every test that builds a verification would
  // otherwise have to stub them even when it only cares about `lastStep`.
  // Registered as stubs rather than overridden as real fields so a test that
  // needs a cancellation can still `when(() => v.canceled).thenReturn(true)`.
  new() {
    when(() => canceled).thenReturn(false);
    when(() => state).thenReturn(KeyVerificationState.waitingAccept);
  }
}

class MockKeyVerificationRunner extends Mock implements KeyVerificationRunner {
  // Both verification sheets cancel a still-pending ceremony when they are
  // disposed, so every test that unmounts one mid-ceremony would otherwise
  // have to stub the cancel. A test asserting on the cancel still can:
  // `verify(runner.cancelVerification)` counts calls to this stub.
  new() {
    when(cancelVerification).thenAnswer((_) async {});
  }

  // Derived from the production rule rather than stubbed per test: `outcome`
  // is what the verification UI branches on, and a hand-stubbed value could
  // disagree with the `lastStep`/`keyVerification` the same test sets up —
  // hiding exactly the success-vs-cancelled confusion these widgets had.
  @override
  KeyVerificationOutcome get outcome => keyVerificationOutcome(
    lastStep: lastStep,
    keyVerification: keyVerification,
  );
}

class MockUserActivityGate extends Mock implements UserActivityGate;

class MockOutboxRepository extends Mock implements OutboxRepository;

class MockOutboxMessageSender extends Mock implements OutboxMessageSender;

class MockOutboxProcessor extends Mock implements OutboxProcessor;

class MockMatrixDatabase extends Mock implements DatabaseApi;

class MockDeviceKeys extends Mock implements DeviceKeys;

class MockDeviceKeysList extends Mock implements DeviceKeysList;

class MockMatrixSdkGateway extends Mock implements MatrixSdkGateway;

class MockSyncUpdate extends Mock implements SyncUpdate;

class MockEncryption extends Mock implements Encryption;

class MockCrossSigning extends Mock implements CrossSigning;

class MockKeyManager extends Mock implements KeyManager;

class MockSessionKey extends Mock implements SessionKey;

class MockKeyVerificationManager extends Mock implements KeyVerificationManager;

class MockStrippedStateEvent extends Mock implements StrippedStateEvent;

class MockEntitiesCacheService extends Mock implements EntitiesCacheService {
  @override
  bool get showPrivateEntries {
    final result = super.noSuchMethod(Invocation.getter(#showPrivateEntries));
    if (result is bool) {
      return result;
    }
    return true;
  }
}

class MockUserActivityService extends Mock implements UserActivityService;

MockJournalDb mockJournalDbWithMeasurableTypes(
  List<MeasurableDataType> dataTypes,
) {
  final mock = MockJournalDb();
  when(mock.close).thenAnswer((_) async {});

  when(mock.getAllMeasurableDataTypes).thenAnswer((_) async => dataTypes);

  when(
    () => mock.getJournalEntities(
      types: any(named: 'types'),
      starredStatuses: any(named: 'starredStatuses'),
      privateStatuses: any(named: 'privateStatuses'),
      flaggedStatuses: any(named: 'flaggedStatuses'),
      ids: any(named: 'ids'),
      limit: any(named: 'limit'),
      offset: any(named: 'offset'),
      categoryIds: any(named: 'categoryIds'),
    ),
  ).thenAnswer((_) async => <JournalEntity>[]);

  when(
    () => mock.getTasks(
      ids: any(named: 'ids'),
      starredStatuses: any(named: 'starredStatuses'),
      taskStatuses: any(named: 'taskStatuses'),
      categoryIds: any(named: 'categoryIds'),
      labelIds: any(named: 'labelIds'),
      priorities: any(named: 'priorities'),
      limit: any(named: 'limit'),
      offset: any(named: 'offset'),
    ),
  ).thenAnswer((_) async => <JournalEntity>[]);

  for (final dataType in dataTypes) {
    when(
      () => mock.getMeasurableDataTypeById(dataType.id),
    ).thenAnswer((_) async => dataType);
  }

  return mock;
}

MockJournalDb mockJournalDbWithHabits(
  List<HabitDefinition> habitDefinitions,
) {
  final mock = MockJournalDb();
  when(mock.close).thenAnswer((_) async {});

  when(mock.getAllHabitDefinitions).thenAnswer((_) async => habitDefinitions);

  // Default fallback for getHabitById
  when(() => mock.getHabitById(any())).thenAnswer((_) async => null);

  // Override with specific stubs for known habits
  for (final habitDefinition in habitDefinitions) {
    when(
      () => mock.getHabitById(habitDefinition.id),
    ).thenAnswer((_) async => habitDefinition);
  }

  return mock;
}

MockJournalDb mockJournalDbWithSyncFlag({
  required bool enabled,
}) {
  final mock = MockJournalDb();
  when(mock.close).thenAnswer((_) async {});

  when(() => mock.watchConfigFlag(enableMatrixFlag)).thenAnswer(
    (_) => Stream<bool>.fromIterable([enabled]),
  );

  return mock;
}

class MockPersistenceLogic extends Mock implements PersistenceLogic;

class MockSpeechRepository extends Mock implements SpeechRepository;

class MockLiveWorldServices extends Mock implements LiveWorldServices;

class MockHabitAutoCompletionService extends Mock
    implements HabitAutoCompletionService;

class MockHabitAutoCompletionNotifier extends Mock
    implements HabitAutoCompletionNotifier;

class MockEmbeddingStore extends Mock implements EmbeddingStore;

class MockEmbeddingReconciler extends Mock implements EmbeddingReconciler;

class MockEmbeddingShare extends Mock implements EmbeddingShare;

class MockEmbeddingVectorsSync extends Mock implements EmbeddingVectorsSync;

class MockSyncedEmbeddingSink extends Mock implements SyncedEmbeddingSink;

class MockEmbeddingVersionTicket extends Mock implements EmbeddingVersionTicket;

/// Stubs the deleted-entry read `EmbeddingProcessor` makes for an entry
/// that is gone: none of them was ever stored.
void stubNoDeletedEntries(MockJournalDb mock) {
  when(
    () => mock.journalEntityByIdIncludingDeleted(any()),
  ).thenAnswer((_) async => null);
}

/// Stubs the register reads `EmbeddingProcessor` makes around every store
/// and removal: no register stored, chunks present when [hasEmbedding] (so
/// a removal reaches `deleteEntityEmbeddings`), and no agent report
/// embedded for a deleted task.
void stubEmbeddingRegisters(
  MockEmbeddingStore mock, {
  bool hasEmbedding = true,
}) {
  when(() => mock.getRegister(any())).thenReturn(null);
  when(() => mock.hasEmbedding(any())).thenReturn(hasEmbedding);
  when(() => mock.agentReportIdsForTask(any())).thenReturn(const <String>{});
}

class MockOnDeviceEmbeddingRepository extends Mock
    implements OnDeviceEmbeddingRepository;

class MockPinnedModelFiles extends Mock implements PinnedModelFiles;

class MockGemmaEmbedder extends Mock implements GemmaEmbedder;

class MockHttpClient extends Mock implements http.Client;

class MockFts5Db extends Mock implements Fts5Db;

class MockTimeService extends Mock implements TimeService;

class MockTaskProgressRepository extends Mock implements TaskProgressRepository;

class MockAiConfigDb extends Mock implements AiConfigDb;

class MockLoggingService extends Mock implements LoggingService {
  new() {
    registerFallbackValue(InsightLevel.info);
    registerFallbackValue(InsightType.log);
    registerFallbackValue(StackTrace.empty);
  }

  @override
  void captureException(
    dynamic exception, {
    required String domain,
    String? subDomain,
    dynamic stackTrace,
    InsightLevel level = InsightLevel.error,
    InsightType type = InsightType.exception,
  }) {
    super.noSuchMethod(
      Invocation.method(
        #captureException,
        <dynamic>[exception],
        <Symbol, dynamic>{
          #domain: domain,
          #subDomain: subDomain,
          #stackTrace: stackTrace,
          #level: level,
          #type: type,
        },
      ),
    );
  }
}

/// Stubs `LoggingService.captureEvent` and `captureException` on a
/// [MockLoggingService] so that tests don't crash on logging calls.
/// Import and call once in `setUp` or at the top of a `group`.
void stubLoggingService(MockLoggingService mock) {
  when(
    () => mock.captureEvent(
      any<Object>(),
      domain: any<String>(named: 'domain'),
      subDomain: any<String>(named: 'subDomain'),
      level: any(named: 'level'),
      type: any(named: 'type'),
    ),
  ).thenAnswer((_) {});
  when(
    () => mock.captureException(
      any<Object>(),
      domain: any<String>(named: 'domain'),
      subDomain: any<String>(named: 'subDomain'),
      stackTrace: any<StackTrace?>(named: 'stackTrace'),
      level: any(named: 'level'),
      type: any(named: 'type'),
    ),
  ).thenAnswer((_) {});
}

class MockAgentSidecarReclaimer extends Mock implements AgentSidecarReclaimer;

class MockDomainLogger extends Mock implements DomainLogger {
  new() {
    // Fallbacks for `any()` matchers on log/error parameters. `LogDomain` is an
    // enum, so (unlike String) mocktail has no built-in fallback for it.
    registerFallbackValue(LogDomain.general);
    registerFallbackValue(InsightLevel.info);
    registerFallbackValue(StackTrace.empty);
  }
}

class MockEditorDb extends Mock implements EditorDb;

class MockEditorStateService extends Mock implements EditorStateService;

class MockLinkService extends Mock implements LinkService;

class MockInsightsRepository extends Mock implements InsightsRepository;

class MockUpdateNotifications extends Mock implements UpdateNotifications {
  @override
  Stream<Set<String>> get updateStream {
    try {
      final result = super.noSuchMethod(Invocation.getter(#updateStream));
      if (result is Stream<Set<String>>) {
        return result;
      }
    } catch (_) {
      // ignore and fall back
    }
    return const Stream<Set<String>>.empty().asBroadcastStream();
  }
}

class MockHealthImport extends Mock implements HealthImport;

class MockSecureStorage extends Mock implements SecureStorage;

class MockVcReservation extends Mock implements VcReservation;

class MockVectorClockService extends Mock implements VectorClockService {
  /// Default passthrough so tests don't each have to stub the VC scope.
  ///
  /// Mirrors the production semantics closely enough for unit tests:
  /// - Runs the action.
  /// - If [commitWhen] is provided and returns false, no persistence is
  ///   exercised (mocktail mocks don't persist anyway, so the only observable
  ///   effect in tests is that `getNextVectorClock` stubs still fire).
  /// - Rethrows on action exceptions.
  ///
  /// Tests that want to assert on the scope wrapping can still use
  /// `when(() => mock.withVcScope(...))` — overriding this default.
  @override
  Future<T> withVcScope<T>(
    Future<T> Function() action, {
    bool Function(T result)? commitWhen,
  }) {
    return action();
  }
}

class MockSettingsDb extends Mock implements SettingsDb;

class MockCloudTtsClient extends Mock implements CloudTtsClient;

class MockCloudVoiceCatalogRepository extends Mock
    implements CloudVoiceCatalogRepository;

class MockSyncNodeProfileRepository extends Mock
    implements SyncNodeProfileRepository;

class MockAudioPlayerController extends Mock implements AudioPlayerController;

class MockAudioWaveformService extends Mock implements AudioWaveformService;

class MockAudioRecorderRepository extends Mock
    implements AudioRecorderRepository;

class MockAudioRecorder extends Mock implements record.AudioRecorder;

class MockRecordPlatform extends Mock implements record.RecordPlatform;

class MockTranscriptCorrectionService extends Mock
    implements TranscriptCorrectionService;

class MockAudioTranscriptionService extends Mock
    implements AudioTranscriptionService;

class MockBeamerDelegate extends Mock implements BeamerDelegate;

class MockNavService extends Mock implements NavService {
  /// Concrete default (mutable) so the many app-shell tests that predate
  /// the unified Goals tab don't each need a stub; a test exercising the
  /// tab flips [unifiedGoalsPageEnabled] instead of `when()` (which cannot
  /// stub a concrete member).
  bool unifiedGoalsPageEnabled = false;

  @override
  bool get isUnifiedGoalsPageEnabled => unifiedGoalsPageEnabled;

  /// Same pattern for the People tab (`enable_relationships`).
  bool relationshipsPageEnabled = false;

  @override
  bool get isRelationshipsPageEnabled => relationshipsPageEnabled;
}

class MockWindowService extends Mock implements WindowService;

/// Minimal settings navigation fake for tests that render the desktop
/// settings master/detail shell without constructing Beamer delegates.
class FakeSettingsNavService implements NavService {
  @override
  final ValueNotifier<DesktopSettingsRoute?> desktopSelectedSettingsRoute =
      ValueNotifier<DesktopSettingsRoute?>(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(
    'Unexpected NavService call: ${invocation.memberName}',
  );
}

/// Recording [BeamerDelegate] for navigation tests — captures every
/// `beamToNamed` URI instead of routing anywhere.
class RecordingBeamerDelegate extends BeamerDelegate {
  new()
    : super(
        locationBuilder: RoutesLocationBuilder(
          routes: {'*': (_, _, _) => const SizedBox.shrink()},
        ).call,
      );

  final List<String> beamed = <String>[];

  @override
  void beamToNamed(
    String uri, {
    Object? data,
    Object? routeState,
    bool beamBackOnPop = false,
    bool popBeamLocationOnPop = false,
    bool stacked = true,
    bool replaceRouteInformation = false,
    TransitionDelegate<dynamic>? transitionDelegate,
    String? popToNamed,
  }) {
    beamed.add(uri);
  }
}

/// Recording variant of [MockNavService]: captures beamToNamed paths so
/// tests can assert navigation without stubbing.
class RecordingMockNavService extends Mock implements NavService {
  final List<String> navigationHistory = [];

  @override
  void beamToNamed(String path, {Object? data}) {
    navigationHistory.add(path);
  }
}

class MockNotificationService extends Mock implements NotificationService;

class MockNotificationsDb extends Mock implements NotificationsDb;

class MockOnboardingMetricsDb extends Mock implements OnboardingMetricsDb;

class MockHistoryDb extends Mock implements HistoryDb;

class MockHistoryRecorder extends Mock implements HistoryRecorder;

class MockDayProcessingDb extends Mock implements DayProcessingDb;

class MockConsumptionDatabase extends Mock implements ConsumptionDatabase;

class MockNotificationRepository extends Mock implements NotificationRepository;

class MockNotificationScheduler extends Mock implements NotificationScheduler;

class MockNotificationTapRouter extends Mock implements NotificationTapRouter;

class MockGoalOffTrackSink extends Mock implements GoalOffTrackSink;

class MockAgentAlertCopy extends Mock implements AgentAlertCopy;

class MockNotificationPreferenceEffects extends Mock
    implements NotificationPreferenceEffects;

class MockOutboxService extends Mock implements OutboxService;

class MockOnboardingSyncService extends Mock implements OnboardingSyncService;

class FakeDashboardDefinition extends Fake implements DashboardDefinition {
  new({this.id = 'fake-dashboard-id', this.deletedAt});
  @override
  final String id;
  @override
  final DateTime? deletedAt;
}

class FakeHabitDefinition extends Fake implements HabitDefinition {
  new({this.id = 'fake-habit-id', this.deletedAt});
  @override
  final String id;
  @override
  final DateTime? deletedAt;
}

class FakeCategoryDefinition extends Fake implements CategoryDefinition {
  new({this.id = 'fake-category-id', this.deletedAt});
  @override
  final String id;
  @override
  final DateTime? deletedAt;
}

class FakeMeasurableDataType extends Fake implements MeasurableDataType {
  new({this.id = 'fake-measurable-id', this.deletedAt});
  @override
  final String id;
  @override
  final DateTime? deletedAt;
}

class FakeEntryText extends Fake implements EntryText;

class FakeEventData extends Fake implements EventData;

class FakeTaskData extends Fake implements TaskData;

class FakeTask extends Fake implements Task;

class FakeImageData extends Fake implements ImageData;

class FakeAudioData extends Fake implements AudioData;

class FakeAiResponseData extends Fake implements AiResponseData;

/// Task stand-in serving a fixed [data] payload and deterministic metadata —
/// for tests that only read `data`/`meta`.
class MockTask extends Mock implements Task {
  new({this.id = 'test-task-id', TaskData? data, DateTime? date})
    // ignore: prefer_initializing_formals
    : _data = data,
      _date = date ?? DateTime(2024, 3, 15);

  final String id;
  final TaskData? _data;
  final DateTime _date;

  @override
  TaskData get data =>
      _data ??
      (throw StateError(
        'MockTask.data was read but no TaskData was passed to the '
        'constructor — provide one via MockTask(data: ...).',
      ));

  @override
  Metadata get meta => Metadata(
    id: id,
    createdAt: _date,
    updatedAt: _date,
    dateFrom: _date,
    dateTo: _date,
  );
}

class FakeMetadata extends Fake implements Metadata;

class FakeWhatsNewRelease extends Fake implements WhatsNewRelease;

class MockWhatsNewService extends Mock implements WhatsNewService;

class FakeQuillController extends Fake implements QuillController {
  new({TextSelection? selection})
    : _selection = selection ?? const TextSelection.collapsed(offset: 0);

  TextSelection _selection;

  @override
  TextSelection get selection => _selection;

  set selection(TextSelection value) {
    _selection = value;
  }
}

class FakeJournalAudio extends Fake implements JournalAudio;

/// Fallback for the MediaKit [Playable] (e.g. `Media`) passed to
/// `Player.open(...)`. Register via `registerFallbackValue(FakePlayable())`.
class FakePlayable extends Fake implements Playable;

class FakeMeasurementData extends Fake implements MeasurementData;

class FakeHabitCompletionData extends Fake implements HabitCompletionData;

class MockMaintenance extends Mock implements Maintenance;

class MockHistoricalSyncService extends Mock implements HistoricalSyncService;

class MockMatrixService extends Mock implements MatrixService;

class MockSyncSubscriptionApi extends Mock implements SyncSubscriptionApi;

class MockGeolocationService extends Mock implements GeolocationService;

/// Mock for a platform's native location source.
class MockNativeLocationSource extends Mock implements NativeLocationSource;

/// Mock for `geolocator_apple`'s platform API behind [AppleLocationSource].
class MockGeolocatorPlatform extends Mock implements GeolocatorPlatform;

class MockMetadataService extends Mock implements MetadataService;

class MockDeviceLocation extends Mock implements DeviceLocation;

class MockHealthService extends Mock implements HealthService;

class MockDeviceInfoPlugin extends Mock implements DeviceInfoPlugin;

/// The device-info payloads, mocked rather than built from a map: their
/// `fromMap` factories assume the full native payload and throw on a partial
/// one, so a test that only cares about the model would have to spell out every
/// unrelated field.
class MockIosDeviceInfo extends Mock implements IosDeviceInfo;

class MockIosUtsname extends Mock implements IosUtsname;

class MockAndroidDeviceInfo extends Mock implements AndroidDeviceInfo;

class MockBuildContext extends Mock implements BuildContext;

class MockAssetEntity extends Mock implements AssetEntity;

class FakeQuantitativeData extends Fake implements CumulativeQuantityData;

class FakeDiscreteQuantityData extends Fake implements DiscreteQuantityData;

class FakeWorkoutData extends Fake implements WorkoutData;

class FakeJournalImage extends Fake implements JournalImage;

// --- Repository mocks (frequently duplicated inline) ---

class MockGoalRepository extends Mock implements GoalRepository;

class MockGoalTaskRepository extends Mock implements GoalTaskRepository;

class MockAppleMedications extends Mock implements AppleMedications;

class MockAppleMoments extends Mock implements AppleMoments;

class MockMomentMaker extends Mock implements MomentMaker;

class MockGoalHabitProposalService extends Mock
    implements GoalHabitProposalService;

class MockGoalSpecRevisionService extends Mock
    implements GoalSpecRevisionService;

class MockGoalNextStepService extends Mock implements GoalNextStepService;

class MockGoalPromiseService extends Mock implements GoalPromiseService;

class MockGoalSetupService extends Mock implements GoalSetupService;

class MockTaskCreator extends Mock implements TaskCreator;

class MockGoalMirrorService extends Mock implements GoalMirrorService;

class MockGoalCheckInNotifier extends Mock implements GoalCheckInNotifier;

class MockGoalCheckInCompactor extends Mock implements GoalCheckInCompactor;

class MockGoalCheckInDigestService extends Mock
    implements GoalCheckInDigestService;

class MockObservationDigestService extends Mock
    implements ObservationDigestService;

class MockAgentRepository extends Mock implements AgentRepository {
  /// The stored-version read (`getEntityIncludingDeleted`, which the sync
  /// receive, backfill and local write resolution use) answers what
  /// `getEntity` is stubbed to answer, so a test about a live row stubs the
  /// one read. A test about a tombstone stubs `getEntityIncludingDeleted`
  /// itself; the later, more specific stub wins.
  new() {
    when(() => getEntityIncludingDeleted(any())).thenAnswer(
      (invocation) =>
          getEntity(invocation.positionalArguments.single as String),
    );
    // Nothing pruned by retention and no deleted agent's identity kept,
    // unless a test says otherwise.
    when(
      () => prunedAgentEntityIdsAmong(any()),
    ).thenAnswer((_) async => const <String>{});
    when(() => deletedAgentIdentity(any())).thenAnswer((_) async => null);
  }

  /// Optional transaction boundary hook for concurrency regression tests.
  Future<T> Function<T>(Future<T> Function() action)? transactionDelegate;

  @override
  Future<T> runInTransaction<T>(Future<T> Function() action) =>
      transactionDelegate?.call<T>(action) ?? action();
}

/// Keeps nothing, and says so to nobody, unless a test stubs otherwise.
class MockDayRecapKeeper extends Mock implements DayRecapKeeper {
  new() {
    when(() => letGo(any())).thenAnswer((_) async {});
    when(() => discard(any())).thenAnswer((_) async {});
    when(
      () => keep(
        agentId: any(named: 'agentId'),
        dayId: any(named: 'dayId'),
        day: any(named: 'day'),
        isRecap: any(named: 'isRecap'),
        bestMoment: any(named: 'bestMoment'),
      ),
    ).thenAnswer((_) async {});
  }
}

class MockConsumptionRepository extends Mock implements ConsumptionRepository;

class MockDefinitionClockStamper extends Mock implements DefinitionClockStamper;

class MockAiAttributionService extends Mock implements AiAttributionService;

class MockAiAttributionIdentityResolver extends Mock
    implements AiAttributionIdentityResolver;

class MockAiInteractionCapture extends Mock implements AiInteractionCapture;

class MockConsumptionSyncService extends Mock implements ConsumptionSyncService;

class MockAgentService extends Mock implements AgentService;

/// Mock of the wake conversation strategy, for unit-testing collaborators that
/// only read its outputs (final response, staged retractions, etc.) rather than
/// driving a real conversation.
class MockTaskAgentStrategy extends Mock implements TaskAgentStrategy;

/// Mock of the staged-retraction applier (the wake commits retractions and new
/// proposals in one transaction via [SuggestionRetractionService.applyStaged]).
class MockSuggestionRetractionService extends Mock
    implements SuggestionRetractionService;

/// Mock of the deferred change-set builder. Stub [ChangeSetBuilder.build] and
/// [ChangeSetBuilder.proposedFingerprints] when exercising wake persistence.
class MockChangeSetBuilder extends Mock implements ChangeSetBuilder;

class MockQueryChatActionService extends Mock implements QueryChatActionService;

class MockQueryChatStore extends Mock implements QueryChatStore;

class MockAgentSyncService extends Mock implements AgentSyncService {
  /// Optional transaction boundary hook for concurrency regression tests.
  Future<T> Function<T>(Future<T> Function() action)? transactionDelegate;

  @override
  Future<T> runInTransaction<T>(Future<T> Function() action) =>
      transactionDelegate?.call<T>(action) ?? action();

  /// Default local host so tests that exercise counter (G-counter) increments
  /// don't each have to stub it. A fixed value is fine — workflow tests assert
  /// on the resulting counter value, not on which host was attributed.
  @override
  Future<String> localHost() async => 'test-host';
}

/// A [MockAgentSyncService.transactionDelegate] whose transaction commits —
/// its action runs to completion — and then fails, the way a deferred outbox
/// flush fails after the database commit. Tests of "committed, then failed"
/// recovery read back writes that genuinely happened, rather than writes a
/// real transaction would have rolled back.
Future<T> commitThenThrowTransaction<T>(Future<T> Function() action) async {
  await action();
  throw StateError('outbox flush failed');
}

/// Stubs [MockAgentSyncService.appendMilestone] to a no-op so workflow/service
/// tests that don't assert on milestone emission don't trip over the unstubbed
/// mock (the watermark markers from PR 4, B2 are fire-and-forget here). Calls
/// are still recorded, so a test can `verify(() => mock.appendMilestone(...))`.
/// Requires the `AgentMilestone` fallback from `registerAllFallbackValues()`.
void stubAppendMilestone(MockAgentSyncService mock) {
  when(
    () => mock.appendMilestone(
      agentId: any(named: 'agentId'),
      milestone: any(named: 'milestone'),
      createdAt: any(named: 'createdAt'),
      threadId: any(named: 'threadId'),
      runKey: any(named: 'runKey'),
    ),
  ).thenAnswer((_) async {});
}

/// Verifies [MockAgentSyncService.appendMilestone] was called and returns the
/// captured `milestone` arguments, in call order — so a test can assert which
/// watermark markers (PR 4, B2) a wake emitted (e.g. `contains(wakeCompleted)`).
List<Object?> capturedMilestones(MockAgentSyncService mock) => verify(
  () => mock.appendMilestone(
    agentId: any(named: 'agentId'),
    milestone: captureAny(named: 'milestone'),
    createdAt: any(named: 'createdAt'),
    threadId: any(named: 'threadId'),
    runKey: any(named: 'runKey'),
  ),
).captured;

/// Stubs [MockAgentSyncService.reconciledAgentState] (the wake-start read
/// cutover, PR 4 B6) to delegate to the repository's raw `getAgentState`. In
/// unit tests there is no divergence, so the reconcile is the identity — this
/// lets workflow tests keep stubbing `getAgentState` while the wake reads the
/// reconciled state. The real reconcile + persist + convergence is covered by
/// the projection sim tests.
void stubReconciledAgentState(
  MockAgentSyncService sync,
  MockAgentRepository repo,
) {
  when(() => sync.reconciledAgentState(any())).thenAnswer(
    (invocation) =>
        repo.getAgentState(invocation.positionalArguments.single as String),
  );
}

/// Stubs [MockAgentSyncService.updateAgentState] to behave like the real
/// transform: read the repository's state, apply the update, and hand a
/// changed row to `upsertEntity` — so tests that capture `upsertEntity` see
/// the transformed state exactly as they saw a direct write before the
/// state writers moved to `updateAgentState` (ADR 0068). The real
/// transaction, head preservation and stamping are covered by the
/// `AgentSyncService` suite.
void stubUpdateAgentState(
  MockAgentSyncService sync,
  MockAgentRepository repo,
) {
  when(() => sync.updateAgentState(any(), any())).thenAnswer((
    invocation,
  ) async {
    final agentId = invocation.positionalArguments[0] as String;
    final update =
        invocation.positionalArguments[1]
            as FutureOr<AgentStateEntity?> Function(AgentStateEntity);
    final current = await repo.getAgentState(agentId);
    if (current == null) return false;
    final next = await update(current);
    if (next == null || next == current) return false;
    await sync.upsertEntity(next);
    return true;
  });
}

class MockSoulDocumentService extends Mock implements SoulDocumentService;

class MockBackfillResponseHandler extends Mock
    implements BackfillResponseHandler;

class MockDeepBackfillService extends Mock implements DeepBackfillService;

class MockMediaRequestHandler extends Mock implements MediaRequestHandler;

class MockAgentWakeCoordinator extends Mock implements AgentWakeCoordinator;

class MockSyncEventProcessor extends Mock implements SyncEventProcessor {
  // Default null/no-op so tests that stub only `process` keep working: a
  // null prepare leaves no slot in the pipeline's pre-pass and the
  // in-transaction fallback calls `process` as before. Tests exercising the
  // new prepare/apply split use a local mock and stub both via `when(...)`.
  @override
  Future<PreparedSyncEvent?> prepare({
    required SyncEnvelope envelope,
  }) async => null;

  @override
  Future<SyncApplyDiagnostics?> apply({
    required PreparedSyncEvent prepared,
    required JournalDb journalDb,
    AfterCommitSink? afterCommit,
  }) async => null;
}

class MockMatrixStreamProcessor extends Mock implements MatrixStreamProcessor;

class MockJournalEntityLoader extends Mock implements SyncJournalEntityLoader;

class MockSyncNodeProfileBroadcaster extends Mock
    implements SyncNodeProfileBroadcaster;

class MockWakeOrchestrator extends Mock implements WakeOrchestrator {
  /// Scheduled-wake windows [owesWake] reports as owed.
  final owedWindows = <String>{};

  /// Every [markScheduledWindow] call, as `(runKey, window)` pairs.
  final markedWindows = <(String, String)>[];

  /// Runs on every [flushWakeIntents], so a test can observe its ordering.
  void Function()? onFlushWakeIntents;

  @override
  Future<bool> owesWake(String window) async => owedWindows.contains(window);

  /// Pause, destroy and delete call this. Unstubbed it reports no running
  /// wake, so every suite that drives those lifecycle calls through a real
  /// service need not stub it; `when`/`verify` still work through the mock.
  @override
  bool haltAgent(String agentId) =>
      super.noSuchMethod(Invocation.method(#haltAgent, [agentId])) as bool? ??
      false;

  /// The runtime listens to this at start-up. Unstubbed it is empty, so every
  /// suite that initialises the runtime need not stub it; `when` still works.
  @override
  Stream<WakeRunCompletion> get runCompletions =>
      super.noSuchMethod(Invocation.getter(#runCompletions))
          as Stream<WakeRunCompletion>? ??
      const Stream.empty();

  @override
  void markScheduledWindow(String runKey, String window) =>
      markedWindows.add((runKey, window));

  @override
  Future<void> flushWakeIntents() async => onFlushWakeIntents?.call();
}

class MockTaskAgentService extends Mock implements TaskAgentService;

class MockTaskAgentRetirement extends Mock implements TaskAgentRetirement;

class MockAgentRuntimeMaintenance extends Mock
    implements AgentRuntimeMaintenance;

/// Stub for the kind-agnostic agent lookup. Stub the call itself:
/// `when(() => mock('subject-id')).thenAnswer((_) async => identity)`.
class MockSubjectAgentResolver extends Mock implements SubjectAgentResolver;

class MockEventAgentService extends Mock implements EventAgentService;

class MockAutomaticPromptTrigger extends Mock implements AutomaticPromptTrigger;

class MockTaskAgentWorkflow extends Mock implements TaskAgentWorkflow;

class MockTaskToolDispatcher extends Mock implements TaskToolDispatcher;

class MockAiConfigRepository extends Mock implements AiConfigRepository {
  new() {
    when(getDefaultProfileId).thenAnswer((_) async => null);
    // No version held: the model backfill asks before creating each model.
    when(() => versionStamp(any())).thenAnswer((_) async => null);
    for (final type in AiConfigType.values) {
      when(
        () => watchConfigsByType(type),
      ).thenAnswer((_) => const Stream.empty());
    }
  }
}

class MockProviderPromptSetupService extends Mock
    implements ProviderPromptSetupService;

class MockRecentSearchesRepository extends Mock
    implements RecentSearchesRepository;

class MockSavedTaskFiltersRepository extends Mock
    implements SavedTaskFiltersRepository;

class FakeMeliousInferenceRepository extends MeliousInferenceRepository {
  new(this._results)
    : assert(_results.isNotEmpty, 'Provide at least one result factory'),
      super(domainLogger: MockDomainLogger());

  final List<Future<List<KnownModel>> Function()> _results;
  final calls = <({String baseUrl, String apiKey})>[];
  var _index = 0;

  @override
  Future<List<KnownModel>> listModels({
    required String baseUrl,
    required String apiKey,
    Duration timeout = const Duration(seconds: 15),
  }) {
    calls.add((baseUrl: baseUrl, apiKey: apiKey));
    final resultIndex = _index < _results.length ? _index : _results.length - 1;
    final result = _results[resultIndex];
    _index++;
    return result();
  }

  @override
  void close() {}
}

class FakeOmlxInferenceRepository extends OmlxInferenceRepository {
  new(this._results)
    : assert(_results.isNotEmpty, 'Provide at least one result factory'),
      super(domainLogger: MockDomainLogger());

  final List<Future<List<KnownModel>> Function()> _results;
  final calls = <({String baseUrl, String apiKey})>[];
  var _index = 0;

  @override
  Future<List<KnownModel>> listModels({
    required String baseUrl,
    String apiKey = '',
    Duration timeout = const Duration(seconds: 15),
  }) {
    calls.add((baseUrl: baseUrl, apiKey: apiKey));
    final resultIndex = _index < _results.length ? _index : _results.length - 1;
    final result = _results[resultIndex];
    _index++;
    return result();
  }

  @override
  void close() {}
}

class FakeMistralInferenceRepository extends MistralInferenceRepository {
  new(this._results)
    : assert(_results.isNotEmpty, 'Provide at least one result factory'),
      super(domainLogger: MockDomainLogger());

  final List<Future<List<KnownModel>> Function()> _results;
  final calls = <({String baseUrl, String apiKey})>[];
  var _index = 0;

  @override
  Future<List<KnownModel>> listModels({
    required String baseUrl,
    required String apiKey,
    Duration timeout = MistralInferenceRepository.modelListTimeout,
  }) {
    calls.add((baseUrl: baseUrl, apiKey: apiKey));
    final resultIndex = _index < _results.length ? _index : _results.length - 1;
    final result = _results[resultIndex];
    _index++;
    return result();
  }

  @override
  void close() {}
}

class MockOnboardingMetricsRepository extends Mock
    implements OnboardingMetricsRepository;

class MockOnboardingFirstTaskService extends Mock
    implements OnboardingFirstTaskService;

class MockPlaceFiles extends Mock implements PlaceFiles;

class MockJournalRepository extends Mock implements JournalRepository;

class MockEntryCategoryMove extends Mock implements EntryCategoryMove;

/// The stored row of one task behind a [MockJournalRepository] stubbed with
/// [stubTaskRow].
class StubTaskRow {
  new(this.task);

  /// The task as stored. A test sets it to model a write that landed since
  /// the code under test read the task (sync, the user, another agent).
  Task task;

  /// Every version written, in order. A change that leaves the data as it is
  /// writes nothing, as `PersistenceUpdateOps.updateTaskImpl` does.
  final List<Task> writes = [];
}

/// Stubs [MockJournalRepository.updateTask] for [task]'s id the way the real
/// write behaves: the change is applied to the data as stored in the
/// returned row — not to the caller's copy — joined onto it with
/// `TaskDataOnStored.onStored`, and the task as stored afterwards is
/// returned. An `onlyIf` the caller passes is asked of the stored task, and
/// nothing is written when it answers false. Requires the
/// `TaskData Function(TaskData)` fallback from `registerAllFallbackValues()`.
StubTaskRow stubTaskRow(MockJournalRepository mock, Task task) {
  final row = StubTaskRow(task);
  when(
    () => mock.updateTask(task.id, any(), onlyIf: any(named: 'onlyIf')),
  ).thenAnswer((invocation) async {
    final change =
        invocation.positionalArguments[1] as TaskData Function(TaskData);
    final onlyIf = invocation.namedArguments[#onlyIf] as bool Function(Task)?;
    if (onlyIf != null && !onlyIf(row.task)) return row.task;
    final stored = row.task.data;
    final data = change(stored).onStored(stored);
    if (data == stored) return row.task;
    row.task = row.task.copyWith(data: data);
    row.writes.add(row.task);
    return row.task;
  });
  return row;
}

class MockImagePathMigrationService extends Mock
    implements ImagePathMigrationService;

class MockSleepAsleepBackfillService extends Mock
    implements SleepAsleepBackfillService;

class MockDayTaskNotesService extends Mock implements DayTaskNotesService;

class MockChecklistRepository extends Mock implements ChecklistRepository;

class MockTaskDependencyResolver extends Mock implements TaskDependencyResolver;

class MockChecklistController extends Mock implements ChecklistController;

class MockCategoryRepository extends Mock implements CategoryRepository;

class MockLabelsRepository extends Mock implements LabelsRepository;

class MockSpeechDictionaryRepository extends Mock
    implements SpeechDictionaryRepository;

class MockAiInputRepository extends Mock implements AiInputRepository;

class MockTaskSummaryResolver extends Mock implements TaskSummaryResolver;

class MockHabitsRepository extends Mock implements HabitsRepository;

class MockGoalAgentService extends Mock implements GoalAgentService;

class MockGoalChatService extends Mock implements GoalChatService;

class MockFrontAgentService extends Mock implements FrontAgentService;

class MockFrontChatService extends Mock implements FrontChatService;

class MockFrontConversationService extends Mock
    implements FrontConversationService;

class MockFrontFilingService extends Mock implements FrontFilingService;

class MockNudgeInteractions extends Mock implements NudgeInteractions;

class MockGoalHabitCompletionService extends Mock
    implements GoalHabitCompletionService;

class MockRatingRepository extends Mock implements RatingRepository;

class MockProjectRepository extends Mock implements ProjectRepository;

class MockProjectLifecycleService extends Mock
    implements ProjectLifecycleService;

class MockRelationshipRepository extends Mock implements RelationshipRepository;

class MockPersonRecordingSummarizer extends Mock
    implements PersonRecordingSummarizer;

class MockEventProjectRepository extends Mock implements EventProjectRepository;

class MockPersonTimelineRepository extends Mock
    implements PersonTimelineRepository;

class MockRecordingSession extends Mock implements RecordingSession;

class MockRelationshipAgentService extends Mock
    implements RelationshipAgentService;

class MockRelationshipAgentPhaseA extends Mock
    implements RelationshipAgentPhaseA;

class MockRelationshipAgentWorkflow extends Mock
    implements RelationshipAgentWorkflow;

class MockRelationshipChatService extends Mock
    implements RelationshipChatService;

class MockRelationshipReminderService extends Mock
    implements RelationshipReminderService;

class MockSyncDatabase extends Mock implements SyncDatabase {
  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) => action();

  /// The same write as [recordSequenceEntry], so one stub covers both.
  @override
  Future<int> recordSequenceEntryInTransaction(
    SyncSequenceLogCompanion entry,
  ) => recordSequenceEntry(entry);
}

class MockAgentDatabase extends Mock implements AgentDatabase;

class MockBackfillRequestService extends Mock
    implements BackfillRequestService {
  new() {
    when(stopAndDrain).thenAnswer((_) async => dispose());
  }
}

class MockSyncSequenceLogService extends Mock implements SyncSequenceLogService;

class MockInboundQueue extends Mock implements InboundQueue;

class MockSyncIsolateHost extends Mock implements SyncIsolateHost;

class MockIsolateSyncService extends Mock implements IsolateSyncService;

class MockIsolateApplyLoop extends Mock implements IsolateApplyLoop;

class MockSyncEventTrust extends Mock implements SyncEventTrust;

/// Trusts every inbound event. For suites that exercise queue, coordinator
/// or processor behaviour downstream of the trust gate; the gate itself is
/// covered by `sync_event_trust_test.dart` and the rejection paths by
/// [MockSyncEventTrust].
class AdmittingSyncEventTrust extends Fake implements SyncEventTrust {
  @override
  Future<SyncEventTrustVerdict> evaluate(Event event) async =>
      SyncEventTrustVerdict.trusted;

  @override
  Future<bool> admits(Event event, {required String subDomain}) async => true;
}

class MockInboundWorker extends Mock implements InboundWorker;

class MockQueueMarkerSeeder extends Mock implements QueueMarkerSeeder;

class MockBridgeCoordinator extends Mock implements BridgeCoordinator;

class MockPreparedSyncEvent extends Mock implements PreparedSyncEvent {
  // A mocked event decoded whole; a partly undecodable one is a real
  // `PreparedSyncEvent.forTesting`.
  @override
  bool get hasUndecodableParts => false;
}

/// Unlike [MockSyncEventProcessor] — whose `prepare`/`apply` are concrete
/// no-op overrides and therefore NOT interceptable by `when(...)` — this is a
/// plain mock for tests that need to stub the prepare/apply split.
class MockStubbableSyncEventProcessor extends Mock
    implements SyncEventProcessor;

class MockQueuePipelineCoordinator extends Mock
    implements QueuePipelineCoordinator;

class MockCloudInferenceRepository extends Mock
    implements CloudInferenceRepository;

class MockInferenceRepositoryInterface extends Mock
    implements InferenceRepositoryInterface;

class MockUnifiedAiInferenceRepository extends Mock
    implements UnifiedAiInferenceRepository;

class MockConversationManager extends Mock implements ConversationManager;

class MockConversationStrategy extends Mock implements ConversationStrategy;

class MockOllamaInferenceRepository extends Mock
    implements OllamaInferenceRepository;

/// An [OpenAIClient] whose `chat.completions` is wired to [chatCompletions].
/// Mocktail cannot stub through the getter chain, so a test stubs
/// `client.chatCompletions.createStream(any())`.
class MockOpenAIClient extends Mock implements OpenAIClient {
  new() {
    when(() => chat).thenReturn(chatResource);
    when(() => chatResource.completions).thenReturn(chatCompletions);
  }

  final chatResource = MockChatResource();
  final chatCompletions = MockChatCompletionsResource();
}

class MockChatResource extends Mock implements ChatResource;

class MockChatCompletionsResource extends Mock
    implements ChatCompletionsResource;

class MockGeminiInferenceRepository extends Mock
    implements GeminiInferenceRepository;

class MockAgentToolExecutor extends Mock implements AgentToolExecutor;

class MockAgentTemplateService extends Mock implements AgentTemplateService;

class MockAgentLogLlmSummarizer extends Mock implements AgentLogLlmSummarizer;

class MockLabelAssignmentProcessor extends Mock
    implements LabelAssignmentProcessor;

class MockTemplateEvolutionWorkflow extends Mock
    implements TemplateEvolutionWorkflow;

class MockChangeSetConfirmationService extends Mock
    implements ChangeSetConfirmationService;

class MockProjectProposalService extends Mock implements ProjectProposalService;

class MockFeedbackExtractionService extends Mock
    implements FeedbackExtractionService;

class MockImproverAgentService extends Mock implements ImproverAgentService;

class MockImproverAgentWorkflow extends Mock implements ImproverAgentWorkflow;

class MockProjectAgentService extends Mock implements ProjectAgentService;

class MockQueryAnswerBuilder extends Mock implements QueryAnswerBuilder;

class MockProjectRecommendationService extends Mock
    implements ProjectRecommendationService;

class MockProjectAgentWorkflow extends Mock implements ProjectAgentWorkflow;

class MockEventAgentWorkflow extends Mock implements EventAgentWorkflow;

class MockDayAgentService extends Mock implements DayAgentService;

class MockDayAgentCaptureService extends Mock implements DayAgentCaptureService;

class MockDayAgentPlanService extends Mock implements DayAgentPlanService;

class MockDayAgentPlanDrafts extends Mock implements DayAgentPlanDrafts;

class MockDayAgentTaskProposals extends Mock implements DayAgentTaskProposals;

class MockDayAgentDirectiveService extends Mock
    implements DayAgentDirectiveService;

class MockDayAgentChatContextService extends Mock
    implements DayAgentChatContextService;

class MockDayAgentKnowledgeService extends Mock
    implements DayAgentKnowledgeService;

class MockDayAgentWeekContextService extends Mock
    implements DayAgentWeekContextService;

class MockDayAgentWorkflow extends Mock implements DayAgentWorkflow;

class FakeDayProcessingJob extends Fake implements DayProcessingJob;

class MockDayAudioTranscriptWriter extends Mock
    implements DayAudioTranscriptWriter;

class MockDayProcessingOutboxProcessor extends Mock
    implements DayProcessingOutboxProcessor;

class MockDayProcessingOutboxRepository extends Mock
    implements DayProcessingOutboxRepository;

class MockDayProcessingRuntime extends Mock implements DayProcessingRuntime;

class MockScheduledWakeManager extends Mock implements ScheduledWakeManager;

class MockProjectUpdateCadence extends Mock implements ProjectUpdateCadence;

class MockProjectActivityMonitor extends Mock implements ProjectActivityMonitor;

// --- Additional Fake classes ---

class FakeAiConfigPrompt extends Fake implements AiConfigPrompt;

class FakeAiConfigModel extends Fake implements AiConfigModel;

class FakeAiConfigInferenceProvider extends Fake
    implements AiConfigInferenceProvider;

class FakeChatCompletionCreateRequest extends Fake
    implements ChatCompletionCreateRequest;

class FakeChecklistData extends Fake implements ChecklistData;

class FakeChecklistItemData extends Fake implements ChecklistItemData;

class MockDashScopeInferenceRepository extends Mock
    implements DashScopeInferenceRepository;

class MockVectorSearchRepository extends Mock implements VectorSearchRepository;

class MockAutoChecklistService extends Mock implements AutoChecklistService;

class FakeBaseRequest extends Fake implements http.BaseRequest;

class FakeRequest extends Fake implements http.Request;

class MockObjectBoxOps extends Mock implements ObjectBoxOps;

class MockEmbeddingService extends Mock implements EmbeddingService;

class MockDemoModeGateway extends Mock implements DemoModeGateway;

class MockProfileSwitcher extends Mock implements ProfileSwitcher;

class MockWorldHandle extends Mock implements WorldHandle;

class MockProfileResolver extends Mock implements ProfileResolver;

class MockProfileAutomationResolver extends Mock
    implements ProfileAutomationResolver;

class MockProfileAutomationService extends Mock
    implements ProfileAutomationService;

class MockSkillInferenceRunner extends Mock implements SkillInferenceRunner;

class MockDocumentSkillLibrary extends Mock implements DocumentSkillLibrary;

class MockTaskDocumentGenerator extends Mock implements TaskDocumentGenerator;

class MockProposedDocumentDrafts extends Mock implements ProposedDocumentDrafts;

class MockInferenceBackfillDetector extends Mock
    implements InferenceBackfillDetector;

class MockRelatedTaskLookup extends Mock implements RelatedTaskLookup;

class MockAutomaticImageAnalysisTrigger extends Mock
    implements AutomaticImageAnalysisTrigger;

class MockPromptBuilderHelper extends Mock implements PromptBuilderHelper;

class MockPagingController extends Mock
    implements PagingController<int, JournalEntity>;

class MockUrlLauncher extends Mock
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform;

class FakeLaunchOptions extends Fake implements LaunchOptions;

class MockLinkedFromEntriesController extends LinkedFromEntriesController {
  new(this._entities);
  final List<JournalEntity> _entities;

  @override
  Future<List<JournalEntity>> build() async => _entities;
}

class MockLinkedEntriesController extends LinkedEntriesController {
  new([this._links = const [], super.id]);

  final List<EntryLink> _links;

  @override
  Future<List<EntryLink>> build() async => _links;
}

class MockEntryCreationService extends Mock implements EntryCreationService;

class MockSpeechDictionaryService extends Mock
    implements SpeechDictionaryService;

/// Mock for the MediaKit [Player] used by audio duration extraction and the
/// speech recorder.
class MockPlayer extends Mock implements Player;

class MockNativePlayer extends Mock implements NativePlayer;

class MockVideoImporter extends Mock implements VideoImporter;

class MockPersonPhotoTimelineTrigger extends Mock
    implements PersonPhotoTimelineTrigger;

class MockPlayerState extends Mock implements PlayerState;

/// Mock for the MediaKit [PlayerStream] exposing event streams such as
/// `duration`.
class MockPlayerStream extends Mock implements PlayerStream;

/// Mock for the phone's [AudioSession], claimed while the voice speaks.
class MockAudioSession extends Mock implements AudioSession;

class MockQueryExecutor extends Mock implements drift.QueryExecutor;

class MockTransactionExecutor extends Mock implements drift.TransactionExecutor;

class MockQueryExecutorUser extends Mock implements drift.QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    drift.QueryExecutor executor,
    drift.OpeningDetails details,
  ) async {}
}

class MockPathProviderPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform;

/// Fake [FileSelectorPlatform] for tests that exercise the desktop file
/// picker (`openFiles`) or save panel (`getSaveLocation`) without hitting the
/// native plugin. Defaults to returning nothing (as if the user cancelled the
/// dialog); set [filesToReturn] / [saveLocationToReturn] to simulate a
/// selection.
class FakeFileSelectorPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements FileSelectorPlatform {
  List<XFile> filesToReturn = const [];
  List<XTypeGroup>? lastAcceptedTypeGroups;

  /// Location returned by [getSaveLocation]; `null` simulates the user
  /// dismissing the save panel.
  FileSaveLocation? saveLocationToReturn;
  String? lastSuggestedName;

  /// The folder the user picks; `null` for a dismissed dialog.
  String? directoryToReturn;

  @override
  Future<String?> getDirectoryPathWithOptions(
    FileDialogOptions options,
  ) async => directoryToReturn;

  @override
  Future<List<XFile>> openFiles({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async {
    lastAcceptedTypeGroups = acceptedTypeGroups;
    return filesToReturn;
  }

  /// The single-file picker; the first of [filesToReturn], or `null` for a
  /// dismissed dialog.
  @override
  Future<XFile?> openFile({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) async {
    lastAcceptedTypeGroups = acceptedTypeGroups;
    return filesToReturn.firstOrNull;
  }

  @override
  Future<FileSaveLocation?> getSaveLocation({
    List<XTypeGroup>? acceptedTypeGroups,
    SaveDialogOptions options = const SaveDialogOptions(),
  }) async {
    lastAcceptedTypeGroups = acceptedTypeGroups;
    lastSuggestedName = options.suggestedName;
    return saveLocationToReturn;
  }
}

/// Mocks for the Supertonic TTS engine's native boundary
/// (`flutter_onnxruntime`) so the engine/session orchestration — caching,
/// output, and OrtValue disposal — can be unit-tested without the runtime.
class MockOrtValue extends Mock implements OrtValue;

class MockOrtSession extends Mock implements OrtSession;

class MockOnnxRuntime extends Mock implements OnnxRuntime;

class MockSupertonicTtsSession extends Mock implements SupertonicTtsSession;

class MockIoFile extends Mock implements io.File;

class MockIoDirectory extends Mock implements io.Directory;

class MockIoHttpClient extends Mock implements io.HttpClient;

class MockSherpaModelRepository extends Mock implements SherpaModelRepository;

class MockSherpaTranscriptionRepository extends Mock
    implements SherpaTranscriptionRepository;

class MockTinyAsrModelRepository extends Mock implements TinyAsrModelRepository;

class MockTinyAsrTranscriptionRepository extends Mock
    implements TinyAsrTranscriptionRepository;

class MockTinyAsrModels extends Mock implements TinyAsrModels;

class MockTinyAsrTranscription extends Mock implements TinyAsrTranscription;

class MockTinyAsrRecognition extends Mock implements TinyAsrRecognition;

class MockRandomAccessFile extends Mock implements io.RandomAccessFile;

class MockTinyAsrSession extends Mock implements TinyAsrSession;

class MockTinyAsrListener extends Mock implements TinyAsrListener;

class MockSherpaRecognizer extends Mock implements sherpa.OfflineRecognizer;

class MockSherpaStream extends Mock implements sherpa.OfflineStream;

class MockRelationshipProposalService extends Mock
    implements RelationshipProposalService;

class MockScreenshotHost extends Mock implements ScreenshotHost;

class MockProcess extends Mock implements io.Process;

class MockStdout extends Mock implements io.Stdout;

class MockGitHubClient extends Mock implements GitHubClient;

class MockGitHubTokenStorage extends Mock implements GitHubTokenStorage;

class MockPullRequestRepository extends Mock implements PullRequestRepository;

class MockEventReportWriter extends Mock implements EventReportWriter;

class MockTaskDocumentRepository extends Mock implements TaskDocumentRepository;

class MockTaskDocumentSummarizer extends Mock implements TaskDocumentSummarizer;

class MockPullRequestService extends Mock implements PullRequestService;

class MockPullRequestSummarizer extends Mock implements PullRequestSummarizer;

class MockPullRequestImageFetcher extends Mock
    implements PullRequestImageFetcher;

class MockPullRequestImageAttacher extends Mock
    implements PullRequestImageAttacher;

class MockPullRequestContextService extends Mock
    implements PullRequestContextService;

class MockPurgedEntryGuard extends Mock implements PurgedEntryGuard;

/// An [InferenceStatusController] fixed at [status] — for a surface that
/// shows what a transcription or other run is doing, without running one.
class FixedInferenceStatusController extends InferenceStatusController {
  new(this.status);

  final InferenceStatus status;

  @override
  InferenceStatus build() => status;
}

class MockAgentLogCompactor extends Mock implements AgentLogCompactor;

class MockAgentKnowledgeService extends Mock implements AgentKnowledgeService;

class MockGoalFollowService extends Mock implements GoalFollowService;

class MockEveningPlanPrompts extends Mock implements EveningPlanPrompts;

class MockDayPlannerChatService extends Mock implements DayPlannerChatService;
