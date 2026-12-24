import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/state/event_project_providers.dart';
import 'package:lotti/logic/repositories/event_project_repository.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../helpers/test_get_it.dart';
import '../../../mocks/mocks.dart';
import '../../projects/test_utils.dart';

void main() {
  const eventId = 'event-1';
  final waddle = makeTestProject(id: 'waddle');

  late MockEventProjectRepository projects;
  late StreamController<Set<String>> updates;
  late ProviderContainer container;

  setUp(() async {
    projects = MockEventProjectRepository();
    when(() => projects.getProjectOf(eventId)).thenAnswer((_) async => waddle);
    when(() => projects.getChoices('colony')).thenAnswer((_) async => [waddle]);
    final mocks = await setUpTestGetIt();
    updates = StreamController<Set<String>>.broadcast(sync: true);
    when(
      () => mocks.updateNotifications.updateStream,
    ).thenAnswer((_) => updates.stream);
    container = ProviderContainer(
      overrides: withServiceOverrides([
        eventProjectRepositoryProvider.overrideWithValue(projects),
      ]),
    );
  });

  tearDown(() async {
    container.dispose();
    await updates.close();
    await tearDownTestGetIt();
  });

  test('the project is read again when a link of the event, a project or what '
      'may be seen changes', () async {
    container.listen(projectOfEventProvider(eventId), (_, _) {});
    Future<String?> read() async =>
        (await container.read(projectOfEventProvider(eventId).future))?.meta.id;
    expect(await read(), 'waddle');
    clearInteractions(projects);

    for (final id in [
      eventId,
      projectNotification,
      privateToggleNotification,
    ]) {
      updates.add({id});
      await read();
      verify(() => projects.getProjectOf(eventId)).called(1);
    }
    updates.add({'another'});
    await read();
    verifyNever(() => projects.getProjectOf(eventId));
  });

  test('the choices are read again when a project changes', () async {
    container.listen(eventProjectChoicesProvider('colony'), (_, _) {});
    Future<void> read() =>
        container.read(eventProjectChoicesProvider('colony').future);
    await read();
    updates.add({projectNotification});
    await read();
    verify(() => projects.getChoices('colony')).called(2);
    updates.add({eventId});
    await read();
    verifyNever(() => projects.getChoices('colony'));
  });
}
