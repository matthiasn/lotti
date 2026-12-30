/// Deterministic design-review captures of the task chat while it works out
/// a document with the user: the agent asks, the user answers — at desktop
/// panel and phone widths, dark and light.
///
/// Opt in with `LOTTI_SCREENSHOT_DIR=<external-dir>`; the PNGs are staging
/// inputs for a pull request and are never committed:
///
/// ```sh
/// LOTTI_SCREENSHOT_DIR=/tmp/lotti-task-chat/after \
///   fvm flutter test \
///   test/features/agents/ui/query/query_chat_screenshots_test.dart
/// ```
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/query/query_chat_pane.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/settings/ui/widgets/config_flag_toggle_list.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../query/query_test_utils.dart';
import '../../test_data/entity_factories.dart';
import '../evolution/widgets/evolution_recorder_test_utils.dart';

const _subdir = 'query_chat';
const _scope = QueryScope(kind: QueryScopeKind.task, id: 'task');
const QueryChatKey _key = (agentId: 'agent', scope: _scope);

/// The chat as the panel beside a task shows it on a desktop window.
const _panelDevice = ScreenshotDevice('desktop_panel', Size(560, 900), 2);

AgentQueryChatEventEntity _event(
  String id,
  int minute,
  QueryChatEventData data,
) => AgentQueryChatEventEntity(
  id: id,
  agentId: 'agent',
  chatId: 'chat',
  data: data,
  createdAt: DateTime(2026, 12, 29, 9, minute),
  vectorClock: null,
);

/// The words the user and the agent exchange about one document.
final List<AgentQueryChatEventEntity> _events = [
  _event(
    'created',
    0,
    const QueryChatEventData.created(
      scope: _scope,
      title: 'Letter to the ice sponsors',
    ),
  ),
  _event(
    'q1',
    1,
    const QueryChatEventData.question(
      text:
          'Write the ice sponsors a letter about the new slide. Keep it '
          'short.',
    ),
  ),
  _event(
    'q1:answer',
    2,
    const QueryChatEventData.answer(
      questionId: 'q1',
      text:
          'Your recording says the opening moved to Friday, but the sponsors '
          'were told Wednesday. Should the letter mention the change?',
      coverage: QueryCoverage(),
      clarification: QueryClarification(
        options: ['Yes, in one sentence', 'No, leave it out'],
        forDocument: true,
      ),
    ),
  ),
  _event('read', 3, const QueryChatEventData.read(throughEventId: 'q1:answer')),
];

Future<void> _capture(
  WidgetTester tester,
  ScreenshotDevice device,
  Brightness brightness,
  String name,
  List<AgentQueryChatEventEntity> events,
) async {
  applyScreenshotDevice(tester, device);
  final bench = QueryTestBench();
  final task = testTask.copyWith(
    meta: testTask.meta.copyWith(
      id: 'task',
      categoryId: categoryMindfulness.id,
    ),
    data: testTask.data.copyWith(title: 'Open the new ice slide'),
  );
  final category = categoryMindfulness.copyWith(name: 'Penguin Parade');
  final access = QueryAccessSnapshot(
    showPrivate: false,
    categories: <String, CategoryDefinition>{category.id: category},
    entries: <String, JournalEntity>{'task': task},
  );
  final store = MockQueryChatStore();
  await tester.pumpWidget(
    RepaintBoundary(
      key: screenshotBoundaryKey,
      child: makeTestableWidgetNoScroll(
        QueryChatPane(
          scope: _scope,
          companion: !device.isPhone,
          onClose: () {},
          entryViewBuilder: (_) => const SizedBox.shrink(),
        ),
        theme: brightness == Brightness.dark
            ? DesignSystemTheme.dark()
            : DesignSystemTheme.light(),
        mediaQueryData: MediaQueryData(size: device.size),
        overrides: [
          queryChatEnabledProvider.overrideWithValue(true),
          queryChatTargetProvider(_scope).overrideWith(
            (ref) async => QueryChatTarget(
              scope: _scope,
              label: task.data.title,
              agent: makeTestIdentity(
                id: 'agent',
                agentId: 'agent',
                displayName: 'Task Laura',
              ),
              categoryId: category.id,
              categoryLabel: category.name,
            ),
          ),
          aiConfigRepositoryProvider.overrideWithValue(
            MockAiConfigRepository(),
          ),
          queryChatStoreProvider.overrideWithValue(store),
          querySourceAccessProvider.overrideWithValue(bench.crawler.access),
          queryChatDataProvider(_key).overrideWith(
            (ref) => Stream.value(
              QueryChatData(
                projection: QueryChatProjection(events),
                access: access,
              ),
            ),
          ),
          configFlagProvider(
            'private',
          ).overrideWith((ref) => Stream.value(false)),
          chatRecorderControllerProvider.overrideWith(
            TranscriptEmittingController.new,
          ),
        ],
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await captureScreenshot(
    tester,
    '${device.name}_chat_${name}_${brightness.name}',
    subdir: _subdir,
  );
}

/// The switch of the chat, as Settings lists it on a fresh install.
Future<void> _captureSwitch(
  WidgetTester tester,
  ScreenshotDevice device,
  Brightness brightness,
) async {
  final row = ScreenshotDevice(device.name, Size(device.size.width, 140), 2);
  applyScreenshotDevice(tester, row);
  await tester.pumpWidget(
    RepaintBoundary(
      key: screenshotBoundaryKey,
      child: makeTestableWidgetNoScroll(
        const Scaffold(
          body: Center(
            child: ConfigFlagToggleList(
              flags: [
                ConfigFlag(
                  name: enableQueryChatFlag,
                  description: '',
                  status: true,
                ),
              ],
            ),
          ),
        ),
        theme: brightness == Brightness.dark
            ? DesignSystemTheme.dark()
            : DesignSystemTheme.light(),
        mediaQueryData: MediaQueryData(size: row.size),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await captureScreenshot(
    tester,
    '${device.name}_chat_switch_${brightness.name}',
    subdir: _subdir,
  );
}

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'task chat screenshot harness (opt-in)',
      () {},
      skip:
          'Design-review screenshots are opt-in: run with '
          'LOTTI_SCREENSHOT_DIR=<dir> (or LOTTI_CAPTURE_SCREENSHOTS=true).',
    );
    return;
  }

  setUpAll(loadScreenshotFonts);
  setUp(setUpTestGetIt);
  tearDown(tearDownTestGetIt);

  for (final device in [_panelDevice, proDevice]) {
    for (final brightness in [Brightness.dark, Brightness.light]) {
      for (final (name, events) in [
        ('question', _events),
        ('empty', const <AgentQueryChatEventEntity>[]),
      ]) {
        testWidgets('${device.name} chat $name ${brightness.name}', (
          tester,
        ) async {
          await _capture(tester, device, brightness, name, events);
        });
      }
      testWidgets('${device.name} settings row ${brightness.name}', (
        tester,
      ) async {
        await _captureSwitch(tester, device, brightness);
      });
    }
  }
}
