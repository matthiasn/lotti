/// The few settings keys the Matrix stack reads and writes — the sync room
/// id, the legacy last-read marker, the megolm rotation marker — as a store
/// the stack can hold without holding `SettingsDb` (ADR 0142).
///
/// `SettingsDb` implements this on the UI isolate; the sync isolate, which
/// owns no settings connection, has it answered from there over the port,
/// under the same key names.
abstract interface class SyncKeyValueStore {
  /// The value stored under [key], or null.
  Future<String?> itemByKey(String key);

  /// Stores [value] under [key], replacing what was there.
  Future<int> saveSettingsItem(String key, String value);

  /// Removes [key]; a missing key is not an error.
  Future<void> removeSettingsItem(String key);
}
