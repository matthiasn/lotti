import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' hide expect, group, test;
import 'package:lotti/features/ai/model_watch/model_watch_state.dart';

final _firstLook = DateTime(2024, 3, 15, 9);
final _secondLook = DateTime(2024, 3, 15, 13);

const ({String id, String name}) _small = (
  id: 'mistral-small',
  name: 'Mistral Small',
);
const ({String id, String name}) _large = (
  id: 'mistral-large',
  name: 'Mistral Large',
);
const ({String id, String name}) _flash = (
  id: 'deepseek-flash',
  name: 'DeepSeek Flash',
);

/// A watch that has looked at [catalog] once, at [_firstLook].
ProviderModelWatch _baseline(List<CatalogModel> catalog) =>
    const ProviderModelWatch().recordCatalog(catalog, _firstLook);

/// One step of a provider's history: a catalog read, or the user marking
/// everything as seen.
class _GeneratedStep {
  const new({required this.modelIndexes, required this.markSeen});

  /// Which of the eight possible models the catalog lists at this step.
  final List<int> modelIndexes;
  final bool markSeen;

  List<CatalogModel> get catalog => [
    for (final index in modelIndexes.toSet())
      (id: 'model-$index', name: 'Model $index'),
  ];

  @override
  String toString() =>
      '_GeneratedStep(models: $modelIndexes, markSeen: $markSeen)';
}

extension _AnyStep on Any {
  Generator<_GeneratedStep> get step => combine2(
    list(intInRange(0, 8)),
    this.bool,
    (indexes, markSeen) =>
        _GeneratedStep(modelIndexes: indexes, markSeen: markSeen),
  );
}

/// The watch after [steps], one hour apart from [_firstLook].
ProviderModelWatch _replay(List<_GeneratedStep> steps) {
  var watch = const ProviderModelWatch();
  for (final (index, step) in steps.indexed) {
    watch = step.markSeen
        ? watch.markSeen()
        : watch.recordCatalog(
            step.catalog,
            _firstLook.add(Duration(hours: index)),
          );
  }
  return watch;
}

void main() {
  group('ProviderModelWatch.recordCatalog', () {
    test('the first look records every model and calls none of them new', () {
      final watch = _baseline([_small, _large]);

      expect(watch.lastCheckedAt, _firstLook);
      expect(watch.models.keys, {_small.id, _large.id});
      expect(watch.newModels, isEmpty);
      expect(watch.models[_small.id]!.firstSeenAt, _firstLook);
    });

    test('a later look marks only the model it had not recorded as new', () {
      final watch = _baseline([
        _small,
        _large,
      ]).recordCatalog([_small, _large, _flash], _secondLook);

      expect(watch.lastCheckedAt, _secondLook);
      expect(watch.newModels.map((model) => model.id), [_flash.id]);
      expect(watch.models[_flash.id]!.firstSeenAt, _secondLook);
      expect(
        watch.models[_small.id]!.firstSeenAt,
        _firstLook,
        reason: 'a model seen before keeps the time it was first seen',
      );
    });

    group('with the catalog it was read from', () {
      const here = 'omlx|http://localhost:8000/v1';
      const elsewhere = 'omlx|http://studio.local:8000/v1';

      ProviderModelWatch baselineAt(String source) => const ProviderModelWatch()
          .recordCatalog([_small, _large], _firstLook, source: source);

      test('the baseline remembers its source, and marking seen keeps it', () {
        expect(baselineAt(here).source, here);
        expect(baselineAt(here).markSeen().source, here);
      });

      test('the same source again marks only the unrecorded model as new', () {
        final watch = baselineAt(
          here,
        ).recordCatalog([_small, _large, _flash], _secondLook, source: here);

        expect(watch.newModels.map((model) => model.id), [_flash.id]);
        expect(watch.source, here);
      });

      test('another source is a baseline again: nothing is new, and what the '
          'old one listed is gone', () {
        final watch = baselineAt(
          here,
        ).recordCatalog([_flash], _secondLook, source: elsewhere);

        expect(watch.source, elsewhere);
        expect(watch.models.keys, [_flash.id]);
        expect(watch.newModels, isEmpty);
        expect(watch.lastCheckedAt, _secondLook);
      });

      test('an empty catalog from another source changes nothing', () {
        final watch = baselineAt(here);

        expect(
          watch.recordCatalog(const [], _secondLook, source: elsewhere),
          watch,
        );
      });

      test('a read that names no source keeps the recorded one and its '
          'models', () {
        final watch = baselineAt(
          here,
        ).recordCatalog([_small, _large, _flash], _secondLook);

        expect(watch.source, here);
        expect(watch.newModels.map((model) => model.id), [_flash.id]);
      });

      test('the source survives being stored, and a stored source that is '
          'not text reads as none', () {
        final watch = baselineAt(here);

        expect(ProviderModelWatch.fromJson(watch.toJson()), watch);
        expect(
          ProviderModelWatch.fromJson({...watch.toJson(), 'source': 7})!.source,
          isNull,
        );
        expect(
          const ProviderModelWatch().toJson().containsKey('source'),
          isFalse,
        );
      });
    });

    test('a model the provider stops listing is kept, so its return is not '
        'announced', () {
      final watch = _baseline([_small, _large])
          .recordCatalog([_small], _secondLook)
          .recordCatalog([_small, _large], _secondLook);

      expect(watch.models.keys, {_small.id, _large.id});
      expect(watch.newModels, isEmpty);
    });

    test('a known model takes the name the catalog gives it now', () {
      final watch = _baseline([
        _small,
      ]).recordCatalog([(id: _small.id, name: 'Mistral Small 4')], _secondLook);

      expect(watch.models[_small.id]!.name, 'Mistral Small 4');
      expect(watch.newModels, isEmpty);
    });

    test('a model stays new across looks until it is marked as seen', () {
      final watch = _baseline([_small])
          .recordCatalog([_small, _flash], _secondLook)
          .recordCatalog([
            _small,
            _flash,
          ], _secondLook.add(const Duration(hours: 3)));

      expect(watch.newModels.single.id, _flash.id);
      expect(watch.newModels.single.firstSeenAt, _secondLook);
    });

    test('an empty catalog is no baseline: the full listing after it is not '
        'all new', () {
      final afterEmpty = const ProviderModelWatch().recordCatalog(
        const [],
        _firstLook,
      );

      expect(afterEmpty, const ProviderModelWatch());
      expect(
        afterEmpty.recordCatalog([_small, _large], _secondLook).newModels,
        isEmpty,
      );
    });

    test('an empty catalog after a baseline changes nothing, the time of '
        'the last look included', () {
      final baseline = _baseline([_small]);

      expect(baseline.recordCatalog(const [], _secondLook), baseline);
    });
  });

  group('ProviderModelWatch.newModels', () {
    test(
      'lists the most recently seen first, and same-time models by name',
      () {
        final watch = _baseline([_small])
            .recordCatalog([_large, _flash], _secondLook)
            .recordCatalog(
              [(id: 'pixtral', name: 'Pixtral')],
              _secondLook.add(const Duration(hours: 3)),
            );

        expect(watch.newModels.map((model) => model.name), [
          'Pixtral',
          'DeepSeek Flash',
          'Mistral Large',
        ]);
      },
    );

    test('markSeen leaves nothing new and forgets no model', () {
      final watch = _baseline([
        _small,
      ]).recordCatalog([_small, _flash], _secondLook);

      final seen = watch.markSeen();

      expect(seen.newModels, isEmpty);
      expect(seen.models.keys, watch.models.keys);
      expect(seen.lastCheckedAt, _secondLook);
      expect(seen.models[_flash.id]!.firstSeenAt, _secondLook);
    });
  });

  group('ProviderModelWatch.checkedWithin', () {
    const hour = Duration(hours: 1);

    test('a provider never looked at is always due', () {
      expect(
        const ProviderModelWatch().checkedWithin(hour, _firstLook),
        isFalse,
      );
    });

    test('is true up to the interval and false from it on', () {
      final watch = _baseline([_small]);

      expect(
        watch.checkedWithin(hour, _firstLook.add(const Duration(minutes: 59))),
        isTrue,
      );
      expect(watch.checkedWithin(hour, _firstLook.add(hour)), isFalse);
    });
  });

  group('stored form', () {
    test('a state reads back as it was written', () {
      final state = {
        'mistral': _baseline([
          _small,
        ]).recordCatalog([_small, _flash], _secondLook),
        'gemini': const ProviderModelWatch(),
      };

      expect(decodeModelWatchState(encodeModelWatchState(state)), state);
    });

    test('nothing stored, text that is not JSON and JSON of another shape '
        'all read as nothing watched', () {
      expect(decodeModelWatchState(null), isEmpty);
      expect(decodeModelWatchState('{not json'), isEmpty);
      expect(decodeModelWatchState('[1, 2]'), isEmpty);
    });

    test(
      'a provider entry of the wrong shape is left out, the others kept',
      () {
        final decoded = decodeModelWatchState(
          jsonEncode({
            'broken': 'yes',
            'mistral': {'lastCheckedAt': _firstLook.toIso8601String()},
          }),
        );

        expect(decoded.keys, ['mistral']);
        expect(decoded['mistral']!.lastCheckedAt, _firstLook);
        expect(decoded['mistral']!.models, isEmpty);
      },
    );

    test('a model entry that cannot be read is left out, the others kept', () {
      final decoded = decodeModelWatchState(
        jsonEncode({
          'mistral': {
            'models': {
              'not-a-map': 7,
              'no-name': {'firstSeenAt': _firstLook.toIso8601String()},
              'no-date': {'name': 'No date'},
              _small.id: {
                'name': _small.name,
                'firstSeenAt': _firstLook.toIso8601String(),
                'isNew': true,
              },
            },
          },
        }),
      );

      expect(decoded['mistral']!.models.keys, [_small.id]);
      expect(decoded['mistral']!.newModels.single.name, _small.name);
      expect(decoded['mistral']!.lastCheckedAt, isNull);
    });

    test('states with the same records are equal, and differ once one model '
        'does', () {
      final state = {
        'mistral': _baseline([_small]),
      };

      expect(
        modelWatchStatesEqual(state, {
          'mistral': _baseline([_small]),
        }),
        isTrue,
      );
      expect(
        modelWatchStatesEqual(state, {
          'mistral': _baseline([_small, _large]),
        }),
        isFalse,
      );
    });
  });

  group('over any history of catalog reads and marking as seen', () {
    Glados(any.list(any.step), ExploreConfig(numRuns: 120)).test(
      'the stored form reads back as the same record',
      (steps) {
        final state = {'provider': _replay(steps)};

        expect(
          decodeModelWatchState(encodeModelWatchState(state)),
          state,
          reason: '$steps',
        );
      },
      tags: 'glados',
    );

    Glados(any.list(any.step), ExploreConfig(numRuns: 120)).test(
      'nothing in the first catalog read is ever new, and every recorded '
      'model was listed by some read',
      (steps) {
        final watch = _replay(steps);
        final reads = steps.where((step) => !step.markSeen);
        final baseline = reads
            .map((step) => step.catalog)
            .firstWhere((catalog) => catalog.isNotEmpty, orElse: () => []);
        final listed = {
          for (final step in reads)
            for (final model in step.catalog) model.id,
        };

        expect(watch.models.keys.toSet(), listed, reason: '$steps');
        expect(
          watch.newModels.map((model) => model.id),
          isNot(contains(isIn(baseline.map((model) => model.id)))),
          reason: '$steps',
        );
      },
      tags: 'glados',
    );

    Glados(any.list(any.step), ExploreConfig(numRuns: 120)).test(
      'reading the same catalog twice in a row finds nothing more the '
      'second time',
      (steps) {
        final watch = _replay(steps);
        final catalog = [
          for (final model in watch.models.values)
            (id: model.id, name: model.name),
          _flash,
        ];
        final once = watch.recordCatalog(catalog, _secondLook);

        expect(
          once.recordCatalog(catalog, _secondLook),
          once,
          reason: '$steps',
        );
      },
      tags: 'glados',
    );
  });
}
