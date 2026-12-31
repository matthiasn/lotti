import 'dart:async';
import 'dart:convert';
import 'dart:io' show gzip;

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/map/borders.dart';
import 'package:lotti/map/cities.dart';
import 'package:lotti/map/place_files.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/geohash.dart';
import 'package:lotti/utils/network_reachability.dart';

/// Gives journal entries with coordinates the town, region and country they
/// were recorded in, from towns and borders on the device ([PlaceFiles]).
///
/// The names are columns of the journal row, not part of the entry: every
/// device derives the same ones, so nothing is synced and no entry counts as
/// changed. Every journal write is announced on
/// [UpdateNotifications.updateStream], whether made here, imported or synced,
/// and what has coordinates but no names is looked up then. [start] does the
/// same for the entries from before.
///
/// Without the files, entries stay without names until a pass gets them: the
/// first after the network is back, or after [retryAfter].
class PlaceNameService {
  new({
    required this._journalDb,
    required this._placeFiles,
    required this._updateNotifications,
    required this._domainLogger,
    this._connectivityChanges,
  });

  @visibleForTesting
  static const retryAfter = Duration(minutes: 10);

  /// So many rows are written at a time, for other writes to get their turn.
  static const _rowsAtOnce = 500;

  final JournalDb _journalDb;
  final PlaceFiles _placeFiles;
  final UpdateNotifications _updateNotifications;
  final DomainLogger _domainLogger;
  final Stream<List<ConnectivityResult>>? _connectivityChanges;

  StreamSubscription<Set<String>>? _subscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivity;
  DateTime? _failedAt;
  Future<void> _last = Future.value();
  bool _disposed = false;

  /// Completes once the entries from before have their names.
  Future<void> start() {
    _subscription ??= _updateNotifications.updateStream.listen(
      (_) => _nameNew(),
    );
    _connectivity ??=
        (_connectivityChanges ?? Connectivity().onConnectivityChanged).listen(
          (results) {
            if (_failedAt == null || !reachesNetwork(results)) return;
            _failedAt = null;
            _nameNew();
          },
          // On Linux without NetworkManager there is no such stream.
          onError: (Object _) {},
        );
    return _nameNew();
  }

  /// One pass after the other: the next finds only what the last left.
  Future<void> _nameNew() => _last = _last.then((_) => _pass());

  Future<void> _pass() async {
    if (_disposed) return;
    final failedAt = _failedAt;
    if (failedAt != null && clock.now().difference(failedAt) < retryAfter) {
      return;
    }
    try {
      final spots = await _journalDb.entriesWithoutPlace();
      if (spots.isEmpty) return;
      final data = await _placeFiles.load();
      _failedAt = null;
      final places = await compute(_placesOf, (data, spots));
      for (final some in places.slices(_rowsAtOnce)) {
        if (_disposed) return;
        await _journalDb.storePlaces(some);
      }
      _domainLogger.log(
        LogDomain.location,
        'named the places of ${places.length} entries',
        subDomain: 'PlaceNameService',
      );
    } catch (error, stackTrace) {
      _failedAt = clock.now();
      _domainLogger.error(
        LogDomain.location,
        error,
        stackTrace: stackTrace,
        subDomain: 'PlaceNameService',
      );
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    await _subscription?.cancel();
    _subscription = null;
    await _connectivity?.cancel();
    _connectivity = null;
  }
}

List<EntryPlace> _placesOf((PlaceData, List<EntrySpot>) it) {
  final (data, spots) = it;
  final cities = Cities.parse(utf8.decode(gzip.decode(data.towns)));
  final borders = Borders.decode(data.borders);
  final places = <(double, double), CityPlace?>{};
  return [
    for (final spot in spots)
      _placeOf(
        spot,
        places.putIfAbsent(
          (spot.latitude, spot.longitude),
          () => cities.placeAt(spot.latitude, spot.longitude, borders),
        ),
      ),
  ];
}

EntryPlace _placeOf(EntrySpot spot, CityPlace? place) => (
  spot: spot,
  country: place?.country ?? '',
  region: place?.region ?? '',
  city: place?.town?.name ?? '',
  geohash: getGeoHash(latitude: spot.latitude, longitude: spot.longitude),
);
