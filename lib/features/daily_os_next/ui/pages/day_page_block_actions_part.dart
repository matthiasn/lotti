part of 'day_page.dart';

/// The block editor's actions beyond an edit: remove, link, unlink, create a
/// task or an event. Each writes through the day agent, reloads the plan in
/// place and says what happened; a failure says so and changes nothing.
extension _DayPageBlockActions on _DayPageState {
  DayBlockEditActions _blockActionsFor(TimeBlock block) {
    final linked = block.linkedId != null;
    final eventId = block.eventId;
    final calendar = block.type == TimeBlockType.cal;
    final linkable = !calendar && block.type != TimeBlockType.buffer;
    final free = !linked && linkable;
    // With Events off no page opens an event, so none is offered either.
    final events =
        ref.read(configFlagProvider(enableEventsFlag)).value ?? false;
    return DayBlockEditActions(
      onOpen: eventId != null
          ? (events ? () => nav_service.beamToNamed('/events/$eventId') : null)
          : linked
          ? () => nav_service.beamToNamed('/tasks/${block.linkedId}')
          : null,
      onUnlink: linked && linkable ? () => _unlinkBlock(block) : null,
      onLinkTask: free ? () => _linkTask(block) : null,
      onCreateTask: free ? () => _createTaskForBlock(block) : null,
      onLinkEvent: free && events ? () => _linkEvent(block) : null,
      onCreateEvent: free && events ? () => _createEventForBlock(block) : null,
      onRemove: calendar ? null : () => _removeBlock(block),
    );
  }

  Future<void> _removeBlock(TimeBlock block) async {
    final done = await _runBlockAction(
      () => ref
          .read(dayAgentProvider)
          .removeBlock(plan: widget.draft, blockId: block.id),
    );
    if (!done || !mounted) return;
    context.showToast(
      tone: DesignSystemToastTone.success,
      title: context.messages.dailyOsNextBlockRemoved,
      action: ToastAction(
        label: context.messages.designSystemUndoLabel,
        onPressed: () async {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          await _runBlockAction(
            () => ref
                .read(dayAgentProvider)
                .restoreBlock(plan: widget.draft, blockId: block.id),
          );
        },
      ),
      countdown: true,
      replaceCurrent: true,
    );
  }

  Future<void> _linkTask(TimeBlock block) async {
    final task = await ref.read(dayBlockTaskPickerProvider)(context);
    if (task == null || !mounted) return;
    await _saying(
      context.messages.dailyOsNextBlockLinked,
      (agent) => agent.linkBlockToTask(
        plan: widget.draft,
        blockId: block.id,
        taskId: task.meta.id,
      ),
    );
  }

  Future<void> _linkEvent(TimeBlock block) async {
    String? picked;
    await _orSayFailed(() async {
      final event = await ref.read(dayBlockEventPickerProvider)(context, block);
      picked = event?.meta.id;
    });
    final eventId = picked;
    if (eventId == null || !mounted) return;
    await _saying(
      context.messages.dailyOsNextBlockEventLinked,
      (agent) => agent.linkBlockToEvent(
        plan: widget.draft,
        blockId: block.id,
        eventId: eventId,
      ),
    );
  }

  Future<void> _unlinkBlock(TimeBlock block) => _saying(
    block.eventId == null
        ? context.messages.dailyOsNextBlockUnlinked
        : context.messages.dailyOsNextBlockEventUnlinked,
    (agent) => agent.unlinkBlock(plan: widget.draft, blockId: block.id),
  );

  Future<void> _createTaskForBlock(TimeBlock block) => _createForBlock(
    (agent) async => (await agent.createTaskForBlock(
      plan: widget.draft,
      blockId: block.id,
    )).taskId,
    route: '/tasks',
    created: context.messages.dailyOsNextBlockTaskCreated,
    notLinked: context.messages.dailyOsNextBlockTaskCreatedNotLinked,
    open: context.messages.dailyOsNextBlockEditOpenTask,
  );

  Future<void> _createEventForBlock(TimeBlock block) => _createForBlock(
    (agent) async => (await agent.createEventForBlock(
      plan: widget.draft,
      blockId: block.id,
    )).eventId,
    route: '/events',
    created: context.messages.dailyOsNextBlockEventCreated,
    notLinked: context.messages.dailyOsNextBlockEventCreatedNotLinked,
    open: context.messages.dailyOsNextBlockEditOpenEvent,
  );

  Future<void> _createForBlock(
    Future<String> Function(DayAgentInterface agent) create, {
    required String route,
    required String created,
    required String notLinked,
    required String open,
  }) async {
    late String id;
    var isLinked = true;
    final done = await _runBlockAction(() async {
      try {
        id = await create(ref.read(dayAgentProvider));
      } on CreatedNotLinkedException catch (error) {
        // The entry exists; say so and point to it rather than failing
        // silently, so a retry links it instead of making another.
        id = error.entryId;
        isLinked = false;
      }
    });
    if (!done || !mounted) return;
    context.showToast(
      tone: isLinked
          ? DesignSystemToastTone.success
          : DesignSystemToastTone.warning,
      title: isLinked ? created : notLinked,
      action: ToastAction(
        label: open,
        onPressed: () => nav_service.beamToNamed('$route/$id'),
      ),
      replaceCurrent: true,
    );
  }

  /// Runs [write] and says [done] once it is saved.
  Future<void> _saying(
    String done,
    Future<void> Function(DayAgentInterface agent) write,
  ) async {
    final saved = await _runBlockAction(
      () => write(ref.read(dayAgentProvider)),
    );
    if (!saved || !mounted) return;
    context.showToast(
      tone: DesignSystemToastTone.success,
      title: done,
      replaceCurrent: true,
    );
  }

  /// Runs [write], then reloads the plan. Returns false — after an error
  /// toast — when the write fails.
  Future<bool> _runBlockAction(Future<void> Function() write) async {
    if (!await _orSayFailed(write)) return false;
    ref.invalidate(currentDraftPlanProvider(widget.draft.dayDate));
    return true;
  }

  Future<bool> _orSayFailed(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.dailyOsNextBlockEditFailed,
          replaceCurrent: true,
        );
      }
      return false;
    }
    return true;
  }
}
