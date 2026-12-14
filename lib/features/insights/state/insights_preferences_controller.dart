import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/local_preferences.dart';

/// SettingsDb key for the focus-category selection (JSON string list).
const insightsFocusCategoryIdsSettingsKey = 'INSIGHTS_FOCUS_CATEGORY_IDS';

/// Per-device Insights preferences.
///
/// Stored in [SettingsDb], which is local-only (only explicitly-coded keys
/// sync) — matching the Daily OS excluded-categories precedent.
@immutable
class InsightsPreferences {
  new({Set<String> focusCategoryIds = const <String>{}})
    : focusCategoryIds = Set<String>.unmodifiable(focusCategoryIds);

  /// Categories the user counts as "focus" work. Empty = unconfigured,
  /// in which case the KPI row shows only the total.
  final Set<String> focusCategoryIds;

  @override
  bool operator ==(Object other) =>
      other is InsightsPreferences &&
      setEquals(other.focusCategoryIds, focusCategoryIds);

  @override
  int get hashCode => Object.hashAllUnordered(focusCategoryIds);
}

/// Single writer for [InsightsPreferences]: loads once from [SettingsDb],
/// holds state in memory, and persists on every change. SettingsDb writes
/// emit no `UpdateNotifications` token, so dependents must watch this
/// provider — never re-read the database.
class InsightsPreferencesController extends Notifier<InsightsPreferences> {
  InsightsPreferences? _choice;

  @override
  InsightsPreferences build() {
    if (_choice case final choice?) return choice;
    if (!getIt.isRegistered<SettingsDb>()) return InsightsPreferences();
    final raw = ref.watchInitialSetting(
      insightsFocusCategoryIdsSettingsKey,
      source: 'insightsFocusCategories',
    );
    return InsightsPreferences(focusCategoryIds: _decode(raw));
  }

  /// Updates the focus set immediately. An edit wins over a pending read.
  Future<void> toggleFocusCategory(String categoryId) async {
    final next = {...state.focusCategoryIds};
    if (!next.remove(categoryId)) next.add(categoryId);
    final choice = InsightsPreferences(focusCategoryIds: next);
    _choice = choice;
    state = choice;
    if (!getIt.isRegistered<SettingsDb>()) return;
    await ref.savePreference(
      insightsFocusCategoryIdsSettingsKey,
      jsonEncode(next.toList()..sort()),
      source: 'insightsFocusCategories',
    );
  }

  Set<String> _decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const <String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <String>{};
      return decoded.whereType<String>().toSet();
    } catch (_) {
      return const <String>{};
    }
  }
}

final insightsPreferencesControllerProvider =
    NotifierProvider<InsightsPreferencesController, InsightsPreferences>(
      InsightsPreferencesController.new,
      name: 'insightsPreferencesControllerProvider',
    );
