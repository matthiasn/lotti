import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/documents/repository/opened_document.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';

import '../../../helpers/fallbacks.dart';
import '../ui/document_flow_bench.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late DocumentFlowBench bench;
  setUp(() => bench = DocumentFlowBench());

  Future<OpenedDocument> open() =>
      OpenedDocument.open(bench.repository, bench.document('letter')!);

  test('nothing changed writes nothing', () async {
    final opened = await open();
    expect(
      opened.isChangedBy(title: '${opened.title} ', markdown: opened.markdown),
      isFalse,
    );
    expect(
      await opened.save(title: opened.title, markdown: opened.markdown),
      TaskDocumentWriteStatus.written,
    );
    expect(bench.versions['letter'], hasLength(1));
  });

  test('a new title and a new text go into one version', () async {
    final opened = await open();
    expect(
      await opened.save(title: 'To the keeper', markdown: 'Warm again.'),
      TaskDocumentWriteStatus.written,
    );
    expect(bench.versions['letter'], hasLength(2));
    expect(bench.titles['letter'], 'To the keeper');
    expect(bench.versions['letter']!.last.data.markdown, 'Warm again.');
  });

  test('a new title alone keeps the text', () async {
    final opened = await open();
    await opened.save(title: 'To the keeper', markdown: opened.markdown);
    expect(bench.titles['letter'], 'To the keeper');
    expect(bench.versions['letter']!.last.data.markdown, opened.markdown);
  });

  test(
    'one just made is empty, and refuses once where a text has arrived in it '
    'meanwhile',
    () async {
      final opened = OpenedDocument.created(
        bench.repository,
        bench.document('letter')!,
      );
      expect(opened.markdown, isEmpty);
      expect(
        await opened.save(title: opened.title, markdown: 'Mine.'),
        TaskDocumentWriteStatus.stale,
      );
      expect(
        await opened.save(title: opened.title, markdown: 'Mine.'),
        TaskDocumentWriteStatus.written,
      );
    },
  );

  test('a document that moved on refuses once; saving again keeps the text, '
      'over the newer version', () async {
    final opened = await open();
    bench.write('letter', 'From another device.');

    expect(
      await opened.save(title: opened.title, markdown: 'Mine.'),
      TaskDocumentWriteStatus.stale,
    );
    expect(
      await opened.save(title: opened.title, markdown: 'Mine.'),
      TaskDocumentWriteStatus.written,
    );
    expect(
      bench.versions['letter']!.map((version) => version.data.markdown).skip(1),
      ['From another device.', 'Mine.'],
    );
  });
}
