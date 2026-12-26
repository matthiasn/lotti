import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/sync/state/conflict_decision.dart';
import 'package:lotti/features/sync/state/conflict_resolution_service.dart';
import 'package:lotti/features/sync/ui/pages/conflicts/conflict_detail_shared.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';

import '../ui/widgets/conflicts/conflict_test_entities.dart';

const ConflictSide _here = ConflictSide.local;
const ConflictSide _there = ConflictSide.remote;

void main() {
  final earlier = DateTime(2024, 3, 15, 10);
  final later = DateTime(2024, 3, 15, 10, 5);

  JournalEntity version(
    String text, {
    required String host,
    DateTime? at,
    String? category,
    bool? starred,
    DateTime? deletedAt,
  }) => entryOf(
    text: text,
    categoryId: category,
    starred: starred,
    updatedAt: at ?? earlier,
    deletedAt: deletedAt,
    vectorClock: VectorClock({host: 1}),
  );

  ConflictDecision decide(JournalEntity local, JournalEntity remote) =>
      ConflictDecision.of(ConflictPair(local: local, remote: remote));

  group('the text', () {
    final mine = version('mine', host: 'a', at: later, category: 'c1');
    final theirs = version('theirs', host: 'b', category: 'c2');
    final start = decide(mine, theirs);
    String? textOf(ConflictDecision d) => d.merged.entryText?.plainText;

    test('can be both, the one shown first, and one again', () {
      final both = start.useBothTexts(useBoth: true);
      expect(textOf(both), 'mine\n\ntheirs\n');
      expect(
        textOf(
          start.pick(EntryField.body, _there).useBothTexts(useBoth: true),
        ),
        'theirs\n\nmine\n',
      );
      expect(textOf(both.useBothTexts(useBoth: false)), 'mine');
      expect(both.merged.meta.categoryId, 'c1');
    });

    test('that is both or edited counts for no device', () {
      expect(start.countFrom(_here), 2);
      for (final own in [
        start.useBothTexts(useBoth: true),
        start.edit(const EntryText(plainText: 'ours')),
      ]) {
        expect(own.countFrom(_here), 1);
        expect(own.countFrom(_there), 0);
      }
    });

    test('the user writes is the one shown, until they take a version or '
        'start from one', () {
      final edited = start.edit(const EntryText(plainText: 'ours'));
      expect(textOf(edited), 'ours');
      expect(textOf(edited.pick(EntryField.category, _there)), 'ours');
      for (final (undone, text) in [
        (edited.pick(EntryField.body, _here), 'mine'),
        (edited.pick(EntryField.body, _there), 'theirs'),
        (edited.startFrom(_there), 'theirs'),
      ]) {
        expect(textOf(undone), text);
        expect(undone.editedText, isNull);
      }
    });

    test('written to equal a version is that version', () {
      final edited = start.edit(const EntryText(plainText: 'ours'));
      final back = edited.edit(const EntryText(plainText: 'theirs\n'));

      expect(back.editedText, isNull);
      expect(back.sideOf(EntryField.body), _there);
      expect(back.merged.entryText, theirs.entryText);
      // The same words in bold are a text of their own.
      const bold = EntryText(plainText: 'theirs', markdown: '**theirs**');
      expect(edited.edit(bold).editedText, bold);
    });

    test('cannot be both when one is empty, or only the formatting '
        'differs', () {
      expect(start.canUseBothTexts, isTrue);
      expect(
        decide(mine, version('', host: 'b')).canUseBothTexts,
        isFalse,
      );
      expect(
        decide(
          mine,
          mine.copyWith(
            meta: theirs.meta,
            entryText: const EntryText(
              plainText: 'mine',
              markdown: '**mine**',
            ),
          ),
        ).canUseBothTexts,
        isFalse,
      );
    });
  });

  group('the version to start from', () {
    test('is the newest, on either side', () {
      final old = version('old', host: 'a');
      final fresh = version('new', host: 'b', at: later);

      expect(decide(old, fresh).start, _there);
      expect(decide(fresh, old).start, _here);
      expect(decide(old, fresh).merged.entryText?.plainText, 'new');
    });

    test('at the same moment is the same one on every device', () {
      final a = version('from a', host: 'a');
      final b = version('from b', host: 'b');

      final here = decide(a, b).merged.entryText?.plainText;
      final there = decide(b, a).merged.entryText?.plainText;
      expect(here, there);
    });
  });

  group('parts', () {
    final decision = decide(
      version('mine', host: 'a', at: later, category: 'c1', starred: true),
      version('theirs', host: 'b', category: 'c2'),
    );

    test('each is taken from the side picked for it, the others stay', () {
      final picked = decision.pick(EntryField.category, _there);

      expect(picked.merged.entryText?.plainText, 'mine');
      expect(picked.merged.meta.categoryId, 'c2');
      expect(picked.merged.meta.starred, isTrue);
      expect((picked.countFrom(_here), picked.countFrom(_there)), (2, 1));
    });

    test('starting from a version puts every part on it', () {
      final restarted = decision
          .pick(EntryField.category, _there)
          .see([EntryField.body])
          .startFrom(_there);

      expect(restarted.picks.values.toSet(), {_there});
      expect(restarted.merged.entryText?.plainText, 'theirs');
      expect(restarted.merged.meta.starred, isNot(isTrue));
      expect(restarted.countFrom(_here), 0);
      // What was on screen has been on screen.
      expect(restarted.seen, {EntryField.body});
    });

    test('every difference counts until it has been seen', () {
      expect(decision.unseen, [
        EntryField.body,
        EntryField.category,
        EntryField.starred,
      ]);
      final some = decision.see([EntryField.body, EntryField.starred]);
      expect(some.unseen, [EntryField.category]);
      expect(some.see([EntryField.category]).unseen, isEmpty);
    });

    test('details no part shows follow the version started from, and count '
        'as a difference', () {
      final entry = version('same', host: 'b') as JournalEntry;
      final moved = entry.copyWith(
        geolocation: null,
        meta: entry.meta.copyWith(timezone: 'Europe/Berlin'),
      );
      final details = decide(version('same', host: 'a', at: later), moved);

      expect(details.question, ConflictQuestion.parts);
      expect(details.picks, isEmpty);
      expect(details.unseen, [EntryField.other]);
      expect(details.startFrom(_there).merged.meta.timezone, 'Europe/Berlin');
      expect(details.merged.meta.timezone, isNull);
    });
  });

  group('the question', () {
    final live = version('live', host: 'a');
    final deleted = version('live', host: 'b', deletedAt: earlier);

    test('is the deletion when one side made it, whichever side', () {
      expect(decide(live, deleted).question, ConflictQuestion.deletion);
      expect(decide(live, deleted).liveSide, _here);
      expect(decide(deleted, live).question, ConflictQuestion.deletion);
      expect(decide(deleted, live).liveSide, _there);
      // The page's first line states it: there is nothing to scroll to.
      expect(decide(live, deleted).unseen, isEmpty);
    });

    test('is none when both say the same or both deleted it', () {
      expect(
        decide(live, version('live', host: 'b')).question,
        ConflictQuestion.none,
      );
      expect(
        decide(
          deleted,
          version('other', host: 'c', deletedAt: later),
        ).question,
        ConflictQuestion.none,
      );
    });

    test('is the type when the versions are of two types', () {
      final task = taskOf(vectorClock: const VectorClock({'b': 1}));
      final decision = decide(live, task);

      expect(decision.question, ConflictQuestion.type);
      expect(decision.unseen, [EntryField.other]);
      expect(decision.startFrom(_there).merged, isA<Task>());
      expect(decision.startFrom(_here).merged, isA<JournalEntry>());
    });
  });

  group('after a refused save', () {
    final shown = version('mine', host: 'a', at: later, category: 'c1');
    final other = version('theirs', host: 'b', category: 'c2');
    final decided = decide(
      shown,
      other,
    ).pick(EntryField.body, _there).see([EntryField.body, EntryField.category]);

    JournalEntity stored({
      String text = 'mine',
      String? category = 'c1',
      bool? starred,
      DateTime? deletedAt,
    }) => version(
      text,
      host: 'a2',
      at: later,
      category: category,
      starred: starred,
      deletedAt: deletedAt,
    );

    test('the picks stay, and only what moved has to be seen again', () {
      final next = decided.rebasedOn(stored(category: 'c3'));

      expect(next.pair.local.meta.categoryId, 'c3');
      expect(next.sideOf(EntryField.body), _there);
      expect(next.sideOf(EntryField.category), _here);
      expect(next.merged.meta.categoryId, 'c3');
      expect(next.unseen, [EntryField.category]);
      expect(next.moved!.single.field, EntryField.category);
      expect(next.moved!.single.remoteValue, 'c3');
    });

    test('a difference that is new follows the version started from, and '
        'has to be seen', () {
      final next = decided.rebasedOn(stored(starred: true));

      expect(next.sideOf(EntryField.starred), _here);
      expect(next.unseen, [EntryField.starred]);
    });

    test('a difference that is gone leaves the picks', () {
      final next = decided.rebasedOn(stored(text: 'theirs'));

      expect(next.picks.keys, [EntryField.category]);
      expect(next.unseen, isEmpty);
    });

    test('both texts stay both, with the stored one as it is now', () {
      final both = decided.useBothTexts(useBoth: true);
      final next = both.rebasedOn(stored(text: 'mine, longer'));

      expect(next.usesBothTexts, isTrue);
      expect(
        next.merged.entryText?.plainText,
        'theirs\n\nmine, longer\n',
      );
    });

    test('both texts end where the versions now say the same', () {
      final both = decided.useBothTexts(useBoth: true);

      expect(both.rebasedOn(stored(text: 'theirs')).usesBothTexts, isFalse);
      expect(
        both.rebasedOn(stored(deletedAt: later)).usesBothTexts,
        isFalse,
      );
    });

    test('what the user wrote stays, whatever became of the entry', () {
      final edited = decided.edit(const EntryText(plainText: 'ours'));

      for (final now in [
        stored(category: 'c3'),
        stored(text: 'theirs'),
        stored(deletedAt: later),
      ]) {
        final next = edited.rebasedOn(now);
        expect(next.editedText?.plainText, 'ours');
        expect(next.merged.entryText?.plainText, 'ours');
        expect(next.merged.isDeleted, isFalse);
      }
    });

    test('another question starts over', () {
      final next = decided.rebasedOn(stored(deletedAt: later));

      expect(next.question, ConflictQuestion.deletion);
      expect(next.seen, isEmpty);
      expect(next.merged.isDeleted, isFalse);
      final back = next.rebasedOn(stored(text: 'back again'));
      expect(back.question, ConflictQuestion.parts);
      expect(back.start, newestSide(back.pair));
      expect(back.picks.values.toSet(), {back.start});
    });
  });
}
