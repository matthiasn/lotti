import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/lockdown/domain/lockdown_state.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../widget_test_utils.dart';
import '../day_log_fixtures.dart';

class _Locked extends LockdownController {
  @override
  LockdownState build() => const LockdownState(categoryIds: {'kitchen'});
}

void main() {
  late StreamController<Set<String>> updates;
  late TestGetItMocks mocks;
  late List<JournalEntity> audio;
  late List<bool> asked;

  setUp(() async {
    updates = StreamController<Set<String>>.broadcast();
    mocks = await setUpTestGetIt();
    when(
      () => mocks.updateNotifications.updateStream,
    ).thenAnswer((_) => updates.stream);
    audio = [
      logAudio('soup', logAt(9), category: 'kitchen'),
      logAudio('song', logAt(10), category: 'choir'),
    ];
    asked = [];
    when(
      () => mocks.journalDb.getEntriesMadeBetween(
        type: any(named: 'type'),
        from: any(named: 'from'),
        to: any(named: 'to'),
        showPrivate: any(named: 'showPrivate'),
      ),
    ).thenAnswer((call) async {
      asked.add(call.namedArguments[#showPrivate] as bool);
      return call.namedArguments[#type] == 'JournalAudio' ? audio : const [];
    });
    when(
      () => mocks.journalDb.basicLinksForEntryIds(any()),
    ).thenAnswer((_) async => const []);
  });
  tearDown(() async {
    await updates.close();
    await tearDownTestGetIt();
  });

  Future<(ProviderContainer, List<String>)> read({
    bool locked = false,
    bool showPrivate = false,
  }) async {
    final container = ProviderContainer(
      overrides: [
        ...getItServiceOverrides(),
        if (locked) lockdownControllerProvider.overrideWith(_Locked.new),
        configFlagProvider(
          'private',
        ).overrideWith((_) => Stream.value(showPrivate)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(dayLogProvider(logDay), (_, _) {});
    final log = await container.read(dayLogProvider(logDay).future);
    return (container, [for (final it in log) it.id]);
  }

  test('follows the private switch, and in a lockdown only has its '
      'categories', () async {
    expect((await read()).$2, ['soup', 'song']);
    expect(asked, everyElement(isFalse));
    asked.clear();
    expect((await read(showPrivate: true, locked: true)).$2, ['soup']);
    expect(asked, everyElement(isTrue));
  });

  test('has what is recorded while it is shown', () async {
    final (container, _) = await read();
    audio = [...audio, logAudio('late', logAt(21))];
    updates.add({'late'});
    await pumpEventQueue();
    expect(
      container.read(dayLogProvider(logDay)).value?.last.id,
      'late',
    );
  });
}
