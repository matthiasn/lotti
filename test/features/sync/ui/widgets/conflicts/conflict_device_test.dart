import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/sync/sync_node_profile.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_device.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:material_ui/material_ui.dart';

import '../../../../../widget_test_utils.dart';
import 'conflict_test_entities.dart';

SyncNodeProfile _node(String host, String platform) => SyncNodeProfile(
  hostId: host,
  displayName: 'The $host',
  platform: platform,
  capabilities: const [],
  updatedAt: DateTime(2024, 3, 15),
);

Future<ConflictDevice> _deviceOf(
  WidgetTester tester, {
  required String? host,
  Size size = const Size(390, 844),
}) async {
  late ConflictDevice device;
  await tester.pumpWidget(
    makeTestableWidgetNoScroll(
      Builder(
        builder: (context) {
          device = conflictDeviceOf(
            context,
            host: host,
            ownHost: 'own',
            nodes: [
              _node('mac', 'macos'),
              _node('iphone', 'ios'),
              _node('pixel', 'android'),
              _node('console', 'linux'),
              _node('pc', 'windows'),
            ],
          );
          return const SizedBox.shrink();
        },
      ),
      mediaQueryData: MediaQueryData(size: size),
    ),
  );
  return device;
}

void main() {
  setUp(() {
    final (isMobile, isMacOS) = (platform.isMobile, platform.isMacOS);
    addTearDown(() {
      platform.isMobile = isMobile;
      platform.isMacOS = isMacOS;
    });
  });

  testWidgets('this device goes by its kind, with no profile needed', (
    tester,
  ) async {
    platform.isMobile = true;
    platform.isMacOS = false;
    expect(
      await _deviceOf(tester, host: 'own'),
      (
        icon: LottiIcons.phone,
        name: 'This phone',
        kind: ConflictDeviceKind.thisPhone,
      ),
    );
    expect(
      (await _deviceOf(tester, host: 'own', size: const Size(820, 1180))).name,
      'This device',
    );

    platform.isMobile = false;
    expect(
      await _deviceOf(tester, host: 'own'),
      (
        icon: LottiIcons.computer,
        name: 'This computer',
        kind: ConflictDeviceKind.thisComputer,
      ),
    );

    platform.isMacOS = true;
    expect(
      await _deviceOf(tester, host: 'own'),
      (
        icon: LottiIcons.laptop,
        name: 'This Mac',
        kind: ConflictDeviceKind.thisMac,
      ),
    );
  });

  testWidgets('another device goes by the name in its profile', (
    tester,
  ) async {
    for (final (host, icon) in [
      ('mac', LottiIcons.laptop),
      ('iphone', LottiIcons.phone),
      ('pixel', LottiIcons.phone),
      ('console', LottiIcons.computer),
      ('pc', LottiIcons.computer),
    ]) {
      expect(
        await _deviceOf(tester, host: host),
        (icon: icon, name: 'The $host', kind: ConflictDeviceKind.named),
      );
    }
  });

  testWidgets('an unknown host, or none, is another device', (tester) async {
    const another = (
      icon: LottiIcons.devices,
      name: 'Another device',
      kind: ConflictDeviceKind.unknown,
    );
    expect(await _deviceOf(tester, host: 'stranger'), another);
    expect(await _deviceOf(tester, host: null), another);
  });

  test('every entry type has a label of its own', () {
    final messages = AppLocalizationsEn();
    for (final MapEntry(key: label, value: (entity, _))
        in entriesOfEveryType.entries) {
      expect(conflictEntryTypeLabel(entity, messages), label);
    }
  });
}
