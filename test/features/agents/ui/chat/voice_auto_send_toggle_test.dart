import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/state/voice_auto_send_controller.dart';
import 'package:lotti/features/agents/ui/chat/voice_auto_send_toggle.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';

void main() {
  testWidgets('says what it does, and shows and stores the choice', (
    tester,
  ) async {
    final settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const VoiceAutoSendToggle(),
        overrides: [settingsDbProvider.overrideWithValue(settings)],
      ),
    );
    await tester.pump();
    bool on() => tester
        .widget<DesignSystemToggle>(find.byType(DesignSystemToggle))
        .value;

    expect(find.text('Send when I finish speaking'), findsOneWidget);
    expect(on(), isFalse);
    await tester.tap(find.byType(DesignSystemToggle));
    await tester.pump();
    expect(on(), isTrue);
    verify(
      () => settings.saveSettingsItem(voiceAutoSendSettingsKey, 'true'),
    ).called(1);
  });
}
