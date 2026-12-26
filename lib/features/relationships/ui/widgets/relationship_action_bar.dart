import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/glass_action_bar.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/model/person_name.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/service/check_in_transcription_service.dart';
import 'package:lotti/features/relationships/state/unsorted_capture_providers.dart';
import 'package:lotti/features/relationships/ui/widgets/person_capture_sheet.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/features/speech/ui/widgets/recording/action_bar_recording.dart';
import 'package:lotti/features/speech/ui/widgets/recording/glass_record_button.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';

/// The person page's sticky bottom bar: the bar a task's, an event's, a
/// project's and a goal's page dock. Left to right:
///
/// * **The mic** — the shared [GlassRecordButton]: talk about this person
///   right after you talked *to* them. It records in place: while the take
///   runs, the mic becomes the Stop of the bar's recording row
///   ([ActionBarRecording]) — beside the **+** when the bar has the room,
///   under it when not. Once the take is saved, wherever it was stopped, the
///   *Speak about …* sheet opens on it ([showPersonCaptureSheet]) to put it
///   on the timeline, hear its words and sort them for review — while this
///   page is the one on screen. A take that ends with the user elsewhere
///   still goes on the timeline and starts its words; the page offers the
///   sort when they are back.
/// * **+** — the create menu ([onAdd]): a note, a task, photos, a typed
///   check-in, a meeting. Its own glyph, never a second `⋯`: the hero's `⋯`
///   already means "manage this person".
///
/// Calling lives in the labelled contact row under the name, behind a
/// confirmation: in the bar, an unlabelled handset beside the capture verbs
/// could place a call by a mis-tap.
///
/// The host page must use `Scaffold.extendBody: true` so the content paints
/// behind the strip, and keep its last content clear of it.
class RelationshipActionBar extends ConsumerStatefulWidget {
  const new({
    required this.person,
    required this.onAdd,
    super.key,
  });

  /// The person whose page hosts the bar; a take is linked to them and
  /// filed in their category.
  final RelationshipEntry person;

  final VoidCallback onAdd;

  @visibleForTesting
  static const Key micKey = ValueKey('person-action-mic');

  @visibleForTesting
  static const Key addKey = ValueKey('person-action-add');

  @override
  ConsumerState<RelationshipActionBar> createState() =>
      _RelationshipActionBarState();
}

class _RelationshipActionBarState extends ConsumerState<RelationshipActionBar> {
  String get _id => widget.person.meta.id;

  Future<void> _record() async {
    // The app's providers outlive this bar: a take that ends after the page
    // was left is still finished through them.
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await _recordWith(container);
    } catch (error, stackTrace) {
      container
          .read(domainLoggerProvider)
          .error(
            LogDomain.general,
            error,
            stackTrace: stackTrace,
            subDomain: 'RelationshipActionBar',
            message: 'a take about a person',
          );
    }
  }

  Future<void> _recordWith(ProviderContainer container) async {
    final person = widget.person;
    final audioId = await ref
        .read(recordingSessionProvider)
        .start(
          linkedId: _id,
          categoryId: person.meta.categoryId,
          // The capture transcribes the take itself, with the person's names.
          transcriptionHandledByCaller: true,
        );
    if (audioId == null) return;
    // On screen, not merely mounted: the shell keeps other tabs' pages
    // mounted, and a take stopped from the strip there must not open a sheet
    // over whatever the user moved on to. A tab switch mutes this page only
    // with its frame, so one that is due comes first; in the background none
    // is, and the take must not wait for one.
    if (WidgetsBinding.instance.hasScheduledFrame) {
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted && TickerMode.getValuesNotifier(context).value.enabled) {
      await showPersonCaptureSheet(
        context: context,
        person: person,
        recordedAudioId: audioId,
      );
      return;
    }
    // Away when the take ended: it still lands on the timeline, marked for
    // the sort the page offers, with its words on their way.
    final logger = container.read(domainLoggerProvider);
    final placed = await placePersonCapture(
      timeline: container.read(personTimelineRepositoryProvider),
      unsorted: container.read(unsortedCapturesProvider.notifier),
      logger: logger,
      personId: _id,
      audioId: audioId,
    );
    if (!placed) return;
    try {
      final transcription = container.read(checkInTranscriptionServiceProvider);
      if (await transcription.canTranscribe(relationshipId: _id)) {
        transcription.transcribe(audioEntryId: audioId, relationshipId: _id);
      }
    } catch (error, stackTrace) {
      logger.error(
        LogDomain.general,
        error,
        stackTrace: stackTrace,
        subDomain: 'RelationshipActionBar',
        message: 'the words of a take recorded away from the page',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.designTokens.spacing;
    final messages = context.messages;
    // The glass reaches into the home-indicator inset; the row sits above.
    final safeBottomInset = MediaQuery.paddingOf(context).bottom;

    return DesignSystemGlassStrip(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          spacing.step5,
          spacing.step4,
          spacing.step5,
          spacing.step4 + safeBottomInset,
        ),
        child: ActionBarRecording(
          linkedId: _id,
          mic: GlassRecordButton(
            key: RelationshipActionBar.micKey,
            linkedId: _id,
            // A tap handler: _record logs its own failures.
            onPressed: _record,
          ),
          actions: (context, mic) => Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: spacing.step4,
            runSpacing: spacing.step4,
            children: [
              ?mic,
              DsGlassRoundButton(
                key: RelationshipActionBar.addKey,
                icon: LottiIcons.add,
                semanticLabel: messages.relationshipAddToTimeline(
                  widget.person.shortName,
                ),
                onPressed: widget.onAdd,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
