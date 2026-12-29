import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_goal_reader.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_goal_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_posts_controller.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/device_messages.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/manual_language_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';

/// In the language [chosen] for the app, or else that of the device.
AppLocalizations tunnelMessages(ManualLanguage? chosen) =>
    chosen == null ? deviceMessages() : lookupAppLocalizations(chosen.locale);

final timeTunnelRepositoryProvider = Provider<TimeTunnelRepository>(
  (ref) => TimeTunnelRepository(
    journalDb: ref.watch(journalDbProvider),
    agentRepository: ref.watch(agentRepositoryProvider),
    persistenceLogic: ref.watch(persistenceLogicProvider),
    showPrivate: () =>
        ref.read(entitiesCacheServiceProvider)?.showPrivateEntries ?? false,
    messages: () =>
        tunnelMessages(ref.read(manualLanguageControllerProvider).value),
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

/// The years the tunnel shows: the last one is read when the screen opens, those
/// before it as the traveller comes near. They are rebuilt in memory whenever
/// the owner marks a memory, so the week stretches at once while the mark is
/// saved.
final AsyncNotifierProvider<TunnelYearController, TunnelYear>
tunnelYearControllerProvider =
    AsyncNotifierProvider.autoDispose<TunnelYearController, TunnelYear>(
      TunnelYearController.new,
      name: 'tunnelYearControllerProvider',
    );

class TunnelYearController extends AsyncNotifier<TunnelYear> {
  /// What has been read, the last year first. Empty until there is one.
  List<TunnelSources> _years = const [];

  /// When the entries begin and the years with something in them, for each of
  /// [TunnelPosts].
  List<TunnelLife> _lives = const [];

  /// The day of the visit: every year is counted back from it.
  DateTime _today = DateTime(0);

  /// How many weeks have been asked for, and the reading of them under way.
  double _wanted = 0;
  Future<void>? _reaching;

  TunnelFilter? _filter;

  /// What there is about the event the tunnel is narrowed to, once it is read.
  TunnelAround? _around;

  /// How long the tunnel was shown last. It gets no shorter on this visit, as
  /// the traveller can be at the end of it.
  int _shownWeeks = 0;

  /// Where the tunnel ends on this visit, as the year before cannot be read.
  int? _endsAt;

  /// Counts the reads of [_around]: only the last one asked for is shown.
  int _aroundReads = 0;
  int? _alsoWeek;
  bool _showQuiet = false;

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
    ref
      ..listen(tunnelGoalProvider, (_, id) => _lightBy(id))
      ..listen(tunnelShownPostsProvider, (_, _) {
        if (_years.isNotEmpty) _show(_years);
      });
    final changes = ref.read(updateNotificationsProvider).updateStream.listen((
      ids,
    ) {
      _refreshAround(ids);
      _showArrivedPhotos(ids);
    });
    ref.onDispose(changes.cancel);
    _today = clock.now();
    // Waited for below; until then its failure is nobody's.
    final life = Future.wait([
      for (final posts in TunnelPosts.values)
        repository.life(_today, posts: posts),
    ])..ignore();
    final year = await _readYear(0, after: life);
    _lives = await life;
    _years = [year];
    _stored = year.marks;
    _endsAt = null;
    _shownWeeks = 0;
    return _build();
  }

  /// Reads the year that ends [yearsBack] times 52 weeks before today, with its
  /// light: the one that is picked once [after] is there too.
  Future<TunnelSources> _readYear(int yearsBack, {Future<void>? after}) async {
    final read = await ref
        .read(timeTunnelRepositoryProvider)
        .load(_today, yearsBack: yearsBack);
    await after;
    // Another light can be picked while this one is read.
    while (true) {
      if (!ref.mounted) return read;
      final goalId = ref.read(tunnelGoalProvider);
      // One that cannot be read leaves the year without it, not closed.
      final light = await _readLight(goalId, read.now);
      if (!ref.mounted || ref.read(tunnelGoalProvider) == goalId) {
        // A cover can have arrived while the year was read.
        final year = read.withArrivedPhotos(
          (photo) => File(photo.path).existsSync(),
        );
        return light == null ? year : year.withGoal(light.goal, light.byDay);
      }
    }
  }

  /// Reads older years until the tunnel is [weeks] long or at its first entry.
  /// One that cannot be read is where the tunnel ends on this visit.
  Future<void> reach(double weeks) {
    _wanted = math.max(_wanted, weeks);
    return _reaching ??= _reach().whenComplete(() => _reaching = null);
  }

  Future<void> _reach() async {
    while (_years.isNotEmpty && !state.isLoading) {
      final built = state.value;
      if (built == null || !built.hasOlder) return;
      final today = _today;
      if (built.weeks.length >= _wanted) return;
      try {
        final year = await _readYear(_years.length);
        // All of it is being read again.
        if (!ref.mounted || today != _today) return;
        _years = [..._years, year];
        _stored = {...year.marks, ..._stored};
      } on Object catch (error, stackTrace) {
        if (!ref.mounted || today != _today) return;
        _log('reach', error, stackTrace);
        _endsAt = built.weeks.length;
      }
      _show(_years);
    }
  }

  /// Reads the years around [at] again, as far as they have been read: a post
  /// there became an event, or part of one. What is shown stays until then, and
  /// for good where a year cannot be read.
  Future<void> readAgain(DateTime at) async {
    final today = _today;
    for (var index = 0; index < _years.length; index++) {
      final to = _years[index].now;
      final from = to.subtract(const Duration(days: 7 * tunnelWeekCount));
      // The photos that date an event are of the days around its post.
      if (at.add(_postReach).isBefore(from) ||
          at.subtract(_postReach).isAfter(to)) {
        continue;
      }
      try {
        final saves = ref.read(tunnelSavesProvider);
        TunnelSources year;
        Future<void> before;
        do {
          // A mark made meanwhile would be lost with the year it is on.
          before = saves.last;
          await before;
          year = await _readYear(index);
          if (!ref.mounted || today != _today) return;
        } while (!identical(before, saves.last));
        _stored = {..._stored, ...year.marks};
        _show([..._years]..[index] = year);
      } on Object catch (error, stackTrace) {
        if (!ref.mounted) return;
        _log('readAgain', error, stackTrace);
      }
    }
  }

  static const _postReach = Duration(days: 15);

  /// Narrows the tunnel to [filter], or widens it again without one. [alsoWeek]
  /// brings back all of that week.
  void narrow(TunnelFilter? filter, {int? alsoWeek}) {
    if (filter == _filter && alsoWeek == _alsoWeek) return;
    _filter = filter;
    _alsoWeek = alsoWeek;
    if (filter?.kind == TunnelFilterKind.event &&
        filter!.id != _around?.eventId) {
      _readAround(filter.id).ignore();
    }
    if (_years.isNotEmpty) _show(_years);
  }

  /// Reads what there is about the event [id]. Without it the tunnel shows the
  /// event alone.
  Future<void> _readAround(String id) async {
    final read = ++_aroundReads;
    try {
      final around = await ref
          .read(timeTunnelRepositoryProvider)
          .loadAround(id);
      if (!ref.mounted ||
          around == null ||
          read != _aroundReads ||
          _filter?.id != id) {
        return;
      }
      _around = around;
      if (_years.isNotEmpty) _show(_years);
    } on Object catch (error, stackTrace) {
      if (ref.mounted) _log('readAround', error, stackTrace);
    }
  }

  /// Reads what there is about the event again when [ids] name some of it: a
  /// report can be changed on the page over the tunnel. What is shown stays
  /// until the answer is there.
  void _refreshAround(Set<String> ids) {
    final around = _around;
    final shown = _filter?.kind == TunnelFilterKind.event ? _filter!.id : null;
    final isAround =
        around != null &&
        (ids.contains(around.eventId) ||
            around.sources.any((source) => ids.contains(source.id)));
    if (shown != null &&
        (ids.contains(shown) || isAround && around.eventId == shown)) {
      _readAround(shown).ignore();
    } else if (isAround) {
      _around = null;
    }
  }

  /// Puts the covers among [ids] whose files have arrived on their events.
  void _showArrivedPhotos(Set<String> ids) {
    final years = [
      for (final year in _years)
        year.withArrivedPhotos(
          (photo) => ids.contains(photo.id) && File(photo.path).existsSync(),
        ),
    ];
    if (years.indexed.any((it) => !identical(it.$2, _years[it.$1]))) {
      _show(years);
    }
  }

  List<TunnelCheckInSource> get _aroundSources =>
      _filter?.kind == TunnelFilterKind.event && _around?.eventId == _filter?.id
      ? _around!.sources
      : const [];

  /// Lets the memories the owner keeps quiet speak, for this visit.
  void showQuiet({required bool value}) {
    if (_showQuiet == value) return;
    _showQuiet = value;
    if (_years.isNotEmpty) _show(_years);
  }

  /// What has been read, as far as the owner wants to see it.
  List<TunnelSources> get _wantedYears {
    final posts = ref.read(tunnelShownPostsProvider);
    return posts == TunnelPosts.all
        ? _years
        : [for (final year in _years) year.withPosts(posts)];
  }

  /// The last year alone, however much more has been read.
  TunnelYear? get lastYear => _years.isEmpty
      ? null
      : buildTunnelYears(
          [_wantedYears.first],
          filter: _filter,
          around: _aroundSources,
        );

  /// Who and what the tunnel can be narrowed to, whatever it is narrowed to now:
  /// the one with the most memories read so far first.
  List<({TunnelAbout about, int count})> get places {
    if (_years.isEmpty) return const [];
    final counts = <TunnelFilter, ({TunnelAbout about, int count})>{};
    final all = buildTunnelYears(
      _wantedYears,
      lifeWeeks: _years.length * tunnelWeekCount,
      showQuiet: _showQuiet,
    ).moments;
    for (final moment in all) {
      if (moment.isPerson || moment.isHushed) continue;
      for (final it in moment.about) {
        if (it.filter.kind == TunnelFilterKind.event) continue;
        final before = counts[it.filter]?.count ?? 0;
        counts[it.filter] = (about: it, count: before + 1);
      }
    }
    return counts.values.sorted((a, b) => b.count.compareTo(a.count));
  }

  /// The name of the person, project, category or event the tunnel is narrowed to.
  /// Null for one it does not know, and for a month, whose name the screen
  /// writes.
  String? nameOf(TunnelFilter filter) {
    final sources = _years.firstOrNull;
    if (sources == null) return null;
    final id = filter.id;
    return switch (filter.kind) {
      TunnelFilterKind.person =>
        sources.people.where((it) => it.id == id).firstOrNull?.name,
      TunnelFilterKind.project =>
        sources.projects.where((it) => it.id == id).firstOrNull?.title,
      TunnelFilterKind.category =>
        sources.categories.where((it) => it.id == id).firstOrNull?.name,
      TunnelFilterKind.event when _around?.eventId == id => _around!.title,
      TunnelFilterKind.event =>
        _years
            .expand((year) => year.events)
            .where((it) => it.id == id)
            .firstOrNull
            ?.title,
      TunnelFilterKind.month => null,
    };
  }

  /// Lights the years by the goal [id], or by the steps.
  Future<void> _lightBy(String? id) async {
    final request = ++_lightRequest;
    final lit = <TunnelSources>[];
    // One that is read meanwhile has its light already.
    for (final year in _years) {
      final light = await _readLight(id, year.now);
      if (light == null || !ref.mounted || request != _lightRequest) return;
      lit.add(year.withGoal(light.goal, light.byDay));
    }
    if (lit.isEmpty) return;
    _show([
      for (final (index, year) in _years.indexed)
        if (index < lit.length)
          year.withGoal(lit[index].goal, lit[index].goalByDay)
        else
          year,
    ]);
  }

  /// The light of the goal [id] in the year up to [now], or null when it
  /// cannot be read.
  Future<TunnelGoalSource?> _readLight(String? id, DateTime now) async {
    // Read first: a provider that is gone by the time of a failure has none.
    final reader = ref.read(tunnelGoalReaderProvider);
    final logging = ref.read(loggingServiceProvider);
    try {
      return await reader.read(id, now);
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

  void _log(String what, Object error, StackTrace stackTrace) => ref
      .read(loggingServiceProvider)
      .captureException(
        error,
        domain: 'TIME_TUNNEL',
        subDomain: what,
        stackTrace: stackTrace,
      );

  /// Marks the moment [id] and saves the mark on its entry. The year shows
  /// the mark at once. Returns whether it was saved; when it was not, the
  /// year shows the stored mark again.
  Future<bool> setMark(String id, TunnelMark mark) async {
    if (_years.isEmpty) return false;
    _show([for (final year in _years) year.withMark(id, mark)]);
    final request = _requests[id] = (_requests[id] ?? 0) + 1;
    // One after another, so storage ends on the mark asked for last and
    // [_stored] follows it.
    final saved = await ref.read(tunnelSavesProvider).mark(id, mark);
    if (saved) {
      _stored = {..._stored, id: mark};
    } else if (ref.mounted && _requests[id] == request) {
      // Only the latest request for a memory takes its mark back: an
      // earlier one that fails late leaves the newer mark alone.
      final stored = _stored[id] ?? TunnelMark.none;
      _show([for (final year in _years) year.withMark(id, stored)]);
    }
    return saved;
  }

  /// Puts [highlight] on the recording of the check-in [id], and shows it.
  /// Returns whether it was saved.
  Future<bool> setHighlight(String id, AudioHighlight highlight) async {
    final recording = [
      ..._years.expand((year) => year.checkIns),
      ..._aroundSources,
    ].where((source) => source.id == id).firstOrNull?.checkIn.recording;
    if (recording == null) return false;
    final saved = await ref
        .read(tunnelSavesProvider)
        .highlight(recording.meta.id, highlight);
    if (saved && ref.mounted) {
      if (_around case (:final eventId, :final title, :final sources)?) {
        _around = (
          eventId: eventId,
          title: title,
          sources: [
            for (final it in sources)
              if (it.id == id) it.withHighlight(highlight) else it,
          ],
        );
      }
      _show([for (final year in _years) year.withHighlight(id, highlight)]);
    }
    return saved;
  }

  void _show(List<TunnelSources> years) {
    _years = years;
    final built = _build();
    _shownWeeks = built.weeks.length;
    state = AsyncData(built);
  }

  TunnelYear _build() {
    final around = _aroundSources;
    // A photo or a note does not count for the length of a life, but what led up
    // to an event has to be reached.
    final aroundFrom = around.map((source) => source.at).minOrNull;
    final life = _lives[ref.read(tunnelShownPostsProvider).index];
    final now = _years.first.now;
    // What was said first can be about a day before.
    final from = switch (life.first) {
      null => null,
      final first => goalCheckInDayChoices(first).last,
    };
    final lifeWeeks = [
      [
        tunnelLifeWeeks(from, now),
        _shownWeeks,
        tunnelLifeWeeks(aroundFrom, now),
      ].max,
      ?_endsAt,
    ].min;
    return buildTunnelYears(
      _wantedYears.take((lifeWeeks / tunnelWeekCount).ceil()).toList(),
      lifeWeeks: lifeWeeks,
      lifeYears: {
        ...life.years,
        for (final source in around) source.at.year,
      }.sorted((a, b) => b.compareTo(a)),
      firstEntry: _endsAt == null ? life.first : null,
      filter: _filter,
      alsoWeek: _alsoWeek,
      showQuiet: _showQuiet,
      around: around,
    );
  }
}
