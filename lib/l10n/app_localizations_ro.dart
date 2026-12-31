// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get activeLabel => 'Activ';

  @override
  String get addActionAddEvent => 'Adăugați un eveniment';

  @override
  String get addActionAddEventHint => 'Creează un eveniment și îl deschide.';

  @override
  String get addActionAddImageFromClipboard => 'Lipiți o imagine';

  @override
  String get addActionAddImageFromClipboardHint =>
      'Atașează imaginea din clipboard.';

  @override
  String get addActionAddScreenshot => 'Realizați o captură de ecran';

  @override
  String get addActionAddScreenshotHint =>
      'Închide acest meniu, apoi capturează ecranul.';

  @override
  String get addActionAddTask => 'Adăugați o sarcină';

  @override
  String get addActionAddTimer => 'Cronometru';

  @override
  String get addActionAddTimeRecording => 'Adăugați timp';

  @override
  String get addActionCreateLinkedTask => 'Legați o sarcină nouă';

  @override
  String get addActionCreateLinkedTaskHint =>
      'Creează și deschide o sarcină nouă legată de aceasta.';

  @override
  String get addActionCreateTask => 'Adăugați o sarcină';

  @override
  String get addActionCreateTaskHint => 'Creează o sarcină nouă și o deschide.';

  @override
  String get addActionImportImage => 'Importați o imagine';

  @override
  String get addActionImportImageHint =>
      'Deschide galeria sau selectorul de fișiere.';

  @override
  String get addActionImportVideo => 'Importați un videoclip';

  @override
  String get addActionPasteImageFailed =>
      'Nu s-a putut lipi o imagine din clipboard';

  @override
  String get addActionStartTimer => 'Porniți un cronometru';

  @override
  String get addActionStartTimerHint => 'Începe imediat urmărirea timpului.';

  @override
  String get addHabitCommentLabel => 'Comentariu';

  @override
  String get addHabitDateLabel => 'Finalizat la';

  @override
  String get addLinkedEntryLabel => 'Adăugați o intrare asociată';

  @override
  String get addMeasurementCommentLabel => 'Comentariu';

  @override
  String get addMeasurementDateLabel => 'Observat la';

  @override
  String get addMeasurementSaveButton => 'Salvați măsurătoarea';

  @override
  String get addToDictionary => 'Adăugați la dicționar';

  @override
  String get addToDictionaryDuplicate => 'Termenul există deja în dicționar';

  @override
  String get addToDictionarySaveFailed => 'Salvarea dicționarului a eșuat';

  @override
  String get addToDictionarySuccess => 'Termen adăugat la dicționar';

  @override
  String get addToDictionaryTooLong => 'Termen prea lung (max 50 caractere)';

  @override
  String agentABComparisonChoose(String option) {
    return 'Alegeți $option';
  }

  @override
  String agentABComparisonOption(String option) {
    return 'Opțiunea $option';
  }

  @override
  String agentABComparisonPrefer(String option) {
    return 'Prefer Opțiunea $option';
  }

  @override
  String get agentBinaryChoiceNo => 'Nu';

  @override
  String get agentBinaryChoiceYes => 'Da';

  @override
  String agentCardListenMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get agentCardSkipNextUpdate => 'Omiteți următoarea actualizare';

  @override
  String agentCardSummaryAge(String age) {
    return 'Rezumat actualizat $age';
  }

  @override
  String get agentCardUpdate => 'Actualizați';

  @override
  String get agentCategoryRatingsScaleMax => 'Corectați mai întâi';

  @override
  String get agentCategoryRatingsScaleMin => 'Lasă așa';

  @override
  String agentCategoryRatingsStarLabel(int starIndex, int totalStars) {
    return '$starIndex din $totalStars stele';
  }

  @override
  String get agentCategoryRatingsSubmit => 'Folosiți aceste priorități';

  @override
  String get agentCategoryRatingsSubtitle =>
      'Cât de important este să corectați fiecare dintre aceste puncte? 1 înseamnă «lăsați așa», iar 5 «corectați mai întâi».';

  @override
  String get agentCategoryRatingsTitle => 'Ajută-mă să prioritizez';

  @override
  String agentChatFailedOutOfCredit(String message) {
    return 'Contul dumneavoastră la furnizorul de AI nu mai are credit: $message';
  }

  @override
  String agentChatFailedProviderSaid(String message) {
    return 'Furnizorul dumneavoastră de AI a răspuns: $message';
  }

  @override
  String agentControlsActionError(String error) {
    return 'Acțiunea a eșuat: $error';
  }

  @override
  String get agentControlsDeleteButton => 'Ștergeți definitiv';

  @override
  String get agentControlsDeleteDialogContent =>
      'Toate datele acestui agent vor fi șterse definitiv, inclusiv istoricul, rapoartele și observațiile. Această acțiune nu poate fi anulată.';

  @override
  String get agentControlsDeleteDialogTitle => 'Ștergeți agentul?';

  @override
  String get agentControlsDestroyButton => 'Distrugeți';

  @override
  String get agentControlsDestroyDialogContent =>
      'Agentul va fi dezactivat permanent. Istoricul său va fi păstrat pentru audit.';

  @override
  String get agentControlsDestroyDialogTitle => 'Distrugeți agentul?';

  @override
  String get agentControlsDestroyedMessage => 'Acest agent a fost distrus.';

  @override
  String get agentControlsPauseButton => 'Pauză';

  @override
  String get agentControlsReanalyzeButton => 'Reanalizați';

  @override
  String get agentControlsResumeButton => 'Reluați';

  @override
  String get agentConversationEmpty => 'Nicio conversație încă.';

  @override
  String get agentConversationLiveBanner =>
      'Agentul încă lucrează la această conversație. Dacă opriți agentul, mesajele deja salvate se păstrează, iar răspunsul în curs se pierde.';

  @override
  String get agentConversationStopped => 'Oprită';

  @override
  String agentConversationThreadSummary(
    int messageCount,
    int toolCallCount,
    String shortId,
  ) {
    return '$messageCount mesaje, $toolCallCount apeluri de instrumente · $shortId';
  }

  @override
  String agentConversationTokenCount(String tokenCount) {
    return '$tokenCount jetoane';
  }

  @override
  String get agentDefaultProfileLabel => 'Profil de inferență implicit';

  @override
  String agentDetailErrorLoading(String error) {
    return 'Eroare la încărcarea agentului: $error';
  }

  @override
  String get agentDetailNotFound => 'Agentul nu a fost găsit.';

  @override
  String get agentDetailUnexpectedType => 'Tip de entitate neașteptat.';

  @override
  String get agentEvolutionApprovalRate => 'Rata de aprobare';

  @override
  String get agentEvolutionChartMttrTrend => 'Tendință MTTR';

  @override
  String get agentEvolutionChartSuccessRateTrend => 'Rata de succes';

  @override
  String get agentEvolutionChartVersionPerformance => 'Pe versiune';

  @override
  String get agentEvolutionChartWakeHistory => 'Istoric wake-uri';

  @override
  String get agentEvolutionChatPlaceholder =>
      'Împărtășiți feedback sau întrebați despre performanță...';

  @override
  String get agentEvolutionCurrentDirectives => 'Directive curente';

  @override
  String get agentEvolutionHistoryTitle => 'Istoricul evoluției';

  @override
  String get agentEvolutionMetricActive => 'Active';

  @override
  String get agentEvolutionMetricAvgDuration => 'Durată medie';

  @override
  String get agentEvolutionMetricFailures => 'Eșecuri';

  @override
  String get agentEvolutionMetricSuccess => 'Succes';

  @override
  String get agentEvolutionMetricWakes => 'Activări';

  @override
  String get agentEvolutionNoSessions => 'Nu există sesiuni de evoluție încă';

  @override
  String get agentEvolutionNoteRecorded => 'Notă înregistrată';

  @override
  String get agentEvolutionProposalApprovalFailed =>
      'Aprobarea a eșuat — vă rugăm să încercați din nou';

  @override
  String get agentEvolutionProposalRationale => 'Justificare';

  @override
  String get agentEvolutionProposalRejected =>
      'Propunere respinsă — continuați conversația';

  @override
  String get agentEvolutionProposalTitle => 'Modificări propuse';

  @override
  String get agentEvolutionProposedDirectives => 'Directive propuse';

  @override
  String get agentEvolutionSessionAbandoned =>
      'Sesiune încheiată fără modificări';

  @override
  String agentEvolutionSessionCompleted(int version) {
    return 'Sesiune finalizată — versiunea $version creată';
  }

  @override
  String get agentEvolutionSessionCount => 'Sesiuni';

  @override
  String get agentEvolutionSessionError =>
      'Sesiunea de evoluție nu a putut fi pornită';

  @override
  String agentEvolutionSessionProgress(int sessionNumber, int totalSessions) {
    return 'Sesiunea $sessionNumber din $totalSessions';
  }

  @override
  String get agentEvolutionSessionStarting =>
      'Se pornește sesiunea de evoluție...';

  @override
  String agentEvolutionSessionTitle(int sessionNumber) {
    return 'Evoluție #$sessionNumber';
  }

  @override
  String agentEvolutionSoulCurrentField(String field) {
    return 'Curent — $field';
  }

  @override
  String agentEvolutionSoulProposedField(String field) {
    return 'Propus — $field';
  }

  @override
  String get agentEvolutionStatusAbandoned => 'Abandonat';

  @override
  String get agentEvolutionStatusActive => 'Activ';

  @override
  String get agentEvolutionStatusCompleted => 'Finalizat';

  @override
  String get agentEvolutionTimelineFeedbackLabel => 'Feedback';

  @override
  String get agentEvolutionVersionProposed => 'Versiune propusă';

  @override
  String get agentFeedbackCategoryAccuracy => 'Acuratețe';

  @override
  String get agentFeedbackCategoryBreakdownTitle => 'Defalcare pe categorii';

  @override
  String get agentFeedbackCategoryCommunication => 'Comunicare';

  @override
  String get agentFeedbackCategoryGeneral => 'General';

  @override
  String get agentFeedbackCategoryPrioritization => 'Prioritizare';

  @override
  String get agentFeedbackCategoryTimeliness => 'Promptitudine';

  @override
  String get agentFeedbackCategoryTooling => 'Instrumente';

  @override
  String get agentFeedbackClassificationTitle => 'Clasificare feedback';

  @override
  String get agentFeedbackExcellenceTitle => 'Note de excelență';

  @override
  String get agentFeedbackGrievancesTitle => 'Nemulțumiri';

  @override
  String get agentFeedbackHighPriorityTitle =>
      'Feedback de prioritate ridicată';

  @override
  String agentFeedbackItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de elemente',
      few: '$count elemente',
      one: '1 element',
    );
    return '$_temp0';
  }

  @override
  String get agentFeedbackSourceDecision => 'Decizie';

  @override
  String get agentFeedbackSourceMetric => 'Metrică';

  @override
  String get agentFeedbackSourceObservation => 'Observație';

  @override
  String get agentFeedbackSourceRating => 'Evaluare';

  @override
  String get agentFormSectionTitle => 'Agentul dvs.';

  @override
  String get agentInstancesEmptyFiltered =>
      'Nicio instanță nu corespunde filtrelor dvs.';

  @override
  String get agentInstancesFilterClearAll => 'Ștergeți tot';

  @override
  String get agentInstancesFilterClearSection => 'Ștergeți';

  @override
  String get agentInstancesFilterSectionSoul => 'Suflet';

  @override
  String get agentInstancesFilterSectionStatus => 'Stare';

  @override
  String get agentInstancesFilterSectionType => 'Tip';

  @override
  String agentInstancesGroupActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de active',
      few: '$count active',
      one: '1 activă',
    );
    return '$_temp0';
  }

  @override
  String get agentInstancesGroupBySoul => 'Suflet';

  @override
  String get agentInstancesGroupByStatus => 'Stare';

  @override
  String get agentInstancesGroupByType => 'Tip';

  @override
  String get agentInstancesKindEvolution => 'Evoluție';

  @override
  String get agentInstancesKindTaskAgent => 'Agent de sarcini';

  @override
  String get agentInstancesPageTitle => 'Instanțe agenți';

  @override
  String agentInstancesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de instanțe',
      few: '$count instanțe',
      one: '1 instanță',
    );
    return '$_temp0';
  }

  @override
  String agentInstancesResultCountFiltered(int filtered, int total) {
    return '$filtered din $total';
  }

  @override
  String get agentInstancesSearchClear => 'Ștergeți căutarea';

  @override
  String get agentInstancesSearchPlaceholder => 'Căutați instanțe…';

  @override
  String get agentInstancesSortName => 'Nume';

  @override
  String get agentInstancesSortOldest => 'Cele mai vechi';

  @override
  String get agentInstancesSortRecent => 'Recente';

  @override
  String get agentInstancesTitle => 'Instanțe';

  @override
  String get agentInstancesToolbarFilters => 'Filtre';

  @override
  String get agentInstancesToolbarGroupBy => 'Grupează după';

  @override
  String get agentInstancesUnassignedSoul => 'Neatribuit';

  @override
  String get agentKnowledgeConfirm => 'Confirmați';

  @override
  String get agentKnowledgeEdit => 'Editați';

  @override
  String get agentKnowledgeEditCancel => 'Anulați';

  @override
  String get agentKnowledgeEditHookHint => 'Rezumat pe un rând';

  @override
  String get agentKnowledgeEditSave => 'Salvați';

  @override
  String get agentKnowledgeEditStatementHint => 'Ce ar trebui să rețin?';

  @override
  String get agentKnowledgeEditTitle => 'Editați ce rețin';

  @override
  String get agentKnowledgeEmpty => 'Încă nimic — voi reține ce îmi spuneți.';

  @override
  String get agentKnowledgeFactOptions => 'Opțiuni pentru acest fapt';

  @override
  String get agentKnowledgeLoadError => 'Nu s-a putut încărca ce am învățat.';

  @override
  String get agentKnowledgeProposedHeader => 'Am înțeles corect?';

  @override
  String get agentKnowledgeRetract => 'Uitați';

  @override
  String get agentKnowledgeRetry => 'Încercați din nou';

  @override
  String get agentKnowledgeSaveFailed => 'Nu s-a salvat. Încercați din nou.';

  @override
  String get agentKnowledgeStale => 'Mai este valabil?';

  @override
  String get agentKnowledgeStillTrueYes => 'Da';

  @override
  String get agentKnowledgeTitle => 'Ce am învățat';

  @override
  String get agentLifecycleActive => 'Activ';

  @override
  String get agentLifecycleCreated => 'Creat';

  @override
  String get agentLifecycleDestroyed => 'Distrus';

  @override
  String get agentLifecycleDormant => 'Inactiv';

  @override
  String get agentMessageKindAction => 'Acțiune';

  @override
  String get agentMessageKindMilestone => 'Reper';

  @override
  String get agentMessageKindObservation => 'Observație';

  @override
  String get agentMessageKindRetraction => 'Retractare';

  @override
  String get agentMessageKindSummary => 'Rezumat';

  @override
  String get agentMessageKindSystem => 'Sistem';

  @override
  String get agentMessageKindSystemPrompt => 'Prompt de sistem';

  @override
  String get agentMessageKindThought => 'Gând';

  @override
  String get agentMessageKindToolResult => 'Rezultat instrument';

  @override
  String get agentMessageKindUser => 'Utilizator';

  @override
  String get agentMessagePayloadEmpty => '(fără conținut)';

  @override
  String get agentMessagesEmpty => 'Niciun mesaj încă.';

  @override
  String agentMessagesErrorLoading(String error) {
    return 'Eroare la încărcarea mesajelor: $error';
  }

  @override
  String get agentObservationsEmpty =>
      'Nu au fost înregistrate observații încă.';

  @override
  String get agentPendingWakesDeleteTooltip => 'Eliminați trezirea';

  @override
  String get agentPendingWakesEmptyFiltered =>
      'Nicio trezire nu se potrivește cu filtrele dvs.';

  @override
  String get agentPendingWakesFilterSectionType => 'Tip';

  @override
  String get agentPendingWakesGroupByType => 'Tip';

  @override
  String get agentPendingWakesPendingLabel => 'În așteptare';

  @override
  String agentPendingWakesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de treziri',
      few: '$count treziri',
      one: '1 trezire',
    );
    return '$_temp0';
  }

  @override
  String agentPendingWakesRunningHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'În execuție ($count)',
      one: 'În execuție',
    );
    return '$_temp0';
  }

  @override
  String get agentPendingWakesScheduledLabel => 'Programată';

  @override
  String get agentPendingWakesSearchPlaceholder => 'Căutați treziri…';

  @override
  String get agentPendingWakesSortDueLatest => 'Programate ultimele';

  @override
  String get agentPendingWakesSortDueSoonest => 'Programate primele';

  @override
  String get agentPendingWakesTitle => 'Cicluri de trezire';

  @override
  String get agentReportHistoryBadge => 'Raport';

  @override
  String get agentReportHistoryEmpty =>
      'Nu există încă instantanee ale raportului.';

  @override
  String get agentReportHistoryError =>
      'A apărut o eroare la încărcarea istoricului rapoartelor.';

  @override
  String get agentReportNone => 'Niciun raport disponibil încă.';

  @override
  String get agentRitualContinueAction => 'Continuați discuția';

  @override
  String get agentRitualOpeningHint =>
      'Citește ce s-a întâmplat de la ultima voastră discuție…';

  @override
  String get agentRitualReviewAction => 'Începeți 1-on-1';

  @override
  String get agentRitualReviewNegativeSignals => 'Negativ';

  @override
  String get agentRitualReviewNeutralSignals => 'Neutru';

  @override
  String get agentRitualReviewNoFeedback =>
      'Niciun semnal de feedback în această fereastră';

  @override
  String get agentRitualReviewNoNegativeSignals =>
      'Niciun semnal de feedback negativ în această filă';

  @override
  String get agentRitualReviewNoNeutralSignals =>
      'Niciun semnal de feedback neutru în această filă';

  @override
  String get agentRitualReviewNoPositiveSignals =>
      'Niciun semnal de feedback pozitiv în această filă';

  @override
  String get agentRitualReviewPositiveSignals => 'Pozitiv';

  @override
  String get agentRitualReviewProposalSection => 'Propunerea curentă';

  @override
  String get agentRitualReviewSessionHistory => 'Discuții anterioare';

  @override
  String get agentRitualReviewTitle => '1-on-1';

  @override
  String get agentRitualSinceLastHeading => 'De la ultima noastră discuție';

  @override
  String get agentRitualStartHeading => 'Începeți un 1-on-1';

  @override
  String get agentRitualSummaryApprovedChangesHeading => 'Modificări aprobate';

  @override
  String get agentRitualSummaryConversationHeading => 'Conversație';

  @override
  String get agentRitualSummaryRecapHeading => 'Rezumatul sesiunii';

  @override
  String get agentRitualSummaryRoleAssistant => 'Agent';

  @override
  String get agentRitualSummaryRoleUser => 'Dvs.';

  @override
  String get agentRitualSummaryStartHint =>
      'Treceți în revistă ce v-a deranjat, ce a funcționat și ce ar trebui să se schimbe.';

  @override
  String get agentRitualSummaryTokensSinceLast => 'Tokeni de la ultimul 1-on-1';

  @override
  String get agentRitualSummaryWakeHistory30Days =>
      'Activitate activări (ultimele 30 de zile)';

  @override
  String get agentRitualSummaryWakesSinceLast =>
      'Activări de la ultimul 1-on-1';

  @override
  String get agentRitualTypingSemantics => 'Agentul redactează un răspuns';

  @override
  String agentRitualWakesSinceLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de treziri de la ultima discuție',
      few: '$count treziri de la ultima discuție',
      one: '1 trezire de la ultima discuție',
    );
    return '$_temp0';
  }

  @override
  String get agentRunningIndicator => 'În execuție';

  @override
  String get agentSessionProgressTitle => 'Progresul sesiunii';

  @override
  String get agentSettingsSubtitle => 'Șabloane, instanțe și monitorizare';

  @override
  String get agentSettingsTitle => 'Agenți';

  @override
  String get agentSoulAntiSycophancyLabel => 'Politica anti-lingușire';

  @override
  String get agentSoulAssignedTemplatesTitle => 'Șabloane atribuite';

  @override
  String get agentSoulAssignmentLabel => 'Suflet';

  @override
  String get agentSoulCoachingStyleLabel => 'Stil de coaching';

  @override
  String get agentSoulCreatedSuccess => 'Suflet creat';

  @override
  String get agentSoulCreateTitle => 'Creați un suflet';

  @override
  String get agentSoulDeleteConfirmBody =>
      'Aceasta va elimina sufletul și toate versiunile sale.';

  @override
  String get agentSoulDeleteConfirmTitle => 'Ștergeți sufletul';

  @override
  String get agentSoulDetailTitle => 'Detalii suflet';

  @override
  String get agentSoulDisplayNameLabel => 'Nume';

  @override
  String get agentSoulEvolutionHistoryTitle => 'Istoricul evoluției sufletului';

  @override
  String get agentSoulEvolutionNoSessions =>
      'Nu există încă sesiuni de evoluție a sufletului';

  @override
  String get agentSoulFieldAntiSycophancy => 'Anti-lingușire';

  @override
  String get agentSoulFieldCoachingStyle => 'Stil de coaching';

  @override
  String get agentSoulFieldToneBounds => 'Limite de ton';

  @override
  String get agentSoulFieldVoice => 'Voce';

  @override
  String get agentSoulInfoTab => 'Info';

  @override
  String get agentSoulNoneAssigned => 'Niciun suflet atribuit';

  @override
  String get agentSoulNotFound => 'Suflet negăsit';

  @override
  String get agentSoulProposalSubtitle => 'Modificări de personalitate propuse';

  @override
  String get agentSoulProposalTitle =>
      'Propunere de personalitate a sufletului';

  @override
  String get agentSoulReviewStartAction => 'Începeți revizuirea personalității';

  @override
  String get agentSoulReviewStartHint =>
      'Începeți o sesiune axată pe personalitate pentru a examina feedbackul și a evolua vocea, tonul, stilul de coaching și sinceritatea.';

  @override
  String agentSoulReviewTemplateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count șabloane partajează acest suflet',
      one: '1 șablon partajează acest suflet',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulReviewTitle => 'Suflet 1-on-1';

  @override
  String get agentSoulRollbackAction => 'Reveniți la această versiune';

  @override
  String agentSoulRollbackConfirm(int version) {
    return 'Reveniți la versiunea $version? Toate șabloanele care folosesc acest suflet vor prelua modificarea.';
  }

  @override
  String get agentSoulSelectTitle => 'Selectați un suflet';

  @override
  String get agentSoulsEmptyFiltered =>
      'Niciun suflet nu se potrivește cu filtrele dvs.';

  @override
  String get agentSoulSettingsTab => 'Setări';

  @override
  String agentSoulsResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de suflete',
      few: '$count suflete',
      one: '1 suflet',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulsSearchPlaceholder => 'Căutați suflete…';

  @override
  String get agentSoulsTitle => 'Suflete';

  @override
  String get agentSoulToneBoundsLabel => 'Limite de ton';

  @override
  String get agentSoulVersionHistoryTitle => 'Istoric versiuni';

  @override
  String agentSoulVersionLabel(int version) {
    return 'Versiunea $version';
  }

  @override
  String get agentSoulVersionSaved => 'Versiune nouă de suflet salvată';

  @override
  String get agentSoulVoiceDirectiveLabel => 'Directivă vocală';

  @override
  String get agentsPageEmpty =>
      'Încă nu există agenți de obiective. Creați unul și vă va urmări discret progresul.';

  @override
  String get agentsPageLoadFailed =>
      'Agenții dvs. nu au putut fi încărcați momentan.';

  @override
  String get agentStateConsecutiveFailures => 'Eșecuri consecutive';

  @override
  String agentStateErrorLoading(String error) {
    return 'Eroare la încărcarea stării: $error';
  }

  @override
  String get agentStateHeading => 'Informații de stare';

  @override
  String get agentStateLastWake => 'Ultima trezire';

  @override
  String get agentStateNextWake => 'Următoarea trezire';

  @override
  String get agentStateRevision => 'Revizie';

  @override
  String get agentStateSleepingUntil => 'Doarme până la';

  @override
  String get agentStateWakeCount => 'Număr de treziri';

  @override
  String get agentStopWakeStopping => 'Se oprește…';

  @override
  String get agentStopWakeTooltip => 'Opriți inferența în curs';

  @override
  String get agentSuggestionTimeEntryUpdateCurrent => 'Curent';

  @override
  String get agentSuggestionTimeEntryUpdateNoChange => '(neschimbat)';

  @override
  String get agentSuggestionTimeEntryUpdateProposed => 'Propus';

  @override
  String get agentSuggestionTimeEntryUpdateUnavailable =>
      'Înregistrarea originală nu este disponibilă';

  @override
  String agentSummaryAddItem(Object title) {
    return 'Adăugați: „$title”';
  }

  @override
  String agentSummaryArchiveItem(Object title) {
    return 'Arhivați: „$title”';
  }

  @override
  String agentSummaryAssignLabel(String label) {
    return 'Atribuiți eticheta „$label”';
  }

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Rezumați înregistrarea din $date în contextul sarcinii';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Rezumați înregistrarea din $date în contextul evenimentului';
  }

  @override
  String agentSummaryBackfillImageAnalysis(Object date) {
    return 'Rulați analiza imaginii în contextul sarcinii pentru imaginea din $date';
  }

  @override
  String agentSummaryBackfillImageAnalysisEvent(Object date) {
    return 'Rulați analiza imaginii în contextul evenimentului pentru imaginea din $date';
  }

  @override
  String agentSummaryBackfillTranscription(Object date) {
    return 'Rulați recunoașterea vocală în contextul sarcinii pentru înregistrarea din $date';
  }

  @override
  String agentSummaryBackfillTranscriptionEvent(Object date) {
    return 'Rulați recunoașterea vocală în contextul evenimentului pentru înregistrarea din $date';
  }

  @override
  String agentSummaryCheckItem(Object title) {
    return 'Bifați: „$title”';
  }

  @override
  String agentSummaryCreateDocument(String title) {
    return 'Creați documentul „$title”';
  }

  @override
  String agentSummaryCreateFollowUp(Object title) {
    return 'Creați sarcină ulterioară: „$title”';
  }

  @override
  String agentSummaryCreateFollowUpRelated(Object title, Object relation) {
    return 'Creați sarcină ulterioară: „$title” — $relation';
  }

  @override
  String agentSummaryCreateProject(Object project) {
    return 'Creați proiectul „$project” și mutați sarcina în el';
  }

  @override
  String agentSummaryCreateTask(Object title) {
    return 'Creați sarcină: $title';
  }

  @override
  String agentSummaryDocumentVersion(String title) {
    return 'Versiune nouă a „$title”';
  }

  @override
  String agentSummaryFollowUpTask(Object title) {
    return 'Sarcină ulterioară: $title';
  }

  @override
  String agentSummaryGoalRevisionCadence(String value) {
    return 'Schimbați cadența la $value';
  }

  @override
  String agentSummaryGoalRevisionPeriod(String value) {
    return 'Schimbați perioada la $value';
  }

  @override
  String agentSummaryGoalRevisionScope(String value) {
    return 'se aplică la $value';
  }

  @override
  String agentSummaryGoalRevisionTarget(String value) {
    return 'Schimbați ținta la $value';
  }

  @override
  String agentSummaryLinkPullRequest(String number, String title) {
    return 'Legați pull request-ul #$number „$title”';
  }

  @override
  String agentSummaryMigrateItem(Object title) {
    return 'Mutați în sarcina ulterioară: „$title”';
  }

  @override
  String get agentSummaryRecommendNextSteps => 'Recomandați pașii următori';

  @override
  String agentSummaryRecommendNextStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recomandați $count de pași următori',
      few: 'Recomandați $count pași următori',
      one: 'Recomandați 1 pas următor',
    );
    return '$_temp0';
  }

  @override
  String agentSummaryRestoreItem(Object title) {
    return 'Restaurați: „$title”';
  }

  @override
  String agentSummaryReviseTimeEntryText(Object summary) {
    return 'Revizuiți textul înregistrării de timp: „$summary”';
  }

  @override
  String agentSummarySetDueDate(Object date) {
    return 'Setați termenul la $date';
  }

  @override
  String agentSummarySetEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Setați estimarea la $minutes de minute',
      few: 'Setați estimarea la $minutes minute',
      one: 'Setați estimarea la 1 minut',
    );
    return '$_temp0';
  }

  @override
  String agentSummarySetLanguage(Object language) {
    return 'Setați limba la „$language”';
  }

  @override
  String agentSummarySetPriority(Object priority) {
    return 'Setați prioritatea la $priority';
  }

  @override
  String agentSummarySetProject(Object project) {
    return 'Mutați în proiectul „$project”';
  }

  @override
  String agentSummarySetStatus(Object status) {
    return 'Setați starea la $status';
  }

  @override
  String agentSummarySetTitle(Object title) {
    return 'Setați titlul la „$title”';
  }

  @override
  String agentSummarySuggestEventTime(String range) {
    return 'Setați ora evenimentului: $range';
  }

  @override
  String get agentSummarySuggestFollowUpTask =>
      'Propuneți o sarcină ulterioară';

  @override
  String get agentSummarySuggestNote => 'Adăugați această notă la eveniment';

  @override
  String agentSummarySuggestPerson(Object name) {
    return '$name a fost acolo';
  }

  @override
  String get agentSummarySuggestPersonUnnamed => 'Cineva a fost acolo';

  @override
  String agentSummaryTimeEntry(Object range, Object summary) {
    return 'Înregistrare de timp $range: „$summary”';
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
    return 'de la $start';
  }

  @override
  String agentSummaryTimeRangeUntil(Object end) {
    return 'până la $end';
  }

  @override
  String agentSummaryUncheckItem(Object title) {
    return 'Debifați: „$title”';
  }

  @override
  String agentSummaryUpdateItem(Object title) {
    return 'Modificați: „$title”';
  }

  @override
  String agentSummaryUpdateProjectStatus(Object status) {
    return 'Setați starea proiectului la $status';
  }

  @override
  String get agentSummaryUpdateTimeEntry => 'Actualizați înregistrarea de timp';

  @override
  String agentSummaryUpdateTimeEntryRange(Object range) {
    return 'Actualizați înregistrarea de timp $range';
  }

  @override
  String agentSummaryUpdateTimeEntryRangeText(Object range, Object summary) {
    return 'Actualizați înregistrarea de timp $range: „$summary”';
  }

  @override
  String get agentTabActivity => 'Activitate';

  @override
  String get agentTabConversations => 'Conversații';

  @override
  String get agentTabObservations => 'Observații';

  @override
  String get agentTabReports => 'Rapoarte';

  @override
  String get agentTabStats => 'Statistici';

  @override
  String get agentTemplateAggregateTokenUsageHeading =>
      'Utilizare totală de token-uri';

  @override
  String get agentTemplateAssignedLabel => 'Șablon';

  @override
  String get agentTemplateCreatedSuccess => 'Șablon creat';

  @override
  String get agentTemplateCreateTitle => 'Creați un șablon';

  @override
  String get agentTemplateDeleteConfirm =>
      'Ștergeți acest șablon? Această acțiune nu poate fi anulată.';

  @override
  String get agentTemplateDeleteHasInstances =>
      'Nu se poate șterge: agenți activi utilizează acest șablon.';

  @override
  String get agentTemplateDisplayNameLabel => 'Nume';

  @override
  String get agentTemplateEditTitle => 'Editați șablonul';

  @override
  String get agentTemplateEvolutionTab => 'Evoluție';

  @override
  String get agentTemplateEvolveApprove => 'Aprobă și salvează';

  @override
  String get agentTemplateEvolveReject => 'Respinge';

  @override
  String get agentTemplateGeneralDirectiveHint =>
      'Definiți personalitatea, instrumentele, obiectivele și stilul de interacțiune al agentului...';

  @override
  String get agentTemplateGeneralDirectiveLabel => 'Directivă generală';

  @override
  String get agentTemplateInstanceBreakdownHeading => 'Detaliere pe instanță';

  @override
  String agentTemplateInstanceLastActive(String date) {
    return 'Ultima trezire: $date';
  }

  @override
  String get agentTemplateInstanceNeverActive => 'Niciodată trezită';

  @override
  String get agentTemplateInstanceOpenTask => 'Deschideți sarcina';

  @override
  String get agentTemplateInstancesEmpty => 'Încă nu există instanțe.';

  @override
  String get agentTemplateInstancesHeading => 'Instanțe';

  @override
  String agentTemplateInstanceStarted(String date) {
    return 'Pornită la $date';
  }

  @override
  String get agentTemplateKindDayAgent => 'Agent de zi';

  @override
  String get agentTemplateKindEventAgent => 'Agent de eveniment';

  @override
  String get agentTemplateKindImprover => 'Îmbunătățitor de șablon';

  @override
  String get agentTemplateKindProjectAgent => 'Agent de proiect';

  @override
  String get agentTemplateKindTaskAgent => 'Agent de sarcini';

  @override
  String get agentTemplateMetricsTotalWakes => 'Total activări';

  @override
  String get agentTemplateNoneAssigned => 'Niciun șablon atribuit';

  @override
  String get agentTemplateNoTemplates =>
      'Nu sunt șabloane disponibile. Creați mai întâi unul în Setări.';

  @override
  String get agentTemplateNotFound => 'Șablon negăsit';

  @override
  String get agentTemplateNoVersions => 'Nicio versiune';

  @override
  String get agentTemplateReportDirectiveHint =>
      'Definiți structura raportului, secțiunile necesare și regulile de formatare...';

  @override
  String get agentTemplateReportDirectiveLabel => 'Directivă de raport';

  @override
  String get agentTemplateReportsEmpty => 'Niciun raport încă.';

  @override
  String get agentTemplateReportsTab => 'Rapoarte';

  @override
  String get agentTemplateRollbackAction => 'Reveniți la această versiune';

  @override
  String agentTemplateRollbackConfirm(int version) {
    return 'Reveniți la versiunea $version? Agentul va folosi această versiune la următoarea trezire.';
  }

  @override
  String get agentTemplateSaveNewVersion => 'Salvați';

  @override
  String get agentTemplateSelectTitle => 'Selectați un șablon';

  @override
  String get agentTemplatesEmptyFiltered =>
      'Niciun șablon nu corespunde filtrelor dvs.';

  @override
  String get agentTemplateSettingsTab => 'Setări';

  @override
  String get agentTemplatesFilterSectionKind => 'Tip';

  @override
  String get agentTemplatesGroupByKind => 'Tip';

  @override
  String get agentTemplatesGroupNone => 'Toate';

  @override
  String agentTemplatesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de șabloane',
      few: '$count șabloane',
      one: '1 șablon',
    );
    return '$_temp0';
  }

  @override
  String get agentTemplatesSearchPlaceholder => 'Căutați șabloane…';

  @override
  String get agentTemplateStatsTab => 'Statistici';

  @override
  String get agentTemplateStatusActive => 'Activ';

  @override
  String get agentTemplateStatusArchived => 'Arhivat';

  @override
  String get agentTemplatesTitle => 'Șabloane agent';

  @override
  String get agentTemplateSwitchHint =>
      'Pentru a utiliza un alt șablon, distruge acest agent și creează unul nou.';

  @override
  String get agentTemplateVersionHistoryTitle => 'Istoric versiuni';

  @override
  String agentTemplateVersionLabel(int version) {
    return 'Versiunea $version';
  }

  @override
  String get agentTemplateVersionSaved => 'Versiune nouă salvată';

  @override
  String get agentThreadReportLabel => 'Raport generat în acest ciclu';

  @override
  String get agentTokenUsageCachedTokens => 'Din cache';

  @override
  String get agentTokenUsageCacheHitRate => 'Accesări cache';

  @override
  String get agentTokenUsageEmpty =>
      'Nu s-a înregistrat încă nicio utilizare de tokeni.';

  @override
  String agentTokenUsageErrorLoading(String error) {
    return 'Eroare la încărcarea utilizării tokenilor: $error';
  }

  @override
  String get agentTokenUsageHeading => 'Utilizarea tokenilor';

  @override
  String get agentTokenUsageInputTokens => 'Intrare';

  @override
  String get agentTokenUsageModel => 'Model';

  @override
  String get agentTokenUsageOutputTokens => 'Ieșire';

  @override
  String get agentTokenUsageThoughtsTokens => 'Gânduri';

  @override
  String get agentTokenUsageTotalTokens => 'Total';

  @override
  String get agentTokenUsageWakeCount => 'Treziri';

  @override
  String get agentUpdateIntervalDaily => 'O dată pe zi';

  @override
  String get agentUpdateIntervalDecrease => 'Actualizați mai des';

  @override
  String get agentUpdateIntervalHelp =>
      'O modificare a proiectului marchează rezumatul ca neactualizat; unul dintre dispozitivele dumneavoastră îl actualizează în următorul interval de actualizare. Actualizați acum îl actualizează imediat.';

  @override
  String get agentUpdateIntervalHint =>
      'Rezumatele neactualizate se reîmprospătează cel mult atât de des';

  @override
  String agentUpdateIntervalHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'La fiecare $hours de ore',
      few: 'La fiecare $hours ore',
      one: 'În fiecare oră',
    );
    return '$_temp0';
  }

  @override
  String get agentUpdateIntervalIncrease => 'Actualizați mai rar';

  @override
  String get agentUpdateIntervalLabel => 'Frecvența actualizărilor';

  @override
  String get agentWakeBudgetDecrease => 'Scădeți limita zilnică';

  @override
  String get agentWakeBudgetExhausted =>
      'Limită atinsă — actualizările automate se reiau mâine';

  @override
  String get agentWakeBudgetHelp =>
      'Actualizările automate se opresc când limita este atinsă. Actualizarea manuală funcționează în continuare, până la dublul limitei.';

  @override
  String get agentWakeBudgetIncrease => 'Măriți limita zilnică';

  @override
  String get agentWakeBudgetLabel => 'Limită zilnică de treziri';

  @override
  String agentWakeBudgetUsage(int used, int max) {
    return '$used din $max folosite azi';
  }

  @override
  String agentWakeBudgetValue(int count) {
    return '$count pe zi';
  }

  @override
  String agentWakeCadenceFollowCategory(String cadence) {
    return 'Categorie: $cadence';
  }

  @override
  String agentWakeCadenceFollowDefault(String cadence) {
    return 'Implicit: $cadence';
  }

  @override
  String get agentWakeCadenceHourly => 'Cel mult o dată pe oră';

  @override
  String get agentWakeCadenceLabel => 'Ritmul actualizărilor';

  @override
  String get agentWakeCadenceLive => 'La 2 minute după o modificare';

  @override
  String get agentWakeCadenceRecordingsOnly => 'Doar după înregistrări';

  @override
  String get aggregationDailyAvg => 'Medie zilnică';

  @override
  String get aggregationDailyMax => 'Maxim zilnic';

  @override
  String get aggregationDailySum => 'Sumă zilnică';

  @override
  String get aggregationHourlySum => 'Sumă orară';

  @override
  String get aggregationNone => 'Valori brute';

  @override
  String get aiAssistantTitle => 'Generează…';

  @override
  String get aiAttributionAgent => 'Agent';

  @override
  String get aiAttributionArtifactOutput => 'Rezultat';

  @override
  String get aiAttributionCompletedAt => 'Finalizat la';

  @override
  String get aiAttributionCost => 'Cost';

  @override
  String get aiAttributionCostUnknown => 'Cost necunoscut';

  @override
  String get aiAttributionCreator => 'Creator';

  @override
  String get aiAttributionDiagnostics => 'Diagnosticare';

  @override
  String get aiAttributionDuration => 'Durată';

  @override
  String get aiAttributionInteractions => 'Interacțiuni';

  @override
  String get aiAttributionLoading => 'Se încarcă atribuirea IA…';

  @override
  String get aiAttributionNoInteractionDetails =>
      'Nu sunt disponibile detalii despre interacțiune.';

  @override
  String get aiAttributionNotRecorded => 'Proveniență neînregistrată';

  @override
  String get aiAttributionOpenTask => 'Deschideți sarcina';

  @override
  String get aiAttributionProfile => 'Profil';

  @override
  String get aiAttributionRequestEvidence => 'Dovada solicitării';

  @override
  String get aiAttributionResponseEvidence => 'Dovada răspunsului';

  @override
  String aiAttributionSecondary(String model, String time, int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount apeluri',
      one: '1 apel',
      zero: 'niciun apel',
    );
    return '$model · $time · $_temp0';
  }

  @override
  String get aiAttributionSkill => 'Abilitate';

  @override
  String get aiAttributionSource => 'Sursă';

  @override
  String get aiAttributionStartedAt => 'Început la';

  @override
  String get aiAttributionStatus => 'Stare';

  @override
  String get aiAttributionStatusCancelled => 'Anulat';

  @override
  String get aiAttributionStatusFailed => 'Eșuat';

  @override
  String get aiAttributionStatusPartial => 'Parțial';

  @override
  String get aiAttributionStatusSucceeded => 'Finalizat';

  @override
  String aiAttributionSummary(String actor, String trigger, String status) {
    return '$actor · $trigger · $status';
  }

  @override
  String get aiAttributionTask => 'Sarcină';

  @override
  String get aiAttributionTitle => 'Atribuire AI';

  @override
  String aiAttributionTokenBreakdown(
    String input,
    String output,
    String cached,
    String reasoning,
  ) {
    return 'Intrare: $input · Ieșire: $output · Din cache: $cached · Raționament: $reasoning';
  }

  @override
  String get aiAttributionTokens => 'Tokenuri';

  @override
  String get aiAttributionTokenUsageUnknown =>
      'Utilizarea tokenurilor este necunoscută';

  @override
  String get aiAttributionTrigger => 'Declanșator';

  @override
  String get aiAttributionTriggerAgent => 'Agent';

  @override
  String get aiAttributionTriggerAutomatic => 'Automat';

  @override
  String get aiAttributionTriggerImported => 'Importat';

  @override
  String get aiAttributionTriggerManual => 'Manual';

  @override
  String get aiAttributionTriggerScheduled => 'Programat';

  @override
  String get aiAttributionTriggerSynced => 'Din sincronizare';

  @override
  String get aiAttributionUnavailable => 'Atribuirea IA nu este disponibilă.';

  @override
  String get aiAttributionUnknownCreator => 'Creator necunoscut';

  @override
  String get aiAttributionUnknownModel => 'Model necunoscut';

  @override
  String get aiAttributionYou => 'Dvs.';

  @override
  String get aiCapabilityChipImageGeneration => 'Generare de imagini';

  @override
  String get aiCapabilityChipImageRecognition => 'Recunoaștere de imagini';

  @override
  String get aiCapabilityChipThinking => 'Gândire';

  @override
  String get aiCapabilityChipTranscription => 'Transcriere';

  @override
  String get aiCardCompanionOpenFullScreen =>
      'Vizualizați însoțitorul pe tot ecranul';

  @override
  String get aiCardCompanionStageNextOutfit => 'Schimbați ținuta';

  @override
  String get aiCardCompanionStageTitle => 'Însoțitor pe tot ecranul';

  @override
  String aiCardHistoryToggle(int count) {
    return 'Istoric · $count';
  }

  @override
  String get aiCardMenuActionDelete => 'Ștergere';

  @override
  String get aiCardMenuActionDuplicate => 'Duplicați';

  @override
  String get aiCardMenuActionEdit => 'Editare';

  @override
  String get aiCardMenuActionReset => 'Resetați la implicit';

  @override
  String get aiCardMenuTooltip => 'Mai multe acțiuni';

  @override
  String get aiCardProposalConfirmed => 'Confirmată';

  @override
  String get aiCardProposalDismissed => 'Respinsă';

  @override
  String get aiCardProposalKindAdd => 'Adăugați';

  @override
  String get aiCardProposalKindDue => 'Scadență';

  @override
  String get aiCardProposalKindEstimate => 'Estimare';

  @override
  String get aiCardProposalKindLabel => 'Etichetă';

  @override
  String get aiCardProposalKindMedia => 'Media';

  @override
  String get aiCardProposalKindNote => 'Notă';

  @override
  String get aiCardProposalKindPriority => 'Prioritate';

  @override
  String get aiCardProposalKindRemove => 'Eliminați';

  @override
  String get aiCardProposalKindStatus => 'Stare';

  @override
  String get aiCardProposalKindUpdate => 'Actualizați';

  @override
  String get aiCardReadMore => 'mai mult';

  @override
  String get aiCardShowLess => 'mai puțin';

  @override
  String get aiCardStatusChangesHint =>
      'Confirmați fiecare separat. O sarcină finalizată dispare din listele dvs. de sarcini deschise.';

  @override
  String get aiCardStatusChangesTitle => 'Modificări de stare';

  @override
  String get aiCardTitle => 'Rezumat AI';

  @override
  String get aiCardUnmetRequestNoReason =>
      'Observațiile mele explică ce nu a mers.';

  @override
  String get aiCardUnmetRequestShowObservations => 'Vedeți observațiile';

  @override
  String get aiCardUnmetRequestTitle => 'Nu am putut face ce mi-ați cerut';

  @override
  String get aiConfigFailedToLoadModelsGeneric =>
      'Eșec la încărcarea modelelor. Vă rugăm să încercați din nou.';

  @override
  String get aiConfigNoModelsAvailable =>
      'Nu sunt configurate modele AI încă. Vă rugăm să adăugați unul în setări.';

  @override
  String get aiConfigNoSuitableModelsAvailable =>
      'Niciun model nu îndeplinește cerințele pentru acest prompt. Vă rugăm să configurați modele cu capabilitățile necesare.';

  @override
  String get aiConfigSelectProviderModalTitle =>
      'Selectați furnizorul de inferență';

  @override
  String get aiConfigSelectProviderTypeModalTitle =>
      'Selectați tipul de furnizor';

  @override
  String get aiConfigUseReasoningFieldLabel => 'Folosiți raționamentul';

  @override
  String aiConsumptionAttributionReference(String id) {
    return 'Atribuire $id';
  }

  @override
  String aiConsumptionCallsLine(int count, int measured) {
    return 'Apeluri AI: $count · impact măsurat pentru $measured';
  }

  @override
  String aiConsumptionCostLine(String cost) {
    return 'Cost: $cost';
  }

  @override
  String get aiConsumptionDurationLessThanMinute => 'Sub 1 min';

  @override
  String aiConsumptionDurationLine(String duration) {
    return 'Timp de calcul: $duration';
  }

  @override
  String aiConsumptionImpactLine(String energy, String carbon, String water) {
    return 'Impact: $energy · $carbon CO₂e · $water apă';
  }

  @override
  String aiConsumptionLedgerCap(int limit) {
    return 'Se afișează cele mai noi $limit apeluri din această perioadă';
  }

  @override
  String get aiConsumptionLedgerTitle => 'Apeluri recente';

  @override
  String get aiConsumptionMetricsNotReported => 'Neraportat';

  @override
  String aiConsumptionTokensLabel(String tokens) {
    return '$tokens tokenuri';
  }

  @override
  String aiConsumptionTokensLine(String input, String output) {
    return 'Tokenuri: $input intrare · $output ieșire';
  }

  @override
  String get aiConsumptionTypeAgentTurn => 'Tur de agent';

  @override
  String get aiConsumptionTypeAudioSummary => 'Rezumat';

  @override
  String get aiConsumptionTypeAudioTranscription => 'Transcriere';

  @override
  String get aiConsumptionTypeEmbeddingIndexing => 'Indexare embedding';

  @override
  String get aiConsumptionTypeImageAnalysis => 'Analiză de imagine';

  @override
  String get aiConsumptionTypeImageGeneration => 'Generare de imagine';

  @override
  String get aiConsumptionTypePromptGeneration => 'Generare de prompt';

  @override
  String get aiConsumptionTypeTextGeneration => 'Generare de text';

  @override
  String aiConsumptionWorkGroup(int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount de apeluri',
      few: '$callCount apeluri',
      one: '1 apel',
    );
    return 'Activitate IA · $_temp0';
  }

  @override
  String aiDeleteToastCascadeDescription(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Am eliminat și $count de modele: $names',
      few: 'Am eliminat și $count modele: $names',
      one: 'Am eliminat și 1 model: $names',
    );
    return '$_temp0';
  }

  @override
  String aiDeleteToastErrorTitle(String name) {
    return 'Nu am putut șterge $name';
  }

  @override
  String get aiDeleteToastModelTitle => 'Model șters';

  @override
  String get aiDeleteToastProfileTitle => 'Profil șters';

  @override
  String get aiDeleteToastPromptTitle => 'Prompt șters';

  @override
  String get aiDeleteToastProviderTitle => 'Furnizor șters';

  @override
  String get aiDeleteToastSkillTitle => 'Abilitate ștearsă';

  @override
  String get aiDeleteToastUndoAction => 'Anulați';

  @override
  String get aiFormCancel => 'Anulați';

  @override
  String get aiFormFixErrors =>
      'Vă rugăm să corectați erorile înainte de salvare';

  @override
  String get aiFormNoChanges => 'Nu există modificări nesalvate';

  @override
  String get aiImageAnalysisPickerDefaultBadge => 'Implicit';

  @override
  String get aiImageAnalysisPickerTitle =>
      'Alegeți un model pentru analiza imaginilor';

  @override
  String get aiImageGenerationPickerTitle =>
      'Alegeți un model pentru generarea imaginilor';

  @override
  String get aiImpactBreakdownBoth => 'Ambele';

  @override
  String get aiImpactBreakdownCategory => 'După categorie';

  @override
  String get aiImpactBreakdownModel => 'După model';

  @override
  String get aiImpactCategoryTitle => 'Defalcare pe categorii';

  @override
  String get aiImpactChartHint =>
      'Atingeți o bară pentru apeluri · o serie pentru a o izola';

  @override
  String get aiImpactChartShareCaption => 'Compoziția în timp';

  @override
  String get aiImpactChartShareSegment => 'Pondere';

  @override
  String aiImpactChartTitle(String metric) {
    return '$metric pe categorii';
  }

  @override
  String aiImpactChartTitleModel(String metric) {
    return '$metric după model';
  }

  @override
  String get aiImpactCoverageNote =>
      'Energia, CO₂e și costul sunt măsurate doar pentru modelele din cloud.';

  @override
  String get aiImpactEmptyBody =>
      'Apelurile AI din sarcinile și agenții dvs. vor apărea aici.';

  @override
  String get aiImpactEmptyTitle => 'Nicio utilizare AI în această perioadă';

  @override
  String get aiImpactKpiCarbon => 'CO₂E';

  @override
  String get aiImpactKpiCost => 'COST';

  @override
  String aiImpactKpiDeltaBaseline(String period) {
    return 'față de $period';
  }

  @override
  String get aiImpactKpiEnergy => 'ENERGIE';

  @override
  String get aiImpactKpiRequests => 'CERERI';

  @override
  String get aiImpactKpiTokens => 'TOKENURI';

  @override
  String get aiImpactLedgerClearFilter => 'Afișați tot';

  @override
  String get aiImpactLoadError =>
      'Datele despre impactul AI nu au putut fi încărcate';

  @override
  String get aiImpactLocationColumn => 'LOCAȚIE';

  @override
  String get aiImpactLocationTitle => 'Impact pe locație';

  @override
  String get aiImpactLocationUnknown => 'Necunoscut';

  @override
  String get aiImpactMetricCarbon => 'CO₂e';

  @override
  String get aiImpactMetricCost => 'Cost';

  @override
  String get aiImpactMetricEnergy => 'Energie';

  @override
  String get aiImpactMetricRequests => 'Cereri';

  @override
  String get aiImpactMetricTokens => 'Tokenuri';

  @override
  String aiImpactModelCallsLabel(String count) {
    return '$count apeluri';
  }

  @override
  String get aiImpactModelColumn => 'MODEL';

  @override
  String get aiImpactModelCostHeavy => 'cost ridicat';

  @override
  String get aiImpactModelCoverageNote =>
      'Modelele locale sunt excluse din acest grafic.';

  @override
  String get aiImpactModelOther => 'Alte modele';

  @override
  String aiImpactModelRatePerMillion(String cost) {
    return '$cost/1M tokeni';
  }

  @override
  String get aiImpactModelTitle => 'Defalcare pe model';

  @override
  String get aiImpactModelUnknown => 'Model necunoscut';

  @override
  String get aiImpactRenewableColumn => 'REGENERABIL';

  @override
  String get aiImpactTitle => 'Impact AI';

  @override
  String get aiInferenceErrorAuthenticationTitle => 'Autentificare eșuată';

  @override
  String get aiInferenceErrorConnectionFailedTitle => 'Conexiune eșuată';

  @override
  String get aiInferenceErrorInvalidRequestTitle => 'Cerere invalidă';

  @override
  String get aiInferenceErrorOutOfCreditSuggestion =>
      'Reîncărcați creditul contului la acest furnizor sau alegeți în Setări un model de la alt furnizor.';

  @override
  String get aiInferenceErrorOutOfCreditTitle => 'Credit epuizat';

  @override
  String get aiInferenceErrorRateLimitTitle => 'Limită de cereri depășită';

  @override
  String get aiInferenceErrorRetryButton => 'Încercați din nou';

  @override
  String get aiInferenceErrorServerTitle => 'Eroare de server';

  @override
  String get aiInferenceErrorSuggestionsTitle => 'Sugestii:';

  @override
  String get aiInferenceErrorTimeoutTitle => 'Timp de așteptare depășit';

  @override
  String get aiInferenceErrorUnknownTitle => 'Eroare';

  @override
  String get aiInternalsTitle => 'Detaliile agentului';

  @override
  String get aiModelCardDeleteTooltip => 'Ștergeți modelul';

  @override
  String get aiModelPickerByProviderLabel => 'Alegeți un furnizor';

  @override
  String get aiModelPickerCurrentDefaultLabel => 'Modelul implicit actual';

  @override
  String aiModelPickerProviderModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de modele',
      few: '$count modele',
      one: '1 model',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchBannerCta => 'Vedeți modelele';

  @override
  String aiModelWatchBannerHeadline(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$provider are $count de modele noi',
      few: '$provider are $count modele noi',
      one: '$provider are un model nou',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerMoreModels(int count, String models) {
    return '$models și încă $count';
  }

  @override
  String aiModelWatchBannerSemanticLabel(String providerName) {
    return 'Banner cu modele noi de la $providerName';
  }

  @override
  String get aiModelWatchMarkSeenButton => 'Marcați ca văzute';

  @override
  String get aiModelWatchNewBadge => 'Nou';

  @override
  String aiModelWatchNewModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de modele noi',
      few: '$count modele noi',
      one: '1 model nou',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchToggleSubtitle =>
      'Lotti verifică lista de modele a acestui furnizor la câteva ore și vă anunță când apare un model care nu era acolo înainte.';

  @override
  String get aiModelWatchToggleTitle => 'Anunțați-mă despre modele noi';

  @override
  String get aiOllamaInstallButton => 'Instalați';

  @override
  String get aiOllamaInstallCommandHint =>
      'Pentru a-l instala, rulați această comandă în terminal:';

  @override
  String get aiOllamaInstallDiskFull =>
      'Discul este plin. Eliberați spațiu și încercați din nou.';

  @override
  String aiOllamaInstallFailed(String error) {
    return 'Instalarea a eșuat: $error';
  }

  @override
  String get aiOllamaInstallGeneric =>
      'Ceva nu a funcționat. Verificați instalarea Ollama și încercați din nou.';

  @override
  String get aiOllamaInstalling => 'Se instalează modelul…';

  @override
  String get aiOllamaInstallModelNotFound =>
      'Modelul nu a fost găsit în biblioteca Ollama.';

  @override
  String get aiOllamaInstallQuestion => 'Îl instalați acum din Lotti?';

  @override
  String get aiOllamaInstallServerUnreachable =>
      'Serverul Ollama nu poate fi accesat. Rulează?';

  @override
  String aiOllamaInstallStartFailed(int status) {
    return 'Ollama nu a putut porni descărcarea (HTTP $status).';
  }

  @override
  String get aiOllamaInstallTimedOut =>
      'Descărcarea a durat prea mult. Verificați conexiunea și încercați din nou.';

  @override
  String aiOllamaModelInstalledSuccessfully(String modelName) {
    return 'Modelul „$modelName” a fost instalat cu succes!';
  }

  @override
  String aiOllamaModelNotInstalledMessage(String model) {
    return 'Modelul „$model” nu este instalat.';
  }

  @override
  String get aiOllamaModelNotInstalledTitle => 'Modelul nu este instalat';

  @override
  String get aiOllamaProviderMissing =>
      'Nu este configurat niciun furnizor Ollama. Adăugați unul în setări.';

  @override
  String get aiPickProviderBadgeDesktopOnly => 'DOAR DESKTOP';

  @override
  String get aiPickProviderBadgeNew => 'NOU';

  @override
  String get aiPickProviderBadgeRecommended => 'RECOMANDAT';

  @override
  String get aiPickProviderContinueButton => 'Continuați';

  @override
  String get aiPickProviderDontShowAgainButton => 'Nu mai afișați';

  @override
  String get aiPickProviderFooterHint =>
      'Puteți adăuga mai mulți furnizori mai târziu în Setări → AI. Cheia dvs. API este stocată local.';

  @override
  String get aiPickProviderModalTitle => 'Configurați funcțiile AI';

  @override
  String get aiPickProviderSubtitle =>
      'Alegeți un furnizor pentru a începe. Vom configura modelele și un profil de pornire automat.';

  @override
  String get aiProfileCardInUseBadge => 'În uz';

  @override
  String get aiProfileModelPickerSearchHint => 'Căutați modele…';

  @override
  String get aiProfileSlotModelMissing => 'lipsește';

  @override
  String get aiProviderAlibabaName => 'Alibaba Cloud (Qwen)';

  @override
  String get aiProviderAnthropicName => 'Anthropic Claude';

  @override
  String get aiProviderCardDraftBadge => 'SCHIȚĂ';

  @override
  String get aiProviderCardFixButton => 'Remediați';

  @override
  String aiProviderCardModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de modele',
      few: '$count modele',
      one: '1 model',
    );
    return '$_temp0';
  }

  @override
  String aiProviderCardModelCountWithLastUsed(int count, String lastUsed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de modele · folosite ultima dată $lastUsed',
      few: '$count modele · folosite ultima dată $lastUsed',
      one: '1 model · folosit ultima dată $lastUsed',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardOllamaHint => 'Asigurați-vă că Ollama rulează';

  @override
  String aiProviderCardStatusConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Conectat · $count de modele',
      few: 'Conectat · $count modele',
      one: 'Conectat · 1 model',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardStatusConnectedShort => 'Conectat';

  @override
  String get aiProviderCardStatusInvalidKey => 'Cheie nevalidă';

  @override
  String get aiProviderCardStatusOffline =>
      'Deconectat · Asigurați-vă că Ollama rulează';

  @override
  String get aiProviderCardStatusOfflineShort => 'Deconectat';

  @override
  String get aiProviderConnectBackToProviders => 'Înapoi la furnizori';

  @override
  String get aiProviderConnectBreadcrumbAdd => 'Adăugați furnizor';

  @override
  String get aiProviderConnectFieldBaseUrlHint =>
      'Lăsați necompletat pentru a folosi punctul final implicit';

  @override
  String get aiProviderConnectFieldBaseUrlLabelOptional =>
      'URL de bază (opțional)';

  @override
  String get aiProviderConnectFieldBaseUrlPlaceholder =>
      'https://api.example.com';

  @override
  String get aiProviderConnectFieldDisplayNameHint =>
      'Apare în lista dvs. de furnizori';

  @override
  String get aiProviderConnectionCheckingLabel =>
      'Se verifică cheia, se listează modelele disponibile…';

  @override
  String aiProviderConnectionFailedBadResponseDetail(String type) {
    return 'Formă de răspuns neașteptată: $type';
  }

  @override
  String aiProviderConnectionFailedHttpDetail(int status, String message) {
    return 'HTTP $status · $message';
  }

  @override
  String get aiProviderConnectionFailedInvalidBaseUrlDetail =>
      'URL-ul de bază trebuie să includă schema http(s) și gazda (de ex. https://api.example.com)';

  @override
  String aiProviderConnectionFailedNetworkDetail(String message) {
    return '$message';
  }

  @override
  String get aiProviderConnectionFailedTimeoutDetail => 'Cererea a expirat';

  @override
  String aiProviderConnectionFailedTitle(String providerName) {
    return 'Nu s-a putut accesa $providerName. Verificați cheia sau rețeaua dvs.';
  }

  @override
  String get aiProviderConnectionRetestButton => 'Retestați';

  @override
  String get aiProviderConnectionRetryButton => 'Reîncercați';

  @override
  String aiProviderConnectionVerifiedSubtitle(int count, int ms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de modele disponibile în contul dvs. · răspuns în $ms ms',
      few: '$count modele disponibile în contul dvs. · răspuns în $ms ms',
      one: '1 model disponibil în contul dvs. · răspuns în $ms ms',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderConnectionVerifiedTitle => 'Conexiune verificată';

  @override
  String aiProviderConnectKeyHelperLink(String url) {
    return 'Obțineți o cheie la $url';
  }

  @override
  String get aiProviderConnectKeyHiddenLabel => 'Ascunsă';

  @override
  String get aiProviderConnectKeyPrivacyHint =>
      'Cheia dvs. API nu părăsește niciodată dispozitivul.';

  @override
  String aiProviderConnectPageTitle(String providerName) {
    return 'Conectați $providerName';
  }

  @override
  String get aiProviderConnectSaveAndContinue => 'Salvați și continuați';

  @override
  String get aiProviderConnectSaveAsDraft => 'Salvați ca schiță';

  @override
  String get aiProviderConnectSavedAsDraftToast => 'Salvată ca schiță';

  @override
  String get aiProviderConnectStepChoose => 'Alegeți furnizorul';

  @override
  String get aiProviderConnectStepConnect => 'Conectați';

  @override
  String get aiProviderConnectStepReview => 'Verificați';

  @override
  String get aiProviderDetailAddModelButton => 'Adăugați un model';

  @override
  String get aiProviderDetailApiKeyLabel => 'Cheie API';

  @override
  String get aiProviderDetailBackTooltip => 'Înapoi';

  @override
  String get aiProviderDetailBaseUrlLabel => 'URL de bază';

  @override
  String get aiProviderDetailConnectionTitle => 'Conexiune';

  @override
  String get aiProviderDetailDangerZoneTitle => 'Zonă periculoasă';

  @override
  String get aiProviderDetailDisplayNameLabel => 'Nume afișat';

  @override
  String get aiProviderDetailEditButton => 'Editare';

  @override
  String get aiProviderDetailEditTooltip => 'Editare furnizor';

  @override
  String get aiProviderDetailLoadError =>
      'Acest furnizor nu a putut fi încărcat. Încercați din nou din setările AI.';

  @override
  String get aiProviderDetailMissingMessage =>
      'Acest furnizor nu mai este disponibil.';

  @override
  String aiProviderDetailModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modele · $count',
      few: 'Modele · $count',
      one: 'Modele · 1',
      zero: 'Modele',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderDetailNoModelsMessage =>
      'Niciun model încă. Adăugați unul pentru a utiliza acest furnizor.';

  @override
  String get aiProviderDetailPageTitle => 'Detalii furnizor';

  @override
  String get aiProviderDetailProfilesUsingTitle =>
      'Profiluri care folosesc acest furnizor';

  @override
  String get aiProviderDetailRemoveButton => 'Eliminați furnizorul';

  @override
  String get aiProviderDetailRemoveDescription =>
      'Ștergeți furnizorul și toate modelele care depind de el. Această acțiune este ireversibilă.';

  @override
  String get aiProviderDetailRemoveTitle => 'Eliminați acest furnizor';

  @override
  String get aiProviderDetailValueUnset => 'Nesetat';

  @override
  String get aiProviderElevenLabsName => 'ElevenLabs';

  @override
  String get aiProviderGeminiName => 'Google Gemini';

  @override
  String get aiProviderGenericOpenAiName => 'Compatibil OpenAI';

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
  String get aiProviderSherpaName => 'sherpa-onnx (pe dispozitiv)';

  @override
  String get aiProviderTaglineAlibaba =>
      'Modele Qwen · multimodal · context lung';

  @override
  String get aiProviderTaglineAnthropic => 'Familia Claude · context lung';

  @override
  String get aiProviderTaglineElevenLabs =>
      'Voci naturale pentru citirea cu voce tare';

  @override
  String get aiProviderTaglineGemini => 'Multimodal · transcriere audio';

  @override
  String get aiProviderTaglineMelious =>
      'Găzduit în UE · catalog dinamic · rutare eco';

  @override
  String get aiProviderTaglineOllama => 'Rulează local · fără apeluri în cloud';

  @override
  String get aiProviderTaglineOmlx =>
      'Inferență MLX locală · compatibilă OpenAI';

  @override
  String get aiProviderTaglineOpenAi => 'Familia GPT · vision + raționament';

  @override
  String get aiProviderTinyAsrName => 'TinyASR (pe dispozitiv)';

  @override
  String get aiProviderUnknownName => 'Furnizor AI';

  @override
  String get aiProviderVoxtralName => 'Voxtral (local)';

  @override
  String get aiProviderWhisperName => 'Whisper (local)';

  @override
  String get aiResponseDeleteCancel => 'Anulați';

  @override
  String get aiResponseDeleteConfirm => 'Ștergeți';

  @override
  String get aiResponseDeleteError =>
      'Eșec la ștergerea răspunsului AI. Vă rugăm să încercați din nou.';

  @override
  String get aiResponseDeleteTitle => 'Ștergeți răspunsul AI';

  @override
  String get aiResponseDeleteWarning =>
      'Sigur doriți să ștergeți acest răspuns AI? Această acțiune nu poate fi anulată.';

  @override
  String get aiResponseShowLess => 'Afișați mai puțin';

  @override
  String get aiResponseShowMore => 'Afișați mai mult';

  @override
  String get aiRunningActivityOpenProgress => 'Afișați progresul AI';

  @override
  String get aiRunningAnalyzingImage => 'Se analizează imaginea';

  @override
  String get aiRunningGeneratingImage => 'Se generează imaginea';

  @override
  String get aiRunningSummarizingRecording => 'Se rezumă înregistrarea';

  @override
  String get aiRunningTranscribingAudio => 'Se transcrie audio';

  @override
  String get aiRunningWorking => 'AI lucrează';

  @override
  String get aiRunningWritingPrompt => 'Se scrie un prompt';

  @override
  String get aiSettingsAddedLabel => 'Adăugat';

  @override
  String get aiSettingsAddModelButton => 'Adăugați un model';

  @override
  String get aiSettingsAddModelErrorDescription =>
      'A apărut o eroare la adăugarea modelului. Încercați din nou.';

  @override
  String get aiSettingsAddModelErrorTitle => 'Modelul nu a putut fi adăugat';

  @override
  String get aiSettingsAddModelTooltip =>
      'Adăugați acest model la furnizorul dvs.';

  @override
  String get aiSettingsAddProfileButton => 'Adăugați un profil';

  @override
  String get aiSettingsAddProviderButton => 'Adăugați un furnizor';

  @override
  String get aiSettingsAddSkillButton => 'Adăugați o abilitate de scriere';

  @override
  String get aiSettingsAgentWakeConcurrencyDescription =>
      'Alegeți câți agenți diferiți pot rula inferențe simultan. Valorile mai mari oferă răspunsuri mai rapide, dar folosesc mai multă capacitate a furnizorului și a dispozitivului dvs.';

  @override
  String get aiSettingsAgentWakeConcurrencyLabel =>
      'Activări simultane ale agenților';

  @override
  String get aiSettingsClearAllFiltersTooltip => 'Ștergeți toate filtrele';

  @override
  String get aiSettingsClearFiltersButton => 'Ștergeți';

  @override
  String get aiSettingsCounterModels => 'Modele';

  @override
  String get aiSettingsCounterProfiles => 'Profile';

  @override
  String get aiSettingsCounterProviders => 'Furnizori';

  @override
  String get aiSettingsDefaultProfileDescription =>
      'Profil de rezervă pentru agenții fără un model configurat pe acest dispozitiv.';

  @override
  String get aiSettingsDefaultWakeCadenceDescription =>
      'Cât de des se actualizează singuri asistenții sarcinilor atunci când nici sarcina, nici categoria ei nu stabilesc acest lucru. „Cel mult o dată pe oră” se actualizează totuși imediat după o înregistrare, un cronometru oprit sau o sarcină marcată ca finalizată și în decurs de un minut după o imagine.';

  @override
  String get aiSettingsEmptyDescription =>
      'Adăugați unul pentru a debloca transcrierea, recunoașterea de imagini, generarea de imagini și căutarea semantică.';

  @override
  String get aiSettingsEmptyTitle => 'Încă niciun furnizor';

  @override
  String aiSettingsFilterByCapabilityTooltip(String capability) {
    return 'Filtrați după capabilitatea $capability';
  }

  @override
  String aiSettingsFilterByProviderTooltip(String provider) {
    return 'Filtrați după $provider';
  }

  @override
  String get aiSettingsFilterByReasoningTooltip =>
      'Filtrați după capacitatea de raționament';

  @override
  String get aiSettingsFtueBannerDescription =>
      'Durează aproximativ un minut. Lotti va configura modelele și un profil inițial pentru dvs.';

  @override
  String get aiSettingsFtueBannerStartButton => 'Începeți configurarea';

  @override
  String get aiSettingsFtueBannerTitle => 'Adăugați primul dvs. furnizor AI';

  @override
  String get aiSettingsModalityAudio => 'Audio';

  @override
  String get aiSettingsModalityText => 'Text';

  @override
  String get aiSettingsModalityVision => 'Viziune';

  @override
  String get aiSettingsNoDefaultProfile => 'Niciun profil implicit';

  @override
  String get aiSettingsNoModelsConfigured => 'Niciun model AI configurat';

  @override
  String get aiSettingsNoProvidersConfigured => 'Niciun furnizor AI configurat';

  @override
  String get aiSettingsPageLead =>
      'Configurați furnizorii AI, modelele pe care Lotti le poate apela și profilurile de inferență care decid ce model gestionează fiecare sarcină.';

  @override
  String get aiSettingsPageTitle => 'Setări AI';

  @override
  String get aiSettingsReasoningLabel => 'Raționament';

  @override
  String get aiSettingsRemoveModelTooltip =>
      'Eliminați acest model de la furnizorul dvs.';

  @override
  String get aiSettingsSearchHint => 'Căutați în setările AI';

  @override
  String get aiSettingsSearchHintShort => 'Căutați';

  @override
  String get aiSettingsTabModels => 'Modele';

  @override
  String get aiSettingsTabProfiles => 'Profile';

  @override
  String get aiSettingsTabProviders => 'Furnizori';

  @override
  String get aiSettingsTabSkills => 'Abilități de scriere';

  @override
  String get aiSetupPreviewAcceptButton => 'Acceptați și finalizați';

  @override
  String get aiSetupPreviewAlreadyAddedSectionLabel => 'Deja adăugate';

  @override
  String aiSetupPreviewCategoryFooter(String categoryName) {
    return 'Configurați categoria de test $categoryName pentru a o încerca.';
  }

  @override
  String aiSetupPreviewConnectedHeader(String providerName) {
    return '$providerName conectat';
  }

  @override
  String get aiSetupPreviewCustomizeButton => 'Personalizați';

  @override
  String get aiSetupPreviewLead =>
      'Verificați ce va adăuga Lotti. Debifați ce nu doriți — puteți configura manual mai târziu oricând.';

  @override
  String get aiSetupPreviewLiveBadge => 'În direct';

  @override
  String aiSetupPreviewModalTitle(String providerName) {
    return 'Configurare $providerName';
  }

  @override
  String get aiSetupPreviewModelsSectionLabel => 'Modele';

  @override
  String get aiSetupPreviewProfileSectionLabel => 'Profil de inferență';

  @override
  String get aiSetupPreviewProfileSetActiveBadge => 'Activați';

  @override
  String aiSetupResultBulletCategoryCreated(String categoryName) {
    return 'Categoria de test $categoryName a fost configurată';
  }

  @override
  String aiSetupResultBulletCategoryReused(String categoryName) {
    return 'Se reutilizează categoria de test existentă $categoryName';
  }

  @override
  String aiSetupResultBulletModels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de modele configurate',
      few: '$count modele configurate',
      one: '1 model configurat',
    );
    return '$_temp0';
  }

  @override
  String aiSetupResultBulletProfile(String profileName) {
    return 'Profil de inferență $profileName creat';
  }

  @override
  String aiSetupResultErrorsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de probleme',
      few: '$count probleme',
      one: '1 problemă',
    );
    return '$_temp0 la configurare';
  }

  @override
  String aiSetupResultHeader(String providerName) {
    return '$providerName este conectat';
  }

  @override
  String aiSetupResultKnownModelsMissing(String providerName) {
    return 'Nu s-au putut găsi configurațiile de model necesare pentru $providerName';
  }

  @override
  String get aiSetupResultLead =>
      'Am configurat totul pentru dvs. Funcțiile AI sunt gata de utilizat în jurnalul dvs.';

  @override
  String aiSetupResultModalTitle(String providerName) {
    return '$providerName gata';
  }

  @override
  String get aiSetupResultStartUsingButton => 'Începeți să utilizați AI';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Creează modele, prompturi și o categorie de test optimizate';

  @override
  String aiSetupWizardDescription(String providerName) {
    return 'Configurează sau actualizează modele, prompturi și categoria de test pentru $providerName';
  }

  @override
  String get aiSetupWizardRunButton => 'Rulați configurarea';

  @override
  String get aiSetupWizardRunLabel => 'Rulați asistentul de configurare';

  @override
  String get aiSetupWizardRunningButton => 'Se rulează...';

  @override
  String get aiSetupWizardSafeToRunMultiple =>
      'Poate fi rulat de mai multe ori - elementele existente vor fi păstrate';

  @override
  String get aiSetupWizardTitle => 'Asistent de configurare AI';

  @override
  String get aiSkillNoProfileConfigured =>
      'Nu este configurat niciun profil AI pentru această intrare, așa că nu s-a putut rula nimic.';

  @override
  String get aiSummaryLoadFailed =>
      'Agentul acestei sarcini nu a putut fi încărcat';

  @override
  String get aiSummaryPlayTooltip => 'Citiți rezumatul';

  @override
  String get aiSummaryPreparingTooltip => 'Se pregătește audio';

  @override
  String get aiSummaryRetry => 'Încercați din nou';

  @override
  String get aiSummarySpeakTooltip => 'Citiți rezumatul local cu voce tare';

  @override
  String get aiSummaryStopTooltip => 'Opriți';

  @override
  String get aiSummaryThinkingLabel => 'Se gândește…';

  @override
  String get aiSummaryTtsUnavailable => 'Sinteza vocală nu este disponibilă';

  @override
  String get aiTaskSummaryTitle => 'Rezumatul sarcinii AI';

  @override
  String get aiTranscriptionNoModelConfigured =>
      'Încă nu este configurat niciun model de transcriere vocală, așa că această înregistrare nu a putut fi transcrisă. Adăugați unul în setările AI, apoi apăsați Reîncercați.';

  @override
  String get aiTranscriptionPickerDefaultBadge => 'Implicit';

  @override
  String get aiTranscriptionPickerTitle =>
      'Alegeți un model pentru transcriere';

  @override
  String get apiKeyAddPageTitle => 'Adăugați un furnizor';

  @override
  String get apiKeyAuthenticationDescription => 'Securizați conexiunea API';

  @override
  String get apiKeyAuthenticationTitle => 'Autentificare';

  @override
  String get apiKeyAvailableModelsDescription =>
      'Adăugați rapid modele preconfigurate pentru acest furnizor';

  @override
  String get apiKeyAvailableModelsTitle => 'Modele disponibile';

  @override
  String get apiKeyBaseUrlLabel => 'URL de bază';

  @override
  String get apiKeyDisplayNameHint => 'Introduceți un nume prietenos';

  @override
  String get apiKeyDisplayNameLabel => 'Nume afișat';

  @override
  String get apiKeyDynamicModelsDescription =>
      'Căutați în catalogul live de modele al acestui furnizor și adăugați orice model';

  @override
  String get apiKeyEditGoBackButton => 'Înapoi';

  @override
  String get apiKeyEditLoadError =>
      'Eșec la încărcarea configurației cheii API';

  @override
  String get apiKeyEditLoadErrorRetry =>
      'Vă rugăm să încercați din nou sau să contactați asistența';

  @override
  String get apiKeyEditPageTitle => 'Editați furnizorul';

  @override
  String get apiKeyHideTooltip => 'Ascunde cheia API';

  @override
  String get apiKeyInputHint => 'Introduceți cheia API';

  @override
  String get apiKeyInputLabel => 'Cheie API';

  @override
  String apiKeyKnownModelInputLabel(String modalities) {
    return 'Intrare: $modalities';
  }

  @override
  String apiKeyKnownModelOutputLabel(String modalities) {
    return 'Ieșire: $modalities';
  }

  @override
  String get apiKeyProviderConfigDescription =>
      'Configurați setările furnizorului dvs. de inferență AI';

  @override
  String get apiKeyProviderConfigTitle => 'Configurare furnizor';

  @override
  String get apiKeyProviderTypeHint => 'Selectați un tip de furnizor';

  @override
  String get apiKeyProviderTypeLabel => 'Tip furnizor';

  @override
  String get apiKeyShowTooltip => 'Afișați cheia API';

  @override
  String get appClosingMessage => 'Se salvează totul. Vă rugăm să așteptați.';

  @override
  String get appClosingTitle => 'Se închide Lotti…';

  @override
  String get audioPlayerPause => 'Întrerupeți redarea';

  @override
  String get audioPlayerPlay => 'Redați înregistrarea';

  @override
  String audioPlayerPosition(String current, String total) {
    return '$current din $total';
  }

  @override
  String get audioPlayerSeekHint =>
      'Glisați în sus sau în jos pentru derulare; atingeți sau trageți pentru navigare.';

  @override
  String audioPlayerSpeed(String speed) {
    return 'Viteza de redare, $speed';
  }

  @override
  String get audioPlayerTimeline => 'Cronologie audio';

  @override
  String get audioPlayerWaveform => 'Formă de undă audio';

  @override
  String get audioRecordingDiscardDialogBody =>
      'Această înregistrare va fi ștearsă. Nu se va crea nicio intrare audio, transcriere sau rezumat al sarcinii.';

  @override
  String get audioRecordingDiscardDialogCancel => 'Continuați înregistrarea';

  @override
  String get audioRecordingDiscardDialogConfirm => 'Renunțați';

  @override
  String get audioRecordingDiscardDialogTitle => 'Renunțați la înregistrare?';

  @override
  String get audioRecordingLive => 'Înregistrarea a început';

  @override
  String get audioRecordingPause => 'Pauză';

  @override
  String get audioRecordingResume => 'Reluare';

  @override
  String get audioRecordings => 'Înregistrări audio';

  @override
  String get audioRecordingStop => 'Opriți';

  @override
  String get avatarCropHint =>
      'Trageți pentru a muta · apropiați degetele pentru zoom';

  @override
  String get avatarCropPreviewLabel => 'Așa va arăta în listă';

  @override
  String get avatarCropTitle => 'Alegeți fața';

  @override
  String get avatarCropUse => 'Folosiți fotografia';

  @override
  String backfillAdvancedRecoveryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acțiuni',
      one: '1 acțiune',
    );
    return '$_temp0';
  }

  @override
  String get backfillAdvancedRecoveryTitle => 'Recuperare avansată';

  @override
  String get backfillAskPeersConfirmAccept => 'Întreabă colegii';

  @override
  String backfillAskPeersConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Aceasta resetează cele $count de intrări nerezolvabile din jurnalul de secvență înapoi la lipsă, astfel încât parcurgerea normală de completare să întrebe din nou colegii. Colegii care încă au datele vor răspunde; intrările cu adevărat irecuperabile vor fi retrase din nou după fereastra de amnistie de 7 zile.',
      few:
          'Aceasta resetează cele $count intrări nerezolvabile din jurnalul de secvență înapoi la lipsă, astfel încât parcurgerea normală de completare să întrebe din nou colegii. Colegii care încă au datele vor răspunde; intrările cu adevărat irecuperabile vor fi retrase din nou după fereastra de amnistie de 7 zile.',
      one: 'Aceasta resetează 1 intrare nerezolvabilă din jurnalul de secvență înapoi la lipsă, astfel încât parcurgerea normală de completare să întrebe din nou colegii. Colegii care încă au datele vor răspunde; intrările cu adevărat irecuperabile vor fi retrase din nou după fereastra de amnistie de 7 zile.',
    );
    return '$_temp0';
  }

  @override
  String get backfillAskPeersConfirmTitle =>
      'Întrebați din nou colegii pentru intrări nerezolvabile?';

  @override
  String get backfillAskPeersDescription =>
      'Resetează fiecare intrare nerezolvabilă din jurnalul de secvență înapoi la lipsă și lasă parcurgerea normală de completare să întrebe din nou colegii.';

  @override
  String get backfillAskPeersProcessing => 'Se redeschide…';

  @override
  String get backfillAskPeersTitle => 'Întreabă colegii pentru nerezolvabile';

  @override
  String backfillAskPeersTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Întreabă colegii pentru $count de intrări',
      few: 'Întreabă colegii pentru $count intrări',
      one: 'Întreabă colegii pentru 1 intrare',
    );
    return '$_temp0';
  }

  @override
  String get backfillCatchUpDescription =>
      'Solicitați acum colegilor intrările lipsă recente.';

  @override
  String get backfillClocksDescription =>
      'Adăugați un ceas vectorial definițiilor de setări (categorii, etichete, obiceiuri, panouri, mărimi măsurabile și termeni din dicționar), legăturilor între intrări, entităților și legăturilor agenților salvate fără unul, pentru ca celelalte dispozitive să le poată ordona și primi. Este suficient să rulați operațiunea pe un singur dispozitiv.';

  @override
  String get backfillClocksFailed =>
      'Ceasurile vectoriale nu au putut fi reparate';

  @override
  String get backfillClocksTitle => 'Ceasuri vectoriale';

  @override
  String get backfillClocksTrigger => 'Reparați ceasurile vectoriale';

  @override
  String backfillDevicesMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ID-uri dispozitive',
      one: '1 ID dispozitiv',
    );
    return '$_temp0';
  }

  @override
  String get backfillManualDescription =>
      'Solicitați toate intrările lipsă indiferent de vechime. Folosiți această opțiune pentru a recupera lacune de sincronizare mai vechi.';

  @override
  String get backfillManualProcessing => 'Se procesează...';

  @override
  String get backfillManualTitle => 'Completare manuală';

  @override
  String get backfillManualTrigger => 'Solicitați intrările lipsă';

  @override
  String get backfillRecordsAgentEntities => 'Entități ale agenților';

  @override
  String get backfillRecordsAgentLinks => 'Legături ale agenților';

  @override
  String get backfillRecordsAiConfigs => 'Setări AI';

  @override
  String get backfillRecordsConsumptionEvents => 'Evenimente de utilizare AI';

  @override
  String get backfillRecordsDefinitions => 'Definiții de setări';

  @override
  String get backfillRecordsEmbeddingVectors => 'Încorporări';

  @override
  String get backfillRecordsEmbeddingVectorsHeld => 'Încorporări în așteptare';

  @override
  String get backfillRecordsEntryLinks => 'Legături între intrări';

  @override
  String get backfillRecordsHint =>
      'Inclusiv cele șterse. Dispozitivele sincronizate afișează aici aceleași numere; contoarele urmărite pot diferi între ele.';

  @override
  String get backfillRecordsJournal => 'Intrări în jurnal';

  @override
  String get backfillRecordsNotifications => 'Notificări';

  @override
  String get backfillRecordsTitle => 'Înregistrări pe acest dispozitiv';

  @override
  String get backfillReRequestDescription =>
      'Solicitați din nou intrările cerute, dar care nu au fost primite niciodată. Folosiți această opțiune când răspunsurile sunt blocate.';

  @override
  String get backfillReRequestProcessing => 'Se resolicită...';

  @override
  String get backfillReRequestTitle =>
      'Solicitați din nou elementele în așteptare';

  @override
  String get backfillReRequestTrigger =>
      'Solicitați din nou intrările în așteptare';

  @override
  String get backfillResetUnresolvableDescription =>
      'Resetați intrările marcate ca nerezolvabile la starea lipsă, pentru a putea fi solicitate din nou. Utilizați această opțiune după repopularea jurnalului de secvență.';

  @override
  String get backfillResetUnresolvableProcessing => 'Se resetează...';

  @override
  String get backfillResetUnresolvableTitle => 'Resetare nerezolvabile';

  @override
  String get backfillResetUnresolvableTrigger =>
      'Resetați intrările nerezolvabile';

  @override
  String get backfillRetireStuckConfirmAccept => 'Retrageți acum';

  @override
  String backfillRetireStuckConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Marcați cele $count de intrări deschise în prezent (lipsă sau solicitate) din jurnalul de secvență ca nerezolvabile. Folosiți această opțiune pentru a debloca marcajul când intrările sunt blocate de ceva vreme, fără ca fereastra de amnistie de 7 zile să fi expirat. Intrările pot fi recuperate dacă datele lor ajung ulterior pe disc cu un ceas vectorial valid.',
      few:
          'Marcați cele $count intrări deschise în prezent (lipsă sau solicitate) din jurnalul de secvență ca nerezolvabile. Folosiți această opțiune pentru a debloca marcajul când intrările sunt blocate de ceva vreme, fără ca fereastra de amnistie de 7 zile să fi expirat. Intrările pot fi recuperate dacă datele lor ajung ulterior pe disc cu un ceas vectorial valid.',
      one: 'Marcați 1 intrare deschisă în prezent (lipsă sau solicitată) din jurnalul de secvență ca nerezolvabilă. Folosiți această opțiune pentru a debloca marcajul când intrările sunt blocate de ceva vreme, fără ca fereastra de amnistie de 7 zile să fi expirat. Intrările pot fi recuperate dacă datele lor ajung ulterior pe disc cu un ceas vectorial valid.',
    );
    return '$_temp0';
  }

  @override
  String get backfillRetireStuckConfirmTitle =>
      'Retrageți acum intrările blocate?';

  @override
  String get backfillRetireStuckDescription =>
      'Forțați fiecare intrare deschisă în prezent, lipsă sau solicitată, din jurnalul de secvență să devină nerezolvabilă. Această acțiune sare peste amnistia de 7 zile; folosiți-o numai pentru rândurile blocate care împiedică avansarea marcajului.';

  @override
  String get backfillRetireStuckProcessing => 'Se retrage…';

  @override
  String get backfillRetireStuckTitle => 'Retrageți intrările blocate';

  @override
  String backfillRetireStuckTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retrageți $count de intrări blocate',
      few: 'Retrageți $count intrări blocate',
      one: 'Retrageți 1 intrare blocată',
    );
    return '$_temp0';
  }

  @override
  String get backfillStatsBackfilled => 'Completat';

  @override
  String get backfillStatsBurned => 'Anulat';

  @override
  String get backfillStatsByDevice => 'Contoare urmărite pe dispozitiv';

  @override
  String get backfillStatsDeleted => 'Șters';

  @override
  String get backfillStatsMissing => 'Lipsă';

  @override
  String get backfillStatsNoData =>
      'Nu există date de sincronizare disponibile';

  @override
  String get backfillStatsReceived => 'Primit';

  @override
  String get backfillStatsRefresh => 'Actualizează statisticile';

  @override
  String get backfillStatsRequested => 'Solicitat';

  @override
  String get backfillStatsSkipped => 'Omis';

  @override
  String backfillStatsThisDevice(String name) {
    return '$name (acest dispozitiv)';
  }

  @override
  String get backfillStatsTitle => 'Statistici de sincronizare';

  @override
  String get backfillStatsTrackedCounters => 'Contoare urmărite';

  @override
  String get backfillStatsUnresolvable => 'Nerezolvabil';

  @override
  String get backfillStatusInboundQueue => 'Coadă de intrare';

  @override
  String get backfillStatusMissing => 'Lipsă';

  @override
  String get backfillToggleDescription =>
      'Solicită intrările lipsă din ultimele 24 de ore.';

  @override
  String get backfillToggleTitle => 'Completare automată';

  @override
  String get basicSettings => 'Setări de bază';

  @override
  String get calendarHasPlanLabel => 'Are un plan';

  @override
  String get calendarTodayLabel => 'Astăzi';

  @override
  String get cancelButton => 'Anulați';

  @override
  String get categoryActiveDescription =>
      'Categoriile inactive nu vor apărea în listele de selecție';

  @override
  String get categoryActiveSwitchDescription => 'Selectabil pentru intrări noi';

  @override
  String get categoryAgentWakeCadenceDescription =>
      'Se aplică fiecărei sarcini din această categorie care nu are un ritm propriu, inclusiv sarcinilor existente.';

  @override
  String get categoryAiDefaultsDescription =>
      'Setați profilul AI și șablonul de agent implicit pentru sarcinile noi din această categorie';

  @override
  String get categoryAiDefaultsTitle => 'Setări implicite AI';

  @override
  String get categoryAutomaticAgentWakesDescription =>
      'Lăsați asistentul din această categorie să se actualizeze singur când o sarcină se modifică. Se aplică sarcinilor noi; cele existente își păstrează propria setare.';

  @override
  String get categoryAutomaticAgentWakesLabel => 'Treziți asistentul automat';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Transcrie automat audio nou, analizează imaginile noi, rezumă pull requesturile și descrie documentele pe care le editați din această categorie';

  @override
  String get categoryAutomaticInferenceLabel => 'Inferență automată';

  @override
  String get categoryCreationError =>
      'Nu s-a putut crea categoria. Vă rugăm să încercați din nou.';

  @override
  String get categoryCrumbMovedOut => 'Fără categorie';

  @override
  String categoryCrumbMovedTo(String category) {
    return 'Acum în $category';
  }

  @override
  String get categoryDayPlanDescription =>
      'Faceți această categorie disponibilă pentru selecție în planul zilei';

  @override
  String get categoryDayPlanLabel => 'Planificarea zilei';

  @override
  String get categoryDefaultEventTemplateHint => 'Selectați un șablon…';

  @override
  String get categoryDefaultEventTemplateLabel =>
      'Șablon implicit de agent de eveniment';

  @override
  String get categoryDefaultLanguageDescription =>
      'Setați o limbă implicită pentru sarcinile din această categorie';

  @override
  String get categoryDefaultProfileHint => 'Selectați un profil…';

  @override
  String get categoryDefaultTemplateHint => 'Selectați un șablon…';

  @override
  String get categoryDefaultTemplateLabel => 'Șablon de agent implicit';

  @override
  String get categoryDeleteConfirm => 'Da, ștergeți această categorie';

  @override
  String get categoryDeleteConfirmation =>
      'Această acțiune nu poate fi anulată. Toate intrările din această categorie vor fi păstrate, dar nu vor mai fi categorizate.';

  @override
  String get categoryDeleteTitle => 'Ștergeți categoria?';

  @override
  String get categoryFavoriteBadgeLabel => 'Favorită';

  @override
  String get categoryFavoriteDescription =>
      'Marcați această categorie ca favorită';

  @override
  String get categoryIconChooseHint => 'Alegeți o pictogramă';

  @override
  String get categoryIconCreateHint => 'Alegeți o pictogramă';

  @override
  String get categoryIconEditHint => 'Alegeți altă pictogramă';

  @override
  String get categoryIconLabel => 'Pictogramă';

  @override
  String get categoryIconPickerTitle => 'Alegere pictogramă';

  @override
  String get categoryKnowledgeBriefHint =>
      'Aplicație Flutter, depozit la github.com/…, teste cu make test, …';

  @override
  String get categoryKnowledgeBriefLabel => 'Cunoștințe despre categorie';

  @override
  String get categoryKnowledgeBriefSectionDescription =>
      'Ce ar trebui să știe fiecare prompt AI pentru sarcinile din această categorie: despre ce este vorba, unde se află codul, convenții, capcane. Este preluat cuvânt cu cuvânt.';

  @override
  String get categoryKnowledgeBriefSectionTitle =>
      'Cunoștințe despre categorie';

  @override
  String get categoryNameRequired => 'Numele categoriei este obligatoriu';

  @override
  String get categoryNotFound => 'Categorie negăsită';

  @override
  String get categoryPrivateBadgeLabel => 'Privată';

  @override
  String get categoryPrivateDescription =>
      'Vizibil doar când intrările private sunt afișate';

  @override
  String get categorySearchPlaceholder => 'Căutați categorii…';

  @override
  String get changeSetCardTitle => 'Modificări propuse';

  @override
  String get changeSetConfirmAll => 'Confirmați toate';

  @override
  String get changeSetConfirmError => 'Modificarea nu a putut fi aplicată';

  @override
  String get changeSetItemConfirmed => 'Modificare aplicată';

  @override
  String changeSetItemConfirmedWithWarning(String warning) {
    return 'Aplicată cu avertisment: $warning';
  }

  @override
  String get changeSetItemRejected => 'Modificare respinsă';

  @override
  String changeSetPendingCount(int count) {
    return '$count în așteptare';
  }

  @override
  String get changeSetSwipeConfirm => 'Confirmați';

  @override
  String get changeSetSwipeReject => 'Respingeți';

  @override
  String get chatInputCancelRealtime => 'Anulați (Esc)';

  @override
  String get chatInputCancelRecording => 'Anulați înregistrarea (Esc)';

  @override
  String get chatInputConfigureModel => 'Configurați modelul';

  @override
  String get chatInputFinishRecording => 'Gata — citiți înainte de a trimite';

  @override
  String get chatInputHintDefault =>
      'Întreabă despre sarcinile și productivitatea ta...';

  @override
  String get chatInputHintSelectModel =>
      'Selectați un model pentru a începe conversația';

  @override
  String get chatInputKeyboardHint =>
      'Enter trimite · Shift+Enter pentru un rând nou';

  @override
  String get chatInputListening => 'Ascultă...';

  @override
  String get chatInputMentionsLabel => 'Sugestii';

  @override
  String get chatInputNoAudioRecorded =>
      'Nu s-a înregistrat niciun sunet. Încercați din nou.';

  @override
  String get chatInputPleaseWait => 'Așteaptă...';

  @override
  String get chatInputProcessing => 'Se procesează...';

  @override
  String get chatInputRecordingFailed =>
      'Înregistrarea a eșuat. Vă rugăm să încercați din nou.';

  @override
  String get chatInputRecordingNoAudioModel =>
      'Încă nu este configurat niciun model de transcriere. Vă rugăm să adăugați un model compatibil audio în setările AI.';

  @override
  String get chatInputRecordingNoAudioModelKept =>
      'Încă nu este configurat niciun model de transcriere. Înregistrarea dumneavoastră este salvată în jurnal. Vă rugăm să adăugați un model compatibil audio în setările AI.';

  @override
  String get chatInputRecordingNoMicPermission =>
      'Lotti nu poate folosi microfonul. Vă rugăm să activați accesul la microfon pentru Lotti în setările sistemului.';

  @override
  String get chatInputRecordVoice => 'Înregistrați un mesaj vocal';

  @override
  String get chatInputSendTooltip => 'Trimiteți mesajul';

  @override
  String get chatInputStopRealtime => 'Opriți transcrierea în timp real';

  @override
  String get chatInputStopTooltip => 'Opriți';

  @override
  String get chatInputStopTranscribe => 'Opriți și transcrieți';

  @override
  String get chatInputTranscriptionFailed =>
      'Transcrierea înregistrării a eșuat. Vă rugăm să încercați din nou.';

  @override
  String get chatInputTranscriptionFailedKept =>
      'Transcrierea a eșuat. Înregistrarea dumneavoastră este salvată în jurnal, așa că nu s-a pierdut nimic.';

  @override
  String get checkInAddNoteHint => 'Adăugați o notă…';

  @override
  String get checkInAvoidLabel => 'De evitat';

  @override
  String checkInComposerSubtitle(String name, String day) {
    return 'cu $name · ultima discuție $day';
  }

  @override
  String checkInComposerSubtitleNoContact(String name) {
    return 'cu $name · încă niciun check-in';
  }

  @override
  String checkInComposerWithName(String name) {
    return 'cu $name';
  }

  @override
  String checkInContextSummary(String type, String time, String duration) {
    return '$type · $time · $duration';
  }

  @override
  String get checkInDeleteConfirmMessage =>
      'Ștergeți această înregistrare? Acțiunea nu poate fi anulată.';

  @override
  String get checkInDictateButton => 'Dictați';

  @override
  String get checkInDiscardDraftAudioKeptMessage =>
      'Renunțați la acest check-in? Înregistrarea rămâne în jurnal.';

  @override
  String get checkInDiscardDraftMessage =>
      'Renunțați la acest check-in? Nu s-a salvat nimic.';

  @override
  String get checkInDiscardDraftRecordingMessage =>
      'Renunțați la acest check-in și la înregistrare? Înregistrarea va fi ștearsă.';

  @override
  String get checkInDiscardRecording => 'Renunțați';

  @override
  String get checkInDiscardRecordingBody =>
      'Înregistrarea audio este ștearsă. Check-in-ul dvs. rămâne deschis.';

  @override
  String get checkInDurationChip => 'Durată';

  @override
  String checkInDurationChipSemantics(String duration) {
    return 'Durată: $duration. Schimbați';
  }

  @override
  String get checkInDurationQuickPickHint =>
      'Atingeți o durată pentru a o salva sau rotiți rotița.';

  @override
  String checkInDurationSemanticsLabel(String label) {
    return 'Setați durata la $label';
  }

  @override
  String get checkInEditTitle => 'Editați înregistrarea';

  @override
  String get checkInErrorCreateFailed =>
      'Înregistrarea nu a putut fi salvată. Încercați din nou.';

  @override
  String get checkInErrorDeleteFailed =>
      'Înregistrarea nu a putut fi ștearsă. Încercați din nou.';

  @override
  String get checkInInteractionCall => 'Apel';

  @override
  String get checkInInteractionInPerson => 'În persoană';

  @override
  String get checkInInteractionLabel => 'Cum ați vorbit?';

  @override
  String get checkInInteractionMessage => 'Mesaj';

  @override
  String get checkInInteractionOther => 'Altfel';

  @override
  String get checkInInteractionVideoCall => 'Apel video';

  @override
  String get checkInMicrophoneDeniedBody =>
      'Activați-l pentru Lotti în setările de sistem, apoi atingeți Dictați. Nu s-a înregistrat nimic.';

  @override
  String get checkInMicrophoneDeniedCalloutTitle =>
      'Permiteți accesul la microfon';

  @override
  String get checkInMoreCaptionFeeling => 'Impresie';

  @override
  String get checkInNarrativeHint =>
      'Despre ce ați vorbit? O linie este de ajuns.';

  @override
  String get checkInNoDuration => 'Fără durată';

  @override
  String get checkInOpenSettingsButton => 'Deschideți setările';

  @override
  String get checkInPayAttentionLabel => 'Data viitoare, acordați atenție la';

  @override
  String get checkInPreparingLabel => 'Se pregătește sunetul…';

  @override
  String get checkInRecorderBusyBody =>
      'Opriți-o mai întâi din indicatorul de înregistrare, apoi încercați din nou. Nu s-a înregistrat nimic nou.';

  @override
  String get checkInRecorderBusyTitle => 'O înregistrare este deja în curs';

  @override
  String get checkInRecordingFailedBody =>
      'Microfonul nu a putut fi pornit. Încercați din nou sau scrieți check-in-ul. Nu s-a înregistrat nimic.';

  @override
  String get checkInRecordingFailedTitle => 'Înregistrarea nu a pornit';

  @override
  String get checkInRecordingNotSavedBody =>
      'Înregistrarea nu a putut fi salvată. Încercați din nou sau scrieți check-in-ul.';

  @override
  String get checkInRecordingNotSavedTitle =>
      'Înregistrarea nu a putut fi salvată';

  @override
  String get checkInRemoveTake => 'Eliminați înregistrarea';

  @override
  String get checkInRowDetails => 'Subiecte și data viitoare';

  @override
  String get checkInSaveBlockedEmpty =>
      'Adăugați câteva cuvinte pentru a salva';

  @override
  String get checkInSaveButton => 'Salvați check-in-ul';

  @override
  String get checkInSaveShortButton => 'Salvați';

  @override
  String checkInSaveShortcutHint(String shortcut) {
    return '$shortcut pentru salvare';
  }

  @override
  String get checkInSentimentDelightful => 'Minunat';

  @override
  String get checkInSentimentDifficult => 'Dificil';

  @override
  String get checkInSentimentGood => 'Bine';

  @override
  String get checkInSentimentLabel => 'Cum a fost?';

  @override
  String get checkInSentimentNeutral => 'Neutru';

  @override
  String get checkInSentimentOptional =>
      'Opțional. Agentul nu completează niciodată.';

  @override
  String get checkInSentimentStrained => 'Tensionat';

  @override
  String get checkInSourceCall =>
      'Din apelul pe care l-ați făcut de pe această pagină. Totul se poate edita.';

  @override
  String get checkInSourceDictation =>
      'Din ce ați spus în înregistrare. Totul se poate edita.';

  @override
  String get checkInSourceMessage =>
      'Din mesajul pe care l-ați trimis de pe această pagină. Totul se poate edita.';

  @override
  String checkInSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de minute',
      few: '$count minute',
      one: '1 minut',
    );
    return '$_temp0';
  }

  @override
  String checkInSpokenSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de secunde',
      few: '$count secunde',
      one: '1 secundă',
    );
    return '$_temp0';
  }

  @override
  String get checkInStartedLabel => 'Început';

  @override
  String get checkInStatusPaused => 'În pauză';

  @override
  String get checkInStatusRecording => 'Se înregistrează';

  @override
  String get checkInTakeRemoved => 'Înregistrarea audio a fost eliminată';

  @override
  String get checkInTakeWordsFollow =>
      'Puteți salva acum — cuvintele vor urma.';

  @override
  String checkInTimeChipSemantics(String time) {
    return 'Început: $time. Schimbați';
  }

  @override
  String get checkInTopicsHint =>
      'Separate prin virgulă, de ex. muncă, călătorii';

  @override
  String get checkInTopicsLabel => 'Subiecte';

  @override
  String get checkInTranscriptionUnavailableTitle =>
      'Niciun model de transcriere configurat';

  @override
  String get checkInTranscriptMissingBody =>
      'Fișierul audio rămâne salvat în jurnal, chiar dacă renunțați la acest check-in. Încercați din nou în scurt timp.';

  @override
  String get checkInTranscriptUnavailable =>
      'Selectați un profil de inferență implicit cu un model de transcriere în setările AI sau scrieți înregistrarea de contact.';

  @override
  String checkInTypeChipSemantics(String type) {
    return 'Tip: $type. Schimbați';
  }

  @override
  String get checkInTypeInstead => 'Scrieți în schimb';

  @override
  String checkInWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de cuvinte',
      few: '$count cuvinte',
      one: '1 cuvânt',
    );
    return '$_temp0';
  }

  @override
  String get checklistAddAnother => 'Adăugați încă o listă de verificare';

  @override
  String get checklistAddItem => 'Adăugați un element';

  @override
  String checklistAiConfidenceLabel(String level) {
    return 'Încredere: $level';
  }

  @override
  String get checklistAiMarkComplete => 'Marcați ca finalizat';

  @override
  String get checklistAiSuggestionBody =>
      'Acest element pare să fie finalizat:';

  @override
  String get checklistAiSuggestionTitle => 'Sugestie AI';

  @override
  String checklistAllDoneCount(int count) {
    return 'Toate finalizate ($count)';
  }

  @override
  String checklistArchivedCount(int count) {
    return 'Arhivate: $count';
  }

  @override
  String get checklistCollapseTooltip => 'Restrângeți';

  @override
  String checklistCompletedShort(int completed, int total) {
    return '$completed/$total finalizate';
  }

  @override
  String get checklistCopied => 'Lista a fost copiată';

  @override
  String get checklistCopyAsText => 'Copiați ca text';

  @override
  String get checklistDelete => 'Ștergeți lista de verificare?';

  @override
  String get checklistDeleteAction => 'Ștergeți lista de verificare';

  @override
  String checklistDoneCount(int count) {
    return 'Finalizate: $count';
  }

  @override
  String get checklistExpandTooltip => 'Extindeți';

  @override
  String get checklistExportFailed => 'Exportul a eșuat';

  @override
  String checklistItemApprovedInChat(String date) {
    return 'Aprobat de dvs. în chat · $date';
  }

  @override
  String get checklistItemArchived => 'Element arhivat';

  @override
  String get checklistItemArchiveUndo => 'Anulați';

  @override
  String get checklistItemDeleteCancel => 'Anulați';

  @override
  String get checklistItemDeleteConfirm => 'Confirmați';

  @override
  String get checklistItemDeleted => 'Element șters';

  @override
  String get checklistItemDeleteWarning =>
      'Această acțiune nu poate fi anulată.';

  @override
  String get checklistItemHint => 'Ce este de făcut?';

  @override
  String get checklistItemsReorder => 'Reordonați elementele';

  @override
  String get checklistItemSwipeArchive => 'Arhivați';

  @override
  String get checklistItemSwipeDelete => 'Ștergeți';

  @override
  String get checklistItemSwipeRestore => 'Restaurați';

  @override
  String get checklistNothingToExport => 'Nu există elemente de exportat';

  @override
  String get checklistRename => 'Redenumiți';

  @override
  String get checklistRenameTitle => 'Cum se numește?';

  @override
  String get checklistShare => 'Partajează';

  @override
  String checklistShowAllOpen(int count) {
    return 'Afișați toate elementele deschise ($count)';
  }

  @override
  String get checklistsReorder => 'Reordonați listele';

  @override
  String citationSource(String number) {
    return 'Sursa $number';
  }

  @override
  String get clearButton => 'Ștergeți';

  @override
  String get colorCustomLabel => 'Personalizat';

  @override
  String get colorLabel => 'Culoare';

  @override
  String get commandPaletteGoTo => 'Mergeți la';

  @override
  String get commandPaletteNoResults =>
      'Nicio comandă disponibilă nu corespunde căutării dvs.';

  @override
  String get commandPaletteNothingFound => 'Nimic nu corespunde căutării dvs.';

  @override
  String get commandPaletteSearchEverythingHint =>
      'Căutați comenzi, sarcini, intrări, proiecte, evenimente și persoane';

  @override
  String get commandPaletteSearchHint => 'Căutați comenzi…';

  @override
  String get commandPaletteSimilarTitles => 'Titluri similare';

  @override
  String get commandPaletteTitle => 'Paletă de comenzi';

  @override
  String get commonError => 'Eroare';

  @override
  String get commonLoading => 'Se încarcă...';

  @override
  String get commonUnknown => 'Necunoscut';

  @override
  String get companionCardCollapse => 'Restrângeți';

  @override
  String get companionCardCustomize => 'Personalizați';

  @override
  String get companionCardDemo => 'Dimensiune pentru demonstrație';

  @override
  String get companionCardDockedLabel =>
      'Însoțitor. Schimbați dimensiunea sau ascundeți-l din opțiuni.';

  @override
  String get companionCardExpand => 'Extindeți';

  @override
  String get companionCardHide => 'Ascundeți';

  @override
  String get companionCardLabel =>
      'Însoțitor. Trageți pentru a muta; schimbați dimensiunea din opțiuni.';

  @override
  String get companionCardLarge => 'Mare';

  @override
  String get companionCardOptions => 'Opțiunile însoțitorului';

  @override
  String get companionCardReset => 'Resetați poziția și dimensiunea';

  @override
  String get companionCardResize => 'Redimensionați';

  @override
  String get companionCardSmall => 'Mic';

  @override
  String get companionCardUsualSize => 'Dimensiunea obișnuită';

  @override
  String get companionSettingsAdvancedLabel => 'Avansat';

  @override
  String get companionSettingsCharacterAunt => 'Mătușa';

  @override
  String get companionSettingsCharacterDescription =>
      'Cine vă ține companie. Fiecare personaj are ținutele lui; pielea, culoarea părului și îndrăzneala rămân cum le-ați ales.';

  @override
  String get companionSettingsCharacterGrandpa => 'Bunicul';

  @override
  String get companionSettingsCharacterLabel => 'Personaj';

  @override
  String get companionSettingsCharacterLotti => 'Lotti';

  @override
  String get companionSettingsCharacterUncle => 'Unchiul';

  @override
  String get companionSettingsEyeColourAmber => 'Chihlimbar';

  @override
  String get companionSettingsEyeColourBlue => 'Albaștri';

  @override
  String get companionSettingsEyeColourBrown => 'Căprui';

  @override
  String get companionSettingsEyeColourDarkBrown => 'Căprui închis';

  @override
  String get companionSettingsEyeColourGreen => 'Verzi';

  @override
  String get companionSettingsEyeColourGrey => 'Gri';

  @override
  String get companionSettingsEyeColourHazel => 'Aluniu';

  @override
  String get companionSettingsEyeColourLabel => 'Culoarea ochilor';

  @override
  String get companionSettingsFaceGroup => 'Piele și ochi';

  @override
  String get companionSettingsHairColourAuburn => 'Arămiu';

  @override
  String get companionSettingsHairColourBlack => 'Negru';

  @override
  String get companionSettingsHairColourBlue => 'Albastru';

  @override
  String get companionSettingsHairColourBrown => 'Șaten';

  @override
  String get companionSettingsHairColourGrey => 'Gri';

  @override
  String get companionSettingsHairColourLabel => 'Culoarea părului';

  @override
  String get companionSettingsHairColourLavender => 'Lavandă';

  @override
  String get companionSettingsHairColourPink => 'Roz';

  @override
  String get companionSettingsHairColourSilver => 'Argintiu';

  @override
  String get companionSettingsHairColourWhite => 'Alb';

  @override
  String get companionSettingsHairGroup => 'Păr';

  @override
  String get companionSettingsHairStyleAfro => 'Afro';

  @override
  String get companionSettingsHairStyleBalding => 'Chel';

  @override
  String get companionSettingsHairStyleBob => 'Bob';

  @override
  String get companionSettingsHairStyleBun => 'Coc';

  @override
  String get companionSettingsHairStyleCurls => 'Bucle';

  @override
  String get companionSettingsHairStyleLabel => 'Coafură';

  @override
  String get companionSettingsHairStyleLocs => 'Dreaduri';

  @override
  String get companionSettingsHairStyleLong => 'Lung';

  @override
  String get companionSettingsHairStylePonytail => 'Coadă';

  @override
  String get companionSettingsHairStyleShort => 'Scurt';

  @override
  String get companionSettingsHairStyleWaves => 'Ondulat';

  @override
  String get companionSettingsHearMe => 'Ascultați-mă';

  @override
  String get companionSettingsOutfitDescription =>
      'Alegeți o ținută care rămâne sau primiți una nouă de fiecare dată când deschideți aplicația.';

  @override
  String get companionSettingsOutfitEveryday => 'De zi cu zi';

  @override
  String get companionSettingsOutfitFestival => 'Festival';

  @override
  String get companionSettingsOutfitGarden => 'Grădină';

  @override
  String get companionSettingsOutfitJazz => 'Jazz';

  @override
  String get companionSettingsOutfitLabel => 'Ținută';

  @override
  String get companionSettingsOutfitLavender => 'Lavandă';

  @override
  String get companionSettingsOutfitMarket => 'Zi de piață';

  @override
  String get companionSettingsOutfitNight => 'Ieșire în oraș';

  @override
  String get companionSettingsOutfitRock => 'Rock';

  @override
  String get companionSettingsOutfitSeaside => 'La mare';

  @override
  String get companionSettingsOutfitSkate => 'Skatepark';

  @override
  String get companionSettingsOutfitSnow => 'Zi cu zăpadă';

  @override
  String get companionSettingsOutfitStage => 'Scenă';

  @override
  String get companionSettingsOutfitStudio => 'Atelier';

  @override
  String get companionSettingsOutfitSurprise => 'Surprindeți-mă';

  @override
  String get companionSettingsOutfitWeekend => 'Weekend';

  @override
  String get companionSettingsOutfitWinter => 'Iarnă';

  @override
  String get companionSettingsSassCheeky => 'Ștrengărie';

  @override
  String get companionSettingsSassDescription =>
      'Cum reacționează personajul la ceea ce vă citește: o încurajare caldă, o tachinare poznașă sau îndrăzneală din plin, cu ochii dați peste cap și privirea pe deasupra ochelarilor.';

  @override
  String get companionSettingsSassLabel => 'Îndrăzneală';

  @override
  String get companionSettingsSassSassy => 'Obrăznicie';

  @override
  String get companionSettingsSassWarm => 'Căldură';

  @override
  String companionSettingsSkinTone(int number) {
    return 'Nuanța pielii $number';
  }

  @override
  String get companionSettingsSkinToneLabel => 'Nuanța pielii';

  @override
  String get companionSettingsSpeakRepliesTitle =>
      'Răspundeți cu voce tare la întrebările rostite';

  @override
  String get companionSettingsTabLook => 'Aspect';

  @override
  String get companionSettingsTabPersonality => 'Personalitate';

  @override
  String get companionSettingsVoiceDescription =>
      'Întrebați ceva cu vocea și personajul vă răspunde cu voce tare. O întrebare scrisă primește întotdeauna un răspuns scris.';

  @override
  String get companionSettingsVoiceLabel => 'Voce';

  @override
  String get completeHabitFailButton => 'Ratat';

  @override
  String get completeHabitSkipButton => 'Săriți peste';

  @override
  String get completeHabitSuccessButton => 'Succes';

  @override
  String get configFlagDailyOsOnboardingEnabled => 'Ghid Daily OS';

  @override
  String get configFlagDailyOsOnboardingEnabledDescription =>
      'Ghidați utilizatorii noi Daily OS printr-un check-in real care transformă vocea într-o sarcină și un plan de zi.';

  @override
  String get configFlagEnableAiStreaming =>
      'Activați transmiterea în flux AI pentru acțiunile legate de sarcini';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Transmiteți răspunsurile AI în flux pentru acțiunile legate de sarcini. Dezactivați opțiunea pentru a păstra răspunsurile în memoria tampon și a menține interfața mai fluidă.';

  @override
  String get configFlagEnableAiSummaryTts => 'Citire cu voce tare';

  @override
  String get configFlagEnableAiSummaryTtsDescription =>
      'Afișează butoanele de difuzor la rezumate, la răspunsurile din chat și pe cardurile antrenorului și îl lasă pe antrenor să vorbească. Dezactivată, aplicația nu are voce.';

  @override
  String get configFlagEnableCompanion => 'Însoțitor';

  @override
  String get configFlagEnableCompanionDescription =>
      'Afișează lângă rezumatul AI un personaj care îl citește cu voce tare, cu gura în ritmul vocii. Necesită „Citire cu voce tare”.';

  @override
  String get configFlagEnableDailyOs => 'Activează DailyOS';

  @override
  String get configFlagEnableDailyOsDescription =>
      'Afișează DailyOS în navigarea principală.';

  @override
  String get configFlagEnableDashboardsPage =>
      'Activați pagina Tablouri de bord';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Afișează pagina Tablouri de bord în navigarea principală. Vizualizați datele și informațiile dvs. în tablouri de bord personalizabile.';

  @override
  String get configFlagEnableEvents => 'Activați evenimentele';

  @override
  String get configFlagEnableEventsDescription =>
      'Afișează funcția Evenimente pentru a crea, urmări și gestiona evenimente în jurnalul dvs.';

  @override
  String get configFlagEnableForkHealing => 'Repararea bifurcațiilor agentului';

  @override
  String get configFlagEnableForkHealingDescription =>
      'Îmbină istoricurile divergente ale agentului rezultate din utilizarea pe mai multe dispozitive la următoarea activare.';

  @override
  String get configFlagEnableFrontAgent => 'Chat cu însoțitorul';

  @override
  String get configFlagEnableFrontAgentDescription =>
      'Un singur loc pentru orice întrebare: însoțitorul găsește agentul de sarcină, obiectiv, proiect sau persoană care știe și aduce răspunsul acestuia. Experimental.';

  @override
  String get configFlagEnableHabitsPage => 'Activați pagina Obiceiuri';

  @override
  String get configFlagEnableHabitsPageDescription =>
      'Afișează pagina Obiceiuri în navigarea principală. Urmăriți și gestionați-vă obiceiurile zilnice aici.';

  @override
  String get configFlagEnableHomeWidgets => 'Widgeturi pe ecranul principal';

  @override
  String get configFlagEnableHomeWidgetsDescription =>
      'Afișează butoanele de captură, sarcinile scadente și obiceiurile de azi în widgeturi pe ecranul principal de pe iPhone și iPad.';

  @override
  String get configFlagEnableLogging => 'Activați jurnalizarea';

  @override
  String get configFlagEnableLoggingDescription =>
      'Activați jurnalizarea detaliată pentru depanare. Această opțiune poate afecta performanța.';

  @override
  String get configFlagEnableMatrix => 'Activați sincronizarea Matrix';

  @override
  String get configFlagEnableMatrixDescription =>
      'Activați integrarea Matrix pentru a sincroniza intrările dvs. între dispozitive și cu alți utilizatori Matrix.';

  @override
  String get configFlagEnableNotificationsDescription =>
      'Primiți notificări pentru mementouri, actualizări și evenimente importante.';

  @override
  String get configFlagEnableProjects => 'Activați proiectele';

  @override
  String get configFlagEnableProjectsDescription =>
      'Afișează funcțiile de gestionare a proiectelor pentru organizarea sarcinilor în proiecte.';

  @override
  String get configFlagEnableQueryChat => 'Chat pentru sarcini';

  @override
  String get configFlagEnableQueryChatDescription =>
      'Afișează chaturi pentru sarcini, proiecte și categorii.';

  @override
  String get configFlagEnableRelationships => 'Activați pagina Persoane';

  @override
  String get configFlagEnableRelationshipsDescription =>
      'Afișează fila Persoane pentru a vă îngriji relațiile personale.';

  @override
  String get configFlagEnableSessionRatings => 'Activați evaluările de sesiune';

  @override
  String get configFlagEnableSessionRatingsDescription =>
      'Solicită o evaluare rapidă a sesiunii la oprirea unui cronometru.';

  @override
  String get configFlagEnableTaskDocuments => 'Documente de sarcină';

  @override
  String get configFlagEnableTaskDocumentsDescription =>
      'Sarcinile pot conține documente Markdown; agentul sarcinii și chatul acesteia le scriu și le revizuiesc atunci când cereți. Experimental.';

  @override
  String get configFlagEnableTimeTunnel => 'Tunelul timpului';

  @override
  String get configFlagEnableTimeTunnelDescription =>
      'Parcurgeți înapoi ultimul dvs. an: proiectele, călătoriile și oamenii trec ca niște curenți de lumină. Are propriul loc în navigare.';

  @override
  String get configFlagEnableTooltip => 'Activați sfaturile';

  @override
  String get configFlagEnableTooltipDescription =>
      'Afișează sfaturi utile în întreaga aplicație pentru a vă ghida prin funcții.';

  @override
  String get configFlagEnableUnifiedGoals =>
      'Activați pagina unificată de Obiective';

  @override
  String get configFlagEnableUnifiedGoalsDescription =>
      'Afișează pagina unificată de Obiective în navigarea principală – obiective cu obiceiurile lor, o singură suprafață pentru ambele.';

  @override
  String get configFlagEnableVoiceNoteInbox => 'Note vocale în clopoțel';

  @override
  String get configFlagEnableVoiceNoteInboxDescription =>
      'Afișează notele vocale fără sarcină sub notificări, pentru a le transforma într-o sarcină sau a le respinge.';

  @override
  String get configFlagEnableWhatsNew => 'Afișează „Noutăți\"';

  @override
  String get configFlagEnableWhatsNewDescription =>
      'Evidențiază funcțiile și modificările noi în arborele Setărilor.';

  @override
  String get configFlagEnableYearInSpaceDescription =>
      'Zburați în 3D prin ultimul dvs. an, împreună cu însoțitorul dvs.: un inel pentru fiecare lună, amintirile dvs. pe panouri de sticlă. Se deschide din setări.';

  @override
  String get configFlagHomeWidgetTitles => 'Titlurile sarcinilor în widgeturi';

  @override
  String get configFlagHomeWidgetTitlesDescription =>
      'Afișează titlurile sarcinilor scadente în widgeturile de pe ecranul principal, unde le poate citi oricine vă vede telefonul.';

  @override
  String get configFlagPrivate => 'Afișați intrările private?';

  @override
  String get configFlagPrivateDescription =>
      'Activați această opțiune pentru a face intrările dvs. private în mod implicit. Intrările private sunt vizibile numai pentru dvs.';

  @override
  String get configFlagRecordLocation => 'Înregistrează locația';

  @override
  String get configFlagRecordLocationDescription =>
      'Înregistrează automat locația dvs. cu intrări noi. Acest lucru ajută la organizarea și căutarea pe baza locației.';

  @override
  String get configFlagResendAttachments => 'Retrimiteți atașamentele';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Activați această opțiune pentru a retrimite automat încărcările de atașamente eșuate atunci când conexiunea este restabilită.';

  @override
  String get conflictAddToText => 'Adăugați la textul dumneavoastră';

  @override
  String get conflictApplyFailedTitle => 'Rezoluția nu a putut fi aplicată';

  @override
  String conflictBannerAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acum $count zile',
      one: 'acum 1 zi',
    );
    return '$_temp0';
  }

  @override
  String conflictBannerAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acum $count h',
      one: 'acum 1 h',
    );
    return '$_temp0';
  }

  @override
  String get conflictBannerAgoJustNow => 'chiar acum';

  @override
  String conflictBannerAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acum $count min',
      one: 'acum 1 min',
    );
    return '$_temp0';
  }

  @override
  String conflictChangedWhileDeciding(String changes) {
    return 'Modificat în timp ce decideați: $changes. Verificați încă o dată.';
  }

  @override
  String get conflictCombineStartFrom => 'Pornire de la';

  @override
  String conflictDeletedName(String name) {
    return 'Șters: $name';
  }

  @override
  String get conflictDeleteEverywhere => 'Ștergeți pe toate dispozitivele';

  @override
  String get conflictDetailEntryNotFoundTitle => 'Intrare negăsită';

  @override
  String get conflictDetailLoadErrorTitle =>
      'Conflictul nu a putut fi încărcat';

  @override
  String get conflictDetailNotFoundTitle => 'Conflict negăsit';

  @override
  String conflictDetailsFollow(String differences) {
    return '$differences. Acestea urmează versiunea de la care porniți.';
  }

  @override
  String conflictDetailsSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alte $count de detalii sunt identice pe ambele.',
      few: 'Alte $count detalii sunt identice pe ambele.',
      one: 'Un alt detaliu este identic pe ambele.',
    );
    return '$_temp0';
  }

  @override
  String conflictDetailsSameAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alte $count de detalii sunt identice pe toate.',
      few: 'Alte $count detalii sunt identice pe toate.',
      one: 'Un alt detaliu este identic pe toate.',
    );
    return '$_temp0';
  }

  @override
  String get conflictDeviceOther => 'Alt dispozitiv';

  @override
  String get conflictDeviceThisComputer => 'Acest computer';

  @override
  String get conflictDeviceThisMac => 'Acest Mac';

  @override
  String get conflictDeviceThisPhone => 'Acest telefon';

  @override
  String conflictDifferencesUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Încă $count de diferențe de văzut',
      few: 'Încă $count diferențe de văzut',
      one: 'Încă o diferență de văzut',
    );
    return '$_temp0';
  }

  @override
  String get conflictEditedByYou => 'Editat de dumneavoastră';

  @override
  String get conflictEditText => 'Editați textul';

  @override
  String get conflictEntryChangedTitle =>
      'Intrarea s-a modificat între timp — verificați din nou diferența';

  @override
  String get conflictFieldArchived => 'Arhivat';

  @override
  String get conflictFieldBody => 'Conținut';

  @override
  String get conflictFieldCadence => 'Cât de des luați legătura';

  @override
  String get conflictFieldCategory => 'categorie';

  @override
  String get conflictFieldChecked => 'Bifat';

  @override
  String get conflictFieldCover => 'Imagine de copertă';

  @override
  String get conflictFieldDayPlan => 'Planul zilei';

  @override
  String get conflictFieldDescription => 'Descriere';

  @override
  String get conflictFieldDueDate => 'data scadenței';

  @override
  String get conflictFieldDuration => 'durată';

  @override
  String get conflictFieldEnd => 'Sfârșit';

  @override
  String get conflictFieldEstimate => 'timp estimat';

  @override
  String get conflictFieldFlag => 'Marcaj';

  @override
  String get conflictFieldImportant => 'Important';

  @override
  String get conflictFieldIntensity => 'Intensitatea trăirii';

  @override
  String get conflictFieldInteraction => 'Tipul contactului';

  @override
  String get conflictFieldMemory => 'Amintire';

  @override
  String get conflictFieldNovelty => 'Noutate';

  @override
  String get conflictFieldOther => 'Alte detalii';

  @override
  String get conflictFieldOutcome => 'Rezultat';

  @override
  String get conflictFieldPlace => 'Loc';

  @override
  String get conflictFieldPriority => 'prioritate';

  @override
  String get conflictFieldPrivate => 'Privat';

  @override
  String get conflictFieldRatingAnswers => 'Răspunsuri';

  @override
  String get conflictFieldStarred => 'Favorit';

  @override
  String get conflictFieldStars => 'Stele';

  @override
  String get conflictFieldStart => 'Început';

  @override
  String get conflictFieldStatus => 'stare';

  @override
  String get conflictFieldTitle => 'Titlu';

  @override
  String get conflictFieldTranscripts => 'Transcrieri';

  @override
  String get conflictFieldValue => 'Valoare';

  @override
  String get conflictFlagFollowUp => 'Necesită urmărire';

  @override
  String get conflictFlagImport => 'Importat';

  @override
  String get conflictFlagNone => 'Niciunul';

  @override
  String get conflictFormattingDiffers => 'Formatarea diferă';

  @override
  String get conflictGoalFollowsCoach =>
      'Antrenorul obiectivului decide care dintre ele rămâne. Pentru a modifica obiectivul, deschideți-l.';

  @override
  String get conflictKeepEntry => 'Păstrați înregistrarea';

  @override
  String get conflictKeepTask => 'Păstrați sarcina';

  @override
  String get conflictLabelUnavailable => 'Etichetă indisponibilă';

  @override
  String get conflictLeadBothDeleted =>
      'Șters pe toate dispozitivele care au modificat înregistrarea, nu este nimic de decis.';

  @override
  String conflictLeadDeletion(String edited, String deleted) {
    return 'Modificat: $edited. Șters: $deleted. Iată ce ați păstra.';
  }

  @override
  String conflictLeadParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Editat pe $count dispozitive. Porniți de la cea mai nouă versiune și preluați părți din celelalte.',
      two: 'Editat pe două dispozitive. Porniți de la cea mai nouă versiune și preluați părți din cealaltă.',
    );
    return '$_temp0';
  }

  @override
  String get conflictLeadResolved =>
      'Deja rezolvat. Așa arată acum înregistrarea pe acest dispozitiv, doar pentru citire.';

  @override
  String get conflictLeadResolvedDeleted =>
      'Deja rezolvat. Înregistrarea a fost ștearsă.';

  @override
  String get conflictLeadSame =>
      'Versiunile spun același lucru, nu este nimic de decis.';

  @override
  String get conflictLeadTypes =>
      'Versiunile sunt tipuri diferite de înregistrări. Alegeți-o pe cea de păstrat.';

  @override
  String conflictListConflictFrom(String time) {
    return 'Conflict: $time';
  }

  @override
  String conflictListFieldsDiffer(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diferențe: $fields',
      one: 'Diferență: $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsDifferToo(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alte diferențe: $fields',
      one: 'Altă diferență: $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsJoin(String fields, String last) {
    return '$fields și $last';
  }

  @override
  String get conflictListKept =>
      'Toate versiunile sunt păstrate până când decideți.';

  @override
  String get conflictListPrivateEntry => 'Înregistrare privată';

  @override
  String get conflictListsJoined =>
      'Listele diferă. Conținutul fiecăreia se păstrează.';

  @override
  String get conflictListTextMissing => 'Fără acest text';

  @override
  String get conflictListVersionsAgree => 'Toate versiunile spun același lucru';

  @override
  String get conflictNext => 'Conflictul următor';

  @override
  String get conflictNothingRemoved =>
      'Nimic nu este eliminat până când nu alegeți.';

  @override
  String conflictNotificationBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count intrări au fost editate pe două dispozitive',
      one: '1 intrare a fost editată pe două dispozitive',
    );
    return '$_temp0';
  }

  @override
  String get conflictNotificationTitle => 'Sincronizarea necesită atenția dvs.';

  @override
  String get conflictPageTitle => 'Conflict de sincronizare';

  @override
  String get conflictPartAllTexts => 'toate textele';

  @override
  String get conflictPartBothTexts => 'ambele texte';

  @override
  String get conflictPartEditedByYou => '1 editată de dumneavoastră';

  @override
  String conflictPartsAllFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toate cele $count părți de pe',
      two: 'Ambele părți de pe',
      one: 'De pe',
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'acest telefon',
        'thisDevice': 'acest dispozitiv',
        'thisMac': 'acest Mac',
        'thisComputer': 'acest computer',
        'unknown': 'alt dispozitiv',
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
        'thisPhone': 'acest telefon',
        'thisDevice': 'acest dispozitiv',
        'thisMac': 'acest Mac',
        'thisComputer': 'acest computer',
        'unknown': 'alt dispozitiv',
        'other': '$name',
      },
    );
    return '$count de pe $_temp0';
  }

  @override
  String get conflictPassage => 'acest pasaj';

  @override
  String get conflictPassageAdd => 'Adăugați';

  @override
  String conflictPassageHereOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'acest telefon',
        'thisDevice': 'acest dispozitiv',
        'thisMac': 'acest Mac',
        'thisComputer': 'acest computer',
        'unknown': 'alt dispozitiv',
        'other': '$name',
      },
    );
    return 'În acest loc pe $_temp0';
  }

  @override
  String get conflictPassageLeaveOut => 'Omiteți';

  @override
  String conflictPassageOnlyOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'acest telefon',
        'thisDevice': 'acest dispozitiv',
        'thisMac': 'acest Mac',
        'thisComputer': 'acest computer',
        'unknown': 'alt dispozitiv',
        'other': '$name',
      },
    );
    return 'Doar pe $_temp0';
  }

  @override
  String conflictPosition(int position, int total) {
    return '$position din $total';
  }

  @override
  String conflictSavedName(String name) {
    return 'Salvat: $name';
  }

  @override
  String get conflictSaveEntry => 'Salvați înregistrarea';

  @override
  String get conflictSaveTask => 'Salvați sarcina';

  @override
  String get conflictsDoneDescription =>
      'Ce ați păstrat ajunge pe celelalte dispozitive la următoarea sincronizare.';

  @override
  String get conflictsDoneTitle => 'Nu mai sunt conflicte';

  @override
  String get conflictsEmptyDescription =>
      'Totul este sincronizat. Elementele rezolvate rămân disponibile în celălalt filtru.';

  @override
  String get conflictsEmptyTitle => 'Nu s-au detectat conflicte';

  @override
  String get conflictSettle => 'Încheiați conflictul';

  @override
  String get conflictShowNextDifference => 'Arată următoarea diferență';

  @override
  String get conflictsResolved => 'Rezolvat';

  @override
  String get conflictsUnresolved => 'Nerezolvat';

  @override
  String conflictSwapSemantics(String field, String value, String device) {
    return 'Folosiți $field: $value, $device';
  }

  @override
  String get conflictUseAllTexts => 'Folosiți toate textele';

  @override
  String get conflictUseBothTexts => 'Folosiți ambele texte';

  @override
  String get conflictUseOneText => 'Folosiți un singur text';

  @override
  String get conflictValueAbsent => 'Nedefinit';

  @override
  String get conflictValueNo => 'Nu';

  @override
  String get conflictValueNoCategory => 'Fără categorie';

  @override
  String get conflictValueNoFlag => 'Fără marcaj';

  @override
  String get conflictValueNoLabels => 'Fără etichete';

  @override
  String get conflictValueNotArchived => 'Nearhivat';

  @override
  String get conflictValueNotChecked => 'Nebifat';

  @override
  String get conflictValueNotImportant => 'Nemarcat ca important';

  @override
  String get conflictValueNotPrivate => 'Nu este privat';

  @override
  String get conflictValueNotStarred => 'Nu este favorit';

  @override
  String conflictValueStars(String stars) {
    return '$stars din 5 stele';
  }

  @override
  String get conflictValueYes => 'Da';

  @override
  String conflictVersionArrived(String devices) {
    return 'În timp ce decideați a sosit încă o versiune, de pe: $devices. Verificați diferențele încă o dată.';
  }

  @override
  String get conflictVersionDeleted => 'Șters';

  @override
  String get conflictVersionEdited => 'Modificat';

  @override
  String get contactChannelLabelLabel => 'Etichetă (opțională)';

  @override
  String get contactChannelTypeEmail => 'E-mail';

  @override
  String get contactChannelTypeMessaging => 'Mesagerie';

  @override
  String get contactChannelTypeMobile => 'Mobil';

  @override
  String get contactChannelTypePhone => 'Telefon';

  @override
  String get contactChannelValueLabel => 'Număr sau adresă';

  @override
  String get contactUsDiscordLabel => 'Discord';

  @override
  String get contactUsEmailSubject => 'Feedback despre Lotti';

  @override
  String get contactUsGithubLabel => 'GitHub';

  @override
  String get contactUsLabel => 'Contactați-ne';

  @override
  String get copyAsMarkdown => 'Copiați ca Markdown';

  @override
  String get copyAsText => 'Copiați ca text';

  @override
  String get correctionExampleCancel => 'Anulați';

  @override
  String correctionExamplePending(int seconds) {
    return 'Salvare corecție în ${seconds}s...';
  }

  @override
  String get correctionExamplesEmpty =>
      'Nu s-au capturat corecții încă. Editați un element din listă pentru a adăuga primul exemplu.';

  @override
  String get correctionExamplesSectionDescription =>
      'Când corectați manual elementele listei, acele corecții sunt salvate aici și utilizate pentru a îmbunătăți sugestiile AI.';

  @override
  String get correctionExamplesSectionTitle => 'Exemple de Corecție a Listei';

  @override
  String correctionExamplesWarning(int count, int max) {
    return 'Aveți $count corecții. Doar cele mai recente $max vor fi folosite în prompturile AI. Luați în considerare ștergerea exemplelor vechi sau redundante.';
  }

  @override
  String get coverArtChipActive => 'Copertă';

  @override
  String get coverArtChipSet => 'Setați coperta';

  @override
  String get coverArtGenerationComplete => 'Coperta este gata!';

  @override
  String get coverArtGenerationDismissHint =>
      'Puteți închide acest dialog — generarea continuă în fundal';

  @override
  String get coverArtPasteFailed => 'Coperta nu a putut fi lipită';

  @override
  String get coverArtPasteFromClipboard => 'Lipiți ca copertă';

  @override
  String get coverArtPasteFromClipboardHint =>
      'Imaginea din clipboard devine coperta acestei sarcini.';

  @override
  String get createButton => 'Creați';

  @override
  String get createCategoryTitle => 'Creare categorie';

  @override
  String get createEntryLabel => 'Creați o intrare nouă';

  @override
  String get createEntryTitle => 'Adăugați';

  @override
  String get createEntryTriggerHintFull =>
      'Adăugați o notiță, o listă, o notă vocală, o imagine și altele';

  @override
  String get customColor => 'Culoare personalizată';

  @override
  String get dailyOsBriefingEmpty =>
      'Pentru această zi nu este încă nimic scadent, planificat sau înregistrat.';

  @override
  String dailyOsBriefingFailed(String reason) {
    return 'Briefingul nu a putut fi scris: $reason';
  }

  @override
  String get dailyOsBriefingIntro =>
      'Unde se află ziua și ce mai rămâne, scris când cereți.';

  @override
  String get dailyOsBriefingNoModel =>
      'Configurați un model pentru Daily OS ca să scrie briefingul.';

  @override
  String get dailyOsBriefingOpen => 'Briefing';

  @override
  String dailyOsBriefingOutdated(String time) {
    return 'Scris: $time. Ziua a mers mai departe.';
  }

  @override
  String get dailyOsBriefingReadAloud => 'Citiți briefingul cu voce tare';

  @override
  String get dailyOsBriefingTimeLabel => 'Timp';

  @override
  String get dailyOsBriefingUnreadable =>
      'Răspunsul modelului nu a conținut niciun rezumat. Vă rugăm să încercați din nou.';

  @override
  String get dailyOsBriefingWriting => 'Se scrie briefingul';

  @override
  String get dailyOsDayPlan => 'Planul zilei';

  @override
  String get dailyOsDayViewPanelHide => 'Ascundeți vizualizarea zilei';

  @override
  String get dailyOsDayViewPanelShow => 'Afișați vizualizarea zilei';

  @override
  String get dailyOsEveningPlanBannerStart =>
      'Planificați ziua de mâine, 3 minute';

  @override
  String get dailyOsEveningPlanBannerStartCta => 'Planificați acum';

  @override
  String get dailyOsEveningPlanGoalStatement =>
      'În fiecare seară, ziua următoare primește un plan: o sarcină obligatorie și încă câteva.';

  @override
  String get dailyOsEveningPlanGoalTitle => 'Ziua de mâine este planificată';

  @override
  String get dailyOsEveningPlanSettingsDescription =>
      'O conversație scurtă care planifică ziua următoare: o sarcină obligatorie, încă câteva și un prim pas.';

  @override
  String get dailyOsEveningPlanSettingsEnable => 'Propuneți în fiecare seară';

  @override
  String get dailyOsEveningPlanSettingsEnableDescription =>
      'Adaugă un obiectiv îndeplinit în fiecare zi în care salvați un plan.';

  @override
  String get dailyOsEveningPlanSettingsFollow =>
      'Propuneți imediat ce acest obiectiv este îndeplinit pentru ziua respectivă';

  @override
  String get dailyOsEveningPlanSettingsReminder => 'Propuneți cel târziu la';

  @override
  String get dailyOsEveningPlanStartNow => 'Planificați ziua de mâine';

  @override
  String get dailyOsEveningPlanTitle => 'Planul de seară';

  @override
  String get dailyOsNextActivityActionFailed =>
      'Acțiunea nu s-a finalizat. Înregistrarea dvs. este în continuare în siguranță — încercați din nou.';

  @override
  String get dailyOsNextActivityDaySummary => 'Rezumatul zilei';

  @override
  String get dailyOsNextActivityDeleteDialogBody =>
      'Audio și transcrierea în așteptare sunt eliminate din această zi.';

  @override
  String get dailyOsNextActivityDeleteDialogTitle =>
      'Ștergeți această înregistrare?';

  @override
  String get dailyOsNextActivityDeleteRecording => 'Ștergeți';

  @override
  String get dailyOsNextActivityEmpty =>
      'Nu există încă înregistrări sau check-in-uri.';

  @override
  String get dailyOsNextActivityHandled => 'Rezolvat';

  @override
  String dailyOsNextActivityHandledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de rezolvate',
      few: '$count rezolvate',
      one: '$count rezolvat',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextActivityLoadFailed =>
      'Activitatea dvs. salvată se află în continuare pe acest dispozitiv, dar nu a putut fi încărcată acum.';

  @override
  String get dailyOsNextActivityMissingAudio =>
      'Această intrare este păstrată, dar fișierul audio nu este disponibil pe acest dispozitiv. Restaurați fișierul, apoi încercați din nou.';

  @override
  String get dailyOsNextActivityNeedsAttention => 'Necesită atenție';

  @override
  String get dailyOsNextActivityNeedsYou => 'Vă așteaptă';

  @override
  String get dailyOsNextActivityOpenSetup =>
      'Deschideți configurarea transcrierii';

  @override
  String get dailyOsNextActivityPlanAvailable =>
      'Planul dvs. pentru zi este disponibil.';

  @override
  String get dailyOsNextActivityPlanCreated => 'Plan creat';

  @override
  String get dailyOsNextActivityReady => 'Gata de utilizare';

  @override
  String get dailyOsNextActivityRetry => 'Reîncercați transcrierea';

  @override
  String get dailyOsNextActivityRetryLoad => 'Încărcați din nou';

  @override
  String get dailyOsNextActivitySaved => 'Salvat local';

  @override
  String get dailyOsNextActivitySetupRequired =>
      'Înregistrarea dvs. este în siguranță. Configurați un model de transcriere audio, apoi încercați din nou.';

  @override
  String get dailyOsNextActivitySubmitted => 'Adăugat la zi';

  @override
  String get dailyOsNextActivityTranscribing => 'Se transcrie';

  @override
  String get dailyOsNextActivityTranscriptPending =>
      'Înregistrarea dvs. este salvată. Transcrierea este încă în așteptare.';

  @override
  String get dailyOsNextActivityUseToPlan => 'Folosiți pentru a crea planul';

  @override
  String get dailyOsNextActivityUseToRefine => 'Folosiți pentru ajustare';

  @override
  String get dailyOsNextActivityVoiceNote => 'Notă vocală';

  @override
  String dailyOsNextActivityWaitingCount(int count) {
    return '$count în așteptare';
  }

  @override
  String get dailyOsNextActivityWaitingForNetwork => 'Se așteaptă conexiunea';

  @override
  String dailyOsNextAgendaBudgetLeft(String duration) {
    return '$duration disponibil din buget';
  }

  @override
  String dailyOsNextAgendaBudgetOver(String duration) {
    return '$duration peste buget';
  }

  @override
  String get dailyOsNextAgendaBudgetUsed => 'buget epuizat';

  @override
  String dailyOsNextAgendaCapacityOf(String capacity) {
    return 'din $capacity';
  }

  @override
  String dailyOsNextAgendaDoneOf(int done, int total) {
    return '$done din $total finalizate';
  }

  @override
  String dailyOsNextAgendaDoneRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de elemente finalizate',
      few: '$count elemente finalizate',
      one: '1 element finalizat',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaDue => 'Scadente';

  @override
  String get dailyOsNextAgendaDueNotPlanned => 'Scadente și neplanificate';

  @override
  String get dailyOsNextAgendaFocus => 'Prioritate';

  @override
  String get dailyOsNextAgendaFocusClear => 'Eliminați prioritatea';

  @override
  String get dailyOsNextAgendaFocusDone => 'Finalizat';

  @override
  String get dailyOsNextAgendaFocusPick => 'Alegeți prioritatea zilei';

  @override
  String dailyOsNextAgendaGoalLeft(String amount, int days, String period) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ultimele $days de zile',
      few: 'ultimele $days zile',
    );
    String _temp1 = intl.Intl.selectLogic(
      period,
      {
        'day': 'încă $amount astăzi',
        'week': 'încă $amount săptămâna aceasta',
        'month': 'încă $amount luna aceasta',
        'other': 'încă $amount · $_temp0',
      },
    );
    return '$_temp1';
  }

  @override
  String dailyOsNextAgendaGoalReached(int days, String period, String reading) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days de zile',
      few: '$days zile',
    );
    String _temp1 = intl.Intl.selectLogic(
      period,
      {
        'day': '$reading astăzi',
        'week': '$reading săptămâna aceasta',
        'month': '$reading luna aceasta',
        'other': '$reading în $_temp0',
      },
    );
    return '$_temp1';
  }

  @override
  String get dailyOsNextAgendaHideDone => 'Ascundeți elementele finalizate';

  @override
  String dailyOsNextAgendaLeftOf(int left, int total) {
    return '$left din $total de făcut';
  }

  @override
  String get dailyOsNextAgendaNoPlanTitle =>
      'Încă nu există un plan pentru această zi.';

  @override
  String get dailyOsNextAgendaNow => 'Acum';

  @override
  String get dailyOsNextAgendaPlanDone => 'Plan finalizat';

  @override
  String get dailyOsNextAgendaShowAll => 'Toate';

  @override
  String get dailyOsNextAgendaShowDone => 'Afișați elementele finalizate';

  @override
  String get dailyOsNextAgendaShowLeft => 'Ce a rămas';

  @override
  String dailyOsNextAgendaSoFar(String duration) {
    return '$duration până acum';
  }

  @override
  String dailyOsNextAgendaSpent(String duration) {
    return '$duration petrecut';
  }

  @override
  String get dailyOsNextAgendaStateDone => 'Finalizat';

  @override
  String get dailyOsNextAgendaStateInProgress => 'În progres';

  @override
  String get dailyOsNextAgendaStateOpen => 'Deschis';

  @override
  String get dailyOsNextAgendaStateOverdue => 'Întârziat';

  @override
  String get dailyOsNextAgendaStateUntouched => 'Niciun timp înregistrat';

  @override
  String dailyOsNextAgendaTimeInAll(String duration) {
    return '$duration în total';
  }

  @override
  String get dailyOsNextAgendaTimeNoTask => 'Fără sarcină';

  @override
  String get dailyOsNextAgendaTimeSpent => 'Timp petrecut';

  @override
  String get dailyOsNextAgendaTimeSpentToday => 'Timp petrecut astăzi';

  @override
  String get dailyOsNextBlockCreateEvent => 'Creați un eveniment';

  @override
  String get dailyOsNextBlockCreateTask => 'Creați o sarcină';

  @override
  String get dailyOsNextBlockEditCategoryLabel => 'Categorie';

  @override
  String get dailyOsNextBlockEditFailed =>
      'Blocul nu a putut fi actualizat — încercați din nou.';

  @override
  String get dailyOsNextBlockEditNameLabel => 'Titlu';

  @override
  String get dailyOsNextBlockEditOpenEvent => 'Deschideți evenimentul';

  @override
  String get dailyOsNextBlockEditOpenTask => 'Deschideți sarcina';

  @override
  String get dailyOsNextBlockEditSave => 'Salvați modificările';

  @override
  String get dailyOsNextBlockEditSaved => 'Programul a fost actualizat.';

  @override
  String get dailyOsNextBlockEditTimeLabel => 'Început și sfârșit';

  @override
  String get dailyOsNextBlockEditTitle => 'Editați blocul';

  @override
  String get dailyOsNextBlockEditTooltip => 'Editați blocul';

  @override
  String get dailyOsNextBlockEditWhyLabel => 'De ce la această oră';

  @override
  String get dailyOsNextBlockEventCreated => 'Eveniment creat.';

  @override
  String get dailyOsNextBlockEventCreatedNotLinked =>
      'Evenimentul a fost creat, dar nu a fost asociat cu acest bloc.';

  @override
  String get dailyOsNextBlockEventLinked => 'Asociat cu evenimentul.';

  @override
  String get dailyOsNextBlockEventUnlinked => 'Dezasociat de eveniment.';

  @override
  String get dailyOsNextBlockLinked => 'Asociat cu sarcina.';

  @override
  String get dailyOsNextBlockLinkEvent => 'Asociați cu un eveniment';

  @override
  String get dailyOsNextBlockLinkTask => 'Asociați cu o sarcină';

  @override
  String get dailyOsNextBlockMoveTooltip => 'Mutați blocul';

  @override
  String get dailyOsNextBlockRemove => 'Eliminați din plan';

  @override
  String get dailyOsNextBlockRemoved => 'Eliminat din plan.';

  @override
  String get dailyOsNextBlockResizeEndTooltip => 'Ajustați sfârșitul';

  @override
  String get dailyOsNextBlockResizeStartTooltip => 'Ajustați începutul';

  @override
  String get dailyOsNextBlockTaskCreated => 'Sarcină creată.';

  @override
  String get dailyOsNextBlockTaskCreatedNotLinked =>
      'Sarcina a fost creată, dar nu a fost asociată cu acest bloc.';

  @override
  String get dailyOsNextBlockUnlinked => 'Dezasociat de sarcină.';

  @override
  String get dailyOsNextBlockUnlinkEvent => 'Dezasociați evenimentul';

  @override
  String get dailyOsNextBlockUnlinkTask => 'Dezasociați sarcina';

  @override
  String dailyOsNextBriefingBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aveți $count de blocuri planificate.',
      few: 'Aveți $count blocuri planificate.',
      one: 'Aveți un bloc planificat.',
      zero: 'Încă nu este nimic planificat.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingCapacityLabel(String breakdown) {
    return 'Timp planificat pe categorii: $breakdown';
  }

  @override
  String dailyOsNextBriefingDoneCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de finalizate',
      few: '$count finalizate',
      one: '$count finalizată',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingDueTasks(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done din $total sarcini scadente finalizate.',
      one: '$done din 1 sarcină scadentă finalizată.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingFocus(String title) {
    return 'Prioritate: $title.';
  }

  @override
  String dailyOsNextBriefingFocusDone(String title) {
    return 'Prioritate finalizată: $title.';
  }

  @override
  String dailyOsNextBriefingFree(String duration) {
    return 'Mai aveți $duration la dispoziție.';
  }

  @override
  String dailyOsNextBriefingFreeCaption(String duration) {
    return '$duration liber';
  }

  @override
  String get dailyOsNextBriefingFullyBooked =>
      'Ziua dvs. este complet ocupată.';

  @override
  String dailyOsNextBriefingGoals(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done din $total obiective atinse.',
      one: '$done din 1 obiectiv atins.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de ore',
      few: '$count ore',
      one: '1 oră',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHoursAndMinutes(String hours, String minutes) {
    return '$hours și $minutes';
  }

  @override
  String dailyOsNextBriefingLongest(String title, String duration) {
    return 'Cel mai lung este $title, de $duration.';
  }

  @override
  String dailyOsNextBriefingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de minute',
      few: '$count minute',
      one: '1 minut',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingMoreCategories(int count) {
    return '+$count în plus';
  }

  @override
  String dailyOsNextBriefingNext(String time, String title) {
    return 'Urmează la $time: $title.';
  }

  @override
  String dailyOsNextBriefingNextFocus(String time) {
    return 'Urmează la $time: prioritatea dumneavoastră.';
  }

  @override
  String get dailyOsNextBriefingNoPlan =>
      'Încă nu există un plan pentru această zi. Un scurt check‑in va crea unul.';

  @override
  String get dailyOsNextBriefingNothingLeft =>
      'Pentru astăzi nu mai este nimic planificat.';

  @override
  String dailyOsNextBriefingOverCaption(String duration) {
    return '$duration peste';
  }

  @override
  String dailyOsNextBriefingPlannedCaption(String duration) {
    return '$duration planificat';
  }

  @override
  String get dailyOsNextBriefingPlayTooltip => 'Ascultați ziua dvs.';

  @override
  String get dailyOsNextBriefingStopTooltip => 'Opriți rezumatul';

  @override
  String dailyOsNextBriefingTrackedCaption(String duration) {
    return '$duration înregistrat';
  }

  @override
  String get dailyOsNextCaptureRecordingSavedStatus => 'Înregistrare salvată';

  @override
  String get dailyOsNextCapturesPanelTitle => 'Capturi';

  @override
  String get dailyOsNextCategoryFilterAll => 'Toate categoriile';

  @override
  String get dailyOsNextDayAgentStatusAttention => 'Necesită atenție';

  @override
  String get dailyOsNextDayAgentStatusDayClosed => 'Zi încheiată';

  @override
  String get dailyOsNextDayAgentStatusWorking => 'Se planifică…';

  @override
  String dailyOsNextDayAgentTokensToday(int tokens) {
    return '$tokens tokenuri folosite pentru planificarea acestei zile';
  }

  @override
  String get dailyOsNextDayBack => 'Înapoi';

  @override
  String get dailyOsNextDayDeleteDialogBody =>
      'Blocurile schițate pentru această zi vor fi eliminate. Capturile dvs. și înregistrările audio rămân în jurnal.';

  @override
  String get dailyOsNextDayDeleteDialogCancel => 'Anulați';

  @override
  String get dailyOsNextDayDeleteDialogConfirm => 'Ștergeți';

  @override
  String get dailyOsNextDayDeleteDialogTitle => 'Ștergeți acest plan?';

  @override
  String get dailyOsNextDayMenuDeletePlan => 'Ștergere plan';

  @override
  String get dailyOsNextDayMenuSettings => 'Setări Daily OS';

  @override
  String get dailyOsNextDayMoreTooltip => 'Mai mult';

  @override
  String dailyOsNextDayOverline(String lead, String detail) {
    return '$lead · $detail';
  }

  @override
  String get dailyOsNextDayRelationToday => 'Astăzi';

  @override
  String get dailyOsNextDayRelationTomorrow => 'Mâine';

  @override
  String get dailyOsNextDayRelationYesterday => 'Ieri';

  @override
  String get dailyOsNextDayTitle => 'Ziua dvs.';

  @override
  String get dailyOsNextDayWhyChipLabel => 'De ce';

  @override
  String get dailyOsNextDraftingRetry => 'Încercați din nou';

  @override
  String get dailyOsNextEditTitleHint => 'Editați titlul';

  @override
  String get dailyOsNextGenericError =>
      'Ceva nu a mers bine. Încercați din nou în câteva momente.';

  @override
  String dailyOsNextKnowledgeNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de observații — de verificat',
      few: '$count observații — de verificat',
      one: '1 observație — de verificat',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapAfternoon => 'După-amiază';

  @override
  String get dailyOsNextMapEarlier => 'Intrarea anterioară';

  @override
  String get dailyOsNextMapEmpty => 'Nu s-a înregistrat nimic în această zi.';

  @override
  String get dailyOsNextMapEvening => 'Seară';

  @override
  String get dailyOsNextMapHours => 'Orele zilei';

  @override
  String get dailyOsNextMapLater => 'Intrarea următoare';

  @override
  String get dailyOsNextMapMorning => 'Dimineață';

  @override
  String get dailyOsNextMapNoPosition => 'Nicio locație salvată';

  @override
  String dailyOsNextMapNoPositionBetween(String before, String after) {
    return 'Nicio locație salvată · între $before și $after';
  }

  @override
  String get dailyOsNextMapOpenEntry => 'Deschideți intrarea';

  @override
  String get dailyOsNextMapRemovePlace => 'Eliminați locația';

  @override
  String get dailyOsNextMapRemovePlaceFailed =>
      'Locația nu a putut fi eliminată — încercați din nou';

  @override
  String get dailyOsNextMapRemovePlaceMessage =>
      'Intrarea rămâne. Locația ei este ștearsă de pe toate dispozitivele dumneavoastră și nu poate fi recuperată.';

  @override
  String dailyOsNextMapRemovePlaceOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Încă $count de intrări din această zi au fost făcute aici și își păstrează locația.',
      few:
          'Încă $count intrări din această zi au fost făcute aici și își păstrează locația.',
      one: 'Încă 1 intrare din această zi a fost făcută aici și își păstrează locația.',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapRemovePlaceTitle => 'Eliminați această locație?';

  @override
  String get dailyOsNextMapRoughPosition =>
      'Este salvată doar o locație aproximativă';

  @override
  String get dailyOsNextMapTwoFingers => 'Deplasați harta cu două degete';

  @override
  String get dailyOsNextMapWholeDay => 'Toată ziua';

  @override
  String get dailyOsNextPlanViewActivity => 'Activitate';

  @override
  String get dailyOsNextPlanViewAgenda => 'Agenda';

  @override
  String get dailyOsNextPlanViewDay => 'Ziua';

  @override
  String get dailyOsNextPlanViewMap => 'Hartă';

  @override
  String get dailyOsNextRefineDiffDropped => 'Eliminat';

  @override
  String get dailyOsNextRefineDiffNewTask => 'Sarcină nouă';

  @override
  String get dailyOsNextRenameFailed =>
      'Redenumirea nu a reușit — încercați din nou.';

  @override
  String get dailyOsNextTimelineActual => 'Real';

  @override
  String get dailyOsNextTimelineArrange => 'Aranjați blocurile';

  @override
  String get dailyOsNextTimelineArrangeShort => 'Aranjați';

  @override
  String get dailyOsNextTimelineBothLanes => 'Ambele coloane';

  @override
  String get dailyOsNextTimelineOneLane => 'O singură coloană';

  @override
  String get dailyOsNextTimelinePlanned => 'Plan';

  @override
  String dailyOsNextTimelineSessionOf(int index, int total) {
    return 'Sesiunea $index din $total';
  }

  @override
  String get dailyOsNextTimelineShowBoth => 'Afișați planul și realul împreună';

  @override
  String get dailyOsNextTimelineShowPaged =>
      'Afișați planul și realul prin glisare';

  @override
  String get dailyOsNextTimelineTracked => 'înregistrat';

  @override
  String dailyOsNextTimeSpentEarlierSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sesiuni anterioare',
      few: '$count sesiuni anterioare',
      one: '1 sesiune anterioară',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextTimeSpentShowLess => 'Afișați mai puțin';

  @override
  String dailyOsNextTimeSpentSummary(String duration, int completedCount) {
    String _temp0 = intl.Intl.pluralLogic(
      completedCount,
      locale: localeName,
      other: '$completedCount de finalizate',
      few: '$completedCount finalizate',
      one: '1 finalizată',
    );
    return '$duration · $_temp0';
  }

  @override
  String get dailyOsNextTimeSpentTitle => 'Azi până acum';

  @override
  String get dailyOsNextWeekStripNextWeek => 'Săptămâna următoare';

  @override
  String get dailyOsNextWeekStripPreviousWeek => 'Săptămâna anterioară';

  @override
  String dailyOsNextWeekStripSelectDay(String date) {
    return 'Selectați $date';
  }

  @override
  String dailyOsPlanCardChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de modificări ale planului',
      few: '$count modificări ale planului',
      one: '1 modificare a planului',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardDay(String day) {
    return 'Plan pentru $day';
  }

  @override
  String get dailyOsPlanCardDiscard => 'Renunțați';

  @override
  String dailyOsPlanCardDiscardChange(String title) {
    return 'Renunțați la modificarea pentru $title';
  }

  @override
  String get dailyOsPlanCardDiscarded => 'Abandonat';

  @override
  String dailyOsPlanCardFill(String range) {
    return 'Completați $range';
  }

  @override
  String get dailyOsPlanCardKeep => 'Păstrați ca ciornă';

  @override
  String get dailyOsPlanCardKept => 'Ciornă păstrată';

  @override
  String dailyOsPlanCardLeftOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sarcini scadente lăsate deschise',
      few: '$count sarcini scadente lăsate deschise',
      one: '1 sarcină scadentă lăsată deschisă',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardNothing => 'Nimic de salvat';

  @override
  String get dailyOsPlanCardNotSaved => 'Nesalvat';

  @override
  String dailyOsPlanCardOpenDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sarcini scadente nu au loc',
      few: '$count sarcini scadente nu au loc',
      one: '1 sarcină scadentă nu are loc',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardPutBack => 'Puneți la loc';

  @override
  String dailyOsPlanCardPutBackNamed(String title) {
    return 'Puneți la loc $title';
  }

  @override
  String dailyOsPlanCardRemove(String title) {
    return 'Eliminați $title';
  }

  @override
  String get dailyOsPlanCardReplaced => 'Înlocuit de o ciornă mai nouă';

  @override
  String get dailyOsPlanCardReview => 'Revedeți';

  @override
  String dailyOsPlanCardSaveBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salvați $count de blocuri',
      few: 'Salvați $count blocuri',
      one: 'Salvați 1 bloc',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salvați $count de modificări',
      few: 'Salvați $count modificări',
      one: 'Salvați 1 modificare',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de blocuri salvate',
      few: '$count blocuri salvate',
      one: '1 bloc salvat',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de modificări salvate',
      few: '$count modificări salvate',
      one: '1 modificare salvată',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveLeaveOpen(int count, int open) {
    return 'Salvați $count, lăsați $open deschise';
  }

  @override
  String get dailyOsPlanCardTimeSuggested => 'Oră sugerată';

  @override
  String get dailyOsPlanCardToday => 'Planul de azi';

  @override
  String get dailyOsPlanCardWaiting => 'Ciornă nesalvată';

  @override
  String dailyOsPlanChangeFrom(String time) {
    return 'De la $time';
  }

  @override
  String dailyOsPlannerBriefingDue(int done, int total) {
    return '$done din $total scadente finalizate';
  }

  @override
  String dailyOsPlannerBriefingFirst(String time, String title) {
    return 'Mai întâi la $time: $title.';
  }

  @override
  String dailyOsPlannerBriefingGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de obiective atinse',
      few: '$count obiective atinse',
      one: '1 obiectiv atins',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingLeaving(String time) {
    return 'Plecare la $time';
  }

  @override
  String dailyOsPlannerBriefingNow(String title, String time) {
    return 'Acum: $title, până la $time.';
  }

  @override
  String get dailyOsPlannerChatClose => 'Închideți chatul';

  @override
  String get dailyOsPlannerChatEmpty =>
      'Spuneți-mi ce ar trebui să cuprindă această zi. Pregătesc planul alături de dumneavoastră și îl schimb pe măsură ce vorbim.';

  @override
  String get dailyOsPlannerChatFailedInactive =>
      'Planificatorul acestei zile nu este activ. Deschideți detaliile lui de sus pentru a-l relua sau elimina.';

  @override
  String get dailyOsPlannerChatFailedNoAnswer =>
      'Planificatorul nu a terminat răspunsul. Încercați din nou sau cereți mai puțin o dată.';

  @override
  String get dailyOsPlannerChatFailedNoChat =>
      'Această zi trecută nu are propriul chat, deci nu poate fi modificată aici.';

  @override
  String get dailyOsPlannerChatFailedNoModel =>
      'Nu este configurat niciun model AI pentru planificator. Alegeți unul în Setări.';

  @override
  String get dailyOsPlannerChatHint => 'Ce doriți să realizați?';

  @override
  String get dailyOsPlannerChatOpen => 'Planificați';

  @override
  String get dailyOsPlannerChatProposed => 'Modificări propuse';

  @override
  String get dailyOsPlannerChatReadAloud => 'Citiți răspunsul cu voce tare';

  @override
  String get dailyOsPlannerChatSending => 'Planific…';

  @override
  String get dailyOsPlannerChatTitle => 'Planificator';

  @override
  String dailyOsPlannerGoalAskAfter(String item, String block) {
    return 'Doriți să adaug „$item” după „$block”?';
  }

  @override
  String dailyOsPlannerGoalAskAt(String item, String time) {
    return 'Doriți să adaug „$item” la $time?';
  }

  @override
  String dailyOsPlannerGoalBehind(String title) {
    return 'Obiectivul „$title” este în urmă.';
  }

  @override
  String dailyOsPlannerGoalBehindCount(String title, String count) {
    return 'Obiectivul „$title” este în urmă, $count.';
  }

  @override
  String get dailyOsPlannerGoalNoRoom => 'Astăzi nu mai este loc pentru asta.';

  @override
  String dailyOsPlannerMissedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de sarcini planificate nu au timp înregistrat. Unde le punem?',
      few: '$count sarcini planificate nu au timp înregistrat. Unde le punem?',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerMissedOne(String title, String time) {
    return 'Sarcina „$title” era planificată pentru $time și nu are timp înregistrat. Unde o punem?';
  }

  @override
  String get dailyOsPlannerOpenerAsk =>
      'Aveți întâlniri fixe înainte să planific ziua?';

  @override
  String get dailyOsPlannerOpenerAskChange => 'Ce ar trebui schimbat?';

  @override
  String get dailyOsPlannerOpenerAskLeaving =>
      'Trebuie să plecați la o oră fixă?';

  @override
  String get dailyOsPlannerOpenerAskWithDue =>
      'Le voi planifica mai întâi. Aveți întâlniri fixe?';

  @override
  String dailyOsPlannerOpenerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sarcini au termen în această zi:',
      few: '$count sarcini au termen în această zi:',
      one: 'O sarcină are termen în această zi:',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerOpenerFull(String planned) {
    return 'Timp planificat: $planned. Ziua este plină.';
  }

  @override
  String dailyOsPlannerOpenerLeaving(String planned, String time) {
    return 'Timp planificat: $planned. Plecați la $time.';
  }

  @override
  String dailyOsPlannerOpenerMore(int count) {
    return 'și încă $count';
  }

  @override
  String dailyOsPlannerOpenerOver(String planned, String over) {
    return 'Timp planificat: $planned, cu $over mai mult decât încape în zi.';
  }

  @override
  String get dailyOsPlannerOpenerPlanIt =>
      'Fără întâlniri fixe, planificați-mi ziua';

  @override
  String dailyOsPlannerOpenerPlanned(String planned, String free) {
    return 'Timp planificat: $planned. Timp liber: $free.';
  }

  @override
  String get dailyOsPlannerReplyAddIt => 'Da, adăugați';

  @override
  String get dailyOsPlannerReplyDone => 'Ce am făcut astăzi?';

  @override
  String get dailyOsPlannerReplyLeave => 'Trebuie să plec la…';

  @override
  String get dailyOsPlannerReplyNotToday => 'Nu astăzi';

  @override
  String get dailyOsPlannerReplyReplan => 'Replanificați restul zilei';

  @override
  String get dailyOsPlannerReplyTooMuch => 'Este prea mult pentru o singură zi';

  @override
  String dailyOsPlannerSayAddAfter(String item, String block) {
    return 'Adăugați „$item” după „$block”';
  }

  @override
  String dailyOsPlannerSayAddAt(String item, String time) {
    return 'Adăugați „$item” la $time';
  }

  @override
  String get dailyOsPlannerTaskProposalCreate => 'Creați sarcina';

  @override
  String get dailyOsPlannerTaskProposalSkip => 'Omiteți';

  @override
  String get dailyOsSettingsChooseModelDescription =>
      'Suprascrieți doar modelul de raționament al planificatorului.';

  @override
  String get dailyOsSettingsChooseModelTitle =>
      'Alegeți suprascrierea modelului';

  @override
  String get dailyOsSettingsChooseProfileDescription =>
      'Suprascrieți întregul profil de inferență pentru acest planificator.';

  @override
  String get dailyOsSettingsChooseProfileTitle => 'Alegeți profilul Daily OS';

  @override
  String get dailyOsSettingsDataDisclosure =>
      'Daily OS trimite sarcinile, capturile, planurile, preferințele învățate și restul contextului de planificare asamblat către furnizorul selectat pentru procesare.';

  @override
  String get dailyOsSettingsDefaultProfileDescription =>
      'Este folosit de Daily OS dacă instanța planificatorului nu are o suprascriere.';

  @override
  String get dailyOsSettingsDefaultProfileMissing => 'Alegeți un profil';

  @override
  String get dailyOsSettingsDefaultRestored =>
      'Setarea implicită Daily OS a fost restaurată';

  @override
  String get dailyOsSettingsDirectOverrideActive =>
      'Suprascrierea directă a modelului este activă.';

  @override
  String get dailyOsSettingsInferenceTitle => 'Profil de inferență implicit';

  @override
  String get dailyOsSettingsInstanceCurrentSetup =>
      'Configurația actuală a planificatorului';

  @override
  String get dailyOsSettingsInstanceOverrideDescription =>
      'Folosiți profilul Daily OS implicit, alegeți o suprascriere de profil sau suprascrieți doar modelul de raționament al acestui planificator.';

  @override
  String get dailyOsSettingsInstanceOverrideTitle => 'Inferență Daily OS';

  @override
  String get dailyOsSettingsLocalDisclosure =>
      'Punctul final selectat se află pe acest dispozitiv.';

  @override
  String get dailyOsSettingsMapPrecise => 'Ascundeți locațiile imprecise';

  @override
  String get dailyOsSettingsMapPreciseDescription =>
      'În zilele cu locații precise, fila Hartă le omite pe cele care pot avea o abatere de peste 100 m. Zilele fără locații precise le păstrează pe toate.';

  @override
  String dailyOsSettingsModelChanged(String model) {
    return 'Daily OS folosește acum $model';
  }

  @override
  String get dailyOsSettingsNameNudgeAction => 'Adăugați numele';

  @override
  String get dailyOsSettingsNameNudgeBody =>
      'Un nume preferat face check-in-urile mai personale. Puteți continua planificarea și fără el.';

  @override
  String get dailyOsSettingsNameNudgeTitle =>
      'Cum doriți să vi se adreseze Daily OS?';

  @override
  String dailyOsSettingsProfileChanged(String profile) {
    return 'Daily OS folosește acum $profile';
  }

  @override
  String get dailyOsSettingsProfileOverrideActive =>
      'Suprascrierea profilului este activă';

  @override
  String dailyOsSettingsRemoteDisclosure(String provider, String host) {
    return 'Daily OS trimite contextul de planificare asamblat către $provider, la $host, pentru procesare la distanță.';
  }

  @override
  String get dailyOsSettingsSetupAction => 'Configurați Daily OS';

  @override
  String get dailyOsSettingsSetupRequiredBody =>
      'Daily OS are nevoie de alegerea dvs. privind furnizorul înainte de a vă procesa contextul de planificare.';

  @override
  String get dailyOsSettingsSetupRequiredTitle =>
      'Alegeți un profil de inferență';

  @override
  String get dailyOsSettingsSubtitle =>
      'Alegeți cum să vi se adreseze Daily OS și ce profil de inferență să vă planifice zilele.';

  @override
  String get dailyOsSettingsTitle => 'Daily OS';

  @override
  String get dailyOsSettingsTreeSubtitle =>
      'Planificare, personalizare și furnizor AI';

  @override
  String get dailyOsSettingsUseDefault => 'Folosiți setarea implicită Daily OS';

  @override
  String get dailyOsSettingsUseDefaultDescription =>
      'Urmează profilul selectat în setările Daily OS.';

  @override
  String get dailyOsTodayButton => 'Astăzi';

  @override
  String get dashboardActiveLabel => 'Activ';

  @override
  String get dashboardActiveSwitchDescription =>
      'Afișat în lista panourilor de bord';

  @override
  String get dashboardAddChartsTitle => 'Grafice';

  @override
  String get dashboardAddHabitButton => 'Obiceiuri';

  @override
  String get dashboardAddHabitTitle => 'Diagrame de obiceiuri';

  @override
  String get dashboardAddHealthButton => 'Sănătate';

  @override
  String get dashboardAddHealthTitle => 'Bord de sănătate';

  @override
  String get dashboardAddMeasurementButton => 'Măsurători';

  @override
  String get dashboardAddMeasurementTitle => 'Adăugați diagrame de măsurători';

  @override
  String get dashboardAddMeasurementTooltip => 'Adăugați o măsurătoare';

  @override
  String get dashboardAddSurveyButton => 'Chestionare';

  @override
  String get dashboardAddSurveyTitle => 'Sondaje';

  @override
  String get dashboardAddWorkoutButton => 'Antrenamente';

  @override
  String get dashboardAddWorkoutTitle => 'Bord de Antrenament';

  @override
  String get dashboardAggregationApplyImmediately =>
      'Alegeți un rezumat. Modificările se aplică imediat.';

  @override
  String get dashboardAggregationDailyAverage => 'Medie zilnică';

  @override
  String get dashboardAggregationDailyMax => 'Maxim zilnic';

  @override
  String get dashboardAggregationDailyTotal => 'Total zilnic';

  @override
  String get dashboardAggregationHourlyTotal => 'Total orar';

  @override
  String get dashboardAggregationLabel => 'Tip de agregare:';

  @override
  String get dashboardAggregationTitle => 'Tip de agregare';

  @override
  String get dashboardAvailableChartsDescription =>
      'Alegeți un tip, selectați unul sau mai multe grafice, apoi adăugați-le.';

  @override
  String get dashboardAvailableChartsTitle => 'Adăugați grafice după tip';

  @override
  String get dashboardCategoryLabel => 'Categorie';

  @override
  String get dashboardChartNoData => 'Nu există date în acest interval';

  @override
  String get dashboardConfigurationDescription =>
      'Salvați tabloul de bord, apoi copiați configurația JSON.';

  @override
  String get dashboardConfigurationTitle => 'Export configurație';

  @override
  String get dashboardCopyHint =>
      'Salvați și copiați configurația tabloului de bord';

  @override
  String get dashboardCopyLabel => 'Salvare și copiere JSON';

  @override
  String get dashboardCurrentChartsDescription =>
      'Trageți pentru reordonare. Pentru graficele de măsurare puteți schimba agregarea.';

  @override
  String get dashboardCurrentChartsTitle => 'Grafice pe acest tablou de bord';

  @override
  String get dashboardDeleteConfirm => 'Da, ștergeți acest tablou de bord';

  @override
  String get dashboardDeleteHint => 'Ștergeți tabloul de bord';

  @override
  String get dashboardDeleteQuestion =>
      'Sigur doriți să ștergeți acest tablou de bord?';

  @override
  String get dashboardDescriptionLabel => 'Descriere';

  @override
  String get dashboardEditAggregationLabel => 'Editați agregarea';

  @override
  String get dashboardHealthBloodPressure => 'Tensiune arterială';

  @override
  String get dashboardHealthDiastolic => 'Diastolică';

  @override
  String get dashboardHealthSystolic => 'Sistolică';

  @override
  String dashboardMeasurementAddButtonWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adăugați $count de diagrame',
      few: 'Adăugați $count diagrame',
      one: 'Adăugați 1 diagramă',
    );
    return '$_temp0';
  }

  @override
  String dashboardMeasurementAggregationFor(String name) {
    return 'Mod diagramă pentru $name';
  }

  @override
  String get dashboardMeasurementAggregationHelp =>
      'Selectați diagrame de măsurare. Ajustați modul diagramei pe rândurile selectate înainte de adăugare.';

  @override
  String get dashboardNameLabel => 'Numele tabloului de bord';

  @override
  String get dashboardNoChartsAdded =>
      'Niciun grafic deocamdată. Adăugați unul mai jos.';

  @override
  String get dashboardNoHabitsForCharts =>
      'Creați mai întâi un obicei pentru a adăuga grafice de obiceiuri.';

  @override
  String get dashboardNoMeasurablesForCharts =>
      'Creați mai întâi o valoare măsurabilă pentru a adăuga grafice de măsurare.';

  @override
  String get dashboardNotFound => 'Tablou de bord negasit';

  @override
  String get dashboardPrivateLabel => 'Privat';

  @override
  String get dashboardRemoveChartLabel => 'Eliminați graficul';

  @override
  String get dashboardReorderChartLabel => 'Reordonați graficul';

  @override
  String get dashboardTakeSurveyTooltip => 'Completați chestionarul';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'evaluat ca $verdict';
  }

  @override
  String get defaultLanguage => 'Limbă implicită';

  @override
  String get deleteButton => 'Ștergeți';

  @override
  String get deleteDeviceLabel => 'Eliminați din sincronizare';

  @override
  String get demoAiNudgeBody =>
      'Lumea demo include furnizori de IA fictivi, așa că acțiunile de IA nu pot rula cu adevărat aici. Conectați contul dvs. de IA pentru a folosi IA reală în demo. Cheia dvs. rămâne în această lume demo, cu excepția cazului în care o copiați la ieșire.';

  @override
  String get demoAiNudgeCancel => 'Nu acum';

  @override
  String get demoAiNudgeConfirm => 'Configurați IA reală';

  @override
  String get demoAiNudgeTitle => 'IA din demo este fictivă';

  @override
  String get demoAiSetupSuccessBody =>
      'Această lume demo folosește acum contul dvs. real de IA. Cheia dvs. rămâne aici, cu excepția cazului în care o copiați la ieșire.';

  @override
  String get demoAiSetupSuccessTitle => 'IA reală este activă';

  @override
  String get demoBannerExit => 'Ieșire';

  @override
  String get demoBannerLabel => 'Lume demo';

  @override
  String get demoBannerSubtitle => 'Jurnalul dvs. rămâne neatins';

  @override
  String get demoCopyBody =>
      'Alegeți sarcinile și însemnările de copiat în jurnalul dvs.';

  @override
  String get demoCopyConfirm => 'Copiați și ieșiți';

  @override
  String get demoCopyFailedToast =>
      'Copierea lucrului din demo nu a reușit — totul este încă în lumea demo, așa că puteți încerca din nou.';

  @override
  String get demoCopyProgress => 'Se copiază munca dvs.…';

  @override
  String get demoCopySectionAiSetup => 'Configurare IA';

  @override
  String get demoCopySectionEntries => 'Însemnări în jurnal';

  @override
  String get demoCopySectionTasks => 'Sarcini';

  @override
  String get demoCopySelectAll => 'Selectați tot';

  @override
  String get demoCopyTitle => 'Luați-vă munca cu dvs.';

  @override
  String demoCopyToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de elemente copiate în jurnalul dvs.',
      few: '$count elemente copiate în jurnalul dvs.',
      one: '1 element copiat în jurnalul dvs.',
    );
    return '$_temp0';
  }

  @override
  String get demoDeleteFailedToast =>
      'Datele demo nu au putut fi șterse — încercați din nou.';

  @override
  String get demoEnterFailedToast =>
      'Lumea demo nu a putut fi deschisă — încercați din nou.';

  @override
  String get demoEnteringProgress => 'Se pregătește lumea demo…';

  @override
  String get demoExitCandidatesError =>
      'Nu s-a putut verifica lucrul de copiat. Puteți totuși ieși din demo.';

  @override
  String get demoExitConfirm => 'Ieșiți din demo';

  @override
  String get demoExitFailedToast =>
      'Ieșirea din demo nu a putut fi finalizată — încercați din nou.';

  @override
  String get demoExitSheetBody =>
      'Lumea dvs. demo rămâne salvată — puteți reveni oricând.';

  @override
  String get demoExitSheetTitle => 'Părăsiți demo-ul?';

  @override
  String get demoExitTakeWork => 'Luați-vă munca cu dvs.…';

  @override
  String demoMediaDownloadCount(int completed, int total) {
    return '$completed din $total';
  }

  @override
  String get demoMediaDownloadProgress => 'Se descarcă imaginile demo';

  @override
  String get demoMediaDownloadRetry =>
      'Unele imagini demo nu au putut fi descărcate. Vom încerca din nou la următoarea pornire.';

  @override
  String demoMediaPromptDownload(String size) {
    return 'Descărcați ($size)';
  }

  @override
  String demoMediaPromptMessage(String size) {
    return 'Demo-ul include fotografii de exemplu, o descărcare de $size. Îl puteți explora și fără ele – în locul lor apar previzualizări estompate.';
  }

  @override
  String get demoMediaPromptSkip => 'Continuați fără fotografii';

  @override
  String get demoMediaPromptTitle => 'Descărcați fotografiile demo?';

  @override
  String get demoOnboardingExplore => 'Explorați cu date de exemplu';

  @override
  String get demoSettingsDeleteConfirm =>
      'Ștergeți lumea demo și toate datele ei?';

  @override
  String get demoSettingsDeleteTitle => 'Ștergeți datele demo';

  @override
  String get demoSettingsDeleteToast => 'Datele demo au fost șterse';

  @override
  String get demoSettingsExitTitle => 'Ieșiți din demo';

  @override
  String get demoSettingsHealthImportUnavailable =>
      'Importul datelor de sănătate nu este disponibil în lumea demo';

  @override
  String get demoSettingsInsideSubtitle =>
      'O colonie de pinguini cu sarcini, obiceiuri și proiecte și o călătorie în jurul Pământului de survolat';

  @override
  String get demoSettingsRealAiActiveSubtitle =>
      'IA reală este configurată în această lume demo';

  @override
  String get demoSettingsRealAiSubtitle =>
      'Folosiți contul dvs. de IA în lumea demo';

  @override
  String get demoSettingsRealAiTitle => 'Activați IA reală în demo';

  @override
  String get demoSettingsResetConfirm =>
      'Resetați lumea demo? Toate modificările dvs. de acolo se vor pierde.';

  @override
  String get demoSettingsResetTitle => 'Resetați datele demo';

  @override
  String get demoSettingsResumeTitle => 'Reveniți la lumea demo';

  @override
  String get demoSettingsSyncUnavailable =>
      'Sincronizarea nu este disponibilă în lumea demo';

  @override
  String get demoSettingsTrySubtitle =>
      'Explorați Lotti cu date de exemplu — jurnalul dvs. rămâne neatins';

  @override
  String get demoSettingsTryTitle => 'Încercați lumea demo';

  @override
  String get demoTryButton => 'Încercați demo-ul';

  @override
  String get designPromptGenerationCardTitle => 'Prompt de design';

  @override
  String get designSystemActionVariantTitle => 'Cu acțiune';

  @override
  String get designSystemActivatedLabel => 'Activ';

  @override
  String get designSystemAvatarAwayLabel => 'Absent';

  @override
  String get designSystemAvatarBusyLabel => 'Ocupat';

  @override
  String get designSystemAvatarConnectedLabel => 'Conectat';

  @override
  String get designSystemAvatarEnabledLabel => 'Activat';

  @override
  String get designSystemAvatarSizeMatrixTitle => 'Matricea dimensiunilor';

  @override
  String get designSystemAvatarStatusMatrixTitle => 'Matricea stărilor';

  @override
  String get designSystemBackLabel => 'Înapoi';

  @override
  String get designSystemBreadcrumbCurrentLabel => 'Fir de navigare';

  @override
  String get designSystemBreadcrumbDesignSystemLabel => 'Sistem de design';

  @override
  String get designSystemBreadcrumbHomeLabel => 'Acasă';

  @override
  String get designSystemBreadcrumbMobileLabel => 'Mobil';

  @override
  String get designSystemBreadcrumbProjectsLabel => 'Proiecte';

  @override
  String get designSystemBreadcrumbSampleLabel => 'Exemplu';

  @override
  String get designSystemBreadcrumbTrailTitle => 'Traseu de navigare';

  @override
  String get designSystemCalendarPickerLabel => 'Selector calendar';

  @override
  String get designSystemCalendarViewsTitle => 'Vizualizări calendar';

  @override
  String get designSystemCalloutInfoSample =>
      'Un ton informativ: chenarul și pictograma poartă culoarea, mesajul rămâne ușor lizibil.';

  @override
  String get designSystemCaptionDescriptionSample =>
      'Eliminarea tuturor utilizatorilor a retras publicarea acestui proiect. Adăugați utilizatori pentru a republica.';

  @override
  String get designSystemCaptionIconLeftLabel => 'Pictogramă stânga';

  @override
  String get designSystemCaptionIconTopLabel => 'Pictogramă sus';

  @override
  String get designSystemCaptionNoIconLabel => 'Fără pictogramă';

  @override
  String get designSystemCaptionTitleSample => 'Titlu';

  @override
  String get designSystemCaptionVariantsTitle => 'Variante de caption';

  @override
  String get designSystemCaptionWithActionsLabel => 'Cu acțiuni';

  @override
  String get designSystemCaptionWithoutActionsLabel => 'Fără acțiuni';

  @override
  String get designSystemChatInputBusyLabel => 'Se așteaptă un răspuns';

  @override
  String get designSystemChatInputBusySample => 'Răspunde…';

  @override
  String get designSystemChatInputDraftSample =>
      'În această după-amiază, de la două la cinci, vreau să merg cu trenul la Berlin și să termin pe drum prezentarea de luni. Planificați astfel încât declarația fiscală să fie gata înainte.';

  @override
  String get designSystemChatInputErrorLabel => 'Nu a fost trimis';

  @override
  String get designSystemChatInputErrorSample =>
      'Nu a fost trimis. Cuvintele dumneavoastră sunt încă aici.';

  @override
  String get designSystemChatInputHelperSample =>
      'Tastați @ pentru a numi o categorie';

  @override
  String get designSystemChatInputHintSample => 'Întrebați orice…';

  @override
  String get designSystemChatInputIdleLabel => 'Inactiv';

  @override
  String get designSystemChatInputMentionDraftSample =>
      'Ce este întârziat în @Lu';

  @override
  String get designSystemChatInputMentionLabel => 'Numirea unei categorii cu @';

  @override
  String get designSystemChatInputMentionWoodworking => 'Lucru în lemn';

  @override
  String get designSystemChatInputMentionWork => 'Lucru';

  @override
  String get designSystemChatInputMentionWorkshop =>
      'Lucrări de atelier de pregătit';

  @override
  String get designSystemChatInputPartialSample =>
      'În această după-amiază, de la două la cinci, vreau';

  @override
  String get designSystemChatInputProofreadLabel =>
      'Spus — citiți, apoi trimiteți';

  @override
  String get designSystemChatInputRecordingLabel => 'Înregistrare';

  @override
  String get designSystemChatInputStatesTitle => 'Stările câmpului de chat';

  @override
  String get designSystemChatInputTranscribingLabel => 'Transcriere';

  @override
  String get designSystemCheckboxLabel => 'Casetă de selectare';

  @override
  String get designSystemContextMenuDeleteLabel => 'Ștergeți';

  @override
  String get designSystemContextMenuVariantsTitle =>
      'Variante meniu contextual';

  @override
  String get designSystemCountdownVariantTitle => 'Cu numărătoare inversă';

  @override
  String get designSystemDateCardsTitle => 'Carduri de dată';

  @override
  String get designSystemDefaultLabel => 'Implicit';

  @override
  String get designSystemDisabledLabel => 'Dezactivat';

  @override
  String get designSystemDividerLabelText => 'Etichetă separator';

  @override
  String get designSystemDropdownComboboxTitle => 'Casetă combinată';

  @override
  String get designSystemDropdownFieldLabel => 'Etichetă';

  @override
  String get designSystemDropdownInputLabel => 'Intrare';

  @override
  String get designSystemDropdownListTitle => 'Listă derulantă';

  @override
  String get designSystemDropdownMultiselectInputLabel => 'Selectați echipe';

  @override
  String get designSystemDropdownMultiselectTitle => 'Selecție multiplă';

  @override
  String get designSystemDropdownOptionAnalytics => 'Analiză';

  @override
  String get designSystemDropdownOptionBackend => 'Backend';

  @override
  String get designSystemDropdownOptionDesign => 'Design';

  @override
  String get designSystemDropdownOptionFrontend => 'Frontend';

  @override
  String get designSystemDropdownOptionGrowth => 'Creștere';

  @override
  String get designSystemDropdownOptionMobile => 'Mobil';

  @override
  String get designSystemDropdownOptionQa => 'QA';

  @override
  String get designSystemErrorLabel => 'Eroare';

  @override
  String get designSystemFileUploadClickLabel => 'Faceți clic pentru a încărca';

  @override
  String get designSystemFileUploadCompleteLabel => 'Finalizat';

  @override
  String get designSystemFileUploadDefaultLabel => 'Implicit';

  @override
  String get designSystemFileUploadDragLabel => 'sau trageți și plasați';

  @override
  String get designSystemFileUploadDropZoneSectionTitle => 'Zona de depunere';

  @override
  String get designSystemFileUploadErrorLabel => 'Eroare';

  @override
  String get designSystemFileUploadFailedText => 'Încărcarea a eșuat';

  @override
  String get designSystemFileUploadHintText =>
      'SVG, PNG, JPG sau GIF (max. 800×400px)';

  @override
  String get designSystemFileUploadHoverLabel => 'La survolare';

  @override
  String get designSystemFileUploadItemSectionTitle => 'Elemente fișier';

  @override
  String get designSystemFileUploadRetryLabel => 'Reîncercați';

  @override
  String get designSystemFileUploadUploadingLabel => 'Se încarcă';

  @override
  String get designSystemFilledLabel => 'Completat';

  @override
  String get designSystemHeaderApiDocumentationLabel => 'Documentație API';

  @override
  String get designSystemHeaderBackActionLabel => 'Înapoi';

  @override
  String get designSystemHeaderDesktopSectionTitle => 'Desktop';

  @override
  String get designSystemHeaderHelpActionLabel => 'Ajutor';

  @override
  String get designSystemHeaderMobileSectionTitle => 'Mobil';

  @override
  String get designSystemHeaderNotificationsActionLabel => 'Notificări';

  @override
  String get designSystemHeaderSearchActionLabel => 'Căutați';

  @override
  String get designSystemHorizontalLabel => 'Orizontal';

  @override
  String get designSystemHoverLabel => 'La survolare';

  @override
  String get designSystemInfoLabel => 'Info';

  @override
  String get designSystemInputErrorSample => 'Acest câmp este obligatoriu';

  @override
  String get designSystemInputHelperSample => 'Introduceți numele dvs.';

  @override
  String get designSystemInputHintSample => 'Substituent...';

  @override
  String get designSystemInputLabelSample => 'Etichetă';

  @override
  String get designSystemInputVariantsTitle => 'Variante câmp de introducere';

  @override
  String get designSystemInputWithErrorLabel => 'Cu eroare';

  @override
  String get designSystemInputWithHelperLabel => 'Cu text ajutător';

  @override
  String get designSystemInputWithIconsLabel => 'Cu pictograme';

  @override
  String get designSystemListItemActivatedLabel => 'Activat';

  @override
  String get designSystemListItemOneLineLabel => 'O linie';

  @override
  String get designSystemListItemSubtitleSample => 'Subtitlu';

  @override
  String get designSystemListItemTitleSample => 'Titlu';

  @override
  String get designSystemListItemTwoLinesLabel => 'Două linii';

  @override
  String get designSystemListItemVariantsTitle => 'Variante element de listă';

  @override
  String get designSystemListItemWithDividerLabel => 'Cu separator';

  @override
  String get designSystemMediumLabel => 'Mediu';

  @override
  String designSystemMyDailyDurationHoursMinutesCompact(
    int hours,
    int minutes,
  ) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get designSystemNavigationCollapsedLabel => 'Restrâns';

  @override
  String get designSystemNavigationDailyFilterSectionTitle => 'Filtru zilnic';

  @override
  String get designSystemNavigationExpandedLabel => 'Extins';

  @override
  String get designSystemNavigationFilterByBlockLabel => 'Filtrează după bloc';

  @override
  String get designSystemNavigationHikingLabel => 'Drumeție';

  @override
  String get designSystemNavigationHolidayLabel => 'Concediu';

  @override
  String get designSystemNavigationInsightsLabel => 'Perspective';

  @override
  String get designSystemNavigationLottiTasksLabel => 'Sarcini Lotti';

  @override
  String get designSystemNavigationMyDailyLabel => 'Ziua mea';

  @override
  String get designSystemNavigationNewLabel => 'Nou';

  @override
  String get designSystemNavigationPlaceholderLabel => 'Substituent';

  @override
  String get designSystemNavigationSidebarSectionTitle =>
      'Variante pentru bara laterală';

  @override
  String get designSystemNavigationSubComponentsSectionTitle => 'Subcomponente';

  @override
  String get designSystemNavigationTabBarSectionTitle =>
      'Variante pentru bara de file';

  @override
  String get designSystemPressedLabel => 'Apăsat';

  @override
  String get designSystemProgressBarChunkyLabel => 'Segmentat';

  @override
  String get designSystemProgressBarLabelAndPercentageLabel =>
      'Etichetă + procent';

  @override
  String get designSystemProgressBarLabelOnlyLabel => 'Doar etichetă';

  @override
  String get designSystemProgressBarOffLabel => 'Oprit';

  @override
  String get designSystemProgressBarPercentageOnlyLabel => 'Procent';

  @override
  String get designSystemProgressBarQuestBarLabel => 'Bară de quest';

  @override
  String get designSystemProgressBarQuestLabel => 'Etichetă mega premiu';

  @override
  String get designSystemProgressBarSampleLabel => 'Etichetă bară de progres';

  @override
  String get designSystemRadioButtonLabel => 'Buton radio';

  @override
  String get designSystemScrollbarSizesTitle => 'Dimensiuni bară de derulare';

  @override
  String get designSystemSearchClearLabel => 'Ștergeți căutarea';

  @override
  String get designSystemSearchFilledText => 'Căutare Lotti';

  @override
  String get designSystemSearchHintLabel => 'Introdu utilizatorul';

  @override
  String get designSystemSelectedLabel => 'Selectat';

  @override
  String get designSystemSizeScaleTitle => 'Scală de dimensiuni';

  @override
  String get designSystemSmallLabel => 'Mic';

  @override
  String get designSystemSpinnerPlainLabel => 'Simplu';

  @override
  String get designSystemSpinnerSkeletonPulseLabel => 'Puls';

  @override
  String get designSystemSpinnerSkeletonsTitle => 'Schelete';

  @override
  String get designSystemSpinnerSkeletonWaveLabel => 'Val';

  @override
  String get designSystemSpinnerSpinnersTitle => 'Spinnere';

  @override
  String get designSystemSpinnerTrackLabel => 'Cu pistă';

  @override
  String designSystemSplitButtonDropdownSemantics(String label) {
    return 'Deschideți opțiunile pentru $label';
  }

  @override
  String get designSystemStateMatrixTitle => 'Matrice de stări';

  @override
  String get designSystemSuccessLabel => 'Succes';

  @override
  String get designSystemTabBarTitle => 'Bara de file';

  @override
  String get designSystemTabHeaderFiltersLabel => 'Filtre';

  @override
  String get designSystemTabPendingLabel => 'În așteptare';

  @override
  String get designSystemTaskListBlockedLabel => 'Blocat';

  @override
  String get designSystemTaskListDefaultLabel => 'Implicit';

  @override
  String get designSystemTaskListHoverLabel => 'La survolare';

  @override
  String get designSystemTaskListItemSectionTitle =>
      'Variante element listă de sarcini';

  @override
  String get designSystemTaskListOnHoldLabel => 'În așteptare';

  @override
  String get designSystemTaskListOpenLabel => 'Deschis';

  @override
  String get designSystemTaskListPressedLabel => 'Apăsat';

  @override
  String get designSystemTaskListSampleTime => '8:00-9:30';

  @override
  String get designSystemTaskListSampleTitle => 'Testare utilizatori';

  @override
  String get designSystemTaskListWithDividerLabel => 'Cu separator';

  @override
  String get designSystemTextareaErrorSample => 'Acest câmp este obligatoriu';

  @override
  String get designSystemTextareaHelperSample =>
      'Introduceți mesajul dvs. aici';

  @override
  String get designSystemTextareaHintSample => 'Scrie ceva...';

  @override
  String get designSystemTextareaLabelSample => 'Etichetă';

  @override
  String get designSystemTextareaVariantsTitle => 'Variante textarea';

  @override
  String get designSystemTextareaWithCounterLabel => 'Cu contor';

  @override
  String get designSystemTextareaWithErrorLabel => 'Cu eroare';

  @override
  String get designSystemTextareaWithHelperLabel => 'Cu text ajutător';

  @override
  String get designSystemTieredTextTitle => 'Text pe niveluri la trei lățimi';

  @override
  String get designSystemTimePickerFormatsTitle => 'Formate de oră';

  @override
  String get designSystemTimePickerTwelveHourLabel => '12 ore';

  @override
  String get designSystemTimePickerTwentyFourHourLabel => '24 de ore';

  @override
  String get designSystemTitleOnlyVariantTitle => 'Variantă doar titlu';

  @override
  String get designSystemToastDetailsLabel => 'Detalii notificare';

  @override
  String get designSystemToggleLabel => 'Etichetă pentru toggle';

  @override
  String get designSystemTooltipIconMessageSample =>
      'Informații utile despre acest câmp';

  @override
  String get designSystemTooltipIconVariantsTitle => 'Pictogramă tooltip';

  @override
  String get designSystemUndoLabel => 'Anulați';

  @override
  String get designSystemVariantMatrixTitle => 'Matrice de variante';

  @override
  String get designSystemVerticalLabel => 'Vertical';

  @override
  String get designSystemWarningLabel => 'Avertisment';

  @override
  String get designSystemWeeklyCalendarLabel => 'Calendar săptămânal';

  @override
  String get designSystemWithLabelLabel => 'Cu etichetă';

  @override
  String get desktopEmptyStateSelectDashboard =>
      'Selectați un tablou de bord pentru a vedea detaliile';

  @override
  String get desktopEmptyStateSelectProject =>
      'Selectați un proiect pentru a vedea detaliile';

  @override
  String get desktopEmptyStateSelectTask =>
      'Selectați o sarcină pentru a vedea detaliile';

  @override
  String deviceDeletedSuccess(String deviceName) {
    return '$deviceName eliminat din sincronizare';
  }

  @override
  String get deviceDeleteFailedGeneric =>
      'Dispozitivul nu a putut fi eliminat. Verificați conexiunea și încercați din nou.';

  @override
  String deviceDeleteQuestion(String deviceName) {
    return 'Eliminați $deviceName din contul dvs. de sincronizare? Dispozitivul va fi deconectat și va trebui asociat din nou înainte de a putea sincroniza.';
  }

  @override
  String get documentAskClearLine => 'Renunțați la acest rând';

  @override
  String get documentAskFailed =>
      'Nu a reușit. Cuvintele dvs. sunt încă în câmp.';

  @override
  String get documentAskHint => 'Atingeți un rând sau cereți o modificare';

  @override
  String get documentAskLineHint => 'Ce trebuie schimbat aici?';

  @override
  String get documentChangeHide => 'Ascundeți marcajele';

  @override
  String documentChangeRunning(String model) {
    return '$model lucrează la asta';
  }

  @override
  String get documentChangeSee => 'Vedeți modificarea';

  @override
  String get documentChangeTakenBack => 'Anulată';

  @override
  String get documentChangeUndoFailed =>
      'Documentul s-a modificat între timp. Reveniți din Versiuni.';

  @override
  String documentChatAbout(String title) {
    return 'Despre $title';
  }

  @override
  String get documentChatAboutTask => 'Discutați despre întreaga sarcină';

  @override
  String get documentChatOpen => 'Chat despre acest document';

  @override
  String get documentChatOpenDocument => 'Deschideți-l';

  @override
  String documentChatWritten(String title) {
    return '„$title” este scris.';
  }

  @override
  String get documentDecide => 'Decideți';

  @override
  String get documentDecideMessage => 'Să decidem acest lucru.';

  @override
  String get documentEditBold => 'Aldin';

  @override
  String get documentEditDiscard => 'Renunțați';

  @override
  String get documentEditDiscardMessage =>
      'Ce ați scris de la deschidere se pierde. Documentul rămâne cum era.';

  @override
  String get documentEditDiscardTitle => 'Renunțați la modificări?';

  @override
  String get documentEditDone => 'Gata';

  @override
  String get documentEditHeading => 'Titlu';

  @override
  String get documentEditList => 'Listă';

  @override
  String documentHistoryAddedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de înregistrări',
      few: '$count înregistrări',
      one: '1 înregistrare',
    );
    return 'Adăugat din $_temp0';
  }

  @override
  String get documentHistoryClosed => 'Închis';

  @override
  String documentHistoryConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de propoziții confirmate',
      few: '$count propoziții confirmate',
      one: '1 propoziție confirmată',
    );
    return '$_temp0';
  }

  @override
  String get documentHistoryFirst => 'Prima versiune';

  @override
  String documentHistoryParagraphsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de paragrafe adăugate',
      few: '$count paragrafe adăugate',
      one: '1 paragraf adăugat',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de paragrafe eliminate',
      few: '$count paragrafe eliminate',
      one: '1 paragraf eliminat',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRewritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de paragrafe rescrise',
      few: '$count paragrafe rescrise',
      one: '1 paragraf rescris',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryRenamed(String title) {
    return 'Redenumit în „$title”';
  }

  @override
  String documentHistoryRestored(int number) {
    return 'Înapoi la v$number';
  }

  @override
  String get documentHistoryUnchanged => 'Fără modificări';

  @override
  String get documentNewNeedHint =>
      'Spuneți într-o propoziție: o scrisoare, o specificație, notele unei întâlniri.';

  @override
  String get documentNewNeedLabel => 'De ce aveți nevoie?';

  @override
  String get documentOpenQuestion => 'Întrebare deschisă';

  @override
  String get documentProposalChooseModel => 'Alegeți un model';

  @override
  String get documentProposalChooseSkill => 'Alegeți un tip';

  @override
  String documentProposalDefaultValue(String value) {
    return '$value · implicit';
  }

  @override
  String get documentProposalDiscuss => 'Discutați';

  @override
  String documentProposalDiscussMessage(String title) {
    return 'Să parcurgem „$title” înainte de a-l scrie.';
  }

  @override
  String get documentProposalDismiss => 'Renunțați';

  @override
  String get documentProposalDraftSaved =>
      'Textul este deja scris. Trebuie doar salvat la sarcină, fără un nou apel de scriere.';

  @override
  String get documentProposalFailed =>
      'Documentul nu a putut fi scris. Verificați cum este scris, apoi încercați din nou.';

  @override
  String documentProposalImageLabel(int number) {
    return 'Imaginea $number';
  }

  @override
  String documentProposalImagesHint(int count) {
    return 'Imagini pentru model, cel mult $count';
  }

  @override
  String documentProposalOpenQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de întrebări sunt încă deschise.',
      few: '$count întrebări sunt încă deschise.',
      one: 'O întrebare este încă deschisă.',
    );
    return '$_temp0';
  }

  @override
  String get documentProposalOutcomeUnknown =>
      'Ultima încercare s-a oprit înainte ca textul să fie salvat. O nouă scriere poate costa din nou bani.';

  @override
  String get documentProposalSkillLabel => 'Tip de document';

  @override
  String get documentProposalSourceCategoryKnowledge =>
      'Cunoștințele categoriei';

  @override
  String get documentProposalSourceLinkedTasks => 'Sarcinile legate';

  @override
  String get documentProposalSourceProject => 'Proiectul sarcinii';

  @override
  String get documentProposalSourcePullRequests =>
      'Pull request-urile sarcinii';

  @override
  String get documentProposalSourcesAlways =>
      'Această sarcină și jurnalul ei sunt citite întotdeauna.';

  @override
  String get documentProposalSourcesLabel => 'Ce se citește';

  @override
  String get documentProposalSuggested => 'Sugerat';

  @override
  String get documentProposalThinkingHint =>
      'Nivelurile mai înalte gândesc mai mult: răspunsuri mai bune, dar mai lente și mai costisitoare.';

  @override
  String get documentProposalWrite => 'Scrieți-l';

  @override
  String get documentProposalWritten => 'Documentul a fost scris';

  @override
  String get documentReviewAdded => 'Adăugat în această versiune';

  @override
  String get documentReviewAfter => 'După';

  @override
  String get documentReviewAskForChanges => 'Cereți modificări';

  @override
  String get documentReviewBefore => 'Înainte';

  @override
  String get documentReviewClose => 'Închideți revizuirea';

  @override
  String documentReviewCounts(int added, int removed, int rewritten) {
    return '$added adăugate, $removed eliminate, $rewritten rescrise';
  }

  @override
  String documentReviewNotInVersion(int number) {
    return 'Nu este în v$number';
  }

  @override
  String get documentReviewOpen => 'Afișați alăturat';

  @override
  String get documentReviewRemoved => 'Eliminat în această versiune';

  @override
  String get documentReviewRewritten => 'Rescris în această versiune';

  @override
  String documentReviewUndo(int number) {
    return 'Restaurați v$number';
  }

  @override
  String documentSkillCopyName(String name) {
    return '$name (copie)';
  }

  @override
  String get documentSkillCreateTitle => 'Abilitate de scriere nouă';

  @override
  String get documentSkillCustomizedBadge => 'Personalizată';

  @override
  String get documentSkillDefaultCodingName => 'Specificație';

  @override
  String get documentSkillDefaultCodingWhen =>
      'Ce trebuie construit, de ce și cum se vede că este gata. Pentru o persoană sau un agent de programare precum Claude Code sau Codex.';

  @override
  String get documentSkillDefaultEmailName => 'E-mail de follow-up';

  @override
  String get documentSkillDefaultEmailWhen =>
      'Un e-mail după o ședință, un apel sau o livrare, gata de trimis.';

  @override
  String get documentSkillDefaultGeneralName => 'Scriere generală';

  @override
  String get documentSkillDefaultGeneralWhen =>
      'Când o cereți: note, planuri, explicații și ciorne.';

  @override
  String get documentSkillDefaultImageName => 'Prompt pentru imagine';

  @override
  String get documentSkillDefaultImageWhen =>
      'Un prompt pentru un generator de imagini AI, pornind de la sarcină și notele ei.';

  @override
  String get documentSkillDefaultMeetingName => 'Rezumatul ședinței';

  @override
  String get documentSkillDefaultMeetingWhen =>
      'Un rezumat al unei ședințe sau al unui apel: decizii, întrebări deschise și pașii următori.';

  @override
  String get documentSkillDefaultOnePagerName => 'Prezentare pe o pagină';

  @override
  String get documentSkillDefaultOnePagerWhen =>
      'O singură pagină care explică sarcina cuiva nou.';

  @override
  String get documentSkillDefaultStatusName => 'Raport de stare';

  @override
  String get documentSkillDefaultStatusWhen =>
      'Unde se află sarcina, pentru cineva din afară: progres, riscuri și ce urmează.';

  @override
  String documentSkillDeleteMessage(String name) {
    return '„$name” va fi ștearsă. Documentele scrise cu ea rămân așa cum sunt.';
  }

  @override
  String get documentSkillEditTitle => 'Editați abilitatea de scriere';

  @override
  String get documentSkillGroupBuiltIn => 'Încorporate';

  @override
  String get documentSkillGroupOwn => 'Abilitățile dumneavoastră';

  @override
  String get documentSkillInstructionsHelper =>
      'Cum este scris documentul. Rezumatul și structura sunt adăugate pentru dvs.';

  @override
  String get documentSkillInstructionsLabel => 'Instrucțiuni de scriere';

  @override
  String get documentSkillModelLabel => 'Model de scriere';

  @override
  String get documentSkillModelUnavailableBadge => 'Model indisponibil';

  @override
  String get documentSkillNameLabel => 'Nume';

  @override
  String get documentSkillNameRequired => 'Dați un nume abilității.';

  @override
  String get documentSkillNotFound =>
      'Această abilitate de scriere nu mai există.';

  @override
  String get documentSkillProfileModelBadge => 'Modelul avansat al profilului';

  @override
  String get documentSkillResetConfirm => 'Resetați';

  @override
  String documentSkillResetMessage(String name) {
    return 'Modificările dvs. la „$name” se pierd. Documentele scrise cu ea rămân așa cum sunt.';
  }

  @override
  String get documentSkillSyncNote =>
      'Abilitățile de scriere se sincronizează cu setările dvs. de AI. Editarea uneia nu rulează nicio AI.';

  @override
  String get documentSkillWhenHelper =>
      'Agentul citește acest text pentru a alege o abilitate pentru o cerere.';

  @override
  String get documentSkillWhenLabel => 'Când se folosește';

  @override
  String get documentSkillWriteYourself => 'Îl scrieți dvs.';

  @override
  String get documentVersionGoBack => 'Reveniți la această versiune';

  @override
  String documentVersionYouAsked(String text) {
    return 'Ați cerut: „$text”';
  }

  @override
  String documentVersionYouChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ați modificat $count de paragrafe.',
      few: 'Ați modificat $count paragrafe.',
      one: 'Ați modificat 1 paragraf.',
    );
    return '$_temp0';
  }

  @override
  String get documentVersionYouRenamed => 'Ați modificat titlul.';

  @override
  String get documentWriterUnnamed => 'Modelul';

  @override
  String get documentWritingHow => 'Cum este scris';

  @override
  String documentWritingReads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'citește această sarcină și încă $count de surse',
      few: 'citește această sarcină și încă $count surse',
      one: 'citește această sarcină și încă 1 sursă',
      zero: 'citește această sarcină',
    );
    return '$_temp0';
  }

  @override
  String documentWritingRunning(String model) {
    return '$model scrie';
  }

  @override
  String documentWritingWriter(String model) {
    return 'Scrie $model';
  }

  @override
  String get doneButton => 'Gata';

  @override
  String downloadSizeMegabytes(String megabytes) {
    return '$megabytes MB';
  }

  @override
  String get editLinkTypeFailedMessage =>
      'Relația nu a putut fi actualizată. Vă rugăm să încercați din nou.';

  @override
  String get editMenuTitle => 'Editați';

  @override
  String get editorDiscardChanges => 'Renunțați la modificări';

  @override
  String get editorInsertDivider => 'Inserează separator';

  @override
  String get editorMoreFormatting => 'Mai multă formatare';

  @override
  String get editorPlaceholder => 'Introduceți notițe…';

  @override
  String get embeddingModelCheckFailed =>
      'Modelul de pe acest dispozitiv nu a putut fi verificat.';

  @override
  String get embeddingModelDescription =>
      'Căutarea după sens rulează pe acest dispozitiv. Descărcați modelul o singură dată pentru a o folosi.';

  @override
  String get embeddingModelDownloadAction => 'Descărcați';

  @override
  String get embeddingModelDownloadFailed =>
      'Descărcarea nu s-a încheiat. Verificați conexiunea și încercați din nou.';

  @override
  String get embeddingModelDownloading => 'Se descarcă';

  @override
  String embeddingModelDownloadSemantics(String model) {
    return 'Descărcați $model';
  }

  @override
  String get embeddingModelInstalled => 'Pe acest dispozitiv';

  @override
  String get embeddingModelRetry => 'Încercați din nou';

  @override
  String get embeddingModelTerms => 'Termenii de utilizare Gemma';

  @override
  String get embeddingSelectAll => 'Selectați tot';

  @override
  String get embeddingUnselectAll => 'Deselectează tot';

  @override
  String get enhancedPromptFormPreconfiguredPromptDescription =>
      'Alegeți din șabloane de prompt predefinite';

  @override
  String get enterCategoryName => 'Introduceți numele categoriei';

  @override
  String get entryActionBarAddLinkedTask =>
      'Adăugați o sarcină asociată acestei intrări';

  @override
  String get entryActions => 'Acțiuni';

  @override
  String get entryLabelsActionSubtitle =>
      'Atribuie etichete pentru a organiza această intrare';

  @override
  String get entryLabelsActionTitle => 'Etichete';

  @override
  String get entryLabelsEditTooltip => 'Editați etichetele';

  @override
  String get entryLabelsHeaderTitle => 'Etichete';

  @override
  String get entryLabelsNoLabels => 'Nicio etichetă atribuită';

  @override
  String get entryPlaceCredit =>
      'Numele locurilor: GeoNames, CC BY 4.0\nGranițe: Overture Maps, OpenStreetMap, ODbL';

  @override
  String get entryTypeLabelAiResponse => 'Răspuns AI';

  @override
  String get entryTypeLabelCheckIn => 'Contact';

  @override
  String get entryTypeLabelChecklist => 'Listă de verificare';

  @override
  String get entryTypeLabelChecklistItem => 'Element de verificare';

  @override
  String get entryTypeLabelDayPlan => 'Plan de zi';

  @override
  String get entryTypeLabelDocument => 'Document';

  @override
  String get entryTypeLabelHabitCompletionEntry => 'Obicei';

  @override
  String get entryTypeLabelJournalAudio => 'Audio';

  @override
  String get entryTypeLabelJournalEntry => 'Text';

  @override
  String get entryTypeLabelJournalEvent => 'Eveniment';

  @override
  String get entryTypeLabelJournalImage => 'Foto';

  @override
  String get entryTypeLabelJournalVideo => 'Videoclip';

  @override
  String get entryTypeLabelListen => 'Muzică';

  @override
  String get entryTypeLabelMeasurementEntry => 'Măsurătoare';

  @override
  String get entryTypeLabelPerson => 'Persoană';

  @override
  String get entryTypeLabelPullRequest => 'Pull request';

  @override
  String get entryTypeLabelQuantitativeEntry => 'Sănătate';

  @override
  String get entryTypeLabelSocialPost => 'Postare pe rețelele sociale';

  @override
  String get entryTypeLabelSurveyEntry => 'Sondaj';

  @override
  String get entryTypeLabelTask => 'Sarcină';

  @override
  String get entryTypeLabelWorkoutEntry => 'Antrenament';

  @override
  String get eventAgentAssignHint =>
      'Redactează un rezumat din fotografiile și notițele evenimentului cu IA încorporată.';

  @override
  String eventConsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Primește numele, notițele dumneavoastră, locul, cine a fost acolo și $count de fotografii.',
      few:
          'Primește numele, notițele dumneavoastră, locul, cine a fost acolo și $count fotografii.',
      one: 'Primește numele, notițele dumneavoastră, locul, cine a fost acolo și 1 fotografie.',
      zero: 'Primește numele, notițele dumneavoastră, locul și cine a fost acolo.',
    );
    return '$_temp0 Sunt incluse și notele vocale, sarcinile și tot ce adăugați mai târziu, iar ceilalți agenți ai dumneavoastră pot citi și ei. Cu un model în cloud, totul ajunge la furnizor.';
  }

  @override
  String get eventConsentLater => 'Permiteți unui agent să îl citească';

  @override
  String get eventConsentNoBody =>
      'Nimic de aici nu ajunge de la sine la un model.';

  @override
  String get eventConsentNoTitle => 'Niciun agent la acest eveniment';

  @override
  String get eventConsentNotNow => 'Nu acum';

  @override
  String get eventConsentTitle => 'Poate un agent să citească acest eveniment?';

  @override
  String get eventConsentYes => 'Da, îl poate citi';

  @override
  String get eventNameLabel => 'Eveniment:';

  @override
  String get eventReportAdd => 'Adăugați';

  @override
  String get eventReportAdding => 'Se modifică raportul…';

  @override
  String get eventReportChange => 'Modificați';

  @override
  String get eventReportChanged =>
      'Raportul s-a modificat între timp. Încercați din nou.';

  @override
  String get eventReportClose => 'Închideți raportul';

  @override
  String eventReportClosedOn(String date) {
    return 'Închis la $date';
  }

  @override
  String eventReportClosedOnChanged(String date) {
    return 'Închis la $date, modificat de atunci';
  }

  @override
  String get eventReportCloseHint =>
      'Spuneți astfel că raportul este definitiv. Îl puteți modifica și mai târziu: fiecare modificare rămâne în istoric, iar apoi îl confirmați din nou.';

  @override
  String get eventReportConfirmClose => 'Confirmați și închideți';

  @override
  String get eventReportConfirmedByYou => 'Ați spus că este corect.';

  @override
  String get eventReportDeleteMessage =>
      'Raportul și istoricul său sunt eliminate de pe toate dispozitivele. Înregistrările dumneavoastră rămân.';

  @override
  String get eventReportDeleteTitle => 'Ștergeți acest raport?';

  @override
  String get eventReportDraft => 'Ciornă';

  @override
  String get eventReportEdit => 'Editați raportul';

  @override
  String get eventReportFailed => 'Nu a funcționat. Încercați din nou.';

  @override
  String get eventReportFromEvent => 'Evenimentul însuși';

  @override
  String get eventReportGone => 'Acest raport a fost șters.';

  @override
  String get eventReportKeep => 'Păstrați';

  @override
  String get eventReportNoModel =>
      'Niciun model AI nu este configurat pentru categoria acestui eveniment. Îl puteți scrie dumneavoastră.';

  @override
  String get eventReportNoSource =>
      'Nimic din ce ați înregistrat nu spune acest lucru.';

  @override
  String get eventReportNothingNew =>
      'Nu există nimic nou din care să se scrie.';

  @override
  String get eventReportNudge => 'Încă nu are un raport definitiv.';

  @override
  String get eventReportNudgeAction => 'Scrieți raportul';

  @override
  String get eventReportOffer =>
      'Cum a fost? Spuneți într-o propoziție sau în zece. Cu cât spuneți mai mult, cu atât raportul va fi mai lung.';

  @override
  String eventReportPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de înregistrări nu sunt încă aici.',
      few: '$count înregistrări nu sunt încă aici.',
      one: '1 înregistrare nu este încă aici.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportRemove => 'Eliminați';

  @override
  String get eventReportSay => 'Spuneți cum a fost';

  @override
  String get eventReportSayChange =>
      'Spuneți ce trebuie schimbat: mai scurt, ceva scos sau ceva adăugat.';

  @override
  String get eventReportSentenceTitle => 'De unde provine';

  @override
  String get eventReportShowClosed => 'Citiți versiunea închisă';

  @override
  String get eventReportSourceGone => 'Nu mai există';

  @override
  String get eventReportTapSentence =>
      'Atingeți o propoziție pentru a vedea de unde provine.';

  @override
  String get eventReportTitle => 'Raport';

  @override
  String eventReportToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de propoziții de verificat',
      few: '$count propoziții de verificat',
      one: '1 propoziție de verificat',
    );
    return '$_temp0';
  }

  @override
  String eventReportUnsourced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de propoziții nu provin din nimic înregistrat. Atingeți una pentru a o păstra, modifica sau elimina.',
      few:
          '$count propoziții nu provin din nimic înregistrat. Atingeți una pentru a o păstra, modifica sau elimina.',
      one: '1 propoziție nu provine din nimic înregistrat. Atingeți-o pentru a o păstra, modifica sau elimina.',
    );
    return '$_temp0';
  }

  @override
  String eventReportWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de înregistrări private rămân în afară, deoarece raportul nu este privat.',
      few:
          '$count înregistrări private rămân în afară, deoarece raportul nu este privat.',
      one: '1 înregistrare privată rămâne în afară, deoarece raportul nu este privat.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportWrite => 'Folosește ce am spus ultima dată';

  @override
  String get eventReportWriteByHand => 'Scrieți dumneavoastră';

  @override
  String get eventReportWriting => 'Se scrie raportul…';

  @override
  String get eventsAddCoverPhoto => 'Adăugați o fotografie de copertă';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'Categoria acestui eveniment nu are niciun profil AI care să analizeze fotografii sau să transcrie note vocale automat, așa că fotografiile și notele vocale nu sunt procesate automat.';

  @override
  String get eventsAutomaticInferenceOff =>
      'Inferența automată este dezactivată pentru categoria acestui eveniment, așa că fotografiile sale nu vor fi analizate, iar notele vocale nu vor fi transcrise automat.';

  @override
  String eventsCancelledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anulate',
      few: '$count anulate',
      one: '1 anulat',
    );
    return '$_temp0';
  }

  @override
  String get eventsChangeCover => 'Schimbați coperta';

  @override
  String get eventsDeleteEvent => 'Ștergeți evenimentul';

  @override
  String get eventsEditTitleLabel => 'Editați titlul evenimentului';

  @override
  String get eventsEmptyTitle => 'Încă niciun eveniment';

  @override
  String get eventsFilterAllExceptCancelled =>
      'Toate, cu excepția celor anulate';

  @override
  String get eventsFilterToComplete => 'Încă de finalizat';

  @override
  String get eventsFilterTooltip => 'Filtrați evenimentele';

  @override
  String get eventsFilterWithoutFinalReport => 'Fără raport definitiv';

  @override
  String eventsFromPostAdded(String title) {
    return 'Adăugat la $title';
  }

  @override
  String get eventsFromPostAddFailed => 'Postarea nu a putut fi adăugată';

  @override
  String get eventsFromPostAllow => 'Permiteți accesul';

  @override
  String get eventsFromPostChooseMore => 'Alegeți mai multe';

  @override
  String eventsFromPostChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alese',
      one: '1 aleasă',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostFailed => 'Evenimentul nu a putut fi salvat';

  @override
  String eventsFromPostMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de fotografii nu au putut fi adăugate',
      few: '$count fotografii nu au putut fi adăugate',
      one: '1 fotografie nu a putut fi adăugată',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostNoAccess =>
      'Lotti nu are permisiunea să vă vadă fotografiile.';

  @override
  String get eventsFromPostNoPhotos => 'Nicio fotografie din aceste zile.';

  @override
  String eventsFromPostOnly(String place) {
    return 'Doar $place';
  }

  @override
  String get eventsFromPostPhotos => 'Fotografii de atunci';

  @override
  String eventsFromPostSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salvați evenimentul cu $count de fotografii',
      few: 'Salvați evenimentul cu $count fotografii',
      one: 'Salvați evenimentul cu 1 fotografie',
      zero: 'Salvați evenimentul',
    );
    return '$_temp0';
  }

  @override
  String eventsFromPostSaving(int number, int total) {
    return 'Se adaugă fotografia $number din $total';
  }

  @override
  String get eventsFromPostSayMore => 'Povestiți mai mult';

  @override
  String get eventsFromPostSomeAccess =>
      'Lotti vede doar fotografiile permise de dumneavoastră.';

  @override
  String get eventsFromPostTell => 'Povestiți cum a fost';

  @override
  String get eventsFromPostThatDay => 'În ziua aceea';

  @override
  String get eventsFromPostThreeDays => '± 3 zile';

  @override
  String get eventsFromPostWeek => '± 1 săptămână';

  @override
  String get eventShareAddCaption => 'Adăugați descrierea';

  @override
  String eventShareAddPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adăugați $count de fotografii',
      few: 'Adăugați $count fotografii',
      one: 'Adăugați 1 fotografie',
    );
    return '$_temp0';
  }

  @override
  String eventShareAddTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adăugați $count de texte',
      few: 'Adăugați $count texte',
      one: 'Adăugați 1 text',
    );
    return '$_temp0';
  }

  @override
  String get eventShareAfterEvent => 'Înregistrat după eveniment';

  @override
  String get eventShareAll => 'Toate';

  @override
  String get eventShareChangeSpot => 'Schimbați locul';

  @override
  String get eventShareChooseSpot => 'Alegeți locul';

  @override
  String get eventShareCredit => 'Creat cu Lotti';

  @override
  String get eventShareCrop => 'Decupați';

  @override
  String eventShareCropTo(String spot) {
    return 'Decupați: $spot';
  }

  @override
  String get eventShareFrameBlurred =>
      'Fotografia nu este destul de clară pentru a apropia mai mult.';

  @override
  String get eventShareFrameLarger => 'Mai mare';

  @override
  String get eventShareFramePhoto => 'Măriți sau decupați';

  @override
  String get eventShareFrameSmaller => 'Mai mic';

  @override
  String get eventShareFrameTitle => 'Ce ar trebui să se vadă?';

  @override
  String eventShareGets(Object provider) {
    return '$provider primește cuvintele dumneavoastră, numele opririlor și orele. Nicio fotografie.';
  }

  @override
  String get eventShareHideMap => 'Ascundeți harta';

  @override
  String get eventShareHidePeople => 'Nu spuneți cine a fost acolo';

  @override
  String get eventShareHideReport => 'Ascundeți raportul dvs.';

  @override
  String eventShareMoveBefore(String stop, String other) {
    return 'Mutați $stop înainte de $other';
  }

  @override
  String eventShareMoveFirst(Object stop) {
    return 'Mutați $stop la început';
  }

  @override
  String eventShareMoveLast(String stop) {
    return 'Mutați $stop la sfârșit';
  }

  @override
  String get eventShareNameStop => 'Denumiți această oprire';

  @override
  String eventShareNameStopAt(String time) {
    return 'Numele opririi de la $time';
  }

  @override
  String get eventShareNoConnection => 'Necesită o conexiune';

  @override
  String get eventShareNone => 'Niciuna';

  @override
  String get eventShareNotWritten => 'Spus sau importat';

  @override
  String eventSharePageNumber(int page, int pages) {
    return 'Pagina $page din $pages';
  }

  @override
  String eventSharePageOf(int page, int pages) {
    return '$page din $pages';
  }

  @override
  String eventSharePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de pagini',
      few: '$count pagini',
      one: '1 pagină',
    );
    return '$_temp0';
  }

  @override
  String get eventSharePause => 'Pauză';

  @override
  String get eventSharePdf => 'PDF';

  @override
  String get eventSharePlay => 'Redați';

  @override
  String get eventSharePreview => 'Previzualizare';

  @override
  String eventShareProposal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de modificări',
      few: '$count modificări',
      one: '1 modificare',
    );
    return '$_temp0';
  }

  @override
  String get eventShareRemoveCaption => 'Eliminați descrierea';

  @override
  String eventShareRemovePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminați $count de fotografii',
      few: 'Eliminați $count fotografii',
      one: 'Eliminați 1 fotografie',
    );
    return '$_temp0';
  }

  @override
  String eventShareRemoveTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminați $count de texte',
      few: 'Eliminați $count texte',
      one: 'Eliminați 1 text',
    );
    return '$_temp0';
  }

  @override
  String get eventShareReport => 'Raportul dvs.';

  @override
  String get eventShareSave => 'Salvați…';

  @override
  String eventShareSaved(String name) {
    return 'Salvat: $name';
  }

  @override
  String get eventShareSayHint => 'Ce ar trebui să se schimbe?';

  @override
  String get eventShareSayNoModel =>
      'Configurați un model AI pentru categoria acestui eveniment ca să spuneți ce ar trebui să se schimbe.';

  @override
  String get eventShareSayNothing =>
      'Nu a rezultat nicio modificare. Spuneți altfel.';

  @override
  String get eventShareShare => 'Distribuiți…';

  @override
  String get eventShareShowMap => 'Afișați harta';

  @override
  String get eventShareShowPeople => 'Spuneți cine a fost acolo';

  @override
  String get eventShareShowReport => 'Afișați raportul dvs.';

  @override
  String eventShareSlideNumber(int page, int pages) {
    return 'Imaginea $page din $pages';
  }

  @override
  String get eventShareStory => 'Story';

  @override
  String get eventShareThinking => 'Se analizează…';

  @override
  String get eventShareTitle => 'Distribuiți rezumatul';

  @override
  String get eventShareWhichPhoto => 'Care fotografie?';

  @override
  String get eventShareWholePhoto => 'Afișați toată fotografia';

  @override
  String eventShareWith(String people) {
    return 'cu $people';
  }

  @override
  String get eventShareZoomIn => 'Măriți';

  @override
  String eventShareZoomInOn(String spot) {
    return 'Măriți: $spot';
  }

  @override
  String eventsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Peste $days de zile',
      few: 'Peste $days zile',
      one: 'Mâine',
      zero: 'Astăzi',
    );
    return '$_temp0';
  }

  @override
  String get eventsIntensityClear => 'Clar';

  @override
  String get eventsIntensityDeep => 'Profund';

  @override
  String get eventsIntensityLight => 'Ușor';

  @override
  String get eventsIntensityQuestion => 'Cât de puternic ați simțit?';

  @override
  String get eventsLanguageLabel => 'Limbă';

  @override
  String eventsMetricPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de fotografii',
      few: '$count fotografii',
      one: '1 fotografie',
    );
    return '$_temp0';
  }

  @override
  String eventsMetricTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sarcini',
      few: '$count sarcini',
      one: '1 sarcină',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewEvent => 'Eveniment nou';

  @override
  String get eventsNoResults => 'Niciun eveniment corespunzător';

  @override
  String get eventsNoveltyDifferent => 'Puțin diferit';

  @override
  String get eventsNoveltyFirstTime => 'Prima dată';

  @override
  String get eventsNoveltyQuestion => 'Cât de nou a fost?';

  @override
  String get eventsNoveltyRoutine => 'Rutină';

  @override
  String get eventsPageTitle => 'Evenimente';

  @override
  String get eventsPeopleAdd => 'Adăugați persoane';

  @override
  String get eventsPeopleEdit => 'Editați persoanele';

  @override
  String get eventsPeoplePickerTitle => 'Cine a fost acolo?';

  @override
  String get eventsPeopleSaveFailed =>
      'Nu s-a putut actualiza cine a fost acolo.';

  @override
  String get eventsPeopleSection => 'Persoane';

  @override
  String get eventsPhotoAnalysisOpen => 'Deschideți analiza fotografiei';

  @override
  String get eventsPhotoAnalysisOpenEntry => 'Deschideți fotografia';

  @override
  String get eventsPhotoAnalysisTitle => 'Ce arată fotografia';

  @override
  String eventsPhotoPosition(int index, int count) {
    return 'Fotografia $index din $count';
  }

  @override
  String get eventsPhotosSection => 'Fotografii';

  @override
  String get eventsPhotoTilesTooltip => 'Dale cu fotografii';

  @override
  String get eventsPlacesNoneDuringEvent =>
      'Nu a fost înregistrat niciun loc între începutul și sfârșitul evenimentului.';

  @override
  String get eventsPlacesSection => 'Locuri';

  @override
  String get eventsPlacesShowAll => 'Afișați toate intrările asociate';

  @override
  String get eventsProjectAdd => 'Adăugați la un proiect';

  @override
  String get eventsProjectEdit => 'Schimbați proiectul';

  @override
  String get eventsProjectSaveFailed =>
      'Nu s-a putut schimba proiectul acestui eveniment.';

  @override
  String eventsRatingStarLabel(int starIndex, int totalStars) {
    return 'Acordați $starIndex din $totalStars stele';
  }

  @override
  String get eventsRecapAwaitingContent =>
      'Adăugați o fotografie sau o notă, iar rezumatul va apărea aici.';

  @override
  String get eventsRecapUnavailable => 'Rezumatul nu a putut fi încărcat.';

  @override
  String get eventsSearchHint => 'Căutați evenimente';

  @override
  String get eventsSectionUpcoming => 'Viitoare';

  @override
  String get eventsStatusCancelled => 'Anulat';

  @override
  String get eventsStatusCompleted => 'Finalizat';

  @override
  String get eventsStatusMissed => 'Ratat';

  @override
  String get eventsStatusOngoing => 'În desfășurare';

  @override
  String get eventsStatusPickerTitle => 'Stare';

  @override
  String get eventsStatusPlanned => 'Planificat';

  @override
  String get eventsStatusPostponed => 'Amânat';

  @override
  String get eventsStatusRescheduled => 'Reprogramat';

  @override
  String get eventsStatusTentative => 'Provizoriu';

  @override
  String get eventsSummaryTitle => 'Rezumat';

  @override
  String get eventsTasksSection => 'Sarcini';

  @override
  String get eventsTimelineEmpty =>
      'Adăugați fotografii, notițe sau o notă vocală';

  @override
  String get eventsTimelineNote => 'Notă';

  @override
  String get eventsTimelinePhoto => 'Fotografie';

  @override
  String get eventsTimelineSection => 'Cronologie';

  @override
  String get eventsTimelineTimeRecording => 'Timp înregistrat';

  @override
  String get eventsTitleHint => 'Titlul evenimentului';

  @override
  String get eventsVoiceNote => 'Notă vocală';

  @override
  String get favoriteLabel => 'Favorit';

  @override
  String get fileMenuNewEllipsis => 'Nou ...';

  @override
  String get fileMenuNewEntry => 'Intrare nouă';

  @override
  String get fileMenuNewScreenshot => 'Captură de ecran';

  @override
  String get fileMenuNewTask => 'Sarcină';

  @override
  String get fileMenuTitle => 'Fișier';

  @override
  String get filterSelectionNoMatches => 'Fără rezultate';

  @override
  String get frontChatActionFailed => 'Nu a reușit. Încercați din nou.';

  @override
  String frontChatArchivedRow(int count) {
    return 'Conversații arhivate · $count';
  }

  @override
  String get frontChatArchivedToast => 'Conversație arhivată.';

  @override
  String frontChatCategoryChip(String name) {
    return 'Categoria acestei conversații: $name';
  }

  @override
  String get frontChatCategoryEverything => 'Tot';

  @override
  String get frontChatCategorySheetBody =>
      'De acum înainte, răspunsurile din această conversație se bazează doar pe această categorie.';

  @override
  String get frontChatCategorySheetMention =>
      'Dacă tastați @ într-un mesaj, restrângeți doar acea întrebare.';

  @override
  String get frontChatCategorySheetTitle => 'Conversație într-o categorie';

  @override
  String get frontChatCompanionShow => 'Afișați însoțitorul';

  @override
  String get frontChatDeleteExplanation =>
      'Ștergeți această conversație? Mesajele ei sunt ascunse pe toate dispozitivele, nu șterse definitiv. Ce ați salvat din această conversație rămâne unde este.';

  @override
  String get frontChatDraftNext => 'Ciorna următoare';

  @override
  String frontChatDraftPage(int page, int count) {
    return '$page/$count';
  }

  @override
  String frontChatDraftPageLabel(int page, int count) {
    return 'Ciorna $page din $count';
  }

  @override
  String get frontChatDraftPrevious => 'Ciorna anterioară';

  @override
  String get frontChatDrawerClose => 'Închideți conversațiile';

  @override
  String get frontChatEmpty =>
      'Întrebați despre o sarcină, un obiectiv, un proiect sau o persoană, sau spuneți ce s-a întâmplat. Răspunde agentul potrivit și nimic nu se arhivează până nu atingeți.';

  @override
  String get frontChatFailedAuthentication =>
      'Furnizorul dumneavoastră de AI a refuzat cheia API. Verificați-o în Setări.';

  @override
  String get frontChatFailedNetwork =>
      'Furnizorul dumneavoastră de AI nu poate fi contactat. Verificați conexiunea, apoi încercați din nou.';

  @override
  String get frontChatFailedNoAnswer =>
      'Însoțitorul nu a terminat răspunsul. Încercați din nou sau formulați altfel.';

  @override
  String get frontChatFailedNoModel =>
      'Nu este configurat niciun model AI pentru însoțitor. Alegeți unul în Setări.';

  @override
  String get frontChatFailedProvider =>
      'Furnizorul dumneavoastră de AI a răspuns cu o eroare. Încercați din nou în câteva momente.';

  @override
  String get frontChatFailedRateLimit =>
      'Furnizorul dumneavoastră de AI limitează cererile acum. Așteptați puțin, apoi încercați din nou.';

  @override
  String get frontChatFailedTimeout =>
      'Furnizorul dumneavoastră de AI a răspuns prea greu. Încercați din nou.';

  @override
  String frontChatInboxChip(int count) {
    return 'Primite $count';
  }

  @override
  String get frontChatInboxEmpty => 'Nimic nu vă așteaptă.';

  @override
  String get frontChatInboxTitle => 'Primite';

  @override
  String get frontChatMessageActions => 'Acțiuni pentru mesaj';

  @override
  String get frontChatMessageBusy => 'Încă se lucrează la el';

  @override
  String get frontChatMessageBusyHint =>
      'Opriți mai întâi însoțitorul pentru a edita mesajul.';

  @override
  String get frontChatMessageCopied => 'Mesaj copiat';

  @override
  String get frontChatMessageCopy => 'Copiați';

  @override
  String get frontChatMessageEdit => 'Editați';

  @override
  String frontChatMessageSentAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get frontChatMessageStopped => 'Oprit';

  @override
  String get frontChatNoChats =>
      'Încă nu există conversații. Puneți o întrebare pentru a începe una.';

  @override
  String get frontChatNoMatchingChats =>
      'Niciun titlu de conversație nu se potrivește.';

  @override
  String get frontChatOlder => 'Mai vechi';

  @override
  String get frontChatOpen => 'Întrebați însoțitorul';

  @override
  String get frontChatPlaceholder => 'Întrebați orice…';

  @override
  String frontChatPlaceholderScoped(String category) {
    return 'Întrebați despre $category…';
  }

  @override
  String get frontChatPrevious7Days => 'Ultimele 7 zile';

  @override
  String frontChatProfileChanged(String profile) {
    return 'Însoțitorul folosește acum $profile';
  }

  @override
  String get frontChatProfileFollowsDefault =>
      'Însoțitorul urmează acum profilul implicit din Setări';

  @override
  String get frontChatProfileMenuItem => 'Profil AI';

  @override
  String get frontChatProfileUseDefault => 'Implicit din Setări';

  @override
  String get frontChatReplayAnswer => 'Spuneți din nou';

  @override
  String get frontChatResponding => 'Caută cine știe…';

  @override
  String get frontChatRowMenuHint => 'Acțiunile conversației';

  @override
  String get frontChatSearchChats => 'Căutați în conversații';

  @override
  String get frontChatSpokenAnswers => 'Răspunsuri rostite';

  @override
  String get frontChatStarterDueToday => 'Ce este scadent astăzi?';

  @override
  String get frontChatStarterOverdue => 'Ce este întârziat?';

  @override
  String get frontChatStarterThisWeek => 'La ce am lucrat săptămâna aceasta?';

  @override
  String get frontChatTitle => 'Însoțitor';

  @override
  String get frontChatYesterday => 'Ieri';

  @override
  String frontDayPlanMore(int count) {
    return 'Încă $count';
  }

  @override
  String get frontDoorActionFailed => 'Nu a reușit.';

  @override
  String get frontDoorAnswerHidden =>
      'Ascuns: se bazează pe ceva ce nu mai puteți vedea.';

  @override
  String frontDoorAttribution(String owner) {
    return 'De la $owner';
  }

  @override
  String frontDoorAwaitingReply(String owner) {
    return '$owner încă răspunde…';
  }

  @override
  String get frontDoorChangeDay => 'Modificați ziua de azi';

  @override
  String get frontDoorCoverRequested => 'copertă solicitată';

  @override
  String get frontDoorDayPlanned => 'Planul de azi a fost modificat';

  @override
  String get frontDoorDayProposal => 'Modificați planul de azi?';

  @override
  String get frontDoorDeclined => 'Neînregistrat';

  @override
  String get frontDoorEventCreated => 'Transformat în eveniment';

  @override
  String frontDoorFailed(String owner) {
    return 'Întrebarea către $owner a eșuat.';
  }

  @override
  String get frontDoorFile => 'Înregistrați';

  @override
  String frontDoorFiledUnder(String owner) {
    return 'Înregistrat sub $owner';
  }

  @override
  String get frontDoorFromJournal => 'Din jurnalul dumneavoastră';

  @override
  String get frontDoorInbox => 'Unde ar trebui să ajungă?';

  @override
  String get frontDoorInboxInstead => 'Unde ar trebui să ajungă, atunci?';

  @override
  String get frontDoorIncomplete => 'poate fi incomplet';

  @override
  String frontDoorInferenceUnavailable(String owner) {
    return '$owner nu are o configurație AI funcțională.';
  }

  @override
  String get frontDoorJournalUnavailable =>
      'Nicio configurație AI nu poate răspunde din jurnalul dumneavoastră.';

  @override
  String get frontDoorKindGoal => 'obiectivul';

  @override
  String get frontDoorKindOther => 'aceasta';

  @override
  String get frontDoorKindPerson => 'persoana';

  @override
  String get frontDoorKindProject => 'proiectul';

  @override
  String get frontDoorKindTask => 'sarcina';

  @override
  String get frontDoorLeaveIt => 'Lăsați-l, nu se creează nimic';

  @override
  String get frontDoorLeft => 'Lăsat aici, în conversație';

  @override
  String get frontDoorMakeEvent => 'Transformați în eveniment';

  @override
  String get frontDoorMakeEventHint =>
      'Un eveniment provizoriu, intitulat cu cuvintele dvs.';

  @override
  String get frontDoorMakePrompt => 'Sarcină cu specificație';

  @override
  String get frontDoorMakePromptHint =>
      'O sarcină și o specificație din cuvintele dvs.';

  @override
  String get frontDoorMakeTask => 'Transformați în sarcină';

  @override
  String get frontDoorMakeTaskHint =>
      'O sarcină din cuvintele dvs., după câteva opțiuni';

  @override
  String get frontDoorNewProject => 'Proiect nou…';

  @override
  String get frontDoorNewProjectHint =>
      'Deschide un proiect nou cu cuvintele dvs.';

  @override
  String frontDoorNoAgent(String owner) {
    return '$owner nu are încă un agent care să poată fi întrebat.';
  }

  @override
  String get frontDoorNoDoor => 'Deocamdată nu există unde să fie dus.';

  @override
  String get frontDoorNotThis => 'Altundeva';

  @override
  String get frontDoorOpen => 'Deschideți';

  @override
  String get frontDoorProjectCreated => 'Transformat în proiect';

  @override
  String get frontDoorPromptRequested => 'specificație solicitată';

  @override
  String frontDoorProposal(String owner) {
    return 'Înregistrați sub $owner?';
  }

  @override
  String get frontDoorSavedAsNote => 'Salvat ca notiță';

  @override
  String get frontDoorSaveNote => 'Salvați ca notiță';

  @override
  String get frontDoorSaveNoteHint => 'Păstrează cuvintele dvs. așa cum sunt';

  @override
  String get frontDoorSearchingJournal => 'Se caută în jurnalul dumneavoastră…';

  @override
  String get frontDoorSources => 'Surse';

  @override
  String get frontDoorStartGoal => 'Începeți un obiectiv…';

  @override
  String get frontDoorStartGoalHint =>
      'Deschide asistentul de obiective cu cuvintele dvs.';

  @override
  String get frontDoorSuggested => 'Sugerat';

  @override
  String get frontDoorSummaryBased => 'din rezumate';

  @override
  String get frontDoorTaskCreated => 'Transformat în sarcină';

  @override
  String get frontDoorTryAgain => 'Încercați din nou';

  @override
  String get frontDoorUndo => 'Anulați';

  @override
  String frontDoorUnfiled(String owner) {
    return 'Scos din $owner. Înregistrați din nou?';
  }

  @override
  String frontDoorWalking(String owner) {
    return 'Întreabă $owner…';
  }

  @override
  String frontDueSectionOverdueAndThrough(String date) {
    return 'Restante și scadente până la $date';
  }

  @override
  String get frontDueSectionOverdueAndToday => 'Restante și scadente astăzi';

  @override
  String frontDueSectionThrough(String date) {
    return 'Scadente până la $date';
  }

  @override
  String get frontLoggedTimeExpand => 'Măriți graficul';

  @override
  String get frontPreviewCoverDrawing => 'Se desenează coperta…';

  @override
  String get frontPreviewCoverFailed => 'Coperta nu a putut fi desenată';

  @override
  String get frontPreviewPromptFailed => 'Specificația nu a putut fi scrisă';

  @override
  String get frontPreviewPromptToReview =>
      'Specificația vă așteaptă revizuirea în sarcină';

  @override
  String get frontPreviewPromptWriting => 'Se scrie specificația…';

  @override
  String get frontPullRequestsLinesAdded => 'Linii adăugate';

  @override
  String get frontPullRequestsLinesDeleted => 'Linii șterse';

  @override
  String get frontTaskActions => 'Acțiuni pentru sarcină';

  @override
  String get frontTaskChangeStatus => 'Schimbați starea…';

  @override
  String get frontTaskCreatedSpoken => 'Gata, am creat sarcina.';

  @override
  String get frontTaskMoveToProject => 'Mutați în proiect…';

  @override
  String get frontTaskReschedule => 'Reprogramați…';

  @override
  String get frontTaskSetupAsk =>
      'Iată ce am înțeles. Doriți să schimbați ceva?';

  @override
  String get frontTaskSetupAskPlain =>
      'Doriți să setați ceva înainte să o creez?';

  @override
  String get frontTaskSetupCover => 'Copertă';

  @override
  String get frontTaskSetupCoverGenerate => 'Generați coperta';

  @override
  String get frontTaskSetupCreate => 'Creați sarcina';

  @override
  String get frontTaskSetupNoCover => 'Fără copertă';

  @override
  String get frontTaskSetupPickDate => 'Alegeți o dată…';

  @override
  String get frontTaskSetupToday => 'Astăzi';

  @override
  String get frontTaskSetupTomorrow => 'Mâine';

  @override
  String get geminiThinkingModeHighDescription =>
      'Raționament cel mai profund; poate crește latența și costul.';

  @override
  String get geminiThinkingModeHighLabel => 'Ridicat';

  @override
  String get geminiThinkingModeLowDescription =>
      'Raționament redus pentru prompturi zilnice rapide.';

  @override
  String get geminiThinkingModeLowLabel => 'Redus';

  @override
  String get geminiThinkingModeMediumDescription =>
      'Raționament echilibrat pentru răspunsuri mai atente.';

  @override
  String get geminiThinkingModeMediumLabel => 'Mediu';

  @override
  String get geminiThinkingModeMinimalDescription =>
      'Cea mai rapidă setare; Gemini poate gândi totuși scurt la prompturi complexe.';

  @override
  String get geminiThinkingModeMinimalLabel => 'Minim';

  @override
  String get generateCoverArt => 'Generează copertă';

  @override
  String get generateCoverArtSubtitle =>
      'Creează imagine din descrierea vocală';

  @override
  String githubAlsoLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Legat și de alte $count de sarcini',
      few: 'Legat și de alte $count sarcini',
      one: 'Legat și de o altă sarcină',
    );
    return '$_temp0';
  }

  @override
  String githubAlsoLinkedTo(String title) {
    return 'Legat și de „$title”';
  }

  @override
  String get githubChangeOwed =>
      'Salvat pe acest dispozitiv. Încă nu a putut fi trimis pe celelalte dispozitive ale dvs.; Lotti încearcă din nou la următoarea pornire.';

  @override
  String get githubCheckOtherDevices =>
      'Verificați celelalte dispozitive ale mele';

  @override
  String githubChecksFailing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de verificări eșuate',
      few: '$count verificări eșuate',
      one: '1 verificare eșuată',
    );
    return '$_temp0';
  }

  @override
  String get githubChecksHidden =>
      'CI poate fi incompletă: tokenul nu poate citi verificările';

  @override
  String get githubChecksPassing => 'Verificări reușite';

  @override
  String githubChecksProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed din $total de verificări finalizate',
      few: '$completed din $total verificări finalizate',
      one: '$completed din 1 verificare finalizată',
    );
    return '$_temp0';
  }

  @override
  String get githubConnectButton => 'Conectați';

  @override
  String githubConnectedAs(String login) {
    return 'Conectat ca @$login';
  }

  @override
  String githubConnectedToast(String login) {
    return 'Conectat la GitHub ca @$login';
  }

  @override
  String get githubConnectSaveFailed =>
      'GitHub l-a acceptat, dar Lotti nu l-a putut salva în spațiul securizat de chei. Încercați din nou.';

  @override
  String get githubConnectSaveFailedTitle => 'Tokenul nu a fost salvat';

  @override
  String get githubCreateTokenButton => 'Creați un token pe GitHub';

  @override
  String get githubCreateTokenOpenFailed =>
      'Creați tokenul pe github.com, la Settings → Developer settings → Personal access tokens.';

  @override
  String get githubCreateTokenOpenFailedTitle => 'Browserul nu s-a deschis';

  @override
  String get githubDescriptionHeading => 'Descriere';

  @override
  String get githubDisconnectButton => 'Deconectați';

  @override
  String get githubDisconnectedToast => 'Deconectat de la GitHub';

  @override
  String get githubDisconnectFailed =>
      'Acest dispozitiv nu a putut elimina tokenul. Încercați din nou.';

  @override
  String get githubDisconnectFailedTitle => 'Tokenul nu a fost eliminat';

  @override
  String get githubFailureForbidden =>
      'Tokenul nu are voie să citească acest lucru. Verificați-i permisiunile.';

  @override
  String get githubFailureInvalidResponse =>
      'GitHub a trimis un răspuns pe care Lotti nu l-a putut citi.';

  @override
  String get githubFailureNotFound =>
      'Nu a fost găsit sau tokenul dvs. nu vede acest depozit.';

  @override
  String get githubFailureNoToken =>
      'Adăugați mai întâi tokenul dvs. GitHub în Setări → Setări avansate → GitHub.';

  @override
  String get githubFailureOffline =>
      'GitHub nu poate fi accesat. Verificați conexiunea.';

  @override
  String githubFailureRateLimited(String time) {
    return 'Limita de solicitări GitHub a fost atinsă. Lotti va încerca din nou după $time.';
  }

  @override
  String get githubFailureRateLimitedLater =>
      'Limita de solicitări GitHub a fost atinsă. Încercați din nou mai târziu.';

  @override
  String get githubFailureServer =>
      'GitHub a avut o problemă. Încercați din nou mai târziu.';

  @override
  String get githubFailureUnauthorized =>
      'GitHub a respins tokenul. Este posibil să fi expirat sau să fi fost revocat.';

  @override
  String get githubImageActions => 'Acțiuni pentru imagine';

  @override
  String get githubImageAdded => 'Imaginea a fost adăugată la sarcină';

  @override
  String get githubImageAddFailed =>
      'Imaginea nu a putut fi adăugată la sarcină.';

  @override
  String get githubImageAddToTask => 'Adăugați la sarcină';

  @override
  String githubImageLoading(String host) {
    return 'Se încarcă imaginea de la $host';
  }

  @override
  String githubImageUnavailable(String host) {
    return 'Imaginea de la $host nu a putut fi încărcată';
  }

  @override
  String get githubImageViewFullSize => 'Vizualizați la dimensiune completă';

  @override
  String get githubLinkAlreadyLinked =>
      'Acest pull request este deja legat de această sarcină.';

  @override
  String get githubLinkButton => 'Legați';

  @override
  String githubLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Acest pull request este deja legat de alte $count de sarcini. Doriți să-l legați și de aceasta?',
      few:
          'Acest pull request este deja legat de alte $count sarcini. Doriți să-l legați și de aceasta?',
      one: 'Acest pull request este deja legat de o altă sarcină. Doriți să-l legați și de aceasta?',
    );
    return '$_temp0';
  }

  @override
  String githubLinkedElsewhereNamed(String title) {
    return 'Acest pull request este deja legat de „$title”. Doriți să-l legați și de această sarcină?';
  }

  @override
  String get githubLinkElsewhereDecline => 'Nu legați';

  @override
  String get githubLinkHereToo => 'Legați și aici';

  @override
  String get githubLinkNotAPullRequest => 'Acesta nu este un pull request.';

  @override
  String get githubLinkNotGitHub => 'Acesta nu este un link către github.com.';

  @override
  String get githubLinkNotStored =>
      'Legătura nu a putut fi salvată. Încercați din nou.';

  @override
  String get githubLinkPullRequestTitle => 'Legați un pull request';

  @override
  String get githubLinkUrlHint => 'https://github.com/proprietar/repo/pull/123';

  @override
  String get githubLinkUrlLabel => 'URL sau proprietar/repo#123';

  @override
  String get githubMergeBehind => 'În urma ramurii de bază';

  @override
  String get githubMergeBlocked => 'Blocat de regulile ramurii';

  @override
  String get githubMergeConflicts => 'Conflicte de îmbinare';

  @override
  String get githubNoDescription => 'Acest pull request nu are descriere.';

  @override
  String get githubNoSummaryYet => 'Încă nu a fost rezumat.';

  @override
  String get githubNoTokenFromOtherDevices =>
      'Încă nu a sosit niciun token de pe celelalte dispozitive ale dvs. Pe un dispozitiv care are unul, folosiți „Trimiteți pe celelalte dispozitive ale mele”.';

  @override
  String get githubNotRefreshed => 'Actualizarea a eșuat';

  @override
  String get githubNotRefreshedYet => 'Neactualizat încă';

  @override
  String get githubOpenOnGitHub => 'Deschideți pe GitHub';

  @override
  String githubPickerEmpty(String repository) {
    return 'Nu mai rămâne niciun pull request deschis în $repository de legat.';
  }

  @override
  String get githubPickerLinking => 'Se leagă pull request-ul';

  @override
  String get githubPickerLoading => 'Se încarcă pull request-urile deschise';

  @override
  String get githubPickerNoRepository =>
      'Atribuiți un depozit GitHub categoriei acestei sarcini pentru a alege dintre pull request-urile sale deschise.';

  @override
  String githubPickerOpenIn(String repository) {
    return 'Sau alegeți unul din $repository';
  }

  @override
  String get githubPullRequestActions => 'Acțiuni pentru pull request';

  @override
  String githubPullRequestSize(int additions, int deletions) {
    return '$additions linii adăugate, $deletions eliminate';
  }

  @override
  String get githubPullRequestsTitle => 'Pull request-uri';

  @override
  String get githubRefreshingPullRequest => 'Se actualizează pull request-ul';

  @override
  String get githubRefreshPullRequest => 'Actualizați pull request-ul';

  @override
  String get githubRepositoryHelper =>
      'proprietar/repo sau linkul depozitului pe github.com';

  @override
  String get githubRepositoryHint => 'proprietar/repo';

  @override
  String get githubRepositoryInvalid =>
      'Nu este un depozit GitHub. Scrieți proprietar/repo.';

  @override
  String get githubRepositoryLabel => 'Depozit';

  @override
  String get githubRepositorySectionDescription =>
      'Depozitul în care lucrează sarcinile acestei categorii. Când legați un pull request de una dintre ele, puteți alege dintre pull request-urile deschise ale acestui depozit.';

  @override
  String get githubRepositorySectionTitle => 'GitHub';

  @override
  String get githubReviewApproved => 'Aprobat';

  @override
  String get githubReviewChangesRequested => 'Modificări solicitate';

  @override
  String get githubReviewPending => 'Revizuire solicitată';

  @override
  String get githubSendFailed =>
      'Nu a putut fi trimis pe celelalte dispozitive ale dvs. Încercați din nou.';

  @override
  String get githubSendToOtherDevices =>
      'Trimiteți pe celelalte dispozitive ale mele';

  @override
  String get githubSentToOtherDevices =>
      'Trimis. Celelalte dispozitive ale dvs. îl preiau la următoarea sincronizare.';

  @override
  String get githubStatusClosed => 'Închis';

  @override
  String get githubStatusDraft => 'Ciornă';

  @override
  String get githubStatusMerged => 'Îmbinat';

  @override
  String get githubStatusOpen => 'Deschis';

  @override
  String get githubSummarize => 'Rezumați';

  @override
  String get githubSummarizeAgain => 'Rezumați din nou';

  @override
  String get githubSummarizing => 'Se scrie rezumatul';

  @override
  String get githubSummaryAutomaticOff =>
      'Rezumatele automate sunt dezactivate pentru categoria acestei sarcini. Atingeți Rezumați pentru a scrie unul.';

  @override
  String get githubSummaryBusy => 'Un rezumat este deja în curs de scriere.';

  @override
  String get githubSummaryFailed =>
      'Rezumatul nu a putut fi scris. Încercați din nou.';

  @override
  String get githubSummaryHeading => 'Pe scurt';

  @override
  String get githubSummaryNoModel =>
      'Nu există niciun model configurat pentru agentul acestei sarcini, deci rezumatul nu poate fi scris.';

  @override
  String get githubSummaryOnNextRefresh =>
      'Un rezumat va fi scris la următoarea actualizare a acestui pull request sau îl puteți rezuma acum.';

  @override
  String get githubTokenChecksCaveat =>
      'Verificările CI ale depozitelor private pot fi incomplete: GitHub nu oferă acestor tokenuri acces la check run-uri.';

  @override
  String get githubTokenHide => 'Ascundeți tokenul';

  @override
  String get githubTokenIntro =>
      'Lotti citește pull request-urile pe care le legați de sarcini cu un token doar de citire din contul dvs. GitHub. Creați-l pe GitHub — permisiunile sunt deja completate —, alegeți depozitele, apoi lipiți tokenul aici.';

  @override
  String get githubTokenLabel => 'Token de acces personal';

  @override
  String get githubTokenPrivacy =>
      'Tokenul se sincronizează criptat end-to-end cu celelalte dispozitive ale dvs. Lotti îl folosește doar pentru cereri către api.github.com.';

  @override
  String get githubTokenShow => 'Afișați tokenul';

  @override
  String get githubTrackPullRequests => 'Urmărirea pull request-urilor';

  @override
  String get githubTrackPullRequestsHint =>
      'Adaugă o secțiune pentru pull request-urile care implementează această sarcină.';

  @override
  String get githubUnlinkPullRequest => 'Dezlegați pull request-ul';

  @override
  String get goalAddMenuTitle => 'Adăugați la acest obiectiv';

  @override
  String get goalAddWriteCheckIn => 'Scrieți o raportare';

  @override
  String get goalAssessmentHistoryTitle => 'Reflecții zilnice';

  @override
  String get goalAssessmentImproving => 'Se îmbunătățește';

  @override
  String get goalAssessmentMeasuredReadOnly =>
      'Măsurat de Lotti - această parte nu este editabilă.';

  @override
  String get goalAssessmentMeasuredTitle => 'Ce a măsurat Lotti';

  @override
  String get goalAssessmentMet => 'Îndeplinit';

  @override
  String get goalAssessmentMissed => 'Neîndeplinit';

  @override
  String get goalAssessmentMixed => 'Mixt';

  @override
  String get goalAssessmentNote => 'Notă (opțional)';

  @override
  String get goalAssessmentPerDimension =>
      'Evaluați dimensiunile individuale (opțional)';

  @override
  String get goalAssessmentRecorded => 'Înregistrat';

  @override
  String goalAssessmentRecordFor(String dayName) {
    return 'Înregistrare pentru $dayName';
  }

  @override
  String get goalAssessmentReflectToday => 'Reflectați la azi';

  @override
  String goalAssessmentSpecVersion(int version) {
    return 'S-a aplicat obiectivul v$version';
  }

  @override
  String goalAssessmentSuggestedProvenance(String agentName) {
    return 'Sugerat de $agentName, acceptat de dvs.';
  }

  @override
  String get goalAssessmentSuggestedProvenanceGeneric =>
      'Sugerat de agentul dvs. de obiectiv, acceptat de dvs.';

  @override
  String get goalAssessmentSuggestionHint =>
      'Sugerat pe baza datelor măsurate — schimbă-l dacă nu ești de acord.';

  @override
  String get goalAssessmentUserProvenance => 'Evaluat de dvs.';

  @override
  String get goalAssessmentVerdictTitle => 'Cum a fost ziua?';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent% din obiectiv';
  }

  @override
  String goalBannerHiddenFromBar(String countdown) {
    return 'Ascuns din bara de bannere · revine în $countdown';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Banner pentru obiectivul $goalTitle';
  }

  @override
  String goalBufferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile de rezervă',
      few: '$count zile de rezervă',
      one: '1 zi de rezervă',
      zero: 'Rezerva se termină azi',
    );
    return '$_temp0';
  }

  @override
  String get goalCharterAdd => 'Scrieți despre acest obiectiv';

  @override
  String get goalCharterHint =>
      'La ce servește acest obiectiv, ce contează pentru dvs. și cum ar trebui să vă îndrume antrenorul? De exemplu: puneți-mi o întrebare ghidată în fiecare dimineață.';

  @override
  String get goalCharterOverBudget =>
      'Antrenorul poate citi doar prima parte. Scurtați sau combinați intrările, ca să fie citit totul.';

  @override
  String get goalCharterRecord => 'Vorbiți despre acest obiectiv';

  @override
  String get goalCharterRecordingKept =>
      'Nu s-a putut adăuga la acest obiectiv. Înregistrarea dumneavoastră este salvată în jurnal.';

  @override
  String get goalCharterSaveFailed => 'Nu s-a salvat. Încercați din nou.';

  @override
  String get goalCharterTitle => 'Despre acest obiectiv';

  @override
  String get goalChartSevenDayAverage => 'Media pe 7 zile';

  @override
  String get goalChartStepsDaily => 'Pași';

  @override
  String get goalChartStepsPerDay => 'Pași pe zi';

  @override
  String goalChatEmpty(String agentName) {
    return 'Începeți o conversație cu $agentName.';
  }

  @override
  String get goalChatFailed => 'Mesajul nu a fost trimis.';

  @override
  String get goalChatHistoryError =>
      'Această conversație nu poate fi încărcată acum.';

  @override
  String goalChatMessageFooter(Object author, Object time) {
    return '$author · $time';
  }

  @override
  String goalChatMessageSemantics(String author, String time, String message) {
    return '$author, $time: $message';
  }

  @override
  String get goalChatPageTitle => 'Conversație';

  @override
  String goalChatPlaceholder(String agentName) {
    return 'Vorbiți cu $agentName…';
  }

  @override
  String goalChatResponding(String agentName) {
    return '$agentName răspunde…';
  }

  @override
  String goalChatTalkTo(String agentName) {
    return 'Vorbiți cu $agentName';
  }

  @override
  String get goalChatTalkToAgent => 'Vorbiți cu agentul';

  @override
  String get goalChatTalkToCoach => 'Vorbiți cu antrenorul';

  @override
  String get goalChatYou => 'Dvs.';

  @override
  String get goalCheckInAddTime => 'Adăugați timp';

  @override
  String get goalCheckInAddVoiceNote => 'Adăugați o notă vocală';

  @override
  String get goalCheckInClose => 'Închideți';

  @override
  String get goalCheckInDayAction => 'Mutați înregistrarea';

  @override
  String get goalCheckInDayChange =>
      'Schimbați ziua la care se referă această raportare';

  @override
  String get goalCheckInDayRecorded => 'Ziua înregistrării';

  @override
  String get goalCheckInDayTitle => 'Care zi?';

  @override
  String goalCheckInDimensionsRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de dimensiuni evaluate',
      few: '$count dimensiuni evaluate',
      one: '1 dimensiune evaluată',
    );
    return '$_temp0';
  }

  @override
  String get goalCheckInDiscardDraft => 'Renunțați la ciornă';

  @override
  String get goalCheckInDraftLocal =>
      'La închidere, ciorna rămâne pe acest dispozitiv.';

  @override
  String get goalCheckInDraftRestored => 'Ciornă restaurată';

  @override
  String get goalCheckInHideTimer => 'Ascundeți cronometrul';

  @override
  String get goalCheckInKindNote => 'Notă';

  @override
  String get goalCheckInKindReflection => 'Reflecție zilnică';

  @override
  String get goalCheckInKindVoice => 'Raportare vocală';

  @override
  String goalCheckInMinutes(int count) {
    return '$count min';
  }

  @override
  String get goalCheckInNoteKeptSeparate => 'Păstrată separat de nota scrisă';

  @override
  String goalCheckInRecordedOn(String date, String time) {
    return 'Înregistrat pe $date, $time';
  }

  @override
  String get goalCheckInRecorderBusyBody =>
      'Opriți-o aici și va fi salvată acolo unde a fost pornită. Apoi puteți vorbi.';

  @override
  String get goalCheckInSave => 'Salvați raportarea';

  @override
  String get goalCheckInsEmptyInvitation =>
      'Spuneți-i antrenorului ce se întâmplă cu adevărat — treizeci de secunde, cu propriile cuvinte, ori de câte ori merită.';

  @override
  String get goalCheckInSessionEdit => 'Modificați timpul';

  @override
  String get goalCheckInSessionPause => 'Pauză';

  @override
  String goalCheckInSessionPaused(String elapsed) {
    return 'În pauză · $elapsed';
  }

  @override
  String get goalCheckInSessionResume => 'Reluați';

  @override
  String goalCheckInSessionRunning(String elapsed) {
    return 'Reflecție · $elapsed';
  }

  @override
  String get goalCheckInShowTimer => 'Afișați cronometrul';

  @override
  String get goalCheckInsLoadFailed =>
      'Raportările dumneavoastră nu s-au încărcat.';

  @override
  String get goalCheckInsSeeAll => 'Vedeți toate raportările';

  @override
  String get goalCheckInsTitle => 'Raportări';

  @override
  String goalCheckInsTitleWithCount(int count) {
    return 'Raportări · $count';
  }

  @override
  String get goalCheckInStopRunning => 'Opriți acea înregistrare';

  @override
  String get goalCheckInTimeQuickPickHint => 'Cât a durat această raportare?';

  @override
  String goalCheckInTimeSemanticsLabel(String label) {
    return 'Timp petrecut: $label';
  }

  @override
  String get goalCheckInTimeSpentTitle => 'Timp petrecut';

  @override
  String goalCheckInTimeSpentValue(String label) {
    return 'Timp petrecut · $label';
  }

  @override
  String get goalCheckInTranscriptionOff =>
      'Actualizările automate sunt dezactivate pentru acest obiectiv, așa că notificarea dvs. nu a fost transcrisă. Apăsați Reîncercați pentru a o transcrie acum.';

  @override
  String get goalCheckInUnderAMinute => '< 1 min';

  @override
  String get goalCheckInWritePlaceholder => 'Ce se întâmplă?';

  @override
  String goalCoachBehind(String title, int done, int target) {
    return '$title este în urmă: $done din $target.';
  }

  @override
  String goalCoachNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de obiective au nevoie de dumneavoastră astăzi.',
      few: '$count obiective au nevoie de dumneavoastră astăzi.',
      one: 'Un obiectiv are nevoie de dumneavoastră astăzi.',
    );
    return '$_temp0';
  }

  @override
  String get goalCoachNothingToday =>
      'Astăzi nimic nu are nevoie de dumneavoastră.';

  @override
  String get goalCoachPlayAloud => 'Redați cu voce tare';

  @override
  String get goalCoachTitle => 'Antrenorul dumneavoastră';

  @override
  String get goalCoachTodayDone => 'Cu aceasta, ziua de astăzi este încheiată.';

  @override
  String get goalCoarseHealthBehind => 'În urmă';

  @override
  String get goalCoarseHealthNotEnoughData => 'Date insuficiente';

  @override
  String get goalCompositeLastSevenDays => 'Ultimele 7 zile';

  @override
  String goalCompositeProgressSummary(
    int metCount,
    int dimensionCount,
    int requiredCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      dimensionCount,
      locale: localeName,
      other: '$dimensionCount de dimensiuni',
      few: '$dimensionCount dimensiuni',
      one: '1 dimensiune',
    );
    String _temp1 = intl.Intl.pluralLogic(
      requiredCount,
      locale: localeName,
      other: '$requiredCount necesare',
      few: '$requiredCount necesare',
      one: '1 necesară',
    );
    return 'Ieri: $metCount din $_temp0 · $_temp1.';
  }

  @override
  String get goalCompositeProgressTitle => 'Tot scopul';

  @override
  String get goalCreateFailed =>
      'Salvarea obiectivului a eșuat — vă rugăm să încercați din nou.';

  @override
  String get goalCreateHabitCountLabel =>
      'De câte ori în 7 zile (fiecare obicei)';

  @override
  String get goalCreateHabitCountRange =>
      'Numărul trebuie să fie între 1 și 7.';

  @override
  String get goalCreateHabitsLabel => 'Obiceiuri de urmărit';

  @override
  String get goalCreateHabitsLoadFailed =>
      'Obiceiurile dvs. nu au putut fi încărcate momentan — încercați din nou în scurt timp.';

  @override
  String get goalCreateNameLabel => 'Nume';

  @override
  String get goalCreateSaveButton => 'Creați obiectivul';

  @override
  String get goalCreateStatementLabel => 'Enunțul obiectivului';

  @override
  String get goalCreateStepsTargetLabel => 'Media pașilor pe zi';

  @override
  String get goalCreateTypeHabits => 'Rutină de obiceiuri';

  @override
  String get goalCreateTypeSteps => 'Pași zilnici (săptămână glisantă)';

  @override
  String get goalCreateValidationMissing =>
      'Dați obiectivului un nume și cel puțin un criteriu.';

  @override
  String goalDayCheckInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de raportări',
      few: '$count raportări',
      one: '1 raportare',
    );
    return '$_temp0';
  }

  @override
  String goalDaysActionsSummary(int met, int total) {
    return 'Ieri: $met din $total făcute.';
  }

  @override
  String goalDaysToRecover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sunt necesare $count de zile reușite pentru revenire',
      few: 'Sunt necesare $count zile reușite pentru revenire',
      one: 'Este necesară 1 zi reușită pentru revenire',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteConfirmButton => 'Ștergeți obiectivul';

  @override
  String get goalDeleteDialogContent =>
      'Aceasta elimină obiectivul și antrenorul său din lista dvs. de pe toate dispozitivele. Nu poate fi anulată.';

  @override
  String get goalDeleteDialogTitle => 'Ștergeți acest obiectiv?';

  @override
  String get goalDeleteMenuItem => 'Ștergeți obiectivul';

  @override
  String goalDetailAlsoInGoal(String goals) {
    return 'Și în $goals';
  }

  @override
  String get goalDetailCompletionRateTitle =>
      'Rata de finalizare a obiectivului';

  @override
  String get goalDetailGoalDaysTitle => 'Zilele obiectivului';

  @override
  String get goalDetailHealthUnavailable =>
      'Starea acestui obiectiv nu a putut fi încărcată momentan.';

  @override
  String get goalDetailNoReport =>
      'Încă nu există raport. Antrenorul va scrie unul după prima schimbare care contează.';

  @override
  String get goalDetailNotFound => 'Acest obiectiv nu mai există.';

  @override
  String goalDetailReadAsOf(String ago) {
    return 'actualizat $ago';
  }

  @override
  String get goalDetailSayingTitle => 'Ce spune agentul dvs.';

  @override
  String get goalDetailSignalsTitle => 'Măsurători';

  @override
  String get goalDetailStatementLabel => 'Obiectivul dvs.';

  @override
  String get goalDetailThisWeekTitle => 'Săptămâna aceasta';

  @override
  String get goalDetailTimelineTitle => 'Interacțiuni';

  @override
  String get goalDetailUpdateFailed => 'Ultima actualizare a eșuat';

  @override
  String goalDetailUpdateFailedWithReason(String reason) {
    return 'Ultima actualizare a eșuat — $reason';
  }

  @override
  String get goalDetailWatchingSignals =>
      'Antrenorul vede doar ce este listat aici.';

  @override
  String get goalDetailWatchingTitle => 'Urmărește';

  @override
  String get goalDimensionCategoryTimeSource => 'Timp de categorie urmărit';

  @override
  String get goalDimensionCheckInTimeSource => 'Timp petrecut cu raportările';

  @override
  String goalDimensionHabitReading(int currentCount, int targetCount) {
    return '$currentCount din $targetCount această fereastră';
  }

  @override
  String goalDimensionHabitReadingOverTarget(
    int currentCount,
    int targetCount,
  ) {
    return '$currentCount această fereastră · țintă $targetCount';
  }

  @override
  String goalDimensionHabitReadingOverTargetWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount · țintă $targetCount · $window';
  }

  @override
  String goalDimensionHabitReadingWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount din $targetCount · $window';
  }

  @override
  String get goalDimensionHabitSource => 'Completari de obiceiuri';

  @override
  String get goalDimensionHealthSource => 'Date de sănătate';

  @override
  String get goalDimensionLabelTimeSource => 'Timp urmărit după etichetă';

  @override
  String get goalDimensionMeasurableSource => 'Măsurătoarea dvs.';

  @override
  String goalDimensionMetricReading(String currentValue, String targetValue) {
    return '$currentValue din $targetValue';
  }

  @override
  String goalDimensionMetricReadingWithUnit(
    String currentValue,
    String targetValue,
    String unitName,
  ) {
    return '$currentValue din $targetValue $unitName';
  }

  @override
  String get goalDimensionNeedsAttentionStatus => 'Necesită atenție';

  @override
  String get goalDimensionNoDataNote =>
      'Nu există încă suficiente date pentru a judeca această dimensiune.';

  @override
  String get goalDimensionOnTargetTodayStatus => 'Țintă atinsă astăzi';

  @override
  String get goalDimensionOnTrackStatus => 'Pe drumul cel bun';

  @override
  String get goalDimensionRecordedByAgent =>
      'Spus de dvs. și înregistrat după aprobarea dvs.';

  @override
  String goalDimensionRecordedByAgentDetails(
    String agentName,
    String recordedAt,
  ) {
    return 'Spus de dvs., înregistrat de $agentName, $recordedAt';
  }

  @override
  String goalDimensionRollingAverageRow(String name) {
    return '$name · media pe 7 zile';
  }

  @override
  String goalDominantIssueBadge(Object dimensionName) {
    return '$dimensionName are nevoie de atenție';
  }

  @override
  String get goalEarlierDayAction => 'Zi anterioară';

  @override
  String goalEarlierDayMarked(String day) {
    return 'Marcat ca făcut pentru $day';
  }

  @override
  String get goalEarlierDaysTitle => 'Marcați o zi anterioară ca făcută';

  @override
  String get goalFormAddDimension => 'Adaugă dimensiune';

  @override
  String get goalFormAddSignal => 'Adăugați ceva de urmărit';

  @override
  String get goalFormBloodPressureSource =>
      'Sistolică și diastolică · mmHg · medie pe 7 zile';

  @override
  String get goalFormBriefingLanguageAutomatic => 'Automat';

  @override
  String goalFormBriefingLanguageAutomaticNamed(String language) {
    return 'Automat · $language';
  }

  @override
  String get goalFormBriefingLanguageHelper =>
      'Limba în care vă scriu rezumatele. Automat urmează jurnalul dvs.';

  @override
  String get goalFormBriefingLanguageLabel => 'Limba rezumatelor';

  @override
  String goalFormBriefingLanguageSuggestion(String language) {
    return 'Jurnalul dvs. este acum în $language.';
  }

  @override
  String goalFormBriefingLanguageUse(String language) {
    return 'Folosiți $language';
  }

  @override
  String goalFormCalendarWeekNote(String habits) {
    return 'Se numără de luni până duminică: $habits.';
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
        '1': 'oră',
        'other': 'ore',
      },
    );
    return '$categoryName: $direction $target $_temp0 în ultimele 7 zile';
  }

  @override
  String get goalFormCategoryTimeSource =>
      'Timp urmărit · ore în ultimele 7 zile';

  @override
  String get goalFormCategoryTimeTarget => 'Ore în ultimele 7 zile';

  @override
  String get goalFormCheckInMinutesPerDay => 'Minute pe zi';

  @override
  String get goalFormCheckInMinutesPerWeek => 'Minute pe săptămână';

  @override
  String get goalFormCheckInsAreSubstanceSubtitle =>
      'Nu doar la faptul că ați raportat.';

  @override
  String get goalFormCheckInsAreSubstanceTitle =>
      'Voi răspunde la ce îmi spuneți';

  @override
  String goalFormCheckInTimeCadence(num minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min de raportări pe zi';
  }

  @override
  String get goalFormCheckInTimeSignal =>
      'minute petrecute cu raportările pentru acest obiectiv';

  @override
  String get goalFormCheckInTimeTitle => 'Timp de raportare';

  @override
  String get goalFormChooseHabit => 'Alegeți un obicei existent';

  @override
  String get goalFormCompositeAll => 'Toate dimensiunile';

  @override
  String get goalFormCompositeAllHint =>
      'Cel mai strict - fiecare dimensiune trebuie îndeplinită.';

  @override
  String get goalFormCompositeAny => 'Orice dimensiune';

  @override
  String get goalFormCompositeAnyHint =>
      'Loosest - o dimensiune întâlnită este suficientă.';

  @override
  String goalFormCompositeAtLeast(int requiredCount, int dimensionCount) {
    return 'Cel puțin $requiredCount de $dimensionCount';
  }

  @override
  String get goalFormCompositeAtLeastHint =>
      'Alegeți câte dimensiuni trebuie îndeplinite.';

  @override
  String get goalFormCompositeRule => 'Cum se îmbină acest obiectiv';

  @override
  String get goalFormConfirmTitle => 'Faceți cunoștință cu antrenorul dvs.';

  @override
  String get goalFormContinue => 'Continuați';

  @override
  String get goalFormCostHonesty =>
      'Folosește furnizorul de IA configurat de dvs. Puteți vedea oricând cât a costat pe pagina acestui obiectiv.';

  @override
  String get goalFormDecreaseTarget => 'Reduceți ținta săptămânală';

  @override
  String get goalFormDefaultPersonaName => 'Juno';

  @override
  String get goalFormDiastolicTarget => 'Diastolică (mmHg)';

  @override
  String get goalFormDirectionAtLeast => 'Cel puțin';

  @override
  String get goalFormDirectionAtMost => 'Cel mult';

  @override
  String get goalFormDiscardChangesMessage =>
      'Renunțați la modificările acestui obiectiv? Versiunea salvată rămâne neschimbată.';

  @override
  String get goalFormEditTitle => 'Editați obiectivul';

  @override
  String goalFormEditVersion(int version) {
    return 'Aceasta pornește versiunea $version. Istoricul dvs. este păstrat.';
  }

  @override
  String get goalFormExampleGym => 'sală de două ori pe săptămână';

  @override
  String get goalFormExampleHealth => 'tensiunea arterială sub control';

  @override
  String get goalFormExampleRead => 'citit înainte de culcare';

  @override
  String get goalFormExampleWalk => 'mai multe plimbări';

  @override
  String get goalFormFooter =>
      'Puteți redenumi, reajusta, întrerupe sau șterge oricând acest obiectiv.';

  @override
  String get goalFormGenericIntentionWords =>
      'și,constant,consecvent,zilnic,zilnică,zi,zile,fiecare,obiectiv,scop,obicei,lună,lunar,luni,pe,regulat,rutină,timp,dată,ori,săptămână,săptămânal,săptămâni,an,anual,ani,constantă,regulată,regulate,obiective,obiceiuri';

  @override
  String get goalFormGoalNameLabel => 'Numele obiectivului';

  @override
  String get goalFormGoalSectionTitle => 'Obiectivul dvs.';

  @override
  String goalFormHabitCadence(String habit, int count) {
    return '$habit ($count din ultimele 7 zile)';
  }

  @override
  String get goalFormHabitSignal => 'contează când bifați obiceiul';

  @override
  String get goalFormHealthBloodPressureDiastolic =>
      'Tensiune arterială diastolică';

  @override
  String get goalFormHealthBloodPressureSystolic =>
      'Tensiune arterială sistolică';

  @override
  String goalFormHealthCadence(
    String healthName,
    String direction,
    String target,
    String unitName,
  ) {
    return '$healthName: medie pe 7 zile $direction $target $unitName';
  }

  @override
  String get goalFormHealthData => 'Date de sănătate';

  @override
  String get goalFormHealthReadingsSignal =>
      'folosește valorile măsurate de dvs.';

  @override
  String goalFormHealthSource(String unitName) {
    return 'Date de sănătate · $unitName · medie pe 7 zile';
  }

  @override
  String goalFormHealthTarget(String unitName) {
    return 'Țintă ($unitName)';
  }

  @override
  String get goalFormHealthWeight => 'Greutate';

  @override
  String get goalFormIncreaseTarget => 'Creșteți ținta săptămânală';

  @override
  String get goalFormIntentionHelper =>
      'Spuneți-o în felul dvs. — așa va vorbi antrenorul despre el.';

  @override
  String get goalFormIntentionHint =>
      'Să merg la sală de două ori pe săptămână și să continui exercițiile de dimineață.';

  @override
  String get goalFormIntentionPrompt => 'Spre ce doriți să lucrați?';

  @override
  String goalFormLabelTimeCadence(
    String labelName,
    String direction,
    String target,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      target,
      {
        '1': 'oră',
        'other': 'ore',
      },
    );
    return '$labelName: $direction $target $_temp0 pe zi';
  }

  @override
  String get goalFormLabelTimeSource =>
      'Timp urmărit cu această etichetă · ore pe zi';

  @override
  String get goalFormLabelTimeTarget => 'Ore pe zi';

  @override
  String get goalFormMappingIntro =>
      'Alegeți ce contează și introduceți valorile potrivite obiectivului dvs.';

  @override
  String get goalFormMappingTitle => 'Iată ce pot urmări';

  @override
  String goalFormMeasurableCadence(String measurableName, String target) {
    return '$measurableName: $target pe săptămână continuă';
  }

  @override
  String goalFormMeasurableSource(String unitName) {
    return 'Măsurătoarea dvs. · $unitName';
  }

  @override
  String get goalFormMeasurementVerbs =>
      'măsura,măsoară,măsurat,măsurare,înregistra,înregistrează,înregistrat,înregistrare,nota,notează,notat,verifica,verifică,verificat,monitoriza,monitorizează,monitorizat,urmări,urmărește,urmărit,consemna,consemnează,consemnat,monitorizare,monitorizarea,monitorizări,măsurarea,măsurători,înregistrarea,verificarea,urmărirea,consemnarea,notarea,măsurată,măsor,notez,verific,urmăresc,monitorizez,înregistrată';

  @override
  String get goalFormNoHabits => 'Nu există încă obiceiuri active disponibile.';

  @override
  String get goalFormOpenHabits => 'Creați mai întâi un obicei';

  @override
  String get goalFormPersonaLabel => 'Numele antrenorului';

  @override
  String get goalFormPreservedCriteriaSummary =>
      'Ceea ce este urmărit și programul vor fi păstrate întocmai.';

  @override
  String goalFormProgress(int step, int total) {
    return 'Pasul $step din $total';
  }

  @override
  String get goalFormRefusalBody =>
      'Adăugați ceva de urmărit: un obicei, o măsurătoare sau timpul dedicat reflecțiilor.';

  @override
  String get goalFormRefusalTitle => 'Cum doriți să urmăriți progresul?';

  @override
  String goalFormRestatement(String signals) {
    return 'Voi urmări $signals.';
  }

  @override
  String get goalFormRollingNote =>
      'Obiectivele săptămânale includ ziua de azi și cele 6 zile anterioare.';

  @override
  String get goalFormRollingNoteOthers =>
      'Celelalte obiective săptămânale includ ziua de azi și cele 6 zile anterioare.';

  @override
  String get goalFormSaveChanges => 'Salvați versiunea nouă';

  @override
  String get goalFormStatementInWordsLabel => 'În cuvintele dvs.';

  @override
  String get goalFormStatementLabel => 'Obiectivul, în cuvintele dumneavoastră';

  @override
  String goalFormStepsCadence(String target) {
    return 'în medie $target pași pe zi în 7 zile';
  }

  @override
  String get goalFormStepsDailyTarget => 'Țintă zilnică';

  @override
  String get goalFormStepsSignal => 'numărarea automată a pașilor';

  @override
  String get goalFormSuggestedSignals => 'Sugerate';

  @override
  String get goalFormSystolicTarget => 'Sistolică (mmHg)';

  @override
  String get goalFormUnsupportedCriteria =>
      'Acest obiectiv folosește o asociere pe care editorul nu o poate modifica în siguranță. Puteți totuși redenumi obiectivul, intenția și antrenorul.';

  @override
  String get goalFormValidationIdentity =>
      'Dați un nume obiectivului și agentului său.';

  @override
  String get goalFormValidationIntention =>
      'Descrieți mai întâi spre ce doriți să lucrați.';

  @override
  String get goalFormValidationMapping =>
      'Alegeți cel puțin un lucru pe care antrenorul îl poate vedea cu adevărat.';

  @override
  String get goalFormValidationPersona => 'Dați un nume antrenorului.';

  @override
  String get goalFormValidationTarget => 'Setați o țintă pentru a continua.';

  @override
  String get goalFormValidationTitle => 'Dați un nume obiectivului dvs.';

  @override
  String goalFormWeeklyTarget(int count) {
    return '$count×/săptămână';
  }

  @override
  String get goalFormYourMeasurables => 'Elementele dvs. măsurabile';

  @override
  String get goalHabitAdd => 'Adăugați un obicei';

  @override
  String get goalHabitCheckOffAction => 'Marcați ca făcut';

  @override
  String goalHabitCheckOffSuggestion(String dimension) {
    return '$dimension înregistrat astăzi — bifați acest obicei?';
  }

  @override
  String get goalHabitChecksOff => 'Bifat de';

  @override
  String get goalHabitDays => 'Zile deja făcute';

  @override
  String goalHabitDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile deja făcute',
      few: '$count zile deja făcute',
      one: '1 zi deja făcută',
    );
    return '$_temp0';
  }

  @override
  String get goalHabitDaysEarlier => 'Afișați zilele anterioare';

  @override
  String get goalHabitDaysHelp =>
      'Atingeți o zi pentru a o adăuga sau a o scoate. Zilele deja înregistrate rămân neschimbate.';

  @override
  String goalHabitDaysSaid(String words) {
    return 'Dedus din „$words”. Vă rugăm să verificați.';
  }

  @override
  String goalHabitDoneProposalSummary(String title, String day) {
    return 'Marcați ca făcut: $title, $day';
  }

  @override
  String get goalHabitEveryDay => 'În fiecare zi';

  @override
  String get goalHabitExisting => 'Există deja în obiceiurile dumneavoastră';

  @override
  String get goalHabitMakeNew => 'Creați un obicei nou';

  @override
  String goalHabitMatchDone(int count) {
    return 'Făcut în $count din ultimele 28 de zile';
  }

  @override
  String goalHabitMayBe(String name) {
    return 'Poate îl aveți deja: $name';
  }

  @override
  String get goalHabitMayExist => 'Poate îl aveți deja';

  @override
  String get goalHabitName => 'Ce faceți';

  @override
  String get goalHabitPickSignals => 'Alegeți măsurătorile';

  @override
  String get goalHabitReview => 'Verificați și modificați';

  @override
  String get goalHabitTitle => 'Obicei';

  @override
  String get goalHealthTrendDown => 'În scădere';

  @override
  String get goalHealthTrendFlat => 'Se menține';

  @override
  String get goalHealthTrendUp => 'În creștere';

  @override
  String goalHomeCatchUp(String name) {
    return 'De recuperat astăzi: $name';
  }

  @override
  String goalHomeCountDays(int done, int target, int days) {
    return '$done din $target în $days zile';
  }

  @override
  String goalHomeCountMonth(int done, int target) {
    return '$done din $target luna aceasta';
  }

  @override
  String goalHomeCountWeek(int done, int target) {
    return '$done din $target săptămâna aceasta';
  }

  @override
  String get goalHomeGroupAnyDay => 'În orice zi din această săptămână';

  @override
  String get goalHomeGroupNotToday => 'Nu astăzi';

  @override
  String goalHomeMarkedDone(String name) {
    return 'Marcat ca făcut: $name';
  }

  @override
  String goalHomeNextStepOn(String day, String title) {
    return '$day: $title';
  }

  @override
  String goalHomeNextStepSince(String day, String title) {
    return 'Din $day, pasul următor: $title';
  }

  @override
  String goalHomeNextStepToday(String title) {
    return 'Astăzi, pasul următor: $title';
  }

  @override
  String goalHomeTodayItem(String name) {
    return 'Astăzi: $name';
  }

  @override
  String goalHomeToLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Astăzi: $count de obiceiuri de înregistrat',
      few: 'Astăzi: $count obiceiuri de înregistrat',
      one: 'Astăzi: 1 obicei de înregistrat',
    );
    return '$_temp0';
  }

  @override
  String goalHomeToLogAnyDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de obiceiuri de înregistrat',
      few: '$count obiceiuri de înregistrat',
      one: '1 obicei de înregistrat',
    );
    return '$_temp0';
  }

  @override
  String get goalLogTodayLinkedHint => 'Se actualizează din sursa asociată';

  @override
  String get goalLogTodayTitle => 'Înregistrați astăzi';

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
        'missing': '$date: nicio valoare; țintă $target',
        'met': '$date: $value; țintă $target; atinsă',
        'other': '$date: $value; țintă $target; neatinsă',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalMetricLegendOffTarget => 'În afara țintei';

  @override
  String get goalMetricLegendOnTarget => 'În țintă';

  @override
  String get goalNextStepAdd => 'Adăugați pasul următor';

  @override
  String get goalNextStepAddFailed => 'Pasul următor nu a putut fi adăugat.';

  @override
  String get goalNextStepAllDone =>
      'Toți pașii de până acum sunt finalizați. Ce urmează?';

  @override
  String goalNextStepDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count finalizate',
      few: '$count finalizate',
      one: '1 finalizat',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepDue(String date) {
    return 'Până pe $date';
  }

  @override
  String goalNextStepMoreOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'încă $count de făcut',
      few: 'încă $count de făcut',
      one: 'încă 1 de făcut',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepProposalSummary(String title) {
    return 'Pasul următor: $title';
  }

  @override
  String get goalNextStepTitle => 'Pasul următor';

  @override
  String get goalNextStepUntitled => 'Sarcină fără titlu';

  @override
  String get goalNudgeStatusDismissed => 'Respins';

  @override
  String get goalNudgeStatusExpired => 'Expirat';

  @override
  String get goalNudgeStatusRetired => 'Retras';

  @override
  String get goalNudgeStatusSuperseded => 'Înlocuit';

  @override
  String get goalOffTrackNotificationBody =>
      'Un moment bun pentru a reveni pe drumul cel bun.';

  @override
  String goalOffTrackNotificationTitle(String goal) {
    return '$goal: sunteți în urmă';
  }

  @override
  String get goalPageLoadFailed => 'Pagina acestui obiectiv nu s-a încărcat.';

  @override
  String goalPanelAddTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Adăugați la azi',
        'yesterday': 'Adăugați la ieri',
        'other': 'Adăugați la $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelAlreadyCounted => 'Contează deja';

  @override
  String goalPanelAnotherFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Încă o înregistrare pentru azi',
        'yesterday': 'Încă o înregistrare pentru ieri',
        'other': 'Încă o înregistrare pentru $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelConfirmFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Confirmați pentru azi',
        'yesterday': 'Confirmați pentru ieri',
        'other': 'Confirmați pentru $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCounted => 'Contează';

  @override
  String goalPanelCountedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Contează pentru azi',
        'yesterday': 'Contează pentru ieri',
        'other': 'Contează pentru $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCountedWithout => 'Marcat ca făcut fără raportare.';

  @override
  String goalPanelDiscardBody(String length) {
    return '$length înregistrate. Nu pot fi recuperate.';
  }

  @override
  String get goalPanelDontCount => 'Nu contorizați';

  @override
  String get goalPanelFullRecording => 'Înregistrarea completă';

  @override
  String get goalPanelHereNow => 'Înregistrarea este aici acum';

  @override
  String get goalPanelKeep => 'Păstrați';

  @override
  String goalPanelLastDays(int done, int days) {
    return '$done din ultimele $days zile';
  }

  @override
  String get goalPanelListen => 'Ascultați';

  @override
  String get goalPanelMoveAfterStop => 'O puteți muta după oprire.';

  @override
  String get goalPanelMoveCounted =>
      'Nu se înlocuiește nimic. Contează pentru ziua aleasă.';

  @override
  String goalPanelMoveTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Mutați la azi',
        'yesterday': 'Mutați la ieri',
        'other': 'Mutați la $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelMoveWaiting =>
      'Nu se înlocuiește nimic. Confirmați după aceea.';

  @override
  String get goalPanelNothingYet => 'Nimic încă';

  @override
  String get goalPanelOpenNote => 'Deschideți nota';

  @override
  String get goalPanelOwnWords => 'În cuvintele dumneavoastră';

  @override
  String goalPanelPausedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'În pauză pentru azi',
        'yesterday': 'În pauză pentru ieri',
        'other': 'În pauză pentru $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Înregistrați pentru azi',
        'yesterday': 'Înregistrați pentru ieri',
        'other': 'Înregistrați pentru $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Se înregistrează pentru azi',
        'yesterday': 'Se înregistrează pentru ieri',
        'other': 'Se înregistrează pentru $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingWaiting(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Verificați înregistrarea pentru azi',
        'yesterday': 'Verificați înregistrarea pentru ieri',
        'other': 'Verificați înregistrarea pentru $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelSavedAdd => 'Salvată, dar încă neadăugată.';

  @override
  String get goalPanelSavedConfirm => 'Salvată. Confirmați ca să conteze.';

  @override
  String goalPanelSavedConfirmFirst(int count) {
    return 'Salvată. 1 din $count de confirmat.';
  }

  @override
  String get goalPanelSummary => 'Rezumat';

  @override
  String get goalPanelSummaryComing =>
      'În cuvintele dumneavoastră. Urmează un rezumat.';

  @override
  String goalPatternBusiestHour(String hour) {
    return 'Cele mai multe sesiuni încep în jurul $hour:00. Deschideți Perspective pentru o analiză mai profundă.';
  }

  @override
  String get goalPatternTitle => 'Model de sincronizare';

  @override
  String get goalPendingProposalBadge => 'Propunere în așteptarea evaluării';

  @override
  String get goalPickerSearchHint => 'Căutați obiective';

  @override
  String get goalProgressAgesOut => 'iese în această seară';

  @override
  String goalProgressCompactSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile reușite în intervalul de șapte zile',
      few: '$count zile reușite în intervalul de șapte zile',
      one: '1 zi reușită în intervalul de șapte zile',
      zero: 'Nicio zi reușită în intervalul de șapte zile',
    );
    return '$_temp0';
  }

  @override
  String get goalProgressDone => 'făcut · țintă atinsă';

  @override
  String get goalProgressHabitDayNoEntry => 'Nicio înregistrare';

  @override
  String goalProgressHabitDaySemantics(String date, String outcome) {
    return '$date: $outcome';
  }

  @override
  String goalProgressHabitTarget(int count) {
    return '$count× în 7 zile';
  }

  @override
  String goalProgressHabitTargetWindow(int count, String window) {
    return '$count× · $window';
  }

  @override
  String get goalProgressPartial => 'făcut · țintă încă neatinsă';

  @override
  String get goalProgressStripLoading => 'Evidența zilnică se încarcă încă';

  @override
  String get goalProgressToday => 'astăzi';

  @override
  String get goalPromiseAdd => 'Adăugați o promisiune';

  @override
  String get goalPromiseEdit => 'Modificați promisiunea';

  @override
  String get goalPromiseKeep => 'Am respectat-o astăzi';

  @override
  String goalPromiseKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Respectată de $count de ori săptămâna aceasta',
      few: 'Respectată de $count ori săptămâna aceasta',
      one: 'Respectată o dată săptămâna aceasta',
    );
    return '$_temp0';
  }

  @override
  String get goalPromiseKeptToday => 'Respectată astăzi';

  @override
  String get goalPromiseThenHint => 'Îmi pun pantofii și merg zece minute';

  @override
  String get goalPromiseThenLabel => 'Ce fac atunci';

  @override
  String get goalPromiseTitle => 'Promisiunea dumneavoastră';

  @override
  String get goalPromiseWhenHint => 'Când vreau să sar peste o alergare';

  @override
  String get goalPromiseWhenLabel => 'Când devine greu';

  @override
  String get goalQuestionBannerCta => 'Răspundeți în chat';

  @override
  String get goalQuestionBannerHeadline => 'Antrenorul dvs. are o întrebare';

  @override
  String get goalQuestionDismiss => 'Închideți întrebarea';

  @override
  String get goalReadingAboveTarget => 'Peste țintă';

  @override
  String goalReadingAboveTargetNamed(String name) {
    return '$name: peste țintă';
  }

  @override
  String goalReadingAverage(String average, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile',
      few: '$count zile',
      one: '1 zi',
    );
    return '$average în medie, din $_temp0 cu măsurători. Ținta: $target.';
  }

  @override
  String get goalReadingBelowTarget => 'Sub țintă';

  @override
  String goalReadingBelowTargetNamed(String name) {
    return '$name: sub țintă';
  }

  @override
  String goalReadingFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile',
      few: '$count zile',
      one: '1 zi',
    );
    return '$_temp0 cu măsurători până acum. Măsurători în încă vreo câteva zile dau o medie corectă.';
  }

  @override
  String goalReadingFewNamed(String name) {
    return '$name: prea puține măsurători';
  }

  @override
  String goalReadingNone(String date) {
    return 'Nicio măsurătoare în ultima vreme. Ultima este din $date.';
  }

  @override
  String get goalReadingOnTarget => 'La țintă';

  @override
  String get goalRecordOfferConflict =>
      'Ați înregistrat deja acest element măsurabil într-una dintre aceste zile. Întrebați ce ar trebui păstrat înainte de a înregistra ceva.';

  @override
  String get goalRecordOfferDeselectRow => 'Deselectați rândul';

  @override
  String get goalRecordOfferDismiss => 'Respingeți';

  @override
  String get goalRecordOfferEstimatedSplit =>
      'Diviziunea estimată — editați dacă este necesar';

  @override
  String get goalRecordOfferIntro =>
      'Am găsit o cantitate în ceea ce ați spus. Verificați valorile înainte de a înregistra ceva.';

  @override
  String get goalRecordOfferInvalidValue =>
      'Introduceți o valoare mai mare decât zero.';

  @override
  String get goalRecordOfferNothingSelected =>
      'Alegeți cel puțin un rând de înregistrat.';

  @override
  String goalRecordOfferOverline(String agentName, String measurableName) {
    return '$agentName propune · înregistrare în $measurableName';
  }

  @override
  String goalRecordOfferProvenance(String agentName) {
    return 'Spus de dvs., înregistrat de $agentName';
  }

  @override
  String goalRecordOfferReceipt(int entryCount, String agentName) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount înregistrări',
      one: '1 înregistrare',
    );
    return 'Înregistrat · $_temp0 · spus de dvs., înregistrat de $agentName';
  }

  @override
  String goalRecordOfferRecordMany(int entryCount) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount înregistrări',
      one: '1 înregistrare',
    );
    return 'Înregistrați $_temp0';
  }

  @override
  String get goalRecordOfferRecordOne => 'Înregistrare intrare';

  @override
  String get goalRecordOfferSelectRow => 'Selectați rândul';

  @override
  String goalReliabilityWeeks(int achieved) {
    return '$achieved / 6 săptămâni';
  }

  @override
  String goalReportReflectionAnswers(String dates) {
    return 'Despre raportările dumneavoastră din $dates';
  }

  @override
  String get goalReportSectionChange => 'Ultima schimbare';

  @override
  String get goalReportSectionCoverage => 'Acoperirea datelor';

  @override
  String get goalReportSectionNext => 'Pașii următori';

  @override
  String get goalReportSectionReflection => 'Din raportările dumneavoastră';

  @override
  String get goalReportSectionStanding => 'Cum stați';

  @override
  String get goalReportSectionWindow => 'Fereastra mai largă';

  @override
  String goalSentTo(String provider) {
    return 'Se trimite la $provider';
  }

  @override
  String get goalSetupAlsoRemember => 'Voi ține minte și';

  @override
  String goalSetupAtLeast(String measure, String target) {
    return '$measure: cel puțin $target';
  }

  @override
  String goalSetupAtMost(String measure, String target) {
    return '$measure: cel mult $target';
  }

  @override
  String get goalSetupByHand => 'Completez eu';

  @override
  String goalSetupCaption(int number) {
    return 'Obiectiv nou. Întrebarea $number';
  }

  @override
  String get goalSetupCaptionProposal => 'Obiectiv nou. Ultimul pas';

  @override
  String get goalSetupCaptionThinking => 'Obiectiv nou. Aproape gata';

  @override
  String get goalSetupChangeAnswer => 'Modificați răspunsul anterior';

  @override
  String goalSetupChangePart(String label, String text) {
    return 'Modificați $label: $text';
  }

  @override
  String get goalSetupFailed =>
      'Nu am reușit acum. Răspunsurile dumneavoastră sunt încă aici.';

  @override
  String get goalSetupFinish => 'Asta este tot';

  @override
  String get goalSetupHabits => 'Ce veți face';

  @override
  String get goalSetupHeardRight =>
      'Am auzit bine? Dacă nu, schimbați cuvintele și trimiteți.';

  @override
  String get goalSetupLessOften => 'Mai rar';

  @override
  String get goalSetupMakeHabit => 'Transformați în obicei';

  @override
  String get goalSetupMeasurablesHelp =>
      'Se trimit doar cele alese, cu nume și unitate. Valorile înregistrate rămân aici.';

  @override
  String get goalSetupMedicineCaution =>
      'Este vorba despre modificarea medicației dumneavoastră, așa că nu am inclus-o în plan. Vă rog să întrebați medicul sau farmacistul înainte de a schimba ceva.';

  @override
  String get goalSetupMoreOften => 'Mai des';

  @override
  String get goalSetupMySuggestion => 'Sugestia mea';

  @override
  String get goalSetupNextThinking => 'Mă gândesc la următoarea întrebare.';

  @override
  String get goalSetupNoModel =>
      'Am nevoie de un model pentru a vă pregăti obiectivul. Alegeți unul în Setări sau completați dumneavoastră.';

  @override
  String goalSetupNoTarget(String measure) {
    return '$measure: încă fără țintă';
  }

  @override
  String get goalSetupPartGoal => 'Obiectiv';

  @override
  String get goalSetupPartsHint => 'Atingeți o parte pentru a o schimba.';

  @override
  String get goalSetupPartWatch => 'Ce urmărim';

  @override
  String goalSetupProposalLine(String title) {
    return 'Acesta este obiectivul dumneavoastră: $title. Începem?';
  }

  @override
  String get goalSetupQuestionWant => 'Ce vă doriți anul acesta?';

  @override
  String get goalSetupQuestionWantHelp =>
      'Spuneți sau scrieți așa cum i-ați spune unui prieten.';

  @override
  String goalSetupSaved(String answer) {
    return 'Notat: $answer';
  }

  @override
  String get goalSetupSaveFailed => 'Nu a funcționat. Nu s-a pierdut nimic.';

  @override
  String get goalSetupShowMeasurables => 'Arătați antrenorului măsurătorile';

  @override
  String get goalSetupSkip => 'Săriți peste întrebare';

  @override
  String get goalSetupSound => 'Sunet';

  @override
  String get goalSetupStart => 'Da, începem';

  @override
  String get goalSetupTargetKilograms => 'Țintă în kilograme';

  @override
  String get goalSetupTargetLower => 'Valoarea inferioară';

  @override
  String get goalSetupTargetUpper => 'Valoarea superioară';

  @override
  String get goalSetupThinking => 'Vă pregătesc obiectivul.';

  @override
  String goalSetupTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De $count de ori pe săptămână',
      few: 'De $count ori pe săptămână',
      one: 'O dată pe săptămână',
    );
    return '$_temp0';
  }

  @override
  String get goalSetupTitle => 'Obiectiv nou';

  @override
  String get goalSetupTryAgain => 'Încercați din nou';

  @override
  String goalSetupUpperOverLower(String upper, String lower) {
    return '$upper cu $lower';
  }

  @override
  String get goalSetupWatchBloodPressure => 'Tensiunea arterială';

  @override
  String get goalSetupWriteHere => 'Scrieți aici';

  @override
  String get goalsLoadFailed => 'Obiectivele dumneavoastră nu s-au încărcat.';

  @override
  String get goalStaysOnDevices => 'Rămâne pe dispozitivele dumneavoastră';

  @override
  String goalTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get goalTodayBriefingTitle => 'Astăzi';

  @override
  String get goalTodayRecorded => 'Înregistrat astăzi';

  @override
  String get goalTodaySessionAnswerDone => 'Gata';

  @override
  String get goalTodaySessionAnswerSkipped => 'Sărit azi';

  @override
  String get goalTodaySessionBackDay => 'Înapoi la ziua dumneavoastră';

  @override
  String get goalTodaySessionBackGoals => 'Înapoi la obiectivele dumneavoastră';

  @override
  String goalTodaySessionCaption(int number, int total) {
    return 'Azi. Obiectivul $number din $total';
  }

  @override
  String get goalTodaySessionCaptionEnd => 'Azi. Gata';

  @override
  String get goalTodaySessionEnd => 'Aceasta este ziua de azi.';

  @override
  String goalTodaySessionEndTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sarcini așteaptă în ziua dumneavoastră.',
      few: '$count sarcini așteaptă în ziua dumneavoastră.',
      one: 'O sarcină așteaptă în ziua dumneavoastră.',
    );
    return '$_temp0';
  }

  @override
  String get goalTodaySessionLater => 'Mai târziu azi';

  @override
  String get goalTodaySessionOpen => 'Parcurgeți obiectivele';

  @override
  String get goalTodaySessionQuestion =>
      'Este gata sau îl faceți mai târziu azi?';

  @override
  String get goalTodaySessionSavedTitle => 'Salvat';

  @override
  String get goalTodaySessionSkipToday => 'Săriți peste ziua de azi';

  @override
  String get goalTryAgain => 'Încercați din nou';

  @override
  String get goalUnitHours => 'h';

  @override
  String get goalUnitMinutes => 'min';

  @override
  String get goalUnsupportedCriterionBody =>
      'Acest obiectiv măsoară ceva ce această versiune Lotti nu poate încă citi, așa că progresul său nu se actualizează aici și nu îl puteți edita pe acest dispozitiv. Celelalte dispozitive ale dumneavoastră îl mențin la zi.';

  @override
  String get goalUnsupportedCriterionTitle =>
      'Actualizați aplicația pentru a vedea acest obiectiv complet';

  @override
  String goalWatchingMetric(String windowLabel) {
    return 'Actualizări din sursa conectată · $windowLabel';
  }

  @override
  String get goalWindowCalendarMonth => 'lună calendaristică';

  @override
  String get goalWindowCalendarWeek => 'săptămână calendaristică';

  @override
  String goalWindowRollingDays(int count) {
    return 'ultimele $count zile';
  }

  @override
  String get goalWindowSingleDay => 'o singură zi';

  @override
  String get goMenuTitle => 'Navigare';

  @override
  String get habitActiveFromLabel => 'Data de început';

  @override
  String get habitActiveSwitchDescription => 'Afișat pe pagina Obiceiuri';

  @override
  String get habitArchivedLabel => 'Arhivat';

  @override
  String habitAutoCompletedBody(String signal) {
    return 'Bifat automat pe baza $signal.';
  }

  @override
  String habitAutoCompletedCaption(String signal, String time) {
    return 'Bifat pe baza $signal la $time';
  }

  @override
  String habitAutoCompletedGroupTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de obiceiuri bifate automat',
      few: '$count obiceiuri bifate automat',
      one: '1 obicei bifat automat',
    );
    return '$_temp0';
  }

  @override
  String habitAutoCompletedLateBody(String signal, String day) {
    return '$signal a fost importat târziu; contează pentru $day.';
  }

  @override
  String habitAutoCompletedTitle(String habit) {
    return '✓ $habit gata';
  }

  @override
  String get habitAutoPillLabel => 'auto';

  @override
  String get habitCategoryHint => 'Selectați o categorie';

  @override
  String get habitCategoryLabel => 'Categorie';

  @override
  String get habitCloseCompletionLabel => 'Închideți înregistrarea obiceiului';

  @override
  String habitCompleteSemanticLabel(String habit) {
    return 'Înregistrați $habit';
  }

  @override
  String get habitCompletionStatusCompleted => 'Finalizat';

  @override
  String get habitCompletionStatusFailed => 'Eșuat';

  @override
  String get habitCompletionStatusOpen => 'Deschis';

  @override
  String get habitCompletionStatusSkipped => 'Omis';

  @override
  String get habitDeleteConfirm => 'Da, ștergeți acest obicei';

  @override
  String get habitDeleteQuestion => 'Doriți să ștergeți acest obicei?';

  @override
  String get habitEditorAddSignal => 'Adăugați un semnal';

  @override
  String get habitEditorBack => 'Înapoi';

  @override
  String get habitEditorCompositeAll => 'Toate semnalele';

  @override
  String get habitEditorCompositeAny => 'Orice semnal';

  @override
  String habitEditorCompositeAtLeast(int count, int total) {
    return 'Cel puțin $count din $total';
  }

  @override
  String get habitEditorCompositeChange => 'Modificați';

  @override
  String get habitEditorCompositeTitle =>
      'Când obiceiul contează ca îndeplinit';

  @override
  String get habitEditorContinue => 'Continuați';

  @override
  String get habitEditorCreateAction => 'Creați obiceiul';

  @override
  String get habitEditorCreatedToast => 'Obicei creat';

  @override
  String get habitEditorCreateTitle => 'Obicei nou';

  @override
  String get habitEditorEditTitle => 'Editați obiceiul';

  @override
  String get habitEditorExampleBloodPressure => 'măsurarea tensiunii';

  @override
  String get habitEditorExampleMedication => 'luarea medicamentelor';

  @override
  String get habitEditorExamplesHint =>
      'Atingeți un exemplu pentru a porni de la el — se preselectează și semnalul potrivit.';

  @override
  String get habitEditorExampleSteps => '6.000 de pași';

  @override
  String get habitEditorExampleStrength => 'antrenament funcțional de forță';

  @override
  String get habitEditorManualRowCaption =>
      'îl înregistrați din pagina Obiceiuri';

  @override
  String get habitEditorManualRowTitle => 'Îl bifez eu';

  @override
  String get habitEditorNameHeading => 'Ce doriți să continuați să faceți?';

  @override
  String get habitEditorNameSubtitle =>
      'Numiți-l cum doriți — așa va apărea pe pagina Obiceiuri.';

  @override
  String get habitEditorNotifyCaption =>
      'O notificare pe zi când semnalele îl completează';

  @override
  String get habitEditorNotifyTitle => 'Notificare la completarea automată';

  @override
  String get habitEditorPickerEmpty => 'Niciun rezultat';

  @override
  String get habitEditorPickerHealth => 'Date de sănătate';

  @override
  String get habitEditorPickerMeasurables => 'Măsurători';

  @override
  String get habitEditorPickerSearchHint =>
      'Căutați măsurători, date de sănătate, antrenamente';

  @override
  String get habitEditorPickerTitle => 'Adăugați un semnal';

  @override
  String get habitEditorPickerWorkouts => 'Antrenamente';

  @override
  String get habitEditorRuleAnyEntry => 'Orice înregistrare';

  @override
  String get habitEditorRuleAnyReading => 'Orice măsurătoare';

  @override
  String get habitEditorRuleAnyWorkout => 'Orice antrenament';

  @override
  String get habitEditorRuleAtLeast => 'cel puțin';

  @override
  String get habitEditorRuleAtMost => 'cel mult';

  @override
  String get habitEditorRuleDailyAtLeast => 'Zilnic ≥';

  @override
  String get habitEditorRuleDailyAtMost => 'Zilnic ≤';

  @override
  String get habitEditorRuleDistance => 'Distanță';

  @override
  String get habitEditorRuleDuration => 'Durată';

  @override
  String get habitEditorRuleEnergy => 'Energie';

  @override
  String get habitEditorRuleTotalAtLeast => 'Cel puțin';

  @override
  String get habitEditorRuleTotalAtMost => 'Cel mult';

  @override
  String get habitEditorSectionSettings => 'Setări';

  @override
  String get habitEditorSignalsHeading => 'Cum știm că este îndeplinit?';

  @override
  String get habitEditorSignalsSubtitle =>
      'Datele înregistrate pot bifa acest obicei pentru dvs.';

  @override
  String habitEditorStepProgress(int step, int total) {
    return 'Pasul $step din $total';
  }

  @override
  String get habitEditorThresholdRequired =>
      'Introduceți o valoare pentru această regulă';

  @override
  String get habitEditorValueBasisEither => 'Oricare dintre ele';

  @override
  String get habitEditorValueBasisLabel => 'Comparați pragul cu';

  @override
  String get habitEditorValueBasisSevenDayAverage => 'Media pe 7 zile';

  @override
  String get habitEditorValueBasisToday => 'Astăzi';

  @override
  String get habitHealthBloodPressureDiastolic => 'Tensiune diastolică';

  @override
  String get habitHealthBloodPressureSystolic => 'Tensiune sistolică';

  @override
  String get habitHealthBodyFat => 'Grăsime corporală';

  @override
  String get habitHealthBodyMassIndex => 'Indice de masă corporală';

  @override
  String get habitHealthDistance => 'Distanță';

  @override
  String get habitHealthFlightsClimbed => 'Etaje urcate';

  @override
  String get habitHealthHeartRateVariability => 'Variabilitatea pulsului';

  @override
  String get habitHealthRestingHeartRate => 'Puls în repaus';

  @override
  String get habitHealthSleepAsleep => 'Somn';

  @override
  String get habitHealthSleepAwake => 'Treaz în pat';

  @override
  String get habitHealthSleepDeep => 'Somn profund';

  @override
  String get habitHealthSleepInBed => 'Timp în pat';

  @override
  String get habitHealthSleepLight => 'Somn ușor';

  @override
  String get habitHealthSleepRem => 'Somn REM';

  @override
  String get habitHealthSteps => 'Pași';

  @override
  String get habitHealthWalkingHeartRate => 'Puls la mers';

  @override
  String get habitHealthWeight => 'Greutate';

  @override
  String habitHeatmapDaySemantic(String date, int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total realizate',
      few: '$total realizate',
      one: '1 realizat',
    );
    return '$date, $done din $_temp0';
  }

  @override
  String get habitLogOtherDayHint =>
      'Țineți apăsat pentru a înregistra altă zi';

  @override
  String get habitMedicineDescription =>
      'Se înregistrează ca luat sau omis, fără serie. Notificările nu îl numesc niciodată.';

  @override
  String get habitMedicineLabel => 'Este un medicament';

  @override
  String habitMedicineLateBody(String day) {
    return 'Contează pentru $day. Deschideți Lotti pentru a vedea despre ce este vorba.';
  }

  @override
  String get habitMedicineOpenToday => 'Neînregistrat astăzi';

  @override
  String get habitMedicineReminderBody =>
      'Deschideți Lotti pentru a vedea despre ce este vorba.';

  @override
  String get habitMedicineReminderTitle => 'Un memento de la dumneavoastră';

  @override
  String get habitMedicineSkipped => 'Omis';

  @override
  String get habitMedicineSkippedToday => 'Omis astăzi';

  @override
  String get habitMedicineSource => 'Medicament';

  @override
  String get habitMedicineTaken => 'Luat';

  @override
  String get habitMedicineTakenToday => 'Luat astăzi';

  @override
  String get habitNotRecordedLabel => 'Neînregistrat';

  @override
  String get habitPriorityLabel => 'Prioritate';

  @override
  String habitReflectInGoal(String goal) {
    return 'Reflectați asupra acestei zile în $goal';
  }

  @override
  String get habitsAboveGoal => 'Conform planului';

  @override
  String habitsActiveHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de obiceiuri active',
      few: '$count obiceiuri active',
      one: '1 obicei activ',
    );
    return '$_temp0';
  }

  @override
  String get habitsAllDoneToday => 'Tot finalizat azi';

  @override
  String get habitsChartUseDynamicBaseline => 'Folosiți linia de bază dinamică';

  @override
  String get habitsChartUseZeroBaseline => 'Folosiți linia de bază zero';

  @override
  String get habitsCompletedHeader => 'Finalizate';

  @override
  String get habitsCompletionRateTitle => 'Rata de finalizare';

  @override
  String get habitsConsistencyTitle => 'Consecvență';

  @override
  String habitsDayFailedPercent(int percent) {
    return '$percent% înregistrate ca ratate';
  }

  @override
  String habitsDaySkippedPercent(int percent) {
    return '$percent% omise';
  }

  @override
  String habitsDaySuccessfulPercent(int percent) {
    return '$percent% reușite';
  }

  @override
  String get habitsDoneTodayLabel => 'Obiceiuri finalizate azi';

  @override
  String get habitSectionOptionsTitle => 'Opțiuni';

  @override
  String get habitsFilterAll => 'Toate';

  @override
  String get habitsFilterCompleted => 'Finalizate';

  @override
  String get habitsFilterOpenNow => 'Scadente';

  @override
  String get habitsFilterPendingLater => 'Mai târziu';

  @override
  String get habitsGoalLineLabel => 'Obiectiv';

  @override
  String get habitsHeatmapEmpty =>
      'Adăugați un obicei pentru a începe să vă urmăriți consecvența';

  @override
  String get habitsHeatmapLess => 'Mai puțin';

  @override
  String get habitsHeatmapMore => 'Mai mult';

  @override
  String get habitSheetAutoCompletedBanner =>
      'Completat automat — datele sunt înregistrate. Adăugați un comentariu sau salvați direct.';

  @override
  String get habitShowAlertAtLabel => 'Afișați alerta la';

  @override
  String get habitShowFromLabel => 'Afișați de la';

  @override
  String get habitSignalAnyEntry => 'orice înregistrare';

  @override
  String get habitSignalAnyReading => 'orice măsurătoare';

  @override
  String get habitSignalAnyWorkout => 'orice antrenament';

  @override
  String get habitSignalHabitDone => 'obicei îndeplinit';

  @override
  String get habitSignalRecordOther => 'Altă valoare';

  @override
  String habitSignalSevenDayAverage(String value) {
    return 'Media pe 7 zile: $value';
  }

  @override
  String habitSignalStatusDone(String target) {
    return '$target · gata';
  }

  @override
  String habitSignalStatusNotYet(String target) {
    return '$target · încă nu';
  }

  @override
  String habitSignalStatusSoFar(String target, String value) {
    return '$target · $value până acum';
  }

  @override
  String habitSignalToday(String value) {
    return 'azi: $value';
  }

  @override
  String get habitSignalTodayLogged => 'azi: înregistrat';

  @override
  String get habitSignalTodayNone => 'azi: —';

  @override
  String habitsLaggardHint(String habit, int kept, int active) {
    return '$habit — $kept din $active realizate';
  }

  @override
  String get habitsOpenHeader => 'Scadente acum';

  @override
  String get habitsPendingLaterHeader => 'Mai târziu astăzi';

  @override
  String habitsPointsToGoal(int points) {
    return '$points pct. până la obiectiv';
  }

  @override
  String get habitsRecordButton => 'Înregistrați';

  @override
  String get habitsRollingAverageLabel => 'Ø pe 7 zile';

  @override
  String get habitsStartStreakToday => 'Începeți o serie astăzi';

  @override
  String habitsStreakLongCount(int count) {
    return '$count cu serie de 7 zile';
  }

  @override
  String habitsStreakShortCount(int count) {
    return '$count cu serie de 3 zile';
  }

  @override
  String get habitsTapForBreakdown => 'Atingeți o zi pentru detalii';

  @override
  String habitsToGoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rămase',
      few: '$count rămase',
      one: '1 rămasă',
    );
    return '$_temp0';
  }

  @override
  String habitStreakDaysSemantic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile la rând',
      few: '$count zile la rând',
      one: '1 zi la rând',
    );
    return '$_temp0';
  }

  @override
  String get habitsVsPreviousWeek => 'față de săptămâna trecută';

  @override
  String get habitUnitKilocalories => 'kcal';

  @override
  String get habitUnitKilometres => 'km';

  @override
  String get habitUnitMinutes => 'min';

  @override
  String get helpMenuCommandPalette => 'Paletă de comenzi…';

  @override
  String get helpMenuKeyboardShortcuts => 'Comenzi rapide de la tastatură…';

  @override
  String get helpMenuTitle => 'Ajutor';

  @override
  String get historyCustomRangeEndTitle => 'Data de sfârșit';

  @override
  String historyCustomRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get historyCustomRangeStartTitle => 'Data de început';

  @override
  String get historyDeleteConfirmAction => 'Eliminați';

  @override
  String get historyDeleteConfirmMessage =>
      'Această vizită va fi eliminată definitiv. Elementul în sine rămâne neschimbat.';

  @override
  String get historyDeleteConfirmTitle => 'Eliminați din istoric?';

  @override
  String get historyDeleteTooltip => 'Eliminați din istoric';

  @override
  String get historyEmptyHint =>
      'Sarcinile, înregistrările și proiectele pe care le deschideți apar aici.';

  @override
  String get historyEmptyTitle => 'Nimic aici încă';

  @override
  String get historyEntityGone => 'Nu mai este disponibil';

  @override
  String get historyLoadError => 'Istoricul nu a putut fi încărcat.';

  @override
  String get historyNoMatchesHint =>
      'Încercați altă căutare sau o perioadă mai lungă.';

  @override
  String get historyNoMatchesTitle => 'Niciun rezultat';

  @override
  String get historyRangeAllTime => 'Toate';

  @override
  String get historyRangeCustom => 'Personalizat';

  @override
  String get historyRangeLast30Days => '30 de zile';

  @override
  String get historyRangeLast7Days => '7 zile';

  @override
  String get historyRangeLast90Days => '90 de zile';

  @override
  String get historySearchHint => 'Căutați în istoric';

  @override
  String historyTimestampToday(String time) {
    return 'Astăzi, $time';
  }

  @override
  String historyTimestampYesterday(String time) {
    return 'Ieri, $time';
  }

  @override
  String get historyTitle => 'Istoric';

  @override
  String get historyUntitled => 'Fără titlu';

  @override
  String get homeWidgetHabits => 'Obiceiurile de azi';

  @override
  String homeWidgetMore(int count) {
    return '+$count în plus';
  }

  @override
  String get homeWidgetNoHabits => 'Niciun obicei azi';

  @override
  String get homeWidgetNote => 'Notiță';

  @override
  String get homeWidgetNothingDue => 'Nimic scadent';

  @override
  String get homeWidgetOff => 'Activați widgeturile în Lotti';

  @override
  String get homeWidgetOverdue => 'Întârziate';

  @override
  String get homeWidgetPhoto => 'Fotografie';

  @override
  String get homeWidgetStale => 'Deschideți Lotti pentru actualizare';

  @override
  String get homeWidgetTask => 'Sarcină';

  @override
  String get homeWidgetTasksDue => 'Sarcini scadente';

  @override
  String get homeWidgetToday => 'Azi';

  @override
  String get homeWidgetVoice => 'Voce';

  @override
  String get imageGenerationError => 'Generarea imaginii a eșuat';

  @override
  String get imageGenerationGenerating => 'Se generează imaginea...';

  @override
  String get imageGenerationProviderRejectedTitle =>
      'Furnizorul de imagini a respins această solicitare';

  @override
  String imageGenerationWithReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cu $count de imagini de referință',
      few: 'Cu $count imagini de referință',
      one: 'Cu 1 imagine de referință',
      zero: 'Fără imagini de referință',
    );
    return '$_temp0';
  }

  @override
  String get imagePromptGenerationCardTitle => 'Prompt Imagine AI';

  @override
  String get imagePromptGenerationCopiedSnackbar =>
      'Promptul de imagine a fost copiat în clipboard';

  @override
  String get imagePromptGenerationCopyButton => 'Copiați promptul';

  @override
  String get imagePromptGenerationCopyTooltip =>
      'Copiați promptul de imagine în clipboard';

  @override
  String get imagePromptGenerationExpandTooltip => 'Afișați promptul complet';

  @override
  String get imagePromptGenerationFullPromptLabel =>
      'Prompt complet pentru imagine:';

  @override
  String get images => 'Imagini';

  @override
  String get imageViewerDownloadFailed => 'Nu s-a putut salva imaginea';

  @override
  String get imageViewerDownloadingTooltip => 'Se salvează imaginea';

  @override
  String get imageViewerDownloadPermissionDenied =>
      'Acces la fotografii refuzat — activați-l în Setări';

  @override
  String imageViewerDownloadSaved(String fileName) {
    return '$fileName a fost salvat';
  }

  @override
  String get imageViewerDownloadSavedToGallery => 'Salvat în Fotografii';

  @override
  String get imageViewerDownloadTooltip => 'Descărcați imaginea';

  @override
  String get imageViewerNextTooltip => 'Imaginea următoare';

  @override
  String get imageViewerPreviousTooltip => 'Imaginea anterioară';

  @override
  String get inactiveLabel => 'Inactiv';

  @override
  String get inactiveSwitchDescription =>
      'Poate fi ales pentru intrări noi când este activ';

  @override
  String get inferenceProfileAudioPostProcessing => 'Postprocesare audio';

  @override
  String get inferenceProfileAudioPostProcessingUsesThinking =>
      'Fără model selectat, se folosește modelul implicit';

  @override
  String get inferenceProfileChat => 'Model de chat';

  @override
  String get inferenceProfileChatUsesThinking =>
      'Fără model de chat selectat, se folosește modelul implicit';

  @override
  String get inferenceProfileChooseModelTitle => 'Alegeți un model';

  @override
  String get inferenceProfileChooseTitle => 'Alegeți un profil de inferență';

  @override
  String get inferenceProfileCreateTitle => 'Creați un profil';

  @override
  String get inferenceProfileDefaultModelHelper =>
      'Agenții rulează pe acest model. Chatul și post-procesarea audio îl folosesc dacă rămân goale.';

  @override
  String get inferenceProfileDescriptionLabel => 'Descriere';

  @override
  String get inferenceProfileDesktopOnly => 'Doar desktop';

  @override
  String get inferenceProfileDesktopOnlyDescription =>
      'Disponibil doar pe platformele desktop (ex. pentru modele locale)';

  @override
  String inferenceProfileDetailLoadError(String error) {
    return 'Profilul nu a putut fi încărcat: $error';
  }

  @override
  String get inferenceProfileDetailNotFound => 'Profil negăsit';

  @override
  String get inferenceProfileEditTitle => 'Editați profilul';

  @override
  String get inferenceProfileImageGeneration => 'Generare de imagini';

  @override
  String get inferenceProfileImageRecognition => 'Recunoaștere de imagini';

  @override
  String get inferenceProfileModelUnavailable =>
      'Model indisponibil — furnizorul său a fost posibil eliminat';

  @override
  String get inferenceProfileNameLabel => 'Numele profilului';

  @override
  String get inferenceProfileNameRequired => 'Este necesar un nume de profil';

  @override
  String get inferenceProfilePinnedHostHelper =>
      'Când este setat, doar acest dispozitiv rulează automat inferența pentru intrările audio sincronizate care folosesc acest profil.';

  @override
  String get inferenceProfilePinnedHostLabel => 'Dispozitiv fixat';

  @override
  String get inferenceProfilePinnedHostNoEligibleNodes =>
      'Niciun dispozitiv cunoscut nu anunță furnizorii pe care îi folosește acest profil. Deschideți setările nodurilor de sincronizare pe dispozitivul țintă.';

  @override
  String get inferenceProfilePinnedHostNoneHelper =>
      'Intrările audio sincronizate nu sunt transcrise automat când niciun dispozitiv nu este fixat.';

  @override
  String get inferenceProfilePinnedHostNoneLabel =>
      'Nefixat (fără declanșare automată)';

  @override
  String get inferenceProfilePinnedHostThisDeviceSuffix =>
      ' (acest dispozitiv)';

  @override
  String get inferenceProfileReadAloud => 'Citire cu voce tare';

  @override
  String get inferenceProfileReadAloudHint =>
      'Fără selecție, se folosește vocea de pe dispozitiv';

  @override
  String get inferenceProfileSelectModel => 'Selectați un model…';

  @override
  String get inferenceProfileSelectProfile => 'Selectați un profil…';

  @override
  String get inferenceProfilesEmpty => 'Niciun profil de inferență';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Analiza imaginii';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Analiza imaginii (contextul sarcinii)';

  @override
  String inferenceProfileSkillModelRequired(String slotName) {
    return 'Necesită modelul $slotName';
  }

  @override
  String get inferenceProfileSkillsSection => 'Competențe automatizate';

  @override
  String get inferenceProfileSkillSummarizeRecording =>
      'Rezumatul înregistrării';

  @override
  String get inferenceProfileSkillTranscribe => 'Transcriere audio';

  @override
  String get inferenceProfileSkillTranscribeTaskContext =>
      'Transcriere (contextul sarcinii)';

  @override
  String inferenceProfileSkillUsesModel(String slotName) {
    return 'Folosește locul $slotName';
  }

  @override
  String get inferenceProfilesTitle => 'Profile de inferență';

  @override
  String get inferenceProfileThinkBeforeAnswering =>
      'Gândire înainte de răspuns';

  @override
  String get inferenceProfileThinkBeforeAnsweringDescription =>
      'Modelul analizează mai întâi problema: răspunsuri mai temeinice, dar mai lente și cu mai mulți tokeni.';

  @override
  String get inferenceProfileThinking => 'Model implicit';

  @override
  String get inferenceProfileThinkingHighEnd => 'Model de nivel înalt';

  @override
  String get inferenceProfileThinkingLevel => 'Nivel de gândire';

  @override
  String get inferenceProfileThinkingRequired =>
      'Este necesar un model implicit';

  @override
  String get inferenceProfileTranscription => 'Transcriere';

  @override
  String get inferenceProfileUnavailable => 'Profil de inferență indisponibil';

  @override
  String get inputDataTypeAudioFilesDescription =>
      'Folosește fișiere audio ca intrare';

  @override
  String get inputDataTypeAudioFilesName => 'Fișiere audio';

  @override
  String get inputDataTypeImagesDescription => 'Folosește imagini ca intrare';

  @override
  String get inputDataTypeImagesName => 'Imagini';

  @override
  String get inputDataTypeTaskDescription =>
      'Folosește sarcina curentă ca intrare';

  @override
  String get inputDataTypeTaskName => 'Sarcină';

  @override
  String get inputDataTypeTasksListDescription =>
      'Folosește o listă de sarcini ca intrare';

  @override
  String get inputDataTypeTasksListName => 'Listă de sarcini';

  @override
  String get insightsChartCompareCaption =>
      'Această perioadă vs. cea anterioară';

  @override
  String get insightsChartCompareCaptionPartial =>
      'Această perioadă până acum vs. cea anterioară';

  @override
  String get insightsChartCompareHint =>
      'Comparația este afișată în tabelul de mai jos';

  @override
  String get insightsChartCumulativeCaption => 'Total cumulat pe interval';

  @override
  String get insightsChartCumulativeShort =>
      'Încă nu sunt destule zile pentru un total cumulat';

  @override
  String get insightsChartDailyCaption => 'Timp pe zi';

  @override
  String get insightsChartHourlyCaption => 'Timp pe oră';

  @override
  String get insightsChartPerDay => 'Pe zi';

  @override
  String get insightsChartPerHour => 'Pe oră';

  @override
  String get insightsChartPerWeek => 'Pe săptămână';

  @override
  String get insightsChartRunningTotal => 'Total cumulat';

  @override
  String get insightsChartTitle => 'Timp pe categorie';

  @override
  String get insightsChartWeeklyCaption => 'Timp pe săptămână';

  @override
  String get insightsChooseFocusCategories =>
      'Alegeți categoriile de focalizare';

  @override
  String get insightsCompare => 'Compară';

  @override
  String get insightsCompareFullPeriod => 'perioadă întreagă';

  @override
  String get insightsComparePrevious => 'Anterior';

  @override
  String get insightsCompareSameDays => 'aceleași zile';

  @override
  String get insightsCompareTooltip => 'Compară cu perioada anterioară';

  @override
  String get insightsCompareVs => 'față de';

  @override
  String get insightsDeletedCategory => 'Categorie ștearsă';

  @override
  String get insightsDeltaNew => 'nou';

  @override
  String get insightsEmptyBody =>
      'Timpul pe care îl înregistrați în notițe și sarcini va apărea aici.';

  @override
  String get insightsEmptyChart => 'Nu există date în acest interval';

  @override
  String get insightsEmptyPreviousPeriod => 'Afișați perioada anterioară';

  @override
  String get insightsEmptyShowYear => 'Afișați anul acesta';

  @override
  String get insightsEmptyTitle =>
      'Nu există timp înregistrat în acest interval';

  @override
  String get insightsFocusCategoriesEmpty => 'Nu există încă categorii active.';

  @override
  String get insightsFocusCategoriesTitle => 'Categorii de focalizare';

  @override
  String get insightsKpiFocus => 'FOCALIZARE';

  @override
  String get insightsKpiFocusHelp => 'Categoriile pe care le urmăriți';

  @override
  String get insightsKpiOther => 'ALTELE';

  @override
  String get insightsKpiOtherHelp => 'Tot restul';

  @override
  String insightsKpiTopCategory(String category, String share) {
    return 'Cel mai mult pe $category · $share';
  }

  @override
  String get insightsKpiTotal => 'TOTAL';

  @override
  String get insightsLoadError => 'Datele despre timp nu au putut fi încărcate';

  @override
  String get insightsOtherCategories => 'Altele';

  @override
  String get insightsPartialWeek => 'săptămână parțială';

  @override
  String get insightsPeriodDay => 'Zi';

  @override
  String get insightsPeriodJump => 'Salt la o dată';

  @override
  String get insightsPeriodMonth => 'Lună';

  @override
  String get insightsPeriodNext => 'Perioada următoare';

  @override
  String get insightsPeriodPrevious => 'Perioada anterioară';

  @override
  String get insightsPeriodQuarter => 'Trimestru';

  @override
  String get insightsPeriodToDateSuffix => 'până acum';

  @override
  String get insightsPeriodWeek => 'Săptămână';

  @override
  String get insightsPeriodYear => 'An';

  @override
  String get insightsRangeMonthToDate => 'Luna aceasta până acum';

  @override
  String get insightsRangeMtd => 'Luna aceasta';

  @override
  String get insightsRangeYearToDate => 'Anul acesta până acum';

  @override
  String get insightsRangeYtd => 'Anul acesta';

  @override
  String get insightsRefreshError =>
      'Reîmprospătarea a eșuat — se afișează ultimele date încărcate';

  @override
  String get insightsTableAvgPerDay => 'MEDIE/ZI';

  @override
  String get insightsTableCategory => 'CATEGORIE';

  @override
  String get insightsTableCompareNote =>
      'Modificare față de perioada anterioară';

  @override
  String get insightsTableCurrent => 'CURENT';

  @override
  String get insightsTableDelta => 'Modificare';

  @override
  String get insightsTablePrevious => 'ANTERIOR';

  @override
  String get insightsTableShare => 'PONDERE';

  @override
  String get insightsTableTotal => 'TOTAL';

  @override
  String get insightsTimeAnalysisTitle => 'Analiza timpului';

  @override
  String get insightsUncategorized => 'Fără categorie';

  @override
  String get journalCopyImageLabel => 'Copiați imaginea';

  @override
  String get journalDateFromLabel => 'De la:';

  @override
  String get journalDateInvalid => 'Dată invalidă';

  @override
  String get journalDateLabel => 'Dată';

  @override
  String get journalDateNowButton => 'Acum';

  @override
  String get journalDateSaveButton => 'Salvați';

  @override
  String get journalDateTimeRangeTitle => 'Dată și oră';

  @override
  String get journalDateToLabel => 'Până la:';

  @override
  String get journalDeleteConfirm => 'Da, ștergeți această intrare';

  @override
  String get journalDeleteFailed =>
      'Intrarea nu a putut fi ștearsă — încercați din nou';

  @override
  String get journalDeleteHint => 'Ștergeți intrarea';

  @override
  String get journalDeleteQuestion =>
      'Sigur doriți să ștergeți această intrare în jurnal?';

  @override
  String get journalDurationLabel => 'Durată';

  @override
  String get journalEndDateLabel => 'Dată de sfârșit';

  @override
  String get journalEndsAnotherDayHint => 'Alegeți o dată de sfârșit separată';

  @override
  String get journalEndsAnotherDayLabel => 'Se termină în altă zi';

  @override
  String get journalEndTimeLabel => 'Oră de sfârșit';

  @override
  String get journalEntryExpandLabel => 'Extindeți intrarea';

  @override
  String get journalFilterEntryTypesTitle => 'Tipuri de intrare';

  @override
  String get journalFilterFlagged => 'Marcate';

  @override
  String get journalFilterPrivate => 'Private';

  @override
  String get journalFilterShowTitle => 'Afișați';

  @override
  String get journalFilterStarred => 'Favorite';

  @override
  String get journalFilterTitle => 'Filtrați jurnalul';

  @override
  String get journalHideLinkHint => 'Ascunde linkul';

  @override
  String get journalHideMapHint => 'Ascunde harta';

  @override
  String get journalLinkedEntriesActivityFilterAudio => 'Audio';

  @override
  String get journalLinkedEntriesActivityFilterCode => 'Cod';

  @override
  String get journalLinkedEntriesActivityFilterImages => 'Imagini';

  @override
  String get journalLinkedEntriesActivityFilterTimer => 'Cronometru';

  @override
  String get journalLinkedEntriesActivityFilterVideos => 'Videoclipuri';

  @override
  String get journalLinkedEntriesFilterModalTitle => 'Filtrare și sortare';

  @override
  String get journalLinkedEntriesShowFlaggedOnly =>
      'Afișați doar intrările marcate';

  @override
  String get journalLinkedEntriesShowHidden => 'Afișați intrările ascunse';

  @override
  String get journalLinkedEntriesSortLabel => 'Sortați după';

  @override
  String get journalLinkedEntriesSortNewestFirst => 'Cele mai noi mai întâi';

  @override
  String get journalLinkedEntriesSortOldestFirst => 'Cele mai vechi mai întâi';

  @override
  String get journalLinkedFromLabel => 'Legat de la:';

  @override
  String get journalLinkFromHint => 'Legătură de la';

  @override
  String get journalLinkToHint => 'Legătură la';

  @override
  String journalOvernightNextDay(String date) {
    return 'Se termină $date (ziua următoare)';
  }

  @override
  String get journalPrivateTooltip => 'Privat';

  @override
  String get journalSearchHint => 'Cautare jurnal...';

  @override
  String get journalSetEndDateTimeNowSemantic =>
      'Setați data și ora de final la momentul actual';

  @override
  String get journalSetStartDateTimeNowSemantic =>
      'Setați data și ora de început la momentul actual';

  @override
  String get journalShareHint => 'Partajează';

  @override
  String get journalShowLinkHint => 'Afișați linkul';

  @override
  String get journalShowMapHint => 'Afișați harta';

  @override
  String get journalStartDateLabel => 'Dată de început';

  @override
  String get journalStartTimeLabel => 'Oră de început';

  @override
  String get journalTodayButton => 'Azi';

  @override
  String get journalToggleFlaggedTitle => 'Marcate';

  @override
  String get journalTogglePrivateTitle => 'Private';

  @override
  String get journalToggleStarredTitle => 'Favorite';

  @override
  String get journalUnlinkConfirm => 'Da, dezlegați intrarea';

  @override
  String get journalUnlinkHint => 'Dezlegați';

  @override
  String get journalUnlinkQuestion =>
      'Sigur doriți să dezlegați această intrare?';

  @override
  String get keyboardCommandActivate => 'Activați elementul focalizat';

  @override
  String get keyboardCommandCategoryCreation => 'Creare';

  @override
  String get keyboardCommandCategoryEditing => 'Editare';

  @override
  String get keyboardCommandCategoryGeneral => 'General';

  @override
  String get keyboardCommandCategoryListsAndControls => 'Liste și controale';

  @override
  String get keyboardCommandCategoryNavigation => 'Navigare';

  @override
  String get keyboardCommandCategoryView => 'Vizualizare';

  @override
  String get keyboardCommandCreateInContext => 'Creați în vizualizarea curentă';

  @override
  String get keyboardCommandFocusSearch => 'Focalizați căutarea';

  @override
  String get keyboardCommandMoveDown => 'Mutați în jos elementul focalizat';

  @override
  String get keyboardCommandMoveUp => 'Mutați în sus elementul focalizat';

  @override
  String keyboardCommandNavigate(String destination) {
    return 'Navigați la $destination';
  }

  @override
  String get keyboardCommandNextRegion => 'Focalizați panoul următor';

  @override
  String get keyboardCommandOpenPalette => 'Deschideți paleta de comenzi';

  @override
  String get keyboardCommandPageDown => 'Deplasați cu o pagină în jos';

  @override
  String get keyboardCommandPageUp => 'Deplasați cu o pagină în sus';

  @override
  String get keyboardCommandPreviousRegion => 'Focalizați panoul anterior';

  @override
  String get keyboardCommandRefresh => 'Reîmprospătați vizualizarea curentă';

  @override
  String get keyboardCommandRename => 'Redenumiți elementul focalizat';

  @override
  String get keyboardCommandSelectFirst => 'Selectați primul element';

  @override
  String get keyboardCommandSelectLast => 'Selectați ultimul element';

  @override
  String get keyboardCommandSelectNext => 'Selectați elementul următor';

  @override
  String get keyboardCommandSelectPrevious => 'Selectați elementul anterior';

  @override
  String get keyboardCommandToggle => 'Comutați elementul focalizat';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyArrowDown => 'Săgeată în jos';

  @override
  String get keyboardKeyArrowLeft => 'Săgeată la stânga';

  @override
  String get keyboardKeyArrowRight => 'Săgeată la dreapta';

  @override
  String get keyboardKeyArrowUp => 'Săgeată în sus';

  @override
  String get keyboardKeyControl => 'Ctrl';

  @override
  String get keyboardKeyDelete => 'Ștergere';

  @override
  String get keyboardKeyEnd => 'Sfârșit';

  @override
  String get keyboardKeyEnter => 'Enter';

  @override
  String get keyboardKeyEscape => 'Esc';

  @override
  String get keyboardKeyHome => 'Început';

  @override
  String get keyboardKeyMinus => 'Minus';

  @override
  String get keyboardKeyOr => 'sau';

  @override
  String get keyboardKeyPageDown => 'Pagina următoare';

  @override
  String get keyboardKeyPageUp => 'Pagina anterioară';

  @override
  String get keyboardKeyPlus => 'Plus';

  @override
  String get keyboardKeyShift => 'Shift';

  @override
  String get keyboardKeySpace => 'Spațiu';

  @override
  String get keyboardResizeDividerLabel => 'Redimensionați panourile';

  @override
  String keyboardResizeDividerValue(int value, int min, int max) {
    return 'Redimensionați panourile, $value pixeli. Interval $min-$max pixeli.';
  }

  @override
  String get keyboardShortcutsNoResults =>
      'Nicio comandă rapidă nu corespunde căutării dvs.';

  @override
  String get keyboardShortcutsSearchHint => 'Căutați comenzi rapide…';

  @override
  String get keyboardShortcutsSubtitle =>
      'Toate comenzile pentru desktop și combinațiile lor actuale de taste.';

  @override
  String get keyboardShortcutsTitle => 'Comenzi rapide de la tastatură';

  @override
  String knowledgeGraphAgeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acum $count de zile',
      few: 'acum $count zile',
      one: 'acum 1 zi',
    );
    return '$_temp0';
  }

  @override
  String knowledgeGraphAgeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acum $count de luni',
      few: 'acum $count luni',
      one: 'acum 1 lună',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeToday => 'Astăzi';

  @override
  String knowledgeGraphAgeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acum $count de săptămâni',
      few: 'acum $count săptămâni',
      one: 'acum 1 săptămână',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeYesterday => 'Ieri';

  @override
  String get knowledgeGraphBack => 'Înapoi';

  @override
  String get knowledgeGraphCloseDetails => 'Închideți detaliile';

  @override
  String get knowledgeGraphDensity => 'Densitate';

  @override
  String get knowledgeGraphDensityBalanced => 'Echilibrată';

  @override
  String get knowledgeGraphDensityCalm => 'Calmă';

  @override
  String get knowledgeGraphDensityExplore => 'Explorare';

  @override
  String get knowledgeGraphEmpty => 'Încă nu există legături de explorat';

  @override
  String get knowledgeGraphEntryLoadError =>
      'Această intrare nu a putut fi încărcată';

  @override
  String get knowledgeGraphEntryNotFound => 'Intrarea nu a fost găsită';

  @override
  String get knowledgeGraphError =>
      'Graful de cunoștințe nu a putut fi încărcat';

  @override
  String get knowledgeGraphFilterCategories => 'Categorii';

  @override
  String get knowledgeGraphFilterRecency => 'Vechime';

  @override
  String get knowledgeGraphFilterRelations => 'Relații';

  @override
  String get knowledgeGraphFilters => 'Filtre';

  @override
  String get knowledgeGraphFilterTaskStatus => 'Starea sarcinii';

  @override
  String get knowledgeGraphFilterTypes => 'Tipuri';

  @override
  String get knowledgeGraphForward => 'Înainte';

  @override
  String get knowledgeGraphLast30Days => 'Ultimele 30 de zile';

  @override
  String get knowledgeGraphLast7Days => 'Ultimele 7 zile';

  @override
  String get knowledgeGraphLast90Days => 'Ultimele 90 de zile';

  @override
  String knowledgeGraphLinkedSection(int count) {
    return 'LEGATE · $count';
  }

  @override
  String get knowledgeGraphMoreBelow => 'Mai jos sunt mai multe';

  @override
  String get knowledgeGraphMoreLinks => 'Mai multe legături';

  @override
  String knowledgeGraphNodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de noduri',
      few: '$count noduri',
      one: '1 nod',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphNodeTypeAiSummary => 'Rezumat AI';

  @override
  String get knowledgeGraphNodeTypeAudioNote => 'Notă audio';

  @override
  String get knowledgeGraphNodeTypeChecklist => 'Listă de verificare';

  @override
  String get knowledgeGraphNodeTypeChecklistItem => 'Element din listă';

  @override
  String get knowledgeGraphNodeTypeNote => 'Notă';

  @override
  String get knowledgeGraphNodeTypePhoto => 'Fotografie';

  @override
  String get knowledgeGraphNodeTypeProject => 'Proiect';

  @override
  String get knowledgeGraphNodeTypeRating => 'Evaluare';

  @override
  String get knowledgeGraphNodeTypeTask => 'Sarcină';

  @override
  String get knowledgeGraphOneHop => '1 pas';

  @override
  String get knowledgeGraphOpenDetails => 'Deschideți detaliile';

  @override
  String get knowledgeGraphOpenPhoto => 'Vizualizați fotografia pe tot ecranul';

  @override
  String knowledgeGraphPhotosSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'FOTOGRAFII · $count',
      few: 'FOTOGRAFII · $count',
      one: 'FOTOGRAFIE · 1',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphRecenter => 'Recentrați';

  @override
  String get knowledgeGraphRecentToOlder => 'Recent → mai vechi';

  @override
  String get knowledgeGraphRelationAiSource => 'Sursă AI';

  @override
  String get knowledgeGraphRelationAssociation => 'Înregistrare asociată';

  @override
  String get knowledgeGraphRelationChecklist => 'Listă de verificare';

  @override
  String get knowledgeGraphRelationInProject => 'În proiect';

  @override
  String get knowledgeGraphRelationLinkedTask => 'Sarcină legată';

  @override
  String get knowledgeGraphRelationNoteLog => 'Notă / jurnal';

  @override
  String get knowledgeGraphRelationRating => 'Evaluare';

  @override
  String get knowledgeGraphSummarySection => 'REZUMAT';

  @override
  String get knowledgeGraphTitle => 'Graf de cunoștințe';

  @override
  String get knowledgeGraphTooltip => 'Explorați legăturile';

  @override
  String get knowledgeGraphTopologyOverview =>
      'Prezentare generală a topologiei';

  @override
  String get knowledgeGraphTwoHops => '2 pași';

  @override
  String get knowledgeGraphViewConnections => 'Conexiuni';

  @override
  String get knowledgeGraphViewGraph => 'Graf';

  @override
  String knowledgeGraphWalkHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de noduri',
      few: '$count noduri',
      one: '1 nod',
    );
    return 'Atingeți un nod pentru a continua · $_temp0';
  }

  @override
  String get linkBlocksCycleErrorMessage =>
      'Aceasta ar crea un ciclu de blocare — alegeți o altă sarcină.';

  @override
  String linkCreatedMessage(String relation, String title) {
    return '$relation: $title';
  }

  @override
  String get linkCreatedUndo => 'Anulați';

  @override
  String get linkCreateFailedMessage =>
      'Legătura nu a putut fi creată. Vă rugăm să încercați din nou.';

  @override
  String get linkedTaskImageBadge => 'Din sarcina legată';

  @override
  String get linkedTasksAdd => 'Adăugați o sarcină legată';

  @override
  String get linkedTasksAddHint => 'Denumiți o sarcină nouă sau căutați una';

  @override
  String get linkedTasksAddTitle => 'Care este sarcina?';

  @override
  String linkedTasksAlreadyLinked(String relation) {
    return 'Deja legată · $relation';
  }

  @override
  String get linkedTasksCreated => 'Creată și legată';

  @override
  String linkedTasksCreateNamed(String title) {
    return 'Creați „$title”';
  }

  @override
  String get linkedTasksEdit => 'Editați sarcinile legate';

  @override
  String get linkedTasksLinked => 'Legată';

  @override
  String get linkedTasksLinkHeading => 'Legați una existentă';

  @override
  String get linkedTasksMoreRelations => 'Mai multe…';

  @override
  String get linkedTasksOrLinkHeading => 'Sau legați una existentă';

  @override
  String get linkedTasksRelationQuestion => 'Ce legătură au?';

  @override
  String get linkedTasksRemove => 'Eliminați legătura';

  @override
  String get linkedTasksRemoved => 'Legătura a fost eliminată';

  @override
  String linkedTasksShowAll(int count) {
    return 'Afișați toate ($count)';
  }

  @override
  String get linkedTasksTitle => 'Sarcini legate';

  @override
  String get linkPhraseBasic => 'Înrudită';

  @override
  String get linkPhraseBlocksInverse => 'Blocată de';

  @override
  String get linkPhraseBlocksPrimary => 'Blochează';

  @override
  String get linkPhraseDuplicatesInverse => 'Duplicată de';

  @override
  String get linkPhraseDuplicatesPrimary => 'Duplică';

  @override
  String get linkPhraseFixesInverse => 'Remediată de';

  @override
  String get linkPhraseFixesPrimary => 'Remediază';

  @override
  String get linkPhraseFollowsUpInverse => 'Continuare';

  @override
  String get linkPhraseFollowsUpPrimary => 'Continuă';

  @override
  String get linkPhraseSupersedesInverse => 'Înlocuită de';

  @override
  String get linkPhraseSupersedesPrimary => 'Înlocuiește';

  @override
  String get linkSentenceBasic => 'Sunt doar înrudite';

  @override
  String get linkSentenceBlocksInverse =>
      'Trebuie terminată înaintea acestei sarcini';

  @override
  String get linkSentenceBlocksPrimary =>
      'Această sarcină trebuie terminată înaintea ei';

  @override
  String get linkSentenceDuplicatesInverse =>
      'Este un duplicat al acestei sarcini';

  @override
  String get linkSentenceDuplicatesPrimary =>
      'Această sarcină este un duplicat al ei';

  @override
  String get linkSentenceFixesInverse => 'Remediază această sarcină';

  @override
  String get linkSentenceFixesPrimary => 'Această sarcină o remediază';

  @override
  String get linkSentenceFollowsUpInverse => 'Urmează după această sarcină';

  @override
  String get linkSentenceFollowsUpPrimary => 'Această sarcină urmează după ea';

  @override
  String get linkSentenceSupersedesInverse => 'Înlocuiește această sarcină';

  @override
  String get linkSentenceSupersedesPrimary => 'Această sarcină o înlocuiește';

  @override
  String linkSummaryBasic(Object target) {
    return 'Această sarcină are legătură cu $target';
  }

  @override
  String linkSummaryBlocksInverse(Object target) {
    return 'Această sarcină este blocată de $target';
  }

  @override
  String linkSummaryBlocksPrimary(Object target) {
    return 'Această sarcină blochează $target';
  }

  @override
  String linkSummaryDuplicatesInverse(Object target) {
    return 'Această sarcină este duplicată de $target';
  }

  @override
  String linkSummaryDuplicatesPrimary(Object target) {
    return 'Această sarcină duplică $target';
  }

  @override
  String linkSummaryFixesInverse(Object target) {
    return 'Această sarcină este rezolvată de $target';
  }

  @override
  String linkSummaryFixesPrimary(Object target) {
    return 'Această sarcină rezolvă $target';
  }

  @override
  String linkSummaryFollowsUpInverse(Object target) {
    return 'Această sarcină are continuarea $target';
  }

  @override
  String linkSummaryFollowsUpPrimary(Object target) {
    return 'Această sarcină continuă $target';
  }

  @override
  String get linkSummaryNewTaskBasic =>
      'Această sarcină are legătură cu sarcina nouă';

  @override
  String get linkSummaryNewTaskBlocksInverse =>
      'Sarcina nouă blochează această sarcină';

  @override
  String get linkSummaryNewTaskBlocksPrimary =>
      'Această sarcină blochează sarcina nouă';

  @override
  String get linkSummaryNewTaskDuplicatesInverse =>
      'Sarcina nouă duplică această sarcină';

  @override
  String get linkSummaryNewTaskDuplicatesPrimary =>
      'Această sarcină duplică sarcina nouă';

  @override
  String get linkSummaryNewTaskFixesInverse =>
      'Sarcina nouă rezolvă această sarcină';

  @override
  String get linkSummaryNewTaskFixesPrimary =>
      'Această sarcină rezolvă sarcina nouă';

  @override
  String get linkSummaryNewTaskFollowsUpInverse =>
      'Sarcina nouă continuă această sarcină';

  @override
  String get linkSummaryNewTaskFollowsUpPrimary =>
      'Această sarcină continuă sarcina nouă';

  @override
  String get linkSummaryNewTaskSupersedesInverse =>
      'Sarcina nouă înlocuiește această sarcină';

  @override
  String get linkSummaryNewTaskSupersedesPrimary =>
      'Această sarcină înlocuiește sarcina nouă';

  @override
  String linkSummarySupersedesInverse(Object target) {
    return 'Această sarcină este înlocuită de $target';
  }

  @override
  String linkSummarySupersedesPrimary(Object target) {
    return 'Această sarcină înlocuiește $target';
  }

  @override
  String listenEpisodeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de episoade',
      few: '$countString episoade',
      one: '1 episod',
    );
    return '$_temp0';
  }

  @override
  String get listenOpenInSpotify => 'Deschideți în Spotify';

  @override
  String listenPlayedFor(String duration) {
    return 'Ascultat timp de $duration';
  }

  @override
  String listenSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de piese',
      few: '$countString piese',
      one: '1 piesă',
    );
    return '$_temp0';
  }

  @override
  String get listPaneHideTooltip => 'Ascundeți lista';

  @override
  String get listPaneShowTooltip => 'Afișați lista';

  @override
  String get lockdownMenuActiveHeader => 'Limitat';

  @override
  String get lockdownMenuClear => 'Ieșiți din modul limitat';

  @override
  String get lockdownMenuHeader => 'Limitați la o categorie';

  @override
  String get lockdownMenuNoCategories => 'Nu există încă categorii';

  @override
  String get lockdownMenuSemanticsLabel => 'Meniul modului limitat';

  @override
  String get logbookEmptyHint =>
      'Creați prima dvs. intrare pentru a începe jurnalul.';

  @override
  String get logbookEmptyTitle => 'Jurnalul dvs. este gol';

  @override
  String get logbookNewEntriesHint => 'Intrările noi se vor deschide aici.';

  @override
  String get logbookNoMatchesHint =>
      'Ajustați căutarea sau filtrele pentru a vedea mai multe.';

  @override
  String get logbookNoMatchesTitle => 'Nicio intrare nu corespunde';

  @override
  String get loggingDomainAgentRuntime => 'Rulare agenți';

  @override
  String get loggingDomainAgentWorkflow => 'Flux de lucru agenți';

  @override
  String get loggingDomainAi => 'IA';

  @override
  String get loggingDomainCalendar => 'Calendar și timp';

  @override
  String get loggingDomainChat => 'Chat';

  @override
  String get loggingDomainDailyOs => 'Daily OS';

  @override
  String get loggingDomainDatabase => 'Bază de date';

  @override
  String get loggingDomainGeneral => 'General';

  @override
  String get loggingDomainHabits => 'Obiceiuri';

  @override
  String get loggingDomainHealth => 'Sănătate';

  @override
  String get loggingDomainLabels => 'Etichete';

  @override
  String get loggingDomainLocation => 'Locație';

  @override
  String get loggingDomainNavigation => 'Navigare';

  @override
  String get loggingDomainNotifications => 'Notificări';

  @override
  String get loggingDomainOnboarding => 'Onboarding și FTUE';

  @override
  String get loggingDomainPersistence => 'Persistență';

  @override
  String get loggingDomainRatings => 'Evaluări';

  @override
  String get loggingDomainScreenshots => 'Capturi de ecran';

  @override
  String get loggingDomainSettings => 'Setări';

  @override
  String get loggingDomainSpeech => 'Voce și audio';

  @override
  String get loggingDomainSync => 'Sincronizare';

  @override
  String get loggingDomainTasks => 'Sarcini și liste';

  @override
  String get loggingDomainTheming => 'Teme';

  @override
  String get loggingDomainWhatsNew => 'Noutăți';

  @override
  String get maintenanceCheckIntegrity =>
      'Verificați integritatea bazei de date';

  @override
  String get maintenanceCheckIntegrityDescription =>
      'Verificați dacă fișierele bazei de date sunt intacte';

  @override
  String maintenanceCheckIntegrityFailed(String databases) {
    return 'Probleme găsite în: $databases.';
  }

  @override
  String maintenanceCheckIntegrityOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toate cele $count baze de date sunt intacte.',
      one: 'Baza de date este intactă.',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfill => 'Completare aprofundată';

  @override
  String maintenanceDeepBackfillComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de înregistrări listate pentru celelalte dispozitive',
      few: '$count înregistrări listate pentru celelalte dispozitive',
      one: '1 înregistrare listată pentru celelalte dispozitive',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfillConfirm => 'Da, porniți';

  @override
  String get maintenanceDeepBackfillDescription =>
      'Comparați fiecare înregistrare cu celelalte dispozitive și completați golurile';

  @override
  String get maintenanceDeepBackfillMessage =>
      'Aceasta trimite celorlalte dispozitive ale dumneavoastră lista tuturor înregistrărilor de pe acest dispozitiv, inclusiv a celor șterse. Fiecare o compară cu propriile înregistrări, cere ce îi lipsește și trimite înapoi ce îi lipsește acestui dispozitiv. Celelalte dispozitive trebuie să fie online pentru a răspunde.';

  @override
  String maintenanceDeepBackfillProgress(int advertised, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total de înregistrări listate',
      few: '$total înregistrări listate',
      one: '1 înregistrare listată',
    );
    return '$advertised din $_temp0';
  }

  @override
  String get maintenanceDeleteAgentDb => 'Ștergeți baza de date a agenților';

  @override
  String get maintenanceDeleteAgentDbDescription =>
      'Ștergeți baza de date a agenților și reporniți aplicația';

  @override
  String get maintenanceDeleteDatabaseConfirm => 'Da, ștergeți baza de date';

  @override
  String maintenanceDeleteDatabaseQuestion(String databaseName) {
    return 'Sigur doriți să ștergeți baza de date $databaseName?';
  }

  @override
  String get maintenanceDeleteEditorDb => 'Ștergeți ciornele din baza de date';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Ștergeți baza de date a ciornelor editorului';

  @override
  String get maintenanceDeleteSyncDb => 'Ștergeți baza de date de sincronizare';

  @override
  String get maintenanceDeleteSyncDbDescription =>
      'Ștergeți baza de date de sincronizare';

  @override
  String get maintenanceGenerateEmbeddings => 'Generare încorporări';

  @override
  String get maintenanceGenerateEmbeddingsCategories => 'Categorii';

  @override
  String get maintenanceGenerateEmbeddingsConfirm => 'Da, generați';

  @override
  String get maintenanceGenerateEmbeddingsDescription =>
      'Generează încorporări pentru intrările din categoriile selectate';

  @override
  String maintenanceGenerateEmbeddingsProgress(
    int processed,
    int total,
    int embedded,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      embedded,
      locale: localeName,
      other: '$embedded încorporate',
      one: '1 încorporată',
    );
    String _temp1 = intl.Intl.pluralLogic(
      embedded,
      locale: localeName,
      other: '$embedded încorporate',
      one: '1 încorporată',
    );
    String _temp2 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$processed / $total intrări ($_temp0)',
      one: '$processed / $total intrare ($_temp1)',
    );
    return '$_temp2';
  }

  @override
  String get maintenancePopulatePhaseAgentEntities =>
      'Se procesează entitățile agenților...';

  @override
  String get maintenancePopulatePhaseAgentLinks =>
      'Se procesează legăturile agenților...';

  @override
  String get maintenancePopulatePhaseJournal =>
      'Se procesează intrările din jurnal...';

  @override
  String get maintenancePopulatePhaseLinks =>
      'Se procesează legăturile intrărilor...';

  @override
  String get maintenancePopulateSequenceLog =>
      'Completați jurnalul de secvență de sincronizare';

  @override
  String maintenancePopulateSequenceLogComplete(int count) {
    return '$count intrări indexate';
  }

  @override
  String get maintenancePopulateSequenceLogConfirm => 'Da, completați';

  @override
  String get maintenancePopulateSequenceLogDescription =>
      'Indexează intrările existente pentru suport de completare';

  @override
  String get maintenancePopulateSequenceLogMessage =>
      'Aceasta va scana toate intrările din jurnal și le va adăuga la jurnalul de secvență de sincronizare. Aceasta permite răspunsurile de completare pentru intrările create înainte de adăugarea acestei funcții.';

  @override
  String get maintenancePurgeDeleted => 'Eliminați elementele șterse';

  @override
  String get maintenancePurgeDeletedConfirm => 'Da, șterge tot';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Ștergeți definitiv toate elementele șterse';

  @override
  String get maintenancePurgeDeletedMessage =>
      'Sigur doriți să ștergeți definitiv toate elementele șterse? Această acțiune nu poate fi anulată.';

  @override
  String get maintenancePurgeSentOutbox =>
      'Eliminați elementele vechi trimise din coada de ieșire';

  @override
  String get maintenancePurgeSentOutboxConfirm => 'Da, eliminați';

  @override
  String get maintenancePurgeSentOutboxDescription =>
      'Ștergeți rândurile din coada de ieșire trimise cu mai mult de 7 zile în urmă și recuperați spațiul pe disc';

  @override
  String get maintenancePurgeSentOutboxQuestion =>
      'Ștergeți elementele trimise din coada de ieșire cu mai mult de 7 zile în urmă? Această operațiune șterge în loturi rândurile deja trimise și rulează VACUUM pentru a recupera spațiul pe disc. Elementele în așteptare și cu erori sunt păstrate.';

  @override
  String get maintenanceRecreateFts5 => 'Recreați indexul full-text';

  @override
  String get maintenanceRecreateFts5Confirm => 'Da, recreați indexul';

  @override
  String get maintenanceRecreateFts5Description =>
      'Recreează indexul de căutare text complet';

  @override
  String get maintenanceRecreateFts5Message =>
      'Sigur doriți să recreați indexul de căutare text complet? Acest lucru poate dura ceva timp.';

  @override
  String get maintenanceRepairScreenshotPaths =>
      'Reparați stocarea capturilor de ecran';

  @override
  String get maintenanceRepairScreenshotPathsDescription =>
      'Mutați capturile de ecran salvate de versiunile mai vechi în dosarul corect, astfel încât analiza imaginilor cu IA să le poată citi.';

  @override
  String maintenanceRepairScreenshotPathsResult(
    int repaired,
    int missing,
    int conflicts,
    int failed,
  ) {
    return 'Repararea capturilor de ecran s-a încheiat: $repaired reparate, $missing lipsă, $conflicts conflicte, $failed eșuate.';
  }

  @override
  String get maintenanceRestoreMissingSleep => 'Restaurați somnul lipsă';

  @override
  String get maintenanceRestoreMissingSleepDescription =>
      'Reconstituie somnul ușor din nopțile trecute, pe care o versiune mai veche îl omitea din graficul Adormit.';

  @override
  String maintenanceRestoreMissingSleepResult(
    int created,
    int scanned,
    int failed,
  ) {
    return 'Somn restaurat: $created adăugate din $scanned verificate, $failed eșuate.';
  }

  @override
  String get maintenanceReSync => 'Istoricul mesajelor';

  @override
  String get maintenanceReSyncAgentEntities => 'Entități agent';

  @override
  String get maintenanceReSyncAgentLinks => 'Legături între agenți';

  @override
  String get maintenanceReSyncCompleteDescription =>
      'Celelalte dispozitive ale dvs. le vor primi când sincronizarea ajunge la zi.';

  @override
  String get maintenanceReSyncCompleteTitle => 'Mesaje adăugate în coadă';

  @override
  String get maintenanceReSyncCustom => 'Personalizat';

  @override
  String get maintenanceReSyncDescription =>
      'Puneți mesajele în coadă pentru celelalte dispozitive';

  @override
  String get maintenanceReSyncEntityTypes => 'Tipuri de entități';

  @override
  String get maintenanceReSyncEverything => 'Totul';

  @override
  String get maintenanceReSyncFailed =>
      'Mesajele nu au putut fi adăugate în coadă. Încercați din nou.';

  @override
  String get maintenanceReSyncInvalidRange =>
      'Începutul trebuie să fie înaintea sfârșitului';

  @override
  String get maintenanceReSyncJournalEntities => 'Intrări jurnal';

  @override
  String get maintenanceReSyncLast30Days => 'Ultimele 30 de zile';

  @override
  String maintenanceReSyncPartialDescription(int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed elemente au eșuat. Reîncercați doar acele elemente.',
      one: '1 element a eșuat. Reîncercați doar acel element.',
    );
    return '$_temp0';
  }

  @override
  String maintenanceReSyncPartialTitle(int succeeded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'mesaje adăugate',
      one: 'mesaj adăugat',
    );
    return '$succeeded din $total $_temp0 în coadă';
  }

  @override
  String get maintenanceReSyncRetryFailed => 'Reîncercați elementele eșuate';

  @override
  String get maintenanceReSyncSelectAtLeastOne =>
      'Selectați cel puțin un tip de entitate';

  @override
  String get maintenanceReSyncSending => 'Se pregătesc mesajele';

  @override
  String get maintenanceReSyncStart => 'Porniți';

  @override
  String get maintenanceSyncDefinitions =>
      'Sincronizați măsurabilele, tablourile de bord, obiceiurile, categoriile și setările AI';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Sincronizați din nou măsurabilele, tablourile de bord, obiceiurile, categoriile și setările AI';

  @override
  String markdownRemoteImageBlocked(String host) {
    return 'Imaginea de la $host nu a fost încărcată';
  }

  @override
  String get matrixStatsConflicts => 'Conflicte';

  @override
  String get matrixStatsCopyDiagnostics => 'Copiați diagnosticarea';

  @override
  String get matrixStatsCopyDiagnosticsTooltip =>
      'Copiați diagnosticarea sincronizării în clipboard';

  @override
  String get matrixStatsDbApplied => 'Aplicat în baza de date';

  @override
  String get matrixStatsDbApply => 'Aplicare în baza de date';

  @override
  String get matrixStatsDbIgnoredVectorClock =>
      'Ignorat de baza de date (VectorClock)';

  @override
  String get matrixStatsDbMissingBase => 'Bază lipsă în BD';

  @override
  String matrixStatsDbMissingBaseValue(Object count) {
    return 'Bază lipsă în BD: $count';
  }

  @override
  String get matrixStatsDiagnostics => 'Diagnosticare';

  @override
  String matrixStatsDroppedByType(Object type) {
    return 'Eliminat ($type)';
  }

  @override
  String get matrixStatsEntryLinkNoops => 'Operațiuni fără efect EntryLink';

  @override
  String get matrixStatsForceRescan => 'Forțați rescanarea';

  @override
  String get matrixStatsForceRescanTooltip =>
      'Forțați acum rescanarea și recuperarea';

  @override
  String get matrixStatsLastIgnored => 'Ultimele ignorate:';

  @override
  String get matrixStatsLegendTooltip =>
      'Legendă:\n• dbApplied = rânduri scrise în baza de date\n• dbIgnoredByVectorClock = date de intrare vechi sau identice ignorate de baza de date\n• conflictsCreated = ceasuri vectoriale concurente înregistrate\n• dbMissingBase = omis în așteptarea unei dependențe lipsă\n• dbEntryLinkNoop = legătura există deja, nu s-a scris nimic\n• droppedByType.<type> = elemente eliminate pe tip după reîncercări sau ignorarea mesajelor vechi\n• queueActive = evenimente primite care așteaptă să fie aplicate\n• signalConnectivity = impulsuri de sincronizare după revenirea conexiunii';

  @override
  String get matrixStatsQueueActive => 'Coadă (activă)';

  @override
  String get matrixStatsRefresh => 'Reîmprospătați';

  @override
  String get matrixStatsRefreshDiagnosticsTooltip =>
      'Reîmprospătați diagnosticarea';

  @override
  String get matrixStatsRetryNow => 'Reîncercați acum';

  @override
  String get matrixStatsRetryNowTooltip =>
      'Reîncercați acum erorile în așteptare';

  @override
  String get matrixStatsSignals => 'Semnale';

  @override
  String get matrixStatsSignalsConnectivity => 'Semnale (conectivitate)';

  @override
  String get matrixStatsTopKpis => 'Indicatori principali';

  @override
  String get measurableChoiceNotFound => 'Opțiune eliminată';

  @override
  String get measurableDeleteConfirm => 'Da, ștergeți acest tip de măsurătoare';

  @override
  String get measurableDeleteQuestion =>
      'Sigur doriți să ștergeți acest tip de măsurătoare?';

  @override
  String get measurableNotFound => 'Masuratoarea nu a fost gasita';

  @override
  String get measurementChoicePrompt => 'Alegeți una';

  @override
  String measurementChoiceSelectSemantic(String title) {
    return 'Selectați $title';
  }

  @override
  String get measurementCommentHint => 'Adăugați o notă (opțional)';

  @override
  String get measurementCommentSemantic => 'Comentariu, opțional';

  @override
  String measurementObservedAtChangeSemantic(String dateTime) {
    return 'Înregistrat la $dateTime. Modificați data și ora.';
  }

  @override
  String get measurementQuickAddLabel => 'Înregistrare rapidă';

  @override
  String measurementQuickLogSemantic(String value) {
    return 'Înregistrați imediat $value';
  }

  @override
  String get measurementSaveError =>
      'Măsurătoarea nu a putut fi salvată. Încercați din nou.';

  @override
  String get measurementSetObservedAtNowSemantic =>
      'Setați data și ora observate la momentul actual';

  @override
  String get measurementTimeLabel => 'Ora';

  @override
  String measurementValueSemantic(String measurable) {
    return 'Valoare pentru $measurable';
  }

  @override
  String get mediaShowInFileExplorerAction => 'Afișați în Explorer';

  @override
  String get mediaShowInFilesAction => 'Afișați în Fișiere';

  @override
  String get mediaShowInFinderAction => 'Afișați în Finder';

  @override
  String get medicationChoose => 'Alegeți în Apple Sănătate';

  @override
  String get medicationDose => 'Doza zilnică obișnuită';

  @override
  String get medicationFailed =>
      'Medicamentele nu au putut fi citite. Încercați din nou.';

  @override
  String get medicationHelp =>
      'Alegeți medicamentele pentru acest obicei și setați doza obișnuită. Obiceiul se bifează după ce toate au fost luate în ziua respectivă.';

  @override
  String get medicationNone =>
      'Lotti nu vede încă niciun medicament. Alegeți în Apple Sănătate pe care le poate citi.';

  @override
  String get medicationTitle => 'Medicamente din Apple Sănătate';

  @override
  String get modalityAudioDescription => 'Capacități de procesare audio';

  @override
  String get modalityAudioName => 'Audio';

  @override
  String get modalityImageDescription => 'Capacități de procesare a imaginilor';

  @override
  String get modalityImageName => 'Imagine';

  @override
  String get modalityTextDescription => 'Conținut și procesare bazată pe text';

  @override
  String get modalityTextName => 'Text';

  @override
  String get modelAddPageTitle => 'Adăugați un model';

  @override
  String get modelChoiceAnswerer => 'Cine răspunde?';

  @override
  String modelChoiceAnswers(String model) {
    return 'Răspunde $model';
  }

  @override
  String get modelChoiceInTheCloud => 'În cloud';

  @override
  String get modelChoiceOnThisDevice => 'Pe acest dispozitiv';

  @override
  String get modelChoiceRunsHere => 'rulează pe acest dispozitiv';

  @override
  String modelChoiceSentTo(String provider) {
    return 'se trimite la $provider';
  }

  @override
  String get modelChoiceUsual => 'modelul dvs. obișnuit';

  @override
  String get modelChoiceWriter => 'Cine îl scrie?';

  @override
  String get modelEditBackTooltip => 'Înapoi';

  @override
  String get modelEditDescriptionHint => 'Descrieți acest model';

  @override
  String get modelEditDescriptionLabel => 'Descriere';

  @override
  String get modelEditDisplayNameHint => 'Un nume prietenos pentru acest model';

  @override
  String get modelEditDisplayNameLabel => 'Nume afișat';

  @override
  String get modelEditFunctionCallingDescription =>
      'Acest model acceptă apeluri de funcții și instrumente.';

  @override
  String get modelEditFunctionCallingLabel => 'Apeluri de funcții';

  @override
  String get modelEditGeminiThinkingModeLabel => 'Mod de gândire Gemini';

  @override
  String get modelEditInputModalitiesHint => 'Selectați tipurile de intrare';

  @override
  String get modelEditInputModalitiesLabel => 'Modalități de intrare';

  @override
  String get modelEditLoadError => 'Eșec la încărcarea configurației modelului';

  @override
  String get modelEditMaxTokensHint => 'Opțional — lăsați gol pentru nelimitat';

  @override
  String get modelEditMaxTokensLabel => 'Tokenuri maxime de completare';

  @override
  String get modelEditModalityNoneSelected => 'Niciunul selectat';

  @override
  String get modelEditOutputModalitiesHint => 'Selectați tipurile de ieșire';

  @override
  String get modelEditOutputModalitiesLabel => 'Modalități de ieșire';

  @override
  String get modelEditPageTitle => 'Editați modelul';

  @override
  String get modelEditProviderHint => 'Selectați un furnizor';

  @override
  String get modelEditProviderLabel => 'Furnizor';

  @override
  String get modelEditProviderModelIdHint => 'ex. gpt-4-turbo';

  @override
  String get modelEditProviderModelIdLabel => 'ID model furnizor';

  @override
  String get modelEditReasoningDescription =>
      'Acest model poate gândi înainte de a răspunde. Pentru modelele acceptate, alegeți în profil cât gândește.';

  @override
  String get modelEditReasoningLabel => 'Poate gândi';

  @override
  String get modelEditSectionCapabilities => 'Capabilități';

  @override
  String get modelEditSectionIdentity => 'Identitate';

  @override
  String modelManagementSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modele selectate',
      one: '1 model selectat',
    );
    return '$_temp0';
  }

  @override
  String get momentAnswerHint => 'Nu vă grăbiți';

  @override
  String get momentAnswerLabel => 'Răspunsul dumneavoastră';

  @override
  String get momentAnswerNotSaved => 'Răspunsul dumneavoastră nu este salvat.';

  @override
  String get momentAnswerSave => 'Salvați înregistrarea';

  @override
  String momentMissingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de persoane nu au putut fi adăugate',
      few: '$count persoane nu au putut fi adăugate',
      one: '1 persoană nu a putut fi adăugată',
    );
    return '$_temp0';
  }

  @override
  String momentMissingPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de fotografii sau videoclipuri nu au putut fi adăugate',
      few: '$count fotografii sau videoclipuri nu au putut fi adăugate',
      one: '1 fotografie sau videoclip nu a putut fi adăugat',
    );
    return '$_temp0';
  }

  @override
  String momentNoteMood(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'veryUnpleasant': 'foarte neplăcută',
        'unpleasant': 'neplăcută',
        'slightlyUnpleasant': 'ușor neplăcută',
        'slightlyPleasant': 'ușor plăcută',
        'pleasant': 'plăcută',
        'veryPleasant': 'foarte plăcută',
        'other': 'neutră',
      },
    );
    return 'Stare: $_temp0';
  }

  @override
  String momentNotePlace(String places) {
    return 'Loc: $places';
  }

  @override
  String get momentNotesLabel => 'Doriți să adăugați ceva?';

  @override
  String momentNoteSteps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de pași',
      few: '$countString pași',
      one: '1 pas',
    );
    return '$_temp0';
  }

  @override
  String momentNoteWith(String names) {
    return 'Cu: $names';
  }

  @override
  String get momentNoteWorkout => 'Antrenament';

  @override
  String get momentNotSaved => 'Ciorna nu este salvată.';

  @override
  String momentPhotoRemove(int number) {
    return 'Renunțați la fotografia $number';
  }

  @override
  String get momentPick => 'Alegeți un moment';

  @override
  String get momentPickFailed => 'Sugestiile nu au putut fi deschise';

  @override
  String get momentPickHint =>
      'Din sugestiile de jurnal de la Apple. Lotti vede doar ce alegeți.';

  @override
  String get momentPicturesTitle => 'Fotografii și videoclipuri';

  @override
  String get momentPlaceOnMap => 'Un loc pe hartă';

  @override
  String get momentPlaceRemove => 'Renunțați la loc';

  @override
  String get momentQuestionTitle => 'O întrebare pentru dumneavoastră';

  @override
  String get momentReopen => 'Redeschideți';

  @override
  String momentSaving(int number, int total) {
    return 'Se adaugă $number din $total';
  }

  @override
  String momentVideoRemove(int number) {
    return 'Renunțați la videoclipul $number';
  }

  @override
  String get momentWhoIsComing => 'Cine vine?';

  @override
  String get multiSelectAddButton => 'Adăugați';

  @override
  String multiSelectAddButtonWithCount(int count) {
    return 'Adăugați ($count)';
  }

  @override
  String get multiSelectNoItemsFound => 'Nu s-au găsit elemente';

  @override
  String get navSidebarCloseLabel => 'Închideți navigarea';

  @override
  String get navSidebarManualBrowserHint => 'Se deschide în browserul dvs.';

  @override
  String get navSidebarManualLabel => 'Ghid';

  @override
  String get navSidebarOpenLabel => 'Deschideți navigarea';

  @override
  String get navSidebarRecentsClear => 'Ștergeți';

  @override
  String get navSidebarRecentsClearSemantics => 'Ștergeți căutările recente';

  @override
  String navSidebarRecentSearchSemantics(String destination, String query) {
    return 'Căutați $query în $destination';
  }

  @override
  String get navSidebarRecentsTitle => 'Recente';

  @override
  String get navTabTitleCalendar => 'DailyOS';

  @override
  String get navTabTitleEvents => 'Evenimente';

  @override
  String get navTabTitleGoals => 'Obiective';

  @override
  String get navTabTitleHabits => 'Obiceiuri';

  @override
  String get navTabTitleInsights => 'Informații';

  @override
  String get navTabTitleJournal => 'Jurnal';

  @override
  String get navTabTitlePeople => 'Persoane';

  @override
  String get navTabTitleProjects => 'Proiecte';

  @override
  String get navTabTitleSettings => 'Setări';

  @override
  String get navTabTitleTasks => 'Sarcini';

  @override
  String get nestedAiResponsesLoadFailed =>
      'Rezultatele IA pentru această intrare nu s-au încărcat.';

  @override
  String get noDefaultLanguage => 'Fără limbă implicită';

  @override
  String get noTasksFound => 'Nu s-au găsit sarcini';

  @override
  String get noTasksToLink => 'Nu sunt sarcini disponibile pentru a fi legate';

  @override
  String get notificationBellEmptySemantics =>
      'Notificări, nicio alertă necitită';

  @override
  String get notificationBellTooltip => 'Notificări';

  @override
  String notificationBellUnseenSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de alerte necitite',
      few: '$count alerte necitite',
      one: '1 alertă necitită',
    );
    return 'Notificări, $_temp0';
  }

  @override
  String get notificationBellVoiceNotesSemantics =>
      'Notificări, note vocale în așteptare';

  @override
  String get notificationChannelRemindersDescription =>
      'Memento-uri pentru contact, memento-uri pentru obiceiuri și notificări de la Lotti.';

  @override
  String get notificationChannelRemindersName => 'Memento-uri';

  @override
  String get notificationInboxDismiss => 'Închideți notificarea';

  @override
  String get notificationInboxEmpty => 'Sunteți la zi.';

  @override
  String get notificationInboxError => 'Nu s-au putut încărca notificările.';

  @override
  String get notificationInboxTitle => 'Notificări';

  @override
  String get notificationSuggestionAttentionBodyFallback =>
      'Deschideți sarcina pentru a o revizui.';

  @override
  String notificationSuggestionAttentionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sugestii necesită atenția dvs.',
      few: '$count sugestii necesită atenția dvs.',
      one: '1 sugestie necesită atenția dvs.',
    );
    return '$_temp0';
  }

  @override
  String get nudgeBannerDismissForDay => 'Ascundeți pentru azi';

  @override
  String nudgeBannerDockPageLabel(int index, int count) {
    return 'Afișați bannerul $index din $count';
  }

  @override
  String get nudgeBannerRateLabel => 'Evaluați';

  @override
  String get nudgeBannerRateTooltip => 'Evaluați acest banner';

  @override
  String get nudgeBannerRatingSkip => 'Omiteți';

  @override
  String get nudgeBannerRatingTitle => 'Cum vi s-a părut acest banner?';

  @override
  String get nudgeBannerSnoozeEightHours => '8 ore';

  @override
  String get nudgeBannerSnoozeLabel => 'Amânați';

  @override
  String get nudgeBannerSnoozeOneHour => '1 oră';

  @override
  String get nudgeBannerSnoozePrompt => 'Când doriți să reapară?';

  @override
  String get nudgeBannerSnoozeSixHours => '6 ore';

  @override
  String get nudgeBannerSnoozeThreeHours => '3 ore';

  @override
  String get nudgeBannerSnoozeTitle => 'Amânați bannerul';

  @override
  String get onboardingApiKeyConnecting => 'Se conectează…';

  @override
  String get onboardingApiKeyEnterKeyHint =>
      'Introduceți o cheie validă pentru a continua.';

  @override
  String get onboardingApiKeyError =>
      'Conectarea a eșuat. Verificați cheia și încercați din nou.';

  @override
  String get onboardingApiKeyField => 'Cheie API';

  @override
  String get onboardingApiKeyGetKeyAt => 'Obțineți o cheie la';

  @override
  String get onboardingApiKeyHide => 'Ascundeți cheia';

  @override
  String get onboardingApiKeyInvalid =>
      'Cheia a fost respinsă. Verificați-o și lipiți-o din nou.';

  @override
  String get onboardingApiKeyLocalNote =>
      'Rulează pe dispozitiv – nu e nevoie de cheie.';

  @override
  String get onboardingApiKeyLocalTitle =>
      'Îl caut pe dispozitivul dumneavoastră.';

  @override
  String get onboardingApiKeyNoKeyHelp =>
      'Prima dată? Conectați-vă, creați o cheie API și lipiți-o — gratuit la început.';

  @override
  String get onboardingApiKeyProviderCaption => 'Furnizorul dumneavoastră';

  @override
  String get onboardingApiKeyReveal => 'Afișați cheia';

  @override
  String get onboardingApiKeyTitle => 'Introduceți cheia API';

  @override
  String onboardingApiKeyUnreachable(String providerName) {
    return 'Nu s-a putut contacta $providerName. Verificați cheia sau conexiunea și încercați din nou.';
  }

  @override
  String get onboardingApiKeyVerifiedText =>
      'Continuați, iar eu configurez totul.';

  @override
  String get onboardingApiKeyVerifiedTitle => 'Funcționează';

  @override
  String get onboardingApiKeyVerifying => 'Se verifică…';

  @override
  String get onboardingCaptureThinking =>
      'Vă transform cuvintele într-o sarcină…';

  @override
  String get onboardingCategoryAddOwn => 'Adăugați propria';

  @override
  String get onboardingCategoryContinue => 'Continuați';

  @override
  String get onboardingCategoryExplanation =>
      'Fiecare zonă a vieții are spațiul ei.';

  @override
  String get onboardingCategoryFamily => 'Familie';

  @override
  String get onboardingCategoryFitness => 'Fitness';

  @override
  String get onboardingCategoryFriends => 'Prieteni';

  @override
  String get onboardingCategoryPickOne =>
      'Alegeți cel puțin o zonă pentru a continua.';

  @override
  String get onboardingCategoryResolution => 'Luați o hotărâre';

  @override
  String get onboardingCategoryTitle => 'Unde să lucreze AI-ul dvs.?';

  @override
  String get onboardingCategoryWhy => 'De ce zone?';

  @override
  String onboardingCategoryWhyDetail(String provider) {
    return 'Fiecare zonă poate folosi propria AI. $provider va alimenta zonele alese aici — mai târziu puteți atribui AI diferite pentru zone diferite.';
  }

  @override
  String get onboardingCategoryWork => 'Muncă';

  @override
  String get onboardingCompanionGreeting => 'Bună, sunt Lotti.';

  @override
  String get onboardingCompanionOneKey =>
      'Spuneți-mi ce aveți în minte și o transform într-un plan. Am nevoie doar de o cheie.';

  @override
  String onboardingConnectContinueWith(String provider) {
    return 'Continuați cu $provider';
  }

  @override
  String get onboardingConnectGeminiName => 'Gemini';

  @override
  String get onboardingConnectGeminiTagline => 'Statele Unite';

  @override
  String get onboardingConnectGuide =>
      'Eu aș alege Mistral: cu această singură cheie pot gândi, transcrie ce spuneți și vă pot citi cu voce tare.';

  @override
  String get onboardingConnectHideOtherProviders =>
      'Ascundeți ceilalți furnizori';

  @override
  String get onboardingConnectKeyNote =>
      'O cheie este un fel de parolă pentru un serviciu de AI.';

  @override
  String get onboardingConnectMistralName => 'Mistral';

  @override
  String get onboardingConnectMistralPitch =>
      'O cheie pentru gândire, transcriere și voce · găzduit în UE';

  @override
  String get onboardingConnectMistralTagline => 'Uniunea Europeană';

  @override
  String get onboardingConnectNotSure =>
      'Mistral este opțiunea implicită recomandată.';

  @override
  String get onboardingConnectOllamaName => 'Ollama';

  @override
  String get onboardingConnectOneKeyTitle => 'O singură cheie este suficientă';

  @override
  String get onboardingConnectOpenAiName => 'OpenAI';

  @override
  String get onboardingConnectOtherProviders => 'Alți furnizori';

  @override
  String get onboardingConnectQwenName => 'Qwen';

  @override
  String get onboardingConnectQwenTagline => 'China';

  @override
  String get onboardingConnectRecommended => 'Recomandat';

  @override
  String get onboardingConnectTinyAsrTagline =>
      'Pe acest dispozitiv · voce în text';

  @override
  String get onboardingFirstTaskCreatedTitle => 'Prima dvs. sarcină este gata';

  @override
  String get onboardingFirstTaskTitle => 'Creați-vă prima sarcină';

  @override
  String get onboardingFirstWordsQuiet => 'Suntem conectați și vă pot ajuta.';

  @override
  String get onboardingFirstWordsVoiced => 'Gata, acum mă puteți și auzi!';

  @override
  String get onboardingMetricsActiveDays => 'Zile active';

  @override
  String get onboardingMetricsActiveDaysInFirstSeven =>
      'Zile active în primele 7 zile';

  @override
  String get onboardingMetricsBaselineCohort =>
      'Cohorta de referință (înainte de FTUE)';

  @override
  String get onboardingMetricsInstallFirstSeenUtc =>
      'Prima instalare detectată (UTC)';

  @override
  String get onboardingMetricsNo => 'nu';

  @override
  String get onboardingMetricsReachedRealAha =>
      'Momentul «aha» real a fost atins';

  @override
  String get onboardingMetricsYes => 'da';

  @override
  String get onboardingSpeechModelLanguage => 'Limba pe care o vorbiți';

  @override
  String get onboardingSpeechModelText =>
      'Cu TinyASR transcriu ce spuneți, pe acest dispozitiv și într-o singură limbă. Pentru tot ce mai fac cu AI, adăugați mai târziu un alt furnizor în Setări.';

  @override
  String get onboardingSpeechModelTitle => 'Fără cheie, doar o descărcare.';

  @override
  String onboardingStageProgress(int current, int total) {
    return 'Pasul $current din $total';
  }

  @override
  String get onboardingTaskGuideCreatedText =>
      'Așa funcționează fiecare sarcină. Puteți edita tot ce conține.';

  @override
  String get onboardingTaskGuideDismiss => 'Am înțeles';

  @override
  String get onboardingTaskGuideInviteText =>
      'Atingeți microfonul de mai jos și spuneți ce aveți de făcut. Vă transform cuvintele într-un titlu și în pași.';

  @override
  String get onboardingTaskGuideInviteTitle =>
      'Să creăm prima dumneavoastră sarcină';

  @override
  String get onboardingTaskGuideListeningText =>
      'Spuneți ce aveți de făcut, apoi opriți înregistrarea.';

  @override
  String get onboardingTaskGuideListeningTitle => 'Vă ascult';

  @override
  String get onboardingTaskGuideThinkingText =>
      'Titlul și sugestiile mele apar aici într-o clipă. Puteți, de asemenea, să introduceți chiar dumneavoastră un titlu.';

  @override
  String get onboardingWelcomeConnectButton => 'Alegeți creierul AI';

  @override
  String get onboardingWelcomeMessage =>
      'Conectați-vă creierul AI, rostiți un gând și urmăriți-l devenind o sarcină structurată.';

  @override
  String get onboardingWelcomeOneKeyButton => 'Începeți cu o singură cheie';

  @override
  String get onboardingWelcomeSettingsNote =>
      'Puteți schimba toate acestea mai târziu în Setări.';

  @override
  String get onboardingWelcomeSkipButton => 'Explorați mai întâi';

  @override
  String get onboardingWelcomeStepAreas => 'Alegeți-vă zonele';

  @override
  String get onboardingWelcomeStepAreasDetail =>
      'Fiecare parte a vieții are spațiul ei';

  @override
  String get onboardingWelcomeStepKey => 'Conectați o cheie';

  @override
  String get onboardingWelcomeStepKeyDetail =>
      'Ca să pot gândi, asculta și citi cu voce tare';

  @override
  String get onboardingWelcomeStepsCaption => 'Trei lucruri și ați intrat';

  @override
  String get onboardingWelcomeStepTaskDetail =>
      'Spuneți un lucru și priviți cum devine o sarcină';

  @override
  String get onboardingWelcomeTitle =>
      'Vorbiți. Lotti transformă totul într-un plan.';

  @override
  String get optionalCategoryLabel => 'Categorie (opțional)';

  @override
  String get outboxActionRemove => 'Eliminați';

  @override
  String get outboxActionRetry => 'Reîncercați';

  @override
  String get outboxFailedReassurance =>
      'Rămâne salvat pe acest dispozitiv – se va sincroniza după ce problema se rezolvă.';

  @override
  String get outboxFilterFailed => 'Eșuat';

  @override
  String get outboxFilterWaiting => 'În așteptare';

  @override
  String get outboxMonitorAttachmentLabel => 'Atașament';

  @override
  String get outboxMonitorDelete => 'șterge';

  @override
  String get outboxMonitorDeleteConfirmLabel => 'Ștergeți';

  @override
  String get outboxMonitorDeleteConfirmMessage =>
      'Sigur doriți să ștergeți acest element de sincronizare? Această acțiune nu poate fi anulată.';

  @override
  String get outboxMonitorDeleteFailed =>
      'Ștergerea a eșuat. Vă rugăm să încercați din nou.';

  @override
  String get outboxMonitorDeleteSuccess => 'Element șters';

  @override
  String get outboxMonitorEmptyDescription =>
      'Nu există elemente de sincronizare în această vizualizare.';

  @override
  String get outboxMonitorEmptyTitle => 'Căsuța de trimitere este goală';

  @override
  String get outboxMonitorFetchFailed =>
      'Coada de ieșire nu a putut fi încărcată. Trageți în jos pentru reîmprospătare și încercați din nou.';

  @override
  String get outboxMonitorLabelError => 'eroare';

  @override
  String get outboxMonitorLabelPending => 'în așteptare';

  @override
  String get outboxMonitorLabelSent => 'trimis';

  @override
  String get outboxMonitorLabelSuccess => 'succes';

  @override
  String get outboxMonitorNoAttachment => 'fără atașament';

  @override
  String get outboxMonitorPayloadSizeLabel => 'Dimensiune';

  @override
  String get outboxMonitorRetries => 'reîncercare';

  @override
  String get outboxMonitorRetriesLabel => 'Reîncercări';

  @override
  String get outboxMonitorRetry => 'reincercare';

  @override
  String get outboxMonitorRetryConfirmLabel => 'Reîncercați acum';

  @override
  String get outboxMonitorRetryConfirmMessage =>
      'Reîncercați acest element de sincronizare acum?';

  @override
  String get outboxMonitorRetryFailed =>
      'Reîncercarea a eșuat. Vă rugăm să încercați din nou.';

  @override
  String get outboxMonitorRetryQueued => 'Reîncercare programată';

  @override
  String get outboxMonitorSubjectLabel => 'Subiect';

  @override
  String get outboxMonitorVolumeChartTitle => 'Volum de sincronizare zilnic';

  @override
  String get outboxRemoveConfirmMessage =>
      'Această modificare nu a fost încă sincronizată. Dacă o eliminați aici, nu va ajunge pe celelalte dispozitive. Rămâne pe acest dispozitiv.';

  @override
  String get outboxRemoveConfirmTitle => 'Eliminați din coadă?';

  @override
  String get outboxRetryAll => 'Reîncercați tot';

  @override
  String get outboxShowDetails => 'Afișați detaliile tehnice';

  @override
  String get outboxStatusFailed => 'Nu s-a putut trimite';

  @override
  String get outboxStatusSending => 'Se trimite';

  @override
  String get outboxStatusSent => 'Trimis';

  @override
  String get outboxStatusWaiting => 'În așteptarea trimiterii';

  @override
  String outboxSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elemente nu au putut fi trimise',
      one: '1 element nu a putut fi trimis',
    );
    return '$_temp0';
  }

  @override
  String outboxSummaryOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elemente vor fi trimise la reconectare',
      one: '1 element va fi trimis la reconectare',
    );
    return '$_temp0';
  }

  @override
  String outboxSummarySending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se trimit $count elemente…',
      one: 'Se trimite 1 element…',
    );
    return '$_temp0';
  }

  @override
  String get outboxSummarySynced => 'Totul este sincronizat';

  @override
  String outboxSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elemente în așteptarea trimiterii',
      one: '1 element în așteptarea trimiterii',
    );
    return '$_temp0';
  }

  @override
  String outboxTriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Încercat de $count ori',
      one: 'Încercat o dată',
    );
    return '$_temp0';
  }

  @override
  String get panasCompletionText =>
      'Vă mulțumim că ați completat chestionarul PANAS!';

  @override
  String get panasCompletionTitle => 'Finalizat';

  @override
  String get panasEmotionActive => 'Activ(ă)';

  @override
  String get panasEmotionAfraid => 'Temător(oare)';

  @override
  String get panasEmotionAlert => 'Alert(ă)';

  @override
  String get panasEmotionAshamed => 'Rușinat(ă)';

  @override
  String get panasEmotionAttentive => 'Atent(ă)';

  @override
  String get panasEmotionDetermined => 'Hotărât(ă)';

  @override
  String get panasEmotionDistressed => 'Tulburat(ă)';

  @override
  String get panasEmotionEnthusiastic => 'Entuziast(ă)';

  @override
  String get panasEmotionExcited => 'Entuziasmat(ă)';

  @override
  String get panasEmotionGuilty => 'Vinovat(ă)';

  @override
  String get panasEmotionHostile => 'Ostil(ă)';

  @override
  String get panasEmotionInspired => 'Inspirat(ă)';

  @override
  String get panasEmotionInterested => 'Interesat(ă)';

  @override
  String get panasEmotionIrritable => 'Iritabil(ă)';

  @override
  String get panasEmotionJittery => 'Agitat(ă)';

  @override
  String get panasEmotionNervous => 'Nervos/Nervoasă';

  @override
  String get panasEmotionProud => 'Mândru(ă)';

  @override
  String get panasEmotionScared => 'Speriat(ă)';

  @override
  String get panasEmotionStrong => 'Puternic(ă)';

  @override
  String get panasEmotionUpset => 'Supărat(ă)';

  @override
  String get panasInstructionFootnote =>
      'Watson, D., Clark, L. A., & Tellegen, A. (1988). Development and validation of brief measures of positive and negative affect: The PANAS scales. Journal of Personality and Social Psychology, 54(6), 1063–1070.';

  @override
  String get panasInstructionText =>
      'Indicați în ce măsură vă simțiți astfel chiar acum, în acest moment.\n\n1—Deloc sau foarte puțin,\n2—Puțin,\n3—Moderat,\n4—Destul de mult,\n5—Extrem de mult';

  @override
  String get panasInstructionTitle =>
      'Scala afectelor pozitive și negative (PANAS; Watson et al., 1988)';

  @override
  String get panasScaleALittle => 'Puțin';

  @override
  String get panasScaleExtremely => 'Extrem de mult';

  @override
  String get panasScaleModerately => 'Moderat';

  @override
  String get panasScaleQuiteABit => 'Destul de mult';

  @override
  String get panasScaleVerySlightlyOrNotAtAll => 'Deloc sau foarte puțin';

  @override
  String get privateLabel => 'Privat';

  @override
  String get privateSwitchDescription =>
      'Vizibil doar când intrările private sunt afișate';

  @override
  String get projectActionAddTask => 'Adăugați o sarcină';

  @override
  String get projectActionArchive => 'Arhivați';

  @override
  String get projectActionDelete => 'Ștergeți';

  @override
  String get projectActionEdit => 'Editați proiectul';

  @override
  String get projectAgentNotProvisioned =>
      'Încă nu a fost configurat niciun agent de proiect pentru acest proiect.';

  @override
  String get projectAgentSectionTitle => 'Agent';

  @override
  String get projectArchiveSuccess => 'Proiect arhivat';

  @override
  String get projectBriefBlockedLabel => 'Blocată:';

  @override
  String projectBriefBlockedMore(int count) {
    return '+$count în plus';
  }

  @override
  String projectCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de proiecte',
      few: '$count proiecte',
      one: '$count proiect',
    );
    return '$_temp0';
  }

  @override
  String get projectCreateButton => 'Proiect nou';

  @override
  String get projectCreateTitle => 'Creare proiect';

  @override
  String get projectDeleteConfirmBody =>
      'Proiectul va fi eliminat. Sarcinile sale vor rămâne în jurnalul dvs.';

  @override
  String get projectDeleteConfirmTitle => 'Ștergeți acest proiect?';

  @override
  String get projectDeleteFailed =>
      'Proiectul nu a putut fi șters. Încercați din nou.';

  @override
  String get projectDeleteSuccess => 'Proiect șters';

  @override
  String get projectDetailTitle => 'Detalii proiect';

  @override
  String get projectErrorCreateFailed => 'Eroare la crearea proiectului.';

  @override
  String get projectErrorLoadFailed =>
      'Datele proiectului nu au putut fi încărcate.';

  @override
  String get projectErrorLoadProjects => 'Eroare la încărcarea proiectelor';

  @override
  String get projectErrorUpdateFailed =>
      'Proiectul nu a putut fi actualizat. Încercați din nou.';

  @override
  String get projectFilterLabel => 'Proiect';

  @override
  String get projectHealthBandAtRisk => 'Cu risc';

  @override
  String get projectHealthBandBlocked => 'Blocat';

  @override
  String get projectHealthBandOnTrack => 'Pe drumul bun';

  @override
  String get projectHealthBandSurviving => 'Se menține';

  @override
  String get projectHealthBandWatch => 'De urmărit';

  @override
  String projectHealthConfidence(int confidence) {
    return 'Încredere $confidence%';
  }

  @override
  String get projectHealthEmptyBody =>
      'Rulați agentul proiectului pentru a crea o evaluare din cea mai recentă activitate a proiectului și a sarcinilor.';

  @override
  String get projectHealthEmptyTitle => 'Încă nu există o evaluare a stării';

  @override
  String get projectHealthRunNow => 'Rulați raportul';

  @override
  String get projectHealthSectionTitle => 'Starea proiectului';

  @override
  String projectHealthSummary(int projectCount, int taskCount) {
    String _temp0 = intl.Intl.pluralLogic(
      projectCount,
      locale: localeName,
      other: '$projectCount de proiecte',
      few: '$projectCount proiecte',
      one: '$projectCount proiect',
    );
    String _temp1 = intl.Intl.pluralLogic(
      taskCount,
      locale: localeName,
      other: '$taskCount de sarcini',
      few: '$taskCount sarcini',
      one: '$taskCount sarcină',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get projectHealthTitle => 'Proiecte';

  @override
  String projectLinkedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sarcini asociate',
      few: '$count sarcini asociate',
      one: '$count sarcină asociată',
    );
    return '$_temp0';
  }

  @override
  String get projectManageTooltip => 'Gestionați proiectele';

  @override
  String get projectNeedsYourOkTitle => 'Necesită aprobarea dumneavoastră';

  @override
  String get projectNextStepAdded => 'Adăugat';

  @override
  String get projectNextStepCreateFailed =>
      'Sarcina nu a putut fi creată. Actualizați acum pentru a încărca lista curentă sau reîncercați.';

  @override
  String get projectNextStepCreating => 'Se creează sarcina…';

  @override
  String get projectNextStepDismiss => 'Respingeți';

  @override
  String get projectNextStepDismissed => 'Respins';

  @override
  String get projectNextStepDone => 'Finalizat';

  @override
  String get projectNextStepOpenTask => 'Deschideți sarcina';

  @override
  String get projectNextStepRetry => 'Reîncercați';

  @override
  String get projectNextStepsAddAll => 'Adăugați toate ca sarcini';

  @override
  String projectNextStepsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acum $count de zile',
      few: 'acum $count zile',
      one: 'acum 1 zi',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acum $count h',
      one: 'acum 1 h',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsAgoJustNow => 'chiar acum';

  @override
  String projectNextStepsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acum $count min',
      one: 'acum 1 min',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de adăugați',
      few: '$count adăugați',
      one: '1 adăugat',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDismissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de respinși',
      few: '$count respinși',
      one: '1 respins',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de finalizați',
      few: '$count finalizați',
      one: '1 finalizat',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsDismissAll => 'Respingeți toate';

  @override
  String get projectNextStepsEmpty => 'Nicio sugestie deschisă.';

  @override
  String get projectNextStepsHideHistory => 'Ascundeți istoricul';

  @override
  String projectNextStepsLastLooked(String ago) {
    return 'Ultima verificare $ago.';
  }

  @override
  String projectNextStepsLastRun(String summary, String ago) {
    return 'Ultima rulare: $summary · $ago';
  }

  @override
  String get projectNextStepsShowHistory => 'Afișați istoricul';

  @override
  String projectNextStepsShowMore(int count) {
    return 'Afișați încă $count';
  }

  @override
  String get projectNextStepsSwipeHint =>
      'Glisați un pas spre dreapta pentru a-l adăuga, spre stânga pentru a-l respinge.';

  @override
  String get projectNoProjects => 'Niciun proiect încă';

  @override
  String get projectNotFound => 'Proiectul nu a fost găsit';

  @override
  String projectPickerCreateLabel(String title) {
    return 'Creați proiectul „$title”';
  }

  @override
  String get projectPickerLabel => 'Proiect';

  @override
  String projectPickerOpenProject(String project) {
    return 'Deschideți $project';
  }

  @override
  String get projectPickerUnassigned => 'Fără proiect';

  @override
  String get projectPickerUpdateFailed =>
      'Proiectul sarcinii nu a putut fi schimbat. Verificați categoria și confidențialitatea, apoi încercați din nou.';

  @override
  String get projectProposalApply => 'Aplicați';

  @override
  String get projectProposalKeep => 'Păstrați așa';

  @override
  String get projectProposedTaskSubtitle =>
      'Sarcină pe care agentul vrea să o creeze';

  @override
  String get projectProposedTaskTag => 'Propusă';

  @override
  String get projectRecommendationsTitle => 'Urmează';

  @override
  String get projectRecommendationUpdateError =>
      'Recomandarea nu a putut fi actualizată. Vă rugăm să încercați din nou.';

  @override
  String get projectsClearFilters => 'Ștergeți filtrele';

  @override
  String get projectsEmptyBody =>
      'Creați un proiect pentru a reuni sarcinile asociate, progresul și informațiile agentului.';

  @override
  String get projectsEmptyCurrentBody =>
      'Proiectele finalizate și arhivate sunt ascunse. Comutați la Toate pentru a le revedea.';

  @override
  String get projectsEmptyCurrentTitle => 'Niciun proiect curent';

  @override
  String get projectsEmptyFilteredBody =>
      'Ajustați căutarea sau filtrele pentru a afișa din nou proiectele potrivite.';

  @override
  String get projectsEmptyFilteredTitle =>
      'Niciun proiect nu corespunde acestei vizualizări';

  @override
  String get projectsEmptyTitle => 'Începeți primul proiect';

  @override
  String get projectsFilterOnlyOutOfDate => 'Doar rezumatele neactualizate';

  @override
  String get projectsFilterStatusLabel => 'Stare:';

  @override
  String get projectsFilterTooltip => 'Filtrați proiectele';

  @override
  String get projectShowcaseAiReportTitle => 'Raport AI';

  @override
  String projectShowcaseBlockedLegend(int count) {
    return '$count blocate';
  }

  @override
  String projectShowcaseBlockedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sarcini blocate',
      few: '$count sarcini blocate',
      one: '$count sarcină blocată',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseCompletedLegend(int count) {
    return '$count finalizate';
  }

  @override
  String get projectShowcaseDescriptionTitle => 'Descriere';

  @override
  String projectShowcaseDueDate(String date) {
    return 'Termen $date';
  }

  @override
  String get projectShowcaseHealthScoreDescription =>
      'Acest scor se bazează pe viteza sarcinilor, blocaje și timpul rămas până la termen.';

  @override
  String get projectShowcaseHealthScoreTitle => 'Scor de sănătate';

  @override
  String get projectShowcaseNoResults =>
      'Niciun proiect nu corespunde căutării dvs.';

  @override
  String get projectShowcaseOneOnOneReviewsTab => 'Revizuiri 1:1';

  @override
  String get projectShowcaseOngoing => 'În curs';

  @override
  String get projectShowcaseProjectTasksTab => 'Sarcinile proiectului';

  @override
  String get projectShowcaseSearchHint => 'Căutați proiecte';

  @override
  String projectShowcaseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sesiuni',
      few: '$count sesiuni',
      one: '$count sesiune',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseTasksCompleted(int completed, int total) {
    return '$completed/$total sarcini finalizate';
  }

  @override
  String projectShowcaseUpdatedHoursAgo(int hours) {
    return 'Actualizat acum $hours ore ↻';
  }

  @override
  String projectShowcaseUpdatedMinutesAgo(int minutes) {
    return 'Actualizat acum $minutes min ↻';
  }

  @override
  String get projectShowcaseUsefulness => 'Utilitate';

  @override
  String get projectShowcaseViewBlocker => 'Vedeți blocajul';

  @override
  String get projectsInferenceProfileMissing => 'Profil de inferență lipsă';

  @override
  String get projectsInferenceProfileNone => 'Fără profil de inferență';

  @override
  String get projectsScopeAll => 'Toate';

  @override
  String get projectsScopeCurrent => 'Curente';

  @override
  String get projectsShowInferenceProfile => 'Afișați profilul de inferență';

  @override
  String get projectsSortActionable => 'Necesită atenție';

  @override
  String get projectsSortName => 'Nume';

  @override
  String get projectsSortRecent => 'Actualizate recent';

  @override
  String get projectsSortTargetDate => 'Data țintă';

  @override
  String get projectsSortTooltip => 'Sortați proiectele';

  @override
  String get projectStatusActive => 'Activ';

  @override
  String get projectStatusArchived => 'Arhivat';

  @override
  String get projectStatusChangeTitle => 'Schimbați starea';

  @override
  String get projectStatusCompleted => 'Finalizat';

  @override
  String get projectStatusMonitoring => 'Monitorizare';

  @override
  String get projectStatusOnHold => 'În așteptare';

  @override
  String get projectStatusOpen => 'Deschis';

  @override
  String get projectSummaryOutdated => 'Rezumatul este învechit.';

  @override
  String projectSummaryOutdatedScheduled(String date, String time) {
    return 'Rezumatul este învechit. Următoarea actualizare va fi pe $date la $time.';
  }

  @override
  String get projectsUnavailableCategory => 'Categorie indisponibilă';

  @override
  String get projectTargetDateLabel => 'Data țintă';

  @override
  String get projectTaskProgressNone => 'Nicio sarcină';

  @override
  String get projectTasksDoneInGroups =>
      'Păstrați sarcinile finalizate în grupurile lor';

  @override
  String get projectTasksDueLater => 'Mai târziu';

  @override
  String get projectTasksDueNone => 'Fără scadență';

  @override
  String get projectTasksDueOverdue => 'Restante';

  @override
  String get projectTasksDueThisWeek => 'Săptămâna aceasta';

  @override
  String get projectTasksGroupBy => 'Grupare după';

  @override
  String get projectTasksGroupByCreationMonth => 'Luna creării';

  @override
  String get projectTasksGroupByDueWindow => 'Scadență';

  @override
  String get projectTasksGroupByNone => 'Niciuna';

  @override
  String get projectTasksGroupByPriority => 'Prioritate';

  @override
  String get projectTasksGroupByStatus => 'Stare';

  @override
  String projectTasksGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sarcini',
      few: '$count sarcini',
      one: '1 sarcină',
    );
    return '$_temp0';
  }

  @override
  String get projectTasksGroupDone => 'Finalizat';

  @override
  String get projectTasksSortActionability => 'Necesită atenție';

  @override
  String get projectTasksSortAndGroup => 'Sortare și grupare';

  @override
  String get projectTasksSortBy => 'Sortare după';

  @override
  String get projectTasksSortCreated => 'Creare';

  @override
  String get projectTasksSortDueDate => 'Data scadenței';

  @override
  String get projectTasksSortEstimate => 'Estimare';

  @override
  String get projectTasksSortPriority => 'Prioritate';

  @override
  String get projectTasksSortRecentlyUpdated => 'Modificate recent';

  @override
  String get projectTasksSortTitle => 'Titlu';

  @override
  String get projectTimelineTitle => 'Cronologie';

  @override
  String projectTimeTracked(String duration) {
    return '$duration înregistrat';
  }

  @override
  String get projectTitleLabel => 'Titlu proiect';

  @override
  String get projectTitleRequired => 'Titlul proiectului nu poate fi gol';

  @override
  String get promptDefaultModelBadge => 'Implicit';

  @override
  String get promptGenerationCardTitle => 'Prompt de codare AI';

  @override
  String get promptGenerationCopiedSnackbar => 'Prompt copiat în clipboard';

  @override
  String get promptGenerationCopyButton => 'Copiați promptul';

  @override
  String get promptGenerationCopyTooltip => 'Copiați promptul în clipboard';

  @override
  String get promptGenerationExpandTooltip => 'Afișați promptul complet';

  @override
  String get promptGenerationFullPromptLabel => 'Prompt complet:';

  @override
  String get promptGenerationPlayTooltip => 'Citiți promptul cu voce tare';

  @override
  String get promptSelectionModalTitle => 'Selectați un prompt preconfigurat';

  @override
  String get provisionedSyncCopiedToClipboard => 'Copiat în clipboard';

  @override
  String get provisionedSyncDisconnect =>
      'Opriți sincronizarea pe acest dispozitiv';

  @override
  String get provisionedSyncDone => 'Conectat';

  @override
  String get provisionedSyncError => 'Codul nu a funcționat';

  @override
  String get provisionedSyncErrorConfigurationFailed =>
      'Ceva nu a mers bine la conectare. Încercați din nou; dacă eșuează în continuare, verificați dacă celălalt dispozitiv încă se sincronizează.';

  @override
  String get provisionedSyncErrorLoginFailed =>
      'Serverul nu a acceptat datele de autentificare din cod. Un cod nu mai funcționează după ce parola contului se schimbă — generați un cod nou pe celălalt dispozitiv sau reîncercați dacă doar conexiunea a căzut.';

  @override
  String get provisionedSyncErrorUntrusted =>
      'Acest cod nu este semnat de Lotti Sync, așa că nu a fost folosit și nimic nu s-a schimbat pe acest dispozitiv. Obțineți un cod nou din abonamentul dumneavoastră sau de pe unul dintre dispozitivele dumneavoastră.';

  @override
  String get provisionedSyncImportButton => 'Continuați';

  @override
  String get provisionedSyncImportHint => 'Lipiți aici codul de asociere';

  @override
  String get provisionedSyncImportTitle => 'Configurați sincronizarea';

  @override
  String get provisionedSyncJoiningRoom =>
      'Se configurează spațiul de stocare partajat…';

  @override
  String get provisionedSyncLoggingIn =>
      'Se conectează la contul dvs. de sincronizare…';

  @override
  String get provisionedSyncPasteClipboard => 'Lipiți din clipboard';

  @override
  String get provisionedSyncRetry => 'Reîncercați';

  @override
  String get provisionedSyncRotatingPassword =>
      'Se securizează acest dispozitiv…';

  @override
  String get provisionedSyncSubtitle => 'Asociați și gestionați dispozitivele';

  @override
  String get provisionedSyncSummaryHomeserver => 'Server de sincronizare';

  @override
  String get provisionedSyncSummaryUser => 'Cont de sincronizare';

  @override
  String get provisionedSyncTitle => 'Dispozitive';

  @override
  String get queryActionsAccept => 'Acceptați';

  @override
  String get queryActionsAcceptAll => 'Acceptați toate';

  @override
  String get queryActionsDismiss => 'Respingeți';

  @override
  String get queryActionsDismissAll => 'Respingeți toate';

  @override
  String get queryActionsIncomplete =>
      'Unele modificări nu au putut fi aplicate. Modificările deja aplicate nu se vor repeta când încercați din nou.';

  @override
  String get queryActionsReview => 'Modificări propuse';

  @override
  String queryActionsTarget(String target) {
    return 'Pentru: $target';
  }

  @override
  String get queryAllSources => 'Toate';

  @override
  String get queryArchiveChat => 'Arhivați conversația';

  @override
  String get queryArchiveConfirmation =>
      'Conversație arhivată. Concluziile rămân disponibile.';

  @override
  String get queryArchivedChats => 'Conversații arhivate';

  @override
  String get queryArchivedReadOnly =>
      'Această conversație este arhivată. Restabiliți-o pentru a continua.';

  @override
  String get queryAsk => 'Întrebați';

  @override
  String get queryAskCategory => 'Întrebați despre această categorie';

  @override
  String get queryAskProject => 'Întrebați despre acest proiect';

  @override
  String get queryAskTask => 'Întrebați despre această sarcină';

  @override
  String get queryAudioFailed =>
      'Fișierul audio nu a putut fi pregătit sau redat. Încercați din nou.';

  @override
  String queryAudioListen(String start, String end) {
    return 'Ascultați · $start–$end';
  }

  @override
  String get queryAudioMissingFile =>
      'Înregistrarea nu este încă disponibilă pe acest dispozitiv.';

  @override
  String get queryAudioNoMatch =>
      'Acest citat nu a putut fi asociat fără ambiguitate cu înregistrarea. Puteți deschide în continuare însemnarea completă.';

  @override
  String get queryAudioOpenRecording => 'Deschideți înregistrarea';

  @override
  String queryAudioPlaying(String start, String end) {
    return 'Se redă $start–$end';
  }

  @override
  String get queryAudioPrepare => 'Pregătiți fragmentul audio';

  @override
  String get queryAudioPreparing => 'Se pregătește redarea audio…';

  @override
  String get queryAudioReadAloud => 'Ascultați răspunsul';

  @override
  String get queryAudioReading => 'Se citește răspunsul cu voce tare';

  @override
  String get queryAudioRetry => 'Reîncercați redarea audio';

  @override
  String get queryAudioSetupDetails => 'Detalii de configurare';

  @override
  String get queryAudioSetupRequired =>
      'Fragmentele audio necesită un model de transcriere compatibil.';

  @override
  String get queryAudioStale =>
      'Înregistrarea s-a schimbat. Pregătiți din nou marcajele temporale.';

  @override
  String get queryAudioStop => 'Opriți redarea audio';

  @override
  String get queryAudioTimingUnavailable =>
      'Pentru a pregăti fragmente, selectați Melious Whisper sau un model de transcriere Mistral Voxtral compatibil în profilul de inferență al acestui agent. Adresa URL a furnizorului trebuie să utilizeze HTTPS.';

  @override
  String get queryAudioTooLarge =>
      'Puteți pregăti marcaje temporale pentru înregistrări de până la 25 MB. Alegeți o înregistrare mai mică.';

  @override
  String get queryAudioUploadNotice =>
      'Pregătirea marcajelor temporale trimite această înregistrare furnizorului de transcriere configurat pentru acest agent.';

  @override
  String get queryCategoryAgent => 'Agent de categorie';

  @override
  String get queryChats => 'Conversații';

  @override
  String queryChecked(int count) {
    return 'Surse verificate: $count';
  }

  @override
  String get queryCloseChat => 'Închideți conversația';

  @override
  String get queryCopied => 'Copiat';

  @override
  String get queryCopyQuote => 'Copiați citatul';

  @override
  String get queryCoverage => 'Ce s-a căutat';

  @override
  String get queryCoverageCategory => 'Această categorie';

  @override
  String get queryCoverageExcluded => 'Nu s-a căutat în alte categorii.';

  @override
  String get queryCoverageUnreadable =>
      'Nu exista text căutabil la redactarea acestui răspuns. Deschideți înregistrarea audio pentru a o verifica.';

  @override
  String get queryCoverageWider => 'Alte înregistrări din această categorie';

  @override
  String get queryDeleteChat => 'Ștergeți conversația';

  @override
  String get queryDeleteExplanation =>
      'Ștergeți această conversație? Alegeți ce se întâmplă cu concluziile partajate. Înregistrările sursă nu sunt afectate.';

  @override
  String get queryDeleteForget => 'Ștergeți și eliminați concluziile';

  @override
  String get queryDeleteKeep => 'Ștergeți și păstrați concluziile';

  @override
  String get queryDictated =>
      'Puteți edita transcrierea înainte de a trimite întrebarea. Este posibil ca sunetul să fi fost deja trimis furnizorului dvs. de transcriere.';

  @override
  String get queryDraftProvisional => 'Ciornă · încă neverificată';

  @override
  String get queryDraftRetracted =>
      'Ciorna răspunsului nu a putut fi verificată. Încercați din nou.';

  @override
  String get queryEarlierTextOmitted => '[Textul anterior nu este afișat]';

  @override
  String get queryEmptyBody =>
      'Întrebați despre decizii și activități anterioare. Răspunsurile disting rezumatele de pasajele exacte.';

  @override
  String get queryEmptyBodyTask =>
      'Întrebați despre această sarcină sau cereți să fie modificat ori scris ceva. Ce spuneți aici face parte din sarcină, ca o notiță.';

  @override
  String get queryExactStoredText => 'Textul exact salvat';

  @override
  String get queryExactText => 'Afișați textul exact';

  @override
  String get queryExampleDecision => 'Ce am convenit?';

  @override
  String get queryExampleMeeting => 'În ce ședință am discutat acest lucru?';

  @override
  String get queryExampleSuggestion => 'A fost o decizie sau o sugestie?';

  @override
  String get queryExpanding =>
      'Se verifică alte înregistrări din această categorie…';

  @override
  String get queryFailed => 'Căutarea nu s-a putut încheia. Reîncercați.';

  @override
  String get queryForgetConclusions => 'Uitați concluziile';

  @override
  String get queryHideExactText => 'Ascundeți textul exact';

  @override
  String get queryHideSurrounding => 'Ascundeți textul din jur';

  @override
  String get queryHomeOnly => 'Doar domeniul inițial';

  @override
  String get queryHomeScope => 'Domeniu inițial';

  @override
  String get queryIncomplete =>
      'Căutarea este incompletă. Lipsa dovezilor nu înseamnă că discuția nu a avut loc niciodată.';

  @override
  String get queryIncompleteShort => 'Unele surse nu au putut fi verificate.';

  @override
  String get queryInferenceUnavailable =>
      'Nu există o configurație AI utilizabilă. Configurați modelul agentului sau profilul implicit al categoriei, apoi reîncercați.';

  @override
  String get queryKeepConclusions => 'Păstrați concluziile';

  @override
  String get queryLaterTextOmitted => '[Textul ulterior nu este afișat]';

  @override
  String get queryMachineTranscript =>
      'Transcriere automată: formularea exactă salvată, neverificată cu sunetul.';

  @override
  String queryMemoryCount(int count) {
    return 'Concluzii disponibile din conversații anterioare: $count';
  }

  @override
  String queryMissingTranscripts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de înregistrări audio nu aveau text căutabil la redactarea acestui răspuns.',
      few:
          '$count înregistrări audio nu aveau text căutabil la redactarea acestui răspuns.',
      one: '1 înregistrare audio nu avea text căutabil la redactarea acestui răspuns.',
    );
    return '$_temp0';
  }

  @override
  String get queryNewChat => 'Conversație nouă';

  @override
  String get queryNoAgent =>
      'Acest domeniu necesită agentul său obișnuit. Reveniți la detalii pentru a-l atribui.';

  @override
  String get queryNotes => 'Note';

  @override
  String get queryOpenCurrentEntry => 'Deschideți înregistrarea actuală';

  @override
  String get queryOpenEntry => 'Deschideți înregistrarea';

  @override
  String get queryOriginalsHome =>
      'Consultă doar această sarcină și înregistrările legate direct de ea.';

  @override
  String get queryOtherProject => 'În afara domeniului inițial';

  @override
  String get queryPreparingAnswer => 'Se pregătește un răspuns…';

  @override
  String queryReachCategory(String category) {
    return 'Se caută în acest domeniu și în $category.';
  }

  @override
  String queryReachCategoryOnly(String category) {
    return 'Se caută în $category.';
  }

  @override
  String get queryReachHome =>
      'Se caută doar în acest domeniu și în înregistrările asociate.';

  @override
  String get queryReachUncategorized =>
      'Se caută doar în această sarcină și în înregistrările fără categorie legate direct de ea.';

  @override
  String get queryRecall => 'Acest răspuns a folosit concluzii salvate.';

  @override
  String get queryRecordings => 'Înregistrări audio';

  @override
  String get queryRecordingTranscript => 'Transcrierea înregistrării';

  @override
  String get queryRenameChat => 'Redenumiți conversația';

  @override
  String get queryRestoreChat => 'Restabiliți conversația';

  @override
  String querySavedConclusion(String date) {
    return 'Concluzie salvată la $date';
  }

  @override
  String get querySavedQuote =>
      'Acest citat salvat reflectă sursa din momentul redactării răspunsului.';

  @override
  String querySavedVersion(String version) {
    return 'Versiune salvată: $version';
  }

  @override
  String get querySavedVersionUnavailable =>
      'Data versiunii nu este disponibilă';

  @override
  String get querySearching => 'Se consultă informațiile disponibile…';

  @override
  String get querySearchScope => 'Domeniul de căutare și filtre';

  @override
  String querySourceAction(String action, String source) {
    return '$action: $source';
  }

  @override
  String get querySourceChanged => 'Sursa a fost modificată';

  @override
  String get querySourceDeleted => 'Sursă ștearsă';

  @override
  String get querySourceMoved => 'Sursă mutată în altă categorie';

  @override
  String get querySummaryBased => 'Bazat pe rezumate';

  @override
  String get querySummaryCoverage =>
      'Acest răspuns folosește rezumate ale sarcinilor sau proiectelor. Înregistrările originale nu au fost consultate.';

  @override
  String get querySummaryCurrent =>
      'Deschideți o sarcină sau un proiect pentru a consulta rezumatul actual. Este posibil să se fi schimbat de la acest răspuns.';

  @override
  String get querySummaryIncomplete =>
      'Unele informații lipsesc din rezumatele disponibile.';

  @override
  String get querySummaryOwners => 'Despre acest răspuns';

  @override
  String get querySurroundingLimit =>
      'Acesta este fragmentul salvat, care poate să nu includă întreaga discuție.';

  @override
  String get querySurroundingText => 'Afișați textul din jur';

  @override
  String get queryTranscribing =>
      'Se transcrie înregistrarea dvs. Este posibil ca furnizorul să fi primit deja sunetul.';

  @override
  String get queryUnavailable =>
      'Acest domeniu nu mai este disponibil cu setările dvs. actuale de vizibilitate.';

  @override
  String get queryUnread => 'Răspuns nou';

  @override
  String queryWelcomeCategory(String agentName) {
    return 'Întrebați agentul $agentName despre această categorie';
  }

  @override
  String queryWelcomeProject(String agentName) {
    return 'Întrebați agentul $agentName despre acest proiect';
  }

  @override
  String queryWelcomeTask(String agentName) {
    return 'Întrebați agentul $agentName despre această sarcină';
  }

  @override
  String get queryWriteItNow => 'Scrieți-l acum';

  @override
  String get queueCatchUpNowButton => 'Recuperați acum';

  @override
  String get queueCatchUpNowDone => 'Recuperare inițiată — coada se golește.';

  @override
  String queueCatchUpNowError(String reason) {
    return 'Recuperare eșuată: $reason';
  }

  @override
  String get queueDepthCardEmpty => 'Coadă goală — worker-ul este actualizat.';

  @override
  String get queueDepthCardLoading => 'Se citește adâncimea cozii…';

  @override
  String get queueDepthCardTitle => 'Coadă de intrare';

  @override
  String get queueFetchAllHistoryCancel => 'Anulați';

  @override
  String queueFetchAllHistoryCancelled(int events) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events de evenimente obținute',
      few: '$events evenimente obținute',
      one: '1 eveniment obținut',
      zero: 'niciun eveniment obținut',
    );
    return 'Anulat — $_temp0 până acum.';
  }

  @override
  String get queueFetchAllHistoryClose => 'Închideți';

  @override
  String get queueFetchAllHistoryDescription =>
      'Parcurge întregul istoric vizibil al camerei în coadă. Poate fi anulat oricând; o execuție ulterioară reia de unde s-a oprit paginarea.';

  @override
  String queueFetchAllHistoryDone(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages de pagini',
      few: '$pages pagini',
      one: '1 pagină',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages de pagini',
      few: '$pages pagini',
      one: '1 pagină',
    );
    String _temp2 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages de pagini',
      few: '$pages pagini',
      one: '1 pagină',
    );
    String _temp3 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events de evenimente obținute pe $_temp0.',
      few: '$events evenimente obținute pe $_temp1.',
      one: '1 eveniment obținut pe $_temp2.',
      zero: 'Niciun eveniment obținut.',
    );
    return '$_temp3';
  }

  @override
  String queueFetchAllHistoryError(String reason) {
    return 'Obținere oprită: $reason';
  }

  @override
  String get queueFetchAllHistoryErrorUnknown =>
      'Obținerea s-a oprit neașteptat.';

  @override
  String queueFetchAllHistoryProgress(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Pagina $pages  ·  $events de evenimente obținute',
      few: 'Pagina $pages  ·  $events evenimente obținute',
      one: 'Pagina $pages  ·  1 eveniment obținut',
    );
    return '$_temp0';
  }

  @override
  String get queueFetchAllHistoryTitle => 'Se obține istoricul';

  @override
  String queueSkippedBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de evenimente omise',
      few: '$count omise',
      one: '1 omis',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedCardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de evenimente de sincronizare pe care coada le-a abandonat. Apasă pe reîncearcă pentru o nouă încercare.',
      few:
          '$count evenimente de sincronizare pe care coada le-a abandonat. Apasă pe reîncearcă pentru o nouă încercare.',
      one: '1 eveniment de sincronizare pe care coada l-a abandonat. Apasă pe reîncearcă pentru o nouă încercare.',
    );
    return '$_temp0';
  }

  @override
  String get queueSkippedCardTitle => 'Evenimente omise';

  @override
  String get queueSkippedRetryAll => 'Reîncercați evenimentele omise';

  @override
  String queueSkippedRetryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de evenimente adăugate pentru reîncercare.',
      few: '$count evenimente adăugate pentru reîncercare.',
      one: '1 eveniment adăugat pentru reîncercare.',
      zero: 'Nu există evenimente omise.',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedRetryAllError(String reason) {
    return 'Reîncercarea a eșuat: $reason';
  }

  @override
  String get readAloudBack => 'Înapoi 15 secunde';

  @override
  String get readAloudContinue => 'Continuați citirea';

  @override
  String get readAloudFollow => 'Urmăriți textul';

  @override
  String get readAloudForward => 'Înainte 15 secunde';

  @override
  String readAloudListen(int minutes) {
    return 'Ascultați · aproximativ $minutes min';
  }

  @override
  String get readAloudPause => 'Întrerupeți citirea';

  @override
  String get readAloudPlayAgain => 'Redați din nou';

  @override
  String get readAloudPosition => 'Poziția citirii';

  @override
  String readAloudSpeed(String speed) {
    return 'Viteza de citire $speed×';
  }

  @override
  String recordingStripBackTo(String subject) {
    return 'Înapoi la $subject';
  }

  @override
  String get recordingStripPausedFor => 'În pauză';

  @override
  String get recordingStripPausedHere => 'În pauză aici';

  @override
  String get recordingStripRecordingFor => 'Înregistrare pentru';

  @override
  String get recordingStripRecordingHere => 'Înregistrare aici';

  @override
  String get recordingStripVoiceNote => 'Notă vocală';

  @override
  String get referenceImageContinue => 'Continuați';

  @override
  String referenceImageContinueWithCount(int count) {
    return 'Continuați ($count)';
  }

  @override
  String get referenceImageLoadError =>
      'Încărcarea imaginilor a eșuat. Vă rugăm să încercați din nou.';

  @override
  String referenceImageSelectionSubtitle(int maxImages) {
    return 'Alegeți până la $maxImages imagini pentru a ghida stilul vizual al IA';
  }

  @override
  String get referenceImageSelectionTitle => 'Selectați imagini de referință';

  @override
  String get referenceImageSkip => 'Săriți peste';

  @override
  String relationshipAboutShowAll(int count) {
    return 'Afișați tot ($count)';
  }

  @override
  String get relationshipAboutShowLess => 'Afișați mai puțin';

  @override
  String relationshipAboutTitle(String name) {
    return 'Despre $name';
  }

  @override
  String get relationshipActionCall => 'Apelați';

  @override
  String get relationshipActionEmail => 'E-mail';

  @override
  String get relationshipActionFailed =>
      'Nimic de pe acest dispozitiv nu poate deschide acest lucru';

  @override
  String get relationshipActionMessage => 'Mesaj';

  @override
  String get relationshipAddChannelButton => 'Adăugați o modalitate de contact';

  @override
  String get relationshipAddChannelFromContacts => 'sau din contacte';

  @override
  String relationshipAddNote(String name) {
    return 'Adăugați o notă despre $name';
  }

  @override
  String get relationshipAddPhotos => 'Adăugați fotografii';

  @override
  String relationshipAddToTimeline(String name) {
    return 'Adăugați în cronologia persoanei $name';
  }

  @override
  String get relationshipAgentFailedBody =>
      'Furnizorul a returnat o eroare înainte ca briefingul să fie scris. Check-in-urile dvs. sunt neschimbate.';

  @override
  String get relationshipAgentFailedNoModel =>
      'Nu este configurat niciun model pentru briefinguri. Alegeți unul sau adăugați unul în Setări AI.';

  @override
  String get relationshipAgentFailedPlain => 'Ultima rulare a eșuat';

  @override
  String relationshipAgentLastRunFailed(String time) {
    return 'Ultima rulare a eșuat · $time';
  }

  @override
  String relationshipAgentNoBriefingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Niciun briefing încă. „Actualizați acum“ scrie unul din cele $count de check-in-uri; nu vede niciodată telefonul sau e-mailul.',
      few:
          'Niciun briefing încă. „Actualizați acum“ scrie unul din cele $count check-in-uri; nu vede niciodată telefonul sau e-mailul.',
      one: 'Niciun briefing încă. „Actualizați acum“ scrie unul din check-in-ul dumneavoastră; nu vede niciodată telefonul sau e-mailul.',
      zero: 'Niciun briefing încă. „Actualizați acum“ scrie unul de îndată ce înregistrați un check-in; nu vede niciodată telefonul sau e-mailul.',
    );
    return '$_temp0';
  }

  @override
  String relationshipAgentNotEnrolledBody(String name) {
    return 'Activați memento-urile pentru $name pentru a primi un chat, un îndemn când a trecut ceva timp și un briefing.';
  }

  @override
  String get relationshipAgentPausedBody =>
      'Briefingurile sunt în pauză cât timp această persoană este inactivă sau arhivată.';

  @override
  String relationshipAgentSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de check-in-uri',
      few: '$count check-in-uri',
      one: '1 check-in',
    );
    return 'Surse: $_temp0 · canalele de contact nu sunt trimise niciodată';
  }

  @override
  String get relationshipAgentTryAgain => 'Încercați din nou';

  @override
  String get relationshipAgentWatching => 'Agentul urmărește';

  @override
  String relationshipAgentWatchingNextLook(String day) {
    return 'Agentul urmărește · următoarea verificare $day';
  }

  @override
  String get relationshipAgentWriting => 'Se scrie briefingul…';

  @override
  String relationshipBannerSemanticLabel(String personName) {
    return 'Banner de relație pentru $personName';
  }

  @override
  String get relationshipBirthdayAdd => 'Adăugați ziua de naștere';

  @override
  String get relationshipBirthdayLabel => 'Zi de naștere';

  @override
  String get relationshipBriefingRequestFailed =>
      'Rezumatul nu a putut fi solicitat.';

  @override
  String get relationshipBriefingTitle => 'Rezumat';

  @override
  String relationshipBringUpBefore(String day) {
    return 'De abordat înainte de $day';
  }

  @override
  String relationshipCadenceEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'La fiecare $days de zile',
      few: 'La fiecare $days zile',
      one: 'În fiecare zi',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCadenceFortnightly => 'La două săptămâni';

  @override
  String get relationshipCadenceMonthly => 'Lunar';

  @override
  String get relationshipCadenceOnTrack => 'la zi';

  @override
  String get relationshipCadencePromptLabel => 'Cât de des?';

  @override
  String get relationshipCadenceQuarterly => 'Trimestrial';

  @override
  String get relationshipCadenceWeekly => 'Săptămânal';

  @override
  String relationshipCallConfirmTitle(String name) {
    return 'Sunați persoana $name?';
  }

  @override
  String get relationshipCaptureCheckIn => 'Înregistrați ca check-in';

  @override
  String relationshipCaptureDue(String day) {
    return 'Scadent $day';
  }

  @override
  String relationshipCaptureFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adăugați $count de elemente',
      few: 'Adăugați $count elemente',
      one: 'Adăugați 1 element',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCaptureFileFailed =>
      'Unele elemente nu au putut fi adăugate. Sunt încă aici.';

  @override
  String get relationshipCaptureHeard => 'Iată ce am auzit';

  @override
  String get relationshipCaptureKeepVoiceNote => 'Păstrați ca notă vocală';

  @override
  String get relationshipCaptureKeptNoSorter =>
      'Salvată ca notă vocală, cu cuvintele ei. Niciun model nu o poate sorta.';

  @override
  String get relationshipCaptureKeptNothingToFile =>
      'Salvată ca notă vocală – nimic de adăugat separat.';

  @override
  String get relationshipCaptureKeptNoTranscriber =>
      'Salvată ca notă vocală. Încă nimic nu o poate transcrie.';

  @override
  String get relationshipCaptureKeptNoWords =>
      'Salvată ca notă vocală. Nu a trecut niciun cuvânt.';

  @override
  String get relationshipCaptureKeptSortFailed =>
      'Salvată ca notă vocală, cu cuvintele ei. Sortarea nu a reușit – încercați mai târziu cu Sortați pe rândul ei.';

  @override
  String get relationshipCaptureListening => 'Se ascultă…';

  @override
  String get relationshipCaptureMeeting => 'Planificați o întâlnire';

  @override
  String get relationshipCaptureNoDue => 'Fără termen';

  @override
  String get relationshipCaptureNote => 'Păstrați ca notă';

  @override
  String relationshipCaptureNotPlaced(String name) {
    return 'Înregistrarea este salvată în jurnalul dumneavoastră, dar nu a putut fi pusă pe cronologia lui $name.';
  }

  @override
  String get relationshipCaptureSorting => 'Se sortează ce ați spus…';

  @override
  String get relationshipCaptureTask => 'Adăugați o sarcină';

  @override
  String relationshipCaptureTitle(String name) {
    return 'Vorbiți despre $name';
  }

  @override
  String relationshipCaptureUnsortedTitle(String name) {
    return 'Sortați ce ați spus despre $name?';
  }

  @override
  String get relationshipChatAgentName => 'Agent de briefing';

  @override
  String get relationshipChatAgentSubtitle =>
      'Cunoaște check-in-urile dvs., nu canalele de contact';

  @override
  String relationshipChatAgentTitle(String name) {
    return '$name · agent de briefing';
  }

  @override
  String relationshipChatEmpty(String name) {
    return 'Începeți o conversație cu agentul de briefing despre $name.';
  }

  @override
  String relationshipChatPlaceholder(String name) {
    return 'Vorbiți cu agentul despre $name…';
  }

  @override
  String get relationshipChatTooltip => 'Discutați despre această persoană';

  @override
  String get relationshipChatUnavailable =>
      'Niciun agent încă — activați mai întâi memento-urile pentru această persoană.';

  @override
  String get relationshipCheckInAddComment => 'Adăugați un comentariu';

  @override
  String get relationshipCheckInAddPhoto => 'Fotografie';

  @override
  String relationshipCheckInCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de comentarii',
      few: '$count comentarii',
      one: '1 comentariu',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInEmpty =>
      'Nimic adăugat încă. Adăugați un comentariu, o înregistrare sau o fotografie.';

  @override
  String get relationshipCheckInGone => 'Acest check-in nu mai există.';

  @override
  String relationshipCheckInPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de fotografii',
      few: '$count fotografii',
      one: '1 fotografie',
    );
    return '$_temp0';
  }

  @override
  String relationshipCheckInRecordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de înregistrări',
      few: '$count înregistrări',
      one: '1 înregistrare',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInReminderBody =>
      'Un moment bun pentru a lua legătura.';

  @override
  String relationshipCheckInReminderTitle(String name) {
    return 'Luați legătura cu $name?';
  }

  @override
  String get relationshipCheckInsLabel => 'Înregistrări';

  @override
  String relationshipCheckInTitle(String name) {
    return 'Contact cu $name';
  }

  @override
  String relationshipCheckInVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de videoclipuri',
      few: '$count videoclipuri',
      one: '1 videoclip',
    );
    return '$_temp0';
  }

  @override
  String get relationshipContactLinked => 'Datele de contact au fost copiate';

  @override
  String get relationshipContactLinkFailed =>
      'Datele de contact nu au putut fi salvate';

  @override
  String get relationshipContactMissing =>
      'Acel contact nu se află pe acest dispozitiv';

  @override
  String get relationshipContactNoChanges => 'Nu este nimic nou de copiat';

  @override
  String relationshipCreateTask(String name) {
    return 'Adăugați o sarcină pentru $name';
  }

  @override
  String get relationshipCreateTitle => 'Adăugați o persoană';

  @override
  String relationshipDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile de întârziere',
      few: '$count zile de întârziere',
      one: '1 zi de întârziere',
    );
    return '$_temp0';
  }

  @override
  String get relationshipDeleteConfirmMessage =>
      'Se vor șterge și toate înregistrările asociate. Acțiunea nu poate fi anulată.';

  @override
  String relationshipDeleteConfirmTitle(String name) {
    return 'Ștergeți $name?';
  }

  @override
  String get relationshipDeleteMenuItem => 'Ștergeți persoana';

  @override
  String get relationshipDiscardChangesMessage =>
      'Renunțați la modificări? Nimic din ce ați introdus nu a fost salvat.';

  @override
  String relationshipDueDay(String day) {
    return 'Până $day';
  }

  @override
  String get relationshipDueToday => 'Scadent astăzi';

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
  String get relationshipEditTitle => 'Editați persoana';

  @override
  String get relationshipErrorCreateFailed =>
      'Persoana nu a putut fi salvată. Încercați din nou.';

  @override
  String get relationshipErrorDeleteFailed =>
      'Persoana nu a putut fi ștearsă. Încercați din nou.';

  @override
  String get relationshipErrorLinkTaskFailed =>
      'Sarcina nu a putut fi asociată. Încercați din nou.';

  @override
  String get relationshipErrorUpdateFailed =>
      'Modificările nu au putut fi salvate. Încercați din nou.';

  @override
  String get relationshipFormCategoryProfileHint =>
      'Dacă nu alegeți dvs. o configurație AI pentru agentul acestei persoane, acesta pregătește rezumatele cu profilul AI indicat de această categorie sau cu profilul dvs. implicit, dacă nu indică niciunul.';

  @override
  String get relationshipFormImportantBody =>
      'Activează un briefing, memento-uri și un chat. Notele din check-in-uri ajung la agent; canalele de contact niciodată.';

  @override
  String relationshipFormImportantBodyNamed(String name) {
    return 'Activează un briefing, memento-uri și un chat pentru $name. Notele din check-in-uri ajung la agent; canalele de contact niciodată.';
  }

  @override
  String get relationshipFormReachTitle => 'Cum îi contactați';

  @override
  String get relationshipFormWhoTitle => 'Cine';

  @override
  String get relationshipHealthNeedsAttention => 'Necesită atenție';

  @override
  String get relationshipHealthSteady => 'Stabilă';

  @override
  String get relationshipHealthStrained => 'Tensionată';

  @override
  String get relationshipHealthThriving => 'Înfloritoare';

  @override
  String get relationshipImportAction => 'Importați din contacte';

  @override
  String relationshipImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de persoane adăugate',
      few: '$count persoane adăugate',
      one: '1 persoană adăugată',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportConfirmButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Adăugați $count de persoane',
      few: 'Adăugați $count persoane',
      one: 'Adăugați 1 persoană',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportEmpty => 'Niciun contact pe acest dispozitiv';

  @override
  String get relationshipImportFailed =>
      'Nu a putut fi adăugată nicio persoană';

  @override
  String get relationshipImportGrantButton => 'Permiteți accesul';

  @override
  String get relationshipImportImportantBody =>
      'Briefinguri, memento-uri și un chat. Fără acestea, nimic nu pornește singur.';

  @override
  String get relationshipImportNoMatches =>
      'Niciun contact nu corespunde căutării dumneavoastră';

  @override
  String get relationshipImportOpenSettings => 'Deschideți setările';

  @override
  String get relationshipImportPermissionBody =>
      'Lotti vă citește contactele doar cât timp acest selector este deschis și copiază doar persoanele pe care le alegeți.';

  @override
  String get relationshipImportRetry => 'Încercați din nou';

  @override
  String relationshipImportReviewButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verificați $count',
      few: 'Verificați $count',
      one: 'Verificați 1',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportReviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de persoane selectate · datele de contact rămân pe acest dispozitiv',
      few:
          '$count persoane selectate · datele de contact rămân pe acest dispozitiv',
      one: '1 persoană selectată · datele de contact rămân pe acest dispozitiv',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportReviewTitle => 'Înainte de a le adăuga';

  @override
  String get relationshipImportSearchHint => 'Căutați contacte';

  @override
  String get relationshipImportSelectHint =>
      'Bifați persoanele pe care doriți să le adăugați. La pasul următor alegeți pentru cine doriți memento-uri.';

  @override
  String get relationshipImportSettingsBody =>
      'Accesul la contacte este dezactivat. Activați-l din setările sistemului pentru a importa persoane.';

  @override
  String get relationshipImportTitle => 'Adăugați persoane';

  @override
  String get relationshipImportUnsupported =>
      'Importul de contacte este disponibil pe telefoane și tablete. Adăugați aici datele de contact manual.';

  @override
  String get relationshipJustAdded => 'Adăugat recent';

  @override
  String get relationshipKnownTermsBody =>
      'Persoane, animale și locuri pe care le menționați în legătură cu această persoană, separate prin punct și virgulă. Check-in-urile dictate le scriu astfel.';

  @override
  String get relationshipKnownTermsHint => 'Sam; Luna; Lisabona';

  @override
  String get relationshipKnownTermsLabel => 'Nume care apar';

  @override
  String relationshipLastSpoke(String time) {
    return 'ultima discuție $time';
  }

  @override
  String get relationshipLinkContact => 'Asociați un contact';

  @override
  String get relationshipLinkedTasksLabel => 'Sarcini';

  @override
  String get relationshipLogCheckIn => 'Înregistrați un contact';

  @override
  String relationshipMeetingDefaultTitle(String name) {
    return 'Întâlnire cu $name';
  }

  @override
  String get relationshipMeetingSave => 'Planificați întâlnirea';

  @override
  String get relationshipMeetingSaveFailed =>
      'Întâlnirea nu a putut fi planificată.';

  @override
  String get relationshipMeetingStartsLabel => 'Începe';

  @override
  String relationshipMeetingStartsSemantics(String time) {
    return 'Începe: $time. Schimbați';
  }

  @override
  String get relationshipMeetingTitleLabel => 'Titlu';

  @override
  String get relationshipMoreActions => 'Mai multe acțiuni';

  @override
  String get relationshipNameLabel => 'Nume';

  @override
  String get relationshipNameRequired => 'Numele este obligatoriu';

  @override
  String relationshipNextDueOn(String day) {
    return 'Următoarea scadență $day';
  }

  @override
  String get relationshipNextMeetingLabel => 'Următoarea întâlnire';

  @override
  String relationshipNextTimeFromEarlier(String day) {
    return 'Din check-in-ul dvs. din $day';
  }

  @override
  String get relationshipNicknameLabel => 'Poreclă';

  @override
  String get relationshipNoteHint =>
      'Unde v-ați cunoscut, ce îi place, o idee de cadou…';

  @override
  String get relationshipNotEnrolled => 'Fără memento-uri';

  @override
  String get relationshipNotePin => 'Fixați la Despre';

  @override
  String get relationshipNoteSaveFailed => 'Nota nu a putut fi salvată.';

  @override
  String relationshipNoteSheetTitle(String name) {
    return 'Notă despre $name';
  }

  @override
  String get relationshipNotFound => 'Această persoană nu mai este urmărită.';

  @override
  String get relationshipPageLoadFailed =>
      'Pagina acestei persoane nu s-a încărcat.';

  @override
  String get relationshipPayAttentionTo => 'Fiți atent la';

  @override
  String get relationshipPhotoAddBanner => 'Adăugați un banner';

  @override
  String get relationshipPhotoAdjustCrop => 'Ajustați decuparea';

  @override
  String get relationshipPhotoBanner => 'Banner';

  @override
  String get relationshipPhotoCardTitle => 'Fotografie';

  @override
  String get relationshipPhotoChange => 'Schimbați';

  @override
  String get relationshipPhotoChoose => 'Alegeți din bibliotecă';

  @override
  String get relationshipPhotoDragToReposition =>
      'Trageți pentru a repoziționa';

  @override
  String get relationshipPhotoFace => 'Chip';

  @override
  String get relationshipPhotoPaste => 'Lipiți';

  @override
  String get relationshipPhotoPrivacy =>
      'Doar pe dispozitivele dvs. · agentul nu o vede niciodată';

  @override
  String get relationshipPhotoRemove => 'Eliminați fotografia';

  @override
  String get relationshipPhotoRemoveAction => 'Eliminați';

  @override
  String get relationshipPhotoSaveFailed => 'Fotografia nu a putut fi salvată';

  @override
  String get relationshipPhotoSectionIntro =>
      'Doar pe dispozitivele dvs. · agentul nu o vede niciodată · modificările se salvează imediat';

  @override
  String relationshipPhotoSheetTitle(String name) {
    return 'Fotografie – $name';
  }

  @override
  String get relationshipPickerSearchHint => 'Căutați persoane';

  @override
  String relationshipPlanMeeting(String name) {
    return 'Planificați o întâlnire cu $name';
  }

  @override
  String relationshipPostCallAskCall(String name) {
    return 'Ați reușit să vorbiți cu $name?';
  }

  @override
  String relationshipPostCallAskMessage(String name) {
    return 'Ați trimis un mesaj către $name?';
  }

  @override
  String get relationshipPostCallDismiss => 'Nu de data aceasta';

  @override
  String relationshipPostCallMeta(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'circa $minutes min',
      one: 'circa 1 min',
      zero: 'sub un minut',
    );
    return 'început la $time · $_temp0';
  }

  @override
  String get relationshipPostCallYes => 'Da, notați';

  @override
  String relationshipProposalAdded(String title) {
    return 'Adăugată → $title';
  }

  @override
  String relationshipProposalEvidence(String date) {
    return 'Din interacțiunea din $date';
  }

  @override
  String get relationshipProposalUndoFailed =>
      'Anularea nu a reușit. Este posibil ca sarcina să fi fost modificată.';

  @override
  String get relationshipReachPrivacy =>
      'Rămâne pe acest dispozitiv · niciodată partajat cu AI-ul';

  @override
  String get relationshipRelinkContact => 'Asociați alt contact';

  @override
  String get relationshipReminderPausedBody =>
      'Revine atunci, dacă nu înregistrați un contact înainte.';

  @override
  String relationshipReminderPausedTitle(String time) {
    return 'Memento întrerupt până la $time';
  }

  @override
  String get relationshipReminderSnoozeLonger => 'Amânați mai mult';

  @override
  String get relationshipRemindersOfferTitle => 'Mementouri și briefinguri';

  @override
  String relationshipRemindersPillSemantics(String cadence) {
    return 'Memento-uri: $cadence. Atingeți pentru a schimba.';
  }

  @override
  String get relationshipRemindersSheetTitle => 'Memento-uri';

  @override
  String get relationshipRemindersSwitchLabel =>
      'Amintiți-mi să păstrez legătura';

  @override
  String get relationshipsEmptyHint =>
      'Notați un rând după ce ați vorbit. Lotti vă arată cu cine nu ați mai vorbit de ceva vreme și, dacă doriți, vă amintește.';

  @override
  String get relationshipsEmptyState =>
      'Adăugați persoanele de care doriți să rămâneți aproape.';

  @override
  String get relationshipsGroupDue => 'Scadente';

  @override
  String get relationshipsLoadFailed =>
      'Persoanele dumneavoastră nu s-au încărcat.';

  @override
  String get relationshipSortThis => 'Sortați';

  @override
  String get relationshipsPageTitle => 'Persoane';

  @override
  String relationshipsSearchNoMatch(String query) {
    return 'Nicio persoană nu se potrivește cu „$query”';
  }

  @override
  String get relationshipsSelectPersonHint =>
      'Selectați o persoană pentru a-i vedea pagina.';

  @override
  String get relationshipsSummaryDueNow => 'Scadente acum';

  @override
  String relationshipsSummaryEnrolled(int count) {
    return '/ $count cu memento-uri';
  }

  @override
  String relationshipsSummaryNextDue(String name, String day) {
    return 'Urmează: $name · $day';
  }

  @override
  String get relationshipsSummaryNextDueCaption => 'Următoarea';

  @override
  String get relationshipsSummaryNoneDue => 'Nimeni nu este scadent';

  @override
  String relationshipsSummaryNotEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de persoane fără memento-uri',
      few: '$count persoane fără memento-uri',
      one: '1 persoană fără memento-uri',
    );
    return '$_temp0';
  }

  @override
  String get relationshipStatusActive => 'Activă';

  @override
  String get relationshipStatusArchived => 'Arhivată';

  @override
  String get relationshipStatusDormant => 'Inactivă';

  @override
  String get relationshipStatusFieldLabel => 'Stare';

  @override
  String relationshipStatusLineAdded(String cadence) {
    return 'Adăugat acum · $cadence';
  }

  @override
  String relationshipStatusLineAddedFirstDue(String cadence, String day) {
    return 'Adăugat acum · $cadence · prima scadență $day';
  }

  @override
  String get relationshipStatusLineAddedNoCadence => 'Adăugat acum';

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
    return 'Nimic aici încă. Vorbiți după ce discutați cu $name sau adăugați o notă, o sarcină sau fotografii.';
  }

  @override
  String get relationshipTimelineFilterAll => 'Toate';

  @override
  String get relationshipTimelineFilterEmpty =>
      'Încă nu există nimic pentru acest filtru.';

  @override
  String get relationshipTimelineFilterMeetings => 'Evenimente';

  @override
  String get relationshipTimelineFilterNotes => 'Note';

  @override
  String get relationshipTimelineFilterPhotos => 'Fotografii';

  @override
  String get relationshipTimelineMeeting => 'Eveniment';

  @override
  String get relationshipTimelineMeetingCalledOff => 'Anulat';

  @override
  String get relationshipTimelineNote => 'Notă';

  @override
  String relationshipTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get relationshipTimelineShowAll => 'Afișați tot';

  @override
  String get relationshipTimelineTask => 'Sarcină';

  @override
  String relationshipTimelineTaskDoneAt(String time) {
    return 'Finalizată $time';
  }

  @override
  String relationshipTimelineTaskOverdue(String day) {
    return 'Întârziată din $day';
  }

  @override
  String get relationshipTimelineThisWeek => 'Săptămâna aceasta';

  @override
  String get relationshipTimelineTitle => 'Cronologie';

  @override
  String get relationshipTimelineToday => 'Astăzi';

  @override
  String get relationshipTimelineUpcoming => 'Urmează';

  @override
  String get relationshipTimelineVoiceNote => 'Notă vocală';

  @override
  String get relationshipTimestampToday => 'Azi';

  @override
  String get relationshipTimestampYesterday => 'Ieri';

  @override
  String get relationshipTryAgain => 'Încercați din nou';

  @override
  String get relationshipTurnOnReminders => 'Activați mementourile';

  @override
  String get relationshipTurnRemindersOff => 'Dezactivați memento-urile';

  @override
  String get relationshipUpdateFromContact => 'Actualizați din contact';

  @override
  String get reportTodoAddFailed =>
      'Nu s-a putut adăuga în lista de verificare';

  @override
  String get reportTodoAddToChecklist => 'Adăugați în lista de verificare';

  @override
  String get reportTodoOnChecklist => 'Este deja în lista de verificare';

  @override
  String get researchPromptGenerationCardTitle => 'Prompt de cercetare';

  @override
  String get saveButton => 'Salvați';

  @override
  String get saveButtonLabel => 'Salvați';

  @override
  String get saveFailedRetry =>
      'Nu s-a salvat — vă rugăm să încercați din nou.';

  @override
  String get saveLabel => 'Salvați';

  @override
  String get saveShortcutTooltip => 'Salvare — Ctrl+S (⌘S pe Mac)';

  @override
  String get saveSuccessful => 'Salvat cu succes';

  @override
  String get searchHint => 'Căutare...';

  @override
  String get searchRelatedByMeaningSection => 'Înrudite ca sens';

  @override
  String get searchTasksHint => 'Căutați sarcini…';

  @override
  String get selectButton => 'Selectați';

  @override
  String get selectColor => 'Alegeți o culoare';

  @override
  String get selectLanguage => 'Selectați limba';

  @override
  String get sessionRatingCardLabel => 'Evaluare sesiune';

  @override
  String get sessionRatingChallengeJustRight => 'Exact potrivit';

  @override
  String get sessionRatingChallengeTooEasy => 'Prea ușor';

  @override
  String get sessionRatingChallengeTooHard => 'Prea provocator';

  @override
  String get sessionRatingDifficultyLabel => 'Această muncă a fost...';

  @override
  String get sessionRatingEditButton => 'Editați evaluarea';

  @override
  String get sessionRatingEnergyQuestion => 'Cât de energizat v-ați simțit?';

  @override
  String get sessionRatingFocusQuestion => 'Cât de concentrat ați fost?';

  @override
  String get sessionRatingNoteHint => 'Notă scurtă (opțional)';

  @override
  String get sessionRatingProductivityQuestion =>
      'Cât de productivă a fost această sesiune?';

  @override
  String get sessionRatingRateAction => 'Evaluează sesiunea';

  @override
  String get sessionRatingSaveButton => 'Salvați';

  @override
  String get sessionRatingSaveError =>
      'Nu s-a putut salva evaluarea. Vă rugăm să încercați din nou.';

  @override
  String get sessionRatingSkipButton => 'Omiteți';

  @override
  String get sessionRatingTitle => 'Evaluează această sesiune';

  @override
  String get sessionRatingViewAction => 'Vedeți evaluarea';

  @override
  String get settingsAboutAppInformation => 'Informații aplicație';

  @override
  String get settingsAboutAppTagline => 'Jurnalul dvs. personal';

  @override
  String get settingsAboutBuildType => 'Tip build';

  @override
  String get settingsAboutDailyOsPersonalizationTitle =>
      'Personalizare Daily OS';

  @override
  String get settingsAboutDailyOsUserNameHelper =>
      'Folosit pentru salutul Daily OS și sincronizat pe dispozitivele dvs.';

  @override
  String get settingsAboutDailyOsUserNameLabel => 'Numele dvs.';

  @override
  String get settingsAboutJournalEntries => 'Intrări jurnal';

  @override
  String get settingsAboutPlatform => 'Platformă';

  @override
  String get settingsAboutTitle => 'Despre Lotti';

  @override
  String get settingsAboutVersion => 'Versiune';

  @override
  String get settingsAboutYourData => 'Datele dvs.';

  @override
  String get settingsAdvancedAboutSubtitle =>
      'Aflați mai multe despre aplicația Lotti';

  @override
  String get settingsAdvancedHealthImportSubtitle =>
      'Importați date legate de sănătate din surse externe';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Efectuați sarcini de întreținere pentru a optimiza performanța aplicației';

  @override
  String get settingsAdvancedManualLanguageSubtitle =>
      'Alegeți limba în care se deschide manualul Lotti';

  @override
  String get settingsAdvancedOutboxSubtitle =>
      'Vizualizați și gestionați elementele care așteaptă sincronizarea';

  @override
  String get settingsAdvancedSubtitle => 'Setări avansate și întreținere';

  @override
  String get settingsAdvancedTitle => 'Setări avansate';

  @override
  String get settingsAgentsInstancesSubtitle => 'Agenți în execuție';

  @override
  String get settingsAgentsPendingWakesSubtitle =>
      'Cronometre de trezire programate';

  @override
  String get settingsAgentsSoulsSubtitle =>
      'Personalități durabile ale agenților';

  @override
  String get settingsAgentsTemplatesSubtitle => 'Șabloane de agenți partajate';

  @override
  String get settingsAiModelsSubtitle => 'Modele și capabilități per furnizor';

  @override
  String get settingsAiModelsTitle => 'Modele';

  @override
  String get settingsAiProfilesSubtitle => 'Furnizori și modele';

  @override
  String get settingsAiProfilesTitle => 'Profiluri de inferență';

  @override
  String get settingsAiProvidersSubtitle => 'Furnizori AI conectați și chei';

  @override
  String get settingsAiProvidersTitle => 'Furnizori';

  @override
  String get settingsAiSkillsSubtitle => 'Cum scrie agentul documentele';

  @override
  String get settingsAiSubtitle =>
      'Configurați furnizorii AI, modelele și prompturile';

  @override
  String get settingsAiTitle => 'Setări AI';

  @override
  String get settingsAiUsageSubtitle =>
      'Costul, energia și CO₂e ale apelurilor AI';

  @override
  String get settingsAiUsageTitle => 'Utilizare și impact';

  @override
  String get settingsBeamPageEditModelTitle => 'Editare model';

  @override
  String get settingsBeamPageEditProfileTitle => 'Editare profil';

  @override
  String get settingsCategoriesCreateTitle => 'Creare categorie';

  @override
  String get settingsCategoriesDetailsLabel => 'Editare categorie';

  @override
  String get settingsCategoriesEmptyState => 'Nicio categorie încă';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Creați o categorie pentru a organiza intrările dvs.';

  @override
  String get settingsCategoriesErrorLoading =>
      'Eroare la încărcarea categoriilor';

  @override
  String get settingsCategoriesNameLabel => 'Numele categoriei';

  @override
  String settingsCategoriesNoMatchQuery(String query) {
    return 'Nicio categorie nu corespunde cu \"$query\"';
  }

  @override
  String get settingsCategoriesSearchHint => 'Căutați categorii…';

  @override
  String get settingsCategoriesSubtitle => 'Categorii cu setări AI';

  @override
  String settingsCategoriesTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sarcini',
      few: '$count sarcini',
      one: '$count sarcină',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTitle => 'Categorii';

  @override
  String get settingsCelebrationsChecklistDescription =>
      'Un efect și scântei când bifați un element';

  @override
  String get settingsCelebrationsChecklistTitle => 'Elemente din listă';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Personalizați';

  @override
  String get settingsCelebrationsCustomizeTooltip => 'Personalizați acest stil';

  @override
  String get settingsCelebrationsEnabledDescription =>
      'Comutatorul principal pentru efectele de finalizare. Dezactivat, ascunde toate animațiile; vibrațiile au propriul comutator.';

  @override
  String get settingsCelebrationsEnabledTitle => 'Animații de finalizare';

  @override
  String get settingsCelebrationsGroupLook => 'Aspect';

  @override
  String get settingsCelebrationsGroupMotion => 'Mișcare';

  @override
  String get settingsCelebrationsGroupShape => 'Formă';

  @override
  String get settingsCelebrationsHabitsDescription =>
      'Strălucire și scântei când finalizați un obicei';

  @override
  String get settingsCelebrationsHabitsTitle => 'Obiceiuri';

  @override
  String get settingsCelebrationsHapticsDescription =>
      'O scurtă vibrație când terminați ceva, independentă de animație.';

  @override
  String get settingsCelebrationsHapticsTitle => 'Vibrații la finalizare';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Spațiu central';

  @override
  String get settingsCelebrationsKnobCount => 'Particule';

  @override
  String get settingsCelebrationsKnobDescClearCenter =>
      'Spațiu liber în centru';

  @override
  String get settingsCelebrationsKnobDescCount => 'Câte particule ies';

  @override
  String get settingsCelebrationsKnobDescFallout => 'Cât de mult cad scânteile';

  @override
  String get settingsCelebrationsKnobDescFanSpread => 'Lățimea evantaiului';

  @override
  String get settingsCelebrationsKnobDescGlow => 'Intensitatea strălucirii';

  @override
  String get settingsCelebrationsKnobDescGravity => 'Cât de repede cad';

  @override
  String get settingsCelebrationsKnobDescHalo => 'Intensitatea haloului';

  @override
  String get settingsCelebrationsKnobDescInnerRing =>
      'Mărimea inelului interior';

  @override
  String get settingsCelebrationsKnobDescLaunch =>
      'Întârzierea înainte de explozie';

  @override
  String get settingsCelebrationsKnobDescPop => 'Când se sparg';

  @override
  String get settingsCelebrationsKnobDescReach => 'Cât de departe ajung';

  @override
  String get settingsCelebrationsKnobDescRise => 'Cât de sus se ridică';

  @override
  String get settingsCelebrationsKnobDescSize =>
      'Cât de mare e fiecare particulă';

  @override
  String get settingsCelebrationsKnobDescSpeedSpread => 'Variația vitezei';

  @override
  String get settingsCelebrationsKnobDescSpin => 'Cât de repede se rotesc';

  @override
  String get settingsCelebrationsKnobDescSpread => 'Lățimea jetului';

  @override
  String get settingsCelebrationsKnobDescSway => 'Cât de mult se leagănă';

  @override
  String get settingsCelebrationsKnobDescSwell => 'Cât de mult cresc';

  @override
  String get settingsCelebrationsKnobDescTrail => 'Lungimea dârei';

  @override
  String get settingsCelebrationsKnobDescTwinkle => 'Cât de mult pâlpâie';

  @override
  String get settingsCelebrationsKnobDescUpward => 'Cât de puternic se ridică';

  @override
  String get settingsCelebrationsKnobDescWobble => 'Cât de mult se clatină';

  @override
  String get settingsCelebrationsKnobFallout => 'Cădere';

  @override
  String get settingsCelebrationsKnobFanSpread => 'Deschiderea evantaiului';

  @override
  String get settingsCelebrationsKnobGlow => 'Strălucire';

  @override
  String get settingsCelebrationsKnobGravity => 'Gravitație';

  @override
  String get settingsCelebrationsKnobHalo => 'Halou';

  @override
  String get settingsCelebrationsKnobInnerRing => 'Inel interior';

  @override
  String get settingsCelebrationsKnobLaunch => 'Timp de lansare';

  @override
  String get settingsCelebrationsKnobPop => 'Punct de spargere';

  @override
  String get settingsCelebrationsKnobReach => 'Rază';

  @override
  String get settingsCelebrationsKnobRise => 'Înălțime de ridicare';

  @override
  String get settingsCelebrationsKnobSize => 'Dimensiune';

  @override
  String get settingsCelebrationsKnobSpeedSpread => 'Variația vitezei';

  @override
  String get settingsCelebrationsKnobSpin => 'Rotire';

  @override
  String get settingsCelebrationsKnobSpread => 'Unghi de dispersie';

  @override
  String get settingsCelebrationsKnobSway => 'Legănare';

  @override
  String get settingsCelebrationsKnobSwell => 'Umflare';

  @override
  String get settingsCelebrationsKnobTrail => 'Lungimea dârei';

  @override
  String get settingsCelebrationsKnobTwinkle => 'Sclipire';

  @override
  String get settingsCelebrationsKnobUpward => 'Ridicare';

  @override
  String get settingsCelebrationsKnobWobble => 'Tremurat';

  @override
  String get settingsCelebrationsPlaygroundHint =>
      'Atingeți rândul evidențiat pentru previzualizare';

  @override
  String get settingsCelebrationsPlaygroundLiveNote =>
      'Modificările se salvează și se aplică peste tot instantaneu';

  @override
  String get settingsCelebrationsPreviewChecklistItem => 'Bifați-mă';

  @override
  String get settingsCelebrationsPreviewDescription =>
      'Atingeți un control pentru a reda stilul ales.';

  @override
  String get settingsCelebrationsPreviewDone => 'Gata';

  @override
  String get settingsCelebrationsPreviewHabit => 'Obicei';

  @override
  String get settingsCelebrationsPreviewSample1 => 'Plimbare de dimineață';

  @override
  String get settingsCelebrationsPreviewSample2 => 'Termină raportul';

  @override
  String get settingsCelebrationsPreviewSample3 => 'Udă plantele';

  @override
  String get settingsCelebrationsPreviewTitle => 'Încercați';

  @override
  String get settingsCelebrationsReplay => 'Reia';

  @override
  String get settingsCelebrationsResetToast =>
      'Stil resetat la valorile implicite';

  @override
  String get settingsCelebrationsResetToDefault =>
      'Resetați la valorile implicite';

  @override
  String get settingsCelebrationsResetUndo => 'Anulați';

  @override
  String get settingsCelebrationsSectionDescription =>
      'O mică festivitate când finalizați ceva. Dacă dezactivați una, finalizarea și vibrația rămân — doar animația este omisă.';

  @override
  String get settingsCelebrationsSectionTitle => 'Celebrări la finalizare';

  @override
  String get settingsCelebrationsStyleDescription =>
      'Atingeți un card pentru a previzualiza un stil și a-l alege.';

  @override
  String get settingsCelebrationsStyleTitle => 'Stil';

  @override
  String get settingsCelebrationsSubtitle => 'Celebrări la finalizare';

  @override
  String get settingsCelebrationsTasksDescription =>
      'Strălucire și scântei când mutați o sarcină la Finalizat';

  @override
  String get settingsCelebrationsTasksTitle => 'Sarcini';

  @override
  String get settingsCelebrationsTitle => 'Animații';

  @override
  String get settingsCelebrationsVariantBubbles => 'Bule';

  @override
  String get settingsCelebrationsVariantCombine => 'Combinați două stiluri';

  @override
  String get settingsCelebrationsVariantCombineDescription =>
      'Două stiluri aleatorii suprapuse de fiecare dată';

  @override
  String get settingsCelebrationsVariantConfetti => 'Confeti';

  @override
  String get settingsCelebrationsVariantEmbers => 'Jar';

  @override
  String get settingsCelebrationsVariantFireworks => 'Artificii';

  @override
  String get settingsCelebrationsVariantRandom => 'Aleatoriu';

  @override
  String get settingsCelebrationsVariantRandomDescription =>
      'Un stil diferit de fiecare dată';

  @override
  String get settingsCelebrationsVariantSparks => 'Scântei';

  @override
  String get settingsCompanionSubtitle => 'Aspect, voce și personalitate';

  @override
  String get settingsCompanionTitle => 'Însoțitor';

  @override
  String get settingsConflictsTitle => 'Conflicte de sincronizare';

  @override
  String get settingsDashboardDetailsLabel => 'Editare panou de bord';

  @override
  String get settingsDashboardSaveLabel => 'Salvați';

  @override
  String get settingsDashboardsCreateTitle => 'Creare panou de bord';

  @override
  String get settingsDashboardsEmptyState => 'Niciun panou de bord încă';

  @override
  String get settingsDashboardsEmptyStateHint =>
      'Apăsați butonul + pentru a crea primul panou de bord.';

  @override
  String get settingsDashboardsErrorLoading =>
      'Eroare la încărcarea panourilor de bord';

  @override
  String settingsDashboardsNoMatchQuery(String query) {
    return 'Niciun panou de bord nu corespunde cu \"$query\"';
  }

  @override
  String get settingsDashboardsSearchHint => 'Căutați panouri de bord…';

  @override
  String get settingsDashboardsSubtitle =>
      'Personalizați vizualizările tabloului de bord';

  @override
  String get settingsDashboardsTitle => 'Panouri de bord';

  @override
  String settingsDefinitionCreatedAt(String timestamp) {
    return 'Data creării: $timestamp';
  }

  @override
  String get settingsDefinitionsSubtitle =>
      'Obiceiuri, categorii, etichete, panouri și unități măsurabile';

  @override
  String get settingsDefinitionsTitle => 'Definiții';

  @override
  String settingsDefinitionUpdatedAt(String timestamp) {
    return 'Ultima modificare: $timestamp';
  }

  @override
  String get settingsFlagsEmptySearch =>
      'Niciun marcaj nu corespunde căutării dvs.';

  @override
  String get settingsFlagsEmptySearchSectionsHint =>
      'Căutați Obiceiuri, Proiecte sau Daily OS? Le găsiți în Setări → Secțiuni.';

  @override
  String get settingsFlagsGroupAdvanced => 'AVANSAT ȘI EXPERIMENTAL';

  @override
  String get settingsFlagsGroupPreferences => 'PREFERINȚE';

  @override
  String get settingsFlagsSearchHint => 'Căutați marcaje';

  @override
  String get settingsFlagsSubtitle => 'Configurați indicatoarele și opțiunile';

  @override
  String get settingsFlagsTitle => 'Indicatori de configurare';

  @override
  String get settingsGitHubSubtitle =>
      'Tokenul dvs. pentru legarea pull request-urilor de sarcini';

  @override
  String get settingsGitHubTitle => 'GitHub';

  @override
  String get settingsHabitsCreateTitle => 'Creare obicei';

  @override
  String get settingsHabitsDeleteTooltip => 'Ștergeți obiceiul';

  @override
  String get settingsHabitsDescriptionLabel => 'Descriere (opțional)';

  @override
  String get settingsHabitsEmptyState => 'Niciun obicei încă';

  @override
  String get settingsHabitsEmptyStateHint =>
      'Apăsați butonul + pentru a crea primul obicei.';

  @override
  String get settingsHabitsErrorLoading => 'Eroare la încărcarea obiceiurilor';

  @override
  String get settingsHabitsNameLabel => 'Numele obiceiului';

  @override
  String settingsHabitsNoMatchQuery(String query) {
    return 'Niciun obicei nu corespunde cu \"$query\"';
  }

  @override
  String get settingsHabitsPrivateLabel => 'Privat:';

  @override
  String get settingsHabitsSaveLabel => 'Salvați';

  @override
  String get settingsHabitsSearchHint => 'Căutați obiceiuri…';

  @override
  String get settingsHabitsSubtitle =>
      'Gestionați obiceiurile și rutinele dvs.';

  @override
  String get settingsHabitsTitle => 'Obiceiuri';

  @override
  String get settingsHealthImportAccessHint =>
      'Unele date nu au putut fi citite. Dacă ați dezactivat accesul Lotti în setările de confidențialitate pentru sănătate ale dispozitivului, Lotti nu îl mai poate solicita — reactivați-l acolo.';

  @override
  String get settingsHealthImportActivity => 'Activitate';

  @override
  String get settingsHealthImportActivityDescription =>
      'Pași, etaje urcate și distanța parcursă';

  @override
  String get settingsHealthImportAll => 'Importați tot';

  @override
  String get settingsHealthImportBloodPressure => 'Tensiune arterială';

  @override
  String get settingsHealthImportBloodPressureDescription =>
      'Valori sistolice și diastolice';

  @override
  String get settingsHealthImportBodyMeasurement => 'Măsurători corporale';

  @override
  String get settingsHealthImportBodyMeasurementDescription =>
      'Greutate, grăsime corporală, IMC și înălțime';

  @override
  String get settingsHealthImportDataSectionTitle => 'Date de importat';

  @override
  String get settingsHealthImportFromDate => 'Început';

  @override
  String get settingsHealthImportHeartRate => 'Puls';

  @override
  String get settingsHealthImportHeartRateDescription =>
      'În repaus, la mers și variabilitatea pulsului';

  @override
  String get settingsHealthImportOpenSettings => 'Deschideți setările';

  @override
  String settingsHealthImportQuickRange(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ultimele $days de zile',
      few: 'Ultimele $days zile',
      one: 'Ultima zi',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportRangeSectionTitle => 'Interval de timp';

  @override
  String get settingsHealthImportSleep => 'Somn';

  @override
  String get settingsHealthImportSleepDescription =>
      'Timpul în pat și fazele somnului';

  @override
  String get settingsHealthImportStatusFailed =>
      'Importul a eșuat — verificați jurnalele';

  @override
  String settingsHealthImportStatusImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de valori importate',
      few: '$count valori importate',
      one: '1 valoare importată',
      zero: 'Nicio valoare nouă',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportStatusNoDataOrAccess =>
      'Fără date — verificați accesul Lotti în aplicația de sănătate';

  @override
  String get settingsHealthImportStatusPermissionDenied =>
      'Acces refuzat — permiteți Lotti în aplicația dvs. de sănătate';

  @override
  String get settingsHealthImportStatusRunning => 'Se importă…';

  @override
  String get settingsHealthImportStatusUnsupportedType =>
      'Acest tip de date nu mai este acceptat';

  @override
  String get settingsHealthImportSubtitle =>
      'Importați din Apple Health sau Health Connect';

  @override
  String get settingsHealthImportTitle => 'Import de date de sănătate';

  @override
  String get settingsHealthImportToDate => 'Sfârșit';

  @override
  String get settingsHealthImportUnavailable =>
      'Datele de sănătate sunt disponibile doar pe iOS și Android';

  @override
  String get settingsHealthImportWorkout => 'Antrenamente';

  @override
  String get settingsHealthImportWorkoutDescription =>
      'Antrenamente cu distanță și energie consumată';

  @override
  String get settingsKeyboardShortcutsSubtitle =>
      'Aflați combinațiile de taste pentru navigare și editare mai rapide pe desktop';

  @override
  String get settingsKeyboardShortcutsTitle => 'Comenzi rapide de la tastatură';

  @override
  String get settingsLabelsCategoriesAdd => 'Adăugați o categorie';

  @override
  String get settingsLabelsCategoriesHeading => 'Categorii aplicabile';

  @override
  String get settingsLabelsCategoriesNone => 'Se aplică la toate categoriile';

  @override
  String get settingsLabelsCategoriesRemoveTooltip => 'Eliminați';

  @override
  String get settingsLabelsColorHeading => 'Culoare';

  @override
  String get settingsLabelsColorSubheading => 'Presetări rapide';

  @override
  String get settingsLabelsCreateTitle => 'Creați o etichetă';

  @override
  String get settingsLabelsDeleteConfirmAction => 'Ștergeți';

  @override
  String settingsLabelsDeleteConfirmMessage(Object labelName) {
    return 'Sigur doriți să ștergeți „$labelName”? Sarcinile cu această etichetă vor pierde atribuirea.';
  }

  @override
  String get settingsLabelsDeleteConfirmTitle => 'Ștergeți eticheta';

  @override
  String settingsLabelsDeleteSuccess(Object labelName) {
    return 'Eticheta „$labelName” ștearsă';
  }

  @override
  String get settingsLabelsDescriptionHint =>
      'Explicați când să aplicați această etichetă';

  @override
  String get settingsLabelsDescriptionLabel => 'Descriere (opțional)';

  @override
  String get settingsLabelsEditTitle => 'Editați eticheta';

  @override
  String get settingsLabelsEmptyState => 'Nicio etichetă încă';

  @override
  String get settingsLabelsEmptyStateHint =>
      'Apăsați butonul + pentru a crea prima etichetă.';

  @override
  String get settingsLabelsErrorLoading => 'Eșec la încărcarea etichetelor';

  @override
  String get settingsLabelsNameHint => 'Bug, Blocant, Sincronizare…';

  @override
  String get settingsLabelsNameLabel => 'Nume etichetă';

  @override
  String settingsLabelsNoMatchCreate(String query) {
    return 'Creați eticheta \"$query\"';
  }

  @override
  String settingsLabelsNoMatchQuery(String query) {
    return 'Nicio etichetă nu corespunde cu \"$query\"';
  }

  @override
  String get settingsLabelsPrivateDescription =>
      'Vizibil doar când intrările private sunt afișate';

  @override
  String get settingsLabelsPrivateTitle => 'Privat';

  @override
  String get settingsLabelsSearchHint => 'Căutați etichete…';

  @override
  String get settingsLabelsSubtitle =>
      'Organizați sarcinile cu etichete colorate';

  @override
  String get settingsLabelsTitle => 'Etichete';

  @override
  String settingsLabelsUsageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sarcini',
      few: '$count sarcini',
      one: '1 sarcină',
    );
    return '$_temp0';
  }

  @override
  String get settingsLoggingDomainsSubtitle =>
      'Controlați ce domenii scriu în jurnal';

  @override
  String get settingsLoggingDomainsTitle => 'Domenii de jurnalizare';

  @override
  String get settingsLoggingGlobalToggle => 'Activați jurnalizarea';

  @override
  String get settingsLoggingGlobalToggleSubtitle =>
      'Comutatorul principal pentru toată jurnalizarea';

  @override
  String get settingsLoggingSlowQueries => 'Interogări lente ale bazei de date';

  @override
  String get settingsLoggingSlowQueriesSubtitle =>
      'Interogările lente sunt scrise în slow_queries-YYYY-MM-DD.log';

  @override
  String get settingsMaintenanceOnboardingAnimationGallerySubtitle =>
      'Comparați în direct animațiile de bun venit și pagina de conectare (depanare)';

  @override
  String get settingsMaintenanceOnboardingAnimationGalleryTitle =>
      'Galeria de animații pentru onboarding';

  @override
  String get settingsMaintenanceOnboardingWelcomeSubtitle =>
      'Previzualizați ecranul de bun venit FTUE și cardurile furnizorilor (depanare)';

  @override
  String get settingsMaintenanceOnboardingWelcomeTitle =>
      'Afișați mesajul de bun venit pentru onboarding';

  @override
  String get settingsMaintenanceTitle => 'Întreținere';

  @override
  String get settingsManualLanguageCzechTitle => 'Cehă';

  @override
  String get settingsManualLanguageDanishTitle => 'Daneză';

  @override
  String get settingsManualLanguageDutchTitle => 'Neerlandeză';

  @override
  String get settingsManualLanguageEnglishTitle => 'Engleză';

  @override
  String get settingsManualLanguageFollowSystemSubtitle =>
      'Folosiți limba dispozitivului dvs. în Lotti și în manual dacă este acceptată; altfel, engleza.';

  @override
  String get settingsManualLanguageFollowSystemTitle => 'Urmați sistemul';

  @override
  String get settingsManualLanguageFrenchTitle => 'Franceză';

  @override
  String get settingsManualLanguageGermanTitle => 'Germană';

  @override
  String get settingsManualLanguageItalianTitle => 'Italiană';

  @override
  String get settingsManualLanguagePortugueseTitle => 'Portugheză';

  @override
  String get settingsManualLanguageRomanianTitle => 'Română';

  @override
  String get settingsManualLanguageSpanishTitle => 'Spaniolă';

  @override
  String get settingsManualLanguageSwedishTitle => 'Suedeză';

  @override
  String get settingsManualLanguageTitle => 'Limbă';

  @override
  String get settingsMatrixAcceptVerificationLabel =>
      'Celălalt dispozitiv afișează emoji, continuați';

  @override
  String get settingsMatrixCancel => 'Anulare';

  @override
  String get settingsMatrixContinueVerificationLabel =>
      'Acceptați pe celălalt dispozitiv pentru a continua';

  @override
  String get settingsMatrixDiagnosticCopied =>
      'Informațiile de diagnostic au fost copiate în clipboard';

  @override
  String get settingsMatrixDiagnosticCopyButton => 'Copiați în clipboard';

  @override
  String get settingsMatrixDiagnosticDialogTitle =>
      'Informații de diagnostic pentru sincronizare';

  @override
  String get settingsMatrixDiagnosticShowButton => 'Detalii tehnice';

  @override
  String get settingsMatrixLastUpdated => 'Ultima actualizare:';

  @override
  String get settingsMatrixMaintenanceSubtitle =>
      'Întreținere și recuperare Matrix';

  @override
  String get settingsMatrixMaintenanceTitle => 'Întreținere';

  @override
  String get settingsMatrixMetrics => 'Metrici sincronizare';

  @override
  String get settingsMatrixNextPage => 'Pagina următoare';

  @override
  String get settingsMatrixPreviousPage => 'Pagina anterioară';

  @override
  String get settingsMatrixSentMessagesLabel => 'Mesaje trimise:';

  @override
  String settingsMatrixSentMessageType(String eventType) {
    return 'Trimis ($eventType)';
  }

  @override
  String get settingsMatrixStartVerificationLabel => 'Începeți verificarea';

  @override
  String get settingsMatrixStatsTitle => 'Statistici Matrix';

  @override
  String get settingsMatrixTitle => 'Setări sincronizare';

  @override
  String get settingsMatrixVerificationCancelledLabel =>
      'Anulat pe celălalt dispozitiv...';

  @override
  String get settingsMatrixVerificationSuccessConfirm => 'Am înțeles';

  @override
  String get settingsMatrixVerifyLabel => 'Verificați';

  @override
  String get settingsMeasurableAggregationHelper =>
      'Cum se combină intrările unei zile în grafice';

  @override
  String get settingsMeasurableAggregationLabel => 'Agregare implicită';

  @override
  String get settingsMeasurableChoiceAdd => 'Adăugați o opțiune';

  @override
  String settingsMeasurableChoiceArchive(String title) {
    return 'Arhivați $title';
  }

  @override
  String get settingsMeasurableChoiceNameHint => 'Numele opțiunii';

  @override
  String get settingsMeasurableChoiceNameRequired =>
      'Dați un nume acestei opțiuni';

  @override
  String settingsMeasurableChoiceReorder(String title) {
    return 'Mutați $title';
  }

  @override
  String settingsMeasurableChoiceRestore(String title) {
    return 'Restaurați $title';
  }

  @override
  String get settingsMeasurableChoicesArchivedDescription =>
      'Ascunse la înregistrare; intrările care le-au folosit își afișează în continuare numele.';

  @override
  String get settingsMeasurableChoicesArchivedTitle => 'Opțiuni arhivate';

  @override
  String get settingsMeasurableChoicesDescription =>
      'La înregistrare alegeți una dintre ele. Le puteți redenumi sau reordona oricând – intrările deja înregistrate își păstrează opțiunea.';

  @override
  String get settingsMeasurableChoicesRequired =>
      'Adăugați cel puțin o opțiune';

  @override
  String get settingsMeasurableChoicesTitle => 'Variante de răspuns';

  @override
  String get settingsMeasurableDeleteTooltip => 'Ștergeți tipul măsurătorii';

  @override
  String get settingsMeasurableDescriptionLabel => 'Descriere';

  @override
  String get settingsMeasurableDetailsLabel => 'Editare măsurătoare';

  @override
  String get settingsMeasurableNameLabel => 'Numele măsurătorii';

  @override
  String get settingsMeasurablePrivateLabel => 'Privat: ';

  @override
  String get settingsMeasurableSaveLabel => 'Salvare';

  @override
  String get settingsMeasurablesCreateTitle => 'Creare măsurătoare';

  @override
  String get settingsMeasurablesEmptyState => 'Nicio măsurătoare încă';

  @override
  String get settingsMeasurablesEmptyStateHint =>
      'Măsurătorile sunt valori urmărite în timp — greutate, apă, pași sau o opțiune precum cât de odihnit vă simțiți.';

  @override
  String get settingsMeasurablesErrorLoading =>
      'Eroare la încărcarea măsurătorilor';

  @override
  String settingsMeasurablesNoMatchQuery(String query) {
    return 'Nicio măsurătoare nu corespunde cu \"$query\"';
  }

  @override
  String get settingsMeasurablesSearchHint => 'Căutați măsurători…';

  @override
  String get settingsMeasurablesSubtitle =>
      'Configurați tipurile de date măsurabile';

  @override
  String get settingsMeasurablesTitle => 'Măsurători';

  @override
  String get settingsMeasurableUnitLabel => 'Abrevierea unității (opțional)';

  @override
  String get settingsMeasurableValueKindChoice => 'Opțiune';

  @override
  String get settingsMeasurableValueKindHelper =>
      'Un număr cu unitate sau una dintre opțiunile pe care le definiți';

  @override
  String get settingsMeasurableValueKindLabel => 'Se înregistrează ca';

  @override
  String get settingsMeasurableValueKindNumber => 'Număr';

  @override
  String get settingsNotificationsAgentCopyDescription =>
      'O alertă pentru un obiectiv sau un contact folosește cuvintele bannerului agentului în locul unei linii fixe. Poate menționa detalii și apare pe ecranul de blocare.';

  @override
  String get settingsNotificationsAgentCopyTitle =>
      'Alerte în cuvintele agentului';

  @override
  String get settingsNotificationsAllowTitle => 'Permiteți notificările';

  @override
  String get settingsNotificationsBadgeDescription =>
      'Afișează pe pictograma aplicației câte sarcini sunt în lucru.';

  @override
  String get settingsNotificationsBadgeTitle =>
      'Numărul de sarcini pe pictograma aplicației';

  @override
  String get settingsNotificationsCheckInRemindersDescription =>
      'Când este momentul să luați legătura cu cineva.';

  @override
  String get settingsNotificationsCheckInRemindersTitle =>
      'Mementouri de contact';

  @override
  String get settingsNotificationsExplanation =>
      'Alertele sosesc prin notificările dispozitivului dumneavoastră. Alegeți ce merită o notificare. Totul, în afară de mementourile pentru obiceiuri, rămâne și în clopoțelul din Lotti.';

  @override
  String get settingsNotificationsGoalAlertsDescription =>
      'Când un obiectiv iese de pe traiectorie.';

  @override
  String get settingsNotificationsGoalAlertsTitle => 'Alerte pentru obiective';

  @override
  String get settingsNotificationsHabitAutoCompletionsDescription =>
      'Când Lotti bifează un obicei în locul dumneavoastră pe baza datelor.';

  @override
  String get settingsNotificationsHabitAutoCompletionsTitle =>
      'Obiceiuri bifate automat';

  @override
  String get settingsNotificationsHabitRemindersDescription =>
      'La ora pe care ați setat-o pentru un obicei.';

  @override
  String get settingsNotificationsHabitRemindersTitle =>
      'Mementouri pentru obiceiuri';

  @override
  String get settingsNotificationsKindsHeading => 'Alertați-mă despre';

  @override
  String get settingsNotificationsKindsNote =>
      'Dezactivarea unui tip oprește doar alertele sale. Intrările sale rămân în clopoțel, cu excepția mementourilor pentru obiceiuri, care nu au intrare acolo.';

  @override
  String get settingsNotificationsSubtitle =>
      'Ce alerte vă ajung ca notificări';

  @override
  String get settingsNotificationsSyncConflictsDescription =>
      'Când o intrare a fost editată pe două dispozitive și necesită verificarea dumneavoastră.';

  @override
  String get settingsNotificationsSyncConflictsTitle =>
      'Conflicte de sincronizare';

  @override
  String get settingsNotificationsTaskSuggestionsDescription =>
      'Când un agent are sugestii pentru o sarcină sau o sarcină este întârziată.';

  @override
  String get settingsNotificationsTaskSuggestionsTitle =>
      'Sugestii pentru sarcini';

  @override
  String get settingsNotificationsTitle => 'Notificări';

  @override
  String get settingsNotificationsWordingHeading => 'Formulare';

  @override
  String get settingsOnboardingActionSubtitle =>
      'Redeschideți fluxul de bun venit — conectați-vă creierul AI și creați o sarcină';

  @override
  String get settingsOnboardingMetricsSubtitle =>
      'Pâlnie FTUE — instalare, activare, retenție (depanare)';

  @override
  String get settingsOnboardingMetricsTitle => 'Valori de onboarding';

  @override
  String get settingsOnboardingReplayTitle => 'Reluați onboardingul';

  @override
  String get settingsOnboardingStartTitle => 'Începeți onboardingul';

  @override
  String get settingsOnboardingStatusActivated =>
      'Ați creat prima dvs. sarcină cu AI';

  @override
  String get settingsOnboardingStatusLoading => 'Se încarcă…';

  @override
  String get settingsOnboardingStatusNotActivated => 'Neînceput încă';

  @override
  String get settingsOnboardingStatusTitle => 'Stare';

  @override
  String get settingsOnboardingSubtitle =>
      'Reafișați fluxul de bun venit oricând doriți';

  @override
  String get settingsOnboardingTestResetConfirm => 'Resetați';

  @override
  String get settingsOnboardingTestResetConfirmQuestion =>
      'Doriți să ștergeți istoricul solicitărilor și metricile de onboarding? Planurile Daily OS existente se păstrează, așadar utilizați un profil nou pentru a testa întregul parcurs Daily OS de la prima utilizare.';

  @override
  String get settingsOnboardingTestResetSubtitle =>
      'Ștergeți istoricul solicitărilor și metricile; planurile Daily OS existente se păstrează (depanare)';

  @override
  String get settingsOnboardingTestResetTitle =>
      'Resetați starea de test pentru onboarding';

  @override
  String get settingsOnboardingTitle => 'Configurare inițială';

  @override
  String get settingsOptionsTitle => 'Opțiuni';

  @override
  String get settingsPreferencesSubtitle =>
      'Tematică, animații, notificări, voce și scurtături';

  @override
  String get settingsPreferencesTitle => 'Preferințe';

  @override
  String get settingsResetGeminiConfirm => 'Resetați';

  @override
  String get settingsResetGeminiConfirmQuestion =>
      'Aceasta va afișa din nou dialogul de configurare Gemini. Continuați?';

  @override
  String get settingsResetGeminiSubtitle =>
      'Afișați din nou dialogul de configurare Gemini AI';

  @override
  String get settingsResetGeminiTitle =>
      'Resetați dialogul de configurare Gemini';

  @override
  String get settingsResetHintsConfirm => 'Confirmați';

  @override
  String get settingsResetHintsConfirmQuestion =>
      'Resetați indiciile din aplicație?';

  @override
  String settingsResetHintsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indicii resetate',
      one: 'Un indiciu resetat',
      zero: 'Zero indicii resetate',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetHintsSubtitle =>
      'Ștergeți sfaturile unice și indiciile de introducere';

  @override
  String get settingsResetHintsTitle => 'Resetați indiciile din aplicație';

  @override
  String get settingsSaveFailedToast =>
      'Modificările dvs. nu au putut fi salvate';

  @override
  String get settingsSectionsIntro =>
      'Fiecare secțiune pe care o activați primește propriul loc în navigare. Dezactivarea doar o ascunde — nimic din ce ați înregistrat nu este șters.';

  @override
  String get settingsSectionsSubtitle => 'Alegeți ce părți din Lotti folosiți';

  @override
  String get settingsSectionsTitle => 'Secțiuni';

  @override
  String get settingsSpeechDictionaryAllCategories => 'Toate categoriile';

  @override
  String get settingsSpeechDictionaryCategoriesChoose => 'Alegeți categoriile';

  @override
  String get settingsSpeechDictionaryCategoriesDescription =>
      'Folosiți acest termen doar pentru înregistrările din aceste categorii, ca jargonul să nu apară în transcrieri fără legătură. Fără selecție, se aplică peste tot.';

  @override
  String get settingsSpeechDictionaryCategoriesHeading => 'Categorii';

  @override
  String get settingsSpeechDictionaryCreateTitle => 'Adăugați un termen';

  @override
  String settingsSpeechDictionaryDeleteConfirmMessage(String term) {
    return '„$term” nu va mai fi folosit pentru corectarea transcrierilor.';
  }

  @override
  String get settingsSpeechDictionaryDeleteConfirmTitle => 'Ștergeți termenul';

  @override
  String settingsSpeechDictionaryDeleteSuccess(String term) {
    return 'Termenul „$term” a fost șters';
  }

  @override
  String get settingsSpeechDictionaryEditTitle => 'Editați termenul';

  @override
  String get settingsSpeechDictionaryEmptyState => 'Niciun termen încă';

  @override
  String get settingsSpeechDictionaryEmptyStateHint =>
      'Adăugați nume, locuri și jargon pe care recunoașterea vocală le scrie greșit.';

  @override
  String get settingsSpeechDictionaryErrorEmpty => 'Introduceți un termen';

  @override
  String get settingsSpeechDictionaryErrorLoading =>
      'Eșec la încărcarea dicționarului';

  @override
  String get settingsSpeechDictionaryMisheardDescription =>
      'Grafii în care acest termen apare adesea, separate prin punct și virgulă. Ajută pasul de corectare să îl recunoască, care decide în continuare după context.';

  @override
  String get settingsSpeechDictionaryMisheardHeading => 'Auzit greșit ca';

  @override
  String get settingsSpeechDictionaryMisheardHint =>
      'Cuban Eddies; Cooper Netties';

  @override
  String settingsSpeechDictionaryNoMatchCreate(String query) {
    return 'Adăugați „$query”';
  }

  @override
  String settingsSpeechDictionaryNoMatchQuery(String query) {
    return 'Niciun termen nu corespunde cu „$query”';
  }

  @override
  String get settingsSpeechDictionarySearchHint => 'Căutați termeni…';

  @override
  String get settingsSpeechDictionarySubtitle =>
      'Nume, locuri și jargon pentru transcriere';

  @override
  String get settingsSpeechDictionaryTermHint => 'Kubernetes';

  @override
  String get settingsSpeechDictionaryTermLabel => 'Termen';

  @override
  String get settingsSpeechDictionaryTitle => 'Dicționar vocal';

  @override
  String get settingsSpeechSubtitle => 'Voce și citire cu voce tare';

  @override
  String get settingsSpeechTitle => 'Vorbire';

  @override
  String get settingsSyncConflictsSubtitle =>
      'Rezolvați conflictele de sincronizare';

  @override
  String get settingsSyncNodeProfileCapabilitiesEmpty =>
      'Niciuna detectată — declanșarea automată a inferenței audio sincronizate nu va viza acest dispozitiv.';

  @override
  String get settingsSyncNodeProfileCapabilitiesLabel =>
      'Capabilități AI detectate';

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
      'Vizibil pentru celelalte dispozitive ale dvs. când alegeți la care să fixați un profil.';

  @override
  String get settingsSyncNodeProfileDisplayNameLabel =>
      'Numele afișat al dispozitivului';

  @override
  String get settingsSyncNodeProfileKnownNodesEmpty =>
      'Niciun alt dispozitiv nu a publicat încă un profil.';

  @override
  String get settingsSyncNodeProfileKnownNodesTitle =>
      'Dispozitive de sincronizare cunoscute';

  @override
  String get settingsSyncNodeProfileSaveButton => 'Salvați';

  @override
  String get settingsSyncNodeProfileSubtitle =>
      'Numele și capacitățile dispozitivului';

  @override
  String get settingsSyncNodeProfileTitle => 'Acest dispozitiv';

  @override
  String get settingsSyncOutboxTitle => 'Coadă de ieșire pentru sincronizare';

  @override
  String get settingsSyncStatsSubtitle =>
      'Inspectează metricile canalului de sincronizare';

  @override
  String get settingsSyncSubtitle =>
      'Configurați sincronizarea și vizualizați statisticile';

  @override
  String get settingsSystemHealthSubtitle =>
      'Analizați jurnalele recente și copiați un raport care poate fi partajat';

  @override
  String get settingsSystemHealthTitle => 'Starea sistemului';

  @override
  String get settingsThemingAutomatic => 'Automat';

  @override
  String get settingsThemingDark => 'Aspect întunecat';

  @override
  String get settingsThemingLight => 'Aspect luminos';

  @override
  String get settingsThemingSubtitle =>
      'Personalizați aspectul și temele aplicației';

  @override
  String get settingsThemingTitle => 'Tematică';

  @override
  String get settingsTreeCategoryEmptyBody =>
      'Selectați o sub-setare din stânga.';

  @override
  String get settingsTreeEmptyStateBody =>
      'Alegeți o secțiune din stânga pentru a începe.';

  @override
  String get settingsTreeResizeHandleLabel =>
      'Redimensionați arborele de setări';

  @override
  String get settingsTreeRootCrumb => 'Setări';

  @override
  String get settingsWhatsNewSubtitle =>
      'Vedeți cele mai recente actualizări și funcționalități';

  @override
  String get settingsWhatsNewTitle => 'Ce este nou';

  @override
  String get settingsYearInSpaceSubtitle =>
      'Zburați în 3D prin ultimul dvs. an';

  @override
  String get sherpaAllFamilies => 'Toate familiile';

  @override
  String sherpaCatalogMatches(int count, int total) {
    return '$count din $total modele';
  }

  @override
  String sherpaDeleteModel(String model) {
    return 'Eliminați $model de pe acest dispozitiv';
  }

  @override
  String get sherpaDownloadAction => 'Descărcați';

  @override
  String sherpaDownloadModel(String model) {
    return 'Descărcați $model';
  }

  @override
  String get sherpaInstalledModelsTitle => 'Modele instalate';

  @override
  String get sherpaInstallingModel => 'Se instalează modelul';

  @override
  String get sherpaLanguageCantonese => 'Cantoneză';

  @override
  String get sherpaModelCatalogTitle => 'Catalog de modele';

  @override
  String get sherpaModelConfigurationError =>
      'Modelul a fost descărcat, dar configurația sa nu a putut fi salvată.';

  @override
  String get sherpaModelError =>
      'Operațiunea asupra modelului a eșuat. Încercați din nou.';

  @override
  String get sherpaModelFamily => 'Familie de modele';

  @override
  String get sherpaModelInstalled => 'Descărcat';

  @override
  String get sherpaModelNotInstalled =>
      'Descărcați un model pe acest dispozitiv';

  @override
  String sherpaModelSizeGB(String size) {
    return '$size GB · Multilingv';
  }

  @override
  String sherpaModelSizeMB(String size) {
    return '$size MB · Multilingv';
  }

  @override
  String get sherpaProviderDescription =>
      'Transcrieți pe acest dispozitiv fără un server. Descărcați un model, apoi selectați-l în profilul dumneavoastră de inferență.';

  @override
  String get sidebarActiveSectionTitle => 'Activitate';

  @override
  String get sidebarActivityCollapseTooltip => 'Restrângeți activitatea';

  @override
  String get sidebarActivityExpandTooltip => 'Extindeți activitatea';

  @override
  String get sidebarAudioRecordingStatusLabel => 'Înregistrare';

  @override
  String get sidebarRunningTimerLabel => 'Cronometru în execuție';

  @override
  String get sidebarRunningTimerStopTooltip => 'Opriți cronometrul';

  @override
  String get sidebarTimerStatusLabel => 'Cronometru';

  @override
  String get sidebarToggleCollapseLabel => 'Restrângeți bara laterală';

  @override
  String get sidebarToggleExpandLabel => 'Extindeți bara laterală';

  @override
  String sidebarWakesActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count activi',
      few: '$count activi',
      one: '1 activ',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesCancelTooltip => 'Anulați agentul';

  @override
  String get sidebarWakesHeader => 'Agenți';

  @override
  String get sidebarWakesNow => 'acum';

  @override
  String get sidebarWakesOpenList => 'Deschideți lista';

  @override
  String get sidebarWakesOpenTask => 'Deschideți sarcina';

  @override
  String sidebarWakesQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count în coadă',
      few: '$count în coadă',
      one: '1 în coadă',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesQueuedLabel => 'În coadă';

  @override
  String get sidebarWakesWorkingLabel => 'Lucrează';

  @override
  String get skillsSectionTitle => 'Competențe';

  @override
  String get socialImportAddFile => 'Adăugați alt fișier';

  @override
  String get socialImportAnother => 'Importați alt export';

  @override
  String get socialImportBrokenBody =>
      'Acest dispozitiv nu a putut salva un fișier. Verificați dacă există suficient spațiu liber, apoi continuați. Nimic nu este importat de două ori.';

  @override
  String get socialImportBrokenTitle => 'Importul s-a oprit';

  @override
  String get socialImportCanLeave =>
      'Puteți părăsi această pagină. Importul continuă.';

  @override
  String get socialImportCategory => 'Categorie (opțional)';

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

    return 'Postări pe an, de la $from la $to. Cele mai multe în $year: $countString.';
  }

  @override
  String get socialImportChooseFiles => 'Alegeți fișiere ZIP';

  @override
  String get socialImportChooseOther => 'Alegeți alt fișier';

  @override
  String get socialImportCityCredit => 'Numele orașelor: GeoNames, CC BY 4.0';

  @override
  String get socialImportDamagedBody =>
      'Descărcarea poate fi incompletă. Descărcați din nou exportul, apoi alegeți fișierul nou.';

  @override
  String get socialImportDamagedTitle => 'Acest fișier nu poate fi citit';

  @override
  String socialImportDeletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de postări șterse rămân șterse.',
      few: '$countString postări șterse rămân șterse.',
      one: '1 postare ștearsă rămâne ștearsă.',
    );
    return '$_temp0';
  }

  @override
  String get socialImportDeleteZips =>
      'Acum puteți șterge fișierele ZIP. Lotti are propriile copii ale fotografiilor și videoclipurilor.';

  @override
  String get socialImportDoneBody => 'Acum în cronologia dumneavoastră.';

  @override
  String socialImportFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de intrări nu au putut fi salvate',
      few: '$countString intrări nu au putut fi salvate',
      one: '1 intrare nu a putut fi salvată',
    );
    return '$_temp0';
  }

  @override
  String get socialImportFilesTitle => '2. Adăugați fișierele aici';

  @override
  String get socialImportGoOn => 'Continuați';

  @override
  String get socialImportGoToBeginning => 'Mergeți la început';

  @override
  String get socialImportHtmlBody =>
      'Lotti poate citi doar formatul JSON. Cereți din nou exportul și alegeți formatul JSON.';

  @override
  String get socialImportHtmlTitle => 'Acest export este în HTML';

  @override
  String socialImportJoined(String date) {
    return 'V-ați înscris la $date. Acesta devine începutul cronologiei dumneavoastră.';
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
          '$countString de postări sunt deja aici. Notele, fotografiile și modificările dumneavoastră rămân așa cum sunt.',
      few:
          '$countString postări sunt deja aici. Notele, fotografiile și modificările dumneavoastră rămân așa cum sunt.',
      one: '1 postare este deja aici. Notele, fotografiile și modificările dumneavoastră rămân așa cum sunt.',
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
      other: '$countString de elemente nu au putut fi importate',
      few: '$countString elemente nu au putut fi importate',
      one: '1 element nu a putut fi importat',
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
      other: '$countString de postări arată aprecierile',
      few: '$countString postări arată aprecierile',
      one: '1 postare arată aprecierile',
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
      other: '$countString de fotografii sau videoclipuri nu sunt în export',
      few: '$countString fotografii sau videoclipuri nu sunt în export',
      one: '1 fotografie sau videoclip nu este în export',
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
      other: '$countString de postări noi',
      few: '$countString postări noi',
      one: '1 postare nouă',
    );
    return '$_temp0';
  }

  @override
  String get socialImportNothingNew =>
      'Tot ce conține acest export este deja aici';

  @override
  String get socialImportPartBody =>
      'Postările le menționează, dar nu sunt în aceste fișiere. Probabil exportul a venit în mai multe părți. Adăugați-le pe celelalte sau importați fără ele.';

  @override
  String socialImportPartTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lipsesc $countString de fotografii și videoclipuri',
      few: 'Lipsesc $countString fotografii și videoclipuri',
      one: 'Lipsește 1 fotografie sau videoclip',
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
      other: '$countString de fotografii',
      few: '$countString fotografii',
      one: '1 fotografie',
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
      other: '$countString de postări au un loc',
      few: '$countString postări au un loc',
      one: '1 postare are un loc',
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
      other: '$countString de postări',
      few: '$countString postări',
      one: '1 postare',
    );
    return '$_temp0';
  }

  @override
  String get socialImportPrivacy =>
      'Fișierele sunt citite pe acest dispozitiv. Postările importate se sincronizează apoi cu propriile dispozitive, ca toate intrările dumneavoastră. Nu sunt trimise niciunei IA.';

  @override
  String socialImportProgress(int total, String year) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'din $totalString. Acum la $year.';
  }

  @override
  String get socialImportReading => 'Se citește exportul…';

  @override
  String get socialImportShowInLogbook => 'Afișați în Jurnal';

  @override
  String socialImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importați $countString de postări',
      few: 'Importați $countString postări',
      one: 'Importați 1 postare',
    );
    return '$_temp0';
  }

  @override
  String get socialImportStep1Body =>
      'Informațiile și permisiunile dumneavoastră, apoi exportați informațiile.';

  @override
  String get socialImportStep1Title => 'Deschideți Centrul de conturi';

  @override
  String get socialImportStep2Body =>
      'Pentru Instagram, alegeți și poveștile dvs. Formatul HTML nu poate fi citit.';

  @override
  String get socialImportStep2Title => 'Alegeți postările și formatul JSON';

  @override
  String get socialImportStep3Body =>
      'Poate dura ore sau zile. Apoi descărcați fișierele ZIP.';

  @override
  String get socialImportStep3Title => 'Așteptați e-mailul';

  @override
  String get socialImportStepsTitle =>
      '1. Obțineți exportul de la Facebook sau Instagram';

  @override
  String get socialImportStop => 'Opriți importul';

  @override
  String socialImportStoppedBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Rămase: $countString. Nimic nu este importat de două ori, așa că puteți continua oricând.';
  }

  @override
  String get socialImportStopping => 'Se oprește…';

  @override
  String socialImportStoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exportul conține $countString de povești',
      few: 'Exportul conține $countString povești',
      one: 'Exportul conține 1 poveste',
    );
    return '$_temp0';
  }

  @override
  String get socialImportSubtitle =>
      'Aduceți postările vechi în cronologia dumneavoastră';

  @override
  String get socialImportTitle => 'Importați rețele sociale';

  @override
  String socialImportUndated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de postări nu au dată',
      few: '$countString postări nu au dată',
      one: '1 postare nu are dată',
    );
    return '$_temp0';
  }

  @override
  String get socialImportUnknownBody =>
      'Nu pare un export de la Facebook, Instagram sau X. Verificați dacă ați ales fișierul corect.';

  @override
  String get socialImportUnknownTitle => 'Nu s-au găsit postări';

  @override
  String socialImportUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de fotografii sau videoclipuri nu pot fi citite',
      few: '$countString fotografii sau videoclipuri nu pot fi citite',
      one: '1 fotografie sau videoclip nu poate fi citit',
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
      other: '$countString de videoclipuri',
      few: '$countString videoclipuri',
      one: '1 videoclip',
    );
    return '$_temp0';
  }

  @override
  String get socialImportXStep1Body =>
      'Contul dvs., apoi Descărcați o arhivă a datelor dvs.';

  @override
  String get socialImportXStep1Title =>
      'Deschideți Setări și confidențialitate';

  @override
  String get socialImportXStep2Body =>
      'X vă cere parola și vă poate trimite un cod.';

  @override
  String get socialImportXStep2Title =>
      'Confirmați că sunteți dvs. și solicitați arhiva';

  @override
  String get socialImportXStep3Body =>
      'X trimite un e-mail și o notificare când arhiva este gata. Poate dura o zi sau mai mult. Apoi descărcați fișierul ZIP.';

  @override
  String get socialImportXStep3Title => 'Așteptați înștiințarea';

  @override
  String get socialImportXStepsTitle => 'Sau obțineți arhiva de la X';

  @override
  String get socialImportYourFiles => 'Fișierele dumneavoastră';

  @override
  String get socialPostAddLikes => 'Adăugați aprecieri';

  @override
  String socialPostJoined(String platform) {
    return 'V-ați înscris pe $platform';
  }

  @override
  String socialPostLikes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de aprecieri',
      few: '$countString aprecieri',
      one: '1 apreciere',
    );
    return '$_temp0';
  }

  @override
  String get socialPostLikesHint =>
      'Toate reacțiile la un loc. Lăsați gol dacă nu știți.';

  @override
  String get socialPostLikesInvalid => 'Introduceți un număr întreg.';

  @override
  String get socialPostLikesTitle => 'Aprecieri';

  @override
  String socialPostStory(String platform) {
    return 'Poveste $platform';
  }

  @override
  String socialPostWith(String names) {
    return 'cu $names';
  }

  @override
  String get speechLanguageAfrikaans => 'Afrikaans';

  @override
  String get speechLanguageAlbanian => 'Albaneză';

  @override
  String get speechLanguageAmharic => 'Amharică';

  @override
  String get speechLanguageArmenian => 'Armeană';

  @override
  String get speechLanguageAssamese => 'Asameză';

  @override
  String get speechLanguageAzerbaijani => 'Azeră';

  @override
  String get speechLanguageBashkir => 'Bașkiră';

  @override
  String get speechLanguageBelarusian => 'Belarusă';

  @override
  String get speechLanguageBosnian => 'Bosniacă';

  @override
  String get speechLanguageBurmese => 'Birmană';

  @override
  String get speechLanguageChineseSimplified => 'Chineză simplificată';

  @override
  String get speechLanguageChineseTraditional => 'Chineză tradițională';

  @override
  String get speechLanguageGeorgian => 'Georgiană';

  @override
  String get speechLanguageGujarati => 'Gujarati';

  @override
  String get speechLanguageIcelandic => 'Islandeză';

  @override
  String get speechLanguageKannada => 'Kannada';

  @override
  String get speechLanguageKazakh => 'Kazahă';

  @override
  String get speechLanguageKhmer => 'Khmeră';

  @override
  String get speechLanguageKurdishKurmanji => 'Kurdă (Kurmancî)';

  @override
  String get speechLanguageKurdishSorani => 'Kurdă (Soranî)';

  @override
  String get speechLanguageKyrgyz => 'Kârgâză';

  @override
  String get speechLanguageLao => 'Laoțiană';

  @override
  String get speechLanguageMacedonian => 'Macedoneană';

  @override
  String get speechLanguageMalay => 'Malaeză';

  @override
  String get speechLanguageMalayalam => 'Malayalam';

  @override
  String get speechLanguageMarathi => 'Marathi';

  @override
  String get speechLanguageMongolian => 'Mongolă';

  @override
  String get speechLanguageNorwegianBokmal => 'Norvegiană bokmål';

  @override
  String get speechLanguageNorwegianNynorsk => 'Norvegiană nynorsk';

  @override
  String get speechLanguageOdia => 'Odia';

  @override
  String get speechLanguagePersian => 'Persană';

  @override
  String get speechLanguagePunjabi => 'Punjabi';

  @override
  String get speechLanguageSerbianCyrillic => 'Sârbă (chirilică)';

  @override
  String get speechLanguageSerbianLatin => 'Sârbă (latină)';

  @override
  String get speechLanguageSinhala => 'Singhaleză';

  @override
  String get speechLanguageTajik => 'Tadjică';

  @override
  String get speechLanguageTamil => 'Tamilă';

  @override
  String get speechLanguageTatar => 'Tătară';

  @override
  String get speechLanguageTelugu => 'Telugu';

  @override
  String get speechLanguageTurkmen => 'Turkmenă';

  @override
  String get speechLanguageUrdu => 'Urdu';

  @override
  String get speechLanguageUzbekCyrillic => 'Uzbecă (chirilică)';

  @override
  String get speechLanguageUzbekLatin => 'Uzbecă (latină)';

  @override
  String get speechModalSelectLanguage => 'Selectați limba';

  @override
  String get speechModalTitle => 'Recunoaștere vocală';

  @override
  String get speechNoAudioRecorded =>
      'Nu s-a înregistrat niciun sunet. Încercați din nou.';

  @override
  String get speechSettingsAutoPrepareChatAudio =>
      'Pregătiți automat sunetul pentru chat';

  @override
  String get speechSettingsChatAudioDescription =>
      'Pregătiți noile răspunsuri din chat pe acest dispozitiv pentru ca redarea să înceapă mai repede. Sunetul este redat doar când apăsați pe redare.';

  @override
  String get speechSettingsChatAudioLabel => 'Audio pentru chat';

  @override
  String speechSettingsCloudVoiceChanged(String language, String voice) {
    return 'Vocea pentru $language: $voice';
  }

  @override
  String get speechSettingsCloudVoiceChosenTag => 'Alegerea dumneavoastră';

  @override
  String speechSettingsCloudVoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de voci',
      few: '$count voci',
      one: '1 voce',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCloudVoiceDefaultTag => 'Implicită';

  @override
  String speechSettingsCloudVoiceInUse(String voice) {
    return 'În uz: $voice';
  }

  @override
  String speechSettingsCloudVoiceListen(String voice) {
    return 'Ascultați vocea $voice';
  }

  @override
  String get speechSettingsCloudVoicePickerHint =>
      'Atingeți o voce pentru a o asculta și a o folosi.';

  @override
  String get speechSettingsCloudVoicePreviousTag => 'Anterioară';

  @override
  String get speechSettingsCloudVoiceSample =>
      'Bună ziua! Așa sun când vă citesc rezumatele cu voce tare.';

  @override
  String get speechSettingsCloudVoicesDescription =>
      'Fiecare limbă este citită cu vocea afișată. Atingeți pentru a o asculta sau schimba.';

  @override
  String get speechSettingsCloudVoicesFewerLanguages => 'Mai puține limbi';

  @override
  String speechSettingsCloudVoiceSheetTitle(String language) {
    return 'Voce: $language';
  }

  @override
  String get speechSettingsCloudVoicesLabel => 'Voci în cloud';

  @override
  String get speechSettingsCloudVoicesLoading => 'Se încarcă vocile';

  @override
  String get speechSettingsCloudVoicesNone =>
      'Citirea cu voce tare folosește vocea de pe dispozitiv. Pentru o voce în cloud, alegeți un model de citire cu voce tare într-un profil de inferență.';

  @override
  String speechSettingsCloudVoicesOtherLanguages(int count) {
    return 'Alte limbi ($count)';
  }

  @override
  String get speechSettingsCloudVoicesRetry => 'Reîncercați';

  @override
  String get speechSettingsCloudVoicesUnavailable =>
      'Vocile nu au putut fi încărcate. Verificați conexiunea și cheia API a furnizorului.';

  @override
  String speechSettingsCloudVoicesWithChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count au mai multe voci de ales',
      few: '$count au mai multe voci de ales',
      one: '1 are mai multe voci de ales',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCoachSoundDescription =>
      'La întrebările pentru un obiectiv nou și în „Parcurgeți obiectivele”, antrenorul pune fiecare întrebare cu voce tare. Este comutatorul „Sunet” din partea de sus a unei sesiuni.';

  @override
  String get speechSettingsCoachSoundLabel => 'Sesiuni cu antrenorul';

  @override
  String get speechSettingsCoachSoundTitle =>
      'Întrebările unei sesiuni, cu voce tare';

  @override
  String get speechSettingsModelDescription => 'Model de voce pe dispozitiv';

  @override
  String speechSettingsModelDownloadSize(String size) {
    return '$size · se descarcă o singură dată, la prima citire cu voce tare';
  }

  @override
  String get speechSettingsModelLabel => 'Model';

  @override
  String get speechSettingsRecommendedBadge => 'Recomandat';

  @override
  String get speechSettingsSpeedDescription =>
      'Cât de repede sunt citite rezumatele';

  @override
  String get speechSettingsSpeedLabel => 'Viteza de citire';

  @override
  String get speechSettingsVoiceDescription =>
      'Pentru profilurile fără voce în cloud';

  @override
  String get speechSettingsVoiceLabel => 'Voce pe dispozitiv';

  @override
  String get speechVoiceGenderFemale => 'Feminină';

  @override
  String get speechVoiceGenderMale => 'Masculină';

  @override
  String get speechVoicePreviewTooltip => 'Ascultați vocea';

  @override
  String get spotifyImportAccountDataBody =>
      'Datele contului (Account data) acoperă doar ultimul an. Cereți de la Spotify istoricul de streaming extins (Extended streaming history).';

  @override
  String get spotifyImportAccountDataTitle => 'Acesta este celălalt pachet';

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

    return 'Redări pe an, din $from până în $to. Cele mai multe în $year: $countString.';
  }

  @override
  String spotifyImportCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de redări',
      few: '$countString redări',
      one: '1 redare',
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
      other: '$countString de redări șterse rămân șterse.',
      few: '$countString redări șterse rămân șterse.',
      one: '1 redare ștearsă rămâne ștearsă.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportDone =>
      'Le găsiți pe pagina zilei. Jurnalul le arată când alegeți Muzică în filtrul său.';

  @override
  String get spotifyImportFrom => 'Începeți cu';

  @override
  String spotifyImportKnown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de redări sunt deja aici.',
      few: '$countString redări sunt deja aici.',
      one: '1 redare este deja aici.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportPrivacy =>
      'Fișierele sunt citite pe acest dispozitiv. Ele conțin și adrese IP, dispozitive și țări, care nu ajung în intrările dumneavoastră. Piesele se sincronizează apoi cu propriile dispozitive, ca toate intrările dumneavoastră. Nu sunt trimise niciunei IA.';

  @override
  String spotifyImportShort(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de redări sub 30 de secunde sunt omise.',
      few: '$countString redări sub 30 de secunde sunt omise.',
      one: '1 redare sub 30 de secunde este omisă.',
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
      other: 'Importați $countString de redări',
      few: 'Importați $countString redări',
      one: 'Importați 1 redare',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportStep1Body =>
      'Conectați-vă, apoi derulați până la descărcarea datelor.';

  @override
  String get spotifyImportStep1Title =>
      'Deschideți spotify.com/account/privacy';

  @override
  String get spotifyImportStep2Body =>
      'Acoperă toți anii dumneavoastră pe Spotify. Datele contului (Account data) îl acoperă doar pe ultimul.';

  @override
  String get spotifyImportStep2Title =>
      'Alegeți istoricul de streaming extins (Extended streaming history)';

  @override
  String get spotifyImportStepsTitle => '1. Obțineți istoricul de la Spotify';

  @override
  String get spotifyImportSubtitle =>
      'Păstrați piesele pe care le-ați ascultat';

  @override
  String get spotifyImportTitle => 'Importați istoricul Spotify';

  @override
  String get spotifyImportUnknownBody =>
      'Alegeți fișierul ZIP creat de Spotify cu istoricul de streaming extins (Extended streaming history).';

  @override
  String get spotifyImportUnknownTitle => 'Acesta nu este un istoric Spotify';

  @override
  String spotifyImportUnnamed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString de redări cu date incomplete sunt omise.',
      few: '$countString redări cu date incomplete sunt omise.',
      one: '1 redare cu date incomplete este omisă.',
    );
    return '$_temp0';
  }

  @override
  String get surveyBackButton => 'Înapoi';

  @override
  String get surveyCancelConfirmation => 'Anulați chestionarul?';

  @override
  String get surveyChooseOneOption => 'Alegeți o opțiune';

  @override
  String get surveyChooseOneOrMoreOptions =>
      'Alegeți una sau mai multe opțiuni';

  @override
  String get surveyDiscardConfirmation => 'Renunțați la rezultate și ieșiți?';

  @override
  String get surveyInputNumberValidation => 'Introduceți un număr';

  @override
  String get surveyNextButton => 'Înainte';

  @override
  String get surveyNoButton => 'Nu';

  @override
  String get surveyProgressOf => 'din';

  @override
  String get surveyTapToAnswer => 'Atingeți pentru a răspunde';

  @override
  String get surveyValueAnd => 'și';

  @override
  String get surveyValueBetween => 'Trebuie să fie între';

  @override
  String get surveyYesButton => 'Da';

  @override
  String get syncAddDeviceAction => 'Adăugați dispozitiv';

  @override
  String get syncAddDeviceConnected =>
      'Noul dispozitiv s-a alăturat — finalizați verificarea cu emoji înainte de a trimite.';

  @override
  String get syncAddDeviceCopyCode => 'Copiați codul de asociere';

  @override
  String get syncAddDeviceGenerateFailed =>
      'Nu s-a putut crea un cod de asociere. Încercați din nou.';

  @override
  String get syncAddDeviceHideCode => 'Ascundeți codul de asociere';

  @override
  String get syncAddDeviceIntro =>
      'Instalați Lotti acolo, deschideți Setări → Sincronizare → Dispozitive și alegeți „Configurați sincronizarea”.';

  @override
  String get syncAddDeviceRevealCode => 'Afișați codul de asociere ca text';

  @override
  String get syncAddDeviceRosterError =>
      'Nu s-a putut verifica dacă noul dispozitiv s-a alăturat.';

  @override
  String get syncAddDeviceSecurityNote =>
      'Acest cod este o cheie către contul dumneavoastră — arătați-l doar propriului dispozitiv nou.';

  @override
  String get syncAddDeviceSendMessages => 'Trimiteți istoricul mesajelor';

  @override
  String get syncAddDeviceSendSettings => 'Trimiteți setările';

  @override
  String get syncAddDeviceSendSettingsReady =>
      'Noul dispozitiv este verificat — gata de trimitere.';

  @override
  String get syncAddDeviceStepScanTitle =>
      'Scanați acest cod pe noul dispozitiv';

  @override
  String get syncAddDeviceTimelineJoined =>
      'S-a conectat — confirmați emoji-urile pe ambele ecrane';

  @override
  String get syncAddDeviceTimelineVerified => 'Verificat — gata de predare';

  @override
  String get syncAddDeviceTimelineWaiting => 'Se așteaptă noul dispozitiv…';

  @override
  String get syncAddDeviceUnavailable =>
      'Configurați sincronizarea pe acest dispozitiv înainte de a adăuga altul.';

  @override
  String get syncAddDeviceUnlockHint =>
      'Se deblochează după potrivirea emoji-urilor — înainte de asta, noul dispozitiv oricum nu le-ar putea decripta.';

  @override
  String get syncCredentialsEditDetails => 'Modificați datele de autentificare';

  @override
  String get syncCredentialsErrorConfigurationFailed =>
      'Autentificat, dar camera de sincronizare nu a putut fi creată. Reîncercați; dacă eșuează în continuare, verificați dacă contul are dreptul să creeze camere.';

  @override
  String get syncCredentialsErrorHomeserver =>
      'Introduceți serverul ca adresă web care începe cu https://.';

  @override
  String get syncCredentialsErrorLoginFailed =>
      'Serverul nu a acceptat aceste date de autentificare. Verificați adresa serverului, ID-ul Matrix și parola, apoi reîncercați.';

  @override
  String get syncCredentialsErrorPassword => 'Introduceți parola contului.';

  @override
  String get syncCredentialsErrorUser =>
      'Introduceți ID-ul Matrix complet, de exemplu @nume:example.com.';

  @override
  String get syncCredentialsFailedTitle => 'Autentificarea nu a funcționat';

  @override
  String get syncCredentialsHidePassword => 'Ascundeți parola';

  @override
  String get syncCredentialsHomeserverHint => 'https://matrix.example.com';

  @override
  String get syncCredentialsHomeserverLabel => 'Adresa serverului';

  @override
  String get syncCredentialsIntro =>
      'Lotti se autentifică și creează o cameră de sincronizare criptată în acel cont. Folosiți un cont dedicat sincronizării, nu unul cu care conversați.';

  @override
  String get syncCredentialsKeptOnDevice =>
      'Parola rămâne în stocarea securizată a acestui dispozitiv și Lotti nu o schimbă niciodată. O vede doar serverul pe care îl introduceți — și codurile de asociere pe care le creați ulterior pentru propriile dispozitive, care o conțin pentru ca și acestea să se poată autentifica.';

  @override
  String get syncCredentialsPasswordLabel => 'Parolă';

  @override
  String get syncCredentialsShowPassword => 'Afișați parola';

  @override
  String get syncCredentialsSubmit =>
      'Autentificare și configurare sincronizare';

  @override
  String get syncCredentialsTitle => 'Autentificați-vă cu contul dvs. Matrix';

  @override
  String get syncCredentialsUsePairingCode =>
      'Aveți un cod de asociere? Folosiți-l în schimb';

  @override
  String get syncCredentialsUserHint => '@nume:example.com';

  @override
  String get syncCredentialsUserLabel => 'ID Matrix';

  @override
  String get syncDeleteConfigConfirm => 'Opriți sincronizarea';

  @override
  String get syncDeleteConfigQuestion =>
      'Opriți sincronizarea pe acest dispozitiv?';

  @override
  String get syncDeviceRemovalInProgress => 'Se elimină dispozitivul…';

  @override
  String syncDevicesCount(num count, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de dispozitive pe $server',
      few: '$count dispozitive pe $server',
      one: '1 dispozitiv pe $server',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesJustJoined(String deviceName) {
    return '$deviceName tocmai s-a conectat și este verificat';
  }

  @override
  String get syncDevicesJustJoinedHint =>
      'Predați-i acum setările și istoricul mesajelor dumneavoastră.';

  @override
  String get syncDevicesKeylessHint =>
      'Asocierea nu a fost finalizată niciodată — dispozitivul poate fi doar eliminat.';

  @override
  String syncDevicesLastSeen(String date) {
    return 'Văzut ultima dată pe $date';
  }

  @override
  String get syncDevicesLoadFailed =>
      'Lista dispozitivelor nu a putut fi încărcată.';

  @override
  String get syncDevicesOnlyThisDevice =>
      'Niciun alt dispozitiv nu este autentificat.';

  @override
  String syncDevicesPaired(String date) {
    return 'Asociat pe $date';
  }

  @override
  String syncDevicesPausedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de dispozitive neverificate nu pot citi intrările noi — ștergeți-le sau verificați-le mai jos.',
      few:
          '$count dispozitive neverificate nu pot citi intrările noi — ștergeți-le sau verificați-le mai jos.',
      one: 'Un dispozitiv neverificat nu poate citi intrările noi — ștergeți-l sau verificați-l mai jos.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerDeleteOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de dispozitive neverificate nu pot citi intrările noi — ștergeți-le mai jos.',
      few:
          '$count dispozitive neverificate nu pot citi intrările noi — ștergeți-le mai jos.',
      one: 'Un dispozitiv neverificat nu poate citi intrările noi — ștergeți-l mai jos.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerVerifyOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count de dispozitive neverificate nu pot citi intrările noi — verificați-le mai jos.',
      few:
          '$count dispozitive neverificate nu pot citi intrările noi — verificați-le mai jos.',
      one: 'Un dispozitiv neverificat nu poate citi intrările noi — verificați-l mai jos.',
    );
    return '$_temp0';
  }

  @override
  String get syncDevicesStaleHint => 'Probabil nu mai este folosit';

  @override
  String get syncDevicesSyncResumed =>
      'Fiecare dispozitiv asociat poate citi din nou intrările dvs.';

  @override
  String get syncDevicesThisDeviceChip => 'Acest dispozitiv';

  @override
  String get syncDevicesUnverifiedChip => 'Neverificat';

  @override
  String get syncDevicesVerifiedChip => 'Verificat';

  @override
  String get syncDisconnectExplanation =>
      'Intrările dvs. rămân pe acest dispozitiv. Va fi deconectat de la contul de sincronizare și va avea nevoie de un cod nou pentru a sincroniza din nou. Celelalte dispozitive nu sunt afectate.';

  @override
  String get syncDisconnectFailed =>
      'Sincronizarea acestui dispozitiv nu a putut fi oprită. Verificați conexiunea și încercați din nou.';

  @override
  String get syncEntitiesConfirm => 'Începeți sincronizarea';

  @override
  String get syncEntitiesMessage =>
      'Alegeți datele pe care doriți să le sincronizați.';

  @override
  String get syncEntitiesSuccessDescription => 'Totul este actualizat.';

  @override
  String get syncEntitiesSuccessTitle => 'Sincronizare finalizată';

  @override
  String get syncHealthSubtitle =>
      'Verificați dacă dispozitivele dumneavoastră au aceleași date';

  @override
  String get syncHealthTitle => 'Starea sincronizării';

  @override
  String syncListCountSummary(String label, int itemCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount elemente',
      one: '1 element',
      zero: '0 elemente',
    );
    return '$label · $_temp0';
  }

  @override
  String get syncListPayloadKindLabel => 'Conținut';

  @override
  String get syncListUnknownPayload => 'Conținut necunoscut';

  @override
  String get syncManageSubscription => 'Gestionați abonamentul';

  @override
  String get syncManageSubscriptionFailed =>
      'Pagina abonamentului nu a putut fi deschisă. Încercați mai târziu.';

  @override
  String get syncNotLoggedInToast => 'Sincronizarea nu este conectată';

  @override
  String get syncPairBack => 'Înapoi';

  @override
  String get syncPairCameraDenied =>
      'Lotti are nevoie de acces la cameră pentru a scana. Permiteți-l în setările sistemului sau introduceți codul manual.';

  @override
  String get syncPairCameraRetry => 'Încercați din nou camera';

  @override
  String get syncPairCheckAgain => 'Verificați din nou';

  @override
  String get syncPairCheckCode =>
      'Noul dispozitiv afișează același cod înainte de a se conecta — comparați-le.';

  @override
  String get syncPairCheckCodeLabel => 'Cod de verificare';

  @override
  String get syncPairClipboardEmpty =>
      'Nu există nimic de lipit. Copiați mai întâi codul de asociere pe celălalt dispozitiv al dvs.';

  @override
  String get syncPairClipboardUnavailable =>
      'Clipboardul nu a putut fi citit. Lipiți codul direct în câmp.';

  @override
  String get syncPairConnectButton => 'Codurile coincid — conectați';

  @override
  String get syncPairDiscardCode => 'Nu coincid';

  @override
  String get syncPairedFirstDeviceBody =>
      'Este primul dispozitiv din contul dumneavoastră. Adăugați altul oricând doriți — tot ce scrieți aici îl va aștepta.';

  @override
  String get syncPairedFirstDeviceTitle =>
      'Sincronizarea este configurată pe acest dispozitiv';

  @override
  String get syncPairedSettingsStep =>
      'Categorii, obiceiuri, panouri și configurarea AI — trimise de pe celălalt dispozitiv după potrivirea emoji-urilor.';

  @override
  String get syncPairedSettingsStepFallback =>
      'Dacă l-ați închis, pe celălalt dispozitiv deschideți Setări → Setări sincronizare → Întreținere, alegeți Sincronizați măsurabilele, tablourile de bord, obiceiurile, categoriile și setările AI, apoi alegeți Istoricul mesajelor.';

  @override
  String get syncPairedSettingsStepTitle => 'Primiți setările dumneavoastră';

  @override
  String get syncPairedStepsLeft =>
      'Mai sunt doi pași până când acest dispozitiv vă poate citi jurnalul.';

  @override
  String get syncPairedVerifyFallback =>
      'Încă niciun emoji? Verificați din nou – sau deschideți Dispozitive și porniți de acolo.';

  @override
  String get syncPairedVerifyStep =>
      'Ambele dispozitive vor afișa șapte emoji-uri. Până când coincid, acest dispozitiv vede doar text criptat.';

  @override
  String get syncPairedVerifyStepDone =>
      'Emoji potrivite – acest dispozitiv vă poate citi înregistrările';

  @override
  String get syncPairedVerifyStepTitle => 'Confirmați emoji-urile';

  @override
  String get syncPairedVerifyWaiting => 'Se așteaptă apariția emoji-urilor…';

  @override
  String get syncPairEnterManually => 'Lipiți codul în schimb';

  @override
  String get syncPairEnterNewCode => 'Introduceți un cod nou';

  @override
  String get syncPairErrorMalformed =>
      'Acesta nu pare un cod de asociere. Verificați dacă l-ați copiat integral – pe celălalt dispozitiv apăsați din nou Copiați codul de asociere.';

  @override
  String get syncPairErrorVersion =>
      'Acest cod provine dintr-o altă versiune de Lotti. Actualizați ambele dispozitive și încercați din nou.';

  @override
  String get syncPairFirstDeviceHint =>
      'Nu există încă alt dispozitiv de pe care să copiați — primul cod vine din instrumentul de provizionare al serverului de sincronizare.';

  @override
  String get syncPairFirstDeviceHintWithAccount =>
      'Nu există încă alt dispozitiv de pe care să copiați. Primul cod vine din instrumentul de provizionare al serverului de sincronizare — sau săriți peste cod și autentificați-vă cu un cont Matrix.';

  @override
  String get syncPairFirstDeviceTitle => 'Configurați primul dispozitiv?';

  @override
  String get syncPairGoToDevices => 'Mergeți la Dispozitive';

  @override
  String get syncPairMismatchWarning =>
      'Coduri diferite înseamnă că acesta nu provine de pe dispozitivul dumneavoastră. Nu vă conectați — obțineți un cod nou de pe propriul dispozitiv.';

  @override
  String get syncPairOnlyOwnCode =>
      'Codul este o cheie către contul dumneavoastră. Folosiți doar un cod de pe propriul dispozitiv — codul altcuiva îi trimite tot ce scrieți.';

  @override
  String get syncPairOpenManual => 'Deschideți ghidul pentru primul dispozitiv';

  @override
  String get syncPairPasteTitle => 'Lipiți codul de asociere';

  @override
  String get syncPairRetryThisCode => 'Reîncercați acest cod';

  @override
  String get syncPairReviewIntro =>
      'Celălalt dispozitiv afișează un cod de control sub codul QR. Trebuie să fie exact acesta:';

  @override
  String get syncPairReviewTitle => 'Comparați înainte de a vă conecta';

  @override
  String get syncPairSameCodeQuestion => 'Același cod pe ambele ecrane?';

  @override
  String get syncPairScanHint =>
      'Îndreptați camera spre codul QR de la „Adăugați un dispozitiv” de pe celălalt dispozitiv.';

  @override
  String get syncPairScanLink => 'Aveți cameră? Scanați codul QR în schimb';

  @override
  String get syncPairScannerRejected =>
      'Acesta este codul pe care l-ați refuzat. Scanați codul afișat de propriul dispozitiv sau lipiți-l mai jos.';

  @override
  String get syncPairScanTitle => 'Scanați codul de asociere';

  @override
  String get syncPairShowEmoji => 'Afișați emoji-urile';

  @override
  String get syncPairSignInWithAccount => 'Autentificare cu un cont Matrix';

  @override
  String get syncPairWhereToFind =>
      'Se află pe celălalt dispozitiv, la „Adăugați un dispozitiv” — copiați-l acolo și lipiți-l aici.';

  @override
  String get syncPayloadAgentBundle => 'Pachet agent';

  @override
  String get syncPayloadAgentEntity => 'Entitate agent';

  @override
  String get syncPayloadAgentLink => 'Legătură agent';

  @override
  String get syncPayloadAgentWakeCoordination =>
      'Coordonarea activărilor agentului';

  @override
  String get syncPayloadAiConfig => 'Configurare AI';

  @override
  String get syncPayloadAiConfigDelete => 'Ștergere configurare AI';

  @override
  String get syncPayloadBackfillRequest => 'Cerere de completare';

  @override
  String get syncPayloadBackfillResponse => 'Răspuns de completare';

  @override
  String get syncPayloadCompanionCustomization => 'Aspectul însoțitorului';

  @override
  String get syncPayloadConfigFlag => 'Indicator de configurare';

  @override
  String get syncPayloadConsumptionEvent => 'Consum AI';

  @override
  String get syncPayloadDailyOsUserName => 'Nume Daily OS';

  @override
  String get syncPayloadDeepBackfillInventory =>
      'Inventar pentru completarea aprofundată';

  @override
  String get syncPayloadDeepBackfillRequest =>
      'Cerere de completare aprofundată';

  @override
  String get syncPayloadEmbeddingVectors => 'Vectori de încorporare';

  @override
  String get syncPayloadEntityDefinition => 'Definiție entitate';

  @override
  String get syncPayloadEntryLink => 'Link intrare';

  @override
  String get syncPayloadGitHubAccount => 'Cont GitHub';

  @override
  String get syncPayloadJournalEntity => 'Intrare jurnal';

  @override
  String get syncPayloadMediaRequest => 'Cerere de fișiere media';

  @override
  String get syncPayloadNotification => 'Notificare';

  @override
  String get syncPayloadNotificationStateUpdate =>
      'Actualizare stare notificare';

  @override
  String get syncPayloadOutboxBundle => 'Pachet din căsuța de trimitere';

  @override
  String get syncPayloadSavedTaskFilter => 'Filtru de sarcini salvat';

  @override
  String get syncPayloadSavedTaskFilterDelete =>
      'Ștergere filtru de sarcini salvat';

  @override
  String get syncPayloadSyncNodeProfile => 'Profilul nodului de sincronizare';

  @override
  String get syncPayloadThemingSelection => 'Selecție temă';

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
    return 'Intrare: $count';
  }

  @override
  String syncQueueOutgoingSemanticLabel(int count) {
    return 'Ieșire: $count';
  }

  @override
  String syncReauthExplanation(String deviceName) {
    return 'Serverul de sincronizare nu a acceptat parola salvată. Introduceți parola actuală a contului de sincronizare pentru a elimina $deviceName.';
  }

  @override
  String get syncReauthInvalidPassword =>
      'Această parolă nu a funcționat. Verificați-o și încercați din nou.';

  @override
  String get syncReauthPasswordLabel => 'Parola contului de sincronizare';

  @override
  String get syncReauthTitle => 'Confirmați-vă identitatea';

  @override
  String get syncSetupCta => 'Configurați sincronizarea';

  @override
  String get syncSetupEmptyFootnote =>
      'Rulează pe propriul server de sincronizare · nimic nu părăsește dispozitivele dumneavoastră necriptat';

  @override
  String get syncSetupEmptyFootnoteHosted =>
      'Propriul server de sincronizare sau Lotti Sync · nimic nu părăsește dispozitivele dumneavoastră necriptat';

  @override
  String get syncSetupEmptyHint =>
      'Jurnalul dumneavoastră pe fiecare dispozitiv pe care îl dețineți. Criptat integral, doar între dispozitivele dumneavoastră — fără cont în cloud.';

  @override
  String get syncSetupEmptyTitle => 'Sincronizați-vă dispozitivele';

  @override
  String get syncSetupUseAccountLink =>
      'Autentificați-vă în schimb cu un cont Matrix';

  @override
  String get syncStepAiSettings => 'Setări AI';

  @override
  String get syncStepCategories => 'Categorii';

  @override
  String get syncStepDashboards => 'Tablouri de bord';

  @override
  String get syncStepHabits => 'Obiceiuri';

  @override
  String get syncStepLabels => 'Etichete';

  @override
  String get syncStepMeasurables => 'Măsurabile';

  @override
  String get syncStepPreferences => 'Temă, salut și opțiuni';

  @override
  String get syncStepSavedTaskFilters => 'Filtre de sarcini salvate';

  @override
  String get syncStepSpeechDictionary => 'Dicționar vocal';

  @override
  String get syncSubscribeAnnual => 'Abonați-vă anual';

  @override
  String get syncSubscribeAwaiting =>
      'Finalizați plata în browser. Acest ecran continuă de la sine imediat ce plata ajunge.';

  @override
  String get syncSubscribeClaiming =>
      'Plata a fost primită. Se configurează contul de sincronizare…';

  @override
  String get syncSubscribeEntry => 'Obțineți Lotti Sync';

  @override
  String get syncSubscribeErrorAlreadySetUp =>
      'Contul acestui abonament este deja configurat. Adăugați acest dispozitiv de pe unul dintre dispozitivele care se sincronizează deja.';

  @override
  String get syncSubscribeErrorBrowser =>
      'Nu s-a putut deschide niciun browser pentru plată.';

  @override
  String get syncSubscribeErrorInvalidBundle =>
      'Această aplicație a refuzat contul livrat de abonamentul dumneavoastră. Actualizați Lotti și încercați din nou.';

  @override
  String get syncSubscribeErrorOffline =>
      'Lotti Sync nu a putut fi contactat. Verificați conexiunea și încercați din nou.';

  @override
  String get syncSubscribeErrorService =>
      'Lotti Sync nu a putut finaliza acum. Încercați din nou peste câteva minute.';

  @override
  String get syncSubscribeExpired =>
      'Plata a expirat înainte de a fi efectuată. Alegeți un abonament pentru a începe din nou.';

  @override
  String get syncSubscribeFootnote =>
      'Plata se face cu cardul sau prin PayPal, prin Paddle, furnizorul nostru de plăți. Puteți anula oricând.';

  @override
  String get syncSubscribeIntro =>
      'Lotti găzduiește sincronizarea dintre dispozitivele dumneavoastră. Totul rămâne criptat integral, astfel încât doar dispozitivele dumneavoastră — nici măcar Lotti — pot citi înregistrările.';

  @override
  String get syncSubscribeMonthly => 'Abonați-vă lunar';

  @override
  String get syncSubscribeOpening => 'Se deschide plata securizată…';

  @override
  String get syncSubscribeReopen => 'Redeschideți plata';

  @override
  String get syncSubscribeTitle => 'Lotti Sync';

  @override
  String get syncVerifiedCelebrationBody =>
      'De acum înainte, tot ce scrieți se sincronizează — criptat integral, de la un dispozitiv la altul.';

  @override
  String get syncVerifiedCelebrationTitle =>
      'Dispozitivele dumneavoastră au încredere unul în celălalt';

  @override
  String get syncVerifyModalTitle => 'Confirmați dispozitivul';

  @override
  String get syncVerifyPromptLine1 => 'Ambele ecrane afișează șapte emoji-uri.';

  @override
  String get syncVerifyPromptQuestion =>
      'Aceleași emoji-uri, în aceeași ordine?';

  @override
  String get syncVerifyStaleConfirm => 'Verificați oricum';

  @override
  String syncVerifyStaleMessage(String deviceName) {
    return '$deviceName nu a mai dat semne de ceva vreme. Verificarea funcționează doar cât timp este pornit, online și are Lotti deschis — altfel verificarea cu emoji așteaptă un răspuns care nu mai vine.';
  }

  @override
  String get syncVerifyStaleTitle =>
      'Este posibil ca acest dispozitiv să fie offline';

  @override
  String get syncVerifyTheyDiffer => 'Diferă — anulați';

  @override
  String get syncVerifyTheyMatch => 'Coincid';

  @override
  String get syncWizardStepCheck => 'Verificați';

  @override
  String get syncWizardStepConnect => 'Conectați';

  @override
  String get syncWizardStepGetCode => 'Obțineți codul';

  @override
  String syncWizardStepStatus(int step, String label) {
    return 'Pasul $step din 3: $label';
  }

  @override
  String systemHealthAnalyzedWindow(String start, String end) {
    return 'Analizat $start → $end';
  }

  @override
  String get systemHealthChooseModelTitle => 'Alegeți modelul';

  @override
  String get systemHealthCopiedToast =>
      'Raport copiat. Tiparele cunoscute de date personale au fost eliminate.';

  @override
  String get systemHealthCopyButton => 'Copiați raportul';

  @override
  String get systemHealthCustomFromLabel => 'De la';

  @override
  String get systemHealthCustomToLabel => 'Până la';

  @override
  String get systemHealthDescription =>
      'Parcurge fișierele jurnal de pe acest dispozitiv în căutarea erorilor, avertismentelor și interogărilor lente, elimină tiparele cunoscute de date personale și scrie un raport scurt pe care îl puteți lipi într-un asistent de programare.';

  @override
  String get systemHealthDomainsDescription =>
      'Domeniile activate aici sunt cele analizate, aceeași setare care decide ce se jurnalizează. Interogările lente sunt incluse când jurnalizarea lor este activă.';

  @override
  String get systemHealthDomainsTitle => 'Domenii de jurnalizare';

  @override
  String get systemHealthFailedTitle => 'Analiza a eșuat';

  @override
  String systemHealthGeneratedAt(String time) {
    return 'Generat $time';
  }

  @override
  String get systemHealthHideDigest => 'Ascundeți rezumatul';

  @override
  String get systemHealthModelDescription =>
      'Scrie constatările pe baza rezumatului anonimizat. Propune modelul de raționament al profilului dvs. implicit.';

  @override
  String get systemHealthModelNone => 'Doar rezumat, fără model';

  @override
  String get systemHealthModelNoneDescription =>
      'Setați un profil de inferență implicit sau adăugați un model text agentic pentru a obține constatări.';

  @override
  String get systemHealthModelTitle => 'Model';

  @override
  String get systemHealthPresetCustom => 'Personalizat';

  @override
  String get systemHealthPresetLast14Days => '14 zile';

  @override
  String get systemHealthPresetLast24Hours => '24 h';

  @override
  String get systemHealthPresetLast7Days => '7 zile';

  @override
  String get systemHealthPreviousReportsDescription =>
      'Fiecare raport este păstrat pe acest dispozitiv. Atingeți unul pentru a-l afișa din nou.';

  @override
  String get systemHealthPreviousReportsTitle => 'Rapoarte anterioare';

  @override
  String get systemHealthRangeTitle => 'Interval de timp';

  @override
  String get systemHealthReportTitle => 'Raport';

  @override
  String get systemHealthRunButton => 'Rulați analiza';

  @override
  String systemHealthSavedTo(String path) {
    return 'Salvat în $path';
  }

  @override
  String get systemHealthShowDigest => 'Afișați rezumatul';

  @override
  String get taskActionBarAudioRecordingActive =>
      'Înregistrare audio în desfășurare';

  @override
  String get taskActionBarMoreActions => 'Mai multe acțiuni';

  @override
  String get taskActionBarOpenRunningTimer => 'Deschideți cronometrul activ';

  @override
  String get taskActionBarStopTracking => 'Opriți cronometrul';

  @override
  String get taskActionBarTrackTime => 'Înregistrați timpul';

  @override
  String get taskAgentAssignHint =>
      'Redactează pași și rezumate cu IA încorporată.';

  @override
  String get taskAgentAttributionUnavailable =>
      'Atribuirea nu este disponibilă';

  @override
  String get taskAgentAutomaticUpdatesLabel => 'Actualizări automate';

  @override
  String get taskAgentAutomaticUpdatesNeedsSetup =>
      'Alegeți o configurare AI înainte de a activa actualizările automate.';

  @override
  String get taskAgentCancelTimerTooltip =>
      'Anulați actualizarea automată în așteptare';

  @override
  String get taskAgentChangeSetupTooltip => 'Modificați configurația AI';

  @override
  String get taskAgentChooseModel => 'Alegeți un model de raționament';

  @override
  String get taskAgentChooseProfile => 'Alegeți un profil de inferență';

  @override
  String taskAgentCountdownTooltip(String countdown) {
    return 'Următoarea rulare automată în $countdown';
  }

  @override
  String get taskAgentCreateChipLabel => 'Atribuiți agent';

  @override
  String taskAgentCreateError(String error) {
    return 'Eroare la crearea agentului: $error';
  }

  @override
  String get taskAgentCurrentSetupHeader => 'Configurarea curentă';

  @override
  String get taskAgentCurrentSetupLabel => 'Configurarea curentă';

  @override
  String get taskAgentDirectModelOverride => 'Înlocuire directă a modelului';

  @override
  String get taskAgentDisableConfirmAction => 'Dezactivați';

  @override
  String get taskAgentDisableConfirmBody =>
      'Raportul curent rămâne vizibil, dar agentul nu poate rula până când alegeți o configurare.';

  @override
  String get taskAgentDisableConfirmTitle =>
      'Dezactivați AI pentru acest agent?';

  @override
  String get taskAgentInferenceProfileLabel => 'Profil de inferență';

  @override
  String get taskAgentModelPickerTitle => 'Alegeți modelul de raționament';

  @override
  String taskAgentNextUpdateIn(String countdown) {
    return 'Următoarea actualizare în $countdown';
  }

  @override
  String taskAgentNextUpdateInShort(String countdown) {
    return 'în $countdown';
  }

  @override
  String get taskAgentNoAiSetup => 'Fără configurare AI';

  @override
  String get taskAgentNoAiSetupDescription =>
      'Opriți inferența până când alegeți un profil sau un model.';

  @override
  String get taskAgentNoModelsAvailable =>
      'Nu există modele de raționament compatibile';

  @override
  String get taskAgentNoProfilesAvailable =>
      'Nu există profiluri disponibile pe acest dispozitiv';

  @override
  String get taskAgentNoProfileSelected => 'Nicio configurare AI';

  @override
  String get taskAgentNoProfileSelectedDescription =>
      'Alegeți o configurare salvată sau un model înainte ca agentul să poată rula.';

  @override
  String taskAgentProfileChangedToast(String profile) {
    return '$profile va fi utilizat pentru toate actualizările viitoare ale agentului până când îl schimbați.';
  }

  @override
  String get taskAgentProfileDefaultBadge => 'Modelul implicit al profilului';

  @override
  String get taskAgentReportOutdatedTitle => 'Acest rezumat nu mai este actual';

  @override
  String get taskAgentReportUpToDate => 'Rezumatul este actualizat';

  @override
  String get taskAgentRouteVia => 'prin';

  @override
  String get taskAgentRunNowTooltip => 'Rulează acum';

  @override
  String get taskAgentSavingSetup => 'Se salvează configurarea agentului';

  @override
  String taskAgentSetupAndReportSemantics(String identity) {
    return 'Acest raport și configurarea curentă folosesc $identity. Activați pentru a modifica configurarea.';
  }

  @override
  String get taskAgentSetupBroken =>
      'Configurarea AI selectată nu este disponibilă';

  @override
  String taskAgentSetupChangedToast(String model) {
    return '$model va fi folosit pentru toate actualizările viitoare până când îl schimbați.';
  }

  @override
  String get taskAgentSetupChoiceHelp =>
      'Alegeți un profil pentru valorile implicite sau înlocuiți doar modelul de raționament.';

  @override
  String get taskAgentSetupOriginCategory =>
      'Copiată din configurarea implicită a categoriei la crearea agentului';

  @override
  String get taskAgentSetupOriginDisabled => 'Dezactivată';

  @override
  String get taskAgentSetupOriginLegacy => 'Configurare veche';

  @override
  String get taskAgentSetupOriginTemplate => 'Copiată din șablon';

  @override
  String get taskAgentSetupOriginUser =>
      'Ați ales această configurare pentru acest agent';

  @override
  String get taskAgentSetupPersistenceDescription =>
      'Modificările se aplică tuturor actualizărilor viitoare până când le schimbați din nou.';

  @override
  String taskAgentSetupSemantics(String identity) {
    return 'Configurarea curentă: $identity. Activați pentru a o modifica.';
  }

  @override
  String get taskAgentSetupTitle => 'Configurarea agentului';

  @override
  String get taskAgentSkipScheduledUpdate => 'Omiteți o dată';

  @override
  String get taskAgentStatusOutOfDate => 'Neactualizat';

  @override
  String get taskAgentStatusUpToDate => 'La zi';

  @override
  String get taskAgentThinkingModelLabel => 'Model de raționament';

  @override
  String get taskAgentThisReportHeader => 'Acest raport';

  @override
  String get taskAgentTurnOffSetup => 'Dezactivați AI pentru acest agent';

  @override
  String get taskAgentUpdateNow => 'Actualizați acum';

  @override
  String get taskAgentUpdatesOnChange => 'Se actualizează la modificări';

  @override
  String get taskAgentUseCategoryDefault =>
      'Copiați configurarea implicită a categoriei';

  @override
  String get taskAgentUseCategoryDefaultDescription =>
      'Copiați configurarea curentă a categoriei. Modificările ulterioare ale categoriei nu vor afecta acest agent.';

  @override
  String get taskAgentUseProfileDefault =>
      'Folosiți modelul implicit al profilului';

  @override
  String taskBlockedByChipLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Blocată de $count sarcini',
      one: 'Blocată de 1 sarcină',
    );
    return '$_temp0';
  }

  @override
  String taskBlockedByChipTooltip(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Atingeți pentru $count blocaje',
      one: 'Blocată de $title',
    );
    return '$_temp0';
  }

  @override
  String get taskBlockedByUnresolvedLabel =>
      'Sarcina blocantă nu a fost încă sincronizată';

  @override
  String get taskBlockedInCycleChipLabel => 'Blocată într-un ciclu';

  @override
  String get taskBlockedInCycleTooltip =>
      'Această sarcină face parte dintr-un ciclu de blocare: prin sarcinile care o blochează, ajunge să depindă de ea însăși. Închideți o sarcină din ciclu sau eliminați una dintre legăturile sale pentru a-l întrerupe.';

  @override
  String taskBlockedReason(String title) {
    return 'Blocată de: $title';
  }

  @override
  String get taskBlockerPickerTitle => 'Ce o blochează?';

  @override
  String get taskCategoryAllLabel => 'toate';

  @override
  String get taskCategoryLabel => 'Categorie:';

  @override
  String get taskCategoryUnassignedLabel => 'neatribuit';

  @override
  String get taskDetailLoadFailed => 'Această sarcină nu a putut fi încărcată';

  @override
  String get taskDetailNotFound => 'Această sarcină nu mai există';

  @override
  String get taskDetailRetry => 'Încercați din nou';

  @override
  String get taskDocumentsAddAction => 'Scrieți un document';

  @override
  String get taskDocumentsAddActionHint =>
      'Spuneți în chat de ce aveți nevoie sau scrieți-l dvs.';

  @override
  String get taskDocumentsClose => 'Închideți documentul';

  @override
  String get taskDocumentsCopied => 'Markdown copiat';

  @override
  String get taskDocumentsCopy => 'Copiați ca Markdown';

  @override
  String get taskDocumentsCopyText => 'Copiați textul';

  @override
  String get taskDocumentsCurrent => 'Actuală';

  @override
  String get taskDocumentsDeleteMessage =>
      'Documentul și toate versiunile sale sunt eliminate din această sarcină, pe toate dispozitivele.';

  @override
  String get taskDocumentsDeleteTitle => 'Ștergeți acest document?';

  @override
  String get taskDocumentsEdit => 'Editați documentul';

  @override
  String get taskDocumentsEditAction => 'Editați';

  @override
  String get taskDocumentsEmpty =>
      'Note, specificații, scrisori: scrieți-le dvs. sau cereți să fie scrise.';

  @override
  String get taskDocumentsGone => 'Acest document a fost șters.';

  @override
  String get taskDocumentsHistory => 'Versiuni';

  @override
  String get taskDocumentsModelUnknown => 'un model care nu a fost înregistrat';

  @override
  String get taskDocumentsMore => 'Mai multe';

  @override
  String get taskDocumentsNew => 'Document nou';

  @override
  String get taskDocumentsNoText => 'Încă nu există text';

  @override
  String get taskDocumentsRestored => 'Versiune restaurată';

  @override
  String get taskDocumentsRestoredByYou => 'Restaurat de dvs.';

  @override
  String get taskDocumentsRestoreStale =>
      'Între timp a apărut o versiune mai nouă. Consultați-o, apoi restaurați din nou.';

  @override
  String get taskDocumentsStale =>
      'Acest document s-a modificat în timp ce îl editați. Salvați din nou pentru a vă păstra textul; cealaltă versiune rămâne în Versiuni.';

  @override
  String get taskDocumentsTextHint => 'Începeți să scrieți';

  @override
  String get taskDocumentsTextLabel => 'Text';

  @override
  String get taskDocumentsTextUnavailable =>
      'Textul nu este încă disponibil pe acest dispozitiv';

  @override
  String get taskDocumentsTitle => 'Documente';

  @override
  String get taskDocumentsTitleLabel => 'Titlu';

  @override
  String get taskDocumentsUntitled => 'Fără titlu';

  @override
  String taskDocumentsVersion(int number) {
    return 'v$number';
  }

  @override
  String get taskDocumentsWrittenByAgent => 'Scris de agent';

  @override
  String taskDocumentsWrittenByModel(String model) {
    return 'Scris de $model';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModel(
    String model,
    String changer,
  ) {
    return 'Scris de $model, modificat de $changer';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModelAndYou(
    String model,
    String changer,
  ) {
    return 'Scris de $model, modificat de $changer și de dvs.';
  }

  @override
  String taskDocumentsWrittenByModelEditedByYou(String model) {
    return 'Scris de $model, editat de dvs.';
  }

  @override
  String get taskDocumentsWrittenByYou => 'Scris de dvs.';

  @override
  String taskDocumentsWrittenByYouChangedByModel(String model) {
    return 'Scris de dvs., modificat de $model';
  }

  @override
  String get taskDueDateLabel => 'Data scadenței';

  @override
  String taskDueDateWithDate(String date) {
    return 'Scadent: $date';
  }

  @override
  String taskDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Scadent în $days zile',
      one: 'Scadent mâine',
    );
    return '$_temp0';
  }

  @override
  String get taskDueToday => 'Scadent astăzi';

  @override
  String get taskDueTomorrow => 'Scadent mâine';

  @override
  String get taskDueYesterday => 'Scadent ieri';

  @override
  String get taskEditTitleLabel => 'Editați titlul sarcinii';

  @override
  String get taskEstimateLabel => 'Timp estimat:';

  @override
  String get taskEstimateModalTitle => 'Timp estimat';

  @override
  String taskEstimateProgressLabel(String tracked, String estimate) {
    return '$tracked din $estimate';
  }

  @override
  String get taskEstimateQuickPickHint => 'Apăsați pentru a salva și a închide';

  @override
  String taskEstimateQuickPickSemanticsLabel(String duration) {
    return 'Setați estimarea la $duration';
  }

  @override
  String taskEstimateTooltip(String tracked, String estimate) {
    return 'Timp înregistrat: $tracked din $estimate estimat';
  }

  @override
  String get taskFirstRunAddChecklist => 'Adăugați o listă de verificare';

  @override
  String get taskFirstRunAddChecklistHint => 'Adaugă o listă de pași bifabili.';

  @override
  String get taskFirstRunAssignAgent => 'Atribuiți un agent';

  @override
  String get taskFirstRunRecordAudio => 'Înregistrați o notă vocală';

  @override
  String get taskFirstRunRecordAudioHint =>
      'Deschide reportofonul fără a porni înregistrarea.';

  @override
  String get taskFirstRunWriteNote => 'Scrieți o notă';

  @override
  String get taskFirstRunWriteNoteHint =>
      'Adaugă o notă legată pentru detalii și gânduri.';

  @override
  String get taskGoalsPickerTitle =>
      'Obiectivele pe care le servește această sarcină';

  @override
  String get taskGoalsSaveFailed =>
      'Obiectivele acestei sarcini nu au putut fi actualizate.';

  @override
  String get taskHistoryTitle => 'Istoric';

  @override
  String taskLabelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de etichete',
      few: '$count etichete',
      one: '1 etichetă',
    );
    return '$_temp0';
  }

  @override
  String taskLabelsMoreCount(int count) {
    return '+$count';
  }

  @override
  String get taskLabelsShowFewer => 'Afișați mai puține';

  @override
  String get taskLanguageArabic => 'Arabă';

  @override
  String get taskLanguageBengali => 'Bengaleză';

  @override
  String get taskLanguageBulgarian => 'Bulgară';

  @override
  String get taskLanguageCatalan => 'Catalană';

  @override
  String get taskLanguageChinese => 'Chineză';

  @override
  String get taskLanguageCroatian => 'Croată';

  @override
  String get taskLanguageCzech => 'Cehă';

  @override
  String get taskLanguageDanish => 'Daneză';

  @override
  String get taskLanguageDutch => 'Olandeză';

  @override
  String get taskLanguageEnglish => 'Engleză';

  @override
  String get taskLanguageEstonian => 'Estonă';

  @override
  String get taskLanguageFinnish => 'Finlandeză';

  @override
  String get taskLanguageFrench => 'Franceză';

  @override
  String get taskLanguageGerman => 'Germană';

  @override
  String get taskLanguageGreek => 'Greacă';

  @override
  String get taskLanguageHebrew => 'Ebraică';

  @override
  String get taskLanguageHindi => 'Hindi';

  @override
  String get taskLanguageHungarian => 'Maghiară';

  @override
  String get taskLanguageIgbo => 'Igbo';

  @override
  String get taskLanguageIndonesian => 'Indoneziană';

  @override
  String get taskLanguageItalian => 'Italiană';

  @override
  String get taskLanguageJapanese => 'Japoneză';

  @override
  String get taskLanguageKorean => 'Coreeană';

  @override
  String get taskLanguageLabel => 'Limbă';

  @override
  String get taskLanguageLatvian => 'Letonă';

  @override
  String get taskLanguageLithuanian => 'Lituaniană';

  @override
  String get taskLanguageNigerianPidgin => 'Pidgin nigerian';

  @override
  String get taskLanguageNorwegian => 'Norvegiană';

  @override
  String get taskLanguagePolish => 'Poloneză';

  @override
  String get taskLanguagePortuguese => 'Portugheză';

  @override
  String get taskLanguageRomanian => 'Română';

  @override
  String get taskLanguageRussian => 'Rusă';

  @override
  String get taskLanguageSelectedLabel => 'Limba curentă';

  @override
  String get taskLanguageSerbian => 'Sârbă';

  @override
  String get taskLanguageSetAction => 'Setați limba';

  @override
  String get taskLanguageSlovak => 'Slovacă';

  @override
  String get taskLanguageSlovenian => 'Slovenă';

  @override
  String get taskLanguageSpanish => 'Spaniolă';

  @override
  String get taskLanguageSwahili => 'Swahili';

  @override
  String get taskLanguageSwedish => 'Suedeză';

  @override
  String get taskLanguageThai => 'Thailandeză';

  @override
  String get taskLanguageTurkish => 'Turcă';

  @override
  String get taskLanguageTwi => 'Twi';

  @override
  String get taskLanguageUkrainian => 'Ucraineană';

  @override
  String get taskLanguageVietnamese => 'Vietnameză';

  @override
  String get taskLanguageYoruba => 'Yoruba';

  @override
  String get taskMetaAiSpendLabel => 'Cheltuieli AI';

  @override
  String get taskMetaDetailsButton => 'Detalii';

  @override
  String get taskMetaDueDateLabel => 'Data scadenței';

  @override
  String get taskMetaEstimateLabel => 'Estimare';

  @override
  String get taskMetaGoalsLabel => 'Obiective';

  @override
  String get taskMetaLabelsLabel => 'Etichete';

  @override
  String get taskMetaPeopleLabel => 'Persoane';

  @override
  String get taskMetaPriorityLabel => 'Prioritate';

  @override
  String get taskMetaSheetTitle => 'Detaliile sarcinii';

  @override
  String get taskMetaValueNotSet => 'Nesetat';

  @override
  String get taskNoDueDateLabel => 'Fără dată scadentă';

  @override
  String get taskNoEstimateLabel => 'Fără estimare';

  @override
  String taskOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Întârziat cu $days zile',
      one: 'Întârziat cu 1 zi',
    );
    return '$_temp0';
  }

  @override
  String taskPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de persoane',
      few: '$count persoane',
      one: '1 persoană',
    );
    return '$_temp0';
  }

  @override
  String get taskPeoplePickerTitle => 'Persoanele acestei sarcini';

  @override
  String get taskPeopleSaveFailed =>
      'Persoanele acestei sarcini nu au putut fi actualizate.';

  @override
  String get taskPreviewNoSummary => 'Încă nu există un rezumat.';

  @override
  String get taskPreviewOpenTask => 'Deschideți sarcina';

  @override
  String get taskPriorityHigh => 'Ridicată';

  @override
  String get taskPriorityLow => 'Scăzută';

  @override
  String get taskPriorityMedium => 'Medie';

  @override
  String taskPriorityTooltip(String priority) {
    return 'Prioritate: $priority';
  }

  @override
  String get taskPriorityUrgent => 'Urgentă';

  @override
  String get tasksAddLabelButton => 'Adăugați o etichetă';

  @override
  String get tasksAgentFilterAll => 'Toate';

  @override
  String get tasksAgentFilterHasAgent => 'Cu agent';

  @override
  String get tasksAgentFilterNoAgent => 'Fără agent';

  @override
  String get tasksAgentFilterTitle => 'Agent';

  @override
  String tasksCompactFilterCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de filtre',
      few: '$count filtre',
      one: '$count filtru',
    );
    return '$_temp0';
  }

  @override
  String get tasksDueViewDueToday => 'Scadente astăzi';

  @override
  String get tasksDueViewOverdue => 'Restante';

  @override
  String get tasksDueViewsSemantics => 'Vizualizări după termen';

  @override
  String get tasksEmptyClearFilters => 'Ștergeți filtrele';

  @override
  String get tasksEmptyClearSearch => 'Ștergeți căutarea';

  @override
  String get tasksEmptyFilterMiss =>
      'Nicio sarcină nu corespunde acestor filtre';

  @override
  String get tasksEmptyNoOpenTasks => 'Nicio sarcină deschisă';

  @override
  String tasksEmptySearchMiss(String query) {
    return 'Nimic nu corespunde cu „$query”';
  }

  @override
  String get taskSetCategoryLabel => 'Setați categoria';

  @override
  String get taskSetDueDateLabel => 'Stabiliți termenul';

  @override
  String get taskSetEstimateLabel => 'Adăugați o estimare';

  @override
  String get tasksFilterApplyTitle => 'Aplicați filtrul';

  @override
  String get tasksFilterClearAll => 'Ștergeți tot';

  @override
  String get tasksFilterIgnoredBySearch =>
      'Căutarea nu ține cont de acest filtru';

  @override
  String get tasksFilterTitle => 'Filtrați sarcinile';

  @override
  String get taskShowcaseAudio => 'Audio';

  @override
  String taskShowcaseCompletedCount(int completed, int total) {
    return '$completed / $total finalizate';
  }

  @override
  String taskShowcaseDueDate(String date) {
    return 'Termen: $date';
  }

  @override
  String get taskShowcaseJumpToSection => 'Salt la secțiune';

  @override
  String get taskShowcaseLinked => 'Legat';

  @override
  String get taskShowcaseNoResults =>
      'Nicio sarcină nu corespunde căutării dvs.';

  @override
  String get taskShowcaseReadMore => 'Citiți mai mult';

  @override
  String taskShowcaseRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de înregistrări',
      few: '$count înregistrări',
      one: '1 înregistrare',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sarcini',
      few: '$count sarcini',
      one: '1 sarcină',
    );
    return '$_temp0';
  }

  @override
  String get taskShowcaseTaskDescription => 'Descrierea sarcinii';

  @override
  String get taskShowcaseTimeTracker => 'Urmărire timp';

  @override
  String get taskShowcaseTodo => 'De făcut';

  @override
  String get taskShowcaseTodos => 'De făcut';

  @override
  String get tasksLabelFilterAll => 'Toate';

  @override
  String get tasksLabelFilterTitle => 'Etichetă';

  @override
  String get tasksLabelFilterUnlabeled => 'Fără etichetă';

  @override
  String get tasksLabelsDialogClose => 'Închideți';

  @override
  String get tasksLabelsSheetApply => 'Aplicați';

  @override
  String get tasksLabelsSheetSearchHint => 'Căutați etichete…';

  @override
  String get tasksLabelsUpdateFailed => 'Eșec la actualizarea etichetelor';

  @override
  String get tasksListCompactModeTooltip => 'Listă compactă';

  @override
  String get tasksListExpandedModeTooltip => 'Listă detaliată';

  @override
  String get tasksListLoadFailed =>
      'Sarcinile dumneavoastră nu au putut fi încărcate';

  @override
  String get tasksListRetry => 'Încercați din nou';

  @override
  String get tasksPriorityFilterAll => 'Toate';

  @override
  String get tasksPriorityFilterTitle => 'Prioritate';

  @override
  String get tasksPriorityP0Description => 'Urgentă (Cât mai curând)';

  @override
  String get tasksPriorityP1Description => 'Ridicată (Curând)';

  @override
  String get tasksPriorityP2Description => 'Medie (Implicit)';

  @override
  String get tasksPriorityP3Description => 'Scăzută (Când se poate)';

  @override
  String get tasksPriorityPickerTitle => 'Selectați prioritatea';

  @override
  String get tasksQuickFilterUnassignedLabel => 'Neatribuit';

  @override
  String get tasksSavedFilterDeleteConfirmTooltip =>
      'Apăsați din nou pentru a șterge';

  @override
  String get tasksSavedFilterDeleteTooltip => 'Ștergeți filtrul salvat';

  @override
  String get tasksSavedFilterDragHandleSemantics => 'Trageți pentru a reordona';

  @override
  String get tasksSavedFilterDueTodayMarker =>
      'Conține sarcini scadente astăzi';

  @override
  String get tasksSavedFilterOverdueMarker => 'Conține sarcini restante';

  @override
  String get tasksSavedFilterRenameSemantics => 'Redenumiți filtrul salvat';

  @override
  String get tasksSavedFiltersAllShort => 'Toate';

  @override
  String get tasksSavedFiltersAllTasks => 'Toate sarcinile';

  @override
  String get tasksSavedFiltersCustom => 'Personalizat';

  @override
  String get tasksSavedFiltersDeleteConfirmAction => 'Ștergeți';

  @override
  String tasksSavedFiltersDeleteConfirmMessage(String name) {
    return 'Ștergeți filtrul salvat „$name”? Această acțiune nu poate fi anulată.';
  }

  @override
  String tasksSavedFiltersDeleteConfirmNamed(String name) {
    return 'Confirmați ștergerea $name';
  }

  @override
  String tasksSavedFiltersDeleteNamed(String name) {
    return 'Ștergeți $name';
  }

  @override
  String get tasksSavedFiltersDone => 'Gata';

  @override
  String get tasksSavedFiltersEdit => 'Editați';

  @override
  String get tasksSavedFiltersFilterNameLabel => 'Numele filtrului';

  @override
  String get tasksSavedFiltersGroupSemantics => 'Filtre de sarcini';

  @override
  String get tasksSavedFiltersManageTooltip => 'Gestionați filtrele de sarcini';

  @override
  String tasksSavedFiltersPinNamed(String name) {
    return 'Fixați $name';
  }

  @override
  String get tasksSavedFiltersPinnedOnly => 'Doar fixate';

  @override
  String get tasksSavedFiltersPinnedOnlyEmpty =>
      'Nu aveți încă filtre fixate. Dezactivați „Doar fixate” și fixați filtrele pe care doriți să le aveți la vedere.';

  @override
  String get tasksSavedFiltersRailButton => 'Vizualizări';

  @override
  String tasksSavedFiltersRenameNamed(String name) {
    return 'Redenumiți $name';
  }

  @override
  String get tasksSavedFiltersReorderHelper =>
      'Trageți pentru a stabili ordinea. Primele cinci filtre apar în bara laterală.';

  @override
  String get tasksSavedFiltersReorderHelperPinned =>
      'Trageți pentru a stabili ordinea. Filtrele fixate apar în bara laterală.';

  @override
  String get tasksSavedFiltersSaveAsNewButtonLabel => 'Salvați ca filtru nou…';

  @override
  String get tasksSavedFiltersSaveAsNewDescription =>
      'Păstrați filtrul existent neschimbat și creați unul separat.';

  @override
  String get tasksSavedFiltersSaveAsNewTitle => 'Salvați ca filtru nou';

  @override
  String get tasksSavedFiltersSaveButtonLabel => 'Salvați filtrul…';

  @override
  String get tasksSavedFiltersSaveChoiceIntro =>
      'Alegeți dacă actualizați filtrul salvat sau creați unul separat.';

  @override
  String get tasksSavedFiltersSaveChoiceTitle => 'Salvați filtrul';

  @override
  String get tasksSavedFiltersSaveError =>
      'Filtrul nu a putut fi salvat. Încercați din nou.';

  @override
  String get tasksSavedFiltersSavePageHelper =>
      'Dați filtrului un nume scurt. Îl puteți reordona ulterior în Filtre de sarcini.';

  @override
  String get tasksSavedFiltersSavePopupCancel => 'Anulați';

  @override
  String get tasksSavedFiltersSavePopupHint => 'ex.: Blocate sau în așteptare';

  @override
  String get tasksSavedFiltersSavePopupSave => 'Salvați';

  @override
  String get tasksSavedFiltersSavePopupTitle => 'Denumiți acest filtru';

  @override
  String get tasksSavedFiltersSheetTitle => 'Filtre de sarcini';

  @override
  String get tasksSavedFiltersShowLess => 'Afișați mai puțin';

  @override
  String tasksSavedFiltersShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'încă $count de filtre salvate',
      few: 'încă $count filtre salvate',
      one: 'încă 1 filtru salvat',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de sarcini',
      few: '$count sarcini',
      one: '1 sarcină',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersUnpinNamed(String name) {
    return 'Anulați fixarea $name';
  }

  @override
  String get tasksSavedFiltersUpdateButtonLabel => 'Actualizați filtrul';

  @override
  String get tasksSavedFiltersUpdateExistingDescription =>
      'Înlocuiți criteriile salvate cu configurația curentă a filtrului.';

  @override
  String get tasksSavedFiltersUpdateExistingTitle =>
      'Actualizați filtrul existent';

  @override
  String get tasksSavedFilterToastDeleted => 'Filtru șters';

  @override
  String tasksSavedFilterToastSaved(String name) {
    return 'Salvat „$name”';
  }

  @override
  String tasksSavedFilterToastUpdated(String name) {
    return 'Actualizat „$name”';
  }

  @override
  String get tasksSearchNoLinkedTasks =>
      'Nu s-au găsit sarcini legate de acest pull request.';

  @override
  String get tasksSearchResultsSection => 'Rezultate';

  @override
  String get tasksShowCreationDate => 'Afișați data creării pe carduri';

  @override
  String get tasksShowDueDate => 'Afișați data scadenței pe carduri';

  @override
  String get tasksSortByCreationDate => 'Creare';

  @override
  String get tasksSortByDueDate => 'Scadență';

  @override
  String get tasksSortByLabel => 'Sortare după';

  @override
  String get tasksSortByPriority => 'Prioritate';

  @override
  String get taskStatusAll => 'Toate';

  @override
  String get taskStatusBlocked => 'Blocat';

  @override
  String get taskStatusDone => 'Terminat';

  @override
  String get taskStatusGroomed => 'Pregătit';

  @override
  String get taskStatusInProgress => 'În progres';

  @override
  String get taskStatusLabel => 'Starea sarcinii:';

  @override
  String get taskStatusOnHold => 'În așteptare';

  @override
  String get taskStatusOpen => 'Deschis';

  @override
  String get taskStatusRejected => 'Respins';

  @override
  String get taskTitleEmpty => 'Fără titlu';

  @override
  String get taskTitlePrompt => 'Denumiți această sarcină';

  @override
  String get taskUntitled => '(fără titlu)';

  @override
  String get thinkingDisclosureCopied => 'Raționament copiat';

  @override
  String get thinkingDisclosureCopy => 'Copiați raționamentul';

  @override
  String get thinkingDisclosureHide => 'Ascundeți raționamentul';

  @override
  String get thinkingDisclosureShow => 'Afișați raționamentul';

  @override
  String get thinkingDisclosureStateCollapsed => 'restrâns';

  @override
  String get thinkingDisclosureStateExpanded => 'extins';

  @override
  String get timeEntryItemEnd => 'Sfârșit';

  @override
  String get timeEntryItemRunning => 'În desfășurare';

  @override
  String get timeEntryItemStart => 'Început';

  @override
  String get timelineDayToday => 'Astăzi';

  @override
  String get timelineDayYesterday => 'Ieri';

  @override
  String get timelineLoadOlder => 'Încărcați mai vechi';

  @override
  String get timelineRetryTranscription => 'Reîncercați';

  @override
  String get timelineShowLess => 'Afișați mai puțin';

  @override
  String get timelineShowMore => 'Afișați mai mult';

  @override
  String get timelineTranscribing => 'Se transcrie…';

  @override
  String get timelineTranscriptionFailed => 'Transcrierea a eșuat';

  @override
  String get timelineTranscriptMissing => 'Netranscris';

  @override
  String timeTunnelAddToEvent(String title) {
    return 'Adăugați la $title';
  }

  @override
  String timeTunnelAfter(String memory) {
    return 'După: $memory';
  }

  @override
  String get timeTunnelAllMonths => 'Toate lunile';

  @override
  String get timeTunnelAllOfDay => 'Totul din acea zi';

  @override
  String timeTunnelAround(String title) {
    return 'În jurul: $title';
  }

  @override
  String get timeTunnelBackToToday => 'Înapoi la astăzi';

  @override
  String timeTunnelBefore(String memory) {
    return 'Înainte: $memory';
  }

  @override
  String get timeTunnelBegins => 'Unde începe';

  @override
  String get timeTunnelBiographer => 'Asistență biografică';

  @override
  String get timeTunnelBiographerBusy => 'Un moment…';

  @override
  String get timeTunnelBiographerChanged =>
      'Între timp s-a schimbat ceva. Încercați din nou.';

  @override
  String get timeTunnelBiographerEmpty => 'Ce ar trebui să fie diferit?';

  @override
  String get timeTunnelBiographerHint => 'Spuneți cu propriile cuvinte';

  @override
  String get timeTunnelBiographerNoModel =>
      'Nu există încă un model AI de folosit. Alegeți un profil implicit în setări sau scrieți dumneavoastră.';

  @override
  String get timeTunnelBiographerReady => 'Ar putea suna așa.';

  @override
  String get timeTunnelBiographerShorter => 'Mai scurt';

  @override
  String timeTunnelBiographerTitle(String month) {
    return 'Despre $month';
  }

  @override
  String get timeTunnelBiographerWriteNow => 'Scrieți-l acum';

  @override
  String timeTunnelChapter(String month) {
    return 'Luna dumneavoastră: $month';
  }

  @override
  String timeTunnelChapterChangedSince(String date) {
    return 'Confirmat pe $date, modificat de atunci';
  }

  @override
  String get timeTunnelChapterConfirm => 'Confirmați';

  @override
  String timeTunnelChapterConfirmedOn(String date) {
    return 'Confirmat pe $date';
  }

  @override
  String get timeTunnelChapterDeleteMessage =>
      'Textul și versiunile sale anterioare sunt eliminate de pe toate dispozitivele. Notele și conversația rămân.';

  @override
  String get timeTunnelChapterDeleteTitle => 'Ștergeți acest text?';

  @override
  String get timeTunnelChapterEdit => 'Editați textul';

  @override
  String get timeTunnelChapterGoOn => 'Continuați discuția';

  @override
  String timeTunnelChapterOffer(String month) {
    return 'Cum a fost $month pentru dumneavoastră? Povestiți-mi și vă ajut să spuneți asta în câteva fraze.';
  }

  @override
  String get timeTunnelChapterTalk => 'Discutați despre asta';

  @override
  String get timeTunnelChooseQuote => 'Alegeți un pasaj';

  @override
  String get timeTunnelChooseQuoteHint =>
      'Atingeți cuvintele pe care doriți să le auziți din nou.';

  @override
  String timeTunnelChooseSpan(String shown) {
    return '$shown, alegeți prin ce zburați';
  }

  @override
  String get timeTunnelEmpty =>
      'Acest an este încă un spațiu întunecat și deschis. Evenimentele pe care le înregistrați, timpul dedicat unui proiect și check-in-urile cu oamenii îl vor lumina.';

  @override
  String get timeTunnelEventAround => 'Tot ce ține de acesta';

  @override
  String get timeTunnelEverything => 'Totul';

  @override
  String timeTunnelFirstEntry(String date) {
    return 'Prima înregistrare, $date';
  }

  @override
  String get timeTunnelFlight => 'Zbor';

  @override
  String get timeTunnelFlyThrough => 'Zburați prin';

  @override
  String timeTunnelFlyThroughMonth(String month) {
    return 'Zburați prin $month';
  }

  @override
  String timeTunnelGoalAverage(String goal, String value) {
    return '$goal: în medie $value';
  }

  @override
  String timeTunnelGoalPerDay(String goal, String value) {
    return '$goal: în medie $value pe zi';
  }

  @override
  String timeTunnelGoalPerWeek(String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'de $count de ori în acea săptămână',
      few: 'de $count ori în acea săptămână',
      one: 'o dată în acea săptămână',
    );
    return '$goal: $_temp0';
  }

  @override
  String get timeTunnelGoTo => 'Mergeți la';

  @override
  String timeTunnelGoToYear(String year) {
    return 'Mergeți la $year';
  }

  @override
  String get timeTunnelKeepQuiet => 'Păstrați discret';

  @override
  String timeTunnelLightHint(String goal) {
    return '$goal: mai cald în săptămânile bune';
  }

  @override
  String get timeTunnelLightTitle => 'Ce luminează anul';

  @override
  String get timeTunnelLoadError =>
      'Anul nu a putut fi citit pe acest dispozitiv.';

  @override
  String get timeTunnelMakeEvent => 'Transformați în eveniment';

  @override
  String get timeTunnelMattered => 'Aceasta a contat';

  @override
  String timeTunnelMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de amintiri',
      few: '$count amintiri',
      one: 'O amintire',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelMonthBannerCta => 'Priviți înapoi';

  @override
  String timeTunnelMonthBannerHeadline(String month) {
    return 'Luna dumneavoastră $month este gata.';
  }

  @override
  String timeTunnelMonthBannerSemanticLabel(String month) {
    return 'Banner despre luna dumneavoastră $month';
  }

  @override
  String get timeTunnelMonthEmpty => 'Nicio amintire';

  @override
  String get timeTunnelMonthNoteFailed =>
      'Nota nu a putut fi salvată. Cuvintele dumneavoastră sunt încă aici.';

  @override
  String timeTunnelMonthNoteHint(String month) {
    return 'Cum a fost luna $month?';
  }

  @override
  String get timeTunnelMonthNotes => 'Notele dumneavoastră';

  @override
  String get timeTunnelMonthOthers => 'Tot în această lună';

  @override
  String get timeTunnelMonths => 'Luni';

  @override
  String get timeTunnelMonthTime => 'Unde s-a dus timpul';

  @override
  String get timeTunnelNewerMemory => 'Amintire mai nouă';

  @override
  String get timeTunnelNextMemory => 'Amintirea următoare';

  @override
  String get timeTunnelNothingTracked => 'Niciun timp înregistrat';

  @override
  String get timeTunnelOlderMemory => 'Amintire mai veche';

  @override
  String get timeTunnelOpenCheckIn => 'Deschideți raportarea';

  @override
  String get timeTunnelOpenDay => 'Deschideți ziua';

  @override
  String get timeTunnelOpenEvent => 'Deschideți evenimentul';

  @override
  String get timeTunnelOpenPerson => 'Deschideți persoana';

  @override
  String get timeTunnelOpenProject => 'Deschideți proiectul';

  @override
  String get timeTunnelOpenReport => 'Deschideți raportul';

  @override
  String get timeTunnelOurTime => 'Timpul nostru';

  @override
  String get timeTunnelOwnWords => 'Cu propriile dumneavoastră cuvinte';

  @override
  String get timeTunnelPicturedPosts =>
      'Doar postări cu fotografii sau videoclipuri';

  @override
  String get timeTunnelPlay => 'Redați anul meu';

  @override
  String get timeTunnelPlayRecording => 'Redați întreaga înregistrare';

  @override
  String get timeTunnelQuieted =>
      'Păstrată discret: rămâne un punct de lumină până când o atingeți.';

  @override
  String get timeTunnelQuietMemory => 'Amintire discretă';

  @override
  String timeTunnelRailLabel(String year) {
    return 'Amintiri din $year';
  }

  @override
  String get timeTunnelRemoveQuote => 'Eliminați citatul';

  @override
  String get timeTunnelReport => 'Raport';

  @override
  String get timeTunnelShowEverything => 'Afișați tot';

  @override
  String get timeTunnelShowIn => 'Afișați în tunelul timpului';

  @override
  String get timeTunnelShowPosts => 'Afișați postările de pe rețelele sociale';

  @override
  String get timeTunnelShowQuiet => 'Afișați amintirile discrete';

  @override
  String get timeTunnelShowQuietHint => 'Până când părăsiți tunelul';

  @override
  String get timeTunnelShowThatWeek => 'Afișați toată săptămâna aceea';

  @override
  String get timeTunnelShowTime => 'Afișați timpul înregistrat';

  @override
  String get timeTunnelShowTimeHint =>
      'Orele fiecărei săptămâni, lângă amintiri';

  @override
  String timeTunnelStepsPerDay(String steps) {
    return 'Medie: $steps de pași pe zi';
  }

  @override
  String timeTunnelSummaryProjectDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Proiect, $count de zile',
      few: 'Proiect, $count zile',
      one: 'Proiect, o zi',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryProjectWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Proiect, $count de săptămâni',
      few: 'Proiect, $count săptămâni',
      one: 'Proiect, o săptămână',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Călătorie, $count de zile',
      few: 'Călătorie, $count zile',
      one: 'Călătorie, o zi',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Călătorie, $count de săptămâni',
      few: 'Călătorie, $count săptămâni',
      one: 'Călătorie, o săptămână',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelThatWeek => 'Săptămâna aceea';

  @override
  String get timeTunnelThisWeek => 'Săptămâna aceasta';

  @override
  String get timeTunnelTick => 'Tic ușor';

  @override
  String get timeTunnelTickHint =>
      'O atingere scurtă pentru fiecare amintire pe lângă care treceți';

  @override
  String get timeTunnelTitle => 'Tunelul timpului';

  @override
  String get timeTunnelTogetherToday => 'Relația dumneavoastră, astăzi';

  @override
  String timeTunnelTracked(String time) {
    return '$time înregistrate';
  }

  @override
  String get timeTunnelTrailAll => 'Tot';

  @override
  String get timeTunnelViewOptions => 'Opțiuni de vizualizare';

  @override
  String timeTunnelWeeksBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Acum $count de săptămâni',
      few: 'Acum $count săptămâni',
      one: 'Acum o săptămână',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelWith(String name) {
    return 'Cu $name';
  }

  @override
  String timeTunnelYearsBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Acum $count de ani',
      few: 'Acum $count ani',
      one: 'Acum un an',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelYourDay => 'Ziua dumneavoastră';

  @override
  String tinyAsrModelSize(String size) {
    return '$size MB';
  }

  @override
  String get tinyAsrProviderDescription =>
      'Transcrieți vorbirea pe acest dispozitiv fără un server. Descărcați limbile pe care le vorbiți, apoi selectați una în profilul dumneavoastră de inferență.';

  @override
  String get tinyAsrSearchHint => 'Căutați o limbă';

  @override
  String get transcriptCorrectionNotSaved =>
      'Răspunsul dumneavoastră nu a putut fi salvat. Încercați din nou.';

  @override
  String transcriptCorrectionSemantics(String heard, String term) {
    return '$heard, corectură propusă: $term';
  }

  @override
  String get transcriptCorrectionsHint =>
      'Cuvintele dumneavoastră rămân neschimbate până când acceptați o corectură.';

  @override
  String get transcriptCorrectionsHintSummaryWaits =>
      'Cuvintele dumneavoastră rămân neschimbate până când acceptați o corectură. Rezumatul așteaptă răspunsul dumneavoastră.';

  @override
  String transcriptCorrectionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Am auzit corect toate acestea?',
      few: 'Am auzit corect toate acestea?',
      one: 'Am auzit corect?',
    );
    return '$_temp0';
  }

  @override
  String transcriptLanguageLabel(String language) {
    return 'Limbă: $language';
  }

  @override
  String transcriptModelLabel(String provider, String model) {
    return 'Model: $provider, $model';
  }

  @override
  String ttsModelDownloadConfirm(String size) {
    return 'Descărcați ($size)';
  }

  @override
  String ttsModelDownloadMessage(String size) {
    return 'Citirea cu voce tare rulează pe acest dispozitiv și necesită o descărcare unică a modelului de voce de $size. Se recomandă Wi-Fi.';
  }

  @override
  String get ttsModelDownloadTitle => 'Descărcați modelul de voce?';

  @override
  String unifiedGoalsArchivedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Obiective arhivate · $count',
      few: 'Obiective arhivate · $count',
      one: 'Obiectiv arhivat · 1',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsEmptyInvitation =>
      'Spuneți-i antrenorului ce vă doriți anul acesta. Devine un obiectiv cu un prim pas.';

  @override
  String get unifiedGoalStatusAchieved => 'Obiectiv atins';

  @override
  String get unifiedGoalStatusAtRisk => 'În pericol';

  @override
  String get unifiedGoalStatusRecovering => 'Reveniți la ritm';

  @override
  String unifiedGoalSummaryAllOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Toate cele $count de obiceiuri sunt pe drumul cel bun – azi nu este nevoie de nimic.',
      few:
          'Toate cele $count obiceiuri sunt pe drumul cel bun – azi nu este nevoie de nimic.',
      one:
          'Obiceiul dvs. este pe drumul cel bun – azi nu este nevoie de nimic.',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalSummaryNoData =>
      'Încă nu este nimic înregistrat. Înregistrați un obicei sau adăugați ceva de urmărit.';

  @override
  String unifiedGoalSummaryPartial(int onTrack, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$onTrack din $total de obiceiuri pe drumul cel bun',
      few: '$onTrack din $total obiceiuri pe drumul cel bun',
      one: '$onTrack din 1 obicei pe drumul cel bun',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsUngroupedHabitsHeader => 'Fără obiectiv';

  @override
  String get unlinkButton => 'Eliminați legătura';

  @override
  String unlinkTaskConfirmNamed(String title) {
    return 'Deconectați „$title”? Sarcina în sine nu este ștearsă.';
  }

  @override
  String get unlinkTaskFailedMessage =>
      'Nu s-a putut deconecta sarcina. Vă rugăm să încercați din nou.';

  @override
  String get unlinkTaskTitle => 'Deconectați sarcina';

  @override
  String get videoCannotPlay => 'Acest videoclip nu poate fi redat.';

  @override
  String get videoExitFullScreen => 'Ieșiți din ecranul complet';

  @override
  String get videoFullScreen => 'Ecran complet';

  @override
  String get videoNotOnThisDevice =>
      'Acest videoclip nu este încă pe acest dispozitiv. Dacă este prea mare pentru serverul dumneavoastră de sincronizare, rămâne pe dispozitivul pe care l-ați adăugat.';

  @override
  String get videoPause => 'Întrerupeți videoclipul';

  @override
  String get videoPlay => 'Redați videoclipul';

  @override
  String get videoStaysOnThisDevice =>
      'Prea mare pentru serverul dumneavoastră de sincronizare, așa că acest videoclip rămâne pe acest dispozitiv.';

  @override
  String get videoTimeline => 'Cronologia videoclipului';

  @override
  String get viewMenuTitle => 'Vizualizare';

  @override
  String get viewMenuZoomIn => 'Mărire';

  @override
  String get viewMenuZoomOut => 'Micșorare';

  @override
  String get viewMenuZoomReset => 'Dimensiune reală';

  @override
  String get voiceAutoSend => 'Trimiteți când termin de vorbit';

  @override
  String get voiceNoteInboxDismiss => 'Păstrați ca notă';

  @override
  String get voiceNoteInboxKept => 'Scoasă din această listă';

  @override
  String get voiceNoteInboxKeptDescription =>
      'Înregistrarea rămâne în jurnalul dumneavoastră.';

  @override
  String get voiceNoteInboxMakeTask => 'Transformați în sarcină';

  @override
  String get voiceNoteInboxMakeTaskFailed => 'Sarcina nu a putut fi creată';

  @override
  String get voiceNoteInboxMakeTaskFailedDescription =>
      'Nota vocală este încă aici.';

  @override
  String get voiceNoteInboxTitle => 'Note vocale fără sarcină';

  @override
  String get voiceNoteInboxUntitled => 'Încă netranscrisă';

  @override
  String get whatsNewBadgeNew => 'NOU';

  @override
  String get whatsNewDoneButton => 'Gata';

  @override
  String get whatsNewSkipButton => 'Omiteți';

  @override
  String get yearInSpaceTitle => 'Anul în spațiu';

  @override
  String get yearInSpaceUnavailable =>
      'Anul în spațiu are nevoie de grafică 3D, care nu a pornit pe acest dispozitiv.';
}
