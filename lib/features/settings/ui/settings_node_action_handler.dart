import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/settings/domain/settings_node.dart';
import 'package:lotti/features/time_tunnel/ui/space/year_in_space_page.dart';
import 'package:lotti/features/time_tunnel/ui/time_tunnel_page.dart';
import 'package:lotti/features/whats_new/ui/whats_new_modal.dart';
import 'package:lotti/providers/manual_language_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Performs [SettingsNode.action] and reports whether an action was handled.
///
/// The Settings tree is shared by desktop and mobile, so both surfaces route
/// a tap through here first: the Manual opens the locale-aware manual URL,
/// What's New opens its modal and the time tunnel opens over the whole
/// window, on either platform, instead of being treated as a settings page.
bool handleSettingsNodeAction(
  BuildContext context,
  WidgetRef ref,
  SettingsNode node,
) {
  switch (node.action) {
    case SettingsNodeAction.openManual:
      unawaited(openManualForCurrentLocale(ref));
      return true;
    case SettingsNodeAction.openWhatsNew:
      unawaited(WhatsNewModal.show(context, ref));
      return true;
    case SettingsNodeAction.openTimeTunnel:
      // On the root navigator, so the tunnel covers the sidebar too; it
      // brings its own close control.
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => const TimeTunnelPage(),
        ),
      );
      return true;
    case SettingsNodeAction.openYearInSpace:
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => const YearInSpacePage(),
        ),
      );
      return true;
    case null:
      return false;
  }
}
