import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/logic/post_event_days.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/photo_library.dart';
import 'package:lotti/logic/repositories/entry_category_move.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/domain_logging.dart';

/// The event that was made of a post, and how many of the chosen photos could
/// not be added to it.
typedef PostEventMade = ({JournalEvent event, int missingPhotos});

/// Makes an event of an imported post, or adds the post to one (ADR 0235).
///
/// The post stays what was imported: it is linked from the event, and so are the
/// photos and videos that came with it.
class PostEventMaker {
  const new({
    required this._persistence,
    required this._journal,
    required this._moves,
    required this._assignAgent,
    required this._transcribe,
    required this._logger,
  });

  final PersistenceLogic _persistence;
  final JournalRepository _journal;
  final EntryCategoryMove _moves;

  /// Gives an event the agent its category asks for.
  final Future<void> Function(JournalEvent event) _assignAgent;

  /// Has a voice note written down, if the category of its event allows that.
  final Future<void> Function(String audioId, String eventId) _transcribe;
  final DomainLogger _logger;

  /// Makes an event named [title] of [post], with the chosen [photos], imported
  /// through [library], and the voice [notes] on the post. [onPhoto] is told
  /// which one is being added, from 1 on. Null when nothing was saved.
  Future<PostEventMade?> make({
    required SocialPostEntry post,
    required String title,
    String? categoryId,
    List<LibraryPhoto> photos = const [],
    PhotoLibrary? library,
    List<JournalAudio> notes = const [],
    void Function(int number)? onPhoto,
  }) async {
    final chosen = [...photos]..sort((a, b) => a.at.compareTo(b.at));
    final span = eventSpan(post.meta.dateFrom, [
      for (final it in chosen) it.at,
    ]);
    final event = await _persistence.createEventEntry(
      data: EventData(title: title, status: EventStatus.completed, stars: 0),
      entryText: const EntryText(plainText: ''),
      categoryId: categoryId,
      dateFrom: span.from,
      dateTo: span.to,
      private: post.meta.private,
    );
    if (event == null) return null;
    final id = event.meta.id;
    try {
      // The post first, and then its own photos: the cover is the photo that was
      // linked first.
      final linked = await _addPost(post, id);
      if (!linked.contains(post.meta.id)) throw StateError('Post not linked');
    } on Object catch (error, stackTrace) {
      _log('make', error, stackTrace);
      // Without its post the event is not what was asked for, and asking again
      // would make a second one.
      await _journal.deleteJournalEntity(id);
      return null;
    }
    await _assignAgent(event);

    var missing = 0;
    for (final (index, photo) in chosen.indexed) {
      onPhoto?.call(index + 1);
      try {
        final imported = await library?.import(
          photo,
          linkedId: id,
          categoryId: categoryId,
        );
        if (imported == null) {
          missing++;
        } else {
          await _moves.adoptInto(imported.id, subjectId: id);
        }
      } on Object catch (error, stackTrace) {
        _log('importPhoto', error, stackTrace);
        missing++;
      }
    }

    for (final note in notes) {
      try {
        await _persistence.createLink(fromId: id, toId: note.meta.id);
        await _moves.adoptInto(note.meta.id, subjectId: id);
        if (note.entryText?.plainText.trim().isNotEmpty ?? false) continue;
        // Takes as long as the model does, and says itself what went wrong.
        _transcribe(note.meta.id, id).ignore();
      } on Object catch (error, stackTrace) {
        // It stays on the post, where it can still be heard.
        _log('linkNote', error, stackTrace);
      }
    }
    return (event: event, missingPhotos: missing);
  }

  /// Adds [post] to the event [eventId]. Answers what was linked by that, for
  /// [takeBack]; null when it did not work.
  Future<List<String>?> add(SocialPostEntry post, String eventId) async {
    try {
      return await _addPost(post, eventId);
    } on Object catch (error, stackTrace) {
      _log('add', error, stackTrace);
      return null;
    }
  }

  /// Takes the [linked] entries out of the event [eventId] again.
  Future<void> takeBack(String eventId, List<String> linked) async {
    for (final id in linked) {
      await _journal.removeLink(fromId: eventId, toId: id);
    }
  }

  /// Links [post] and what came with it: all of it, or nothing. What was linked
  /// before is not in the answer, and stays.
  Future<List<String>> _addPost(SocialPostEntry post, String eventId) async {
    final linked = <String>[];
    try {
      for (final id in [post.meta.id, ...post.data.mediaIds]) {
        if (await _persistence.createLink(fromId: eventId, toId: id)) {
          linked.add(id);
        }
      }
    } on Object {
      try {
        await takeBack(eventId, linked);
      } on Object catch (error, stackTrace) {
        _log('takeBack', error, stackTrace);
      }
      rethrow;
    }
    return linked;
  }

  void _log(String what, Object error, StackTrace stackTrace) => _logger.error(
    LogDomain.persistence,
    error,
    stackTrace: stackTrace,
    subDomain: 'PostEventMaker.$what',
  );
}
