import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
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

  @override
  Future<TunnelYear> build() async {
    final sources = await ref
        .watch(timeTunnelRepositoryProvider)
        .load(clock.now());
    _sources = sources;
    return buildTunnelYear(sources);
  }

  /// Marks the moment [id] and saves the mark on its entry. The year shows
  /// the mark at once. Returns whether it was saved; when it was not, the
  /// year shows the mark the moment had before.
  Future<bool> setMark(String id, TunnelMark mark) async {
    final before = _sources;
    if (before == null) return false;
    final previous = before.marks[id] ?? TunnelMark.none;
    _show(before.withMark(id, mark));
    final logging = ref.read(loggingServiceProvider);
    var saved = false;
    try {
      saved = await ref.read(timeTunnelRepositoryProvider).setMark(id, mark);
    } on Object catch (error, stackTrace) {
      logging.captureException(
        error,
        domain: 'TIME_TUNNEL',
        subDomain: 'setMark',
        stackTrace: stackTrace,
      );
    }
    // Only this mark goes back, and only while it is still the one shown: a
    // later mark on any memory stays, and a closed screen is left alone.
    final shown = _sources;
    if (!saved && ref.mounted && shown != null && shown.marks[id] == mark) {
      _show(shown.withMark(id, previous));
    }
    return saved;
  }

  void _show(TunnelSources sources) {
    _sources = sources;
    state = AsyncData(buildTunnelYear(sources));
  }
}
