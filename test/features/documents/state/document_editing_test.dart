import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/documents/logic/document_lines.dart';
import 'package:lotti/features/documents/state/document_editing.dart';

void main() {
  const document = (taskId: 'task-1', documentId: 'letter');

  test('one document is typed in at a time, until it is closed', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final editing = container.read(documentEditingProvider.notifier)
      ..open(document, line: const DocumentLine('A line'));
    final first = container.read(documentEditingProvider)!;
    expect(first, (
      document: document,
      isNew: false,
      line: const DocumentLine('A line'),
      session: 1,
    ));
    expect(editing.isOn(first), isTrue);

    editing.open((taskId: 'task-1', documentId: 'note'), isNew: true);
    expect(editing.isOn(first), isFalse);
    editing.open(document, line: const DocumentLine('A line'));
    expect(editing.isOn(first), isFalse, reason: 'opened again since');
    editing.close();
    expect(container.read(documentEditingProvider), isNull);
  });

  test('a shown change belongs to its document', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final shown = container.read(documentChangeShownProvider.notifier)
      ..show((taskId: 'task-1', documentId: 'letter', versionId: 'letter-2'));
    expect(shown.isOf('letter'), isTrue);
    expect(shown.isOf('note'), isFalse);
    shown.clear();
    expect(container.read(documentChangeShownProvider), isNull);
  });

  test('a page taken down after the app is gone changes nothing', () {
    final container = ProviderContainer();
    final editing = container.read(documentEditingProvider.notifier);
    final shown = container.read(documentChangeShownProvider.notifier);
    container.dispose();
    editing.close();
    shown.clear();
    expect(shown.isOf('letter'), isFalse);
  });
}
