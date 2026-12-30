import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/health.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/logic/persistence_create_ops.dart';
import 'package:lotti/logic/persistence_definition_ops.dart';
import 'package:lotti/logic/persistence_entries.dart';
import 'package:lotti/logic/persistence_logic_contract.dart';
import 'package:lotti/logic/persistence_services.dart';
import 'package:lotti/logic/persistence_update_ops.dart';
import 'package:lotti/logic/persistence_updates.dart';

export 'package:lotti/logic/persistence_logic_contract.dart'
    show PersistenceLogicContract;

/// Central persistence facade.
///
/// Behaviour lives in five collaborators wired together through this facade;
/// every public method is a thin delegator so mocktail mocks of
/// [PersistenceLogic] still intercept every call (the mixin layout this
/// replaced existed for the same reason). The facade implements
/// [PersistenceLogicContract] and injects itself into each collaborator, so
/// cross-collaborator calls dispatch back through it. That keeps the
/// virtual-override semantics test subclasses rely on: overriding
/// [updateDbEntity] or [updateMetadata] on a subclass still intercepts the
/// calls made from inside [updateJournalEntity], [createDbEntity], etc.
class PersistenceLogic implements PersistenceLogicContract {
  /// [services] are handed to every collaborator; the composition root
  /// builds them (`buildPersistenceServices`).
  new({required PersistenceServices services}) {
    _create = PersistenceCreateOps(this, services);
    _definitions = PersistenceDefinitionOps(this, services);
    _updateOps = PersistenceUpdateOps(this, services);
    _entries = PersistenceEntries(this, services);
    _updates = PersistenceUpdates(this, services);
  }

  late final PersistenceCreateOps _create;
  late final PersistenceDefinitionOps _definitions;
  late final PersistenceUpdateOps _updateOps;
  late final PersistenceEntries _entries;
  late final PersistenceUpdates _updates;

  // --- Metadata (PersistenceEntries) ---------------------------------------

  @override
  Future<Metadata> createMetadata({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? uuidV5Input,
    bool? private,
    List<String>? labelIds,
    String? categoryId,
    bool? starred,
    EntryFlag? flag,
    String? id,
  }) => _entries.createMetadata(
    dateFrom: dateFrom,
    dateTo: dateTo,
    uuidV5Input: uuidV5Input,
    private: private,
    labelIds: labelIds,
    categoryId: categoryId,
    starred: starred,
    flag: flag,
    id: id,
  );

  @override
  Future<Metadata> updateMetadata(
    Metadata metadata, {
    DateTime? dateFrom,
    DateTime? dateTo,
    String? categoryId,
    bool clearCategoryId = false,
    DateTime? deletedAt,
    List<String>? labelIds,
    bool clearLabelIds = false,
  }) => _entries.updateMetadata(
    metadata,
    dateFrom: dateFrom,
    dateTo: dateTo,
    categoryId: categoryId,
    clearCategoryId: clearCategoryId,
    deletedAt: deletedAt,
    labelIds: labelIds,
    clearLabelIds: clearLabelIds,
  );

  // --- Entry creation (public wrappers, PersistenceEntries) ----------------

  Future<QuantitativeEntry?> createQuantitativeEntry(QuantitativeData data) =>
      _entries.createQuantitativeEntry(data);

  Future<WorkoutEntry?> createWorkoutEntry(WorkoutData data) =>
      _entries.createWorkoutEntry(data);

  Future<bool> createSurveyEntry({
    required SurveyData data,
    String? linkedId,
  }) => _entries.createSurveyEntry(data: data, linkedId: linkedId);

  Future<MeasurementEntry?> createMeasurementEntry({
    required MeasurementData data,
    required bool private,
    String? linkedId,
    String? comment,
  }) => _entries.createMeasurementEntry(
    data: data,
    private: private,
    linkedId: linkedId,
    comment: comment,
  );

  Future<HabitCompletionEntry?> createHabitCompletionEntry({
    required HabitCompletionData data,
    required HabitDefinition? habitDefinition,
    String? linkedId,
    String? comment,
    Future<bool> Function()? precondition,
  }) => _entries.createHabitCompletionEntry(
    precondition: precondition,
    data: data,
    habitDefinition: habitDefinition,
    linkedId: linkedId,
    comment: comment,
  );

  /// Creates a task, optionally using a stable [id] supplied by its caller,
  /// or one derived from [uuidV5Input] (see `MetadataService.generateId`).
  /// Existing identities are never overwritten by this insert-only path.
  Future<Task?> createTaskEntry({
    required TaskData data,
    required EntryText entryText,
    String? linkedId,
    String? categoryId,
    List<String>? labelIds,
    bool? private,
    String? id,
    String? uuidV5Input,
  }) => _entries.createTaskEntry(
    data: data,
    entryText: entryText,
    linkedId: linkedId,
    categoryId: categoryId,
    labelIds: labelIds,
    private: private,
    id: id,
    uuidV5Input: uuidV5Input,
  );

  Future<AiResponseEntry?> createAiResponseEntry({
    required AiResponseData data,
    DateTime? dateFrom,
    String? linkedId,
    String? categoryId,
    String? id,
  }) => _entries.createAiResponseEntry(
    data: data,
    dateFrom: dateFrom,
    linkedId: linkedId,
    categoryId: categoryId,
    id: id,
  );

  Future<JournalEvent?> createEventEntry({
    required EventData data,
    required EntryText entryText,
    String? linkedId,
    String? categoryId,
    DateTime? dateFrom,
    DateTime? dateTo,
    bool? private,
    Geolocation? geolocation,
  }) => _entries.createEventEntry(
    data: data,
    entryText: entryText,
    linkedId: linkedId,
    categoryId: categoryId,
    dateFrom: dateFrom,
    dateTo: dateTo,
    private: private,
    geolocation: geolocation,
  );

  Future<bool> createLink({
    required String fromId,
    required String toId,
    bool collapsed = false,
    bool hidden = false,
    EntryLinkType linkType = EntryLinkType.basic,
    Future<bool> Function()? precondition,
  }) => _entries.createLink(
    fromId: fromId,
    toId: toId,
    collapsed: collapsed,
    hidden: hidden,
    linkType: linkType,
    precondition: precondition,
  );

  @override
  Future<bool?> createDbEntity(
    JournalEntity journalEntity, {
    bool shouldAddGeolocation = true,
    bool enqueueSync = true,
    String? linkedId,
    bool linkCollapsed = false,
    Future<bool> Function()? precondition,
  }) => _entries.createDbEntity(
    journalEntity,
    precondition: precondition,
    shouldAddGeolocation: shouldAddGeolocation,
    enqueueSync: enqueueSync,
    linkedId: linkedId,
    linkCollapsed: linkCollapsed,
  );

  // --- Entry-creation builders (PersistenceCreateOps) ----------------------

  @override
  Future<QuantitativeEntry?> createQuantitativeEntryImpl(
    QuantitativeData data,
  ) => _create.createQuantitativeEntryImpl(data);

  @override
  Future<WorkoutEntry?> createWorkoutEntryImpl(WorkoutData data) =>
      _create.createWorkoutEntryImpl(data);

  @override
  Future<bool> createSurveyEntryImpl({
    required SurveyData data,
    String? linkedId,
  }) => _create.createSurveyEntryImpl(data: data, linkedId: linkedId);

  @override
  Future<MeasurementEntry?> createMeasurementEntryImpl({
    required MeasurementData data,
    required bool private,
    String? linkedId,
    String? comment,
  }) => _create.createMeasurementEntryImpl(
    data: data,
    private: private,
    linkedId: linkedId,
    comment: comment,
  );

  @override
  Future<HabitCompletionEntry?> createHabitCompletionEntryImpl({
    required HabitCompletionData data,
    required HabitDefinition? habitDefinition,
    String? linkedId,
    String? comment,
    Future<bool> Function()? precondition,
  }) => _create.createHabitCompletionEntryImpl(
    precondition: precondition,
    data: data,
    habitDefinition: habitDefinition,
    linkedId: linkedId,
    comment: comment,
  );

  @override
  Future<Task?> createTaskEntryImpl({
    required TaskData data,
    required EntryText entryText,
    String? linkedId,
    String? categoryId,
    List<String>? labelIds,
    bool? private,
    String? id,
    String? uuidV5Input,
  }) => _create.createTaskEntryImpl(
    data: data,
    entryText: entryText,
    linkedId: linkedId,
    categoryId: categoryId,
    labelIds: labelIds,
    private: private,
    id: id,
    uuidV5Input: uuidV5Input,
  );

  @override
  Future<AiResponseEntry?> createAiResponseEntryImpl({
    required AiResponseData data,
    DateTime? dateFrom,
    String? linkedId,
    String? categoryId,
    String? id,
  }) => _create.createAiResponseEntryImpl(
    data: data,
    dateFrom: dateFrom,
    linkedId: linkedId,
    categoryId: categoryId,
    id: id,
  );

  @override
  Future<JournalEvent?> createEventEntryImpl({
    required EventData data,
    required EntryText entryText,
    String? linkedId,
    String? categoryId,
    DateTime? dateFrom,
    DateTime? dateTo,
    bool? private,
    Geolocation? geolocation,
  }) => _create.createEventEntryImpl(
    data: data,
    entryText: entryText,
    linkedId: linkedId,
    categoryId: categoryId,
    dateFrom: dateFrom,
    dateTo: dateTo,
    private: private,
    geolocation: geolocation,
  );

  // --- Entry updates (public wrappers, PersistenceUpdates) -----------------

  Future<bool> updateJournalEntityText(
    String journalEntityId,
    EntryText entryText,
    DateTime dateTo,
  ) => _updates.updateJournalEntityText(journalEntityId, entryText, dateTo);

  Future<bool> updateJournalEntry({
    required String journalEntityId,
    EntryText? entryText,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) => _updates.updateJournalEntry(
    journalEntityId: journalEntityId,
    entryText: entryText,
    dateFrom: dateFrom,
    dateTo: dateTo,
  );

  /// Applies [change] to the stored entry and writes the result on that row
  /// ([PersistenceUpdateOps.updateEntity]). Returns whether it is stored.
  @override
  Future<bool> updateEntity(
    String journalEntityId,
    JournalEntity? Function(JournalEntity stored) change,
  ) => _updateOps.updateEntity(journalEntityId, change);

  /// Applies [change] to the stored task's data, and [entryText] when
  /// given ([PersistenceUpdateOps.updateTaskImpl]). Returns the task as
  /// stored afterwards, or `null` when it does not exist or the write failed.
  Future<Task?> updateTask({
    required String journalEntityId,
    required TaskData Function(TaskData stored) change,
    EntryText? entryText,
    bool Function(Task stored)? onlyIf,
  }) => _updates.updateTask(
    journalEntityId: journalEntityId,
    change: change,
    entryText: entryText,
    onlyIf: onlyIf,
  );

  Future<bool> updateEvent({
    required String journalEntityId,
    required EventData data,
    EntryText? entryText,
  }) => _updates.updateEvent(
    journalEntityId: journalEntityId,
    data: data,
    entryText: entryText,
  );

  @override
  void addGeolocation(String journalEntityId) =>
      _updates.addGeolocation(journalEntityId);

  Future<bool> updateJournalEntity(
    JournalEntity journalEntity,
    Metadata metadata, {
    Future<bool> Function()? precondition,
    bool keepStoredLabels = true,
  }) => _updates.updateJournalEntity(
    journalEntity,
    metadata,
    precondition: precondition,
    keepStoredLabels: keepStoredLabels,
  );

  @override
  Future<bool?> updateDbEntity(
    JournalEntity journalEntity, {
    String? linkedId,
    bool enqueueSync = true,
    Future<void> Function()? beforeNotify,
    Future<bool> Function()? precondition,
  }) => _updates.updateDbEntity(
    journalEntity,
    linkedId: linkedId,
    enqueueSync: enqueueSync,
    beforeNotify: beforeNotify,
    precondition: precondition,
  );

  // --- Entry-update builders (PersistenceUpdateOps) ------------------------

  @override
  Future<bool> updateJournalEntityTextImpl(
    String journalEntityId,
    EntryText entryText,
    DateTime dateTo,
  ) => _updateOps.updateJournalEntityTextImpl(
    journalEntityId,
    entryText,
    dateTo,
  );

  @override
  Future<bool> updateJournalEntryImpl({
    required String journalEntityId,
    EntryText? entryText,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) => _updateOps.updateJournalEntryImpl(
    journalEntityId: journalEntityId,
    entryText: entryText,
    dateFrom: dateFrom,
    dateTo: dateTo,
  );

  @override
  Future<Task?> updateTaskImpl({
    required String journalEntityId,
    required TaskData Function(TaskData stored) change,
    EntryText? entryText,
    bool Function(Task stored)? onlyIf,
  }) => _updateOps.updateTaskImpl(
    journalEntityId: journalEntityId,
    change: change,
    entryText: entryText,
    onlyIf: onlyIf,
  );

  @override
  Future<bool> updateEventImpl({
    required String journalEntityId,
    required EventData data,
    EntryText? entryText,
  }) => _updateOps.updateEventImpl(
    journalEntityId: journalEntityId,
    data: data,
    entryText: entryText,
  );

  // --- Definitions / config flags ------------------------------------------

  Future<int> upsertEntityDefinition(EntityDefinition entityDefinition) =>
      _updates.upsertEntityDefinition(entityDefinition);

  /// See [PersistenceDefinitionOps.seedEntityDefinitionImpl].
  Future<int> seedEntityDefinition(EntityDefinition definition) =>
      _definitions.seedEntityDefinitionImpl(definition);

  /// See [PersistenceDefinitionOps.updateCategoryImpl].
  Future<bool> updateCategory(
    String id,
    CategoryDefinition? Function(CategoryDefinition stored) change,
  ) => _definitions.updateCategoryImpl(id, change);

  @override
  Future<int> upsertDashboardDefinition(DashboardDefinition dashboard) =>
      _updates.upsertDashboardDefinition(dashboard);

  Future<void> setConfigFlag(ConfigFlag configFlag) =>
      _updates.setConfigFlag(configFlag);

  Future<int> deleteDashboardDefinition(DashboardDefinition dashboard) =>
      _updates.deleteDashboardDefinition(dashboard);

  @override
  Future<int> upsertEntityDefinitionImpl(EntityDefinition entityDefinition) =>
      _definitions.upsertEntityDefinitionImpl(entityDefinition);

  @override
  Future<int> upsertDashboardDefinitionImpl(DashboardDefinition dashboard) =>
      _definitions.upsertDashboardDefinitionImpl(dashboard);

  @override
  Future<void> setConfigFlagImpl(ConfigFlag configFlag) =>
      _definitions.setConfigFlagImpl(configFlag);

  @override
  Future<int> deleteDashboardDefinitionImpl(DashboardDefinition dashboard) =>
      _definitions.deleteDashboardDefinitionImpl(dashboard);
}
