import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_goal_reader.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_goal_controller.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';

final timeTunnelRepositoryProvider = Provider<TimeTunnelRepository>(
  (ref) => TimeTunnelRepository(
    journalDb: ref.watch(journalDbProvider),
    agentRepository: ref.watch(agentRepositoryProvider),
    persistenceLogic: ref.watch(persistenceLogicProvider),
    showPrivate: () =>
        ref.read(entitiesCacheServiceProvider)?.showPrivateEntries ?? false,
  ),
  name: 'timeTunnelRepositoryProvider',
);

final tunnelGoalReaderProvider = Provider<TunnelGoalReader>(
  (ref) => TunnelGoalReader(
    db: ref.watch(journalDbProvider),
    signals: ref.watch(goalSignalReaderProvider),
  ),
  name: 'tunnelGoalReaderProvider',
);

/// The goals that can light the scene.
final FutureProvider<List<GoalEntry>> tunnelGoalChoicesProvider =
    FutureProvider.autoDispose<List<GoalEntry>>(
      (ref) => ref.watch(tunnelGoalReaderProvider).choices(),
      name: 'tunnelGoalChoicesProvider',
    );

/// The saves of marks and of best moments, one after another across visits: a
/// save still running when the screen closes is waited for by the next visit.
class TunnelSaves {
  new(this._ref);

  final Ref _ref;
  Future<void> last = Future.value();

  /// Saves [mark] on the entry [id] after every save asked for before it.
  /// Works without the screen, such as for an undo after it has closed.
  Future<bool> mark(String id, TunnelMark mark) =>
      _save('setMark', (repository) => repository.setMark(id, mark));

  /// Saves [highlight] on the recording [id], in turn as well.
  Future<bool> highlight(String id, AudioHighlight highlight) => _save(
    'setHighlight',
    (repository) => repository.setHighlight(id, highlight),
  );

  Future<bool> _save(
    String what,
    Future<bool> Function(TimeTunnelRepository repository) write,
  ) {
    final repository = _ref.read(timeTunnelRepositoryProvider);
    final logging = _ref.read(loggingServiceProvider);
    final save = last.then((_) async {
      try {
        return await write(repository);
      } on Object catch (error, stackTrace) {
        // Logged, not thrown: nobody awaits a tap.
        logging.captureException(
          error,
          domain: 'TIME_TUNNEL',
          subDomain: what,
          stackTrace: stackTrace,
        );
        return false;
      }
    });
    last = save;
    return save;
  }
}

final tunnelSavesProvider = Provider<TunnelSaves>(
  TunnelSaves.new,
  name: 'tunnelSavesProvider',
);

/// What the time of one day was tracked on.
final FutureProviderFamily<List<TunnelDayEntry>, DateTime>
tunnelDayEntriesProvider = FutureProvider.autoDispose
    .family<List<TunnelDayEntry>, DateTime>((ref, day) async {
      // A day that is only passed on the way to another is not read.
      await Future<void>.delayed(const Duration(milliseconds: 150));
      if (!ref.mounted) return const [];
      return ref.read(timeTunnelRepositoryProvider).loadDay(day);
    }, name: 'tunnelDayEntriesProvider');

/// The year the tunnel shows: read once when the screen opens, then rebuilt
/// in memory whenever the owner marks a memory, so the week stretches at
/// once while the mark is saved.
final AsyncNotifierProvider<TunnelYearController, TunnelYear>
tunnelYearControllerProvider =
    AsyncNotifierProvider.autoDispose<TunnelYearController, TunnelYear>(
      TunnelYearController.new,
      name: 'tunnelYearControllerProvider',
    );

class TunnelYearController extends AsyncNotifier<TunnelYear> {
  TunnelSources? _sources;
  TunnelFilter? _filter;
  int? _alsoWeek;

  /// The marks as they are stored: what a failed save goes back to.
  Map<String, TunnelMark> _stored = const {};

  /// The number of the latest request for a light.
  int _lightRequest = 0;

  /// The number of the latest request per memory.
  final Map<String, int> _requests = {};

  @override
  Future<TunnelYear> build() async {
    final repository = ref.watch(timeTunnelRepositoryProvider);
    // What the visit before changed is stored before the year is read.
    await ref.watch(tunnelSavesProvider).last;
    ref.listen(tunnelGoalProvider, (_, id) => _lightBy(id));
    final read = await repository.load(clock.now());
    final goalId = ref.read(tunnelGoalProvider);
    // A light that cannot be read leaves the year without one, not closed.
    final light = await _read(goalId, read.now);
    final sources = light == null
        ? read
        : read.withGoal(light.goal, light.byDay);
    _sources = sources;
    _stored = sources.marks;
    // Another one was picked while this one was read.
    final picked = ref.read(tunnelGoalProvider);
    if (picked != goalId) _lightBy(picked).ignore();
    return _build(sources);
  }

  /// Narrows the year to [filter], or widens it again without one. [alsoWeek]
  /// brings back all of that week.
  void narrow(TunnelFilter? filter, {int? alsoWeek}) {
    if (filter == _filter && alsoWeek == _alsoWeek) return;
    _filter = filter;
    _alsoWeek = alsoWeek;
    if (_sources case final sources?) _show(sources);
  }

  /// The name of the person, project or category the year is narrowed to.
  /// Null for one it does not know.
  String? nameOf(TunnelFilter filter) {
    final sources = _sources;
    if (sources == null) return null;
    final id = filter.id;
    return switch (filter.kind) {
      TunnelFilterKind.person =>
        sources.people.where((it) => it.id == id).firstOrNull?.name,
      TunnelFilterKind.project =>
        sources.projects.where((it) => it.id == id).firstOrNull?.title,
      TunnelFilterKind.category =>
        sources.categories.where((it) => it.id == id).firstOrNull?.name,
    };
  }

  /// Lights the year by the goal [id], or by the steps.
  Future<void> _lightBy(String? id) async {
    final before = _sources;
    if (before == null) return;
    final request = ++_lightRequest;
    final light = await _read(id, before.now);
    if (light == null || !ref.mounted || request != _lightRequest) return;
    _show(_sources!.withGoal(light.goal, light.byDay));
  }

  /// The light of the goal [id] in the year up to [now], or null when it
  /// cannot be read.
  Future<TunnelGoalSource?> _read(String? id, DateTime now) async {
    final logging = ref.read(loggingServiceProvider);
    try {
      return await ref.read(tunnelGoalReaderProvider).read(id, now);
    } on Object catch (error, stackTrace) {
      logging.captureException(
        error,
        domain: 'TIME_TUNNEL',
        subDomain: 'lightBy',
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Marks the moment [id] and saves the mark on its entry. The year shows
  /// the mark at once. Returns whether it was saved; when it was not, the
  /// year shows the stored mark again.
  Future<bool> setMark(String id, TunnelMark mark) async {
    final before = _sources;
    if (before == null) return false;
    _show(before.withMark(id, mark));
    final request = _requests[id] = (_requests[id] ?? 0) + 1;
    // One after another, so storage ends on the mark asked for last and
    // [_stored] follows it.
    final saved = await ref.read(tunnelSavesProvider).mark(id, mark);
    final shown = _sources;
    if (saved) {
      _stored = {..._stored, id: mark};
    } else if (ref.mounted && shown != null && _requests[id] == request) {
      // Only the latest request for a memory takes its mark back: an
      // earlier one that fails late leaves the newer mark alone.
      _show(shown.withMark(id, _stored[id] ?? TunnelMark.none));
    }
    return saved;
  }

  /// Puts [highlight] on the recording of the check-in [id], and shows it.
  /// Returns whether it was saved.
  Future<bool> setHighlight(String id, AudioHighlight highlight) async {
    final recording = _sources?.checkIns
        .where((source) => source.id == id)
        .firstOrNull
        ?.checkIn
        .recording;
    if (recording == null) return false;
    final saved = await ref
        .read(tunnelSavesProvider)
        .highlight(recording.meta.id, highlight);
    final shown = _sources;
    if (saved && ref.mounted && shown != null) {
      _show(shown.withHighlight(id, highlight));
    }
    return saved;
  }

  void _show(TunnelSources sources) {
    _sources = sources;
    state = AsyncData(_build(sources));
  }

  TunnelYear _build(TunnelSources sources) =>
      buildTunnelYear(sources, filter: _filter, alsoWeek: _alsoWeek);
}
