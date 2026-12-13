import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  test(
    'is unwired by default, so an app without the documents feature never '
    'offers the agent the document tools',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(taskDocumentSourceProvider), isNull);
    },
  );

  test(
    'has no document generator by default, so a proposed document cannot '
    'be written until the documents feature is wired',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(taskDocumentGeneratorProvider), isNull);
    },
  );

  test("offers the task's linked images as its document's images", () async {
    final journal = MockJournalRepository();
    final image = JournalImage(
      meta: Metadata(
        id: 'image-1',
        createdAt: DateTime(2026, 12, 13),
        updatedAt: DateTime(2026, 12, 13),
        dateFrom: DateTime(2026, 12, 13),
        dateTo: DateTime(2026, 12, 13),
      ),
      data: ImageData(
        imageId: 'image-1',
        imageFile: 'image-1.png',
        imageDirectory: '/images/',
        capturedAt: DateTime(2026, 12, 13),
      ),
    );
    when(
      () => journal.getLinkedImagesForTask('task-1'),
    ).thenAnswer((_) async => [image]);
    final container = ProviderContainer(
      overrides: [journalRepositoryProvider.overrideWithValue(journal)],
    );
    addTearDown(container.dispose);

    expect(
      await container.read(taskDocumentImagesProvider('task-1').future),
      [image],
    );
  });
}
