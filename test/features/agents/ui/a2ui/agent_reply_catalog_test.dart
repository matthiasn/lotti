import 'package:a2ui_core/a2ui_core.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_quick_reply_button.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_catalog.dart';
import 'package:material_ui/material_ui.dart';

import 'agent_reply_test_harness.dart';

void main() {
  AgentReplySurface reply({
    List<String> made = const [],
    List<String> options = const [],
  }) => AgentReplySurface.compose(
    surfaceId: 'r1',
    text: 'Filed it.',
    madeTaskIds: made,
    quickReplies: options,
  );

  testWidgets('draws the words, then each task the turn made through the '
      "chat's own card, in order", (tester) async {
    await pumpAgentReplies(tester, {
      'r1': reply(made: ['t-1', 't-2']),
    });

    expect(find.text('words: Filed it.'), findsOneWidget);
    final shown = tester
        .widgetList<Text>(find.textContaining('task: '))
        .map((text) => text.data);
    expect(shown, ['task: t-1', 'task: t-2']);
    expect(
      tester.getTopLeft(find.text('words: Filed it.')).dy,
      lessThan(tester.getTopLeft(find.text('task: t-1')).dy),
    );
  });

  testWidgets('draws each change the turn proposed through the chat, '
      'after the words', (tester) async {
    await pumpAgentReplies(tester, {
      'r1': AgentReplySurface.compose(
        surfaceId: 'r1',
        text: 'Filed it.',
        proposalIds: const ['cs-1', 'cs-2'],
      ),
    });

    expect(find.text('proposal: cs-1'), findsOneWidget);
    expect(find.text('proposal: cs-2'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('words: Filed it.')).dy,
      lessThan(tester.getTopLeft(find.text('proposal: cs-1')).dy),
    );
  });

  testWidgets('a chat that draws no made tasks shows none', (tester) async {
    await pumpAgentReplies(tester, {
      'r1': reply(made: ['t-1']),
    }, drawsTasks: false);

    expect(find.text('words: Filed it.'), findsOneWidget);
    expect(find.textContaining('task: '), findsNothing);
  });

  testWidgets('a tapped quick reply comes back as its words', (tester) async {
    final sent = <String>[];
    await pumpAgentReplies(tester, {
      'r1': reply(options: ['Keep it', 'Move it to Work']),
    }, quickReplies: sent);

    await tester.tap(find.byKey(const ValueKey('agent-quick-reply-Keep it')));
    await tester.pump();

    expect(sent, ['Keep it']);
  });

  testWidgets('quick replies stack full width in the order offered, the first '
      'as the suggestion', (tester) async {
    await pumpAgentReplies(tester, {
      'r1': reply(options: ['Keep it', 'Move it to Work']),
    });

    final keep = tester.getRect(
      find.byKey(const ValueKey('agent-quick-reply-Keep it')),
    );
    final move = tester.getRect(
      find.byKey(const ValueKey('agent-quick-reply-Move it to Work')),
    );
    expect(keep.width, move.width);
    expect(keep.left, move.left);
    expect(keep.bottom, lessThan(move.top));
    final buttons = tester
        .widgetList<AgentQuickReplyButton>(find.byType(AgentQuickReplyButton))
        .map((b) => b.suggested);
    expect(buttons, [true, false]);
  });

  testWidgets('a quick reply cannot be tapped while the chat says no', (
    tester,
  ) async {
    final sent = <String>[];
    await pumpAgentReplies(
      tester,
      {
        'r1': reply(options: ['Keep it']),
      },
      quickReplies: sent,
      canReply: false,
    );

    await tester.tap(find.byKey(const ValueKey('agent-quick-reply-Keep it')));
    await tester.pump();

    expect(sent, isEmpty);
  });

  testWidgets('a reply whose quick replies are left out is as short as one '
      'that offered none', (tester) async {
    Future<double> bottomOf(List<String> options) async {
      await pumpAgentReplies(tester, {
        'r1': reply(made: ['t-1'], options: options),
      }, showQuickReplies: false);
      expect(find.byType(AgentQuickReplyButton), findsNothing);
      return tester.getBottomLeft(find.byType(AgentReplyScope)).dy;
    }

    final bare = await bottomOf(const []);
    await tester.pumpWidget(const SizedBox());
    expect(await bottomOf(['Keep it', 'Move it to Work']), bare);
  });

  test('the scope tells its dependents only when what it does changes', () {
    final processor = MessageProcessor<ComponentImplementation>(
      catalogs: [agentReplyCatalog],
    );
    addTearDown(processor.dispose);
    SurfaceModel<ComponentImplementation> surface(String id) {
      processor.processMessages([
        AgentReplySurface.compose(surfaceId: id, text: 'x').message,
      ]);
      return processor.model.getSurface(id)!;
    }

    final surfaceA = surface('a');
    final surfaceB = surface('b');
    Widget prose(String markdown) => Text(markdown);
    Widget card(String id) => Text(id);
    AgentReplyScope scope({
      SurfaceModel<ComponentImplementation>? on,
      Widget Function(String)? words,
      bool canReply = true,
      bool showQuickReplies = true,
      Widget Function(String)? madeTask,
    }) => AgentReplyScope(
      surface: on ?? surfaceA,
      prose: words ?? prose,
      canReply: canReply,
      showQuickReplies: showQuickReplies,
      madeTask: madeTask ?? card,
      child: const SizedBox.shrink(),
    );

    final base = scope();
    expect(
      base.updateShouldNotify(
        AgentReplyScope(
          surface: surfaceA,
          prose: prose,
          madeTask: card,
          proposal: Text.new,
          child: const SizedBox.shrink(),
        ),
      ),
      isTrue,
    );
    expect(base.updateShouldNotify(scope()), isFalse);
    expect(base.updateShouldNotify(scope(on: surfaceB)), isTrue);
    expect(base.updateShouldNotify(scope(words: Text.new)), isTrue);
    expect(base.updateShouldNotify(scope(canReply: false)), isTrue);
    expect(base.updateShouldNotify(scope(showQuickReplies: false)), isTrue);
    expect(base.updateShouldNotify(scope(madeTask: Text.new)), isTrue);
  });
}
