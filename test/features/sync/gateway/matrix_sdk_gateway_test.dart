import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/config.dart';
import 'package:lotti/features/sync/gateway/matrix_sdk_gateway.dart';
import 'package:lotti/features/sync/matrix/sent_event_registry.dart';
import 'package:matrix/encryption/utils/key_verification.dart';
import 'package:matrix/matrix.dart';
// CachedStreamController is the concrete return type of
// Client.onLoginStateChanged and is not re-exported from matrix.dart.
import 'package:matrix/src/utils/cached_stream_controller.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

/// `SyncTuning.syncRoomRetention` in milliseconds, spelled out so a change
/// to the constant is a deliberate change to this test.
const int _thirtyDaysMs = 30 * 24 * 60 * 60 * 1000;

MatrixEvent _stateEvent({
  required String type,
  String stateKey = '',
  Map<String, Object?> content = const <String, Object?>{},
}) {
  return MatrixEvent.fromJson(
    <String, Object?>{
      'event_id': r'$state-event',
      'origin_server_ts': 0,
      'sender': '@tester:server',
      'type': type,
      'state_key': stateKey,
      'content': content,
    },
  );
}

/// Registers a [MockRoom] for [roomId] on the shared [client] and returns it.
MockRoom _stubRoom(MockMatrixClient client, String roomId) {
  final room = MockRoom();
  when(() => client.getRoomById(RoomId(roomId))).thenReturn(room);
  return room;
}

void main() {
  setUpAll(() {
    registerFallbackValue(
      AuthenticationUserIdentifier(user: '@user:server'),
    );
    registerFallbackValue(MockMatrixFile());
    registerFallbackValue(
      StateEvent(
        type: 'm.room.encryption',
        stateKey: '',
        content: <String, Object?>{},
      ),
    );
    registerFallbackValue(<StateEvent>[]);
  });

  late MockMatrixClient client;
  late MatrixSdkGateway gateway;
  late StreamController<({String roomId, StrippedStateEvent state})>
  roomStateController;
  late StreamController<LoginState> loginStateController;
  late StreamController<KeyVerification> keyVerificationController;
  late bool disposed;
  late SentEventRegistry sentEventRegistry;

  setUp(() {
    client = MockMatrixClient();
    roomStateController =
        StreamController<
          ({String roomId, StrippedStateEvent state})
        >.broadcast();
    loginStateController = StreamController<LoginState>.broadcast();
    keyVerificationController = StreamController<KeyVerification>.broadcast();

    when(
      () => client.onRoomState.stream,
    ).thenAnswer((_) => roomStateController.stream);
    when(
      () => client.onLoginStateChanged.stream,
    ).thenAnswer((_) => loginStateController.stream);
    when(
      () => client.onKeyVerificationRequest.stream,
    ).thenAnswer((_) => keyVerificationController.stream);
    when(() => client.dispose()).thenAnswer((_) async {});
    when(() => client.getRoomState(any())).thenAnswer(
      (_) async => [
        _stateEvent(
          type: 'm.room.encryption',
          content: const <String, Object?>{
            'algorithm': 'm.megolm.v1.aes-sha2',
          },
        ),
        _stateEvent(
          type: 'm.lotti.sync_room',
          content: const <String, Object?>{
            'version': 1,
          },
        ),
        _stateEvent(
          type: 'm.room.retention',
          content: const <String, Object?>{'max_lifetime': _thirtyDaysMs},
        ),
      ],
    );
    when(
      () => client.setRoomStateWithKey(
        any(),
        any(),
        any(),
        any(),
      ),
    ).thenAnswer((_) async => r'$state');

    disposed = false;
    sentEventRegistry = SentEventRegistry();
    gateway = MatrixSdkGateway(
      client: client,
      sentEventRegistry: sentEventRegistry,
      loginStateStream: loginStateController.stream,
      keyVerificationRequestStream: keyVerificationController.stream,
    );
  });

  tearDown(() async {
    if (!disposed) {
      await gateway.dispose();
    }
    await roomStateController.close();
    await loginStateController.close();
    await keyVerificationController.close();
  });

  test('connect checks homeserver and initialises client', () async {
    const config = MatrixConfig(
      homeServer: 'https://server',
      user: '@a:server',
      password: '',
    );
    final versions = MockGetVersionsResponse();
    when(() => client.checkHomeserver(Uri.parse(config.homeServer))).thenAnswer(
      (_) async => (null, versions, const <LoginFlow>[], null),
    );
    when(
      () => client.init(
        waitForFirstSync: false,
        waitUntilLoadCompletedLoaded: false,
      ),
    ).thenAnswer((_) async {});

    await gateway.connect(config);

    verify(
      () => client.checkHomeserver(Uri.parse(config.homeServer)),
    ).called(1);
    verify(
      () => client.init(
        waitForFirstSync: false,
        waitUntilLoadCompletedLoaded: false,
      ),
    ).called(1);
  });

  test('login delegates to client.login with password auth', () async {
    const config = MatrixConfig(
      homeServer: 'https://server',
      user: '@user:server',
      password: 'secret',
    );
    final response = MockLoginResponse();
    when(
      () => client.login(
        LoginType.mLoginPassword,
        identifier: any(named: 'identifier'),
        password: config.password,
        initialDeviceDisplayName: 'Device',
      ),
    ).thenAnswer((_) async => response);

    final result = await gateway.login(config, deviceDisplayName: 'Device');

    expect(result, response);
    verify(
      () => client.login(
        LoginType.mLoginPassword,
        identifier: any(named: 'identifier'),
        password: config.password,
        initialDeviceDisplayName: 'Device',
      ),
    ).called(1);
  });

  test('logout only calls client when session is active', () async {
    when(() => client.isLogged()).thenReturn(false);

    await gateway.logout();

    verifyNever(() => client.logout());

    when(() => client.isLogged()).thenReturn(true);
    when(() => client.logout()).thenAnswer((_) async {});

    await gateway.logout();

    verify(() => client.logout()).called(1);
  });

  test('createRoom creates a non-federated room with encryption, marker and '
      'retention', () async {
    when(
      () => client.createRoom(
        visibility: Visibility.private,
        name: 'Room',
        invite: ['@bob:server'],
        preset: CreateRoomPreset.trustedPrivateChat,
        creationContent: any(named: 'creationContent'),
        initialState: any(named: 'initialState'),
      ),
    ).thenAnswer((_) async => '!room:server');

    final roomId = await gateway.createRoom(
      name: 'Room',
      inviteUserIds: ['@bob:server'],
    );

    expect(roomId, '!room:server');
    final captured = verify(
      () => client.createRoom(
        visibility: Visibility.private,
        name: 'Room',
        invite: ['@bob:server'],
        preset: CreateRoomPreset.trustedPrivateChat,
        creationContent: captureAny(named: 'creationContent'),
        initialState: captureAny(named: 'initialState'),
      ),
    ).captured;
    final creationContent = captured[0] as Map<String, Object?>;
    final initialState = captured[1] as List<StateEvent>;

    expect(creationContent, {'m.federate': false});
    final types = initialState.map((event) => event.type).toSet();
    expect(types, contains('m.room.encryption'));
    expect(types, contains('m.lotti.sync_room'));
    expect(
      initialState
          .firstWhere((event) => event.type == 'm.room.retention')
          .content,
      {'max_lifetime': _thirtyDaysMs},
    );

    final encryption = initialState
        .firstWhere((event) => event.type == 'm.room.encryption')
        .content;
    expect(encryption['algorithm'], 'm.megolm.v1.aes-sha2');
    verify(() => client.getRoomState('!room:server')).called(1);
    verifyNever(
      () => client.setRoomStateWithKey(
        any(),
        any(),
        any(),
        any(),
      ),
    );
  });

  test('findSyncRoom picks the joined sync room with the newest event, '
      'ignoring rooms without the marker, and finds none in an account '
      'without one', () async {
    GetRoomEventsResponse latestAt(int? millis) => GetRoomEventsResponse(
      start: 's',
      chunk: [
        if (millis != null)
          MatrixEvent(
            type: 'm.room.message',
            content: const <String, Object?>{},
            senderId: const UserId('@user:server'),
            eventId: EventId('\$e$millis'),
            originServerTs: DateTime.fromMillisecondsSinceEpoch(millis),
          ),
      ],
    );
    when(() => client.getJoinedRooms()).thenAnswer(
      (_) async => [
        '!plain:server',
        '!old:server',
        '!new:server',
        '!empty:server',
      ],
    );
    when(
      () => client.getRoomStateWithKey(
        '!plain:server',
        'm.lotti.sync_room',
        '',
      ),
    ).thenThrow(
      MatrixException.fromJson(const {
        'errcode': 'M_NOT_FOUND',
        'error': 'Event not found.',
      }),
    );
    for (final roomId in ['!old:server', '!new:server', '!empty:server']) {
      when(
        () => client.getRoomStateWithKey(roomId, 'm.lotti.sync_room', ''),
      ).thenAnswer((_) async => const <String, Object?>{'version': 1});
    }
    when(
      () => client.getRoomEvents('!old:server', Direction.b, limit: 1),
    ).thenAnswer((_) async => latestAt(1000));
    when(
      () => client.getRoomEvents('!new:server', Direction.b, limit: 1),
    ).thenAnswer((_) async => latestAt(5000));
    when(
      () => client.getRoomEvents('!empty:server', Direction.b, limit: 1),
    ).thenAnswer((_) async => latestAt(null));

    expect(await gateway.findSyncRoom(), '!new:server');
    verifyNever(
      () => client.getRoomEvents('!plain:server', Direction.b, limit: 1),
    );

    when(() => client.getJoinedRooms()).thenAnswer((_) async => []);
    expect(await gateway.findSyncRoom(), isNull);

    // Any other failure fails the lookup rather than passing a room over.
    when(
      () => client.getJoinedRooms(),
    ).thenAnswer((_) async => ['!plain:server']);
    when(
      () => client.getRoomStateWithKey(
        '!plain:server',
        'm.lotti.sync_room',
        '',
      ),
    ).thenThrow(
      MatrixException.fromJson(const {
        'errcode': 'M_LIMIT_EXCEEDED',
        'error': 'Too many requests',
      }),
    );
    await expectLater(gateway.findSyncRoom(), throwsA(isA<MatrixException>()));
  });

  test('joinRoom delegates to client', () async {
    when(
      () => client.joinRoom('!room:server'),
    ).thenAnswer((_) async => '!room');

    await gateway.joinRoom('!room:server');

    verify(() => client.joinRoom('!room:server')).called(1);
  });

  test('keyVerificationRequests forwards the injected stream', () async {
    final requests = <KeyVerification>[];
    final sub = gateway.keyVerificationRequests.listen(requests.add);

    final verification = MockKeyVerification();
    keyVerificationController.add(verification);
    await pumpEventQueue();

    expect(requests, [verification]);
    await sub.cancel();
  });

  test('getRoomById proxies to client', () {
    final room = _stubRoom(client, '!room:server');

    expect(gateway.getRoomById('!room:server'), room);
  });

  test('client getter exposes the underlying matrix client', () {
    expect(gateway.client, same(client));
  });

  test('loginStateChanges exposes the injected login state stream', () async {
    final expectation = expectLater(
      gateway.loginStateChanges,
      emitsInOrder(<LoginState>[
        LoginState.loggedIn,
        LoginState.loggedOut,
      ]),
    );

    loginStateController
      ..add(LoginState.loggedIn)
      ..add(LoginState.loggedOut);

    await expectation;
  });

  test(
    'loginStateChanges falls back to client stream when none injected',
    () async {
      // No loginStateStream injected, so the getter must read from
      // client.onLoginStateChanged.stream.
      final clientLoginStates = CachedStreamController<LoginState>();
      addTearDown(clientLoginStates.close);
      when(() => client.onLoginStateChanged).thenReturn(clientLoginStates);

      final fallbackGateway = MatrixSdkGateway(
        client: client,
        sentEventRegistry: sentEventRegistry,
        keyVerificationRequestStream: keyVerificationController.stream,
      );
      addTearDown(fallbackGateway.dispose);

      final expectation = expectLater(
        fallbackGateway.loginStateChanges,
        emits(LoginState.loggedIn),
      );

      clientLoginStates.add(LoginState.loggedIn);

      await expectation;
    },
  );

  test('changePassword forwards old and new passwords to client', () async {
    when(
      () => client.changePassword('new-pass', oldPassword: 'old-pass'),
    ).thenAnswer((_) async {});

    await gateway.changePassword(
      oldPassword: 'old-pass',
      newPassword: 'new-pass',
    );

    verify(
      () => client.changePassword('new-pass', oldPassword: 'old-pass'),
    ).called(1);
  });

  test('currentDeviceId reflects the client session', () {
    when(() => client.deviceID).thenReturn(const DeviceId('DEVICE_A'));
    expect(gateway.currentDeviceId, 'DEVICE_A');
  });

  test('getDevices returns the server inventory, empty when the endpoint '
      'yields null', () async {
    final device = Device(deviceId: 'DEVICE_A', displayName: 'Laptop');
    when(() => client.getDevices()).thenAnswer((_) async => [device]);
    expect(await gateway.getDevices(), [device]);

    when(() => client.getDevices()).thenAnswer((_) async => null);
    expect(await gateway.getDevices(), isEmpty);
  });

  test('deleteDevice forwards the device id and auth payload', () async {
    final auth = AuthenticationPassword(
      password: 'secret',
      identifier: AuthenticationUserIdentifier(user: '@user:server'),
    );
    when(
      () => client.deleteDevice('DEVICE_B', auth: auth),
    ).thenAnswer((_) async {});

    await gateway.deleteDevice('DEVICE_B', auth: auth);

    verify(() => client.deleteDevice('DEVICE_B', auth: auth)).called(1);
  });

  test('createRoom does not rely on immediate room snapshot', () async {
    when(
      () => client.createRoom(
        visibility: Visibility.private,
        name: 'Room',
        invite: <String>[],
        preset: CreateRoomPreset.trustedPrivateChat,
        creationContent: any(named: 'creationContent'),
        initialState: any(named: 'initialState'),
      ),
    ).thenAnswer((_) async => '!room:server');

    final roomId = await gateway.createRoom(
      name: 'Room',
      inviteUserIds: [],
    );

    expect(roomId, '!room:server');
    verifyNever(() => client.getRoomById(RoomId(any<String>())));
    verify(() => client.getRoomState('!room:server')).called(1);
  });

  test('createRoom backfills encryption state when missing', () async {
    when(
      () => client.createRoom(
        visibility: Visibility.private,
        name: 'Room',
        invite: <String>[],
        preset: CreateRoomPreset.trustedPrivateChat,
        creationContent: any(named: 'creationContent'),
        initialState: any(named: 'initialState'),
      ),
    ).thenAnswer((_) async => '!room:server');
    when(() => client.getRoomState('!room:server')).thenAnswer(
      (_) async => [
        _stateEvent(
          type: 'm.lotti.sync_room',
          content: const <String, Object?>{'version': 1},
        ),
        _stateEvent(
          type: 'm.room.retention',
          content: const <String, Object?>{'max_lifetime': _thirtyDaysMs},
        ),
      ],
    );

    final roomId = await gateway.createRoom(
      name: 'Room',
      inviteUserIds: [],
    );

    expect(roomId, '!room:server');
    verify(
      () => client.setRoomStateWithKey(
        '!room:server',
        'm.room.encryption',
        '',
        const <String, Object?>{'algorithm': 'm.megolm.v1.aes-sha2'},
      ),
    ).called(1);
    verifyNever(
      () => client.setRoomStateWithKey(
        '!room:server',
        'm.lotti.sync_room',
        '',
        any(),
      ),
    );
  });

  test('createRoom backfills sync marker state when missing', () async {
    when(
      () => client.createRoom(
        visibility: Visibility.private,
        name: 'Room',
        invite: <String>[],
        preset: CreateRoomPreset.trustedPrivateChat,
        creationContent: any(named: 'creationContent'),
        initialState: any(named: 'initialState'),
      ),
    ).thenAnswer((_) async => '!room:server');
    when(() => client.getRoomState('!room:server')).thenAnswer(
      (_) async => [
        _stateEvent(
          type: 'm.room.encryption',
          content: const <String, Object?>{
            'algorithm': 'm.megolm.v1.aes-sha2',
          },
        ),
        _stateEvent(
          type: 'm.room.retention',
          content: const <String, Object?>{'max_lifetime': _thirtyDaysMs},
        ),
      ],
    );

    final roomId = await gateway.createRoom(
      name: 'Room',
      inviteUserIds: [],
    );

    expect(roomId, '!room:server');
    verify(
      () => client.setRoomStateWithKey(
        '!room:server',
        'm.lotti.sync_room',
        '',
        const <String, Object?>{'version': 1},
      ),
    ).called(1);
    verifyNever(
      () => client.setRoomStateWithKey(
        '!room:server',
        'm.room.encryption',
        '',
        any(),
      ),
    );
  });

  test('createRoom backfills the retention policy when missing', () async {
    when(
      () => client.createRoom(
        visibility: Visibility.private,
        name: 'Room',
        invite: <String>[],
        preset: CreateRoomPreset.trustedPrivateChat,
        creationContent: any(named: 'creationContent'),
        initialState: any(named: 'initialState'),
      ),
    ).thenAnswer((_) async => '!room:server');
    when(() => client.getRoomState('!room:server')).thenAnswer(
      (_) async => [
        _stateEvent(
          type: 'm.room.encryption',
          content: const <String, Object?>{
            'algorithm': 'm.megolm.v1.aes-sha2',
          },
        ),
        _stateEvent(
          type: 'm.lotti.sync_room',
          content: const <String, Object?>{'version': 1},
        ),
      ],
    );

    await gateway.createRoom(name: 'Room', inviteUserIds: []);

    verify(
      () => client.setRoomStateWithKey(
        '!room:server',
        'm.room.retention',
        '',
        const <String, Object?>{'max_lifetime': _thirtyDaysMs},
      ),
    ).called(1);
  });

  test(
    'ensureRoomRetention gives an existing room without a policy its TTL',
    () async {
      when(() => client.getRoomState('!old:server')).thenAnswer(
        (_) async => [
          _stateEvent(
            type: 'm.room.encryption',
            content: const <String, Object?>{
              'algorithm': 'm.megolm.v1.aes-sha2',
            },
          ),
        ],
      );

      expect(await gateway.ensureRoomRetention('!old:server'), isTrue);

      verify(
        () => client.setRoomStateWithKey(
          '!old:server',
          'm.room.retention',
          '',
          const <String, Object?>{'max_lifetime': _thirtyDaysMs},
        ),
      ).called(1);
    },
  );

  test('ensureRoomRetention leaves a policy the room already has', () async {
    when(() => client.getRoomState('!kept:server')).thenAnswer(
      (_) async => [
        _stateEvent(
          type: 'm.room.retention',
          content: const <String, Object?>{'max_lifetime': 604800000},
        ),
      ],
    );

    expect(await gateway.ensureRoomRetention('!kept:server'), isFalse);

    verifyNever(
      () => client.setRoomStateWithKey(any(), any(), any(), any()),
    );
  });

  test('sendText throws when room.sendEvent returns null', () async {
    final room = _stubRoom(client, '!room:server');
    when(() => room.sendEvent(any())).thenAnswer((_) async => null);

    expect(
      () => gateway.sendText(roomId: '!room:server', message: 'hi'),
      throwsException,
    );
  });

  test('sendText returns event id when successful', () async {
    final room = _stubRoom(client, '!room:server');
    when(() => room.sendEvent(any()))
        .thenAnswer((_) async => const EventId('event'));

    final eventId = await gateway.sendText(
      roomId: '!room:server',
      message: 'hi',
    );

    expect(eventId, 'event');
  });

  test('sendText registers event ID in sent registry', () async {
    final room = _stubRoom(client, '!room:server');
    when(() => room.sendEvent(any()))
        .thenAnswer((_) async => const EventId(r'$text-evt'));

    await gateway.sendText(roomId: '!room:server', message: 'hi');

    expect(sentEventRegistry.consume(r'$text-evt'), isTrue);
  });

  test('sendFile throws when matrix SDK returns null id', () async {
    final room = _stubRoom(client, '!room:server');
    when(() => room.sendFileEvent(any())).thenAnswer((_) async => null);

    expect(
      () => gateway.sendFile(
        roomId: '!room:server',
        file: MockMatrixFile(),
      ),
      throwsException,
    );
  });

  test('sendFile supports extra content payloads', () async {
    final room = _stubRoom(client, '!room:server');
    when(
      () => room.sendFileEvent(any(), extraContent: any(named: 'extraContent')),
    ).thenAnswer((_) async => const EventId('file'));

    final eventId = await gateway.sendFile(
      roomId: '!room:server',
      file: MockMatrixFile(),
      extraContent: {'foo': 'bar'},
    );

    expect(eventId, 'file');
  });

  test(
    'sendFile omits extraContent and registers id on the default path',
    () async {
      final room = _stubRoom(client, '!room:server');
      // Stub only the no-extraContent overload; the impl must call this form
      // (and not pass `extraContent:`) when the named param is null.
      when(() => room.sendFileEvent(any()))
          .thenAnswer((_) async => const EventId(r'$plain'));

      final eventId = await gateway.sendFile(
        roomId: '!room:server',
        file: MockMatrixFile(),
      );

      expect(eventId, r'$plain');
      verify(() => room.sendFileEvent(any())).called(1);
      verifyNever(
        () =>
            room.sendFileEvent(any(), extraContent: any(named: 'extraContent')),
      );
      expect(sentEventRegistry.consume(r'$plain'), isTrue);
    },
  );

  test('sendFile registers event ID in sent registry', () async {
    final room = _stubRoom(client, '!room:server');
    when(
      () => room.sendFileEvent(any(), extraContent: any(named: 'extraContent')),
    ).thenAnswer((_) async => const EventId(r'$file-evt'));

    await gateway.sendFile(
      roomId: '!room:server',
      file: MockMatrixFile(),
      extraContent: {'foo': 'bar'},
    );

    expect(sentEventRegistry.consume(r'$file-evt'), isTrue);
  });

  test('keyVerificationRequests proxies the underlying stream', () async {
    final verification = MockKeyVerification();
    final expectation = expectLater(
      gateway.keyVerificationRequests,
      emits(verification),
    );

    keyVerificationController.add(verification);
    await expectation;
  });

  test('startKeyVerification delegates to device implementation', () async {
    final device = MockDeviceKeys();
    final verification = MockKeyVerification();
    when(device.startVerification).thenAnswer((_) async => verification);

    final result = await gateway.startKeyVerification(device);

    expect(result, verification);
  });

  test('unverifiedDevices spans every cached user, own and foreign', () {
    final verifiedDevice = MockDeviceKeys();
    when(() => verifiedDevice.verified).thenReturn(true);
    final unverifiedDevice = MockDeviceKeys();
    when(() => unverifiedDevice.verified).thenReturn(false);
    // Legacy pairing runs one Matrix user per device: a peer user's
    // unverified device must keep gating sends.
    final foreignDevice = MockDeviceKeys();
    when(() => foreignDevice.verified).thenReturn(false);

    final deviceList = MockDeviceKeysList();
    when(() => deviceList.deviceKeys).thenReturn({
      'one': verifiedDevice,
      'two': unverifiedDevice,
    });
    final foreignList = MockDeviceKeysList();
    when(() => foreignList.deviceKeys).thenReturn({'three': foreignDevice});

    when(() => client.userDeviceKeys).thenReturn({
      '@user:server': deviceList,
      '@peer:server': foreignList,
    });

    final devices = gateway.unverifiedDevices();

    expect(devices, [unverifiedDevice, foreignDevice]);
  });

  test('dispose disposes the client it owns', () async {
    when(() => client.dispose()).thenAnswer((_) async {});

    await gateway.dispose();
    disposed = true;

    verify(() => client.dispose()).called(1);
  });

  test('setRoomState writes the state event as given', () async {
    when(
      () => client.setRoomStateWithKey(any(), any(), any(), any()),
    ).thenAnswer((_) async => r'$event');

    await gateway.setRoomState(
      roomId: '!room:server',
      eventType: 'com.lotti.sync.provisioning.rotation',
      stateKey: 'bundle-1',
      content: const {'challenge': 'c'},
    );

    verify(
      () => client.setRoomStateWithKey(
        '!room:server',
        'com.lotti.sync.provisioning.rotation',
        'bundle-1',
        const {'challenge': 'c'},
      ),
    ).called(1);
  });
}
