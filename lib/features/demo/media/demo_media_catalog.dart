import 'package:lotti/features/demo/media/demo_media_asset.dart';
import 'package:lotti/features/demo/media/generated/demo_earth_tour_digests.g.dart';
import 'package:lotti/features/demo/seed/demo_ids.dart';
import 'package:lotti/features/demo/seed/earth_tour/earth_tour_plan.dart';

/// The categories of the Earth tour, which its photos inherit.
final String earthTourMissionCategoryId = demoUuid('earth-tour-mission');
final String earthTourScienceCategoryId = demoUuid('earth-tour-science');

final Map<String, String> _categoryByProject = {
  for (final project in tourProjects)
    project.key: project.isScience
        ? earthTourScienceCategoryId
        : earthTourMissionCategoryId,
};

String earthTourCategoryOf(String project) => _categoryByProject[project]!;

String earthTourEventId(String key) => demoUuid('earth-tour-event-$key');
String earthTourPersonId(String key) => demoUuid('earth-tour-person-$key');
String earthTourPhotoId(String key, int number) =>
    demoUuid('earth-tour-photo-$key-$number');
String earthTourPortraitId(String key) => demoUuid('earth-tour-portrait-$key');

DemoMediaAsset _earthTour({
  required String id,
  required String fileName,
  required String ownerId,
  required String categoryId,
  required int day,
  required int hour,
  required bool isCover,
}) => DemoMediaAsset(
  id: id,
  fileName: fileName,
  sha256: demoEarthTourDigests[fileName]!,
  taskId: ownerId,
  categoryId: categoryId,
  capturedDaysAgo: day,
  capturedHour: hour,
  isCover: isCover,
  r2Prefix: 'demo/earth-tour/v1',
  directory: 'demo_media/earth_tour/v1',
);

/// The photos of the Earth tour, in the order they were taken, and a portrait
/// of each traveller.
final List<DemoMediaAsset> earthTourMediaAssets = List.unmodifiable([
  for (final event in tourEvents)
    for (var number = 1; number <= event.photos; number++)
      _earthTour(
        id: earthTourPhotoId(event.key, number),
        fileName: '${event.key}-$number.webp',
        ownerId: earthTourEventId(event.key),
        categoryId: earthTourCategoryOf(event.project),
        day: event.day,
        hour: event.hour,
        isCover: number == 1,
      ),
  for (final person in tourPeople)
    _earthTour(
      id: earthTourPortraitId(person),
      fileName: 'portrait-$person.webp',
      ownerId: earthTourPersonId(person),
      categoryId: earthTourMissionCategoryId,
      day: tourEvents.first.day,
      hour: 8,
      isCover: true,
    ),
]);

/// Every photo of the seeded demo world: what is downloaded once the user
/// chose to, and what the size they are shown adds up.
final List<DemoMediaAsset> demoMediaCatalog = List.unmodifiable([
  ...demoMediaAssets,
  ...earthTourMediaAssets,
]);
