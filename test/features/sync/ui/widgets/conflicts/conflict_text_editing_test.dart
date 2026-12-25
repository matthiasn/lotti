import 'dart:convert';

import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_tools.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_merge.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/conflict_text_editing.dart';

EntryText _rich(List<Map<String, Object?>> operations) =>
    entryTextFromQuillJson(jsonEncode(operations));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const bullet = {'list': 'bullet'};
  const checked = {'list': 'checked'};
  final texts = {
    'plain': const EntryText(plainText: 'Seal hatch one'),
    'empty': const EntryText(plainText: ''),
    'ending in empty lines': _rich([
      {'insert': 'Seal it\n\n\n'},
    ]),
    'a bulleted list': _rich([
      {'insert': 'Krill'},
      {'insert': '\n', 'attributes': bullet},
      {
        'insert': 'Squid',
        'attributes': {'bold': true},
      },
      {'insert': '\n', 'attributes': bullet},
    ]),
    'a checklist': _rich([
      {'insert': 'Weighed'},
      {'insert': '\n', 'attributes': checked},
    ]),
    'a heading': _rich([
      {'insert': 'Manifest'},
      {
        'insert': '\n',
        'attributes': {'header': 1},
      },
    ]),
    'a link at its end': _rich([
      {
        'insert': 'the manifest',
        'attributes': {'link': 'https://example.com'},
      },
      {'insert': '\n'},
    ]),
    'a divider at its end': _rich([
      {'insert': 'Before\n'},
      {
        'insert': {'divider': 'hr'},
      },
      {'insert': '\n'},
    ]),
  };

  for (final MapEntry(key: name, value: first) in texts.entries) {
    test('adding to $name gives what joining the two gives, and undo takes '
        'it back', () async {
      for (final MapEntry(key: added, value: second) in texts.entries) {
        final heard = <EntryText>[];
        final editor = ConflictTextEditor(text: first, onChanged: heard.add);
        addTearDown(editor.dispose);
        final before = editor.controller.document.toDelta();
        final joined = joinTextDocuments(
          textDocumentOf(first),
          textDocumentOf(second),
        );

        editor.add(second);
        await pumpEventQueue();

        final after = editor.controller.document.toDelta();
        expect(after, joined, reason: 'adding $added');
        // The caret is after the last word, ready for more.
        expect(
          editor.controller.selection.extentOffset,
          editor.controller.document.length - 1,
          reason: 'adding $added',
        );
        if (after != before) {
          expect(
            Delta.fromJson(jsonDecode(heard.last.quill!) as List<dynamic>),
            joined,
            reason: 'adding $added',
          );
          editor.controller.undo();
          expect(
            editor.controller.document.toDelta(),
            before,
            reason: 'undoing $added',
          );
        }
      }
    });
  }
}
