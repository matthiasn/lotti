import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/model/skill_document_draft.dart';

void main() {
  test('sources are read back from their stored names, skipping a name '
      'this build does not know', () {
    expect(
      DocumentSource.fromNames([
        'pullRequests',
        'linkedTasks',
        'theWeather',
        null,
        3,
      ]),
      {DocumentSource.pullRequests, DocumentSource.linkedTasks},
    );
    expect(DocumentSource.fromNames(const []), isEmpty);
  });
}
