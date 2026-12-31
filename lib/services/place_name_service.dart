import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/map/cities.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/geohash.dart';

/// Gives journal entries with coordinates the town, region and country they
/// were recorded in, from the bundled town list and without a network.
///
/// The names are columns of the journal row, not part of the entry: every
/// device derives the same ones, so nothing is synced and no entry counts as
/// changed. Every journal write is announced on
/// [UpdateNotifications.updateStream], whether made here, imported or synced,
/// and what has coordinates but no names is looked up then. [start] does the
/// same for the entries from before.
class PlaceNameService {
  new({
    required this._journalDb,
    required this._citiesSource,
    required this._updateNotifications,
    required this._domainLogger,
  });

  /// So many rows are written at a time, for other writes to get their turn.
  static const _rowsAtOnce = 500;

  final JournalDb _journalDb;
  final Future<String> Function() _citiesSource;
  final UpdateNotifications _updateNotifications;
  final DomainLogger _domainLogger;

  StreamSubscription<Set<String>>? _subscription;
  Future<void> _last = Future.value();
  bool _disposed = false;

  /// Completes once the entries from before have their names.
  Future<void> start() {
    _subscription ??= _updateNotifications.updateStream.listen(
      (_) => _nameNew(),
    );
    return _nameNew();
  }

  /// One pass after the other: the next finds only what the last left.
  Future<void> _nameNew() => _last = _last.then((_) => _pass());

  Future<void> _pass() async {
    if (_disposed) return;
    try {
      final spots = await _journalDb.entriesWithoutPlace();
      if (spots.isEmpty) return;
      final places = await compute(_placesOf, (await _citiesSource(), spots));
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
  }
}

List<EntryPlace> _placesOf((String, List<EntrySpot>) it) {
  final (source, spots) = it;
  final cities = Cities.parse(source);
  final towns = <(int, int), City?>{};
  // Asked for the middle of the cell, so that its entries get the same town on
  // every device, whichever is named first.
  City? townAt((int, int) cell) => towns.putIfAbsent(
    cell,
    () => cities.near(cell.$1 / 1000, cell.$2 / 1000),
  );
  return [
    for (final spot in spots)
      _placeOf(spot, townAt(mapCell(spot.latitude, spot.longitude))),
  ];
}

EntryPlace _placeOf(EntrySpot spot, City? town) => (
  spot: spot,
  country: town?.country ?? '',
  region: town?.region ?? '',
  city: town?.name ?? '',
  geohash: getGeoHash(latitude: spot.latitude, longitude: spot.longitude),
);
