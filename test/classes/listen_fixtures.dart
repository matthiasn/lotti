import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/listen_data.dart';

const iceSong = ListenData(
  title: 'Thin Ice',
  uri: 'spotify:track:4uLU6hMCjMI75M1A2tKUQC',
  artist: 'The Emperors',
  album: 'Shelf Life',
);

const fishEpisode = ListenData(
  title: 'Where the herring went',
  uri: 'spotify:episode:512ojhOuo1ktJprKbVcKyQ',
  artist: 'Deep Water',
);

/// A song by invented penguins, listened to by one.
ListenEntry listenEntry({
  String id = 'listen-1',
  DateTime? at,
  Duration played = const Duration(minutes: 3, seconds: 20),
  ListenData data = iceSong,
  String? text,
  bool isPrivate = false,
}) {
  final from = at ?? DateTime(2019, 11, 5, 9);
  return ListenEntry(
    meta: Metadata(
      id: id,
      createdAt: from,
      updatedAt: from,
      dateFrom: from,
      dateTo: from.add(played),
      private: isPrivate,
    ),
    data: data,
    entryText: text == null ? null : EntryText(plainText: text),
  );
}
