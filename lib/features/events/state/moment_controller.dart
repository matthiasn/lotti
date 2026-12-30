import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/events/logic/moment_notes.dart';
import 'package:lotti/features/events/service/moment_maker.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/logic/apple_moments.dart';
import 'package:lotti/logic/image_import.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/providers/service_providers.dart';

final Provider<MomentMaker> momentMakerProvider = Provider<MomentMaker>(
  (ref) => MomentMaker(
    persistence: ref.watch(persistenceLogicProvider),
    journal: ref.watch(journalRepositoryProvider),
    people: ref.watch(personTimelineRepositoryProvider),
    importPhoto: (file, {required linkedId, required categoryId}) =>
        importImageXFiles([file], linkedId: linkedId, categoryId: categoryId),
    videos: ref.watch(videoImporterProvider),
    logger: ref.watch(domainLoggerProvider),
  ),
  name: 'momentMakerProvider',
);

/// Stores the answer to a question as an entry of the logbook.
typedef MomentAnswerWriter = Future<JournalEntity?> Function(
  EntryText text, {
  required DateTime started,
});

final Provider<MomentAnswerWriter> momentAnswerWriterProvider =
    Provider<MomentAnswerWriter>(
      (ref) => JournalRepository.createTextEntry,
      name: 'momentAnswerWriterProvider',
    );

/// What the user has made of a picked moment so far. Nothing of it is in the
/// journal before it is saved.
@immutable
class MomentDraft {
  const new({
    required this.moment,
    this.title = '',
    this.notes = '',
    this.photos = const [],
    this.hasPlace = false,
    this.known = const [],
    this.personIds = const {},
    this.categoryId,
    this.savingPhoto,
    this.hasFailed = false,
  });

  final AppleMoment moment;

  /// The name of the event. Empty leaves it at that of the moment.
  final String title;

  /// The note of the event, or the answer to the question.
  final String notes;

  /// The photos and videos that were not taken out.
  final List<MomentPhoto> photos;

  /// Whether the event says where it was.
  final bool hasPlace;

  /// The people in Lotti among the contacts of the moment.
  final List<RelationshipEntry> known;

  /// Those of [known] who are put on the event.
  final Set<String> personIds;
  final String? categoryId;

  /// While it is being saved: the photo that is being added, or 0 before the first.
  final int? savingPhoto;
  final bool hasFailed;

  bool get hasVideo => photos.any((it) => it.isVideo);
  bool get isSaving => savingPhoto != null;
  bool get isQuestion => moment.question != null;
  bool get canSave => !isSaving && (!isQuestion || notes.trim().isNotEmpty);

  /// When it was: what Apple says, or else what the photos do.
  ({DateTime from, DateTime to}) get span {
    final times = [
      for (final photo in moment.photos) ?photo.at,
    ]..sort();
    final from = moment.from ?? times.firstOrNull ?? clock.now();
    final to = moment.to ?? times.lastOrNull ?? from;
    return (from: from, to: to.isBefore(from) ? from : to);
  }

  MomentDraft copyWith({
    String? title,
    String? notes,
    List<MomentPhoto>? photos,
    bool? hasPlace,
    Set<String>? personIds,
    ({String? id})? category,
  }) => MomentDraft(
    moment: moment,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    photos: photos ?? this.photos,
    hasPlace: hasPlace ?? this.hasPlace,
    known: known,
    personIds: personIds ?? this.personIds,
    categoryId: category == null ? categoryId : category.id,
    savingPhoto: savingPhoto,
    hasFailed: hasFailed,
  );

  MomentDraft _saving(int? photo, {bool hasFailed = false}) => MomentDraft(
    moment: moment,
    title: title,
    notes: notes,
    photos: photos,
    hasPlace: hasPlace,
    known: known,
    personIds: personIds,
    categoryId: categoryId,
    savingPhoto: photo,
    hasFailed: hasFailed,
  );
}

/// What was saved of a moment: where it is shown, and how many photos, videos
/// and people could not be added.
typedef MomentSaved = ({String route, int missingPhotos, int missingPeople});

/// The moment that was picked last, until it is saved or another one is picked.
/// It outlives its sheet, so one that was closed by accident can be reopened.
final NotifierProvider<MomentController, MomentDraft?>
momentControllerProvider = NotifierProvider<MomentController, MomentDraft?>(
  MomentController.new,
  name: 'momentControllerProvider',
);

class MomentController extends Notifier<MomentDraft?> {
  /// The save that is under way, or the last one, until [finished] is asked.
  Future<MomentSaved?>? _save;

  /// Whether the draft is on the screen.
  bool isShown = false;

  /// The number of the last [start].
  int _start = 0;

  @override
  MomentDraft? build() => null;

  /// Takes over what the user changed, unless it is being saved or was.
  void change(MomentDraft draft) {
    if (state != null && !state!.isSaving) state = draft;
  }

  /// Starts a draft of [moment] in place of the one before. False when another
  /// one was started meanwhile, which then is the draft.
  Future<bool> start(
    AppleMoment moment,
    AppLocalizations messages, {
    String? categoryId,
  }) async {
    final number = ++_start;
    final moments = ref.read(appleMomentsProvider);
    final people = await _people(moment);
    // One that is just being saved still needs its photos. Asked last: a save can
    // start while the people are read.
    await _save;
    if (number != _start) {
      await moments.discard(moment);
      return false;
    }
    _save = null;
    final last = state?.moment;
    final known = <RelationshipEntry>[];
    final others = <String>[];
    for (final name in moment.people) {
      final person = people
          .where(
            (it) => [it.data.title, it.data.nickname].nonNulls.any(
              (own) => own.trim().toLowerCase() == name.trim().toLowerCase(),
            ),
          )
          .firstOrNull;
      if (person == null) {
        others.add(name);
      } else if (!known.contains(person)) {
        known.add(person);
      }
    }
    state = MomentDraft(
      moment: moment,
      title: moment.title,
      notes: moment.question == null
          ? momentNotes(messages, moment, others: others)
          : '',
      photos: [...moment.photos]
        ..sort(
          (a, b) => switch ((a.at, b.at)) {
            (final a?, final b?) => a.compareTo(b),
            _ => 0,
          },
        ),
      hasPlace: moment.places.isNotEmpty || moment.coordinates != null,
      known: known,
      categoryId: categoryId,
    );
    if (last != null) await moments.discard(last);
    return number == _start;
  }

  /// The people in Lotti, if there are contacts to look for. When they cannot be
  /// read the contacts are a line of the note instead.
  Future<List<RelationshipEntry>> _people(AppleMoment moment) async {
    if (moment.people.isEmpty) return const [];
    try {
      return await ref.read(journalRepositoryProvider).getRelationships();
    } on Object catch (error, stackTrace) {
      _log('people', error, stackTrace);
      return const [];
    }
  }

  void _log(String what, Object error, StackTrace stackTrace) => ref
      .read(loggingServiceProvider)
      .captureException(
        error,
        domain: 'EVENTS',
        subDomain: 'moment.$what',
        stackTrace: stackTrace,
      );

  /// Saves the draft: a question with its answer as an entry, and anything else
  /// as an event. Asked twice, as by a double tap, it saves once.
  Future<MomentSaved?> save(AppLocalizations messages) =>
      _save ??= _store(messages);

  Future<MomentSaved?> _store(AppLocalizations messages) async {
    final draft = state = state!._saving(0);
    MomentSaved? saved;
    try {
      saved = draft.isQuestion
          ? await _answer(draft)
          : await _make(draft, messages);
    } on Object catch (error, stackTrace) {
      _log('save', error, stackTrace);
    }
    if (saved == null) {
      // To be asked again.
      _save = null;
      state = state!._saving(null, hasFailed: true);
    } else {
      await ref.read(appleMomentsProvider).discard(draft.moment);
      state = null;
    }
    return saved;
  }

  Future<MomentSaved?> _answer(MomentDraft draft) async {
    final entry = await ref.read(momentAnswerWriterProvider)(
      EntryText(plainText: '${draft.moment.question}\n\n${draft.notes.trim()}'),
      started: clock.now(),
    );
    return entry == null
        ? null
        : (
            route: '/journal/${entry.meta.id}',
            missingPhotos: 0,
            missingPeople: 0,
          );
  }

  Future<MomentSaved?> _make(
    MomentDraft draft,
    AppLocalizations messages,
  ) async {
    final MomentDraft(:moment, :hasPlace) = draft;
    final title = draft.title.trim();
    final made = await ref
        .read(momentMakerProvider)
        .make(
          title: title.isEmpty ? moment.title : title,
          // An event has a spot on the map, but no field for what it is called.
          notes: [
            if (hasPlace && moment.places.isNotEmpty)
              messages.momentNotePlace(moment.places.join(', ')),
            if (draft.notes.trim() case final notes when notes.isNotEmpty)
              notes,
          ].join('\n'),
          span: draft.span,
          categoryId: draft.categoryId,
          coordinates: hasPlace ? moment.coordinates : null,
          personIds: draft.personIds,
          photos: draft.photos,
          onPhoto: (number) => state = state!._saving(number),
        );
    return made == null
        ? null
        : (
            route: '/events/${made.event.meta.id}',
            missingPhotos: made.missingPhotos,
            missingPeople: made.missingPeople,
          );
  }

  /// What was saved since this was asked last. Waits for a save that is still
  /// under way.
  Future<MomentSaved?> finished() async {
    final saved = await _save;
    _save = null;
    return saved;
  }
}
