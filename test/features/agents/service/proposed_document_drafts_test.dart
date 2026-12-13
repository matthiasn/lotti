import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/agents/service/proposed_document_drafts.dart';

void main() {
  late SettingsDb settingsDb;
  late ProposedDocumentDrafts drafts;

  setUp(() {
    settingsDb = SettingsDb(inMemoryDatabase: true);
    drafts = ProposedDocumentDrafts(settingsDb: settingsDb);
  });
  tearDown(() => settingsDb.close());

  const draft = ProposedDocumentDraft(
    draftId: 'draft-1',
    markdown: 'Count the penguins twice.',
    summary: 'A recount.',
    skillId: 'skill-prompt-gen',
  );

  test('a saved draft reads back whole until it is cleared', () async {
    await drafts.save('set-1:0', draft);

    final read = await drafts.read('set-1:0');
    expect(read?.toJson(), draft.toJson());
    expect(await drafts.read('set-1:1'), isNull);

    await drafts.clear('set-1:0');
    expect(await drafts.read('set-1:0'), isNull);
  });

  test('a draft without a summary keeps none', () async {
    await drafts.save(
      'k',
      const ProposedDocumentDraft(draftId: 'd', markdown: 'M', skillId: 's'),
    );

    expect((await drafts.read('k'))?.summary, isNull);
  });

  test(
    'an interrupted call is remembered until the draft is cleared',
    () async {
      expect(await drafts.outcomeUnknown('set-1:0'), isFalse);

      await drafts.markOutcomeUnknown('set-1:0');
      expect(await drafts.outcomeUnknown('set-1:0'), isTrue);

      await drafts.clear('set-1:0');
      expect(await drafts.outcomeUnknown('set-1:0'), isFalse);
    },
  );

  test('a record this build cannot read is no draft', () async {
    await settingsDb.saveSettingsItem(
      '${ProposedDocumentDrafts.draftPrefix}bad-json',
      'not json',
    );
    await settingsDb.saveSettingsItem(
      '${ProposedDocumentDrafts.draftPrefix}bad-shape',
      '{"draftId": 1}',
    );

    expect(await drafts.read('bad-json'), isNull);
    expect(await drafts.read('bad-shape'), isNull);
  });
}
