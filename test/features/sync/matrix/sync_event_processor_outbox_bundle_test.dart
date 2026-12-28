// ignore_for_file: cascade_invocations

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/sync/sync_message.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/sync/matrix/sync_descriptor_fetcher.dart';
import 'package:lotti/features/sync/matrix/sync_descriptor_recovery.dart';
import 'package:lotti/features/sync/matrix/sync_event_processor.dart';
import 'package:lotti/features/sync/tuning.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:matrix/matrix.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart' show setUpTestGetIt, tearDownTestGetIt;
import 'recorded_attachment_stack.dart';
import 'sync_event_processor_test_helpers.dart';

void main() {
  setUpAll(registerSyncProcessorFallbacks);
  setUp(setUpProcessorMocks);

  group('SyncEventProcessor - SyncOutboxBundle integration', () {
    test(
      'an inline outboxBundle is wired into the apply pipeline and each '
      'child flows through its existing per-type handler. Detailed '
      'unpacker behaviour (sidecar resolution, fault isolation, nested '
      'bundles, ordering) is covered in '
      'test/features/sync/matrix/outbox_bundle_unpacker_test.dart.',
      () async {
        const bundle = SyncOutboxBundle(
          children: [
            SyncMessage.aiConfigDelete(id: 'cfg-1'),
            SyncMessage.aiConfigDelete(id: 'cfg-2'),
          ],
        );
        when(() => event.text).thenReturn(encodeMessage(bundle));

        await processor.process(envelope: event, journalDb: journalDb);

        final captured = verify(
          () => aiConfigRepository.deleteConfig(
            captureAny<String>(),
            fromSync: true,
            versionStamp: any(named: 'versionStamp'),
          ),
        ).captured;
        expect(captured, ['cfg-1', 'cfg-2']);
      },
    );

    test(
      'resolveOutboxBundleManifestForTesting returns null for a null '
      'jsonPath — proves the manifest resolver early-skips before any disk '
      'IO when the bundle stub has no jsonPath to fetch',
      () async {
        final result = await processor.resolveOutboxBundleManifestForTesting(
          null,
        );
        expect(result, isNull);
      },
    );

    group('manifest resolver on disk', () {
      late Directory tempDir;

      setUp(() async {
        tempDir = Directory.systemTemp.createTempSync('outbox_bundle_test');
        // Central harness instead of raw getIt mutation; the documents
        // Directory the unpacker resolves is swapped to the per-test temp dir.
        await setUpTestGetIt(
          additionalSetup: () {
            getIt.registerSingleton<Directory>(tempDir);
          },
        );
      });

      tearDown(() async {
        await tearDownTestGetIt();
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      test(
        'falls back to a disk read when no descriptor is registered, '
        'parses the v1 manifest, and returns a reconstructed bundle whose '
        'children round-trip through SyncMessage.fromJson',
        () async {
          final entity = JournalEntry(
            meta: Metadata(
              id: 'bundle-entry-1',
              createdAt: DateTime.utc(2026, 4, 25),
              updatedAt: DateTime.utc(2026, 4, 25),
              dateFrom: DateTime.utc(2026, 4, 25),
              dateTo: DateTime.utc(2026, 4, 25),
              vectorClock: const VectorClock({'host-A': 3}),
            ),
            entryText: const EntryText(plainText: 'inside the bundle'),
          );

          const entityRelativePath =
              '/journal/2026-04-25/bundle-entry-1.entry.json';
          const bundleRelativePath = '/outbox_bundles/test-bundle.json';

          final manifest = <String, dynamic>{
            'version': 1,
            'entries': [
              <String, dynamic>{
                'envelope': const SyncMessage.journalEntity(
                  id: 'bundle-entry-1',
                  jsonPath: entityRelativePath,
                  vectorClock: VectorClock({'host-A': 3}),
                  status: SyncEntryStatus.update,
                ).toJson(),
                'payload': entity.toJson(),
              },
              <String, dynamic>{
                'envelope': const SyncMessage.aiConfigDelete(
                  id: 'cfg-1',
                ).toJson(),
              },
            ],
          };

          // Drop the manifest at the disk-fallback location: the resolver
          // will read it via targetFile.readAsString() because no
          // descriptor event is registered.
          final manifestFile = File(
            path.join(
              tempDir.path,
              stripLeadingSlashes(bundleRelativePath),
            ),
          )..parent.createSync(recursive: true);
          manifestFile.writeAsStringSync(json.encode(manifest));

          final resolved = await processor
              .resolveOutboxBundleManifestForTesting(bundleRelativePath);

          expect(resolved, isNotNull);
          expect(resolved!.jsonPath, bundleRelativePath);
          expect(resolved.children, hasLength(2));
          expect(resolved.children.first, isA<SyncJournalEntity>());
          expect(resolved.children.last, isA<SyncAiConfigDelete>());

          // The payload stays in memory: nothing but the manifest is on disk.
          expect(
            File(
              path.join(tempDir.path, stripLeadingSlashes(entityRelativePath)),
            ).existsSync(),
            isFalse,
          );
        },
      );

      test(
        'exact attachment id resolves the referenced manifest generation '
        'after the stable path advances',
        () async {
          const bundleRelativePath = '/outbox_bundles/versioned.json';

          Map<String, dynamic> manifest(String childId) => <String, dynamic>{
            'version': 1,
            'entries': [
              <String, dynamic>{
                'envelope': SyncMessage.aiConfigDelete(
                  id: childId,
                ).toJson(),
              },
            ],
          };

          MockEvent descriptor({
            required String eventId,
            required Map<String, dynamic> payload,
          }) {
            final result = MockEvent();
            when(() => result.eventId).thenReturn(EventId(eventId));
            when(
              () => result.attachmentMimetype,
            ).thenReturn('application/json');
            when(
              () => result.content,
            ).thenReturn({'relativePath': bundleRelativePath});
            when(result.downloadAndDecryptAttachment).thenAnswer(
              (_) async => MatrixFile(
                bytes: Uint8List.fromList(utf8.encode(jsonEncode(payload))),
                name: '$eventId.json',
              ),
            );
            return result;
          }

          final olderDescriptor = descriptor(
            eventId: 'manifest-event-older',
            payload: manifest('from-referenced-manifest'),
          );
          final newerDescriptor = descriptor(
            eventId: 'manifest-event-newer',
            payload: manifest('from-newer-path-manifest'),
          );
          final index = RecordedAttachmentStack()
            ..record(olderDescriptor)
            ..record(newerDescriptor);
          final exactProcessor = SyncEventProcessor(
            loggingService: loggingService,
            updateNotifications: updateNotifications,
            aiConfigRepository: aiConfigRepository,
            savedTaskFiltersRepository: savedTaskFiltersRepository,
            settingsDb: settingsDb,
            journalEntityLoader: journalEntityLoader,
            documentsDirectory: tempDir,
            attachmentIndex: index.index,
            attachmentFetcher: index.fetcher,
          );

          File(
              path.join(
                tempDir.path,
                stripLeadingSlashes(bundleRelativePath),
              ),
            )
            ..parent.createSync(recursive: true)
            ..writeAsStringSync(
              jsonEncode(manifest('from-newer-disk-manifest')),
            );

          final resolved = await exactProcessor
              .resolveOutboxBundleManifestForTesting(
                bundleRelativePath,
                attachmentEventId: 'manifest-event-older',
              );

          expect(resolved, isNotNull);
          expect(
            (resolved!.children.single as SyncAiConfigDelete).id,
            'from-referenced-manifest',
          );
          verify(olderDescriptor.downloadAndDecryptAttachment).called(1);
          verifyNever(newerDescriptor.downloadAndDecryptAttachment);
        },
      );

      for (final lookup in [
        'indexed',
        'retained',
        'cachedCiphertext',
        'server',
        'serverCiphertext',
        'serverWrongId',
        'serverWrongRoom',
        'serverWrongPath',
        'serverMissingPath',
        'serverError',
        'serverTimeout',
        'missing',
        'error',
        'wrongId',
        'wrongRoom',
        'wrongPath',
        'encrypted',
        'timeout',
        'untrusted',
        'noPolicy',
      ]) {
        final indexed = lookup == 'indexed';
        final serverLookup = lookup.startsWith('server');
        test(
          'exact manifest descriptor recovery: $lookup',
          () async {
            const bundleRelativePath = '/outbox_bundles/exact-process.json';
            final manifest = <String, dynamic>{
              'version': 1,
              'entries': [
                <String, dynamic>{
                  'envelope': const SyncMessage.aiConfigDelete(
                    id: 'exact-bundle-config',
                  ).toJson(),
                },
              ],
            };
            final descriptor = MockEvent();
            when(() => descriptor.type).thenReturn(EventTypes.Message);
            when(() => descriptor.eventId).thenReturn(
              EventId(
                lookup == 'wrongId' || lookup == 'serverWrongId'
                    ? 'other-event'
                    : 'exact-process-event',
              ),
            );
            when(
              () => descriptor.attachmentMimetype,
            ).thenReturn('application/json');
            when(() => descriptor.content).thenReturn({
              if (lookup != 'encrypted' && lookup != 'serverMissingPath')
                'relativePath':
                    lookup == 'wrongPath' || lookup == 'serverWrongPath'
                    ? '/outbox_bundles/different.json'
                    : bundleRelativePath,
            });
            when(descriptor.downloadAndDecryptAttachment).thenAnswer(
              (_) async => MatrixFile(
                bytes: Uint8List.fromList(utf8.encode(jsonEncode(manifest))),
                name: 'exact-process.json',
              ),
            );
            final room = MockRoom();
            final roomDescriptors = MatrixDescriptorFetcher(
              resolveRoom: (_) => room,
            );
            // An indexed descriptor downloads without asking the room; one
            // the processor recovers is served by the room mocks below.
            final index = RecordedAttachmentStack(fallback: roomDescriptors);
            addTearDown(index.dispose);
            if (indexed) index.record(descriptor);
            when(() => room.id)
                .thenReturn(const RoomId('!retained:example.org'));
            when(() => event.room).thenReturn(room);
            when(() => event.roomId)
                .thenReturn(const RoomId('!retained:example.org'));
            when(() => descriptor.roomId).thenReturn(
              RoomId(
                lookup == 'wrongRoom' || lookup == 'serverWrongRoom'
                    ? '!other:example.org'
                    : '!retained:example.org',
              ),
            );
            final ciphertext = MockEvent();
            when(() => ciphertext.type).thenReturn(EventTypes.Encrypted);
            when(() => ciphertext.eventId)
                .thenReturn(const EventId('exact-process-event'));
            when(() => ciphertext.roomId)
                .thenReturn(const RoomId('!retained:example.org'));
            final client = MockMatrixClient();
            final encryption = MockEncryption();
            when(() => room.client).thenReturn(client);
            when(() => client.encryption).thenReturn(encryption);
            when(() => encryption.decryptRoomEvent(ciphertext)).thenAnswer(
              (_) async => descriptor,
            );
            final incomplete = MockEvent();
            when(() => incomplete.type).thenReturn(EventTypes.Message);
            when(() => incomplete.eventId)
                .thenReturn(const EventId('exact-process-event'));
            when(() => incomplete.roomId)
                .thenReturn(const RoomId('!retained:example.org'));
            when(() => incomplete.content).thenReturn({});
            when(() => incomplete.attachmentMimetype).thenReturn('');
            when(
              () => client.getOneRoomEvent(
                '!retained:example.org',
                'exact-process-event',
              ),
            ).thenAnswer((_) async {
              if (lookup == 'serverError') {
                throw const SocketException('offline');
              }
              if (lookup == 'serverTimeout') {
                return Completer<MatrixEvent>().future;
              }
              if (lookup == 'serverWrongRoom') {
                // A raw server event is rebound to the supplied room by the
                // SDK constructor; validate its wire room before that happens.
                return MatrixEvent(
                  content: descriptor.content,
                  type: EventTypes.Message,
                  eventId: const EventId('exact-process-event'),
                  senderId: const UserId('@sender:example.org'),
                  originServerTs: DateTime(2026),
                  roomId: const RoomId('!other:example.org'),
                );
              }
              return lookup == 'serverCiphertext' ? ciphertext : descriptor;
            });
            when(() => room.getEventById(const EventId('exact-process-event')))
                .thenAnswer((
                  _,
                ) async {
                  if (lookup == 'error') throw const SocketException('offline');
                  if (lookup == 'timeout') return Completer<Event?>().future;
                  if (serverLookup) return incomplete;
                  if (lookup == 'cachedCiphertext') return ciphertext;
                  return lookup == 'missing' ? null : descriptor;
                });
            final trust = MockSyncEventTrust();
            when(
              () => trust.admits(
                any(),
                subDomain: 'descriptorRecovery.trust',
              ),
            ).thenAnswer((_) async => lookup != 'untrusted');
            final exactProcessor = SyncEventProcessor(
              loggingService: loggingService,
              updateNotifications: updateNotifications,
              aiConfigRepository: aiConfigRepository,
              savedTaskFiltersRepository: savedTaskFiltersRepository,
              settingsDb: settingsDb,
              journalEntityLoader: journalEntityLoader,
              documentsDirectory: tempDir,
              attachmentIndex: index.index,
              // Without a recovery the processor cannot vouch for a fetched
              // descriptor, so it must not look one up at all.
              descriptorRecovery: lookup == 'noPolicy'
                  ? null
                  : TrustedDescriptorRecovery(
                      fetcher: roomDescriptors,
                      trust: trust,
                    ),
              attachmentFetcher: index.fetcher,
            );
            const message = SyncMessage.outboxBundle(
              children: [],
              jsonPath: bundleRelativePath,
              attachmentEventId: 'exact-process-event',
            );
            when(() => event.text).thenReturn(encodeMessage(message));

            if (lookup == 'indexed' ||
                lookup == 'retained' ||
                lookup == 'cachedCiphertext' ||
                lookup == 'server' ||
                lookup == 'serverCiphertext') {
              await exactProcessor.process(
                envelope: event,
                journalDb: journalDb,
              );
              verify(
                () => aiConfigRepository.deleteConfig(
                  'exact-bundle-config',
                  fromSync: true,
                  versionStamp: any(named: 'versionStamp'),
                ),
              ).called(1);
              verify(descriptor.downloadAndDecryptAttachment).called(1);
              expect(
                index.index.findByEventId('exact-process-event')?.eventId,
                'exact-process-event',
              );
            } else if (lookup == 'timeout' || lookup == 'serverTimeout') {
              fakeAsync((async) {
                var settled = false;
                Object? failure;
                unawaited(
                  exactProcessor
                      .process(envelope: event, journalDb: journalDb)
                      .then<void>(
                        (_) => settled = true,
                        onError: (Object error, StackTrace stackTrace) {
                          failure = error;
                          settled = true;
                        },
                      ),
                );
                async.flushMicrotasks();
                async.elapse(
                  SyncTuning.attachmentDownloadTimeout -
                      const Duration(milliseconds: 1),
                );
                expect(settled, isFalse);
                async.elapse(const Duration(milliseconds: 1));
                expect(settled, isTrue);
                expect(failure, isA<PendingSyncDescriptorException>());
              });
              verifyNever(descriptor.downloadAndDecryptAttachment);
              verifyNever(
                () => aiConfigRepository.deleteConfig(
                  any(),
                  fromSync: true,
                  versionStamp: any(named: 'versionStamp'),
                ),
              );
            } else {
              final attempt = exactProcessor.process(
                envelope: event,
                journalDb: journalDb,
              );
              if (lookup == 'wrongPath' || lookup == 'serverWrongPath') {
                // The exact event exists, but it cannot satisfy this envelope.
                await attempt;
              } else if (lookup == 'noPolicy') {
                await expectLater(
                  attempt,
                  throwsA(isNot(isA<PendingSyncDescriptorException>())),
                );
                expect(
                  index.index.findByEventId('exact-process-event'),
                  isNull,
                );
              } else {
                await expectLater(
                  attempt,
                  throwsA(isA<PendingSyncDescriptorException>()),
                );
                expect(
                  index.index.findByEventId('exact-process-event'),
                  isNull,
                );
                expect(index.index.find(bundleRelativePath), isNull);
              }
              verifyNever(
                () => aiConfigRepository.deleteConfig(
                  any(),
                  fromSync: true,
                  versionStamp: any(named: 'versionStamp'),
                ),
              );
              verifyNever(descriptor.downloadAndDecryptAttachment);
            }
            if (serverLookup) {
              verify(
                () => client.getOneRoomEvent(
                  '!retained:example.org',
                  'exact-process-event',
                ),
              ).called(1);
            }
            if (indexed || lookup == 'noPolicy') {
              verifyNever(() => room.getEventById(any()));
            } else {
              verify(
                () => room.getEventById(const EventId('exact-process-event')),
              ).called(1);
            }
          },
        );
      }

      test(
        'exact manifest miss stays retryable and never falls back to a newer '
        'descriptor or an existing disk cache',
        () async {
          const bundleRelativePath = '/outbox_bundles/pending-exact.json';
          final newerManifest = <String, dynamic>{
            'version': 1,
            'entries': [
              <String, dynamic>{
                'envelope': const SyncMessage.aiConfigDelete(
                  id: 'newer-only',
                ).toJson(),
              },
            ],
          };
          final newerDescriptor = MockEvent();
          when(
            () => newerDescriptor.eventId,
          ).thenReturn(const EventId('manifest-event-newer-only'));
          when(
            () => newerDescriptor.attachmentMimetype,
          ).thenReturn('application/json');
          when(
            () => newerDescriptor.content,
          ).thenReturn({'relativePath': bundleRelativePath});
          when(newerDescriptor.downloadAndDecryptAttachment).thenAnswer(
            (_) async => MatrixFile(
              bytes: Uint8List.fromList(
                utf8.encode(jsonEncode(newerManifest)),
              ),
              name: 'newer.json',
            ),
          );
          final index = RecordedAttachmentStack()..record(newerDescriptor);
          final exactProcessor = SyncEventProcessor(
            loggingService: loggingService,
            updateNotifications: updateNotifications,
            aiConfigRepository: aiConfigRepository,
            savedTaskFiltersRepository: savedTaskFiltersRepository,
            settingsDb: settingsDb,
            journalEntityLoader: journalEntityLoader,
            documentsDirectory: tempDir,
            attachmentIndex: index.index,
            attachmentFetcher: index.fetcher,
          );
          File(
              path.join(
                tempDir.path,
                stripLeadingSlashes(bundleRelativePath),
              ),
            )
            ..parent.createSync(recursive: true)
            ..writeAsStringSync(jsonEncode(newerManifest));

          await expectLater(
            exactProcessor.resolveOutboxBundleManifestForTesting(
              bundleRelativePath,
              attachmentEventId: 'manifest-event-not-yet-indexed',
            ),
            throwsA(
              isA<FileSystemException>().having(
                (error) => error.message,
                'message',
                contains('attachment descriptor not yet available'),
              ),
            ),
          );
          verifyNever(newerDescriptor.downloadAndDecryptAttachment);
        },
      );

      test(
        'uses the injected documents directory for the bundle and its '
        'materialized journal payloads',
        () async {
          final explicitDirectory = await Directory(
            path.join(tempDir.path, 'device'),
          ).create();
          final explicitProcessor = SyncEventProcessor(
            loggingService: loggingService,
            updateNotifications: updateNotifications,
            aiConfigRepository: aiConfigRepository,
            savedTaskFiltersRepository: savedTaskFiltersRepository,
            settingsDb: settingsDb,
            journalEntityLoader: journalEntityLoader,
            documentsDirectory: explicitDirectory,
          );
          final entity = JournalEntry(
            meta: Metadata(
              id: 'isolated-entry',
              createdAt: DateTime.utc(2026, 4, 25),
              updatedAt: DateTime.utc(2026, 4, 25),
              dateFrom: DateTime.utc(2026, 4, 25),
              dateTo: DateTime.utc(2026, 4, 25),
              vectorClock: const VectorClock({'isolated-host': 1}),
            ),
            entryText: const EntryText(plainText: 'isolated payload'),
          );
          const entityRelativePath =
              '/journal/2026-04-25/isolated-entry.entry.json';
          const bundleRelativePath = '/outbox_bundles/isolated-bundle.json';
          final manifest = <String, dynamic>{
            'version': 1,
            'entries': [
              <String, dynamic>{
                'envelope': const SyncMessage.journalEntity(
                  id: 'isolated-entry',
                  jsonPath: entityRelativePath,
                  vectorClock: VectorClock({'isolated-host': 1}),
                  status: SyncEntryStatus.update,
                ).toJson(),
                'payload': entity.toJson(),
              },
            ],
          };
          final manifestFile = File(
            path.join(
              explicitDirectory.path,
              stripLeadingSlashes(bundleRelativePath),
            ),
          )..parent.createSync(recursive: true);
          manifestFile.writeAsStringSync(json.encode(manifest));

          final resolved = await explicitProcessor
              .resolveOutboxBundleManifestForTesting(bundleRelativePath);

          expect(resolved?.children, hasLength(1));
        },
      );

      test(
        'returns null when the bundle jsonPath itself escapes the documents '
        'sandbox — resolveJsonCandidateFile throws FileSystemException for '
        'the bundle path and the resolver logs invalidPath then bails before '
        'any descriptor fetch or disk read',
        () async {
          // A multi-level traversal escapes the documents dir; a single
          // `/..` would collapse back to `/` under path.normalize.
          const escapingBundlePath = '../../escape-bundle.json';

          final resolved = await processor
              .resolveOutboxBundleManifestForTesting(escapingBundlePath);

          expect(resolved, isNull);
          verify(
            () => loggingService.error(
              LogDomain.sync,
              any<Object>(that: isA<FileSystemException>()),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
              subDomain: 'processor.resolve.outboxBundle.invalidPath',
            ),
          ).called(1);
        },
      );

      test(
        'rethrows the FileSystemException from the disk-fallback read when '
        'no descriptor is registered and the manifest file does not exist — '
        'a missing-file read must propagate so the unpacker schedules a '
        'whole-bundle retry instead of acking a never-delivered bundle',
        () async {
          // The bundle path is valid (inside the sandbox) but no file was
          // ever written there, so targetFile.readAsString() throws
          // FileSystemException, which the resolver rethrows untouched.
          const bundleRelativePath = '/outbox_bundles/never-written.json';

          await expectLater(
            processor.resolveOutboxBundleManifestForTesting(bundleRelativePath),
            throwsA(isA<FileSystemException>()),
          );

          // The rethrow path does NOT log via loggingService.error — it is a
          // retriable IO condition surfaced to the caller, not a terminal
          // diagnostic.
          verifyNever(
            () => loggingService.error(
              LogDomain.sync,
              any<Object>(),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
              subDomain: any<String?>(named: 'subDomain'),
            ),
          );
        },
      );

      test(
        'returns null and logs on the parse subDomain when the manifest file '
        'on disk holds invalid JSON — a corrupt manifest must not crash the '
        'resolver; it is dropped so the surrounding retry mechanics can '
        're-deliver a clean copy',
        () async {
          const bundleRelativePath = '/outbox_bundles/corrupt.json';
          File(
              path.join(
                tempDir.path,
                stripLeadingSlashes(bundleRelativePath),
              ),
            )
            ..parent.createSync(recursive: true)
            // Not valid JSON — json.decode throws FormatException, which the
            // resolver catches (it is not a FileSystemException) and logs.
            ..writeAsStringSync('{ this is : not json, ');

          final resolved = await processor
              .resolveOutboxBundleManifestForTesting(bundleRelativePath);

          expect(resolved, isNull);
          verify(
            () => loggingService.error(
              LogDomain.sync,
              any<Object>(that: isA<FormatException>()),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
              subDomain: 'processor.resolve.outboxBundle.parse',
            ),
          ).called(1);
        },
      );

      test(
        'returns null when the manifest version does not match — receivers '
        'reject unknown wire shapes and let the surrounding retry mechanics '
        're-deliver the bundle under a forward-compatible code path instead '
        'of feeding garbage into JournalEntity.fromJson',
        () async {
          const bundleRelativePath = '/outbox_bundles/v99.json';
          final manifestFile = File(
            path.join(
              tempDir.path,
              stripLeadingSlashes(bundleRelativePath),
            ),
          )..parent.createSync(recursive: true);
          manifestFile.writeAsStringSync(
            json.encode(<String, dynamic>{
              'version': 99,
              'entries': const <Map<String, dynamic>>[],
            }),
          );

          final resolved = await processor
              .resolveOutboxBundleManifestForTesting(bundleRelativePath);

          expect(resolved, isNull);
          verify(
            () => loggingService.error(
              LogDomain.sync,
              any<Object>(
                that: isA<String>().having(
                  (msg) => msg,
                  'message',
                  contains('manifest version=99 unsupported'),
                ),
              ),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
              subDomain: 'processor.resolve.outboxBundle.unknownVersion',
            ),
          ).called(1);
        },
      );

      test(
        'aborts the whole bundle (returns null) when a SyncJournalEntity '
        'envelope has no inline payload — silently skipping the child '
        'would let the bundle ack while the entity never reaches the '
        'local DB; peers recover the missing entry via the sequence-log '
        'backfill path',
        () async {
          const bundleRelativePath = '/outbox_bundles/missing-payload.json';
          final manifestFile = File(
            path.join(
              tempDir.path,
              stripLeadingSlashes(bundleRelativePath),
            ),
          )..parent.createSync(recursive: true);
          manifestFile.writeAsStringSync(
            json.encode(<String, dynamic>{
              'version': 1,
              'entries': [
                <String, dynamic>{
                  'envelope': const SyncMessage.journalEntity(
                    id: 'orphan',
                    jsonPath: '/journal/2026-04-25/orphan.entry.json',
                    vectorClock: VectorClock({'host-A': 1}),
                    status: SyncEntryStatus.update,
                  ).toJson(),
                  // No `payload` key — this is the malformed case.
                },
              ],
            }),
          );

          final resolved = await processor
              .resolveOutboxBundleManifestForTesting(bundleRelativePath);

          expect(resolved, isNull);
          verify(
            () => loggingService.error(
              LogDomain.sync,
              any<Object>(
                that: isA<String>().having(
                  (msg) => msg,
                  'message',
                  contains('missing payload for SyncJournalEntity'),
                ),
              ),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
              subDomain: 'processor.resolve.outboxBundle.missingPayload',
            ),
          ).called(1);
        },
      );

      group('a journal entity inside the manifest', () {
        const entityPath = '/journal/2026-04-25/bundled.entry.json';

        JournalEntity entity(
          int counter,
          String text, {
          String id = 'bundled',
        }) => JournalEntry(
          meta: Metadata(
            id: id,
            createdAt: DateTime.utc(2026, 4, 25),
            updatedAt: DateTime.utc(2026, 4, 25),
            dateFrom: DateTime.utc(2026, 4, 25),
            dateTo: DateTime.utc(2026, 4, 25),
            vectorClock: VectorClock({'host-A': counter}),
          ),
          entryText: EntryText(plainText: text),
        );

        Map<String, dynamic> entry(
          int counter,
          Object? payload, {
          String id = 'bundled',
        }) => {
          'envelope': SyncMessage.journalEntity(
            id: id,
            jsonPath: entityPath,
            vectorClock: VectorClock({'host-A': counter}),
            status: SyncEntryStatus.update,
          ).toJson(),
          'payload': payload,
        };

        Future<PreparedSyncEvent?> prepare(List<Map<String, dynamic>> entries) {
          const bundlePath = '/outbox_bundles/entities.json';
          File(path.join(tempDir.path, stripLeadingSlashes(bundlePath)))
            ..parent.createSync(recursive: true)
            ..writeAsStringSync(
              json.encode({'version': 1, 'entries': entries}),
            );
          when(() => event.text).thenReturn(
            encodeMessage(
              const SyncMessage.outboxBundle(
                children: [],
                jsonPath: bundlePath,
              ),
            ),
          );
          return SyncEventProcessor(
            loggingService: loggingService,
            updateNotifications: updateNotifications,
            aiConfigRepository: aiConfigRepository,
            savedTaskFiltersRepository: savedTaskFiltersRepository,
            settingsDb: settingsDb,
            journalEntityLoader: journalEntityLoader,
            journalDb: journalDb,
          ).prepare(envelope: event);
        }

        List<JournalEntity?> entities(PreparedSyncEvent? prepared) => [
          for (final child in prepared!.resolvedOutboxBundle!.children)
            child.journalEntity,
        ];

        setUp(() {
          when(
            () => journalDb.journalEntityMapForIds(any<Iterable<String>>()),
          ).thenAnswer((_) async => {});
          when(
            () => journalEntityLoader.ensureMedia(any()),
          ).thenAnswer((_) async {});
        });

        test(
          'is prepared from memory, media included, without a file',
          () async {
            final incoming = entity(3, 'inside');

            final prepared = await prepare([entry(3, incoming.toJson())]);

            expect(entities(prepared), [incoming]);
            expect(prepared!.hasUndecodableParts, isFalse);
            verify(() => journalEntityLoader.ensureMedia(incoming)).called(1);
            expect(
              File(
                path.join(tempDir.path, stripLeadingSlashes(entityPath)),
              ).existsSync(),
              isFalse,
            );
          },
        );

        test('gives way to a stored version that covers it', () async {
          final stored = entity(9, 'canonical local');
          when(
            () => journalDb.journalEntityMapForIds(any<Iterable<String>>()),
          ).thenAnswer((_) async => {'bundled': stored});

          final prepared = await prepare([
            entry(1, <String, dynamic>{'should': 'not be read'}),
          ]);

          expect(entities(prepared), [stored]);
        });

        test(
          'older than its envelope is not applied: the bundle waits for the '
          'version the envelope names',
          () async {
            const missing = FileSystemException(
              'attachment descriptor not yet available',
            );
            when(
              () => journalEntityLoader.load(
                jsonPath: entityPath,
                incomingVectorClock: const VectorClock({'host-A': 5}),
              ),
            ).thenThrow(missing);

            await expectLater(
              prepare([entry(5, entity(4, 'stale').toJson())]),
              throwsA(same(missing)),
            );
          },
        );

        test(
          'that this build cannot read is left out for the next start, and '
          'the other children still apply',
          () async {
            final readable = entity(4, 'readable', id: 'other');

            final prepared = await prepare([
              entry(3, <String, dynamic>{'runtimeType': 'fromTheFuture'}),
              entry(4, readable.toJson(), id: 'other'),
            ]);

            expect(entities(prepared), [readable]);
            expect(prepared!.hasUndecodableParts, isTrue);
            verify(
              () => loggingService.error(
                LogDomain.sync,
                any<Object>(),
                stackTrace: any<StackTrace?>(named: 'stackTrace'),
                subDomain: 'processor.resolve.outboxBundle.payloadParse',
              ),
            ).called(1);
          },
        );
      });

      test(
        'aborts the whole bundle when an envelope.jsonPath escapes the '
        'documents sandbox — defence in depth against tampered manifests',
        () async {
          const bundleRelativePath = '/outbox_bundles/bad-path.json';
          final manifestFile = File(
            path.join(
              tempDir.path,
              stripLeadingSlashes(bundleRelativePath),
            ),
          )..parent.createSync(recursive: true);
          manifestFile.writeAsStringSync(
            json.encode(<String, dynamic>{
              'version': 1,
              'entries': [
                <String, dynamic>{
                  'envelope': const SyncMessage.journalEntity(
                    id: 'evil',
                    // Multi-level traversal escapes the documents dir;
                    // resolveJsonCandidateFile throws FileSystemException
                    // (a single `/..` collapses back to `/` under
                    // `path.normalize`, which would not escape).
                    jsonPath: '../../escape.entry.json',
                    vectorClock: VectorClock({'host-A': 1}),
                    status: SyncEntryStatus.update,
                  ).toJson(),
                  'payload': <String, dynamic>{'meta': <String, dynamic>{}},
                },
              ],
            }),
          );

          final resolved = await processor
              .resolveOutboxBundleManifestForTesting(bundleRelativePath);

          expect(resolved, isNull);
          verify(
            () => loggingService.error(
              LogDomain.sync,
              any<Object>(that: isA<FileSystemException>()),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
              subDomain: 'processor.resolve.outboxBundle.invalidEntryPath',
            ),
          ).called(1);
        },
      );

      test(
        'returns null on a malformed manifest payload (missing or '
        'non-list `entries` field) — the malformed shape never reaches '
        'the per-child loop and surrounding diagnostics fire on a '
        'distinct subDomain so the failure is greppable',
        () async {
          const bundleRelativePath = '/outbox_bundles/no-entries.json';
          File(
              path.join(
                tempDir.path,
                stripLeadingSlashes(bundleRelativePath),
              ),
            )
            ..parent.createSync(recursive: true)
            ..writeAsStringSync(
              json.encode(<String, dynamic>{'version': 1}),
            );

          final resolved = await processor
              .resolveOutboxBundleManifestForTesting(bundleRelativePath);

          expect(resolved, isNull);
          verify(
            () => loggingService.error(
              LogDomain.sync,
              any<Object>(
                that: isA<String>().having(
                  (msg) => msg,
                  'message',
                  contains('manifest missing entries array'),
                ),
              ),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
              subDomain: 'processor.resolve.outboxBundle.malformed',
            ),
          ).called(1);
        },
      );

      test(
        'silently skips malformed manifest entries (non-Map shapes, '
        'envelope JSON that does not deserialize, nested SyncOutboxBundle '
        'children) and resolves the rest — partial progress is preferable '
        'to dropping the whole bundle when the rotten entry is the only '
        'thing wrong',
        () async {
          const bundleRelativePath = '/outbox_bundles/mixed.json';
          File(
              path.join(
                tempDir.path,
                stripLeadingSlashes(bundleRelativePath),
              ),
            )
            ..parent.createSync(recursive: true)
            ..writeAsStringSync(
              json.encode(<String, dynamic>{
                'version': 1,
                'entries': [
                  // Not a map → skipped silently.
                  'not-a-map',
                  // Map but envelope is not a Map → skipped silently.
                  <String, dynamic>{'envelope': 'not-a-map'},
                  // Envelope JSON that fails SyncMessage.fromJson →
                  // captured as envelopeParse but resolution continues.
                  <String, dynamic>{
                    'envelope': <String, dynamic>{
                      'runtimeType': 'no-such-variant',
                    },
                  },
                  // Nested SyncOutboxBundle child → defensively skipped
                  // by the resolver before the unpacker even sees it.
                  <String, dynamic>{
                    'envelope': const SyncOutboxBundle(
                      children: [],
                    ).toJson(),
                  },
                  // A valid inline-only child rounds out the manifest so
                  // the resolver still produces a usable bundle instead
                  // of returning null.
                  <String, dynamic>{
                    'envelope': const SyncMessage.aiConfigDelete(
                      id: 'cfg-good',
                    ).toJson(),
                  },
                ],
              }),
            );

          final resolved = await processor
              .resolveOutboxBundleManifestForTesting(bundleRelativePath);

          expect(resolved, isNotNull);
          expect(resolved!.children, hasLength(1));
          expect(resolved.children.single, isA<SyncAiConfigDelete>());

          // The entry that did not decode marks the bundle for another
          // pass at the next start, after its good child applied.
          when(() => event.text).thenReturn(
            encodeMessage(
              const SyncOutboxBundle(
                children: [],
                jsonPath: bundleRelativePath,
              ),
            ),
          );
          final prepared = await processor.prepare(envelope: event);
          expect(prepared!.resolvedOutboxBundle!.children, hasLength(1));
          expect(prepared.hasUndecodableParts, isTrue);
          // The envelope-parse error path captured an exception under
          // its own subDomain — at least once, exactly for the rotten
          // runtimeType entry above.
          verify(
            () => loggingService.error(
              LogDomain.sync,
              any<Object>(),
              stackTrace: any<StackTrace?>(named: 'stackTrace'),
              subDomain: 'processor.resolve.outboxBundle.envelopeParse',
            ),
          ).called(2);
        },
      );
    });
  });
}
