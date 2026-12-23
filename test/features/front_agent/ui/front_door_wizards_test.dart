import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart';
import 'package:lotti/features/daily_os_next/services/day_recap_keeper.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/features/front_agent/ui/front_door_wizards.dart';
import 'package:lotti/features/projects/ui/widgets/project_create_modal.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

void main() {
  final today = DateTime(2026, 11);

  test("the day door says the words in today's planning chat and opens "
      'it', () async {
    final service = MockDayPlannerChatService();
    when(
      () => service.send(
        day: any(named: 'day'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((_) async {});
    final prompts = MockEveningPlanPrompts();
    when(() => prompts.onDayPlanned(any())).thenAnswer((_) async {});
    final beamed = <String>[];
    beamToNamedOverride = beamed.add;
    addTearDown(() => beamToNamedOverride = null);
    final container = ProviderContainer(
      overrides: [
        dayPlannerChatServiceProvider.overrideWithValue(service),
        eveningPlanPromptsProvider.overrideWithValue(prompts),
        dayRecapKeeperProvider.overrideWithValue(MockDayRecapKeeper()),
      ],
    );
    addTearDown(container.dispose);

    final day = await withClock(
      Clock.fixed(today.add(const Duration(hours: 9))),
      () => container.read(frontDayPlannerProvider)('Move the count'),
    );

    expect(day, today);
    expect(beamed, ['/calendar/plan/2026-11-01']);
    verify(() => service.send(day: today, text: 'Move the count')).called(1);
  });

  testWidgets('the project opener shows the project form titled with the '
      'words, and a form closed makes no project', (tester) async {
    // The form resolves categories through the locator.
    final cache = MockEntitiesCacheService();
    when(() => cache.getCategoryById(any())).thenReturn(null);
    await setUpTestGetIt(
      additionalSetup: () =>
          getIt.registerSingleton<EntitiesCacheService>(cache),
    );
    addTearDown(tearDownTestGetIt);
    var done = false;
    String? created;
    await tester.pumpWidget(
      makeTestableWidget(
        Consumer(
          builder: (context, ref, _) => Center(
            child: ElevatedButton(
              onPressed: () async {
                final create = ref.read(frontNewProjectProvider);
                created = await create(context, 'Rebuild the feeders');
                done = true;
              },
              child: const Text('new'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('new'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final form = find.byType(ProjectCreateForm);
    expect(form, findsOneWidget);
    expect(
      find.descendant(of: form, matching: find.text('Rebuild the feeders')),
      findsOne,
    );

    Navigator.of(tester.element(form)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(done, isTrue);
    expect(created, isNull);
  });
}
