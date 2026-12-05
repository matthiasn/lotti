import 'dart:async';

import 'package:lotti/classes/config.dart';
import 'package:lotti/features/sync/gateway/matrix_sync_gateway.dart';
import 'package:lotti/features/sync/matrix/sent_event_registry.dart';
import 'package:lotti/features/sync/tuning.dart';
import 'package:matrix/encryption/utils/key_verification.dart';
import 'package:matrix/matrix.dart';

/// Production [MatrixSyncGateway] backed by the `matrix` SDK [Client].
///
/// Thin adapter: each method delegates to the SDK and adds only the
/// sync-specific glue — creating sync rooms non-federated and stamped with the
/// `m.lotti.sync_room`, encryption and retention state events, and registering
/// every event id it sends in the
/// [SentEventRegistry] so the inbound pipeline can recognise and skip its own
/// echoes. Owns the [Client] lifecycle and disposes it in [dispose].
class MatrixSdkGateway implements MatrixSyncGateway {
  /// Creates a new [MatrixSdkGateway].
  ///
  /// The gateway assumes ownership of the provided [_client] instance and will
  /// call [Client.dispose] during [dispose]. Callers must not dispose the
  /// client separately once it is passed here.
  new({
    required this._client,
    required this._sentEventRegistry,
    this._loginStateStream,
    Stream<KeyVerification>? keyVerificationRequestStream,
  }) : _keyVerificationRequests = keyVerificationRequestStream;

  static const _roomEncryptionType = 'm.room.encryption';
  static const _syncRoomStateType = 'm.lotti.sync_room';
  static const _roomRetentionType = 'm.room.retention';

  /// The sync room's retention policy: a homeserver with retention enabled
  /// purges events older than [SyncTuning.syncRoomRetention].
  static final Map<String, Object?> _retentionPolicy = <String, Object?>{
    'max_lifetime': SyncTuning.syncRoomRetention.inMilliseconds,
  };

  final Client _client;
  final SentEventRegistry _sentEventRegistry;

  final Stream<LoginState>? _loginStateStream;
  final Stream<KeyVerification>? _keyVerificationRequests;

  @override
  Client get client => _client;

  @override
  Future<void> connect(MatrixConfig config) async {
    await _client.checkHomeserver(Uri.parse(config.homeServer));
    await _client.init(
      waitForFirstSync: false,
      waitUntilLoadCompletedLoaded: false,
    );
  }

  @override
  Future<LoginResponse?> login(
    MatrixConfig config, {
    String? deviceDisplayName,
  }) async {
    return _client.login(
      LoginType.mLoginPassword,
      identifier: AuthenticationUserIdentifier(user: config.user),
      password: config.password,
      initialDeviceDisplayName: deviceDisplayName,
    );
  }

  @override
  Future<void> logout() async {
    if (_client.isLogged()) {
      await _client.logout();
    }
  }

  @override
  Stream<LoginState> get loginStateChanges =>
      _loginStateStream ?? _client.onLoginStateChanged.stream;

  @override
  Future<String> createRoom({
    required String name,
    List<String>? inviteUserIds,
  }) async {
    final roomId = await _client.createRoom(
      visibility: Visibility.private,
      name: name,
      invite: inviteUserIds,
      preset: CreateRoomPreset.trustedPrivateChat,
      // Every event stays local to the homeserver, which is what lets its
      // purge reclaim them.
      creationContent: const <String, Object?>{'m.federate': false},
      initialState: [
        StateEvent(
          type: _roomEncryptionType,
          stateKey: '',
          content: <String, Object?>{
            'algorithm': 'm.megolm.v1.aes-sha2',
          },
        ),
        StateEvent(
          type: _syncRoomStateType,
          stateKey: '',
          content: <String, Object?>{
            'version': 1,
          },
        ),
        StateEvent(
          type: _roomRetentionType,
          stateKey: '',
          content: _retentionPolicy,
        ),
      ],
    );

    await _ensureRequiredRoomState(roomId);
    return roomId;
  }

  /// Some homeservers ignore parts of `initial_state`, so what a sync room
  /// needs is checked on the created room and sent when missing.
  Future<void> _ensureRequiredRoomState(String roomId) async {
    final stateEvents = await _client.getRoomState(roomId);
    final hasEncryptionState = _hasState(stateEvents, _roomEncryptionType);
    final hasSyncMarkerState = _hasState(stateEvents, _syncRoomStateType);

    if (!hasEncryptionState) {
      await _client.setRoomStateWithKey(
        roomId,
        _roomEncryptionType,
        '',
        const <String, Object?>{
          'algorithm': 'm.megolm.v1.aes-sha2',
        },
      );
    }

    if (!hasSyncMarkerState) {
      await _client.setRoomStateWithKey(
        roomId,
        _syncRoomStateType,
        '',
        const <String, Object?>{
          'version': 1,
        },
      );
    }

    await _setRetentionUnlessPresent(roomId, stateEvents);
  }

  @override
  Future<String?> findSyncRoom() async {
    String? newest;
    var newestAt = -1;
    for (final roomId in await _client.getJoinedRooms()) {
      try {
        await _client.getRoomStateWithKey(roomId, _syncRoomStateType, '');
      } on MatrixException catch (error) {
        // Only an absent marker means "not a sync room"; anything else —
        // a rate limit, a server error — fails the lookup rather than
        // passing over the room the account's devices use.
        if (error.errcode == 'M_NOT_FOUND') continue;
        rethrow;
      }
      final latest = await _client.getRoomEvents(
        roomId,
        Direction.b,
        limit: 1,
      );
      final at = latest.chunk.isEmpty
          ? 0
          : latest.chunk.first.originServerTs.millisecondsSinceEpoch;
      if (at > newestAt) {
        newest = roomId;
        newestAt = at;
      }
    }
    return newest;
  }

  @override
  Future<bool> ensureRoomRetention(String roomId) async =>
      _setRetentionUnlessPresent(roomId, await _client.getRoomState(roomId));

  Future<bool> _setRetentionUnlessPresent(
    String roomId,
    List<MatrixEvent> stateEvents,
  ) async {
    if (_hasState(stateEvents, _roomRetentionType)) return false;
    await _client.setRoomStateWithKey(
      roomId,
      _roomRetentionType,
      '',
      _retentionPolicy,
    );
    return true;
  }

  static bool _hasState(List<MatrixEvent> stateEvents, String type) =>
      stateEvents.any((event) => event.type == type && event.stateKey == '');

  @override
  Future<void> joinRoom(String roomId) async {
    await _client.joinRoom(roomId);
  }

  @override
  Future<void> setRoomState({
    required String roomId,
    required String eventType,
    required String stateKey,
    required Map<String, Object?> content,
  }) async {
    await _client.setRoomStateWithKey(roomId, eventType, stateKey, content);
  }

  @override
  Room? getRoomById(String roomId) => _client.getRoomById(RoomId(roomId));

  @override
  Future<String> sendText({
    required String roomId,
    required String message,
    String? messageType,
    bool parseCommands = false,
    bool parseMarkdown = false,
    bool displayPendingEvent = true,
  }) async {
    final room = _client.getRoomById(RoomId(roomId));
    final content = <String, dynamic>{
      'msgtype': messageType ?? MessageTypes.Text,
      'body': message,
    };

    final eventId = await room?.sendEvent(
      content,
      displayPendingEvent: displayPendingEvent,
    );
    if (eventId == null) {
      throw Exception('Failed to send text message to room $roomId');
    }
    _sentEventRegistry.register(eventId);
    return eventId;
  }

  @override
  Future<String> sendFile({
    required String roomId,
    required MatrixFile file,
    Map<String, dynamic>? extraContent,
  }) async {
    final room = _client.getRoomById(RoomId(roomId));
    final eventId = extraContent == null
        ? await room?.sendFileEvent(file)
        : await room?.sendFileEvent(
            file,
            extraContent: extraContent,
          );
    if (eventId == null) {
      throw Exception('Failed to send file message to room $roomId');
    }
    _sentEventRegistry.register(eventId);
    return eventId;
  }

  @override
  Stream<KeyVerification> get keyVerificationRequests =>
      _keyVerificationRequests ?? _client.onKeyVerificationRequest.stream;

  @override
  Future<KeyVerification> startKeyVerification(DeviceKeys device) {
    return device.startVerification();
  }

  @override
  List<DeviceKeys> unverifiedDevices() {
    // Deliberately spans every cached user, not just the own account: the
    // legacy pairing model runs one Matrix user per device, and those rooms
    // still gate sends on cross-user verification. The device roster derives
    // its paused state from this same set.
    return _client.userDeviceKeys.values
        .expand((deviceKeysList) => deviceKeysList.deviceKeys.values)
        .where((device) => !device.verified)
        .toList();
  }

  @override
  String? get currentDeviceId => _client.deviceID;

  @override
  Future<List<Device>> getDevices() async {
    return await _client.getDevices() ?? const [];
  }

  @override
  Future<void> deleteDevice(String deviceId, {AuthenticationData? auth}) {
    return _client.deleteDevice(deviceId, auth: auth);
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _client.changePassword(newPassword, oldPassword: oldPassword);
  }

  @override
  Future<void> dispose() async {
    await _client.dispose();
  }
}
