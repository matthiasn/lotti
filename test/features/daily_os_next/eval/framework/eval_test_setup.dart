import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/time_service.dart';

import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../ai_consumption/test_utils.dart';

/// Shared `getIt` setup for any eval run, live or scripted.
///
/// Any collaborator a model-reachable tool can hit must answer, even if the
/// answer is "nothing": an unstubbed mocktail method returns a bare `null`
/// where a `Future<...>` is expected, and the tool call comes back to the
/// model as a Dart type error — a harness defect delivered as a rejection.
Future<void> setUpEvalGetIt(AiInteractionCaptureTestBench attribution) async {
  final persistenceLogic = MockPersistenceLogic();
  await setUpTestGetIt(
    additionalSetup: () {
      getIt
        ..registerSingleton<PersistenceLogic>(persistenceLogic)
        ..registerSingleton<TimeService>(TimeService());
      attribution.register();
    },
  );
}
