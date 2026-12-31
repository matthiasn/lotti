import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Rect;
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/photo_window.dart';

/// One change to what is shared, as the user asked for it in their own words.
///
/// It is about entries and stops by their ids, and does nothing before the user
/// has agreed to it.
sealed class EventShareEdit {
  const new();
}

/// Puts photos in, or takes them out.
class TickPhotos extends EventShareEdit {
  const new(this.ids, {required this.on});

  final Set<String> ids;
  final bool on;
}

/// Puts words in, or takes them out.
class TickTexts extends EventShareEdit {
  const new(this.ids, {required this.on});

  final Set<String> ids;
  final bool on;
}

class ShowMap extends EventShareEdit {
  const new({required this.on});

  final bool on;
}

class ShowReport extends EventShareEdit {
  const new({required this.on});

  final bool on;
}

class ShowPeople extends EventShareEdit {
  const new({required this.on});

  final bool on;
}

/// Shows a part of a photo: only that, or that as well.
///
/// Only the user says where it is. [name] is what they called it, and [window]
/// is null until they have drawn it.
class FramePhoto extends EventShareEdit {
  const new(this.id, {required this.isCrop, this.name = '', this.window});

  final String id;
  final bool isCrop;
  final String name;
  final Rect? window;

  FramePhoto drawn(Rect window) =>
      FramePhoto(id, isCrop: isCrop, name: name, window: window);
}

/// Shows all of a photo again, and no detail of it.
class ShowWhole extends EventShareEdit {
  const new(this.id);

  final String id;
}

/// Says with a photo what is on it, or no longer.
class ShowCaption extends EventShareEdit {
  const new(this.id, {required this.on});

  final String id;
  final bool on;
}

/// Puts a stop before another, or at the end.
class MoveStop extends EventShareEdit {
  const new(this.id, {this.before});

  final String id;
  final String? before;
}

/// Something about one photo, but it is not clear which. The user picks it.
class AskWhichPhoto extends EventShareEdit {
  const new(this.candidates, this.then);

  final List<String> candidates;
  final EventShareEdit Function(String id) then;
}

/// Why something is never put in together with the rest.
enum EventShareCaution { spoken, afterEvent, people }

/// An [edit] as the user decides on it.
@immutable
class EventShareRow {
  const new(this.edit, {this.isOn = true, this.caution});

  final EventShareEdit edit;

  /// Whether it will be done.
  final bool isOn;

  /// Why the user has to put it in themselves, if so.
  final EventShareCaution? caution;

  /// Whether the user has yet to say which photo, or what of it.
  bool get isOpen => switch (edit) {
    AskWhichPhoto() || FramePhoto(window: null) => true,
    _ => false,
  };

  EventShareRow toggled() => EventShareRow(edit, isOn: !isOn, caution: caution);
}

/// [edits] as rows to decide on, without those that change nothing, or are about
/// something that is not there.
///
/// Words that were said or imported, whatever came after the event, and the
/// names of people each get a row of their own, which is off.
List<EventShareRow> eventShareRows(
  Iterable<EventShareEdit> edits, {
  required EventShareChoice choice,
  required EventShareSource source,
}) {
  final things = _Things(source);
  final rows = <EventShareRow>[];
  var now = choice;
  void add(EventShareEdit edit, EventShareCaution? caution) {
    rows.add(EventShareRow(edit, isOn: caution == null, caution: caution));
    if (caution == null) now = applied(now, [edit], source);
  }

  for (final edit in edits) {
    switch (edit) {
      case TickPhotos(:final ids, :final on):
        final known = {
          for (final id in ids)
            if (things.photos.containsKey(id) && now.photos.contains(id) != on)
              id,
        };
        final apart = on ? known.where(things.isAfter).toSet() : <String>{};
        final rest = known.difference(apart);
        if (rest.isNotEmpty) add(TickPhotos(rest, on: on), null);
        for (final id in apart) {
          add(TickPhotos({id}, on: on), EventShareCaution.afterEvent);
        }
      case TickTexts(:final ids, :final on):
        final known = {
          for (final id in ids)
            if (things.texts.containsKey(id) && now.texts.contains(id) != on)
              id,
        };
        final apart = on
            ? known.where((it) => things.cautionOf(it) != null).toSet()
            : <String>{};
        final rest = known.difference(apart);
        if (rest.isNotEmpty) add(TickTexts(rest, on: on), null);
        for (final id in apart) {
          add(TickTexts({id}, on: on), things.cautionOf(id));
        }
      case ShowMap(:final on):
        final hasPlaces = source.items.any((it) => it.place != null);
        if (hasPlaces && now.hasMap != on) add(edit, null);
      case ShowReport(:final on):
        if (source.report != null && now.hasReport != on) add(edit, null);
      case ShowPeople(:final on):
        if (source.people != null && now.hasPeople != on) {
          add(edit, on ? EventShareCaution.people : null);
        }
      case FramePhoto(:final id):
        if (things.photos.containsKey(id)) {
          add(edit, things.cautionFor(id, now));
        }
      case ShowWhole(:final id):
        if (now.crops.containsKey(id) || now.details.containsKey(id)) {
          add(edit, null);
        }
      case ShowCaption(:final id, :final on):
        final photo = things.photos[id];
        if (photo == null) continue;
        if (photo.caption != null) {
          if (now.captions.contains(id) != on ||
              on && !now.photos.contains(id)) {
            add(edit, on ? things.cautionFor(id, now) : null);
          }
        } else if (on) {
          // Without one, what the user wrote there says it.
          final notes = {
            for (final it in things.stopOf[id]!.items)
              if (it.text != null &&
                  !it.isPrivate &&
                  things.cautionOf(it.id) == null &&
                  !now.texts.contains(it.id))
                it.id,
          };
          if (notes.isNotEmpty) add(TickTexts(notes, on: true), null);
        }
      case MoveStop():
        final before = now.ordered(source.stops);
        final after = applied(now, [edit], source).ordered(source.stops);
        if (!listEquals(before, after)) add(edit, null);
      case AskWhichPhoto(:final candidates, :final then):
        final known = candidates.where(things.photos.containsKey).toList();
        if (known.isNotEmpty) add(AskWhichPhoto(known, then), null);
    }
  }
  return rows;
}

/// [choice] with [edits] done to it, one after the other. What is not there, or
/// is not decided yet, is left out.
EventShareChoice applied(
  EventShareChoice choice,
  Iterable<EventShareEdit> edits,
  EventShareSource source,
) {
  final things = _Things(source);
  Set<String> ticked(Set<String> before, Iterable<String> ids, bool on) =>
      on ? before.union(ids.toSet()) : before.difference(ids.toSet());
  var now = choice;
  for (final edit in edits) {
    now = switch (edit) {
      TickPhotos(:final ids, :final on) => now.copyWith(
        photos: ticked(now.photos, ids.where(things.photos.containsKey), on),
      ),
      TickTexts(:final ids, :final on) => now.copyWith(
        texts: ticked(now.texts, ids.where(things.texts.containsKey), on),
      ),
      ShowMap(:final on) => now.copyWith(hasMap: on),
      ShowReport(:final on) => now.copyWith(hasReport: on),
      ShowPeople(:final on) => now.copyWith(hasPeople: on),
      FramePhoto(:final id, :final isCrop, window: final window?)
          when things.photos.containsKey(id) =>
        (isCrop
                ? now.cropped(id, clampedWindow(window))
                : now.zoomed(
                    id,
                    clampedWindow(window, bounds: now.crops[id] ?? wholePhoto),
                  ))
            .copyWith(photos: {...now.photos, id}),
      ShowWhole(:final id) => now.cropped(id, null).zoomed(id, null),
      ShowCaption(:final id, :final on)
          when things.photos[id]?.caption != null =>
        now.copyWith(
          captions: ticked(now.captions, [id], on),
          photos: on ? {...now.photos, id} : null,
        ),
      MoveStop(:final id, :final before) => _moved(now, source, id, before),
      FramePhoto() || ShowCaption() || AskWhichPhoto() => now,
    };
  }
  return now;
}

EventShareChoice _moved(
  EventShareChoice choice,
  EventShareSource source,
  String id,
  String? before,
) {
  final order = [for (final stop in choice.ordered(source.stops)) stop.id];
  if (id == before || !order.remove(id)) return choice;
  final place = before == null ? order.length : order.indexOf(before);
  if (place < 0) return choice;
  return choice.copyWith(order: order..insert(place, id));
}

/// What there is to say something about.
class _Things {
  new(EventShareSource source)
    : photos = {
        for (final item in source.items)
          if (item.photoPath != null) item.id: item,
      },
      texts = {
        for (final item in source.items)
          if (item.text != null) item.id: item,
      },
      stopOf = {
        for (final stop in source.stops)
          for (final item in stop.items) item.id: stop,
      };

  final Map<String, EventShareItem> photos;
  final Map<String, EventShareItem> texts;
  final Map<String, EventShareStop> stopOf;

  bool isAfter(String id) => stopOf[id]!.isAfterEvent;

  /// Of the words of an entry.
  EventShareCaution? cautionOf(String id) => isAfter(id)
      ? EventShareCaution.afterEvent
      : texts[id]!.isNote
      ? null
      : EventShareCaution.spoken;

  /// Of a photo that comes in by what is done to it.
  EventShareCaution? cautionFor(String id, EventShareChoice choice) =>
      isAfter(id) && !choice.photos.contains(id)
      ? EventShareCaution.afterEvent
      : null;
}
