import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/skills/document_skills.dart';

/// One writing skill as the library shows it and the agent uses it: a
/// default, the user's version of a default, or a skill the user made.
class DocumentSkill {
  const new({required this.skill, this.defaultSkill});

  /// The skill in effect: the user's version where there is one.
  final AiConfigSkill skill;

  /// The shipped default this is, or customizes; null for the user's own.
  final AiConfigSkill? defaultSkill;

  /// The id a document records and the agent names: a default's own id, so
  /// a reset never orphans the documents written with it.
  String get id => defaultSkill?.id ?? skill.id;

  /// Whether the user changed this default; Reset undoes that.
  bool get isCustomized => defaultSkill != null && skill.id != defaultSkill!.id;

  /// Whether the user can delete it; a default can only be reset.
  bool get isDeletable => defaultSkill == null;
}

/// The defaults, each in its user version where one is stored, then the
/// user's own skills by name — a user version of a default that no longer
/// ships among them. Stored skills of any other kind are ignored.
List<DocumentSkill> mergeDocumentSkills(Iterable<AiConfig> stored) {
  final customizations = <String, AiConfigSkill>{};
  final own = <AiConfigSkill>[];
  for (final config in stored) {
    if (config is! AiConfigSkill || config.deletedAt != null) continue;
    if (!isStoredDocumentSkillId(config.id)) continue;
    final defaultId = documentSkillDefaultIdOf(config.id);
    // A customized default that no longer ships stays as the user's own.
    if (defaultId != null && findDocumentSkillDefault(defaultId) != null) {
      customizations[defaultId] = config;
    } else {
      own.add(config);
    }
  }
  own.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return [
    for (final skill in documentSkillDefaults)
      DocumentSkill(
        skill: customizations[skill.id] ?? skill,
        defaultSkill: skill,
      ),
    for (final skill in own) DocumentSkill(skill: skill),
  ];
}

/// The user's writing skills over [AiConfigRepository]: they are stored and
/// synced as AI settings, and editing one runs no AI (ADR 0186).
class DocumentSkillLibrary {
  const new(this._repository);

  final AiConfigRepository _repository;

  /// Every skill, again whenever a stored skill changes.
  Stream<List<DocumentSkill>> watch() => _repository
      .watchConfigsByType(AiConfigType.skill)
      .map(mergeDocumentSkills);

  /// Every skill, read once.
  Future<List<DocumentSkill>> list() async => mergeDocumentSkills(
    await _repository.getConfigsByType(AiConfigType.skill),
  );

  /// The skill a document or the agent names by [id], or null.
  Future<DocumentSkill?> find(String id) async {
    for (final skill in await list()) {
      if (skill.id == id) return skill;
    }
    return null;
  }

  /// Saves [skill] with the given fields. A default is saved as the user's
  /// version of it, under the id derived from the default's.
  Future<void> save(
    DocumentSkill skill, {
    required String name,
    required String description,
    required String instructions,
    required String? preferredModelId,
  }) {
    final now = clock.now();
    final defaultSkill = skill.defaultSkill;
    return _repository.saveConfig(
      skill.skill.copyWith(
        id: defaultSkill == null
            ? skill.skill.id
            : documentSkillCustomizationId(defaultSkill.id),
        name: name,
        description: description,
        systemInstructions: instructions,
        preferredModelId: preferredModelId,
        isPreconfigured: false,
        createdAt: skill.isCustomized || defaultSkill == null
            ? skill.skill.createdAt
            : now,
        updatedAt: now,
      ),
    );
  }

  /// Creates a skill of the user's own and returns its id.
  Future<String> create({
    required String name,
    required String description,
    required String instructions,
    required String? preferredModelId,
  }) async {
    final general = findDocumentSkillDefault(documentSkillGeneralId)!;
    final id = newDocumentSkillId();
    final now = clock.now();
    await _repository.saveConfig(
      general.copyWith(
        id: id,
        name: name,
        description: description,
        systemInstructions: instructions,
        preferredModelId: preferredModelId,
        isPreconfigured: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
    return id;
  }

  /// Copies [skill] as a new skill of the user's own named [name], and
  /// returns its id.
  Future<String> duplicate(DocumentSkill skill, {required String name}) async {
    final id = newDocumentSkillId();
    final now = clock.now();
    await _repository.saveConfig(
      skill.skill.copyWith(
        id: id,
        name: name,
        isPreconfigured: false,
        createdAt: now,
        updatedAt: now,
      ),
    );
    return id;
  }

  /// Deletes a skill of the user's own; a default is reset instead.
  Future<void> delete(DocumentSkill skill) => skill.isDeletable
      ? _repository.deleteConfig(skill.skill.id)
      : reset(skill);

  /// Returns a default to the shipped version.
  Future<void> reset(DocumentSkill skill) async {
    if (skill.isCustomized) await _repository.deleteConfig(skill.skill.id);
  }
}

/// The library over the app's AI settings.
final documentSkillLibraryProvider = Provider<DocumentSkillLibrary>(
  (ref) => DocumentSkillLibrary(ref.watch(aiConfigRepositoryProvider)),
);

/// Every writing skill, kept current.
final documentSkillsProvider = StreamProvider<List<DocumentSkill>>(
  (ref) => ref.watch(documentSkillLibraryProvider).watch(),
);
