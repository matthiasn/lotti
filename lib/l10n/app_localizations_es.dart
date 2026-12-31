// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get activeLabel => 'Activo';

  @override
  String get addActionAddEvent => 'Añadir un evento';

  @override
  String get addActionAddEventHint => 'Crea un evento y lo abre.';

  @override
  String get addActionAddImageFromClipboard => 'Pegar una imagen';

  @override
  String get addActionAddImageFromClipboardHint =>
      'Adjunta la imagen de tu portapapeles.';

  @override
  String get addActionAddScreenshot => 'Hacer una captura de pantalla';

  @override
  String get addActionAddScreenshotHint =>
      'Cierra este menú y luego captura la pantalla.';

  @override
  String get addActionAddTask => 'Tarea';

  @override
  String get addActionAddTimer => 'Temporizador';

  @override
  String get addActionAddTimeRecording => 'Registro de tiempo';

  @override
  String get addActionCreateLinkedTask => 'Vincular una tarea nueva';

  @override
  String get addActionCreateLinkedTaskHint =>
      'Crea y abre una nueva tarea vinculada a esta.';

  @override
  String get addActionCreateTask => 'Añadir una tarea';

  @override
  String get addActionCreateTaskHint => 'Crea una nueva tarea y la abre.';

  @override
  String get addActionImportImage => 'Importar una imagen';

  @override
  String get addActionImportImageHint =>
      'Abre tu galería o el selector de archivos.';

  @override
  String get addActionImportVideo => 'Importar un vídeo';

  @override
  String get addActionPasteImageFailed =>
      'No se pudo pegar una imagen del portapapeles';

  @override
  String get addActionStartTimer => 'Iniciar un temporizador';

  @override
  String get addActionStartTimerHint =>
      'Empieza a registrar el tiempo de inmediato.';

  @override
  String get addHabitCommentLabel => 'Comentario';

  @override
  String get addHabitDateLabel => 'Completado a las';

  @override
  String get addLinkedEntryLabel => 'Añadir entrada vinculada';

  @override
  String get addMeasurementCommentLabel => 'Comentario';

  @override
  String get addMeasurementDateLabel => 'Observado a las';

  @override
  String get addMeasurementSaveButton => 'Guardar';

  @override
  String get addToDictionary => 'Añadir al diccionario';

  @override
  String get addToDictionaryDuplicate =>
      'El término ya existe en el diccionario';

  @override
  String get addToDictionarySaveFailed => 'Error al guardar el diccionario';

  @override
  String get addToDictionarySuccess => 'Término añadido al diccionario';

  @override
  String get addToDictionaryTooLong =>
      'Término demasiado largo (máx. 50 caracteres)';

  @override
  String agentABComparisonChoose(String option) {
    return 'Elegir $option';
  }

  @override
  String agentABComparisonOption(String option) {
    return 'Opción $option';
  }

  @override
  String agentABComparisonPrefer(String option) {
    return 'Prefiero la Opción $option';
  }

  @override
  String get agentBinaryChoiceNo => 'No';

  @override
  String get agentBinaryChoiceYes => 'Sí';

  @override
  String agentCardListenMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get agentCardSkipNextUpdate => 'Omitir la próxima actualización';

  @override
  String agentCardSummaryAge(String age) {
    return 'Resumen actualizado $age';
  }

  @override
  String get agentCardUpdate => 'Actualizar';

  @override
  String get agentCategoryRatingsScaleMax => 'Arreglar primero';

  @override
  String get agentCategoryRatingsScaleMin => 'Déjalo';

  @override
  String agentCategoryRatingsStarLabel(int starIndex, int totalStars) {
    return '$starIndex de $totalStars estrellas';
  }

  @override
  String get agentCategoryRatingsSubmit => 'Usar estas prioridades';

  @override
  String get agentCategoryRatingsSubtitle =>
      '¿Qué tan importante es que arregle cada uno de estos puntos? 1 significa déjalo así, 5 significa arréglalo primero.';

  @override
  String get agentCategoryRatingsTitle => 'Ayúdame a priorizar';

  @override
  String agentChatFailedOutOfCredit(String message) {
    return 'Tu cuenta del proveedor de IA se ha quedado sin saldo: $message';
  }

  @override
  String agentChatFailedProviderSaid(String message) {
    return 'Tu proveedor de IA respondió: $message';
  }

  @override
  String agentControlsActionError(String error) {
    return 'La acción falló: $error';
  }

  @override
  String get agentControlsDeleteButton => 'Eliminar permanentemente';

  @override
  String get agentControlsDeleteDialogContent =>
      'Esto eliminará permanentemente todos los datos de este agente, incluyendo su historial, informes y observaciones. Esta acción no se puede deshacer.';

  @override
  String get agentControlsDeleteDialogTitle => '¿Eliminar agente?';

  @override
  String get agentControlsDestroyButton => 'Destruir';

  @override
  String get agentControlsDestroyDialogContent =>
      'Esto desactivará permanentemente al agente. Su historial se conservará para auditoría.';

  @override
  String get agentControlsDestroyDialogTitle => '¿Destruir agente?';

  @override
  String get agentControlsDestroyedMessage => 'Este agente ha sido destruido.';

  @override
  String get agentControlsPauseButton => 'Pausar';

  @override
  String get agentControlsReanalyzeButton => 'Reanalizar';

  @override
  String get agentControlsResumeButton => 'Reanudar';

  @override
  String get agentConversationEmpty => 'Aún no hay conversaciones.';

  @override
  String get agentConversationLiveBanner =>
      'El agente sigue trabajando en esta conversación. Si lo detienes, se conservan los mensajes guardados y se descarta la respuesta en curso.';

  @override
  String get agentConversationStopped => 'Detenida';

  @override
  String agentConversationThreadSummary(
    int messageCount,
    int toolCallCount,
    String shortId,
  ) {
    return '$messageCount mensajes, $toolCallCount llamadas a herramientas · $shortId';
  }

  @override
  String agentConversationTokenCount(String tokenCount) {
    return '$tokenCount tokens';
  }

  @override
  String get agentDefaultProfileLabel => 'Perfil de inferencia predeterminado';

  @override
  String agentDetailErrorLoading(String error) {
    return 'Error al cargar el agente: $error';
  }

  @override
  String get agentDetailNotFound => 'Agente no encontrado.';

  @override
  String get agentDetailUnexpectedType => 'Tipo de entidad inesperado.';

  @override
  String get agentEvolutionApprovalRate => 'Tasa de aprobación';

  @override
  String get agentEvolutionChartMttrTrend => 'Tendencia MTTR';

  @override
  String get agentEvolutionChartSuccessRateTrend => 'Tasa de éxito';

  @override
  String get agentEvolutionChartVersionPerformance => 'Por versión';

  @override
  String get agentEvolutionChartWakeHistory => 'Historial de activaciones';

  @override
  String get agentEvolutionChatPlaceholder =>
      'Comparte comentarios o pregunta sobre el rendimiento...';

  @override
  String get agentEvolutionCurrentDirectives => 'Directivas actuales';

  @override
  String get agentEvolutionHistoryTitle => 'Historial de evolución';

  @override
  String get agentEvolutionMetricActive => 'Activos';

  @override
  String get agentEvolutionMetricAvgDuration => 'Duración media';

  @override
  String get agentEvolutionMetricFailures => 'Fallos';

  @override
  String get agentEvolutionMetricSuccess => 'Éxito';

  @override
  String get agentEvolutionMetricWakes => 'Activaciones';

  @override
  String get agentEvolutionNoSessions => 'Aún no hay sesiones de evolución';

  @override
  String get agentEvolutionNoteRecorded => 'Nota registrada';

  @override
  String get agentEvolutionProposalApprovalFailed =>
      'Error en la aprobación — inténtalo de nuevo';

  @override
  String get agentEvolutionProposalRationale => 'Justificación';

  @override
  String get agentEvolutionProposalRejected =>
      'Propuesta rechazada — continúa la conversación';

  @override
  String get agentEvolutionProposalTitle => 'Cambios propuestos';

  @override
  String get agentEvolutionProposedDirectives => 'Directivas propuestas';

  @override
  String get agentEvolutionSessionAbandoned => 'Sesión finalizada sin cambios';

  @override
  String agentEvolutionSessionCompleted(int version) {
    return 'Sesión completada — versión $version creada';
  }

  @override
  String get agentEvolutionSessionCount => 'Sesiones';

  @override
  String get agentEvolutionSessionError =>
      'No se pudo iniciar la sesión de evolución';

  @override
  String agentEvolutionSessionProgress(int sessionNumber, int totalSessions) {
    return 'Sesión $sessionNumber de $totalSessions';
  }

  @override
  String get agentEvolutionSessionStarting =>
      'Iniciando sesión de evolución...';

  @override
  String agentEvolutionSessionTitle(int sessionNumber) {
    return 'Evolución #$sessionNumber';
  }

  @override
  String agentEvolutionSoulCurrentField(String field) {
    return 'Actual — $field';
  }

  @override
  String agentEvolutionSoulProposedField(String field) {
    return 'Propuesto — $field';
  }

  @override
  String get agentEvolutionStatusAbandoned => 'Abandonado';

  @override
  String get agentEvolutionStatusActive => 'Activo';

  @override
  String get agentEvolutionStatusCompleted => 'Completado';

  @override
  String get agentEvolutionTimelineFeedbackLabel => 'Comentarios';

  @override
  String get agentEvolutionVersionProposed => 'Versión propuesta';

  @override
  String get agentFeedbackCategoryAccuracy => 'Precisión';

  @override
  String get agentFeedbackCategoryBreakdownTitle => 'Desglose por categoría';

  @override
  String get agentFeedbackCategoryCommunication => 'Comunicación';

  @override
  String get agentFeedbackCategoryGeneral => 'General';

  @override
  String get agentFeedbackCategoryPrioritization => 'Priorización';

  @override
  String get agentFeedbackCategoryTimeliness => 'Puntualidad';

  @override
  String get agentFeedbackCategoryTooling => 'Herramientas';

  @override
  String get agentFeedbackClassificationTitle => 'Clasificación de comentarios';

  @override
  String get agentFeedbackExcellenceTitle => 'Notas de excelencia';

  @override
  String get agentFeedbackGrievancesTitle => 'Quejas';

  @override
  String get agentFeedbackHighPriorityTitle => 'Comentarios de alta prioridad';

  @override
  String agentFeedbackItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get agentFeedbackSourceDecision => 'Decisión';

  @override
  String get agentFeedbackSourceMetric => 'Métrica';

  @override
  String get agentFeedbackSourceObservation => 'Observación';

  @override
  String get agentFeedbackSourceRating => 'Calificación';

  @override
  String get agentFormSectionTitle => 'Tu agente';

  @override
  String get agentInstancesEmptyFiltered =>
      'Ninguna instancia coincide con tus filtros.';

  @override
  String get agentInstancesFilterClearAll => 'Limpiar todo';

  @override
  String get agentInstancesFilterClearSection => 'Limpiar';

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
      other: '$count activos',
      one: '1 activo',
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
  String get agentInstancesKindEvolution => 'Evolución';

  @override
  String get agentInstancesKindTaskAgent => 'Agente de tareas';

  @override
  String get agentInstancesPageTitle => 'Instancias de agentes';

  @override
  String agentInstancesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instancias',
      one: '1 instancia',
    );
    return '$_temp0';
  }

  @override
  String agentInstancesResultCountFiltered(int filtered, int total) {
    return '$filtered de $total';
  }

  @override
  String get agentInstancesSearchClear => 'Limpiar búsqueda';

  @override
  String get agentInstancesSearchPlaceholder => 'Buscar instancias…';

  @override
  String get agentInstancesSortName => 'Nombre';

  @override
  String get agentInstancesSortOldest => 'Más antiguas';

  @override
  String get agentInstancesSortRecent => 'Recientes';

  @override
  String get agentInstancesTitle => 'Instancias';

  @override
  String get agentInstancesToolbarFilters => 'Filtros';

  @override
  String get agentInstancesToolbarGroupBy => 'Agrupar por';

  @override
  String get agentInstancesUnassignedSoul => 'Sin asignar';

  @override
  String get agentKnowledgeConfirm => 'Confirmar';

  @override
  String get agentKnowledgeEdit => 'Editar';

  @override
  String get agentKnowledgeEditCancel => 'Cancelar';

  @override
  String get agentKnowledgeEditHookHint => 'Resumen de una línea';

  @override
  String get agentKnowledgeEditSave => 'Guardar';

  @override
  String get agentKnowledgeEditStatementHint => '¿Qué debo recordar?';

  @override
  String get agentKnowledgeEditTitle => 'Edita lo que recuerdo';

  @override
  String get agentKnowledgeEmpty => 'Nada aún — recordaré lo que me digas.';

  @override
  String get agentKnowledgeFactOptions => 'Opciones de este dato';

  @override
  String get agentKnowledgeLoadError =>
      'No se pudo cargar lo que he aprendido.';

  @override
  String get agentKnowledgeProposedHeader => '¿Lo he entendido bien?';

  @override
  String get agentKnowledgeRetract => 'Olvidar';

  @override
  String get agentKnowledgeRetry => 'Intentar de nuevo';

  @override
  String get agentKnowledgeSaveFailed =>
      'No se ha guardado. Inténtalo de nuevo.';

  @override
  String get agentKnowledgeStale => '¿Sigue siendo así?';

  @override
  String get agentKnowledgeStillTrueYes => 'Sí';

  @override
  String get agentKnowledgeTitle => 'Lo que he aprendido';

  @override
  String get agentLifecycleActive => 'Activo';

  @override
  String get agentLifecycleCreated => 'Creado';

  @override
  String get agentLifecycleDestroyed => 'Destruido';

  @override
  String get agentLifecycleDormant => 'Inactivo';

  @override
  String get agentMessageKindAction => 'Acción';

  @override
  String get agentMessageKindMilestone => 'Hito';

  @override
  String get agentMessageKindObservation => 'Observación';

  @override
  String get agentMessageKindRetraction => 'Retractación';

  @override
  String get agentMessageKindSummary => 'Resumen';

  @override
  String get agentMessageKindSystem => 'Sistema';

  @override
  String get agentMessageKindSystemPrompt => 'Prompt del sistema';

  @override
  String get agentMessageKindThought => 'Pensamiento';

  @override
  String get agentMessageKindToolResult => 'Resultado de herramienta';

  @override
  String get agentMessageKindUser => 'Usuario';

  @override
  String get agentMessagePayloadEmpty => '(sin contenido)';

  @override
  String get agentMessagesEmpty => 'Aún no hay mensajes.';

  @override
  String agentMessagesErrorLoading(String error) {
    return 'Error al cargar los mensajes: $error';
  }

  @override
  String get agentObservationsEmpty =>
      'Aún no se han registrado observaciones.';

  @override
  String get agentPendingWakesDeleteTooltip => 'Eliminar activación';

  @override
  String get agentPendingWakesEmptyFiltered =>
      'Ninguna activación coincide con tus filtros.';

  @override
  String get agentPendingWakesFilterSectionType => 'Tipo';

  @override
  String get agentPendingWakesGroupByType => 'Tipo';

  @override
  String get agentPendingWakesPendingLabel => 'Pendiente';

  @override
  String agentPendingWakesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activaciones',
      one: '1 activación',
    );
    return '$_temp0';
  }

  @override
  String agentPendingWakesRunningHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En ejecución ($count)',
      one: 'En ejecución',
    );
    return '$_temp0';
  }

  @override
  String get agentPendingWakesScheduledLabel => 'Programado';

  @override
  String get agentPendingWakesSearchPlaceholder => 'Buscar activaciones…';

  @override
  String get agentPendingWakesSortDueLatest => 'Vence más tarde';

  @override
  String get agentPendingWakesSortDueSoonest => 'Vence antes';

  @override
  String get agentPendingWakesTitle => 'Ciclos de activación';

  @override
  String get agentReportHistoryBadge => 'Informe';

  @override
  String get agentReportHistoryEmpty => 'Aún no hay instantáneas de informes.';

  @override
  String get agentReportHistoryError =>
      'Se produjo un error al cargar el historial de informes.';

  @override
  String get agentReportNone => 'Aún no hay informe disponible.';

  @override
  String get agentRitualContinueAction => 'Continuar la conversación';

  @override
  String get agentRitualOpeningHint =>
      'Leyendo lo que ha pasado desde vuestra última conversación…';

  @override
  String get agentRitualReviewAction => 'Iniciar conversación';

  @override
  String get agentRitualReviewNegativeSignals => 'Negativo';

  @override
  String get agentRitualReviewNeutralSignals => 'Neutro';

  @override
  String get agentRitualReviewNoFeedback =>
      'No hay señales de comentarios en esta ventana';

  @override
  String get agentRitualReviewNoNegativeSignals =>
      'No hay señales de comentarios negativos en esta pestaña';

  @override
  String get agentRitualReviewNoNeutralSignals =>
      'No hay señales de comentarios neutrales en esta pestaña';

  @override
  String get agentRitualReviewNoPositiveSignals =>
      'No hay señales de comentarios positivos en esta pestaña';

  @override
  String get agentRitualReviewPositiveSignals => 'Positivo';

  @override
  String get agentRitualReviewProposalSection => 'Propuesta actual';

  @override
  String get agentRitualReviewSessionHistory => 'Conversaciones anteriores';

  @override
  String get agentRitualReviewTitle => 'Conversación individual';

  @override
  String get agentRitualSinceLastHeading => 'Desde nuestra última conversación';

  @override
  String get agentRitualStartHeading => 'Iniciar una conversación individual';

  @override
  String get agentRitualSummaryApprovedChangesHeading => 'Cambios aprobados';

  @override
  String get agentRitualSummaryConversationHeading => 'Conversación';

  @override
  String get agentRitualSummaryRecapHeading => 'Resumen de la sesión';

  @override
  String get agentRitualSummaryRoleAssistant => 'Agente';

  @override
  String get agentRitualSummaryRoleUser => 'Tú';

  @override
  String get agentRitualSummaryStartHint =>
      'Repasa qué te molestó, qué funcionó y qué debería cambiar a continuación.';

  @override
  String get agentRitualSummaryTokensSinceLast =>
      'Tokens desde la última conversación individual';

  @override
  String get agentRitualSummaryWakeHistory30Days =>
      'Actividad de activaciones (últimos 30 días)';

  @override
  String get agentRitualSummaryWakesSinceLast =>
      'Activaciones desde la última conversación individual';

  @override
  String get agentRitualTypingSemantics =>
      'El agente está redactando una respuesta';

  @override
  String agentRitualWakesSinceLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activaciones desde vuestra última conversación',
      one: '1 activación desde vuestra última conversación',
    );
    return '$_temp0';
  }

  @override
  String get agentRunningIndicator => 'Ejecutando';

  @override
  String get agentSessionProgressTitle => 'Progreso de sesión';

  @override
  String get agentSettingsSubtitle => 'Plantillas, instancias y monitoreo';

  @override
  String get agentSettingsTitle => 'Agentes';

  @override
  String get agentSoulAntiSycophancyLabel => 'Política anti-adulación';

  @override
  String get agentSoulAssignedTemplatesTitle => 'Plantillas asignadas';

  @override
  String get agentSoulAssignmentLabel => 'Alma';

  @override
  String get agentSoulCoachingStyleLabel => 'Estilo de coaching';

  @override
  String get agentSoulCreatedSuccess => 'Alma creada';

  @override
  String get agentSoulCreateTitle => 'Crear alma';

  @override
  String get agentSoulDeleteConfirmBody =>
      'Esto eliminará el alma y todas sus versiones.';

  @override
  String get agentSoulDeleteConfirmTitle => 'Eliminar alma';

  @override
  String get agentSoulDetailTitle => 'Detalle del alma';

  @override
  String get agentSoulDisplayNameLabel => 'Nombre';

  @override
  String get agentSoulEvolutionHistoryTitle =>
      'Historial de evolución del alma';

  @override
  String get agentSoulEvolutionNoSessions =>
      'Aún no hay sesiones de evolución del alma';

  @override
  String get agentSoulFieldAntiSycophancy => 'Anti-adulación';

  @override
  String get agentSoulFieldCoachingStyle => 'Estilo de coaching';

  @override
  String get agentSoulFieldToneBounds => 'Límites de tono';

  @override
  String get agentSoulFieldVoice => 'Voz';

  @override
  String get agentSoulInfoTab => 'Información';

  @override
  String get agentSoulNoneAssigned => 'Sin alma asignada';

  @override
  String get agentSoulNotFound => 'Alma no encontrada';

  @override
  String get agentSoulProposalSubtitle => 'Cambios de personalidad propuestos';

  @override
  String get agentSoulProposalTitle => 'Propuesta de personalidad del alma';

  @override
  String get agentSoulReviewStartAction => 'Iniciar revisión de personalidad';

  @override
  String get agentSoulReviewStartHint =>
      'Inicia una sesión enfocada en la personalidad para revisar comentarios y evolucionar la voz, el tono, el estilo de coaching y la franqueza.';

  @override
  String agentSoulReviewTemplateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plantillas comparten esta alma',
      one: '1 plantilla comparte esta alma',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulReviewTitle => 'Conversación individual sobre el alma';

  @override
  String get agentSoulRollbackAction => 'Volver a esta versión';

  @override
  String agentSoulRollbackConfirm(int version) {
    return '¿Volver a la versión $version? Todas las plantillas que usan esta alma se verán afectadas.';
  }

  @override
  String get agentSoulSelectTitle => 'Seleccionar alma';

  @override
  String get agentSoulsEmptyFiltered => 'Ningún alma coincide con tus filtros.';

  @override
  String get agentSoulSettingsTab => 'Configuración';

  @override
  String agentSoulsResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count almas',
      one: '1 alma',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulsSearchPlaceholder => 'Buscar almas…';

  @override
  String get agentSoulsTitle => 'Almas';

  @override
  String get agentSoulToneBoundsLabel => 'Límites de tono';

  @override
  String get agentSoulVersionHistoryTitle => 'Historial de versiones';

  @override
  String agentSoulVersionLabel(int version) {
    return 'Versión $version';
  }

  @override
  String get agentSoulVersionSaved => 'Nueva versión de alma guardada';

  @override
  String get agentSoulVoiceDirectiveLabel => 'Directiva de voz';

  @override
  String get agentsPageEmpty =>
      'Aún no hay agentes de objetivos. Crea uno y seguirá tu progreso discretamente.';

  @override
  String get agentsPageLoadFailed =>
      'No se pudieron cargar tus agentes ahora mismo.';

  @override
  String get agentStateConsecutiveFailures => 'Fallos consecutivos';

  @override
  String agentStateErrorLoading(String error) {
    return 'Error al cargar el estado: $error';
  }

  @override
  String get agentStateHeading => 'Información de estado';

  @override
  String get agentStateLastWake => 'Última activación';

  @override
  String get agentStateNextWake => 'Próxima activación';

  @override
  String get agentStateRevision => 'Revisión';

  @override
  String get agentStateSleepingUntil => 'Durmiendo hasta';

  @override
  String get agentStateWakeCount => 'Número de activaciones';

  @override
  String get agentStopWakeStopping => 'Deteniendo…';

  @override
  String get agentStopWakeTooltip => 'Detén la inferencia en curso';

  @override
  String get agentSuggestionTimeEntryUpdateCurrent => 'Actual';

  @override
  String get agentSuggestionTimeEntryUpdateNoChange => '(sin cambios)';

  @override
  String get agentSuggestionTimeEntryUpdateProposed => 'Propuesto';

  @override
  String get agentSuggestionTimeEntryUpdateUnavailable =>
      'Entrada original no disponible';

  @override
  String agentSummaryAddItem(Object title) {
    return 'Añadir: «$title»';
  }

  @override
  String agentSummaryArchiveItem(Object title) {
    return 'Archivar: «$title»';
  }

  @override
  String agentSummaryAssignLabel(String label) {
    return 'Asignar etiqueta: «$label»';
  }

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Resumir la grabación del $date en el contexto de la tarea';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Resumir la grabación del $date en el contexto del evento';
  }

  @override
  String agentSummaryBackfillImageAnalysis(Object date) {
    return 'Ejecutar el análisis de imagen en el contexto de la tarea para la imagen del $date';
  }

  @override
  String agentSummaryBackfillImageAnalysisEvent(Object date) {
    return 'Ejecutar el análisis de imagen en el contexto del evento para la imagen del $date';
  }

  @override
  String agentSummaryBackfillTranscription(Object date) {
    return 'Ejecutar el reconocimiento de voz en el contexto de la tarea para la grabación del $date';
  }

  @override
  String agentSummaryBackfillTranscriptionEvent(Object date) {
    return 'Ejecutar el reconocimiento de voz en el contexto del evento para la grabación del $date';
  }

  @override
  String agentSummaryCheckItem(Object title) {
    return 'Marcar: «$title»';
  }

  @override
  String agentSummaryCreateDocument(String title) {
    return 'Crear el documento «$title»';
  }

  @override
  String agentSummaryCreateFollowUp(Object title) {
    return 'Crear tarea de seguimiento: «$title»';
  }

  @override
  String agentSummaryCreateFollowUpRelated(Object title, Object relation) {
    return 'Crear tarea de seguimiento: «$title» — $relation';
  }

  @override
  String agentSummaryCreateProject(Object project) {
    return 'Crear el proyecto «$project» y mover la tarea allí';
  }

  @override
  String agentSummaryCreateTask(Object title) {
    return 'Crear tarea: $title';
  }

  @override
  String agentSummaryDocumentVersion(String title) {
    return 'Nueva versión de «$title»';
  }

  @override
  String agentSummaryFollowUpTask(Object title) {
    return 'Tarea de seguimiento: $title';
  }

  @override
  String agentSummaryGoalRevisionCadence(String value) {
    return 'Cambiar la frecuencia a $value';
  }

  @override
  String agentSummaryGoalRevisionPeriod(String value) {
    return 'Cambiar el período a $value';
  }

  @override
  String agentSummaryGoalRevisionScope(String value) {
    return 'se aplica a $value';
  }

  @override
  String agentSummaryGoalRevisionTarget(String value) {
    return 'Cambiar el objetivo a $value';
  }

  @override
  String agentSummaryLinkPullRequest(String number, String title) {
    return 'Vincular la pull request #$number «$title»';
  }

  @override
  String agentSummaryMigrateItem(Object title) {
    return 'Mover a la tarea de seguimiento: «$title»';
  }

  @override
  String get agentSummaryRecommendNextSteps =>
      'Recomendar los pasos siguientes';

  @override
  String agentSummaryRecommendNextStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recomendar $count pasos siguientes',
      one: 'Recomendar 1 paso siguiente',
    );
    return '$_temp0';
  }

  @override
  String agentSummaryRestoreItem(Object title) {
    return 'Restaurar: «$title»';
  }

  @override
  String agentSummaryReviseTimeEntryText(Object summary) {
    return 'Revisar el texto del registro de tiempo: «$summary»';
  }

  @override
  String agentSummarySetDueDate(Object date) {
    return 'Poner la fecha límite en $date';
  }

  @override
  String agentSummarySetEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Poner la estimación en $minutes minutos',
      one: 'Poner la estimación en 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String agentSummarySetLanguage(Object language) {
    return 'Poner el idioma en «$language»';
  }

  @override
  String agentSummarySetPriority(Object priority) {
    return 'Poner la prioridad en $priority';
  }

  @override
  String agentSummarySetProject(Object project) {
    return 'Mover al proyecto «$project»';
  }

  @override
  String agentSummarySetStatus(Object status) {
    return 'Poner el estado en $status';
  }

  @override
  String agentSummarySetTitle(Object title) {
    return 'Poner el título en «$title»';
  }

  @override
  String agentSummarySuggestEventTime(String range) {
    return 'Fijar la hora del evento en $range';
  }

  @override
  String get agentSummarySuggestFollowUpTask =>
      'Proponer una tarea de seguimiento';

  @override
  String get agentSummarySuggestNote => 'Añadir esta nota al evento';

  @override
  String agentSummarySuggestPerson(Object name) {
    return '$name estuvo allí';
  }

  @override
  String get agentSummarySuggestPersonUnnamed => 'Alguien estuvo allí';

  @override
  String agentSummaryTimeEntry(Object range, Object summary) {
    return 'Registro de tiempo $range: «$summary»';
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
    return 'desde $start';
  }

  @override
  String agentSummaryTimeRangeUntil(Object end) {
    return 'hasta $end';
  }

  @override
  String agentSummaryUncheckItem(Object title) {
    return 'Desmarcar: «$title»';
  }

  @override
  String agentSummaryUpdateItem(Object title) {
    return 'Modificar: «$title»';
  }

  @override
  String agentSummaryUpdateProjectStatus(Object status) {
    return 'Poner el estado del proyecto en $status';
  }

  @override
  String get agentSummaryUpdateTimeEntry => 'Actualizar el registro de tiempo';

  @override
  String agentSummaryUpdateTimeEntryRange(Object range) {
    return 'Actualizar el registro de tiempo $range';
  }

  @override
  String agentSummaryUpdateTimeEntryRangeText(Object range, Object summary) {
    return 'Actualizar el registro de tiempo $range: «$summary»';
  }

  @override
  String get agentTabActivity => 'Actividad';

  @override
  String get agentTabConversations => 'Conversaciones';

  @override
  String get agentTabObservations => 'Observaciones';

  @override
  String get agentTabReports => 'Informes';

  @override
  String get agentTabStats => 'Estadísticas';

  @override
  String get agentTemplateAggregateTokenUsageHeading => 'Uso total de tokens';

  @override
  String get agentTemplateAssignedLabel => 'Plantilla';

  @override
  String get agentTemplateCreatedSuccess => 'Plantilla creada';

  @override
  String get agentTemplateCreateTitle => 'Crear plantilla';

  @override
  String get agentTemplateDeleteConfirm =>
      '¿Eliminar esta plantilla? Esto no se puede deshacer.';

  @override
  String get agentTemplateDeleteHasInstances =>
      'No se puede eliminar: agentes activos están usando esta plantilla.';

  @override
  String get agentTemplateDisplayNameLabel => 'Nombre';

  @override
  String get agentTemplateEditTitle => 'Editar plantilla';

  @override
  String get agentTemplateEvolutionTab => 'Evolución';

  @override
  String get agentTemplateEvolveApprove => 'Aprobar y guardar';

  @override
  String get agentTemplateEvolveReject => 'Rechazar';

  @override
  String get agentTemplateGeneralDirectiveHint =>
      'Define la personalidad, herramientas, objetivos y estilo de interacción del agente...';

  @override
  String get agentTemplateGeneralDirectiveLabel => 'Directiva general';

  @override
  String get agentTemplateInstanceBreakdownHeading => 'Desglose por instancia';

  @override
  String agentTemplateInstanceLastActive(String date) {
    return 'Última activación: $date';
  }

  @override
  String get agentTemplateInstanceNeverActive => 'Nunca se ha activado';

  @override
  String get agentTemplateInstanceOpenTask => 'Abrir tarea';

  @override
  String get agentTemplateInstancesEmpty => 'Aún no hay instancias.';

  @override
  String get agentTemplateInstancesHeading => 'Instancias';

  @override
  String agentTemplateInstanceStarted(String date) {
    return 'Iniciada el $date';
  }

  @override
  String get agentTemplateKindDayAgent => 'Agente diario';

  @override
  String get agentTemplateKindEventAgent => 'Agente de eventos';

  @override
  String get agentTemplateKindImprover => 'Mejorador de plantilla';

  @override
  String get agentTemplateKindProjectAgent => 'Agente de proyecto';

  @override
  String get agentTemplateKindTaskAgent => 'Agente de tareas';

  @override
  String get agentTemplateMetricsTotalWakes => 'Activaciones totales';

  @override
  String get agentTemplateNoneAssigned => 'Sin plantilla asignada';

  @override
  String get agentTemplateNoTemplates =>
      'No hay plantillas disponibles. Crea una primero en Ajustes.';

  @override
  String get agentTemplateNotFound => 'Plantilla no encontrada';

  @override
  String get agentTemplateNoVersions => 'Sin versiones';

  @override
  String get agentTemplateReportDirectiveHint =>
      'Define la estructura del informe, secciones requeridas y reglas de formato...';

  @override
  String get agentTemplateReportDirectiveLabel => 'Directiva de informe';

  @override
  String get agentTemplateReportsEmpty => 'Aún no hay informes.';

  @override
  String get agentTemplateReportsTab => 'Informes';

  @override
  String get agentTemplateRollbackAction => 'Volver a esta versión';

  @override
  String agentTemplateRollbackConfirm(int version) {
    return '¿Volver a la versión $version? El agente usará esta versión en su próxima activación.';
  }

  @override
  String get agentTemplateSaveNewVersion => 'Guardar';

  @override
  String get agentTemplateSelectTitle => 'Seleccionar plantilla';

  @override
  String get agentTemplatesEmptyFiltered =>
      'Ninguna plantilla coincide con tus filtros.';

  @override
  String get agentTemplateSettingsTab => 'Ajustes';

  @override
  String get agentTemplatesFilterSectionKind => 'Tipo';

  @override
  String get agentTemplatesGroupByKind => 'Tipo';

  @override
  String get agentTemplatesGroupNone => 'Todas';

  @override
  String agentTemplatesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plantillas',
      one: '1 plantilla',
    );
    return '$_temp0';
  }

  @override
  String get agentTemplatesSearchPlaceholder => 'Buscar plantillas…';

  @override
  String get agentTemplateStatsTab => 'Estadísticas';

  @override
  String get agentTemplateStatusActive => 'Activo';

  @override
  String get agentTemplateStatusArchived => 'Archivado';

  @override
  String get agentTemplatesTitle => 'Plantillas de agentes';

  @override
  String get agentTemplateSwitchHint =>
      'Para usar una plantilla diferente, destruye este agente y crea uno nuevo.';

  @override
  String get agentTemplateVersionHistoryTitle => 'Historial de versiones';

  @override
  String agentTemplateVersionLabel(int version) {
    return 'Versión $version';
  }

  @override
  String get agentTemplateVersionSaved => 'Se guardó una nueva versión';

  @override
  String get agentThreadReportLabel => 'Informe producido durante este ciclo';

  @override
  String get agentTokenUsageCachedTokens => 'En caché';

  @override
  String get agentTokenUsageCacheHitRate => 'Aciertos de caché';

  @override
  String get agentTokenUsageEmpty =>
      'Aún no se ha registrado el uso de tokens.';

  @override
  String agentTokenUsageErrorLoading(String error) {
    return 'Error al cargar el uso de tokens: $error';
  }

  @override
  String get agentTokenUsageHeading => 'Uso de tokens';

  @override
  String get agentTokenUsageInputTokens => 'Entrada';

  @override
  String get agentTokenUsageModel => 'Modelo';

  @override
  String get agentTokenUsageOutputTokens => 'Salida';

  @override
  String get agentTokenUsageThoughtsTokens => 'Pensamientos';

  @override
  String get agentTokenUsageTotalTokens => 'Total';

  @override
  String get agentTokenUsageWakeCount => 'Activaciones';

  @override
  String get agentUpdateIntervalDaily => 'Una vez al día';

  @override
  String get agentUpdateIntervalDecrease => 'Actualizar más a menudo';

  @override
  String get agentUpdateIntervalHelp =>
      'Un cambio en el proyecto marca su resumen como desactualizado; uno de tus dispositivos lo renueva en el siguiente turno de actualización. Actualizar ahora lo renueva al momento.';

  @override
  String get agentUpdateIntervalHint =>
      'Los resúmenes desactualizados se renuevan como mucho con esta frecuencia';

  @override
  String agentUpdateIntervalHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Cada $hours horas',
      one: 'Cada hora',
    );
    return '$_temp0';
  }

  @override
  String get agentUpdateIntervalIncrease => 'Actualizar con menos frecuencia';

  @override
  String get agentUpdateIntervalLabel => 'Frecuencia de actualización';

  @override
  String get agentWakeBudgetDecrease => 'Bajar el límite diario';

  @override
  String get agentWakeBudgetExhausted =>
      'Límite alcanzado: las actualizaciones automáticas se reanudan mañana';

  @override
  String get agentWakeBudgetHelp =>
      'Las actualizaciones automáticas se detienen al alcanzar el límite. Actualizar ahora sigue funcionando, hasta el doble del límite.';

  @override
  String get agentWakeBudgetIncrease => 'Subir el límite diario';

  @override
  String get agentWakeBudgetLabel => 'Límite diario de activaciones';

  @override
  String agentWakeBudgetUsage(int used, int max) {
    return '$used de $max usadas hoy';
  }

  @override
  String agentWakeBudgetValue(int count) {
    return '$count al día';
  }

  @override
  String agentWakeCadenceFollowCategory(String cadence) {
    return 'Categoría: $cadence';
  }

  @override
  String agentWakeCadenceFollowDefault(String cadence) {
    return 'Predeterminado: $cadence';
  }

  @override
  String get agentWakeCadenceHourly => 'Como mucho cada hora';

  @override
  String get agentWakeCadenceLabel => 'Frecuencia de actualización';

  @override
  String get agentWakeCadenceLive => '2 minutos tras un cambio';

  @override
  String get agentWakeCadenceRecordingsOnly => 'Solo después de grabaciones';

  @override
  String get aggregationDailyAvg => 'Promedio diario';

  @override
  String get aggregationDailyMax => 'Máximo diario';

  @override
  String get aggregationDailySum => 'Suma diaria';

  @override
  String get aggregationHourlySum => 'Suma por hora';

  @override
  String get aggregationNone => 'Valores sin procesar';

  @override
  String get aiAssistantTitle => 'Generar…';

  @override
  String get aiAttributionAgent => 'Agente';

  @override
  String get aiAttributionArtifactOutput => 'Resultado';

  @override
  String get aiAttributionCompletedAt => 'Completado el';

  @override
  String get aiAttributionCost => 'Coste';

  @override
  String get aiAttributionCostUnknown => 'Coste desconocido';

  @override
  String get aiAttributionCreator => 'Creador';

  @override
  String get aiAttributionDiagnostics => 'Diagnóstico';

  @override
  String get aiAttributionDuration => 'Duración';

  @override
  String get aiAttributionInteractions => 'Interacciones';

  @override
  String get aiAttributionLoading => 'Cargando atribución de IA…';

  @override
  String get aiAttributionNoInteractionDetails =>
      'No hay detalles de interacción disponibles.';

  @override
  String get aiAttributionNotRecorded => 'Procedencia no registrada';

  @override
  String get aiAttributionOpenTask => 'Abrir tarea';

  @override
  String get aiAttributionProfile => 'Perfil';

  @override
  String get aiAttributionRequestEvidence => 'Evidencia de solicitud';

  @override
  String get aiAttributionResponseEvidence => 'Evidencia de respuesta';

  @override
  String aiAttributionSecondary(String model, String time, int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount llamadas',
      one: '1 llamada',
      zero: 'sin llamadas',
    );
    return '$model · $time · $_temp0';
  }

  @override
  String get aiAttributionSkill => 'Habilidad';

  @override
  String get aiAttributionSource => 'Origen';

  @override
  String get aiAttributionStartedAt => 'Iniciado el';

  @override
  String get aiAttributionStatus => 'Estado';

  @override
  String get aiAttributionStatusCancelled => 'Cancelado';

  @override
  String get aiAttributionStatusFailed => 'Fallido';

  @override
  String get aiAttributionStatusPartial => 'Parcial';

  @override
  String get aiAttributionStatusSucceeded => 'Completado';

  @override
  String aiAttributionSummary(String actor, String trigger, String status) {
    return '$actor · $trigger · $status';
  }

  @override
  String get aiAttributionTask => 'Tarea';

  @override
  String get aiAttributionTitle => 'Atribución de IA';

  @override
  String aiAttributionTokenBreakdown(
    String input,
    String output,
    String cached,
    String reasoning,
  ) {
    return 'Entrada: $input · Salida: $output · En caché: $cached · Razonamiento: $reasoning';
  }

  @override
  String get aiAttributionTokens => 'Tokens';

  @override
  String get aiAttributionTokenUsageUnknown => 'Uso de tokens desconocido';

  @override
  String get aiAttributionTrigger => 'Activador';

  @override
  String get aiAttributionTriggerAgent => 'Agente';

  @override
  String get aiAttributionTriggerAutomatic => 'Automático';

  @override
  String get aiAttributionTriggerImported => 'Importado';

  @override
  String get aiAttributionTriggerManual => 'Manual';

  @override
  String get aiAttributionTriggerScheduled => 'Programado';

  @override
  String get aiAttributionTriggerSynced => 'Desde sincronización';

  @override
  String get aiAttributionUnavailable =>
      'La atribución de IA no está disponible.';

  @override
  String get aiAttributionUnknownCreator => 'Creador desconocido';

  @override
  String get aiAttributionUnknownModel => 'Modelo desconocido';

  @override
  String get aiAttributionYou => 'Tú';

  @override
  String get aiCapabilityChipImageGeneration => 'Generación de imágenes';

  @override
  String get aiCapabilityChipImageRecognition => 'Reconocimiento de imágenes';

  @override
  String get aiCapabilityChipThinking => 'Razonamiento';

  @override
  String get aiCapabilityChipTranscription => 'Transcripción';

  @override
  String get aiCardCompanionOpenFullScreen =>
      'Ver tu acompañante en pantalla completa';

  @override
  String get aiCardCompanionStageNextOutfit => 'Cambiar de ropa';

  @override
  String get aiCardCompanionStageTitle => 'Acompañante en pantalla completa';

  @override
  String aiCardHistoryToggle(int count) {
    return 'Historial · $count';
  }

  @override
  String get aiCardMenuActionDelete => 'Eliminar';

  @override
  String get aiCardMenuActionDuplicate => 'Duplicar';

  @override
  String get aiCardMenuActionEdit => 'Editar';

  @override
  String get aiCardMenuActionReset => 'Restablecer';

  @override
  String get aiCardMenuTooltip => 'Más acciones';

  @override
  String get aiCardProposalConfirmed => 'Confirmada';

  @override
  String get aiCardProposalDismissed => 'Descartada';

  @override
  String get aiCardProposalKindAdd => 'Añadir';

  @override
  String get aiCardProposalKindDue => 'Vence';

  @override
  String get aiCardProposalKindEstimate => 'Estimación';

  @override
  String get aiCardProposalKindLabel => 'Etiqueta';

  @override
  String get aiCardProposalKindMedia => 'Multimedia';

  @override
  String get aiCardProposalKindNote => 'Nota';

  @override
  String get aiCardProposalKindPriority => 'Prioridad';

  @override
  String get aiCardProposalKindRemove => 'Quitar';

  @override
  String get aiCardProposalKindStatus => 'Estado';

  @override
  String get aiCardProposalKindUpdate => 'Actualizar';

  @override
  String get aiCardReadMore => 'más';

  @override
  String get aiCardShowLess => 'menos';

  @override
  String get aiCardStatusChangesHint =>
      'Confirma cada uno por separado. Una tarea terminada sale de tus listas de tareas abiertas.';

  @override
  String get aiCardStatusChangesTitle => 'Cambios de estado';

  @override
  String get aiCardTitle => 'Resumen de IA';

  @override
  String get aiCardUnmetRequestNoReason =>
      'Mis observaciones explican qué salió mal.';

  @override
  String get aiCardUnmetRequestShowObservations => 'Ver observaciones';

  @override
  String get aiCardUnmetRequestTitle => 'No pude hacer lo que me pediste';

  @override
  String get aiConfigFailedToLoadModelsGeneric =>
      'Error al cargar modelos. Por favor, inténtalo de nuevo.';

  @override
  String get aiConfigNoModelsAvailable =>
      'Aún no has configurado ningún modelo de IA. Añade uno en Ajustes.';

  @override
  String get aiConfigNoSuitableModelsAvailable =>
      'Ningún modelo cumple los requisitos para este prompt. Por favor, configura modelos con las capacidades requeridas.';

  @override
  String get aiConfigSelectProviderModalTitle =>
      'Seleccionar proveedor de inferencia';

  @override
  String get aiConfigSelectProviderTypeModalTitle =>
      'Seleccionar tipo de proveedor';

  @override
  String get aiConfigUseReasoningFieldLabel => 'Usar razonamiento';

  @override
  String aiConsumptionAttributionReference(String id) {
    return 'Atribución $id';
  }

  @override
  String aiConsumptionCallsLine(int count, int measured) {
    return 'Llamadas de IA: $count · impacto medido en $measured';
  }

  @override
  String aiConsumptionCostLine(String cost) {
    return 'Coste: $cost';
  }

  @override
  String get aiConsumptionDurationLessThanMinute => 'Menos de 1 min';

  @override
  String aiConsumptionDurationLine(String duration) {
    return 'Tiempo de cálculo: $duration';
  }

  @override
  String aiConsumptionImpactLine(String energy, String carbon, String water) {
    return 'Impacto: $energy · $carbon CO₂e · $water de agua';
  }

  @override
  String aiConsumptionLedgerCap(int limit) {
    return 'Mostrando las $limit llamadas más recientes de este período';
  }

  @override
  String get aiConsumptionLedgerTitle => 'Llamadas recientes';

  @override
  String get aiConsumptionMetricsNotReported => 'No informado';

  @override
  String aiConsumptionTokensLabel(String tokens) {
    return '$tokens tokens';
  }

  @override
  String aiConsumptionTokensLine(String input, String output) {
    return 'Tokens: $input entrada · $output salida';
  }

  @override
  String get aiConsumptionTypeAgentTurn => 'Turno de agente';

  @override
  String get aiConsumptionTypeAudioSummary => 'Resumen';

  @override
  String get aiConsumptionTypeAudioTranscription => 'Transcripción';

  @override
  String get aiConsumptionTypeEmbeddingIndexing => 'Indexación de embeddings';

  @override
  String get aiConsumptionTypeImageAnalysis => 'Análisis de imagen';

  @override
  String get aiConsumptionTypeImageGeneration => 'Generación de imagen';

  @override
  String get aiConsumptionTypePromptGeneration => 'Generación de prompt';

  @override
  String get aiConsumptionTypeTextGeneration => 'Generación de texto';

  @override
  String aiConsumptionWorkGroup(int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount llamadas',
      one: '1 llamada',
    );
    return 'Trabajo de IA · $_temp0';
  }

  @override
  String aiDeleteToastCascadeDescription(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'También se eliminaron $count modelos: $names',
      one: 'También se eliminó 1 modelo: $names',
    );
    return '$_temp0';
  }

  @override
  String aiDeleteToastErrorTitle(String name) {
    return 'No se pudo eliminar $name';
  }

  @override
  String get aiDeleteToastModelTitle => 'Modelo eliminado';

  @override
  String get aiDeleteToastProfileTitle => 'Perfil eliminado';

  @override
  String get aiDeleteToastPromptTitle => 'Prompt eliminado';

  @override
  String get aiDeleteToastProviderTitle => 'Proveedor eliminado';

  @override
  String get aiDeleteToastSkillTitle => 'Habilidad eliminada';

  @override
  String get aiDeleteToastUndoAction => 'Deshacer';

  @override
  String get aiFormCancel => 'Cancelar';

  @override
  String get aiFormFixErrors =>
      'Por favor, corrige los errores antes de guardar';

  @override
  String get aiFormNoChanges => 'No hay cambios sin guardar';

  @override
  String get aiImageAnalysisPickerDefaultBadge => 'Predeterminado';

  @override
  String get aiImageAnalysisPickerTitle =>
      'Elige un modelo de análisis de imágenes';

  @override
  String get aiImageGenerationPickerTitle =>
      'Elige un modelo de generación de imágenes';

  @override
  String get aiImpactBreakdownBoth => 'Ambos';

  @override
  String get aiImpactBreakdownCategory => 'Por categoría';

  @override
  String get aiImpactBreakdownModel => 'Por modelo';

  @override
  String get aiImpactCategoryTitle => 'Desglose por categoría';

  @override
  String get aiImpactChartHint =>
      'Toca una barra para ver llamadas · una serie para aislarla';

  @override
  String get aiImpactChartShareCaption => 'Composición a lo largo del tiempo';

  @override
  String get aiImpactChartShareSegment => 'Proporción';

  @override
  String aiImpactChartTitle(String metric) {
    return '$metric por categoría';
  }

  @override
  String aiImpactChartTitleModel(String metric) {
    return '$metric por modelo';
  }

  @override
  String get aiImpactCoverageNote =>
      'La energía, el CO₂e y el coste se miden solo para modelos en la nube.';

  @override
  String get aiImpactEmptyBody =>
      'Las llamadas de IA de tus tareas y agentes aparecerán aquí.';

  @override
  String get aiImpactEmptyTitle => 'Sin uso de IA en este periodo';

  @override
  String get aiImpactKpiCarbon => 'CO₂E';

  @override
  String get aiImpactKpiCost => 'COSTE';

  @override
  String aiImpactKpiDeltaBaseline(String period) {
    return 'frente a $period';
  }

  @override
  String get aiImpactKpiEnergy => 'ENERGÍA';

  @override
  String get aiImpactKpiRequests => 'SOLICITUDES';

  @override
  String get aiImpactKpiTokens => 'TOKENS';

  @override
  String get aiImpactLedgerClearFilter => 'Mostrar todo';

  @override
  String get aiImpactLoadError =>
      'No se pudieron cargar los datos de impacto de IA';

  @override
  String get aiImpactLocationColumn => 'UBICACIÓN';

  @override
  String get aiImpactLocationTitle => 'Impacto por ubicación';

  @override
  String get aiImpactLocationUnknown => 'Desconocido';

  @override
  String get aiImpactMetricCarbon => 'CO₂e';

  @override
  String get aiImpactMetricCost => 'Coste';

  @override
  String get aiImpactMetricEnergy => 'Energía';

  @override
  String get aiImpactMetricRequests => 'Solicitudes';

  @override
  String get aiImpactMetricTokens => 'Tokens';

  @override
  String aiImpactModelCallsLabel(String count) {
    return '$count llamadas';
  }

  @override
  String get aiImpactModelColumn => 'MODELO';

  @override
  String get aiImpactModelCostHeavy => 'coste alto';

  @override
  String get aiImpactModelCoverageNote =>
      'Los modelos locales se excluyen de este gráfico.';

  @override
  String get aiImpactModelOther => 'Otros modelos';

  @override
  String aiImpactModelRatePerMillion(String cost) {
    return '$cost/1M tok';
  }

  @override
  String get aiImpactModelTitle => 'Desglose por modelo';

  @override
  String get aiImpactModelUnknown => 'Modelo desconocido';

  @override
  String get aiImpactRenewableColumn => 'RENOVABLE';

  @override
  String get aiImpactTitle => 'Impacto de IA';

  @override
  String get aiInferenceErrorAuthenticationTitle => 'Autenticación fallida';

  @override
  String get aiInferenceErrorConnectionFailedTitle => 'Conexión fallida';

  @override
  String get aiInferenceErrorInvalidRequestTitle => 'Solicitud no válida';

  @override
  String get aiInferenceErrorOutOfCreditSuggestion =>
      'Recarga saldo en tu cuenta de este proveedor o elige en Ajustes un modelo de otro proveedor.';

  @override
  String get aiInferenceErrorOutOfCreditTitle => 'Sin saldo';

  @override
  String get aiInferenceErrorRateLimitTitle => 'Límite de solicitudes excedido';

  @override
  String get aiInferenceErrorRetryButton => 'Reintentar';

  @override
  String get aiInferenceErrorServerTitle => 'Error del servidor';

  @override
  String get aiInferenceErrorSuggestionsTitle => 'Sugerencias:';

  @override
  String get aiInferenceErrorTimeoutTitle => 'Tiempo de espera agotado';

  @override
  String get aiInferenceErrorUnknownTitle => 'Error';

  @override
  String get aiInternalsTitle => 'Detalles del agente';

  @override
  String get aiModelCardDeleteTooltip => 'Eliminar modelo';

  @override
  String get aiModelPickerByProviderLabel => 'Elige un proveedor';

  @override
  String get aiModelPickerCurrentDefaultLabel => 'Predeterminado actual';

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
      other: '$provider tiene $count modelos nuevos',
      one: '$provider tiene un modelo nuevo',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerMoreModels(int count, String models) {
    return '$models y $count más';
  }

  @override
  String aiModelWatchBannerSemanticLabel(String providerName) {
    return 'Banner de modelos nuevos de $providerName';
  }

  @override
  String get aiModelWatchMarkSeenButton => 'Marcar como vistos';

  @override
  String get aiModelWatchNewBadge => 'Nuevo';

  @override
  String aiModelWatchNewModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos nuevos',
      one: '1 modelo nuevo',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchToggleSubtitle =>
      'Lotti revisa cada pocas horas la lista de modelos de este proveedor y te avisa cuando aparece un modelo que antes no estaba.';

  @override
  String get aiModelWatchToggleTitle => 'Avísame de modelos nuevos';

  @override
  String get aiOllamaInstallButton => 'Instalar';

  @override
  String get aiOllamaInstallCommandHint =>
      'Para instalarlo, ejecuta este comando en tu terminal:';

  @override
  String get aiOllamaInstallDiskFull =>
      'El disco está lleno. Libera espacio y vuelve a intentarlo.';

  @override
  String aiOllamaInstallFailed(String error) {
    return 'La instalación falló: $error';
  }

  @override
  String get aiOllamaInstallGeneric =>
      'Algo salió mal. Comprueba tu instalación de Ollama y vuelve a intentarlo.';

  @override
  String get aiOllamaInstalling => 'Instalando modelo…';

  @override
  String get aiOllamaInstallModelNotFound =>
      'El modelo no se encontró en la biblioteca de Ollama.';

  @override
  String get aiOllamaInstallQuestion => '¿Instalarlo ahora desde Lotti?';

  @override
  String get aiOllamaInstallServerUnreachable =>
      'No se puede acceder al servidor de Ollama. ¿Está en marcha?';

  @override
  String aiOllamaInstallStartFailed(int status) {
    return 'Ollama no pudo iniciar la descarga (HTTP $status).';
  }

  @override
  String get aiOllamaInstallTimedOut =>
      'La descarga tardó demasiado. Comprueba tu conexión y vuelve a intentarlo.';

  @override
  String aiOllamaModelInstalledSuccessfully(String modelName) {
    return '¡Modelo \"$modelName\" instalado correctamente!';
  }

  @override
  String aiOllamaModelNotInstalledMessage(String model) {
    return 'El modelo \"$model\" no está instalado.';
  }

  @override
  String get aiOllamaModelNotInstalledTitle => 'Modelo no instalado';

  @override
  String get aiOllamaProviderMissing =>
      'No hay ningún proveedor de Ollama configurado. Añade uno en los ajustes.';

  @override
  String get aiPickProviderBadgeDesktopOnly => 'SOLO ESCRITORIO';

  @override
  String get aiPickProviderBadgeNew => 'NUEVO';

  @override
  String get aiPickProviderBadgeRecommended => 'RECOMENDADO';

  @override
  String get aiPickProviderContinueButton => 'Continuar';

  @override
  String get aiPickProviderDontShowAgainButton => 'No volver a mostrar';

  @override
  String get aiPickProviderFooterHint =>
      'Puedes añadir más proveedores luego en Ajustes → IA. Tu clave API se guarda localmente.';

  @override
  String get aiPickProviderModalTitle => 'Configura las funciones de IA';

  @override
  String get aiPickProviderSubtitle =>
      'Elige un proveedor para empezar. Configuraremos los modelos y un perfil inicial automáticamente.';

  @override
  String get aiProfileCardInUseBadge => 'En uso';

  @override
  String get aiProfileModelPickerSearchHint => 'Buscar modelos…';

  @override
  String get aiProfileSlotModelMissing => 'no encontrado';

  @override
  String get aiProviderAlibabaName => 'Alibaba Cloud (Qwen)';

  @override
  String get aiProviderAnthropicName => 'Anthropic Claude';

  @override
  String get aiProviderCardDraftBadge => 'BORRADOR';

  @override
  String get aiProviderCardFixButton => 'Solucionar';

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
      other: '$count modelos · usados por última vez $lastUsed',
      one: '1 modelo · usado por última vez $lastUsed',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardOllamaHint =>
      'Asegúrate de que Ollama esté en ejecución';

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
  String get aiProviderCardStatusInvalidKey => 'Clave no válida';

  @override
  String get aiProviderCardStatusOffline =>
      'Desconectado · Asegúrate de que Ollama esté en ejecución';

  @override
  String get aiProviderCardStatusOfflineShort => 'Desconectado';

  @override
  String get aiProviderConnectBackToProviders => 'Volver a proveedores';

  @override
  String get aiProviderConnectBreadcrumbAdd => 'Añadir proveedor';

  @override
  String get aiProviderConnectFieldBaseUrlHint =>
      'Déjalo en blanco para usar el endpoint oficial';

  @override
  String get aiProviderConnectFieldBaseUrlLabelOptional =>
      'URL base (opcional)';

  @override
  String get aiProviderConnectFieldBaseUrlPlaceholder =>
      'https://api.example.com';

  @override
  String get aiProviderConnectFieldDisplayNameHint =>
      'Se mostrará en tu lista de proveedores';

  @override
  String get aiProviderConnectionCheckingLabel =>
      'Comprobando la clave, listando los modelos disponibles…';

  @override
  String aiProviderConnectionFailedBadResponseDetail(String type) {
    return 'Forma de respuesta inesperada: $type';
  }

  @override
  String aiProviderConnectionFailedHttpDetail(int status, String message) {
    return 'HTTP $status · $message';
  }

  @override
  String get aiProviderConnectionFailedInvalidBaseUrlDetail =>
      'La URL base debe incluir un esquema http(s) y un host (p. ej. https://api.example.com)';

  @override
  String aiProviderConnectionFailedNetworkDetail(String message) {
    return '$message';
  }

  @override
  String get aiProviderConnectionFailedTimeoutDetail =>
      'Se agotó el tiempo de espera';

  @override
  String aiProviderConnectionFailedTitle(String providerName) {
    return 'No se pudo conectar con $providerName. Revisa la clave o tu red.';
  }

  @override
  String get aiProviderConnectionRetestButton => 'Volver a probar';

  @override
  String get aiProviderConnectionRetryButton => 'Reintentar';

  @override
  String aiProviderConnectionVerifiedSubtitle(int count, int ms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelos disponibles en tu cuenta · respondió en $ms ms',
      one: '1 modelo disponible en tu cuenta · respondió en $ms ms',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderConnectionVerifiedTitle => 'Conexión verificada';

  @override
  String aiProviderConnectKeyHelperLink(String url) {
    return 'Consigue una clave en $url';
  }

  @override
  String get aiProviderConnectKeyHiddenLabel => 'Oculta';

  @override
  String get aiProviderConnectKeyPrivacyHint =>
      'Tu clave API nunca sale de tu dispositivo.';

  @override
  String aiProviderConnectPageTitle(String providerName) {
    return 'Conectar $providerName';
  }

  @override
  String get aiProviderConnectSaveAndContinue => 'Guardar y continuar';

  @override
  String get aiProviderConnectSaveAsDraft => 'Guardar como borrador';

  @override
  String get aiProviderConnectSavedAsDraftToast => 'Guardado como borrador';

  @override
  String get aiProviderConnectStepChoose => 'Elegir proveedor';

  @override
  String get aiProviderConnectStepConnect => 'Conectar';

  @override
  String get aiProviderConnectStepReview => 'Revisar';

  @override
  String get aiProviderDetailAddModelButton => 'Añadir modelo';

  @override
  String get aiProviderDetailApiKeyLabel => 'Clave API';

  @override
  String get aiProviderDetailBackTooltip => 'Atrás';

  @override
  String get aiProviderDetailBaseUrlLabel => 'URL base';

  @override
  String get aiProviderDetailConnectionTitle => 'Conexión';

  @override
  String get aiProviderDetailDangerZoneTitle => 'Zona de peligro';

  @override
  String get aiProviderDetailDisplayNameLabel => 'Nombre visible';

  @override
  String get aiProviderDetailEditButton => 'Editar';

  @override
  String get aiProviderDetailEditTooltip => 'Editar proveedor';

  @override
  String get aiProviderDetailLoadError =>
      'No se pudo cargar este proveedor. Inténtalo de nuevo desde los ajustes de IA.';

  @override
  String get aiProviderDetailMissingMessage =>
      'Este proveedor ya no está disponible.';

  @override
  String aiProviderDetailModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modelos · $count',
      one: 'Modelos · 1',
      zero: 'Modelos',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderDetailNoModelsMessage =>
      'Aún no hay modelos. Añade uno para empezar a usar este proveedor.';

  @override
  String get aiProviderDetailPageTitle => 'Detalles del proveedor';

  @override
  String get aiProviderDetailProfilesUsingTitle =>
      'Perfiles que usan este proveedor';

  @override
  String get aiProviderDetailRemoveButton => 'Eliminar proveedor';

  @override
  String get aiProviderDetailRemoveDescription =>
      'Elimina el proveedor y todos los modelos que dependen de él. No se puede deshacer.';

  @override
  String get aiProviderDetailRemoveTitle => 'Eliminar este proveedor';

  @override
  String get aiProviderDetailValueUnset => 'Sin definir';

  @override
  String get aiProviderElevenLabsName => 'ElevenLabs';

  @override
  String get aiProviderGeminiName => 'Google Gemini';

  @override
  String get aiProviderGenericOpenAiName => 'Compatible con OpenAI';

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
  String get aiProviderSherpaName => 'sherpa-onnx (en el dispositivo)';

  @override
  String get aiProviderTaglineAlibaba =>
      'Modelos Qwen · multimodal · contexto largo';

  @override
  String get aiProviderTaglineAnthropic => 'Familia Claude · contexto largo';

  @override
  String get aiProviderTaglineElevenLabs =>
      'Voces naturales para leer en voz alta';

  @override
  String get aiProviderTaglineGemini => 'Multimodal · transcripción de audio';

  @override
  String get aiProviderTaglineMelious =>
      'Alojado en la UE · catálogo dinámico · enrutamiento ecológico';

  @override
  String get aiProviderTaglineOllama =>
      'Se ejecuta en local · sin llamadas a la nube';

  @override
  String get aiProviderTaglineOmlx =>
      'Inferencia MLX local · compatible con OpenAI';

  @override
  String get aiProviderTaglineOpenAi => 'Familia GPT · visión + razonamiento';

  @override
  String get aiProviderTinyAsrName => 'TinyASR (en el dispositivo)';

  @override
  String get aiProviderUnknownName => 'Proveedor de IA';

  @override
  String get aiProviderVoxtralName => 'Voxtral (local)';

  @override
  String get aiProviderWhisperName => 'Whisper (local)';

  @override
  String get aiResponseDeleteCancel => 'Cancelar';

  @override
  String get aiResponseDeleteConfirm => 'Eliminar';

  @override
  String get aiResponseDeleteError =>
      'Error al eliminar la respuesta de IA. Inténtalo de nuevo.';

  @override
  String get aiResponseDeleteTitle => 'Eliminar respuesta de IA';

  @override
  String get aiResponseDeleteWarning =>
      '¿Seguro que quieres eliminar esta respuesta de IA? Esta acción no se puede deshacer.';

  @override
  String get aiResponseShowLess => 'Mostrar menos';

  @override
  String get aiResponseShowMore => 'Mostrar más';

  @override
  String get aiRunningActivityOpenProgress => 'Mostrar el progreso de la IA';

  @override
  String get aiRunningAnalyzingImage => 'Analizando imagen';

  @override
  String get aiRunningGeneratingImage => 'Generando imagen';

  @override
  String get aiRunningSummarizingRecording => 'Resumiendo grabación';

  @override
  String get aiRunningTranscribingAudio => 'Transcribiendo audio';

  @override
  String get aiRunningWorking => 'La IA está trabajando';

  @override
  String get aiRunningWritingPrompt => 'Escribiendo un prompt';

  @override
  String get aiSettingsAddedLabel => 'Añadido';

  @override
  String get aiSettingsAddModelButton => 'Añadir modelo';

  @override
  String get aiSettingsAddModelErrorDescription =>
      'Algo salió mal al añadir el modelo. Inténtalo de nuevo.';

  @override
  String get aiSettingsAddModelErrorTitle => 'No se pudo añadir el modelo';

  @override
  String get aiSettingsAddModelTooltip => 'Añadir este modelo a tu proveedor';

  @override
  String get aiSettingsAddProfileButton => 'Añadir perfil';

  @override
  String get aiSettingsAddProviderButton => 'Añadir proveedor';

  @override
  String get aiSettingsAddSkillButton => 'Añadir habilidad de escritura';

  @override
  String get aiSettingsAgentWakeConcurrencyDescription =>
      'Elige cuántos agentes distintos pueden ejecutar inferencias a la vez. Los valores altos aceleran las respuestas, pero usan más capacidad del proveedor y del dispositivo.';

  @override
  String get aiSettingsAgentWakeConcurrencyLabel =>
      'Activaciones simultáneas de agentes';

  @override
  String get aiSettingsClearAllFiltersTooltip => 'Borrar todos los filtros';

  @override
  String get aiSettingsClearFiltersButton => 'Limpiar';

  @override
  String get aiSettingsCounterModels => 'Modelos';

  @override
  String get aiSettingsCounterProfiles => 'Perfiles';

  @override
  String get aiSettingsCounterProviders => 'Proveedores';

  @override
  String get aiSettingsDefaultProfileDescription =>
      'Perfil alternativo para agentes sin un modelo configurado en este dispositivo.';

  @override
  String get aiSettingsDefaultWakeCadenceDescription =>
      'Con qué frecuencia se actualizan por sí solos los asistentes de tareas cuando ni la tarea ni su categoría lo fijan. «Como mucho cada hora» se actualiza igualmente al momento tras una grabación, un temporizador detenido o una tarea marcada como hecha, y en menos de un minuto tras una imagen.';

  @override
  String get aiSettingsEmptyDescription =>
      'Añade uno para habilitar la transcripción, el reconocimiento de imágenes, la generación de imágenes y la búsqueda semántica.';

  @override
  String get aiSettingsEmptyTitle => 'Aún no hay proveedores';

  @override
  String aiSettingsFilterByCapabilityTooltip(String capability) {
    return 'Filtrar por capacidad $capability';
  }

  @override
  String aiSettingsFilterByProviderTooltip(String provider) {
    return 'Filtrar por $provider';
  }

  @override
  String get aiSettingsFilterByReasoningTooltip =>
      'Filtrar por capacidad de razonamiento';

  @override
  String get aiSettingsFtueBannerDescription =>
      'Tarda alrededor de un minuto. Lotti configurará modelos y un perfil inicial para ti.';

  @override
  String get aiSettingsFtueBannerStartButton => 'Iniciar configuración';

  @override
  String get aiSettingsFtueBannerTitle => 'Añade tu primer proveedor de IA';

  @override
  String get aiSettingsModalityAudio => 'Audio';

  @override
  String get aiSettingsModalityText => 'Texto';

  @override
  String get aiSettingsModalityVision => 'Visión';

  @override
  String get aiSettingsNoDefaultProfile => 'Sin perfil predeterminado';

  @override
  String get aiSettingsNoModelsConfigured =>
      'No hay modelos de IA configurados';

  @override
  String get aiSettingsNoProvidersConfigured =>
      'No hay proveedores de IA configurados';

  @override
  String get aiSettingsPageLead =>
      'Configura los proveedores de IA, los modelos que Lotti puede usar y los perfiles de inferencia que deciden qué modelo gestiona cada tarea.';

  @override
  String get aiSettingsPageTitle => 'Ajustes de IA';

  @override
  String get aiSettingsReasoningLabel => 'Razonamiento';

  @override
  String get aiSettingsRemoveModelTooltip =>
      'Quitar este modelo de tu proveedor';

  @override
  String get aiSettingsSearchHint => 'Buscar en los ajustes de IA';

  @override
  String get aiSettingsSearchHintShort => 'Buscar';

  @override
  String get aiSettingsTabModels => 'Modelos';

  @override
  String get aiSettingsTabProfiles => 'Perfiles';

  @override
  String get aiSettingsTabProviders => 'Proveedores';

  @override
  String get aiSettingsTabSkills => 'Habilidades de escritura';

  @override
  String get aiSetupPreviewAcceptButton => 'Aceptar y finalizar';

  @override
  String get aiSetupPreviewAlreadyAddedSectionLabel => 'Ya añadidos';

  @override
  String aiSetupPreviewCategoryFooter(String categoryName) {
    return 'Configura la categoría de prueba $categoryName para probarla.';
  }

  @override
  String aiSetupPreviewConnectedHeader(String providerName) {
    return '$providerName conectado';
  }

  @override
  String get aiSetupPreviewCustomizeButton => 'Personalizar';

  @override
  String get aiSetupPreviewLead =>
      'Revisa lo que Lotti va a añadir. Desmarca lo que no quieras; siempre podrás configurarlo manualmente más tarde.';

  @override
  String get aiSetupPreviewLiveBadge => 'En vivo';

  @override
  String aiSetupPreviewModalTitle(String providerName) {
    return 'Configuración de $providerName';
  }

  @override
  String get aiSetupPreviewModelsSectionLabel => 'Modelos';

  @override
  String get aiSetupPreviewProfileSectionLabel => 'Perfil de inferencia';

  @override
  String get aiSetupPreviewProfileSetActiveBadge => 'Activar';

  @override
  String aiSetupResultBulletCategoryCreated(String categoryName) {
    return 'Categoría de prueba $categoryName configurada';
  }

  @override
  String aiSetupResultBulletCategoryReused(String categoryName) {
    return 'Reutilizando la categoría de prueba existente $categoryName';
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
    return 'Perfil de inferencia $profileName creado';
  }

  @override
  String aiSetupResultErrorsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemas',
      one: '1 problema',
    );
    return '$_temp0 en la configuración';
  }

  @override
  String aiSetupResultHeader(String providerName) {
    return '$providerName está conectado';
  }

  @override
  String aiSetupResultKnownModelsMissing(String providerName) {
    return 'No se pudieron encontrar las configuraciones de modelo requeridas para $providerName';
  }

  @override
  String get aiSetupResultLead =>
      'Lo hemos configurado todo por ti. Las funciones de IA están listas para usar en tu diario.';

  @override
  String aiSetupResultModalTitle(String providerName) {
    return '$providerName listo';
  }

  @override
  String get aiSetupResultStartUsingButton => 'Empezar a usar IA';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Crea modelos, prompts y una categoría de prueba optimizados';

  @override
  String aiSetupWizardDescription(String providerName) {
    return 'Configurar o actualizar modelos, prompts y categoría de prueba para $providerName';
  }

  @override
  String get aiSetupWizardRunButton => 'Ejecutar configuración';

  @override
  String get aiSetupWizardRunLabel => 'Ejecutar asistente de configuración';

  @override
  String get aiSetupWizardRunningButton => 'Ejecutando...';

  @override
  String get aiSetupWizardSafeToRunMultiple =>
      'Se puede ejecutar varias veces - los elementos existentes se conservarán';

  @override
  String get aiSetupWizardTitle => 'Asistente de configuración de IA';

  @override
  String get aiSkillNoProfileConfigured =>
      'No hay ningún perfil de IA configurado para esta entrada, así que no se pudo ejecutar nada.';

  @override
  String get aiSummaryLoadFailed => 'No se pudo cargar el agente de esta tarea';

  @override
  String get aiSummaryPlayTooltip => 'Leer el resumen';

  @override
  String get aiSummaryPreparingTooltip => 'Preparando el audio';

  @override
  String get aiSummaryRetry => 'Reintentar';

  @override
  String get aiSummarySpeakTooltip => 'Leer resumen en voz alta localmente';

  @override
  String get aiSummaryStopTooltip => 'Detener';

  @override
  String get aiSummaryThinkingLabel => 'Pensando…';

  @override
  String get aiSummaryTtsUnavailable =>
      'La lectura en voz alta no está disponible';

  @override
  String get aiTaskSummaryTitle => 'Resumen de tareas de IA';

  @override
  String get aiTranscriptionNoModelConfigured =>
      'Todavía no hay ningún modelo de voz a texto configurado, así que esta grabación no se pudo transcribir. Añade uno en los ajustes de IA y luego toca Reintentar.';

  @override
  String get aiTranscriptionPickerDefaultBadge => 'Predeterminado';

  @override
  String get aiTranscriptionPickerTitle => 'Elige un modelo de transcripción';

  @override
  String get apiKeyAddPageTitle => 'Añadir proveedor';

  @override
  String get apiKeyAuthenticationDescription => 'Asegura tu conexión a la API';

  @override
  String get apiKeyAuthenticationTitle => 'Autenticación';

  @override
  String get apiKeyAvailableModelsDescription =>
      'Añade rápidamente modelos preconfigurados para este proveedor';

  @override
  String get apiKeyAvailableModelsTitle => 'Modelos disponibles';

  @override
  String get apiKeyBaseUrlLabel => 'URL base';

  @override
  String get apiKeyDisplayNameHint => 'Introduce un nombre descriptivo';

  @override
  String get apiKeyDisplayNameLabel => 'Nombre para mostrar';

  @override
  String get apiKeyDynamicModelsDescription =>
      'Busca en el catálogo de modelos en vivo de este proveedor y añade cualquier modelo';

  @override
  String get apiKeyEditGoBackButton => 'Atrás';

  @override
  String get apiKeyEditLoadError =>
      'Error al cargar la configuración de la clave API';

  @override
  String get apiKeyEditLoadErrorRetry =>
      'Inténtalo de nuevo o contacta con soporte';

  @override
  String get apiKeyEditPageTitle => 'Editar proveedor';

  @override
  String get apiKeyHideTooltip => 'Ocultar clave API';

  @override
  String get apiKeyInputHint => 'Introduce tu clave API';

  @override
  String get apiKeyInputLabel => 'Clave API';

  @override
  String apiKeyKnownModelInputLabel(String modalities) {
    return 'Entrada: $modalities';
  }

  @override
  String apiKeyKnownModelOutputLabel(String modalities) {
    return 'Salida: $modalities';
  }

  @override
  String get apiKeyProviderConfigDescription =>
      'Configura los ajustes de tu proveedor de inferencia de IA';

  @override
  String get apiKeyProviderConfigTitle => 'Configuración del proveedor';

  @override
  String get apiKeyProviderTypeHint => 'Selecciona un tipo de proveedor';

  @override
  String get apiKeyProviderTypeLabel => 'Tipo de proveedor';

  @override
  String get apiKeyShowTooltip => 'Mostrar clave API';

  @override
  String get appClosingMessage => 'Guardando todo. Espera un momento.';

  @override
  String get appClosingTitle => 'Cerrando Lotti…';

  @override
  String get audioPlayerPause => 'Pausar audio';

  @override
  String get audioPlayerPlay => 'Reproducir audio';

  @override
  String audioPlayerPosition(String current, String total) {
    return '$current de $total';
  }

  @override
  String get audioPlayerSeekHint =>
      'Desliza hacia arriba o abajo para avanzar o retroceder; toca o arrastra para desplazarte.';

  @override
  String audioPlayerSpeed(String speed) {
    return 'Velocidad de reproducción, $speed';
  }

  @override
  String get audioPlayerTimeline => 'Línea de tiempo de audio';

  @override
  String get audioPlayerWaveform => 'Forma de onda de audio';

  @override
  String get audioRecordingDiscardDialogBody =>
      'Esta grabación se eliminará. No se creará ninguna entrada de audio, transcripción ni resumen de tarea.';

  @override
  String get audioRecordingDiscardDialogCancel => 'Seguir grabando';

  @override
  String get audioRecordingDiscardDialogConfirm => 'Descartar';

  @override
  String get audioRecordingDiscardDialogTitle => '¿Descartar grabación?';

  @override
  String get audioRecordingLive => 'Grabación en curso';

  @override
  String get audioRecordingPause => 'Pausar';

  @override
  String get audioRecordingResume => 'Reanudar';

  @override
  String get audioRecordings => 'Grabaciones de audio';

  @override
  String get audioRecordingStop => 'Parar';

  @override
  String get avatarCropHint => 'Arrastra para mover · pellizca para ampliar';

  @override
  String get avatarCropPreviewLabel => 'Así se verá en la lista';

  @override
  String get avatarCropTitle => 'Elige la cara';

  @override
  String get avatarCropUse => 'Usar la foto';

  @override
  String backfillAdvancedRecoveryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acciones',
      one: '1 acción',
    );
    return '$_temp0';
  }

  @override
  String get backfillAdvancedRecoveryTitle => 'Recuperación avanzada';

  @override
  String get backfillAskPeersConfirmAccept => 'Preguntar a pares';

  @override
  String backfillAskPeersConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Esto vuelve a poner las $count entradas irresolubles del registro de secuencia como faltantes para que el barrido normal de relleno pregunte de nuevo a los pares. Los pares que aún tienen los datos responderán; las entradas realmente irrecuperables se retirarán de nuevo tras la ventana de amnistía de 7 días.',
      one: 'Esto vuelve a poner 1 entrada irresoluble del registro de secuencia como faltante para que el barrido normal de relleno pregunte de nuevo a los pares. Los pares que aún tienen los datos responderán; las entradas realmente irrecuperables se retirarán de nuevo tras la ventana de amnistía de 7 días.',
    );
    return '$_temp0';
  }

  @override
  String get backfillAskPeersConfirmTitle =>
      '¿Preguntar de nuevo a los pares por entradas irresolubles?';

  @override
  String get backfillAskPeersDescription =>
      'Vuelve cada entrada irresoluble del registro de secuencia a faltante y deja que el barrido normal de relleno pregunte a los pares.';

  @override
  String get backfillAskPeersProcessing => 'Reabriendo…';

  @override
  String get backfillAskPeersTitle => 'Preguntar a pares por irresolubles';

  @override
  String backfillAskPeersTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Preguntar a pares por $count entradas',
      one: 'Preguntar a pares por 1 entrada',
    );
    return '$_temp0';
  }

  @override
  String get backfillCatchUpDescription =>
      'Solicita ahora a los pares las entradas faltantes recientes.';

  @override
  String get backfillClocksDescription =>
      'Añade un reloj vectorial a las definiciones de ajustes (categorías, etiquetas, hábitos, paneles, valores medibles y términos del diccionario), a los enlaces entre entradas, las entidades de agentes y los enlaces de agentes guardados sin uno, para que tus otros dispositivos puedan ordenarlos y recibirlos. Basta con ejecutarlo en un dispositivo.';

  @override
  String get backfillClocksFailed =>
      'No se pudieron reparar los relojes vectoriales';

  @override
  String get backfillClocksTitle => 'Relojes vectoriales';

  @override
  String get backfillClocksTrigger => 'Reparar relojes vectoriales';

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
      'Solicitar todas las entradas faltantes sin importar su antigüedad. Úsalo para recuperar brechas de sincronización antiguas.';

  @override
  String get backfillManualProcessing => 'Procesando...';

  @override
  String get backfillManualTitle => 'Relleno manual';

  @override
  String get backfillManualTrigger => 'Solicitar entradas faltantes';

  @override
  String get backfillRecordsAgentEntities => 'Entidades de agentes';

  @override
  String get backfillRecordsAgentLinks => 'Enlaces de agentes';

  @override
  String get backfillRecordsAiConfigs => 'Ajustes de IA';

  @override
  String get backfillRecordsConsumptionEvents => 'Eventos de uso de IA';

  @override
  String get backfillRecordsDefinitions => 'Definiciones de ajustes';

  @override
  String get backfillRecordsEmbeddingVectors => 'Incrustaciones';

  @override
  String get backfillRecordsEmbeddingVectorsHeld => 'Incrustaciones en espera';

  @override
  String get backfillRecordsEntryLinks => 'Enlaces entre entradas';

  @override
  String get backfillRecordsHint =>
      'Incluye los eliminados. Los dispositivos sincronizados muestran aquí las mismas cifras; los contadores registrados pueden variar entre ellos.';

  @override
  String get backfillRecordsJournal => 'Entradas del diario';

  @override
  String get backfillRecordsNotifications => 'Notificaciones';

  @override
  String get backfillRecordsTitle => 'Registros en este dispositivo';

  @override
  String get backfillReRequestDescription =>
      'Volver a solicitar entradas que fueron solicitadas pero nunca recibidas. Úsalo cuando las respuestas estén atascadas.';

  @override
  String get backfillReRequestProcessing => 'Volviendo a solicitar...';

  @override
  String get backfillReRequestTitle => 'Volver a solicitar pendientes';

  @override
  String get backfillReRequestTrigger =>
      'Volver a solicitar entradas pendientes';

  @override
  String get backfillResetUnresolvableDescription =>
      'Restablece las entradas marcadas como irresolubles como faltantes para que puedan volver a solicitarse. Úsalo después de la repoblación del registro de secuencia.';

  @override
  String get backfillResetUnresolvableProcessing => 'Restableciendo...';

  @override
  String get backfillResetUnresolvableTitle => 'Restablecer irresolubles';

  @override
  String get backfillResetUnresolvableTrigger =>
      'Restablecer entradas irresolubles';

  @override
  String get backfillRetireStuckConfirmAccept => 'Retirar ahora';

  @override
  String backfillRetireStuckConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Marca $count entradas del registro de secuencia actualmente abiertas (faltantes o solicitadas) como irresolubles. Úsalo para desbloquear la marca de agua cuando hay entradas atascadas desde hace un tiempo sin que haya pasado la ventana de amnistía de 7 días. Las entradas pueden resucitarse si sus datos llegan al disco con un reloj vectorial válido.',
      one: 'Marca 1 entrada del registro de secuencia actualmente abierta (faltante o solicitada) como irresoluble. Úsalo para desbloquear la marca de agua cuando hay entradas atascadas desde hace un tiempo sin que haya pasado la ventana de amnistía de 7 días. Las entradas pueden resucitarse si sus datos llegan al disco con un reloj vectorial válido.',
    );
    return '$_temp0';
  }

  @override
  String get backfillRetireStuckConfirmTitle =>
      '¿Retirar ahora las entradas atascadas?';

  @override
  String get backfillRetireStuckDescription =>
      'Fuerza cada entrada del registro de secuencia faltante o solicitada actualmente abierta a irresoluble. Omite la amnistía de 7 días — úsalo solo para filas atascadas que bloquean la marca de agua.';

  @override
  String get backfillRetireStuckProcessing => 'Retirando…';

  @override
  String get backfillRetireStuckTitle => 'Retirar entradas atascadas';

  @override
  String backfillRetireStuckTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retirar $count entradas atascadas',
      one: 'Retirar 1 entrada atascada',
    );
    return '$_temp0';
  }

  @override
  String get backfillStatsBackfilled => 'Rellenado';

  @override
  String get backfillStatsBurned => 'Anulado';

  @override
  String get backfillStatsByDevice => 'Contadores registrados por dispositivo';

  @override
  String get backfillStatsDeleted => 'Eliminado';

  @override
  String get backfillStatsMissing => 'Faltante';

  @override
  String get backfillStatsNoData =>
      'No hay datos de sincronización disponibles';

  @override
  String get backfillStatsReceived => 'Recibido';

  @override
  String get backfillStatsRefresh => 'Actualizar estadísticas';

  @override
  String get backfillStatsRequested => 'Solicitado';

  @override
  String get backfillStatsSkipped => 'Omitido';

  @override
  String backfillStatsThisDevice(String name) {
    return '$name (este dispositivo)';
  }

  @override
  String get backfillStatsTitle => 'Estadísticas de sincronización';

  @override
  String get backfillStatsTrackedCounters => 'Contadores registrados';

  @override
  String get backfillStatsUnresolvable => 'No resoluble';

  @override
  String get backfillStatusInboundQueue => 'Cola entrante';

  @override
  String get backfillStatusMissing => 'Faltante';

  @override
  String get backfillToggleDescription =>
      'Solicita las entradas faltantes de las últimas 24 horas.';

  @override
  String get backfillToggleTitle => 'Relleno automático';

  @override
  String get basicSettings => 'Ajustes básicos';

  @override
  String get calendarHasPlanLabel => 'Tiene un plan';

  @override
  String get calendarTodayLabel => 'Hoy';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get categoryActiveDescription =>
      'Las categorías inactivas no aparecerán en las listas de selección';

  @override
  String get categoryActiveSwitchDescription =>
      'Seleccionable para nuevas entradas';

  @override
  String get categoryAgentWakeCadenceDescription =>
      'Se aplica a cada tarea de esta categoría que no tenga su propia frecuencia, también a las tareas existentes.';

  @override
  String get categoryAiDefaultsDescription =>
      'Establecer el perfil de IA y la plantilla de agente predeterminados para nuevas tareas en esta categoría';

  @override
  String get categoryAiDefaultsTitle => 'Valores predeterminados de IA';

  @override
  String get categoryAutomaticAgentWakesDescription =>
      'Deja que el asistente de esta categoría se actualice solo cuando cambie una tarea. Se aplica a las tareas nuevas; las existentes conservan su propio ajuste.';

  @override
  String get categoryAutomaticAgentWakesLabel =>
      'Despierta al asistente automáticamente';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Transcribe los audios nuevos, analiza las imágenes nuevas, resume las pull requests y describe los documentos que edites de esta categoría automáticamente';

  @override
  String get categoryAutomaticInferenceLabel => 'Inferencia automática';

  @override
  String get categoryCreationError =>
      'No se pudo crear la categoría. Por favor, inténtalo de nuevo.';

  @override
  String get categoryCrumbMovedOut => 'Sin categoría';

  @override
  String categoryCrumbMovedTo(String category) {
    return 'Ahora en $category';
  }

  @override
  String get categoryDayPlanDescription =>
      'Hacer que esta categoría esté disponible para seleccionarla en tu plan del día';

  @override
  String get categoryDayPlanLabel => 'Plan del día';

  @override
  String get categoryDefaultEventTemplateHint => 'Seleccionar una plantilla…';

  @override
  String get categoryDefaultEventTemplateLabel =>
      'Plantilla de agente de eventos predeterminada';

  @override
  String get categoryDefaultLanguageDescription =>
      'Establecer un idioma predeterminado para las tareas de esta categoría';

  @override
  String get categoryDefaultProfileHint => 'Seleccionar un perfil…';

  @override
  String get categoryDefaultTemplateHint => 'Seleccionar una plantilla…';

  @override
  String get categoryDefaultTemplateLabel =>
      'Plantilla de agente predeterminada';

  @override
  String get categoryDeleteConfirm => 'Sí, eliminar esta categoría';

  @override
  String get categoryDeleteConfirmation =>
      'Esta acción no se puede deshacer. Todas las entradas de esta categoría se conservarán pero dejarán de estar categorizadas.';

  @override
  String get categoryDeleteTitle => '¿Eliminar categoría?';

  @override
  String get categoryFavoriteBadgeLabel => 'Favorita';

  @override
  String get categoryFavoriteDescription =>
      'Marcar esta categoría como favorita';

  @override
  String get categoryIconChooseHint => 'Elegir un icono';

  @override
  String get categoryIconCreateHint => 'Elegir un icono';

  @override
  String get categoryIconEditHint => 'Elegir otro icono';

  @override
  String get categoryIconLabel => 'Icono';

  @override
  String get categoryIconPickerTitle => 'Elegir icono';

  @override
  String get categoryKnowledgeBriefHint =>
      'App Flutter, repositorio en github.com/…, tests con make test, …';

  @override
  String get categoryKnowledgeBriefLabel => 'Conocimiento de la categoría';

  @override
  String get categoryKnowledgeBriefSectionDescription =>
      'Lo que todo prompt de IA para las tareas de esta categoría debería saber: de qué trata, dónde está el código, convenciones, trampas. Se incluye palabra por palabra.';

  @override
  String get categoryKnowledgeBriefSectionTitle =>
      'Conocimiento de la categoría';

  @override
  String get categoryNameRequired => 'El nombre de la categoría es obligatorio';

  @override
  String get categoryNotFound => 'Categoría no encontrada';

  @override
  String get categoryPrivateBadgeLabel => 'Privada';

  @override
  String get categoryPrivateDescription =>
      'Solo visible cuando se muestran las entradas privadas';

  @override
  String get categorySearchPlaceholder => 'Buscar categorías…';

  @override
  String get changeSetCardTitle => 'Cambios propuestos';

  @override
  String get changeSetConfirmAll => 'Confirmar todos';

  @override
  String get changeSetConfirmError => 'No se pudo aplicar el cambio';

  @override
  String get changeSetItemConfirmed => 'Cambio aplicado';

  @override
  String changeSetItemConfirmedWithWarning(String warning) {
    return 'Aplicado con advertencia: $warning';
  }

  @override
  String get changeSetItemRejected => 'Cambio rechazado';

  @override
  String changeSetPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendientes',
      one: '1 pendiente',
    );
    return '$_temp0';
  }

  @override
  String get changeSetSwipeConfirm => 'Confirmar';

  @override
  String get changeSetSwipeReject => 'Rechazar';

  @override
  String get chatInputCancelRealtime => 'Cancelar (Esc)';

  @override
  String get chatInputCancelRecording => 'Cancelar grabación (Esc)';

  @override
  String get chatInputConfigureModel => 'Configurar modelo';

  @override
  String get chatInputFinishRecording => 'Listo: léelo antes de enviarlo';

  @override
  String get chatInputHintDefault =>
      'Pregunta sobre tus tareas y productividad...';

  @override
  String get chatInputHintSelectModel =>
      'Selecciona un modelo para empezar a chatear';

  @override
  String get chatInputKeyboardHint =>
      'Intro envía · Mayús+Intro para una línea nueva';

  @override
  String get chatInputListening => 'Escuchando...';

  @override
  String get chatInputMentionsLabel => 'Sugerencias';

  @override
  String get chatInputNoAudioRecorded =>
      'No se ha grabado audio. Inténtalo de nuevo.';

  @override
  String get chatInputPleaseWait => 'Espera...';

  @override
  String get chatInputProcessing => 'Procesando...';

  @override
  String get chatInputRecordingFailed =>
      'Error de grabación. Inténtalo de nuevo.';

  @override
  String get chatInputRecordingNoAudioModel =>
      'Aún no hay ningún modelo de transcripción configurado. Añade un modelo compatible con audio en los ajustes de IA.';

  @override
  String get chatInputRecordingNoAudioModelKept =>
      'Aún no hay ningún modelo de transcripción configurado. Tu grabación está guardada en el diario. Añade un modelo compatible con audio en los ajustes de IA.';

  @override
  String get chatInputRecordingNoMicPermission =>
      'Lotti no puede usar el micrófono. Activa el acceso al micrófono para Lotti en los ajustes del sistema.';

  @override
  String get chatInputRecordVoice => 'Grabar mensaje de voz';

  @override
  String get chatInputSendTooltip => 'Enviar mensaje';

  @override
  String get chatInputStopRealtime => 'Detener transcripción en vivo';

  @override
  String get chatInputStopTooltip => 'Detener';

  @override
  String get chatInputStopTranscribe => 'Detener y transcribir';

  @override
  String get chatInputTranscriptionFailed =>
      'La transcripción de la grabación falló. Inténtalo de nuevo.';

  @override
  String get chatInputTranscriptionFailedKept =>
      'La transcripción falló. Tu grabación está guardada en el diario, así que no se ha perdido nada.';

  @override
  String get checkInAddNoteHint => 'Añade una nota…';

  @override
  String get checkInAvoidLabel => 'Mejor evitar';

  @override
  String checkInComposerSubtitle(String name, String day) {
    return 'con $name · último contacto $day';
  }

  @override
  String checkInComposerSubtitleNoContact(String name) {
    return 'con $name · aún sin check-in';
  }

  @override
  String checkInComposerWithName(String name) {
    return 'con $name';
  }

  @override
  String checkInContextSummary(String type, String time, String duration) {
    return '$type · $time · $duration';
  }

  @override
  String get checkInDeleteConfirmMessage =>
      '¿Eliminar este registro? Esta acción no se puede deshacer.';

  @override
  String get checkInDictateButton => 'Dictar';

  @override
  String get checkInDiscardDraftAudioKeptMessage =>
      '¿Descartar este check-in? La grabación se queda en el diario.';

  @override
  String get checkInDiscardDraftMessage =>
      '¿Descartar este check-in? No se ha guardado nada.';

  @override
  String get checkInDiscardDraftRecordingMessage =>
      '¿Descartar este check-in y la grabación? La grabación se eliminará.';

  @override
  String get checkInDiscardRecording => 'Descartar';

  @override
  String get checkInDiscardRecordingBody =>
      'El audio se elimina. Tu check-in sigue abierto.';

  @override
  String get checkInDurationChip => 'Duración';

  @override
  String checkInDurationChipSemantics(String duration) {
    return 'Duración: $duration. Cambiar';
  }

  @override
  String get checkInDurationQuickPickHint =>
      'Toca una duración para guardarla o gira la rueda.';

  @override
  String checkInDurationSemanticsLabel(String label) {
    return 'Poner la duración en $label';
  }

  @override
  String get checkInEditTitle => 'Editar registro';

  @override
  String get checkInErrorCreateFailed =>
      'No se pudo guardar el registro. Inténtalo de nuevo.';

  @override
  String get checkInErrorDeleteFailed =>
      'No se pudo eliminar el registro. Inténtalo de nuevo.';

  @override
  String get checkInInteractionCall => 'Llamada';

  @override
  String get checkInInteractionInPerson => 'En persona';

  @override
  String get checkInInteractionLabel => '¿Cómo hablasteis?';

  @override
  String get checkInInteractionMessage => 'Mensaje';

  @override
  String get checkInInteractionOther => 'Otro';

  @override
  String get checkInInteractionVideoCall => 'Videollamada';

  @override
  String get checkInMicrophoneDeniedBody =>
      'Actívalo para Lotti en los ajustes del sistema y luego toca Dictar. No se grabó nada.';

  @override
  String get checkInMicrophoneDeniedCalloutTitle =>
      'Permite el acceso al micrófono';

  @override
  String get checkInMoreCaptionFeeling => 'Sensación';

  @override
  String get checkInNarrativeHint => '¿De qué hablasteis? Con una línea basta.';

  @override
  String get checkInNoDuration => 'Sin duración';

  @override
  String get checkInOpenSettingsButton => 'Abrir ajustes';

  @override
  String get checkInPayAttentionLabel => 'La próxima vez, presta atención a';

  @override
  String get checkInPreparingLabel => 'Preparando el audio…';

  @override
  String get checkInRecorderBusyBody =>
      'Detenla primero desde el indicador de grabación y vuelve a intentarlo. No se grabó nada nuevo.';

  @override
  String get checkInRecorderBusyTitle => 'Ya hay una grabación en curso';

  @override
  String get checkInRecordingFailedBody =>
      'No se pudo iniciar el micrófono. Inténtalo de nuevo o escribe el check-in. No se grabó nada.';

  @override
  String get checkInRecordingFailedTitle => 'La grabación no se inició';

  @override
  String get checkInRecordingNotSavedBody =>
      'No se pudo guardar la grabación. Inténtalo de nuevo o escribe el check-in.';

  @override
  String get checkInRecordingNotSavedTitle => 'No se pudo guardar la grabación';

  @override
  String get checkInRemoveTake => 'Quitar la grabación';

  @override
  String get checkInRowDetails => 'Temas y la próxima vez';

  @override
  String get checkInSaveBlockedEmpty => 'Añade unas palabras para guardar';

  @override
  String get checkInSaveButton => 'Guardar check-in';

  @override
  String get checkInSaveShortButton => 'Guardar';

  @override
  String checkInSaveShortcutHint(String shortcut) {
    return '$shortcut para guardar';
  }

  @override
  String get checkInSentimentDelightful => 'Genial';

  @override
  String get checkInSentimentDifficult => 'Difícil';

  @override
  String get checkInSentimentGood => 'Bien';

  @override
  String get checkInSentimentLabel => '¿Cómo te sentiste?';

  @override
  String get checkInSentimentNeutral => 'Neutral';

  @override
  String get checkInSentimentOptional =>
      'Opcional. El agente nunca lo rellena.';

  @override
  String get checkInSentimentStrained => 'Tenso';

  @override
  String get checkInSourceCall =>
      'De la llamada que hiciste desde esta página. Todo se puede editar.';

  @override
  String get checkInSourceDictation =>
      'De lo que dijiste en tu grabación. Todo se puede editar.';

  @override
  String get checkInSourceMessage =>
      'Del mensaje que enviaste desde esta página. Todo se puede editar.';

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
  String get checkInStartedLabel => 'Empezó';

  @override
  String get checkInStatusPaused => 'En pausa';

  @override
  String get checkInStatusRecording => 'Grabando';

  @override
  String get checkInTakeRemoved => 'Grabación quitada';

  @override
  String get checkInTakeWordsFollow =>
      'Ya puedes guardar: las palabras llegarán después.';

  @override
  String checkInTimeChipSemantics(String time) {
    return 'Inicio: $time. Cambiar';
  }

  @override
  String get checkInTopicsHint => 'Separados por comas, p. ej. trabajo, viajes';

  @override
  String get checkInTopicsLabel => 'Temas';

  @override
  String get checkInTranscriptionUnavailableTitle =>
      'Sin modelo de transcripción configurado';

  @override
  String get checkInTranscriptMissingBody =>
      'Tu grabación queda guardada en el diario, aunque descartes este registro. Inténtalo de nuevo en un momento.';

  @override
  String get checkInTranscriptUnavailable =>
      'Elige un perfil de inferencia predeterminado con un modelo de transcripción en los ajustes de IA, o escribe tu registro de contacto.';

  @override
  String checkInTypeChipSemantics(String type) {
    return 'Tipo: $type. Cambiar';
  }

  @override
  String get checkInTypeInstead => 'Escribir en su lugar';

  @override
  String checkInWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras',
      one: '1 palabra',
    );
    return '$_temp0';
  }

  @override
  String get checklistAddAnother => 'Añadir otra lista de comprobación';

  @override
  String get checklistAddItem => 'Añadir elemento';

  @override
  String checklistAiConfidenceLabel(String level) {
    return 'Confianza: $level';
  }

  @override
  String get checklistAiMarkComplete => 'Marcar como completado';

  @override
  String get checklistAiSuggestionBody =>
      'Este elemento parece estar completado:';

  @override
  String get checklistAiSuggestionTitle => 'Sugerencia de IA';

  @override
  String checklistAllDoneCount(int count) {
    return 'Todo hecho ($count)';
  }

  @override
  String checklistArchivedCount(int count) {
    return 'Archivados: $count';
  }

  @override
  String get checklistCollapseTooltip => 'Contraer';

  @override
  String checklistCompletedShort(int completed, int total) {
    return '$completed/$total completados';
  }

  @override
  String get checklistCopied => 'Lista copiada';

  @override
  String get checklistCopyAsText => 'Copiar como texto';

  @override
  String get checklistDelete => '¿Eliminar lista de verificación?';

  @override
  String get checklistDeleteAction => 'Eliminar lista de comprobación';

  @override
  String checklistDoneCount(int count) {
    return 'Hechos: $count';
  }

  @override
  String get checklistExpandTooltip => 'Expandir';

  @override
  String get checklistExportFailed => 'Error en la exportación';

  @override
  String checklistItemApprovedInChat(String date) {
    return 'Aprobado por ti en el chat · $date';
  }

  @override
  String get checklistItemArchived => 'Elemento archivado';

  @override
  String get checklistItemArchiveUndo => 'Deshacer';

  @override
  String get checklistItemDeleteCancel => 'Cancelar';

  @override
  String get checklistItemDeleteConfirm => 'Confirmar';

  @override
  String get checklistItemDeleted => 'Elemento eliminado';

  @override
  String get checklistItemDeleteWarning => 'Esta acción no se puede deshacer.';

  @override
  String get checklistItemHint => '¿Qué hay que hacer?';

  @override
  String get checklistItemsReorder => 'Reordenar elementos';

  @override
  String get checklistItemSwipeArchive => 'Archivar';

  @override
  String get checklistItemSwipeDelete => 'Eliminar';

  @override
  String get checklistItemSwipeRestore => 'Restaurar';

  @override
  String get checklistNothingToExport => 'No hay elementos para exportar';

  @override
  String get checklistRename => 'Renombrar';

  @override
  String get checklistRenameTitle => '¿Cómo se llama?';

  @override
  String get checklistShare => 'Compartir';

  @override
  String checklistShowAllOpen(int count) {
    return 'Mostrar los $count elementos pendientes';
  }

  @override
  String get checklistsReorder => 'Reordenar listas';

  @override
  String citationSource(String number) {
    return 'Fuente $number';
  }

  @override
  String get clearButton => 'Borrar';

  @override
  String get colorCustomLabel => 'Personalizado';

  @override
  String get colorLabel => 'Color';

  @override
  String get commandPaletteGoTo => 'Ir a';

  @override
  String get commandPaletteNoResults =>
      'No hay comandos disponibles que coincidan con tu búsqueda';

  @override
  String get commandPaletteNothingFound => 'Nada coincide con tu búsqueda';

  @override
  String get commandPaletteSearchEverythingHint =>
      'Busca comandos, tareas, entradas, proyectos, eventos y personas';

  @override
  String get commandPaletteSearchHint => 'Buscar comandos…';

  @override
  String get commandPaletteSimilarTitles => 'Títulos similares';

  @override
  String get commandPaletteTitle => 'Paleta de comandos';

  @override
  String get commonError => 'Error';

  @override
  String get commonLoading => 'Cargando...';

  @override
  String get commonUnknown => 'Desconocido';

  @override
  String get companionCardCollapse => 'Contraer';

  @override
  String get companionCardCustomize => 'Personalizar';

  @override
  String get companionCardDemo => 'Tamaño de demostración';

  @override
  String get companionCardDockedLabel =>
      'Acompañante. Cambia el tamaño u ocúltalo en sus opciones.';

  @override
  String get companionCardExpand => 'Expandir';

  @override
  String get companionCardHide => 'Ocultar';

  @override
  String get companionCardLabel =>
      'Acompañante. Arrastra para mover; cambia el tamaño en sus opciones.';

  @override
  String get companionCardLarge => 'Grande';

  @override
  String get companionCardOptions => 'Opciones del acompañante';

  @override
  String get companionCardReset => 'Restablecer posición y tamaño';

  @override
  String get companionCardResize => 'Cambiar tamaño';

  @override
  String get companionCardSmall => 'Pequeño';

  @override
  String get companionCardUsualSize => 'Tamaño habitual';

  @override
  String get companionSettingsAdvancedLabel => 'Avanzado';

  @override
  String get companionSettingsCharacterAunt => 'Tía';

  @override
  String get companionSettingsCharacterDescription =>
      'Quién te hace compañía. Cada personaje tiene su propia ropa; la piel, el color de pelo y el descaro se quedan como los elegiste.';

  @override
  String get companionSettingsCharacterGrandpa => 'Abuelo';

  @override
  String get companionSettingsCharacterLabel => 'Personaje';

  @override
  String get companionSettingsCharacterLotti => 'Lotti';

  @override
  String get companionSettingsCharacterUncle => 'Tío';

  @override
  String get companionSettingsEyeColourAmber => 'Ámbar';

  @override
  String get companionSettingsEyeColourBlue => 'Azul';

  @override
  String get companionSettingsEyeColourBrown => 'Marrón';

  @override
  String get companionSettingsEyeColourDarkBrown => 'Marrón oscuro';

  @override
  String get companionSettingsEyeColourGreen => 'Verde';

  @override
  String get companionSettingsEyeColourGrey => 'Gris';

  @override
  String get companionSettingsEyeColourHazel => 'Avellana';

  @override
  String get companionSettingsEyeColourLabel => 'Color de ojos';

  @override
  String get companionSettingsFaceGroup => 'Piel y ojos';

  @override
  String get companionSettingsHairColourAuburn => 'Caoba';

  @override
  String get companionSettingsHairColourBlack => 'Negro';

  @override
  String get companionSettingsHairColourBlue => 'Azul';

  @override
  String get companionSettingsHairColourBrown => 'Castaño';

  @override
  String get companionSettingsHairColourGrey => 'Gris';

  @override
  String get companionSettingsHairColourLabel => 'Color de pelo';

  @override
  String get companionSettingsHairColourLavender => 'Lavanda';

  @override
  String get companionSettingsHairColourPink => 'Rosa';

  @override
  String get companionSettingsHairColourSilver => 'Plateado';

  @override
  String get companionSettingsHairColourWhite => 'Blanco';

  @override
  String get companionSettingsHairGroup => 'Pelo';

  @override
  String get companionSettingsHairStyleAfro => 'Afro';

  @override
  String get companionSettingsHairStyleBalding => 'Calvicie';

  @override
  String get companionSettingsHairStyleBob => 'Bob';

  @override
  String get companionSettingsHairStyleBun => 'Moño';

  @override
  String get companionSettingsHairStyleCurls => 'Rizos';

  @override
  String get companionSettingsHairStyleLabel => 'Peinado';

  @override
  String get companionSettingsHairStyleLocs => 'Rastas';

  @override
  String get companionSettingsHairStyleLong => 'Largo';

  @override
  String get companionSettingsHairStylePonytail => 'Coleta';

  @override
  String get companionSettingsHairStyleShort => 'Corto';

  @override
  String get companionSettingsHairStyleWaves => 'Ondas';

  @override
  String get companionSettingsHearMe => 'Escúchame';

  @override
  String get companionSettingsOutfitDescription =>
      'Elige el conjunto que llevará tu personaje, o recibe uno nuevo cada vez que abras la app.';

  @override
  String get companionSettingsOutfitEveryday => 'Diario';

  @override
  String get companionSettingsOutfitFestival => 'Festival';

  @override
  String get companionSettingsOutfitGarden => 'Jardín';

  @override
  String get companionSettingsOutfitJazz => 'Jazz';

  @override
  String get companionSettingsOutfitLabel => 'Ropa';

  @override
  String get companionSettingsOutfitLavender => 'Lavanda';

  @override
  String get companionSettingsOutfitMarket => 'Día de mercado';

  @override
  String get companionSettingsOutfitNight => 'Noche de fiesta';

  @override
  String get companionSettingsOutfitRock => 'Rock';

  @override
  String get companionSettingsOutfitSeaside => 'Playa';

  @override
  String get companionSettingsOutfitSkate => 'Skatepark';

  @override
  String get companionSettingsOutfitSnow => 'Día de nieve';

  @override
  String get companionSettingsOutfitStage => 'Escenario';

  @override
  String get companionSettingsOutfitStudio => 'Estudio';

  @override
  String get companionSettingsOutfitSurprise => 'Sorpréndeme';

  @override
  String get companionSettingsOutfitWeekend => 'Fin de semana';

  @override
  String get companionSettingsOutfitWinter => 'Invierno';

  @override
  String get companionSettingsSassCheeky => 'Picardía';

  @override
  String get companionSettingsSassDescription =>
      'Cómo reacciona tu personaje a lo que te lee: con ánimo cálido, bromas pícaras o descaro total, con los ojos en blanco y la mirada por encima de las gafas.';

  @override
  String get companionSettingsSassLabel => 'Descaro';

  @override
  String get companionSettingsSassSassy => 'Descaro';

  @override
  String get companionSettingsSassWarm => 'Calidez';

  @override
  String companionSettingsSkinTone(int number) {
    return 'Tono de piel $number';
  }

  @override
  String get companionSettingsSkinToneLabel => 'Tono de piel';

  @override
  String get companionSettingsSpeakRepliesTitle =>
      'Responder en voz alta cuando preguntes por voz';

  @override
  String get companionSettingsTabLook => 'Aspecto';

  @override
  String get companionSettingsTabPersonality => 'Personalidad';

  @override
  String get companionSettingsVoiceDescription =>
      'Pregunta algo por voz y tu personaje te responderá en voz alta. Una pregunta escrita siempre recibe una respuesta escrita.';

  @override
  String get companionSettingsVoiceLabel => 'Voz';

  @override
  String get completeHabitFailButton => 'No hecho';

  @override
  String get completeHabitSkipButton => 'Omitir';

  @override
  String get completeHabitSuccessButton => 'Éxito';

  @override
  String get configFlagDailyOsOnboardingEnabled => 'Guía de Daily OS';

  @override
  String get configFlagDailyOsOnboardingEnabledDescription =>
      'Guía a los nuevos usuarios de Daily OS por un check-in real que convierte tu voz en una tarea y un plan del día.';

  @override
  String get configFlagEnableAiStreaming =>
      'Habilitar streaming de IA para acciones de tareas';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Transmitir respuestas de IA para acciones relacionadas con tareas. Desactívelo para almacenar respuestas en búfer y mantener la interfaz más fluida.';

  @override
  String get configFlagEnableAiSummaryTts => 'Lectura en voz alta';

  @override
  String get configFlagEnableAiSummaryTtsDescription =>
      'Muestra los botones de altavoz en los resúmenes, las respuestas del chat y las tarjetas de tu coach, y deja hablar a tu coach. Desactivado, la app no tiene voz.';

  @override
  String get configFlagEnableCompanion => 'Acompañante';

  @override
  String get configFlagEnableCompanionDescription =>
      'Muestra junto al resumen de IA un personaje que lo lee en voz alta, con la boca al ritmo de la voz. Necesita «Lectura en voz alta».';

  @override
  String get configFlagEnableDailyOs => 'Habilitar DailyOS';

  @override
  String get configFlagEnableDailyOsDescription =>
      'Mostrar DailyOS en la navegación principal.';

  @override
  String get configFlagEnableDashboardsPage => 'Habilitar página Paneles';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Mostrar la página Paneles en la navegación principal. Ve tus datos e información en paneles personalizables.';

  @override
  String get configFlagEnableEvents => 'Activar eventos';

  @override
  String get configFlagEnableEventsDescription =>
      'Mostrar la función de eventos para crear, rastrear y gestionar eventos en tu diario.';

  @override
  String get configFlagEnableForkHealing =>
      'Reparación de bifurcaciones del agente';

  @override
  String get configFlagEnableForkHealingDescription =>
      'Fusiona historiales de agente divergentes por el uso en varios dispositivos en la próxima activación.';

  @override
  String get configFlagEnableFrontAgent => 'Chat con tu acompañante';

  @override
  String get configFlagEnableFrontAgentDescription =>
      'Un solo lugar para preguntar lo que sea: tu acompañante encuentra al agente de tarea, objetivo, proyecto o persona que lo sabe y trae su respuesta. Experimental.';

  @override
  String get configFlagEnableHabitsPage => 'Habilitar página Hábitos';

  @override
  String get configFlagEnableHabitsPageDescription =>
      'Mostrar la página Hábitos en la navegación principal. Rastrea y administra tus hábitos diarios aquí.';

  @override
  String get configFlagEnableHomeWidgets => 'Widgets de la pantalla de inicio';

  @override
  String get configFlagEnableHomeWidgetsDescription =>
      'Muestra botones de captura, las tareas que vencen y los hábitos de hoy en widgets de la pantalla de inicio del iPhone y el iPad.';

  @override
  String get configFlagEnableLogging => 'Habilitar registro';

  @override
  String get configFlagEnableLoggingDescription =>
      'Habilitar el registro detallado para fines de depuración. Esto puede afectar el rendimiento.';

  @override
  String get configFlagEnableMatrix => 'Habilitar sincronización Matrix';

  @override
  String get configFlagEnableMatrixDescription =>
      'Habilitar la integración de Matrix para sincronizar tus entradas entre dispositivos y con otros usuarios de Matrix.';

  @override
  String get configFlagEnableNotificationsDescription =>
      'Recibir notificaciones de recordatorios, actualizaciones y eventos importantes.';

  @override
  String get configFlagEnableProjects => 'Activar proyectos';

  @override
  String get configFlagEnableProjectsDescription =>
      'Mostrar funciones de gestión de proyectos para organizar tareas en proyectos.';

  @override
  String get configFlagEnableQueryChat => 'Chat de tareas';

  @override
  String get configFlagEnableQueryChatDescription =>
      'Muestra chats para tareas, proyectos y categorías.';

  @override
  String get configFlagEnableRelationships => 'Activar la página Personas';

  @override
  String get configFlagEnableRelationshipsDescription =>
      'Muestra la pestaña Personas para cuidar tus relaciones personales.';

  @override
  String get configFlagEnableSessionRatings =>
      'Habilitar calificaciones de sesión';

  @override
  String get configFlagEnableSessionRatingsDescription =>
      'Solicitar una calificación rápida de sesión al detener un temporizador.';

  @override
  String get configFlagEnableTaskDocuments => 'Documentos de tareas';

  @override
  String get configFlagEnableTaskDocumentsDescription =>
      'Las tareas pueden contener documentos Markdown; el agente de la tarea y su chat los escriben y revisan cuando lo pides. Experimental.';

  @override
  String get configFlagEnableTimeTunnel => 'Túnel del tiempo';

  @override
  String get configFlagEnableTimeTunnelDescription =>
      'Retrocede por tu último año: proyectos, viajes y personas pasan como corrientes de luz. Tiene su propio lugar en la navegación.';

  @override
  String get configFlagEnableTooltip =>
      'Habilitar información sobre herramientas';

  @override
  String get configFlagEnableTooltipDescription =>
      'Mostrar información sobre herramientas útil en toda la aplicación para guiarte a través de las funciones.';

  @override
  String get configFlagEnableUnifiedGoals =>
      'Activar la página unificada de Objetivos';

  @override
  String get configFlagEnableUnifiedGoalsDescription =>
      'Muestra la página unificada de Objetivos en la navegación principal: objetivos con sus hábitos dentro, una sola superficie para ambos.';

  @override
  String get configFlagEnableVoiceNoteInbox => 'Notas de voz en la campana';

  @override
  String get configFlagEnableVoiceNoteInboxDescription =>
      'Muestra las notas de voz sin tarea debajo de tus notificaciones, para convertirlas en tarea o quitarlas de esta lista.';

  @override
  String get configFlagEnableWhatsNew => 'Mostrar «Novedades»';

  @override
  String get configFlagEnableWhatsNewDescription =>
      'Resalta nuevas funciones y cambios dentro del árbol de Ajustes.';

  @override
  String get configFlagEnableYearInSpaceDescription =>
      'Vuela por tu último año en 3D con tu acompañante: un anillo por cada mes y tus recuerdos en láminas de cristal. Se abre desde los ajustes.';

  @override
  String get configFlagHomeWidgetTitles => 'Títulos de tareas en widgets';

  @override
  String get configFlagHomeWidgetTitlesDescription =>
      'Muestra los títulos de tus tareas que vencen en los widgets de inicio, donde cualquiera que vea tu teléfono puede leerlos.';

  @override
  String get configFlagPrivate => '¿Mostrar entradas privadas?';

  @override
  String get configFlagPrivateDescription =>
      'Habilita esto para que tus entradas sean privadas de forma predeterminada. Las entradas privadas solo son visibles para ti.';

  @override
  String get configFlagRecordLocation => 'Registrar ubicación';

  @override
  String get configFlagRecordLocationDescription =>
      'Registrar automáticamente tu ubicación con las nuevas entradas. Esto ayuda con la organización y la búsqueda basadas en la ubicación.';

  @override
  String get configFlagResendAttachments => 'Reenviar archivos adjuntos';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Activar para reenviar automáticamente las cargas de archivos adjuntos fallidas cuando se restablezca la conexión.';

  @override
  String get conflictAddToText => 'Añadir a tu texto';

  @override
  String get conflictApplyFailedTitle => 'No se pudo aplicar la resolución';

  @override
  String conflictBannerAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String conflictBannerAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count h',
      one: 'hace 1 h',
    );
    return '$_temp0';
  }

  @override
  String get conflictBannerAgoJustNow => 'justo ahora';

  @override
  String conflictBannerAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count min',
      one: 'hace 1 min',
    );
    return '$_temp0';
  }

  @override
  String conflictChangedWhileDeciding(String changes) {
    return 'Cambió mientras decidías: $changes. Revísalo otra vez.';
  }

  @override
  String get conflictCombineStartFrom => 'Partir de';

  @override
  String conflictDeletedName(String name) {
    return 'Eliminado: $name';
  }

  @override
  String get conflictDeleteEverywhere => 'Eliminar en todos los dispositivos';

  @override
  String get conflictDetailEntryNotFoundTitle => 'Entrada no encontrada';

  @override
  String get conflictDetailLoadErrorTitle => 'No se pudo cargar el conflicto';

  @override
  String get conflictDetailNotFoundTitle => 'Conflicto no encontrado';

  @override
  String conflictDetailsFollow(String differences) {
    return '$differences. Siguen a la versión de la que partes.';
  }

  @override
  String conflictDetailsSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count detalles más son iguales en ambos.',
      one: '1 detalle más es igual en ambos.',
    );
    return '$_temp0';
  }

  @override
  String conflictDetailsSameAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count detalles más son iguales en todos.',
      one: '1 detalle más es igual en todos.',
    );
    return '$_temp0';
  }

  @override
  String get conflictDeviceOther => 'Otro dispositivo';

  @override
  String get conflictDeviceThisComputer => 'Este ordenador';

  @override
  String get conflictDeviceThisMac => 'Este Mac';

  @override
  String get conflictDeviceThisPhone => 'Este teléfono';

  @override
  String conflictDifferencesUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count diferencias por ver',
      one: 'Falta 1 diferencia por ver',
    );
    return '$_temp0';
  }

  @override
  String get conflictEditedByYou => 'Editado por ti';

  @override
  String get conflictEditText => 'Editar texto';

  @override
  String get conflictEntryChangedTitle =>
      'La entrada cambió mientras tanto — revisa la diferencia de nuevo';

  @override
  String get conflictFieldArchived => 'Archivado';

  @override
  String get conflictFieldBody => 'Cuerpo';

  @override
  String get conflictFieldCadence => 'Cada cuánto ponerse al día';

  @override
  String get conflictFieldCategory => 'categoría';

  @override
  String get conflictFieldChecked => 'Hecho';

  @override
  String get conflictFieldCover => 'Imagen de portada';

  @override
  String get conflictFieldDayPlan => 'Plan del día';

  @override
  String get conflictFieldDescription => 'Descripción';

  @override
  String get conflictFieldDueDate => 'fecha de vencimiento';

  @override
  String get conflictFieldDuration => 'duración';

  @override
  String get conflictFieldEnd => 'Fin';

  @override
  String get conflictFieldEstimate => 'estimación';

  @override
  String get conflictFieldFlag => 'Marca';

  @override
  String get conflictFieldImportant => 'Importante';

  @override
  String get conflictFieldIntensity => 'Intensidad sentida';

  @override
  String get conflictFieldInteraction => 'Tipo de contacto';

  @override
  String get conflictFieldMemory => 'Recuerdo';

  @override
  String get conflictFieldNovelty => 'Novedad';

  @override
  String get conflictFieldOther => 'Otros detalles';

  @override
  String get conflictFieldOutcome => 'Resultado';

  @override
  String get conflictFieldPlace => 'Lugar';

  @override
  String get conflictFieldPriority => 'prioridad';

  @override
  String get conflictFieldPrivate => 'Privado';

  @override
  String get conflictFieldRatingAnswers => 'Respuestas';

  @override
  String get conflictFieldStarred => 'Favorito';

  @override
  String get conflictFieldStars => 'Estrellas';

  @override
  String get conflictFieldStart => 'Inicio';

  @override
  String get conflictFieldStatus => 'estado';

  @override
  String get conflictFieldTitle => 'Título';

  @override
  String get conflictFieldTranscripts => 'Transcripciones';

  @override
  String get conflictFieldValue => 'Valor';

  @override
  String get conflictFlagFollowUp => 'Requiere seguimiento';

  @override
  String get conflictFlagImport => 'Importado';

  @override
  String get conflictFlagNone => 'Ninguna';

  @override
  String get conflictFormattingDiffers => 'El formato es distinto';

  @override
  String get conflictGoalFollowsCoach =>
      'El coach del objetivo decide cuál de ellas se queda. Para cambiar el objetivo, ábrelo.';

  @override
  String get conflictKeepEntry => 'Conservar entrada';

  @override
  String get conflictKeepTask => 'Conservar tarea';

  @override
  String get conflictLabelUnavailable => 'Etiqueta no disponible';

  @override
  String get conflictLeadBothDeleted =>
      'Eliminado en todos los dispositivos que cambiaron la entrada: no hay nada que decidir.';

  @override
  String conflictLeadDeletion(String edited, String deleted) {
    return 'Editado: $edited. Eliminado: $deleted. Esto es lo que conservarías.';
  }

  @override
  String conflictLeadParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Editado en $count dispositivos. Empiezas con la versión más reciente y tomas partes de las otras.',
      two: 'Editado en dos dispositivos. Empiezas con la versión más reciente y tomas partes de la otra.',
    );
    return '$_temp0';
  }

  @override
  String get conflictLeadResolved =>
      'Ya resuelto. Así está la entrada ahora en este dispositivo, solo para leer.';

  @override
  String get conflictLeadResolvedDeleted =>
      'Ya resuelto. La entrada se eliminó.';

  @override
  String get conflictLeadSame =>
      'Las versiones dicen lo mismo: no hay nada que decidir.';

  @override
  String get conflictLeadTypes =>
      'Las versiones son tipos de entrada distintos. Elige cuál conservar.';

  @override
  String conflictListConflictFrom(String time) {
    return 'Conflicto: $time';
  }

  @override
  String conflictListFieldsDiffer(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hay diferencias en: $fields',
      one: 'Hay diferencias en: $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsDifferToo(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'También hay diferencias en: $fields',
      one: 'También hay diferencias en: $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsJoin(String fields, String last) {
    return '$fields y $last';
  }

  @override
  String get conflictListKept =>
      'Todas las versiones se conservan hasta que decidas.';

  @override
  String get conflictListPrivateEntry => 'Entrada privada';

  @override
  String get conflictListsJoined =>
      'Las listas son diferentes. Se conserva lo que contiene cada una.';

  @override
  String get conflictListTextMissing => 'Sin este texto';

  @override
  String get conflictListVersionsAgree => 'Todas las versiones dicen lo mismo';

  @override
  String get conflictNext => 'Siguiente conflicto';

  @override
  String get conflictNothingRemoved => 'No se elimina nada hasta que elijas.';

  @override
  String conflictNotificationBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas se editaron en dos dispositivos',
      one: '1 entrada se editó en dos dispositivos',
    );
    return '$_temp0';
  }

  @override
  String get conflictNotificationTitle =>
      'La sincronización necesita tu atención';

  @override
  String get conflictPageTitle => 'Conflicto de sincronización';

  @override
  String get conflictPartAllTexts => 'todos los textos';

  @override
  String get conflictPartBothTexts => 'los dos textos';

  @override
  String get conflictPartEditedByYou => '1 editada por ti';

  @override
  String conflictPartsAllFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las $count partes de',
      two: 'Las dos partes de',
      one: 'De',
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'este teléfono',
        'thisDevice': 'este dispositivo',
        'thisMac': 'este Mac',
        'thisComputer': 'este ordenador',
        'unknown': 'otro dispositivo',
        'other': '$name',
      },
    );
    return '$_temp0 $_temp1';
  }

  @override
  String conflictPartsFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'este teléfono',
        'thisDevice': 'este dispositivo',
        'thisMac': 'este Mac',
        'thisComputer': 'este ordenador',
        'unknown': 'otro dispositivo',
        'other': '$name',
      },
    );
    return '$count de $_temp0';
  }

  @override
  String get conflictPassage => 'este pasaje';

  @override
  String get conflictPassageAdd => 'Añadir';

  @override
  String conflictPassageHereOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'este teléfono',
        'thisDevice': 'este dispositivo',
        'thisMac': 'este Mac',
        'thisComputer': 'este ordenador',
        'unknown': 'otro dispositivo',
        'other': '$name',
      },
    );
    return 'En este lugar en $_temp0';
  }

  @override
  String get conflictPassageLeaveOut => 'Quitar';

  @override
  String conflictPassageOnlyOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'este teléfono',
        'thisDevice': 'este dispositivo',
        'thisMac': 'este Mac',
        'thisComputer': 'este ordenador',
        'unknown': 'otro dispositivo',
        'other': '$name',
      },
    );
    return 'Solo en $_temp0';
  }

  @override
  String conflictPosition(int position, int total) {
    return '$position de $total';
  }

  @override
  String conflictSavedName(String name) {
    return 'Guardado: $name';
  }

  @override
  String get conflictSaveEntry => 'Guardar entrada';

  @override
  String get conflictSaveTask => 'Guardar tarea';

  @override
  String get conflictsDoneDescription =>
      'Lo que conservaste llegará a tus otros dispositivos con la próxima sincronización.';

  @override
  String get conflictsDoneTitle => 'No quedan conflictos';

  @override
  String get conflictsEmptyDescription =>
      'Todo está sincronizado. Los elementos resueltos siguen disponibles en el otro filtro.';

  @override
  String get conflictsEmptyTitle => 'No se detectaron conflictos';

  @override
  String get conflictSettle => 'Cerrar conflicto';

  @override
  String get conflictShowNextDifference => 'Mostrar la siguiente diferencia';

  @override
  String get conflictsResolved => 'Resueltos';

  @override
  String get conflictsUnresolved => 'Sin resolver';

  @override
  String conflictSwapSemantics(String field, String value, String device) {
    return 'Usar $field: $value, $device';
  }

  @override
  String get conflictUseAllTexts => 'Usar todos los textos';

  @override
  String get conflictUseBothTexts => 'Usar los dos textos';

  @override
  String get conflictUseOneText => 'Usar un solo texto';

  @override
  String get conflictValueAbsent => 'Sin definir';

  @override
  String get conflictValueNo => 'No';

  @override
  String get conflictValueNoCategory => 'Sin categoría';

  @override
  String get conflictValueNoFlag => 'Sin marca';

  @override
  String get conflictValueNoLabels => 'Sin etiquetas';

  @override
  String get conflictValueNotArchived => 'Sin archivar';

  @override
  String get conflictValueNotChecked => 'Sin hacer';

  @override
  String get conflictValueNotImportant => 'Sin marcar como importante';

  @override
  String get conflictValueNotPrivate => 'No privado';

  @override
  String get conflictValueNotStarred => 'No favorito';

  @override
  String conflictValueStars(String stars) {
    return '$stars de 5 estrellas';
  }

  @override
  String get conflictValueYes => 'Sí';

  @override
  String conflictVersionArrived(String devices) {
    return 'Mientras decidías llegó otra versión, de: $devices. Revisa las diferencias una vez más.';
  }

  @override
  String get conflictVersionDeleted => 'Eliminado';

  @override
  String get conflictVersionEdited => 'Editado';

  @override
  String get contactChannelLabelLabel => 'Etiqueta (opcional)';

  @override
  String get contactChannelTypeEmail => 'Correo';

  @override
  String get contactChannelTypeMessaging => 'Mensajería';

  @override
  String get contactChannelTypeMobile => 'Móvil';

  @override
  String get contactChannelTypePhone => 'Teléfono';

  @override
  String get contactChannelValueLabel => 'Número o dirección';

  @override
  String get contactUsDiscordLabel => 'Discord';

  @override
  String get contactUsEmailSubject => 'Comentarios sobre Lotti';

  @override
  String get contactUsGithubLabel => 'GitHub';

  @override
  String get contactUsLabel => 'Contáctanos';

  @override
  String get copyAsMarkdown => 'Copiar como Markdown';

  @override
  String get copyAsText => 'Copiar como texto';

  @override
  String get correctionExampleCancel => 'Cancelar';

  @override
  String correctionExamplePending(int seconds) {
    return 'Guardando corrección en ${seconds}s...';
  }

  @override
  String get correctionExamplesEmpty =>
      'Aún no se han capturado correcciones. Edita un elemento de la lista para agregar tu primer ejemplo.';

  @override
  String get correctionExamplesSectionDescription =>
      'Cuando corriges manualmente elementos de la lista, esas correcciones se guardan aquí y se usan para mejorar las sugerencias de IA.';

  @override
  String get correctionExamplesSectionTitle =>
      'Ejemplos de Corrección de Lista';

  @override
  String correctionExamplesWarning(int count, int max) {
    return 'Tienes $count correcciones. Solo las $max más recientes se usarán en los prompts de IA. Considera eliminar ejemplos antiguos o redundantes.';
  }

  @override
  String get coverArtChipActive => 'Portada';

  @override
  String get coverArtChipSet => 'Establecer portada';

  @override
  String get coverArtGenerationComplete => '¡Arte de portada listo!';

  @override
  String get coverArtGenerationDismissHint =>
      'Puedes cerrar esto — la generación continúa en segundo plano';

  @override
  String get coverArtPasteFailed => 'No se pudo pegar la portada';

  @override
  String get coverArtPasteFromClipboard => 'Pegar como portada';

  @override
  String get coverArtPasteFromClipboardHint =>
      'Usa la imagen de tu portapapeles como portada de esta tarea.';

  @override
  String get createButton => 'Crear';

  @override
  String get createCategoryTitle => 'Crear categoría';

  @override
  String get createEntryLabel => 'Crear nueva entrada';

  @override
  String get createEntryTitle => 'Añadir';

  @override
  String get createEntryTriggerHintFull =>
      'Añadir una nota, una lista, una nota de voz, una imagen y más';

  @override
  String get customColor => 'Color personalizado';

  @override
  String get dailyOsBriefingEmpty =>
      'Todavía no hay nada pendiente, planificado ni registrado para este día.';

  @override
  String dailyOsBriefingFailed(String reason) {
    return 'No se pudo escribir el resumen: $reason';
  }

  @override
  String get dailyOsBriefingIntro =>
      'Cómo va el día y lo que queda, escrito cuando lo pides.';

  @override
  String get dailyOsBriefingNoModel =>
      'Configura un modelo para Daily OS para que escriba el resumen.';

  @override
  String get dailyOsBriefingOpen => 'Resumen';

  @override
  String dailyOsBriefingOutdated(String time) {
    return 'Escrito: $time. El día ha avanzado.';
  }

  @override
  String get dailyOsBriefingReadAloud => 'Leer el resumen en voz alta';

  @override
  String get dailyOsBriefingTimeLabel => 'Tiempo';

  @override
  String get dailyOsBriefingUnreadable =>
      'La respuesta del modelo no contenía ningún resumen. Inténtalo de nuevo.';

  @override
  String get dailyOsBriefingWriting => 'Escribiendo el resumen';

  @override
  String get dailyOsDayPlan => 'Plan del día';

  @override
  String get dailyOsDayViewPanelHide => 'Ocultar la vista del día';

  @override
  String get dailyOsDayViewPanelShow => 'Mostrar la vista del día';

  @override
  String get dailyOsEveningPlanBannerStart => 'Planifica mañana, 3 minutos';

  @override
  String get dailyOsEveningPlanBannerStartCta => 'Planificar ahora';

  @override
  String get dailyOsEveningPlanGoalStatement =>
      'Cada noche, el día siguiente recibe un plan: una tarea imprescindible y algunas más.';

  @override
  String get dailyOsEveningPlanGoalTitle => 'Mañana está planificado';

  @override
  String get dailyOsEveningPlanSettingsDescription =>
      'Una charla breve que planifica el día siguiente: una tarea imprescindible, algunas más y un primer paso.';

  @override
  String get dailyOsEveningPlanSettingsEnable => 'Ofrecerlo cada noche';

  @override
  String get dailyOsEveningPlanSettingsEnableDescription =>
      'Añade un objetivo que se cumple cada día que guardas un plan.';

  @override
  String get dailyOsEveningPlanSettingsFollow =>
      'Ofrecerlo en cuanto este objetivo esté cumplido por hoy';

  @override
  String get dailyOsEveningPlanSettingsReminder =>
      'Ofrecerlo como muy tarde a las';

  @override
  String get dailyOsEveningPlanStartNow => 'Planificar mañana';

  @override
  String get dailyOsEveningPlanTitle => 'Plan de la noche';

  @override
  String get dailyOsNextActivityActionFailed =>
      'La acción no terminó. Tu grabación sigue a salvo; inténtalo de nuevo.';

  @override
  String get dailyOsNextActivityDaySummary => 'Resumen del día';

  @override
  String get dailyOsNextActivityDeleteDialogBody =>
      'El audio y su transcripción pendiente se eliminan de este día.';

  @override
  String get dailyOsNextActivityDeleteDialogTitle =>
      '¿Eliminar esta grabación?';

  @override
  String get dailyOsNextActivityDeleteRecording => 'Eliminar';

  @override
  String get dailyOsNextActivityEmpty =>
      'Todavía no hay grabaciones ni registros.';

  @override
  String get dailyOsNextActivityHandled => 'Gestionado';

  @override
  String dailyOsNextActivityHandledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gestionados',
      one: '$count gestionado',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextActivityLoadFailed =>
      'Tu actividad guardada sigue en este dispositivo, pero ahora mismo no se pudo cargar.';

  @override
  String get dailyOsNextActivityMissingAudio =>
      'Esta entrada se conserva, pero el archivo de audio no está disponible en este dispositivo. Restaura el archivo y vuelve a intentarlo.';

  @override
  String get dailyOsNextActivityNeedsAttention => 'Requiere atención';

  @override
  String get dailyOsNextActivityNeedsYou => 'Te espera';

  @override
  String get dailyOsNextActivityOpenSetup =>
      'Abrir configuración de transcripción';

  @override
  String get dailyOsNextActivityPlanAvailable =>
      'Tu plan del día está disponible.';

  @override
  String get dailyOsNextActivityPlanCreated => 'Plan creado';

  @override
  String get dailyOsNextActivityReady => 'Listo para usar';

  @override
  String get dailyOsNextActivityRetry => 'Reintentar transcripción';

  @override
  String get dailyOsNextActivityRetryLoad => 'Volver a cargar';

  @override
  String get dailyOsNextActivitySaved => 'Guardado localmente';

  @override
  String get dailyOsNextActivitySetupRequired =>
      'Tu grabación está a salvo. Configura un modelo de transcripción de audio y vuelve a intentarlo.';

  @override
  String get dailyOsNextActivitySubmitted => 'Añadido al día';

  @override
  String get dailyOsNextActivityTranscribing => 'Transcribiendo';

  @override
  String get dailyOsNextActivityTranscriptPending =>
      'Tu grabación está guardada. La transcripción sigue pendiente.';

  @override
  String get dailyOsNextActivityUseToPlan => 'Usar para crear el plan';

  @override
  String get dailyOsNextActivityUseToRefine => 'Usar para ajustar';

  @override
  String get dailyOsNextActivityVoiceNote => 'Nota de voz';

  @override
  String dailyOsNextActivityWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pendientes',
      one: '$count pendiente',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextActivityWaitingForNetwork => 'Esperando conexión';

  @override
  String dailyOsNextAgendaBudgetLeft(String duration) {
    return '$duration disponible del presupuesto';
  }

  @override
  String dailyOsNextAgendaBudgetOver(String duration) {
    return '$duration por encima del presupuesto';
  }

  @override
  String get dailyOsNextAgendaBudgetUsed => 'presupuesto agotado';

  @override
  String dailyOsNextAgendaCapacityOf(String capacity) {
    return 'de $capacity';
  }

  @override
  String dailyOsNextAgendaDoneOf(int done, int total) {
    return '$done de $total hechas';
  }

  @override
  String dailyOsNextAgendaDoneRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos hechos',
      one: '1 elemento hecho',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaDue => 'Vence';

  @override
  String get dailyOsNextAgendaDueNotPlanned => 'Vence y sin planificar';

  @override
  String get dailyOsNextAgendaFocus => 'Prioridad';

  @override
  String get dailyOsNextAgendaFocusClear => 'Quitar la prioridad';

  @override
  String get dailyOsNextAgendaFocusDone => 'Hecho';

  @override
  String get dailyOsNextAgendaFocusPick => 'Elige la prioridad del día';

  @override
  String dailyOsNextAgendaGoalLeft(String amount, int days, String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$amount por hacer hoy',
        'week': '$amount por hacer esta semana',
        'month': '$amount por hacer este mes',
        'other': '$amount por hacer · últimos $days días',
      },
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextAgendaGoalReached(int days, String period, String reading) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$reading hoy',
        'week': '$reading esta semana',
        'month': '$reading este mes',
        'other': '$reading en $days días',
      },
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaHideDone => 'Ocultar elementos hechos';

  @override
  String dailyOsNextAgendaLeftOf(int left, int total) {
    return '$left de $total por hacer';
  }

  @override
  String get dailyOsNextAgendaNoPlanTitle => 'Aún no hay plan para este día.';

  @override
  String get dailyOsNextAgendaNow => 'Ahora';

  @override
  String get dailyOsNextAgendaPlanDone => 'Plan terminado';

  @override
  String get dailyOsNextAgendaShowAll => 'Todo';

  @override
  String get dailyOsNextAgendaShowDone => 'Mostrar elementos hechos';

  @override
  String get dailyOsNextAgendaShowLeft => 'Lo que queda';

  @override
  String dailyOsNextAgendaSoFar(String duration) {
    return '$duration hasta ahora';
  }

  @override
  String dailyOsNextAgendaSpent(String duration) {
    return '$duration dedicado';
  }

  @override
  String get dailyOsNextAgendaStateDone => 'Hecho';

  @override
  String get dailyOsNextAgendaStateInProgress => 'En curso';

  @override
  String get dailyOsNextAgendaStateOpen => 'Abierto';

  @override
  String get dailyOsNextAgendaStateOverdue => 'Atrasado';

  @override
  String get dailyOsNextAgendaStateUntouched => 'Sin tiempo registrado';

  @override
  String dailyOsNextAgendaTimeInAll(String duration) {
    return '$duration en total';
  }

  @override
  String get dailyOsNextAgendaTimeNoTask => 'Sin tarea';

  @override
  String get dailyOsNextAgendaTimeSpent => 'Tiempo dedicado';

  @override
  String get dailyOsNextAgendaTimeSpentToday => 'Tiempo dedicado hoy';

  @override
  String get dailyOsNextBlockCreateEvent => 'Crear un evento';

  @override
  String get dailyOsNextBlockCreateTask => 'Crear una tarea';

  @override
  String get dailyOsNextBlockEditCategoryLabel => 'Categoría';

  @override
  String get dailyOsNextBlockEditFailed =>
      'No se pudo actualizar el bloque — inténtalo de nuevo.';

  @override
  String get dailyOsNextBlockEditNameLabel => 'Título';

  @override
  String get dailyOsNextBlockEditOpenEvent => 'Abrir evento';

  @override
  String get dailyOsNextBlockEditOpenTask => 'Abrir tarea';

  @override
  String get dailyOsNextBlockEditSave => 'Guardar cambios';

  @override
  String get dailyOsNextBlockEditSaved => 'Horario actualizado.';

  @override
  String get dailyOsNextBlockEditTimeLabel => 'Inicio y fin';

  @override
  String get dailyOsNextBlockEditTitle => 'Editar bloque';

  @override
  String get dailyOsNextBlockEditTooltip => 'Editar bloque';

  @override
  String get dailyOsNextBlockEditWhyLabel => 'Por qué a esta hora';

  @override
  String get dailyOsNextBlockEventCreated => 'Evento creado.';

  @override
  String get dailyOsNextBlockEventCreatedNotLinked =>
      'Evento creado, pero no vinculado a este bloque.';

  @override
  String get dailyOsNextBlockEventLinked => 'Vinculado al evento.';

  @override
  String get dailyOsNextBlockEventUnlinked => 'Desvinculado del evento.';

  @override
  String get dailyOsNextBlockLinked => 'Vinculado a la tarea.';

  @override
  String get dailyOsNextBlockLinkEvent => 'Vincular a un evento';

  @override
  String get dailyOsNextBlockLinkTask => 'Vincular a una tarea';

  @override
  String get dailyOsNextBlockMoveTooltip => 'Mover bloque';

  @override
  String get dailyOsNextBlockRemove => 'Quitar del plan';

  @override
  String get dailyOsNextBlockRemoved => 'Quitado del plan.';

  @override
  String get dailyOsNextBlockResizeEndTooltip => 'Ajustar fin';

  @override
  String get dailyOsNextBlockResizeStartTooltip => 'Ajustar inicio';

  @override
  String get dailyOsNextBlockTaskCreated => 'Tarea creada.';

  @override
  String get dailyOsNextBlockTaskCreatedNotLinked =>
      'Tarea creada, pero no vinculada a este bloque.';

  @override
  String get dailyOsNextBlockUnlinked => 'Desvinculado de la tarea.';

  @override
  String get dailyOsNextBlockUnlinkEvent => 'Desvincular evento';

  @override
  String get dailyOsNextBlockUnlinkTask => 'Desvincular tarea';

  @override
  String dailyOsNextBriefingBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tienes $count bloques planificados.',
      one: 'Tienes un bloque planificado.',
      zero: 'Todavía no hay nada planificado.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingCapacityLabel(String breakdown) {
    return 'Tiempo planificado por categoría: $breakdown';
  }

  @override
  String dailyOsNextBriefingDoneCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hechas',
      one: '$count hecha',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingDueTasks(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total tareas que vencen hechas.',
      one: '$done de 1 tarea que vence hecha.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingFocus(String title) {
    return 'Prioridad: $title.';
  }

  @override
  String dailyOsNextBriefingFocusDone(String title) {
    return 'Prioridad hecha: $title.';
  }

  @override
  String dailyOsNextBriefingFree(String duration) {
    return 'Todavía tienes $duration sin planificar.';
  }

  @override
  String dailyOsNextBriefingFreeCaption(String duration) {
    return '$duration libre';
  }

  @override
  String get dailyOsNextBriefingFullyBooked => 'Tu día está completo.';

  @override
  String dailyOsNextBriefingGoals(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done de $total metas cumplidas.',
      one: '$done de 1 meta cumplida.',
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
    return '$hours y $minutes';
  }

  @override
  String dailyOsNextBriefingLongest(String title, String duration) {
    return 'El más largo es $title, con $duration.';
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
    return '+$count más';
  }

  @override
  String dailyOsNextBriefingNext(String time, String title) {
    return 'A continuación, a las $time: $title.';
  }

  @override
  String dailyOsNextBriefingNextFocus(String time) {
    return 'A continuación, a las $time: tu prioridad.';
  }

  @override
  String get dailyOsNextBriefingNoPlan =>
      'Todavía no hay un plan para este día. Un breve check‑in creará uno.';

  @override
  String get dailyOsNextBriefingNothingLeft =>
      'No queda nada más planificado para hoy.';

  @override
  String dailyOsNextBriefingOverCaption(String duration) {
    return '$duration de más';
  }

  @override
  String dailyOsNextBriefingPlannedCaption(String duration) {
    return '$duration planificado';
  }

  @override
  String get dailyOsNextBriefingPlayTooltip => 'Escuchar tu día';

  @override
  String get dailyOsNextBriefingStopTooltip => 'Detener el resumen';

  @override
  String dailyOsNextBriefingTrackedCaption(String duration) {
    return '$duration registrado';
  }

  @override
  String get dailyOsNextCaptureRecordingSavedStatus => 'Grabación guardada';

  @override
  String get dailyOsNextCapturesPanelTitle => 'Capturas';

  @override
  String get dailyOsNextCategoryFilterAll => 'Todas las categorías';

  @override
  String get dailyOsNextDayAgentStatusAttention => 'Necesita atención';

  @override
  String get dailyOsNextDayAgentStatusDayClosed => 'Día cerrado';

  @override
  String get dailyOsNextDayAgentStatusWorking => 'Planificando…';

  @override
  String dailyOsNextDayAgentTokensToday(int tokens) {
    return '$tokens tokens usados en planificar este día';
  }

  @override
  String get dailyOsNextDayBack => 'Atrás';

  @override
  String get dailyOsNextDayDeleteDialogBody =>
      'Los bloques planificados para este día se eliminarán. Tus capturas y sus grabaciones de audio se quedan en tu diario.';

  @override
  String get dailyOsNextDayDeleteDialogCancel => 'Cancelar';

  @override
  String get dailyOsNextDayDeleteDialogConfirm => 'Eliminar';

  @override
  String get dailyOsNextDayDeleteDialogTitle => '¿Eliminar este plan?';

  @override
  String get dailyOsNextDayMenuDeletePlan => 'Eliminar plan';

  @override
  String get dailyOsNextDayMenuSettings => 'Ajustes de Daily OS';

  @override
  String get dailyOsNextDayMoreTooltip => 'Más';

  @override
  String dailyOsNextDayOverline(String lead, String detail) {
    return '$lead · $detail';
  }

  @override
  String get dailyOsNextDayRelationToday => 'Hoy';

  @override
  String get dailyOsNextDayRelationTomorrow => 'Mañana';

  @override
  String get dailyOsNextDayRelationYesterday => 'Ayer';

  @override
  String get dailyOsNextDayTitle => 'Tu día';

  @override
  String get dailyOsNextDayWhyChipLabel => 'Por qué';

  @override
  String get dailyOsNextDraftingRetry => 'Intentar de nuevo';

  @override
  String get dailyOsNextEditTitleHint => 'Editar título';

  @override
  String get dailyOsNextGenericError =>
      'Algo salió mal. Inténtalo de nuevo en un momento.';

  @override
  String dailyOsNextKnowledgeNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cosas que noté — revisar',
      one: '1 cosa que noté — revisar',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapAfternoon => 'Tarde';

  @override
  String get dailyOsNextMapEarlier => 'Entrada anterior';

  @override
  String get dailyOsNextMapEmpty => 'No se registró nada este día.';

  @override
  String get dailyOsNextMapEvening => 'Noche';

  @override
  String get dailyOsNextMapHours => 'Horas del día';

  @override
  String get dailyOsNextMapLater => 'Entrada posterior';

  @override
  String get dailyOsNextMapMorning => 'Mañana';

  @override
  String get dailyOsNextMapNoPosition => 'Sin ubicación guardada';

  @override
  String dailyOsNextMapNoPositionBetween(String before, String after) {
    return 'Sin ubicación guardada · $before–$after';
  }

  @override
  String get dailyOsNextMapOpenEntry => 'Abrir entrada';

  @override
  String get dailyOsNextMapRemovePlace => 'Quitar ubicación';

  @override
  String get dailyOsNextMapRemovePlaceFailed =>
      'No se pudo quitar la ubicación — inténtalo de nuevo';

  @override
  String get dailyOsNextMapRemovePlaceMessage =>
      'La entrada se queda. Su ubicación se elimina en todos tus dispositivos y no se puede recuperar.';

  @override
  String dailyOsNextMapRemovePlaceOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count entradas más de este día se hicieron aquí y conservan su ubicación.',
      one: '1 entrada más de este día se hizo aquí y conserva su ubicación.',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapRemovePlaceTitle => '¿Quitar esta ubicación?';

  @override
  String get dailyOsNextMapRoughPosition =>
      'Solo hay una ubicación aproximada guardada';

  @override
  String get dailyOsNextMapTwoFingers => 'Mueve el mapa con dos dedos';

  @override
  String get dailyOsNextMapWholeDay => 'Todo el día';

  @override
  String get dailyOsNextPlanViewActivity => 'Actividad';

  @override
  String get dailyOsNextPlanViewAgenda => 'Agenda';

  @override
  String get dailyOsNextPlanViewDay => 'Día';

  @override
  String get dailyOsNextPlanViewMap => 'Mapa';

  @override
  String get dailyOsNextRefineDiffDropped => 'Descartado';

  @override
  String get dailyOsNextRefineDiffNewTask => 'Nueva tarea';

  @override
  String get dailyOsNextRenameFailed =>
      'No se pudo renombrar: inténtalo de nuevo.';

  @override
  String get dailyOsNextTimelineActual => 'Real';

  @override
  String get dailyOsNextTimelineArrange => 'Organizar bloques';

  @override
  String get dailyOsNextTimelineArrangeShort => 'Ordenar';

  @override
  String get dailyOsNextTimelineBothLanes => 'Ambos carriles';

  @override
  String get dailyOsNextTimelineOneLane => 'Un carril';

  @override
  String get dailyOsNextTimelinePlanned => 'Plan';

  @override
  String dailyOsNextTimelineSessionOf(int index, int total) {
    return 'Sesión $index de $total';
  }

  @override
  String get dailyOsNextTimelineShowBoth => 'Mostrar plan y real juntos';

  @override
  String get dailyOsNextTimelineShowPaged => 'Mostrar plan y real deslizable';

  @override
  String get dailyOsNextTimelineTracked => 'registrado';

  @override
  String dailyOsNextTimeSpentEarlierSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones anteriores',
      one: '1 sesión anterior',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextTimeSpentShowLess => 'Mostrar menos';

  @override
  String dailyOsNextTimeSpentSummary(String duration, int completedCount) {
    String _temp0 = intl.Intl.pluralLogic(
      completedCount,
      locale: localeName,
      other: '$completedCount tareas completadas',
      one: '1 tarea completada',
    );
    return '$duration · $_temp0';
  }

  @override
  String get dailyOsNextTimeSpentTitle => 'Hoy hasta ahora';

  @override
  String get dailyOsNextWeekStripNextWeek => 'Semana siguiente';

  @override
  String get dailyOsNextWeekStripPreviousWeek => 'Semana anterior';

  @override
  String dailyOsNextWeekStripSelectDay(String date) {
    return 'Seleccionar $date';
  }

  @override
  String dailyOsPlanCardChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios en el plan',
      one: '1 cambio en el plan',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardDay(String day) {
    return 'Plan para $day';
  }

  @override
  String get dailyOsPlanCardDiscard => 'Descartar';

  @override
  String dailyOsPlanCardDiscardChange(String title) {
    return 'Descartar el cambio de $title';
  }

  @override
  String get dailyOsPlanCardDiscarded => 'Descartado';

  @override
  String dailyOsPlanCardFill(String range) {
    return 'Llenar $range';
  }

  @override
  String get dailyOsPlanCardKeep => 'Dejar como borrador';

  @override
  String get dailyOsPlanCardKept => 'Borrador conservado';

  @override
  String dailyOsPlanCardLeftOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas que vencen quedan sin planificar',
      one: '1 tarea que vence queda sin planificar',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardNothing => 'Nada que guardar';

  @override
  String get dailyOsPlanCardNotSaved => 'Sin guardar';

  @override
  String dailyOsPlanCardOpenDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas que vencen no tienen hueco',
      one: '1 tarea que vence no tiene hueco',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardPutBack => 'Volver a poner';

  @override
  String dailyOsPlanCardPutBackNamed(String title) {
    return 'Volver a poner $title';
  }

  @override
  String dailyOsPlanCardRemove(String title) {
    return 'Quitar $title';
  }

  @override
  String get dailyOsPlanCardReplaced =>
      'Sustituido por un borrador más reciente';

  @override
  String get dailyOsPlanCardReview => 'Revisar';

  @override
  String dailyOsPlanCardSaveBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar $count bloques',
      one: 'Guardar 1 bloque',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar $count cambios',
      one: 'Guardar 1 cambio',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bloques guardados',
      one: '1 bloque guardado',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios guardados',
      one: '1 cambio guardado',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveLeaveOpen(int count, int open) {
    return 'Guardar $count y dejar $open sin planificar';
  }

  @override
  String get dailyOsPlanCardTimeSuggested => 'Hora sugerida';

  @override
  String get dailyOsPlanCardToday => 'Plan de hoy';

  @override
  String get dailyOsPlanCardWaiting => 'Borrador sin guardar';

  @override
  String dailyOsPlanChangeFrom(String time) {
    return 'Desde las $time';
  }

  @override
  String dailyOsPlannerBriefingDue(int done, int total) {
    return '$done de $total con vencimiento hechas';
  }

  @override
  String dailyOsPlannerBriefingFirst(String time, String title) {
    return 'Primero a las $time: $title.';
  }

  @override
  String dailyOsPlannerBriefingGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objetivos cumplidos',
      one: '1 objetivo cumplido',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingLeaving(String time) {
    return 'Salida a las $time';
  }

  @override
  String dailyOsPlannerBriefingNow(String title, String time) {
    return 'Ahora: $title, hasta las $time.';
  }

  @override
  String get dailyOsPlannerChatClose => 'Cerrar el chat';

  @override
  String get dailyOsPlannerChatEmpty =>
      'Dime qué debe tener este día. Prepararé el plan a tu lado y lo cambiaré mientras hablamos.';

  @override
  String get dailyOsPlannerChatFailedInactive =>
      'El planificador de este día no está en marcha. Abre sus detalles arriba para reanudarlo o eliminarlo.';

  @override
  String get dailyOsPlannerChatFailedNoAnswer =>
      'El planificador no terminó su respuesta. Vuelve a intentarlo o pide menos de una vez.';

  @override
  String get dailyOsPlannerChatFailedNoChat =>
      'Este día pasado no tiene su propio chat, así que no se puede cambiar aquí.';

  @override
  String get dailyOsPlannerChatFailedNoModel =>
      'No hay ningún modelo de IA configurado para el planificador. Elige uno en Ajustes.';

  @override
  String get dailyOsPlannerChatHint => '¿Qué quieres sacar adelante?';

  @override
  String get dailyOsPlannerChatOpen => 'Planifica';

  @override
  String get dailyOsPlannerChatProposed => 'Cambios propuestos';

  @override
  String get dailyOsPlannerChatReadAloud => 'Leer la respuesta en voz alta';

  @override
  String get dailyOsPlannerChatSending => 'Planificando…';

  @override
  String get dailyOsPlannerChatTitle => 'Planificador';

  @override
  String dailyOsPlannerGoalAskAfter(String item, String block) {
    return '¿Añado $item después de $block?';
  }

  @override
  String dailyOsPlannerGoalAskAt(String item, String time) {
    return '¿Añado $item a las $time?';
  }

  @override
  String dailyOsPlannerGoalBehind(String title) {
    return '$title va con retraso.';
  }

  @override
  String dailyOsPlannerGoalBehindCount(String title, String count) {
    return '$title va con retraso, $count.';
  }

  @override
  String get dailyOsPlannerGoalNoRoom => 'Hoy ya no queda sitio para eso.';

  @override
  String dailyOsPlannerMissedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tareas planificadas no tienen tiempo registrado. ¿Dónde las ponemos?',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerMissedOne(String title, String time) {
    return '$title estaba previsto para las $time y no tiene tiempo registrado. ¿Dónde lo ponemos?';
  }

  @override
  String get dailyOsPlannerOpenerAsk =>
      '¿Tienes citas fijas antes de que planifique el día?';

  @override
  String get dailyOsPlannerOpenerAskChange => '¿Qué debería cambiar?';

  @override
  String get dailyOsPlannerOpenerAskLeaving =>
      '¿Tienes que irte a una hora fija?';

  @override
  String get dailyOsPlannerOpenerAskWithDue =>
      'Las planifico primero. ¿Tienes citas fijas?';

  @override
  String dailyOsPlannerOpenerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas vencen este día:',
      one: 'Una tarea vence este día:',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerOpenerFull(String planned) {
    return 'Tiempo previsto: $planned. El día está lleno.';
  }

  @override
  String dailyOsPlannerOpenerLeaving(String planned, String time) {
    return 'Tiempo previsto: $planned. Te vas a las $time.';
  }

  @override
  String dailyOsPlannerOpenerMore(int count) {
    return 'y $count más';
  }

  @override
  String dailyOsPlannerOpenerOver(String planned, String over) {
    return 'Tiempo previsto: $planned, $over más de lo que cabe en el día.';
  }

  @override
  String get dailyOsPlannerOpenerPlanIt => 'Sin citas fijas, planifica mi día';

  @override
  String dailyOsPlannerOpenerPlanned(String planned, String free) {
    return 'Tiempo previsto: $planned. Tiempo libre: $free.';
  }

  @override
  String get dailyOsPlannerReplyAddIt => 'Sí, añádelo';

  @override
  String get dailyOsPlannerReplyDone => '¿Qué he hecho hoy?';

  @override
  String get dailyOsPlannerReplyLeave => 'Tengo que irme a las…';

  @override
  String get dailyOsPlannerReplyNotToday => 'Hoy no';

  @override
  String get dailyOsPlannerReplyReplan => 'Replanifica el resto del día';

  @override
  String get dailyOsPlannerReplyTooMuch => 'Es demasiado para un solo día';

  @override
  String dailyOsPlannerSayAddAfter(String item, String block) {
    return 'Añade $item después de $block';
  }

  @override
  String dailyOsPlannerSayAddAt(String item, String time) {
    return 'Añade $item a las $time';
  }

  @override
  String get dailyOsPlannerTaskProposalCreate => 'Crear tarea';

  @override
  String get dailyOsPlannerTaskProposalSkip => 'Omitir';

  @override
  String get dailyOsSettingsChooseModelDescription =>
      'Anula solo el modelo de razonamiento del planificador.';

  @override
  String get dailyOsSettingsChooseModelTitle => 'Elegir anulación de modelo';

  @override
  String get dailyOsSettingsChooseProfileDescription =>
      'Anula el perfil de inferencia completo para este planificador.';

  @override
  String get dailyOsSettingsChooseProfileTitle => 'Elegir perfil de Daily OS';

  @override
  String get dailyOsSettingsDataDisclosure =>
      'Daily OS envía las tareas, capturas, planes, preferencias aprendidas y demás contexto de planificación recopilado al proveedor seleccionado para procesarlo.';

  @override
  String get dailyOsSettingsDefaultProfileDescription =>
      'Daily OS lo usa salvo que la instancia del planificador tenga una anulación.';

  @override
  String get dailyOsSettingsDefaultProfileMissing => 'Elige un perfil';

  @override
  String get dailyOsSettingsDefaultRestored =>
      'Valor predeterminado de Daily OS restaurado';

  @override
  String get dailyOsSettingsDirectOverrideActive =>
      'La anulación directa del modelo está activa.';

  @override
  String get dailyOsSettingsInferenceTitle =>
      'Perfil de inferencia predeterminado';

  @override
  String get dailyOsSettingsInstanceCurrentSetup =>
      'Configuración actual del planificador';

  @override
  String get dailyOsSettingsInstanceOverrideDescription =>
      'Usa el perfil predeterminado de Daily OS, elige una anulación de perfil o anula solo el modelo de razonamiento de este planificador.';

  @override
  String get dailyOsSettingsInstanceOverrideTitle => 'Inferencia de Daily OS';

  @override
  String get dailyOsSettingsLocalDisclosure =>
      'El punto de conexión seleccionado está en este dispositivo.';

  @override
  String get dailyOsSettingsMapPrecise => 'Ocultar ubicaciones imprecisas';

  @override
  String get dailyOsSettingsMapPreciseDescription =>
      'En los días con ubicaciones precisas, la pestaña Mapa omite las que pueden desviarse más de 100 m. Los días sin ninguna precisa las conservan todas.';

  @override
  String dailyOsSettingsModelChanged(String model) {
    return 'Daily OS ahora usa $model';
  }

  @override
  String get dailyOsSettingsNameNudgeAction => 'Añadir nombre';

  @override
  String get dailyOsSettingsNameNudgeBody =>
      'Añadir un nombre preferido hace los check-ins más personales. Puedes seguir planificando sin él.';

  @override
  String get dailyOsSettingsNameNudgeTitle =>
      '¿Cómo quieres que te llame Daily OS?';

  @override
  String dailyOsSettingsProfileChanged(String profile) {
    return 'Daily OS ahora usa $profile';
  }

  @override
  String get dailyOsSettingsProfileOverrideActive =>
      'Anulación de perfil activa';

  @override
  String dailyOsSettingsRemoteDisclosure(String provider, String host) {
    return 'Daily OS envía el contexto de planificación recopilado a $provider en $host para su procesamiento remoto.';
  }

  @override
  String get dailyOsSettingsSetupAction => 'Configurar Daily OS';

  @override
  String get dailyOsSettingsSetupRequiredBody =>
      'Daily OS necesita que elijas un proveedor antes de procesar tu contexto de planificación.';

  @override
  String get dailyOsSettingsSetupRequiredTitle =>
      'Elige un perfil de inferencia';

  @override
  String get dailyOsSettingsSubtitle =>
      'Elige cómo te llama Daily OS y qué perfil de inferencia planifica tus días.';

  @override
  String get dailyOsSettingsTitle => 'Daily OS';

  @override
  String get dailyOsSettingsTreeSubtitle =>
      'Planificación, personalización y proveedor de IA';

  @override
  String get dailyOsSettingsUseDefault =>
      'Usar valor predeterminado de Daily OS';

  @override
  String get dailyOsSettingsUseDefaultDescription =>
      'Sigue el perfil elegido en los ajustes de Daily OS.';

  @override
  String get dailyOsTodayButton => 'Hoy';

  @override
  String get dashboardActiveLabel => 'Activo';

  @override
  String get dashboardActiveSwitchDescription =>
      'Se muestra en la lista de paneles';

  @override
  String get dashboardAddChartsTitle => 'Gráficos';

  @override
  String get dashboardAddHabitButton => 'Hábitos';

  @override
  String get dashboardAddHabitTitle => 'Gráficos de hábitos';

  @override
  String get dashboardAddHealthButton => 'Salud';

  @override
  String get dashboardAddHealthTitle => 'Gráficos de salud';

  @override
  String get dashboardAddMeasurementButton => 'Mediciones';

  @override
  String get dashboardAddMeasurementTitle => 'Añadir gráficos de medición';

  @override
  String get dashboardAddMeasurementTooltip => 'Añadir medición';

  @override
  String get dashboardAddSurveyButton => 'Encuestas';

  @override
  String get dashboardAddSurveyTitle => 'Gráficos de encuesta';

  @override
  String get dashboardAddWorkoutButton => 'Entrenamientos';

  @override
  String get dashboardAddWorkoutTitle => 'Gráficos de entrenamiento';

  @override
  String get dashboardAggregationApplyImmediately =>
      'Elige un resumen. Los cambios se aplican al instante.';

  @override
  String get dashboardAggregationDailyAverage => 'Promedio diario';

  @override
  String get dashboardAggregationDailyMax => 'Máximo diario';

  @override
  String get dashboardAggregationDailyTotal => 'Total diario';

  @override
  String get dashboardAggregationHourlyTotal => 'Total por hora';

  @override
  String get dashboardAggregationLabel => 'Tipo de agregación:';

  @override
  String get dashboardAggregationTitle => 'Tipo de agregación';

  @override
  String get dashboardAvailableChartsDescription =>
      'Elige un tipo, selecciona uno o más gráficos y añádelos.';

  @override
  String get dashboardAvailableChartsTitle => 'Añadir gráficos por tipo';

  @override
  String get dashboardCategoryLabel => 'Categoría';

  @override
  String get dashboardChartNoData => 'Sin datos en este rango';

  @override
  String get dashboardConfigurationDescription =>
      'Guarda el panel y copia su configuración JSON.';

  @override
  String get dashboardConfigurationTitle => 'Exportar configuración';

  @override
  String get dashboardCopyHint => 'Guardar y copiar la configuración del panel';

  @override
  String get dashboardCopyLabel => 'Guardar y copiar JSON';

  @override
  String get dashboardCurrentChartsDescription =>
      'Arrastra para reordenar. En los gráficos de medición puedes cambiar la agregación.';

  @override
  String get dashboardCurrentChartsTitle => 'Gráficos de este panel';

  @override
  String get dashboardDeleteConfirm => 'Sí, borrar este panel';

  @override
  String get dashboardDeleteHint => 'Borrar panel';

  @override
  String get dashboardDeleteQuestion => '¿Quieres borrar este panel?';

  @override
  String get dashboardDescriptionLabel => 'Descripción (opcional)';

  @override
  String get dashboardEditAggregationLabel => 'Editar agregación';

  @override
  String get dashboardHealthBloodPressure => 'Presión arterial';

  @override
  String get dashboardHealthDiastolic => 'Diastólica';

  @override
  String get dashboardHealthSystolic => 'Sistólica';

  @override
  String dashboardMeasurementAddButtonWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count gráficos',
      one: 'Añadir 1 gráfico',
    );
    return '$_temp0';
  }

  @override
  String dashboardMeasurementAggregationFor(String name) {
    return 'Modo de gráfico para $name';
  }

  @override
  String get dashboardMeasurementAggregationHelp =>
      'Selecciona gráficos de medición. Ajusta el modo de gráfico en las filas seleccionadas antes de añadirlos.';

  @override
  String get dashboardNameLabel => 'Nombre del panel';

  @override
  String get dashboardNoChartsAdded => 'Aún no hay gráficos. Añade uno abajo.';

  @override
  String get dashboardNoHabitsForCharts =>
      'Crea primero un hábito para añadir gráficos de hábitos.';

  @override
  String get dashboardNoMeasurablesForCharts =>
      'Crea primero un valor medible para añadir gráficos de medición.';

  @override
  String get dashboardNotFound => 'Panel no encontrado';

  @override
  String get dashboardPrivateLabel => 'Privado';

  @override
  String get dashboardRemoveChartLabel => 'Quitar gráfico';

  @override
  String get dashboardReorderChartLabel => 'Reordenar gráfico';

  @override
  String get dashboardTakeSurveyTooltip => 'Responder encuesta';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'valorado como $verdict';
  }

  @override
  String get defaultLanguage => 'Idioma predeterminado';

  @override
  String get deleteButton => 'Eliminar';

  @override
  String get deleteDeviceLabel => 'Quitar de la sincronización';

  @override
  String get demoAiNudgeBody =>
      'El mundo de demostración incluye proveedores de IA ficticios, así que las acciones de IA no pueden ejecutarse de verdad aquí. Conecta tu propia cuenta de IA para usar IA real dentro de la demostración. Tu clave se queda en este mundo de demostración salvo que la copies al salir.';

  @override
  String get demoAiNudgeCancel => 'Ahora no';

  @override
  String get demoAiNudgeConfirm => 'Configurar IA real';

  @override
  String get demoAiNudgeTitle => 'La IA de la demostración es de mentira';

  @override
  String get demoAiSetupSuccessBody =>
      'Este mundo de demostración ahora usa tu cuenta de IA real. Tu clave se queda aquí salvo que la copies al salir.';

  @override
  String get demoAiSetupSuccessTitle => 'La IA real está activa';

  @override
  String get demoBannerExit => 'Salir';

  @override
  String get demoBannerLabel => 'Mundo demo';

  @override
  String get demoBannerSubtitle => 'Tu diario permanece intacto';

  @override
  String get demoCopyBody =>
      'Elige las tareas y entradas que quieres copiar a tu diario.';

  @override
  String get demoCopyConfirm => 'Copiar y salir';

  @override
  String get demoCopyFailedToast =>
      'No se pudo copiar tu trabajo de la demo — todo sigue en el mundo demo, así que puedes intentarlo de nuevo.';

  @override
  String get demoCopyProgress => 'Copiando tu trabajo…';

  @override
  String get demoCopySectionAiSetup => 'Configuración de IA';

  @override
  String get demoCopySectionEntries => 'Entradas del diario';

  @override
  String get demoCopySectionTasks => 'Tareas';

  @override
  String get demoCopySelectAll => 'Seleccionar todo';

  @override
  String get demoCopyTitle => 'Llevarme mi trabajo';

  @override
  String demoCopyToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos copiados a tu diario',
      one: '1 elemento copiado a tu diario',
    );
    return '$_temp0';
  }

  @override
  String get demoDeleteFailedToast =>
      'No se pudieron borrar los datos de la demo — inténtalo de nuevo.';

  @override
  String get demoEnterFailedToast =>
      'No se pudo abrir el mundo de demostración — inténtalo de nuevo.';

  @override
  String get demoEnteringProgress => 'Preparando el mundo de demostración…';

  @override
  String get demoExitCandidatesError =>
      'No se pudo comprobar tu trabajo para copiar. Aun así puedes salir de la demo.';

  @override
  String get demoExitConfirm => 'Salir de la demo';

  @override
  String get demoExitFailedToast =>
      'No se pudo salir de la demo — inténtalo de nuevo.';

  @override
  String get demoExitSheetBody =>
      'Tu mundo de demostración queda guardado — puedes volver cuando quieras.';

  @override
  String get demoExitSheetTitle => '¿Salir de la demo?';

  @override
  String get demoExitTakeWork => 'Llevarme mi trabajo…';

  @override
  String demoMediaDownloadCount(int completed, int total) {
    return '$completed de $total';
  }

  @override
  String get demoMediaDownloadProgress =>
      'Descargando imágenes de demostración';

  @override
  String get demoMediaDownloadRetry =>
      'No se pudieron descargar algunas imágenes de demostración. Se reintentará la próxima vez.';

  @override
  String demoMediaPromptDownload(String size) {
    return 'Descargar ($size)';
  }

  @override
  String demoMediaPromptMessage(String size) {
    return 'La demo incluye fotos de ejemplo, una descarga de $size. Puedes explorarla sin ellas: unas vistas previas difuminadas ocupan su lugar.';
  }

  @override
  String get demoMediaPromptSkip => 'Continuar sin fotos';

  @override
  String get demoMediaPromptTitle => '¿Descargar las fotos de la demo?';

  @override
  String get demoOnboardingExplore => 'Explorar con datos de ejemplo';

  @override
  String get demoSettingsDeleteConfirm =>
      '¿Eliminar el mundo de demostración y todos sus datos?';

  @override
  String get demoSettingsDeleteTitle => 'Eliminar datos de la demo';

  @override
  String get demoSettingsDeleteToast => 'Datos de la demo eliminados';

  @override
  String get demoSettingsExitTitle => 'Salir de la demo';

  @override
  String get demoSettingsHealthImportUnavailable =>
      'La importación de datos de salud no está disponible en el mundo de demostración';

  @override
  String get demoSettingsInsideSubtitle =>
      'Una colonia de pingüinos con tareas, hábitos y proyectos, y un viaje alrededor de la Tierra para sobrevolar';

  @override
  String get demoSettingsRealAiActiveSubtitle =>
      'La IA real está configurada en este mundo de demostración';

  @override
  String get demoSettingsRealAiSubtitle =>
      'Usa tu propia cuenta de IA dentro del mundo de demostración';

  @override
  String get demoSettingsRealAiTitle => 'Activar IA real en la demostración';

  @override
  String get demoSettingsResetConfirm =>
      '¿Restablecer el mundo de demostración? Todos tus cambios allí se perderán.';

  @override
  String get demoSettingsResetTitle => 'Restablecer datos de la demo';

  @override
  String get demoSettingsResumeTitle => 'Volver al mundo de demostración';

  @override
  String get demoSettingsSyncUnavailable =>
      'La sincronización no está disponible en el mundo de demostración';

  @override
  String get demoSettingsTrySubtitle =>
      'Explora Lotti con datos de ejemplo — tu diario permanece intacto';

  @override
  String get demoSettingsTryTitle => 'Probar el mundo de demostración';

  @override
  String get demoTryButton => 'Probar la demo';

  @override
  String get designPromptGenerationCardTitle => 'Prompt de diseño';

  @override
  String get designSystemActionVariantTitle => 'Con acción';

  @override
  String get designSystemActivatedLabel => 'Activa';

  @override
  String get designSystemAvatarAwayLabel => 'Ausente';

  @override
  String get designSystemAvatarBusyLabel => 'Ocupado';

  @override
  String get designSystemAvatarConnectedLabel => 'Conectado';

  @override
  String get designSystemAvatarEnabledLabel => 'Habilitado';

  @override
  String get designSystemAvatarSizeMatrixTitle => 'Matriz de tamaños';

  @override
  String get designSystemAvatarStatusMatrixTitle => 'Matriz de estados';

  @override
  String get designSystemBackLabel => 'Atrás';

  @override
  String get designSystemBreadcrumbCurrentLabel => 'Ruta de navegación actual';

  @override
  String get designSystemBreadcrumbDesignSystemLabel => 'Sistema de diseño';

  @override
  String get designSystemBreadcrumbHomeLabel => 'Inicio';

  @override
  String get designSystemBreadcrumbMobileLabel => 'Móvil';

  @override
  String get designSystemBreadcrumbProjectsLabel => 'Proyectos';

  @override
  String get designSystemBreadcrumbSampleLabel => 'Ruta de navegación';

  @override
  String get designSystemBreadcrumbTrailTitle => 'Ruta de breadcrumbs';

  @override
  String get designSystemCalendarPickerLabel => 'Selector de calendario';

  @override
  String get designSystemCalendarViewsTitle => 'Vistas del calendario';

  @override
  String get designSystemCalloutInfoSample =>
      'Un tono informativo: el borde y el icono llevan el color, el mensaje mantiene el contraste alto.';

  @override
  String get designSystemCaptionDescriptionSample =>
      'Eliminar a todos los usuarios ha despublicado este proyecto. Añade usuarios para volver a publicar.';

  @override
  String get designSystemCaptionIconLeftLabel => 'Icono a la izquierda';

  @override
  String get designSystemCaptionIconTopLabel => 'Icono arriba';

  @override
  String get designSystemCaptionNoIconLabel => 'Sin icono';

  @override
  String get designSystemCaptionTitleSample => 'Título';

  @override
  String get designSystemCaptionVariantsTitle => 'Variantes de caption';

  @override
  String get designSystemCaptionWithActionsLabel => 'Con acciones';

  @override
  String get designSystemCaptionWithoutActionsLabel => 'Sin acciones';

  @override
  String get designSystemChatInputBusyLabel => 'Esperando una respuesta';

  @override
  String get designSystemChatInputBusySample => 'Respondiendo…';

  @override
  String get designSystemChatInputDraftSample =>
      'Esta tarde, de dos a cinco, quiero ir en tren a Berlín y terminar por el camino las diapositivas del lunes. Planifícalo para tener la declaración hecha antes de salir.';

  @override
  String get designSystemChatInputErrorLabel => 'No se envió';

  @override
  String get designSystemChatInputErrorSample =>
      'No se envió. Tus palabras siguen aquí.';

  @override
  String get designSystemChatInputHelperSample =>
      'Escribe @ para nombrar una categoría';

  @override
  String get designSystemChatInputHintSample => 'Pregunta lo que sea…';

  @override
  String get designSystemChatInputIdleLabel => 'En reposo';

  @override
  String get designSystemChatInputMentionDraftSample =>
      'Qué está atrasado en @T';

  @override
  String get designSystemChatInputMentionLabel => 'Nombrar una categoría con @';

  @override
  String get designSystemChatInputMentionWoodworking => 'Trabajo en madera';

  @override
  String get designSystemChatInputMentionWork => 'Trabajo';

  @override
  String get designSystemChatInputMentionWorkshop => 'Taller por preparar';

  @override
  String get designSystemChatInputPartialSample =>
      'Esta tarde, de dos a cinco, quiero';

  @override
  String get designSystemChatInputProofreadLabel => 'Dicho: léelo y envíalo';

  @override
  String get designSystemChatInputRecordingLabel => 'Grabando';

  @override
  String get designSystemChatInputStatesTitle =>
      'Estados de la entrada de chat';

  @override
  String get designSystemChatInputTranscribingLabel => 'Transcribiendo';

  @override
  String get designSystemCheckboxLabel => 'Casilla de verificación';

  @override
  String get designSystemContextMenuDeleteLabel => 'Eliminar';

  @override
  String get designSystemContextMenuVariantsTitle =>
      'Variantes de menú contextual';

  @override
  String get designSystemCountdownVariantTitle => 'Con cuenta regresiva';

  @override
  String get designSystemDateCardsTitle => 'Tarjetas de fecha';

  @override
  String get designSystemDefaultLabel => 'Predeterminado';

  @override
  String get designSystemDisabledLabel => 'Desactivado';

  @override
  String get designSystemDividerLabelText => 'Etiqueta del separador';

  @override
  String get designSystemDropdownComboboxTitle => 'Cuadro combinado';

  @override
  String get designSystemDropdownFieldLabel => 'Etiqueta';

  @override
  String get designSystemDropdownInputLabel => 'Entrada';

  @override
  String get designSystemDropdownListTitle => 'Lista desplegable';

  @override
  String get designSystemDropdownMultiselectInputLabel => 'Selecciona equipos';

  @override
  String get designSystemDropdownMultiselectTitle => 'Selección múltiple';

  @override
  String get designSystemDropdownOptionAnalytics => 'Analítica';

  @override
  String get designSystemDropdownOptionBackend => 'Backend';

  @override
  String get designSystemDropdownOptionDesign => 'Diseño';

  @override
  String get designSystemDropdownOptionFrontend => 'Frontend';

  @override
  String get designSystemDropdownOptionGrowth => 'Crecimiento';

  @override
  String get designSystemDropdownOptionMobile => 'Móvil';

  @override
  String get designSystemDropdownOptionQa => 'QA';

  @override
  String get designSystemErrorLabel => 'Error';

  @override
  String get designSystemFileUploadClickLabel => 'Haz clic para subir';

  @override
  String get designSystemFileUploadCompleteLabel => 'Completado';

  @override
  String get designSystemFileUploadDefaultLabel => 'Predeterminado';

  @override
  String get designSystemFileUploadDragLabel => 'o arrastra y suelta';

  @override
  String get designSystemFileUploadDropZoneSectionTitle => 'Zona de subida';

  @override
  String get designSystemFileUploadErrorLabel => 'Error';

  @override
  String get designSystemFileUploadFailedText => 'Error al subir';

  @override
  String get designSystemFileUploadHintText =>
      'SVG, PNG, JPG o GIF (máx. 800×400px)';

  @override
  String get designSystemFileUploadHoverLabel => 'Al pasar';

  @override
  String get designSystemFileUploadItemSectionTitle => 'Elementos de archivo';

  @override
  String get designSystemFileUploadRetryLabel => 'Reintentar';

  @override
  String get designSystemFileUploadUploadingLabel => 'Subiendo';

  @override
  String get designSystemFilledLabel => 'Relleno';

  @override
  String get designSystemHeaderApiDocumentationLabel => 'Documentación de API';

  @override
  String get designSystemHeaderBackActionLabel => 'Atrás';

  @override
  String get designSystemHeaderDesktopSectionTitle => 'Escritorio';

  @override
  String get designSystemHeaderHelpActionLabel => 'Ayuda';

  @override
  String get designSystemHeaderMobileSectionTitle => 'Móvil';

  @override
  String get designSystemHeaderNotificationsActionLabel => 'Notificaciones';

  @override
  String get designSystemHeaderSearchActionLabel => 'Buscar';

  @override
  String get designSystemHorizontalLabel => 'Horizontal';

  @override
  String get designSystemHoverLabel => 'Al pasar';

  @override
  String get designSystemInfoLabel => 'Información';

  @override
  String get designSystemInputErrorSample => 'Este campo es obligatorio';

  @override
  String get designSystemInputHelperSample => 'Introduce tu nombre';

  @override
  String get designSystemInputHintSample => 'Marcador...';

  @override
  String get designSystemInputLabelSample => 'Etiqueta';

  @override
  String get designSystemInputVariantsTitle => 'Variantes de campo de entrada';

  @override
  String get designSystemInputWithErrorLabel => 'Con error';

  @override
  String get designSystemInputWithHelperLabel => 'Con texto de ayuda';

  @override
  String get designSystemInputWithIconsLabel => 'Con iconos';

  @override
  String get designSystemListItemActivatedLabel => 'Activado';

  @override
  String get designSystemListItemOneLineLabel => 'Una línea';

  @override
  String get designSystemListItemSubtitleSample => 'Subtítulo';

  @override
  String get designSystemListItemTitleSample => 'Título';

  @override
  String get designSystemListItemTwoLinesLabel => 'Dos líneas';

  @override
  String get designSystemListItemVariantsTitle =>
      'Variantes de elemento de lista';

  @override
  String get designSystemListItemWithDividerLabel => 'Con separador';

  @override
  String get designSystemMediumLabel => 'Mediano';

  @override
  String designSystemMyDailyDurationHoursMinutesCompact(
    int hours,
    int minutes,
  ) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get designSystemNavigationCollapsedLabel => 'Contraída';

  @override
  String get designSystemNavigationDailyFilterSectionTitle => 'Filtro diario';

  @override
  String get designSystemNavigationExpandedLabel => 'Expandida';

  @override
  String get designSystemNavigationFilterByBlockLabel => 'Filtrar por bloque';

  @override
  String get designSystemNavigationHikingLabel => 'Senderismo';

  @override
  String get designSystemNavigationHolidayLabel => 'Vacaciones';

  @override
  String get designSystemNavigationInsightsLabel => 'Paneles';

  @override
  String get designSystemNavigationLottiTasksLabel => 'Tareas de Lotti';

  @override
  String get designSystemNavigationMyDailyLabel => 'Mi día';

  @override
  String get designSystemNavigationNewLabel => 'Nuevo';

  @override
  String get designSystemNavigationPlaceholderLabel => 'Marcador de posición';

  @override
  String get designSystemNavigationSidebarSectionTitle =>
      'Variantes de barra lateral';

  @override
  String get designSystemNavigationSubComponentsSectionTitle =>
      'Subcomponentes';

  @override
  String get designSystemNavigationTabBarSectionTitle =>
      'Variantes de barra de pestañas';

  @override
  String get designSystemPressedLabel => 'Pulsada';

  @override
  String get designSystemProgressBarChunkyLabel => 'Segmentada';

  @override
  String get designSystemProgressBarLabelAndPercentageLabel =>
      'Etiqueta + porcentaje';

  @override
  String get designSystemProgressBarLabelOnlyLabel => 'Solo etiqueta';

  @override
  String get designSystemProgressBarOffLabel => 'Apagada';

  @override
  String get designSystemProgressBarPercentageOnlyLabel => 'Porcentaje';

  @override
  String get designSystemProgressBarQuestBarLabel => 'Barra de misión';

  @override
  String get designSystemProgressBarQuestLabel => 'Etiqueta de mega premio';

  @override
  String get designSystemProgressBarSampleLabel =>
      'Etiqueta de barra de progreso';

  @override
  String get designSystemRadioButtonLabel => 'Botón de radio';

  @override
  String get designSystemScrollbarSizesTitle =>
      'Tamaños de barra de desplazamiento';

  @override
  String get designSystemSearchClearLabel => 'Borrar búsqueda';

  @override
  String get designSystemSearchFilledText => 'Búsqueda de Lotti';

  @override
  String get designSystemSearchHintLabel => 'Escribe usuario';

  @override
  String get designSystemSelectedLabel => 'Seleccionado';

  @override
  String get designSystemSizeScaleTitle => 'Escala de tamaños';

  @override
  String get designSystemSmallLabel => 'Pequeño';

  @override
  String get designSystemSpinnerPlainLabel => 'Sin fondo';

  @override
  String get designSystemSpinnerSkeletonPulseLabel => 'Pulso';

  @override
  String get designSystemSpinnerSkeletonsTitle => 'Esqueletos';

  @override
  String get designSystemSpinnerSkeletonWaveLabel => 'Onda';

  @override
  String get designSystemSpinnerSpinnersTitle => 'Indicadores de carga';

  @override
  String get designSystemSpinnerTrackLabel => 'Con pista';

  @override
  String designSystemSplitButtonDropdownSemantics(String label) {
    return 'Abrir opciones de $label';
  }

  @override
  String get designSystemStateMatrixTitle => 'Matriz de estados';

  @override
  String get designSystemSuccessLabel => 'Éxito';

  @override
  String get designSystemTabBarTitle => 'Barra de pestañas';

  @override
  String get designSystemTabHeaderFiltersLabel => 'Filtros';

  @override
  String get designSystemTabPendingLabel => 'Pendiente';

  @override
  String get designSystemTaskListBlockedLabel => 'Bloqueado';

  @override
  String get designSystemTaskListDefaultLabel => 'Predeterminado';

  @override
  String get designSystemTaskListHoverLabel => 'Al pasar';

  @override
  String get designSystemTaskListItemSectionTitle =>
      'Variantes de elemento de lista de tareas';

  @override
  String get designSystemTaskListOnHoldLabel => 'En espera';

  @override
  String get designSystemTaskListOpenLabel => 'Abierto';

  @override
  String get designSystemTaskListPressedLabel => 'Presionado';

  @override
  String get designSystemTaskListSampleTime => '8:00-9:30';

  @override
  String get designSystemTaskListSampleTitle => 'Pruebas de usuario';

  @override
  String get designSystemTaskListWithDividerLabel => 'Con separador';

  @override
  String get designSystemTextareaErrorSample => 'Este campo es obligatorio';

  @override
  String get designSystemTextareaHelperSample => 'Introduce tu mensaje aquí';

  @override
  String get designSystemTextareaHintSample => 'Escribe algo...';

  @override
  String get designSystemTextareaLabelSample => 'Etiqueta';

  @override
  String get designSystemTextareaVariantsTitle => 'Variantes de textarea';

  @override
  String get designSystemTextareaWithCounterLabel => 'Con contador';

  @override
  String get designSystemTextareaWithErrorLabel => 'Con error';

  @override
  String get designSystemTextareaWithHelperLabel => 'Con texto de ayuda';

  @override
  String get designSystemTieredTextTitle => 'Texto escalonado en tres anchos';

  @override
  String get designSystemTimePickerFormatsTitle => 'Formatos de hora';

  @override
  String get designSystemTimePickerTwelveHourLabel => '12 horas';

  @override
  String get designSystemTimePickerTwentyFourHourLabel => '24 horas';

  @override
  String get designSystemTitleOnlyVariantTitle => 'Variante solo título';

  @override
  String get designSystemToastDetailsLabel => 'Detalles de la notificación';

  @override
  String get designSystemToggleLabel => 'Etiqueta del toggle';

  @override
  String get designSystemTooltipIconMessageSample =>
      'Información útil sobre este campo';

  @override
  String get designSystemTooltipIconVariantsTitle => 'Icono de tooltip';

  @override
  String get designSystemUndoLabel => 'Deshacer';

  @override
  String get designSystemVariantMatrixTitle => 'Matriz de variantes';

  @override
  String get designSystemVerticalLabel => 'Vertical';

  @override
  String get designSystemWarningLabel => 'Advertencia';

  @override
  String get designSystemWeeklyCalendarLabel => 'Calendario semanal';

  @override
  String get designSystemWithLabelLabel => 'Con etiqueta';

  @override
  String get desktopEmptyStateSelectDashboard =>
      'Selecciona un panel para ver los detalles';

  @override
  String get desktopEmptyStateSelectProject =>
      'Selecciona un proyecto para ver los detalles';

  @override
  String get desktopEmptyStateSelectTask =>
      'Selecciona una tarea para ver los detalles';

  @override
  String deviceDeletedSuccess(String deviceName) {
    return '$deviceName quitado de la sincronización';
  }

  @override
  String get deviceDeleteFailedGeneric =>
      'No se pudo quitar el dispositivo. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String deviceDeleteQuestion(String deviceName) {
    return '¿Quitar $deviceName de tu cuenta de sincronización? El dispositivo cerrará sesión y tendrá que emparejarse de nuevo antes de poder sincronizar.';
  }

  @override
  String get documentAskClearLine => 'Soltar esta línea';

  @override
  String get documentAskFailed =>
      'No ha funcionado. Tus palabras siguen en el campo.';

  @override
  String get documentAskHint => 'Toca una línea o pide un cambio';

  @override
  String get documentAskLineHint => '¿Qué debe cambiar aquí?';

  @override
  String get documentChangeHide => 'Ocultar las marcas';

  @override
  String documentChangeRunning(String model) {
    return '$model está en ello';
  }

  @override
  String get documentChangeSee => 'Ver el cambio';

  @override
  String get documentChangeTakenBack => 'Deshecho';

  @override
  String get documentChangeUndoFailed =>
      'El documento ha cambiado desde entonces. Vuelve atrás en Versiones.';

  @override
  String documentChatAbout(String title) {
    return 'Sobre $title';
  }

  @override
  String get documentChatAboutTask => 'Hablar de toda la tarea';

  @override
  String get documentChatOpen => 'Chat sobre este documento';

  @override
  String get documentChatOpenDocument => 'Abrirlo';

  @override
  String documentChatWritten(String title) {
    return '«$title» está escrito.';
  }

  @override
  String get documentDecide => 'Decidir';

  @override
  String get documentDecideMessage => 'Vamos a decidir esto.';

  @override
  String get documentEditBold => 'Negrita';

  @override
  String get documentEditDiscard => 'Descartar';

  @override
  String get documentEditDiscardMessage =>
      'Se pierde lo que has escrito desde que lo abriste. El documento queda como estaba.';

  @override
  String get documentEditDiscardTitle => '¿Descartar tus cambios?';

  @override
  String get documentEditDone => 'Listo';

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
    return 'Añadido desde $_temp0';
  }

  @override
  String get documentHistoryClosed => 'Cerrado';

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
  String get documentHistoryFirst => 'Primera versión';

  @override
  String documentHistoryParagraphsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count párrafos añadidos',
      one: '1 párrafo añadido',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count párrafos eliminados',
      one: '1 párrafo eliminado',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRewritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count párrafos reescritos',
      one: '1 párrafo reescrito',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryRenamed(String title) {
    return 'Renombrado a «$title»';
  }

  @override
  String documentHistoryRestored(int number) {
    return 'De vuelta a v$number';
  }

  @override
  String get documentHistoryUnchanged => 'Sin cambios';

  @override
  String get documentNewNeedHint =>
      'Dilo en una frase: una carta, una especificación, notas de una reunión.';

  @override
  String get documentNewNeedLabel => '¿Qué necesitas?';

  @override
  String get documentOpenQuestion => 'Pregunta abierta';

  @override
  String get documentProposalChooseModel => 'Elige un modelo';

  @override
  String get documentProposalChooseSkill => 'Elige un tipo';

  @override
  String documentProposalDefaultValue(String value) {
    return '$value · predeterminado';
  }

  @override
  String get documentProposalDiscuss => 'Comentar';

  @override
  String documentProposalDiscussMessage(String title) {
    return 'Repasemos «$title» antes de que lo escribas.';
  }

  @override
  String get documentProposalDismiss => 'Descartar';

  @override
  String get documentProposalDraftSaved =>
      'El texto ya está escrito. Solo falta guardarlo en la tarea, sin una nueva llamada de escritura.';

  @override
  String get documentProposalFailed =>
      'No se pudo escribir el documento. Revisa cómo se escribe y vuelve a intentarlo.';

  @override
  String documentProposalImageLabel(int number) {
    return 'Imagen $number';
  }

  @override
  String documentProposalImagesHint(int count) {
    return 'Imágenes para el modelo, hasta $count';
  }

  @override
  String documentProposalOpenQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count preguntas abiertas.',
      one: 'Queda una pregunta abierta.',
    );
    return '$_temp0';
  }

  @override
  String get documentProposalOutcomeUnknown =>
      'El último intento se detuvo antes de guardar su texto. Escribirlo de nuevo puede volver a costar dinero.';

  @override
  String get documentProposalSkillLabel => 'Tipo de documento';

  @override
  String get documentProposalSourceCategoryKnowledge =>
      'El conocimiento de la categoría';

  @override
  String get documentProposalSourceLinkedTasks => 'Sus tareas vinculadas';

  @override
  String get documentProposalSourceProject => 'Su proyecto';

  @override
  String get documentProposalSourcePullRequests => 'Sus pull requests';

  @override
  String get documentProposalSourcesAlways =>
      'Esta tarea y su registro se leen siempre.';

  @override
  String get documentProposalSourcesLabel => 'Qué se lee';

  @override
  String get documentProposalSuggested => 'Sugerido';

  @override
  String get documentProposalThinkingHint =>
      'Los niveles altos piensan más: mejores respuestas, pero más lentas y más caras.';

  @override
  String get documentProposalWrite => 'Escribirlo';

  @override
  String get documentProposalWritten => 'Documento escrito';

  @override
  String get documentReviewAdded => 'Añadido en esta versión';

  @override
  String get documentReviewAfter => 'Después';

  @override
  String get documentReviewAskForChanges => 'Pedir cambios';

  @override
  String get documentReviewBefore => 'Antes';

  @override
  String get documentReviewClose => 'Cerrar revisión';

  @override
  String documentReviewCounts(int added, int removed, int rewritten) {
    return '$added añadidos, $removed eliminados, $rewritten reescritos';
  }

  @override
  String documentReviewNotInVersion(int number) {
    return 'No está en v$number';
  }

  @override
  String get documentReviewOpen => 'Ver lado a lado';

  @override
  String get documentReviewRemoved => 'Eliminado en esta versión';

  @override
  String get documentReviewRewritten => 'Reescrito en esta versión';

  @override
  String documentReviewUndo(int number) {
    return 'Restaurar v$number';
  }

  @override
  String documentSkillCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String get documentSkillCreateTitle => 'Nueva habilidad de escritura';

  @override
  String get documentSkillCustomizedBadge => 'Personalizada';

  @override
  String get documentSkillDefaultCodingName => 'Especificación';

  @override
  String get documentSkillDefaultCodingWhen =>
      'Qué construir, por qué y cómo saber que está terminado. Para una persona o un agente de programación como Claude Code o Codex.';

  @override
  String get documentSkillDefaultEmailName => 'Correo de seguimiento';

  @override
  String get documentSkillDefaultEmailWhen =>
      'Un correo tras una reunión, llamada o entrega, listo para enviar.';

  @override
  String get documentSkillDefaultGeneralName => 'Escritura general';

  @override
  String get documentSkillDefaultGeneralWhen =>
      'Cuando lo pides: notas, planes, explicaciones y borradores.';

  @override
  String get documentSkillDefaultImageName => 'Prompt de imagen';

  @override
  String get documentSkillDefaultImageWhen =>
      'Un prompt para un generador de imágenes con IA, a partir de la tarea y sus notas.';

  @override
  String get documentSkillDefaultMeetingName => 'Resumen de reunión';

  @override
  String get documentSkillDefaultMeetingWhen =>
      'Un resumen de una reunión o llamada: decisiones, preguntas abiertas y próximos pasos.';

  @override
  String get documentSkillDefaultOnePagerName => 'Resumen de una página';

  @override
  String get documentSkillDefaultOnePagerWhen =>
      'Una sola página que explica la tarea a quien llega nuevo.';

  @override
  String get documentSkillDefaultStatusName => 'Informe de estado';

  @override
  String get documentSkillDefaultStatusWhen =>
      'Cómo va la tarea, para alguien de fuera: avances, riesgos y qué viene después.';

  @override
  String documentSkillDeleteMessage(String name) {
    return 'Se eliminará «$name». Los documentos escritos con ella se quedan como están.';
  }

  @override
  String get documentSkillEditTitle => 'Editar habilidad de escritura';

  @override
  String get documentSkillGroupBuiltIn => 'Incluidas';

  @override
  String get documentSkillGroupOwn => 'Tus habilidades';

  @override
  String get documentSkillInstructionsHelper =>
      'Cómo se escribe el documento. El resumen y la estructura se añaden por ti.';

  @override
  String get documentSkillInstructionsLabel => 'Instrucciones de escritura';

  @override
  String get documentSkillModelLabel => 'Modelo de escritura';

  @override
  String get documentSkillModelUnavailableBadge => 'Modelo no disponible';

  @override
  String get documentSkillNameLabel => 'Nombre';

  @override
  String get documentSkillNameRequired => 'Ponle un nombre a la habilidad.';

  @override
  String get documentSkillNotFound =>
      'Esta habilidad de escritura ya no existe.';

  @override
  String get documentSkillProfileModelBadge => 'Modelo avanzado del perfil';

  @override
  String get documentSkillResetConfirm => 'Restablecer';

  @override
  String documentSkillResetMessage(String name) {
    return 'Se perderán tus cambios en «$name». Los documentos escritos con ella se quedan como están.';
  }

  @override
  String get documentSkillSyncNote =>
      'Las habilidades de escritura se sincronizan con tus ajustes de IA. Editar una no ejecuta ninguna IA.';

  @override
  String get documentSkillWhenHelper =>
      'El agente lo lee para elegir una habilidad para cada petición.';

  @override
  String get documentSkillWhenLabel => 'Cuándo usarla';

  @override
  String get documentSkillWriteYourself => 'Escribirlo tú';

  @override
  String get documentVersionGoBack => 'Volver a esta versión';

  @override
  String documentVersionYouAsked(String text) {
    return 'Pediste: «$text»';
  }

  @override
  String documentVersionYouChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cambiaste $count párrafos.',
      one: 'Cambiaste 1 párrafo.',
    );
    return '$_temp0';
  }

  @override
  String get documentVersionYouRenamed => 'Cambiaste el título.';

  @override
  String get documentWriterUnnamed => 'El modelo';

  @override
  String get documentWritingHow => 'Cómo se escribe';

  @override
  String documentWritingReads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lee esta tarea y $count fuentes más',
      one: 'lee esta tarea y 1 fuente más',
      zero: 'lee esta tarea',
    );
    return '$_temp0';
  }

  @override
  String documentWritingRunning(String model) {
    return '$model está escribiendo';
  }

  @override
  String documentWritingWriter(String model) {
    return 'Lo escribe $model';
  }

  @override
  String get doneButton => 'Listo';

  @override
  String downloadSizeMegabytes(String megabytes) {
    return '$megabytes MB';
  }

  @override
  String get editLinkTypeFailedMessage =>
      'No se pudo actualizar la relación. Inténtalo de nuevo.';

  @override
  String get editMenuTitle => 'Editar';

  @override
  String get editorDiscardChanges => 'Descartar cambios';

  @override
  String get editorInsertDivider => 'Insertar separador';

  @override
  String get editorMoreFormatting => 'Más formato';

  @override
  String get editorPlaceholder => 'Introducir notas…';

  @override
  String get embeddingModelCheckFailed =>
      'No se pudo comprobar el modelo en este dispositivo.';

  @override
  String get embeddingModelDescription =>
      'La búsqueda por significado funciona en este dispositivo. Descarga el modelo una vez para usarla.';

  @override
  String get embeddingModelDownloadAction => 'Descargar';

  @override
  String get embeddingModelDownloadFailed =>
      'La descarga no se completó. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get embeddingModelDownloading => 'Descargando';

  @override
  String embeddingModelDownloadSemantics(String model) {
    return 'Descargar $model';
  }

  @override
  String get embeddingModelInstalled => 'En este dispositivo';

  @override
  String get embeddingModelRetry => 'Reintentar';

  @override
  String get embeddingModelTerms => 'Términos de uso de Gemma';

  @override
  String get embeddingSelectAll => 'Seleccionar todo';

  @override
  String get embeddingUnselectAll => 'Deseleccionar todo';

  @override
  String get enhancedPromptFormPreconfiguredPromptDescription =>
      'Elegir entre plantillas de prompt prediseñadas';

  @override
  String get enterCategoryName => 'Introduce el nombre de la categoría';

  @override
  String get entryActionBarAddLinkedTask =>
      'Añadir una tarea vinculada a esta entrada';

  @override
  String get entryActions => 'Acciones';

  @override
  String get entryLabelsActionSubtitle =>
      'Asignar etiquetas para organizar esta entrada';

  @override
  String get entryLabelsActionTitle => 'Etiquetas';

  @override
  String get entryLabelsEditTooltip => 'Editar etiquetas';

  @override
  String get entryLabelsHeaderTitle => 'Etiquetas';

  @override
  String get entryLabelsNoLabels => 'Sin etiquetas asignadas';

  @override
  String get entryPlaceCredit =>
      'Nombres de lugares: GeoNames, CC BY 4.0\nFronteras: Overture Maps, OpenStreetMap, ODbL';

  @override
  String get entryTypeLabelAiResponse => 'Respuesta de IA';

  @override
  String get entryTypeLabelCheckIn => 'Contacto';

  @override
  String get entryTypeLabelChecklist => 'Lista de verificación';

  @override
  String get entryTypeLabelChecklistItem => 'Elemento de lista';

  @override
  String get entryTypeLabelDayPlan => 'Plan del día';

  @override
  String get entryTypeLabelDocument => 'Documento';

  @override
  String get entryTypeLabelHabitCompletionEntry => 'Hábito';

  @override
  String get entryTypeLabelJournalAudio => 'Audio';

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
  String get entryTypeLabelMeasurementEntry => 'Medición';

  @override
  String get entryTypeLabelPerson => 'Persona';

  @override
  String get entryTypeLabelPullRequest => 'Pull request';

  @override
  String get entryTypeLabelQuantitativeEntry => 'Salud';

  @override
  String get entryTypeLabelSocialPost => 'Publicación en redes sociales';

  @override
  String get entryTypeLabelSurveyEntry => 'Encuesta';

  @override
  String get entryTypeLabelTask => 'Tarea';

  @override
  String get entryTypeLabelWorkoutEntry => 'Entrenamiento';

  @override
  String get eventAgentAssignHint =>
      'Escribe un resumen a partir de las fotos y notas del evento con la IA integrada.';

  @override
  String eventConsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Recibe el nombre, tus notas, el lugar, quién estuvo y $count fotos.',
      one: 'Recibe el nombre, tus notas, el lugar, quién estuvo y 1 foto.',
      zero: 'Recibe el nombre, tus notas, el lugar y quién estuvo.',
    );
    return '$_temp0 Eso incluye notas de voz, tareas y todo lo demás que añadas después, y tus otros agentes también pueden leerlo. Con un modelo en la nube, todo va al proveedor.';
  }

  @override
  String get eventConsentLater => 'Dejar que lo lea un agente';

  @override
  String get eventConsentNoBody => 'Nada de esto va a un modelo por sí solo.';

  @override
  String get eventConsentNoTitle => 'Este evento no tiene agente';

  @override
  String get eventConsentNotNow => 'Ahora no';

  @override
  String get eventConsentTitle => '¿Puede un agente leer este evento?';

  @override
  String get eventConsentYes => 'Sí, puede leerlo';

  @override
  String get eventNameLabel => 'Evento:';

  @override
  String get eventReportAdd => 'Añadir';

  @override
  String get eventReportAdding => 'Cambiando el informe…';

  @override
  String get eventReportChange => 'Cambiar';

  @override
  String get eventReportChanged =>
      'El informe cambió mientras tanto. Inténtalo de nuevo.';

  @override
  String get eventReportClose => 'Cerrar el informe';

  @override
  String eventReportClosedOn(String date) {
    return 'Cerrado el $date';
  }

  @override
  String eventReportClosedOnChanged(String date) {
    return 'Cerrado el $date, cambiado desde entonces';
  }

  @override
  String get eventReportCloseHint =>
      'Con esto dices que el informe es definitivo. Aún puedes cambiarlo después: cada cambio queda en su historial y lo confirmas de nuevo.';

  @override
  String get eventReportConfirmClose => 'Confirmar y cerrar';

  @override
  String get eventReportConfirmedByYou => 'Dijiste que esto es así.';

  @override
  String get eventReportDeleteMessage =>
      'El informe y su historial se eliminan en todos los dispositivos. Tus grabaciones se quedan.';

  @override
  String get eventReportDeleteTitle => '¿Eliminar este informe?';

  @override
  String get eventReportDraft => 'Borrador';

  @override
  String get eventReportEdit => 'Editar el informe';

  @override
  String get eventReportFailed => 'No funcionó. Inténtalo de nuevo.';

  @override
  String get eventReportFromEvent => 'El propio evento';

  @override
  String get eventReportGone => 'Este informe se eliminó.';

  @override
  String get eventReportKeep => 'Conservar';

  @override
  String get eventReportNoModel =>
      'No hay un modelo de IA configurado para la categoría de este evento. Puedes escribirlo tú.';

  @override
  String get eventReportNoSource => 'Nada de lo que grabaste dice esto.';

  @override
  String get eventReportNothingNew => 'No hay nada nuevo de lo que escribir.';

  @override
  String get eventReportNudge => 'Aún no tiene un informe definitivo.';

  @override
  String get eventReportNudgeAction => 'Escribir informe';

  @override
  String get eventReportOffer =>
      '¿Qué tal fue? Dilo en una frase o en diez. Cuanto más digas, más largo será el informe.';

  @override
  String eventReportPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas aún no están aquí.',
      one: '1 entrada aún no está aquí.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportRemove => 'Quitar';

  @override
  String get eventReportSay => 'Decir cómo fue';

  @override
  String get eventReportSayChange =>
      'Di qué debe cambiar: más corto, quitar algo o añadir algo.';

  @override
  String get eventReportSentenceTitle => 'De dónde viene esto';

  @override
  String get eventReportShowClosed => 'Leer la versión cerrada';

  @override
  String get eventReportSourceGone => 'Ya no existe';

  @override
  String get eventReportTapSentence =>
      'Toca una frase para ver de dónde viene.';

  @override
  String get eventReportTitle => 'Informe';

  @override
  String eventReportToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frases por revisar',
      one: '1 frase por revisar',
    );
    return '$_temp0';
  }

  @override
  String eventReportUnsourced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count frases no vienen de nada que hayas grabado. Toca una para conservarla, cambiarla o quitarla.',
      one: '1 frase no viene de nada que hayas grabado. Tócala para conservarla, cambiarla o quitarla.',
    );
    return '$_temp0';
  }

  @override
  String eventReportWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count entradas privadas quedan fuera porque el informe no es privado.',
      one: '1 entrada privada queda fuera porque el informe no es privado.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportWrite => 'Usar lo último que dije';

  @override
  String get eventReportWriteByHand => 'Escribirlo tú';

  @override
  String get eventReportWriting => 'Escribiendo el informe…';

  @override
  String get eventsAddCoverPhoto => 'Añadir foto de portada';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'La categoría de este evento no tiene ningún perfil de IA que analice fotos o transcriba notas de voz automáticamente, así que sus fotos y notas de voz no se procesan solas.';

  @override
  String get eventsAutomaticInferenceOff =>
      'La inferencia automática está desactivada para la categoría de este evento, así que sus fotos no se analizarán ni sus notas de voz se transcribirán solas.';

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
  String get eventsChangeCover => 'Cambiar portada';

  @override
  String get eventsDeleteEvent => 'Eliminar evento';

  @override
  String get eventsEditTitleLabel => 'Editar el título del evento';

  @override
  String get eventsEmptyTitle => 'Todavía no hay eventos';

  @override
  String get eventsFilterAllExceptCancelled => 'Todos excepto los cancelados';

  @override
  String get eventsFilterToComplete => 'Por completar';

  @override
  String get eventsFilterTooltip => 'Filtrar eventos';

  @override
  String get eventsFilterWithoutFinalReport => 'Sin informe definitivo';

  @override
  String eventsFromPostAdded(String title) {
    return 'Añadido a $title';
  }

  @override
  String get eventsFromPostAddFailed => 'No se pudo añadir la publicación';

  @override
  String get eventsFromPostAllow => 'Permitir acceso';

  @override
  String get eventsFromPostChooseMore => 'Elegir más';

  @override
  String eventsFromPostChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elegidas',
      one: '1 elegida',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostFailed => 'No se pudo guardar el evento';

  @override
  String eventsFromPostMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron añadir $count fotos',
      one: 'No se pudo añadir 1 foto',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostNoAccess =>
      'Lotti no tiene permiso para ver tus fotos.';

  @override
  String get eventsFromPostNoPhotos => 'No hay fotos de estos días.';

  @override
  String eventsFromPostOnly(String place) {
    return 'Solo $place';
  }

  @override
  String get eventsFromPostPhotos => 'Fotos de entonces';

  @override
  String eventsFromPostSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar evento con $count fotos',
      one: 'Guardar evento con 1 foto',
      zero: 'Guardar evento',
    );
    return '$_temp0';
  }

  @override
  String eventsFromPostSaving(int number, int total) {
    return 'Añadiendo foto $number de $total';
  }

  @override
  String get eventsFromPostSayMore => 'Contar más';

  @override
  String get eventsFromPostSomeAccess =>
      'Lotti solo ve las fotos que has permitido.';

  @override
  String get eventsFromPostTell => 'Cuenta cómo fue';

  @override
  String get eventsFromPostThatDay => 'Ese día';

  @override
  String get eventsFromPostThreeDays => '± 3 días';

  @override
  String get eventsFromPostWeek => '± 1 semana';

  @override
  String get eventShareAddCaption => 'Añadir la descripción';

  @override
  String eventShareAddPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count fotos',
      one: 'Añadir 1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventShareAddTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count textos',
      one: 'Añadir 1 texto',
    );
    return '$_temp0';
  }

  @override
  String get eventShareAfterEvent => 'Registrado después del evento';

  @override
  String get eventShareAll => 'Todas';

  @override
  String get eventShareChangeSpot => 'Cambiar el punto';

  @override
  String get eventShareChooseSpot => 'Elegir el punto';

  @override
  String get eventShareCredit => 'Creado con Lotti';

  @override
  String get eventShareCrop => 'Recortar';

  @override
  String eventShareCropTo(String spot) {
    return 'Recortar: $spot';
  }

  @override
  String get eventShareFrameBlurred =>
      'La foto no es lo bastante nítida para acercarse más.';

  @override
  String get eventShareFrameLarger => 'Más grande';

  @override
  String get eventShareFramePhoto => 'Acercar o recortar';

  @override
  String get eventShareFrameSmaller => 'Más pequeño';

  @override
  String get eventShareFrameTitle => '¿Qué se debería ver?';

  @override
  String eventShareGets(Object provider) {
    return '$provider recibe tus palabras, los nombres de las paradas y las horas. Ninguna foto.';
  }

  @override
  String get eventShareHideMap => 'Ocultar el mapa';

  @override
  String get eventShareHidePeople => 'No decir quién estuvo';

  @override
  String get eventShareHideReport => 'Ocultar tu informe';

  @override
  String eventShareMoveBefore(String stop, String other) {
    return 'Poner $stop antes de $other';
  }

  @override
  String eventShareMoveFirst(Object stop) {
    return 'Poner $stop al principio';
  }

  @override
  String eventShareMoveLast(String stop) {
    return 'Poner $stop al final';
  }

  @override
  String get eventShareNameStop => 'Ponle nombre a esta parada';

  @override
  String eventShareNameStopAt(String time) {
    return 'Nombre de la parada de las $time';
  }

  @override
  String get eventShareNoConnection => 'Necesita conexión';

  @override
  String get eventShareNone => 'Ninguna';

  @override
  String get eventShareNotWritten => 'Dicho o importado';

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
  String get eventSharePlay => 'Reproducir';

  @override
  String get eventSharePreview => 'Vista previa';

  @override
  String eventShareProposal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios',
      one: '1 cambio',
    );
    return '$_temp0';
  }

  @override
  String get eventShareRemoveCaption => 'Quitar la descripción';

  @override
  String eventShareRemovePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quitar $count fotos',
      one: 'Quitar 1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventShareRemoveTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quitar $count textos',
      one: 'Quitar 1 texto',
    );
    return '$_temp0';
  }

  @override
  String get eventShareReport => 'Tu informe';

  @override
  String get eventShareSave => 'Guardar…';

  @override
  String eventShareSaved(String name) {
    return 'Guardado: $name';
  }

  @override
  String get eventShareSayHint => '¿Qué debería cambiar?';

  @override
  String get eventShareSayNoModel =>
      'Configura un modelo de IA para la categoría de este evento y di qué debería cambiar.';

  @override
  String get eventShareSayNothing =>
      'De ahí no salió ningún cambio. Dilo de otra forma.';

  @override
  String get eventShareShare => 'Compartir…';

  @override
  String get eventShareShowMap => 'Mostrar el mapa';

  @override
  String get eventShareShowPeople => 'Decir quién estuvo';

  @override
  String get eventShareShowReport => 'Mostrar tu informe';

  @override
  String eventShareSlideNumber(int page, int pages) {
    return 'Imagen $page de $pages';
  }

  @override
  String get eventShareStory => 'Historia';

  @override
  String get eventShareThinking => 'Pensándolo…';

  @override
  String get eventShareTitle => 'Compartir resumen';

  @override
  String get eventShareWhichPhoto => '¿Qué foto?';

  @override
  String get eventShareWholePhoto => 'Mostrar la foto entera';

  @override
  String eventShareWith(String people) {
    return 'con $people';
  }

  @override
  String get eventShareZoomIn => 'Acercar';

  @override
  String eventShareZoomInOn(String spot) {
    return 'Acercar: $spot';
  }

  @override
  String eventsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'En $days días',
      one: 'Mañana',
      zero: 'Hoy',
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
  String get eventsIntensityQuestion => '¿Con qué intensidad lo sentiste?';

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
      other: '$count tareas',
      one: '1 tarea',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewEvent => 'Nuevo evento';

  @override
  String get eventsNoResults => 'No hay eventos que coincidan';

  @override
  String get eventsNoveltyDifferent => 'Algo distinto';

  @override
  String get eventsNoveltyFirstTime => 'Primera vez';

  @override
  String get eventsNoveltyQuestion => '¿Qué tan nuevo fue?';

  @override
  String get eventsNoveltyRoutine => 'Rutina';

  @override
  String get eventsPageTitle => 'Eventos';

  @override
  String get eventsPeopleAdd => 'Añadir personas';

  @override
  String get eventsPeopleEdit => 'Editar personas';

  @override
  String get eventsPeoplePickerTitle => '¿Quién estuvo?';

  @override
  String get eventsPeopleSaveFailed => 'No se pudo actualizar quién estuvo.';

  @override
  String get eventsPeopleSection => 'Personas';

  @override
  String get eventsPhotoAnalysisOpen => 'Abrir el análisis de la foto';

  @override
  String get eventsPhotoAnalysisOpenEntry => 'Abrir foto';

  @override
  String get eventsPhotoAnalysisTitle => 'Lo que muestra la foto';

  @override
  String eventsPhotoPosition(int index, int count) {
    return 'Foto $index de $count';
  }

  @override
  String get eventsPhotosSection => 'Fotos';

  @override
  String get eventsPhotoTilesTooltip => 'Mosaicos con foto';

  @override
  String get eventsPlacesNoneDuringEvent =>
      'No se registró ningún lugar entre el inicio y el final del evento.';

  @override
  String get eventsPlacesSection => 'Lugares';

  @override
  String get eventsPlacesShowAll => 'Mostrar todas las entradas vinculadas';

  @override
  String get eventsProjectAdd => 'Añadir a un proyecto';

  @override
  String get eventsProjectEdit => 'Cambiar proyecto';

  @override
  String get eventsProjectSaveFailed =>
      'No se pudo cambiar el proyecto de este evento.';

  @override
  String eventsRatingStarLabel(int starIndex, int totalStars) {
    return 'Valora con $starIndex de $totalStars estrellas';
  }

  @override
  String get eventsRecapAwaitingContent =>
      'Añade una foto o una nota y aquí aparecerá el resumen.';

  @override
  String get eventsRecapUnavailable => 'No se pudo cargar el resumen.';

  @override
  String get eventsSearchHint => 'Buscar eventos';

  @override
  String get eventsSectionUpcoming => 'Próximos';

  @override
  String get eventsStatusCancelled => 'Cancelado';

  @override
  String get eventsStatusCompleted => 'Completado';

  @override
  String get eventsStatusMissed => 'Perdido';

  @override
  String get eventsStatusOngoing => 'En curso';

  @override
  String get eventsStatusPickerTitle => 'Estado';

  @override
  String get eventsStatusPlanned => 'Planificado';

  @override
  String get eventsStatusPostponed => 'Pospuesto';

  @override
  String get eventsStatusRescheduled => 'Reprogramado';

  @override
  String get eventsStatusTentative => 'Tentativo';

  @override
  String get eventsSummaryTitle => 'Resumen';

  @override
  String get eventsTasksSection => 'Tareas';

  @override
  String get eventsTimelineEmpty => 'Añade fotos, notas o una nota de voz';

  @override
  String get eventsTimelineNote => 'Nota';

  @override
  String get eventsTimelinePhoto => 'Foto';

  @override
  String get eventsTimelineSection => 'Cronología';

  @override
  String get eventsTimelineTimeRecording => 'Registro de tiempo';

  @override
  String get eventsTitleHint => 'Título del evento';

  @override
  String get eventsVoiceNote => 'Nota de voz';

  @override
  String get favoriteLabel => 'Favorito';

  @override
  String get fileMenuNewEllipsis => 'Nuevo ...';

  @override
  String get fileMenuNewEntry => 'Nueva entrada';

  @override
  String get fileMenuNewScreenshot => 'Captura de pantalla';

  @override
  String get fileMenuNewTask => 'Tarea';

  @override
  String get fileMenuTitle => 'Archivo';

  @override
  String get filterSelectionNoMatches => 'Sin coincidencias';

  @override
  String get frontChatActionFailed => 'No se pudo hacer. Inténtalo de nuevo.';

  @override
  String frontChatArchivedRow(int count) {
    return 'Chats archivados · $count';
  }

  @override
  String get frontChatArchivedToast => 'Chat archivado.';

  @override
  String frontChatCategoryChip(String name) {
    return 'Categoría de este chat: $name';
  }

  @override
  String get frontChatCategoryEverything => 'Todo';

  @override
  String get frontChatCategorySheetBody =>
      'A partir de ahora, las respuestas de este chat se basan solo en esta categoría.';

  @override
  String get frontChatCategorySheetMention =>
      'Escribir @ en un mensaje acota solo esa pregunta.';

  @override
  String get frontChatCategorySheetTitle => 'Chat en una categoría';

  @override
  String get frontChatCompanionShow => 'Mostrar acompañante';

  @override
  String get frontChatDeleteExplanation =>
      '¿Borrar este chat? Sus mensajes se ocultan en todos los dispositivos, no se eliminan. Lo que guardaste desde este chat se queda donde está.';

  @override
  String get frontChatDraftNext => 'Borrador siguiente';

  @override
  String frontChatDraftPage(int page, int count) {
    return '$page/$count';
  }

  @override
  String frontChatDraftPageLabel(int page, int count) {
    return 'Borrador $page de $count';
  }

  @override
  String get frontChatDraftPrevious => 'Borrador anterior';

  @override
  String get frontChatDrawerClose => 'Cerrar chats';

  @override
  String get frontChatEmpty =>
      'Pregunta por una tarea, un objetivo, un proyecto o una persona, o cuenta lo que pasó. Responde el agente adecuado, y nada se archiva hasta que toques.';

  @override
  String get frontChatFailedAuthentication =>
      'Tu proveedor de IA rechazó su clave API. Revísala en Ajustes.';

  @override
  String get frontChatFailedNetwork =>
      'No se pudo contactar con tu proveedor de IA. Revisa tu conexión y vuelve a intentarlo.';

  @override
  String get frontChatFailedNoAnswer =>
      'Tu acompañante no terminó su respuesta. Vuelve a intentarlo o dilo de otra forma.';

  @override
  String get frontChatFailedNoModel =>
      'No hay ningún modelo de IA configurado para tu acompañante. Elige uno en Ajustes.';

  @override
  String get frontChatFailedProvider =>
      'Tu proveedor de IA respondió con un error. Vuelve a intentarlo en un momento.';

  @override
  String get frontChatFailedRateLimit =>
      'Tu proveedor de IA está limitando las solicitudes ahora mismo. Espera un momento y vuelve a intentarlo.';

  @override
  String get frontChatFailedTimeout =>
      'Tu proveedor de IA tardó demasiado en responder. Vuelve a intentarlo.';

  @override
  String frontChatInboxChip(int count) {
    return 'Bandeja $count';
  }

  @override
  String get frontChatInboxEmpty => 'Nada espera por ti.';

  @override
  String get frontChatInboxTitle => 'Bandeja';

  @override
  String get frontChatMessageActions => 'Acciones del mensaje';

  @override
  String get frontChatMessageBusy => 'Todavía en marcha';

  @override
  String get frontChatMessageBusyHint =>
      'Detén primero al acompañante para editar el mensaje.';

  @override
  String get frontChatMessageCopied => 'Mensaje copiado';

  @override
  String get frontChatMessageCopy => 'Copiar';

  @override
  String get frontChatMessageEdit => 'Editar';

  @override
  String frontChatMessageSentAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get frontChatMessageStopped => 'Detenido';

  @override
  String get frontChatNoChats =>
      'Aún no hay chats. Pregunta algo para empezar uno.';

  @override
  String get frontChatNoMatchingChats => 'Ningún título de chat coincide.';

  @override
  String get frontChatOlder => 'Anteriores';

  @override
  String get frontChatOpen => 'Preguntar a tu acompañante';

  @override
  String get frontChatPlaceholder => 'Pregunta lo que sea…';

  @override
  String frontChatPlaceholderScoped(String category) {
    return 'Pregunta sobre $category…';
  }

  @override
  String get frontChatPrevious7Days => 'Últimos 7 días';

  @override
  String frontChatProfileChanged(String profile) {
    return 'Tu acompañante ahora usa $profile';
  }

  @override
  String get frontChatProfileFollowsDefault =>
      'Tu acompañante ahora sigue el perfil predeterminado de Ajustes';

  @override
  String get frontChatProfileMenuItem => 'Perfil de IA';

  @override
  String get frontChatProfileUseDefault => 'Predeterminado de Ajustes';

  @override
  String get frontChatReplayAnswer => 'Dilo otra vez';

  @override
  String get frontChatResponding => 'Buscando a quien lo sabe…';

  @override
  String get frontChatRowMenuHint => 'Acciones del chat';

  @override
  String get frontChatSearchChats => 'Buscar chats';

  @override
  String get frontChatSpokenAnswers => 'Respuestas habladas';

  @override
  String get frontChatStarterDueToday => '¿Qué vence hoy?';

  @override
  String get frontChatStarterOverdue => '¿Qué está atrasado?';

  @override
  String get frontChatStarterThisWeek => '¿En qué trabajé esta semana?';

  @override
  String get frontChatTitle => 'Acompañante';

  @override
  String get frontChatYesterday => 'Ayer';

  @override
  String frontDayPlanMore(int count) {
    return '$count más';
  }

  @override
  String get frontDoorActionFailed => 'Eso no se completó.';

  @override
  String get frontDoorAnswerHidden =>
      'Oculto: se basa en algo que ya no puedes ver.';

  @override
  String frontDoorAttribution(String owner) {
    return 'De $owner';
  }

  @override
  String frontDoorAwaitingReply(String owner) {
    return '$owner sigue respondiendo…';
  }

  @override
  String get frontDoorChangeDay => 'Cambiar hoy';

  @override
  String get frontDoorCoverRequested => 'portada solicitada';

  @override
  String get frontDoorDayPlanned => 'Plan de hoy cambiado';

  @override
  String get frontDoorDayProposal => '¿Cambiar el plan de hoy?';

  @override
  String get frontDoorDeclined => 'Sin archivar';

  @override
  String get frontDoorEventCreated => 'Convertido en evento';

  @override
  String frontDoorFailed(String owner) {
    return 'No se pudo preguntar a $owner.';
  }

  @override
  String get frontDoorFile => 'Archivar';

  @override
  String frontDoorFiledUnder(String owner) {
    return 'Archivado bajo $owner';
  }

  @override
  String get frontDoorFromJournal => 'De tu diario';

  @override
  String get frontDoorInbox => '¿Dónde va esto?';

  @override
  String get frontDoorInboxInstead => '¿Dónde va esto entonces?';

  @override
  String get frontDoorIncomplete => 'puede estar incompleto';

  @override
  String frontDoorInferenceUnavailable(String owner) {
    return '$owner no tiene una configuración de IA que funcione.';
  }

  @override
  String get frontDoorJournalUnavailable =>
      'Ninguna configuración de IA puede responder desde tu diario.';

  @override
  String get frontDoorKindGoal => 'el objetivo';

  @override
  String get frontDoorKindOther => 'esto';

  @override
  String get frontDoorKindPerson => 'la persona';

  @override
  String get frontDoorKindProject => 'el proyecto';

  @override
  String get frontDoorKindTask => 'la tarea';

  @override
  String get frontDoorLeaveIt => 'Dejarlo, no se crea nada';

  @override
  String get frontDoorLeft => 'Se queda aquí en el hilo';

  @override
  String get frontDoorMakeEvent => 'Convertir en evento';

  @override
  String get frontDoorMakeEventHint =>
      'Un evento provisional titulado con tus palabras';

  @override
  String get frontDoorMakePrompt => 'Tarea con especificación';

  @override
  String get frontDoorMakePromptHint =>
      'Una tarea y una especificación con tus palabras';

  @override
  String get frontDoorMakeTask => 'Convertir en tarea';

  @override
  String get frontDoorMakeTaskHint =>
      'Una tarea con tus palabras, tras unas opciones';

  @override
  String get frontDoorNewProject => 'Nuevo proyecto…';

  @override
  String get frontDoorNewProjectHint =>
      'Abre un proyecto nuevo con tus palabras';

  @override
  String frontDoorNoAgent(String owner) {
    return '$owner aún no tiene un agente al que preguntar.';
  }

  @override
  String get frontDoorNoDoor => 'Todavía no hay adónde llevar esto.';

  @override
  String get frontDoorNotThis => 'A otro sitio';

  @override
  String get frontDoorOpen => 'Abrir';

  @override
  String get frontDoorProjectCreated => 'Convertido en proyecto';

  @override
  String get frontDoorPromptRequested => 'especificación solicitada';

  @override
  String frontDoorProposal(String owner) {
    return '¿Archivar bajo $owner?';
  }

  @override
  String get frontDoorSavedAsNote => 'Guardado como nota';

  @override
  String get frontDoorSaveNote => 'Guardar como nota';

  @override
  String get frontDoorSaveNoteHint => 'Guarda tus palabras tal como están';

  @override
  String get frontDoorSearchingJournal => 'Buscando en tu diario…';

  @override
  String get frontDoorSources => 'Fuentes';

  @override
  String get frontDoorStartGoal => 'Empezar un objetivo…';

  @override
  String get frontDoorStartGoalHint =>
      'Abre el asistente de objetivos con tus palabras';

  @override
  String get frontDoorSuggested => 'Sugerido';

  @override
  String get frontDoorSummaryBased => 'de resúmenes';

  @override
  String get frontDoorTaskCreated => 'Convertido en tarea';

  @override
  String get frontDoorTryAgain => 'Reintentar';

  @override
  String get frontDoorUndo => 'Deshacer';

  @override
  String frontDoorUnfiled(String owner) {
    return 'Sacado de $owner. ¿Archivar otra vez?';
  }

  @override
  String frontDoorWalking(String owner) {
    return 'Preguntando a $owner…';
  }

  @override
  String frontDueSectionOverdueAndThrough(String date) {
    return 'Vencidas y que vencen hasta el $date';
  }

  @override
  String get frontDueSectionOverdueAndToday => 'Vencidas y que vencen hoy';

  @override
  String frontDueSectionThrough(String date) {
    return 'Vencen hasta el $date';
  }

  @override
  String get frontLoggedTimeExpand => 'Ampliar gráfico';

  @override
  String get frontPreviewCoverDrawing => 'Dibujando la portada…';

  @override
  String get frontPreviewCoverFailed => 'No se pudo dibujar la portada';

  @override
  String get frontPreviewPromptFailed =>
      'No se pudo escribir la especificación';

  @override
  String get frontPreviewPromptToReview =>
      'La especificación espera tu revisión en la tarea';

  @override
  String get frontPreviewPromptWriting => 'Escribiendo la especificación…';

  @override
  String get frontPullRequestsLinesAdded => 'Líneas añadidas';

  @override
  String get frontPullRequestsLinesDeleted => 'Líneas eliminadas';

  @override
  String get frontTaskActions => 'Acciones de la tarea';

  @override
  String get frontTaskChangeStatus => 'Cambiar estado…';

  @override
  String get frontTaskCreatedSpoken => 'Listo, cariño, he creado esa tarea.';

  @override
  String get frontTaskMoveToProject => 'Mover a un proyecto…';

  @override
  String get frontTaskReschedule => 'Reprogramar…';

  @override
  String get frontTaskSetupAsk =>
      'Esto es lo que entendí. ¿Quieres cambiar algo?';

  @override
  String get frontTaskSetupAskPlain =>
      '¿Quieres ajustar algo antes de que la cree?';

  @override
  String get frontTaskSetupCover => 'Portada';

  @override
  String get frontTaskSetupCoverGenerate => 'Generar portada';

  @override
  String get frontTaskSetupCreate => 'Crear tarea';

  @override
  String get frontTaskSetupNoCover => 'Sin portada';

  @override
  String get frontTaskSetupPickDate => 'Elegir una fecha…';

  @override
  String get frontTaskSetupToday => 'Hoy';

  @override
  String get frontTaskSetupTomorrow => 'Mañana';

  @override
  String get geminiThinkingModeHighDescription =>
      'Razonamiento más profundo; puede aumentar la latencia y el coste.';

  @override
  String get geminiThinkingModeHighLabel => 'Alto';

  @override
  String get geminiThinkingModeLowDescription =>
      'Razonamiento bajo para prompts cotidianos rápidos.';

  @override
  String get geminiThinkingModeLowLabel => 'Bajo';

  @override
  String get geminiThinkingModeMediumDescription =>
      'Razonamiento equilibrado para respuestas más cuidadas.';

  @override
  String get geminiThinkingModeMediumLabel => 'Medio';

  @override
  String get geminiThinkingModeMinimalDescription =>
      'La opción más rápida; Gemini puede pensar brevemente en prompts complejos.';

  @override
  String get geminiThinkingModeMinimalLabel => 'Mínimo';

  @override
  String get generateCoverArt => 'Generar portada';

  @override
  String get generateCoverArtSubtitle =>
      'Crear imagen desde descripción de voz';

  @override
  String githubAlsoLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'También vinculada a $count tareas más',
      one: 'También vinculada a otra tarea',
    );
    return '$_temp0';
  }

  @override
  String githubAlsoLinkedTo(String title) {
    return 'También vinculada a «$title»';
  }

  @override
  String get githubChangeOwed =>
      'Guardado en este dispositivo. Aún no se pudo enviar a tus otros dispositivos; Lotti lo volverá a intentar la próxima vez que se inicie.';

  @override
  String get githubCheckOtherDevices => 'Comprobar mis otros dispositivos';

  @override
  String githubChecksFailing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comprobaciones fallidas',
      one: '1 comprobación fallida',
    );
    return '$_temp0';
  }

  @override
  String get githubChecksHidden =>
      'La CI puede estar incompleta: el token no puede leer las comprobaciones';

  @override
  String get githubChecksPassing => 'Comprobaciones superadas';

  @override
  String githubChecksProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed de $total comprobaciones completadas',
      one: '$completed de 1 comprobación completada',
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
    return 'Conectado a GitHub como @$login';
  }

  @override
  String get githubConnectSaveFailed =>
      'GitHub lo aceptó, pero Lotti no pudo guardarlo en el llavero del dispositivo. Inténtalo de nuevo.';

  @override
  String get githubConnectSaveFailedTitle => 'Token no guardado';

  @override
  String get githubCreateTokenButton => 'Crear un token en GitHub';

  @override
  String get githubCreateTokenOpenFailed =>
      'Crea el token en github.com, en Settings → Developer settings → Personal access tokens.';

  @override
  String get githubCreateTokenOpenFailedTitle => 'Tu navegador no se abrió';

  @override
  String get githubDescriptionHeading => 'Descripción';

  @override
  String get githubDisconnectButton => 'Desconectar';

  @override
  String get githubDisconnectedToast => 'Desconectado de GitHub';

  @override
  String get githubDisconnectFailed =>
      'Este dispositivo no pudo quitar el token. Inténtalo de nuevo.';

  @override
  String get githubDisconnectFailedTitle => 'Token no quitado';

  @override
  String get githubFailureForbidden =>
      'El token no tiene permiso para leer esto. Revisa sus permisos.';

  @override
  String get githubFailureInvalidResponse =>
      'GitHub envió una respuesta que Lotti no pudo leer.';

  @override
  String get githubFailureNotFound =>
      'No encontrado, o tu token no puede ver este repositorio.';

  @override
  String get githubFailureNoToken =>
      'Primero añade tu token de GitHub en Ajustes → Configuración avanzada → GitHub.';

  @override
  String get githubFailureOffline =>
      'No se pudo contactar con GitHub. Revisa tu conexión.';

  @override
  String githubFailureRateLimited(String time) {
    return 'Se alcanzó el límite de solicitudes de GitHub. Lotti volverá a intentarlo después de las $time.';
  }

  @override
  String get githubFailureRateLimitedLater =>
      'Se alcanzó el límite de solicitudes de GitHub. Inténtalo más tarde.';

  @override
  String get githubFailureServer =>
      'GitHub tuvo un problema. Inténtalo más tarde.';

  @override
  String get githubFailureUnauthorized =>
      'GitHub rechazó el token. Puede que haya caducado o se haya revocado.';

  @override
  String get githubImageActions => 'Acciones de imagen';

  @override
  String get githubImageAdded => 'Imagen añadida a la tarea';

  @override
  String get githubImageAddFailed => 'No se pudo añadir la imagen a la tarea.';

  @override
  String get githubImageAddToTask => 'Añadir a la tarea';

  @override
  String githubImageLoading(String host) {
    return 'Cargando imagen de $host';
  }

  @override
  String githubImageUnavailable(String host) {
    return 'No se pudo cargar la imagen de $host';
  }

  @override
  String get githubImageViewFullSize => 'Ver a tamaño completo';

  @override
  String get githubLinkAlreadyLinked =>
      'Esta pull request ya está vinculada a esta tarea.';

  @override
  String get githubLinkButton => 'Vincular';

  @override
  String githubLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Esta pull request ya está vinculada a $count tareas más. ¿La vinculas también a esta tarea?',
      one: 'Esta pull request ya está vinculada a otra tarea. ¿La vinculas también a esta tarea?',
    );
    return '$_temp0';
  }

  @override
  String githubLinkedElsewhereNamed(String title) {
    return 'Esta pull request ya está vinculada a «$title». ¿La vinculas también a esta tarea?';
  }

  @override
  String get githubLinkElsewhereDecline => 'No vincular';

  @override
  String get githubLinkHereToo => 'Vincular aquí también';

  @override
  String get githubLinkNotAPullRequest => 'Eso no es una pull request.';

  @override
  String get githubLinkNotGitHub => 'Eso no es un enlace a github.com.';

  @override
  String get githubLinkNotStored =>
      'No se pudo guardar el vínculo. Inténtalo de nuevo.';

  @override
  String get githubLinkPullRequestTitle => 'Vincular una pull request';

  @override
  String get githubLinkUrlHint =>
      'https://github.com/propietario/repo/pull/123';

  @override
  String get githubLinkUrlLabel => 'URL o propietario/repo#123';

  @override
  String get githubMergeBehind => 'Por detrás de la rama base';

  @override
  String get githubMergeBlocked => 'Bloqueada por reglas de rama';

  @override
  String get githubMergeConflicts => 'Conflictos de fusión';

  @override
  String get githubNoDescription => 'Esta pull request no tiene descripción.';

  @override
  String get githubNoSummaryYet => 'Aún sin resumir.';

  @override
  String get githubNoTokenFromOtherDevices =>
      'Todavía no ha llegado ningún token de tus otros dispositivos. En un dispositivo que tenga uno, usa «Enviar a mis otros dispositivos».';

  @override
  String get githubNotRefreshed => 'No se pudo actualizar';

  @override
  String get githubNotRefreshedYet => 'Aún no actualizada';

  @override
  String get githubOpenOnGitHub => 'Abrir en GitHub';

  @override
  String githubPickerEmpty(String repository) {
    return 'No queda ninguna pull request abierta en $repository por vincular.';
  }

  @override
  String get githubPickerLinking => 'Vinculando pull request';

  @override
  String get githubPickerLoading => 'Cargando pull requests abiertas';

  @override
  String get githubPickerNoRepository =>
      'Asigna un repositorio de GitHub a la categoría de esta tarea para elegir entre sus pull requests abiertas.';

  @override
  String githubPickerOpenIn(String repository) {
    return 'O elige una de $repository';
  }

  @override
  String get githubPullRequestActions => 'Acciones de la pull request';

  @override
  String githubPullRequestSize(int additions, int deletions) {
    return '$additions líneas añadidas, $deletions eliminadas';
  }

  @override
  String get githubPullRequestsTitle => 'Pull requests';

  @override
  String get githubRefreshingPullRequest => 'Actualizando pull request';

  @override
  String get githubRefreshPullRequest => 'Actualizar pull request';

  @override
  String get githubRepositoryHelper =>
      'propietario/repo, o el enlace del repositorio en github.com';

  @override
  String get githubRepositoryHint => 'propietario/repo';

  @override
  String get githubRepositoryInvalid =>
      'No es un repositorio de GitHub. Escribe propietario/repo.';

  @override
  String get githubRepositoryLabel => 'Repositorio';

  @override
  String get githubRepositorySectionDescription =>
      'El repositorio en el que trabajan las tareas de esta categoría. Al vincular una pull request a una de ellas, puedes elegir entre las pull requests abiertas de este repositorio.';

  @override
  String get githubRepositorySectionTitle => 'GitHub';

  @override
  String get githubReviewApproved => 'Aprobada';

  @override
  String get githubReviewChangesRequested => 'Cambios solicitados';

  @override
  String get githubReviewPending => 'Revisión solicitada';

  @override
  String get githubSendFailed =>
      'No se pudo enviar a tus otros dispositivos. Inténtalo de nuevo.';

  @override
  String get githubSendToOtherDevices => 'Enviar a mis otros dispositivos';

  @override
  String get githubSentToOtherDevices =>
      'Enviado. Tus otros dispositivos lo recibirán en la próxima sincronización.';

  @override
  String get githubStatusClosed => 'Cerrada';

  @override
  String get githubStatusDraft => 'Borrador';

  @override
  String get githubStatusMerged => 'Fusionada';

  @override
  String get githubStatusOpen => 'Abierta';

  @override
  String get githubSummarize => 'Resumir';

  @override
  String get githubSummarizeAgain => 'Volver a resumir';

  @override
  String get githubSummarizing => 'Escribiendo el resumen';

  @override
  String get githubSummaryAutomaticOff =>
      'Los resúmenes automáticos están desactivados para la categoría de esta tarea. Toca Resumir para escribir uno.';

  @override
  String get githubSummaryBusy => 'Ya se está escribiendo un resumen.';

  @override
  String get githubSummaryFailed =>
      'No se pudo escribir el resumen. Inténtalo de nuevo.';

  @override
  String get githubSummaryHeading => 'En resumen';

  @override
  String get githubSummaryNoModel =>
      'No hay ningún modelo configurado para el agente de esta tarea, así que nada puede escribir el resumen.';

  @override
  String get githubSummaryOnNextRefresh =>
      'Se escribirá un resumen la próxima vez que se actualice esta pull request, o resúmela ahora.';

  @override
  String get githubTokenChecksCaveat =>
      'Los checks de CI de los repositorios privados pueden estar incompletos: GitHub no da a estos tokens acceso a los check runs.';

  @override
  String get githubTokenHide => 'Ocultar token';

  @override
  String get githubTokenIntro =>
      'Lotti lee las pull requests que vinculas a tus tareas con un token de solo lectura de tu cuenta de GitHub. Créalo en GitHub —los permisos ya vienen rellenados—, elige tus repositorios y pega el token aquí.';

  @override
  String get githubTokenLabel => 'Token de acceso personal';

  @override
  String get githubTokenPrivacy =>
      'El token se sincroniza cifrado de extremo a extremo con tus otros dispositivos. Lotti solo lo usa para solicitudes a api.github.com.';

  @override
  String get githubTokenShow => 'Mostrar token';

  @override
  String get githubTrackPullRequests => 'Seguimiento de pull requests';

  @override
  String get githubTrackPullRequestsHint =>
      'Añade una sección para las pull requests que implementan esta tarea.';

  @override
  String get githubUnlinkPullRequest => 'Desvincular pull request';

  @override
  String get goalAddMenuTitle => 'Añadir a este objetivo';

  @override
  String get goalAddWriteCheckIn => 'Escribir un registro';

  @override
  String get goalAssessmentHistoryTitle => 'Reflexiones diarias';

  @override
  String get goalAssessmentImproving => 'Mejorando';

  @override
  String get goalAssessmentMeasuredReadOnly =>
      'Medido por Lotti: esta parte no es editable.';

  @override
  String get goalAssessmentMeasuredTitle => 'Lo que midió Lotti';

  @override
  String get goalAssessmentMet => 'Cumplido';

  @override
  String get goalAssessmentMissed => 'No cumplido';

  @override
  String get goalAssessmentMixed => 'Mixto';

  @override
  String get goalAssessmentNote => 'Nota (opcional)';

  @override
  String get goalAssessmentPerDimension =>
      'Calificar dimensiones individuales (opcional)';

  @override
  String get goalAssessmentRecorded => 'Grabado';

  @override
  String goalAssessmentRecordFor(String dayName) {
    return 'Récord para $dayName';
  }

  @override
  String get goalAssessmentReflectToday => 'Reflexiona sobre hoy';

  @override
  String goalAssessmentSpecVersion(int version) {
    return 'Objetivo v$version aplicado';
  }

  @override
  String goalAssessmentSuggestedProvenance(String agentName) {
    return '$agentName lo sugirió, tú lo aceptaste';
  }

  @override
  String get goalAssessmentSuggestedProvenanceGeneric =>
      'Tu agente de objetivos lo sugirió, tú lo aceptaste';

  @override
  String get goalAssessmentSuggestionHint =>
      'Sugerido a partir de lo medido: cámbialo si no estás de acuerdo.';

  @override
  String get goalAssessmentUserProvenance => 'Calificado por ti';

  @override
  String get goalAssessmentVerdictTitle => '¿Cómo fue el día?';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent % del objetivo';
  }

  @override
  String goalBannerHiddenFromBar(String countdown) {
    return 'Oculto de la barra de banners · vuelve en $countdown';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Banner del objetivo $goalTitle';
  }

  @override
  String goalBufferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días de margen',
      one: '1 día de margen',
      zero: 'El margen se acaba hoy',
    );
    return '$_temp0';
  }

  @override
  String get goalCharterAdd => 'Escribir sobre este objetivo';

  @override
  String get goalCharterHint =>
      '¿Para qué es este objetivo, qué te importa y cómo debería acompañarte tu coach? Por ejemplo: hazme una pregunta guiada cada mañana.';

  @override
  String get goalCharterOverBudget =>
      'Tu coach solo puede leer la primera parte. Acorta o combina entradas para que se lea todo.';

  @override
  String get goalCharterRecord => 'Hablar sobre este objetivo';

  @override
  String get goalCharterRecordingKept =>
      'No se pudo añadir a este objetivo. Tu grabación está guardada en el diario.';

  @override
  String get goalCharterSaveFailed => 'No se ha guardado. Inténtalo de nuevo.';

  @override
  String get goalCharterTitle => 'Sobre este objetivo';

  @override
  String get goalChartSevenDayAverage => 'Media de 7 días';

  @override
  String get goalChartStepsDaily => 'Pasos';

  @override
  String get goalChartStepsPerDay => 'Pasos al día';

  @override
  String goalChatEmpty(String agentName) {
    return 'Empieza una conversación con $agentName.';
  }

  @override
  String get goalChatFailed => 'Eso no se ha enviado.';

  @override
  String get goalChatHistoryError =>
      'No se puede cargar esta conversación ahora mismo.';

  @override
  String goalChatMessageFooter(Object author, Object time) {
    return '$author · $time';
  }

  @override
  String goalChatMessageSemantics(String author, String time, String message) {
    return '$author, $time: $message';
  }

  @override
  String get goalChatPageTitle => 'Conversación';

  @override
  String goalChatPlaceholder(String agentName) {
    return 'Habla con $agentName…';
  }

  @override
  String goalChatResponding(String agentName) {
    return '$agentName está respondiendo…';
  }

  @override
  String goalChatTalkTo(String agentName) {
    return 'Hablar con $agentName';
  }

  @override
  String get goalChatTalkToAgent => 'Hablar con el agente';

  @override
  String get goalChatTalkToCoach => 'Hablar con tu coach';

  @override
  String get goalChatYou => 'Tú';

  @override
  String get goalCheckInAddTime => 'Añadir tiempo';

  @override
  String get goalCheckInAddVoiceNote => 'Añadir una nota de voz';

  @override
  String get goalCheckInClose => 'Cerrar';

  @override
  String get goalCheckInDayAction => 'Mover grabación';

  @override
  String get goalCheckInDayChange =>
      'Cambiar el día del que trata este registro';

  @override
  String get goalCheckInDayRecorded => 'El día de la grabación';

  @override
  String get goalCheckInDayTitle => '¿Qué día?';

  @override
  String goalCheckInDimensionsRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dimensiones valoradas',
      one: '1 dimensión valorada',
    );
    return '$_temp0';
  }

  @override
  String get goalCheckInDiscardDraft => 'Descartar borrador';

  @override
  String get goalCheckInDraftLocal =>
      'Al cerrar, se guarda un borrador en este dispositivo.';

  @override
  String get goalCheckInDraftRestored => 'Borrador recuperado';

  @override
  String get goalCheckInHideTimer => 'Ocultar cronómetro';

  @override
  String get goalCheckInKindNote => 'Nota';

  @override
  String get goalCheckInKindReflection => 'Reflexión diaria';

  @override
  String get goalCheckInKindVoice => 'Registro de voz';

  @override
  String goalCheckInMinutes(int count) {
    return '$count min';
  }

  @override
  String get goalCheckInNoteKeptSeparate =>
      'Se guarda aparte de tu nota escrita';

  @override
  String goalCheckInRecordedOn(String date, String time) {
    return 'Grabado el $date, $time';
  }

  @override
  String get goalCheckInRecorderBusyBody =>
      'Detenla aquí y se guardará donde se inició. Después podrás hablar.';

  @override
  String get goalCheckInSave => 'Guardar registro';

  @override
  String get goalCheckInsEmptyInvitation =>
      'Cuéntale a tu coach qué está pasando de verdad: treinta segundos, con tus palabras, cuando merezca la pena.';

  @override
  String get goalCheckInSessionEdit => 'Editar tiempo';

  @override
  String get goalCheckInSessionPause => 'Pausar';

  @override
  String goalCheckInSessionPaused(String elapsed) {
    return 'En pausa · $elapsed';
  }

  @override
  String get goalCheckInSessionResume => 'Reanudar';

  @override
  String goalCheckInSessionRunning(String elapsed) {
    return 'Reflexionando · $elapsed';
  }

  @override
  String get goalCheckInShowTimer => 'Mostrar cronómetro';

  @override
  String get goalCheckInsLoadFailed => 'Tus registros no se cargaron.';

  @override
  String get goalCheckInsSeeAll => 'Ver todos los registros';

  @override
  String get goalCheckInsTitle => 'Registros';

  @override
  String goalCheckInsTitleWithCount(int count) {
    return 'Registros · $count';
  }

  @override
  String get goalCheckInStopRunning => 'Detener esa grabación';

  @override
  String get goalCheckInTimeQuickPickHint => '¿Cuánto te llevó este registro?';

  @override
  String goalCheckInTimeSemanticsLabel(String label) {
    return 'Tiempo dedicado: $label';
  }

  @override
  String get goalCheckInTimeSpentTitle => 'Tiempo dedicado';

  @override
  String goalCheckInTimeSpentValue(String label) {
    return 'Tiempo dedicado · $label';
  }

  @override
  String get goalCheckInTranscriptionOff =>
      'Las actualizaciones automáticas están desactivadas para esta meta, así que tu registro no se transcribió. Toca Reintentar para transcribirlo ahora.';

  @override
  String get goalCheckInUnderAMinute => '< 1 min';

  @override
  String get goalCheckInWritePlaceholder => '¿Qué está pasando?';

  @override
  String goalCoachBehind(String title, int done, int target) {
    return '$title va con retraso: $done de $target.';
  }

  @override
  String goalCoachNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objetivos te necesitan hoy.',
      one: 'Un objetivo te necesita hoy.',
    );
    return '$_temp0';
  }

  @override
  String get goalCoachNothingToday => 'Hoy nada te necesita.';

  @override
  String get goalCoachPlayAloud => 'Escuchar en voz alta';

  @override
  String get goalCoachTitle => 'Tu coach';

  @override
  String get goalCoachTodayDone => 'Con esto, hoy está hecho.';

  @override
  String get goalCoarseHealthBehind => 'Con retraso';

  @override
  String get goalCoarseHealthNotEnoughData => 'Datos insuficientes';

  @override
  String get goalCompositeLastSevenDays => 'Últimos 7 días';

  @override
  String goalCompositeProgressSummary(
    int metCount,
    int dimensionCount,
    int requiredCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      requiredCount,
      locale: localeName,
      other: '$requiredCount requeridas',
      one: '1 requerida',
    );
    return 'Ayer: $metCount de $dimensionCount dimensiones · $_temp0.';
  }

  @override
  String get goalCompositeProgressTitle => 'todo el objetivo';

  @override
  String get goalCreateFailed =>
      'No se pudo guardar el objetivo; inténtalo de nuevo.';

  @override
  String get goalCreateHabitCountLabel => 'Veces cada 7 días (cada hábito)';

  @override
  String get goalCreateHabitCountRange => 'El número debe estar entre 1 y 7.';

  @override
  String get goalCreateHabitsLabel => 'Hábitos a seguir';

  @override
  String get goalCreateHabitsLoadFailed =>
      'No se pudieron cargar tus hábitos ahora mismo; inténtalo de nuevo en un momento.';

  @override
  String get goalCreateNameLabel => 'Nombre';

  @override
  String get goalCreateSaveButton => 'Crear objetivo';

  @override
  String get goalCreateStatementLabel => 'Enunciado del objetivo';

  @override
  String get goalCreateStepsTargetLabel => 'Pasos medios al día';

  @override
  String get goalCreateTypeHabits => 'Rutina de hábitos';

  @override
  String get goalCreateTypeSteps => 'Pasos diarios (semana móvil)';

  @override
  String get goalCreateValidationMissing =>
      'Dale un nombre al objetivo y al menos un criterio.';

  @override
  String goalDayCheckInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros',
      one: '1 registro',
    );
    return '$_temp0';
  }

  @override
  String goalDaysActionsSummary(int met, int total) {
    return 'Ayer: $met de $total hechas.';
  }

  @override
  String goalDaysToRecover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Necesitas $count días completados con éxito para volver a encarrilarte',
      one: 'Necesitas 1 día completado con éxito para volver a encarrilarte',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteConfirmButton => 'Eliminar objetivo';

  @override
  String get goalDeleteDialogContent =>
      'Esto quita el objetivo y su coach de tu lista en todos tus dispositivos. No se puede deshacer.';

  @override
  String get goalDeleteDialogTitle => '¿Eliminar este objetivo?';

  @override
  String get goalDeleteMenuItem => 'Eliminar objetivo';

  @override
  String goalDetailAlsoInGoal(String goals) {
    return 'También en $goals';
  }

  @override
  String get goalDetailCompletionRateTitle =>
      'Tasa de cumplimiento del objetivo';

  @override
  String get goalDetailGoalDaysTitle => 'Días del objetivo';

  @override
  String get goalDetailHealthUnavailable =>
      'No se pudo cargar el estado de este objetivo ahora mismo.';

  @override
  String get goalDetailNoReport =>
      'Aún no hay informe. Tu coach escribirá uno tras el primer cambio que importe.';

  @override
  String get goalDetailNotFound => 'Este objetivo ya no existe.';

  @override
  String goalDetailReadAsOf(String ago) {
    return 'actualizado $ago';
  }

  @override
  String get goalDetailSayingTitle => 'Lo que dice tu agente';

  @override
  String get goalDetailSignalsTitle => 'Mediciones';

  @override
  String get goalDetailStatementLabel => 'Tu objetivo';

  @override
  String get goalDetailThisWeekTitle => 'Esta semana';

  @override
  String get goalDetailTimelineTitle => 'Interacciones';

  @override
  String get goalDetailUpdateFailed => 'La última actualización falló';

  @override
  String goalDetailUpdateFailedWithReason(String reason) {
    return 'La última actualización falló — $reason';
  }

  @override
  String get goalDetailWatchingSignals =>
      'Tu coach solo ve lo que aparece aquí.';

  @override
  String get goalDetailWatchingTitle => 'Observa';

  @override
  String get goalDimensionCategoryTimeSource => 'Tiempo de categoría rastreado';

  @override
  String get goalDimensionCheckInTimeSource =>
      'Tiempo dedicado a los registros';

  @override
  String goalDimensionHabitReading(int currentCount, int targetCount) {
    return '$currentCount de $targetCount esta ventana';
  }

  @override
  String goalDimensionHabitReadingOverTarget(
    int currentCount,
    int targetCount,
  ) {
    return '$currentCount esta ventana · objetivo $targetCount';
  }

  @override
  String goalDimensionHabitReadingOverTargetWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount · objetivo $targetCount · $window';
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
  String get goalDimensionHabitSource => 'Completaciones de hábitos';

  @override
  String get goalDimensionHealthSource => 'Datos de salud';

  @override
  String get goalDimensionLabelTimeSource => 'Tiempo registrado por etiqueta';

  @override
  String get goalDimensionMeasurableSource => 'tu medible';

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
  String get goalDimensionNeedsAttentionStatus => 'necesita atencion';

  @override
  String get goalDimensionNoDataNote =>
      'Aún no hay datos suficientes para juzgar esta dimensión.';

  @override
  String get goalDimensionOnTargetTodayStatus => 'Dentro del objetivo hoy';

  @override
  String get goalDimensionOnTrackStatus => 'En camino';

  @override
  String get goalDimensionRecordedByAgent =>
      'Dicho por ti y registrado tras tu aprobación.';

  @override
  String goalDimensionRecordedByAgentDetails(
    String agentName,
    String recordedAt,
  ) {
    return 'Dicho por ti, grabado por $agentName, $recordedAt';
  }

  @override
  String goalDimensionRollingAverageRow(String name) {
    return '$name · media de 7 días';
  }

  @override
  String goalDominantIssueBadge(Object dimensionName) {
    return '$dimensionName necesita atención';
  }

  @override
  String get goalEarlierDayAction => 'Día anterior';

  @override
  String goalEarlierDayMarked(String day) {
    return 'Marcado como hecho para $day';
  }

  @override
  String get goalEarlierDaysTitle => 'Marcar un día anterior como hecho';

  @override
  String get goalFormAddDimension => 'Agregar dimensión';

  @override
  String get goalFormAddSignal => 'Añadir algo que seguir';

  @override
  String get goalFormBloodPressureSource =>
      'Sistólica y diastólica · mmHg · promedio de 7 días';

  @override
  String get goalFormBriefingLanguageAutomatic => 'Automático';

  @override
  String goalFormBriefingLanguageAutomaticNamed(String language) {
    return 'Automático · $language';
  }

  @override
  String get goalFormBriefingLanguageHelper =>
      'El idioma en el que escribo tus resúmenes. Automático sigue tu diario.';

  @override
  String get goalFormBriefingLanguageLabel => 'Idioma de los resúmenes';

  @override
  String goalFormBriefingLanguageSuggestion(String language) {
    return 'Tu diario ahora está en $language.';
  }

  @override
  String goalFormBriefingLanguageUse(String language) {
    return 'Usar $language';
  }

  @override
  String goalFormCalendarWeekNote(String habits) {
    return 'Se cuenta de lunes a domingo: $habits.';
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
    return '$categoryName: $direction $target $_temp0 por semana móvil';
  }

  @override
  String get goalFormCategoryTimeSource =>
      'Tiempo registrado · horas por semana móvil';

  @override
  String get goalFormCategoryTimeTarget => 'Horas por semana móvil';

  @override
  String get goalFormCheckInMinutesPerDay => 'Minutos al día';

  @override
  String get goalFormCheckInMinutesPerWeek => 'Minutos por semana';

  @override
  String get goalFormCheckInsAreSubstanceSubtitle =>
      'No solo a si hiciste el registro.';

  @override
  String get goalFormCheckInsAreSubstanceTitle =>
      'Responderé a lo que me cuentes';

  @override
  String goalFormCheckInTimeCadence(num minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min de registros al día';
  }

  @override
  String get goalFormCheckInTimeSignal =>
      'minutos dedicados a registros sobre esta meta';

  @override
  String get goalFormCheckInTimeTitle => 'Tiempo de registro';

  @override
  String get goalFormChooseHabit => 'Elegir un hábito existente';

  @override
  String get goalFormCompositeAll => 'Todas las dimensiones';

  @override
  String get goalFormCompositeAllHint =>
      'Más estricto: se deben cumplir todas las dimensiones.';

  @override
  String get goalFormCompositeAny => 'Cualquier dimensión';

  @override
  String get goalFormCompositeAnyHint =>
      'Más flexible: una dimensión cumplida es suficiente.';

  @override
  String goalFormCompositeAtLeast(int requiredCount, int dimensionCount) {
    return 'Al menos $requiredCount de $dimensionCount';
  }

  @override
  String get goalFormCompositeAtLeastHint =>
      'Elige cuántas dimensiones deben cumplirse.';

  @override
  String get goalFormCompositeRule => 'Cómo se une este objetivo';

  @override
  String get goalFormConfirmTitle => 'Conoce a tu coach';

  @override
  String get goalFormContinue => 'Continuar';

  @override
  String get goalFormCostHonesty =>
      'Usa tu proveedor de IA configurado. Puedes ver cuánto ha costado en cualquier momento en la página de este objetivo.';

  @override
  String get goalFormDecreaseTarget => 'Reducir el objetivo semanal';

  @override
  String get goalFormDefaultPersonaName => 'Juno';

  @override
  String get goalFormDiastolicTarget => 'Diastólica (mmHg)';

  @override
  String get goalFormDirectionAtLeast => 'Como mínimo';

  @override
  String get goalFormDirectionAtMost => 'Como máximo';

  @override
  String get goalFormDiscardChangesMessage =>
      '¿Descartar tus cambios en este objetivo? La versión guardada queda como está.';

  @override
  String get goalFormEditTitle => 'Editar objetivo';

  @override
  String goalFormEditVersion(int version) {
    return 'Esto inicia la versión $version. Se conserva tu historial.';
  }

  @override
  String get goalFormExampleGym => 'ir al gimnasio dos veces por semana';

  @override
  String get goalFormExampleHealth =>
      'mantener mi presión arterial bajo control';

  @override
  String get goalFormExampleRead => 'leer antes de dormir';

  @override
  String get goalFormExampleWalk => 'caminar más';

  @override
  String get goalFormFooter =>
      'Puedes renombrar, reajustar, pausar o eliminar este objetivo cuando quieras.';

  @override
  String get goalFormGenericIntentionWords =>
      'y,constante,consistente,diario,diaria,día,días,cada,objetivo,meta,hábito,mes,mensual,meses,por,regular,rutina,tiempo,vez,veces,semana,semanal,semanas,año,anual,años,regularmente,diariamente,semanalmente,mensualmente,anualmente,hábitos,metas,rutinas';

  @override
  String get goalFormGoalNameLabel => 'Nombre del objetivo';

  @override
  String get goalFormGoalSectionTitle => 'Tu objetivo';

  @override
  String goalFormHabitCadence(String habit, int count) {
    return '$habit ($count de los últimos 7 días)';
  }

  @override
  String get goalFormHabitSignal => 'cuenta cuando marcas el hábito';

  @override
  String get goalFormHealthBloodPressureDiastolic =>
      'Presión arterial diastólica';

  @override
  String get goalFormHealthBloodPressureSystolic =>
      'Presión arterial sistólica';

  @override
  String goalFormHealthCadence(
    String healthName,
    String direction,
    String target,
    String unitName,
  ) {
    return '$healthName: promedio de 7 días $direction $target $unitName';
  }

  @override
  String get goalFormHealthData => 'Datos de salud';

  @override
  String get goalFormHealthReadingsSignal => 'usa tus valores medidos';

  @override
  String goalFormHealthSource(String unitName) {
    return 'Datos de salud · $unitName · promedio de 7 días';
  }

  @override
  String goalFormHealthTarget(String unitName) {
    return 'Objetivo ($unitName)';
  }

  @override
  String get goalFormHealthWeight => 'Peso';

  @override
  String get goalFormIncreaseTarget => 'Aumentar el objetivo semanal';

  @override
  String get goalFormIntentionHelper =>
      'Dilo a tu manera: así hablará tu coach de ello.';

  @override
  String get goalFormIntentionHint =>
      'Ir al gimnasio dos veces por semana y mantener mis ejercicios matutinos.';

  @override
  String get goalFormIntentionPrompt => '¿Hacia qué quieres avanzar?';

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
    return '$labelName: $direction $target $_temp0 al día';
  }

  @override
  String get goalFormLabelTimeSource =>
      'Tiempo registrado con esta etiqueta · horas al día';

  @override
  String get goalFormLabelTimeTarget => 'Horas al día';

  @override
  String get goalFormMappingIntro =>
      'Elige qué cuenta e indica los valores que encajan con tu objetivo.';

  @override
  String get goalFormMappingTitle => 'Esto es lo que puedo observar';

  @override
  String goalFormMeasurableCadence(String measurableName, String target) {
    return '$measurableName: $target por semana móvil';
  }

  @override
  String goalFormMeasurableSource(String unitName) {
    return 'Tu medible · $unitName';
  }

  @override
  String get goalFormMeasurementVerbs =>
      'medir,mide,medido,medición,registrar,registra,registrado,registro,anotar,anota,anotado,controlar,controla,controlado,control,revisar,revisa,revisado,monitorear,monitorea,monitoreado,seguir,sigue,seguimiento,tomar,toma';

  @override
  String get goalFormNoHabits => 'Aún no hay hábitos activos disponibles.';

  @override
  String get goalFormOpenHabits => 'Crear primero un hábito';

  @override
  String get goalFormPersonaLabel => 'Nombre de tu coach';

  @override
  String get goalFormPreservedCriteriaSummary =>
      'Lo que se sigue y el calendario se conservarán exactamente.';

  @override
  String goalFormProgress(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get goalFormRefusalBody =>
      'Añade algo que seguir: un hábito, una medición o el tiempo dedicado a tus registros.';

  @override
  String get goalFormRefusalTitle => '¿Cómo quieres hacer el seguimiento?';

  @override
  String goalFormRestatement(String signals) {
    return 'Seguiré $signals.';
  }

  @override
  String get goalFormRollingNote =>
      'Los objetivos semanales cuentan hoy y los 6 días anteriores.';

  @override
  String get goalFormRollingNoteOthers =>
      'Los demás objetivos semanales cuentan hoy y los 6 días anteriores.';

  @override
  String get goalFormSaveChanges => 'Guardar nueva versión';

  @override
  String get goalFormStatementInWordsLabel => 'Con tus palabras';

  @override
  String get goalFormStatementLabel => 'Tu objetivo, en tus palabras';

  @override
  String goalFormStepsCadence(String target) {
    return '$target pasos diarios de media en 7 días';
  }

  @override
  String get goalFormStepsDailyTarget => 'Objetivo diario';

  @override
  String get goalFormStepsSignal => 'recuento automático de pasos';

  @override
  String get goalFormSuggestedSignals => 'Sugeridas';

  @override
  String get goalFormSystolicTarget => 'Sistólica (mmHg)';

  @override
  String get goalFormUnsupportedCriteria =>
      'Este objetivo usa una relación que este editor no puede modificar con seguridad. Aun así puedes cambiar el nombre del objetivo, la intención y el coach.';

  @override
  String get goalFormValidationIdentity =>
      'Pon nombre al objetivo y a su agente.';

  @override
  String get goalFormValidationIntention =>
      'Primero describe hacia qué quieres avanzar.';

  @override
  String get goalFormValidationMapping =>
      'Elige al menos una cosa que tu coach pueda ver de verdad.';

  @override
  String get goalFormValidationPersona => 'Ponle un nombre a tu coach.';

  @override
  String get goalFormValidationTarget => 'Define un objetivo para continuar.';

  @override
  String get goalFormValidationTitle => 'Ponle nombre a tu objetivo.';

  @override
  String goalFormWeeklyTarget(int count) {
    return '$count×/semana';
  }

  @override
  String get goalFormYourMeasurables => 'Tus mensurables';

  @override
  String get goalHabitAdd => 'Añadir un hábito';

  @override
  String get goalHabitCheckOffAction => 'Marcar hecho';

  @override
  String goalHabitCheckOffSuggestion(String dimension) {
    return '$dimension registrado hoy — ¿marcar este hábito?';
  }

  @override
  String get goalHabitChecksOff => 'Se marca con';

  @override
  String get goalHabitDays => 'Días ya hechos';

  @override
  String goalHabitDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días ya hechos',
      one: '1 día ya hecho',
    );
    return '$_temp0';
  }

  @override
  String get goalHabitDaysEarlier => 'Ver días anteriores';

  @override
  String get goalHabitDaysHelp =>
      'Toca un día para añadirlo o quitarlo. Los días ya registrados no cambian.';

  @override
  String goalHabitDaysSaid(String words) {
    return 'Deducido de «$words». Compruébalo.';
  }

  @override
  String goalHabitDoneProposalSummary(String title, String day) {
    return 'Marcar como hecho: $title, $day';
  }

  @override
  String get goalHabitEveryDay => 'Todos los días';

  @override
  String get goalHabitExisting => 'Ya está en tus hábitos';

  @override
  String get goalHabitMakeNew => 'Crear un hábito nuevo';

  @override
  String goalHabitMatchDone(int count) {
    return 'Hecho $count de los últimos 28 días';
  }

  @override
  String goalHabitMayBe(String name) {
    return 'Puede que ya lo tengas: $name';
  }

  @override
  String get goalHabitMayExist => 'Puede que ya lo tengas';

  @override
  String get goalHabitName => 'Lo que haces';

  @override
  String get goalHabitPickSignals => 'Elegir medidas';

  @override
  String get goalHabitReview => 'Revisar y cambiar';

  @override
  String get goalHabitTitle => 'Hábito';

  @override
  String get goalHealthTrendDown => 'A la baja';

  @override
  String get goalHealthTrendFlat => 'Se mantiene';

  @override
  String get goalHealthTrendUp => 'En aumento';

  @override
  String goalHomeCatchUp(String name) {
    return 'Hoy para ponerte al día: $name';
  }

  @override
  String goalHomeCountDays(int done, int target, int days) {
    return '$done de $target en $days días';
  }

  @override
  String goalHomeCountMonth(int done, int target) {
    return '$done de $target este mes';
  }

  @override
  String goalHomeCountWeek(int done, int target) {
    return '$done de $target esta semana';
  }

  @override
  String get goalHomeGroupAnyDay => 'Cualquier día de esta semana';

  @override
  String get goalHomeGroupNotToday => 'Hoy no';

  @override
  String goalHomeMarkedDone(String name) {
    return 'Marcado como hecho: $name';
  }

  @override
  String goalHomeNextStepOn(String day, String title) {
    return '$day: $title';
  }

  @override
  String goalHomeNextStepSince(String day, String title) {
    return 'Desde el $day, siguiente paso: $title';
  }

  @override
  String goalHomeNextStepToday(String title) {
    return 'Hoy, siguiente paso: $title';
  }

  @override
  String goalHomeTodayItem(String name) {
    return 'Hoy: $name';
  }

  @override
  String goalHomeToLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hoy: $count hábitos por registrar',
      one: 'Hoy: 1 hábito por registrar',
    );
    return '$_temp0';
  }

  @override
  String goalHomeToLogAnyDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hábitos por registrar',
      one: '1 hábito por registrar',
    );
    return '$_temp0';
  }

  @override
  String get goalLogTodayLinkedHint => 'Se actualiza desde su fuente vinculada';

  @override
  String get goalLogTodayTitle => 'Registrar hoy';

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
        'missing': '$date: sin valor; objetivo $target',
        'met': '$date: $value; objetivo $target; cumplido',
        'other': '$date: $value; objetivo $target; no cumplido',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalMetricLegendOffTarget => 'Fuera de objetivo';

  @override
  String get goalMetricLegendOnTarget => 'En objetivo';

  @override
  String get goalNextStepAdd => 'Añadir siguiente paso';

  @override
  String get goalNextStepAddFailed => 'No se pudo añadir el siguiente paso.';

  @override
  String get goalNextStepAllDone =>
      'Todos los pasos hasta ahora están hechos. ¿Qué viene después?';

  @override
  String goalNextStepDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hechos',
      one: '1 hecho',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepDue(String date) {
    return 'Para el $date';
  }

  @override
  String goalNextStepMoreOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count más por hacer',
      one: '1 más por hacer',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepProposalSummary(String title) {
    return 'Siguiente paso: $title';
  }

  @override
  String get goalNextStepTitle => 'Siguiente paso';

  @override
  String get goalNextStepUntitled => 'Tarea sin título';

  @override
  String get goalNudgeStatusDismissed => 'Descartado';

  @override
  String get goalNudgeStatusExpired => 'Caducado';

  @override
  String get goalNudgeStatusRetired => 'Retirado';

  @override
  String get goalNudgeStatusSuperseded => 'Reemplazado';

  @override
  String get goalOffTrackNotificationBody => 'Un buen momento para retomarlo.';

  @override
  String goalOffTrackNotificationTitle(String goal) {
    return '$goal: vas con retraso';
  }

  @override
  String get goalPageLoadFailed => 'La página de este objetivo no se cargó.';

  @override
  String goalPanelAddTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Añadir a hoy',
        'yesterday': 'Añadir a ayer',
        'other': 'Añadir al $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelAlreadyCounted => 'Ya cuenta';

  @override
  String goalPanelAnotherFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Otra grabación para hoy',
        'yesterday': 'Otra grabación para ayer',
        'other': 'Otra grabación para el $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelConfirmFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Confirmar para hoy',
        'yesterday': 'Confirmar para ayer',
        'other': 'Confirmar para el $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCounted => 'Cuenta';

  @override
  String goalPanelCountedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Cuenta para hoy',
        'yesterday': 'Cuenta para ayer',
        'other': 'Cuenta para el $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCountedWithout => 'Marcado como hecho sin registro.';

  @override
  String goalPanelDiscardBody(String length) {
    return '$length grabados. No se pueden recuperar.';
  }

  @override
  String get goalPanelDontCount => 'No contar';

  @override
  String get goalPanelFullRecording => 'Grabación completa';

  @override
  String get goalPanelHereNow => 'La grabación está aquí ahora';

  @override
  String get goalPanelKeep => 'Conservarla';

  @override
  String goalPanelLastDays(int done, int days) {
    return '$done de los últimos $days días';
  }

  @override
  String get goalPanelListen => 'Escuchar';

  @override
  String get goalPanelMoveAfterStop => 'Podrás moverla cuando pares.';

  @override
  String get goalPanelMoveCounted =>
      'No se reemplaza nada. Cuenta para el día que elijas.';

  @override
  String goalPanelMoveTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Pasarla a hoy',
        'yesterday': 'Pasarla a ayer',
        'other': 'Pasarla al $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelMoveWaiting =>
      'No se reemplaza nada. Luego la confirmas.';

  @override
  String get goalPanelNothingYet => 'Nada todavía';

  @override
  String get goalPanelOpenNote => 'Abrir nota';

  @override
  String get goalPanelOwnWords => 'En tus palabras';

  @override
  String goalPanelPausedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'En pausa para hoy',
        'yesterday': 'En pausa para ayer',
        'other': 'En pausa para el $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Grabar para hoy',
        'yesterday': 'Grabar para ayer',
        'other': 'Grabar para el $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Grabando para hoy',
        'yesterday': 'Grabando para ayer',
        'other': 'Grabando para el $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingWaiting(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Revisa la grabación para hoy',
        'yesterday': 'Revisa la grabación para ayer',
        'other': 'Revisa la grabación para el $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelSavedAdd => 'Guardada, pero aún sin añadir.';

  @override
  String get goalPanelSavedConfirm => 'Guardada. Confirma para que cuente.';

  @override
  String goalPanelSavedConfirmFirst(int count) {
    return 'Guardada. 1 de $count por confirmar.';
  }

  @override
  String get goalPanelSummary => 'Resumen';

  @override
  String get goalPanelSummaryComing => 'En tus palabras. Llega un resumen.';

  @override
  String goalPatternBusiestHour(String hour) {
    return 'La mayoría de las sesiones comienzan alrededor de $hour:00. Abra Insights para un análisis más profundo.';
  }

  @override
  String get goalPatternTitle => 'Patrón de sincronización';

  @override
  String get goalPendingProposalBadge => 'Propuesta pendiente';

  @override
  String get goalPickerSearchHint => 'Buscar objetivos';

  @override
  String get goalProgressAgesOut => 'sale esta noche';

  @override
  String goalProgressCompactSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días logrados en la ventana de siete días',
      one: '1 día logrado en la ventana de siete días',
      zero: 'Ningún día logrado en la ventana de siete días',
    );
    return '$_temp0';
  }

  @override
  String get goalProgressDone => 'hecho · objetivo cumplido';

  @override
  String get goalProgressHabitDayNoEntry => 'Sin registro';

  @override
  String goalProgressHabitDaySemantics(String date, String outcome) {
    return '$date: $outcome';
  }

  @override
  String goalProgressHabitTarget(int count) {
    return '$count× cada 7 días';
  }

  @override
  String goalProgressHabitTargetWindow(int count, String window) {
    return '$count× · $window';
  }

  @override
  String get goalProgressPartial => 'hecho · objetivo aún pendiente';

  @override
  String get goalProgressStripLoading =>
      'El registro diario aún se está cargando';

  @override
  String get goalProgressToday => 'hoy';

  @override
  String get goalPromiseAdd => 'Añadir una promesa';

  @override
  String get goalPromiseEdit => 'Cambiar tu promesa';

  @override
  String get goalPromiseKeep => 'Hoy la cumplí';

  @override
  String goalPromiseKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cumplida $count veces esta semana',
      one: 'Cumplida una vez esta semana',
    );
    return '$_temp0';
  }

  @override
  String get goalPromiseKeptToday => 'Cumplida hoy';

  @override
  String get goalPromiseThenHint =>
      'Me pongo las zapatillas y camino diez minutos';

  @override
  String get goalPromiseThenLabel => 'Lo que hago entonces';

  @override
  String get goalPromiseTitle => 'Tu promesa';

  @override
  String get goalPromiseWhenHint => 'Cuando quiera saltarme una carrera';

  @override
  String get goalPromiseWhenLabel => 'Cuando se ponga difícil';

  @override
  String get goalQuestionBannerCta => 'Responder en el chat';

  @override
  String get goalQuestionBannerHeadline => 'Tu coach tiene una pregunta';

  @override
  String get goalQuestionDismiss => 'Descartar la pregunta';

  @override
  String get goalReadingAboveTarget => 'Por encima del objetivo';

  @override
  String goalReadingAboveTargetNamed(String name) {
    return '$name: por encima del objetivo';
  }

  @override
  String goalReadingAverage(String average, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$average de media, de $_temp0 con mediciones. Objetivo: $target.';
  }

  @override
  String get goalReadingBelowTarget => 'Por debajo del objetivo';

  @override
  String goalReadingBelowTargetNamed(String name) {
    return '$name: por debajo del objetivo';
  }

  @override
  String goalReadingFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0 con mediciones hasta ahora. Con mediciones en algunos días más, la media será justa.';
  }

  @override
  String goalReadingFewNamed(String name) {
    return '$name: muy pocas mediciones';
  }

  @override
  String goalReadingNone(String date) {
    return 'Ninguna medición reciente. La última es del $date.';
  }

  @override
  String get goalReadingOnTarget => 'En el objetivo';

  @override
  String get goalRecordOfferConflict =>
      'Ya registró este valor medible uno de estos días. Pregunte qué se debe conservar antes de grabar cualquier cosa.';

  @override
  String get goalRecordOfferDeselectRow => 'Deseleccionar fila';

  @override
  String get goalRecordOfferDismiss => 'Descartar';

  @override
  String get goalRecordOfferEstimatedSplit =>
      'División estimada: editar si es necesario';

  @override
  String get goalRecordOfferIntro =>
      'Encontré una cantidad en lo que dijiste. Comprueba los valores antes de registrar nada.';

  @override
  String get goalRecordOfferInvalidValue =>
      'Introduzca un valor mayor que cero.';

  @override
  String get goalRecordOfferNothingSelected =>
      'Elija al menos una fila para registrar.';

  @override
  String goalRecordOfferOverline(String agentName, String measurableName) {
    return '$agentName ofrece · registrar en $measurableName';
  }

  @override
  String goalRecordOfferProvenance(String agentName) {
    return 'Dicho por ti, grabado por $agentName';
  }

  @override
  String goalRecordOfferReceipt(int entryCount, String agentName) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount registros',
      one: '1 registro',
    );
    return 'Grabado · $_temp0 · dicho por ti, grabado por $agentName';
  }

  @override
  String goalRecordOfferRecordMany(int entryCount) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount entradas',
      one: '1 entrada',
    );
    return 'Registrar $_temp0';
  }

  @override
  String get goalRecordOfferRecordOne => 'Registrar entrada';

  @override
  String get goalRecordOfferSelectRow => 'Seleccionar fila';

  @override
  String goalReliabilityWeeks(int achieved) {
    return '$achieved / 6 semanas';
  }

  @override
  String goalReportReflectionAnswers(String dates) {
    return 'Sobre tus registros: $dates';
  }

  @override
  String get goalReportSectionChange => 'Último cambio';

  @override
  String get goalReportSectionCoverage => 'Cobertura de datos';

  @override
  String get goalReportSectionNext => 'Lo siguiente';

  @override
  String get goalReportSectionReflection => 'De tus registros';

  @override
  String get goalReportSectionStanding => 'Cómo va';

  @override
  String get goalReportSectionWindow => 'La ventana más amplia';

  @override
  String goalSentTo(String provider) {
    return 'Se envía a $provider';
  }

  @override
  String get goalSetupAlsoRemember => 'También recordaré';

  @override
  String goalSetupAtLeast(String measure, String target) {
    return '$measure: al menos $target';
  }

  @override
  String goalSetupAtMost(String measure, String target) {
    return '$measure: como máximo $target';
  }

  @override
  String get goalSetupByHand => 'Rellenarlo yo';

  @override
  String goalSetupCaption(int number) {
    return 'Nuevo objetivo. Pregunta $number';
  }

  @override
  String get goalSetupCaptionProposal => 'Nuevo objetivo. Último paso';

  @override
  String get goalSetupCaptionThinking => 'Nuevo objetivo. Casi listo';

  @override
  String get goalSetupChangeAnswer => 'Cambiar la respuesta anterior';

  @override
  String goalSetupChangePart(String label, String text) {
    return 'Cambiar $label: $text';
  }

  @override
  String get goalSetupFailed =>
      'Ahora no he podido prepararlo. Tus respuestas siguen aquí.';

  @override
  String get goalSetupFinish => 'Eso es todo';

  @override
  String get goalSetupHabits => 'Lo que harás';

  @override
  String get goalSetupHeardRight =>
      '¿Te he oído bien? Si no, cambia las palabras y envía.';

  @override
  String get goalSetupLessOften => 'Menos veces';

  @override
  String get goalSetupMakeHabit => 'Convertir en hábito';

  @override
  String get goalSetupMeasurablesHelp =>
      'Solo se envían las que elijas, con nombre y unidad. Los valores que registraste se quedan aquí.';

  @override
  String get goalSetupMedicineCaution =>
      'Esto trata de cambiar tu medicación, así que lo dejé fuera del plan. Pregunta a tu médico o farmacéutico antes de cambiar nada.';

  @override
  String get goalSetupMoreOften => 'Más veces';

  @override
  String get goalSetupMySuggestion => 'Mi sugerencia';

  @override
  String get goalSetupNextThinking => 'Déjame pensar la siguiente pregunta.';

  @override
  String get goalSetupNoModel =>
      'Necesito un modelo para preparar tu objetivo. Elige uno en Ajustes o rellénalo tú.';

  @override
  String goalSetupNoTarget(String measure) {
    return '$measure: aún sin objetivo';
  }

  @override
  String get goalSetupPartGoal => 'Objetivo';

  @override
  String get goalSetupPartsHint => 'Toca una parte para cambiarla.';

  @override
  String get goalSetupPartWatch => 'Lo que seguimos';

  @override
  String goalSetupProposalLine(String title) {
    return 'Este es tu objetivo: $title. ¿Empezamos?';
  }

  @override
  String get goalSetupQuestionWant => '¿Qué quieres este año?';

  @override
  String get goalSetupQuestionWantHelp =>
      'Dilo o escríbelo como se lo contarías a un amigo.';

  @override
  String goalSetupSaved(String answer) {
    return 'Anotado: $answer';
  }

  @override
  String get goalSetupSaveFailed => 'No ha funcionado. No se ha perdido nada.';

  @override
  String get goalSetupShowMeasurables => 'Mostrar mis medidas al coach';

  @override
  String get goalSetupSkip => 'Saltar esta pregunta';

  @override
  String get goalSetupSound => 'Sonido';

  @override
  String get goalSetupStart => 'Sí, empezar';

  @override
  String get goalSetupTargetKilograms => 'Objetivo en kilogramos';

  @override
  String get goalSetupTargetLower => 'Número inferior';

  @override
  String get goalSetupTargetUpper => 'Número superior';

  @override
  String get goalSetupThinking => 'Estoy preparando tu objetivo.';

  @override
  String goalSetupTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces por semana',
      one: 'Una vez por semana',
    );
    return '$_temp0';
  }

  @override
  String get goalSetupTitle => 'Nuevo objetivo';

  @override
  String get goalSetupTryAgain => 'Intentar de nuevo';

  @override
  String goalSetupUpperOverLower(String upper, String lower) {
    return '$upper sobre $lower';
  }

  @override
  String get goalSetupWatchBloodPressure => 'Presión arterial';

  @override
  String get goalSetupWriteHere => 'Escribe aquí';

  @override
  String get goalsLoadFailed => 'Tus objetivos no se cargaron.';

  @override
  String get goalStaysOnDevices => 'Se queda en tus dispositivos';

  @override
  String goalTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get goalTodayBriefingTitle => 'Hoy';

  @override
  String get goalTodayRecorded => 'Registrado hoy';

  @override
  String get goalTodaySessionAnswerDone => 'Hecho';

  @override
  String get goalTodaySessionAnswerSkipped => 'Saltado hoy';

  @override
  String get goalTodaySessionBackDay => 'Volver a tu día';

  @override
  String get goalTodaySessionBackGoals => 'Volver a tus objetivos';

  @override
  String goalTodaySessionCaption(int number, int total) {
    return 'Hoy. Objetivo $number de $total';
  }

  @override
  String get goalTodaySessionCaptionEnd => 'Hoy. Terminado';

  @override
  String get goalTodaySessionEnd => 'Eso es hoy.';

  @override
  String goalTodaySessionEndTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas esperan en tu día.',
      one: 'Una tarea espera en tu día.',
    );
    return '$_temp0';
  }

  @override
  String get goalTodaySessionLater => 'Más tarde hoy';

  @override
  String get goalTodaySessionOpen => 'Repasar objetivos';

  @override
  String get goalTodaySessionQuestion =>
      '¿Ya está hecho, o lo harás más tarde hoy?';

  @override
  String get goalTodaySessionSavedTitle => 'Guardado';

  @override
  String get goalTodaySessionSkipToday => 'Saltar hoy';

  @override
  String get goalTryAgain => 'Inténtalo de nuevo';

  @override
  String get goalUnitHours => 'h';

  @override
  String get goalUnitMinutes => 'min';

  @override
  String get goalUnsupportedCriterionBody =>
      'Este objetivo mide algo que esta versión de Lotti aún no puede leer, así que su progreso no se actualiza aquí y no puedes editarlo en este dispositivo. Tus otros dispositivos lo mantienen al día.';

  @override
  String get goalUnsupportedCriterionTitle =>
      'Actualiza para ver este objetivo completo';

  @override
  String goalWatchingMetric(String windowLabel) {
    return 'Actualizaciones desde su fuente vinculada · $windowLabel';
  }

  @override
  String get goalWindowCalendarMonth => 'mes natural';

  @override
  String get goalWindowCalendarWeek => 'semana natural';

  @override
  String goalWindowRollingDays(int count) {
    return '$count días móviles';
  }

  @override
  String get goalWindowSingleDay => 'un solo día';

  @override
  String get goMenuTitle => 'Ir';

  @override
  String get habitActiveFromLabel => 'Fecha de inicio';

  @override
  String get habitActiveSwitchDescription =>
      'Se muestra en la página de Hábitos';

  @override
  String get habitArchivedLabel => 'Archivado';

  @override
  String habitAutoCompletedBody(String signal) {
    return 'Marcado automáticamente a partir de $signal.';
  }

  @override
  String habitAutoCompletedCaption(String signal, String time) {
    return 'Marcado a partir de $signal a las $time';
  }

  @override
  String habitAutoCompletedGroupTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hábitos marcados automáticamente',
      one: '1 hábito marcado automáticamente',
    );
    return '$_temp0';
  }

  @override
  String habitAutoCompletedLateBody(String signal, String day) {
    return '$signal llegó tarde; cuenta para el $day.';
  }

  @override
  String habitAutoCompletedTitle(String habit) {
    return '✓ $habit hecho';
  }

  @override
  String get habitAutoPillLabel => 'auto';

  @override
  String get habitCategoryHint => 'Seleccionar una categoría';

  @override
  String get habitCategoryLabel => 'Categoría';

  @override
  String get habitCloseCompletionLabel => 'Cerrar registro de hábito';

  @override
  String habitCompleteSemanticLabel(String habit) {
    return 'Registrar $habit';
  }

  @override
  String get habitCompletionStatusCompleted => 'Completado';

  @override
  String get habitCompletionStatusFailed => 'Fallido';

  @override
  String get habitCompletionStatusOpen => 'Pendiente';

  @override
  String get habitCompletionStatusSkipped => 'Omitido';

  @override
  String get habitDeleteConfirm => 'Sí, borrar este hábito';

  @override
  String get habitDeleteQuestion => '¿Quieres borrar este hábito?';

  @override
  String get habitEditorAddSignal => 'Añadir una señal';

  @override
  String get habitEditorBack => 'Atrás';

  @override
  String get habitEditorCompositeAll => 'Todas las señales';

  @override
  String get habitEditorCompositeAny => 'Cualquier señal';

  @override
  String habitEditorCompositeAtLeast(int count, int total) {
    return 'Al menos $count de $total';
  }

  @override
  String get habitEditorCompositeChange => 'Cambiar';

  @override
  String get habitEditorCompositeTitle => 'Cuándo cuenta el hábito como hecho';

  @override
  String get habitEditorContinue => 'Continuar';

  @override
  String get habitEditorCreateAction => 'Crear hábito';

  @override
  String get habitEditorCreatedToast => 'Hábito creado';

  @override
  String get habitEditorCreateTitle => 'Nuevo hábito';

  @override
  String get habitEditorEditTitle => 'Editar hábito';

  @override
  String get habitEditorExampleBloodPressure => 'medir la tensión';

  @override
  String get habitEditorExampleMedication => 'tomar la medicación';

  @override
  String get habitEditorExamplesHint =>
      'Toca un ejemplo para empezar desde él; también preselecciona la señal correspondiente.';

  @override
  String get habitEditorExampleSteps => '6.000 pasos';

  @override
  String get habitEditorExampleStrength => 'entrenamiento de fuerza funcional';

  @override
  String get habitEditorManualRowCaption =>
      'lo registras desde la página de Hábitos';

  @override
  String get habitEditorManualRowTitle => 'Lo marco yo';

  @override
  String get habitEditorNameHeading => '¿Qué quieres seguir haciendo?';

  @override
  String get habitEditorNameSubtitle =>
      'Ponle el nombre que quieras: así se leerá en tu página de Hábitos.';

  @override
  String get habitEditorNotifyCaption =>
      'Una notificación al día cuando las señales lo completen';

  @override
  String get habitEditorNotifyTitle => 'Avisar al completarse automáticamente';

  @override
  String get habitEditorPickerEmpty => 'Sin resultados';

  @override
  String get habitEditorPickerHealth => 'Datos de salud';

  @override
  String get habitEditorPickerMeasurables => 'Medidas';

  @override
  String get habitEditorPickerSearchHint =>
      'Buscar medidas, datos de salud, entrenamientos';

  @override
  String get habitEditorPickerTitle => 'Añadir una señal';

  @override
  String get habitEditorPickerWorkouts => 'Entrenamientos';

  @override
  String get habitEditorRuleAnyEntry => 'Cualquier registro';

  @override
  String get habitEditorRuleAnyReading => 'Cualquier lectura';

  @override
  String get habitEditorRuleAnyWorkout => 'Cualquier entrenamiento';

  @override
  String get habitEditorRuleAtLeast => 'al menos';

  @override
  String get habitEditorRuleAtMost => 'como máximo';

  @override
  String get habitEditorRuleDailyAtLeast => 'Diario ≥';

  @override
  String get habitEditorRuleDailyAtMost => 'Diario ≤';

  @override
  String get habitEditorRuleDistance => 'Distancia';

  @override
  String get habitEditorRuleDuration => 'Duración';

  @override
  String get habitEditorRuleEnergy => 'Energía';

  @override
  String get habitEditorRuleTotalAtLeast => 'Al menos';

  @override
  String get habitEditorRuleTotalAtMost => 'Como máximo';

  @override
  String get habitEditorSectionSettings => 'Ajustes';

  @override
  String get habitEditorSignalsHeading => '¿Cómo sabemos que está hecho?';

  @override
  String get habitEditorSignalsSubtitle =>
      'Los datos registrados pueden marcar este hábito por ti.';

  @override
  String habitEditorStepProgress(int step, int total) {
    return 'Paso $step de $total';
  }

  @override
  String get habitEditorThresholdRequired =>
      'Introduce un valor para esta regla';

  @override
  String get habitEditorValueBasisEither => 'Cualquiera';

  @override
  String get habitEditorValueBasisLabel => 'Compara el umbral con';

  @override
  String get habitEditorValueBasisSevenDayAverage => 'Media de 7 días';

  @override
  String get habitEditorValueBasisToday => 'Hoy';

  @override
  String get habitHealthBloodPressureDiastolic => 'Tensión diastólica';

  @override
  String get habitHealthBloodPressureSystolic => 'Tensión sistólica';

  @override
  String get habitHealthBodyFat => 'Grasa corporal';

  @override
  String get habitHealthBodyMassIndex => 'Índice de masa corporal';

  @override
  String get habitHealthDistance => 'Distancia';

  @override
  String get habitHealthFlightsClimbed => 'Pisos subidos';

  @override
  String get habitHealthHeartRateVariability =>
      'Variabilidad de la frecuencia cardiaca';

  @override
  String get habitHealthRestingHeartRate => 'Frecuencia cardiaca en reposo';

  @override
  String get habitHealthSleepAsleep => 'Sueño';

  @override
  String get habitHealthSleepAwake => 'Despierto en la cama';

  @override
  String get habitHealthSleepDeep => 'Sueño profundo';

  @override
  String get habitHealthSleepInBed => 'Tiempo en la cama';

  @override
  String get habitHealthSleepLight => 'Sueño ligero';

  @override
  String get habitHealthSleepRem => 'Sueño REM';

  @override
  String get habitHealthSteps => 'Pasos';

  @override
  String get habitHealthWalkingHeartRate => 'Frecuencia cardiaca al caminar';

  @override
  String get habitHealthWeight => 'Peso';

  @override
  String habitHeatmapDaySemantic(String date, int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total hechos',
      one: '1 hecho',
    );
    return '$date, $done de $_temp0';
  }

  @override
  String get habitLogOtherDayHint => 'Mantén pulsado para registrar otro día';

  @override
  String get habitMedicineDescription =>
      'Se registra como tomado u omitido, sin racha. Las notificaciones nunca lo nombran.';

  @override
  String get habitMedicineLabel => 'Es un medicamento';

  @override
  String habitMedicineLateBody(String day) {
    return 'Cuenta para el $day. Abre Lotti para ver de qué se trata.';
  }

  @override
  String get habitMedicineOpenToday => 'Sin registrar hoy';

  @override
  String get habitMedicineReminderBody =>
      'Abre Lotti para ver de qué se trata.';

  @override
  String get habitMedicineReminderTitle => 'Un recordatorio tuyo';

  @override
  String get habitMedicineSkipped => 'Omitido';

  @override
  String get habitMedicineSkippedToday => 'Omitido hoy';

  @override
  String get habitMedicineSource => 'Medicamento';

  @override
  String get habitMedicineTaken => 'Tomado';

  @override
  String get habitMedicineTakenToday => 'Tomado hoy';

  @override
  String get habitNotRecordedLabel => 'Sin registrar';

  @override
  String get habitPriorityLabel => 'Prioridad';

  @override
  String habitReflectInGoal(String goal) {
    return 'Reflexionar sobre este día en $goal';
  }

  @override
  String get habitsAboveGoal => 'En marcha';

  @override
  String habitsActiveHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hábitos activos',
      one: '1 hábito activo',
    );
    return '$_temp0';
  }

  @override
  String get habitsAllDoneToday => 'Todo hecho hoy';

  @override
  String get habitsChartUseDynamicBaseline => 'Usar línea de base dinámica';

  @override
  String get habitsChartUseZeroBaseline => 'Usar línea de base cero';

  @override
  String get habitsCompletedHeader => 'Completado';

  @override
  String get habitsCompletionRateTitle => 'Tasa de cumplimiento';

  @override
  String get habitsConsistencyTitle => 'Constancia';

  @override
  String habitsDayFailedPercent(int percent) {
    return '$percent% marcados como no hechos';
  }

  @override
  String habitsDaySkippedPercent(int percent) {
    return '$percent% omitidos';
  }

  @override
  String habitsDaySuccessfulPercent(int percent) {
    return '$percent% con éxito';
  }

  @override
  String get habitsDoneTodayLabel => 'Hábitos hechos hoy';

  @override
  String get habitSectionOptionsTitle => 'Opciones';

  @override
  String get habitsFilterAll => 'Todos';

  @override
  String get habitsFilterCompleted => 'Hecho';

  @override
  String get habitsFilterOpenNow => 'Pendientes';

  @override
  String get habitsFilterPendingLater => 'Más tarde';

  @override
  String get habitsGoalLineLabel => 'Meta';

  @override
  String get habitsHeatmapEmpty =>
      'Añade un hábito para empezar a construir tu constancia';

  @override
  String get habitsHeatmapLess => 'Menos';

  @override
  String get habitsHeatmapMore => 'Más';

  @override
  String get habitSheetAutoCompletedBanner =>
      'Completado automáticamente: los datos ya están registrados. Añade un comentario o simplemente guarda.';

  @override
  String get habitShowAlertAtLabel => 'Mostrar alerta a las';

  @override
  String get habitShowFromLabel => 'Mostrar desde';

  @override
  String get habitSignalAnyEntry => 'cualquier registro';

  @override
  String get habitSignalAnyReading => 'cualquier lectura';

  @override
  String get habitSignalAnyWorkout => 'cualquier entrenamiento';

  @override
  String get habitSignalHabitDone => 'hábito hecho';

  @override
  String get habitSignalRecordOther => 'Otro';

  @override
  String habitSignalSevenDayAverage(String value) {
    return 'Media de 7 días: $value';
  }

  @override
  String habitSignalStatusDone(String target) {
    return '$target · hecho';
  }

  @override
  String habitSignalStatusNotYet(String target) {
    return '$target · aún no';
  }

  @override
  String habitSignalStatusSoFar(String target, String value) {
    return '$target · $value por ahora';
  }

  @override
  String habitSignalToday(String value) {
    return 'hoy: $value';
  }

  @override
  String get habitSignalTodayLogged => 'hoy: registrado';

  @override
  String get habitSignalTodayNone => 'hoy: —';

  @override
  String habitsLaggardHint(String habit, int kept, int active) {
    return '$habit — $kept de $active cumplidos';
  }

  @override
  String get habitsOpenHeader => 'Pendientes ahora';

  @override
  String get habitsPendingLaterHeader => 'Más tarde hoy';

  @override
  String habitsPointsToGoal(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pts para la meta',
      one: '1 pt para la meta',
    );
    return '$_temp0';
  }

  @override
  String get habitsRecordButton => 'Registrar';

  @override
  String get habitsRollingAverageLabel => 'Ø de 7 días';

  @override
  String get habitsStartStreakToday => 'Empieza una racha hoy';

  @override
  String habitsStreakLongCount(int count) {
    return '$count con racha de 7 días';
  }

  @override
  String habitsStreakShortCount(int count) {
    return '$count con racha de 3 días';
  }

  @override
  String get habitsTapForBreakdown => 'Toca un día para ver el desglose';

  @override
  String habitsToGoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'faltan $count',
      one: 'falta 1',
    );
    return '$_temp0';
  }

  @override
  String habitStreakDaysSemantic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días seguidos',
      one: '1 día seguido',
    );
    return '$_temp0';
  }

  @override
  String get habitsVsPreviousWeek => 'vs. semana anterior';

  @override
  String get habitUnitKilocalories => 'kcal';

  @override
  String get habitUnitKilometres => 'km';

  @override
  String get habitUnitMinutes => 'min';

  @override
  String get helpMenuCommandPalette => 'Paleta de comandos…';

  @override
  String get helpMenuKeyboardShortcuts => 'Atajos de teclado…';

  @override
  String get helpMenuTitle => 'Ayuda';

  @override
  String get historyCustomRangeEndTitle => 'Fecha de fin';

  @override
  String historyCustomRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get historyCustomRangeStartTitle => 'Fecha de inicio';

  @override
  String get historyDeleteConfirmAction => 'Quitar';

  @override
  String get historyDeleteConfirmMessage =>
      'Esta visita se quitará para siempre. El elemento en sí no cambia.';

  @override
  String get historyDeleteConfirmTitle => '¿Quitar del historial?';

  @override
  String get historyDeleteTooltip => 'Quitar del historial';

  @override
  String get historyEmptyHint =>
      'Las tareas, entradas y proyectos que abras aparecerán aquí.';

  @override
  String get historyEmptyTitle => 'Aún no hay nada';

  @override
  String get historyEntityGone => 'Ya no está disponible';

  @override
  String get historyLoadError => 'No se pudo cargar tu historial.';

  @override
  String get historyNoMatchesHint =>
      'Prueba otra búsqueda o un periodo más amplio.';

  @override
  String get historyNoMatchesTitle => 'Sin resultados';

  @override
  String get historyRangeAllTime => 'Todo';

  @override
  String get historyRangeCustom => 'Personalizado';

  @override
  String get historyRangeLast30Days => '30 días';

  @override
  String get historyRangeLast7Days => '7 días';

  @override
  String get historyRangeLast90Days => '90 días';

  @override
  String get historySearchHint => 'Buscar en el historial';

  @override
  String historyTimestampToday(String time) {
    return 'Hoy, $time';
  }

  @override
  String historyTimestampYesterday(String time) {
    return 'Ayer, $time';
  }

  @override
  String get historyTitle => 'Historial';

  @override
  String get historyUntitled => 'Sin título';

  @override
  String get homeWidgetHabits => 'Hábitos de hoy';

  @override
  String homeWidgetMore(int count) {
    return '+$count más';
  }

  @override
  String get homeWidgetNoHabits => 'Sin hábitos hoy';

  @override
  String get homeWidgetNote => 'Nota';

  @override
  String get homeWidgetNothingDue => 'Nada vence hoy';

  @override
  String get homeWidgetOff => 'Activa los widgets en Lotti';

  @override
  String get homeWidgetOverdue => 'Atrasadas';

  @override
  String get homeWidgetPhoto => 'Foto';

  @override
  String get homeWidgetStale => 'Abre Lotti para actualizar';

  @override
  String get homeWidgetTask => 'Tarea';

  @override
  String get homeWidgetTasksDue => 'Tareas que vencen';

  @override
  String get homeWidgetToday => 'Hoy';

  @override
  String get homeWidgetVoice => 'Voz';

  @override
  String get imageGenerationError => 'Error al generar imagen';

  @override
  String get imageGenerationGenerating => 'Generando imagen...';

  @override
  String get imageGenerationProviderRejectedTitle =>
      'El proveedor de imágenes rechazó esta solicitud';

  @override
  String imageGenerationWithReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usando $count imágenes de referencia',
      one: 'Usando 1 imagen de referencia',
      zero: 'Sin imágenes de referencia',
    );
    return '$_temp0';
  }

  @override
  String get imagePromptGenerationCardTitle =>
      'Prompt para generar imágenes con IA';

  @override
  String get imagePromptGenerationCopiedSnackbar =>
      'Prompt de imagen copiado al portapapeles';

  @override
  String get imagePromptGenerationCopyButton => 'Copiar Prompt';

  @override
  String get imagePromptGenerationCopyTooltip =>
      'Copiar prompt de imagen al portapapeles';

  @override
  String get imagePromptGenerationExpandTooltip => 'Mostrar prompt completo';

  @override
  String get imagePromptGenerationFullPromptLabel =>
      'Prompt de Imagen Completo:';

  @override
  String get images => 'Imágenes';

  @override
  String get imageViewerDownloadFailed => 'No se pudo guardar la imagen';

  @override
  String get imageViewerDownloadingTooltip => 'Guardando imagen';

  @override
  String get imageViewerDownloadPermissionDenied =>
      'Acceso a fotos denegado: actívalo en Ajustes';

  @override
  String imageViewerDownloadSaved(String fileName) {
    return 'Se guardó $fileName';
  }

  @override
  String get imageViewerDownloadSavedToGallery => 'Guardado en Fotos';

  @override
  String get imageViewerDownloadTooltip => 'Descargar imagen';

  @override
  String get imageViewerNextTooltip => 'Imagen siguiente';

  @override
  String get imageViewerPreviousTooltip => 'Imagen anterior';

  @override
  String get inactiveLabel => 'Inactivo';

  @override
  String get inactiveSwitchDescription =>
      'Se puede elegir para nuevas entradas cuando está activo';

  @override
  String get inferenceProfileAudioPostProcessing => 'Posprocesamiento de audio';

  @override
  String get inferenceProfileAudioPostProcessingUsesThinking =>
      'Si no se configura, usa el modelo predeterminado';

  @override
  String get inferenceProfileChat => 'Modelo de chat';

  @override
  String get inferenceProfileChatUsesThinking =>
      'Si no se configura, usa el modelo predeterminado';

  @override
  String get inferenceProfileChooseModelTitle => 'Elige un modelo';

  @override
  String get inferenceProfileChooseTitle => 'Elige un perfil de inferencia';

  @override
  String get inferenceProfileCreateTitle => 'Crear perfil';

  @override
  String get inferenceProfileDefaultModelHelper =>
      'Los agentes funcionan con este modelo. El chat y el posprocesado de audio lo usan si quedan vacíos.';

  @override
  String get inferenceProfileDescriptionLabel => 'Descripción';

  @override
  String get inferenceProfileDesktopOnly => 'Solo escritorio';

  @override
  String get inferenceProfileDesktopOnlyDescription =>
      'Solo disponible en plataformas de escritorio (p. ej. para modelos locales)';

  @override
  String inferenceProfileDetailLoadError(String error) {
    return 'No se pudo cargar el perfil: $error';
  }

  @override
  String get inferenceProfileDetailNotFound => 'Perfil no encontrado';

  @override
  String get inferenceProfileEditTitle => 'Editar perfil';

  @override
  String get inferenceProfileImageGeneration => 'Generación de imágenes';

  @override
  String get inferenceProfileImageRecognition => 'Reconocimiento de imágenes';

  @override
  String get inferenceProfileModelUnavailable =>
      'Modelo no disponible: puede que se haya eliminado el proveedor';

  @override
  String get inferenceProfileNameLabel => 'Nombre del perfil';

  @override
  String get inferenceProfileNameRequired => 'Se requiere un nombre de perfil';

  @override
  String get inferenceProfilePinnedHostHelper =>
      'Cuando está configurado, solo este dispositivo ejecuta automáticamente la inferencia para entradas de audio sincronizadas que usan este perfil.';

  @override
  String get inferenceProfilePinnedHostLabel => 'Dispositivo fijado';

  @override
  String get inferenceProfilePinnedHostNoEligibleNodes =>
      'Ningún dispositivo conocido anuncia los proveedores que este perfil usa. Abre la configuración de nodos de sincronización en el dispositivo destino.';

  @override
  String get inferenceProfilePinnedHostNoneHelper =>
      'Las entradas de audio sincronizadas no se transcriben automáticamente cuando ningún dispositivo está fijado.';

  @override
  String get inferenceProfilePinnedHostNoneLabel =>
      'Sin fijar (sin auto-disparador)';

  @override
  String get inferenceProfilePinnedHostThisDeviceSuffix =>
      ' (este dispositivo)';

  @override
  String get inferenceProfileReadAloud => 'Leer en voz alta';

  @override
  String get inferenceProfileReadAloudHint =>
      'Sin selección, se usa la voz del dispositivo';

  @override
  String get inferenceProfileSelectModel => 'Elige un modelo…';

  @override
  String get inferenceProfileSelectProfile => 'Elige un perfil…';

  @override
  String get inferenceProfilesEmpty => 'Aún no hay perfiles de inferencia';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Análisis de imagen';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Análisis de imagen (contexto de la tarea)';

  @override
  String inferenceProfileSkillModelRequired(String slotName) {
    return 'Requiere modelo de $slotName';
  }

  @override
  String get inferenceProfileSkillsSection => 'Habilidades automatizadas';

  @override
  String get inferenceProfileSkillSummarizeRecording =>
      'Resumen de la grabación';

  @override
  String get inferenceProfileSkillTranscribe => 'Transcripción de audio';

  @override
  String get inferenceProfileSkillTranscribeTaskContext =>
      'Transcripción (contexto de la tarea)';

  @override
  String inferenceProfileSkillUsesModel(String slotName) {
    return 'Usa el espacio $slotName';
  }

  @override
  String get inferenceProfilesTitle => 'Perfiles de inferencia';

  @override
  String get inferenceProfileThinkBeforeAnswering =>
      'Pensar antes de responder';

  @override
  String get inferenceProfileThinkBeforeAnsweringDescription =>
      'El modelo analiza primero el problema: respuestas más profundas, pero más lentas y con más tokens.';

  @override
  String get inferenceProfileThinking => 'Modelo predeterminado';

  @override
  String get inferenceProfileThinkingHighEnd => 'Modelo de alta gama';

  @override
  String get inferenceProfileThinkingLevel => 'Nivel de pensamiento';

  @override
  String get inferenceProfileThinkingRequired =>
      'Se requiere un modelo predeterminado';

  @override
  String get inferenceProfileTranscription => 'Transcripción';

  @override
  String get inferenceProfileUnavailable =>
      'Perfil de inferencia no disponible';

  @override
  String get inputDataTypeAudioFilesDescription =>
      'Usar archivos de audio como entrada';

  @override
  String get inputDataTypeAudioFilesName => 'Archivos de audio';

  @override
  String get inputDataTypeImagesDescription => 'Usar imágenes como entrada';

  @override
  String get inputDataTypeImagesName => 'Imágenes';

  @override
  String get inputDataTypeTaskDescription =>
      'Usar la tarea actual como entrada';

  @override
  String get inputDataTypeTaskName => 'Tarea';

  @override
  String get inputDataTypeTasksListDescription =>
      'Usar una lista de tareas como entrada';

  @override
  String get inputDataTypeTasksListName => 'Lista de tareas';

  @override
  String get insightsChartCompareCaption => 'Este período vs. el anterior';

  @override
  String get insightsChartCompareCaptionPartial =>
      'Este período hasta ahora vs. el anterior';

  @override
  String get insightsChartCompareHint => 'Comparación en la tabla de abajo';

  @override
  String get insightsChartCumulativeCaption => 'Total acumulado en el rango';

  @override
  String get insightsChartCumulativeShort =>
      'Aún no hay días suficientes para un total acumulado';

  @override
  String get insightsChartDailyCaption => 'Tiempo por día';

  @override
  String get insightsChartHourlyCaption => 'Tiempo por hora';

  @override
  String get insightsChartPerDay => 'Por día';

  @override
  String get insightsChartPerHour => 'Por hora';

  @override
  String get insightsChartPerWeek => 'Por semana';

  @override
  String get insightsChartRunningTotal => 'Total acumulado';

  @override
  String get insightsChartTitle => 'Tiempo por categoría';

  @override
  String get insightsChartWeeklyCaption => 'Tiempo por semana';

  @override
  String get insightsChooseFocusCategories => 'Elegir categorías de foco';

  @override
  String get insightsCompare => 'Comparar';

  @override
  String get insightsCompareFullPeriod => 'período completo';

  @override
  String get insightsComparePrevious => 'Anterior';

  @override
  String get insightsCompareSameDays => 'mismos días';

  @override
  String get insightsCompareTooltip => 'Comparar con el período anterior';

  @override
  String get insightsCompareVs => 'frente a';

  @override
  String get insightsDeletedCategory => 'Categoría eliminada';

  @override
  String get insightsDeltaNew => 'nuevo';

  @override
  String get insightsEmptyBody =>
      'El tiempo que registres en tus entradas y tareas aparecerá aquí.';

  @override
  String get insightsEmptyChart => 'Sin datos en este rango';

  @override
  String get insightsEmptyPreviousPeriod => 'Ver el período anterior';

  @override
  String get insightsEmptyShowYear => 'Ver este año';

  @override
  String get insightsEmptyTitle => 'No hay tiempo registrado en este rango';

  @override
  String get insightsFocusCategoriesEmpty => 'Aún no hay categorías activas.';

  @override
  String get insightsFocusCategoriesTitle => 'Categorías de foco';

  @override
  String get insightsKpiFocus => 'FOCO';

  @override
  String get insightsKpiFocusHelp => 'Categorías que sigues';

  @override
  String get insightsKpiOther => 'OTRO';

  @override
  String get insightsKpiOtherHelp => 'Todo lo demás';

  @override
  String insightsKpiTopCategory(String category, String share) {
    return 'Más en $category · $share';
  }

  @override
  String get insightsKpiTotal => 'TOTAL';

  @override
  String get insightsLoadError => 'No se pudieron cargar los datos de tiempo';

  @override
  String get insightsOtherCategories => 'Otros';

  @override
  String get insightsPartialWeek => 'semana parcial';

  @override
  String get insightsPeriodDay => 'Día';

  @override
  String get insightsPeriodJump => 'Saltar a una fecha';

  @override
  String get insightsPeriodMonth => 'Mes';

  @override
  String get insightsPeriodNext => 'Período siguiente';

  @override
  String get insightsPeriodPrevious => 'Período anterior';

  @override
  String get insightsPeriodQuarter => 'Trimestre';

  @override
  String get insightsPeriodToDateSuffix => 'hasta ahora';

  @override
  String get insightsPeriodWeek => 'Semana';

  @override
  String get insightsPeriodYear => 'Año';

  @override
  String get insightsRangeMonthToDate => 'Este mes hasta ahora';

  @override
  String get insightsRangeMtd => 'Este mes';

  @override
  String get insightsRangeYearToDate => 'Este año hasta ahora';

  @override
  String get insightsRangeYtd => 'Este año';

  @override
  String get insightsRefreshError =>
      'No se pudo actualizar — se muestran los últimos datos cargados';

  @override
  String get insightsTableAvgPerDay => 'MEDIA/DÍA';

  @override
  String get insightsTableCategory => 'CATEGORÍA';

  @override
  String get insightsTableCompareNote => 'Cambio frente al período anterior';

  @override
  String get insightsTableCurrent => 'ACTUAL';

  @override
  String get insightsTableDelta => 'Cambio';

  @override
  String get insightsTablePrevious => 'ANTERIOR';

  @override
  String get insightsTableShare => 'PORCENTAJE';

  @override
  String get insightsTableTotal => 'TOTAL';

  @override
  String get insightsTimeAnalysisTitle => 'Análisis de tiempo';

  @override
  String get insightsUncategorized => 'Sin categoría';

  @override
  String get journalCopyImageLabel => 'Copiar imagen';

  @override
  String get journalDateFromLabel => 'Fecha desde:';

  @override
  String get journalDateInvalid => 'Intervalo de fechas no válido';

  @override
  String get journalDateLabel => 'Fecha';

  @override
  String get journalDateNowButton => 'Ahora';

  @override
  String get journalDateSaveButton => 'Guardar';

  @override
  String get journalDateTimeRangeTitle => 'Fecha y hora';

  @override
  String get journalDateToLabel => 'Fecha hasta:';

  @override
  String get journalDeleteConfirm => 'Sí, borrar esta entrada';

  @override
  String get journalDeleteFailed =>
      'No se pudo eliminar la entrada — inténtalo de nuevo';

  @override
  String get journalDeleteHint => 'Borrar entrada';

  @override
  String get journalDeleteQuestion =>
      '¿Quieres borrar esta entrada del diario?';

  @override
  String get journalDurationLabel => 'Duración';

  @override
  String get journalEndDateLabel => 'Fecha de fin';

  @override
  String get journalEndsAnotherDayHint => 'Elige una fecha de fin distinta';

  @override
  String get journalEndsAnotherDayLabel => 'Termina otro día';

  @override
  String get journalEndTimeLabel => 'Hora de fin';

  @override
  String get journalEntryExpandLabel => 'Expandir entrada';

  @override
  String get journalFilterEntryTypesTitle => 'Tipos de entrada';

  @override
  String get journalFilterFlagged => 'Marcados';

  @override
  String get journalFilterPrivate => 'Privados';

  @override
  String get journalFilterShowTitle => 'Mostrar';

  @override
  String get journalFilterStarred => 'Destacados';

  @override
  String get journalFilterTitle => 'Filtrar diario';

  @override
  String get journalHideLinkHint => 'Ocultar enlace';

  @override
  String get journalHideMapHint => 'Ocultar mapa';

  @override
  String get journalLinkedEntriesActivityFilterAudio => 'Audio';

  @override
  String get journalLinkedEntriesActivityFilterCode => 'Código';

  @override
  String get journalLinkedEntriesActivityFilterImages => 'Imágenes';

  @override
  String get journalLinkedEntriesActivityFilterTimer => 'Temporizador';

  @override
  String get journalLinkedEntriesActivityFilterVideos => 'Vídeos';

  @override
  String get journalLinkedEntriesFilterModalTitle => 'Filtrar y ordenar';

  @override
  String get journalLinkedEntriesShowFlaggedOnly =>
      'Mostrar solo entradas marcadas';

  @override
  String get journalLinkedEntriesShowHidden => 'Mostrar entradas ocultas';

  @override
  String get journalLinkedEntriesSortLabel => 'Ordenar por';

  @override
  String get journalLinkedEntriesSortNewestFirst => 'Más recientes primero';

  @override
  String get journalLinkedEntriesSortOldestFirst => 'Más antiguas primero';

  @override
  String get journalLinkedFromLabel => 'Vinculado de:';

  @override
  String get journalLinkFromHint => 'Vincular desde';

  @override
  String get journalLinkToHint => 'Vincular a';

  @override
  String journalOvernightNextDay(String date) {
    return 'Termina $date (día siguiente)';
  }

  @override
  String get journalPrivateTooltip => 'solo privado';

  @override
  String get journalSearchHint => 'Buscar en el diario...';

  @override
  String get journalSetEndDateTimeNowSemantic =>
      'Establecer la fecha y hora de fin al momento actual';

  @override
  String get journalSetStartDateTimeNowSemantic =>
      'Establecer la fecha y hora de inicio al momento actual';

  @override
  String get journalShareHint => 'Compartir';

  @override
  String get journalShowLinkHint => 'Mostrar enlace';

  @override
  String get journalShowMapHint => 'Mostrar mapa';

  @override
  String get journalStartDateLabel => 'Fecha de inicio';

  @override
  String get journalStartTimeLabel => 'Hora de inicio';

  @override
  String get journalTodayButton => 'Hoy';

  @override
  String get journalToggleFlaggedTitle => 'Marcado';

  @override
  String get journalTogglePrivateTitle => 'Privado';

  @override
  String get journalToggleStarredTitle => 'Favorito';

  @override
  String get journalUnlinkConfirm => 'Sí, desvincular entrada';

  @override
  String get journalUnlinkHint => 'Desvincular';

  @override
  String get journalUnlinkQuestion =>
      '¿Estás seguro de que quieres desvincular esta entrada?';

  @override
  String get keyboardCommandActivate => 'Activar el elemento enfocado';

  @override
  String get keyboardCommandCategoryCreation => 'Creación';

  @override
  String get keyboardCommandCategoryEditing => 'Edición';

  @override
  String get keyboardCommandCategoryGeneral => 'General';

  @override
  String get keyboardCommandCategoryListsAndControls => 'Listas y controles';

  @override
  String get keyboardCommandCategoryNavigation => 'Navegación';

  @override
  String get keyboardCommandCategoryView => 'Vista';

  @override
  String get keyboardCommandCreateInContext => 'Crear en la vista actual';

  @override
  String get keyboardCommandFocusSearch => 'Enfocar la búsqueda';

  @override
  String get keyboardCommandMoveDown => 'Mover abajo el elemento enfocado';

  @override
  String get keyboardCommandMoveUp => 'Mover arriba el elemento enfocado';

  @override
  String keyboardCommandNavigate(String destination) {
    return 'Ir a $destination';
  }

  @override
  String get keyboardCommandNextRegion => 'Enfocar la siguiente región';

  @override
  String get keyboardCommandOpenPalette => 'Abrir la paleta de comandos';

  @override
  String get keyboardCommandPageDown => 'Bajar una página';

  @override
  String get keyboardCommandPageUp => 'Subir una página';

  @override
  String get keyboardCommandPreviousRegion => 'Enfocar la región anterior';

  @override
  String get keyboardCommandRefresh => 'Actualizar la vista actual';

  @override
  String get keyboardCommandRename => 'Renombrar el elemento enfocado';

  @override
  String get keyboardCommandSelectFirst => 'Seleccionar el primer elemento';

  @override
  String get keyboardCommandSelectLast => 'Seleccionar el último elemento';

  @override
  String get keyboardCommandSelectNext => 'Seleccionar el elemento siguiente';

  @override
  String get keyboardCommandSelectPrevious =>
      'Seleccionar el elemento anterior';

  @override
  String get keyboardCommandToggle => 'Alternar el elemento enfocado';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyArrowDown => 'Flecha abajo';

  @override
  String get keyboardKeyArrowLeft => 'Flecha izquierda';

  @override
  String get keyboardKeyArrowRight => 'Flecha derecha';

  @override
  String get keyboardKeyArrowUp => 'Flecha arriba';

  @override
  String get keyboardKeyControl => 'Ctrl';

  @override
  String get keyboardKeyDelete => 'Supr';

  @override
  String get keyboardKeyEnd => 'Fin';

  @override
  String get keyboardKeyEnter => 'Intro';

  @override
  String get keyboardKeyEscape => 'Esc';

  @override
  String get keyboardKeyHome => 'Inicio';

  @override
  String get keyboardKeyMinus => 'Menos';

  @override
  String get keyboardKeyOr => 'o';

  @override
  String get keyboardKeyPageDown => 'Av Pág';

  @override
  String get keyboardKeyPageUp => 'Re Pág';

  @override
  String get keyboardKeyPlus => 'Más';

  @override
  String get keyboardKeyShift => 'Mayús';

  @override
  String get keyboardKeySpace => 'Espacio';

  @override
  String get keyboardResizeDividerLabel => 'Redimensionar paneles';

  @override
  String keyboardResizeDividerValue(int value, int min, int max) {
    return 'Redimensionar paneles, $value píxeles. Rango de $min a $max píxeles.';
  }

  @override
  String get keyboardShortcutsNoResults =>
      'No hay atajos que coincidan con tu búsqueda';

  @override
  String get keyboardShortcutsSearchHint => 'Buscar atajos…';

  @override
  String get keyboardShortcutsSubtitle =>
      'Todos los comandos de escritorio y sus combinaciones de teclas actuales.';

  @override
  String get keyboardShortcutsTitle => 'Atajos de teclado';

  @override
  String knowledgeGraphAgeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String knowledgeGraphAgeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count meses',
      one: 'hace 1 mes',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeToday => 'Hoy';

  @override
  String knowledgeGraphAgeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count semanas',
      one: 'hace 1 semana',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeYesterday => 'Ayer';

  @override
  String get knowledgeGraphBack => 'Atrás';

  @override
  String get knowledgeGraphCloseDetails => 'Cerrar detalles';

  @override
  String get knowledgeGraphDensity => 'Densidad';

  @override
  String get knowledgeGraphDensityBalanced => 'Equilibrada';

  @override
  String get knowledgeGraphDensityCalm => 'Tranquila';

  @override
  String get knowledgeGraphDensityExplore => 'Explorar';

  @override
  String get knowledgeGraphEmpty => 'Aún no hay enlaces para explorar';

  @override
  String get knowledgeGraphEntryLoadError => 'No se pudo cargar esta entrada';

  @override
  String get knowledgeGraphEntryNotFound => 'Entrada no encontrada';

  @override
  String get knowledgeGraphError =>
      'No se pudo cargar el grafo de conocimiento';

  @override
  String get knowledgeGraphFilterCategories => 'Categorías';

  @override
  String get knowledgeGraphFilterRecency => 'Antigüedad';

  @override
  String get knowledgeGraphFilterRelations => 'Relaciones';

  @override
  String get knowledgeGraphFilters => 'Filtros';

  @override
  String get knowledgeGraphFilterTaskStatus => 'Estado de la tarea';

  @override
  String get knowledgeGraphFilterTypes => 'Tipos';

  @override
  String get knowledgeGraphForward => 'Adelante';

  @override
  String get knowledgeGraphLast30Days => 'Últimos 30 días';

  @override
  String get knowledgeGraphLast7Days => 'Últimos 7 días';

  @override
  String get knowledgeGraphLast90Days => 'Últimos 90 días';

  @override
  String knowledgeGraphLinkedSection(int count) {
    return 'ENLAZADO · $count';
  }

  @override
  String get knowledgeGraphMoreBelow => 'Hay más abajo';

  @override
  String get knowledgeGraphMoreLinks => 'Más enlaces';

  @override
  String knowledgeGraphNodeCount(int count) {
    return 'Nodos: $count';
  }

  @override
  String get knowledgeGraphNodeTypeAiSummary => 'Resumen de IA';

  @override
  String get knowledgeGraphNodeTypeAudioNote => 'Nota de audio';

  @override
  String get knowledgeGraphNodeTypeChecklist => 'Lista de verificación';

  @override
  String get knowledgeGraphNodeTypeChecklistItem => 'Elemento de la lista';

  @override
  String get knowledgeGraphNodeTypeNote => 'Nota';

  @override
  String get knowledgeGraphNodeTypePhoto => 'Foto';

  @override
  String get knowledgeGraphNodeTypeProject => 'Proyecto';

  @override
  String get knowledgeGraphNodeTypeRating => 'Valoración';

  @override
  String get knowledgeGraphNodeTypeTask => 'Tarea';

  @override
  String get knowledgeGraphOneHop => '1 salto';

  @override
  String get knowledgeGraphOpenDetails => 'Abrir detalles';

  @override
  String get knowledgeGraphOpenPhoto => 'Ver la foto en pantalla completa';

  @override
  String knowledgeGraphPhotosSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'FOTOS · $count',
      one: 'FOTO · 1',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphRecenter => 'Volver a centrar';

  @override
  String get knowledgeGraphRecentToOlder => 'Reciente → antiguo';

  @override
  String get knowledgeGraphRelationAiSource => 'Fuente de IA';

  @override
  String get knowledgeGraphRelationAssociation => 'Entrada enlazada';

  @override
  String get knowledgeGraphRelationChecklist => 'Lista de comprobación';

  @override
  String get knowledgeGraphRelationInProject => 'En el proyecto';

  @override
  String get knowledgeGraphRelationLinkedTask => 'Tarea enlazada';

  @override
  String get knowledgeGraphRelationNoteLog => 'Nota / registro';

  @override
  String get knowledgeGraphRelationRating => 'Valoración';

  @override
  String get knowledgeGraphSummarySection => 'RESUMEN';

  @override
  String get knowledgeGraphTitle => 'Grafo de conocimiento';

  @override
  String get knowledgeGraphTooltip => 'Explorar enlaces';

  @override
  String get knowledgeGraphTopologyOverview => 'Vista general de la topología';

  @override
  String get knowledgeGraphTwoHops => '2 saltos';

  @override
  String get knowledgeGraphViewConnections => 'Conexiones';

  @override
  String get knowledgeGraphViewGraph => 'Grafo';

  @override
  String knowledgeGraphWalkHint(int count) {
    return 'Toca un nodo para avanzar · nodos: $count';
  }

  @override
  String get linkBlocksCycleErrorMessage =>
      'Esto crearía un ciclo de bloqueo — elige otra tarea.';

  @override
  String linkCreatedMessage(String relation, String title) {
    return '$relation: $title';
  }

  @override
  String get linkCreatedUndo => 'Deshacer';

  @override
  String get linkCreateFailedMessage =>
      'No se pudo crear el vínculo. Inténtalo de nuevo.';

  @override
  String get linkedTaskImageBadge => 'De tarea vinculada';

  @override
  String get linkedTasksAdd => 'Añadir tarea vinculada';

  @override
  String get linkedTasksAddHint => 'Nombra una tarea nueva o busca una';

  @override
  String get linkedTasksAddTitle => '¿Cuál es la tarea?';

  @override
  String linkedTasksAlreadyLinked(String relation) {
    return 'Ya vinculada · $relation';
  }

  @override
  String get linkedTasksCreated => 'Creada y vinculada';

  @override
  String linkedTasksCreateNamed(String title) {
    return 'Crear «$title»';
  }

  @override
  String get linkedTasksEdit => 'Editar tareas vinculadas';

  @override
  String get linkedTasksLinked => 'Vinculada';

  @override
  String get linkedTasksLinkHeading => 'Vincular una que ya tienes';

  @override
  String get linkedTasksMoreRelations => 'Más…';

  @override
  String get linkedTasksOrLinkHeading => 'O vincula una que ya tienes';

  @override
  String get linkedTasksRelationQuestion => '¿Cómo se relacionan?';

  @override
  String get linkedTasksRemove => 'Eliminar vínculo';

  @override
  String get linkedTasksRemoved => 'Vínculo eliminado';

  @override
  String linkedTasksShowAll(int count) {
    return 'Mostrar las $count';
  }

  @override
  String get linkedTasksTitle => 'Tareas vinculadas';

  @override
  String get linkPhraseBasic => 'Relacionada';

  @override
  String get linkPhraseBlocksInverse => 'Bloqueada por';

  @override
  String get linkPhraseBlocksPrimary => 'Bloquea';

  @override
  String get linkPhraseDuplicatesInverse => 'Duplicada por';

  @override
  String get linkPhraseDuplicatesPrimary => 'Duplica';

  @override
  String get linkPhraseFixesInverse => 'Corregida por';

  @override
  String get linkPhraseFixesPrimary => 'Corrige';

  @override
  String get linkPhraseFollowsUpInverse => 'Seguimiento';

  @override
  String get linkPhraseFollowsUpPrimary => 'Da seguimiento a';

  @override
  String get linkPhraseSupersedesInverse => 'Reemplazada por';

  @override
  String get linkPhraseSupersedesPrimary => 'Reemplaza';

  @override
  String get linkSentenceBasic => 'Solo están relacionadas';

  @override
  String get linkSentenceBlocksInverse =>
      'Tiene que hacerse antes que esta tarea';

  @override
  String get linkSentenceBlocksPrimary => 'Esta tarea tiene que hacerse antes';

  @override
  String get linkSentenceDuplicatesInverse => 'Es un duplicado de esta tarea';

  @override
  String get linkSentenceDuplicatesPrimary =>
      'Esta tarea es un duplicado de ella';

  @override
  String get linkSentenceFixesInverse => 'Corrige esta tarea';

  @override
  String get linkSentenceFixesPrimary => 'Esta tarea la corrige';

  @override
  String get linkSentenceFollowsUpInverse => 'Viene después de esta tarea';

  @override
  String get linkSentenceFollowsUpPrimary => 'Esta tarea viene después de ella';

  @override
  String get linkSentenceSupersedesInverse => 'Reemplaza a esta tarea';

  @override
  String get linkSentenceSupersedesPrimary => 'Esta tarea la reemplaza';

  @override
  String linkSummaryBasic(Object target) {
    return 'Esta tarea se relaciona con $target';
  }

  @override
  String linkSummaryBlocksInverse(Object target) {
    return 'Esta tarea está bloqueada por $target';
  }

  @override
  String linkSummaryBlocksPrimary(Object target) {
    return 'Esta tarea bloquea $target';
  }

  @override
  String linkSummaryDuplicatesInverse(Object target) {
    return 'Esta tarea está duplicada por $target';
  }

  @override
  String linkSummaryDuplicatesPrimary(Object target) {
    return 'Esta tarea duplica $target';
  }

  @override
  String linkSummaryFixesInverse(Object target) {
    return 'Esta tarea está corregida por $target';
  }

  @override
  String linkSummaryFixesPrimary(Object target) {
    return 'Esta tarea corrige $target';
  }

  @override
  String linkSummaryFollowsUpInverse(Object target) {
    return 'Esta tarea tiene como seguimiento $target';
  }

  @override
  String linkSummaryFollowsUpPrimary(Object target) {
    return 'Esta tarea da seguimiento a $target';
  }

  @override
  String get linkSummaryNewTaskBasic =>
      'Esta tarea se relaciona con la nueva tarea';

  @override
  String get linkSummaryNewTaskBlocksInverse =>
      'La nueva tarea bloquea esta tarea';

  @override
  String get linkSummaryNewTaskBlocksPrimary =>
      'Esta tarea bloquea la nueva tarea';

  @override
  String get linkSummaryNewTaskDuplicatesInverse =>
      'La nueva tarea duplica esta tarea';

  @override
  String get linkSummaryNewTaskDuplicatesPrimary =>
      'Esta tarea duplica la nueva tarea';

  @override
  String get linkSummaryNewTaskFixesInverse =>
      'La nueva tarea corrige esta tarea';

  @override
  String get linkSummaryNewTaskFixesPrimary =>
      'Esta tarea corrige la nueva tarea';

  @override
  String get linkSummaryNewTaskFollowsUpInverse =>
      'La nueva tarea da seguimiento a esta tarea';

  @override
  String get linkSummaryNewTaskFollowsUpPrimary =>
      'Esta tarea da seguimiento a la nueva tarea';

  @override
  String get linkSummaryNewTaskSupersedesInverse =>
      'La nueva tarea sustituye a esta tarea';

  @override
  String get linkSummaryNewTaskSupersedesPrimary =>
      'Esta tarea sustituye a la nueva tarea';

  @override
  String linkSummarySupersedesInverse(Object target) {
    return 'Esta tarea está sustituida por $target';
  }

  @override
  String linkSummarySupersedesPrimary(Object target) {
    return 'Esta tarea sustituye a $target';
  }

  @override
  String listenEpisodeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString episodios',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String get listenOpenInSpotify => 'Abrir en Spotify';

  @override
  String listenPlayedFor(String duration) {
    return 'Escuchado durante $duration';
  }

  @override
  String listenSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString canciones',
      one: '1 canción',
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
  String get lockdownMenuClear => 'Salir del modo limitado';

  @override
  String get lockdownMenuHeader => 'Limitar a una categoría';

  @override
  String get lockdownMenuNoCategories => 'Aún no hay categorías';

  @override
  String get lockdownMenuSemanticsLabel => 'Menú de modo limitado';

  @override
  String get logbookEmptyHint =>
      'Crea tu primera entrada para empezar tu diario.';

  @override
  String get logbookEmptyTitle => 'Tu diario está vacío';

  @override
  String get logbookNewEntriesHint => 'Las nuevas entradas se abrirán aquí.';

  @override
  String get logbookNoMatchesHint =>
      'Ajusta tu búsqueda o tus filtros para ver más.';

  @override
  String get logbookNoMatchesTitle => 'Ninguna entrada coincide';

  @override
  String get loggingDomainAgentRuntime => 'Runtime de agentes';

  @override
  String get loggingDomainAgentWorkflow => 'Flujo de agentes';

  @override
  String get loggingDomainAi => 'IA';

  @override
  String get loggingDomainCalendar => 'Calendario y tiempo';

  @override
  String get loggingDomainChat => 'Conversación';

  @override
  String get loggingDomainDailyOs => 'Daily OS';

  @override
  String get loggingDomainDatabase => 'Base de datos';

  @override
  String get loggingDomainGeneral => 'General';

  @override
  String get loggingDomainHabits => 'Hábitos';

  @override
  String get loggingDomainHealth => 'Salud';

  @override
  String get loggingDomainLabels => 'Etiquetas';

  @override
  String get loggingDomainLocation => 'Ubicación';

  @override
  String get loggingDomainNavigation => 'Navegación';

  @override
  String get loggingDomainNotifications => 'Notificaciones';

  @override
  String get loggingDomainOnboarding => 'Primeros pasos y experiencia inicial';

  @override
  String get loggingDomainPersistence => 'Persistencia';

  @override
  String get loggingDomainRatings => 'Valoraciones';

  @override
  String get loggingDomainScreenshots => 'Capturas de pantalla';

  @override
  String get loggingDomainSettings => 'Ajustes';

  @override
  String get loggingDomainSpeech => 'Voz y audio';

  @override
  String get loggingDomainSync => 'Sincronización';

  @override
  String get loggingDomainTasks => 'Tareas y listas';

  @override
  String get loggingDomainTheming => 'Temas';

  @override
  String get loggingDomainWhatsNew => 'Novedades';

  @override
  String get maintenanceCheckIntegrity =>
      'Comprobar la integridad de la base de datos';

  @override
  String get maintenanceCheckIntegrityDescription =>
      'Verifica que los archivos de la base de datos estén intactos';

  @override
  String maintenanceCheckIntegrityFailed(String databases) {
    return 'Problemas encontrados en: $databases.';
  }

  @override
  String maintenanceCheckIntegrityOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Las $count bases de datos están intactas.',
      one: 'La base de datos está intacta.',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfill => 'Relleno profundo';

  @override
  String maintenanceDeepBackfillComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registros listados para tus otros dispositivos',
      one: '1 registro listado para tus otros dispositivos',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfillConfirm => 'Sí, empezar';

  @override
  String get maintenanceDeepBackfillDescription =>
      'Compara todos los registros con tus otros dispositivos y completa lo que falta';

  @override
  String get maintenanceDeepBackfillMessage =>
      'Esto envía a tus otros dispositivos una lista de todos los registros de este dispositivo, incluidos los eliminados. Cada uno la compara con sus propios registros, pide lo que le falta y devuelve lo que le falta a este dispositivo. Tus otros dispositivos deben estar conectados para responder.';

  @override
  String maintenanceDeepBackfillProgress(int advertised, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'registros listados',
      one: 'registro listado',
    );
    return '$advertised de $total $_temp0';
  }

  @override
  String get maintenanceDeleteAgentDb => 'Eliminar la base de datos de agentes';

  @override
  String get maintenanceDeleteAgentDbDescription =>
      'Eliminar la base de datos de agentes y reiniciar la app';

  @override
  String get maintenanceDeleteDatabaseConfirm => 'Sí, eliminar base de datos';

  @override
  String maintenanceDeleteDatabaseQuestion(String databaseName) {
    return '¿Estás seguro de que quieres eliminar la base de datos $databaseName?';
  }

  @override
  String get maintenanceDeleteEditorDb =>
      'Eliminar la base de datos de borradores del editor';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Eliminar base de datos de borradores del editor';

  @override
  String get maintenanceDeleteSyncDb =>
      'Eliminar la base de datos de sincronización';

  @override
  String get maintenanceDeleteSyncDbDescription =>
      'Eliminar base de datos de sincronización';

  @override
  String get maintenanceGenerateEmbeddings => 'Generar embeddings';

  @override
  String get maintenanceGenerateEmbeddingsCategories => 'Categorías';

  @override
  String get maintenanceGenerateEmbeddingsConfirm => 'Sí, generar';

  @override
  String get maintenanceGenerateEmbeddingsDescription =>
      'Generar embeddings para las entradas de las categorías seleccionadas';

  @override
  String maintenanceGenerateEmbeddingsProgress(
    int processed,
    int total,
    int embedded,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      embedded,
      locale: localeName,
      other: '$embedded incrustadas',
      one: '1 incrustada',
    );
    String _temp1 = intl.Intl.pluralLogic(
      embedded,
      locale: localeName,
      other: '$embedded incrustadas',
      one: '1 incrustada',
    );
    String _temp2 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$processed / $total entradas ($_temp0)',
      one: '$processed / $total entrada ($_temp1)',
    );
    return '$_temp2';
  }

  @override
  String get maintenancePopulatePhaseAgentEntities =>
      'Procesando entidades de agentes...';

  @override
  String get maintenancePopulatePhaseAgentLinks =>
      'Procesando enlaces de agentes...';

  @override
  String get maintenancePopulatePhaseJournal =>
      'Procesando entradas del diario...';

  @override
  String get maintenancePopulatePhaseLinks =>
      'Procesando enlaces de entradas...';

  @override
  String get maintenancePopulateSequenceLog =>
      'Llenar registro de secuencia de sincronización';

  @override
  String maintenancePopulateSequenceLogComplete(int count) {
    return '$count entradas indexadas';
  }

  @override
  String get maintenancePopulateSequenceLogConfirm => 'Sí, llenar';

  @override
  String get maintenancePopulateSequenceLogDescription =>
      'Indexar entradas existentes para soporte de relleno';

  @override
  String get maintenancePopulateSequenceLogMessage =>
      'Esto escaneará todas las entradas del diario y las añadirá al registro de secuencia de sincronización. Esto habilita las respuestas de relleno para entradas creadas antes de que se añadiera esta función.';

  @override
  String get maintenancePurgeDeleted => 'Purgar elementos eliminados';

  @override
  String get maintenancePurgeDeletedConfirm => 'Sí, purgar todo';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Purgar permanentemente todos los elementos eliminados';

  @override
  String get maintenancePurgeDeletedMessage =>
      '¿Estás seguro de que quieres purgar todos los elementos eliminados? Esta acción no se puede deshacer.';

  @override
  String get maintenancePurgeSentOutbox =>
      'Purgar elementos enviados antiguos de la bandeja de salida';

  @override
  String get maintenancePurgeSentOutboxConfirm => 'Sí, purgar';

  @override
  String get maintenancePurgeSentOutboxDescription =>
      'Eliminar filas de la bandeja de salida enviadas hace más de 7 días y liberar disco';

  @override
  String get maintenancePurgeSentOutboxQuestion =>
      '¿Purgar elementos de la bandeja de salida enviados hace más de 7 días? Esto elimina las filas ya enviadas por bloques y ejecuta VACUUM para liberar disco. Los elementos pendientes y con error se conservan.';

  @override
  String get maintenanceRecreateFts5 => 'Recrear el índice de texto completo';

  @override
  String get maintenanceRecreateFts5Confirm => 'Sí, recrear índice';

  @override
  String get maintenanceRecreateFts5Description =>
      'Recrear índice de búsqueda de texto completo';

  @override
  String get maintenanceRecreateFts5Message =>
      '¿Estás seguro de que quieres recrear el índice de texto completo? Esto puede tardar un tiempo.';

  @override
  String get maintenanceRepairScreenshotPaths =>
      'Reparar almacenamiento de capturas';

  @override
  String get maintenanceRepairScreenshotPathsDescription =>
      'Mueve las capturas guardadas por versiones anteriores a la carpeta correcta para que el análisis de imágenes con IA pueda leerlas.';

  @override
  String maintenanceRepairScreenshotPathsResult(
    int repaired,
    int missing,
    int conflicts,
    int failed,
  ) {
    return 'Reparación de capturas completada: $repaired corregidas, $missing ausentes, $conflicts conflictos, $failed fallidas.';
  }

  @override
  String get maintenanceRestoreMissingSleep => 'Restaurar el sueño que falta';

  @override
  String get maintenanceRestoreMissingSleepDescription =>
      'Reconstruye el sueño ligero de noches pasadas, que una versión anterior dejaba fuera del gráfico Dormido.';

  @override
  String maintenanceRestoreMissingSleepResult(
    int created,
    int scanned,
    int failed,
  ) {
    return 'Sueño restaurado: $created añadidas de $scanned revisadas, $failed con error.';
  }

  @override
  String get maintenanceReSync => 'Historial de mensajes';

  @override
  String get maintenanceReSyncAgentEntities => 'Entidades de agente';

  @override
  String get maintenanceReSyncAgentLinks => 'Enlaces de agente';

  @override
  String get maintenanceReSyncCompleteDescription =>
      'Tus otros dispositivos los recibirán cuando la sincronización se ponga al día.';

  @override
  String get maintenanceReSyncCompleteTitle => 'Mensajes en cola';

  @override
  String get maintenanceReSyncCustom => 'Personalizado';

  @override
  String get maintenanceReSyncDescription =>
      'Poner mensajes en cola para tus otros dispositivos';

  @override
  String get maintenanceReSyncEntityTypes => 'Tipos de entidad';

  @override
  String get maintenanceReSyncEverything => 'Todo';

  @override
  String get maintenanceReSyncFailed =>
      'No se pudieron poner los mensajes en cola. Inténtalo de nuevo.';

  @override
  String get maintenanceReSyncInvalidRange =>
      'El inicio debe ser anterior al fin';

  @override
  String get maintenanceReSyncJournalEntities => 'Entradas del diario';

  @override
  String get maintenanceReSyncLast30Days => 'Últimos 30 días';

  @override
  String maintenanceReSyncPartialDescription(int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: 'Han fallado $failed entradas. Reintenta solo esas entradas.',
      one: 'Ha fallado 1 entrada. Reintenta solo esa entrada.',
    );
    return '$_temp0';
  }

  @override
  String maintenanceReSyncPartialTitle(int succeeded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'mensajes',
      one: 'mensaje',
    );
    return '$succeeded de $total $_temp0 en cola';
  }

  @override
  String get maintenanceReSyncRetryFailed => 'Reintentar entradas fallidas';

  @override
  String get maintenanceReSyncSelectAtLeastOne =>
      'Selecciona al menos un tipo de entidad';

  @override
  String get maintenanceReSyncSending => 'Preparando mensajes';

  @override
  String get maintenanceReSyncStart => 'Iniciar';

  @override
  String get maintenanceSyncDefinitions =>
      'Sincronizar valores medibles, paneles, hábitos, categorías y ajustes de IA';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Sincronizar valores medibles, paneles, hábitos, categorías y ajustes de IA';

  @override
  String markdownRemoteImageBlocked(String host) {
    return 'Imagen de $host no cargada';
  }

  @override
  String get matrixStatsConflicts => 'Conflictos';

  @override
  String get matrixStatsCopyDiagnostics => 'Copiar diagnósticos';

  @override
  String get matrixStatsCopyDiagnosticsTooltip =>
      'Copiar los diagnósticos de sincronización al portapapeles';

  @override
  String get matrixStatsDbApplied => 'Aplicado a la base de datos';

  @override
  String get matrixStatsDbApply => 'Aplicación a la base de datos';

  @override
  String get matrixStatsDbIgnoredVectorClock =>
      'Ignorado por la base de datos (VectorClock)';

  @override
  String get matrixStatsDbMissingBase => 'Base ausente en la BD';

  @override
  String matrixStatsDbMissingBaseValue(Object count) {
    return 'Base ausente en la BD: $count';
  }

  @override
  String get matrixStatsDiagnostics => 'Diagnósticos';

  @override
  String matrixStatsDroppedByType(Object type) {
    return 'Descartado ($type)';
  }

  @override
  String get matrixStatsEntryLinkNoops => 'Operaciones nulas de EntryLink';

  @override
  String get matrixStatsForceRescan => 'Forzar reescaneo';

  @override
  String get matrixStatsForceRescanTooltip =>
      'Forzar el reescaneo y la recuperación ahora';

  @override
  String get matrixStatsLastIgnored => 'Últimos ignorados:';

  @override
  String get matrixStatsLegendTooltip =>
      'Leyenda:\n• dbApplied = filas escritas en la base de datos\n• dbIgnoredByVectorClock = datos entrantes antiguos o idénticos ignorados por la base de datos\n• conflictsCreated = relojes vectoriales simultáneos registrados\n• dbMissingBase = omitido mientras se espera una dependencia que falta\n• dbEntryLinkNoop = el enlace ya existe, no se escribió nada\n• droppedByType.<type> = descartes por tipo tras reintentos o al ignorar mensajes antiguos\n• queueActive = eventos entrantes pendientes de aplicar\n• signalConnectivity = impulsos de sincronización tras recuperar la conexión';

  @override
  String get matrixStatsQueueActive => 'Cola (activa)';

  @override
  String get matrixStatsRefresh => 'Actualizar';

  @override
  String get matrixStatsRefreshDiagnosticsTooltip => 'Actualizar diagnósticos';

  @override
  String get matrixStatsRetryNow => 'Reintentar ahora';

  @override
  String get matrixStatsRetryNowTooltip =>
      'Reintentar ahora los fallos pendientes';

  @override
  String get matrixStatsSignals => 'Señales';

  @override
  String get matrixStatsSignalsConnectivity => 'Señales (conectividad)';

  @override
  String get matrixStatsTopKpis => 'Indicadores principales';

  @override
  String get measurableChoiceNotFound => 'Opción eliminada';

  @override
  String get measurableDeleteConfirm => 'Sí, eliminar este valor medible';

  @override
  String get measurableDeleteQuestion =>
      '¿Quieres eliminar esta definición de valor medible?';

  @override
  String get measurableNotFound => 'Valor medible no encontrado';

  @override
  String get measurementChoicePrompt => 'Elige una';

  @override
  String measurementChoiceSelectSemantic(String title) {
    return 'Seleccionar $title';
  }

  @override
  String get measurementCommentHint => 'Añade una nota (opcional)';

  @override
  String get measurementCommentSemantic => 'Comentario, opcional';

  @override
  String measurementObservedAtChangeSemantic(String dateTime) {
    return 'Observado el $dateTime. Cambiar la fecha y la hora.';
  }

  @override
  String get measurementQuickAddLabel => 'Registro rápido';

  @override
  String measurementQuickLogSemantic(String value) {
    return 'Registrar $value inmediatamente';
  }

  @override
  String get measurementSaveError =>
      'No se ha podido guardar esta medición. Inténtalo de nuevo.';

  @override
  String get measurementSetObservedAtNowSemantic =>
      'Establecer la fecha y hora observadas en este momento';

  @override
  String get measurementTimeLabel => 'Hora';

  @override
  String measurementValueSemantic(String measurable) {
    return 'Valor de $measurable';
  }

  @override
  String get mediaShowInFileExplorerAction =>
      'Mostrar en el Explorador de archivos';

  @override
  String get mediaShowInFilesAction => 'Mostrar en Archivos';

  @override
  String get mediaShowInFinderAction => 'Mostrar en Finder';

  @override
  String get medicationChoose => 'Elegir en Apple Salud';

  @override
  String get medicationDose => 'Dosis diaria habitual';

  @override
  String get medicationFailed =>
      'No se pudieron leer los medicamentos. Inténtalo de nuevo.';

  @override
  String get medicationHelp =>
      'Elige los medicamentos de este hábito e indica tu dosis habitual. El hábito se marca cuando los hayas tomado todos ese día.';

  @override
  String get medicationNone =>
      'Lotti aún no ve medicamentos. Elige en Apple Salud cuáles puede leer.';

  @override
  String get medicationTitle => 'Medicamentos de Apple Salud';

  @override
  String get modalityAudioDescription =>
      'Capacidades de procesamiento de audio';

  @override
  String get modalityAudioName => 'Audio';

  @override
  String get modalityImageDescription =>
      'Capacidades de procesamiento de imágenes';

  @override
  String get modalityImageName => 'Imagen';

  @override
  String get modalityTextDescription =>
      'Contenido y procesamiento basado en texto';

  @override
  String get modalityTextName => 'Texto';

  @override
  String get modelAddPageTitle => 'Añadir modelo';

  @override
  String get modelChoiceAnswerer => '¿Quién responde?';

  @override
  String modelChoiceAnswers(String model) {
    return 'Responde $model';
  }

  @override
  String get modelChoiceInTheCloud => 'En la nube';

  @override
  String get modelChoiceOnThisDevice => 'En este dispositivo';

  @override
  String get modelChoiceRunsHere => 'se ejecuta en este dispositivo';

  @override
  String modelChoiceSentTo(String provider) {
    return 'se envía a $provider';
  }

  @override
  String get modelChoiceUsual => 'tu modelo habitual';

  @override
  String get modelChoiceWriter => '¿Quién lo escribe?';

  @override
  String get modelEditBackTooltip => 'Atrás';

  @override
  String get modelEditDescriptionHint => 'Describe este modelo';

  @override
  String get modelEditDescriptionLabel => 'Descripción';

  @override
  String get modelEditDisplayNameHint => 'Un nombre amigable para este modelo';

  @override
  String get modelEditDisplayNameLabel => 'Nombre visible';

  @override
  String get modelEditFunctionCallingDescription =>
      'Este modelo admite llamadas a funciones y herramientas.';

  @override
  String get modelEditFunctionCallingLabel => 'Llamadas a funciones';

  @override
  String get modelEditGeminiThinkingModeLabel =>
      'Modo de pensamiento de Gemini';

  @override
  String get modelEditInputModalitiesHint => 'Selecciona los tipos de entrada';

  @override
  String get modelEditInputModalitiesLabel => 'Modalidades de entrada';

  @override
  String get modelEditLoadError =>
      'Error al cargar la configuración del modelo';

  @override
  String get modelEditMaxTokensHint => 'Opcional — déjalo vacío para ilimitado';

  @override
  String get modelEditMaxTokensLabel => 'Tokens máximos de compleción';

  @override
  String get modelEditModalityNoneSelected => 'Ninguno seleccionado';

  @override
  String get modelEditOutputModalitiesHint => 'Selecciona los tipos de salida';

  @override
  String get modelEditOutputModalitiesLabel => 'Modalidades de salida';

  @override
  String get modelEditPageTitle => 'Editar modelo';

  @override
  String get modelEditProviderHint => 'Selecciona un proveedor';

  @override
  String get modelEditProviderLabel => 'Proveedor';

  @override
  String get modelEditProviderModelIdHint => 'p. ej. gpt-4-turbo';

  @override
  String get modelEditProviderModelIdLabel => 'ID de modelo del proveedor';

  @override
  String get modelEditReasoningDescription =>
      'Este modelo puede pensar antes de responder. En los modelos compatibles, eliges en el perfil cuánto piensa.';

  @override
  String get modelEditReasoningLabel => 'Puede pensar';

  @override
  String get modelEditSectionCapabilities => 'Capacidades';

  @override
  String get modelEditSectionIdentity => 'Identidad';

  @override
  String modelManagementSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 's',
      one: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 's',
      one: '',
    );
    return '$count modelo$_temp0 seleccionado$_temp1';
  }

  @override
  String get momentAnswerHint => 'Tómate tu tiempo';

  @override
  String get momentAnswerLabel => 'Tu respuesta';

  @override
  String get momentAnswerNotSaved => 'Tu respuesta no está guardada.';

  @override
  String get momentAnswerSave => 'Guardar entrada';

  @override
  String momentMissingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudo añadir a $count personas',
      one: 'No se pudo añadir a 1 persona',
    );
    return '$_temp0';
  }

  @override
  String momentMissingPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron añadir $count fotos o vídeos',
      one: 'No se pudo añadir 1 foto o vídeo',
    );
    return '$_temp0';
  }

  @override
  String momentNoteMood(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'veryUnpleasant': 'muy desagradable',
        'unpleasant': 'desagradable',
        'slightlyUnpleasant': 'algo desagradable',
        'slightlyPleasant': 'algo agradable',
        'pleasant': 'agradable',
        'veryPleasant': 'muy agradable',
        'other': 'neutro',
      },
    );
    return 'Estado de ánimo: $_temp0';
  }

  @override
  String momentNotePlace(String places) {
    return 'Lugar: $places';
  }

  @override
  String get momentNotesLabel => '¿Quieres añadir algo?';

  @override
  String momentNoteSteps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString pasos',
      one: '1 paso',
    );
    return '$_temp0';
  }

  @override
  String momentNoteWith(String names) {
    return 'Con: $names';
  }

  @override
  String get momentNoteWorkout => 'Entrenamiento';

  @override
  String get momentNotSaved => 'El borrador no está guardado.';

  @override
  String momentPhotoRemove(int number) {
    return 'Quitar la foto $number';
  }

  @override
  String get momentPick => 'Elegir un momento';

  @override
  String get momentPickFailed => 'No se pudieron abrir las sugerencias';

  @override
  String get momentPickHint =>
      'De las sugerencias de diario de Apple. Lotti solo ve lo que eliges.';

  @override
  String get momentPicturesTitle => 'Fotos y vídeos';

  @override
  String get momentPlaceOnMap => 'Un lugar en el mapa';

  @override
  String get momentPlaceRemove => 'Quitar el lugar';

  @override
  String get momentQuestionTitle => 'Una pregunta para ti';

  @override
  String get momentReopen => 'Volver a abrir';

  @override
  String momentSaving(int number, int total) {
    return 'Añadiendo $number de $total';
  }

  @override
  String momentVideoRemove(int number) {
    return 'Quitar el vídeo $number';
  }

  @override
  String get momentWhoIsComing => '¿Quién viene?';

  @override
  String get multiSelectAddButton => 'Añadir';

  @override
  String multiSelectAddButtonWithCount(int count) {
    return 'Añadir ($count)';
  }

  @override
  String get multiSelectNoItemsFound => 'No se encontraron elementos';

  @override
  String get navSidebarCloseLabel => 'Cerrar navegación';

  @override
  String get navSidebarManualBrowserHint => 'Se abre en tu navegador';

  @override
  String get navSidebarManualLabel => 'Manual';

  @override
  String get navSidebarOpenLabel => 'Abrir navegación';

  @override
  String get navSidebarRecentsClear => 'Borrar';

  @override
  String get navSidebarRecentsClearSemantics => 'Borrar búsquedas recientes';

  @override
  String navSidebarRecentSearchSemantics(String destination, String query) {
    return 'Buscar $query en $destination';
  }

  @override
  String get navSidebarRecentsTitle => 'Recientes';

  @override
  String get navTabTitleCalendar => 'Daily OS';

  @override
  String get navTabTitleEvents => 'Eventos';

  @override
  String get navTabTitleGoals => 'Objetivos';

  @override
  String get navTabTitleHabits => 'Hábitos';

  @override
  String get navTabTitleInsights => 'Paneles';

  @override
  String get navTabTitleJournal => 'Diario';

  @override
  String get navTabTitlePeople => 'Personas';

  @override
  String get navTabTitleProjects => 'Proyectos';

  @override
  String get navTabTitleSettings => 'Ajustes';

  @override
  String get navTabTitleTasks => 'Tareas';

  @override
  String get nestedAiResponsesLoadFailed =>
      'Los resultados de IA de esta entrada no se cargaron.';

  @override
  String get noDefaultLanguage => 'Sin idioma predeterminado';

  @override
  String get noTasksFound => 'No se encontraron tareas';

  @override
  String get noTasksToLink => 'No hay tareas disponibles para vincular';

  @override
  String get notificationBellEmptySemantics =>
      'Notificaciones, sin alertas sin leer';

  @override
  String get notificationBellTooltip => 'Notificaciones';

  @override
  String notificationBellUnseenSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'alertas sin leer',
      one: 'alerta sin leer',
    );
    return 'Notificaciones, $count $_temp0';
  }

  @override
  String get notificationBellVoiceNotesSemantics =>
      'Notificaciones, notas de voz pendientes';

  @override
  String get notificationChannelRemindersDescription =>
      'Recordatorios de contacto, recordatorios de hábitos y avisos de Lotti.';

  @override
  String get notificationChannelRemindersName => 'Recordatorios';

  @override
  String get notificationInboxDismiss => 'Descartar notificación';

  @override
  String get notificationInboxEmpty => 'Estás al día.';

  @override
  String get notificationInboxError =>
      'No se pudieron cargar las notificaciones.';

  @override
  String get notificationInboxTitle => 'Notificaciones';

  @override
  String get notificationSuggestionAttentionBodyFallback =>
      'Abre la tarea para revisarla.';

  @override
  String notificationSuggestionAttentionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sugerencias necesitan tu atención',
      one: '1 sugerencia necesita tu atención',
    );
    return '$_temp0';
  }

  @override
  String get nudgeBannerDismissForDay => 'Ocultar por hoy';

  @override
  String nudgeBannerDockPageLabel(int index, int count) {
    return 'Mostrar banner $index de $count';
  }

  @override
  String get nudgeBannerRateLabel => 'Valorar';

  @override
  String get nudgeBannerRateTooltip => 'Valorar este banner';

  @override
  String get nudgeBannerRatingSkip => 'Omitir';

  @override
  String get nudgeBannerRatingTitle => '¿Qué te pareció este banner?';

  @override
  String get nudgeBannerSnoozeEightHours => '8 horas';

  @override
  String get nudgeBannerSnoozeLabel => 'Posponer';

  @override
  String get nudgeBannerSnoozeOneHour => '1 hora';

  @override
  String get nudgeBannerSnoozePrompt => '¿Cuándo quieres volver a verlo?';

  @override
  String get nudgeBannerSnoozeSixHours => '6 horas';

  @override
  String get nudgeBannerSnoozeThreeHours => '3 horas';

  @override
  String get nudgeBannerSnoozeTitle => 'Posponer banner';

  @override
  String get onboardingApiKeyConnecting => 'Conectando…';

  @override
  String get onboardingApiKeyEnterKeyHint =>
      'Introduce una clave válida para continuar.';

  @override
  String get onboardingApiKeyError =>
      'No se pudo conectar. Revisa tu clave e inténtalo de nuevo.';

  @override
  String get onboardingApiKeyField => 'Clave de API';

  @override
  String get onboardingApiKeyGetKeyAt => 'Consigue una clave en';

  @override
  String get onboardingApiKeyHide => 'Ocultar clave';

  @override
  String get onboardingApiKeyInvalid =>
      'Esa clave fue rechazada. Revísala y pégala de nuevo.';

  @override
  String get onboardingApiKeyLocalNote =>
      'Se ejecuta en tu dispositivo: no necesitas clave.';

  @override
  String get onboardingApiKeyLocalTitle =>
      'Déjame encontrarlo en tu dispositivo.';

  @override
  String get onboardingApiKeyNoKeyHelp =>
      '¿Primera vez? Inicia sesión, crea una clave de API y pégala — gratis para empezar.';

  @override
  String get onboardingApiKeyProviderCaption => 'Tu proveedor';

  @override
  String get onboardingApiKeyReveal => 'Mostrar clave';

  @override
  String get onboardingApiKeyTitle => 'Pega tu clave de API';

  @override
  String onboardingApiKeyUnreachable(String providerName) {
    return 'No se pudo conectar con $providerName. Revisa la clave o tu conexión e inténtalo de nuevo.';
  }

  @override
  String get onboardingApiKeyVerifiedText =>
      'Continúa y lo configuro todo por ti.';

  @override
  String get onboardingApiKeyVerifiedTitle => 'Funciona';

  @override
  String get onboardingApiKeyVerifying => 'Verificando…';

  @override
  String get onboardingCaptureThinking =>
      'Convirtiendo tus palabras en una tarea…';

  @override
  String get onboardingCategoryAddOwn => 'Añadir la tuya';

  @override
  String get onboardingCategoryContinue => 'Continuar';

  @override
  String get onboardingCategoryExplanation =>
      'Cada área de tu vida tiene su propio espacio.';

  @override
  String get onboardingCategoryFamily => 'Familia';

  @override
  String get onboardingCategoryFitness => 'Fitness';

  @override
  String get onboardingCategoryFriends => 'Amigos';

  @override
  String get onboardingCategoryPickOne =>
      'Elige al menos un área para continuar.';

  @override
  String get onboardingCategoryResolution => 'Hacer un propósito';

  @override
  String get onboardingCategoryTitle => '¿Dónde quieres que trabaje tu IA?';

  @override
  String get onboardingCategoryWhy => '¿Por qué áreas?';

  @override
  String onboardingCategoryWhyDetail(String provider) {
    return 'Cada área puede usar su propia IA. $provider impulsará las áreas que elijas aquí; más adelante puedes asignar diferentes IA a diferentes áreas.';
  }

  @override
  String get onboardingCategoryWork => 'Trabajo';

  @override
  String get onboardingCompanionGreeting => 'Hola, soy Lotti.';

  @override
  String get onboardingCompanionOneKey =>
      'Cuéntame lo que tienes en mente y lo convierto en un plan. Solo necesito una clave.';

  @override
  String onboardingConnectContinueWith(String provider) {
    return 'Continuar con $provider';
  }

  @override
  String get onboardingConnectGeminiName => 'Gemini';

  @override
  String get onboardingConnectGeminiTagline => 'Estados Unidos';

  @override
  String get onboardingConnectGuide =>
      'Yo elegiría Mistral: con su única clave puedo pensar, transcribir lo que dices y leerte en voz alta.';

  @override
  String get onboardingConnectHideOtherProviders => 'Ocultar otros proveedores';

  @override
  String get onboardingConnectKeyNote =>
      'Una clave es una especie de contraseña para un servicio de IA.';

  @override
  String get onboardingConnectMistralName => 'Mistral';

  @override
  String get onboardingConnectMistralPitch =>
      'Una clave para pensar, transcribir y hablar · alojado en la UE';

  @override
  String get onboardingConnectMistralTagline => 'Unión Europea';

  @override
  String get onboardingConnectNotSure =>
      'Mistral es la opción predeterminada recomendada.';

  @override
  String get onboardingConnectOllamaName => 'Ollama';

  @override
  String get onboardingConnectOneKeyTitle => 'Una sola clave basta';

  @override
  String get onboardingConnectOpenAiName => 'OpenAI';

  @override
  String get onboardingConnectOtherProviders => 'Otros proveedores';

  @override
  String get onboardingConnectQwenName => 'Qwen';

  @override
  String get onboardingConnectQwenTagline => 'China';

  @override
  String get onboardingConnectRecommended => 'Recomendado';

  @override
  String get onboardingConnectTinyAsrTagline =>
      'En este dispositivo · voz a texto';

  @override
  String get onboardingFirstTaskCreatedTitle => 'Tu primera tarea está lista';

  @override
  String get onboardingFirstTaskTitle => 'Crea tu primera tarea';

  @override
  String get onboardingFirstWordsQuiet =>
      'Ya estamos conectados y puedo ayudarte.';

  @override
  String get onboardingFirstWordsVoiced =>
      '¡Listo, ahora también puedes oírme!';

  @override
  String get onboardingMetricsActiveDays => 'Días activos';

  @override
  String get onboardingMetricsActiveDaysInFirstSeven =>
      'Días activos en los primeros 7';

  @override
  String get onboardingMetricsBaselineCohort =>
      'Cohorte de referencia (antes de FTUE)';

  @override
  String get onboardingMetricsInstallFirstSeenUtc =>
      'Primera instalación detectada (UTC)';

  @override
  String get onboardingMetricsNo => 'No';

  @override
  String get onboardingMetricsReachedRealAha => 'Alcanzó el momento «ajá» real';

  @override
  String get onboardingMetricsYes => 'sí';

  @override
  String get onboardingSpeechModelLanguage => 'Idioma que hablas';

  @override
  String get onboardingSpeechModelText =>
      'Con TinyASR escribo lo que dices, en este dispositivo y en un solo idioma. Para todo lo demás que hago con IA, añade más tarde otro proveedor en Ajustes.';

  @override
  String get onboardingSpeechModelTitle => 'Sin clave, solo una descarga.';

  @override
  String onboardingStageProgress(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get onboardingTaskGuideCreatedText =>
      'Así funciona cada tarea. Puedes editar todo lo que contiene.';

  @override
  String get onboardingTaskGuideDismiss => 'Entendido';

  @override
  String get onboardingTaskGuideInviteText =>
      'Toca el micrófono de abajo y di qué hay que hacer. Convertiré tus palabras en un título y unos pasos.';

  @override
  String get onboardingTaskGuideInviteTitle => 'Vamos a crear tu primera tarea';

  @override
  String get onboardingTaskGuideListeningText =>
      'Di qué hay que hacer y luego detén la grabación.';

  @override
  String get onboardingTaskGuideListeningTitle => 'Te escucho';

  @override
  String get onboardingTaskGuideThinkingText =>
      'El título y mis sugerencias aparecerán aquí en un momento. También puedes escribir tú un título.';

  @override
  String get onboardingWelcomeConnectButton => 'Elige tu cerebro de IA';

  @override
  String get onboardingWelcomeMessage =>
      'Conecta tu cerebro de IA, di una idea y mírala convertirse en una tarea estructurada.';

  @override
  String get onboardingWelcomeOneKeyButton => 'Empezar con una sola clave';

  @override
  String get onboardingWelcomeSettingsNote =>
      'Puedes cambiar todo esto más tarde en Ajustes.';

  @override
  String get onboardingWelcomeSkipButton => 'Explorar primero';

  @override
  String get onboardingWelcomeStepAreas => 'Elige tus áreas';

  @override
  String get onboardingWelcomeStepAreasDetail =>
      'Cada parte de tu vida tiene su propio espacio';

  @override
  String get onboardingWelcomeStepKey => 'Conecta una clave';

  @override
  String get onboardingWelcomeStepKeyDetail =>
      'Para que pueda pensar, escuchar y leer en voz alta';

  @override
  String get onboardingWelcomeStepsCaption => 'Tres cosas y ya estás dentro';

  @override
  String get onboardingWelcomeStepTaskDetail =>
      'Di una cosa y mira cómo se convierte en una tarea';

  @override
  String get onboardingWelcomeTitle => 'Habla. Lotti lo convierte en un plan.';

  @override
  String get optionalCategoryLabel => 'Categoría (opcional)';

  @override
  String get outboxActionRemove => 'Quitar';

  @override
  String get outboxActionRetry => 'Reintentar';

  @override
  String get outboxFailedReassurance =>
      'Sigue guardado en este dispositivo: se sincronizará cuando se resuelva el problema.';

  @override
  String get outboxFilterFailed => 'Fallido';

  @override
  String get outboxFilterWaiting => 'En espera';

  @override
  String get outboxMonitorAttachmentLabel => 'Adjunto';

  @override
  String get outboxMonitorDelete => 'eliminar';

  @override
  String get outboxMonitorDeleteConfirmLabel => 'Eliminar';

  @override
  String get outboxMonitorDeleteConfirmMessage =>
      '¿Estás seguro de que quieres eliminar este elemento de sincronización? Esta acción no se puede deshacer.';

  @override
  String get outboxMonitorDeleteFailed =>
      'Error al eliminar. Por favor, inténtalo de nuevo.';

  @override
  String get outboxMonitorDeleteSuccess => 'Elemento eliminado';

  @override
  String get outboxMonitorEmptyDescription =>
      'No hay elementos de sincronización en esta vista.';

  @override
  String get outboxMonitorEmptyTitle => 'La bandeja de salida está vacía';

  @override
  String get outboxMonitorFetchFailed =>
      'No se pudo cargar la bandeja de salida. Tira hacia abajo para actualizar e inténtalo de nuevo.';

  @override
  String get outboxMonitorLabelError => 'error';

  @override
  String get outboxMonitorLabelPending => 'pendiente';

  @override
  String get outboxMonitorLabelSent => 'enviado';

  @override
  String get outboxMonitorLabelSuccess => 'éxito';

  @override
  String get outboxMonitorNoAttachment => 'sin archivo adjunto';

  @override
  String get outboxMonitorPayloadSizeLabel => 'Tamaño';

  @override
  String get outboxMonitorRetries => 'reintentos';

  @override
  String get outboxMonitorRetriesLabel => 'Reintentos';

  @override
  String get outboxMonitorRetry => 'reintentar';

  @override
  String get outboxMonitorRetryConfirmLabel => 'Reintentar ahora';

  @override
  String get outboxMonitorRetryConfirmMessage =>
      '¿Reintentar este elemento de sincronización ahora?';

  @override
  String get outboxMonitorRetryFailed =>
      'Error al reintentar. Por favor, inténtalo de nuevo.';

  @override
  String get outboxMonitorRetryQueued => 'Reintento programado';

  @override
  String get outboxMonitorSubjectLabel => 'Asunto';

  @override
  String get outboxMonitorVolumeChartTitle =>
      'Volumen de sincronización diario';

  @override
  String get outboxRemoveConfirmMessage =>
      'Este cambio aún no se ha sincronizado. Si lo quitas aquí, no llegará a tus otros dispositivos. Permanece en este dispositivo.';

  @override
  String get outboxRemoveConfirmTitle => '¿Quitar de la cola?';

  @override
  String get outboxRetryAll => 'Reintentar todo';

  @override
  String get outboxShowDetails => 'Mostrar detalles técnicos';

  @override
  String get outboxStatusFailed => 'No se pudo enviar';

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
      other: '$count elementos no se pudieron enviar',
      one: '1 elemento no se pudo enviar',
    );
    return '$_temp0';
  }

  @override
  String outboxSummaryOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos se enviarán cuando te reconectes',
      one: '1 elemento se enviará cuando te reconectes',
    );
    return '$_temp0';
  }

  @override
  String outboxSummarySending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enviando $count elementos…',
      one: 'Enviando 1 elemento…',
    );
    return '$_temp0';
  }

  @override
  String get outboxSummarySynced => 'Todo sincronizado';

  @override
  String outboxSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos esperando para enviar',
      one: '1 elemento esperando para enviar',
    );
    return '$_temp0';
  }

  @override
  String outboxTriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Intentado $count veces',
      one: 'Intentado una vez',
    );
    return '$_temp0';
  }

  @override
  String get panasCompletionText => '¡Gracias por completar el PANAS!';

  @override
  String get panasCompletionTitle => 'Terminado';

  @override
  String get panasEmotionActive => 'Activo/a';

  @override
  String get panasEmotionAfraid => 'Temeroso/a';

  @override
  String get panasEmotionAlert => 'Alerta';

  @override
  String get panasEmotionAshamed => 'Avergonzado/a';

  @override
  String get panasEmotionAttentive => 'Atento/a';

  @override
  String get panasEmotionDetermined => 'Decidido/a';

  @override
  String get panasEmotionDistressed => 'Afligido/a';

  @override
  String get panasEmotionEnthusiastic => 'Entusiasta';

  @override
  String get panasEmotionExcited => 'Emocionado/a';

  @override
  String get panasEmotionGuilty => 'Culpable';

  @override
  String get panasEmotionHostile => 'Hostil';

  @override
  String get panasEmotionInspired => 'Inspirado/a';

  @override
  String get panasEmotionInterested => 'Interesado/a';

  @override
  String get panasEmotionIrritable => 'Irritable';

  @override
  String get panasEmotionJittery => 'Inquieto/a';

  @override
  String get panasEmotionNervous => 'Nervioso/a';

  @override
  String get panasEmotionProud => 'Orgulloso/a';

  @override
  String get panasEmotionScared => 'Asustado/a';

  @override
  String get panasEmotionStrong => 'Fuerte';

  @override
  String get panasEmotionUpset => 'Molesto/a';

  @override
  String get panasInstructionFootnote =>
      'Watson, D., Clark, L. A., & Tellegen, A. (1988). Development and validation of brief measures of positive and negative affect: The PANAS scales. Journal of Personality and Social Psychology, 54(6), 1063–1070.';

  @override
  String get panasInstructionText =>
      'Indica hasta qué punto te sientes así ahora mismo, en este momento.\n\n1—Nada o muy poco,\n2—Un poco,\n3—Moderadamente,\n4—Bastante,\n5—Muchísimo';

  @override
  String get panasInstructionTitle =>
      'Escala de afecto positivo y negativo (PANAS; Watson et al., 1988)';

  @override
  String get panasScaleALittle => 'Un poco';

  @override
  String get panasScaleExtremely => 'Muchísimo';

  @override
  String get panasScaleModerately => 'Moderadamente';

  @override
  String get panasScaleQuiteABit => 'Bastante';

  @override
  String get panasScaleVerySlightlyOrNotAtAll => 'Nada o muy poco';

  @override
  String get privateLabel => 'Privado';

  @override
  String get privateSwitchDescription =>
      'Solo visible cuando se muestran las entradas privadas';

  @override
  String get projectActionAddTask => 'Añadir tarea';

  @override
  String get projectActionArchive => 'Archivar';

  @override
  String get projectActionDelete => 'Eliminar';

  @override
  String get projectActionEdit => 'Editar proyecto';

  @override
  String get projectAgentNotProvisioned =>
      'Todavía no se ha configurado un agente de proyecto para este proyecto.';

  @override
  String get projectAgentSectionTitle => 'Agente';

  @override
  String get projectArchiveSuccess => 'Proyecto archivado';

  @override
  String get projectBriefBlockedLabel => 'Bloqueada:';

  @override
  String projectBriefBlockedMore(int count) {
    return '+$count más';
  }

  @override
  String projectCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count proyectos',
      one: '$count proyecto',
    );
    return '$_temp0';
  }

  @override
  String get projectCreateButton => 'Nuevo proyecto';

  @override
  String get projectCreateTitle => 'Crear proyecto';

  @override
  String get projectDeleteConfirmBody =>
      'El proyecto se eliminará. Sus tareas permanecerán en tu diario.';

  @override
  String get projectDeleteConfirmTitle => '¿Eliminar este proyecto?';

  @override
  String get projectDeleteFailed =>
      'No se pudo eliminar el proyecto. Inténtalo de nuevo.';

  @override
  String get projectDeleteSuccess => 'Proyecto eliminado';

  @override
  String get projectDetailTitle => 'Detalles del proyecto';

  @override
  String get projectErrorCreateFailed => 'Error al crear el proyecto.';

  @override
  String get projectErrorLoadFailed =>
      'No se pudieron cargar los datos del proyecto.';

  @override
  String get projectErrorLoadProjects => 'Error al cargar los proyectos';

  @override
  String get projectErrorUpdateFailed =>
      'No se pudo actualizar el proyecto. Inténtalo de nuevo.';

  @override
  String get projectFilterLabel => 'Proyecto';

  @override
  String get projectHealthBandAtRisk => 'En riesgo';

  @override
  String get projectHealthBandBlocked => 'Bloqueado';

  @override
  String get projectHealthBandOnTrack => 'En marcha';

  @override
  String get projectHealthBandSurviving => 'A flote';

  @override
  String get projectHealthBandWatch => 'Vigilar';

  @override
  String projectHealthConfidence(int confidence) {
    return '$confidence % de confianza';
  }

  @override
  String get projectHealthEmptyBody =>
      'Ejecuta el agente del proyecto para crear una evaluación a partir de la actividad más reciente del proyecto y sus tareas.';

  @override
  String get projectHealthEmptyTitle => 'Aún no hay evaluación de estado';

  @override
  String get projectHealthRunNow => 'Generar informe';

  @override
  String get projectHealthSectionTitle => 'Salud del proyecto';

  @override
  String projectHealthSummary(int projectCount, int taskCount) {
    String _temp0 = intl.Intl.pluralLogic(
      projectCount,
      locale: localeName,
      other: '$projectCount proyectos',
      one: '$projectCount proyecto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      taskCount,
      locale: localeName,
      other: '$taskCount tareas',
      one: '$taskCount tarea',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get projectHealthTitle => 'Proyectos';

  @override
  String projectLinkedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas vinculadas',
      one: '$count tarea vinculada',
    );
    return '$_temp0';
  }

  @override
  String get projectManageTooltip => 'Gestionar proyectos';

  @override
  String get projectNeedsYourOkTitle => 'Necesita tu visto bueno';

  @override
  String get projectNextStepAdded => 'Añadido';

  @override
  String get projectNextStepCreateFailed =>
      'No se pudo crear la tarea. Actualiza ahora para cargar la lista actual o vuelve a intentarlo.';

  @override
  String get projectNextStepCreating => 'Creando tarea…';

  @override
  String get projectNextStepDismiss => 'Descartar';

  @override
  String get projectNextStepDismissed => 'Descartado';

  @override
  String get projectNextStepDone => 'Hecho';

  @override
  String get projectNextStepOpenTask => 'Abrir tarea';

  @override
  String get projectNextStepRetry => 'Reintentar';

  @override
  String get projectNextStepsAddAll => 'Añadir todos como tareas';

  @override
  String projectNextStepsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count h',
      one: 'hace 1 h',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsAgoJustNow => 'ahora mismo';

  @override
  String projectNextStepsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hace $count min',
      one: 'hace 1 min',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count añadidos',
      one: '1 añadido',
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
      other: '$count hechos',
      one: '1 hecho',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsDismissAll => 'Descartar todos';

  @override
  String get projectNextStepsEmpty => 'No hay sugerencias abiertas.';

  @override
  String get projectNextStepsHideHistory => 'Ocultar historial';

  @override
  String projectNextStepsLastLooked(String ago) {
    return 'Última revisión $ago.';
  }

  @override
  String projectNextStepsLastRun(String summary, String ago) {
    return 'Última ejecución: $summary · $ago';
  }

  @override
  String get projectNextStepsShowHistory => 'Mostrar historial';

  @override
  String projectNextStepsShowMore(int count) {
    return 'Mostrar $count más';
  }

  @override
  String get projectNextStepsSwipeHint =>
      'Desliza un paso a la derecha para añadirlo y a la izquierda para descartarlo.';

  @override
  String get projectNoProjects => 'Aún no hay proyectos';

  @override
  String get projectNotFound => 'Proyecto no encontrado';

  @override
  String projectPickerCreateLabel(String title) {
    return 'Crear proyecto «$title»';
  }

  @override
  String get projectPickerLabel => 'Proyecto';

  @override
  String projectPickerOpenProject(String project) {
    return 'Abrir $project';
  }

  @override
  String get projectPickerUnassigned => 'Sin proyecto';

  @override
  String get projectPickerUpdateFailed =>
      'No se pudo cambiar el proyecto de la tarea. Comprueba la categoría y la privacidad e inténtalo de nuevo.';

  @override
  String get projectProposalApply => 'Aplicar';

  @override
  String get projectProposalKeep => 'Dejar como está';

  @override
  String get projectProposedTaskSubtitle => 'Tarea que el agente quiere crear';

  @override
  String get projectProposedTaskTag => 'Propuesta';

  @override
  String get projectRecommendationsTitle => 'A continuación';

  @override
  String get projectRecommendationUpdateError =>
      'No se pudo actualizar la recomendación. Inténtalo de nuevo.';

  @override
  String get projectsClearFilters => 'Borrar filtros';

  @override
  String get projectsEmptyBody =>
      'Crea un proyecto para reunir tareas relacionadas, progreso e información del agente.';

  @override
  String get projectsEmptyCurrentBody =>
      'Los proyectos completados y archivados están apartados. Cambia a Todos para volver a verlos.';

  @override
  String get projectsEmptyCurrentTitle => 'No hay proyectos actuales';

  @override
  String get projectsEmptyFilteredBody =>
      'Ajusta la búsqueda o los filtros para volver a mostrar proyectos coincidentes.';

  @override
  String get projectsEmptyFilteredTitle =>
      'Ningún proyecto coincide con esta vista';

  @override
  String get projectsEmptyTitle => 'Empieza tu primer proyecto';

  @override
  String get projectsFilterOnlyOutOfDate => 'Solo resúmenes desactualizados';

  @override
  String get projectsFilterStatusLabel => 'Estado:';

  @override
  String get projectsFilterTooltip => 'Filtrar proyectos';

  @override
  String get projectShowcaseAiReportTitle => 'Informe de IA';

  @override
  String projectShowcaseBlockedLegend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bloqueadas',
      one: '$count bloqueada',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseBlockedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas bloqueadas',
      one: '$count tarea bloqueada',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseCompletedLegend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completadas',
      one: '$count completada',
    );
    return '$_temp0';
  }

  @override
  String get projectShowcaseDescriptionTitle => 'Descripción';

  @override
  String projectShowcaseDueDate(String date) {
    return 'Vence $date';
  }

  @override
  String get projectShowcaseHealthScoreDescription =>
      'Esta puntuación se basa en la velocidad de las tareas, los bloqueos y el tiempo que queda hasta la fecha límite.';

  @override
  String get projectShowcaseHealthScoreTitle => 'Puntuación de salud';

  @override
  String get projectShowcaseNoResults =>
      'Ningún proyecto coincide con tu búsqueda.';

  @override
  String get projectShowcaseOneOnOneReviewsTab => 'Revisiones 1:1';

  @override
  String get projectShowcaseOngoing => 'En curso';

  @override
  String get projectShowcaseProjectTasksTab => 'Tareas del proyecto';

  @override
  String get projectShowcaseSearchHint => 'Buscar proyectos';

  @override
  String projectShowcaseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '$count sesión',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseTasksCompleted(int completed, int total) {
    return '$completed/$total tareas completadas';
  }

  @override
  String projectShowcaseUpdatedHoursAgo(int hours) {
    return 'Actualizado hace $hours h ↻';
  }

  @override
  String projectShowcaseUpdatedMinutesAgo(int minutes) {
    return 'Actualizado hace $minutes min ↻';
  }

  @override
  String get projectShowcaseUsefulness => 'Utilidad';

  @override
  String get projectShowcaseViewBlocker => 'Ver bloqueo';

  @override
  String get projectsInferenceProfileMissing => 'Falta el perfil de inferencia';

  @override
  String get projectsInferenceProfileNone => 'Sin perfil de inferencia';

  @override
  String get projectsScopeAll => 'Todos';

  @override
  String get projectsScopeCurrent => 'Actuales';

  @override
  String get projectsShowInferenceProfile => 'Mostrar perfil de inferencia';

  @override
  String get projectsSortActionable => 'Requiere atención';

  @override
  String get projectsSortName => 'Nombre';

  @override
  String get projectsSortRecent => 'Actualizados recientemente';

  @override
  String get projectsSortTargetDate => 'Fecha objetivo';

  @override
  String get projectsSortTooltip => 'Ordenar proyectos';

  @override
  String get projectStatusActive => 'Activo';

  @override
  String get projectStatusArchived => 'Archivado';

  @override
  String get projectStatusChangeTitle => 'Cambiar estado';

  @override
  String get projectStatusCompleted => 'Completado';

  @override
  String get projectStatusMonitoring => 'En observación';

  @override
  String get projectStatusOnHold => 'En pausa';

  @override
  String get projectStatusOpen => 'Abierto';

  @override
  String get projectSummaryOutdated => 'El resumen está desactualizado.';

  @override
  String projectSummaryOutdatedScheduled(String date, String time) {
    return 'El resumen está desactualizado. La próxima actualización será el $date a las $time.';
  }

  @override
  String get projectsUnavailableCategory => 'Categoría no disponible';

  @override
  String get projectTargetDateLabel => 'Fecha objetivo';

  @override
  String get projectTaskProgressNone => 'No hay tareas';

  @override
  String get projectTasksDoneInGroups =>
      'Mantener las tareas hechas en sus grupos';

  @override
  String get projectTasksDueLater => 'Más adelante';

  @override
  String get projectTasksDueNone => 'Sin fecha';

  @override
  String get projectTasksDueOverdue => 'Vencidas';

  @override
  String get projectTasksDueThisWeek => 'Esta semana';

  @override
  String get projectTasksGroupBy => 'Agrupar por';

  @override
  String get projectTasksGroupByCreationMonth => 'Mes de creación';

  @override
  String get projectTasksGroupByDueWindow => 'Vencimiento';

  @override
  String get projectTasksGroupByNone => 'Ninguno';

  @override
  String get projectTasksGroupByPriority => 'Prioridad';

  @override
  String get projectTasksGroupByStatus => 'Estado';

  @override
  String projectTasksGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '1 tarea',
    );
    return '$_temp0';
  }

  @override
  String get projectTasksGroupDone => 'Hecho';

  @override
  String get projectTasksSortActionability => 'Requiere atención';

  @override
  String get projectTasksSortAndGroup => 'Ordenar y agrupar';

  @override
  String get projectTasksSortBy => 'Ordenar por';

  @override
  String get projectTasksSortCreated => 'Creación';

  @override
  String get projectTasksSortDueDate => 'Fecha de vencimiento';

  @override
  String get projectTasksSortEstimate => 'Estimación';

  @override
  String get projectTasksSortPriority => 'Prioridad';

  @override
  String get projectTasksSortRecentlyUpdated => 'Actualización reciente';

  @override
  String get projectTasksSortTitle => 'Título';

  @override
  String get projectTimelineTitle => 'Cronología';

  @override
  String projectTimeTracked(String duration) {
    return '$duration registrado';
  }

  @override
  String get projectTitleLabel => 'Título del proyecto';

  @override
  String get projectTitleRequired =>
      'El título del proyecto no puede estar vacío';

  @override
  String get promptDefaultModelBadge => 'Predeterminado';

  @override
  String get promptGenerationCardTitle => 'Prompt de programación con IA';

  @override
  String get promptGenerationCopiedSnackbar => 'Prompt copiado al portapapeles';

  @override
  String get promptGenerationCopyButton => 'Copiar prompt';

  @override
  String get promptGenerationCopyTooltip => 'Copiar prompt al portapapeles';

  @override
  String get promptGenerationExpandTooltip => 'Mostrar prompt completo';

  @override
  String get promptGenerationFullPromptLabel => 'Prompt completo:';

  @override
  String get promptGenerationPlayTooltip => 'Leer el prompt en voz alta';

  @override
  String get promptSelectionModalTitle => 'Seleccionar prompt preconfigurado';

  @override
  String get provisionedSyncCopiedToClipboard => 'Copiado al portapapeles';

  @override
  String get provisionedSyncDisconnect =>
      'Dejar de sincronizar este dispositivo';

  @override
  String get provisionedSyncDone => 'Conectado';

  @override
  String get provisionedSyncError => 'Ese código no ha funcionado';

  @override
  String get provisionedSyncErrorConfigurationFailed =>
      'Algo salió mal al conectar. Inténtalo de nuevo; si sigue fallando, comprueba que el otro dispositivo aún sincroniza.';

  @override
  String get provisionedSyncErrorLoginFailed =>
      'El servidor no aceptó las credenciales de ese código. Un código deja de funcionar cuando cambia la contraseña de la cuenta — consigue uno nuevo en tu otro dispositivo, o simplemente reintenta si solo falló la conexión.';

  @override
  String get provisionedSyncErrorUntrusted =>
      'Este código no está firmado por Lotti Sync, así que no se ha usado y no ha cambiado nada en este dispositivo. Consigue un código nuevo desde tu suscripción o desde uno de tus dispositivos.';

  @override
  String get provisionedSyncImportButton => 'Continuar';

  @override
  String get provisionedSyncImportHint =>
      'Pega aquí el código de emparejamiento';

  @override
  String get provisionedSyncImportTitle => 'Configurar la sincronización';

  @override
  String get provisionedSyncJoiningRoom =>
      'Configurando el almacenamiento compartido…';

  @override
  String get provisionedSyncLoggingIn =>
      'Conectando con tu cuenta de sincronización…';

  @override
  String get provisionedSyncPasteClipboard => 'Pegar desde el portapapeles';

  @override
  String get provisionedSyncRetry => 'Reintentar';

  @override
  String get provisionedSyncRotatingPassword => 'Protegiendo este dispositivo…';

  @override
  String get provisionedSyncSubtitle => 'Empareja y gestiona tus dispositivos';

  @override
  String get provisionedSyncSummaryHomeserver => 'Servidor de sincronización';

  @override
  String get provisionedSyncSummaryUser => 'Cuenta de sincronización';

  @override
  String get provisionedSyncTitle => 'Dispositivos';

  @override
  String get queryActionsAccept => 'Aceptar';

  @override
  String get queryActionsAcceptAll => 'Aceptar todos';

  @override
  String get queryActionsDismiss => 'Descartar';

  @override
  String get queryActionsDismissAll => 'Descartar todos';

  @override
  String get queryActionsIncomplete =>
      'No se pudieron aplicar algunos cambios. Los cambios ya aplicados no se repetirán cuando lo intentes de nuevo.';

  @override
  String get queryActionsReview => 'Cambios propuestos';

  @override
  String queryActionsTarget(String target) {
    return 'Para: $target';
  }

  @override
  String get queryAllSources => 'Todos';

  @override
  String get queryArchiveChat => 'Archivar chat';

  @override
  String get queryArchiveConfirmation =>
      'Chat archivado. Sus conclusiones siguen disponibles.';

  @override
  String get queryArchivedChats => 'Chats archivados';

  @override
  String get queryArchivedReadOnly =>
      'Este chat está archivado. Restáuralo para continuar la conversación.';

  @override
  String get queryAsk => 'Preguntar';

  @override
  String get queryAskCategory => 'Preguntar sobre esta categoría';

  @override
  String get queryAskProject => 'Preguntar sobre este proyecto';

  @override
  String get queryAskTask => 'Preguntar sobre esta tarea';

  @override
  String get queryAudioFailed =>
      'No se pudo preparar o reproducir el audio. Inténtalo de nuevo.';

  @override
  String queryAudioListen(String start, String end) {
    return 'Escuchar · $start–$end';
  }

  @override
  String get queryAudioMissingFile =>
      'La grabación aún no está disponible en este dispositivo.';

  @override
  String get queryAudioNoMatch =>
      'No se pudo asociar esta cita de forma inequívoca con la grabación. Aún puedes abrir la entrada completa.';

  @override
  String get queryAudioOpenRecording => 'Abrir grabación';

  @override
  String queryAudioPlaying(String start, String end) {
    return 'Reproduciendo $start–$end';
  }

  @override
  String get queryAudioPrepare => 'Preparar fragmento de audio';

  @override
  String get queryAudioPreparing => 'Preparando audio…';

  @override
  String get queryAudioReadAloud => 'Leer respuesta en voz alta';

  @override
  String get queryAudioReading => 'Leyendo la respuesta en voz alta';

  @override
  String get queryAudioRetry => 'Reintentar audio';

  @override
  String get queryAudioSetupDetails => 'Detalles de configuración';

  @override
  String get queryAudioSetupRequired =>
      'Los fragmentos de audio necesitan un modelo de transcripción compatible.';

  @override
  String get queryAudioStale =>
      'La grabación ha cambiado. Prepara las marcas de tiempo de nuevo.';

  @override
  String get queryAudioStop => 'Detener audio';

  @override
  String get queryAudioTimingUnavailable =>
      'Para preparar fragmentos, selecciona Melious Whisper o un modelo de transcripción Mistral Voxtral compatible en el perfil de inferencia de este agente. La URL del proveedor debe usar HTTPS.';

  @override
  String get queryAudioTooLarge =>
      'Puedes preparar marcas de tiempo para grabaciones de hasta 25 MB. Elige una grabación más pequeña.';

  @override
  String get queryAudioUploadNotice =>
      'Al preparar las marcas de tiempo, esta grabación se envía al proveedor de transcripción configurado para este agente.';

  @override
  String get queryCategoryAgent => 'Agente de categoría';

  @override
  String get queryChats => 'Chats';

  @override
  String queryChecked(int count) {
    return 'Fuentes comprobadas: $count';
  }

  @override
  String get queryCloseChat => 'Cerrar chat';

  @override
  String get queryCopied => 'Copiado';

  @override
  String get queryCopyQuote => 'Copiar cita';

  @override
  String get queryCoverage => 'Qué se ha buscado';

  @override
  String get queryCoverageCategory => 'Esta categoría';

  @override
  String get queryCoverageExcluded => 'No se buscaron otras categorías.';

  @override
  String get queryCoverageUnreadable =>
      'No había texto para buscar cuando se escribió esta respuesta. Abre la grabación para consultarla.';

  @override
  String get queryCoverageWider => 'Otras entradas de esta categoría';

  @override
  String get queryDeleteChat => 'Eliminar chat';

  @override
  String get queryDeleteExplanation =>
      '¿Eliminar esta conversación? Elige qué ocurre con sus conclusiones compartidas. Las entradas de origen se mantienen.';

  @override
  String get queryDeleteForget => 'Eliminar y olvidar las conclusiones';

  @override
  String get queryDeleteKeep => 'Eliminar y conservar las conclusiones';

  @override
  String get queryDictated =>
      'Puedes editar la transcripción antes de enviar tu pregunta. Es posible que el audio ya se haya enviado a tu proveedor de transcripción.';

  @override
  String get queryDraftProvisional => 'Borrador · aún sin verificar';

  @override
  String get queryDraftRetracted =>
      'No se pudo verificar el borrador de la respuesta. Inténtalo de nuevo.';

  @override
  String get queryEarlierTextOmitted => '[Texto anterior no mostrado]';

  @override
  String get queryEmptyBody =>
      'Pregunta sobre decisiones y trabajo anterior. Las respuestas distinguen los resúmenes de los pasajes exactos.';

  @override
  String get queryEmptyBodyTask =>
      'Pregunta sobre esta tarea o pide que se cambie o escriba algo. Lo que digas aquí forma parte de la tarea, como una nota.';

  @override
  String get queryExactStoredText => 'Texto exacto guardado';

  @override
  String get queryExactText => 'Mostrar texto exacto';

  @override
  String get queryExampleDecision => '¿Qué acordamos?';

  @override
  String get queryExampleMeeting => '¿En qué reunión hablamos de esto?';

  @override
  String get queryExampleSuggestion => '¿Fue una decisión o una sugerencia?';

  @override
  String get queryExpanding => 'Revisando otras entradas de esta categoría…';

  @override
  String get queryFailed =>
      'La búsqueda no pudo finalizar. Inténtalo de nuevo.';

  @override
  String get queryForgetConclusions => 'Olvidar conclusiones';

  @override
  String get queryHideExactText => 'Ocultar texto exacto';

  @override
  String get queryHideSurrounding => 'Ocultar contexto';

  @override
  String get queryHomeOnly => 'Solo ámbito inicial';

  @override
  String get queryHomeScope => 'Ámbito inicial';

  @override
  String get queryIncomplete =>
      'La búsqueda está incompleta. La falta de pruebas no significa que la conversación nunca ocurriera.';

  @override
  String get queryIncompleteShort => 'No se pudieron revisar algunas fuentes.';

  @override
  String get queryInferenceUnavailable =>
      'No hay una configuración de IA utilizable. Configura el modelo del agente o el perfil predeterminado de la categoría y reinténtalo.';

  @override
  String get queryKeepConclusions => 'Conservar conclusiones';

  @override
  String get queryLaterTextOmitted => '[Texto posterior no mostrado]';

  @override
  String get queryMachineTranscript =>
      'Transcripción automática: texto guardado exacto, sin verificar con el audio.';

  @override
  String queryMemoryCount(int count) {
    return 'Conclusiones disponibles de chats anteriores: $count';
  }

  @override
  String queryMissingTranscripts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count grabaciones no tenían texto para buscar cuando se escribió esta respuesta.',
      one: '1 grabación no tenía texto para buscar cuando se escribió esta respuesta.',
    );
    return '$_temp0';
  }

  @override
  String get queryNewChat => 'Nuevo chat';

  @override
  String get queryNoAgent =>
      'Este ámbito necesita su agente habitual. Vuelve a los detalles para asignarlo.';

  @override
  String get queryNotes => 'Notas';

  @override
  String get queryOpenCurrentEntry => 'Abrir la entrada actual';

  @override
  String get queryOpenEntry => 'Abrir entrada';

  @override
  String get queryOriginalsHome =>
      'Consulta solo esta tarea y sus entradas vinculadas directamente.';

  @override
  String get queryOtherProject => 'Fuera del ámbito inicial';

  @override
  String get queryPreparingAnswer => 'Preparando una respuesta…';

  @override
  String queryReachCategory(String category) {
    return 'Busca en este ámbito y en $category.';
  }

  @override
  String queryReachCategoryOnly(String category) {
    return 'Busca dentro de $category.';
  }

  @override
  String get queryReachHome =>
      'Busca solo en este ámbito y sus entradas vinculadas.';

  @override
  String get queryReachUncategorized =>
      'Busca solo en esta tarea y en sus entradas sin categoría vinculadas directamente.';

  @override
  String get queryRecall => 'Esta respuesta utilizó conclusiones guardadas.';

  @override
  String get queryRecordings => 'Grabaciones';

  @override
  String get queryRecordingTranscript => 'Transcripción de la grabación';

  @override
  String get queryRenameChat => 'Renombrar chat';

  @override
  String get queryRestoreChat => 'Restaurar chat';

  @override
  String querySavedConclusion(String date) {
    return 'Conclusión guardada el $date';
  }

  @override
  String get querySavedQuote =>
      'Esta cita guardada refleja la fuente cuando se escribió la respuesta.';

  @override
  String querySavedVersion(String version) {
    return 'Versión guardada: $version';
  }

  @override
  String get querySavedVersionUnavailable => 'Fecha de versión no disponible';

  @override
  String get querySearching => 'Consultando la información disponible…';

  @override
  String get querySearchScope => 'Ámbito de búsqueda y filtros';

  @override
  String querySourceAction(String action, String source) {
    return '$action: $source';
  }

  @override
  String get querySourceChanged => 'La fuente ha cambiado';

  @override
  String get querySourceDeleted => 'Fuente eliminada';

  @override
  String get querySourceMoved => 'Fuente movida a otra categoría';

  @override
  String get querySummaryBased => 'Basado en resúmenes';

  @override
  String get querySummaryCoverage =>
      'Esta respuesta usa resúmenes de tareas o proyectos. No se consultaron las entradas originales.';

  @override
  String get querySummaryCurrent =>
      'Abre una tarea o un proyecto para consultar su resumen actual. Puede haber cambiado desde esta respuesta.';

  @override
  String get querySummaryIncomplete =>
      'Falta información en los resúmenes disponibles.';

  @override
  String get querySummaryOwners => 'Acerca de esta respuesta';

  @override
  String get querySurroundingLimit =>
      'Este es el fragmento guardado, que puede no incluir toda la conversación.';

  @override
  String get querySurroundingText => 'Mostrar contexto';

  @override
  String get queryTranscribing =>
      'Transcribiendo tu grabación. Es posible que tu proveedor ya tenga el audio.';

  @override
  String get queryUnavailable =>
      'Este ámbito ya no está disponible con tu configuración de visibilidad actual.';

  @override
  String get queryUnread => 'Nueva respuesta';

  @override
  String queryWelcomeCategory(String agentName) {
    return 'Pregunta a $agentName sobre esta categoría';
  }

  @override
  String queryWelcomeProject(String agentName) {
    return 'Pregunta a $agentName sobre este proyecto';
  }

  @override
  String queryWelcomeTask(String agentName) {
    return 'Pregunta a $agentName sobre esta tarea';
  }

  @override
  String get queryWriteItNow => 'Escríbelo ya';

  @override
  String get queueCatchUpNowButton => 'Sincronizar ahora';

  @override
  String get queueCatchUpNowDone =>
      'Puesta al día iniciada — la cola se está vaciando.';

  @override
  String queueCatchUpNowError(String reason) {
    return 'Puesta al día fallida: $reason';
  }

  @override
  String get queueDepthCardEmpty => 'Cola vacía — el procesador está al día.';

  @override
  String get queueDepthCardLoading => 'Leyendo profundidad de la cola…';

  @override
  String get queueDepthCardTitle => 'Cola de entrada';

  @override
  String get queueFetchAllHistoryCancel => 'Cancelar';

  @override
  String queueFetchAllHistoryCancelled(int events) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events eventos obtenidos',
      one: '1 evento obtenido',
      zero: 'ningún evento obtenido',
    );
    return 'Cancelado — $_temp0 hasta ahora.';
  }

  @override
  String get queueFetchAllHistoryClose => 'Cerrar';

  @override
  String get queueFetchAllHistoryDescription =>
      'Recorre todo el historial visible de la sala hacia la cola. Puedes cancelarlo en cualquier momento; una nueva ejecución retoma donde se detuvo la paginación.';

  @override
  String queueFetchAllHistoryDone(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages páginas',
      one: '1 página',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages páginas',
      one: '1 página',
    );
    String _temp2 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events eventos obtenidos en $_temp0.',
      one: '1 evento obtenido en $_temp1.',
      zero: 'Ningún evento obtenido.',
    );
    return '$_temp2';
  }

  @override
  String queueFetchAllHistoryError(String reason) {
    return 'Obtención detenida: $reason';
  }

  @override
  String get queueFetchAllHistoryErrorUnknown =>
      'La obtención se detuvo inesperadamente.';

  @override
  String queueFetchAllHistoryProgress(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Página $pages  ·  $events eventos obtenidos',
      one: 'Página $pages  ·  1 evento obtenido',
    );
    return '$_temp0';
  }

  @override
  String get queueFetchAllHistoryTitle => 'Obteniendo historial';

  @override
  String queueSkippedBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count omitidos',
      one: '1 omitido',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedCardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count eventos de sincronización que la cola descartó. Toca reintentar para volver a intentarlo.',
      one: '1 evento de sincronización que la cola descartó. Toca reintentar para volver a intentarlo.',
    );
    return '$_temp0';
  }

  @override
  String get queueSkippedCardTitle => 'Eventos omitidos';

  @override
  String get queueSkippedRetryAll => 'Reintentar eventos omitidos';

  @override
  String queueSkippedRetryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventos en cola para reintento.',
      one: '1 evento en cola para reintento.',
      zero: 'No hay eventos omitidos.',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedRetryAllError(String reason) {
    return 'Reintento fallido: $reason';
  }

  @override
  String get readAloudBack => 'Retroceder 15 segundos';

  @override
  String get readAloudContinue => 'Seguir leyendo';

  @override
  String get readAloudFollow => 'Leer a la par';

  @override
  String get readAloudForward => 'Avanzar 15 segundos';

  @override
  String readAloudListen(int minutes) {
    return 'Escuchar · aprox. $minutes min';
  }

  @override
  String get readAloudPause => 'Pausar la lectura';

  @override
  String get readAloudPlayAgain => 'Reproducir de nuevo';

  @override
  String get readAloudPosition => 'Posición de lectura';

  @override
  String readAloudSpeed(String speed) {
    return 'Velocidad de lectura $speed×';
  }

  @override
  String recordingStripBackTo(String subject) {
    return 'Volver a $subject';
  }

  @override
  String get recordingStripPausedFor => 'En pausa';

  @override
  String get recordingStripPausedHere => 'En pausa aquí';

  @override
  String get recordingStripRecordingFor => 'Grabando para';

  @override
  String get recordingStripRecordingHere => 'Grabando aquí';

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
      'Error al cargar las imágenes. Por favor, inténtalo de nuevo.';

  @override
  String referenceImageSelectionSubtitle(int maxImages) {
    return 'Elige hasta $maxImages imágenes para guiar el estilo visual de la IA';
  }

  @override
  String get referenceImageSelectionTitle =>
      'Seleccionar imágenes de referencia';

  @override
  String get referenceImageSkip => 'Omitir';

  @override
  String relationshipAboutShowAll(int count) {
    return 'Mostrar todo ($count)';
  }

  @override
  String get relationshipAboutShowLess => 'Mostrar menos';

  @override
  String relationshipAboutTitle(String name) {
    return 'Sobre $name';
  }

  @override
  String get relationshipActionCall => 'Llamar';

  @override
  String get relationshipActionEmail => 'Correo';

  @override
  String get relationshipActionFailed =>
      'Nada en este dispositivo puede abrir eso';

  @override
  String get relationshipActionMessage => 'Mensaje';

  @override
  String get relationshipAddChannelButton => 'Añadir medio de contacto';

  @override
  String get relationshipAddChannelFromContacts => 'o desde contactos';

  @override
  String relationshipAddNote(String name) {
    return 'Añadir una nota sobre $name';
  }

  @override
  String get relationshipAddPhotos => 'Añadir fotos';

  @override
  String relationshipAddToTimeline(String name) {
    return 'Añadir a la línea de tiempo de $name';
  }

  @override
  String get relationshipAgentFailedBody =>
      'El proveedor devolvió un error antes de que se escribiera el briefing. Tus check-ins no han cambiado.';

  @override
  String get relationshipAgentFailedNoModel =>
      'No hay ningún modelo configurado para briefings. Elige uno o añade uno en Ajustes de IA.';

  @override
  String get relationshipAgentFailedPlain => 'La última ejecución falló';

  @override
  String relationshipAgentLastRunFailed(String time) {
    return 'La última ejecución falló · $time';
  }

  @override
  String relationshipAgentNoBriefingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Aún no hay briefing. „Actualizar ahora“ escribe uno a partir de tus $count check-ins; nunca ve el teléfono ni el correo.',
      one: 'Aún no hay briefing. „Actualizar ahora“ escribe uno a partir de tu check-in; nunca ve el teléfono ni el correo.',
      zero: 'Aún no hay briefing. „Actualizar ahora“ escribe uno en cuanto registres un check-in; nunca ve el teléfono ni el correo.',
    );
    return '$_temp0';
  }

  @override
  String relationshipAgentNotEnrolledBody(String name) {
    return 'Activa los recordatorios de $name para tener un chat, un aviso cuando pase tiempo sin contacto y un briefing.';
  }

  @override
  String get relationshipAgentPausedBody =>
      'Los briefings se pausan mientras esta persona esté inactiva o archivada.';

  @override
  String relationshipAgentSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
    );
    return 'Fuentes: $_temp0 · los canales de contacto nunca se envían';
  }

  @override
  String get relationshipAgentTryAgain => 'Reintentar';

  @override
  String get relationshipAgentWatching => 'Agente atento';

  @override
  String relationshipAgentWatchingNextLook(String day) {
    return 'Agente atento · próxima revisión $day';
  }

  @override
  String get relationshipAgentWriting => 'Escribiendo el briefing…';

  @override
  String relationshipBannerSemanticLabel(String personName) {
    return 'Banner de relación para $personName';
  }

  @override
  String get relationshipBirthdayAdd => 'Añadir cumpleaños';

  @override
  String get relationshipBirthdayLabel => 'Cumpleaños';

  @override
  String get relationshipBriefingRequestFailed =>
      'No se pudo solicitar el informe.';

  @override
  String get relationshipBriefingTitle => 'Informe';

  @override
  String relationshipBringUpBefore(String day) {
    return 'Comentar antes del $day';
  }

  @override
  String relationshipCadenceEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Cada $days días',
      one: 'Cada día',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCadenceFortnightly => 'Cada dos semanas';

  @override
  String get relationshipCadenceMonthly => 'Mensual';

  @override
  String get relationshipCadenceOnTrack => 'al día';

  @override
  String get relationshipCadencePromptLabel => '¿Con qué frecuencia?';

  @override
  String get relationshipCadenceQuarterly => 'Trimestral';

  @override
  String get relationshipCadenceWeekly => 'Semanal';

  @override
  String relationshipCallConfirmTitle(String name) {
    return '¿Llamar a $name?';
  }

  @override
  String get relationshipCaptureCheckIn => 'Registrar como check-in';

  @override
  String relationshipCaptureDue(String day) {
    return 'Vence el $day';
  }

  @override
  String relationshipCaptureFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count elementos',
      one: 'Añadir 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCaptureFileFailed =>
      'Algunos elementos no se pudieron añadir. Siguen aquí.';

  @override
  String get relationshipCaptureHeard => 'Esto es lo que oí';

  @override
  String get relationshipCaptureKeepVoiceNote => 'Guardar como nota de voz';

  @override
  String get relationshipCaptureKeptNoSorter =>
      'Guardada como nota de voz, con sus palabras. Ningún modelo puede ordenarla.';

  @override
  String get relationshipCaptureKeptNothingToFile =>
      'Guardada como nota de voz: no hay nada que añadir por separado.';

  @override
  String get relationshipCaptureKeptNoTranscriber =>
      'Guardada como nota de voz. Aún no hay nada que pueda transcribirla.';

  @override
  String get relationshipCaptureKeptNoWords =>
      'Guardada como nota de voz. No llegó ninguna palabra.';

  @override
  String get relationshipCaptureKeptSortFailed =>
      'Guardada como nota de voz, con sus palabras. No se pudo ordenar: prueba más tarde con Ordenar en su fila.';

  @override
  String get relationshipCaptureListening => 'Escuchando…';

  @override
  String get relationshipCaptureMeeting => 'Planear un encuentro';

  @override
  String get relationshipCaptureNoDue => 'Sin fecha de vencimiento';

  @override
  String get relationshipCaptureNote => 'Guardar como nota';

  @override
  String relationshipCaptureNotPlaced(String name) {
    return 'La grabación está guardada en tu diario, pero no se pudo poner en la línea de tiempo de $name.';
  }

  @override
  String get relationshipCaptureSorting => 'Ordenando lo que dijiste…';

  @override
  String get relationshipCaptureTask => 'Añadir una tarea';

  @override
  String relationshipCaptureTitle(String name) {
    return 'Habla sobre $name';
  }

  @override
  String relationshipCaptureUnsortedTitle(String name) {
    return '¿Ordenar lo que dijiste sobre $name?';
  }

  @override
  String get relationshipChatAgentName => 'Agente de resúmenes';

  @override
  String get relationshipChatAgentSubtitle =>
      'Conoce tus contactos, no los canales';

  @override
  String relationshipChatAgentTitle(String name) {
    return '$name · agente de resúmenes';
  }

  @override
  String relationshipChatEmpty(String name) {
    return 'Empieza una conversación con el agente de resúmenes sobre $name.';
  }

  @override
  String relationshipChatPlaceholder(String name) {
    return 'Habla con el agente sobre $name…';
  }

  @override
  String get relationshipChatTooltip => 'Chatear sobre esta persona';

  @override
  String get relationshipChatUnavailable =>
      'Aún no hay agente: activa primero los recordatorios de esta persona.';

  @override
  String get relationshipCheckInAddComment => 'Añadir comentario';

  @override
  String get relationshipCheckInAddPhoto => 'Foto';

  @override
  String relationshipCheckInCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comentarios',
      one: '1 comentario',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInEmpty =>
      'Aún no hay nada. Añade un comentario, una grabación o una foto.';

  @override
  String get relationshipCheckInGone => 'Este check-in ya no existe.';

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
      other: '$count grabaciones',
      one: '1 grabación',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInReminderBody =>
      'Un buen momento para retomar el contacto.';

  @override
  String relationshipCheckInReminderTitle(String name) {
    return '¿Hablas con $name?';
  }

  @override
  String get relationshipCheckInsLabel => 'Registros';

  @override
  String relationshipCheckInTitle(String name) {
    return 'Contacto con $name';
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
  String get relationshipContactLinked => 'Datos de contacto copiados';

  @override
  String get relationshipContactLinkFailed =>
      'No se pudieron guardar los datos de contacto';

  @override
  String get relationshipContactMissing =>
      'Ese contacto no está en este dispositivo';

  @override
  String get relationshipContactNoChanges => 'Nada nuevo que copiar';

  @override
  String relationshipCreateTask(String name) {
    return 'Añadir una tarea para $name';
  }

  @override
  String get relationshipCreateTitle => 'Añadir persona';

  @override
  String relationshipDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días de retraso',
      one: '1 día de retraso',
    );
    return '$_temp0';
  }

  @override
  String get relationshipDeleteConfirmMessage =>
      'También se eliminarán todos sus registros. Esta acción no se puede deshacer.';

  @override
  String relationshipDeleteConfirmTitle(String name) {
    return '¿Eliminar a $name?';
  }

  @override
  String get relationshipDeleteMenuItem => 'Eliminar persona';

  @override
  String get relationshipDiscardChangesMessage =>
      '¿Descartar los cambios? No se ha guardado nada de lo que escribiste.';

  @override
  String relationshipDueDay(String day) {
    return 'Tope $day';
  }

  @override
  String get relationshipDueToday => 'Pendiente hoy';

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
  String get relationshipEditTitle => 'Editar persona';

  @override
  String get relationshipErrorCreateFailed =>
      'No se pudo guardar la persona. Inténtalo de nuevo.';

  @override
  String get relationshipErrorDeleteFailed =>
      'No se pudo eliminar la persona. Inténtalo de nuevo.';

  @override
  String get relationshipErrorLinkTaskFailed =>
      'No se pudo vincular la tarea. Inténtalo de nuevo.';

  @override
  String get relationshipErrorUpdateFailed =>
      'No se pudieron guardar los cambios. Inténtalo de nuevo.';

  @override
  String get relationshipFormCategoryProfileHint =>
      'Salvo que elijas tú una configuración de IA para su agente, este prepara los resúmenes con el perfil de IA que indica esta categoría, o con tu perfil predeterminado si no indica ninguno.';

  @override
  String get relationshipFormImportantBody =>
      'Activa un resumen, avisos y un chat. Las notas de los contactos van al agente; los canales nunca.';

  @override
  String relationshipFormImportantBodyNamed(String name) {
    return 'Activa un resumen, avisos y un chat para $name. Las notas de los contactos van al agente; los canales nunca.';
  }

  @override
  String get relationshipFormReachTitle => 'Cómo contactarles';

  @override
  String get relationshipFormWhoTitle => 'Quién';

  @override
  String get relationshipHealthNeedsAttention => 'Necesita atención';

  @override
  String get relationshipHealthSteady => 'Estable';

  @override
  String get relationshipHealthStrained => 'Tensa';

  @override
  String get relationshipHealthThriving => 'Floreciente';

  @override
  String get relationshipImportAction => 'Importar desde contactos';

  @override
  String relationshipImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas añadidas',
      one: '1 persona añadida',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportConfirmButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count personas',
      one: 'Añadir 1 persona',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportEmpty => 'No hay contactos en este dispositivo';

  @override
  String get relationshipImportFailed => 'No se pudo añadir a nadie';

  @override
  String get relationshipImportGrantButton => 'Permitir acceso';

  @override
  String get relationshipImportImportantBody =>
      'Resúmenes, avisos y un chat. Sin esto, nada se ejecuta solo.';

  @override
  String get relationshipImportNoMatches =>
      'Ningún contacto coincide con tu búsqueda';

  @override
  String get relationshipImportOpenSettings => 'Abrir ajustes';

  @override
  String get relationshipImportPermissionBody =>
      'Lotti lee tus contactos solo mientras este selector está abierto y copia solo las personas que elijas.';

  @override
  String get relationshipImportRetry => 'Reintentar';

  @override
  String relationshipImportReviewButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Revisar $count',
      one: 'Revisar 1',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportReviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count personas seleccionadas · los datos de contacto se quedan en este dispositivo',
      one: '1 persona seleccionada · los datos de contacto se quedan en este dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportReviewTitle => 'Antes de añadirlas';

  @override
  String get relationshipImportSearchHint => 'Buscar contactos';

  @override
  String get relationshipImportSelectHint =>
      'Marca a las personas que quieres añadir. En el siguiente paso eliges de quién quieres recordatorios.';

  @override
  String get relationshipImportSettingsBody =>
      'El acceso a los contactos está desactivado. Actívalo en los ajustes del sistema para importar personas.';

  @override
  String get relationshipImportTitle => 'Añadir personas';

  @override
  String get relationshipImportUnsupported =>
      'La importación de contactos está disponible en teléfonos y tabletas. Añade aquí los datos a mano.';

  @override
  String get relationshipJustAdded => 'Añadido ahora';

  @override
  String get relationshipKnownTermsBody =>
      'Personas, mascotas y lugares que mencionas con ellos, separados por punto y coma. Los check-ins dictados los escriben así.';

  @override
  String get relationshipKnownTermsHint => 'Sam; Luna; Lisboa';

  @override
  String get relationshipKnownTermsLabel => 'Nombres que aparecen';

  @override
  String relationshipLastSpoke(String time) {
    return 'última charla $time';
  }

  @override
  String get relationshipLinkContact => 'Vincular contacto';

  @override
  String get relationshipLinkedTasksLabel => 'Tareas';

  @override
  String get relationshipLogCheckIn => 'Registrar contacto';

  @override
  String relationshipMeetingDefaultTitle(String name) {
    return 'Quedar con $name';
  }

  @override
  String get relationshipMeetingSave => 'Planear encuentro';

  @override
  String get relationshipMeetingSaveFailed =>
      'No se pudo planear el encuentro.';

  @override
  String get relationshipMeetingStartsLabel => 'Empieza';

  @override
  String relationshipMeetingStartsSemantics(String time) {
    return 'Empieza: $time. Cambiar';
  }

  @override
  String get relationshipMeetingTitleLabel => 'Título';

  @override
  String get relationshipMoreActions => 'Más acciones';

  @override
  String get relationshipNameLabel => 'Nombre';

  @override
  String get relationshipNameRequired => 'El nombre es obligatorio';

  @override
  String relationshipNextDueOn(String day) {
    return 'Próximo plazo $day';
  }

  @override
  String get relationshipNextMeetingLabel => 'Próxima reunión';

  @override
  String relationshipNextTimeFromEarlier(String day) {
    return 'De tu check-in del $day';
  }

  @override
  String get relationshipNicknameLabel => 'Apodo';

  @override
  String get relationshipNoteHint =>
      'Dónde os conocisteis, qué le encanta, una idea de regalo…';

  @override
  String get relationshipNotEnrolled => 'Sin recordatorios';

  @override
  String get relationshipNotePin => 'Fijar en Sobre';

  @override
  String get relationshipNoteSaveFailed => 'No se pudo guardar la nota.';

  @override
  String relationshipNoteSheetTitle(String name) {
    return 'Nota sobre $name';
  }

  @override
  String get relationshipNotFound => 'Esta persona ya no está en tu lista.';

  @override
  String get relationshipPageLoadFailed =>
      'La página de esta persona no se cargó.';

  @override
  String get relationshipPayAttentionTo => 'Prestar atención a';

  @override
  String get relationshipPhotoAddBanner => 'Añadir banner';

  @override
  String get relationshipPhotoAdjustCrop => 'Ajustar el recorte';

  @override
  String get relationshipPhotoBanner => 'Banner';

  @override
  String get relationshipPhotoCardTitle => 'Foto';

  @override
  String get relationshipPhotoChange => 'Cambiar';

  @override
  String get relationshipPhotoChoose => 'Elegir de la biblioteca';

  @override
  String get relationshipPhotoDragToReposition => 'Arrastra para recolocar';

  @override
  String get relationshipPhotoFace => 'Cara';

  @override
  String get relationshipPhotoPaste => 'Pegar';

  @override
  String get relationshipPhotoPrivacy =>
      'Solo en tus dispositivos · el agente nunca la ve';

  @override
  String get relationshipPhotoRemove => 'Quitar la foto';

  @override
  String get relationshipPhotoRemoveAction => 'Quitar';

  @override
  String get relationshipPhotoSaveFailed => 'No se pudo guardar la foto';

  @override
  String get relationshipPhotoSectionIntro =>
      'Solo en tus dispositivos · el agente nunca la ve · los cambios se guardan al momento';

  @override
  String relationshipPhotoSheetTitle(String name) {
    return 'Foto de $name';
  }

  @override
  String get relationshipPickerSearchHint => 'Buscar personas';

  @override
  String relationshipPlanMeeting(String name) {
    return 'Planear un encuentro con $name';
  }

  @override
  String relationshipPostCallAskCall(String name) {
    return '¿Hablaste con $name?';
  }

  @override
  String relationshipPostCallAskMessage(String name) {
    return '¿Le escribiste a $name?';
  }

  @override
  String get relationshipPostCallDismiss => 'Ahora no';

  @override
  String relationshipPostCallMeta(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'unos $minutes min',
      one: 'alrededor de 1 min',
      zero: 'menos de un minuto',
    );
    return 'empezó a las $time · $_temp0';
  }

  @override
  String get relationshipPostCallYes => 'Sí, anotarlo';

  @override
  String relationshipProposalAdded(String title) {
    return 'Añadida → $title';
  }

  @override
  String relationshipProposalEvidence(String date) {
    return 'Del contacto del $date';
  }

  @override
  String get relationshipProposalUndoFailed =>
      'No se pudo deshacer. Puede que la tarea haya cambiado.';

  @override
  String get relationshipReachPrivacy =>
      'Se queda en este dispositivo · nunca se comparte con la IA';

  @override
  String get relationshipRelinkContact => 'Vincular otro contacto';

  @override
  String get relationshipReminderPausedBody =>
      'Volverá entonces, salvo que registres un contacto antes.';

  @override
  String relationshipReminderPausedTitle(String time) {
    return 'Recordatorio en pausa hasta $time';
  }

  @override
  String get relationshipReminderSnoozeLonger => 'Posponer más';

  @override
  String get relationshipRemindersOfferTitle => 'Recordatorios y resúmenes';

  @override
  String relationshipRemindersPillSemantics(String cadence) {
    return 'Recordatorios: $cadence. Toca para cambiar.';
  }

  @override
  String get relationshipRemindersSheetTitle => 'Recordatorios';

  @override
  String get relationshipRemindersSwitchLabel =>
      'Recuérdame mantener el contacto';

  @override
  String get relationshipsEmptyHint =>
      'Apunta una línea después de hablar. Lotti te muestra con quién llevas tiempo sin hablar y, si quieres, te lo recuerda.';

  @override
  String get relationshipsEmptyState =>
      'Añade a las personas de las que quieres estar cerca.';

  @override
  String get relationshipsGroupDue => 'Pendientes';

  @override
  String get relationshipsLoadFailed => 'Tus personas no se cargaron.';

  @override
  String get relationshipSortThis => 'Ordenar';

  @override
  String get relationshipsPageTitle => 'Personas';

  @override
  String relationshipsSearchNoMatch(String query) {
    return 'Nadie coincide con «$query»';
  }

  @override
  String get relationshipsSelectPersonHint =>
      'Elige a alguien para ver su página.';

  @override
  String get relationshipsSummaryDueNow => 'Pendientes ahora';

  @override
  String relationshipsSummaryEnrolled(int count) {
    return '/ $count con recordatorios';
  }

  @override
  String relationshipsSummaryNextDue(String name, String day) {
    return 'Siguiente: $name · $day';
  }

  @override
  String get relationshipsSummaryNextDueCaption => 'Siguiente';

  @override
  String get relationshipsSummaryNoneDue => 'Nadie pendiente';

  @override
  String relationshipsSummaryNotEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas sin recordatorios',
      one: '1 persona sin recordatorios',
    );
    return '$_temp0';
  }

  @override
  String get relationshipStatusActive => 'Activa';

  @override
  String get relationshipStatusArchived => 'Archivada';

  @override
  String get relationshipStatusDormant => 'En reposo';

  @override
  String get relationshipStatusFieldLabel => 'Estado';

  @override
  String relationshipStatusLineAdded(String cadence) {
    return 'Recién añadido · $cadence';
  }

  @override
  String relationshipStatusLineAddedFirstDue(String cadence, String day) {
    return 'Recién añadido · $cadence · vence por primera vez el $day';
  }

  @override
  String get relationshipStatusLineAddedNoCadence => 'Recién añadido';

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
    return 'Aún no hay nada. Graba lo que quieras recordar después de hablar con $name, o añade una nota, una tarea o fotos.';
  }

  @override
  String get relationshipTimelineFilterAll => 'Todo';

  @override
  String get relationshipTimelineFilterEmpty =>
      'Todavía no hay nada con este filtro.';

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
  String get relationshipTimelineShowAll => 'Mostrar todo';

  @override
  String get relationshipTimelineTask => 'Tarea';

  @override
  String relationshipTimelineTaskDoneAt(String time) {
    return 'Hecha $time';
  }

  @override
  String relationshipTimelineTaskOverdue(String day) {
    return 'Atrasada desde $day';
  }

  @override
  String get relationshipTimelineThisWeek => 'Esta semana';

  @override
  String get relationshipTimelineTitle => 'Línea de tiempo';

  @override
  String get relationshipTimelineToday => 'Hoy';

  @override
  String get relationshipTimelineUpcoming => 'Próximamente';

  @override
  String get relationshipTimelineVoiceNote => 'Nota de voz';

  @override
  String get relationshipTimestampToday => 'Hoy';

  @override
  String get relationshipTimestampYesterday => 'Ayer';

  @override
  String get relationshipTryAgain => 'Inténtalo de nuevo';

  @override
  String get relationshipTurnOnReminders => 'Activar recordatorios';

  @override
  String get relationshipTurnRemindersOff => 'Desactivar recordatorios';

  @override
  String get relationshipUpdateFromContact => 'Actualizar desde el contacto';

  @override
  String get reportTodoAddFailed =>
      'No se pudo añadir a la lista de verificación';

  @override
  String get reportTodoAddToChecklist => 'Añadir a la lista de verificación';

  @override
  String get reportTodoOnChecklist => 'Ya está en la lista de verificación';

  @override
  String get researchPromptGenerationCardTitle => 'Prompt de investigación';

  @override
  String get saveButton => 'Guardar';

  @override
  String get saveButtonLabel => 'Guardar';

  @override
  String get saveFailedRetry => 'Eso no se guardó; inténtalo de nuevo.';

  @override
  String get saveLabel => 'Guardar';

  @override
  String get saveShortcutTooltip => 'Guardar — Ctrl+S (⌘S en Mac)';

  @override
  String get saveSuccessful => 'Guardado correctamente';

  @override
  String get searchHint => 'Buscar...';

  @override
  String get searchRelatedByMeaningSection => 'Relacionados por significado';

  @override
  String get searchTasksHint => 'Buscar tareas…';

  @override
  String get selectButton => 'Seleccionar';

  @override
  String get selectColor => 'Elegir un color';

  @override
  String get selectLanguage => 'Seleccionar idioma';

  @override
  String get sessionRatingCardLabel => 'Calificación de sesión';

  @override
  String get sessionRatingChallengeJustRight => 'Justo';

  @override
  String get sessionRatingChallengeTooEasy => 'Demasiado fácil';

  @override
  String get sessionRatingChallengeTooHard => 'Demasiado difícil';

  @override
  String get sessionRatingDifficultyLabel => 'Este trabajo se sintió...';

  @override
  String get sessionRatingEditButton => 'Editar calificación';

  @override
  String get sessionRatingEnergyQuestion => '¿Qué tan energizado te sentiste?';

  @override
  String get sessionRatingFocusQuestion => '¿Qué tan concentrado estuviste?';

  @override
  String get sessionRatingNoteHint => 'Nota rápida (opcional)';

  @override
  String get sessionRatingProductivityQuestion =>
      '¿Qué tan productiva fue esta sesión?';

  @override
  String get sessionRatingRateAction => 'Calificar sesión';

  @override
  String get sessionRatingSaveButton => 'Guardar';

  @override
  String get sessionRatingSaveError =>
      'No se pudo guardar la calificación. Inténtalo de nuevo.';

  @override
  String get sessionRatingSkipButton => 'Omitir';

  @override
  String get sessionRatingTitle => 'Calificar esta sesión';

  @override
  String get sessionRatingViewAction => 'Ver calificación';

  @override
  String get settingsAboutAppInformation => 'Información de la aplicación';

  @override
  String get settingsAboutAppTagline => 'Tu diario personal';

  @override
  String get settingsAboutBuildType => 'Tipo de compilación';

  @override
  String get settingsAboutDailyOsPersonalizationTitle =>
      'Personalización de Daily OS';

  @override
  String get settingsAboutDailyOsUserNameHelper =>
      'Se usa para el saludo de Daily OS y se sincroniza con tus dispositivos.';

  @override
  String get settingsAboutDailyOsUserNameLabel => 'Tu nombre';

  @override
  String get settingsAboutJournalEntries => 'Entradas del diario';

  @override
  String get settingsAboutPlatform => 'Plataforma';

  @override
  String get settingsAboutTitle => 'Acerca de Lotti';

  @override
  String get settingsAboutVersion => 'Versión';

  @override
  String get settingsAboutYourData => 'Tus datos';

  @override
  String get settingsAdvancedAboutSubtitle =>
      'Aprende más sobre la aplicación Lotti';

  @override
  String get settingsAdvancedHealthImportSubtitle =>
      'Importar datos relacionados con la salud desde fuentes externas';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Realizar tareas de mantenimiento para optimizar el rendimiento de la aplicación';

  @override
  String get settingsAdvancedManualLanguageSubtitle =>
      'Elige el idioma en el que se abrirá el manual de Lotti';

  @override
  String get settingsAdvancedOutboxSubtitle =>
      'Ver y gestionar elementos esperando ser sincronizados';

  @override
  String get settingsAdvancedSubtitle =>
      'Configuración avanzada y mantenimiento';

  @override
  String get settingsAdvancedTitle => 'Configuración avanzada';

  @override
  String get settingsAgentsInstancesSubtitle => 'Agentes en ejecución';

  @override
  String get settingsAgentsPendingWakesSubtitle =>
      'Activaciones programadas de agentes';

  @override
  String get settingsAgentsSoulsSubtitle =>
      'Personalidades duraderas de agentes';

  @override
  String get settingsAgentsTemplatesSubtitle =>
      'Plantillas de agentes compartidas';

  @override
  String get settingsAiModelsSubtitle =>
      'Filas de modelos y capacidades por proveedor';

  @override
  String get settingsAiModelsTitle => 'Modelos';

  @override
  String get settingsAiProfilesSubtitle => 'Proveedores y modelos';

  @override
  String get settingsAiProfilesTitle => 'Perfiles de inferencia';

  @override
  String get settingsAiProvidersSubtitle =>
      'Proveedores de IA conectados y claves';

  @override
  String get settingsAiProvidersTitle => 'Proveedores';

  @override
  String get settingsAiSkillsSubtitle => 'Cómo escribe documentos el agente';

  @override
  String get settingsAiSubtitle =>
      'Configurar proveedores de IA, modelos y prompts';

  @override
  String get settingsAiTitle => 'Ajustes de IA';

  @override
  String get settingsAiUsageSubtitle =>
      'Coste, energía y CO₂e de tus llamadas de IA';

  @override
  String get settingsAiUsageTitle => 'Uso e impacto';

  @override
  String get settingsBeamPageEditModelTitle => 'Editar modelo';

  @override
  String get settingsBeamPageEditProfileTitle => 'Editar perfil';

  @override
  String get settingsCategoriesCreateTitle => 'Crear categoría';

  @override
  String get settingsCategoriesDetailsLabel => 'Editar categoría';

  @override
  String get settingsCategoriesEmptyState => 'Aún no hay categorías';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Crea una categoría para organizar tus entradas';

  @override
  String get settingsCategoriesErrorLoading => 'Error al cargar categorías';

  @override
  String get settingsCategoriesNameLabel => 'Nombre de la categoría';

  @override
  String settingsCategoriesNoMatchQuery(String query) {
    return 'Ninguna categoría coincide con \"$query\"';
  }

  @override
  String get settingsCategoriesSearchHint => 'Buscar categorías…';

  @override
  String get settingsCategoriesSubtitle => 'Categorías con configuración de IA';

  @override
  String settingsCategoriesTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '$count tarea',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTitle => 'Categorías';

  @override
  String get settingsCelebrationsChecklistDescription =>
      'Un toque y chispas cuando marcas un elemento';

  @override
  String get settingsCelebrationsChecklistTitle => 'Elementos de lista';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Personalizar';

  @override
  String get settingsCelebrationsCustomizeTooltip => 'Personalizar este estilo';

  @override
  String get settingsCelebrationsEnabledDescription =>
      'Interruptor principal de los efectos de finalización. Al apagarlo se ocultan todas las animaciones; la vibración tiene su propio interruptor.';

  @override
  String get settingsCelebrationsEnabledTitle => 'Animaciones de finalización';

  @override
  String get settingsCelebrationsGroupLook => 'Aspecto';

  @override
  String get settingsCelebrationsGroupMotion => 'Movimiento';

  @override
  String get settingsCelebrationsGroupShape => 'Forma';

  @override
  String get settingsCelebrationsHabitsDescription =>
      'Brillo y chispas cuando completas un hábito';

  @override
  String get settingsCelebrationsHabitsTitle => 'Hábitos';

  @override
  String get settingsCelebrationsHapticsDescription =>
      'Una breve vibración cuando terminas algo, independiente de la animación.';

  @override
  String get settingsCelebrationsHapticsTitle => 'Vibración al completar';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Hueco central';

  @override
  String get settingsCelebrationsKnobCount => 'Partículas';

  @override
  String get settingsCelebrationsKnobDescClearCenter =>
      'Espacio libre en el centro';

  @override
  String get settingsCelebrationsKnobDescCount => 'Cuántas partículas salen';

  @override
  String get settingsCelebrationsKnobDescFallout =>
      'Qué tanto caen las chispas';

  @override
  String get settingsCelebrationsKnobDescFanSpread => 'Ancho del abanico';

  @override
  String get settingsCelebrationsKnobDescGlow => 'Intensidad del brillo';

  @override
  String get settingsCelebrationsKnobDescGravity => 'Qué tan rápido caen';

  @override
  String get settingsCelebrationsKnobDescHalo => 'Intensidad del halo';

  @override
  String get settingsCelebrationsKnobDescInnerRing =>
      'Tamaño del anillo interior';

  @override
  String get settingsCelebrationsKnobDescLaunch =>
      'Retraso antes del estallido';

  @override
  String get settingsCelebrationsKnobDescPop => 'Cuándo estallan';

  @override
  String get settingsCelebrationsKnobDescReach => 'Qué tan lejos llegan';

  @override
  String get settingsCelebrationsKnobDescRise => 'Qué tan alto suben';

  @override
  String get settingsCelebrationsKnobDescSize =>
      'Qué tan grande es cada partícula';

  @override
  String get settingsCelebrationsKnobDescSpeedSpread =>
      'Variación en la velocidad';

  @override
  String get settingsCelebrationsKnobDescSpin => 'Qué tan rápido giran';

  @override
  String get settingsCelebrationsKnobDescSpread => 'Ancho del rociado';

  @override
  String get settingsCelebrationsKnobDescSway => 'Cuánto se balancean';

  @override
  String get settingsCelebrationsKnobDescSwell => 'Cuánto crecen';

  @override
  String get settingsCelebrationsKnobDescTrail => 'Longitud de la estela';

  @override
  String get settingsCelebrationsKnobDescTwinkle => 'Cuánto parpadean';

  @override
  String get settingsCelebrationsKnobDescUpward => 'Con qué fuerza suben';

  @override
  String get settingsCelebrationsKnobDescWobble => 'Cuánto se tambalean';

  @override
  String get settingsCelebrationsKnobFallout => 'Caída';

  @override
  String get settingsCelebrationsKnobFanSpread => 'Apertura del abanico';

  @override
  String get settingsCelebrationsKnobGlow => 'Brillo';

  @override
  String get settingsCelebrationsKnobGravity => 'Gravedad';

  @override
  String get settingsCelebrationsKnobHalo => 'Halo';

  @override
  String get settingsCelebrationsKnobInnerRing => 'Anillo interior';

  @override
  String get settingsCelebrationsKnobLaunch => 'Tiempo de lanzamiento';

  @override
  String get settingsCelebrationsKnobPop => 'Punto de estallido';

  @override
  String get settingsCelebrationsKnobReach => 'Alcance';

  @override
  String get settingsCelebrationsKnobRise => 'Altura de subida';

  @override
  String get settingsCelebrationsKnobSize => 'Tamaño';

  @override
  String get settingsCelebrationsKnobSpeedSpread => 'Variación de velocidad';

  @override
  String get settingsCelebrationsKnobSpin => 'Giro';

  @override
  String get settingsCelebrationsKnobSpread => 'Ángulo de dispersión';

  @override
  String get settingsCelebrationsKnobSway => 'Balanceo';

  @override
  String get settingsCelebrationsKnobSwell => 'Hinchazón';

  @override
  String get settingsCelebrationsKnobTrail => 'Longitud de estela';

  @override
  String get settingsCelebrationsKnobTwinkle => 'Destello';

  @override
  String get settingsCelebrationsKnobUpward => 'Subida';

  @override
  String get settingsCelebrationsKnobWobble => 'Oscilación';

  @override
  String get settingsCelebrationsPlaygroundHint =>
      'Toca la fila resaltada para previsualizar';

  @override
  String get settingsCelebrationsPlaygroundLiveNote =>
      'Los cambios se guardan y aplican en todas partes al instante';

  @override
  String get settingsCelebrationsPreviewChecklistItem => 'Márcame';

  @override
  String get settingsCelebrationsPreviewDescription =>
      'Toca un control para reproducir tu estilo.';

  @override
  String get settingsCelebrationsPreviewDone => 'Hecho';

  @override
  String get settingsCelebrationsPreviewHabit => 'Hábito';

  @override
  String get settingsCelebrationsPreviewSample1 => 'Paseo matutino';

  @override
  String get settingsCelebrationsPreviewSample2 => 'Terminar el informe';

  @override
  String get settingsCelebrationsPreviewSample3 => 'Regar las plantas';

  @override
  String get settingsCelebrationsPreviewTitle => 'Pruébalo';

  @override
  String get settingsCelebrationsReplay => 'Repetir';

  @override
  String get settingsCelebrationsResetToast =>
      'Estilo restablecido a predeterminado';

  @override
  String get settingsCelebrationsResetToDefault => 'Restablecer valores';

  @override
  String get settingsCelebrationsResetUndo => 'Deshacer';

  @override
  String get settingsCelebrationsSectionDescription =>
      'Una pequeña celebración cuando terminas algo. Si desactivas una, la finalización y su vibración se mantienen; solo se omite la animación.';

  @override
  String get settingsCelebrationsSectionTitle => 'Celebraciones al completar';

  @override
  String get settingsCelebrationsStyleDescription =>
      'Toca una tarjeta para previsualizar un estilo y elegirlo.';

  @override
  String get settingsCelebrationsStyleTitle => 'Estilo';

  @override
  String get settingsCelebrationsSubtitle => 'Celebraciones al completar';

  @override
  String get settingsCelebrationsTasksDescription =>
      'Brillo y chispas cuando pasas una tarea a Hecho';

  @override
  String get settingsCelebrationsTasksTitle => 'Tareas';

  @override
  String get settingsCelebrationsTitle => 'Animaciones';

  @override
  String get settingsCelebrationsVariantBubbles => 'Burbujas';

  @override
  String get settingsCelebrationsVariantCombine => 'Combinar dos';

  @override
  String get settingsCelebrationsVariantCombineDescription =>
      'Dos estilos aleatorios superpuestos cada vez';

  @override
  String get settingsCelebrationsVariantConfetti => 'Confeti';

  @override
  String get settingsCelebrationsVariantEmbers => 'Brasas';

  @override
  String get settingsCelebrationsVariantFireworks => 'Fuegos artificiales';

  @override
  String get settingsCelebrationsVariantRandom => 'Aleatorio';

  @override
  String get settingsCelebrationsVariantRandomDescription =>
      'Un estilo distinto cada vez';

  @override
  String get settingsCelebrationsVariantSparks => 'Chispas';

  @override
  String get settingsCompanionSubtitle => 'Aspecto, voz y personalidad';

  @override
  String get settingsCompanionTitle => 'Acompañante';

  @override
  String get settingsConflictsTitle => 'Conflictos de sincronización';

  @override
  String get settingsDashboardDetailsLabel => 'Editar panel';

  @override
  String get settingsDashboardSaveLabel => 'Guardar';

  @override
  String get settingsDashboardsCreateTitle => 'Crear panel';

  @override
  String get settingsDashboardsEmptyState => 'Aún no hay paneles';

  @override
  String get settingsDashboardsEmptyStateHint =>
      'Toca el botón + para crear tu primer panel.';

  @override
  String get settingsDashboardsErrorLoading => 'Error al cargar paneles';

  @override
  String settingsDashboardsNoMatchQuery(String query) {
    return 'Ningún panel coincide con \"$query\"';
  }

  @override
  String get settingsDashboardsSearchHint => 'Buscar paneles…';

  @override
  String get settingsDashboardsSubtitle => 'Personaliza tus vistas del panel';

  @override
  String get settingsDashboardsTitle => 'Paneles';

  @override
  String settingsDefinitionCreatedAt(String timestamp) {
    return 'Fecha de creación: $timestamp';
  }

  @override
  String get settingsDefinitionsSubtitle =>
      'Hábitos, categorías, etiquetas, paneles y valores medibles';

  @override
  String get settingsDefinitionsTitle => 'Definiciones';

  @override
  String settingsDefinitionUpdatedAt(String timestamp) {
    return 'Última modificación: $timestamp';
  }

  @override
  String get settingsFlagsEmptySearch =>
      'Ningún indicador coincide con tu búsqueda';

  @override
  String get settingsFlagsEmptySearchSectionsHint =>
      '¿Buscas Hábitos, Proyectos o Daily OS? Están en Configuración → Secciones.';

  @override
  String get settingsFlagsGroupAdvanced => 'AVANZADO Y EXPERIMENTAL';

  @override
  String get settingsFlagsGroupPreferences => 'PREFERENCIAS';

  @override
  String get settingsFlagsSearchHint => 'Buscar indicadores';

  @override
  String get settingsFlagsSubtitle => 'Configurar indicadores y opciones';

  @override
  String get settingsFlagsTitle => 'Configuración de indicadores';

  @override
  String get settingsGitHubSubtitle =>
      'Tu token para vincular pull requests a tareas';

  @override
  String get settingsGitHubTitle => 'GitHub';

  @override
  String get settingsHabitsCreateTitle => 'Crear hábito';

  @override
  String get settingsHabitsDeleteTooltip => 'Eliminar hábito';

  @override
  String get settingsHabitsDescriptionLabel => 'Descripción (opcional)';

  @override
  String get settingsHabitsEmptyState => 'Aún no hay hábitos';

  @override
  String get settingsHabitsEmptyStateHint =>
      'Toca el botón + para crear tu primer hábito.';

  @override
  String get settingsHabitsErrorLoading => 'Error al cargar hábitos';

  @override
  String get settingsHabitsNameLabel => 'Nombre del hábito';

  @override
  String settingsHabitsNoMatchQuery(String query) {
    return 'Ningún hábito coincide con \"$query\"';
  }

  @override
  String get settingsHabitsPrivateLabel => 'Privado:';

  @override
  String get settingsHabitsSaveLabel => 'Guardar';

  @override
  String get settingsHabitsSearchHint => 'Buscar hábitos…';

  @override
  String get settingsHabitsSubtitle => 'Gestionar tus hábitos y rutinas';

  @override
  String get settingsHabitsTitle => 'Hábitos';

  @override
  String get settingsHealthImportAccessHint =>
      'No se pudieron leer algunos datos. Si desactivaste el acceso de Lotti en los ajustes de privacidad de salud de tu dispositivo, Lotti no puede volver a pedirlo: actívalo ahí.';

  @override
  String get settingsHealthImportActivity => 'Actividad';

  @override
  String get settingsHealthImportActivityDescription =>
      'Pasos, pisos subidos y distancia caminada';

  @override
  String get settingsHealthImportAll => 'Importar todo';

  @override
  String get settingsHealthImportBloodPressure => 'Presión arterial';

  @override
  String get settingsHealthImportBloodPressureDescription =>
      'Valores sistólicos y diastólicos';

  @override
  String get settingsHealthImportBodyMeasurement => 'Medidas corporales';

  @override
  String get settingsHealthImportBodyMeasurementDescription =>
      'Peso, grasa corporal, IMC y altura';

  @override
  String get settingsHealthImportDataSectionTitle => 'Datos a importar';

  @override
  String get settingsHealthImportFromDate => 'Inicio';

  @override
  String get settingsHealthImportHeartRate => 'Frecuencia cardiaca';

  @override
  String get settingsHealthImportHeartRateDescription =>
      'En reposo, caminando y variabilidad';

  @override
  String get settingsHealthImportOpenSettings => 'Abrir ajustes';

  @override
  String settingsHealthImportQuickRange(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Últimos $days días',
      one: 'Último día',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportRangeSectionTitle => 'Periodo';

  @override
  String get settingsHealthImportSleep => 'Sueño';

  @override
  String get settingsHealthImportSleepDescription =>
      'Tiempo en la cama y fases del sueño';

  @override
  String get settingsHealthImportStatusFailed =>
      'Error al importar: revisa los registros';

  @override
  String settingsHealthImportStatusImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datos importados',
      one: '1 dato importado',
      zero: 'Sin datos nuevos',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportStatusNoDataOrAccess =>
      'Sin datos: comprueba el acceso de Lotti en tu app de salud';

  @override
  String get settingsHealthImportStatusPermissionDenied =>
      'Acceso denegado: permite que Lotti acceda a tu app de salud';

  @override
  String get settingsHealthImportStatusRunning => 'Importando…';

  @override
  String get settingsHealthImportStatusUnsupportedType =>
      'Este tipo de datos ya no es compatible';

  @override
  String get settingsHealthImportSubtitle =>
      'Importa desde Apple Salud o Health Connect';

  @override
  String get settingsHealthImportTitle => 'Importación de salud';

  @override
  String get settingsHealthImportToDate => 'Fin';

  @override
  String get settingsHealthImportUnavailable =>
      'Los datos de salud solo están disponibles en iOS y Android';

  @override
  String get settingsHealthImportWorkout => 'Entrenamientos';

  @override
  String get settingsHealthImportWorkoutDescription =>
      'Entrenamientos con distancia y energía gastada';

  @override
  String get settingsKeyboardShortcutsSubtitle =>
      'Aprende las combinaciones de teclas para navegar y editar más rápido en el escritorio';

  @override
  String get settingsKeyboardShortcutsTitle => 'Atajos de teclado';

  @override
  String get settingsLabelsCategoriesAdd => 'Añadir categoría';

  @override
  String get settingsLabelsCategoriesHeading => 'Categorías aplicables';

  @override
  String get settingsLabelsCategoriesNone => 'Se aplica a todas las categorías';

  @override
  String get settingsLabelsCategoriesRemoveTooltip => 'Eliminar';

  @override
  String get settingsLabelsColorHeading => 'Color';

  @override
  String get settingsLabelsColorSubheading => 'Preajustes rápidos';

  @override
  String get settingsLabelsCreateTitle => 'Crear etiqueta';

  @override
  String get settingsLabelsDeleteConfirmAction => 'Eliminar';

  @override
  String settingsLabelsDeleteConfirmMessage(Object labelName) {
    return '¿Estás seguro de que quieres eliminar \"$labelName\"? Las tareas con esta etiqueta perderán la asignación.';
  }

  @override
  String get settingsLabelsDeleteConfirmTitle => 'Eliminar etiqueta';

  @override
  String settingsLabelsDeleteSuccess(Object labelName) {
    return 'Etiqueta \"$labelName\" eliminada';
  }

  @override
  String get settingsLabelsDescriptionHint =>
      'Explicar cuándo aplicar esta etiqueta';

  @override
  String get settingsLabelsDescriptionLabel => 'Descripción (opcional)';

  @override
  String get settingsLabelsEditTitle => 'Editar etiqueta';

  @override
  String get settingsLabelsEmptyState => 'Aún no hay etiquetas';

  @override
  String get settingsLabelsEmptyStateHint =>
      'Toca el botón + para crear tu primera etiqueta.';

  @override
  String get settingsLabelsErrorLoading => 'Error al cargar etiquetas';

  @override
  String get settingsLabelsNameHint => 'Error, Bloqueante, Sincronización…';

  @override
  String get settingsLabelsNameLabel => 'Nombre de etiqueta';

  @override
  String settingsLabelsNoMatchCreate(String query) {
    return 'Crear etiqueta \"$query\"';
  }

  @override
  String settingsLabelsNoMatchQuery(String query) {
    return 'Ninguna etiqueta coincide con \"$query\"';
  }

  @override
  String get settingsLabelsPrivateDescription =>
      'Solo visible cuando se muestran las entradas privadas';

  @override
  String get settingsLabelsPrivateTitle => 'Privado';

  @override
  String get settingsLabelsSearchHint => 'Buscar etiquetas…';

  @override
  String get settingsLabelsSubtitle =>
      'Organizar tareas con etiquetas de colores';

  @override
  String get settingsLabelsTitle => 'Etiquetas';

  @override
  String settingsLabelsUsageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '1 tarea',
    );
    return '$_temp0';
  }

  @override
  String get settingsLoggingDomainsSubtitle =>
      'Controla qué dominios escriben en el registro';

  @override
  String get settingsLoggingDomainsTitle => 'Dominios de registro';

  @override
  String get settingsLoggingGlobalToggle => 'Activar registro';

  @override
  String get settingsLoggingGlobalToggleSubtitle =>
      'Interruptor principal para todo el registro';

  @override
  String get settingsLoggingSlowQueries => 'Consultas lentas de base de datos';

  @override
  String get settingsLoggingSlowQueriesSubtitle =>
      'Las consultas lentas se escriben en slow_queries-YYYY-MM-DD.log';

  @override
  String get settingsMaintenanceOnboardingAnimationGallerySubtitle =>
      'Compara en directo las animaciones de bienvenida y la página de conexión (depuración)';

  @override
  String get settingsMaintenanceOnboardingAnimationGalleryTitle =>
      'Galería de animaciones de onboarding';

  @override
  String get settingsMaintenanceOnboardingWelcomeSubtitle =>
      'Vista previa de la bienvenida FTUE y de las tarjetas de proveedores (depuración)';

  @override
  String get settingsMaintenanceOnboardingWelcomeTitle =>
      'Mostrar bienvenida de onboarding';

  @override
  String get settingsMaintenanceTitle => 'Mantenimiento';

  @override
  String get settingsManualLanguageCzechTitle => 'Checo';

  @override
  String get settingsManualLanguageDanishTitle => 'Danés';

  @override
  String get settingsManualLanguageDutchTitle => 'Neerlandés';

  @override
  String get settingsManualLanguageEnglishTitle => 'Inglés';

  @override
  String get settingsManualLanguageFollowSystemSubtitle =>
      'Usa el idioma de tu dispositivo en Lotti y el manual si es compatible; de lo contrario, inglés.';

  @override
  String get settingsManualLanguageFollowSystemTitle => 'Seguir el sistema';

  @override
  String get settingsManualLanguageFrenchTitle => 'Francés';

  @override
  String get settingsManualLanguageGermanTitle => 'Alemán';

  @override
  String get settingsManualLanguageItalianTitle => 'Italiano';

  @override
  String get settingsManualLanguagePortugueseTitle => 'Portugués';

  @override
  String get settingsManualLanguageRomanianTitle => 'Rumano';

  @override
  String get settingsManualLanguageSpanishTitle => 'Español';

  @override
  String get settingsManualLanguageSwedishTitle => 'Sueco';

  @override
  String get settingsManualLanguageTitle => 'Idioma';

  @override
  String get settingsMatrixAcceptVerificationLabel =>
      'El otro dispositivo muestra emojis, continuar';

  @override
  String get settingsMatrixCancel => 'Cancelar';

  @override
  String get settingsMatrixContinueVerificationLabel =>
      'Aceptar en el otro dispositivo para continuar';

  @override
  String get settingsMatrixDiagnosticCopied =>
      'Información de diagnóstico copiada al portapapeles';

  @override
  String get settingsMatrixDiagnosticCopyButton => 'Copiar al portapapeles';

  @override
  String get settingsMatrixDiagnosticDialogTitle =>
      'Información de diagnóstico de sincronización';

  @override
  String get settingsMatrixDiagnosticShowButton => 'Detalles técnicos';

  @override
  String get settingsMatrixLastUpdated => 'Última actualización:';

  @override
  String get settingsMatrixMaintenanceSubtitle =>
      'Mantenimiento y recuperación de Matrix';

  @override
  String get settingsMatrixMaintenanceTitle => 'Mantenimiento';

  @override
  String get settingsMatrixMetrics => 'Métricas de sincronización';

  @override
  String get settingsMatrixNextPage => 'Página siguiente';

  @override
  String get settingsMatrixPreviousPage => 'Página anterior';

  @override
  String get settingsMatrixSentMessagesLabel => 'Mensajes enviados:';

  @override
  String settingsMatrixSentMessageType(String eventType) {
    return 'Enviado ($eventType)';
  }

  @override
  String get settingsMatrixStartVerificationLabel => 'Iniciar verificación';

  @override
  String get settingsMatrixStatsTitle => 'Estadísticas de Matrix';

  @override
  String get settingsMatrixTitle => 'Ajustes de sincronización';

  @override
  String get settingsMatrixVerificationCancelledLabel =>
      'Cancelado en el otro dispositivo...';

  @override
  String get settingsMatrixVerificationSuccessConfirm => 'Entendido';

  @override
  String get settingsMatrixVerifyLabel => 'Verificar';

  @override
  String get settingsMeasurableAggregationHelper =>
      'Cómo se combinan las entradas de un día en los gráficos';

  @override
  String get settingsMeasurableAggregationLabel => 'Agregación predeterminada';

  @override
  String get settingsMeasurableChoiceAdd => 'Añadir opción';

  @override
  String settingsMeasurableChoiceArchive(String title) {
    return 'Archivar $title';
  }

  @override
  String get settingsMeasurableChoiceNameHint => 'Nombre de la opción';

  @override
  String get settingsMeasurableChoiceNameRequired =>
      'Ponle un nombre a esta opción';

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
      'Ocultas al registrar; las entradas que las usaron siguen mostrando su nombre.';

  @override
  String get settingsMeasurableChoicesArchivedTitle => 'Opciones archivadas';

  @override
  String get settingsMeasurableChoicesDescription =>
      'Al registrar eliges una de ellas. Puedes renombrarlas o reordenarlas cuando quieras: las entradas ya registradas conservan su opción.';

  @override
  String get settingsMeasurableChoicesRequired => 'Añade al menos una opción';

  @override
  String get settingsMeasurableChoicesTitle => 'Opciones de respuesta';

  @override
  String get settingsMeasurableDeleteTooltip => 'Eliminar tipo de medición';

  @override
  String get settingsMeasurableDescriptionLabel => 'Descripción (opcional)';

  @override
  String get settingsMeasurableDetailsLabel => 'Editar valor medible';

  @override
  String get settingsMeasurableNameLabel => 'Nombre de la medición';

  @override
  String get settingsMeasurablePrivateLabel => 'Privado: ';

  @override
  String get settingsMeasurableSaveLabel => 'Guardar';

  @override
  String get settingsMeasurablesCreateTitle => 'Crear valor medible';

  @override
  String get settingsMeasurablesEmptyState => 'Aún no hay valores medibles';

  @override
  String get settingsMeasurablesEmptyStateHint =>
      'Los valores medibles son datos que sigues a lo largo del tiempo: peso, agua, pasos o una opción como lo descansado que te sientes.';

  @override
  String get settingsMeasurablesErrorLoading =>
      'Error al cargar valores medibles';

  @override
  String settingsMeasurablesNoMatchQuery(String query) {
    return 'Ningún valor medible coincide con \"$query\"';
  }

  @override
  String get settingsMeasurablesSearchHint => 'Buscar valores medibles…';

  @override
  String get settingsMeasurablesSubtitle => 'Configurar los valores que mides';

  @override
  String get settingsMeasurablesTitle => 'Valores medibles';

  @override
  String get settingsMeasurableUnitLabel =>
      'Abreviatura de la unidad (opcional)';

  @override
  String get settingsMeasurableValueKindChoice => 'Opción';

  @override
  String get settingsMeasurableValueKindHelper =>
      'Un número con unidad, o una de las opciones que definas';

  @override
  String get settingsMeasurableValueKindLabel => 'Se registra como';

  @override
  String get settingsMeasurableValueKindNumber => 'Número';

  @override
  String get settingsNotificationsAgentCopyDescription =>
      'Un aviso de objetivo o de contacto usa las palabras del banner del agente en lugar de una línea fija. Puede mencionar detalles y se muestra en la pantalla de bloqueo.';

  @override
  String get settingsNotificationsAgentCopyTitle =>
      'Avisos con las palabras del agente';

  @override
  String get settingsNotificationsAllowTitle => 'Permitir notificaciones';

  @override
  String get settingsNotificationsBadgeDescription =>
      'Muestra en el icono de la app cuántas tareas hay en curso.';

  @override
  String get settingsNotificationsBadgeTitle =>
      'Número de tareas en el icono de la app';

  @override
  String get settingsNotificationsCheckInRemindersDescription =>
      'Cuando toca ponerte en contacto con alguien.';

  @override
  String get settingsNotificationsCheckInRemindersTitle =>
      'Recordatorios de contacto';

  @override
  String get settingsNotificationsExplanation =>
      'Los avisos llegan por las notificaciones de tu dispositivo. Elige cuáles merecen una notificación. Todo, salvo los recordatorios de hábitos, queda también en la campana de Lotti.';

  @override
  String get settingsNotificationsGoalAlertsDescription =>
      'Cuando un objetivo se desvía del rumbo.';

  @override
  String get settingsNotificationsGoalAlertsTitle => 'Avisos de objetivos';

  @override
  String get settingsNotificationsHabitAutoCompletionsDescription =>
      'Cuando Lotti marca un hábito por ti a partir de tus datos.';

  @override
  String get settingsNotificationsHabitAutoCompletionsTitle =>
      'Hábitos marcados automáticamente';

  @override
  String get settingsNotificationsHabitRemindersDescription =>
      'A la hora que fijaste en un hábito.';

  @override
  String get settingsNotificationsHabitRemindersTitle =>
      'Recordatorios de hábitos';

  @override
  String get settingsNotificationsKindsHeading => 'Avisarme sobre';

  @override
  String get settingsNotificationsKindsNote =>
      'Desactivar un tipo solo detiene sus avisos. Sus entradas siguen apareciendo en la campana, salvo los recordatorios de hábitos, que no tienen entrada allí.';

  @override
  String get settingsNotificationsSubtitle =>
      'Qué avisos te llegan como notificación';

  @override
  String get settingsNotificationsSyncConflictsDescription =>
      'Cuando una entrada se editó en dos dispositivos y necesita tu revisión.';

  @override
  String get settingsNotificationsSyncConflictsTitle =>
      'Conflictos de sincronización';

  @override
  String get settingsNotificationsTaskSuggestionsDescription =>
      'Cuando un agente tiene sugerencias sobre una tarea o una tarea está atrasada.';

  @override
  String get settingsNotificationsTaskSuggestionsTitle =>
      'Sugerencias de tareas';

  @override
  String get settingsNotificationsTitle => 'Notificaciones';

  @override
  String get settingsNotificationsWordingHeading => 'Redacción';

  @override
  String get settingsOnboardingActionSubtitle =>
      'Vuelve a abrir el flujo de bienvenida: conecta tu cerebro de IA y crea una tarea';

  @override
  String get settingsOnboardingMetricsSubtitle =>
      'Embudo FTUE: instalación, activación, retención (depuración)';

  @override
  String get settingsOnboardingMetricsTitle => 'Métricas de onboarding';

  @override
  String get settingsOnboardingReplayTitle => 'Repetir onboarding';

  @override
  String get settingsOnboardingStartTitle => 'Iniciar onboarding';

  @override
  String get settingsOnboardingStatusActivated =>
      'Has creado tu primera tarea con IA';

  @override
  String get settingsOnboardingStatusLoading => 'Cargando…';

  @override
  String get settingsOnboardingStatusNotActivated => 'Aún no iniciado';

  @override
  String get settingsOnboardingStatusTitle => 'Estado';

  @override
  String get settingsOnboardingSubtitle =>
      'Vuelve a mostrar el flujo de bienvenida cuando quieras';

  @override
  String get settingsOnboardingTestResetConfirm => 'Restablecer';

  @override
  String get settingsOnboardingTestResetConfirmQuestion =>
      '¿Quieres borrar el historial de avisos y las métricas del onboarding? Los planes existentes de Daily OS se conservarán, así que usa un perfil limpio para probar el recorrido inicial completo de Daily OS.';

  @override
  String get settingsOnboardingTestResetSubtitle =>
      'Borra el historial de avisos y las métricas; los planes existentes de Daily OS se conservan (depuración)';

  @override
  String get settingsOnboardingTestResetTitle =>
      'Restablecer el estado de prueba del onboarding';

  @override
  String get settingsOnboardingTitle => 'Primeros pasos';

  @override
  String get settingsOptionsTitle => 'Opciones';

  @override
  String get settingsPreferencesSubtitle =>
      'Temas, animaciones, notificaciones, voz y atajos';

  @override
  String get settingsPreferencesTitle => 'Preferencias';

  @override
  String get settingsResetGeminiConfirm => 'Restablecer';

  @override
  String get settingsResetGeminiConfirmQuestion =>
      'Esto mostrará el diálogo de configuración de Gemini de nuevo. ¿Continuar?';

  @override
  String get settingsResetGeminiSubtitle =>
      'Volver a mostrar el diálogo de configuración de Gemini';

  @override
  String get settingsResetGeminiTitle =>
      'Restablecer diálogo de configuración de Gemini';

  @override
  String get settingsResetHintsConfirm => 'Confirmar';

  @override
  String get settingsResetHintsConfirmQuestion =>
      '¿Restablecer las sugerencias dentro de la aplicación?';

  @override
  String settingsResetHintsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sugerencias restablecidas',
      one: 'Una sugerencia restablecida',
      zero: 'Cero sugerencias restablecidas',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetHintsSubtitle =>
      'Borrar consejos únicos y sugerencias de introducción';

  @override
  String get settingsResetHintsTitle =>
      'Restablecer sugerencias de la aplicación';

  @override
  String get settingsSaveFailedToast => 'No se pudieron guardar tus cambios';

  @override
  String get settingsSectionsIntro =>
      'Cada sección que actives tendrá su propio lugar en la navegación. Desactivarla solo la oculta: no se borra nada de lo que hayas registrado.';

  @override
  String get settingsSectionsSubtitle => 'Elige qué partes de Lotti usas';

  @override
  String get settingsSectionsTitle => 'Secciones';

  @override
  String get settingsSpeechDictionaryAllCategories => 'Todas las categorías';

  @override
  String get settingsSpeechDictionaryCategoriesChoose => 'Elegir categorías';

  @override
  String get settingsSpeechDictionaryCategoriesDescription =>
      'Usa este término solo para grabaciones de estas categorías, para que la jerga no se cuele en transcripciones ajenas. Sin selección, se aplica en todas partes.';

  @override
  String get settingsSpeechDictionaryCategoriesHeading => 'Categorías';

  @override
  String get settingsSpeechDictionaryCreateTitle => 'Añadir término';

  @override
  String settingsSpeechDictionaryDeleteConfirmMessage(String term) {
    return '«$term» ya no se usará para corregir transcripciones.';
  }

  @override
  String get settingsSpeechDictionaryDeleteConfirmTitle => 'Eliminar término';

  @override
  String settingsSpeechDictionaryDeleteSuccess(String term) {
    return 'Término «$term» eliminado';
  }

  @override
  String get settingsSpeechDictionaryEditTitle => 'Editar término';

  @override
  String get settingsSpeechDictionaryEmptyState => 'Aún no hay términos';

  @override
  String get settingsSpeechDictionaryEmptyStateHint =>
      'Añade nombres, lugares y jerga que el reconocimiento de voz escribe mal.';

  @override
  String get settingsSpeechDictionaryErrorEmpty => 'Escribe un término';

  @override
  String get settingsSpeechDictionaryErrorLoading =>
      'No se pudo cargar el diccionario';

  @override
  String get settingsSpeechDictionaryMisheardDescription =>
      'Grafías con las que este término suele salir, separadas por punto y coma. Ayudan al paso de corrección a detectarlo, que sigue decidiendo según el contexto.';

  @override
  String get settingsSpeechDictionaryMisheardHeading => 'Mal oído como';

  @override
  String get settingsSpeechDictionaryMisheardHint =>
      'Cuban Eddies; Cooper Netties';

  @override
  String settingsSpeechDictionaryNoMatchCreate(String query) {
    return 'Añadir «$query»';
  }

  @override
  String settingsSpeechDictionaryNoMatchQuery(String query) {
    return 'Ningún término coincide con «$query»';
  }

  @override
  String get settingsSpeechDictionarySearchHint => 'Buscar términos…';

  @override
  String get settingsSpeechDictionarySubtitle =>
      'Nombres, lugares y jerga para la transcripción';

  @override
  String get settingsSpeechDictionaryTermHint => 'Kubernetes';

  @override
  String get settingsSpeechDictionaryTermLabel => 'Término';

  @override
  String get settingsSpeechDictionaryTitle => 'Diccionario de voz';

  @override
  String get settingsSpeechSubtitle => 'Voz y lectura en voz alta';

  @override
  String get settingsSpeechTitle => 'Voz';

  @override
  String get settingsSyncConflictsSubtitle =>
      'Resuelve conflictos de sincronización';

  @override
  String get settingsSyncNodeProfileCapabilitiesEmpty =>
      'Ninguna detectada — el auto-disparador de inferencia de audio sincronizado no apuntará a este dispositivo.';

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
      'Visible para tus otros dispositivos al elegir a cuál fijar un perfil.';

  @override
  String get settingsSyncNodeProfileDisplayNameLabel =>
      'Nombre del dispositivo';

  @override
  String get settingsSyncNodeProfileKnownNodesEmpty =>
      'Ningún otro dispositivo ha publicado aún un perfil.';

  @override
  String get settingsSyncNodeProfileKnownNodesTitle =>
      'Dispositivos de sincronización conocidos';

  @override
  String get settingsSyncNodeProfileSaveButton => 'Guardar';

  @override
  String get settingsSyncNodeProfileSubtitle =>
      'Nombre y capacidades del dispositivo';

  @override
  String get settingsSyncNodeProfileTitle => 'Este dispositivo';

  @override
  String get settingsSyncOutboxTitle => 'Bandeja de salida de sincronización';

  @override
  String get settingsSyncStatsSubtitle =>
      'Inspeccionar métricas del canal de sincronización';

  @override
  String get settingsSyncSubtitle =>
      'Configurar sincronización y ver estadísticas';

  @override
  String get settingsSystemHealthSubtitle =>
      'Analiza los registros recientes y copia un informe compartible';

  @override
  String get settingsSystemHealthTitle => 'Estado del sistema';

  @override
  String get settingsThemingAutomatic => 'Automático';

  @override
  String get settingsThemingDark => 'Apariencia oscura';

  @override
  String get settingsThemingLight => 'Apariencia clara';

  @override
  String get settingsThemingSubtitle =>
      'Personalizar la apariencia y los temas';

  @override
  String get settingsThemingTitle => 'Temas';

  @override
  String get settingsTreeCategoryEmptyBody =>
      'Elige un sub-ajuste a la izquierda.';

  @override
  String get settingsTreeEmptyStateBody =>
      'Elige una sección a la izquierda para empezar.';

  @override
  String get settingsTreeResizeHandleLabel => 'Redimensionar árbol de ajustes';

  @override
  String get settingsTreeRootCrumb => 'Ajustes';

  @override
  String get settingsWhatsNewSubtitle =>
      'Mira las últimas actualizaciones y funciones';

  @override
  String get settingsWhatsNewTitle => 'Novedades';

  @override
  String get settingsYearInSpaceSubtitle => 'Vuela por tu último año en 3D';

  @override
  String get sherpaAllFamilies => 'Todas las familias';

  @override
  String sherpaCatalogMatches(int count, int total) {
    return '$count de $total modelos';
  }

  @override
  String sherpaDeleteModel(String model) {
    return 'Eliminar $model de este dispositivo';
  }

  @override
  String get sherpaDownloadAction => 'Descargar';

  @override
  String sherpaDownloadModel(String model) {
    return 'Descargar $model';
  }

  @override
  String get sherpaInstalledModelsTitle => 'Modelos instalados';

  @override
  String get sherpaInstallingModel => 'Instalando modelo';

  @override
  String get sherpaLanguageCantonese => 'Cantonés';

  @override
  String get sherpaModelCatalogTitle => 'Catálogo de modelos';

  @override
  String get sherpaModelConfigurationError =>
      'El modelo se ha descargado, pero no se ha podido guardar su configuración.';

  @override
  String get sherpaModelError =>
      'La operación del modelo falló. Inténtalo de nuevo.';

  @override
  String get sherpaModelFamily => 'Familia de modelos';

  @override
  String get sherpaModelInstalled => 'Descargado';

  @override
  String get sherpaModelNotInstalled =>
      'Descarga un modelo en este dispositivo';

  @override
  String sherpaModelSizeGB(String size) {
    return '$size GB · Multilingüe';
  }

  @override
  String sherpaModelSizeMB(String size) {
    return '$size MB · Multilingüe';
  }

  @override
  String get sherpaProviderDescription =>
      'Transcribe en este dispositivo sin servidor. Descarga un modelo y selecciónalo en tu perfil de inferencia.';

  @override
  String get sidebarActiveSectionTitle => 'Actividad';

  @override
  String get sidebarActivityCollapseTooltip => 'Contraer actividad';

  @override
  String get sidebarActivityExpandTooltip => 'Expandir actividad';

  @override
  String get sidebarAudioRecordingStatusLabel => 'Grabación';

  @override
  String get sidebarRunningTimerLabel => 'Temporizador en curso';

  @override
  String get sidebarRunningTimerStopTooltip => 'Detener temporizador';

  @override
  String get sidebarTimerStatusLabel => 'Temporizador';

  @override
  String get sidebarToggleCollapseLabel => 'Contraer barra lateral';

  @override
  String get sidebarToggleExpandLabel => 'Expandir barra lateral';

  @override
  String sidebarWakesActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activos',
      one: '1 activo',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesCancelTooltip => 'Cancelar agente';

  @override
  String get sidebarWakesHeader => 'Agentes';

  @override
  String get sidebarWakesNow => 'ahora';

  @override
  String get sidebarWakesOpenList => 'Abrir lista';

  @override
  String get sidebarWakesOpenTask => 'Abrir tarea';

  @override
  String sidebarWakesQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en cola',
      one: '1 en cola',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesQueuedLabel => 'En cola';

  @override
  String get sidebarWakesWorkingLabel => 'Trabajando';

  @override
  String get skillsSectionTitle => 'Habilidades';

  @override
  String get socialImportAddFile => 'Añadir otro archivo';

  @override
  String get socialImportAnother => 'Importar otra exportación';

  @override
  String get socialImportBrokenBody =>
      'Este dispositivo no pudo guardar un archivo. Comprueba que haya espacio libre y sigue. Nada se importa dos veces.';

  @override
  String get socialImportBrokenTitle => 'La importación se detuvo';

  @override
  String get socialImportCanLeave =>
      'Puedes salir de esta página. La importación continúa.';

  @override
  String get socialImportCategory => 'Categoría (opcional)';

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

    return 'Publicaciones por año, de $from a $to. La mayoría en $year: $countString.';
  }

  @override
  String get socialImportChooseFiles => 'Elegir archivos ZIP';

  @override
  String get socialImportChooseOther => 'Elegir otro archivo';

  @override
  String get socialImportCityCredit =>
      'Nombres de ciudades: GeoNames, CC BY 4.0';

  @override
  String get socialImportDamagedBody =>
      'Puede que la descarga esté incompleta. Descarga la exportación otra vez y elige el archivo nuevo.';

  @override
  String get socialImportDamagedTitle => 'Este archivo no se puede leer';

  @override
  String socialImportDeletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString publicaciones que borraste siguen borradas.',
      one: '1 publicación que borraste sigue borrada.',
    );
    return '$_temp0';
  }

  @override
  String get socialImportDeleteZips =>
      'Ya puedes borrar los archivos ZIP. Lotti tiene sus propias copias de las fotos y los vídeos.';

  @override
  String get socialImportDoneBody => 'Ya en tu cronología.';

  @override
  String socialImportFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entradas no se pudieron guardar',
      one: '1 entrada no se pudo guardar',
    );
    return '$_temp0';
  }

  @override
  String get socialImportFilesTitle => '2. Añade los archivos aquí';

  @override
  String get socialImportGoOn => 'Seguir';

  @override
  String get socialImportGoToBeginning => 'Ir al principio';

  @override
  String get socialImportHtmlBody =>
      'Lotti solo puede leer el formato JSON. Pide de nuevo la exportación y elige JSON como formato.';

  @override
  String get socialImportHtmlTitle => 'Esta exportación está en HTML';

  @override
  String socialImportJoined(String date) {
    return 'Te uniste el $date. Ese será el comienzo de tu cronología.';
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
          '$countString publicaciones ya están aquí. Tus notas, fotos y cambios se quedan como están.',
      one: '1 publicación ya está aquí. Tus notas, fotos y cambios se quedan como están.',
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
      other: '$countString elementos no se pudieron importar',
      one: '1 elemento no se pudo importar',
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
      other: '$countString publicaciones muestran sus me gusta',
      one: '1 publicación muestra sus me gusta',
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
      other: '$countString fotos o vídeos no están en la exportación',
      one: '1 foto o vídeo no está en la exportación',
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
      other: '$countString publicaciones nuevas',
      one: '1 publicación nueva',
    );
    return '$_temp0';
  }

  @override
  String get socialImportNothingNew =>
      'Todo lo de esta exportación ya está aquí';

  @override
  String get socialImportPartBody =>
      'Las publicaciones los mencionan, pero no están en estos archivos. Seguramente tu exportación llegó en varias partes. Añade las demás o importa sin ellos.';

  @override
  String socialImportPartTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $countString fotos y vídeos',
      one: 'Falta 1 foto o vídeo',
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
      other: '$countString publicaciones tienen un lugar',
      one: '1 publicación tiene un lugar',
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
      other: '$countString publicaciones',
      one: '1 publicación',
    );
    return '$_temp0';
  }

  @override
  String get socialImportPrivacy =>
      'Los archivos se leen en este dispositivo. Las publicaciones importadas se sincronizan después con tus propios dispositivos, como todas tus entradas. No se envían a ninguna IA.';

  @override
  String socialImportProgress(int total, String year) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'de $totalString. Ahora en $year.';
  }

  @override
  String get socialImportReading => 'Leyendo tu exportación…';

  @override
  String get socialImportShowInLogbook => 'Mostrar en el Diario';

  @override
  String socialImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $countString publicaciones',
      one: 'Importar 1 publicación',
    );
    return '$_temp0';
  }

  @override
  String get socialImportStep1Body =>
      'Tu información y permisos, y luego exportar tu información.';

  @override
  String get socialImportStep1Title => 'Abre el Centro de cuentas';

  @override
  String get socialImportStep2Body =>
      'En Instagram, elige también tus historias. El formato HTML no se puede leer.';

  @override
  String get socialImportStep2Title =>
      'Elige las publicaciones y JSON como formato';

  @override
  String get socialImportStep3Body =>
      'Puede tardar horas o días. Después descarga los archivos ZIP.';

  @override
  String get socialImportStep3Title => 'Espera el correo';

  @override
  String get socialImportStepsTitle =>
      '1. Consigue tu exportación de Facebook o Instagram';

  @override
  String get socialImportStop => 'Detener la importación';

  @override
  String socialImportStoppedBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Por importar: $countString. Nada se importa dos veces, así que puedes seguir cuando quieras.';
  }

  @override
  String get socialImportStopping => 'Deteniendo…';

  @override
  String socialImportStoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La exportación tiene $countString historias',
      one: 'La exportación tiene 1 historia',
    );
    return '$_temp0';
  }

  @override
  String get socialImportSubtitle =>
      'Trae publicaciones antiguas a tu cronología';

  @override
  String get socialImportTitle => 'Importar redes sociales';

  @override
  String socialImportUndated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString publicaciones no tienen fecha',
      one: '1 publicación no tiene fecha',
    );
    return '$_temp0';
  }

  @override
  String get socialImportUnknownBody =>
      'Esto no parece una exportación de Facebook, Instagram o X. Comprueba que elegiste el archivo correcto.';

  @override
  String get socialImportUnknownTitle => 'No se encontraron publicaciones';

  @override
  String socialImportUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString fotos o vídeos no se pueden leer',
      one: '1 foto o vídeo no se puede leer',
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
      'Tu cuenta, y luego Descargar un archivo de tus datos.';

  @override
  String get socialImportXStep1Title => 'Abre Configuración y privacidad';

  @override
  String get socialImportXStep2Body =>
      'X te pide la contraseña y puede enviarte un código.';

  @override
  String get socialImportXStep2Title =>
      'Confirma que eres tú y solicita el archivo';

  @override
  String get socialImportXStep3Body =>
      'X envía un correo y una notificación cuando el archivo está listo. Puede tardar un día o más. Después descarga el archivo ZIP.';

  @override
  String get socialImportXStep3Title => 'Espera el aviso';

  @override
  String get socialImportXStepsTitle => 'O consigue tu archivo de X';

  @override
  String get socialImportYourFiles => 'Tus archivos';

  @override
  String get socialPostAddLikes => 'Añadir me gusta';

  @override
  String socialPostJoined(String platform) {
    return 'Te uniste a $platform';
  }

  @override
  String socialPostLikes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString me gusta',
      one: '1 me gusta',
    );
    return '$_temp0';
  }

  @override
  String get socialPostLikesHint =>
      'Todas las reacciones juntas. Déjalo vacío si no lo sabes.';

  @override
  String get socialPostLikesInvalid => 'Escribe un número entero.';

  @override
  String get socialPostLikesTitle => 'Me gusta';

  @override
  String socialPostStory(String platform) {
    return 'Historia de $platform';
  }

  @override
  String socialPostWith(String names) {
    return 'con $names';
  }

  @override
  String get speechLanguageAfrikaans => 'Afrikáans';

  @override
  String get speechLanguageAlbanian => 'Albanés';

  @override
  String get speechLanguageAmharic => 'Amárico';

  @override
  String get speechLanguageArmenian => 'Armenio';

  @override
  String get speechLanguageAssamese => 'Asamés';

  @override
  String get speechLanguageAzerbaijani => 'Azerbaiyano';

  @override
  String get speechLanguageBashkir => 'Baskir';

  @override
  String get speechLanguageBelarusian => 'Bielorruso';

  @override
  String get speechLanguageBosnian => 'Bosnio';

  @override
  String get speechLanguageBurmese => 'Birmano';

  @override
  String get speechLanguageChineseSimplified => 'Chino simplificado';

  @override
  String get speechLanguageChineseTraditional => 'Chino tradicional';

  @override
  String get speechLanguageGeorgian => 'Georgiano';

  @override
  String get speechLanguageGujarati => 'Guyaratí';

  @override
  String get speechLanguageIcelandic => 'Islandés';

  @override
  String get speechLanguageKannada => 'Canarés';

  @override
  String get speechLanguageKazakh => 'Kazajo';

  @override
  String get speechLanguageKhmer => 'Jemer';

  @override
  String get speechLanguageKurdishKurmanji => 'Kurdo (Kurmancî)';

  @override
  String get speechLanguageKurdishSorani => 'Kurdo (Soranî)';

  @override
  String get speechLanguageKyrgyz => 'Kirguís';

  @override
  String get speechLanguageLao => 'Lao';

  @override
  String get speechLanguageMacedonian => 'Macedonio';

  @override
  String get speechLanguageMalay => 'Malayo';

  @override
  String get speechLanguageMalayalam => 'Malayálam';

  @override
  String get speechLanguageMarathi => 'Maratí';

  @override
  String get speechLanguageMongolian => 'Mongol';

  @override
  String get speechLanguageNorwegianBokmal => 'Noruego bokmal';

  @override
  String get speechLanguageNorwegianNynorsk => 'Noruego nynorsk';

  @override
  String get speechLanguageOdia => 'Oriya';

  @override
  String get speechLanguagePersian => 'Persa';

  @override
  String get speechLanguagePunjabi => 'Punyabí';

  @override
  String get speechLanguageSerbianCyrillic => 'Serbio (cirílico)';

  @override
  String get speechLanguageSerbianLatin => 'Serbio (latino)';

  @override
  String get speechLanguageSinhala => 'Cingalés';

  @override
  String get speechLanguageTajik => 'Tayiko';

  @override
  String get speechLanguageTamil => 'Tamil';

  @override
  String get speechLanguageTatar => 'Tártaro';

  @override
  String get speechLanguageTelugu => 'Telugu';

  @override
  String get speechLanguageTurkmen => 'Turcomano';

  @override
  String get speechLanguageUrdu => 'Urdu';

  @override
  String get speechLanguageUzbekCyrillic => 'Uzbeko (cirílico)';

  @override
  String get speechLanguageUzbekLatin => 'Uzbeko (latino)';

  @override
  String get speechModalSelectLanguage => 'Seleccionar idioma';

  @override
  String get speechModalTitle => 'Reconocimiento de voz';

  @override
  String get speechNoAudioRecorded =>
      'No se ha grabado audio. Inténtalo de nuevo.';

  @override
  String get speechSettingsAutoPrepareChatAudio =>
      'Preparar el audio del chat automáticamente';

  @override
  String get speechSettingsChatAudioDescription =>
      'Prepara las nuevas respuestas del chat en este dispositivo para que la reproducción empiece antes. El audio solo se reproduce cuando tocas reproducir.';

  @override
  String get speechSettingsChatAudioLabel => 'Audio del chat';

  @override
  String speechSettingsCloudVoiceChanged(String language, String voice) {
    return 'Voz para $language: $voice';
  }

  @override
  String get speechSettingsCloudVoiceChosenTag => 'Tu elección';

  @override
  String speechSettingsCloudVoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voces',
      one: '1 voz',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCloudVoiceDefaultTag => 'Predeterminada';

  @override
  String speechSettingsCloudVoiceInUse(String voice) {
    return 'En uso: $voice';
  }

  @override
  String speechSettingsCloudVoiceListen(String voice) {
    return 'Escuchar a $voice';
  }

  @override
  String get speechSettingsCloudVoicePickerHint =>
      'Toca una voz para escucharla y usarla.';

  @override
  String get speechSettingsCloudVoicePreviousTag => 'Anterior';

  @override
  String get speechSettingsCloudVoiceSample =>
      '¡Hola! Así sueno cuando te leo tus resúmenes en voz alta.';

  @override
  String get speechSettingsCloudVoicesDescription =>
      'Cada idioma se lee con la voz que se muestra. Tócalo para escucharla o cambiarla.';

  @override
  String get speechSettingsCloudVoicesFewerLanguages => 'Menos idiomas';

  @override
  String speechSettingsCloudVoiceSheetTitle(String language) {
    return 'Voz: $language';
  }

  @override
  String get speechSettingsCloudVoicesLabel => 'Voces en la nube';

  @override
  String get speechSettingsCloudVoicesLoading => 'Cargando voces';

  @override
  String get speechSettingsCloudVoicesNone =>
      'La lectura en voz alta usa la voz del dispositivo. Para usar una voz en la nube, elige un modelo de lectura en voz alta en un perfil de inferencia.';

  @override
  String speechSettingsCloudVoicesOtherLanguages(int count) {
    return 'Otros idiomas ($count)';
  }

  @override
  String get speechSettingsCloudVoicesRetry => 'Reintentar';

  @override
  String get speechSettingsCloudVoicesUnavailable =>
      'No se pudieron cargar las voces. Revisa la conexión y la clave API del proveedor.';

  @override
  String speechSettingsCloudVoicesWithChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count con varias voces para elegir',
      one: '1 con varias voces para elegir',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCoachSoundDescription =>
      'En las preguntas de un objetivo nuevo y en «Repasar objetivos», tu coach hace cada pregunta en voz alta. Es el interruptor «Sonido» de la parte superior de una sesión.';

  @override
  String get speechSettingsCoachSoundLabel => 'Sesiones con tu coach';

  @override
  String get speechSettingsCoachSoundTitle =>
      'Preguntas de la sesión en voz alta';

  @override
  String get speechSettingsModelDescription =>
      'Modelo de voz en el dispositivo';

  @override
  String speechSettingsModelDownloadSize(String size) {
    return '$size · se descarga una vez, la primera vez que lees en voz alta';
  }

  @override
  String get speechSettingsModelLabel => 'Modelo';

  @override
  String get speechSettingsRecommendedBadge => 'Recomendado';

  @override
  String get speechSettingsSpeedDescription =>
      'Con qué rapidez se leen los resúmenes';

  @override
  String get speechSettingsSpeedLabel => 'Velocidad de lectura';

  @override
  String get speechSettingsVoiceDescription =>
      'Para perfiles sin voz en la nube';

  @override
  String get speechSettingsVoiceLabel => 'Voz del dispositivo';

  @override
  String get speechVoiceGenderFemale => 'Femenina';

  @override
  String get speechVoiceGenderMale => 'Masculina';

  @override
  String get speechVoicePreviewTooltip => 'Escuchar la voz';

  @override
  String get spotifyImportAccountDataBody =>
      'Los datos de la cuenta (Account data) solo abarcan el último año. Pide a Spotify el historial de streaming ampliado (Extended streaming history).';

  @override
  String get spotifyImportAccountDataTitle => 'Este es el otro paquete';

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

    return 'Reproducciones por año, de $from a $to. El máximo, en $year: $countString.';
  }

  @override
  String spotifyImportCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reproducciones',
      one: '1 reproducción',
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
      other: '$countString reproducciones que borraste siguen borradas.',
      one: '1 reproducción que borraste sigue borrada.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportDone =>
      'Las encuentras en la página del día. El Diario las muestra cuando eliges Música en su filtro.';

  @override
  String get spotifyImportFrom => 'Empezar por';

  @override
  String spotifyImportKnown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString reproducciones ya están aquí.',
      one: '1 reproducción ya está aquí.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportPrivacy =>
      'Los archivos se leen en este dispositivo. También contienen direcciones IP, dispositivos y países, que no pasan a tus entradas. Las canciones se sincronizan después con tus propios dispositivos, como todas tus entradas. No se envían a ninguna IA.';

  @override
  String spotifyImportShort(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se omiten $countString reproducciones de menos de 30 segundos.',
      one: 'Se omite 1 reproducción de menos de 30 segundos.',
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
      other: 'Importar $countString reproducciones',
      one: 'Importar 1 reproducción',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportStep1Body =>
      'Inicia sesión y baja hasta la descarga de tus datos.';

  @override
  String get spotifyImportStep1Title => 'Abre spotify.com/account/privacy';

  @override
  String get spotifyImportStep2Body =>
      'Abarca todos tus años en Spotify. Los datos de la cuenta (Account data) solo abarcan el último.';

  @override
  String get spotifyImportStep2Title =>
      'Elige el historial de streaming ampliado (Extended streaming history)';

  @override
  String get spotifyImportStepsTitle => '1. Consigue tu historial de Spotify';

  @override
  String get spotifyImportSubtitle => 'Guarda las canciones que has escuchado';

  @override
  String get spotifyImportTitle => 'Importar historial de Spotify';

  @override
  String get spotifyImportUnknownBody =>
      'Elige el archivo ZIP que Spotify creó con tu historial de streaming ampliado (Extended streaming history).';

  @override
  String get spotifyImportUnknownTitle => 'Esto no es un historial de Spotify';

  @override
  String spotifyImportUnnamed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se omiten $countString reproducciones con datos incompletos.',
      one: 'Se omite 1 reproducción con datos incompletos.',
    );
    return '$_temp0';
  }

  @override
  String get surveyBackButton => 'Atrás';

  @override
  String get surveyCancelConfirmation => '¿Cancelar la encuesta?';

  @override
  String get surveyChooseOneOption => 'Elige una opción';

  @override
  String get surveyChooseOneOrMoreOptions => 'Elige una o más opciones';

  @override
  String get surveyDiscardConfirmation => '¿Descartar los resultados y salir?';

  @override
  String get surveyInputNumberValidation => 'Introduce un número';

  @override
  String get surveyNextButton => 'Siguiente';

  @override
  String get surveyNoButton => 'No';

  @override
  String get surveyProgressOf => 'de';

  @override
  String get surveyTapToAnswer => 'Toca para responder';

  @override
  String get surveyValueAnd => 'y';

  @override
  String get surveyValueBetween => 'Debe estar entre';

  @override
  String get surveyYesButton => 'Sí';

  @override
  String get syncAddDeviceAction => 'Añadir dispositivo';

  @override
  String get syncAddDeviceConnected =>
      'El dispositivo nuevo se ha unido; termina la verificación con emojis antes de enviar.';

  @override
  String get syncAddDeviceCopyCode => 'Copiar código de emparejamiento';

  @override
  String get syncAddDeviceGenerateFailed =>
      'No se pudo crear un código de emparejamiento. Inténtalo de nuevo.';

  @override
  String get syncAddDeviceHideCode => 'Ocultar el código de emparejamiento';

  @override
  String get syncAddDeviceIntro =>
      'Instala Lotti allí, abre Ajustes → Sincronización → Dispositivos y elige «Configurar la sincronización».';

  @override
  String get syncAddDeviceRevealCode =>
      'Mostrar el código de emparejamiento como texto';

  @override
  String get syncAddDeviceRosterError =>
      'No se pudo comprobar si el nuevo dispositivo se ha unido.';

  @override
  String get syncAddDeviceSecurityNote =>
      'Este código es una llave de tu cuenta: muéstraselo solo a tu propio dispositivo nuevo.';

  @override
  String get syncAddDeviceSendMessages => 'Enviar historial de mensajes';

  @override
  String get syncAddDeviceSendSettings => 'Enviar ajustes';

  @override
  String get syncAddDeviceSendSettingsReady =>
      'Dispositivo nuevo verificado; ya puedes enviar.';

  @override
  String get syncAddDeviceStepScanTitle =>
      'Escanea esto en el nuevo dispositivo';

  @override
  String get syncAddDeviceTimelineJoined =>
      'Se ha unido: confirma los emojis en ambas pantallas';

  @override
  String get syncAddDeviceTimelineVerified =>
      'Verificado: listo para el traspaso';

  @override
  String get syncAddDeviceTimelineWaiting => 'Esperando al dispositivo nuevo…';

  @override
  String get syncAddDeviceUnavailable =>
      'Configura la sincronización en este dispositivo antes de añadir otro.';

  @override
  String get syncAddDeviceUnlockHint =>
      'Se desbloquea tras coincidir los emojis: antes, el dispositivo nuevo no podría descifrarlos de todos modos.';

  @override
  String get syncCredentialsEditDetails => 'Editar datos de acceso';

  @override
  String get syncCredentialsErrorConfigurationFailed =>
      'Sesión iniciada, pero no se pudo crear la sala de sincronización. Vuelve a intentarlo; si sigue fallando, comprueba que la cuenta pueda crear salas.';

  @override
  String get syncCredentialsErrorHomeserver =>
      'Introduce el servidor como una dirección web que empiece por https://.';

  @override
  String get syncCredentialsErrorLoginFailed =>
      'El servidor no aceptó esos datos de acceso. Revisa la dirección del servidor, el ID de Matrix y la contraseña, y vuelve a intentarlo.';

  @override
  String get syncCredentialsErrorPassword =>
      'Introduce la contraseña de la cuenta.';

  @override
  String get syncCredentialsErrorUser =>
      'Introduce tu ID de Matrix completo, como @nombre:example.com.';

  @override
  String get syncCredentialsFailedTitle => 'Ese inicio de sesión no funcionó';

  @override
  String get syncCredentialsHidePassword => 'Ocultar contraseña';

  @override
  String get syncCredentialsHomeserverHint => 'https://matrix.example.com';

  @override
  String get syncCredentialsHomeserverLabel => 'Dirección del servidor';

  @override
  String get syncCredentialsIntro =>
      'Lotti inicia sesión y crea una sala de sincronización cifrada en esa cuenta. Usa una cuenta reservada para sincronizar, no una con la que chatees.';

  @override
  String get syncCredentialsKeptOnDevice =>
      'Tu contraseña se queda en el almacenamiento seguro de este dispositivo y Lotti nunca la cambia. Solo la ve el servidor que indiques — y los códigos de emparejamiento que crees después para tus propios dispositivos, que la llevan para que también puedan iniciar sesión.';

  @override
  String get syncCredentialsPasswordLabel => 'Contraseña';

  @override
  String get syncCredentialsShowPassword => 'Mostrar contraseña';

  @override
  String get syncCredentialsSubmit =>
      'Iniciar sesión y configurar la sincronización';

  @override
  String get syncCredentialsTitle => 'Inicia sesión con tu cuenta de Matrix';

  @override
  String get syncCredentialsUsePairingCode =>
      '¿Tienes un código de emparejamiento? Úsalo en su lugar';

  @override
  String get syncCredentialsUserHint => '@nombre:example.com';

  @override
  String get syncCredentialsUserLabel => 'ID de Matrix';

  @override
  String get syncDeleteConfigConfirm => 'Dejar de sincronizar';

  @override
  String get syncDeleteConfigQuestion =>
      '¿Dejar de sincronizar este dispositivo?';

  @override
  String get syncDeviceRemovalInProgress => 'Eliminando el dispositivo…';

  @override
  String syncDevicesCount(num count, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dispositivos en $server',
      one: '1 dispositivo en $server',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesJustJoined(String deviceName) {
    return '$deviceName acaba de unirse y está verificado';
  }

  @override
  String get syncDevicesJustJoinedHint =>
      'Pásale ahora tu configuración y tu historial de mensajes.';

  @override
  String get syncDevicesKeylessHint =>
      'El emparejamiento nunca se completó: solo se puede quitar.';

  @override
  String syncDevicesLastSeen(String date) {
    return 'Visto por última vez el $date';
  }

  @override
  String get syncDevicesLoadFailed =>
      'No se pudo cargar la lista de dispositivos.';

  @override
  String get syncDevicesOnlyThisDevice =>
      'No hay otros dispositivos con sesión iniciada.';

  @override
  String syncDevicesPaired(String date) {
    return 'Emparejado el $date';
  }

  @override
  String syncDevicesPausedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dispositivos sin verificar no pueden leer las entradas nuevas: elimínalos o verifícalos abajo.',
      one: '1 dispositivo sin verificar no puede leer las entradas nuevas: elimínalo o verifícalo abajo.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerDeleteOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dispositivos sin verificar no pueden leer las entradas nuevas: elimínalos abajo.',
      one: '1 dispositivo sin verificar no puede leer las entradas nuevas: elimínalo abajo.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerVerifyOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dispositivos sin verificar no pueden leer las entradas nuevas: verifícalos abajo.',
      one: '1 dispositivo sin verificar no puede leer las entradas nuevas: verifícalo abajo.',
    );
    return '$_temp0';
  }

  @override
  String get syncDevicesStaleHint => 'Probablemente ya no se usa';

  @override
  String get syncDevicesSyncResumed =>
      'Todos los dispositivos emparejados pueden volver a leer tus entradas.';

  @override
  String get syncDevicesThisDeviceChip => 'Este dispositivo';

  @override
  String get syncDevicesUnverifiedChip => 'Sin verificar';

  @override
  String get syncDevicesVerifiedChip => 'Verificado';

  @override
  String get syncDisconnectExplanation =>
      'Tus entradas se quedan en este dispositivo. Se cerrará su sesión en la cuenta de sincronización y necesitará un código nuevo para volver a sincronizar. Tus otros dispositivos no se ven afectados.';

  @override
  String get syncDisconnectFailed =>
      'No se pudo detener la sincronización de este dispositivo. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get syncEntitiesConfirm => 'Iniciar sincronización';

  @override
  String get syncEntitiesMessage => 'Elige los datos que quieres sincronizar.';

  @override
  String get syncEntitiesSuccessDescription => 'Todo está al día.';

  @override
  String get syncEntitiesSuccessTitle => 'Sincronización completada';

  @override
  String get syncHealthSubtitle =>
      'Comprueba que tus dispositivos tienen los mismos datos';

  @override
  String get syncHealthTitle => 'Estado de la sincronización';

  @override
  String syncListCountSummary(String label, int itemCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount elementos',
      one: '1 elemento',
      zero: '0 elementos',
    );
    return '$label · $_temp0';
  }

  @override
  String get syncListPayloadKindLabel => 'Carga útil';

  @override
  String get syncListUnknownPayload => 'Carga útil desconocida';

  @override
  String get syncManageSubscription => 'Gestionar suscripción';

  @override
  String get syncManageSubscriptionFailed =>
      'No se pudo abrir la página de la suscripción. Inténtalo más tarde.';

  @override
  String get syncNotLoggedInToast => 'La sincronización no está conectada';

  @override
  String get syncPairBack => 'Atrás';

  @override
  String get syncPairCameraDenied =>
      'Lotti necesita acceso a la cámara para escanear. Permítelo en los ajustes del sistema o introduce el código manualmente.';

  @override
  String get syncPairCameraRetry => 'Volver a probar la cámara';

  @override
  String get syncPairCheckAgain => 'Volver a comprobar';

  @override
  String get syncPairCheckCode =>
      'El dispositivo nuevo muestra el mismo código antes de conectarse: compáralos.';

  @override
  String get syncPairCheckCodeLabel => 'Código de verificación';

  @override
  String get syncPairClipboardEmpty =>
      'No hay nada que pegar. Copia primero el código de emparejamiento en tu otro dispositivo.';

  @override
  String get syncPairClipboardUnavailable =>
      'No se pudo leer el portapapeles. Pega el código directamente en el campo.';

  @override
  String get syncPairConnectButton => 'Los códigos coinciden: conectar';

  @override
  String get syncPairDiscardCode => 'No coinciden';

  @override
  String get syncPairedFirstDeviceBody =>
      'Es el primero de tu cuenta. Añade otro cuando quieras: todo lo que escribas aquí lo estará esperando.';

  @override
  String get syncPairedFirstDeviceTitle =>
      'La sincronización está configurada en este dispositivo';

  @override
  String get syncPairedSettingsStep =>
      'Categorías, hábitos, paneles y configuración de IA: se envían desde tu otro dispositivo tras coincidir los emojis.';

  @override
  String get syncPairedSettingsStepFallback =>
      'Si la cerraste, en el otro dispositivo abre Ajustes → Ajustes de sincronización → Mantenimiento, ejecuta la sincronización de ajustes y después elige Historial de mensajes.';

  @override
  String get syncPairedSettingsStepTitle => 'Recibe tu configuración';

  @override
  String get syncPairedStepsLeft =>
      'Quedan dos pasos para que este dispositivo pueda leer tu diario.';

  @override
  String get syncPairedVerifyFallback =>
      '¿Aún no hay emojis? Vuelve a comprobar, o abre Dispositivos y empieza desde ahí.';

  @override
  String get syncPairedVerifyStep =>
      'Ambos dispositivos van a mostrar siete emojis. Hasta que coincidan, este dispositivo solo ve texto cifrado.';

  @override
  String get syncPairedVerifyStepDone =>
      'Emojis coinciden: este dispositivo puede leer tus entradas';

  @override
  String get syncPairedVerifyStepTitle => 'Confirma los emojis';

  @override
  String get syncPairedVerifyWaiting => 'Esperando a que aparezcan los emojis…';

  @override
  String get syncPairEnterManually => 'Pegar el código en su lugar';

  @override
  String get syncPairEnterNewCode => 'Introducir un código nuevo';

  @override
  String get syncPairErrorMalformed =>
      'Esto no parece un código de emparejamiento. Comprueba que lo copiaste entero: en el otro dispositivo, pulsa otra vez Copiar código de emparejamiento.';

  @override
  String get syncPairErrorVersion =>
      'Este código viene de otra versión de Lotti. Actualiza ambos dispositivos e inténtalo de nuevo.';

  @override
  String get syncPairFirstDeviceHint =>
      'Aún no hay otro dispositivo del que copiarlo: tu primer código sale de la herramienta de aprovisionamiento de tu servidor de sincronización.';

  @override
  String get syncPairFirstDeviceHintWithAccount =>
      'Todavía no hay otro dispositivo del que copiar. Tu primer código sale de la herramienta de aprovisionamiento de tu servidor de sincronización — o sáltate el código e inicia sesión con una cuenta de Matrix.';

  @override
  String get syncPairFirstDeviceTitle => '¿Configurando tu primer dispositivo?';

  @override
  String get syncPairGoToDevices => 'Ir a Dispositivos';

  @override
  String get syncPairMismatchWarning =>
      'Si los códigos difieren, este no viene de tu dispositivo. No conectes: consigue un código nuevo en tu propio dispositivo.';

  @override
  String get syncPairOnlyOwnCode =>
      'El código es una llave de tu cuenta. Usa solo uno de tu propio dispositivo: el código de otra persona le envía todo lo que escribes.';

  @override
  String get syncPairOpenManual => 'Abrir la guía del primer dispositivo';

  @override
  String get syncPairPasteTitle => 'Pega el código de emparejamiento';

  @override
  String get syncPairRetryThisCode => 'Reintentar este código';

  @override
  String get syncPairReviewIntro =>
      'Tu otro dispositivo muestra un código de verificación bajo su QR. Debe ser exactamente este:';

  @override
  String get syncPairReviewTitle => 'Compara antes de conectar';

  @override
  String get syncPairSameCodeQuestion => '¿El mismo código en ambas pantallas?';

  @override
  String get syncPairScanHint =>
      'Apunta al QR que aparece en «Añadir dispositivo» en tu otro dispositivo.';

  @override
  String get syncPairScanLink => '¿Tienes cámara? Escanea el QR en su lugar';

  @override
  String get syncPairScannerRejected =>
      'Ese es el código que rechazaste. Escanea el que muestra tu propio dispositivo, o pégalo abajo.';

  @override
  String get syncPairScanTitle => 'Escanear el código de emparejamiento';

  @override
  String get syncPairShowEmoji => 'Mostrar los emojis';

  @override
  String get syncPairSignInWithAccount =>
      'Iniciar sesión con una cuenta de Matrix';

  @override
  String get syncPairWhereToFind =>
      'Está en tu otro dispositivo, en «Añadir dispositivo»: cópialo allí y pégalo aquí.';

  @override
  String get syncPayloadAgentBundle => 'Paquete de agente';

  @override
  String get syncPayloadAgentEntity => 'Entidad de agente';

  @override
  String get syncPayloadAgentLink => 'Enlace de agente';

  @override
  String get syncPayloadAgentWakeCoordination =>
      'Coordinación de activaciones del agente';

  @override
  String get syncPayloadAiConfig => 'Configuración de IA';

  @override
  String get syncPayloadAiConfigDelete => 'Eliminación de configuración de IA';

  @override
  String get syncPayloadBackfillRequest => 'Solicitud de relleno';

  @override
  String get syncPayloadBackfillResponse => 'Respuesta de relleno';

  @override
  String get syncPayloadCompanionCustomization => 'Aspecto de tu acompañante';

  @override
  String get syncPayloadConfigFlag => 'Indicador de configuración';

  @override
  String get syncPayloadConsumptionEvent => 'Consumo de IA';

  @override
  String get syncPayloadDailyOsUserName => 'Nombre de Daily OS';

  @override
  String get syncPayloadDeepBackfillInventory =>
      'Inventario de relleno profundo';

  @override
  String get syncPayloadDeepBackfillRequest => 'Solicitud de relleno profundo';

  @override
  String get syncPayloadEmbeddingVectors => 'Vectores de incrustaciones';

  @override
  String get syncPayloadEntityDefinition => 'Definición de entidad';

  @override
  String get syncPayloadEntryLink => 'Enlace de entrada';

  @override
  String get syncPayloadGitHubAccount => 'Cuenta de GitHub';

  @override
  String get syncPayloadJournalEntity => 'Entrada de diario';

  @override
  String get syncPayloadMediaRequest => 'Solicitud de medios';

  @override
  String get syncPayloadNotification => 'Notificación';

  @override
  String get syncPayloadNotificationStateUpdate =>
      'Actualización de estado de notificación';

  @override
  String get syncPayloadOutboxBundle => 'Paquete de salida';

  @override
  String get syncPayloadSavedTaskFilter => 'Filtro de tareas guardado';

  @override
  String get syncPayloadSavedTaskFilterDelete =>
      'Eliminación de filtro de tareas guardado';

  @override
  String get syncPayloadSyncNodeProfile => 'Perfil del nodo de sincronización';

  @override
  String get syncPayloadThemingSelection => 'Selección de tema';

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
    return 'Entrada: $count';
  }

  @override
  String syncQueueOutgoingSemanticLabel(int count) {
    return 'Salida: $count';
  }

  @override
  String syncReauthExplanation(String deviceName) {
    return 'El servidor de sincronización no aceptó la contraseña guardada. Introduce la contraseña actual de tu cuenta de sincronización para quitar $deviceName.';
  }

  @override
  String get syncReauthInvalidPassword =>
      'Esa contraseña no funcionó. Compruébala e inténtalo de nuevo.';

  @override
  String get syncReauthPasswordLabel =>
      'Contraseña de la cuenta de sincronización';

  @override
  String get syncReauthTitle => 'Confirma que eres tú';

  @override
  String get syncSetupCta => 'Configurar sincronización';

  @override
  String get syncSetupEmptyFootnote =>
      'Funciona en tu propio servidor de sincronización · nada sale de tus dispositivos sin cifrar';

  @override
  String get syncSetupEmptyFootnoteHosted =>
      'Tu propio servidor de sincronización o Lotti Sync · nada sale de tus dispositivos sin cifrar';

  @override
  String get syncSetupEmptyHint =>
      'Tu diario en todos tus dispositivos. Cifrado de extremo a extremo, solo entre tus dispositivos: sin cuenta en la nube.';

  @override
  String get syncSetupEmptyTitle => 'Sincroniza tus dispositivos';

  @override
  String get syncSetupUseAccountLink =>
      'Iniciar sesión con una cuenta de Matrix en su lugar';

  @override
  String get syncStepAiSettings => 'Configuración de IA';

  @override
  String get syncStepCategories => 'Categorías';

  @override
  String get syncStepDashboards => 'Paneles';

  @override
  String get syncStepHabits => 'Hábitos';

  @override
  String get syncStepLabels => 'Etiquetas de color';

  @override
  String get syncStepMeasurables => 'Valores medibles';

  @override
  String get syncStepPreferences => 'Tema, saludo e interruptores';

  @override
  String get syncStepSavedTaskFilters => 'Filtros de tareas guardados';

  @override
  String get syncStepSpeechDictionary => 'Diccionario de voz';

  @override
  String get syncSubscribeAnnual => 'Suscribirse anualmente';

  @override
  String get syncSubscribeAwaiting =>
      'Completa el pago en tu navegador. Esta pantalla continuará sola en cuanto llegue.';

  @override
  String get syncSubscribeClaiming =>
      'Pago recibido. Configurando tu cuenta de sincronización…';

  @override
  String get syncSubscribeEntry => 'Obtener Lotti Sync';

  @override
  String get syncSubscribeErrorAlreadySetUp =>
      'La cuenta de esta suscripción ya está configurada. Añade este dispositivo desde uno de tus dispositivos que ya sincroniza.';

  @override
  String get syncSubscribeErrorBrowser =>
      'No se pudo abrir ningún navegador para el pago.';

  @override
  String get syncSubscribeErrorInvalidBundle =>
      'Esta app rechazó la cuenta que entregó tu suscripción. Actualiza Lotti e inténtalo de nuevo.';

  @override
  String get syncSubscribeErrorOffline =>
      'No se pudo conectar con Lotti Sync. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get syncSubscribeErrorService =>
      'Lotti Sync no pudo completarlo ahora mismo. Inténtalo de nuevo en unos minutos.';

  @override
  String get syncSubscribeExpired =>
      'Ese pago caducó antes de completarse. Elige un plan para empezar de nuevo.';

  @override
  String get syncSubscribeFootnote =>
      'Pago con tarjeta o PayPal a través de Paddle, nuestro proveedor de pagos. Cancela cuando quieras.';

  @override
  String get syncSubscribeIntro =>
      'Lotti aloja la sincronización entre tus dispositivos. Todo sigue cifrado de extremo a extremo, así que solo tus propios dispositivos —ni siquiera Lotti— pueden leer tus entradas.';

  @override
  String get syncSubscribeMonthly => 'Suscribirse mensualmente';

  @override
  String get syncSubscribeOpening => 'Abriendo el pago seguro…';

  @override
  String get syncSubscribeReopen => 'Volver a abrir el pago';

  @override
  String get syncSubscribeTitle => 'Lotti Sync';

  @override
  String get syncVerifiedCelebrationBody =>
      'A partir de ahora, todo lo que escribas se sincroniza: cifrado de extremo a extremo, de máquina a máquina.';

  @override
  String get syncVerifiedCelebrationTitle =>
      'Tus dispositivos confían entre sí';

  @override
  String get syncVerifyModalTitle => 'Confirma tu dispositivo';

  @override
  String get syncVerifyPromptLine1 => 'Ambas pantallas muestran siete emojis.';

  @override
  String get syncVerifyPromptQuestion =>
      '¿Los mismos emojis, en el mismo orden?';

  @override
  String get syncVerifyStaleConfirm => 'Verificar de todos modos';

  @override
  String syncVerifyStaleMessage(String deviceName) {
    return '$deviceName lleva un tiempo sin dar señales. La verificación solo funciona mientras está encendido, conectado y con Lotti abierta; si no, la comprobación de emojis espera una respuesta que nunca llega.';
  }

  @override
  String get syncVerifyStaleTitle =>
      'Puede que este dispositivo esté sin conexión';

  @override
  String get syncVerifyTheyDiffer => 'Difieren: cancelar';

  @override
  String get syncVerifyTheyMatch => 'Coinciden';

  @override
  String get syncWizardStepCheck => 'Comprobar';

  @override
  String get syncWizardStepConnect => 'Conectar';

  @override
  String get syncWizardStepGetCode => 'Obtener código';

  @override
  String syncWizardStepStatus(int step, String label) {
    return 'Paso $step de 3: $label';
  }

  @override
  String systemHealthAnalyzedWindow(String start, String end) {
    return 'Analizado $start → $end';
  }

  @override
  String get systemHealthChooseModelTitle => 'Elegir modelo';

  @override
  String get systemHealthCopiedToast =>
      'Informe copiado. Se han redactado los patrones conocidos de datos personales.';

  @override
  String get systemHealthCopyButton => 'Copiar informe';

  @override
  String get systemHealthCustomFromLabel => 'Desde';

  @override
  String get systemHealthCustomToLabel => 'Hasta';

  @override
  String get systemHealthDescription =>
      'Revisa los archivos de registro de este dispositivo en busca de errores, avisos y consultas lentas, redacta los patrones conocidos de datos personales y escribe un informe breve que puedes pegar en un asistente de programación.';

  @override
  String get systemHealthDomainsDescription =>
      'Los dominios activados aquí son los que se analizan, el mismo ajuste que decide qué se registra. Las consultas lentas se incluyen cuando su registro está activado.';

  @override
  String get systemHealthDomainsTitle => 'Dominios de registro';

  @override
  String get systemHealthFailedTitle => 'El análisis ha fallado';

  @override
  String systemHealthGeneratedAt(String time) {
    return 'Generado $time';
  }

  @override
  String get systemHealthHideDigest => 'Ocultar resumen';

  @override
  String get systemHealthModelDescription =>
      'Redacta los hallazgos a partir del resumen anonimizado. Propone el modelo de razonamiento de tu perfil predeterminado.';

  @override
  String get systemHealthModelNone => 'Solo resumen, sin modelo';

  @override
  String get systemHealthModelNoneDescription =>
      'Define un perfil de inferencia predeterminado o añade un modelo de texto agéntico para obtener hallazgos.';

  @override
  String get systemHealthModelTitle => 'Modelo';

  @override
  String get systemHealthPresetCustom => 'Personalizado';

  @override
  String get systemHealthPresetLast14Days => '14 días';

  @override
  String get systemHealthPresetLast24Hours => '24 h';

  @override
  String get systemHealthPresetLast7Days => '7 días';

  @override
  String get systemHealthPreviousReportsDescription =>
      'Cada informe se conserva en este dispositivo. Toca uno para volver a mostrarlo.';

  @override
  String get systemHealthPreviousReportsTitle => 'Informes anteriores';

  @override
  String get systemHealthRangeTitle => 'Periodo';

  @override
  String get systemHealthReportTitle => 'Informe';

  @override
  String get systemHealthRunButton => 'Ejecutar análisis';

  @override
  String systemHealthSavedTo(String path) {
    return 'Guardado en $path';
  }

  @override
  String get systemHealthShowDigest => 'Mostrar resumen';

  @override
  String get taskActionBarAudioRecordingActive => 'Grabación de audio en curso';

  @override
  String get taskActionBarMoreActions => 'Más acciones';

  @override
  String get taskActionBarOpenRunningTimer => 'Abrir cronómetro en curso';

  @override
  String get taskActionBarStopTracking => 'Detener registro de tiempo';

  @override
  String get taskActionBarTrackTime => 'Registrar tiempo';

  @override
  String get taskAgentAssignHint =>
      'Redacta pasos y resúmenes con la IA integrada.';

  @override
  String get taskAgentAttributionUnavailable => 'Atribución no disponible';

  @override
  String get taskAgentAutomaticUpdatesLabel => 'Actualizaciones automáticas';

  @override
  String get taskAgentAutomaticUpdatesNeedsSetup =>
      'Elige una configuración de IA antes de activar las actualizaciones automáticas.';

  @override
  String get taskAgentCancelTimerTooltip =>
      'Cancelar la actualización automática pendiente';

  @override
  String get taskAgentChangeSetupTooltip => 'Cambiar configuración de IA';

  @override
  String get taskAgentChooseModel => 'Elegir un modelo de razonamiento';

  @override
  String get taskAgentChooseProfile => 'Elige un perfil de inferencia';

  @override
  String taskAgentCountdownTooltip(String countdown) {
    return 'Próxima ejecución automática en $countdown';
  }

  @override
  String get taskAgentCreateChipLabel => 'Asignar agente';

  @override
  String taskAgentCreateError(String error) {
    return 'Error al crear el agente: $error';
  }

  @override
  String get taskAgentCurrentSetupHeader => 'Configuración actual';

  @override
  String get taskAgentCurrentSetupLabel => 'Configuración actual';

  @override
  String get taskAgentDirectModelOverride => 'Modelo sustituido directamente';

  @override
  String get taskAgentDisableConfirmAction => 'Desactivar';

  @override
  String get taskAgentDisableConfirmBody =>
      'El informe actual seguirá visible, pero el agente no podrá ejecutarse hasta que elijas una configuración.';

  @override
  String get taskAgentDisableConfirmTitle =>
      '¿Desactivar la IA para este agente?';

  @override
  String get taskAgentInferenceProfileLabel => 'Perfil de inferencia';

  @override
  String get taskAgentModelPickerTitle => 'Elegir modelo de razonamiento';

  @override
  String taskAgentNextUpdateIn(String countdown) {
    return 'Próxima actualización en $countdown';
  }

  @override
  String taskAgentNextUpdateInShort(String countdown) {
    return 'en $countdown';
  }

  @override
  String get taskAgentNoAiSetup => 'Sin configuración de IA';

  @override
  String get taskAgentNoAiSetupDescription =>
      'Pausa la inferencia hasta que elijas un perfil o modelo.';

  @override
  String get taskAgentNoModelsAvailable =>
      'No hay modelos de razonamiento compatibles';

  @override
  String get taskAgentNoProfilesAvailable =>
      'No hay perfiles disponibles en este dispositivo';

  @override
  String get taskAgentNoProfileSelected => 'Sin configuración de IA';

  @override
  String get taskAgentNoProfileSelectedDescription =>
      'Elige una configuración guardada o un modelo antes de ejecutar el agente.';

  @override
  String taskAgentProfileChangedToast(String profile) {
    return 'Se usará $profile para todas las futuras actualizaciones del agente hasta que lo cambies.';
  }

  @override
  String get taskAgentProfileDefaultBadge => 'Predeterminado del perfil';

  @override
  String get taskAgentReportOutdatedTitle => 'Este resumen está desactualizado';

  @override
  String get taskAgentReportUpToDate => 'El resumen está al día';

  @override
  String get taskAgentRouteVia => 'vía';

  @override
  String get taskAgentRunNowTooltip => 'Ejecutar ahora';

  @override
  String get taskAgentSavingSetup => 'Guardando la configuración del agente';

  @override
  String taskAgentSetupAndReportSemantics(String identity) {
    return 'Este informe y la configuración actual usan $identity. Activa para cambiarla.';
  }

  @override
  String get taskAgentSetupBroken =>
      'La configuración de IA seleccionada no está disponible';

  @override
  String taskAgentSetupChangedToast(String model) {
    return 'Se usará $model para cada actualización futura hasta que lo cambies.';
  }

  @override
  String get taskAgentSetupChoiceHelp =>
      'Elige un perfil para los valores predeterminados o sustituye solo el modelo de razonamiento.';

  @override
  String get taskAgentSetupOriginCategory =>
      'Copiada del valor predeterminado de la categoría al crear este agente';

  @override
  String get taskAgentSetupOriginDisabled => 'Desactivada';

  @override
  String get taskAgentSetupOriginLegacy => 'Configuración antigua';

  @override
  String get taskAgentSetupOriginTemplate => 'Copiada de la plantilla';

  @override
  String get taskAgentSetupOriginUser =>
      'Elegiste esta configuración para este agente';

  @override
  String get taskAgentSetupPersistenceDescription =>
      'Los cambios se aplican a todas las actualizaciones futuras hasta que vuelvas a cambiarlos.';

  @override
  String taskAgentSetupSemantics(String identity) {
    return 'Configuración actual: $identity. Activa para cambiarla.';
  }

  @override
  String get taskAgentSetupTitle => 'Configuración del agente';

  @override
  String get taskAgentSkipScheduledUpdate => 'Omitir una vez';

  @override
  String get taskAgentStatusOutOfDate => 'Desactualizado';

  @override
  String get taskAgentStatusUpToDate => 'Actualizado';

  @override
  String get taskAgentThinkingModelLabel => 'Modelo de razonamiento';

  @override
  String get taskAgentThisReportHeader => 'Este informe';

  @override
  String get taskAgentTurnOffSetup => 'Desactivar la IA para este agente';

  @override
  String get taskAgentUpdateNow => 'Actualizar ahora';

  @override
  String get taskAgentUpdatesOnChange => 'Se actualiza con los cambios';

  @override
  String get taskAgentUseCategoryDefault =>
      'Copiar el valor predeterminado de la categoría';

  @override
  String get taskAgentUseCategoryDefaultDescription =>
      'Copia la configuración actual de la categoría. Los cambios posteriores de la categoría no afectarán a este agente.';

  @override
  String get taskAgentUseProfileDefault =>
      'Usar el valor predeterminado del perfil';

  @override
  String taskBlockedByChipLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bloqueada por $count tareas',
      one: 'Bloqueada por 1 tarea',
    );
    return '$_temp0';
  }

  @override
  String taskBlockedByChipTooltip(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toca para ver $count bloqueos',
      one: 'Bloqueada por $title',
    );
    return '$_temp0';
  }

  @override
  String get taskBlockedByUnresolvedLabel =>
      'El bloqueo aún no se ha sincronizado';

  @override
  String get taskBlockedInCycleChipLabel => 'Bloqueada en un ciclo';

  @override
  String get taskBlockedInCycleTooltip =>
      'Esta tarea forma parte de un ciclo de bloqueos: a través de sus bloqueos, se espera a sí misma. Cierra una tarea del ciclo o quita uno de sus vínculos para romperlo.';

  @override
  String taskBlockedReason(String title) {
    return 'Bloqueada por: $title';
  }

  @override
  String get taskBlockerPickerTitle => '¿Qué la bloquea?';

  @override
  String get taskCategoryAllLabel => 'todos';

  @override
  String get taskCategoryLabel => 'Categoría:';

  @override
  String get taskCategoryUnassignedLabel => 'sin asignar';

  @override
  String get taskDetailLoadFailed => 'No se pudo cargar esta tarea';

  @override
  String get taskDetailNotFound => 'Esta tarea ya no existe';

  @override
  String get taskDetailRetry => 'Reintentar';

  @override
  String get taskDocumentsAddAction => 'Escribir un documento';

  @override
  String get taskDocumentsAddActionHint =>
      'Di en el chat qué necesitas o escríbelo tú.';

  @override
  String get taskDocumentsClose => 'Cerrar documento';

  @override
  String get taskDocumentsCopied => 'Markdown copiado';

  @override
  String get taskDocumentsCopy => 'Copiar como Markdown';

  @override
  String get taskDocumentsCopyText => 'Copiar texto';

  @override
  String get taskDocumentsCurrent => 'Actual';

  @override
  String get taskDocumentsDeleteMessage =>
      'El documento y todas sus versiones se eliminan de esta tarea en todos los dispositivos.';

  @override
  String get taskDocumentsDeleteTitle => '¿Eliminar este documento?';

  @override
  String get taskDocumentsEdit => 'Editar documento';

  @override
  String get taskDocumentsEditAction => 'Editar';

  @override
  String get taskDocumentsEmpty =>
      'Notas, especificaciones, cartas: escríbelas tú o pide que se escriban.';

  @override
  String get taskDocumentsGone => 'Este documento se eliminó.';

  @override
  String get taskDocumentsHistory => 'Versiones';

  @override
  String get taskDocumentsModelUnknown => 'un modelo que no se registró';

  @override
  String get taskDocumentsMore => 'Más';

  @override
  String get taskDocumentsNew => 'Nuevo documento';

  @override
  String get taskDocumentsNoText => 'Aún no hay texto';

  @override
  String get taskDocumentsRestored => 'Versión restaurada';

  @override
  String get taskDocumentsRestoredByYou => 'Restaurado por ti';

  @override
  String get taskDocumentsRestoreStale =>
      'Mientras tanto llegó una versión más reciente. Revísala y vuelve a restaurar.';

  @override
  String get taskDocumentsStale =>
      'Este documento cambió mientras lo editabas. Guarda de nuevo para conservar tu texto; la otra versión queda en Versiones.';

  @override
  String get taskDocumentsTextHint => 'Empieza a escribir';

  @override
  String get taskDocumentsTextLabel => 'Texto';

  @override
  String get taskDocumentsTextUnavailable =>
      'El texto aún no está disponible en este dispositivo';

  @override
  String get taskDocumentsTitle => 'Documentos';

  @override
  String get taskDocumentsTitleLabel => 'Título';

  @override
  String get taskDocumentsUntitled => 'Sin título';

  @override
  String taskDocumentsVersion(int number) {
    return 'v$number';
  }

  @override
  String get taskDocumentsWrittenByAgent => 'Escrito por el agente';

  @override
  String taskDocumentsWrittenByModel(String model) {
    return 'Escrito por $model';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModel(
    String model,
    String changer,
  ) {
    return 'Escrito por $model, cambiado por $changer';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModelAndYou(
    String model,
    String changer,
  ) {
    return 'Escrito por $model, cambiado por $changer y por ti';
  }

  @override
  String taskDocumentsWrittenByModelEditedByYou(String model) {
    return 'Escrito por $model, editado por ti';
  }

  @override
  String get taskDocumentsWrittenByYou => 'Escrito por ti';

  @override
  String taskDocumentsWrittenByYouChangedByModel(String model) {
    return 'Escrito por ti, cambiado por $model';
  }

  @override
  String get taskDueDateLabel => 'Fecha de vencimiento';

  @override
  String taskDueDateWithDate(String date) {
    return 'Vence: $date';
  }

  @override
  String taskDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return 'Vence en $_temp0';
  }

  @override
  String get taskDueToday => 'Vence hoy';

  @override
  String get taskDueTomorrow => 'Vence mañana';

  @override
  String get taskDueYesterday => 'Venció ayer';

  @override
  String get taskEditTitleLabel => 'Editar título de la tarea';

  @override
  String get taskEstimateLabel => 'Estimación:';

  @override
  String get taskEstimateModalTitle => 'Estimación';

  @override
  String taskEstimateProgressLabel(String tracked, String estimate) {
    return '$tracked de $estimate';
  }

  @override
  String get taskEstimateQuickPickHint => 'Toca para guardar y cerrar';

  @override
  String taskEstimateQuickPickSemanticsLabel(String duration) {
    return 'Establecer la estimación en $duration';
  }

  @override
  String taskEstimateTooltip(String tracked, String estimate) {
    return 'Tiempo registrado: $tracked de $estimate estimado';
  }

  @override
  String get taskFirstRunAddChecklist => 'Añadir una lista de comprobación';

  @override
  String get taskFirstRunAddChecklistHint =>
      'Añade una lista de pasos marcables.';

  @override
  String get taskFirstRunAssignAgent => 'Asignar un agente';

  @override
  String get taskFirstRunRecordAudio => 'Grabar una nota de voz';

  @override
  String get taskFirstRunRecordAudioHint =>
      'Abre la grabadora sin empezar a grabar.';

  @override
  String get taskFirstRunWriteNote => 'Escribir una nota';

  @override
  String get taskFirstRunWriteNoteHint =>
      'Añade una nota vinculada para detalles e ideas.';

  @override
  String get taskGoalsPickerTitle => 'Objetivos a los que sirve esta tarea';

  @override
  String get taskGoalsSaveFailed =>
      'No se pudieron actualizar los objetivos de esta tarea.';

  @override
  String get taskHistoryTitle => 'Historial';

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
  String get taskLanguageBengali => 'Bengalí';

  @override
  String get taskLanguageBulgarian => 'Búlgaro';

  @override
  String get taskLanguageCatalan => 'Catalán';

  @override
  String get taskLanguageChinese => 'Chino';

  @override
  String get taskLanguageCroatian => 'Croata';

  @override
  String get taskLanguageCzech => 'Checo';

  @override
  String get taskLanguageDanish => 'Danés';

  @override
  String get taskLanguageDutch => 'Holandés';

  @override
  String get taskLanguageEnglish => 'Inglés';

  @override
  String get taskLanguageEstonian => 'Estonio';

  @override
  String get taskLanguageFinnish => 'Finlandés';

  @override
  String get taskLanguageFrench => 'Francés';

  @override
  String get taskLanguageGerman => 'Alemán';

  @override
  String get taskLanguageGreek => 'Griego';

  @override
  String get taskLanguageHebrew => 'Hebreo';

  @override
  String get taskLanguageHindi => 'Hindi';

  @override
  String get taskLanguageHungarian => 'Húngaro';

  @override
  String get taskLanguageIgbo => 'Igbo';

  @override
  String get taskLanguageIndonesian => 'Indonesio';

  @override
  String get taskLanguageItalian => 'Italiano';

  @override
  String get taskLanguageJapanese => 'Japonés';

  @override
  String get taskLanguageKorean => 'Coreano';

  @override
  String get taskLanguageLabel => 'Idioma';

  @override
  String get taskLanguageLatvian => 'Letón';

  @override
  String get taskLanguageLithuanian => 'Lituano';

  @override
  String get taskLanguageNigerianPidgin => 'Pidgin nigeriano';

  @override
  String get taskLanguageNorwegian => 'Noruego';

  @override
  String get taskLanguagePolish => 'Polaco';

  @override
  String get taskLanguagePortuguese => 'Portugués';

  @override
  String get taskLanguageRomanian => 'Rumano';

  @override
  String get taskLanguageRussian => 'Ruso';

  @override
  String get taskLanguageSelectedLabel => 'Idioma actual';

  @override
  String get taskLanguageSerbian => 'Serbio';

  @override
  String get taskLanguageSetAction => 'Establecer idioma';

  @override
  String get taskLanguageSlovak => 'Eslovaco';

  @override
  String get taskLanguageSlovenian => 'Esloveno';

  @override
  String get taskLanguageSpanish => 'Español';

  @override
  String get taskLanguageSwahili => 'Suajili';

  @override
  String get taskLanguageSwedish => 'Sueco';

  @override
  String get taskLanguageThai => 'Tailandés';

  @override
  String get taskLanguageTurkish => 'Turco';

  @override
  String get taskLanguageTwi => 'Twi';

  @override
  String get taskLanguageUkrainian => 'Ucraniano';

  @override
  String get taskLanguageVietnamese => 'Vietnamita';

  @override
  String get taskLanguageYoruba => 'Yoruba';

  @override
  String get taskMetaAiSpendLabel => 'Gasto en IA';

  @override
  String get taskMetaDetailsButton => 'Detalles';

  @override
  String get taskMetaDueDateLabel => 'Fecha de vencimiento';

  @override
  String get taskMetaEstimateLabel => 'Estimación';

  @override
  String get taskMetaGoalsLabel => 'Objetivos';

  @override
  String get taskMetaLabelsLabel => 'Etiquetas';

  @override
  String get taskMetaPeopleLabel => 'Personas';

  @override
  String get taskMetaPriorityLabel => 'Prioridad';

  @override
  String get taskMetaSheetTitle => 'Detalles de la tarea';

  @override
  String get taskMetaValueNotSet => 'Sin definir';

  @override
  String get taskNoDueDateLabel => 'Sin fecha de vencimiento';

  @override
  String get taskNoEstimateLabel => 'Sin estimación';

  @override
  String taskOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return 'Atrasado $_temp0';
  }

  @override
  String taskPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personas',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String get taskPeoplePickerTitle => 'Personas de esta tarea';

  @override
  String get taskPeopleSaveFailed =>
      'No se pudieron actualizar las personas de esta tarea.';

  @override
  String get taskPreviewNoSummary => 'Aún no hay resumen.';

  @override
  String get taskPreviewOpenTask => 'Abrir tarea';

  @override
  String get taskPriorityHigh => 'Alta';

  @override
  String get taskPriorityLow => 'Baja';

  @override
  String get taskPriorityMedium => 'Media';

  @override
  String taskPriorityTooltip(String priority) {
    return 'Prioridad: $priority';
  }

  @override
  String get taskPriorityUrgent => 'Urgente';

  @override
  String get tasksAddLabelButton => 'Añadir etiqueta';

  @override
  String get tasksAgentFilterAll => 'Todos';

  @override
  String get tasksAgentFilterHasAgent => 'Con agente';

  @override
  String get tasksAgentFilterNoAgent => 'Sin agente';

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
  String get tasksDueViewDueToday => 'Vencen hoy';

  @override
  String get tasksDueViewOverdue => 'Vencidas';

  @override
  String get tasksDueViewsSemantics => 'Vistas por vencimiento';

  @override
  String get tasksEmptyClearFilters => 'Quitar filtros';

  @override
  String get tasksEmptyClearSearch => 'Borrar búsqueda';

  @override
  String get tasksEmptyFilterMiss => 'Ninguna tarea coincide con estos filtros';

  @override
  String get tasksEmptyNoOpenTasks => 'No hay tareas abiertas';

  @override
  String tasksEmptySearchMiss(String query) {
    return 'Nada coincide con «$query»';
  }

  @override
  String get taskSetCategoryLabel => 'Establecer categoría';

  @override
  String get taskSetDueDateLabel => 'Definir vencimiento';

  @override
  String get taskSetEstimateLabel => 'Añadir estimación';

  @override
  String get tasksFilterApplyTitle => 'Aplicar filtro';

  @override
  String get tasksFilterClearAll => 'Borrar todo';

  @override
  String get tasksFilterIgnoredBySearch =>
      'La búsqueda no tiene en cuenta este filtro';

  @override
  String get tasksFilterTitle => 'Filtrar tareas';

  @override
  String get taskShowcaseAudio => 'Audio';

  @override
  String taskShowcaseCompletedCount(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed / $total hechos',
      one: '1 / $total hecho',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseDueDate(String date) {
    return 'Vence: $date';
  }

  @override
  String get taskShowcaseJumpToSection => 'Ir a la sección';

  @override
  String get taskShowcaseLinked => 'Vinculado';

  @override
  String get taskShowcaseNoResults => 'Ninguna tarea coincide con tu búsqueda.';

  @override
  String get taskShowcaseReadMore => 'Leer más';

  @override
  String taskShowcaseRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones',
      one: '1 grabación',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '1 tarea',
    );
    return '$_temp0';
  }

  @override
  String get taskShowcaseTaskDescription => 'Descripción de la tarea';

  @override
  String get taskShowcaseTimeTracker => 'Registro de tiempo';

  @override
  String get taskShowcaseTodo => 'Pendiente';

  @override
  String get taskShowcaseTodos => 'Pendientes';

  @override
  String get tasksLabelFilterAll => 'Todas';

  @override
  String get tasksLabelFilterTitle => 'Etiqueta';

  @override
  String get tasksLabelFilterUnlabeled => 'Sin etiqueta';

  @override
  String get tasksLabelsDialogClose => 'Cerrar';

  @override
  String get tasksLabelsSheetApply => 'Aplicar';

  @override
  String get tasksLabelsSheetSearchHint => 'Buscar etiquetas…';

  @override
  String get tasksLabelsUpdateFailed => 'Error al actualizar etiquetas';

  @override
  String get tasksListCompactModeTooltip => 'Lista compacta';

  @override
  String get tasksListExpandedModeTooltip => 'Lista detallada';

  @override
  String get tasksListLoadFailed => 'No se pudieron cargar tus tareas';

  @override
  String get tasksListRetry => 'Reintentar';

  @override
  String get tasksPriorityFilterAll => 'Todas';

  @override
  String get tasksPriorityFilterTitle => 'Prioridad';

  @override
  String get tasksPriorityP0Description => 'Urgente (Lo antes posible)';

  @override
  String get tasksPriorityP1Description => 'Alta (Pronto)';

  @override
  String get tasksPriorityP2Description => 'Media (Predeterminada)';

  @override
  String get tasksPriorityP3Description => 'Baja (Cuando sea posible)';

  @override
  String get tasksPriorityPickerTitle => 'Seleccionar prioridad';

  @override
  String get tasksQuickFilterUnassignedLabel => 'Sin asignar';

  @override
  String get tasksSavedFilterDeleteConfirmTooltip =>
      'Toca otra vez para eliminar';

  @override
  String get tasksSavedFilterDeleteTooltip => 'Eliminar filtro guardado';

  @override
  String get tasksSavedFilterDragHandleSemantics => 'Arrastra para reordenar';

  @override
  String get tasksSavedFilterDueTodayMarker => 'Tiene tareas que vencen hoy';

  @override
  String get tasksSavedFilterOverdueMarker => 'Tiene tareas vencidas';

  @override
  String get tasksSavedFilterRenameSemantics => 'Renombrar filtro guardado';

  @override
  String get tasksSavedFiltersAllShort => 'Todas';

  @override
  String get tasksSavedFiltersAllTasks => 'Todas las tareas';

  @override
  String get tasksSavedFiltersCustom => 'Personalizado';

  @override
  String get tasksSavedFiltersDeleteConfirmAction => 'Eliminar';

  @override
  String tasksSavedFiltersDeleteConfirmMessage(String name) {
    return '¿Eliminar el filtro guardado «$name»? No se puede deshacer.';
  }

  @override
  String tasksSavedFiltersDeleteConfirmNamed(String name) {
    return 'Confirmar eliminación de $name';
  }

  @override
  String tasksSavedFiltersDeleteNamed(String name) {
    return 'Eliminar $name';
  }

  @override
  String get tasksSavedFiltersDone => 'Listo';

  @override
  String get tasksSavedFiltersEdit => 'Editar';

  @override
  String get tasksSavedFiltersFilterNameLabel => 'Nombre del filtro';

  @override
  String get tasksSavedFiltersGroupSemantics => 'Filtros de tareas';

  @override
  String get tasksSavedFiltersManageTooltip => 'Gestionar filtros de tareas';

  @override
  String tasksSavedFiltersPinNamed(String name) {
    return 'Fijar $name';
  }

  @override
  String get tasksSavedFiltersPinnedOnly => 'Solo fijados';

  @override
  String get tasksSavedFiltersPinnedOnlyEmpty =>
      'Aún no tienes filtros fijados. Desactiva «Solo fijados» y fija los filtros que quieras tener a la vista.';

  @override
  String get tasksSavedFiltersRailButton => 'Vistas';

  @override
  String tasksSavedFiltersRenameNamed(String name) {
    return 'Renombrar $name';
  }

  @override
  String get tasksSavedFiltersReorderHelper =>
      'Arrastra para ordenar. Los primeros cinco filtros aparecen en la barra lateral.';

  @override
  String get tasksSavedFiltersReorderHelperPinned =>
      'Arrastra para ordenar. Los filtros fijados aparecen en la barra lateral.';

  @override
  String get tasksSavedFiltersSaveAsNewButtonLabel => 'Guardar como nuevo…';

  @override
  String get tasksSavedFiltersSaveAsNewDescription =>
      'Mantén el filtro existente sin cambios y crea uno independiente.';

  @override
  String get tasksSavedFiltersSaveAsNewTitle => 'Guardar como filtro nuevo';

  @override
  String get tasksSavedFiltersSaveButtonLabel => 'Guardar filtro…';

  @override
  String get tasksSavedFiltersSaveChoiceIntro =>
      'Elige si quieres actualizar el filtro guardado o crear uno independiente.';

  @override
  String get tasksSavedFiltersSaveChoiceTitle => 'Guardar filtro';

  @override
  String get tasksSavedFiltersSaveError =>
      'No se pudo guardar este filtro. Inténtalo de nuevo.';

  @override
  String get tasksSavedFiltersSavePageHelper =>
      'Ponle un nombre corto al filtro. Después puedes reordenarlo en Filtros de tareas.';

  @override
  String get tasksSavedFiltersSavePopupCancel => 'Cancelar';

  @override
  String get tasksSavedFiltersSavePopupHint => 'p. ej. Bloqueadas o en pausa';

  @override
  String get tasksSavedFiltersSavePopupSave => 'Guardar';

  @override
  String get tasksSavedFiltersSavePopupTitle =>
      'Asigna un nombre a este filtro';

  @override
  String get tasksSavedFiltersSheetTitle => 'Filtros de tareas';

  @override
  String get tasksSavedFiltersShowLess => 'Mostrar menos';

  @override
  String tasksSavedFiltersShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filtros guardados más',
      one: '1 filtro guardado más',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '1 tarea',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersUnpinNamed(String name) {
    return 'Desfijar $name';
  }

  @override
  String get tasksSavedFiltersUpdateButtonLabel => 'Actualizar filtro';

  @override
  String get tasksSavedFiltersUpdateExistingDescription =>
      'Sustituye los criterios guardados por la configuración actual del filtro.';

  @override
  String get tasksSavedFiltersUpdateExistingTitle =>
      'Actualizar filtro existente';

  @override
  String get tasksSavedFilterToastDeleted => 'Filtro eliminado';

  @override
  String tasksSavedFilterToastSaved(String name) {
    return 'Guardado «$name»';
  }

  @override
  String tasksSavedFilterToastUpdated(String name) {
    return 'Actualizado «$name»';
  }

  @override
  String get tasksSearchNoLinkedTasks =>
      'No se encontraron tareas vinculadas a esta pull request.';

  @override
  String get tasksSearchResultsSection => 'Resultados';

  @override
  String get tasksShowCreationDate => 'Mostrar fecha de creación en tarjetas';

  @override
  String get tasksShowDueDate => 'Mostrar fecha de vencimiento en tarjetas';

  @override
  String get tasksSortByCreationDate => 'Creación';

  @override
  String get tasksSortByDueDate => 'Vencimiento';

  @override
  String get tasksSortByLabel => 'Ordenar por';

  @override
  String get tasksSortByPriority => 'Prioridad';

  @override
  String get taskStatusAll => 'Todos';

  @override
  String get taskStatusBlocked => 'Bloqueado';

  @override
  String get taskStatusDone => 'Completado';

  @override
  String get taskStatusGroomed => 'Preparado';

  @override
  String get taskStatusInProgress => 'En curso';

  @override
  String get taskStatusLabel => 'Estado:';

  @override
  String get taskStatusOnHold => 'En espera';

  @override
  String get taskStatusOpen => 'Abierto';

  @override
  String get taskStatusRejected => 'Rechazado';

  @override
  String get taskTitleEmpty => 'Sin título';

  @override
  String get taskTitlePrompt => 'Nombra esta tarea';

  @override
  String get taskUntitled => '(sin título)';

  @override
  String get thinkingDisclosureCopied => 'Razonamiento copiado';

  @override
  String get thinkingDisclosureCopy => 'Copiar razonamiento';

  @override
  String get thinkingDisclosureHide => 'Ocultar razonamiento';

  @override
  String get thinkingDisclosureShow => 'Mostrar razonamiento';

  @override
  String get thinkingDisclosureStateCollapsed => 'contraído';

  @override
  String get thinkingDisclosureStateExpanded => 'expandido';

  @override
  String get timeEntryItemEnd => 'Fin';

  @override
  String get timeEntryItemRunning => 'En curso';

  @override
  String get timeEntryItemStart => 'Inicio';

  @override
  String get timelineDayToday => 'Hoy';

  @override
  String get timelineDayYesterday => 'Ayer';

  @override
  String get timelineLoadOlder => 'Cargar anteriores';

  @override
  String get timelineRetryTranscription => 'Reintentar';

  @override
  String get timelineShowLess => 'Mostrar menos';

  @override
  String get timelineShowMore => 'Mostrar más';

  @override
  String get timelineTranscribing => 'Transcribiendo…';

  @override
  String get timelineTranscriptionFailed => 'Error en la transcripción';

  @override
  String get timelineTranscriptMissing => 'Sin transcribir';

  @override
  String timeTunnelAddToEvent(String title) {
    return 'Añadir a $title';
  }

  @override
  String timeTunnelAfter(String memory) {
    return 'Después: $memory';
  }

  @override
  String get timeTunnelAllMonths => 'Todos los meses';

  @override
  String get timeTunnelAllOfDay => 'Todo ese día';

  @override
  String timeTunnelAround(String title) {
    return 'En torno a $title';
  }

  @override
  String get timeTunnelBackToToday => 'Volver a hoy';

  @override
  String timeTunnelBefore(String memory) {
    return 'Antes: $memory';
  }

  @override
  String get timeTunnelBegins => 'Donde empieza';

  @override
  String get timeTunnelBiographer => 'Asistente de biografía';

  @override
  String get timeTunnelBiographerBusy => 'Un momento…';

  @override
  String get timeTunnelBiographerChanged =>
      'Algo cambió mientras tanto. Inténtalo de nuevo.';

  @override
  String get timeTunnelBiographerEmpty => '¿Qué debería ser distinto?';

  @override
  String get timeTunnelBiographerHint => 'Dilo con tus propias palabras';

  @override
  String get timeTunnelBiographerNoModel =>
      'Aún no hay un modelo de IA que usar. Elige un perfil predeterminado en los ajustes o escríbelo tú.';

  @override
  String get timeTunnelBiographerReady => 'Así podría quedar.';

  @override
  String get timeTunnelBiographerShorter => 'Hazlo más corto';

  @override
  String timeTunnelBiographerTitle(String month) {
    return 'Sobre $month';
  }

  @override
  String get timeTunnelBiographerWriteNow => 'Escríbelo ya';

  @override
  String timeTunnelChapter(String month) {
    return 'Tu $month';
  }

  @override
  String timeTunnelChapterChangedSince(String date) {
    return 'Confirmado el $date, cambiado desde entonces';
  }

  @override
  String get timeTunnelChapterConfirm => 'Confirmar';

  @override
  String timeTunnelChapterConfirmedOn(String date) {
    return 'Confirmado el $date';
  }

  @override
  String get timeTunnelChapterDeleteMessage =>
      'El texto y sus versiones anteriores se eliminan en todos los dispositivos. Tus notas y la conversación se quedan.';

  @override
  String get timeTunnelChapterDeleteTitle => '¿Eliminar este texto?';

  @override
  String get timeTunnelChapterEdit => 'Editar el texto';

  @override
  String get timeTunnelChapterGoOn => 'Seguir hablando';

  @override
  String timeTunnelChapterOffer(String month) {
    return '¿Cómo fue $month para ti? Cuéntamelo y te ayudo a resumirlo en unas frases.';
  }

  @override
  String get timeTunnelChapterTalk => 'Hablar de ello';

  @override
  String get timeTunnelChooseQuote => 'Elegir un pasaje';

  @override
  String get timeTunnelChooseQuoteHint =>
      'Toca las palabras que quieras volver a oír.';

  @override
  String timeTunnelChooseSpan(String shown) {
    return '$shown, elegir por dónde volar';
  }

  @override
  String get timeTunnelEmpty =>
      'Este año es todavía espacio oscuro y abierto. Los eventos que registres, el tiempo que dediques a un proyecto y los check-ins con personas lo iluminarán.';

  @override
  String get timeTunnelEventAround => 'Todo lo que lo rodea';

  @override
  String get timeTunnelEverything => 'Todo';

  @override
  String timeTunnelFirstEntry(String date) {
    return 'Primera entrada, $date';
  }

  @override
  String get timeTunnelFlight => 'Vuelo';

  @override
  String get timeTunnelFlyThrough => 'Volar por';

  @override
  String timeTunnelFlyThroughMonth(String month) {
    return 'Volar por $month';
  }

  @override
  String timeTunnelGoalAverage(String goal, String value) {
    return '$goal: media de $value';
  }

  @override
  String timeTunnelGoalPerDay(String goal, String value) {
    return '$goal: media de $value al día';
  }

  @override
  String timeTunnelGoalPerWeek(String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces esa semana',
      one: 'una vez esa semana',
    );
    return '$goal: $_temp0';
  }

  @override
  String get timeTunnelGoTo => 'Ir a';

  @override
  String timeTunnelGoToYear(String year) {
    return 'Ir a $year';
  }

  @override
  String get timeTunnelKeepQuiet => 'Mantener en silencio';

  @override
  String timeTunnelLightHint(String goal) {
    return '$goal: más cálido en sus buenas semanas';
  }

  @override
  String get timeTunnelLightTitle => 'Lo que ilumina el año';

  @override
  String get timeTunnelLoadError =>
      'No se pudo leer el año en este dispositivo.';

  @override
  String get timeTunnelMakeEvent => 'Convertir en evento';

  @override
  String get timeTunnelMattered => 'Esto importó';

  @override
  String timeTunnelMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recuerdos',
      one: 'Un recuerdo',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelMonthBannerCta => 'Mirar atrás';

  @override
  String timeTunnelMonthBannerHeadline(String month) {
    return 'Tu $month está listo.';
  }

  @override
  String timeTunnelMonthBannerSemanticLabel(String month) {
    return 'Banner sobre tu $month';
  }

  @override
  String get timeTunnelMonthEmpty => 'Sin recuerdos';

  @override
  String get timeTunnelMonthNoteFailed =>
      'No se pudo guardar la nota. Tus palabras siguen aquí.';

  @override
  String timeTunnelMonthNoteHint(String month) {
    return '¿Cómo fue $month?';
  }

  @override
  String get timeTunnelMonthNotes => 'Tus notas';

  @override
  String get timeTunnelMonthOthers => 'También este mes';

  @override
  String get timeTunnelMonths => 'Meses';

  @override
  String get timeTunnelMonthTime => 'En qué se fue el tiempo';

  @override
  String get timeTunnelNewerMemory => 'Recuerdo más reciente';

  @override
  String get timeTunnelNextMemory => 'Siguiente recuerdo';

  @override
  String get timeTunnelNothingTracked => 'Sin tiempo registrado';

  @override
  String get timeTunnelOlderMemory => 'Recuerdo más antiguo';

  @override
  String get timeTunnelOpenCheckIn => 'Abrir registro';

  @override
  String get timeTunnelOpenDay => 'Abrir día';

  @override
  String get timeTunnelOpenEvent => 'Abrir evento';

  @override
  String get timeTunnelOpenPerson => 'Abrir persona';

  @override
  String get timeTunnelOpenProject => 'Abrir proyecto';

  @override
  String get timeTunnelOpenReport => 'Abrir el informe';

  @override
  String get timeTunnelOurTime => 'Nuestro tiempo';

  @override
  String get timeTunnelOwnWords => 'Con tus propias palabras';

  @override
  String get timeTunnelPicturedPosts => 'Solo publicaciones con fotos o vídeos';

  @override
  String get timeTunnelPlay => 'Reproducir mi año';

  @override
  String get timeTunnelPlayRecording => 'Reproducir la grabación completa';

  @override
  String get timeTunnelQuieted =>
      'En silencio: queda como un punto de luz hasta que lo tocas.';

  @override
  String get timeTunnelQuietMemory => 'Recuerdo en silencio';

  @override
  String timeTunnelRailLabel(String year) {
    return 'Recuerdos de $year';
  }

  @override
  String get timeTunnelRemoveQuote => 'Quitar esta cita';

  @override
  String get timeTunnelReport => 'Informe';

  @override
  String get timeTunnelShowEverything => 'Mostrar todo';

  @override
  String get timeTunnelShowIn => 'Mostrar en el túnel del tiempo';

  @override
  String get timeTunnelShowPosts => 'Mostrar publicaciones de redes sociales';

  @override
  String get timeTunnelShowQuiet => 'Mostrar los recuerdos en silencio';

  @override
  String get timeTunnelShowQuietHint => 'Hasta que salgas del túnel';

  @override
  String get timeTunnelShowThatWeek => 'Mostrar toda esa semana';

  @override
  String get timeTunnelShowTime => 'Mostrar el tiempo registrado';

  @override
  String get timeTunnelShowTimeHint =>
      'Las horas de cada semana, junto a los recuerdos';

  @override
  String timeTunnelStepsPerDay(String steps) {
    return 'Media: $steps pasos al día';
  }

  @override
  String timeTunnelSummaryProjectDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Proyecto, $count días',
      one: 'Proyecto, un día',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryProjectWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Proyecto, $count semanas',
      one: 'Proyecto, una semana',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Viaje, $count días',
      one: 'Viaje, un día',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Viaje, $count semanas',
      one: 'Viaje, una semana',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelThatWeek => 'Esa semana';

  @override
  String get timeTunnelThisWeek => 'Esta semana';

  @override
  String get timeTunnelTick => 'Tic ligero';

  @override
  String get timeTunnelTickHint => 'Un toque breve por cada recuerdo que pasas';

  @override
  String get timeTunnelTitle => 'Túnel del tiempo';

  @override
  String get timeTunnelTogetherToday => 'Vuestra relación, hoy';

  @override
  String timeTunnelTracked(String time) {
    return '$time registradas';
  }

  @override
  String get timeTunnelTrailAll => 'Todo';

  @override
  String get timeTunnelViewOptions => 'Opciones de vista';

  @override
  String timeTunnelWeeksBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count semanas',
      one: 'Hace una semana',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelWith(String name) {
    return 'Con $name';
  }

  @override
  String timeTunnelYearsBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hace $count años',
      one: 'Hace un año',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelYourDay => 'Tu día';

  @override
  String tinyAsrModelSize(String size) {
    return '$size MB';
  }

  @override
  String get tinyAsrProviderDescription =>
      'Transcribe voz en este dispositivo sin servidor. Descarga los idiomas que hablas y selecciona uno en tu perfil de inferencia.';

  @override
  String get tinyAsrSearchHint => 'Buscar idiomas';

  @override
  String get transcriptCorrectionNotSaved =>
      'No se pudo guardar tu respuesta. Inténtalo de nuevo.';

  @override
  String transcriptCorrectionSemantics(String heard, String term) {
    return '$heard, corrección sugerida: $term';
  }

  @override
  String get transcriptCorrectionsHint =>
      'Tus palabras se quedan como están hasta que aceptes una corrección.';

  @override
  String get transcriptCorrectionsHintSummaryWaits =>
      'Tus palabras se quedan como están hasta que aceptes una corrección. El resumen espera tu respuesta.';

  @override
  String transcriptCorrectionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Se oyó bien todo esto?',
      many: '¿Se oyó bien todo esto?',
      one: '¿Se oyó bien esto?',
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
    return 'Descargar ($size)';
  }

  @override
  String ttsModelDownloadMessage(String size) {
    return 'La lectura en voz alta funciona en este dispositivo y necesita una única descarga del modelo de voz de $size. Se recomienda wifi.';
  }

  @override
  String get ttsModelDownloadTitle => '¿Descargar el modelo de voz?';

  @override
  String unifiedGoalsArchivedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Objetivos archivados · $count',
      one: 'Objetivo archivado · 1',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsEmptyInvitation =>
      'Cuéntale a tu coach qué quieres este año. De ahí sale un objetivo con un primer paso.';

  @override
  String get unifiedGoalStatusAchieved => 'Objetivo logrado';

  @override
  String get unifiedGoalStatusAtRisk => 'En riesgo';

  @override
  String get unifiedGoalStatusRecovering => 'Recuperando el ritmo';

  @override
  String unifiedGoalSummaryAllOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Los $count hábitos van por buen camino: hoy no hace falta nada.',
      one: 'Tu hábito va por buen camino: hoy no hace falta nada.',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalSummaryNoData =>
      'Aún no hay nada registrado. Registra un hábito o añade algo que seguir.';

  @override
  String unifiedGoalSummaryPartial(int onTrack, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$onTrack de $total hábitos van por buen camino',
      one: '$onTrack de 1 hábito va por buen camino',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsUngroupedHabitsHeader => 'Sin objetivo';

  @override
  String get unlinkButton => 'Desvincular';

  @override
  String unlinkTaskConfirmNamed(String title) {
    return '¿Desvincular «$title»? La tarea no se elimina.';
  }

  @override
  String get unlinkTaskFailedMessage =>
      'No se pudo desvincular la tarea. Inténtalo de nuevo.';

  @override
  String get unlinkTaskTitle => 'Desvincular tarea';

  @override
  String get videoCannotPlay => 'No se puede reproducir este vídeo.';

  @override
  String get videoExitFullScreen => 'Salir de pantalla completa';

  @override
  String get videoFullScreen => 'Pantalla completa';

  @override
  String get videoNotOnThisDevice =>
      'Este vídeo aún no está en este dispositivo. Si es demasiado grande para tu servidor de sincronización, se queda en el dispositivo donde lo añadiste.';

  @override
  String get videoPause => 'Pausar vídeo';

  @override
  String get videoPlay => 'Reproducir vídeo';

  @override
  String get videoStaysOnThisDevice =>
      'Demasiado grande para tu servidor de sincronización, así que este vídeo se queda en este dispositivo.';

  @override
  String get videoTimeline => 'Línea de tiempo del vídeo';

  @override
  String get viewMenuTitle => 'Vista';

  @override
  String get viewMenuZoomIn => 'Ampliar';

  @override
  String get viewMenuZoomOut => 'Reducir';

  @override
  String get viewMenuZoomReset => 'Tamaño real';

  @override
  String get voiceAutoSend => 'Enviar cuando termine de hablar';

  @override
  String get voiceNoteInboxDismiss => 'Dejar como nota';

  @override
  String get voiceNoteInboxKept => 'Quitada de esta lista';

  @override
  String get voiceNoteInboxKeptDescription =>
      'La grabación sigue en tu diario.';

  @override
  String get voiceNoteInboxMakeTask => 'Convertir en tarea';

  @override
  String get voiceNoteInboxMakeTaskFailed => 'No se pudo crear la tarea';

  @override
  String get voiceNoteInboxMakeTaskFailedDescription =>
      'La nota de voz sigue aquí.';

  @override
  String get voiceNoteInboxTitle => 'Notas de voz sin tarea';

  @override
  String get voiceNoteInboxUntitled => 'Aún sin transcribir';

  @override
  String get whatsNewBadgeNew => 'NUEVO';

  @override
  String get whatsNewDoneButton => 'Listo';

  @override
  String get whatsNewSkipButton => 'Omitir';

  @override
  String get yearInSpaceTitle => 'Año en el espacio';

  @override
  String get yearInSpaceUnavailable =>
      'El año en el espacio necesita gráficos 3D, que no se han iniciado en este dispositivo.';
}
