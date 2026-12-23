import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/documents/logic/document_passages.dart';

void main() {
  const rowed = DocumentPassage(
    text: 'We rowed out at six.',
    sourceIds: ['memo'],
  );
  const rain = DocumentPassage(text: 'It rained.');

  test('a sentence keeps its passage while it stands word for word', () {
    expect(
      passagesStillIn('First. We rowed out at six. It poured.', [rowed, rain]),
      [rowed],
    );
  });

  test('a text is cut into its sentences and the words between them, and '
      'nothing is lost', () {
    const text = 'Early! We rowed out at six. It rained. What a day.';
    final pieces = documentPieces(text, [rain, rowed]);

    expect(pieces, [
      (text: 'Early! ', passage: null),
      (text: 'We rowed out at six.', passage: rowed),
      (text: ' ', passage: null),
      (text: 'It rained.', passage: rain),
      (text: ' What a day.', passage: null),
    ]);
    expect(pieces.map((it) => it.text).join(), text);
  });

  test('a sentence that stands twice, or inside another, takes one place of '
      'its own', () {
    const again = DocumentPassage(text: 'It rained.', sourceIds: ['note']);
    const longer = DocumentPassage(text: 'It rained. Hard.');

    expect(
      documentPieces('It rained. It rained.', [rain, again]).map(
        (it) => it.passage,
      ),
      [rain, null, again],
    );
    expect(
      documentPieces('It rained. Hard. It rained.', [rain, longer]).map(
        (it) => it.passage,
      ),
      [longer, null, rain],
    );
    expect(
      documentPieces('Dry.', const [DocumentPassage(text: '')]),
      [(text: 'Dry.', passage: null)],
    );
  });

  test('only what neither an entry nor the user stands for is unsourced', () {
    expect(isUnsourced(rain), isTrue);
    expect(isUnsourced(rowed), isFalse);
    expect(isUnsourced(rain.copyWith(confirmed: true)), isFalse);
  });
}
