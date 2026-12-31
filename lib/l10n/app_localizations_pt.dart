// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get activeLabel => 'Ativo';

  @override
  String get addActionAddEvent => 'Adicionar um evento';

  @override
  String get addActionAddEventHint => 'Cria um evento e o abre.';

  @override
  String get addActionAddImageFromClipboard => 'Colar uma imagem';

  @override
  String get addActionAddImageFromClipboardHint =>
      'Anexa a imagem da sua área de transferência.';

  @override
  String get addActionAddScreenshot => 'Fazer uma captura de ecrã';

  @override
  String get addActionAddScreenshotHint =>
      'Fecha este painel e depois captura a tela.';

  @override
  String get addActionAddTask => 'Tarefa';

  @override
  String get addActionAddTimer => 'Temporizador';

  @override
  String get addActionAddTimeRecording => 'Entrada do temporizador';

  @override
  String get addActionCreateLinkedTask => 'Vincular uma nova tarefa';

  @override
  String get addActionCreateLinkedTaskHint =>
      'Cria e abre uma nova tarefa vinculada a esta.';

  @override
  String get addActionCreateTask => 'Adicionar uma tarefa';

  @override
  String get addActionCreateTaskHint => 'Cria uma nova tarefa e a abre.';

  @override
  String get addActionImportImage => 'Importar uma imagem';

  @override
  String get addActionImportImageHint =>
      'Abre sua galeria ou o seletor de arquivos.';

  @override
  String get addActionImportVideo => 'Importar um vídeo';

  @override
  String get addActionPasteImageFailed =>
      'Não foi possível colar uma imagem da área de transferência';

  @override
  String get addActionStartTimer => 'Iniciar um temporizador';

  @override
  String get addActionStartTimerHint =>
      'Começa a registrar o tempo imediatamente.';

  @override
  String get addHabitCommentLabel => 'Comentário';

  @override
  String get addHabitDateLabel => 'Concluído em';

  @override
  String get addLinkedEntryLabel => 'Adicionar entrada vinculada';

  @override
  String get addMeasurementCommentLabel => 'Comentário';

  @override
  String get addMeasurementDateLabel => 'Observado em';

  @override
  String get addMeasurementSaveButton => 'Guardar';

  @override
  String get addToDictionary => 'Adicionar ao dicionário';

  @override
  String get addToDictionaryDuplicate => 'O termo já existe no dicionário';

  @override
  String get addToDictionarySaveFailed => 'Falha ao salvar o dicionário';

  @override
  String get addToDictionarySuccess => 'Termo adicionado ao dicionário';

  @override
  String get addToDictionaryTooLong =>
      'Prazo muito longo (máximo de 50 caracteres)';

  @override
  String agentABComparisonChoose(String option) {
    return 'Escolha $option';
  }

  @override
  String agentABComparisonOption(String option) {
    return 'Opção $option';
  }

  @override
  String agentABComparisonPrefer(String option) {
    return 'Eu prefiro a opção $option';
  }

  @override
  String get agentBinaryChoiceNo => 'Não';

  @override
  String get agentBinaryChoiceYes => 'Sim';

  @override
  String agentCardListenMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get agentCardSkipNextUpdate => 'Ignorar a próxima atualização';

  @override
  String agentCardSummaryAge(String age) {
    return 'Resumo atualizado $age';
  }

  @override
  String get agentCardUpdate => 'Atualizar';

  @override
  String get agentCategoryRatingsScaleMax => 'Corrija primeiro';

  @override
  String get agentCategoryRatingsScaleMin => 'Deixe';

  @override
  String agentCategoryRatingsStarLabel(int starIndex, int totalStars) {
    return '$starIndex de $totalStars estrelas';
  }

  @override
  String get agentCategoryRatingsSubmit => 'Use essas prioridades';

  @override
  String get agentCategoryRatingsSubtitle =>
      'Quão importante é que eu corrija cada um deles? 1 significa deixar como está, 5 significa consertar primeiro.';

  @override
  String get agentCategoryRatingsTitle => 'Ajude-me a priorizar';

  @override
  String agentChatFailedOutOfCredit(String message) {
    return 'A tua conta no fornecedor de IA ficou sem crédito: $message';
  }

  @override
  String agentChatFailedProviderSaid(String message) {
    return 'O teu fornecedor de IA respondeu: $message';
  }

  @override
  String agentControlsActionError(String error) {
    return 'Falha na ação: $error';
  }

  @override
  String get agentControlsDeleteButton => 'Eliminar permanentemente';

  @override
  String get agentControlsDeleteDialogContent =>
      'Isso excluirá permanentemente todos os dados deste agente, incluindo histórico, relatórios e observações. Isto não pode ser desfeito.';

  @override
  String get agentControlsDeleteDialogTitle => 'Excluir agente?';

  @override
  String get agentControlsDestroyButton => 'Destruir';

  @override
  String get agentControlsDestroyDialogContent =>
      'Isso desativará permanentemente o agente. Sua história será preservada para auditoria.';

  @override
  String get agentControlsDestroyDialogTitle => 'Destruir Agente?';

  @override
  String get agentControlsDestroyedMessage => 'Este agente foi destruído.';

  @override
  String get agentControlsPauseButton => 'Pausa';

  @override
  String get agentControlsReanalyzeButton => 'Reanalisar';

  @override
  String get agentControlsResumeButton => 'Retomar';

  @override
  String get agentConversationEmpty => 'Nenhuma conversa ainda.';

  @override
  String get agentConversationLiveBanner =>
      'O agente ainda está a trabalhar nesta conversa. Se o parares, as mensagens já guardadas mantêm-se e a resposta em curso é descartada.';

  @override
  String get agentConversationStopped => 'Parada';

  @override
  String agentConversationThreadSummary(
    int messageCount,
    int toolCallCount,
    String shortId,
  ) {
    return '$messageCount mensagens, $toolCallCount chamadas de ferramenta · $shortId';
  }

  @override
  String agentConversationTokenCount(String tokenCount) {
    return '$tokenCount tokens';
  }

  @override
  String get agentDefaultProfileLabel => 'Perfil de inferência padrão';

  @override
  String agentDetailErrorLoading(String error) {
    return 'Erro ao carregar o agente: $error';
  }

  @override
  String get agentDetailNotFound => 'Agente não encontrado.';

  @override
  String get agentDetailUnexpectedType => 'Tipo de entidade inesperado.';

  @override
  String get agentEvolutionApprovalRate => 'Taxa de aprovação';

  @override
  String get agentEvolutionChartMttrTrend => 'Tendência MTTR';

  @override
  String get agentEvolutionChartSuccessRateTrend => 'Tendência de sucesso';

  @override
  String get agentEvolutionChartVersionPerformance => 'Por versão';

  @override
  String get agentEvolutionChartWakeHistory => 'Histórico de despertar';

  @override
  String get agentEvolutionChatPlaceholder =>
      'Compartilhe comentários ou pergunte sobre desempenho...';

  @override
  String get agentEvolutionCurrentDirectives => 'Diretivas Atuais';

  @override
  String get agentEvolutionHistoryTitle => 'História da Evolução';

  @override
  String get agentEvolutionMetricActive => 'Ativo';

  @override
  String get agentEvolutionMetricAvgDuration => 'Duração média';

  @override
  String get agentEvolutionMetricFailures => 'Falhas';

  @override
  String get agentEvolutionMetricSuccess => 'Sucesso';

  @override
  String get agentEvolutionMetricWakes => 'Acorda';

  @override
  String get agentEvolutionNoSessions => 'Nenhuma sessão de evolução ainda';

  @override
  String get agentEvolutionNoteRecorded => 'Nota gravada';

  @override
  String get agentEvolutionProposalApprovalFailed =>
      'Falha na aprovação. Tente novamente';

  @override
  String get agentEvolutionProposalRationale => 'Justificativa';

  @override
  String get agentEvolutionProposalRejected =>
      'Proposta rejeitada – continue a conversa';

  @override
  String get agentEvolutionProposalTitle => 'Mudanças propostas';

  @override
  String get agentEvolutionProposedDirectives => 'Diretivas propostas';

  @override
  String get agentEvolutionSessionAbandoned =>
      'A sessão terminou sem alterações';

  @override
  String agentEvolutionSessionCompleted(int version) {
    return 'Sessão concluída — versão $version criada';
  }

  @override
  String get agentEvolutionSessionCount => 'Sessões';

  @override
  String get agentEvolutionSessionError =>
      'Falha ao iniciar a sessão de evolução';

  @override
  String agentEvolutionSessionProgress(int sessionNumber, int totalSessions) {
    return 'Sessão $sessionNumber de $totalSessions';
  }

  @override
  String get agentEvolutionSessionStarting => 'Iniciando sessão de evolução...';

  @override
  String agentEvolutionSessionTitle(int sessionNumber) {
    return 'Evolução #$sessionNumber';
  }

  @override
  String agentEvolutionSoulCurrentField(String field) {
    return 'Atual — $field';
  }

  @override
  String agentEvolutionSoulProposedField(String field) {
    return 'Proposta — $field';
  }

  @override
  String get agentEvolutionStatusAbandoned => 'Abandonado';

  @override
  String get agentEvolutionStatusActive => 'Ativo';

  @override
  String get agentEvolutionStatusCompleted => 'Concluído';

  @override
  String get agentEvolutionTimelineFeedbackLabel => 'Comentários';

  @override
  String get agentEvolutionVersionProposed => 'Versão proposta';

  @override
  String get agentFeedbackCategoryAccuracy => 'Precisão';

  @override
  String get agentFeedbackCategoryBreakdownTitle => 'Divisão de categorias';

  @override
  String get agentFeedbackCategoryCommunication => 'Comunicação';

  @override
  String get agentFeedbackCategoryGeneral => 'Geral';

  @override
  String get agentFeedbackCategoryPrioritization => 'Priorização';

  @override
  String get agentFeedbackCategoryTimeliness => 'Oportunidade';

  @override
  String get agentFeedbackCategoryTooling => 'Ferramentas';

  @override
  String get agentFeedbackClassificationTitle => 'Classificação de Feedback';

  @override
  String get agentFeedbackExcellenceTitle => 'Notas de Excelência';

  @override
  String get agentFeedbackGrievancesTitle => 'Queixas';

  @override
  String get agentFeedbackHighPriorityTitle => 'Feedback de alta prioridade';

  @override
  String agentFeedbackItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get agentFeedbackSourceDecision => 'Decisão';

  @override
  String get agentFeedbackSourceMetric => 'Métrica';

  @override
  String get agentFeedbackSourceObservation => 'Observação';

  @override
  String get agentFeedbackSourceRating => 'Avaliação';

  @override
  String get agentFormSectionTitle => 'O teu agente';

  @override
  String get agentInstancesEmptyFiltered =>
      'Nenhuma instância corresponde aos teus filtros.';

  @override
  String get agentInstancesFilterClearAll => 'Limpar tudo';

  @override
  String get agentInstancesFilterClearSection => 'Limpar';

  @override
  String get agentInstancesFilterSectionSoul => 'Alma';

  @override
  String get agentInstancesFilterSectionStatus => 'Estado';

  @override
  String get agentInstancesFilterSectionType => 'Tipo';

  @override
  String agentInstancesGroupActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ativos',
      zero: '0 ativos',
      one: '1 ativo',
    );
    return '$_temp0';
  }

  @override
  String get agentInstancesGroupBySoul => 'Alma';

  @override
  String get agentInstancesGroupByStatus => 'Estado';

  @override
  String get agentInstancesGroupByType => 'Tipo';

  @override
  String get agentInstancesKindEvolution => 'Evolução';

  @override
  String get agentInstancesKindTaskAgent => 'Agente de Tarefas';

  @override
  String get agentInstancesPageTitle => 'Instâncias de agente';

  @override
  String agentInstancesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instâncias',
      zero: '0 instâncias',
      one: '1 instância',
    );
    return '$_temp0';
  }

  @override
  String agentInstancesResultCountFiltered(int filtered, int total) {
    return '$filtered de $total';
  }

  @override
  String get agentInstancesSearchClear => 'Limpar pesquisa';

  @override
  String get agentInstancesSearchPlaceholder => 'Pesquisar instâncias…';

  @override
  String get agentInstancesSortName => 'Nome';

  @override
  String get agentInstancesSortOldest => 'Mais antigo';

  @override
  String get agentInstancesSortRecent => 'Recente';

  @override
  String get agentInstancesTitle => 'Instâncias';

  @override
  String get agentInstancesToolbarFilters => 'Filtros';

  @override
  String get agentInstancesToolbarGroupBy => 'Agrupar por';

  @override
  String get agentInstancesUnassignedSoul => 'Não atribuído';

  @override
  String get agentKnowledgeConfirm => 'Confirmar';

  @override
  String get agentKnowledgeEdit => 'Editar';

  @override
  String get agentKnowledgeEditCancel => 'Cancelar';

  @override
  String get agentKnowledgeEditHookHint => 'Resumo de uma linha';

  @override
  String get agentKnowledgeEditSave => 'Guardar';

  @override
  String get agentKnowledgeEditStatementHint => 'O que devo lembrar?';

  @override
  String get agentKnowledgeEditTitle => 'Edita o que eu lembro';

  @override
  String get agentKnowledgeEmpty =>
      'Nada ainda — vou lembrar o que me disseres.';

  @override
  String get agentKnowledgeFactOptions => 'Opções deste facto';

  @override
  String get agentKnowledgeLoadError =>
      'Não foi possível carregar o que aprendi.';

  @override
  String get agentKnowledgeProposedHeader => 'Percebi bem?';

  @override
  String get agentKnowledgeRetract => 'Esquece';

  @override
  String get agentKnowledgeRetry => 'Tentar outra vez';

  @override
  String get agentKnowledgeSaveFailed => 'Não ficou guardado. Tenta outra vez.';

  @override
  String get agentKnowledgeStale => 'Ainda é verdade?';

  @override
  String get agentKnowledgeStillTrueYes => 'Sim';

  @override
  String get agentKnowledgeTitle => 'O que eu aprendi';

  @override
  String get agentLifecycleActive => 'Ativo';

  @override
  String get agentLifecycleCreated => 'Criado';

  @override
  String get agentLifecycleDestroyed => 'Destruído';

  @override
  String get agentLifecycleDormant => 'Dormente';

  @override
  String get agentMessageKindAction => 'Ação';

  @override
  String get agentMessageKindMilestone => 'Marco';

  @override
  String get agentMessageKindObservation => 'Observação';

  @override
  String get agentMessageKindRetraction => 'Retração';

  @override
  String get agentMessageKindSummary => 'Resumo';

  @override
  String get agentMessageKindSystem => 'Sistema';

  @override
  String get agentMessageKindSystemPrompt => 'Alerta do sistema';

  @override
  String get agentMessageKindThought => 'Pensamento';

  @override
  String get agentMessageKindToolResult => 'Resultado da ferramenta';

  @override
  String get agentMessageKindUser => 'Usuário';

  @override
  String get agentMessagePayloadEmpty => '(sem conteúdo)';

  @override
  String get agentMessagesEmpty => 'Nenhuma mensagem ainda.';

  @override
  String agentMessagesErrorLoading(String error) {
    return 'Falha ao carregar mensagens: $error';
  }

  @override
  String get agentObservationsEmpty => 'Nenhuma observação registrada ainda.';

  @override
  String get agentPendingWakesDeleteTooltip => 'Remover despertar';

  @override
  String get agentPendingWakesEmptyFiltered =>
      'Nenhuma ativação corresponde aos teus filtros.';

  @override
  String get agentPendingWakesFilterSectionType => 'Tipo';

  @override
  String get agentPendingWakesGroupByType => 'Tipo';

  @override
  String get agentPendingWakesPendingLabel => 'Pendente';

  @override
  String agentPendingWakesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ativações',
      zero: '0 ativações',
      one: '1 ativação',
    );
    return '$_temp0';
  }

  @override
  String agentPendingWakesRunningHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Em execução agora ($count)',
      one: 'Em execução agora',
    );
    return '$_temp0';
  }

  @override
  String get agentPendingWakesScheduledLabel => 'Agendado';

  @override
  String get agentPendingWakesSearchPlaceholder => 'A pesquisa acorda…';

  @override
  String get agentPendingWakesSortDueLatest => 'Prazo mais distante';

  @override
  String get agentPendingWakesSortDueSoonest => 'Prazo mais breve';

  @override
  String get agentPendingWakesTitle => 'Ciclos de despertar';

  @override
  String get agentReportHistoryBadge => 'Relatório';

  @override
  String get agentReportHistoryEmpty =>
      'Ainda não há instantâneos de relatório.';

  @override
  String get agentReportHistoryError =>
      'Ocorreu um erro ao carregar o histórico do relatório.';

  @override
  String get agentReportNone => 'Nenhum relatório disponível ainda.';

  @override
  String get agentRitualContinueAction => 'Continuar a conversa';

  @override
  String get agentRitualOpeningHint =>
      'A ler o que aconteceu desde a vossa última conversa…';

  @override
  String get agentRitualReviewAction => 'Iniciar conversa';

  @override
  String get agentRitualReviewNegativeSignals => 'Negativo';

  @override
  String get agentRitualReviewNeutralSignals => 'Neutro';

  @override
  String get agentRitualReviewNoFeedback =>
      'Nenhum sinal de feedback nesta janela';

  @override
  String get agentRitualReviewNoNegativeSignals =>
      'Nenhum sinal de feedback negativo nesta guia';

  @override
  String get agentRitualReviewNoNeutralSignals =>
      'Nenhum sinal de feedback neutro nesta guia';

  @override
  String get agentRitualReviewNoPositiveSignals =>
      'Nenhum sinal de feedback positivo nesta guia';

  @override
  String get agentRitualReviewPositiveSignals => 'Positivo';

  @override
  String get agentRitualReviewProposalSection => 'Proposta Atual';

  @override
  String get agentRitualReviewSessionHistory => 'Conversas anteriores';

  @override
  String get agentRitualReviewTitle => 'Conversa 1:1';

  @override
  String get agentRitualSinceLastHeading => 'Desde a nossa última conversa';

  @override
  String get agentRitualStartHeading => 'Iniciar uma conversa individual';

  @override
  String get agentRitualSummaryApprovedChangesHeading => 'Alterações aprovadas';

  @override
  String get agentRitualSummaryConversationHeading => 'Conversa';

  @override
  String get agentRitualSummaryRecapHeading => 'Recapitulação da sessão';

  @override
  String get agentRitualSummaryRoleAssistant => 'Agente';

  @override
  String get agentRitualSummaryRoleUser => 'Tu';

  @override
  String get agentRitualSummaryStartHint =>
      'Revê o que te incomodou, o que funcionou e o que deve mudar a seguir.';

  @override
  String get agentRitualSummaryTokensSinceLast =>
      'Tokens desde a última conversa 1:1';

  @override
  String get agentRitualSummaryWakeHistory30Days =>
      'Atividade de despertar (últimos 30 dias)';

  @override
  String get agentRitualSummaryWakesSinceLast =>
      'Acorda desde o último confronto individual';

  @override
  String get agentRitualTypingSemantics =>
      'O agente está a redigir uma resposta';

  @override
  String agentRitualWakesSinceLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count despertares desde a vossa última conversa',
      one: '1 despertar desde a vossa última conversa',
    );
    return '$_temp0';
  }

  @override
  String get agentRunningIndicator => 'Correndo';

  @override
  String get agentSessionProgressTitle => 'Progresso da sessão';

  @override
  String get agentSettingsSubtitle => 'Modelos, instâncias e monitoramento';

  @override
  String get agentSettingsTitle => 'Agentes';

  @override
  String get agentSoulAntiSycophancyLabel => 'Política Anti-Bajulação';

  @override
  String get agentSoulAssignedTemplatesTitle => 'Modelos atribuídos';

  @override
  String get agentSoulAssignmentLabel => 'Alma';

  @override
  String get agentSoulCoachingStyleLabel => 'Estilo de orientação';

  @override
  String get agentSoulCreatedSuccess => 'Alma criada';

  @override
  String get agentSoulCreateTitle => 'Criar alma';

  @override
  String get agentSoulDeleteConfirmBody =>
      'Isto removerá a alma e todas as suas versões.';

  @override
  String get agentSoulDeleteConfirmTitle => 'Excluir alma';

  @override
  String get agentSoulDetailTitle => 'Detalhe da Alma';

  @override
  String get agentSoulDisplayNameLabel => 'Nome';

  @override
  String get agentSoulEvolutionHistoryTitle => 'História da Evolução da Alma';

  @override
  String get agentSoulEvolutionNoSessions =>
      'Nenhuma sessão de evolução da alma ainda';

  @override
  String get agentSoulFieldAntiSycophancy => 'Anti-bajulação';

  @override
  String get agentSoulFieldCoachingStyle => 'Estilo de orientação';

  @override
  String get agentSoulFieldToneBounds => 'Limites de tom';

  @override
  String get agentSoulFieldVoice => 'Voz';

  @override
  String get agentSoulInfoTab => 'Informações';

  @override
  String get agentSoulNoneAssigned => 'Nenhuma alma designada';

  @override
  String get agentSoulNotFound => 'Alma não encontrada';

  @override
  String get agentSoulProposalSubtitle => 'Mudanças de personalidade propostas';

  @override
  String get agentSoulProposalTitle => 'Proposta de Personalidade da Alma';

  @override
  String get agentSoulReviewStartAction => 'Iniciar revisão de personalidade';

  @override
  String get agentSoulReviewStartHint =>
      'Inicie uma sessão focada na personalidade para revisar o feedback e evoluir a voz, o tom, o estilo de coaching e a franqueza.';

  @override
  String agentSoulReviewTemplateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos compartilhando esta alma',
      one: '1 modelo compartilhando esta alma',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulReviewTitle => 'Conversa 1:1 da alma';

  @override
  String get agentSoulRollbackAction => 'Reverter para esta versão';

  @override
  String agentSoulRollbackConfirm(int version) {
    return 'Reverter para a versão $version? Todos os modelos que usam esta alma receberão a mudança.';
  }

  @override
  String get agentSoulSelectTitle => 'Selecione Alma';

  @override
  String get agentSoulsEmptyFiltered =>
      'Nenhuma alma corresponde aos teus filtros.';

  @override
  String get agentSoulSettingsTab => 'Configurações';

  @override
  String agentSoulsResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count almas',
      zero: '0 almas',
      one: '1 alma',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulsSearchPlaceholder => 'Procure almas…';

  @override
  String get agentSoulsTitle => 'Almas';

  @override
  String get agentSoulToneBoundsLabel => 'Limites de tom';

  @override
  String get agentSoulVersionHistoryTitle => 'Histórico de versões';

  @override
  String agentSoulVersionLabel(int version) {
    return 'Versão $version';
  }

  @override
  String get agentSoulVersionSaved => 'Nova versão do soul salva';

  @override
  String get agentSoulVoiceDirectiveLabel => 'Diretiva de Voz';

  @override
  String get agentsPageEmpty =>
      'Ainda não há agentes de metas. Cria um e ele acompanha o teu progresso discretamente.';

  @override
  String get agentsPageLoadFailed =>
      'Não foi possível carregar seus agentes agora.';

  @override
  String get agentStateConsecutiveFailures => 'Falhas consecutivas';

  @override
  String agentStateErrorLoading(String error) {
    return 'Falha ao carregar o estado: $error';
  }

  @override
  String get agentStateHeading => 'Informações do estado';

  @override
  String get agentStateLastWake => 'Último velório';

  @override
  String get agentStateNextWake => 'Próximo despertar';

  @override
  String get agentStateRevision => 'Revisão';

  @override
  String get agentStateSleepingUntil => 'Dormindo até';

  @override
  String get agentStateWakeCount => 'Contagem de despertares';

  @override
  String get agentStopWakeStopping => 'A parar…';

  @override
  String get agentStopWakeTooltip => 'Para a inferência em curso';

  @override
  String get agentSuggestionTimeEntryUpdateCurrent => 'Atual';

  @override
  String get agentSuggestionTimeEntryUpdateNoChange => '(inalterado)';

  @override
  String get agentSuggestionTimeEntryUpdateProposed => 'Proposto';

  @override
  String get agentSuggestionTimeEntryUpdateUnavailable =>
      'Entrada original não disponível';

  @override
  String agentSummaryAddItem(Object title) {
    return 'Adicionar: \"$title\"';
  }

  @override
  String agentSummaryArchiveItem(Object title) {
    return 'Arquivar: \"$title\"';
  }

  @override
  String agentSummaryAssignLabel(String label) {
    return 'Atribuir etiqueta: «$label»';
  }

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Resumir a gravação de $date no contexto da tarefa';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Resumir a gravação de $date no contexto do evento';
  }

  @override
  String agentSummaryBackfillImageAnalysis(Object date) {
    return 'Executar a análise de imagem no contexto da tarefa para a imagem de $date';
  }

  @override
  String agentSummaryBackfillImageAnalysisEvent(Object date) {
    return 'Executar a análise de imagem no contexto do evento para a imagem de $date';
  }

  @override
  String agentSummaryBackfillTranscription(Object date) {
    return 'Executar o reconhecimento de voz no contexto da tarefa para a gravação de $date';
  }

  @override
  String agentSummaryBackfillTranscriptionEvent(Object date) {
    return 'Executar o reconhecimento de voz no contexto do evento para a gravação de $date';
  }

  @override
  String agentSummaryCheckItem(Object title) {
    return 'Marcar: \"$title\"';
  }

  @override
  String agentSummaryCreateDocument(String title) {
    return 'Criar o documento \"$title\"';
  }

  @override
  String agentSummaryCreateFollowUp(Object title) {
    return 'Criar tarefa de acompanhamento: \"$title\"';
  }

  @override
  String agentSummaryCreateFollowUpRelated(Object title, Object relation) {
    return 'Criar tarefa de acompanhamento: \"$title\" — $relation';
  }

  @override
  String agentSummaryCreateProject(Object project) {
    return 'Criar o projeto \"$project\" e mover a tarefa para lá';
  }

  @override
  String agentSummaryCreateTask(Object title) {
    return 'Criar tarefa: $title';
  }

  @override
  String agentSummaryDocumentVersion(String title) {
    return 'Nova versão de \"$title\"';
  }

  @override
  String agentSummaryFollowUpTask(Object title) {
    return 'Tarefa de acompanhamento: $title';
  }

  @override
  String agentSummaryGoalRevisionCadence(String value) {
    return 'Alterar a cadência para $value';
  }

  @override
  String agentSummaryGoalRevisionPeriod(String value) {
    return 'Alterar o período para $value';
  }

  @override
  String agentSummaryGoalRevisionScope(String value) {
    return 'aplica-se a $value';
  }

  @override
  String agentSummaryGoalRevisionTarget(String value) {
    return 'Alterar a meta para $value';
  }

  @override
  String agentSummaryLinkPullRequest(String number, String title) {
    return 'Vincular a pull request #$number \"$title\"';
  }

  @override
  String agentSummaryMigrateItem(Object title) {
    return 'Mover para a tarefa de acompanhamento: \"$title\"';
  }

  @override
  String get agentSummaryRecommendNextSteps => 'Recomendar os passos seguintes';

  @override
  String agentSummaryRecommendNextStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recomendar $count passos seguintes',
      one: 'Recomendar 1 passo seguinte',
    );
    return '$_temp0';
  }

  @override
  String agentSummaryRestoreItem(Object title) {
    return 'Restaurar: \"$title\"';
  }

  @override
  String agentSummaryReviseTimeEntryText(Object summary) {
    return 'Revisar o texto do registro de tempo: \"$summary\"';
  }

  @override
  String agentSummarySetDueDate(Object date) {
    return 'Definir o prazo para $date';
  }

  @override
  String agentSummarySetEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Definir a estimativa como $minutes minutos',
      one: 'Definir a estimativa como 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String agentSummarySetLanguage(Object language) {
    return 'Definir o idioma como \"$language\"';
  }

  @override
  String agentSummarySetPriority(Object priority) {
    return 'Definir a prioridade como $priority';
  }

  @override
  String agentSummarySetProject(Object project) {
    return 'Mover para o projeto \"$project\"';
  }

  @override
  String agentSummarySetStatus(Object status) {
    return 'Definir o estado como $status';
  }

  @override
  String agentSummarySetTitle(Object title) {
    return 'Definir o título como \"$title\"';
  }

  @override
  String agentSummarySuggestEventTime(String range) {
    return 'Definir a hora do evento: $range';
  }

  @override
  String get agentSummarySuggestFollowUpTask =>
      'Propor uma tarefa de acompanhamento';

  @override
  String get agentSummarySuggestNote => 'Adicionar esta nota ao evento';

  @override
  String agentSummarySuggestPerson(Object name) {
    return '$name estava lá';
  }

  @override
  String get agentSummarySuggestPersonUnnamed => 'Alguém estava lá';

  @override
  String agentSummaryTimeEntry(Object range, Object summary) {
    return 'Registro de tempo $range: \"$summary\"';
  }

  @override
  String agentSummaryTimeRangeAcrossDays(Object start, Object end) {
    return '$start – $end';
  }

  @override
  String agentSummaryTimeRangeBetween(Object start, Object end) {
    return '$start–$end';
  }

  @override
  String agentSummaryTimeRangeFrom(Object start) {
    return 'a partir de $start';
  }

  @override
  String agentSummaryTimeRangeUntil(Object end) {
    return 'até $end';
  }

  @override
  String agentSummaryUncheckItem(Object title) {
    return 'Desmarcar: \"$title\"';
  }

  @override
  String agentSummaryUpdateItem(Object title) {
    return 'Alterar: \"$title\"';
  }

  @override
  String agentSummaryUpdateProjectStatus(Object status) {
    return 'Definir o estado do projeto como $status';
  }

  @override
  String get agentSummaryUpdateTimeEntry => 'Atualizar o registro de tempo';

  @override
  String agentSummaryUpdateTimeEntryRange(Object range) {
    return 'Atualizar o registro de tempo $range';
  }

  @override
  String agentSummaryUpdateTimeEntryRangeText(Object range, Object summary) {
    return 'Atualizar o registro de tempo $range: \"$summary\"';
  }

  @override
  String get agentTabActivity => 'Atividade';

  @override
  String get agentTabConversations => 'Conversas';

  @override
  String get agentTabObservations => 'Observações';

  @override
  String get agentTabReports => 'Relatórios';

  @override
  String get agentTabStats => 'Estatísticas';

  @override
  String get agentTemplateAggregateTokenUsageHeading => 'Uso agregado de token';

  @override
  String get agentTemplateAssignedLabel => 'Modelo';

  @override
  String get agentTemplateCreatedSuccess => 'Modelo criado';

  @override
  String get agentTemplateCreateTitle => 'Criar modelo';

  @override
  String get agentTemplateDeleteConfirm =>
      'Excluir este modelo? Isto não pode ser desfeito.';

  @override
  String get agentTemplateDeleteHasInstances =>
      'Não é possível excluir: os agentes ativos estão usando este modelo.';

  @override
  String get agentTemplateDisplayNameLabel => 'Nome';

  @override
  String get agentTemplateEditTitle => 'Editar modelo';

  @override
  String get agentTemplateEvolutionTab => 'Evolução';

  @override
  String get agentTemplateEvolveApprove => 'Aprovar e salvar';

  @override
  String get agentTemplateEvolveReject => 'Rejeitar';

  @override
  String get agentTemplateGeneralDirectiveHint =>
      'Defina a personalidade, ferramentas, objetivos e estilo de interação do agente...';

  @override
  String get agentTemplateGeneralDirectiveLabel => 'Diretiva Geral';

  @override
  String get agentTemplateInstanceBreakdownHeading =>
      'Detalhamento por instância';

  @override
  String agentTemplateInstanceLastActive(String date) {
    return 'Último despertar: $date';
  }

  @override
  String get agentTemplateInstanceNeverActive => 'Nunca acordada';

  @override
  String get agentTemplateInstanceOpenTask => 'Abrir tarefa';

  @override
  String get agentTemplateInstancesEmpty => 'Ainda não há instâncias.';

  @override
  String get agentTemplateInstancesHeading => 'Instâncias';

  @override
  String agentTemplateInstanceStarted(String date) {
    return 'Iniciada em $date';
  }

  @override
  String get agentTemplateKindDayAgent => 'Agente diurno';

  @override
  String get agentTemplateKindEventAgent => 'Agente de Eventos';

  @override
  String get agentTemplateKindImprover => 'Melhorador de modelo';

  @override
  String get agentTemplateKindProjectAgent => 'Agente de Projeto';

  @override
  String get agentTemplateKindTaskAgent => 'Agente de Tarefas';

  @override
  String get agentTemplateMetricsTotalWakes => 'Total de despertares';

  @override
  String get agentTemplateNoneAssigned => 'Nenhum modelo atribuído';

  @override
  String get agentTemplateNoTemplates =>
      'Nenhum modelo disponível. Crie um em Configurações primeiro.';

  @override
  String get agentTemplateNotFound => 'Modelo não encontrado';

  @override
  String get agentTemplateNoVersions => 'Nenhuma versão';

  @override
  String get agentTemplateReportDirectiveHint =>
      'Defina a estrutura do relatório, seções obrigatórias e regras de formatação...';

  @override
  String get agentTemplateReportDirectiveLabel => 'Diretiva de Relatório';

  @override
  String get agentTemplateReportsEmpty => 'Ainda não há relatórios.';

  @override
  String get agentTemplateReportsTab => 'Relatórios';

  @override
  String get agentTemplateRollbackAction => 'Reverter para esta versão';

  @override
  String agentTemplateRollbackConfirm(int version) {
    return 'Reverter para a versão $version? O agente utilizará esta versão em seu próximo wake.';
  }

  @override
  String get agentTemplateSaveNewVersion => 'Salvar';

  @override
  String get agentTemplateSelectTitle => 'Selecione o modelo';

  @override
  String get agentTemplatesEmptyFiltered =>
      'Nenhum modelo corresponde aos teus filtros.';

  @override
  String get agentTemplateSettingsTab => 'Configurações';

  @override
  String get agentTemplatesFilterSectionKind => 'Tipo';

  @override
  String get agentTemplatesGroupByKind => 'Gentil';

  @override
  String get agentTemplatesGroupNone => 'Todos';

  @override
  String agentTemplatesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos',
      zero: '0 modelos',
      one: '1 modelo',
    );
    return '$_temp0';
  }

  @override
  String get agentTemplatesSearchPlaceholder => 'Pesquisar modelos…';

  @override
  String get agentTemplateStatsTab => 'Estatísticas';

  @override
  String get agentTemplateStatusActive => 'Ativo';

  @override
  String get agentTemplateStatusArchived => 'Arquivado';

  @override
  String get agentTemplatesTitle => 'Modelos de agente';

  @override
  String get agentTemplateSwitchHint =>
      'Para usar um modelo diferente, destrua este agente e crie um novo.';

  @override
  String get agentTemplateVersionHistoryTitle => 'Histórico de versões';

  @override
  String agentTemplateVersionLabel(int version) {
    return 'Versão $version';
  }

  @override
  String get agentTemplateVersionSaved => 'Nova versão salva';

  @override
  String get agentThreadReportLabel =>
      'Relatório produzido durante este velório';

  @override
  String get agentTokenUsageCachedTokens => 'Em cache';

  @override
  String get agentTokenUsageCacheHitRate => 'Acertos de cache';

  @override
  String get agentTokenUsageEmpty => 'Ainda não há uso de tokens registado.';

  @override
  String agentTokenUsageErrorLoading(String error) {
    return 'Falha ao carregar o uso do token: $error';
  }

  @override
  String get agentTokenUsageHeading => 'Uso de token';

  @override
  String get agentTokenUsageInputTokens => 'Entrada';

  @override
  String get agentTokenUsageModel => 'Modelo';

  @override
  String get agentTokenUsageOutputTokens => 'Saída';

  @override
  String get agentTokenUsageThoughtsTokens => 'Pensamentos';

  @override
  String get agentTokenUsageTotalTokens => 'Total';

  @override
  String get agentTokenUsageWakeCount => 'Ativações';

  @override
  String get agentUpdateIntervalDaily => 'Uma vez por dia';

  @override
  String get agentUpdateIntervalDecrease => 'Atualizar com mais frequência';

  @override
  String get agentUpdateIntervalHelp =>
      'Uma alteração no projeto marca o resumo como desatualizado; um dos teus dispositivos atualiza-o na próxima janela de atualização. Atualizar agora atualiza-o de imediato.';

  @override
  String get agentUpdateIntervalHint =>
      'Os resumos desatualizados atualizam-se no máximo com esta frequência';

  @override
  String agentUpdateIntervalHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'A cada $hours horas',
      one: 'A cada hora',
    );
    return '$_temp0';
  }

  @override
  String get agentUpdateIntervalIncrease => 'Atualizar com menos frequência';

  @override
  String get agentUpdateIntervalLabel => 'Frequência de atualização';

  @override
  String get agentWakeBudgetDecrease => 'Baixar o limite diário';

  @override
  String get agentWakeBudgetExhausted =>
      'Limite atingido — as atualizações automáticas retomam amanhã';

  @override
  String get agentWakeBudgetHelp =>
      'As atualizações automáticas param quando o limite é atingido. Atualizar agora continua a funcionar, até ao dobro do limite.';

  @override
  String get agentWakeBudgetIncrease => 'Subir o limite diário';

  @override
  String get agentWakeBudgetLabel => 'Limite diário de despertares';

  @override
  String agentWakeBudgetUsage(int used, int max) {
    return '$used de $max usados hoje';
  }

  @override
  String agentWakeBudgetValue(int count) {
    return '$count por dia';
  }

  @override
  String agentWakeCadenceFollowCategory(String cadence) {
    return 'Categoria: $cadence';
  }

  @override
  String agentWakeCadenceFollowDefault(String cadence) {
    return 'Predefinição: $cadence';
  }

  @override
  String get agentWakeCadenceHourly => 'No máximo de hora a hora';

  @override
  String get agentWakeCadenceLabel => 'Ritmo de atualização';

  @override
  String get agentWakeCadenceLive => '2 minutos após uma alteração';

  @override
  String get agentWakeCadenceRecordingsOnly => 'Só depois de gravações';

  @override
  String get aggregationDailyAvg => 'Média diária';

  @override
  String get aggregationDailyMax => 'Máximo diário';

  @override
  String get aggregationDailySum => 'Soma diária';

  @override
  String get aggregationHourlySum => 'Soma horária';

  @override
  String get aggregationNone => 'Valores brutos';

  @override
  String get aiAssistantTitle => 'Gerar…';

  @override
  String get aiAttributionAgent => 'Agente';

  @override
  String get aiAttributionArtifactOutput => 'Resultado';

  @override
  String get aiAttributionCompletedAt => 'Concluído às';

  @override
  String get aiAttributionCost => 'Custo';

  @override
  String get aiAttributionCostUnknown => 'Custo desconhecido';

  @override
  String get aiAttributionCreator => 'Criado por';

  @override
  String get aiAttributionDiagnostics => 'Diagnóstico';

  @override
  String get aiAttributionDuration => 'Duração';

  @override
  String get aiAttributionInteractions => 'Interações';

  @override
  String get aiAttributionLoading => 'A carregar a atribuição de IA…';

  @override
  String get aiAttributionNoInteractionDetails =>
      'Não há detalhes das interações.';

  @override
  String get aiAttributionNotRecorded => 'Proveniência não registada';

  @override
  String get aiAttributionOpenTask => 'Abrir tarefa';

  @override
  String get aiAttributionProfile => 'Perfil';

  @override
  String get aiAttributionRequestEvidence => 'Dados do pedido';

  @override
  String get aiAttributionResponseEvidence => 'Dados da resposta';

  @override
  String aiAttributionSecondary(String model, String time, int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount chamadas',
      one: '1 chamada',
      zero: 'sem chamadas',
    );
    return '$model · $time · $_temp0';
  }

  @override
  String get aiAttributionSkill => 'Habilidade';

  @override
  String get aiAttributionSource => 'Fonte';

  @override
  String get aiAttributionStartedAt => 'Iniciado às';

  @override
  String get aiAttributionStatus => 'Estado';

  @override
  String get aiAttributionStatusCancelled => 'Cancelado';

  @override
  String get aiAttributionStatusFailed => 'Falhou';

  @override
  String get aiAttributionStatusPartial => 'Parcial';

  @override
  String get aiAttributionStatusSucceeded => 'Concluído';

  @override
  String aiAttributionSummary(String actor, String trigger, String status) {
    return '$actor · $trigger · $status';
  }

  @override
  String get aiAttributionTask => 'Tarefa';

  @override
  String get aiAttributionTitle => 'Atribuição de IA';

  @override
  String aiAttributionTokenBreakdown(
    String input,
    String output,
    String cached,
    String reasoning,
  ) {
    return 'Entrada: $input · Saída: $output · Em cache: $cached · Raciocínio: $reasoning';
  }

  @override
  String get aiAttributionTokens => 'Tokens';

  @override
  String get aiAttributionTokenUsageUnknown =>
      'Utilização de tokens desconhecida';

  @override
  String get aiAttributionTrigger => 'Origem';

  @override
  String get aiAttributionTriggerAgent => 'Agente';

  @override
  String get aiAttributionTriggerAutomatic => 'Automática';

  @override
  String get aiAttributionTriggerImported => 'Importada';

  @override
  String get aiAttributionTriggerManual => 'Manual';

  @override
  String get aiAttributionTriggerScheduled => 'Agendada';

  @override
  String get aiAttributionTriggerSynced => 'Da sincronização';

  @override
  String get aiAttributionUnavailable =>
      'A atribuição de IA não está disponível.';

  @override
  String get aiAttributionUnknownCreator => 'Autor desconhecido';

  @override
  String get aiAttributionUnknownModel => 'Modelo desconhecido';

  @override
  String get aiAttributionYou => 'Tu';

  @override
  String get aiCapabilityChipImageGeneration => 'Geração de imagem';

  @override
  String get aiCapabilityChipImageRecognition => 'Reconhecimento de imagem';

  @override
  String get aiCapabilityChipThinking => 'Pensando';

  @override
  String get aiCapabilityChipTranscription => 'Transcrição';

  @override
  String get aiCardCompanionOpenFullScreen =>
      'Ver o teu acompanhante em ecrã inteiro';

  @override
  String get aiCardCompanionStageNextOutfit => 'Trocar de roupa';

  @override
  String get aiCardCompanionStageTitle => 'Acompanhante em ecrã inteiro';

  @override
  String aiCardHistoryToggle(int count) {
    return 'Histórico · $count';
  }

  @override
  String get aiCardMenuActionDelete => 'Eliminar';

  @override
  String get aiCardMenuActionDuplicate => 'Duplicar';

  @override
  String get aiCardMenuActionEdit => 'Editar';

  @override
  String get aiCardMenuActionReset => 'Repor o padrão';

  @override
  String get aiCardMenuTooltip => 'Mais ações';

  @override
  String get aiCardProposalConfirmed => 'Confirmado';

  @override
  String get aiCardProposalDismissed => 'Dispensado';

  @override
  String get aiCardProposalKindAdd => 'Adicionar';

  @override
  String get aiCardProposalKindDue => 'Prazo';

  @override
  String get aiCardProposalKindEstimate => 'Estimativa';

  @override
  String get aiCardProposalKindLabel => 'Etiqueta';

  @override
  String get aiCardProposalKindMedia => 'Multimédia';

  @override
  String get aiCardProposalKindNote => 'Nota';

  @override
  String get aiCardProposalKindPriority => 'Prioridade';

  @override
  String get aiCardProposalKindRemove => 'Remover';

  @override
  String get aiCardProposalKindStatus => 'Estado';

  @override
  String get aiCardProposalKindUpdate => 'Atualizar';

  @override
  String get aiCardReadMore => 'mais';

  @override
  String get aiCardShowLess => 'menos';

  @override
  String get aiCardStatusChangesHint =>
      'Confirma cada uma em separado. Uma tarefa concluída sai das tuas listas de tarefas abertas.';

  @override
  String get aiCardStatusChangesTitle => 'Alterações de estado';

  @override
  String get aiCardTitle => 'Resumo de IA';

  @override
  String get aiCardUnmetRequestNoReason =>
      'As minhas observações explicam o que correu mal.';

  @override
  String get aiCardUnmetRequestShowObservations => 'Ver observações';

  @override
  String get aiCardUnmetRequestTitle => 'Não consegui fazer o que me pediste';

  @override
  String get aiConfigFailedToLoadModelsGeneric =>
      'Falha ao carregar modelos. Por favor, tente novamente.';

  @override
  String get aiConfigNoModelsAvailable =>
      'Nenhum modelo de IA está configurado ainda. Adicione um nas configurações.';

  @override
  String get aiConfigNoSuitableModelsAvailable =>
      'Nenhum modelo atende aos requisitos deste prompt. Configure modelos que suportem os recursos necessários.';

  @override
  String get aiConfigSelectProviderModalTitle =>
      'Selecione o provedor de inferência';

  @override
  String get aiConfigSelectProviderTypeModalTitle =>
      'Selecione o tipo de provedor';

  @override
  String get aiConfigUseReasoningFieldLabel => 'Usar raciocínio';

  @override
  String aiConsumptionAttributionReference(String id) {
    return 'Atribuição $id';
  }

  @override
  String aiConsumptionCallsLine(int count, int measured) {
    return 'Chamadas de IA: $count · impacto medido para $measured';
  }

  @override
  String aiConsumptionCostLine(String cost) {
    return 'Custo: $cost';
  }

  @override
  String get aiConsumptionDurationLessThanMinute => 'Menos de 1 min';

  @override
  String aiConsumptionDurationLine(String duration) {
    return 'Tempo de processamento: $duration';
  }

  @override
  String aiConsumptionImpactLine(String energy, String carbon, String water) {
    return 'Impacto: $energy · $carbon CO₂e · $water água';
  }

  @override
  String aiConsumptionLedgerCap(int limit) {
    return 'Mostrando as chamadas $limit mais recentes neste período';
  }

  @override
  String get aiConsumptionLedgerTitle => 'Chamadas recentes';

  @override
  String get aiConsumptionMetricsNotReported => 'Não relatado';

  @override
  String aiConsumptionTokensLabel(String tokens) {
    return '$tokens tokens';
  }

  @override
  String aiConsumptionTokensLine(String input, String output) {
    return 'Tokens: $input entrada · $output saída';
  }

  @override
  String get aiConsumptionTypeAgentTurn => 'Turno do agente';

  @override
  String get aiConsumptionTypeAudioSummary => 'Resumo';

  @override
  String get aiConsumptionTypeAudioTranscription => 'Transcrição';

  @override
  String get aiConsumptionTypeEmbeddingIndexing => 'Indexação de embeddings';

  @override
  String get aiConsumptionTypeImageAnalysis => 'Análise de imagem';

  @override
  String get aiConsumptionTypeImageGeneration => 'Geração de imagem';

  @override
  String get aiConsumptionTypePromptGeneration => 'Geração de prompt';

  @override
  String get aiConsumptionTypeTextGeneration => 'Geração de texto';

  @override
  String aiConsumptionWorkGroup(int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount chamadas',
      one: '1 chamada',
    );
    return 'Trabalho de IA · $_temp0';
  }

  @override
  String aiDeleteToastCascadeDescription(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Também removeu $count modelos: $names',
      one: 'Também removeu 1 modelo: $names',
    );
    return '$_temp0';
  }

  @override
  String aiDeleteToastErrorTitle(String name) {
    return 'Não foi possível excluir $name';
  }

  @override
  String get aiDeleteToastModelTitle => 'Modelo excluído';

  @override
  String get aiDeleteToastProfileTitle => 'Perfil excluído';

  @override
  String get aiDeleteToastPromptTitle => 'Prompt excluído';

  @override
  String get aiDeleteToastProviderTitle => 'Provedor excluído';

  @override
  String get aiDeleteToastSkillTitle => 'Habilidade excluída';

  @override
  String get aiDeleteToastUndoAction => 'Desfazer';

  @override
  String get aiFormCancel => 'Cancelar';

  @override
  String get aiFormFixErrors => 'Corrija os erros antes de salvar';

  @override
  String get aiFormNoChanges => 'Nenhuma alteração não salva';

  @override
  String get aiImageAnalysisPickerDefaultBadge => 'Padrão';

  @override
  String get aiImageAnalysisPickerTitle =>
      'Escolha um modelo de análise de imagem';

  @override
  String get aiImageGenerationPickerTitle =>
      'Escolha um modelo de geração de imagem';

  @override
  String get aiImpactBreakdownBoth => 'Ambos';

  @override
  String get aiImpactBreakdownCategory => 'Por categoria';

  @override
  String get aiImpactBreakdownModel => 'Por modelo';

  @override
  String get aiImpactCategoryTitle => 'Divisão por categoria';

  @override
  String get aiImpactChartHint =>
      'Toque em uma barra para definir o escopo das chamadas · toque em uma série para isolar';

  @override
  String get aiImpactChartShareCaption => 'Composição ao longo do tempo';

  @override
  String get aiImpactChartShareSegment => 'Compartilhar';

  @override
  String aiImpactChartTitle(String metric) {
    return '$metric por categoria';
  }

  @override
  String aiImpactChartTitleModel(String metric) {
    return '$metric por modelo';
  }

  @override
  String get aiImpactCoverageNote =>
      'Energia, CO₂e e custo são medidos apenas para modelos de nuvem.';

  @override
  String get aiImpactEmptyBody =>
      'As chamadas de IA de suas tarefas e agentes aparecerão aqui.';

  @override
  String get aiImpactEmptyTitle => 'Nenhum uso de IA neste intervalo';

  @override
  String get aiImpactKpiCarbon => 'CO₂E';

  @override
  String get aiImpactKpiCost => 'CUSTO';

  @override
  String aiImpactKpiDeltaBaseline(String period) {
    return 'vs $period';
  }

  @override
  String get aiImpactKpiEnergy => 'ENERGIA';

  @override
  String get aiImpactKpiRequests => 'PEDIDOS';

  @override
  String get aiImpactKpiTokens => 'FICHAS';

  @override
  String get aiImpactLedgerClearFilter => 'Mostrar tudo';

  @override
  String get aiImpactLoadError =>
      'Não foi possível carregar os dados de impacto da IA';

  @override
  String get aiImpactLocationColumn => 'LOCALIZAÇÃO';

  @override
  String get aiImpactLocationTitle => 'Impacto por localização';

  @override
  String get aiImpactLocationUnknown => 'Desconhecido';

  @override
  String get aiImpactMetricCarbon => 'CO₂e';

  @override
  String get aiImpactMetricCost => 'Custo';

  @override
  String get aiImpactMetricEnergy => 'Energia';

  @override
  String get aiImpactMetricRequests => 'Solicitações';

  @override
  String get aiImpactMetricTokens => 'Fichas';

  @override
  String aiImpactModelCallsLabel(String count) {
    return '$count chamadas';
  }

  @override
  String get aiImpactModelColumn => 'MODELO';

  @override
  String get aiImpactModelCostHeavy => 'caro';

  @override
  String get aiImpactModelCoverageNote =>
      'Os modelos locais estão excluídos deste gráfico.';

  @override
  String get aiImpactModelOther => 'Outros modelos';

  @override
  String aiImpactModelRatePerMillion(String cost) {
    return '$cost/1 milhão de tokens';
  }

  @override
  String get aiImpactModelTitle => 'Detalhamento do modelo';

  @override
  String get aiImpactModelUnknown => 'Modelo desconhecido';

  @override
  String get aiImpactRenewableColumn => 'RENOVÁVEL';

  @override
  String get aiImpactTitle => 'Impacto da IA';

  @override
  String get aiInferenceErrorAuthenticationTitle => 'Falha na autenticação';

  @override
  String get aiInferenceErrorConnectionFailedTitle => 'Falha na conexão';

  @override
  String get aiInferenceErrorInvalidRequestTitle => 'Solicitação inválida';

  @override
  String get aiInferenceErrorOutOfCreditSuggestion =>
      'Carrega crédito na tua conta deste fornecedor ou escolhe nas Configurações um modelo de outro fornecedor.';

  @override
  String get aiInferenceErrorOutOfCreditTitle => 'Sem crédito';

  @override
  String get aiInferenceErrorRateLimitTitle => 'Limite de taxa excedido';

  @override
  String get aiInferenceErrorRetryButton => 'Tentar novamente';

  @override
  String get aiInferenceErrorServerTitle => 'Erro no servidor';

  @override
  String get aiInferenceErrorSuggestionsTitle => 'Sugestões:';

  @override
  String get aiInferenceErrorTimeoutTitle => 'Solicitação expirou';

  @override
  String get aiInferenceErrorUnknownTitle => 'Erro';

  @override
  String get aiInternalsTitle => 'Detalhes do agente';

  @override
  String get aiModelCardDeleteTooltip => 'Excluir modelo';

  @override
  String get aiModelPickerByProviderLabel => 'Escolhe um provedor';

  @override
  String get aiModelPickerCurrentDefaultLabel => 'Padrão atual';

  @override
  String aiModelPickerProviderModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos',
      one: '1 modelo',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchBannerCta => 'Ver modelos';

  @override
  String aiModelWatchBannerHeadline(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$provider tem $count modelos novos',
      one: '$provider tem um modelo novo',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerMoreModels(int count, String models) {
    return '$models e mais $count';
  }

  @override
  String aiModelWatchBannerSemanticLabel(String providerName) {
    return 'Banner de modelos novos de $providerName';
  }

  @override
  String get aiModelWatchMarkSeenButton => 'Marcar como vistos';

  @override
  String get aiModelWatchNewBadge => 'Novo';

  @override
  String aiModelWatchNewModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos novos',
      one: '1 modelo novo',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchToggleSubtitle =>
      'O Lotti consulta a lista de modelos deste fornecedor de poucas em poucas horas e avisa-te quando aparece um modelo que antes não estava lá.';

  @override
  String get aiModelWatchToggleTitle => 'Avisar sobre modelos novos';

  @override
  String get aiOllamaInstallButton => 'Instalar';

  @override
  String get aiOllamaInstallCommandHint =>
      'Para o instalar, executa este comando no terminal:';

  @override
  String get aiOllamaInstallDiskFull =>
      'O disco está cheio. Liberta algum espaço e tenta novamente.';

  @override
  String aiOllamaInstallFailed(String error) {
    return 'A instalação falhou: $error';
  }

  @override
  String get aiOllamaInstallGeneric =>
      'Algo correu mal. Verifica a instalação do Ollama e tenta novamente.';

  @override
  String get aiOllamaInstalling => 'A instalar o modelo…';

  @override
  String get aiOllamaInstallModelNotFound =>
      'O modelo não foi encontrado na biblioteca do Ollama.';

  @override
  String get aiOllamaInstallQuestion => 'Instalar agora a partir do Lotti?';

  @override
  String get aiOllamaInstallServerUnreachable =>
      'Não é possível contactar o servidor Ollama. Está a correr?';

  @override
  String aiOllamaInstallStartFailed(int status) {
    return 'O Ollama não conseguiu iniciar a transferência (HTTP $status).';
  }

  @override
  String get aiOllamaInstallTimedOut =>
      'A transferência demorou demasiado. Verifica a ligação e tenta novamente.';

  @override
  String aiOllamaModelInstalledSuccessfully(String modelName) {
    return 'Modelo \"$modelName\" instalado com sucesso!';
  }

  @override
  String aiOllamaModelNotInstalledMessage(String model) {
    return 'O modelo \"$model\" não está instalado.';
  }

  @override
  String get aiOllamaModelNotInstalledTitle => 'Modelo não instalado';

  @override
  String get aiOllamaProviderMissing =>
      'Não há nenhum fornecedor Ollama configurado. Adiciona um nas definições.';

  @override
  String get aiPickProviderBadgeDesktopOnly => 'SOMENTE PARA COMPUTADOR';

  @override
  String get aiPickProviderBadgeNew => 'NOVO';

  @override
  String get aiPickProviderBadgeRecommended => 'RECOMENDADO';

  @override
  String get aiPickProviderContinueButton => 'Continuar';

  @override
  String get aiPickProviderDontShowAgainButton => 'Não mostrar novamente';

  @override
  String get aiPickProviderFooterHint =>
      'Você pode adicionar mais provedores posteriormente em Configurações → IA. Sua chave de API é armazenada localmente.';

  @override
  String get aiPickProviderModalTitle => 'Configurar recursos de IA';

  @override
  String get aiPickProviderSubtitle =>
      'Escolha um provedor para começar. Configuraremos modelos e um perfil inicial automaticamente.';

  @override
  String get aiProfileCardInUseBadge => 'Em uso';

  @override
  String get aiProfileModelPickerSearchHint => 'Pesquisar modelos…';

  @override
  String get aiProfileSlotModelMissing => 'faltando';

  @override
  String get aiProviderAlibabaName => 'Alibaba Cloud (Qwen)';

  @override
  String get aiProviderAnthropicName => 'Anthropic Claude';

  @override
  String get aiProviderCardDraftBadge => 'ESBOÇO';

  @override
  String get aiProviderCardFixButton => 'Corrigir';

  @override
  String aiProviderCardModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos',
      one: '1 modelo',
    );
    return '$_temp0';
  }

  @override
  String aiProviderCardModelCountWithLastUsed(int count, String lastUsed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos · último usado $lastUsed',
      one: '1 modelo · último usado $lastUsed',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardOllamaHint =>
      'Certifique-se de que Ollama esteja em execução';

  @override
  String aiProviderCardStatusConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conectado · $count modelos',
      one: 'Conectado · 1 modelo',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardStatusConnectedShort => 'Conectado';

  @override
  String get aiProviderCardStatusInvalidKey => 'Chave inválida';

  @override
  String get aiProviderCardStatusOffline =>
      'Off-line · Certifique-se de que Ollama esteja em execução';

  @override
  String get aiProviderCardStatusOfflineShort => 'Off-line';

  @override
  String get aiProviderConnectBackToProviders => 'Voltar para provedores';

  @override
  String get aiProviderConnectBreadcrumbAdd => 'Adicionar provedor';

  @override
  String get aiProviderConnectFieldBaseUrlHint =>
      'Deixe em branco para usar o endpoint oficial';

  @override
  String get aiProviderConnectFieldBaseUrlLabelOptional =>
      'URL base (opcional)';

  @override
  String get aiProviderConnectFieldBaseUrlPlaceholder =>
      'https://api.example.com';

  @override
  String get aiProviderConnectFieldDisplayNameHint =>
      'Mostrado na tua lista de provedores';

  @override
  String get aiProviderConnectionCheckingLabel =>
      'Verificando chave, listando modelos disponíveis…';

  @override
  String aiProviderConnectionFailedBadResponseDetail(String type) {
    return 'Formato de resposta inesperado: $type';
  }

  @override
  String aiProviderConnectionFailedHttpDetail(int status, String message) {
    return 'HTTP $status · $message';
  }

  @override
  String get aiProviderConnectionFailedInvalidBaseUrlDetail =>
      'O URL base deve incluir esquema http(s) e host (por exemplo, https://api.example.com)';

  @override
  String aiProviderConnectionFailedNetworkDetail(String message) {
    return '$message';
  }

  @override
  String get aiProviderConnectionFailedTimeoutDetail => 'A solicitação expirou';

  @override
  String aiProviderConnectionFailedTitle(String providerName) {
    return 'Não foi possível entrar em contato com $providerName. Verifique a chave ou sua rede.';
  }

  @override
  String get aiProviderConnectionRetestButton => 'Testar novamente';

  @override
  String get aiProviderConnectionRetryButton => 'Tentar novamente';

  @override
  String aiProviderConnectionVerifiedSubtitle(int count, int ms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos disponíveis em sua conta · respondeu em ${ms}ms',
      one: '1 modelo disponível em sua conta · respondeu em ${ms}ms',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderConnectionVerifiedTitle => 'Conexão verificada';

  @override
  String aiProviderConnectKeyHelperLink(String url) {
    return 'Obtenha uma chave em $url';
  }

  @override
  String get aiProviderConnectKeyHiddenLabel => 'Oculto';

  @override
  String get aiProviderConnectKeyPrivacyHint =>
      'Sua chave API nunca sai do seu dispositivo.';

  @override
  String aiProviderConnectPageTitle(String providerName) {
    return 'Conectar $providerName';
  }

  @override
  String get aiProviderConnectSaveAndContinue => 'Salvar e continuar';

  @override
  String get aiProviderConnectSaveAsDraft => 'Salvar como rascunho';

  @override
  String get aiProviderConnectSavedAsDraftToast => 'Salvo como rascunho';

  @override
  String get aiProviderConnectStepChoose => 'Escolha o provedor';

  @override
  String get aiProviderConnectStepConnect => 'Conectar';

  @override
  String get aiProviderConnectStepReview => 'Revisão';

  @override
  String get aiProviderDetailAddModelButton => 'Adicionar modelo';

  @override
  String get aiProviderDetailApiKeyLabel => 'Chave de API';

  @override
  String get aiProviderDetailBackTooltip => 'Voltar';

  @override
  String get aiProviderDetailBaseUrlLabel => 'URL base';

  @override
  String get aiProviderDetailConnectionTitle => 'Conexão';

  @override
  String get aiProviderDetailDangerZoneTitle => 'Zona de perigo';

  @override
  String get aiProviderDetailDisplayNameLabel => 'Nome de exibição';

  @override
  String get aiProviderDetailEditButton => 'Editar';

  @override
  String get aiProviderDetailEditTooltip => 'Editar provedor';

  @override
  String get aiProviderDetailLoadError =>
      'Não foi possível carregar este provedor. Tente novamente na lista Configurações de IA.';

  @override
  String get aiProviderDetailMissingMessage =>
      'Este provedor não está mais disponível.';

  @override
  String aiProviderDetailModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modelos · $count',
      one: 'Modelos · 1',
      zero: 'Models',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderDetailNoModelsMessage =>
      'Ainda não há modelos. Adicione um para começar a usar este provedor.';

  @override
  String get aiProviderDetailPageTitle => 'Detalhes do provedor';

  @override
  String get aiProviderDetailProfilesUsingTitle =>
      'Perfis que usam este provedor';

  @override
  String get aiProviderDetailRemoveButton => 'Remover provedor';

  @override
  String get aiProviderDetailRemoveDescription =>
      'Exclui o provedor e todos os modelos que dependem dele. Isto não pode ser desfeito.';

  @override
  String get aiProviderDetailRemoveTitle => 'Remover este provedor';

  @override
  String get aiProviderDetailValueUnset => 'Não definido';

  @override
  String get aiProviderElevenLabsName => 'ElevenLabs';

  @override
  String get aiProviderGeminiName => 'Google Gemini';

  @override
  String get aiProviderGenericOpenAiName => 'Compatível com OpenAI';

  @override
  String get aiProviderMeliousName => 'Melious.ai';

  @override
  String get aiProviderMistralName => 'Mistral';

  @override
  String get aiProviderNebiusAiStudioName => 'Nebius AI Studio';

  @override
  String get aiProviderOllamaName => 'Ollama';

  @override
  String get aiProviderOmlxName => 'oMLX (local)';

  @override
  String get aiProviderOpenAiName => 'OpenAI';

  @override
  String get aiProviderOpenRouterName => 'OpenRouter';

  @override
  String get aiProviderSherpaName => 'sherpa-onnx (no dispositivo)';

  @override
  String get aiProviderTaglineAlibaba =>
      'Modelos Qwen · multimodal · contexto longo';

  @override
  String get aiProviderTaglineAnthropic => 'Família Claude · contexto longo';

  @override
  String get aiProviderTaglineElevenLabs =>
      'Vozes naturais para leitura em voz alta';

  @override
  String get aiProviderTaglineGemini => 'Multimodal · transcrição de áudio';

  @override
  String get aiProviderTaglineMelious =>
      'Hospedado na UE · catálogo dinâmico · roteamento ecológico';

  @override
  String get aiProviderTaglineOllama =>
      'Funciona localmente · sem chamadas na nuvem';

  @override
  String get aiProviderTaglineOmlx =>
      'Inferência MLX local · Compatível com OpenAI';

  @override
  String get aiProviderTaglineOpenAi => 'Família GPT · visão + raciocínio';

  @override
  String get aiProviderTinyAsrName => 'TinyASR (no dispositivo)';

  @override
  String get aiProviderUnknownName => 'Provedor de IA';

  @override
  String get aiProviderVoxtralName => 'Voxtral (local)';

  @override
  String get aiProviderWhisperName => 'Whisper (local)';

  @override
  String get aiResponseDeleteCancel => 'Cancelar';

  @override
  String get aiResponseDeleteConfirm => 'Excluir';

  @override
  String get aiResponseDeleteError =>
      'Falha ao excluir a resposta do AI. Por favor, tente novamente.';

  @override
  String get aiResponseDeleteTitle => 'Excluir resposta de IA';

  @override
  String get aiResponseDeleteWarning =>
      'Tem certeza de que deseja excluir esta resposta de IA? Isto não pode ser desfeito.';

  @override
  String get aiResponseShowLess => 'Mostrar menos';

  @override
  String get aiResponseShowMore => 'Mostrar mais';

  @override
  String get aiRunningActivityOpenProgress => 'Mostrar o progresso da IA';

  @override
  String get aiRunningAnalyzingImage => 'A analisar imagem';

  @override
  String get aiRunningGeneratingImage => 'A gerar imagem';

  @override
  String get aiRunningSummarizingRecording => 'A resumir gravação';

  @override
  String get aiRunningTranscribingAudio => 'A transcrever áudio';

  @override
  String get aiRunningWorking => 'A IA está a trabalhar';

  @override
  String get aiRunningWritingPrompt => 'A escrever um prompt';

  @override
  String get aiSettingsAddedLabel => 'Adicionado';

  @override
  String get aiSettingsAddModelButton => 'Adicionar modelo';

  @override
  String get aiSettingsAddModelErrorDescription =>
      'Algo deu errado ao adicionar o modelo. Por favor, tente novamente.';

  @override
  String get aiSettingsAddModelErrorTitle =>
      'Não foi possível adicionar o modelo';

  @override
  String get aiSettingsAddModelTooltip =>
      'Adiciona este modelo ao teu provedor';

  @override
  String get aiSettingsAddProfileButton => 'Adicionar perfil';

  @override
  String get aiSettingsAddProviderButton => 'Adicionar provedor';

  @override
  String get aiSettingsAddSkillButton => 'Adicionar habilidade de escrita';

  @override
  String get aiSettingsAgentWakeConcurrencyDescription =>
      'Escolha quantos agentes diferentes podem executar inferência ao mesmo tempo. Valores mais altos respondem mais rapidamente, mas utilizam mais capacidade do provedor e do dispositivo.';

  @override
  String get aiSettingsAgentWakeConcurrencyLabel =>
      'Ativações simultâneas de agentes';

  @override
  String get aiSettingsClearAllFiltersTooltip => 'Limpar todos os filtros';

  @override
  String get aiSettingsClearFiltersButton => 'Limpar';

  @override
  String get aiSettingsCounterModels => 'Modelos';

  @override
  String get aiSettingsCounterProfiles => 'Perfis';

  @override
  String get aiSettingsCounterProviders => 'Provedores';

  @override
  String get aiSettingsDefaultProfileDescription =>
      'Perfil alternativo para agentes sem um modelo configurado neste dispositivo.';

  @override
  String get aiSettingsDefaultWakeCadenceDescription =>
      'Com que frequência os assistentes de tarefas se atualizam sozinhos quando nem a tarefa nem a sua categoria o definem. «No máximo de hora a hora» atualiza na mesma de imediato após uma gravação, um temporizador parado ou uma tarefa marcada como concluída, e no espaço de um minuto após uma imagem.';

  @override
  String get aiSettingsEmptyDescription =>
      'Adicione um para desbloquear transcrição, reconhecimento de imagem, geração de imagem e pesquisa semântica.';

  @override
  String get aiSettingsEmptyTitle => 'Ainda não há provedores';

  @override
  String aiSettingsFilterByCapabilityTooltip(String capability) {
    return 'Filtrar por capacidade $capability';
  }

  @override
  String aiSettingsFilterByProviderTooltip(String provider) {
    return 'Filtrar por $provider';
  }

  @override
  String get aiSettingsFilterByReasoningTooltip =>
      'Filtrar por capacidade de raciocínio';

  @override
  String get aiSettingsFtueBannerDescription =>
      'Demora cerca de um minuto. Lotti configurará modelos e um perfil inicial para você.';

  @override
  String get aiSettingsFtueBannerStartButton => 'Iniciar configuração';

  @override
  String get aiSettingsFtueBannerTitle =>
      'Adiciona o teu primeiro provedor de IA';

  @override
  String get aiSettingsModalityAudio => 'Áudio';

  @override
  String get aiSettingsModalityText => 'Texto';

  @override
  String get aiSettingsModalityVision => 'Visão';

  @override
  String get aiSettingsNoDefaultProfile => 'Sem perfil predefinido';

  @override
  String get aiSettingsNoModelsConfigured => 'Nenhum modelo de IA configurado';

  @override
  String get aiSettingsNoProvidersConfigured =>
      'Nenhum provedor de IA configurado';

  @override
  String get aiSettingsPageLead =>
      'Configure os provedores de IA, os modelos que Lotti pode chamar e os perfis de inferência que decidem qual modelo lida com qual tarefa.';

  @override
  String get aiSettingsPageTitle => 'Configurações de IA';

  @override
  String get aiSettingsReasoningLabel => 'Raciocínio';

  @override
  String get aiSettingsRemoveModelTooltip =>
      'Remove este modelo do teu provedor';

  @override
  String get aiSettingsSearchHint => 'Pesquisar nas definições de IA';

  @override
  String get aiSettingsSearchHintShort => 'Pesquisar';

  @override
  String get aiSettingsTabModels => 'Modelos';

  @override
  String get aiSettingsTabProfiles => 'Perfis';

  @override
  String get aiSettingsTabProviders => 'Provedores';

  @override
  String get aiSettingsTabSkills => 'Habilidades de escrita';

  @override
  String get aiSetupPreviewAcceptButton => 'Aceitar e finalizar';

  @override
  String get aiSetupPreviewAlreadyAddedSectionLabel => 'Já adicionado';

  @override
  String aiSetupPreviewCategoryFooter(String categoryName) {
    return 'Configure uma categoria de teste $categoryName para experimentar.';
  }

  @override
  String aiSetupPreviewConnectedHeader(String providerName) {
    return '$providerName conectado';
  }

  @override
  String get aiSetupPreviewCustomizeButton => 'Personalizar';

  @override
  String get aiSetupPreviewLead =>
      'Revise o que Lotti irá adicionar. Desmarque tudo o que você não deseja; você sempre pode configurá-lo manualmente mais tarde.';

  @override
  String get aiSetupPreviewLiveBadge => 'Ao vivo';

  @override
  String aiSetupPreviewModalTitle(String providerName) {
    return 'Configuração de $providerName';
  }

  @override
  String get aiSetupPreviewModelsSectionLabel => 'Modelos';

  @override
  String get aiSetupPreviewProfileSectionLabel => 'Perfil de inferência';

  @override
  String get aiSetupPreviewProfileSetActiveBadge => 'Definir ativo';

  @override
  String aiSetupResultBulletCategoryCreated(String categoryName) {
    return 'Configure uma categoria de teste $categoryName para experimentar';
  }

  @override
  String aiSetupResultBulletCategoryReused(String categoryName) {
    return 'Reutilizando a categoria de teste existente $categoryName';
  }

  @override
  String aiSetupResultBulletModels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos configurados',
      one: '1 modelo configurado',
    );
    return '$_temp0';
  }

  @override
  String aiSetupResultBulletProfile(String profileName) {
    return 'Perfil de inferência criado $profileName';
  }

  @override
  String aiSetupResultErrorsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemas',
      one: '1 issue',
    );
    return '$_temp0 durante a configuração';
  }

  @override
  String aiSetupResultHeader(String providerName) {
    return '$providerName está conectado';
  }

  @override
  String aiSetupResultKnownModelsMissing(String providerName) {
    return 'Falha ao encontrar as configurações necessárias do modelo $providerName';
  }

  @override
  String get aiSetupResultLead =>
      'Nós configuramos as coisas para você. Os recursos de IA estão prontos para uso em seu diário.';

  @override
  String aiSetupResultModalTitle(String providerName) {
    return '$providerName pronto';
  }

  @override
  String get aiSetupResultStartUsingButton => 'Começar a usar a IA';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Cria modelos otimizados, prompts e uma categoria de teste';

  @override
  String aiSetupWizardDescription(String providerName) {
    return 'Configurar ou atualizar modelos, prompts e categoria de teste para $providerName';
  }

  @override
  String get aiSetupWizardRunButton => 'Executar configuração';

  @override
  String get aiSetupWizardRunLabel => 'Executar o assistente de configuração';

  @override
  String get aiSetupWizardRunningButton => 'A executar…';

  @override
  String get aiSetupWizardSafeToRunMultiple =>
      'É seguro executar várias vezes - os itens existentes serão mantidos';

  @override
  String get aiSetupWizardTitle => 'Assistente de configuração de IA';

  @override
  String get aiSkillNoProfileConfigured =>
      'Não há nenhum perfil de IA configurado para esta entrada, por isso nada pôde ser executado.';

  @override
  String get aiSummaryLoadFailed =>
      'Não foi possível carregar o agente desta tarefa';

  @override
  String get aiSummaryPlayTooltip => 'Resumo do jogo';

  @override
  String get aiSummaryPreparingTooltip => 'Preparando áudio';

  @override
  String get aiSummaryRetry => 'Tentar novamente';

  @override
  String get aiSummarySpeakTooltip => 'Leia o resumo em voz alta localmente';

  @override
  String get aiSummaryStopTooltip => 'Pare';

  @override
  String get aiSummaryThinkingLabel => 'A pensar…';

  @override
  String get aiSummaryTtsUnavailable =>
      'A conversão de texto em fala não está disponível';

  @override
  String get aiTaskSummaryTitle => 'Resumo da tarefa de IA';

  @override
  String get aiTranscriptionNoModelConfigured =>
      'Ainda não há nenhum modelo de voz para texto configurado, por isso esta gravação não pôde ser transcrita. Adiciona um nas definições de IA e toca em Repetir.';

  @override
  String get aiTranscriptionPickerDefaultBadge => 'Padrão';

  @override
  String get aiTranscriptionPickerTitle => 'Escolha um modelo de transcrição';

  @override
  String get apiKeyAddPageTitle => 'Adicionar provedor';

  @override
  String get apiKeyAuthenticationDescription => 'Protege a tua ligação à API';

  @override
  String get apiKeyAuthenticationTitle => 'Autenticação';

  @override
  String get apiKeyAvailableModelsDescription =>
      'Adicione rapidamente modelos pré-configurados para este provedor';

  @override
  String get apiKeyAvailableModelsTitle => 'Modelos Disponíveis';

  @override
  String get apiKeyBaseUrlLabel => 'URL base';

  @override
  String get apiKeyDisplayNameHint => 'Digite um nome amigável';

  @override
  String get apiKeyDisplayNameLabel => 'Nome de exibição';

  @override
  String get apiKeyDynamicModelsDescription =>
      'Pesquise o catálogo de modelos ao vivo deste fornecedor e adicione qualquer modelo';

  @override
  String get apiKeyEditGoBackButton => 'Voltar';

  @override
  String get apiKeyEditLoadError =>
      'Falha ao carregar a configuração da chave de API';

  @override
  String get apiKeyEditLoadErrorRetry =>
      'Tente novamente ou entre em contato com o suporte';

  @override
  String get apiKeyEditPageTitle => 'Editar provedor';

  @override
  String get apiKeyHideTooltip => 'Ocultar chave de API';

  @override
  String get apiKeyInputHint => 'Introduz a tua chave de API';

  @override
  String get apiKeyInputLabel => 'Chave de API';

  @override
  String apiKeyKnownModelInputLabel(String modalities) {
    return 'Entrada: $modalities';
  }

  @override
  String apiKeyKnownModelOutputLabel(String modalities) {
    return 'Saída: $modalities';
  }

  @override
  String get apiKeyProviderConfigDescription =>
      'Defina as configurações do seu provedor de inferência de IA';

  @override
  String get apiKeyProviderConfigTitle => 'Configuração do provedor';

  @override
  String get apiKeyProviderTypeHint => 'Selecione um tipo de provedor';

  @override
  String get apiKeyProviderTypeLabel => 'Tipo de provedor';

  @override
  String get apiKeyShowTooltip => 'Mostrar chave de API';

  @override
  String get appClosingMessage => 'Salvando tudo. Aguarde um instante.';

  @override
  String get appClosingTitle => 'Fechando o Lotti…';

  @override
  String get audioPlayerPause => 'Pausar áudio';

  @override
  String get audioPlayerPlay => 'Reproduzir áudio';

  @override
  String audioPlayerPosition(String current, String total) {
    return '$current de $total';
  }

  @override
  String get audioPlayerSeekHint =>
      'Desliza para cima ou para baixo para avançar ou recuar; toca ou arrasta para percorrer.';

  @override
  String audioPlayerSpeed(String speed) {
    return 'Velocidade de reprodução, $speed';
  }

  @override
  String get audioPlayerTimeline => 'Linha de tempo do áudio';

  @override
  String get audioPlayerWaveform => 'Forma de onda do áudio';

  @override
  String get audioRecordingDiscardDialogBody =>
      'Esta gravação será excluída. Nenhuma entrada de áudio, transcrição ou resumo da tarefa será criada.';

  @override
  String get audioRecordingDiscardDialogCancel => 'Continue gravando';

  @override
  String get audioRecordingDiscardDialogConfirm => 'Descartar';

  @override
  String get audioRecordingDiscardDialogTitle => 'Descartar gravação?';

  @override
  String get audioRecordingLive => 'Gravação iniciada';

  @override
  String get audioRecordingPause => 'Pausar';

  @override
  String get audioRecordingResume => 'Retomar';

  @override
  String get audioRecordings => 'Gravações de áudio';

  @override
  String get audioRecordingStop => 'Parar';

  @override
  String get avatarCropHint => 'Arrasta para mover · belisca para ampliar';

  @override
  String get avatarCropPreviewLabel => 'Assim vai ficar na lista';

  @override
  String get avatarCropTitle => 'Escolhe o rosto';

  @override
  String get avatarCropUse => 'Usar a foto';

  @override
  String backfillAdvancedRecoveryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ações',
      one: '1 ação',
    );
    return '$_temp0';
  }

  @override
  String get backfillAdvancedRecoveryTitle => 'Recuperação avançada';

  @override
  String get backfillAskPeersConfirmAccept => 'Pergunte aos colegas';

  @override
  String backfillAskPeersConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Isso faz com que todas $count entradas de log de sequência não resolvíveis voltem a ser perdidas, para que a varredura de preenchimento normal pergunte novamente aos pares. Os pares que ainda possuem a carga responderão; entradas verdadeiramente irrecuperáveis serão retiradas novamente após a janela de anistia de 7 dias.',
      one: 'Isso transforma 1 entrada de log de sequência insolúvel de volta em falta, para que a varredura de preenchimento normal pergunte novamente aos pares. Os pares que ainda possuem a carga responderão; entradas verdadeiramente irrecuperáveis ​​serão retiradas novamente após a janela de anistia de 7 dias.',
    );
    return '$_temp0';
  }

  @override
  String get backfillAskPeersConfirmTitle =>
      'Perguntar novamente aos colegas sobre entradas insolúveis?';

  @override
  String get backfillAskPeersDescription =>
      'Inverta todas as entradas de log de sequência não resolvidas de volta para ausentes e deixe o backfill normal varrer novamente os pares.';

  @override
  String get backfillAskPeersProcessing => 'Reabrindo…';

  @override
  String get backfillAskPeersTitle => 'Pergunte aos colegas o que é insolúvel';

  @override
  String backfillAskPeersTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Peça aos colegas $count entradas',
      one: 'Peça aos colegas 1 entrada',
    );
    return '$_temp0';
  }

  @override
  String get backfillCatchUpDescription =>
      'Extraia entradas ausentes recentes de colegas agora mesmo.';

  @override
  String get backfillClocksDescription =>
      'Adiciona um relógio vetorial às definições das configurações (categorias, etiquetas, hábitos, painéis, mensuráveis e termos do dicionário), às ligações entre entradas, às entidades e às ligações dos agentes guardadas sem um, para que os teus outros dispositivos as possam ordenar e receber. Basta executá-lo num só dispositivo.';

  @override
  String get backfillClocksFailed =>
      'Não foi possível reparar os relógios vetoriais';

  @override
  String get backfillClocksTitle => 'Relógios vetoriais';

  @override
  String get backfillClocksTrigger => 'Reparar relógios vetoriais';

  @override
  String backfillDevicesMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IDs de dispositivo',
      one: '1 ID de dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get backfillManualDescription =>
      'Solicite todas as entradas ausentes, independentemente da idade. Use isto para recuperar lacunas de sincronização mais antigas.';

  @override
  String get backfillManualProcessing => 'Processando...';

  @override
  String get backfillManualTitle => 'Preenchimento manual';

  @override
  String get backfillManualTrigger => 'Solicitar entradas ausentes';

  @override
  String get backfillRecordsAgentEntities => 'Entidades de agentes';

  @override
  String get backfillRecordsAgentLinks => 'Ligações de agentes';

  @override
  String get backfillRecordsAiConfigs => 'Configurações de IA';

  @override
  String get backfillRecordsConsumptionEvents => 'Eventos de utilização de IA';

  @override
  String get backfillRecordsDefinitions => 'Definições das configurações';

  @override
  String get backfillRecordsEmbeddingVectors => 'Incorporações';

  @override
  String get backfillRecordsEmbeddingVectorsHeld => 'Incorporações em espera';

  @override
  String get backfillRecordsEntryLinks => 'Ligações entre entradas';

  @override
  String get backfillRecordsHint =>
      'Inclui os eliminados. Dispositivos sincronizados mostram aqui os mesmos números; os contadores registados podem diferir entre eles.';

  @override
  String get backfillRecordsJournal => 'Entradas do diário';

  @override
  String get backfillRecordsNotifications => 'Notificações';

  @override
  String get backfillRecordsTitle => 'Registos neste dispositivo';

  @override
  String get backfillReRequestDescription =>
      'Solicite novamente entradas que foram solicitadas, mas nunca recebidas. Use isto quando as respostas estiverem travadas.';

  @override
  String get backfillReRequestProcessing => 'Solicitando novamente...';

  @override
  String get backfillReRequestTitle => 'Nova solicitação pendente';

  @override
  String get backfillReRequestTrigger =>
      'Solicitar novamente entradas pendentes';

  @override
  String get backfillResetUnresolvableDescription =>
      'Redefina as entradas marcadas como insolúveis de volta para ausentes para que possam ser solicitadas novamente. Use após o repovoamento do log de sequência.';

  @override
  String get backfillResetUnresolvableProcessing => 'Redefinindo...';

  @override
  String get backfillResetUnresolvableTitle => 'Redefinir insolúvel';

  @override
  String get backfillResetUnresolvableTrigger =>
      'Redefinir entradas insolúveis';

  @override
  String get backfillRetireStuckConfirmAccept => 'Retirar agora';

  @override
  String backfillRetireStuckConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Isso marca $count entradas de log de sequência atualmente abertas (ausentes ou solicitadas) como insolúveis. Use isto para desbloquear a marca d\'água quando as entradas ficarem presas por um tempo sem que o período de anistia de 7 dias tenha passado. As entradas ainda poderão ser ressuscitadas se sua carga chegar posteriormente ao disco com um relógio vetorial válido.',
      one: 'Isso marca 1 entrada de log de sequência atualmente aberta (ausente ou solicitada) como insolúvel. Use isto para desbloquear a marca d\'água quando as entradas ficarem presas por um tempo sem que o período de anistia de 7 dias tenha passado. As entradas ainda poderão ser ressuscitadas se sua carga útil chegar posteriormente ao disco com um relógio de vetor válido.',
    );
    return '$_temp0';
  }

  @override
  String get backfillRetireStuckConfirmTitle =>
      'Descontinuar entradas travadas agora?';

  @override
  String get backfillRetireStuckDescription =>
      'Força todas as entradas de log de sequência solicitadas ou ausentes atualmente abertas a serem insolúveis. Ignora a anistia de 7 dias – use apenas para linhas travadas que bloqueiam a marca d’água.';

  @override
  String get backfillRetireStuckProcessing => 'Aposentar-se…';

  @override
  String get backfillRetireStuckTitle => 'Remover entradas travadas';

  @override
  String backfillRetireStuckTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retirar $count entradas travadas',
      one: 'Retirar 1 entrada travada',
    );
    return '$_temp0';
  }

  @override
  String get backfillStatsBackfilled => 'Preenchido';

  @override
  String get backfillStatsBurned => 'Queimado';

  @override
  String get backfillStatsByDevice => 'Contadores registados por dispositivo';

  @override
  String get backfillStatsDeleted => 'Excluído';

  @override
  String get backfillStatsMissing => 'Desaparecido';

  @override
  String get backfillStatsNoData => 'Não há dados de sincronização disponíveis';

  @override
  String get backfillStatsReceived => 'Recebido';

  @override
  String get backfillStatsRefresh => 'Atualizar estatísticas';

  @override
  String get backfillStatsRequested => 'Solicitado';

  @override
  String get backfillStatsSkipped => 'Ignorado';

  @override
  String backfillStatsThisDevice(String name) {
    return '$name (este dispositivo)';
  }

  @override
  String get backfillStatsTitle => 'Estatísticas de sincronização';

  @override
  String get backfillStatsTrackedCounters => 'Contadores registados';

  @override
  String get backfillStatsUnresolvable => 'Insolúvel';

  @override
  String get backfillStatusInboundQueue => 'Fila de entrada';

  @override
  String get backfillStatusMissing => 'Desaparecido';

  @override
  String get backfillToggleDescription =>
      'Solicita entradas ausentes das últimas 24 horas.';

  @override
  String get backfillToggleTitle => 'Preenchimento automático';

  @override
  String get basicSettings => 'Configurações básicas';

  @override
  String get calendarHasPlanLabel => 'Tem um plano';

  @override
  String get calendarTodayLabel => 'Hoje';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get categoryActiveDescription =>
      'As categorias inativas não aparecerão nas listas de seleção';

  @override
  String get categoryActiveSwitchDescription =>
      'Selecionável para novas entradas';

  @override
  String get categoryAgentWakeCadenceDescription =>
      'Aplica-se a cada tarefa desta categoria sem ritmo próprio, incluindo as tarefas existentes.';

  @override
  String get categoryAiDefaultsDescription =>
      'Defina o perfil de IA padrão e o modelo de agente para novas tarefas nesta categoria';

  @override
  String get categoryAiDefaultsTitle => 'Padrões de IA';

  @override
  String get categoryAutomaticAgentWakesDescription =>
      'Permite que o assistente desta categoria seja executado automaticamente quando uma tarefa muda. Aplica-se a tarefas novas; as existentes mantêm a sua própria definição.';

  @override
  String get categoryAutomaticAgentWakesLabel =>
      'Ativar o assistente automaticamente';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Transcrever novo áudio, analisar novas imagens, resumir pull requests e descrever os documentos que editas nesta categoria automaticamente';

  @override
  String get categoryAutomaticInferenceLabel => 'Inferência automática';

  @override
  String get categoryCreationError =>
      'Falha ao criar categoria. Por favor, tente novamente.';

  @override
  String get categoryCrumbMovedOut => 'Sem categoria';

  @override
  String categoryCrumbMovedTo(String category) {
    return 'Agora em $category';
  }

  @override
  String get categoryDayPlanDescription =>
      'Disponibilize esta categoria para seleção no plano diário';

  @override
  String get categoryDayPlanLabel => 'Planeamento do dia';

  @override
  String get categoryDefaultEventTemplateHint => 'Selecione um modelo';

  @override
  String get categoryDefaultEventTemplateLabel =>
      'Modelo de agente de eventos padrão';

  @override
  String get categoryDefaultLanguageDescription =>
      'Defina um idioma padrão para tarefas nesta categoria';

  @override
  String get categoryDefaultProfileHint => 'Selecione um perfil';

  @override
  String get categoryDefaultTemplateHint => 'Selecione um modelo';

  @override
  String get categoryDefaultTemplateLabel => 'Modelo de agente padrão';

  @override
  String get categoryDeleteConfirm => 'Sim, excluir esta categoria';

  @override
  String get categoryDeleteConfirmation =>
      'Esta ação não pode ser desfeita. Todas as entradas nesta categoria permanecerão, mas não serão mais categorizadas.';

  @override
  String get categoryDeleteTitle => 'Excluir categoria?';

  @override
  String get categoryFavoriteBadgeLabel => 'Favorito';

  @override
  String get categoryFavoriteDescription =>
      'Marcar esta categoria como favorita';

  @override
  String get categoryIconChooseHint => 'Selecione um ícone';

  @override
  String get categoryIconCreateHint => 'Selecione um ícone';

  @override
  String get categoryIconEditHint => 'Selecione um ícone diferente';

  @override
  String get categoryIconLabel => 'Ícone';

  @override
  String get categoryIconPickerTitle => 'Escolha o ícone';

  @override
  String get categoryKnowledgeBriefHint =>
      'App Flutter, repositório em github.com/…, testes com make test, …';

  @override
  String get categoryKnowledgeBriefLabel => 'Conhecimento da categoria';

  @override
  String get categoryKnowledgeBriefSectionDescription =>
      'O que todo prompt de IA para tarefas desta categoria deve saber: do que se trata, onde está o código, convenções, armadilhas. É incluído exatamente como foi escrito.';

  @override
  String get categoryKnowledgeBriefSectionTitle => 'Conhecimento da categoria';

  @override
  String get categoryNameRequired => 'O nome da categoria é obrigatório';

  @override
  String get categoryNotFound => 'Categoria não encontrada';

  @override
  String get categoryPrivateBadgeLabel => 'Privado';

  @override
  String get categoryPrivateDescription =>
      'Visível apenas quando entradas privadas são mostradas';

  @override
  String get categorySearchPlaceholder => 'Pesquisar categorias…';

  @override
  String get changeSetCardTitle => 'Mudanças propostas';

  @override
  String get changeSetConfirmAll => 'Confirme tudo';

  @override
  String get changeSetConfirmError => 'Falha ao aplicar a alteração';

  @override
  String get changeSetItemConfirmed => 'Alteração aplicada';

  @override
  String changeSetItemConfirmedWithWarning(String warning) {
    return 'Aplicado com aviso: $warning';
  }

  @override
  String get changeSetItemRejected => 'Alteração rejeitada';

  @override
  String changeSetPendingCount(int count) {
    return '$count pendentes';
  }

  @override
  String get changeSetSwipeConfirm => 'Confirmar';

  @override
  String get changeSetSwipeReject => 'Rejeitar';

  @override
  String get chatInputCancelRealtime => 'Cancelar (Esc)';

  @override
  String get chatInputCancelRecording => 'Cancelar gravação (Esc)';

  @override
  String get chatInputConfigureModel => 'Configurar modelo';

  @override
  String get chatInputFinishRecording => 'Pronto — lê antes de enviar';

  @override
  String get chatInputHintDefault =>
      'Pergunta sobre as tuas tarefas e produtividade...';

  @override
  String get chatInputHintSelectModel =>
      'Selecione um modelo para começar a conversar';

  @override
  String get chatInputKeyboardHint =>
      'Enter envia · Shift+Enter para uma nova linha';

  @override
  String get chatInputListening => 'Ouvindo...';

  @override
  String get chatInputMentionsLabel => 'Sugestões';

  @override
  String get chatInputNoAudioRecorded =>
      'Não foi gravado áudio. Tenta novamente.';

  @override
  String get chatInputPleaseWait => 'Por favor, espere...';

  @override
  String get chatInputProcessing => 'Processando...';

  @override
  String get chatInputRecordingFailed => 'Falha na gravação. Tente novamente.';

  @override
  String get chatInputRecordingNoAudioModel =>
      'Ainda não há nenhum modelo de transcrição configurado. Adiciona um modelo compatível com áudio nas definições de IA.';

  @override
  String get chatInputRecordingNoAudioModelKept =>
      'Ainda não há nenhum modelo de transcrição configurado. A tua gravação está guardada no diário de bordo. Adiciona um modelo compatível com áudio nas definições de IA.';

  @override
  String get chatInputRecordingNoMicPermission =>
      'O Lotti não consegue usar o microfone. Ativa o acesso ao microfone para o Lotti nas definições do sistema.';

  @override
  String get chatInputRecordVoice => 'Gravar mensagem de voz';

  @override
  String get chatInputSendTooltip => 'Enviar mensagem';

  @override
  String get chatInputStopRealtime => 'Interromper a transcrição ao vivo';

  @override
  String get chatInputStopTooltip => 'Parar';

  @override
  String get chatInputStopTranscribe => 'Pare e transcreva';

  @override
  String get chatInputTranscriptionFailed =>
      'A transcrição da gravação falhou. Tenta de novo.';

  @override
  String get chatInputTranscriptionFailedKept =>
      'A transcrição falhou. A tua gravação está guardada no diário de bordo, por isso nada se perdeu.';

  @override
  String get checkInAddNoteHint => 'Adiciona uma nota…';

  @override
  String get checkInAvoidLabel => 'Melhor evitar';

  @override
  String checkInComposerSubtitle(String name, String day) {
    return 'com $name · última conversa $day';
  }

  @override
  String checkInComposerSubtitleNoContact(String name) {
    return 'com $name · ainda sem check-in';
  }

  @override
  String checkInComposerWithName(String name) {
    return 'com $name';
  }

  @override
  String checkInContextSummary(String type, String time, String duration) {
    return '$type · $time · $duration';
  }

  @override
  String get checkInDeleteConfirmMessage =>
      'Excluir este registro? Isso não pode ser desfeito.';

  @override
  String get checkInDictateButton => 'Ditar';

  @override
  String get checkInDiscardDraftAudioKeptMessage =>
      'Descartar este check-in? A gravação fica no diário.';

  @override
  String get checkInDiscardDraftMessage =>
      'Descartar este check-in? Nada foi guardado.';

  @override
  String get checkInDiscardDraftRecordingMessage =>
      'Descartar este check-in e a gravação? A gravação será eliminada.';

  @override
  String get checkInDiscardRecording => 'Descartar';

  @override
  String get checkInDiscardRecordingBody =>
      'O áudio é apagado. O teu check-in continua aberto.';

  @override
  String get checkInDurationChip => 'Duração';

  @override
  String checkInDurationChipSemantics(String duration) {
    return 'Duração: $duration. Alterar';
  }

  @override
  String get checkInDurationQuickPickHint =>
      'Toca numa duração para a guardar, ou roda a roda.';

  @override
  String checkInDurationSemanticsLabel(String label) {
    return 'Definir a duração para $label';
  }

  @override
  String get checkInEditTitle => 'Editar registro';

  @override
  String get checkInErrorCreateFailed =>
      'Não foi possível salvar o registro. Tente novamente.';

  @override
  String get checkInErrorDeleteFailed =>
      'Não foi possível excluir o registro. Tente novamente.';

  @override
  String get checkInInteractionCall => 'Ligação';

  @override
  String get checkInInteractionInPerson => 'Pessoalmente';

  @override
  String get checkInInteractionLabel => 'Como vocês conversaram?';

  @override
  String get checkInInteractionMessage => 'Mensagem';

  @override
  String get checkInInteractionOther => 'Outro';

  @override
  String get checkInInteractionVideoCall => 'Videochamada';

  @override
  String get checkInMicrophoneDeniedBody =>
      'Ativa-o para a Lotti nas definições do sistema e depois toca em Ditar. Nada foi gravado.';

  @override
  String get checkInMicrophoneDeniedCalloutTitle =>
      'Permite o acesso ao microfone';

  @override
  String get checkInMoreCaptionFeeling => 'Sensação';

  @override
  String get checkInNarrativeHint => 'Sobre o que falaram? Uma linha chega.';

  @override
  String get checkInNoDuration => 'Sem duração';

  @override
  String get checkInOpenSettingsButton => 'Abrir definições';

  @override
  String get checkInPayAttentionLabel => 'Na próxima vez, preste atenção em';

  @override
  String get checkInPreparingLabel => 'A preparar o áudio…';

  @override
  String get checkInRecorderBusyBody =>
      'Para-a primeiro no indicador de gravação e tenta de novo. Nada de novo foi gravado.';

  @override
  String get checkInRecorderBusyTitle => 'Já há uma gravação a decorrer';

  @override
  String get checkInRecordingFailedBody =>
      'Não foi possível iniciar o microfone. Tenta de novo ou escreve o check-in. Nada foi gravado.';

  @override
  String get checkInRecordingFailedTitle => 'A gravação não começou';

  @override
  String get checkInRecordingNotSavedBody =>
      'A gravação não pôde ser guardada. Tenta de novo ou escreve o check-in.';

  @override
  String get checkInRecordingNotSavedTitle =>
      'Não foi possível guardar a gravação';

  @override
  String get checkInRemoveTake => 'Remover gravação';

  @override
  String get checkInRowDetails => 'Temas e a próxima vez';

  @override
  String get checkInSaveBlockedEmpty =>
      'Acrescenta algumas palavras para guardar';

  @override
  String get checkInSaveButton => 'Guardar check-in';

  @override
  String get checkInSaveShortButton => 'Guardar';

  @override
  String checkInSaveShortcutHint(String shortcut) {
    return '$shortcut para guardar';
  }

  @override
  String get checkInSentimentDelightful => 'Maravilhoso';

  @override
  String get checkInSentimentDifficult => 'Difícil';

  @override
  String get checkInSentimentGood => 'Bom';

  @override
  String get checkInSentimentLabel => 'Como foi?';

  @override
  String get checkInSentimentNeutral => 'Neutro';

  @override
  String get checkInSentimentOptional =>
      'Opcional. Nunca é preenchido pelo agente.';

  @override
  String get checkInSentimentStrained => 'Tenso';

  @override
  String get checkInSourceCall =>
      'Da chamada que fizeste a partir desta página. Tudo é editável.';

  @override
  String get checkInSourceDictation =>
      'Do que disseste na tua gravação. Tudo é editável.';

  @override
  String get checkInSourceMessage =>
      'Da mensagem que enviaste a partir desta página. Tudo é editável.';

  @override
  String checkInSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String checkInSpokenSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count segundos',
      one: '1 segundo',
    );
    return '$_temp0';
  }

  @override
  String get checkInStartedLabel => 'Começou';

  @override
  String get checkInStatusPaused => 'Em pausa';

  @override
  String get checkInStatusRecording => 'A gravar';

  @override
  String get checkInTakeRemoved => 'Gravação removida';

  @override
  String get checkInTakeWordsFollow =>
      'Você já pode salvar — as palavras vêm depois.';

  @override
  String checkInTimeChipSemantics(String time) {
    return 'Início: $time. Alterar';
  }

  @override
  String get checkInTopicsHint =>
      'Separados por vírgulas, ex.: trabalho, viagens';

  @override
  String get checkInTopicsLabel => 'Assuntos';

  @override
  String get checkInTranscriptionUnavailableTitle =>
      'Sem modelo de transcrição configurado';

  @override
  String get checkInTranscriptMissingBody =>
      'A tua gravação fica guardada no diário, mesmo que descartes este registro. Tenta de novo daqui a pouco.';

  @override
  String get checkInTranscriptUnavailable =>
      'Escolha um perfil de inferência padrão com um modelo de transcrição nas configurações de IA, ou escreva seu registro de contato.';

  @override
  String checkInTypeChipSemantics(String type) {
    return 'Tipo: $type. Alterar';
  }

  @override
  String get checkInTypeInstead => 'Escrever em vez disso';

  @override
  String checkInWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras',
      one: '1 palavra',
      zero: '0 palavras',
    );
    return '$_temp0';
  }

  @override
  String get checklistAddAnother => 'Adicionar outra lista de verificação';

  @override
  String get checklistAddItem => 'Adicionar item';

  @override
  String checklistAiConfidenceLabel(String level) {
    return 'Confiança: $level';
  }

  @override
  String get checklistAiMarkComplete => 'Marcar como concluído';

  @override
  String get checklistAiSuggestionBody => 'Este item parece estar concluído:';

  @override
  String get checklistAiSuggestionTitle => 'Sugestão de IA';

  @override
  String checklistAllDoneCount(int count) {
    return 'Tudo concluído ($count)';
  }

  @override
  String checklistArchivedCount(int count) {
    return 'Arquivados: $count';
  }

  @override
  String get checklistCollapseTooltip => 'Recolher';

  @override
  String checklistCompletedShort(int completed, int total) {
    return '$completed/$total concluído';
  }

  @override
  String get checklistCopied => 'Lista copiada';

  @override
  String get checklistCopyAsText => 'Copiar como texto';

  @override
  String get checklistDelete => 'Excluir lista de verificação?';

  @override
  String get checklistDeleteAction => 'Excluir lista de verificação';

  @override
  String checklistDoneCount(int count) {
    return 'Concluídos: $count';
  }

  @override
  String get checklistExpandTooltip => 'Expandir';

  @override
  String get checklistExportFailed => 'Falha na exportação';

  @override
  String checklistItemApprovedInChat(String date) {
    return 'Aprovado por você no chat · $date';
  }

  @override
  String get checklistItemArchived => 'Item arquivado';

  @override
  String get checklistItemArchiveUndo => 'Desfazer';

  @override
  String get checklistItemDeleteCancel => 'Cancelar';

  @override
  String get checklistItemDeleteConfirm => 'Confirmar';

  @override
  String get checklistItemDeleted => 'Item excluído';

  @override
  String get checklistItemDeleteWarning => 'Esta ação não pode ser desfeita.';

  @override
  String get checklistItemHint => 'O que precisa ser feito?';

  @override
  String get checklistItemsReorder => 'Reordenar itens';

  @override
  String get checklistItemSwipeArchive => 'Arquivar';

  @override
  String get checklistItemSwipeDelete => 'Eliminar';

  @override
  String get checklistItemSwipeRestore => 'Restaurar';

  @override
  String get checklistNothingToExport => 'Nenhum item para exportar';

  @override
  String get checklistRename => 'Renomear';

  @override
  String get checklistRenameTitle => 'Como se chama?';

  @override
  String get checklistShare => 'Compartilhar';

  @override
  String checklistShowAllOpen(int count) {
    return 'Mostrar todos os $count itens abertos';
  }

  @override
  String get checklistsReorder => 'Reordenar listas';

  @override
  String citationSource(String number) {
    return 'Fonte $number';
  }

  @override
  String get clearButton => 'Limpar';

  @override
  String get colorCustomLabel => 'Personalizado';

  @override
  String get colorLabel => 'Cor';

  @override
  String get commandPaletteGoTo => 'Ir para';

  @override
  String get commandPaletteNoResults =>
      'Nenhum comando disponível corresponde à sua pesquisa';

  @override
  String get commandPaletteNothingFound => 'Nada corresponde à tua pesquisa';

  @override
  String get commandPaletteSearchEverythingHint =>
      'Pesquise comandos, tarefas, entradas, projetos, eventos e pessoas';

  @override
  String get commandPaletteSearchHint => 'Comandos de pesquisa…';

  @override
  String get commandPaletteSimilarTitles => 'Títulos semelhantes';

  @override
  String get commandPaletteTitle => 'Paleta de comandos';

  @override
  String get commonError => 'Erro';

  @override
  String get commonLoading => 'Carregando...';

  @override
  String get commonUnknown => 'Desconhecido';

  @override
  String get companionCardCollapse => 'Recolher';

  @override
  String get companionCardCustomize => 'Personalizar';

  @override
  String get companionCardDemo => 'Tamanho de demonstração';

  @override
  String get companionCardDockedLabel =>
      'Acompanhante. Muda o tamanho ou oculta-o nas opções.';

  @override
  String get companionCardExpand => 'Expandir';

  @override
  String get companionCardHide => 'Ocultar';

  @override
  String get companionCardLabel =>
      'Acompanhante. Arrasta para mover; muda o tamanho nas opções.';

  @override
  String get companionCardLarge => 'Grande';

  @override
  String get companionCardOptions => 'Opções do acompanhante';

  @override
  String get companionCardReset => 'Redefinir posição e tamanho';

  @override
  String get companionCardResize => 'Redimensionar';

  @override
  String get companionCardSmall => 'Pequeno';

  @override
  String get companionCardUsualSize => 'Tamanho habitual';

  @override
  String get companionSettingsAdvancedLabel => 'Avançado';

  @override
  String get companionSettingsCharacterAunt => 'Tia';

  @override
  String get companionSettingsCharacterDescription =>
      'Quem te faz companhia. Cada personagem tem as suas roupas; a pele, a cor do cabelo e o atrevimento ficam como os escolheste.';

  @override
  String get companionSettingsCharacterGrandpa => 'Avô';

  @override
  String get companionSettingsCharacterLabel => 'Personagem';

  @override
  String get companionSettingsCharacterLotti => 'Lotti';

  @override
  String get companionSettingsCharacterUncle => 'Tio';

  @override
  String get companionSettingsEyeColourAmber => 'Âmbar';

  @override
  String get companionSettingsEyeColourBlue => 'Azul';

  @override
  String get companionSettingsEyeColourBrown => 'Castanho';

  @override
  String get companionSettingsEyeColourDarkBrown => 'Castanho-escuro';

  @override
  String get companionSettingsEyeColourGreen => 'Verde';

  @override
  String get companionSettingsEyeColourGrey => 'Cinzento';

  @override
  String get companionSettingsEyeColourHazel => 'Avelã';

  @override
  String get companionSettingsEyeColourLabel => 'Cor dos olhos';

  @override
  String get companionSettingsFaceGroup => 'Pele e olhos';

  @override
  String get companionSettingsHairColourAuburn => 'Ruivo';

  @override
  String get companionSettingsHairColourBlack => 'Preto';

  @override
  String get companionSettingsHairColourBlue => 'Azul';

  @override
  String get companionSettingsHairColourBrown => 'Castanho';

  @override
  String get companionSettingsHairColourGrey => 'Grisalho';

  @override
  String get companionSettingsHairColourLabel => 'Cor do cabelo';

  @override
  String get companionSettingsHairColourLavender => 'Lavanda';

  @override
  String get companionSettingsHairColourPink => 'Rosa';

  @override
  String get companionSettingsHairColourSilver => 'Prateado';

  @override
  String get companionSettingsHairColourWhite => 'Branco';

  @override
  String get companionSettingsHairGroup => 'Cabelo';

  @override
  String get companionSettingsHairStyleAfro => 'Afro';

  @override
  String get companionSettingsHairStyleBalding => 'Calvície';

  @override
  String get companionSettingsHairStyleBob => 'Chanel';

  @override
  String get companionSettingsHairStyleBun => 'Coque';

  @override
  String get companionSettingsHairStyleCurls => 'Cachos';

  @override
  String get companionSettingsHairStyleLabel => 'Penteado';

  @override
  String get companionSettingsHairStyleLocs => 'Dreads';

  @override
  String get companionSettingsHairStyleLong => 'Comprido';

  @override
  String get companionSettingsHairStylePonytail => 'Rabo de cavalo';

  @override
  String get companionSettingsHairStyleShort => 'Curto';

  @override
  String get companionSettingsHairStyleWaves => 'Ondulado';

  @override
  String get companionSettingsHearMe => 'Ouve-me';

  @override
  String get companionSettingsOutfitDescription =>
      'Escolhe uma roupa para manter, ou recebe uma nova sempre que abrires a app.';

  @override
  String get companionSettingsOutfitEveryday => 'Dia a dia';

  @override
  String get companionSettingsOutfitFestival => 'Festival';

  @override
  String get companionSettingsOutfitGarden => 'Jardim';

  @override
  String get companionSettingsOutfitJazz => 'Jazz';

  @override
  String get companionSettingsOutfitLabel => 'Roupa';

  @override
  String get companionSettingsOutfitLavender => 'Lavanda';

  @override
  String get companionSettingsOutfitMarket => 'Dia de feira';

  @override
  String get companionSettingsOutfitNight => 'Noite fora';

  @override
  String get companionSettingsOutfitRock => 'Rock';

  @override
  String get companionSettingsOutfitSeaside => 'Praia';

  @override
  String get companionSettingsOutfitSkate => 'Skatepark';

  @override
  String get companionSettingsOutfitSnow => 'Dia de neve';

  @override
  String get companionSettingsOutfitStage => 'Palco';

  @override
  String get companionSettingsOutfitStudio => 'Estúdio';

  @override
  String get companionSettingsOutfitSurprise => 'Surpreende-me';

  @override
  String get companionSettingsOutfitWeekend => 'Fim de semana';

  @override
  String get companionSettingsOutfitWinter => 'Inverno';

  @override
  String get companionSettingsSassCheeky => 'Marotice';

  @override
  String get companionSettingsSassDescription =>
      'Como a tua companhia reage ao que te lê: um incentivo caloroso, uma provocação marota ou atrevimento a sério, com olhos revirados e o olhar por cima dos óculos.';

  @override
  String get companionSettingsSassLabel => 'Atrevimento';

  @override
  String get companionSettingsSassSassy => 'Atrevimento';

  @override
  String get companionSettingsSassWarm => 'Calor';

  @override
  String companionSettingsSkinTone(int number) {
    return 'Tom de pele $number';
  }

  @override
  String get companionSettingsSkinToneLabel => 'Tom de pele';

  @override
  String get companionSettingsSpeakRepliesTitle =>
      'Responder em voz alta a perguntas faladas';

  @override
  String get companionSettingsTabLook => 'Aspeto';

  @override
  String get companionSettingsTabPersonality => 'Personalidade';

  @override
  String get companionSettingsVoiceDescription =>
      'Pergunta algo por voz e a tua companhia responde em voz alta. Uma pergunta escrita recebe sempre uma resposta escrita.';

  @override
  String get companionSettingsVoiceLabel => 'Voz';

  @override
  String get completeHabitFailButton => 'Perdido';

  @override
  String get completeHabitSkipButton => 'Saltar';

  @override
  String get completeHabitSuccessButton => 'Sucesso';

  @override
  String get configFlagDailyOsOnboardingEnabled => 'Visita guiada do Daily OS';

  @override
  String get configFlagDailyOsOnboardingEnabledDescription =>
      'Oriente os usuários iniciantes do Daily OS através de um check-in real que transforma a fala em uma tarefa e um plano diário.';

  @override
  String get configFlagEnableAiStreaming =>
      'Habilite o streaming de IA para ações de tarefas';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Transmita respostas de IA para ações relacionadas a tarefas. Desligue para armazenar respostas em buffer e manter a IU mais suave.';

  @override
  String get configFlagEnableAiSummaryTts => 'Leitura em voz alta';

  @override
  String get configFlagEnableAiSummaryTtsDescription =>
      'Mostra os botões de altifalante nos resumos, nas respostas do chat e nos cartões do teu coach, e deixa o teu coach falar. Desligado, a app não tem voz.';

  @override
  String get configFlagEnableCompanion => 'Acompanhante';

  @override
  String get configFlagEnableCompanionDescription =>
      'Mostra ao lado do resumo de IA uma personagem que o lê em voz alta, com a boca no ritmo da voz. Precisa de «Leitura em voz alta».';

  @override
  String get configFlagEnableDailyOs => 'Ativar DailyOS';

  @override
  String get configFlagEnableDailyOsDescription =>
      'Mostrar o DailyOS na navegação principal.';

  @override
  String get configFlagEnableDashboardsPage => 'Ativar página Painéis';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Mostre a página Painéis na navegação principal. Visualize seus dados e insights em painéis personalizáveis.';

  @override
  String get configFlagEnableEvents => 'Habilitar eventos';

  @override
  String get configFlagEnableEventsDescription =>
      'Mostre o recurso Eventos para criar, rastrear e gerenciar eventos em seu diário.';

  @override
  String get configFlagEnableForkHealing => 'Cura do garfo do agente';

  @override
  String get configFlagEnableForkHealingDescription =>
      'Cure históricos de agentes divergentes do uso de vários dispositivos, mesclando-os no próximo despertar.';

  @override
  String get configFlagEnableFrontAgent => 'Chat com o teu acompanhante';

  @override
  String get configFlagEnableFrontAgentDescription =>
      'Um só lugar para perguntar o que for: o teu acompanhante encontra o agente de tarefa, objetivo, projeto ou pessoa que sabe e traz a sua resposta. Experimental.';

  @override
  String get configFlagEnableHabitsPage => 'Habilitar página de hábitos';

  @override
  String get configFlagEnableHabitsPageDescription =>
      'Mostre a página Hábitos na navegação principal. Acompanhe e gerencie seus hábitos diários aqui.';

  @override
  String get configFlagEnableHomeWidgets => 'Widgets do ecrã principal';

  @override
  String get configFlagEnableHomeWidgetsDescription =>
      'Mostra botões de captura, as tarefas para hoje e os hábitos de hoje em widgets no ecrã principal do iPhone e do iPad.';

  @override
  String get configFlagEnableLogging => 'Habilitar registro';

  @override
  String get configFlagEnableLoggingDescription =>
      'Habilite o registro detalhado para fins de depuração. Isso pode afetar o desempenho.';

  @override
  String get configFlagEnableMatrix => 'Ativar sincronização Matrix';

  @override
  String get configFlagEnableMatrixDescription =>
      'Habilite a integração do Matrix para sincronizar suas entradas entre dispositivos e com outros usuários do Matrix.';

  @override
  String get configFlagEnableNotificationsDescription =>
      'Receba notificações de lembretes, atualizações e eventos importantes.';

  @override
  String get configFlagEnableProjects => 'Habilitar projetos';

  @override
  String get configFlagEnableProjectsDescription =>
      'Mostre recursos de gerenciamento de projetos para organizar tarefas em projetos.';

  @override
  String get configFlagEnableQueryChat => 'Chat de tarefas';

  @override
  String get configFlagEnableQueryChatDescription =>
      'Mostra chats de tarefas, projetos e categorias.';

  @override
  String get configFlagEnableRelationships => 'Ativar a página Pessoas';

  @override
  String get configFlagEnableRelationshipsDescription =>
      'Mostra a aba Pessoas para cuidar dos seus relacionamentos pessoais.';

  @override
  String get configFlagEnableSessionRatings =>
      'Habilitar classificações de sessão';

  @override
  String get configFlagEnableSessionRatingsDescription =>
      'Solicita uma classificação rápida da sessão quando você interrompe um cronômetro.';

  @override
  String get configFlagEnableTaskDocuments => 'Documentos de tarefas';

  @override
  String get configFlagEnableTaskDocumentsDescription =>
      'As tarefas podem conter documentos Markdown; o agente da tarefa e o chat da tarefa escrevem-nos e reveem-nos quando pedes. Experimental.';

  @override
  String get configFlagEnableTimeTunnel => 'Túnel do tempo';

  @override
  String get configFlagEnableTimeTunnelDescription =>
      'Recua pelo teu último ano: projetos, viagens e pessoas passam como correntes de luz. Tem o seu próprio lugar na navegação.';

  @override
  String get configFlagEnableTooltip => 'Ativar dicas de ferramentas';

  @override
  String get configFlagEnableTooltipDescription =>
      'Mostre dicas úteis em todo o aplicativo para guiá-lo pelos recursos.';

  @override
  String get configFlagEnableUnifiedGoals =>
      'Ativar a página unificada de Objetivos';

  @override
  String get configFlagEnableUnifiedGoalsDescription =>
      'Mostra a página unificada de Objetivos na navegação principal — objetivos com os seus hábitos, uma única superfície para ambos.';

  @override
  String get configFlagEnableVoiceNoteInbox => 'Notas de voz no sino';

  @override
  String get configFlagEnableVoiceNoteInboxDescription =>
      'Lista as notas de voz sem tarefa por baixo das tuas notificações, para as transformares numa tarefa ou as dispensares.';

  @override
  String get configFlagEnableWhatsNew => 'Mostrar o que há de novo';

  @override
  String get configFlagEnableWhatsNewDescription =>
      'Destaque novos recursos e alterações na árvore Configurações.';

  @override
  String get configFlagEnableYearInSpaceDescription =>
      'Voa pelo teu último ano em 3D, com o teu acompanhante: um anel por cada mês e as tuas memórias em placas de vidro. Abre a partir das configurações.';

  @override
  String get configFlagHomeWidgetTitles => 'Títulos de tarefas nos widgets';

  @override
  String get configFlagHomeWidgetTitlesDescription =>
      'Mostra os títulos das tuas tarefas para hoje nos widgets do ecrã principal, onde quem vir o teu telemóvel os pode ler.';

  @override
  String get configFlagPrivate => 'Mostrar entradas privadas?';

  @override
  String get configFlagPrivateDescription =>
      'Habilite isto para tornar suas entradas privadas por padrão. As entradas privadas são visíveis apenas para você.';

  @override
  String get configFlagRecordLocation => 'Local de registro';

  @override
  String get configFlagRecordLocationDescription =>
      'Registre automaticamente sua localização com novas entradas. Isso ajuda na organização e pesquisa baseada em localização.';

  @override
  String get configFlagResendAttachments => 'Reenviar anexos';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Ative esta opção para reenviar automaticamente uploads de anexos com falha quando a conexão for restaurada.';

  @override
  String get conflictAddToText => 'Adicionar ao teu texto';

  @override
  String get conflictApplyFailedTitle => 'Não foi possível aplicar a resolução';

  @override
  String conflictBannerAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias atrás',
      one: '1 dia atrás',
    );
    return '$_temp0';
  }

  @override
  String conflictBannerAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h atrás',
      one: '1 h atrás',
    );
    return '$_temp0';
  }

  @override
  String get conflictBannerAgoJustNow => 'agora mesmo';

  @override
  String conflictBannerAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos atrás',
      one: '1 minuto atrás',
    );
    return '$_temp0';
  }

  @override
  String conflictChangedWhileDeciding(String changes) {
    return 'Mudou enquanto você decidia: $changes. Confira mais uma vez.';
  }

  @override
  String get conflictCombineStartFrom => 'Começar de';

  @override
  String conflictDeletedName(String name) {
    return 'Excluído: $name';
  }

  @override
  String get conflictDeleteEverywhere => 'Excluir em todos os dispositivos';

  @override
  String get conflictDetailEntryNotFoundTitle => 'Entrada não encontrada';

  @override
  String get conflictDetailLoadErrorTitle =>
      'Não foi possível carregar o conflito';

  @override
  String get conflictDetailNotFoundTitle => 'Conflito não encontrado';

  @override
  String conflictDetailsFollow(String differences) {
    return '$differences. Seguem a versão da qual você parte.';
  }

  @override
  String conflictDetailsSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outros detalhes são iguais nos dois.',
      one: '1 outro detalhe é igual nos dois.',
    );
    return '$_temp0';
  }

  @override
  String conflictDetailsSameAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count outros detalhes são iguais em todos.',
      one: '1 outro detalhe é igual em todos.',
    );
    return '$_temp0';
  }

  @override
  String get conflictDeviceOther => 'Outro dispositivo';

  @override
  String get conflictDeviceThisComputer => 'Este computador';

  @override
  String get conflictDeviceThisMac => 'Este Mac';

  @override
  String get conflictDeviceThisPhone => 'Este telefone';

  @override
  String conflictDifferencesUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Falta ver $count diferenças',
      one: 'Falta ver 1 diferença',
    );
    return '$_temp0';
  }

  @override
  String get conflictEditedByYou => 'Editado por ti';

  @override
  String get conflictEditText => 'Editar texto';

  @override
  String get conflictEntryChangedTitle =>
      'A entrada mudou entretanto — verifica a diferença novamente';

  @override
  String get conflictFieldArchived => 'Arquivado';

  @override
  String get conflictFieldBody => 'Corpo';

  @override
  String get conflictFieldCadence => 'Com que frequência falar';

  @override
  String get conflictFieldCategory => 'Categoria';

  @override
  String get conflictFieldChecked => 'Feito';

  @override
  String get conflictFieldCover => 'Imagem de capa';

  @override
  String get conflictFieldDayPlan => 'Plano do dia';

  @override
  String get conflictFieldDescription => 'Descrição';

  @override
  String get conflictFieldDueDate => 'Data de vencimento';

  @override
  String get conflictFieldDuration => 'Duração';

  @override
  String get conflictFieldEnd => 'Fim';

  @override
  String get conflictFieldEstimate => 'Estimativa';

  @override
  String get conflictFieldFlag => 'Bandeira';

  @override
  String get conflictFieldImportant => 'Importante';

  @override
  String get conflictFieldIntensity => 'Intensidade sentida';

  @override
  String get conflictFieldInteraction => 'Tipo de contacto';

  @override
  String get conflictFieldMemory => 'Memória';

  @override
  String get conflictFieldNovelty => 'Novidade';

  @override
  String get conflictFieldOther => 'Outros detalhes';

  @override
  String get conflictFieldOutcome => 'Resultado';

  @override
  String get conflictFieldPlace => 'Local';

  @override
  String get conflictFieldPriority => 'Prioridade';

  @override
  String get conflictFieldPrivate => 'Privado';

  @override
  String get conflictFieldRatingAnswers => 'Respostas';

  @override
  String get conflictFieldStarred => 'Com estrela';

  @override
  String get conflictFieldStars => 'Estrelas';

  @override
  String get conflictFieldStart => 'Começar';

  @override
  String get conflictFieldStatus => 'Estado';

  @override
  String get conflictFieldTitle => 'Título';

  @override
  String get conflictFieldTranscripts => 'Transcrições';

  @override
  String get conflictFieldValue => 'Valor';

  @override
  String get conflictFlagFollowUp => 'Acompanhamento necessário';

  @override
  String get conflictFlagImport => 'Importado';

  @override
  String get conflictFlagNone => 'Nenhum';

  @override
  String get conflictFormattingDiffers => 'A formatação é diferente';

  @override
  String get conflictGoalFollowsCoach =>
      'O coach do objetivo decide qual delas fica. Para mudar o objetivo, abre-o.';

  @override
  String get conflictKeepEntry => 'Manter entrada';

  @override
  String get conflictKeepTask => 'Manter tarefa';

  @override
  String get conflictLabelUnavailable => 'Etiqueta indisponível';

  @override
  String get conflictLeadBothDeleted =>
      'Excluído em todos os dispositivos que mudaram a entrada: não há nada a decidir.';

  @override
  String conflictLeadDeletion(String edited, String deleted) {
    return 'Editado: $edited. Excluído: $deleted. É isto que você manteria.';
  }

  @override
  String conflictLeadParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Editado em $count dispositivos. Você começa com a versão mais recente e aproveita partes das outras.',
      two: 'Editado em dois dispositivos. Você começa com a versão mais recente e aproveita partes da outra.',
    );
    return '$_temp0';
  }

  @override
  String get conflictLeadResolved =>
      'Já resolvido. Esta é a entrada como está agora neste dispositivo, só para leitura.';

  @override
  String get conflictLeadResolvedDeleted =>
      'Já resolvido. A entrada foi excluída.';

  @override
  String get conflictLeadSame =>
      'As versões dizem o mesmo: não há nada a decidir.';

  @override
  String get conflictLeadTypes =>
      'As versões são tipos de entrada diferentes. Escolha qual manter.';

  @override
  String conflictListConflictFrom(String time) {
    return 'Conflito: $time';
  }

  @override
  String conflictListFieldsDiffer(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diferenças: $fields',
      one: 'Diferença: $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsDifferToo(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Outras diferenças: $fields',
      one: 'Outra diferença: $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsJoin(String fields, String last) {
    return '$fields e $last';
  }

  @override
  String get conflictListKept =>
      'Todas as versões são mantidas até você decidir.';

  @override
  String get conflictListPrivateEntry => 'Entrada privada';

  @override
  String get conflictListsJoined =>
      'As listas são diferentes. O conteúdo de cada uma é mantido.';

  @override
  String get conflictListTextMissing => 'Sem este texto';

  @override
  String get conflictListVersionsAgree => 'Todas as versões dizem o mesmo';

  @override
  String get conflictNext => 'Próximo conflito';

  @override
  String get conflictNothingRemoved => 'Nada é removido até você escolher.';

  @override
  String conflictNotificationBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas foram editadas em dois dispositivos',
      one: '1 entrada foi editada em dois dispositivos',
    );
    return '$_temp0';
  }

  @override
  String get conflictNotificationTitle =>
      'A sincronização precisa da tua análise';

  @override
  String get conflictPageTitle => 'Conflito de sincronização';

  @override
  String get conflictPartAllTexts => 'todos os textos';

  @override
  String get conflictPartBothTexts => 'os dois textos';

  @override
  String get conflictPartEditedByYou => '1 editada por ti';

  @override
  String conflictPartsAllFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'deste telefone',
        'thisDevice': 'deste dispositivo',
        'thisMac': 'deste Mac',
        'thisComputer': 'deste computador',
        'unknown': 'de outro dispositivo',
        'other': 'de $name',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'deste telefone',
        'thisDevice': 'deste dispositivo',
        'thisMac': 'deste Mac',
        'thisComputer': 'deste computador',
        'unknown': 'de outro dispositivo',
        'other': 'de $name',
      },
    );
    String _temp2 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'Deste telefone',
        'thisDevice': 'Deste dispositivo',
        'thisMac': 'Deste Mac',
        'thisComputer': 'Deste computador',
        'unknown': 'De outro dispositivo',
        'other': 'De $name',
      },
    );
    String _temp3 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Todas as $count partes $_temp0',
      two: 'As duas partes $_temp1',
      one: '$_temp2',
    );
    return '$_temp3';
  }

  @override
  String conflictPartsFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'deste telefone',
        'thisDevice': 'deste dispositivo',
        'thisMac': 'deste Mac',
        'thisComputer': 'deste computador',
        'unknown': 'de outro dispositivo',
        'other': 'de $name',
      },
    );
    return '$count $_temp0';
  }

  @override
  String get conflictPassage => 'esta passagem';

  @override
  String get conflictPassageAdd => 'Adicionar';

  @override
  String conflictPassageHereOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'neste telefone',
        'thisDevice': 'neste dispositivo',
        'thisMac': 'neste Mac',
        'thisComputer': 'neste computador',
        'unknown': 'em outro dispositivo',
        'other': 'em $name',
      },
    );
    return 'Neste lugar $_temp0';
  }

  @override
  String get conflictPassageLeaveOut => 'Deixar de fora';

  @override
  String conflictPassageOnlyOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'neste telefone',
        'thisDevice': 'neste dispositivo',
        'thisMac': 'neste Mac',
        'thisComputer': 'neste computador',
        'unknown': 'em outro dispositivo',
        'other': 'em $name',
      },
    );
    return 'Só $_temp0';
  }

  @override
  String conflictPosition(int position, int total) {
    return '$position de $total';
  }

  @override
  String conflictSavedName(String name) {
    return 'Salvo: $name';
  }

  @override
  String get conflictSaveEntry => 'Salvar entrada';

  @override
  String get conflictSaveTask => 'Salvar tarefa';

  @override
  String get conflictsDoneDescription =>
      'O que você manteve vai para seus outros dispositivos na próxima sincronização.';

  @override
  String get conflictsDoneTitle => 'Nenhum conflito restante';

  @override
  String get conflictsEmptyDescription =>
      'Tudo está sincronizado agora. Os itens resolvidos permanecem disponíveis no outro filtro.';

  @override
  String get conflictsEmptyTitle => 'Nenhum conflito detectado';

  @override
  String get conflictSettle => 'Encerrar conflito';

  @override
  String get conflictShowNextDifference => 'Mostrar a próxima diferença';

  @override
  String get conflictsResolved => 'Resolvido';

  @override
  String get conflictsUnresolved => 'Não resolvido';

  @override
  String conflictSwapSemantics(String field, String value, String device) {
    return 'Usar $field: $value, $device';
  }

  @override
  String get conflictUseAllTexts => 'Usar todos os textos';

  @override
  String get conflictUseBothTexts => 'Usar os dois textos';

  @override
  String get conflictUseOneText => 'Usar um só texto';

  @override
  String get conflictValueAbsent => 'Não definido';

  @override
  String get conflictValueNo => 'Não';

  @override
  String get conflictValueNoCategory => 'Sem categoria';

  @override
  String get conflictValueNoFlag => 'Sem marcação';

  @override
  String get conflictValueNoLabels => 'Sem etiquetas';

  @override
  String get conflictValueNotArchived => 'Não arquivado';

  @override
  String get conflictValueNotChecked => 'Por fazer';

  @override
  String get conflictValueNotImportant => 'Não marcado como importante';

  @override
  String get conflictValueNotPrivate => 'Não privado';

  @override
  String get conflictValueNotStarred => 'Sem estrela';

  @override
  String conflictValueStars(String stars) {
    return '$stars de 5 estrelas';
  }

  @override
  String get conflictValueYes => 'Sim';

  @override
  String conflictVersionArrived(String devices) {
    return 'Enquanto você decidia, chegou outra versão, de: $devices. Confira as diferenças mais uma vez.';
  }

  @override
  String get conflictVersionDeleted => 'Excluído';

  @override
  String get conflictVersionEdited => 'Editado';

  @override
  String get contactChannelLabelLabel => 'Rótulo (opcional)';

  @override
  String get contactChannelTypeEmail => 'E-mail';

  @override
  String get contactChannelTypeMessaging => 'Mensagens';

  @override
  String get contactChannelTypeMobile => 'Celular';

  @override
  String get contactChannelTypePhone => 'Telefone';

  @override
  String get contactChannelValueLabel => 'Número ou endereço';

  @override
  String get contactUsDiscordLabel => 'Discord';

  @override
  String get contactUsEmailSubject => 'Comentários sobre o Lotti';

  @override
  String get contactUsGithubLabel => 'GitHub';

  @override
  String get contactUsLabel => 'Contacta-nos';

  @override
  String get copyAsMarkdown => 'Copiar como Markdown';

  @override
  String get copyAsText => 'Copiar como texto';

  @override
  String get correctionExampleCancel => 'Cancelar';

  @override
  String correctionExamplePending(int seconds) {
    return 'Salvando a correção em ${seconds}s...';
  }

  @override
  String get correctionExamplesEmpty =>
      'Nenhuma correção capturada ainda. Edite um item da lista de verificação para adicionar seu primeiro exemplo.';

  @override
  String get correctionExamplesSectionDescription =>
      'Quando você corrige manualmente os itens da lista de verificação, essas correções são salvas aqui e usadas para melhorar as sugestões de IA.';

  @override
  String get correctionExamplesSectionTitle =>
      'Exemplos de correção de lista de verificação';

  @override
  String correctionExamplesWarning(int count, int max) {
    return 'Você tem $count correções. Somente o $max mais recente será usado nos prompts de IA. Considere excluir exemplos antigos ou redundantes.';
  }

  @override
  String get coverArtChipActive => 'Capa';

  @override
  String get coverArtChipSet => 'Definir capa';

  @override
  String get coverArtGenerationComplete => 'Arte da capa pronta!';

  @override
  String get coverArtGenerationDismissHint =>
      'Você pode fechar isto – a geração continua em segundo plano';

  @override
  String get coverArtPasteFailed => 'Não foi possível colar a capa';

  @override
  String get coverArtPasteFromClipboard => 'Colar como capa';

  @override
  String get coverArtPasteFromClipboardHint =>
      'Usa a imagem da sua área de transferência como capa desta tarefa.';

  @override
  String get createButton => 'Criar';

  @override
  String get createCategoryTitle => 'Criar categoria';

  @override
  String get createEntryLabel => 'Criar nova entrada';

  @override
  String get createEntryTitle => 'Adicionar';

  @override
  String get createEntryTriggerHintFull =>
      'Adicionar uma nota, uma lista, uma nota de voz, uma imagem e mais';

  @override
  String get customColor => 'Cor personalizada';

  @override
  String get dailyOsBriefingEmpty =>
      'Ainda não há nada com prazo, planeado ou registado para este dia.';

  @override
  String dailyOsBriefingFailed(String reason) {
    return 'Não foi possível escrever o resumo: $reason';
  }

  @override
  String get dailyOsBriefingIntro =>
      'Como está o dia e o que falta, escrito quando pedes.';

  @override
  String get dailyOsBriefingNoModel =>
      'Configura um modelo para o Daily OS escrever o resumo.';

  @override
  String get dailyOsBriefingOpen => 'Resumo';

  @override
  String dailyOsBriefingOutdated(String time) {
    return 'Escrito: $time. O dia avançou.';
  }

  @override
  String get dailyOsBriefingReadAloud => 'Ler o resumo em voz alta';

  @override
  String get dailyOsBriefingTimeLabel => 'Tempo';

  @override
  String get dailyOsBriefingUnreadable =>
      'A resposta do modelo não trazia nenhum resumo. Tenta de novo.';

  @override
  String get dailyOsBriefingWriting => 'Escrevendo o resumo';

  @override
  String get dailyOsDayPlan => 'Plano do dia';

  @override
  String get dailyOsDayViewPanelHide => 'Ocultar a vista do dia';

  @override
  String get dailyOsDayViewPanelShow => 'Mostrar a vista do dia';

  @override
  String get dailyOsEveningPlanBannerStart => 'Planeia amanhã, 3 minutos';

  @override
  String get dailyOsEveningPlanBannerStartCta => 'Planear agora';

  @override
  String get dailyOsEveningPlanGoalStatement =>
      'Todas as noites, o dia seguinte recebe um plano: uma tarefa obrigatória e mais algumas.';

  @override
  String get dailyOsEveningPlanGoalTitle => 'O dia de amanhã está planeado';

  @override
  String get dailyOsEveningPlanSettingsDescription =>
      'Uma conversa curta que planeia o dia seguinte: uma tarefa obrigatória, mais algumas e um primeiro passo.';

  @override
  String get dailyOsEveningPlanSettingsEnable => 'Propor todas as noites';

  @override
  String get dailyOsEveningPlanSettingsEnableDescription =>
      'Adiciona um objetivo que fica cumprido em cada dia em que guardas um plano.';

  @override
  String get dailyOsEveningPlanSettingsFollow =>
      'Propor logo que este objetivo esteja cumprido no dia';

  @override
  String get dailyOsEveningPlanSettingsReminder => 'Propor o mais tardar às';

  @override
  String get dailyOsEveningPlanStartNow => 'Planear amanhã';

  @override
  String get dailyOsEveningPlanTitle => 'Plano da noite';

  @override
  String get dailyOsNextActivityActionFailed =>
      'Essa ação não terminou. A tua gravação continua segura – tenta novamente.';

  @override
  String get dailyOsNextActivityDaySummary => 'Resumo do dia';

  @override
  String get dailyOsNextActivityDeleteDialogBody =>
      'O áudio e a respetiva transcrição pendente são removidos deste dia.';

  @override
  String get dailyOsNextActivityDeleteDialogTitle => 'Eliminar esta gravação?';

  @override
  String get dailyOsNextActivityDeleteRecording => 'Eliminar';

  @override
  String get dailyOsNextActivityEmpty => 'Ainda sem gravações nem check-ins.';

  @override
  String get dailyOsNextActivityHandled => 'Tratado';

  @override
  String dailyOsNextActivityHandledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tratados',
      one: '$count tratado',
      zero: '$count tratados',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextActivityLoadFailed =>
      'A tua atividade guardada continua neste dispositivo, mas não foi possível carregá-la agora.';

  @override
  String get dailyOsNextActivityMissingAudio =>
      'Esta entrada foi mantida, mas o ficheiro de áudio não está disponível neste dispositivo. Restaura o ficheiro e tenta novamente.';

  @override
  String get dailyOsNextActivityNeedsAttention => 'Precisa de atenção';

  @override
  String get dailyOsNextActivityNeedsYou => 'Espera por ti';

  @override
  String get dailyOsNextActivityOpenSetup =>
      'Abrir a configuração da transcrição';

  @override
  String get dailyOsNextActivityPlanAvailable =>
      'O teu plano do dia está disponível.';

  @override
  String get dailyOsNextActivityPlanCreated => 'Plano criado';

  @override
  String get dailyOsNextActivityReady => 'Pronto a usar';

  @override
  String get dailyOsNextActivityRetry => 'Repetir a transcrição';

  @override
  String get dailyOsNextActivityRetryLoad => 'Tentar carregar novamente';

  @override
  String get dailyOsNextActivitySaved => 'Guardado localmente';

  @override
  String get dailyOsNextActivitySetupRequired =>
      'A tua gravação está segura. Configura um modelo de transcrição de áudio e tenta novamente.';

  @override
  String get dailyOsNextActivitySubmitted => 'Adicionado ao dia';

  @override
  String get dailyOsNextActivityTranscribing => 'A transcrever';

  @override
  String get dailyOsNextActivityTranscriptPending =>
      'A tua gravação está guardada. A transcrição ainda está pendente.';

  @override
  String get dailyOsNextActivityUseToPlan => 'Usar para criar o plano';

  @override
  String get dailyOsNextActivityUseToRefine => 'Usar para refinar';

  @override
  String get dailyOsNextActivityVoiceNote => 'Nota de voz';

  @override
  String dailyOsNextActivityWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendentes',
      one: '$count pendente',
      zero: '$count pendentes',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextActivityWaitingForNetwork => 'A aguardar ligação';

  @override
  String dailyOsNextAgendaBudgetLeft(String duration) {
    return '$duration disponível no orçamento';
  }

  @override
  String dailyOsNextAgendaBudgetOver(String duration) {
    return '$duration acima do orçamento';
  }

  @override
  String get dailyOsNextAgendaBudgetUsed => 'orçamento esgotado';

  @override
  String dailyOsNextAgendaCapacityOf(String capacity) {
    return 'de $capacity';
  }

  @override
  String dailyOsNextAgendaDoneOf(int done, int total) {
    return '$done de $total feitas';
  }

  @override
  String dailyOsNextAgendaDoneRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens concluídos',
      one: '1 item concluído',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaDue => 'Vence';

  @override
  String get dailyOsNextAgendaDueNotPlanned => 'Vence e não planeado';

  @override
  String get dailyOsNextAgendaFocus => 'Prioridade';

  @override
  String get dailyOsNextAgendaFocusClear => 'Remover a prioridade';

  @override
  String get dailyOsNextAgendaFocusDone => 'Feito';

  @override
  String get dailyOsNextAgendaFocusPick => 'Escolhe a prioridade do dia';

  @override
  String dailyOsNextAgendaGoalLeft(String amount, int days, String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$amount por fazer hoje',
        'week': '$amount por fazer esta semana',
        'month': '$amount por fazer este mês',
        'other': '$amount por fazer · últimos $days dias',
      },
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextAgendaGoalReached(int days, String period, String reading) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$reading hoje',
        'week': '$reading esta semana',
        'month': '$reading este mês',
        'other': '$reading em $days dias',
      },
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaHideDone => 'Ocultar itens concluídos';

  @override
  String dailyOsNextAgendaLeftOf(int left, int total) {
    return '$left de $total por fazer';
  }

  @override
  String get dailyOsNextAgendaNoPlanTitle =>
      'Ainda não há plano para este dia.';

  @override
  String get dailyOsNextAgendaNow => 'Agora';

  @override
  String get dailyOsNextAgendaPlanDone => 'Plano concluído';

  @override
  String get dailyOsNextAgendaShowAll => 'Tudo';

  @override
  String get dailyOsNextAgendaShowDone => 'Mostrar itens concluídos';

  @override
  String get dailyOsNextAgendaShowLeft => 'O que falta';

  @override
  String dailyOsNextAgendaSoFar(String duration) {
    return '$duration até agora';
  }

  @override
  String dailyOsNextAgendaSpent(String duration) {
    return '$duration gasto';
  }

  @override
  String get dailyOsNextAgendaStateDone => 'Concluído';

  @override
  String get dailyOsNextAgendaStateInProgress => 'Em andamento';

  @override
  String get dailyOsNextAgendaStateOpen => 'Abrir';

  @override
  String get dailyOsNextAgendaStateOverdue => 'Atrasado';

  @override
  String get dailyOsNextAgendaStateUntouched => 'Nenhum tempo registado';

  @override
  String dailyOsNextAgendaTimeInAll(String duration) {
    return '$duration no total';
  }

  @override
  String get dailyOsNextAgendaTimeNoTask => 'Sem tarefa';

  @override
  String get dailyOsNextAgendaTimeSpent => 'Tempo gasto';

  @override
  String get dailyOsNextAgendaTimeSpentToday => 'Tempo gasto hoje';

  @override
  String get dailyOsNextBlockCreateEvent => 'Criar um evento';

  @override
  String get dailyOsNextBlockCreateTask => 'Criar uma tarefa';

  @override
  String get dailyOsNextBlockEditCategoryLabel => 'Categoria';

  @override
  String get dailyOsNextBlockEditFailed =>
      'Não foi possível atualizar o bloco. Tente novamente.';

  @override
  String get dailyOsNextBlockEditNameLabel => 'Título';

  @override
  String get dailyOsNextBlockEditOpenEvent => 'Abrir evento';

  @override
  String get dailyOsNextBlockEditOpenTask => 'Abrir tarefa';

  @override
  String get dailyOsNextBlockEditSave => 'Salvar alterações';

  @override
  String get dailyOsNextBlockEditSaved => 'Cronograma atualizado.';

  @override
  String get dailyOsNextBlockEditTimeLabel => 'Início e fim';

  @override
  String get dailyOsNextBlockEditTitle => 'Editar bloco';

  @override
  String get dailyOsNextBlockEditTooltip => 'Editar bloco';

  @override
  String get dailyOsNextBlockEditWhyLabel => 'Porquê a esta hora';

  @override
  String get dailyOsNextBlockEventCreated => 'Evento criado.';

  @override
  String get dailyOsNextBlockEventCreatedNotLinked =>
      'Evento criado, mas não associado a este bloco.';

  @override
  String get dailyOsNextBlockEventLinked => 'Associado ao evento.';

  @override
  String get dailyOsNextBlockEventUnlinked => 'Desassociado do evento.';

  @override
  String get dailyOsNextBlockLinked => 'Associado à tarefa.';

  @override
  String get dailyOsNextBlockLinkEvent => 'Associar a um evento';

  @override
  String get dailyOsNextBlockLinkTask => 'Associar a uma tarefa';

  @override
  String get dailyOsNextBlockMoveTooltip => 'Mover bloco';

  @override
  String get dailyOsNextBlockRemove => 'Remover do plano';

  @override
  String get dailyOsNextBlockRemoved => 'Removido do plano.';

  @override
  String get dailyOsNextBlockResizeEndTooltip => 'Ajustar final';

  @override
  String get dailyOsNextBlockResizeStartTooltip => 'Ajustar início';

  @override
  String get dailyOsNextBlockTaskCreated => 'Tarefa criada.';

  @override
  String get dailyOsNextBlockTaskCreatedNotLinked =>
      'Tarefa criada, mas não associada a este bloco.';

  @override
  String get dailyOsNextBlockUnlinked => 'Desassociado da tarefa.';

  @override
  String get dailyOsNextBlockUnlinkEvent => 'Desassociar evento';

  @override
  String get dailyOsNextBlockUnlinkTask => 'Desassociar tarefa';

  @override
  String dailyOsNextBriefingBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tens $count blocos planeados.',
      one: 'Tens um bloco planeado.',
      zero: 'Ainda não há nada planeado.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingCapacityLabel(String breakdown) {
    return 'Tempo planeado por categoria: $breakdown';
  }

  @override
  String dailyOsNextBriefingDoneCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concluídas',
      one: '$count concluída',
      zero: '$count concluídas',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingDueTasks(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total tarefas que vencem feitas.',
      one: '$done de 1 tarefa que vence feita.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingFocus(String title) {
    return 'Prioridade: $title.';
  }

  @override
  String dailyOsNextBriefingFocusDone(String title) {
    return 'Prioridade feita: $title.';
  }

  @override
  String dailyOsNextBriefingFree(String duration) {
    return 'Ainda tens $duration por planear.';
  }

  @override
  String dailyOsNextBriefingFreeCaption(String duration) {
    return '$duration livre';
  }

  @override
  String get dailyOsNextBriefingFullyBooked => 'O teu dia está cheio.';

  @override
  String dailyOsNextBriefingGoals(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total metas cumpridas.',
      one: '$done de 1 meta cumprida.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '1 hora',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHoursAndMinutes(String hours, String minutes) {
    return '$hours e $minutes';
  }

  @override
  String dailyOsNextBriefingLongest(String title, String duration) {
    return 'O mais longo é $title, com $duration.';
  }

  @override
  String dailyOsNextBriefingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingMoreCategories(int count) {
    return '+$count mais';
  }

  @override
  String dailyOsNextBriefingNext(String time, String title) {
    return 'A seguir, às $time: $title.';
  }

  @override
  String dailyOsNextBriefingNextFocus(String time) {
    return 'A seguir, às $time: a tua prioridade.';
  }

  @override
  String get dailyOsNextBriefingNoPlan =>
      'Ainda não há um plano para este dia. Um check‑in rápido cria um.';

  @override
  String get dailyOsNextBriefingNothingLeft =>
      'Não há mais nada planeado para hoje.';

  @override
  String dailyOsNextBriefingOverCaption(String duration) {
    return '$duration a mais';
  }

  @override
  String dailyOsNextBriefingPlannedCaption(String duration) {
    return '$duration planeado';
  }

  @override
  String get dailyOsNextBriefingPlayTooltip => 'Ouvir o teu dia';

  @override
  String get dailyOsNextBriefingStopTooltip => 'Parar o resumo';

  @override
  String dailyOsNextBriefingTrackedCaption(String duration) {
    return '$duration registado';
  }

  @override
  String get dailyOsNextCaptureRecordingSavedStatus => 'Gravação guardada';

  @override
  String get dailyOsNextCapturesPanelTitle => 'Capturas';

  @override
  String get dailyOsNextCategoryFilterAll => 'Todas as categorias';

  @override
  String get dailyOsNextDayAgentStatusAttention => 'Precisa de atenção';

  @override
  String get dailyOsNextDayAgentStatusDayClosed => 'Dia encerrado';

  @override
  String get dailyOsNextDayAgentStatusWorking => 'A planear…';

  @override
  String dailyOsNextDayAgentTokensToday(int tokens) {
    return '$tokens tokens gastos a planear este dia';
  }

  @override
  String get dailyOsNextDayBack => 'Voltar';

  @override
  String get dailyOsNextDayDeleteDialogBody =>
      'Os blocos elaborados para este dia serão removidos. As capturas e suas gravações de áudio permanecem em seu diário.';

  @override
  String get dailyOsNextDayDeleteDialogCancel => 'Cancelar';

  @override
  String get dailyOsNextDayDeleteDialogConfirm => 'Excluir';

  @override
  String get dailyOsNextDayDeleteDialogTitle => 'Excluir este plano?';

  @override
  String get dailyOsNextDayMenuDeletePlan => 'Excluir plano';

  @override
  String get dailyOsNextDayMenuSettings => 'Definições do Daily OS';

  @override
  String get dailyOsNextDayMoreTooltip => 'Mais';

  @override
  String dailyOsNextDayOverline(String lead, String detail) {
    return '$lead · $detail';
  }

  @override
  String get dailyOsNextDayRelationToday => 'Hoje';

  @override
  String get dailyOsNextDayRelationTomorrow => 'Amanhã';

  @override
  String get dailyOsNextDayRelationYesterday => 'Ontem';

  @override
  String get dailyOsNextDayTitle => 'O teu dia';

  @override
  String get dailyOsNextDayWhyChipLabel => 'Por quê';

  @override
  String get dailyOsNextDraftingRetry => 'Tente novamente';

  @override
  String get dailyOsNextEditTitleHint => 'Editar título';

  @override
  String get dailyOsNextGenericError =>
      'Algo deu errado. Tente novamente em alguns instantes.';

  @override
  String dailyOsNextKnowledgeNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coisas que notei — revê',
      one: '1 coisa que notei — revê',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapAfternoon => 'Tarde';

  @override
  String get dailyOsNextMapEarlier => 'Entrada anterior';

  @override
  String get dailyOsNextMapEmpty => 'Nada foi registado neste dia.';

  @override
  String get dailyOsNextMapEvening => 'Noite';

  @override
  String get dailyOsNextMapHours => 'Horas do dia';

  @override
  String get dailyOsNextMapLater => 'Entrada seguinte';

  @override
  String get dailyOsNextMapMorning => 'Manhã';

  @override
  String get dailyOsNextMapNoPosition => 'Nenhuma localização guardada';

  @override
  String dailyOsNextMapNoPositionBetween(String before, String after) {
    return 'Nenhuma localização guardada · $before–$after';
  }

  @override
  String get dailyOsNextMapOpenEntry => 'Abrir entrada';

  @override
  String get dailyOsNextMapRemovePlace => 'Remover localização';

  @override
  String get dailyOsNextMapRemovePlaceFailed =>
      'Não foi possível remover a localização — tenta novamente';

  @override
  String get dailyOsNextMapRemovePlaceMessage =>
      'A entrada fica. A localização é eliminada em todos os teus dispositivos e não pode ser recuperada.';

  @override
  String dailyOsNextMapRemovePlaceOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Mais $count entradas deste dia foram feitas aqui e mantêm a sua localização.',
      one:
          'Mais 1 entrada deste dia foi feita aqui e mantém a sua localização.',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapRemovePlaceTitle => 'Remover esta localização?';

  @override
  String get dailyOsNextMapRoughPosition =>
      'Apenas uma localização aproximada guardada';

  @override
  String get dailyOsNextMapTwoFingers => 'Move o mapa com dois dedos';

  @override
  String get dailyOsNextMapWholeDay => 'Dia inteiro';

  @override
  String get dailyOsNextPlanViewActivity => 'Atividade';

  @override
  String get dailyOsNextPlanViewAgenda => 'Agenda';

  @override
  String get dailyOsNextPlanViewDay => 'Dia';

  @override
  String get dailyOsNextPlanViewMap => 'Mapa';

  @override
  String get dailyOsNextRefineDiffDropped => 'Removido';

  @override
  String get dailyOsNextRefineDiffNewTask => 'Nova tarefa';

  @override
  String get dailyOsNextRenameFailed =>
      'Não foi possível renomear. Tente novamente.';

  @override
  String get dailyOsNextTimelineActual => 'Real';

  @override
  String get dailyOsNextTimelineArrange => 'Organizar blocos';

  @override
  String get dailyOsNextTimelineArrangeShort => 'Organizar';

  @override
  String get dailyOsNextTimelineBothLanes => 'Ambas as faixas';

  @override
  String get dailyOsNextTimelineOneLane => 'Uma faixa';

  @override
  String get dailyOsNextTimelinePlanned => 'Plano';

  @override
  String dailyOsNextTimelineSessionOf(int index, int total) {
    return 'Sessão $index de $total';
  }

  @override
  String get dailyOsNextTimelineShowBoth => 'Mostrar o plano e o real juntos';

  @override
  String get dailyOsNextTimelineShowPaged => 'Mostrar plano deslizante e real';

  @override
  String get dailyOsNextTimelineTracked => 'rastreado';

  @override
  String dailyOsNextTimeSpentEarlierSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessões anteriores',
      one: '1 sessão anterior',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextTimeSpentShowLess => 'Mostrar menos';

  @override
  String dailyOsNextTimeSpentSummary(String duration, int completedCount) {
    return '$duration · $completedCount concluído';
  }

  @override
  String get dailyOsNextTimeSpentTitle => 'Hoje até agora';

  @override
  String get dailyOsNextWeekStripNextWeek => 'Próxima semana';

  @override
  String get dailyOsNextWeekStripPreviousWeek => 'Semana anterior';

  @override
  String dailyOsNextWeekStripSelectDay(String date) {
    return 'Selecionar $date';
  }

  @override
  String dailyOsPlanCardChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações ao plano',
      one: '1 alteração ao plano',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardDay(String day) {
    return 'Plano para $day';
  }

  @override
  String get dailyOsPlanCardDiscard => 'Descartar';

  @override
  String dailyOsPlanCardDiscardChange(String title) {
    return 'Descartar a alteração de $title';
  }

  @override
  String get dailyOsPlanCardDiscarded => 'Descartado';

  @override
  String dailyOsPlanCardFill(String range) {
    return 'Preencher $range';
  }

  @override
  String get dailyOsPlanCardKeep => 'Manter como rascunho';

  @override
  String get dailyOsPlanCardKept => 'Rascunho mantido';

  @override
  String dailyOsPlanCardLeftOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas com prazo deixadas em aberto',
      one: '1 tarefa com prazo deixada em aberto',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardNothing => 'Nada para guardar';

  @override
  String get dailyOsPlanCardNotSaved => 'Não guardado';

  @override
  String dailyOsPlanCardOpenDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas com prazo não têm espaço',
      one: '1 tarefa com prazo não tem espaço',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardPutBack => 'Repor';

  @override
  String dailyOsPlanCardPutBackNamed(String title) {
    return 'Repor $title';
  }

  @override
  String dailyOsPlanCardRemove(String title) {
    return 'Remover $title';
  }

  @override
  String get dailyOsPlanCardReplaced =>
      'Substituído por um rascunho mais recente';

  @override
  String get dailyOsPlanCardReview => 'Rever';

  @override
  String dailyOsPlanCardSaveBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar $count blocos',
      one: 'Guardar 1 bloco',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar $count alterações',
      one: 'Guardar 1 alteração',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocos guardados',
      one: '1 bloco guardado',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações guardadas',
      one: '1 alteração guardada',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveLeaveOpen(int count, int open) {
    return 'Guardar $count, deixar $open em aberto';
  }

  @override
  String get dailyOsPlanCardTimeSuggested => 'Hora sugerida';

  @override
  String get dailyOsPlanCardToday => 'Plano de hoje';

  @override
  String get dailyOsPlanCardWaiting => 'Rascunho não guardado';

  @override
  String dailyOsPlanChangeFrom(String time) {
    return 'A partir das $time';
  }

  @override
  String dailyOsPlannerBriefingDue(int done, int total) {
    return '$done de $total com prazo feitas';
  }

  @override
  String dailyOsPlannerBriefingFirst(String time, String title) {
    return 'Primeiro às $time: $title.';
  }

  @override
  String dailyOsPlannerBriefingGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objetivos cumpridos',
      one: '1 objetivo cumprido',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingLeaving(String time) {
    return 'Saída às $time';
  }

  @override
  String dailyOsPlannerBriefingNow(String title, String time) {
    return 'Agora: $title, até às $time.';
  }

  @override
  String get dailyOsPlannerChatClose => 'Fechar o chat';

  @override
  String get dailyOsPlannerChatEmpty =>
      'Diz-me o que este dia deve ter. Preparo o plano ao teu lado e mudo-o enquanto falamos.';

  @override
  String get dailyOsPlannerChatFailedInactive =>
      'O planejador deste dia não está ativo. Abre os detalhes dele em cima para o retomar ou remover.';

  @override
  String get dailyOsPlannerChatFailedNoAnswer =>
      'O planejador não terminou a resposta. Tenta outra vez, ou pede menos de cada vez.';

  @override
  String get dailyOsPlannerChatFailedNoChat =>
      'Este dia passado não tem um chat próprio, por isso não pode ser alterado aqui.';

  @override
  String get dailyOsPlannerChatFailedNoModel =>
      'Não há nenhum modelo de IA configurado para o planejador. Escolhe um nas Configurações.';

  @override
  String get dailyOsPlannerChatHint => 'O que queres conseguir fazer?';

  @override
  String get dailyOsPlannerChatOpen => 'Planeja';

  @override
  String get dailyOsPlannerChatProposed => 'Alterações propostas';

  @override
  String get dailyOsPlannerChatReadAloud => 'Ler a resposta em voz alta';

  @override
  String get dailyOsPlannerChatSending => 'A planear…';

  @override
  String get dailyOsPlannerChatTitle => 'Planejador';

  @override
  String dailyOsPlannerGoalAskAfter(String item, String block) {
    return 'Adiciono $item depois de $block?';
  }

  @override
  String dailyOsPlannerGoalAskAt(String item, String time) {
    return 'Adiciono $item às $time?';
  }

  @override
  String dailyOsPlannerGoalBehind(String title) {
    return '$title está em atraso.';
  }

  @override
  String dailyOsPlannerGoalBehindCount(String title, String count) {
    return '$title está em atraso, $count.';
  }

  @override
  String get dailyOsPlannerGoalNoRoom => 'Hoje já não há espaço para isso.';

  @override
  String dailyOsPlannerMissedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas planeadas não têm tempo registado. Onde as pomos?',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerMissedOne(String title, String time) {
    return '$title estava previsto para as $time e não tem tempo registado. Onde o pomos?';
  }

  @override
  String get dailyOsPlannerOpenerAsk =>
      'Tens compromissos fixos antes de eu planear o dia?';

  @override
  String get dailyOsPlannerOpenerAskChange => 'O que deve mudar?';

  @override
  String get dailyOsPlannerOpenerAskLeaving => 'Tens de sair a uma hora certa?';

  @override
  String get dailyOsPlannerOpenerAskWithDue =>
      'Vou planeá-las primeiro. Tens compromissos fixos?';

  @override
  String dailyOsPlannerOpenerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas vencem neste dia:',
      one: 'Uma tarefa vence neste dia:',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerOpenerFull(String planned) {
    return 'Tempo planeado: $planned. O dia está cheio.';
  }

  @override
  String dailyOsPlannerOpenerLeaving(String planned, String time) {
    return 'Tempo planeado: $planned. Sais às $time.';
  }

  @override
  String dailyOsPlannerOpenerMore(int count) {
    return 'e mais $count';
  }

  @override
  String dailyOsPlannerOpenerOver(String planned, String over) {
    return 'Tempo planeado: $planned, $over a mais do que cabe no dia.';
  }

  @override
  String get dailyOsPlannerOpenerPlanIt =>
      'Sem compromissos fixos, planeia o meu dia';

  @override
  String dailyOsPlannerOpenerPlanned(String planned, String free) {
    return 'Tempo planeado: $planned. Tempo livre: $free.';
  }

  @override
  String get dailyOsPlannerReplyAddIt => 'Sim, adiciona';

  @override
  String get dailyOsPlannerReplyDone => 'O que fiz hoje?';

  @override
  String get dailyOsPlannerReplyLeave => 'Tenho de sair às…';

  @override
  String get dailyOsPlannerReplyNotToday => 'Hoje não';

  @override
  String get dailyOsPlannerReplyReplan => 'Replaneia o resto do dia';

  @override
  String get dailyOsPlannerReplyTooMuch => 'É demasiado para um só dia';

  @override
  String dailyOsPlannerSayAddAfter(String item, String block) {
    return 'Adiciona $item depois de $block';
  }

  @override
  String dailyOsPlannerSayAddAt(String item, String time) {
    return 'Adiciona $item às $time';
  }

  @override
  String get dailyOsPlannerTaskProposalCreate => 'Criar tarefa';

  @override
  String get dailyOsPlannerTaskProposalSkip => 'Saltar';

  @override
  String get dailyOsSettingsChooseModelDescription =>
      'Substitua apenas o modelo de pensamento do planejador.';

  @override
  String get dailyOsSettingsChooseModelTitle =>
      'Escolha a substituição do modelo';

  @override
  String get dailyOsSettingsChooseProfileDescription =>
      'Substitua o perfil de inferência completo deste planejador.';

  @override
  String get dailyOsSettingsChooseProfileTitle =>
      'Escolhe o perfil do Daily OS';

  @override
  String get dailyOsSettingsDataDisclosure =>
      'O Daily OS envia tarefas relevantes, capturas, planos, preferências aprendidas e outros contextos de planejamento montados ao provedor selecionado para processamento.';

  @override
  String get dailyOsSettingsDefaultProfileDescription =>
      'Usado pelo Daily OS, a menos que a instância do planejador tenha uma substituição.';

  @override
  String get dailyOsSettingsDefaultProfileMissing => 'Escolha um perfil';

  @override
  String get dailyOsSettingsDefaultRestored =>
      'Predefinição do Daily OS reposta';

  @override
  String get dailyOsSettingsDirectOverrideActive =>
      'A substituição direta do modelo está ativa.';

  @override
  String get dailyOsSettingsInferenceTitle => 'Perfil de inferência padrão';

  @override
  String get dailyOsSettingsInstanceCurrentSetup =>
      'Configuração atual do planejador';

  @override
  String get dailyOsSettingsInstanceOverrideDescription =>
      'Use o perfil padrão do Daily OS, escolha uma substituição de perfil ou substitua apenas o modelo de pensamento deste planejador.';

  @override
  String get dailyOsSettingsInstanceOverrideTitle => 'Inferência do Daily OS';

  @override
  String get dailyOsSettingsLocalDisclosure =>
      'O endpoint selecionado está neste dispositivo.';

  @override
  String get dailyOsSettingsMapPrecise => 'Ocultar localizações imprecisas';

  @override
  String get dailyOsSettingsMapPreciseDescription =>
      'Nos dias com localizações precisas, o separador Mapa omite as que podem ter um desvio superior a 100 m. Os dias sem nenhuma precisa mantêm todas.';

  @override
  String dailyOsSettingsModelChanged(String model) {
    return 'O Daily OS agora usa $model';
  }

  @override
  String get dailyOsSettingsNameNudgeAction => 'Adicionar nome';

  @override
  String get dailyOsSettingsNameNudgeBody =>
      'Adicionar um nome preferido torna os check-ins mais pessoais. Você pode continuar planejando sem ele.';

  @override
  String get dailyOsSettingsNameNudgeTitle => 'Como deve o Daily OS tratar-te?';

  @override
  String dailyOsSettingsProfileChanged(String profile) {
    return 'O Daily OS agora usa $profile';
  }

  @override
  String get dailyOsSettingsProfileOverrideActive =>
      'Substituição de perfil ativa';

  @override
  String dailyOsSettingsRemoteDisclosure(String provider, String host) {
    return 'O Daily OS envia o contexto de planejamento montado para $provider em $host para processamento remoto.';
  }

  @override
  String get dailyOsSettingsSetupAction => 'Configurar o Daily OS';

  @override
  String get dailyOsSettingsSetupRequiredBody =>
      'O Daily OS precisa da escolha do seu provedor antes de poder processar seu contexto de planejamento.';

  @override
  String get dailyOsSettingsSetupRequiredTitle =>
      'Escolha um perfil de inferência';

  @override
  String get dailyOsSettingsSubtitle =>
      'Escolha como o Daily OS aborda você e qual perfil de inferência planeja seus dias.';

  @override
  String get dailyOsSettingsTitle => 'Daily OS';

  @override
  String get dailyOsSettingsTreeSubtitle =>
      'Provedor de planejamento, personalização e IA';

  @override
  String get dailyOsSettingsUseDefault => 'Usar a predefinição do Daily OS';

  @override
  String get dailyOsSettingsUseDefaultDescription =>
      'Segue o perfil selecionado nas definições do Daily OS.';

  @override
  String get dailyOsTodayButton => 'Hoje';

  @override
  String get dashboardActiveLabel => 'Ativo';

  @override
  String get dashboardActiveSwitchDescription => 'Exibido na lista de painéis';

  @override
  String get dashboardAddChartsTitle => 'Gráficos';

  @override
  String get dashboardAddHabitButton => 'Hábitos';

  @override
  String get dashboardAddHabitTitle => 'Gráficos de hábitos';

  @override
  String get dashboardAddHealthButton => 'Saúde';

  @override
  String get dashboardAddHealthTitle => 'Gráficos de saúde';

  @override
  String get dashboardAddMeasurementButton => 'Medições';

  @override
  String get dashboardAddMeasurementTitle => 'Adicionar gráficos de medição';

  @override
  String get dashboardAddMeasurementTooltip => 'Adicionar medição';

  @override
  String get dashboardAddSurveyButton => 'Pesquisas';

  @override
  String get dashboardAddSurveyTitle => 'Gráficos de pesquisa';

  @override
  String get dashboardAddWorkoutButton => 'Exercícios';

  @override
  String get dashboardAddWorkoutTitle => 'Gráficos de treino';

  @override
  String get dashboardAggregationApplyImmediately =>
      'Escolha um resumo. As alterações aplicam-se imediatamente.';

  @override
  String get dashboardAggregationDailyAverage => 'Média diária';

  @override
  String get dashboardAggregationDailyMax => 'Máximo diário';

  @override
  String get dashboardAggregationDailyTotal => 'Total diário';

  @override
  String get dashboardAggregationHourlyTotal => 'Total por hora';

  @override
  String get dashboardAggregationLabel => 'Tipo de agregação:';

  @override
  String get dashboardAggregationTitle => 'Tipo de agregação';

  @override
  String get dashboardAvailableChartsDescription =>
      'Escolha um tipo, selecione um ou mais gráficos e adicione-os.';

  @override
  String get dashboardAvailableChartsTitle => 'Adicione gráficos por tipo';

  @override
  String get dashboardCategoryLabel => 'Categoria';

  @override
  String get dashboardChartNoData => 'Não há dados neste intervalo';

  @override
  String get dashboardConfigurationDescription =>
      'Salve o painel e copie sua configuração JSON.';

  @override
  String get dashboardConfigurationTitle => 'Exportar configuração';

  @override
  String get dashboardCopyHint => 'Salvar e copiar configuração do painel';

  @override
  String get dashboardCopyLabel => 'Guardar e copiar JSON';

  @override
  String get dashboardCurrentChartsDescription =>
      'Arraste para reordenar. Os gráficos de medição podem ser selecionados para alterar sua agregação.';

  @override
  String get dashboardCurrentChartsTitle => 'Gráficos neste painel';

  @override
  String get dashboardDeleteConfirm => 'Sim, excluir este painel';

  @override
  String get dashboardDeleteHint => 'Excluir painel';

  @override
  String get dashboardDeleteQuestion => 'Deseja excluir este painel?';

  @override
  String get dashboardDescriptionLabel => 'Descrição (opcional)';

  @override
  String get dashboardEditAggregationLabel => 'Editar agregação';

  @override
  String get dashboardHealthBloodPressure => 'Pressão Arterial';

  @override
  String get dashboardHealthDiastolic => 'Diastólica';

  @override
  String get dashboardHealthSystolic => 'Sistólica';

  @override
  String dashboardMeasurementAddButtonWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count gráficos',
      one: 'Adicionar 1 gráfico',
    );
    return '$_temp0';
  }

  @override
  String dashboardMeasurementAggregationFor(String name) {
    return 'Modo gráfico para $name';
  }

  @override
  String get dashboardMeasurementAggregationHelp =>
      'Selecione gráficos de medição. Ajuste o modo de gráfico nas linhas selecionadas antes de adicionar.';

  @override
  String get dashboardNameLabel => 'Nome do painel';

  @override
  String get dashboardNoChartsAdded =>
      'Nenhum gráfico adicionado ainda. Adicione um abaixo.';

  @override
  String get dashboardNoHabitsForCharts =>
      'Crie primeiro um hábito para adicionar gráficos de hábitos.';

  @override
  String get dashboardNoMeasurablesForCharts =>
      'Crie primeiro um mensurável para adicionar gráficos de medição.';

  @override
  String get dashboardNotFound => 'Painel não encontrado';

  @override
  String get dashboardPrivateLabel => 'Privado';

  @override
  String get dashboardRemoveChartLabel => 'Remover gráfico';

  @override
  String get dashboardReorderChartLabel => 'Reordenar gráfico';

  @override
  String get dashboardTakeSurveyTooltip => 'Faça uma pesquisa';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'avaliado como $verdict';
  }

  @override
  String get defaultLanguage => 'Idioma padrão';

  @override
  String get deleteButton => 'Eliminar';

  @override
  String get deleteDeviceLabel => 'Remover da sincronização';

  @override
  String get demoAiNudgeBody =>
      'O mundo de demonstração inclui fornecedores de IA fictícios, por isso as ações de IA não podem realmente funcionar aqui. Liga a tua própria conta de IA para usar IA real dentro da demonstração. A tua chave fica neste mundo de demonstração, a menos que a copies ao sair.';

  @override
  String get demoAiNudgeCancel => 'Agora não';

  @override
  String get demoAiNudgeConfirm => 'Configurar IA real';

  @override
  String get demoAiNudgeTitle => 'A IA da demonstração é a fingir';

  @override
  String get demoAiSetupSuccessBody =>
      'Este mundo de demonstração usa agora a tua conta de IA real. A tua chave fica aqui, a menos que a copies ao sair.';

  @override
  String get demoAiSetupSuccessTitle => 'A IA real está ativa';

  @override
  String get demoBannerExit => 'Sair';

  @override
  String get demoBannerLabel => 'Mundo demo';

  @override
  String get demoBannerSubtitle => 'O teu diário permanece intacto';

  @override
  String get demoCopyBody =>
      'Escolhe as tarefas e entradas a copiar para o teu diário.';

  @override
  String get demoCopyConfirm => 'Copiar e sair';

  @override
  String get demoCopyFailedToast =>
      'Não foi possível copiar o teu trabalho da demonstração — está tudo no mundo de demonstração, por isso podes tentar novamente.';

  @override
  String get demoCopyProgress => 'A copiar o teu trabalho…';

  @override
  String get demoCopySectionAiSetup => 'Configuração de IA';

  @override
  String get demoCopySectionEntries => 'Entradas do diário';

  @override
  String get demoCopySectionTasks => 'Tarefas';

  @override
  String get demoCopySelectAll => 'Selecionar tudo';

  @override
  String get demoCopyTitle => 'Levar o meu trabalho';

  @override
  String demoCopyToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens copiados para o teu diário',
      one: '1 item copiado para o teu diário',
    );
    return '$_temp0';
  }

  @override
  String get demoDeleteFailedToast =>
      'Não foi possível eliminar os dados da demonstração — tenta novamente.';

  @override
  String get demoEnterFailedToast =>
      'Não foi possível abrir o mundo de demonstração — tenta novamente.';

  @override
  String get demoEnteringProgress => 'A preparar o mundo de demonstração…';

  @override
  String get demoExitCandidatesError =>
      'Não foi possível verificar o teu trabalho para copiar. Podes sair da demonstração na mesma.';

  @override
  String get demoExitConfirm => 'Sair da demo';

  @override
  String get demoExitFailedToast =>
      'Não foi possível concluir a saída da demonstração — tenta novamente.';

  @override
  String get demoExitSheetBody =>
      'O teu mundo de demonstração fica guardado — podes voltar quando quiseres.';

  @override
  String get demoExitSheetTitle => 'Sair da demo?';

  @override
  String get demoExitTakeWork => 'Levar o meu trabalho…';

  @override
  String demoMediaDownloadCount(int completed, int total) {
    return '$completed de $total';
  }

  @override
  String get demoMediaDownloadProgress =>
      'A transferir imagens de demonstração';

  @override
  String get demoMediaDownloadRetry =>
      'Não foi possível transferir algumas imagens de demonstração. Será feita nova tentativa no próximo arranque.';

  @override
  String demoMediaPromptDownload(String size) {
    return 'Transferir ($size)';
  }

  @override
  String demoMediaPromptMessage(String size) {
    return 'A demo inclui fotografias de exemplo, uma transferência de $size. Podes explorá-la sem elas: pré-visualizações desfocadas ocupam o seu lugar.';
  }

  @override
  String get demoMediaPromptSkip => 'Continuar sem fotografias';

  @override
  String get demoMediaPromptTitle => 'Transferir as fotografias da demo?';

  @override
  String get demoOnboardingExplore => 'Explorar com dados de exemplo';

  @override
  String get demoSettingsDeleteConfirm =>
      'Apagar o mundo de demonstração e todos os seus dados?';

  @override
  String get demoSettingsDeleteTitle => 'Apagar dados da demo';

  @override
  String get demoSettingsDeleteToast => 'Dados da demo apagados';

  @override
  String get demoSettingsExitTitle => 'Sair da demo';

  @override
  String get demoSettingsHealthImportUnavailable =>
      'A importação de dados de saúde não está disponível no mundo de demonstração';

  @override
  String get demoSettingsInsideSubtitle =>
      'Uma colónia de pinguins com tarefas, hábitos e projetos, e uma viagem à volta da Terra para sobrevoar';

  @override
  String get demoSettingsRealAiActiveSubtitle =>
      'A IA real está configurada neste mundo de demonstração';

  @override
  String get demoSettingsRealAiSubtitle =>
      'Usa a tua própria conta de IA dentro do mundo de demonstração';

  @override
  String get demoSettingsRealAiTitle => 'Ativar IA real na demonstração';

  @override
  String get demoSettingsResetConfirm =>
      'Repor o mundo de demonstração? Todas as tuas alterações aí serão perdidas.';

  @override
  String get demoSettingsResetTitle => 'Repor dados da demo';

  @override
  String get demoSettingsResumeTitle => 'Voltar ao mundo de demonstração';

  @override
  String get demoSettingsSyncUnavailable =>
      'A sincronização não está disponível no mundo de demonstração';

  @override
  String get demoSettingsTrySubtitle =>
      'Explora o Lotti com dados de exemplo — o teu diário permanece intacto';

  @override
  String get demoSettingsTryTitle => 'Experimentar o mundo de demonstração';

  @override
  String get demoTryButton => 'Experimentar a demo';

  @override
  String get designPromptGenerationCardTitle => 'Prompt de design';

  @override
  String get designSystemActionVariantTitle => 'Com ação';

  @override
  String get designSystemActivatedLabel => 'Ativado';

  @override
  String get designSystemAvatarAwayLabel => 'Longe';

  @override
  String get designSystemAvatarBusyLabel => 'Ocupado';

  @override
  String get designSystemAvatarConnectedLabel => 'Conectado';

  @override
  String get designSystemAvatarEnabledLabel => 'Habilitado';

  @override
  String get designSystemAvatarSizeMatrixTitle => 'Matriz de tamanho';

  @override
  String get designSystemAvatarStatusMatrixTitle => 'Matriz de status';

  @override
  String get designSystemBackLabel => 'Voltar';

  @override
  String get designSystemBreadcrumbCurrentLabel => 'Pão ralado';

  @override
  String get designSystemBreadcrumbDesignSystemLabel => 'Sistema de projeto';

  @override
  String get designSystemBreadcrumbHomeLabel => 'Página inicial';

  @override
  String get designSystemBreadcrumbMobileLabel => 'Móvel';

  @override
  String get designSystemBreadcrumbProjectsLabel => 'Projetos';

  @override
  String get designSystemBreadcrumbSampleLabel => 'Pão ralado';

  @override
  String get designSystemBreadcrumbTrailTitle => 'Trilha de pão ralado';

  @override
  String get designSystemCalendarPickerLabel => 'Seletor de calendário';

  @override
  String get designSystemCalendarViewsTitle => 'Visualizações de calendário';

  @override
  String get designSystemCalloutInfoSample =>
      'Um tom informativo: a borda e o ícone carregam a cor, a mensagem mantém o contraste alto.';

  @override
  String get designSystemCaptionDescriptionSample =>
      'A remoção de todos os usuários cancelou a publicação deste projeto. Adicione usuários para publicá-lo novamente.';

  @override
  String get designSystemCaptionIconLeftLabel => 'Ícone esquerdo';

  @override
  String get designSystemCaptionIconTopLabel => 'Ícone superior';

  @override
  String get designSystemCaptionNoIconLabel => 'Nenhum ícone';

  @override
  String get designSystemCaptionTitleSample => 'Título da legenda';

  @override
  String get designSystemCaptionVariantsTitle => 'Variantes de legenda';

  @override
  String get designSystemCaptionWithActionsLabel => 'Com ações';

  @override
  String get designSystemCaptionWithoutActionsLabel => 'Sem ações';

  @override
  String get designSystemChatInputBusyLabel => 'À espera de uma resposta';

  @override
  String get designSystemChatInputBusySample => 'A responder…';

  @override
  String get designSystemChatInputDraftSample =>
      'Esta tarde, das duas às cinco, quero ir de comboio para Berlim e acabar pelo caminho os slides de segunda. Planeia para que o IRS fique feito antes de sair.';

  @override
  String get designSystemChatInputErrorLabel => 'Não foi enviado';

  @override
  String get designSystemChatInputErrorSample =>
      'Não foi enviado. As tuas palavras continuam aqui.';

  @override
  String get designSystemChatInputHelperSample =>
      'Escreve @ para nomear uma categoria';

  @override
  String get designSystemChatInputHintSample => 'Pergunta o que quiseres…';

  @override
  String get designSystemChatInputIdleLabel => 'Em repouso';

  @override
  String get designSystemChatInputMentionDraftSample =>
      'O que está atrasado em @T';

  @override
  String get designSystemChatInputMentionLabel => 'Nomear uma categoria com @';

  @override
  String get designSystemChatInputMentionWoodworking => 'Trabalhos em madeira';

  @override
  String get designSystemChatInputMentionWork => 'Trabalho';

  @override
  String get designSystemChatInputMentionWorkshop => 'Tarefas da oficina';

  @override
  String get designSystemChatInputPartialSample =>
      'Esta tarde, das duas às cinco, quero';

  @override
  String get designSystemChatInputProofreadLabel => 'Dito — lê e envia';

  @override
  String get designSystemChatInputRecordingLabel => 'A gravar';

  @override
  String get designSystemChatInputStatesTitle => 'Estados do campo de chat';

  @override
  String get designSystemChatInputTranscribingLabel => 'A transcrever';

  @override
  String get designSystemCheckboxLabel => 'Caixa de seleção';

  @override
  String get designSystemContextMenuDeleteLabel => 'Excluir';

  @override
  String get designSystemContextMenuVariantsTitle =>
      'Variantes do menu de contexto';

  @override
  String get designSystemCountdownVariantTitle => 'Com contagem regressiva';

  @override
  String get designSystemDateCardsTitle => 'Cartões de data';

  @override
  String get designSystemDefaultLabel => 'Padrão';

  @override
  String get designSystemDisabledLabel => 'Desativado';

  @override
  String get designSystemDividerLabelText => 'Etiqueta divisória';

  @override
  String get designSystemDropdownComboboxTitle => 'Caixa de combinação';

  @override
  String get designSystemDropdownFieldLabel => 'Etiqueta';

  @override
  String get designSystemDropdownInputLabel => 'Entrada';

  @override
  String get designSystemDropdownListTitle => 'Lista suspensa';

  @override
  String get designSystemDropdownMultiselectInputLabel => 'Selecione equipes';

  @override
  String get designSystemDropdownMultiselectTitle => 'Seleção múltipla';

  @override
  String get designSystemDropdownOptionAnalytics => 'Análise';

  @override
  String get designSystemDropdownOptionBackend => 'Back-end';

  @override
  String get designSystemDropdownOptionDesign => 'Projeto';

  @override
  String get designSystemDropdownOptionFrontend => 'Interface';

  @override
  String get designSystemDropdownOptionGrowth => 'Crescimento';

  @override
  String get designSystemDropdownOptionMobile => 'Móvel';

  @override
  String get designSystemDropdownOptionQa => 'Controle de qualidade';

  @override
  String get designSystemErrorLabel => 'Erro';

  @override
  String get designSystemFileUploadClickLabel => 'Clique para carregar';

  @override
  String get designSystemFileUploadCompleteLabel => 'Completo';

  @override
  String get designSystemFileUploadDefaultLabel => 'Padrão';

  @override
  String get designSystemFileUploadDragLabel => 'ou arraste e solte';

  @override
  String get designSystemFileUploadDropZoneSectionTitle => 'Zona de lançamento';

  @override
  String get designSystemFileUploadErrorLabel => 'Erro';

  @override
  String get designSystemFileUploadFailedText => 'Falha no upload';

  @override
  String get designSystemFileUploadHintText =>
      'SVG, PNG, JPG ou GIF (máx. 800×400px)';

  @override
  String get designSystemFileUploadHoverLabel => 'Passe o mouse';

  @override
  String get designSystemFileUploadItemSectionTitle => 'Itens de arquivo';

  @override
  String get designSystemFileUploadRetryLabel => 'Tentar novamente';

  @override
  String get designSystemFileUploadUploadingLabel => 'Enviando';

  @override
  String get designSystemFilledLabel => 'Preenchido';

  @override
  String get designSystemHeaderApiDocumentationLabel => 'Documentação da API';

  @override
  String get designSystemHeaderBackActionLabel => 'Voltar';

  @override
  String get designSystemHeaderDesktopSectionTitle => 'Área de trabalho';

  @override
  String get designSystemHeaderHelpActionLabel => 'Ajuda';

  @override
  String get designSystemHeaderMobileSectionTitle => 'Móvel';

  @override
  String get designSystemHeaderNotificationsActionLabel => 'Notificações';

  @override
  String get designSystemHeaderSearchActionLabel => 'Pesquisar';

  @override
  String get designSystemHorizontalLabel => 'Horizontais';

  @override
  String get designSystemHoverLabel => 'Passe o mouse';

  @override
  String get designSystemInfoLabel => 'Informações';

  @override
  String get designSystemInputErrorSample => 'Este campo é obrigatório';

  @override
  String get designSystemInputHelperSample => 'Digite seu nome';

  @override
  String get designSystemInputHintSample => 'Espaço reservado...';

  @override
  String get designSystemInputLabelSample => 'Etiqueta';

  @override
  String get designSystemInputVariantsTitle => 'Variantes de entrada';

  @override
  String get designSystemInputWithErrorLabel => 'Com erro';

  @override
  String get designSystemInputWithHelperLabel => 'Com texto auxiliar';

  @override
  String get designSystemInputWithIconsLabel => 'Com ícones';

  @override
  String get designSystemListItemActivatedLabel => 'Ativado';

  @override
  String get designSystemListItemOneLineLabel => 'Uma linha';

  @override
  String get designSystemListItemSubtitleSample => 'Legenda';

  @override
  String get designSystemListItemTitleSample => 'Título';

  @override
  String get designSystemListItemTwoLinesLabel => 'Duas linhas';

  @override
  String get designSystemListItemVariantsTitle => 'Listar variantes de itens';

  @override
  String get designSystemListItemWithDividerLabel => 'Com divisória';

  @override
  String get designSystemMediumLabel => 'Médio';

  @override
  String designSystemMyDailyDurationHoursMinutesCompact(
    int hours,
    int minutes,
  ) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get designSystemNavigationCollapsedLabel => 'Recolhido';

  @override
  String get designSystemNavigationDailyFilterSectionTitle => 'Filtro Diário';

  @override
  String get designSystemNavigationExpandedLabel => 'Expandido';

  @override
  String get designSystemNavigationFilterByBlockLabel => 'Filtrar por bloco';

  @override
  String get designSystemNavigationHikingLabel => 'Caminhadas';

  @override
  String get designSystemNavigationHolidayLabel => 'Feriado';

  @override
  String get designSystemNavigationInsightsLabel => 'Informações';

  @override
  String get designSystemNavigationLottiTasksLabel => 'Tarefas Lotti';

  @override
  String get designSystemNavigationMyDailyLabel => 'Meu Diário';

  @override
  String get designSystemNavigationNewLabel => 'Novo';

  @override
  String get designSystemNavigationPlaceholderLabel => 'Espaço reservado';

  @override
  String get designSystemNavigationSidebarSectionTitle =>
      'Variantes da barra lateral';

  @override
  String get designSystemNavigationSubComponentsSectionTitle =>
      'Subcomponentes';

  @override
  String get designSystemNavigationTabBarSectionTitle =>
      'Variantes da barra de guias';

  @override
  String get designSystemPressedLabel => 'Pressionado';

  @override
  String get designSystemProgressBarChunkyLabel => 'Robusto';

  @override
  String get designSystemProgressBarLabelAndPercentageLabel =>
      'Etiqueta + Porcentagem';

  @override
  String get designSystemProgressBarLabelOnlyLabel => 'Apenas etiqueta';

  @override
  String get designSystemProgressBarOffLabel => 'Desligado';

  @override
  String get designSystemProgressBarPercentageOnlyLabel => 'Porcentagem';

  @override
  String get designSystemProgressBarQuestBarLabel => 'Barra de missões';

  @override
  String get designSystemProgressBarQuestLabel => 'Etiqueta de mega prêmio';

  @override
  String get designSystemProgressBarSampleLabel =>
      'Etiqueta da barra de progresso';

  @override
  String get designSystemRadioButtonLabel => 'Botão de rádio';

  @override
  String get designSystemScrollbarSizesTitle => 'Tamanhos da barra de rolagem';

  @override
  String get designSystemSearchClearLabel => 'Limpar pesquisa';

  @override
  String get designSystemSearchFilledText => 'Pesquisa lotti';

  @override
  String get designSystemSearchHintLabel => 'Digite usuário';

  @override
  String get designSystemSelectedLabel => 'Selecionado';

  @override
  String get designSystemSizeScaleTitle => 'Escala de tamanho';

  @override
  String get designSystemSmallLabel => 'Pequeno';

  @override
  String get designSystemSpinnerPlainLabel => 'Simples';

  @override
  String get designSystemSpinnerSkeletonPulseLabel => 'Pulso';

  @override
  String get designSystemSpinnerSkeletonsTitle => 'Esqueletos';

  @override
  String get designSystemSpinnerSkeletonWaveLabel => 'Onda';

  @override
  String get designSystemSpinnerSpinnersTitle => 'Fiandeiros';

  @override
  String get designSystemSpinnerTrackLabel => 'Com pista';

  @override
  String designSystemSplitButtonDropdownSemantics(String label) {
    return 'Abre as opções de $label';
  }

  @override
  String get designSystemStateMatrixTitle => 'Matriz Estadual';

  @override
  String get designSystemSuccessLabel => 'Sucesso';

  @override
  String get designSystemTabBarTitle => 'Barra de guias';

  @override
  String get designSystemTabHeaderFiltersLabel => 'Filtros';

  @override
  String get designSystemTabPendingLabel => 'Pendente';

  @override
  String get designSystemTaskListBlockedLabel => 'Bloqueado';

  @override
  String get designSystemTaskListDefaultLabel => 'Padrão';

  @override
  String get designSystemTaskListHoverLabel => 'Passe o mouse';

  @override
  String get designSystemTaskListItemSectionTitle =>
      'Variantes de itens da lista de tarefas';

  @override
  String get designSystemTaskListOnHoldLabel => 'Em espera';

  @override
  String get designSystemTaskListOpenLabel => 'Abrir';

  @override
  String get designSystemTaskListPressedLabel => 'Pressionado';

  @override
  String get designSystemTaskListSampleTime => '8h00-9h30';

  @override
  String get designSystemTaskListSampleTitle => 'Teste de usuário';

  @override
  String get designSystemTaskListWithDividerLabel => 'Com divisória';

  @override
  String get designSystemTextareaErrorSample => 'Este campo é obrigatório';

  @override
  String get designSystemTextareaHelperSample => 'Digite sua mensagem aqui';

  @override
  String get designSystemTextareaHintSample => 'Digite algo...';

  @override
  String get designSystemTextareaLabelSample => 'Etiqueta';

  @override
  String get designSystemTextareaVariantsTitle => 'Variantes de área de texto';

  @override
  String get designSystemTextareaWithCounterLabel => 'Com contador';

  @override
  String get designSystemTextareaWithErrorLabel => 'Com erro';

  @override
  String get designSystemTextareaWithHelperLabel => 'Com texto auxiliar';

  @override
  String get designSystemTieredTextTitle => 'Texto escalonado em três larguras';

  @override
  String get designSystemTimePickerFormatsTitle => 'Formatos de hora';

  @override
  String get designSystemTimePickerTwelveHourLabel => '12 horas';

  @override
  String get designSystemTimePickerTwentyFourHourLabel => '24 horas';

  @override
  String get designSystemTitleOnlyVariantTitle => 'Variante apenas de título';

  @override
  String get designSystemToastDetailsLabel => 'Detalhes da notificação';

  @override
  String get designSystemToggleLabel => 'Alternar rótulo';

  @override
  String get designSystemTooltipIconMessageSample =>
      'Informações úteis sobre este campo';

  @override
  String get designSystemTooltipIconVariantsTitle =>
      'Ícone de dica de ferramenta';

  @override
  String get designSystemUndoLabel => 'Desfazer';

  @override
  String get designSystemVariantMatrixTitle => 'Matriz Variante';

  @override
  String get designSystemVerticalLabel => 'Verticais';

  @override
  String get designSystemWarningLabel => 'Aviso';

  @override
  String get designSystemWeeklyCalendarLabel => 'Calendário Semanal';

  @override
  String get designSystemWithLabelLabel => 'Com etiqueta';

  @override
  String get desktopEmptyStateSelectDashboard =>
      'Selecione um painel para visualizar detalhes';

  @override
  String get desktopEmptyStateSelectProject =>
      'Selecione um projeto para ver detalhes';

  @override
  String get desktopEmptyStateSelectTask =>
      'Selecione uma tarefa para ver detalhes';

  @override
  String deviceDeletedSuccess(String deviceName) {
    return '$deviceName removido da sincronização';
  }

  @override
  String get deviceDeleteFailedGeneric =>
      'Não foi possível remover o dispositivo. Verifique sua conexão e tente novamente.';

  @override
  String deviceDeleteQuestion(String deviceName) {
    return 'Remover $deviceName da sua conta de sincronização? O dispositivo será desconectado e precisará ser pareado novamente antes de poder sincronizar.';
  }

  @override
  String get documentAskClearLine => 'Largar esta linha';

  @override
  String get documentAskFailed =>
      'Não resultou. As tuas palavras continuam no campo.';

  @override
  String get documentAskHint => 'Toca numa linha ou pede uma alteração';

  @override
  String get documentAskLineHint => 'O que deve mudar aqui?';

  @override
  String get documentChangeHide => 'Ocultar as marcas';

  @override
  String documentChangeRunning(String model) {
    return '$model está a tratar disso';
  }

  @override
  String get documentChangeSee => 'Ver a alteração';

  @override
  String get documentChangeTakenBack => 'Anulada';

  @override
  String get documentChangeUndoFailed =>
      'O documento mudou entretanto. Volta atrás em Versões.';

  @override
  String documentChatAbout(String title) {
    return 'Sobre $title';
  }

  @override
  String get documentChatAboutTask => 'Falar sobre a tarefa toda';

  @override
  String get documentChatOpen => 'Conversa sobre este documento';

  @override
  String get documentChatOpenDocument => 'Abrir';

  @override
  String documentChatWritten(String title) {
    return '“$title” está escrito.';
  }

  @override
  String get documentDecide => 'Decidir';

  @override
  String get documentDecideMessage => 'Vamos decidir isto.';

  @override
  String get documentEditBold => 'Negrito';

  @override
  String get documentEditDiscard => 'Descartar';

  @override
  String get documentEditDiscardMessage =>
      'Perde-se o que escreveste desde que abriste. O documento fica como estava.';

  @override
  String get documentEditDiscardTitle => 'Descartar as tuas alterações?';

  @override
  String get documentEditDone => 'Concluído';

  @override
  String get documentEditHeading => 'Título';

  @override
  String get documentEditList => 'Lista';

  @override
  String documentHistoryAddedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas',
      one: '1 entrada',
    );
    return 'Acrescentado a partir de $_temp0';
  }

  @override
  String get documentHistoryClosed => 'Fechado';

  @override
  String documentHistoryConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frases confirmadas',
      one: '1 frase confirmada',
    );
    return '$_temp0';
  }

  @override
  String get documentHistoryFirst => 'Primeira versão';

  @override
  String documentHistoryParagraphsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parágrafos acrescentados',
      one: '1 parágrafo acrescentado',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parágrafos removidos',
      one: '1 parágrafo removido',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRewritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parágrafos reescritos',
      one: '1 parágrafo reescrito',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryRenamed(String title) {
    return 'Título alterado para “$title”';
  }

  @override
  String documentHistoryRestored(int number) {
    return 'De volta à v$number';
  }

  @override
  String get documentHistoryUnchanged => 'Sem alterações';

  @override
  String get documentNewNeedHint =>
      'Diz numa frase: uma carta, uma especificação, notas de uma reunião.';

  @override
  String get documentNewNeedLabel => 'De que precisas?';

  @override
  String get documentOpenQuestion => 'Pergunta em aberto';

  @override
  String get documentProposalChooseModel => 'Escolhe um modelo';

  @override
  String get documentProposalChooseSkill => 'Escolhe um tipo';

  @override
  String documentProposalDefaultValue(String value) {
    return '$value · predefinido';
  }

  @override
  String get documentProposalDiscuss => 'Conversar';

  @override
  String documentProposalDiscussMessage(String title) {
    return 'Vamos rever “$title” antes de você escrever.';
  }

  @override
  String get documentProposalDismiss => 'Descartar';

  @override
  String get documentProposalDraftSaved =>
      'O texto já está escrito. Falta apenas guardá-lo na tarefa, sem uma nova chamada de escrita.';

  @override
  String get documentProposalFailed =>
      'Não foi possível escrever o documento. Verifica como é escrito e tenta de novo.';

  @override
  String documentProposalImageLabel(int number) {
    return 'Imagem $number';
  }

  @override
  String documentProposalImagesHint(int count) {
    return 'Imagens para o modelo, até $count';
  }

  @override
  String documentProposalOpenQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perguntas ainda estão em aberto.',
      one: 'Uma pergunta ainda está em aberto.',
    );
    return '$_temp0';
  }

  @override
  String get documentProposalOutcomeUnknown =>
      'A última tentativa parou antes de o texto ser guardado. Escrevê-lo de novo pode voltar a custar dinheiro.';

  @override
  String get documentProposalSkillLabel => 'Tipo de documento';

  @override
  String get documentProposalSourceCategoryKnowledge =>
      'O conhecimento da categoria';

  @override
  String get documentProposalSourceLinkedTasks => 'As tarefas ligadas';

  @override
  String get documentProposalSourceProject => 'O projeto da tarefa';

  @override
  String get documentProposalSourcePullRequests => 'Os pull requests da tarefa';

  @override
  String get documentProposalSourcesAlways =>
      'Esta tarefa e o seu registo são sempre lidos.';

  @override
  String get documentProposalSourcesLabel => 'O que é lido';

  @override
  String get documentProposalSuggested => 'Sugerido';

  @override
  String get documentProposalThinkingHint =>
      'Níveis mais altos pensam mais tempo: respostas melhores, mas mais lentas e mais caras.';

  @override
  String get documentProposalWrite => 'Escrever';

  @override
  String get documentProposalWritten => 'Documento escrito';

  @override
  String get documentReviewAdded => 'Adicionado nesta versão';

  @override
  String get documentReviewAfter => 'Depois';

  @override
  String get documentReviewAskForChanges => 'Pedir alterações';

  @override
  String get documentReviewBefore => 'Antes';

  @override
  String get documentReviewClose => 'Fechar revisão';

  @override
  String documentReviewCounts(int added, int removed, int rewritten) {
    return '$added adicionados, $removed removidos, $rewritten reescritos';
  }

  @override
  String documentReviewNotInVersion(int number) {
    return 'Não está na v$number';
  }

  @override
  String get documentReviewOpen => 'Mostrar lado a lado';

  @override
  String get documentReviewRemoved => 'Removido nesta versão';

  @override
  String get documentReviewRewritten => 'Reescrito nesta versão';

  @override
  String documentReviewUndo(int number) {
    return 'Restaurar v$number';
  }

  @override
  String documentSkillCopyName(String name) {
    return '$name (cópia)';
  }

  @override
  String get documentSkillCreateTitle => 'Nova habilidade de escrita';

  @override
  String get documentSkillCustomizedBadge => 'Personalizada';

  @override
  String get documentSkillDefaultCodingName => 'Especificação';

  @override
  String get documentSkillDefaultCodingWhen =>
      'O que construir, porquê e como saber que está concluído. Para uma pessoa ou um agente de programação como o Claude Code ou o Codex.';

  @override
  String get documentSkillDefaultEmailName => 'E-mail de seguimento';

  @override
  String get documentSkillDefaultEmailWhen =>
      'Um e-mail depois de uma reunião, chamada ou entrega, pronto a enviar.';

  @override
  String get documentSkillDefaultGeneralName => 'Escrita geral';

  @override
  String get documentSkillDefaultGeneralWhen =>
      'Quando o pedes: notas, planos, explicações e rascunhos.';

  @override
  String get documentSkillDefaultImageName => 'Prompt de imagem';

  @override
  String get documentSkillDefaultImageWhen =>
      'Um prompt para um gerador de imagens com IA, a partir da tarefa e das suas notas.';

  @override
  String get documentSkillDefaultMeetingName => 'Resumo da reunião';

  @override
  String get documentSkillDefaultMeetingWhen =>
      'Um resumo de uma reunião ou chamada: decisões, questões em aberto e próximos passos.';

  @override
  String get documentSkillDefaultOnePagerName => 'Resumo de uma página';

  @override
  String get documentSkillDefaultOnePagerWhen =>
      'Uma única página que explica a tarefa a quem chega de novo.';

  @override
  String get documentSkillDefaultStatusName => 'Relatório de estado';

  @override
  String get documentSkillDefaultStatusWhen =>
      'Em que ponto está a tarefa, para alguém de fora: progresso, riscos e o que se segue.';

  @override
  String documentSkillDeleteMessage(String name) {
    return '«$name» será eliminada. Os documentos escritos com ela ficam como estão.';
  }

  @override
  String get documentSkillEditTitle => 'Editar habilidade de escrita';

  @override
  String get documentSkillGroupBuiltIn => 'Incluídas';

  @override
  String get documentSkillGroupOwn => 'As tuas competências';

  @override
  String get documentSkillInstructionsHelper =>
      'Como o documento é escrito. O resumo e a estrutura são adicionados para ti.';

  @override
  String get documentSkillInstructionsLabel => 'Instruções de escrita';

  @override
  String get documentSkillModelLabel => 'Modelo de escrita';

  @override
  String get documentSkillModelUnavailableBadge => 'Modelo indisponível';

  @override
  String get documentSkillNameLabel => 'Nome';

  @override
  String get documentSkillNameRequired => 'Dá um nome à habilidade.';

  @override
  String get documentSkillNotFound =>
      'Esta habilidade de escrita já não existe.';

  @override
  String get documentSkillProfileModelBadge => 'Modelo avançado do perfil';

  @override
  String get documentSkillResetConfirm => 'Repor';

  @override
  String documentSkillResetMessage(String name) {
    return 'As tuas alterações a «$name» perdem-se. Os documentos escritos com ela ficam como estão.';
  }

  @override
  String get documentSkillSyncNote =>
      'As habilidades de escrita sincronizam com as tuas definições de IA. Editar uma não executa nenhuma IA.';

  @override
  String get documentSkillWhenHelper =>
      'O agente lê isto para escolher uma habilidade para cada pedido.';

  @override
  String get documentSkillWhenLabel => 'Quando usar';

  @override
  String get documentSkillWriteYourself => 'Escrever à mão';

  @override
  String get documentVersionGoBack => 'Voltar a esta versão';

  @override
  String documentVersionYouAsked(String text) {
    return 'Pediste: “$text”';
  }

  @override
  String documentVersionYouChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alteraste $count parágrafos.',
      one: 'Alteraste 1 parágrafo.',
    );
    return '$_temp0';
  }

  @override
  String get documentVersionYouRenamed => 'Alteraste o título.';

  @override
  String get documentWriterUnnamed => 'O modelo';

  @override
  String get documentWritingHow => 'Como é escrito';

  @override
  String documentWritingReads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lê esta tarefa e mais $count fontes',
      one: 'lê esta tarefa e mais 1 fonte',
      zero: 'lê esta tarefa',
    );
    return '$_temp0';
  }

  @override
  String documentWritingRunning(String model) {
    return '$model está a escrever';
  }

  @override
  String documentWritingWriter(String model) {
    return '$model escreve';
  }

  @override
  String get doneButton => 'Concluído';

  @override
  String downloadSizeMegabytes(String megabytes) {
    return '$megabytes MB';
  }

  @override
  String get editLinkTypeFailedMessage =>
      'Não foi possível atualizar a relação. Tenta novamente.';

  @override
  String get editMenuTitle => 'Editar';

  @override
  String get editorDiscardChanges => 'Descartar alterações';

  @override
  String get editorInsertDivider => 'Inserir divisória';

  @override
  String get editorMoreFormatting => 'Mais formatação';

  @override
  String get editorPlaceholder => 'Insira notas…';

  @override
  String get embeddingModelCheckFailed =>
      'Não foi possível verificar o modelo neste dispositivo.';

  @override
  String get embeddingModelDescription =>
      'A pesquisa por significado funciona neste dispositivo. Descarrega o modelo uma vez para a usares.';

  @override
  String get embeddingModelDownloadAction => 'Descarregar';

  @override
  String get embeddingModelDownloadFailed =>
      'A transferência não terminou. Verifica a tua ligação e tenta novamente.';

  @override
  String get embeddingModelDownloading => 'A descarregar';

  @override
  String embeddingModelDownloadSemantics(String model) {
    return 'Descarregar $model';
  }

  @override
  String get embeddingModelInstalled => 'Neste dispositivo';

  @override
  String get embeddingModelRetry => 'Tentar novamente';

  @override
  String get embeddingModelTerms => 'Termos de Utilização do Gemma';

  @override
  String get embeddingSelectAll => 'Selecionar tudo';

  @override
  String get embeddingUnselectAll => 'Desmarcar tudo';

  @override
  String get enhancedPromptFormPreconfiguredPromptDescription =>
      'Escolha entre modelos de prompt prontos';

  @override
  String get enterCategoryName => 'Insira o nome da categoria';

  @override
  String get entryActionBarAddLinkedTask =>
      'Adicionar uma tarefa vinculada a esta entrada';

  @override
  String get entryActions => 'Ações';

  @override
  String get entryLabelsActionSubtitle =>
      'Atribua rótulos para organizar esta entrada';

  @override
  String get entryLabelsActionTitle => 'Etiquetas';

  @override
  String get entryLabelsEditTooltip => 'Editar rótulos';

  @override
  String get entryLabelsHeaderTitle => 'Etiquetas';

  @override
  String get entryLabelsNoLabels => 'Nenhum rótulo atribuído';

  @override
  String get entryPlaceCredit =>
      'Nomes dos lugares: GeoNames, CC BY 4.0\nFronteiras: Overture Maps, OpenStreetMap, ODbL';

  @override
  String get entryTypeLabelAiResponse => 'Resposta de IA';

  @override
  String get entryTypeLabelCheckIn => 'Contato';

  @override
  String get entryTypeLabelChecklist => 'Lista de verificação';

  @override
  String get entryTypeLabelChecklistItem => 'Fazer';

  @override
  String get entryTypeLabelDayPlan => 'Plano do dia';

  @override
  String get entryTypeLabelDocument => 'Documento';

  @override
  String get entryTypeLabelHabitCompletionEntry => 'Hábito';

  @override
  String get entryTypeLabelJournalAudio => 'Áudio';

  @override
  String get entryTypeLabelJournalEntry => 'Texto';

  @override
  String get entryTypeLabelJournalEvent => 'Evento';

  @override
  String get entryTypeLabelJournalImage => 'Foto';

  @override
  String get entryTypeLabelJournalVideo => 'Vídeo';

  @override
  String get entryTypeLabelListen => 'Música';

  @override
  String get entryTypeLabelMeasurementEntry => 'Medido';

  @override
  String get entryTypeLabelPerson => 'Pessoa';

  @override
  String get entryTypeLabelPullRequest => 'Pull request';

  @override
  String get entryTypeLabelQuantitativeEntry => 'Saúde';

  @override
  String get entryTypeLabelSocialPost => 'Publicação nas redes sociais';

  @override
  String get entryTypeLabelSurveyEntry => 'Pesquisa';

  @override
  String get entryTypeLabelTask => 'Tarefa';

  @override
  String get entryTypeLabelWorkoutEntry => 'Treino';

  @override
  String get eventAgentAssignHint =>
      'Escreve uma recapitulação a partir das fotos e notas do evento com IA integrada.';

  @override
  String eventConsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Recebe o nome, as tuas notas, o lugar, quem estava lá e $count fotos.',
      one: 'Recebe o nome, as tuas notas, o lugar, quem estava lá e 1 foto.',
      zero: 'Recebe o nome, as tuas notas, o lugar e quem estava lá.',
    );
    return '$_temp0 Isso inclui notas de voz, tarefas e tudo o que acrescentares depois, e os teus outros agentes também podem ler. Com um modelo na nuvem, tudo vai para o fornecedor.';
  }

  @override
  String get eventConsentLater => 'Deixar um agente ler';

  @override
  String get eventConsentNoBody => 'Nada daqui vai sozinho para um modelo.';

  @override
  String get eventConsentNoTitle => 'Este evento não tem agente';

  @override
  String get eventConsentNotNow => 'Agora não';

  @override
  String get eventConsentTitle => 'Um agente pode ler este evento?';

  @override
  String get eventConsentYes => 'Sim, pode ler';

  @override
  String get eventNameLabel => 'Evento:';

  @override
  String get eventReportAdd => 'Acrescentar';

  @override
  String get eventReportAdding => 'A alterar o relato…';

  @override
  String get eventReportChange => 'Alterar';

  @override
  String get eventReportChanged =>
      'O relato mudou entretanto. Tenta outra vez.';

  @override
  String get eventReportClose => 'Fechar o relato';

  @override
  String eventReportClosedOn(String date) {
    return 'Fechado a $date';
  }

  @override
  String eventReportClosedOnChanged(String date) {
    return 'Fechado a $date, alterado desde então';
  }

  @override
  String get eventReportCloseHint =>
      'Dizes assim que o relato está pronto. Ainda o podes alterar mais tarde: cada alteração fica no histórico, e depois confirmas de novo.';

  @override
  String get eventReportConfirmClose => 'Confirmar e fechar';

  @override
  String get eventReportConfirmedByYou => 'Disseste que está certo.';

  @override
  String get eventReportDeleteMessage =>
      'O relato e o seu histórico são removidos em todos os dispositivos. As tuas gravações ficam.';

  @override
  String get eventReportDeleteTitle => 'Eliminar este relato?';

  @override
  String get eventReportDraft => 'Rascunho';

  @override
  String get eventReportEdit => 'Editar o relato';

  @override
  String get eventReportFailed => 'Não resultou. Tenta outra vez.';

  @override
  String get eventReportFromEvent => 'O próprio evento';

  @override
  String get eventReportGone => 'Este relato foi eliminado.';

  @override
  String get eventReportKeep => 'Manter';

  @override
  String get eventReportNoModel =>
      'Não há um modelo de IA configurado para a categoria deste evento. Podes escrevê-lo tu.';

  @override
  String get eventReportNoSource => 'Nada do que gravaste diz isto.';

  @override
  String get eventReportNothingNew =>
      'Não há nada de novo a partir do qual escrever.';

  @override
  String get eventReportNudge => 'Ainda não tem um relato final.';

  @override
  String get eventReportNudgeAction => 'Escrever relato';

  @override
  String get eventReportOffer =>
      'Como foi? Diz numa frase ou em dez. Quanto mais disseres, mais longo fica o relato.';

  @override
  String eventReportPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas ainda não estão aqui.',
      one: '1 entrada ainda não está aqui.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportRemove => 'Remover';

  @override
  String get eventReportSay => 'Dizer como foi';

  @override
  String get eventReportSayChange =>
      'Diz o que deve mudar: mais curto, algo a menos ou algo a mais.';

  @override
  String get eventReportSentenceTitle => 'De onde vem isto';

  @override
  String get eventReportShowClosed => 'Ler a versão fechada';

  @override
  String get eventReportSourceGone => 'Já não existe';

  @override
  String get eventReportTapSentence => 'Toca numa frase para ver de onde vem.';

  @override
  String get eventReportTitle => 'Relato';

  @override
  String eventReportToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frases por verificar',
      one: '1 frase por verificar',
    );
    return '$_temp0';
  }

  @override
  String eventReportUnsourced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count frases não vêm de nada que tenhas gravado. Toca numa para a manter, alterar ou remover.',
      one: '1 frase não vem de nada que tenhas gravado. Toca nela para a manter, alterar ou remover.',
    );
    return '$_temp0';
  }

  @override
  String eventReportWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count entradas privadas ficam de fora, porque o relato não é privado.',
      one: '1 entrada privada fica de fora, porque o relato não é privado.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportWrite => 'Usar o que disse por último';

  @override
  String get eventReportWriteByHand => 'Escrever tu';

  @override
  String get eventReportWriting => 'A escrever o relato…';

  @override
  String get eventsAddCoverPhoto => 'Adicionar foto de capa';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'A categoria deste evento não tem nenhum perfil de IA que analise fotos ou transcreva notas de voz automaticamente, então suas fotos e notas de voz não são processadas sozinhas.';

  @override
  String get eventsAutomaticInferenceOff =>
      'A inferência automática está desativada para a categoria deste evento, então as fotos não serão analisadas e as notas de voz não serão transcritas sozinhas.';

  @override
  String eventsCancelledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cancelados',
      one: '1 cancelado',
    );
    return '$_temp0';
  }

  @override
  String get eventsChangeCover => 'Alterar capa';

  @override
  String get eventsDeleteEvent => 'Excluir evento';

  @override
  String get eventsEditTitleLabel => 'Editar o título do evento';

  @override
  String get eventsEmptyTitle => 'Ainda não há eventos';

  @override
  String get eventsFilterAllExceptCancelled => 'Todos exceto cancelados';

  @override
  String get eventsFilterToComplete => 'Por concluir';

  @override
  String get eventsFilterTooltip => 'Filtrar eventos';

  @override
  String get eventsFilterWithoutFinalReport => 'Sem relato final';

  @override
  String eventsFromPostAdded(String title) {
    return 'Adicionado a $title';
  }

  @override
  String get eventsFromPostAddFailed =>
      'Não foi possível adicionar a publicação';

  @override
  String get eventsFromPostAllow => 'Permitir acesso';

  @override
  String get eventsFromPostChooseMore => 'Escolher mais';

  @override
  String eventsFromPostChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count escolhidas',
      one: '1 escolhida',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostFailed => 'Não foi possível guardar o evento';

  @override
  String eventsFromPostMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Não foi possível adicionar $count fotos',
      one: 'Não foi possível adicionar 1 foto',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostNoAccess =>
      'O Lotti não tem autorização para ver as tuas fotos.';

  @override
  String get eventsFromPostNoPhotos => 'Não há fotos destes dias.';

  @override
  String eventsFromPostOnly(String place) {
    return 'Só $place';
  }

  @override
  String get eventsFromPostPhotos => 'Fotos dessa altura';

  @override
  String eventsFromPostSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar evento com $count fotos',
      one: 'Guardar evento com 1 foto',
      zero: 'Guardar evento',
    );
    return '$_temp0';
  }

  @override
  String eventsFromPostSaving(int number, int total) {
    return 'A adicionar foto $number de $total';
  }

  @override
  String get eventsFromPostSayMore => 'Contar mais';

  @override
  String get eventsFromPostSomeAccess =>
      'O Lotti só vê as fotos que autorizaste.';

  @override
  String get eventsFromPostTell => 'Conta como foi';

  @override
  String get eventsFromPostThatDay => 'Nesse dia';

  @override
  String get eventsFromPostThreeDays => '± 3 dias';

  @override
  String get eventsFromPostWeek => '± 1 semana';

  @override
  String get eventShareAddCaption => 'Adicionar a descrição';

  @override
  String eventShareAddPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count fotos',
      one: 'Adicionar 1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventShareAddTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count textos',
      one: 'Adicionar 1 texto',
    );
    return '$_temp0';
  }

  @override
  String get eventShareAfterEvent => 'Registado depois do evento';

  @override
  String get eventShareAll => 'Todas';

  @override
  String get eventShareChangeSpot => 'Mudar o ponto';

  @override
  String get eventShareChooseSpot => 'Escolher o ponto';

  @override
  String get eventShareCredit => 'Criado com o Lotti';

  @override
  String get eventShareCrop => 'Recortar';

  @override
  String eventShareCropTo(String spot) {
    return 'Recortar: $spot';
  }

  @override
  String get eventShareFrameBlurred =>
      'A foto não é nítida o suficiente para aproximar mais.';

  @override
  String get eventShareFrameLarger => 'Maior';

  @override
  String get eventShareFramePhoto => 'Aproximar ou recortar';

  @override
  String get eventShareFrameSmaller => 'Menor';

  @override
  String get eventShareFrameTitle => 'O que se deve ver?';

  @override
  String eventShareGets(Object provider) {
    return '$provider recebe as tuas palavras, os nomes das paragens e as horas. Nenhuma foto.';
  }

  @override
  String get eventShareHideMap => 'Ocultar o mapa';

  @override
  String get eventShareHidePeople => 'Não dizer quem esteve lá';

  @override
  String get eventShareHideReport => 'Ocultar o teu relatório';

  @override
  String eventShareMoveBefore(String stop, String other) {
    return 'Pôr $stop antes de $other';
  }

  @override
  String eventShareMoveFirst(Object stop) {
    return 'Pôr $stop no início';
  }

  @override
  String eventShareMoveLast(String stop) {
    return 'Pôr $stop no fim';
  }

  @override
  String get eventShareNameStop => 'Dá um nome a esta paragem';

  @override
  String eventShareNameStopAt(String time) {
    return 'Nome da paragem das $time';
  }

  @override
  String get eventShareNoConnection => 'Precisa de ligação';

  @override
  String get eventShareNone => 'Nenhuma';

  @override
  String get eventShareNotWritten => 'Dito ou importado';

  @override
  String eventSharePageNumber(int page, int pages) {
    return 'Página $page de $pages';
  }

  @override
  String eventSharePageOf(int page, int pages) {
    return '$page de $pages';
  }

  @override
  String eventSharePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '$_temp0';
  }

  @override
  String get eventSharePause => 'Pausar';

  @override
  String get eventSharePdf => 'PDF';

  @override
  String get eventSharePlay => 'Reproduzir';

  @override
  String get eventSharePreview => 'Pré-visualização';

  @override
  String eventShareProposal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações',
      one: '1 alteração',
    );
    return '$_temp0';
  }

  @override
  String get eventShareRemoveCaption => 'Retirar a descrição';

  @override
  String eventShareRemovePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retirar $count fotos',
      one: 'Retirar 1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventShareRemoveTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retirar $count textos',
      one: 'Retirar 1 texto',
    );
    return '$_temp0';
  }

  @override
  String get eventShareReport => 'O teu relatório';

  @override
  String get eventShareSave => 'Guardar…';

  @override
  String eventShareSaved(String name) {
    return 'Guardado: $name';
  }

  @override
  String get eventShareSayHint => 'O que deve mudar?';

  @override
  String get eventShareSayNoModel =>
      'Configura um modelo de IA para a categoria deste evento para dizeres o que deve mudar.';

  @override
  String get eventShareSayNothing =>
      'Daí não saiu nenhuma alteração. Diz de outra forma.';

  @override
  String get eventShareShare => 'Partilhar…';

  @override
  String get eventShareShowMap => 'Mostrar o mapa';

  @override
  String get eventShareShowPeople => 'Dizer quem esteve lá';

  @override
  String get eventShareShowReport => 'Mostrar o teu relatório';

  @override
  String eventShareSlideNumber(int page, int pages) {
    return 'Imagem $page de $pages';
  }

  @override
  String get eventShareStory => 'História';

  @override
  String get eventShareThinking => 'A pensar…';

  @override
  String get eventShareTitle => 'Partilhar resumo';

  @override
  String get eventShareWhichPhoto => 'Que foto?';

  @override
  String get eventShareWholePhoto => 'Mostrar a foto inteira';

  @override
  String eventShareWith(String people) {
    return 'com $people';
  }

  @override
  String get eventShareZoomIn => 'Aproximar';

  @override
  String eventShareZoomInOn(String spot) {
    return 'Aproximar: $spot';
  }

  @override
  String eventsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Daqui a $days dias',
      one: 'Amanhã',
      zero: 'Hoje',
    );
    return '$_temp0';
  }

  @override
  String get eventsIntensityClear => 'Claramente';

  @override
  String get eventsIntensityDeep => 'Profundamente';

  @override
  String get eventsIntensityLight => 'Levemente';

  @override
  String get eventsIntensityQuestion => 'Com que força o sentiste?';

  @override
  String get eventsLanguageLabel => 'Idioma';

  @override
  String eventsMetricPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventsMetricTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas',
      one: '1 tarefa',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewEvent => 'Novo evento';

  @override
  String get eventsNoResults => 'Nenhum evento correspondente';

  @override
  String get eventsNoveltyDifferent => 'Um pouco diferente';

  @override
  String get eventsNoveltyFirstTime => 'Primeira vez';

  @override
  String get eventsNoveltyQuestion => 'Quão novo foi?';

  @override
  String get eventsNoveltyRoutine => 'Rotina';

  @override
  String get eventsPageTitle => 'Eventos';

  @override
  String get eventsPeopleAdd => 'Adicionar pessoas';

  @override
  String get eventsPeopleEdit => 'Editar pessoas';

  @override
  String get eventsPeoplePickerTitle => 'Quem estava lá?';

  @override
  String get eventsPeopleSaveFailed =>
      'Não foi possível atualizar quem estava lá.';

  @override
  String get eventsPeopleSection => 'Pessoas';

  @override
  String get eventsPhotoAnalysisOpen => 'Abrir a análise da foto';

  @override
  String get eventsPhotoAnalysisOpenEntry => 'Abrir foto';

  @override
  String get eventsPhotoAnalysisTitle => 'O que a foto mostra';

  @override
  String eventsPhotoPosition(int index, int count) {
    return 'Foto $index de $count';
  }

  @override
  String get eventsPhotosSection => 'Fotos';

  @override
  String get eventsPhotoTilesTooltip => 'Mosaicos com fotos';

  @override
  String get eventsPlacesNoneDuringEvent =>
      'Nenhum local foi registrado entre o início e o fim do evento.';

  @override
  String get eventsPlacesSection => 'Locais';

  @override
  String get eventsPlacesShowAll => 'Mostrar todas as entradas vinculadas';

  @override
  String get eventsProjectAdd => 'Adicionar a um projeto';

  @override
  String get eventsProjectEdit => 'Mudar projeto';

  @override
  String get eventsProjectSaveFailed =>
      'Não foi possível mudar o projeto deste evento.';

  @override
  String eventsRatingStarLabel(int starIndex, int totalStars) {
    return 'Avalia com $starIndex de $totalStars estrelas';
  }

  @override
  String get eventsRecapAwaitingContent =>
      'Adicione uma foto ou nota e a recapitulação aparecerá aqui.';

  @override
  String get eventsRecapUnavailable =>
      'Não foi possível carregar a recapitulação.';

  @override
  String get eventsSearchHint => 'Pesquisar eventos';

  @override
  String get eventsSectionUpcoming => 'Próximos';

  @override
  String get eventsStatusCancelled => 'Cancelado';

  @override
  String get eventsStatusCompleted => 'Concluído';

  @override
  String get eventsStatusMissed => 'Perdido';

  @override
  String get eventsStatusOngoing => 'Em andamento';

  @override
  String get eventsStatusPickerTitle => 'Estado';

  @override
  String get eventsStatusPlanned => 'Planejado';

  @override
  String get eventsStatusPostponed => 'Adiado';

  @override
  String get eventsStatusRescheduled => 'Reprogramado';

  @override
  String get eventsStatusTentative => 'Provisório';

  @override
  String get eventsSummaryTitle => 'Resumo';

  @override
  String get eventsTasksSection => 'Tarefas';

  @override
  String get eventsTimelineEmpty =>
      'Adicione fotos, notas ou uma mensagem de voz';

  @override
  String get eventsTimelineNote => 'Nota';

  @override
  String get eventsTimelinePhoto => 'Foto';

  @override
  String get eventsTimelineSection => 'Linha do tempo';

  @override
  String get eventsTimelineTimeRecording => 'Registo de tempo';

  @override
  String get eventsTitleHint => 'Título do evento';

  @override
  String get eventsVoiceNote => 'Nota de voz';

  @override
  String get favoriteLabel => 'Favorito';

  @override
  String get fileMenuNewEllipsis => 'Novo ...';

  @override
  String get fileMenuNewEntry => 'Nova entrada';

  @override
  String get fileMenuNewScreenshot => 'Captura de tela';

  @override
  String get fileMenuNewTask => 'Tarefa';

  @override
  String get fileMenuTitle => 'Arquivo';

  @override
  String get filterSelectionNoMatches => 'Nenhuma correspondência';

  @override
  String get frontChatActionFailed => 'Não foi possível. Tenta outra vez.';

  @override
  String frontChatArchivedRow(int count) {
    return 'Chats arquivados · $count';
  }

  @override
  String get frontChatArchivedToast => 'Chat arquivado.';

  @override
  String frontChatCategoryChip(String name) {
    return 'Categoria deste chat: $name';
  }

  @override
  String get frontChatCategoryEverything => 'Tudo';

  @override
  String get frontChatCategorySheetBody =>
      'A partir de agora, as respostas deste chat baseiam-se apenas nesta categoria.';

  @override
  String get frontChatCategorySheetMention =>
      'Escrever @ numa mensagem restringe apenas essa pergunta.';

  @override
  String get frontChatCategorySheetTitle => 'Chat numa categoria';

  @override
  String get frontChatCompanionShow => 'Mostrar acompanhante';

  @override
  String get frontChatDeleteExplanation =>
      'Apagar este chat? As mensagens dele ficam ocultas em todos os dispositivos, não são eliminadas. O que guardaste a partir deste chat fica onde está.';

  @override
  String get frontChatDraftNext => 'Próximo rascunho';

  @override
  String frontChatDraftPage(int page, int count) {
    return '$page/$count';
  }

  @override
  String frontChatDraftPageLabel(int page, int count) {
    return 'Rascunho $page de $count';
  }

  @override
  String get frontChatDraftPrevious => 'Rascunho anterior';

  @override
  String get frontChatDrawerClose => 'Fechar chats';

  @override
  String get frontChatEmpty =>
      'Pergunta por uma tarefa, um objetivo, um projeto ou uma pessoa, ou conta o que aconteceu. Responde o agente certo, e nada é arquivado até tocares.';

  @override
  String get frontChatFailedAuthentication =>
      'O teu fornecedor de IA recusou a chave API. Verifica-a nas Configurações.';

  @override
  String get frontChatFailedNetwork =>
      'Não foi possível contactar o teu fornecedor de IA. Verifica a tua ligação e tenta outra vez.';

  @override
  String get frontChatFailedNoAnswer =>
      'O acompanhante não terminou a resposta. Tenta outra vez, ou di-lo de outra forma.';

  @override
  String get frontChatFailedNoModel =>
      'Não há nenhum modelo de IA configurado para o acompanhante. Escolhe um nas Configurações.';

  @override
  String get frontChatFailedProvider =>
      'O teu fornecedor de IA respondeu com um erro. Tenta outra vez daqui a pouco.';

  @override
  String get frontChatFailedRateLimit =>
      'O teu fornecedor de IA está a limitar os pedidos neste momento. Espera um pouco e tenta outra vez.';

  @override
  String get frontChatFailedTimeout =>
      'O teu fornecedor de IA demorou demasiado a responder. Tenta outra vez.';

  @override
  String frontChatInboxChip(int count) {
    return 'Caixa de entrada $count';
  }

  @override
  String get frontChatInboxEmpty => 'Nada espera por ti.';

  @override
  String get frontChatInboxTitle => 'Caixa de entrada';

  @override
  String get frontChatMessageActions => 'Ações da mensagem';

  @override
  String get frontChatMessageBusy => 'Ainda em andamento';

  @override
  String get frontChatMessageBusyHint =>
      'Pare o acompanhante primeiro para editar.';

  @override
  String get frontChatMessageCopied => 'Mensagem copiada';

  @override
  String get frontChatMessageCopy => 'Copiar';

  @override
  String get frontChatMessageEdit => 'Editar';

  @override
  String frontChatMessageSentAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get frontChatMessageStopped => 'Parado';

  @override
  String get frontChatNoChats =>
      'Ainda não há chats. Pergunta algo para começar um.';

  @override
  String get frontChatNoMatchingChats => 'Nenhum título de chat corresponde.';

  @override
  String get frontChatOlder => 'Mais antigos';

  @override
  String get frontChatOpen => 'Perguntar ao teu acompanhante';

  @override
  String get frontChatPlaceholder => 'Pergunta o que quiseres…';

  @override
  String frontChatPlaceholderScoped(String category) {
    return 'Pergunta sobre $category…';
  }

  @override
  String get frontChatPrevious7Days => 'Últimos 7 dias';

  @override
  String frontChatProfileChanged(String profile) {
    return 'O teu acompanhante agora usa $profile';
  }

  @override
  String get frontChatProfileFollowsDefault =>
      'O teu acompanhante agora segue o perfil predefinido das Configurações';

  @override
  String get frontChatProfileMenuItem => 'Perfil de IA';

  @override
  String get frontChatProfileUseDefault => 'Predefinido das Configurações';

  @override
  String get frontChatReplayAnswer => 'Diz outra vez';

  @override
  String get frontChatResponding => 'A procurar quem sabe…';

  @override
  String get frontChatRowMenuHint => 'Ações do chat';

  @override
  String get frontChatSearchChats => 'Procurar nos chats';

  @override
  String get frontChatSpokenAnswers => 'Respostas faladas';

  @override
  String get frontChatStarterDueToday => 'O que vence hoje?';

  @override
  String get frontChatStarterOverdue => 'O que está atrasado?';

  @override
  String get frontChatStarterThisWeek => 'Em que trabalhei esta semana?';

  @override
  String get frontChatTitle => 'Acompanhante';

  @override
  String get frontChatYesterday => 'Ontem';

  @override
  String frontDayPlanMore(int count) {
    return 'Mais $count';
  }

  @override
  String get frontDoorActionFailed => 'Isso não foi concluído.';

  @override
  String get frontDoorAnswerHidden =>
      'Oculto: baseia-se em algo que já não podes ver.';

  @override
  String frontDoorAttribution(String owner) {
    return 'De $owner';
  }

  @override
  String frontDoorAwaitingReply(String owner) {
    return '$owner ainda está a responder…';
  }

  @override
  String get frontDoorChangeDay => 'Mudar hoje';

  @override
  String get frontDoorCoverRequested => 'capa pedida';

  @override
  String get frontDoorDayPlanned => 'Plano de hoje alterado';

  @override
  String get frontDoorDayProposal => 'Mudar o plano de hoje?';

  @override
  String get frontDoorDeclined => 'Não arquivado';

  @override
  String get frontDoorEventCreated => 'Transformado em evento';

  @override
  String frontDoorFailed(String owner) {
    return 'Não foi possível perguntar a $owner.';
  }

  @override
  String get frontDoorFile => 'Arquivar';

  @override
  String frontDoorFiledUnder(String owner) {
    return 'Arquivado em $owner';
  }

  @override
  String get frontDoorFromJournal => 'Do teu diário';

  @override
  String get frontDoorInbox => 'Para onde vai isto?';

  @override
  String get frontDoorInboxInstead => 'Então, para onde vai isto?';

  @override
  String get frontDoorIncomplete => 'pode estar incompleto';

  @override
  String frontDoorInferenceUnavailable(String owner) {
    return '$owner não tem uma configuração de IA a funcionar.';
  }

  @override
  String get frontDoorJournalUnavailable =>
      'Nenhuma configuração de IA consegue responder a partir do teu diário.';

  @override
  String get frontDoorKindGoal => 'o objetivo';

  @override
  String get frontDoorKindOther => 'isto';

  @override
  String get frontDoorKindPerson => 'a pessoa';

  @override
  String get frontDoorKindProject => 'o projeto';

  @override
  String get frontDoorKindTask => 'a tarefa';

  @override
  String get frontDoorLeaveIt => 'Deixar, nada é criado';

  @override
  String get frontDoorLeft => 'Ficou aqui na conversa';

  @override
  String get frontDoorMakeEvent => 'Transformar em evento';

  @override
  String get frontDoorMakeEventHint =>
      'Um evento provisório com as tuas palavras no título';

  @override
  String get frontDoorMakePrompt => 'Tarefa com especificação';

  @override
  String get frontDoorMakePromptHint =>
      'Uma tarefa e uma especificação com as tuas palavras';

  @override
  String get frontDoorMakeTask => 'Transformar em tarefa';

  @override
  String get frontDoorMakeTaskHint =>
      'Uma tarefa com as tuas palavras, após algumas escolhas';

  @override
  String get frontDoorNewProject => 'Novo projeto…';

  @override
  String get frontDoorNewProjectHint =>
      'Abre um novo projeto com as tuas palavras';

  @override
  String frontDoorNoAgent(String owner) {
    return '$owner ainda não tem um agente a quem perguntar.';
  }

  @override
  String get frontDoorNoDoor => 'Ainda não há para onde levar isto.';

  @override
  String get frontDoorNotThis => 'Para outro sítio';

  @override
  String get frontDoorOpen => 'Abrir';

  @override
  String get frontDoorProjectCreated => 'Transformado em projeto';

  @override
  String get frontDoorPromptRequested => 'especificação pedida';

  @override
  String frontDoorProposal(String owner) {
    return 'Arquivar em $owner?';
  }

  @override
  String get frontDoorSavedAsNote => 'Guardado como nota';

  @override
  String get frontDoorSaveNote => 'Guardar como nota';

  @override
  String get frontDoorSaveNoteHint => 'Guarda as tuas palavras tal como estão';

  @override
  String get frontDoorSearchingJournal => 'A pesquisar no teu diário…';

  @override
  String get frontDoorSources => 'Fontes';

  @override
  String get frontDoorStartGoal => 'Começar um objetivo…';

  @override
  String get frontDoorStartGoalHint =>
      'Abre o assistente de objetivos com as tuas palavras';

  @override
  String get frontDoorSuggested => 'Sugerido';

  @override
  String get frontDoorSummaryBased => 'a partir de resumos';

  @override
  String get frontDoorTaskCreated => 'Transformado em tarefa';

  @override
  String get frontDoorTryAgain => 'Tentar de novo';

  @override
  String get frontDoorUndo => 'Desfazer';

  @override
  String frontDoorUnfiled(String owner) {
    return 'Retirado de $owner. Arquivar outra vez?';
  }

  @override
  String frontDoorWalking(String owner) {
    return 'A perguntar a $owner…';
  }

  @override
  String frontDueSectionOverdueAndThrough(String date) {
    return 'Em atraso e a vencer até $date';
  }

  @override
  String get frontDueSectionOverdueAndToday => 'Em atraso e a vencer hoje';

  @override
  String frontDueSectionThrough(String date) {
    return 'Vencem até $date';
  }

  @override
  String get frontLoggedTimeExpand => 'Ampliar gráfico';

  @override
  String get frontPreviewCoverDrawing => 'A desenhar a capa…';

  @override
  String get frontPreviewCoverFailed => 'Não foi possível desenhar a capa';

  @override
  String get frontPreviewPromptFailed =>
      'Não foi possível escrever a especificação';

  @override
  String get frontPreviewPromptToReview =>
      'A especificação espera a tua revisão na tarefa';

  @override
  String get frontPreviewPromptWriting => 'A escrever a especificação…';

  @override
  String get frontPullRequestsLinesAdded => 'Linhas adicionadas';

  @override
  String get frontPullRequestsLinesDeleted => 'Linhas removidas';

  @override
  String get frontTaskActions => 'Ações da tarefa';

  @override
  String get frontTaskChangeStatus => 'Alterar estado…';

  @override
  String get frontTaskCreatedSpoken => 'Pronto, meu bem, criei essa tarefa.';

  @override
  String get frontTaskMoveToProject => 'Mover para um projeto…';

  @override
  String get frontTaskReschedule => 'Reagendar…';

  @override
  String get frontTaskSetupAsk =>
      'Foi isto que percebi. Queres mudar alguma coisa?';

  @override
  String get frontTaskSetupAskPlain =>
      'Queres definir alguma coisa antes de eu a criar?';

  @override
  String get frontTaskSetupCover => 'Capa';

  @override
  String get frontTaskSetupCoverGenerate => 'Gerar capa';

  @override
  String get frontTaskSetupCreate => 'Criar tarefa';

  @override
  String get frontTaskSetupNoCover => 'Sem capa';

  @override
  String get frontTaskSetupPickDate => 'Escolher uma data…';

  @override
  String get frontTaskSetupToday => 'Hoje';

  @override
  String get frontTaskSetupTomorrow => 'Amanhã';

  @override
  String get geminiThinkingModeHighDescription =>
      'Raciocínio mais profundo; pode aumentar a latência e o custo.';

  @override
  String get geminiThinkingModeHighLabel => 'Alto';

  @override
  String get geminiThinkingModeLowDescription =>
      'Baixo raciocínio para solicitações rápidas do dia a dia.';

  @override
  String get geminiThinkingModeLowLabel => 'Baixo';

  @override
  String get geminiThinkingModeMediumDescription =>
      'Raciocínio equilibrado para respostas mais cuidadosas.';

  @override
  String get geminiThinkingModeMediumLabel => 'Médio';

  @override
  String get geminiThinkingModeMinimalDescription =>
      'Configuração mais rápida; o Gemini ainda pode pensar brevemente em instruções complexas.';

  @override
  String get geminiThinkingModeMinimalLabel => 'Mínimo';

  @override
  String get generateCoverArt => 'Gerar capa';

  @override
  String get generateCoverArtSubtitle =>
      'Criar imagem a partir da descrição de voz';

  @override
  String githubAlsoLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Também vinculada a outras $count tarefas',
      one: 'Também vinculada a outra tarefa',
    );
    return '$_temp0';
  }

  @override
  String githubAlsoLinkedTo(String title) {
    return 'Também vinculada a “$title”';
  }

  @override
  String get githubChangeOwed =>
      'Salvo neste dispositivo. Ainda não foi possível enviar para seus outros dispositivos; o Lotti tenta de novo na próxima vez que iniciar.';

  @override
  String get githubCheckOtherDevices => 'Verificar meus outros dispositivos';

  @override
  String githubChecksFailing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verificações com falha',
      one: '1 verificação com falha',
    );
    return '$_temp0';
  }

  @override
  String get githubChecksHidden =>
      'A CI pode estar incompleta: o token não consegue ler as verificações';

  @override
  String get githubChecksPassing => 'Verificações aprovadas';

  @override
  String githubChecksProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed de $total verificações concluídas',
      one: '$completed de 1 verificação concluída',
    );
    return '$_temp0';
  }

  @override
  String get githubConnectButton => 'Conectar';

  @override
  String githubConnectedAs(String login) {
    return 'Conectado como @$login';
  }

  @override
  String githubConnectedToast(String login) {
    return 'Ligado ao GitHub como @$login';
  }

  @override
  String get githubConnectSaveFailed =>
      'O GitHub aceitou-o, mas o Lotti não o conseguiu guardar no porta-chaves do dispositivo. Tenta de novo.';

  @override
  String get githubConnectSaveFailedTitle => 'Token não guardado';

  @override
  String get githubCreateTokenButton => 'Criar um token no GitHub';

  @override
  String get githubCreateTokenOpenFailed =>
      'Cria o token em github.com, em Settings → Developer settings → Personal access tokens.';

  @override
  String get githubCreateTokenOpenFailedTitle => 'O teu navegador não abriu';

  @override
  String get githubDescriptionHeading => 'Descrição';

  @override
  String get githubDisconnectButton => 'Desconectar';

  @override
  String get githubDisconnectedToast => 'Desligado do GitHub';

  @override
  String get githubDisconnectFailed =>
      'Este dispositivo não conseguiu remover o token. Tenta de novo.';

  @override
  String get githubDisconnectFailedTitle => 'Token não removido';

  @override
  String get githubFailureForbidden =>
      'O token não tem permissão para ler isto. Verifique as permissões dele.';

  @override
  String get githubFailureInvalidResponse =>
      'O GitHub enviou uma resposta que o Lotti não conseguiu ler.';

  @override
  String get githubFailureNotFound =>
      'Não encontrado, ou seu token não consegue ver este repositório.';

  @override
  String get githubFailureNoToken =>
      'Primeiro adicione seu token do GitHub em Configurações → Configurações avançadas → GitHub.';

  @override
  String get githubFailureOffline =>
      'Não foi possível acessar o GitHub. Verifique sua conexão.';

  @override
  String githubFailureRateLimited(String time) {
    return 'O limite de requisições do GitHub foi atingido. O Lotti tenta de novo depois das $time.';
  }

  @override
  String get githubFailureRateLimitedLater =>
      'O limite de requisições do GitHub foi atingido. Tente de novo mais tarde.';

  @override
  String get githubFailureServer =>
      'O GitHub teve um problema. Tente de novo mais tarde.';

  @override
  String get githubFailureUnauthorized =>
      'O GitHub recusou o token. Ele pode ter expirado ou sido revogado.';

  @override
  String get githubImageActions => 'Ações da imagem';

  @override
  String get githubImageAdded => 'Imagem adicionada à tarefa';

  @override
  String get githubImageAddFailed =>
      'Não foi possível adicionar a imagem à tarefa.';

  @override
  String get githubImageAddToTask => 'Adicionar à tarefa';

  @override
  String githubImageLoading(String host) {
    return 'Carregando imagem de $host';
  }

  @override
  String githubImageUnavailable(String host) {
    return 'Não foi possível carregar a imagem de $host';
  }

  @override
  String get githubImageViewFullSize => 'Ver em tamanho real';

  @override
  String get githubLinkAlreadyLinked =>
      'Esta pull request já está vinculada a esta tarefa.';

  @override
  String get githubLinkButton => 'Vincular';

  @override
  String githubLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Esta pull request já está vinculada a outras $count tarefas. Vincular também a esta tarefa?',
      one: 'Esta pull request já está vinculada a outra tarefa. Vincular também a esta tarefa?',
    );
    return '$_temp0';
  }

  @override
  String githubLinkedElsewhereNamed(String title) {
    return 'Esta pull request já está vinculada a “$title”. Vincular também a esta tarefa?';
  }

  @override
  String get githubLinkElsewhereDecline => 'Não vincular';

  @override
  String get githubLinkHereToo => 'Vincular aqui também';

  @override
  String get githubLinkNotAPullRequest => 'Isso não é uma pull request.';

  @override
  String get githubLinkNotGitHub => 'Isso não é um link para github.com.';

  @override
  String get githubLinkNotStored =>
      'Não foi possível salvar o vínculo. Tente de novo.';

  @override
  String get githubLinkPullRequestTitle => 'Vincular uma pull request';

  @override
  String get githubLinkUrlHint => 'https://github.com/dono/repo/pull/123';

  @override
  String get githubLinkUrlLabel => 'URL ou dono/repo#123';

  @override
  String get githubMergeBehind => 'Atrás do branch base';

  @override
  String get githubMergeBlocked => 'Bloqueada pelas regras do branch';

  @override
  String get githubMergeConflicts => 'Conflitos de mesclagem';

  @override
  String get githubNoDescription => 'Este pull request não tem descrição.';

  @override
  String get githubNoSummaryYet => 'Ainda não resumido.';

  @override
  String get githubNoTokenFromOtherDevices =>
      'Ainda não chegou nenhum token dos seus outros dispositivos. Em um dispositivo que tenha um, use “Enviar para meus outros dispositivos”.';

  @override
  String get githubNotRefreshed => 'Não foi possível atualizar';

  @override
  String get githubNotRefreshedYet => 'Ainda não atualizada';

  @override
  String get githubOpenOnGitHub => 'Abrir no GitHub';

  @override
  String githubPickerEmpty(String repository) {
    return 'Nenhuma pull request aberta em $repository resta para vincular.';
  }

  @override
  String get githubPickerLinking => 'Vinculando pull request';

  @override
  String get githubPickerLoading => 'Carregando pull requests abertas';

  @override
  String get githubPickerNoRepository =>
      'Atribua um repositório do GitHub à categoria desta tarefa para escolher entre as pull requests abertas dele.';

  @override
  String githubPickerOpenIn(String repository) {
    return 'Ou escolhe uma de $repository';
  }

  @override
  String get githubPullRequestActions => 'Ações da pull request';

  @override
  String githubPullRequestSize(int additions, int deletions) {
    return '$additions linhas adicionadas, $deletions removidas';
  }

  @override
  String get githubPullRequestsTitle => 'Pull requests';

  @override
  String get githubRefreshingPullRequest => 'Atualizando pull request';

  @override
  String get githubRefreshPullRequest => 'Atualizar pull request';

  @override
  String get githubRepositoryHelper =>
      'dono/repo, ou o link do repositório no github.com';

  @override
  String get githubRepositoryHint => 'dono/repo';

  @override
  String get githubRepositoryInvalid =>
      'Não é um repositório do GitHub. Escreva dono/repo.';

  @override
  String get githubRepositoryLabel => 'Repositório';

  @override
  String get githubRepositorySectionDescription =>
      'O repositório em que as tarefas desta categoria trabalham. Ao vincular uma pull request a uma delas, você pode escolher entre as pull requests abertas deste repositório.';

  @override
  String get githubRepositorySectionTitle => 'GitHub';

  @override
  String get githubReviewApproved => 'Aprovada';

  @override
  String get githubReviewChangesRequested => 'Alterações solicitadas';

  @override
  String get githubReviewPending => 'Revisão solicitada';

  @override
  String get githubSendFailed =>
      'Não foi possível enviar para seus outros dispositivos. Tente de novo.';

  @override
  String get githubSendToOtherDevices => 'Enviar para meus outros dispositivos';

  @override
  String get githubSentToOtherDevices =>
      'Enviado. Seus outros dispositivos vão recebê-lo na próxima sincronização.';

  @override
  String get githubStatusClosed => 'Fechada';

  @override
  String get githubStatusDraft => 'Rascunho';

  @override
  String get githubStatusMerged => 'Mesclada';

  @override
  String get githubStatusOpen => 'Aberta';

  @override
  String get githubSummarize => 'Resumir';

  @override
  String get githubSummarizeAgain => 'Resumir de novo';

  @override
  String get githubSummarizing => 'Escrevendo o resumo';

  @override
  String get githubSummaryAutomaticOff =>
      'Os resumos automáticos estão desativados para a categoria desta tarefa. Toque em Resumir para escrever um.';

  @override
  String get githubSummaryBusy => 'Um resumo já está sendo escrito.';

  @override
  String get githubSummaryFailed =>
      'Não foi possível escrever o resumo. Tente de novo.';

  @override
  String get githubSummaryHeading => 'Em resumo';

  @override
  String get githubSummaryNoModel =>
      'Não há nenhum modelo configurado para o agente desta tarefa, então nada pode escrever o resumo.';

  @override
  String get githubSummaryOnNextRefresh =>
      'Um resumo será escrito na próxima vez que este pull request for atualizado, ou resume-o agora.';

  @override
  String get githubTokenChecksCaveat =>
      'As verificações de CI de repositórios privados podem ficar incompletas: o GitHub não dá a estes tokens acesso aos check runs.';

  @override
  String get githubTokenHide => 'Ocultar token';

  @override
  String get githubTokenIntro =>
      'O Lotti lê os pull requests que associas às tarefas com um token só de leitura da tua conta do GitHub. Cria-o no GitHub (as permissões já vêm preenchidas), escolhe os teus repositórios e cola o token aqui.';

  @override
  String get githubTokenLabel => 'Token de acesso pessoal';

  @override
  String get githubTokenPrivacy =>
      'O token é sincronizado com criptografia de ponta a ponta com seus outros dispositivos. O Lotti só o usa para solicitações a api.github.com.';

  @override
  String get githubTokenShow => 'Mostrar token';

  @override
  String get githubTrackPullRequests => 'Acompanhamento de pull requests';

  @override
  String get githubTrackPullRequestsHint =>
      'Adiciona uma seção para os pull requests que implementam esta tarefa.';

  @override
  String get githubUnlinkPullRequest => 'Desvincular pull request';

  @override
  String get goalAddMenuTitle => 'Adicionar a este objetivo';

  @override
  String get goalAddWriteCheckIn => 'Escrever um registo';

  @override
  String get goalAssessmentHistoryTitle => 'Reflexões diárias';

  @override
  String get goalAssessmentImproving => 'A melhorar';

  @override
  String get goalAssessmentMeasuredReadOnly =>
      'Medido por Lotti – esta parte não é editável.';

  @override
  String get goalAssessmentMeasuredTitle => 'O que Lotti mediu';

  @override
  String get goalAssessmentMet => 'Cumprido';

  @override
  String get goalAssessmentMissed => 'Não cumprido';

  @override
  String get goalAssessmentMixed => 'Misto';

  @override
  String get goalAssessmentNote => 'Nota (opcional)';

  @override
  String get goalAssessmentPerDimension =>
      'Avalie dimensões individuais (opcional)';

  @override
  String get goalAssessmentRecorded => 'Gravado';

  @override
  String goalAssessmentRecordFor(String dayName) {
    return 'Registro para $dayName';
  }

  @override
  String get goalAssessmentReflectToday => 'Reflete sobre hoje';

  @override
  String goalAssessmentSpecVersion(int version) {
    return 'Meta v$version aplicada';
  }

  @override
  String goalAssessmentSuggestedProvenance(String agentName) {
    return 'Sugerido por $agentName, aceite por ti';
  }

  @override
  String get goalAssessmentSuggestedProvenanceGeneric =>
      'Sugerido pelo seu agente de meta, aceito por você';

  @override
  String get goalAssessmentSuggestionHint =>
      'Sugerido a partir do que foi medido — muda-o se não concordares.';

  @override
  String get goalAssessmentUserProvenance => 'Avaliado por ti';

  @override
  String get goalAssessmentVerdictTitle => 'Como correu o dia?';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent% da meta';
  }

  @override
  String goalBannerHiddenFromBar(String countdown) {
    return 'Oculto da barra de banners · volta em $countdown';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Banner da meta $goalTitle';
  }

  @override
  String goalBufferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de margem',
      one: '1 dia de margem',
      zero: 'A margem acaba hoje',
    );
    return '$_temp0';
  }

  @override
  String get goalCharterAdd => 'Escrever sobre este objetivo';

  @override
  String get goalCharterHint =>
      'Para que serve este objetivo, o que é importante para ti e como deve o teu coach acompanhar-te? Por exemplo: faz-me uma pergunta guiada todas as manhãs.';

  @override
  String get goalCharterOverBudget =>
      'O teu coach só consegue ler a primeira parte. Encurta ou junta entradas para que tudo seja lido.';

  @override
  String get goalCharterRecord => 'Falar sobre este objetivo';

  @override
  String get goalCharterRecordingKept =>
      'Não foi possível adicionar a este objetivo. A tua gravação está guardada no diário de bordo.';

  @override
  String get goalCharterSaveFailed => 'Não foi guardado. Tenta novamente.';

  @override
  String get goalCharterTitle => 'Sobre este objetivo';

  @override
  String get goalChartSevenDayAverage => 'Média de 7 dias';

  @override
  String get goalChartStepsDaily => 'Passos';

  @override
  String get goalChartStepsPerDay => 'Passos por dia';

  @override
  String goalChatEmpty(String agentName) {
    return 'Inicia uma conversa com $agentName.';
  }

  @override
  String get goalChatFailed => 'Isso não foi enviado.';

  @override
  String get goalChatHistoryError =>
      'Não foi possível carregar esta conversa agora.';

  @override
  String goalChatMessageFooter(Object author, Object time) {
    return '$author · $time';
  }

  @override
  String goalChatMessageSemantics(String author, String time, String message) {
    return '$author, $time: $message';
  }

  @override
  String get goalChatPageTitle => 'Conversa';

  @override
  String goalChatPlaceholder(String agentName) {
    return 'Fala com $agentName…';
  }

  @override
  String goalChatResponding(String agentName) {
    return '$agentName está a responder…';
  }

  @override
  String goalChatTalkTo(String agentName) {
    return 'Falar com $agentName';
  }

  @override
  String get goalChatTalkToAgent => 'Falar com o agente de meta';

  @override
  String get goalChatTalkToCoach => 'Falar com o teu coach';

  @override
  String get goalChatYou => 'Tu';

  @override
  String get goalCheckInAddTime => 'Adicionar tempo';

  @override
  String get goalCheckInAddVoiceNote => 'Adicionar uma nota de voz';

  @override
  String get goalCheckInClose => 'Fechar';

  @override
  String get goalCheckInDayAction => 'Mover gravação';

  @override
  String get goalCheckInDayChange => 'Alterar o dia de que trata este registo';

  @override
  String get goalCheckInDayRecorded => 'O dia da gravação';

  @override
  String get goalCheckInDayTitle => 'Que dia?';

  @override
  String goalCheckInDimensionsRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dimensões avaliadas',
      one: '1 dimensão avaliada',
    );
    return '$_temp0';
  }

  @override
  String get goalCheckInDiscardDraft => 'Descartar rascunho';

  @override
  String get goalCheckInDraftLocal =>
      'Ao fechar, o rascunho fica neste dispositivo.';

  @override
  String get goalCheckInDraftRestored => 'Rascunho recuperado';

  @override
  String get goalCheckInHideTimer => 'Ocultar cronómetro';

  @override
  String get goalCheckInKindNote => 'Nota';

  @override
  String get goalCheckInKindReflection => 'Reflexão diária';

  @override
  String get goalCheckInKindVoice => 'Registo de voz';

  @override
  String goalCheckInMinutes(int count) {
    return '$count min';
  }

  @override
  String get goalCheckInNoteKeptSeparate =>
      'Guardado à parte da tua nota escrita';

  @override
  String goalCheckInRecordedOn(String date, String time) {
    return 'Gravado em $date, $time';
  }

  @override
  String get goalCheckInRecorderBusyBody =>
      'Para-a aqui e fica guardada onde foi iniciada. Depois podes falar.';

  @override
  String get goalCheckInSave => 'Guardar registo';

  @override
  String get goalCheckInsEmptyInvitation =>
      'Conta ao teu coach o que se passa mesmo — trinta segundos, nas tuas palavras, sempre que valer a pena.';

  @override
  String get goalCheckInSessionEdit => 'Editar tempo';

  @override
  String get goalCheckInSessionPause => 'Pausar';

  @override
  String goalCheckInSessionPaused(String elapsed) {
    return 'Em pausa · $elapsed';
  }

  @override
  String get goalCheckInSessionResume => 'Retomar';

  @override
  String goalCheckInSessionRunning(String elapsed) {
    return 'Refletindo · $elapsed';
  }

  @override
  String get goalCheckInShowTimer => 'Mostrar cronómetro';

  @override
  String get goalCheckInsLoadFailed => 'Os teus registos não foram carregados.';

  @override
  String get goalCheckInsSeeAll => 'Ver todos os registos';

  @override
  String get goalCheckInsTitle => 'Registos';

  @override
  String goalCheckInsTitleWithCount(int count) {
    return 'Registos · $count';
  }

  @override
  String get goalCheckInStopRunning => 'Parar essa gravação';

  @override
  String get goalCheckInTimeQuickPickHint => 'Quanto tempo levou este registo?';

  @override
  String goalCheckInTimeSemanticsLabel(String label) {
    return 'Tempo dedicado: $label';
  }

  @override
  String get goalCheckInTimeSpentTitle => 'Tempo dedicado';

  @override
  String goalCheckInTimeSpentValue(String label) {
    return 'Tempo dedicado · $label';
  }

  @override
  String get goalCheckInTranscriptionOff =>
      'As atualizações automáticas estão desligadas para este objetivo, por isso o teu check-in não foi transcrito. Toca em Repetir para o transcrever agora.';

  @override
  String get goalCheckInUnderAMinute => '< 1 min';

  @override
  String get goalCheckInWritePlaceholder => 'O que se passa?';

  @override
  String goalCoachBehind(String title, int done, int target) {
    return '$title está em atraso: $done de $target.';
  }

  @override
  String goalCoachNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objetivos precisam de ti hoje.',
      one: 'Um objetivo precisa de ti hoje.',
    );
    return '$_temp0';
  }

  @override
  String get goalCoachNothingToday => 'Hoje nada precisa de ti.';

  @override
  String get goalCoachPlayAloud => 'Ouvir em voz alta';

  @override
  String get goalCoachTitle => 'O teu coach';

  @override
  String get goalCoachTodayDone => 'Com isto, hoje está feito.';

  @override
  String get goalCoarseHealthBehind => 'Atrasado';

  @override
  String get goalCoarseHealthNotEnoughData => 'Dados insuficientes';

  @override
  String get goalCompositeLastSevenDays => 'Últimos 7 dias';

  @override
  String goalCompositeProgressSummary(
    int metCount,
    int dimensionCount,
    int requiredCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      requiredCount,
      locale: localeName,
      other: '$requiredCount exigidas',
      one: '1 exigida',
    );
    return 'Ontem: $metCount de $dimensionCount dimensões · $_temp0.';
  }

  @override
  String get goalCompositeProgressTitle => 'Todo o objetivo';

  @override
  String get goalCreateFailed =>
      'Não foi possível guardar a meta — tenta novamente.';

  @override
  String get goalCreateHabitCountLabel => 'Vezes por 7 dias (cada hábito)';

  @override
  String get goalCreateHabitCountRange => 'O número deve estar entre 1 e 7.';

  @override
  String get goalCreateHabitsLabel => 'Hábitos a acompanhar';

  @override
  String get goalCreateHabitsLoadFailed =>
      'Não foi possível carregar seus hábitos agora — tente novamente em instantes.';

  @override
  String get goalCreateNameLabel => 'Nome';

  @override
  String get goalCreateSaveButton => 'Criar objetivo';

  @override
  String get goalCreateStatementLabel => 'Descrição da meta';

  @override
  String get goalCreateStepsTargetLabel => 'Média de passos por dia';

  @override
  String get goalCreateTypeHabits => 'Rotina de hábitos';

  @override
  String get goalCreateTypeSteps => 'Passos diários (semana móvel)';

  @override
  String get goalCreateValidationMissing =>
      'Dá um nome à meta e pelo menos um critério.';

  @override
  String goalDayCheckInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registos',
      one: '1 registo',
    );
    return '$_temp0';
  }

  @override
  String goalDaysActionsSummary(int met, int total) {
    return 'Ontem: $met de $total feitas.';
  }

  @override
  String goalDaysToRecover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'São necessários $count dias bem-sucedidos para recuperar',
      one: 'É necessário 1 dia bem-sucedido para recuperar',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteConfirmButton => 'Eliminar objetivo';

  @override
  String get goalDeleteDialogContent =>
      'Isto remove o objetivo e o seu coach da tua lista em todos os dispositivos. Não pode ser anulado.';

  @override
  String get goalDeleteDialogTitle => 'Eliminar este objetivo?';

  @override
  String get goalDeleteMenuItem => 'Eliminar objetivo';

  @override
  String goalDetailAlsoInGoal(String goals) {
    return 'Também em $goals';
  }

  @override
  String get goalDetailCompletionRateTitle => 'Taxa de conclusão da meta';

  @override
  String get goalDetailGoalDaysTitle => 'Dias da meta';

  @override
  String get goalDetailHealthUnavailable =>
      'Não foi possível carregar a saúde desta meta agora.';

  @override
  String get goalDetailNoReport =>
      'Ainda sem relatório. O teu coach escreve um após a primeira mudança que conte.';

  @override
  String get goalDetailNotFound => 'Este objetivo já não existe.';

  @override
  String goalDetailReadAsOf(String ago) {
    return 'atualizado $ago';
  }

  @override
  String get goalDetailSayingTitle => 'O que o teu agente diz';

  @override
  String get goalDetailSignalsTitle => 'Medições';

  @override
  String get goalDetailStatementLabel => 'A tua meta';

  @override
  String get goalDetailThisWeekTitle => 'Esta semana';

  @override
  String get goalDetailTimelineTitle => 'Interações';

  @override
  String get goalDetailUpdateFailed => 'A última atualização falhou';

  @override
  String goalDetailUpdateFailedWithReason(String reason) {
    return 'A última atualização falhou — $reason';
  }

  @override
  String get goalDetailWatchingSignals =>
      'O teu coach só vê o que está listado aqui.';

  @override
  String get goalDetailWatchingTitle => 'Acompanha';

  @override
  String get goalDimensionCategoryTimeSource => 'Tempo da categoria rastreada';

  @override
  String get goalDimensionCheckInTimeSource => 'Tempo dedicado aos registos';

  @override
  String goalDimensionHabitReading(int currentCount, int targetCount) {
    return '$currentCount de $targetCount nesta janela';
  }

  @override
  String goalDimensionHabitReadingOverTarget(
    int currentCount,
    int targetCount,
  ) {
    return '$currentCount nesta janela · meta $targetCount';
  }

  @override
  String goalDimensionHabitReadingOverTargetWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount · meta $targetCount · $window';
  }

  @override
  String goalDimensionHabitReadingWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount de $targetCount · $window';
  }

  @override
  String get goalDimensionHabitSource => 'Conclusões de hábitos';

  @override
  String get goalDimensionHealthSource => 'Dados de saúde';

  @override
  String get goalDimensionLabelTimeSource => 'Tempo rastreado por etiqueta';

  @override
  String get goalDimensionMeasurableSource => 'O teu mensurável';

  @override
  String goalDimensionMetricReading(String currentValue, String targetValue) {
    return '$currentValue de $targetValue';
  }

  @override
  String goalDimensionMetricReadingWithUnit(
    String currentValue,
    String targetValue,
    String unitName,
  ) {
    return '$currentValue de $targetValue $unitName';
  }

  @override
  String get goalDimensionNeedsAttentionStatus => 'Precisa de atenção';

  @override
  String get goalDimensionNoDataNote =>
      'Ainda não existem dados suficientes para avaliar esta dimensão.';

  @override
  String get goalDimensionOnTargetTodayStatus => 'Dentro da meta hoje';

  @override
  String get goalDimensionOnTrackStatus => 'No caminho certo';

  @override
  String get goalDimensionRecordedByAgent =>
      'Dito por você e gravado após sua aprovação.';

  @override
  String goalDimensionRecordedByAgentDetails(
    String agentName,
    String recordedAt,
  ) {
    return 'Dito por você, gravado por $agentName, $recordedAt';
  }

  @override
  String goalDimensionRollingAverageRow(String name) {
    return '$name · média de 7 dias';
  }

  @override
  String goalDominantIssueBadge(Object dimensionName) {
    return '$dimensionName precisa de atenção';
  }

  @override
  String get goalEarlierDayAction => 'Dia anterior';

  @override
  String goalEarlierDayMarked(String day) {
    return 'Marcado como feito para $day';
  }

  @override
  String get goalEarlierDaysTitle => 'Marcar um dia anterior como feito';

  @override
  String get goalFormAddDimension => 'Adicionar dimensão';

  @override
  String get goalFormAddSignal => 'Adicionar algo para acompanhar';

  @override
  String get goalFormBloodPressureSource =>
      'Sistólica e diastólica · mmHg · média de 7 dias';

  @override
  String get goalFormBriefingLanguageAutomatic => 'Automático';

  @override
  String goalFormBriefingLanguageAutomaticNamed(String language) {
    return 'Automático · $language';
  }

  @override
  String get goalFormBriefingLanguageHelper =>
      'O idioma em que escrevo os teus resumos. Automático segue o teu diário.';

  @override
  String get goalFormBriefingLanguageLabel => 'Idioma dos resumos';

  @override
  String goalFormBriefingLanguageSuggestion(String language) {
    return 'O teu diário está agora em $language.';
  }

  @override
  String goalFormBriefingLanguageUse(String language) {
    return 'Usar $language';
  }

  @override
  String goalFormCalendarWeekNote(String habits) {
    return 'Conta-se de segunda a domingo: $habits.';
  }

  @override
  String goalFormCategoryTimeCadence(
    String categoryName,
    String direction,
    String target,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      target,
      {
        '1': 'hora',
        'other': 'horas',
      },
    );
    return '$categoryName: $direction $target $_temp0 por semana móvel';
  }

  @override
  String get goalFormCategoryTimeSource =>
      'Tempo registrado · horas por semana móvel';

  @override
  String get goalFormCategoryTimeTarget => 'Horas por semana móvel';

  @override
  String get goalFormCheckInMinutesPerDay => 'Minutos por dia';

  @override
  String get goalFormCheckInMinutesPerWeek => 'Minutos por semana';

  @override
  String get goalFormCheckInsAreSubstanceSubtitle =>
      'Não só ao facto de teres feito o registo.';

  @override
  String get goalFormCheckInsAreSubstanceTitle => 'Respondo ao que me contas';

  @override
  String goalFormCheckInTimeCadence(num minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min de registos por dia';
  }

  @override
  String get goalFormCheckInTimeSignal =>
      'minutos dedicados aos registos desta meta';

  @override
  String get goalFormCheckInTimeTitle => 'Tempo de registo';

  @override
  String get goalFormChooseHabit => 'Escolher um hábito existente';

  @override
  String get goalFormCompositeAll => 'Todas as dimensões';

  @override
  String get goalFormCompositeAllHint =>
      'Mais rigoroso – todas as dimensões devem ser atendidas.';

  @override
  String get goalFormCompositeAny => 'Qualquer dimensão';

  @override
  String get goalFormCompositeAnyHint =>
      'Mais solto – uma dimensão encontrada é suficiente.';

  @override
  String goalFormCompositeAtLeast(int requiredCount, int dimensionCount) {
    return 'Pelo menos $requiredCount de $dimensionCount';
  }

  @override
  String get goalFormCompositeAtLeastHint =>
      'Escolhe quantas dimensões devem ser cumpridas.';

  @override
  String get goalFormCompositeRule => 'Como esse objetivo se junta';

  @override
  String get goalFormConfirmTitle => 'Conhece o teu coach';

  @override
  String get goalFormContinue => 'Continuar';

  @override
  String get goalFormCostHonesty =>
      'Usa o teu fornecedor de IA configurado. Podes ver a qualquer momento quanto custou na página deste objetivo.';

  @override
  String get goalFormDecreaseTarget => 'Diminuir a meta semanal';

  @override
  String get goalFormDefaultPersonaName => 'Juno';

  @override
  String get goalFormDiastolicTarget => 'Diastólica (mmHg)';

  @override
  String get goalFormDirectionAtLeast => 'No mínimo';

  @override
  String get goalFormDirectionAtMost => 'No máximo';

  @override
  String get goalFormDiscardChangesMessage =>
      'Descartar as tuas alterações a este objetivo? A versão guardada fica como está.';

  @override
  String get goalFormEditTitle => 'Editar meta';

  @override
  String goalFormEditVersion(int version) {
    return 'Isto inicia a versão $version. O teu histórico é mantido.';
  }

  @override
  String get goalFormExampleGym => 'ginásio duas vezes por semana';

  @override
  String get goalFormExampleHealth =>
      'manter a minha pressão arterial sob controlo';

  @override
  String get goalFormExampleRead => 'ler antes de dormir';

  @override
  String get goalFormExampleWalk => 'caminhar mais';

  @override
  String get goalFormFooter =>
      'Podes renomear, reajustar, pausar ou eliminar este objetivo a qualquer momento.';

  @override
  String get goalFormGenericIntentionWords =>
      'e,constante,consistente,diário,diária,dia,dias,cada,objetivo,meta,hábito,mês,mensal,meses,por,regular,rotina,tempo,vez,vezes,semana,semanal,semanas,ano,anual,anos,metas,hábitos,rotinas,diariamente,semanalmente,mensalmente,anualmente,regularmente';

  @override
  String get goalFormGoalNameLabel => 'Nome da meta';

  @override
  String get goalFormGoalSectionTitle => 'O teu objetivo';

  @override
  String goalFormHabitCadence(String habit, int count) {
    return '$habit ($count dos últimos 7 dias)';
  }

  @override
  String get goalFormHabitSignal => 'conta quando marcas o hábito';

  @override
  String get goalFormHealthBloodPressureDiastolic =>
      'Pressão arterial diastólica';

  @override
  String get goalFormHealthBloodPressureSystolic =>
      'Pressão arterial sistólica';

  @override
  String goalFormHealthCadence(
    String healthName,
    String direction,
    String target,
    String unitName,
  ) {
    return '$healthName: média de 7 dias $direction $target $unitName';
  }

  @override
  String get goalFormHealthData => 'Dados de saúde';

  @override
  String get goalFormHealthReadingsSignal => 'usa os teus valores medidos';

  @override
  String goalFormHealthSource(String unitName) {
    return 'Dados de saúde · $unitName · média de 7 dias';
  }

  @override
  String goalFormHealthTarget(String unitName) {
    return 'Meta ($unitName)';
  }

  @override
  String get goalFormHealthWeight => 'Peso';

  @override
  String get goalFormIncreaseTarget => 'Aumentar a meta semanal';

  @override
  String get goalFormIntentionHelper =>
      'Diz à tua maneira — é assim que o teu coach vai falar disto.';

  @override
  String get goalFormIntentionHint =>
      'Ir ao ginásio duas vezes por semana e manter os exercícios matinais.';

  @override
  String get goalFormIntentionPrompt => 'Para que objetivo queres trabalhar?';

  @override
  String goalFormLabelTimeCadence(
    String labelName,
    String direction,
    String target,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      target,
      {
        '1': 'hora',
        'other': 'horas',
      },
    );
    return '$labelName: $direction $target $_temp0 por dia';
  }

  @override
  String get goalFormLabelTimeSource =>
      'Tempo registrado com esta etiqueta · horas por dia';

  @override
  String get goalFormLabelTimeTarget => 'Horas por dia';

  @override
  String get goalFormMappingIntro =>
      'Escolhe o que conta e indica os valores adequados ao teu objetivo.';

  @override
  String get goalFormMappingTitle => 'Eis o que consigo observar';

  @override
  String goalFormMeasurableCadence(String measurableName, String target) {
    return '$measurableName: $target por semana contínua';
  }

  @override
  String goalFormMeasurableSource(String unitName) {
    return 'O teu mensurável · $unitName';
  }

  @override
  String get goalFormMeasurementVerbs =>
      'medir,mede,medido,medição,registar,regista,registado,registo,anotar,anota,anotado,controlar,controla,controlado,controlo,verificar,verifica,verificado,monitorizar,monitoriza,monitorizado,acompanhar,acompanha,acompanhamento,tomar,toma,registrar,registra,registrado,registro,monitorar,monitora,monitorado,monitoramento,controle,medições,medida,registrada,controlada,verificada,monitorizada,monitorada,acompanhado,acompanhada';

  @override
  String get goalFormNoHabits => 'Ainda não há hábitos ativos disponíveis.';

  @override
  String get goalFormOpenHabits => 'Criar primeiro um hábito';

  @override
  String get goalFormPersonaLabel => 'Nome do coach';

  @override
  String get goalFormPreservedCriteriaSummary =>
      'O que é acompanhado e o calendário serão preservados exatamente.';

  @override
  String goalFormProgress(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String get goalFormRefusalBody =>
      'Adiciona algo para acompanhar: um hábito, uma medição ou o tempo dedicado aos registos.';

  @override
  String get goalFormRefusalTitle => 'Como queres acompanhar isto?';

  @override
  String goalFormRestatement(String signals) {
    return 'Vou acompanhar $signals.';
  }

  @override
  String get goalFormRollingNote =>
      'Os objetivos semanais incluem hoje e os 6 dias anteriores.';

  @override
  String get goalFormRollingNoteOthers =>
      'Os outros objetivos semanais incluem hoje e os 6 dias anteriores.';

  @override
  String get goalFormSaveChanges => 'Guardar nova versão';

  @override
  String get goalFormStatementInWordsLabel => 'Por palavras tuas';

  @override
  String get goalFormStatementLabel => 'A tua meta, nas tuas palavras';

  @override
  String goalFormStepsCadence(String target) {
    return '$target passos por dia em média durante 7 dias';
  }

  @override
  String get goalFormStepsDailyTarget => 'Meta diária';

  @override
  String get goalFormStepsSignal => 'contagem automática de passos';

  @override
  String get goalFormSuggestedSignals => 'Sugeridos';

  @override
  String get goalFormSystolicTarget => 'Sistólica (mmHg)';

  @override
  String get goalFormUnsupportedCriteria =>
      'Este objetivo usa um mapeamento que este editor não consegue alterar em segurança. Ainda podes renomear o objetivo, a intenção e o coach.';

  @override
  String get goalFormValidationIdentity => 'Dá um nome à meta e ao agente.';

  @override
  String get goalFormValidationIntention =>
      'Primeiro descreve para que objetivo queres trabalhar.';

  @override
  String get goalFormValidationMapping =>
      'Escolhe pelo menos uma coisa que o teu coach consiga mesmo ver.';

  @override
  String get goalFormValidationPersona => 'Dá um nome ao teu coach.';

  @override
  String get goalFormValidationTarget => 'Define uma meta para continuar.';

  @override
  String get goalFormValidationTitle => 'Dá um nome à tua meta.';

  @override
  String goalFormWeeklyTarget(int count) {
    return '$count×/semana';
  }

  @override
  String get goalFormYourMeasurables => 'Seus mensuráveis';

  @override
  String get goalHabitAdd => 'Adicionar um hábito';

  @override
  String get goalHabitCheckOffAction => 'Marcar feito';

  @override
  String goalHabitCheckOffSuggestion(String dimension) {
    return '$dimension registrado hoje — marcar este hábito?';
  }

  @override
  String get goalHabitChecksOff => 'Marcado por';

  @override
  String get goalHabitDays => 'Dias já feitos';

  @override
  String goalHabitDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias já feitos',
      one: '1 dia já feito',
    );
    return '$_temp0';
  }

  @override
  String get goalHabitDaysEarlier => 'Mostrar dias anteriores';

  @override
  String get goalHabitDaysHelp =>
      'Toca num dia para o adicionar ou tirar. Os dias já registados ficam como estão.';

  @override
  String goalHabitDaysSaid(String words) {
    return 'Deduzido de “$words”. Verifica, por favor.';
  }

  @override
  String goalHabitDoneProposalSummary(String title, String day) {
    return 'Marcar como feito: $title, $day';
  }

  @override
  String get goalHabitEveryDay => 'Todos os dias';

  @override
  String get goalHabitExisting => 'Já está nos teus hábitos';

  @override
  String get goalHabitMakeNew => 'Criar um hábito novo';

  @override
  String goalHabitMatchDone(int count) {
    return 'Feito em $count dos últimos 28 dias';
  }

  @override
  String goalHabitMayBe(String name) {
    return 'Talvez já o tenhas: $name';
  }

  @override
  String get goalHabitMayExist => 'Talvez já o tenhas';

  @override
  String get goalHabitName => 'O que fazes';

  @override
  String get goalHabitPickSignals => 'Escolher medições';

  @override
  String get goalHabitReview => 'Verificar e alterar';

  @override
  String get goalHabitTitle => 'Hábito';

  @override
  String get goalHealthTrendDown => 'Em queda';

  @override
  String get goalHealthTrendFlat => 'Estável';

  @override
  String get goalHealthTrendUp => 'Em subida';

  @override
  String goalHomeCatchUp(String name) {
    return 'Para recuperar hoje: $name';
  }

  @override
  String goalHomeCountDays(int done, int target, int days) {
    return '$done de $target em $days dias';
  }

  @override
  String goalHomeCountMonth(int done, int target) {
    return '$done de $target este mês';
  }

  @override
  String goalHomeCountWeek(int done, int target) {
    return '$done de $target esta semana';
  }

  @override
  String get goalHomeGroupAnyDay => 'Qualquer dia desta semana';

  @override
  String get goalHomeGroupNotToday => 'Hoje não';

  @override
  String goalHomeMarkedDone(String name) {
    return 'Marcado como feito: $name';
  }

  @override
  String goalHomeNextStepOn(String day, String title) {
    return '$day: $title';
  }

  @override
  String goalHomeNextStepSince(String day, String title) {
    return 'Desde $day, próximo passo: $title';
  }

  @override
  String goalHomeNextStepToday(String title) {
    return 'Hoje, próximo passo: $title';
  }

  @override
  String goalHomeTodayItem(String name) {
    return 'Hoje: $name';
  }

  @override
  String goalHomeToLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hoje: $count hábitos por registar',
      one: 'Hoje: 1 hábito por registar',
    );
    return '$_temp0';
  }

  @override
  String goalHomeToLogAnyDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hábitos por registar',
      one: '1 hábito por registar',
    );
    return '$_temp0';
  }

  @override
  String get goalLogTodayLinkedHint => 'Atualiza a partir da fonte vinculada';

  @override
  String get goalLogTodayTitle => 'Registrar hoje';

  @override
  String goalMetricBarSemantics(
    String status,
    Object date,
    Object value,
    Object target,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'missing': '$date: sem valor; objetivo $target',
        'met': '$date: $value; objetivo $target; atingido',
        'other': '$date: $value; objetivo $target; não atingido',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalMetricLegendOffTarget => 'Fora da meta';

  @override
  String get goalMetricLegendOnTarget => 'Na meta';

  @override
  String get goalNextStepAdd => 'Adicionar próximo passo';

  @override
  String get goalNextStepAddFailed =>
      'Não foi possível adicionar o próximo passo.';

  @override
  String get goalNextStepAllDone =>
      'Todos os passos até agora estão feitos. O que vem a seguir?';

  @override
  String goalNextStepDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count feitos',
      one: '1 feito',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepDue(String date) {
    return 'Até $date';
  }

  @override
  String goalNextStepMoreOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mais $count por fazer',
      one: 'mais 1 por fazer',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepProposalSummary(String title) {
    return 'Próximo passo: $title';
  }

  @override
  String get goalNextStepTitle => 'Próximo passo';

  @override
  String get goalNextStepUntitled => 'Tarefa sem título';

  @override
  String get goalNudgeStatusDismissed => 'Dispensado';

  @override
  String get goalNudgeStatusExpired => 'Expirado';

  @override
  String get goalNudgeStatusRetired => 'Retirado';

  @override
  String get goalNudgeStatusSuperseded => 'Substituído';

  @override
  String get goalOffTrackNotificationBody => 'Um bom momento para retomar.';

  @override
  String goalOffTrackNotificationTitle(String goal) {
    return '$goal está fora do rumo';
  }

  @override
  String get goalPageLoadFailed => 'A página desta meta não foi carregada.';

  @override
  String goalPanelAddTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Adicionar a hoje',
        'yesterday': 'Adicionar a ontem',
        'other': 'Adicionar a $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelAlreadyCounted => 'Já conta';

  @override
  String goalPanelAnotherFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Outra gravação para hoje',
        'yesterday': 'Outra gravação para ontem',
        'other': 'Outra gravação para $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelConfirmFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Confirmar para hoje',
        'yesterday': 'Confirmar para ontem',
        'other': 'Confirmar para $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCounted => 'Conta';

  @override
  String goalPanelCountedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Conta para hoje',
        'yesterday': 'Conta para ontem',
        'other': 'Conta para $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCountedWithout => 'Marcado como feito sem registo.';

  @override
  String goalPanelDiscardBody(String length) {
    return '$length gravados. Não se podem recuperar.';
  }

  @override
  String get goalPanelDontCount => 'Não contar';

  @override
  String get goalPanelFullRecording => 'Gravação completa';

  @override
  String get goalPanelHereNow => 'A gravação está aqui agora';

  @override
  String get goalPanelKeep => 'Manter';

  @override
  String goalPanelLastDays(int done, int days) {
    return '$done dos últimos $days dias';
  }

  @override
  String get goalPanelListen => 'Ouvir';

  @override
  String get goalPanelMoveAfterStop => 'Podes movê-la depois de parar.';

  @override
  String get goalPanelMoveCounted =>
      'Nada é substituído. Conta para o dia que escolheres.';

  @override
  String goalPanelMoveTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Mover para hoje',
        'yesterday': 'Mover para ontem',
        'other': 'Mover para $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelMoveWaiting => 'Nada é substituído. Confirmas depois.';

  @override
  String get goalPanelNothingYet => 'Nada ainda';

  @override
  String get goalPanelOpenNote => 'Abrir nota';

  @override
  String get goalPanelOwnWords => 'Nas tuas palavras';

  @override
  String goalPanelPausedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Em pausa para hoje',
        'yesterday': 'Em pausa para ontem',
        'other': 'Em pausa para $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Gravar para hoje',
        'yesterday': 'Gravar para ontem',
        'other': 'Gravar para $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Gravando para hoje',
        'yesterday': 'Gravando para ontem',
        'other': 'Gravando para $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingWaiting(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Rever a gravação para hoje',
        'yesterday': 'Rever a gravação para ontem',
        'other': 'Rever a gravação para $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelSavedAdd => 'Guardada, mas ainda não adicionada.';

  @override
  String get goalPanelSavedConfirm => 'Guardada. Confirma para contar.';

  @override
  String goalPanelSavedConfirmFirst(int count) {
    return 'Guardada. 1 de $count por confirmar.';
  }

  @override
  String get goalPanelSummary => 'Resumo';

  @override
  String get goalPanelSummaryComing => 'Nas tuas palavras. Vem aí um resumo.';

  @override
  String goalPatternBusiestHour(String hour) {
    return 'A maioria das sessões começa por volta de $hour:00. Abre Análises para uma análise mais profunda.';
  }

  @override
  String get goalPatternTitle => 'Padrão de tempo';

  @override
  String get goalPendingProposalBadge => 'Proposta a aguardar revisão';

  @override
  String get goalPickerSearchHint => 'Procurar objetivos';

  @override
  String get goalProgressAgesOut => 'sai esta noite';

  @override
  String goalProgressCompactSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias concluídos na janela de sete dias',
      one: '1 dia concluído na janela de sete dias',
      zero: 'Nenhum dia concluído na janela de sete dias',
    );
    return '$_temp0';
  }

  @override
  String get goalProgressDone => 'feito · meta atingida';

  @override
  String get goalProgressHabitDayNoEntry => 'Sem registo';

  @override
  String goalProgressHabitDaySemantics(String date, String outcome) {
    return '$date: $outcome';
  }

  @override
  String goalProgressHabitTarget(int count) {
    return '$count× por 7 dias';
  }

  @override
  String goalProgressHabitTargetWindow(int count, String window) {
    return '$count× · $window';
  }

  @override
  String get goalProgressPartial => 'feito · meta ainda pendente';

  @override
  String get goalProgressStripLoading =>
      'O registro diário ainda está carregando';

  @override
  String get goalProgressToday => 'hoje';

  @override
  String get goalPromiseAdd => 'Adicionar uma promessa';

  @override
  String get goalPromiseEdit => 'Alterar a tua promessa';

  @override
  String get goalPromiseKeep => 'Hoje cumpri-a';

  @override
  String goalPromiseKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cumprida $count vezes esta semana',
      one: 'Cumprida uma vez esta semana',
    );
    return '$_temp0';
  }

  @override
  String get goalPromiseKeptToday => 'Cumprida hoje';

  @override
  String get goalPromiseThenHint => 'Calço as sapatilhas e caminho dez minutos';

  @override
  String get goalPromiseThenLabel => 'O que faço então';

  @override
  String get goalPromiseTitle => 'A tua promessa';

  @override
  String get goalPromiseWhenHint => 'Quando quiser saltar uma corrida';

  @override
  String get goalPromiseWhenLabel => 'Quando ficar difícil';

  @override
  String get goalQuestionBannerCta => 'Responder no chat';

  @override
  String get goalQuestionBannerHeadline => 'O teu coach tem uma pergunta';

  @override
  String get goalQuestionDismiss => 'Dispensar a pergunta';

  @override
  String get goalReadingAboveTarget => 'Acima da meta';

  @override
  String goalReadingAboveTargetNamed(String name) {
    return '$name: acima da meta';
  }

  @override
  String goalReadingAverage(String average, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$average em média, de $_temp0 com medições. Meta: $target.';
  }

  @override
  String get goalReadingBelowTarget => 'Abaixo da meta';

  @override
  String goalReadingBelowTargetNamed(String name) {
    return '$name: abaixo da meta';
  }

  @override
  String goalReadingFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0 com medições até agora. Medições em mais alguns dias dão uma média justa.';
  }

  @override
  String goalReadingFewNamed(String name) {
    return '$name: poucas medições';
  }

  @override
  String goalReadingNone(String date) {
    return 'Nenhuma medição recente. A última é de $date.';
  }

  @override
  String get goalReadingOnTarget => 'Dentro da meta';

  @override
  String get goalRecordOfferConflict =>
      'Você já registrou esse mensurável em um dia desses. Pergunte o que deve ser guardado antes de gravar qualquer coisa.';

  @override
  String get goalRecordOfferDeselectRow => 'Desmarcar linha';

  @override
  String get goalRecordOfferDismiss => 'Ignorar';

  @override
  String get goalRecordOfferEstimatedSplit =>
      'Divisão estimada – edite se necessário';

  @override
  String get goalRecordOfferIntro =>
      'Encontrei uma quantidade no que disseste. Verifica os valores antes de registar alguma coisa.';

  @override
  String get goalRecordOfferInvalidValue => 'Insira um valor maior que zero.';

  @override
  String get goalRecordOfferNothingSelected =>
      'Escolha pelo menos uma linha para registrar.';

  @override
  String goalRecordOfferOverline(String agentName, String measurableName) {
    return '$agentName propõe · registar em $measurableName';
  }

  @override
  String goalRecordOfferProvenance(String agentName) {
    return 'Dito por ti, registado por $agentName';
  }

  @override
  String goalRecordOfferReceipt(int entryCount, String agentName) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount registos',
      one: '1 registo',
    );
    return 'Gravado · $_temp0 · dito por você, gravado por $agentName';
  }

  @override
  String goalRecordOfferRecordMany(int entryCount) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount entradas',
      one: '1 entrada',
    );
    return 'Registar $_temp0';
  }

  @override
  String get goalRecordOfferRecordOne => 'Registar entrada';

  @override
  String get goalRecordOfferSelectRow => 'Selecionar linha';

  @override
  String goalReliabilityWeeks(int achieved) {
    return '$achieved / 6 semanas';
  }

  @override
  String goalReportReflectionAnswers(String dates) {
    return 'Sobre os teus registos de $dates';
  }

  @override
  String get goalReportSectionChange => 'Última alteração';

  @override
  String get goalReportSectionCoverage => 'Cobertura de dados';

  @override
  String get goalReportSectionNext => 'Próximos passos';

  @override
  String get goalReportSectionReflection => 'Dos teus registos';

  @override
  String get goalReportSectionStanding => 'Como estás';

  @override
  String get goalReportSectionWindow => 'A janela mais ampla';

  @override
  String goalSentTo(String provider) {
    return 'Enviado para $provider';
  }

  @override
  String get goalSetupAlsoRemember => 'Também vou lembrar-me';

  @override
  String goalSetupAtLeast(String measure, String target) {
    return '$measure: pelo menos $target';
  }

  @override
  String goalSetupAtMost(String measure, String target) {
    return '$measure: no máximo $target';
  }

  @override
  String get goalSetupByHand => 'Preencher eu';

  @override
  String goalSetupCaption(int number) {
    return 'Novo objetivo. Pergunta $number';
  }

  @override
  String get goalSetupCaptionProposal => 'Novo objetivo. Último passo';

  @override
  String get goalSetupCaptionThinking => 'Novo objetivo. Quase pronto';

  @override
  String get goalSetupChangeAnswer => 'Alterar a resposta anterior';

  @override
  String goalSetupChangePart(String label, String text) {
    return 'Alterar $label: $text';
  }

  @override
  String get goalSetupFailed =>
      'Não consegui agora. As tuas respostas continuam aqui.';

  @override
  String get goalSetupFinish => 'É tudo';

  @override
  String get goalSetupHabits => 'O que vais fazer';

  @override
  String get goalSetupHeardRight =>
      'Ouvi bem? Se não, muda as palavras e envia.';

  @override
  String get goalSetupLessOften => 'Menos vezes';

  @override
  String get goalSetupMakeHabit => 'Tornar um hábito';

  @override
  String get goalSetupMeasurablesHelp =>
      'Só são enviadas as que escolheres, com nome e unidade. Os valores registados ficam aqui.';

  @override
  String get goalSetupMedicineCaution =>
      'Isto é sobre mudar a tua medicação, por isso deixei-o fora do plano. Pergunta ao teu médico ou farmacêutico antes de mudares alguma coisa.';

  @override
  String get goalSetupMoreOften => 'Mais vezes';

  @override
  String get goalSetupMySuggestion => 'A minha sugestão';

  @override
  String get goalSetupNextThinking => 'Deixa-me pensar na próxima pergunta.';

  @override
  String get goalSetupNoModel =>
      'Preciso de um modelo para preparar o teu objetivo. Escolhe um nas Definições ou preenche tu.';

  @override
  String goalSetupNoTarget(String measure) {
    return '$measure: ainda sem objetivo';
  }

  @override
  String get goalSetupPartGoal => 'Objetivo';

  @override
  String get goalSetupPartsHint => 'Toca numa parte para a alterar.';

  @override
  String get goalSetupPartWatch => 'O que acompanhamos';

  @override
  String goalSetupProposalLine(String title) {
    return 'Este é o teu objetivo: $title. Começamos?';
  }

  @override
  String get goalSetupQuestionWant => 'O que queres este ano?';

  @override
  String get goalSetupQuestionWantHelp =>
      'Diz ou escreve como contarias a um amigo.';

  @override
  String goalSetupSaved(String answer) {
    return 'Anotado: $answer';
  }

  @override
  String get goalSetupSaveFailed => 'Não resultou. Nada se perdeu.';

  @override
  String get goalSetupShowMeasurables => 'Mostrar as minhas medições ao coach';

  @override
  String get goalSetupSkip => 'Saltar esta pergunta';

  @override
  String get goalSetupSound => 'Som';

  @override
  String get goalSetupStart => 'Sim, começar';

  @override
  String get goalSetupTargetKilograms => 'Objetivo em quilogramas';

  @override
  String get goalSetupTargetLower => 'Número de baixo';

  @override
  String get goalSetupTargetUpper => 'Número de cima';

  @override
  String get goalSetupThinking => 'Estou a preparar o teu objetivo.';

  @override
  String goalSetupTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vezes por semana',
      one: 'Uma vez por semana',
    );
    return '$_temp0';
  }

  @override
  String get goalSetupTitle => 'Novo objetivo';

  @override
  String get goalSetupTryAgain => 'Tentar de novo';

  @override
  String goalSetupUpperOverLower(String upper, String lower) {
    return '$upper por $lower';
  }

  @override
  String get goalSetupWatchBloodPressure => 'Pressão arterial';

  @override
  String get goalSetupWriteHere => 'Escreve aqui';

  @override
  String get goalsLoadFailed => 'As tuas metas não foram carregadas.';

  @override
  String get goalStaysOnDevices => 'Fica nos teus dispositivos';

  @override
  String goalTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get goalTodayBriefingTitle => 'Hoje';

  @override
  String get goalTodayRecorded => 'Registado hoje';

  @override
  String get goalTodaySessionAnswerDone => 'Feito';

  @override
  String get goalTodaySessionAnswerSkipped => 'Saltado hoje';

  @override
  String get goalTodaySessionBackDay => 'Voltar ao teu dia';

  @override
  String get goalTodaySessionBackGoals => 'Voltar aos teus objetivos';

  @override
  String goalTodaySessionCaption(int number, int total) {
    return 'Hoje. Objetivo $number de $total';
  }

  @override
  String get goalTodaySessionCaptionEnd => 'Hoje. Concluído';

  @override
  String get goalTodaySessionEnd => 'É isto por hoje.';

  @override
  String goalTodaySessionEndTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas esperam no teu dia.',
      one: 'Uma tarefa espera no teu dia.',
    );
    return '$_temp0';
  }

  @override
  String get goalTodaySessionLater => 'Mais tarde hoje';

  @override
  String get goalTodaySessionOpen => 'Rever objetivos';

  @override
  String get goalTodaySessionQuestion =>
      'Já está feito, ou vais fazê-lo mais tarde hoje?';

  @override
  String get goalTodaySessionSavedTitle => 'Guardado';

  @override
  String get goalTodaySessionSkipToday => 'Saltar hoje';

  @override
  String get goalTryAgain => 'Tentar novamente';

  @override
  String get goalUnitHours => 'h';

  @override
  String get goalUnitMinutes => 'min';

  @override
  String get goalUnsupportedCriterionBody =>
      'Este objetivo mede algo que esta versão do Lotti ainda não consegue ler, por isso o progresso não é atualizado aqui e não o podes editar neste dispositivo. Os teus outros dispositivos mantêm-no atualizado.';

  @override
  String get goalUnsupportedCriterionTitle =>
      'Atualiza a app para veres este objetivo por inteiro';

  @override
  String goalWatchingMetric(String windowLabel) {
    return 'Atualizações de sua fonte vinculada · $windowLabel';
  }

  @override
  String get goalWindowCalendarMonth => 'mês de calendário';

  @override
  String get goalWindowCalendarWeek => 'semana de calendário';

  @override
  String goalWindowRollingDays(int count) {
    return '$count dias corridos';
  }

  @override
  String get goalWindowSingleDay => 'um único dia';

  @override
  String get goMenuTitle => 'Vá';

  @override
  String get habitActiveFromLabel => 'Data de início';

  @override
  String get habitActiveSwitchDescription => 'Exibido na página Hábitos';

  @override
  String get habitArchivedLabel => 'Arquivado';

  @override
  String habitAutoCompletedBody(String signal) {
    return 'Marcado automaticamente a partir de $signal.';
  }

  @override
  String habitAutoCompletedCaption(String signal, String time) {
    return 'Marcado a partir de $signal às $time';
  }

  @override
  String habitAutoCompletedGroupTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hábitos marcados automaticamente',
      one: '1 hábito marcado automaticamente',
    );
    return '$_temp0';
  }

  @override
  String habitAutoCompletedLateBody(String signal, String day) {
    return '$signal chegou tarde; contou para $day.';
  }

  @override
  String habitAutoCompletedTitle(String habit) {
    return '✓ $habit feito';
  }

  @override
  String get habitAutoPillLabel => 'auto';

  @override
  String get habitCategoryHint => 'Selecione uma categoria';

  @override
  String get habitCategoryLabel => 'Categoria';

  @override
  String get habitCloseCompletionLabel => 'Fechar a conclusão do hábito';

  @override
  String habitCompleteSemanticLabel(String habit) {
    return 'Registar $habit';
  }

  @override
  String get habitCompletionStatusCompleted => 'Concluído';

  @override
  String get habitCompletionStatusFailed => 'Falha';

  @override
  String get habitCompletionStatusOpen => 'Abrir';

  @override
  String get habitCompletionStatusSkipped => 'Ignorado';

  @override
  String get habitDeleteConfirm => 'Sim, excluir este hábito';

  @override
  String get habitDeleteQuestion => 'Quer eliminar esse hábito?';

  @override
  String get habitEditorAddSignal => 'Adicionar um sinal';

  @override
  String get habitEditorBack => 'Voltar';

  @override
  String get habitEditorCompositeAll => 'Todos os sinais';

  @override
  String get habitEditorCompositeAny => 'Qualquer sinal';

  @override
  String habitEditorCompositeAtLeast(int count, int total) {
    return 'Pelo menos $count de $total';
  }

  @override
  String get habitEditorCompositeChange => 'Alterar';

  @override
  String get habitEditorCompositeTitle => 'Quando o hábito conta como feito';

  @override
  String get habitEditorContinue => 'Continuar';

  @override
  String get habitEditorCreateAction => 'Criar hábito';

  @override
  String get habitEditorCreatedToast => 'Hábito criado';

  @override
  String get habitEditorCreateTitle => 'Novo hábito';

  @override
  String get habitEditorEditTitle => 'Editar hábito';

  @override
  String get habitEditorExampleBloodPressure => 'medir a tensão arterial';

  @override
  String get habitEditorExampleMedication => 'tomar a medicação';

  @override
  String get habitEditorExamplesHint =>
      'Toca num exemplo para começar por aí — também pré-seleciona o sinal correspondente.';

  @override
  String get habitEditorExampleSteps => '6.000 passos';

  @override
  String get habitEditorExampleStrength => 'treino de força funcional';

  @override
  String get habitEditorManualRowCaption => 'registas na página de Hábitos';

  @override
  String get habitEditorManualRowTitle => 'Eu marco';

  @override
  String get habitEditorNameHeading => 'O que queres continuar a fazer?';

  @override
  String get habitEditorNameSubtitle =>
      'Dá-lhe o nome que quiseres — é assim que aparece na tua página de Hábitos.';

  @override
  String get habitEditorNotifyCaption =>
      'Uma notificação por dia quando os sinais o concluírem';

  @override
  String get habitEditorNotifyTitle =>
      'Notificar quando for concluído automaticamente';

  @override
  String get habitEditorPickerEmpty => 'Nada encontrado';

  @override
  String get habitEditorPickerHealth => 'Dados de saúde';

  @override
  String get habitEditorPickerMeasurables => 'Mensuráveis';

  @override
  String get habitEditorPickerSearchHint =>
      'Procurar mensuráveis, dados de saúde, treinos';

  @override
  String get habitEditorPickerTitle => 'Adicionar um sinal';

  @override
  String get habitEditorPickerWorkouts => 'Treinos';

  @override
  String get habitEditorRuleAnyEntry => 'Qualquer registo';

  @override
  String get habitEditorRuleAnyReading => 'Qualquer leitura';

  @override
  String get habitEditorRuleAnyWorkout => 'Qualquer treino';

  @override
  String get habitEditorRuleAtLeast => 'pelo menos';

  @override
  String get habitEditorRuleAtMost => 'no máximo';

  @override
  String get habitEditorRuleDailyAtLeast => 'Diário ≥';

  @override
  String get habitEditorRuleDailyAtMost => 'Diário ≤';

  @override
  String get habitEditorRuleDistance => 'Distância';

  @override
  String get habitEditorRuleDuration => 'Duração';

  @override
  String get habitEditorRuleEnergy => 'Energia';

  @override
  String get habitEditorRuleTotalAtLeast => 'Pelo menos';

  @override
  String get habitEditorRuleTotalAtMost => 'No máximo';

  @override
  String get habitEditorSectionSettings => 'Definições';

  @override
  String get habitEditorSignalsHeading => 'Como sabemos que está feito?';

  @override
  String get habitEditorSignalsSubtitle =>
      'Os dados registados podem marcar este hábito por ti.';

  @override
  String habitEditorStepProgress(int step, int total) {
    return 'Passo $step de $total';
  }

  @override
  String get habitEditorThresholdRequired =>
      'Introduz um valor para esta regra';

  @override
  String get habitEditorValueBasisEither => 'Qualquer um';

  @override
  String get habitEditorValueBasisLabel => 'Compara o limite com';

  @override
  String get habitEditorValueBasisSevenDayAverage => 'Média de 7 dias';

  @override
  String get habitEditorValueBasisToday => 'Hoje';

  @override
  String get habitHealthBloodPressureDiastolic => 'Tensão diastólica';

  @override
  String get habitHealthBloodPressureSystolic => 'Tensão sistólica';

  @override
  String get habitHealthBodyFat => 'Gordura corporal';

  @override
  String get habitHealthBodyMassIndex => 'Índice de massa corporal';

  @override
  String get habitHealthDistance => 'Distância';

  @override
  String get habitHealthFlightsClimbed => 'Lanços subidos';

  @override
  String get habitHealthHeartRateVariability =>
      'Variabilidade da frequência cardíaca';

  @override
  String get habitHealthRestingHeartRate => 'Frequência cardíaca em repouso';

  @override
  String get habitHealthSleepAsleep => 'Sono';

  @override
  String get habitHealthSleepAwake => 'Acordado na cama';

  @override
  String get habitHealthSleepDeep => 'Sono profundo';

  @override
  String get habitHealthSleepInBed => 'Tempo na cama';

  @override
  String get habitHealthSleepLight => 'Sono leve';

  @override
  String get habitHealthSleepRem => 'Sono REM';

  @override
  String get habitHealthSteps => 'Passos';

  @override
  String get habitHealthWalkingHeartRate => 'Frequência cardíaca a caminhar';

  @override
  String get habitHealthWeight => 'Peso';

  @override
  String habitHeatmapDaySemantic(String date, int done, int total) {
    return '$date, $done de $total concluído';
  }

  @override
  String get habitLogOtherDayHint => 'Segure para registrar outro dia';

  @override
  String get habitMedicineDescription =>
      'Registado como tomado ou saltado, sem sequência. As notificações nunca o nomeiam.';

  @override
  String get habitMedicineLabel => 'É um medicamento';

  @override
  String habitMedicineLateBody(String day) {
    return 'Contou para $day. Abre o Lotti para veres do que se trata.';
  }

  @override
  String get habitMedicineOpenToday => 'Não registado hoje';

  @override
  String get habitMedicineReminderBody =>
      'Abre o Lotti para veres do que se trata.';

  @override
  String get habitMedicineReminderTitle => 'Um lembrete teu';

  @override
  String get habitMedicineSkipped => 'Saltado';

  @override
  String get habitMedicineSkippedToday => 'Saltado hoje';

  @override
  String get habitMedicineSource => 'Medicamento';

  @override
  String get habitMedicineTaken => 'Tomado';

  @override
  String get habitMedicineTakenToday => 'Tomado hoje';

  @override
  String get habitNotRecordedLabel => 'Não registado';

  @override
  String get habitPriorityLabel => 'Prioridade';

  @override
  String habitReflectInGoal(String goal) {
    return 'Refletir sobre este dia em $goal';
  }

  @override
  String get habitsAboveGoal => 'No caminho certo';

  @override
  String habitsActiveHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hábitos ativos',
      one: '1 hábito ativo',
    );
    return '$_temp0';
  }

  @override
  String get habitsAllDoneToday => 'Tudo feito hoje';

  @override
  String get habitsChartUseDynamicBaseline => 'Usar linha de base dinâmica';

  @override
  String get habitsChartUseZeroBaseline => 'Usar linha de base zero';

  @override
  String get habitsCompletedHeader => 'Concluído';

  @override
  String get habitsCompletionRateTitle => 'Taxa de conclusão';

  @override
  String get habitsConsistencyTitle => 'Consistência';

  @override
  String habitsDayFailedPercent(int percent) {
    return '$percent% de falhas registradas';
  }

  @override
  String habitsDaySkippedPercent(int percent) {
    return '$percent% ignorados';
  }

  @override
  String habitsDaySuccessfulPercent(int percent) {
    return '$percent% de sucesso';
  }

  @override
  String get habitsDoneTodayLabel => 'Hábitos concluídos hoje';

  @override
  String get habitSectionOptionsTitle => 'Opções';

  @override
  String get habitsFilterAll => 'Tudo';

  @override
  String get habitsFilterCompleted => 'Feito';

  @override
  String get habitsFilterOpenNow => 'Por fazer';

  @override
  String get habitsFilterPendingLater => 'Mais tarde';

  @override
  String get habitsGoalLineLabel => 'Objetivo';

  @override
  String get habitsHeatmapEmpty =>
      'Adicione um hábito para começar a construir sua consistência';

  @override
  String get habitsHeatmapLess => 'Menos';

  @override
  String get habitsHeatmapMore => 'Mais';

  @override
  String get habitSheetAutoCompletedBanner =>
      'Concluído automaticamente — os dados estão registados. Adiciona um comentário ou guarda já.';

  @override
  String get habitShowAlertAtLabel => 'Mostrar alerta em';

  @override
  String get habitShowFromLabel => 'Mostrar de';

  @override
  String get habitSignalAnyEntry => 'qualquer registo';

  @override
  String get habitSignalAnyReading => 'qualquer leitura';

  @override
  String get habitSignalAnyWorkout => 'qualquer treino';

  @override
  String get habitSignalHabitDone => 'hábito feito';

  @override
  String get habitSignalRecordOther => 'Outro';

  @override
  String habitSignalSevenDayAverage(String value) {
    return 'Média de 7 dias: $value';
  }

  @override
  String habitSignalStatusDone(String target) {
    return '$target · feito';
  }

  @override
  String habitSignalStatusNotYet(String target) {
    return '$target · ainda não';
  }

  @override
  String habitSignalStatusSoFar(String target, String value) {
    return '$target · $value até agora';
  }

  @override
  String habitSignalToday(String value) {
    return 'hoje: $value';
  }

  @override
  String get habitSignalTodayLogged => 'hoje: registrado';

  @override
  String get habitSignalTodayNone => 'hoje: —';

  @override
  String habitsLaggardHint(String habit, int kept, int active) {
    return '$habit — mantido $kept de $active';
  }

  @override
  String get habitsOpenHeader => 'Por fazer agora';

  @override
  String get habitsPendingLaterHeader => 'Mais tarde hoje';

  @override
  String habitsPointsToGoal(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pontos para a meta',
      one: '1 ponto para a meta',
    );
    return '$_temp0';
  }

  @override
  String get habitsRecordButton => 'Registar';

  @override
  String get habitsRollingAverageLabel => 'Ø de 7 dias';

  @override
  String get habitsStartStreakToday => 'Comece uma sequência hoje';

  @override
  String habitsStreakLongCount(int count) {
    return '$count em uma sequência de 7 dias';
  }

  @override
  String habitsStreakShortCount(int count) {
    return '$count em uma sequência de 3 dias';
  }

  @override
  String get habitsTapForBreakdown => 'Toque em um dia para o detalhamento';

  @override
  String habitsToGoCount(int count) {
    return '$count para ir';
  }

  @override
  String habitStreakDaysSemantic(int count) {
    return 'sequência de $count dias';
  }

  @override
  String get habitsVsPreviousWeek => 'versus semana anterior';

  @override
  String get habitUnitKilocalories => 'kcal';

  @override
  String get habitUnitKilometres => 'km';

  @override
  String get habitUnitMinutes => 'min';

  @override
  String get helpMenuCommandPalette => 'Paleta de comandos…';

  @override
  String get helpMenuKeyboardShortcuts => 'Atalhos de teclado…';

  @override
  String get helpMenuTitle => 'Ajuda';

  @override
  String get historyCustomRangeEndTitle => 'Data de fim';

  @override
  String historyCustomRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get historyCustomRangeStartTitle => 'Data de início';

  @override
  String get historyDeleteConfirmAction => 'Remover';

  @override
  String get historyDeleteConfirmMessage =>
      'Esta visita é removida de vez. O item mantém-se como está.';

  @override
  String get historyDeleteConfirmTitle => 'Remover do histórico?';

  @override
  String get historyDeleteTooltip => 'Remover do histórico';

  @override
  String get historyEmptyHint =>
      'As tarefas, entradas e projetos que abrires aparecem aqui.';

  @override
  String get historyEmptyTitle => 'Nada aqui ainda';

  @override
  String get historyEntityGone => 'Já não está disponível';

  @override
  String get historyLoadError => 'Não foi possível carregar o teu histórico.';

  @override
  String get historyNoMatchesHint =>
      'Experimenta outra pesquisa ou um período mais longo.';

  @override
  String get historyNoMatchesTitle => 'Nenhum resultado';

  @override
  String get historyRangeAllTime => 'Tudo';

  @override
  String get historyRangeCustom => 'Personalizado';

  @override
  String get historyRangeLast30Days => '30 dias';

  @override
  String get historyRangeLast7Days => '7 dias';

  @override
  String get historyRangeLast90Days => '90 dias';

  @override
  String get historySearchHint => 'Pesquisar no histórico';

  @override
  String historyTimestampToday(String time) {
    return 'Hoje, $time';
  }

  @override
  String historyTimestampYesterday(String time) {
    return 'Ontem, $time';
  }

  @override
  String get historyTitle => 'Histórico';

  @override
  String get historyUntitled => 'Sem título';

  @override
  String get homeWidgetHabits => 'Hábitos de hoje';

  @override
  String homeWidgetMore(int count) {
    return '+$count mais';
  }

  @override
  String get homeWidgetNoHabits => 'Sem hábitos hoje';

  @override
  String get homeWidgetNote => 'Nota';

  @override
  String get homeWidgetNothingDue => 'Nada para hoje';

  @override
  String get homeWidgetOff => 'Ativa os widgets no Lotti';

  @override
  String get homeWidgetOverdue => 'Atrasadas';

  @override
  String get homeWidgetPhoto => 'Foto';

  @override
  String get homeWidgetStale => 'Abre a Lotti para atualizar';

  @override
  String get homeWidgetTask => 'Tarefa';

  @override
  String get homeWidgetTasksDue => 'Tarefas para hoje';

  @override
  String get homeWidgetToday => 'Hoje';

  @override
  String get homeWidgetVoice => 'Voz';

  @override
  String get imageGenerationError => 'Falha ao gerar imagem';

  @override
  String get imageGenerationGenerating => 'Gerando imagem...';

  @override
  String get imageGenerationProviderRejectedTitle =>
      'O provedor de imagem rejeitou esta solicitação';

  @override
  String imageGenerationWithReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usando $count imagens de referência',
      one: 'Usando 1 imagem de referência',
      zero: 'Sem imagens de referência',
    );
    return '$_temp0';
  }

  @override
  String get imagePromptGenerationCardTitle => 'Prompt de imagem AI';

  @override
  String get imagePromptGenerationCopiedSnackbar =>
      'Prompt de imagem copiado para a área de transferência';

  @override
  String get imagePromptGenerationCopyButton => 'Copiar prompt';

  @override
  String get imagePromptGenerationCopyTooltip =>
      'Copiar prompt de imagem para a área de transferência';

  @override
  String get imagePromptGenerationExpandTooltip => 'Mostrar prompt completo';

  @override
  String get imagePromptGenerationFullPromptLabel =>
      'Prompt de imagem completo:';

  @override
  String get images => 'Imagens';

  @override
  String get imageViewerDownloadFailed => 'Não foi possível salvar a imagem';

  @override
  String get imageViewerDownloadingTooltip => 'Salvando imagem';

  @override
  String get imageViewerDownloadPermissionDenied =>
      'Acesso à foto negado – ative-o nas configurações';

  @override
  String imageViewerDownloadSaved(String fileName) {
    return '$fileName salvo';
  }

  @override
  String get imageViewerDownloadSavedToGallery => 'Salvo em fotos';

  @override
  String get imageViewerDownloadTooltip => 'Baixar imagem';

  @override
  String get imageViewerNextTooltip => 'Próxima imagem';

  @override
  String get imageViewerPreviousTooltip => 'Imagem anterior';

  @override
  String get inactiveLabel => 'Inativo';

  @override
  String get inactiveSwitchDescription =>
      'Pode ser escolhido para novas entradas quando ativado';

  @override
  String get inferenceProfileAudioPostProcessing =>
      'Pós-processamento de áudio';

  @override
  String get inferenceProfileAudioPostProcessingUsesThinking =>
      'Se não definido, usa o modelo predefinido';

  @override
  String get inferenceProfileChat => 'Modelo de chat';

  @override
  String get inferenceProfileChatUsesThinking =>
      'Se não definido, usa o modelo predefinido';

  @override
  String get inferenceProfileChooseModelTitle => 'Escolha um modelo';

  @override
  String get inferenceProfileChooseTitle => 'Escolha um perfil de inferência';

  @override
  String get inferenceProfileCreateTitle => 'Criar perfil';

  @override
  String get inferenceProfileDefaultModelHelper =>
      'Os agentes funcionam com este modelo. O chat e o pós-processamento de áudio usam-no se ficarem vazios.';

  @override
  String get inferenceProfileDescriptionLabel => 'Descrição';

  @override
  String get inferenceProfileDesktopOnly => 'Somente área de trabalho';

  @override
  String get inferenceProfileDesktopOnlyDescription =>
      'Disponível apenas em plataformas desktop (por exemplo, para modelos locais)';

  @override
  String inferenceProfileDetailLoadError(String error) {
    return 'Não foi possível carregar o perfil: $error';
  }

  @override
  String get inferenceProfileDetailNotFound => 'Perfil não encontrado';

  @override
  String get inferenceProfileEditTitle => 'Editar perfil';

  @override
  String get inferenceProfileImageGeneration => 'Geração de imagem';

  @override
  String get inferenceProfileImageRecognition => 'Reconhecimento de imagem';

  @override
  String get inferenceProfileModelUnavailable =>
      'Modelo indisponível – seu fornecedor pode ter sido removido';

  @override
  String get inferenceProfileNameLabel => 'Nome do perfil';

  @override
  String get inferenceProfileNameRequired => 'Um nome de perfil é obrigatório';

  @override
  String get inferenceProfilePinnedHostHelper =>
      'Quando definido, apenas este dispositivo executa automaticamente a inferência para entradas de áudio sincronizadas que usam este perfil.';

  @override
  String get inferenceProfilePinnedHostLabel => 'Dispositivo fixado';

  @override
  String get inferenceProfilePinnedHostNoEligibleNodes =>
      'Nenhum dispositivo conhecido anuncia os provedores que este perfil usa. Abre as configurações do nó de sincronização no dispositivo de destino.';

  @override
  String get inferenceProfilePinnedHostNoneHelper =>
      'As entradas de áudio sincronizadas não são transcritas automaticamente quando nenhum dispositivo está fixado.';

  @override
  String get inferenceProfilePinnedHostNoneLabel =>
      'Não fixado (sem acionamento automático)';

  @override
  String get inferenceProfilePinnedHostThisDeviceSuffix => '(este dispositivo)';

  @override
  String get inferenceProfileReadAloud => 'Ler em voz alta';

  @override
  String get inferenceProfileReadAloudHint =>
      'Sem seleção, usa a voz do dispositivo';

  @override
  String get inferenceProfileSelectModel => 'Escolha um modelo…';

  @override
  String get inferenceProfileSelectProfile => 'Escolha um perfil…';

  @override
  String get inferenceProfilesEmpty => 'Ainda não há perfis de inferência';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Análise de imagem';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Análise de imagem (contexto da tarefa)';

  @override
  String inferenceProfileSkillModelRequired(String slotName) {
    return 'Requer que o modelo $slotName seja definido';
  }

  @override
  String get inferenceProfileSkillsSection => 'Habilidades Automatizadas';

  @override
  String get inferenceProfileSkillSummarizeRecording => 'Resumo da gravação';

  @override
  String get inferenceProfileSkillTranscribe => 'Transcrição de áudio';

  @override
  String get inferenceProfileSkillTranscribeTaskContext =>
      'Transcrição (contexto da tarefa)';

  @override
  String inferenceProfileSkillUsesModel(String slotName) {
    return 'Usa o espaço $slotName';
  }

  @override
  String get inferenceProfilesTitle => 'Perfis de inferência';

  @override
  String get inferenceProfileThinkBeforeAnswering =>
      'Pensar antes de responder';

  @override
  String get inferenceProfileThinkBeforeAnsweringDescription =>
      'O modelo analisa primeiro o problema: respostas mais profundas, mas mais lentas e com mais tokens.';

  @override
  String get inferenceProfileThinking => 'Modelo predefinido';

  @override
  String get inferenceProfileThinkingHighEnd => 'Modelo topo de gama';

  @override
  String get inferenceProfileThinkingLevel => 'Nível de pensamento';

  @override
  String get inferenceProfileThinkingRequired =>
      'É necessário um modelo predefinido';

  @override
  String get inferenceProfileTranscription => 'Transcrição';

  @override
  String get inferenceProfileUnavailable => 'Perfil de inferência indisponível';

  @override
  String get inputDataTypeAudioFilesDescription =>
      'Use arquivos de áudio como entrada';

  @override
  String get inputDataTypeAudioFilesName => 'Arquivos de áudio';

  @override
  String get inputDataTypeImagesDescription => 'Use imagens como entrada';

  @override
  String get inputDataTypeImagesName => 'Imagens';

  @override
  String get inputDataTypeTaskDescription => 'Use a tarefa atual como entrada';

  @override
  String get inputDataTypeTaskName => 'Tarefa';

  @override
  String get inputDataTypeTasksListDescription =>
      'Use uma lista de tarefas como entrada';

  @override
  String get inputDataTypeTasksListName => 'Lista de tarefas';

  @override
  String get insightsChartCompareCaption => 'Este período versus o anterior';

  @override
  String get insightsChartCompareCaptionPartial =>
      'Este período até agora versus o anterior';

  @override
  String get insightsChartCompareHint => 'Comparação mostrada na tabela abaixo';

  @override
  String get insightsChartCumulativeCaption =>
      'Executando total ao longo do intervalo';

  @override
  String get insightsChartCumulativeShort =>
      'Ainda não há dias suficientes para um total acumulado';

  @override
  String get insightsChartDailyCaption => 'Hora por dia';

  @override
  String get insightsChartHourlyCaption => 'Tempo por hora';

  @override
  String get insightsChartPerDay => 'Por dia';

  @override
  String get insightsChartPerHour => 'Por hora';

  @override
  String get insightsChartPerWeek => 'Por semana';

  @override
  String get insightsChartRunningTotal => 'Total acumulado';

  @override
  String get insightsChartTitle => 'Tempo por categoria';

  @override
  String get insightsChartWeeklyCaption => 'Tempo por semana';

  @override
  String get insightsChooseFocusCategories => 'Escolha categorias de foco';

  @override
  String get insightsCompare => 'Comparar';

  @override
  String get insightsCompareFullPeriod => 'período completo';

  @override
  String get insightsComparePrevious => 'Anterior';

  @override
  String get insightsCompareSameDays => 'mesmos dias';

  @override
  String get insightsCompareTooltip => 'Compare com o período anterior';

  @override
  String get insightsCompareVs => 'contra';

  @override
  String get insightsDeletedCategory => 'Categoria excluída';

  @override
  String get insightsDeltaNew => 'novo';

  @override
  String get insightsEmptyBody =>
      'O tempo que você acompanha nas entradas e tarefas aparecerá aqui.';

  @override
  String get insightsEmptyChart => 'Não há dados neste intervalo';

  @override
  String get insightsEmptyPreviousPeriod => 'Mostrar o período anterior';

  @override
  String get insightsEmptyShowYear => 'Ver este ano';

  @override
  String get insightsEmptyTitle => 'Nenhum tempo monitorado neste intervalo';

  @override
  String get insightsFocusCategoriesEmpty => 'Nenhuma categoria ativa ainda.';

  @override
  String get insightsFocusCategoriesTitle => 'Categorias de foco';

  @override
  String get insightsKpiFocus => 'FOCO';

  @override
  String get insightsKpiFocusHelp => 'Categorias que estás a acompanhar';

  @override
  String get insightsKpiOther => 'OUTRO';

  @override
  String get insightsKpiOtherHelp => 'Todo o resto';

  @override
  String insightsKpiTopCategory(String category, String share) {
    return 'A maioria em $category · $share';
  }

  @override
  String get insightsKpiTotal => 'TOTAL';

  @override
  String get insightsLoadError =>
      'Não foi possível carregar os dados de horário';

  @override
  String get insightsOtherCategories => 'Outro';

  @override
  String get insightsPartialWeek => 'semana parcial';

  @override
  String get insightsPeriodDay => 'Dia';

  @override
  String get insightsPeriodJump => 'Ir para um encontro';

  @override
  String get insightsPeriodMonth => 'Mês';

  @override
  String get insightsPeriodNext => 'Próximo período';

  @override
  String get insightsPeriodPrevious => 'Período anterior';

  @override
  String get insightsPeriodQuarter => 'Trimestre';

  @override
  String get insightsPeriodToDateSuffix => 'até agora';

  @override
  String get insightsPeriodWeek => 'Semana';

  @override
  String get insightsPeriodYear => 'Ano';

  @override
  String get insightsRangeMonthToDate => 'Este mês até agora';

  @override
  String get insightsRangeMtd => 'Este mês';

  @override
  String get insightsRangeYearToDate => 'Este ano até agora';

  @override
  String get insightsRangeYtd => 'Este ano';

  @override
  String get insightsRefreshError =>
      'Não foi possível atualizar — mostrando os últimos dados carregados';

  @override
  String get insightsTableAvgPerDay => 'MÉDIA/DIA';

  @override
  String get insightsTableCategory => 'CATEGORIA';

  @override
  String get insightsTableCompareNote =>
      'A mudança é em relação ao período anterior';

  @override
  String get insightsTableCurrent => 'ATUAL';

  @override
  String get insightsTableDelta => 'Mudança';

  @override
  String get insightsTablePrevious => 'ANTERIOR';

  @override
  String get insightsTableShare => 'QUOTA';

  @override
  String get insightsTableTotal => 'TOTAL';

  @override
  String get insightsTimeAnalysisTitle => 'Análise de Tempo';

  @override
  String get insightsUncategorized => 'Sem categoria';

  @override
  String get journalCopyImageLabel => 'Copiar imagem';

  @override
  String get journalDateFromLabel => 'Data de:';

  @override
  String get journalDateInvalid => 'Período inválido';

  @override
  String get journalDateLabel => 'Data';

  @override
  String get journalDateNowButton => 'Agora';

  @override
  String get journalDateSaveButton => 'Guardar';

  @override
  String get journalDateTimeRangeTitle => 'Data e hora';

  @override
  String get journalDateToLabel => 'Data até:';

  @override
  String get journalDeleteConfirm => 'Sim, eliminar esta entrada';

  @override
  String get journalDeleteFailed =>
      'Não foi possível eliminar a entrada — tenta novamente';

  @override
  String get journalDeleteHint => 'Eliminar entrada';

  @override
  String get journalDeleteQuestion => 'Queres eliminar esta entrada do diário?';

  @override
  String get journalDurationLabel => 'Duração';

  @override
  String get journalEndDateLabel => 'Data de término';

  @override
  String get journalEndsAnotherDayHint =>
      'Escolha uma data de término separada';

  @override
  String get journalEndsAnotherDayLabel => 'Termina em outro dia';

  @override
  String get journalEndTimeLabel => 'Hora de término';

  @override
  String get journalEntryExpandLabel => 'Expandir entrada';

  @override
  String get journalFilterEntryTypesTitle => 'Tipos de entrada';

  @override
  String get journalFilterFlagged => 'Sinalizado';

  @override
  String get journalFilterPrivate => 'Privado';

  @override
  String get journalFilterShowTitle => 'Mostrar';

  @override
  String get journalFilterStarred => 'Com estrela';

  @override
  String get journalFilterTitle => 'Filtrar diário';

  @override
  String get journalHideLinkHint => 'Ocultar link';

  @override
  String get journalHideMapHint => 'Ocultar mapa';

  @override
  String get journalLinkedEntriesActivityFilterAudio => 'Áudio';

  @override
  String get journalLinkedEntriesActivityFilterCode => 'Código';

  @override
  String get journalLinkedEntriesActivityFilterImages => 'Imagens';

  @override
  String get journalLinkedEntriesActivityFilterTimer => 'Temporizador';

  @override
  String get journalLinkedEntriesActivityFilterVideos => 'Vídeos';

  @override
  String get journalLinkedEntriesFilterModalTitle => 'Filtrar e classificar';

  @override
  String get journalLinkedEntriesShowFlaggedOnly =>
      'Mostrar apenas entradas sinalizadas';

  @override
  String get journalLinkedEntriesShowHidden => 'Mostrar entradas ocultas';

  @override
  String get journalLinkedEntriesSortLabel => 'Ordenar por';

  @override
  String get journalLinkedEntriesSortNewestFirst => 'Mais recentes primeiro';

  @override
  String get journalLinkedEntriesSortOldestFirst => 'Mais antigos primeiro';

  @override
  String get journalLinkedFromLabel => 'Vinculado de:';

  @override
  String get journalLinkFromHint => 'Link de';

  @override
  String get journalLinkToHint => 'Link para';

  @override
  String journalOvernightNextDay(String date) {
    return 'Termina em $date (dia seguinte)';
  }

  @override
  String get journalPrivateTooltip => 'apenas privado';

  @override
  String get journalSearchHint => 'Pesquisar diário...';

  @override
  String get journalSetEndDateTimeNowSemantic =>
      'Defina a data e hora de término para agora';

  @override
  String get journalSetStartDateTimeNowSemantic =>
      'Defina a data e hora de início para agora';

  @override
  String get journalShareHint => 'Compartilhar';

  @override
  String get journalShowLinkHint => 'Mostrar link';

  @override
  String get journalShowMapHint => 'Mostrar mapa';

  @override
  String get journalStartDateLabel => 'Data de início';

  @override
  String get journalStartTimeLabel => 'Hora de início';

  @override
  String get journalTodayButton => 'Hoje';

  @override
  String get journalToggleFlaggedTitle => 'Sinalizado';

  @override
  String get journalTogglePrivateTitle => 'Privado';

  @override
  String get journalToggleStarredTitle => 'Favorito';

  @override
  String get journalUnlinkConfirm => 'Sim, desvincular entrada';

  @override
  String get journalUnlinkHint => 'Desvincular';

  @override
  String get journalUnlinkQuestion =>
      'Tem certeza de que deseja desvincular esta entrada?';

  @override
  String get keyboardCommandActivate => 'Ativar item em foco';

  @override
  String get keyboardCommandCategoryCreation => 'Criação';

  @override
  String get keyboardCommandCategoryEditing => 'Edição';

  @override
  String get keyboardCommandCategoryGeneral => 'Geral';

  @override
  String get keyboardCommandCategoryListsAndControls => 'Listas e controles';

  @override
  String get keyboardCommandCategoryNavigation => 'Navegação';

  @override
  String get keyboardCommandCategoryView => 'Ver';

  @override
  String get keyboardCommandCreateInContext => 'Criar na visualização atual';

  @override
  String get keyboardCommandFocusSearch => 'Pesquisa de foco';

  @override
  String get keyboardCommandMoveDown => 'Mover o item em foco para baixo';

  @override
  String get keyboardCommandMoveUp => 'Mover o item em foco para cima';

  @override
  String keyboardCommandNavigate(String destination) {
    return 'Vá para $destination';
  }

  @override
  String get keyboardCommandNextRegion => 'Focar próximo painel';

  @override
  String get keyboardCommandOpenPalette => 'Abrir paleta de comandos';

  @override
  String get keyboardCommandPageDown => 'Descer uma página';

  @override
  String get keyboardCommandPageUp => 'Subir uma página';

  @override
  String get keyboardCommandPreviousRegion => 'Focar painel anterior';

  @override
  String get keyboardCommandRefresh => 'Atualizar visualização atual';

  @override
  String get keyboardCommandRename => 'Renomear item em foco';

  @override
  String get keyboardCommandSelectFirst => 'Selecione o primeiro item';

  @override
  String get keyboardCommandSelectLast => 'Selecione o último item';

  @override
  String get keyboardCommandSelectNext => 'Selecione o próximo item';

  @override
  String get keyboardCommandSelectPrevious => 'Selecione o item anterior';

  @override
  String get keyboardCommandToggle => 'Alternar item em foco';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyArrowDown => 'Seta para baixo';

  @override
  String get keyboardKeyArrowLeft => 'Seta para a esquerda';

  @override
  String get keyboardKeyArrowRight => 'Seta para a direita';

  @override
  String get keyboardKeyArrowUp => 'Seta para cima';

  @override
  String get keyboardKeyControl => 'Ctrl';

  @override
  String get keyboardKeyDelete => 'Delete';

  @override
  String get keyboardKeyEnd => 'Fim';

  @override
  String get keyboardKeyEnter => 'Enter';

  @override
  String get keyboardKeyEscape => 'Esc';

  @override
  String get keyboardKeyHome => 'Home';

  @override
  String get keyboardKeyMinus => 'Menos';

  @override
  String get keyboardKeyOr => 'ou';

  @override
  String get keyboardKeyPageDown => 'Página para baixo';

  @override
  String get keyboardKeyPageUp => 'Página para cima';

  @override
  String get keyboardKeyPlus => 'Mais';

  @override
  String get keyboardKeyShift => 'Shift';

  @override
  String get keyboardKeySpace => 'Espaço';

  @override
  String get keyboardResizeDividerLabel => 'Redimensionar painéis';

  @override
  String keyboardResizeDividerValue(int value, int min, int max) {
    return 'Redimensionar painéis, $value pixels. Intervalo de $min a $max pixels.';
  }

  @override
  String get keyboardShortcutsNoResults =>
      'Nenhum atalho corresponde à tua pesquisa';

  @override
  String get keyboardShortcutsSearchHint => 'Atalhos de pesquisa…';

  @override
  String get keyboardShortcutsSubtitle =>
      'Cada comando da área de trabalho e sua combinação atual de teclado.';

  @override
  String get keyboardShortcutsTitle => 'Atalhos de teclado';

  @override
  String knowledgeGraphAgeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias atrás',
      one: '1 dia atrás',
    );
    return '$_temp0';
  }

  @override
  String knowledgeGraphAgeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meses atrás',
      one: '1 mês atrás',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeToday => 'hoje';

  @override
  String knowledgeGraphAgeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semanas atrás',
      one: '1 semana atrás',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeYesterday => 'ontem';

  @override
  String get knowledgeGraphBack => 'Voltar';

  @override
  String get knowledgeGraphCloseDetails => 'Fechar detalhes';

  @override
  String get knowledgeGraphDensity => 'Densidade';

  @override
  String get knowledgeGraphDensityBalanced => 'Equilibrada';

  @override
  String get knowledgeGraphDensityCalm => 'Calma';

  @override
  String get knowledgeGraphDensityExplore => 'Explorar';

  @override
  String get knowledgeGraphEmpty => 'Ainda não há links para explorar';

  @override
  String get knowledgeGraphEntryLoadError =>
      'Não foi possível carregar esta entrada';

  @override
  String get knowledgeGraphEntryNotFound => 'Entrada não encontrada';

  @override
  String get knowledgeGraphError =>
      'Não foi possível carregar o gráfico de conhecimento';

  @override
  String get knowledgeGraphFilterCategories => 'Categorias';

  @override
  String get knowledgeGraphFilterRecency => 'Recência';

  @override
  String get knowledgeGraphFilterRelations => 'Relações';

  @override
  String get knowledgeGraphFilters => 'Filtros';

  @override
  String get knowledgeGraphFilterTaskStatus => 'Estado da tarefa';

  @override
  String get knowledgeGraphFilterTypes => 'Tipos';

  @override
  String get knowledgeGraphForward => 'Avançar';

  @override
  String get knowledgeGraphLast30Days => 'Últimos 30 dias';

  @override
  String get knowledgeGraphLast7Days => 'Últimos 7 dias';

  @override
  String get knowledgeGraphLast90Days => 'Últimos 90 dias';

  @override
  String knowledgeGraphLinkedSection(int count) {
    return 'VINCULADO · $count';
  }

  @override
  String get knowledgeGraphMoreBelow => 'Mais abaixo';

  @override
  String get knowledgeGraphMoreLinks => 'mais links';

  @override
  String knowledgeGraphNodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nós',
      one: '1 nó',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphNodeTypeAiSummary => 'Resumo de IA';

  @override
  String get knowledgeGraphNodeTypeAudioNote => 'Nota de áudio';

  @override
  String get knowledgeGraphNodeTypeChecklist => 'Lista de verificação';

  @override
  String get knowledgeGraphNodeTypeChecklistItem =>
      'Item da lista de verificação';

  @override
  String get knowledgeGraphNodeTypeNote => 'Nota';

  @override
  String get knowledgeGraphNodeTypePhoto => 'Foto';

  @override
  String get knowledgeGraphNodeTypeProject => 'Projeto';

  @override
  String get knowledgeGraphNodeTypeRating => 'Avaliação';

  @override
  String get knowledgeGraphNodeTypeTask => 'Tarefa';

  @override
  String get knowledgeGraphOneHop => '1 salto';

  @override
  String get knowledgeGraphOpenDetails => 'Abrir detalhes';

  @override
  String get knowledgeGraphOpenPhoto => 'Ver foto em tela cheia';

  @override
  String knowledgeGraphPhotosSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'FOTOGRAFIAS · $count',
      one: 'FOTOGRAFIA · 1',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphRecenter => 'Recentrador';

  @override
  String get knowledgeGraphRecentToOlder => 'recente → mais antigo';

  @override
  String get knowledgeGraphRelationAiSource => 'Fonte de IA';

  @override
  String get knowledgeGraphRelationAssociation => 'Entrada vinculada';

  @override
  String get knowledgeGraphRelationChecklist => 'lista de verificação';

  @override
  String get knowledgeGraphRelationInProject => 'em projeto';

  @override
  String get knowledgeGraphRelationLinkedTask => 'tarefa vinculada';

  @override
  String get knowledgeGraphRelationNoteLog => 'nota / registro';

  @override
  String get knowledgeGraphRelationRating => 'classificação';

  @override
  String get knowledgeGraphSummarySection => 'RESUMO';

  @override
  String get knowledgeGraphTitle => 'Gráfico de conhecimento';

  @override
  String get knowledgeGraphTooltip => 'Explorar links';

  @override
  String get knowledgeGraphTopologyOverview => 'Visão geral da topologia';

  @override
  String get knowledgeGraphTwoHops => '2 saltos';

  @override
  String get knowledgeGraphViewConnections => 'Ligações';

  @override
  String get knowledgeGraphViewGraph => 'Grafo';

  @override
  String knowledgeGraphWalkHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nós',
      one: '1 node',
    );
    return 'Toque em um nó para caminhar · $_temp0';
  }

  @override
  String get linkBlocksCycleErrorMessage =>
      'Isto criaria um ciclo de bloqueio – escolhe outra tarefa.';

  @override
  String linkCreatedMessage(String relation, String title) {
    return '$relation: $title';
  }

  @override
  String get linkCreatedUndo => 'Desfazer';

  @override
  String get linkCreateFailedMessage =>
      'Não foi possível criar a ligação. Tenta novamente.';

  @override
  String get linkedTaskImageBadge => 'Da tarefa vinculada';

  @override
  String get linkedTasksAdd => 'Adicionar tarefa vinculada';

  @override
  String get linkedTasksAddHint => 'Dê nome a uma nova tarefa ou encontre uma';

  @override
  String get linkedTasksAddTitle => 'Qual é a tarefa?';

  @override
  String linkedTasksAlreadyLinked(String relation) {
    return 'Já vinculada · $relation';
  }

  @override
  String get linkedTasksCreated => 'Criada e vinculada';

  @override
  String linkedTasksCreateNamed(String title) {
    return 'Criar “$title”';
  }

  @override
  String get linkedTasksEdit => 'Editar tarefas vinculadas';

  @override
  String get linkedTasksLinked => 'Vinculada';

  @override
  String get linkedTasksLinkHeading => 'Vincular uma que você já tem';

  @override
  String get linkedTasksMoreRelations => 'Mais…';

  @override
  String get linkedTasksOrLinkHeading => 'Ou vincule uma que você já tem';

  @override
  String get linkedTasksRelationQuestion => 'Qual é a relação?';

  @override
  String get linkedTasksRemove => 'Remover vínculo';

  @override
  String get linkedTasksRemoved => 'Vínculo removido';

  @override
  String linkedTasksShowAll(int count) {
    return 'Mostrar todas as $count';
  }

  @override
  String get linkedTasksTitle => 'Tarefas Vinculadas';

  @override
  String get linkPhraseBasic => 'Relacionada';

  @override
  String get linkPhraseBlocksInverse => 'Bloqueada por';

  @override
  String get linkPhraseBlocksPrimary => 'Bloqueia';

  @override
  String get linkPhraseDuplicatesInverse => 'Duplicada por';

  @override
  String get linkPhraseDuplicatesPrimary => 'Duplica';

  @override
  String get linkPhraseFixesInverse => 'Corrigida por';

  @override
  String get linkPhraseFixesPrimary => 'Corrige';

  @override
  String get linkPhraseFollowsUpInverse => 'Continuação';

  @override
  String get linkPhraseFollowsUpPrimary => 'Dá seguimento a';

  @override
  String get linkPhraseSupersedesInverse => 'Substituída por';

  @override
  String get linkPhraseSupersedesPrimary => 'Substitui';

  @override
  String get linkSentenceBasic => 'Elas só estão relacionadas';

  @override
  String get linkSentenceBlocksInverse =>
      'Precisa ser feita antes desta tarefa';

  @override
  String get linkSentenceBlocksPrimary =>
      'Esta tarefa precisa ser feita antes dela';

  @override
  String get linkSentenceDuplicatesInverse => 'É uma duplicata desta tarefa';

  @override
  String get linkSentenceDuplicatesPrimary =>
      'Esta tarefa é uma duplicata dela';

  @override
  String get linkSentenceFixesInverse => 'Ela corrige esta tarefa';

  @override
  String get linkSentenceFixesPrimary => 'Esta tarefa a corrige';

  @override
  String get linkSentenceFollowsUpInverse => 'Vem depois desta tarefa';

  @override
  String get linkSentenceFollowsUpPrimary => 'Esta tarefa vem depois dela';

  @override
  String get linkSentenceSupersedesInverse => 'Ela substitui esta tarefa';

  @override
  String get linkSentenceSupersedesPrimary => 'Esta tarefa a substitui';

  @override
  String linkSummaryBasic(Object target) {
    return 'Esta tarefa relaciona-se com $target';
  }

  @override
  String linkSummaryBlocksInverse(Object target) {
    return 'Esta tarefa está bloqueada por $target';
  }

  @override
  String linkSummaryBlocksPrimary(Object target) {
    return 'Esta tarefa bloqueia $target';
  }

  @override
  String linkSummaryDuplicatesInverse(Object target) {
    return 'Esta tarefa está duplicada por $target';
  }

  @override
  String linkSummaryDuplicatesPrimary(Object target) {
    return 'Esta tarefa duplica $target';
  }

  @override
  String linkSummaryFixesInverse(Object target) {
    return 'Esta tarefa está corrigida por $target';
  }

  @override
  String linkSummaryFixesPrimary(Object target) {
    return 'Esta tarefa corrige $target';
  }

  @override
  String linkSummaryFollowsUpInverse(Object target) {
    return 'Esta tarefa tem como seguimento $target';
  }

  @override
  String linkSummaryFollowsUpPrimary(Object target) {
    return 'Esta tarefa dá seguimento a $target';
  }

  @override
  String get linkSummaryNewTaskBasic =>
      'Esta tarefa relaciona-se com a nova tarefa';

  @override
  String get linkSummaryNewTaskBlocksInverse =>
      'A nova tarefa bloqueia esta tarefa';

  @override
  String get linkSummaryNewTaskBlocksPrimary =>
      'Esta tarefa bloqueia a nova tarefa';

  @override
  String get linkSummaryNewTaskDuplicatesInverse =>
      'A nova tarefa duplica esta tarefa';

  @override
  String get linkSummaryNewTaskDuplicatesPrimary =>
      'Esta tarefa duplica a nova tarefa';

  @override
  String get linkSummaryNewTaskFixesInverse =>
      'A nova tarefa corrige esta tarefa';

  @override
  String get linkSummaryNewTaskFixesPrimary =>
      'Esta tarefa corrige a nova tarefa';

  @override
  String get linkSummaryNewTaskFollowsUpInverse =>
      'A nova tarefa dá seguimento a esta tarefa';

  @override
  String get linkSummaryNewTaskFollowsUpPrimary =>
      'Esta tarefa dá seguimento à nova tarefa';

  @override
  String get linkSummaryNewTaskSupersedesInverse =>
      'A nova tarefa substitui esta tarefa';

  @override
  String get linkSummaryNewTaskSupersedesPrimary =>
      'Esta tarefa substitui a nova tarefa';

  @override
  String linkSummarySupersedesInverse(Object target) {
    return 'Esta tarefa está substituída por $target';
  }

  @override
  String linkSummarySupersedesPrimary(Object target) {
    return 'Esta tarefa substitui $target';
  }

  @override
  String listenEpisodeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString episódios',
      one: '1 episódio',
      zero: '0 episódios',
    );
    return '$_temp0';
  }

  @override
  String get listenOpenInSpotify => 'Abrir no Spotify';

  @override
  String listenPlayedFor(String duration) {
    return 'Ouvido durante $duration';
  }

  @override
  String listenSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString músicas',
      one: '1 música',
      zero: '0 músicas',
    );
    return '$_temp0';
  }

  @override
  String get listPaneHideTooltip => 'Ocultar lista';

  @override
  String get listPaneShowTooltip => 'Mostrar lista';

  @override
  String get lockdownMenuActiveHeader => 'Limitado';

  @override
  String get lockdownMenuClear => 'Sair do modo limitado';

  @override
  String get lockdownMenuHeader => 'Limitar a uma categoria';

  @override
  String get lockdownMenuNoCategories => 'Ainda não há categorias';

  @override
  String get lockdownMenuSemanticsLabel => 'Menu do modo limitado';

  @override
  String get logbookEmptyHint =>
      'Cria a tua primeira entrada para começar o diário.';

  @override
  String get logbookEmptyTitle => 'O teu diário está vazio';

  @override
  String get logbookNewEntriesHint => 'As novas entradas abrem aqui.';

  @override
  String get logbookNoMatchesHint =>
      'Ajusta a pesquisa ou os filtros para ver mais.';

  @override
  String get logbookNoMatchesTitle => 'Nenhuma entrada corresponde';

  @override
  String get loggingDomainAgentRuntime => 'Tempo de execução do agente';

  @override
  String get loggingDomainAgentWorkflow => 'Fluxo de trabalho do agente';

  @override
  String get loggingDomainAi => 'IA';

  @override
  String get loggingDomainCalendar => 'Calendário e horário';

  @override
  String get loggingDomainChat => 'Conversa';

  @override
  String get loggingDomainDailyOs => 'Daily OS';

  @override
  String get loggingDomainDatabase => 'Base de dados';

  @override
  String get loggingDomainGeneral => 'Geral';

  @override
  String get loggingDomainHabits => 'Hábitos';

  @override
  String get loggingDomainHealth => 'Saúde';

  @override
  String get loggingDomainLabels => 'Etiquetas';

  @override
  String get loggingDomainLocation => 'Localização';

  @override
  String get loggingDomainNavigation => 'Navegação';

  @override
  String get loggingDomainNotifications => 'Notificações';

  @override
  String get loggingDomainOnboarding => 'Integração e FTUE';

  @override
  String get loggingDomainPersistence => 'Persistência';

  @override
  String get loggingDomainRatings => 'Avaliações';

  @override
  String get loggingDomainScreenshots => 'Capturas de ecrã';

  @override
  String get loggingDomainSettings => 'Definições';

  @override
  String get loggingDomainSpeech => 'Fala e áudio';

  @override
  String get loggingDomainSync => 'Sincronização';

  @override
  String get loggingDomainTasks => 'Tarefas e listas de verificação';

  @override
  String get loggingDomainTheming => 'Tema';

  @override
  String get loggingDomainWhatsNew => 'O que há de novo';

  @override
  String get maintenanceCheckIntegrity =>
      'Verificar integridade do banco de dados';

  @override
  String get maintenanceCheckIntegrityDescription =>
      'Verifica se os arquivos do banco de dados estão íntegros';

  @override
  String maintenanceCheckIntegrityFailed(String databases) {
    return 'Problemas encontrados em: $databases.';
  }

  @override
  String maintenanceCheckIntegrityOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Os $count bancos de dados estão íntegros.',
      one: 'O banco de dados está íntegro.',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfill => 'Preenchimento completo';

  @override
  String maintenanceDeepBackfillComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registos listados para os teus outros dispositivos',
      one: '1 registo listado para os teus outros dispositivos',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfillConfirm => 'Sim, iniciar';

  @override
  String get maintenanceDeepBackfillDescription =>
      'Compara todos os registos com os teus outros dispositivos e preenche as falhas';

  @override
  String get maintenanceDeepBackfillMessage =>
      'Isto envia aos teus outros dispositivos uma lista de todos os registos deste dispositivo, incluindo os eliminados. Cada um compara-a com os seus próprios registos, pede o que lhe falta e devolve o que falta a este dispositivo. Os teus outros dispositivos precisam de estar online para responder.';

  @override
  String maintenanceDeepBackfillProgress(int advertised, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'registos listados',
      one: 'registo listado',
    );
    return '$advertised de $total $_temp0';
  }

  @override
  String get maintenanceDeleteAgentDb => 'Excluir banco de dados de agentes';

  @override
  String get maintenanceDeleteAgentDbDescription =>
      'Exclua o banco de dados de agentes e reinicie o aplicativo';

  @override
  String get maintenanceDeleteDatabaseConfirm => 'Sim, excluir banco de dados';

  @override
  String maintenanceDeleteDatabaseQuestion(String databaseName) {
    return 'Tem certeza de que deseja excluir o banco de dados $databaseName?';
  }

  @override
  String get maintenanceDeleteEditorDb => 'Excluir banco de dados do editor';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Excluir banco de dados de rascunhos do editor';

  @override
  String get maintenanceDeleteSyncDb =>
      'Excluir banco de dados de sincronização';

  @override
  String get maintenanceDeleteSyncDbDescription =>
      'Excluir banco de dados de sincronização';

  @override
  String get maintenanceGenerateEmbeddings => 'Gerar incorporações';

  @override
  String get maintenanceGenerateEmbeddingsCategories => 'Categorias';

  @override
  String get maintenanceGenerateEmbeddingsConfirm => 'Sim, gerar';

  @override
  String get maintenanceGenerateEmbeddingsDescription =>
      'Gere embeddings para entradas em categorias selecionadas';

  @override
  String maintenanceGenerateEmbeddingsProgress(
    int processed,
    int total,
    int embedded,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$processed / $total entradas ($embedded incorporado)',
      one: '$processed / $total entrada ($embedded incorporado)',
    );
    return '$_temp0';
  }

  @override
  String get maintenancePopulatePhaseAgentEntities =>
      'Entidades agentes de processamento...';

  @override
  String get maintenancePopulatePhaseAgentLinks =>
      'Processando links de agente...';

  @override
  String get maintenancePopulatePhaseJournal =>
      'Processando lançamentos contábeis manuais...';

  @override
  String get maintenancePopulatePhaseLinks => 'Processando links de entrada...';

  @override
  String get maintenancePopulateSequenceLog =>
      'Preencher log de sequência de sincronização';

  @override
  String maintenancePopulateSequenceLogComplete(int count) {
    return '$count entradas indexadas';
  }

  @override
  String get maintenancePopulateSequenceLogConfirm => 'Sim, preencher';

  @override
  String get maintenancePopulateSequenceLogDescription =>
      'Indexar entradas existentes para suporte de preenchimento';

  @override
  String get maintenancePopulateSequenceLogMessage =>
      'Isso verificará todas as entradas do diário e as adicionará ao log da sequência de sincronização. Isso permite respostas de preenchimento para entradas criadas antes da adição desse recurso.';

  @override
  String get maintenancePurgeDeleted => 'Limpar itens excluídos';

  @override
  String get maintenancePurgeDeletedConfirm => 'Sim, limpe tudo';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Limpar todos os itens excluídos permanentemente';

  @override
  String get maintenancePurgeDeletedMessage =>
      'Tem certeza de que deseja limpar todos os itens excluídos? Esta ação não pode ser desfeita.';

  @override
  String get maintenancePurgeSentOutbox =>
      'Limpar itens antigos enviados da caixa de saída';

  @override
  String get maintenancePurgeSentOutboxConfirm => 'Sim, purgar';

  @override
  String get maintenancePurgeSentOutboxDescription =>
      'Exclua linhas da caixa de saída enviadas com mais de 7 dias e recupere o disco';

  @override
  String get maintenancePurgeSentOutboxQuestion =>
      'Limpar itens da caixa de saída enviados há mais de 7 dias? Isso exclui linhas já enviadas em partes e executa VACUUM para recuperar o disco. Os itens pendentes e com erro são mantidos.';

  @override
  String get maintenanceRecreateFts5 => 'Recrie o índice de texto completo';

  @override
  String get maintenanceRecreateFts5Confirm => 'Sim, recriar índice';

  @override
  String get maintenanceRecreateFts5Description =>
      'Recrie o índice de pesquisa de texto completo';

  @override
  String get maintenanceRecreateFts5Message =>
      'Tem certeza de que deseja recriar o índice de texto completo? Isso pode levar algum tempo.';

  @override
  String get maintenanceRepairScreenshotPaths =>
      'Reparar armazenamento de capturas de ecrã';

  @override
  String get maintenanceRepairScreenshotPathsDescription =>
      'Move as capturas de ecrã guardadas por versões anteriores para a pasta correta, para que a análise de imagens por IA consiga lê-las.';

  @override
  String maintenanceRepairScreenshotPathsResult(
    int repaired,
    int missing,
    int conflicts,
    int failed,
  ) {
    return 'Reparação de capturas concluída: $repaired corrigidas, $missing em falta, $conflicts conflitos, $failed falharam.';
  }

  @override
  String get maintenanceRestoreMissingSleep => 'Restaurar o sono em falta';

  @override
  String get maintenanceRestoreMissingSleepDescription =>
      'Reconstrói o sono leve de noites passadas, que uma versão anterior deixava de fora do gráfico A dormir.';

  @override
  String maintenanceRestoreMissingSleepResult(
    int created,
    int scanned,
    int failed,
  ) {
    return 'Sono restaurado: $created adicionadas de $scanned verificadas, $failed falharam.';
  }

  @override
  String get maintenanceReSync => 'Histórico de mensagens';

  @override
  String get maintenanceReSyncAgentEntities => 'Entidades de agente';

  @override
  String get maintenanceReSyncAgentLinks => 'Links de agente';

  @override
  String get maintenanceReSyncCompleteDescription =>
      'Seus outros dispositivos vão recebê-las quando a sincronização estiver em dia.';

  @override
  String get maintenanceReSyncCompleteTitle => 'Mensagens em fila';

  @override
  String get maintenanceReSyncCustom => 'Personalizado';

  @override
  String get maintenanceReSyncDescription =>
      'Coloque mensagens na fila para seus outros dispositivos';

  @override
  String get maintenanceReSyncEntityTypes => 'Tipos de entidade';

  @override
  String get maintenanceReSyncEverything => 'Tudo';

  @override
  String get maintenanceReSyncFailed =>
      'Não foi possível colocar as mensagens em fila. Tente novamente.';

  @override
  String get maintenanceReSyncInvalidRange =>
      'O início deve ser anterior ao fim';

  @override
  String get maintenanceReSyncJournalEntities => 'Entidades de diário';

  @override
  String get maintenanceReSyncLast30Days => 'Últimos 30 dias';

  @override
  String maintenanceReSyncPartialDescription(int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: 'Falharam $failed itens. Tenta novamente apenas esses itens.',
      one: 'Falhou 1 item. Tenta novamente apenas esse item.',
    );
    return '$_temp0';
  }

  @override
  String maintenanceReSyncPartialTitle(int succeeded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'mensagens',
      one: 'mensagem',
    );
    return '$succeeded de $total $_temp0 em fila';
  }

  @override
  String get maintenanceReSyncRetryFailed =>
      'Tentar novamente os itens com falha';

  @override
  String get maintenanceReSyncSelectAtLeastOne =>
      'Selecione pelo menos um tipo de entidade';

  @override
  String get maintenanceReSyncSending => 'Preparando mensagens';

  @override
  String get maintenanceReSyncStart => 'Começar';

  @override
  String get maintenanceSyncDefinitions =>
      'Sincronize mensuráveis, painéis, hábitos, categorias, configurações de IA';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Sincronize mensuráveis, painéis, hábitos, categorias e configurações de IA';

  @override
  String markdownRemoteImageBlocked(String host) {
    return 'Imagem de $host não carregada';
  }

  @override
  String get matrixStatsConflicts => 'Conflitos';

  @override
  String get matrixStatsCopyDiagnostics => 'Copiar diagnósticos';

  @override
  String get matrixStatsCopyDiagnosticsTooltip =>
      'Copie os diagnósticos de sincronização para a área de transferência';

  @override
  String get matrixStatsDbApplied => 'BD aplicado';

  @override
  String get matrixStatsDbApply => 'Aplicar BD';

  @override
  String get matrixStatsDbIgnoredVectorClock => 'BD ignorado (VectorClock)';

  @override
  String get matrixStatsDbMissingBase => 'BD sem base';

  @override
  String matrixStatsDbMissingBaseValue(Object count) {
    return 'BD sem base: $count';
  }

  @override
  String get matrixStatsDiagnostics => 'Diagnósticos';

  @override
  String matrixStatsDroppedByType(Object type) {
    return 'Descartado ($type)';
  }

  @override
  String get matrixStatsEntryLinkNoops => 'Operações sem efeito de EntryLink';

  @override
  String get matrixStatsForceRescan => 'Forçar nova verificação';

  @override
  String get matrixStatsForceRescanTooltip =>
      'Force uma nova verificação e atualize agora';

  @override
  String get matrixStatsLastIgnored => 'Últimos ignorados:';

  @override
  String get matrixStatsLegendTooltip =>
      'Legenda:\n• dbApplied = linhas gravadas no banco de dados\n• dbIgnoredByVectorClock = dados recebidos mais antigos ou idênticos ignorados pelo banco de dados\n• conflictsCreated = relógios vetoriais simultâneos registrados\n• dbMissingBase = ignorado enquanto se espera uma dependência ausente\n• dbEntryLinkNoop = vínculo já existe, nada gravado\n• droppedByType.<type> = descartes por tipo após novas tentativas ou ao ignorar mensagens antigas\n• queueActive = eventos recebidos ainda por aplicar\n• signalConnectivity = impulsos de sincronização após a conexão voltar';

  @override
  String get matrixStatsQueueActive => 'Fila (ativa)';

  @override
  String get matrixStatsRefresh => 'Atualizar';

  @override
  String get matrixStatsRefreshDiagnosticsTooltip => 'Atualizar diagnósticos';

  @override
  String get matrixStatsRetryNow => 'Tentar novamente agora';

  @override
  String get matrixStatsRetryNowTooltip =>
      'Tente novamente as falhas pendentes agora';

  @override
  String get matrixStatsSignals => 'Sinais';

  @override
  String get matrixStatsSignalsConnectivity => 'Sinais (conectividade)';

  @override
  String get matrixStatsTopKpis => 'Principais KPIs';

  @override
  String get measurableChoiceNotFound => 'Opção removida';

  @override
  String get measurableDeleteConfirm => 'Sim, excluir este mensurável';

  @override
  String get measurableDeleteQuestion =>
      'Deseja excluir este tipo de dados mensuráveis?';

  @override
  String get measurableNotFound => 'Mensurável não encontrado';

  @override
  String get measurementChoicePrompt => 'Escolha uma';

  @override
  String measurementChoiceSelectSemantic(String title) {
    return 'Selecionar $title';
  }

  @override
  String get measurementCommentHint => 'Adicione uma nota (opcional)';

  @override
  String get measurementCommentSemantic => 'Comentário, opcional';

  @override
  String measurementObservedAtChangeSemantic(String dateTime) {
    return 'Observado em $dateTime. Alterar data e hora.';
  }

  @override
  String get measurementQuickAddLabel => 'Registo rápido';

  @override
  String measurementQuickLogSemantic(String value) {
    return 'Registrar $value imediatamente';
  }

  @override
  String get measurementSaveError =>
      'Não foi possível salvar esta medida. Tente novamente.';

  @override
  String get measurementSetObservedAtNowSemantic =>
      'Definir data e hora observadas para agora';

  @override
  String get measurementTimeLabel => 'Hora';

  @override
  String measurementValueSemantic(String measurable) {
    return 'Valor para $measurable';
  }

  @override
  String get mediaShowInFileExplorerAction =>
      'Mostrar no Explorador de Arquivos';

  @override
  String get mediaShowInFilesAction => 'Mostrar em arquivos';

  @override
  String get mediaShowInFinderAction => 'Mostrar no Finder';

  @override
  String get medicationChoose => 'Escolher na app Saúde';

  @override
  String get medicationDose => 'Dose diária habitual';

  @override
  String get medicationFailed =>
      'Não foi possível ler os medicamentos. Tenta de novo.';

  @override
  String get medicationHelp =>
      'Escolhe os medicamentos deste hábito e define a dose habitual. O hábito fica marcado quando todos tiverem sido tomados nesse dia.';

  @override
  String get medicationNone =>
      'O Lotti ainda não vê medicamentos. Escolhe na app Saúde quais pode ler.';

  @override
  String get medicationTitle => 'Medicamentos da app Saúde da Apple';

  @override
  String get modalityAudioDescription =>
      'Capacidades de processamento de áudio';

  @override
  String get modalityAudioName => 'Áudio';

  @override
  String get modalityImageDescription =>
      'Capacidades de processamento de imagem';

  @override
  String get modalityImageName => 'Imagem';

  @override
  String get modalityTextDescription =>
      'Conteúdo e processamento baseado em texto';

  @override
  String get modalityTextName => 'Texto';

  @override
  String get modelAddPageTitle => 'Adicionar modelo';

  @override
  String get modelChoiceAnswerer => 'Quem responde?';

  @override
  String modelChoiceAnswers(String model) {
    return '$model responde';
  }

  @override
  String get modelChoiceInTheCloud => 'Na nuvem';

  @override
  String get modelChoiceOnThisDevice => 'Neste dispositivo';

  @override
  String get modelChoiceRunsHere => 'corre neste dispositivo';

  @override
  String modelChoiceSentTo(String provider) {
    return 'enviado para $provider';
  }

  @override
  String get modelChoiceUsual => 'o teu modelo habitual';

  @override
  String get modelChoiceWriter => 'Quem escreve?';

  @override
  String get modelEditBackTooltip => 'Voltar';

  @override
  String get modelEditDescriptionHint => 'Descreva este modelo';

  @override
  String get modelEditDescriptionLabel => 'Descrição';

  @override
  String get modelEditDisplayNameHint => 'Um nome amigável para este modelo';

  @override
  String get modelEditDisplayNameLabel => 'Nome de exibição';

  @override
  String get modelEditFunctionCallingDescription =>
      'Este modelo suporta chamadas de funções e ferramentas.';

  @override
  String get modelEditFunctionCallingLabel => 'Chamada de função';

  @override
  String get modelEditGeminiThinkingModeLabel => 'Modo de pensamento do Gemini';

  @override
  String get modelEditInputModalitiesHint => 'Selecione os tipos de entrada';

  @override
  String get modelEditInputModalitiesLabel => 'Modalidades de entrada';

  @override
  String get modelEditLoadError => 'Falha ao carregar a configuração do modelo';

  @override
  String get modelEditMaxTokensHint =>
      'Opcional – deixe em branco para ilimitado';

  @override
  String get modelEditMaxTokensLabel => 'Máximo de tokens de conclusão';

  @override
  String get modelEditModalityNoneSelected => 'Nenhum selecionado';

  @override
  String get modelEditOutputModalitiesHint => 'Selecione os tipos de saída';

  @override
  String get modelEditOutputModalitiesLabel => 'Modalidades de saída';

  @override
  String get modelEditPageTitle => 'Editar modelo';

  @override
  String get modelEditProviderHint => 'Selecione um provedor';

  @override
  String get modelEditProviderLabel => 'Provedor';

  @override
  String get modelEditProviderModelIdHint => 'por exemplo gpt-4-turbo';

  @override
  String get modelEditProviderModelIdLabel => 'ID do modelo do provedor';

  @override
  String get modelEditReasoningDescription =>
      'Este modelo pode pensar antes de responder. Nos modelos suportados, escolhes no perfil quanto pensa.';

  @override
  String get modelEditReasoningLabel => 'Capaz de pensar';

  @override
  String get modelEditSectionCapabilities => 'Capacidades';

  @override
  String get modelEditSectionIdentity => 'Identidade';

  @override
  String modelManagementSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 's',
      one: '',
    );
    return '$count modelo$_temp0 selecionado';
  }

  @override
  String get momentAnswerHint => 'Leva o tempo que precisares';

  @override
  String get momentAnswerLabel => 'A tua resposta';

  @override
  String get momentAnswerNotSaved => 'A tua resposta não está guardada.';

  @override
  String get momentAnswerSave => 'Guardar entrada';

  @override
  String momentMissingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Não foi possível adicionar $count pessoas',
      one: 'Não foi possível adicionar 1 pessoa',
    );
    return '$_temp0';
  }

  @override
  String momentMissingPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Não foi possível adicionar $count fotos ou vídeos',
      one: 'Não foi possível adicionar 1 foto ou vídeo',
    );
    return '$_temp0';
  }

  @override
  String momentNoteMood(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'veryUnpleasant': 'muito desagradável',
        'unpleasant': 'desagradável',
        'slightlyUnpleasant': 'um pouco desagradável',
        'slightlyPleasant': 'um pouco agradável',
        'pleasant': 'agradável',
        'veryPleasant': 'muito agradável',
        'other': 'neutro',
      },
    );
    return 'Humor: $_temp0';
  }

  @override
  String momentNotePlace(String places) {
    return 'Lugar: $places';
  }

  @override
  String get momentNotesLabel => 'Queres acrescentar algo?';

  @override
  String momentNoteSteps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString passos',
      one: '1 passo',
    );
    return '$_temp0';
  }

  @override
  String momentNoteWith(String names) {
    return 'Com: $names';
  }

  @override
  String get momentNoteWorkout => 'Treino';

  @override
  String get momentNotSaved => 'O rascunho não está guardado.';

  @override
  String momentPhotoRemove(int number) {
    return 'Retirar a foto $number';
  }

  @override
  String get momentPick => 'Escolher um momento';

  @override
  String get momentPickFailed => 'Não foi possível abrir as sugestões';

  @override
  String get momentPickHint =>
      'Das sugestões de diário da Apple. O Lotti só vê o que escolheres.';

  @override
  String get momentPicturesTitle => 'Fotos e vídeos';

  @override
  String get momentPlaceOnMap => 'Um lugar no mapa';

  @override
  String get momentPlaceRemove => 'Retirar o lugar';

  @override
  String get momentQuestionTitle => 'Uma pergunta para ti';

  @override
  String get momentReopen => 'Reabrir';

  @override
  String momentSaving(int number, int total) {
    return 'A adicionar $number de $total';
  }

  @override
  String momentVideoRemove(int number) {
    return 'Retirar o vídeo $number';
  }

  @override
  String get momentWhoIsComing => 'Quem vem?';

  @override
  String get multiSelectAddButton => 'Adicionar';

  @override
  String multiSelectAddButtonWithCount(int count) {
    return 'Adicionar ($count)';
  }

  @override
  String get multiSelectNoItemsFound => 'Nenhum item encontrado';

  @override
  String get navSidebarCloseLabel => 'Fechar navegação';

  @override
  String get navSidebarManualBrowserHint => 'Abre no teu navegador';

  @override
  String get navSidebarManualLabel => 'Manual';

  @override
  String get navSidebarOpenLabel => 'Abrir navegação';

  @override
  String get navSidebarRecentsClear => 'Limpar';

  @override
  String get navSidebarRecentsClearSemantics => 'Limpar pesquisas recentes';

  @override
  String navSidebarRecentSearchSemantics(String destination, String query) {
    return 'Pesquisar $query em $destination';
  }

  @override
  String get navSidebarRecentsTitle => 'Recentes';

  @override
  String get navTabTitleCalendar => 'DailyOS';

  @override
  String get navTabTitleEvents => 'Eventos';

  @override
  String get navTabTitleGoals => 'Objetivos';

  @override
  String get navTabTitleHabits => 'Hábitos';

  @override
  String get navTabTitleInsights => 'Análises';

  @override
  String get navTabTitleJournal => 'Diário de bordo';

  @override
  String get navTabTitlePeople => 'Pessoas';

  @override
  String get navTabTitleProjects => 'Projetos';

  @override
  String get navTabTitleSettings => 'Configurações';

  @override
  String get navTabTitleTasks => 'Tarefas';

  @override
  String get nestedAiResponsesLoadFailed =>
      'Os resultados de IA desta entrada não foram carregados.';

  @override
  String get noDefaultLanguage => 'Nenhum idioma padrão';

  @override
  String get noTasksFound => 'Nenhuma tarefa encontrada';

  @override
  String get noTasksToLink => 'Nenhuma tarefa disponível para vincular';

  @override
  String get notificationBellEmptySemantics =>
      'Notificações, sem alertas não lidos';

  @override
  String get notificationBellTooltip => 'Notificações';

  @override
  String notificationBellUnseenSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'alerts',
      one: 'alert',
    );
    return 'Notificações, $count não lidas $_temp0';
  }

  @override
  String get notificationBellVoiceNotesSemantics =>
      'Notificações, notas de voz à espera';

  @override
  String get notificationChannelRemindersDescription =>
      'Lembretes de contacto, lembretes de hábitos e avisos do Lotti.';

  @override
  String get notificationChannelRemindersName => 'Lembretes';

  @override
  String get notificationInboxDismiss => 'Ignorar notificação';

  @override
  String get notificationInboxEmpty => 'Vocês estão todos em dia.';

  @override
  String get notificationInboxError =>
      'Não foi possível carregar as notificações.';

  @override
  String get notificationInboxTitle => 'Notificações';

  @override
  String get notificationSuggestionAttentionBodyFallback =>
      'Abre a tarefa para revisar.';

  @override
  String notificationSuggestionAttentionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sugestões precisam de sua atenção',
      one: '1 sugestão precisa de sua atenção',
    );
    return '$_temp0';
  }

  @override
  String get nudgeBannerDismissForDay => 'Ocultar por hoje';

  @override
  String nudgeBannerDockPageLabel(int index, int count) {
    return 'Mostrar banner $index de $count';
  }

  @override
  String get nudgeBannerRateLabel => 'Avaliar';

  @override
  String get nudgeBannerRateTooltip => 'Avaliar este banner';

  @override
  String get nudgeBannerRatingSkip => 'Ignorar';

  @override
  String get nudgeBannerRatingTitle => 'O que achaste deste banner?';

  @override
  String get nudgeBannerSnoozeEightHours => '8 horas';

  @override
  String get nudgeBannerSnoozeLabel => 'Adiar';

  @override
  String get nudgeBannerSnoozeOneHour => '1 hora';

  @override
  String get nudgeBannerSnoozePrompt => 'Quando deve voltar a aparecer?';

  @override
  String get nudgeBannerSnoozeSixHours => '6 horas';

  @override
  String get nudgeBannerSnoozeThreeHours => '3 horas';

  @override
  String get nudgeBannerSnoozeTitle => 'Adiar banner';

  @override
  String get onboardingApiKeyConnecting => 'Conectando…';

  @override
  String get onboardingApiKeyEnterKeyHint =>
      'Insira uma chave válida para continuar.';

  @override
  String get onboardingApiKeyError =>
      'Não foi possível conectar. Verifique sua chave e tente novamente.';

  @override
  String get onboardingApiKeyField => 'Chave de API';

  @override
  String get onboardingApiKeyGetKeyAt => 'Obtenha uma chave em';

  @override
  String get onboardingApiKeyHide => 'Ocultar chave';

  @override
  String get onboardingApiKeyInvalid =>
      'Essa chave foi rejeitada. Verifique novamente e cole novamente.';

  @override
  String get onboardingApiKeyLocalNote =>
      'Funciona no seu dispositivo – sem necessidade de chave.';

  @override
  String get onboardingApiKeyLocalTitle =>
      'Deixa-me encontrá-lo no teu dispositivo.';

  @override
  String get onboardingApiKeyNoKeyHelp =>
      'Novo aqui? Faça login, crie uma chave de API e cole-a – grátis para começar.';

  @override
  String get onboardingApiKeyProviderCaption => 'O teu fornecedor';

  @override
  String get onboardingApiKeyReveal => 'Mostrar chave';

  @override
  String get onboardingApiKeyTitle => 'Cola a tua chave de API';

  @override
  String onboardingApiKeyUnreachable(String providerName) {
    return 'Não foi possível entrar em contato com $providerName. Verifique a chave ou sua conexão e tente novamente.';
  }

  @override
  String get onboardingApiKeyVerifiedText =>
      'Continua e eu trato de configurar tudo.';

  @override
  String get onboardingApiKeyVerifiedTitle => 'Funciona';

  @override
  String get onboardingApiKeyVerifying => 'Verificando…';

  @override
  String get onboardingCaptureThinking =>
      'A transformar as tuas palavras numa tarefa…';

  @override
  String get onboardingCategoryAddOwn => 'Adiciona a tua';

  @override
  String get onboardingCategoryContinue => 'Continuar';

  @override
  String get onboardingCategoryExplanation =>
      'Cada área da tua vida tem o seu próprio espaço.';

  @override
  String get onboardingCategoryFamily => 'Família';

  @override
  String get onboardingCategoryFitness => 'Fitness';

  @override
  String get onboardingCategoryFriends => 'Amigos';

  @override
  String get onboardingCategoryPickOne =>
      'Escolhe pelo menos uma área para continuar.';

  @override
  String get onboardingCategoryResolution => 'Fazer uma resolução';

  @override
  String get onboardingCategoryTitle => 'Onde deve trabalhar a tua IA?';

  @override
  String get onboardingCategoryWhy => 'Por que áreas?';

  @override
  String onboardingCategoryWhyDetail(String provider) {
    return 'Cada área pode usar sua própria IA. $provider fornecerá energia às áreas que você escolher aqui. Mais tarde, você poderá atribuir IAs diferentes a áreas diferentes.';
  }

  @override
  String get onboardingCategoryWork => 'Trabalho';

  @override
  String get onboardingCompanionGreeting => 'Olá! Chamo-me Lotti.';

  @override
  String get onboardingCompanionOneKey =>
      'Diz-me o que tens em mente e eu transformo isso num plano. Só preciso de uma chave.';

  @override
  String onboardingConnectContinueWith(String provider) {
    return 'Continuar com $provider';
  }

  @override
  String get onboardingConnectGeminiName => 'Gemini';

  @override
  String get onboardingConnectGeminiTagline => 'Estados Unidos';

  @override
  String get onboardingConnectGuide =>
      'Eu escolheria a Mistral: com essa única chave consigo pensar, transcrever o que dizes e ler-te em voz alta.';

  @override
  String get onboardingConnectHideOtherProviders =>
      'Ocultar outros fornecedores';

  @override
  String get onboardingConnectKeyNote =>
      'Uma chave é uma espécie de palavra-passe para um serviço de IA.';

  @override
  String get onboardingConnectMistralName => 'Mistral';

  @override
  String get onboardingConnectMistralPitch =>
      'Uma chave para raciocínio, transcrição e voz · servidores na UE';

  @override
  String get onboardingConnectMistralTagline => 'União Europeia';

  @override
  String get onboardingConnectNotSure => 'Mistral é o padrão recomendado.';

  @override
  String get onboardingConnectOllamaName => 'Ollama';

  @override
  String get onboardingConnectOneKeyTitle => 'Basta uma chave';

  @override
  String get onboardingConnectOpenAiName => 'OpenAI';

  @override
  String get onboardingConnectOtherProviders => 'Outros fornecedores';

  @override
  String get onboardingConnectQwenName => 'Qwen';

  @override
  String get onboardingConnectQwenTagline => 'China';

  @override
  String get onboardingConnectRecommended => 'Recomendado';

  @override
  String get onboardingConnectTinyAsrTagline =>
      'Neste dispositivo · voz para texto';

  @override
  String get onboardingFirstTaskCreatedTitle =>
      'A tua primeira tarefa está pronta';

  @override
  String get onboardingFirstTaskTitle => 'Cria a tua primeira tarefa';

  @override
  String get onboardingFirstWordsQuiet =>
      'Estamos ligados, e já posso ajudar-te.';

  @override
  String get onboardingFirstWordsVoiced =>
      'Pronto, agora também me consegues ouvir!';

  @override
  String get onboardingMetricsActiveDays => 'Dias ativos';

  @override
  String get onboardingMetricsActiveDaysInFirstSeven =>
      'Dias ativos nos primeiros 7';

  @override
  String get onboardingMetricsBaselineCohort =>
      'Coorte de linha de base (pré-FTUE)';

  @override
  String get onboardingMetricsInstallFirstSeenUtc =>
      'Instalar visto pela primeira vez (UTC)';

  @override
  String get onboardingMetricsNo => 'não';

  @override
  String get onboardingMetricsReachedRealAha => 'Alcançado real aha';

  @override
  String get onboardingMetricsYes => 'sim';

  @override
  String get onboardingSpeechModelLanguage => 'Idioma que falas';

  @override
  String get onboardingSpeechModelText =>
      'Com o TinyASR escrevo o que dizes, neste dispositivo e num só idioma. Para tudo o resto que faço com IA, adiciona mais tarde outro fornecedor nas Definições.';

  @override
  String get onboardingSpeechModelTitle => 'Sem chave, só um download.';

  @override
  String onboardingStageProgress(int current, int total) {
    return 'Passo $current de $total';
  }

  @override
  String get onboardingTaskGuideCreatedText =>
      'É assim que funcionam todas as tarefas. Podes editar tudo o que lá está.';

  @override
  String get onboardingTaskGuideDismiss => 'Entendido';

  @override
  String get onboardingTaskGuideInviteText =>
      'Toca no microfone abaixo e diz o que é preciso fazer. Transformo as tuas palavras num título e em passos.';

  @override
  String get onboardingTaskGuideInviteTitle =>
      'Vamos criar a tua primeira tarefa';

  @override
  String get onboardingTaskGuideListeningText =>
      'Diz o que é preciso fazer e depois para a gravação.';

  @override
  String get onboardingTaskGuideListeningTitle => 'Estou a ouvir';

  @override
  String get onboardingTaskGuideThinkingText =>
      'O título e as minhas sugestões aparecem aqui dentro de momentos. Também podes escrever tu um título.';

  @override
  String get onboardingWelcomeConnectButton => 'Escolhe o teu cérebro de IA';

  @override
  String get onboardingWelcomeMessage =>
      'Conecte seu cérebro de IA, diga um pensamento e observe-o se tornar uma tarefa estruturada.';

  @override
  String get onboardingWelcomeOneKeyButton => 'Começar com uma só chave';

  @override
  String get onboardingWelcomeSettingsNote =>
      'Podes mudar tudo isto mais tarde nas Configurações.';

  @override
  String get onboardingWelcomeSkipButton => 'Explorar primeiro';

  @override
  String get onboardingWelcomeStepAreas => 'Escolhe as tuas áreas';

  @override
  String get onboardingWelcomeStepAreasDetail =>
      'Cada parte da tua vida tem o seu próprio espaço';

  @override
  String get onboardingWelcomeStepKey => 'Liga uma chave';

  @override
  String get onboardingWelcomeStepKeyDetail =>
      'Para eu poder pensar, ouvir e ler em voz alta';

  @override
  String get onboardingWelcomeStepsCaption => 'Três coisas e já estás dentro';

  @override
  String get onboardingWelcomeStepTaskDetail =>
      'Diz uma coisa e vê-a tornar-se uma tarefa';

  @override
  String get onboardingWelcomeTitle =>
      'Fale. Lotti transforma isso em um plano.';

  @override
  String get optionalCategoryLabel => 'Categoria (opcional)';

  @override
  String get outboxActionRemove => 'Remover';

  @override
  String get outboxActionRetry => 'Tentar novamente';

  @override
  String get outboxFailedReassurance =>
      'Ainda salvo neste dispositivo – ele será sincronizado assim que o problema for resolvido.';

  @override
  String get outboxFilterFailed => 'Falha';

  @override
  String get outboxFilterWaiting => 'Em espera';

  @override
  String get outboxMonitorAttachmentLabel => 'Anexo';

  @override
  String get outboxMonitorDelete => 'excluir';

  @override
  String get outboxMonitorDeleteConfirmLabel => 'Eliminar';

  @override
  String get outboxMonitorDeleteConfirmMessage =>
      'Tem certeza de que deseja excluir este item de sincronização? Esta ação não pode ser desfeita.';

  @override
  String get outboxMonitorDeleteFailed =>
      'Falha na exclusão. Por favor, tente novamente.';

  @override
  String get outboxMonitorDeleteSuccess => 'Item excluído';

  @override
  String get outboxMonitorEmptyDescription =>
      'Não há itens de sincronização nesta visualização.';

  @override
  String get outboxMonitorEmptyTitle => 'A caixa de saída está limpa';

  @override
  String get outboxMonitorFetchFailed =>
      'Não foi possível carregar a caixa de saída. Puxe para atualizar e tente novamente.';

  @override
  String get outboxMonitorLabelError => 'erro';

  @override
  String get outboxMonitorLabelPending => 'pendente';

  @override
  String get outboxMonitorLabelSent => 'enviado';

  @override
  String get outboxMonitorLabelSuccess => 'sucesso';

  @override
  String get outboxMonitorNoAttachment => 'sem apego';

  @override
  String get outboxMonitorPayloadSizeLabel => 'Tamanho';

  @override
  String get outboxMonitorRetries => 'novas tentativas';

  @override
  String get outboxMonitorRetriesLabel => 'Novas tentativas';

  @override
  String get outboxMonitorRetry => 'tente novamente';

  @override
  String get outboxMonitorRetryConfirmLabel => 'Tentar novamente agora';

  @override
  String get outboxMonitorRetryConfirmMessage =>
      'Tentar novamente este item de sincronização agora?';

  @override
  String get outboxMonitorRetryFailed =>
      'Falha na nova tentativa. Por favor, tente novamente.';

  @override
  String get outboxMonitorRetryQueued => 'Nova tentativa agendada';

  @override
  String get outboxMonitorSubjectLabel => 'Assunto';

  @override
  String get outboxMonitorVolumeChartTitle => 'Volume de sincronização diária';

  @override
  String get outboxRemoveConfirmMessage =>
      'Esta alteração ainda não foi sincronizada. Removê-lo aqui significa que ele não alcançará seus outros dispositivos. Ele permanece neste dispositivo.';

  @override
  String get outboxRemoveConfirmTitle => 'Remover da fila?';

  @override
  String get outboxRetryAll => 'Tentar tudo novamente';

  @override
  String get outboxShowDetails => 'Mostrar detalhes técnicos';

  @override
  String get outboxStatusFailed => 'Não foi possível enviar';

  @override
  String get outboxStatusSending => 'Enviando';

  @override
  String get outboxStatusSent => 'Enviado';

  @override
  String get outboxStatusWaiting => 'Esperando para enviar';

  @override
  String outboxSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens não puderam ser enviados',
      one: '1 item não pôde ser enviado',
    );
    return '$_temp0';
  }

  @override
  String outboxSummaryOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens serão enviados quando você se reconectar',
      one: '1 item será enviado quando você se reconectar',
    );
    return '$_temp0';
  }

  @override
  String outboxSummarySending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviando $count itens…',
      one: 'Enviando 1 item…',
    );
    return '$_temp0';
  }

  @override
  String get outboxSummarySynced => 'Tudo está sincronizado';

  @override
  String outboxSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count itens aguardando envio',
      one: '1 item aguardando envio',
    );
    return '$_temp0';
  }

  @override
  String outboxTriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tentei $count vezes',
      one: 'Tentei uma vez',
    );
    return '$_temp0';
  }

  @override
  String get panasCompletionText => 'Obrigado por preencher o PANAS!';

  @override
  String get panasCompletionTitle => 'Concluído';

  @override
  String get panasEmotionActive => 'Ativo';

  @override
  String get panasEmotionAfraid => 'Com medo';

  @override
  String get panasEmotionAlert => 'Alerta';

  @override
  String get panasEmotionAshamed => 'Envergonhado';

  @override
  String get panasEmotionAttentive => 'Atento';

  @override
  String get panasEmotionDetermined => 'Determinado';

  @override
  String get panasEmotionDistressed => 'Angustiado';

  @override
  String get panasEmotionEnthusiastic => 'Entusiasmado';

  @override
  String get panasEmotionExcited => 'Animado';

  @override
  String get panasEmotionGuilty => 'Culpado';

  @override
  String get panasEmotionHostile => 'Hostil';

  @override
  String get panasEmotionInspired => 'Inspirado';

  @override
  String get panasEmotionInterested => 'Interessado';

  @override
  String get panasEmotionIrritable => 'Irritável';

  @override
  String get panasEmotionJittery => 'Nervoso';

  @override
  String get panasEmotionNervous => 'Nervoso';

  @override
  String get panasEmotionProud => 'Orgulhoso';

  @override
  String get panasEmotionScared => 'Assustado';

  @override
  String get panasEmotionStrong => 'Forte';

  @override
  String get panasEmotionUpset => 'Chateado';

  @override
  String get panasInstructionFootnote =>
      'Watson, D., Clark, LA e Tellegen, A. (1988). Desenvolvimento e validação de medidas breves de afeto positivo e negativo: As escalas PANAS. Jornal de Personalidade e Psicologia Social, 54(6), 1063–1070.';

  @override
  String get panasInstructionText =>
      'Indique até que ponto você se sente assim agora, ou seja, no momento presente.\n\n1 - Muito pouco ou nada,\n2 – Um pouco,\n3—Moderadamente,\n4 – Bastante,\n5—Extremamente';

  @override
  String get panasInstructionTitle =>
      'O Cronograma de Afetos Positivos e Negativos (PANAS; Watson et al., 1988)';

  @override
  String get panasScaleALittle => 'Um pouco';

  @override
  String get panasScaleExtremely => 'Extremamente';

  @override
  String get panasScaleModerately => 'Moderadamente';

  @override
  String get panasScaleQuiteABit => 'Um pouco';

  @override
  String get panasScaleVerySlightlyOrNotAtAll => 'Muito pouco ou nada';

  @override
  String get privateLabel => 'Privado';

  @override
  String get privateSwitchDescription =>
      'Visível apenas quando entradas privadas são mostradas';

  @override
  String get projectActionAddTask => 'Adicionar tarefa';

  @override
  String get projectActionArchive => 'Arquivar';

  @override
  String get projectActionDelete => 'Eliminar';

  @override
  String get projectActionEdit => 'Editar projeto';

  @override
  String get projectAgentNotProvisioned =>
      'Nenhum agente de projeto foi provisionado para este projeto ainda.';

  @override
  String get projectAgentSectionTitle => 'Agente';

  @override
  String get projectArchiveSuccess => 'Projeto arquivado';

  @override
  String get projectBriefBlockedLabel => 'Bloqueada:';

  @override
  String projectBriefBlockedMore(int count) {
    return '+$count mais';
  }

  @override
  String projectCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projetos',
      one: '$count projeto',
    );
    return '$_temp0';
  }

  @override
  String get projectCreateButton => 'Novo Projeto';

  @override
  String get projectCreateTitle => 'Criar projeto';

  @override
  String get projectDeleteConfirmBody =>
      'O projeto será removido. As tarefas vão continuar no teu diário.';

  @override
  String get projectDeleteConfirmTitle => 'Eliminar este projeto?';

  @override
  String get projectDeleteFailed =>
      'Não foi possível eliminar o projeto. Tenta novamente.';

  @override
  String get projectDeleteSuccess => 'Projeto eliminado';

  @override
  String get projectDetailTitle => 'Detalhes do projeto';

  @override
  String get projectErrorCreateFailed => 'Erro ao criar projeto.';

  @override
  String get projectErrorLoadFailed => 'Falha ao carregar dados do projeto.';

  @override
  String get projectErrorLoadProjects => 'Erro ao carregar projetos';

  @override
  String get projectErrorUpdateFailed =>
      'Falha ao atualizar o projeto. Por favor, tente novamente.';

  @override
  String get projectFilterLabel => 'Projeto';

  @override
  String get projectHealthBandAtRisk => 'Em risco';

  @override
  String get projectHealthBandBlocked => 'Bloqueado';

  @override
  String get projectHealthBandOnTrack => 'No caminho certo';

  @override
  String get projectHealthBandSurviving => 'Sobrevivendo';

  @override
  String get projectHealthBandWatch => 'Assistir';

  @override
  String projectHealthConfidence(int confidence) {
    return '$confidence% de confiança';
  }

  @override
  String get projectHealthEmptyBody =>
      'Executa o agente do projeto para criar uma avaliação a partir da atividade mais recente do projeto e das tarefas.';

  @override
  String get projectHealthEmptyTitle => 'Ainda não há avaliação do estado';

  @override
  String get projectHealthRunNow => 'Gerar relatório';

  @override
  String get projectHealthSectionTitle => 'Saúde do projeto';

  @override
  String projectHealthSummary(int projectCount, int taskCount) {
    String _temp0 = intl.Intl.pluralLogic(
      projectCount,
      locale: localeName,
      other: '$projectCount projetos',
      one: '$projectCount projeto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      taskCount,
      locale: localeName,
      other: '$taskCount tarefas',
      one: '$taskCount tarefa',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get projectHealthTitle => 'Projetos';

  @override
  String projectLinkedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas vinculadas',
      one: '$count tarefas vinculadas',
    );
    return '$_temp0';
  }

  @override
  String get projectManageTooltip => 'Gerenciar projetos';

  @override
  String get projectNeedsYourOkTitle => 'Precisa do teu OK';

  @override
  String get projectNextStepAdded => 'Adicionado';

  @override
  String get projectNextStepCreateFailed =>
      'Não foi possível criar a tarefa. Atualiza agora para carregar a lista atual ou tenta de novo.';

  @override
  String get projectNextStepCreating => 'Criando tarefa…';

  @override
  String get projectNextStepDismiss => 'Descartar';

  @override
  String get projectNextStepDismissed => 'Descartado';

  @override
  String get projectNextStepDone => 'Concluído';

  @override
  String get projectNextStepOpenTask => 'Abrir tarefa';

  @override
  String get projectNextStepRetry => 'Tentar de novo';

  @override
  String get projectNextStepsAddAll => 'Adicionar todos como tarefas';

  @override
  String projectNextStepsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count dias',
      one: 'há 1 dia',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count h',
      one: 'há 1 h',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsAgoJustNow => 'agora mesmo';

  @override
  String projectNextStepsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'há $count min',
      one: 'há 1 min',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adicionados',
      one: '1 adicionado',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDismissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descartados',
      one: '1 descartado',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count concluídos',
      one: '1 concluído',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsDismissAll => 'Descartar todos';

  @override
  String get projectNextStepsEmpty => 'Nenhuma sugestão aberta.';

  @override
  String get projectNextStepsHideHistory => 'Ocultar histórico';

  @override
  String projectNextStepsLastLooked(String ago) {
    return 'Última verificação $ago.';
  }

  @override
  String projectNextStepsLastRun(String summary, String ago) {
    return 'Última execução: $summary · $ago';
  }

  @override
  String get projectNextStepsShowHistory => 'Mostrar histórico';

  @override
  String projectNextStepsShowMore(int count) {
    return 'Mostrar mais $count';
  }

  @override
  String get projectNextStepsSwipeHint =>
      'Desliza um passo para a direita para o adicionar e para a esquerda para o descartar.';

  @override
  String get projectNoProjects => 'Ainda não há projetos';

  @override
  String get projectNotFound => 'Projeto não encontrado';

  @override
  String projectPickerCreateLabel(String title) {
    return 'Criar projeto “$title”';
  }

  @override
  String get projectPickerLabel => 'Projeto';

  @override
  String projectPickerOpenProject(String project) {
    return 'Abrir $project';
  }

  @override
  String get projectPickerUnassigned => 'Nenhum projeto';

  @override
  String get projectPickerUpdateFailed =>
      'Não foi possível alterar o projeto da tarefa. Verifica a categoria e a privacidade e tenta novamente.';

  @override
  String get projectProposalApply => 'Aplicar';

  @override
  String get projectProposalKeep => 'Manter como está';

  @override
  String get projectProposedTaskSubtitle => 'Tarefa que o agente quer criar';

  @override
  String get projectProposedTaskTag => 'Proposta';

  @override
  String get projectRecommendationsTitle => 'A seguir';

  @override
  String get projectRecommendationUpdateError =>
      'Não foi possível atualizar a recomendação. Por favor, tente novamente.';

  @override
  String get projectsClearFilters => 'Limpar filtros';

  @override
  String get projectsEmptyBody =>
      'Cria um projeto para reunir tarefas relacionadas, progresso e informações do agente.';

  @override
  String get projectsEmptyCurrentBody =>
      'Os projetos concluídos e arquivados estão fora do caminho. Muda para Todos para os rever.';

  @override
  String get projectsEmptyCurrentTitle => 'Nenhum projeto atual';

  @override
  String get projectsEmptyFilteredBody =>
      'Ajusta a pesquisa ou os filtros para voltar a mostrar projetos correspondentes.';

  @override
  String get projectsEmptyFilteredTitle =>
      'Nenhum projeto corresponde a esta vista';

  @override
  String get projectsEmptyTitle => 'Começa o teu primeiro projeto';

  @override
  String get projectsFilterOnlyOutOfDate => 'Só resumos desatualizados';

  @override
  String get projectsFilterStatusLabel => 'Estado:';

  @override
  String get projectsFilterTooltip => 'Filtrar projetos';

  @override
  String get projectShowcaseAiReportTitle => 'Relatório de IA';

  @override
  String projectShowcaseBlockedLegend(int count) {
    return '$count bloqueado';
  }

  @override
  String projectShowcaseBlockedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas bloqueadas',
      one: '$count tarefas bloqueadas',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseCompletedLegend(int count) {
    return '$count concluído';
  }

  @override
  String get projectShowcaseDescriptionTitle => 'Descrição';

  @override
  String projectShowcaseDueDate(String date) {
    return 'Vencimento em $date';
  }

  @override
  String get projectShowcaseHealthScoreDescription =>
      'Essa pontuação é baseada na velocidade da tarefa, nos bloqueadores e no tempo restante até o prazo final.';

  @override
  String get projectShowcaseHealthScoreTitle => 'Pontuação de saúde';

  @override
  String get projectShowcaseNoResults =>
      'Nenhum projeto corresponde à tua pesquisa.';

  @override
  String get projectShowcaseOneOnOneReviewsTab => 'Avaliações individuais';

  @override
  String get projectShowcaseOngoing => 'Em andamento';

  @override
  String get projectShowcaseProjectTasksTab => 'Tarefas do Projeto';

  @override
  String get projectShowcaseSearchHint => 'Pesquisar projetos';

  @override
  String projectShowcaseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessões',
      one: '$count sessão',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseTasksCompleted(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total tarefas concluídas',
      one: '$completed/$total tarefas concluídas',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseUpdatedHoursAgo(int hours) {
    return 'Atualizado há ${hours}h ↻';
  }

  @override
  String projectShowcaseUpdatedMinutesAgo(int minutes) {
    return 'Atualizado há ${minutes}m ↻';
  }

  @override
  String get projectShowcaseUsefulness => 'Utilidade';

  @override
  String get projectShowcaseViewBlocker => 'Ver bloqueador';

  @override
  String get projectsInferenceProfileMissing => 'Perfil de inferência ausente';

  @override
  String get projectsInferenceProfileNone => 'Sem perfil de inferência';

  @override
  String get projectsScopeAll => 'Todos';

  @override
  String get projectsScopeCurrent => 'Atuais';

  @override
  String get projectsShowInferenceProfile => 'Mostrar perfil de inferência';

  @override
  String get projectsSortActionable => 'Precisa de atenção';

  @override
  String get projectsSortName => 'Nome';

  @override
  String get projectsSortRecent => 'Atualizados recentemente';

  @override
  String get projectsSortTargetDate => 'Data-alvo';

  @override
  String get projectsSortTooltip => 'Ordenar projetos';

  @override
  String get projectStatusActive => 'Ativo';

  @override
  String get projectStatusArchived => 'Arquivado';

  @override
  String get projectStatusChangeTitle => 'Alterar status';

  @override
  String get projectStatusCompleted => 'Concluído';

  @override
  String get projectStatusMonitoring => 'Monitorização';

  @override
  String get projectStatusOnHold => 'Em espera';

  @override
  String get projectStatusOpen => 'Aberto';

  @override
  String get projectSummaryOutdated => 'Resumo desatualizado.';

  @override
  String projectSummaryOutdatedScheduled(String date, String time) {
    return 'Resumo desatualizado. Próxima atualização $date às $time.';
  }

  @override
  String get projectsUnavailableCategory => 'Categoria indisponível';

  @override
  String get projectTargetDateLabel => 'Data prevista';

  @override
  String get projectTaskProgressNone => 'Sem tarefas';

  @override
  String get projectTasksDoneInGroups =>
      'Manter as tarefas concluídas nos seus grupos';

  @override
  String get projectTasksDueLater => 'Mais tarde';

  @override
  String get projectTasksDueNone => 'Sem prazo';

  @override
  String get projectTasksDueOverdue => 'Atrasadas';

  @override
  String get projectTasksDueThisWeek => 'Esta semana';

  @override
  String get projectTasksGroupBy => 'Agrupar por';

  @override
  String get projectTasksGroupByCreationMonth => 'Mês de criação';

  @override
  String get projectTasksGroupByDueWindow => 'Prazo';

  @override
  String get projectTasksGroupByNone => 'Nenhum';

  @override
  String get projectTasksGroupByPriority => 'Prioridade';

  @override
  String get projectTasksGroupByStatus => 'Estado';

  @override
  String projectTasksGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas',
      one: '1 tarefa',
    );
    return '$_temp0';
  }

  @override
  String get projectTasksGroupDone => 'Concluído';

  @override
  String get projectTasksSortActionability => 'Precisa de atenção';

  @override
  String get projectTasksSortAndGroup => 'Ordenar e agrupar';

  @override
  String get projectTasksSortBy => 'Ordenar por';

  @override
  String get projectTasksSortCreated => 'Criação';

  @override
  String get projectTasksSortDueDate => 'Data de vencimento';

  @override
  String get projectTasksSortEstimate => 'Estimativa';

  @override
  String get projectTasksSortPriority => 'Prioridade';

  @override
  String get projectTasksSortRecentlyUpdated => 'Atualização recente';

  @override
  String get projectTasksSortTitle => 'Título';

  @override
  String get projectTimelineTitle => 'Linha do tempo';

  @override
  String projectTimeTracked(String duration) {
    return '$duration registado';
  }

  @override
  String get projectTitleLabel => 'Título do projeto';

  @override
  String get projectTitleRequired => 'O título do projeto não pode ficar vazio';

  @override
  String get promptDefaultModelBadge => 'Padrão';

  @override
  String get promptGenerationCardTitle => 'Prompt de codificação AI';

  @override
  String get promptGenerationCopiedSnackbar =>
      'Prompt copiado para a área de transferência';

  @override
  String get promptGenerationCopyButton => 'Copiar prompt';

  @override
  String get promptGenerationCopyTooltip =>
      'Copiar prompt para a área de transferência';

  @override
  String get promptGenerationExpandTooltip => 'Mostrar prompt completo';

  @override
  String get promptGenerationFullPromptLabel => 'Prompt completo:';

  @override
  String get promptGenerationPlayTooltip => 'Ler o prompt em voz alta';

  @override
  String get promptSelectionModalTitle => 'Selecione o prompt pré-configurado';

  @override
  String get provisionedSyncCopiedToClipboard =>
      'Copiado para a área de transferência';

  @override
  String get provisionedSyncDisconnect =>
      'Parar de sincronizar este dispositivo';

  @override
  String get provisionedSyncDone => 'Ligado';

  @override
  String get provisionedSyncError => 'Esse código não funcionou';

  @override
  String get provisionedSyncErrorConfigurationFailed =>
      'Algo deu errado ao conectar. Tente de novo; se continuar falhando, verifique se o outro dispositivo ainda sincroniza.';

  @override
  String get provisionedSyncErrorLoginFailed =>
      'O servidor não aceitou as credenciais desse código. Um código deixa de funcionar quando a palavra-passe da conta muda — obtém um código novo no teu outro dispositivo, ou tenta novamente se foi só a ligação.';

  @override
  String get provisionedSyncErrorUntrusted =>
      'Este código não está assinado pelo Lotti Sync, por isso não foi usado e nada mudou neste dispositivo. Obtém um código novo na tua subscrição ou num dos teus dispositivos.';

  @override
  String get provisionedSyncImportButton => 'Continuar';

  @override
  String get provisionedSyncImportHint =>
      'Cole aqui o código de emparelhamento';

  @override
  String get provisionedSyncImportTitle => 'Configurar a sincronização';

  @override
  String get provisionedSyncJoiningRoom =>
      'Configurando o armazenamento compartilhado…';

  @override
  String get provisionedSyncLoggingIn =>
      'A ligar à tua conta de sincronização…';

  @override
  String get provisionedSyncPasteClipboard => 'Colar da área de transferência';

  @override
  String get provisionedSyncRetry => 'Tentar novamente';

  @override
  String get provisionedSyncRotatingPassword => 'Protegendo este dispositivo…';

  @override
  String get provisionedSyncSubtitle => 'Emparelha e gere os teus dispositivos';

  @override
  String get provisionedSyncSummaryHomeserver => 'Servidor de sincronização';

  @override
  String get provisionedSyncSummaryUser => 'Conta de sincronização';

  @override
  String get provisionedSyncTitle => 'Dispositivos';

  @override
  String get queryActionsAccept => 'Aceitar';

  @override
  String get queryActionsAcceptAll => 'Aceitar todos';

  @override
  String get queryActionsDismiss => 'Descartar';

  @override
  String get queryActionsDismissAll => 'Descartar todos';

  @override
  String get queryActionsIncomplete =>
      'Não foi possível aplicar algumas alterações. As alterações já aplicadas não serão repetidas quando tentares novamente.';

  @override
  String get queryActionsReview => 'Alterações propostas';

  @override
  String queryActionsTarget(String target) {
    return 'Para: $target';
  }

  @override
  String get queryAllSources => 'Todos';

  @override
  String get queryArchiveChat => 'Arquivar chat';

  @override
  String get queryArchiveConfirmation =>
      'Conversa arquivada. As conclusões continuam disponíveis.';

  @override
  String get queryArchivedChats => 'Chats arquivados';

  @override
  String get queryArchivedReadOnly =>
      'Este chat está arquivado. Restaura-o para continuar a conversa.';

  @override
  String get queryAsk => 'Perguntar';

  @override
  String get queryAskCategory => 'Perguntar sobre esta categoria';

  @override
  String get queryAskProject => 'Perguntar sobre este projeto';

  @override
  String get queryAskTask => 'Perguntar sobre esta tarefa';

  @override
  String get queryAudioFailed =>
      'Não foi possível preparar ou reproduzir o áudio. Tenta novamente.';

  @override
  String queryAudioListen(String start, String end) {
    return 'Ouvir · $start–$end';
  }

  @override
  String get queryAudioMissingFile =>
      'A gravação ainda não está disponível neste dispositivo.';

  @override
  String get queryAudioNoMatch =>
      'Não foi possível associar esta citação de forma inequívoca à gravação. Ainda podes abrir a entrada completa.';

  @override
  String get queryAudioOpenRecording => 'Abrir gravação';

  @override
  String queryAudioPlaying(String start, String end) {
    return 'A reproduzir $start–$end';
  }

  @override
  String get queryAudioPrepare => 'Preparar trecho de áudio';

  @override
  String get queryAudioPreparing => 'Preparando áudio…';

  @override
  String get queryAudioReadAloud => 'Ler resposta em voz alta';

  @override
  String get queryAudioReading => 'A ler a resposta em voz alta';

  @override
  String get queryAudioRetry => 'Tentar áudio novamente';

  @override
  String get queryAudioSetupDetails => 'Detalhes de configuração';

  @override
  String get queryAudioSetupRequired =>
      'Os excertos de áudio precisam de um modelo de transcrição compatível.';

  @override
  String get queryAudioStale =>
      'A gravação mudou. Prepare as marcas de tempo novamente.';

  @override
  String get queryAudioStop => 'Parar áudio';

  @override
  String get queryAudioTimingUnavailable =>
      'Para preparares excertos, seleciona Melious Whisper ou um modelo de transcrição Mistral Voxtral compatível no perfil de inferência deste agente. O URL do fornecedor tem de usar HTTPS.';

  @override
  String get queryAudioTooLarge =>
      'Podes preparar marcas temporais para gravações até 25 MB. Escolhe uma gravação mais pequena.';

  @override
  String get queryAudioUploadNotice =>
      'A preparação das marcas de tempo envia esta gravação ao provedor de transcrição configurado para este agente.';

  @override
  String get queryCategoryAgent => 'Agente de categoria';

  @override
  String get queryChats => 'Chats';

  @override
  String queryChecked(int count) {
    return 'Fontes verificadas: $count';
  }

  @override
  String get queryCloseChat => 'Fechar chat';

  @override
  String get queryCopied => 'Copiado';

  @override
  String get queryCopyQuote => 'Copiar citação';

  @override
  String get queryCoverage => 'O que foi pesquisado';

  @override
  String get queryCoverageCategory => 'Esta categoria';

  @override
  String get queryCoverageExcluded =>
      'As outras categorias não foram pesquisadas.';

  @override
  String get queryCoverageUnreadable =>
      'Não havia texto pesquisável quando esta resposta foi escrita. Abre a gravação para a consultar.';

  @override
  String get queryCoverageWider => 'Outras entradas desta categoria';

  @override
  String get queryDeleteChat => 'Eliminar chat';

  @override
  String get queryDeleteExplanation =>
      'Eliminar esta conversa? Escolhe o que acontece às conclusões partilhadas. As entradas de origem mantêm-se.';

  @override
  String get queryDeleteForget => 'Eliminar e esquecer as conclusões';

  @override
  String get queryDeleteKeep => 'Eliminar e manter as conclusões';

  @override
  String get queryDictated =>
      'Podes editar a transcrição antes de enviares a pergunta. O áudio pode já ter sido enviado ao teu fornecedor de transcrição.';

  @override
  String get queryDraftProvisional => 'Rascunho · ainda não verificado';

  @override
  String get queryDraftRetracted =>
      'Não foi possível verificar o rascunho da resposta. Tenta novamente.';

  @override
  String get queryEarlierTextOmitted => '[Texto anterior não apresentado]';

  @override
  String get queryEmptyBody =>
      'Pergunta sobre decisões e trabalhos anteriores. As respostas distinguem resumos de trechos exatos.';

  @override
  String get queryEmptyBodyTask =>
      'Pergunte sobre esta tarefa ou peça para mudar ou escrever algo. O que você diz aqui faz parte da tarefa, como uma nota.';

  @override
  String get queryExactStoredText => 'Texto exato guardado';

  @override
  String get queryExactText => 'Mostrar texto exato';

  @override
  String get queryExampleDecision => 'O que acordámos?';

  @override
  String get queryExampleMeeting => 'Em que reunião discutimos isto?';

  @override
  String get queryExampleSuggestion => 'Foi uma decisão ou uma sugestão?';

  @override
  String get queryExpanding => 'A verificar outras entradas desta categoria…';

  @override
  String get queryFailed => 'A pesquisa não terminou. Tenta novamente.';

  @override
  String get queryForgetConclusions => 'Esquecer conclusões';

  @override
  String get queryHideExactText => 'Ocultar texto exato';

  @override
  String get queryHideSurrounding => 'Ocultar contexto';

  @override
  String get queryHomeOnly => 'Só âmbito de origem';

  @override
  String get queryHomeScope => 'Âmbito de origem';

  @override
  String get queryIncomplete =>
      'A pesquisa está incompleta. A falta de provas não significa que a conversa nunca aconteceu.';

  @override
  String get queryIncompleteShort =>
      'Não foi possível verificar algumas fontes.';

  @override
  String get queryInferenceUnavailable =>
      'Não há configuração de IA utilizável. Configura o modelo do agente ou o perfil predefinido da categoria e tenta novamente.';

  @override
  String get queryKeepConclusions => 'Manter conclusões';

  @override
  String get queryLaterTextOmitted => '[Texto posterior não apresentado]';

  @override
  String get queryMachineTranscript =>
      'Transcrição automática: texto guardado exato, não verificado com o áudio.';

  @override
  String queryMemoryCount(int count) {
    return 'Conclusões disponíveis de chats anteriores: $count';
  }

  @override
  String queryMissingTranscripts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count gravações não tinham texto pesquisável quando esta resposta foi escrita.',
      one: '1 gravação não tinha texto pesquisável quando esta resposta foi escrita.',
    );
    return '$_temp0';
  }

  @override
  String get queryNewChat => 'Novo chat';

  @override
  String get queryNoAgent =>
      'Este âmbito precisa do teu agente habitual. Volta aos detalhes para o atribuir.';

  @override
  String get queryNotes => 'Notas';

  @override
  String get queryOpenCurrentEntry => 'Abrir a entrada atual';

  @override
  String get queryOpenEntry => 'Abrir entrada';

  @override
  String get queryOriginalsHome =>
      'Consulta apenas esta tarefa e suas entradas diretamente vinculadas.';

  @override
  String get queryOtherProject => 'Fora do âmbito de origem';

  @override
  String get queryPreparingAnswer => 'A preparar uma resposta…';

  @override
  String queryReachCategory(String category) {
    return 'Pesquisa neste âmbito e em $category.';
  }

  @override
  String queryReachCategoryOnly(String category) {
    return 'Pesquisa em $category.';
  }

  @override
  String get queryReachHome =>
      'Pesquisa apenas neste âmbito e nas entradas associadas.';

  @override
  String get queryReachUncategorized =>
      'Pesquisa apenas nesta tarefa e nas suas entradas sem categoria diretamente ligadas.';

  @override
  String get queryRecall => 'Esta resposta utilizou conclusões guardadas.';

  @override
  String get queryRecordings => 'Gravações';

  @override
  String get queryRecordingTranscript => 'Transcrição da gravação';

  @override
  String get queryRenameChat => 'Renomear chat';

  @override
  String get queryRestoreChat => 'Restaurar chat';

  @override
  String querySavedConclusion(String date) {
    return 'Conclusão guardada em $date';
  }

  @override
  String get querySavedQuote =>
      'Esta citação guardada reflete a fonte no momento da resposta.';

  @override
  String querySavedVersion(String version) {
    return 'Versão guardada: $version';
  }

  @override
  String get querySavedVersionUnavailable => 'Data da versão indisponível';

  @override
  String get querySearching => 'A consultar as informações disponíveis…';

  @override
  String get querySearchScope => 'Escopo da pesquisa e filtros';

  @override
  String querySourceAction(String action, String source) {
    return '$action: $source';
  }

  @override
  String get querySourceChanged => 'A fonte foi alterada';

  @override
  String get querySourceDeleted => 'Fonte eliminada';

  @override
  String get querySourceMoved => 'Fonte movida para outra categoria';

  @override
  String get querySummaryBased => 'Baseada em resumos';

  @override
  String get querySummaryCoverage =>
      'Esta resposta usa resumos de tarefas ou projetos. As entradas originais não foram consultadas.';

  @override
  String get querySummaryCurrent =>
      'Abre uma tarefa ou um projeto para consultar o resumo atual. Pode ter mudado desde esta resposta.';

  @override
  String get querySummaryIncomplete =>
      'Faltam informações nos resumos disponíveis.';

  @override
  String get querySummaryOwners => 'Sobre esta resposta';

  @override
  String get querySurroundingLimit =>
      'Este é o excerto guardado, que pode não incluir toda a conversa.';

  @override
  String get querySurroundingText => 'Mostrar contexto';

  @override
  String get queryTranscribing =>
      'A transcrever a tua gravação. O teu fornecedor pode já ter recebido o áudio.';

  @override
  String get queryUnavailable =>
      'Este âmbito já não está disponível com as tuas definições de visibilidade atuais.';

  @override
  String get queryUnread => 'Nova resposta';

  @override
  String queryWelcomeCategory(String agentName) {
    return 'Pergunta a $agentName sobre esta categoria';
  }

  @override
  String queryWelcomeProject(String agentName) {
    return 'Pergunta a $agentName sobre este projeto';
  }

  @override
  String queryWelcomeTask(String agentName) {
    return 'Pergunta a $agentName sobre esta tarefa';
  }

  @override
  String get queryWriteItNow => 'Escreva agora';

  @override
  String get queueCatchUpNowButton => 'Pôr em dia agora';

  @override
  String get queueCatchUpNowDone =>
      'Catch-up chutado – a fila está se esgotando.';

  @override
  String queueCatchUpNowError(String reason) {
    return 'Falha na atualização: $reason';
  }

  @override
  String get queueDepthCardEmpty => 'Fila vazia – o trabalhador está em dia.';

  @override
  String get queueDepthCardLoading => 'Lendo profundidade da fila…';

  @override
  String get queueDepthCardTitle => 'Fila de entrada';

  @override
  String get queueFetchAllHistoryCancel => 'Cancelar';

  @override
  String queueFetchAllHistoryCancelled(int events) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events events',
      one: '1 event',
      zero: 'no events',
    );
    return 'Cancelado — $_temp0 buscados até agora.';
  }

  @override
  String get queueFetchAllHistoryClose => 'Fechar';

  @override
  String get queueFetchAllHistoryDescription =>
      'Coloca todo o histórico visível da sala na fila. É seguro cancelar; uma execução posterior é retomada de onde a paginação parou.';

  @override
  String queueFetchAllHistoryDone(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages páginas',
      one: '1 page',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages páginas',
      one: '1 page',
    );
    String _temp2 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Buscado $events eventos em $_temp0.',
      one: 'Buscado 1 evento em $_temp1.',
      zero: 'Nenhum evento obtido.',
    );
    return '$_temp2';
  }

  @override
  String queueFetchAllHistoryError(String reason) {
    return 'Busca interrompida: $reason';
  }

  @override
  String get queueFetchAllHistoryErrorUnknown => 'Fetch parou inesperadamente.';

  @override
  String queueFetchAllHistoryProgress(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Página $pages · $events eventos obtidos',
      one: 'Página $pages · 1 evento obtido',
    );
    return '$_temp0';
  }

  @override
  String get queueFetchAllHistoryTitle => 'Buscando histórico';

  @override
  String queueSkippedBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ignorado',
      one: '1 ignorado',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedCardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count eventos de sincronização dos quais a fila desistiu. Toque em tentar novamente para tentar novamente.',
      one: '1 evento de sincronização do qual a fila desistiu. Toque em tentar novamente para tentar novamente.',
    );
    return '$_temp0';
  }

  @override
  String get queueSkippedCardTitle => 'Eventos ignorados';

  @override
  String get queueSkippedRetryAll => 'Tentar novamente eventos ignorados';

  @override
  String queueSkippedRetryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos na fila para nova tentativa.',
      one: '1 evento na fila para nova tentativa.',
      zero: 'Nenhum evento ignorado para nova tentativa.',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedRetryAllError(String reason) {
    return 'Falha na nova tentativa: $reason';
  }

  @override
  String get readAloudBack => 'Recuar 15 segundos';

  @override
  String get readAloudContinue => 'Continuar a leitura';

  @override
  String get readAloudFollow => 'Acompanhar a leitura';

  @override
  String get readAloudForward => 'Avançar 15 segundos';

  @override
  String readAloudListen(int minutes) {
    return 'Ouvir · cerca de $minutes min';
  }

  @override
  String get readAloudPause => 'Pausar a leitura';

  @override
  String get readAloudPlayAgain => 'Ouvir de novo';

  @override
  String get readAloudPosition => 'Posição da leitura';

  @override
  String readAloudSpeed(String speed) {
    return 'Velocidade de leitura $speed×';
  }

  @override
  String recordingStripBackTo(String subject) {
    return 'Voltar a $subject';
  }

  @override
  String get recordingStripPausedFor => 'Em pausa';

  @override
  String get recordingStripPausedHere => 'Em pausa aqui';

  @override
  String get recordingStripRecordingFor => 'A gravar para';

  @override
  String get recordingStripRecordingHere => 'A gravar aqui';

  @override
  String get recordingStripVoiceNote => 'Nota de voz';

  @override
  String get referenceImageContinue => 'Continuar';

  @override
  String referenceImageContinueWithCount(int count) {
    return 'Continuar ($count)';
  }

  @override
  String get referenceImageLoadError =>
      'Falha ao carregar imagens. Por favor, tente novamente.';

  @override
  String referenceImageSelectionSubtitle(int maxImages) {
    return 'Escolha até $maxImages imagens para orientar o estilo visual da IA';
  }

  @override
  String get referenceImageSelectionTitle => 'Selecione imagens de referência';

  @override
  String get referenceImageSkip => 'Pular';

  @override
  String relationshipAboutShowAll(int count) {
    return 'Mostrar tudo ($count)';
  }

  @override
  String get relationshipAboutShowLess => 'Mostrar menos';

  @override
  String relationshipAboutTitle(String name) {
    return 'Sobre $name';
  }

  @override
  String get relationshipActionCall => 'Ligar';

  @override
  String get relationshipActionEmail => 'E-mail';

  @override
  String get relationshipActionFailed =>
      'Nada neste dispositivo consegue abrir isso';

  @override
  String get relationshipActionMessage => 'Mensagem';

  @override
  String get relationshipAddChannelButton => 'Adicionar meio de contato';

  @override
  String get relationshipAddChannelFromContacts => 'ou dos contactos';

  @override
  String relationshipAddNote(String name) {
    return 'Adicionar uma nota sobre $name';
  }

  @override
  String get relationshipAddPhotos => 'Adicionar fotos';

  @override
  String relationshipAddToTimeline(String name) {
    return 'Adicionar à cronologia de $name';
  }

  @override
  String get relationshipAgentFailedBody =>
      'O fornecedor devolveu um erro antes de o briefing ser escrito. Os teus check-ins estão inalterados.';

  @override
  String get relationshipAgentFailedNoModel =>
      'Não há nenhum modelo configurado para briefings. Escolhe um ou adiciona um em Definições de IA.';

  @override
  String get relationshipAgentFailedPlain => 'Última execução falhou';

  @override
  String relationshipAgentLastRunFailed(String time) {
    return 'Última execução falhou · $time';
  }

  @override
  String relationshipAgentNoBriefingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ainda sem briefing. „Atualizar agora“ escreve um a partir dos teus $count check-ins; nunca vê o telefone nem o e-mail.',
      one: 'Ainda sem briefing. „Atualizar agora“ escreve um a partir do teu check-in; nunca vê o telefone nem o e-mail.',
      zero: 'Ainda sem briefing. „Atualizar agora“ escreve um assim que registares um check-in; nunca vê o telefone nem o e-mail.',
    );
    return '$_temp0';
  }

  @override
  String relationshipAgentNotEnrolledBody(String name) {
    return 'Ativa os lembretes de $name para ter um chat, um aviso quando já passou algum tempo e um briefing.';
  }

  @override
  String get relationshipAgentPausedBody =>
      'Os briefings ficam em pausa enquanto esta pessoa estiver inativa ou arquivada.';

  @override
  String relationshipAgentSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
      zero: '0 check-ins',
    );
    return 'Fontes: $_temp0 · os canais de contacto nunca são enviados';
  }

  @override
  String get relationshipAgentTryAgain => 'Tentar de novo';

  @override
  String get relationshipAgentWatching => 'Agente atento';

  @override
  String relationshipAgentWatchingNextLook(String day) {
    return 'Agente atento · próxima verificação $day';
  }

  @override
  String get relationshipAgentWriting => 'A escrever o briefing…';

  @override
  String relationshipBannerSemanticLabel(String personName) {
    return 'Banner de relacionamento com $personName';
  }

  @override
  String get relationshipBirthdayAdd => 'Adicionar aniversário';

  @override
  String get relationshipBirthdayLabel => 'Aniversário';

  @override
  String get relationshipBriefingRequestFailed =>
      'Não foi possível pedir o briefing.';

  @override
  String get relationshipBriefingTitle => 'Briefing';

  @override
  String relationshipBringUpBefore(String day) {
    return 'Falar antes de $day';
  }

  @override
  String relationshipCadenceEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'A cada $days dias',
      one: 'Todos os dias',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCadenceFortnightly => 'A cada duas semanas';

  @override
  String get relationshipCadenceMonthly => 'Mensal';

  @override
  String get relationshipCadenceOnTrack => 'em dia';

  @override
  String get relationshipCadencePromptLabel => 'Com que frequência?';

  @override
  String get relationshipCadenceQuarterly => 'Trimestral';

  @override
  String get relationshipCadenceWeekly => 'Semanal';

  @override
  String relationshipCallConfirmTitle(String name) {
    return 'Ligar para $name?';
  }

  @override
  String get relationshipCaptureCheckIn => 'Registar como check-in';

  @override
  String relationshipCaptureDue(String day) {
    return 'Vence a $day';
  }

  @override
  String relationshipCaptureFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count itens',
      one: 'Adicionar 1 item',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCaptureFileFailed =>
      'Não foi possível adicionar alguns itens. Continuam aqui.';

  @override
  String get relationshipCaptureHeard => 'Foi isto que ouvi';

  @override
  String get relationshipCaptureKeepVoiceNote => 'Manter como nota de voz';

  @override
  String get relationshipCaptureKeptNoSorter =>
      'Guardada como nota de voz, com as suas palavras. Nenhum modelo a pode organizar.';

  @override
  String get relationshipCaptureKeptNothingToFile =>
      'Guardada como nota de voz: nada nela para adicionar à parte.';

  @override
  String get relationshipCaptureKeptNoTranscriber =>
      'Guardada como nota de voz. Ainda nada a pode transcrever.';

  @override
  String get relationshipCaptureKeptNoWords =>
      'Guardada como nota de voz. Não passou nenhuma palavra.';

  @override
  String get relationshipCaptureKeptSortFailed =>
      'Guardada como nota de voz, com as suas palavras. Não deu para organizar: tenta mais tarde com Organizar na sua linha.';

  @override
  String get relationshipCaptureListening => 'A ouvir…';

  @override
  String get relationshipCaptureMeeting => 'Planear um encontro';

  @override
  String get relationshipCaptureNoDue => 'Sem data de vencimento';

  @override
  String get relationshipCaptureNote => 'Manter como nota';

  @override
  String relationshipCaptureNotPlaced(String name) {
    return 'A gravação está guardada no teu diário, mas não foi possível colocá-la na cronologia de $name.';
  }

  @override
  String get relationshipCaptureSorting => 'A organizar o que disseste…';

  @override
  String get relationshipCaptureTask => 'Adicionar uma tarefa';

  @override
  String relationshipCaptureTitle(String name) {
    return 'Fala sobre $name';
  }

  @override
  String relationshipCaptureUnsortedTitle(String name) {
    return 'Organizar o que disseste sobre $name?';
  }

  @override
  String get relationshipChatAgentName => 'Agente de resumos';

  @override
  String get relationshipChatAgentSubtitle =>
      'Conhece os teus contactos, não os canais';

  @override
  String relationshipChatAgentTitle(String name) {
    return '$name · agente de resumos';
  }

  @override
  String relationshipChatEmpty(String name) {
    return 'Comece uma conversa com o agente de resumos sobre $name.';
  }

  @override
  String relationshipChatPlaceholder(String name) {
    return 'Converse com o agente sobre $name…';
  }

  @override
  String get relationshipChatTooltip => 'Conversar sobre esta pessoa';

  @override
  String get relationshipChatUnavailable =>
      'Ainda sem agente — ativa primeiro os lembretes desta pessoa.';

  @override
  String get relationshipCheckInAddComment => 'Adicionar comentário';

  @override
  String get relationshipCheckInAddPhoto => 'Foto';

  @override
  String relationshipCheckInCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comentários',
      one: '1 comentário',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInEmpty =>
      'Nada adicionado ainda. Adicione um comentário, uma gravação ou uma foto.';

  @override
  String get relationshipCheckInGone => 'Este check-in não existe mais.';

  @override
  String relationshipCheckInPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String relationshipCheckInRecordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações',
      one: '1 gravação',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInReminderBody =>
      'Um bom momento para dar notícias.';

  @override
  String relationshipCheckInReminderTitle(String name) {
    return 'Falar com $name?';
  }

  @override
  String get relationshipCheckInsLabel => 'Registos';

  @override
  String relationshipCheckInTitle(String name) {
    return 'Contato com $name';
  }

  @override
  String relationshipCheckInVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vídeos',
      one: '1 vídeo',
    );
    return '$_temp0';
  }

  @override
  String get relationshipContactLinked => 'Dados de contacto copiados';

  @override
  String get relationshipContactLinkFailed =>
      'Não foi possível guardar os dados de contacto';

  @override
  String get relationshipContactMissing =>
      'Esse contacto não está neste dispositivo';

  @override
  String get relationshipContactNoChanges => 'Nada de novo para copiar';

  @override
  String relationshipCreateTask(String name) {
    return 'Adicionar uma tarefa para $name';
  }

  @override
  String get relationshipCreateTitle => 'Adicionar pessoa';

  @override
  String relationshipDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias de atraso',
      one: '1 dia de atraso',
    );
    return '$_temp0';
  }

  @override
  String get relationshipDeleteConfirmMessage =>
      'Todos os registros dessa pessoa também serão excluídos. Isso não pode ser desfeito.';

  @override
  String relationshipDeleteConfirmTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String get relationshipDeleteMenuItem => 'Eliminar pessoa';

  @override
  String get relationshipDiscardChangesMessage =>
      'Descartar suas alterações? Nada do que você digitou foi salvo.';

  @override
  String relationshipDueDay(String day) {
    return 'Até $day';
  }

  @override
  String get relationshipDueToday => 'Pendente hoje';

  @override
  String relationshipDurationHours(int hours) {
    return '$hours h';
  }

  @override
  String relationshipDurationHoursMinutes(int hours, String minutes) {
    return '$hours h $minutes';
  }

  @override
  String relationshipDurationMinutes(int count) {
    return '$count min';
  }

  @override
  String get relationshipEditTitle => 'Editar pessoa';

  @override
  String get relationshipErrorCreateFailed =>
      'Não foi possível salvar a pessoa. Tente novamente.';

  @override
  String get relationshipErrorDeleteFailed =>
      'Não foi possível excluir a pessoa. Tente novamente.';

  @override
  String get relationshipErrorLinkTaskFailed =>
      'Não foi possível associar a tarefa. Tente novamente.';

  @override
  String get relationshipErrorUpdateFailed =>
      'Não foi possível salvar as alterações. Tente novamente.';

  @override
  String get relationshipFormCategoryProfileHint =>
      'A não ser que escolhas tu uma configuração de IA para o agente desta pessoa, ele prepara os resumos com o perfil de IA que esta categoria indica, ou com o teu predefinido quando não indica nenhum.';

  @override
  String get relationshipFormImportantBody =>
      'Ativa um resumo, lembretes e uma conversa. As notas dos contactos vão para o agente; os canais nunca.';

  @override
  String relationshipFormImportantBodyNamed(String name) {
    return 'Ativa um resumo, lembretes e uma conversa para $name. As notas dos contactos vão para o agente; os canais nunca.';
  }

  @override
  String get relationshipFormReachTitle => 'Como falar com eles';

  @override
  String get relationshipFormWhoTitle => 'Quem';

  @override
  String get relationshipHealthNeedsAttention => 'Precisa de atenção';

  @override
  String get relationshipHealthSteady => 'Estável';

  @override
  String get relationshipHealthStrained => 'Tensa';

  @override
  String get relationshipHealthThriving => 'A florescer';

  @override
  String get relationshipImportAction => 'Importar dos contactos';

  @override
  String relationshipImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas adicionadas',
      one: '1 pessoa adicionada',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportConfirmButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adicionar $count pessoas',
      one: 'Adicionar 1 pessoa',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportEmpty => 'Sem contactos neste dispositivo';

  @override
  String get relationshipImportFailed => 'Não foi possível adicionar ninguém';

  @override
  String get relationshipImportGrantButton => 'Permitir acesso';

  @override
  String get relationshipImportImportantBody =>
      'Resumos, lembretes e uma conversa. Sem isto, nada corre sozinho.';

  @override
  String get relationshipImportNoMatches =>
      'Nenhum contacto corresponde à tua pesquisa';

  @override
  String get relationshipImportOpenSettings => 'Abrir definições';

  @override
  String get relationshipImportPermissionBody =>
      'O Lotti lê os teus contactos apenas enquanto este seletor está aberto e copia apenas as pessoas que escolheres.';

  @override
  String get relationshipImportRetry => 'Tentar novamente';

  @override
  String relationshipImportReviewButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rever $count',
      one: 'Rever 1',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportReviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count pessoas selecionadas · os dados de contacto ficam neste dispositivo',
      one:
          '1 pessoa selecionada · os dados de contacto ficam neste dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportReviewTitle => 'Antes de as adicionares';

  @override
  String get relationshipImportSearchHint => 'Procurar contactos';

  @override
  String get relationshipImportSelectHint =>
      'Assinala as pessoas que queres adicionar. No passo seguinte escolhes de quem queres lembretes.';

  @override
  String get relationshipImportSettingsBody =>
      'O acesso aos contactos está desligado. Liga-o nas definições do sistema para importar pessoas.';

  @override
  String get relationshipImportTitle => 'Adicionar pessoas';

  @override
  String get relationshipImportUnsupported =>
      'A importação de contactos está disponível em telemóveis e tablets. Adiciona aqui os dados à mão.';

  @override
  String get relationshipJustAdded => 'Recém-adicionado';

  @override
  String get relationshipKnownTermsBody =>
      'Pessoas, pets e lugares que você menciona sobre essa pessoa, separados por ponto e vírgula. Check-ins ditados escrevem assim.';

  @override
  String get relationshipKnownTermsHint => 'Sam; Luna; Lisboa';

  @override
  String get relationshipKnownTermsLabel => 'Nomes que aparecem';

  @override
  String relationshipLastSpoke(String time) {
    return 'última conversa $time';
  }

  @override
  String get relationshipLinkContact => 'Associar contacto';

  @override
  String get relationshipLinkedTasksLabel => 'Tarefas';

  @override
  String get relationshipLogCheckIn => 'Registrar contato';

  @override
  String relationshipMeetingDefaultTitle(String name) {
    return 'Encontro com $name';
  }

  @override
  String get relationshipMeetingSave => 'Planear encontro';

  @override
  String get relationshipMeetingSaveFailed =>
      'Não foi possível planear o encontro.';

  @override
  String get relationshipMeetingStartsLabel => 'Começa';

  @override
  String relationshipMeetingStartsSemantics(String time) {
    return 'Começa: $time. Alterar';
  }

  @override
  String get relationshipMeetingTitleLabel => 'Título';

  @override
  String get relationshipMoreActions => 'Mais ações';

  @override
  String get relationshipNameLabel => 'Nome';

  @override
  String get relationshipNameRequired => 'O nome é obrigatório';

  @override
  String relationshipNextDueOn(String day) {
    return 'Próximo prazo $day';
  }

  @override
  String get relationshipNextMeetingLabel => 'Próximo encontro';

  @override
  String relationshipNextTimeFromEarlier(String day) {
    return 'Do teu check-in de $day';
  }

  @override
  String get relationshipNicknameLabel => 'Apelido';

  @override
  String get relationshipNoteHint =>
      'Onde se conheceram, do que gosta, uma ideia de presente…';

  @override
  String get relationshipNotEnrolled => 'Sem lembretes';

  @override
  String get relationshipNotePin => 'Fixar em Sobre';

  @override
  String get relationshipNoteSaveFailed => 'Não foi possível guardar a nota.';

  @override
  String relationshipNoteSheetTitle(String name) {
    return 'Nota sobre $name';
  }

  @override
  String get relationshipNotFound => 'Esta pessoa não está mais na sua lista.';

  @override
  String get relationshipPageLoadFailed =>
      'A página desta pessoa não foi carregada.';

  @override
  String get relationshipPayAttentionTo => 'Prestar atenção a';

  @override
  String get relationshipPhotoAddBanner => 'Adicionar banner';

  @override
  String get relationshipPhotoAdjustCrop => 'Ajustar o recorte';

  @override
  String get relationshipPhotoBanner => 'Banner';

  @override
  String get relationshipPhotoCardTitle => 'Foto';

  @override
  String get relationshipPhotoChange => 'Alterar';

  @override
  String get relationshipPhotoChoose => 'Escolher da biblioteca';

  @override
  String get relationshipPhotoDragToReposition => 'Arrasta para reposicionar';

  @override
  String get relationshipPhotoFace => 'Rosto';

  @override
  String get relationshipPhotoPaste => 'Colar';

  @override
  String get relationshipPhotoPrivacy =>
      'Só nos teus dispositivos · o agente nunca a vê';

  @override
  String get relationshipPhotoRemove => 'Remover a foto';

  @override
  String get relationshipPhotoRemoveAction => 'Remover';

  @override
  String get relationshipPhotoSaveFailed => 'Não foi possível guardar a foto';

  @override
  String get relationshipPhotoSectionIntro =>
      'Só nos teus dispositivos · o agente nunca a vê · as alterações guardam-se logo';

  @override
  String relationshipPhotoSheetTitle(String name) {
    return 'Foto de $name';
  }

  @override
  String get relationshipPickerSearchHint => 'Pesquisar pessoas';

  @override
  String relationshipPlanMeeting(String name) {
    return 'Planear um encontro com $name';
  }

  @override
  String relationshipPostCallAskCall(String name) {
    return 'Conseguiste falar com $name?';
  }

  @override
  String relationshipPostCallAskMessage(String name) {
    return 'Escreveste a $name?';
  }

  @override
  String get relationshipPostCallDismiss => 'Agora não';

  @override
  String relationshipPostCallMeta(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'cerca de $minutes min',
      one: 'cerca de 1 min',
      zero: 'menos de um minuto',
    );
    return 'começou às $time · $_temp0';
  }

  @override
  String get relationshipPostCallYes => 'Sim, registar';

  @override
  String relationshipProposalAdded(String title) {
    return 'Adicionada → $title';
  }

  @override
  String relationshipProposalEvidence(String date) {
    return 'Do check-in de $date';
  }

  @override
  String get relationshipProposalUndoFailed =>
      'Não foi possível desfazer. A tarefa pode ter sido alterada.';

  @override
  String get relationshipReachPrivacy =>
      'Fica neste dispositivo · nunca partilhado com a IA';

  @override
  String get relationshipRelinkContact => 'Associar outro contacto';

  @override
  String get relationshipReminderPausedBody =>
      'Ele volta nesse horário, a menos que você registre um contato antes.';

  @override
  String relationshipReminderPausedTitle(String time) {
    return 'Lembrete pausado até $time';
  }

  @override
  String get relationshipReminderSnoozeLonger => 'Adiar mais';

  @override
  String get relationshipRemindersOfferTitle => 'Lembretes e briefings';

  @override
  String relationshipRemindersPillSemantics(String cadence) {
    return 'Lembretes: $cadence. Toca para alterar.';
  }

  @override
  String get relationshipRemindersSheetTitle => 'Lembretes';

  @override
  String get relationshipRemindersSwitchLabel =>
      'Lembra-me de manter o contacto';

  @override
  String get relationshipsEmptyHint =>
      'Aponta uma linha depois de falarem. O Lotti mostra com quem não falas há algum tempo e, se quiseres, lembra-te.';

  @override
  String get relationshipsEmptyState =>
      'Adicione as pessoas de quem você quer ficar perto.';

  @override
  String get relationshipsGroupDue => 'Pendentes';

  @override
  String get relationshipsLoadFailed => 'As tuas pessoas não foram carregadas.';

  @override
  String get relationshipSortThis => 'Organizar';

  @override
  String get relationshipsPageTitle => 'Pessoas';

  @override
  String relationshipsSearchNoMatch(String query) {
    return 'Ninguém corresponde a «$query»';
  }

  @override
  String get relationshipsSelectPersonHint =>
      'Escolhe uma pessoa para ver a página dela.';

  @override
  String get relationshipsSummaryDueNow => 'Pendentes agora';

  @override
  String relationshipsSummaryEnrolled(int count) {
    return '/ $count com lembretes';
  }

  @override
  String relationshipsSummaryNextDue(String name, String day) {
    return 'A seguir: $name · $day';
  }

  @override
  String get relationshipsSummaryNextDueCaption => 'A seguir';

  @override
  String get relationshipsSummaryNoneDue => 'Ninguém pendente';

  @override
  String relationshipsSummaryNotEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas sem lembretes',
      one: '1 pessoa sem lembretes',
    );
    return '$_temp0';
  }

  @override
  String get relationshipStatusActive => 'Ativo';

  @override
  String get relationshipStatusArchived => 'Arquivado';

  @override
  String get relationshipStatusDormant => 'Adormecido';

  @override
  String get relationshipStatusFieldLabel => 'Status';

  @override
  String relationshipStatusLineAdded(String cadence) {
    return 'Adicionado agora · $cadence';
  }

  @override
  String relationshipStatusLineAddedFirstDue(String cadence, String day) {
    return 'Adicionado agora · $cadence · primeiro prazo $day';
  }

  @override
  String get relationshipStatusLineAddedNoCadence => 'Adicionado agora';

  @override
  String relationshipStatusLineContacted(
    String type,
    String time,
    String cadence,
  ) {
    return '$type · $time · $cadence';
  }

  @override
  String relationshipStatusLineContactedNoCadence(String type, String time) {
    return '$type · $time';
  }

  @override
  String relationshipTimelineEmpty(String name) {
    return 'Ainda não há nada aqui. Fala depois de conversar com $name, ou adiciona uma nota, uma tarefa ou fotos.';
  }

  @override
  String get relationshipTimelineFilterAll => 'Tudo';

  @override
  String get relationshipTimelineFilterEmpty =>
      'Ainda não há nada com este filtro.';

  @override
  String get relationshipTimelineFilterMeetings => 'Eventos';

  @override
  String get relationshipTimelineFilterNotes => 'Notas';

  @override
  String get relationshipTimelineFilterPhotos => 'Fotos';

  @override
  String get relationshipTimelineMeeting => 'Evento';

  @override
  String get relationshipTimelineMeetingCalledOff => 'Cancelado';

  @override
  String get relationshipTimelineNote => 'Nota';

  @override
  String relationshipTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get relationshipTimelineShowAll => 'Mostrar tudo';

  @override
  String get relationshipTimelineTask => 'Tarefa';

  @override
  String relationshipTimelineTaskDoneAt(String time) {
    return 'Concluída $time';
  }

  @override
  String relationshipTimelineTaskOverdue(String day) {
    return 'Atrasada desde $day';
  }

  @override
  String get relationshipTimelineThisWeek => 'Esta semana';

  @override
  String get relationshipTimelineTitle => 'Cronologia';

  @override
  String get relationshipTimelineToday => 'Hoje';

  @override
  String get relationshipTimelineUpcoming => 'Em breve';

  @override
  String get relationshipTimelineVoiceNote => 'Nota de voz';

  @override
  String get relationshipTimestampToday => 'Hoje';

  @override
  String get relationshipTimestampYesterday => 'Ontem';

  @override
  String get relationshipTryAgain => 'Tentar novamente';

  @override
  String get relationshipTurnOnReminders => 'Ativar lembretes';

  @override
  String get relationshipTurnRemindersOff => 'Desativar lembretes';

  @override
  String get relationshipUpdateFromContact => 'Atualizar a partir do contacto';

  @override
  String get reportTodoAddFailed =>
      'Não foi possível adicionar à lista de verificação';

  @override
  String get reportTodoAddToChecklist => 'Adicionar à lista de verificação';

  @override
  String get reportTodoOnChecklist => 'Já está na lista de verificação';

  @override
  String get researchPromptGenerationCardTitle => 'Prompt de pesquisa';

  @override
  String get saveButton => 'Guardar';

  @override
  String get saveButtonLabel => 'Guardar';

  @override
  String get saveFailedRetry => 'Isso não foi salvo — tente novamente.';

  @override
  String get saveLabel => 'Guardar';

  @override
  String get saveShortcutTooltip => 'Salvar — Ctrl+S (⌘S no Mac)';

  @override
  String get saveSuccessful => 'Salvo com sucesso';

  @override
  String get searchHint => 'Pesquisar...';

  @override
  String get searchRelatedByMeaningSection => 'Relacionados pelo significado';

  @override
  String get searchTasksHint => 'Pesquisar tarefas…';

  @override
  String get selectButton => 'Selecionar';

  @override
  String get selectColor => 'Selecione uma cor';

  @override
  String get selectLanguage => 'Selecione o idioma';

  @override
  String get sessionRatingCardLabel => 'Classificação da sessão';

  @override
  String get sessionRatingChallengeJustRight => 'Certo';

  @override
  String get sessionRatingChallengeTooEasy => 'Muito fácil';

  @override
  String get sessionRatingChallengeTooHard => 'Muito desafiador';

  @override
  String get sessionRatingDifficultyLabel => 'Este trabalho pareceu...';

  @override
  String get sessionRatingEditButton => 'Editar classificação';

  @override
  String get sessionRatingEnergyQuestion => 'Quão energizado te sentiste?';

  @override
  String get sessionRatingFocusQuestion => 'Quão focado estavas?';

  @override
  String get sessionRatingNoteHint => 'Nota rápida (opcional)';

  @override
  String get sessionRatingProductivityQuestion =>
      'Quão produtiva foi esta sessão?';

  @override
  String get sessionRatingRateAction => 'Avaliar sessão';

  @override
  String get sessionRatingSaveButton => 'Guardar';

  @override
  String get sessionRatingSaveError =>
      'Falha ao salvar a classificação. Por favor, tente novamente.';

  @override
  String get sessionRatingSkipButton => 'Saltar';

  @override
  String get sessionRatingTitle => 'Avalie esta sessão';

  @override
  String get sessionRatingViewAction => 'Ver classificação';

  @override
  String get settingsAboutAppInformation => 'Informações do aplicativo';

  @override
  String get settingsAboutAppTagline => 'O teu diário pessoal';

  @override
  String get settingsAboutBuildType => 'Tipo de construção';

  @override
  String get settingsAboutDailyOsPersonalizationTitle =>
      'Personalização do Daily OS';

  @override
  String get settingsAboutDailyOsUserNameHelper =>
      'Usado na saudação do Daily OS e sincronizado entre os teus dispositivos.';

  @override
  String get settingsAboutDailyOsUserNameLabel => 'O teu nome';

  @override
  String get settingsAboutJournalEntries => 'Lançamentos de diário';

  @override
  String get settingsAboutPlatform => 'Plataforma';

  @override
  String get settingsAboutTitle => 'Sobre Lotti';

  @override
  String get settingsAboutVersion => 'Versão';

  @override
  String get settingsAboutYourData => 'Seus dados';

  @override
  String get settingsAdvancedAboutSubtitle =>
      'Saiba mais sobre o aplicativo Lotti';

  @override
  String get settingsAdvancedHealthImportSubtitle =>
      'Importe dados relacionados à saúde de fontes externas';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Execute tarefas de manutenção para otimizar o desempenho do aplicativo';

  @override
  String get settingsAdvancedManualLanguageSubtitle =>
      'Escolha em qual idioma abrir o Manual Lotti';

  @override
  String get settingsAdvancedOutboxSubtitle =>
      'Gerenciar itens de sincronização';

  @override
  String get settingsAdvancedSubtitle => 'Configurações avançadas e manutenção';

  @override
  String get settingsAdvancedTitle => 'Configurações avançadas';

  @override
  String get settingsAgentsInstancesSubtitle => 'Agentes em execução';

  @override
  String get settingsAgentsPendingWakesSubtitle => 'Despertadores programados';

  @override
  String get settingsAgentsSoulsSubtitle =>
      'Personalidades de agentes de longa vida';

  @override
  String get settingsAgentsTemplatesSubtitle =>
      'Projetos de agente compartilhado';

  @override
  String get settingsAiModelsSubtitle =>
      'Linhas e recursos do modelo por provedor';

  @override
  String get settingsAiModelsTitle => 'Modelos';

  @override
  String get settingsAiProfilesSubtitle => 'Provedores e modelos';

  @override
  String get settingsAiProfilesTitle => 'Perfis de inferência';

  @override
  String get settingsAiProvidersSubtitle =>
      'Provedores e chaves de IA conectada';

  @override
  String get settingsAiProvidersTitle => 'Provedores';

  @override
  String get settingsAiSkillsSubtitle => 'Como o agente escreve documentos';

  @override
  String get settingsAiSubtitle =>
      'Configurar provedores, modelos e prompts de IA';

  @override
  String get settingsAiTitle => 'Configurações de IA';

  @override
  String get settingsAiUsageSubtitle =>
      'Custo, energia e CO₂e das chamadas de IA';

  @override
  String get settingsAiUsageTitle => 'Uso e impacto';

  @override
  String get settingsBeamPageEditModelTitle => 'Editar modelo';

  @override
  String get settingsBeamPageEditProfileTitle => 'Editar perfil';

  @override
  String get settingsCategoriesCreateTitle => 'Criar categoria';

  @override
  String get settingsCategoriesDetailsLabel => 'Editar categoria';

  @override
  String get settingsCategoriesEmptyState => 'Nenhuma categoria ainda';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Crie uma categoria para organizar suas entradas';

  @override
  String get settingsCategoriesErrorLoading => 'Erro ao carregar categorias';

  @override
  String get settingsCategoriesNameLabel => 'Nome da categoria';

  @override
  String settingsCategoriesNoMatchQuery(String query) {
    return 'Nenhuma categoria corresponde a \"$query\"';
  }

  @override
  String get settingsCategoriesSearchHint => 'Categorias de pesquisa…';

  @override
  String get settingsCategoriesSubtitle => 'Categorias com configurações de IA';

  @override
  String settingsCategoriesTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas',
      one: '$count tarefa',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTitle => 'Categorias';

  @override
  String get settingsCelebrationsChecklistDescription =>
      'Um estalo e faíscas quando você marca um item';

  @override
  String get settingsCelebrationsChecklistTitle =>
      'Itens da lista de verificação';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Personalizar';

  @override
  String get settingsCelebrationsCustomizeTooltip => 'Personalize este estilo';

  @override
  String get settingsCelebrationsEnabledDescription =>
      'Chave mestre para conclusão floresce. Off oculta todas as animações; a sensação ao toque mantém seu próprio interruptor.';

  @override
  String get settingsCelebrationsEnabledTitle => 'Animações de celebração';

  @override
  String get settingsCelebrationsGroupLook => 'Aspeto';

  @override
  String get settingsCelebrationsGroupMotion => 'Movimento';

  @override
  String get settingsCelebrationsGroupShape => 'Forma';

  @override
  String get settingsCelebrationsHabitsDescription =>
      'Brilho e faíscas quando você completa um hábito';

  @override
  String get settingsCelebrationsHabitsTitle => 'Hábitos';

  @override
  String get settingsCelebrationsHapticsDescription =>
      'Um breve zumbido quando você termina algo – independente da animação.';

  @override
  String get settingsCelebrationsHapticsTitle => 'Háptica de conclusão';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Folga central';

  @override
  String get settingsCelebrationsKnobCount => 'Partículas';

  @override
  String get settingsCelebrationsKnobDescClearCenter =>
      'Espaço vazio no centro';

  @override
  String get settingsCelebrationsKnobDescCount => 'Quantas partículas voam';

  @override
  String get settingsCelebrationsKnobDescFallout =>
      'Quão longe as faíscas descem';

  @override
  String get settingsCelebrationsKnobDescFanSpread => 'Largura do ventilador';

  @override
  String get settingsCelebrationsKnobDescGlow => 'Força do brilho';

  @override
  String get settingsCelebrationsKnobDescGravity =>
      'Com que rapidez as partículas caem';

  @override
  String get settingsCelebrationsKnobDescHalo => 'Força do halo';

  @override
  String get settingsCelebrationsKnobDescInnerRing => 'Tamanho do anel interno';

  @override
  String get settingsCelebrationsKnobDescLaunch => 'Atraso antes da explosão';

  @override
  String get settingsCelebrationsKnobDescPop => 'Quando eles estouram';

  @override
  String get settingsCelebrationsKnobDescReach =>
      'Quão longe as partículas viajam';

  @override
  String get settingsCelebrationsKnobDescRise =>
      'Como as partículas altas sobem';

  @override
  String get settingsCelebrationsKnobDescSize =>
      'Qual é o tamanho de cada partícula';

  @override
  String get settingsCelebrationsKnobDescSpeedSpread =>
      'Variação na velocidade das partículas';

  @override
  String get settingsCelebrationsKnobDescSpin => 'Quão rápido as peças giram';

  @override
  String get settingsCelebrationsKnobDescSpread => 'Largura do spray';

  @override
  String get settingsCelebrationsKnobDescSway => 'Quanto as peças balançam';

  @override
  String get settingsCelebrationsKnobDescSwell => 'Quanto eles crescem';

  @override
  String get settingsCelebrationsKnobDescTrail => 'Comprimento de cada trilha';

  @override
  String get settingsCelebrationsKnobDescTwinkle => 'Quanta partículas piscam';

  @override
  String get settingsCelebrationsKnobDescUpward => 'Quão fortemente eles sobem';

  @override
  String get settingsCelebrationsKnobDescWobble => 'Quanto as peças oscilam';

  @override
  String get settingsCelebrationsKnobFallout => 'Precipitação';

  @override
  String get settingsCelebrationsKnobFanSpread => 'Propagação de fãs';

  @override
  String get settingsCelebrationsKnobGlow => 'Brilho';

  @override
  String get settingsCelebrationsKnobGravity => 'Gravidade';

  @override
  String get settingsCelebrationsKnobHalo => 'auréola';

  @override
  String get settingsCelebrationsKnobInnerRing => 'Anel interno';

  @override
  String get settingsCelebrationsKnobLaunch => 'Hora de lançamento';

  @override
  String get settingsCelebrationsKnobPop => 'Ponto pop';

  @override
  String get settingsCelebrationsKnobReach => 'Alcance';

  @override
  String get settingsCelebrationsKnobRise => 'Altura de subida';

  @override
  String get settingsCelebrationsKnobSize => 'Tamanho';

  @override
  String get settingsCelebrationsKnobSpeedSpread => 'Variação de velocidade';

  @override
  String get settingsCelebrationsKnobSpin => 'Girar';

  @override
  String get settingsCelebrationsKnobSpread => 'Espalhe arco';

  @override
  String get settingsCelebrationsKnobSway => 'Balançar';

  @override
  String get settingsCelebrationsKnobSwell => 'Inchar';

  @override
  String get settingsCelebrationsKnobTrail => 'Comprimento da trilha';

  @override
  String get settingsCelebrationsKnobTwinkle => 'Brilha';

  @override
  String get settingsCelebrationsKnobUpward => 'Subir';

  @override
  String get settingsCelebrationsKnobWobble => 'Oscilação';

  @override
  String get settingsCelebrationsPlaygroundHint =>
      'Toque na linha destacada para visualizar';

  @override
  String get settingsCelebrationsPlaygroundLiveNote =>
      'As alterações são salvas e aplicadas em qualquer lugar instantaneamente';

  @override
  String get settingsCelebrationsPreviewChecklistItem => 'Verifique-me';

  @override
  String get settingsCelebrationsPreviewDescription =>
      'Toque em um controle para reproduzir o estilo selecionado.';

  @override
  String get settingsCelebrationsPreviewDone => 'Concluído';

  @override
  String get settingsCelebrationsPreviewHabit => 'Hábito';

  @override
  String get settingsCelebrationsPreviewSample1 => 'Caminhada matinal';

  @override
  String get settingsCelebrationsPreviewSample2 => 'Concluir o relatório';

  @override
  String get settingsCelebrationsPreviewSample3 => 'Regue as plantas';

  @override
  String get settingsCelebrationsPreviewTitle => 'Experimenta';

  @override
  String get settingsCelebrationsReplay => 'Repetir';

  @override
  String get settingsCelebrationsResetToast =>
      'Estilo redefinido para o padrão';

  @override
  String get settingsCelebrationsResetToDefault => 'Redefinir para o padrão';

  @override
  String get settingsCelebrationsResetUndo => 'Desfazer';

  @override
  String get settingsCelebrationsSectionDescription =>
      'Faça um floreio ao terminar algo. Desligar um mantém a conclusão e sua sensação tátil – apenas pula a animação.';

  @override
  String get settingsCelebrationsSectionTitle => 'Celebrações de conclusão';

  @override
  String get settingsCelebrationsStyleDescription =>
      'Toque em um cartão para visualizar um estilo de celebração e personalizá-lo.';

  @override
  String get settingsCelebrationsStyleTitle => 'Estilo';

  @override
  String get settingsCelebrationsSubtitle => 'Celebrações de conclusão';

  @override
  String get settingsCelebrationsTasksDescription =>
      'Brilho e faíscas quando você move uma tarefa para Concluído';

  @override
  String get settingsCelebrationsTasksTitle => 'Tarefas';

  @override
  String get settingsCelebrationsTitle => 'Animações';

  @override
  String get settingsCelebrationsVariantBubbles => 'Bolhas';

  @override
  String get settingsCelebrationsVariantCombine => 'Combine dois';

  @override
  String get settingsCelebrationsVariantCombineDescription =>
      'Dois estilos aleatórios, em camadas, de cada vez';

  @override
  String get settingsCelebrationsVariantConfetti => 'Confete';

  @override
  String get settingsCelebrationsVariantEmbers => 'Brasas';

  @override
  String get settingsCelebrationsVariantFireworks => 'Fogos de artifício';

  @override
  String get settingsCelebrationsVariantRandom => 'Aleatório';

  @override
  String get settingsCelebrationsVariantRandomDescription =>
      'Um estilo novo em cada finalização';

  @override
  String get settingsCelebrationsVariantSparks => 'Faíscas';

  @override
  String get settingsCompanionSubtitle => 'Aparência, voz e personalidade';

  @override
  String get settingsCompanionTitle => 'Acompanhante';

  @override
  String get settingsConflictsTitle => 'Conflitos de sincronização';

  @override
  String get settingsDashboardDetailsLabel => 'Editar painel';

  @override
  String get settingsDashboardSaveLabel => 'Guardar';

  @override
  String get settingsDashboardsCreateTitle => 'Criar painel';

  @override
  String get settingsDashboardsEmptyState => 'Ainda não há painéis';

  @override
  String get settingsDashboardsEmptyStateHint =>
      'Toque no botão + para criar seu primeiro painel.';

  @override
  String get settingsDashboardsErrorLoading => 'Erro ao carregar painéis';

  @override
  String settingsDashboardsNoMatchQuery(String query) {
    return 'Nenhum painel corresponde a \"$query\"';
  }

  @override
  String get settingsDashboardsSearchHint => 'Painéis de pesquisa…';

  @override
  String get settingsDashboardsSubtitle =>
      'Personaliza as vistas do teu painel';

  @override
  String get settingsDashboardsTitle => 'Painéis';

  @override
  String settingsDefinitionCreatedAt(String timestamp) {
    return 'Data de criação: $timestamp';
  }

  @override
  String get settingsDefinitionsSubtitle =>
      'Hábitos, categorias, rótulos, painéis e mensuráveis';

  @override
  String get settingsDefinitionsTitle => 'Definições';

  @override
  String settingsDefinitionUpdatedAt(String timestamp) {
    return 'Última modificação: $timestamp';
  }

  @override
  String get settingsFlagsEmptySearch =>
      'Nenhuma sinalização corresponde à tua pesquisa';

  @override
  String get settingsFlagsEmptySearchSectionsHint =>
      'Procurando Hábitos, Projetos ou Daily OS? Eles ficam em Configurações → Seções.';

  @override
  String get settingsFlagsGroupAdvanced => 'AVANÇADO E EXPERIMENTAL';

  @override
  String get settingsFlagsGroupPreferences => 'PREFERÊNCIAS';

  @override
  String get settingsFlagsSearchHint => 'Sinalizadores de pesquisa';

  @override
  String get settingsFlagsSubtitle =>
      'Configurar sinalizadores e opções de recursos';

  @override
  String get settingsFlagsTitle => 'Sinalizadores de configuração';

  @override
  String get settingsGitHubSubtitle =>
      'Seu token para vincular pull requests às tarefas';

  @override
  String get settingsGitHubTitle => 'GitHub';

  @override
  String get settingsHabitsCreateTitle => 'Criar hábito';

  @override
  String get settingsHabitsDeleteTooltip => 'Excluir hábito';

  @override
  String get settingsHabitsDescriptionLabel => 'Descrição (opcional)';

  @override
  String get settingsHabitsEmptyState => 'Ainda não há hábitos';

  @override
  String get settingsHabitsEmptyStateHint =>
      'Toque no botão + para criar seu primeiro hábito.';

  @override
  String get settingsHabitsErrorLoading => 'Erro ao carregar hábitos';

  @override
  String get settingsHabitsNameLabel => 'Nome do hábito';

  @override
  String settingsHabitsNoMatchQuery(String query) {
    return 'Nenhum hábito corresponde a \"$query\"';
  }

  @override
  String get settingsHabitsPrivateLabel => 'Privado:';

  @override
  String get settingsHabitsSaveLabel => 'Guardar';

  @override
  String get settingsHabitsSearchHint => 'Hábitos de pesquisa…';

  @override
  String get settingsHabitsSubtitle => 'Gere os teus hábitos e rotinas';

  @override
  String get settingsHabitsTitle => 'Hábitos';

  @override
  String get settingsHealthImportAccessHint =>
      'Não foi possível ler alguns dados. Se você desativou o acesso do Lotti nas configurações de privacidade de saúde do seu dispositivo, o Lotti não pode solicitá-lo de novo — reative-o lá.';

  @override
  String get settingsHealthImportActivity => 'Atividade';

  @override
  String get settingsHealthImportActivityDescription =>
      'Passos, andares subidos e distância percorrida a pé';

  @override
  String get settingsHealthImportAll => 'Importar tudo';

  @override
  String get settingsHealthImportBloodPressure => 'Pressão arterial';

  @override
  String get settingsHealthImportBloodPressureDescription =>
      'Valores sistólicos e diastólicos';

  @override
  String get settingsHealthImportBodyMeasurement => 'Medidas corporais';

  @override
  String get settingsHealthImportBodyMeasurementDescription =>
      'Peso, gordura corporal, IMC e altura';

  @override
  String get settingsHealthImportDataSectionTitle => 'Dados para importar';

  @override
  String get settingsHealthImportFromDate => 'Começar';

  @override
  String get settingsHealthImportHeartRate => 'Frequência cardíaca';

  @override
  String get settingsHealthImportHeartRateDescription =>
      'Em repouso, caminhando e variabilidade';

  @override
  String get settingsHealthImportOpenSettings => 'Abrir configurações';

  @override
  String settingsHealthImportQuickRange(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Últimos $days dias',
      one: 'Último dia',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportRangeSectionTitle => 'Período';

  @override
  String get settingsHealthImportSleep => 'Sono';

  @override
  String get settingsHealthImportSleepDescription =>
      'Tempo na cama e fases do sono';

  @override
  String get settingsHealthImportStatusFailed =>
      'Falha na importação — verifique os registros';

  @override
  String settingsHealthImportStatusImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dados importados',
      one: '1 dado importado',
      zero: 'Nenhum dado novo',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportStatusNoDataOrAccess =>
      'Sem dados — verifique o acesso do Lotti no seu app de saúde';

  @override
  String get settingsHealthImportStatusPermissionDenied =>
      'Acesso negado — permita o Lotti no seu app de saúde';

  @override
  String get settingsHealthImportStatusRunning => 'Importando…';

  @override
  String get settingsHealthImportStatusUnsupportedType =>
      'Esse tipo de dado não é mais suportado';

  @override
  String get settingsHealthImportSubtitle =>
      'Importe do Apple Saúde ou Health Connect';

  @override
  String get settingsHealthImportTitle => 'Importação de Saúde';

  @override
  String get settingsHealthImportToDate => 'Fim';

  @override
  String get settingsHealthImportUnavailable =>
      'Os dados de saúde só estão disponíveis no iOS e no Android';

  @override
  String get settingsHealthImportWorkout => 'Treinos';

  @override
  String get settingsHealthImportWorkoutDescription =>
      'Treinos com distância e energia gasta';

  @override
  String get settingsKeyboardShortcutsSubtitle =>
      'Aprenda as combinações de teclado para navegação e edição mais rápidas na área de trabalho';

  @override
  String get settingsKeyboardShortcutsTitle => 'Atalhos de teclado';

  @override
  String get settingsLabelsCategoriesAdd => 'Adicionar categoria';

  @override
  String get settingsLabelsCategoriesHeading => 'Categorias aplicáveis';

  @override
  String get settingsLabelsCategoriesNone => 'Aplica-se a todas as categorias';

  @override
  String get settingsLabelsCategoriesRemoveTooltip => 'Remover';

  @override
  String get settingsLabelsColorHeading => 'Cor';

  @override
  String get settingsLabelsColorSubheading => 'Predefinições rápidas';

  @override
  String get settingsLabelsCreateTitle => 'Criar etiqueta';

  @override
  String get settingsLabelsDeleteConfirmAction => 'Excluir';

  @override
  String settingsLabelsDeleteConfirmMessage(Object labelName) {
    return 'Tem certeza de que deseja excluir \"$labelName\"? As tarefas com este rótulo perderão a atribuição.';
  }

  @override
  String get settingsLabelsDeleteConfirmTitle => 'Eliminar etiqueta';

  @override
  String settingsLabelsDeleteSuccess(Object labelName) {
    return 'Rótulo \"$labelName\" excluído';
  }

  @override
  String get settingsLabelsDescriptionHint =>
      'Explique quando aplicar este rótulo';

  @override
  String get settingsLabelsDescriptionLabel => 'Descrição (opcional)';

  @override
  String get settingsLabelsEditTitle => 'Editar etiqueta';

  @override
  String get settingsLabelsEmptyState => 'Ainda não há rótulos';

  @override
  String get settingsLabelsEmptyStateHint =>
      'Toque no botão + para criar sua primeira etiqueta.';

  @override
  String get settingsLabelsErrorLoading => 'Falha ao carregar rótulos';

  @override
  String get settingsLabelsNameHint =>
      'Bug, bloqueador de lançamento, sincronização…';

  @override
  String get settingsLabelsNameLabel => 'Nome da etiqueta';

  @override
  String settingsLabelsNoMatchCreate(String query) {
    return 'Criar rótulo \"$query\"';
  }

  @override
  String settingsLabelsNoMatchQuery(String query) {
    return 'Nenhum rótulo corresponde a \"$query\"';
  }

  @override
  String get settingsLabelsPrivateDescription =>
      'Visível apenas quando entradas privadas são mostradas';

  @override
  String get settingsLabelsPrivateTitle => 'Privado';

  @override
  String get settingsLabelsSearchHint => 'Pesquisar rótulos…';

  @override
  String get settingsLabelsSubtitle =>
      'Organize tarefas com etiquetas coloridas';

  @override
  String get settingsLabelsTitle => 'Etiquetas';

  @override
  String settingsLabelsUsageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas',
      one: '1 tarefa',
    );
    return '$_temp0';
  }

  @override
  String get settingsLoggingDomainsSubtitle =>
      'Controlar quais domínios gravam no log';

  @override
  String get settingsLoggingDomainsTitle => 'Domínios de registo';

  @override
  String get settingsLoggingGlobalToggle => 'Habilitar registro em log';

  @override
  String get settingsLoggingGlobalToggleSubtitle =>
      'Chave mestre para todos os registros';

  @override
  String get settingsLoggingSlowQueries => 'Consultas lentas ao banco de dados';

  @override
  String get settingsLoggingSlowQueriesSubtitle =>
      'Grava consultas lentas em slow_queries-YYYY-MM-DD.log';

  @override
  String get settingsMaintenanceOnboardingAnimationGallerySubtitle =>
      'Compare animações de boas-vindas + conecte a página ao vivo (depuração)';

  @override
  String get settingsMaintenanceOnboardingAnimationGalleryTitle =>
      'Galeria de animação de integração';

  @override
  String get settingsMaintenanceOnboardingWelcomeSubtitle =>
      'Visualize os blocos de boas-vindas + provedor do FTUE (depuração)';

  @override
  String get settingsMaintenanceOnboardingWelcomeTitle =>
      'Mostrar boas-vindas à integração';

  @override
  String get settingsMaintenanceTitle => 'Manutenção';

  @override
  String get settingsManualLanguageCzechTitle => 'Checo';

  @override
  String get settingsManualLanguageDanishTitle => 'Dinamarquês';

  @override
  String get settingsManualLanguageDutchTitle => 'Holandês';

  @override
  String get settingsManualLanguageEnglishTitle => 'Inglês';

  @override
  String get settingsManualLanguageFollowSystemSubtitle =>
      'Use o idioma do seu dispositivo no Lotti. No Manual, use esse idioma quando houver suporte; caso contrário, use o inglês.';

  @override
  String get settingsManualLanguageFollowSystemTitle => 'Seguir o sistema';

  @override
  String get settingsManualLanguageFrenchTitle => 'Francês';

  @override
  String get settingsManualLanguageGermanTitle => 'Alemão';

  @override
  String get settingsManualLanguageItalianTitle => 'Italiano';

  @override
  String get settingsManualLanguagePortugueseTitle => 'Português';

  @override
  String get settingsManualLanguageRomanianTitle => 'Romeno';

  @override
  String get settingsManualLanguageSpanishTitle => 'Espanhol';

  @override
  String get settingsManualLanguageSwedishTitle => 'Sueco';

  @override
  String get settingsManualLanguageTitle => 'Idioma';

  @override
  String get settingsMatrixAcceptVerificationLabel =>
      'Outro dispositivo mostra emojis, continue';

  @override
  String get settingsMatrixCancel => 'Cancelar';

  @override
  String get settingsMatrixContinueVerificationLabel =>
      'Aceite em outro dispositivo para continuar';

  @override
  String get settingsMatrixDiagnosticCopied =>
      'Informações de diagnóstico copiadas para a área de transferência';

  @override
  String get settingsMatrixDiagnosticCopyButton =>
      'Copiar para a área de transferência';

  @override
  String get settingsMatrixDiagnosticDialogTitle =>
      'Informações de diagnóstico da sincronização';

  @override
  String get settingsMatrixDiagnosticShowButton => 'Detalhes técnicos';

  @override
  String get settingsMatrixLastUpdated => 'Última atualização:';

  @override
  String get settingsMatrixMaintenanceSubtitle =>
      'Manutenção e recuperação do Matrix';

  @override
  String get settingsMatrixMaintenanceTitle => 'Manutenção';

  @override
  String get settingsMatrixMetrics => 'Métricas de sincronização';

  @override
  String get settingsMatrixNextPage => 'Próxima página';

  @override
  String get settingsMatrixPreviousPage => 'Página anterior';

  @override
  String get settingsMatrixSentMessagesLabel => 'Mensagens enviadas:';

  @override
  String settingsMatrixSentMessageType(String eventType) {
    return 'Enviado ($eventType)';
  }

  @override
  String get settingsMatrixStartVerificationLabel => 'Iniciar verificação';

  @override
  String get settingsMatrixStatsTitle => 'Estatísticas do Matrix';

  @override
  String get settingsMatrixTitle => 'Configurações de sincronização';

  @override
  String get settingsMatrixVerificationCancelledLabel =>
      'Cancelado em outro dispositivo...';

  @override
  String get settingsMatrixVerificationSuccessConfirm => 'Entendi';

  @override
  String get settingsMatrixVerifyLabel => 'Verificar';

  @override
  String get settingsMeasurableAggregationHelper =>
      'Como as entradas de um dia se combinam nos gráficos';

  @override
  String get settingsMeasurableAggregationLabel => 'Tipo de agregação padrão';

  @override
  String get settingsMeasurableChoiceAdd => 'Adicionar opção';

  @override
  String settingsMeasurableChoiceArchive(String title) {
    return 'Arquivar $title';
  }

  @override
  String get settingsMeasurableChoiceNameHint => 'Nome da opção';

  @override
  String get settingsMeasurableChoiceNameRequired => 'Dê um nome a esta opção';

  @override
  String settingsMeasurableChoiceReorder(String title) {
    return 'Mover $title';
  }

  @override
  String settingsMeasurableChoiceRestore(String title) {
    return 'Restaurar $title';
  }

  @override
  String get settingsMeasurableChoicesArchivedDescription =>
      'Ocultas ao registrar; as entradas que as usaram continuam mostrando o nome.';

  @override
  String get settingsMeasurableChoicesArchivedTitle => 'Opções arquivadas';

  @override
  String get settingsMeasurableChoicesDescription =>
      'Ao registrar, você escolhe uma delas. Renomeie ou reordene quando quiser – as entradas já registradas mantêm a opção.';

  @override
  String get settingsMeasurableChoicesRequired =>
      'Adicione pelo menos uma opção';

  @override
  String get settingsMeasurableChoicesTitle => 'Opções de resposta';

  @override
  String get settingsMeasurableDeleteTooltip => 'Excluir tipo mensurável';

  @override
  String get settingsMeasurableDescriptionLabel => 'Descrição (opcional)';

  @override
  String get settingsMeasurableDetailsLabel => 'Editar mensurável';

  @override
  String get settingsMeasurableNameLabel => 'Nome mensurável';

  @override
  String get settingsMeasurablePrivateLabel => 'Privado:';

  @override
  String get settingsMeasurableSaveLabel => 'Guardar';

  @override
  String get settingsMeasurablesCreateTitle => 'Criar mensurável';

  @override
  String get settingsMeasurablesEmptyState => 'Ainda não há mensuráveis';

  @override
  String get settingsMeasurablesEmptyStateHint =>
      'Mensuráveis são valores que você acompanha ao longo do tempo – peso, água, passos ou uma opção como o quanto você se sente descansado.';

  @override
  String get settingsMeasurablesErrorLoading => 'Erro ao carregar mensuráveis';

  @override
  String settingsMeasurablesNoMatchQuery(String query) {
    return 'Nenhum mensurável corresponde a \"$query\"';
  }

  @override
  String get settingsMeasurablesSearchHint => 'Pesquisar mensuráveis…';

  @override
  String get settingsMeasurablesSubtitle =>
      'Configurar tipos de dados mensuráveis';

  @override
  String get settingsMeasurablesTitle => 'Mensuráveis';

  @override
  String get settingsMeasurableUnitLabel => 'Abreviatura da unidade (opcional)';

  @override
  String get settingsMeasurableValueKindChoice => 'Opção';

  @override
  String get settingsMeasurableValueKindHelper =>
      'Um número com unidade, ou uma das opções que você define';

  @override
  String get settingsMeasurableValueKindLabel => 'Registado como';

  @override
  String get settingsMeasurableValueKindNumber => 'Número';

  @override
  String get settingsNotificationsAgentCopyDescription =>
      'Um aviso de objetivo ou de contacto usa as palavras do banner do agente em vez de uma linha fixa. Pode mencionar detalhes e aparece no ecrã de bloqueio.';

  @override
  String get settingsNotificationsAgentCopyTitle =>
      'Avisos nas palavras do agente';

  @override
  String get settingsNotificationsAllowTitle => 'Permitir notificações';

  @override
  String get settingsNotificationsBadgeDescription =>
      'Mostra no ícone da app quantas tarefas estão em curso.';

  @override
  String get settingsNotificationsBadgeTitle =>
      'Número de tarefas no ícone da app';

  @override
  String get settingsNotificationsCheckInRemindersDescription =>
      'Quando está na hora de entrar em contacto com alguém.';

  @override
  String get settingsNotificationsCheckInRemindersTitle =>
      'Lembretes de contacto';

  @override
  String get settingsNotificationsExplanation =>
      'Os avisos chegam pelas notificações do teu dispositivo. Escolhe o que merece uma notificação. Tudo, exceto os lembretes de hábitos, fica também no sino do Lotti.';

  @override
  String get settingsNotificationsGoalAlertsDescription =>
      'Quando um objetivo sai do rumo.';

  @override
  String get settingsNotificationsGoalAlertsTitle => 'Avisos de objetivos';

  @override
  String get settingsNotificationsHabitAutoCompletionsDescription =>
      'Quando o Lotti assinala um hábito por ti a partir dos teus dados.';

  @override
  String get settingsNotificationsHabitAutoCompletionsTitle =>
      'Hábitos assinalados automaticamente';

  @override
  String get settingsNotificationsHabitRemindersDescription =>
      'À hora que definiste num hábito.';

  @override
  String get settingsNotificationsHabitRemindersTitle => 'Lembretes de hábitos';

  @override
  String get settingsNotificationsKindsHeading => 'Avisar-me sobre';

  @override
  String get settingsNotificationsKindsNote =>
      'Desligar um tipo só para os seus avisos. As suas entradas continuam a aparecer no sino, exceto os lembretes de hábitos, que não têm entrada aí.';

  @override
  String get settingsNotificationsSubtitle =>
      'Que avisos te chegam como notificação';

  @override
  String get settingsNotificationsSyncConflictsDescription =>
      'Quando uma entrada foi editada em dois dispositivos e precisa da tua revisão.';

  @override
  String get settingsNotificationsSyncConflictsTitle =>
      'Conflitos de sincronização';

  @override
  String get settingsNotificationsTaskSuggestionsDescription =>
      'Quando um agente tem sugestões sobre uma tarefa ou uma tarefa está atrasada.';

  @override
  String get settingsNotificationsTaskSuggestionsTitle =>
      'Sugestões de tarefas';

  @override
  String get settingsNotificationsTitle => 'Notificações';

  @override
  String get settingsNotificationsWordingHeading => 'Formulação';

  @override
  String get settingsOnboardingActionSubtitle =>
      'Reabra o fluxo de boas-vindas – conecte seu cérebro de IA e crie uma tarefa';

  @override
  String get settingsOnboardingMetricsSubtitle =>
      'Funil FTUE – instalação, ativação, retenção (depuração)';

  @override
  String get settingsOnboardingMetricsTitle => 'Métricas de integração';

  @override
  String get settingsOnboardingReplayTitle => 'Repetir a integração';

  @override
  String get settingsOnboardingStartTitle => 'Iniciar a integração';

  @override
  String get settingsOnboardingStatusActivated =>
      'Você criou sua primeira tarefa de IA';

  @override
  String get settingsOnboardingStatusLoading => 'Carregando…';

  @override
  String get settingsOnboardingStatusNotActivated => 'Ainda não começou';

  @override
  String get settingsOnboardingStatusTitle => 'Estado';

  @override
  String get settingsOnboardingSubtitle =>
      'Repita o fluxo de boas-vindas a qualquer momento';

  @override
  String get settingsOnboardingTestResetConfirm => 'Redefinir';

  @override
  String get settingsOnboardingTestResetConfirmQuestion =>
      'Limpar histórico e métricas de solicitações de integração? Os planos do Daily OS existentes permanecem, portanto, use um perfil limpo para testar o passo a passo completo do Daily OS na primeira execução.';

  @override
  String get settingsOnboardingTestResetSubtitle =>
      'Limpar o histórico e as métricas de prompts; os planos existentes do Daily OS mantêm-se (depuração)';

  @override
  String get settingsOnboardingTestResetTitle =>
      'Redefinir o estado do teste de integração';

  @override
  String get settingsOnboardingTitle => 'Integração';

  @override
  String get settingsOptionsTitle => 'Opções';

  @override
  String get settingsPreferencesSubtitle =>
      'Tema, animações, notificações, fala e atalhos';

  @override
  String get settingsPreferencesTitle => 'Preferências';

  @override
  String get settingsResetGeminiConfirm => 'Redefinir';

  @override
  String get settingsResetGeminiConfirmQuestion =>
      'Isso mostrará a caixa de diálogo de configuração do Gemini novamente. Continuar?';

  @override
  String get settingsResetGeminiSubtitle =>
      'Mostrar a caixa de diálogo de configuração do Gemini AI novamente';

  @override
  String get settingsResetGeminiTitle =>
      'Repor a caixa de diálogo de configuração do Gemini';

  @override
  String get settingsResetHintsConfirm => 'Confirmar';

  @override
  String get settingsResetHintsConfirmQuestion =>
      'Redefinir dicas no aplicativo exibidas no aplicativo?';

  @override
  String settingsResetHintsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Redefinir $count dicas',
      one: 'Redefinir uma dica',
      zero: 'Redefinir zero dicas',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetHintsSubtitle =>
      'Dicas claras e de integração únicas';

  @override
  String get settingsResetHintsTitle => 'Repor dicas na app';

  @override
  String get settingsSaveFailedToast =>
      'Não foi possível guardar as tuas alterações';

  @override
  String get settingsSectionsIntro =>
      'Cada seção que você ativa ganha seu próprio lugar na navegação. Desativá-la apenas a oculta — nada do que você registrou é excluído.';

  @override
  String get settingsSectionsSubtitle =>
      'Escolha quais partes do Lotti você usa';

  @override
  String get settingsSectionsTitle => 'Secções';

  @override
  String get settingsSpeechDictionaryAllCategories => 'Todas as categorias';

  @override
  String get settingsSpeechDictionaryCategoriesChoose => 'Escolher categorias';

  @override
  String get settingsSpeechDictionaryCategoriesDescription =>
      'Usa este termo só para gravações destas categorias, para que o jargão não se infiltre em transcrições alheias. Sem seleção, aplica-se em todo o lado.';

  @override
  String get settingsSpeechDictionaryCategoriesHeading => 'Categorias';

  @override
  String get settingsSpeechDictionaryCreateTitle => 'Adicionar termo';

  @override
  String settingsSpeechDictionaryDeleteConfirmMessage(String term) {
    return '«$term» deixará de ser usado para corrigir transcrições.';
  }

  @override
  String get settingsSpeechDictionaryDeleteConfirmTitle => 'Eliminar termo';

  @override
  String settingsSpeechDictionaryDeleteSuccess(String term) {
    return 'Termo «$term» eliminado';
  }

  @override
  String get settingsSpeechDictionaryEditTitle => 'Editar termo';

  @override
  String get settingsSpeechDictionaryEmptyState => 'Ainda não há termos';

  @override
  String get settingsSpeechDictionaryEmptyStateHint =>
      'Adiciona nomes, lugares e jargão que o reconhecimento de voz escreve mal.';

  @override
  String get settingsSpeechDictionaryErrorEmpty => 'Escreve um termo';

  @override
  String get settingsSpeechDictionaryErrorLoading =>
      'Não foi possível carregar o dicionário';

  @override
  String get settingsSpeechDictionaryMisheardDescription =>
      'Grafias com que este termo costuma sair, separadas por ponto e vírgula. Ajudam o passo de correção a detetá-lo, que continua a decidir pelo contexto.';

  @override
  String get settingsSpeechDictionaryMisheardHeading => 'Mal ouvido como';

  @override
  String get settingsSpeechDictionaryMisheardHint =>
      'Cuban Eddies; Cooper Netties';

  @override
  String settingsSpeechDictionaryNoMatchCreate(String query) {
    return 'Adicionar «$query»';
  }

  @override
  String settingsSpeechDictionaryNoMatchQuery(String query) {
    return 'Nenhum termo corresponde a «$query»';
  }

  @override
  String get settingsSpeechDictionarySearchHint => 'Pesquisar termos…';

  @override
  String get settingsSpeechDictionarySubtitle =>
      'Nomes, lugares e jargão para a transcrição';

  @override
  String get settingsSpeechDictionaryTermHint => 'Kubernetes';

  @override
  String get settingsSpeechDictionaryTermLabel => 'Termo';

  @override
  String get settingsSpeechDictionaryTitle => 'Dicionário de voz';

  @override
  String get settingsSpeechSubtitle => 'Voz e leitura em voz alta';

  @override
  String get settingsSpeechTitle => 'Fala';

  @override
  String get settingsSyncConflictsSubtitle =>
      'Resolve conflitos de sincronização';

  @override
  String get settingsSyncNodeProfileCapabilitiesEmpty =>
      'Nenhum detectado — o acionamento automático da inferência de áudio sincronizado não terá como alvo este dispositivo.';

  @override
  String get settingsSyncNodeProfileCapabilitiesLabel =>
      'Capacidades de IA detectadas';

  @override
  String get settingsSyncNodeProfileCapabilityOllamaLlm => 'Ollama LLM';

  @override
  String get settingsSyncNodeProfileCapabilityOmlxLlm => 'oMLX LLM';

  @override
  String get settingsSyncNodeProfileCapabilityVoxtral => 'Voxtral (local)';

  @override
  String get settingsSyncNodeProfileCapabilityWhisper => 'Whisper (local)';

  @override
  String get settingsSyncNodeProfileDisplayNameHelper =>
      'Visível para seus outros dispositivos ao escolher em qual deles fixar um perfil.';

  @override
  String get settingsSyncNodeProfileDisplayNameLabel =>
      'Nome de exibição do dispositivo';

  @override
  String get settingsSyncNodeProfileKnownNodesEmpty =>
      'Nenhum outro dispositivo publicou um perfil ainda.';

  @override
  String get settingsSyncNodeProfileKnownNodesTitle =>
      'Dispositivos de sincronização conhecidos';

  @override
  String get settingsSyncNodeProfileSaveButton => 'Guardar';

  @override
  String get settingsSyncNodeProfileSubtitle =>
      'Nome e capacidades do dispositivo';

  @override
  String get settingsSyncNodeProfileTitle => 'Este dispositivo';

  @override
  String get settingsSyncOutboxTitle => 'Caixa de saída da sincronização';

  @override
  String get settingsSyncStatsSubtitle =>
      'Inspecione as métricas do pipeline de sincronização';

  @override
  String get settingsSyncSubtitle =>
      'Configurar sincronização e visualizar estatísticas';

  @override
  String get settingsSystemHealthSubtitle =>
      'Analise os registros recentes e copie um relatório compartilhável';

  @override
  String get settingsSystemHealthTitle => 'Estado do sistema';

  @override
  String get settingsThemingAutomatic => 'Automático';

  @override
  String get settingsThemingDark => 'Aparência escura';

  @override
  String get settingsThemingLight => 'Aparência clara';

  @override
  String get settingsThemingSubtitle =>
      'Personalize a aparência e os temas do aplicativo';

  @override
  String get settingsThemingTitle => 'Tema';

  @override
  String get settingsTreeCategoryEmptyBody =>
      'Escolha uma subconfiguração à esquerda.';

  @override
  String get settingsTreeEmptyStateBody =>
      'Escolha uma seção à esquerda para começar.';

  @override
  String get settingsTreeResizeHandleLabel =>
      'Redimensionar árvore de configurações';

  @override
  String get settingsTreeRootCrumb => 'Configurações';

  @override
  String get settingsWhatsNewSubtitle =>
      'Veja as últimas atualizações e recursos';

  @override
  String get settingsWhatsNewTitle => 'Novidades';

  @override
  String get settingsYearInSpaceSubtitle => 'Voa pelo teu último ano em 3D';

  @override
  String get sherpaAllFamilies => 'Todas as famílias';

  @override
  String sherpaCatalogMatches(int count, int total) {
    return '$count de $total modelos';
  }

  @override
  String sherpaDeleteModel(String model) {
    return 'Remover $model deste dispositivo';
  }

  @override
  String get sherpaDownloadAction => 'Baixar';

  @override
  String sherpaDownloadModel(String model) {
    return 'Baixar $model';
  }

  @override
  String get sherpaInstalledModelsTitle => 'Modelos instalados';

  @override
  String get sherpaInstallingModel => 'Instalando modelo';

  @override
  String get sherpaLanguageCantonese => 'Cantonês';

  @override
  String get sherpaModelCatalogTitle => 'Catálogo de modelos';

  @override
  String get sherpaModelConfigurationError =>
      'O modelo foi descarregado, mas não foi possível guardar a sua configuração.';

  @override
  String get sherpaModelError =>
      'A operação do modelo falhou. Tenta novamente.';

  @override
  String get sherpaModelFamily => 'Família de modelos';

  @override
  String get sherpaModelInstalled => 'Descarregado';

  @override
  String get sherpaModelNotInstalled =>
      'Transfere um modelo para este dispositivo';

  @override
  String sherpaModelSizeGB(String size) {
    return '$size GB · Multilíngue';
  }

  @override
  String sherpaModelSizeMB(String size) {
    return '$size MB · Multilíngue';
  }

  @override
  String get sherpaProviderDescription =>
      'Transcreva neste dispositivo sem servidor. Baixe um modelo e selecione-o no seu perfil de inferência.';

  @override
  String get sidebarActiveSectionTitle => 'Atividade';

  @override
  String get sidebarActivityCollapseTooltip => 'Recolher atividade';

  @override
  String get sidebarActivityExpandTooltip => 'Expandir atividade';

  @override
  String get sidebarAudioRecordingStatusLabel => 'Gravação';

  @override
  String get sidebarRunningTimerLabel => 'Temporizador em execução';

  @override
  String get sidebarRunningTimerStopTooltip => 'Parar temporizador';

  @override
  String get sidebarTimerStatusLabel => 'Temporizador';

  @override
  String get sidebarToggleCollapseLabel => 'Recolher barra lateral';

  @override
  String get sidebarToggleExpandLabel => 'Expandir barra lateral';

  @override
  String sidebarWakesActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ativos',
      one: '1 ativo',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesCancelTooltip => 'Cancelar agente';

  @override
  String get sidebarWakesHeader => 'Agentes';

  @override
  String get sidebarWakesNow => 'agora';

  @override
  String get sidebarWakesOpenList => 'Abrir lista';

  @override
  String get sidebarWakesOpenTask => 'Abrir tarefa';

  @override
  String sidebarWakesQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count na fila',
      one: '1 na fila',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesQueuedLabel => 'Na fila';

  @override
  String get sidebarWakesWorkingLabel => 'A trabalhar';

  @override
  String get skillsSectionTitle => 'Habilidades';

  @override
  String get socialImportAddFile => 'Adicionar outro ficheiro';

  @override
  String get socialImportAnother => 'Importar outra exportação';

  @override
  String get socialImportBrokenBody =>
      'Este dispositivo não conseguiu guardar um ficheiro. Verifica se há espaço livre e continua. Nada é importado duas vezes.';

  @override
  String get socialImportBrokenTitle => 'A importação parou';

  @override
  String get socialImportCanLeave =>
      'Podes sair desta página. A importação continua.';

  @override
  String get socialImportCategory => 'Categoria (opcional)';

  @override
  String socialImportChartLabel(
    int count,
    String from,
    String to,
    String year,
  ) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Publicações por ano, de $from a $to. A maioria em $year: $countString.';
  }

  @override
  String get socialImportChooseFiles => 'Escolher ficheiros ZIP';

  @override
  String get socialImportChooseOther => 'Escolher outro ficheiro';

  @override
  String get socialImportCityCredit => 'Nomes das cidades: GeoNames, CC BY 4.0';

  @override
  String get socialImportDamagedBody =>
      'A transferência pode estar incompleta. Transfere a exportação outra vez e escolhe o novo ficheiro.';

  @override
  String get socialImportDamagedTitle => 'Este ficheiro não pode ser lido';

  @override
  String socialImportDeletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString publicações que apagaste continuam apagadas.',
      one: '1 publicação que apagaste continua apagada.',
    );
    return '$_temp0';
  }

  @override
  String get socialImportDeleteZips =>
      'Já podes apagar os ficheiros ZIP. O Lotti tem as suas próprias cópias das fotos e dos vídeos.';

  @override
  String get socialImportDoneBody => 'Agora na tua cronologia.';

  @override
  String socialImportFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entradas não puderam ser guardadas',
      one: '1 entrada não pôde ser guardada',
    );
    return '$_temp0';
  }

  @override
  String get socialImportFilesTitle => '2. Adiciona os ficheiros aqui';

  @override
  String get socialImportGoOn => 'Continuar';

  @override
  String get socialImportGoToBeginning => 'Ir para o início';

  @override
  String get socialImportHtmlBody =>
      'O Lotti só lê o formato JSON. Pede de novo a exportação e escolhe JSON como formato.';

  @override
  String get socialImportHtmlTitle => 'Esta exportação está em HTML';

  @override
  String socialImportJoined(String date) {
    return 'Aderiste a $date. Esse será o início da tua cronologia.';
  }

  @override
  String socialImportKnownCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString publicações já estão aqui. As tuas notas, fotos e alterações ficam como estão.',
      one: '1 publicação já está aqui. As tuas notas, fotos e alterações ficam como estão.',
    );
    return '$_temp0';
  }

  @override
  String socialImportLeftOut(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString elementos não puderam ser importados',
      one: '1 elemento não pôde ser importado',
    );
    return '$_temp0';
  }

  @override
  String socialImportLikeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString publicações mostram os seus gostos',
      one: '1 publicação mostra os seus gostos',
    );
    return '$_temp0';
  }

  @override
  String socialImportMissing(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString fotos ou vídeos não estão na exportação',
      one: '1 foto ou vídeo não está na exportação',
    );
    return '$_temp0';
  }

  @override
  String socialImportNewPostCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString publicações novas',
      one: '1 publicação nova',
      zero: '0 publicações novas',
    );
    return '$_temp0';
  }

  @override
  String get socialImportNothingNew => 'Tudo nesta exportação já está aqui';

  @override
  String get socialImportPartBody =>
      'As publicações mencionam-nos, mas não estão nestes ficheiros. A tua exportação veio provavelmente em várias partes. Adiciona as outras ou importa sem eles.';

  @override
  String socialImportPartTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltam $countString fotos e vídeos',
      one: 'Falta 1 foto ou vídeo',
    );
    return '$_temp0';
  }

  @override
  String socialImportPhotoCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString fotos',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String socialImportPlaceCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString publicações têm um local',
      one: '1 publicação tem um local',
    );
    return '$_temp0';
  }

  @override
  String socialImportPostCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString publicações',
      one: '1 publicação',
      zero: '0 publicações',
    );
    return '$_temp0';
  }

  @override
  String get socialImportPrivacy =>
      'Os ficheiros são lidos neste dispositivo. As publicações importadas são depois sincronizadas com os teus próprios dispositivos, como todas as tuas entradas. Não são enviadas a nenhuma IA.';

  @override
  String socialImportProgress(int total, String year) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'de $totalString. Agora em $year.';
  }

  @override
  String get socialImportReading => 'A ler a tua exportação…';

  @override
  String get socialImportShowInLogbook => 'Mostrar no Diário de bordo';

  @override
  String socialImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $countString publicações',
      one: 'Importar 1 publicação',
    );
    return '$_temp0';
  }

  @override
  String get socialImportStep1Body =>
      'As tuas informações e permissões e, depois, exportar as tuas informações.';

  @override
  String get socialImportStep1Title => 'Abre a Central de Contas';

  @override
  String get socialImportStep2Body =>
      'No Instagram, escolhe também as tuas histórias. O formato HTML não pode ser lido.';

  @override
  String get socialImportStep2Title =>
      'Escolhe as publicações e JSON como formato';

  @override
  String get socialImportStep3Body =>
      'Pode demorar horas ou dias. Depois transfere os ficheiros ZIP.';

  @override
  String get socialImportStep3Title => 'Espera pelo e-mail';

  @override
  String get socialImportStepsTitle =>
      '1. Obtém a tua exportação do Facebook ou do Instagram';

  @override
  String get socialImportStop => 'Parar a importação';

  @override
  String socialImportStoppedBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Por importar: $countString. Nada é importado duas vezes, por isso podes continuar quando quiseres.';
  }

  @override
  String get socialImportStopping => 'A parar…';

  @override
  String socialImportStoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A exportação tem $countString histórias',
      one: 'A exportação tem 1 história',
    );
    return '$_temp0';
  }

  @override
  String get socialImportSubtitle =>
      'Traz publicações antigas para a tua cronologia';

  @override
  String get socialImportTitle => 'Importar redes sociais';

  @override
  String socialImportUndated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString publicações não têm data',
      one: '1 publicação não tem data',
    );
    return '$_temp0';
  }

  @override
  String get socialImportUnknownBody =>
      'Isto não parece uma exportação do Facebook, do Instagram ou do X. Verifica se escolheste o ficheiro certo.';

  @override
  String get socialImportUnknownTitle => 'Nenhuma publicação encontrada';

  @override
  String socialImportUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString fotos ou vídeos não podem ser lidos',
      one: '1 foto ou vídeo não pode ser lido',
    );
    return '$_temp0';
  }

  @override
  String socialImportVideoCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString vídeos',
      one: '1 vídeo',
    );
    return '$_temp0';
  }

  @override
  String get socialImportXStep1Body =>
      'A tua conta e, depois, Transferir um arquivo dos teus dados.';

  @override
  String get socialImportXStep1Title => 'Abre Definições e privacidade';

  @override
  String get socialImportXStep2Body =>
      'O X pede a tua palavra-passe e pode enviar-te um código.';

  @override
  String get socialImportXStep2Title => 'Confirma que és tu e pede o arquivo';

  @override
  String get socialImportXStep3Body =>
      'O X envia um e-mail e uma notificação quando o arquivo está pronto. Pode demorar um dia ou mais. Depois transfere o ficheiro ZIP.';

  @override
  String get socialImportXStep3Title => 'Espera pelo aviso';

  @override
  String get socialImportXStepsTitle => 'Ou obtém o teu arquivo do X';

  @override
  String get socialImportYourFiles => 'Os teus ficheiros';

  @override
  String get socialPostAddLikes => 'Adicionar gostos';

  @override
  String socialPostJoined(String platform) {
    return 'Aderiste ao $platform';
  }

  @override
  String socialPostLikes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString gostos',
      one: '1 gosto',
      zero: '0 gostos',
    );
    return '$_temp0';
  }

  @override
  String get socialPostLikesHint =>
      'Todas as reações juntas. Deixa vazio se não souberes.';

  @override
  String get socialPostLikesInvalid => 'Escreve um número inteiro.';

  @override
  String get socialPostLikesTitle => 'Gostos';

  @override
  String socialPostStory(String platform) {
    return 'História do $platform';
  }

  @override
  String socialPostWith(String names) {
    return 'com $names';
  }

  @override
  String get speechLanguageAfrikaans => 'Africanês';

  @override
  String get speechLanguageAlbanian => 'Albanês';

  @override
  String get speechLanguageAmharic => 'Amárico';

  @override
  String get speechLanguageArmenian => 'Arménio';

  @override
  String get speechLanguageAssamese => 'Assamês';

  @override
  String get speechLanguageAzerbaijani => 'Azerbaijano';

  @override
  String get speechLanguageBashkir => 'Bashkir';

  @override
  String get speechLanguageBelarusian => 'Bielorrusso';

  @override
  String get speechLanguageBosnian => 'Bósnio';

  @override
  String get speechLanguageBurmese => 'Birmanês';

  @override
  String get speechLanguageChineseSimplified => 'Chinês simplificado';

  @override
  String get speechLanguageChineseTraditional => 'Chinês tradicional';

  @override
  String get speechLanguageGeorgian => 'Georgiano';

  @override
  String get speechLanguageGujarati => 'Guzerate';

  @override
  String get speechLanguageIcelandic => 'Islandês';

  @override
  String get speechLanguageKannada => 'Canarim';

  @override
  String get speechLanguageKazakh => 'Cazaque';

  @override
  String get speechLanguageKhmer => 'Khmer';

  @override
  String get speechLanguageKurdishKurmanji => 'Curdo (Kurmancî)';

  @override
  String get speechLanguageKurdishSorani => 'Curdo (Soranî)';

  @override
  String get speechLanguageKyrgyz => 'Quirguiz';

  @override
  String get speechLanguageLao => 'Laosiano';

  @override
  String get speechLanguageMacedonian => 'Macedónio';

  @override
  String get speechLanguageMalay => 'Malaio';

  @override
  String get speechLanguageMalayalam => 'Malaiala';

  @override
  String get speechLanguageMarathi => 'Marata';

  @override
  String get speechLanguageMongolian => 'Mongol';

  @override
  String get speechLanguageNorwegianBokmal => 'Norueguês bokmål';

  @override
  String get speechLanguageNorwegianNynorsk => 'Norueguês nynorsk';

  @override
  String get speechLanguageOdia => 'Oriá';

  @override
  String get speechLanguagePersian => 'Persa';

  @override
  String get speechLanguagePunjabi => 'Panjabi';

  @override
  String get speechLanguageSerbianCyrillic => 'Sérvio (cirílico)';

  @override
  String get speechLanguageSerbianLatin => 'Sérvio (latim)';

  @override
  String get speechLanguageSinhala => 'Cingalês';

  @override
  String get speechLanguageTajik => 'Tajique';

  @override
  String get speechLanguageTamil => 'Tâmil';

  @override
  String get speechLanguageTatar => 'Tatar';

  @override
  String get speechLanguageTelugu => 'Telugu';

  @override
  String get speechLanguageTurkmen => 'Turcomano';

  @override
  String get speechLanguageUrdu => 'Urdu';

  @override
  String get speechLanguageUzbekCyrillic => 'Usbeque (cirílico)';

  @override
  String get speechLanguageUzbekLatin => 'Usbeque (latim)';

  @override
  String get speechModalSelectLanguage => 'Selecione o idioma';

  @override
  String get speechModalTitle => 'Reconhecimento de fala';

  @override
  String get speechNoAudioRecorded => 'Não foi gravado áudio. Tenta novamente.';

  @override
  String get speechSettingsAutoPrepareChatAudio =>
      'Preparar o áudio do chat automaticamente';

  @override
  String get speechSettingsChatAudioDescription =>
      'Prepara as novas respostas do chat neste dispositivo para que a reprodução comece mais cedo. O áudio só é reproduzido quando tocas em reproduzir.';

  @override
  String get speechSettingsChatAudioLabel => 'Áudio do chat';

  @override
  String speechSettingsCloudVoiceChanged(String language, String voice) {
    return 'Voz para $language: $voice';
  }

  @override
  String get speechSettingsCloudVoiceChosenTag => 'A tua escolha';

  @override
  String speechSettingsCloudVoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vozes',
      one: '1 voz',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCloudVoiceDefaultTag => 'Padrão';

  @override
  String speechSettingsCloudVoiceInUse(String voice) {
    return 'Em uso: $voice';
  }

  @override
  String speechSettingsCloudVoiceListen(String voice) {
    return 'Ouvir $voice';
  }

  @override
  String get speechSettingsCloudVoicePickerHint =>
      'Toca numa voz para a ouvir e usar.';

  @override
  String get speechSettingsCloudVoicePreviousTag => 'Anterior';

  @override
  String get speechSettingsCloudVoiceSample =>
      'Olá! É assim que soo quando te leio os teus resumos.';

  @override
  String get speechSettingsCloudVoicesDescription =>
      'Cada idioma é lido com a voz indicada. Toca para a ouvir ou mudar.';

  @override
  String get speechSettingsCloudVoicesFewerLanguages => 'Menos idiomas';

  @override
  String speechSettingsCloudVoiceSheetTitle(String language) {
    return 'Voz: $language';
  }

  @override
  String get speechSettingsCloudVoicesLabel => 'Vozes na nuvem';

  @override
  String get speechSettingsCloudVoicesLoading => 'A carregar vozes';

  @override
  String get speechSettingsCloudVoicesNone =>
      'A leitura em voz alta usa a voz do dispositivo. Para usar uma voz na nuvem, escolhe um modelo de leitura em voz alta num perfil de inferência.';

  @override
  String speechSettingsCloudVoicesOtherLanguages(int count) {
    return 'Outros idiomas ($count)';
  }

  @override
  String get speechSettingsCloudVoicesRetry => 'Tentar novamente';

  @override
  String get speechSettingsCloudVoicesUnavailable =>
      'Não foi possível carregar as vozes. Verifica a ligação e a chave de API do fornecedor.';

  @override
  String speechSettingsCloudVoicesWithChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count com várias vozes à escolha',
      one: '1 com várias vozes à escolha',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCoachSoundDescription =>
      'Nas perguntas de um novo objetivo e em «Rever objetivos», o teu coach faz cada pergunta em voz alta. É o interruptor «Som» no topo de uma sessão.';

  @override
  String get speechSettingsCoachSoundLabel => 'Sessões com o coach';

  @override
  String get speechSettingsCoachSoundTitle => 'Perguntas da sessão em voz alta';

  @override
  String get speechSettingsModelDescription => 'Modelo de fala no dispositivo';

  @override
  String speechSettingsModelDownloadSize(String size) {
    return '$size · transferido uma vez, na primeira vez que usas a leitura em voz alta';
  }

  @override
  String get speechSettingsModelLabel => 'Modelo';

  @override
  String get speechSettingsRecommendedBadge => 'Recomendado';

  @override
  String get speechSettingsSpeedDescription =>
      'Quão rápido os resumos são lidos';

  @override
  String get speechSettingsSpeedLabel => 'Velocidade de leitura';

  @override
  String get speechSettingsVoiceDescription => 'Para perfis sem voz na nuvem';

  @override
  String get speechSettingsVoiceLabel => 'Voz do dispositivo';

  @override
  String get speechVoiceGenderFemale => 'Feminino';

  @override
  String get speechVoiceGenderMale => 'Masculino';

  @override
  String get speechVoicePreviewTooltip => 'Visualizar voz';

  @override
  String get spotifyImportAccountDataBody =>
      'Os dados da conta (Account data) só abrangem o último ano. Pede ao Spotify o histórico de streaming alargado (Extended streaming history).';

  @override
  String get spotifyImportAccountDataTitle => 'Este é o outro pacote';

  @override
  String spotifyImportChartLabel(
    int count,
    String from,
    String to,
    String year,
  ) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Reproduções por ano, de $from a $to. O máximo em $year: $countString.';
  }

  @override
  String spotifyImportCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reproduções',
      one: '1 reprodução',
      zero: '0 reproduções',
    );
    return '$_temp0';
  }

  @override
  String spotifyImportDeleted(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reproduções que apagaste continuam apagadas.',
      one: '1 reprodução que apagaste continua apagada.',
      zero: '0 reproduções que apagaste continuam apagadas.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportDone =>
      'Encontra-las na página do dia. O Diário de bordo mostra-as quando escolhes Música no filtro.';

  @override
  String get spotifyImportFrom => 'Começar por';

  @override
  String spotifyImportKnown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reproduções já estão aqui.',
      one: '1 reprodução já está aqui.',
      zero: '0 reproduções já estão aqui.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportPrivacy =>
      'Os ficheiros são lidos neste dispositivo. Também contêm endereços IP, dispositivos e países, que não passam para as tuas entradas. As músicas são depois sincronizadas com os teus próprios dispositivos, como todas as tuas entradas. Não são enviadas a nenhuma IA.';

  @override
  String spotifyImportShort(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reproduções com menos de 30 segundos ficam de fora.',
      one: '1 reprodução com menos de 30 segundos fica de fora.',
      zero: '0 reproduções com menos de 30 segundos ficam de fora.',
    );
    return '$_temp0';
  }

  @override
  String spotifyImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $countString reproduções',
      one: 'Importar 1 reprodução',
      zero: 'Importar 0 reproduções',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportStep1Body =>
      'Inicia sessão e desce até à transferência dos teus dados.';

  @override
  String get spotifyImportStep1Title => 'Abre spotify.com/account/privacy';

  @override
  String get spotifyImportStep2Body =>
      'Abrange todos os teus anos no Spotify. Os dados da conta (Account data) só abrangem o último.';

  @override
  String get spotifyImportStep2Title =>
      'Escolhe o histórico de streaming alargado (Extended streaming history)';

  @override
  String get spotifyImportStepsTitle => '1. Obtém o teu histórico do Spotify';

  @override
  String get spotifyImportSubtitle => 'Guarda as músicas que ouviste';

  @override
  String get spotifyImportTitle => 'Importar histórico do Spotify';

  @override
  String get spotifyImportUnknownBody =>
      'Escolhe o ficheiro ZIP que o Spotify criou com o teu histórico de streaming alargado (Extended streaming history).';

  @override
  String get spotifyImportUnknownTitle => 'Isto não é um histórico do Spotify';

  @override
  String spotifyImportUnnamed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reproduções com dados incompletos ficam de fora.',
      one: '1 reprodução com dados incompletos fica de fora.',
      zero: '0 reproduções com dados incompletos ficam de fora.',
    );
    return '$_temp0';
  }

  @override
  String get surveyBackButton => 'Voltar';

  @override
  String get surveyCancelConfirmation => 'Cancelar pesquisa?';

  @override
  String get surveyChooseOneOption => 'Escolha uma opção';

  @override
  String get surveyChooseOneOrMoreOptions => 'Escolha uma ou mais opções';

  @override
  String get surveyDiscardConfirmation => 'Descartar resultados e desistir?';

  @override
  String get surveyInputNumberValidation => 'Digite um número';

  @override
  String get surveyNextButton => 'Próximo';

  @override
  String get surveyNoButton => 'Não';

  @override
  String get surveyProgressOf => 'de';

  @override
  String get surveyTapToAnswer => 'Toque para responder';

  @override
  String get surveyValueAnd => 'e';

  @override
  String get surveyValueBetween => 'Deve estar entre';

  @override
  String get surveyYesButton => 'Sim';

  @override
  String get syncAddDeviceAction => 'Adicionar dispositivo';

  @override
  String get syncAddDeviceConnected =>
      'O novo dispositivo entrou — conclui a verificação por emojis antes de enviar.';

  @override
  String get syncAddDeviceCopyCode => 'Copiar código de emparelhamento';

  @override
  String get syncAddDeviceGenerateFailed =>
      'Não foi possível criar um código de emparelhamento. Tente novamente.';

  @override
  String get syncAddDeviceHideCode => 'Ocultar o código de emparelhamento';

  @override
  String get syncAddDeviceIntro =>
      'Instala o Lotti lá, abre Definições → Sincronização → Dispositivos e escolhe «Configurar a sincronização».';

  @override
  String get syncAddDeviceRevealCode =>
      'Mostrar o código de emparelhamento como texto';

  @override
  String get syncAddDeviceRosterError =>
      'Não foi possível verificar se o novo dispositivo entrou.';

  @override
  String get syncAddDeviceSecurityNote =>
      'Este código é uma chave da tua conta — mostra-o apenas ao teu próprio dispositivo novo.';

  @override
  String get syncAddDeviceSendMessages => 'Enviar histórico de mensagens';

  @override
  String get syncAddDeviceSendSettings => 'Enviar configurações';

  @override
  String get syncAddDeviceSendSettingsReady =>
      'Novo dispositivo verificado — pronto para enviar.';

  @override
  String get syncAddDeviceStepScanTitle => 'Escaneie isto no novo dispositivo';

  @override
  String get syncAddDeviceTimelineJoined =>
      'Juntou-se — confirma os emojis nos dois ecrãs';

  @override
  String get syncAddDeviceTimelineVerified =>
      'Verificado — pronto para a passagem';

  @override
  String get syncAddDeviceTimelineWaiting => 'À espera do dispositivo novo…';

  @override
  String get syncAddDeviceUnavailable =>
      'Configure a sincronização neste dispositivo antes de adicionar outro.';

  @override
  String get syncAddDeviceUnlockHint =>
      'Desbloqueia depois de os emojis coincidirem — antes disso, o dispositivo novo nem os conseguiria decifrar.';

  @override
  String get syncCredentialsEditDetails => 'Editar dados de acesso';

  @override
  String get syncCredentialsErrorConfigurationFailed =>
      'Sessão iniciada, mas não foi possível criar a sala de sincronização. Tenta de novo; se continuar a falhar, confirma que a conta pode criar salas.';

  @override
  String get syncCredentialsErrorHomeserver =>
      'Introduz o servidor como um endereço web que comece por https://.';

  @override
  String get syncCredentialsErrorLoginFailed =>
      'O servidor não aceitou esses dados de acesso. Verifica o endereço do servidor, o ID Matrix e a palavra-passe e tenta de novo.';

  @override
  String get syncCredentialsErrorPassword =>
      'Introduz a palavra-passe da conta.';

  @override
  String get syncCredentialsErrorUser =>
      'Introduz o teu ID Matrix completo, como @nome:example.com.';

  @override
  String get syncCredentialsFailedTitle => 'Essa entrada não funcionou';

  @override
  String get syncCredentialsHidePassword => 'Ocultar palavra-passe';

  @override
  String get syncCredentialsHomeserverHint => 'https://matrix.example.com';

  @override
  String get syncCredentialsHomeserverLabel => 'Endereço do servidor';

  @override
  String get syncCredentialsIntro =>
      'O Lotti entra e cria uma sala de sincronização encriptada nessa conta. Usa uma conta reservada à sincronização, não uma com que conversas.';

  @override
  String get syncCredentialsKeptOnDevice =>
      'A tua palavra-passe fica no armazenamento seguro deste dispositivo e o Lotti nunca a altera. Só o servidor que indicares a vê — e os códigos de emparelhamento que criares depois para os teus próprios dispositivos, que a transportam para que também eles possam entrar.';

  @override
  String get syncCredentialsPasswordLabel => 'Palavra-passe';

  @override
  String get syncCredentialsShowPassword => 'Mostrar palavra-passe';

  @override
  String get syncCredentialsSubmit => 'Entrar e configurar a sincronização';

  @override
  String get syncCredentialsTitle => 'Entra com a tua conta Matrix';

  @override
  String get syncCredentialsUsePairingCode =>
      'Tens um código de emparelhamento? Usa-o em vez disso';

  @override
  String get syncCredentialsUserHint => '@nome:example.com';

  @override
  String get syncCredentialsUserLabel => 'ID Matrix';

  @override
  String get syncDeleteConfigConfirm => 'Parar de sincronizar';

  @override
  String get syncDeleteConfigQuestion =>
      'Parar de sincronizar este dispositivo?';

  @override
  String get syncDeviceRemovalInProgress => 'A remover o dispositivo…';

  @override
  String syncDevicesCount(num count, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dispositivos em $server',
      one: '1 dispositivo em $server',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesJustJoined(String deviceName) {
    return '$deviceName acabou de se juntar e está verificado';
  }

  @override
  String get syncDevicesJustJoinedHint =>
      'Passa-lhe agora as tuas definições e o histórico de mensagens.';

  @override
  String get syncDevicesKeylessHint =>
      'O pareamento nunca foi concluído — só pode ser removido.';

  @override
  String syncDevicesLastSeen(String date) {
    return 'Visto pela última vez em $date';
  }

  @override
  String get syncDevicesLoadFailed =>
      'Não foi possível carregar a lista de dispositivos.';

  @override
  String get syncDevicesOnlyThisDevice =>
      'Nenhum outro dispositivo está conectado.';

  @override
  String syncDevicesPaired(String date) {
    return 'Pareado em $date';
  }

  @override
  String syncDevicesPausedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dispositivos não verificados não conseguem ler as novas entradas — exclua-os ou verifique-os abaixo.',
      one: '1 dispositivo não verificado não consegue ler as novas entradas — exclua-o ou verifique-o abaixo.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerDeleteOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dispositivos não verificados não conseguem ler as novas entradas — exclua-os abaixo.',
      one: '1 dispositivo não verificado não consegue ler as novas entradas — exclua-o abaixo.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerVerifyOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dispositivos não verificados não conseguem ler as novas entradas — verifique-os abaixo.',
      one: '1 dispositivo não verificado não consegue ler as novas entradas — verifique-o abaixo.',
    );
    return '$_temp0';
  }

  @override
  String get syncDevicesStaleHint => 'Provavelmente não está mais em uso';

  @override
  String get syncDevicesSyncResumed =>
      'Todos os dispositivos pareados conseguem ler suas entradas novamente.';

  @override
  String get syncDevicesThisDeviceChip => 'Este dispositivo';

  @override
  String get syncDevicesUnverifiedChip => 'Não verificado';

  @override
  String get syncDevicesVerifiedChip => 'Verificado';

  @override
  String get syncDisconnectExplanation =>
      'Suas entradas continuam neste dispositivo. Ele sai da conta de sincronização e precisará de um novo código para sincronizar de novo. Seus outros dispositivos não são afetados.';

  @override
  String get syncDisconnectFailed =>
      'Não foi possível parar a sincronização deste dispositivo. Verifique sua conexão e tente novamente.';

  @override
  String get syncEntitiesConfirm => 'Iniciar sincronização';

  @override
  String get syncEntitiesMessage =>
      'Escolha as entidades que deseja sincronizar.';

  @override
  String get syncEntitiesSuccessDescription => 'Tudo está atualizado.';

  @override
  String get syncEntitiesSuccessTitle => 'Sincronização concluída';

  @override
  String get syncHealthSubtitle =>
      'Verifica se os teus dispositivos têm os mesmos dados';

  @override
  String get syncHealthTitle => 'Estado da sincronização';

  @override
  String syncListCountSummary(String label, int itemCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount itens',
      one: '1 item',
      zero: '0 itens',
    );
    return '$label · $_temp0';
  }

  @override
  String get syncListPayloadKindLabel => 'Carga útil';

  @override
  String get syncListUnknownPayload => 'Carga útil desconhecida';

  @override
  String get syncManageSubscription => 'Gerir subscrição';

  @override
  String get syncManageSubscriptionFailed =>
      'Não foi possível abrir a página da subscrição. Tenta mais tarde.';

  @override
  String get syncNotLoggedInToast => 'A sincronização não está logada';

  @override
  String get syncPairBack => 'Voltar';

  @override
  String get syncPairCameraDenied =>
      'O Lotti precisa de acesso à câmera para escanear. Permita nas configurações do sistema ou digite o código manualmente.';

  @override
  String get syncPairCameraRetry => 'Tentar a câmera novamente';

  @override
  String get syncPairCheckAgain => 'Verificar novamente';

  @override
  String get syncPairCheckCode =>
      'O dispositivo novo mostra o mesmo código antes de se ligar — compara-os.';

  @override
  String get syncPairCheckCodeLabel => 'Código de verificação';

  @override
  String get syncPairClipboardEmpty =>
      'Não há nada para colar. Copie primeiro o código de emparelhamento no seu outro dispositivo.';

  @override
  String get syncPairClipboardUnavailable =>
      'Não foi possível ler a área de transferência. Cole o código diretamente no campo.';

  @override
  String get syncPairConnectButton => 'Os códigos coincidem — ligar';

  @override
  String get syncPairDiscardCode => 'Não coincidem';

  @override
  String get syncPairedFirstDeviceBody =>
      'É o primeiro da tua conta. Adiciona outro quando quiseres — tudo o que escreveres aqui estará à espera dele.';

  @override
  String get syncPairedFirstDeviceTitle =>
      'A sincronização está configurada neste dispositivo';

  @override
  String get syncPairedSettingsStep =>
      'Categorias, hábitos, painéis e configuração de IA — enviados do teu outro dispositivo depois de os emojis coincidirem.';

  @override
  String get syncPairedSettingsStepFallback =>
      'Se você a fechou, no outro dispositivo abra Configurações → Configurações de sincronização → Manutenção, execute a sincronização das configurações e depois escolha Histórico de mensagens.';

  @override
  String get syncPairedSettingsStepTitle => 'Recebe as tuas definições';

  @override
  String get syncPairedStepsLeft =>
      'Faltam dois passos para este dispositivo poder ler o teu diário.';

  @override
  String get syncPairedVerifyFallback =>
      'Ainda sem emojis? Verifique novamente — ou abra Dispositivos e inicie por lá.';

  @override
  String get syncPairedVerifyStep =>
      'Os dois dispositivos vão mostrar sete emojis. Até coincidirem, este dispositivo só vê texto cifrado.';

  @override
  String get syncPairedVerifyStepDone =>
      'Emojis conferem — este dispositivo pode ler suas entradas';

  @override
  String get syncPairedVerifyStepTitle => 'Confirma os emojis';

  @override
  String get syncPairedVerifyWaiting => 'Aguardando os emojis aparecerem…';

  @override
  String get syncPairEnterManually => 'Colar o código em alternativa';

  @override
  String get syncPairEnterNewCode => 'Introduzir um código novo';

  @override
  String get syncPairErrorMalformed =>
      'Isto não parece um código de emparelhamento. Verifique se copiou tudo — no outro dispositivo, toque de novo em Copiar código de emparelhamento.';

  @override
  String get syncPairErrorVersion =>
      'Este código veio de outra versão do Lotti. Atualize os dois dispositivos e tente de novo.';

  @override
  String get syncPairFirstDeviceHint =>
      'Ainda não há outro dispositivo de onde copiar — o teu primeiro código vem da ferramenta de aprovisionamento do teu servidor de sincronização.';

  @override
  String get syncPairFirstDeviceHintWithAccount =>
      'Ainda não há outro dispositivo de onde copiar. O teu primeiro código vem da ferramenta de provisionamento do teu servidor de sincronização — ou salta o código e entra com uma conta Matrix.';

  @override
  String get syncPairFirstDeviceTitle =>
      'A configurar o teu primeiro dispositivo?';

  @override
  String get syncPairGoToDevices => 'Ir para Dispositivos';

  @override
  String get syncPairMismatchWarning =>
      'Códigos diferentes significam que este não vem do teu dispositivo. Não te ligues — obtém um código novo no teu próprio dispositivo.';

  @override
  String get syncPairOnlyOwnCode =>
      'O código é uma chave da tua conta. Usa apenas um do teu próprio dispositivo — o código de outra pessoa envia-lhe tudo o que escreves.';

  @override
  String get syncPairOpenManual => 'Abrir o guia do primeiro dispositivo';

  @override
  String get syncPairPasteTitle => 'Cole o código de emparelhamento';

  @override
  String get syncPairRetryThisCode => 'Tentar de novo este código';

  @override
  String get syncPairReviewIntro =>
      'O teu outro dispositivo mostra um código de verificação sob o QR. Tem de ser exatamente este:';

  @override
  String get syncPairReviewTitle => 'Compara antes de te ligares';

  @override
  String get syncPairSameCodeQuestion => 'O mesmo código nos dois ecrãs?';

  @override
  String get syncPairScanHint =>
      'Aponta para o QR em «Adicionar dispositivo» no teu outro dispositivo.';

  @override
  String get syncPairScanLink => 'Tens câmara? Lê antes o QR';

  @override
  String get syncPairScannerRejected =>
      'Esse é o código que você recusou. Escaneie o que o seu próprio dispositivo mostra, ou cole-o abaixo.';

  @override
  String get syncPairScanTitle => 'Ler o código de emparelhamento';

  @override
  String get syncPairShowEmoji => 'Mostrar os emojis';

  @override
  String get syncPairSignInWithAccount => 'Entrar com uma conta Matrix';

  @override
  String get syncPairWhereToFind =>
      'Está no teu outro dispositivo, em «Adicionar dispositivo» — copia-o lá e cola-o aqui.';

  @override
  String get syncPayloadAgentBundle => 'Pacote de agente';

  @override
  String get syncPayloadAgentEntity => 'Entidade agente';

  @override
  String get syncPayloadAgentLink => 'Link do agente';

  @override
  String get syncPayloadAgentWakeCoordination =>
      'Coordenação de despertares do agente';

  @override
  String get syncPayloadAiConfig => 'Configuração de IA';

  @override
  String get syncPayloadAiConfigDelete => 'Exclusão de configuração de IA';

  @override
  String get syncPayloadBackfillRequest => 'Solicitação de preenchimento';

  @override
  String get syncPayloadBackfillResponse => 'Resposta de preenchimento';

  @override
  String get syncPayloadCompanionCustomization =>
      'Aparência do teu acompanhante';

  @override
  String get syncPayloadConfigFlag => 'Sinalizador de configuração';

  @override
  String get syncPayloadConsumptionEvent => 'Consumo de IA';

  @override
  String get syncPayloadDailyOsUserName => 'Nome no Daily OS';

  @override
  String get syncPayloadDeepBackfillInventory =>
      'Inventário do preenchimento completo';

  @override
  String get syncPayloadDeepBackfillRequest =>
      'Pedido de preenchimento completo';

  @override
  String get syncPayloadEmbeddingVectors => 'Vetores de incorporações';

  @override
  String get syncPayloadEntityDefinition => 'Definição de entidade';

  @override
  String get syncPayloadEntryLink => 'Link de entrada';

  @override
  String get syncPayloadGitHubAccount => 'Conta do GitHub';

  @override
  String get syncPayloadJournalEntity => 'Lançamento de diário';

  @override
  String get syncPayloadMediaRequest => 'Pedido de multimédia';

  @override
  String get syncPayloadNotification => 'Notificação';

  @override
  String get syncPayloadNotificationStateUpdate =>
      'Atualização do estado da notificação';

  @override
  String get syncPayloadOutboxBundle => 'Pacote de caixa de saída';

  @override
  String get syncPayloadSavedTaskFilter => 'Filtro de tarefas guardado';

  @override
  String get syncPayloadSavedTaskFilterDelete =>
      'Eliminação de filtro de tarefas guardado';

  @override
  String get syncPayloadSyncNodeProfile => 'Perfil do nó de sincronização';

  @override
  String get syncPayloadThemingSelection => 'Seleção de tema';

  @override
  String syncQueueCountMillions(String value) {
    return '${value}M';
  }

  @override
  String syncQueueCountThousands(String value) {
    return '${value}K';
  }

  @override
  String syncQueueIncomingSemanticLabel(int count) {
    return 'Caixa de entrada: $count';
  }

  @override
  String syncQueueOutgoingSemanticLabel(int count) {
    return 'Caixa de saída: $count';
  }

  @override
  String syncReauthExplanation(String deviceName) {
    return 'O servidor de sincronização não aceitou a palavra-passe guardada. Introduz a palavra-passe atual da tua conta de sincronização para remover $deviceName.';
  }

  @override
  String get syncReauthInvalidPassword =>
      'Essa palavra-passe não funcionou. Verifica-a e tenta de novo.';

  @override
  String get syncReauthPasswordLabel =>
      'Palavra-passe da conta de sincronização';

  @override
  String get syncReauthTitle => 'Confirma que és tu';

  @override
  String get syncSetupCta => 'Configurar sincronização';

  @override
  String get syncSetupEmptyFootnote =>
      'Corre no teu próprio servidor de sincronização · nada sai dos teus dispositivos sem cifra';

  @override
  String get syncSetupEmptyFootnoteHosted =>
      'O teu próprio servidor de sincronização ou o Lotti Sync · nada sai dos teus dispositivos sem cifra';

  @override
  String get syncSetupEmptyHint =>
      'O teu diário em todos os teus dispositivos. Cifrado de ponta a ponta, só entre os teus dispositivos — sem conta na nuvem.';

  @override
  String get syncSetupEmptyTitle => 'Sincroniza os teus dispositivos';

  @override
  String get syncSetupUseAccountLink =>
      'Em vez disso, entrar com uma conta Matrix';

  @override
  String get syncStepAiSettings => 'Configurações de IA';

  @override
  String get syncStepCategories => 'Categorias';

  @override
  String get syncStepDashboards => 'Painéis';

  @override
  String get syncStepHabits => 'Hábitos';

  @override
  String get syncStepLabels => 'Etiquetas';

  @override
  String get syncStepMeasurables => 'Mensuráveis';

  @override
  String get syncStepPreferences => 'Tema, saudação e opções';

  @override
  String get syncStepSavedTaskFilters => 'Filtros de tarefas guardados';

  @override
  String get syncStepSpeechDictionary => 'Dicionário de voz';

  @override
  String get syncSubscribeAnnual => 'Subscrever anualmente';

  @override
  String get syncSubscribeAwaiting =>
      'Conclui o pagamento no teu navegador. Este ecrã continua sozinho assim que ele chegar.';

  @override
  String get syncSubscribeClaiming =>
      'Pagamento recebido. A configurar a tua conta de sincronização…';

  @override
  String get syncSubscribeEntry => 'Obter o Lotti Sync';

  @override
  String get syncSubscribeErrorAlreadySetUp =>
      'A conta desta subscrição já está configurada. Adiciona este dispositivo a partir de um dos teus dispositivos que já sincroniza.';

  @override
  String get syncSubscribeErrorBrowser =>
      'Não foi possível abrir nenhum navegador para o pagamento.';

  @override
  String get syncSubscribeErrorInvalidBundle =>
      'Esta app recusou a conta entregue pela tua subscrição. Atualiza o Lotti e tenta novamente.';

  @override
  String get syncSubscribeErrorOffline =>
      'Não foi possível contactar o Lotti Sync. Verifica a tua ligação e tenta novamente.';

  @override
  String get syncSubscribeErrorService =>
      'O Lotti Sync não conseguiu concluir isso agora. Tenta novamente dentro de alguns minutos.';

  @override
  String get syncSubscribeExpired =>
      'Esse pagamento expirou antes de ser concluído. Escolhe um plano para recomeçar.';

  @override
  String get syncSubscribeFootnote =>
      'Pagamento com cartão ou PayPal através da Paddle, o nosso fornecedor de pagamentos. Cancela quando quiseres.';

  @override
  String get syncSubscribeIntro =>
      'O Lotti aloja a sincronização entre os teus dispositivos. Tudo continua encriptado de ponta a ponta, por isso só os teus dispositivos — nem sequer o Lotti — conseguem ler as tuas entradas.';

  @override
  String get syncSubscribeMonthly => 'Subscrever mensalmente';

  @override
  String get syncSubscribeOpening => 'A abrir o pagamento seguro…';

  @override
  String get syncSubscribeReopen => 'Abrir o pagamento de novo';

  @override
  String get syncSubscribeTitle => 'Lotti Sync';

  @override
  String get syncVerifiedCelebrationBody =>
      'A partir de agora, tudo o que escreveres sincroniza — cifrado de ponta a ponta, de máquina para máquina.';

  @override
  String get syncVerifiedCelebrationTitle =>
      'Os teus dispositivos confiam um no outro';

  @override
  String get syncVerifyModalTitle => 'Confirma o dispositivo';

  @override
  String get syncVerifyPromptLine1 => 'Os dois ecrãs mostram sete emojis.';

  @override
  String get syncVerifyPromptQuestion => 'Os mesmos emojis, pela mesma ordem?';

  @override
  String get syncVerifyStaleConfirm => 'Verificar mesmo assim';

  @override
  String syncVerifyStaleMessage(String deviceName) {
    return '$deviceName não dá sinal há algum tempo. A verificação só funciona enquanto estiver ligado, online e com o Lotti aberto — caso contrário, a verificação de emojis espera por uma resposta que nunca chega.';
  }

  @override
  String get syncVerifyStaleTitle => 'Este dispositivo pode estar offline';

  @override
  String get syncVerifyTheyDiffer => 'São diferentes — cancelar';

  @override
  String get syncVerifyTheyMatch => 'Coincidem';

  @override
  String get syncWizardStepCheck => 'Verificar';

  @override
  String get syncWizardStepConnect => 'Ligar';

  @override
  String get syncWizardStepGetCode => 'Obter código';

  @override
  String syncWizardStepStatus(int step, String label) {
    return 'Passo $step de 3: $label';
  }

  @override
  String systemHealthAnalyzedWindow(String start, String end) {
    return 'Analisado $start → $end';
  }

  @override
  String get systemHealthChooseModelTitle => 'Escolher modelo';

  @override
  String get systemHealthCopiedToast =>
      'Relatório copiado. Padrões conhecidos de dados pessoais foram removidos.';

  @override
  String get systemHealthCopyButton => 'Copiar relatório';

  @override
  String get systemHealthCustomFromLabel => 'De';

  @override
  String get systemHealthCustomToLabel => 'Até';

  @override
  String get systemHealthDescription =>
      'Examina os arquivos de registro deste dispositivo em busca de erros, avisos e consultas lentas, remove padrões conhecidos de dados pessoais e escreve um relatório curto que você pode colar em um assistente de programação.';

  @override
  String get systemHealthDomainsDescription =>
      'Os domínios ativados aqui são os analisados, a mesma configuração que decide o que é registrado. As consultas lentas são incluídas quando o registro delas está ativado.';

  @override
  String get systemHealthDomainsTitle => 'Domínios de registro';

  @override
  String get systemHealthFailedTitle => 'A análise falhou';

  @override
  String systemHealthGeneratedAt(String time) {
    return 'Gerado $time';
  }

  @override
  String get systemHealthHideDigest => 'Ocultar resumo';

  @override
  String get systemHealthModelDescription =>
      'Escreve as conclusões a partir do resumo anonimizado. Propõe o modelo de raciocínio do seu perfil padrão.';

  @override
  String get systemHealthModelNone => 'Apenas resumo, sem modelo';

  @override
  String get systemHealthModelNoneDescription =>
      'Defina um perfil de inferência padrão ou adicione um modelo de texto agêntico para obter conclusões.';

  @override
  String get systemHealthModelTitle => 'Modelo';

  @override
  String get systemHealthPresetCustom => 'Personalizado';

  @override
  String get systemHealthPresetLast14Days => '14 dias';

  @override
  String get systemHealthPresetLast24Hours => '24 h';

  @override
  String get systemHealthPresetLast7Days => '7 dias';

  @override
  String get systemHealthPreviousReportsDescription =>
      'Cada relatório fica guardado neste dispositivo. Toque em um para mostrá-lo de novo.';

  @override
  String get systemHealthPreviousReportsTitle => 'Relatórios anteriores';

  @override
  String get systemHealthRangeTitle => 'Período';

  @override
  String get systemHealthReportTitle => 'Relatório';

  @override
  String get systemHealthRunButton => 'Executar análise';

  @override
  String systemHealthSavedTo(String path) {
    return 'Salvo em $path';
  }

  @override
  String get systemHealthShowDigest => 'Mostrar resumo';

  @override
  String get taskActionBarAudioRecordingActive => 'Gravação de áudio em curso';

  @override
  String get taskActionBarMoreActions => 'Mais ações';

  @override
  String get taskActionBarOpenRunningTimer => 'Abrir temporizador em execução';

  @override
  String get taskActionBarStopTracking => 'Parar o registo de tempo';

  @override
  String get taskActionBarTrackTime => 'Registar tempo';

  @override
  String get taskAgentAssignHint => 'Redige etapas e resumos com IA integrada.';

  @override
  String get taskAgentAttributionUnavailable => 'Atribuição indisponível';

  @override
  String get taskAgentAutomaticUpdatesLabel => 'Atualizações automáticas';

  @override
  String get taskAgentAutomaticUpdatesNeedsSetup =>
      'Escolha uma configuração de IA antes de ativar as atualizações automáticas.';

  @override
  String get taskAgentCancelTimerTooltip =>
      'Cancelar atualização automática pendente';

  @override
  String get taskAgentChangeSetupTooltip => 'Alterar configuração de IA';

  @override
  String get taskAgentChooseModel => 'Escolha um modelo de pensamento';

  @override
  String get taskAgentChooseProfile => 'Escolha um perfil de inferência';

  @override
  String taskAgentCountdownTooltip(String countdown) {
    return 'Próxima execução automática em $countdown';
  }

  @override
  String get taskAgentCreateChipLabel => 'Atribuir agente';

  @override
  String taskAgentCreateError(String error) {
    return 'Falha ao criar agente: $error';
  }

  @override
  String get taskAgentCurrentSetupHeader => 'Configuração atual';

  @override
  String get taskAgentCurrentSetupLabel => 'Configuração atual';

  @override
  String get taskAgentDirectModelOverride => 'Substituição direta do modelo';

  @override
  String get taskAgentDisableConfirmAction => 'Desligue';

  @override
  String get taskAgentDisableConfirmBody =>
      'O relatório atual permanece visível, mas este agente não pode ser executado até que você escolha uma configuração.';

  @override
  String get taskAgentDisableConfirmTitle => 'Desativar a IA para este agente?';

  @override
  String get taskAgentInferenceProfileLabel => 'Perfil de inferência';

  @override
  String get taskAgentModelPickerTitle => 'Escolha o modelo de pensamento';

  @override
  String taskAgentNextUpdateIn(String countdown) {
    return 'Próxima atualização em $countdown';
  }

  @override
  String taskAgentNextUpdateInShort(String countdown) {
    return 'em $countdown';
  }

  @override
  String get taskAgentNoAiSetup => 'Sem configuração de IA';

  @override
  String get taskAgentNoAiSetupDescription =>
      'Pausa a inferência do agente até você escolher um perfil ou modelo.';

  @override
  String get taskAgentNoModelsAvailable =>
      'Nenhum modelo de pensamento compatível disponível';

  @override
  String get taskAgentNoProfilesAvailable =>
      'Nenhum perfil disponível neste dispositivo';

  @override
  String get taskAgentNoProfileSelected => 'Sem configuração de IA';

  @override
  String get taskAgentNoProfileSelectedDescription =>
      'Escolha uma configuração salva ou um modelo de pensamento antes que este agente possa ser executado.';

  @override
  String taskAgentProfileChangedToast(String profile) {
    return 'Usar $profile para cada atualização futura do agente até que você o altere.';
  }

  @override
  String get taskAgentProfileDefaultBadge => 'Perfil padrão';

  @override
  String get taskAgentReportOutdatedTitle => 'Este resumo está desatualizado';

  @override
  String get taskAgentReportUpToDate => 'O resumo está atualizado';

  @override
  String get taskAgentRouteVia => 'através de';

  @override
  String get taskAgentRunNowTooltip => 'Corra agora';

  @override
  String get taskAgentSavingSetup => 'Salvando a configuração do agente';

  @override
  String taskAgentSetupAndReportSemantics(String identity) {
    return 'Este relatório e a configuração atual usam $identity. Ative para alterar a configuração.';
  }

  @override
  String get taskAgentSetupBroken =>
      'A configuração de IA selecionada não está disponível';

  @override
  String taskAgentSetupChangedToast(String model) {
    return 'Usando $model para cada atualização futura do agente até que você o altere.';
  }

  @override
  String get taskAgentSetupChoiceHelp =>
      'Escolha um perfil para seus padrões ou substitua apenas o modelo de pensamento.';

  @override
  String get taskAgentSetupOriginCategory =>
      'Copiado da categoria padrão quando este agente foi criado';

  @override
  String get taskAgentSetupOriginDisabled => 'Desativado';

  @override
  String get taskAgentSetupOriginLegacy => 'Configuração legada';

  @override
  String get taskAgentSetupOriginTemplate => 'Copiado do modelo';

  @override
  String get taskAgentSetupOriginUser => 'Escolheste isto para este agente';

  @override
  String get taskAgentSetupPersistenceDescription =>
      'As alterações se aplicam a todas as atualizações futuras até que você as altere.';

  @override
  String taskAgentSetupSemantics(String identity) {
    return 'Configuração atual: $identity. Ative para alterar a configuração.';
  }

  @override
  String get taskAgentSetupTitle => 'Configuração do agente';

  @override
  String get taskAgentSkipScheduledUpdate => 'Ignorar uma vez';

  @override
  String get taskAgentStatusOutOfDate => 'Desatualizado';

  @override
  String get taskAgentStatusUpToDate => 'Atualizado';

  @override
  String get taskAgentThinkingModelLabel => 'Modelo de pensamento';

  @override
  String get taskAgentThisReportHeader => 'Este relatório';

  @override
  String get taskAgentTurnOffSetup => 'Desative a IA para este agente';

  @override
  String get taskAgentUpdateNow => 'Atualizar agora';

  @override
  String get taskAgentUpdatesOnChange => 'Atualiza com alterações';

  @override
  String get taskAgentUseCategoryDefault => 'Copiar categoria padrão';

  @override
  String get taskAgentUseCategoryDefaultDescription =>
      'Copia a configuração atual da categoria. Alterações posteriores de categoria não afetarão este agente.';

  @override
  String get taskAgentUseProfileDefault => 'Usar perfil padrão';

  @override
  String taskBlockedByChipLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bloqueada por $count tarefas',
      one: 'Bloqueada por 1 tarefa',
    );
    return '$_temp0';
  }

  @override
  String taskBlockedByChipTooltip(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toca para ver $count bloqueios',
      one: 'Bloqueada por $title',
    );
    return '$_temp0';
  }

  @override
  String get taskBlockedByUnresolvedLabel => 'Bloqueio ainda não sincronizado';

  @override
  String get taskBlockedInCycleChipLabel => 'Bloqueada em um ciclo';

  @override
  String get taskBlockedInCycleTooltip =>
      'Esta tarefa faz parte de um ciclo de bloqueios: por meio das tarefas que a bloqueiam, ela espera por si mesma. Conclua uma tarefa do ciclo ou remova um de seus vínculos para rompê-lo.';

  @override
  String taskBlockedReason(String title) {
    return 'Bloqueada por: $title';
  }

  @override
  String get taskBlockerPickerTitle => 'O que bloqueia isto?';

  @override
  String get taskCategoryAllLabel => 'tudo';

  @override
  String get taskCategoryLabel => 'Categoria:';

  @override
  String get taskCategoryUnassignedLabel => 'não atribuído';

  @override
  String get taskDetailLoadFailed => 'Não foi possível carregar esta tarefa';

  @override
  String get taskDetailNotFound => 'Esta tarefa já não existe';

  @override
  String get taskDetailRetry => 'Tentar novamente';

  @override
  String get taskDocumentsAddAction => 'Escrever um documento';

  @override
  String get taskDocumentsAddActionHint =>
      'Diz na conversa do que precisas, ou escreve-o à mão.';

  @override
  String get taskDocumentsClose => 'Fechar documento';

  @override
  String get taskDocumentsCopied => 'Markdown copiado';

  @override
  String get taskDocumentsCopy => 'Copiar como Markdown';

  @override
  String get taskDocumentsCopyText => 'Copiar texto';

  @override
  String get taskDocumentsCurrent => 'Atual';

  @override
  String get taskDocumentsDeleteMessage =>
      'O documento e todas as suas versões são removidos desta tarefa, em todos os dispositivos.';

  @override
  String get taskDocumentsDeleteTitle => 'Eliminar este documento?';

  @override
  String get taskDocumentsEdit => 'Editar documento';

  @override
  String get taskDocumentsEditAction => 'Editar';

  @override
  String get taskDocumentsEmpty =>
      'Notas, especificações, cartas: escreve-as à mão ou pede que sejam escritas.';

  @override
  String get taskDocumentsGone => 'Este documento foi eliminado.';

  @override
  String get taskDocumentsHistory => 'Versões';

  @override
  String get taskDocumentsModelUnknown => 'um modelo que não ficou registado';

  @override
  String get taskDocumentsMore => 'Mais';

  @override
  String get taskDocumentsNew => 'Novo documento';

  @override
  String get taskDocumentsNoText => 'Ainda sem texto';

  @override
  String get taskDocumentsRestored => 'Versão restaurada';

  @override
  String get taskDocumentsRestoredByYou => 'Restaurado por ti';

  @override
  String get taskDocumentsRestoreStale =>
      'Entretanto chegou uma versão mais recente. Vê-a e volta a restaurar.';

  @override
  String get taskDocumentsStale =>
      'Este documento mudou enquanto o editavas. Guarda de novo para manteres o teu texto; a outra versão fica em Versões.';

  @override
  String get taskDocumentsTextHint => 'Começa a escrever';

  @override
  String get taskDocumentsTextLabel => 'Texto';

  @override
  String get taskDocumentsTextUnavailable =>
      'O texto ainda não está disponível neste dispositivo';

  @override
  String get taskDocumentsTitle => 'Documentos';

  @override
  String get taskDocumentsTitleLabel => 'Título';

  @override
  String get taskDocumentsUntitled => 'Sem título';

  @override
  String taskDocumentsVersion(int number) {
    return 'v$number';
  }

  @override
  String get taskDocumentsWrittenByAgent => 'Escrito pelo agente';

  @override
  String taskDocumentsWrittenByModel(String model) {
    return 'Escrito por $model';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModel(
    String model,
    String changer,
  ) {
    return 'Escrito por $model, alterado por $changer';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModelAndYou(
    String model,
    String changer,
  ) {
    return 'Escrito por $model, alterado por $changer e por ti';
  }

  @override
  String taskDocumentsWrittenByModelEditedByYou(String model) {
    return 'Escrito por $model, editado por ti';
  }

  @override
  String get taskDocumentsWrittenByYou => 'Escrito por ti';

  @override
  String taskDocumentsWrittenByYouChangedByModel(String model) {
    return 'Escrito por ti, alterado por $model';
  }

  @override
  String get taskDueDateLabel => 'Data de vencimento';

  @override
  String taskDueDateWithDate(String date) {
    return 'Vencimento: $date';
  }

  @override
  String taskDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return 'Vencimento em $_temp0';
  }

  @override
  String get taskDueToday => 'Vencimento hoje';

  @override
  String get taskDueTomorrow => 'Vencimento amanhã';

  @override
  String get taskDueYesterday => 'Vencimento para ontem';

  @override
  String get taskEditTitleLabel => 'Editar título da tarefa';

  @override
  String get taskEstimateLabel => 'Estimativa:';

  @override
  String get taskEstimateModalTitle => 'Estimativa';

  @override
  String taskEstimateProgressLabel(String tracked, String estimate) {
    return '$tracked de $estimate';
  }

  @override
  String get taskEstimateQuickPickHint => 'Toque para salvar e fechar';

  @override
  String taskEstimateQuickPickSemanticsLabel(String duration) {
    return 'Definir a estimativa para $duration';
  }

  @override
  String taskEstimateTooltip(String tracked, String estimate) {
    return 'Tempo monitorado: $tracked de $estimate estimado';
  }

  @override
  String get taskFirstRunAddChecklist => 'Adicionar uma lista de verificação';

  @override
  String get taskFirstRunAddChecklistHint =>
      'Adiciona uma lista de etapas marcáveis.';

  @override
  String get taskFirstRunAssignAgent => 'Atribuir um agente';

  @override
  String get taskFirstRunRecordAudio => 'Gravar uma nota de voz';

  @override
  String get taskFirstRunRecordAudioHint =>
      'Abre o gravador sem iniciar a gravação.';

  @override
  String get taskFirstRunWriteNote => 'Escrever uma nota';

  @override
  String get taskFirstRunWriteNoteHint =>
      'Adiciona uma nota vinculada para detalhes e ideias.';

  @override
  String get taskGoalsPickerTitle => 'Objetivos a que esta tarefa serve';

  @override
  String get taskGoalsSaveFailed =>
      'Não foi possível atualizar os objetivos desta tarefa.';

  @override
  String get taskHistoryTitle => 'Histórico';

  @override
  String taskLabelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etiquetas',
      one: '1 etiqueta',
    );
    return '$_temp0';
  }

  @override
  String taskLabelsMoreCount(int count) {
    return '+$count';
  }

  @override
  String get taskLabelsShowFewer => 'Mostrar menos';

  @override
  String get taskLanguageArabic => 'Árabe';

  @override
  String get taskLanguageBengali => 'bengali';

  @override
  String get taskLanguageBulgarian => 'Búlgaro';

  @override
  String get taskLanguageCatalan => 'Catalão';

  @override
  String get taskLanguageChinese => 'Chinês';

  @override
  String get taskLanguageCroatian => 'Croata';

  @override
  String get taskLanguageCzech => 'Tcheco';

  @override
  String get taskLanguageDanish => 'Dinamarquês';

  @override
  String get taskLanguageDutch => 'Holandês';

  @override
  String get taskLanguageEnglish => 'Inglês';

  @override
  String get taskLanguageEstonian => 'Estónio';

  @override
  String get taskLanguageFinnish => 'Finlandês';

  @override
  String get taskLanguageFrench => 'Francês';

  @override
  String get taskLanguageGerman => 'Alemão';

  @override
  String get taskLanguageGreek => 'Grego';

  @override
  String get taskLanguageHebrew => 'Hebraico';

  @override
  String get taskLanguageHindi => 'Hindi';

  @override
  String get taskLanguageHungarian => 'Húngaro';

  @override
  String get taskLanguageIgbo => 'Ibo';

  @override
  String get taskLanguageIndonesian => 'Indonésio';

  @override
  String get taskLanguageItalian => 'Italiano';

  @override
  String get taskLanguageJapanese => 'Japonês';

  @override
  String get taskLanguageKorean => 'Coreano';

  @override
  String get taskLanguageLabel => 'Idioma';

  @override
  String get taskLanguageLatvian => 'Letão';

  @override
  String get taskLanguageLithuanian => 'Lituano';

  @override
  String get taskLanguageNigerianPidgin => 'Pidgin nigeriano';

  @override
  String get taskLanguageNorwegian => 'Norueguês';

  @override
  String get taskLanguagePolish => 'Polonês';

  @override
  String get taskLanguagePortuguese => 'Português';

  @override
  String get taskLanguageRomanian => 'Romeno';

  @override
  String get taskLanguageRussian => 'Russo';

  @override
  String get taskLanguageSelectedLabel => 'Atualmente selecionado';

  @override
  String get taskLanguageSerbian => 'Sérvio';

  @override
  String get taskLanguageSetAction => 'Definir idioma';

  @override
  String get taskLanguageSlovak => 'Eslovaco';

  @override
  String get taskLanguageSlovenian => 'Esloveno';

  @override
  String get taskLanguageSpanish => 'Espanhol';

  @override
  String get taskLanguageSwahili => 'suaíli';

  @override
  String get taskLanguageSwedish => 'Sueco';

  @override
  String get taskLanguageThai => 'Tailandês';

  @override
  String get taskLanguageTurkish => 'Turco';

  @override
  String get taskLanguageTwi => 'Twi';

  @override
  String get taskLanguageUkrainian => 'Ucraniano';

  @override
  String get taskLanguageVietnamese => 'Vietnamita';

  @override
  String get taskLanguageYoruba => 'Iorubá';

  @override
  String get taskMetaAiSpendLabel => 'Gasto com IA';

  @override
  String get taskMetaDetailsButton => 'Detalhes';

  @override
  String get taskMetaDueDateLabel => 'Data de vencimento';

  @override
  String get taskMetaEstimateLabel => 'Estimativa';

  @override
  String get taskMetaGoalsLabel => 'Objetivos';

  @override
  String get taskMetaLabelsLabel => 'Etiquetas';

  @override
  String get taskMetaPeopleLabel => 'Pessoas';

  @override
  String get taskMetaPriorityLabel => 'Prioridade';

  @override
  String get taskMetaSheetTitle => 'Detalhes da tarefa';

  @override
  String get taskMetaValueNotSet => 'Não definido';

  @override
  String get taskNoDueDateLabel => 'Sem data de vencimento';

  @override
  String get taskNoEstimateLabel => 'Sem estimativa';

  @override
  String taskOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
    );
    return 'Atrasado há $_temp0';
  }

  @override
  String taskPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pessoas',
      one: '1 pessoa',
    );
    return '$_temp0';
  }

  @override
  String get taskPeoplePickerTitle => 'Pessoas desta tarefa';

  @override
  String get taskPeopleSaveFailed =>
      'Não foi possível atualizar as pessoas desta tarefa.';

  @override
  String get taskPreviewNoSummary => 'Ainda sem resumo.';

  @override
  String get taskPreviewOpenTask => 'Abrir tarefa';

  @override
  String get taskPriorityHigh => 'Alto';

  @override
  String get taskPriorityLow => 'Baixo';

  @override
  String get taskPriorityMedium => 'Médio';

  @override
  String taskPriorityTooltip(String priority) {
    return 'Prioridade: $priority';
  }

  @override
  String get taskPriorityUrgent => 'Urgente';

  @override
  String get tasksAddLabelButton => 'Adicionar etiqueta';

  @override
  String get tasksAgentFilterAll => 'Todos';

  @override
  String get tasksAgentFilterHasAgent => 'Tem agente';

  @override
  String get tasksAgentFilterNoAgent => 'Nenhum agente';

  @override
  String get tasksAgentFilterTitle => 'Agente';

  @override
  String tasksCompactFilterCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filtros',
      one: '$count filtro',
    );
    return '$_temp0';
  }

  @override
  String get tasksDueViewDueToday => 'Vencem hoje';

  @override
  String get tasksDueViewOverdue => 'Em atraso';

  @override
  String get tasksDueViewsSemantics => 'Vistas por prazo';

  @override
  String get tasksEmptyClearFilters => 'Limpar filtros';

  @override
  String get tasksEmptyClearSearch => 'Limpar pesquisa';

  @override
  String get tasksEmptyFilterMiss =>
      'Nenhuma tarefa corresponde a estes filtros';

  @override
  String get tasksEmptyNoOpenTasks => 'Não há tarefas abertas';

  @override
  String tasksEmptySearchMiss(String query) {
    return 'Nada corresponde a «$query»';
  }

  @override
  String get taskSetCategoryLabel => 'Definir categoria';

  @override
  String get taskSetDueDateLabel => 'Definir prazo';

  @override
  String get taskSetEstimateLabel => 'Adicionar estimativa';

  @override
  String get tasksFilterApplyTitle => 'Aplicar filtro';

  @override
  String get tasksFilterClearAll => 'Limpar tudo';

  @override
  String get tasksFilterIgnoredBySearch => 'A pesquisa ignora este filtro';

  @override
  String get tasksFilterTitle => 'Filtrar tarefas';

  @override
  String get taskShowcaseAudio => 'Áudio';

  @override
  String taskShowcaseCompletedCount(int completed, int total) {
    return '$completed / $total concluído';
  }

  @override
  String taskShowcaseDueDate(String date) {
    return 'Vencimento: $date';
  }

  @override
  String get taskShowcaseJumpToSection => 'Ir para a seção';

  @override
  String get taskShowcaseLinked => 'Vinculado';

  @override
  String get taskShowcaseNoResults =>
      'Nenhuma tarefa corresponde à tua pesquisa.';

  @override
  String get taskShowcaseReadMore => 'Leia mais';

  @override
  String taskShowcaseRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações',
      one: '1 gravação',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas',
      one: '1 tarefa',
    );
    return '$_temp0';
  }

  @override
  String get taskShowcaseTaskDescription => 'Descrição da tarefa';

  @override
  String get taskShowcaseTimeTracker => 'Rastreador de tempo';

  @override
  String get taskShowcaseTodo => 'Tudo';

  @override
  String get taskShowcaseTodos => 'Todos';

  @override
  String get tasksLabelFilterAll => 'Todos';

  @override
  String get tasksLabelFilterTitle => 'Etiqueta';

  @override
  String get tasksLabelFilterUnlabeled => 'Sem etiqueta';

  @override
  String get tasksLabelsDialogClose => 'Fechar';

  @override
  String get tasksLabelsSheetApply => 'Aplicar';

  @override
  String get tasksLabelsSheetSearchHint => 'Pesquisar rótulos…';

  @override
  String get tasksLabelsUpdateFailed => 'Falha ao atualizar rótulos';

  @override
  String get tasksListCompactModeTooltip => 'Lista compacta';

  @override
  String get tasksListExpandedModeTooltip => 'Lista detalhada';

  @override
  String get tasksListLoadFailed => 'Não foi possível carregar as tuas tarefas';

  @override
  String get tasksListRetry => 'Tentar novamente';

  @override
  String get tasksPriorityFilterAll => 'Todos';

  @override
  String get tasksPriorityFilterTitle => 'Prioridade';

  @override
  String get tasksPriorityP0Description => 'Urgente (o mais rápido possível)';

  @override
  String get tasksPriorityP1Description => 'Alto (em breve)';

  @override
  String get tasksPriorityP2Description => 'Médio (padrão)';

  @override
  String get tasksPriorityP3Description => 'Baixo (quando calhar)';

  @override
  String get tasksPriorityPickerTitle => 'Seleciona a prioridade';

  @override
  String get tasksQuickFilterUnassignedLabel => 'Não atribuído';

  @override
  String get tasksSavedFilterDeleteConfirmTooltip =>
      'Toca novamente para eliminar';

  @override
  String get tasksSavedFilterDeleteTooltip => 'Eliminar filtro guardado';

  @override
  String get tasksSavedFilterDragHandleSemantics => 'Arrasta para reordenar';

  @override
  String get tasksSavedFilterDueTodayMarker => 'Tem tarefas que vencem hoje';

  @override
  String get tasksSavedFilterOverdueMarker => 'Tem tarefas em atraso';

  @override
  String get tasksSavedFilterRenameSemantics => 'Renomear filtro guardado';

  @override
  String get tasksSavedFiltersAllShort => 'Todos';

  @override
  String get tasksSavedFiltersAllTasks => 'Todas as tarefas';

  @override
  String get tasksSavedFiltersCustom => 'Personalizado';

  @override
  String get tasksSavedFiltersDeleteConfirmAction => 'Eliminar';

  @override
  String tasksSavedFiltersDeleteConfirmMessage(String name) {
    return 'Excluir o filtro salvo \'$name\'? Isso não pode ser desfeito.';
  }

  @override
  String tasksSavedFiltersDeleteConfirmNamed(String name) {
    return 'Confirmar a eliminação de $name';
  }

  @override
  String tasksSavedFiltersDeleteNamed(String name) {
    return 'Eliminar $name';
  }

  @override
  String get tasksSavedFiltersDone => 'Concluído';

  @override
  String get tasksSavedFiltersEdit => 'Editar';

  @override
  String get tasksSavedFiltersFilterNameLabel => 'Nome do filtro';

  @override
  String get tasksSavedFiltersGroupSemantics => 'Filtros de tarefas';

  @override
  String get tasksSavedFiltersManageTooltip => 'Gerir filtros de tarefas';

  @override
  String tasksSavedFiltersPinNamed(String name) {
    return 'Fixar $name';
  }

  @override
  String get tasksSavedFiltersPinnedOnly => 'Só fixados';

  @override
  String get tasksSavedFiltersPinnedOnlyEmpty =>
      'Ainda não tens filtros fixados. Desliga «Só fixados» e fixa os filtros que queres manter à vista.';

  @override
  String get tasksSavedFiltersRailButton => 'Vistas';

  @override
  String tasksSavedFiltersRenameNamed(String name) {
    return 'Renomear $name';
  }

  @override
  String get tasksSavedFiltersReorderHelper =>
      'Arraste para definir a ordem. Os primeiros cinco filtros aparecem na barra lateral.';

  @override
  String get tasksSavedFiltersReorderHelperPinned =>
      'Arrasta para definir a ordem. Os filtros fixados aparecem na barra lateral.';

  @override
  String get tasksSavedFiltersSaveAsNewButtonLabel => 'Guardar como novo…';

  @override
  String get tasksSavedFiltersSaveAsNewDescription =>
      'Mantenha o filtro existente inalterado e crie um separado.';

  @override
  String get tasksSavedFiltersSaveAsNewTitle => 'Salvar como um novo filtro';

  @override
  String get tasksSavedFiltersSaveButtonLabel => 'Guardar filtro…';

  @override
  String get tasksSavedFiltersSaveChoiceIntro =>
      'Escolha se deseja atualizar o filtro salvo ou criar um separado.';

  @override
  String get tasksSavedFiltersSaveChoiceTitle => 'Guardar filtro';

  @override
  String get tasksSavedFiltersSaveError =>
      'Não foi possível salvar este filtro. Tente novamente.';

  @override
  String get tasksSavedFiltersSavePageHelper =>
      'Dê um nome curto a este filtro. Você pode reordená-lo posteriormente em Filtros de tarefas.';

  @override
  String get tasksSavedFiltersSavePopupCancel => 'Cancelar';

  @override
  String get tasksSavedFiltersSavePopupHint =>
      'por exemplo Bloqueado ou em espera';

  @override
  String get tasksSavedFiltersSavePopupSave => 'Guardar';

  @override
  String get tasksSavedFiltersSavePopupTitle => 'Dá um nome a este filtro';

  @override
  String get tasksSavedFiltersSheetTitle => 'Filtros de tarefas';

  @override
  String get tasksSavedFiltersShowLess => 'Mostrar menos';

  @override
  String tasksSavedFiltersShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mais filtros salvos',
      one: 'mais 1 filtro salvo',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tarefas',
      one: '1 tarefa',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersUnpinNamed(String name) {
    return 'Desafixar $name';
  }

  @override
  String get tasksSavedFiltersUpdateButtonLabel => 'Atualizar filtro';

  @override
  String get tasksSavedFiltersUpdateExistingDescription =>
      'Substitua os critérios salvos pela configuração de filtro atual.';

  @override
  String get tasksSavedFiltersUpdateExistingTitle =>
      'Atualizar filtro existente';

  @override
  String get tasksSavedFilterToastDeleted => 'Filtro eliminado';

  @override
  String tasksSavedFilterToastSaved(String name) {
    return '\'$name\' guardado';
  }

  @override
  String tasksSavedFilterToastUpdated(String name) {
    return '\'$name\' atualizado';
  }

  @override
  String get tasksSearchNoLinkedTasks =>
      'Nenhuma tarefa vinculada a esta pull request.';

  @override
  String get tasksSearchResultsSection => 'Resultados';

  @override
  String get tasksShowCreationDate => 'Mostrar data de criação nos cartões';

  @override
  String get tasksShowDueDate => 'Mostrar data de vencimento nos cartões';

  @override
  String get tasksSortByCreationDate => 'Criado';

  @override
  String get tasksSortByDueDate => 'Data de vencimento';

  @override
  String get tasksSortByLabel => 'Ordenar por';

  @override
  String get tasksSortByPriority => 'Prioridade';

  @override
  String get taskStatusAll => 'Todos';

  @override
  String get taskStatusBlocked => 'Bloqueado';

  @override
  String get taskStatusDone => 'Concluído';

  @override
  String get taskStatusGroomed => 'Preparado';

  @override
  String get taskStatusInProgress => 'Em curso';

  @override
  String get taskStatusLabel => 'Estado:';

  @override
  String get taskStatusOnHold => 'Em espera';

  @override
  String get taskStatusOpen => 'Aberto';

  @override
  String get taskStatusRejected => 'Rejeitado';

  @override
  String get taskTitleEmpty => 'Sem título';

  @override
  String get taskTitlePrompt => 'Dá um nome a esta tarefa';

  @override
  String get taskUntitled => '(sem título)';

  @override
  String get thinkingDisclosureCopied => 'Raciocínio copiado';

  @override
  String get thinkingDisclosureCopy => 'Copie o raciocínio';

  @override
  String get thinkingDisclosureHide => 'Ocultar raciocínio';

  @override
  String get thinkingDisclosureShow => 'Mostrar raciocínio';

  @override
  String get thinkingDisclosureStateCollapsed => 'entrou em colapso';

  @override
  String get thinkingDisclosureStateExpanded => 'expandido';

  @override
  String get timeEntryItemEnd => 'Fim';

  @override
  String get timeEntryItemRunning => 'Correndo';

  @override
  String get timeEntryItemStart => 'Começar';

  @override
  String get timelineDayToday => 'Hoje';

  @override
  String get timelineDayYesterday => 'Ontem';

  @override
  String get timelineLoadOlder => 'Carregar anteriores';

  @override
  String get timelineRetryTranscription => 'Tentar de novo';

  @override
  String get timelineShowLess => 'Mostrar menos';

  @override
  String get timelineShowMore => 'Mostrar mais';

  @override
  String get timelineTranscribing => 'A transcrever…';

  @override
  String get timelineTranscriptionFailed => 'A transcrição falhou';

  @override
  String get timelineTranscriptMissing => 'Não transcrito';

  @override
  String timeTunnelAddToEvent(String title) {
    return 'Adicionar a $title';
  }

  @override
  String timeTunnelAfter(String memory) {
    return 'Depois: $memory';
  }

  @override
  String get timeTunnelAllMonths => 'Todos os meses';

  @override
  String get timeTunnelAllOfDay => 'Tudo desse dia';

  @override
  String timeTunnelAround(String title) {
    return 'À volta de $title';
  }

  @override
  String get timeTunnelBackToToday => 'Voltar a hoje';

  @override
  String timeTunnelBefore(String memory) {
    return 'Antes: $memory';
  }

  @override
  String get timeTunnelBegins => 'Onde começa';

  @override
  String get timeTunnelBiographer => 'Assistente de biografia';

  @override
  String get timeTunnelBiographerBusy => 'Um momento…';

  @override
  String get timeTunnelBiographerChanged =>
      'Algo mudou entretanto. Tenta de novo.';

  @override
  String get timeTunnelBiographerEmpty => 'O que deve ser diferente?';

  @override
  String get timeTunnelBiographerHint => 'Diz com as tuas palavras';

  @override
  String get timeTunnelBiographerNoModel =>
      'Ainda não há um modelo de IA para usar. Escolhe um perfil predefinido nas definições ou escreve tu.';

  @override
  String get timeTunnelBiographerReady => 'Podia ficar assim.';

  @override
  String get timeTunnelBiographerShorter => 'Torna-o mais curto';

  @override
  String timeTunnelBiographerTitle(String month) {
    return 'Sobre $month';
  }

  @override
  String get timeTunnelBiographerWriteNow => 'Escreve-o agora';

  @override
  String timeTunnelChapter(String month) {
    return 'O teu $month';
  }

  @override
  String timeTunnelChapterChangedSince(String date) {
    return 'Confirmado em $date, alterado desde então';
  }

  @override
  String get timeTunnelChapterConfirm => 'Confirmar';

  @override
  String timeTunnelChapterConfirmedOn(String date) {
    return 'Confirmado em $date';
  }

  @override
  String get timeTunnelChapterDeleteMessage =>
      'O texto e as versões anteriores são removidos em todos os dispositivos. As tuas notas e a conversa ficam.';

  @override
  String get timeTunnelChapterDeleteTitle => 'Eliminar este texto?';

  @override
  String get timeTunnelChapterEdit => 'Editar o texto';

  @override
  String get timeTunnelChapterGoOn => 'Continuar a conversa';

  @override
  String timeTunnelChapterOffer(String month) {
    return 'Como foi $month para ti? Conta-me, e eu ajudo-te a dizê-lo em poucas frases.';
  }

  @override
  String get timeTunnelChapterTalk => 'Falar sobre isso';

  @override
  String get timeTunnelChooseQuote => 'Escolher uma passagem';

  @override
  String get timeTunnelChooseQuoteHint =>
      'Toca nas palavras que queres voltar a ouvir.';

  @override
  String timeTunnelChooseSpan(String shown) {
    return '$shown, escolher por onde voar';
  }

  @override
  String get timeTunnelEmpty =>
      'Este ano ainda é espaço escuro e aberto. Os eventos que registares, o tempo que dedicares a um projeto e os check-ins com pessoas vão iluminá-lo.';

  @override
  String get timeTunnelEventAround => 'Tudo à volta';

  @override
  String get timeTunnelEverything => 'Tudo';

  @override
  String timeTunnelFirstEntry(String date) {
    return 'Primeira entrada, $date';
  }

  @override
  String get timeTunnelFlight => 'Voo';

  @override
  String get timeTunnelFlyThrough => 'Voar por';

  @override
  String timeTunnelFlyThroughMonth(String month) {
    return 'Voar por $month';
  }

  @override
  String timeTunnelGoalAverage(String goal, String value) {
    return '$goal: média de $value';
  }

  @override
  String timeTunnelGoalPerDay(String goal, String value) {
    return '$goal: média de $value por dia';
  }

  @override
  String timeTunnelGoalPerWeek(String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vezes nessa semana',
      one: 'uma vez nessa semana',
      zero: 'nenhuma vez nessa semana',
    );
    return '$goal: $_temp0';
  }

  @override
  String get timeTunnelGoTo => 'Ir para';

  @override
  String timeTunnelGoToYear(String year) {
    return 'Ir para $year';
  }

  @override
  String get timeTunnelKeepQuiet => 'Manter em silêncio';

  @override
  String timeTunnelLightHint(String goal) {
    return '$goal: mais quente nas boas semanas';
  }

  @override
  String get timeTunnelLightTitle => 'O que ilumina o ano';

  @override
  String get timeTunnelLoadError =>
      'Não foi possível ler o ano neste dispositivo.';

  @override
  String get timeTunnelMakeEvent => 'Transformar em evento';

  @override
  String get timeTunnelMattered => 'Isto foi importante';

  @override
  String timeTunnelMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count memórias',
      one: 'Uma memória',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelMonthBannerCta => 'Olhar para trás';

  @override
  String timeTunnelMonthBannerHeadline(String month) {
    return 'O teu $month está pronto.';
  }

  @override
  String timeTunnelMonthBannerSemanticLabel(String month) {
    return 'Banner sobre o teu $month';
  }

  @override
  String get timeTunnelMonthEmpty => 'Sem memórias';

  @override
  String get timeTunnelMonthNoteFailed =>
      'Não foi possível guardar a nota. As tuas palavras ainda estão aqui.';

  @override
  String timeTunnelMonthNoteHint(String month) {
    return 'Como foi $month?';
  }

  @override
  String get timeTunnelMonthNotes => 'As tuas notas';

  @override
  String get timeTunnelMonthOthers => 'Também neste mês';

  @override
  String get timeTunnelMonths => 'Meses';

  @override
  String get timeTunnelMonthTime => 'Para onde foi o tempo';

  @override
  String get timeTunnelNewerMemory => 'Memória mais recente';

  @override
  String get timeTunnelNextMemory => 'Próxima memória';

  @override
  String get timeTunnelNothingTracked => 'Sem tempo registado';

  @override
  String get timeTunnelOlderMemory => 'Memória mais antiga';

  @override
  String get timeTunnelOpenCheckIn => 'Abrir registo';

  @override
  String get timeTunnelOpenDay => 'Abrir dia';

  @override
  String get timeTunnelOpenEvent => 'Abrir evento';

  @override
  String get timeTunnelOpenPerson => 'Abrir pessoa';

  @override
  String get timeTunnelOpenProject => 'Abrir projeto';

  @override
  String get timeTunnelOpenReport => 'Abrir o relato';

  @override
  String get timeTunnelOurTime => 'O nosso tempo';

  @override
  String get timeTunnelOwnWords => 'Pelas tuas palavras';

  @override
  String get timeTunnelPicturedPosts =>
      'Só publicações com fotografias ou vídeos';

  @override
  String get timeTunnelPlay => 'Reproduzir o meu ano';

  @override
  String get timeTunnelPlayRecording => 'Reproduzir a gravação completa';

  @override
  String get timeTunnelQuieted =>
      'Em silêncio: fica como um ponto de luz até tocares nela.';

  @override
  String get timeTunnelQuietMemory => 'Memória em silêncio';

  @override
  String timeTunnelRailLabel(String year) {
    return 'Memórias de $year';
  }

  @override
  String get timeTunnelRemoveQuote => 'Remover esta citação';

  @override
  String get timeTunnelReport => 'Relato';

  @override
  String get timeTunnelShowEverything => 'Mostrar tudo';

  @override
  String get timeTunnelShowIn => 'Mostrar no túnel do tempo';

  @override
  String get timeTunnelShowPosts => 'Mostrar publicações das redes sociais';

  @override
  String get timeTunnelShowQuiet => 'Mostrar memórias em silêncio';

  @override
  String get timeTunnelShowQuietHint => 'Até saíres do túnel';

  @override
  String get timeTunnelShowThatWeek => 'Mostrar toda essa semana';

  @override
  String get timeTunnelShowTime => 'Mostrar o tempo registado';

  @override
  String get timeTunnelShowTimeHint =>
      'As horas de cada semana, junto das memórias';

  @override
  String timeTunnelStepsPerDay(String steps) {
    return 'Média: $steps passos por dia';
  }

  @override
  String timeTunnelSummaryProjectDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projeto, $count dias',
      one: 'Projeto, um dia',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryProjectWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projeto, $count semanas',
      one: 'Projeto, uma semana',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Viagem, $count dias',
      one: 'Viagem, um dia',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Viagem, $count semanas',
      one: 'Viagem, uma semana',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelThatWeek => 'Essa semana';

  @override
  String get timeTunnelThisWeek => 'Esta semana';

  @override
  String get timeTunnelTick => 'Toque leve';

  @override
  String get timeTunnelTickHint => 'Um toque breve por cada memória que passas';

  @override
  String get timeTunnelTitle => 'Túnel do tempo';

  @override
  String get timeTunnelTogetherToday => 'A vossa relação, hoje';

  @override
  String timeTunnelTracked(String time) {
    return '$time registadas';
  }

  @override
  String get timeTunnelTrailAll => 'Tudo';

  @override
  String get timeTunnelViewOptions => 'Opções de visualização';

  @override
  String timeTunnelWeeksBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count semanas',
      one: 'Há uma semana',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelWith(String name) {
    return 'Com $name';
  }

  @override
  String timeTunnelYearsBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Há $count anos',
      one: 'Há um ano',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelYourDay => 'O teu dia';

  @override
  String tinyAsrModelSize(String size) {
    return '$size MB';
  }

  @override
  String get tinyAsrProviderDescription =>
      'Transcreve voz neste dispositivo sem servidor. Descarrega os idiomas que falas e seleciona um no teu perfil de inferência.';

  @override
  String get tinyAsrSearchHint => 'Procurar idiomas';

  @override
  String get transcriptCorrectionNotSaved =>
      'Não foi possível guardar a tua resposta. Tenta novamente.';

  @override
  String transcriptCorrectionSemantics(String heard, String term) {
    return '$heard, correção sugerida: $term';
  }

  @override
  String get transcriptCorrectionsHint =>
      'As tuas palavras ficam como estão até aceitares uma correção.';

  @override
  String get transcriptCorrectionsHintSummaryWaits =>
      'As tuas palavras ficam como estão até aceitares uma correção. O resumo espera pela tua resposta.';

  @override
  String transcriptCorrectionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ouvi tudo isto bem?',
      many: 'Ouvi tudo isto bem?',
      one: 'Ouvi isto bem?',
    );
    return '$_temp0';
  }

  @override
  String transcriptLanguageLabel(String language) {
    return 'Idioma: $language';
  }

  @override
  String transcriptModelLabel(String provider, String model) {
    return 'Modelo: $provider, $model';
  }

  @override
  String ttsModelDownloadConfirm(String size) {
    return 'Transferir ($size)';
  }

  @override
  String ttsModelDownloadMessage(String size) {
    return 'A leitura em voz alta funciona neste dispositivo e precisa de uma transferência única do modelo de voz de $size. Recomenda-se Wi-Fi.';
  }

  @override
  String get ttsModelDownloadTitle => 'Transferir o modelo de voz?';

  @override
  String unifiedGoalsArchivedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Objetivos arquivados · $count',
      one: 'Objetivo arquivado · 1',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsEmptyInvitation =>
      'Diz ao teu coach o que queres este ano. Daí nasce um objetivo com um primeiro passo.';

  @override
  String get unifiedGoalStatusAchieved => 'Objetivo alcançado';

  @override
  String get unifiedGoalStatusAtRisk => 'Em risco';

  @override
  String get unifiedGoalStatusRecovering => 'A recuperar o ritmo';

  @override
  String unifiedGoalSummaryAllOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Todos os $count hábitos estão no bom caminho — hoje não é preciso nada.',
      one: 'O teu hábito está no bom caminho — hoje não é preciso nada.',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalSummaryNoData =>
      'Ainda nada registado. Regista um hábito ou adiciona algo para acompanhar.';

  @override
  String unifiedGoalSummaryPartial(int onTrack, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$onTrack de $total hábitos no bom caminho',
      one: '$onTrack de 1 hábito no bom caminho',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsUngroupedHabitsHeader => 'Sem objetivo';

  @override
  String get unlinkButton => 'Desvincular';

  @override
  String unlinkTaskConfirmNamed(String title) {
    return 'Desvincular «$title»? A tarefa em si não é excluída.';
  }

  @override
  String get unlinkTaskFailedMessage =>
      'Não foi possível desvincular a tarefa. Tente novamente.';

  @override
  String get unlinkTaskTitle => 'Desvincular tarefa';

  @override
  String get videoCannotPlay => 'Não é possível reproduzir este vídeo.';

  @override
  String get videoExitFullScreen => 'Sair da tela cheia';

  @override
  String get videoFullScreen => 'Tela cheia';

  @override
  String get videoNotOnThisDevice =>
      'Este vídeo ainda não está neste dispositivo. Se for grande demais para o seu servidor de sincronização, ele fica no dispositivo em que você o adicionou.';

  @override
  String get videoPause => 'Pausar vídeo';

  @override
  String get videoPlay => 'Reproduzir vídeo';

  @override
  String get videoStaysOnThisDevice =>
      'Grande demais para o seu servidor de sincronização, então este vídeo fica neste dispositivo.';

  @override
  String get videoTimeline => 'Linha do tempo do vídeo';

  @override
  String get viewMenuTitle => 'Ver';

  @override
  String get viewMenuZoomIn => 'Ampliar';

  @override
  String get viewMenuZoomOut => 'Diminuir zoom';

  @override
  String get viewMenuZoomReset => 'Tamanho real';

  @override
  String get voiceAutoSend => 'Enviar quando acabar de falar';

  @override
  String get voiceNoteInboxDismiss => 'Manter como nota';

  @override
  String get voiceNoteInboxKept => 'Retirada desta lista';

  @override
  String get voiceNoteInboxKeptDescription =>
      'A gravação continua no teu diário.';

  @override
  String get voiceNoteInboxMakeTask => 'Transformar em tarefa';

  @override
  String get voiceNoteInboxMakeTaskFailed => 'Não foi possível criar a tarefa';

  @override
  String get voiceNoteInboxMakeTaskFailedDescription =>
      'A nota de voz continua aqui.';

  @override
  String get voiceNoteInboxTitle => 'Notas de voz sem tarefa';

  @override
  String get voiceNoteInboxUntitled => 'Ainda não transcrita';

  @override
  String get whatsNewBadgeNew => 'NOVO';

  @override
  String get whatsNewDoneButton => 'Concluído';

  @override
  String get whatsNewSkipButton => 'Saltar';

  @override
  String get yearInSpaceTitle => 'Ano no espaço';

  @override
  String get yearInSpaceUnavailable =>
      'O ano no espaço precisa de gráficos 3D, que não arrancaram neste dispositivo.';
}
