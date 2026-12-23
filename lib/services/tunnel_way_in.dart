import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';

/// The way into the time tunnel at [path] from something it can show. Null
/// while the tunnel is off.
VoidCallback? watchTunnelWayIn(WidgetRef ref, String path) =>
    ref.watch(configFlagProvider(enableTimeTunnelFlag)).value ?? false
    ? () => beamToNamed(path)
    : null;
