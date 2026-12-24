import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/logic/repositories/event_project_repository.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';

/// The project an event belongs to, or null without one and while the user may
/// not see it. Read again when a link of the event is written or removed, when
/// any project is, and when private entries are shown or hidden.
final FutureProviderFamily<ProjectEntry?, String> projectOfEventProvider =
    FutureProvider.autoDispose.family<ProjectEntry?, String>((ref, eventId) {
      _readAgainOn(ref, {eventId});
      return ref.watch(eventProjectRepositoryProvider).getProjectOf(eventId);
    }, name: 'projectOfEventProvider');

/// The projects an event of a category can be put into; see
/// [EventProjectRepository.getChoices].
final FutureProviderFamily<List<ProjectEntry>, String?>
eventProjectChoicesProvider = FutureProvider.autoDispose
    .family<List<ProjectEntry>, String?>((ref, categoryId) {
      _readAgainOn(ref, const {});
      return ref.watch(eventProjectRepositoryProvider).getChoices(categoryId);
    }, name: 'eventProjectChoicesProvider');

void _readAgainOn(Ref ref, Set<String> ids) {
  final on = {...ids, projectNotification, privateToggleNotification};
  final subscription = ref
      .read(updateNotificationsProvider)
      .updateStream
      .listen((affected) {
        if (affected.any(on.contains)) ref.invalidateSelf();
      });
  ref.onDispose(subscription.cancel);
}
