import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/utils/video_utils.dart';

/// A photo or video of a moment, copied into Lotti's temporary files. `at` is
/// null when Apple does not say when it was taken.
typedef MomentPhoto = ({String path, DateTime? at, bool isVideo});

/// How a state of mind was logged in Apple Health.
enum MomentMood {
  veryUnpleasant,
  unpleasant,
  slightlyUnpleasant,
  neutral,
  slightlyPleasant,
  pleasant,
  veryPleasant,
}

/// A workout of a moment. `name` is null before iOS 26.
typedef MomentWorkout = ({String? name, double? metres, Duration? duration});

/// The one moment the user picked from Apple's Journaling Suggestions.
@immutable
class AppleMoment {
  const new({
    required this.title,
    this.from,
    this.to,
    this.photos = const [],
    this.missingPhotos = 0,
    this.places = const [],
    this.coordinates,
    this.people = const [],
    this.heard = const [],
    this.workouts = const [],
    this.steps = 0,
    this.mood,
    this.question,
  });

  /// Reads what `ios/Runner/AppleMoments.swift` sends. Anything it does not
  /// know is passed over.
  factory fromChannel(Map<dynamic, dynamic> moment) {
    Iterable<Map<dynamic, dynamic>> all(String key) =>
        (moment[key] as List? ?? const []).whereType<Map<dynamic, dynamic>>();
    final photos = all('photos').toList();
    final places = all('places').toList();
    final question = (moment['question'] as String?)?.trim() ?? '';
    return AppleMoment(
      title: (moment['title'] as String? ?? '').trim(),
      from: _date(moment['from']),
      to: _date(moment['to']),
      photos: [
        for (final photo in photos)
          if (photo case {'path': final String path})
            (
              path: path,
              at: _date(photo['at']),
              isVideo: photo['video'] == true,
            ),
      ],
      missingPhotos: photos.where((it) => it['path'] is! String).length,
      places: {
        for (final place in places)
          if (place case {'name': final String name}) name,
      }.toList(),
      coordinates: [
        for (final place in places)
          if (place case {
            'latitude': final double latitude,
            'longitude': final double longitude,
          })
            (latitude: latitude, longitude: longitude),
      ].firstOrNull,
      people: {
        ...(moment['people'] as List? ?? const []).whereType<String>(),
      }.toList(),
      heard: {
        for (final work in all('heard'))
          [
            work['title'],
            work['by'],
          ].whereType<String>().where((it) => it.isNotEmpty).join(', '),
      }.where((it) => it.isNotEmpty).toList(),
      workouts: [
        for (final workout in all('workouts'))
          (
            name: workout['name'] as String?,
            metres: (workout['metres'] as num?)?.toDouble(),
            duration: switch (workout['seconds']) {
              final int seconds => Duration(seconds: seconds),
              _ => null,
            },
          ),
      ],
      steps: moment['steps'] as int? ?? 0,
      mood: MomentMood.values.asNameMap()[moment['mood']],
      question: question.isEmpty ? null : question,
    );
  }

  final String title;
  final DateTime? from;
  final DateTime? to;

  /// The photos and videos.
  final List<MomentPhoto> photos;

  /// How many of them the system named, but whose files could not be read.
  final int missingPhotos;

  /// What the places are called.
  final List<String> places;

  /// The first place that is on a map.
  final ({double latitude, double longitude})? coordinates;

  /// The contacts, by the names the address book has for them.
  final List<String> people;

  /// Songs, podcasts and other media, each with who it is by.
  final List<String> heard;
  final List<MomentWorkout> workouts;
  final int steps;
  final MomentMood? mood;

  /// A question of Apple's to think about. It has no event to it.
  final String? question;

  static DateTime? _date(Object? milliseconds) => milliseconds is int
      ? DateTime.fromMillisecondsSinceEpoch(milliseconds)
      : null;
}

/// Apple's Journaling Suggestions.
///
/// The picker is Apple's own (`ios/Runner/AppleMoments.swift`). Lotti gets what
/// was picked in it, and is not told what else was offered or why nothing was
/// picked. An iPhone has it from iOS 17.2 on and an iPad from iPadOS 26 on;
/// everywhere else [isSupported] is false and nothing asks for it.
class AppleMoments {
  static const channel = MethodChannel('com.matthiasn.lotti/moments');

  Completer<AppleMoment?>? _waiting;

  /// The number of the last [pick]. A slow answer to one before it is not
  /// taken for this one's.
  int _pick = 0;

  /// Called when a notification of Apple's was tapped while Lotti was running.
  VoidCallback? _onTapped;

  /// Whether this device can suggest moments at all.
  Future<bool> isSupported() async {
    if (!isIOS) return false;
    try {
      return await channel.invokeMethod<bool>('isSupported') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens the picker and answers what is picked in it. Apple does not say when
  /// it is closed without a choice, so then this answers null only once it is
  /// asked again. Throws a [StateError] when the picker cannot be opened.
  ///
  /// With [suggestion], what [takeTapped] answered, it opens at the moment the
  /// notification was about.
  Future<AppleMoment?> pick({String? suggestion}) async {
    _waiting?.complete(null);
    final waiting = _waiting = Completer<AppleMoment?>();
    final number = ++_pick;
    channel.setMethodCallHandler(_called);
    final isOpen = await channel.invokeMethod<bool>('pick', {
      'number': number,
      'suggestion': suggestion,
    });
    if (!(isOpen ?? false)) {
      _waiting = null;
      throw StateError('The journaling suggestions could not be opened');
    }
    return waiting.future;
  }

  Future<void> _called(MethodCall call) async {
    if (call.method == 'tapped') return _onTapped?.call();
    if (call.method != 'picked') return;
    final picked = call.arguments as Map<dynamic, dynamic>;
    final moment = AppleMoment.fromChannel(picked);
    final waiting = _waiting;
    if (waiting == null || picked['pick'] != _pick) return discard(moment);
    waiting.complete(moment);
    _waiting = null;
  }

  /// Has [onTapped] called from now on when a notification of Apple's is tapped
  /// while Lotti is running, in place of what was called before.
  void listen(VoidCallback onTapped) {
    _onTapped = onTapped;
    channel.setMethodCallHandler(_called);
  }

  /// The id in the notification that was tapped last, once: empty for one that
  /// only reminds to write, null when there is none.
  Future<String?> takeTapped() async {
    try {
      return await channel.invokeMethod<String>('takeTapped');
    } on MissingPluginException {
      // An iOS before 17.2.
      return null;
    }
  }

  /// Deletes the copies of the photos and videos of [moment].
  Future<void> discard(AppleMoment moment) async {
    for (final path in [
      for (final photo in moment.photos) ...[
        photo.path,
        // The preview picture the draft made of it.
        if (photo.isVideo) videoPosterPath(photo.path),
      ],
    ]) {
      try {
        await File(path).delete();
      } on FileSystemException {
        // The system clears its temporary files as well.
      }
    }
  }
}

final Provider<AppleMoments> appleMomentsProvider = Provider<AppleMoments>(
  (ref) => AppleMoments(),
  name: 'appleMomentsProvider',
);

/// Whether a moment can be picked on this device; false until known.
final FutureProvider<bool> momentsSupportedProvider = FutureProvider<bool>(
  (ref) => ref.watch(appleMomentsProvider).isSupported(),
  name: 'momentsSupportedProvider',
);
