import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/config.dart';
import 'package:lotti/features/sync/matrix/matrix_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockMatrixSyncGateway gateway;
  late MockMatrixSessionManager sessionManager;
  late MatrixService service;

  const existingConfig = MatrixConfig(
    homeServer: 'https://matrix.example.com',
    user: '@alice:example.com',
    password: 'old-password',
  );

  setUp(() {
    gateway = MockMatrixSyncGateway();
    sessionManager = MockMatrixSessionManager();
    final roomManager = MockSyncRoomManager();
    final queueCoordinator = MockQueuePipelineCoordinator();
    when(queueCoordinator.start).thenAnswer((_) async {});
    when(() => queueCoordinator.isRunning).thenReturn(false);
    when(queueCoordinator.stop).thenAnswer((_) async {});
    when(() => sessionManager.dispose()).thenAnswer((_) async {});
    when(roomManager.dispose).thenAnswer((_) async {});
    when(
      () => gateway.changePassword(
        oldPassword: any(named: 'oldPassword'),
        newPassword: any(named: 'newPassword'),
      ),
    ).thenAnswer((_) async {});

    service = MatrixService(
      gateway: gateway,
      loggingService: MockDomainLogger(),
      messageSender: MockMatrixMessageSender(),
      settingsDb: MockSettingsDb(),
      queueCoordinator: queueCoordinator,
      roomManager: roomManager,
      sessionManager: sessionManager,
      pipelineOverride: MockMatrixStreamConsumer(),
      connectivityStream: const Stream.empty(),
    );
  });

  group('MatrixService.changePassword', () {
    test(
      "changes it on the server, then in the session's config",
      () async {
        when(() => sessionManager.matrixConfig).thenReturn(existingConfig);

        await service.changePassword(
          oldPassword: 'old-password',
          newPassword: 'new-password',
        );

        verify(
          () => gateway.changePassword(
            oldPassword: 'old-password',
            newPassword: 'new-password',
          ),
        ).called(1);
        final stored =
            verify(
                  () => sessionManager.matrixConfig = captureAny(),
                ).captured.single
                as MatrixConfig;
        expect(stored.password, 'new-password');
        expect(stored.homeServer, existingConfig.homeServer);
        expect(stored.user, existingConfig.user);
      },
    );

    test('a session without a config only changes it on the server', () async {
      when(() => sessionManager.matrixConfig).thenReturn(null);

      await service.changePassword(
        oldPassword: 'old-password',
        newPassword: 'new-password',
      );

      verify(
        () => gateway.changePassword(
          oldPassword: 'old-password',
          newPassword: 'new-password',
        ),
      ).called(1);
      verifyNever(() => sessionManager.matrixConfig = any());
    });

    test('a server refusal propagates and leaves the config alone', () async {
      when(() => sessionManager.matrixConfig).thenReturn(existingConfig);
      when(
        () => gateway.changePassword(
          oldPassword: any(named: 'oldPassword'),
          newPassword: any(named: 'newPassword'),
        ),
      ).thenThrow(StateError('wrong password'));

      await expectLater(
        service.changePassword(
          oldPassword: 'old-password',
          newPassword: 'new-password',
        ),
        throwsStateError,
      );
      verifyNever(() => sessionManager.matrixConfig = any());
    });
  });
}
