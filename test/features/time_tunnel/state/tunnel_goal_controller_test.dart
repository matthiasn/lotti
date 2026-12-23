import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_goal_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  late MockSettingsDb settings;

  setUp(() {
    settings = MockSettingsDb();
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
  });

  Future<ProviderContainer> open({String? stored}) async {
    when(() => settings.itemByKey(any())).thenAnswer((_) async => stored);
    final container = ProviderContainer(
      overrides: [
        settingsDbProvider.overrideWithValue(settings),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(tunnelGoalProvider, (_, _) {});
    await pumpEventQueue();
    return container;
  }

  test('is the steps until a goal is picked, which is kept on this '
      'device', () async {
    final container = await open();
    expect(container.read(tunnelGoalProvider), isNull);

    await container.read(tunnelGoalProvider.notifier).pick('run');
    expect(container.read(tunnelGoalProvider), 'run');
    verify(() => settings.saveSettingsItem(tunnelGoalKey, 'run')).called(1);
  });

  test('starts with the goal picked last, and can go back to the '
      'steps', () async {
    final container = await open(stored: 'run');
    expect(container.read(tunnelGoalProvider), 'run');

    await container.read(tunnelGoalProvider.notifier).pick(null);
    expect(container.read(tunnelGoalProvider), isNull);
    verify(() => settings.saveSettingsItem(tunnelGoalKey, '')).called(1);
    expect((await open(stored: '')).read(tunnelGoalProvider), isNull);
  });
}
