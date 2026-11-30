/// How a stored journal time names one instant on every device.
///
/// Journal metadata times (`dateFrom`, `createdAt`, `updatedAt`) are written
/// as the writer's local wall-clock components without an offset, beside the
/// `utcOffset` the entry was last stamped with. A reader in another zone
/// parses the same components as a different instant, so anything devices
/// must agree on — a calendar day, the order of two edits — reads the instant
/// rebuilt from the components and the offset (ADR 0114).
library;

/// The instant a journal time [stored] names on every device.
///
/// The entry's own [utcOffsetMinutes] (the device's offset when the entry
/// was last stamped) turns the stored components back into the instant the
/// writer meant. A value already in UTC, or one without a recorded offset,
/// is taken as it is.
DateTime storedInstant(DateTime stored, int? utcOffsetMinutes) {
  if (stored.isUtc || utcOffsetMinutes == null) return stored.toUtc();
  return DateTime.utc(
    stored.year,
    stored.month,
    stored.day,
    stored.hour,
    stored.minute,
    stored.second,
    stored.millisecond,
    stored.microsecond,
  ).subtract(Duration(minutes: utcOffsetMinutes));
}
