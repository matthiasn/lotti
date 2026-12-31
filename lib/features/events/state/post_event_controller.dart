import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:latlong2/latlong.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/events/logic/post_event_days.dart';
import 'package:lotti/features/events/service/post_event_maker.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/speech/helpers/automatic_prompt_trigger.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/state/recorder_state.dart';
import 'package:lotti/logic/photo_library.dart';
import 'package:lotti/logic/repositories/entry_category_move.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/map/cities.dart';
import 'package:lotti/map/place_files.dart';
import 'package:lotti/providers/service_providers.dart';

final postEventMakerProvider = Provider<PostEventMaker>((ref) {
  final logger = ref.watch(domainLoggerProvider);
  return PostEventMaker(
    persistence: ref.watch(persistenceLogicProvider),
    journal: ref.watch(journalRepositoryProvider),
    moves: ref.watch(entryCategoryMoveProvider),
    assignAgent: (event) => autoAssignCategoryEventAgentWith(
      ref.read(eventAgentServiceProvider),
      event,
      domainLogger: logger,
    ),
    transcribe: (audioId, eventId) => ref
        .read(automaticPromptTriggerProvider)
        .triggerAutomaticPrompts(audioId, linkedSubjectId: eventId),
    logger: logger,
  );
}, name: 'postEventMakerProvider');

/// The photos of the days around a post of this time. Null where the device
/// has no photo library.
final FutureProviderFamily<PhotosThen?, DateTime> photosAroundPostProvider =
    FutureProvider.autoDispose.family<PhotosThen?, DateTime>(
      (ref, at) async => ref
          .watch(photoLibraryProvider)
          ?.between(
            DateTime(at.year, at.month, at.day - postPhotoReach),
            DateTime(at.year, at.month, at.day + postPhotoReach + 1),
          ),
      name: 'photosAroundPostProvider',
    );

/// The town a place is in, or null.
final FutureProviderFamily<String?, Geolocation> townOfPostProvider =
    FutureProvider.autoDispose.family<String?, Geolocation>((ref, place) async {
      if (!place.isPlottable) return null;
      final data = await ref.watch(placeFilesProvider).load();
      return compute(_townAt, (data, place.latitude, place.longitude));
    }, name: 'townOfPostProvider');

String? _townAt((PlaceData, double, double) it) =>
    Cities.open(it.$1).placeAt(it.$2, it.$3)?.town?.name;

/// How far from the post a photo still is from the same town, in metres.
const _sameTown = 25000.0;

/// At most so many files are read for their place at a time.
const _placesAtOnce = 8;

/// Which photos of some days were taken where the post is from, by their ids.
final FutureProviderFamily<
  Set<String>,
  ({DateTime at, Geolocation place, DayRange days})
>
photosNearPostProvider = FutureProvider.autoDispose
    .family<Set<String>, ({DateTime at, Geolocation place, DayRange days})>((
      ref,
      it,
    ) async {
      final library = ref.watch(photoLibraryProvider);
      final then = await ref.watch(photosAroundPostProvider(it.at).future);
      final photos = [
        for (final photo in then?.photos ?? const <LibraryPhoto>[])
          if (it.days.holds(photo.at)) photo,
      ];
      final here = LatLng(it.place.latitude, it.place.longitude);
      final near = <String>{};
      for (var i = 0; i < photos.length && ref.mounted; i += _placesAtOnce) {
        final some = photos.skip(i).take(_placesAtOnce).toList();
        final places = await Future.wait(some.map(library!.placeOf));
        for (final (index, place) in places.indexed) {
          if (place != null &&
              const Distance()(here, LatLng(place.latitude, place.longitude)) <=
                  _sameTown) {
            near.add(some[index].id);
          }
        }
      }
      return near;
    }, name: 'photosNearPostProvider');

/// What the user has chosen for the event a post becomes.
@immutable
class PostEventDraft {
  const new({
    this.title,
    this.photos = const {},
    this.days,
    this.onlyHere = false,
    this.category,
    this.savingPhoto,
    this.hasFailed = false,
  });

  /// What they typed. Null leaves it at the suggestion.
  final String? title;

  /// The photos they chose, by id.
  final Map<String, LibraryPhoto> photos;

  /// The days they look at. Null leaves it at the likeliest.
  final PhotoDays? days;

  /// Whether they look only at photos from the town of the post.
  final bool onlyHere;

  /// The category they picked, or none. Null leaves it at that of the post.
  final ({String? id})? category;

  /// While it is being saved: the photo that is being added, or 0 before the first.
  final int? savingPhoto;
  final bool hasFailed;

  bool get isSaving => savingPhoto != null;

  PostEventDraft copyWith({
    String? title,
    Map<String, LibraryPhoto>? photos,
    PhotoDays? days,
    bool? onlyHere,
    ({String? id})? category,
  }) => PostEventDraft(
    title: title ?? this.title,
    photos: photos ?? this.photos,
    days: days ?? this.days,
    onlyHere: onlyHere ?? this.onlyHere,
    category: category ?? this.category,
    savingPhoto: savingPhoto,
    hasFailed: hasFailed,
  );

  PostEventDraft _saving(int? photo, {bool hasFailed = false}) =>
      PostEventDraft(
        title: title,
        photos: photos,
        days: days,
        onlyHere: onlyHere,
        category: category,
        savingPhoto: photo,
        hasFailed: hasFailed,
      );
}

/// The draft of the event a post becomes, by the id of the post. It outlives its
/// sheet, so one that is closed by accident opens as it was left.
final NotifierProviderFamily<PostEventController, PostEventDraft, String>
postEventControllerProvider =
    NotifierProvider.family<PostEventController, PostEventDraft, String>(
      PostEventController.new,
      name: 'postEventControllerProvider',
    );

class PostEventController extends Notifier<PostEventDraft> {
  new(this.postId);

  final String postId;

  /// The save that is under way, or the last one, until [finished] is asked.
  Future<PostEventMade?>? _save;

  @override
  PostEventDraft build() => const PostEventDraft();

  // ignore: use_setters_to_change_properties
  void change(PostEventDraft draft) => state = draft;

  void toggle(LibraryPhoto photo) {
    final photos = {...state.photos};
    if (photos.remove(photo.id) == null) photos[photo.id] = photo;
    state = state.copyWith(photos: photos);
  }

  /// Makes the event, under [suggestedTitle] when the user gave it no name. Asked
  /// twice, as by a double tap, it makes one.
  Future<PostEventMade?> save(
    SocialPostEntry post, {
    required String suggestedTitle,
  }) => _save ??= _make(post, suggestedTitle);

  Future<PostEventMade?> _make(SocialPostEntry post, String suggested) async {
    state = state._saving(0);
    final draft = state;
    PostEventMade? made;
    try {
      // What is being said right now is about the event as well.
      final running = ref.read(audioRecorderControllerProvider);
      final isHeard =
          !running.isActiveSessionFor(postId) ||
          await ref.read(audioRecorderControllerProvider.notifier).stop() !=
              null;
      if (isHeard) {
        final linked = await ref.read(journalDbProvider).getBulkLinkedEntities({
          postId,
        });
        final typed = draft.title?.trim() ?? '';
        final category = draft.category;
        made = await ref
            .read(postEventMakerProvider)
            .make(
              post: post,
              title: typed.isEmpty ? suggested : typed,
              categoryId: category == null ? post.meta.categoryId : category.id,
              photos: draft.photos.values.toList(),
              library: ref.read(photoLibraryProvider),
              notes: [...?linked[postId]?.whereType<JournalAudio>()],
              onPhoto: (number) => state = state._saving(number),
            );
      }
    } on Object catch (error, stackTrace) {
      ref
          .read(loggingServiceProvider)
          .captureException(
            error,
            domain: 'EVENTS',
            subDomain: 'savePostEvent',
            stackTrace: stackTrace,
          );
    }
    if (made == null) {
      // To be asked again.
      _save = null;
      state = state._saving(null, hasFailed: true);
    } else {
      state = const PostEventDraft();
    }
    return made;
  }

  /// The event that was made since this was asked last. Waits for one that is
  /// still being saved.
  Future<PostEventMade?> finished() async {
    final made = await _save;
    _save = null;
    return made;
  }
}
