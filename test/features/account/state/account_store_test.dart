import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/account/state/account_store.dart';
import 'package:mocktail/mocktail.dart';

import '../test_utils.dart';

void main() {
  late FakeAccountKeystore keystore;
  late AccountStore store;

  setUp(() {
    keystore = FakeAccountKeystore();
    store = AccountStore(keystore.storage);
  });

  test('nothing stored is nobody signed in', () async {
    expect(await store.load(), isNull);
  });

  test('a sign-in survives the keystore', () async {
    await store.save(testSession);
    expect(await store.load(), testSession);
  });

  test('clearing removes it', () async {
    await store.save(testSession);
    await store.clear();
    expect(keystore.value, isNull);
    expect(await store.load(), isNull);
  });

  for (final (name, raw) in [
    ('no JSON', 'nonsense'),
    ('a record without a token', '{"id":"acc-1","email":"pip@example.com"}'),
  ]) {
    test('$name reads as nobody signed in', () async {
      keystore.value = raw;
      expect(await store.load(), isNull);
    });
  }

  test('a keystore that cannot be read is nobody signed in', () async {
    when(
      () => keystore.storage.read(key: accountSessionKey),
    ).thenThrow(StateError('keystore locked'));
    expect(await store.load(), isNull);
  });
}
