import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/config.dart';
import 'package:lotti/features/sync/matrix/config.dart';
import 'package:lotti/features/sync/matrix/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  late MockSecureStorage mockSecureStorage;

  setUp(() {
    mockSecureStorage = MockSecureStorage();
  });

  test(
    'readStoredMatrixConfig decodes the config the keychain holds',
    () async {
      const config = MatrixConfig(
        homeServer: 'https://example.org',
        user: '@user:example.org',
        password: 'pw',
      );
      when(
        () => mockSecureStorage.read(key: matrixConfigKey),
      ).thenAnswer((_) async => jsonEncode(config));

      expect(await readStoredMatrixConfig(mockSecureStorage), equals(config));
    },
  );

  test('readStoredMatrixConfig returns null when nothing is stored', () async {
    when(
      () => mockSecureStorage.read(key: matrixConfigKey),
    ).thenAnswer((_) async => null);

    expect(await readStoredMatrixConfig(mockSecureStorage), isNull);
  });

  test('readStoredMatrixConfig throws when the stored value is not json', () {
    when(
      () => mockSecureStorage.read(key: matrixConfigKey),
    ).thenAnswer((_) async => '{invalid json');

    expect(
      () => readStoredMatrixConfig(mockSecureStorage),
      throwsA(isA<FormatException>()),
    );
  });
}
