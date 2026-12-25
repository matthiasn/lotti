import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/nudges/logic/nudge_banner_snooze.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:lotti/features/time_tunnel/service/tunnel_month_banners.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/device_messages.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/manual_language_controller.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// A change that can make a month one to look back on, or no longer one.
const Set<String> _memoryTokens = {
  eventNotification,
  checkInNotification,
  audioNotification,
  textEntryNotification,
  goalNotification,
  relationshipNotification,
  linkNotification,
};

/// In the language chosen for the app, or else that of the device.
AppLocalizations _messages(Ref ref) =>
    switch (ref.watch(manualLanguageControllerProvider).value) {
      final chosen? => lookupAppLocalizations(chosen.locale),
      null => deviceMessages(),
    };

String _nameOf(DateTime month, AppLocalizations messages) =>
    DateFormat('LLLL', messages.localeName).format(month);

/// Raises the banner of a month that is over, and takes it down.
final tunnelMonthBannersProvider = Provider<TunnelMonthBanners>((ref) {
  final messages = _messages(ref);
  return TunnelMonthBanners(
    agents: ref.watch(agentRepositoryProvider),
    sync: ref.watch(agentSyncServiceProvider),
    holdsMemories: ref.watch(timeTunnelRepositoryProvider).holdsMemories,
    words: (month) => (
      headline: messages.timeTunnelMonthBannerHeadline(
        _nameOf(month, messages),
      ),
      cta: messages.timeTunnelMonthBannerCta,
    ),
    onChanged: () => ref.read(updateNotificationsProvider).notifyUiOnly({
      tunnelMonthAgentId,
    }),
  );
}, name: 'tunnelMonthBannersProvider');

/// "Your November is ready." for the shared dock, once that month is over and
/// while the tunnel is on. Registered in `app_bootstrap.dart`
/// (`nudgeBannerSourcesProvider`).
///
/// Reading it is also what raises the banner, which is safe to repeat.
final FutureProvider<List<NudgeBannerEntry>> activeTunnelMonthNudgesProvider =
    FutureProvider.autoDispose<List<NudgeBannerEntry>>((ref) async {
      final isOn =
          ref.watch(configFlagProvider(enableTimeTunnelFlag)).value ?? false;
      if (!isOn) return const [];
      // A timer does not run while the device sleeps.
      final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
      // Memories can arrive after the app was opened, from another device.
      final memories = ref
          .watch(updateNotificationsProvider)
          .updateStream
          .where((ids) => ids.any(_memoryTokens.contains))
          .listen((_) => ref.invalidateSelf());
      ref
        ..onDispose(lifecycle.dispose)
        ..onDispose(memories.cancel)
        ..watch(agentUpdateStreamProvider(tunnelMonthAgentId))
        // What a month holds depends on it.
        ..watch(configFlagProvider(privateFlag));
      final messages = _messages(ref);
      final now = clock.now();
      final month = tunnelLastMonth(now);
      final banner = await ref.watch(tunnelMonthBannersProvider).lastMonth(now);
      if (!ref.mounted) return const [];

      final deadlines = [DateTime(now.year, now.month + 1)];
      final entries = <NudgeBannerEntry>[];
      if (banner != null) {
        final view = NudgeEntityView.of(banner)!;
        final isPutOff = nudgeBannerIsDismissedForDay(view, now);
        deadlines.addAll([
          tunnelMonthQuietAt(month),
          ?nudgeBannerSnoozedUntil(view),
          if (isPutOff) nudgeBannerNextLocalMidnight(now),
        ]);
        // Left out while it is quiet: the dock does not redraw for the same
        // banners again, and would not bring it back.
        if (!isPutOff && !nudgeBannerIsSnoozed(view, now)) {
          entries.add((
            nudge: view,
            subjectTitle: _nameOf(month, messages),
            kind: NudgeBannerKind.month,
            tapRoute: tunnelMonthsPath((year: month.year, month: month.month)),
          ));
        }
      }
      final next = deadlines
          .where((it) => it.isAfter(now))
          .reduce((a, b) => a.isBefore(b) ? a : b);
      // From here, as reading took its time. One that passed meanwhile is due now.
      final timer = Timer(next.difference(clock.now()), ref.invalidateSelf);
      ref.onDispose(timer.cancel);
      return entries;
    }, name: 'activeTunnelMonthNudgesProvider');
