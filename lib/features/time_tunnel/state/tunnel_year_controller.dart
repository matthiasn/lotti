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

  /// Marks the moment [id] and saves the mark on its entry.
  Future<void> setMark(String id, TunnelMark mark) async {
    final sources = _sources;
    if (sources == null) return;
    final marked = sources.withMark(id, mark);
    _sources = marked;
    state = AsyncData(buildTunnelYear(marked));
    var saved = false;
    try {
      saved = await ref.read(timeTunnelRepositoryProvider).setMark(id, mark);
    } finally {
      // Not saved: show the year as it is stored again.
      if (!saved) {
        _sources = sources;
        state = AsyncData(buildTunnelYear(sources));
      }
    }
  }
}
