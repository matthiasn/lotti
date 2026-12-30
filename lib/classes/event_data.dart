import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/change_source.dart';
import 'package:lotti/classes/event_status.dart';

part 'event_data.freezed.dart';
part 'event_data.g.dart';

/// How new an event was to the user, their own word on it. Apart from the
/// stars, which say how much they liked it.
enum EventNovelty { routine, different, firstTime }

/// How strongly an event hit the user, whether it felt good or bad.
enum EventIntensity { light, clear, deep }

/// What the user said when asked whether a model may read an event that was
/// made of a moment Apple suggested. There is no value for yes: with it the
/// event is one like any other.
enum EventModelConsent { asked, declined }

@freezed
abstract class EventData with _$EventData {
  const factory({
    required String title,
    required double stars,
    required EventStatus status,

    /// Id of a linked `JournalImage` used as the event's cover art. New events
    /// have none until the user picks one (or one is derived from a linked
    /// photo); the UI falls back to a category-tinted card.
    String? coverArtId,

    /// Horizontal crop offset for the cover art (0.0 = left … 1.0 = right).
    @Default(0.5) double coverArtCropX,

    /// The language the event's record is kept in (a `SupportedLanguage`
    /// code such as `de`): the event agent's recap and suggestions, the
    /// analyses of its photos and the summaries of its recordings are all
    /// written in it. Null until the agent reads it from the first voice memo
    /// or the user picks one.
    String? languageCode,

    /// Who set [languageCode] — the agent (from a voice memo) or the user.
    /// The agent only ever fills an empty language; the user can change it
    /// any time. Defaults to [ChangeSource.user], the safe reading for a
    /// value whose author is unknown.
    @Default(ChangeSource.user)
    @JsonKey(unknownEnumValue: ChangeSource.user)
    ChangeSource languageSource,

    /// How new it was. Null while the user has not said; a value a newer
    /// build wrote and this one does not know reads as that too.
    @JsonKey(
      includeIfNull: false,
      unknownEnumValue: JsonKey.nullForUndefinedEnumValue,
    )
    EventNovelty? novelty,

    /// How strongly it was felt. Null like [novelty].
    @JsonKey(
      includeIfNull: false,
      unknownEnumValue: JsonKey.nullForUndefinedEnumValue,
    )
    EventIntensity? intensity,

    /// Set while no model may read the event ([isHeldFromModels]). A value a
    /// newer build wrote and this one does not know holds it back as well.
    @JsonKey(
      includeIfNull: false,
      unknownEnumValue: EventModelConsent.declined,
    )
    EventModelConsent? modelConsent,
  }) = _EventData;

  factory fromJson(Map<String, dynamic> json) => _$EventDataFromJson(json);
}

extension EventDataHold on EventData {
  /// Whether the event waits for the user's yes before any model reads it.
  /// Whatever puts events into a prompt, or runs a model on its own for one,
  /// leaves these out (ADR 0240).
  bool get isHeldFromModels => modelConsent != null;
}
