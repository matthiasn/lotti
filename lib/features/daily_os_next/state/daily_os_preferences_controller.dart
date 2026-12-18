import 'dart:async';

import 'package:clock/clock.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/utils/daily_os_preferences_keys.dart';

export 'package:lotti/utils/daily_os_preferences_keys.dart';

/// User-scoped Daily OS settings, persisted in [SettingsDb]: the greeting
/// name and one-shot coachmark flags. Immutable; mutated through
/// [DailyOsPreferencesController].
@immutable
class DailyOsPreferences {
  const new({
    this.userName = '',
    this.timelineGesturesLearned = false,
  });

  final String userName;

  /// One-shot coachmark: true once the user has paged the timeline lanes,
  /// pinch-zoomed, or toggled the lane mode — the "Swipe for actual ·
  /// pinch to zoom" hint retires permanently after the first use.
  final bool timelineGesturesLearned;

  bool get hasUserName => userName.trim().isNotEmpty;

  DailyOsPreferences copyWith({
    String? userName,
    bool? timelineGesturesLearned,
  }) {
    return DailyOsPreferences(
      userName: userName ?? this.userName,
      timelineGesturesLearned:
          timelineGesturesLearned ?? this.timelineGesturesLearned,
    );
  }
}

/// Loads [DailyOsPreferences] from [SettingsDb] on build and writes each
/// mutation straight back. The `_userNameEdited` guard ensures an in-flight async load never clobbers
/// a value the user has already changed in this session; coachmark flags need
/// no guard because they only ever flip false→true.
///
/// The greeting name additionally syncs across a user's devices: [setUserName]
/// stamps a last-write timestamp and enqueues a debounced
/// `SyncMessage.dailyOsUserName`, and an inbound synced change (surfaced as a
/// `settingsNotification`) reloads the name here under last-write-wins. On load,
/// a name that exists locally but was never published — a pre-sync name, or one
/// edited while the outbox was unavailable — is bootstrapped once so it still
/// reaches other devices without a re-edit. The coachmark flags remain
/// device-local.
class DailyOsPreferencesController extends Notifier<DailyOsPreferences> {
  late DomainLogger _logger;

  bool _userNameEdited = false;

  StreamSubscription<Set<String>>? _settingsNotificationSub;
  final _syncDebounceKey =
      'daily_os.userName.sync.${identityHashCode(Object())}';

  @override
  DailyOsPreferences build() {
    _logger = ref.watch(domainLoggerProvider);
    ref.onDispose(() {
      unawaited(_settingsNotificationSub?.cancel());
      EasyDebounce.cancel(_syncDebounceKey);
    });
    // Subscribe before the initial load so a synced name arriving during the
    // load window is not missed.
    _watchSyncedUserName();
    unawaited(_load());
    return const DailyOsPreferences();
  }

  Future<void> _load() async {
    if (!getIt.isRegistered<SettingsDb>()) return;
    final values = await ref.read(settingsDbProvider).itemsByKeys(
      const [
        dailyOsUserNameSettingsKey,
        dailyOsUserNameUpdatedAtSettingsKey,
        dailyOsUserNameSyncedAtSettingsKey,
        dailyOsTimelineGesturesLearnedSettingsKey,
      ],
    );
    if (!ref.mounted) return;

    var next = state;
    if (!_userNameEdited) {
      next = next.copyWith(
        userName: values[dailyOsUserNameSettingsKey]?.trim() ?? '',
      );
    }
    // The coachmark flags only ever go from false to true, so a stored
    // true always wins — no edited-guard needed.
    next = next.copyWith(
      timelineGesturesLearned:
          next.timelineGesturesLearned ||
          values[dailyOsTimelineGesturesLearnedSettingsKey] == 'true',
    );
    state = next;
    _bootstrapUserNameSyncIfNeeded(
      name: values[dailyOsUserNameSettingsKey]?.trim() ?? '',
      storedUpdatedAt: values[dailyOsUserNameUpdatedAtSettingsKey],
      storedSyncedAt: values[dailyOsUserNameSyncedAtSettingsKey],
    );
  }

  /// Oldest-possible last-write stamp for a name that predates sync. Any real
  /// edit on any device carries a much larger epoch-millis stamp and so wins
  /// last-write-wins, meaning bootstrapping never clobbers an explicit choice.
  static const _bootstrapUpdatedAt = 1;

  /// Publishes a locally stored name this device has never synced — an existing
  /// pre-sync name, or one edited while the outbox was unavailable — exactly
  /// once, so it reaches the user's other devices without a re-edit.
  ///
  /// [dailyOsUserNameSyncedAtSettingsKey] records the timestamp last actually
  /// enqueued (written on enqueue success and by inbound apply), so a name is
  /// bootstrapped only until it has been published, and a name received from
  /// another device is never re-published.
  void _bootstrapUserNameSyncIfNeeded({
    required String name,
    required String? storedUpdatedAt,
    required String? storedSyncedAt,
  }) {
    // A live edit this session already enqueued through setUserName.
    if (_userNameEdited || name.isEmpty) return;
    if (!getIt.isRegistered<OutboxService>()) return;
    final updatedAt =
        int.tryParse(storedUpdatedAt ?? '') ?? _bootstrapUpdatedAt;
    if (int.tryParse(storedSyncedAt ?? '') == updatedAt) return;
    _enqueueUserNameSync(name, updatedAt);
  }

  /// Permanently retires the timeline's gesture hint — called the first
  /// time the user pages the lanes, pinch-zooms, or toggles the lane mode.
  void markTimelineGesturesLearned() {
    if (state.timelineGesturesLearned) return;
    state = state.copyWith(timelineGesturesLearned: true);
    _save(dailyOsTimelineGesturesLearnedSettingsKey, 'true');
  }

  void setUserName(String value) {
    final trimmed = value.trim();
    // Skip a no-op edit: this avoids a redundant write, timestamp bump, and
    // outbound sync message, and closes any echo loop when the text field is
    // repopulated with a name that just arrived from another device.
    if (trimmed == state.userName) return;
    _userNameEdited = true;
    state = state.copyWith(userName: trimmed);
    // Persist the name and a fresh last-write timestamp together so the
    // outbound sync message and the local settings row agree on the winner.
    unawaited(_persistUserName(trimmed, clock.now().millisecondsSinceEpoch));
  }

  Future<void> _persistUserName(String userName, int timestamp) async {
    if (!getIt.isRegistered<SettingsDb>()) return;
    try {
      final saved = await ref
          .read(settingsDbProvider)
          .saveLocalSettingsGroup(
            {dailyOsUserNameSettingsKey: userName},
            stampKey: dailyOsUserNameUpdatedAtSettingsKey,
            timestamp: timestamp,
          );
      if (!ref.mounted) return;
      _enqueueUserNameSync(
        saved.values[dailyOsUserNameSettingsKey]!,
        saved.updatedAt,
      );
    } catch (error, stackTrace) {
      _logger.error(
        LogDomain.dailyOs,
        error,
        stackTrace: stackTrace,
        subDomain: 'persist',
      );
    }
  }

  /// Debounced outbound sync of the greeting name. Coalesces rapid keystrokes
  /// into one message and is a no-op before sync is configured
  /// (`OutboxService` unregistered).
  void _enqueueUserNameSync(String userName, int updatedAt) {
    EasyDebounce.debounce(
      _syncDebounceKey,
      const Duration(milliseconds: 250),
      () async {
        if (!getIt.isRegistered<OutboxService>()) return;
        try {
          await ref
              .read(outboxServiceProvider)
              .enqueueMessage(
                SyncMessage.dailyOsUserName(
                  userName: userName,
                  updatedAt: updatedAt,
                  status: SyncEntryStatus.update,
                ),
              );
          if (!ref.mounted) return;
          // Record what we published so this name is not bootstrapped again.
          await _save(dailyOsUserNameSyncedAtSettingsKey, updatedAt.toString());
        } catch (e, st) {
          _logger.error(
            LogDomain.dailyOs,
            e,
            stackTrace: st,
            subDomain: 'enqueue',
          );
        }
      },
    );
  }

  /// Reloads the greeting name when a synced settings change lands, so an
  /// already-open Daily OS surface reflects a name set on another device.
  void _watchSyncedUserName() {
    if (!getIt.isRegistered<UpdateNotifications>()) return;
    _settingsNotificationSub = ref
        .read(updateNotificationsProvider)
        .updateStream
        .listen(
          (ids) async {
            // Reload on every settings notification. Each reload reads the current
            // stored value, so overlapping notifications never strand the
            // controller on a stale name — there is no in-flight guard to drop a
            // newer update.
            if (!ids.contains(settingsNotification)) return;
            try {
              await _reloadUserNameFromSettings();
            } catch (e, st) {
              _logger.error(
                LogDomain.dailyOs,
                e,
                stackTrace: st,
                subDomain: 'reload',
              );
            }
          },
        );
  }

  Future<void> _reloadUserNameFromSettings() async {
    if (!getIt.isRegistered<SettingsDb>()) return;
    // The apply phase already resolved last-write-wins before writing, so the
    // stored value is authoritative — override even a locally edited name. The
    // reload never enqueues, so it cannot echo back to other devices.
    final stored = await ref
        .read(settingsDbProvider)
        .itemByKey(
          dailyOsUserNameSettingsKey,
        );
    if (!ref.mounted) return;
    final synced = stored?.trim() ?? '';
    if (synced != state.userName) {
      state = state.copyWith(userName: synced);
    }
  }

  /// Starts the write of [key] and returns it, or null when no settings
  /// store is wired. Callers that do not need the outcome ignore the result.
  Future<int>? _save(String key, String value) {
    if (!getIt.isRegistered<SettingsDb>()) return null;
    return ref.read(settingsDbProvider).saveSettingsItem(key, value);
  }
}

final dailyOsPreferencesControllerProvider =
    NotifierProvider<DailyOsPreferencesController, DailyOsPreferences>(
      DailyOsPreferencesController.new,
    );
