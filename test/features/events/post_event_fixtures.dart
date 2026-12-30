import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/logic/image_import.dart';
import 'package:lotti/logic/photo_library.dart';
import 'package:material_ui/material_ui.dart';

import '../../classes/social_post_fixtures.dart';
import 'test_utils.dart';

/// When the penguins posted from Nuuk.
final nuukPostAt = DateTime(2019, 9, 19, 14, 20);

Geolocation nuuk(DateTime at) => Geolocation(
  createdAt: at,
  latitude: 64.18,
  longitude: -51.72,
  geohashString: '',
);

SocialPostEntry nuukPost({
  String id = 'nuuk-post',
  DateTime? at,
  String? text = 'The whole harbour came out to wave.',
  String? categoryId,
  bool? private,
  bool hasPlace = true,
  List<String> mediaIds = const [],
}) {
  final post = socialPostEntry(
    id: id,
    at: at ?? nuukPostAt,
    text: text,
    data: SocialPostData(
      platform: SocialPlatform.instagram,
      mediaIds: mediaIds,
    ),
  );
  return post.copyWith(
    meta: post.meta.copyWith(categoryId: categoryId, private: private),
    geolocation: hasPlace ? nuuk(at ?? nuukPostAt) : null,
  );
}

LibraryPhoto libraryPhoto(DateTime at, {ImageProvider? image}) => LibraryPhoto(
  id: 'photo-${at.month}-${at.day}-${at.hour}-${at.minute}',
  at: at,
  thumbnail: image ?? testImage(),
);

/// The photos of a trip from 17 to 21 September 2019, six a day but the last,
/// and one from a week before it.
List<LibraryPhoto> nuukPhotos({ImageProvider Function(int index)? image}) => [
  for (final (index, at) in [
    DateTime(2019, 9, 11, 9),
    for (final (day, count) in [(17, 6), (18, 6), (19, 6), (20, 6), (21, 4)])
      for (var i = 0; i < count; i++) DateTime(2019, 9, day, 9 + i),
  ].indexed)
    libraryPhoto(at, image: image?.call(index)),
];

/// A photo library that holds [photos].
class FakePhotoLibrary implements PhotoLibrary {
  new({
    List<LibraryPhoto>? photos,
    this.access = PhotoAccess.all,
    Map<String, ({double latitude, double longitude})>? places,
    this.broken = const {},
    this.onImport,
  }) : photos = photos ?? nuukPhotos(),
       places = places ?? {};

  List<LibraryPhoto> photos;
  PhotoAccess access;

  /// Where photos were taken, by id.
  final Map<String, ({double latitude, double longitude})> places;

  /// Holds back every answer to where a photo was taken.
  Future<void>? placesWait;

  /// The photos that cannot be read: null from the import for false, an error
  /// for true.
  final Map<String, bool> broken;

  /// Stands in for what the import saves.
  final Future<void> Function(String id, String? linkedId)? onImport;

  final asked = <({DateTime from, DateTime to})>[];
  final askedForMore = <PhotoAccess>[];
  final imported = <({String id, String? linkedId, String? categoryId})>[];

  @override
  Future<PhotosThen> between(DateTime from, DateTime to) async {
    asked.add((from: from, to: to));
    return (
      access: access,
      photos: access == PhotoAccess.none
          ? const <LibraryPhoto>[]
          : [
              for (final photo in photos)
                if (!photo.at.isBefore(from) && photo.at.isBefore(to)) photo,
            ],
    );
  }

  @override
  Future<ImportedImage?> import(
    LibraryPhoto photo, {
    String? linkedId,
    String? categoryId,
  }) async {
    switch (broken[photo.id]) {
      case true:
        throw StateError('cannot read ${photo.id}');
      case false:
        return null;
      case null:
        imported.add((
          id: photo.id,
          linkedId: linkedId,
          categoryId: categoryId,
        ));
        final id = 'image-${photo.id}';
        await onImport?.call(id, linkedId);
        return (id: id, created: true);
    }
  }

  @override
  Future<({double latitude, double longitude})?> placeOf(
    LibraryPhoto photo,
  ) async {
    await placesWait;
    return places[photo.id];
  }

  @override
  Future<void> askForMore(PhotoAccess access) async => askedForMore.add(access);
}
