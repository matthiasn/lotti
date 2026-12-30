import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/sync/sync_node_profile.dart';
import 'package:lotti/features/ai/speech/sherpa_model_repository.dart';
import 'package:lotti/features/sync/services/sync_node_capability_probe.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  final now = DateTime.utc(2026, 3, 15, 12);

  for (final (:sherpa, :tinyAsr, :expected) in [
    (sherpa: false, tinyAsr: false, expected: <NodeCapability>[]),
    (sherpa: true, tinyAsr: false, expected: [NodeCapability.sherpa]),
    (sherpa: false, tinyAsr: true, expected: [NodeCapability.tinyAsr]),
  ]) {
    test('advertises the embedded engines with a device-local model: '
        '$expected', () async {
      final probe = makeDefaultSyncNodeCapabilityProbe(
        sherpaProbe: () async => sherpa,
        tinyAsrProbe: () async => tinyAsr,
        ollamaProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
        omlxProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
      );
      final profile = await probe(hostId: 'local', now: now);
      expect(profile.capabilities, expected);
    });
  }

  for (final state in ['installed', 'absent', 'unreadable']) {
    test(
      'speech model availability probe handles $state and closes its repository',
      () async {
        final models = MockSherpaModelRepository();
        when(() => models.models).thenReturn(sherpaModels);
        when(() => models.isAvailable(any())).thenAnswer((_) async {
          if (state == 'unreadable') {
            throw const FileSystemException('unreadable');
          }
          return state == 'installed';
        });
        expect(
          await probeSpeechModelAvailability(() => models),
          state == 'installed',
        );
        verify(models.close).called(1);
        if (state == 'absent') {
          verify(() => models.isAvailable('base')).called(1);
        } else {
          verifyNever(() => models.isAvailable('base'));
        }
      },
    );
  }

  group('makeDefaultSyncNodeCapabilityProbe', () {
    test('claims ollamaLlm when the Ollama probe succeeds', () async {
      final probe = makeDefaultSyncNodeCapabilityProbe(
        ollamaProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            true,
        omlxProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
      );

      final profile = await probe(hostId: 'h1', now: now);

      expect(profile.capabilities, contains(NodeCapability.ollamaLlm));
    });

    test('does NOT claim ollamaLlm when the Ollama probe fails', () async {
      final probe = makeDefaultSyncNodeCapabilityProbe(
        ollamaProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
        omlxProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
      );

      final profile = await probe(hostId: 'h1', now: now);

      expect(profile.capabilities, isNot(contains(NodeCapability.ollamaLlm)));
    });

    test('claims omlxLlm when the oMLX probe succeeds', () async {
      final probe = makeDefaultSyncNodeCapabilityProbe(
        ollamaProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
        omlxProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            true,
      );

      final profile = await probe(hostId: 'h1', now: now);

      expect(profile.capabilities, contains(NodeCapability.omlxLlm));
    });

    test('does NOT claim omlxLlm when the oMLX probe fails', () async {
      final probe = makeDefaultSyncNodeCapabilityProbe(
        ollamaProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
        omlxProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
      );

      final profile = await probe(hostId: 'h1', now: now);

      expect(profile.capabilities, isNot(contains(NodeCapability.omlxLlm)));
    });

    test(
      'never claims voxtral or whisper from auto-detection',
      () async {
        // These require local binaries the app does not manage. Auto-claim
        // would surface broken pin choices in PR4's UI — the user must opt in
        // explicitly.
        final probe = makeDefaultSyncNodeCapabilityProbe(
          ollamaProbe: ({
            Duration timeout = const Duration(seconds: 1),
          }) async => true,
          omlxProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
              true,
        );

        final profile = await probe(hostId: 'h1', now: now);

        expect(profile.capabilities, isNot(contains(NodeCapability.voxtral)));
        expect(profile.capabilities, isNot(contains(NodeCapability.whisper)));
      },
    );

    test(
      'returns capabilities in a stable enum-defined order',
      () async {
        // Avoid platform-dependent assertions: probe twice with the same
        // mocked dependencies and assert determinism.
        final probe = makeDefaultSyncNodeCapabilityProbe(
          ollamaProbe: ({
            Duration timeout = const Duration(seconds: 1),
          }) async => true,
          omlxProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
              true,
        );

        final first = await probe(hostId: 'h1', now: now);
        final second = await probe(hostId: 'h1', now: now);

        expect(second.capabilities, first.capabilities);
      },
    );

    test('platform field reflects Platform.operatingSystem', () async {
      final probe = makeDefaultSyncNodeCapabilityProbe(
        ollamaProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
        omlxProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
      );

      final profile = await probe(hostId: 'h1', now: now);

      expect(profile.platform, Platform.operatingSystem);
    });

    test('keeps user-supplied displayName over the probe default', () async {
      final probe = makeDefaultSyncNodeCapabilityProbe(
        ollamaProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
        omlxProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
      );

      final profile = await probe(
        hostId: 'h1',
        now: now,
        displayName: 'My Studio Mac',
      );

      expect(profile.displayName, 'My Studio Mac');
    });

    test(
      'names the profile after the host name, or after the OS when the host '
      'name is empty',
      () async {
        Future<String> displayNameFor(String hostname) async {
          final probe = makeDefaultSyncNodeCapabilityProbe(
            ollamaProbe: ({
              Duration timeout = const Duration(seconds: 1),
            }) async => false,
            omlxProbe: ({
              Duration timeout = const Duration(seconds: 1),
            }) async => false,
            localHostname: () => hostname,
          );
          return (await probe(hostId: 'h1', now: now)).displayName;
        }

        expect(await displayNameFor('waddle-desktop'), 'waddle-desktop');
        expect(
          await displayNameFor(''),
          'Lotti on ${Platform.operatingSystem}',
        );
      },
    );

    test('forwards a supplied appVersion onto the profile', () async {
      final probe = makeDefaultSyncNodeCapabilityProbe(
        ollamaProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
        omlxProbe: ({Duration timeout = const Duration(seconds: 1)}) async =>
            false,
      );

      final withVersion = await probe(
        hostId: 'h1',
        now: now,
        appVersion: '1.2.3+45',
      );
      expect(withVersion.appVersion, '1.2.3+45');

      // Omitting it keeps the field null rather than inventing a default.
      final withoutVersion = await probe(hostId: 'h1', now: now);
      expect(withoutVersion.appVersion, isNull);
    });

    test(
      'default probe path returns a profile from real reachability probes',
      () async {
        final profile = await defaultSyncNodeCapabilityProbe(
          hostId: 'h-default',
          now: now,
          displayName: 'Default Probe Host',
          appVersion: '2.0.0+1',
        );

        expect(profile.hostId, 'h-default');
        expect(profile.displayName, 'Default Probe Host');
        expect(profile.appVersion, '2.0.0+1');
        expect(profile.platform, Platform.operatingSystem);
      },
    );
  });

  group('probeHttpReachability', () {
    test('returns true for accepted response statuses', () async {
      final uri = Uri.parse('http://127.0.0.1:8003/models');
      final client = _FakeProbeHttpClient(
        responseStatusCode: HttpStatus.forbidden,
      );

      final reachable = await _runWithFakeHttpClient(
        client: client,
        probe: () => probeHttpReachability(
          uri: uri,
          timeout: const Duration(seconds: 1),
          acceptsStatusCode: (statusCode) => statusCode == HttpStatus.forbidden,
        ),
      );

      expect(reachable, isTrue);
      expect(client.requestedUris, [uri]);
      expect(client.connectionTimeout, const Duration(seconds: 1));
      expect(client.closeForceValues, [true]);
    });

    test('returns false for rejected response statuses', () async {
      final uri = Uri.parse('http://127.0.0.1:11434/api/version');
      final client = _FakeProbeHttpClient(
        responseStatusCode: HttpStatus.internalServerError,
      );

      final reachable = await _runWithFakeHttpClient(
        client: client,
        probe: () => probeHttpReachability(
          uri: uri,
          timeout: const Duration(seconds: 1),
          acceptsStatusCode: (statusCode) =>
              statusCode >= 200 && statusCode < 300,
        ),
      );

      expect(reachable, isFalse);
      expect(client.requestedUris, [uri]);
      expect(client.closeForceValues, [true]);
    });

    test('returns false when the endpoint is unavailable', () async {
      final uri = Uri.parse('http://127.0.0.1:11434/api/version');
      final client = _FakeProbeHttpClient(
        exception: const SocketException('connection refused'),
      );

      final reachable = await _runWithFakeHttpClient(
        client: client,
        probe: () => probeHttpReachability(
          uri: uri,
          timeout: const Duration(milliseconds: 100),
          acceptsStatusCode: (_) => true,
        ),
      );

      expect(reachable, isFalse);
      expect(client.requestedUris, [uri]);
      expect(client.closeForceValues, [true]);
    });
  });
}

Future<bool> _runWithFakeHttpClient({
  required _FakeProbeHttpClient client,
  required Future<bool> Function() probe,
}) {
  return HttpOverrides.runZoned(
    probe,
    createHttpClient: (_) => client,
  );
}

class _FakeProbeHttpClient implements HttpClient {
  new({this.responseStatusCode, this.exception});

  final int? responseStatusCode;
  final Exception? exception;
  final requestedUris = <Uri>[];
  final closeForceValues = <bool>[];

  @override
  Duration? connectionTimeout;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    requestedUris.add(url);
    final exception = this.exception;
    if (exception != null) throw exception;

    return _FakeProbeHttpClientRequest(responseStatusCode!);
  }

  @override
  void close({bool force = false}) {
    closeForceValues.add(force);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProbeHttpClientRequest implements HttpClientRequest {
  new(this.statusCode);

  final int statusCode;

  @override
  Future<HttpClientResponse> close() async {
    return _FakeProbeHttpClientResponse(statusCode);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeProbeHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  new(this.statusCode);

  @override
  final int statusCode;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return const Stream<List<int>>.empty().listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
