import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/account/state/account_providers.dart';
import 'package:lotti/features/profiles/model/profile.dart';
import 'package:lotti/features/profiles/model/profile_context.dart';
import 'package:lotti/features/profiles/state/profile_providers.dart';
import 'package:lotti/providers/service_providers.dart';

import '../test_utils.dart';

void main() {
  test('a build without LOTTI_ACCOUNT_API_URL offers no account', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(accountBaseUrlProvider), isNull);
    expect(container.read(accountAvailableProvider), isFalse);
  });

  test('a build that names the service offers one', () {
    final container = ProviderContainer(
      overrides: [accountBaseUrlProvider.overrideWithValue(testAccountBaseUrl)],
    );
    addTearDown(container.dispose);

    expect(container.read(accountAvailableProvider), isTrue);
    expect(container.read(accountApiProvider).baseUrl, testAccountBaseUrl);
  });

  test('a demo world offers none, whatever the build names', () {
    final container = ProviderContainer(
      overrides: [
        accountBaseUrlProvider.overrideWithValue(testAccountBaseUrl),
        profileContextProvider.overrideWithValue(
          ProfileContext.forProfile(
            profile: Profile(
              id: 'demo-guest',
              type: ProfileType.guest,
              name: 'Demo',
              dirName: 'guest_profiles/demo-guest',
              createdAt: DateTime(2026),
            ),
            root: Directory.systemTemp,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(accountAvailableProvider), isFalse);
  });

  test('the store keeps the sign-in in the app keystore', () async {
    final keystore = FakeAccountKeystore();
    final container = ProviderContainer(
      overrides: [secureStorageProvider.overrideWithValue(keystore.storage)],
    );
    addTearDown(container.dispose);

    await container.read(accountStoreProvider).save(testSession);
    expect(keystore.value, contains(testSession.token));
  });

  group('accountServiceBaseUrl', () {
    final cases = <String, String?>{
      'https://api.example.com': 'https://api.example.com/',
      'https://api.example.com/v2': 'https://api.example.com/v2/',
      'https://api.example.com/v2/': 'https://api.example.com/v2/',
      'http://api.example.com': null,
      'https://': null,
      '': null,
      'http://[broken': null,
    };
    for (final MapEntry(key: raw, value: expected) in cases.entries) {
      test('"$raw" → $expected', () {
        expect(accountServiceBaseUrl(raw)?.toString(), expected);
      });
    }

    for (final raw in ['http://localhost:18080/', 'http://127.0.0.1:18080/']) {
      test('"$raw" counts in a debug build only', () {
        expect(accountServiceBaseUrl(raw), Uri.parse(raw));
        expect(accountServiceBaseUrl(raw, allowLocal: false), isNull);
      });
    }

    for (final raw in [
      'http://localhost.example.com/',
      'http://192.168.1.20/',
      'ftp://localhost/',
    ]) {
      test('"$raw" is not this machine over http, so never counts', () {
        expect(accountServiceBaseUrl(raw), isNull);
      });
    }
  });
}
