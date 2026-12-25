import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/time_tunnel/service/month_biographer.dart';
import 'package:lotti/features/time_tunnel/state/month_biographer_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks/mocks.dart';
import '../../test_data/test_data.dart';

class MockMonthBiographer extends Mock implements MonthBiographer;

/// The month of the biographer's tests.
final biographerMonth = DateTime(2026, 11);

/// A chapter that reads [text]. With [confirmed] its closing names the version
/// of that number; it shows the second.
MonthChapter penguinChapter(String text, {int? confirmed}) {
  final version = TaskDocumentVersionEntry(
    meta: testTextEntry.meta.copyWith(id: 'version-2'),
    data: TaskDocumentVersionData(
      documentId: 'chapter',
      number: 2,
      markdown: text,
      author: TaskDocumentAuthor.agent,
    ),
  );
  return (
    document: TaskDocumentEntry(
      meta: testTextEntry.meta.copyWith(id: 'chapter'),
      data: TaskDocumentData(
        title: 'November 2026',
        current: TaskDocumentVersionRef(
          id: 'version-2',
          number: 2,
          createdAt: DateTime(2026, 12, 2, 20),
        ),
        closings: [
          if (confirmed != null)
            TaskDocumentClosing(
              versionId: 'version-$confirmed',
              title: 'November 2026',
              closedAt: DateTime(2026, 12, 3, 12).toUtc(),
            ),
        ],
      ),
    ),
    version: version,
  );
}

AgentChatMessage biographerTurn(
  String id,
  String text, {
  bool byUser = false,
  List<String> chapters = const [],
  List<String> replies = const [],
}) => AgentChatMessage(
  id: id,
  role: byUser ? AgentChatRole.user : AgentChatRole.agent,
  text: text,
  createdAt: DateTime(2026, 12, 2, 20),
  surface: byUser
      ? null
      : AgentReplySurface.compose(
          surfaceId: id,
          text: text,
          proposalIds: chapters,
          quickReplies: replies,
        ),
);

/// What the chapter and its conversation read.
List<Override> biographerOverrides({
  required MonthBiographer biographer,
  required TaskDocumentRepository documents,
  MonthChapter? Function()? chapter,
  List<AgentChatMessage> chat = const [],
}) => [
  monthBiographerProvider.overrideWithValue(biographer),
  taskDocumentRepositoryProvider.overrideWithValue(documents),
  monthChapterProvider.overrideWith((ref, month) async => chapter?.call()),
  agentChatProjectionProvider.overrideWith((ref, id) async => chat),
  taskDocumentsProvider(
    tunnelMonthNotesId(biographerMonth),
  ).overrideWithValue(const []),
  settingsDefaultDictationTargetProvider.overrideWithValue(
    // Nobody speaks in these tests.
    () => throw UnimplementedError('dictation target'),
  ),
  domainLoggerProvider.overrideWithValue(MockDomainLogger()),
];
