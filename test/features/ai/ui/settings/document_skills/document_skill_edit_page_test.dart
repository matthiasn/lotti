import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_edit_page.dart';
import 'package:lotti/features/ai/ui/settings/widgets/config_error_state.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fallbacks.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../widget_test_utils.dart';
import '../../../test_utils.dart';

void main() {
  late MockDocumentSkillLibrary library;
  late MockAiConfigRepository repository;
  late StreamController<List<DocumentSkill>> skills;

  final meeting = findDocumentSkillDefault(documentSkillMeetingSummaryId)!;
  final shipped = DocumentSkill(skill: meeting, defaultSkill: meeting);
  final writer = AiConfig.model(
    id: 'm-writer',
    name: 'Writer Pro',
    providerModelId: 'writer-pro',
    inferenceProviderId: 'p1',
    createdAt: DateTime(2026, 12, 12),
    inputModalities: const [Modality.text],
    outputModalities: const [Modality.text],
    isReasoningModel: true,
  );

  setUpAll(registerAllFallbackValues);

  setUp(() {
    library = MockDocumentSkillLibrary();
    repository = MockAiConfigRepository();
    skills = StreamController<List<DocumentSkill>>.broadcast();
    when(() => library.watch()).thenAnswer((_) => skills.stream);
    when(
      () => library.save(
        any(),
        name: any(named: 'name'),
        description: any(named: 'description'),
        instructions: any(named: 'instructions'),
        preferredModelId: any(named: 'preferredModelId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => library.create(
        name: any(named: 'name'),
        description: any(named: 'description'),
        instructions: any(named: 'instructions'),
        preferredModelId: any(named: 'preferredModelId'),
      ),
    ).thenAnswer((_) async => 'document-skill-new');
    when(
      () => repository.watchConfigsByType(AiConfigType.model),
    ).thenAnswer((_) => Stream.value([writer]));
    when(
      () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer(
      (_) => Stream.value([AiTestDataFactory.createTestProvider(id: 'p1')]),
    );
  });

  tearDown(() => skills.close());

  Future<void> pumpPage(WidgetTester tester, {String? skillId}) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        DocumentSkillEditPage(skillId: skillId),
        overrides: [
          documentSkillLibraryProvider.overrideWithValue(library),
          aiConfigRepositoryProvider.overrideWithValue(repository),
        ],
      ),
    );
    await tester.pump();
  }

  Finder saveButton({required bool enabled}) => find.byWidgetPredicate(
    (widget) =>
        widget is DesignSystemButton &&
        widget.leadingIcon == LottiIcons.save &&
        (widget.onPressed != null) == enabled,
  );

  String fieldText(WidgetTester tester, Key key) => tester
      .widget<TextField>(
        find.descendant(
          of: find.byKey(key),
          matching: find.byType(TextField),
          matchRoot: true,
        ),
      )
      .controller!
      .text;

  Future<void> type(WidgetTester tester, Key key, String text) async {
    await tester.enterText(
      find.descendant(
        of: find.byKey(key),
        matching: find.byType(TextField),
        matchRoot: true,
      ),
      text,
    );
    await tester.pump();
  }

  testWidgets(
    "a default opens in the reader's words, saves only once changed, and "
    'saves what was typed',
    (tester) async {
      await pumpPage(tester, skillId: documentSkillMeetingSummaryId);
      // First load: a spinner, not an empty form.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      skills.add([shipped]);
      await tester.pump();
      await tester.pump();

      expect(find.text('Edit writing skill'), findsOneWidget);
      expect(fieldText(tester, DocumentSkillEditKeys.name), 'Meeting summary');
      expect(
        fieldText(tester, DocumentSkillEditKeys.instructions),
        meeting.systemInstructions,
      );
      expect(saveButton(enabled: false), findsOneWidget);

      await type(tester, DocumentSkillEditKeys.name, ' Standup notes ');
      await type(tester, DocumentSkillEditKeys.when, 'After the standup');
      await tester.tap(saveButton(enabled: true));
      await tester.pumpAndSettle();

      verify(
        () => library.save(
          shipped,
          name: 'Standup notes',
          description: 'After the standup',
          instructions: meeting.systemInstructions,
          preferredModelId: null,
        ),
      ).called(1);
    },
  );

  testWidgets(
    'a library reload keeps the form and what was typed on screen',
    (tester) async {
      await pumpPage(tester, skillId: documentSkillMeetingSummaryId);
      skills.add([shipped]);
      await tester.pump();
      await tester.pump();
      await type(tester, DocumentSkillEditKeys.name, 'Half typed');

      // A sync lands while the user types.
      skills.add([shipped, DocumentSkill(skill: meeting.copyWith(id: 'x'))]);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(fieldText(tester, DocumentSkillEditKeys.name), 'Half typed');
    },
  );

  testWidgets(
    'a reload in flight keeps the form and its typing until fresh skills '
    'arrive',
    (tester) async {
      await pumpPage(tester, skillId: documentSkillMeetingSummaryId);
      skills.add([shipped]);
      await tester.pump();
      await tester.pump();
      await type(tester, DocumentSkillEditKeys.name, 'Half typed');

      // The library is reloaded, and the reload has not answered yet.
      final reload = StreamController<List<DocumentSkill>>();
      addTearDown(reload.close);
      when(() => library.watch()).thenAnswer((_) => reload.stream);
      ProviderScope.containerOf(
        tester.element(find.byType(DocumentSkillEditPage)),
      ).invalidate(documentSkillsProvider);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(fieldText(tester, DocumentSkillEditKeys.name), 'Half typed');

      reload.add([shipped]);
      await tester.pump();
      expect(fieldText(tester, DocumentSkillEditKeys.name), 'Half typed');
    },
  );

  testWidgets(
    'a first load that fails says so and retries, instead of spinning',
    (tester) async {
      await pumpPage(tester, skillId: documentSkillMeetingSummaryId);
      skills.addError(StateError('db locked'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(ConfigErrorState), findsOneWidget);

      when(
        () => library.watch(),
      ).thenAnswer((_) => Stream.value([shipped]));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();

      expect(fieldText(tester, DocumentSkillEditKeys.name), 'Meeting summary');
    },
  );

  testWidgets("the skill's own model is shown and kept on save", (
    tester,
  ) async {
    final assigned = DocumentSkill(
      skill: meeting.copyWith(
        id: documentSkillCustomizationId(meeting.id),
        preferredModelId: writer.id,
      ),
      defaultSkill: meeting,
    );
    await pumpPage(tester, skillId: documentSkillMeetingSummaryId);
    skills.add([assigned]);
    await tester.pump();
    await tester.pump();

    expect(find.text('Writer Pro'), findsOneWidget);

    await type(tester, DocumentSkillEditKeys.instructions, 'Be brief.');
    await tester.tap(saveButton(enabled: true));
    await tester.pumpAndSettle();

    verify(
      () => library.save(
        assigned,
        name: any(named: 'name'),
        description: any(named: 'description'),
        instructions: 'Be brief.',
        preferredModelId: writer.id,
      ),
    ).called(1);
  });

  testWidgets(
    "clearing the skill's model writes with the profile's model again",
    (tester) async {
      final assigned = DocumentSkill(
        skill: meeting.copyWith(
          id: documentSkillCustomizationId(meeting.id),
          preferredModelId: writer.id,
        ),
        defaultSkill: meeting,
      );
      await pumpPage(tester, skillId: documentSkillMeetingSummaryId);
      skills.add([assigned]);
      await tester.pump();
      await tester.pump();

      await tester.tap(find.byIcon(LottiIcons.close));
      await tester.pump();
      expect(find.text('Writer Pro'), findsNothing);

      await tester.tap(saveButton(enabled: true));
      await tester.pumpAndSettle();

      verify(
        () => library.save(
          assigned,
          name: any(named: 'name'),
          description: any(named: 'description'),
          instructions: any(named: 'instructions'),
          preferredModelId: null,
        ),
      ).called(1);
    },
  );

  for (final (label, leave) in <(String, Finder Function())>[
    ('Cancel', () => find.text('Cancel')),
    ('the back arrow', () => find.byIcon(LottiIcons.back)),
  ]) {
    testWidgets('$label leaves without saving', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DocumentSkillEditPage(),
                ),
              ),
              child: const Text('open'),
            ),
          ),
          overrides: [
            documentSkillLibraryProvider.overrideWithValue(library),
            aiConfigRepositoryProvider.overrideWithValue(repository),
          ],
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await type(tester, DocumentSkillEditKeys.name, 'Haiku');

      await tester.tap(leave());
      await tester.pumpAndSettle();

      expect(find.byType(DocumentSkillEditPage), findsNothing);
      verifyNever(
        () => library.create(
          name: any(named: 'name'),
          description: any(named: 'description'),
          instructions: any(named: 'instructions'),
          preferredModelId: any(named: 'preferredModelId'),
        ),
      );
    });
  }

  testWidgets('a new skill needs a name before it is created', (tester) async {
    await pumpPage(tester);

    expect(find.text('New writing skill'), findsOneWidget);
    await type(tester, DocumentSkillEditKeys.instructions, 'Write a haiku.');
    await tester.tap(saveButton(enabled: true));
    await tester.pump();

    expect(find.text('Give the skill a name.'), findsOneWidget);
    verifyNever(
      () => library.create(
        name: any(named: 'name'),
        description: any(named: 'description'),
        instructions: any(named: 'instructions'),
        preferredModelId: any(named: 'preferredModelId'),
      ),
    );

    await type(tester, DocumentSkillEditKeys.name, 'Haiku');
    expect(find.text('Give the skill a name.'), findsNothing);
    await tester.tap(saveButton(enabled: true));
    await tester.pumpAndSettle();

    verify(
      () => library.create(
        name: 'Haiku',
        description: '',
        instructions: 'Write a haiku.',
        preferredModelId: null,
      ),
    ).called(1);
  });

  testWidgets('a save that fails keeps the form and says so', (tester) async {
    when(
      () => library.create(
        name: any(named: 'name'),
        description: any(named: 'description'),
        instructions: any(named: 'instructions'),
        preferredModelId: any(named: 'preferredModelId'),
      ),
    ).thenThrow(StateError('store unavailable'));
    await pumpPage(tester);

    await type(tester, DocumentSkillEditKeys.name, 'Haiku');
    await tester.tap(saveButton(enabled: true));
    await tester.pumpAndSettle();

    expect(find.text('Error'), findsOneWidget);
    expect(fieldText(tester, DocumentSkillEditKeys.name), 'Haiku');
    // Not stuck saving: the user can try again.
    expect(saveButton(enabled: true), findsOneWidget);
  });

  testWidgets('a skill that no longer exists says so', (tester) async {
    await pumpPage(tester, skillId: 'document-skill-gone');
    skills.add([shipped]);
    await tester.pump();
    await tester.pump();

    expect(find.text('This writing skill no longer exists.'), findsOneWidget);
    expect(find.byKey(DocumentSkillEditKeys.name), findsNothing);
  });
}
