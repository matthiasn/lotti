import 'dart:convert';

import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:glados/glados.dart' hide group, test;
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/features/sync/state/conflict_passages.dart';
import 'package:lotti/features/sync/ui/widgets/conflicts/entry_field_diff.dart';

typedef _Op = Map<String, dynamic>;

_Op _line([Map<String, dynamic>? format]) => {
  'insert': '\n',
  'attributes': ?format,
};

List<_Op> _paragraph(String text) => [
  {'insert': '$text\n'},
];

List<_Op> _item(String text, {String list = 'bullet', int? indent}) => [
  if (text.isNotEmpty) {'insert': text},
  _line({'list': list, 'indent': ?indent}),
];

EntryText _document(List<List<_Op>> parts) {
  final ops = parts.expand((part) => part).toList();
  return EntryText(
    plainText: [
      for (final op in ops)
        if (op['insert'] case final String text) text,
    ].join(),
    quill: jsonEncode(ops),
  );
}

EntryText _plain(List<String> paragraphs) =>
    EntryText(plainText: paragraphs.join('\n\n'));

/// What the property tests build texts from: some of it alike, some of it the
/// same words in another format, and empty lines.
final _parts = <List<_Op>>[
  _paragraph('The squid keeps for five days'),
  _paragraph('The squid keeps for six days'),
  [
    {'insert': 'The squid '},
    {
      'insert': 'keeps',
      'attributes': {'bold': true},
    },
    {'insert': ' for five days\n'},
  ],
  _item('Weigh the krill'),
  _item('Weigh the krill', list: 'ordered'),
  _item('Weigh the herring', list: 'ordered', indent: 1),
  [
    {'insert': 'Cold ring'},
    _line({'header': 2}),
  ],
  [
    {
      'insert': {'divider': 'hr'},
    },
    _line(),
  ],
  [_line()],
];

/// Every line of [text] that is not empty, with its format.
List<String> _linesOf(EntryText text) => [
  for (final passage in splitPassages(text)) entryTextKey(passage.entryText),
];

List<String?> _textsAt(TextPassages passages, int version) => [
  for (final slot in passages.slots) slot.valueOf(version).passage?.text,
];

void main() {
  group('a text', () {
    test('is cut into paragraphs and list items, without its empty lines', () {
      final text = _document([
        [_line()],
        _paragraph('One'),
        [_line(), _line()],
        _item('Two'),
        _item(''),
        _paragraph('Three'),
      ]);

      expect(
        [for (final passage in splitPassages(text)) passage.text],
        ['One', 'Two', '', 'Three'],
      );
    });

    test('without an editor document is cut as its page draws it', () {
      const text = EntryText(plainText: '# Ring\n\n- **Two** crates\n\nDone');

      final passages = splitPassages(text);

      expect(
        [for (final p in passages) p.text],
        ['Ring', 'Two crates', 'Done'],
      );
      expect(passages[1].entryText.quill, contains('"bold":true'));
      expect(passages[1].entryText.quill, contains('"list":"bullet"'));
    });

    test('keeps lines of code that follow each other together', () {
      List<_Op> code(String text) => [
        {'insert': text},
        _line({'code-block': true}),
      ];
      final text = _document([
        code('let krill = 1'),
        code('feed(krill)'),
        _paragraph('And'),
        code('rest()'),
      ]);

      expect(
        [for (final passage in splitPassages(text)) passage.text],
        ['let krill = 1\nfeed(krill)', 'And', 'rest()'],
      );
    });

    test('that does not end its last line loses nothing', () {
      final text = _document([
        _paragraph('One'),
        [
          {'insert': 'Two'},
        ],
      ]);

      expect(splitPassages(text).last.text, 'Two');
    });
  });

  group('of any versions', () {
    final version = any.listWithLengthInRange(0, 9, any.intInRange(0, 9));

    TextPassages? compare(List<List<int>> versions) => TextPassages.of(
      {
        for (final (i, parts) in versions.indexed)
          i: _document([for (final part in parts) _parts[part]]),
      },
      start: 0,
    );

    Glados3(version, version, version, ExploreConfig(numRuns: 400)).test(
      'the passages of each stand in its slots, once and in order, and all '
      'from one version is its text',
      (a, b, c) {
        final passages = compare([a, b, c]);
        if (passages == null) return;
        for (final (i, parts) in [a, b, c].indexed) {
          final own = _document([for (final part in parts) _parts[part]]);
          expect(
            [
              for (final slot in passages.slots)
                if (slot.valueOf(i).passage case final passage?)
                  entryTextKey(passage.entryText),
            ],
            _linesOf(own),
          );
          expect(sameEntryText(passages.textOf((_) => i), own), isTrue);
        }
        for (final slot in passages.slots) {
          expect(
            slot.values.expand((value) => value.versions).toList()..sort(),
            [0, 1, 2],
          );
        }
      },
      tags: 'glados',
    );

    Glados3(version, version, any.int, ExploreConfig(numRuns: 400)).test(
      'a text of picks has every passage picked, with its format, and the '
      'page draws the same',
      (a, b, picks) {
        final passages = compare([a, b]);
        if (passages == null) return;
        int versionAt(int slot) => (picks >> (slot % 30)) & 1;
        final picked = [
          for (final (i, slot) in passages.slots.indexed)
            if (slot.valueOf(versionAt(i)).passage case final passage?)
              entryTextKey(passage.entryText),
        ];

        expect(_linesOf(passages.textOf(versionAt)), picked);
        expect(
          [
            for (final stretch in passages.stretchesOf(versionAt))
              if (stretch.text case final text?) ..._linesOf(text),
          ],
          picked,
        );
      },
      tags: 'glados',
    );
  });

  group('a passage only one version has', () {
    const shared = ['Walked the ring', 'Squid keeps', 'Rehearsal at eleven'];
    for (final (place, at) in const [
      ('at the start', 0),
      ('in the middle', 1),
      ('at the end', 3),
    ]) {
      test('$place is offered there, and can be added', () {
        final longer = [...shared]..insert(at, 'Krill supplier called');
        final passages = TextPassages.of(
          {0: _plain(shared), 1: _plain(longer)},
          start: 0,
        )!;

        expect(passages.differing, [at]);
        expect(passages.slots[at].valueOf(0).passage, isNull);
        expect(
          passages.slots[at].valueOf(1).passage?.text,
          'Krill supplier called',
        );
        expect(passages.isElsewhere(passages.slots[at].valueOf(1)), isFalse);
        expect(
          passages.textOf((slot) => slot == at ? 1 : 0),
          _plain(longer),
        );
      });
    }
  });

  test('a changed passage is one place with two wordings, a different one '
      'at the same place is two', () {
    TextPassages compare(String mine, String theirs) => TextPassages.of(
      {
        0: _plain(['Ring', mine, 'End']),
        1: _plain(['Ring', theirs, 'End']),
      },
      start: 0,
    )!;

    final changed = compare('Weigh the squid today', 'Weigh the squid now');
    expect(changed.differing, [1]);
    expect(_textsAt(changed, 1), ['Ring', 'Weigh the squid now', 'End']);

    // One word of both is not enough.
    final different = compare('Weigh the squid', 'Call the Admiral');
    expect(different.differing, [1, 2]);
    expect(_textsAt(different, 0), ['Ring', 'Weigh the squid', null, 'End']);
    expect(_textsAt(different, 1), [
      'Ring',
      null,
      'Call the Admiral',
      'End',
    ]);
  });

  test('the passages that are most alike are the ones that belong together, '
      'in order', () {
    final passages = TextPassages.of(
      {
        0: _plain(['Ring', 'Count the red crates', 'Count the blue crates']),
        1: _plain(['Ring', 'Count the blue crates twice']),
      },
      start: 0,
    )!;

    expect(_textsAt(passages, 1), [
      'Ring',
      null,
      'Count the blue crates twice',
    ]);
  });

  test('two passages that changed places are said to be in both versions', () {
    final passages = TextPassages.of(
      {
        0: _plain(['Ring', 'Squid keeps', 'Krill called', 'End']),
        1: _plain(['Ring', 'Krill called', 'Squid keeps', 'End']),
      },
      start: 0,
    )!;

    expect(passages.differing, hasLength(2));
    for (final slot in passages.differing) {
      final value = passages.slots[slot].values.firstWhere(
        (value) => value.passage != null,
      );
      expect(passages.isElsewhere(value), isTrue);
    }
  });

  test('the same passage twice against once is one more', () {
    final passages = TextPassages.of(
      {
        0: _plain(['Ring', 'Count again', 'End']),
        1: _plain(['Ring', 'Count again', 'Count again', 'End']),
      },
      start: 0,
    )!;

    expect(passages.differing, hasLength(1));
    expect(_textsAt(passages, 1).whereType<String>(), hasLength(4));
  });

  test('each of three versions is compared with the start, and what two of '
      'them say is one value', () {
    final passages = TextPassages.of(
      {
        0: _plain(['Ring', 'Weigh the squid today', 'End']),
        1: _plain(['Ring', 'Weigh the squid now', 'Krill called', 'End']),
        2: _plain([
          'Ring',
          'Weigh the squid now',
          'Krill called',
          'End',
          'Ice',
        ]),
      },
      start: 0,
    )!;

    expect(
      [
        for (final slot in passages.differing)
          [for (final value in passages.slots[slot].values) value.versions],
      ],
      [
        [
          [0],
          [1, 2],
        ],
        [
          [0],
          [1, 2],
        ],
        [
          [0, 1],
          [2],
        ],
      ],
    );
  });

  test('what two versions add at one place is one passage where it is alike, '
      'and each its own where it is not', () {
    final passages = TextPassages.of(
      {
        0: _plain(['Ring', 'End']),
        1: _plain(['Ring', 'Weigh the squid today', 'Ice melts', 'End']),
        2: _plain(['Ring', 'Weigh the squid now', 'Krill called', 'End']),
        3: _plain(['Ring', 'Weigh the squid now', 'End']),
      },
      start: 0,
    )!;

    expect(
      [
        for (final slot in passages.differing)
          [
            for (final value in passages.slots[slot].values)
              (value.passage?.text, value.versions.join()),
          ],
      ],
      [
        [
          (null, '0'),
          ('Weigh the squid today', '1'),
          ('Weigh the squid now', '23'),
        ],
        [(null, '023'), ('Ice melts', '1')],
        [(null, '013'), ('Krill called', '2')],
      ],
    );
  });

  group('empty lines', () {
    test('that alone tell two versions apart are those of the one named', () {
      EntryText text(String word, {bool isAiry = false}) => _document([
        _paragraph('Ring'),
        if (isAiry) [_line()],
        _paragraph('Weigh the squid $word'),
        _paragraph('End'),
      ]);
      final texts = {
        0: text('today'),
        1: text('now'),
        2: text('now', isAiry: true),
      };
      final passages = TextPassages.of(texts, start: 0)!;

      for (final version in texts.keys) {
        expect(passages.textOf((_) => version), texts[version]);
      }
      expect(passages.textOf((slot) => slot == 1 ? 2 : 0), texts[2]);
    });

    test('a text starts and ends with stay, those before a passage left out '
        'go', () {
      EntryText text(String first, String last, {bool hasMore = false}) =>
          _document([
            [_line()],
            _paragraph('Weigh the squid $first'),
            _paragraph('Ring'),
            _paragraph('Seal the hatch $last'),
            [_line(), _line()],
            if (hasMore) _paragraph('Krill called'),
          ]);
      final mixed = TextPassages.of(
        {0: text('today', 'today'), 1: text('now', 'now')},
        start: 0,
      )!;
      final left = TextPassages.of(
        {
          0: text('today', 'today', hasMore: true),
          1: _document([
            _paragraph('Weigh the squid now'),
            _paragraph('Ring'),
            _paragraph('Seal the hatch today'),
          ]),
        },
        start: 0,
      )!;

      expect(
        mixed.textOf((slot) => slot == 0 ? 1 : 0).plainText,
        '\nWeigh the squid now\nRing\nSeal the hatch today\n\n\n',
      );
      expect(
        left.textOf((slot) => slot == 3 ? 1 : 0).plainText,
        '\nWeigh the squid today\nRing\nSeal the hatch today\n',
      );
    });

    test('around a passage come with it, once', () {
      final passages = TextPassages.of(
        {
          0: _document([
            _paragraph('Ring'),
            [_line()],
            _paragraph('End'),
          ]),
          1: _document([
            _paragraph('Ring'),
            [_line()],
            _paragraph('Krill called'),
            [_line(), _line()],
            _paragraph('End'),
            _paragraph('Ice'),
          ]),
        },
        start: 0,
      )!;

      expect(
        passages.textOf((slot) => slot == 1 ? 1 : 0).plainText,
        'Ring\n\nKrill called\n\n\nEnd\n',
      );
    });

    test('alone are no choice between passages', () {
      expect(
        TextPassages.of(
          {
            0: _document([_paragraph('Ring'), _paragraph('End')]),
            1: _document([
              _paragraph('Ring'),
              [_line()],
              _paragraph('End'),
            ]),
          },
          start: 0,
        ),
        isNull,
      );
    });
  });

  group('the whole text is the choice', () {
    bool isByPassage(List<String> mine, List<String> theirs) =>
        TextPassages.of({0: _plain(mine), 1: _plain(theirs)}, start: 0) != null;

    test('for a text of one passage', () {
      expect(isByPassage(['Ring'], ['Ring', 'End']), isFalse);
      expect(isByPassage(['Ring', 'End'], ['Ring']), isFalse);
      expect(isByPassage(['Ring', 'End'], ['Ring', 'Ice']), isTrue);
    });

    test('where less than a third of the shorter text is shared', () {
      const mine = ['Ring', 'Squid', 'Krill'];
      expect(isByPassage(mine, ['Ring', 'Ice', 'Herring']), isTrue);
      expect(
        isByPassage([...mine, 'End'], ['Ring', 'Ice', 'Herring', 'Bay']),
        isFalse,
      );
      // A note one device made much longer is still the same note.
      expect(
        isByPassage(mine, [...mine, for (var i = 0; i < 20; i++) 'Crate $i']),
        isTrue,
      );
    });

    test('where one of three versions is too different', () {
      expect(
        TextPassages.of(
          {
            0: _plain(['Ring', 'Squid']),
            1: _plain(['Ring', 'Krill']),
            2: _plain(['Ice', 'Herring']),
          },
          start: 0,
        ),
        isNull,
      );
    });

    test('where the passages are too many to compare', () {
      List<String> lines(String word, int count) => [
        for (var i = 0; i < count; i++) '${i.isEven ? word : 'Crate'} $i',
      ];
      expect(isByPassage(lines('Ice', 100), lines('Krill', 100)), isTrue);
      expect(isByPassage(lines('Ice', 1100), lines('Krill', 1100)), isFalse);
    });

    test('where two versions add too many to compare with each other', () {
      bool isByPassage(int count) =>
          TextPassages.of(
            {
              0: _plain(['Ring', 'End']),
              for (final (i, word) in ['Crate', 'Pallet'].indexed)
                i + 1: _plain([
                  'Ring',
                  'End',
                  for (var j = 0; j < count; j++) '$word $j',
                ]),
            },
            start: 0,
          ) !=
          null;

      expect(isByPassage(100), isTrue);
      expect(isByPassage(1100), isFalse);
    });
  });

  test('in a text of 5,000 words one more passage is one difference', () {
    final long = [
      for (var i = 0; i < 100; i++)
        [for (var word = 0; word < 50; word++) 'word${i * word}'].join(' '),
    ];
    final passages = TextPassages.of(
      {
        0: _plain(long),
        1: _plain([...long]..insert(60, 'Krill called')),
      },
      start: 0,
    )!;

    expect(passages.differing, [60]);
    expect(passages.stretchesOf((_) => 0), hasLength(3));
  });

  test('a numbered list goes on counting after a difference', () {
    List<_Op> item(String text, {int? indent}) =>
        _item(text, list: 'ordered', indent: indent);
    EntryText text(String second) => _document([
      item('Scan the crates'),
      item('Weigh the squid $second'),
      item('Weigh the krill', indent: 1),
      item('Close the ring'),
      item('Seal it $second', indent: 1),
      item('Log it'),
      _paragraph('Then'),
      item('Rest'),
    ]);
    final passages = TextPassages.of(
      {0: text('today'), 1: text('now')},
      start: 0,
    )!;

    expect(
      [for (final stretch in passages.stretchesOf((_) => 0)) stretch.numbers],
      [
        <int, int>{},
        {0: 1},
        {0: 2},
        // The nested list of the item before does not go on.
        {0: 3},
        {0: 3, 1: 1},
      ],
    );
  });

  test('the places of a text read again are found by their first wording', () {
    final before = TextPassages.of(
      {
        0: _plain(['Ring', 'Squid keeps well', 'End']),
        1: _plain(['Ring', 'Squid keeps', 'End']),
      },
      start: 0,
    )!;
    final after = TextPassages.of(
      {
        0: _plain(['Ice', 'Ring', 'Squid keeps well', 'End']),
        1: _plain(['Ring', 'Squid keeps', 'End']),
      },
      start: 0,
    )!;

    expect(before.slotsIn(after), {0: 1, 1: 2, 2: 3});
  });

  test('a place whose first wording changed is found by another one', () {
    TextPassages of(List<String> mine) => TextPassages.of(
      {
        0: _plain(mine),
        1: _plain(['Ring', 'Weigh the squid now', 'Ice melts', 'End']),
      },
      start: 0,
    )!;
    final before = of(['Ring', 'Weigh the squid today', 'End']);

    expect(
      before.slotsIn(
        of(['Ring', 'Krill called', 'Weigh the squid soon', 'End']),
      ),
      {0: 0, 1: 2, 2: 3, 3: 4},
    );
  });
}
