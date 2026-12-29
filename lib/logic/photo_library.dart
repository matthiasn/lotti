import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/logic/image_import.dart';
import 'package:lotti/utils/platform.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

/// A photo in the photo library of this device.
@immutable
class LibraryPhoto {
  const new({required this.id, required this.at, required this.thumbnail});

  /// Its id in the library.
  final String id;

  /// When it was taken.
  final DateTime at;
  final ImageProvider thumbnail;
}

/// How much of the photo library the user lets Lotti see.
enum PhotoAccess { all, some, none }

/// What the photo library holds of a time.
typedef PhotosThen = ({PhotoAccess access, List<LibraryPhoto> photos});

/// The photo library of the device, asked by date.
///
/// Only the dates are asked for, and nothing leaves the device: a picture is
/// read when it is shown, and copied when it is imported.
abstract interface class PhotoLibrary {
  /// The photos taken from [from] up to [to], the oldest first.
  Future<PhotosThen> between(DateTime from, DateTime to);

  /// Imports [photo] as the gallery picker would, linked from [linkedId]. Null
  /// when it cannot be read.
  Future<ImportedImage?> import(
    LibraryPhoto photo, {
    String? linkedId,
    String? categoryId,
  });

  /// Where [photo] was taken, or null when it does not say. On Android that is
  /// read from the file, so it is asked for no more photos than are shown.
  Future<({double latitude, double longitude})?> placeOf(LibraryPhoto photo);

  /// Opens the system's page where the user can let Lotti see more.
  Future<void> askForMore(PhotoAccess access);
}

/// The photo library, or null where the system has none: on Linux and Windows
/// photos are files.
final photoLibraryProvider = Provider<PhotoLibrary?>(
  (ref) => isLinux || isWindows ? null : const DevicePhotoLibrary(),
  name: 'photoLibraryProvider',
);

/// What the library on [platform] is asked for the photos taken from [from] up
/// to [to].
///
/// The date filter of `photo_manager` asks Android when a file came onto the
/// device. After a change of phone that is the same day for all photos of the
/// years before. So the day they were taken is asked for, and the other only
/// of a photo that has none.
@visibleForTesting
String photosTakenBetween(
  DateTime from,
  DateTime to, {
  required TargetPlatform platform,
}) {
  if (platform != TargetPlatform.android) {
    final column = const DarwinCustomColumns().createDate;
    // Counted in seconds from the start of 2001 (UTC).
    String date(DateTime at) =>
        'CAST(${at.millisecondsSinceEpoch / 1000 - 978307200}, "NSDate")';
    return '$column >= ${date(from)} AND $column < ${date(to)}';
  }
  final taken = const AndroidMediaColumns().dateTaken;
  final added = const AndroidCustomColumns().createDate;
  final (start, end) = (from.millisecondsSinceEpoch, to.millisecondsSinceEpoch);
  return '($taken >= $start AND $taken < $end) OR '
      '(($taken IS NULL OR $taken = 0) AND '
      '$added >= ${start ~/ 1000} AND $added < ${end ~/ 1000})';
}

/// [PhotoLibrary] over `photo_manager`: Android, iOS and macOS.
///
/// Not covered: all of it is the plugin, which a test cannot stand in for.
// coverage:ignore-start
class DevicePhotoLibrary implements PhotoLibrary {
  const new();

  /// As sharp as a tile of the picker on a dense screen.
  static const _thumbnail = ThumbnailSize.square(320);

  @override
  Future<PhotosThen> between(DateTime from, DateTime to) async {
    final state = await PhotoManager.requestPermissionExtend();
    if (!state.hasAccess) {
      return (access: PhotoAccess.none, photos: const <LibraryPhoto>[]);
    }
    final filter = CustomFilter.sql(
      where: photosTakenBetween(from, to, platform: defaultTargetPlatform),
    );
    final count = await PhotoManager.getAssetCount(
      filterOption: filter,
      type: RequestType.image,
    );
    final assets = count == 0
        ? const <AssetEntity>[]
        : await PhotoManager.getAssetListRange(
            start: 0,
            end: count,
            filterOption: filter,
            type: RequestType.image,
          );
    return (
      access: state == PermissionState.limited
          ? PhotoAccess.some
          : PhotoAccess.all,
      photos: [
        for (final asset in assets)
          LibraryPhoto(
            id: asset.id,
            at: asset.createDateTime,
            thumbnail: AssetEntityImageProvider(
              asset,
              isOriginal: false,
              thumbnailSize: _thumbnail,
            ),
          ),
      ]..sort((a, b) => a.at.compareTo(b.at)),
    );
  }

  @override
  Future<ImportedImage?> import(
    LibraryPhoto photo, {
    String? linkedId,
    String? categoryId,
  }) async {
    final asset = await AssetEntity.fromId(photo.id);
    if (asset == null) return null;
    return importGalleryAsset(
      asset,
      linkedId: linkedId,
      categoryId: categoryId,
    );
  }

  @override
  Future<({double latitude, double longitude})?> placeOf(
    LibraryPhoto photo,
  ) async {
    final place = await (await AssetEntity.fromId(photo.id))?.latlngAsync();
    return switch ((place?.latitude, place?.longitude)) {
      // What Android answers for a photo without a place.
      (0, 0) => null,
      (final latitude?, final longitude?) => (
        latitude: latitude,
        longitude: longitude,
      ),
      _ => null,
    };
  }

  @override
  Future<void> askForMore(PhotoAccess access) => access == PhotoAccess.some
      ? PhotoManager.presentLimited(type: RequestType.image)
      : PhotoManager.openSetting();
}
// coverage:ignore-end
