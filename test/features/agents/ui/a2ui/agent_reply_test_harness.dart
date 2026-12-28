import 'package:a2ui_flutter/a2ui_flutter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_catalog.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_reply_surfaces.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';

/// Pumps the replies of [surfaces] — by reply id — in the shared catalog, as
/// a chat does: one [AgentReplySurfaces] over them, each drawn in its
/// [AgentReplyScope], which draws the words as `words: <markdown>`, a made
/// task as `task: <id>` and a proposal as `proposal: <id>` when
/// [drawsTasks], and adds tapped quick replies to
/// [quickReplies]. A reply with no live surface is drawn as
/// `no surface: <id>`.
Future<void> pumpAgentReplies(
  WidgetTester tester,
  Map<String, AgentReplySurface> surfaces, {
  List<String>? quickReplies,
  bool canReply = true,
  bool showQuickReplies = true,
  bool drawsTasks = true,
}) async {
  await tester.pumpWidget(
    makeTestableWidgetNoScroll(
      Scaffold(
        body: AgentReplySurfaces(
          catalogs: [agentReplyCatalog],
          surfaces: surfaces,
          logger: MockDomainLogger(),
          onQuickReply: (text) => quickReplies?.add(text),
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final id in surfaces.keys)
                  switch (AgentReplySurfaces.surfaceOf(context, id)) {
                    null => Text('no surface: $id'),
                    final surface => AgentReplyScope(
                      surface: surface,
                      prose: (markdown) => Text('words: $markdown'),
                      canReply: canReply,
                      showQuickReplies: showQuickReplies,
                      madeTask: drawsTasks ? (id) => Text('task: $id') : null,
                      proposal: drawsTasks
                          ? (id) => Text('proposal: $id')
                          : null,
                      child: A2uiSurface(
                        key: ObjectKey(surface),
                        surface: surface,
                      ),
                    ),
                  },
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
