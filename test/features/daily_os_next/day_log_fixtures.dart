import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';

/// What a penguin records on a day in the center of Berlin.
final DateTime logDay = DateTime(2026, 6, 8);

DateTime logAt(int hour, [int minute = 0]) =>
    DateTime(logDay.year, logDay.month, logDay.day, hour, minute);

const brandenburgGate = (52.5163, 13.3777);
const alexanderplatz = (52.5219, 13.4132);
const timesSquare = (40.7580, -73.9855);

Metadata logMeta(
  String id,
  DateTime from, {
  int minutes = 0,
  String? category,
  bool isPrivate = false,
  bool deleted = false,
}) => Metadata(
  id: id,
  createdAt: from,
  updatedAt: from,
  dateFrom: from,
  dateTo: from.add(Duration(minutes: minutes)),
  categoryId: category,
  private: isPrivate,
  deletedAt: deleted ? from : null,
);

Geolocation? _place((num, num)? at, [double? accuracy]) => at == null
    ? null
    : Geolocation(
        createdAt: logDay,
        latitude: at.$1.toDouble(),
        longitude: at.$2.toDouble(),
        geohashString: '',
        accuracy: accuracy,
      );

JournalAudio logAudio(
  String id,
  DateTime at, {
  (num, num)? place,
  double? accuracy,
  String? words,
  String? category,
  bool isPrivate = false,
}) => JournalAudio(
  meta: logMeta(id, at, category: category, isPrivate: isPrivate),
  data: AudioData(
    dateFrom: at,
    dateTo: at,
    audioFile: '$id.m4a',
    audioDirectory: '/audio/',
    duration: const Duration(seconds: 42),
  ),
  entryText: words == null ? null : EntryText(plainText: words),
  geolocation: _place(place, accuracy),
);

JournalImage logPhoto(String id, DateTime at, {(num, num)? place}) =>
    JournalImage(
      meta: logMeta(id, at),
      data: ImageData(
        capturedAt: at,
        imageId: id,
        imageFile: '$id.jpg',
        imageDirectory: '/images/',
      ),
      geolocation: _place(place),
    );

JournalVideo logVideo(String id, DateTime at) => JournalVideo(
  meta: logMeta(id, at),
  data: VideoData(
    capturedAt: at,
    videoFile: '$id.mp4',
    videoDirectory: '/videos/',
    duration: const Duration(seconds: 8),
  ),
);

JournalEntry logTime(
  String id,
  DateTime at, {
  required int minutes,
  (num, num)? place,
  double? accuracy,
  String? category,
  bool deleted = false,
}) => JournalEntry(
  meta: logMeta(
    id,
    at,
    minutes: minutes,
    category: category,
    deleted: deleted,
  ),
  geolocation: _place(place, accuracy),
);

JournalEntry logNote(String id, DateTime at, String words) => JournalEntry(
  meta: logMeta(id, at),
  entryText: EntryText(plainText: words),
);
