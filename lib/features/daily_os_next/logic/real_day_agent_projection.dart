part of 'real_day_agent.dart';

/// Projection helpers translating persistence entities into the
/// day-agent view models. Lives in an extension part so the adapter
/// file stays focused on the DayAgentInterface implementation;
/// same-library extensions retain access to the agent's private
/// fields and statics.
extension RealDayAgentProjection on RealDayAgent {
  Future<DayAgentCategory> _resolveCategory(String? categoryId) async {
    if (categoryId == null || categoryId.isEmpty) {
      return RealDayAgent._fallbackCategory;
    }
    final cached = _categoryCache[categoryId];
    if (cached != null) return cached;
    final def = await journalDb.getCategoryById(categoryId);
    final projected = def == null
        ? RealDayAgent._fallbackCategory.copyWith(id: categoryId)
        : _projectCategory(def);
    _categoryCache[categoryId] = projected;
    return projected;
  }

  DayAgentCategory _projectCategory(CategoryDefinition def) {
    final raw = (def.color ?? '').replaceFirst('#', '');
    // Normalise to the 6-char `RRGGBB` shape DayAgentCategory expects.
    final colorHex = raw.length >= 6
        ? raw.substring(0, 6)
        : (raw.isEmpty ? RealDayAgent._fallbackCategory.colorHex : raw);
    return DayAgentCategory(id: def.id, name: def.name, colorHex: colorHex);
  }

  Future<DraftPlan> _projectDayPlan(
    DayPlanEntity entity,
    DateTime dayDate,
  ) async {
    final blocks = <TimeBlock>[];
    for (final raw in entity.data.plannedBlocks) {
      blocks.add(await _projectPlannedBlock(raw));
    }
    final bands = [
      for (final band in entity.energyBands) _projectEnergyBand(band),
    ];
    // Dropped blocks should not contribute to the capacity meter, but buffers
    // still reserve real minutes in the user's day — but not the one that
    // says when they leave.
    final scheduledMinutes = blocks
        .where(
          (block) => block.state != TimeBlockState.dropped && !block.isLeaving,
        )
        .fold<int>(0, (sum, block) => sum + block.duration.inMinutes);
    return DraftPlan(
      dayDate: dayDate,
      blocks: blocks,
      bands: bands,
      capacityMinutes: entity.capacityMinutes,
      scheduledMinutes: scheduledMinutes,
      agendaItems: _agendaFor(blocks),
      leftOpenTaskIds: entity.data.leftOpenTaskIds,
      askedGoalId: entity.data.askedGoalId,
    );
  }

  /// Build agenda items from drafted blocks. Buffers are dropped
  /// (they are plumbing, not intent). Blocks of one task or event are
  /// grouped; standalone blocks become one agenda item each so
  /// the Agenda surface mirrors the Day timeline instead of going
  /// silent when the model has not linked tasks yet.
  List<AgendaItem> _agendaFor(List<TimeBlock> blocks) {
    final groups = <String, List<TimeBlock>>{};
    final standalone = <TimeBlock>[];
    for (final block in blocks) {
      if (block.state == TimeBlockState.dropped) continue;
      if (block.type == TimeBlockType.buffer) continue;
      final linkedId = block.linkedId;
      if (linkedId != null) {
        groups.putIfAbsent(linkedId, () => <TimeBlock>[]).add(block);
      } else {
        standalone.add(block);
      }
    }

    AgendaItem build({
      required String id,
      required String title,
      required DayAgentCategory category,
      required List<TimeBlock> linked,
    }) {
      final estimate = linked.fold<int>(
        0,
        (acc, b) => acc + b.duration.inMinutes,
      );
      final state = linked.any((b) => b.state == TimeBlockState.inProgress)
          ? AgendaItemState.inProgress
          : (linked.every((b) => b.state == TimeBlockState.completed)
                ? AgendaItemState.done
                : AgendaItemState.open);
      return AgendaItem(
        id: id,
        title: title,
        category: category,
        linkedBlockIds: linked.map((b) => b.id).toList(),
        taskId: linked.first.taskId,
        eventId: linked.first.eventId,
        totalEstimateMinutes: estimate,
        state: state,
      );
    }

    return [
      for (final entry in groups.entries)
        build(
          id: 'agenda_${entry.key}',
          title: entry.value.first.title,
          category: entry.value.first.category,
          linked: entry.value,
        ),
      for (final block in standalone)
        build(
          id: 'agenda_${block.id}',
          title: block.title,
          category: block.category,
          linked: [block],
        ),
    ];
  }

  Future<TimeBlock> _projectPlannedBlock(PlannedBlock block) async {
    final category = await _resolveCategory(block.categoryId);
    return TimeBlock(
      id: block.id,
      title: (block.title?.isNotEmpty ?? false) ? block.title! : 'Untitled',
      start: block.startTime,
      end: block.endTime,
      type: _projectBlockType(block.type),
      state: _projectBlockState(block.state),
      category: category,
      taskId: block.taskId,
      eventId: block.eventId,
      reason: block.reason,
    );
  }

  EnergyBand _projectEnergyBand(DayAgentEnergyBand band) {
    return EnergyBand(
      start: band.start,
      end: band.end,
      level: switch (band.level) {
        DayAgentEnergyLevel.high => EnergyLevel.high,
        DayAgentEnergyLevel.low => EnergyLevel.low,
        DayAgentEnergyLevel.secondWind => EnergyLevel.secondWind,
      },
      label: band.label,
    );
  }

  TimeBlockType _projectBlockType(PlannedBlockType type) {
    switch (type) {
      case PlannedBlockType.ai:
        return TimeBlockType.ai;
      case PlannedBlockType.cal:
        return TimeBlockType.cal;
      case PlannedBlockType.buffer:
        return TimeBlockType.buffer;
      case PlannedBlockType.manual:
        return TimeBlockType.manual;
    }
  }

  TimeBlockState _projectBlockState(PlannedBlockState state) {
    switch (state) {
      case PlannedBlockState.drafted:
        return TimeBlockState.drafted;
      case PlannedBlockState.committed:
        return TimeBlockState.committed;
      case PlannedBlockState.inProgress:
        return TimeBlockState.inProgress;
      case PlannedBlockState.completed:
        return TimeBlockState.completed;
      case PlannedBlockState.dropped:
        return TimeBlockState.dropped;
    }
  }

  /// Projects a stored change set onto the card the user decides on, against
  /// [currentPlan], the plan as saved.
  Future<PlanDiff> _projectPlanDiff({
    required ChangeSetEntity changeSet,
    required DraftPlan currentPlan,
    bool canUndo = false,
  }) async {
    final blocksById = {for (final b in currentPlan.blocks) b.id: b};
    final changes = <PlanDiffChange>[];
    for (var i = 0; i < changeSet.items.length; i++) {
      final item = changeSet.items[i];
      final projected = await _projectChangeItem(
        item: item,
        changeId: '${changeSet.id}_$i',
        itemIndex: i,
        blocksById: blocksById,
      );
      if (projected != null) changes.add(projected);
    }
    return PlanDiff(
      id: changeSet.id,
      changes: changes,
      currentPlan: currentPlan,
      isDraft: isPlanDraftId(changeSet.id),
      replaced: changeSet.items.every(
        (item) => item.status == ChangeItemStatus.retracted,
      ),
      canUndo: canUndo,
      leftOpenCount:
          switch (changeSet.items.firstOrNull?.args[PlanItemArgs.leftOpen]) {
            final List<dynamic> ids => ids.length,
            _ => 0,
          },
    );
  }

  Future<PlanDiffChange?> _projectChangeItem({
    required ChangeItem item,
    required String changeId,
    required int itemIndex,
    required Map<String, TimeBlock> blocksById,
  }) async {
    final kind = switch (item.toolName) {
      'move_block' => PlanDiffChangeKind.moved,
      'add_block' => PlanDiffChangeKind.added,
      'drop_block' => PlanDiffChangeKind.dropped,
      _ => null,
    };
    if (kind == null) return null;
    final args = item.args;
    final blockId = args['blockId'] as String?;
    final existing = blockId != null ? blocksById[blockId] : null;
    DateTime? parseDate(Object? raw) {
      if (raw is! String) return null;
      return DateTime.tryParse(raw);
    }

    final categoryId =
        (args['categoryId'] as String?) ?? existing?.category.id ?? '';
    final category = categoryId.isEmpty
        ? RealDayAgent._fallbackCategory
        : await _resolveCategory(categoryId);
    final title =
        (args['title'] as String?) ?? existing?.title ?? item.humanSummary;
    final reason = (args['reason'] as String?) ?? item.humanSummary;
    final isDraft = isPlanDraftId(changeId);
    final toStart = parseDate(args['toStart']);
    final toEnd = parseDate(args['toEnd']);

    return PlanDiffChange(
      id: changeId,
      kind: kind,
      title: title,
      category: category,
      // A drafted day says why in the planner's words, not row by row.
      reason: isDraft ? '' : reason,
      blockId: blockId,
      // A block that holds an event keeps it, whatever task a change names.
      taskId: existing?.eventId != null
          ? null
          : (args['taskId'] as String?) ?? existing?.taskId,
      eventId: existing?.eventId,
      buffer: switch (args['type']) {
        final String type => type == PlannedBlockType.buffer.name,
        _ => existing?.type == TimeBlockType.buffer,
      },
      removed: isRemovedPlanItem(item),
      timeSuggested: isDraft && args[PlanItemArgs.userTimed] != true,
      fromStart: existing?.start,
      fromEnd: existing?.end,
      toStart: toStart,
      toEnd: toEnd,
      decision: switch (item.status) {
        ChangeItemStatus.confirmed => PlanDiffChangeDecision.accepted,
        ChangeItemStatus.rejected ||
        ChangeItemStatus.retracted => PlanDiffChangeDecision.rejected,
        ChangeItemStatus.pending ||
        ChangeItemStatus.deferred => PlanDiffChangeDecision.pending,
      },
      itemIndex: itemIndex,
    );
  }
}
