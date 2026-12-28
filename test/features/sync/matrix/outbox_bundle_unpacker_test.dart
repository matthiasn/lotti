import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/features/sync/matrix/outbox_bundle_unpacker.dart';
import 'package:lotti/features/sync/matrix/sync_envelope.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

PreparedSyncEvent _preparedFor(SyncEnvelope envelope, SyncMessage msg) =>
    PreparedSyncEvent.forTesting(envelope: envelope, syncMessage: msg);

ResolvedOutboxSyncBundle _resolved(
  SyncOutboxBundle bundle, {
  List<Map<String, dynamic>?> rawChildren = const [],
}) => ResolvedOutboxSyncBundle(
  jsonPath: bundle.jsonPath,
  children: [
    for (var index = 0; index < bundle.children.length; index++)
      OutboxBundleChildEnvelope(
        syncMessage: bundle.children[index],
        rawJson: index < rawChildren.length ? rawChildren[index] : null,
      ),
  ],
);

enum _GeneratedBundleChildOutcome {
  ok,
  nested,
  nonIoThrow,
  ioThrow,
}

class _GeneratedBundleChild {
  const new({
    required this.index,
    required this.outcome,
  });

  final int index;
  final _GeneratedBundleChildOutcome outcome;

  String get id => 'generated-child-$index';

  SyncMessage get syncMessage {
    switch (outcome) {
      case _GeneratedBundleChildOutcome.nested:
        return const SyncOutboxBundle(children: []);
      case _GeneratedBundleChildOutcome.ok:
      case _GeneratedBundleChildOutcome.nonIoThrow:
      case _GeneratedBundleChildOutcome.ioThrow:
        return SyncMessage.aiConfigDelete(id: id);
    }
  }

  @override
  String toString() {
    return '_GeneratedBundleChild(index: $index, outcome: $outcome)';
  }
}

class _GeneratedBundleScenario {
  const new({required this.children});

  final List<_GeneratedBundleChild> children;

  List<String> expectedPrepareIdsBeforeIo() {
    final ids = <String>[];
    for (final child in children) {
      switch (child.outcome) {
        case _GeneratedBundleChildOutcome.ok:
          ids.add(child.id);
        case _GeneratedBundleChildOutcome.nested:
        case _GeneratedBundleChildOutcome.nonIoThrow:
          break;
        case _GeneratedBundleChildOutcome.ioThrow:
          return ids;
      }
    }
    return ids;
  }

  List<String> expectedApplyIdsBeforeFailure() {
    final ids = <String>[];
    for (final child in children) {
      switch (child.outcome) {
        case _GeneratedBundleChildOutcome.ok:
        case _GeneratedBundleChildOutcome.nested:
          ids.add(child.id);
        case _GeneratedBundleChildOutcome.nonIoThrow:
        case _GeneratedBundleChildOutcome.ioThrow:
          return ids;
      }
    }
    return ids;
  }

  bool get throwsIo => children.any(
    (child) => child.outcome == _GeneratedBundleChildOutcome.ioThrow,
  );

  @override
  String toString() => '_GeneratedBundleScenario(children: $children)';
}

extension _AnyOutboxBundleScenario on glados.Any {
  glados.Generator<_GeneratedBundleChildOutcome> get bundleChildOutcome =>
      glados.AnyUtils(this).choose(_GeneratedBundleChildOutcome.values);

  glados.Generator<_GeneratedBundleScenario> get outboxBundleScenario =>
      glados.ListAnys(
            this,
          )
          .listWithLengthInRange(
            0,
            10,
            bundleChildOutcome,
          )
          .map(
            (outcomes) => _GeneratedBundleScenario(
              children: [
                for (var index = 0; index < outcomes.length; index++)
                  _GeneratedBundleChild(index: index, outcome: outcomes[index]),
              ],
            ),
          );
}

void main() {
  setUpAll(() {
    registerFallbackValue(StackTrace.empty);
  });

  late MockDomainLogger logging;
  late MockEvent event;
  late List<String> traces;
  late OutboxBundleUnpacker unpacker;

  setUp(() {
    logging = MockDomainLogger();
    event = MockEvent();
    traces = <String>[];
    when(
      () => logging.error(
        any<LogDomain>(),
        any<Object>(),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: any<String>(named: 'subDomain'),
      ),
    ).thenAnswer((_) async {});

    unpacker = OutboxBundleUnpacker(
      loggingService: logging,
      trace: (msg, {subDomain}) => traces.add('$subDomain: $msg'),
    );
  });

  group('prepare', () {
    test(
      'returns the resolved bundle with one prepared child per inline child '
      'in declaration order — bundles preserve outbox ordering on the '
      'receiver side',
      () async {
        const bundle = SyncOutboxBundle(
          children: [
            SyncMessage.aiConfigDelete(id: 'cfg-1'),
            SyncMessage.aiConfigDelete(id: 'cfg-2'),
            SyncMessage.aiConfigDelete(id: 'cfg-3'),
          ],
        );
        final rawChildren = [
          {'runtimeType': 'aiConfigDelete', 'id': 'cfg-1'},
          {'runtimeType': 'aiConfigDelete', 'id': 'cfg-2'},
          {'runtimeType': 'aiConfigDelete', 'id': 'cfg-3'},
        ];
        final preparedRawChildren = <Map<String, dynamic>?>[];

        final result = await unpacker.prepare(
          envelope: event,
          msg: bundle,
          rawChildren: rawChildren,
          resolveSidecar: ({required jsonPath, attachmentEventId}) async {
            fail('sidecar resolution must not run when children are inline');
          },
          prepareChild: (e, child) async {
            preparedRawChildren.add(child.rawJson);
            return _preparedFor(e, child.syncMessage);
          },
        );

        expect(result, isNotNull);
        final ids = result!.children
            .map((c) => (c.syncMessage as SyncAiConfigDelete).id)
            .toList();
        expect(ids, ['cfg-1', 'cfg-2', 'cfg-3']);
        expect(preparedRawChildren, rawChildren);
      },
    );

    test(
      'reads the sidecar attachment when the inline children list is empty '
      '— this is the file-backed delivery path used in production for '
      'every non-empty outbox bundle',
      () async {
        const stripped = SyncOutboxBundle(
          children: [],
          jsonPath: '/outbox_bundles/abc-123.json',
          attachmentEventId: 'bundle-file-event',
        );
        const fullBundle = SyncOutboxBundle(
          children: [
            SyncMessage.aiConfigDelete(id: 'from-disk'),
          ],
          jsonPath: '/outbox_bundles/abc-123.json',
        );
        final rawChild = {
          'runtimeType': 'aiConfigDelete',
          'id': 'from-disk',
        };
        Map<String, dynamic>? preparedRawChild;

        final result = await unpacker.prepare(
          envelope: event,
          msg: stripped,
          resolveSidecar: ({required jsonPath, attachmentEventId}) async {
            expect(jsonPath, '/outbox_bundles/abc-123.json');
            expect(attachmentEventId, 'bundle-file-event');
            return _resolved(fullBundle, rawChildren: [rawChild]);
          },
          prepareChild: (e, child) async {
            preparedRawChild = child.rawJson;
            return _preparedFor(e, child.syncMessage);
          },
        );

        expect(result, isNotNull);
        expect(result!.children, hasLength(1));
        expect(
          (result.children.single.syncMessage as SyncAiConfigDelete).id,
          'from-disk',
        );
        expect(preparedRawChild, rawChild);
      },
    );

    test(
      'returns null when the sidecar resolver yields null (download miss '
      'or decode failure) — apply will skip the bundle entirely instead '
      'of recording a partial pass',
      () async {
        const stripped = SyncOutboxBundle(
          children: [],
          jsonPath: '/outbox_bundles/missing.json',
        );

        final result = await unpacker.prepare(
          envelope: event,
          msg: stripped,
          resolveSidecar: ({required jsonPath, attachmentEventId}) async =>
              null,
          prepareChild: (e, child) async {
            fail('prepareChild must not run when sidecar resolution fails');
          },
        );

        expect(result, isNull);
      },
    );

    test(
      'rethrows FileSystemException raised by a child prepare so the '
      'pipeline can retry the whole bundle later — partial application '
      'would leave gaps in the sequence log',
      () async {
        const bundle = SyncOutboxBundle(
          children: [
            SyncMessage.aiConfigDelete(id: 'will-fail'),
          ],
        );

        await expectLater(
          unpacker.prepare(
            envelope: event,
            msg: bundle,
            resolveSidecar: ({required jsonPath, attachmentEventId}) async =>
                _resolved(bundle),
            prepareChild: (_, _) async =>
                throw const FileSystemException('descriptor not yet available'),
          ),
          throwsA(isA<FileSystemException>()),
        );
        verifyNever(
          () => logging.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: any<String>(named: 'subDomain'),
          ),
        );
      },
    );

    test(
      'a non-FileSystemException raised by a single child is logged and '
      'skipped; surrounding children still get prepared — per-child fault '
      'isolation matches the contract for individually-delivered messages',
      () async {
        const bundle = SyncOutboxBundle(
          children: [
            SyncMessage.aiConfigDelete(id: 'before'),
            SyncMessage.aiConfigDelete(id: 'boom'),
            SyncMessage.aiConfigDelete(id: 'after'),
          ],
        );

        final result = await unpacker.prepare(
          envelope: event,
          msg: bundle,
          resolveSidecar: ({required jsonPath, attachmentEventId}) async =>
              _resolved(bundle),
          prepareChild: (e, child) async {
            final id = (child.syncMessage as SyncAiConfigDelete).id;
            if (id == 'boom') throw StateError('child blew up');
            return _preparedFor(e, child.syncMessage);
          },
        );

        expect(result, isNotNull);
        final ids = result!.children
            .map((c) => (c.syncMessage as SyncAiConfigDelete).id)
            .toList();
        expect(ids, ['before', 'after']);
        // The left-out child marks the bundle for another pass.
        expect(result.incomplete, isTrue);
        verify(
          () => logging.error(
            LogDomain.sync,
            any<Object>(that: isA<StateError>()),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: 'processor.resolve.outboxBundle.child',
          ),
        ).called(1);
      },
    );

    test(
      'a manifest entry the resolver could not decode marks the bundle '
      'incomplete; one that prepared whole is not',
      () async {
        const bundle = SyncOutboxBundle(
          children: [SyncMessage.aiConfigDelete(id: 'known')],
        );
        Future<PreparedOutboxSyncBundle?> prepareWith({
          required bool incomplete,
        }) => unpacker.prepare(
          envelope: event,
          msg: const SyncOutboxBundle(children: [], jsonPath: '/m.json'),
          resolveSidecar: ({required jsonPath, attachmentEventId}) async =>
              ResolvedOutboxSyncBundle(
                children: [
                  OutboxBundleChildEnvelope(
                    syncMessage: bundle.children.single,
                    rawJson: null,
                  ),
                ],
                jsonPath: jsonPath,
                incomplete: incomplete,
              ),
          prepareChild: (e, child) async => _preparedFor(e, child.syncMessage),
        );

        final partial = await prepareWith(incomplete: true);
        expect(partial!.children, hasLength(1));
        expect(partial.incomplete, isTrue);
        expect((await prepareWith(incomplete: false))!.incomplete, isFalse);
      },
    );

    test(
      'a nested SyncOutboxBundle child is logged and skipped — defensive '
      'guard against tampered/legacy payloads (the sender forbids nesting '
      'at construction time)',
      () async {
        const bundle = SyncOutboxBundle(
          children: [
            SyncMessage.aiConfigDelete(id: 'good'),
            SyncOutboxBundle(children: []),
            SyncMessage.aiConfigDelete(id: 'also-good'),
          ],
        );

        final result = await unpacker.prepare(
          envelope: event,
          msg: bundle,
          resolveSidecar: ({required jsonPath, attachmentEventId}) async =>
              _resolved(bundle),
          prepareChild: (e, child) async => _preparedFor(e, child.syncMessage),
        );

        expect(result, isNotNull);
        final ids = result!.children
            .map((c) => (c.syncMessage as SyncAiConfigDelete).id)
            .toList();
        expect(ids, ['good', 'also-good']);
        // Trace breadcrumb identifies the skipped nested child.
        expect(
          traces.any(
            (t) => t.contains('nested bundles are not supported'),
          ),
          isTrue,
        );
      },
    );

    glados.Glados(
      glados.any.outboxBundleScenario,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'generated child outcomes preserve prepare order and IO rethrow',
      (scenario) async {
        final bundle = SyncOutboxBundle(
          children: [for (final child in scenario.children) child.syncMessage],
        );
        final preparedIds = <String>[];
        final prepareFuture = unpacker.prepare(
          envelope: event,
          msg: bundle,
          resolveSidecar: ({required jsonPath, attachmentEventId}) async =>
              _resolved(bundle),
          prepareChild: (e, child) async {
            final id = (child.syncMessage as SyncAiConfigDelete).id;
            final generated = scenario.children.singleWhere(
              (child) => child.id == id,
            );
            switch (generated.outcome) {
              case _GeneratedBundleChildOutcome.ok:
                preparedIds.add(id);
                return _preparedFor(e, child.syncMessage);
              case _GeneratedBundleChildOutcome.nonIoThrow:
                throw StateError('generated child failure');
              case _GeneratedBundleChildOutcome.ioThrow:
                throw const FileSystemException('generated child io');
              case _GeneratedBundleChildOutcome.nested:
                fail('nested bundle children must not be prepared');
            }
          },
        );

        if (scenario.throwsIo) {
          await expectLater(prepareFuture, throwsA(isA<FileSystemException>()));
          expect(preparedIds, scenario.expectedPrepareIdsBeforeIo());
        } else {
          final prepared = await prepareFuture;
          expect(
            prepared!.children
                .map((child) => (child.syncMessage as SyncAiConfigDelete).id)
                .toList(),
            scenario.expectedPrepareIdsBeforeIo(),
          );
        }
      },
      tags: 'glados',
    );
  });

  group('apply', () {
    test(
      'iterates children in order and dispatches each through applyChild — '
      'preserves the bundle ordering exactly as on the wire',
      () async {
        final bundle = PreparedOutboxSyncBundle(
          children: [
            _preparedFor(event, const SyncMessage.aiConfigDelete(id: 'a')),
            _preparedFor(event, const SyncMessage.aiConfigDelete(id: 'b')),
            _preparedFor(event, const SyncMessage.aiConfigDelete(id: 'c')),
          ],
        );

        final applied = <String>[];
        await unpacker.apply(
          bundle: bundle,
          applyChild: (child) async {
            applied.add((child.syncMessage as SyncAiConfigDelete).id);
          },
        );

        expect(applied, ['a', 'b', 'c']);
      },
    );

    test(
      'a child that throws is logged and rethrown before later children',
      () async {
        final bundle = PreparedOutboxSyncBundle(
          children: [
            _preparedFor(event, const SyncMessage.aiConfigDelete(id: 'before')),
            _preparedFor(event, const SyncMessage.aiConfigDelete(id: 'boom')),
            _preparedFor(event, const SyncMessage.aiConfigDelete(id: 'after')),
          ],
        );

        final applied = <String>[];
        final applyFuture = unpacker.apply(
          bundle: bundle,
          applyChild: (child) async {
            final id = (child.syncMessage as SyncAiConfigDelete).id;
            if (id == 'boom') throw StateError('apply boom');
            applied.add(id);
          },
        );

        await expectLater(applyFuture, throwsA(isA<StateError>()));
        expect(applied, ['before']);
        verify(
          () => logging.error(
            LogDomain.sync,
            any<Object>(that: isA<StateError>()),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: 'processor.apply.outboxBundle.child',
          ),
        ).called(1);
      },
    );

    test(
      'rethrows IOException raised by a child apply so the pipeline can '
      'retry the whole bundle — already-applied earlier children stay '
      'applied (idempotent under VC dedup on the receiver), so a '
      'redelivery is safe',
      () async {
        final bundle = PreparedOutboxSyncBundle(
          children: [
            _preparedFor(event, const SyncMessage.aiConfigDelete(id: 'first')),
            _preparedFor(event, const SyncMessage.aiConfigDelete(id: 'fail')),
            _preparedFor(event, const SyncMessage.aiConfigDelete(id: 'never')),
          ],
        );

        final applied = <String>[];
        await expectLater(
          unpacker.apply(
            bundle: bundle,
            applyChild: (child) async {
              final id = (child.syncMessage as SyncAiConfigDelete).id;
              if (id == 'fail') {
                throw const FileSystemException('descriptor missing');
              }
              applied.add(id);
            },
          ),
          throwsA(isA<FileSystemException>()),
        );
        // The first child applied successfully before the rethrow; the
        // child after the failure is not reached on this pass.
        expect(applied, ['first']);
        verifyNever(
          () => logging.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: any<String>(named: 'subDomain'),
          ),
        );
      },
    );

    test(
      'an empty bundle is a no-op — applyChild is never invoked, no log '
      'spam, returns cleanly',
      () async {
        var calls = 0;
        await unpacker.apply(
          bundle: PreparedOutboxSyncBundle(children: const []),
          applyChild: (_) async {
            calls++;
          },
        );

        expect(calls, 0);
        verifyNever(
          () => logging.error(
            any<LogDomain>(),
            any<Object>(),
            stackTrace: any<StackTrace?>(named: 'stackTrace'),
            subDomain: any<String>(named: 'subDomain'),
          ),
        );
      },
    );

    glados.Glados(
      glados.any.outboxBundleScenario,
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'generated child outcomes stop and retry on the first apply failure',
      (scenario) async {
        final children = [
          for (final child in scenario.children)
            _preparedFor(event, SyncMessage.aiConfigDelete(id: child.id)),
        ];
        final applied = <String>[];
        final applyFuture = unpacker.apply(
          bundle: PreparedOutboxSyncBundle(children: children),
          applyChild: (child) async {
            final id = (child.syncMessage as SyncAiConfigDelete).id;
            final generated = scenario.children.singleWhere(
              (candidate) => candidate.id == id,
            );
            switch (generated.outcome) {
              case _GeneratedBundleChildOutcome.ok:
              case _GeneratedBundleChildOutcome.nested:
                applied.add(id);
              case _GeneratedBundleChildOutcome.nonIoThrow:
                throw StateError('generated apply failure');
              case _GeneratedBundleChildOutcome.ioThrow:
                throw const FileSystemException('generated apply io');
            }
          },
        );

        final failures = scenario.children.where(
          (child) =>
              child.outcome == _GeneratedBundleChildOutcome.ioThrow ||
              child.outcome == _GeneratedBundleChildOutcome.nonIoThrow,
        );
        if (failures.isNotEmpty) {
          await expectLater(
            applyFuture,
            throwsA(
              failures.first.outcome == _GeneratedBundleChildOutcome.ioThrow
                  ? isA<FileSystemException>()
                  : isA<StateError>(),
            ),
          );
        } else {
          await applyFuture;
        }
        expect(applied, scenario.expectedApplyIdsBeforeFailure());
      },
      tags: 'glados',
    );
  });
}
