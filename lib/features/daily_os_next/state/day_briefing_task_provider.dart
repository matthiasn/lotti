import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';

/// A task as the day briefing lists it; null once it is gone. Reads itself
/// again when the task changes.
final FutureProviderFamily<Task?, String> dayBriefingTaskProvider =
    FutureProvider.autoDispose.family<Task?, String>((ref, taskId) async {
      final sub = ref.read(updateNotificationsProvider).updateStream.listen((
        affectedIds,
      ) {
        if (affectedIds.contains(taskId)) ref.invalidateSelf();
      });
      ref.onDispose(sub.cancel);
      final task = await ref.read(journalDbProvider).journalEntityById(taskId);
      return task is Task ? task : null;
    }, name: 'dayBriefingTaskProvider');
