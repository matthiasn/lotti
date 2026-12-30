import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/assign_agent_cta_part.dart';
import 'package:lotti/features/ai/backfill/inference_backfill_queue.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Asks whether an agent may read the event [event], which was made of a moment
/// from Apple's suggestions (ADR 0240). It takes the place of everything an agent
/// has on the page until the answer is yes. After *Not now* the question is a
/// quiet line that can still be answered.
class EventConsentCard extends ConsumerStatefulWidget {
  const new({required this.event, required this.photoCount, super.key});

  final JournalEvent event;
  final int photoCount;

  @override
  ConsumerState<EventConsentCard> createState() => _EventConsentCardState();
}

class _EventConsentCardState extends ConsumerState<EventConsentCard> {
  bool _isBusy = false;

  String get _eventId => widget.event.meta.id;

  Future<void> _decline() async {
    if (!await _store(EventModelConsent.declined) && mounted) _failed();
  }

  Future<bool> _store(EventModelConsent? consent) => ref
      .read(journalRepositoryProvider)
      .changeEventData(
        _eventId,
        (data) => data.modelConsent == consent
            ? null
            : data.copyWith(modelConsent: consent),
      );

  void _failed() => context.showToast(
    tone: DesignSystemToastTone.error,
    title: context.messages.saveFailedRetry,
  );

  /// Gives the event the agent of its category. Without one the user picks it, and
  /// the event stays held back until they have.
  Future<void> _allow() async {
    final categoryId = widget.event.meta.categoryId;
    final category = categoryId == null
        ? null
        : ref.read(entitiesCacheServiceProvider)?.getCategoryById(categoryId);
    if (category?.defaultEventTemplateId == null) {
      return showAssignEventAgentPicker(context, ref, _eventId);
    }
    // Read before the first await: the card goes once the answer is stored.
    final service = ref.read(eventAgentServiceProvider);
    final logger = ref.read(domainLoggerProvider);
    final backfill = ref.read(inferenceBackfillQueueProvider.notifier);
    final container = ProviderScope.containerOf(context, listen: false);
    final event = widget.event;
    setState(() => _isBusy = true);
    try {
      if (!await _store(null)) {
        if (mounted) _failed();
        return;
      }
      await autoAssignCategoryEventAgentWith(
        service,
        event.copyWith(data: event.data.copyWith(modelConsent: null)),
        domainLogger: logger,
      );
      container.invalidate(eventAgentProvider(event.meta.id));
      await backfill.enqueueAllMissing(event.meta.id);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final isAsked = widget.event.data.modelConsent == EventModelConsent.asked;
    return DesignSystemSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step4,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.spacing.step3,
            children: [
              Text(
                isAsked
                    ? messages.eventConsentTitle
                    : messages.eventConsentNoTitle,
                style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
              Text(
                isAsked
                    ? messages.eventConsentBody(widget.photoCount)
                    : messages.eventConsentNoBody,
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            ],
          ),
          if (isAsked) ...[
            DesignSystemButton(
              key: const ValueKey('eventConsentYes'),
              label: messages.eventConsentYes,
              leadingIcon: LottiIcons.aiSpark,
              size: DesignSystemButtonSize.large,
              fullWidth: true,
              isLoading: _isBusy,
              onPressed: _isBusy ? null : _allow,
            ),
            DesignSystemButton(
              key: const ValueKey('eventConsentNotNow'),
              label: messages.eventConsentNotNow,
              variant: DesignSystemButtonVariant.quiet,
              size: DesignSystemButtonSize.large,
              fullWidth: true,
              onPressed: _isBusy ? null : _decline,
            ),
          ] else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: DesignSystemButton(
                key: const ValueKey('eventConsentYes'),
                label: messages.eventConsentLater,
                variant: DesignSystemButtonVariant.tertiary,
                isLoading: _isBusy,
                onPressed: _isBusy ? null : _allow,
              ),
            ),
        ],
      ),
    );
  }
}
