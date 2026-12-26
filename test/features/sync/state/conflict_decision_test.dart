import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/sync/state/conflict_decision.dart';
import 'package:lotti/features/sync/state/conflict_resolution_service.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';

import '../ui/widgets/conflicts/conflict_test_entities.dart';

/// The stored row and, of a conflict between two versions, the other.
const _here = 0;
const _there = 1;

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
      ConflictDecision.of(ConflictVersions(stored: local, open: [remote]));

  group('the text', () {
    final mine = version('mine', host: 'a', at: later, category: 'c1');
    final theirs = version('theirs', host: 'b', category: 'c2');
    final start = decide(mine, theirs);
    String? textOf(ConflictDecision d) => d.merged.entryText?.plainText;

    test('can be both, the one shown first, and one again', () {
      final both = start.useAllTexts(useAll: true);
      expect(textOf(both), 'mine\n\ntheirs\n');
      expect(
        textOf(
          start.pick(EntryField.body, _there).useAllTexts(useAll: true),
        ),
        'theirs\n\nmine\n',
      );
      expect(textOf(both.useAllTexts(useAll: false)), 'mine');
      expect(both.merged.meta.categoryId, 'c1');
    });

    test('that is both or edited counts for no device', () {
      expect(start.countFrom(_here), 2);
      for (final own in [
        start.useAllTexts(useAll: true),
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
      expect(start.textCount, 2);
      expect(
        decide(mine, version('', host: 'b')).textCount,
        lessThan(2),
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
        ).textCount,
        lessThan(2),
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
      expect(decide(live, deleted).candidates, [_here]);
      expect(decide(deleted, live).question, ConflictQuestion.deletion);
      expect(decide(deleted, live).candidates, [_there]);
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

  group('a long text', () {
    String text(List<String> passages) => passages.join('\n\n');
    final mine = version(
      text(['Ring', 'Weigh the squid today', 'End']),
      host: 'a',
      at: later,
      category: 'c1',
    );
    final theirs = version(
      text(['Ring', 'Weigh the squid now', 'Krill called', 'End']),
      host: 'b',
      category: 'c2',
    );
    final start = decide(mine, theirs);
    String? textOf(ConflictDecision d) => d.merged.entryText?.plainText.trim();

    test('takes one passage from the other version, and gives it back', () {
      final added = start.pickPassage(2, _there);

      expect(textOf(start), mine.entryText!.plainText);
      expect(textOf(added), 'Ring\nWeigh the squid today\nKrill called\nEnd');
      expect(added.merged.meta.categoryId, 'c1');
      expect(textOf(added.pickPassage(2, _here)), mine.entryText!.plainText);
    });

    test('with every passage of the other version is its text', () {
      final all = start.pickPassage(1, _there).pickPassage(2, _there);

      expect(all.merged.entryText, theirs.entryText);
    });

    test('counts every passage as a part of its device', () {
      final added = start.pickPassage(2, _there);

      expect((start.countFrom(_here), start.countFrom(_there)), (3, 0));
      expect((added.countFrom(_here), added.countFrom(_there)), (2, 1));
    });

    test('has been seen once every passage that differs has', () {
      expect(start.unseen, [EntryField.body, EntryField.category]);
      expect(start.unseenCount, 3);
      final one = start.seePassage(2);
      expect(one.unseenCount, 2);
      expect(one.unseenPassages, [1]);
      expect((one.isPassageSeen(1), one.isPassageSeen(2)), (false, true));

      final both = one.seePassage(1);
      expect(both.unseen, [EntryField.category]);
      expect(both.unseenCount, 1);
      // Whichever version it is compared with.
      expect(both.startFrom(_there).unseen, [EntryField.category]);
      expect(one.startFrom(_there).unseenCount, 3);
    });

    test('starts over from another version, and from an edited text', () {
      final added = start.pickPassage(2, _there);

      expect(
        textOf(added.startFrom(_there)),
        theirs.entryText!.plainText,
      );
      final edited = added.edit(const EntryText(plainText: 'My own'));
      expect(edited.passages, isNull);
      expect(edited.unseenCount, 2);
      final back = edited.pick(EntryField.body, _there);
      expect(textOf(back), theirs.entryText!.plainText);
      expect(back.passages, isNotNull);
      expect(back.countFrom(_there), 2);
      expect(
        textOf(edited.pick(EntryField.body, _here)),
        mine.entryText!.plainText,
      );
    });

    test('keeps the place of the text a passage is added to', () {
      final place = Geolocation(
        createdAt: earlier,
        latitude: 1,
        longitude: 2,
        geohashString: 's',
      );
      EntryText? moved(JournalEntity entity) =>
          entity.entryText?.copyWith(geolocation: place);
      final added = decide(
        mine.copyWith(entryText: moved(mine)),
        theirs,
      ).pickPassage(2, _there);

      expect(added.merged.entryText?.geolocation, place);
    });

    test('of three versions names the newest of two that say the same', () {
      final third = version(
        theirs.entryText!.plainText,
        host: 'c',
        at: DateTime(2024, 3, 15, 10, 2),
      );
      final decision = ConflictDecision.of(
        ConflictVersions(stored: mine, open: [theirs, third]),
      ).pickPassage(2, _there);

      // The category and one passage are from the start.
      expect(
        [for (var i = 0; i < 3; i++) decision.countFrom(i)],
        [2, 0, 1],
      );
    });

    test('given back is the one started from, down to its empty lines', () {
      final airy = version(
        '${text(['Ring', 'Squid today', 'End'])}\n\n',
        host: 'a',
      );
      final tight = version(
        'Ring\n\nSquid today\n\nEnd',
        host: 'c',
        at: later,
      );
      final other = version(
        text(['Ring', 'Squid today', 'Krill called', 'End']),
        host: 'b',
      );
      for (final from in [0, 1]) {
        final decision = ConflictDecision.of(
          ConflictVersions(stored: airy, open: [tight, other]),
        ).startFrom(from);
        final slot = decision.passages!.differing.single;

        expect(
          decision
              .pickPassage(slot, 2)
              .pickPassage(slot, 1 - from)
              .merged
              .entryText
              ?.plainText,
          [airy, tight][from].entryText!.plainText,
        );
      }
    });

    group('after a refused save', () {
      final decided = start.pickPassage(2, _there).see(EntryField.values);

      ConflictDecision rebased(List<String> stored) => decided.rebasedOn(
        ConflictVersions(
          stored: version(text(stored), host: 'a2', at: later),
          open: [theirs],
        ),
      );

      test('keeps the picks at the places that are still there', () {
        final next = rebased(['Ice', 'Ring', 'Weigh the squid today', 'End']);

        expect(
          textOf(next),
          'Ice\nRing\nWeigh the squid today\nKrill called\nEnd',
        );
        expect(next.unseen, contains(EntryField.body));
      });

      test('keeps the wording taken when the one not taken changed', () {
        final next = start
            .pickPassage(1, _there)
            .rebasedOn(
              ConflictVersions(
                stored: version(
                  text(['Ring', 'Weigh the squid soon', 'End']),
                  host: 'a2',
                  at: later,
                ),
                open: [theirs],
              ),
            );

        expect(textOf(next), 'Ring\nWeigh the squid now\nEnd');
        expect(next.unseen, contains(EntryField.body));
      });

      test('drops them where the text can only be taken whole', () {
        final next = rebased(['Something else']);

        expect(next.passages, isNull);
        expect(textOf(next), 'Something else');
      });
    });
  });

  group('after a refused save', () {
    final shown = version('mine', host: 'a', at: later, category: 'c1');
    final other = version('theirs', host: 'b', category: 'c2');
    final decided = decide(
      shown,
      other,
    ).pick(EntryField.body, _there).see([EntryField.body, EntryField.category]);

    ConflictVersions stored({
      String text = 'mine',
      String? category = 'c1',
      bool? starred,
      DateTime? deletedAt,
    }) => ConflictVersions(
      stored: version(
        text,
        host: 'a2',
        at: later,
        category: category,
        starred: starred,
        deletedAt: deletedAt,
      ),
      open: [other],
    );

    test('the picks stay, and only what moved has to be seen again', () {
      final next = decided.rebasedOn(stored(category: 'c3'));

      expect(next.versions.stored.meta.categoryId, 'c3');
      expect(next.sideOf(EntryField.body), _there);
      expect(next.sideOf(EntryField.category), _here);
      expect(next.merged.meta.categoryId, 'c3');
      expect(next.unseen, [EntryField.category]);
      expect(next.moved!.single.field, EntryField.category);
      expect(next.moved!.single.remoteValue, 'c3');
    });

    test('a pick stays with its value when the device it came from says '
        'something else now', () {
      ConflictVersions versions(JournalEntity theirs, {String third = 'c2'}) =>
          ConflictVersions(
            stored: version('mine', host: 'a', at: later, category: 'c1'),
            open: [
              theirs,
              version('mine', host: 'c', category: third),
            ],
          );
      final picked = ConflictDecision.of(
        versions(version('mine', host: 'b', category: 'c2')),
      ).startFrom(0).pick(EntryField.category, 1).see([EntryField.category]);
      final successor = entryOf(
        text: 'mine',
        categoryId: 'c1',
        updatedAt: later,
        vectorClock: const VectorClock({'b': 2}),
      );

      // Another version still says it.
      final still = picked.rebasedOn(versions(successor));
      expect(still.merged.meta.categoryId, 'c2');
      expect(still.unseen, isEmpty);

      // None does: what stands there instead was offered, but not chosen, and
      // has to be looked at.
      final gone =
          ConflictDecision.of(
                versions(
                  version('mine', host: 'b', category: 'c2'),
                  third: 'c3',
                ),
              )
              .startFrom(0)
              .pick(EntryField.category, 1)
              .see([EntryField.category])
              .rebasedOn(versions(successor, third: 'c3'));
      expect(gone.merged.meta.categoryId, 'c1');
      expect(gone.unseen, [EntryField.category]);
    });

    test('lists differ also where only a deleted version lists more', () {
      final list = entriesOfEveryType['Checklist']!.$1 as Checklist;
      Checklist of(List<String> items, String host, {DateTime? deletedAt}) =>
          list.copyWith(
            meta: list.meta.copyWith(
              vectorClock: VectorClock({host: 1}),
              deletedAt: deletedAt,
            ),
            data: list.data.copyWith(linkedChecklistItems: items),
          );
      final decision = ConflictDecision.of(
        ConflictVersions(
          stored: of(['x'], 'a'),
          open: [
            of(['x'], 'b'),
            of(['x', 'y'], 'c', deletedAt: later),
          ],
        ),
      );
      expect(decision.joinsLists, isTrue);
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
      final both = decided.useAllTexts(useAll: true);
      final next = both.rebasedOn(stored(text: 'mine, longer'));

      expect(next.usesAllTexts, isTrue);
      expect(
        next.merged.entryText?.plainText,
        'theirs\n\nmine, longer\n',
      );
    });

    test('both texts end where the versions now say the same', () {
      final both = decided.useAllTexts(useAll: true);

      expect(both.rebasedOn(stored(text: 'theirs')).usesAllTexts, isFalse);
      expect(
        both.rebasedOn(stored(deletedAt: later)).usesAllTexts,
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
      expect(next.unseen, isEmpty);
      expect(next.merged.isDeleted, isFalse);
      final back = next.rebasedOn(stored(text: 'back again'));
      expect(back.question, ConflictQuestion.parts);
      expect(back.start, newestVersion(back.versions, back.candidates));
      expect(back.picks.values.toSet(), {back.start});
    });
  });

  group('three versions', () {
    final a = version('one', host: 'a', at: later, category: 'c1');
    final b = version('two', host: 'b', category: 'c2', starred: true);
    final c = version('two', host: 'c', category: 'c3');
    ConflictDecision three(
      JournalEntity stored,
      JournalEntity second,
      JournalEntity third,
    ) => ConflictDecision.of(
      ConflictVersions(stored: stored, open: [second, third]),
    );
    final decision = three(a, b, c);

    test('offer each value once, with every version that has it', () {
      expect(decision.start, 0);
      expect(decision.values, {
        EntryField.body: [
          [0],
          [1, 2],
        ],
        EntryField.category: [
          [0],
          [1],
          [2],
        ],
        EntryField.starred: [
          [0, 2],
          [1],
        ],
      });
      expect(decision.otherValuesOf(EntryField.category), [
        [1],
        [2],
      ]);
      expect(
        decision
            .pick(EntryField.category, 2)
            .otherValuesOf(
              EntryField.category,
            ),
        [
          [0],
          [1],
        ],
      );
    });

    test('differ in a part any two of them differ in, though not from the '
        'one started from', () {
      final odd = version('one', host: 'c', category: 'c1');
      for (final versions in [
        [a, b, odd],
        [odd, a, b],
        [b, odd, a],
      ]) {
        final decision = three(versions[0], versions[1], versions[2]);
        expect(decision.differences, [
          EntryField.body,
          EntryField.category,
          EntryField.starred,
        ]);
      }
    });

    test('a value several share counts for the version started from, else '
        'the newest of them', () {
      expect(newestVersion(decision.versions, [1, 2]), 1);
      expect(decision.pick(EntryField.body, 2).sideOf(EntryField.body), 1);
      final started = decision.startFrom(1).pick(EntryField.body, 2);
      expect(started.sideOf(EntryField.body), 1);
      expect([for (var i = 0; i < 3; i++) started.countFrom(i)], [0, 3, 0]);
    });

    test('each part can come from another version', () {
      final merged = decision
          .pick(EntryField.category, 2)
          .pick(EntryField.starred, 1)
          .merged;
      expect(merged.entryText?.plainText, 'one');
      expect(merged.meta.categoryId, 'c3');
      expect(merged.meta.starred, isTrue);
    });

    test('keep every text once, the one picked first', () {
      expect(decision.textCount, 2);
      final texts = three(a, b, version('three', host: 'c'));
      expect(texts.textCount, 3);
      expect(
        texts
            .pick(EntryField.body, 2)
            .useAllTexts(useAll: true)
            .merged
            .entryText
            ?.plainText,
        'three\n\none\n\ntwo\n',
      );
      // An empty one is left out, and so are the same words in bold.
      expect(three(a, b, version('', host: 'c')).textCount, 2);
      final bold = version('two', host: 'c').copyWith(
        entryText: const EntryText(plainText: 'two', markdown: '**two**'),
      );
      expect(three(a, b, bold).values[EntryField.body], hasLength(3));
      expect(three(a, b, bold).textCount, 2);
    });

    test('ask first whether to keep an entry one of them deletes, then for '
        'the parts of the others', () {
      final gone = version('two', host: 'c', at: later, deletedAt: later);
      final asked = three(a, b, gone);
      expect(asked.question, ConflictQuestion.deletion);
      expect(asked.candidates, [0, 1]);
      expect(asked.deletions, [2]);
      expect(asked.unseen, isEmpty);
      expect(asked.keepingAsks, isTrue);

      final kept = asked.keepEntry();
      expect(kept.question, ConflictQuestion.parts);
      expect(kept.unseen, [
        EntryField.body,
        EntryField.category,
        EntryField.starred,
      ]);
      expect(kept.merged.isDeleted, isFalse);
      expect(
        kept.merged.meta.vectorClock,
        const VectorClock({'a': 1, 'b': 1, 'c': 1}),
      );

      // With one left, or two that agree, keeping it is all there is to say.
      expect(three(a, gone, gone).keepingAsks, isFalse);
      expect(
        three(a, version('one', host: 'b', category: 'c1'), gone).keepingAsks,
        isFalse,
      );
    });

    test('one of another type asks for the type', () {
      final task = taskOf(vectorClock: const VectorClock({'c': 1}));
      expect(three(a, b, task).question, ConflictQuestion.type);
      expect(three(task, a, b).question, ConflictQuestion.type);
    });

    test('one that comes in keeps the picks, and what it says is to be '
        'seen', () {
      final two = decide(a, b).pick(EntryField.category, _there).see([
        EntryField.body,
        EntryField.category,
        EntryField.starred,
      ]);
      // Not in the order they were in: a version is found by its clock.
      final next = two.rebasedOn(ConflictVersions(stored: a, open: [c, b]));

      expect(next.arrived, [1]);
      expect(next.moved, isEmpty);
      expect(next.sideOf(EntryField.category), 2);
      expect(next.merged.meta.categoryId, 'c2');
      // Its text and its star were there already.
      expect(next.unseen, [EntryField.category]);
    });

    test('a deletion that comes in asks, and then the picks are there '
        'again', () {
      final gone = version('two', host: 'c', at: later, deletedAt: later);
      final next = decide(a, b)
          .pick(EntryField.category, _there)
          .rebasedOn(ConflictVersions(stored: a, open: [gone, b]));

      expect(next.question, ConflictQuestion.deletion);
      expect(next.keepEntry().merged.meta.categoryId, 'c2');
      // Decided once, it is not asked again; another deletion is.
      final kept = next.keepEntry();
      expect(
        kept.rebasedOn(ConflictVersions(stored: b, open: [gone, a])).question,
        ConflictQuestion.parts,
      );
      final other = version('one', host: 'd', at: later, deletedAt: later);
      expect(
        kept
            .rebasedOn(ConflictVersions(stored: a, open: [other, gone, b]))
            .question,
        ConflictQuestion.deletion,
      );
      // Read again before it is answered, the picks are still there.
      expect(
        next
            .rebasedOn(ConflictVersions(stored: a, open: [other, gone, b]))
            .keepEntry()
            .merged
            .meta
            .categoryId,
        'c2',
      );
    });

    test('what was picked from one its device has edited since follows that '
        'edit', () {
      final edited = b.copyWith(
        meta: b.meta.copyWith(
          vectorClock: VectorClock({
            for (final MapEntry(:key, :value)
                in b.meta.vectorClock!.vclock.entries)
              key: value + 1,
          }),
        ),
      );
      final next = decision
          .pick(EntryField.category, 1)
          .rebasedOn(ConflictVersions(stored: a, open: [c, edited]));
      expect(next.sideOf(EntryField.category), 2);
      expect(next.merged.meta.categoryId, 'c2');
    });

    test('what was picked from one settled elsewhere follows the stored '
        'row', () {
      final settled = version('joined', host: 'x', category: 'c9');
      final next = decision
          .pick(EntryField.category, 1)
          .rebasedOn(ConflictVersions(stored: settled, open: [c]));
      expect(next.versions.all, [settled, c]);
      expect(next.sideOf(EntryField.category), 0);
      expect(next.merged.meta.categoryId, 'c9');
    });
  });
}
