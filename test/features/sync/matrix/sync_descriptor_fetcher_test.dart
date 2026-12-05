import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/sync/matrix/sync_descriptor_fetcher.dart';
import 'package:matrix/matrix.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  const roomId = '!room:example.org';
  const eventId = r'$descriptor';
  late MockRoom room;
  late MockMatrixClient client;
  late MockEncryption encryption;
  late MatrixDescriptorFetcher fetcher;

  setUpAll(() => registerFallbackValue(MockEvent()));

  /// A cached descriptor event as the SDK hands it back.
  MockEvent descriptor({
    String type = EventTypes.Message,
    Map<String, dynamic> content = const {'relativePath': '/images/a.json'},
  }) {
    final event = MockEvent();
    when(() => event.type).thenReturn(type);
    when(() => event.eventId).thenReturn(const EventId(eventId));
    when(() => event.roomId).thenReturn(const RoomId(roomId));
    when(() => event.content).thenReturn(content);
    return event;
  }

  /// What the homeserver answers a direct event lookup with.
  MatrixEvent remote({String? wireRoomId = roomId, String id = eventId}) =>
      MatrixEvent(
        content: {'relativePath': '/images/a.json'},
        type: EventTypes.Message,
        eventId: EventId(id),
        senderId: const UserId('@alice:example.org'),
        originServerTs: DateTime(2026),
        roomId: wireRoomId == null ? null : RoomId(wireRoomId),
      );

  setUp(() {
    room = MockRoom();
    client = MockMatrixClient();
    encryption = MockEncryption();
    when(() => room.id).thenReturn(const RoomId(roomId));
    when(() => room.client).thenReturn(client);
    when(() => client.encryption).thenReturn(encryption);
    fetcher = MatrixDescriptorFetcher(
      resolveRoom: (id) => id == roomId ? room : null,
    );
  });

  test('a room this client does not hold answers none without asking '
      'the SDK', () async {
    final lookup = await fetcher.fetch(
      roomId: '!elsewhere:example.org',
      eventId: eventId,
    );

    expect(lookup, same(SyncDescriptorLookup.none));
    verifyNever(() => room.getEventById(any()));
  });

  test('a complete cached descriptor is returned without a server '
      'round trip', () async {
    final cached = descriptor();
    when(() => room.getEventById(const EventId(eventId)))
        .thenAnswer((_) async => cached);

    final lookup = await fetcher.fetch(roomId: roomId, eventId: eventId);

    expect(lookup.descriptor, same(cached));
    expect(lookup.source, 'cacheOrServer');
    verifyNever(() => client.getOneRoomEvent(any(), any()));
    verifyNever(() => encryption.decryptRoomEvent(any()));
  });

  test('a cache miss stays a miss: a null from the SDK is not followed by '
      'a server fetch', () async {
    when(() => room.getEventById(const EventId(eventId)))
        .thenAnswer((_) async => null);

    final lookup = await fetcher.fetch(roomId: roomId, eventId: eventId);

    expect(lookup.descriptor, isNull);
    expect(lookup.source, 'cacheOrServer');
    verifyNever(() => client.getOneRoomEvent(any(), any()));
  });

  group('a cached plaintext descriptor without relativePath', () {
    setUp(() {
      when(
        () => room.getEventById(const EventId(eventId)),
      ).thenAnswer((_) async => descriptor(content: const {}));
    });

    test('is replaced by the server copy, bound to this room', () async {
      when(
        () => client.getOneRoomEvent(roomId, eventId),
      ).thenAnswer((_) async => remote(wireRoomId: null));

      final lookup = await fetcher.fetch(roomId: roomId, eventId: eventId);

      expect(lookup.source, 'server');
      expect(lookup.descriptor, isA<Event>());
      expect(lookup.descriptor!.eventId, eventId);
      expect(lookup.descriptor!.room, same(room));
      expect(lookup.descriptor!.content['relativePath'], '/images/a.json');
    });

    test('rejects a server copy that names another room', () async {
      when(
        () => client.getOneRoomEvent(roomId, eventId),
      ).thenAnswer((_) async => remote(wireRoomId: '!other:example.org'));

      final lookup = await fetcher.fetch(roomId: roomId, eventId: eventId);

      expect(lookup.source, 'server');
      expect(lookup.descriptor, isNull);
    });

    test('rejects a server copy with another event id', () async {
      when(
        () => client.getOneRoomEvent(roomId, eventId),
      ).thenAnswer((_) async => remote(id: r'$someone-else'));

      final lookup = await fetcher.fetch(roomId: roomId, eventId: eventId);

      expect(lookup.descriptor, isNull);
    });

    test('propagates a server failure for the caller to classify', () {
      when(
        () => client.getOneRoomEvent(roomId, eventId),
      ).thenThrow(const SocketException('offline'));

      expect(
        fetcher.fetch(roomId: roomId, eventId: eventId),
        throwsA(isA<SocketException>()),
      );
    });
  });

  group('ciphertext', () {
    late MockEvent ciphertext;
    late MockEvent plaintext;

    setUp(() {
      ciphertext = descriptor(type: EventTypes.Encrypted, content: const {});
      plaintext = descriptor();
      when(
        () => room.getEventById(const EventId(eventId)),
      ).thenAnswer((_) async => ciphertext);
    });

    test('from the cache is decrypted before it is judged', () async {
      when(
        () => encryption.decryptRoomEvent(ciphertext),
      ).thenAnswer((_) async => plaintext);

      final lookup = await fetcher.fetch(roomId: roomId, eventId: eventId);

      expect(lookup.descriptor, same(plaintext));
      expect(lookup.source, 'cacheOrServer');
      verifyNever(() => client.getOneRoomEvent(any(), any()));
    });

    test('that still will not decrypt is returned as it is, not fetched '
        'again', () async {
      when(
        () => encryption.decryptRoomEvent(ciphertext),
      ).thenAnswer((_) async => ciphertext);

      final lookup = await fetcher.fetch(roomId: roomId, eventId: eventId);

      // Encrypted is not Message, so the server is not asked for a copy.
      expect(lookup.descriptor, same(ciphertext));
      verifyNever(() => client.getOneRoomEvent(any(), any()));
    });

    test('stays ciphertext when the client has no encryption', () async {
      when(() => client.encryption).thenReturn(null);

      final lookup = await fetcher.fetch(roomId: roomId, eventId: eventId);

      expect(lookup.descriptor, same(ciphertext));
    });

    test('from the server is decrypted too', () async {
      when(
        () => room.getEventById(const EventId(eventId)),
      ).thenAnswer((_) async => descriptor(content: const {}));
      when(
        () => client.getOneRoomEvent(roomId, eventId),
      ).thenAnswer((_) async => remote()..type = EventTypes.Encrypted);
      when(
        () => encryption.decryptRoomEvent(any()),
      ).thenAnswer((_) async => plaintext);

      final lookup = await fetcher.fetch(roomId: roomId, eventId: eventId);

      expect(lookup.source, 'server');
      expect(lookup.descriptor, same(plaintext));
      final decrypted =
          verify(
                () => encryption.decryptRoomEvent(captureAny()),
              ).captured.single
              as Event;
      expect(decrypted.eventId, eventId);
      expect(decrypted.type, EventTypes.Encrypted);
    });
  });

  group('memo', () {
    test('a descriptor that decrypted is served from memory next time, so '
        'a download after recovery costs no second lookup', () async {
      final cached = descriptor();
      when(() => room.getEventById(const EventId(eventId)))
          .thenAnswer((_) async => cached);

      final first = await fetcher.fetch(roomId: roomId, eventId: eventId);
      final second = await fetcher.fetch(roomId: roomId, eventId: eventId);

      expect(first.source, 'cacheOrServer');
      expect(second.source, 'memo');
      expect(second.descriptor, same(cached));
      verify(() => room.getEventById(const EventId(eventId))).called(1);
    });

    test('ciphertext is never remembered: its key may arrive later', () async {
      final ciphertext = descriptor(
        type: EventTypes.Encrypted,
        content: const {},
      );
      when(
        () => room.getEventById(const EventId(eventId)),
      ).thenAnswer((_) async => ciphertext);
      when(
        () => encryption.decryptRoomEvent(ciphertext),
      ).thenAnswer((_) async => ciphertext);

      await fetcher.fetch(roomId: roomId, eventId: eventId);
      final again = await fetcher.fetch(roomId: roomId, eventId: eventId);

      expect(again.source, 'cacheOrServer');
      verify(() => room.getEventById(const EventId(eventId))).called(2);
    });

    test('a miss is not remembered either', () async {
      when(() => room.getEventById(const EventId(eventId)))
          .thenAnswer((_) async => null);

      await fetcher.fetch(roomId: roomId, eventId: eventId);
      await fetcher.fetch(roomId: roomId, eventId: eventId);

      verify(() => room.getEventById(const EventId(eventId))).called(2);
    });

    test(
      'holds at most memoCapacity descriptors, the oldest going first',
      () async {
        final small = MatrixDescriptorFetcher(
          resolveRoom: (_) => room,
          memoCapacity: 1,
        );
        const other = r'$other';
        when(() => room.getEventById(const EventId(eventId))).thenAnswer(
          (_) async => descriptor(),
        );
        when(() => room.getEventById(const EventId(other)))
            .thenAnswer((_) async {
              final e = descriptor();
              when(() => e.eventId).thenReturn(const EventId(other));
              return e;
            });

        await small.fetch(roomId: roomId, eventId: eventId);
        await small.fetch(roomId: roomId, eventId: other);
        // The other descriptor took the one slot: the first is looked up
        // again, and then holds the slot in its turn.
        final evicted = await small.fetch(roomId: roomId, eventId: eventId);
        final remembered = await small.fetch(roomId: roomId, eventId: eventId);

        expect(evicted.source, 'cacheOrServer');
        expect(remembered.source, 'memo');
        verify(() => room.getEventById(const EventId(eventId))).called(2);
        verify(() => room.getEventById(const EventId(other))).called(1);
      },
    );
  });

  test('forClient resolves rooms through the client', () async {
    when(() => client.getRoomById(const RoomId(roomId))).thenReturn(room);
    when(() => client.getRoomById(const RoomId('!elsewhere:example.org')))
        .thenReturn(null);
    final cached = descriptor();
    when(() => room.getEventById(const EventId(eventId)))
        .thenAnswer((_) async => cached);
    final onClient = MatrixDescriptorFetcher.forClient(client);

    final found = await onClient.fetch(roomId: roomId, eventId: eventId);
    final missing = await onClient.fetch(
      roomId: '!elsewhere:example.org',
      eventId: eventId,
    );

    expect(found.descriptor, same(cached));
    expect(missing, same(SyncDescriptorLookup.none));
  });
}
