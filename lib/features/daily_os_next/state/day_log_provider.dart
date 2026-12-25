import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/providers/service_providers.dart';

/// All that was recorded on a day and may be seen right now: private entries only
/// while they are shown, and in a lockdown only its categories.
final FutureProviderFamily<List<DayLogEntry>, DateTime> dayLogProvider =
    FutureProvider.autoDispose.family<List<DayLogEntry>, DateTime>((
      ref,
      day,
    ) async {
      ref.watch(dailyOsActualTimeUpdateProvider);
      final lockdown = ref.watch(lockdownControllerProvider);
      final db = ref.watch(journalDbProvider);
      final showPrivate = await ref.watch(configFlagProvider('private').future);
      final entries = await loadDayLog(db, day, showPrivate: showPrivate);
      return [
        for (final entry in entries)
          if (lockdown.allows(entry.categoryId)) entry,
      ];
    }, name: 'dayLogProvider');
