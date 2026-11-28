import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/ui/task_agent_model_identity.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';

void main() {
  final provider = AiConfigInferenceProvider(
    id: 'provider-1',
    baseUrl: 'https://example.invalid',
    apiKey: 'secret',
    name: 'Melious.ai',
    createdAt: DateTime(2024),
    inferenceProviderType: InferenceProviderType.melious,
  );
  final model = AiConfigModel(
    id: 'model-1',
    name: 'Qwen 3.5 Plus',
    providerModelId: 'qwen3.5-plus',
    inferenceProviderId: provider.id,
    createdAt: DateTime(2024),
    inputModalities: const [Modality.text],
    outputModalities: const [Modality.text],
    isReasoningModel: true,
    publisher: 'Alibaba',
    supportsFunctionCalling: true,
  );
  final profile = ResolvedProfile(
    thinkingModelId: model.providerModelId,
    thinkingProvider: provider,
    thinkingModel: model,
  );
  final resolved = ResolvedAgentSetup(
    status: AgentSetupResolutionStatus.resolved,
    profile: profile,
    source: AgentSetupResolutionSource.baseProfile,
  );
  final route = InferenceRouteSnapshot.fromResolvedProfile(profile);

  test(
    'formats model, publisher, and serving provider as separate concepts',
    () {
      expect(
        formatInferenceRouteIdentity(route, viaLabel: 'via'),
        'Qwen 3.5 Plus · Alibaba · via Melious.ai',
      );
      expect(
        formatInferenceRouteIdentity(
          InferenceRouteSnapshot(
            providerModelId: route.providerModelId,
            modelName: 'Custom Model',
            servingProviderType: route.servingProviderType,
            servingProviderName: 'OpenRouter',
            runtimeSettings: const {},
          ),
          viaLabel: 'via',
        ),
        'Custom Model · via OpenRouter',
      );
    },
  );

  // Codex review on #4346: a row that is the disclosure of where data goes
  // must not shed the provider at its narrowest.
  for (final (alwaysNameProvider, narrowest) in [
    (false, 'Qwen 3.5 Plus'),
    (true, 'Melious.ai · Qwen 3.5 Plus'),
  ]) {
    test('the narrowest tier is "$narrowest" when alwaysNameProvider is '
        '$alwaysNameProvider', () {
      expect(
        inferenceRouteIdentityTiers(
          route,
          viaLabel: 'via',
          alwaysNameProvider: alwaysNameProvider,
        ),
        [
          'Qwen 3.5 Plus · Alibaba · via Melious.ai',
          'Qwen 3.5 Plus · Melious.ai',
          narrowest,
        ],
      );
    });
  }

  test('no report shows current setup only', () {
    final data = TaskAgentModelIdentityViewData.fromResolution(
      setup: resolved,
      reportProvenance: null,
      hasReport: false,
    );

    expect(data.presentation, TaskAgentIdentityPresentation.currentOnly);
    expect(data.currentRoute, route);
    expect(data.reportRoute, isNull);
    expect(data.reportAttributionUnavailable, isFalse);
  });

  test('without alwaysNameProvider the narrowest tier is the model alone', () {
    expect(
      inferenceRouteIdentityTiers(route, viaLabel: 'via').last,
      route.modelName,
    );
  });

  test(
    'a blank publisher is left out rather than shown as an empty segment',
    () {
      final blank = InferenceRouteSnapshot(
        providerModelId: route.providerModelId,
        modelName: 'Custom Model',
        publisherName: '   ',
        servingProviderType: route.servingProviderType,
        servingProviderName: 'OpenRouter',
        runtimeSettings: const {},
      );

      expect(
        formatInferenceRouteIdentity(blank, viaLabel: 'via'),
        'Custom Model · via OpenRouter',
      );
    },
  );

  test('equivalent report and setup collapse to one identity row', () {
    final data = TaskAgentModelIdentityViewData.fromResolution(
      setup: resolved,
      reportProvenance: ReportInferenceProvenance(
        runKey: 'run-1',
        threadId: 'thread-1',
        executor: route,
        finalContentAuthor: ReportContentAuthor.executor,
      ),
      hasReport: true,
    );

    expect(data.presentation, TaskAgentIdentityPresentation.combined);
    expect(data.reportRoute, route);
  });

  test('same model name through another provider stays split', () {
    final data = TaskAgentModelIdentityViewData.fromResolution(
      setup: resolved,
      reportProvenance: ReportInferenceProvenance(
        runKey: 'run-1',
        threadId: 'thread-1',
        executor: InferenceRouteSnapshot(
          modelConfigId: route.modelConfigId,
          providerModelId: route.providerModelId,
          modelName: route.modelName,
          publisherName: route.publisherName,
          servingProviderConfigId: 'provider-2',
          servingProviderType: InferenceProviderType.openRouter,
          servingProviderName: 'OpenRouter',
          runtimeSettings: route.runtimeSettings,
        ),
        finalContentAuthor: ReportContentAuthor.executor,
      ),
      hasReport: true,
    );

    expect(data.presentation, TaskAgentIdentityPresentation.split);
    expect(data.reportRoute?.servingProviderName, 'OpenRouter');
  });

  test('unstamped historical report never borrows live attribution', () {
    final data = TaskAgentModelIdentityViewData.fromResolution(
      setup: resolved,
      reportProvenance: null,
      hasReport: true,
    );

    expect(data.presentation, TaskAgentIdentityPresentation.split);
    expect(data.reportAttributionUnavailable, isTrue);
    expect(data.reportRoute, isNull);
  });

  test('disabled and broken setup remain visible fix-it states', () {
    final disabled = TaskAgentModelIdentityViewData.fromResolution(
      setup: const ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.disabled,
      ),
      reportProvenance: null,
      hasReport: false,
    );
    final broken = TaskAgentModelIdentityViewData.fromResolution(
      setup: const ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.broken,
      ),
      reportProvenance: null,
      hasReport: false,
    );

    expect(disabled.presentation, TaskAgentIdentityPresentation.disabled);
    expect(broken.presentation, TaskAgentIdentityPresentation.broken);
  });

  test('broken and disabled setups preserve report attribution state', () {
    final provenance = ReportInferenceProvenance.executorOnly(
      InferenceRunSnapshot(
        runKey: 'run',
        threadId: 'thread',
        executor: route,
      ),
    );
    final disabled = TaskAgentModelIdentityViewData.fromResolution(
      setup: const ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.disabled,
      ),
      reportProvenance: provenance,
      hasReport: true,
    );
    final broken = TaskAgentModelIdentityViewData.fromResolution(
      setup: const ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.broken,
      ),
      reportProvenance: provenance,
      hasReport: true,
    );
    final profileMissing = TaskAgentModelIdentityViewData.fromResolution(
      setup: const ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.resolved,
      ),
      reportProvenance: provenance,
      hasReport: true,
    );

    expect(disabled.reportRoute, route);
    expect(broken.reportRoute, route);
    expect(profileMissing.presentation, TaskAgentIdentityPresentation.broken);
  });

  group('a setup that cannot run', () {
    final provenance = ReportInferenceProvenance.executorOnly(
      InferenceRunSnapshot(runKey: 'run', threadId: 'thread', executor: route),
    );
    const setups = <String, ResolvedAgentSetup?>{
      'no setup': null,
      'a broken setup': ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.broken,
      ),
      'a disabled setup': ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.disabled,
      ),
      'a resolved setup without a profile': ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.resolved,
      ),
    };

    for (final MapEntry(key: name, value: setup) in setups.entries) {
      test('$name with no report adds no report row', () {
        final data = TaskAgentModelIdentityViewData.fromResolution(
          setup: setup,
          reportProvenance: null,
          hasReport: false,
        );

        expect(data.reportAttributionUnavailable, isFalse);
        expect(data.showsReportRow, isFalse);
      });

      test('$name names the route that wrote the report still on screen', () {
        final data = TaskAgentModelIdentityViewData.fromResolution(
          setup: setup,
          reportProvenance: provenance,
          hasReport: true,
        );

        expect(data.reportRoute, route);
        expect(data.reportAttributionUnavailable, isFalse);
        expect(data.showsReportRow, isTrue);
      });

      test('$name says so when the report on screen carries no '
          'attribution', () {
        final data = TaskAgentModelIdentityViewData.fromResolution(
          setup: setup,
          reportProvenance: null,
          hasReport: true,
        );

        expect(data.reportRoute, isNull);
        expect(data.reportAttributionUnavailable, isTrue);
        expect(data.showsReportRow, isTrue);
      });
    }
  });

  group('showsReportRow for a working setup', () {
    test('no report: one row', () {
      final data = TaskAgentModelIdentityViewData.fromResolution(
        setup: resolved,
        reportProvenance: null,
        hasReport: false,
      );

      expect(data.showsReportRow, isFalse);
    });

    test('a report the current route wrote: one row', () {
      final data = TaskAgentModelIdentityViewData.fromResolution(
        setup: resolved,
        reportProvenance: ReportInferenceProvenance.executorOnly(
          InferenceRunSnapshot(
            runKey: 'run',
            threadId: 'thread',
            executor: route,
          ),
        ),
        hasReport: true,
      );

      expect(data.presentation, TaskAgentIdentityPresentation.combined);
      expect(data.showsReportRow, isFalse);
    });

    test('an unattributed report: a second row', () {
      final data = TaskAgentModelIdentityViewData.fromResolution(
        setup: resolved,
        reportProvenance: null,
        hasReport: true,
      );

      expect(data.presentation, TaskAgentIdentityPresentation.split);
      expect(data.showsReportRow, isTrue);
    });
  });
}
