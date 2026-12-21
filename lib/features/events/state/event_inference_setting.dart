import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/ai/services/profile_automation_service.dart';
import 'package:lotti/features/ai/state/ai_runtime_settings_controller.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';

/// Why an event's photos and voice memos are not analysed or transcribed on
/// their own: a choice in its category's settings, not a failure.
enum EventInferenceWithheld {
  /// The category's *Automatic inference* switch is off.
  switchedOff,

  /// The switch is on, but no profile the event resolves to analyses a
  /// photo or transcribes a recording by itself.
  noProfile,
}

/// What withholds automatic inference from an event, filed under a
/// category; null when it runs — or when the category is not found, so
/// nothing is claimed about a category the app cannot read.
///
/// The same consent the automatic triggers and the category catch-up answer
/// to ([ProfileAutomationService.hasAutomatedSkillType]), asked for the two
/// kinds an event's media go through. It is asked again on every category
/// edit, when the event's agent changes, and when an inference profile,
/// model, provider or skill is edited, or the Settings default changes —
/// each can decide it.
final FutureProviderFamily<
  EventInferenceWithheld?,
  ({String eventId, String categoryId})
>
eventInferenceWithheldProvider = FutureProvider.autoDispose
    .family<EventInferenceWithheld?, ({String eventId, String categoryId})>(
      (ref, key) async {
        // The probes below read the event's agent and the AI setup once;
        // these watches ask again when an agent is assigned or a profile,
        // model, provider or skill is edited.
        ref.watch(eventAgentProvider(key.eventId));
        for (final type in const [
          AiConfigType.inferenceProfile,
          AiConfigType.model,
          AiConfigType.inferenceProvider,
          AiConfigType.skill,
        ]) {
          ref.watch(aiConfigByTypeControllerProvider(type));
        }
        // The Settings default, which transcription falls back to.
        ref.watch(
          defaultInferenceProfileControllerProvider.select((v) => v.value),
        );
        final categories = await ref.watch(categoriesStreamProvider.future);
        final category = categories.firstWhereOrNull(
          (category) => category.id == key.categoryId,
        );
        if (category == null) return null;
        if (!category.automaticInferenceEnabledEffective) {
          return EventInferenceWithheld.switchedOff;
        }
        final automation = ref.watch(profileAutomationServiceProvider);
        for (final skillType in const [
          SkillType.imageAnalysis,
          SkillType.transcription,
        ]) {
          if (await automation.hasAutomatedSkillType(
            subjectId: key.eventId,
            skillType: skillType,
          )) {
            return null;
          }
        }
        return EventInferenceWithheld.noProfile;
      },
      name: 'eventInferenceWithheldProvider',
    );
