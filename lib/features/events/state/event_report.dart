import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/events/service/event_report_writer.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';

final Provider<EventReportWriter> eventReportWriterProvider =
    Provider<EventReportWriter>(
      (ref) => EventReportWriter(
        runner: ref.watch(skillInferenceRunnerProvider),
        documents: ref.watch(taskDocumentRepositoryProvider),
        journal: ref.watch(journalRepositoryProvider),
        resolveProfile: (eventId) => ref
            .read(profileAutomationResolverProvider)
            .resolveForSubject(eventId),
        logger: ref.watch(domainLoggerProvider),
      ),
      name: 'eventReportWriterProvider',
    );

/// The report on an event (ADR 0217): the document it holds that has a text. A
/// device can hold two for a moment, when one was deleted elsewhere and written
/// again; the newer one is the report then.
final ProviderFamily<TaskDocumentEntry?, String> eventReportProvider = Provider
    .autoDispose
    .family<TaskDocumentEntry?, String>(
      (ref, eventId) => ref
          .watch(taskDocumentsProvider(eventId))
          .where((document) => document.data.current != null)
          .lastOrNull,
      name: 'eventReportProvider',
    );

/// Whether an event that starts at `start` has started, said again when it
/// does: no notification comes for that.
final ProviderFamily<bool, DateTime> eventHasStartedProvider = Provider
    .autoDispose
    .family<bool, DateTime>((ref, start) {
      final wait = start.difference(clock.now());
      if (wait <= Duration.zero) return true;
      final timer = Timer(wait, ref.invalidateSelf);
      ref.onDispose(timer.cancel);
      return false;
    }, name: 'eventHasStartedProvider');

/// What an event has to write a report from, read again when an entry is
/// added to it or changes, a transcript or a photo's analysis lands. A future,
/// so what is shown stays while it is read again.
final FutureProviderFamily<EventMaterial, String> eventMaterialProvider =
    FutureProvider.autoDispose.family<EventMaterial, String>((
      ref,
      eventId,
    ) async {
      final photoIds = {
        for (final entry in ref.watch(
          resolvedOutgoingLinkedEntriesProvider(eventId),
        ))
          if (entry is JournalImage) entry.meta.id,
      };
      // An analysis names its photo when it lands. One subscription, as an event
      // can have hundreds of them; before the read, so none is missed.
      final subscription = ref
          .watch(updateNotificationsProvider)
          .updateStream
          .listen((ids) {
            if (ids.any(photoIds.contains)) ref.invalidateSelf();
          });
      ref.onDispose(subscription.cancel);
      final event = ref.watch(entryControllerProvider(eventId)).value?.entry;
      if (event is! JournalEvent) {
        return (
          entries: const <EventReportMaterial>[],
          withheld: 0,
          hasReport: false,
        );
      }
      return ref.watch(eventReportWriterProvider).materialOf(event);
    }, name: 'eventMaterialProvider');

/// What of an event's material its report was not written from. Null until both
/// are read, as nothing is known to be missing before: also while the event is
/// known to have a report that is not there yet.
final ProviderFamily<List<EventReportMaterial>?, String> eventUntoldProvider =
    Provider.autoDispose.family<List<EventReportMaterial>?, String>((
      ref,
      eventId,
    ) {
      final material = ref.watch(eventMaterialProvider(eventId)).value;
      final report = ref.watch(eventReportProvider(eventId));
      if (report == null) {
        return material == null || material.hasReport ? null : material.entries;
      }
      final version = ref.watch(
        taskDocumentCurrentVersionProvider((
          taskId: eventId,
          documentId: report.id,
        )),
      );
      if (material == null || !version.hasValue) return null;
      final told = {...?version.value?.data.sourceIds};
      return [
        for (final entry in material.entries)
          if (!told.contains(entry.id)) entry,
      ];
    }, name: 'eventUntoldProvider');

/// Whether a report about the event is being written, and what came of the
/// last try.
typedef EventReportWriting = ({
  bool isWriting,
  EventReportWriteProblem? problem,
  String? detail,
});

/// Runs the writing of an event's report, one at a time, so a second tap or
/// the report's page over the event's does not start a second one. It goes on
/// when the page is left.
final NotifierProviderFamily<
  EventReportWritingController,
  EventReportWriting,
  String
>
eventReportWritingProvider = NotifierProvider.autoDispose
    .family<EventReportWritingController, EventReportWriting, String>(
      EventReportWritingController.new,
      name: 'eventReportWritingProvider',
    );

class EventReportWritingController extends Notifier<EventReportWriting> {
  new(this._eventId);

  final String _eventId;

  static const EventReportWriting _idle = (
    isWriting: false,
    problem: null,
    detail: null,
  );

  @override
  EventReportWriting build() => _idle;

  /// Writes the report; the id of the document it is, or null when none was
  /// written.
  Future<String?> write() => _run((writer) => writer.write(_eventId));

  /// Works what was recorded since into report [documentId], or [only] those
  /// entries of it.
  Future<void> addTo(String documentId, {Set<String>? only}) =>
      _run((writer) => writer.addTo(_eventId, documentId, only: only));

  Future<String?> _run(
    Future<EventReportWriteResult> Function(EventReportWriter writer) write,
  ) async {
    if (state.isWriting) return null;
    final link = ref.keepAlive();
    try {
      state = (isWriting: true, problem: null, detail: null);
      final result = await write(ref.read(eventReportWriterProvider));
      state = (
        isWriting: false,
        problem: result.problem,
        detail: result.detail,
      );
      return result.documentId;
    } finally {
      link.close();
    }
  }
}
