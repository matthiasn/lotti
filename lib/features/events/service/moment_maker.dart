import 'dart:io';

import 'package:clock/clock.dart';
import 'package:file_selector/file_selector.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/logic/apple_moments.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/geohash.dart';

/// The event that was made of a moment, and how many of its photos, videos
/// and people could not be added to it.
typedef MomentMade = ({
  JournalEvent event,
  int missingPhotos,
  int missingPeople,
});

/// Makes an event of a moment the user picked from Apple's suggestions
/// (ADR 0240).
///
/// It gets no agent and no photo of it is analysed, whatever its category asks
/// for: the event waits for the user's yes ([EventModelConsent.asked]).
class MomentMaker {
  const new({
    required this._persistence,
    required this._journal,
    required this._people,
    required this._importPhoto,
    required this._videos,
    required this._logger,
  });

  final PersistenceLogic _persistence;
  final JournalRepository _journal;
  final PersonTimelineRepository _people;

  /// Imports a photo into the event, and answers the id of its entry if that
  /// worked. An id comes back also for an entry that was not stored
  /// or not linked.
  final Future<List<String>> Function(
    XFile file, {
    required String linkedId,
    required String? categoryId,
  })
  _importPhoto;
  final VideoImporter _videos;
  final DomainLogger _logger;

  /// Makes the event, with the people [personIds] and the [photos], videos among them. [onPhoto]
  /// is told which one is being added, from 1 on. Null when nothing was saved.
  Future<MomentMade?> make({
    required String title,
    required String notes,
    required ({DateTime from, DateTime to}) span,
    String? categoryId,
    ({double latitude, double longitude})? coordinates,
    Iterable<String> personIds = const [],
    List<MomentPhoto> photos = const [],
    void Function(int number)? onPhoto,
  }) async {
    final event = await _persistence.createEventEntry(
      data: EventData(
        title: title,
        status: span.from.isAfter(clock.now())
            ? EventStatus.planned
            : EventStatus.completed,
        stars: 0,
        modelConsent: EventModelConsent.asked,
      ),
      entryText: EntryText(plainText: notes),
      categoryId: categoryId,
      dateFrom: span.from,
      dateTo: span.to,
      geolocation: coordinates == null
          ? null
          : Geolocation(
              createdAt: span.from,
              latitude: coordinates.latitude,
              longitude: coordinates.longitude,
              geohashString: getGeoHash(
                latitude: coordinates.latitude,
                longitude: coordinates.longitude,
              ),
            ),
    );
    if (event == null) return null;
    final id = event.meta.id;

    var missingPeople = 0;
    for (final person in personIds) {
      try {
        final isAdded = await _people.addToTimeline(
          personId: person,
          entryId: id,
        );
        if (!isAdded) missingPeople++;
      } on Object catch (error, stackTrace) {
        _log('addPerson', error, stackTrace);
        missingPeople++;
      }
    }
    var missing = 0;
    for (final (index, photo) in photos.indexed) {
      onPhoto?.call(index + 1);
      try {
        final taken = photo.at ?? span.from;
        final ids = photo.isVideo
            ? [
                (await _videos.importFile(
                  File(photo.path),
                  // The copy is of this pick alone, so one whose video was
                  // deleted since can be picked again.
                  key: photo.path,
                  capturedAt: taken,
                  linkedId: id,
                  categoryId: categoryId,
                ))?.meta.id,
              ]
            : await _importPhoto(
                // Apple's time counts only for a photo that has none in it.
                XFile(photo.path, lastModified: taken),
                linkedId: id,
                categoryId: categoryId,
              );
        final linked = await _journal.getLinkedEntitiesIncludingPrivate(
          linkedTo: id,
        );
        if (!linked.any((it) => ids.contains(it.meta.id))) missing++;
      } on Object catch (error, stackTrace) {
        _log('importPhoto', error, stackTrace);
        missing++;
      }
    }
    return (
      event: event,
      missingPhotos: missing,
      missingPeople: missingPeople,
    );
  }

  void _log(String what, Object error, StackTrace stackTrace) => _logger.error(
    LogDomain.persistence,
    error,
    stackTrace: stackTrace,
    subDomain: 'MomentMaker.$what',
  );
}
