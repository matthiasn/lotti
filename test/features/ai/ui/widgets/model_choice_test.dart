import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/ui/widgets/model_choice.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../widget_test_utils.dart';
import '../../test_utils.dart';

void main() {
  final cloud = AiTestDataFactory.createTestProvider(
    id: 'cloud',
    name: 'Mistral',
    type: InferenceProviderType.mistral,
  );
  final here = AiTestDataFactory.createTestProvider(
    id: 'here',
    name: 'Ollama',
    baseUrl: 'http://localhost:11434',
    type: InferenceProviderType.ollama,
  );
  AiConfigModel model(
    String id,
    String providerId, {
    List<Modality> writes = const [Modality.text],
  }) => AiConfigModel(
    id: id,
    name: id,
    providerModelId: id,
    inferenceProviderId: providerId,
    createdAt: DateTime(2026, 3, 15),
    inputModalities: const [Modality.text],
    outputModalities: writes,
    isReasoningModel: false,
  );

  Future<List<String>> show(
    WidgetTester tester,
    List<AiConfigModel> models, {
    String? selected,
    String? usual,
  }) async {
    final chosen = <String>[];
    final repository = MockAiConfigRepository();
    when(
      () => repository.watchConfigsByType(AiConfigType.model),
    ).thenAnswer((_) => Stream.value(models));
    when(
      () => repository.watchConfigsByType(AiConfigType.inferenceProvider),
    ).thenAnswer((_) => Stream.value([cloud, here]));
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        ModelChoiceList(
          selectedId: selected,
          usualId: usual,
          onChosen: chosen.add,
        ),
        overrides: [aiConfigRepositoryProvider.overrideWithValue(repository)],
      ),
    );
    await tester.pumpAndSettle();
    return chosen;
  }

  List<DesignSystemSelectionRow> rows(WidgetTester tester) => tester
      .widgetList<DesignSystemSelectionRow>(
        find.byType(DesignSystemSelectionRow),
      )
      .toList();

  testWidgets('models that run here come first; every one says where the '
      'words go, and the usual one leads its group', (tester) async {
    final chosen = await show(
      tester,
      [
        model('Alder', 'cloud'),
        model('Birch', 'cloud'),
        model('Cedar', 'here'),
        model('Painter', 'cloud', writes: const [Modality.image]),
        model('Orphan', 'gone'),
      ],
      selected: 'Cedar',
      usual: 'Birch',
    );

    expect(
      [for (final row in rows(tester)) (row.title, row.subtitle)],
      [
        ('Cedar', 'Runs on this device'),
        ('Birch', 'Sent to Mistral · your usual model'),
        ('Alder', 'Sent to Mistral'),
      ],
    );
    expect(rows(tester).first.selected, isTrue);
    expect(find.byKey(ModelChoiceKeys.search), findsNothing);

    await tester.tap(find.byKey(ModelChoiceKeys.model('Alder')));
    expect(chosen, ['Alder']);
  });

  testWidgets('a long list can be searched, by provider too', (tester) async {
    await show(tester, [
      for (var i = 0; i < 12; i++)
        model('Model $i', i.isEven ? 'cloud' : 'here'),
    ]);
    Future<void> search(String words) async {
      await tester.enterText(
        find.descendant(
          of: find.byKey(ModelChoiceKeys.search),
          matching: find.byType(EditableText),
        ),
        words,
      );
      await tester.pumpAndSettle();
    }

    await search('model 11');
    expect(rows(tester).map((row) => row.title), ['Model 11']);
    await search('mistral');
    expect(rows(tester), hasLength(6));
    await search('nothing like it');
    expect(rows(tester), isEmpty);
    expect(find.text('No matches'), findsOneWidget);
    expect(find.byKey(ModelChoiceKeys.search), findsOneWidget);
  });

  testWidgets('nothing to choose from says so', (tester) async {
    await show(tester, const []);
    expect(rows(tester), isEmpty);
    expect(find.byType(Text), findsOneWidget);
  });

  for (final (name, provider, text, icon) in [
    ('in the cloud', cloud, 'Birch · sent to Mistral', LottiIcons.cloud),
    (
      'on this device',
      here,
      'Birch · runs on this device',
      LottiIcons.phone,
    ),
  ]) {
    testWidgets('the line names the model and says it runs $name', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          ModelChoiceLine(
            model: model('Birch', provider.id),
            provider: provider,
            onTap: () => taps++,
          ),
        ),
      );
      expect(find.text(text), findsOneWidget);
      expect(find.byIcon(icon), findsOneWidget);
      await tester.tap(find.byKey(ModelChoiceKeys.line));
      expect(taps, 1);
    });
  }

  testWidgets('beside another model, the line says that this one answers', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        ModelChoiceLine(
          model: model('Birch', 'gone'),
          provider: null,
          isAnswerer: true,
          onTap: () {},
        ),
      ),
    );
    expect(find.text('Birch answers'), findsOneWidget);
  });

  testWidgets('without a model the line asks for one', (tester) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        ModelChoiceLine(model: null, provider: null, onTap: () {}),
      ),
    );
    expect(find.text('Choose a model'), findsOneWidget);
  });
}
