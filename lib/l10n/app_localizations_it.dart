// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get activeLabel => 'Attivo';

  @override
  String get addActionAddEvent => 'Aggiungi un evento';

  @override
  String get addActionAddEventHint => 'Crea un evento e lo apre.';

  @override
  String get addActionAddImageFromClipboard => 'Incolla un\'immagine';

  @override
  String get addActionAddImageFromClipboardHint =>
      'Allega l\'immagine dagli appunti.';

  @override
  String get addActionAddScreenshot => 'Cattura uno screenshot';

  @override
  String get addActionAddScreenshotHint =>
      'Chiude questo pannello e poi cattura lo schermo.';

  @override
  String get addActionAddTask => 'Attività';

  @override
  String get addActionAddTimer => 'Cronometro';

  @override
  String get addActionAddTimeRecording => 'Registrazione del tempo';

  @override
  String get addActionCreateLinkedTask => 'Collega una nuova attività';

  @override
  String get addActionCreateLinkedTaskHint =>
      'Crea e apre una nuova attività collegata a questa.';

  @override
  String get addActionCreateTask => 'Aggiungi un\'attività';

  @override
  String get addActionCreateTaskHint => 'Crea una nuova attività e la apre.';

  @override
  String get addActionImportImage => 'Importa un\'immagine';

  @override
  String get addActionImportImageHint =>
      'Apre la galleria o il selettore di file.';

  @override
  String get addActionImportVideo => 'Importa un video';

  @override
  String get addActionPasteImageFailed =>
      'Impossibile incollare un\'immagine dagli appunti';

  @override
  String get addActionStartTimer => 'Avvia un timer';

  @override
  String get addActionStartTimerHint => 'Inizia subito a tracciare il tempo.';

  @override
  String get addHabitCommentLabel => 'Commento';

  @override
  String get addHabitDateLabel => 'Completata il';

  @override
  String get addLinkedEntryLabel => 'Aggiungi voce collegata';

  @override
  String get addMeasurementCommentLabel => 'Commento';

  @override
  String get addMeasurementDateLabel => 'Osservato a';

  @override
  String get addMeasurementSaveButton => 'Salva';

  @override
  String get addToDictionary => 'Aggiungi al dizionario';

  @override
  String get addToDictionaryDuplicate => 'Il termine esiste già nel dizionario';

  @override
  String get addToDictionarySaveFailed =>
      'Non riuscito a salvare il dizionario';

  @override
  String get addToDictionarySuccess => 'Termine aggiunto al dizionario';

  @override
  String get addToDictionaryTooLong =>
      'Termine troppo lungo (max 50 caratteri)';

  @override
  String agentABComparisonChoose(String option) {
    return 'Scegli $option';
  }

  @override
  String agentABComparisonOption(String option) {
    return 'Opzione $option';
  }

  @override
  String agentABComparisonPrefer(String option) {
    return 'Preferisco Opzione $option';
  }

  @override
  String get agentBinaryChoiceNo => 'No';

  @override
  String get agentBinaryChoiceYes => 'Sì';

  @override
  String agentCardListenMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get agentCardSkipNextUpdate => 'Salta il prossimo aggiornamento';

  @override
  String agentCardSummaryAge(String age) {
    return 'Riassunto aggiornato $age';
  }

  @override
  String get agentCardUpdate => 'Aggiorna';

  @override
  String get agentCategoryRatingsScaleMax => 'Fissare prima';

  @override
  String get agentCategoryRatingsScaleMin => 'Lascia stare';

  @override
  String agentCategoryRatingsStarLabel(int starIndex, int totalStars) {
    return '$starIndex delle stelle $totalStars';
  }

  @override
  String get agentCategoryRatingsSubmit => 'Utilizzare queste priorità';

  @override
  String get agentCategoryRatingsSubtitle =>
      'Quanto è importante che fissi ciascuno di questi? 1 significa lasciarlo da solo, 5 significa risolverlo prima.';

  @override
  String get agentCategoryRatingsTitle => 'Aiutami a Prioritize';

  @override
  String agentChatFailedOutOfCredit(String message) {
    return 'Il credito del tuo account presso il provider di IA è esaurito: $message';
  }

  @override
  String agentChatFailedProviderSaid(String message) {
    return 'Il tuo provider di IA ha risposto: $message';
  }

  @override
  String agentControlsActionError(String error) {
    return 'Azione fallita: $error';
  }

  @override
  String get agentControlsDeleteButton => 'Eliminare permanentemente';

  @override
  String get agentControlsDeleteDialogContent =>
      'Questo cancellerà definitivamente tutti i dati per questo agente, tra cui la sua storia, i suoi rapporti e le sue osservazioni.';

  @override
  String get agentControlsDeleteDialogTitle => 'Eliminare l\'agente?';

  @override
  String get agentControlsDestroyButton => 'Distruggere';

  @override
  String get agentControlsDestroyDialogContent =>
      'Questo disattiva definitivamente l\'agente, la sua storia sarà preservata per l\'audit.';

  @override
  String get agentControlsDestroyDialogTitle => 'Agente di distruzione?';

  @override
  String get agentControlsDestroyedMessage =>
      'Questo agente e\' stato distrutto.';

  @override
  String get agentControlsPauseButton => 'Pausa';

  @override
  String get agentControlsReanalyzeButton => 'Rianalizzare';

  @override
  String get agentControlsResumeButton => 'Riprendi';

  @override
  String get agentConversationEmpty => 'Ancora nessuna conversazione.';

  @override
  String get agentConversationLiveBanner =>
      'L’agente sta ancora lavorando a questa conversazione. Se lo fermi, i messaggi già salvati restano e la risposta in corso viene scartata.';

  @override
  String get agentConversationStopped => 'Fermata';

  @override
  String agentConversationThreadSummary(
    int messageCount,
    int toolCallCount,
    String shortId,
  ) {
    return '$messageCount messaggi, $toolCallCount chiamate strumento · $shortId';
  }

  @override
  String agentConversationTokenCount(String tokenCount) {
    return 'Token $tokenCount';
  }

  @override
  String get agentDefaultProfileLabel => 'Profilo di inferenza predefinito';

  @override
  String agentDetailErrorLoading(String error) {
    return 'Agente di caricamento di errore: $error';
  }

  @override
  String get agentDetailNotFound => 'Agente non trovato.';

  @override
  String get agentDetailUnexpectedType => 'Tipo di entità inaspettata.';

  @override
  String get agentEvolutionApprovalRate => 'Tasso di approssimazione';

  @override
  String get agentEvolutionChartMttrTrend => 'Andamento MTTR';

  @override
  String get agentEvolutionChartSuccessRateTrend => 'Tendenza di successo';

  @override
  String get agentEvolutionChartVersionPerformance => 'Per la versione';

  @override
  String get agentEvolutionChartWakeHistory => 'Cronologia dei risvegli';

  @override
  String get agentEvolutionChatPlaceholder =>
      'Condividi feedback o chiedi informazioni sulle prestazioni...';

  @override
  String get agentEvolutionCurrentDirectives => 'Direttive attuali';

  @override
  String get agentEvolutionHistoryTitle => 'Storia dell\'evoluzione';

  @override
  String get agentEvolutionMetricActive => 'Attivo';

  @override
  String get agentEvolutionMetricAvgDuration => 'Durata Avg';

  @override
  String get agentEvolutionMetricFailures => 'Fallimenti';

  @override
  String get agentEvolutionMetricSuccess => 'Successo';

  @override
  String get agentEvolutionMetricWakes => 'Risvegli';

  @override
  String get agentEvolutionNoSessions => 'Nessuna sessione di evoluzione';

  @override
  String get agentEvolutionNoteRecorded => 'Nota Registrata';

  @override
  String get agentEvolutionProposalApprovalFailed =>
      'Approvazione fallito — si prega di riprovare';

  @override
  String get agentEvolutionProposalRationale => 'Motivazione';

  @override
  String get agentEvolutionProposalRejected =>
      'Proposta respinta — continua la conversazione';

  @override
  String get agentEvolutionProposalTitle => 'Variazioni proposte';

  @override
  String get agentEvolutionProposedDirectives => 'Direttive proposte';

  @override
  String get agentEvolutionSessionAbandoned =>
      'Sessione terminata senza modifiche';

  @override
  String agentEvolutionSessionCompleted(int version) {
    return 'Sessione completata — versione $version creata';
  }

  @override
  String get agentEvolutionSessionCount => 'Sessioni';

  @override
  String get agentEvolutionSessionError =>
      'Non è riuscito a iniziare la sessione di evoluzione';

  @override
  String agentEvolutionSessionProgress(int sessionNumber, int totalSessions) {
    return 'Sessione $sessionNumber di $totalSessions';
  }

  @override
  String get agentEvolutionSessionStarting =>
      'Avvio della sessione di evoluzione...';

  @override
  String agentEvolutionSessionTitle(int sessionNumber) {
    return 'Evoluzione #$sessionNumber';
  }

  @override
  String agentEvolutionSoulCurrentField(String field) {
    return 'Corrente — $field';
  }

  @override
  String agentEvolutionSoulProposedField(String field) {
    return 'Proposta — $field';
  }

  @override
  String get agentEvolutionStatusAbandoned => 'Abbandonati';

  @override
  String get agentEvolutionStatusActive => 'Attivo';

  @override
  String get agentEvolutionStatusCompleted => 'Completo';

  @override
  String get agentEvolutionTimelineFeedbackLabel => 'Riscontro';

  @override
  String get agentEvolutionVersionProposed => 'Proposta della Commissione';

  @override
  String get agentFeedbackCategoryAccuracy => 'Accuratezza';

  @override
  String get agentFeedbackCategoryBreakdownTitle =>
      'Ripartizione della categoria';

  @override
  String get agentFeedbackCategoryCommunication => 'Comunicazione';

  @override
  String get agentFeedbackCategoryGeneral => 'Generale';

  @override
  String get agentFeedbackCategoryPrioritization => 'Priorizzazione';

  @override
  String get agentFeedbackCategoryTimeliness => 'Temporaneità';

  @override
  String get agentFeedbackCategoryTooling => 'Attrezzi';

  @override
  String get agentFeedbackClassificationTitle => 'Classificazione Feedback';

  @override
  String get agentFeedbackExcellenceTitle => 'Note di eccellenza';

  @override
  String get agentFeedbackGrievancesTitle => 'Grievanze';

  @override
  String get agentFeedbackHighPriorityTitle => 'Feedback ad alta qualità';

  @override
  String agentFeedbackItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli',
      one: '1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get agentFeedbackSourceDecision => 'Decisione della Commissione';

  @override
  String get agentFeedbackSourceMetric => 'Metrico';

  @override
  String get agentFeedbackSourceObservation => 'Osservazione';

  @override
  String get agentFeedbackSourceRating => 'Valutazione';

  @override
  String get agentFormSectionTitle => 'Il tuo agente';

  @override
  String get agentInstancesEmptyFiltered =>
      'Nessuna istanza corrisponde ai tuoi filtri.';

  @override
  String get agentInstancesFilterClearAll => 'Cancella tutto';

  @override
  String get agentInstancesFilterClearSection => 'Cancella';

  @override
  String get agentInstancesFilterSectionSoul => 'Anima';

  @override
  String get agentInstancesFilterSectionStatus => 'Stato';

  @override
  String get agentInstancesFilterSectionType => 'Tipologia';

  @override
  String agentInstancesGroupActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attivi',
      one: '1 attivo',
    );
    return '$_temp0';
  }

  @override
  String get agentInstancesGroupBySoul => 'Animazione';

  @override
  String get agentInstancesGroupByStatus => 'Stato';

  @override
  String get agentInstancesGroupByType => 'Tipologia';

  @override
  String get agentInstancesKindEvolution => 'Evoluzione';

  @override
  String get agentInstancesKindTaskAgent => 'Agente di servizio';

  @override
  String get agentInstancesPageTitle => 'Casi dell\'agente';

  @override
  String agentInstancesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count istanze',
      one: '1 istanza',
    );
    return '$_temp0';
  }

  @override
  String agentInstancesResultCountFiltered(int filtered, int total) {
    return '$filtered di $total';
  }

  @override
  String get agentInstancesSearchClear => 'Cancella la ricerca';

  @override
  String get agentInstancesSearchPlaceholder => 'Le istanze di ricerca...';

  @override
  String get agentInstancesSortName => 'Nome';

  @override
  String get agentInstancesSortOldest => 'Meno recenti';

  @override
  String get agentInstancesSortRecent => 'Recenti';

  @override
  String get agentInstancesTitle => 'Casi';

  @override
  String get agentInstancesToolbarFilters => 'Filtri';

  @override
  String get agentInstancesToolbarGroupBy => 'Gruppo';

  @override
  String get agentInstancesUnassignedSoul => 'Non firmata';

  @override
  String get agentKnowledgeConfirm => 'Conferma';

  @override
  String get agentKnowledgeEdit => 'Modifica';

  @override
  String get agentKnowledgeEditCancel => 'Annulla';

  @override
  String get agentKnowledgeEditHookHint => 'Riepilogo in una riga';

  @override
  String get agentKnowledgeEditSave => 'Salva';

  @override
  String get agentKnowledgeEditStatementHint => 'Cosa dovrei ricordare?';

  @override
  String get agentKnowledgeEditTitle => 'Modifica ciò che ricordo';

  @override
  String get agentKnowledgeEmpty =>
      'Ancora niente: ricorderò quello che mi dici.';

  @override
  String get agentKnowledgeFactOptions => 'Opzioni per questo fatto';

  @override
  String get agentKnowledgeLoadError =>
      'Impossibile caricare quello che ho imparato.';

  @override
  String get agentKnowledgeProposedHeader => 'Ho capito bene?';

  @override
  String get agentKnowledgeRetract => 'Dimentica';

  @override
  String get agentKnowledgeRetry => 'Riprova';

  @override
  String get agentKnowledgeSaveFailed => 'Non è stato salvato. Riprova.';

  @override
  String get agentKnowledgeStale => 'È ancora vero?';

  @override
  String get agentKnowledgeStillTrueYes => 'Sì';

  @override
  String get agentKnowledgeTitle => 'Quello che ho imparato';

  @override
  String get agentLifecycleActive => 'Attivo';

  @override
  String get agentLifecycleCreated => 'Creato';

  @override
  String get agentLifecycleDestroyed => 'Distrutto';

  @override
  String get agentLifecycleDormant => 'Inattivo';

  @override
  String get agentMessageKindAction => 'Azione';

  @override
  String get agentMessageKindMilestone => 'Traguardo';

  @override
  String get agentMessageKindObservation => 'Osservazione';

  @override
  String get agentMessageKindRetraction => 'Retrazione';

  @override
  String get agentMessageKindSummary => 'Sintesi';

  @override
  String get agentMessageKindSystem => 'Sistema';

  @override
  String get agentMessageKindSystemPrompt => 'Prompt di sistema';

  @override
  String get agentMessageKindThought => 'Pensiero';

  @override
  String get agentMessageKindToolResult => 'Risultato dello strumento';

  @override
  String get agentMessageKindUser => 'Utente';

  @override
  String get agentMessagePayloadEmpty => '(senza contenuto)';

  @override
  String get agentMessagesEmpty => 'Nessun messaggio.';

  @override
  String agentMessagesErrorLoading(String error) {
    return 'Non caricare messaggi: $error';
  }

  @override
  String get agentObservationsEmpty =>
      'Non sono ancora state osservate osservazioni.';

  @override
  String get agentPendingWakesDeleteTooltip => 'Rimuovi risveglio';

  @override
  String get agentPendingWakesEmptyFiltered =>
      'Nessun risveglio corrisponde ai tuoi filtri.';

  @override
  String get agentPendingWakesFilterSectionType => 'Tipologia';

  @override
  String get agentPendingWakesGroupByType => 'Tipologia';

  @override
  String get agentPendingWakesPendingLabel => 'In sospeso';

  @override
  String agentPendingWakesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count risvegli',
      one: '1 risveglio',
    );
    return '$_temp0';
  }

  @override
  String agentPendingWakesRunningHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In esecuzione ora ($count)',
      one: 'In esecuzione ora',
    );
    return '$_temp0';
  }

  @override
  String get agentPendingWakesScheduledLabel => 'Programmato';

  @override
  String get agentPendingWakesSearchPlaceholder => 'Cerca risvegli…';

  @override
  String get agentPendingWakesSortDueLatest => 'Scadenza più lontana';

  @override
  String get agentPendingWakesSortDueSoonest => 'Scadenza più vicina';

  @override
  String get agentPendingWakesTitle => 'Cicli di risveglio';

  @override
  String get agentReportHistoryBadge => 'Relazione';

  @override
  String get agentReportHistoryEmpty => 'Non ci sono ancora istantanee.';

  @override
  String get agentReportHistoryError =>
      'Si è verificato un errore durante il caricamento della cronologia del rapporto.';

  @override
  String get agentReportNone => 'Nessun rapporto disponibile ancora.';

  @override
  String get agentRitualContinueAction => 'Continua il 1-on-1';

  @override
  String get agentRitualOpeningHint =>
      'Sta leggendo cosa è successo dalla vostra ultima conversazione…';

  @override
  String get agentRitualReviewAction => 'Avvia 1-on-1';

  @override
  String get agentRitualReviewNegativeSignals => 'Negativo';

  @override
  String get agentRitualReviewNeutralSignals => 'Neutrale';

  @override
  String get agentRitualReviewNoFeedback =>
      'Nessun segnale di feedback in questa finestra';

  @override
  String get agentRitualReviewNoNegativeSignals =>
      'Nessun segnale di feedback negativo in questa scheda';

  @override
  String get agentRitualReviewNoNeutralSignals =>
      'Nessun segnale di feedback neutro in questa scheda';

  @override
  String get agentRitualReviewNoPositiveSignals =>
      'Nessun segnale di feedback positivo in questa scheda';

  @override
  String get agentRitualReviewPositiveSignals => 'Positivo';

  @override
  String get agentRitualReviewProposalSection => 'Proposta attuale';

  @override
  String get agentRitualReviewSessionHistory => '1-on-1 precedenti';

  @override
  String get agentRitualReviewTitle => '1 su 1';

  @override
  String get agentRitualSinceLastHeading => 'Dalla nostra ultima conversazione';

  @override
  String get agentRitualStartHeading => 'Avvia un 1-on-1';

  @override
  String get agentRitualSummaryApprovedChangesHeading => 'Modifiche approvate';

  @override
  String get agentRitualSummaryConversationHeading => 'Conversazione';

  @override
  String get agentRitualSummaryRecapHeading => 'Riepilogo sessione';

  @override
  String get agentRitualSummaryRoleAssistant => 'Agente';

  @override
  String get agentRitualSummaryRoleUser => 'Tu sei';

  @override
  String get agentRitualSummaryStartHint =>
      'Rivedi cosa ti ha dato fastidio, cosa ha funzionato e cosa dovrebbe cambiare.';

  @override
  String get agentRitualSummaryTokensSinceLast => 'Tokens dall\'ultimo 1-on-1';

  @override
  String get agentRitualSummaryWakeHistory30Days =>
      'Attività dei risvegli (ultimi 30 giorni)';

  @override
  String get agentRitualSummaryWakesSinceLast => 'Risvegli dall\'ultimo 1-on-1';

  @override
  String get agentRitualTypingSemantics =>
      'L\'agente sta scrivendo una risposta';

  @override
  String agentRitualWakesSinceLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count risvegli dal vostro ultimo 1-on-1',
      one: '1 risveglio dal vostro ultimo 1-on-1',
    );
    return '$_temp0';
  }

  @override
  String get agentRunningIndicator => 'Esecuzione';

  @override
  String get agentSessionProgressTitle => 'Progressi di sessione';

  @override
  String get agentSettingsSubtitle => 'Modelli, istanze e monitoraggio';

  @override
  String get agentSettingsTitle => 'Agenti';

  @override
  String get agentSoulAntiSycophancyLabel => 'Politica anti-sicofanzia';

  @override
  String get agentSoulAssignedTemplatesTitle => 'Modelli assegnati';

  @override
  String get agentSoulAssignmentLabel => 'Anima';

  @override
  String get agentSoulCoachingStyleLabel => 'Stile di coaching';

  @override
  String get agentSoulCreatedSuccess => 'L\'anima creata';

  @override
  String get agentSoulCreateTitle => 'Creare l\'anima';

  @override
  String get agentSoulDeleteConfirmBody =>
      'Questo rimuoverà l\'anima e tutte le sue versioni.';

  @override
  String get agentSoulDeleteConfirmTitle => 'Eliminare l\'anima';

  @override
  String get agentSoulDetailTitle => 'Dettaglio dell\'anima';

  @override
  String get agentSoulDisplayNameLabel => 'Nome';

  @override
  String get agentSoulEvolutionHistoryTitle =>
      'Storia dell\'evoluzione dell\'anima';

  @override
  String get agentSoulEvolutionNoSessions =>
      'Nessuna sessione di evoluzione dell\'anima';

  @override
  String get agentSoulFieldAntiSycophancy => 'Anti-sicofanzia';

  @override
  String get agentSoulFieldCoachingStyle => 'Stile di coaching';

  @override
  String get agentSoulFieldToneBounds => 'Bordi di tono';

  @override
  String get agentSoulFieldVoice => 'Voce';

  @override
  String get agentSoulInfoTab => 'Informazioni';

  @override
  String get agentSoulNoneAssigned => 'Nessuna anima assegnata';

  @override
  String get agentSoulNotFound => 'L\'anima non trovata';

  @override
  String get agentSoulProposalSubtitle => 'Cambiamenti di personalità proposti';

  @override
  String get agentSoulProposalTitle => 'Proposta di personalità dell\'anima';

  @override
  String get agentSoulReviewStartAction =>
      'Iniziare la recensione della personalità';

  @override
  String get agentSoulReviewStartHint =>
      'Inizia una sessione focalizzata sulla personalità per rivedere il feedback e evolvere la voce, il tono, lo stile di coaching e la direttività.';

  @override
  String agentSoulReviewTemplateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelli che condividono questa anima',
      one: '1 modello che condivide l\'anima',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulReviewTitle => 'Anima 1-on-1';

  @override
  String get agentSoulRollbackAction => 'Torna indietro a questa versione';

  @override
  String agentSoulRollbackConfirm(int version) {
    return 'Ripiegare alla versione $version? Tutti i modelli che utilizzano questa anima raccoglieranno il cambiamento.';
  }

  @override
  String get agentSoulSelectTitle => 'Selezionare l\'anima';

  @override
  String get agentSoulsEmptyFiltered =>
      'Nessuna anima corrisponde ai tuoi filtri.';

  @override
  String get agentSoulSettingsTab => 'Impostazioni';

  @override
  String agentSoulsResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anime',
      one: '1 anima',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulsSearchPlaceholder => 'Cerca anime...';

  @override
  String get agentSoulsTitle => 'Le anime';

  @override
  String get agentSoulToneBoundsLabel => 'Limiti di tono';

  @override
  String get agentSoulVersionHistoryTitle => 'Storia della versione';

  @override
  String agentSoulVersionLabel(int version) {
    return 'Versione $version';
  }

  @override
  String get agentSoulVersionSaved => 'Nuova versione anima salvata';

  @override
  String get agentSoulVoiceDirectiveLabel => 'Direttiva della voce';

  @override
  String get agentsPageEmpty =>
      'Ancora nessun agente obiettivo. Creane uno e seguirà i tuoi progressi in silenzio.';

  @override
  String get agentsPageLoadFailed =>
      'Impossibile caricare i tuoi agenti al momento.';

  @override
  String get agentStateConsecutiveFailures => 'Fallimenti consecutivi';

  @override
  String agentStateErrorLoading(String error) {
    return 'Non caricato stato: $error';
  }

  @override
  String get agentStateHeading => 'Informazioni sullo stato';

  @override
  String get agentStateLastWake => 'Ultimo risveglio';

  @override
  String get agentStateNextWake => 'Prossimo risveglio';

  @override
  String get agentStateRevision => 'Revisione';

  @override
  String get agentStateSleepingUntil => 'Dormire fino a quando';

  @override
  String get agentStateWakeCount => 'Numero di risvegli';

  @override
  String get agentStopWakeStopping => 'Arresto in corso…';

  @override
  String get agentStopWakeTooltip => 'Ferma l’inferenza in corso';

  @override
  String get agentSuggestionTimeEntryUpdateCurrent => 'Corrente';

  @override
  String get agentSuggestionTimeEntryUpdateNoChange => '(invariato)';

  @override
  String get agentSuggestionTimeEntryUpdateProposed => 'Proposta';

  @override
  String get agentSuggestionTimeEntryUpdateUnavailable =>
      'Articolo originale non disponibile';

  @override
  String agentSummaryAddItem(Object title) {
    return 'Aggiungi: \"$title\"';
  }

  @override
  String agentSummaryArchiveItem(Object title) {
    return 'Archivia: \"$title\"';
  }

  @override
  String agentSummaryAssignLabel(String label) {
    return 'Assegna etichetta: «$label»';
  }

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Riassumi la registrazione del $date nel contesto dell’attività';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Riassumi la registrazione del $date nel contesto dell’evento';
  }

  @override
  String agentSummaryBackfillImageAnalysis(Object date) {
    return 'Esegui l’analisi dell’immagine nel contesto dell’attività per l’immagine del $date';
  }

  @override
  String agentSummaryBackfillImageAnalysisEvent(Object date) {
    return 'Esegui l’analisi dell’immagine nel contesto dell’evento per l’immagine del $date';
  }

  @override
  String agentSummaryBackfillTranscription(Object date) {
    return 'Esegui il riconoscimento vocale nel contesto dell’attività per la registrazione del $date';
  }

  @override
  String agentSummaryBackfillTranscriptionEvent(Object date) {
    return 'Esegui il riconoscimento vocale nel contesto dell’evento per la registrazione del $date';
  }

  @override
  String agentSummaryCheckItem(Object title) {
    return 'Segna: \"$title\"';
  }

  @override
  String agentSummaryCreateDocument(String title) {
    return 'Crea il documento \"$title\"';
  }

  @override
  String agentSummaryCreateFollowUp(Object title) {
    return 'Crea attività di follow-up: \"$title\"';
  }

  @override
  String agentSummaryCreateFollowUpRelated(Object title, Object relation) {
    return 'Crea attività di follow-up: \"$title\" — $relation';
  }

  @override
  String agentSummaryCreateProject(Object project) {
    return 'Crea il progetto \"$project\" e sposta lì l\'attività';
  }

  @override
  String agentSummaryCreateTask(Object title) {
    return 'Crea attività: $title';
  }

  @override
  String agentSummaryDocumentVersion(String title) {
    return 'Nuova versione di \"$title\"';
  }

  @override
  String agentSummaryFollowUpTask(Object title) {
    return 'Attività di follow-up: $title';
  }

  @override
  String agentSummaryGoalRevisionCadence(String value) {
    return 'Cambia la cadenza a $value';
  }

  @override
  String agentSummaryGoalRevisionPeriod(String value) {
    return 'Cambia il periodo a $value';
  }

  @override
  String agentSummaryGoalRevisionScope(String value) {
    return 'si applica a $value';
  }

  @override
  String agentSummaryGoalRevisionTarget(String value) {
    return 'Cambia l\'obiettivo a $value';
  }

  @override
  String agentSummaryLinkPullRequest(String number, String title) {
    return 'Collega la pull request #$number \"$title\"';
  }

  @override
  String agentSummaryMigrateItem(Object title) {
    return 'Sposta nell’attività di follow-up: \"$title\"';
  }

  @override
  String get agentSummaryRecommendNextSteps => 'Consiglia i passi successivi';

  @override
  String agentSummaryRecommendNextStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Consiglia $count passi successivi',
      one: 'Consiglia 1 passo successivo',
    );
    return '$_temp0';
  }

  @override
  String agentSummaryRestoreItem(Object title) {
    return 'Ripristina: \"$title\"';
  }

  @override
  String agentSummaryReviseTimeEntryText(Object summary) {
    return 'Rivedi il testo della voce di tempo: \"$summary\"';
  }

  @override
  String agentSummarySetDueDate(Object date) {
    return 'Imposta la scadenza al $date';
  }

  @override
  String agentSummarySetEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Imposta la stima su $minutes minuti',
      one: 'Imposta la stima su 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String agentSummarySetLanguage(Object language) {
    return 'Imposta la lingua su \"$language\"';
  }

  @override
  String agentSummarySetPriority(Object priority) {
    return 'Imposta la priorità su $priority';
  }

  @override
  String agentSummarySetProject(Object project) {
    return 'Sposta nel progetto \"$project\"';
  }

  @override
  String agentSummarySetStatus(Object status) {
    return 'Imposta lo stato su $status';
  }

  @override
  String agentSummarySetTitle(Object title) {
    return 'Imposta il titolo su \"$title\"';
  }

  @override
  String agentSummarySuggestEventTime(String range) {
    return 'Imposta l\'orario dell\'evento: $range';
  }

  @override
  String get agentSummarySuggestFollowUpTask =>
      'Proponi un’attività di follow-up';

  @override
  String get agentSummarySuggestNote => 'Aggiungi questa nota all\'evento';

  @override
  String agentSummarySuggestPerson(Object name) {
    return '$name c\'era';
  }

  @override
  String get agentSummarySuggestPersonUnnamed => 'Qualcuno c\'era';

  @override
  String agentSummaryTimeEntry(Object range, Object summary) {
    return 'Voce di tempo $range: \"$summary\"';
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
    return 'dalle $start';
  }

  @override
  String agentSummaryTimeRangeUntil(Object end) {
    return 'fino alle $end';
  }

  @override
  String agentSummaryUncheckItem(Object title) {
    return 'Deseleziona: \"$title\"';
  }

  @override
  String agentSummaryUpdateItem(Object title) {
    return 'Modifica: \"$title\"';
  }

  @override
  String agentSummaryUpdateProjectStatus(Object status) {
    return 'Imposta lo stato del progetto su $status';
  }

  @override
  String get agentSummaryUpdateTimeEntry => 'Aggiorna la voce di tempo';

  @override
  String agentSummaryUpdateTimeEntryRange(Object range) {
    return 'Aggiorna la voce di tempo $range';
  }

  @override
  String agentSummaryUpdateTimeEntryRangeText(Object range, Object summary) {
    return 'Aggiorna la voce di tempo $range: \"$summary\"';
  }

  @override
  String get agentTabActivity => 'Attività';

  @override
  String get agentTabConversations => 'Conversazioni';

  @override
  String get agentTabObservations => 'Osservazioni';

  @override
  String get agentTabReports => 'Rapporti';

  @override
  String get agentTabStats => 'Statistiche';

  @override
  String get agentTemplateAggregateTokenUsageHeading =>
      'Uso del token aggregato';

  @override
  String get agentTemplateAssignedLabel => 'Modello';

  @override
  String get agentTemplateCreatedSuccess => 'Template creato';

  @override
  String get agentTemplateCreateTitle => 'Crea un modello';

  @override
  String get agentTemplateDeleteConfirm =>
      'Eliminare questo modello? Questo non può essere annullato.';

  @override
  String get agentTemplateDeleteHasInstances =>
      'Non è possibile eliminare: gli agenti attivi utilizzano questo modello.';

  @override
  String get agentTemplateDisplayNameLabel => 'Nome';

  @override
  String get agentTemplateEditTitle => 'Modifica modello';

  @override
  String get agentTemplateEvolutionTab => 'Evoluzione';

  @override
  String get agentTemplateEvolveApprove => 'Approva e salva';

  @override
  String get agentTemplateEvolveReject => 'Rifiuti';

  @override
  String get agentTemplateGeneralDirectiveHint =>
      'Definire la personalità, gli strumenti, gli obiettivi e lo stile di interazione dell\'agente...';

  @override
  String get agentTemplateGeneralDirectiveLabel => 'Direttiva generale';

  @override
  String get agentTemplateInstanceBreakdownHeading =>
      'Ripartizione per instance';

  @override
  String agentTemplateInstanceLastActive(String date) {
    return 'Ultimo risveglio: $date';
  }

  @override
  String get agentTemplateInstanceNeverActive => 'Mai risvegliata';

  @override
  String get agentTemplateInstanceOpenTask => 'Apri attività';

  @override
  String get agentTemplateInstancesEmpty => 'Nessuna istanza per ora.';

  @override
  String get agentTemplateInstancesHeading => 'Istanze';

  @override
  String agentTemplateInstanceStarted(String date) {
    return 'Avviata il $date';
  }

  @override
  String get agentTemplateKindDayAgent => 'Agente del giorno';

  @override
  String get agentTemplateKindEventAgent => 'Agente eventi';

  @override
  String get agentTemplateKindImprover => 'Miglioramento dei modelli';

  @override
  String get agentTemplateKindProjectAgent => 'Agente di progetto';

  @override
  String get agentTemplateKindTaskAgent => 'Agente di servizio';

  @override
  String get agentTemplateMetricsTotalWakes => 'Risvegli totali';

  @override
  String get agentTemplateNoneAssigned => 'Nessun modello assegnato';

  @override
  String get agentTemplateNoTemplates =>
      'Non sono disponibili modelli. Crea uno in Impostazioni prima.';

  @override
  String get agentTemplateNotFound => 'Template non trovato';

  @override
  String get agentTemplateNoVersions => 'Nessuna versione';

  @override
  String get agentTemplateReportDirectiveHint =>
      'Definire la struttura del rapporto, le sezioni richieste e le regole di formattazione...';

  @override
  String get agentTemplateReportDirectiveLabel => 'Direttiva del report';

  @override
  String get agentTemplateReportsEmpty => 'Non ci sono ancora rapporti.';

  @override
  String get agentTemplateReportsTab => 'Rapporti';

  @override
  String get agentTemplateRollbackAction => 'Torna indietro a questa versione';

  @override
  String agentTemplateRollbackConfirm(int version) {
    return 'Vuoi tornare alla versione $version? L\'agente userà questa versione al suo prossimo risveglio.';
  }

  @override
  String get agentTemplateSaveNewVersion => 'Salva';

  @override
  String get agentTemplateSelectTitle => 'Seleziona il modello';

  @override
  String get agentTemplatesEmptyFiltered =>
      'Nessun modello corrisponde ai tuoi filtri.';

  @override
  String get agentTemplateSettingsTab => 'Impostazioni';

  @override
  String get agentTemplatesFilterSectionKind => 'Tipo';

  @override
  String get agentTemplatesGroupByKind => 'Tipo...';

  @override
  String get agentTemplatesGroupNone => 'Tutti';

  @override
  String agentTemplatesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelli',
      one: '1 modello',
    );
    return '$_temp0';
  }

  @override
  String get agentTemplatesSearchPlaceholder => 'Modelli di ricerca...';

  @override
  String get agentTemplateStatsTab => 'Statistiche';

  @override
  String get agentTemplateStatusActive => 'Attivo';

  @override
  String get agentTemplateStatusArchived => 'Archivio';

  @override
  String get agentTemplatesTitle => 'Modelli dell\'agente';

  @override
  String get agentTemplateSwitchHint =>
      'Per usare un modello diverso, distruggere questo agente e crearne uno nuovo.';

  @override
  String get agentTemplateVersionHistoryTitle => 'Storia della versione';

  @override
  String agentTemplateVersionLabel(int version) {
    return 'Versione $version';
  }

  @override
  String get agentTemplateVersionSaved => 'Nuova versione salvata';

  @override
  String get agentThreadReportLabel =>
      'Rapporto prodotto durante questo risveglio';

  @override
  String get agentTokenUsageCachedTokens => 'In cache';

  @override
  String get agentTokenUsageCacheHitRate => 'Hit della cache';

  @override
  String get agentTokenUsageEmpty =>
      'Nessun utilizzo di token registrato ancora.';

  @override
  String agentTokenUsageErrorLoading(String error) {
    return 'Impossibile caricare l\'utilizzo dei token: $error';
  }

  @override
  String get agentTokenUsageHeading => 'Uso token';

  @override
  String get agentTokenUsageInputTokens => 'Dati in ingresso';

  @override
  String get agentTokenUsageModel => 'Modello';

  @override
  String get agentTokenUsageOutputTokens => 'Output';

  @override
  String get agentTokenUsageThoughtsTokens => 'Pensieri';

  @override
  String get agentTokenUsageTotalTokens => 'Totale';

  @override
  String get agentTokenUsageWakeCount => 'Risvegli';

  @override
  String get agentUpdateIntervalDaily => 'Una volta al giorno';

  @override
  String get agentUpdateIntervalDecrease => 'Aggiorna più spesso';

  @override
  String get agentUpdateIntervalHelp =>
      'Una modifica al progetto segna il riassunto come non aggiornato; uno dei tuoi dispositivi lo aggiorna alla prossima finestra di aggiornamento. Aggiorna ora lo aggiorna subito.';

  @override
  String get agentUpdateIntervalHint =>
      'I riassunti non aggiornati si aggiornano al massimo con questa frequenza';

  @override
  String agentUpdateIntervalHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Ogni $hours ore',
      one: 'Ogni ora',
    );
    return '$_temp0';
  }

  @override
  String get agentUpdateIntervalIncrease => 'Aggiorna meno spesso';

  @override
  String get agentUpdateIntervalLabel => 'Frequenza di aggiornamento';

  @override
  String get agentWakeBudgetDecrease => 'Abbassa il limite giornaliero';

  @override
  String get agentWakeBudgetExhausted =>
      'Limite raggiunto: gli aggiornamenti automatici riprendono domani';

  @override
  String get agentWakeBudgetHelp =>
      'Gli aggiornamenti automatici si fermano al raggiungimento del limite. Aggiorna ora funziona ancora, fino al doppio del limite.';

  @override
  String get agentWakeBudgetIncrease => 'Alza il limite giornaliero';

  @override
  String get agentWakeBudgetLabel => 'Limite giornaliero di risvegli';

  @override
  String agentWakeBudgetUsage(int used, int max) {
    return '$used di $max usati oggi';
  }

  @override
  String agentWakeBudgetValue(int count) {
    return '$count al giorno';
  }

  @override
  String agentWakeCadenceFollowCategory(String cadence) {
    return 'Categoria: $cadence';
  }

  @override
  String agentWakeCadenceFollowDefault(String cadence) {
    return 'Predefinito: $cadence';
  }

  @override
  String get agentWakeCadenceHourly => 'Al massimo ogni ora';

  @override
  String get agentWakeCadenceLabel => 'Frequenza di aggiornamento';

  @override
  String get agentWakeCadenceLive => '2 minuti dopo una modifica';

  @override
  String get agentWakeCadenceRecordingsOnly => 'Solo dopo le registrazioni';

  @override
  String get aggregationDailyAvg => 'Media giornaliera';

  @override
  String get aggregationDailyMax => 'Massimo giornaliero';

  @override
  String get aggregationDailySum => 'Sommario giornaliero';

  @override
  String get aggregationHourlySum => 'Somma oraria';

  @override
  String get aggregationNone => 'Valori correnti';

  @override
  String get aiAssistantTitle => 'Genera...';

  @override
  String get aiAttributionAgent => 'Agente';

  @override
  String get aiAttributionArtifactOutput => 'Output';

  @override
  String get aiAttributionCompletedAt => 'Completato alle';

  @override
  String get aiAttributionCost => 'Costo';

  @override
  String get aiAttributionCostUnknown => 'Costo sconosciuto';

  @override
  String get aiAttributionCreator => 'Creato da';

  @override
  String get aiAttributionDiagnostics => 'Diagnostica';

  @override
  String get aiAttributionDuration => 'Durata';

  @override
  String get aiAttributionInteractions => 'Interazioni';

  @override
  String get aiAttributionLoading => 'Caricamento attribuzione IA…';

  @override
  String get aiAttributionNoInteractionDetails =>
      'Non ci sono dettagli sulle interazioni.';

  @override
  String get aiAttributionNotRecorded => 'Provenienza non registrata';

  @override
  String get aiAttributionOpenTask => 'Apri il compito';

  @override
  String get aiAttributionProfile => 'Profilo';

  @override
  String get aiAttributionRequestEvidence => 'Dettagli della richiesta';

  @override
  String get aiAttributionResponseEvidence => 'Dettagli della risposta';

  @override
  String aiAttributionSecondary(String model, String time, int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount chiamate',
      one: '1 chiamata',
      zero: 'nessuna chiamata',
    );
    return '$model · $time · $_temp0';
  }

  @override
  String get aiAttributionSkill => 'Competenza';

  @override
  String get aiAttributionSource => 'Origine';

  @override
  String get aiAttributionStartedAt => 'Iniziato alle';

  @override
  String get aiAttributionStatus => 'Stato';

  @override
  String get aiAttributionStatusCancelled => 'Annullato';

  @override
  String get aiAttributionStatusFailed => 'Non riuscito';

  @override
  String get aiAttributionStatusPartial => 'Parziale';

  @override
  String get aiAttributionStatusSucceeded => 'Completato';

  @override
  String aiAttributionSummary(String actor, String trigger, String status) {
    return '$actor · $trigger · $status';
  }

  @override
  String get aiAttributionTask => 'Compito';

  @override
  String get aiAttributionTitle => 'Attribuzione IA';

  @override
  String aiAttributionTokenBreakdown(
    String input,
    String output,
    String cached,
    String reasoning,
  ) {
    return 'Input: $input · Output: $output · In cache: $cached · Ragionamento: $reasoning';
  }

  @override
  String get aiAttributionTokens => 'Token';

  @override
  String get aiAttributionTokenUsageUnknown => 'Utilizzo dei token sconosciuto';

  @override
  String get aiAttributionTrigger => 'Attivazione';

  @override
  String get aiAttributionTriggerAgent => 'Agente';

  @override
  String get aiAttributionTriggerAutomatic => 'Automatica';

  @override
  String get aiAttributionTriggerImported => 'Importata';

  @override
  String get aiAttributionTriggerManual => 'Manuale';

  @override
  String get aiAttributionTriggerScheduled => 'Pianificata';

  @override
  String get aiAttributionTriggerSynced => 'Da sincronizzazione';

  @override
  String get aiAttributionUnavailable =>
      'L\'attribuzione IA non è disponibile.';

  @override
  String get aiAttributionUnknownCreator => 'Autore sconosciuto';

  @override
  String get aiAttributionUnknownModel => 'Modello sconosciuto';

  @override
  String get aiAttributionYou => 'Tu';

  @override
  String get aiCapabilityChipImageGeneration => 'Generazione di immagini';

  @override
  String get aiCapabilityChipImageRecognition =>
      'Riconoscimento dell\'immagine';

  @override
  String get aiCapabilityChipThinking => 'Pensare';

  @override
  String get aiCapabilityChipTranscription => 'Trascrizione';

  @override
  String get aiCardCompanionOpenFullScreen =>
      'Mostra il compagno a schermo intero';

  @override
  String get aiCardCompanionStageNextOutfit => 'Cambia vestito';

  @override
  String get aiCardCompanionStageTitle => 'Compagno a schermo intero';

  @override
  String aiCardHistoryToggle(int count) {
    return 'Cronologia · $count';
  }

  @override
  String get aiCardMenuActionDelete => 'Cancella';

  @override
  String get aiCardMenuActionDuplicate => 'Duplica';

  @override
  String get aiCardMenuActionEdit => 'Modifica';

  @override
  String get aiCardMenuActionReset => 'Ripristina predefinita';

  @override
  String get aiCardMenuTooltip => 'Altre azioni';

  @override
  String get aiCardProposalConfirmed => 'Confermato';

  @override
  String get aiCardProposalDismissed => 'Ignorata';

  @override
  String get aiCardProposalKindAdd => 'Aggiungi';

  @override
  String get aiCardProposalKindDue => 'Scadenza';

  @override
  String get aiCardProposalKindEstimate => 'Stima';

  @override
  String get aiCardProposalKindLabel => 'Etichetta';

  @override
  String get aiCardProposalKindMedia => 'Media';

  @override
  String get aiCardProposalKindNote => 'Nota';

  @override
  String get aiCardProposalKindPriority => 'Priorità';

  @override
  String get aiCardProposalKindRemove => 'Rimuovi';

  @override
  String get aiCardProposalKindStatus => 'Stato';

  @override
  String get aiCardProposalKindUpdate => 'Aggiornamento';

  @override
  String get aiCardReadMore => 'di più';

  @override
  String get aiCardShowLess => 'di meno';

  @override
  String get aiCardStatusChangesHint =>
      'Conferma ciascuno singolarmente. Un\'attività completata esce dai tuoi elenchi di attività aperte.';

  @override
  String get aiCardStatusChangesTitle => 'Cambi di stato';

  @override
  String get aiCardTitle => 'Riepilogo IA';

  @override
  String get aiCardUnmetRequestNoReason =>
      'Le mie osservazioni spiegano cosa è andato storto.';

  @override
  String get aiCardUnmetRequestShowObservations => 'Vedi osservazioni';

  @override
  String get aiCardUnmetRequestTitle =>
      'Non ho potuto fare ciò che mi hai chiesto';

  @override
  String get aiConfigFailedToLoadModelsGeneric =>
      'Non caricare modelli. Si prega di riprovare.';

  @override
  String get aiConfigNoModelsAvailable =>
      'Non sono ancora configurati modelli AI. Si prega di aggiungere uno nelle impostazioni.';

  @override
  String get aiConfigNoSuitableModelsAvailable =>
      'Nessun modello soddisfa i requisiti per questo prompt. Si prega di configurare i modelli che supportano le funzionalità richieste.';

  @override
  String get aiConfigSelectProviderModalTitle =>
      'Seleziona il provider di inferenza';

  @override
  String get aiConfigSelectProviderTypeModalTitle =>
      'Selezionare il tipo di fornitore';

  @override
  String get aiConfigUseReasoningFieldLabel => 'Utilizzare ragionamento';

  @override
  String aiConsumptionAttributionReference(String id) {
    return 'Attribuzione $id';
  }

  @override
  String aiConsumptionCallsLine(int count, int measured) {
    return 'AI chiama: $count · impatto misurato per $measured';
  }

  @override
  String aiConsumptionCostLine(String cost) {
    return 'Costo: $cost';
  }

  @override
  String get aiConsumptionDurationLessThanMinute => 'Meno di 1 min';

  @override
  String aiConsumptionDurationLine(String duration) {
    return 'Tempo di calcolo: $duration';
  }

  @override
  String aiConsumptionImpactLine(String energy, String carbon, String water) {
    return 'Impatto: $energy · $carbon CO2e · $water acqua';
  }

  @override
  String aiConsumptionLedgerCap(int limit) {
    return 'Mostrare le ultime chiamate $limit in questo periodo';
  }

  @override
  String get aiConsumptionLedgerTitle => 'Chiamate recenti';

  @override
  String get aiConsumptionMetricsNotReported => 'Non riportato';

  @override
  String aiConsumptionTokensLabel(String tokens) {
    return 'Token $tokens';
  }

  @override
  String aiConsumptionTokensLine(String input, String output) {
    return 'Token: $input in ingresso · $output in uscita';
  }

  @override
  String get aiConsumptionTypeAgentTurn => 'Agente turno';

  @override
  String get aiConsumptionTypeAudioSummary => 'Riepilogo';

  @override
  String get aiConsumptionTypeAudioTranscription => 'Trascrizione';

  @override
  String get aiConsumptionTypeEmbeddingIndexing =>
      'Indicizzazione degli embedding';

  @override
  String get aiConsumptionTypeImageAnalysis => 'Analisi immagine';

  @override
  String get aiConsumptionTypeImageGeneration => 'Generazione di immagini';

  @override
  String get aiConsumptionTypePromptGeneration => 'Generazione di Prompt';

  @override
  String get aiConsumptionTypeTextGeneration => 'Generazione di testi';

  @override
  String aiConsumptionWorkGroup(int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount chiamate',
      one: '1 chiamata',
    );
    return 'Lavoro IA · $_temp0';
  }

  @override
  String aiDeleteToastCascadeDescription(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rimossa anche modelli $count: $names',
      one: 'Rimossa anche 1 modello: $names',
    );
    return '$_temp0';
  }

  @override
  String aiDeleteToastErrorTitle(String name) {
    return 'Non è stato possibile eliminare $name';
  }

  @override
  String get aiDeleteToastModelTitle => 'Modello cancellato';

  @override
  String get aiDeleteToastProfileTitle => 'Profilo cancellato';

  @override
  String get aiDeleteToastPromptTitle => 'Prompt cancellato';

  @override
  String get aiDeleteToastProviderTitle => 'Fornitore cancellato';

  @override
  String get aiDeleteToastSkillTitle => 'Competenze cancellate';

  @override
  String get aiDeleteToastUndoAction => 'Annulla';

  @override
  String get aiFormCancel => 'Annullamento';

  @override
  String get aiFormFixErrors =>
      'Si prega di correggere gli errori prima di salvare';

  @override
  String get aiFormNoChanges => 'Nessuna modifica non rilevata';

  @override
  String get aiImageAnalysisPickerDefaultBadge => 'Predefinito';

  @override
  String get aiImageAnalysisPickerTitle =>
      'Scegli un modello di analisi dell\'immagine';

  @override
  String get aiImageGenerationPickerTitle =>
      'Scegli un modello di generazione di immagini';

  @override
  String get aiImpactBreakdownBoth => 'Entrambi';

  @override
  String get aiImpactBreakdownCategory => 'Per categoria';

  @override
  String get aiImpactBreakdownModel => 'Per modello';

  @override
  String get aiImpactCategoryTitle => 'Ripartizione della categoria';

  @override
  String get aiImpactChartHint =>
      'Toccare una barra alle chiamate di portata · toccare una serie per isolare';

  @override
  String get aiImpactChartShareCaption => 'Composizione nel tempo';

  @override
  String get aiImpactChartShareSegment => 'Condividi';

  @override
  String aiImpactChartTitle(String metric) {
    return '$metric per categoria';
  }

  @override
  String aiImpactChartTitleModel(String metric) {
    return '$metric per modello';
  }

  @override
  String get aiImpactCoverageNote =>
      'Energia, CO2e e costi sono misurati solo per i modelli cloud.';

  @override
  String get aiImpactEmptyBody =>
      'Le chiamate dell\'IA dai vostri compiti e gli agenti si presenteranno qui.';

  @override
  String get aiImpactEmptyTitle => 'Nessun utilizzo di AI in questa gamma';

  @override
  String get aiImpactKpiCarbon => 'CO2E';

  @override
  String get aiImpactKpiCost => 'COSTO';

  @override
  String aiImpactKpiDeltaBaseline(String period) {
    return 'rispetto a $period';
  }

  @override
  String get aiImpactKpiEnergy => 'ENERGIA';

  @override
  String get aiImpactKpiRequests => 'RICHIESTA';

  @override
  String get aiImpactKpiTokens => 'TOKENSO';

  @override
  String get aiImpactLedgerClearFilter => 'Mostra tutto';

  @override
  String get aiImpactLoadError =>
      'Non è possibile caricare i dati di impatto dell\'AI';

  @override
  String get aiImpactLocationColumn => 'LOCAZIONE';

  @override
  String get aiImpactLocationTitle => 'Impatto per posizione';

  @override
  String get aiImpactLocationUnknown => 'Sconosciuto';

  @override
  String get aiImpactMetricCarbon => 'CO2e';

  @override
  String get aiImpactMetricCost => 'Costo';

  @override
  String get aiImpactMetricEnergy => 'Energia';

  @override
  String get aiImpactMetricRequests => 'Richieste';

  @override
  String get aiImpactMetricTokens => 'Token';

  @override
  String aiImpactModelCallsLabel(String count) {
    return 'Chiamate $count';
  }

  @override
  String get aiImpactModelColumn => 'MODELLO';

  @override
  String get aiImpactModelCostHeavy => 'costo-pesante';

  @override
  String get aiImpactModelCoverageNote =>
      'I modelli locali sono esclusi da questo grafico.';

  @override
  String get aiImpactModelOther => 'Altri modelli';

  @override
  String aiImpactModelRatePerMillion(String cost) {
    return '$cost/1M token';
  }

  @override
  String get aiImpactModelTitle => 'Ripartizione del modello';

  @override
  String get aiImpactModelUnknown => 'Modello sconosciuto';

  @override
  String get aiImpactRenewableColumn => 'RENEZIA';

  @override
  String get aiImpactTitle => 'Impatto dell\'AI';

  @override
  String get aiInferenceErrorAuthenticationTitle =>
      'Autenticazione non riuscita';

  @override
  String get aiInferenceErrorConnectionFailedTitle =>
      'Connessione non riuscita';

  @override
  String get aiInferenceErrorInvalidRequestTitle => 'Richiesta non valida';

  @override
  String get aiInferenceErrorOutOfCreditSuggestion =>
      'Ricarica il credito del tuo account presso questo provider, oppure scegli nelle Impostazioni un modello di un altro provider.';

  @override
  String get aiInferenceErrorOutOfCreditTitle => 'Credito esaurito';

  @override
  String get aiInferenceErrorRateLimitTitle => 'Limite di Tasso Escluso';

  @override
  String get aiInferenceErrorRetryButton => 'Prova di nuovo';

  @override
  String get aiInferenceErrorServerTitle => 'Errore del server';

  @override
  String get aiInferenceErrorSuggestionsTitle => 'Suggerimenti:';

  @override
  String get aiInferenceErrorTimeoutTitle => 'Richiesta tempo libero';

  @override
  String get aiInferenceErrorUnknownTitle => 'Errore';

  @override
  String get aiInternalsTitle => 'Dettagli dell\'agente';

  @override
  String get aiModelCardDeleteTooltip => 'Cancella modello';

  @override
  String get aiModelPickerByProviderLabel => 'Scegli un fornitore';

  @override
  String get aiModelPickerCurrentDefaultLabel => 'Predefinito attuale';

  @override
  String aiModelPickerProviderModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelli',
      one: '1 modello',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchBannerCta => 'Vedi i modelli';

  @override
  String aiModelWatchBannerHeadline(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$provider ha $count nuovi modelli',
      one: '$provider ha un nuovo modello',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerMoreModels(int count, String models) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$models e altri $count',
      one: '$models e un altro',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerSemanticLabel(String providerName) {
    return 'Banner dei nuovi modelli di $providerName';
  }

  @override
  String get aiModelWatchMarkSeenButton => 'Segna come visti';

  @override
  String get aiModelWatchNewBadge => 'Nuovo';

  @override
  String aiModelWatchNewModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuovi modelli',
      one: '1 nuovo modello',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchToggleSubtitle =>
      'Lotti controlla l\'elenco dei modelli di questo fornitore ogni poche ore e ti avvisa quando compare un modello che prima non c\'era.';

  @override
  String get aiModelWatchToggleTitle => 'Avvisami dei nuovi modelli';

  @override
  String get aiOllamaInstallButton => 'Installa';

  @override
  String get aiOllamaInstallCommandHint =>
      'Per installarlo, esegui questo comando nel terminale:';

  @override
  String get aiOllamaInstallDiskFull =>
      'Il disco è pieno. Libera spazio e riprova.';

  @override
  String aiOllamaInstallFailed(String error) {
    return 'Installazione non riuscita: $error';
  }

  @override
  String get aiOllamaInstallGeneric =>
      'Qualcosa è andato storto. Controlla l’installazione di Ollama e riprova.';

  @override
  String get aiOllamaInstalling => 'Installazione del modello…';

  @override
  String get aiOllamaInstallModelNotFound =>
      'Il modello non è stato trovato nella libreria Ollama.';

  @override
  String get aiOllamaInstallQuestion => 'Installarlo ora da Lotti?';

  @override
  String get aiOllamaInstallServerUnreachable =>
      'Il server Ollama non è raggiungibile. È in esecuzione?';

  @override
  String aiOllamaInstallStartFailed(int status) {
    return 'Ollama non è riuscito ad avviare il download (HTTP $status).';
  }

  @override
  String get aiOllamaInstallTimedOut =>
      'Il download ha richiesto troppo tempo. Controlla la connessione e riprova.';

  @override
  String aiOllamaModelInstalledSuccessfully(String modelName) {
    return 'Modello \"$modelName\" installato con successo!';
  }

  @override
  String aiOllamaModelNotInstalledMessage(String model) {
    return 'Il modello \"$model\" non è installato.';
  }

  @override
  String get aiOllamaModelNotInstalledTitle => 'Modello non installato';

  @override
  String get aiOllamaProviderMissing =>
      'Nessun provider Ollama configurato. Aggiungine uno nelle impostazioni.';

  @override
  String get aiPickProviderBadgeDesktopOnly => 'DESKTOP SOLO';

  @override
  String get aiPickProviderBadgeNew => 'NUOVO';

  @override
  String get aiPickProviderBadgeRecommended => 'RACCOMANDATO';

  @override
  String get aiPickProviderContinueButton => 'Continua';

  @override
  String get aiPickProviderDontShowAgainButton => 'Non mostrare di nuovo';

  @override
  String get aiPickProviderFooterHint =>
      'È possibile aggiungere più fornitori in seguito in Impostazioni → AI. La chiave API viene memorizzata localmente.';

  @override
  String get aiPickProviderModalTitle => 'Impostare le funzionalità AI';

  @override
  String get aiPickProviderSubtitle =>
      'Scegli un fornitore per iniziare. Organizzeremo i modelli e un profilo di partenza automaticamente.';

  @override
  String get aiProfileCardInUseBadge => 'In uso';

  @override
  String get aiProfileModelPickerSearchHint => 'Modelli di ricerca...';

  @override
  String get aiProfileSlotModelMissing => 'mancante';

  @override
  String get aiProviderAlibabaName => 'Alibaba Cloud (Qwen)';

  @override
  String get aiProviderAnthropicName => 'Anthropic Claude';

  @override
  String get aiProviderCardDraftBadge => 'BOZZA';

  @override
  String get aiProviderCardFixButton => 'Correggi';

  @override
  String aiProviderCardModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelli',
      one: '1 modello',
    );
    return '$_temp0';
  }

  @override
  String aiProviderCardModelCountWithLastUsed(int count, String lastUsed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelli · ultima $lastUsed usata',
      one: '1 modello · ultimo $lastUsed',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardOllamaHint => 'Assicurarsi che Ollama stia correndo';

  @override
  String aiProviderCardStatusConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Connesso · $count modelli',
      one: 'Connesso · 1 modello',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardStatusConnectedShort => 'Collegato';

  @override
  String get aiProviderCardStatusInvalidKey => 'Chiave non valida';

  @override
  String get aiProviderCardStatusOffline =>
      'Offline · Assicurarsi che Ollama stia correndo';

  @override
  String get aiProviderCardStatusOfflineShort => 'Non in linea';

  @override
  String get aiProviderConnectBackToProviders => 'Torna ai provider';

  @override
  String get aiProviderConnectBreadcrumbAdd => 'Aggiungi il provider';

  @override
  String get aiProviderConnectFieldBaseUrlHint =>
      'Lasciare vuoto per usare l\'endpoint ufficiale';

  @override
  String get aiProviderConnectFieldBaseUrlLabelOptional =>
      'URL di base (opzionale)';

  @override
  String get aiProviderConnectFieldBaseUrlPlaceholder =>
      'https://api.example.com';

  @override
  String get aiProviderConnectFieldDisplayNameHint =>
      'Mostrato nella tua lista dei fornitori';

  @override
  String get aiProviderConnectionCheckingLabel =>
      'Tasto di controllo, elenco modelli disponibili...';

  @override
  String aiProviderConnectionFailedBadResponseDetail(String type) {
    return 'Forma di risposta inaspettata: $type';
  }

  @override
  String aiProviderConnectionFailedHttpDetail(int status, String message) {
    return 'HTTP $status · $message';
  }

  @override
  String get aiProviderConnectionFailedInvalidBaseUrlDetail =>
      'L\'URL di base deve includere lo schema http(s) e l\'host (ad esempio https://api.example.com)';

  @override
  String aiProviderConnectionFailedNetworkDetail(String message) {
    return '$message';
  }

  @override
  String get aiProviderConnectionFailedTimeoutDetail =>
      'Richiesta tempo libero';

  @override
  String aiProviderConnectionFailedTitle(String providerName) {
    return 'Non è possibile raggiungere $providerName. Controllare la chiave o la rete.';
  }

  @override
  String get aiProviderConnectionRetestButton => 'Ripeti il test';

  @override
  String get aiProviderConnectionRetryButton => 'Riprova';

  @override
  String aiProviderConnectionVerifiedSubtitle(int count, int ms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelli disponibili sul tuo conto · risposto in ${ms}ms',
      one: '1 modello disponibile sul tuo conto · risposto in ${ms}ms',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderConnectionVerifiedTitle => 'Connessione verificata';

  @override
  String aiProviderConnectKeyHelperLink(String url) {
    return 'Ottieni una chiave su $url';
  }

  @override
  String get aiProviderConnectKeyHiddenLabel => 'Nascosto';

  @override
  String get aiProviderConnectKeyPrivacyHint =>
      'La chiave API non lascia mai il tuo dispositivo.';

  @override
  String aiProviderConnectPageTitle(String providerName) {
    return 'Collegare $providerName';
  }

  @override
  String get aiProviderConnectSaveAndContinue => 'Salvare e continuare';

  @override
  String get aiProviderConnectSaveAsDraft => 'Salvare come bozza';

  @override
  String get aiProviderConnectSavedAsDraftToast => 'Salvataggio come bozza';

  @override
  String get aiProviderConnectStepChoose => 'Scegli il fornitore';

  @override
  String get aiProviderConnectStepConnect => 'Collegamento';

  @override
  String get aiProviderConnectStepReview => 'Recensione';

  @override
  String get aiProviderDetailAddModelButton => 'Aggiungi il modello';

  @override
  String get aiProviderDetailApiKeyLabel => 'Chiave API';

  @override
  String get aiProviderDetailBackTooltip => 'Indietro';

  @override
  String get aiProviderDetailBaseUrlLabel => 'URL di base';

  @override
  String get aiProviderDetailConnectionTitle => 'Connessione';

  @override
  String get aiProviderDetailDangerZoneTitle => 'Zona di pericolo';

  @override
  String get aiProviderDetailDisplayNameLabel => 'Nome visualizzato';

  @override
  String get aiProviderDetailEditButton => 'Modifica';

  @override
  String get aiProviderDetailEditTooltip => 'Modifica del fornitore';

  @override
  String get aiProviderDetailLoadError =>
      'Non è possibile caricare questo provider. Riprova dall\'elenco Impostazioni AI.';

  @override
  String get aiProviderDetailMissingMessage =>
      'Questo fornitore non è più disponibile.';

  @override
  String aiProviderDetailModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modelli · $count',
      one: 'Modelli · 1',
      zero: 'Modelli',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderDetailNoModelsMessage =>
      'Ancora nessun modello. Aggiungine uno per iniziare a usare questo fornitore.';

  @override
  String get aiProviderDetailPageTitle => 'Dettagli del fornitore';

  @override
  String get aiProviderDetailProfilesUsingTitle =>
      'Profili che usano questo provider';

  @override
  String get aiProviderDetailRemoveButton => 'Rimuovere il fornitore';

  @override
  String get aiProviderDetailRemoveDescription =>
      'Elimina il fornitore e ogni modello che dipende da esso. Questo non può essere annullato.';

  @override
  String get aiProviderDetailRemoveTitle => 'Rimuovi questo fornitore';

  @override
  String get aiProviderDetailValueUnset => 'Non impostato';

  @override
  String get aiProviderElevenLabsName => 'ElevenLabs';

  @override
  String get aiProviderGeminiName => 'Google Gemini';

  @override
  String get aiProviderGenericOpenAiName => 'Compatibile con OpenAI';

  @override
  String get aiProviderMeliousName => 'Melious.ai';

  @override
  String get aiProviderMistralName => 'Mistral';

  @override
  String get aiProviderNebiusAiStudioName => 'Nebius AI Studio';

  @override
  String get aiProviderOllamaName => 'Ollama';

  @override
  String get aiProviderOmlxName => 'oMLX (locale)';

  @override
  String get aiProviderOpenAiName => 'OpenAI';

  @override
  String get aiProviderOpenRouterName => 'OpenRouter';

  @override
  String get aiProviderSherpaName => 'sherpa-onnx (sul dispositivo)';

  @override
  String get aiProviderTaglineAlibaba =>
      'Modelli Qwen · multimodale · contesto lungo';

  @override
  String get aiProviderTaglineAnthropic => 'Claude famiglia · contesto lungo';

  @override
  String get aiProviderTaglineElevenLabs =>
      'Voci naturali per la lettura ad alta voce';

  @override
  String get aiProviderTaglineGemini => 'Multimodal · trascrizione audio';

  @override
  String get aiProviderTaglineMelious =>
      'EU-hosted · catalogo dinamico · eco routing';

  @override
  String get aiProviderTaglineOllama =>
      'Corre localmente · nessuna chiamata cloud';

  @override
  String get aiProviderTaglineOmlx =>
      'Inferenza locale MLX · compatibile con OpenAI';

  @override
  String get aiProviderTaglineOpenAi => 'Famiglia GPT · visione + ragionamento';

  @override
  String get aiProviderTinyAsrName => 'TinyASR (sul dispositivo)';

  @override
  String get aiProviderUnknownName => 'Fornitore di AI';

  @override
  String get aiProviderVoxtralName => 'Voxtral (locale)';

  @override
  String get aiProviderWhisperName => 'Whisper (locale)';

  @override
  String get aiResponseDeleteCancel => 'Annullamento';

  @override
  String get aiResponseDeleteConfirm => 'Cancella';

  @override
  String get aiResponseDeleteError =>
      'Non è riuscito a eliminare la risposta AI. Si prega di riprovare.';

  @override
  String get aiResponseDeleteTitle => 'Eliminare la risposta AI';

  @override
  String get aiResponseDeleteWarning =>
      'Sei sicuro di voler eliminare questa risposta AI? Questo non può essere annullato.';

  @override
  String get aiResponseShowLess => 'Mostra meno';

  @override
  String get aiResponseShowMore => 'Mostra di più';

  @override
  String get aiRunningActivityOpenProgress => 'Mostra i progressi dell\'IA';

  @override
  String get aiRunningAnalyzingImage => 'Analisi dell\'immagine';

  @override
  String get aiRunningGeneratingImage => 'Generazione dell\'immagine';

  @override
  String get aiRunningSummarizingRecording => 'Riassunto della registrazione';

  @override
  String get aiRunningTranscribingAudio => 'Trascrizione dell\'audio';

  @override
  String get aiRunningWorking => 'L\'IA sta lavorando';

  @override
  String get aiRunningWritingPrompt => 'Scrittura di un prompt';

  @override
  String get aiSettingsAddedLabel => 'Aggiunto';

  @override
  String get aiSettingsAddModelButton => 'Aggiungi il modello';

  @override
  String get aiSettingsAddModelErrorDescription =>
      'Qualcosa è andato storto durante l\'aggiunta del modello.';

  @override
  String get aiSettingsAddModelErrorTitle =>
      'Non è possibile aggiungere il modello';

  @override
  String get aiSettingsAddModelTooltip =>
      'Aggiungi questo modello al tuo fornitore';

  @override
  String get aiSettingsAddProfileButton => 'Aggiungi il profilo';

  @override
  String get aiSettingsAddProviderButton => 'Aggiungi il provider';

  @override
  String get aiSettingsAddSkillButton => 'Aggiungi abilità di scrittura';

  @override
  String get aiSettingsAgentWakeConcurrencyDescription =>
      'Scegli quanti agenti diversi possono eseguire l\'inferenza contemporaneamente. Valori più alti rispondono più velocemente ma usano più capacità del provider e del dispositivo.';

  @override
  String get aiSettingsAgentWakeConcurrencyLabel =>
      'Risvegli simultanei degli agenti';

  @override
  String get aiSettingsClearAllFiltersTooltip => 'Cancella tutti i filtri';

  @override
  String get aiSettingsClearFiltersButton => 'Cancella';

  @override
  String get aiSettingsCounterModels => 'Modelli';

  @override
  String get aiSettingsCounterProfiles => 'Profili';

  @override
  String get aiSettingsCounterProviders => 'Fornitori';

  @override
  String get aiSettingsDefaultProfileDescription =>
      'Profilo di riserva per gli agenti senza un modello configurato su questo dispositivo.';

  @override
  String get aiSettingsDefaultWakeCadenceDescription =>
      'Quanto spesso gli assistenti delle attività si aggiornano da soli quando né l’attività né la sua categoria lo stabiliscono. «Al massimo ogni ora» si aggiorna comunque subito dopo una registrazione, un timer fermato o un’attività segnata come completata, ed entro un minuto da un’immagine.';

  @override
  String get aiSettingsEmptyDescription =>
      'Aggiungere uno per sbloccare la trascrizione, il riconoscimento delle immagini, la generazione di immagini e la ricerca semantica.';

  @override
  String get aiSettingsEmptyTitle => 'Nessun provider ancora';

  @override
  String aiSettingsFilterByCapabilityTooltip(String capability) {
    return 'Filtra per capacità $capability';
  }

  @override
  String aiSettingsFilterByProviderTooltip(String provider) {
    return 'Filtra per $provider';
  }

  @override
  String get aiSettingsFilterByReasoningTooltip =>
      'Filtra con capacità di ragionamento';

  @override
  String get aiSettingsFtueBannerDescription =>
      'Ci vuole circa un minuto. Lotti istituirà modelli e un profilo iniziale per voi.';

  @override
  String get aiSettingsFtueBannerStartButton => 'Avviare la configurazione';

  @override
  String get aiSettingsFtueBannerTitle => 'Aggiungi il tuo primo fornitore AI';

  @override
  String get aiSettingsModalityAudio => 'Audio';

  @override
  String get aiSettingsModalityText => 'Testo';

  @override
  String get aiSettingsModalityVision => 'Visione';

  @override
  String get aiSettingsNoDefaultProfile => 'Nessun profilo predefinito';

  @override
  String get aiSettingsNoModelsConfigured => 'Nessun modello AI configurato';

  @override
  String get aiSettingsNoProvidersConfigured =>
      'Nessun provider AI configurato';

  @override
  String get aiSettingsPageLead =>
      'Configurare i provider AI, i modelli Lotti possono chiamare, e i profili di inferenza che decidono quale modello gestisce quale compito.';

  @override
  String get aiSettingsPageTitle => 'Impostazioni AI';

  @override
  String get aiSettingsReasoningLabel => 'Ragionamento';

  @override
  String get aiSettingsRemoveModelTooltip =>
      'Rimuovi questo modello dal tuo fornitore';

  @override
  String get aiSettingsSearchHint => 'Cerca nelle impostazioni IA';

  @override
  String get aiSettingsSearchHintShort => 'Ricerca';

  @override
  String get aiSettingsTabModels => 'Modelli';

  @override
  String get aiSettingsTabProfiles => 'Profili';

  @override
  String get aiSettingsTabProviders => 'Fornitori';

  @override
  String get aiSettingsTabSkills => 'Abilità di scrittura';

  @override
  String get aiSetupPreviewAcceptButton => 'Accettare e finire';

  @override
  String get aiSetupPreviewAlreadyAddedSectionLabel => 'Già aggiunto';

  @override
  String aiSetupPreviewCategoryFooter(String categoryName) {
    return 'Impostare una categoria di test $categoryName per provarlo.';
  }

  @override
  String aiSetupPreviewConnectedHeader(String providerName) {
    return '$providerName collegato';
  }

  @override
  String get aiSetupPreviewCustomizeButton => 'Personalizza';

  @override
  String get aiSetupPreviewLead =>
      'Scopri cosa aggiunge Lotti. Deseleziona tutto quello che non vuoi; puoi sempre impostarlo a mano.';

  @override
  String get aiSetupPreviewLiveBadge => 'Vivo';

  @override
  String aiSetupPreviewModalTitle(String providerName) {
    return 'Configurazione $providerName';
  }

  @override
  String get aiSetupPreviewModelsSectionLabel => 'Modelli';

  @override
  String get aiSetupPreviewProfileSectionLabel => 'Profilo di inferenza';

  @override
  String get aiSetupPreviewProfileSetActiveBadge => 'Impostazione attiva';

  @override
  String aiSetupResultBulletCategoryCreated(String categoryName) {
    return 'Impostare una categoria di test $categoryName per provarlo';
  }

  @override
  String aiSetupResultBulletCategoryReused(String categoryName) {
    return 'Riutilizzare la categoria di test esistente $categoryName';
  }

  @override
  String aiSetupResultBulletModels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Configurati $count modelli',
      one: 'Configurato 1 modello',
    );
    return '$_temp0';
  }

  @override
  String aiSetupResultBulletProfile(String profileName) {
    return 'Profilo di inferenza creato $profileName';
  }

  @override
  String aiSetupResultErrorsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemi',
      one: '1 problema',
    );
    return '$_temp0 durante la configurazione';
  }

  @override
  String aiSetupResultHeader(String providerName) {
    return '$providerName è collegato';
  }

  @override
  String aiSetupResultKnownModelsMissing(String providerName) {
    return 'Non riuscito a trovare le configurazioni del modello $providerName richieste';
  }

  @override
  String get aiSetupResultLead =>
      'Abbiamo impostato le cose per voi. Le funzioni dell\'IA sono pronte per l\'uso nel vostro diario.';

  @override
  String aiSetupResultModalTitle(String providerName) {
    return '$providerName pronto';
  }

  @override
  String get aiSetupResultStartUsingButton => 'Iniziare a usare AI';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Crea modelli ottimizzati, richieste e una categoria di test';

  @override
  String aiSetupWizardDescription(String providerName) {
    return 'Impostare o aggiornare i modelli, i suggerimenti e la categoria di test per $providerName';
  }

  @override
  String get aiSetupWizardRunButton => 'Avvia configurazione';

  @override
  String get aiSetupWizardRunLabel =>
      'Eseguire la procedura guidata configurazione';

  @override
  String get aiSetupWizardRunningButton => 'In esecuzione…';

  @override
  String get aiSetupWizardSafeToRunMultiple =>
      'Sicuro per eseguire più volte - gli elementi esistenti saranno mantenuti';

  @override
  String get aiSetupWizardTitle =>
      'Mago di configurazione dell\'intelligenza artificiale';

  @override
  String get aiSkillNoProfileConfigured =>
      'Non c’è nessun profilo IA configurato per questa voce, quindi non è stato possibile eseguire nulla.';

  @override
  String get aiSummaryLoadFailed =>
      'Impossibile caricare l\'agente di questa attività';

  @override
  String get aiSummaryPlayTooltip => 'Riepilogo del gioco';

  @override
  String get aiSummaryPreparingTooltip => 'Preparazione audio';

  @override
  String get aiSummaryRetry => 'Riprova';

  @override
  String get aiSummarySpeakTooltip => 'Leggi sommario aloud localmente';

  @override
  String get aiSummaryStopTooltip => 'Interrompi';

  @override
  String get aiSummaryThinkingLabel => 'Pensando...';

  @override
  String get aiSummaryTtsUnavailable => 'Text-to-speech non è disponibile';

  @override
  String get aiTaskSummaryTitle => 'Riassunto delle attività AI';

  @override
  String get aiTranscriptionNoModelConfigured =>
      'Non è ancora configurato nessun modello di riconoscimento vocale, quindi questa registrazione non è stata trascritta. Aggiungine uno nelle impostazioni IA, poi tocca Riprova.';

  @override
  String get aiTranscriptionPickerDefaultBadge => 'Predefinito';

  @override
  String get aiTranscriptionPickerTitle => 'Scegli un modello di trascrizione';

  @override
  String get apiKeyAddPageTitle => 'Aggiungi Provider';

  @override
  String get apiKeyAuthenticationDescription => 'Proteggi la connessione API';

  @override
  String get apiKeyAuthenticationTitle => 'Autenticazione';

  @override
  String get apiKeyAvailableModelsDescription =>
      'Modelli preconfigurati rapidi per questo provider';

  @override
  String get apiKeyAvailableModelsTitle => 'Modelli disponibili';

  @override
  String get apiKeyBaseUrlLabel => 'URL di base';

  @override
  String get apiKeyDisplayNameHint => 'Inserisci un nome amichevole';

  @override
  String get apiKeyDisplayNameLabel => 'Nome visualizzato';

  @override
  String get apiKeyDynamicModelsDescription =>
      'Cerca nel catalogo modelli dal vivo di questo fornitore e aggiungi qualsiasi modello';

  @override
  String get apiKeyEditGoBackButton => 'Torna indietro';

  @override
  String get apiKeyEditLoadError =>
      'Non è possibile caricare la configurazione delle chiavi API';

  @override
  String get apiKeyEditLoadErrorRetry =>
      'Si prega di provare di nuovo o contattare il supporto';

  @override
  String get apiKeyEditPageTitle => 'Modifica Provider';

  @override
  String get apiKeyHideTooltip => 'Nascondi la chiave API';

  @override
  String get apiKeyInputHint => 'Inserisci la chiave API';

  @override
  String get apiKeyInputLabel => 'Chiave API';

  @override
  String apiKeyKnownModelInputLabel(String modalities) {
    return 'In ingresso: $modalities';
  }

  @override
  String apiKeyKnownModelOutputLabel(String modalities) {
    return 'In uscita: $modalities';
  }

  @override
  String get apiKeyProviderConfigDescription =>
      'Configura le impostazioni del provider di inferenza AI';

  @override
  String get apiKeyProviderConfigTitle => 'Configurazione del fornitore';

  @override
  String get apiKeyProviderTypeHint => 'Selezionare un tipo di fornitore';

  @override
  String get apiKeyProviderTypeLabel => 'Tipo di fornitore';

  @override
  String get apiKeyShowTooltip => 'Mostra la chiave API';

  @override
  String get appClosingMessage => 'Salvataggio in corso. Attendi un attimo.';

  @override
  String get appClosingTitle => 'Chiusura di Lotti…';

  @override
  String get audioPlayerPause => 'Metti in pausa l’audio';

  @override
  String get audioPlayerPlay => 'Riproduci audio';

  @override
  String audioPlayerPosition(String current, String total) {
    return '$current di $total';
  }

  @override
  String get audioPlayerSeekHint =>
      'Scorri verso l’alto o il basso per avanzare o tornare indietro; tocca o trascina per cambiare la posizione di riproduzione.';

  @override
  String audioPlayerSpeed(String speed) {
    return 'Velocità di riproduzione, $speed';
  }

  @override
  String get audioPlayerTimeline => 'Sequenza temporale audio';

  @override
  String get audioPlayerWaveform => 'Forma d’onda audio';

  @override
  String get audioRecordingDiscardDialogBody =>
      'Questa registrazione verrà cancellata. Non verrà creata alcuna voce audio, trascrizione o sommaria delle attività.';

  @override
  String get audioRecordingDiscardDialogCancel => 'Continua a registrare';

  @override
  String get audioRecordingDiscardDialogConfirm => 'Scarta';

  @override
  String get audioRecordingDiscardDialogTitle =>
      'Disattivare la registrazione?';

  @override
  String get audioRecordingLive => 'Registrazione avviata';

  @override
  String get audioRecordingPause => 'Pausa';

  @override
  String get audioRecordingResume => 'Riprendi';

  @override
  String get audioRecordings => 'Registrazioni audio';

  @override
  String get audioRecordingStop => 'Arresta';

  @override
  String get avatarCropHint => 'Trascina per spostare · pizzica per zoomare';

  @override
  String get avatarCropPreviewLabel => 'Come apparirà nell\'elenco';

  @override
  String get avatarCropTitle => 'Scegli il volto';

  @override
  String get avatarCropUse => 'Usa la foto';

  @override
  String backfillAdvancedRecoveryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count azioni',
      one: '1 azione',
    );
    return '$_temp0';
  }

  @override
  String get backfillAdvancedRecoveryTitle => 'Recupero avanzato';

  @override
  String get backfillAskPeersConfirmAccept => 'Chiedi ai colleghi';

  @override
  String backfillAskPeersConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Questa operazione riporta $count voci irrisolvibili del log di sequenza allo stato mancante, in modo che il normale ciclo di recupero richieda di nuovo i peer. I peer che hanno ancora il contenuto risponderanno; le voci realmente irrecuperabili saranno nuovamente ritirate dopo i 7 giorni di tolleranza.',
      one: 'Questa operazione riporta 1 voce irrisolvibile del log di sequenza allo stato mancante, in modo che il normale ciclo di recupero richieda di nuovo i peer. I peer che hanno ancora il contenuto risponderanno; le voci realmente irrecuperabili saranno nuovamente ritirate dopo i 7 giorni di tolleranza.',
    );
    return '$_temp0';
  }

  @override
  String get backfillAskPeersConfirmTitle =>
      'Chiedi ai pari di nuovo per le voci irrisolvibili?';

  @override
  String get backfillAskPeersDescription =>
      'Flip ogni entrata in sequenza-log irrisolvibile indietro per mancare e lasciare che il normale backfill spazzare peers re-ask.';

  @override
  String get backfillAskPeersProcessing => 'Riaprire...';

  @override
  String get backfillAskPeersTitle => 'Chiedi ai coetanei per irrisolvibili';

  @override
  String backfillAskPeersTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chiedi ai peer $count voci',
      one: 'Chiedi ai peer 1 voce',
    );
    return '$_temp0';
  }

  @override
  String get backfillCatchUpDescription =>
      'Tirare le ultime voci scomparse dai colleghi in questo momento.';

  @override
  String get backfillClocksDescription =>
      'Aggiungi un orologio vettoriale alle definizioni delle impostazioni (categorie, etichette, abitudini, dashboard, misurabili e termini del dizionario), ai collegamenti tra voci, alle entità degli agenti e ai collegamenti degli agenti salvati senza orologio vettoriale, così i tuoi altri dispositivi possono ordinarli e riceverli. Basta eseguirlo su un solo dispositivo.';

  @override
  String get backfillClocksFailed =>
      'Impossibile riparare gli orologi vettoriali';

  @override
  String get backfillClocksTitle => 'Orologi vettoriali';

  @override
  String get backfillClocksTrigger => 'Ripara gli orologi vettoriali';

  @override
  String backfillDevicesMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ID dispositivo',
      one: '1 ID dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get backfillManualDescription =>
      'Richiedere tutte le voci mancanti indipendentemente dall\'età. Utilizzare questo per recuperare le lacune di sincronizzazione più vecchie.';

  @override
  String get backfillManualProcessing => 'Elaborazione...';

  @override
  String get backfillManualTitle => 'Ricambio manuale';

  @override
  String get backfillManualTrigger => 'Richiesta Voci mancanti';

  @override
  String get backfillRecordsAgentEntities => 'Entità degli agenti';

  @override
  String get backfillRecordsAgentLinks => 'Collegamenti degli agenti';

  @override
  String get backfillRecordsAiConfigs => 'Impostazioni IA';

  @override
  String get backfillRecordsConsumptionEvents => 'Eventi di utilizzo dell\'IA';

  @override
  String get backfillRecordsDefinitions => 'Definizioni delle impostazioni';

  @override
  String get backfillRecordsEmbeddingVectors => 'Vettori di embedding';

  @override
  String get backfillRecordsEmbeddingVectorsHeld => 'Vettori in attesa';

  @override
  String get backfillRecordsEntryLinks => 'Collegamenti tra voci';

  @override
  String get backfillRecordsHint =>
      'Eliminazioni incluse. I dispositivi sincronizzati mostrano qui gli stessi numeri; i contatori tracciati possono differire tra loro.';

  @override
  String get backfillRecordsJournal => 'Voci del diario';

  @override
  String get backfillRecordsNotifications => 'Notifiche';

  @override
  String get backfillRecordsTitle => 'Record su questo dispositivo';

  @override
  String get backfillReRequestDescription =>
      'Ri-richiesta che sono state richieste ma mai ricevute. Utilizzare questo quando le risposte sono bloccate.';

  @override
  String get backfillReRequestProcessing => 'Ri-richiesta...';

  @override
  String get backfillReRequestTitle => 'Ri-Richiesta Pending';

  @override
  String get backfillReRequestTrigger => 'Recuperare i Pending';

  @override
  String get backfillResetUnresolvableDescription =>
      'Reimpostare le voci contrassegnate come unresolvable indietro a mancare in modo che possano essere ri-richiesta.';

  @override
  String get backfillResetUnresolvableProcessing => 'Rimontare...';

  @override
  String get backfillResetUnresolvableTitle => 'Resettare irrisolvibile';

  @override
  String get backfillResetUnresolvableTrigger =>
      'Reimpostare le voci irrisolvibili';

  @override
  String get backfillRetireStuckConfirmAccept => 'Ritira ora';

  @override
  String backfillRetireStuckConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Questa operazione contrassegna $count voci attualmente aperte del log di sequenza (mancanti o richieste) come irrisolvibili. Usala per sbloccare il watermark quando delle voci sono bloccate da tempo ma non sono ancora trascorsi i 7 giorni di tolleranza. Le voci potranno comunque essere ripristinate se i loro contenuti arriveranno in seguito sul disco con un vettore di versione valido.',
      one: 'Questa operazione contrassegna 1 voce attualmente aperta del log di sequenza (mancante o richiesta) come irrisolvibile. Usala per sbloccare il watermark quando una voce è bloccata da tempo ma non sono ancora trascorsi i 7 giorni di tolleranza. La voce potrà comunque essere ripristinata se il suo contenuto arriverà in seguito sul disco con un vettore di versione valido.',
    );
    return '$_temp0';
  }

  @override
  String get backfillRetireStuckConfirmTitle =>
      'Ritirare le entrate bloccate ora?';

  @override
  String get backfillRetireStuckDescription =>
      'Forzare ogni ingresso di sequenza-log mancante o richiesto attualmente in irrisolvibile. Salta l\'amnistia di 7 giorni — utilizzare solo per file bloccate bloccando la filigrana.';

  @override
  String get backfillRetireStuckProcessing => 'Retiring...';

  @override
  String get backfillRetireStuckTitle => 'Retire le voci bloccate';

  @override
  String backfillRetireStuckTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ritira $count voci bloccate',
      one: 'Ritira 1 voce bloccata',
    );
    return '$_temp0';
  }

  @override
  String get backfillStatsBackfilled => 'Ricambio';

  @override
  String get backfillStatsBurned => 'Bruciata';

  @override
  String get backfillStatsByDevice => 'Contatori tracciati per dispositivo';

  @override
  String get backfillStatsDeleted => 'Cancellato';

  @override
  String get backfillStatsMissing => 'Mancato';

  @override
  String get backfillStatsNoData =>
      'Nessun dato di sincronizzazione disponibile';

  @override
  String get backfillStatsReceived => 'Ricevuto';

  @override
  String get backfillStatsRefresh => 'Rifiuti stat';

  @override
  String get backfillStatsRequested => 'Richiesta';

  @override
  String get backfillStatsSkipped => 'Saltati';

  @override
  String backfillStatsThisDevice(String name) {
    return '$name (questo dispositivo)';
  }

  @override
  String get backfillStatsTitle => 'Statistiche di Sync';

  @override
  String get backfillStatsTrackedCounters => 'Contatori tracciati';

  @override
  String get backfillStatsUnresolvable => 'Irrisolvibile';

  @override
  String get backfillStatusInboundQueue => 'La coda in entrata';

  @override
  String get backfillStatusMissing => 'Mancato';

  @override
  String get backfillToggleDescription =>
      'Richieste di informazioni mancanti dalle ultime 24 ore.';

  @override
  String get backfillToggleTitle => 'Ricarica automatica';

  @override
  String get basicSettings => 'Impostazioni di base';

  @override
  String get calendarHasPlanLabel => 'Ha un piano';

  @override
  String get calendarTodayLabel => 'Oggi';

  @override
  String get cancelButton => 'Annulla';

  @override
  String get categoryActiveDescription =>
      'Le categorie inattive non appaiono nelle liste di selezione';

  @override
  String get categoryActiveSwitchDescription => 'Selezionabile per nuove voci';

  @override
  String get categoryAgentWakeCadenceDescription =>
      'Vale per ogni attività di questa categoria senza una frequenza propria, anche per quelle esistenti.';

  @override
  String get categoryAiDefaultsDescription =>
      'Impostare il profilo AI predefinito e il modello di agente per le nuove attività in questa categoria';

  @override
  String get categoryAiDefaultsTitle => 'Predefinizioni dell\'IA';

  @override
  String get categoryAutomaticAgentWakesDescription =>
      'L\'assistente di questa categoria si avvia automaticamente quando un\'attività cambia. Vale per le nuove attività; quelle esistenti mantengono la propria impostazione.';

  @override
  String get categoryAutomaticAgentWakesLabel =>
      'Attiva l\'assistente automaticamente';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Trascrivi i nuovi audio, analizza le nuove immagini, riassumi le pull request e descrivi i documenti che modifichi in questa categoria automaticamente';

  @override
  String get categoryAutomaticInferenceLabel => 'Inferenza automatica';

  @override
  String get categoryCreationError =>
      'Non è riuscito a creare la categoria. Si prega di riprovare.';

  @override
  String get categoryCrumbMovedOut => 'Senza categoria';

  @override
  String categoryCrumbMovedTo(String category) {
    return 'Ora in $category';
  }

  @override
  String get categoryDayPlanDescription =>
      'Rendere questa categoria disponibile per la selezione nel piano diurno';

  @override
  String get categoryDayPlanLabel => 'Pianificazione del giorno';

  @override
  String get categoryDefaultEventTemplateHint => 'Seleziona un modello';

  @override
  String get categoryDefaultEventTemplateLabel =>
      'Modello dell\'agente di eventi predefinito';

  @override
  String get categoryDefaultLanguageDescription =>
      'Impostare una lingua predefinita per le attività in questa categoria';

  @override
  String get categoryDefaultProfileHint => 'Seleziona un profilo';

  @override
  String get categoryDefaultTemplateHint => 'Seleziona un modello';

  @override
  String get categoryDefaultTemplateLabel => 'Modello di agente predefinito';

  @override
  String get categoryDeleteConfirm => 'Sì, elimina questa categoria';

  @override
  String get categoryDeleteConfirmation =>
      'Questa azione non può essere annullata. Tutte le voci in questa categoria rimarranno ma non saranno più classificate.';

  @override
  String get categoryDeleteTitle => 'Elimina categoria?';

  @override
  String get categoryFavoriteBadgeLabel => 'Preferito';

  @override
  String get categoryFavoriteDescription =>
      'Segna questa categoria come preferito';

  @override
  String get categoryIconChooseHint => 'Seleziona un\'icona';

  @override
  String get categoryIconCreateHint => 'Seleziona un\'icona';

  @override
  String get categoryIconEditHint => 'Seleziona un\'icona diversa';

  @override
  String get categoryIconLabel => 'Icona';

  @override
  String get categoryIconPickerTitle => 'Scegli l\'icona';

  @override
  String get categoryKnowledgeBriefHint =>
      'App Flutter, repository su github.com/…, test con make test, …';

  @override
  String get categoryKnowledgeBriefLabel => 'Conoscenze della categoria';

  @override
  String get categoryKnowledgeBriefSectionDescription =>
      'Ciò che ogni prompt IA per le attività di questa categoria dovrebbe sapere: di cosa si tratta, dove si trova il codice, convenzioni, insidie. Viene inserito parola per parola.';

  @override
  String get categoryKnowledgeBriefSectionTitle => 'Conoscenze della categoria';

  @override
  String get categoryNameRequired => 'Il nome della categoria è richiesto';

  @override
  String get categoryNotFound => 'Categoria non trovata';

  @override
  String get categoryPrivateBadgeLabel => 'Privato';

  @override
  String get categoryPrivateDescription =>
      'Solo visibile quando vengono mostrate le voci private';

  @override
  String get categorySearchPlaceholder => 'Cerca le categorie…';

  @override
  String get changeSetCardTitle => 'Modifiche proposte';

  @override
  String get changeSetConfirmAll => 'Confermare tutto';

  @override
  String get changeSetConfirmError => 'Non si applica il cambiamento';

  @override
  String get changeSetItemConfirmed => 'Variazione';

  @override
  String changeSetItemConfirmedWithWarning(String warning) {
    return 'Applicato con avviso: $warning';
  }

  @override
  String get changeSetItemRejected => 'Variazione';

  @override
  String changeSetPendingCount(int count) {
    return '$count in attesa';
  }

  @override
  String get changeSetSwipeConfirm => 'Conferma';

  @override
  String get changeSetSwipeReject => 'Rifiuti';

  @override
  String get chatInputCancelRealtime => 'Annullare (Esc)';

  @override
  String get chatInputCancelRecording => 'Annulla registrazione (Esc)';

  @override
  String get chatInputConfigureModel => 'Configurare il modello';

  @override
  String get chatInputFinishRecording => 'Fatto: rileggi prima di inviare';

  @override
  String get chatInputHintDefault =>
      'Chiedete i vostri compiti e la vostra produttività...';

  @override
  String get chatInputHintSelectModel =>
      'Selezionare un modello per iniziare a chattare';

  @override
  String get chatInputKeyboardHint =>
      'Invio invia · Maiusc+Invio per una nuova riga';

  @override
  String get chatInputListening => 'Ascoltare...';

  @override
  String get chatInputMentionsLabel => 'Suggerimenti';

  @override
  String get chatInputNoAudioRecorded =>
      'Non è stato registrato nessun audio. Riprova.';

  @override
  String get chatInputPleaseWait => 'Ti prego, aspetta...';

  @override
  String get chatInputProcessing => 'Elaborazione...';

  @override
  String get chatInputRecordingFailed => 'Registrazione fallita. Riprova.';

  @override
  String get chatInputRecordingNoAudioModel =>
      'Non è ancora configurato nessun modello di trascrizione. Aggiungi un modello compatibile con l\'audio nelle impostazioni IA.';

  @override
  String get chatInputRecordingNoAudioModelKept =>
      'Non è ancora configurato nessun modello di trascrizione. La tua registrazione è salvata nel diario. Aggiungi un modello compatibile con l\'audio nelle impostazioni IA.';

  @override
  String get chatInputRecordingNoMicPermission =>
      'Lotti non può usare il microfono. Attiva l\'accesso al microfono per Lotti nelle impostazioni di sistema.';

  @override
  String get chatInputRecordVoice => 'Messaggio vocale registrato';

  @override
  String get chatInputSendTooltip => 'Invia messaggio';

  @override
  String get chatInputStopRealtime => 'Stop trascrizione live';

  @override
  String get chatInputStopTooltip => 'Interrompi';

  @override
  String get chatInputStopTranscribe => 'Fermati e trascrivi';

  @override
  String get chatInputTranscriptionFailed =>
      'La trascrizione della registrazione non è riuscita. Riprova.';

  @override
  String get chatInputTranscriptionFailedKept =>
      'La trascrizione non è riuscita. La tua registrazione è salvata nel diario, quindi non è andato perso nulla.';

  @override
  String get checkInAddNoteHint => 'Aggiungi una nota…';

  @override
  String get checkInAvoidLabel => 'Meglio evitare';

  @override
  String checkInComposerSubtitle(String name, String day) {
    return 'con $name · ultimo contatto $day';
  }

  @override
  String checkInComposerSubtitleNoContact(String name) {
    return 'con $name · ancora nessun check-in';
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
      'Eliminare questo contatto? L\'azione non si può annullare.';

  @override
  String get checkInDictateButton => 'Detta';

  @override
  String get checkInDiscardDraftAudioKeptMessage =>
      'Scartare questo check-in? La registrazione resta nel diario.';

  @override
  String get checkInDiscardDraftMessage =>
      'Scartare questo check-in? Non è stato salvato nulla.';

  @override
  String get checkInDiscardDraftRecordingMessage =>
      'Scartare questo check-in e la registrazione? La registrazione verrà eliminata.';

  @override
  String get checkInDiscardRecording => 'Scarta';

  @override
  String get checkInDiscardRecordingBody =>
      'L’audio viene eliminato. Il tuo check-in resta aperto.';

  @override
  String get checkInDurationChip => 'Durata';

  @override
  String checkInDurationChipSemantics(String duration) {
    return 'Durata: $duration. Cambia';
  }

  @override
  String get checkInDurationQuickPickHint =>
      'Tocca una durata per salvarla, oppure gira la rotella.';

  @override
  String checkInDurationSemanticsLabel(String label) {
    return 'Imposta la durata su $label';
  }

  @override
  String get checkInEditTitle => 'Modifica contatto';

  @override
  String get checkInErrorCreateFailed =>
      'Impossibile salvare il contatto. Riprova.';

  @override
  String get checkInErrorDeleteFailed =>
      'Impossibile eliminare il contatto. Riprova.';

  @override
  String get checkInInteractionCall => 'Chiamata';

  @override
  String get checkInInteractionInPerson => 'Di persona';

  @override
  String get checkInInteractionLabel => 'Come avete parlato?';

  @override
  String get checkInInteractionMessage => 'Messaggio';

  @override
  String get checkInInteractionOther => 'Altro';

  @override
  String get checkInInteractionVideoCall => 'Videochiamata';

  @override
  String get checkInMicrophoneDeniedBody =>
      'Attivalo per Lotti nelle impostazioni di sistema, poi tocca Detta. Non è stato registrato nulla.';

  @override
  String get checkInMicrophoneDeniedCalloutTitle =>
      'Consenti l’accesso al microfono';

  @override
  String get checkInMoreCaptionFeeling => 'Sensazione';

  @override
  String get checkInNarrativeHint => 'Di cosa avete parlato? Basta una riga.';

  @override
  String get checkInNoDuration => 'Nessuna durata';

  @override
  String get checkInOpenSettingsButton => 'Apri impostazioni';

  @override
  String get checkInPayAttentionLabel => 'La prossima volta fai attenzione a';

  @override
  String get checkInPreparingLabel => 'Preparazione dell’audio…';

  @override
  String get checkInRecorderBusyBody =>
      'Fermala prima dall’indicatore di registrazione, poi riprova. Non è stato registrato nulla di nuovo.';

  @override
  String get checkInRecorderBusyTitle => 'C’è già una registrazione in corso';

  @override
  String get checkInRecordingFailedBody =>
      'Impossibile avviare il microfono. Riprova o scrivi il check-in. Non è stato registrato nulla.';

  @override
  String get checkInRecordingFailedTitle => 'Registrazione non avviata';

  @override
  String get checkInRecordingNotSavedBody =>
      'La registrazione non è stata salvata. Riprova o scrivi il check-in.';

  @override
  String get checkInRecordingNotSavedTitle =>
      'Impossibile salvare la registrazione';

  @override
  String get checkInRemoveTake => 'Rimuovi la registrazione';

  @override
  String get checkInRowDetails => 'Argomenti e la prossima volta';

  @override
  String get checkInSaveBlockedEmpty => 'Aggiungi qualche parola per salvare';

  @override
  String get checkInSaveButton => 'Salva il check-in';

  @override
  String get checkInSaveShortButton => 'Salva';

  @override
  String checkInSaveShortcutHint(String shortcut) {
    return '$shortcut per salvare';
  }

  @override
  String get checkInSentimentDelightful => 'Splendido';

  @override
  String get checkInSentimentDifficult => 'Difficile';

  @override
  String get checkInSentimentGood => 'Bene';

  @override
  String get checkInSentimentLabel => 'Com\'è andata?';

  @override
  String get checkInSentimentNeutral => 'Neutro';

  @override
  String get checkInSentimentOptional =>
      'Facoltativo. L’agente non lo compila mai.';

  @override
  String get checkInSentimentStrained => 'Teso';

  @override
  String get checkInSourceCall =>
      'Dalla chiamata che hai fatto da questa pagina. Tutto è modificabile.';

  @override
  String get checkInSourceDictation =>
      'Da quello che hai detto nella registrazione. Tutto è modificabile.';

  @override
  String get checkInSourceMessage =>
      'Dal messaggio che hai inviato da questa pagina. Tutto è modificabile.';

  @override
  String checkInSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String checkInSpokenSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondi',
      one: '1 secondo',
    );
    return '$_temp0';
  }

  @override
  String get checkInStartedLabel => 'Inizio';

  @override
  String get checkInStatusPaused => 'In pausa';

  @override
  String get checkInStatusRecording => 'Registrazione in corso';

  @override
  String get checkInTakeRemoved => 'Registrazione rimossa';

  @override
  String get checkInTakeWordsFollow =>
      'Puoi già salvare: le parole arriveranno dopo.';

  @override
  String checkInTimeChipSemantics(String time) {
    return 'Inizio: $time. Cambia';
  }

  @override
  String get checkInTopicsHint => 'Separati da virgole, ad es. lavoro, viaggi';

  @override
  String get checkInTopicsLabel => 'Argomenti';

  @override
  String get checkInTranscriptionUnavailableTitle =>
      'Nessun modello di trascrizione configurato';

  @override
  String get checkInTranscriptMissingBody =>
      'La tua registrazione resta salvata nel diario, anche se scarti questo check-in. Riprova tra un momento.';

  @override
  String get checkInTranscriptUnavailable =>
      'Scegli un profilo di inferenza predefinito con un modello di trascrizione nelle impostazioni IA, oppure scrivi il tuo check-in.';

  @override
  String checkInTypeChipSemantics(String type) {
    return 'Tipo: $type. Cambia';
  }

  @override
  String get checkInTypeInstead => 'Scrivi invece';

  @override
  String checkInWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parole',
      one: '1 parola',
    );
    return '$_temp0';
  }

  @override
  String get checklistAddAnother => 'Aggiungi un’altra checklist';

  @override
  String get checklistAddItem => 'Aggiungi elemento';

  @override
  String checklistAiConfidenceLabel(String level) {
    return 'Confidenza: $level';
  }

  @override
  String get checklistAiMarkComplete => 'Segna come completato';

  @override
  String get checklistAiSuggestionBody =>
      'Questo articolo sembra essere completato:';

  @override
  String get checklistAiSuggestionTitle => 'AI Suggerimento';

  @override
  String checklistAllDoneCount(int count) {
    return 'Tutto completato ($count)';
  }

  @override
  String checklistArchivedCount(int count) {
    return 'Archiviati: $count';
  }

  @override
  String get checklistCollapseTooltip => 'Colpisco';

  @override
  String checklistCompletedShort(int completed, int total) {
    return '$completed/$total fatto';
  }

  @override
  String get checklistCopied => 'Checklist copiata';

  @override
  String get checklistCopyAsText => 'Copia come testo';

  @override
  String get checklistDelete => 'Eliminare la lista di controllo?';

  @override
  String get checklistDeleteAction => 'Elimina checklist';

  @override
  String checklistDoneCount(int count) {
    return 'Completati: $count';
  }

  @override
  String get checklistExpandTooltip => 'Espulsione';

  @override
  String get checklistExportFailed => 'Esportazione fallita';

  @override
  String checklistItemApprovedInChat(String date) {
    return 'Approvato da te nella chat · $date';
  }

  @override
  String get checklistItemArchived => 'Articolo archiviato';

  @override
  String get checklistItemArchiveUndo => 'Annulla';

  @override
  String get checklistItemDeleteCancel => 'Annullamento';

  @override
  String get checklistItemDeleteConfirm => 'Conferma';

  @override
  String get checklistItemDeleted => 'Articolo cancellato';

  @override
  String get checklistItemDeleteWarning =>
      'Questa azione non può essere annullata.';

  @override
  String get checklistItemHint => 'Che cosa c’è da fare?';

  @override
  String get checklistItemsReorder => 'Riordina gli elementi';

  @override
  String get checklistItemSwipeArchive => 'Archivia';

  @override
  String get checklistItemSwipeDelete => 'Elimina';

  @override
  String get checklistItemSwipeRestore => 'Ripristina';

  @override
  String get checklistNothingToExport => 'Nessun articolo da esportare';

  @override
  String get checklistRename => 'Rinomina';

  @override
  String get checklistRenameTitle => 'Come si chiama?';

  @override
  String get checklistShare => 'Condividi';

  @override
  String checklistShowAllOpen(int count) {
    return 'Mostra tutti gli elementi aperti ($count)';
  }

  @override
  String get checklistsReorder => 'Riordina le checklist';

  @override
  String citationSource(String number) {
    return 'Fonte $number';
  }

  @override
  String get clearButton => 'Cancella';

  @override
  String get colorCustomLabel => 'Personalizzato';

  @override
  String get colorLabel => 'Colore';

  @override
  String get commandPaletteGoTo => 'Vai a';

  @override
  String get commandPaletteNoResults =>
      'Nessun comando disponibile corrisponde alla tua ricerca';

  @override
  String get commandPaletteNothingFound =>
      'Niente corrisponde alla tua ricerca';

  @override
  String get commandPaletteSearchEverythingHint =>
      'Cerca comandi, attività, voci, progetti, eventi e persone';

  @override
  String get commandPaletteSearchHint => 'Comandi di ricerca...';

  @override
  String get commandPaletteSimilarTitles => 'Titoli simili';

  @override
  String get commandPaletteTitle => 'tavolozza dei comandi';

  @override
  String get commonError => 'Errore';

  @override
  String get commonLoading => 'Caricamento...';

  @override
  String get commonUnknown => 'Sconosciuto';

  @override
  String get companionCardCollapse => 'Comprimi';

  @override
  String get companionCardCustomize => 'Personalizza';

  @override
  String get companionCardDemo => 'Dimensione demo';

  @override
  String get companionCardDockedLabel =>
      'Compagno. Cambia la dimensione o nascondilo dalle sue opzioni.';

  @override
  String get companionCardExpand => 'Espandi';

  @override
  String get companionCardHide => 'Nascondi';

  @override
  String get companionCardLabel =>
      'Compagno. Trascina per spostare; cambia la dimensione dalle sue opzioni.';

  @override
  String get companionCardLarge => 'Grande';

  @override
  String get companionCardOptions => 'Opzioni del compagno';

  @override
  String get companionCardReset => 'Ripristina posizione e dimensione';

  @override
  String get companionCardResize => 'Ridimensiona';

  @override
  String get companionCardSmall => 'Piccolo';

  @override
  String get companionCardUsualSize => 'Dimensione abituale';

  @override
  String get companionSettingsAdvancedLabel => 'Avanzate';

  @override
  String get companionSettingsCharacterAunt => 'Zia';

  @override
  String get companionSettingsCharacterDescription =>
      'Chi ti fa compagnia. Ogni personaggio ha i suoi vestiti; pelle, colore dei capelli e pepe restano come li hai scelti.';

  @override
  String get companionSettingsCharacterGrandpa => 'Nonno';

  @override
  String get companionSettingsCharacterLabel => 'Personaggio';

  @override
  String get companionSettingsCharacterLotti => 'Lotti';

  @override
  String get companionSettingsCharacterUncle => 'Zio';

  @override
  String get companionSettingsEyeColourAmber => 'Ambra';

  @override
  String get companionSettingsEyeColourBlue => 'Azzurro';

  @override
  String get companionSettingsEyeColourBrown => 'Castano';

  @override
  String get companionSettingsEyeColourDarkBrown => 'Castano scuro';

  @override
  String get companionSettingsEyeColourGreen => 'Verde';

  @override
  String get companionSettingsEyeColourGrey => 'Grigio';

  @override
  String get companionSettingsEyeColourHazel => 'Nocciola';

  @override
  String get companionSettingsEyeColourLabel => 'Colore degli occhi';

  @override
  String get companionSettingsFaceGroup => 'Pelle e occhi';

  @override
  String get companionSettingsHairColourAuburn => 'Ramato';

  @override
  String get companionSettingsHairColourBlack => 'Nero';

  @override
  String get companionSettingsHairColourBlue => 'Blu';

  @override
  String get companionSettingsHairColourBrown => 'Castano';

  @override
  String get companionSettingsHairColourGrey => 'Grigio';

  @override
  String get companionSettingsHairColourLabel => 'Colore dei capelli';

  @override
  String get companionSettingsHairColourLavender => 'Lavanda';

  @override
  String get companionSettingsHairColourPink => 'Rosa';

  @override
  String get companionSettingsHairColourSilver => 'Argento';

  @override
  String get companionSettingsHairColourWhite => 'Bianco';

  @override
  String get companionSettingsHairGroup => 'Capelli';

  @override
  String get companionSettingsHairStyleAfro => 'Afro';

  @override
  String get companionSettingsHairStyleBalding => 'Calvo in cima';

  @override
  String get companionSettingsHairStyleBob => 'Caschetto';

  @override
  String get companionSettingsHairStyleBun => 'Chignon';

  @override
  String get companionSettingsHairStyleCurls => 'Ricci';

  @override
  String get companionSettingsHairStyleLabel => 'Acconciatura';

  @override
  String get companionSettingsHairStyleLocs => 'Dreadlocks';

  @override
  String get companionSettingsHairStyleLong => 'Lunghi';

  @override
  String get companionSettingsHairStylePonytail => 'Coda';

  @override
  String get companionSettingsHairStyleShort => 'Corti';

  @override
  String get companionSettingsHairStyleWaves => 'Mossi';

  @override
  String get companionSettingsHearMe => 'Ascoltami';

  @override
  String get companionSettingsOutfitDescription =>
      'Scegli un vestito da tenere, oppure ricevine uno nuovo ogni volta che apri l\'app.';

  @override
  String get companionSettingsOutfitEveryday => 'Quotidiano';

  @override
  String get companionSettingsOutfitFestival => 'Festival';

  @override
  String get companionSettingsOutfitGarden => 'Giardino';

  @override
  String get companionSettingsOutfitJazz => 'Jazz';

  @override
  String get companionSettingsOutfitLabel => 'Vestito';

  @override
  String get companionSettingsOutfitLavender => 'Lavanda';

  @override
  String get companionSettingsOutfitMarket => 'Giorno di mercato';

  @override
  String get companionSettingsOutfitNight => 'Serata fuori';

  @override
  String get companionSettingsOutfitRock => 'Rock';

  @override
  String get companionSettingsOutfitSeaside => 'Al mare';

  @override
  String get companionSettingsOutfitSkate => 'Skatepark';

  @override
  String get companionSettingsOutfitSnow => 'Giorno di neve';

  @override
  String get companionSettingsOutfitStage => 'Palco';

  @override
  String get companionSettingsOutfitStudio => 'Studio';

  @override
  String get companionSettingsOutfitSurprise => 'Sorprendimi';

  @override
  String get companionSettingsOutfitWeekend => 'Weekend';

  @override
  String get companionSettingsOutfitWinter => 'Inverno';

  @override
  String get companionSettingsSassCheeky => 'Malizia';

  @override
  String get companionSettingsSassDescription =>
      'Come il tuo personaggio reagisce a quello che ti legge: un incoraggiamento caloroso, una presa in giro birichina o pepe al completo, occhi al cielo e sguardo da sopra gli occhiali.';

  @override
  String get companionSettingsSassLabel => 'Pepe';

  @override
  String get companionSettingsSassSassy => 'Sfacciataggine';

  @override
  String get companionSettingsSassWarm => 'Calore';

  @override
  String companionSettingsSkinTone(int number) {
    return 'Carnagione $number';
  }

  @override
  String get companionSettingsSkinToneLabel => 'Carnagione';

  @override
  String get companionSettingsSpeakRepliesTitle =>
      'Rispondere ad alta voce alle domande vocali';

  @override
  String get companionSettingsTabLook => 'Aspetto';

  @override
  String get companionSettingsTabPersonality => 'Personalità';

  @override
  String get companionSettingsVoiceDescription =>
      'Chiedi qualcosa a voce e il tuo personaggio risponde ad alta voce. Una domanda scritta riceve sempre una risposta scritta.';

  @override
  String get companionSettingsVoiceLabel => 'Voce';

  @override
  String get completeHabitFailButton => 'Mancato';

  @override
  String get completeHabitSkipButton => 'Salta';

  @override
  String get completeHabitSuccessButton => 'Successo';

  @override
  String get configFlagDailyOsOnboardingEnabled =>
      'Passaggio giornaliero del sistema operativo';

  @override
  String get configFlagDailyOsOnboardingEnabledDescription =>
      'Guida chi usa Daily OS per la prima volta attraverso un vero check-in che trasforma la voce in un’attività e in un piano della giornata.';

  @override
  String get configFlagEnableAiStreaming =>
      'Attiva lo streaming AI per le azioni di attività';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Risposte dell\'intelligenza artificiale per le azioni correlate al compito. Spegnere le risposte del buffer e mantenere l\'interfaccia utente più fluida.';

  @override
  String get configFlagEnableAiSummaryTts => 'Lettura ad alta voce';

  @override
  String get configFlagEnableAiSummaryTtsDescription =>
      'Mostra i pulsanti dell\'altoparlante su riepiloghi, risposte della chat e schede del tuo coach, e lascia parlare il tuo coach. Se è disattivato, l\'app non ha voce.';

  @override
  String get configFlagEnableCompanion => 'Compagno';

  @override
  String get configFlagEnableCompanionDescription =>
      'Mostra accanto al riassunto AI un personaggio che lo legge ad alta voce, con la bocca a tempo con la voce. Richiede «Lettura ad alta voce».';

  @override
  String get configFlagEnableDailyOs => 'Abilita DailyOS';

  @override
  String get configFlagEnableDailyOsDescription =>
      'Mostra DailyOS nella navigazione principale.';

  @override
  String get configFlagEnableDashboardsPage => 'Attivare la pagina Dashboards';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Mostra la pagina Dashboards nella navigazione principale. Visualizza i tuoi dati e approfondimenti in dashboard personalizzabili.';

  @override
  String get configFlagEnableEvents => 'Abilita eventi';

  @override
  String get configFlagEnableEventsDescription =>
      'Mostra la funzione Eventi per creare, tracciare e gestire eventi nel tuo diario.';

  @override
  String get configFlagEnableForkHealing => 'Guarigione dell\'agente Fork';

  @override
  String get configFlagEnableForkHealingDescription =>
      'Ricomponi le cronologie divergenti degli agenti dovute all\'uso su più dispositivi, unendole al prossimo risveglio.';

  @override
  String get configFlagEnableFrontAgent => 'Chat con il compagno';

  @override
  String get configFlagEnableFrontAgentDescription =>
      'Un unico posto per chiedere qualsiasi cosa: il compagno trova l’agente di attività, obiettivo, progetto o persona che lo sa e riporta la sua risposta. Sperimentale.';

  @override
  String get configFlagEnableHabitsPage => 'Attivare la pagina Habits';

  @override
  String get configFlagEnableHabitsPageDescription =>
      'Mostra la pagina Habits nella navigazione principale. Traccia e gestisci le tue abitudini quotidiane qui.';

  @override
  String get configFlagEnableHomeWidgets => 'Widget della schermata Home';

  @override
  String get configFlagEnableHomeWidgetsDescription =>
      'Mostra i pulsanti di cattura, le attività in scadenza e le abitudini di oggi nei widget della schermata Home di iPhone e iPad.';

  @override
  String get configFlagEnableLogging => 'Abilita la registrazione';

  @override
  String get configFlagEnableLoggingDescription =>
      'Abilitare logging dettagliato per scopi di debug. Questo può avere un impatto sulle prestazioni.';

  @override
  String get configFlagEnableMatrix => 'Attiva la sincronizzazione Matrix';

  @override
  String get configFlagEnableMatrixDescription =>
      'Abilitare l\'integrazione Matrix per sincronizzare le voci tra i dispositivi e con altri utenti Matrix.';

  @override
  String get configFlagEnableNotificationsDescription =>
      'Ricevi notifiche per promemoria, aggiornamenti e eventi importanti.';

  @override
  String get configFlagEnableProjects => 'Attivare i progetti';

  @override
  String get configFlagEnableProjectsDescription =>
      'Mostra le caratteristiche di gestione del progetto per l\'organizzazione dei compiti in progetti.';

  @override
  String get configFlagEnableQueryChat => 'Chat attività';

  @override
  String get configFlagEnableQueryChatDescription =>
      'Mostra le chat per attività, progetti e categorie.';

  @override
  String get configFlagEnableRelationships => 'Attiva la pagina Persone';

  @override
  String get configFlagEnableRelationshipsDescription =>
      'Mostra la scheda Persone per coltivare le tue relazioni personali.';

  @override
  String get configFlagEnableSessionRatings =>
      'Attiva le valutazioni delle sessioni';

  @override
  String get configFlagEnableSessionRatingsDescription =>
      'Prompt per una rapida valutazione di sessione quando si ferma un timer.';

  @override
  String get configFlagEnableTaskDocuments => 'Documenti delle attività';

  @override
  String get configFlagEnableTaskDocumentsDescription =>
      'Le attività possono contenere documenti Markdown; l\'agente dell\'attività e la sua chat li scrivono e li rivedono quando lo chiedi. Sperimentale.';

  @override
  String get configFlagEnableTimeTunnel => 'Tunnel del tempo';

  @override
  String get configFlagEnableTimeTunnelDescription =>
      'Torna indietro nel tuo ultimo anno: progetti, viaggi e persone scorrono come correnti di luce. Ha un posto tutto suo nella navigazione.';

  @override
  String get configFlagEnableTooltip => 'Abilitare i tooltip';

  @override
  String get configFlagEnableTooltipDescription =>
      'Mostra utili tooltips in tutta l\'app per guidarti attraverso le funzionalità.';

  @override
  String get configFlagEnableUnifiedGoals =>
      'Attiva la pagina Obiettivi unificata';

  @override
  String get configFlagEnableUnifiedGoalsDescription =>
      'Mostra la pagina Obiettivi unificata nella navigazione principale: obiettivi con le loro abitudini, un\'unica superficie per entrambi.';

  @override
  String get configFlagEnableVoiceNoteInbox => 'Note vocali nella campanella';

  @override
  String get configFlagEnableVoiceNoteInboxDescription =>
      'Elenca le note vocali senza attività sotto le tue notifiche, per trasformarle in un\'attività o ignorarle.';

  @override
  String get configFlagEnableWhatsNew => 'Mostra cosa è nuovo';

  @override
  String get configFlagEnableWhatsNewDescription =>
      'Evidenzia nuove funzionalità e modifiche all\'interno dell\'albero Impostazioni.';

  @override
  String get configFlagEnableYearInSpaceDescription =>
      'Vola nel tuo ultimo anno in 3D, con il tuo compagno: un anello per ogni mese e i tuoi ricordi su lastre di vetro. Si apre dalle impostazioni.';

  @override
  String get configFlagHomeWidgetTitles => 'Titoli delle attività nei widget';

  @override
  String get configFlagHomeWidgetTitlesDescription =>
      'Mostra i titoli delle attività in scadenza nei widget della schermata Home, dove chiunque veda il telefono può leggerli.';

  @override
  String get configFlagPrivate => 'Mostrare voci private?';

  @override
  String get configFlagPrivateDescription =>
      'Abilitare questo per rendere le vostre voci private per impostazione predefinita. Le voci private sono visibili solo a voi.';

  @override
  String get configFlagRecordLocation => 'Luogo di registrazione';

  @override
  String get configFlagRecordLocationDescription =>
      'Registra automaticamente la tua posizione con nuove voci. Questo aiuta con l\'organizzazione basata sulla posizione e la ricerca.';

  @override
  String get configFlagResendAttachments => 'Rispondere agli allegati';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Abilita questo per rivendere automaticamente gli upload di allegati falliti quando la connessione viene ripristinata.';

  @override
  String get conflictAddToText => 'Aggiungi al tuo testo';

  @override
  String get conflictApplyFailedTitle =>
      'Non è possibile applicare la risoluzione';

  @override
  String conflictBannerAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni fa',
      one: '1 giorno fa',
    );
    return '$_temp0';
  }

  @override
  String conflictBannerAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h fa',
      one: '1 h fa',
    );
    return '$_temp0';
  }

  @override
  String get conflictBannerAgoJustNow => 'solo ora';

  @override
  String conflictBannerAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min fa',
      one: '1 minuto fa',
    );
    return '$_temp0';
  }

  @override
  String conflictChangedWhileDeciding(String changes) {
    return 'Cambiato mentre decidevi: $changes. Controlla ancora una volta.';
  }

  @override
  String get conflictCombineStartFrom => 'Iniziare da';

  @override
  String conflictDeletedName(String name) {
    return 'Eliminato: $name';
  }

  @override
  String get conflictDeleteEverywhere => 'Elimina su tutti i dispositivi';

  @override
  String get conflictDetailEntryNotFoundTitle => 'Entrata non trovata';

  @override
  String get conflictDetailLoadErrorTitle => 'Non poteva caricare i conflitti';

  @override
  String get conflictDetailNotFoundTitle => 'Conflitto non trovato';

  @override
  String conflictDetailsFollow(String differences) {
    return '$differences. Seguono la versione da cui parti.';
  }

  @override
  String conflictDetailsSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altri dettagli sono uguali su entrambi.',
      one: '1 altro dettaglio è uguale su entrambi.',
    );
    return '$_temp0';
  }

  @override
  String conflictDetailsSameAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altri dettagli sono uguali su tutti.',
      one: '1 altro dettaglio è uguale su tutti.',
    );
    return '$_temp0';
  }

  @override
  String get conflictDeviceOther => 'Un altro dispositivo';

  @override
  String get conflictDeviceThisComputer => 'Questo computer';

  @override
  String get conflictDeviceThisMac => 'Questo Mac';

  @override
  String get conflictDeviceThisPhone => 'Questo telefono';

  @override
  String conflictDifferencesUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ancora $count differenze da vedere',
      one: 'Ancora 1 differenza da vedere',
    );
    return '$_temp0';
  }

  @override
  String get conflictEditedByYou => 'Modificato da te';

  @override
  String get conflictEditText => 'Modifica testo';

  @override
  String get conflictEntryChangedTitle =>
      'La voce è cambiata nel frattempo — controlla di nuovo la differenza';

  @override
  String get conflictFieldArchived => 'Archiviato';

  @override
  String get conflictFieldBody => 'Corpo';

  @override
  String get conflictFieldCadence => 'Ogni quanto sentirsi';

  @override
  String get conflictFieldCategory => 'Categoria';

  @override
  String get conflictFieldChecked => 'Fatto';

  @override
  String get conflictFieldCover => 'Immagine di copertina';

  @override
  String get conflictFieldDayPlan => 'Piano del giorno';

  @override
  String get conflictFieldDescription => 'Descrizione';

  @override
  String get conflictFieldDueDate => 'Data di scadenza';

  @override
  String get conflictFieldDuration => 'Durata';

  @override
  String get conflictFieldEnd => 'Fine';

  @override
  String get conflictFieldEstimate => 'Stima';

  @override
  String get conflictFieldFlag => 'Bandiera';

  @override
  String get conflictFieldImportant => 'Importante';

  @override
  String get conflictFieldIntensity => 'Intensità provata';

  @override
  String get conflictFieldInteraction => 'Tipo di contatto';

  @override
  String get conflictFieldMemory => 'Ricordo';

  @override
  String get conflictFieldNovelty => 'Novità';

  @override
  String get conflictFieldOther => 'Altri dettagli';

  @override
  String get conflictFieldOutcome => 'Esito';

  @override
  String get conflictFieldPlace => 'Luogo';

  @override
  String get conflictFieldPriority => 'Priorità';

  @override
  String get conflictFieldPrivate => 'Privato';

  @override
  String get conflictFieldRatingAnswers => 'Risposte';

  @override
  String get conflictFieldStarred => 'Preferito';

  @override
  String get conflictFieldStars => 'Stelle';

  @override
  String get conflictFieldStart => 'Iniziare';

  @override
  String get conflictFieldStatus => 'Stato';

  @override
  String get conflictFieldTitle => 'Titolo';

  @override
  String get conflictFieldTranscripts => 'Trascrizioni';

  @override
  String get conflictFieldValue => 'Valore';

  @override
  String get conflictFlagFollowUp => 'Seguire necessario';

  @override
  String get conflictFlagImport => 'Importato';

  @override
  String get conflictFlagNone => 'Nessuno';

  @override
  String get conflictFormattingDiffers => 'La formattazione è diversa';

  @override
  String get conflictGoalFollowsCoach =>
      'Decide il coach dell’obiettivo quale delle due resta. Per cambiare l’obiettivo, aprilo.';

  @override
  String get conflictKeepEntry => 'Tieni voce';

  @override
  String get conflictKeepTask => 'Tieni attività';

  @override
  String get conflictLabelUnavailable => 'Etichetta non disponibile';

  @override
  String get conflictLeadBothDeleted =>
      'Eliminato su tutti i dispositivi che hanno modificato la voce: non c’è nulla da decidere.';

  @override
  String conflictLeadDeletion(String edited, String deleted) {
    return 'Modificato: $edited. Eliminato: $deleted. Ecco cosa terresti.';
  }

  @override
  String conflictLeadParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Modificato su $count dispositivi. Parti dalla versione più recente e prendi parti delle altre.',
      two: 'Modificato su due dispositivi. Parti dalla versione più recente e prendi parti dell’altra.',
    );
    return '$_temp0';
  }

  @override
  String get conflictLeadResolved =>
      'Già risolto. Ecco la voce com’è ora su questo dispositivo, in sola lettura.';

  @override
  String get conflictLeadResolvedDeleted =>
      'Già risolto. La voce è stata eliminata.';

  @override
  String get conflictLeadSame =>
      'Le versioni dicono la stessa cosa: non c’è nulla da decidere.';

  @override
  String get conflictLeadTypes =>
      'Le versioni sono tipi di voce diversi. Scegli quale tenere.';

  @override
  String conflictListConflictFrom(String time) {
    return 'Conflitto: $time';
  }

  @override
  String conflictListFieldsDiffer(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Differenze: $fields',
      one: 'Differenza: $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsDifferToo(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Altre differenze: $fields',
      one: 'Altra differenza: $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsJoin(String fields, String last) {
    return '$fields e $last';
  }

  @override
  String get conflictListKept => 'Tutte le versioni restano finché non decidi.';

  @override
  String get conflictListPrivateEntry => 'Voce privata';

  @override
  String get conflictListsJoined =>
      'Gli elenchi sono diversi. Il contenuto di ciascuno resta.';

  @override
  String get conflictListTextMissing => 'Senza questo testo';

  @override
  String get conflictListVersionsAgree =>
      'Tutte le versioni dicono la stessa cosa';

  @override
  String get conflictNext => 'Conflitto successivo';

  @override
  String get conflictNothingRemoved =>
      'Non viene rimosso nulla finché non scegli.';

  @override
  String conflictNotificationBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le voci $count sono state modificate su due dispositivi',
      one: '1 voce è stata modificata su due dispositivi',
    );
    return '$_temp0';
  }

  @override
  String get conflictNotificationTitle =>
      'Sync ha bisogno della tua recensione';

  @override
  String get conflictPageTitle => 'Sincronizzazione del conflitto';

  @override
  String get conflictPartAllTexts => 'tutti i testi';

  @override
  String get conflictPartBothTexts => 'entrambi i testi';

  @override
  String get conflictPartEditedByYou => '1 modificata da te';

  @override
  String conflictPartsAllFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tutte le $count parti da',
      two: 'Entrambe le parti da',
      one: 'Da',
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'questo telefono',
        'thisDevice': 'questo dispositivo',
        'thisMac': 'questo Mac',
        'thisComputer': 'questo computer',
        'unknown': 'un altro dispositivo',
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
        'thisPhone': 'questo telefono',
        'thisDevice': 'questo dispositivo',
        'thisMac': 'questo Mac',
        'thisComputer': 'questo computer',
        'unknown': 'un altro dispositivo',
        'other': '$name',
      },
    );
    return '$count da $_temp0';
  }

  @override
  String get conflictPassage => 'questo passaggio';

  @override
  String get conflictPassageAdd => 'Aggiungi';

  @override
  String conflictPassageHereOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'questo telefono',
        'thisDevice': 'questo dispositivo',
        'thisMac': 'questo Mac',
        'thisComputer': 'questo computer',
        'unknown': 'un altro dispositivo',
        'other': '$name',
      },
    );
    return 'In questo punto su $_temp0';
  }

  @override
  String get conflictPassageLeaveOut => 'Togli';

  @override
  String conflictPassageOnlyOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'questo telefono',
        'thisDevice': 'questo dispositivo',
        'thisMac': 'questo Mac',
        'thisComputer': 'questo computer',
        'unknown': 'un altro dispositivo',
        'other': '$name',
      },
    );
    return 'Solo su $_temp0';
  }

  @override
  String conflictPosition(int position, int total) {
    return '$position di $total';
  }

  @override
  String conflictSavedName(String name) {
    return 'Salvato: $name';
  }

  @override
  String get conflictSaveEntry => 'Salva voce';

  @override
  String get conflictSaveTask => 'Salva attività';

  @override
  String get conflictsDoneDescription =>
      'Ciò che hai tenuto arriva sugli altri dispositivi con la prossima sincronizzazione.';

  @override
  String get conflictsDoneTitle => 'Nessun conflitto rimasto';

  @override
  String get conflictsEmptyDescription =>
      'Tutto è in sincronia in questo momento. Gli elementi recuperati rimangono disponibili nell\'altro filtro.';

  @override
  String get conflictsEmptyTitle => 'Nessun conflitto rilevato';

  @override
  String get conflictSettle => 'Chiudi conflitto';

  @override
  String get conflictShowNextDifference => 'Mostra la prossima differenza';

  @override
  String get conflictsResolved => 'Risolto';

  @override
  String get conflictsUnresolved => 'Irrisolto';

  @override
  String conflictSwapSemantics(String field, String value, String device) {
    return 'Usa $field: $value, $device';
  }

  @override
  String get conflictUseAllTexts => 'Usa tutti i testi';

  @override
  String get conflictUseBothTexts => 'Usa entrambi i testi';

  @override
  String get conflictUseOneText => 'Usa un solo testo';

  @override
  String get conflictValueAbsent => 'Non impostato';

  @override
  String get conflictValueNo => 'No';

  @override
  String get conflictValueNoCategory => 'Nessuna categoria';

  @override
  String get conflictValueNoFlag => 'Nessun contrassegno';

  @override
  String get conflictValueNoLabels => 'Nessuna etichetta';

  @override
  String get conflictValueNotArchived => 'Non archiviato';

  @override
  String get conflictValueNotChecked => 'Non fatto';

  @override
  String get conflictValueNotImportant => 'Non segnato come importante';

  @override
  String get conflictValueNotPrivate => 'Non privato';

  @override
  String get conflictValueNotStarred => 'Non preferito';

  @override
  String conflictValueStars(String stars) {
    return '$stars stelle su 5';
  }

  @override
  String get conflictValueYes => 'Sì';

  @override
  String conflictVersionArrived(String devices) {
    return 'Mentre decidevi è arrivata un’altra versione, da: $devices. Controlla le differenze ancora una volta.';
  }

  @override
  String get conflictVersionDeleted => 'Cancellato';

  @override
  String get conflictVersionEdited => 'Modificato';

  @override
  String get contactChannelLabelLabel => 'Etichetta (facoltativa)';

  @override
  String get contactChannelTypeEmail => 'E-mail';

  @override
  String get contactChannelTypeMessaging => 'Messaggistica';

  @override
  String get contactChannelTypeMobile => 'Cellulare';

  @override
  String get contactChannelTypePhone => 'Telefono';

  @override
  String get contactChannelValueLabel => 'Numero o indirizzo';

  @override
  String get contactUsDiscordLabel => 'Discord';

  @override
  String get contactUsEmailSubject => 'Feedback su Lotti';

  @override
  String get contactUsGithubLabel => 'GitHub';

  @override
  String get contactUsLabel => 'Contattaci';

  @override
  String get copyAsMarkdown => 'Copia come Markdown';

  @override
  String get copyAsText => 'Copia come testo';

  @override
  String get correctionExampleCancel => 'Annulla';

  @override
  String correctionExamplePending(int seconds) {
    return 'Risparmio di correzione in ${seconds}s...';
  }

  @override
  String get correctionExamplesEmpty =>
      'Ancora nessuna correzione. Modificare un elemento della lista di controllo per aggiungere il tuo primo esempio.';

  @override
  String get correctionExamplesSectionDescription =>
      'Quando si corregge manualmente gli elementi della lista di controllo, queste correzioni vengono salvate qui e utilizzate per migliorare i suggerimenti AI.';

  @override
  String get correctionExamplesSectionTitle =>
      'Esempi di correzione della lista di controllo';

  @override
  String correctionExamplesWarning(int count, int max) {
    return 'Avete correzioni $count. Solo il più recente $max sarà utilizzato nei prompt AI. Considerate l\'eliminazione di esempi vecchi o ridondanti.';
  }

  @override
  String get coverArtChipActive => 'Copertina';

  @override
  String get coverArtChipSet => 'Imposta copertina';

  @override
  String get coverArtGenerationComplete => 'Coprire l\'arte pronta!';

  @override
  String get coverArtGenerationDismissHint =>
      'È possibile chiudere questo — la generazione continua in background';

  @override
  String get coverArtPasteFailed => 'Impossibile incollare la copertina';

  @override
  String get coverArtPasteFromClipboard => 'Incolla come copertina';

  @override
  String get coverArtPasteFromClipboardHint =>
      'Usa l\'immagine negli appunti come copertina di questa attività.';

  @override
  String get createButton => 'Crea';

  @override
  String get createCategoryTitle => 'Crea categoria';

  @override
  String get createEntryLabel => 'Creare una nuova voce';

  @override
  String get createEntryTitle => 'Aggiungi';

  @override
  String get createEntryTriggerHintFull =>
      'Aggiungi una nota, una checklist, una nota vocale, un\'immagine e altro';

  @override
  String get customColor => 'Colore personalizzato';

  @override
  String get dailyOsBriefingEmpty =>
      'Per questo giorno non c\'è ancora nulla in scadenza, pianificato o registrato.';

  @override
  String dailyOsBriefingFailed(String reason) {
    return 'Non è stato possibile scrivere il briefing: $reason';
  }

  @override
  String get dailyOsBriefingIntro =>
      'A che punto è la giornata e cosa resta, scritto quando lo chiedi.';

  @override
  String get dailyOsBriefingNoModel =>
      'Configura un modello per Daily OS perché scriva il briefing.';

  @override
  String get dailyOsBriefingOpen => 'Briefing';

  @override
  String dailyOsBriefingOutdated(String time) {
    return 'Scritto: $time. La giornata è andata avanti.';
  }

  @override
  String get dailyOsBriefingReadAloud => 'Leggi il briefing ad alta voce';

  @override
  String get dailyOsBriefingTimeLabel => 'Tempo';

  @override
  String get dailyOsBriefingUnreadable =>
      'La risposta del modello non conteneva alcun riepilogo. Riprova.';

  @override
  String get dailyOsBriefingWriting => 'Sto scrivendo il briefing';

  @override
  String get dailyOsDayPlan => 'Piano giornaliero';

  @override
  String get dailyOsDayViewPanelHide => 'Nascondi la vista del giorno';

  @override
  String get dailyOsDayViewPanelShow => 'Mostra la vista del giorno';

  @override
  String get dailyOsEveningPlanBannerStart => 'Pianifica domani, 3 minuti';

  @override
  String get dailyOsEveningPlanBannerStartCta => 'Pianifica ora';

  @override
  String get dailyOsEveningPlanGoalStatement =>
      'Ogni sera il giorno dopo riceve un piano: un\'attività irrinunciabile e qualche altra.';

  @override
  String get dailyOsEveningPlanGoalTitle => 'Domani è pianificato';

  @override
  String get dailyOsEveningPlanSettingsDescription =>
      'Una breve chat che pianifica il giorno dopo: un\'attività irrinunciabile, qualche altra e un primo passo.';

  @override
  String get dailyOsEveningPlanSettingsEnable => 'Proponilo ogni sera';

  @override
  String get dailyOsEveningPlanSettingsEnableDescription =>
      'Aggiunge un obiettivo raggiunto ogni giorno in cui salvi un piano.';

  @override
  String get dailyOsEveningPlanSettingsFollow =>
      'Proponilo appena questo obiettivo è raggiunto per oggi';

  @override
  String get dailyOsEveningPlanSettingsReminder =>
      'Proponilo al più tardi alle';

  @override
  String get dailyOsEveningPlanStartNow => 'Pianifica domani';

  @override
  String get dailyOsEveningPlanTitle => 'Piano serale';

  @override
  String get dailyOsNextActivityActionFailed =>
      'L\'azione non è stata completata. La tua registrazione è ancora al sicuro: riprova.';

  @override
  String get dailyOsNextActivityDaySummary => 'Riepilogo della giornata';

  @override
  String get dailyOsNextActivityDeleteDialogBody =>
      'L\'audio e la sua trascrizione in attesa vengono rimossi da questa giornata.';

  @override
  String get dailyOsNextActivityDeleteDialogTitle =>
      'Eliminare questa registrazione?';

  @override
  String get dailyOsNextActivityDeleteRecording => 'Elimina';

  @override
  String get dailyOsNextActivityEmpty =>
      'Ancora nessuna registrazione o check-in.';

  @override
  String get dailyOsNextActivityHandled => 'Gestito';

  @override
  String dailyOsNextActivityHandledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gestiti',
      one: '$count gestito',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextActivityLoadFailed =>
      'La tua attività salvata è ancora su questo dispositivo, ma al momento non è stato possibile caricarla.';

  @override
  String get dailyOsNextActivityMissingAudio =>
      'Questa voce è conservata, ma il suo file audio non è disponibile su questo dispositivo. Ripristina il file, poi riprova.';

  @override
  String get dailyOsNextActivityNeedsAttention => 'Richiede attenzione';

  @override
  String get dailyOsNextActivityNeedsYou => 'Ti aspetta';

  @override
  String get dailyOsNextActivityOpenSetup =>
      'Apri la configurazione della trascrizione';

  @override
  String get dailyOsNextActivityPlanAvailable =>
      'Il tuo piano della giornata è disponibile.';

  @override
  String get dailyOsNextActivityPlanCreated => 'Piano creato';

  @override
  String get dailyOsNextActivityReady => 'Pronto da usare';

  @override
  String get dailyOsNextActivityRetry => 'Riprova la trascrizione';

  @override
  String get dailyOsNextActivityRetryLoad => 'Riprova a caricare';

  @override
  String get dailyOsNextActivitySaved => 'Salvato in locale';

  @override
  String get dailyOsNextActivitySetupRequired =>
      'La tua registrazione è al sicuro. Configura un modello di trascrizione audio, poi riprova.';

  @override
  String get dailyOsNextActivitySubmitted => 'Aggiunto alla giornata';

  @override
  String get dailyOsNextActivityTranscribing => 'Trascrizione in corso';

  @override
  String get dailyOsNextActivityTranscriptPending =>
      'La tua registrazione è salvata. La trascrizione è ancora in attesa.';

  @override
  String get dailyOsNextActivityUseToPlan => 'Usa per creare il piano';

  @override
  String get dailyOsNextActivityUseToRefine => 'Usa per perfezionare';

  @override
  String get dailyOsNextActivityVoiceNote => 'Nota vocale';

  @override
  String dailyOsNextActivityWaitingCount(int count) {
    return '$count in attesa';
  }

  @override
  String get dailyOsNextActivityWaitingForNetwork => 'In attesa di connessione';

  @override
  String dailyOsNextAgendaBudgetLeft(String duration) {
    return '$duration di budget disponibile';
  }

  @override
  String dailyOsNextAgendaBudgetOver(String duration) {
    return '$duration oltre il budget';
  }

  @override
  String get dailyOsNextAgendaBudgetUsed => 'budget esaurito';

  @override
  String dailyOsNextAgendaCapacityOf(String capacity) {
    return 'di $capacity';
  }

  @override
  String dailyOsNextAgendaDoneOf(int done, int total) {
    return '$done di $total fatte';
  }

  @override
  String dailyOsNextAgendaDoneRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi fatti',
      one: '1 elemento fatto',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaDue => 'In scadenza';

  @override
  String get dailyOsNextAgendaDueNotPlanned => 'In scadenza e non pianificate';

  @override
  String get dailyOsNextAgendaFocus => 'Priorità';

  @override
  String get dailyOsNextAgendaFocusClear => 'Togli la priorità';

  @override
  String get dailyOsNextAgendaFocusDone => 'Fatto';

  @override
  String get dailyOsNextAgendaFocusPick => 'Scegli la priorità del giorno';

  @override
  String dailyOsNextAgendaGoalLeft(String amount, int days, String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$amount da fare oggi',
        'week': '$amount da fare questa settimana',
        'month': '$amount da fare questo mese',
        'other': '$amount da fare · ultimi $days giorni',
      },
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextAgendaGoalReached(int days, String period, String reading) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$reading oggi',
        'week': '$reading questa settimana',
        'month': '$reading questo mese',
        'other': '$reading in $days giorni',
      },
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaHideDone => 'Nascondi gli elementi fatti';

  @override
  String dailyOsNextAgendaLeftOf(int left, int total) {
    return '$left di $total da fare';
  }

  @override
  String get dailyOsNextAgendaNoPlanTitle =>
      'Ancora nessun piano per questo giorno.';

  @override
  String get dailyOsNextAgendaNow => 'Ora';

  @override
  String get dailyOsNextAgendaPlanDone => 'Piano completato';

  @override
  String get dailyOsNextAgendaShowAll => 'Tutto';

  @override
  String get dailyOsNextAgendaShowDone => 'Mostra gli elementi fatti';

  @override
  String get dailyOsNextAgendaShowLeft => 'Cosa resta';

  @override
  String dailyOsNextAgendaSoFar(String duration) {
    return '$duration finora';
  }

  @override
  String dailyOsNextAgendaSpent(String duration) {
    return '$duration impiegato';
  }

  @override
  String get dailyOsNextAgendaStateDone => 'Fatto';

  @override
  String get dailyOsNextAgendaStateInProgress => 'In corso';

  @override
  String get dailyOsNextAgendaStateOpen => 'Aprire';

  @override
  String get dailyOsNextAgendaStateOverdue => 'Scaduto';

  @override
  String get dailyOsNextAgendaStateUntouched => 'Nessun tempo registrato';

  @override
  String dailyOsNextAgendaTimeInAll(String duration) {
    return '$duration in tutto';
  }

  @override
  String get dailyOsNextAgendaTimeNoTask => 'Senza attività';

  @override
  String get dailyOsNextAgendaTimeSpent => 'Tempo impiegato';

  @override
  String get dailyOsNextAgendaTimeSpentToday => 'Tempo impiegato oggi';

  @override
  String get dailyOsNextBlockCreateEvent => 'Crea un evento';

  @override
  String get dailyOsNextBlockCreateTask => 'Crea un\'attività';

  @override
  String get dailyOsNextBlockEditCategoryLabel => 'Categoria';

  @override
  String get dailyOsNextBlockEditFailed =>
      'Non è stato possibile aggiornare il blocco — riprovare.';

  @override
  String get dailyOsNextBlockEditNameLabel => 'Titolo';

  @override
  String get dailyOsNextBlockEditOpenEvent => 'Apri evento';

  @override
  String get dailyOsNextBlockEditOpenTask => 'Attività aperte';

  @override
  String get dailyOsNextBlockEditSave => 'Salvare le modifiche';

  @override
  String get dailyOsNextBlockEditSaved => 'Orari aggiornato.';

  @override
  String get dailyOsNextBlockEditTimeLabel => 'Inizio e fine';

  @override
  String get dailyOsNextBlockEditTitle => 'Modifica blocco';

  @override
  String get dailyOsNextBlockEditTooltip => 'Modifica blocco';

  @override
  String get dailyOsNextBlockEditWhyLabel => 'Perché quest\'orario';

  @override
  String get dailyOsNextBlockEventCreated => 'Evento creato.';

  @override
  String get dailyOsNextBlockEventCreatedNotLinked =>
      'Evento creato, ma non collegato a questo blocco.';

  @override
  String get dailyOsNextBlockEventLinked => 'Collegato all’evento.';

  @override
  String get dailyOsNextBlockEventUnlinked => 'Scollegato dall’evento.';

  @override
  String get dailyOsNextBlockLinked => 'Collegato all\'attività.';

  @override
  String get dailyOsNextBlockLinkEvent => 'Collega a un evento';

  @override
  String get dailyOsNextBlockLinkTask => 'Collega a un\'attività';

  @override
  String get dailyOsNextBlockMoveTooltip => 'Blocco di spostamento';

  @override
  String get dailyOsNextBlockRemove => 'Rimuovi dal piano';

  @override
  String get dailyOsNextBlockRemoved => 'Rimosso dal piano.';

  @override
  String get dailyOsNextBlockResizeEndTooltip => 'Regolare la fine';

  @override
  String get dailyOsNextBlockResizeStartTooltip => 'Regolare l\'inizio';

  @override
  String get dailyOsNextBlockTaskCreated => 'Attività creata.';

  @override
  String get dailyOsNextBlockTaskCreatedNotLinked =>
      'Attività creata, ma non collegata a questo blocco.';

  @override
  String get dailyOsNextBlockUnlinked => 'Scollegato dall\'attività.';

  @override
  String get dailyOsNextBlockUnlinkEvent => 'Scollega evento';

  @override
  String get dailyOsNextBlockUnlinkTask => 'Scollega attività';

  @override
  String dailyOsNextBriefingBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hai $count blocchi in programma.',
      one: 'Hai un blocco in programma.',
      zero: 'Non c\'è ancora niente in programma.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingCapacityLabel(String breakdown) {
    return 'Tempo pianificato per categoria: $breakdown';
  }

  @override
  String dailyOsNextBriefingDoneCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fatte',
      one: '$count fatta',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingDueTasks(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done di $total attività in scadenza fatte.',
      one: '$done di 1 attività in scadenza fatta.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingFocus(String title) {
    return 'Priorità: $title.';
  }

  @override
  String dailyOsNextBriefingFocusDone(String title) {
    return 'Priorità fatta: $title.';
  }

  @override
  String dailyOsNextBriefingFree(String duration) {
    return 'Hai ancora $duration a disposizione.';
  }

  @override
  String dailyOsNextBriefingFreeCaption(String duration) {
    return '$duration libero';
  }

  @override
  String get dailyOsNextBriefingFullyBooked => 'La tua giornata è al completo.';

  @override
  String dailyOsNextBriefingGoals(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done di $total obiettivi raggiunti.',
      one: '$done di 1 obiettivo raggiunto.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore',
      one: '1 ora',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHoursAndMinutes(String hours, String minutes) {
    return '$hours e $minutes';
  }

  @override
  String dailyOsNextBriefingLongest(String title, String duration) {
    return 'Il più lungo è $title, con $duration.';
  }

  @override
  String dailyOsNextBriefingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti',
      one: '1 minuto',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingMoreCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count altre',
      one: '+$count altra',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingNext(String time, String title) {
    return 'Il prossimo alle $time: $title.';
  }

  @override
  String dailyOsNextBriefingNextFocus(String time) {
    return 'Il prossimo alle $time: la tua priorità.';
  }

  @override
  String get dailyOsNextBriefingNoPlan =>
      'Non c\'è ancora un piano per questa giornata. Un breve check‑in ne creerà uno.';

  @override
  String get dailyOsNextBriefingNothingLeft =>
      'Per oggi non c\'è più niente in programma.';

  @override
  String dailyOsNextBriefingOverCaption(String duration) {
    return '$duration in eccesso';
  }

  @override
  String dailyOsNextBriefingPlannedCaption(String duration) {
    return '$duration pianificato';
  }

  @override
  String get dailyOsNextBriefingPlayTooltip => 'Ascolta la tua giornata';

  @override
  String get dailyOsNextBriefingStopTooltip => 'Ferma il riepilogo';

  @override
  String dailyOsNextBriefingTrackedCaption(String duration) {
    return '$duration registrato';
  }

  @override
  String get dailyOsNextCaptureRecordingSavedStatus => 'Registrazione salvata';

  @override
  String get dailyOsNextCapturesPanelTitle => 'Catture';

  @override
  String get dailyOsNextCategoryFilterAll => 'Tutte le categorie';

  @override
  String get dailyOsNextDayAgentStatusAttention => 'Richiede attenzione';

  @override
  String get dailyOsNextDayAgentStatusDayClosed => 'Giornata chiusa';

  @override
  String get dailyOsNextDayAgentStatusWorking => 'Pianificazione…';

  @override
  String dailyOsNextDayAgentTokensToday(int tokens) {
    return '$tokens token usati per pianificare questa giornata';
  }

  @override
  String get dailyOsNextDayBack => 'Indietro';

  @override
  String get dailyOsNextDayDeleteDialogBody =>
      'I blocchi elaborati per questo giorno saranno rimossi. Capture e le loro registrazioni audio rimangono nel tuo diario.';

  @override
  String get dailyOsNextDayDeleteDialogCancel => 'Annullamento';

  @override
  String get dailyOsNextDayDeleteDialogConfirm => 'Cancella';

  @override
  String get dailyOsNextDayDeleteDialogTitle => 'Eliminare questo piano?';

  @override
  String get dailyOsNextDayMenuDeletePlan => 'Eliminare il piano';

  @override
  String get dailyOsNextDayMenuSettings =>
      'Impostazioni del sistema operativo quotidiane';

  @override
  String get dailyOsNextDayMoreTooltip => 'Altro';

  @override
  String dailyOsNextDayOverline(String lead, String detail) {
    return '$lead · $detail';
  }

  @override
  String get dailyOsNextDayRelationToday => 'Oggi';

  @override
  String get dailyOsNextDayRelationTomorrow => 'Domani';

  @override
  String get dailyOsNextDayRelationYesterday => 'Ieri';

  @override
  String get dailyOsNextDayTitle => 'La tua giornata';

  @override
  String get dailyOsNextDayWhyChipLabel => 'Perché';

  @override
  String get dailyOsNextDraftingRetry => 'Prova di nuovo';

  @override
  String get dailyOsNextEditTitleHint => 'Modifica del titolo';

  @override
  String get dailyOsNextGenericError =>
      'C\'e\' qualcosa che non va, riprova tra un attimo.';

  @override
  String dailyOsNextKnowledgeNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cose che ho notato — recensione',
      one: '1 cosa ho notato — recensione',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapAfternoon => 'Pomeriggio';

  @override
  String get dailyOsNextMapEarlier => 'Voce precedente';

  @override
  String get dailyOsNextMapEmpty =>
      'In questo giorno non è stato registrato nulla.';

  @override
  String get dailyOsNextMapEvening => 'Sera';

  @override
  String get dailyOsNextMapHours => 'Ore del giorno';

  @override
  String get dailyOsNextMapLater => 'Voce successiva';

  @override
  String get dailyOsNextMapMorning => 'Mattina';

  @override
  String get dailyOsNextMapNoPosition => 'Nessuna posizione salvata';

  @override
  String dailyOsNextMapNoPositionBetween(String before, String after) {
    return 'Nessuna posizione salvata · $before–$after';
  }

  @override
  String get dailyOsNextMapOpenEntry => 'Apri voce';

  @override
  String get dailyOsNextMapRemovePlace => 'Rimuovi posizione';

  @override
  String get dailyOsNextMapRemovePlaceFailed =>
      'Impossibile rimuovere la posizione — riprova';

  @override
  String get dailyOsNextMapRemovePlaceMessage =>
      'La voce resta. La sua posizione viene eliminata su tutti i tuoi dispositivi e non si può recuperare.';

  @override
  String dailyOsNextMapRemovePlaceOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Altre $count voci di questo giorno sono state create qui e mantengono la loro posizione.',
      one: '1 altra voce di questo giorno è stata creata qui e mantiene la sua posizione.',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapRemovePlaceTitle => 'Rimuovere questa posizione?';

  @override
  String get dailyOsNextMapRoughPosition =>
      'Salvata solo una posizione approssimativa';

  @override
  String get dailyOsNextMapTwoFingers => 'Sposta la mappa con due dita';

  @override
  String get dailyOsNextMapWholeDay => 'Tutto il giorno';

  @override
  String get dailyOsNextPlanViewActivity => 'Attività';

  @override
  String get dailyOsNextPlanViewAgenda => 'Agenda';

  @override
  String get dailyOsNextPlanViewDay => 'Giorno';

  @override
  String get dailyOsNextPlanViewMap => 'Mappa';

  @override
  String get dailyOsNextRefineDiffDropped => 'Rimosso';

  @override
  String get dailyOsNextRefineDiffNewTask => 'Nuova attività';

  @override
  String get dailyOsNextRenameFailed => 'Non poteva rinominare — riprovare.';

  @override
  String get dailyOsNextTimelineActual => 'Effettivo';

  @override
  String get dailyOsNextTimelineArrange => 'Blocchi d\'arrangiamento';

  @override
  String get dailyOsNextTimelineArrangeShort => 'Organizza';

  @override
  String get dailyOsNextTimelineBothLanes => 'Due colonne';

  @override
  String get dailyOsNextTimelineOneLane => 'Una colonna';

  @override
  String get dailyOsNextTimelinePlanned => 'Piano';

  @override
  String dailyOsNextTimelineSessionOf(int index, int total) {
    return 'Sessione $index di $total';
  }

  @override
  String get dailyOsNextTimelineShowBoth => 'Mostra piano e reale insieme';

  @override
  String get dailyOsNextTimelineShowPaged => 'Mostra piano e vero e proprio';

  @override
  String get dailyOsNextTimelineTracked => 'tracciato';

  @override
  String dailyOsNextTimeSpentEarlierSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioni precedenti',
      one: '1 sessione precedente',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextTimeSpentShowLess => 'Mostra di meno';

  @override
  String dailyOsNextTimeSpentSummary(String duration, int completedCount) {
    return '$duration · $completedCount fatto';
  }

  @override
  String get dailyOsNextTimeSpentTitle => 'Oggi finora';

  @override
  String get dailyOsNextWeekStripNextWeek => 'Settimana successiva';

  @override
  String get dailyOsNextWeekStripPreviousWeek => 'Settimana precedente';

  @override
  String dailyOsNextWeekStripSelectDay(String date) {
    return 'Seleziona $date';
  }

  @override
  String dailyOsPlanCardChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche al piano',
      one: '1 modifica al piano',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardDay(String day) {
    return 'Piano per $day';
  }

  @override
  String get dailyOsPlanCardDiscard => 'Scarta';

  @override
  String dailyOsPlanCardDiscardChange(String title) {
    return 'Annulla la modifica a $title';
  }

  @override
  String get dailyOsPlanCardDiscarded => 'Scartato';

  @override
  String dailyOsPlanCardFill(String range) {
    return 'Riempi $range';
  }

  @override
  String get dailyOsPlanCardKeep => 'Tieni come bozza';

  @override
  String get dailyOsPlanCardKept => 'Bozza tenuta';

  @override
  String dailyOsPlanCardLeftOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività in scadenza lasciate in sospeso',
      one: '1 attività in scadenza lasciata in sospeso',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardNothing => 'Niente da salvare';

  @override
  String get dailyOsPlanCardNotSaved => 'Non salvato';

  @override
  String dailyOsPlanCardOpenDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività in scadenza non hanno spazio',
      one: '1 attività in scadenza non ha spazio',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardPutBack => 'Rimetti';

  @override
  String dailyOsPlanCardPutBackNamed(String title) {
    return 'Rimetti $title';
  }

  @override
  String dailyOsPlanCardRemove(String title) {
    return 'Rimuovi $title';
  }

  @override
  String get dailyOsPlanCardReplaced => 'Sostituito da una bozza più recente';

  @override
  String get dailyOsPlanCardReview => 'Rivedi';

  @override
  String dailyOsPlanCardSaveBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salva $count blocchi',
      one: 'Salva 1 blocco',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salva $count modifiche',
      one: 'Salva 1 modifica',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocchi salvati',
      one: '1 blocco salvato',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche salvate',
      one: '1 modifica salvata',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveLeaveOpen(int count, int open) {
    return 'Salva $count, lascia $open in sospeso';
  }

  @override
  String get dailyOsPlanCardTimeSuggested => 'Orario suggerito';

  @override
  String get dailyOsPlanCardToday => 'Piano di oggi';

  @override
  String get dailyOsPlanCardWaiting => 'Bozza non salvata';

  @override
  String dailyOsPlanChangeFrom(String time) {
    return 'Dalle $time';
  }

  @override
  String dailyOsPlannerBriefingDue(int done, int total) {
    return '$done di $total in scadenza fatte';
  }

  @override
  String dailyOsPlannerBriefingFirst(String time, String title) {
    return 'Per prima cosa alle $time: $title.';
  }

  @override
  String dailyOsPlannerBriefingGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obiettivi raggiunti',
      one: '1 obiettivo raggiunto',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingLeaving(String time) {
    return 'Uscita alle $time';
  }

  @override
  String dailyOsPlannerBriefingNow(String title, String time) {
    return 'Ora: $title, fino alle $time.';
  }

  @override
  String get dailyOsPlannerChatClose => 'Chiudi la chat';

  @override
  String get dailyOsPlannerChatEmpty =>
      'Dimmi cosa deve contenere questa giornata. Preparo il piano accanto a te e lo cambio mentre parliamo.';

  @override
  String get dailyOsPlannerChatFailedInactive =>
      'Il pianificatore di questo giorno non è attivo. Apri i suoi dettagli in alto per riprenderlo o rimuoverlo.';

  @override
  String get dailyOsPlannerChatFailedNoAnswer =>
      'Il pianificatore non ha finito la risposta. Riprova, o chiedi meno in una volta.';

  @override
  String get dailyOsPlannerChatFailedNoChat =>
      'Questo giorno passato non ha una propria chat, quindi non si può modificare qui.';

  @override
  String get dailyOsPlannerChatFailedNoModel =>
      'Nessun modello di IA è configurato per il pianificatore. Scegline uno nelle Impostazioni.';

  @override
  String get dailyOsPlannerChatHint => 'Cosa vuoi portare a termine?';

  @override
  String get dailyOsPlannerChatOpen => 'Pianifica';

  @override
  String get dailyOsPlannerChatProposed => 'Modifiche proposte';

  @override
  String get dailyOsPlannerChatReadAloud => 'Leggi la risposta ad alta voce';

  @override
  String get dailyOsPlannerChatSending => 'Sto pianificando…';

  @override
  String get dailyOsPlannerChatTitle => 'Pianificatore';

  @override
  String dailyOsPlannerGoalAskAfter(String item, String block) {
    return 'Aggiungo $item dopo $block?';
  }

  @override
  String dailyOsPlannerGoalAskAt(String item, String time) {
    return 'Aggiungo $item alle $time?';
  }

  @override
  String dailyOsPlannerGoalBehind(String title) {
    return '$title è in ritardo.';
  }

  @override
  String dailyOsPlannerGoalBehindCount(String title, String count) {
    return '$title è in ritardo, $count.';
  }

  @override
  String get dailyOsPlannerGoalNoRoom => 'Oggi non c\'è più posto per questo.';

  @override
  String dailyOsPlannerMissedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count attività pianificate non hanno tempo registrato. Dove le mettiamo?',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerMissedOne(String title, String time) {
    return '$title era previsto per le $time e non c\'è tempo registrato. Dove lo mettiamo?';
  }

  @override
  String get dailyOsPlannerOpenerAsk =>
      'Hai appuntamenti fissi prima che pianifichi la giornata?';

  @override
  String get dailyOsPlannerOpenerAskChange => 'Cosa deve cambiare?';

  @override
  String get dailyOsPlannerOpenerAskLeaving => 'Devi uscire a un\'ora precisa?';

  @override
  String get dailyOsPlannerOpenerAskWithDue =>
      'Le pianifico per prime. Hai appuntamenti fissi?';

  @override
  String dailyOsPlannerOpenerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività scadono in questo giorno:',
      one: 'Un\'attività scade in questo giorno:',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerOpenerFull(String planned) {
    return 'Tempo pianificato: $planned. La giornata è piena.';
  }

  @override
  String dailyOsPlannerOpenerLeaving(String planned, String time) {
    return 'Tempo pianificato: $planned. Esci alle $time.';
  }

  @override
  String dailyOsPlannerOpenerMore(int count) {
    return 'e altre $count';
  }

  @override
  String dailyOsPlannerOpenerOver(String planned, String over) {
    return 'Tempo pianificato: $planned, $over in più di quanto stia nella giornata.';
  }

  @override
  String get dailyOsPlannerOpenerPlanIt =>
      'Nessun appuntamento fisso, pianifica la mia giornata';

  @override
  String dailyOsPlannerOpenerPlanned(String planned, String free) {
    return 'Tempo pianificato: $planned. Tempo libero: $free.';
  }

  @override
  String get dailyOsPlannerReplyAddIt => 'Sì, aggiungilo';

  @override
  String get dailyOsPlannerReplyDone => 'Cosa ho fatto oggi?';

  @override
  String get dailyOsPlannerReplyLeave => 'Devo uscire alle…';

  @override
  String get dailyOsPlannerReplyNotToday => 'Oggi no';

  @override
  String get dailyOsPlannerReplyReplan => 'Ripianifica il resto della giornata';

  @override
  String get dailyOsPlannerReplyTooMuch => 'È troppo per un solo giorno';

  @override
  String dailyOsPlannerSayAddAfter(String item, String block) {
    return 'Aggiungi $item dopo $block';
  }

  @override
  String dailyOsPlannerSayAddAt(String item, String time) {
    return 'Aggiungi $item alle $time';
  }

  @override
  String get dailyOsPlannerTaskProposalCreate => 'Crea attività';

  @override
  String get dailyOsPlannerTaskProposalSkip => 'Salta';

  @override
  String get dailyOsSettingsChooseModelDescription =>
      'Override solo il modello di pensiero del pianificatore.';

  @override
  String get dailyOsSettingsChooseModelTitle => 'Scegli il modello override';

  @override
  String get dailyOsSettingsChooseProfileDescription =>
      'Override il profilo di inferenza completo per questo pianificatore.';

  @override
  String get dailyOsSettingsChooseProfileTitle =>
      'Scegli il profilo di Daily OS';

  @override
  String get dailyOsSettingsDataDisclosure =>
      'Daily OS invia compiti rilevanti, cattura, piani, preferenze apprese e altri contesti di pianificazione assemblati al fornitore selezionato per l\'elaborazione.';

  @override
  String get dailyOsSettingsDefaultProfileDescription =>
      'Usato da Daily OS a meno che l\'istanza planner non abbia un override.';

  @override
  String get dailyOsSettingsDefaultProfileMissing => 'Scegli un profilo';

  @override
  String get dailyOsSettingsDefaultRestored =>
      'Predefinizione giornaliera del sistema operativo ripristinata';

  @override
  String get dailyOsSettingsDirectOverrideActive =>
      'Il override del modello diretto è attivo.';

  @override
  String get dailyOsSettingsInferenceTitle =>
      'Profilo di inferenza predefinito';

  @override
  String get dailyOsSettingsInstanceCurrentSetup =>
      'Configurazione attuale del planner';

  @override
  String get dailyOsSettingsInstanceOverrideDescription =>
      'Utilizzare il profilo predefinito Daily OS, scegliere un override del profilo, o ignorare solo il modello di pensiero di questo pianificatore.';

  @override
  String get dailyOsSettingsInstanceOverrideTitle =>
      'Inferenza giornaliera del sistema operativo';

  @override
  String get dailyOsSettingsLocalDisclosure =>
      'Il punto finale selezionato è su questo dispositivo.';

  @override
  String get dailyOsSettingsMapPrecise => 'Nascondi le posizioni imprecise';

  @override
  String get dailyOsSettingsMapPreciseDescription =>
      'Nei giorni con posizioni precise, la scheda Mappa esclude quelle che possono essere sbagliate di oltre 100 m. I giorni senza posizioni precise le mantengono tutte.';

  @override
  String dailyOsSettingsModelChanged(String model) {
    return 'Daily OS ora utilizza $model';
  }

  @override
  String get dailyOsSettingsNameNudgeAction => 'Aggiungi il nome';

  @override
  String get dailyOsSettingsNameNudgeBody =>
      'L\'aggiunta di un nome preferito rende i check-in più personali. È possibile continuare a pianificare senza di esso.';

  @override
  String get dailyOsSettingsNameNudgeTitle => 'Come deve chiamarti Daily OS?';

  @override
  String dailyOsSettingsProfileChanged(String profile) {
    return 'Daily OS ora utilizza $profile';
  }

  @override
  String get dailyOsSettingsProfileOverrideActive => 'Profilo override attivo';

  @override
  String dailyOsSettingsRemoteDisclosure(String provider, String host) {
    return 'Daily OS invia il contesto di pianificazione assemblato a $provider a $host per l\'elaborazione remota.';
  }

  @override
  String get dailyOsSettingsSetupAction => 'Configura Daily OS';

  @override
  String get dailyOsSettingsSetupRequiredBody =>
      'Daily OS ha bisogno che tu scelga un fornitore prima di poter elaborare il tuo contesto di pianificazione.';

  @override
  String get dailyOsSettingsSetupRequiredTitle =>
      'Scegli un profilo di inferenza';

  @override
  String get dailyOsSettingsSubtitle =>
      'Scegli come Daily OS ti chiama e quale profilo di inferenza pianifica le tue giornate.';

  @override
  String get dailyOsSettingsTitle => 'Daily OS';

  @override
  String get dailyOsSettingsTreeSubtitle =>
      'Progettazione, personalizzazione e fornitore di AI';

  @override
  String get dailyOsSettingsUseDefault =>
      'Utilizzare l\'impostazione giornaliera del sistema operativo';

  @override
  String get dailyOsSettingsUseDefaultDescription =>
      'Segui il profilo selezionato nelle impostazioni di Daily OS.';

  @override
  String get dailyOsTodayButton => 'Oggi';

  @override
  String get dashboardActiveLabel => 'Attivo';

  @override
  String get dashboardActiveSwitchDescription =>
      'Visualizzato nella lista dei cruscotti';

  @override
  String get dashboardAddChartsTitle => 'Carte';

  @override
  String get dashboardAddHabitButton => 'Abitudini';

  @override
  String get dashboardAddHabitTitle => 'Grafico dell\'abitudine';

  @override
  String get dashboardAddHealthButton => 'Salute';

  @override
  String get dashboardAddHealthTitle => 'Carte di salute';

  @override
  String get dashboardAddMeasurementButton => 'Misure';

  @override
  String get dashboardAddMeasurementTitle => 'Aggiungere grafici di misura';

  @override
  String get dashboardAddMeasurementTooltip => 'Aggiungere la misura';

  @override
  String get dashboardAddSurveyButton => 'Questionari';

  @override
  String get dashboardAddSurveyTitle => 'Grafico dell\'indagine';

  @override
  String get dashboardAddWorkoutButton => 'Esercizi';

  @override
  String get dashboardAddWorkoutTitle => 'Carte di allenamento';

  @override
  String get dashboardAggregationApplyImmediately =>
      'Scegli un riassunto. Le modifiche si applicano immediatamente.';

  @override
  String get dashboardAggregationDailyAverage => 'Media giornaliera';

  @override
  String get dashboardAggregationDailyMax => 'Quotidiano max';

  @override
  String get dashboardAggregationDailyTotal => 'Totale giornaliero';

  @override
  String get dashboardAggregationHourlyTotal => 'Totale orario';

  @override
  String get dashboardAggregationLabel => 'Tipo di aggregazione:';

  @override
  String get dashboardAggregationTitle => 'Tipo di aggregazione';

  @override
  String get dashboardAvailableChartsDescription =>
      'Scegliere un tipo, selezionare uno o più grafici, quindi aggiungerli.';

  @override
  String get dashboardAvailableChartsTitle => 'Aggiungi grafici per tipo';

  @override
  String get dashboardCategoryLabel => 'Categoria';

  @override
  String get dashboardChartNoData => 'Nessun dato in questo intervallo';

  @override
  String get dashboardConfigurationDescription =>
      'Salvare il cruscotto, quindi copiare la configurazione JSON.';

  @override
  String get dashboardConfigurationTitle => 'Configurazione dell\'esportazione';

  @override
  String get dashboardCopyHint => 'Salva e copia configurazione del cruscotto';

  @override
  String get dashboardCopyLabel => 'Salvare e copiare JSON';

  @override
  String get dashboardCurrentChartsDescription =>
      'I grafici di misura possono essere selezionati per modificare la loro aggregazione.';

  @override
  String get dashboardCurrentChartsTitle => 'Carte su questo cruscotto';

  @override
  String get dashboardDeleteConfirm => 'Sì, elimina questa dashboard';

  @override
  String get dashboardDeleteHint => 'Cancella cruscotto';

  @override
  String get dashboardDeleteQuestion => 'Vuoi eliminare questo cruscotto?';

  @override
  String get dashboardDescriptionLabel => 'Descrizione (opzionale)';

  @override
  String get dashboardEditAggregationLabel => 'Modifica aggregazione';

  @override
  String get dashboardHealthBloodPressure => 'Pressione sanguigna';

  @override
  String get dashboardHealthDiastolic => 'Diastosi';

  @override
  String get dashboardHealthSystolic => 'Sistolica';

  @override
  String dashboardMeasurementAddButtonWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count grafici',
      one: 'Aggiungi 1 grafico',
    );
    return '$_temp0';
  }

  @override
  String dashboardMeasurementAggregationFor(String name) {
    return 'Modalità grafico per $name';
  }

  @override
  String get dashboardMeasurementAggregationHelp =>
      'Selezionare i grafici di misura. Regolare la modalità grafico sulle righe selezionate prima di aggiungere.';

  @override
  String get dashboardNameLabel => 'Nome di Dashboard';

  @override
  String get dashboardNoChartsAdded =>
      'Non sono ancora stati aggiunti grafici. Aggiungere uno qui sotto.';

  @override
  String get dashboardNoHabitsForCharts =>
      'Creare un\'abitudine prima di aggiungere grafici di abitudine.';

  @override
  String get dashboardNoMeasurablesForCharts =>
      'Creare un primo misurabile per aggiungere grafici di misura.';

  @override
  String get dashboardNotFound => 'Dashboard non trovato';

  @override
  String get dashboardPrivateLabel => 'Privato';

  @override
  String get dashboardRemoveChartLabel => 'Rimuovi il grafico';

  @override
  String get dashboardReorderChartLabel => 'Riordina grafico';

  @override
  String get dashboardTakeSurveyTooltip => 'Assumere l\'indagine';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'giudicato $verdict';
  }

  @override
  String get defaultLanguage => 'Lingua di default';

  @override
  String get deleteButton => 'Cancella';

  @override
  String get deleteDeviceLabel => 'Rimuovi dalla sincronizzazione';

  @override
  String get demoAiNudgeBody =>
      'Il mondo demo include provider di IA fittizi, quindi le azioni di IA non possono davvero funzionare qui. Collega il tuo account IA per usare l\'IA reale nella demo. La tua chiave resta in questo mondo demo, a meno che tu non la copi quando esci.';

  @override
  String get demoAiNudgeCancel => 'Non ora';

  @override
  String get demoAiNudgeConfirm => 'Configura l\'IA reale';

  @override
  String get demoAiNudgeTitle => 'L\'IA della demo è finta';

  @override
  String get demoAiSetupSuccessBody =>
      'Questo mondo demo ora usa il tuo vero account IA. La tua chiave resta qui, a meno che tu non la copi quando esci.';

  @override
  String get demoAiSetupSuccessTitle => 'L\'IA reale è attiva';

  @override
  String get demoBannerExit => 'Esci';

  @override
  String get demoBannerLabel => 'Mondo demo';

  @override
  String get demoBannerSubtitle => 'Il tuo diario resta intatto';

  @override
  String get demoCopyBody =>
      'Scegli le attività e le voci da copiare nel tuo diario.';

  @override
  String get demoCopyConfirm => 'Copia ed esci';

  @override
  String get demoCopyFailedToast =>
      'La copia del tuo lavoro della demo non è riuscita — è ancora tutto nel mondo demo, quindi puoi riprovare.';

  @override
  String get demoCopyProgress => 'Copia del tuo lavoro in corso…';

  @override
  String get demoCopySectionAiSetup => 'Configurazione IA';

  @override
  String get demoCopySectionEntries => 'Voci del diario';

  @override
  String get demoCopySectionTasks => 'Attività';

  @override
  String get demoCopySelectAll => 'Seleziona tutto';

  @override
  String get demoCopyTitle => 'Porta il tuo lavoro con te';

  @override
  String demoCopyToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi copiati nel tuo diario',
      one: '1 elemento copiato nel tuo diario',
    );
    return '$_temp0';
  }

  @override
  String get demoDeleteFailedToast =>
      'Impossibile eliminare i dati demo — riprova.';

  @override
  String get demoEnterFailedToast =>
      'Impossibile aprire il mondo demo — riprova.';

  @override
  String get demoEnteringProgress => 'Preparazione del mondo demo…';

  @override
  String get demoExitCandidatesError =>
      'Impossibile controllare il lavoro da copiare. Puoi comunque uscire dalla demo.';

  @override
  String get demoExitConfirm => 'Esci dalla demo';

  @override
  String get demoExitFailedToast => 'Impossibile uscire dalla demo — riprova.';

  @override
  String get demoExitSheetBody =>
      'Il tuo mondo demo resta salvato — puoi tornare quando vuoi.';

  @override
  String get demoExitSheetTitle => 'Uscire dalla demo?';

  @override
  String get demoExitTakeWork => 'Porta il mio lavoro con me…';

  @override
  String demoMediaDownloadCount(int completed, int total) {
    return '$completed di $total';
  }

  @override
  String get demoMediaDownloadProgress => 'Download delle immagini demo';

  @override
  String get demoMediaDownloadRetry =>
      'Impossibile scaricare alcune immagini demo. Il download verrà ritentato al prossimo avvio.';

  @override
  String demoMediaPromptDownload(String size) {
    return 'Scarica ($size)';
  }

  @override
  String demoMediaPromptMessage(String size) {
    return 'La demo include foto di esempio, un download di $size. Puoi esplorarla anche senza: al loro posto vedrai anteprime sfocate.';
  }

  @override
  String get demoMediaPromptSkip => 'Continua senza foto';

  @override
  String get demoMediaPromptTitle => 'Scaricare le foto della demo?';

  @override
  String get demoOnboardingExplore => 'Esplora con dati di esempio';

  @override
  String get demoSettingsDeleteConfirm =>
      'Eliminare il mondo demo e tutti i suoi dati?';

  @override
  String get demoSettingsDeleteTitle => 'Elimina i dati demo';

  @override
  String get demoSettingsDeleteToast => 'Dati demo eliminati';

  @override
  String get demoSettingsExitTitle => 'Esci dalla demo';

  @override
  String get demoSettingsHealthImportUnavailable =>
      'L\'importazione dei dati sulla salute non è disponibile nel mondo demo';

  @override
  String get demoSettingsInsideSubtitle =>
      'Una colonia di pinguini con attività, abitudini e progetti, e un viaggio intorno alla Terra da sorvolare';

  @override
  String get demoSettingsRealAiActiveSubtitle =>
      'L\'IA reale è configurata in questo mondo demo';

  @override
  String get demoSettingsRealAiSubtitle =>
      'Usa il tuo account IA nel mondo demo';

  @override
  String get demoSettingsRealAiTitle => 'Attiva l\'IA reale nella demo';

  @override
  String get demoSettingsResetConfirm =>
      'Ripristinare il mondo demo? Tutte le tue modifiche lì andranno perse.';

  @override
  String get demoSettingsResetTitle => 'Ripristina i dati demo';

  @override
  String get demoSettingsResumeTitle => 'Torna al mondo demo';

  @override
  String get demoSettingsSyncUnavailable =>
      'La sincronizzazione non è disponibile nel mondo demo';

  @override
  String get demoSettingsTrySubtitle =>
      'Esplora Lotti con dati di esempio — il tuo diario resta intatto';

  @override
  String get demoSettingsTryTitle => 'Prova il mondo demo';

  @override
  String get demoTryButton => 'Prova la demo';

  @override
  String get designPromptGenerationCardTitle => 'Prompt di design';

  @override
  String get designSystemActionVariantTitle => 'Con l\'azione';

  @override
  String get designSystemActivatedLabel => 'Attivato';

  @override
  String get designSystemAvatarAwayLabel => 'Via';

  @override
  String get designSystemAvatarBusyLabel => 'Occupato';

  @override
  String get designSystemAvatarConnectedLabel => 'Collegato';

  @override
  String get designSystemAvatarEnabledLabel => 'Abilitato';

  @override
  String get designSystemAvatarSizeMatrixTitle => 'Dimensioni Matrix';

  @override
  String get designSystemAvatarStatusMatrixTitle => 'Matrice di stato';

  @override
  String get designSystemBackLabel => 'Indietro';

  @override
  String get designSystemBreadcrumbCurrentLabel => 'Braccioli';

  @override
  String get designSystemBreadcrumbDesignSystemLabel =>
      'Sistema di progettazione';

  @override
  String get designSystemBreadcrumbHomeLabel => 'Inizio';

  @override
  String get designSystemBreadcrumbMobileLabel => 'Dispositivo mobile';

  @override
  String get designSystemBreadcrumbProjectsLabel => 'Progetti';

  @override
  String get designSystemBreadcrumbSampleLabel => 'Pancromo';

  @override
  String get designSystemBreadcrumbTrailTitle => 'Sentiero del pane';

  @override
  String get designSystemCalendarPickerLabel => 'Picker Calendario';

  @override
  String get designSystemCalendarViewsTitle => 'Vista del calendario';

  @override
  String get designSystemCalloutInfoSample =>
      'Un tono informativo: bordo e icona portano il colore, il messaggio resta ad alto contrasto.';

  @override
  String get designSystemCaptionDescriptionSample =>
      'Rimuovere tutti gli utenti inediti di questo progetto. Aggiungete agli utenti di pubblicarlo di nuovo.';

  @override
  String get designSystemCaptionIconLeftLabel => 'icona sinistra';

  @override
  String get designSystemCaptionIconTopLabel => 'icona superiore';

  @override
  String get designSystemCaptionNoIconLabel => 'Nessuna icona';

  @override
  String get designSystemCaptionTitleSample => 'Titolo di acquisizione';

  @override
  String get designSystemCaptionVariantsTitle => 'Varianti di captazione';

  @override
  String get designSystemCaptionWithActionsLabel => 'Con le azioni';

  @override
  String get designSystemCaptionWithoutActionsLabel => 'Senza azioni';

  @override
  String get designSystemChatInputBusyLabel => 'In attesa di una risposta';

  @override
  String get designSystemChatInputBusySample => 'Sta rispondendo…';

  @override
  String get designSystemChatInputDraftSample =>
      'Oggi pomeriggio, dalle due alle cinque, voglio prendere il treno per Berlino e finire in viaggio le slide di lunedì. Organizza tutto in modo che la dichiarazione sia fatta prima.';

  @override
  String get designSystemChatInputErrorLabel => 'Non inviato';

  @override
  String get designSystemChatInputErrorSample =>
      'Non è arrivato. Le tue parole sono ancora qui.';

  @override
  String get designSystemChatInputHelperSample =>
      'Scrivi @ per nominare una categoria';

  @override
  String get designSystemChatInputHintSample => 'Chiedi qualsiasi cosa…';

  @override
  String get designSystemChatInputIdleLabel => 'Inattivo';

  @override
  String get designSystemChatInputMentionDraftSample =>
      'Cosa è in ritardo in @La';

  @override
  String get designSystemChatInputMentionLabel =>
      'Nominare una categoria con @';

  @override
  String get designSystemChatInputMentionWoodworking => 'Lavorazione del legno';

  @override
  String get designSystemChatInputMentionWork => 'Lavoro';

  @override
  String get designSystemChatInputMentionWorkshop => 'Laboratorio da preparare';

  @override
  String get designSystemChatInputPartialSample =>
      'Oggi pomeriggio, dalle due alle cinque, voglio';

  @override
  String get designSystemChatInputProofreadLabel => 'Detto: rileggi e invia';

  @override
  String get designSystemChatInputRecordingLabel => 'Registrazione';

  @override
  String get designSystemChatInputStatesTitle => 'Stati del campo chat';

  @override
  String get designSystemChatInputTranscribingLabel => 'Trascrizione';

  @override
  String get designSystemCheckboxLabel => 'Check-in';

  @override
  String get designSystemContextMenuDeleteLabel => 'Cancella';

  @override
  String get designSystemContextMenuVariantsTitle =>
      'Varianti di menu contestuale';

  @override
  String get designSystemCountdownVariantTitle => 'Con il conto alla rovescia';

  @override
  String get designSystemDateCardsTitle => 'Schede di data';

  @override
  String get designSystemDefaultLabel => 'Predefinito';

  @override
  String get designSystemDisabledLabel => 'Disabili';

  @override
  String get designSystemDividerLabelText => 'Etichetta di Divider';

  @override
  String get designSystemDropdownComboboxTitle => 'Casella combinata';

  @override
  String get designSystemDropdownFieldLabel => 'Etichetta';

  @override
  String get designSystemDropdownInputLabel => 'Dati in ingresso';

  @override
  String get designSystemDropdownListTitle => 'Elenco a discesa';

  @override
  String get designSystemDropdownMultiselectInputLabel => 'Seleziona i team';

  @override
  String get designSystemDropdownMultiselectTitle => 'Multiselezione';

  @override
  String get designSystemDropdownOptionAnalytics => 'Analisi';

  @override
  String get designSystemDropdownOptionBackend => 'Indietro';

  @override
  String get designSystemDropdownOptionDesign => 'Progettazione';

  @override
  String get designSystemDropdownOptionFrontend => 'Fronte';

  @override
  String get designSystemDropdownOptionGrowth => 'Crescita';

  @override
  String get designSystemDropdownOptionMobile => 'Dispositivo mobile';

  @override
  String get designSystemDropdownOptionQa => 'QA';

  @override
  String get designSystemErrorLabel => 'Errore';

  @override
  String get designSystemFileUploadClickLabel => 'Clicca per caricare';

  @override
  String get designSystemFileUploadCompleteLabel => 'Completo';

  @override
  String get designSystemFileUploadDefaultLabel => 'Predefinito';

  @override
  String get designSystemFileUploadDragLabel => 'o trascina e goccia';

  @override
  String get designSystemFileUploadDropZoneSectionTitle => 'Zona di goccia';

  @override
  String get designSystemFileUploadErrorLabel => 'Errore';

  @override
  String get designSystemFileUploadFailedText => 'Caricamento in corso';

  @override
  String get designSystemFileUploadHintText =>
      'SVG, PNG, JPG o GIF (max. 800×400px)';

  @override
  String get designSystemFileUploadHoverLabel => 'Passaggio del mouse';

  @override
  String get designSystemFileUploadItemSectionTitle => 'Articoli di file';

  @override
  String get designSystemFileUploadRetryLabel => 'Recuperare';

  @override
  String get designSystemFileUploadUploadingLabel => 'Caricamento';

  @override
  String get designSystemFilledLabel => 'Riempito';

  @override
  String get designSystemHeaderApiDocumentationLabel => 'Documentazione API';

  @override
  String get designSystemHeaderBackActionLabel => 'Indietro';

  @override
  String get designSystemHeaderDesktopSectionTitle => 'Sezione desktop';

  @override
  String get designSystemHeaderHelpActionLabel => 'Aiuto';

  @override
  String get designSystemHeaderMobileSectionTitle => 'Sezione mobile';

  @override
  String get designSystemHeaderNotificationsActionLabel => 'Notifica';

  @override
  String get designSystemHeaderSearchActionLabel => 'Ricerca';

  @override
  String get designSystemHorizontalLabel => 'Orizzonte';

  @override
  String get designSystemHoverLabel => 'Passaggio del mouse';

  @override
  String get designSystemInfoLabel => 'Informazioni';

  @override
  String get designSystemInputErrorSample => 'Questo campo è richiesto';

  @override
  String get designSystemInputHelperSample => 'Inserisci il tuo nome';

  @override
  String get designSystemInputHintSample => 'Detentore...';

  @override
  String get designSystemInputLabelSample => 'Etichetta';

  @override
  String get designSystemInputVariantsTitle => 'Varianti di ingresso';

  @override
  String get designSystemInputWithErrorLabel => 'Con l\'errore';

  @override
  String get designSystemInputWithHelperLabel => 'Con testo helper';

  @override
  String get designSystemInputWithIconsLabel => 'Con le icone';

  @override
  String get designSystemListItemActivatedLabel => 'Attivato';

  @override
  String get designSystemListItemOneLineLabel => 'Una linea';

  @override
  String get designSystemListItemSubtitleSample => 'Sottotitoli';

  @override
  String get designSystemListItemTitleSample => 'Titolo';

  @override
  String get designSystemListItemTwoLinesLabel => 'Due linee';

  @override
  String get designSystemListItemVariantsTitle => 'Elenco prodotti Varianti';

  @override
  String get designSystemListItemWithDividerLabel => 'Con divisore';

  @override
  String get designSystemMediumLabel => 'Mezzo';

  @override
  String designSystemMyDailyDurationHoursMinutesCompact(
    int hours,
    int minutes,
  ) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get designSystemNavigationCollapsedLabel => 'Collasso';

  @override
  String get designSystemNavigationDailyFilterSectionTitle =>
      'Filtro giornaliero';

  @override
  String get designSystemNavigationExpandedLabel => 'Espansione';

  @override
  String get designSystemNavigationFilterByBlockLabel => 'Filtra per blocco';

  @override
  String get designSystemNavigationHikingLabel => 'Escursioni a piedi';

  @override
  String get designSystemNavigationHolidayLabel => 'Vacanza';

  @override
  String get designSystemNavigationInsightsLabel => 'Analisi';

  @override
  String get designSystemNavigationLottiTasksLabel => 'Compiti Lotti';

  @override
  String get designSystemNavigationMyDailyLabel => 'Il mio quotidiano';

  @override
  String get designSystemNavigationNewLabel => 'Nuovo';

  @override
  String get designSystemNavigationPlaceholderLabel => 'Destinatario';

  @override
  String get designSystemNavigationSidebarSectionTitle => 'Varianti laterali';

  @override
  String get designSystemNavigationSubComponentsSectionTitle =>
      'Sottocomponenti';

  @override
  String get designSystemNavigationTabBarSectionTitle =>
      'Varianti della barra delle schede';

  @override
  String get designSystemPressedLabel => 'Pressato';

  @override
  String get designSystemProgressBarChunkyLabel => 'Coccinella';

  @override
  String get designSystemProgressBarLabelAndPercentageLabel =>
      'Etichetta + Percentuale';

  @override
  String get designSystemProgressBarLabelOnlyLabel => 'Etichetta solo';

  @override
  String get designSystemProgressBarOffLabel => 'Fuori!';

  @override
  String get designSystemProgressBarPercentageOnlyLabel => 'Percentuale';

  @override
  String get designSystemProgressBarQuestBarLabel => 'Barra della missione';

  @override
  String get designSystemProgressBarQuestLabel => 'Etichetta del premio Mega';

  @override
  String get designSystemProgressBarSampleLabel =>
      'Etichetta di barre di progresso';

  @override
  String get designSystemRadioButtonLabel => 'Pulsante radio';

  @override
  String get designSystemScrollbarSizesTitle =>
      'Dimensioni della barra di scorrimento';

  @override
  String get designSystemSearchClearLabel => 'Cancella ricerca';

  @override
  String get designSystemSearchFilledText => 'Ricerca Lotti';

  @override
  String get designSystemSearchHintLabel => 'Tipo utente';

  @override
  String get designSystemSelectedLabel => 'Selezionato';

  @override
  String get designSystemSizeScaleTitle => 'Scala di dimensione';

  @override
  String get designSystemSmallLabel => 'Piccolo';

  @override
  String get designSystemSpinnerPlainLabel => 'Pianura';

  @override
  String get designSystemSpinnerSkeletonPulseLabel => 'Pulsante';

  @override
  String get designSystemSpinnerSkeletonsTitle => 'Scheletri';

  @override
  String get designSystemSpinnerSkeletonWaveLabel => 'Onda';

  @override
  String get designSystemSpinnerSpinnersTitle => 'Indicatori di caricamento';

  @override
  String get designSystemSpinnerTrackLabel => 'Con la pista';

  @override
  String designSystemSplitButtonDropdownSemantics(String label) {
    return 'Opzioni aperte $label';
  }

  @override
  String get designSystemStateMatrixTitle => 'Matrice di Stato';

  @override
  String get designSystemSuccessLabel => 'Successo';

  @override
  String get designSystemTabBarTitle => 'Bar della scheda';

  @override
  String get designSystemTabHeaderFiltersLabel => 'Filtri';

  @override
  String get designSystemTabPendingLabel => 'Finanziamenti';

  @override
  String get designSystemTaskListBlockedLabel => 'Bloccato';

  @override
  String get designSystemTaskListDefaultLabel => 'Predefinito';

  @override
  String get designSystemTaskListHoverLabel => 'Passaggio del mouse';

  @override
  String get designSystemTaskListItemSectionTitle =>
      'Elenco delle attività Varianti dell\'oggetto';

  @override
  String get designSystemTaskListOnHoldLabel => 'Aspetta.';

  @override
  String get designSystemTaskListOpenLabel => 'Aprire';

  @override
  String get designSystemTaskListPressedLabel => 'Pressato';

  @override
  String get designSystemTaskListSampleTime => '8:00-9:30';

  @override
  String get designSystemTaskListSampleTitle => 'Test dell\'utente';

  @override
  String get designSystemTaskListWithDividerLabel => 'Con divisore';

  @override
  String get designSystemTextareaErrorSample => 'Questo campo è richiesto';

  @override
  String get designSystemTextareaHelperSample =>
      'Inserisci il tuo messaggio qui';

  @override
  String get designSystemTextareaHintSample => 'Tipo qualcosa...';

  @override
  String get designSystemTextareaLabelSample => 'Etichetta';

  @override
  String get designSystemTextareaVariantsTitle =>
      'Varianti della superficie del testo';

  @override
  String get designSystemTextareaWithCounterLabel => 'Con contatore';

  @override
  String get designSystemTextareaWithErrorLabel => 'Con l\'errore';

  @override
  String get designSystemTextareaWithHelperLabel => 'Con testo helper';

  @override
  String get designSystemTieredTextTitle => 'Testo a livelli in tre larghezze';

  @override
  String get designSystemTimePickerFormatsTitle => 'Formati del tempo';

  @override
  String get designSystemTimePickerTwelveHourLabel => '12 ore';

  @override
  String get designSystemTimePickerTwentyFourHourLabel => '24 ore su 24';

  @override
  String get designSystemTitleOnlyVariantTitle => 'Titolo Solo Variante';

  @override
  String get designSystemToastDetailsLabel => 'Dettagli di notifica';

  @override
  String get designSystemToggleLabel => 'Etichetta Toggle';

  @override
  String get designSystemTooltipIconMessageSample =>
      'Informazioni utili su questo campo';

  @override
  String get designSystemTooltipIconVariantsTitle => 'Icona del tooltip';

  @override
  String get designSystemUndoLabel => 'Annulla';

  @override
  String get designSystemVariantMatrixTitle => 'Matrice Variante';

  @override
  String get designSystemVerticalLabel => 'Verticale';

  @override
  String get designSystemWarningLabel => 'Avvertenza';

  @override
  String get designSystemWeeklyCalendarLabel => 'Calendario settimanale';

  @override
  String get designSystemWithLabelLabel => 'Con etichetta';

  @override
  String get desktopEmptyStateSelectDashboard =>
      'Selezionare una dashboard per visualizzare i dettagli';

  @override
  String get desktopEmptyStateSelectProject =>
      'Selezionare un progetto per visualizzare i dettagli';

  @override
  String get desktopEmptyStateSelectTask =>
      'Selezionare un\'attività per visualizzare i dettagli';

  @override
  String deviceDeletedSuccess(String deviceName) {
    return '$deviceName rimosso dalla sincronizzazione';
  }

  @override
  String get deviceDeleteFailedGeneric =>
      'Non è stato possibile rimuovere il dispositivo. Controlla la connessione e riprova.';

  @override
  String deviceDeleteQuestion(String deviceName) {
    return 'Rimuovere $deviceName dal tuo account di sincronizzazione? Il dispositivo verrà disconnesso e dovrà essere associato di nuovo prima di poter sincronizzare.';
  }

  @override
  String get documentAskClearLine => 'Lascia questa riga';

  @override
  String get documentAskFailed =>
      'Non ha funzionato. Le tue parole sono ancora nel campo.';

  @override
  String get documentAskHint => 'Tocca una riga o chiedi una modifica';

  @override
  String get documentAskLineHint => 'Cosa deve cambiare qui?';

  @override
  String get documentChangeHide => 'Nascondi i segni';

  @override
  String documentChangeRunning(String model) {
    return '$model ci sta lavorando';
  }

  @override
  String get documentChangeSee => 'Vedi la modifica';

  @override
  String get documentChangeTakenBack => 'Annullata';

  @override
  String get documentChangeUndoFailed =>
      'Il documento è cambiato nel frattempo. Torna indietro da Versioni.';

  @override
  String documentChatAbout(String title) {
    return 'Su $title';
  }

  @override
  String get documentChatAboutTask => 'Parlare invece di tutta l’attività';

  @override
  String get documentChatOpen => 'Chat su questo documento';

  @override
  String get documentChatOpenDocument => 'Aprilo';

  @override
  String documentChatWritten(String title) {
    return '“$title” è scritto.';
  }

  @override
  String get documentDecide => 'Decidi';

  @override
  String get documentDecideMessage => 'Decidiamolo.';

  @override
  String get documentEditBold => 'Grassetto';

  @override
  String get documentEditDiscard => 'Scarta';

  @override
  String get documentEditDiscardMessage =>
      'Quello che hai scritto dall’apertura va perso. Il documento resta com’era.';

  @override
  String get documentEditDiscardTitle => 'Scartare le modifiche?';

  @override
  String get documentEditDone => 'Fatto';

  @override
  String get documentEditHeading => 'Titolo';

  @override
  String get documentEditList => 'Elenco';

  @override
  String documentHistoryAddedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci',
      one: '1 voce',
    );
    return 'Aggiunto da $_temp0';
  }

  @override
  String get documentHistoryClosed => 'Chiuso';

  @override
  String documentHistoryConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frasi confermate',
      one: '1 frase confermata',
    );
    return '$_temp0';
  }

  @override
  String get documentHistoryFirst => 'Prima versione';

  @override
  String documentHistoryParagraphsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragrafi aggiunti',
      one: '1 paragrafo aggiunto',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragrafi rimossi',
      one: '1 paragrafo rimosso',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRewritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragrafi riscritti',
      one: '1 paragrafo riscritto',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryRenamed(String title) {
    return 'Rinominato in “$title”';
  }

  @override
  String documentHistoryRestored(int number) {
    return 'Di nuovo v$number';
  }

  @override
  String get documentHistoryUnchanged => 'Nessuna modifica';

  @override
  String get documentNewNeedHint =>
      'Dillo in una frase: una lettera, una specifica, gli appunti di una riunione.';

  @override
  String get documentNewNeedLabel => 'Di cosa hai bisogno?';

  @override
  String get documentOpenQuestion => 'Domanda aperta';

  @override
  String get documentProposalChooseModel => 'Scegli un modello';

  @override
  String get documentProposalChooseSkill => 'Scegli un tipo';

  @override
  String documentProposalDefaultValue(String value) {
    return '$value · predefinito';
  }

  @override
  String get documentProposalDiscuss => 'Parliamone';

  @override
  String documentProposalDiscussMessage(String title) {
    return 'Rivediamo “$title” prima che tu lo scriva.';
  }

  @override
  String get documentProposalDismiss => 'Ignora';

  @override
  String get documentProposalDraftSaved =>
      'Il testo è già scritto. Va solo salvato nell’attività, senza una nuova chiamata di scrittura.';

  @override
  String get documentProposalFailed =>
      'Non è stato possibile scrivere il documento. Controlla come viene scritto, poi riprova.';

  @override
  String documentProposalImageLabel(int number) {
    return 'Immagine $number';
  }

  @override
  String documentProposalImagesHint(int count) {
    return 'Immagini da mostrare al modello, fino a $count';
  }

  @override
  String documentProposalOpenQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count domande sono ancora aperte.',
      one: 'Una domanda è ancora aperta.',
    );
    return '$_temp0';
  }

  @override
  String get documentProposalOutcomeUnknown =>
      'L’ultimo tentativo si è interrotto prima di salvare il testo. Scriverlo di nuovo può costare di nuovo denaro.';

  @override
  String get documentProposalSkillLabel => 'Tipo di documento';

  @override
  String get documentProposalSourceCategoryKnowledge =>
      'Le conoscenze della categoria';

  @override
  String get documentProposalSourceLinkedTasks => 'Le attività collegate';

  @override
  String get documentProposalSourceProject => 'Il suo progetto';

  @override
  String get documentProposalSourcePullRequests => 'Le sue pull request';

  @override
  String get documentProposalSourcesAlways =>
      'Questa attività e il suo registro vengono sempre letti.';

  @override
  String get documentProposalSourcesLabel => 'Cosa viene letto';

  @override
  String get documentProposalSuggested => 'Suggerito';

  @override
  String get documentProposalThinkingHint =>
      'I livelli alti ragionano più a lungo: risposte migliori, ma più lente e più costose.';

  @override
  String get documentProposalWrite => 'Scrivilo';

  @override
  String get documentProposalWritten => 'Documento scritto';

  @override
  String get documentReviewAdded => 'Aggiunto in questa versione';

  @override
  String get documentReviewAfter => 'Dopo';

  @override
  String get documentReviewAskForChanges => 'Chiedi modifiche';

  @override
  String get documentReviewBefore => 'Prima';

  @override
  String get documentReviewClose => 'Chiudi revisione';

  @override
  String documentReviewCounts(int added, int removed, int rewritten) {
    return '$added aggiunti, $removed rimossi, $rewritten riscritti';
  }

  @override
  String documentReviewNotInVersion(int number) {
    return 'Non in v$number';
  }

  @override
  String get documentReviewOpen => 'Mostra affiancate';

  @override
  String get documentReviewRemoved => 'Rimosso in questa versione';

  @override
  String get documentReviewRewritten => 'Riscritto in questa versione';

  @override
  String documentReviewUndo(int number) {
    return 'Ripristina v$number';
  }

  @override
  String documentSkillCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String get documentSkillCreateTitle => 'Nuova abilità di scrittura';

  @override
  String get documentSkillCustomizedBadge => 'Personalizzata';

  @override
  String get documentSkillDefaultCodingName => 'Specifica';

  @override
  String get documentSkillDefaultCodingWhen =>
      'Cosa costruire, perché e come capire che è finito. Per una persona o un agente di programmazione come Claude Code o Codex.';

  @override
  String get documentSkillDefaultEmailName => 'Email di follow-up';

  @override
  String get documentSkillDefaultEmailWhen =>
      'Un\'email dopo una riunione, una chiamata o una consegna, pronta da inviare.';

  @override
  String get documentSkillDefaultGeneralName => 'Scrittura generale';

  @override
  String get documentSkillDefaultGeneralWhen =>
      'Quando lo chiedi: note, piani, spiegazioni e bozze.';

  @override
  String get documentSkillDefaultImageName => 'Prompt per immagini';

  @override
  String get documentSkillDefaultImageWhen =>
      'Un prompt per un generatore di immagini IA, dall\'attività e dalle sue note.';

  @override
  String get documentSkillDefaultMeetingName => 'Riepilogo della riunione';

  @override
  String get documentSkillDefaultMeetingWhen =>
      'Un riepilogo di una riunione o chiamata: decisioni, domande aperte e prossimi passi.';

  @override
  String get documentSkillDefaultOnePagerName => 'One-pager';

  @override
  String get documentSkillDefaultOnePagerWhen =>
      'Una sola pagina che spiega l\'attività a chi è nuovo.';

  @override
  String get documentSkillDefaultStatusName => 'Rapporto sullo stato';

  @override
  String get documentSkillDefaultStatusWhen =>
      'A che punto è l\'attività, per chi è esterno: progressi, rischi e prossimi passi.';

  @override
  String documentSkillDeleteMessage(String name) {
    return '«$name» verrà eliminata. I documenti scritti con essa restano come sono.';
  }

  @override
  String get documentSkillEditTitle => 'Modifica abilità di scrittura';

  @override
  String get documentSkillGroupBuiltIn => 'Integrate';

  @override
  String get documentSkillGroupOwn => 'Le tue abilità';

  @override
  String get documentSkillInstructionsHelper =>
      'Come viene scritto il documento. Riepilogo e struttura vengono aggiunti per te.';

  @override
  String get documentSkillInstructionsLabel => 'Istruzioni di scrittura';

  @override
  String get documentSkillModelLabel => 'Modello di scrittura';

  @override
  String get documentSkillModelUnavailableBadge => 'Modello non disponibile';

  @override
  String get documentSkillNameLabel => 'Nome';

  @override
  String get documentSkillNameRequired => 'Dai un nome all\'abilità.';

  @override
  String get documentSkillNotFound =>
      'Questa abilità di scrittura non esiste più.';

  @override
  String get documentSkillProfileModelBadge => 'Modello avanzato del profilo';

  @override
  String get documentSkillResetConfirm => 'Ripristina';

  @override
  String documentSkillResetMessage(String name) {
    return 'Le tue modifiche a «$name» andranno perse. I documenti scritti con essa restano come sono.';
  }

  @override
  String get documentSkillSyncNote =>
      'Le abilità di scrittura si sincronizzano con le tue impostazioni IA. Modificarne una non avvia alcuna IA.';

  @override
  String get documentSkillWhenHelper =>
      'L\'agente legge questo testo per scegliere un\'abilità per una richiesta.';

  @override
  String get documentSkillWhenLabel => 'Quando usarla';

  @override
  String get documentSkillWriteYourself => 'Scriverlo tu';

  @override
  String get documentVersionGoBack => 'Torna a questa versione';

  @override
  String documentVersionYouAsked(String text) {
    return 'Hai chiesto: “$text”';
  }

  @override
  String documentVersionYouChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hai modificato $count paragrafi.',
      one: 'Hai modificato 1 paragrafo.',
    );
    return '$_temp0';
  }

  @override
  String get documentVersionYouRenamed => 'Hai cambiato il titolo.';

  @override
  String get documentWriterUnnamed => 'Il modello';

  @override
  String get documentWritingHow => 'Come viene scritto';

  @override
  String documentWritingReads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'legge questa attività e altre $count fonti',
      one: 'legge questa attività e 1 altra fonte',
      zero: 'legge questa attività',
    );
    return '$_temp0';
  }

  @override
  String documentWritingRunning(String model) {
    return '$model sta scrivendo';
  }

  @override
  String documentWritingWriter(String model) {
    return 'Lo scrive $model';
  }

  @override
  String get doneButton => 'Fatto';

  @override
  String downloadSizeMegabytes(String megabytes) {
    return '$megabytes MB';
  }

  @override
  String get editLinkTypeFailedMessage =>
      'Non è stato possibile aggiornare la relazione. Riprova.';

  @override
  String get editMenuTitle => 'Modifica';

  @override
  String get editorDiscardChanges => 'Scarta le modifiche';

  @override
  String get editorInsertDivider => 'Inserto divisore';

  @override
  String get editorMoreFormatting => 'Più formattazione';

  @override
  String get editorPlaceholder => 'Inserisci note…';

  @override
  String get embeddingModelCheckFailed =>
      'Impossibile controllare il modello su questo dispositivo.';

  @override
  String get embeddingModelDescription =>
      'La ricerca per significato funziona su questo dispositivo. Scarica il modello una volta per usarla.';

  @override
  String get embeddingModelDownloadAction => 'Scarica';

  @override
  String get embeddingModelDownloadFailed =>
      'Il download non è stato completato. Controlla la connessione e riprova.';

  @override
  String get embeddingModelDownloading => 'Download in corso';

  @override
  String embeddingModelDownloadSemantics(String model) {
    return 'Scarica $model';
  }

  @override
  String get embeddingModelInstalled => 'Su questo dispositivo';

  @override
  String get embeddingModelRetry => 'Riprova';

  @override
  String get embeddingModelTerms => 'Termini di utilizzo di Gemma';

  @override
  String get embeddingSelectAll => 'Seleziona tutto';

  @override
  String get embeddingUnselectAll => 'Deselect Tutti';

  @override
  String get enhancedPromptFormPreconfiguredPromptDescription =>
      'Scegli tra i modelli di prompt ready-made';

  @override
  String get enterCategoryName => 'Inserisci il nome della categoria';

  @override
  String get entryActionBarAddLinkedTask =>
      'Aggiungi un\'attività collegata a questa voce';

  @override
  String get entryActions => 'Azioni';

  @override
  String get entryLabelsActionSubtitle =>
      'Assegnare etichette per organizzare questa voce';

  @override
  String get entryLabelsActionTitle => 'Etichette';

  @override
  String get entryLabelsEditTooltip => 'Modifica delle etichette';

  @override
  String get entryLabelsHeaderTitle => 'Etichette';

  @override
  String get entryLabelsNoLabels => 'Nessuna etichetta assegnata';

  @override
  String get entryPlaceCredit =>
      'Nomi dei luoghi: GeoNames, CC BY 4.0\nConfini: Overture Maps, OpenStreetMap, ODbL';

  @override
  String get entryTypeLabelAiResponse => 'Risposta dell\'IA';

  @override
  String get entryTypeLabelCheckIn => 'Contatto';

  @override
  String get entryTypeLabelChecklist => 'Lista di controllo';

  @override
  String get entryTypeLabelChecklistItem => 'Da fare';

  @override
  String get entryTypeLabelDayPlan => 'Piano del giorno';

  @override
  String get entryTypeLabelDocument => 'Documento';

  @override
  String get entryTypeLabelHabitCompletionEntry => 'Abitazioni';

  @override
  String get entryTypeLabelJournalAudio => 'Audio audio';

  @override
  String get entryTypeLabelJournalEntry => 'Testo';

  @override
  String get entryTypeLabelJournalEvent => 'Evento';

  @override
  String get entryTypeLabelJournalImage => 'Fotografie';

  @override
  String get entryTypeLabelJournalVideo => 'Video';

  @override
  String get entryTypeLabelListen => 'Musica';

  @override
  String get entryTypeLabelMeasurementEntry => 'Misura';

  @override
  String get entryTypeLabelPerson => 'Persona';

  @override
  String get entryTypeLabelPullRequest => 'Pull request';

  @override
  String get entryTypeLabelQuantitativeEntry => 'Salute';

  @override
  String get entryTypeLabelSocialPost => 'Post sui social';

  @override
  String get entryTypeLabelSurveyEntry => 'Indagine';

  @override
  String get entryTypeLabelTask => 'Compiti';

  @override
  String get entryTypeLabelWorkoutEntry => 'Lavorazione';

  @override
  String get eventAgentAssignHint =>
      'Scrive un recap dalle foto e dalle note dell\'evento con l\'IA integrata.';

  @override
  String eventConsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Riceve il nome, le tue note, il luogo, chi c’era e $count foto.',
      one: 'Riceve il nome, le tue note, il luogo, chi c’era e 1 foto.',
      zero: 'Riceve il nome, le tue note, il luogo e chi c’era.',
    );
    return '$_temp0 Vale anche per note vocali, attività e tutto ciò che aggiungi dopo, e anche gli altri tuoi agenti possono leggerlo. Con un modello nel cloud, tutto va al fornitore.';
  }

  @override
  String get eventConsentLater => 'Fallo leggere a un agente';

  @override
  String get eventConsentNoBody =>
      'Nulla di tutto questo va da solo a un modello.';

  @override
  String get eventConsentNoTitle => 'Nessun agente per questo evento';

  @override
  String get eventConsentNotNow => 'Non ora';

  @override
  String get eventConsentTitle => 'Un agente può leggere questo evento?';

  @override
  String get eventConsentYes => 'Sì, può leggerlo';

  @override
  String get eventNameLabel => 'Evento:';

  @override
  String get eventReportAdd => 'Aggiungi';

  @override
  String get eventReportAdding => 'Modifico il resoconto…';

  @override
  String get eventReportChange => 'Modifica';

  @override
  String get eventReportChanged =>
      'Il resoconto è cambiato nel frattempo. Riprova.';

  @override
  String get eventReportClose => 'Chiudi il resoconto';

  @override
  String eventReportClosedOn(String date) {
    return 'Chiuso il $date';
  }

  @override
  String eventReportClosedOnChanged(String date) {
    return 'Chiuso il $date, modificato da allora';
  }

  @override
  String get eventReportCloseHint =>
      'Così dici che il resoconto è definitivo. Puoi ancora modificarlo in seguito: ogni modifica resta nella cronologia e lo confermi di nuovo.';

  @override
  String get eventReportConfirmClose => 'Conferma e chiudi';

  @override
  String get eventReportConfirmedByYou => 'Hai detto che è così.';

  @override
  String get eventReportDeleteMessage =>
      'Il resoconto e la sua cronologia vengono rimossi su tutti i dispositivi. Le tue registrazioni restano.';

  @override
  String get eventReportDeleteTitle => 'Eliminare questo resoconto?';

  @override
  String get eventReportDraft => 'Bozza';

  @override
  String get eventReportEdit => 'Modifica il resoconto';

  @override
  String get eventReportFailed => 'Non ha funzionato. Riprova.';

  @override
  String get eventReportFromEvent => 'L’evento stesso';

  @override
  String get eventReportGone => 'Questo resoconto è stato eliminato.';

  @override
  String get eventReportKeep => 'Tieni';

  @override
  String get eventReportNoModel =>
      'Nessun modello di IA è configurato per la categoria di questo evento. Puoi scriverlo tu.';

  @override
  String get eventReportNoSource => 'Nulla di ciò che hai registrato lo dice.';

  @override
  String get eventReportNothingNew => 'Non c’è nulla di nuovo da cui scrivere.';

  @override
  String get eventReportNudge => 'Non ha ancora un resoconto definitivo.';

  @override
  String get eventReportNudgeAction => 'Scrivi resoconto';

  @override
  String get eventReportOffer =>
      'Com’è andata? Dillo in una frase o in dieci. Più dici, più lungo sarà il resoconto.';

  @override
  String eventReportPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci non sono ancora qui.',
      one: '1 voce non è ancora qui.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportRemove => 'Rimuovi';

  @override
  String get eventReportSay => 'Di’ com’è andata';

  @override
  String get eventReportSayChange =>
      'Di’ cosa deve cambiare: più corto, qualcosa in meno o qualcosa in più.';

  @override
  String get eventReportSentenceTitle => 'Da dove viene';

  @override
  String get eventReportShowClosed => 'Leggi la versione chiusa';

  @override
  String get eventReportSourceGone => 'Non esiste più';

  @override
  String get eventReportTapSentence =>
      'Tocca una frase per vedere da dove viene.';

  @override
  String get eventReportTitle => 'Resoconto';

  @override
  String eventReportToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frasi da controllare',
      one: '1 frase da controllare',
    );
    return '$_temp0';
  }

  @override
  String eventReportUnsourced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count frasi non vengono da nulla che hai registrato. Toccane una per tenerla, modificarla o rimuoverla.',
      one: '1 frase non viene da nulla che hai registrato. Toccala per tenerla, modificarla o rimuoverla.',
    );
    return '$_temp0';
  }

  @override
  String eventReportWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count voci private restano fuori, perché il resoconto non è privato.',
      one: '1 voce privata resta fuori, perché il resoconto non è privato.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportWrite => 'Usa l’ultima cosa che ho detto';

  @override
  String get eventReportWriteByHand => 'Scrivilo tu';

  @override
  String get eventReportWriting => 'Scrivo il resoconto…';

  @override
  String get eventsAddCoverPhoto => 'Aggiungi foto di copertina';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'La categoria di questo evento non ha un profilo IA che analizzi le foto o trascriva i memo vocali automaticamente, quindi le sue foto e i suoi memo vocali non vengono elaborati da soli.';

  @override
  String get eventsAutomaticInferenceOff =>
      'L\'inferenza automatica è disattivata per la categoria di questo evento, quindi le sue foto non verranno analizzate e i suoi memo vocali non verranno trascritti da soli.';

  @override
  String eventsCancelledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count annullati',
      one: '1 annullato',
    );
    return '$_temp0';
  }

  @override
  String get eventsChangeCover => 'Cambia la copertina';

  @override
  String get eventsDeleteEvent => 'Elimina evento';

  @override
  String get eventsEditTitleLabel => 'Modifica il titolo dell’evento';

  @override
  String get eventsEmptyTitle => 'Ancora nessun evento';

  @override
  String get eventsFilterAllExceptCancelled => 'Tutti tranne gli annullati';

  @override
  String get eventsFilterToComplete => 'Ancora da completare';

  @override
  String get eventsFilterTooltip => 'Filtra eventi';

  @override
  String get eventsFilterWithoutFinalReport => 'Senza resoconto definitivo';

  @override
  String eventsFromPostAdded(String title) {
    return 'Aggiunto a $title';
  }

  @override
  String get eventsFromPostAddFailed =>
      'Non è stato possibile aggiungere il post';

  @override
  String get eventsFromPostAllow => 'Consenti l’accesso';

  @override
  String get eventsFromPostChooseMore => 'Scegli altre';

  @override
  String eventsFromPostChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scelte',
      one: '1 scelta',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostFailed => 'Non è stato possibile salvare l’evento';

  @override
  String eventsFromPostMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non è stato possibile aggiungere $count foto',
      one: 'Non è stato possibile aggiungere 1 foto',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostNoAccess => 'Lotti non può vedere le tue foto.';

  @override
  String get eventsFromPostNoPhotos => 'Nessuna foto di questi giorni.';

  @override
  String eventsFromPostOnly(String place) {
    return 'Solo $place';
  }

  @override
  String get eventsFromPostPhotos => 'Foto di allora';

  @override
  String eventsFromPostSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salva evento con $count foto',
      one: 'Salva evento con 1 foto',
      zero: 'Salva evento',
    );
    return '$_temp0';
  }

  @override
  String eventsFromPostSaving(int number, int total) {
    return 'Aggiunta della foto $number di $total';
  }

  @override
  String get eventsFromPostSayMore => 'Racconta altro';

  @override
  String get eventsFromPostSomeAccess =>
      'Lotti vede solo le foto che hai consentito.';

  @override
  String get eventsFromPostTell => 'Racconta com’è stato';

  @override
  String get eventsFromPostThatDay => 'Quel giorno';

  @override
  String get eventsFromPostThreeDays => '± 3 giorni';

  @override
  String get eventsFromPostWeek => '± 1 settimana';

  @override
  String get eventShareAddCaption => 'Aggiungi la descrizione';

  @override
  String eventShareAddPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count foto',
      one: 'Aggiungi 1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventShareAddTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count testi',
      one: 'Aggiungi 1 testo',
    );
    return '$_temp0';
  }

  @override
  String get eventShareAfterEvent => 'Registrato dopo l’evento';

  @override
  String get eventShareAll => 'Tutte';

  @override
  String get eventShareChangeSpot => 'Cambia il punto';

  @override
  String get eventShareChooseSpot => 'Scegli il punto';

  @override
  String get eventShareCredit => 'Creato con Lotti';

  @override
  String get eventShareCrop => 'Ritaglia';

  @override
  String eventShareCropTo(String spot) {
    return 'Ritaglia: $spot';
  }

  @override
  String get eventShareFrameBlurred =>
      'La foto non è abbastanza nitida per avvicinarsi di più.';

  @override
  String get eventShareFrameLarger => 'Più grande';

  @override
  String get eventShareFramePhoto => 'Ingrandisci o ritaglia';

  @override
  String get eventShareFrameSmaller => 'Più piccolo';

  @override
  String get eventShareFrameTitle => 'Che cosa si deve vedere?';

  @override
  String eventShareGets(Object provider) {
    return '$provider riceve le tue parole, i nomi delle tappe e gli orari. Nessuna foto.';
  }

  @override
  String get eventShareHideMap => 'Nascondi la mappa';

  @override
  String get eventShareHidePeople => 'Non dire chi c’era';

  @override
  String get eventShareHideReport => 'Nascondi il tuo resoconto';

  @override
  String eventShareMoveBefore(String stop, String other) {
    return 'Metti $stop prima di $other';
  }

  @override
  String eventShareMoveFirst(Object stop) {
    return 'Metti $stop all\'inizio';
  }

  @override
  String eventShareMoveLast(String stop) {
    return 'Metti $stop alla fine';
  }

  @override
  String get eventShareNameStop => 'Dai un nome a questa tappa';

  @override
  String eventShareNameStopAt(String time) {
    return 'Nome della tappa delle $time';
  }

  @override
  String get eventShareNoConnection => 'Serve una connessione';

  @override
  String get eventShareNone => 'Nessuna';

  @override
  String get eventShareNotWritten => 'Detto o importato';

  @override
  String eventSharePageNumber(int page, int pages) {
    return 'Pagina $page di $pages';
  }

  @override
  String eventSharePageOf(int page, int pages) {
    return '$page di $pages';
  }

  @override
  String eventSharePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagine',
      one: '1 pagina',
    );
    return '$_temp0';
  }

  @override
  String get eventSharePause => 'Pausa';

  @override
  String get eventSharePdf => 'PDF';

  @override
  String get eventSharePlay => 'Riproduci';

  @override
  String get eventSharePreview => 'Anteprima';

  @override
  String eventShareProposal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche',
      one: '1 modifica',
    );
    return '$_temp0';
  }

  @override
  String get eventShareRemoveCaption => 'Togli la descrizione';

  @override
  String eventShareRemovePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Togli $count foto',
      one: 'Togli 1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventShareRemoveTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Togli $count testi',
      one: 'Togli 1 testo',
    );
    return '$_temp0';
  }

  @override
  String get eventShareReport => 'Il tuo resoconto';

  @override
  String get eventShareSave => 'Salva…';

  @override
  String eventShareSaved(String name) {
    return 'Salvato: $name';
  }

  @override
  String get eventShareSayHint => 'Che cosa deve cambiare?';

  @override
  String get eventShareSayNoModel =>
      'Configura un modello di IA per la categoria di questo evento per dire che cosa deve cambiare.';

  @override
  String get eventShareSayNothing =>
      'Non ne è uscita nessuna modifica. Dillo in un altro modo.';

  @override
  String get eventShareShare => 'Condividi…';

  @override
  String get eventShareShowMap => 'Mostra la mappa';

  @override
  String get eventShareShowPeople => 'Di’ chi c’era';

  @override
  String get eventShareShowReport => 'Mostra il tuo resoconto';

  @override
  String eventShareSlideNumber(int page, int pages) {
    return 'Immagine $page di $pages';
  }

  @override
  String get eventShareStory => 'Storia';

  @override
  String get eventShareThinking => 'Ci sto pensando…';

  @override
  String get eventShareTitle => 'Condividi riepilogo';

  @override
  String get eventShareWhichPhoto => 'Quale foto?';

  @override
  String get eventShareWholePhoto => 'Mostra tutta la foto';

  @override
  String eventShareWith(String people) {
    return 'con $people';
  }

  @override
  String get eventShareZoomIn => 'Ingrandisci';

  @override
  String eventShareZoomInOn(String spot) {
    return 'Ingrandisci: $spot';
  }

  @override
  String eventsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tra $days giorni',
      one: 'Domani',
      zero: 'Oggi',
    );
    return '$_temp0';
  }

  @override
  String get eventsIntensityClear => 'Chiaramente';

  @override
  String get eventsIntensityDeep => 'Profondamente';

  @override
  String get eventsIntensityLight => 'Leggermente';

  @override
  String get eventsIntensityQuestion => 'Quanto forte l’hai sentito?';

  @override
  String get eventsLanguageLabel => 'Lingua';

  @override
  String eventsMetricPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventsMetricTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività',
      one: '1 attività',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewEvent => 'Nuovo evento';

  @override
  String get eventsNoResults => 'Nessun evento corrispondente';

  @override
  String get eventsNoveltyDifferent => 'Un po\' diverso';

  @override
  String get eventsNoveltyFirstTime => 'Prima volta';

  @override
  String get eventsNoveltyQuestion => 'Quanto è stato nuovo?';

  @override
  String get eventsNoveltyRoutine => 'Routine';

  @override
  String get eventsPageTitle => 'Eventi';

  @override
  String get eventsPeopleAdd => 'Aggiungi persone';

  @override
  String get eventsPeopleEdit => 'Modifica persone';

  @override
  String get eventsPeoplePickerTitle => 'Chi c\'era?';

  @override
  String get eventsPeopleSaveFailed => 'Impossibile aggiornare chi c\'era.';

  @override
  String get eventsPeopleSection => 'Persone';

  @override
  String get eventsPhotoAnalysisOpen => 'Apri l\'analisi della foto';

  @override
  String get eventsPhotoAnalysisOpenEntry => 'Apri foto';

  @override
  String get eventsPhotoAnalysisTitle => 'Cosa mostra la foto';

  @override
  String eventsPhotoPosition(int index, int count) {
    return 'Foto $index di $count';
  }

  @override
  String get eventsPhotosSection => 'Fotografie';

  @override
  String get eventsPhotoTilesTooltip => 'Riquadri con foto';

  @override
  String get eventsPlacesNoneDuringEvent =>
      'Nessun luogo registrato tra l\'inizio e la fine dell\'evento.';

  @override
  String get eventsPlacesSection => 'Luoghi';

  @override
  String get eventsPlacesShowAll => 'Mostra tutte le voci collegate';

  @override
  String get eventsProjectAdd => 'Aggiungi a un progetto';

  @override
  String get eventsProjectEdit => 'Cambia progetto';

  @override
  String get eventsProjectSaveFailed =>
      'Impossibile cambiare il progetto di questo evento.';

  @override
  String eventsRatingStarLabel(int starIndex, int totalStars) {
    return 'Assegna $starIndex stelle su $totalStars';
  }

  @override
  String get eventsRecapAwaitingContent =>
      'Aggiungi una foto o una nota e il recap apparirà qui.';

  @override
  String get eventsRecapUnavailable => 'Non ho potuto caricare il recap.';

  @override
  String get eventsSearchHint => 'Cerca eventi';

  @override
  String get eventsSectionUpcoming => 'Prossimo';

  @override
  String get eventsStatusCancelled => 'Annullato';

  @override
  String get eventsStatusCompleted => 'Completo';

  @override
  String get eventsStatusMissed => 'Mancato';

  @override
  String get eventsStatusOngoing => 'In corso';

  @override
  String get eventsStatusPickerTitle => 'Stato';

  @override
  String get eventsStatusPlanned => 'Pianificato';

  @override
  String get eventsStatusPostponed => 'Postponi';

  @override
  String get eventsStatusRescheduled => 'Riprogrammazione';

  @override
  String get eventsStatusTentative => 'Tentativo';

  @override
  String get eventsSummaryTitle => 'Sintesi';

  @override
  String get eventsTasksSection => 'Compiti';

  @override
  String get eventsTimelineEmpty => 'Aggiungi foto, note o un memo vocale';

  @override
  String get eventsTimelineNote => 'Nota';

  @override
  String get eventsTimelinePhoto => 'Foto';

  @override
  String get eventsTimelineSection => 'Tempo';

  @override
  String get eventsTimelineTimeRecording => 'Tempo registrato';

  @override
  String get eventsTitleHint => 'Titolo dell\'evento';

  @override
  String get eventsVoiceNote => 'Nota vocale';

  @override
  String get favoriteLabel => 'Preferito';

  @override
  String get fileMenuNewEllipsis => 'Nuovo...';

  @override
  String get fileMenuNewEntry => 'Nuova ammissione';

  @override
  String get fileMenuNewScreenshot => 'Sceneggiatura';

  @override
  String get fileMenuNewTask => 'Compiti';

  @override
  String get fileMenuTitle => 'Menu File';

  @override
  String get filterSelectionNoMatches => 'Nessuna corrispondenza';

  @override
  String get frontChatActionFailed => 'Non è andato a buon fine. Riprova.';

  @override
  String frontChatArchivedRow(int count) {
    return 'Chat archiviate · $count';
  }

  @override
  String get frontChatArchivedToast => 'Chat archiviata.';

  @override
  String frontChatCategoryChip(String name) {
    return 'Categoria di questa chat: $name';
  }

  @override
  String get frontChatCategoryEverything => 'Tutto';

  @override
  String get frontChatCategorySheetBody =>
      'D\'ora in poi, le risposte di questa chat si basano solo su questa categoria.';

  @override
  String get frontChatCategorySheetMention =>
      'Scrivere @ in un messaggio restringe solo quella domanda.';

  @override
  String get frontChatCategorySheetTitle => 'Chat in una categoria';

  @override
  String get frontChatCompanionShow => 'Mostra il compagno';

  @override
  String get frontChatDeleteExplanation =>
      'Eliminare questa chat? I suoi messaggi vengono nascosti su tutti i dispositivi, non cancellati. Quello che hai salvato da questa chat resta dov\'è.';

  @override
  String get frontChatDraftNext => 'Bozza successiva';

  @override
  String frontChatDraftPage(int page, int count) {
    return '$page/$count';
  }

  @override
  String frontChatDraftPageLabel(int page, int count) {
    return 'Bozza $page di $count';
  }

  @override
  String get frontChatDraftPrevious => 'Bozza precedente';

  @override
  String get frontChatDrawerClose => 'Chiudi le chat';

  @override
  String get frontChatEmpty =>
      'Chiedi di un’attività, un obiettivo, un progetto o una persona, o racconta cosa è successo. Risponde l’agente giusto, e nulla viene archiviato finché non tocchi.';

  @override
  String get frontChatFailedAuthentication =>
      'Il tuo provider di IA ha rifiutato la sua chiave API. Controllala nelle Impostazioni.';

  @override
  String get frontChatFailedNetwork =>
      'Impossibile raggiungere il tuo provider di IA. Controlla la connessione, poi riprova.';

  @override
  String get frontChatFailedNoAnswer =>
      'Il compagno non ha finito la risposta. Riprova, o dillo in un altro modo.';

  @override
  String get frontChatFailedNoModel =>
      'Nessun modello di IA è configurato per il compagno. Scegline uno nelle Impostazioni.';

  @override
  String get frontChatFailedProvider =>
      'Il tuo provider di IA ha risposto con un errore. Riprova tra un attimo.';

  @override
  String get frontChatFailedRateLimit =>
      'Il tuo provider di IA sta limitando le richieste in questo momento. Aspetta un attimo, poi riprova.';

  @override
  String get frontChatFailedTimeout =>
      'Il tuo provider di IA ci ha messo troppo a rispondere. Riprova.';

  @override
  String frontChatInboxChip(int count) {
    return 'In arrivo $count';
  }

  @override
  String get frontChatInboxEmpty => 'Niente ti aspetta.';

  @override
  String get frontChatInboxTitle => 'In arrivo';

  @override
  String get frontChatMessageActions => 'Azioni del messaggio';

  @override
  String get frontChatMessageBusy => 'Ancora in corso';

  @override
  String get frontChatMessageBusyHint =>
      'Interrompi prima il compagno per modificare il messaggio.';

  @override
  String get frontChatMessageCopied => 'Messaggio copiato';

  @override
  String get frontChatMessageCopy => 'Copia';

  @override
  String get frontChatMessageEdit => 'Modifica';

  @override
  String frontChatMessageSentAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get frontChatMessageStopped => 'Interrotto';

  @override
  String get frontChatNoChats =>
      'Ancora nessuna chat. Fai una domanda per iniziarne una.';

  @override
  String get frontChatNoMatchingChats => 'Nessun titolo di chat corrisponde.';

  @override
  String get frontChatOlder => 'Meno recenti';

  @override
  String get frontChatOpen => 'Chiedi al compagno';

  @override
  String get frontChatPlaceholder => 'Chiedi qualsiasi cosa…';

  @override
  String frontChatPlaceholderScoped(String category) {
    return 'Chiedi di $category…';
  }

  @override
  String get frontChatPrevious7Days => 'Ultimi 7 giorni';

  @override
  String frontChatProfileChanged(String profile) {
    return 'Il compagno ora utilizza $profile';
  }

  @override
  String get frontChatProfileFollowsDefault =>
      'Il compagno ora segue il profilo predefinito delle Impostazioni';

  @override
  String get frontChatProfileMenuItem => 'Profilo IA';

  @override
  String get frontChatProfileUseDefault => 'Predefinito delle Impostazioni';

  @override
  String get frontChatReplayAnswer => 'Ripetilo';

  @override
  String get frontChatResponding => 'Sta cercando chi lo sa…';

  @override
  String get frontChatRowMenuHint => 'Azioni della chat';

  @override
  String get frontChatSearchChats => 'Cerca nelle chat';

  @override
  String get frontChatSpokenAnswers => 'Risposte a voce';

  @override
  String get frontChatStarterDueToday => 'Cosa scade oggi?';

  @override
  String get frontChatStarterOverdue => 'Cosa è in ritardo?';

  @override
  String get frontChatStarterThisWeek => 'A cosa ho lavorato questa settimana?';

  @override
  String get frontChatTitle => 'Compagno';

  @override
  String get frontChatYesterday => 'Ieri';

  @override
  String frontDayPlanMore(int count) {
    return '$count in più';
  }

  @override
  String get frontDoorActionFailed => 'Non è andato a buon fine.';

  @override
  String get frontDoorAnswerHidden =>
      'Nascosto: si basa su qualcosa che non puoi più vedere.';

  @override
  String frontDoorAttribution(String owner) {
    return 'Da $owner';
  }

  @override
  String frontDoorAwaitingReply(String owner) {
    return '$owner sta ancora rispondendo…';
  }

  @override
  String get frontDoorChangeDay => 'Cambia oggi';

  @override
  String get frontDoorCoverRequested => 'copertina richiesta';

  @override
  String get frontDoorDayPlanned => 'Piano di oggi cambiato';

  @override
  String get frontDoorDayProposal => 'Cambiare il piano di oggi?';

  @override
  String get frontDoorDeclined => 'Non archiviato';

  @override
  String get frontDoorEventCreated => 'Trasformato in evento';

  @override
  String frontDoorFailed(String owner) {
    return 'Chiedere a $owner non è riuscito.';
  }

  @override
  String get frontDoorFile => 'Archivia';

  @override
  String frontDoorFiledUnder(String owner) {
    return 'Archiviato sotto $owner';
  }

  @override
  String get frontDoorFromJournal => 'Dal tuo diario';

  @override
  String get frontDoorInbox => 'Dove va messo?';

  @override
  String get frontDoorInboxInstead => 'Dove va messo, allora?';

  @override
  String get frontDoorIncomplete => 'potrebbe essere incompleto';

  @override
  String frontDoorInferenceUnavailable(String owner) {
    return '$owner non ha una configurazione IA funzionante.';
  }

  @override
  String get frontDoorJournalUnavailable =>
      'Nessuna configurazione IA può rispondere dal tuo diario.';

  @override
  String get frontDoorKindGoal => 'l’obiettivo';

  @override
  String get frontDoorKindOther => 'questo';

  @override
  String get frontDoorKindPerson => 'la persona';

  @override
  String get frontDoorKindProject => 'il progetto';

  @override
  String get frontDoorKindTask => 'l’attività';

  @override
  String get frontDoorLeaveIt => 'Lascia stare, non viene creato nulla';

  @override
  String get frontDoorLeft => 'Lasciato qui nella conversazione';

  @override
  String get frontDoorMakeEvent => 'Fanne un evento';

  @override
  String get frontDoorMakeEventHint =>
      'Un evento provvisorio intitolato con le tue parole';

  @override
  String get frontDoorMakePrompt => 'Attività con specifica';

  @override
  String get frontDoorMakePromptHint =>
      'Un\'attività e una specifica dalle tue parole';

  @override
  String get frontDoorMakeTask => 'Fanne un’attività';

  @override
  String get frontDoorMakeTaskHint =>
      'Un\'attività dalle tue parole, dopo qualche scelta';

  @override
  String get frontDoorNewProject => 'Nuovo progetto…';

  @override
  String get frontDoorNewProjectHint =>
      'Apre un nuovo progetto con le tue parole';

  @override
  String frontDoorNoAgent(String owner) {
    return '$owner non ha ancora un agente a cui chiedere.';
  }

  @override
  String get frontDoorNoDoor => 'Per ora non c’è dove portarlo.';

  @override
  String get frontDoorNotThis => 'Da un’altra parte';

  @override
  String get frontDoorOpen => 'Apri';

  @override
  String get frontDoorProjectCreated => 'Trasformato in progetto';

  @override
  String get frontDoorPromptRequested => 'specifica richiesta';

  @override
  String frontDoorProposal(String owner) {
    return 'Archiviare sotto $owner?';
  }

  @override
  String get frontDoorSavedAsNote => 'Salvato come nota';

  @override
  String get frontDoorSaveNote => 'Salva come nota';

  @override
  String get frontDoorSaveNoteHint => 'Conserva le tue parole così come sono';

  @override
  String get frontDoorSearchingJournal => 'Cerco nel tuo diario…';

  @override
  String get frontDoorSources => 'Fonti';

  @override
  String get frontDoorStartGoal => 'Avvia un obiettivo…';

  @override
  String get frontDoorStartGoalHint =>
      'Apre la procedura guidata dell\'obiettivo con le tue parole';

  @override
  String get frontDoorSuggested => 'Suggerito';

  @override
  String get frontDoorSummaryBased => 'da riepiloghi';

  @override
  String get frontDoorTaskCreated => 'Trasformato in attività';

  @override
  String get frontDoorTryAgain => 'Riprova';

  @override
  String get frontDoorUndo => 'Annulla';

  @override
  String frontDoorUnfiled(String owner) {
    return 'Tolto da $owner. Archiviare di nuovo?';
  }

  @override
  String frontDoorWalking(String owner) {
    return 'Sta chiedendo a $owner…';
  }

  @override
  String frontDueSectionOverdueAndThrough(String date) {
    return 'In ritardo e in scadenza entro $date';
  }

  @override
  String get frontDueSectionOverdueAndToday => 'In ritardo e in scadenza oggi';

  @override
  String frontDueSectionThrough(String date) {
    return 'Scadono entro $date';
  }

  @override
  String get frontLoggedTimeExpand => 'Ingrandisci il grafico';

  @override
  String get frontPreviewCoverDrawing => 'Creazione della copertina…';

  @override
  String get frontPreviewCoverFailed => 'Impossibile creare la copertina';

  @override
  String get frontPreviewPromptFailed => 'Impossibile scrivere la specifica';

  @override
  String get frontPreviewPromptToReview =>
      'La specifica aspetta la tua revisione nell\'attività';

  @override
  String get frontPreviewPromptWriting => 'Scrittura della specifica…';

  @override
  String get frontPullRequestsLinesAdded => 'Righe aggiunte';

  @override
  String get frontPullRequestsLinesDeleted => 'Righe eliminate';

  @override
  String get frontTaskActions => 'Azioni sull’attività';

  @override
  String get frontTaskChangeStatus => 'Cambia stato…';

  @override
  String get frontTaskCreatedSpoken =>
      'Ecco fatto, tesoro, ho creato quell\'attività.';

  @override
  String get frontTaskMoveToProject => 'Sposta in un progetto…';

  @override
  String get frontTaskReschedule => 'Riprogramma…';

  @override
  String get frontTaskSetupAsk =>
      'Ecco cosa ho capito. Vuoi cambiare qualcosa?';

  @override
  String get frontTaskSetupAskPlain =>
      'Vuoi impostare qualcosa prima che la crei?';

  @override
  String get frontTaskSetupCover => 'Copertina';

  @override
  String get frontTaskSetupCoverGenerate => 'Genera una copertina';

  @override
  String get frontTaskSetupCreate => 'Crea attività';

  @override
  String get frontTaskSetupNoCover => 'Nessuna copertina';

  @override
  String get frontTaskSetupPickDate => 'Scegli una data…';

  @override
  String get frontTaskSetupToday => 'Oggi';

  @override
  String get frontTaskSetupTomorrow => 'Domani';

  @override
  String get geminiThinkingModeHighDescription =>
      'Il ragionamento più profondo; può aumentare la latenza e il costo.';

  @override
  String get geminiThinkingModeHighLabel => 'Alto';

  @override
  String get geminiThinkingModeLowDescription =>
      'Basso ragionamento per veloci richieste di tutti i giorni.';

  @override
  String get geminiThinkingModeLowLabel => 'Basso';

  @override
  String get geminiThinkingModeMediumDescription =>
      'ragionamento bilanciato per risposte più accurate.';

  @override
  String get geminiThinkingModeMediumLabel => 'Mezzo';

  @override
  String get geminiThinkingModeMinimalDescription =>
      'Impostazione più veloce; Gemini può ancora pensare brevemente su suggerimenti complessi.';

  @override
  String get geminiThinkingModeMinimalLabel => 'Minimo';

  @override
  String get generateCoverArt => 'Generare l\'arte della copertura';

  @override
  String get generateCoverArtSubtitle =>
      'Crea immagine dalla descrizione vocale';

  @override
  String githubAlsoLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Collegata anche ad altre $count attività',
      one: 'Collegata anche a un\'altra attività',
    );
    return '$_temp0';
  }

  @override
  String githubAlsoLinkedTo(String title) {
    return 'Collegata anche a «$title»';
  }

  @override
  String get githubChangeOwed =>
      'Salvato su questo dispositivo. Non è stato ancora possibile inviarlo agli altri tuoi dispositivi; Lotti riproverà al prossimo avvio.';

  @override
  String get githubCheckOtherDevices => 'Controlla i miei altri dispositivi';

  @override
  String githubChecksFailing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count controlli non riusciti',
      one: '1 controllo non riuscito',
    );
    return '$_temp0';
  }

  @override
  String get githubChecksHidden =>
      'La CI potrebbe essere incompleta: il token non può leggere i controlli';

  @override
  String get githubChecksPassing => 'Controlli superati';

  @override
  String githubChecksProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed di $total controlli completati',
      one: '$completed di 1 controllo completato',
    );
    return '$_temp0';
  }

  @override
  String get githubConnectButton => 'Connetti';

  @override
  String githubConnectedAs(String login) {
    return 'Connesso come @$login';
  }

  @override
  String githubConnectedToast(String login) {
    return 'Connesso a GitHub come @$login';
  }

  @override
  String get githubConnectSaveFailed =>
      'GitHub l\'ha accettato, ma Lotti non è riuscito a salvarlo nel portachiavi. Riprova.';

  @override
  String get githubConnectSaveFailedTitle => 'Token non salvato';

  @override
  String get githubCreateTokenButton => 'Crea un token su GitHub';

  @override
  String get githubCreateTokenOpenFailed =>
      'Crea il token su github.com in Settings → Developer settings → Personal access tokens.';

  @override
  String get githubCreateTokenOpenFailedTitle =>
      'Il tuo browser non si è aperto';

  @override
  String get githubDescriptionHeading => 'Descrizione';

  @override
  String get githubDisconnectButton => 'Disconnetti';

  @override
  String get githubDisconnectedToast => 'Disconnesso da GitHub';

  @override
  String get githubDisconnectFailed =>
      'Questo dispositivo non è riuscito a rimuovere il token. Riprova.';

  @override
  String get githubDisconnectFailedTitle => 'Token non rimosso';

  @override
  String get githubFailureForbidden =>
      'Il token non può leggere questo contenuto. Controlla i suoi permessi.';

  @override
  String get githubFailureInvalidResponse =>
      'GitHub ha inviato una risposta che Lotti non è riuscito a leggere.';

  @override
  String get githubFailureNotFound =>
      'Non trovato, oppure il tuo token non vede questo repository.';

  @override
  String get githubFailureNoToken =>
      'Prima aggiungi il tuo token GitHub in Impostazioni → Impostazioni avanzate → GitHub.';

  @override
  String get githubFailureOffline =>
      'Impossibile raggiungere GitHub. Controlla la connessione.';

  @override
  String githubFailureRateLimited(String time) {
    return 'Il limite di richieste di GitHub è stato raggiunto. Lotti riproverà dopo le $time.';
  }

  @override
  String get githubFailureRateLimitedLater =>
      'Il limite di richieste di GitHub è stato raggiunto. Riprova più tardi.';

  @override
  String get githubFailureServer =>
      'GitHub ha avuto un problema. Riprova più tardi.';

  @override
  String get githubFailureUnauthorized =>
      'GitHub ha rifiutato il token. Potrebbe essere scaduto o revocato.';

  @override
  String get githubImageActions => 'Azioni immagine';

  @override
  String get githubImageAdded => 'Immagine aggiunta all\'attività';

  @override
  String get githubImageAddFailed =>
      'Non è stato possibile aggiungere l\'immagine all\'attività.';

  @override
  String get githubImageAddToTask => 'Aggiungi all\'attività';

  @override
  String githubImageLoading(String host) {
    return 'Caricamento dell\'immagine da $host';
  }

  @override
  String githubImageUnavailable(String host) {
    return 'Impossibile caricare l\'immagine da $host';
  }

  @override
  String get githubImageViewFullSize => 'Vedi a dimensione intera';

  @override
  String get githubLinkAlreadyLinked =>
      'Questa pull request è già collegata a questa attività.';

  @override
  String get githubLinkButton => 'Collega';

  @override
  String githubLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Questa pull request è già collegata ad altre $count attività. Vuoi collegarla anche a questa?',
      one: 'Questa pull request è già collegata a un\'altra attività. Vuoi collegarla anche a questa?',
    );
    return '$_temp0';
  }

  @override
  String githubLinkedElsewhereNamed(String title) {
    return 'Questa pull request è già collegata a «$title». Vuoi collegarla anche a questa?';
  }

  @override
  String get githubLinkElsewhereDecline => 'Non collegare';

  @override
  String get githubLinkHereToo => 'Collega anche qui';

  @override
  String get githubLinkNotAPullRequest => 'Non è una pull request.';

  @override
  String get githubLinkNotGitHub => 'Non è un link a github.com.';

  @override
  String get githubLinkNotStored =>
      'Impossibile salvare il collegamento. Riprova.';

  @override
  String get githubLinkPullRequestTitle => 'Collega una pull request';

  @override
  String get githubLinkUrlHint =>
      'https://github.com/proprietario/repo/pull/123';

  @override
  String get githubLinkUrlLabel => 'URL o proprietario/repo#123';

  @override
  String get githubMergeBehind => 'Indietro rispetto al branch base';

  @override
  String get githubMergeBlocked => 'Bloccata dalle regole del branch';

  @override
  String get githubMergeConflicts => 'Conflitti di merge';

  @override
  String get githubNoDescription =>
      'Questa pull request non ha una descrizione.';

  @override
  String get githubNoSummaryYet => 'Non ancora riassunta.';

  @override
  String get githubNoTokenFromOtherDevices =>
      'Non è ancora arrivato nessun token dagli altri tuoi dispositivi. Su un dispositivo che ne ha uno, usa «Invia ai miei altri dispositivi».';

  @override
  String get githubNotRefreshed => 'Aggiornamento non riuscito';

  @override
  String get githubNotRefreshedYet => 'Non ancora aggiornata';

  @override
  String get githubOpenOnGitHub => 'Apri su GitHub';

  @override
  String githubPickerEmpty(String repository) {
    return 'Non resta nessuna pull request aperta in $repository da collegare.';
  }

  @override
  String get githubPickerLinking => 'Collegamento della pull request';

  @override
  String get githubPickerLoading => 'Caricamento delle pull request aperte';

  @override
  String get githubPickerNoRepository =>
      'Assegna un repository GitHub alla categoria di questa attività per scegliere tra le sue pull request aperte.';

  @override
  String githubPickerOpenIn(String repository) {
    return 'Oppure scegline una da $repository';
  }

  @override
  String get githubPullRequestActions => 'Azioni della pull request';

  @override
  String githubPullRequestSize(int additions, int deletions) {
    return '$additions righe aggiunte, $deletions rimosse';
  }

  @override
  String get githubPullRequestsTitle => 'Pull request';

  @override
  String get githubRefreshingPullRequest => 'Aggiornamento della pull request';

  @override
  String get githubRefreshPullRequest => 'Aggiorna pull request';

  @override
  String get githubRepositoryHelper =>
      'proprietario/repo, oppure il link del repository su github.com';

  @override
  String get githubRepositoryHint => 'proprietario/repo';

  @override
  String get githubRepositoryInvalid =>
      'Non è un repository GitHub. Scrivi proprietario/repo.';

  @override
  String get githubRepositoryLabel => 'Repository';

  @override
  String get githubRepositorySectionDescription =>
      'Il repository in cui lavorano le attività di questa categoria. Quando colleghi una pull request a una di esse, puoi scegliere tra le pull request aperte di questo repository.';

  @override
  String get githubRepositorySectionTitle => 'GitHub';

  @override
  String get githubReviewApproved => 'Approvata';

  @override
  String get githubReviewChangesRequested => 'Modifiche richieste';

  @override
  String get githubReviewPending => 'Revisione richiesta';

  @override
  String get githubSendFailed =>
      'Non è stato possibile inviarlo agli altri tuoi dispositivi. Riprova.';

  @override
  String get githubSendToOtherDevices => 'Invia ai miei altri dispositivi';

  @override
  String get githubSentToOtherDevices =>
      'Inviato. Gli altri tuoi dispositivi lo riceveranno alla prossima sincronizzazione.';

  @override
  String get githubStatusClosed => 'Chiusa';

  @override
  String get githubStatusDraft => 'Bozza';

  @override
  String get githubStatusMerged => 'Unita';

  @override
  String get githubStatusOpen => 'Aperta';

  @override
  String get githubSummarize => 'Riassumi';

  @override
  String get githubSummarizeAgain => 'Riassumi di nuovo';

  @override
  String get githubSummarizing => 'Sto scrivendo il riassunto';

  @override
  String get githubSummaryAutomaticOff =>
      'I riassunti automatici sono disattivati per la categoria di questa attività. Tocca Riassumi per scriverne uno.';

  @override
  String get githubSummaryBusy => 'Un riassunto è già in fase di scrittura.';

  @override
  String get githubSummaryFailed =>
      'Non è stato possibile scrivere il riassunto. Riprova.';

  @override
  String get githubSummaryHeading => 'In breve';

  @override
  String get githubSummaryNoModel =>
      'Non c\'è nessun modello configurato per l\'agente di questa attività, quindi niente può scrivere il riassunto.';

  @override
  String get githubSummaryOnNextRefresh =>
      'Un riassunto verrà scritto al prossimo aggiornamento di questa pull request, oppure riassumila ora.';

  @override
  String get githubTokenChecksCaveat =>
      'I controlli CI dei repository privati possono essere incompleti: GitHub non dà a questi token accesso ai check run.';

  @override
  String get githubTokenHide => 'Nascondi token';

  @override
  String get githubTokenIntro =>
      'Lotti legge le pull request che colleghi alle attività con un token in sola lettura del tuo account GitHub. Crealo su GitHub — i permessi sono già compilati —, scegli i tuoi repository e incolla qui il token.';

  @override
  String get githubTokenLabel => 'Token di accesso personale';

  @override
  String get githubTokenPrivacy =>
      'Il token si sincronizza con crittografia end-to-end con gli altri tuoi dispositivi. Lotti lo usa solo per le richieste ad api.github.com.';

  @override
  String get githubTokenShow => 'Mostra token';

  @override
  String get githubTrackPullRequests => 'Monitoraggio delle pull request';

  @override
  String get githubTrackPullRequestsHint =>
      'Aggiunge una sezione per le pull request che realizzano questa attività.';

  @override
  String get githubUnlinkPullRequest => 'Scollega pull request';

  @override
  String get goalAddMenuTitle => 'Aggiungi a questo obiettivo';

  @override
  String get goalAddWriteCheckIn => 'Scrivi un check-in';

  @override
  String get goalAssessmentHistoryTitle => 'Riflessioni quotidiane';

  @override
  String get goalAssessmentImproving => 'In miglioramento';

  @override
  String get goalAssessmentMeasuredReadOnly =>
      'Misurato da Lotti: questa parte non è modificabile.';

  @override
  String get goalAssessmentMeasuredTitle => 'Ciò che Lotti ha misurato';

  @override
  String get goalAssessmentMet => 'Raggiunto';

  @override
  String get goalAssessmentMissed => 'Mancato';

  @override
  String get goalAssessmentMixed => 'Misto';

  @override
  String get goalAssessmentNote => 'Nota (facoltativa)';

  @override
  String get goalAssessmentPerDimension =>
      'Valuta le singole dimensioni (facoltativo)';

  @override
  String get goalAssessmentRecorded => 'Registrato';

  @override
  String goalAssessmentRecordFor(String dayName) {
    return 'Registra per $dayName';
  }

  @override
  String get goalAssessmentReflectToday => 'Rifletti su oggi';

  @override
  String goalAssessmentSpecVersion(int version) {
    return 'Obiettivo v$version applicato';
  }

  @override
  String goalAssessmentSuggestedProvenance(String agentName) {
    return 'Suggerito da $agentName, accettato da te';
  }

  @override
  String get goalAssessmentSuggestedProvenanceGeneric =>
      'Suggerito dal tuo agente obiettivo, accettato da te';

  @override
  String get goalAssessmentSuggestionHint =>
      'Suggerito dai dati misurati: cambialo se non sei d’accordo.';

  @override
  String get goalAssessmentUserProvenance => 'Valutato da te';

  @override
  String get goalAssessmentVerdictTitle => 'Com\'è andata la giornata?';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent% dell’obiettivo';
  }

  @override
  String goalBannerHiddenFromBar(String countdown) {
    return 'Nascosto dalla barra dei banner · torna tra $countdown';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Banner dell’obiettivo $goalTitle';
  }

  @override
  String goalBufferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni di margine',
      one: '1 giorno di margine',
      zero: 'Il margine scade oggi',
    );
    return '$_temp0';
  }

  @override
  String get goalCharterAdd => 'Scrivi su questo obiettivo';

  @override
  String get goalCharterHint =>
      'A cosa serve questo obiettivo, cosa conta per te e come dovrebbe seguirti il tuo coach? Per esempio: fammi una domanda guidata ogni mattina.';

  @override
  String get goalCharterOverBudget =>
      'Il tuo coach riesce a leggere solo la prima parte. Accorcia o unisci le voci perché venga letto tutto.';

  @override
  String get goalCharterRecord => 'Parla di questo obiettivo';

  @override
  String get goalCharterRecordingKept =>
      'Non è stato possibile aggiungerla a questo obiettivo. La tua registrazione è salvata nel diario.';

  @override
  String get goalCharterSaveFailed => 'Non è stato salvato. Riprova.';

  @override
  String get goalCharterTitle => 'Su questo obiettivo';

  @override
  String get goalChartSevenDayAverage => 'Media su 7 giorni';

  @override
  String get goalChartStepsDaily => 'Passi';

  @override
  String get goalChartStepsPerDay => 'Passi al giorno';

  @override
  String goalChatEmpty(String agentName) {
    return 'Inizia una conversazione con $agentName.';
  }

  @override
  String get goalChatFailed => 'Il messaggio non è stato inviato.';

  @override
  String get goalChatHistoryError =>
      'Impossibile caricare questa conversazione ora.';

  @override
  String goalChatMessageFooter(Object author, Object time) {
    return '$author · $time';
  }

  @override
  String goalChatMessageSemantics(String author, String time, String message) {
    return '$author, $time: $message';
  }

  @override
  String get goalChatPageTitle => 'Conversazione';

  @override
  String goalChatPlaceholder(String agentName) {
    return 'Parla con $agentName…';
  }

  @override
  String goalChatResponding(String agentName) {
    return '$agentName sta rispondendo…';
  }

  @override
  String goalChatTalkTo(String agentName) {
    return 'Parla con $agentName';
  }

  @override
  String get goalChatTalkToAgent => 'Parla con l\'agente';

  @override
  String get goalChatTalkToCoach => 'Parla con il tuo coach';

  @override
  String get goalChatYou => 'Tu';

  @override
  String get goalCheckInAddTime => 'Aggiungi tempo';

  @override
  String get goalCheckInAddVoiceNote => 'Aggiungi una nota vocale';

  @override
  String get goalCheckInClose => 'Chiudi';

  @override
  String get goalCheckInDayAction => 'Sposta registrazione';

  @override
  String get goalCheckInDayChange =>
      'Cambia il giorno di cui parla questo check-in';

  @override
  String get goalCheckInDayRecorded => 'Il giorno della registrazione';

  @override
  String get goalCheckInDayTitle => 'Quale giorno?';

  @override
  String goalCheckInDimensionsRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dimensioni valutate',
      one: '1 dimensione valutata',
    );
    return '$_temp0';
  }

  @override
  String get goalCheckInDiscardDraft => 'Elimina bozza';

  @override
  String get goalCheckInDraftLocal =>
      'Alla chiusura la bozza resta su questo dispositivo.';

  @override
  String get goalCheckInDraftRestored => 'Bozza ripristinata';

  @override
  String get goalCheckInHideTimer => 'Nascondi timer';

  @override
  String get goalCheckInKindNote => 'Nota';

  @override
  String get goalCheckInKindReflection => 'Riflessione quotidiana';

  @override
  String get goalCheckInKindVoice => 'Check-in vocale';

  @override
  String goalCheckInMinutes(int count) {
    return '$count min';
  }

  @override
  String get goalCheckInNoteKeptSeparate =>
      'Tenuto separato dalla nota che hai scritto';

  @override
  String goalCheckInRecordedOn(String date, String time) {
    return 'Registrato il $date, $time';
  }

  @override
  String get goalCheckInRecorderBusyBody =>
      'Fermala qui e verrà salvata dove è stata avviata. Poi potrai parlare.';

  @override
  String get goalCheckInSave => 'Salva check-in';

  @override
  String get goalCheckInsEmptyInvitation =>
      'Racconta al tuo coach cosa sta succedendo davvero: trenta secondi, con parole tue, ogni volta che vale la pena.';

  @override
  String get goalCheckInSessionEdit => 'Modifica tempo';

  @override
  String get goalCheckInSessionPause => 'Pausa';

  @override
  String goalCheckInSessionPaused(String elapsed) {
    return 'In pausa · $elapsed';
  }

  @override
  String get goalCheckInSessionResume => 'Riprendi';

  @override
  String goalCheckInSessionRunning(String elapsed) {
    return 'Stai riflettendo · $elapsed';
  }

  @override
  String get goalCheckInShowTimer => 'Mostra timer';

  @override
  String get goalCheckInsLoadFailed =>
      'I tuoi check-in non sono stati caricati.';

  @override
  String get goalCheckInsSeeAll => 'Vedi tutti i check-in';

  @override
  String get goalCheckInsTitle => 'Check-in';

  @override
  String goalCheckInsTitleWithCount(int count) {
    return 'Check-in · $count';
  }

  @override
  String get goalCheckInStopRunning => 'Ferma quella registrazione';

  @override
  String get goalCheckInTimeQuickPickHint =>
      'Quanto ti ha richiesto questo check-in?';

  @override
  String goalCheckInTimeSemanticsLabel(String label) {
    return 'Tempo dedicato: $label';
  }

  @override
  String get goalCheckInTimeSpentTitle => 'Tempo dedicato';

  @override
  String goalCheckInTimeSpentValue(String label) {
    return 'Tempo dedicato · $label';
  }

  @override
  String get goalCheckInTranscriptionOff =>
      'Gli aggiornamenti automatici sono disattivati per questo obiettivo, quindi il tuo check-in non è stato trascritto. Tocca Riprova per trascriverlo ora.';

  @override
  String get goalCheckInUnderAMinute => '< 1 min';

  @override
  String get goalCheckInWritePlaceholder => 'Cosa sta succedendo?';

  @override
  String goalCoachBehind(String title, int done, int target) {
    return '$title è in ritardo: $done su $target.';
  }

  @override
  String goalCoachNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obiettivi hanno bisogno di te oggi.',
      one: 'Un obiettivo ha bisogno di te oggi.',
    );
    return '$_temp0';
  }

  @override
  String get goalCoachNothingToday => 'Oggi niente ha bisogno di te.';

  @override
  String get goalCoachPlayAloud => 'Ascolta ad alta voce';

  @override
  String get goalCoachTitle => 'Il tuo coach';

  @override
  String get goalCoachTodayDone => 'Per oggi è fatta.';

  @override
  String get goalCoarseHealthBehind => 'In ritardo';

  @override
  String get goalCoarseHealthNotEnoughData => 'Dati insufficienti';

  @override
  String get goalCompositeLastSevenDays => 'Ultimi 7 giorni';

  @override
  String goalCompositeProgressSummary(
    int metCount,
    int dimensionCount,
    int requiredCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      requiredCount,
      locale: localeName,
      other: '$requiredCount necessarie',
      one: '1 necessaria',
    );
    return 'Ieri: $metCount di $dimensionCount dimensioni · $_temp0.';
  }

  @override
  String get goalCompositeProgressTitle => 'L\'intero obiettivo';

  @override
  String get goalCreateFailed =>
      'Salvataggio dell’obiettivo non riuscito: riprova.';

  @override
  String get goalCreateHabitCountLabel => 'Volte ogni 7 giorni (per abitudine)';

  @override
  String get goalCreateHabitCountRange => 'Il numero deve essere tra 1 e 7.';

  @override
  String get goalCreateHabitsLabel => 'Abitudini da seguire';

  @override
  String get goalCreateHabitsLoadFailed =>
      'Impossibile caricare le tue abitudini al momento: riprova tra un attimo.';

  @override
  String get goalCreateNameLabel => 'Nome';

  @override
  String get goalCreateSaveButton => 'Crea obiettivo';

  @override
  String get goalCreateStatementLabel => 'Enunciato dell’obiettivo';

  @override
  String get goalCreateStepsTargetLabel => 'Passi medi al giorno';

  @override
  String get goalCreateTypeHabits => 'Routine di abitudini';

  @override
  String get goalCreateTypeSteps => 'Passi giornalieri (settimana mobile)';

  @override
  String get goalCreateValidationMissing =>
      'Dai un nome all’obiettivo e almeno un criterio.';

  @override
  String goalDayCheckInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-in',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String goalDaysActionsSummary(int met, int total) {
    return 'Ieri: $met di $total fatte.';
  }

  @override
  String goalDaysToRecover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Servono $count giorni completati con successo per recuperare',
      one: 'Serve 1 giorno completato con successo per recuperare',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteConfirmButton => 'Elimina obiettivo';

  @override
  String get goalDeleteDialogContent =>
      'Questo rimuove l’obiettivo e il suo coach dalla tua lista su tutti i dispositivi. Non è reversibile.';

  @override
  String get goalDeleteDialogTitle => 'Eliminare questo obiettivo?';

  @override
  String get goalDeleteMenuItem => 'Elimina obiettivo';

  @override
  String goalDetailAlsoInGoal(String goals) {
    return 'Anche in $goals';
  }

  @override
  String get goalDetailCompletionRateTitle =>
      'Tasso di completamento dell’obiettivo';

  @override
  String get goalDetailGoalDaysTitle => 'Giorni dell\'obiettivo';

  @override
  String get goalDetailHealthUnavailable =>
      'Impossibile caricare lo stato di questo obiettivo al momento.';

  @override
  String get goalDetailNoReport =>
      'Ancora nessun report. Il tuo coach ne scriverà uno al primo cambiamento che conta.';

  @override
  String get goalDetailNotFound => 'Questo obiettivo non esiste più.';

  @override
  String goalDetailReadAsOf(String ago) {
    return 'aggiornato $ago';
  }

  @override
  String get goalDetailSayingTitle => 'Cosa dice il tuo agente';

  @override
  String get goalDetailSignalsTitle => 'Misure';

  @override
  String get goalDetailStatementLabel => 'Il tuo obiettivo';

  @override
  String get goalDetailThisWeekTitle => 'Questa settimana';

  @override
  String get goalDetailTimelineTitle => 'Interazioni';

  @override
  String get goalDetailUpdateFailed => 'Ultimo aggiornamento non riuscito';

  @override
  String goalDetailUpdateFailedWithReason(String reason) {
    return 'Ultimo aggiornamento non riuscito — $reason';
  }

  @override
  String get goalDetailWatchingSignals =>
      'Il tuo coach vede solo ciò che è elencato qui.';

  @override
  String get goalDetailWatchingTitle => 'Osserva';

  @override
  String get goalDimensionCategoryTimeSource => 'Tempo di categoria monitorato';

  @override
  String get goalDimensionCheckInTimeSource => 'Tempo dedicato ai check-in';

  @override
  String goalDimensionHabitReading(int currentCount, int targetCount) {
    return '$currentCount di $targetCount questa finestra';
  }

  @override
  String goalDimensionHabitReadingOverTarget(
    int currentCount,
    int targetCount,
  ) {
    return '$currentCount questa finestra · obiettivo $targetCount';
  }

  @override
  String goalDimensionHabitReadingOverTargetWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount · obiettivo $targetCount · $window';
  }

  @override
  String goalDimensionHabitReadingWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount di $targetCount · $window';
  }

  @override
  String get goalDimensionHabitSource => 'Completamenti di abitudini';

  @override
  String get goalDimensionHealthSource => 'Dati sanitari';

  @override
  String get goalDimensionLabelTimeSource => 'Tempo monitorato per etichetta';

  @override
  String get goalDimensionMeasurableSource => 'Il tuo misurabile';

  @override
  String goalDimensionMetricReading(String currentValue, String targetValue) {
    return '$currentValue di $targetValue';
  }

  @override
  String goalDimensionMetricReadingWithUnit(
    String currentValue,
    String targetValue,
    String unitName,
  ) {
    return '$currentValue di $targetValue $unitName';
  }

  @override
  String get goalDimensionNeedsAttentionStatus => 'Ha bisogno di attenzione';

  @override
  String get goalDimensionNoDataNote =>
      'Non ci sono ancora dati sufficienti per giudicare questa dimensione.';

  @override
  String get goalDimensionOnTargetTodayStatus => 'Nell\'obiettivo oggi';

  @override
  String get goalDimensionOnTrackStatus => 'In pista';

  @override
  String get goalDimensionRecordedByAgent =>
      'Detto da te e registrato dopo la tua approvazione.';

  @override
  String goalDimensionRecordedByAgentDetails(
    String agentName,
    String recordedAt,
  ) {
    return 'Detto da te, registrato da $agentName, $recordedAt';
  }

  @override
  String goalDimensionRollingAverageRow(String name) {
    return '$name · media su 7 giorni';
  }

  @override
  String goalDominantIssueBadge(Object dimensionName) {
    return '$dimensionName ha bisogno di attenzione';
  }

  @override
  String get goalEarlierDayAction => 'Giorno precedente';

  @override
  String goalEarlierDayMarked(String day) {
    return 'Segnato come fatto per $day';
  }

  @override
  String get goalEarlierDaysTitle => 'Segna come fatto un giorno precedente';

  @override
  String get goalFormAddDimension => 'Aggiungi dimensione';

  @override
  String get goalFormAddSignal => 'Aggiungi qualcosa da seguire';

  @override
  String get goalFormBloodPressureSource =>
      'Sistolica e diastolica · mmHg · media su 7 giorni';

  @override
  String get goalFormBriefingLanguageAutomatic => 'Automatica';

  @override
  String goalFormBriefingLanguageAutomaticNamed(String language) {
    return 'Automatica · $language';
  }

  @override
  String get goalFormBriefingLanguageHelper =>
      'La lingua in cui scrivo i tuoi briefing. Automatica segue il tuo diario.';

  @override
  String get goalFormBriefingLanguageLabel => 'Lingua dei briefing';

  @override
  String goalFormBriefingLanguageSuggestion(String language) {
    return 'Il tuo diario ora è in $language.';
  }

  @override
  String goalFormBriefingLanguageUse(String language) {
    return 'Usa $language';
  }

  @override
  String goalFormCalendarWeekNote(String habits) {
    return 'Si conta da lunedì a domenica: $habits.';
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
        '1': 'ora',
        'other': 'ore',
      },
    );
    return '$categoryName: $direction $target $_temp0 ogni 7 giorni mobili';
  }

  @override
  String get goalFormCategoryTimeSource =>
      'Tempo registrato · ore ogni 7 giorni mobili';

  @override
  String get goalFormCategoryTimeTarget => 'Ore ogni 7 giorni mobili';

  @override
  String get goalFormCheckInMinutesPerDay => 'Minuti al giorno';

  @override
  String get goalFormCheckInMinutesPerWeek => 'Minuti a settimana';

  @override
  String get goalFormCheckInsAreSubstanceSubtitle =>
      'Non solo al fatto che hai fatto il check-in.';

  @override
  String get goalFormCheckInsAreSubstanceTitle =>
      'Risponderò a ciò che mi racconti';

  @override
  String goalFormCheckInTimeCadence(num minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min di check-in al giorno';
  }

  @override
  String get goalFormCheckInTimeSignal =>
      'minuti dedicati ai check-in su questo obiettivo';

  @override
  String get goalFormCheckInTimeTitle => 'Tempo di check-in';

  @override
  String get goalFormChooseHabit => 'Scegli un’abitudine esistente';

  @override
  String get goalFormCompositeAll => 'Tutte le dimensioni';

  @override
  String get goalFormCompositeAllHint =>
      'Più severo: ogni dimensione deve essere soddisfatta.';

  @override
  String get goalFormCompositeAny => 'Qualsiasi dimensione';

  @override
  String get goalFormCompositeAnyHint =>
      'Più sciolto: è sufficiente una dimensione soddisfatta.';

  @override
  String goalFormCompositeAtLeast(int requiredCount, int dimensionCount) {
    return 'Almeno $requiredCount di $dimensionCount';
  }

  @override
  String get goalFormCompositeAtLeastHint =>
      'Scegli quante dimensioni devono essere soddisfatte.';

  @override
  String get goalFormCompositeRule => 'Come si realizza questo obiettivo';

  @override
  String get goalFormConfirmTitle => 'Conosci il tuo coach';

  @override
  String get goalFormContinue => 'Continua';

  @override
  String get goalFormCostHonesty =>
      'Usa il provider IA che hai configurato. Puoi vedere in qualsiasi momento quanto è costato nella pagina di questo obiettivo.';

  @override
  String get goalFormDecreaseTarget => 'Riduci l’obiettivo settimanale';

  @override
  String get goalFormDefaultPersonaName => 'Juno';

  @override
  String get goalFormDiastolicTarget => 'Diastolica (mmHg)';

  @override
  String get goalFormDirectionAtLeast => 'Almeno';

  @override
  String get goalFormDirectionAtMost => 'Al massimo';

  @override
  String get goalFormDiscardChangesMessage =>
      'Scartare le tue modifiche a questo obiettivo? La versione salvata resta com\'è.';

  @override
  String get goalFormEditTitle => 'Modifica obiettivo';

  @override
  String goalFormEditVersion(int version) {
    return 'Questo avvia la versione $version. La cronologia viene conservata.';
  }

  @override
  String get goalFormExampleGym => 'palestra due volte a settimana';

  @override
  String get goalFormExampleHealth => 'tenere la pressione sotto controllo';

  @override
  String get goalFormExampleRead => 'leggere prima di dormire';

  @override
  String get goalFormExampleWalk => 'camminare di più';

  @override
  String get goalFormFooter =>
      'Puoi rinominare, ricalibrare, mettere in pausa o eliminare questo obiettivo in qualsiasi momento.';

  @override
  String get goalFormGenericIntentionWords =>
      'e,costante,coerente,quotidiano,quotidiana,giorno,giorni,ogni,obiettivo,abitudine,mese,mensile,mesi,per,regolare,routine,tempo,volta,volte,settimana,settimanale,settimane,anno,annuale,anni,quotidiane,regolari,settimanali,annuali,mensili,abitudini,obiettivi';

  @override
  String get goalFormGoalNameLabel => 'Nome dell\'obiettivo';

  @override
  String get goalFormGoalSectionTitle => 'Il tuo obiettivo';

  @override
  String goalFormHabitCadence(String habit, int count) {
    return '$habit ($count degli ultimi 7 giorni)';
  }

  @override
  String get goalFormHabitSignal => 'conta quando spunti l’abitudine';

  @override
  String get goalFormHealthBloodPressureDiastolic =>
      'Pressione sanguigna diastolica';

  @override
  String get goalFormHealthBloodPressureSystolic =>
      'Pressione sanguigna sistolica';

  @override
  String goalFormHealthCadence(
    String healthName,
    String direction,
    String target,
    String unitName,
  ) {
    return '$healthName: media su 7 giorni $direction $target $unitName';
  }

  @override
  String get goalFormHealthData => 'Dati sanitari';

  @override
  String get goalFormHealthReadingsSignal => 'usa i tuoi valori misurati';

  @override
  String goalFormHealthSource(String unitName) {
    return 'Dati sanitari · $unitName · media su 7 giorni';
  }

  @override
  String goalFormHealthTarget(String unitName) {
    return 'Obiettivo ($unitName)';
  }

  @override
  String get goalFormHealthWeight => 'Peso';

  @override
  String get goalFormIncreaseTarget => 'Aumenta l’obiettivo settimanale';

  @override
  String get goalFormIntentionHelper =>
      'Dillo a modo tuo: è così che ne parlerà il tuo coach.';

  @override
  String get goalFormIntentionHint =>
      'Andare in palestra due volte a settimana e continuare gli esercizi mattutini.';

  @override
  String get goalFormIntentionPrompt => 'Verso cosa vuoi lavorare?';

  @override
  String goalFormLabelTimeCadence(
    String labelName,
    String direction,
    String target,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      target,
      {
        '1': 'ora',
        'other': 'ore',
      },
    );
    return '$labelName: $direction $target $_temp0 al giorno';
  }

  @override
  String get goalFormLabelTimeSource =>
      'Tempo registrato con questa etichetta · ore al giorno';

  @override
  String get goalFormLabelTimeTarget => 'Ore al giorno';

  @override
  String get goalFormMappingIntro =>
      'Scegli cosa conta e inserisci i valori adatti al tuo obiettivo.';

  @override
  String get goalFormMappingTitle => 'Ecco cosa posso osservare';

  @override
  String goalFormMeasurableCadence(String measurableName, String target) {
    return '$measurableName: $target per settimana continuativa';
  }

  @override
  String goalFormMeasurableSource(String unitName) {
    return 'Il tuo misurabile · $unitName';
  }

  @override
  String get goalFormMeasurementVerbs =>
      'misurare,misura,misurato,misurazione,registrare,registra,registrato,registrazione,annotare,annota,annotato,controllare,controlla,controllato,controllo,verificare,verifica,verificato,monitorare,monitora,monitorato,tracciare,traccia,tracciato,misurata,misurate,misurati,registrata,registrate,registrati,annotata,annotate,controllata,controllate,verificata,verificate,monitorata,monitorate,tracciata,tracciate,annotati,controllati,verificati,monitorati,tracciati';

  @override
  String get goalFormNoHabits => 'Non ci sono ancora abitudini attive.';

  @override
  String get goalFormOpenHabits => 'Crea prima un’abitudine';

  @override
  String get goalFormPersonaLabel => 'Nome del coach';

  @override
  String get goalFormPreservedCriteriaSummary =>
      'Ciò che viene seguito e la programmazione verranno mantenuti esattamente.';

  @override
  String goalFormProgress(int step, int total) {
    return 'Passaggio $step di $total';
  }

  @override
  String get goalFormRefusalBody =>
      'Aggiungi qualcosa da seguire: un’abitudine, una misura o il tempo dedicato ai check-in.';

  @override
  String get goalFormRefusalTitle => 'Come vuoi monitorare i progressi?';

  @override
  String goalFormRestatement(String signals) {
    return 'Seguirò $signals.';
  }

  @override
  String get goalFormRollingNote =>
      'Gli obiettivi settimanali includono oggi e i 6 giorni precedenti.';

  @override
  String get goalFormRollingNoteOthers =>
      'Gli altri obiettivi settimanali includono oggi e i 6 giorni precedenti.';

  @override
  String get goalFormSaveChanges => 'Salva la nuova versione';

  @override
  String get goalFormStatementInWordsLabel => 'Con parole tue';

  @override
  String get goalFormStatementLabel => 'Il tuo obiettivo, con parole tue';

  @override
  String goalFormStepsCadence(String target) {
    return '$target passi al giorno in media su 7 giorni';
  }

  @override
  String get goalFormStepsDailyTarget => 'Obiettivo giornaliero';

  @override
  String get goalFormStepsSignal => 'conteggio automatico dei passi';

  @override
  String get goalFormSuggestedSignals => 'Suggeriti';

  @override
  String get goalFormSystolicTarget => 'Sistolica (mmHg)';

  @override
  String get goalFormUnsupportedCriteria =>
      'Questo obiettivo usa una mappatura che l’editor non può modificare in sicurezza. Puoi comunque rinominare l’obiettivo, l’intenzione e il coach.';

  @override
  String get goalFormValidationIdentity =>
      'Dai un nome all’obiettivo e al suo agente.';

  @override
  String get goalFormValidationIntention =>
      'Prima descrivi verso cosa vuoi lavorare.';

  @override
  String get goalFormValidationMapping =>
      'Scegli almeno una cosa che il tuo coach può davvero vedere.';

  @override
  String get goalFormValidationPersona => 'Dai un nome al tuo coach.';

  @override
  String get goalFormValidationTarget => 'Imposta un obiettivo per continuare.';

  @override
  String get goalFormValidationTitle => 'Dai un nome al tuo obiettivo.';

  @override
  String goalFormWeeklyTarget(int count) {
    return '$count×/settimana';
  }

  @override
  String get goalFormYourMeasurables => 'I tuoi misurabili';

  @override
  String get goalHabitAdd => 'Aggiungi un’abitudine';

  @override
  String get goalHabitCheckOffAction => 'Segna fatto';

  @override
  String goalHabitCheckOffSuggestion(String dimension) {
    return '$dimension registrato oggi — spuntare questa abitudine?';
  }

  @override
  String get goalHabitChecksOff => 'Spuntata da';

  @override
  String get goalHabitDays => 'Giorni già fatti';

  @override
  String goalHabitDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni già fatti',
      one: '1 giorno già fatto',
    );
    return '$_temp0';
  }

  @override
  String get goalHabitDaysEarlier => 'Mostra i giorni precedenti';

  @override
  String get goalHabitDaysHelp =>
      'Tocca un giorno per aggiungerlo o toglierlo. I giorni già registrati restano come sono.';

  @override
  String goalHabitDaysSaid(String words) {
    return 'Ricavato da «$words». Controlla, per favore.';
  }

  @override
  String goalHabitDoneProposalSummary(String title, String day) {
    return 'Segna come fatto: $title, $day';
  }

  @override
  String get goalHabitEveryDay => 'Ogni giorno';

  @override
  String get goalHabitExisting => 'Già tra le tue abitudini';

  @override
  String get goalHabitMakeNew => 'Crea una nuova abitudine';

  @override
  String goalHabitMatchDone(int count) {
    return 'Fatta in $count degli ultimi 28 giorni';
  }

  @override
  String goalHabitMayBe(String name) {
    return 'Forse ce l’hai già: $name';
  }

  @override
  String get goalHabitMayExist => 'Forse ce l’hai già';

  @override
  String get goalHabitName => 'Cosa fai';

  @override
  String get goalHabitPickSignals => 'Scegli le misure';

  @override
  String get goalHabitReview => 'Controlla e modifica';

  @override
  String get goalHabitTitle => 'Abitudine';

  @override
  String get goalHealthTrendDown => 'In calo';

  @override
  String get goalHealthTrendFlat => 'Stabile';

  @override
  String get goalHealthTrendUp => 'In aumento';

  @override
  String goalHomeCatchUp(String name) {
    return 'Da recuperare oggi: $name';
  }

  @override
  String goalHomeCountDays(int done, int target, int days) {
    return '$done su $target in $days giorni';
  }

  @override
  String goalHomeCountMonth(int done, int target) {
    return '$done su $target questo mese';
  }

  @override
  String goalHomeCountWeek(int done, int target) {
    return '$done su $target questa settimana';
  }

  @override
  String get goalHomeGroupAnyDay => 'Un giorno qualsiasi di questa settimana';

  @override
  String get goalHomeGroupNotToday => 'Non oggi';

  @override
  String goalHomeMarkedDone(String name) {
    return 'Segnato come fatto: $name';
  }

  @override
  String goalHomeNextStepOn(String day, String title) {
    return '$day: $title';
  }

  @override
  String goalHomeNextStepSince(String day, String title) {
    return 'Da $day, prossimo passo: $title';
  }

  @override
  String goalHomeNextStepToday(String title) {
    return 'Oggi, prossimo passo: $title';
  }

  @override
  String goalHomeTodayItem(String name) {
    return 'Oggi: $name';
  }

  @override
  String goalHomeToLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oggi: $count abitudini da registrare',
      one: 'Oggi: 1 abitudine da registrare',
    );
    return '$_temp0';
  }

  @override
  String goalHomeToLogAnyDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abitudini da registrare',
      one: '1 abitudine da registrare',
    );
    return '$_temp0';
  }

  @override
  String get goalLogTodayLinkedHint => 'Si aggiorna dalla fonte collegata';

  @override
  String get goalLogTodayTitle => 'Registra oggi';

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
        'missing': '$date: nessun valore; obiettivo $target',
        'met': '$date: $value; obiettivo $target; raggiunto',
        'other': '$date: $value; obiettivo $target; non raggiunto',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalMetricLegendOffTarget => 'Fuori obiettivo';

  @override
  String get goalMetricLegendOnTarget => 'In obiettivo';

  @override
  String get goalNextStepAdd => 'Aggiungi il prossimo passo';

  @override
  String get goalNextStepAddFailed =>
      'Impossibile aggiungere il prossimo passo.';

  @override
  String get goalNextStepAllDone =>
      'Tutti i passi finora sono fatti. Qual è il prossimo?';

  @override
  String goalNextStepDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fatti',
      one: '1 fatto',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepDue(String date) {
    return 'Entro $date';
  }

  @override
  String goalNextStepMoreOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'altri $count da fare',
      one: '1 altro da fare',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepProposalSummary(String title) {
    return 'Prossimo passo: $title';
  }

  @override
  String get goalNextStepTitle => 'Prossimo passo';

  @override
  String get goalNextStepUntitled => 'Attività senza titolo';

  @override
  String get goalNudgeStatusDismissed => 'Ignorato';

  @override
  String get goalNudgeStatusExpired => 'Scaduto';

  @override
  String get goalNudgeStatusRetired => 'Ritirato';

  @override
  String get goalNudgeStatusSuperseded => 'Sostituito';

  @override
  String get goalOffTrackNotificationBody =>
      'Un buon momento per rimetterti in pista.';

  @override
  String goalOffTrackNotificationTitle(String goal) {
    return '$goal: sei in ritardo';
  }

  @override
  String get goalPageLoadFailed =>
      'La pagina di questo obiettivo non è stata caricata.';

  @override
  String goalPanelAddTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Aggiungi a oggi',
        'yesterday': 'Aggiungi a ieri',
        'other': 'Aggiungi a $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelAlreadyCounted => 'Conta già';

  @override
  String goalPanelAnotherFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Un’altra registrazione per oggi',
        'yesterday': 'Un’altra registrazione per ieri',
        'other': 'Un’altra registrazione per $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelConfirmFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Conferma per oggi',
        'yesterday': 'Conferma per ieri',
        'other': 'Conferma per $weekday',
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
        'today': 'Conta per oggi',
        'yesterday': 'Conta per ieri',
        'other': 'Conta per $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCountedWithout => 'Segnato come fatto senza check-in.';

  @override
  String goalPanelDiscardBody(String length) {
    return '$length registrati. Non si possono recuperare.';
  }

  @override
  String get goalPanelDontCount => 'Non contare';

  @override
  String get goalPanelFullRecording => 'Registrazione completa';

  @override
  String get goalPanelHereNow => 'La registrazione è qui ora';

  @override
  String get goalPanelKeep => 'Tienila';

  @override
  String goalPanelLastDays(int done, int days) {
    return '$done degli ultimi $days giorni';
  }

  @override
  String get goalPanelListen => 'Ascolta';

  @override
  String get goalPanelMoveAfterStop => 'Puoi spostarla dopo lo stop.';

  @override
  String get goalPanelMoveCounted =>
      'Niente viene sostituito. Conta per il giorno che scegli.';

  @override
  String goalPanelMoveTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Spostala a oggi',
        'yesterday': 'Spostala a ieri',
        'other': 'Spostala a $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelMoveWaiting => 'Niente viene sostituito. Confermi dopo.';

  @override
  String get goalPanelNothingYet => 'Ancora niente';

  @override
  String get goalPanelOpenNote => 'Apri nota';

  @override
  String get goalPanelOwnWords => 'Con parole tue';

  @override
  String goalPanelPausedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'In pausa per oggi',
        'yesterday': 'In pausa per ieri',
        'other': 'In pausa per $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Registra per oggi',
        'yesterday': 'Registra per ieri',
        'other': 'Registra per $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Registrazione in corso per oggi',
        'yesterday': 'Registrazione in corso per ieri',
        'other': 'Registrazione in corso per $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingWaiting(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Rivedi la registrazione per oggi',
        'yesterday': 'Rivedi la registrazione per ieri',
        'other': 'Rivedi la registrazione per $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelSavedAdd => 'Salvata, ma non ancora aggiunta.';

  @override
  String get goalPanelSavedConfirm => 'Salvata. Conferma per contarla.';

  @override
  String goalPanelSavedConfirmFirst(int count) {
    return 'Salvata. 1 di $count da confermare.';
  }

  @override
  String get goalPanelSummary => 'Riassunto';

  @override
  String get goalPanelSummaryComing =>
      'Con parole tue. Un riassunto sta arrivando.';

  @override
  String goalPatternBusiestHour(String hour) {
    return 'La maggior parte delle sessioni inizia intorno alle $hour:00. Apri Insights per un\'analisi più approfondita.';
  }

  @override
  String get goalPatternTitle => 'Modello di tempistica';

  @override
  String get goalPendingProposalBadge => 'Proposta in attesa';

  @override
  String get goalPickerSearchHint => 'Cerca obiettivi';

  @override
  String get goalProgressAgesOut => 'esce stasera';

  @override
  String goalProgressCompactSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni riusciti nella finestra di sette giorni',
      one: '1 giorno riuscito nella finestra di sette giorni',
      zero: 'Nessun giorno riuscito nella finestra di sette giorni',
    );
    return '$_temp0';
  }

  @override
  String get goalProgressDone => 'fatto · obiettivo raggiunto';

  @override
  String get goalProgressHabitDayNoEntry => 'Nessuna registrazione';

  @override
  String goalProgressHabitDaySemantics(String date, String outcome) {
    return '$date: $outcome';
  }

  @override
  String goalProgressHabitTarget(int count) {
    return '$count× ogni 7 giorni';
  }

  @override
  String goalProgressHabitTargetWindow(int count, String window) {
    return '$count× · $window';
  }

  @override
  String get goalProgressPartial => 'fatto · obiettivo non ancora raggiunto';

  @override
  String get goalProgressStripLoading =>
      'Il registro giornaliero è ancora in caricamento';

  @override
  String get goalProgressToday => 'oggi';

  @override
  String get goalPromiseAdd => 'Aggiungi una promessa';

  @override
  String get goalPromiseEdit => 'Modifica la tua promessa';

  @override
  String get goalPromiseKeep => 'Oggi l\'ho mantenuta';

  @override
  String goalPromiseKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mantenuta $count volte questa settimana',
      one: 'Mantenuta una volta questa settimana',
    );
    return '$_temp0';
  }

  @override
  String get goalPromiseKeptToday => 'Mantenuta oggi';

  @override
  String get goalPromiseThenHint =>
      'Mi metto le scarpe e cammino per dieci minuti';

  @override
  String get goalPromiseThenLabel => 'Cosa faccio allora';

  @override
  String get goalPromiseTitle => 'La tua promessa';

  @override
  String get goalPromiseWhenHint => 'Quando voglio saltare una corsa';

  @override
  String get goalPromiseWhenLabel => 'Quando diventa difficile';

  @override
  String get goalQuestionBannerCta => 'Rispondi nella chat';

  @override
  String get goalQuestionBannerHeadline => 'Il tuo coach ha una domanda';

  @override
  String get goalQuestionDismiss => 'Chiudi la domanda';

  @override
  String get goalReadingAboveTarget => 'Sopra l’obiettivo';

  @override
  String goalReadingAboveTargetNamed(String name) {
    return '$name: sopra l’obiettivo';
  }

  @override
  String goalReadingAverage(String average, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$average in media, da $_temp0 di misurazioni. Obiettivo: $target.';
  }

  @override
  String get goalReadingBelowTarget => 'Sotto l’obiettivo';

  @override
  String goalReadingBelowTargetNamed(String name) {
    return '$name: sotto l’obiettivo';
  }

  @override
  String goalReadingFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return 'Finora $_temp0 di misurazioni. Misurazioni in qualche altro giorno danno una media attendibile.';
  }

  @override
  String goalReadingFewNamed(String name) {
    return '$name: troppo poche misurazioni';
  }

  @override
  String goalReadingNone(String date) {
    return 'Nessuna misurazione recente. L’ultima è del $date.';
  }

  @override
  String get goalReadingOnTarget => 'Nell’obiettivo';

  @override
  String get goalRecordOfferConflict =>
      'Hai già registrato questo misurabile in uno di questi giorni. Chiedi cosa dovrebbe essere conservato prima di registrare qualsiasi cosa.';

  @override
  String get goalRecordOfferDeselectRow => 'Deseleziona riga';

  @override
  String get goalRecordOfferDismiss => 'Ignora';

  @override
  String get goalRecordOfferEstimatedSplit =>
      'Ripartizione stimata: modifica se necessario';

  @override
  String get goalRecordOfferIntro =>
      'Ho trovato una quantità in ciò che hai detto. Controlla i valori prima di registrare qualsiasi cosa.';

  @override
  String get goalRecordOfferInvalidValue =>
      'Immettere un valore maggiore di zero.';

  @override
  String get goalRecordOfferNothingSelected =>
      'Scegli almeno una riga da registrare.';

  @override
  String goalRecordOfferOverline(String agentName, String measurableName) {
    return '$agentName propone · registra in $measurableName';
  }

  @override
  String goalRecordOfferProvenance(String agentName) {
    return 'Detto da te, registrato da $agentName';
  }

  @override
  String goalRecordOfferReceipt(int entryCount, String agentName) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount voci',
      one: '1 voce',
    );
    return 'Registrato · $_temp0 · detto da te, registrato da $agentName';
  }

  @override
  String goalRecordOfferRecordMany(int entryCount) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount voci',
      one: '1 voce',
    );
    return 'Registra $_temp0';
  }

  @override
  String get goalRecordOfferRecordOne => 'Registrare la voce';

  @override
  String get goalRecordOfferSelectRow => 'Seleziona riga';

  @override
  String goalReliabilityWeeks(int achieved) {
    return '$achieved / 6 settimane';
  }

  @override
  String goalReportReflectionAnswers(String dates) {
    return 'Sui tuoi check-in: $dates';
  }

  @override
  String get goalReportSectionChange => 'Ultimo cambiamento';

  @override
  String get goalReportSectionCoverage => 'Copertura dei dati';

  @override
  String get goalReportSectionNext => 'Prossimi passi';

  @override
  String get goalReportSectionReflection => 'Dai tuoi check-in';

  @override
  String get goalReportSectionStanding => 'A che punto sei';

  @override
  String get goalReportSectionWindow => 'La finestra più ampia';

  @override
  String goalSentTo(String provider) {
    return 'Inviato a $provider';
  }

  @override
  String get goalSetupAlsoRemember => 'Ricorderò anche';

  @override
  String goalSetupAtLeast(String measure, String target) {
    return '$measure: almeno $target';
  }

  @override
  String goalSetupAtMost(String measure, String target) {
    return '$measure: al massimo $target';
  }

  @override
  String get goalSetupByHand => 'Lo compilo io';

  @override
  String goalSetupCaption(int number) {
    return 'Nuovo obiettivo. Domanda $number';
  }

  @override
  String get goalSetupCaptionProposal => 'Nuovo obiettivo. Ultimo passo';

  @override
  String get goalSetupCaptionThinking => 'Nuovo obiettivo. Quasi fatto';

  @override
  String get goalSetupChangeAnswer => 'Modifica la risposta precedente';

  @override
  String goalSetupChangePart(String label, String text) {
    return 'Modifica $label: $text';
  }

  @override
  String get goalSetupFailed =>
      'Ora non ha funzionato. Le tue risposte sono ancora qui.';

  @override
  String get goalSetupFinish => 'È tutto';

  @override
  String get goalSetupHabits => 'Cosa farai';

  @override
  String get goalSetupHeardRight =>
      'Ho sentito bene? Se no, cambia le parole e invia.';

  @override
  String get goalSetupLessOften => 'Meno spesso';

  @override
  String get goalSetupMakeHabit => 'Rendilo un’abitudine';

  @override
  String get goalSetupMeasurablesHelp =>
      'Vengono inviate solo quelle che scegli, con nome e unità. I valori registrati restano qui.';

  @override
  String get goalSetupMedicineCaution =>
      'Qui si tratta di cambiare le tue medicine, quindi non l\'ho messo nel piano. Chiedi al tuo medico o al farmacista prima di cambiare qualcosa.';

  @override
  String get goalSetupMoreOften => 'Più spesso';

  @override
  String get goalSetupMySuggestion => 'Il mio suggerimento';

  @override
  String get goalSetupNextThinking => 'Fammi pensare alla prossima domanda.';

  @override
  String get goalSetupNoModel =>
      'Mi serve un modello per preparare il tuo obiettivo. Scegline uno nelle Impostazioni o compilalo tu.';

  @override
  String goalSetupNoTarget(String measure) {
    return '$measure: ancora nessun obiettivo';
  }

  @override
  String get goalSetupPartGoal => 'Obiettivo';

  @override
  String get goalSetupPartsHint => 'Tocca una parte per cambiarla.';

  @override
  String get goalSetupPartWatch => 'Cosa teniamo d\'occhio';

  @override
  String goalSetupProposalLine(String title) {
    return 'Questo è il tuo obiettivo: $title. Cominciamo?';
  }

  @override
  String get goalSetupQuestionWant => 'Cosa vuoi quest\'anno?';

  @override
  String get goalSetupQuestionWantHelp =>
      'Dillo o scrivilo come lo diresti a un amico.';

  @override
  String goalSetupSaved(String answer) {
    return 'Annotato: $answer';
  }

  @override
  String get goalSetupSaveFailed => 'Non ha funzionato. Non si è perso nulla.';

  @override
  String get goalSetupShowMeasurables => 'Mostra al coach le mie misure';

  @override
  String get goalSetupSkip => 'Salta questa domanda';

  @override
  String get goalSetupSound => 'Audio';

  @override
  String get goalSetupStart => 'Sì, cominciamo';

  @override
  String get goalSetupTargetKilograms => 'Obiettivo in chilogrammi';

  @override
  String get goalSetupTargetLower => 'Valore inferiore';

  @override
  String get goalSetupTargetUpper => 'Valore superiore';

  @override
  String get goalSetupThinking => 'Sto mettendo insieme il tuo obiettivo.';

  @override
  String goalSetupTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volte a settimana',
      one: 'Una volta a settimana',
    );
    return '$_temp0';
  }

  @override
  String get goalSetupTitle => 'Nuovo obiettivo';

  @override
  String get goalSetupTryAgain => 'Riprova';

  @override
  String goalSetupUpperOverLower(String upper, String lower) {
    return '$upper su $lower';
  }

  @override
  String get goalSetupWatchBloodPressure => 'Pressione sanguigna';

  @override
  String get goalSetupWriteHere => 'Scrivi qui';

  @override
  String get goalsLoadFailed => 'I tuoi obiettivi non sono stati caricati.';

  @override
  String get goalStaysOnDevices => 'Resta sui tuoi dispositivi';

  @override
  String goalTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get goalTodayBriefingTitle => 'Oggi';

  @override
  String get goalTodayRecorded => 'Registrato oggi';

  @override
  String get goalTodaySessionAnswerDone => 'Fatto';

  @override
  String get goalTodaySessionAnswerSkipped => 'Saltato oggi';

  @override
  String get goalTodaySessionBackDay => 'Torna alla tua giornata';

  @override
  String get goalTodaySessionBackGoals => 'Torna ai tuoi obiettivi';

  @override
  String goalTodaySessionCaption(int number, int total) {
    return 'Oggi. Obiettivo $number di $total';
  }

  @override
  String get goalTodaySessionCaptionEnd => 'Oggi. Finito';

  @override
  String get goalTodaySessionEnd => 'Questo è oggi.';

  @override
  String goalTodaySessionEndTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività aspettano nella tua giornata.',
      one: 'Un\'attività aspetta nella tua giornata.',
    );
    return '$_temp0';
  }

  @override
  String get goalTodaySessionLater => 'Più tardi oggi';

  @override
  String get goalTodaySessionOpen => 'Ripassa gli obiettivi';

  @override
  String get goalTodaySessionQuestion => 'È fatto, o lo farai più tardi oggi?';

  @override
  String get goalTodaySessionSavedTitle => 'Salvato';

  @override
  String get goalTodaySessionSkipToday => 'Salta oggi';

  @override
  String get goalTryAgain => 'Riprova';

  @override
  String get goalUnitHours => 'h';

  @override
  String get goalUnitMinutes => 'min';

  @override
  String get goalUnsupportedCriterionBody =>
      'Questo obiettivo misura qualcosa che questa versione di Lotti non sa ancora leggere, quindi qui i suoi progressi non si aggiornano e su questo dispositivo non puoi modificarlo. I tuoi altri dispositivi lo tengono aggiornato.';

  @override
  String get goalUnsupportedCriterionTitle =>
      'Aggiorna l\'app per vedere l\'obiettivo completo';

  @override
  String goalWatchingMetric(String windowLabel) {
    return 'Aggiornamenti dalla fonte collegata · $windowLabel';
  }

  @override
  String get goalWindowCalendarMonth => 'mese di calendario';

  @override
  String get goalWindowCalendarWeek => 'settimana di calendario';

  @override
  String goalWindowRollingDays(int count) {
    return '$count giorni mobili';
  }

  @override
  String get goalWindowSingleDay => 'un singolo giorno';

  @override
  String get goMenuTitle => 'Vai';

  @override
  String get habitActiveFromLabel => 'Data di inizio';

  @override
  String get habitActiveSwitchDescription => 'Mostrato sulla pagina Habits';

  @override
  String get habitArchivedLabel => 'Archiviata';

  @override
  String habitAutoCompletedBody(String signal) {
    return 'Spuntato automaticamente da $signal.';
  }

  @override
  String habitAutoCompletedCaption(String signal, String time) {
    return 'Spuntato da $signal alle $time';
  }

  @override
  String habitAutoCompletedGroupTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abitudini spuntate automaticamente',
      one: '1 abitudine spuntata automaticamente',
    );
    return '$_temp0';
  }

  @override
  String habitAutoCompletedLateBody(String signal, String day) {
    return '$signal importato in ritardo; conteggiato per $day.';
  }

  @override
  String habitAutoCompletedTitle(String habit) {
    return '✓ $habit fatto';
  }

  @override
  String get habitAutoPillLabel => 'auto';

  @override
  String get habitCategoryHint => 'Seleziona una categoria';

  @override
  String get habitCategoryLabel => 'Categoria';

  @override
  String get habitCloseCompletionLabel =>
      'Chiudi il completamento dell\'abitudine';

  @override
  String habitCompleteSemanticLabel(String habit) {
    return 'Registra $habit';
  }

  @override
  String get habitCompletionStatusCompleted => 'Completo';

  @override
  String get habitCompletionStatusFailed => 'Non riuscita';

  @override
  String get habitCompletionStatusOpen => 'Aprire';

  @override
  String get habitCompletionStatusSkipped => 'Saltato';

  @override
  String get habitDeleteConfirm => 'Sì, elimina questa abitudine';

  @override
  String get habitDeleteQuestion => 'Vuoi eliminare questa abitudine?';

  @override
  String get habitEditorAddSignal => 'Aggiungi un segnale';

  @override
  String get habitEditorBack => 'Indietro';

  @override
  String get habitEditorCompositeAll => 'Tutti i segnali';

  @override
  String get habitEditorCompositeAny => 'Un segnale qualsiasi';

  @override
  String habitEditorCompositeAtLeast(int count, int total) {
    return 'Almeno $count su $total';
  }

  @override
  String get habitEditorCompositeChange => 'Cambia';

  @override
  String get habitEditorCompositeTitle => 'Quando l’abitudine conta come fatta';

  @override
  String get habitEditorContinue => 'Continua';

  @override
  String get habitEditorCreateAction => 'Crea abitudine';

  @override
  String get habitEditorCreatedToast => 'Abitudine creata';

  @override
  String get habitEditorCreateTitle => 'Nuova abitudine';

  @override
  String get habitEditorEditTitle => 'Modifica abitudine';

  @override
  String get habitEditorExampleBloodPressure => 'misurare la pressione';

  @override
  String get habitEditorExampleMedication => 'prendere i farmaci';

  @override
  String get habitEditorExamplesHint =>
      'Tocca un esempio per partire da lì: il segnale corrispondente viene selezionato automaticamente.';

  @override
  String get habitEditorExampleSteps => '6.000 passi';

  @override
  String get habitEditorExampleStrength => 'allenamento di forza funzionale';

  @override
  String get habitEditorManualRowCaption =>
      'la registri dalla pagina Abitudini';

  @override
  String get habitEditorManualRowTitle => 'La spunto io';

  @override
  String get habitEditorNameHeading => 'Cosa vuoi continuare a fare?';

  @override
  String get habitEditorNameSubtitle =>
      'Chiamala come vuoi: così apparirà nella pagina Abitudini.';

  @override
  String get habitEditorNotifyCaption =>
      'Una notifica al giorno quando i segnali la completano';

  @override
  String get habitEditorNotifyTitle => 'Notifica al completamento automatico';

  @override
  String get habitEditorPickerEmpty => 'Nessun risultato';

  @override
  String get habitEditorPickerHealth => 'Dati sulla salute';

  @override
  String get habitEditorPickerMeasurables => 'Misurabili';

  @override
  String get habitEditorPickerSearchHint =>
      'Cerca misurabili, dati sulla salute, allenamenti';

  @override
  String get habitEditorPickerTitle => 'Aggiungi un segnale';

  @override
  String get habitEditorPickerWorkouts => 'Allenamenti';

  @override
  String get habitEditorRuleAnyEntry => 'Qualsiasi voce';

  @override
  String get habitEditorRuleAnyReading => 'Qualsiasi lettura';

  @override
  String get habitEditorRuleAnyWorkout => 'Qualsiasi allenamento';

  @override
  String get habitEditorRuleAtLeast => 'almeno';

  @override
  String get habitEditorRuleAtMost => 'al massimo';

  @override
  String get habitEditorRuleDailyAtLeast => 'Al giorno ≥';

  @override
  String get habitEditorRuleDailyAtMost => 'Al giorno ≤';

  @override
  String get habitEditorRuleDistance => 'Distanza';

  @override
  String get habitEditorRuleDuration => 'Durata';

  @override
  String get habitEditorRuleEnergy => 'Energia';

  @override
  String get habitEditorRuleTotalAtLeast => 'Almeno';

  @override
  String get habitEditorRuleTotalAtMost => 'Al massimo';

  @override
  String get habitEditorSectionSettings => 'Impostazioni';

  @override
  String get habitEditorSignalsHeading => 'Come capiamo che è fatta?';

  @override
  String get habitEditorSignalsSubtitle =>
      'I dati registrati possono spuntare questa abitudine per te.';

  @override
  String habitEditorStepProgress(int step, int total) {
    return 'Passo $step di $total';
  }

  @override
  String get habitEditorThresholdRequired =>
      'Inserisci un valore per questa regola';

  @override
  String get habitEditorValueBasisEither => 'Uno dei due';

  @override
  String get habitEditorValueBasisLabel => 'Confronta la soglia con';

  @override
  String get habitEditorValueBasisSevenDayAverage => 'Media di 7 giorni';

  @override
  String get habitEditorValueBasisToday => 'Oggi';

  @override
  String get habitHealthBloodPressureDiastolic => 'Pressione diastolica';

  @override
  String get habitHealthBloodPressureSystolic => 'Pressione sistolica';

  @override
  String get habitHealthBodyFat => 'Massa grassa';

  @override
  String get habitHealthBodyMassIndex => 'Indice di massa corporea';

  @override
  String get habitHealthDistance => 'Distanza';

  @override
  String get habitHealthFlightsClimbed => 'Piani saliti';

  @override
  String get habitHealthHeartRateVariability =>
      'Variabilità della frequenza cardiaca';

  @override
  String get habitHealthRestingHeartRate => 'Frequenza cardiaca a riposo';

  @override
  String get habitHealthSleepAsleep => 'Sonno';

  @override
  String get habitHealthSleepAwake => 'Sveglio a letto';

  @override
  String get habitHealthSleepDeep => 'Sonno profondo';

  @override
  String get habitHealthSleepInBed => 'Tempo a letto';

  @override
  String get habitHealthSleepLight => 'Sonno leggero';

  @override
  String get habitHealthSleepRem => 'Sonno REM';

  @override
  String get habitHealthSteps => 'Passi';

  @override
  String get habitHealthWalkingHeartRate => 'Frequenza cardiaca camminando';

  @override
  String get habitHealthWeight => 'Peso';

  @override
  String habitHeatmapDaySemantic(String date, int done, int total) {
    return '$date, $done di $total fatto';
  }

  @override
  String get habitLogOtherDayHint => 'Tenere per registrare un altro giorno';

  @override
  String get habitMedicineDescription =>
      'Registrato come preso o saltato, senza serie. Le notifiche non lo nominano mai.';

  @override
  String get habitMedicineLabel => 'È un farmaco';

  @override
  String habitMedicineLateBody(String day) {
    return 'Conteggiato per $day. Apri Lotti per vedere di cosa si tratta.';
  }

  @override
  String get habitMedicineOpenToday => 'Non registrato oggi';

  @override
  String get habitMedicineReminderBody =>
      'Apri Lotti per vedere di cosa si tratta.';

  @override
  String get habitMedicineReminderTitle => 'Un promemoria da parte tua';

  @override
  String get habitMedicineSkipped => 'Saltato';

  @override
  String get habitMedicineSkippedToday => 'Saltato oggi';

  @override
  String get habitMedicineSource => 'Farmaco';

  @override
  String get habitMedicineTaken => 'Preso';

  @override
  String get habitMedicineTakenToday => 'Preso oggi';

  @override
  String get habitNotRecordedLabel => 'Non registrato';

  @override
  String get habitPriorityLabel => 'Priorità';

  @override
  String habitReflectInGoal(String goal) {
    return 'Rifletti su questo giorno per l\'obiettivo $goal';
  }

  @override
  String get habitsAboveGoal => 'Sulla pista';

  @override
  String habitsActiveHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abitudini attive',
      one: '1 abitudine attiva',
    );
    return '$_temp0';
  }

  @override
  String get habitsAllDoneToday => 'Tutto fatto oggi';

  @override
  String get habitsChartUseDynamicBaseline => 'Usa la linea di base dinamica';

  @override
  String get habitsChartUseZeroBaseline => 'Usa la linea di base zero';

  @override
  String get habitsCompletedHeader => 'Completate';

  @override
  String get habitsCompletionRateTitle => 'Tasso di compensazione';

  @override
  String get habitsConsistencyTitle => 'Consistenza';

  @override
  String habitsDayFailedPercent(int percent) {
    return '$percent% registrato fallisce';
  }

  @override
  String habitsDaySkippedPercent(int percent) {
    return '$percent% saltato';
  }

  @override
  String habitsDaySuccessfulPercent(int percent) {
    return '$percent% di successo';
  }

  @override
  String get habitsDoneTodayLabel => 'Abitudini completate oggi';

  @override
  String get habitSectionOptionsTitle => 'Opzioni';

  @override
  String get habitsFilterAll => 'Tutte';

  @override
  String get habitsFilterCompleted => 'Fatto';

  @override
  String get habitsFilterOpenNow => 'Da fare';

  @override
  String get habitsFilterPendingLater => 'Più tardi';

  @override
  String get habitsGoalLineLabel => 'Obiettivo';

  @override
  String get habitsHeatmapEmpty =>
      'Aggiungi un\'abitudine per iniziare a costruire la tua consistenza';

  @override
  String get habitsHeatmapLess => 'Meno';

  @override
  String get habitsHeatmapMore => 'Altro';

  @override
  String get habitSheetAutoCompletedBanner =>
      'Completato automaticamente: i dati sono registrati. Aggiungi un commento o salva e basta.';

  @override
  String get habitShowAlertAtLabel => 'Mostra avviso alle';

  @override
  String get habitShowFromLabel => 'Mostra da';

  @override
  String get habitSignalAnyEntry => 'qualsiasi voce';

  @override
  String get habitSignalAnyReading => 'qualsiasi lettura';

  @override
  String get habitSignalAnyWorkout => 'qualsiasi allenamento';

  @override
  String get habitSignalHabitDone => 'abitudine fatta';

  @override
  String get habitSignalRecordOther => 'Altro';

  @override
  String habitSignalSevenDayAverage(String value) {
    return 'Media di 7 giorni: $value';
  }

  @override
  String habitSignalStatusDone(String target) {
    return '$target · fatto';
  }

  @override
  String habitSignalStatusNotYet(String target) {
    return '$target · non ancora';
  }

  @override
  String habitSignalStatusSoFar(String target, String value) {
    return '$target · $value finora';
  }

  @override
  String habitSignalToday(String value) {
    return 'oggi: $value';
  }

  @override
  String get habitSignalTodayLogged => 'oggi: registrato';

  @override
  String get habitSignalTodayNone => 'oggi: —';

  @override
  String habitsLaggardHint(String habit, int kept, int active) {
    return '$habit — tenuto $kept di $active';
  }

  @override
  String get habitsOpenHeader => 'Da fare ora';

  @override
  String get habitsPendingLaterHeader => 'Più tardi oggi';

  @override
  String habitsPointsToGoal(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pts a gol',
      one: '1 pt a gol',
    );
    return '$_temp0';
  }

  @override
  String get habitsRecordButton => 'Registra';

  @override
  String get habitsRollingAverageLabel => 'Ø 7 giorni';

  @override
  String get habitsStartStreakToday => 'Inizia una striscia oggi';

  @override
  String habitsStreakLongCount(int count) {
    return '$count su una striscia di 7 giorni';
  }

  @override
  String habitsStreakShortCount(int count) {
    return '$count su una striscia di 3 giorni';
  }

  @override
  String get habitsTapForBreakdown => 'Toccare un giorno per il guasto';

  @override
  String habitsToGoCount(int count) {
    return '$count per andare';
  }

  @override
  String habitStreakDaysSemantic(int count) {
    return '$count-day striscia';
  }

  @override
  String get habitsVsPreviousWeek => 'vs settimana precedente';

  @override
  String get habitUnitKilocalories => 'kcal';

  @override
  String get habitUnitKilometres => 'km';

  @override
  String get habitUnitMinutes => 'min';

  @override
  String get helpMenuCommandPalette => 'Comando Palette...';

  @override
  String get helpMenuKeyboardShortcuts => 'Tastiera Scorciatoie...';

  @override
  String get helpMenuTitle => 'Aiuto';

  @override
  String get historyCustomRangeEndTitle => 'Data di fine';

  @override
  String historyCustomRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get historyCustomRangeStartTitle => 'Data di inizio';

  @override
  String get historyDeleteConfirmAction => 'Rimuovi';

  @override
  String get historyDeleteConfirmMessage =>
      'Questa visita viene rimossa per sempre. L\'elemento in sé resta com\'è.';

  @override
  String get historyDeleteConfirmTitle => 'Rimuovere dalla cronologia?';

  @override
  String get historyDeleteTooltip => 'Rimuovi dalla cronologia';

  @override
  String get historyEmptyHint =>
      'Le attività, le voci e i progetti che apri compaiono qui.';

  @override
  String get historyEmptyTitle => 'Ancora niente qui';

  @override
  String get historyEntityGone => 'Non più disponibile';

  @override
  String get historyLoadError => 'Impossibile caricare la tua cronologia.';

  @override
  String get historyNoMatchesHint =>
      'Prova un\'altra ricerca o un periodo più ampio.';

  @override
  String get historyNoMatchesTitle => 'Nessun risultato';

  @override
  String get historyRangeAllTime => 'Tutto';

  @override
  String get historyRangeCustom => 'Personalizzato';

  @override
  String get historyRangeLast30Days => '30 giorni';

  @override
  String get historyRangeLast7Days => '7 giorni';

  @override
  String get historyRangeLast90Days => '90 giorni';

  @override
  String get historySearchHint => 'Cerca nella cronologia';

  @override
  String historyTimestampToday(String time) {
    return 'Oggi, $time';
  }

  @override
  String historyTimestampYesterday(String time) {
    return 'Ieri, $time';
  }

  @override
  String get historyTitle => 'Cronologia';

  @override
  String get historyUntitled => 'Senza titolo';

  @override
  String get homeWidgetHabits => 'Abitudini di oggi';

  @override
  String homeWidgetMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count altre',
      one: '+$count altra',
    );
    return '$_temp0';
  }

  @override
  String get homeWidgetNoHabits => 'Nessuna abitudine oggi';

  @override
  String get homeWidgetNote => 'Nota';

  @override
  String get homeWidgetNothingDue => 'Niente in scadenza';

  @override
  String get homeWidgetOff => 'Attiva i widget in Lotti';

  @override
  String get homeWidgetOverdue => 'In ritardo';

  @override
  String get homeWidgetPhoto => 'Foto';

  @override
  String get homeWidgetStale => 'Apri Lotti per aggiornare';

  @override
  String get homeWidgetTask => 'Attività';

  @override
  String get homeWidgetTasksDue => 'Attività in scadenza';

  @override
  String get homeWidgetToday => 'Oggi';

  @override
  String get homeWidgetVoice => 'Voce';

  @override
  String get imageGenerationError => 'Non è riuscito a generare immagine';

  @override
  String get imageGenerationGenerating => 'Generando l\'immagine...';

  @override
  String get imageGenerationProviderRejectedTitle =>
      'Il fornitore di immagini ha respinto questa richiesta';

  @override
  String imageGenerationWithReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Utilizzo di $count immagini di riferimento',
      one: 'Utilizzo di 1 immagine di riferimento',
      zero: 'Nessuna immagine di riferimento',
    );
    return '$_temp0';
  }

  @override
  String get imagePromptGenerationCardTitle => 'Prompt di immagine di AI';

  @override
  String get imagePromptGenerationCopiedSnackbar =>
      'Prompt dell\'immagine copiato negli appunti';

  @override
  String get imagePromptGenerationCopyButton => 'Copia Prompt';

  @override
  String get imagePromptGenerationCopyTooltip =>
      'Copia il prompt dell\'immagine negli appunti';

  @override
  String get imagePromptGenerationExpandTooltip => 'Mostra il prompt completo';

  @override
  String get imagePromptGenerationFullPromptLabel =>
      'Prompt immagine completa:';

  @override
  String get images => 'Immagini';

  @override
  String get imageViewerDownloadFailed => 'Non poteva salvare l\'immagine';

  @override
  String get imageViewerDownloadingTooltip => 'Salvataggio dell\'immagine';

  @override
  String get imageViewerDownloadPermissionDenied =>
      'Accesso foto negato — abilitarlo in Impostazioni';

  @override
  String imageViewerDownloadSaved(String fileName) {
    return 'Salvataggio $fileName';
  }

  @override
  String get imageViewerDownloadSavedToGallery => 'Salvataggio a foto';

  @override
  String get imageViewerDownloadTooltip => 'Scarica l\'immagine';

  @override
  String get imageViewerNextTooltip => 'Immagine successiva';

  @override
  String get imageViewerPreviousTooltip => 'Immagine precedente';

  @override
  String get inactiveLabel => 'Inattivo';

  @override
  String get inactiveSwitchDescription =>
      'Può essere scelto per le nuove voci quando in su';

  @override
  String get inferenceProfileAudioPostProcessing => 'Post-elaborazione audio';

  @override
  String get inferenceProfileAudioPostProcessingUsesThinking =>
      'Se non impostato, usa il modello predefinito';

  @override
  String get inferenceProfileChat => 'Modello di chat';

  @override
  String get inferenceProfileChatUsesThinking =>
      'Se non impostato, usa il modello predefinito';

  @override
  String get inferenceProfileChooseModelTitle => 'Scegli un modello';

  @override
  String get inferenceProfileChooseTitle => 'Scegli un profilo di inferenza';

  @override
  String get inferenceProfileCreateTitle => 'Crea il profilo';

  @override
  String get inferenceProfileDefaultModelHelper =>
      'Gli agenti girano su questo modello. Chat e post-elaborazione audio lo usano se restano vuoti.';

  @override
  String get inferenceProfileDescriptionLabel => 'Descrizione';

  @override
  String get inferenceProfileDesktopOnly => 'Solo Desktop';

  @override
  String get inferenceProfileDesktopOnlyDescription =>
      'Disponibile solo su piattaforme desktop (ad esempio per modelli locali)';

  @override
  String inferenceProfileDetailLoadError(String error) {
    return 'Non poteva caricare il profilo: $error';
  }

  @override
  String get inferenceProfileDetailNotFound => 'Profilo non trovato';

  @override
  String get inferenceProfileEditTitle => 'Modifica profilo';

  @override
  String get inferenceProfileImageGeneration => 'Generazione di immagini';

  @override
  String get inferenceProfileImageRecognition =>
      'Riconoscimento delle immagini';

  @override
  String get inferenceProfileModelUnavailable =>
      'Modello non disponibile — il suo fornitore può essere stato rimosso';

  @override
  String get inferenceProfileNameLabel => 'Nome del profilo';

  @override
  String get inferenceProfileNameRequired => 'È richiesto un nome del profilo';

  @override
  String get inferenceProfilePinnedHostHelper =>
      'Quando impostato, solo questo dispositivo esegue automaticamente l\'inferenza per le voci audio sincronizzate che utilizzano questo profilo.';

  @override
  String get inferenceProfilePinnedHostLabel => 'Dispositivo fissato';

  @override
  String get inferenceProfilePinnedHostNoEligibleNodes =>
      'Nessun dispositivo conosciuto pubblicizza i fornitori che questo profilo utilizza. Aprire le impostazioni del nodo Sync sul dispositivo di destinazione.';

  @override
  String get inferenceProfilePinnedHostNoneHelper =>
      'Le voci audio sincronizzate non sono auto-trascritte quando nessun dispositivo è pinned.';

  @override
  String get inferenceProfilePinnedHostNoneLabel =>
      'Non fissato (nessun avvio automatico)';

  @override
  String get inferenceProfilePinnedHostThisDeviceSuffix =>
      '(questo dispositivo)';

  @override
  String get inferenceProfileReadAloud => 'Lettura ad alta voce';

  @override
  String get inferenceProfileReadAloudHint =>
      'Se non impostato, usa la voce sul dispositivo';

  @override
  String get inferenceProfileSelectModel => 'Scegli un modello...';

  @override
  String get inferenceProfileSelectProfile => 'Scegli un profilo...';

  @override
  String get inferenceProfilesEmpty => 'Nessun profilo di inferenza ancora';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Analisi dell\'immagine';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Analisi dell\'immagine (contesto dell\'attività)';

  @override
  String inferenceProfileSkillModelRequired(String slotName) {
    return 'Richiede modello $slotName da impostare';
  }

  @override
  String get inferenceProfileSkillsSection => 'Abilità automatizzate';

  @override
  String get inferenceProfileSkillSummarizeRecording =>
      'Riepilogo della registrazione';

  @override
  String get inferenceProfileSkillTranscribe => 'Trascrizione audio';

  @override
  String get inferenceProfileSkillTranscribeTaskContext =>
      'Trascrizione (contesto dell\'attività)';

  @override
  String inferenceProfileSkillUsesModel(String slotName) {
    return 'Usa lo spazio $slotName';
  }

  @override
  String get inferenceProfilesTitle => 'Profili di inferenza';

  @override
  String get inferenceProfileThinkBeforeAnswering =>
      'Pensa prima di rispondere';

  @override
  String get inferenceProfileThinkBeforeAnsweringDescription =>
      'Il modello ragiona prima sul problema: risposte più approfondite, ma più lente e con più token.';

  @override
  String get inferenceProfileThinking => 'Modello predefinito';

  @override
  String get inferenceProfileThinkingHighEnd => 'Modello di fascia alta';

  @override
  String get inferenceProfileThinkingLevel => 'Livello di ragionamento';

  @override
  String get inferenceProfileThinkingRequired => 'Serve un modello predefinito';

  @override
  String get inferenceProfileTranscription => 'Trascrizione';

  @override
  String get inferenceProfileUnavailable =>
      'Profilo di inferenza non disponibile';

  @override
  String get inputDataTypeAudioFilesDescription =>
      'Utilizzare i file audio come input';

  @override
  String get inputDataTypeAudioFilesName => 'File audio';

  @override
  String get inputDataTypeImagesDescription =>
      'Utilizzare le immagini come input';

  @override
  String get inputDataTypeImagesName => 'Immagini';

  @override
  String get inputDataTypeTaskDescription =>
      'Utilizzare l\'attività corrente come input';

  @override
  String get inputDataTypeTaskName => 'Compiti';

  @override
  String get inputDataTypeTasksListDescription =>
      'Utilizzare un elenco di attività come input';

  @override
  String get inputDataTypeTasksListName => 'Elenco delle attività';

  @override
  String get insightsChartCompareCaption =>
      'Questo periodo rispetto al precedente';

  @override
  String get insightsChartCompareCaptionPartial =>
      'Questo periodo finora vs il precedente';

  @override
  String get insightsChartCompareHint =>
      'Confronto mostrato nella tabella sottostante';

  @override
  String get insightsChartCumulativeCaption => 'Esecuzione totale sulla gamma';

  @override
  String get insightsChartCumulativeShort =>
      'Non abbastanza giorni ancora per un totale in esecuzione';

  @override
  String get insightsChartDailyCaption => 'Tempo al giorno';

  @override
  String get insightsChartHourlyCaption => 'Tempo all\'ora';

  @override
  String get insightsChartPerDay => 'Per giorno';

  @override
  String get insightsChartPerHour => 'Per ora';

  @override
  String get insightsChartPerWeek => 'Per settimana';

  @override
  String get insightsChartRunningTotal => 'Totale in esecuzione';

  @override
  String get insightsChartTitle => 'Tempo per categoria';

  @override
  String get insightsChartWeeklyCaption => 'Tempo a settimana';

  @override
  String get insightsChooseFocusCategories =>
      'Scegli le categorie di messa a fuoco';

  @override
  String get insightsCompare => 'Confronta';

  @override
  String get insightsCompareFullPeriod => 'periodo completo';

  @override
  String get insightsComparePrevious => 'Precedente';

  @override
  String get insightsCompareSameDays => 'stessi giorni';

  @override
  String get insightsCompareTooltip => 'Confronta con il periodo precedente';

  @override
  String get insightsCompareVs => 'vs.';

  @override
  String get insightsDeletedCategory => 'Categoria cancellata';

  @override
  String get insightsDeltaNew => 'nuovo nuovo';

  @override
  String get insightsEmptyBody =>
      'Il tempo che si tiene traccia di voci e compiti si presenterà qui.';

  @override
  String get insightsEmptyChart => 'Nessun dato in questo intervallo';

  @override
  String get insightsEmptyPreviousPeriod => 'Mostra il periodo precedente';

  @override
  String get insightsEmptyShowYear => 'Vedi quest\'anno';

  @override
  String get insightsEmptyTitle => 'Nessun tempo tracciato in questa gamma';

  @override
  String get insightsFocusCategoriesEmpty => 'Ancora nessuna categoria attiva.';

  @override
  String get insightsFocusCategoriesTitle => 'Categorie di messa a fuoco';

  @override
  String get insightsKpiFocus => 'CONCENTRAZIONE';

  @override
  String get insightsKpiFocusHelp => 'Categorie che stai guardando';

  @override
  String get insightsKpiOther => 'ALTRE';

  @override
  String get insightsKpiOtherHelp => 'Tutto il resto';

  @override
  String insightsKpiTopCategory(String category, String share) {
    return 'La maggior parte su $category · $share';
  }

  @override
  String get insightsKpiTotal => 'TOTALE';

  @override
  String get insightsLoadError => 'Non è possibile caricare i dati del tempo';

  @override
  String get insightsOtherCategories => 'Altri';

  @override
  String get insightsPartialWeek => 'settimana parziale';

  @override
  String get insightsPeriodDay => 'Giorno';

  @override
  String get insightsPeriodJump => 'Vai a una data';

  @override
  String get insightsPeriodMonth => 'Mese';

  @override
  String get insightsPeriodNext => 'Periodo successivo';

  @override
  String get insightsPeriodPrevious => 'Periodo precedente';

  @override
  String get insightsPeriodQuarter => 'Quarto trimestre';

  @override
  String get insightsPeriodToDateSuffix => 'fino ad ora';

  @override
  String get insightsPeriodWeek => 'Rassegna';

  @override
  String get insightsPeriodYear => 'Anno';

  @override
  String get insightsRangeMonthToDate => 'Questo mese finora';

  @override
  String get insightsRangeMtd => 'Questo mese';

  @override
  String get insightsRangeYearToDate => 'Quest\'anno finora';

  @override
  String get insightsRangeYtd => 'Quest\'anno';

  @override
  String get insightsRefreshError =>
      'Non è stato possibile aggiornare — mostrando gli ultimi dati caricati';

  @override
  String get insightsTableAvgPerDay => 'MEDIA/GIORNO';

  @override
  String get insightsTableCategory => 'CATEGORIA';

  @override
  String get insightsTableCompareNote =>
      'Il cambiamento è contro il periodo precedente';

  @override
  String get insightsTableCurrent => 'ATTUALE';

  @override
  String get insightsTableDelta => 'Cambiamento';

  @override
  String get insightsTablePrevious => 'PRECEDENTE';

  @override
  String get insightsTableShare => 'QUOTA';

  @override
  String get insightsTableTotal => 'TOTALE';

  @override
  String get insightsTimeAnalysisTitle => 'Analisi del tempo';

  @override
  String get insightsUncategorized => 'Non categorizzato';

  @override
  String get journalCopyImageLabel => 'Copia immagine';

  @override
  String get journalDateFromLabel => 'Data da:';

  @override
  String get journalDateInvalid => 'Gamma di data non valida';

  @override
  String get journalDateLabel => 'Data';

  @override
  String get journalDateNowButton => 'Ora';

  @override
  String get journalDateSaveButton => 'Salva';

  @override
  String get journalDateTimeRangeTitle => 'Data e ora';

  @override
  String get journalDateToLabel => 'Data a:';

  @override
  String get journalDeleteConfirm => 'Sì, elimina questa voce';

  @override
  String get journalDeleteFailed => 'Impossibile eliminare la voce — riprova';

  @override
  String get journalDeleteHint => 'Eliminare la voce';

  @override
  String get journalDeleteQuestion => 'Vuoi eliminare questa voce del diario?';

  @override
  String get journalDurationLabel => 'Durata';

  @override
  String get journalEndDateLabel => 'Data di fine';

  @override
  String get journalEndsAnotherDayHint => 'Scegli una data di fine separata';

  @override
  String get journalEndsAnotherDayLabel => 'Finisce in un altro giorno';

  @override
  String get journalEndTimeLabel => 'Ora di fine';

  @override
  String get journalEntryExpandLabel => 'Espandi voce';

  @override
  String get journalFilterEntryTypesTitle => 'Tipi di voce';

  @override
  String get journalFilterFlagged => 'Contrassegnate';

  @override
  String get journalFilterPrivate => 'Privato';

  @override
  String get journalFilterShowTitle => 'Mostra';

  @override
  String get journalFilterStarred => 'Con stella';

  @override
  String get journalFilterTitle => 'Filtra diario';

  @override
  String get journalHideLinkHint => 'Nascondi il link';

  @override
  String get journalHideMapHint => 'Nascondi la mappa';

  @override
  String get journalLinkedEntriesActivityFilterAudio => 'Audio';

  @override
  String get journalLinkedEntriesActivityFilterCode => 'Codice';

  @override
  String get journalLinkedEntriesActivityFilterImages => 'Immagini';

  @override
  String get journalLinkedEntriesActivityFilterTimer => 'Cronometro';

  @override
  String get journalLinkedEntriesActivityFilterVideos => 'Video';

  @override
  String get journalLinkedEntriesFilterModalTitle => 'Filtra e ordina';

  @override
  String get journalLinkedEntriesShowFlaggedOnly =>
      'Mostra solo le voci contrassegnate';

  @override
  String get journalLinkedEntriesShowHidden => 'Mostra le voci nascoste';

  @override
  String get journalLinkedEntriesSortLabel => 'Ordina per';

  @override
  String get journalLinkedEntriesSortNewestFirst => 'Prima i più recenti';

  @override
  String get journalLinkedEntriesSortOldestFirst => 'Prima i meno recenti';

  @override
  String get journalLinkedFromLabel => 'Collegato da:';

  @override
  String get journalLinkFromHint => 'Link da';

  @override
  String get journalLinkToHint => 'Link a';

  @override
  String journalOvernightNextDay(String date) {
    return 'Fine $date (giorno successivo)';
  }

  @override
  String get journalPrivateTooltip => 'privato solo';

  @override
  String get journalSearchHint => 'Diario di ricerca...';

  @override
  String get journalSetEndDateTimeNowSemantic =>
      'Impostare la data e l\'ora di fine';

  @override
  String get journalSetStartDateTimeNowSemantic =>
      'Impostare la data di inizio e l\'ora per ora';

  @override
  String get journalShareHint => 'Condividi';

  @override
  String get journalShowLinkHint => 'Mostra il link';

  @override
  String get journalShowMapHint => 'Visualizza mappa';

  @override
  String get journalStartDateLabel => 'Data di inizio';

  @override
  String get journalStartTimeLabel => 'Ora di inizio';

  @override
  String get journalTodayButton => 'Oggi';

  @override
  String get journalToggleFlaggedTitle => 'Bandiera';

  @override
  String get journalTogglePrivateTitle => 'Privato';

  @override
  String get journalToggleStarredTitle => 'Preferito';

  @override
  String get journalUnlinkConfirm => 'Sì, scollega la voce';

  @override
  String get journalUnlinkHint => 'Un link';

  @override
  String get journalUnlinkQuestion =>
      'Sei sicuro di voler sbloccare questa voce?';

  @override
  String get keyboardCommandActivate => 'Attivare l\'elemento concentrato';

  @override
  String get keyboardCommandCategoryCreation => 'Creazione';

  @override
  String get keyboardCommandCategoryEditing => 'Modifica';

  @override
  String get keyboardCommandCategoryGeneral => 'Generale';

  @override
  String get keyboardCommandCategoryListsAndControls => 'Liste e controlli';

  @override
  String get keyboardCommandCategoryNavigation => 'Navigazione';

  @override
  String get keyboardCommandCategoryView => 'Vista';

  @override
  String get keyboardCommandCreateInContext => 'Creare in vista corrente';

  @override
  String get keyboardCommandFocusSearch => 'Ricerca focalizzata';

  @override
  String get keyboardCommandMoveDown =>
      'Spostare l\'oggetto focalizzato verso il basso';

  @override
  String get keyboardCommandMoveUp => 'Spostare l\'oggetto concentrato';

  @override
  String keyboardCommandNavigate(String destination) {
    return 'Vai a $destination';
  }

  @override
  String get keyboardCommandNextRegion => 'Concentra il riquadro successivo';

  @override
  String get keyboardCommandOpenPalette => 'Aprire la tavolozza dei comandi';

  @override
  String get keyboardCommandPageDown => 'Spostare una pagina';

  @override
  String get keyboardCommandPageUp => 'Spostare una pagina';

  @override
  String get keyboardCommandPreviousRegion =>
      'Concentra il pannello precedente';

  @override
  String get keyboardCommandRefresh => 'Refresh vista corrente';

  @override
  String get keyboardCommandRename => 'Rinominare l\'oggetto concentrato';

  @override
  String get keyboardCommandSelectFirst => 'Selezionare il primo elemento';

  @override
  String get keyboardCommandSelectLast => 'Seleziona l\'ultima voce';

  @override
  String get keyboardCommandSelectNext => 'Selezionare l\'elemento successivo';

  @override
  String get keyboardCommandSelectPrevious =>
      'Seleziona l\'elemento precedente';

  @override
  String get keyboardCommandToggle => 'Toggle oggetto focalizzato';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyArrowDown => 'Freccia giù';

  @override
  String get keyboardKeyArrowLeft => 'Freccia sinistra';

  @override
  String get keyboardKeyArrowRight => 'Freccia destra';

  @override
  String get keyboardKeyArrowUp => 'Freccia su';

  @override
  String get keyboardKeyControl => 'Ctrl';

  @override
  String get keyboardKeyDelete => 'Cancella';

  @override
  String get keyboardKeyEnd => 'Fine';

  @override
  String get keyboardKeyEnter => 'Invio';

  @override
  String get keyboardKeyEscape => 'Esc';

  @override
  String get keyboardKeyHome => 'Inizio';

  @override
  String get keyboardKeyMinus => 'Meno';

  @override
  String get keyboardKeyOr => 'o';

  @override
  String get keyboardKeyPageDown => 'Pagina giù';

  @override
  String get keyboardKeyPageUp => 'Pagina su';

  @override
  String get keyboardKeyPlus => 'Più';

  @override
  String get keyboardKeyShift => 'Maiusc';

  @override
  String get keyboardKeySpace => 'Spazio';

  @override
  String get keyboardResizeDividerLabel => 'Ridimensionare i pannelli';

  @override
  String keyboardResizeDividerValue(int value, int min, int max) {
    return 'Ridimensionare i pannelli, $value pixel. Intervallo da $min a $max pixel.';
  }

  @override
  String get keyboardShortcutsNoResults =>
      'Nessuna scorciatoia corrisponde alla tua ricerca';

  @override
  String get keyboardShortcutsSearchHint => 'Cerca scorciatoie...';

  @override
  String get keyboardShortcutsSubtitle =>
      'Ogni comando desktop e la sua combinazione di tastiera corrente.';

  @override
  String get keyboardShortcutsTitle => 'Tasti di scelta rapida';

  @override
  String knowledgeGraphAgeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni fa',
      one: '1 giorno fa',
    );
    return '$_temp0';
  }

  @override
  String knowledgeGraphAgeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi fa',
      one: '1 mese fa',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeToday => 'oggi';

  @override
  String knowledgeGraphAgeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settimane fa',
      one: '1 settimana fa',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeYesterday => 'ieri';

  @override
  String get knowledgeGraphBack => 'Indietro';

  @override
  String get knowledgeGraphCloseDetails => 'Chiudi i dettagli';

  @override
  String get knowledgeGraphDensity => 'Densità';

  @override
  String get knowledgeGraphDensityBalanced => 'Bilanciata';

  @override
  String get knowledgeGraphDensityCalm => 'Calma';

  @override
  String get knowledgeGraphDensityExplore => 'Esplorativa';

  @override
  String get knowledgeGraphEmpty => 'Nessun link per esplorare ancora';

  @override
  String get knowledgeGraphEntryLoadError => 'Non poteva caricare questa voce';

  @override
  String get knowledgeGraphEntryNotFound => 'Entrata non trovata';

  @override
  String get knowledgeGraphError =>
      'Non è stato possibile caricare il grafico della conoscenza';

  @override
  String get knowledgeGraphFilterCategories => 'Categorie';

  @override
  String get knowledgeGraphFilterRecency => 'Periodo';

  @override
  String get knowledgeGraphFilterRelations => 'Relazioni';

  @override
  String get knowledgeGraphFilters => 'Filtri';

  @override
  String get knowledgeGraphFilterTaskStatus => 'Stato dell\'attività';

  @override
  String get knowledgeGraphFilterTypes => 'Tipi';

  @override
  String get knowledgeGraphForward => 'Avanti';

  @override
  String get knowledgeGraphLast30Days => 'Ultimi 30 giorni';

  @override
  String get knowledgeGraphLast7Days => 'Ultimi 7 giorni';

  @override
  String get knowledgeGraphLast90Days => 'Ultimi 90 giorni';

  @override
  String knowledgeGraphLinkedSection(int count) {
    return 'LINEE · $count';
  }

  @override
  String get knowledgeGraphMoreBelow => 'Altro qui sotto';

  @override
  String get knowledgeGraphMoreLinks => 'più collegamenti';

  @override
  String knowledgeGraphNodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nodi',
      one: '1 nodo',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphNodeTypeAiSummary => 'Riepilogo dell\'AI';

  @override
  String get knowledgeGraphNodeTypeAudioNote => 'Nota audio';

  @override
  String get knowledgeGraphNodeTypeChecklist => 'Lista di controllo';

  @override
  String get knowledgeGraphNodeTypeChecklistItem =>
      'Articolo della lista di controllo';

  @override
  String get knowledgeGraphNodeTypeNote => 'Nota';

  @override
  String get knowledgeGraphNodeTypePhoto => 'Fotografie';

  @override
  String get knowledgeGraphNodeTypeProject => 'Progetto';

  @override
  String get knowledgeGraphNodeTypeRating => 'Valutazione';

  @override
  String get knowledgeGraphNodeTypeTask => 'Compiti';

  @override
  String get knowledgeGraphOneHop => '1 passaggio';

  @override
  String get knowledgeGraphOpenDetails => 'Apri i dettagli';

  @override
  String get knowledgeGraphOpenPhoto => 'Mostra la foto a schermo intero';

  @override
  String knowledgeGraphPhotosSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'FOTO · $count',
      one: 'FOTO · 1',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphRecenter => 'Recenti';

  @override
  String get knowledgeGraphRecentToOlder => 'recenti → vecchi';

  @override
  String get knowledgeGraphRelationAiSource => 'Fonte dell\'IA';

  @override
  String get knowledgeGraphRelationAssociation => 'Voce collegata';

  @override
  String get knowledgeGraphRelationChecklist => 'lista di controllo';

  @override
  String get knowledgeGraphRelationInProject => 'in progetto';

  @override
  String get knowledgeGraphRelationLinkedTask => 'attività collegata';

  @override
  String get knowledgeGraphRelationNoteLog => 'nota / log';

  @override
  String get knowledgeGraphRelationRating => 'rating Valutazione';

  @override
  String get knowledgeGraphSummarySection => 'SUMMARIO';

  @override
  String get knowledgeGraphTitle => 'Grafico della conoscenza';

  @override
  String get knowledgeGraphTooltip => 'Esplora i link';

  @override
  String get knowledgeGraphTopologyOverview => 'Panoramica della topologia';

  @override
  String get knowledgeGraphTwoHops => '2 passaggi';

  @override
  String get knowledgeGraphViewConnections => 'Connessioni';

  @override
  String get knowledgeGraphViewGraph => 'Grafo';

  @override
  String knowledgeGraphWalkHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nodi',
      one: '1 nodo',
    );
    return 'Toccare un nodo per camminare · $_temp0';
  }

  @override
  String get linkBlocksCycleErrorMessage =>
      'Si creerebbe un ciclo di blocchi: scegli un\'altra attività.';

  @override
  String linkCreatedMessage(String relation, String title) {
    return '$relation: $title';
  }

  @override
  String get linkCreatedUndo => 'Annulla';

  @override
  String get linkCreateFailedMessage =>
      'Non è stato possibile creare il collegamento. Riprova.';

  @override
  String get linkedTaskImageBadge => 'Da un\'attività collegata';

  @override
  String get linkedTasksAdd => 'Aggiungi attività collegata';

  @override
  String get linkedTasksAddHint =>
      'Dai un nome a una nuova attività o cercane una';

  @override
  String get linkedTasksAddTitle => 'Qual è l’attività?';

  @override
  String linkedTasksAlreadyLinked(String relation) {
    return 'Già collegata · $relation';
  }

  @override
  String get linkedTasksCreated => 'Creata e collegata';

  @override
  String linkedTasksCreateNamed(String title) {
    return 'Crea “$title”';
  }

  @override
  String get linkedTasksEdit => 'Modifica attività collegate';

  @override
  String get linkedTasksLinked => 'Collegata';

  @override
  String get linkedTasksLinkHeading => 'Collega una che hai già';

  @override
  String get linkedTasksMoreRelations => 'Altro…';

  @override
  String get linkedTasksOrLinkHeading => 'Oppure collega una che hai già';

  @override
  String get linkedTasksRelationQuestion => 'Che legame hanno?';

  @override
  String get linkedTasksRemove => 'Rimuovi collegamento';

  @override
  String get linkedTasksRemoved => 'Collegamento rimosso';

  @override
  String linkedTasksShowAll(int count) {
    return 'Mostra tutte ($count)';
  }

  @override
  String get linkedTasksTitle => 'Compiti collegati';

  @override
  String get linkPhraseBasic => 'Correlata';

  @override
  String get linkPhraseBlocksInverse => 'Bloccata da';

  @override
  String get linkPhraseBlocksPrimary => 'Blocca';

  @override
  String get linkPhraseDuplicatesInverse => 'Duplicata da';

  @override
  String get linkPhraseDuplicatesPrimary => 'Duplica';

  @override
  String get linkPhraseFixesInverse => 'Risolta da';

  @override
  String get linkPhraseFixesPrimary => 'Risolve';

  @override
  String get linkPhraseFollowsUpInverse => 'Seguito';

  @override
  String get linkPhraseFollowsUpPrimary => 'È il seguito di';

  @override
  String get linkPhraseSupersedesInverse => 'Sostituita da';

  @override
  String get linkPhraseSupersedesPrimary => 'Sostituisce';

  @override
  String get linkSentenceBasic => 'Sono solo correlate';

  @override
  String get linkSentenceBlocksInverse => 'Va fatta prima di questa attività';

  @override
  String get linkSentenceBlocksPrimary => 'Questa attività va fatta prima';

  @override
  String get linkSentenceDuplicatesInverse =>
      'È un duplicato di questa attività';

  @override
  String get linkSentenceDuplicatesPrimary =>
      'Questa attività ne è un duplicato';

  @override
  String get linkSentenceFixesInverse => 'Risolve questa attività';

  @override
  String get linkSentenceFixesPrimary => 'Questa attività la risolve';

  @override
  String get linkSentenceFollowsUpInverse => 'Viene dopo questa attività';

  @override
  String get linkSentenceFollowsUpPrimary => 'Questa attività viene dopo';

  @override
  String get linkSentenceSupersedesInverse => 'Sostituisce questa attività';

  @override
  String get linkSentenceSupersedesPrimary => 'Questa attività la sostituisce';

  @override
  String linkSummaryBasic(Object target) {
    return 'Questa attività è collegata a $target';
  }

  @override
  String linkSummaryBlocksInverse(Object target) {
    return 'Questa attività è bloccata da $target';
  }

  @override
  String linkSummaryBlocksPrimary(Object target) {
    return 'Questa attività blocca $target';
  }

  @override
  String linkSummaryDuplicatesInverse(Object target) {
    return 'Questa attività è duplicata da $target';
  }

  @override
  String linkSummaryDuplicatesPrimary(Object target) {
    return 'Questa attività duplica $target';
  }

  @override
  String linkSummaryFixesInverse(Object target) {
    return 'Questa attività è risolta da $target';
  }

  @override
  String linkSummaryFixesPrimary(Object target) {
    return 'Questa attività risolve $target';
  }

  @override
  String linkSummaryFollowsUpInverse(Object target) {
    return 'Questa attività ha come follow-up $target';
  }

  @override
  String linkSummaryFollowsUpPrimary(Object target) {
    return 'Questa attività dà seguito a $target';
  }

  @override
  String get linkSummaryNewTaskBasic =>
      'Questa attività è collegata alla nuova attività';

  @override
  String get linkSummaryNewTaskBlocksInverse =>
      'La nuova attività blocca questa attività';

  @override
  String get linkSummaryNewTaskBlocksPrimary =>
      'Questa attività blocca la nuova attività';

  @override
  String get linkSummaryNewTaskDuplicatesInverse =>
      'La nuova attività duplica questa attività';

  @override
  String get linkSummaryNewTaskDuplicatesPrimary =>
      'Questa attività duplica la nuova attività';

  @override
  String get linkSummaryNewTaskFixesInverse =>
      'La nuova attività risolve questa attività';

  @override
  String get linkSummaryNewTaskFixesPrimary =>
      'Questa attività risolve la nuova attività';

  @override
  String get linkSummaryNewTaskFollowsUpInverse =>
      'La nuova attività dà seguito a questa attività';

  @override
  String get linkSummaryNewTaskFollowsUpPrimary =>
      'Questa attività dà seguito alla nuova attività';

  @override
  String get linkSummaryNewTaskSupersedesInverse =>
      'La nuova attività sostituisce questa attività';

  @override
  String get linkSummaryNewTaskSupersedesPrimary =>
      'Questa attività sostituisce la nuova attività';

  @override
  String linkSummarySupersedesInverse(Object target) {
    return 'Questa attività è sostituita da $target';
  }

  @override
  String linkSummarySupersedesPrimary(Object target) {
    return 'Questa attività sostituisce $target';
  }

  @override
  String listenEpisodeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString episodi',
      one: '1 episodio',
    );
    return '$_temp0';
  }

  @override
  String get listenOpenInSpotify => 'Apri in Spotify';

  @override
  String listenPlayedFor(String duration) {
    return 'Ascoltato per $duration';
  }

  @override
  String listenSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString brani',
      one: '1 brano',
    );
    return '$_temp0';
  }

  @override
  String get listPaneHideTooltip => 'Nascondi elenco';

  @override
  String get listPaneShowTooltip => 'Mostra elenco';

  @override
  String get lockdownMenuActiveHeader => 'Limitato';

  @override
  String get lockdownMenuClear => 'Esci dalla modalità limitata';

  @override
  String get lockdownMenuHeader => 'Limita a una categoria';

  @override
  String get lockdownMenuNoCategories => 'Ancora nessuna categoria';

  @override
  String get lockdownMenuSemanticsLabel => 'Menu modalità limitata';

  @override
  String get logbookEmptyHint =>
      'Crea la tua prima voce per iniziare il diario.';

  @override
  String get logbookEmptyTitle => 'Il tuo diario è vuoto';

  @override
  String get logbookNewEntriesHint => 'Le nuove voci si apriranno qui.';

  @override
  String get logbookNoMatchesHint =>
      'Modifica la ricerca o i filtri per vedere altro.';

  @override
  String get logbookNoMatchesTitle => 'Nessuna voce corrisponde';

  @override
  String get loggingDomainAgentRuntime => 'Runtime dell\'agente';

  @override
  String get loggingDomainAgentWorkflow => 'Flusso di lavoro agente';

  @override
  String get loggingDomainAi => 'IA';

  @override
  String get loggingDomainCalendar => 'Calendario e ora';

  @override
  String get loggingDomainChat => 'Conversazione';

  @override
  String get loggingDomainDailyOs => 'Daily OS';

  @override
  String get loggingDomainDatabase => 'Database';

  @override
  String get loggingDomainGeneral => 'Generale';

  @override
  String get loggingDomainHabits => 'Abitudini';

  @override
  String get loggingDomainHealth => 'Salute';

  @override
  String get loggingDomainLabels => 'Etichette';

  @override
  String get loggingDomainLocation => 'Posizione';

  @override
  String get loggingDomainNavigation => 'Navigazione';

  @override
  String get loggingDomainNotifications => 'Notifiche';

  @override
  String get loggingDomainOnboarding => 'Onboarding e FTUE';

  @override
  String get loggingDomainPersistence => 'Persistenza';

  @override
  String get loggingDomainRatings => 'Valutazioni';

  @override
  String get loggingDomainScreenshots => 'Screenshot';

  @override
  String get loggingDomainSettings => 'Impostazioni';

  @override
  String get loggingDomainSpeech => 'Voce e audio';

  @override
  String get loggingDomainSync => 'Sincronizzazione';

  @override
  String get loggingDomainTasks => 'Compiti e liste di controllo';

  @override
  String get loggingDomainTheming => 'Tema';

  @override
  String get loggingDomainWhatsNew => 'Cosa c\'è di nuovo';

  @override
  String get maintenanceCheckIntegrity => 'Controlla integrità del database';

  @override
  String get maintenanceCheckIntegrityDescription =>
      'Verifica che i file del database siano integri';

  @override
  String maintenanceCheckIntegrityFailed(String databases) {
    return 'Problemi trovati in: $databases.';
  }

  @override
  String maintenanceCheckIntegrityOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tutti i $count database sono integri.',
      one: 'Il database è integro.',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfill => 'Recupero completo';

  @override
  String maintenanceDeepBackfillComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count record elencati per i tuoi altri dispositivi',
      one: '1 record elencato per i tuoi altri dispositivi',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfillConfirm => 'Sì, avvia';

  @override
  String get maintenanceDeepBackfillDescription =>
      'Confronta ogni record con i tuoi altri dispositivi e colma le lacune';

  @override
  String get maintenanceDeepBackfillMessage =>
      'Questo invia ai tuoi altri dispositivi l\'elenco di tutti i record di questo dispositivo, compresi quelli eliminati. Ognuno lo confronta con i propri record, chiede ciò che gli manca e rimanda ciò che manca a questo dispositivo. I tuoi altri dispositivi devono essere online per rispondere.';

  @override
  String maintenanceDeepBackfillProgress(int advertised, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'record elencati',
      one: 'record elencato',
    );
    return '$advertised di $total $_temp0';
  }

  @override
  String get maintenanceDeleteAgentDb => 'Eliminare il database degli agenti';

  @override
  String get maintenanceDeleteAgentDbDescription =>
      'Elimina il database degli agenti e riavvia l\'app';

  @override
  String get maintenanceDeleteDatabaseConfirm => 'Sì, elimina il database';

  @override
  String maintenanceDeleteDatabaseQuestion(String databaseName) {
    return 'Sei sicuro di voler eliminare $databaseName Database?';
  }

  @override
  String get maintenanceDeleteEditorDb => 'Eliminare il database degli editor';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Eliminare il database delle bozze dell\'editor';

  @override
  String get maintenanceDeleteSyncDb => 'Eliminare il database Sync';

  @override
  String get maintenanceDeleteSyncDbDescription =>
      'Elimina il database di sincronizzazione';

  @override
  String get maintenanceGenerateEmbeddings => 'Generare Embeddings';

  @override
  String get maintenanceGenerateEmbeddingsCategories => 'Categorie';

  @override
  String get maintenanceGenerateEmbeddingsConfirm => 'Sì, genera';

  @override
  String get maintenanceGenerateEmbeddingsDescription =>
      'Generare embeddings per le voci in categorie selezionate';

  @override
  String maintenanceGenerateEmbeddingsProgress(
    int processed,
    int total,
    int embedded,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$processed / $total voci ($embedded embedded)',
      one: '$processed / $total entrata ($embedded embedded)',
    );
    return '$_temp0';
  }

  @override
  String get maintenancePopulatePhaseAgentEntities =>
      'Elaborazione delle entità dell\'agente...';

  @override
  String get maintenancePopulatePhaseAgentLinks =>
      'L\'agente di elaborazione collega...';

  @override
  String get maintenancePopulatePhaseJournal =>
      'Elaborazione di voci di giornale...';

  @override
  String get maintenancePopulatePhaseLinks => 'Elaborazione dei link...';

  @override
  String get maintenancePopulateSequenceLog =>
      'Sequenza di sincronizzazione populare log';

  @override
  String maintenancePopulateSequenceLogComplete(int count) {
    return 'Indicizzate le voci $count';
  }

  @override
  String get maintenancePopulateSequenceLogConfirm => 'Sì, popola';

  @override
  String get maintenancePopulateSequenceLogDescription =>
      'Indice delle entrate esistenti per il supporto di backfill';

  @override
  String get maintenancePopulateSequenceLogMessage =>
      'Questo consente di eseguire la scansione di tutte le voci della rivista e aggiungerle al registro delle sequenze di sincronizzazione.';

  @override
  String get maintenancePurgeDeleted => 'Purezza oggetti cancellati';

  @override
  String get maintenancePurgeDeletedConfirm => 'Sì, elimina tutto';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Purezza tutti gli elementi eliminati in modo permanente';

  @override
  String get maintenancePurgeDeletedMessage =>
      'Sei sicuro di voler eliminare tutti gli elementi eliminati? Questa azione non può essere annullata.';

  @override
  String get maintenancePurgeSentOutbox =>
      'Purge vecchio inviato outbox articoli';

  @override
  String get maintenancePurgeSentOutboxConfirm => 'Sì, elimina';

  @override
  String get maintenancePurgeSentOutboxDescription =>
      'Eliminare le righe di uscita inviate più di 7 giorni e recuperare il disco';

  @override
  String get maintenancePurgeSentOutboxQuestion =>
      'Questo elimina le righe già inviate in blocchi ed esegue VACUUM per recuperare il disco. In attesa e gli elementi di errore sono tenuti.';

  @override
  String get maintenanceRecreateFts5 => 'Ricreare l\'indice di testo completo';

  @override
  String get maintenanceRecreateFts5Confirm => 'Sì, ricrea l\'indice';

  @override
  String get maintenanceRecreateFts5Description =>
      'Ricreare l\'indice di ricerca full-text';

  @override
  String get maintenanceRecreateFts5Message =>
      'Sei sicuro di voler ricreare l\'indice full-text? Potrebbe volerci un po\' di tempo.';

  @override
  String get maintenanceRepairScreenshotPaths =>
      'Ripara l’archivio degli screenshot';

  @override
  String get maintenanceRepairScreenshotPathsDescription =>
      'Sposta gli screenshot salvati dalle versioni precedenti nella cartella corretta, così l’analisi immagini IA può leggerli.';

  @override
  String maintenanceRepairScreenshotPathsResult(
    int repaired,
    int missing,
    int conflicts,
    int failed,
  ) {
    return 'Riparazione degli screenshot completata: $repaired corretti, $missing mancanti, $conflicts conflitti, $failed non riusciti.';
  }

  @override
  String get maintenanceRestoreMissingSleep => 'Ripristina il sonno mancante';

  @override
  String get maintenanceRestoreMissingSleepDescription =>
      'Ricostruisce il sonno leggero delle notti passate, che una versione precedente ometteva dal grafico Addormentato.';

  @override
  String maintenanceRestoreMissingSleepResult(
    int created,
    int scanned,
    int failed,
  ) {
    return 'Sonno ripristinato: $created aggiunte su $scanned controllate, $failed non riuscite.';
  }

  @override
  String get maintenanceReSync => 'Cronologia messaggi';

  @override
  String get maintenanceReSyncAgentEntities => 'entità dell\'agente';

  @override
  String get maintenanceReSyncAgentLinks => 'Collegamenti degli agenti';

  @override
  String get maintenanceReSyncCompleteDescription =>
      'Gli altri tuoi dispositivi li riceveranno quando la sincronizzazione avrà recuperato il ritardo.';

  @override
  String get maintenanceReSyncCompleteTitle => 'Messaggi accodati';

  @override
  String get maintenanceReSyncCustom => 'Personalizzato';

  @override
  String get maintenanceReSyncDescription =>
      'Metti in coda i messaggi per gli altri dispositivi';

  @override
  String get maintenanceReSyncEntityTypes => 'Tipi di ammissione';

  @override
  String get maintenanceReSyncEverything => 'Tutto';

  @override
  String get maintenanceReSyncFailed =>
      'Impossibile accodare i messaggi. Riprova.';

  @override
  String get maintenanceReSyncInvalidRange => 'L’inizio deve precedere la fine';

  @override
  String get maintenanceReSyncJournalEntities => 'Enti di pubblicazione';

  @override
  String get maintenanceReSyncLast30Days => 'Ultimi 30 giorni';

  @override
  String maintenanceReSyncPartialDescription(int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other:
          'Non è stato possibile accodare $failed elementi. Riprova solo quegli elementi.',
      one: 'Non è stato possibile accodare 1 elemento. Riprova solo quell’elemento.',
    );
    return '$_temp0';
  }

  @override
  String maintenanceReSyncPartialTitle(int succeeded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      succeeded,
      locale: localeName,
      other: '$succeeded messaggi',
      one: '1 messaggio',
    );
    String _temp1 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total accodati',
      one: '1 accodato',
    );
    return '$_temp0 su $_temp1';
  }

  @override
  String get maintenanceReSyncRetryFailed =>
      'Riprova gli elementi non riusciti';

  @override
  String get maintenanceReSyncSelectAtLeastOne =>
      'Selezionare almeno un tipo di entità';

  @override
  String get maintenanceReSyncSending => 'Preparazione dei messaggi';

  @override
  String get maintenanceReSyncStart => 'Iniziare';

  @override
  String get maintenanceSyncDefinitions =>
      'Sincronizzabili, cruscotti, abitudini, categorie, Impostazioni AI';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Sincronizzabili, cruscotti, abitudini, categorie e impostazioni AI';

  @override
  String markdownRemoteImageBlocked(String host) {
    return 'Immagine da $host non caricata';
  }

  @override
  String get matrixStatsConflicts => 'Conflitti';

  @override
  String get matrixStatsCopyDiagnostics => 'Diagnostica di copia';

  @override
  String get matrixStatsCopyDiagnosticsTooltip =>
      'Copia la diagnostica di sincronizzazione negli appunti';

  @override
  String get matrixStatsDbApplied => 'DB applicata';

  @override
  String get matrixStatsDbApply => 'DB Applicare';

  @override
  String get matrixStatsDbIgnoredVectorClock => 'DB Ignorato (VectorClock)';

  @override
  String get matrixStatsDbMissingBase => 'Base mancante nel DB';

  @override
  String matrixStatsDbMissingBaseValue(Object count) {
    return 'Base mancante nel DB: $count';
  }

  @override
  String get matrixStatsDiagnostics => 'Diagnostica';

  @override
  String matrixStatsDroppedByType(Object type) {
    return 'Gocciato ($type)';
  }

  @override
  String get matrixStatsEntryLinkNoops => 'Operazioni EntryLink senza effetto';

  @override
  String get matrixStatsForceRescan => 'Forza Rescan';

  @override
  String get matrixStatsForceRescanTooltip => 'Forza rescan e cattura ora';

  @override
  String get matrixStatsLastIgnored => 'Ultimi ignorati:';

  @override
  String get matrixStatsLegendTooltip =>
      'Legenda:\n• dbApplied = righe di database scritte\n• dbIgnoredByVectorClock = dati in entrata più vecchi o identici ignorati dal database\n• conflictsCreated = orologi vettoriali concorrenti registrati\n• dbMissingBase = saltato in attesa di una dipendenza mancante\n• dbEntryLinkNoop = collegamento già presente, nulla di scritto\n• droppedByType.<type> = scarti per tipo dopo i tentativi o l’ignorare messaggi vecchi\n• queueActive = eventi in entrata ancora da applicare\n• signalConnectivity = solleciti di sincronizzazione dopo il ritorno della connessione';

  @override
  String get matrixStatsQueueActive => 'Coda (attiva)';

  @override
  String get matrixStatsRefresh => 'Rifiuti';

  @override
  String get matrixStatsRefreshDiagnosticsTooltip => 'Aggiorna la diagnostica';

  @override
  String get matrixStatsRetryNow => 'Recuperare ora';

  @override
  String get matrixStatsRetryNowTooltip =>
      'Recuperare fallimenti in sospeso ora';

  @override
  String get matrixStatsSignals => 'Segnali';

  @override
  String get matrixStatsSignalsConnectivity => 'Segnali (connettività)';

  @override
  String get matrixStatsTopKpis => 'I migliori KPI';

  @override
  String get measurableChoiceNotFound => 'Scelta rimossa';

  @override
  String get measurableDeleteConfirm => 'Sì, elimina questo misurabile';

  @override
  String get measurableDeleteQuestion =>
      'Vuoi eliminare questo tipo di dati misurabile?';

  @override
  String get measurableNotFound => 'Misurazione non trovata';

  @override
  String get measurementChoicePrompt => 'Scegline una';

  @override
  String measurementChoiceSelectSemantic(String title) {
    return 'Seleziona $title';
  }

  @override
  String get measurementCommentHint => 'Aggiungi una nota (opzionale)';

  @override
  String get measurementCommentSemantic => 'Commento, opzionale';

  @override
  String measurementObservedAtChangeSemantic(String dateTime) {
    return 'Osservato a $dateTime. Cambia la data e l\'ora.';
  }

  @override
  String get measurementQuickAddLabel => 'Registrazione rapida';

  @override
  String measurementQuickLogSemantic(String value) {
    return 'Log $value immediatamente';
  }

  @override
  String get measurementSaveError =>
      'Non ho potuto salvare questa misura. Prova di nuovo.';

  @override
  String get measurementSetObservedAtNowSemantic =>
      'Impostare la data e l\'ora osservati per ora';

  @override
  String get measurementTimeLabel => 'Tempo';

  @override
  String measurementValueSemantic(String measurable) {
    return 'Valore per $measurable';
  }

  @override
  String get mediaShowInFileExplorerAction => 'Mostra in File Explorer';

  @override
  String get mediaShowInFilesAction => 'Mostra in file';

  @override
  String get mediaShowInFinderAction => 'Mostra in Finder';

  @override
  String get medicationChoose => 'Scegli in Apple Salute';

  @override
  String get medicationDose => 'Dose abituale al giorno';

  @override
  String get medicationFailed =>
      'Non è stato possibile leggere i farmaci. Riprova.';

  @override
  String get medicationHelp =>
      'Scegli i farmaci di questa abitudine e imposta la dose abituale. Viene spuntata quando quel giorno sono stati presi tutti.';

  @override
  String get medicationNone =>
      'Lotti non vede ancora farmaci. Scegli in Apple Salute quali può leggere.';

  @override
  String get medicationTitle => 'Farmaci da Apple Salute';

  @override
  String get modalityAudioDescription => 'Capacità di elaborazione audio';

  @override
  String get modalityAudioName => 'Audio audio';

  @override
  String get modalityImageDescription =>
      'Capacità di elaborazione delle immagini';

  @override
  String get modalityImageName => 'Immagine';

  @override
  String get modalityTextDescription =>
      'Contenuto e elaborazione basati sul testo';

  @override
  String get modalityTextName => 'Testo';

  @override
  String get modelAddPageTitle => 'Aggiungi il modello';

  @override
  String get modelChoiceAnswerer => 'Chi risponde?';

  @override
  String modelChoiceAnswers(String model) {
    return 'Risponde $model';
  }

  @override
  String get modelChoiceInTheCloud => 'Nel cloud';

  @override
  String get modelChoiceOnThisDevice => 'Su questo dispositivo';

  @override
  String get modelChoiceRunsHere => 'funziona su questo dispositivo';

  @override
  String modelChoiceSentTo(String provider) {
    return 'inviato a $provider';
  }

  @override
  String get modelChoiceUsual => 'il tuo modello abituale';

  @override
  String get modelChoiceWriter => 'Chi lo scrive?';

  @override
  String get modelEditBackTooltip => 'Indietro';

  @override
  String get modelEditDescriptionHint => 'Descrivi questo modello';

  @override
  String get modelEditDescriptionLabel => 'Descrizione';

  @override
  String get modelEditDisplayNameHint =>
      'Un nome amichevole per questo modello';

  @override
  String get modelEditDisplayNameLabel => 'Nome visualizzato';

  @override
  String get modelEditFunctionCallingDescription =>
      'Questo modello supporta la funzione e la chiamata degli strumenti.';

  @override
  String get modelEditFunctionCallingLabel => 'Chiamata di funzioni';

  @override
  String get modelEditGeminiThinkingModeLabel => 'Modalità di pensiero Gemini';

  @override
  String get modelEditInputModalitiesHint => 'Seleziona i tipi di input';

  @override
  String get modelEditInputModalitiesLabel => 'Modalità di ingresso';

  @override
  String get modelEditLoadError =>
      'Non è possibile caricare la configurazione del modello';

  @override
  String get modelEditMaxTokensHint =>
      'Facoltativo — lasciare vuoto per illimitato';

  @override
  String get modelEditMaxTokensLabel => 'Token di completamento massimo';

  @override
  String get modelEditModalityNoneSelected => 'Nessuno selezionato';

  @override
  String get modelEditOutputModalitiesHint => 'Seleziona i tipi di output';

  @override
  String get modelEditOutputModalitiesLabel => 'Modalità di output';

  @override
  String get modelEditPageTitle => 'Modifica del modello';

  @override
  String get modelEditProviderHint => 'Seleziona un fornitore';

  @override
  String get modelEditProviderLabel => 'Fornitore';

  @override
  String get modelEditProviderModelIdHint => 'ad esempio gpt-4-turbo';

  @override
  String get modelEditProviderModelIdLabel => 'ID modello del fornitore';

  @override
  String get modelEditReasoningDescription =>
      'Questo modello può ragionare prima di rispondere. Per i modelli supportati, scegli nel profilo quanto ragiona.';

  @override
  String get modelEditReasoningLabel => 'Può ragionare';

  @override
  String get modelEditSectionCapabilities => 'Capacità';

  @override
  String get modelEditSectionIdentity => 'Identità';

  @override
  String modelManagementSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'i',
      one: 'o',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'i',
      one: 'o',
    );
    return '$count modell$_temp0 selezionat$_temp1';
  }

  @override
  String get momentAnswerHint => 'Prenditi il tuo tempo';

  @override
  String get momentAnswerLabel => 'La tua risposta';

  @override
  String get momentAnswerNotSaved => 'La tua risposta non è salvata.';

  @override
  String get momentAnswerSave => 'Salva voce';

  @override
  String momentMissingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile aggiungere $count persone',
      one: 'Impossibile aggiungere 1 persona',
    );
    return '$_temp0';
  }

  @override
  String momentMissingPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile aggiungere $count foto o video',
      one: 'Impossibile aggiungere 1 foto o video',
    );
    return '$_temp0';
  }

  @override
  String momentNoteMood(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'veryUnpleasant': 'molto spiacevole',
        'unpleasant': 'spiacevole',
        'slightlyUnpleasant': 'un po’ spiacevole',
        'slightlyPleasant': 'un po’ piacevole',
        'pleasant': 'piacevole',
        'veryPleasant': 'molto piacevole',
        'other': 'neutro',
      },
    );
    return 'Umore: $_temp0';
  }

  @override
  String momentNotePlace(String places) {
    return 'Luogo: $places';
  }

  @override
  String get momentNotesLabel => 'Vuoi aggiungere qualcosa?';

  @override
  String momentNoteSteps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString passi',
      one: '1 passo',
    );
    return '$_temp0';
  }

  @override
  String momentNoteWith(String names) {
    return 'Con: $names';
  }

  @override
  String get momentNoteWorkout => 'Allenamento';

  @override
  String get momentNotSaved => 'La bozza non è salvata.';

  @override
  String momentPhotoRemove(int number) {
    return 'Togli la foto $number';
  }

  @override
  String get momentPick => 'Scegli un momento';

  @override
  String get momentPickFailed => 'Impossibile aprire i suggerimenti';

  @override
  String get momentPickHint =>
      'Dai suggerimenti per il diario di Apple. Lotti vede solo ciò che scegli.';

  @override
  String get momentPicturesTitle => 'Foto e video';

  @override
  String get momentPlaceOnMap => 'Un luogo sulla mappa';

  @override
  String get momentPlaceRemove => 'Togli il luogo';

  @override
  String get momentQuestionTitle => 'Una domanda per te';

  @override
  String get momentReopen => 'Riapri';

  @override
  String momentSaving(int number, int total) {
    return 'Aggiunta $number di $total';
  }

  @override
  String momentVideoRemove(int number) {
    return 'Togli il video $number';
  }

  @override
  String get momentWhoIsComing => 'Chi viene?';

  @override
  String get multiSelectAddButton => 'Aggiungi';

  @override
  String multiSelectAddButtonWithCount(int count) {
    return 'Aggiungi ($count)';
  }

  @override
  String get multiSelectNoItemsFound => 'Nessun articolo trovato';

  @override
  String get navSidebarCloseLabel => 'Chiudi navigazione';

  @override
  String get navSidebarManualBrowserHint => 'Si apre nel tuo browser';

  @override
  String get navSidebarManualLabel => 'Manuale';

  @override
  String get navSidebarOpenLabel => 'Apri navigazione';

  @override
  String get navSidebarRecentsClear => 'Cancella';

  @override
  String get navSidebarRecentsClearSemantics => 'Cancella le ricerche recenti';

  @override
  String navSidebarRecentSearchSemantics(String destination, String query) {
    return 'Cerca $query in $destination';
  }

  @override
  String get navSidebarRecentsTitle => 'Recenti';

  @override
  String get navTabTitleCalendar => 'DailyOS';

  @override
  String get navTabTitleEvents => 'Eventi';

  @override
  String get navTabTitleGoals => 'Obiettivi';

  @override
  String get navTabTitleHabits => 'Abitudini';

  @override
  String get navTabTitleInsights => 'Analisi';

  @override
  String get navTabTitleJournal => 'Diario';

  @override
  String get navTabTitlePeople => 'Persone';

  @override
  String get navTabTitleProjects => 'Progetti';

  @override
  String get navTabTitleSettings => 'Impostazioni';

  @override
  String get navTabTitleTasks => 'Attività';

  @override
  String get nestedAiResponsesLoadFailed =>
      'I risultati IA di questa voce non sono stati caricati.';

  @override
  String get noDefaultLanguage => 'Nessuna lingua predefinita';

  @override
  String get noTasksFound => 'Nessun compito trovato';

  @override
  String get noTasksToLink => 'Nessun compito disponibile per il collegamento';

  @override
  String get notificationBellEmptySemantics =>
      'Notifiche, non avvisi illeggibili';

  @override
  String get notificationBellTooltip => 'Notifica';

  @override
  String notificationBellUnseenSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'avvisi non letti',
      one: 'avviso non letto',
    );
    return 'Notifiche, $count $_temp0';
  }

  @override
  String get notificationBellVoiceNotesSemantics =>
      'Notifiche, note vocali in attesa';

  @override
  String get notificationChannelRemindersDescription =>
      'Promemoria di contatto, promemoria delle abitudini e avvisi di Lotti.';

  @override
  String get notificationChannelRemindersName => 'Promemoria';

  @override
  String get notificationInboxDismiss => 'Chiudi notifica';

  @override
  String get notificationInboxEmpty => 'Siete tutti coinvolti.';

  @override
  String get notificationInboxError => 'Non ho potuto caricare le notifiche.';

  @override
  String get notificationInboxTitle => 'Notifica';

  @override
  String get notificationSuggestionAttentionBodyFallback =>
      'Aprire il compito di rivedere.';

  @override
  String notificationSuggestionAttentionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggerimenti bisogno della vostra attenzione',
      one: '1 suggerimento ha bisogno della vostra attenzione',
    );
    return '$_temp0';
  }

  @override
  String get nudgeBannerDismissForDay => 'Nascondi per oggi';

  @override
  String nudgeBannerDockPageLabel(int index, int count) {
    return 'Mostra banner $index di $count';
  }

  @override
  String get nudgeBannerRateLabel => 'Valuta';

  @override
  String get nudgeBannerRateTooltip => 'Valuta questo banner';

  @override
  String get nudgeBannerRatingSkip => 'Salta';

  @override
  String get nudgeBannerRatingTitle => 'Com’era questo banner?';

  @override
  String get nudgeBannerSnoozeEightHours => '8 ore';

  @override
  String get nudgeBannerSnoozeLabel => 'Posticipa';

  @override
  String get nudgeBannerSnoozeOneHour => '1 ora';

  @override
  String get nudgeBannerSnoozePrompt => 'Quando vuoi rivederlo?';

  @override
  String get nudgeBannerSnoozeSixHours => '6 ore';

  @override
  String get nudgeBannerSnoozeThreeHours => '3 ore';

  @override
  String get nudgeBannerSnoozeTitle => 'Posticipa banner';

  @override
  String get onboardingApiKeyConnecting => 'Collegamento...';

  @override
  String get onboardingApiKeyEnterKeyHint =>
      'Inserisci una chiave valida per continuare.';

  @override
  String get onboardingApiKeyError => 'Controlla la chiave e riprova.';

  @override
  String get onboardingApiKeyField => 'Chiave API';

  @override
  String get onboardingApiKeyGetKeyAt => 'Ottieni una chiave';

  @override
  String get onboardingApiKeyHide => 'Nascondi la chiave';

  @override
  String get onboardingApiKeyInvalid =>
      'Quella chiave è stata respinta, controllala e incollala di nuovo.';

  @override
  String get onboardingApiKeyLocalNote =>
      'Funziona sul tuo dispositivo — nessuna chiave necessaria.';

  @override
  String get onboardingApiKeyLocalTitle => 'Lo cerco sul tuo dispositivo.';

  @override
  String get onboardingApiKeyNoKeyHelp =>
      'Novità qui? Accedi, crea una chiave API, quindi incollalo — gratuito per iniziare.';

  @override
  String get onboardingApiKeyProviderCaption => 'Il tuo fornitore';

  @override
  String get onboardingApiKeyReveal => 'Mostra la chiave';

  @override
  String get onboardingApiKeyTitle => 'Incolla la chiave API';

  @override
  String onboardingApiKeyUnreachable(String providerName) {
    return 'Non è possibile raggiungere $providerName. Controllare la chiave o la connessione e riprovare.';
  }

  @override
  String get onboardingApiKeyVerifiedText => 'Continua e preparo tutto io.';

  @override
  String get onboardingApiKeyVerifiedTitle => 'Funziona';

  @override
  String get onboardingApiKeyVerifying => 'Verificare...';

  @override
  String get onboardingCaptureThinking =>
      'Trasformare le tue parole in un compito...';

  @override
  String get onboardingCategoryAddOwn => 'Aggiungi il tuo';

  @override
  String get onboardingCategoryContinue => 'Continua';

  @override
  String get onboardingCategoryExplanation =>
      'Ogni area della tua vita ha il suo spazio.';

  @override
  String get onboardingCategoryFamily => 'Famiglia';

  @override
  String get onboardingCategoryFitness => 'Forma fisica';

  @override
  String get onboardingCategoryFriends => 'Amici';

  @override
  String get onboardingCategoryPickOne =>
      'Scegli almeno un\'area per continuare.';

  @override
  String get onboardingCategoryResolution => 'Fai un buon proposito';

  @override
  String get onboardingCategoryTitle =>
      'Dove dovrebbe funzionare l\'intelligenza artificiale?';

  @override
  String get onboardingCategoryWhy => 'Perché le aree?';

  @override
  String onboardingCategoryWhyDetail(String provider) {
    return 'Ogni area può utilizzare la propria AI. $provider alimenterà le aree che si sceglie qui - in seguito è possibile dare diverse aree AI differenti.';
  }

  @override
  String get onboardingCategoryWork => 'Lavoro';

  @override
  String get onboardingCompanionGreeting => 'Ciao, sono Lotti.';

  @override
  String get onboardingCompanionOneKey =>
      'Dimmi cosa hai in mente e lo trasformo in un piano. Mi serve solo una chiave.';

  @override
  String onboardingConnectContinueWith(String provider) {
    return 'Continua con $provider';
  }

  @override
  String get onboardingConnectGeminiName => 'Gemini';

  @override
  String get onboardingConnectGeminiTagline => 'Stati Uniti';

  @override
  String get onboardingConnectGuide =>
      'Io sceglierei Mistral: con una sola chiave posso ragionare, trascrivere quello che dici e leggerti ad alta voce.';

  @override
  String get onboardingConnectHideOtherProviders =>
      'Nascondi gli altri fornitori';

  @override
  String get onboardingConnectKeyNote =>
      'Una chiave è una specie di password per un servizio di IA.';

  @override
  String get onboardingConnectMistralName => 'Mistral';

  @override
  String get onboardingConnectMistralPitch =>
      'Una chiave per ragionare, trascrivere e leggere ad alta voce · servizio ospitato nell\'UE';

  @override
  String get onboardingConnectMistralTagline => 'Unione europea';

  @override
  String get onboardingConnectNotSure => 'Mistral è il default raccomandato.';

  @override
  String get onboardingConnectOllamaName => 'Ollama';

  @override
  String get onboardingConnectOneKeyTitle => 'Basta una chiave';

  @override
  String get onboardingConnectOpenAiName => 'OpenAI';

  @override
  String get onboardingConnectOtherProviders => 'Altri fornitori';

  @override
  String get onboardingConnectQwenName => 'Qwen';

  @override
  String get onboardingConnectQwenTagline => 'Cina';

  @override
  String get onboardingConnectRecommended => 'Consigliato';

  @override
  String get onboardingConnectTinyAsrTagline =>
      'Su questo dispositivo · voce in testo';

  @override
  String get onboardingFirstTaskCreatedTitle => 'Il tuo primo compito è pronto';

  @override
  String get onboardingFirstTaskTitle => 'Crea il tuo primo compito';

  @override
  String get onboardingFirstWordsQuiet => 'Siamo collegati, e posso aiutarti.';

  @override
  String get onboardingFirstWordsVoiced => 'Ecco, ora puoi anche sentirmi!';

  @override
  String get onboardingMetricsActiveDays => 'Giorni attivi';

  @override
  String get onboardingMetricsActiveDaysInFirstSeven =>
      'Giorni attivi nei primi 7';

  @override
  String get onboardingMetricsBaselineCohort => 'Coorte base (pre-FTUE)';

  @override
  String get onboardingMetricsInstallFirstSeenUtc =>
      'Installare prima vista (UTC)';

  @override
  String get onboardingMetricsNo => 'no';

  @override
  String get onboardingMetricsReachedRealAha => 'Raggiungere l\'aha reale';

  @override
  String get onboardingMetricsYes => 'sì';

  @override
  String get onboardingSpeechModelLanguage => 'Lingua che parli';

  @override
  String get onboardingSpeechModelText =>
      'Con TinyASR scrivo quello che dici, su questo dispositivo e in una sola lingua. Per tutto il resto che faccio con l’IA, aggiungi più tardi un altro fornitore nelle Impostazioni.';

  @override
  String get onboardingSpeechModelTitle => 'Nessuna chiave, solo un download.';

  @override
  String onboardingStageProgress(int current, int total) {
    return 'Passaggio $current di $total';
  }

  @override
  String get onboardingTaskGuideCreatedText =>
      'Ogni attività funziona così. Puoi modificare tutto quello che contiene.';

  @override
  String get onboardingTaskGuideDismiss => 'Ho capito';

  @override
  String get onboardingTaskGuideInviteText =>
      'Tocca il microfono qui sotto e di\' cosa c\'è da fare. Trasformo le tue parole in un titolo e dei passaggi.';

  @override
  String get onboardingTaskGuideInviteTitle => 'Creiamo la tua prima attività';

  @override
  String get onboardingTaskGuideListeningText =>
      'Di\' cosa c\'è da fare, poi ferma la registrazione.';

  @override
  String get onboardingTaskGuideListeningTitle => 'Ti ascolto';

  @override
  String get onboardingTaskGuideThinkingText =>
      'Il titolo e i miei suggerimenti compaiono qui tra un attimo. Puoi anche scrivere tu un titolo.';

  @override
  String get onboardingWelcomeConnectButton => 'Scegli il tuo cervello AI';

  @override
  String get onboardingWelcomeMessage =>
      'Collegare il vostro cervello AI, poi parlare un pensiero e guardarlo diventare un compito strutturato.';

  @override
  String get onboardingWelcomeOneKeyButton => 'Inizia con una sola chiave';

  @override
  String get onboardingWelcomeSettingsNote =>
      'Puoi cambiare tutto più tardi nelle Impostazioni.';

  @override
  String get onboardingWelcomeSkipButton => 'Prima dai un\'occhiata';

  @override
  String get onboardingWelcomeStepAreas => 'Scegli le tue aree';

  @override
  String get onboardingWelcomeStepAreasDetail =>
      'Ogni parte della tua vita ha il suo spazio';

  @override
  String get onboardingWelcomeStepKey => 'Collega una chiave';

  @override
  String get onboardingWelcomeStepKeyDetail =>
      'Così posso pensare, ascoltare e leggere ad alta voce';

  @override
  String get onboardingWelcomeStepsCaption => 'Tre cose e ci sei';

  @override
  String get onboardingWelcomeStepTaskDetail =>
      'Di\' una cosa e guardala diventare un\'attività';

  @override
  String get onboardingWelcomeTitle => 'Lotti lo trasforma in un piano.';

  @override
  String get optionalCategoryLabel => 'Categoria (opzionale)';

  @override
  String get outboxActionRemove => 'Rimuovi';

  @override
  String get outboxActionRetry => 'Recuperare';

  @override
  String get outboxFailedReassurance =>
      'Ancora salvato su questo dispositivo — si sincronizzerà una volta che il problema si schiarisce.';

  @override
  String get outboxFilterFailed => 'Non riuscito';

  @override
  String get outboxFilterWaiting => 'In attesa';

  @override
  String get outboxMonitorAttachmentLabel => 'Allegato';

  @override
  String get outboxMonitorDelete => 'Cancella';

  @override
  String get outboxMonitorDeleteConfirmLabel => 'Cancella';

  @override
  String get outboxMonitorDeleteConfirmMessage =>
      'Sei sicuro di voler eliminare questa voce di sincronizzazione? Questa azione non può essere annullata.';

  @override
  String get outboxMonitorDeleteFailed =>
      'Elimina fallita, per favore riprova.';

  @override
  String get outboxMonitorDeleteSuccess => 'Articolo cancellato';

  @override
  String get outboxMonitorEmptyDescription =>
      'Non ci sono elementi di sincronizzazione in questa vista.';

  @override
  String get outboxMonitorEmptyTitle => 'La casella di posta è chiara';

  @override
  String get outboxMonitorFetchFailed =>
      'Non ho potuto caricare la casella di posta, tira per rinfrescare e riprovare.';

  @override
  String get outboxMonitorLabelError => 'errore';

  @override
  String get outboxMonitorLabelPending => 'in sospeso';

  @override
  String get outboxMonitorLabelSent => 'inviato';

  @override
  String get outboxMonitorLabelSuccess => 'successo';

  @override
  String get outboxMonitorNoAttachment => 'nessun allegato';

  @override
  String get outboxMonitorPayloadSizeLabel => 'Dimensione';

  @override
  String get outboxMonitorRetries => 'Restrizioni';

  @override
  String get outboxMonitorRetriesLabel => 'Tentativi';

  @override
  String get outboxMonitorRetry => 'Retribuzioni';

  @override
  String get outboxMonitorRetryConfirmLabel => 'Riprova ora';

  @override
  String get outboxMonitorRetryConfirmMessage =>
      'Recuperare questo articolo di sincronizzazione ora?';

  @override
  String get outboxMonitorRetryFailed =>
      'Il nuovo tentativo non è riuscito. Riprova.';

  @override
  String get outboxMonitorRetryQueued => 'Recuperare programmato';

  @override
  String get outboxMonitorSubjectLabel => 'Oggetto';

  @override
  String get outboxMonitorVolumeChartTitle =>
      'Volume di sincronizzazione giornaliero';

  @override
  String get outboxRemoveConfirmMessage =>
      'Questo cambiamento non è ancora sincronizzato. Rimuoverlo qui significa che non raggiungerà gli altri dispositivi.';

  @override
  String get outboxRemoveConfirmTitle => 'Rimuovere dalla coda?';

  @override
  String get outboxRetryAll => 'Recuperare tutti';

  @override
  String get outboxShowDetails => 'Mostra dettagli tecnici';

  @override
  String get outboxStatusFailed => 'Non potevo mandare';

  @override
  String get outboxStatusSending => 'Inviare';

  @override
  String get outboxStatusSent => 'Inviato';

  @override
  String get outboxStatusWaiting => 'In attesa di inviare';

  @override
  String outboxSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli non potevano inviare',
      one: '1 elemento non poteva inviare',
    );
    return '$_temp0';
  }

  @override
  String outboxSummaryOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi verranno inviati quando ti riconnetterai',
      one: '1 elemento verrà inviato quando ti riconnetterai',
    );
    return '$_temp0';
  }

  @override
  String outboxSummarySending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Invio di $count elementi…',
      one: 'Invio di 1 elemento…',
    );
    return '$_temp0';
  }

  @override
  String get outboxSummarySynced => 'Tutto è sincronizzato';

  @override
  String outboxSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli in attesa di inviare',
      one: '1 elemento in attesa di inviare',
    );
    return '$_temp0';
  }

  @override
  String outboxTriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tentato $count volte',
      one: 'Tentato una volta',
    );
    return '$_temp0';
  }

  @override
  String get panasCompletionText => 'Grazie per aver riempito i PANAS!';

  @override
  String get panasCompletionTitle => 'Finito';

  @override
  String get panasEmotionActive => 'Attivo';

  @override
  String get panasEmotionAfraid => 'Paura';

  @override
  String get panasEmotionAlert => 'Avviso';

  @override
  String get panasEmotionAshamed => 'Vergognoso';

  @override
  String get panasEmotionAttentive => 'Attentivo';

  @override
  String get panasEmotionDetermined => 'Determinazione';

  @override
  String get panasEmotionDistressed => 'In difficoltà';

  @override
  String get panasEmotionEnthusiastic => 'Enthusiasta';

  @override
  String get panasEmotionExcited => 'Eccitato';

  @override
  String get panasEmotionGuilty => 'Colpevole';

  @override
  String get panasEmotionHostile => 'Ostacolo';

  @override
  String get panasEmotionInspired => 'Ispirato';

  @override
  String get panasEmotionInterested => 'Interessi';

  @override
  String get panasEmotionIrritable => 'Irritabile';

  @override
  String get panasEmotionJittery => 'Agitato';

  @override
  String get panasEmotionNervous => 'Nervosa';

  @override
  String get panasEmotionProud => 'Proudo';

  @override
  String get panasEmotionScared => 'Spaventato';

  @override
  String get panasEmotionStrong => 'Forte';

  @override
  String get panasEmotionUpset => 'Impostazione';

  @override
  String get panasInstructionFootnote =>
      'Watson, D., Clark, L. A., & Tellegen, A. (1988). Sviluppo e convalida di brevi misure di impatto positivo e negativo: Le scale PANAS. Journal of Personality and Social Psychology, 54(6), 1063-1070.';

  @override
  String get panasInstructionText =>
      '1—Molto leggermente o non affatto, 2—Un po\', 3—Moderatamente, 4—Quite un po\', 5—Extremely';

  @override
  String get panasInstructionTitle =>
      'Il programma Positivo e Negativo Affect (PANAS; Watson et al., 1988)';

  @override
  String get panasScaleALittle => 'Un po\'';

  @override
  String get panasScaleExtremely => 'Estrema';

  @override
  String get panasScaleModerately => 'Moderatamente';

  @override
  String get panasScaleQuiteABit => 'Parecchio';

  @override
  String get panasScaleVerySlightlyOrNotAtAll =>
      'Molto leggermente o non affatto';

  @override
  String get privateLabel => 'Privato';

  @override
  String get privateSwitchDescription =>
      'Solo visibile quando vengono mostrate le voci private';

  @override
  String get projectActionAddTask => 'Aggiungi attività';

  @override
  String get projectActionArchive => 'Archivia';

  @override
  String get projectActionDelete => 'Elimina';

  @override
  String get projectActionEdit => 'Modifica progetto';

  @override
  String get projectAgentNotProvisioned =>
      'Nessun agente di progetto è stato fornito per questo progetto ancora.';

  @override
  String get projectAgentSectionTitle => 'Agente';

  @override
  String get projectArchiveSuccess => 'Progetto archiviato';

  @override
  String get projectBriefBlockedLabel => 'Bloccata:';

  @override
  String projectBriefBlockedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count altre',
      one: '+$count altra',
    );
    return '$_temp0';
  }

  @override
  String projectCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count progetti',
      one: '$count progetto',
    );
    return '$_temp0';
  }

  @override
  String get projectCreateButton => 'Nuovo progetto';

  @override
  String get projectCreateTitle => 'Creare un progetto';

  @override
  String get projectDeleteConfirmBody =>
      'Il progetto verrà rimosso. Le sue attività resteranno nel tuo diario.';

  @override
  String get projectDeleteConfirmTitle => 'Eliminare questo progetto?';

  @override
  String get projectDeleteFailed =>
      'Impossibile eliminare il progetto. Riprova.';

  @override
  String get projectDeleteSuccess => 'Progetto eliminato';

  @override
  String get projectDetailTitle => 'Dettagli del progetto';

  @override
  String get projectErrorCreateFailed => 'Progetto di creazione di errori.';

  @override
  String get projectErrorLoadFailed => 'Non ha caricato i dati del progetto.';

  @override
  String get projectErrorLoadProjects => 'Progetti di caricamento di errori';

  @override
  String get projectErrorUpdateFailed =>
      'Non è riuscito ad aggiornare il progetto. Si prega di riprovare.';

  @override
  String get projectFilterLabel => 'Progetto';

  @override
  String get projectHealthBandAtRisk => 'A rischio';

  @override
  String get projectHealthBandBlocked => 'Bloccato';

  @override
  String get projectHealthBandOnTrack => 'In linea';

  @override
  String get projectHealthBandSurviving => 'A galla';

  @override
  String get projectHealthBandWatch => 'Da monitorare';

  @override
  String projectHealthConfidence(int confidence) {
    return 'Confidenza $confidence%';
  }

  @override
  String get projectHealthEmptyBody =>
      'Avvia l’agente del progetto per creare una valutazione dall’attività più recente del progetto e delle sue attività.';

  @override
  String get projectHealthEmptyTitle =>
      'Nessuna valutazione dello stato del progetto';

  @override
  String get projectHealthRunNow => 'Genera un rapporto';

  @override
  String get projectHealthSectionTitle => 'Salute del progetto';

  @override
  String projectHealthSummary(int projectCount, int taskCount) {
    String _temp0 = intl.Intl.pluralLogic(
      projectCount,
      locale: localeName,
      other: '$projectCount progetti',
      one: '$projectCount progetto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      taskCount,
      locale: localeName,
      other: '$taskCount attività',
      one: '$taskCount attività',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get projectHealthTitle => 'Progetti';

  @override
  String projectLinkedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count compiti collegati',
      one: '$count attività collegata',
    );
    return '$_temp0';
  }

  @override
  String get projectManageTooltip => 'Gestione dei progetti';

  @override
  String get projectNeedsYourOkTitle => 'Serve il tuo OK';

  @override
  String get projectNextStepAdded => 'Aggiunto';

  @override
  String get projectNextStepCreateFailed =>
      'Impossibile creare l\'attività. Aggiorna ora per caricare l\'elenco attuale oppure riprova.';

  @override
  String get projectNextStepCreating => 'Creazione attività…';

  @override
  String get projectNextStepDismiss => 'Ignora';

  @override
  String get projectNextStepDismissed => 'Ignorato';

  @override
  String get projectNextStepDone => 'Fatto';

  @override
  String get projectNextStepOpenTask => 'Apri attività';

  @override
  String get projectNextStepRetry => 'Riprova';

  @override
  String get projectNextStepsAddAll => 'Aggiungi tutti come attività';

  @override
  String projectNextStepsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni fa',
      one: '1 giorno fa',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h fa',
      one: '1 h fa',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsAgoJustNow => 'proprio ora';

  @override
  String projectNextStepsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min fa',
      one: '1 min fa',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aggiunti',
      one: '1 aggiunto',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDismissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ignorati',
      one: '1 ignorato',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fatti',
      one: '1 fatto',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsDismissAll => 'Ignora tutti';

  @override
  String get projectNextStepsEmpty => 'Nessun suggerimento aperto.';

  @override
  String get projectNextStepsHideHistory => 'Nascondi cronologia';

  @override
  String projectNextStepsLastLooked(String ago) {
    return 'Ultimo controllo $ago.';
  }

  @override
  String projectNextStepsLastRun(String summary, String ago) {
    return 'Ultima esecuzione: $summary · $ago';
  }

  @override
  String get projectNextStepsShowHistory => 'Mostra cronologia';

  @override
  String projectNextStepsShowMore(int count) {
    return 'Mostra altri $count';
  }

  @override
  String get projectNextStepsSwipeHint =>
      'Scorri un passo a destra per aggiungerlo, a sinistra per ignorarlo.';

  @override
  String get projectNoProjects => 'Nessun progetto ancora';

  @override
  String get projectNotFound => 'Progetto non trovato';

  @override
  String projectPickerCreateLabel(String title) {
    return 'Crea progetto «$title»';
  }

  @override
  String get projectPickerLabel => 'Progetto';

  @override
  String projectPickerOpenProject(String project) {
    return 'Apri $project';
  }

  @override
  String get projectPickerUnassigned => 'Nessun progetto';

  @override
  String get projectPickerUpdateFailed =>
      'Impossibile modificare il progetto dell\'attività. Controlla categoria e privacy e riprova.';

  @override
  String get projectProposalApply => 'Applica';

  @override
  String get projectProposalKeep => 'Lascia com’è';

  @override
  String get projectProposedTaskSubtitle =>
      'Attività che l’agente vuole creare';

  @override
  String get projectProposedTaskTag => 'Proposta';

  @override
  String get projectRecommendationsTitle => 'Prossimi passi';

  @override
  String get projectRecommendationUpdateError =>
      'Non ho potuto aggiornare la raccomandazione, si prega di riprovare.';

  @override
  String get projectsClearFilters => 'Cancella filtri';

  @override
  String get projectsEmptyBody =>
      'Crea un progetto per riunire attività correlate, avanzamento e analisi dell’agente.';

  @override
  String get projectsEmptyCurrentBody =>
      'I progetti completati e archiviati sono messi da parte. Passa a Tutti per rivederli.';

  @override
  String get projectsEmptyCurrentTitle => 'Nessun progetto attuale';

  @override
  String get projectsEmptyFilteredBody =>
      'Modifica la ricerca o i filtri per mostrare di nuovo i progetti corrispondenti.';

  @override
  String get projectsEmptyFilteredTitle =>
      'Nessun progetto corrisponde a questa vista';

  @override
  String get projectsEmptyTitle => 'Avvia il tuo primo progetto';

  @override
  String get projectsFilterOnlyOutOfDate => 'Solo riassunti non aggiornati';

  @override
  String get projectsFilterStatusLabel => 'Stato:';

  @override
  String get projectsFilterTooltip => 'Filtra progetti';

  @override
  String get projectShowcaseAiReportTitle => 'Rapporto AI';

  @override
  String projectShowcaseBlockedLegend(int count) {
    return '$count bloccata';
  }

  @override
  String projectShowcaseBlockedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count: attività bloccate',
      one: '$count task bloccato',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseCompletedLegend(int count) {
    return '$count completato';
  }

  @override
  String get projectShowcaseDescriptionTitle => 'Designazione';

  @override
  String projectShowcaseDueDate(String date) {
    return 'Scadenza: $date';
  }

  @override
  String get projectShowcaseHealthScoreDescription =>
      'Questo punteggio si basa sulla velocità delle attività, i bloccanti e il tempo lasciato alla scadenza.';

  @override
  String get projectShowcaseHealthScoreTitle => 'Punteggio della salute';

  @override
  String get projectShowcaseNoResults =>
      'Nessun progetto corrisponde alla tua ricerca.';

  @override
  String get projectShowcaseOneOnOneReviewsTab => 'One-on-one Recensioni';

  @override
  String get projectShowcaseOngoing => 'In corso';

  @override
  String get projectShowcaseProjectTasksTab => 'Attività del progetto';

  @override
  String get projectShowcaseSearchHint => 'Progetti di ricerca';

  @override
  String projectShowcaseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioni',
      one: '$count sessione',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseTasksCompleted(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total attività completate',
      one: '$completed/$total attività completata',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseUpdatedHoursAgo(int hours) {
    return 'Aggiornato ${hours}h fa  ⁇ ';
  }

  @override
  String projectShowcaseUpdatedMinutesAgo(int minutes) {
    return 'Aggiornato ${minutes}m fa  ⁇ ';
  }

  @override
  String get projectShowcaseUsefulness => 'Utilenza';

  @override
  String get projectShowcaseViewBlocker => 'Visualizza blocco';

  @override
  String get projectsInferenceProfileMissing => 'Profilo di inferenza mancante';

  @override
  String get projectsInferenceProfileNone => 'Nessun profilo di inferenza';

  @override
  String get projectsScopeAll => 'Tutti';

  @override
  String get projectsScopeCurrent => 'Attuali';

  @override
  String get projectsShowInferenceProfile => 'Mostra profilo di inferenza';

  @override
  String get projectsSortActionable => 'Richiede attenzione';

  @override
  String get projectsSortName => 'Nome';

  @override
  String get projectsSortRecent => 'Aggiornati di recente';

  @override
  String get projectsSortTargetDate => 'Data obiettivo';

  @override
  String get projectsSortTooltip => 'Ordina progetti';

  @override
  String get projectStatusActive => 'Attivo';

  @override
  String get projectStatusArchived => 'Archiviato';

  @override
  String get projectStatusChangeTitle => 'Cambia lo stato';

  @override
  String get projectStatusCompleted => 'Completato';

  @override
  String get projectStatusMonitoring => 'Monitoraggio';

  @override
  String get projectStatusOnHold => 'In pausa';

  @override
  String get projectStatusOpen => 'Aperto';

  @override
  String get projectSummaryOutdated => 'Sommario obsoleto.';

  @override
  String projectSummaryOutdatedScheduled(String date, String time) {
    return 'Riepilogo aggiornato. Prossimo aggiornamento $date a $time.';
  }

  @override
  String get projectsUnavailableCategory => 'Categoria non disponibile';

  @override
  String get projectTargetDateLabel => 'Data obiettivo';

  @override
  String get projectTaskProgressNone => 'Nessuna attività';

  @override
  String get projectTasksDoneInGroups =>
      'Tieni le attività fatte nei loro gruppi';

  @override
  String get projectTasksDueLater => 'Più avanti';

  @override
  String get projectTasksDueNone => 'Senza scadenza';

  @override
  String get projectTasksDueOverdue => 'In ritardo';

  @override
  String get projectTasksDueThisWeek => 'Questa settimana';

  @override
  String get projectTasksGroupBy => 'Raggruppa per';

  @override
  String get projectTasksGroupByCreationMonth => 'Mese di creazione';

  @override
  String get projectTasksGroupByDueWindow => 'Scadenza';

  @override
  String get projectTasksGroupByNone => 'Nessuno';

  @override
  String get projectTasksGroupByPriority => 'Priorità';

  @override
  String get projectTasksGroupByStatus => 'Stato';

  @override
  String projectTasksGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività',
      one: '1 attività',
    );
    return '$_temp0';
  }

  @override
  String get projectTasksGroupDone => 'Fatto';

  @override
  String get projectTasksSortActionability => 'Richiede attenzione';

  @override
  String get projectTasksSortAndGroup => 'Ordina e raggruppa';

  @override
  String get projectTasksSortBy => 'Ordina per';

  @override
  String get projectTasksSortCreated => 'Creazione';

  @override
  String get projectTasksSortDueDate => 'Data di scadenza';

  @override
  String get projectTasksSortEstimate => 'Stima';

  @override
  String get projectTasksSortPriority => 'Priorità';

  @override
  String get projectTasksSortRecentlyUpdated => 'Ultima modifica';

  @override
  String get projectTasksSortTitle => 'Titolo';

  @override
  String get projectTimelineTitle => 'Cronologia';

  @override
  String projectTimeTracked(String duration) {
    return '$duration registrato';
  }

  @override
  String get projectTitleLabel => 'Titolo del progetto';

  @override
  String get projectTitleRequired =>
      'Il titolo del progetto non può essere vuoto';

  @override
  String get promptDefaultModelBadge => 'Predefinito';

  @override
  String get promptGenerationCardTitle => 'Prompettore di codifica AI';

  @override
  String get promptGenerationCopiedSnackbar => 'Prompt copiato a clipboard';

  @override
  String get promptGenerationCopyButton => 'Copia Prompt';

  @override
  String get promptGenerationCopyTooltip => 'Copia il prompt per il clipboard';

  @override
  String get promptGenerationExpandTooltip => 'Mostra il prompt completo';

  @override
  String get promptGenerationFullPromptLabel => 'Prompt completo:';

  @override
  String get promptGenerationPlayTooltip => 'Leggi il prompt ad alta voce';

  @override
  String get promptSelectionModalTitle => 'Selezionare Prompt preconfigurato';

  @override
  String get provisionedSyncCopiedToClipboard => 'Copiato negli appunti';

  @override
  String get provisionedSyncDisconnect =>
      'Interrompi la sincronizzazione su questo dispositivo';

  @override
  String get provisionedSyncDone => 'Collegato';

  @override
  String get provisionedSyncError => 'Quel codice non ha funzionato';

  @override
  String get provisionedSyncErrorConfigurationFailed =>
      'Qualcosa è andato storto durante il collegamento. Riprova; se continua a fallire, verifica che l’altro dispositivo stia ancora sincronizzando.';

  @override
  String get provisionedSyncErrorLoginFailed =>
      'Il server non ha accettato le credenziali di quel codice. Un codice smette di funzionare quando cambia la password dell\'account — genera un codice nuovo sull\'altro dispositivo, oppure riprova se è stata solo la connessione.';

  @override
  String get provisionedSyncErrorUntrusted =>
      'Questo codice non è firmato da Lotti Sync, quindi non è stato usato e su questo dispositivo non è cambiato nulla. Prendi un nuovo codice dal tuo abbonamento o da uno dei tuoi dispositivi.';

  @override
  String get provisionedSyncImportButton => 'Continua';

  @override
  String get provisionedSyncImportHint =>
      'Incolla qui il codice di abbinamento';

  @override
  String get provisionedSyncImportTitle => 'Configura la sincronizzazione';

  @override
  String get provisionedSyncJoiningRoom =>
      'Configurazione dello spazio condiviso…';

  @override
  String get provisionedSyncLoggingIn =>
      'Collegamento al tuo account di sincronizzazione…';

  @override
  String get provisionedSyncPasteClipboard => 'Incolla da appunti';

  @override
  String get provisionedSyncRetry => 'Recuperare';

  @override
  String get provisionedSyncRotatingPassword =>
      'Protezione di questo dispositivo…';

  @override
  String get provisionedSyncSubtitle => 'Associa e gestisci i tuoi dispositivi';

  @override
  String get provisionedSyncSummaryHomeserver => 'Server di sincronizzazione';

  @override
  String get provisionedSyncSummaryUser => 'Account di sincronizzazione';

  @override
  String get provisionedSyncTitle => 'Dispositivi';

  @override
  String get queryActionsAccept => 'Accetta';

  @override
  String get queryActionsAcceptAll => 'Accetta tutti';

  @override
  String get queryActionsDismiss => 'Ignora';

  @override
  String get queryActionsDismissAll => 'Ignora tutti';

  @override
  String get queryActionsIncomplete =>
      'Non è stato possibile applicare alcune modifiche. Le modifiche già applicate non verranno ripetute quando riprovi.';

  @override
  String get queryActionsReview => 'Modifiche proposte';

  @override
  String queryActionsTarget(String target) {
    return 'Per: $target';
  }

  @override
  String get queryAllSources => 'Tutti';

  @override
  String get queryArchiveChat => 'Archivia chat';

  @override
  String get queryArchiveConfirmation =>
      'Chat archiviata. Le sue conclusioni restano disponibili.';

  @override
  String get queryArchivedChats => 'Chat archiviate';

  @override
  String get queryArchivedReadOnly =>
      'Questa chat è archiviata. Ripristinala per continuare la conversazione.';

  @override
  String get queryAsk => 'Chiedi';

  @override
  String get queryAskCategory => 'Chiedi di questa categoria';

  @override
  String get queryAskProject => 'Chiedi di questo progetto';

  @override
  String get queryAskTask => 'Chiedi di questa attività';

  @override
  String get queryAudioFailed =>
      'Impossibile preparare o riprodurre l’audio. Riprova.';

  @override
  String queryAudioListen(String start, String end) {
    return 'Ascolta · $start–$end';
  }

  @override
  String get queryAudioMissingFile =>
      'La registrazione non è ancora disponibile su questo dispositivo.';

  @override
  String get queryAudioNoMatch =>
      'Non è stato possibile associare questa citazione in modo univoco alla registrazione. Puoi comunque aprire la voce completa.';

  @override
  String get queryAudioOpenRecording => 'Apri registrazione';

  @override
  String queryAudioPlaying(String start, String end) {
    return 'Riproduzione $start–$end';
  }

  @override
  String get queryAudioPrepare => 'Prepara estratto audio';

  @override
  String get queryAudioPreparing => 'Preparazione dell’audio…';

  @override
  String get queryAudioReadAloud => 'Leggi la risposta ad alta voce';

  @override
  String get queryAudioReading => 'Lettura della risposta ad alta voce';

  @override
  String get queryAudioRetry => 'Riprova audio';

  @override
  String get queryAudioSetupDetails => 'Dettagli di configurazione';

  @override
  String get queryAudioSetupRequired =>
      'Gli estratti audio richiedono un modello di trascrizione compatibile.';

  @override
  String get queryAudioStale =>
      'La registrazione è cambiata. Prepara di nuovo i riferimenti temporali.';

  @override
  String get queryAudioStop => 'Ferma audio';

  @override
  String get queryAudioTimingUnavailable =>
      'Per preparare gli estratti, seleziona Melious Whisper o un modello di trascrizione Mistral Voxtral supportato nel profilo di inferenza di questo agente. L’URL del fornitore deve usare HTTPS.';

  @override
  String get queryAudioTooLarge =>
      'Puoi preparare i timestamp per registrazioni fino a 25 MB. Scegli una registrazione più piccola.';

  @override
  String get queryAudioUploadNotice =>
      'La preparazione dei riferimenti temporali invia questa registrazione al fornitore di trascrizione configurato per questo agente.';

  @override
  String get queryCategoryAgent => 'Agente di categoria';

  @override
  String get queryChats => 'Chat';

  @override
  String queryChecked(int count) {
    return 'Fonti verificate: $count';
  }

  @override
  String get queryCloseChat => 'Chiudi chat';

  @override
  String get queryCopied => 'Copiato';

  @override
  String get queryCopyQuote => 'Copia citazione';

  @override
  String get queryCoverage => 'Cosa è stato cercato';

  @override
  String get queryCoverageCategory => 'Questa categoria';

  @override
  String get queryCoverageExcluded =>
      'Le altre categorie non sono state cercate.';

  @override
  String get queryCoverageUnreadable =>
      'Nessun testo ricercabile al momento di questa risposta. Apri la registrazione per consultarla.';

  @override
  String get queryCoverageWider => 'Altre voci di questa categoria';

  @override
  String get queryDeleteChat => 'Elimina chat';

  @override
  String get queryDeleteExplanation =>
      'Eliminare questa conversazione? Scegli cosa succede alle conclusioni condivise. Le voci di origine rimangono intatte.';

  @override
  String get queryDeleteForget => 'Elimina e dimentica le conclusioni';

  @override
  String get queryDeleteKeep => 'Elimina e conserva le conclusioni';

  @override
  String get queryDictated =>
      'Puoi modificare la trascrizione prima di inviare la domanda. L’audio potrebbe essere già stato inviato al tuo servizio di trascrizione.';

  @override
  String get queryDraftProvisional => 'Bozza · non ancora verificata';

  @override
  String get queryDraftRetracted =>
      'Non è stato possibile verificare la bozza della risposta. Riprova.';

  @override
  String get queryEarlierTextOmitted => '[Testo precedente non mostrato]';

  @override
  String get queryEmptyBody =>
      'Chiedi informazioni sulle decisioni e sul lavoro passato. Le risposte distinguono i riepiloghi dai passaggi esatti.';

  @override
  String get queryEmptyBodyTask =>
      'Chiedi di questa attività, oppure fai cambiare o scrivere qualcosa. Quello che dici qui fa parte dell’attività, come una nota.';

  @override
  String get queryExactStoredText => 'Testo esatto salvato';

  @override
  String get queryExactText => 'Mostra testo esatto';

  @override
  String get queryExampleDecision => 'Cosa abbiamo concordato?';

  @override
  String get queryExampleMeeting => 'In quale riunione ne abbiamo discusso?';

  @override
  String get queryExampleSuggestion => 'Era una decisione o un suggerimento?';

  @override
  String get queryExpanding => 'Verifica di altre voci in questa categoria…';

  @override
  String get queryFailed => 'La ricerca non è terminata. Riprova.';

  @override
  String get queryForgetConclusions => 'Dimentica le conclusioni';

  @override
  String get queryHideExactText => 'Nascondi testo esatto';

  @override
  String get queryHideSurrounding => 'Nascondi contesto';

  @override
  String get queryHomeOnly => 'Solo ambito iniziale';

  @override
  String get queryHomeScope => 'Ambito iniziale';

  @override
  String get queryIncomplete =>
      'La ricerca è incompleta. L’assenza di prove non significa che la discussione non sia mai avvenuta.';

  @override
  String get queryIncompleteShort =>
      'Non è stato possibile verificare alcune fonti.';

  @override
  String get queryInferenceUnavailable =>
      'Nessuna configurazione IA utilizzabile. Configura il modello dell’agente o il profilo predefinito della categoria, poi riprova.';

  @override
  String get queryKeepConclusions => 'Conserva le conclusioni';

  @override
  String get queryLaterTextOmitted => '[Testo successivo non mostrato]';

  @override
  String get queryMachineTranscript =>
      'Trascrizione automatica: testo salvato esatto, non verificato con l’audio.';

  @override
  String queryMemoryCount(int count) {
    return 'Conclusioni disponibili da chat precedenti: $count';
  }

  @override
  String queryMissingTranscripts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count registrazioni non avevano testo ricercabile al momento di questa risposta.',
      one: '1 registrazione non aveva testo ricercabile al momento di questa risposta.',
    );
    return '$_temp0';
  }

  @override
  String get queryNewChat => 'Nuova chat';

  @override
  String get queryNoAgent =>
      'Questo ambito richiede il suo agente abituale. Torna ai dettagli per assegnarlo.';

  @override
  String get queryNotes => 'Note';

  @override
  String get queryOpenCurrentEntry => 'Apri la voce attuale';

  @override
  String get queryOpenEntry => 'Apri voce';

  @override
  String get queryOriginalsHome =>
      'Consulta solo questa attività e le voci collegate direttamente.';

  @override
  String get queryOtherProject => 'Oltre l’ambito iniziale';

  @override
  String get queryPreparingAnswer => 'Preparazione della risposta…';

  @override
  String queryReachCategory(String category) {
    return 'La ricerca include questo ambito e $category.';
  }

  @override
  String queryReachCategoryOnly(String category) {
    return 'Cerca in $category.';
  }

  @override
  String get queryReachHome =>
      'La ricerca include solo questo ambito e le voci collegate.';

  @override
  String get queryReachUncategorized =>
      'Cerca solo in questa attività e nelle sue voci senza categoria collegate direttamente.';

  @override
  String get queryRecall =>
      'Questa risposta ha utilizzato conclusioni salvate.';

  @override
  String get queryRecordings => 'Registrazioni';

  @override
  String get queryRecordingTranscript => 'Trascrizione della registrazione';

  @override
  String get queryRenameChat => 'Rinomina chat';

  @override
  String get queryRestoreChat => 'Ripristina chat';

  @override
  String querySavedConclusion(String date) {
    return 'Conclusione salvata il $date';
  }

  @override
  String get querySavedQuote =>
      'Questa citazione salvata riflette la fonte al momento della risposta.';

  @override
  String querySavedVersion(String version) {
    return 'Versione salvata: $version';
  }

  @override
  String get querySavedVersionUnavailable =>
      'Data della versione non disponibile';

  @override
  String get querySearching => 'Consultazione delle informazioni disponibili…';

  @override
  String get querySearchScope => 'Ambito di ricerca e filtri';

  @override
  String querySourceAction(String action, String source) {
    return '$action: $source';
  }

  @override
  String get querySourceChanged => 'La fonte è cambiata';

  @override
  String get querySourceDeleted => 'Fonte eliminata';

  @override
  String get querySourceMoved => 'Fonte spostata in un’altra categoria';

  @override
  String get querySummaryBased => 'Basata sui riepiloghi';

  @override
  String get querySummaryCoverage =>
      'Questa risposta usa riepiloghi di attività o progetti. Le voci originali non sono state consultate.';

  @override
  String get querySummaryCurrent =>
      'Apri un’attività o un progetto per consultarne il riepilogo attuale. Potrebbe essere cambiato dopo questa risposta.';

  @override
  String get querySummaryIncomplete =>
      'Alcune informazioni mancano nei riepiloghi disponibili.';

  @override
  String get querySummaryOwners => 'Informazioni su questa risposta';

  @override
  String get querySurroundingLimit =>
      'Questo è l’estratto salvato, che potrebbe non includere l’intera discussione.';

  @override
  String get querySurroundingText => 'Mostra contesto';

  @override
  String get queryTranscribing =>
      'Trascrizione della tua registrazione. Il tuo fornitore potrebbe già avere l’audio.';

  @override
  String get queryUnavailable =>
      'Questo ambito non è più disponibile con le tue impostazioni di visibilità attuali.';

  @override
  String get queryUnread => 'Nuova risposta';

  @override
  String queryWelcomeCategory(String agentName) {
    return 'Chiedi a $agentName di questa categoria';
  }

  @override
  String queryWelcomeProject(String agentName) {
    return 'Chiedi a $agentName di questo progetto';
  }

  @override
  String queryWelcomeTask(String agentName) {
    return 'Chiedi a $agentName di questa attività';
  }

  @override
  String get queryWriteItNow => 'Scrivilo ora';

  @override
  String get queueCatchUpNowButton => 'Recupera ora';

  @override
  String get queueCatchUpNowDone => 'Prendere a calci — la coda sta drenando.';

  @override
  String queueCatchUpNowError(String reason) {
    return 'Il catch-up non è riuscito: $reason';
  }

  @override
  String get queueDepthCardEmpty =>
      'Queue vuoto — il lavoratore è preso in su.';

  @override
  String get queueDepthCardLoading => 'Leggere la profondità della coda...';

  @override
  String get queueDepthCardTitle => 'La coda in entrata';

  @override
  String get queueFetchAllHistoryCancel => 'Annullamento';

  @override
  String queueFetchAllHistoryCancelled(int events) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events eventi',
      one: '1 evento',
      zero: 'nessun evento',
    );
    return 'Annullato — $_temp0 recuperati finora.';
  }

  @override
  String get queueFetchAllHistoryClose => 'Chiudere';

  @override
  String get queueFetchAllHistoryDescription =>
      'Cammina tutta la storia visibile della stanza nella coda. Sicuro per annullare; un secondo run riprende da dove l\'impaginazione si è fermata.';

  @override
  String queueFetchAllHistoryDone(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pagine',
      one: '1 pagina',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pagine',
      one: '1 pagina',
    );
    String _temp2 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events eventi recuperati in $_temp0.',
      one: '1 evento recuperato in $_temp1.',
      zero: 'Nessun evento recuperato.',
    );
    return '$_temp2';
  }

  @override
  String queueFetchAllHistoryError(String reason) {
    return 'Fermata: $reason';
  }

  @override
  String get queueFetchAllHistoryErrorUnknown =>
      'Fetch si e\' fermato inaspettatamente.';

  @override
  String queueFetchAllHistoryProgress(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Pagina $pages · $events eventi recuperati',
      one: 'Pagina $pages · 1 evento recuperato',
    );
    return '$_temp0';
  }

  @override
  String get queueFetchAllHistoryTitle => 'Storie di cattura';

  @override
  String queueSkippedBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saltato',
      one: '1 saltato',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedCardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count sincronizza gli eventi che la coda ha rinunciato. Toccare la re-attempt.',
      one: '1 sincronizzazione della coda ha rinunciato. Toccare la rettiva per re-attempt.',
    );
    return '$_temp0';
  }

  @override
  String get queueSkippedCardTitle => 'Eventi sportivi';

  @override
  String get queueSkippedRetryAll => 'Riprovare gli eventi saltati';

  @override
  String queueSkippedRetryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eventi in coda per un nuovo tentativo.',
      one: '1 evento in coda per un nuovo tentativo.',
      zero: 'Nessun evento ignorato da ritentare.',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedRetryAllError(String reason) {
    return 'Nuovo tentativo non riuscito: $reason';
  }

  @override
  String get readAloudBack => 'Indietro di 15 secondi';

  @override
  String get readAloudContinue => 'Continua la lettura';

  @override
  String get readAloudFollow => 'Segui la lettura';

  @override
  String get readAloudForward => 'Avanti di 15 secondi';

  @override
  String readAloudListen(int minutes) {
    return 'Ascolta · circa $minutes min';
  }

  @override
  String get readAloudPause => 'Metti in pausa la lettura';

  @override
  String get readAloudPlayAgain => 'Riproduci di nuovo';

  @override
  String get readAloudPosition => 'Posizione di lettura';

  @override
  String readAloudSpeed(String speed) {
    return 'Velocità di lettura $speed×';
  }

  @override
  String recordingStripBackTo(String subject) {
    return 'Torna a $subject';
  }

  @override
  String get recordingStripPausedFor => 'In pausa';

  @override
  String get recordingStripPausedHere => 'In pausa qui';

  @override
  String get recordingStripRecordingFor => 'Registrazione per';

  @override
  String get recordingStripRecordingHere => 'Registrazione qui';

  @override
  String get recordingStripVoiceNote => 'Nota vocale';

  @override
  String get referenceImageContinue => 'Continua';

  @override
  String referenceImageContinueWithCount(int count) {
    return 'Continua ($count)';
  }

  @override
  String get referenceImageLoadError =>
      'Non ha caricato le immagini. Si prega di riprovare.';

  @override
  String referenceImageSelectionSubtitle(int maxImages) {
    return 'Scegli fino a $maxImages immagini per guidare lo stile visivo dell\'AI';
  }

  @override
  String get referenceImageSelectionTitle =>
      'Seleziona le immagini di riferimento';

  @override
  String get referenceImageSkip => 'Salta';

  @override
  String relationshipAboutShowAll(int count) {
    return 'Mostra tutto ($count)';
  }

  @override
  String get relationshipAboutShowLess => 'Mostra meno';

  @override
  String relationshipAboutTitle(String name) {
    return 'Su $name';
  }

  @override
  String get relationshipActionCall => 'Chiama';

  @override
  String get relationshipActionEmail => 'Email';

  @override
  String get relationshipActionFailed =>
      'Niente su questo dispositivo può aprirlo';

  @override
  String get relationshipActionMessage => 'Messaggio';

  @override
  String get relationshipAddChannelButton => 'Aggiungi recapito';

  @override
  String get relationshipAddChannelFromContacts => 'o dai contatti';

  @override
  String relationshipAddNote(String name) {
    return 'Aggiungi una nota su $name';
  }

  @override
  String get relationshipAddPhotos => 'Aggiungi foto';

  @override
  String relationshipAddToTimeline(String name) {
    return 'Aggiungi alla cronologia di $name';
  }

  @override
  String get relationshipAgentFailedBody =>
      'Il provider ha restituito un errore prima che il briefing fosse scritto. I tuoi check-in sono invariati.';

  @override
  String get relationshipAgentFailedNoModel =>
      'Nessun modello è configurato per i briefing. Scegline uno oppure aggiungine uno in Impostazioni IA.';

  @override
  String get relationshipAgentFailedPlain => 'Ultima esecuzione fallita';

  @override
  String relationshipAgentLastRunFailed(String time) {
    return 'Ultima esecuzione fallita · $time';
  }

  @override
  String relationshipAgentNoBriefingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Nessun briefing ancora. „Aggiorna ora“ ne scrive uno dai tuoi $count check-in; non vede mai numero di telefono né e-mail.',
      one: 'Nessun briefing ancora. „Aggiorna ora“ ne scrive uno dal tuo check-in; non vede mai numero di telefono né e-mail.',
      zero: 'Nessun briefing ancora. „Aggiorna ora“ ne scrive uno appena registri un check-in; non vede mai numero di telefono né e-mail.',
    );
    return '$_temp0';
  }

  @override
  String relationshipAgentNotEnrolledBody(String name) {
    return 'Attiva i promemoria per $name per avere una chat, un promemoria quando è passato un po’ di tempo e un briefing.';
  }

  @override
  String get relationshipAgentPausedBody =>
      'I briefing sono in pausa finché questa persona è inattiva o archiviata.';

  @override
  String relationshipAgentSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-in',
      one: '1 check-in',
    );
    return 'Fonti: $_temp0 · i recapiti non vengono mai inviati';
  }

  @override
  String get relationshipAgentTryAgain => 'Riprova';

  @override
  String get relationshipAgentWatching => 'Monitoraggio attivo';

  @override
  String relationshipAgentWatchingNextLook(String day) {
    return 'Monitoraggio attivo · prossimo controllo $day';
  }

  @override
  String get relationshipAgentWriting => 'Scrittura del briefing…';

  @override
  String relationshipBannerSemanticLabel(String personName) {
    return 'Banner della relazione con $personName';
  }

  @override
  String get relationshipBirthdayAdd => 'Aggiungi compleanno';

  @override
  String get relationshipBirthdayLabel => 'Compleanno';

  @override
  String get relationshipBriefingRequestFailed =>
      'Impossibile richiedere il briefing.';

  @override
  String get relationshipBriefingTitle => 'Briefing';

  @override
  String relationshipBringUpBefore(String day) {
    return 'Da affrontare prima di $day';
  }

  @override
  String relationshipCadenceEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ogni $days giorni',
      one: 'Ogni giorno',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCadenceFortnightly => 'Ogni due settimane';

  @override
  String get relationshipCadenceMonthly => 'Ogni mese';

  @override
  String get relationshipCadenceOnTrack => 'Al passo';

  @override
  String get relationshipCadencePromptLabel => 'Ogni quanto?';

  @override
  String get relationshipCadenceQuarterly => 'Ogni trimestre';

  @override
  String get relationshipCadenceWeekly => 'Ogni settimana';

  @override
  String relationshipCallConfirmTitle(String name) {
    return 'Chiamare $name?';
  }

  @override
  String get relationshipCaptureCheckIn => 'Registra come check-in';

  @override
  String relationshipCaptureDue(String day) {
    return 'Scade $day';
  }

  @override
  String relationshipCaptureFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count elementi',
      one: 'Aggiungi 1 elemento',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCaptureFileFailed =>
      'Alcuni elementi non sono stati aggiunti. Sono ancora qui.';

  @override
  String get relationshipCaptureHeard => 'Ecco cosa ho sentito';

  @override
  String get relationshipCaptureKeepVoiceNote => 'Tieni come nota vocale';

  @override
  String get relationshipCaptureKeptNoSorter =>
      'Salvata come nota vocale, con le sue parole. Nessun modello può ordinarla.';

  @override
  String get relationshipCaptureKeptNothingToFile =>
      'Salvata come nota vocale: niente da aggiungere a parte.';

  @override
  String get relationshipCaptureKeptNoTranscriber =>
      'Salvata come nota vocale. Ancora niente può trascriverla.';

  @override
  String get relationshipCaptureKeptNoWords =>
      'Salvata come nota vocale. Non è passata nessuna parola.';

  @override
  String get relationshipCaptureKeptSortFailed =>
      'Salvata come nota vocale, con le sue parole. L\'ordinamento non è riuscito: riprova più tardi con Ordina sulla sua riga.';

  @override
  String get relationshipCaptureListening => 'Ascolto…';

  @override
  String get relationshipCaptureMeeting => 'Pianifica un incontro';

  @override
  String get relationshipCaptureNoDue => 'Nessuna scadenza';

  @override
  String get relationshipCaptureNote => 'Tieni come nota';

  @override
  String relationshipCaptureNotPlaced(String name) {
    return 'La registrazione è salvata nel tuo diario, ma non è stato possibile metterla nella cronologia di $name.';
  }

  @override
  String get relationshipCaptureSorting => 'Ordino quello che hai detto…';

  @override
  String get relationshipCaptureTask => 'Aggiungi un\'attività';

  @override
  String relationshipCaptureTitle(String name) {
    return 'Parla di $name';
  }

  @override
  String relationshipCaptureUnsortedTitle(String name) {
    return 'Ordinare ciò che hai detto su $name?';
  }

  @override
  String get relationshipChatAgentName => 'Agente di briefing';

  @override
  String get relationshipChatAgentSubtitle =>
      'Conosce i tuoi contatti, non i recapiti';

  @override
  String relationshipChatAgentTitle(String name) {
    return '$name · agente di briefing';
  }

  @override
  String relationshipChatEmpty(String name) {
    return 'Inizia una conversazione con l\'agente di briefing riguardo a $name.';
  }

  @override
  String relationshipChatPlaceholder(String name) {
    return 'Parla con l\'agente riguardo a $name…';
  }

  @override
  String get relationshipChatTooltip => 'Chatta su questa persona';

  @override
  String get relationshipChatUnavailable =>
      'Nessun agente ancora: prima attiva i promemoria per questa persona.';

  @override
  String get relationshipCheckInAddComment => 'Aggiungi commento';

  @override
  String get relationshipCheckInAddPhoto => 'Foto';

  @override
  String relationshipCheckInCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commenti',
      one: '1 commento',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInEmpty =>
      'Ancora niente. Aggiungi un commento, una registrazione o una foto.';

  @override
  String get relationshipCheckInGone => 'Questo check-in non esiste più.';

  @override
  String relationshipCheckInPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String relationshipCheckInRecordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      one: '1 registrazione',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInReminderBody =>
      'Un buon momento per farsi sentire.';

  @override
  String relationshipCheckInReminderTitle(String name) {
    return 'Ti fai sentire con $name?';
  }

  @override
  String get relationshipCheckInsLabel => 'Contatti registrati';

  @override
  String relationshipCheckInTitle(String name) {
    return 'Contatto con $name';
  }

  @override
  String relationshipCheckInVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count video',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get relationshipContactLinked => 'Recapiti copiati';

  @override
  String get relationshipContactLinkFailed => 'Impossibile salvare i recapiti';

  @override
  String get relationshipContactMissing =>
      'Quel contatto non è su questo dispositivo';

  @override
  String get relationshipContactNoChanges => 'Niente di nuovo da copiare';

  @override
  String relationshipCreateTask(String name) {
    return 'Aggiungi un’attività per $name';
  }

  @override
  String get relationshipCreateTitle => 'Aggiungi persona';

  @override
  String relationshipDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni di ritardo',
      one: '1 giorno di ritardo',
    );
    return '$_temp0';
  }

  @override
  String get relationshipDeleteConfirmMessage =>
      'Verranno eliminati anche tutti i contatti registrati. L\'azione non si può annullare.';

  @override
  String relationshipDeleteConfirmTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get relationshipDeleteMenuItem => 'Elimina persona';

  @override
  String get relationshipDiscardChangesMessage =>
      'Scartare le modifiche? Niente di ciò che hai scritto è stato salvato.';

  @override
  String relationshipDueDay(String day) {
    return 'Entro $day';
  }

  @override
  String get relationshipDueToday => 'In scadenza oggi';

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
  String get relationshipEditTitle => 'Modifica persona';

  @override
  String get relationshipErrorCreateFailed =>
      'Impossibile salvare la persona. Riprova.';

  @override
  String get relationshipErrorDeleteFailed =>
      'Impossibile eliminare la persona. Riprova.';

  @override
  String get relationshipErrorLinkTaskFailed =>
      'Impossibile collegare l\'attività. Riprova.';

  @override
  String get relationshipErrorUpdateFailed =>
      'Impossibile salvare le modifiche. Riprova.';

  @override
  String get relationshipFormCategoryProfileHint =>
      'A meno che tu non scelga una configurazione IA per il suo agente, questo prepara i briefing con il profilo IA indicato da questa categoria, o con il tuo predefinito se non ne indica nessuno.';

  @override
  String get relationshipFormImportantBody =>
      'Attiva un briefing, promemoria e una chat. Le note su questa persona vanno all\'agente; i recapiti mai.';

  @override
  String relationshipFormImportantBodyNamed(String name) {
    return 'Attiva un briefing, promemoria e una chat per $name. Le note su questa persona vanno all\'agente; i recapiti mai.';
  }

  @override
  String get relationshipFormReachTitle => 'Come raggiungerli';

  @override
  String get relationshipFormWhoTitle => 'Chi';

  @override
  String get relationshipHealthNeedsAttention => 'Serve attenzione';

  @override
  String get relationshipHealthSteady => 'Stabile';

  @override
  String get relationshipHealthStrained => 'Tesa';

  @override
  String get relationshipHealthThriving => 'Fiorente';

  @override
  String get relationshipImportAction => 'Importa dai contatti';

  @override
  String relationshipImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persone aggiunte',
      one: '1 persona aggiunta',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportConfirmButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count persone',
      one: 'Aggiungi 1 persona',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportEmpty => 'Nessun contatto su questo dispositivo';

  @override
  String get relationshipImportFailed =>
      'Non è stato possibile aggiungere nessuno';

  @override
  String get relationshipImportGrantButton => 'Consenti accesso';

  @override
  String get relationshipImportImportantBody =>
      'Briefing, promemoria e una chat. Senza, non parte nulla da solo.';

  @override
  String get relationshipImportNoMatches =>
      'Nessun contatto corrisponde alla tua ricerca';

  @override
  String get relationshipImportOpenSettings => 'Apri impostazioni';

  @override
  String get relationshipImportPermissionBody =>
      'Lotti legge i tuoi contatti solo mentre questo selettore è aperto e copia solo le persone che scegli.';

  @override
  String get relationshipImportRetry => 'Riprova';

  @override
  String relationshipImportReviewButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Controlla $count',
      one: 'Controlla 1',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportReviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count persone selezionate · i recapiti restano su questo dispositivo',
      one: '1 persona selezionata · i recapiti restano su questo dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportReviewTitle => 'Prima di aggiungerle';

  @override
  String get relationshipImportSearchHint => 'Cerca contatti';

  @override
  String get relationshipImportSelectHint =>
      'Seleziona le persone che vuoi aggiungere. Nel passaggio successivo scegli per chi vuoi i promemoria.';

  @override
  String get relationshipImportSettingsBody =>
      'L’accesso ai contatti è disattivato. Attivalo nelle impostazioni di sistema per importare persone.';

  @override
  String get relationshipImportTitle => 'Aggiungi persone';

  @override
  String get relationshipImportUnsupported =>
      'L’importazione dei contatti è disponibile su telefoni e tablet. Inserisci qui i recapiti a mano.';

  @override
  String get relationshipJustAdded => 'Appena aggiunto';

  @override
  String get relationshipKnownTermsBody =>
      'Persone, animali e luoghi che nomini parlando di loro, separati da punto e virgola. I check-in dettati li scrivono così.';

  @override
  String get relationshipKnownTermsHint => 'Sam; Luna; Lisbona';

  @override
  String get relationshipKnownTermsLabel => 'Nomi ricorrenti';

  @override
  String relationshipLastSpoke(String time) {
    return 'ultimo contatto $time';
  }

  @override
  String get relationshipLinkContact => 'Collega contatto';

  @override
  String get relationshipLinkedTasksLabel => 'Attività';

  @override
  String get relationshipLogCheckIn => 'Registra un contatto';

  @override
  String relationshipMeetingDefaultTitle(String name) {
    return 'Incontro con $name';
  }

  @override
  String get relationshipMeetingSave => 'Pianifica incontro';

  @override
  String get relationshipMeetingSaveFailed =>
      'Impossibile pianificare l\'incontro.';

  @override
  String get relationshipMeetingStartsLabel => 'Inizio';

  @override
  String relationshipMeetingStartsSemantics(String time) {
    return 'Inizio: $time. Cambia';
  }

  @override
  String get relationshipMeetingTitleLabel => 'Titolo';

  @override
  String get relationshipMoreActions => 'Altre azioni';

  @override
  String get relationshipNameLabel => 'Nome';

  @override
  String get relationshipNameRequired => 'Il nome è obbligatorio';

  @override
  String relationshipNextDueOn(String day) {
    return 'Prossima scadenza $day';
  }

  @override
  String get relationshipNextMeetingLabel => 'Prossimo incontro';

  @override
  String relationshipNextTimeFromEarlier(String day) {
    return 'Dal tuo check-in di $day';
  }

  @override
  String get relationshipNicknameLabel => 'Soprannome';

  @override
  String get relationshipNoteHint =>
      'Dove vi siete conosciuti, cosa ama, un’idea regalo…';

  @override
  String get relationshipNotEnrolled => 'Senza promemoria';

  @override
  String get relationshipNotePin => 'Fissa in alto';

  @override
  String get relationshipNoteSaveFailed => 'Impossibile salvare la nota.';

  @override
  String relationshipNoteSheetTitle(String name) {
    return 'Nota su $name';
  }

  @override
  String get relationshipNotFound =>
      'Questa persona non è più nella tua lista.';

  @override
  String get relationshipPageLoadFailed =>
      'La pagina di questa persona non è stata caricata.';

  @override
  String get relationshipPayAttentionTo => 'Fai attenzione a';

  @override
  String get relationshipPhotoAddBanner => 'Aggiungi banner';

  @override
  String get relationshipPhotoAdjustCrop => 'Regola il ritaglio';

  @override
  String get relationshipPhotoBanner => 'Banner';

  @override
  String get relationshipPhotoCardTitle => 'Foto';

  @override
  String get relationshipPhotoChange => 'Cambia';

  @override
  String get relationshipPhotoChoose => 'Scegli dalla libreria';

  @override
  String get relationshipPhotoDragToReposition => 'Trascina per riposizionare';

  @override
  String get relationshipPhotoFace => 'Volto';

  @override
  String get relationshipPhotoPaste => 'Incolla';

  @override
  String get relationshipPhotoPrivacy =>
      'Solo sui tuoi dispositivi · l\'agente non la vede mai';

  @override
  String get relationshipPhotoRemove => 'Rimuovi la foto';

  @override
  String get relationshipPhotoRemoveAction => 'Rimuovi';

  @override
  String get relationshipPhotoSaveFailed => 'Impossibile salvare la foto';

  @override
  String get relationshipPhotoSectionIntro =>
      'Solo sui tuoi dispositivi · l\'agente non la vede mai · le modifiche si salvano subito';

  @override
  String relationshipPhotoSheetTitle(String name) {
    return 'Foto di $name';
  }

  @override
  String get relationshipPickerSearchHint => 'Cerca persone';

  @override
  String relationshipPlanMeeting(String name) {
    return 'Pianifica un incontro con $name';
  }

  @override
  String relationshipPostCallAskCall(String name) {
    return 'Hai raggiunto $name?';
  }

  @override
  String relationshipPostCallAskMessage(String name) {
    return 'Hai scritto a $name?';
  }

  @override
  String get relationshipPostCallDismiss => 'Non questa volta';

  @override
  String relationshipPostCallMeta(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'circa $minutes min',
      one: 'circa 1 min',
      zero: 'meno di un minuto',
    );
    return 'Inizio: $time · $_temp0';
  }

  @override
  String get relationshipPostCallYes => 'Sì, annotalo';

  @override
  String relationshipProposalAdded(String title) {
    return 'Aggiunta → $title';
  }

  @override
  String relationshipProposalEvidence(String date) {
    return 'Dal contatto del $date';
  }

  @override
  String get relationshipProposalUndoFailed =>
      'Impossibile annullare. L’attività potrebbe essere stata modificata.';

  @override
  String get relationshipReachPrivacy =>
      'Resta su questo dispositivo · mai condiviso con l\'IA';

  @override
  String get relationshipRelinkContact => 'Collega un altro contatto';

  @override
  String get relationshipReminderPausedBody =>
      'Tornerà allora, a meno che tu non registri prima un contatto.';

  @override
  String relationshipReminderPausedTitle(String time) {
    return 'Promemoria in pausa fino alle $time';
  }

  @override
  String get relationshipReminderSnoozeLonger => 'Posticipa di più';

  @override
  String get relationshipRemindersOfferTitle => 'Promemoria e briefing';

  @override
  String relationshipRemindersPillSemantics(String cadence) {
    return 'Promemoria: $cadence. Tocca per cambiare.';
  }

  @override
  String get relationshipRemindersSheetTitle => 'Promemoria';

  @override
  String get relationshipRemindersSwitchLabel =>
      'Ricordami di restare in contatto';

  @override
  String get relationshipsEmptyHint =>
      'Scrivi una riga dopo aver parlato. Lotti ti mostra con chi non parli da un po’ e, se vuoi, te lo ricorda.';

  @override
  String get relationshipsEmptyState =>
      'Aggiungi le persone a cui vuoi restare vicino.';

  @override
  String get relationshipsGroupDue => 'In scadenza';

  @override
  String get relationshipsLoadFailed =>
      'Le tue persone non sono state caricate.';

  @override
  String get relationshipSortThis => 'Ordina';

  @override
  String get relationshipsPageTitle => 'Persone';

  @override
  String relationshipsSearchNoMatch(String query) {
    return 'Nessuno corrisponde a «$query»';
  }

  @override
  String get relationshipsSelectPersonHint =>
      'Scegli una persona per vedere la sua pagina.';

  @override
  String get relationshipsSummaryDueNow => 'Da sentire ora';

  @override
  String relationshipsSummaryEnrolled(int count) {
    return '/ $count con promemoria';
  }

  @override
  String relationshipsSummaryNextDue(String name, String day) {
    return 'Prossima scadenza: $name · $day';
  }

  @override
  String get relationshipsSummaryNextDueCaption => 'Prossima';

  @override
  String get relationshipsSummaryNoneDue => 'Nessuno in scadenza';

  @override
  String relationshipsSummaryNotEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persone senza promemoria',
      one: '1 persona senza promemoria',
    );
    return '$_temp0';
  }

  @override
  String get relationshipStatusActive => 'Attiva';

  @override
  String get relationshipStatusArchived => 'Archiviata';

  @override
  String get relationshipStatusDormant => 'In pausa';

  @override
  String get relationshipStatusFieldLabel => 'Stato';

  @override
  String relationshipStatusLineAdded(String cadence) {
    return 'Appena aggiunto · $cadence';
  }

  @override
  String relationshipStatusLineAddedFirstDue(String cadence, String day) {
    return 'Appena aggiunto · $cadence · prima scadenza $day';
  }

  @override
  String get relationshipStatusLineAddedNoCadence => 'Appena aggiunto';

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
    return 'Ancora niente. Registra a voce cosa ricordare dopo aver parlato con $name, oppure aggiungi una nota, un’attività o delle foto.';
  }

  @override
  String get relationshipTimelineFilterAll => 'Tutto';

  @override
  String get relationshipTimelineFilterEmpty =>
      'Ancora niente con questo filtro.';

  @override
  String get relationshipTimelineFilterMeetings => 'Eventi';

  @override
  String get relationshipTimelineFilterNotes => 'Note';

  @override
  String get relationshipTimelineFilterPhotos => 'Foto';

  @override
  String get relationshipTimelineMeeting => 'Evento';

  @override
  String get relationshipTimelineMeetingCalledOff => 'Annullato';

  @override
  String get relationshipTimelineNote => 'Nota';

  @override
  String relationshipTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get relationshipTimelineShowAll => 'Mostra tutto';

  @override
  String get relationshipTimelineTask => 'Attività';

  @override
  String relationshipTimelineTaskDoneAt(String time) {
    return 'Fatto $time';
  }

  @override
  String relationshipTimelineTaskOverdue(String day) {
    return 'In ritardo dal $day';
  }

  @override
  String get relationshipTimelineThisWeek => 'Questa settimana';

  @override
  String get relationshipTimelineTitle => 'Cronologia';

  @override
  String get relationshipTimelineToday => 'Oggi';

  @override
  String get relationshipTimelineUpcoming => 'In arrivo';

  @override
  String get relationshipTimelineVoiceNote => 'Nota vocale';

  @override
  String get relationshipTimestampToday => 'Oggi';

  @override
  String get relationshipTimestampYesterday => 'Ieri';

  @override
  String get relationshipTryAgain => 'Riprova';

  @override
  String get relationshipTurnOnReminders => 'Attiva i promemoria';

  @override
  String get relationshipTurnRemindersOff => 'Disattiva promemoria';

  @override
  String get relationshipUpdateFromContact => 'Aggiorna dal contatto';

  @override
  String get reportTodoAddFailed =>
      'Impossibile aggiungerlo alla lista di controllo';

  @override
  String get reportTodoAddToChecklist => 'Aggiungi alla lista di controllo';

  @override
  String get reportTodoOnChecklist => 'Già nella lista di controllo';

  @override
  String get researchPromptGenerationCardTitle => 'Prompt di ricerca';

  @override
  String get saveButton => 'Salva';

  @override
  String get saveButtonLabel => 'Salva';

  @override
  String get saveFailedRetry => 'Non è stato salvato: riprova per favore.';

  @override
  String get saveLabel => 'Salva';

  @override
  String get saveShortcutTooltip => 'Salva — Ctrl+S (⌘S su Mac)';

  @override
  String get saveSuccessful => 'Salvataggio con successo';

  @override
  String get searchHint => 'Cerca...';

  @override
  String get searchRelatedByMeaningSection => 'Correlati per significato';

  @override
  String get searchTasksHint => 'Compiti di ricerca…';

  @override
  String get selectButton => 'Seleziona';

  @override
  String get selectColor => 'Seleziona un colore';

  @override
  String get selectLanguage => 'Seleziona la lingua';

  @override
  String get sessionRatingCardLabel => 'Valutazione della sessione';

  @override
  String get sessionRatingChallengeJustRight => 'Giusto';

  @override
  String get sessionRatingChallengeTooEasy => 'Troppo facile';

  @override
  String get sessionRatingChallengeTooHard => 'Troppo impegnativo';

  @override
  String get sessionRatingDifficultyLabel => 'Questo lavoro è sembrato...';

  @override
  String get sessionRatingEditButton => 'Modifica valutazione';

  @override
  String get sessionRatingEnergyQuestion => 'Quanto ti sei sentita eccitata?';

  @override
  String get sessionRatingFocusQuestion => 'Quanto eri concentrato?';

  @override
  String get sessionRatingNoteHint => 'Nota rapida (opzionale)';

  @override
  String get sessionRatingProductivityQuestion =>
      'Quanto è stato produttivo questa sessione?';

  @override
  String get sessionRatingRateAction => 'Sessione di tasso';

  @override
  String get sessionRatingSaveButton => 'Salva';

  @override
  String get sessionRatingSaveError =>
      'Non è riuscito a salvare la valutazione. Si prega di riprovare.';

  @override
  String get sessionRatingSkipButton => 'Salta';

  @override
  String get sessionRatingTitle => 'Valutare questa sessione';

  @override
  String get sessionRatingViewAction => 'Visualizza la valutazione';

  @override
  String get settingsAboutAppInformation => 'Informazioni sull\'app';

  @override
  String get settingsAboutAppTagline => 'Il tuo giornale personale';

  @override
  String get settingsAboutBuildType => 'Tipo di costruzione';

  @override
  String get settingsAboutDailyOsPersonalizationTitle =>
      'Personalizzazione di Daily OS';

  @override
  String get settingsAboutDailyOsUserNameHelper =>
      'Usato per il saluto del Daily OS e sincronizzato attraverso i dispositivi.';

  @override
  String get settingsAboutDailyOsUserNameLabel => 'Il tuo nome';

  @override
  String get settingsAboutJournalEntries => 'Pubblicazioni';

  @override
  String get settingsAboutPlatform => 'Piattaforma';

  @override
  String get settingsAboutTitle => 'Informazioni su Lotti';

  @override
  String get settingsAboutVersion => 'Versione';

  @override
  String get settingsAboutYourData => 'I tuoi dati';

  @override
  String get settingsAdvancedAboutSubtitle =>
      'Scopri di più sull\'applicazione Lotti';

  @override
  String get settingsAdvancedHealthImportSubtitle =>
      'Importare dati relativi alla salute da fonti esterne';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Eseguire le attività di manutenzione per ottimizzare le prestazioni delle applicazioni';

  @override
  String get settingsAdvancedManualLanguageSubtitle =>
      'Scegli in quale lingua aprire il Manuale Lotti';

  @override
  String get settingsAdvancedOutboxSubtitle =>
      'Gestisci gli elementi di sincronizzazione';

  @override
  String get settingsAdvancedSubtitle => 'Impostazioni e manutenzione avanzate';

  @override
  String get settingsAdvancedTitle => 'Impostazioni avanzate';

  @override
  String get settingsAgentsInstancesSubtitle => 'Agenti in esecuzione';

  @override
  String get settingsAgentsPendingWakesSubtitle =>
      'Timer di risveglio programmati';

  @override
  String get settingsAgentsSoulsSubtitle =>
      'Personaggi di agente di lunga durata';

  @override
  String get settingsAgentsTemplatesSubtitle =>
      'Analizzazioni di agente condiviso';

  @override
  String get settingsAiModelsSubtitle =>
      'Per-provider righe e funzionalità del modello';

  @override
  String get settingsAiModelsTitle => 'Modelli';

  @override
  String get settingsAiProfilesSubtitle => 'Fornitori e modelli';

  @override
  String get settingsAiProfilesTitle => 'Profili di inferenza';

  @override
  String get settingsAiProvidersSubtitle =>
      'Fornitori e chiavi di AI collegati';

  @override
  String get settingsAiProvidersTitle => 'Fornitori';

  @override
  String get settingsAiSkillsSubtitle => 'Come l\'agente scrive i documenti';

  @override
  String get settingsAiSubtitle =>
      'Configurare i fornitori di AI, i modelli e le richieste';

  @override
  String get settingsAiTitle => 'Impostazioni AI';

  @override
  String get settingsAiUsageSubtitle =>
      'Costo, energia e CO2e delle chiamate AI';

  @override
  String get settingsAiUsageTitle => 'Utilizzo e impatto';

  @override
  String get settingsBeamPageEditModelTitle => 'Modifica modello';

  @override
  String get settingsBeamPageEditProfileTitle => 'Modifica profilo';

  @override
  String get settingsCategoriesCreateTitle => 'Crea categoria';

  @override
  String get settingsCategoriesDetailsLabel => 'Modifica categoria';

  @override
  String get settingsCategoriesEmptyState => 'Nessuna categoria ancora';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Crea una categoria per organizzare le tue voci';

  @override
  String get settingsCategoriesErrorLoading =>
      'Categorie di caricamento degli errori';

  @override
  String get settingsCategoriesNameLabel => 'Nome della categoria';

  @override
  String settingsCategoriesNoMatchQuery(String query) {
    return 'Nessuna categoria corrisponde \"$query\"';
  }

  @override
  String get settingsCategoriesSearchHint => 'Cerca le categorie...';

  @override
  String get settingsCategoriesSubtitle => 'Categorie con impostazioni AI';

  @override
  String settingsCategoriesTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività',
      one: '$count attività',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTitle => 'Categorie';

  @override
  String get settingsCelebrationsChecklistDescription =>
      'Un pop e scintille quando si controlla un prodotto spento';

  @override
  String get settingsCelebrationsChecklistTitle => 'Voci della checklist';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Personalizza';

  @override
  String get settingsCelebrationsCustomizeTooltip =>
      'Personalizza questo stile';

  @override
  String get settingsCelebrationsEnabledDescription =>
      'L\'interruttore principale per il completamento fiorisce. Off nasconde ogni animazione; l\'ottica mantiene il proprio interruttore.';

  @override
  String get settingsCelebrationsEnabledTitle => 'Animazioni di celebrazione';

  @override
  String get settingsCelebrationsGroupLook => 'Aspetto';

  @override
  String get settingsCelebrationsGroupMotion => 'Motivazione';

  @override
  String get settingsCelebrationsGroupShape => 'Forma';

  @override
  String get settingsCelebrationsHabitsDescription =>
      'Glow e scintille quando si completa un\'abitudine';

  @override
  String get settingsCelebrationsHabitsTitle => 'Abitudini';

  @override
  String get settingsCelebrationsHapticsDescription =>
      'Un breve ronzio quando si finisce qualcosa — indipendente dall\'animazione.';

  @override
  String get settingsCelebrationsHapticsTitle =>
      'Feedback aptico al completamento';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Lacuna centrale';

  @override
  String get settingsCelebrationsKnobCount => 'Particelle';

  @override
  String get settingsCelebrationsKnobDescClearCenter =>
      'Spazio vuoto al centro';

  @override
  String get settingsCelebrationsKnobDescCount =>
      'Quante particelle volano fuori';

  @override
  String get settingsCelebrationsKnobDescFallout =>
      'Fino a che punto le scintille si allontanano';

  @override
  String get settingsCelebrationsKnobDescFanSpread =>
      'Larghezza del ventilatore';

  @override
  String get settingsCelebrationsKnobDescGlow => 'Forza del bagliore';

  @override
  String get settingsCelebrationsKnobDescGravity =>
      'Come cadere rapidamente le particelle';

  @override
  String get settingsCelebrationsKnobDescHalo => 'La forza dell\'alo';

  @override
  String get settingsCelebrationsKnobDescInnerRing =>
      'Dimensione dell\'anello interno';

  @override
  String get settingsCelebrationsKnobDescLaunch =>
      'Ritardo prima dell\'esplosione';

  @override
  String get settingsCelebrationsKnobDescPop => '# When they pop #';

  @override
  String get settingsCelebrationsKnobDescReach =>
      'Quanto lontano viaggiano le particelle';

  @override
  String get settingsCelebrationsKnobDescRise =>
      'Come aumentano le particelle elevate';

  @override
  String get settingsCelebrationsKnobDescSize =>
      'Quanto grande ogni particella è';

  @override
  String get settingsCelebrationsKnobDescSpeedSpread =>
      'Variazione della velocità delle particelle';

  @override
  String get settingsCelebrationsKnobDescSpin =>
      'Come si girano i pezzi veloci';

  @override
  String get settingsCelebrationsKnobDescSpread => 'Larghezza dello spray';

  @override
  String get settingsCelebrationsKnobDescSway => 'Quanti pezzi scorrono';

  @override
  String get settingsCelebrationsKnobDescSwell => 'Quanto crescono';

  @override
  String get settingsCelebrationsKnobDescTrail => 'Lunghezza di ogni sentiero';

  @override
  String get settingsCelebrationsKnobDescTwinkle =>
      'Quante particelle sfarfallio';

  @override
  String get settingsCelebrationsKnobDescUpward => 'Come si alzano forte';

  @override
  String get settingsCelebrationsKnobDescWobble => 'Quanti pezzi wobble';

  @override
  String get settingsCelebrationsKnobFallout => 'Fallimento';

  @override
  String get settingsCelebrationsKnobFanSpread => 'Diffusore del ventilatore';

  @override
  String get settingsCelebrationsKnobGlow => 'Glow.';

  @override
  String get settingsCelebrationsKnobGravity => 'Gravità';

  @override
  String get settingsCelebrationsKnobHalo => 'Halo.';

  @override
  String get settingsCelebrationsKnobInnerRing => 'Anello interno';

  @override
  String get settingsCelebrationsKnobLaunch => 'Tempo di lancio';

  @override
  String get settingsCelebrationsKnobPop => 'Punto di partenza';

  @override
  String get settingsCelebrationsKnobReach => 'Raggiungere';

  @override
  String get settingsCelebrationsKnobRise => 'Altezza del rialzo';

  @override
  String get settingsCelebrationsKnobSize => 'Dimensione';

  @override
  String get settingsCelebrationsKnobSpeedSpread => 'Variazione della velocità';

  @override
  String get settingsCelebrationsKnobSpin => 'Spingi';

  @override
  String get settingsCelebrationsKnobSpread => 'Arco di dispersione';

  @override
  String get settingsCelebrationsKnobSway => 'Oscillazione';

  @override
  String get settingsCelebrationsKnobSwell => 'Espansione';

  @override
  String get settingsCelebrationsKnobTrail => 'Lunghezza del sentiero';

  @override
  String get settingsCelebrationsKnobTwinkle => 'Doppia';

  @override
  String get settingsCelebrationsKnobUpward => 'Risalire';

  @override
  String get settingsCelebrationsKnobWobble => 'Dondolio';

  @override
  String get settingsCelebrationsPlaygroundHint =>
      'Toccare la riga evidenziata per l\'anteprima';

  @override
  String get settingsCelebrationsPlaygroundLiveNote =>
      'Cambiamenti salvare e applicare ovunque istantaneamente';

  @override
  String get settingsCelebrationsPreviewChecklistItem => 'Spuntami';

  @override
  String get settingsCelebrationsPreviewDescription =>
      'Toccare un controllo per giocare il tuo stile selezionato.';

  @override
  String get settingsCelebrationsPreviewDone => 'Fatto';

  @override
  String get settingsCelebrationsPreviewHabit => 'Abitazioni';

  @override
  String get settingsCelebrationsPreviewSample1 => 'Mattina a piedi';

  @override
  String get settingsCelebrationsPreviewSample2 => 'Termina il rapporto';

  @override
  String get settingsCelebrationsPreviewSample3 => 'Acquare le piante';

  @override
  String get settingsCelebrationsPreviewTitle => 'Provalo';

  @override
  String get settingsCelebrationsReplay => 'Riproduci';

  @override
  String get settingsCelebrationsResetToast =>
      'Ripristino stile per impostazione predefinita';

  @override
  String get settingsCelebrationsResetToDefault => 'Ripristino di default';

  @override
  String get settingsCelebrationsResetUndo => 'Annulla';

  @override
  String get settingsCelebrationsSectionDescription =>
      'Suona un fiore quando finisci qualcosa. Interruttore uno spegnimento mantiene il completamento e il suo haptico — basta saltare l\'animazione.';

  @override
  String get settingsCelebrationsSectionTitle =>
      'Celebrazioni di completamento';

  @override
  String get settingsCelebrationsStyleDescription =>
      'Toccare una carta per visualizzare in anteprima uno stile di celebrazione e renderlo tuo.';

  @override
  String get settingsCelebrationsStyleTitle => 'Stile';

  @override
  String get settingsCelebrationsSubtitle => 'Celebrazioni di completamento';

  @override
  String get settingsCelebrationsTasksDescription =>
      'Bagliori e scintille quando un\'attività viene completata';

  @override
  String get settingsCelebrationsTasksTitle => 'Attività';

  @override
  String get settingsCelebrationsTitle => 'Animazioni';

  @override
  String get settingsCelebrationsVariantBubbles => 'Bolle';

  @override
  String get settingsCelebrationsVariantCombine => 'Combina due';

  @override
  String get settingsCelebrationsVariantCombineDescription =>
      'Due stili casuali, stratificato, ogni volta';

  @override
  String get settingsCelebrationsVariantConfetti => 'Coriandoli';

  @override
  String get settingsCelebrationsVariantEmbers => 'Legname';

  @override
  String get settingsCelebrationsVariantFireworks => 'Fuochi d\'artificio';

  @override
  String get settingsCelebrationsVariantRandom => 'Casuale';

  @override
  String get settingsCelebrationsVariantRandomDescription =>
      'Uno stile fresco ad ogni completamento';

  @override
  String get settingsCelebrationsVariantSparks => 'Scintille';

  @override
  String get settingsCompanionSubtitle => 'Aspetto, voce e personalità';

  @override
  String get settingsCompanionTitle => 'Compagno';

  @override
  String get settingsConflictsTitle => 'Conflitti di sincronizzazione';

  @override
  String get settingsDashboardDetailsLabel => 'Modifica cruscotto';

  @override
  String get settingsDashboardSaveLabel => 'Salva';

  @override
  String get settingsDashboardsCreateTitle => 'Crea cruscotto';

  @override
  String get settingsDashboardsEmptyState => 'Nessuna dashboard ancora';

  @override
  String get settingsDashboardsEmptyStateHint =>
      'Tocca il tasto + per creare il tuo primo cruscotto.';

  @override
  String get settingsDashboardsErrorLoading =>
      'Cruscotti di caricamento degli errori';

  @override
  String settingsDashboardsNoMatchQuery(String query) {
    return 'Nessun cruscotto corrisponde a \"$query\"';
  }

  @override
  String get settingsDashboardsSearchHint => 'Cerca cruscotti...';

  @override
  String get settingsDashboardsSubtitle =>
      'Personalizza le tue viste sul cruscotto';

  @override
  String get settingsDashboardsTitle => 'Pannelli';

  @override
  String settingsDefinitionCreatedAt(String timestamp) {
    return 'Data di creazione: $timestamp';
  }

  @override
  String get settingsDefinitionsSubtitle =>
      'Abitudini, categorie, etichette, cruscotti e misurabili';

  @override
  String get settingsDefinitionsTitle => 'Definizioni';

  @override
  String settingsDefinitionUpdatedAt(String timestamp) {
    return 'Ultima modifica: $timestamp';
  }

  @override
  String get settingsFlagsEmptySearch =>
      'Nessuna bandiera corrisponde alla tua ricerca';

  @override
  String get settingsFlagsEmptySearchSectionsHint =>
      'Cerchi Abitudini, Progetti o Daily OS? Si trovano in Impostazioni → Sezioni.';

  @override
  String get settingsFlagsGroupAdvanced => 'AVANZATE E SPERIMENTALI';

  @override
  String get settingsFlagsGroupPreferences => 'PREFERENZE';

  @override
  String get settingsFlagsSearchHint => 'Cerca flag';

  @override
  String get settingsFlagsSubtitle =>
      'Configurare bandiere e opzioni di funzionalità';

  @override
  String get settingsFlagsTitle => 'Flag di configurazione';

  @override
  String get settingsGitHubSubtitle =>
      'Il tuo token per collegare pull request alle attività';

  @override
  String get settingsGitHubTitle => 'GitHub';

  @override
  String get settingsHabitsCreateTitle => 'Crea abitudine';

  @override
  String get settingsHabitsDeleteTooltip => 'Eliminare l\'abitudine';

  @override
  String get settingsHabitsDescriptionLabel => 'Descrizione (opzionale)';

  @override
  String get settingsHabitsEmptyState => 'Non ci sono ancora abitudini';

  @override
  String get settingsHabitsEmptyStateHint =>
      'Tocca il tasto + per creare la tua prima abitudine.';

  @override
  String get settingsHabitsErrorLoading =>
      'Le abitudini di caricamento degli errori';

  @override
  String get settingsHabitsNameLabel => 'Nome dell\'abitudine';

  @override
  String settingsHabitsNoMatchQuery(String query) {
    return 'Nessuna abitudine corrisponde a \"$query\"';
  }

  @override
  String get settingsHabitsPrivateLabel => 'Privato:';

  @override
  String get settingsHabitsSaveLabel => 'Salva';

  @override
  String get settingsHabitsSearchHint => 'Le abitudini di ricerca...';

  @override
  String get settingsHabitsSubtitle => 'Gestisci le tue abitudini e routine';

  @override
  String get settingsHabitsTitle => 'Abitudini';

  @override
  String get settingsHealthImportAccessHint =>
      'Non è stato possibile leggere alcuni dati. Se hai disattivato l’accesso di Lotti nelle impostazioni di privacy Salute del tuo dispositivo, Lotti non può richiederlo di nuovo: riattivalo lì.';

  @override
  String get settingsHealthImportActivity => 'Attività';

  @override
  String get settingsHealthImportActivityDescription =>
      'Passi, piani saliti e distanza percorsa';

  @override
  String get settingsHealthImportAll => 'Importa tutto';

  @override
  String get settingsHealthImportBloodPressure => 'Pressione sanguigna';

  @override
  String get settingsHealthImportBloodPressureDescription =>
      'Valori sistolici e diastolici';

  @override
  String get settingsHealthImportBodyMeasurement => 'Misure corporee';

  @override
  String get settingsHealthImportBodyMeasurementDescription =>
      'Peso, massa grassa, BMI e altezza';

  @override
  String get settingsHealthImportDataSectionTitle => 'Dati da importare';

  @override
  String get settingsHealthImportFromDate => 'Iniziare';

  @override
  String get settingsHealthImportHeartRate => 'Frequenza cardiaca';

  @override
  String get settingsHealthImportHeartRateDescription =>
      'A riposo, in movimento e variabilità';

  @override
  String get settingsHealthImportOpenSettings => 'Apri impostazioni';

  @override
  String settingsHealthImportQuickRange(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ultimi $days giorni',
      one: 'Ultimo giorno',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportRangeSectionTitle => 'Periodo';

  @override
  String get settingsHealthImportSleep => 'Sonno';

  @override
  String get settingsHealthImportSleepDescription =>
      'Tempo a letto e fasi del sonno';

  @override
  String get settingsHealthImportStatusFailed =>
      'Importazione non riuscita — controlla i log';

  @override
  String settingsHealthImportStatusImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dati importati',
      one: '1 dato importato',
      zero: 'Nessun nuovo dato',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportStatusNoDataOrAccess =>
      'Nessun dato — controlla l’accesso di Lotti nella tua app Salute';

  @override
  String get settingsHealthImportStatusPermissionDenied =>
      'Accesso negato — autorizza Lotti nella tua app Salute';

  @override
  String get settingsHealthImportStatusRunning => 'Importazione…';

  @override
  String get settingsHealthImportStatusUnsupportedType =>
      'Questo tipo di dati non è più supportato';

  @override
  String get settingsHealthImportSubtitle =>
      'Importa da Apple Salute o Health Connect';

  @override
  String get settingsHealthImportTitle => 'Importazione dati salute';

  @override
  String get settingsHealthImportToDate => 'Fine';

  @override
  String get settingsHealthImportUnavailable =>
      'I dati sulla salute sono disponibili solo su iOS e Android';

  @override
  String get settingsHealthImportWorkout => 'Allenamenti';

  @override
  String get settingsHealthImportWorkoutDescription =>
      'Allenamenti con distanza ed energia consumata';

  @override
  String get settingsKeyboardShortcutsSubtitle =>
      'Imparare le combinazioni di tastiera per la navigazione desktop più veloce e la modifica';

  @override
  String get settingsKeyboardShortcutsTitle => 'Tasti di scelta rapida';

  @override
  String get settingsLabelsCategoriesAdd => 'Aggiungi la categoria';

  @override
  String get settingsLabelsCategoriesHeading => 'Categorie applicabili';

  @override
  String get settingsLabelsCategoriesNone => 'Riguarda tutte le categorie';

  @override
  String get settingsLabelsCategoriesRemoveTooltip => 'Rimuovi';

  @override
  String get settingsLabelsColorHeading => 'Colore';

  @override
  String get settingsLabelsColorSubheading => 'Preimpostazioni rapide';

  @override
  String get settingsLabelsCreateTitle => 'Crea etichetta';

  @override
  String get settingsLabelsDeleteConfirmAction => 'Cancella';

  @override
  String settingsLabelsDeleteConfirmMessage(Object labelName) {
    return 'Sei sicuro di voler eliminare \"$labelName\"? Compiti con questa etichetta perderanno l\'assegnazione.';
  }

  @override
  String get settingsLabelsDeleteConfirmTitle => 'Elimina l\'etichetta';

  @override
  String settingsLabelsDeleteSuccess(Object labelName) {
    return 'Etichetta \"$labelName\" cancellato';
  }

  @override
  String get settingsLabelsDescriptionHint =>
      'Spiegare quando applicare questa etichetta';

  @override
  String get settingsLabelsDescriptionLabel => 'Descrizione (opzionale)';

  @override
  String get settingsLabelsEditTitle => 'Modifica dell\'etichetta';

  @override
  String get settingsLabelsEmptyState => 'Ancora nessuna etichetta';

  @override
  String get settingsLabelsEmptyStateHint =>
      'Tocca il tasto + per creare la tua prima etichetta.';

  @override
  String get settingsLabelsErrorLoading => 'Etichette non caricate';

  @override
  String get settingsLabelsNameHint => 'Bug, Blocco di rilascio, Sync...';

  @override
  String get settingsLabelsNameLabel => 'Nome dell\'etichetta';

  @override
  String settingsLabelsNoMatchCreate(String query) {
    return 'Crea l\'etichetta \"$query\"';
  }

  @override
  String settingsLabelsNoMatchQuery(String query) {
    return 'Nessuna etichetta corrisponde a \"$query\"';
  }

  @override
  String get settingsLabelsPrivateDescription =>
      'Solo visibile quando vengono mostrate le voci private';

  @override
  String get settingsLabelsPrivateTitle => 'Privato';

  @override
  String get settingsLabelsSearchHint => 'Etichette di ricerca...';

  @override
  String get settingsLabelsSubtitle =>
      'Organizzare le attività con le etichette colorate';

  @override
  String get settingsLabelsTitle => 'Etichette';

  @override
  String settingsLabelsUsageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività',
      one: '1 attività',
    );
    return '$_temp0';
  }

  @override
  String get settingsLoggingDomainsSubtitle =>
      'Controllo che i domini scrivono al log';

  @override
  String get settingsLoggingDomainsTitle => 'Domini di logging';

  @override
  String get settingsLoggingGlobalToggle => 'Abilita la registrazione';

  @override
  String get settingsLoggingGlobalToggleSubtitle =>
      'Interruttore master per tutti i log';

  @override
  String get settingsLoggingSlowQueries => 'Query lente del database';

  @override
  String get settingsLoggingSlowQueriesSubtitle =>
      'Scrive domande lente a slow_queries-YYYY-MM-DD.log';

  @override
  String get settingsMaintenanceOnboardingAnimationGallerySubtitle =>
      'Confronta le animazioni di benvenuto + collega la pagina dal vivo (debug)';

  @override
  String get settingsMaintenanceOnboardingAnimationGalleryTitle =>
      'Galleria di animazione onboarding';

  @override
  String get settingsMaintenanceOnboardingWelcomeSubtitle =>
      'Anteprima il benvenuto FTUE + le piastrelle del fornitore (debug)';

  @override
  String get settingsMaintenanceOnboardingWelcomeTitle =>
      'Mostra il benvenuto dell\'onboarding';

  @override
  String get settingsMaintenanceTitle => 'Manutenzione';

  @override
  String get settingsManualLanguageCzechTitle => 'Ceco';

  @override
  String get settingsManualLanguageDanishTitle => 'Danese';

  @override
  String get settingsManualLanguageDutchTitle => 'Olandese';

  @override
  String get settingsManualLanguageEnglishTitle => 'Inglese';

  @override
  String get settingsManualLanguageFollowSystemSubtitle =>
      'Usa la lingua del dispositivo in Lotti e nel Manuale quando è supportata; altrimenti usa l’inglese.';

  @override
  String get settingsManualLanguageFollowSystemTitle => 'Segui il sistema';

  @override
  String get settingsManualLanguageFrenchTitle => 'Francese';

  @override
  String get settingsManualLanguageGermanTitle => 'Tedesco';

  @override
  String get settingsManualLanguageItalianTitle => 'Italiano';

  @override
  String get settingsManualLanguagePortugueseTitle => 'Portoghese';

  @override
  String get settingsManualLanguageRomanianTitle => 'Rumeno';

  @override
  String get settingsManualLanguageSpanishTitle => 'Spagnolo';

  @override
  String get settingsManualLanguageSwedishTitle => 'Svedese';

  @override
  String get settingsManualLanguageTitle => 'Lingua';

  @override
  String get settingsMatrixAcceptVerificationLabel =>
      'Altro dispositivo mostra emoji, continuare';

  @override
  String get settingsMatrixCancel => 'Annullamento';

  @override
  String get settingsMatrixContinueVerificationLabel =>
      'Accetti su altri dispositivi per continuare';

  @override
  String get settingsMatrixDiagnosticCopied =>
      'Informazioni diagnostiche copiate a clipboard';

  @override
  String get settingsMatrixDiagnosticCopyButton => 'Copia a Appunti';

  @override
  String get settingsMatrixDiagnosticDialogTitle =>
      'Informazioni diagnostiche di Sync';

  @override
  String get settingsMatrixDiagnosticShowButton => 'Dettagli tecnici';

  @override
  String get settingsMatrixLastUpdated => 'Ultimo aggiornamento:';

  @override
  String get settingsMatrixMaintenanceSubtitle =>
      'Manutenzione e ripristino Matrix';

  @override
  String get settingsMatrixMaintenanceTitle => 'Manutenzione';

  @override
  String get settingsMatrixMetrics => 'Sincronizzazioni';

  @override
  String get settingsMatrixNextPage => 'Pagina successiva';

  @override
  String get settingsMatrixPreviousPage => 'Pagina precedente';

  @override
  String get settingsMatrixSentMessagesLabel => 'Messaggi inviati:';

  @override
  String settingsMatrixSentMessageType(String eventType) {
    return 'Inviato ($eventType)';
  }

  @override
  String get settingsMatrixStartVerificationLabel => 'Avviare la verifica';

  @override
  String get settingsMatrixStatsTitle => 'Statistiche Matrix';

  @override
  String get settingsMatrixTitle => 'Impostazioni di sincronizzazione';

  @override
  String get settingsMatrixVerificationCancelledLabel =>
      'Cancellato su altro dispositivo...';

  @override
  String get settingsMatrixVerificationSuccessConfirm => 'Capito';

  @override
  String get settingsMatrixVerifyLabel => 'Verifica';

  @override
  String get settingsMeasurableAggregationHelper =>
      'Come le voci di un giorno si combinano sui grafici';

  @override
  String get settingsMeasurableAggregationLabel =>
      'Tipo di aggregazione predefinito';

  @override
  String get settingsMeasurableChoiceAdd => 'Aggiungi scelta';

  @override
  String settingsMeasurableChoiceArchive(String title) {
    return 'Archivia $title';
  }

  @override
  String get settingsMeasurableChoiceNameHint => 'Nome della scelta';

  @override
  String get settingsMeasurableChoiceNameRequired =>
      'Dai un nome a questa scelta';

  @override
  String settingsMeasurableChoiceReorder(String title) {
    return 'Sposta $title';
  }

  @override
  String settingsMeasurableChoiceRestore(String title) {
    return 'Ripristina $title';
  }

  @override
  String get settingsMeasurableChoicesArchivedDescription =>
      'Nascoste durante la registrazione; le voci che le hanno usate mostrano ancora il loro nome.';

  @override
  String get settingsMeasurableChoicesArchivedTitle => 'Scelte archiviate';

  @override
  String get settingsMeasurableChoicesDescription =>
      'Quando registri ne scegli una. Puoi rinominarle o riordinarle quando vuoi: le voci già registrate mantengono la loro scelta.';

  @override
  String get settingsMeasurableChoicesRequired => 'Aggiungi almeno una scelta';

  @override
  String get settingsMeasurableChoicesTitle => 'Scelte';

  @override
  String get settingsMeasurableDeleteTooltip => 'Eliminare il tipo misurabile';

  @override
  String get settingsMeasurableDescriptionLabel => 'Descrizione (opzionale)';

  @override
  String get settingsMeasurableDetailsLabel => 'Modificare misurabile';

  @override
  String get settingsMeasurableNameLabel => 'Nome misurabile';

  @override
  String get settingsMeasurablePrivateLabel => 'Privato:';

  @override
  String get settingsMeasurableSaveLabel => 'Salva';

  @override
  String get settingsMeasurablesCreateTitle => 'Creare misurabili';

  @override
  String get settingsMeasurablesEmptyState => 'Non ancora misurabili';

  @override
  String get settingsMeasurablesEmptyStateHint =>
      'I misurabili sono valori di cui tieni traccia nel tempo — peso, acqua, passi, oppure una scelta come quanto ti senti riposato.';

  @override
  String get settingsMeasurablesErrorLoading => 'Caricamento errori misurabili';

  @override
  String settingsMeasurablesNoMatchQuery(String query) {
    return 'Nessuna corrispondenza misurabile \"$query\"';
  }

  @override
  String get settingsMeasurablesSearchHint => 'Cerca i misurabili...';

  @override
  String get settingsMeasurablesSubtitle =>
      'Configurare tipi di dati misurabili';

  @override
  String get settingsMeasurablesTitle => 'Misurabili';

  @override
  String get settingsMeasurableUnitLabel => 'Abbreviazione unità (opzionale)';

  @override
  String get settingsMeasurableValueKindChoice => 'Scelta';

  @override
  String get settingsMeasurableValueKindHelper =>
      'Un numero con unità, oppure una delle scelte che definisci';

  @override
  String get settingsMeasurableValueKindLabel => 'Registrato come';

  @override
  String get settingsMeasurableValueKindNumber => 'Numero';

  @override
  String get settingsNotificationsAgentCopyDescription =>
      'Un avviso su un obiettivo o un contatto usa le parole del banner dell’agente invece di una riga fissa. Può citare dettagli e compare nella schermata di blocco.';

  @override
  String get settingsNotificationsAgentCopyTitle =>
      'Avvisi con le parole dell’agente';

  @override
  String get settingsNotificationsAllowTitle => 'Consenti le notifiche';

  @override
  String get settingsNotificationsBadgeDescription =>
      'Mostra sull’icona dell’app quante attività sono in corso.';

  @override
  String get settingsNotificationsBadgeTitle =>
      'Numero di attività sull’icona dell’app';

  @override
  String get settingsNotificationsCheckInRemindersDescription =>
      'Quando è ora di farti sentire con qualcuno.';

  @override
  String get settingsNotificationsCheckInRemindersTitle =>
      'Promemoria di contatto';

  @override
  String get settingsNotificationsExplanation =>
      'Gli avvisi arrivano tramite le notifiche del tuo dispositivo. Scegli cosa merita una notifica. Tutto, tranne i promemoria delle abitudini, resta anche nella campanella di Lotti.';

  @override
  String get settingsNotificationsGoalAlertsDescription =>
      'Quando un obiettivo esce dai binari.';

  @override
  String get settingsNotificationsGoalAlertsTitle => 'Avvisi sugli obiettivi';

  @override
  String get settingsNotificationsHabitAutoCompletionsDescription =>
      'Quando Lotti spunta un’abitudine per te a partire dai tuoi dati.';

  @override
  String get settingsNotificationsHabitAutoCompletionsTitle =>
      'Abitudini spuntate in automatico';

  @override
  String get settingsNotificationsHabitRemindersDescription =>
      'All’ora che hai impostato su un’abitudine.';

  @override
  String get settingsNotificationsHabitRemindersTitle =>
      'Promemoria delle abitudini';

  @override
  String get settingsNotificationsKindsHeading => 'Avvisami per';

  @override
  String get settingsNotificationsKindsNote =>
      'Disattivare un tipo ferma solo i suoi avvisi. Le sue voci restano nella campanella, tranne i promemoria delle abitudini, che lì non hanno una voce.';

  @override
  String get settingsNotificationsSubtitle =>
      'Quali avvisi ti arrivano come notifica';

  @override
  String get settingsNotificationsSyncConflictsDescription =>
      'Quando una voce è stata modificata su due dispositivi e va controllata.';

  @override
  String get settingsNotificationsSyncConflictsTitle =>
      'Conflitti di sincronizzazione';

  @override
  String get settingsNotificationsTaskSuggestionsDescription =>
      'Quando un agente ha suggerimenti su un’attività o un’attività è in ritardo.';

  @override
  String get settingsNotificationsTaskSuggestionsTitle =>
      'Suggerimenti sulle attività';

  @override
  String get settingsNotificationsTitle => 'Notifiche';

  @override
  String get settingsNotificationsWordingHeading => 'Formulazione';

  @override
  String get settingsOnboardingActionSubtitle =>
      'Riaprire il flusso di benvenuto — collegare il cervello AI e creare un compito';

  @override
  String get settingsOnboardingMetricsSubtitle =>
      'Imbuto FTUE — installazione, attivazione, ritenzione (debug)';

  @override
  String get settingsOnboardingMetricsTitle => 'Metriche dell\'onboarding';

  @override
  String get settingsOnboardingReplayTitle => 'Rivedi l\'onboarding';

  @override
  String get settingsOnboardingStartTitle => 'Avvia l\'onboarding';

  @override
  String get settingsOnboardingStatusActivated =>
      'Hai creato il tuo primo compito AI';

  @override
  String get settingsOnboardingStatusLoading => 'Caricamento...';

  @override
  String get settingsOnboardingStatusNotActivated => 'Non ancora iniziato';

  @override
  String get settingsOnboardingStatusTitle => 'Stato';

  @override
  String get settingsOnboardingSubtitle =>
      'Riproduci il flusso di benvenuto in qualsiasi momento';

  @override
  String get settingsOnboardingTestResetConfirm => 'Ripristino';

  @override
  String get settingsOnboardingTestResetConfirmQuestion =>
      'Cancellare la cronologia dei suggerimenti e le metriche dell\'onboarding? I piani di Daily OS esistenti restano, quindi usa un profilo pulito per provare l\'intera introduzione di Daily OS.';

  @override
  String get settingsOnboardingTestResetSubtitle =>
      'Cancella cronologia e metriche del prompt; i piani operativi giornalieri esistenti rimangono (debug)';

  @override
  String get settingsOnboardingTestResetTitle =>
      'Reimposta lo stato di test dell\'onboarding';

  @override
  String get settingsOnboardingTitle => 'Onboarding';

  @override
  String get settingsOptionsTitle => 'Opzioni';

  @override
  String get settingsPreferencesSubtitle =>
      'Tema, animazioni, notifiche, voce e scorciatoie';

  @override
  String get settingsPreferencesTitle => 'Preferenze';

  @override
  String get settingsResetGeminiConfirm => 'Ripristino';

  @override
  String get settingsResetGeminiConfirmQuestion =>
      'Questo mostrerà la finestra di dialogo di configurazione Gemini.';

  @override
  String get settingsResetGeminiSubtitle =>
      'Mostra di nuovo la finestra di dialogo di configurazione Gemini AI';

  @override
  String get settingsResetGeminiTitle =>
      'Reimposta finestra di configurazione Gemini';

  @override
  String get settingsResetHintsConfirm => 'Conferma';

  @override
  String get settingsResetHintsConfirmQuestion =>
      'Ripristinare i suggerimenti in-app visualizzati attraverso l\'app?';

  @override
  String settingsResetHintsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reimpostati $count suggerimenti',
      one: 'Reimpostato un suggerimento',
      zero: 'Reimpostati zero suggerimenti',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetHintsSubtitle =>
      'Cancella i suggerimenti una tantum e quelli dell\'onboarding';

  @override
  String get settingsResetHintsTitle => 'Reimposta suggerimenti nell\'app';

  @override
  String get settingsSaveFailedToast =>
      'Non è stato possibile salvare le tue modifiche';

  @override
  String get settingsSectionsIntro =>
      'Ogni sezione che attivi ottiene il proprio posto nella navigazione. Disattivarla la nasconde soltanto: niente di ciò che hai registrato viene eliminato.';

  @override
  String get settingsSectionsSubtitle => 'Scegli quali parti di Lotti usi';

  @override
  String get settingsSectionsTitle => 'Sezioni';

  @override
  String get settingsSpeechDictionaryAllCategories => 'Tutte le categorie';

  @override
  String get settingsSpeechDictionaryCategoriesChoose => 'Scegli categorie';

  @override
  String get settingsSpeechDictionaryCategoriesDescription =>
      'Usa questo termine solo per le registrazioni di queste categorie, così il gergo non finisce in trascrizioni estranee. Senza selezione vale ovunque.';

  @override
  String get settingsSpeechDictionaryCategoriesHeading => 'Categorie';

  @override
  String get settingsSpeechDictionaryCreateTitle => 'Aggiungi termine';

  @override
  String settingsSpeechDictionaryDeleteConfirmMessage(String term) {
    return '«$term» non verrà più usato per correggere le trascrizioni.';
  }

  @override
  String get settingsSpeechDictionaryDeleteConfirmTitle => 'Elimina termine';

  @override
  String settingsSpeechDictionaryDeleteSuccess(String term) {
    return 'Termine «$term» eliminato';
  }

  @override
  String get settingsSpeechDictionaryEditTitle => 'Modifica termine';

  @override
  String get settingsSpeechDictionaryEmptyState => 'Ancora nessun termine';

  @override
  String get settingsSpeechDictionaryEmptyStateHint =>
      'Aggiungi nomi, luoghi e gergo che il riconoscimento vocale scrive male.';

  @override
  String get settingsSpeechDictionaryErrorEmpty => 'Inserisci un termine';

  @override
  String get settingsSpeechDictionaryErrorLoading =>
      'Impossibile caricare il dizionario';

  @override
  String get settingsSpeechDictionaryMisheardDescription =>
      'Grafie con cui questo termine esce spesso, separate da punto e virgola. Aiutano la fase di correzione a riconoscerlo, che decide comunque in base al contesto.';

  @override
  String get settingsSpeechDictionaryMisheardHeading => 'Frainteso come';

  @override
  String get settingsSpeechDictionaryMisheardHint =>
      'Cuban Eddies; Cooper Netties';

  @override
  String settingsSpeechDictionaryNoMatchCreate(String query) {
    return 'Aggiungi «$query»';
  }

  @override
  String settingsSpeechDictionaryNoMatchQuery(String query) {
    return 'Nessun termine corrisponde a «$query»';
  }

  @override
  String get settingsSpeechDictionarySearchHint => 'Cerca termini…';

  @override
  String get settingsSpeechDictionarySubtitle =>
      'Nomi, luoghi e gergo per la trascrizione';

  @override
  String get settingsSpeechDictionaryTermHint => 'Kubernetes';

  @override
  String get settingsSpeechDictionaryTermLabel => 'Termine';

  @override
  String get settingsSpeechDictionaryTitle => 'Dizionario vocale';

  @override
  String get settingsSpeechSubtitle => 'Voce e lettura aloud';

  @override
  String get settingsSpeechTitle => 'Voce';

  @override
  String get settingsSyncConflictsSubtitle =>
      'Risolvi i conflitti di sincronizzazione';

  @override
  String get settingsSyncNodeProfileCapabilitiesEmpty =>
      'Nessuno rilevato — auto-trigger dell\'inferenza audio sincronizzata non si rivolgerà a questo dispositivo.';

  @override
  String get settingsSyncNodeProfileCapabilitiesLabel => 'Capacità AI rilevate';

  @override
  String get settingsSyncNodeProfileCapabilityOllamaLlm => 'Ollama LLM';

  @override
  String get settingsSyncNodeProfileCapabilityOmlxLlm => 'oMLX LLM';

  @override
  String get settingsSyncNodeProfileCapabilityVoxtral => 'Voxtral (locale)';

  @override
  String get settingsSyncNodeProfileCapabilityWhisper => 'Whisper (locale)';

  @override
  String get settingsSyncNodeProfileDisplayNameHelper =>
      'Visibile agli altri dispositivi quando si sceglie quale per spillare un profilo a.';

  @override
  String get settingsSyncNodeProfileDisplayNameLabel =>
      'Nome visualizzato del dispositivo';

  @override
  String get settingsSyncNodeProfileKnownNodesEmpty =>
      'Nessun altro dispositivo ha ancora pubblicato un profilo.';

  @override
  String get settingsSyncNodeProfileKnownNodesTitle =>
      'Dispositivi di sincronizzazione noti';

  @override
  String get settingsSyncNodeProfileSaveButton => 'Salva';

  @override
  String get settingsSyncNodeProfileSubtitle =>
      'Nome e capacità del dispositivo';

  @override
  String get settingsSyncNodeProfileTitle => 'Questo dispositivo';

  @override
  String get settingsSyncOutboxTitle => 'Posta in uscita';

  @override
  String get settingsSyncStatsSubtitle =>
      'Ispezione delle metriche di sincronizzazione';

  @override
  String get settingsSyncSubtitle =>
      'Configurare le statistiche di sincronizzazione e visualizzazione';

  @override
  String get settingsSystemHealthSubtitle =>
      'Analizza i log recenti e copia un report condivisibile';

  @override
  String get settingsSystemHealthTitle => 'Stato del sistema';

  @override
  String get settingsThemingAutomatic => 'Automatico';

  @override
  String get settingsThemingDark => 'Aspetto scuro';

  @override
  String get settingsThemingLight => 'Aspetto chiaro';

  @override
  String get settingsThemingSubtitle =>
      'Personalizza l\'aspetto dell\'app e i temi';

  @override
  String get settingsThemingTitle => 'Tema';

  @override
  String get settingsTreeCategoryEmptyBody =>
      'Scegli un sub-setting a sinistra.';

  @override
  String get settingsTreeEmptyStateBody =>
      'Scegli una sezione a sinistra per iniziare.';

  @override
  String get settingsTreeResizeHandleLabel =>
      'Ridimensionare l\'albero impostazioni';

  @override
  String get settingsTreeRootCrumb => 'Impostazioni';

  @override
  String get settingsWhatsNewSubtitle =>
      'Visualizza gli ultimi aggiornamenti e le funzionalità';

  @override
  String get settingsWhatsNewTitle => 'Novità';

  @override
  String get settingsYearInSpaceSubtitle => 'Vola nel tuo ultimo anno in 3D';

  @override
  String get sherpaAllFamilies => 'Tutte le famiglie';

  @override
  String sherpaCatalogMatches(int count, int total) {
    return '$count di $total modelli';
  }

  @override
  String sherpaDeleteModel(String model) {
    return 'Rimuovi $model da questo dispositivo';
  }

  @override
  String get sherpaDownloadAction => 'Scarica';

  @override
  String sherpaDownloadModel(String model) {
    return 'Scarica $model';
  }

  @override
  String get sherpaInstalledModelsTitle => 'Modelli installati';

  @override
  String get sherpaInstallingModel => 'Installazione del modello';

  @override
  String get sherpaLanguageCantonese => 'Cantonese';

  @override
  String get sherpaModelCatalogTitle => 'Catalogo dei modelli';

  @override
  String get sherpaModelConfigurationError =>
      'Il modello è stato scaricato, ma non è stato possibile salvare la sua configurazione.';

  @override
  String get sherpaModelError =>
      'Operazione sul modello non riuscita. Riprova.';

  @override
  String get sherpaModelFamily => 'Famiglia di modelli';

  @override
  String get sherpaModelInstalled => 'Scaricato';

  @override
  String get sherpaModelNotInstalled =>
      'Scarica un modello su questo dispositivo';

  @override
  String sherpaModelSizeGB(String size) {
    return '$size GB · Multilingue';
  }

  @override
  String sherpaModelSizeMB(String size) {
    return '$size MB · Multilingue';
  }

  @override
  String get sherpaProviderDescription =>
      'Trascrivi su questo dispositivo senza un server. Scarica un modello, poi selezionalo nel tuo profilo di inferenza.';

  @override
  String get sidebarActiveSectionTitle => 'Attività';

  @override
  String get sidebarActivityCollapseTooltip => 'Comprimi attività';

  @override
  String get sidebarActivityExpandTooltip => 'Espandi attività';

  @override
  String get sidebarAudioRecordingStatusLabel => 'Registrazione';

  @override
  String get sidebarRunningTimerLabel => 'Timer in corso';

  @override
  String get sidebarRunningTimerStopTooltip => 'Ferma il timer';

  @override
  String get sidebarTimerStatusLabel => 'Cronometro';

  @override
  String get sidebarToggleCollapseLabel => 'Comprimi barra laterale';

  @override
  String get sidebarToggleExpandLabel => 'Espandi barra laterale';

  @override
  String sidebarWakesActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attivi',
      one: '1 attivo',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesCancelTooltip => 'Annulla l\'agente';

  @override
  String get sidebarWakesHeader => 'Agenti';

  @override
  String get sidebarWakesNow => 'ora';

  @override
  String get sidebarWakesOpenList => 'Apri elenco';

  @override
  String get sidebarWakesOpenTask => 'Apri attività';

  @override
  String sidebarWakesQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in coda',
      one: '1 in coda',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesQueuedLabel => 'In coda';

  @override
  String get sidebarWakesWorkingLabel => 'In corso';

  @override
  String get skillsSectionTitle => 'Competenze';

  @override
  String get socialImportAddFile => 'Aggiungi un altro file';

  @override
  String get socialImportAnother => 'Importa un’altra esportazione';

  @override
  String get socialImportBrokenBody =>
      'Questo dispositivo non è riuscito a salvare un file. Controlla che ci sia spazio libero, poi continua. Nulla viene importato due volte.';

  @override
  String get socialImportBrokenTitle => 'L’importazione si è fermata';

  @override
  String get socialImportCanLeave =>
      'Puoi lasciare questa pagina. L’importazione continua.';

  @override
  String get socialImportCategory => 'Categoria (facoltativa)';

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

    return 'Post per anno, dal $from al $to. Il massimo nel $year: $countString.';
  }

  @override
  String get socialImportChooseFiles => 'Scegli file ZIP';

  @override
  String get socialImportChooseOther => 'Scegli un altro file';

  @override
  String get socialImportCityCredit => 'Nomi delle città: GeoNames, CC BY 4.0';

  @override
  String get socialImportDamagedBody =>
      'Forse il download è incompleto. Scarica di nuovo l’esportazione, poi scegli il nuovo file.';

  @override
  String get socialImportDamagedTitle => 'Questo file non è leggibile';

  @override
  String socialImportDeletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString post che hai eliminato restano eliminati.',
      one: '1 post che hai eliminato resta eliminato.',
    );
    return '$_temp0';
  }

  @override
  String get socialImportDeleteZips =>
      'Ora puoi eliminare i file ZIP. Lotti ha le proprie copie di foto e video.';

  @override
  String get socialImportDoneBody => 'Ora nella tua cronologia.';

  @override
  String socialImportFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString voci non sono state salvate',
      one: '1 voce non è stata salvata',
    );
    return '$_temp0';
  }

  @override
  String get socialImportFilesTitle => '2. Aggiungi i file qui';

  @override
  String get socialImportGoOn => 'Continua';

  @override
  String get socialImportGoToBeginning => 'Vai all’inizio';

  @override
  String get socialImportHtmlBody =>
      'Lotti legge solo il formato JSON. Richiedi di nuovo l’esportazione e scegli JSON come formato.';

  @override
  String get socialImportHtmlTitle => 'Questa esportazione è in HTML';

  @override
  String socialImportJoined(String date) {
    return 'Ti sei iscritto il $date. Sarà l’inizio della tua cronologia.';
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
          '$countString post sono già qui. Le tue note, foto e modifiche restano come sono.',
      one: '1 post è già qui. Le tue note, foto e modifiche restano come sono.',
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
      other: '$countString elementi non sono stati importati',
      one: '1 elemento non è stato importato',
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
      other: '$countString post mostrano i loro mi piace',
      one: '1 post mostra i suoi mi piace',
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
      other: '$countString foto o video non sono nell’esportazione',
      one: '1 foto o video non è nell’esportazione',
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
      other: '$countString nuovi post',
      one: '1 nuovo post',
    );
    return '$_temp0';
  }

  @override
  String get socialImportNothingNew =>
      'Tutto ciò che è in questa esportazione è già qui';

  @override
  String get socialImportPartBody =>
      'I post li citano, ma non sono in questi file. Probabilmente la tua esportazione è arrivata in più parti. Aggiungi le altre o importa senza.';

  @override
  String socialImportPartTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $countString foto e video',
      one: 'Manca 1 foto o video',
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
      other: '$countString foto',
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
      other: '$countString post hanno un luogo',
      one: '1 post ha un luogo',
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
      other: '$countString post',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String get socialImportPrivacy =>
      'I file vengono letti su questo dispositivo. I post importati si sincronizzano poi con i tuoi dispositivi, come tutte le tue voci. Non vengono inviati a nessuna IA.';

  @override
  String socialImportProgress(int total, String year) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'di $totalString. Ora al $year.';
  }

  @override
  String get socialImportReading => 'Lettura della tua esportazione…';

  @override
  String get socialImportShowInLogbook => 'Mostra nel Diario';

  @override
  String socialImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $countString post',
      one: 'Importa 1 post',
    );
    return '$_temp0';
  }

  @override
  String get socialImportStep1Body =>
      'Le tue informazioni e autorizzazioni, poi esporta le tue informazioni.';

  @override
  String get socialImportStep1Title => 'Apri il Centro gestione account';

  @override
  String get socialImportStep2Body =>
      'Per Instagram, scegli anche le tue storie. Il formato HTML non può essere letto.';

  @override
  String get socialImportStep2Title => 'Scegli i post e JSON come formato';

  @override
  String get socialImportStep3Body =>
      'Possono volerci ore o giorni. Poi scarica i file ZIP.';

  @override
  String get socialImportStep3Title => 'Aspetta l’e-mail';

  @override
  String get socialImportStepsTitle =>
      '1. Ottieni la tua esportazione da Facebook o Instagram';

  @override
  String get socialImportStop => 'Interrompi l’importazione';

  @override
  String socialImportStoppedBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Ancora da importare: $countString. Nulla viene importato due volte, quindi puoi continuare quando vuoi.';
  }

  @override
  String get socialImportStopping => 'Interruzione…';

  @override
  String socialImportStoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'L’esportazione contiene $countString storie',
      one: 'L’esportazione contiene 1 storia',
    );
    return '$_temp0';
  }

  @override
  String get socialImportSubtitle => 'Porta i vecchi post nella tua cronologia';

  @override
  String get socialImportTitle => 'Importa dai social';

  @override
  String socialImportUndated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString post non hanno una data',
      one: '1 post non ha una data',
    );
    return '$_temp0';
  }

  @override
  String get socialImportUnknownBody =>
      'Non sembra un’esportazione di Facebook, Instagram o X. Controlla di aver scelto il file giusto.';

  @override
  String get socialImportUnknownTitle => 'Nessun post trovato';

  @override
  String socialImportUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString foto o video non sono leggibili',
      one: '1 foto o video non è leggibile',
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
      other: '$countString video',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get socialImportXStep1Body =>
      'Il tuo account, poi Scarica un archivio dei tuoi dati.';

  @override
  String get socialImportXStep1Title => 'Apri Impostazioni e privacy';

  @override
  String get socialImportXStep2Body =>
      'X chiede la tua password e può inviarti un codice.';

  @override
  String get socialImportXStep2Title =>
      'Conferma che sei tu e richiedi l’archivio';

  @override
  String get socialImportXStep3Body =>
      'X invia un’e-mail e una notifica quando l’archivio è pronto. Può volerci un giorno o più. Poi scarica il file ZIP.';

  @override
  String get socialImportXStep3Title => 'Aspetta l’avviso';

  @override
  String get socialImportXStepsTitle => 'Oppure ottieni il tuo archivio da X';

  @override
  String get socialImportYourFiles => 'I tuoi file';

  @override
  String get socialPostAddLikes => 'Aggiungi mi piace';

  @override
  String socialPostJoined(String platform) {
    return 'Ti sei iscritto a $platform';
  }

  @override
  String socialPostLikes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString mi piace',
      one: '1 mi piace',
    );
    return '$_temp0';
  }

  @override
  String get socialPostLikesHint =>
      'Tutte le reazioni insieme. Lascia vuoto se non lo sai.';

  @override
  String get socialPostLikesInvalid => 'Inserisci un numero intero.';

  @override
  String get socialPostLikesTitle => 'Mi piace';

  @override
  String socialPostStory(String platform) {
    return 'Storia di $platform';
  }

  @override
  String socialPostWith(String names) {
    return 'con $names';
  }

  @override
  String get speechLanguageAfrikaans => 'Afrikaans';

  @override
  String get speechLanguageAlbanian => 'Albanese';

  @override
  String get speechLanguageAmharic => 'Amarico';

  @override
  String get speechLanguageArmenian => 'Armeno';

  @override
  String get speechLanguageAssamese => 'Assamese';

  @override
  String get speechLanguageAzerbaijani => 'Azerbaigiano';

  @override
  String get speechLanguageBashkir => 'Baschiro';

  @override
  String get speechLanguageBelarusian => 'Bielorusso';

  @override
  String get speechLanguageBosnian => 'Bosniaco';

  @override
  String get speechLanguageBurmese => 'Birmano';

  @override
  String get speechLanguageChineseSimplified => 'Cinese semplificato';

  @override
  String get speechLanguageChineseTraditional => 'Cinese tradizionale';

  @override
  String get speechLanguageGeorgian => 'Georgiano';

  @override
  String get speechLanguageGujarati => 'Gujarati';

  @override
  String get speechLanguageIcelandic => 'Islandese';

  @override
  String get speechLanguageKannada => 'Kannada';

  @override
  String get speechLanguageKazakh => 'Kazako';

  @override
  String get speechLanguageKhmer => 'Khmer';

  @override
  String get speechLanguageKurdishKurmanji => 'Curdo (Kurmancî)';

  @override
  String get speechLanguageKurdishSorani => 'Curdo (Soranî)';

  @override
  String get speechLanguageKyrgyz => 'Kirghiso';

  @override
  String get speechLanguageLao => 'Lao';

  @override
  String get speechLanguageMacedonian => 'Macedone';

  @override
  String get speechLanguageMalay => 'Malese';

  @override
  String get speechLanguageMalayalam => 'Malayalam';

  @override
  String get speechLanguageMarathi => 'Marathi';

  @override
  String get speechLanguageMongolian => 'Mongolo';

  @override
  String get speechLanguageNorwegianBokmal => 'Norvegese bokmål';

  @override
  String get speechLanguageNorwegianNynorsk => 'Norvegese nynorsk';

  @override
  String get speechLanguageOdia => 'Odia';

  @override
  String get speechLanguagePersian => 'Persiano';

  @override
  String get speechLanguagePunjabi => 'Punjabi';

  @override
  String get speechLanguageSerbianCyrillic => 'Serbo (cirillico)';

  @override
  String get speechLanguageSerbianLatin => 'Serbo (latino)';

  @override
  String get speechLanguageSinhala => 'Singalese';

  @override
  String get speechLanguageTajik => 'Tagico';

  @override
  String get speechLanguageTamil => 'Tamil';

  @override
  String get speechLanguageTatar => 'Tataro';

  @override
  String get speechLanguageTelugu => 'Telugu';

  @override
  String get speechLanguageTurkmen => 'Turcomanno';

  @override
  String get speechLanguageUrdu => 'Urdu';

  @override
  String get speechLanguageUzbekCyrillic => 'Uzbeco (cirillico)';

  @override
  String get speechLanguageUzbekLatin => 'Uzbeco (latino)';

  @override
  String get speechModalSelectLanguage => 'Seleziona la lingua';

  @override
  String get speechModalTitle => 'Riconoscimento vocale';

  @override
  String get speechNoAudioRecorded =>
      'Non è stato registrato nessun audio. Riprova.';

  @override
  String get speechSettingsAutoPrepareChatAudio =>
      'Prepara automaticamente l’audio della chat';

  @override
  String get speechSettingsChatAudioDescription =>
      'Prepara le nuove risposte della chat su questo dispositivo per avviare prima la riproduzione. L’audio parte solo quando tocchi riproduci.';

  @override
  String get speechSettingsChatAudioLabel => 'Audio della chat';

  @override
  String speechSettingsCloudVoiceChanged(String language, String voice) {
    return 'Voce per $language: $voice';
  }

  @override
  String get speechSettingsCloudVoiceChosenTag => 'La tua scelta';

  @override
  String speechSettingsCloudVoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci',
      one: '1 voce',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCloudVoiceDefaultTag => 'Predefinita';

  @override
  String speechSettingsCloudVoiceInUse(String voice) {
    return 'In uso: $voice';
  }

  @override
  String speechSettingsCloudVoiceListen(String voice) {
    return 'Ascolta $voice';
  }

  @override
  String get speechSettingsCloudVoicePickerHint =>
      'Tocca una voce per ascoltarla e usarla.';

  @override
  String get speechSettingsCloudVoicePreviousTag => 'Precedente';

  @override
  String get speechSettingsCloudVoiceSample =>
      'Ciao! Ecco come suono quando ti leggo i tuoi riepiloghi.';

  @override
  String get speechSettingsCloudVoicesDescription =>
      'Ogni lingua viene letta con la voce indicata. Toccala per ascoltarla o cambiarla.';

  @override
  String get speechSettingsCloudVoicesFewerLanguages => 'Meno lingue';

  @override
  String speechSettingsCloudVoiceSheetTitle(String language) {
    return 'Voce: $language';
  }

  @override
  String get speechSettingsCloudVoicesLabel => 'Voci cloud';

  @override
  String get speechSettingsCloudVoicesLoading => 'Caricamento delle voci';

  @override
  String get speechSettingsCloudVoicesNone =>
      'La lettura ad alta voce usa la voce sul dispositivo. Per una voce cloud, scegli un modello di lettura ad alta voce in un profilo di inferenza.';

  @override
  String speechSettingsCloudVoicesOtherLanguages(int count) {
    return 'Altre lingue ($count)';
  }

  @override
  String get speechSettingsCloudVoicesRetry => 'Riprova';

  @override
  String get speechSettingsCloudVoicesUnavailable =>
      'Impossibile caricare le voci. Controlla la connessione e la chiave API del provider.';

  @override
  String speechSettingsCloudVoicesWithChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count con più voci tra cui scegliere',
      one: '1 con più voci tra cui scegliere',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCoachSoundDescription =>
      'Nelle domande di un nuovo obiettivo e in «Ripassa gli obiettivi», il tuo coach fa ogni domanda ad alta voce. È l\'interruttore «Audio» in alto in una sessione.';

  @override
  String get speechSettingsCoachSoundLabel => 'Sessioni con il coach';

  @override
  String get speechSettingsCoachSoundTitle =>
      'Domande della sessione ad alta voce';

  @override
  String get speechSettingsModelDescription => 'Modello vocale on-device';

  @override
  String speechSettingsModelDownloadSize(String size) {
    return '$size · si scarica una volta, la prima volta che usi la lettura ad alta voce';
  }

  @override
  String get speechSettingsModelLabel => 'Modello';

  @override
  String get speechSettingsRecommendedBadge => 'Consigliato';

  @override
  String get speechSettingsSpeedDescription =>
      'Quanto velocemente si leggono i riassunti';

  @override
  String get speechSettingsSpeedLabel => 'Velocità di lettura';

  @override
  String get speechSettingsVoiceDescription => 'Per i profili senza voce cloud';

  @override
  String get speechSettingsVoiceLabel => 'Voce sul dispositivo';

  @override
  String get speechVoiceGenderFemale => 'Femmina';

  @override
  String get speechVoiceGenderMale => 'Maschio';

  @override
  String get speechVoicePreviewTooltip => 'Anteprima voce';

  @override
  String get spotifyImportAccountDataBody =>
      'I dati dell’account (Account data) coprono solo l’ultimo anno. Chiedi a Spotify la cronologia di streaming estesa (Extended streaming history).';

  @override
  String get spotifyImportAccountDataTitle => 'Questo è l’altro pacchetto';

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

    return 'Ascolti all’anno, dal $from al $to. Il massimo nel $year: $countString.';
  }

  @override
  String spotifyImportCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ascolti',
      one: '1 ascolto',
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
      other: '$countString ascolti che hai eliminato restano eliminati.',
      one: '1 ascolto che hai eliminato resta eliminato.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportDone =>
      'Li trovi nella pagina del giorno. Il Diario li mostra quando scegli Musica nel suo filtro.';

  @override
  String get spotifyImportFrom => 'Inizia da';

  @override
  String spotifyImportKnown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ascolti sono già qui.',
      one: '1 ascolto è già qui.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportPrivacy =>
      'I file vengono letti su questo dispositivo. Contengono anche indirizzi IP, dispositivi e paesi, che non finiscono nelle tue voci. I brani si sincronizzano poi con i tuoi dispositivi, come tutte le tue voci. Non vengono inviati a nessuna IA.';

  @override
  String spotifyImportShort(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ascolti sotto i 30 secondi vengono tralasciati.',
      one: '1 ascolto sotto i 30 secondi viene tralasciato.',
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
      other: 'Importa $countString ascolti',
      one: 'Importa 1 ascolto',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportStep1Body =>
      'Accedi, poi scorri fino al download dei tuoi dati.';

  @override
  String get spotifyImportStep1Title => 'Apri spotify.com/account/privacy';

  @override
  String get spotifyImportStep2Body =>
      'Copre tutti i tuoi anni su Spotify. I dati dell’account (Account data) coprono solo l’ultimo.';

  @override
  String get spotifyImportStep2Title =>
      'Scegli la cronologia di streaming estesa (Extended streaming history)';

  @override
  String get spotifyImportStepsTitle =>
      '1. Ottieni la tua cronologia da Spotify';

  @override
  String get spotifyImportSubtitle => 'Conserva i brani che hai ascoltato';

  @override
  String get spotifyImportTitle => 'Importa cronologia Spotify';

  @override
  String get spotifyImportUnknownBody =>
      'Scegli il file ZIP che Spotify ha creato con la tua cronologia di streaming estesa (Extended streaming history).';

  @override
  String get spotifyImportUnknownTitle =>
      'Questa non è una cronologia di Spotify';

  @override
  String spotifyImportUnnamed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ascolti con dati incompleti vengono tralasciati.',
      one: '1 ascolto con dati incompleti viene tralasciato.',
    );
    return '$_temp0';
  }

  @override
  String get surveyBackButton => 'Indietro';

  @override
  String get surveyCancelConfirmation => 'Annullare l\'indagine?';

  @override
  String get surveyChooseOneOption => 'Scegli una opzione';

  @override
  String get surveyChooseOneOrMoreOptions => 'Scegli una o più opzioni';

  @override
  String get surveyDiscardConfirmation => 'Eliminare i risultati e smettere?';

  @override
  String get surveyInputNumberValidation => 'Inserisci un numero';

  @override
  String get surveyNextButton => 'Avanti';

  @override
  String get surveyNoButton => 'No';

  @override
  String get surveyProgressOf => 'di';

  @override
  String get surveyTapToAnswer => 'Toccare per rispondere';

  @override
  String get surveyValueAnd => 'e';

  @override
  String get surveyValueBetween => 'Dev\'essere tra';

  @override
  String get surveyYesButton => 'Sì';

  @override
  String get syncAddDeviceAction => 'Aggiungi dispositivo';

  @override
  String get syncAddDeviceConnected =>
      'Il nuovo dispositivo si è unito: completa la verifica con emoji prima di inviare.';

  @override
  String get syncAddDeviceCopyCode => 'Copia codice di abbinamento';

  @override
  String get syncAddDeviceGenerateFailed =>
      'Non è stato possibile creare un codice di abbinamento. Riprova.';

  @override
  String get syncAddDeviceHideCode => 'Nascondi il codice di abbinamento';

  @override
  String get syncAddDeviceIntro =>
      'Installa Lotti lì, apri Impostazioni → Sincronizzazione → Dispositivi e scegli «Configura la sincronizzazione».';

  @override
  String get syncAddDeviceRevealCode =>
      'Mostra il codice di abbinamento come testo';

  @override
  String get syncAddDeviceRosterError =>
      'Non è stato possibile verificare se il nuovo dispositivo si è collegato.';

  @override
  String get syncAddDeviceSecurityNote =>
      'Questo codice è una chiave del tuo account: mostralo solo al tuo nuovo dispositivo.';

  @override
  String get syncAddDeviceSendMessages => 'Invia cronologia messaggi';

  @override
  String get syncAddDeviceSendSettings => 'Invia impostazioni';

  @override
  String get syncAddDeviceSendSettingsReady =>
      'Nuovo dispositivo verificato: tutto pronto per l’invio.';

  @override
  String get syncAddDeviceStepScanTitle =>
      'Scansiona questo sul nuovo dispositivo';

  @override
  String get syncAddDeviceTimelineJoined =>
      'Collegato — conferma le emoji su entrambi gli schermi';

  @override
  String get syncAddDeviceTimelineVerified =>
      'Verificato — pronto per il passaggio di consegne';

  @override
  String get syncAddDeviceTimelineWaiting => 'In attesa del nuovo dispositivo…';

  @override
  String get syncAddDeviceUnavailable =>
      'Configura la sincronizzazione su questo dispositivo prima di aggiungerne un altro.';

  @override
  String get syncAddDeviceUnlockHint =>
      'Si sblocca dopo la corrispondenza delle emoji: prima, il nuovo dispositivo non potrebbe comunque decifrarli.';

  @override
  String get syncCredentialsEditDetails => 'Modifica i dati di accesso';

  @override
  String get syncCredentialsErrorConfigurationFailed =>
      'Accesso riuscito, ma la stanza di sincronizzazione non è stata creata. Riprova; se continua a fallire, verifica che l\'account possa creare stanze.';

  @override
  String get syncCredentialsErrorHomeserver =>
      'Inserisci il server come indirizzo web che inizia con https://.';

  @override
  String get syncCredentialsErrorLoginFailed =>
      'Il server non ha accettato questi dati di accesso. Controlla indirizzo del server, ID Matrix e password, poi riprova.';

  @override
  String get syncCredentialsErrorPassword =>
      'Inserisci la password dell\'account.';

  @override
  String get syncCredentialsErrorUser =>
      'Inserisci il tuo ID Matrix completo, ad esempio @nome:example.com.';

  @override
  String get syncCredentialsFailedTitle => 'Questo accesso non ha funzionato';

  @override
  String get syncCredentialsHidePassword => 'Nascondi password';

  @override
  String get syncCredentialsHomeserverHint => 'https://matrix.example.com';

  @override
  String get syncCredentialsHomeserverLabel => 'Indirizzo del server';

  @override
  String get syncCredentialsIntro =>
      'Lotti accede e crea una stanza di sincronizzazione cifrata su quell\'account. Usa un account riservato alla sincronizzazione, non quello con cui chatti.';

  @override
  String get syncCredentialsKeptOnDevice =>
      'La tua password resta nell\'archivio sicuro di questo dispositivo e Lotti non la cambia mai. La vede solo il server che indichi — e i codici di associazione che creerai in seguito per i tuoi dispositivi, che la contengono perché anche loro possano accedere.';

  @override
  String get syncCredentialsPasswordLabel => 'Password';

  @override
  String get syncCredentialsShowPassword => 'Mostra password';

  @override
  String get syncCredentialsSubmit => 'Accedi e configura la sincronizzazione';

  @override
  String get syncCredentialsTitle => 'Accedi con il tuo account Matrix';

  @override
  String get syncCredentialsUsePairingCode =>
      'Hai un codice di associazione? Usa quello';

  @override
  String get syncCredentialsUserHint => '@nome:example.com';

  @override
  String get syncCredentialsUserLabel => 'ID Matrix';

  @override
  String get syncDeleteConfigConfirm => 'Interrompi la sincronizzazione';

  @override
  String get syncDeleteConfigQuestion =>
      'Interrompere la sincronizzazione su questo dispositivo?';

  @override
  String get syncDeviceRemovalInProgress => 'Rimozione del dispositivo…';

  @override
  String syncDevicesCount(num count, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dispositivi su $server',
      one: '1 dispositivo su $server',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesJustJoined(String deviceName) {
    return '$deviceName si è appena collegato ed è verificato';
  }

  @override
  String get syncDevicesJustJoinedHint =>
      'Passagli ora le tue impostazioni e la cronologia dei messaggi.';

  @override
  String get syncDevicesKeylessHint =>
      'L\'associazione non è mai stata completata: il dispositivo può solo essere rimosso.';

  @override
  String syncDevicesLastSeen(String date) {
    return 'Visto l\'ultima volta il $date';
  }

  @override
  String get syncDevicesLoadFailed =>
      'Impossibile caricare l\'elenco dei dispositivi.';

  @override
  String get syncDevicesOnlyThisDevice =>
      'Nessun altro dispositivo ha effettuato l\'accesso.';

  @override
  String syncDevicesPaired(String date) {
    return 'Associato il $date';
  }

  @override
  String syncDevicesPausedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dispositivi non verificati non possono leggere le nuove voci: eliminali o verificali qui sotto.',
      one: '1 dispositivo non verificato non può leggere le nuove voci: eliminalo o verificalo qui sotto.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerDeleteOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dispositivi non verificati non possono leggere le nuove voci: eliminali qui sotto.',
      one: '1 dispositivo non verificato non può leggere le nuove voci: eliminalo qui sotto.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerVerifyOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dispositivi non verificati non possono leggere le nuove voci: verificali qui sotto.',
      one: '1 dispositivo non verificato non può leggere le nuove voci: verificalo qui sotto.',
    );
    return '$_temp0';
  }

  @override
  String get syncDevicesStaleHint => 'Probabilmente non più in uso';

  @override
  String get syncDevicesSyncResumed =>
      'Ogni dispositivo associato può leggere di nuovo le tue voci.';

  @override
  String get syncDevicesThisDeviceChip => 'Questo dispositivo';

  @override
  String get syncDevicesUnverifiedChip => 'Non verificato';

  @override
  String get syncDevicesVerifiedChip => 'Verificato';

  @override
  String get syncDisconnectExplanation =>
      'Le tue voci restano su questo dispositivo. Verrà disconnesso dall’account di sincronizzazione e servirà un nuovo codice per sincronizzare di nuovo. Gli altri dispositivi non sono interessati.';

  @override
  String get syncDisconnectFailed =>
      'Non è stato possibile interrompere la sincronizzazione di questo dispositivo. Controlla la connessione e riprova.';

  @override
  String get syncEntitiesConfirm => 'Avvia sincronizzazione';

  @override
  String get syncEntitiesMessage => 'Scegli le entità che vuoi sincronizzare.';

  @override
  String get syncEntitiesSuccessDescription => 'Tutto e\' aggiornato.';

  @override
  String get syncEntitiesSuccessTitle => 'Sincronizzazione completa';

  @override
  String get syncHealthSubtitle =>
      'Controlla che i tuoi dispositivi abbiano gli stessi dati';

  @override
  String get syncHealthTitle => 'Stato della sincronizzazione';

  @override
  String syncListCountSummary(String label, int itemCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount articoli',
      one: '1 elemento',
      zero: '0',
    );
    return '$label · $_temp0';
  }

  @override
  String get syncListPayloadKindLabel => 'Payload';

  @override
  String get syncListUnknownPayload => 'Sconosciuto carico utile';

  @override
  String get syncManageSubscription => 'Gestisci abbonamento';

  @override
  String get syncManageSubscriptionFailed =>
      'Impossibile aprire la pagina dell\'abbonamento. Riprova più tardi.';

  @override
  String get syncNotLoggedInToast => 'Sync non è collegato';

  @override
  String get syncPairBack => 'Indietro';

  @override
  String get syncPairCameraDenied =>
      'Lotti ha bisogno della fotocamera per scansionare. Consentila nelle impostazioni di sistema, oppure inserisci il codice manualmente.';

  @override
  String get syncPairCameraRetry => 'Riprova con la fotocamera';

  @override
  String get syncPairCheckAgain => 'Controlla di nuovo';

  @override
  String get syncPairCheckCode =>
      'Il nuovo dispositivo mostrerà lo stesso codice prima di collegarsi — confrontali.';

  @override
  String get syncPairCheckCodeLabel => 'Codice di controllo';

  @override
  String get syncPairClipboardEmpty =>
      'Non c’è nulla da incollare. Copia prima il codice di abbinamento sull’altro dispositivo.';

  @override
  String get syncPairClipboardUnavailable =>
      'Impossibile leggere gli appunti. Incolla il codice direttamente nel campo.';

  @override
  String get syncPairConnectButton => 'I codici coincidono — collega';

  @override
  String get syncPairDiscardCode => 'Non coincidono';

  @override
  String get syncPairedFirstDeviceBody =>
      'È il primo del tuo account. Aggiungine un altro quando vuoi: tutto ciò che scrivi qui lo starà aspettando.';

  @override
  String get syncPairedFirstDeviceTitle =>
      'La sincronizzazione è configurata su questo dispositivo';

  @override
  String get syncPairedSettingsStep =>
      'Categorie, abitudini, dashboard e configurazione IA: inviate dall\'altro dispositivo dopo la corrispondenza delle emoji.';

  @override
  String get syncPairedSettingsStepFallback =>
      'Se l’hai chiusa, sull’altro dispositivo apri Impostazioni → Impostazioni di sincronizzazione → Manutenzione, esegui la sincronizzazione delle impostazioni e poi scegli Cronologia messaggi.';

  @override
  String get syncPairedSettingsStepTitle => 'Ricevi le tue impostazioni';

  @override
  String get syncPairedStepsLeft =>
      'Mancano due passaggi perché questo dispositivo possa leggere il tuo diario.';

  @override
  String get syncPairedVerifyFallback =>
      'Ancora nessuna emoji? Controlla di nuovo — oppure apri Dispositivi e avviala da lì.';

  @override
  String get syncPairedVerifyStep =>
      'Entrambi i dispositivi stanno per mostrare sette emoji. Finché non coincidono, questo dispositivo vede solo testo cifrato.';

  @override
  String get syncPairedVerifyStepDone =>
      'Emoji corrispondenti: questo dispositivo può leggere le tue voci';

  @override
  String get syncPairedVerifyStepTitle => 'Conferma le emoji';

  @override
  String get syncPairedVerifyWaiting => 'In attesa che compaiano le emoji…';

  @override
  String get syncPairEnterManually => 'Incolla invece il codice';

  @override
  String get syncPairEnterNewCode => 'Inserisci un codice nuovo';

  @override
  String get syncPairErrorMalformed =>
      'Non sembra un codice di abbinamento. Verifica di averlo copiato per intero: sull’altro dispositivo premi di nuovo Copia codice di abbinamento.';

  @override
  String get syncPairErrorVersion =>
      'Questo codice viene da un’altra versione di Lotti. Aggiorna entrambi i dispositivi e riprova.';

  @override
  String get syncPairFirstDeviceHint =>
      'Non c\'è ancora un altro dispositivo da cui copiarlo: il primo codice arriva dallo strumento di provisioning del tuo server di sincronizzazione.';

  @override
  String get syncPairFirstDeviceHintWithAccount =>
      'Non c\'è ancora un altro dispositivo da cui copiarlo. Il tuo primo codice arriva dallo strumento di provisioning del tuo server di sincronizzazione — oppure salta il codice e accedi con un account Matrix.';

  @override
  String get syncPairFirstDeviceTitle =>
      'Stai configurando il tuo primo dispositivo?';

  @override
  String get syncPairGoToDevices => 'Vai a Dispositivi';

  @override
  String get syncPairMismatchWarning =>
      'Codici diversi significano che questo non arriva dal tuo dispositivo. Non collegarti: prendi un codice nuovo dal tuo dispositivo.';

  @override
  String get syncPairOnlyOwnCode =>
      'Il codice è una chiave del tuo account. Usa solo un codice del tuo dispositivo: il codice di qualcun altro gli invia tutto ciò che scrivi.';

  @override
  String get syncPairOpenManual => 'Apri la guida per il primo dispositivo';

  @override
  String get syncPairPasteTitle => 'Incolla il codice di abbinamento';

  @override
  String get syncPairRetryThisCode => 'Riprova questo codice';

  @override
  String get syncPairReviewIntro =>
      'L\'altro tuo dispositivo mostra un codice di controllo sotto il QR. Deve essere esattamente questo:';

  @override
  String get syncPairReviewTitle => 'Confronta prima di collegarti';

  @override
  String get syncPairSameCodeQuestion =>
      'Lo stesso codice su entrambi gli schermi?';

  @override
  String get syncPairScanHint =>
      'Inquadra il QR sotto «Aggiungi dispositivo» sull\'altro tuo dispositivo.';

  @override
  String get syncPairScanLink => 'Hai una fotocamera? Scansiona invece il QR';

  @override
  String get syncPairScannerRejected =>
      'È il codice che hai rifiutato. Scansiona quello mostrato dal tuo dispositivo, oppure incollalo qui sotto.';

  @override
  String get syncPairScanTitle => 'Scansiona il codice di associazione';

  @override
  String get syncPairShowEmoji => 'Mostra le emoji';

  @override
  String get syncPairSignInWithAccount => 'Accedi con un account Matrix';

  @override
  String get syncPairWhereToFind =>
      'È sull\'altro tuo dispositivo, sotto «Aggiungi dispositivo»: copialo lì e incollalo qui.';

  @override
  String get syncPayloadAgentBundle => 'Pacchetto dell\'agente';

  @override
  String get syncPayloadAgentEntity => 'Ente agente';

  @override
  String get syncPayloadAgentLink => 'Collegamento dell\'agente';

  @override
  String get syncPayloadAgentWakeCoordination =>
      'Coordinamento delle attivazioni dell\'agente';

  @override
  String get syncPayloadAiConfig => 'Configurazione AI';

  @override
  String get syncPayloadAiConfigDelete => 'Configurazione AI eliminare';

  @override
  String get syncPayloadBackfillRequest => 'Richiesta di rimborso';

  @override
  String get syncPayloadBackfillResponse => 'Risposta di backup';

  @override
  String get syncPayloadCompanionCustomization => 'Aspetto del compagno';

  @override
  String get syncPayloadConfigFlag => 'Bandiera di conflitto';

  @override
  String get syncPayloadConsumptionEvent => 'Consumo di AI';

  @override
  String get syncPayloadDailyOsUserName => 'Nome per Daily OS';

  @override
  String get syncPayloadDeepBackfillInventory =>
      'Inventario del recupero completo';

  @override
  String get syncPayloadDeepBackfillRequest => 'Richiesta di recupero completo';

  @override
  String get syncPayloadEmbeddingVectors => 'Vettori di embedding';

  @override
  String get syncPayloadEntityDefinition => 'Definizione di ingresso';

  @override
  String get syncPayloadEntryLink => 'Collegamento di ingresso';

  @override
  String get syncPayloadGitHubAccount => 'Account GitHub';

  @override
  String get syncPayloadJournalEntity => 'Entrata del giornale';

  @override
  String get syncPayloadMediaRequest => 'Richiesta di media';

  @override
  String get syncPayloadNotification => 'Notifica';

  @override
  String get syncPayloadNotificationStateUpdate =>
      'Aggiornamento dello stato di notifica';

  @override
  String get syncPayloadOutboxBundle => 'Fascetta di uscita';

  @override
  String get syncPayloadSavedTaskFilter => 'Filtro di attività salvato';

  @override
  String get syncPayloadSavedTaskFilterDelete =>
      'Cancellare il filtro attività salvato';

  @override
  String get syncPayloadSyncNodeProfile => 'Profilo di Sync node';

  @override
  String get syncPayloadThemingSelection => 'La selezione dei nomi';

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
    return 'Posta in arrivo: $count';
  }

  @override
  String syncQueueOutgoingSemanticLabel(int count) {
    return 'Posta in uscita: $count';
  }

  @override
  String syncReauthExplanation(String deviceName) {
    return 'Il server di sincronizzazione non ha accettato la password salvata. Inserisci la password attuale del tuo account di sincronizzazione per rimuovere $deviceName.';
  }

  @override
  String get syncReauthInvalidPassword =>
      'Quella password non ha funzionato. Controllala e riprova.';

  @override
  String get syncReauthPasswordLabel =>
      'Password dell’account di sincronizzazione';

  @override
  String get syncReauthTitle => 'Conferma che sei tu';

  @override
  String get syncSetupCta => 'Configura la sincronizzazione';

  @override
  String get syncSetupEmptyFootnote =>
      'Gira sul tuo server di sincronizzazione · niente lascia i tuoi dispositivi in chiaro';

  @override
  String get syncSetupEmptyFootnoteHosted =>
      'Il tuo server di sincronizzazione o Lotti Sync · niente lascia i tuoi dispositivi senza cifratura';

  @override
  String get syncSetupEmptyHint =>
      'Il tuo diario su ogni tuo dispositivo. Cifrato end-to-end, solo tra i tuoi dispositivi: senza account cloud.';

  @override
  String get syncSetupEmptyTitle => 'Sincronizza i tuoi dispositivi';

  @override
  String get syncSetupUseAccountLink => 'Accedi invece con un account Matrix';

  @override
  String get syncStepAiSettings => 'Impostazioni AI';

  @override
  String get syncStepCategories => 'Categorie';

  @override
  String get syncStepDashboards => 'Pannelli';

  @override
  String get syncStepHabits => 'Abitazioni';

  @override
  String get syncStepLabels => 'Etichette';

  @override
  String get syncStepMeasurables => 'Misurabili';

  @override
  String get syncStepPreferences => 'Tema, saluto e opzioni';

  @override
  String get syncStepSavedTaskFilters => 'Filtri di attività salvate';

  @override
  String get syncStepSpeechDictionary => 'Dizionario vocale';

  @override
  String get syncSubscribeAnnual => 'Abbonati annualmente';

  @override
  String get syncSubscribeAwaiting =>
      'Completa il pagamento nel browser. Questa schermata prosegue da sola appena arriva.';

  @override
  String get syncSubscribeClaiming =>
      'Pagamento ricevuto. Configurazione del tuo account di sincronizzazione…';

  @override
  String get syncSubscribeEntry => 'Ottieni Lotti Sync';

  @override
  String get syncSubscribeErrorAlreadySetUp =>
      'L\'account di questo abbonamento è già configurato. Aggiungi questo dispositivo da uno dei tuoi dispositivi che sincronizza già.';

  @override
  String get syncSubscribeErrorBrowser =>
      'Non è stato possibile aprire un browser per il pagamento.';

  @override
  String get syncSubscribeErrorInvalidBundle =>
      'Questa app ha rifiutato l\'account fornito dal tuo abbonamento. Aggiorna Lotti e riprova.';

  @override
  String get syncSubscribeErrorOffline =>
      'Impossibile raggiungere Lotti Sync. Controlla la connessione e riprova.';

  @override
  String get syncSubscribeErrorService =>
      'Lotti Sync non è riuscito a completare l\'operazione. Riprova tra qualche minuto.';

  @override
  String get syncSubscribeExpired =>
      'Il pagamento è scaduto prima di essere completato. Scegli un piano per ricominciare.';

  @override
  String get syncSubscribeFootnote =>
      'Pagamento con carta o PayPal tramite Paddle, il nostro fornitore di pagamenti. Puoi disdire quando vuoi.';

  @override
  String get syncSubscribeIntro =>
      'Lotti gestisce la sincronizzazione tra i tuoi dispositivi. Tutto resta cifrato end-to-end, quindi solo i tuoi dispositivi — nemmeno Lotti — possono leggere le tue voci.';

  @override
  String get syncSubscribeMonthly => 'Abbonati mensilmente';

  @override
  String get syncSubscribeOpening => 'Apertura del pagamento sicuro…';

  @override
  String get syncSubscribeReopen => 'Riapri il pagamento';

  @override
  String get syncSubscribeTitle => 'Lotti Sync';

  @override
  String get syncVerifiedCelebrationBody =>
      'D\'ora in poi tutto ciò che scrivi si sincronizza: cifrato end-to-end, da macchina a macchina.';

  @override
  String get syncVerifiedCelebrationTitle =>
      'I tuoi dispositivi si fidano a vicenda';

  @override
  String get syncVerifyModalTitle => 'Conferma il dispositivo';

  @override
  String get syncVerifyPromptLine1 =>
      'Entrambi gli schermi mostrano sette emoji.';

  @override
  String get syncVerifyPromptQuestion => 'Stesse emoji, stesso ordine?';

  @override
  String get syncVerifyStaleConfirm => 'Verifica comunque';

  @override
  String syncVerifyStaleMessage(String deviceName) {
    return '$deviceName non si fa vivo da un po’. La verifica funziona solo se è acceso, online e con Lotti aperta — altrimenti il controllo delle emoji aspetta una risposta che non arriverà mai.';
  }

  @override
  String get syncVerifyStaleTitle =>
      'Questo dispositivo potrebbe essere offline';

  @override
  String get syncVerifyTheyDiffer => 'Sono diverse — annulla';

  @override
  String get syncVerifyTheyMatch => 'Coincidono';

  @override
  String get syncWizardStepCheck => 'Verifica';

  @override
  String get syncWizardStepConnect => 'Collega';

  @override
  String get syncWizardStepGetCode => 'Ottieni codice';

  @override
  String syncWizardStepStatus(int step, String label) {
    return 'Passaggio $step di 3: $label';
  }

  @override
  String systemHealthAnalyzedWindow(String start, String end) {
    return 'Analizzato $start → $end';
  }

  @override
  String get systemHealthChooseModelTitle => 'Scegli modello';

  @override
  String get systemHealthCopiedToast =>
      'Report copiato. I dati personali riconosciuti sono stati oscurati.';

  @override
  String get systemHealthCopyButton => 'Copia report';

  @override
  String get systemHealthCustomFromLabel => 'Da';

  @override
  String get systemHealthCustomToLabel => 'A';

  @override
  String get systemHealthDescription =>
      'Esamina i file di log di questo dispositivo alla ricerca di errori, avvisi e query lente, oscura i pattern noti di dati personali e scrive un breve report che puoi incollare in un assistente di programmazione.';

  @override
  String get systemHealthDomainsDescription =>
      'I domini attivati qui sono quelli analizzati, la stessa impostazione che decide cosa viene registrato. Le query lente sono incluse quando la loro registrazione è attiva.';

  @override
  String get systemHealthDomainsTitle => 'Domini di log';

  @override
  String get systemHealthFailedTitle => 'Analisi non riuscita';

  @override
  String systemHealthGeneratedAt(String time) {
    return 'Generato $time';
  }

  @override
  String get systemHealthHideDigest => 'Nascondi riepilogo';

  @override
  String get systemHealthModelDescription =>
      'Scrive i risultati a partire dal riepilogo anonimizzato. Propone il modello di ragionamento del tuo profilo predefinito.';

  @override
  String get systemHealthModelNone => 'Solo riepilogo, nessun modello';

  @override
  String get systemHealthModelNoneDescription =>
      'Imposta un profilo di inferenza predefinito o aggiungi un modello di testo agentico per ottenere i risultati.';

  @override
  String get systemHealthModelTitle => 'Modello';

  @override
  String get systemHealthPresetCustom => 'Personalizzato';

  @override
  String get systemHealthPresetLast14Days => '14 giorni';

  @override
  String get systemHealthPresetLast24Hours => '24 h';

  @override
  String get systemHealthPresetLast7Days => '7 giorni';

  @override
  String get systemHealthPreviousReportsDescription =>
      'Ogni report resta su questo dispositivo. Toccane uno per mostrarlo di nuovo.';

  @override
  String get systemHealthPreviousReportsTitle => 'Report precedenti';

  @override
  String get systemHealthRangeTitle => 'Periodo';

  @override
  String get systemHealthReportTitle => 'Report';

  @override
  String get systemHealthRunButton => 'Avvia analisi';

  @override
  String systemHealthSavedTo(String path) {
    return 'Salvato in $path';
  }

  @override
  String get systemHealthShowDigest => 'Mostra riepilogo';

  @override
  String get taskActionBarAudioRecordingActive =>
      'Registrazione audio in corso';

  @override
  String get taskActionBarMoreActions => 'Altre azioni';

  @override
  String get taskActionBarOpenRunningTimer => 'Apri il timer in esecuzione';

  @override
  String get taskActionBarStopTracking => 'Interrompi registrazione del tempo';

  @override
  String get taskActionBarTrackTime => 'Registra tempo';

  @override
  String get taskAgentAssignHint =>
      'Prepara passaggi e riepiloghi con l\'IA integrata.';

  @override
  String get taskAgentAttributionUnavailable => 'Attribuzione non disponibile';

  @override
  String get taskAgentAutomaticUpdatesLabel => 'Aggiornamenti automatici';

  @override
  String get taskAgentAutomaticUpdatesNeedsSetup =>
      'Scegli una configurazione AI prima di attivare aggiornamenti automatici.';

  @override
  String get taskAgentCancelTimerTooltip =>
      'Annulla aggiornamento automatico in attesa';

  @override
  String get taskAgentChangeSetupTooltip => 'Cambia configurazione IA';

  @override
  String get taskAgentChooseModel => 'Scegli un modello di pensiero';

  @override
  String get taskAgentChooseProfile => 'Scegli un profilo di inferenza';

  @override
  String taskAgentCountdownTooltip(String countdown) {
    return 'Il prossimo auto-run in $countdown';
  }

  @override
  String get taskAgentCreateChipLabel => 'Assegna agente';

  @override
  String taskAgentCreateError(String error) {
    return 'Non è riuscito a creare agente: $error';
  }

  @override
  String get taskAgentCurrentSetupHeader => 'Configurazione attuale';

  @override
  String get taskAgentCurrentSetupLabel => 'Configurazione attuale';

  @override
  String get taskAgentDirectModelOverride => 'Modello diretto override';

  @override
  String get taskAgentDisableConfirmAction => 'Disattiva';

  @override
  String get taskAgentDisableConfirmBody =>
      'L\'attuale relazione rimane visibile, ma questo agente non può funzionare fino a quando non si sceglie una configurazione.';

  @override
  String get taskAgentDisableConfirmTitle => 'Spegni l\'IA per questo agente?';

  @override
  String get taskAgentInferenceProfileLabel => 'Profilo di inferenza';

  @override
  String get taskAgentModelPickerTitle => 'Scegli il modello di pensiero';

  @override
  String taskAgentNextUpdateIn(String countdown) {
    return 'Prossimo aggiornamento in $countdown';
  }

  @override
  String taskAgentNextUpdateInShort(String countdown) {
    return 'tra $countdown';
  }

  @override
  String get taskAgentNoAiSetup => 'Nessun setup dell\'AI';

  @override
  String get taskAgentNoAiSetupDescription =>
      'Pauses agente inferenza fino a quando si sceglie un profilo o un modello.';

  @override
  String get taskAgentNoModelsAvailable =>
      'Nessun modello di pensiero compatibile disponibile';

  @override
  String get taskAgentNoProfilesAvailable =>
      'Nessun profilo disponibile su questo dispositivo';

  @override
  String get taskAgentNoProfileSelected => 'Nessun setup dell\'AI';

  @override
  String get taskAgentNoProfileSelectedDescription =>
      'Scegliere un setup salvato o un modello di pensiero prima che questo agente possa eseguire.';

  @override
  String taskAgentProfileChangedToast(String profile) {
    return 'Usando $profile per ogni aggiornamento dell\'agente futuro fino a quando non lo cambi.';
  }

  @override
  String get taskAgentProfileDefaultBadge => 'Profilo predefinito';

  @override
  String get taskAgentReportOutdatedTitle => 'Questo riassunto è fuori data';

  @override
  String get taskAgentReportUpToDate => 'Il riassunto è aggiornato';

  @override
  String get taskAgentRouteVia => 'via via';

  @override
  String get taskAgentRunNowTooltip => 'Correte ora';

  @override
  String get taskAgentSavingSetup => 'Impostazione agente di risparmio';

  @override
  String taskAgentSetupAndReportSemantics(String identity) {
    return 'Questo report e la configurazione corrente utilizzano $identity. Attivare per modificare la configurazione.';
  }

  @override
  String get taskAgentSetupBroken =>
      'La configurazione AI selezionata non è disponibile';

  @override
  String taskAgentSetupChangedToast(String model) {
    return 'Usando $model per ogni aggiornamento dell\'agente futuro fino a quando non lo cambi.';
  }

  @override
  String get taskAgentSetupChoiceHelp =>
      'Scegli un profilo per i suoi valori predefiniti, o sovrascrivi solo il modello di pensiero.';

  @override
  String get taskAgentSetupOriginCategory =>
      'Copiato dalle impostazioni predefinite della categoria quando è stato creato questo agente';

  @override
  String get taskAgentSetupOriginDisabled => 'Disabili';

  @override
  String get taskAgentSetupOriginLegacy => 'Configurazione legacy';

  @override
  String get taskAgentSetupOriginTemplate => 'Copiato dal modello';

  @override
  String get taskAgentSetupOriginUser => 'Hai scelto questo per questo agente.';

  @override
  String get taskAgentSetupPersistenceDescription =>
      'Le modifiche si applicano ad ogni aggiornamento futuro fino a modificarle.';

  @override
  String taskAgentSetupSemantics(String identity) {
    return 'Configurazione corrente: $identity. Attivare per modificare la configurazione.';
  }

  @override
  String get taskAgentSetupTitle => 'Impostazione dell\'agente';

  @override
  String get taskAgentSkipScheduledUpdate => 'Salta una volta';

  @override
  String get taskAgentStatusOutOfDate => 'Non aggiornato';

  @override
  String get taskAgentStatusUpToDate => 'Aggiornato';

  @override
  String get taskAgentThinkingModelLabel => 'Modello di ragionamento';

  @override
  String get taskAgentThisReportHeader => 'Questa relazione';

  @override
  String get taskAgentTurnOffSetup => 'Spegnere l\'IA per questo agente';

  @override
  String get taskAgentUpdateNow => 'Aggiorna ora';

  @override
  String get taskAgentUpdatesOnChange => 'Si aggiorna con le modifiche';

  @override
  String get taskAgentUseCategoryDefault => 'Copiare la categoria predefinita';

  @override
  String get taskAgentUseCategoryDefaultDescription =>
      'Copre la configurazione attuale della categoria. Le modifiche successive della categoria non influenzeranno questo agente.';

  @override
  String get taskAgentUseProfileDefault => 'Utilizzare il profilo predefinito';

  @override
  String taskBlockedByChipLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bloccata da $count attività',
      one: 'Bloccata da 1 attività',
    );
    return '$_temp0';
  }

  @override
  String taskBlockedByChipTooltip(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tocca per vedere $count blocchi',
      one: 'Bloccata da $title',
    );
    return '$_temp0';
  }

  @override
  String get taskBlockedByUnresolvedLabel => 'Blocco non ancora sincronizzato';

  @override
  String get taskBlockedInCycleChipLabel => 'Bloccata in un ciclo';

  @override
  String get taskBlockedInCycleTooltip =>
      'Questa attività fa parte di un ciclo di blocchi: tramite le attività che la bloccano, attende sé stessa. Chiudi un’attività del ciclo o rimuovi uno dei suoi collegamenti per interromperlo.';

  @override
  String taskBlockedReason(String title) {
    return 'Bloccata da: $title';
  }

  @override
  String get taskBlockerPickerTitle => 'Cosa la blocca?';

  @override
  String get taskCategoryAllLabel => 'tutte';

  @override
  String get taskCategoryLabel => 'Categoria:';

  @override
  String get taskCategoryUnassignedLabel => 'non assegnata';

  @override
  String get taskDetailLoadFailed => 'Impossibile caricare questa attività';

  @override
  String get taskDetailNotFound => 'Questa attività non esiste più';

  @override
  String get taskDetailRetry => 'Riprova';

  @override
  String get taskDocumentsAddAction => 'Scrivi un documento';

  @override
  String get taskDocumentsAddActionHint =>
      'Di’ nella chat cosa ti serve, oppure scrivilo tu.';

  @override
  String get taskDocumentsClose => 'Chiudi documento';

  @override
  String get taskDocumentsCopied => 'Markdown copiato';

  @override
  String get taskDocumentsCopy => 'Copia come Markdown';

  @override
  String get taskDocumentsCopyText => 'Copia testo';

  @override
  String get taskDocumentsCurrent => 'Attuale';

  @override
  String get taskDocumentsDeleteMessage =>
      'Il documento e tutte le sue versioni vengono rimossi da questa attività, su tutti i dispositivi.';

  @override
  String get taskDocumentsDeleteTitle => 'Eliminare questo documento?';

  @override
  String get taskDocumentsEdit => 'Modifica documento';

  @override
  String get taskDocumentsEditAction => 'Modifica';

  @override
  String get taskDocumentsEmpty =>
      'Appunti, specifiche, lettere: scrivili tu o falli scrivere.';

  @override
  String get taskDocumentsGone => 'Questo documento è stato eliminato.';

  @override
  String get taskDocumentsHistory => 'Versioni';

  @override
  String get taskDocumentsModelUnknown => 'un modello non registrato';

  @override
  String get taskDocumentsMore => 'Altro';

  @override
  String get taskDocumentsNew => 'Nuovo documento';

  @override
  String get taskDocumentsNoText => 'Ancora nessun testo';

  @override
  String get taskDocumentsRestored => 'Versione ripristinata';

  @override
  String get taskDocumentsRestoredByYou => 'Ripristinato da te';

  @override
  String get taskDocumentsRestoreStale =>
      'Nel frattempo è arrivata una versione più recente. Guardala, poi ripristina di nuovo.';

  @override
  String get taskDocumentsStale =>
      'Questo documento è cambiato mentre lo modificavi. Salva di nuovo per tenere il tuo testo; l\'altra versione resta in Versioni.';

  @override
  String get taskDocumentsTextHint => 'Inizia a scrivere';

  @override
  String get taskDocumentsTextLabel => 'Testo';

  @override
  String get taskDocumentsTextUnavailable =>
      'Il testo non è ancora disponibile su questo dispositivo';

  @override
  String get taskDocumentsTitle => 'Documenti';

  @override
  String get taskDocumentsTitleLabel => 'Titolo';

  @override
  String get taskDocumentsUntitled => 'Senza titolo';

  @override
  String taskDocumentsVersion(int number) {
    return 'v$number';
  }

  @override
  String get taskDocumentsWrittenByAgent => 'Scritto dall\'agente';

  @override
  String taskDocumentsWrittenByModel(String model) {
    return 'Scritto da $model';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModel(
    String model,
    String changer,
  ) {
    return 'Scritto da $model, modificato da $changer';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModelAndYou(
    String model,
    String changer,
  ) {
    return 'Scritto da $model, modificato da $changer e da te';
  }

  @override
  String taskDocumentsWrittenByModelEditedByYou(String model) {
    return 'Scritto da $model, modificato da te';
  }

  @override
  String get taskDocumentsWrittenByYou => 'Scritto da te';

  @override
  String taskDocumentsWrittenByYouChangedByModel(String model) {
    return 'Scritto da te, modificato da $model';
  }

  @override
  String get taskDueDateLabel => 'Data di scadenza';

  @override
  String taskDueDateWithDate(String date) {
    return 'Scadenza: $date';
  }

  @override
  String taskDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return 'Due in $_temp0';
  }

  @override
  String get taskDueToday => 'Scade oggi';

  @override
  String get taskDueTomorrow => 'Scade domani';

  @override
  String get taskDueYesterday => 'Scadeva ieri';

  @override
  String get taskEditTitleLabel => 'Modifica titolo dell\'attività';

  @override
  String get taskEstimateLabel => 'Stima:';

  @override
  String get taskEstimateModalTitle => 'Stima';

  @override
  String taskEstimateProgressLabel(String tracked, String estimate) {
    return '$tracked di $estimate';
  }

  @override
  String get taskEstimateQuickPickHint => 'Toccare per salvare e chiudere';

  @override
  String taskEstimateQuickPickSemanticsLabel(String duration) {
    return 'Imposta la stima a $duration';
  }

  @override
  String taskEstimateTooltip(String tracked, String estimate) {
    return 'Tempo tracciato: $tracked di $estimate stimato';
  }

  @override
  String get taskFirstRunAddChecklist => 'Aggiungi una checklist';

  @override
  String get taskFirstRunAddChecklistHint =>
      'Aggiunge un elenco di passaggi spuntabili.';

  @override
  String get taskFirstRunAssignAgent => 'Assegna un agente';

  @override
  String get taskFirstRunRecordAudio => 'Registra una nota vocale';

  @override
  String get taskFirstRunRecordAudioHint =>
      'Apre il registratore senza avviare la registrazione.';

  @override
  String get taskFirstRunWriteNote => 'Scrivi una nota';

  @override
  String get taskFirstRunWriteNoteHint =>
      'Aggiunge una nota collegata per dettagli e pensieri.';

  @override
  String get taskGoalsPickerTitle => 'Obiettivi a cui serve questa attività';

  @override
  String get taskGoalsSaveFailed =>
      'Impossibile aggiornare gli obiettivi di questa attività.';

  @override
  String get taskHistoryTitle => 'Cronologia';

  @override
  String taskLabelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etichette',
      one: '1 etichetta',
    );
    return '$_temp0';
  }

  @override
  String taskLabelsMoreCount(int count) {
    return '+$count';
  }

  @override
  String get taskLabelsShowFewer => 'Mostra meno';

  @override
  String get taskLanguageArabic => 'Arabo';

  @override
  String get taskLanguageBengali => 'Bengali';

  @override
  String get taskLanguageBulgarian => 'Bulgaro';

  @override
  String get taskLanguageCatalan => 'Catalano';

  @override
  String get taskLanguageChinese => 'Cinese';

  @override
  String get taskLanguageCroatian => 'Croato';

  @override
  String get taskLanguageCzech => 'Ceco';

  @override
  String get taskLanguageDanish => 'Danese';

  @override
  String get taskLanguageDutch => 'Olandese';

  @override
  String get taskLanguageEnglish => 'Inglese';

  @override
  String get taskLanguageEstonian => 'Estone';

  @override
  String get taskLanguageFinnish => 'Finlandese';

  @override
  String get taskLanguageFrench => 'Francese';

  @override
  String get taskLanguageGerman => 'Tedesco';

  @override
  String get taskLanguageGreek => 'Greco';

  @override
  String get taskLanguageHebrew => 'Ebraico';

  @override
  String get taskLanguageHindi => 'Hindi';

  @override
  String get taskLanguageHungarian => 'Ungherese';

  @override
  String get taskLanguageIgbo => 'Igbo';

  @override
  String get taskLanguageIndonesian => 'Indonesiano';

  @override
  String get taskLanguageItalian => 'Italiano';

  @override
  String get taskLanguageJapanese => 'Giapponese';

  @override
  String get taskLanguageKorean => 'Coreano';

  @override
  String get taskLanguageLabel => 'Lingua';

  @override
  String get taskLanguageLatvian => 'Lettone';

  @override
  String get taskLanguageLithuanian => 'Lituano';

  @override
  String get taskLanguageNigerianPidgin => 'Pidgin nigeriano';

  @override
  String get taskLanguageNorwegian => 'Norvegese';

  @override
  String get taskLanguagePolish => 'Polacco';

  @override
  String get taskLanguagePortuguese => 'Portoghese';

  @override
  String get taskLanguageRomanian => 'Rumeno';

  @override
  String get taskLanguageRussian => 'Russo';

  @override
  String get taskLanguageSelectedLabel => 'Attualmente selezionato';

  @override
  String get taskLanguageSerbian => 'Serbo';

  @override
  String get taskLanguageSetAction => 'Impostare la lingua';

  @override
  String get taskLanguageSlovak => 'Slovacco';

  @override
  String get taskLanguageSlovenian => 'Sloveno';

  @override
  String get taskLanguageSpanish => 'Spagnolo';

  @override
  String get taskLanguageSwahili => 'Swahili';

  @override
  String get taskLanguageSwedish => 'Svedese';

  @override
  String get taskLanguageThai => 'Tailandese';

  @override
  String get taskLanguageTurkish => 'Turco';

  @override
  String get taskLanguageTwi => 'Twi';

  @override
  String get taskLanguageUkrainian => 'Ucraino';

  @override
  String get taskLanguageVietnamese => 'Vietnamita';

  @override
  String get taskLanguageYoruba => 'Yoruba';

  @override
  String get taskMetaAiSpendLabel => 'Spesa AI';

  @override
  String get taskMetaDetailsButton => 'Dettagli';

  @override
  String get taskMetaDueDateLabel => 'Data di scadenza';

  @override
  String get taskMetaEstimateLabel => 'Stima';

  @override
  String get taskMetaGoalsLabel => 'Obiettivi';

  @override
  String get taskMetaLabelsLabel => 'Etichette';

  @override
  String get taskMetaPeopleLabel => 'Persone';

  @override
  String get taskMetaPriorityLabel => 'Priorità';

  @override
  String get taskMetaSheetTitle => 'Dettagli dell\'attività';

  @override
  String get taskMetaValueNotSet => 'Non impostato';

  @override
  String get taskNoDueDateLabel => 'Nessuna scadenza';

  @override
  String get taskNoEstimateLabel => 'Nessuna stima';

  @override
  String taskOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni',
      one: '1 giorno',
    );
    return 'In ritardo di $_temp0';
  }

  @override
  String taskPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persone',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String get taskPeoplePickerTitle => 'Persone di questa attività';

  @override
  String get taskPeopleSaveFailed =>
      'Impossibile aggiornare le persone di questa attività.';

  @override
  String get taskPreviewNoSummary => 'Ancora nessun riepilogo.';

  @override
  String get taskPreviewOpenTask => 'Apri attività';

  @override
  String get taskPriorityHigh => 'Alta';

  @override
  String get taskPriorityLow => 'Bassa';

  @override
  String get taskPriorityMedium => 'Media';

  @override
  String taskPriorityTooltip(String priority) {
    return 'Priorità: $priority';
  }

  @override
  String get taskPriorityUrgent => 'Urgente';

  @override
  String get tasksAddLabelButton => 'Aggiungi l\'etichetta';

  @override
  String get tasksAgentFilterAll => 'Tutti';

  @override
  String get tasksAgentFilterHasAgent => 'Con agente';

  @override
  String get tasksAgentFilterNoAgent => 'Nessun agente';

  @override
  String get tasksAgentFilterTitle => 'Agente';

  @override
  String tasksCompactFilterCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filtri',
      one: '$count filtro',
    );
    return '$_temp0';
  }

  @override
  String get tasksDueViewDueToday => 'Scadono oggi';

  @override
  String get tasksDueViewOverdue => 'In ritardo';

  @override
  String get tasksDueViewsSemantics => 'Viste per scadenza';

  @override
  String get tasksEmptyClearFilters => 'Rimuovi i filtri';

  @override
  String get tasksEmptyClearSearch => 'Cancella la ricerca';

  @override
  String get tasksEmptyFilterMiss =>
      'Nessuna attività corrisponde a questi filtri';

  @override
  String get tasksEmptyNoOpenTasks => 'Nessuna attività aperta';

  @override
  String tasksEmptySearchMiss(String query) {
    return 'Nessun risultato per «$query»';
  }

  @override
  String get taskSetCategoryLabel => 'Imposta categoria';

  @override
  String get taskSetDueDateLabel => 'Imposta scadenza';

  @override
  String get taskSetEstimateLabel => 'Aggiungi stima';

  @override
  String get tasksFilterApplyTitle => 'Applica il filtro';

  @override
  String get tasksFilterClearAll => 'Cancella tutto';

  @override
  String get tasksFilterIgnoredBySearch =>
      'La ricerca non tiene conto di questo filtro';

  @override
  String get tasksFilterTitle => 'Filtra le attività';

  @override
  String get taskShowcaseAudio => 'Audio audio';

  @override
  String taskShowcaseCompletedCount(int completed, int total) {
    return '$completed / $total fatto';
  }

  @override
  String taskShowcaseDueDate(String date) {
    return 'Scadenza: $date';
  }

  @override
  String get taskShowcaseJumpToSection => 'Vai alla sezione';

  @override
  String get taskShowcaseLinked => 'Collegamento';

  @override
  String get taskShowcaseNoResults =>
      'Nessun compito corrisponde alla tua ricerca.';

  @override
  String get taskShowcaseReadMore => 'Leggi tutto';

  @override
  String taskShowcaseRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count registrazioni',
      one: '1 registrazione',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività',
      one: '1 attività',
    );
    return '$_temp0';
  }

  @override
  String get taskShowcaseTaskDescription => 'Descrizione dell\'attività';

  @override
  String get taskShowcaseTimeTracker => 'Tracciatore di tempo';

  @override
  String get taskShowcaseTodo => 'Da fare';

  @override
  String get taskShowcaseTodos => 'Da fare';

  @override
  String get tasksLabelFilterAll => 'Tutti';

  @override
  String get tasksLabelFilterTitle => 'Etichetta';

  @override
  String get tasksLabelFilterUnlabeled => 'Non etichettato';

  @override
  String get tasksLabelsDialogClose => 'Chiudere';

  @override
  String get tasksLabelsSheetApply => 'Applica';

  @override
  String get tasksLabelsSheetSearchHint => 'Etichette di ricerca...';

  @override
  String get tasksLabelsUpdateFailed =>
      'Non è riuscito ad aggiornare le etichette';

  @override
  String get tasksListCompactModeTooltip => 'Elenco compatto';

  @override
  String get tasksListExpandedModeTooltip => 'Elenco dettagliato';

  @override
  String get tasksListLoadFailed => 'Impossibile caricare le tue attività';

  @override
  String get tasksListRetry => 'Riprova';

  @override
  String get tasksPriorityFilterAll => 'Tutti';

  @override
  String get tasksPriorityFilterTitle => 'Priorità';

  @override
  String get tasksPriorityP0Description => 'Urgente (ASAP)';

  @override
  String get tasksPriorityP1Description => 'Alta (presto)';

  @override
  String get tasksPriorityP2Description => 'Media (predefinita)';

  @override
  String get tasksPriorityP3Description => 'Bassa (quando capita)';

  @override
  String get tasksPriorityPickerTitle => 'Selezionare la priorità';

  @override
  String get tasksQuickFilterUnassignedLabel => 'Non assegnata';

  @override
  String get tasksSavedFilterDeleteConfirmTooltip =>
      'Toccare di nuovo per eliminare';

  @override
  String get tasksSavedFilterDeleteTooltip => 'Eliminare il filtro salvato';

  @override
  String get tasksSavedFilterDragHandleSemantics => 'Trascinare per riordinare';

  @override
  String get tasksSavedFilterDueTodayMarker =>
      'Contiene attività che scadono oggi';

  @override
  String get tasksSavedFilterOverdueMarker => 'Contiene attività in ritardo';

  @override
  String get tasksSavedFilterRenameSemantics => 'Rinominare il filtro salvato';

  @override
  String get tasksSavedFiltersAllShort => 'Tutti';

  @override
  String get tasksSavedFiltersAllTasks => 'Tutte le attività';

  @override
  String get tasksSavedFiltersCustom => 'Personalizzato';

  @override
  String get tasksSavedFiltersDeleteConfirmAction => 'Cancella';

  @override
  String tasksSavedFiltersDeleteConfirmMessage(String name) {
    return 'Eliminare il filtro salvato \'$name\'? Questo non può essere annullato.';
  }

  @override
  String tasksSavedFiltersDeleteConfirmNamed(String name) {
    return 'Conferma di eliminare $name';
  }

  @override
  String tasksSavedFiltersDeleteNamed(String name) {
    return 'Eliminare $name';
  }

  @override
  String get tasksSavedFiltersDone => 'Fatto';

  @override
  String get tasksSavedFiltersEdit => 'Modifica';

  @override
  String get tasksSavedFiltersFilterNameLabel => 'Nome del filtro';

  @override
  String get tasksSavedFiltersGroupSemantics => 'Filtri di attività';

  @override
  String get tasksSavedFiltersManageTooltip =>
      'Gestire i filtri delle attività';

  @override
  String tasksSavedFiltersPinNamed(String name) {
    return 'Fissa $name';
  }

  @override
  String get tasksSavedFiltersPinnedOnly => 'Solo fissati';

  @override
  String get tasksSavedFiltersPinnedOnlyEmpty =>
      'Non hai ancora filtri fissati. Disattiva «Solo fissati» e fissa i filtri che vuoi tenere in vista.';

  @override
  String get tasksSavedFiltersRailButton => 'Viste';

  @override
  String tasksSavedFiltersRenameNamed(String name) {
    return 'Rinomina $name';
  }

  @override
  String get tasksSavedFiltersReorderHelper =>
      'Trascina per impostare l\'ordine. I primi cinque filtri appaiono nella barra laterale.';

  @override
  String get tasksSavedFiltersReorderHelperPinned =>
      'Trascina per impostare l\'ordine. I filtri fissati appaiono nella barra laterale.';

  @override
  String get tasksSavedFiltersSaveAsNewButtonLabel => 'Salva come nuovo...';

  @override
  String get tasksSavedFiltersSaveAsNewDescription =>
      'Mantenere il filtro esistente invariato e creare uno separato.';

  @override
  String get tasksSavedFiltersSaveAsNewTitle => 'Salvare come nuovo filtro';

  @override
  String get tasksSavedFiltersSaveButtonLabel => 'Salvare il filtro...';

  @override
  String get tasksSavedFiltersSaveChoiceIntro =>
      'Scegliere se aggiornare il filtro salvato o creare uno separato.';

  @override
  String get tasksSavedFiltersSaveChoiceTitle => 'Salvare il filtro';

  @override
  String get tasksSavedFiltersSaveError =>
      'Non ho potuto salvare questo filtro.';

  @override
  String get tasksSavedFiltersSavePageHelper =>
      'Dare a questo filtro un nome breve. È possibile riordinarlo in seguito nei filtri Task.';

  @override
  String get tasksSavedFiltersSavePopupCancel => 'Annulla';

  @override
  String get tasksSavedFiltersSavePopupHint => 'ad es. bloccati o in attesa';

  @override
  String get tasksSavedFiltersSavePopupSave => 'Salva';

  @override
  String get tasksSavedFiltersSavePopupTitle => 'Dai un nome a questo filtro';

  @override
  String get tasksSavedFiltersSheetTitle => 'Filtri di attività';

  @override
  String get tasksSavedFiltersShowLess => 'Mostra meno';

  @override
  String tasksSavedFiltersShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count più salvati filtri',
      one: '1 filtro più salvato',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attività',
      one: '1 attività',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersUnpinNamed(String name) {
    return 'Togli $name dai fissati';
  }

  @override
  String get tasksSavedFiltersUpdateButtonLabel => 'Aggiorna filtro';

  @override
  String get tasksSavedFiltersUpdateExistingDescription =>
      'Sostituire i criteri salvati con la configurazione del filtro corrente.';

  @override
  String get tasksSavedFiltersUpdateExistingTitle =>
      'Aggiornare il filtro esistente';

  @override
  String get tasksSavedFilterToastDeleted => 'Filtro cancellato';

  @override
  String tasksSavedFilterToastSaved(String name) {
    return '\'$name\' salvato';
  }

  @override
  String tasksSavedFilterToastUpdated(String name) {
    return 'Aggiornato \'$name\'';
  }

  @override
  String get tasksSearchNoLinkedTasks =>
      'Nessuna attività collegata a questa pull request.';

  @override
  String get tasksSearchResultsSection => 'Risultati';

  @override
  String get tasksShowCreationDate => 'Mostra la data di creazione su carte';

  @override
  String get tasksShowDueDate => 'Mostrare la data di scadenza sulle carte';

  @override
  String get tasksSortByCreationDate => 'Creato';

  @override
  String get tasksSortByDueDate => 'Data di scadenza';

  @override
  String get tasksSortByLabel => 'Ordina per';

  @override
  String get tasksSortByPriority => 'Priorità';

  @override
  String get taskStatusAll => 'Tutti';

  @override
  String get taskStatusBlocked => 'Bloccato';

  @override
  String get taskStatusDone => 'Fatto';

  @override
  String get taskStatusGroomed => 'Rifinito';

  @override
  String get taskStatusInProgress => 'In corso';

  @override
  String get taskStatusLabel => 'Stato:';

  @override
  String get taskStatusOnHold => 'In pausa';

  @override
  String get taskStatusOpen => 'Aperto';

  @override
  String get taskStatusRejected => 'Rifiutato';

  @override
  String get taskTitleEmpty => 'Nessun titolo';

  @override
  String get taskTitlePrompt => 'Dai un nome a questa attività';

  @override
  String get taskUntitled => '(non legato)';

  @override
  String get thinkingDisclosureCopied => 'Ragione copiata';

  @override
  String get thinkingDisclosureCopy => 'Copia ragionamento';

  @override
  String get thinkingDisclosureHide => 'Nascondere il ragionamento';

  @override
  String get thinkingDisclosureShow => 'Mostra il ragionamento';

  @override
  String get thinkingDisclosureStateCollapsed => 'collassato';

  @override
  String get thinkingDisclosureStateExpanded => 'ampliato';

  @override
  String get timeEntryItemEnd => 'Fine';

  @override
  String get timeEntryItemRunning => 'Esecuzione';

  @override
  String get timeEntryItemStart => 'Iniziare';

  @override
  String get timelineDayToday => 'Oggi';

  @override
  String get timelineDayYesterday => 'Ieri';

  @override
  String get timelineLoadOlder => 'Carica meno recenti';

  @override
  String get timelineRetryTranscription => 'Riprova';

  @override
  String get timelineShowLess => 'Mostra meno';

  @override
  String get timelineShowMore => 'Mostra di più';

  @override
  String get timelineTranscribing => 'Trascrizione in corso…';

  @override
  String get timelineTranscriptionFailed => 'Trascrizione non riuscita';

  @override
  String get timelineTranscriptMissing => 'Non trascritto';

  @override
  String timeTunnelAddToEvent(String title) {
    return 'Aggiungi a $title';
  }

  @override
  String timeTunnelAfter(String memory) {
    return 'Dopo: $memory';
  }

  @override
  String get timeTunnelAllMonths => 'Tutti i mesi';

  @override
  String get timeTunnelAllOfDay => 'Tutto quel giorno';

  @override
  String timeTunnelAround(String title) {
    return 'Intorno a $title';
  }

  @override
  String get timeTunnelBackToToday => 'Torna a oggi';

  @override
  String timeTunnelBefore(String memory) {
    return 'Prima: $memory';
  }

  @override
  String get timeTunnelBegins => 'Dove comincia';

  @override
  String get timeTunnelBiographer => 'Assistente di biografia';

  @override
  String get timeTunnelBiographerBusy => 'Un momento…';

  @override
  String get timeTunnelBiographerChanged =>
      'Nel frattempo è cambiato qualcosa. Riprova.';

  @override
  String get timeTunnelBiographerEmpty => 'Cosa dovrebbe essere diverso?';

  @override
  String get timeTunnelBiographerHint => 'Dillo con parole tue';

  @override
  String get timeTunnelBiographerNoModel =>
      'Non c\'è ancora un modello di IA da usare. Scegli un profilo predefinito nelle impostazioni, o scrivilo tu.';

  @override
  String get timeTunnelBiographerReady => 'Potrebbe suonare così.';

  @override
  String get timeTunnelBiographerShorter => 'Rendilo più breve';

  @override
  String timeTunnelBiographerTitle(String month) {
    return 'Su $month';
  }

  @override
  String get timeTunnelBiographerWriteNow => 'Scrivilo adesso';

  @override
  String timeTunnelChapter(String month) {
    return 'Il tuo $month';
  }

  @override
  String timeTunnelChapterChangedSince(String date) {
    return 'Confermato il $date, modificato da allora';
  }

  @override
  String get timeTunnelChapterConfirm => 'Conferma';

  @override
  String timeTunnelChapterConfirmedOn(String date) {
    return 'Confermato il $date';
  }

  @override
  String get timeTunnelChapterDeleteMessage =>
      'Il testo e le sue versioni precedenti vengono rimossi da tutti i dispositivi. Le tue note e la conversazione restano.';

  @override
  String get timeTunnelChapterDeleteTitle => 'Eliminare questo testo?';

  @override
  String get timeTunnelChapterEdit => 'Modifica il testo';

  @override
  String get timeTunnelChapterGoOn => 'Continua a parlarne';

  @override
  String timeTunnelChapterOffer(String month) {
    return 'Com\'è stato $month per te? Raccontamelo, e ti aiuto a dirlo in poche frasi.';
  }

  @override
  String get timeTunnelChapterTalk => 'Parlane';

  @override
  String get timeTunnelChooseQuote => 'Scegli un passaggio';

  @override
  String get timeTunnelChooseQuoteHint =>
      'Tocca le parole che vuoi riascoltare.';

  @override
  String timeTunnelChooseSpan(String shown) {
    return '$shown, scegli in cosa volare';
  }

  @override
  String get timeTunnelEmpty =>
      'Quest’anno è ancora spazio buio e aperto. Gli eventi che registri, il tempo che dedichi a un progetto e i check-in con le persone lo illumineranno.';

  @override
  String get timeTunnelEventAround => 'Tutto quello che c’è intorno';

  @override
  String get timeTunnelEverything => 'Tutto';

  @override
  String timeTunnelFirstEntry(String date) {
    return 'Prima voce, $date';
  }

  @override
  String get timeTunnelFlight => 'Volo';

  @override
  String get timeTunnelFlyThrough => 'Vola attraverso';

  @override
  String timeTunnelFlyThroughMonth(String month) {
    return 'Vola attraverso $month';
  }

  @override
  String timeTunnelGoalAverage(String goal, String value) {
    return '$goal: media $value';
  }

  @override
  String timeTunnelGoalPerDay(String goal, String value) {
    return '$goal: media $value al giorno';
  }

  @override
  String timeTunnelGoalPerWeek(String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volte quella settimana',
      one: 'una volta quella settimana',
    );
    return '$goal: $_temp0';
  }

  @override
  String get timeTunnelGoTo => 'Vai a';

  @override
  String timeTunnelGoToYear(String year) {
    return 'Vai a $year';
  }

  @override
  String get timeTunnelKeepQuiet => 'Tieni in silenzio';

  @override
  String timeTunnelLightHint(String goal) {
    return '$goal: più caldo nelle settimane buone';
  }

  @override
  String get timeTunnelLightTitle => 'Cosa illumina l’anno';

  @override
  String get timeTunnelLoadError =>
      'Non è stato possibile leggere l’anno su questo dispositivo.';

  @override
  String get timeTunnelMakeEvent => 'Trasforma in evento';

  @override
  String get timeTunnelMattered => 'Questo ha contato';

  @override
  String timeTunnelMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricordi',
      one: 'Un ricordo',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelMonthBannerCta => 'Guarda indietro';

  @override
  String timeTunnelMonthBannerHeadline(String month) {
    return 'Il tuo $month è pronto.';
  }

  @override
  String timeTunnelMonthBannerSemanticLabel(String month) {
    return 'Banner sul tuo $month';
  }

  @override
  String get timeTunnelMonthEmpty => 'Nessun ricordo';

  @override
  String get timeTunnelMonthNoteFailed =>
      'Non è stato possibile salvare la nota. Le tue parole sono ancora qui.';

  @override
  String timeTunnelMonthNoteHint(String month) {
    return 'Com’è andato $month?';
  }

  @override
  String get timeTunnelMonthNotes => 'Le tue note';

  @override
  String get timeTunnelMonthOthers => 'Anche questo mese';

  @override
  String get timeTunnelMonths => 'Mesi';

  @override
  String get timeTunnelMonthTime => 'Dove è andato il tempo';

  @override
  String get timeTunnelNewerMemory => 'Ricordo più recente';

  @override
  String get timeTunnelNextMemory => 'Ricordo successivo';

  @override
  String get timeTunnelNothingTracked => 'Nessun tempo registrato';

  @override
  String get timeTunnelOlderMemory => 'Ricordo più vecchio';

  @override
  String get timeTunnelOpenCheckIn => 'Apri check-in';

  @override
  String get timeTunnelOpenDay => 'Apri giornata';

  @override
  String get timeTunnelOpenEvent => 'Apri evento';

  @override
  String get timeTunnelOpenPerson => 'Apri persona';

  @override
  String get timeTunnelOpenProject => 'Apri progetto';

  @override
  String get timeTunnelOpenReport => 'Apri il resoconto';

  @override
  String get timeTunnelOurTime => 'Il nostro tempo';

  @override
  String get timeTunnelOwnWords => 'Con parole tue';

  @override
  String get timeTunnelPicturedPosts => 'Solo post con foto o video';

  @override
  String get timeTunnelPlay => 'Rivivi il mio anno';

  @override
  String get timeTunnelPlayRecording => 'Riproduci tutta la registrazione';

  @override
  String get timeTunnelQuieted =>
      'In silenzio: resta un punto di luce finché non lo tocchi.';

  @override
  String get timeTunnelQuietMemory => 'Ricordo in silenzio';

  @override
  String timeTunnelRailLabel(String year) {
    return 'Ricordi del $year';
  }

  @override
  String get timeTunnelRemoveQuote => 'Rimuovi la citazione';

  @override
  String get timeTunnelReport => 'Resoconto';

  @override
  String get timeTunnelShowEverything => 'Mostra tutto';

  @override
  String get timeTunnelShowIn => 'Mostra nel tunnel del tempo';

  @override
  String get timeTunnelShowPosts => 'Mostra i post dei social';

  @override
  String get timeTunnelShowQuiet => 'Mostra i ricordi in silenzio';

  @override
  String get timeTunnelShowQuietHint => 'Finché non lasci il tunnel';

  @override
  String get timeTunnelShowThatWeek => 'Mostra tutta quella settimana';

  @override
  String get timeTunnelShowTime => 'Mostra il tempo registrato';

  @override
  String get timeTunnelShowTimeHint =>
      'Le ore di ogni settimana, accanto ai ricordi';

  @override
  String timeTunnelStepsPerDay(String steps) {
    return 'Media: $steps passi al giorno';
  }

  @override
  String timeTunnelSummaryProjectDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Progetto, $count giorni',
      one: 'Progetto, un giorno',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryProjectWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Progetto, $count settimane',
      one: 'Progetto, una settimana',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Viaggio, $count giorni',
      one: 'Viaggio, un giorno',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Viaggio, $count settimane',
      one: 'Viaggio, una settimana',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelThatWeek => 'Quella settimana';

  @override
  String get timeTunnelThisWeek => 'Questa settimana';

  @override
  String get timeTunnelTick => 'Tic leggero';

  @override
  String get timeTunnelTickHint => 'Un breve tocco per ogni ricordo che passi';

  @override
  String get timeTunnelTitle => 'Tunnel del tempo';

  @override
  String get timeTunnelTogetherToday => 'Il vostro rapporto, oggi';

  @override
  String timeTunnelTracked(String time) {
    return '$time registrate';
  }

  @override
  String get timeTunnelTrailAll => 'Tutto';

  @override
  String get timeTunnelViewOptions => 'Opzioni di visualizzazione';

  @override
  String timeTunnelWeeksBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settimane fa',
      one: 'Una settimana fa',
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
      other: '$count anni fa',
      one: 'Un anno fa',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelYourDay => 'La tua giornata';

  @override
  String tinyAsrModelSize(String size) {
    return '$size MB';
  }

  @override
  String get tinyAsrProviderDescription =>
      'Trascrivi la voce su questo dispositivo senza un server. Scarica le lingue che parli, poi selezionane una nel tuo profilo di inferenza.';

  @override
  String get tinyAsrSearchHint => 'Cerca una lingua';

  @override
  String get transcriptCorrectionNotSaved =>
      'Non è stato possibile salvare la tua risposta. Riprova.';

  @override
  String transcriptCorrectionSemantics(String heard, String term) {
    return '$heard, correzione suggerita: $term';
  }

  @override
  String get transcriptCorrectionsHint =>
      'Le tue parole restano come sono finché non accetti una correzione.';

  @override
  String get transcriptCorrectionsHintSummaryWaits =>
      'Le tue parole restano come sono finché non accetti una correzione. Il riepilogo aspetta la tua risposta.';

  @override
  String transcriptCorrectionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ho sentito bene tutto questo?',
      many: 'Ho sentito bene tutto questo?',
      one: 'Ho sentito bene?',
    );
    return '$_temp0';
  }

  @override
  String transcriptLanguageLabel(String language) {
    return 'Lingua: $language';
  }

  @override
  String transcriptModelLabel(String provider, String model) {
    return 'Modello: $provider, $model';
  }

  @override
  String ttsModelDownloadConfirm(String size) {
    return 'Scarica ($size)';
  }

  @override
  String ttsModelDownloadMessage(String size) {
    return 'La lettura ad alta voce funziona su questo dispositivo e richiede un unico download del modello vocale di $size. È consigliato il Wi-Fi.';
  }

  @override
  String get ttsModelDownloadTitle => 'Scaricare il modello vocale?';

  @override
  String unifiedGoalsArchivedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Obiettivi archiviati · $count',
      one: 'Obiettivo archiviato · 1',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsEmptyInvitation =>
      'Racconta al tuo coach cosa vuoi quest’anno. Diventa un obiettivo con un primo passo.';

  @override
  String get unifiedGoalStatusAchieved => 'Obiettivo raggiunto';

  @override
  String get unifiedGoalStatusAtRisk => 'A rischio';

  @override
  String get unifiedGoalStatusRecovering => 'Stai riprendendo il ritmo';

  @override
  String unifiedGoalSummaryAllOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le $count abitudini sono tutte in linea: oggi non serve nulla.',
      one: 'La tua abitudine è in linea: oggi non serve nulla.',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalSummaryNoData =>
      'Ancora niente di registrato. Registra un’abitudine o aggiungi qualcosa da seguire.';

  @override
  String unifiedGoalSummaryPartial(int onTrack, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$onTrack su $total abitudini in linea',
      one: '$onTrack su 1 abitudine in linea',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsUngroupedHabitsHeader => 'Senza obiettivo';

  @override
  String get unlinkButton => 'Scollega';

  @override
  String unlinkTaskConfirmNamed(String title) {
    return 'Scollegare «$title»? L’attività non viene eliminata.';
  }

  @override
  String get unlinkTaskFailedMessage =>
      'Non è stato possibile scollegare l’attività. Riprova.';

  @override
  String get unlinkTaskTitle => 'Scollega attività';

  @override
  String get videoCannotPlay => 'Impossibile riprodurre questo video.';

  @override
  String get videoExitFullScreen => 'Esci da schermo intero';

  @override
  String get videoFullScreen => 'Schermo intero';

  @override
  String get videoNotOnThisDevice =>
      'Questo video non è ancora su questo dispositivo. Se è troppo grande per il tuo server di sincronizzazione, resta sul dispositivo su cui l\'hai aggiunto.';

  @override
  String get videoPause => 'Metti in pausa il video';

  @override
  String get videoPlay => 'Riproduci video';

  @override
  String get videoStaysOnThisDevice =>
      'Troppo grande per il tuo server di sincronizzazione, quindi questo video resta su questo dispositivo.';

  @override
  String get videoTimeline => 'Sequenza temporale del video';

  @override
  String get viewMenuTitle => 'Vista';

  @override
  String get viewMenuZoomIn => 'Zoom in su';

  @override
  String get viewMenuZoomOut => 'Zoom fuori';

  @override
  String get viewMenuZoomReset => 'Dimensioni effettive';

  @override
  String get voiceAutoSend => 'Invia quando finisco di parlare';

  @override
  String get voiceNoteInboxDismiss => 'Tieni come nota';

  @override
  String get voiceNoteInboxKept => 'Tolta da questo elenco';

  @override
  String get voiceNoteInboxKeptDescription =>
      'La registrazione è ancora nel tuo diario.';

  @override
  String get voiceNoteInboxMakeTask => 'Trasformala in attività';

  @override
  String get voiceNoteInboxMakeTaskFailed => 'Impossibile creare l\'attività';

  @override
  String get voiceNoteInboxMakeTaskFailedDescription =>
      'La nota vocale è ancora qui.';

  @override
  String get voiceNoteInboxTitle => 'Note vocali senza attività';

  @override
  String get voiceNoteInboxUntitled => 'Non ancora trascritta';

  @override
  String get whatsNewBadgeNew => 'NUOVO';

  @override
  String get whatsNewDoneButton => 'Fatto';

  @override
  String get whatsNewSkipButton => 'Salta';

  @override
  String get yearInSpaceTitle => 'Anno nello spazio';

  @override
  String get yearInSpaceUnavailable =>
      'L’anno nello spazio ha bisogno della grafica 3D, che non si è avviata su questo dispositivo.';
}
