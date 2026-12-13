part of 'ai_settings_page.dart';

/// The Writing skills tab of [_AiSettingsPageState]: the library's skills as
/// cards, each with Edit, Duplicate, and Reset (a changed default) or Delete
/// (the user's own) in its menu (ADR 0186).
extension _AiSettingsSkillBuilders on _AiSettingsPageState {
  Widget _buildSkillsList(
    List<DocumentSkill>? skills,
    List<AiConfigModel> models,
  ) {
    // Only the first load waits; a reload keeps the cards on screen.
    if (skills == null) {
      final error = ref.watch(documentSkillsProvider).error;
      return SliverFillRemaining(
        hasScrollBody: false,
        child: error == null
            ? const ConfigLoadingState()
            : ConfigErrorState(
                error: error,
                onRetry: () => ref.invalidate(documentSkillsProvider),
              ),
      );
    }
    final messages = context.messages;
    final query = _filterState.searchQuery;
    final filtered = query.isEmpty
        ? skills
        : skills.where((skill) {
            final labels = documentSkillLabels(messages, skill);
            return labels.name.toLowerCase().contains(query) ||
                labels.when.toLowerCase().contains(query);
          }).toList();
    if (filtered.isEmpty) {
      return _emptyTabSliver(messages.multiSelectNoItemsFound);
    }
    final modelNames = {for (final model in models) model.id: model.name};
    final tokens = context.designTokens;
    Widget cards(List<DocumentSkill> items) => _buildCardList<DocumentSkill>(
      tokens: tokens,
      items: items,
      idOf: (skill) => skill.id,
      buildCard: (skill) => DocumentSkillCard(
        key: ValueKey(skill.id),
        skill: skill,
        modelName: modelNames[skill.skill.preferredModelId],
        onTap: () => _navigationService.navigateToDocumentSkill(skill.id),
        menuActions: _buildSkillMenu(skill),
      ),
    );
    // The user's own skills apart from the built-in ones (changed or not),
    // headed only when both are there to tell apart.
    final own = filtered.where((skill) => skill.isDeletable).toList();
    final builtIn = filtered.where((skill) => !skill.isDeletable).toList();
    if (own.isEmpty || builtIn.isEmpty) return cards(filtered);
    Widget heading(String title) => SliverPadding(
      padding: EdgeInsets.only(
        left: tokens.spacing.step5,
        right: tokens.spacing.step5,
        top: tokens.spacing.step5,
      ),
      sliver: SliverToBoxAdapter(
        child: Text(
          title,
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
      ),
    );
    return SliverMainAxisGroup(
      slivers: [
        heading(messages.documentSkillGroupOwn),
        cards(own),
        heading(messages.documentSkillGroupBuiltIn),
        cards(builtIn),
      ],
    );
  }

  List<AiCardMenuAction> _buildSkillMenu(DocumentSkill skill) {
    final messages = context.messages;
    final library = ref.read(documentSkillLibraryProvider);
    final name = documentSkillLabels(messages, skill).name;
    return [
      AiCardMenuAction(
        icon: LottiIcons.edit,
        label: messages.aiCardMenuActionEdit,
        onSelected: () => _navigationService.navigateToDocumentSkill(skill.id),
      ),
      AiCardMenuAction(
        icon: LottiIcons.copy,
        label: messages.aiCardMenuActionDuplicate,
        onSelected: () => _runSkillAction(
          () => library.duplicate(
            skill,
            name: messages.documentSkillCopyName(name),
          ),
        ),
      ),
      if (skill.isCustomized)
        AiCardMenuAction(
          icon: LottiIcons.restore,
          label: messages.aiCardMenuActionReset,
          isDestructive: true,
          onSelected: () => _runSkillAction(
            () => _confirmThen(
              message: messages.documentSkillResetMessage(name),
              confirmLabel: messages.documentSkillResetConfirm,
              action: () => library.reset(skill),
            ),
          ),
        ),
      if (skill.isDeletable)
        AiCardMenuAction(
          icon: LottiIcons.delete,
          label: messages.aiCardMenuActionDelete,
          isDestructive: true,
          onSelected: () => _runSkillAction(
            () => _confirmThen(
              message: messages.documentSkillDeleteMessage(name),
              confirmLabel: messages.aiCardMenuActionDelete,
              action: () => library.delete(skill),
            ),
          ),
        ),
    ];
  }

  /// Runs a card-menu [action], telling the user when it fails rather than
  /// losing the error: the menu's callback cannot await it.
  Future<void> _runSkillAction(Future<Object?> Function() action) async {
    try {
      await action();
    } on Object {
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.commonError,
        );
      }
    }
  }

  /// Runs [action] once the user confirms [message].
  Future<void> _confirmThen({
    required String message,
    required String confirmLabel,
    required Future<void> Function() action,
  }) async {
    final confirmed = await showConfirmationModal(
      context: context,
      message: message,
      confirmLabel: confirmLabel,
    );
    if (confirmed) await action();
  }
}
