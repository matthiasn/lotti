import 'dart:convert';

import 'package:lotti/database/settings_db.dart';

/// A proposed document's text, saved before any of it is stored as a
/// document, so that storing it can be finished — at the next start, or on
/// a retry — without calling the model again (ADR 0187).
class ProposedDocumentDraft {
  const new({
    required this.draftId,
    required this.markdown,
    required this.skillId,
    this.summary,
    this.oneLiner,
    this.skillRevision,
    this.sources = const [],
  });

  /// This generation's id: each writing call is a fresh draft, and its
  /// version id is derived from the proposal's effect key and this.
  final String draftId;
  final String markdown;
  final String? summary;
  final String skillId;
  final String? oneLiner;
  final String? skillRevision;
  final List<String> sources;

  Map<String, Object?> toJson() => {
    'draftId': draftId,
    'markdown': markdown,
    'summary': summary,
    'skillId': skillId,
    'oneLiner': oneLiner,
    'skillRevision': skillRevision,
    'sources': sources,
  };

  /// Null for a record this build cannot read.
  static ProposedDocumentDraft? fromJson(Object? json) {
    if (json case {
      'draftId': final String draftId,
      'markdown': final String markdown,
      'skillId': final String skillId,
    }) {
      String? text(String key) => switch (json[key]) {
        final String value => value,
        _ => null,
      };
      final sources = json['sources'];
      return ProposedDocumentDraft(
        draftId: draftId,
        markdown: markdown,
        skillId: skillId,
        summary: text('summary'),
        oneLiner: text('oneLiner'),
        skillRevision: text('skillRevision'),
        sources: sources is List
            ? sources.whereType<String>().toList()
            : const [],
      );
    }
    return null;
  }
}

/// The device-local record of proposed documents between their writing call
/// and their storage, by the proposal's effect key — and of proposals whose
/// writing call was interrupted before its text was saved, so their card can
/// say that a call may already have run.
///
/// Never synced: the call and its text are this device's. Another device
/// that approves the same proposal writes its own draft (ADR 0187).
class ProposedDocumentDrafts {
  new({required this._settingsDb});

  final SettingsDb _settingsDb;

  /// The settings key prefix of a saved draft.
  static const draftPrefix = 'proposedDocumentDraft:';

  /// The settings key prefix of an interrupted writing call.
  static const unknownPrefix = 'proposedDocumentUnknown:';

  /// The settings key prefix of an interrupted proposal the user dismissed.
  static const dismissedPrefix = 'proposedDocumentDismissed:';

  /// The draft saved for [effectKey], if any.
  Future<ProposedDocumentDraft?> read(String effectKey) async {
    final raw = await _settingsDb.itemByKey('$draftPrefix$effectKey');
    if (raw == null) return null;
    try {
      return ProposedDocumentDraft.fromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  /// Saves [draft] for [effectKey]; the writing call is no longer needed.
  Future<void> save(String effectKey, ProposedDocumentDraft draft) =>
      _settingsDb.saveSettingsItem(
        '$draftPrefix$effectKey',
        jsonEncode(draft.toJson()),
      );

  /// Forgets the draft for [effectKey] and any interrupted call: it is
  /// stored as a document.
  Future<void> clear(String effectKey) async {
    await _settingsDb.removeSettingsItem('$draftPrefix$effectKey');
    await _settingsDb.removeSettingsItem('$unknownPrefix$effectKey');
  }

  /// Records that the writing call for [effectKey] was interrupted with no
  /// text saved: it may have run, and cost money, without a result.
  Future<void> markOutcomeUnknown(String effectKey) =>
      _settingsDb.saveSettingsItem('$unknownPrefix$effectKey', '');

  /// Whether the writing call for [effectKey] was interrupted that way.
  Future<bool> outcomeUnknown(String effectKey) async =>
      await _settingsDb.itemByKey('$unknownPrefix$effectKey') != null;

  /// Records that the user dismissed the interrupted proposal of
  /// [effectKey], whose item stays claimed, and forgets its draft and call:
  /// nothing is left to finish, and its review says it was dismissed.
  Future<void> dismiss(String effectKey) async {
    await clear(effectKey);
    await _settingsDb.saveSettingsItem('$dismissedPrefix$effectKey', '');
  }

  /// Whether the user dismissed the interrupted proposal of [effectKey].
  Future<bool> dismissed(String effectKey) async =>
      await _settingsDb.itemByKey('$dismissedPrefix$effectKey') != null;
}
