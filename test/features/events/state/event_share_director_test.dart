import 'dart:async';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_edit.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/features/events/state/event_share_director.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../event_share_fixtures.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  group('the director', () {
    late ProviderContainer container;
    late FakeEventShareInstructor instructor;
    late MockDomainLogger logger;
    final provider = eventShareDirectorProvider('gala');
    final choiceProvider = eventShareChoiceProvider('gala');

    EventShareDirection direction() => container.read(provider);
    EventShareDirector director() => container.read(provider.notifier);
    EventShareChoice choice() => container.read(choiceProvider)!;
    EventShareChoiceController byHand() =>
        container.read(choiceProvider.notifier);
    Future<bool> propose(List<EventShareEdit>? edits) {
      instructor.answer = () async => edits;
      return director().propose('Say it', shareSource);
    }

    setUp(() {
      instructor = FakeEventShareInstructor();
      logger = MockDomainLogger();
      container = ProviderContainer(
        overrides: [
          eventShareInstructorProvider.overrideWithValue(instructor),
          domainLoggerProvider.overrideWithValue(logger),
        ],
      );
      addTearDown(container.dispose);
      byHand().open(shareSource);
      container.listen(provider, (_, _) {});
    });

    test('proposes, and does nothing before it is told to', () async {
      final before = choice();
      final answer = Completer<List<EventShareEdit>?>();
      instructor.answer = () => answer.future;
      final asked = director().propose('No map', shareSource);
      expect(direction().isThinking, isTrue);
      expect(await director().propose('Twice', shareSource), isFalse);
      answer.complete(const [ShowMap(on: false)]);
      expect(await asked, isTrue);

      expect(instructor.said, ['No map']);
      expect(direction().isOpen, isTrue);
      expect(direction().isThinking, isFalse);
      expect(choice(), same(before));
      expect(direction().over(choice(), shareSource).hasMap, isFalse);

      director().apply(shareSource);
      expect(choice().hasMap, isFalse);
      expect(direction().isOpen, isFalse);

      director().undo();
      expect(choice().hasMap, isTrue);
      expect(direction().earlier, isEmpty);
      director().undo();
      expect(choice().hasMap, isTrue);
    });

    test('does not do what the user took off', () async {
      await propose(const [ShowMap(on: false), ShowReport(on: false)]);
      director()
        ..toggle(0)
        ..apply(shareSource);
      expect((choice().hasMap, choice().hasReport), (true, false));
    });

    test('with everything off there is nothing to do', () async {
      await propose(const [ShowMap(on: false)]);
      director().toggle(0);
      expect(direction().canApply, isFalse);
      director().apply(shareSource);
      expect(choice().hasMap, isTrue);
      expect(direction().isOpen, isTrue);
    });

    test('waits for the user to show what of a photo is meant', () async {
      const window = Rect.fromLTWH(0, 0, 0.4, 0.4);
      await propose(const [
        FramePhoto('later-1', isCrop: false),
        FramePhoto('quay-1', isCrop: false),
      ]);
      expect(direction().canApply, isFalse);
      director()
        ..draw(0, window)
        ..draw(1, window);
      expect(direction().rows.first.caution, EventShareCaution.afterEvent);
      expect(direction().canApply, isTrue);
      director().apply(shareSource);
      expect(choice().details, {'later-1': window, 'quay-1': window});
    });

    test('goes on with the photo the user picks', () async {
      await propose([
        AskWhichPhoto(
          const ['quay-1', 'later-1'],
          (id) => TickPhotos({id}, on: true),
        ),
        const ShowMap(on: false),
      ]);
      expect(direction().canApply, isFalse);
      director().pick(0, 'later-1', shareSource);
      expect((direction().rows.first.edit as TickPhotos).ids, {'later-1'});
      expect(direction().rows, hasLength(2));
      expect(direction().canApply, isTrue);

      // One that is in already needs nothing.
      await propose([
        AskWhichPhoto(const ['quay-1'], (id) => TickPhotos({id}, on: true)),
      ]);
      director().pick(0, 'quay-1', shareSource);
      expect(direction().isOpen, isFalse);
    });

    test('an answer nobody waits for any more changes nothing', () async {
      for (final fails in [false, true]) {
        final answer = Completer<List<EventShareEdit>?>();
        instructor.answer = () => answer.future;
        final asked = director().propose('No map', shareSource);
        director().dismiss();
        expect(direction().isThinking, isFalse);
        if (fails) {
          answer.completeError(StateError('gone'));
        } else {
          answer.complete(const [ShowMap(on: false)]);
        }
        expect(await asked, isFalse);
        expect(direction().isOpen, isFalse);
        expect(direction().problem, isNull);
      }
    });

    test('says why there is nothing to decide', () async {
      expect(await propose(null), isFalse);
      expect(direction().problem, EventShareProblem.noModel);

      expect(await propose(const [ShowMap(on: true)]), isFalse);
      expect(direction().problem, EventShareProblem.nothing);

      instructor.answer = () => Future.error(StateError('no herring'));
      expect(await director().propose('No map', shareSource), isFalse);
      expect(direction().problem, EventShareProblem.failed);
      expect(direction().isThinking, isFalse);
      verify(
        () => logger.error(
          LogDomain.ai,
          any(),
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'eventShare',
        ),
      ).called(1);
    });

    test('goes over what the user ticked while it was thought about', () async {
      final answer = Completer<List<EventShareEdit>?>();
      instructor.answer = () => answer.future;
      final asked = director().propose('No map, no quay', shareSource);
      byHand().togglePhoto('quay-1');
      answer.complete(const [
        ShowMap(on: false),
        TickPhotos({'quay-1'}, on: false),
      ]);
      await asked;
      expect(direction().rows, hasLength(1));
      director().apply(shareSource);
      expect(choice().photos, isNot(contains('quay-1')));
      expect(choice().hasMap, isFalse);
    });

    test('cannot take back over what the user ticked since', () async {
      director()
        ..change((it) => it.copyWith(hasMap: false))
        ..change((it) => it.copyWith(hasReport: false));
      expect(direction().earlier, hasLength(2));

      // The other format is only another look at it, and stays.
      byHand().change((it) => it.copyWith(format: EventShareFormat.story));
      expect(direction().earlier, hasLength(2));
      director().undo();
      expect((choice().hasMap, choice().hasReport), (false, true));
      expect(choice().format, EventShareFormat.story);

      byHand().togglePhoto('quay-1');
      expect(direction().earlier, isEmpty);
      director().undo();
      expect(choice().hasMap, isFalse);
    });

    test('there is nothing to change before the sheet is open', () async {
      final other = eventShareDirectorProvider('other');
      container.listen(other, (_, _) {});
      final director = container.read(other.notifier)
        ..change((it) => it.copyWith(hasMap: false));
      expect(await director.propose('No map', shareSource), isFalse);
      expect(container.read(other).earlier, isEmpty);
      expect(instructor.said, isEmpty);
    });
  });

  group('who listens', () {
    final cloud = testInferenceProvider(name: 'Iceberg AI');
    final other = testInferenceProvider(id: 'provider-2', name: 'Skua Speech');
    final local = testLocalInferenceProvider();

    Future<EventShareListeners> listeners({
      ResolvedProfile? acts,
      ResolvedProfile? hears,
    }) async {
      final resolver = MockProfileAutomationResolver();
      when(
        () => resolver.resolveForSubject('gala'),
      ).thenAnswer((_) async => acts);
      when(
        () => resolver.resolveTranscriptionProfile(subjectId: 'gala'),
      ).thenAnswer((_) async => hears);
      final container = ProviderContainer(
        overrides: [
          profileAutomationResolverProvider.overrideWithValue(resolver),
          cloudInferenceRepositoryProvider.overrideWithValue(
            MockCloudInferenceRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container.read(eventShareListenersProvider('gala').future);
    }

    ResolvedProfile profile(
      AiConfigInferenceProvider thinking, [
      AiConfigInferenceProvider? hearing,
    ]) => ResolvedProfile(
      thinkingModelId: 'penguin-1',
      thinkingProvider: thinking,
      transcriptionProvider: hearing,
      transcriptionModelId: hearing == null ? null : 'ear-1',
    );

    test('names each service outside the devices, once', () async {
      final both = await listeners(
        acts: profile(cloud),
        hears: profile(cloud, other),
      );
      expect(both.canAct, isTrue);
      expect(both.outside, ['Iceberg AI', 'Skua Speech']);
      final same = await listeners(
        acts: profile(cloud),
        hears: profile(cloud, cloud),
      );
      expect(same.outside, ['Iceberg AI']);
    });

    test('names who corrects what another one heard', () async {
      final ear = testInferenceProvider(
        id: 'provider-3',
        name: 'Tern Ears',
        inferenceProviderType: InferenceProviderType.whisper,
      );
      final heard = await listeners(
        acts: profile(local),
        hears: ResolvedProfile(
          thinkingModelId: 'penguin-1',
          thinkingProvider: other,
          thinkingModel: testAiModel().copyWith(supportsFunctionCalling: true),
          transcriptionProvider: ear,
          transcriptionModelId: 'ear-1',
        ),
      );
      expect(heard.outside, ['Tern Ears', 'Skua Speech']);
    });

    test('names nobody where all stays on the device', () async {
      final here = await listeners(
        acts: profile(local),
        hears: profile(local, local),
      );
      expect(here.canAct, isTrue);
      expect(here.outside, isEmpty);
    });

    test('without a model there is nobody to act', () async {
      expect((await listeners()).canAct, isFalse);
    });
  });
}
