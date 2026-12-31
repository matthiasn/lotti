// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get activeLabel => 'Aktiv';

  @override
  String get addActionAddEvent => 'Tilføj en begivenhed';

  @override
  String get addActionAddEventHint => 'Opretter en begivenhed og åbner den.';

  @override
  String get addActionAddImageFromClipboard => 'Indsæt et billede';

  @override
  String get addActionAddImageFromClipboardHint =>
      'Vedhæfter billedet fra din udklipsholder.';

  @override
  String get addActionAddScreenshot => 'Tag et skærmbillede';

  @override
  String get addActionAddScreenshotHint =>
      'Lukker dette panel og optager derefter skærmen.';

  @override
  String get addActionAddTask => 'Opgave';

  @override
  String get addActionAddTimer => 'Timer';

  @override
  String get addActionAddTimeRecording => 'Timerindtastning';

  @override
  String get addActionCreateLinkedTask => 'Tilknyt en ny opgave';

  @override
  String get addActionCreateLinkedTaskHint =>
      'Opretter og åbner en ny opgave, der er knyttet til denne.';

  @override
  String get addActionCreateTask => 'Tilføj en opgave';

  @override
  String get addActionCreateTaskHint => 'Opretter en ny opgave og åbner den.';

  @override
  String get addActionImportImage => 'Importér et billede';

  @override
  String get addActionImportImageHint => 'Åbner dit galleri eller filvælgeren.';

  @override
  String get addActionImportVideo => 'Importér en video';

  @override
  String get addActionPasteImageFailed =>
      'Kunne ikke indsætte et billede fra udklipsholderen';

  @override
  String get addActionStartTimer => 'Start en timer';

  @override
  String get addActionStartTimerHint => 'Begynder at spore tid med det samme.';

  @override
  String get addHabitCommentLabel => 'Kommentar';

  @override
  String get addHabitDateLabel => 'Færdiggjort i';

  @override
  String get addLinkedEntryLabel => 'Tilføj tilknyttet post';

  @override
  String get addMeasurementCommentLabel => 'Kommentar';

  @override
  String get addMeasurementDateLabel => 'Observeret ved';

  @override
  String get addMeasurementSaveButton => 'Gem';

  @override
  String get addToDictionary => 'Tilføj til ordbog';

  @override
  String get addToDictionaryDuplicate => 'Udtrykket findes allerede i ordbogen';

  @override
  String get addToDictionarySaveFailed => 'Kunne ikke gemme ordbogen';

  @override
  String get addToDictionarySuccess => 'Udtryk tilføjet til ordbog';

  @override
  String get addToDictionaryTooLong => 'Perioden er for lang (maks 50 tegn)';

  @override
  String agentABComparisonChoose(String option) {
    return 'Vælg $option';
  }

  @override
  String agentABComparisonOption(String option) {
    return 'Mulighed $option';
  }

  @override
  String agentABComparisonPrefer(String option) {
    return 'Jeg foretrækker Option $option';
  }

  @override
  String get agentBinaryChoiceNo => 'Nej';

  @override
  String get agentBinaryChoiceYes => 'Ja';

  @override
  String agentCardListenMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get agentCardSkipNextUpdate => 'Spring næste opdatering over';

  @override
  String agentCardSummaryAge(String age) {
    return 'Resumé opdateret $age';
  }

  @override
  String get agentCardUpdate => 'Opdater';

  @override
  String get agentCategoryRatingsScaleMax => 'Fix først';

  @override
  String get agentCategoryRatingsScaleMin => 'Lad det ligge';

  @override
  String agentCategoryRatingsStarLabel(int starIndex, int totalStars) {
    return '$starIndex af $totalStars-stjerner';
  }

  @override
  String get agentCategoryRatingsSubmit => 'Brug disse prioriteter';

  @override
  String get agentCategoryRatingsSubtitle =>
      'Hvor vigtigt er det, at jeg retter hver af disse? 1 betyder lad det være, 5 betyder fix det først.';

  @override
  String get agentCategoryRatingsTitle => 'Hjælp mig med at prioritere';

  @override
  String agentChatFailedOutOfCredit(String message) {
    return 'Din konto hos AI-udbyderen er løbet tør for kredit: $message';
  }

  @override
  String agentChatFailedProviderSaid(String message) {
    return 'Din AI-udbyder svarede: $message';
  }

  @override
  String agentControlsActionError(String error) {
    return 'Handling mislykkedes: $error';
  }

  @override
  String get agentControlsDeleteButton => 'Slet permanent';

  @override
  String get agentControlsDeleteDialogContent =>
      'Dette vil permanent slette alle data for denne agent, inklusive dens historik, rapporter og observationer. Det kan ikke gøres om.';

  @override
  String get agentControlsDeleteDialogTitle => 'Slette agent?';

  @override
  String get agentControlsDestroyButton => 'Ødelæg';

  @override
  String get agentControlsDestroyDialogContent =>
      'Dette vil permanent deaktivere agenten. Dens historie vil blive bevaret til revision.';

  @override
  String get agentControlsDestroyDialogTitle => 'Ødelægge Agent?';

  @override
  String get agentControlsDestroyedMessage => 'Dette stof er blevet ødelagt.';

  @override
  String get agentControlsPauseButton => 'Pause';

  @override
  String get agentControlsReanalyzeButton => 'Gen-analyser';

  @override
  String get agentControlsResumeButton => 'Genoptag';

  @override
  String get agentConversationEmpty => 'Ingen samtaler endnu.';

  @override
  String get agentConversationLiveBanner =>
      'Agenten arbejder stadig på denne samtale. Hvis du stopper den, beholdes de gemte beskeder, og svaret under udarbejdelse kasseres.';

  @override
  String get agentConversationStopped => 'Stoppet';

  @override
  String agentConversationThreadSummary(
    int messageCount,
    int toolCallCount,
    String shortId,
  ) {
    return '$messageCount beskeder, $toolCallCount værktøjskald · $shortId';
  }

  @override
  String agentConversationTokenCount(String tokenCount) {
    return '$tokenCount tokens';
  }

  @override
  String get agentDefaultProfileLabel => 'Standard inferensprofil';

  @override
  String agentDetailErrorLoading(String error) {
    return 'Fejlindlæsningsagent: $error';
  }

  @override
  String get agentDetailNotFound => 'Agent ikke fundet.';

  @override
  String get agentDetailUnexpectedType => 'Uventet entitetstype.';

  @override
  String get agentEvolutionApprovalRate => 'Godkendelsesrate';

  @override
  String get agentEvolutionChartMttrTrend => 'MTTR-trend';

  @override
  String get agentEvolutionChartSuccessRateTrend => 'Succestendens';

  @override
  String get agentEvolutionChartVersionPerformance => 'Efter version';

  @override
  String get agentEvolutionChartWakeHistory => 'Vækningshistorik';

  @override
  String get agentEvolutionChatPlaceholder =>
      'Del feedback eller spørg om præstation...';

  @override
  String get agentEvolutionCurrentDirectives => 'Nuværende direktiver';

  @override
  String get agentEvolutionHistoryTitle => 'Evolutionshistorie';

  @override
  String get agentEvolutionMetricActive => 'Aktiv';

  @override
  String get agentEvolutionMetricAvgDuration => 'Gennemsnitlig varighed';

  @override
  String get agentEvolutionMetricFailures => 'Fejl';

  @override
  String get agentEvolutionMetricSuccess => 'Succes';

  @override
  String get agentEvolutionMetricWakes => 'Vækninger';

  @override
  String get agentEvolutionNoSessions => 'Ingen evolutionssessioner endnu';

  @override
  String get agentEvolutionNoteRecorded => 'Note Optaget';

  @override
  String get agentEvolutionProposalApprovalFailed =>
      'Godkendelsen mislykkedes — prøv venligst igen';

  @override
  String get agentEvolutionProposalRationale => 'Begrundelse';

  @override
  String get agentEvolutionProposalRejected =>
      'Forslag afvist — fortsæt samtalen';

  @override
  String get agentEvolutionProposalTitle => 'Foreslåede ændringer';

  @override
  String get agentEvolutionProposedDirectives => 'Foreslåede direktiver';

  @override
  String get agentEvolutionSessionAbandoned =>
      'Sessionen sluttede uden ændringer';

  @override
  String agentEvolutionSessionCompleted(int version) {
    return 'Session afsluttet — version $version oprettet';
  }

  @override
  String get agentEvolutionSessionCount => 'Sessioner';

  @override
  String get agentEvolutionSessionError => 'Ikke startet evolutionssessionen';

  @override
  String agentEvolutionSessionProgress(int sessionNumber, int totalSessions) {
    return 'Session $sessionNumber af $totalSessions';
  }

  @override
  String get agentEvolutionSessionStarting => 'Starter evolutionssession...';

  @override
  String agentEvolutionSessionTitle(int sessionNumber) {
    return 'Evolution #$sessionNumber';
  }

  @override
  String agentEvolutionSoulCurrentField(String field) {
    return 'Nuværende — $field';
  }

  @override
  String agentEvolutionSoulProposedField(String field) {
    return 'Foreslået — $field';
  }

  @override
  String get agentEvolutionStatusAbandoned => 'Forladt';

  @override
  String get agentEvolutionStatusActive => 'Aktiv';

  @override
  String get agentEvolutionStatusCompleted => 'Færdiggjort';

  @override
  String get agentEvolutionTimelineFeedbackLabel => 'Feedback';

  @override
  String get agentEvolutionVersionProposed => 'Foreslået version';

  @override
  String get agentFeedbackCategoryAccuracy => 'Nøjagtighed';

  @override
  String get agentFeedbackCategoryBreakdownTitle => 'Kategoriopdeling';

  @override
  String get agentFeedbackCategoryCommunication => 'Kommunikation';

  @override
  String get agentFeedbackCategoryGeneral => 'Generel';

  @override
  String get agentFeedbackCategoryPrioritization => 'Prioritering';

  @override
  String get agentFeedbackCategoryTimeliness => 'Aktualitet';

  @override
  String get agentFeedbackCategoryTooling => 'Værktøj';

  @override
  String get agentFeedbackClassificationTitle => 'Feedback-klassifikation';

  @override
  String get agentFeedbackExcellenceTitle => 'Noter om fremragende kvalitet';

  @override
  String get agentFeedbackGrievancesTitle => 'Klager';

  @override
  String get agentFeedbackHighPriorityTitle => 'Feedback med høj prioritet';

  @override
  String agentFeedbackItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count genstande',
      one: '1 genstand',
    );
    return '$_temp0';
  }

  @override
  String get agentFeedbackSourceDecision => 'Afgørelse';

  @override
  String get agentFeedbackSourceMetric => 'Metrik';

  @override
  String get agentFeedbackSourceObservation => 'Observation';

  @override
  String get agentFeedbackSourceRating => 'Vurdering';

  @override
  String get agentFormSectionTitle => 'Din agent';

  @override
  String get agentInstancesEmptyFiltered =>
      'Ingen instanser matcher dine filtre.';

  @override
  String get agentInstancesFilterClearAll => 'Ryd alt';

  @override
  String get agentInstancesFilterClearSection => 'Ryd';

  @override
  String get agentInstancesFilterSectionSoul => 'Sjæl';

  @override
  String get agentInstancesFilterSectionStatus => 'Status';

  @override
  String get agentInstancesFilterSectionType => 'Type';

  @override
  String agentInstancesGroupActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktiv',
      one: '1 aktiv',
    );
    return '$_temp0';
  }

  @override
  String get agentInstancesGroupBySoul => 'Sjæl';

  @override
  String get agentInstancesGroupByStatus => 'Status';

  @override
  String get agentInstancesGroupByType => 'Type';

  @override
  String get agentInstancesKindEvolution => 'Udvikling';

  @override
  String get agentInstancesKindTaskAgent => 'Task Agent';

  @override
  String get agentInstancesPageTitle => 'Agentinstanser';

  @override
  String agentInstancesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instanser',
      one: '1 instans',
    );
    return '$_temp0';
  }

  @override
  String agentInstancesResultCountFiltered(int filtered, int total) {
    return '$filtered af $total';
  }

  @override
  String get agentInstancesSearchClear => 'Ryd søgning';

  @override
  String get agentInstancesSearchPlaceholder => 'Søg instanser...';

  @override
  String get agentInstancesSortName => 'Navn';

  @override
  String get agentInstancesSortOldest => 'Ældste';

  @override
  String get agentInstancesSortRecent => 'Seneste';

  @override
  String get agentInstancesTitle => 'Forekomster';

  @override
  String get agentInstancesToolbarFilters => 'Filtre';

  @override
  String get agentInstancesToolbarGroupBy => 'Grupper efter';

  @override
  String get agentInstancesUnassignedSoul => 'Ikke tildelt';

  @override
  String get agentKnowledgeConfirm => 'Bekræft';

  @override
  String get agentKnowledgeEdit => 'Rediger';

  @override
  String get agentKnowledgeEditCancel => 'Annuller';

  @override
  String get agentKnowledgeEditHookHint => 'Énlinjes resumé';

  @override
  String get agentKnowledgeEditSave => 'Gem';

  @override
  String get agentKnowledgeEditStatementHint => 'Hvad skal jeg huske?';

  @override
  String get agentKnowledgeEditTitle => 'Ret det, jeg husker';

  @override
  String get agentKnowledgeEmpty =>
      'Intet endnu — jeg vil huske, hvad du fortæller mig.';

  @override
  String get agentKnowledgeFactOptions => 'Indstillinger for dette faktum';

  @override
  String get agentKnowledgeLoadError =>
      'Kunne ikke indlæse, hvad jeg har lært.';

  @override
  String get agentKnowledgeProposedHeader => 'Har jeg forstået det rigtigt?';

  @override
  String get agentKnowledgeRetract => 'Glem det';

  @override
  String get agentKnowledgeRetry => 'Prøv igen';

  @override
  String get agentKnowledgeSaveFailed => 'Det blev ikke gemt. Prøv igen.';

  @override
  String get agentKnowledgeStale => 'Er det stadig sandt?';

  @override
  String get agentKnowledgeStillTrueYes => 'Ja';

  @override
  String get agentKnowledgeTitle => 'Hvad jeg har lært';

  @override
  String get agentLifecycleActive => 'Aktiv';

  @override
  String get agentLifecycleCreated => 'Oprettet';

  @override
  String get agentLifecycleDestroyed => 'Ødelagt';

  @override
  String get agentLifecycleDormant => 'Hvilende';

  @override
  String get agentMessageKindAction => 'Aktion';

  @override
  String get agentMessageKindMilestone => 'Milepæl';

  @override
  String get agentMessageKindObservation => 'Observation';

  @override
  String get agentMessageKindRetraction => 'Tilbagetrækning';

  @override
  String get agentMessageKindSummary => 'Resumé';

  @override
  String get agentMessageKindSystem => 'System';

  @override
  String get agentMessageKindSystemPrompt => 'Systemprompt';

  @override
  String get agentMessageKindThought => 'Tanker';

  @override
  String get agentMessageKindToolResult => 'Værktøjsresultat';

  @override
  String get agentMessageKindUser => 'Bruger';

  @override
  String get agentMessagePayloadEmpty => '(intet indhold)';

  @override
  String get agentMessagesEmpty => 'Ingen beskeder endnu.';

  @override
  String agentMessagesErrorLoading(String error) {
    return 'Beskeder kunne ikke indlæses: $error';
  }

  @override
  String get agentObservationsEmpty =>
      'Ingen observationer er registreret endnu.';

  @override
  String get agentPendingWakesDeleteTooltip => 'Fjern vækning';

  @override
  String get agentPendingWakesEmptyFiltered =>
      'Ingen vækninger matcher dine filtre.';

  @override
  String get agentPendingWakesFilterSectionType => 'Type';

  @override
  String get agentPendingWakesGroupByType => 'Type';

  @override
  String get agentPendingWakesPendingLabel => 'Afventer';

  @override
  String agentPendingWakesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vækninger',
      one: '1 vækning',
    );
    return '$_temp0';
  }

  @override
  String agentPendingWakesRunningHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kører nu ($count)',
      one: 'Kører nu',
    );
    return '$_temp0';
  }

  @override
  String get agentPendingWakesScheduledLabel => 'Planlagt';

  @override
  String get agentPendingWakesSearchPlaceholder => 'Søg i vækninger…';

  @override
  String get agentPendingWakesSortDueLatest => 'Senest planlagt';

  @override
  String get agentPendingWakesSortDueSoonest => 'Tidligst planlagt';

  @override
  String get agentPendingWakesTitle => 'Vækningscyklusser';

  @override
  String get agentReportHistoryBadge => 'Rapport';

  @override
  String get agentReportHistoryEmpty => 'Ingen rapportsnapshots endnu.';

  @override
  String get agentReportHistoryError =>
      'Der opstod en fejl under indlæsning af rapporthistorikken.';

  @override
  String get agentReportNone => 'Ingen rapport tilgængelig endnu.';

  @override
  String get agentRitualContinueAction => 'Fortsæt 1-til-1';

  @override
  String get agentRitualOpeningHint =>
      'Læser, hvad der er sket, siden I sidst talte sammen …';

  @override
  String get agentRitualReviewAction => 'Start 1-til-1';

  @override
  String get agentRitualReviewNegativeSignals => 'Negativ';

  @override
  String get agentRitualReviewNeutralSignals => 'Neutral';

  @override
  String get agentRitualReviewNoFeedback =>
      'Ingen feedbacksignaler i dette vindue';

  @override
  String get agentRitualReviewNoNegativeSignals =>
      'Ingen negative feedbacksignaler i denne fane';

  @override
  String get agentRitualReviewNoNeutralSignals =>
      'Ingen neutrale feedbacksignaler i denne fane';

  @override
  String get agentRitualReviewNoPositiveSignals =>
      'Ingen positive feedbacksignaler i denne fane';

  @override
  String get agentRitualReviewPositiveSignals => 'Positiv';

  @override
  String get agentRitualReviewProposalSection => 'Nuværende forslag';

  @override
  String get agentRitualReviewSessionHistory => 'Tidligere 1-til-1-samtaler';

  @override
  String get agentRitualReviewTitle => '1-mod-1';

  @override
  String get agentRitualSinceLastHeading => 'Siden vi sidst talte sammen';

  @override
  String get agentRitualStartHeading => 'Start en 1-til-1';

  @override
  String get agentRitualSummaryApprovedChangesHeading => 'Godkendte ændringer';

  @override
  String get agentRitualSummaryConversationHeading => 'Samtale';

  @override
  String get agentRitualSummaryRecapHeading => 'Sessionsresumé';

  @override
  String get agentRitualSummaryRoleAssistant => 'Agent';

  @override
  String get agentRitualSummaryRoleUser => 'Du';

  @override
  String get agentRitualSummaryStartHint =>
      'Gennemgå, hvad der generede dig, hvad der virkede, og hvad der bør ændres.';

  @override
  String get agentRitualSummaryTokensSinceLast => 'Tokens siden sidste 1-mod-1';

  @override
  String get agentRitualSummaryWakeHistory30Days =>
      'Vækningsaktivitet (de sidste 30 dage)';

  @override
  String get agentRitualSummaryWakesSinceLast =>
      'Vækninger siden sidste 1-til-1';

  @override
  String get agentRitualTypingSemantics => 'Agenten skriver et svar';

  @override
  String agentRitualWakesSinceLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vækninger siden jeres sidste 1-til-1',
      one: '1 vækning siden jeres sidste 1-til-1',
    );
    return '$_temp0';
  }

  @override
  String get agentRunningIndicator => 'Løb';

  @override
  String get agentSessionProgressTitle => 'Sessionens fremskridt';

  @override
  String get agentSettingsSubtitle => 'Skabeloner, instanser og overvågning';

  @override
  String get agentSettingsTitle => 'Agenter';

  @override
  String get agentSoulAntiSycophancyLabel => 'Anti-smiskerpolitik';

  @override
  String get agentSoulAssignedTemplatesTitle => 'Tildelte skabeloner';

  @override
  String get agentSoulAssignmentLabel => 'Sjæl';

  @override
  String get agentSoulCoachingStyleLabel => 'Trænerstil';

  @override
  String get agentSoulCreatedSuccess => 'Sjæl skabt';

  @override
  String get agentSoulCreateTitle => 'Skab Sjæl';

  @override
  String get agentSoulDeleteConfirmBody =>
      'Dette vil fjerne sjælen og alle dens versioner.';

  @override
  String get agentSoulDeleteConfirmTitle => 'Slet Soul';

  @override
  String get agentSoulDetailTitle => 'Sjæledetalje';

  @override
  String get agentSoulDisplayNameLabel => 'Navn';

  @override
  String get agentSoulEvolutionHistoryTitle => 'Sjælens evolutionshistorie';

  @override
  String get agentSoulEvolutionNoSessions =>
      'Ingen sessioner om sjæleudvikling endnu';

  @override
  String get agentSoulFieldAntiSycophancy => 'Anti-smiskeri';

  @override
  String get agentSoulFieldCoachingStyle => 'Trænerstil';

  @override
  String get agentSoulFieldToneBounds => 'Tonegrænser';

  @override
  String get agentSoulFieldVoice => 'Stemme';

  @override
  String get agentSoulInfoTab => 'Info';

  @override
  String get agentSoulNoneAssigned => 'Ingen sjæl tildelt';

  @override
  String get agentSoulNotFound => 'Sjæl ikke fundet';

  @override
  String get agentSoulProposalSubtitle => 'Foreslåede personlighedsændringer';

  @override
  String get agentSoulProposalTitle => 'Forslag om sjælepersonlighed';

  @override
  String get agentSoulReviewStartAction => 'Start Personlighedsgennemgang';

  @override
  String get agentSoulReviewStartHint =>
      'Start en personlighedsfokuseret session for at gennemgå feedback og udvikle stemme, tone, coachingstil og direktehed.';

  @override
  String agentSoulReviewTemplateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skabeloner, der deler denne sjæl',
      one: '1 skabelon, der deler denne sjæl',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulReviewTitle => 'Sjæl 1-mod-1';

  @override
  String get agentSoulRollbackAction => 'Rul tilbage til denne version';

  @override
  String agentSoulRollbackConfirm(int version) {
    return 'Skal vi rulle tilbage til version $version? Alle skabeloner, der bruger denne sjæl, vil opfange ændringen.';
  }

  @override
  String get agentSoulSelectTitle => 'Vælg sjæl';

  @override
  String get agentSoulsEmptyFiltered => 'Ingen sjæle matcher dine filtre.';

  @override
  String get agentSoulSettingsTab => 'Indstillinger';

  @override
  String agentSoulsResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sjæle',
      one: '1 sjæl',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulsSearchPlaceholder => 'Søg sjæle...';

  @override
  String get agentSoulsTitle => 'Sjæle';

  @override
  String get agentSoulToneBoundsLabel => 'Tonegrænser';

  @override
  String get agentSoulVersionHistoryTitle => 'Versionshistorik';

  @override
  String agentSoulVersionLabel(int version) {
    return 'Version $version';
  }

  @override
  String get agentSoulVersionSaved => 'Ny soul-version reddet';

  @override
  String get agentSoulVoiceDirectiveLabel => 'Taledirektivet';

  @override
  String get agentsPageEmpty =>
      'Ingen målagenter endnu. Opret en, så følger den stille dine fremskridt.';

  @override
  String get agentsPageLoadFailed => 'Kunne ikke indlæse dine agenter lige nu.';

  @override
  String get agentStateConsecutiveFailures => 'På hinanden følgende fejl';

  @override
  String agentStateErrorLoading(String error) {
    return 'Fejlede i at indlæse tilstand: $error';
  }

  @override
  String get agentStateHeading => 'Statsinformation';

  @override
  String get agentStateLastWake => 'Seneste vækning';

  @override
  String get agentStateNextWake => 'Næste vækning';

  @override
  String get agentStateRevision => 'Revision';

  @override
  String get agentStateSleepingUntil => 'Sover indtil';

  @override
  String get agentStateWakeCount => 'Antal vækninger';

  @override
  String get agentStopWakeStopping => 'Stopper…';

  @override
  String get agentStopWakeTooltip => 'Stop den kørende inferens';

  @override
  String get agentSuggestionTimeEntryUpdateCurrent => 'Nuværende';

  @override
  String get agentSuggestionTimeEntryUpdateNoChange => '(uændret)';

  @override
  String get agentSuggestionTimeEntryUpdateProposed => 'Foreslået';

  @override
  String get agentSuggestionTimeEntryUpdateUnavailable =>
      'Original indgang ikke tilgængelig';

  @override
  String agentSummaryAddItem(Object title) {
    return 'Tilføj: \"$title\"';
  }

  @override
  String agentSummaryArchiveItem(Object title) {
    return 'Arkivér: \"$title\"';
  }

  @override
  String agentSummaryAssignLabel(String label) {
    return 'Tildel etiket: \"$label\"';
  }

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Opsummér optagelsen fra $date i opgavens kontekst';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Opsummér optagelsen fra $date i begivenhedens kontekst';
  }

  @override
  String agentSummaryBackfillImageAnalysis(Object date) {
    return 'Kør billedanalyse i opgavens kontekst for billedet fra $date';
  }

  @override
  String agentSummaryBackfillImageAnalysisEvent(Object date) {
    return 'Kør billedanalyse i begivenhedens kontekst for billedet fra $date';
  }

  @override
  String agentSummaryBackfillTranscription(Object date) {
    return 'Kør talegenkendelse i opgavens kontekst for optagelsen fra $date';
  }

  @override
  String agentSummaryBackfillTranscriptionEvent(Object date) {
    return 'Kør talegenkendelse i begivenhedens kontekst for optagelsen fra $date';
  }

  @override
  String agentSummaryCheckItem(Object title) {
    return 'Markér: \"$title\"';
  }

  @override
  String agentSummaryCreateDocument(String title) {
    return 'Opret dokumentet \"$title\"';
  }

  @override
  String agentSummaryCreateFollowUp(Object title) {
    return 'Opret opfølgningsopgave: \"$title\"';
  }

  @override
  String agentSummaryCreateFollowUpRelated(Object title, Object relation) {
    return 'Opret opfølgningsopgave: \"$title\" — $relation';
  }

  @override
  String agentSummaryCreateProject(Object project) {
    return 'Opret projektet \"$project\" og flyt opgaven dertil';
  }

  @override
  String agentSummaryCreateTask(Object title) {
    return 'Opret opgave: $title';
  }

  @override
  String agentSummaryDocumentVersion(String title) {
    return 'Ny version af \"$title\"';
  }

  @override
  String agentSummaryFollowUpTask(Object title) {
    return 'Opfølgningsopgave: $title';
  }

  @override
  String agentSummaryGoalRevisionCadence(String value) {
    return 'Ændr kadencen til $value';
  }

  @override
  String agentSummaryGoalRevisionPeriod(String value) {
    return 'Ændr perioden til $value';
  }

  @override
  String agentSummaryGoalRevisionScope(String value) {
    return 'gælder for $value';
  }

  @override
  String agentSummaryGoalRevisionTarget(String value) {
    return 'Ændr målet til $value';
  }

  @override
  String agentSummaryLinkPullRequest(String number, String title) {
    return 'Knyt pull request #$number \"$title\"';
  }

  @override
  String agentSummaryMigrateItem(Object title) {
    return 'Flyt til opfølgningsopgave: \"$title\"';
  }

  @override
  String get agentSummaryRecommendNextSteps => 'Anbefal næste skridt';

  @override
  String agentSummaryRecommendNextStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Anbefal $count næste skridt',
      one: 'Anbefal 1 næste skridt',
    );
    return '$_temp0';
  }

  @override
  String agentSummaryRestoreItem(Object title) {
    return 'Gendan: \"$title\"';
  }

  @override
  String agentSummaryReviseTimeEntryText(Object summary) {
    return 'Revider teksten i tidsregistreringen: \"$summary\"';
  }

  @override
  String agentSummarySetDueDate(Object date) {
    return 'Sæt forfaldsdatoen til $date';
  }

  @override
  String agentSummarySetEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Sæt estimatet til $minutes minutter',
      one: 'Sæt estimatet til 1 minut',
    );
    return '$_temp0';
  }

  @override
  String agentSummarySetLanguage(Object language) {
    return 'Sæt sproget til \"$language\"';
  }

  @override
  String agentSummarySetPriority(Object priority) {
    return 'Sæt prioriteten til $priority';
  }

  @override
  String agentSummarySetProject(Object project) {
    return 'Flyt til projektet \"$project\"';
  }

  @override
  String agentSummarySetStatus(Object status) {
    return 'Sæt status til $status';
  }

  @override
  String agentSummarySetTitle(Object title) {
    return 'Sæt titlen til \"$title\"';
  }

  @override
  String agentSummarySuggestEventTime(String range) {
    return 'Sæt begivenhedens tid til $range';
  }

  @override
  String get agentSummarySuggestFollowUpTask => 'Foreslå en opfølgningsopgave';

  @override
  String get agentSummarySuggestNote => 'Tilføj denne note til begivenheden';

  @override
  String agentSummarySuggestPerson(Object name) {
    return '$name var med';
  }

  @override
  String get agentSummarySuggestPersonUnnamed => 'Nogen var med';

  @override
  String agentSummaryTimeEntry(Object range, Object summary) {
    return 'Tidsregistrering $range: \"$summary\"';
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
    return 'fra $start';
  }

  @override
  String agentSummaryTimeRangeUntil(Object end) {
    return 'indtil $end';
  }

  @override
  String agentSummaryUncheckItem(Object title) {
    return 'Fjern markering: \"$title\"';
  }

  @override
  String agentSummaryUpdateItem(Object title) {
    return 'Ændr: \"$title\"';
  }

  @override
  String agentSummaryUpdateProjectStatus(Object status) {
    return 'Sæt projektstatus til $status';
  }

  @override
  String get agentSummaryUpdateTimeEntry => 'Opdater tidsregistrering';

  @override
  String agentSummaryUpdateTimeEntryRange(Object range) {
    return 'Opdater tidsregistrering $range';
  }

  @override
  String agentSummaryUpdateTimeEntryRangeText(Object range, Object summary) {
    return 'Opdater tidsregistrering $range: \"$summary\"';
  }

  @override
  String get agentTabActivity => 'Aktivitet';

  @override
  String get agentTabConversations => 'Samtaler';

  @override
  String get agentTabObservations => 'Observationer';

  @override
  String get agentTabReports => 'Rapporter';

  @override
  String get agentTabStats => 'Statistik';

  @override
  String get agentTemplateAggregateTokenUsageHeading => 'Aggregeret token-brug';

  @override
  String get agentTemplateAssignedLabel => 'Skabelon';

  @override
  String get agentTemplateCreatedSuccess => 'Skabelon oprettet';

  @override
  String get agentTemplateCreateTitle => 'Opret skabelon';

  @override
  String get agentTemplateDeleteConfirm =>
      'Slette denne skabelon? Det kan ikke gøres om.';

  @override
  String get agentTemplateDeleteHasInstances =>
      'Kan ikke slette: aktive agenter bruger denne skabelon.';

  @override
  String get agentTemplateDisplayNameLabel => 'Navn';

  @override
  String get agentTemplateEditTitle => 'Rediger skabelon';

  @override
  String get agentTemplateEvolutionTab => 'Evolution';

  @override
  String get agentTemplateEvolveApprove => 'Godkend & Gem';

  @override
  String get agentTemplateEvolveReject => 'Afvis';

  @override
  String get agentTemplateGeneralDirectiveHint =>
      'Definer agentens personlighed, værktøjer, mål og interaktionsstil...';

  @override
  String get agentTemplateGeneralDirectiveLabel => 'Generel direktiv';

  @override
  String get agentTemplateInstanceBreakdownHeading => 'Hændelsesopdeling';

  @override
  String agentTemplateInstanceLastActive(String date) {
    return 'Sidst vågen: $date';
  }

  @override
  String get agentTemplateInstanceNeverActive => 'Aldrig vækket';

  @override
  String get agentTemplateInstanceOpenTask => 'Åbn opgave';

  @override
  String get agentTemplateInstancesEmpty => 'Ingen instanser endnu.';

  @override
  String get agentTemplateInstancesHeading => 'Instanser';

  @override
  String agentTemplateInstanceStarted(String date) {
    return 'Startet den $date';
  }

  @override
  String get agentTemplateKindDayAgent => 'Dagagent';

  @override
  String get agentTemplateKindEventAgent => 'Event Agent';

  @override
  String get agentTemplateKindImprover => 'Skabelonforbedrer';

  @override
  String get agentTemplateKindProjectAgent => 'Projektagent';

  @override
  String get agentTemplateKindTaskAgent => 'Task Agent';

  @override
  String get agentTemplateMetricsTotalWakes => 'Vækninger i alt';

  @override
  String get agentTemplateNoneAssigned => 'Ingen skabelon tildelt';

  @override
  String get agentTemplateNoTemplates =>
      'Ingen skabeloner tilgængelige. Opret først en i Indstillinger.';

  @override
  String get agentTemplateNotFound => 'Skabelon ikke fundet';

  @override
  String get agentTemplateNoVersions => 'Ingen versioner';

  @override
  String get agentTemplateReportDirectiveHint =>
      'Definer rapportstrukturen, de nødvendige sektioner og formateringsreglerne...';

  @override
  String get agentTemplateReportDirectiveLabel => 'Rapportdirektivet';

  @override
  String get agentTemplateReportsEmpty => 'Ingen rapporter endnu.';

  @override
  String get agentTemplateReportsTab => 'Rapporter';

  @override
  String get agentTemplateRollbackAction => 'Rul tilbage til denne version';

  @override
  String agentTemplateRollbackConfirm(int version) {
    return 'Rul tilbage til version $version? Agenten bruger denne version ved sin næste vækning.';
  }

  @override
  String get agentTemplateSaveNewVersion => 'Gem';

  @override
  String get agentTemplateSelectTitle => 'Vælg skabelon';

  @override
  String get agentTemplatesEmptyFiltered =>
      'Ingen skabeloner matcher dine filtre.';

  @override
  String get agentTemplateSettingsTab => 'Indstillinger';

  @override
  String get agentTemplatesFilterSectionKind => 'Art';

  @override
  String get agentTemplatesGroupByKind => 'Venlig';

  @override
  String get agentTemplatesGroupNone => 'Alle';

  @override
  String agentTemplatesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skabeloner',
      one: '1 skabelon',
    );
    return '$_temp0';
  }

  @override
  String get agentTemplatesSearchPlaceholder => 'Søg skabeloner...';

  @override
  String get agentTemplateStatsTab => 'Statistik';

  @override
  String get agentTemplateStatusActive => 'Aktiv';

  @override
  String get agentTemplateStatusArchived => 'Arkiveret';

  @override
  String get agentTemplatesTitle => 'Agent-skabeloner';

  @override
  String get agentTemplateSwitchHint =>
      'For at bruge en anden skabelon, ødelæg denne agent og lav en ny.';

  @override
  String get agentTemplateVersionHistoryTitle => 'Versionshistorik';

  @override
  String agentTemplateVersionLabel(int version) {
    return 'Version $version';
  }

  @override
  String get agentTemplateVersionSaved => 'Ny version gemt';

  @override
  String get agentThreadReportLabel => 'Rapport lavet under denne vækning';

  @override
  String get agentTokenUsageCachedTokens => 'Cachet';

  @override
  String get agentTokenUsageCacheHitRate => 'Cache-hits';

  @override
  String get agentTokenUsageEmpty => 'Ingen token-brug registreret endnu.';

  @override
  String agentTokenUsageErrorLoading(String error) {
    return 'Kunne ikke indlæse tokenforbrug: $error';
  }

  @override
  String get agentTokenUsageHeading => 'Tokenbrug';

  @override
  String get agentTokenUsageInputTokens => 'Input';

  @override
  String get agentTokenUsageModel => 'Model';

  @override
  String get agentTokenUsageOutputTokens => 'Output';

  @override
  String get agentTokenUsageThoughtsTokens => 'Tanker';

  @override
  String get agentTokenUsageTotalTokens => 'Total';

  @override
  String get agentTokenUsageWakeCount => 'Vækninger';

  @override
  String get agentUpdateIntervalDaily => 'Én gang om dagen';

  @override
  String get agentUpdateIntervalDecrease => 'Opdater oftere';

  @override
  String get agentUpdateIntervalHelp =>
      'En ændring i projektet markerer resuméet som forældet; en af dine enheder opdaterer det ved næste opdateringstidspunkt. Opdater nu opdaterer det med det samme.';

  @override
  String get agentUpdateIntervalHint =>
      'Forældede resuméer opdateres højst så ofte';

  @override
  String agentUpdateIntervalHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Hver $hours. time',
      one: 'Hver time',
    );
    return '$_temp0';
  }

  @override
  String get agentUpdateIntervalIncrease => 'Opdater sjældnere';

  @override
  String get agentUpdateIntervalLabel => 'Opdateringsfrekvens';

  @override
  String get agentWakeBudgetDecrease => 'Sænk den daglige grænse';

  @override
  String get agentWakeBudgetExhausted =>
      'Grænsen er nået — automatiske opdateringer fortsætter i morgen';

  @override
  String get agentWakeBudgetHelp =>
      'Automatiske opdateringer stopper, når grænsen er nået. Opdater nu virker stadig, op til det dobbelte af grænsen.';

  @override
  String get agentWakeBudgetIncrease => 'Hæv den daglige grænse';

  @override
  String get agentWakeBudgetLabel => 'Daglig grænse for vækninger';

  @override
  String agentWakeBudgetUsage(int used, int max) {
    return '$used af $max brugt i dag';
  }

  @override
  String agentWakeBudgetValue(int count) {
    return '$count pr. dag';
  }

  @override
  String agentWakeCadenceFollowCategory(String cadence) {
    return 'Kategori: $cadence';
  }

  @override
  String agentWakeCadenceFollowDefault(String cadence) {
    return 'Appens standard: $cadence';
  }

  @override
  String get agentWakeCadenceHourly => 'Højst hver time';

  @override
  String get agentWakeCadenceLabel => 'Opdateringsrytme';

  @override
  String get agentWakeCadenceLive => '2 minutter efter en ændring';

  @override
  String get agentWakeCadenceRecordingsOnly => 'Kun efter optagelser';

  @override
  String get aggregationDailyAvg => 'Dagligt gennemsnit';

  @override
  String get aggregationDailyMax => 'Dagligt maksimum';

  @override
  String get aggregationDailySum => 'Daglig sum';

  @override
  String get aggregationHourlySum => 'Timebeløb';

  @override
  String get aggregationNone => 'Råværdier';

  @override
  String get aiAssistantTitle => 'Generer...';

  @override
  String get aiAttributionAgent => 'Agent';

  @override
  String get aiAttributionArtifactOutput => 'Output';

  @override
  String get aiAttributionCompletedAt => 'Afsluttet';

  @override
  String get aiAttributionCost => 'Pris';

  @override
  String get aiAttributionCostUnknown => 'Pris ukendt';

  @override
  String get aiAttributionCreator => 'Oprettet af';

  @override
  String get aiAttributionDiagnostics => 'Diagnostik';

  @override
  String get aiAttributionDuration => 'Varighed';

  @override
  String get aiAttributionInteractions => 'Interaktioner';

  @override
  String get aiAttributionLoading => 'Indlæser AI-kilde…';

  @override
  String get aiAttributionNoInteractionDetails =>
      'Der er ingen detaljer om interaktionerne.';

  @override
  String get aiAttributionNotRecorded => 'Oprindelse ikke registreret';

  @override
  String get aiAttributionOpenTask => 'Åbn opgave';

  @override
  String get aiAttributionProfile => 'Profil';

  @override
  String get aiAttributionRequestEvidence => 'Forespørgsel';

  @override
  String get aiAttributionResponseEvidence => 'Svar';

  @override
  String aiAttributionSecondary(String model, String time, int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount kald',
      one: '1 kald',
      zero: 'ingen kald',
    );
    return '$model · $time · $_temp0';
  }

  @override
  String get aiAttributionSkill => 'Færdighed';

  @override
  String get aiAttributionSource => 'Kilde';

  @override
  String get aiAttributionStartedAt => 'Startet';

  @override
  String get aiAttributionStatus => 'Status';

  @override
  String get aiAttributionStatusCancelled => 'Annulleret';

  @override
  String get aiAttributionStatusFailed => 'Mislykket';

  @override
  String get aiAttributionStatusPartial => 'Delvis';

  @override
  String get aiAttributionStatusSucceeded => 'Fuldført';

  @override
  String aiAttributionSummary(String actor, String trigger, String status) {
    return '$actor · $trigger · $status';
  }

  @override
  String get aiAttributionTask => 'Opgave';

  @override
  String get aiAttributionTitle => 'AI-kilde';

  @override
  String aiAttributionTokenBreakdown(
    String input,
    String output,
    String cached,
    String reasoning,
  ) {
    return 'Input: $input · Output: $output · Cachet: $cached · Ræsonnering: $reasoning';
  }

  @override
  String get aiAttributionTokens => 'Tokens';

  @override
  String get aiAttributionTokenUsageUnknown => 'Tokenforbrug ukendt';

  @override
  String get aiAttributionTrigger => 'Udløser';

  @override
  String get aiAttributionTriggerAgent => 'Agent';

  @override
  String get aiAttributionTriggerAutomatic => 'Automatisk';

  @override
  String get aiAttributionTriggerImported => 'Importeret';

  @override
  String get aiAttributionTriggerManual => 'Manuel';

  @override
  String get aiAttributionTriggerScheduled => 'Planlagt';

  @override
  String get aiAttributionTriggerSynced => 'Fra synkronisering';

  @override
  String get aiAttributionUnavailable => 'AI-kilden er ikke tilgængelig.';

  @override
  String get aiAttributionUnknownCreator => 'Ukendt ophav';

  @override
  String get aiAttributionUnknownModel => 'Ukendt model';

  @override
  String get aiAttributionYou => 'Dig';

  @override
  String get aiCapabilityChipImageGeneration => 'Billedgenerering';

  @override
  String get aiCapabilityChipImageRecognition => 'Billedgenkendelse';

  @override
  String get aiCapabilityChipThinking => 'Tænkning';

  @override
  String get aiCapabilityChipTranscription => 'Udskrift';

  @override
  String get aiCardCompanionOpenFullScreen => 'Vis følgesvend i fuld skærm';

  @override
  String get aiCardCompanionStageNextOutfit => 'Skift tøj';

  @override
  String get aiCardCompanionStageTitle => 'Følgesvend i fuld skærm';

  @override
  String aiCardHistoryToggle(int count) {
    return 'Historie · $count';
  }

  @override
  String get aiCardMenuActionDelete => 'Slet';

  @override
  String get aiCardMenuActionDuplicate => 'Dupliker';

  @override
  String get aiCardMenuActionEdit => 'Redigér';

  @override
  String get aiCardMenuActionReset => 'Nulstil til standard';

  @override
  String get aiCardMenuTooltip => 'Flere aktioner';

  @override
  String get aiCardProposalConfirmed => 'Bekræftet';

  @override
  String get aiCardProposalDismissed => 'Afvist';

  @override
  String get aiCardProposalKindAdd => 'Tilføj';

  @override
  String get aiCardProposalKindDue => 'Forfald';

  @override
  String get aiCardProposalKindEstimate => 'Estimat';

  @override
  String get aiCardProposalKindLabel => 'Label';

  @override
  String get aiCardProposalKindMedia => 'Medier';

  @override
  String get aiCardProposalKindNote => 'Note';

  @override
  String get aiCardProposalKindPriority => 'Prioritet';

  @override
  String get aiCardProposalKindRemove => 'Fjern';

  @override
  String get aiCardProposalKindStatus => 'Status';

  @override
  String get aiCardProposalKindUpdate => 'Opdatering';

  @override
  String get aiCardReadMore => 'mere';

  @override
  String get aiCardShowLess => 'mindre';

  @override
  String get aiCardStatusChangesHint =>
      'Bekræft hver for sig. En færdig opgave forsvinder fra dine lister over åbne opgaver.';

  @override
  String get aiCardStatusChangesTitle => 'Statusændringer';

  @override
  String get aiCardTitle => 'AI-oversigt';

  @override
  String get aiCardUnmetRequestNoReason =>
      'Mine observationer forklarer, hvad der gik galt.';

  @override
  String get aiCardUnmetRequestShowObservations => 'Se observationer';

  @override
  String get aiCardUnmetRequestTitle => 'Jeg kunne ikke gøre det, du bad om';

  @override
  String get aiConfigFailedToLoadModelsGeneric =>
      'Kunne ikke indlæse modellerne. Prøv venligst igen.';

  @override
  String get aiConfigNoModelsAvailable =>
      'Der er endnu ikke konfigureret AI-modeller. Tilføj venligst en i indstillingerne.';

  @override
  String get aiConfigNoSuitableModelsAvailable =>
      'Ingen modeller opfylder kravene til denne prompt. Konfigurer venligst modeller, der understøtter de nødvendige funktioner.';

  @override
  String get aiConfigSelectProviderModalTitle => 'Vælg Inferensudbyder';

  @override
  String get aiConfigSelectProviderTypeModalTitle => 'Vælg udbydertype';

  @override
  String get aiConfigUseReasoningFieldLabel => 'Brug ræsonnering';

  @override
  String aiConsumptionAttributionReference(String id) {
    return 'Kilde $id';
  }

  @override
  String aiConsumptionCallsLine(int count, int measured) {
    return 'AI-opkald: $count · Impact målt for $measured';
  }

  @override
  String aiConsumptionCostLine(String cost) {
    return 'Pris: $cost';
  }

  @override
  String get aiConsumptionDurationLessThanMinute => 'Mindre end 1 min';

  @override
  String aiConsumptionDurationLine(String duration) {
    return 'Beregningstid: $duration';
  }

  @override
  String aiConsumptionImpactLine(String energy, String carbon, String water) {
    return 'Impact: $energy · $carbon CO₂e · $water vand';
  }

  @override
  String aiConsumptionLedgerCap(int limit) {
    return 'Viser de nyeste $limit-kald i denne periode';
  }

  @override
  String get aiConsumptionLedgerTitle => 'Seneste opkald';

  @override
  String get aiConsumptionMetricsNotReported => 'Ikke rapporteret';

  @override
  String aiConsumptionTokensLabel(String tokens) {
    return '$tokens tokens';
  }

  @override
  String aiConsumptionTokensLine(String input, String output) {
    return 'Tokens: $input i · $output ud';
  }

  @override
  String get aiConsumptionTypeAgentTurn => 'Agent-turn';

  @override
  String get aiConsumptionTypeAudioSummary => 'Resumé';

  @override
  String get aiConsumptionTypeAudioTranscription => 'Udskrift';

  @override
  String get aiConsumptionTypeEmbeddingIndexing => 'Indeksering af embeddings';

  @override
  String get aiConsumptionTypeImageAnalysis => 'Billedanalyse';

  @override
  String get aiConsumptionTypeImageGeneration => 'Billedgenerering';

  @override
  String get aiConsumptionTypePromptGeneration => 'Promptgenerering';

  @override
  String get aiConsumptionTypeTextGeneration => 'Tekstgenerering';

  @override
  String aiConsumptionWorkGroup(int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount kald',
      one: '1 kald',
    );
    return 'AI-arbejde · $_temp0';
  }

  @override
  String aiDeleteToastCascadeDescription(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Også fjernet $count modeller: $names',
      one: 'Også fjernet 1 model: $names',
    );
    return '$_temp0';
  }

  @override
  String aiDeleteToastErrorTitle(String name) {
    return 'Kunne ikke slette $name';
  }

  @override
  String get aiDeleteToastModelTitle => 'Model slettet';

  @override
  String get aiDeleteToastProfileTitle => 'Profil slettet';

  @override
  String get aiDeleteToastPromptTitle => 'Prompt slettet';

  @override
  String get aiDeleteToastProviderTitle => 'Udbyder slettet';

  @override
  String get aiDeleteToastSkillTitle => 'Færdighed slettet';

  @override
  String get aiDeleteToastUndoAction => 'Fortryd';

  @override
  String get aiFormCancel => 'Annuller';

  @override
  String get aiFormFixErrors => 'Ret venligst fejl, før du gemmer';

  @override
  String get aiFormNoChanges => 'Ingen ugemte ændringer';

  @override
  String get aiImageAnalysisPickerDefaultBadge => 'Default';

  @override
  String get aiImageAnalysisPickerTitle => 'Vælg en billedanalysemodel';

  @override
  String get aiImageGenerationPickerTitle => 'Vælg en billedgenereringsmodel';

  @override
  String get aiImpactBreakdownBoth => 'Begge dele';

  @override
  String get aiImpactBreakdownCategory => 'Efter kategori';

  @override
  String get aiImpactBreakdownModel => 'Efter model';

  @override
  String get aiImpactCategoryTitle => 'Kategoriopdeling';

  @override
  String get aiImpactChartHint =>
      'Tryk på en bar for at afgrænse opkald · Tap en serie for at isolere';

  @override
  String get aiImpactChartShareCaption => 'Sammensætning over tid';

  @override
  String get aiImpactChartShareSegment => 'Del';

  @override
  String aiImpactChartTitle(String metric) {
    return '$metric efter kategori';
  }

  @override
  String aiImpactChartTitleModel(String metric) {
    return '$metric efter model';
  }

  @override
  String get aiImpactCoverageNote =>
      'Energi, CO₂e og omkostninger måles kun for skymodeller.';

  @override
  String get aiImpactEmptyBody =>
      'AI-opkald fra dine opgaver og agenter vil dukke op her.';

  @override
  String get aiImpactEmptyTitle => 'Ingen AI-brug i dette område';

  @override
  String get aiImpactKpiCarbon => 'CO₂E';

  @override
  String get aiImpactKpiCost => 'OMKOSTNINGER';

  @override
  String aiImpactKpiDeltaBaseline(String period) {
    return 'vs $period';
  }

  @override
  String get aiImpactKpiEnergy => 'ENERGI';

  @override
  String get aiImpactKpiRequests => 'ANMODNINGER';

  @override
  String get aiImpactKpiTokens => 'TOKENS';

  @override
  String get aiImpactLedgerClearFilter => 'Vis alt';

  @override
  String get aiImpactLoadError => 'Kunne ikke indlæse AI-påvirkningsdata';

  @override
  String get aiImpactLocationColumn => 'BELIGGENHED';

  @override
  String get aiImpactLocationTitle => 'Indvirkning efter placering';

  @override
  String get aiImpactLocationUnknown => 'Ukendt';

  @override
  String get aiImpactMetricCarbon => 'CO₂e';

  @override
  String get aiImpactMetricCost => 'Omkostninger';

  @override
  String get aiImpactMetricEnergy => 'Energi';

  @override
  String get aiImpactMetricRequests => 'Anmodninger';

  @override
  String get aiImpactMetricTokens => 'Tokens';

  @override
  String aiImpactModelCallsLabel(String count) {
    return '$count kalder';
  }

  @override
  String get aiImpactModelColumn => 'MODEL';

  @override
  String get aiImpactModelCostHeavy => 'Omkostningstungt';

  @override
  String get aiImpactModelCoverageNote =>
      'Lokale modeller er udelukket fra dette diagram.';

  @override
  String get aiImpactModelOther => 'Andre modeller';

  @override
  String aiImpactModelRatePerMillion(String cost) {
    return '$cost/1M tok';
  }

  @override
  String get aiImpactModelTitle => 'Modelopdeling';

  @override
  String get aiImpactModelUnknown => 'Ukendt model';

  @override
  String get aiImpactRenewableColumn => 'VEDVARENDE ENERGI';

  @override
  String get aiImpactTitle => 'AI-indflydelse';

  @override
  String get aiInferenceErrorAuthenticationTitle =>
      'Autentificering mislykkedes';

  @override
  String get aiInferenceErrorConnectionFailedTitle =>
      'Forbindelsen mislykkedes';

  @override
  String get aiInferenceErrorInvalidRequestTitle => 'Ugyldig anmodning';

  @override
  String get aiInferenceErrorOutOfCreditSuggestion =>
      'Fyld kredit på din konto hos udbyderen, eller vælg en model fra en anden udbyder i Indstillinger.';

  @override
  String get aiInferenceErrorOutOfCreditTitle => 'Ingen kredit tilbage';

  @override
  String get aiInferenceErrorRateLimitTitle => 'Hastighedsgrænse overskredet';

  @override
  String get aiInferenceErrorRetryButton => 'Prøv igen';

  @override
  String get aiInferenceErrorServerTitle => 'Serverfejl';

  @override
  String get aiInferenceErrorSuggestionsTitle => 'Forslag:';

  @override
  String get aiInferenceErrorTimeoutTitle => 'Anmodning udløbet';

  @override
  String get aiInferenceErrorUnknownTitle => 'Fejl';

  @override
  String get aiInternalsTitle => 'Agentdetaljer';

  @override
  String get aiModelCardDeleteTooltip => 'Slet model';

  @override
  String get aiModelPickerByProviderLabel => 'Vælg en udbyder';

  @override
  String get aiModelPickerCurrentDefaultLabel => 'Nuværende standard';

  @override
  String aiModelPickerProviderModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count models',
      one: '1 model',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchBannerCta => 'Se modeller';

  @override
  String aiModelWatchBannerHeadline(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$provider har $count nye modeller',
      one: '$provider har en ny model',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerMoreModels(int count, String models) {
    return '$models og $count mere';
  }

  @override
  String aiModelWatchBannerSemanticLabel(String providerName) {
    return 'Banner om nye modeller hos $providerName';
  }

  @override
  String get aiModelWatchMarkSeenButton => 'Markér som set';

  @override
  String get aiModelWatchNewBadge => 'Ny';

  @override
  String aiModelWatchNewModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nye modeller',
      one: '1 ny model',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchToggleSubtitle =>
      'Lotti kigger på denne udbyders modelliste med et par timers mellemrum og giver dig besked, når der dukker en model op, som ikke var der før.';

  @override
  String get aiModelWatchToggleTitle => 'Giv mig besked om nye modeller';

  @override
  String get aiOllamaInstallButton => 'Installer';

  @override
  String get aiOllamaInstallCommandHint =>
      'Kør denne kommando i din terminal for at installere den:';

  @override
  String get aiOllamaInstallDiskFull =>
      'Disken er fuld. Frigør noget plads, og prøv igen.';

  @override
  String aiOllamaInstallFailed(String error) {
    return 'Installationen mislykkedes: $error';
  }

  @override
  String get aiOllamaInstallGeneric =>
      'Noget gik galt. Tjek din Ollama-installation, og prøv igen.';

  @override
  String get aiOllamaInstalling => 'Installerer model…';

  @override
  String get aiOllamaInstallModelNotFound =>
      'Modellen blev ikke fundet i Ollama-biblioteket.';

  @override
  String get aiOllamaInstallQuestion => 'Installere den nu fra Lotti?';

  @override
  String get aiOllamaInstallServerUnreachable =>
      'Ollama-serveren kan ikke nås. Kører den?';

  @override
  String aiOllamaInstallStartFailed(int status) {
    return 'Ollama kunne ikke starte downloadet (HTTP $status).';
  }

  @override
  String get aiOllamaInstallTimedOut =>
      'Downloadet tog for lang tid. Tjek din forbindelse, og prøv igen.';

  @override
  String aiOllamaModelInstalledSuccessfully(String modelName) {
    return 'Model \"$modelName\" installeret med succes!';
  }

  @override
  String aiOllamaModelNotInstalledMessage(String model) {
    return 'Modellen \"$model\" er ikke installeret.';
  }

  @override
  String get aiOllamaModelNotInstalledTitle => 'Modellen er ikke installeret';

  @override
  String get aiOllamaProviderMissing =>
      'Der er ingen Ollama-udbyder sat op. Tilføj en i indstillingerne.';

  @override
  String get aiPickProviderBadgeDesktopOnly => 'KUN SKRIVEBORD';

  @override
  String get aiPickProviderBadgeNew => 'NYT';

  @override
  String get aiPickProviderBadgeRecommended => 'ANBEFALET';

  @override
  String get aiPickProviderContinueButton => 'Fortsæt';

  @override
  String get aiPickProviderDontShowAgainButton => 'Vis ikke igen';

  @override
  String get aiPickProviderFooterHint =>
      'Du kan tilføje flere udbydere senere i Settings → AI. Din API-nøgle gemmes lokalt.';

  @override
  String get aiPickProviderModalTitle => 'Opsætning af AI-funktioner';

  @override
  String get aiPickProviderSubtitle =>
      'Vælg en udbyder til at komme i gang. Vi opsætter automatisk modeller og en startprofil.';

  @override
  String get aiProfileCardInUseBadge => 'I brug';

  @override
  String get aiProfileModelPickerSearchHint => 'Søg modeller...';

  @override
  String get aiProfileSlotModelMissing => 'Mangler';

  @override
  String get aiProviderAlibabaName => 'Alibaba Cloud (Qwen)';

  @override
  String get aiProviderAnthropicName => 'Anthropic Claude';

  @override
  String get aiProviderCardDraftBadge => 'DRAFT';

  @override
  String get aiProviderCardFixButton => 'Ret';

  @override
  String aiProviderCardModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count models',
      one: '1 model',
    );
    return '$_temp0';
  }

  @override
  String aiProviderCardModelCountWithLastUsed(int count, String lastUsed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modeller · Sidst brugt $lastUsed',
      one: '1 model · Sidst brugte $lastUsed',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardOllamaHint => 'Sørg for, at Ollama kører';

  @override
  String aiProviderCardStatusConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Connected · $count modeller',
      one: 'Forbundet · 1 model',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardStatusConnectedShort => 'Forbundet';

  @override
  String get aiProviderCardStatusInvalidKey => 'Ugyldig nøgle';

  @override
  String get aiProviderCardStatusOffline =>
      'Offline · Sørg for, at Ollama kører';

  @override
  String get aiProviderCardStatusOfflineShort => 'Offline';

  @override
  String get aiProviderConnectBackToProviders => 'Tilbage til udbydere';

  @override
  String get aiProviderConnectBreadcrumbAdd => 'Tilføj udbyder';

  @override
  String get aiProviderConnectFieldBaseUrlHint =>
      'Lad det stå tomt for at bruge det officielle endpoint';

  @override
  String get aiProviderConnectFieldBaseUrlLabelOptional =>
      'Basis-URL (valgfrit)';

  @override
  String get aiProviderConnectFieldBaseUrlPlaceholder =>
      'https://api.example.com';

  @override
  String get aiProviderConnectFieldDisplayNameHint =>
      'Vist på din udbyderliste';

  @override
  String get aiProviderConnectionCheckingLabel =>
      'Tjekker nøglen, lister tilgængelige modeller...';

  @override
  String aiProviderConnectionFailedBadResponseDetail(String type) {
    return 'Uventet responsform: $type';
  }

  @override
  String aiProviderConnectionFailedHttpDetail(int status, String message) {
    return 'HTTP $status · $message';
  }

  @override
  String get aiProviderConnectionFailedInvalidBaseUrlDetail =>
      'Basis-URL\'en skal inkludere http(s)-skemaet og værten (f.eks. https://api.example.com)';

  @override
  String aiProviderConnectionFailedNetworkDetail(String message) {
    return '$message';
  }

  @override
  String get aiProviderConnectionFailedTimeoutDetail => 'Anmodning udløbet';

  @override
  String aiProviderConnectionFailedTitle(String providerName) {
    return 'Kunne ikke nå $providerName. Tjek nøglen eller dit netværk.';
  }

  @override
  String get aiProviderConnectionRetestButton => 'Gentest';

  @override
  String get aiProviderConnectionRetryButton => 'Nyt forsøg';

  @override
  String aiProviderConnectionVerifiedSubtitle(int count, int ms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modeller tilgængelige på din konto · Svarede i ${ms}ms',
      one: '1 model tilgængelig på din konto · Svarede i ${ms}ms',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderConnectionVerifiedTitle => 'Forbindelse bekræftet';

  @override
  String aiProviderConnectKeyHelperLink(String url) {
    return 'Få en nøgle på $url';
  }

  @override
  String get aiProviderConnectKeyHiddenLabel => 'Skjult';

  @override
  String get aiProviderConnectKeyPrivacyHint =>
      'Din API-nøgle forlader aldrig din enhed.';

  @override
  String aiProviderConnectPageTitle(String providerName) {
    return 'Forbind $providerName';
  }

  @override
  String get aiProviderConnectSaveAndContinue => 'Gem & Fortsæt';

  @override
  String get aiProviderConnectSaveAsDraft => 'Gem som udkast';

  @override
  String get aiProviderConnectSavedAsDraftToast => 'Gemt som udkast';

  @override
  String get aiProviderConnectStepChoose => 'Vælg udbyder';

  @override
  String get aiProviderConnectStepConnect => 'Forbind';

  @override
  String get aiProviderConnectStepReview => 'Anmeldelse';

  @override
  String get aiProviderDetailAddModelButton => 'Tilføj model';

  @override
  String get aiProviderDetailApiKeyLabel => 'API-nøgle';

  @override
  String get aiProviderDetailBackTooltip => 'Tilbage';

  @override
  String get aiProviderDetailBaseUrlLabel => 'Basis-URL';

  @override
  String get aiProviderDetailConnectionTitle => 'Forbindelse';

  @override
  String get aiProviderDetailDangerZoneTitle => 'Farezone';

  @override
  String get aiProviderDetailDisplayNameLabel => 'Visningsnavn';

  @override
  String get aiProviderDetailEditButton => 'Rediger';

  @override
  String get aiProviderDetailEditTooltip => 'Redigeringsudbyder';

  @override
  String get aiProviderDetailLoadError =>
      'Kunne ikke indlæse denne udbyder. Prøv igen fra AI-indstillingslisten.';

  @override
  String get aiProviderDetailMissingMessage =>
      'Denne udbyder er ikke længere tilgængelig.';

  @override
  String aiProviderDetailModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modeller · $count',
      one: 'Modeller · 1',
      zero: 'Models',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderDetailNoModelsMessage =>
      'Ingen modeller endnu. Tilføj én for at begynde at bruge denne udbyder.';

  @override
  String get aiProviderDetailPageTitle => 'Udbyderoplysninger';

  @override
  String get aiProviderDetailProfilesUsingTitle =>
      'Profiler der bruger denne udbyder';

  @override
  String get aiProviderDetailRemoveButton => 'Fjern udbyderen';

  @override
  String get aiProviderDetailRemoveDescription =>
      'Det sletter udbyderen og alle modeller, der er afhængige af den. Det kan ikke gøres om.';

  @override
  String get aiProviderDetailRemoveTitle => 'Fjern denne udbyder';

  @override
  String get aiProviderDetailValueUnset => 'Ikke sat';

  @override
  String get aiProviderElevenLabsName => 'ElevenLabs';

  @override
  String get aiProviderGeminiName => 'Google Gemini';

  @override
  String get aiProviderGenericOpenAiName => 'OpenAI-kompatibel';

  @override
  String get aiProviderMeliousName => 'Melious.ai';

  @override
  String get aiProviderMistralName => 'Mistral';

  @override
  String get aiProviderNebiusAiStudioName => 'Nebius AI Studio';

  @override
  String get aiProviderOllamaName => 'Ollama';

  @override
  String get aiProviderOmlxName => 'oMLX (lokal)';

  @override
  String get aiProviderOpenAiName => 'OpenAI';

  @override
  String get aiProviderOpenRouterName => 'OpenRouter';

  @override
  String get aiProviderSherpaName => 'sherpa-onnx (på enheden)';

  @override
  String get aiProviderTaglineAlibaba =>
      'Qwen-modeller · multimodal · Lang kontekst';

  @override
  String get aiProviderTaglineAnthropic => 'Familien Claude · Lang kontekst';

  @override
  String get aiProviderTaglineElevenLabs => 'Naturlige stemmer til oplæsning';

  @override
  String get aiProviderTaglineGemini => 'Multimodal · Lydtransskription';

  @override
  String get aiProviderTaglineMelious =>
      'EU-vært · Dynamisk katalog · Eco-ruting';

  @override
  String get aiProviderTaglineOllama => 'Kører lokalt · Ingen skyopkald';

  @override
  String get aiProviderTaglineOmlx => 'Lokal MLX-inferens: · OpenAI-kompatibel';

  @override
  String get aiProviderTaglineOpenAi => 'GPT-familien · Vision + ræsonnement';

  @override
  String get aiProviderTinyAsrName => 'TinyASR (på enheden)';

  @override
  String get aiProviderUnknownName => 'AI-udbyder';

  @override
  String get aiProviderVoxtralName => 'Voxtral (lokal)';

  @override
  String get aiProviderWhisperName => 'Whisper (lokal)';

  @override
  String get aiResponseDeleteCancel => 'Annuller';

  @override
  String get aiResponseDeleteConfirm => 'Slet';

  @override
  String get aiResponseDeleteError =>
      'Undlod at slette AI-svaret. Prøv venligst igen.';

  @override
  String get aiResponseDeleteTitle => 'Slet AI-svar';

  @override
  String get aiResponseDeleteWarning =>
      'Er du sikker på, at du vil slette dette AI-svar? Det kan ikke gøres om.';

  @override
  String get aiResponseShowLess => 'Vis mindre';

  @override
  String get aiResponseShowMore => 'Vis mere';

  @override
  String get aiRunningActivityOpenProgress => 'Vis AI-fremskridt';

  @override
  String get aiRunningAnalyzingImage => 'Analyserer billede';

  @override
  String get aiRunningGeneratingImage => 'Genererer billede';

  @override
  String get aiRunningSummarizingRecording => 'Opsummerer optagelse';

  @override
  String get aiRunningTranscribingAudio => 'Transskriberer lyd';

  @override
  String get aiRunningWorking => 'AI arbejder';

  @override
  String get aiRunningWritingPrompt => 'Skriver en prompt';

  @override
  String get aiSettingsAddedLabel => 'Tilføjet';

  @override
  String get aiSettingsAddModelButton => 'Tilføj model';

  @override
  String get aiSettingsAddModelErrorDescription =>
      'Noget gik galt, da jeg tilføjede modellen. Prøv venligst igen.';

  @override
  String get aiSettingsAddModelErrorTitle => 'Kunne ikke tilføje model';

  @override
  String get aiSettingsAddModelTooltip => 'Tilføj denne model til din udbyder';

  @override
  String get aiSettingsAddProfileButton => 'Tilføj profil';

  @override
  String get aiSettingsAddProviderButton => 'Tilføj udbyder';

  @override
  String get aiSettingsAddSkillButton => 'Tilføj skrivefærdighed';

  @override
  String get aiSettingsAgentWakeConcurrencyDescription =>
      'Vælg hvor mange forskellige agenter, der kan køre inferensen på én gang. Højere værdier reagerer hurtigere, men bruger mere kapacitet til udbyder og enhed.';

  @override
  String get aiSettingsAgentWakeConcurrencyLabel => 'Samtidige agent-vækninger';

  @override
  String get aiSettingsClearAllFiltersTooltip => 'Ryd alle filtre';

  @override
  String get aiSettingsClearFiltersButton => 'Ryd';

  @override
  String get aiSettingsCounterModels => 'Modeller';

  @override
  String get aiSettingsCounterProfiles => 'Profiler';

  @override
  String get aiSettingsCounterProviders => 'Udbydere';

  @override
  String get aiSettingsDefaultProfileDescription =>
      'Reserveprofil til agenter uden en konfigureret model på denne enhed.';

  @override
  String get aiSettingsDefaultWakeCadenceDescription =>
      'Hvor ofte opgaveassistenter opdaterer sig selv, når hverken opgaven eller dens kategori bestemmer det. „Højst hver time“ opdaterer stadig med det samme efter en optagelse, en stoppet timer eller en opgave markeret som færdig, og inden for et minut efter et billede.';

  @override
  String get aiSettingsEmptyDescription =>
      'Tilføj én for at låse op for transskription, billedgenkendelse, billedgenerering og semantisk søgning.';

  @override
  String get aiSettingsEmptyTitle => 'Ingen udbydere endnu';

  @override
  String aiSettingsFilterByCapabilityTooltip(String capability) {
    return 'Filtrer efter $capability-funktion';
  }

  @override
  String aiSettingsFilterByProviderTooltip(String provider) {
    return 'Filtrer efter $provider';
  }

  @override
  String get aiSettingsFilterByReasoningTooltip =>
      'Filtrer efter ræsonnementsevne';

  @override
  String get aiSettingsFtueBannerDescription =>
      'Det tager cirka et minut. Lotti vil opstille modeller og en startprofil til dig.';

  @override
  String get aiSettingsFtueBannerStartButton => 'Start opsætning';

  @override
  String get aiSettingsFtueBannerTitle => 'Tilføj din første AI-udbyder';

  @override
  String get aiSettingsModalityAudio => 'Lyd';

  @override
  String get aiSettingsModalityText => 'Tekst';

  @override
  String get aiSettingsModalityVision => 'Vision';

  @override
  String get aiSettingsNoDefaultProfile => 'Ingen standardprofil';

  @override
  String get aiSettingsNoModelsConfigured => 'Ingen AI-modeller konfigureret';

  @override
  String get aiSettingsNoProvidersConfigured =>
      'Ingen AI-udbydere konfigureret';

  @override
  String get aiSettingsPageLead =>
      'Konfigurer AI-udbydere, de modeller Lotti kan kalde, og inferensprofilerne, der bestemmer, hvilken model der håndterer hvilken opgave.';

  @override
  String get aiSettingsPageTitle => 'AI-indstillinger';

  @override
  String get aiSettingsReasoningLabel => 'Ræsonnering';

  @override
  String get aiSettingsRemoveModelTooltip =>
      'Fjern denne model fra din udbyder';

  @override
  String get aiSettingsSearchHint => 'Søg i AI-indstillinger';

  @override
  String get aiSettingsSearchHintShort => 'Søgning';

  @override
  String get aiSettingsTabModels => 'Modeller';

  @override
  String get aiSettingsTabProfiles => 'Profiler';

  @override
  String get aiSettingsTabProviders => 'Udbydere';

  @override
  String get aiSettingsTabSkills => 'Skrivefærdigheder';

  @override
  String get aiSetupPreviewAcceptButton => 'Accepter og afslut';

  @override
  String get aiSetupPreviewAlreadyAddedSectionLabel => 'Allerede tilføjet';

  @override
  String aiSetupPreviewCategoryFooter(String categoryName) {
    return 'Opret en testkategori $categoryName for at prøve det af.';
  }

  @override
  String aiSetupPreviewConnectedHeader(String providerName) {
    return '$providerName forbundet';
  }

  @override
  String get aiSetupPreviewCustomizeButton => 'Tilpas';

  @override
  String get aiSetupPreviewLead =>
      'Gennemgå, hvad Lotti vil tilføje. Fjern fluebenet i alt, du ikke ønsker; Du kan altid sætte det op senere i hånden.';

  @override
  String get aiSetupPreviewLiveBadge => 'Live';

  @override
  String aiSetupPreviewModalTitle(String providerName) {
    return '$providerName opsætning';
  }

  @override
  String get aiSetupPreviewModelsSectionLabel => 'Modeller';

  @override
  String get aiSetupPreviewProfileSectionLabel => 'Inferensprofil';

  @override
  String get aiSetupPreviewProfileSetActiveBadge => 'Sæt aktiv';

  @override
  String aiSetupResultBulletCategoryCreated(String categoryName) {
    return 'Opret en testkategori $categoryName for at prøve det af';
  }

  @override
  String aiSetupResultBulletCategoryReused(String categoryName) {
    return 'Genbrug af eksisterende testkategori $categoryName';
  }

  @override
  String aiSetupResultBulletModels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Konfigureret $count modeller',
      one: 'Konfigureret 1 model',
    );
    return '$_temp0';
  }

  @override
  String aiSetupResultBulletProfile(String profileName) {
    return 'Oprettet inferensprofil $profileName';
  }

  @override
  String aiSetupResultErrorsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemer',
      one: '1 problem',
    );
    return '$_temp0 under opsætning';
  }

  @override
  String aiSetupResultHeader(String providerName) {
    return '$providerName er forbundet';
  }

  @override
  String aiSetupResultKnownModelsMissing(String providerName) {
    return 'Fandt ikke de nødvendige $providerName modelkonfigurationer';
  }

  @override
  String get aiSetupResultLead =>
      'Vi har arrangeret det for dig. AI-funktioner er klar til brug i din dagbog.';

  @override
  String aiSetupResultModalTitle(String providerName) {
    return '$providerName klar';
  }

  @override
  String get aiSetupResultStartUsingButton => 'Begynd at bruge AI';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Opretter optimerede modeller, prompts og en testkategori';

  @override
  String aiSetupWizardDescription(String providerName) {
    return 'Opsæt eller opdater modeller, prompts og testkategori for $providerName';
  }

  @override
  String get aiSetupWizardRunButton => 'Kør opsætning';

  @override
  String get aiSetupWizardRunLabel => 'Kør opsætningsguiden';

  @override
  String get aiSetupWizardRunningButton => 'Kører…';

  @override
  String get aiSetupWizardSafeToRunMultiple =>
      'Sikkert at køre flere gange – eksisterende genstande vil blive bevaret';

  @override
  String get aiSetupWizardTitle => 'AI Opsætningsguide';

  @override
  String get aiSkillNoProfileConfigured =>
      'Der er ingen AI-profil sat op til denne post, så intet kunne køre.';

  @override
  String get aiSummaryLoadFailed => 'Opgavens agent kunne ikke indlæses';

  @override
  String get aiSummaryPlayTooltip => 'Spilresumé';

  @override
  String get aiSummaryPreparingTooltip => 'Forberedelse af lyd';

  @override
  String get aiSummaryRetry => 'Prøv igen';

  @override
  String get aiSummarySpeakTooltip => 'Læs resuméet højt lokalt';

  @override
  String get aiSummaryStopTooltip => 'Stop';

  @override
  String get aiSummaryThinkingLabel => 'Tænker...';

  @override
  String get aiSummaryTtsUnavailable => 'Tekst-til-tale er ikke tilgængelig';

  @override
  String get aiTaskSummaryTitle => 'AI-opgaveoversigt';

  @override
  String get aiTranscriptionNoModelConfigured =>
      'Der er endnu ikke sat en tale-til-tekst-model op, så denne optagelse kunne ikke transskriberes. Tilføj en under AI-indstillinger, og tryk så på Prøv igen.';

  @override
  String get aiTranscriptionPickerDefaultBadge => 'Default';

  @override
  String get aiTranscriptionPickerTitle => 'Vælg en transskriptionsmodel';

  @override
  String get apiKeyAddPageTitle => 'Tilføj udbyder';

  @override
  String get apiKeyAuthenticationDescription => 'Sikre din API-forbindelse';

  @override
  String get apiKeyAuthenticationTitle => 'Autentificering';

  @override
  String get apiKeyAvailableModelsDescription =>
      'Hurtig-tilføj forudkonfigurerede modeller til denne udbyder';

  @override
  String get apiKeyAvailableModelsTitle => 'Tilgængelige modeller';

  @override
  String get apiKeyBaseUrlLabel => 'Basis-URL';

  @override
  String get apiKeyDisplayNameHint => 'Indtast et venligt navn';

  @override
  String get apiKeyDisplayNameLabel => 'Visningsnavn';

  @override
  String get apiKeyDynamicModelsDescription =>
      'Søg i denne udbyders katalog over levende modeller og tilføj en hvilken som helst model';

  @override
  String get apiKeyEditGoBackButton => 'Gå tilbage';

  @override
  String get apiKeyEditLoadError => 'Kunne ikke indlæse API-nøglekonfiguration';

  @override
  String get apiKeyEditLoadErrorRetry =>
      'Prøv venligst igen eller kontakt support';

  @override
  String get apiKeyEditPageTitle => 'Rediger Udbyder';

  @override
  String get apiKeyHideTooltip => 'Skjul API-nøgle';

  @override
  String get apiKeyInputHint => 'Indtast din API-nøgle';

  @override
  String get apiKeyInputLabel => 'API-nøgle';

  @override
  String apiKeyKnownModelInputLabel(String modalities) {
    return 'I: $modalities';
  }

  @override
  String apiKeyKnownModelOutputLabel(String modalities) {
    return 'Ud: $modalities';
  }

  @override
  String get apiKeyProviderConfigDescription =>
      'Konfigurer dine AI-inferensudbyderindstillinger';

  @override
  String get apiKeyProviderConfigTitle => 'Udbyderkonfiguration';

  @override
  String get apiKeyProviderTypeHint => 'Vælg en udbydertype';

  @override
  String get apiKeyProviderTypeLabel => 'Udbydertype';

  @override
  String get apiKeyShowTooltip => 'Vis API-nøgle';

  @override
  String get appClosingMessage => 'Gemmer alt. Vent et øjeblik.';

  @override
  String get appClosingTitle => 'Lukker Lotti…';

  @override
  String get audioPlayerPause => 'Sæt lyden på pause';

  @override
  String get audioPlayerPlay => 'Afspil lyd';

  @override
  String audioPlayerPosition(String current, String total) {
    return '$current af $total';
  }

  @override
  String get audioPlayerSeekHint =>
      'Stryg op eller ned for at spole frem eller tilbage; tryk eller træk for at flytte afspilningspositionen.';

  @override
  String audioPlayerSpeed(String speed) {
    return 'Afspilningshastighed, $speed';
  }

  @override
  String get audioPlayerTimeline => 'Lydtidslinje';

  @override
  String get audioPlayerWaveform => 'Lydbølgeform';

  @override
  String get audioRecordingDiscardDialogBody =>
      'Denne optagelse vil blive slettet. Der vil ikke blive oprettet lydindtastning, transskription eller opgaveoversigt.';

  @override
  String get audioRecordingDiscardDialogCancel => 'Bliv ved med at optage';

  @override
  String get audioRecordingDiscardDialogConfirm => 'Kasser';

  @override
  String get audioRecordingDiscardDialogTitle => 'Kassere optagelse?';

  @override
  String get audioRecordingLive => 'Optagelse startet';

  @override
  String get audioRecordingPause => 'Pause';

  @override
  String get audioRecordingResume => 'Genoptag';

  @override
  String get audioRecordings => 'Lydoptagelser';

  @override
  String get audioRecordingStop => 'Stop';

  @override
  String get avatarCropHint => 'Træk for at flytte · knib for at zoome';

  @override
  String get avatarCropPreviewLabel => 'Sådan ser det ud på listen';

  @override
  String get avatarCropTitle => 'Vælg ansigtet';

  @override
  String get avatarCropUse => 'Brug foto';

  @override
  String backfillAdvancedRecoveryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count handlinger',
      one: '1 handling',
    );
    return '$_temp0';
  }

  @override
  String get backfillAdvancedRecoveryTitle => 'Avanceret genopretning';

  @override
  String get backfillAskPeersConfirmAccept => 'Spørg jævnaldrende';

  @override
  String backfillAskPeersConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Dette vender alle $count uløselige sekvenslog-poster tilbage til at mangle, så den normale backfill-sweep spørger peers igen. Jævnaldrende, der stadig har nyttelasten, vil reagere; Virkelig uoprettelige bidrag vil igen trække sig tilbage efter 7-dages amnestivinduet. ',
      one: 'Dette vender én uløselig sekvenslog-post tilbage til manglende, så den normale backfill-gennemgang spørger peers igen. Jævnaldrende, der stadig har nyttelasten, vil reagere; Virkelig uoprettelige bidrag vil igen trække sig tilbage efter 7-dages amnestivinduet. ',
    );
    return '$_temp0';
  }

  @override
  String get backfillAskPeersConfirmTitle =>
      'Skal jeg spørge kolleger igen om uløselige poster?';

  @override
  String get backfillAskPeersDescription =>
      'Vend alle uløselige sekvenslog-poster tilbage til manglende og lad den normale backfill sweep genspørge peers.';

  @override
  String get backfillAskPeersProcessing => 'Genåbning...';

  @override
  String get backfillAskPeersTitle => 'Bed peers om uløselig';

  @override
  String backfillAskPeersTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spørg peers om $count poster',
      one: 'Spørg peers om 1 post',
    );
    return '$_temp0';
  }

  @override
  String get backfillCatchUpDescription =>
      'Træk nyligt manglende poster fra jævnaldrende lige nu.';

  @override
  String get backfillClocksDescription =>
      'Giv indstillingsdefinitioner (kategorier, etiketter, vaner, dashboards, målinger og ordbogsord), links mellem poster, agententiteter og agentlinks, der blev gemt uden vektorur, et vektorur, så dine andre enheder kan ordne og modtage dem. Det er nok at køre det på én enhed.';

  @override
  String get backfillClocksFailed => 'Kunne ikke reparere vektorure';

  @override
  String get backfillClocksTitle => 'Vektorure';

  @override
  String get backfillClocksTrigger => 'Reparer vektorure';

  @override
  String backfillDevicesMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enheds-ID\'er',
      one: '1 enheds-ID',
    );
    return '$_temp0';
  }

  @override
  String get backfillManualDescription =>
      'Anmod om alle manglende poster uanset alder. Brug dette til at genoprette ældre synkroniseringshuller.';

  @override
  String get backfillManualProcessing => 'Behandler...';

  @override
  String get backfillManualTitle => 'Manuel tilbagefyldning';

  @override
  String get backfillManualTrigger => 'Anmod om manglende poster';

  @override
  String get backfillRecordsAgentEntities => 'Agententiteter';

  @override
  String get backfillRecordsAgentLinks => 'Agentlinks';

  @override
  String get backfillRecordsAiConfigs => 'AI-indstillinger';

  @override
  String get backfillRecordsConsumptionEvents => 'AI-forbrugshændelser';

  @override
  String get backfillRecordsDefinitions => 'Indstillingsdefinitioner';

  @override
  String get backfillRecordsEmbeddingVectors => 'Indlejringer';

  @override
  String get backfillRecordsEmbeddingVectorsHeld => 'Ventende indlejringer';

  @override
  String get backfillRecordsEntryLinks => 'Links mellem poster';

  @override
  String get backfillRecordsHint =>
      'Inklusive slettede. Enheder, der er synkroniseret, viser de samme tal her; sporede tællere kan variere mellem dem.';

  @override
  String get backfillRecordsJournal => 'Journalposter';

  @override
  String get backfillRecordsNotifications => 'Notifikationer';

  @override
  String get backfillRecordsTitle => 'Poster på denne enhed';

  @override
  String get backfillReRequestDescription =>
      'Anmod om nye indsendelser, der blev anmodet om, men aldrig modtaget. Brug dette, når svarene sidder fast.';

  @override
  String get backfillReRequestProcessing => 'Anmoder igen...';

  @override
  String get backfillReRequestTitle => 'Genanmodning verserer';

  @override
  String get backfillReRequestTrigger => 'Anmodning om ventende poster igen';

  @override
  String get backfillResetUnresolvableDescription =>
      'Nulstil poster, der er markeret som uløselige, tilbage til manglende post, så de kan anmodes om igen. Brug repopulationen efter sekvensloggen.';

  @override
  String get backfillResetUnresolvableProcessing => 'Nulstiller...';

  @override
  String get backfillResetUnresolvableTitle => 'Nulstil Uløselig';

  @override
  String get backfillResetUnresolvableTrigger => 'Nulstil uløselige poster';

  @override
  String get backfillRetireStuckConfirmAccept => 'Udfas nu';

  @override
  String backfillRetireStuckConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Dette markerer $count aktuelt åbne (manglende eller anmodede) sekvenslog-poster som uløselige. Brug dette til at fjerne blokeringen af vandmærket, når indgange har siddet fast i et stykke tid uden at 7-dages amnestivinduet er overstået. Poster kan stadig genoplives, hvis deres nyttelast senere ankommer til disken med en gyldig vektorclock. ',
      one: 'Dette markerer 1 aktuelt åben (manglende eller anmodet om) sekvenslogpost som uløselig. Brug dette til at fjerne blokeringen af vandmærket, når indgange har siddet fast i et stykke tid uden at 7-dages amnestivinduet er overstået. Poster kan stadig genoplives, hvis deres nyttelast senere ankommer til disken med en gyldig vektorclock. ',
    );
    return '$_temp0';
  }

  @override
  String get backfillRetireStuckConfirmTitle =>
      'Pensionere fastlåste poster nu?';

  @override
  String get backfillRetireStuckDescription =>
      'Tving alle aktuelt åbne manglende eller anmodede sekvenslogposter til at være uløselige. Springer 7-dages amnestien over — brug kun for fastklemte rækker, der blokerer vandmærket.';

  @override
  String get backfillRetireStuckProcessing => 'Pensionering...';

  @override
  String get backfillRetireStuckTitle =>
      'Tilbagetrækning af fastlåste indleveringer';

  @override
  String backfillRetireStuckTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Pensionér $count fastlåste indgange',
      one: 'Pensioner 1 fastlåst indgang',
    );
    return '$_temp0';
  }

  @override
  String get backfillStatsBackfilled => 'Tilbagefyldt';

  @override
  String get backfillStatsBurned => 'Brændt';

  @override
  String get backfillStatsByDevice => 'Sporede tællere pr. enhed';

  @override
  String get backfillStatsDeleted => 'Slettet';

  @override
  String get backfillStatsMissing => 'Savnet';

  @override
  String get backfillStatsNoData => 'Ingen synkroniseringsdata tilgængelig';

  @override
  String get backfillStatsReceived => 'Modtaget';

  @override
  String get backfillStatsRefresh => 'Opfrisk stats';

  @override
  String get backfillStatsRequested => 'Efterspurgt';

  @override
  String get backfillStatsSkipped => 'Sprunget over';

  @override
  String backfillStatsThisDevice(String name) {
    return '$name (denne enhed)';
  }

  @override
  String get backfillStatsTitle => 'Synkroniseringsstatistikker';

  @override
  String get backfillStatsTrackedCounters => 'Sporede tællere';

  @override
  String get backfillStatsUnresolvable => 'Uløseligt';

  @override
  String get backfillStatusInboundQueue => 'Indkommende kø';

  @override
  String get backfillStatusMissing => 'Savnet';

  @override
  String get backfillToggleDescription =>
      'Anmodninger om manglende indtastninger fra de sidste 24 timer.';

  @override
  String get backfillToggleTitle => 'Automatisk tilbagefyldning';

  @override
  String get basicSettings => 'Grundlæggende indstillinger';

  @override
  String get calendarHasPlanLabel => 'Har en plan';

  @override
  String get calendarTodayLabel => 'I dag';

  @override
  String get cancelButton => 'Annuller';

  @override
  String get categoryActiveDescription =>
      'Inaktive kategorier vil ikke fremgå i udvælgelseslister';

  @override
  String get categoryActiveSwitchDescription => 'Kan vælges for nye bidrag';

  @override
  String get categoryAgentWakeCadenceDescription =>
      'Bruges af alle opgaver i denne kategori uden egen rytme, også eksisterende opgaver.';

  @override
  String get categoryAiDefaultsDescription =>
      'Sæt standard AI-profil og agentskabelon for nye opgaver i denne kategori';

  @override
  String get categoryAiDefaultsTitle => 'AI-standardindstillinger';

  @override
  String get categoryAutomaticAgentWakesDescription =>
      'Assistenten i denne kategori starter automatisk, når en opgave ændres. Gælder for nye opgaver; eksisterende beholder deres egen indstilling.';

  @override
  String get categoryAutomaticAgentWakesLabel => 'Væk assistenten automatisk';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Transskriber ny lyd, analysér nye billeder, opsummer pull requests og beskriv dokumenter, du redigerer, i denne kategori automatisk';

  @override
  String get categoryAutomaticInferenceLabel => 'Automatisk inferens';

  @override
  String get categoryCreationError =>
      'Ikke i stand til at oprette kategori. Prøv venligst igen.';

  @override
  String get categoryCrumbMovedOut => 'Uden kategori';

  @override
  String categoryCrumbMovedTo(String category) {
    return 'Nu i $category';
  }

  @override
  String get categoryDayPlanDescription =>
      'Gør denne kategori tilgængelig for valg i dagsplanen';

  @override
  String get categoryDayPlanLabel => 'Dagsplanlægning';

  @override
  String get categoryDefaultEventTemplateHint => 'Vælg en skabelon';

  @override
  String get categoryDefaultEventTemplateLabel =>
      'Standard event agent-skabelon';

  @override
  String get categoryDefaultLanguageDescription =>
      'Sæt et standardsprog for opgaver i denne kategori';

  @override
  String get categoryDefaultProfileHint => 'Vælg en profil';

  @override
  String get categoryDefaultTemplateHint => 'Vælg en skabelon';

  @override
  String get categoryDefaultTemplateLabel => 'Standardagent-skabelon';

  @override
  String get categoryDeleteConfirm => 'Ja, slet denne kategori';

  @override
  String get categoryDeleteConfirmation =>
      'Denne handling kan ikke gøres om. Alle bidrag i denne kategori vil forblive, men vil ikke længere blive kategoriseret.';

  @override
  String get categoryDeleteTitle => 'Slette kategori?';

  @override
  String get categoryFavoriteBadgeLabel => 'Favorit';

  @override
  String get categoryFavoriteDescription => 'Sæt denne kategori som favorit';

  @override
  String get categoryIconChooseHint => 'Vælg et ikon';

  @override
  String get categoryIconCreateHint => 'Vælg et ikon';

  @override
  String get categoryIconEditHint => 'Vælg et andet ikon';

  @override
  String get categoryIconLabel => 'Ikon';

  @override
  String get categoryIconPickerTitle => 'Vælg ikon';

  @override
  String get categoryKnowledgeBriefHint =>
      'Flutter-app, repository på github.com/…, kør tests med make test, …';

  @override
  String get categoryKnowledgeBriefLabel => 'Viden om kategorien';

  @override
  String get categoryKnowledgeBriefSectionDescription =>
      'Det, hver AI-prompt for opgaver i denne kategori bør vide: hvad det handler om, hvor koden ligger, konventioner, faldgruber. Tages med ord for ord.';

  @override
  String get categoryKnowledgeBriefSectionTitle => 'Viden om kategorien';

  @override
  String get categoryNameRequired => 'Kategorinavn er påkrævet';

  @override
  String get categoryNotFound => 'Kategori ikke fundet';

  @override
  String get categoryPrivateBadgeLabel => 'Privat';

  @override
  String get categoryPrivateDescription =>
      'Kun synlig, når private bidrag vises';

  @override
  String get categorySearchPlaceholder => 'Søgekategorier…';

  @override
  String get changeSetCardTitle => 'Foreslåede ændringer';

  @override
  String get changeSetConfirmAll => 'Bekræft alt';

  @override
  String get changeSetConfirmError => 'Undlod at ansøge om ændring';

  @override
  String get changeSetItemConfirmed => 'Ændring anvendt';

  @override
  String changeSetItemConfirmedWithWarning(String warning) {
    return 'Anvendt med advarsel: $warning';
  }

  @override
  String get changeSetItemRejected => 'Ændring afvist';

  @override
  String changeSetPendingCount(int count) {
    return '$count venter';
  }

  @override
  String get changeSetSwipeConfirm => 'Bekræft';

  @override
  String get changeSetSwipeReject => 'Afvis';

  @override
  String get chatInputCancelRealtime => 'Annuller (Esc)';

  @override
  String get chatInputCancelRecording => 'Annuller optagelse (Esc)';

  @override
  String get chatInputConfigureModel => 'Konfigurér model';

  @override
  String get chatInputFinishRecording => 'Færdig — læs det, før du sender';

  @override
  String get chatInputHintDefault =>
      'Spørg ind til dine opgaver og produktivitet...';

  @override
  String get chatInputHintSelectModel =>
      'Vælg en model til at begynde at chatte';

  @override
  String get chatInputKeyboardHint =>
      'Enter sender · Shift+Enter giver ny linje';

  @override
  String get chatInputListening => 'Lytter...';

  @override
  String get chatInputMentionsLabel => 'Forslag';

  @override
  String get chatInputNoAudioRecorded =>
      'Der blev ikke optaget noget lyd. Prøv igen.';

  @override
  String get chatInputPleaseWait => 'Vent venligst...';

  @override
  String get chatInputProcessing => 'Behandler...';

  @override
  String get chatInputRecordingFailed => 'Optagelse mislykkedes. Prøv igen.';

  @override
  String get chatInputRecordingNoAudioModel =>
      'Der er endnu ikke opsat en transskriptionsmodel. Tilføj en model med lydunderstøttelse i AI-indstillingerne.';

  @override
  String get chatInputRecordingNoAudioModelKept =>
      'Der er endnu ikke opsat en transskriptionsmodel. Din optagelse er gemt i logbogen. Tilføj en model med lydunderstøttelse i AI-indstillingerne.';

  @override
  String get chatInputRecordingNoMicPermission =>
      'Lotti kan ikke bruge mikrofonen. Giv Lotti adgang til mikrofonen i dine systemindstillinger.';

  @override
  String get chatInputRecordVoice => 'Optag talebesked';

  @override
  String get chatInputSendTooltip => 'Send besked';

  @override
  String get chatInputStopRealtime => 'Stop live-transskriptionen';

  @override
  String get chatInputStopTooltip => 'Stop';

  @override
  String get chatInputStopTranscribe => 'Stop og transskribér';

  @override
  String get chatInputTranscriptionFailed =>
      'Transskriptionen af optagelsen mislykkedes. Prøv igen.';

  @override
  String get chatInputTranscriptionFailedKept =>
      'Transskriptionen mislykkedes. Din optagelse er gemt i logbogen, så intet er gået tabt.';

  @override
  String get checkInAddNoteHint => 'Tilføj en note…';

  @override
  String get checkInAvoidLabel => 'Bedst at undgå';

  @override
  String checkInComposerSubtitle(String name, String day) {
    return 'med $name · sidst $day';
  }

  @override
  String checkInComposerSubtitleNoContact(String name) {
    return 'med $name · intet check-in endnu';
  }

  @override
  String checkInComposerWithName(String name) {
    return 'med $name';
  }

  @override
  String checkInContextSummary(String type, String time, String duration) {
    return '$type · $time · $duration';
  }

  @override
  String get checkInDeleteConfirmMessage =>
      'Slet dette check-in? Det kan ikke fortrydes.';

  @override
  String get checkInDictateButton => 'Diktér';

  @override
  String get checkInDiscardDraftAudioKeptMessage =>
      'Kassér dette check-in? Optagelsen bliver i journalen.';

  @override
  String get checkInDiscardDraftMessage =>
      'Kassér dette check-in? Intet er gemt.';

  @override
  String get checkInDiscardDraftRecordingMessage =>
      'Kassér dette check-in og optagelsen? Optagelsen bliver slettet.';

  @override
  String get checkInDiscardRecording => 'Kassér';

  @override
  String get checkInDiscardRecordingBody =>
      'Lyden slettes. Dit check-in forbliver åbent.';

  @override
  String get checkInDurationChip => 'Varighed';

  @override
  String checkInDurationChipSemantics(String duration) {
    return 'Varighed: $duration. Skift';
  }

  @override
  String get checkInDurationQuickPickHint =>
      'Tryk på en længde for at gemme den, eller drej hjulet.';

  @override
  String checkInDurationSemanticsLabel(String label) {
    return 'Sæt varigheden til $label';
  }

  @override
  String get checkInEditTitle => 'Redigér check-in';

  @override
  String get checkInErrorCreateFailed =>
      'Check-in kunne ikke gemmes. Prøv igen.';

  @override
  String get checkInErrorDeleteFailed =>
      'Check-in kunne ikke slettes. Prøv igen.';

  @override
  String get checkInInteractionCall => 'Opkald';

  @override
  String get checkInInteractionInPerson => 'Personligt';

  @override
  String get checkInInteractionLabel => 'Hvordan talte I sammen?';

  @override
  String get checkInInteractionMessage => 'Besked';

  @override
  String get checkInInteractionOther => 'Andet';

  @override
  String get checkInInteractionVideoCall => 'Videoopkald';

  @override
  String get checkInMicrophoneDeniedBody =>
      'Slå den til for Lotti i systemindstillingerne, og tryk så på Dikter. Intet blev optaget.';

  @override
  String get checkInMicrophoneDeniedCalloutTitle => 'Tillad mikrofonadgang';

  @override
  String get checkInMoreCaptionFeeling => 'Stemning';

  @override
  String get checkInNarrativeHint => 'Hvad talte I om? Én linje er nok.';

  @override
  String get checkInNoDuration => 'Ingen varighed';

  @override
  String get checkInOpenSettingsButton => 'Åbn indstillinger';

  @override
  String get checkInPayAttentionLabel => 'Næste gang: vær opmærksom på';

  @override
  String get checkInPreparingLabel => 'Forbereder lyd…';

  @override
  String get checkInRecorderBusyBody =>
      'Stop den først fra optagelsesindikatoren, og prøv igen. Intet nyt blev optaget.';

  @override
  String get checkInRecorderBusyTitle => 'Der kører allerede en optagelse';

  @override
  String get checkInRecordingFailedBody =>
      'Mikrofonen kunne ikke startes. Prøv igen, eller skriv check-in’et. Intet blev optaget.';

  @override
  String get checkInRecordingFailedTitle => 'Optagelsen startede ikke';

  @override
  String get checkInRecordingNotSavedBody =>
      'Optagelsen kunne ikke gemmes. Prøv igen, eller skriv check-in’et.';

  @override
  String get checkInRecordingNotSavedTitle => 'Optagelsen kunne ikke gemmes';

  @override
  String get checkInRemoveTake => 'Fjern optagelsen';

  @override
  String get checkInRowDetails => 'Emner og næste gang';

  @override
  String get checkInSaveBlockedEmpty => 'Tilføj et par ord for at gemme';

  @override
  String get checkInSaveButton => 'Gem check-in';

  @override
  String get checkInSaveShortButton => 'Gem';

  @override
  String checkInSaveShortcutHint(String shortcut) {
    return '$shortcut for at gemme';
  }

  @override
  String get checkInSentimentDelightful => 'Skønt';

  @override
  String get checkInSentimentDifficult => 'Svært';

  @override
  String get checkInSentimentGood => 'Godt';

  @override
  String get checkInSentimentLabel => 'Hvordan føltes det?';

  @override
  String get checkInSentimentNeutral => 'Neutralt';

  @override
  String get checkInSentimentOptional =>
      'Valgfrit. Udfyldes aldrig af agenten.';

  @override
  String get checkInSentimentStrained => 'Anstrengt';

  @override
  String get checkInSourceCall =>
      'Fra det opkald, du startede fra denne side. Alt kan redigeres.';

  @override
  String get checkInSourceDictation =>
      'Fra det, du sagde i din optagelse. Alt kan redigeres.';

  @override
  String get checkInSourceMessage =>
      'Fra den besked, du sendte fra denne side. Alt kan redigeres.';

  @override
  String checkInSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutter',
      one: '1 minut',
    );
    return '$_temp0';
  }

  @override
  String checkInSpokenSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sekunder',
      one: '1 sekund',
    );
    return '$_temp0';
  }

  @override
  String get checkInStartedLabel => 'Startet';

  @override
  String get checkInStatusPaused => 'På pause';

  @override
  String get checkInStatusRecording => 'Optager';

  @override
  String get checkInTakeRemoved => 'Optagelse fjernet';

  @override
  String get checkInTakeWordsFollow => 'Du kan gemme nu – ordene følger efter.';

  @override
  String checkInTimeChipSemantics(String time) {
    return 'Start: $time. Skift';
  }

  @override
  String get checkInTopicsHint => 'Kommasepareret, f.eks. arbejde, rejser';

  @override
  String get checkInTopicsLabel => 'Emner';

  @override
  String get checkInTranscriptionUnavailableTitle =>
      'Ingen transskriptionsmodel sat op';

  @override
  String get checkInTranscriptMissingBody =>
      'Din optagelse er gemt i journalen, også hvis du kasserer dette check-in. Prøv igen om lidt.';

  @override
  String get checkInTranscriptUnavailable =>
      'Vælg en standardprofil til inferens med en transskriptionsmodel i AI-indstillinger, eller skriv din kontaktregistrering.';

  @override
  String checkInTypeChipSemantics(String type) {
    return 'Type: $type. Skift';
  }

  @override
  String get checkInTypeInstead => 'Skriv i stedet';

  @override
  String checkInWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ord',
      one: '1 ord',
    );
    return '$_temp0';
  }

  @override
  String get checklistAddAnother => 'Tilføj endnu en tjekliste';

  @override
  String get checklistAddItem => 'Tilføj punkt';

  @override
  String checklistAiConfidenceLabel(String level) {
    return 'Sikkerhed: $level';
  }

  @override
  String get checklistAiMarkComplete => 'Mark Komplet';

  @override
  String get checklistAiSuggestionBody =>
      'Dette punkt ser ud til at være færdigt:';

  @override
  String get checklistAiSuggestionTitle => 'AI-forslag';

  @override
  String checklistAllDoneCount(int count) {
    return 'Alle $count færdige';
  }

  @override
  String checklistArchivedCount(int count) {
    return '$count arkiveret';
  }

  @override
  String get checklistCollapseTooltip => 'Sammenbrud';

  @override
  String checklistCompletedShort(int completed, int total) {
    return '$completed/$total færdig';
  }

  @override
  String get checklistCopied => 'Tjekliste kopieret';

  @override
  String get checklistCopyAsText => 'Kopiér som tekst';

  @override
  String get checklistDelete => 'Slette tjekliste?';

  @override
  String get checklistDeleteAction => 'Slet tjekliste';

  @override
  String checklistDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count færdige',
      one: '1 færdig',
    );
    return '$_temp0';
  }

  @override
  String get checklistExpandTooltip => 'Udvid';

  @override
  String get checklistExportFailed => 'Eksporten mislykkedes';

  @override
  String checklistItemApprovedInChat(String date) {
    return 'Godkendt af dig i chatten · $date';
  }

  @override
  String get checklistItemArchived => 'Arkiveret genstand';

  @override
  String get checklistItemArchiveUndo => 'Fortryd';

  @override
  String get checklistItemDeleteCancel => 'Annuller';

  @override
  String get checklistItemDeleteConfirm => 'Bekræft';

  @override
  String get checklistItemDeleted => 'Genstanden slettet';

  @override
  String get checklistItemDeleteWarning => 'Denne handling kan ikke gøres om.';

  @override
  String get checklistItemHint => 'Hvad skal gøres?';

  @override
  String get checklistItemsReorder => 'Skift rækkefølge på punkter';

  @override
  String get checklistItemSwipeArchive => 'Arkivér';

  @override
  String get checklistItemSwipeDelete => 'Slet';

  @override
  String get checklistItemSwipeRestore => 'Gendan';

  @override
  String get checklistNothingToExport => 'Ingen varer at eksportere';

  @override
  String get checklistRename => 'Omdøb';

  @override
  String get checklistRenameTitle => 'Hvad hedder den?';

  @override
  String get checklistShare => 'Del';

  @override
  String checklistShowAllOpen(int count) {
    return 'Vis alle $count åbne punkter';
  }

  @override
  String get checklistsReorder => 'Skift rækkefølge på tjeklister';

  @override
  String citationSource(String number) {
    return 'Kilde $number';
  }

  @override
  String get clearButton => 'Ryd';

  @override
  String get colorCustomLabel => 'Tilpasset';

  @override
  String get colorLabel => 'Farve';

  @override
  String get commandPaletteGoTo => 'Gå til';

  @override
  String get commandPaletteNoResults =>
      'Ingen tilgængelige kommandoer matcher din søgning';

  @override
  String get commandPaletteNothingFound => 'Intet matcher din søgning';

  @override
  String get commandPaletteSearchEverythingHint =>
      'Søg i kommandoer, opgaver, noter, projekter, begivenheder og personer';

  @override
  String get commandPaletteSearchHint => 'Søgekommandoer...';

  @override
  String get commandPaletteSimilarTitles => 'Lignende titler';

  @override
  String get commandPaletteTitle => 'Kommando-palette';

  @override
  String get commonError => 'Fejl';

  @override
  String get commonLoading => 'Indlæser...';

  @override
  String get commonUnknown => 'Ukendt';

  @override
  String get companionCardCollapse => 'Fold sammen';

  @override
  String get companionCardCustomize => 'Tilpas';

  @override
  String get companionCardDemo => 'Demostørrelse';

  @override
  String get companionCardDockedLabel =>
      'Følgesvend. Skift størrelse, eller skjul den, under indstillingerne.';

  @override
  String get companionCardExpand => 'Udvid';

  @override
  String get companionCardHide => 'Skjul';

  @override
  String get companionCardLabel =>
      'Følgesvend. Træk for at flytte; skift størrelse under indstillingerne.';

  @override
  String get companionCardLarge => 'Stor';

  @override
  String get companionCardOptions => 'Indstillinger for følgesvend';

  @override
  String get companionCardReset => 'Nulstil placering og størrelse';

  @override
  String get companionCardResize => 'Ændr størrelse';

  @override
  String get companionCardSmall => 'Lille';

  @override
  String get companionCardUsualSize => 'Normal størrelse';

  @override
  String get companionSettingsAdvancedLabel => 'Avanceret';

  @override
  String get companionSettingsCharacterAunt => 'Tante';

  @override
  String get companionSettingsCharacterDescription =>
      'Hvem der holder dig med selskab. Hver har sit eget tøj; hud, hårfarve og frækhed bliver, som du har valgt dem.';

  @override
  String get companionSettingsCharacterGrandpa => 'Bedstefar';

  @override
  String get companionSettingsCharacterLabel => 'Karakter';

  @override
  String get companionSettingsCharacterLotti => 'Lotti';

  @override
  String get companionSettingsCharacterUncle => 'Onkel';

  @override
  String get companionSettingsEyeColourAmber => 'Rav';

  @override
  String get companionSettingsEyeColourBlue => 'Blå';

  @override
  String get companionSettingsEyeColourBrown => 'Brun';

  @override
  String get companionSettingsEyeColourDarkBrown => 'Mørkebrun';

  @override
  String get companionSettingsEyeColourGreen => 'Grøn';

  @override
  String get companionSettingsEyeColourGrey => 'Grå';

  @override
  String get companionSettingsEyeColourHazel => 'Nøddebrun';

  @override
  String get companionSettingsEyeColourLabel => 'Øjenfarve';

  @override
  String get companionSettingsFaceGroup => 'Hud og øjne';

  @override
  String get companionSettingsHairColourAuburn => 'Kobberrød';

  @override
  String get companionSettingsHairColourBlack => 'Sort';

  @override
  String get companionSettingsHairColourBlue => 'Blå';

  @override
  String get companionSettingsHairColourBrown => 'Brun';

  @override
  String get companionSettingsHairColourGrey => 'Grå';

  @override
  String get companionSettingsHairColourLabel => 'Hårfarve';

  @override
  String get companionSettingsHairColourLavender => 'Lavendel';

  @override
  String get companionSettingsHairColourPink => 'Lyserød';

  @override
  String get companionSettingsHairColourSilver => 'Sølv';

  @override
  String get companionSettingsHairColourWhite => 'Hvid';

  @override
  String get companionSettingsHairGroup => 'Hår';

  @override
  String get companionSettingsHairStyleAfro => 'Afro';

  @override
  String get companionSettingsHairStyleBalding => 'Måne';

  @override
  String get companionSettingsHairStyleBob => 'Bob';

  @override
  String get companionSettingsHairStyleBun => 'Knold';

  @override
  String get companionSettingsHairStyleCurls => 'Krøller';

  @override
  String get companionSettingsHairStyleLabel => 'Frisure';

  @override
  String get companionSettingsHairStyleLocs => 'Locs';

  @override
  String get companionSettingsHairStyleLong => 'Langt';

  @override
  String get companionSettingsHairStylePonytail => 'Hestehale';

  @override
  String get companionSettingsHairStyleShort => 'Kort';

  @override
  String get companionSettingsHairStyleWaves => 'Bølger';

  @override
  String get companionSettingsHearMe => 'Hør mig';

  @override
  String get companionSettingsOutfitDescription =>
      'Vælg et sæt, der bliver, eller få et nyt, hver gang du åbner appen.';

  @override
  String get companionSettingsOutfitEveryday => 'Hverdag';

  @override
  String get companionSettingsOutfitFestival => 'Festival';

  @override
  String get companionSettingsOutfitGarden => 'Have';

  @override
  String get companionSettingsOutfitJazz => 'Jazz';

  @override
  String get companionSettingsOutfitLabel => 'Tøj';

  @override
  String get companionSettingsOutfitLavender => 'Lavendel';

  @override
  String get companionSettingsOutfitMarket => 'Markedsdag';

  @override
  String get companionSettingsOutfitNight => 'Aften i byen';

  @override
  String get companionSettingsOutfitRock => 'Rock';

  @override
  String get companionSettingsOutfitSeaside => 'Ved havet';

  @override
  String get companionSettingsOutfitSkate => 'Skatepark';

  @override
  String get companionSettingsOutfitSnow => 'Snedag';

  @override
  String get companionSettingsOutfitStage => 'Scene';

  @override
  String get companionSettingsOutfitStudio => 'Atelier';

  @override
  String get companionSettingsOutfitSurprise => 'Overrask mig';

  @override
  String get companionSettingsOutfitWeekend => 'Weekend';

  @override
  String get companionSettingsOutfitWinter => 'Vinter';

  @override
  String get companionSettingsSassCheeky => 'Drilsk';

  @override
  String get companionSettingsSassDescription =>
      'Hvordan din ledsager reagerer på det, der læses op for dig: en varm opmuntring, en drilsk bemærkning eller fuld frækhed, med himmelvendte øjne og blikket over brillerne.';

  @override
  String get companionSettingsSassLabel => 'Frækhed';

  @override
  String get companionSettingsSassSassy => 'Fræk';

  @override
  String get companionSettingsSassWarm => 'Varm';

  @override
  String companionSettingsSkinTone(int number) {
    return 'Hudfarve $number';
  }

  @override
  String get companionSettingsSkinToneLabel => 'Hudfarve';

  @override
  String get companionSettingsSpeakRepliesTitle =>
      'Svar højt på talte spørgsmål';

  @override
  String get companionSettingsTabLook => 'Udseende';

  @override
  String get companionSettingsTabPersonality => 'Personlighed';

  @override
  String get companionSettingsVoiceDescription =>
      'Spørg om noget med stemmen, så svarer din ledsager højt. Et skrevet spørgsmål får altid et skrevet svar.';

  @override
  String get companionSettingsVoiceLabel => 'Stemme';

  @override
  String get completeHabitFailButton => 'Missede';

  @override
  String get completeHabitSkipButton => 'Spring over';

  @override
  String get completeHabitSuccessButton => 'Succes';

  @override
  String get configFlagDailyOsOnboardingEnabled => 'Daily OS-gennemgang';

  @override
  String get configFlagDailyOsOnboardingEnabledDescription =>
      'Guid førstegangsbrugere af Daily OS gennem en rigtig check-in, der gør tale til en opgave og en dagsplan.';

  @override
  String get configFlagEnableAiStreaming =>
      'Aktiver AI-streaming til opgavehandlinger';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Stream AI-svar for opgaverelaterede handlinger. Slå fra for at buffere svarene og hold brugerfladen mere jævn.';

  @override
  String get configFlagEnableAiSummaryTts => 'Oplæsning';

  @override
  String get configFlagEnableAiSummaryTtsDescription =>
      'Viser højttalerknapperne på resuméer, chatsvar og din coachs kort og lader din coach tale. Slået fra har appen ingen stemme.';

  @override
  String get configFlagEnableCompanion => 'Følgesvend';

  @override
  String get configFlagEnableCompanionDescription =>
      'Vis en figur ved siden af AI-opsummeringen, som læser den højt med munden i takt med stemmen. Kræver »Oplæsning«.';

  @override
  String get configFlagEnableDailyOs => 'Aktivér DailyOS';

  @override
  String get configFlagEnableDailyOsDescription =>
      'Vis DailyOS i hovednavigationen.';

  @override
  String get configFlagEnableDashboardsPage => 'Aktivér dashboards-siden';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Vis dashboards-siden i hovednavigationen. Se dine data og indsigter i tilpassede dashboards.';

  @override
  String get configFlagEnableEvents => 'Aktiver begivenheder';

  @override
  String get configFlagEnableEventsDescription =>
      'Vis Events-funktionen for at oprette, spore og administrere begivenheder i din journal.';

  @override
  String get configFlagEnableForkHealing => 'Agent gaffel-helbredelse';

  @override
  String get configFlagEnableForkHealingDescription =>
      'Hel adskilte agenthistorikker fra brug på flere enheder ved at flette dem ved næste vækning.';

  @override
  String get configFlagEnableFrontAgent => 'Ledsager-chat';

  @override
  String get configFlagEnableFrontAgentDescription =>
      'Ét sted at spørge om alt: ledsageren finder den opgave-, mål-, projekt- eller person-agent, der ved det, og kommer tilbage med svaret. Eksperimentel.';

  @override
  String get configFlagEnableHabitsPage => 'Aktivér Vaner-siden';

  @override
  String get configFlagEnableHabitsPageDescription =>
      'Vis siden Vaner i hovednavigationen. Følg og styr dine daglige vaner her.';

  @override
  String get configFlagEnableHomeWidgets => 'Widgets på hjemmeskærmen';

  @override
  String get configFlagEnableHomeWidgetsDescription =>
      'Vis optageknapper, forfaldne opgaver og dagens vaner i widgets på hjemmeskærmen på iPhone og iPad.';

  @override
  String get configFlagEnableLogging => 'Aktiver logning';

  @override
  String get configFlagEnableLoggingDescription =>
      'Aktivér detaljeret logning til fejlfindingsformål. Dette kan påvirke ydeevnen.';

  @override
  String get configFlagEnableMatrix => 'Aktivér Matrix-synkronisering';

  @override
  String get configFlagEnableMatrixDescription =>
      'Aktivér Matrix-integrationen for at synkronisere dine poster på tværs af enheder og med andre Matrix-brugere.';

  @override
  String get configFlagEnableNotificationsDescription =>
      'Modtag notifikationer om påmindelser, opdateringer og vigtige begivenheder.';

  @override
  String get configFlagEnableProjects => 'Muliggør projekter';

  @override
  String get configFlagEnableProjectsDescription =>
      'Vis projektstyringsfunktioner til at organisere opgaver i projekter.';

  @override
  String get configFlagEnableQueryChat => 'Opgavechat';

  @override
  String get configFlagEnableQueryChatDescription =>
      'Viser chats for opgaver, projekter og kategorier.';

  @override
  String get configFlagEnableRelationships => 'Aktivér Personer-siden';

  @override
  String get configFlagEnableRelationshipsDescription =>
      'Vis Personer-fanen til at pleje dine personlige relationer.';

  @override
  String get configFlagEnableSessionRatings => 'Aktiver sessionsvurderinger';

  @override
  String get configFlagEnableSessionRatingsDescription =>
      'Spørg om en hurtig sessionsvurdering, når du stopper en timer.';

  @override
  String get configFlagEnableTaskDocuments => 'Opgavedokumenter';

  @override
  String get configFlagEnableTaskDocumentsDescription =>
      'Opgaver kan indeholde Markdown-dokumenter; opgavens agent og chat skriver og reviderer dem, når du beder om det. Eksperimentelt.';

  @override
  String get configFlagEnableTimeTunnel => 'Tidstunnel';

  @override
  String get configFlagEnableTimeTunnelDescription =>
      'Driv tilbage gennem dit seneste år: projekter, rejser og mennesker flyder forbi som lysstrømme. Har sin egen plads i navigationen.';

  @override
  String get configFlagEnableTooltip => 'Aktivér tooltips';

  @override
  String get configFlagEnableTooltipDescription =>
      'Vis nyttige værktøjstips gennem hele appen, der guider dig gennem funktionerne.';

  @override
  String get configFlagEnableUnifiedGoals => 'Aktivér den samlede målside';

  @override
  String get configFlagEnableUnifiedGoalsDescription =>
      'Vis den samlede målside i hovednavigationen. Mål og deres vaner vises der sammen på én side.';

  @override
  String get configFlagEnableVoiceNoteInbox => 'Stemmenoter i klokken';

  @override
  String get configFlagEnableVoiceNoteInboxDescription =>
      'Vis stemmenoter uden opgave under dine notifikationer, så du kan gøre dem til en opgave eller afvise dem.';

  @override
  String get configFlagEnableWhatsNew => 'Vis hvad der er nyt';

  @override
  String get configFlagEnableWhatsNewDescription =>
      'Fremhæv nye funktioner og ændringer i indstillingstræet.';

  @override
  String get configFlagEnableYearInSpaceDescription =>
      'Flyv gennem dit seneste år i 3D sammen med din følgesvend: en ring for hver måned, dine minder på glas. Åbnes fra indstillingerne.';

  @override
  String get configFlagHomeWidgetTitles => 'Opgavetitler i widgets';

  @override
  String get configFlagHomeWidgetTitlesDescription =>
      'Vis titlerne på dine forfaldne opgaver i widgets på hjemmeskærmen, hvor alle, der ser din telefon, kan læse dem.';

  @override
  String get configFlagPrivate => 'Vise private indsendelser?';

  @override
  String get configFlagPrivateDescription =>
      'Aktivér dette for at gøre dine poster private som standard. Private indgange er kun synlige for dig.';

  @override
  String get configFlagRecordLocation => 'Registreringssted';

  @override
  String get configFlagRecordLocationDescription =>
      'Registrer automatisk din placering med nye indførsler. Dette hjælper med lokationsbaseret organisering og søgning.';

  @override
  String get configFlagResendAttachments => 'Sendte vedhæftede filer igen';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Aktivér dette for automatisk at sende mislykkede vedhæftede uploads igen, når forbindelsen genoprettes.';

  @override
  String get conflictAddToText => 'Føj til din tekst';

  @override
  String get conflictApplyFailedTitle => 'Kunne ikke anvende opløsning';

  @override
  String conflictBannerAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dage siden',
      one: '1 dag siden',
    );
    return '$_temp0';
  }

  @override
  String conflictBannerAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h ago',
      one: '1 time siden',
    );
    return '$_temp0';
  }

  @override
  String get conflictBannerAgoJustNow => 'Lige nu';

  @override
  String conflictBannerAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min siden',
      one: '1 min siden',
    );
    return '$_temp0';
  }

  @override
  String conflictChangedWhileDeciding(String changes) {
    return 'Ændret, mens du besluttede dig: $changes. Tjek det en gang til.';
  }

  @override
  String get conflictCombineStartFrom => 'Start fra';

  @override
  String conflictDeletedName(String name) {
    return 'Slettet: $name';
  }

  @override
  String get conflictDeleteEverywhere => 'Slet på alle enheder';

  @override
  String get conflictDetailEntryNotFoundTitle => 'Indlæg ikke fundet';

  @override
  String get conflictDetailLoadErrorTitle => 'Kunne ikke indlæse konflikt';

  @override
  String get conflictDetailNotFoundTitle => 'Konflikt ikke fundet';

  @override
  String conflictDetailsFollow(String differences) {
    return '$differences. De følger den version, du starter fra.';
  }

  @override
  String conflictDetailsSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andre detaljer er ens på begge.',
      one: '1 anden detalje er ens på begge.',
    );
    return '$_temp0';
  }

  @override
  String conflictDetailsSameAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andre detaljer er ens på alle.',
      one: '1 anden detalje er ens på alle.',
    );
    return '$_temp0';
  }

  @override
  String get conflictDeviceOther => 'En anden enhed';

  @override
  String get conflictDeviceThisComputer => 'Denne computer';

  @override
  String get conflictDeviceThisMac => 'Denne Mac';

  @override
  String get conflictDeviceThisPhone => 'Denne telefon';

  @override
  String conflictDifferencesUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count forskelle mere at se',
      one: '1 forskel mere at se',
    );
    return '$_temp0';
  }

  @override
  String get conflictEditedByYou => 'Redigeret af dig';

  @override
  String get conflictEditText => 'Rediger tekst';

  @override
  String get conflictEntryChangedTitle =>
      'Indlægget er ændret i mellemtiden — tjek forskellen igen';

  @override
  String get conflictFieldArchived => 'Arkiveret';

  @override
  String get conflictFieldBody => 'Karrosseri';

  @override
  String get conflictFieldCadence => 'Hvor ofte kontakt';

  @override
  String get conflictFieldCategory => 'Kategori';

  @override
  String get conflictFieldChecked => 'Udført';

  @override
  String get conflictFieldCover => 'Forsidebillede';

  @override
  String get conflictFieldDayPlan => 'Plan for dagen';

  @override
  String get conflictFieldDescription => 'Beskrivelse';

  @override
  String get conflictFieldDueDate => 'Forfaldsdato';

  @override
  String get conflictFieldDuration => 'Varighed';

  @override
  String get conflictFieldEnd => 'Slut';

  @override
  String get conflictFieldEstimate => 'Estimat';

  @override
  String get conflictFieldFlag => 'Flag';

  @override
  String get conflictFieldImportant => 'Vigtig';

  @override
  String get conflictFieldIntensity => 'Hvor stærkt følt';

  @override
  String get conflictFieldInteraction => 'Kontaktform';

  @override
  String get conflictFieldMemory => 'Minde';

  @override
  String get conflictFieldNovelty => 'Hvor nyt';

  @override
  String get conflictFieldOther => 'Andre detaljer';

  @override
  String get conflictFieldOutcome => 'Resultat';

  @override
  String get conflictFieldPlace => 'Sted';

  @override
  String get conflictFieldPriority => 'Prioritet';

  @override
  String get conflictFieldPrivate => 'Privat';

  @override
  String get conflictFieldRatingAnswers => 'Svar';

  @override
  String get conflictFieldStarred => 'Favorit';

  @override
  String get conflictFieldStars => 'Stjerner';

  @override
  String get conflictFieldStart => 'Start';

  @override
  String get conflictFieldStatus => 'Status';

  @override
  String get conflictFieldTitle => 'Titel';

  @override
  String get conflictFieldTranscripts => 'Transskriptioner';

  @override
  String get conflictFieldValue => 'Værdi';

  @override
  String get conflictFlagFollowUp => 'Opfølgning nødvendig';

  @override
  String get conflictFlagImport => 'Importeret';

  @override
  String get conflictFlagNone => 'Ingen';

  @override
  String get conflictFormattingDiffers => 'Formateringen er forskellig';

  @override
  String get conflictGoalFollowsCoach =>
      'Målets coach afgør, hvilken af dem der bliver. Åbn målet for at ændre det.';

  @override
  String get conflictKeepEntry => 'Behold post';

  @override
  String get conflictKeepTask => 'Behold opgave';

  @override
  String get conflictLabelUnavailable => 'Utilgængelig etiket';

  @override
  String get conflictLeadBothDeleted =>
      'Slettet på alle enheder, der ændrede posten, så der er intet at beslutte.';

  @override
  String conflictLeadDeletion(String edited, String deleted) {
    return 'Redigeret: $edited. Slettet: $deleted. Det her ville du beholde.';
  }

  @override
  String conflictLeadParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Redigeret på $count enheder. Du starter med den nyeste version og bytter dele fra de andre ind.',
      two: 'Redigeret på to enheder. Du starter med den nyeste version og bytter dele fra den anden ind.',
    );
    return '$_temp0';
  }

  @override
  String get conflictLeadResolved =>
      'Allerede løst. Sådan har denne enhed posten nu, kun til læsning.';

  @override
  String get conflictLeadResolvedDeleted =>
      'Allerede løst. Posten blev slettet.';

  @override
  String get conflictLeadSame =>
      'Versionerne siger det samme, så der er intet at beslutte.';

  @override
  String get conflictLeadTypes =>
      'Versionerne er forskellige slags poster. Vælg den, du vil beholde.';

  @override
  String conflictListConflictFrom(String time) {
    return 'Konflikt fra $time';
  }

  @override
  String conflictListFieldsDiffer(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$fields er forskellige',
      one: '$fields er forskellig',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsDifferToo(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$fields er også forskellige',
      one: '$fields er også forskellig',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsJoin(String fields, String last) {
    return '$fields og $last';
  }

  @override
  String get conflictListKept =>
      'Alle versioner bliver gemt, indtil du beslutter dig.';

  @override
  String get conflictListPrivateEntry => 'Privat post';

  @override
  String get conflictListsJoined =>
      'Listerne er forskellige. Det, der står i hver af dem, bliver bevaret.';

  @override
  String get conflictListTextMissing => 'Uden denne tekst';

  @override
  String get conflictListVersionsAgree => 'Alle versioner siger det samme';

  @override
  String get conflictNext => 'Næste konflikt';

  @override
  String get conflictNothingRemoved => 'Intet fjernes, før du vælger.';

  @override
  String conflictNotificationBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count indgange blev redigeret på to enheder',
      one: '1 indgang blev redigeret på to enheder',
    );
    return '$_temp0';
  }

  @override
  String get conflictNotificationTitle => 'Sync kræver din gennemgang';

  @override
  String get conflictPageTitle => 'Synkroniseringskonflikt';

  @override
  String get conflictPartAllTexts => 'alle tekster';

  @override
  String get conflictPartBothTexts => 'begge tekster';

  @override
  String get conflictPartEditedByYou => '1 redigeret af dig';

  @override
  String conflictPartsAllFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count dele fra',
      two: 'Begge dele fra',
      one: 'Fra',
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'denne telefon',
        'thisDevice': 'denne enhed',
        'thisMac': 'denne Mac',
        'thisComputer': 'denne computer',
        'unknown': 'en anden enhed',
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
        'thisPhone': 'denne telefon',
        'thisDevice': 'denne enhed',
        'thisMac': 'denne Mac',
        'thisComputer': 'denne computer',
        'unknown': 'en anden enhed',
        'other': '$name',
      },
    );
    return '$count fra $_temp0';
  }

  @override
  String get conflictPassage => 'dette afsnit';

  @override
  String get conflictPassageAdd => 'Tilføj';

  @override
  String conflictPassageHereOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'denne telefon',
        'thisDevice': 'denne enhed',
        'thisMac': 'denne Mac',
        'thisComputer': 'denne computer',
        'unknown': 'en anden enhed',
        'other': '$name',
      },
    );
    return 'På dette sted på $_temp0';
  }

  @override
  String get conflictPassageLeaveOut => 'Udelad';

  @override
  String conflictPassageOnlyOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'denne telefon',
        'thisDevice': 'denne enhed',
        'thisMac': 'denne Mac',
        'thisComputer': 'denne computer',
        'unknown': 'en anden enhed',
        'other': '$name',
      },
    );
    return 'Kun på $_temp0';
  }

  @override
  String conflictPosition(int position, int total) {
    return '$position af $total';
  }

  @override
  String conflictSavedName(String name) {
    return 'Gemt: $name';
  }

  @override
  String get conflictSaveEntry => 'Gem post';

  @override
  String get conflictSaveTask => 'Gem opgave';

  @override
  String get conflictsDoneDescription =>
      'Det, du beholdt, kommer til dine andre enheder ved næste synkronisering.';

  @override
  String get conflictsDoneTitle => 'Ingen konflikter tilbage';

  @override
  String get conflictsEmptyDescription =>
      'Alt er synkroniseret lige nu. Løste genstande forbliver tilgængelige i det andet filter.';

  @override
  String get conflictsEmptyTitle => 'Ingen konflikter opdaget';

  @override
  String get conflictSettle => 'Afslut konflikt';

  @override
  String get conflictShowNextDifference => 'Vis næste forskel';

  @override
  String get conflictsResolved => 'Løst';

  @override
  String get conflictsUnresolved => 'Uløst';

  @override
  String conflictSwapSemantics(String field, String value, String device) {
    return 'Brug $field: $value, $device';
  }

  @override
  String get conflictUseAllTexts => 'Brug alle tekster';

  @override
  String get conflictUseBothTexts => 'Brug begge tekster';

  @override
  String get conflictUseOneText => 'Brug kun én tekst';

  @override
  String get conflictValueAbsent => 'Ikke sat';

  @override
  String get conflictValueNo => 'Nej';

  @override
  String get conflictValueNoCategory => 'Ingen kategori';

  @override
  String get conflictValueNoFlag => 'Intet flag';

  @override
  String get conflictValueNoLabels => 'Ingen etiketter';

  @override
  String get conflictValueNotArchived => 'Ikke arkiveret';

  @override
  String get conflictValueNotChecked => 'Ikke udført';

  @override
  String get conflictValueNotImportant => 'Ikke markeret som vigtig';

  @override
  String get conflictValueNotPrivate => 'Ikke privat';

  @override
  String get conflictValueNotStarred => 'Ikke favorit';

  @override
  String conflictValueStars(String stars) {
    return '$stars af 5 stjerner';
  }

  @override
  String get conflictValueYes => 'Ja';

  @override
  String conflictVersionArrived(String devices) {
    return 'Mens du besluttede dig, kom der endnu en version, fra: $devices. Tjek forskellene en gang til.';
  }

  @override
  String get conflictVersionDeleted => 'Slettet';

  @override
  String get conflictVersionEdited => 'Redigeret';

  @override
  String get contactChannelLabelLabel => 'Etiket (valgfri)';

  @override
  String get contactChannelTypeEmail => 'E-mail';

  @override
  String get contactChannelTypeMessaging => 'Beskeder';

  @override
  String get contactChannelTypeMobile => 'Mobil';

  @override
  String get contactChannelTypePhone => 'Telefon';

  @override
  String get contactChannelValueLabel => 'Nummer eller adresse';

  @override
  String get contactUsDiscordLabel => 'Discord';

  @override
  String get contactUsEmailSubject => 'Feedback om Lotti';

  @override
  String get contactUsGithubLabel => 'GitHub';

  @override
  String get contactUsLabel => 'Kontakt os';

  @override
  String get copyAsMarkdown => 'Kopier som Markdown';

  @override
  String get copyAsText => 'Kopier som tekst';

  @override
  String get correctionExampleCancel => 'Annuller';

  @override
  String correctionExamplePending(int seconds) {
    return 'Gemte korrektion i ${seconds}s...';
  }

  @override
  String get correctionExamplesEmpty =>
      'Ingen korrektioner er fanget endnu. Rediger et tjeklistepunkt for at tilføje dit første eksempel.';

  @override
  String get correctionExamplesSectionDescription =>
      'Når du manuelt retter tjekliste-elementer, gemmes disse her og bruges til at forbedre AI-forslag.';

  @override
  String get correctionExamplesSectionTitle =>
      'Eksempler på tjeklistekorrektion';

  @override
  String correctionExamplesWarning(int count, int max) {
    return 'Du har $count rettelser. Kun den nyeste $max vil blive brugt i AI-prompts. Overvej at slette gamle eller overflødige eksempler.';
  }

  @override
  String get coverArtChipActive => 'Omslag';

  @override
  String get coverArtChipSet => 'Vælg omslag';

  @override
  String get coverArtGenerationComplete => 'Coverkunst klar!';

  @override
  String get coverArtGenerationDismissHint =>
      'Du kan lukke dette — generationen fortsætter i baggrunden';

  @override
  String get coverArtPasteFailed => 'Kunne ikke indsætte omslaget';

  @override
  String get coverArtPasteFromClipboard => 'Indsæt som omslag';

  @override
  String get coverArtPasteFromClipboardHint =>
      'Gør billedet fra din udklipsholder til opgavens omslag.';

  @override
  String get createButton => 'Opret';

  @override
  String get createCategoryTitle => 'Opret kategori';

  @override
  String get createEntryLabel => 'Opret ny post';

  @override
  String get createEntryTitle => 'Tilføj';

  @override
  String get createEntryTriggerHintFull =>
      'Tilføj en note, en tjekliste, en talenote, et billede og mere';

  @override
  String get customColor => 'Specialfarve';

  @override
  String get dailyOsBriefingEmpty =>
      'Intet er forfaldent, planlagt eller registreret for denne dag endnu.';

  @override
  String dailyOsBriefingFailed(String reason) {
    return 'Briefingen kunne ikke skrives: $reason';
  }

  @override
  String get dailyOsBriefingIntro =>
      'Hvor dagen står, og hvad der mangler, skrevet når du beder om det.';

  @override
  String get dailyOsBriefingNoModel =>
      'Opsæt en model til Daily OS, så den kan skrive briefingen.';

  @override
  String get dailyOsBriefingOpen => 'Briefing';

  @override
  String dailyOsBriefingOutdated(String time) {
    return 'Skrevet: $time. Dagen er gået videre.';
  }

  @override
  String get dailyOsBriefingReadAloud => 'Læs briefingen højt';

  @override
  String get dailyOsBriefingTimeLabel => 'Tid';

  @override
  String get dailyOsBriefingUnreadable =>
      'Modellens svar indeholdt ingen briefing. Prøv igen.';

  @override
  String get dailyOsBriefingWriting => 'Skriver briefingen';

  @override
  String get dailyOsDayPlan => 'Dagsplan';

  @override
  String get dailyOsDayViewPanelHide => 'Skjul dagsvisningen';

  @override
  String get dailyOsDayViewPanelShow => 'Vis dagsvisningen';

  @override
  String get dailyOsEveningPlanBannerStart => 'Planlæg i morgen, 3 minutter';

  @override
  String get dailyOsEveningPlanBannerStartCta => 'Planlæg nu';

  @override
  String get dailyOsEveningPlanGoalStatement =>
      'Hver aften får næste dag en plan: én ting, der skal ske, og et par mere.';

  @override
  String get dailyOsEveningPlanGoalTitle => 'I morgen er planlagt';

  @override
  String get dailyOsEveningPlanSettingsDescription =>
      'En kort chat, der planlægger næste dag: én ting, der skal ske, et par mere og et første skridt.';

  @override
  String get dailyOsEveningPlanSettingsEnable => 'Tilbyd det hver aften';

  @override
  String get dailyOsEveningPlanSettingsEnableDescription =>
      'Tilføjer et mål, der er nået hver dag, du gemmer en plan.';

  @override
  String get dailyOsEveningPlanSettingsFollow =>
      'Tilbyd det, så snart dette mål er nået for i dag';

  @override
  String get dailyOsEveningPlanSettingsReminder => 'Tilbyd det senest kl.';

  @override
  String get dailyOsEveningPlanStartNow => 'Planlæg i morgen';

  @override
  String get dailyOsEveningPlanTitle => 'Aftenplan';

  @override
  String get dailyOsNextActivityActionFailed =>
      'Handlingen blev ikke fuldført. Din optagelse er stadig i sikkerhed – prøv igen.';

  @override
  String get dailyOsNextActivityDaySummary => 'Dagsoversigt';

  @override
  String get dailyOsNextActivityDeleteDialogBody =>
      'Lyden og dens ventende transskription fjernes fra denne dag.';

  @override
  String get dailyOsNextActivityDeleteDialogTitle => 'Slet denne optagelse?';

  @override
  String get dailyOsNextActivityDeleteRecording => 'Slet';

  @override
  String get dailyOsNextActivityEmpty =>
      'Ingen optagelser eller check-ins endnu.';

  @override
  String get dailyOsNextActivityHandled => 'Klaret';

  @override
  String dailyOsNextActivityHandledCount(int count) {
    return '$count klaret';
  }

  @override
  String get dailyOsNextActivityLoadFailed =>
      'Din gemte aktivitet er stadig på denne enhed, men den kunne ikke indlæses lige nu.';

  @override
  String get dailyOsNextActivityMissingAudio =>
      'Denne post er bevaret, men lydfilen er ikke tilgængelig på denne enhed. Gendan filen, og prøv så igen.';

  @override
  String get dailyOsNextActivityNeedsAttention => 'Kræver opmærksomhed';

  @override
  String get dailyOsNextActivityNeedsYou => 'Venter på dig';

  @override
  String get dailyOsNextActivityOpenSetup => 'Åbn opsætning af transskription';

  @override
  String get dailyOsNextActivityPlanAvailable => 'Din dagsplan er klar.';

  @override
  String get dailyOsNextActivityPlanCreated => 'Plan oprettet';

  @override
  String get dailyOsNextActivityReady => 'Klar til brug';

  @override
  String get dailyOsNextActivityRetry => 'Prøv transskription igen';

  @override
  String get dailyOsNextActivityRetryLoad => 'Prøv at indlæse igen';

  @override
  String get dailyOsNextActivitySaved => 'Gemt lokalt';

  @override
  String get dailyOsNextActivitySetupRequired =>
      'Din optagelse er i sikkerhed. Opsæt en model til lydtransskription, og prøv så igen.';

  @override
  String get dailyOsNextActivitySubmitted => 'Føjet til dagen';

  @override
  String get dailyOsNextActivityTranscribing => 'Transskriberer';

  @override
  String get dailyOsNextActivityTranscriptPending =>
      'Din optagelse er gemt. Transskriptionen er stadig på vej.';

  @override
  String get dailyOsNextActivityUseToPlan => 'Brug til at lave planen';

  @override
  String get dailyOsNextActivityUseToRefine => 'Brug til at forfine';

  @override
  String get dailyOsNextActivityVoiceNote => 'Talenote';

  @override
  String dailyOsNextActivityWaitingCount(int count) {
    return '$count venter';
  }

  @override
  String get dailyOsNextActivityWaitingForNetwork => 'Venter på forbindelse';

  @override
  String dailyOsNextAgendaBudgetLeft(String duration) {
    return '$duration tilbage af budgettet';
  }

  @override
  String dailyOsNextAgendaBudgetOver(String duration) {
    return '$duration over budget';
  }

  @override
  String get dailyOsNextAgendaBudgetUsed => 'budgettet er brugt';

  @override
  String dailyOsNextAgendaCapacityOf(String capacity) {
    return 'af $capacity';
  }

  @override
  String dailyOsNextAgendaDoneOf(int done, int total) {
    return '$done af $total færdige';
  }

  @override
  String dailyOsNextAgendaDoneRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punkter færdige',
      one: '1 punkt færdigt',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaDue => 'Forfalder';

  @override
  String get dailyOsNextAgendaDueNotPlanned => 'Forfalder og ikke planlagt';

  @override
  String get dailyOsNextAgendaFocus => 'Fokus';

  @override
  String get dailyOsNextAgendaFocusClear => 'Fjern fokus';

  @override
  String get dailyOsNextAgendaFocusDone => 'Færdig';

  @override
  String get dailyOsNextAgendaFocusPick => 'Vælg dagens fokus';

  @override
  String dailyOsNextAgendaGoalLeft(String amount, int days, String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$amount tilbage i dag',
        'week': '$amount tilbage i denne uge',
        'month': '$amount tilbage i denne måned',
        'other': '$amount tilbage · seneste $days dage',
      },
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextAgendaGoalReached(int days, String period, String reading) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$reading i dag',
        'week': '$reading i denne uge',
        'month': '$reading i denne måned',
        'other': '$reading på $days dage',
      },
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaHideDone => 'Skjul færdige punkter';

  @override
  String dailyOsNextAgendaLeftOf(int left, int total) {
    return '$left af $total tilbage';
  }

  @override
  String get dailyOsNextAgendaNoPlanTitle => 'Ingen plan for denne dag endnu.';

  @override
  String get dailyOsNextAgendaNow => 'Nu';

  @override
  String get dailyOsNextAgendaPlanDone => 'Planen er færdig';

  @override
  String get dailyOsNextAgendaShowAll => 'Alt';

  @override
  String get dailyOsNextAgendaShowDone => 'Vis færdige punkter';

  @override
  String get dailyOsNextAgendaShowLeft => 'Hvad der mangler';

  @override
  String dailyOsNextAgendaSoFar(String duration) {
    return '$duration indtil nu';
  }

  @override
  String dailyOsNextAgendaSpent(String duration) {
    return '$duration brugt';
  }

  @override
  String get dailyOsNextAgendaStateDone => 'Færdig';

  @override
  String get dailyOsNextAgendaStateInProgress => 'Under udvikling';

  @override
  String get dailyOsNextAgendaStateOpen => 'Åben';

  @override
  String get dailyOsNextAgendaStateOverdue => 'Forsinket';

  @override
  String get dailyOsNextAgendaStateUntouched => 'Ingen tid registreret';

  @override
  String dailyOsNextAgendaTimeInAll(String duration) {
    return '$duration i alt';
  }

  @override
  String get dailyOsNextAgendaTimeNoTask => 'Uden opgave';

  @override
  String get dailyOsNextAgendaTimeSpent => 'Brugt tid';

  @override
  String get dailyOsNextAgendaTimeSpentToday => 'Brugt tid i dag';

  @override
  String get dailyOsNextBlockCreateEvent => 'Opret en begivenhed';

  @override
  String get dailyOsNextBlockCreateTask => 'Opret en opgave';

  @override
  String get dailyOsNextBlockEditCategoryLabel => 'Kategori';

  @override
  String get dailyOsNextBlockEditFailed =>
      'Kunne ikke opdatere blokeringen — prøv igen.';

  @override
  String get dailyOsNextBlockEditNameLabel => 'Titel';

  @override
  String get dailyOsNextBlockEditOpenEvent => 'Åbn begivenhed';

  @override
  String get dailyOsNextBlockEditOpenTask => 'Åben opgave';

  @override
  String get dailyOsNextBlockEditSave => 'Gemmeændringer';

  @override
  String get dailyOsNextBlockEditSaved => 'Tidsplan opdateret.';

  @override
  String get dailyOsNextBlockEditTimeLabel => 'Start og slut';

  @override
  String get dailyOsNextBlockEditTitle => 'Rediger blok';

  @override
  String get dailyOsNextBlockEditTooltip => 'Rediger blok';

  @override
  String get dailyOsNextBlockEditWhyLabel => 'Hvorfor dette tidspunkt';

  @override
  String get dailyOsNextBlockEventCreated => 'Begivenhed oprettet.';

  @override
  String get dailyOsNextBlockEventCreatedNotLinked =>
      'Begivenheden er oprettet, men ikke knyttet til denne blok.';

  @override
  String get dailyOsNextBlockEventLinked => 'Knyttet til begivenheden.';

  @override
  String get dailyOsNextBlockEventUnlinked =>
      'Ikke længere knyttet til begivenheden.';

  @override
  String get dailyOsNextBlockLinked => 'Knyttet til opgaven.';

  @override
  String get dailyOsNextBlockLinkEvent => 'Knyt til en begivenhed';

  @override
  String get dailyOsNextBlockLinkTask => 'Knyt til en opgave';

  @override
  String get dailyOsNextBlockMoveTooltip => 'Flytblok';

  @override
  String get dailyOsNextBlockRemove => 'Fjern fra planen';

  @override
  String get dailyOsNextBlockRemoved => 'Fjernet fra planen.';

  @override
  String get dailyOsNextBlockResizeEndTooltip => 'Juster enden';

  @override
  String get dailyOsNextBlockResizeStartTooltip => 'Juster start';

  @override
  String get dailyOsNextBlockTaskCreated => 'Opgave oprettet.';

  @override
  String get dailyOsNextBlockTaskCreatedNotLinked =>
      'Opgaven er oprettet, men ikke knyttet til denne blok.';

  @override
  String get dailyOsNextBlockUnlinked => 'Ikke længere knyttet til opgaven.';

  @override
  String get dailyOsNextBlockUnlinkEvent => 'Fjern begivenhedslink';

  @override
  String get dailyOsNextBlockUnlinkTask => 'Fjern opgavelink';

  @override
  String dailyOsNextBriefingBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du har $count blokke planlagt.',
      one: 'Du har én blok planlagt.',
      zero: 'Der er ikke planlagt noget endnu.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingCapacityLabel(String breakdown) {
    return 'Planlagt tid efter kategori: $breakdown';
  }

  @override
  String dailyOsNextBriefingDoneCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count færdige',
      one: '$count færdig',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingDueTasks(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done af $total opgaver med forfaldsdato færdige.',
      one: '$done af 1 opgave med forfaldsdato færdig.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingFocus(String title) {
    return 'Fokus: $title.';
  }

  @override
  String dailyOsNextBriefingFocusDone(String title) {
    return 'Fokus færdigt: $title.';
  }

  @override
  String dailyOsNextBriefingFree(String duration) {
    return 'Du har stadig $duration fri i din dag.';
  }

  @override
  String dailyOsNextBriefingFreeCaption(String duration) {
    return '$duration fri';
  }

  @override
  String get dailyOsNextBriefingFullyBooked => 'Din dag er fuldt booket.';

  @override
  String dailyOsNextBriefingGoals(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done af $total mål nået.',
      one: '$done af 1 mål nået.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count timer',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHoursAndMinutes(String hours, String minutes) {
    return '$hours og $minutes';
  }

  @override
  String dailyOsNextBriefingLongest(String title, String duration) {
    return 'Den længste er $title, på $duration.';
  }

  @override
  String dailyOsNextBriefingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutter',
      one: '1 minut',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingMoreCategories(int count) {
    return '+$count mere';
  }

  @override
  String dailyOsNextBriefingNext(String time, String title) {
    return 'Næste kl. $time: $title.';
  }

  @override
  String dailyOsNextBriefingNextFocus(String time) {
    return 'Næste kl. $time: dit fokus.';
  }

  @override
  String get dailyOsNextBriefingNoPlan =>
      'Der er ingen plan for denne dag endnu. Et kort check‑in laver en.';

  @override
  String get dailyOsNextBriefingNothingLeft =>
      'Der er ikke mere planlagt i dag.';

  @override
  String dailyOsNextBriefingOverCaption(String duration) {
    return '$duration for meget';
  }

  @override
  String dailyOsNextBriefingPlannedCaption(String duration) {
    return '$duration planlagt';
  }

  @override
  String get dailyOsNextBriefingPlayTooltip => 'Hør din dag';

  @override
  String get dailyOsNextBriefingStopTooltip => 'Stop briefingen';

  @override
  String dailyOsNextBriefingTrackedCaption(String duration) {
    return '$duration registreret';
  }

  @override
  String get dailyOsNextCaptureRecordingSavedStatus => 'Optagelse gemt';

  @override
  String get dailyOsNextCapturesPanelTitle => 'Fangster';

  @override
  String get dailyOsNextCategoryFilterAll => 'Alle kategorier';

  @override
  String get dailyOsNextDayAgentStatusAttention => 'Kræver opmærksomhed';

  @override
  String get dailyOsNextDayAgentStatusDayClosed => 'Dagen er lukket';

  @override
  String get dailyOsNextDayAgentStatusWorking => 'Planlægger…';

  @override
  String dailyOsNextDayAgentTokensToday(int tokens) {
    return '$tokens tokens brugt på at planlægge denne dag';
  }

  @override
  String get dailyOsNextDayBack => 'Tilbage';

  @override
  String get dailyOsNextDayDeleteDialogBody =>
      'De udkastede blokke for denne dag vil blive fjernet. Optagelser og deres lydoptagelser bliver i din dagbog.';

  @override
  String get dailyOsNextDayDeleteDialogCancel => 'Annuller';

  @override
  String get dailyOsNextDayDeleteDialogConfirm => 'Slet';

  @override
  String get dailyOsNextDayDeleteDialogTitle => 'Slette denne plan?';

  @override
  String get dailyOsNextDayMenuDeletePlan => 'Slet planen';

  @override
  String get dailyOsNextDayMenuSettings => 'Daglige OS-indstillinger';

  @override
  String get dailyOsNextDayMoreTooltip => 'Mere';

  @override
  String dailyOsNextDayOverline(String lead, String detail) {
    return '$lead · $detail';
  }

  @override
  String get dailyOsNextDayRelationToday => 'I dag';

  @override
  String get dailyOsNextDayRelationTomorrow => 'I morgen';

  @override
  String get dailyOsNextDayRelationYesterday => 'I går';

  @override
  String get dailyOsNextDayTitle => 'Din dag';

  @override
  String get dailyOsNextDayWhyChipLabel => 'Hvorfor';

  @override
  String get dailyOsNextDraftingRetry => 'Prøv igen';

  @override
  String get dailyOsNextEditTitleHint => 'Rediger titel';

  @override
  String get dailyOsNextGenericError =>
      'Noget gik galt. Prøv igen om et øjeblik.';

  @override
  String dailyOsNextKnowledgeNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ting jeg lagde mærke til — gennemse',
      one: '1 ting jeg lagde mærke til — gennemse',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapAfternoon => 'Eftermiddag';

  @override
  String get dailyOsNextMapEarlier => 'Tidligere indlæg';

  @override
  String get dailyOsNextMapEmpty => 'Der blev ikke optaget noget denne dag.';

  @override
  String get dailyOsNextMapEvening => 'Aften';

  @override
  String get dailyOsNextMapHours => 'Dagens timer';

  @override
  String get dailyOsNextMapLater => 'Senere indlæg';

  @override
  String get dailyOsNextMapMorning => 'Formiddag';

  @override
  String get dailyOsNextMapNoPosition => 'Ingen position gemt';

  @override
  String dailyOsNextMapNoPositionBetween(String before, String after) {
    return 'Ingen position gemt · mellem $before og $after';
  }

  @override
  String get dailyOsNextMapOpenEntry => 'Åbn indlæg';

  @override
  String get dailyOsNextMapRemovePlace => 'Fjern position';

  @override
  String get dailyOsNextMapRemovePlaceFailed =>
      'Positionen kunne ikke fjernes — prøv igen';

  @override
  String get dailyOsNextMapRemovePlaceMessage =>
      'Indlægget bliver. Dets position slettes på alle dine enheder og kan ikke gendannes.';

  @override
  String dailyOsNextMapRemovePlaceOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count indlæg mere fra denne dag blev lavet her og beholder deres position.',
      one: '1 indlæg mere fra denne dag blev lavet her og beholder sin position.',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapRemovePlaceTitle => 'Vil du fjerne denne position?';

  @override
  String get dailyOsNextMapRoughPosition => 'Kun en omtrentlig position gemt';

  @override
  String get dailyOsNextMapTwoFingers => 'Flyt kortet med to fingre';

  @override
  String get dailyOsNextMapWholeDay => 'Hele dagen';

  @override
  String get dailyOsNextPlanViewActivity => 'Aktivitet';

  @override
  String get dailyOsNextPlanViewAgenda => 'Dagsorden';

  @override
  String get dailyOsNextPlanViewDay => 'Dag';

  @override
  String get dailyOsNextPlanViewMap => 'Kort';

  @override
  String get dailyOsNextRefineDiffDropped => 'Fjernet';

  @override
  String get dailyOsNextRefineDiffNewTask => 'Ny opgave';

  @override
  String get dailyOsNextRenameFailed => 'Kunne ikke omdøbe — prøve igen.';

  @override
  String get dailyOsNextTimelineActual => 'Faktisk';

  @override
  String get dailyOsNextTimelineArrange => 'Arranger blokke';

  @override
  String get dailyOsNextTimelineArrangeShort => 'Arranger';

  @override
  String get dailyOsNextTimelineBothLanes => 'Begge baner';

  @override
  String get dailyOsNextTimelineOneLane => 'Én bane';

  @override
  String get dailyOsNextTimelinePlanned => 'Plan';

  @override
  String dailyOsNextTimelineSessionOf(int index, int total) {
    return 'Session $index af $total';
  }

  @override
  String get dailyOsNextTimelineShowBoth => 'Showplan og faktisk sammen';

  @override
  String get dailyOsNextTimelineShowPaged => 'Vis swipebar plan og faktisk';

  @override
  String get dailyOsNextTimelineTracked => 'sporet';

  @override
  String dailyOsNextTimeSpentEarlierSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tidligere sessioner',
      one: '1 tidligere session',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextTimeSpentShowLess => 'Vis mindre';

  @override
  String dailyOsNextTimeSpentSummary(String duration, int completedCount) {
    return '$duration · $completedCount færdig';
  }

  @override
  String get dailyOsNextTimeSpentTitle => 'I dag indtil videre';

  @override
  String get dailyOsNextWeekStripNextWeek => 'Næste uge';

  @override
  String get dailyOsNextWeekStripPreviousWeek => 'Forrige uge';

  @override
  String dailyOsNextWeekStripSelectDay(String date) {
    return 'Vælg $date';
  }

  @override
  String dailyOsPlanCardChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ændringer i planen',
      one: '1 ændring i planen',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardDay(String day) {
    return 'Plan for $day';
  }

  @override
  String get dailyOsPlanCardDiscard => 'Kassér';

  @override
  String dailyOsPlanCardDiscardChange(String title) {
    return 'Kassér ændringen af $title';
  }

  @override
  String get dailyOsPlanCardDiscarded => 'Kasseret';

  @override
  String dailyOsPlanCardFill(String range) {
    return 'Udfyld $range';
  }

  @override
  String get dailyOsPlanCardKeep => 'Behold som udkast';

  @override
  String get dailyOsPlanCardKept => 'Udkast beholdt';

  @override
  String dailyOsPlanCardLeftOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver med frist står åbne',
      one: '1 opgave med frist står åben',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardNothing => 'Intet at gemme';

  @override
  String get dailyOsPlanCardNotSaved => 'Ikke gemt';

  @override
  String dailyOsPlanCardOpenDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver med frist har ingen plads',
      one: '1 opgave med frist har ingen plads',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardPutBack => 'Læg tilbage';

  @override
  String dailyOsPlanCardPutBackNamed(String title) {
    return 'Læg $title tilbage';
  }

  @override
  String dailyOsPlanCardRemove(String title) {
    return 'Fjern $title';
  }

  @override
  String get dailyOsPlanCardReplaced => 'Erstattet af et nyere udkast';

  @override
  String get dailyOsPlanCardReview => 'Se igennem';

  @override
  String dailyOsPlanCardSaveBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gem $count blokke',
      one: 'Gem 1 blok',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gem $count ændringer',
      one: 'Gem 1 ændring',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blokke gemt',
      one: '1 blok gemt',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ændringer gemt',
      one: '1 ændring gemt',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveLeaveOpen(int count, int open) {
    return 'Gem $count, lad $open stå åbne';
  }

  @override
  String get dailyOsPlanCardTimeSuggested => 'Foreslået tid';

  @override
  String get dailyOsPlanCardToday => 'Dagens plan';

  @override
  String get dailyOsPlanCardWaiting => 'Udkastet er ikke gemt';

  @override
  String dailyOsPlanChangeFrom(String time) {
    return 'Fra kl. $time';
  }

  @override
  String dailyOsPlannerBriefingDue(int done, int total) {
    return '$done af $total med frist færdige';
  }

  @override
  String dailyOsPlannerBriefingFirst(String time, String title) {
    return 'Først kl. $time: $title.';
  }

  @override
  String dailyOsPlannerBriefingGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mål nået',
      one: '1 mål nået',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingLeaving(String time) {
    return 'Går kl. $time';
  }

  @override
  String dailyOsPlannerBriefingNow(String title, String time) {
    return 'Nu: $title, til $time.';
  }

  @override
  String get dailyOsPlannerChatClose => 'Luk chatten';

  @override
  String get dailyOsPlannerChatEmpty =>
      'Fortæl mig, hvad denne dag skal rumme. Jeg laver planen ved siden af dig og ændrer den, mens vi taler.';

  @override
  String get dailyOsPlannerChatFailedInactive =>
      'Planlæggeren for denne dag kører ikke. Åbn dens detaljer øverst for at genoptage eller fjerne den.';

  @override
  String get dailyOsPlannerChatFailedNoAnswer =>
      'Planlæggeren fik ikke svaret færdigt. Prøv igen, eller bed om mindre ad gangen.';

  @override
  String get dailyOsPlannerChatFailedNoChat =>
      'Denne tidligere dag har ikke sin egen chat, så den kan ikke ændres her.';

  @override
  String get dailyOsPlannerChatFailedNoModel =>
      'Der er ingen AI-model sat op til planlæggeren. Vælg en i Indstillinger.';

  @override
  String get dailyOsPlannerChatHint => 'Hvad vil du nå?';

  @override
  String get dailyOsPlannerChatOpen => 'Planlæg';

  @override
  String get dailyOsPlannerChatProposed => 'Foreslåede ændringer';

  @override
  String get dailyOsPlannerChatReadAloud => 'Læs svaret højt';

  @override
  String get dailyOsPlannerChatSending => 'Planlægger…';

  @override
  String get dailyOsPlannerChatTitle => 'Planlægger';

  @override
  String dailyOsPlannerGoalAskAfter(String item, String block) {
    return 'Skal jeg tilføje $item efter $block?';
  }

  @override
  String dailyOsPlannerGoalAskAt(String item, String time) {
    return 'Skal jeg tilføje $item kl. $time?';
  }

  @override
  String dailyOsPlannerGoalBehind(String title) {
    return '$title er bagud.';
  }

  @override
  String dailyOsPlannerGoalBehindCount(String title, String count) {
    return '$title er bagud, $count.';
  }

  @override
  String get dailyOsPlannerGoalNoRoom => 'Der er ikke plads til det i dag.';

  @override
  String dailyOsPlannerMissedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count planlagte opgaver har ingen registreret tid. Hvor skal de hen?',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerMissedOne(String title, String time) {
    return '$title var planlagt til kl. $time, og der er ikke registreret tid på det. Hvor skal det hen?';
  }

  @override
  String get dailyOsPlannerOpenerAsk =>
      'Har du nogen faste aftaler, før jeg planlægger dagen?';

  @override
  String get dailyOsPlannerOpenerAskChange => 'Hvad skal ændres?';

  @override
  String get dailyOsPlannerOpenerAskLeaving =>
      'Skal du gå på et bestemt tidspunkt?';

  @override
  String get dailyOsPlannerOpenerAskWithDue =>
      'Dem planlægger jeg ind først. Har du nogen faste aftaler?';

  @override
  String dailyOsPlannerOpenerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver skal være færdige denne dag:',
      one: 'En opgave skal være færdig denne dag:',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerOpenerFull(String planned) {
    return '$planned er planlagt, og dagen er fuld.';
  }

  @override
  String dailyOsPlannerOpenerLeaving(String planned, String time) {
    return '$planned er planlagt, og du går kl. $time.';
  }

  @override
  String dailyOsPlannerOpenerMore(int count) {
    return 'og $count mere';
  }

  @override
  String dailyOsPlannerOpenerOver(String planned, String over) {
    return '$planned er planlagt, $over mere end der er plads til i dagen.';
  }

  @override
  String get dailyOsPlannerOpenerPlanIt =>
      'Ingen faste aftaler, planlæg min dag';

  @override
  String dailyOsPlannerOpenerPlanned(String planned, String free) {
    return '$planned er planlagt, og $free er fri.';
  }

  @override
  String get dailyOsPlannerReplyAddIt => 'Ja, tilføj det';

  @override
  String get dailyOsPlannerReplyDone => 'Hvad fik jeg lavet i dag?';

  @override
  String get dailyOsPlannerReplyLeave => 'Jeg skal gå kl.…';

  @override
  String get dailyOsPlannerReplyNotToday => 'Ikke i dag';

  @override
  String get dailyOsPlannerReplyReplan => 'Planlæg resten af dagen om';

  @override
  String get dailyOsPlannerReplyTooMuch => 'Det er for meget til én dag';

  @override
  String dailyOsPlannerSayAddAfter(String item, String block) {
    return 'Tilføj $item efter $block';
  }

  @override
  String dailyOsPlannerSayAddAt(String item, String time) {
    return 'Tilføj $item kl. $time';
  }

  @override
  String get dailyOsPlannerTaskProposalCreate => 'Opret opgave';

  @override
  String get dailyOsPlannerTaskProposalSkip => 'Spring over';

  @override
  String get dailyOsSettingsChooseModelDescription =>
      'Overstyr kun planlæggerens tænkemodel.';

  @override
  String get dailyOsSettingsChooseModelTitle => 'Vælg model-overstyring';

  @override
  String get dailyOsSettingsChooseProfileDescription =>
      'Overstyr den fulde inferensprofil for denne planlægger.';

  @override
  String get dailyOsSettingsChooseProfileTitle => 'Vælg Daily OS-profil';

  @override
  String get dailyOsSettingsDataDisclosure =>
      'Daily OS sender relevante opgaver, optagelser, planer, indlærte præferencer og anden samlet planlægningskontekst til den valgte udbyder til behandling.';

  @override
  String get dailyOsSettingsDefaultProfileDescription =>
      'Bruges af Daily OS, medmindre planner-instansen har en override.';

  @override
  String get dailyOsSettingsDefaultProfileMissing => 'Vælg en profil';

  @override
  String get dailyOsSettingsDefaultRestored => 'Daily OS-standard genoprettet';

  @override
  String get dailyOsSettingsDirectOverrideActive =>
      'Direkte modeloverstyring er aktiv.';

  @override
  String get dailyOsSettingsInferenceTitle => 'Standard inferensprofil';

  @override
  String get dailyOsSettingsInstanceCurrentSetup =>
      'Nuværende planlægningsopsætning';

  @override
  String get dailyOsSettingsInstanceOverrideDescription =>
      'Brug Daily OS\' standardprofil, vælg en profiloverstyring, eller overstyr kun denne planlæggers tankemodel.';

  @override
  String get dailyOsSettingsInstanceOverrideTitle => 'Daily OS-inferens';

  @override
  String get dailyOsSettingsLocalDisclosure =>
      'Det valgte endepunkt er på denne enhed.';

  @override
  String get dailyOsSettingsMapPrecise => 'Skjul upræcise positioner';

  @override
  String get dailyOsSettingsMapPreciseDescription =>
      'På dage med præcise positioner udelader fanen Kort dem, der kan være mere end 100 m forkerte. Dage uden præcise positioner beholder dem alle.';

  @override
  String dailyOsSettingsModelChanged(String model) {
    return 'Daily OS bruger nu $model';
  }

  @override
  String get dailyOsSettingsNameNudgeAction => 'Tilføj navn';

  @override
  String get dailyOsSettingsNameNudgeBody =>
      'At tilføje et foretrukket navn gør check-ins mere personlige. Du kan fortsætte med at planlægge uden det.';

  @override
  String get dailyOsSettingsNameNudgeTitle =>
      'Hvordan bør Daily OS henvende sig til dig?';

  @override
  String dailyOsSettingsProfileChanged(String profile) {
    return 'Daily OS bruger nu $profile';
  }

  @override
  String get dailyOsSettingsProfileOverrideActive => 'Profiloverstyring aktiv';

  @override
  String dailyOsSettingsRemoteDisclosure(String provider, String host) {
    return 'Daily OS sender den samlede planlægningskontekst til $provider på $host for fjernbehandling.';
  }

  @override
  String get dailyOsSettingsSetupAction => 'Opsætning af Daily OS';

  @override
  String get dailyOsSettingsSetupRequiredBody =>
      'Daily OS har brug for dit valg af udbyder, før det kan behandle din planlægningskontekst.';

  @override
  String get dailyOsSettingsSetupRequiredTitle => 'Vælg en inferensprofil';

  @override
  String get dailyOsSettingsSubtitle =>
      'Vælg, hvordan Daily OS adresserer dig, og hvilken slutningsprofil der planlægger dine dage.';

  @override
  String get dailyOsSettingsTitle => 'Daily OS';

  @override
  String get dailyOsSettingsTreeSubtitle =>
      'Planlægning, personalisering og AI-udbyder';

  @override
  String get dailyOsSettingsUseDefault => 'Brug Daily OS som standard';

  @override
  String get dailyOsSettingsUseDefaultDescription =>
      'Følg profilen, der er valgt i Daily OS-indstillingerne.';

  @override
  String get dailyOsTodayButton => 'I dag';

  @override
  String get dashboardActiveLabel => 'Aktiv';

  @override
  String get dashboardActiveSwitchDescription => 'Vist i dashboardlisten';

  @override
  String get dashboardAddChartsTitle => 'Hitlister';

  @override
  String get dashboardAddHabitButton => 'Vaner';

  @override
  String get dashboardAddHabitTitle => 'Vanediagrammer';

  @override
  String get dashboardAddHealthButton => 'Helbred';

  @override
  String get dashboardAddHealthTitle => 'Sundhedskort';

  @override
  String get dashboardAddMeasurementButton => 'Målinger';

  @override
  String get dashboardAddMeasurementTitle => 'Tilføj måleskemaer';

  @override
  String get dashboardAddMeasurementTooltip => 'Tilføj måling';

  @override
  String get dashboardAddSurveyButton => 'Spørgeskemaer';

  @override
  String get dashboardAddSurveyTitle => 'Opmålingskort';

  @override
  String get dashboardAddWorkoutButton => 'Træninger';

  @override
  String get dashboardAddWorkoutTitle => 'Træningsdiagrammer';

  @override
  String get dashboardAggregationApplyImmediately =>
      'Vælg et resumé. Ændringer gælder straks.';

  @override
  String get dashboardAggregationDailyAverage => 'Dagligt gennemsnit';

  @override
  String get dashboardAggregationDailyMax => 'Daglig maks';

  @override
  String get dashboardAggregationDailyTotal => 'Dagligt total';

  @override
  String get dashboardAggregationHourlyTotal => 'Timesamlet';

  @override
  String get dashboardAggregationLabel => 'Aggregeringstype:';

  @override
  String get dashboardAggregationTitle => 'Aggregeringstype';

  @override
  String get dashboardAvailableChartsDescription =>
      'Vælg en type, vælg et eller flere diagrammer, og tilføj dem derefter.';

  @override
  String get dashboardAvailableChartsTitle => 'Tilføj diagrammer efter type';

  @override
  String get dashboardCategoryLabel => 'Kategori';

  @override
  String get dashboardChartNoData => 'Ingen data i dette område';

  @override
  String get dashboardConfigurationDescription =>
      'Gem dashboardet, og kopier derefter dets JSON-konfiguration.';

  @override
  String get dashboardConfigurationTitle => 'Eksportkonfiguration';

  @override
  String get dashboardCopyHint => 'Gem & Kopier dashboard-konfiguration';

  @override
  String get dashboardCopyLabel => 'Gem og kopier JSON';

  @override
  String get dashboardCurrentChartsDescription =>
      'Træk for at omorganisere. Målediagrammer kan vælges for at ændre deres aggregering.';

  @override
  String get dashboardCurrentChartsTitle => 'Diagrammer på dette dashboard';

  @override
  String get dashboardDeleteConfirm => 'Ja, slet dette dashboard';

  @override
  String get dashboardDeleteHint => 'Slet dashboardet';

  @override
  String get dashboardDeleteQuestion => 'Vil du slette dette dashboard?';

  @override
  String get dashboardDescriptionLabel => 'Beskrivelse (valgfrit)';

  @override
  String get dashboardEditAggregationLabel => 'Rediger aggregering';

  @override
  String get dashboardHealthBloodPressure => 'Blodtryk';

  @override
  String get dashboardHealthDiastolic => 'Diastolisk';

  @override
  String get dashboardHealthSystolic => 'Systolisk';

  @override
  String dashboardMeasurementAddButtonWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Tilføj $count diagrammer',
      one: 'Tilføj 1 diagram',
    );
    return '$_temp0';
  }

  @override
  String dashboardMeasurementAggregationFor(String name) {
    return 'Diagramtilstand for $name';
  }

  @override
  String get dashboardMeasurementAggregationHelp =>
      'Vælg måleskemaer. Juster diagramtilstand på udvalgte rækker, før du tilføjer.';

  @override
  String get dashboardNameLabel => 'Dashboard-navn';

  @override
  String get dashboardNoChartsAdded =>
      'Ingen skemaer tilføjet endnu. Tilføj en nedenfor.';

  @override
  String get dashboardNoHabitsForCharts =>
      'Skab først en vane for at tilføje vanediagrammer.';

  @override
  String get dashboardNoMeasurablesForCharts =>
      'Lav en målbar første metode til at tilføje målediagrammer.';

  @override
  String get dashboardNotFound => 'Instrumentbræt ikke fundet';

  @override
  String get dashboardPrivateLabel => 'Privat';

  @override
  String get dashboardRemoveChartLabel => 'Fjern diagrammet';

  @override
  String get dashboardReorderChartLabel => 'Omarranger diagram';

  @override
  String get dashboardTakeSurveyTooltip => 'Tag en undersøgelse';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'vurderet som $verdict';
  }

  @override
  String get defaultLanguage => 'Standardsprog';

  @override
  String get deleteButton => 'Slet';

  @override
  String get deleteDeviceLabel => 'Fjern fra synkronisering';

  @override
  String get demoAiNudgeBody =>
      'Demoverdenen indeholder fiktive AI-udbydere, så AI-handlinger kan ikke rigtig køre her. Forbind din egen AI-konto for at bruge rigtig AI i demoen. Din nøgle bliver i denne demoverden, medmindre du kopierer den med, når du forlader den.';

  @override
  String get demoAiNudgeCancel => 'Ikke nu';

  @override
  String get demoAiNudgeConfirm => 'Opsæt rigtig AI';

  @override
  String get demoAiNudgeTitle => 'AI\'en i demoen er på skrømt';

  @override
  String get demoAiSetupSuccessBody =>
      'Denne demoverden bruger nu din rigtige AI-konto. Din nøgle bliver her, medmindre du kopierer den med, når du går ud.';

  @override
  String get demoAiSetupSuccessTitle => 'Rigtig AI er aktiv';

  @override
  String get demoBannerExit => 'Afslut';

  @override
  String get demoBannerLabel => 'Demoverden';

  @override
  String get demoBannerSubtitle => 'Din dagbog er urørt';

  @override
  String get demoCopyBody =>
      'Vælg de opgaver og indlæg, du vil kopiere til din dagbog.';

  @override
  String get demoCopyConfirm => 'Kopiér og afslut';

  @override
  String get demoCopyFailedToast =>
      'Kopiering af dit demoarbejde mislykkedes — alt er stadig i demoverdenen, så du kan prøve igen.';

  @override
  String get demoCopyProgress => 'Kopierer dit arbejde…';

  @override
  String get demoCopySectionAiSetup => 'AI-opsætning';

  @override
  String get demoCopySectionEntries => 'Dagbogsindlæg';

  @override
  String get demoCopySectionTasks => 'Opgaver';

  @override
  String get demoCopySelectAll => 'Vælg alle';

  @override
  String get demoCopyTitle => 'Tag mit arbejde med';

  @override
  String demoCopyToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementer kopieret til din dagbog',
      one: '1 element kopieret til din dagbog',
    );
    return '$_temp0';
  }

  @override
  String get demoDeleteFailedToast =>
      'Demodataene kunne ikke slettes — prøv igen.';

  @override
  String get demoEnterFailedToast =>
      'Demoverdenen kunne ikke åbnes — prøv igen.';

  @override
  String get demoEnteringProgress => 'Gør demoverdenen klar…';

  @override
  String get demoExitCandidatesError =>
      'Kunne ikke tjekke dit arbejde til kopiering. Du kan stadig forlade demoen.';

  @override
  String get demoExitConfirm => 'Afslut demo';

  @override
  String get demoExitFailedToast => 'Kunne ikke forlade demoen — prøv igen.';

  @override
  String get demoExitSheetBody =>
      'Din demoverden bliver gemt — du kan altid vende tilbage.';

  @override
  String get demoExitSheetTitle => 'Forlad demoen?';

  @override
  String get demoExitTakeWork => 'Tag mit arbejde med…';

  @override
  String demoMediaDownloadCount(int completed, int total) {
    return '$completed af $total';
  }

  @override
  String get demoMediaDownloadProgress => 'Henter demobilleder';

  @override
  String get demoMediaDownloadRetry =>
      'Nogle demobilleder kunne ikke hentes. Der forsøges igen ved næste opstart.';

  @override
  String demoMediaPromptDownload(String size) {
    return 'Hent ($size)';
  }

  @override
  String demoMediaPromptMessage(String size) {
    return 'Demoen indeholder eksempelbilleder, en download på $size. Du kan udforske den uden dem – slørede forhåndsvisninger vises i stedet.';
  }

  @override
  String get demoMediaPromptSkip => 'Fortsæt uden billeder';

  @override
  String get demoMediaPromptTitle => 'Hent demobillederne?';

  @override
  String get demoOnboardingExplore => 'Udforsk med eksempeldata';

  @override
  String get demoSettingsDeleteConfirm =>
      'Slet demoverdenen og alle dens data?';

  @override
  String get demoSettingsDeleteTitle => 'Slet demodata';

  @override
  String get demoSettingsDeleteToast => 'Demodata slettet';

  @override
  String get demoSettingsExitTitle => 'Afslut demo';

  @override
  String get demoSettingsHealthImportUnavailable =>
      'Import af sundhedsdata er ikke tilgængelig i demoverdenen';

  @override
  String get demoSettingsInsideSubtitle =>
      'En pingvinkoloni med opgaver, vaner og projekter og en rejse rundt om Jorden, du kan flyve igennem';

  @override
  String get demoSettingsRealAiActiveSubtitle =>
      'Rigtig AI er sat op i denne demoverden';

  @override
  String get demoSettingsRealAiSubtitle =>
      'Brug din egen AI-konto i demoverdenen';

  @override
  String get demoSettingsRealAiTitle => 'Slå rigtig AI til i demoen';

  @override
  String get demoSettingsResetConfirm =>
      'Nulstil demoverdenen? Alle dine ændringer dér går tabt.';

  @override
  String get demoSettingsResetTitle => 'Nulstil demodata';

  @override
  String get demoSettingsResumeTitle => 'Tilbage til demoverdenen';

  @override
  String get demoSettingsSyncUnavailable =>
      'Synkronisering er ikke tilgængelig i demoverdenen';

  @override
  String get demoSettingsTrySubtitle =>
      'Udforsk Lotti med eksempeldata — din dagbog forbliver urørt';

  @override
  String get demoSettingsTryTitle => 'Prøv demoverdenen';

  @override
  String get demoTryButton => 'Prøv demoen';

  @override
  String get designPromptGenerationCardTitle => 'Designprompt';

  @override
  String get designSystemActionVariantTitle => 'Med handling';

  @override
  String get designSystemActivatedLabel => 'Aktiveret';

  @override
  String get designSystemAvatarAwayLabel => 'Væk';

  @override
  String get designSystemAvatarBusyLabel => 'Travlt';

  @override
  String get designSystemAvatarConnectedLabel => 'Forbundet';

  @override
  String get designSystemAvatarEnabledLabel => 'Aktiveret';

  @override
  String get designSystemAvatarSizeMatrixTitle => 'Størrelsesmatrix';

  @override
  String get designSystemAvatarStatusMatrixTitle => 'Statusmatrix';

  @override
  String get designSystemBackLabel => 'Tilbage';

  @override
  String get designSystemBreadcrumbCurrentLabel => 'Brødkrummer';

  @override
  String get designSystemBreadcrumbDesignSystemLabel => 'Designsystem';

  @override
  String get designSystemBreadcrumbHomeLabel => 'Hjem';

  @override
  String get designSystemBreadcrumbMobileLabel => 'Mobil';

  @override
  String get designSystemBreadcrumbProjectsLabel => 'Projekter';

  @override
  String get designSystemBreadcrumbSampleLabel => 'Brødkrumme';

  @override
  String get designSystemBreadcrumbTrailTitle => 'Brødkrummesti';

  @override
  String get designSystemCalendarPickerLabel => 'Kalendervælger';

  @override
  String get designSystemCalendarViewsTitle => 'Kalendervisninger';

  @override
  String get designSystemCalloutInfoSample =>
      'En informativ tone: kant og ikon bærer farven, beskeden forbliver letlæselig.';

  @override
  String get designSystemCaptionDescriptionSample =>
      'Fjerner alle brugere, der ikke har været publiceret i dette projekt. Tilføj brugere for at publicere det igen.';

  @override
  String get designSystemCaptionIconLeftLabel => 'Venstre ikon';

  @override
  String get designSystemCaptionIconTopLabel => 'Topikon';

  @override
  String get designSystemCaptionNoIconLabel => 'Intet ikon';

  @override
  String get designSystemCaptionTitleSample => 'Billedtekst titel';

  @override
  String get designSystemCaptionVariantsTitle => 'Billedtekstvarianter';

  @override
  String get designSystemCaptionWithActionsLabel => 'Med handlinger';

  @override
  String get designSystemCaptionWithoutActionsLabel => 'Uden handlinger';

  @override
  String get designSystemChatInputBusyLabel => 'Venter på et svar';

  @override
  String get designSystemChatInputBusySample => 'Svarer…';

  @override
  String get designSystemChatInputDraftSample =>
      'I eftermiddag fra to til fem vil jeg tage toget til Berlin og gøre mandagens slides færdige undervejs. Planlæg det, så selvangivelsen er klar, før jeg tager af sted.';

  @override
  String get designSystemChatInputErrorLabel => 'Gik ikke igennem';

  @override
  String get designSystemChatInputErrorSample =>
      'Det gik ikke igennem. Dine ord er her stadig.';

  @override
  String get designSystemChatInputHelperSample =>
      'Skriv @ for at navngive en kategori';

  @override
  String get designSystemChatInputHintSample => 'Spørg om hvad som helst…';

  @override
  String get designSystemChatInputIdleLabel => 'Inaktiv';

  @override
  String get designSystemChatInputMentionDraftSample =>
      'Hvad er forfaldent i @Ar';

  @override
  String get designSystemChatInputMentionLabel => 'Navngiv en kategori med @';

  @override
  String get designSystemChatInputMentionWoodworking => 'Træarbejde';

  @override
  String get designSystemChatInputMentionWork => 'Arbejde';

  @override
  String get designSystemChatInputMentionWorkshop => 'Arbejdsmøde at forberede';

  @override
  String get designSystemChatInputPartialSample =>
      'I eftermiddag fra to til fem vil jeg';

  @override
  String get designSystemChatInputProofreadLabel => 'Sagt — læs det, og send';

  @override
  String get designSystemChatInputRecordingLabel => 'Optager';

  @override
  String get designSystemChatInputStatesTitle => 'Tilstande for chatfeltet';

  @override
  String get designSystemChatInputTranscribingLabel => 'Transskriberer';

  @override
  String get designSystemCheckboxLabel => 'Afkrydsningsboks';

  @override
  String get designSystemContextMenuDeleteLabel => 'Slet';

  @override
  String get designSystemContextMenuVariantsTitle => 'Kontekstmenu-varianter';

  @override
  String get designSystemCountdownVariantTitle => 'Med nedtælling';

  @override
  String get designSystemDateCardsTitle => 'Datokort';

  @override
  String get designSystemDefaultLabel => 'Default';

  @override
  String get designSystemDisabledLabel => 'Handicappet';

  @override
  String get designSystemDividerLabelText => 'Divider-label';

  @override
  String get designSystemDropdownComboboxTitle => 'Combobox';

  @override
  String get designSystemDropdownFieldLabel => 'Label';

  @override
  String get designSystemDropdownInputLabel => 'Input';

  @override
  String get designSystemDropdownListTitle => 'Rullemenu';

  @override
  String get designSystemDropdownMultiselectInputLabel => 'Udvalgte hold';

  @override
  String get designSystemDropdownMultiselectTitle => 'Multiselect';

  @override
  String get designSystemDropdownOptionAnalytics => 'Analyse';

  @override
  String get designSystemDropdownOptionBackend => 'Backend';

  @override
  String get designSystemDropdownOptionDesign => 'Design';

  @override
  String get designSystemDropdownOptionFrontend => 'Frontend';

  @override
  String get designSystemDropdownOptionGrowth => 'Vækst';

  @override
  String get designSystemDropdownOptionMobile => 'Mobil';

  @override
  String get designSystemDropdownOptionQa => 'QA';

  @override
  String get designSystemErrorLabel => 'Fejl';

  @override
  String get designSystemFileUploadClickLabel => 'Klik for at uploade';

  @override
  String get designSystemFileUploadCompleteLabel => 'Komplet';

  @override
  String get designSystemFileUploadDefaultLabel => 'Default';

  @override
  String get designSystemFileUploadDragLabel => 'eller træk og slip';

  @override
  String get designSystemFileUploadDropZoneSectionTitle => 'Dropzone';

  @override
  String get designSystemFileUploadErrorLabel => 'Fejl';

  @override
  String get designSystemFileUploadFailedText => 'Upload mislykkedes';

  @override
  String get designSystemFileUploadHintText =>
      'SVG, PNG, JPG eller GIF (maks. 800×400px)';

  @override
  String get designSystemFileUploadHoverLabel => 'Hover';

  @override
  String get designSystemFileUploadItemSectionTitle => 'Arkivposter';

  @override
  String get designSystemFileUploadRetryLabel => 'Nyt forsøg';

  @override
  String get designSystemFileUploadUploadingLabel => 'Upload';

  @override
  String get designSystemFilledLabel => 'Fyldt';

  @override
  String get designSystemHeaderApiDocumentationLabel => 'API-dokumentation';

  @override
  String get designSystemHeaderBackActionLabel => 'Tilbage';

  @override
  String get designSystemHeaderDesktopSectionTitle => 'Skrivebord';

  @override
  String get designSystemHeaderHelpActionLabel => 'Hjælp';

  @override
  String get designSystemHeaderMobileSectionTitle => 'Mobil';

  @override
  String get designSystemHeaderNotificationsActionLabel => 'Notifikationer';

  @override
  String get designSystemHeaderSearchActionLabel => 'Søgning';

  @override
  String get designSystemHorizontalLabel => 'Horisontalt';

  @override
  String get designSystemHoverLabel => 'Hover';

  @override
  String get designSystemInfoLabel => 'Info';

  @override
  String get designSystemInputErrorSample => 'Dette felt er påkrævet';

  @override
  String get designSystemInputHelperSample => 'Indtast dit navn';

  @override
  String get designSystemInputHintSample => 'Pladsholder...';

  @override
  String get designSystemInputLabelSample => 'Label';

  @override
  String get designSystemInputVariantsTitle => 'Inputvarianter';

  @override
  String get designSystemInputWithErrorLabel => 'Med fejl';

  @override
  String get designSystemInputWithHelperLabel => 'Med hjælpetekst';

  @override
  String get designSystemInputWithIconsLabel => 'Med ikoner';

  @override
  String get designSystemListItemActivatedLabel => 'Aktiveret';

  @override
  String get designSystemListItemOneLineLabel => 'Én linje';

  @override
  String get designSystemListItemSubtitleSample => 'Undertekst';

  @override
  String get designSystemListItemTitleSample => 'Titel';

  @override
  String get designSystemListItemTwoLinesLabel => 'To linjer';

  @override
  String get designSystemListItemVariantsTitle => 'Listevarianter';

  @override
  String get designSystemListItemWithDividerLabel => 'Med skillevægge';

  @override
  String get designSystemMediumLabel => 'Medium';

  @override
  String designSystemMyDailyDurationHoursMinutesCompact(
    int hours,
    int minutes,
  ) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get designSystemNavigationCollapsedLabel => 'Kollapsede';

  @override
  String get designSystemNavigationDailyFilterSectionTitle => 'Dagligt filter';

  @override
  String get designSystemNavigationExpandedLabel => 'Udvidet';

  @override
  String get designSystemNavigationFilterByBlockLabel => 'Filter efter blok';

  @override
  String get designSystemNavigationHikingLabel => 'Vandreture';

  @override
  String get designSystemNavigationHolidayLabel => 'Ferie';

  @override
  String get designSystemNavigationInsightsLabel => 'Indsigter';

  @override
  String get designSystemNavigationLottiTasksLabel => 'Lotti-opgaver';

  @override
  String get designSystemNavigationMyDailyLabel => 'Min daglige';

  @override
  String get designSystemNavigationNewLabel => 'Ny';

  @override
  String get designSystemNavigationPlaceholderLabel => 'Pladsholder';

  @override
  String get designSystemNavigationSidebarSectionTitle => 'Sidebar-varianter';

  @override
  String get designSystemNavigationSubComponentsSectionTitle =>
      'Underkomponenter';

  @override
  String get designSystemNavigationTabBarSectionTitle => 'Tab-bjælkevarianter';

  @override
  String get designSystemPressedLabel => 'Presset';

  @override
  String get designSystemProgressBarChunkyLabel => 'Chunky';

  @override
  String get designSystemProgressBarLabelAndPercentageLabel =>
      'Label + Procent';

  @override
  String get designSystemProgressBarLabelOnlyLabel => 'Kun label';

  @override
  String get designSystemProgressBarOffLabel => 'Slukket';

  @override
  String get designSystemProgressBarPercentageOnlyLabel => 'Procentdel';

  @override
  String get designSystemProgressBarQuestBarLabel => 'Quest-bar';

  @override
  String get designSystemProgressBarQuestLabel => 'Mega-præmiemærke';

  @override
  String get designSystemProgressBarSampleLabel => 'Fremgangsbar-etiket';

  @override
  String get designSystemRadioButtonLabel => 'Radioknap';

  @override
  String get designSystemScrollbarSizesTitle => 'Scrollbar-størrelser';

  @override
  String get designSystemSearchClearLabel => 'Ryd søgning';

  @override
  String get designSystemSearchFilledText => 'Lotti-søgning';

  @override
  String get designSystemSearchHintLabel => 'Typebruger';

  @override
  String get designSystemSelectedLabel => 'Udvalgte';

  @override
  String get designSystemSizeScaleTitle => 'Størrelsesskala';

  @override
  String get designSystemSmallLabel => 'Lille';

  @override
  String get designSystemSpinnerPlainLabel => 'Slette';

  @override
  String get designSystemSpinnerSkeletonPulseLabel => 'Pulse';

  @override
  String get designSystemSpinnerSkeletonsTitle => 'Skeletter';

  @override
  String get designSystemSpinnerSkeletonWaveLabel => 'Bølge';

  @override
  String get designSystemSpinnerSpinnersTitle => 'Spinnere';

  @override
  String get designSystemSpinnerTrackLabel => 'Med skinner';

  @override
  String designSystemSplitButtonDropdownSemantics(String label) {
    return 'Åbn $label-muligheder';
  }

  @override
  String get designSystemStateMatrixTitle => 'Tilstandsmatrix';

  @override
  String get designSystemSuccessLabel => 'Succes';

  @override
  String get designSystemTabBarTitle => 'Tab-bar';

  @override
  String get designSystemTabHeaderFiltersLabel => 'Filtre';

  @override
  String get designSystemTabPendingLabel => 'Afventer';

  @override
  String get designSystemTaskListBlockedLabel => 'Blokeret';

  @override
  String get designSystemTaskListDefaultLabel => 'Default';

  @override
  String get designSystemTaskListHoverLabel => 'Hover';

  @override
  String get designSystemTaskListItemSectionTitle => 'Opgaveliste-varianter';

  @override
  String get designSystemTaskListOnHoldLabel => 'På pause';

  @override
  String get designSystemTaskListOpenLabel => 'Åben';

  @override
  String get designSystemTaskListPressedLabel => 'Presset';

  @override
  String get designSystemTaskListSampleTime => '8:00-9:30';

  @override
  String get designSystemTaskListSampleTitle => 'Brugertest';

  @override
  String get designSystemTaskListWithDividerLabel => 'Med skillevægge';

  @override
  String get designSystemTextareaErrorSample => 'Dette felt er påkrævet';

  @override
  String get designSystemTextareaHelperSample => 'Indtast din besked her';

  @override
  String get designSystemTextareaHintSample => 'Skriv noget...';

  @override
  String get designSystemTextareaLabelSample => 'Label';

  @override
  String get designSystemTextareaVariantsTitle => 'Tekstområdevarianter';

  @override
  String get designSystemTextareaWithCounterLabel => 'Med tæller';

  @override
  String get designSystemTextareaWithErrorLabel => 'Med fejl';

  @override
  String get designSystemTextareaWithHelperLabel => 'Med hjælpetekst';

  @override
  String get designSystemTieredTextTitle => 'Trinvis tekst i tre bredder';

  @override
  String get designSystemTimePickerFormatsTitle => 'Tidsformater';

  @override
  String get designSystemTimePickerTwelveHourLabel => '12-timers';

  @override
  String get designSystemTimePickerTwentyFourHourLabel => '24 timer i døgnet';

  @override
  String get designSystemTitleOnlyVariantTitle => 'Kun titelvariant';

  @override
  String get designSystemToastDetailsLabel => 'Meddelelsesdetaljer';

  @override
  String get designSystemToggleLabel => 'Toggle-label';

  @override
  String get designSystemTooltipIconMessageSample =>
      'Nyttige oplysninger om dette felt';

  @override
  String get designSystemTooltipIconVariantsTitle => 'Tooltip-ikon';

  @override
  String get designSystemUndoLabel => 'Fortryd';

  @override
  String get designSystemVariantMatrixTitle => 'Variantmatrix';

  @override
  String get designSystemVerticalLabel => 'Vertikal';

  @override
  String get designSystemWarningLabel => 'Advarsel';

  @override
  String get designSystemWeeklyCalendarLabel => 'Ugentlig kalender';

  @override
  String get designSystemWithLabelLabel => 'Med label';

  @override
  String get desktopEmptyStateSelectDashboard =>
      'Vælg et dashboard for at se detaljer';

  @override
  String get desktopEmptyStateSelectProject =>
      'Vælg et projekt for at se detaljer';

  @override
  String get desktopEmptyStateSelectTask => 'Vælg en opgave for at se detaljer';

  @override
  String deviceDeletedSuccess(String deviceName) {
    return '$deviceName fjernet fra synkronisering';
  }

  @override
  String get deviceDeleteFailedGeneric =>
      'Enheden kunne ikke fjernes. Tjek din forbindelse, og prøv igen.';

  @override
  String deviceDeleteQuestion(String deviceName) {
    return 'Vil du fjerne $deviceName fra din synkroniseringskonto? Enheden logges ud og skal parres igen, før den kan synkronisere.';
  }

  @override
  String get documentAskClearLine => 'Slip denne linje';

  @override
  String get documentAskFailed =>
      'Det lykkedes ikke. Dine ord står stadig i feltet.';

  @override
  String get documentAskHint => 'Tryk på en linje, eller bed om en ændring';

  @override
  String get documentAskLineHint => 'Hvad skal ændres her?';

  @override
  String get documentChangeHide => 'Skjul markeringerne';

  @override
  String documentChangeRunning(String model) {
    return '$model arbejder på det';
  }

  @override
  String get documentChangeSee => 'Se ændringen';

  @override
  String get documentChangeTakenBack => 'Taget tilbage';

  @override
  String get documentChangeUndoFailed =>
      'Dokumentet er ændret siden. Gå tilbage i Versioner i stedet.';

  @override
  String documentChatAbout(String title) {
    return 'Om $title';
  }

  @override
  String get documentChatAboutTask => 'Tal om hele opgaven i stedet';

  @override
  String get documentChatOpen => 'Chat om dette dokument';

  @override
  String get documentChatOpenDocument => 'Åbn det';

  @override
  String documentChatWritten(String title) {
    return '“$title” er skrevet.';
  }

  @override
  String get documentDecide => 'Afgør';

  @override
  String get documentDecideMessage => 'Lad os afgøre det her.';

  @override
  String get documentEditBold => 'Fed';

  @override
  String get documentEditDiscard => 'Kassér';

  @override
  String get documentEditDiscardMessage =>
      'Det, du har skrevet, siden du åbnede redigeringen, går tabt. Dokumentet bliver, som det var.';

  @override
  String get documentEditDiscardTitle => 'Kassér dine ændringer?';

  @override
  String get documentEditDone => 'Færdig';

  @override
  String get documentEditHeading => 'Overskrift';

  @override
  String get documentEditList => 'Liste';

  @override
  String documentHistoryAddedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poster',
      one: '1 post',
    );
    return 'Tilføjet fra $_temp0';
  }

  @override
  String get documentHistoryClosed => 'Afsluttet';

  @override
  String documentHistoryConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sætninger bekræftet',
      one: '1 sætning bekræftet',
    );
    return '$_temp0';
  }

  @override
  String get documentHistoryFirst => 'Første version';

  @override
  String documentHistoryParagraphsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afsnit tilføjet',
      one: '1 afsnit tilføjet',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afsnit fjernet',
      one: '1 afsnit fjernet',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRewritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afsnit omskrevet',
      one: '1 afsnit omskrevet',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryRenamed(String title) {
    return 'Omdøbt til “$title”';
  }

  @override
  String documentHistoryRestored(int number) {
    return 'Tilbage til v$number';
  }

  @override
  String get documentHistoryUnchanged => 'Ingen ændringer';

  @override
  String get documentNewNeedHint =>
      'Sig det i en sætning: et brev, en specifikation, et mødereferat.';

  @override
  String get documentNewNeedLabel => 'Hvad har du brug for?';

  @override
  String get documentOpenQuestion => 'Åbent spørgsmål';

  @override
  String get documentProposalChooseModel => 'Vælg en model';

  @override
  String get documentProposalChooseSkill => 'Vælg en type';

  @override
  String documentProposalDefaultValue(String value) {
    return '$value · standard';
  }

  @override
  String get documentProposalDiscuss => 'Drøft';

  @override
  String documentProposalDiscussMessage(String title) {
    return 'Lad os gennemgå “$title”, før du skriver det.';
  }

  @override
  String get documentProposalDismiss => 'Afvis';

  @override
  String get documentProposalDraftSaved =>
      'Teksten er allerede skrevet. Den skal bare gemmes på opgaven, uden et nyt skrivekald.';

  @override
  String get documentProposalFailed =>
      'Dokumentet kunne ikke skrives. Tjek, hvordan det skrives, og prøv igen.';

  @override
  String documentProposalImageLabel(int number) {
    return 'Billede $number';
  }

  @override
  String documentProposalImagesHint(int count) {
    return 'Billeder til modellen, op til $count';
  }

  @override
  String documentProposalOpenQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spørgsmål er stadig åbne.',
      one: 'Ét spørgsmål er stadig åbent.',
    );
    return '$_temp0';
  }

  @override
  String get documentProposalOutcomeUnknown =>
      'Det sidste forsøg stoppede, før teksten blev gemt. At skrive det igen kan koste penge igen.';

  @override
  String get documentProposalSkillLabel => 'Dokumenttype';

  @override
  String get documentProposalSourceCategoryKnowledge => 'Kategoriens viden';

  @override
  String get documentProposalSourceLinkedTasks => 'De linkede opgaver';

  @override
  String get documentProposalSourceProject => 'Opgavens projekt';

  @override
  String get documentProposalSourcePullRequests => 'Opgavens pull requests';

  @override
  String get documentProposalSourcesAlways =>
      'Denne opgave og dens log læses altid.';

  @override
  String get documentProposalSourcesLabel => 'Hvad der læses';

  @override
  String get documentProposalSuggested => 'Foreslået';

  @override
  String get documentProposalThinkingHint =>
      'Højere niveauer tænker længere: bedre svar, men langsommere og dyrere.';

  @override
  String get documentProposalWrite => 'Skriv det';

  @override
  String get documentProposalWritten => 'Dokumentet er skrevet';

  @override
  String get documentReviewAdded => 'Tilføjet i denne version';

  @override
  String get documentReviewAfter => 'Efter';

  @override
  String get documentReviewAskForChanges => 'Bed om ændringer';

  @override
  String get documentReviewBefore => 'Før';

  @override
  String get documentReviewClose => 'Luk gennemgang';

  @override
  String documentReviewCounts(int added, int removed, int rewritten) {
    return '$added tilføjet, $removed fjernet, $rewritten omskrevet';
  }

  @override
  String documentReviewNotInVersion(int number) {
    return 'Ikke i v$number';
  }

  @override
  String get documentReviewOpen => 'Vis side om side';

  @override
  String get documentReviewRemoved => 'Fjernet i denne version';

  @override
  String get documentReviewRewritten => 'Omskrevet i denne version';

  @override
  String documentReviewUndo(int number) {
    return 'Gendan v$number';
  }

  @override
  String documentSkillCopyName(String name) {
    return '$name (kopi)';
  }

  @override
  String get documentSkillCreateTitle => 'Ny skrivefærdighed';

  @override
  String get documentSkillCustomizedBadge => 'Tilpasset';

  @override
  String get documentSkillDefaultCodingName => 'Specifikation';

  @override
  String get documentSkillDefaultCodingWhen =>
      'Hvad der skal bygges, hvorfor, og hvordan man ser, at det er færdigt. Til et menneske eller en kodeagent som Claude Code eller Codex.';

  @override
  String get documentSkillDefaultEmailName => 'Opfølgningsmail';

  @override
  String get documentSkillDefaultEmailWhen =>
      'En mail efter et møde, opkald eller en levering, klar til at sende.';

  @override
  String get documentSkillDefaultGeneralName => 'Generel skrivning';

  @override
  String get documentSkillDefaultGeneralWhen =>
      'Når du beder om det: noter, planer, forklaringer og udkast.';

  @override
  String get documentSkillDefaultImageName => 'Billedprompt';

  @override
  String get documentSkillDefaultImageWhen =>
      'En prompt til en AI-billedgenerator, ud fra opgaven og dens noter.';

  @override
  String get documentSkillDefaultMeetingName => 'Mødereferat';

  @override
  String get documentSkillDefaultMeetingWhen =>
      'Et resumé af et møde eller opkald: beslutninger, åbne spørgsmål og næste skridt.';

  @override
  String get documentSkillDefaultOnePagerName => 'One-pager';

  @override
  String get documentSkillDefaultOnePagerWhen =>
      'En enkelt side, der forklarer opgaven for en, der er ny.';

  @override
  String get documentSkillDefaultStatusName => 'Statusrapport';

  @override
  String get documentSkillDefaultStatusWhen =>
      'Hvor opgaven står, for nogen udefra: fremskridt, risici og hvad der kommer nu.';

  @override
  String documentSkillDeleteMessage(String name) {
    return '“$name” slettes. Dokumenter skrevet med den forbliver, som de er.';
  }

  @override
  String get documentSkillEditTitle => 'Rediger skrivefærdighed';

  @override
  String get documentSkillGroupBuiltIn => 'Indbyggede';

  @override
  String get documentSkillGroupOwn => 'Dine færdigheder';

  @override
  String get documentSkillInstructionsHelper =>
      'Hvordan dokumentet skrives. Resumé og opbygning tilføjes for dig.';

  @override
  String get documentSkillInstructionsLabel => 'Skriveinstruktioner';

  @override
  String get documentSkillModelLabel => 'Skrivemodel';

  @override
  String get documentSkillModelUnavailableBadge =>
      'Modellen er ikke tilgængelig';

  @override
  String get documentSkillNameLabel => 'Navn';

  @override
  String get documentSkillNameRequired => 'Giv færdigheden et navn.';

  @override
  String get documentSkillNotFound =>
      'Denne skrivefærdighed findes ikke længere.';

  @override
  String get documentSkillProfileModelBadge => 'Profilens topmodel';

  @override
  String get documentSkillResetConfirm => 'Nulstil';

  @override
  String documentSkillResetMessage(String name) {
    return 'Dine ændringer i “$name” går tabt. Dokumenter skrevet med den forbliver, som de er.';
  }

  @override
  String get documentSkillSyncNote =>
      'Skrivefærdigheder synkroniseres med dine AI-indstillinger. At redigere en kører ingen AI.';

  @override
  String get documentSkillWhenHelper =>
      'Agenten læser dette for at vælge en færdighed til en anmodning.';

  @override
  String get documentSkillWhenLabel => 'Hvornår den skal bruges';

  @override
  String get documentSkillWriteYourself => 'Skriv det selv';

  @override
  String get documentVersionGoBack => 'Gå tilbage til denne version';

  @override
  String documentVersionYouAsked(String text) {
    return 'Du bad om: “$text”';
  }

  @override
  String documentVersionYouChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du ændrede $count afsnit.',
      one: 'Du ændrede 1 afsnit.',
    );
    return '$_temp0';
  }

  @override
  String get documentVersionYouRenamed => 'Du ændrede titlen.';

  @override
  String get documentWriterUnnamed => 'Modellen';

  @override
  String get documentWritingHow => 'Hvordan det skrives';

  @override
  String documentWritingReads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'læser denne opgave og $count andre kilder',
      one: 'læser denne opgave og 1 anden kilde',
      zero: 'læser denne opgave',
    );
    return '$_temp0';
  }

  @override
  String documentWritingRunning(String model) {
    return '$model skriver';
  }

  @override
  String documentWritingWriter(String model) {
    return '$model skriver det';
  }

  @override
  String get doneButton => 'Færdig';

  @override
  String downloadSizeMegabytes(String megabytes) {
    return '$megabytes MB';
  }

  @override
  String get editLinkTypeFailedMessage =>
      'Relationen kunne ikke opdateres. Prøv igen.';

  @override
  String get editMenuTitle => 'Redigering';

  @override
  String get editorDiscardChanges => 'Kassér ændringer';

  @override
  String get editorInsertDivider => 'Indsæt skillevæg';

  @override
  String get editorMoreFormatting => 'Mere formatering';

  @override
  String get editorPlaceholder => 'Indtast noter…';

  @override
  String get embeddingModelCheckFailed =>
      'Modellen på denne enhed kunne ikke kontrolleres.';

  @override
  String get embeddingModelDescription =>
      'Søgning efter betydning kører på denne enhed. Hent modellen én gang for at bruge den.';

  @override
  String get embeddingModelDownloadAction => 'Hent';

  @override
  String get embeddingModelDownloadFailed =>
      'Download blev ikke fuldført. Tjek din forbindelse, og prøv igen.';

  @override
  String get embeddingModelDownloading => 'Henter';

  @override
  String embeddingModelDownloadSemantics(String model) {
    return 'Hent $model';
  }

  @override
  String get embeddingModelInstalled => 'På denne enhed';

  @override
  String get embeddingModelRetry => 'Prøv igen';

  @override
  String get embeddingModelTerms => 'Gemmas brugsvilkår';

  @override
  String get embeddingSelectAll => 'Vælg alle';

  @override
  String get embeddingUnselectAll => 'Fravælg alle';

  @override
  String get enhancedPromptFormPreconfiguredPromptDescription =>
      'Vælg mellem færdiglavede prompt-skabeloner';

  @override
  String get enterCategoryName => 'Indtast kategorinavn';

  @override
  String get entryActionBarAddLinkedTask =>
      'Tilføj en opgave knyttet til denne post';

  @override
  String get entryActions => 'Handlinger';

  @override
  String get entryLabelsActionSubtitle =>
      'Tildel etiketter til at organisere denne post';

  @override
  String get entryLabelsActionTitle => 'Etiketter';

  @override
  String get entryLabelsEditTooltip => 'Rediger etiketter';

  @override
  String get entryLabelsHeaderTitle => 'Etiketter';

  @override
  String get entryLabelsNoLabels => 'Ingen etiketter tildelt';

  @override
  String get entryPlaceCredit =>
      'Stednavne: GeoNames, CC BY 4.0\nGrænser: Overture Maps, OpenStreetMap, ODbL';

  @override
  String get entryTypeLabelAiResponse => 'AI-respons';

  @override
  String get entryTypeLabelCheckIn => 'Check-in';

  @override
  String get entryTypeLabelChecklist => 'Tjekliste';

  @override
  String get entryTypeLabelChecklistItem => 'To Do';

  @override
  String get entryTypeLabelDayPlan => 'Dagsplan';

  @override
  String get entryTypeLabelDocument => 'Dokument';

  @override
  String get entryTypeLabelHabitCompletionEntry => 'Habit';

  @override
  String get entryTypeLabelJournalAudio => 'Lyd';

  @override
  String get entryTypeLabelJournalEntry => 'Tekst';

  @override
  String get entryTypeLabelJournalEvent => 'Begivenhed';

  @override
  String get entryTypeLabelJournalImage => 'Foto';

  @override
  String get entryTypeLabelJournalVideo => 'Video';

  @override
  String get entryTypeLabelListen => 'Musik';

  @override
  String get entryTypeLabelMeasurementEntry => 'Målt';

  @override
  String get entryTypeLabelPerson => 'Person';

  @override
  String get entryTypeLabelPullRequest => 'Pull request';

  @override
  String get entryTypeLabelQuantitativeEntry => 'Helbred';

  @override
  String get entryTypeLabelSocialPost => 'Opslag på sociale medier';

  @override
  String get entryTypeLabelSurveyEntry => 'Opmåling';

  @override
  String get entryTypeLabelTask => 'Opgave';

  @override
  String get entryTypeLabelWorkoutEntry => 'Træning';

  @override
  String get eventAgentAssignHint =>
      'Skriver et resumé ud fra begivenhedens billeder og noter med indbygget AI.';

  @override
  String eventConsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Den får navnet, dine noter, stedet, hvem der var med, og $count fotos.',
      one: 'Den får navnet, dine noter, stedet, hvem der var med, og 1 foto.',
      zero: 'Den får navnet, dine noter, stedet og hvem der var med.',
    );
    return '$_temp0 Det gælder også talenoter, opgaver og alt andet, du tilføjer senere, og dine andre agenter kan også læse det. Med en cloudmodel går det hele til udbyderen.';
  }

  @override
  String get eventConsentLater => 'Lad en agent læse den';

  @override
  String get eventConsentNoBody => 'Intet herfra går af sig selv til en model.';

  @override
  String get eventConsentNoTitle => 'Ingen agent på denne begivenhed';

  @override
  String get eventConsentNotNow => 'Ikke nu';

  @override
  String get eventConsentTitle => 'Må en agent læse denne begivenhed?';

  @override
  String get eventConsentYes => 'Ja, den må læse';

  @override
  String get eventNameLabel => 'Begivenhed:';

  @override
  String get eventReportAdd => 'Tilføj';

  @override
  String get eventReportAdding => 'Rapporten ændres…';

  @override
  String get eventReportChange => 'Ret';

  @override
  String get eventReportChanged =>
      'Rapporten er ændret i mellemtiden. Prøv igen.';

  @override
  String get eventReportClose => 'Afslut rapporten';

  @override
  String eventReportClosedOn(String date) {
    return 'Afsluttet $date';
  }

  @override
  String eventReportClosedOnChanged(String date) {
    return 'Afsluttet $date, ændret siden';
  }

  @override
  String get eventReportCloseHint =>
      'Du siger, at rapporten er færdig. Du kan stadig ændre den senere: Hver ændring bliver i historikken, og så bekræfter du den igen.';

  @override
  String get eventReportConfirmClose => 'Bekræft og afslut';

  @override
  String get eventReportConfirmedByYou => 'Du har sagt, at det passer.';

  @override
  String get eventReportDeleteMessage =>
      'Rapporten og dens historik fjernes på alle enheder. Dine optagelser bliver.';

  @override
  String get eventReportDeleteTitle => 'Slet denne rapport?';

  @override
  String get eventReportDraft => 'Kladde';

  @override
  String get eventReportEdit => 'Rediger rapporten';

  @override
  String get eventReportFailed => 'Det virkede ikke. Prøv igen.';

  @override
  String get eventReportFromEvent => 'Selve begivenheden';

  @override
  String get eventReportGone => 'Denne rapport er slettet.';

  @override
  String get eventReportKeep => 'Behold';

  @override
  String get eventReportNoModel =>
      'Der er ikke sat en AI-model op for denne begivenheds kategori. Du kan skrive det selv.';

  @override
  String get eventReportNoSource => 'Det står ikke i noget, du har optaget.';

  @override
  String get eventReportNothingNew => 'Der er intet nyt at skrive ud fra.';

  @override
  String get eventReportNudge => 'Den har ingen færdig rapport endnu.';

  @override
  String get eventReportNudgeAction => 'Skriv rapport';

  @override
  String get eventReportOffer =>
      'Hvordan var det? Sig det i en sætning eller i ti. Jo mere du siger, jo længere bliver rapporten.';

  @override
  String eventReportPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poster er ikke med endnu.',
      one: '1 post er ikke med endnu.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportRemove => 'Fjern';

  @override
  String get eventReportSay => 'Sig, hvordan det var';

  @override
  String get eventReportSayChange =>
      'Sig, hvad der skal ændres: kortere, noget væk eller noget til.';

  @override
  String get eventReportSentenceTitle => 'Hvor det kommer fra';

  @override
  String get eventReportShowClosed => 'Læs den afsluttede version';

  @override
  String get eventReportSourceGone => 'Findes ikke længere';

  @override
  String get eventReportTapSentence =>
      'Tryk på en sætning for at se, hvor den kommer fra.';

  @override
  String get eventReportTitle => 'Rapport';

  @override
  String eventReportToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sætninger at tjekke',
      one: '1 sætning at tjekke',
    );
    return '$_temp0';
  }

  @override
  String eventReportUnsourced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count sætninger kommer ikke fra noget, du har optaget. Tryk på en for at beholde, ændre eller fjerne den.',
      one: '1 sætning kommer ikke fra noget, du har optaget. Tryk på den for at beholde, ændre eller fjerne den.',
    );
    return '$_temp0';
  }

  @override
  String eventReportWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count private poster holdes ude, fordi rapporten ikke er privat.',
      one: '1 privat post holdes ude, fordi rapporten ikke er privat.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportWrite => 'Brug det, jeg sagde sidst';

  @override
  String get eventReportWriteByHand => 'Skriv det selv';

  @override
  String get eventReportWriting => 'Rapporten skrives…';

  @override
  String get eventsAddCoverPhoto => 'Tilføj forsidefoto';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'Denne begivenheds kategori har ingen AI-profil, der automatisk analyserer billeder eller transskriberer stemmenoter, så dens billeder og stemmenoter behandles ikke af sig selv.';

  @override
  String get eventsAutomaticInferenceOff =>
      'Automatisk inferens er slået fra for denne begivenheds kategori, så dens billeder bliver ikke analyseret og dens stemmenoter ikke transskriberet af sig selv.';

  @override
  String eventsCancelledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aflyste',
      one: '1 aflyst',
    );
    return '$_temp0';
  }

  @override
  String get eventsChangeCover => 'Skift omslag';

  @override
  String get eventsDeleteEvent => 'Slet-begivenhed';

  @override
  String get eventsEditTitleLabel => 'Rediger begivenhedens titel';

  @override
  String get eventsEmptyTitle => 'Ingen begivenheder endnu';

  @override
  String get eventsFilterAllExceptCancelled => 'Alle undtagen aflyste';

  @override
  String get eventsFilterToComplete => 'Mangler at blive færdiggjort';

  @override
  String get eventsFilterTooltip => 'Filtrer begivenheder';

  @override
  String get eventsFilterWithoutFinalReport => 'Uden færdig rapport';

  @override
  String eventsFromPostAdded(String title) {
    return 'Føjet til $title';
  }

  @override
  String get eventsFromPostAddFailed => 'Opslaget kunne ikke tilføjes';

  @override
  String get eventsFromPostAllow => 'Giv adgang';

  @override
  String get eventsFromPostChooseMore => 'Vælg flere';

  @override
  String eventsFromPostChosen(int count) {
    return '$count valgt';
  }

  @override
  String get eventsFromPostFailed => 'Begivenheden kunne ikke gemmes';

  @override
  String eventsFromPostMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos kunne ikke tilføjes',
      one: '1 foto kunne ikke tilføjes',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostNoAccess => 'Lotti må ikke se dine fotos.';

  @override
  String get eventsFromPostNoPhotos => 'Ingen fotos fra de her dage.';

  @override
  String eventsFromPostOnly(String place) {
    return 'Kun $place';
  }

  @override
  String get eventsFromPostPhotos => 'Fotos fra dengang';

  @override
  String eventsFromPostSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gem begivenhed med $count fotos',
      one: 'Gem begivenhed med 1 foto',
      zero: 'Gem begivenhed',
    );
    return '$_temp0';
  }

  @override
  String eventsFromPostSaving(int number, int total) {
    return 'Tilføjer foto $number af $total';
  }

  @override
  String get eventsFromPostSayMore => 'Fortæl mere';

  @override
  String get eventsFromPostSomeAccess =>
      'Lotti ser kun de fotos, du har givet adgang til.';

  @override
  String get eventsFromPostTell => 'Fortæl, hvordan det var';

  @override
  String get eventsFromPostThatDay => 'Den dag';

  @override
  String get eventsFromPostThreeDays => '± 3 dage';

  @override
  String get eventsFromPostWeek => '± 1 uge';

  @override
  String get eventShareAddCaption => 'Tilføj beskrivelsen';

  @override
  String eventShareAddPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tilføj $count billeder',
      one: 'Tilføj 1 billede',
    );
    return '$_temp0';
  }

  @override
  String eventShareAddTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tilføj $count tekster',
      one: 'Tilføj 1 tekst',
    );
    return '$_temp0';
  }

  @override
  String get eventShareAfterEvent => 'Optaget efter begivenheden';

  @override
  String get eventShareAll => 'Alle';

  @override
  String get eventShareChangeSpot => 'Skift stedet';

  @override
  String get eventShareChooseSpot => 'Vælg stedet';

  @override
  String get eventShareCredit => 'Lavet med Lotti';

  @override
  String get eventShareCrop => 'Beskær';

  @override
  String eventShareCropTo(String spot) {
    return 'Beskær: $spot';
  }

  @override
  String get eventShareFrameBlurred =>
      'Billedet er ikke skarpt nok til at komme tættere på.';

  @override
  String get eventShareFrameLarger => 'Større';

  @override
  String get eventShareFramePhoto => 'Zoom ind eller beskær';

  @override
  String get eventShareFrameSmaller => 'Mindre';

  @override
  String get eventShareFrameTitle => 'Hvad skal kunne ses?';

  @override
  String eventShareGets(Object provider) {
    return '$provider får dine ord, navne på stop og tidspunkter. Ingen fotos.';
  }

  @override
  String get eventShareHideMap => 'Skjul kortet';

  @override
  String get eventShareHidePeople => 'Udelad, hvem der var med';

  @override
  String get eventShareHideReport => 'Skjul din rapport';

  @override
  String eventShareMoveBefore(String stop, String other) {
    return 'Flyt $stop foran $other';
  }

  @override
  String eventShareMoveFirst(Object stop) {
    return 'Flyt $stop til start';
  }

  @override
  String eventShareMoveLast(String stop) {
    return 'Flyt $stop til sidst';
  }

  @override
  String get eventShareNameStop => 'Giv dette stop et navn';

  @override
  String eventShareNameStopAt(String time) {
    return 'Navn på stoppet kl. $time';
  }

  @override
  String get eventShareNoConnection => 'Kræver forbindelse';

  @override
  String get eventShareNone => 'Ingen';

  @override
  String get eventShareNotWritten => 'Sagt eller importeret';

  @override
  String eventSharePageNumber(int page, int pages) {
    return 'Side $page af $pages';
  }

  @override
  String eventSharePageOf(int page, int pages) {
    return '$page af $pages';
  }

  @override
  String eventSharePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sider',
      one: '1 side',
    );
    return '$_temp0';
  }

  @override
  String get eventSharePause => 'Pause';

  @override
  String get eventSharePdf => 'PDF';

  @override
  String get eventSharePlay => 'Afspil';

  @override
  String get eventSharePreview => 'Forhåndsvisning';

  @override
  String eventShareProposal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ændringer',
      one: '1 ændring',
    );
    return '$_temp0';
  }

  @override
  String get eventShareRemoveCaption => 'Fjern beskrivelsen';

  @override
  String eventShareRemovePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fjern $count billeder',
      one: 'Fjern 1 billede',
    );
    return '$_temp0';
  }

  @override
  String eventShareRemoveTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fjern $count tekster',
      one: 'Fjern 1 tekst',
    );
    return '$_temp0';
  }

  @override
  String get eventShareReport => 'Din rapport';

  @override
  String get eventShareSave => 'Gem…';

  @override
  String eventShareSaved(String name) {
    return 'Gemt: $name';
  }

  @override
  String get eventShareSayHint => 'Hvad skal ændres?';

  @override
  String get eventShareSayNoModel =>
      'Vælg en AI-model til denne begivenheds kategori for at sige, hvad der skal ændres.';

  @override
  String get eventShareSayNothing =>
      'Det blev ikke til en ændring. Sig det på en anden måde.';

  @override
  String get eventShareShare => 'Del…';

  @override
  String get eventShareShowMap => 'Vis kortet';

  @override
  String get eventShareShowPeople => 'Sig, hvem der var med';

  @override
  String get eventShareShowReport => 'Vis din rapport';

  @override
  String eventShareSlideNumber(int page, int pages) {
    return 'Billede $page af $pages';
  }

  @override
  String get eventShareStory => 'Story';

  @override
  String get eventShareThinking => 'Tænker…';

  @override
  String get eventShareTitle => 'Del resumé';

  @override
  String get eventShareWhichPhoto => 'Hvilket billede?';

  @override
  String get eventShareWholePhoto => 'Vis hele billedet';

  @override
  String eventShareWith(String people) {
    return 'med $people';
  }

  @override
  String get eventShareZoomIn => 'Zoom ind';

  @override
  String eventShareZoomInOn(String spot) {
    return 'Zoom ind: $spot';
  }

  @override
  String eventsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Om $days dage',
      one: 'I morgen',
      zero: 'I dag',
    );
    return '$_temp0';
  }

  @override
  String get eventsIntensityClear => 'Tydeligt';

  @override
  String get eventsIntensityDeep => 'Dybt';

  @override
  String get eventsIntensityLight => 'Let';

  @override
  String get eventsIntensityQuestion => 'Hvor stærkt mærkede du det?';

  @override
  String get eventsLanguageLabel => 'Sprog';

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
      other: '$count opgaver',
      one: '1 opgave',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewEvent => 'Ny begivenhed';

  @override
  String get eventsNoResults => 'Ingen matchende begivenheder';

  @override
  String get eventsNoveltyDifferent => 'Lidt anderledes';

  @override
  String get eventsNoveltyFirstTime => 'Første gang';

  @override
  String get eventsNoveltyQuestion => 'Hvor nyt var det?';

  @override
  String get eventsNoveltyRoutine => 'Hverdag';

  @override
  String get eventsPageTitle => 'Begivenheder';

  @override
  String get eventsPeopleAdd => 'Tilføj personer';

  @override
  String get eventsPeopleEdit => 'Rediger personer';

  @override
  String get eventsPeoplePickerTitle => 'Hvem var med?';

  @override
  String get eventsPeopleSaveFailed => 'Kunne ikke opdatere, hvem der var med.';

  @override
  String get eventsPeopleSection => 'Personer';

  @override
  String get eventsPhotoAnalysisOpen => 'Åbn fotoets analyse';

  @override
  String get eventsPhotoAnalysisOpenEntry => 'Åbn foto';

  @override
  String get eventsPhotoAnalysisTitle => 'Hvad fotoet viser';

  @override
  String eventsPhotoPosition(int index, int count) {
    return 'Foto $index af $count';
  }

  @override
  String get eventsPhotosSection => 'Fotos';

  @override
  String get eventsPhotoTilesTooltip => 'Fotofliser';

  @override
  String get eventsPlacesNoneDuringEvent =>
      'Der blev ikke registreret noget sted mellem begivenhedens start og slutning.';

  @override
  String get eventsPlacesSection => 'Steder';

  @override
  String get eventsPlacesShowAll => 'Vis alle tilknyttede poster';

  @override
  String get eventsProjectAdd => 'Føj til projekt';

  @override
  String get eventsProjectEdit => 'Skift projekt';

  @override
  String get eventsProjectSaveFailed =>
      'Kunne ikke ændre projektet for denne begivenhed.';

  @override
  String eventsRatingStarLabel(int starIndex, int totalStars) {
    return 'Giv $starIndex af $totalStars stjerner';
  }

  @override
  String get eventsRecapAwaitingContent =>
      'Tilføj et foto eller en note, og resuméet vil dukke op her.';

  @override
  String get eventsRecapUnavailable => 'Kunne ikke indlæse recapet.';

  @override
  String get eventsSearchHint => 'Søg i begivenheder';

  @override
  String get eventsSectionUpcoming => 'Kommende';

  @override
  String get eventsStatusCancelled => 'Aflyst';

  @override
  String get eventsStatusCompleted => 'Færdiggjort';

  @override
  String get eventsStatusMissed => 'Missede';

  @override
  String get eventsStatusOngoing => 'Løbende';

  @override
  String get eventsStatusPickerTitle => 'Status';

  @override
  String get eventsStatusPlanned => 'Planlagt';

  @override
  String get eventsStatusPostponed => 'Udsat';

  @override
  String get eventsStatusRescheduled => 'Omlagt';

  @override
  String get eventsStatusTentative => 'Forsøg';

  @override
  String get eventsSummaryTitle => 'Resumé';

  @override
  String get eventsTasksSection => 'Opgaver';

  @override
  String get eventsTimelineEmpty => 'Tilføj fotos, noter eller en talebesked';

  @override
  String get eventsTimelineNote => 'Note';

  @override
  String get eventsTimelinePhoto => 'Foto';

  @override
  String get eventsTimelineSection => 'Tidslinje';

  @override
  String get eventsTimelineTimeRecording => 'Tidsregistrering';

  @override
  String get eventsTitleHint => 'Begivenhedstitel';

  @override
  String get eventsVoiceNote => 'Stemmenote';

  @override
  String get favoriteLabel => 'Favorit';

  @override
  String get fileMenuNewEllipsis => 'Ny ...';

  @override
  String get fileMenuNewEntry => 'Ny tilføjelse';

  @override
  String get fileMenuNewScreenshot => 'Skærmbillede';

  @override
  String get fileMenuNewTask => 'Opgave';

  @override
  String get fileMenuTitle => 'Fil';

  @override
  String get filterSelectionNoMatches => 'Ingen kampe';

  @override
  String get frontChatActionFailed => 'Det gik ikke igennem. Prøv igen.';

  @override
  String frontChatArchivedRow(int count) {
    return 'Arkiverede chats · $count';
  }

  @override
  String get frontChatArchivedToast => 'Chat arkiveret.';

  @override
  String frontChatCategoryChip(String name) {
    return 'Kategori for denne chat: $name';
  }

  @override
  String get frontChatCategoryEverything => 'Alt';

  @override
  String get frontChatCategorySheetBody =>
      'Fra nu af bygger svarene i denne chat kun på denne kategori.';

  @override
  String get frontChatCategorySheetMention =>
      'Skriver du @ i en besked, afgrænser du kun det ene spørgsmål.';

  @override
  String get frontChatCategorySheetTitle => 'Chat i en kategori';

  @override
  String get frontChatCompanionShow => 'Vis ledsager';

  @override
  String get frontChatDeleteExplanation =>
      'Slet denne chat? Dens beskeder skjules på alle enheder, men slettes ikke. Det, du har gemt fra chatten, bliver, hvor det er.';

  @override
  String get frontChatDraftNext => 'Næste udkast';

  @override
  String frontChatDraftPage(int page, int count) {
    return '$page/$count';
  }

  @override
  String frontChatDraftPageLabel(int page, int count) {
    return 'Udkast $page af $count';
  }

  @override
  String get frontChatDraftPrevious => 'Forrige udkast';

  @override
  String get frontChatDrawerClose => 'Luk chats';

  @override
  String get frontChatEmpty =>
      'Spørg om en opgave, et mål, et projekt eller en person, eller fortæl hvad der er sket. Den rette agent svarer, og intet arkiveres, før du trykker.';

  @override
  String get frontChatFailedAuthentication =>
      'Din AI-udbyder afviste API-nøglen. Tjek den i Indstillinger.';

  @override
  String get frontChatFailedNetwork =>
      'Kunne ikke nå din AI-udbyder. Tjek din forbindelse, og prøv så igen.';

  @override
  String get frontChatFailedNoAnswer =>
      'Ledsageren fik ikke svaret færdigt. Prøv igen, eller sig det på en anden måde.';

  @override
  String get frontChatFailedNoModel =>
      'Der er ingen AI-model sat op til ledsageren. Vælg en i Indstillinger.';

  @override
  String get frontChatFailedProvider =>
      'Din AI-udbyder svarede med en fejl. Prøv igen om et øjeblik.';

  @override
  String get frontChatFailedRateLimit =>
      'Din AI-udbyder begrænser forespørgsler lige nu. Vent et øjeblik, og prøv så igen.';

  @override
  String get frontChatFailedTimeout =>
      'Din AI-udbyder var for længe om at svare. Prøv igen.';

  @override
  String frontChatInboxChip(int count) {
    return 'Indbakke $count';
  }

  @override
  String get frontChatInboxEmpty => 'Intet venter på dig.';

  @override
  String get frontChatInboxTitle => 'Indbakke';

  @override
  String get frontChatMessageActions => 'Beskedhandlinger';

  @override
  String get frontChatMessageBusy => 'Arbejder stadig på det';

  @override
  String get frontChatMessageBusyHint =>
      'Stop ledsageren først, så kan du redigere det.';

  @override
  String get frontChatMessageCopied => 'Besked kopieret';

  @override
  String get frontChatMessageCopy => 'Kopiér';

  @override
  String get frontChatMessageEdit => 'Rediger';

  @override
  String frontChatMessageSentAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get frontChatMessageStopped => 'Stoppet';

  @override
  String get frontChatNoChats =>
      'Ingen chats endnu. Spørg om noget for at starte en.';

  @override
  String get frontChatNoMatchingChats => 'Ingen chattitel passer.';

  @override
  String get frontChatOlder => 'Ældre';

  @override
  String get frontChatOpen => 'Spørg ledsageren';

  @override
  String get frontChatPlaceholder => 'Spørg om hvad som helst…';

  @override
  String frontChatPlaceholderScoped(String category) {
    return 'Spørg om $category…';
  }

  @override
  String get frontChatPrevious7Days => 'Seneste 7 dage';

  @override
  String frontChatProfileChanged(String profile) {
    return 'Ledsageren bruger nu $profile';
  }

  @override
  String get frontChatProfileFollowsDefault =>
      'Ledsageren følger nu standardprofilen fra Indstillinger';

  @override
  String get frontChatProfileMenuItem => 'AI-profil';

  @override
  String get frontChatProfileUseDefault => 'Standard fra Indstillinger';

  @override
  String get frontChatReplayAnswer => 'Sig det igen';

  @override
  String get frontChatResponding => 'Finder den, der ved det…';

  @override
  String get frontChatRowMenuHint => 'Chathandlinger';

  @override
  String get frontChatSearchChats => 'Søg i chats';

  @override
  String get frontChatSpokenAnswers => 'Talte svar';

  @override
  String get frontChatStarterDueToday => 'Hvad skal være færdigt i dag?';

  @override
  String get frontChatStarterOverdue => 'Hvad er forsinket?';

  @override
  String get frontChatStarterThisWeek =>
      'Hvad har jeg arbejdet på i denne uge?';

  @override
  String get frontChatTitle => 'Ledsager';

  @override
  String get frontChatYesterday => 'I går';

  @override
  String frontDayPlanMore(int count) {
    return '$count mere';
  }

  @override
  String get frontDoorActionFailed => 'Det gik ikke igennem.';

  @override
  String get frontDoorAnswerHidden =>
      'Skjult: det bygger på noget, du ikke længere kan se.';

  @override
  String frontDoorAttribution(String owner) {
    return 'Fra $owner';
  }

  @override
  String frontDoorAwaitingReply(String owner) {
    return '$owner svarer stadig…';
  }

  @override
  String get frontDoorChangeDay => 'Ændr dagen';

  @override
  String get frontDoorCoverRequested => 'omslag bestilt';

  @override
  String get frontDoorDayPlanned => 'Dagens plan ændret';

  @override
  String get frontDoorDayProposal => 'Ændre dagens plan?';

  @override
  String get frontDoorDeclined => 'Ikke gemt';

  @override
  String get frontDoorEventCreated => 'Lavet til en begivenhed';

  @override
  String frontDoorFailed(String owner) {
    return 'Det lykkedes ikke at spørge $owner.';
  }

  @override
  String get frontDoorFile => 'Gem';

  @override
  String frontDoorFiledUnder(String owner) {
    return 'Gemt under $owner';
  }

  @override
  String get frontDoorFromJournal => 'Fra din journal';

  @override
  String get frontDoorInbox => 'Hvor skal det hen?';

  @override
  String get frontDoorInboxInstead => 'Hvor skal det hen i stedet?';

  @override
  String get frontDoorIncomplete => 'kan være ufuldstændigt';

  @override
  String frontDoorInferenceUnavailable(String owner) {
    return '$owner har ingen fungerende AI-opsætning.';
  }

  @override
  String get frontDoorJournalUnavailable =>
      'Ingen AI-opsætning kan svare ud fra din journal.';

  @override
  String get frontDoorKindGoal => 'målet';

  @override
  String get frontDoorKindOther => 'dette';

  @override
  String get frontDoorKindPerson => 'personen';

  @override
  String get frontDoorKindProject => 'projektet';

  @override
  String get frontDoorKindTask => 'opgaven';

  @override
  String get frontDoorLeaveIt => 'Lad det være, der oprettes ingenting';

  @override
  String get frontDoorLeft => 'Efterladt her i tråden';

  @override
  String get frontDoorMakeEvent => 'Lav det til en begivenhed';

  @override
  String get frontDoorMakeEventHint =>
      'En foreløbig begivenhed med dine ord som titel';

  @override
  String get frontDoorMakePrompt => 'Opgave med specifikation';

  @override
  String get frontDoorMakePromptHint =>
      'En opgave og en specifikation ud fra dine ord';

  @override
  String get frontDoorMakeTask => 'Lav det til en opgave';

  @override
  String get frontDoorMakeTaskHint =>
      'En opgave ud fra dine ord, efter et par valg';

  @override
  String get frontDoorNewProject => 'Nyt projekt…';

  @override
  String get frontDoorNewProjectHint => 'Åbner et nyt projekt med dine ord';

  @override
  String frontDoorNoAgent(String owner) {
    return '$owner har endnu ingen agent at spørge.';
  }

  @override
  String get frontDoorNoDoor => 'Der er endnu ikke noget sted at tage det hen.';

  @override
  String get frontDoorNotThis => 'Et andet sted';

  @override
  String get frontDoorOpen => 'Åbn';

  @override
  String get frontDoorProjectCreated => 'Lavet til et projekt';

  @override
  String get frontDoorPromptRequested => 'specifikation bestilt';

  @override
  String frontDoorProposal(String owner) {
    return 'Gem under $owner?';
  }

  @override
  String get frontDoorSavedAsNote => 'Gemt som note';

  @override
  String get frontDoorSaveNote => 'Gem som note';

  @override
  String get frontDoorSaveNoteHint => 'Gemmer dine ord, som de er';

  @override
  String get frontDoorSearchingJournal => 'Søger i din journal…';

  @override
  String get frontDoorSources => 'Kilder';

  @override
  String get frontDoorStartGoal => 'Start et mål…';

  @override
  String get frontDoorStartGoalHint => 'Åbner målguiden med dine ord';

  @override
  String get frontDoorSuggested => 'Foreslået';

  @override
  String get frontDoorSummaryBased => 'fra resuméer';

  @override
  String get frontDoorTaskCreated => 'Lavet til en opgave';

  @override
  String get frontDoorTryAgain => 'Prøv igen';

  @override
  String get frontDoorUndo => 'Fortryd';

  @override
  String frontDoorUnfiled(String owner) {
    return 'Taget ud af $owner. Gem igen?';
  }

  @override
  String frontDoorWalking(String owner) {
    return 'Spørger $owner…';
  }

  @override
  String frontDueSectionOverdueAndThrough(String date) {
    return 'Forfaldne opgaver og opgaver, der forfalder senest $date';
  }

  @override
  String get frontDueSectionOverdueAndToday =>
      'Forfaldne opgaver og opgaver, der forfalder i dag';

  @override
  String frontDueSectionThrough(String date) {
    return 'Forfalder senest $date';
  }

  @override
  String get frontLoggedTimeExpand => 'Forstør diagram';

  @override
  String get frontPreviewCoverDrawing => 'Tegner omslaget…';

  @override
  String get frontPreviewCoverFailed => 'Omslaget kunne ikke tegnes';

  @override
  String get frontPreviewPromptFailed => 'Specifikationen kunne ikke skrives';

  @override
  String get frontPreviewPromptToReview =>
      'Specifikationen venter på din gennemgang i opgaven';

  @override
  String get frontPreviewPromptWriting => 'Skriver specifikationen…';

  @override
  String get frontPullRequestsLinesAdded => 'Tilføjede linjer';

  @override
  String get frontPullRequestsLinesDeleted => 'Slettede linjer';

  @override
  String get frontTaskActions => 'Opgavehandlinger';

  @override
  String get frontTaskChangeStatus => 'Skift status…';

  @override
  String get frontTaskCreatedSpoken => 'Sådan, skat, jeg har oprettet opgaven.';

  @override
  String get frontTaskMoveToProject => 'Flyt til projekt…';

  @override
  String get frontTaskReschedule => 'Flyt dato…';

  @override
  String get frontTaskSetupAsk => 'Det her hørte jeg. Vil du ændre noget?';

  @override
  String get frontTaskSetupAskPlain =>
      'Vil du indstille noget, før jeg laver den?';

  @override
  String get frontTaskSetupCover => 'Omslag';

  @override
  String get frontTaskSetupCoverGenerate => 'Generer omslag';

  @override
  String get frontTaskSetupCreate => 'Opret opgave';

  @override
  String get frontTaskSetupNoCover => 'Intet omslag';

  @override
  String get frontTaskSetupPickDate => 'Vælg en dato…';

  @override
  String get frontTaskSetupToday => 'I dag';

  @override
  String get frontTaskSetupTomorrow => 'I morgen';

  @override
  String get geminiThinkingModeHighDescription =>
      'Dybeste ræsonnement; kan øge latenstid og omkostninger.';

  @override
  String get geminiThinkingModeHighLabel => 'Høj';

  @override
  String get geminiThinkingModeLowDescription =>
      'Lav begrundelse for hurtige daglige prompts.';

  @override
  String get geminiThinkingModeLowLabel => 'Lavt';

  @override
  String get geminiThinkingModeMediumDescription =>
      'Afbalanceret ræsonnement for mere omhyggelige svar.';

  @override
  String get geminiThinkingModeMediumLabel => 'Medium';

  @override
  String get geminiThinkingModeMinimalDescription =>
      'Hurtigste indstilling; Gemini tænker måske stadig kort over komplekse prompts.';

  @override
  String get geminiThinkingModeMinimalLabel => 'Minimal';

  @override
  String get generateCoverArt => 'Generer coverkunst';

  @override
  String get generateCoverArtSubtitle =>
      'Opret billede ud fra stemmebeskrivelse';

  @override
  String githubAlsoLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Også knyttet til $count andre opgaver',
      one: 'Også knyttet til en anden opgave',
    );
    return '$_temp0';
  }

  @override
  String githubAlsoLinkedTo(String title) {
    return 'Også knyttet til “$title”';
  }

  @override
  String get githubChangeOwed =>
      'Gemt på denne enhed. Det kunne ikke sendes til dine andre enheder endnu; Lotti prøver igen ved næste start.';

  @override
  String get githubCheckOtherDevices => 'Tjek mine andre enheder';

  @override
  String githubChecksFailing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tjek fejlede',
      one: '1 tjek fejlede',
    );
    return '$_temp0';
  }

  @override
  String get githubChecksHidden =>
      'CI kan være ufuldstændig: tokenet kan ikke læse tjek';

  @override
  String get githubChecksPassing => 'Tjek bestået';

  @override
  String githubChecksProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed af $total tjek fuldført',
      one: '$completed af 1 tjek fuldført',
    );
    return '$_temp0';
  }

  @override
  String get githubConnectButton => 'Forbind';

  @override
  String githubConnectedAs(String login) {
    return 'Forbundet som @$login';
  }

  @override
  String githubConnectedToast(String login) {
    return 'Forbundet til GitHub som @$login';
  }

  @override
  String get githubConnectSaveFailed =>
      'GitHub accepterede det, men Lotti kunne ikke gemme det i enhedens nøglering. Prøv igen.';

  @override
  String get githubConnectSaveFailedTitle => 'Token ikke gemt';

  @override
  String get githubCreateTokenButton => 'Opret et token på GitHub';

  @override
  String get githubCreateTokenOpenFailed =>
      'Opret tokenet på github.com under Settings → Developer settings → Personal access tokens.';

  @override
  String get githubCreateTokenOpenFailedTitle => 'Din browser åbnede ikke';

  @override
  String get githubDescriptionHeading => 'Beskrivelse';

  @override
  String get githubDisconnectButton => 'Afbryd forbindelsen';

  @override
  String get githubDisconnectedToast => 'Afbrudt fra GitHub';

  @override
  String get githubDisconnectFailed =>
      'Denne enhed kunne ikke fjerne tokenet. Prøv igen.';

  @override
  String get githubDisconnectFailedTitle => 'Token ikke fjernet';

  @override
  String get githubFailureForbidden =>
      'Tokenet må ikke læse dette. Tjek dets tilladelser.';

  @override
  String get githubFailureInvalidResponse =>
      'GitHub sendte et svar, som Lotti ikke kunne læse.';

  @override
  String get githubFailureNotFound =>
      'Ikke fundet, eller dit token kan ikke se dette repository.';

  @override
  String get githubFailureNoToken =>
      'Tilføj først dit GitHub-token under Indstillinger → Avancerede indstillinger → GitHub.';

  @override
  String get githubFailureOffline =>
      'GitHub kunne ikke nås. Tjek din forbindelse.';

  @override
  String githubFailureRateLimited(String time) {
    return 'GitHubs grænse for forespørgsler er nået. Lotti spørger igen efter $time.';
  }

  @override
  String get githubFailureRateLimitedLater =>
      'GitHubs grænse for forespørgsler er nået. Prøv igen senere.';

  @override
  String get githubFailureServer =>
      'GitHub havde et problem. Prøv igen senere.';

  @override
  String get githubFailureUnauthorized =>
      'GitHub afviste tokenet. Det er måske udløbet eller tilbagekaldt.';

  @override
  String get githubImageActions => 'Billedhandlinger';

  @override
  String get githubImageAdded => 'Billede føjet til opgaven';

  @override
  String get githubImageAddFailed => 'Billedet kunne ikke føjes til opgaven.';

  @override
  String get githubImageAddToTask => 'Føj til opgave';

  @override
  String githubImageLoading(String host) {
    return 'Indlæser billede fra $host';
  }

  @override
  String githubImageUnavailable(String host) {
    return 'Billedet fra $host kunne ikke indlæses';
  }

  @override
  String get githubImageViewFullSize => 'Vis i fuld størrelse';

  @override
  String get githubLinkAlreadyLinked =>
      'Denne pull request er allerede knyttet til denne opgave.';

  @override
  String get githubLinkButton => 'Knyt';

  @override
  String githubLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Denne pull request er allerede knyttet til $count andre opgaver. Vil du også knytte den til denne opgave?',
      one: 'Denne pull request er allerede knyttet til en anden opgave. Vil du også knytte den til denne opgave?',
    );
    return '$_temp0';
  }

  @override
  String githubLinkedElsewhereNamed(String title) {
    return 'Denne pull request er allerede knyttet til “$title”. Vil du også knytte den til denne opgave?';
  }

  @override
  String get githubLinkElsewhereDecline => 'Knyt ikke';

  @override
  String get githubLinkHereToo => 'Knyt også her';

  @override
  String get githubLinkNotAPullRequest => 'Det er ikke en pull request.';

  @override
  String get githubLinkNotGitHub => 'Det er ikke et link til github.com.';

  @override
  String get githubLinkNotStored => 'Linket kunne ikke gemmes. Prøv igen.';

  @override
  String get githubLinkPullRequestTitle => 'Knyt en pull request';

  @override
  String get githubLinkUrlHint => 'https://github.com/ejer/repo/pull/123';

  @override
  String get githubLinkUrlLabel => 'URL eller ejer/repo#123';

  @override
  String get githubMergeBehind => 'Bagud i forhold til basisgrenen';

  @override
  String get githubMergeBlocked => 'Blokeret af grenregler';

  @override
  String get githubMergeConflicts => 'Flettekonflikter';

  @override
  String get githubNoDescription => 'Denne pull request har ingen beskrivelse.';

  @override
  String get githubNoSummaryYet => 'Ikke opsummeret endnu.';

  @override
  String get githubNoTokenFromOtherDevices =>
      'Der er endnu ikke kommet et token fra dine andre enheder. Brug “Send til mine andre enheder” på en enhed, der har et.';

  @override
  String get githubNotRefreshed => 'Kunne ikke opdatere';

  @override
  String get githubNotRefreshedYet => 'Ikke opdateret endnu';

  @override
  String get githubOpenOnGitHub => 'Åbn på GitHub';

  @override
  String githubPickerEmpty(String repository) {
    return 'Der er ingen åbne pull requests tilbage i $repository, som kan knyttes.';
  }

  @override
  String get githubPickerLinking => 'Knytter pull request';

  @override
  String get githubPickerLoading => 'Indlæser åbne pull requests';

  @override
  String get githubPickerNoRepository =>
      'Tildel kategorien for denne opgave et GitHub-repository for at vælge blandt dets åbne pull requests.';

  @override
  String githubPickerOpenIn(String repository) {
    return 'Eller vælg en fra $repository';
  }

  @override
  String get githubPullRequestActions => 'Handlinger for pull request';

  @override
  String githubPullRequestSize(int additions, int deletions) {
    return '$additions linjer tilføjet, $deletions fjernet';
  }

  @override
  String get githubPullRequestsTitle => 'Pull requests';

  @override
  String get githubRefreshingPullRequest => 'Opdaterer pull request';

  @override
  String get githubRefreshPullRequest => 'Opdater pull request';

  @override
  String get githubRepositoryHelper =>
      'ejer/repo, eller repositoryets link på github.com';

  @override
  String get githubRepositoryHint => 'ejer/repo';

  @override
  String get githubRepositoryInvalid =>
      'Ikke et GitHub-repository. Skriv ejer/repo.';

  @override
  String get githubRepositoryLabel => 'Repository';

  @override
  String get githubRepositorySectionDescription =>
      'Det repository, som kategoriens opgaver arbejder i. Når du knytter en pull request til en af dem, kan du vælge blandt dette repositorys åbne pull requests.';

  @override
  String get githubRepositorySectionTitle => 'GitHub';

  @override
  String get githubReviewApproved => 'Godkendt';

  @override
  String get githubReviewChangesRequested => 'Ændringer anmodet';

  @override
  String get githubReviewPending => 'Review anmodet';

  @override
  String get githubSendFailed =>
      'Det kunne ikke sendes til dine andre enheder. Prøv igen.';

  @override
  String get githubSendToOtherDevices => 'Send til mine andre enheder';

  @override
  String get githubSentToOtherDevices =>
      'Sendt. Dine andre enheder henter det ved næste synkronisering.';

  @override
  String get githubStatusClosed => 'Lukket';

  @override
  String get githubStatusDraft => 'Kladde';

  @override
  String get githubStatusMerged => 'Flettet';

  @override
  String get githubStatusOpen => 'Åben';

  @override
  String get githubSummarize => 'Opsummér';

  @override
  String get githubSummarizeAgain => 'Opsummér igen';

  @override
  String get githubSummarizing => 'Skriver opsummeringen';

  @override
  String get githubSummaryAutomaticOff =>
      'Automatiske opsummeringer er slået fra for denne opgaves kategori. Tryk på Opsummér for at skrive en.';

  @override
  String get githubSummaryBusy =>
      'En opsummering er allerede ved at blive skrevet.';

  @override
  String get githubSummaryFailed =>
      'Opsummeringen kunne ikke skrives. Prøv igen.';

  @override
  String get githubSummaryHeading => 'Kort fortalt';

  @override
  String get githubSummaryNoModel =>
      'Der er ingen model sat op til denne opgaves agent, så intet kan skrive opsummeringen.';

  @override
  String get githubSummaryOnNextRefresh =>
      'En opsummering skrives, næste gang denne pull request opdateres, eller opsummer den nu.';

  @override
  String get githubTokenChecksCaveat =>
      'CI-checks i private repositories kan være ufuldstændige: GitHub giver ikke disse tokens adgang til check runs.';

  @override
  String get githubTokenHide => 'Skjul token';

  @override
  String get githubTokenIntro =>
      'Lotti læser de pull requests, du knytter til opgaver, med et skrivebeskyttet token fra din GitHub-konto. Opret det på GitHub – tilladelserne er allerede udfyldt. Vælg dine repositories, og indsæt tokenet her.';

  @override
  String get githubTokenLabel => 'Personligt adgangstoken';

  @override
  String get githubTokenPrivacy =>
      'Tokenet synkroniseres end-to-end-krypteret til dine andre enheder. Lotti bruger det kun til forespørgsler til api.github.com.';

  @override
  String get githubTokenShow => 'Vis token';

  @override
  String get githubTrackPullRequests => 'Sporing af pull requests';

  @override
  String get githubTrackPullRequestsHint =>
      'Tilføjer en sektion til de pull requests, der løser denne opgave.';

  @override
  String get githubUnlinkPullRequest => 'Fjern pull request';

  @override
  String get goalAddMenuTitle => 'Føj til dette mål';

  @override
  String get goalAddWriteCheckIn => 'Skriv en check-in';

  @override
  String get goalAssessmentHistoryTitle => 'Daglige refleksioner';

  @override
  String get goalAssessmentImproving => 'Bedring';

  @override
  String get goalAssessmentMeasuredReadOnly =>
      'Målt af Lotti - denne del kan ikke redigeres.';

  @override
  String get goalAssessmentMeasuredTitle => 'Hvad Lotti målte';

  @override
  String get goalAssessmentMet => 'Opfyldt';

  @override
  String get goalAssessmentMissed => 'Ikke opfyldt';

  @override
  String get goalAssessmentMixed => 'Blandet';

  @override
  String get goalAssessmentNote => 'Bemærk (valgfrit)';

  @override
  String get goalAssessmentPerDimension =>
      'Bedøm individuelle dimensioner (valgfrit)';

  @override
  String get goalAssessmentRecorded => 'Optaget';

  @override
  String goalAssessmentRecordFor(String dayName) {
    return 'Rekord for $dayName';
  }

  @override
  String get goalAssessmentReflectToday => 'Reflekter over i dag';

  @override
  String goalAssessmentSpecVersion(int version) {
    return 'Mål v$version anvendt';
  }

  @override
  String goalAssessmentSuggestedProvenance(String agentName) {
    return 'Foreslået af $agentName, accepteret af dig';
  }

  @override
  String get goalAssessmentSuggestedProvenanceGeneric =>
      'Foreslået af din målagent, accepteret af dig';

  @override
  String get goalAssessmentSuggestionHint =>
      'Foreslået ud fra det målte — ret det, hvis du er uenig.';

  @override
  String get goalAssessmentUserProvenance => 'Bedømt af dig';

  @override
  String get goalAssessmentVerdictTitle => 'Hvordan gik dagen?';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent % af målet';
  }

  @override
  String goalBannerHiddenFromBar(String countdown) {
    return 'Skjult fra bannerlinjen · tilbage om $countdown';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Målbanner for $goalTitle';
  }

  @override
  String goalBufferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dages buffer',
      one: '1 dags buffer',
      zero: 'Buffer slutter i dag',
    );
    return '$_temp0';
  }

  @override
  String get goalCharterAdd => 'Skriv om dette mål';

  @override
  String get goalCharterHint =>
      'Hvad er dette mål til, hvad betyder noget for dig, og hvordan skal din coach arbejde med dig? For eksempel: stil mig ét guidet spørgsmål hver morgen.';

  @override
  String get goalCharterOverBudget =>
      'Din coach kan kun læse den første del af dette. Forkort eller saml notater, så det hele bliver læst.';

  @override
  String get goalCharterRecord => 'Tal om dette mål';

  @override
  String get goalCharterRecordingKept =>
      'Det kunne ikke føjes til dette mål. Din optagelse er gemt i logbogen.';

  @override
  String get goalCharterSaveFailed => 'Det blev ikke gemt. Prøv igen.';

  @override
  String get goalCharterTitle => 'Om dette mål';

  @override
  String get goalChartSevenDayAverage => '7-dages gennemsnit';

  @override
  String get goalChartStepsDaily => 'Skridt';

  @override
  String get goalChartStepsPerDay => 'Skridt pr. dag';

  @override
  String goalChatEmpty(String agentName) {
    return 'Start en samtale med $agentName.';
  }

  @override
  String get goalChatFailed => 'Det blev ikke sendt.';

  @override
  String get goalChatHistoryError => 'Samtalen kunne ikke indlæses lige nu.';

  @override
  String goalChatMessageFooter(Object author, Object time) {
    return '$author · $time';
  }

  @override
  String goalChatMessageSemantics(String author, String time, String message) {
    return '$author, $time: $message';
  }

  @override
  String get goalChatPageTitle => 'Samtale';

  @override
  String goalChatPlaceholder(String agentName) {
    return 'Tal med $agentName…';
  }

  @override
  String goalChatResponding(String agentName) {
    return '$agentName svarer…';
  }

  @override
  String goalChatTalkTo(String agentName) {
    return 'Tal med $agentName';
  }

  @override
  String get goalChatTalkToAgent => 'Tal med agenten';

  @override
  String get goalChatTalkToCoach => 'Tal med din coach';

  @override
  String get goalChatYou => 'Dig';

  @override
  String get goalCheckInAddTime => 'Tilføj tid';

  @override
  String get goalCheckInAddVoiceNote => 'Tilføj en stemmenote';

  @override
  String get goalCheckInClose => 'Luk';

  @override
  String get goalCheckInDayAction => 'Flyt optagelse';

  @override
  String get goalCheckInDayChange => 'Skift den dag, dette check-in handler om';

  @override
  String get goalCheckInDayRecorded => 'Dagen for optagelsen';

  @override
  String get goalCheckInDayTitle => 'Hvilken dag?';

  @override
  String goalCheckInDimensionsRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dimensioner vurderet',
      one: '1 dimension vurderet',
    );
    return '$_temp0';
  }

  @override
  String get goalCheckInDiscardDraft => 'Kassér kladde';

  @override
  String get goalCheckInDraftLocal =>
      'Når du lukker, gemmes kladden på denne enhed.';

  @override
  String get goalCheckInDraftRestored => 'Kladde gendannet';

  @override
  String get goalCheckInHideTimer => 'Skjul timer';

  @override
  String get goalCheckInKindNote => 'Note';

  @override
  String get goalCheckInKindReflection => 'Daglig refleksion';

  @override
  String get goalCheckInKindVoice => 'Stemme-check-in';

  @override
  String goalCheckInMinutes(int count) {
    return '$count min';
  }

  @override
  String get goalCheckInNoteKeptSeparate =>
      'Holdes adskilt fra din skrevne note';

  @override
  String goalCheckInRecordedOn(String date, String time) {
    return 'Optaget $date, $time';
  }

  @override
  String get goalCheckInRecorderBusyBody =>
      'Stop den her, så gemmes den der, hvor den blev startet. Derefter kan du tale.';

  @override
  String get goalCheckInSave => 'Gem check-in';

  @override
  String get goalCheckInsEmptyInvitation =>
      'Fortæl din coach, hvad der faktisk sker — tredive sekunder, med dine egne ord, når det er værd at sige.';

  @override
  String get goalCheckInSessionEdit => 'Rediger tid';

  @override
  String get goalCheckInSessionPause => 'Pause';

  @override
  String goalCheckInSessionPaused(String elapsed) {
    return 'Sat på pause · $elapsed';
  }

  @override
  String get goalCheckInSessionResume => 'Fortsæt';

  @override
  String goalCheckInSessionRunning(String elapsed) {
    return 'Reflekterer · $elapsed';
  }

  @override
  String get goalCheckInShowTimer => 'Vis timer';

  @override
  String get goalCheckInsLoadFailed => 'Dine check-ins blev ikke indlæst.';

  @override
  String get goalCheckInsSeeAll => 'Se alle check-ins';

  @override
  String get goalCheckInsTitle => 'Check-ins';

  @override
  String goalCheckInsTitleWithCount(int count) {
    return 'Check-ins · $count';
  }

  @override
  String get goalCheckInStopRunning => 'Stop den optagelse';

  @override
  String get goalCheckInTimeQuickPickHint =>
      'Hvor lang tid tog denne check-in?';

  @override
  String goalCheckInTimeSemanticsLabel(String label) {
    return 'Brugt tid: $label';
  }

  @override
  String get goalCheckInTimeSpentTitle => 'Brugt tid';

  @override
  String goalCheckInTimeSpentValue(String label) {
    return 'Brugt tid · $label';
  }

  @override
  String get goalCheckInTranscriptionOff =>
      'Automatiske opdateringer er slået fra for dette mål, så dit tjek-ind blev ikke transskriberet. Tryk på Prøv igen for at transskribere det nu.';

  @override
  String get goalCheckInUnderAMinute => '< 1 min';

  @override
  String get goalCheckInWritePlaceholder => 'Hvad sker der?';

  @override
  String goalCoachBehind(String title, int done, int target) {
    return '$title er bagud: $done af $target.';
  }

  @override
  String goalCoachNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mål har brug for dig i dag.',
      one: 'Ét mål har brug for dig i dag.',
    );
    return '$_temp0';
  }

  @override
  String get goalCoachNothingToday => 'Intet har brug for dig i dag.';

  @override
  String get goalCoachPlayAloud => 'Afspil højt';

  @override
  String get goalCoachTitle => 'Din coach';

  @override
  String get goalCoachTodayDone => 'Så er i dag klaret.';

  @override
  String get goalCoarseHealthBehind => 'Bagud';

  @override
  String get goalCoarseHealthNotEnoughData => 'For få data';

  @override
  String get goalCompositeLastSevenDays => 'Seneste 7 dage';

  @override
  String goalCompositeProgressSummary(
    int metCount,
    int dimensionCount,
    int requiredCount,
  ) {
    return 'I går: $metCount af $dimensionCount dimensioner · $requiredCount kræves.';
  }

  @override
  String get goalCompositeProgressTitle => 'Hele målet';

  @override
  String get goalCreateFailed => 'Målet kunne ikke gemmes — prøv igen.';

  @override
  String get goalCreateHabitCountLabel => 'Gange pr. 7 dage (hver vane)';

  @override
  String get goalCreateHabitCountRange => 'Antallet skal være mellem 1 og 7.';

  @override
  String get goalCreateHabitsLabel => 'Vaner at følge';

  @override
  String get goalCreateHabitsLoadFailed =>
      'Kunne ikke indlæse dine vaner lige nu — prøv igen om lidt.';

  @override
  String get goalCreateNameLabel => 'Navn';

  @override
  String get goalCreateSaveButton => 'Opret mål';

  @override
  String get goalCreateStatementLabel => 'Målsætning';

  @override
  String get goalCreateStepsTargetLabel => 'Gennemsnitlige skridt pr. dag';

  @override
  String get goalCreateTypeHabits => 'Vanerutine';

  @override
  String get goalCreateTypeSteps => 'Daglige skridt (rullende uge)';

  @override
  String get goalCreateValidationMissing =>
      'Giv målet et navn og mindst ét kriterium.';

  @override
  String goalDayCheckInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
    );
    return '$_temp0';
  }

  @override
  String goalDaysActionsSummary(int met, int total) {
    return 'I går: $met af $total gjort.';
  }

  @override
  String goalDaysToRecover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vellykkede dage kræves for at komme på ret køl',
      one: '1 vellykket dag kræves for at komme på ret køl',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteConfirmButton => 'Slet mål';

  @override
  String get goalDeleteDialogContent =>
      'Dette fjerner målet og dets coach fra din liste på alle enheder. Det kan ikke fortrydes.';

  @override
  String get goalDeleteDialogTitle => 'Slet dette mål?';

  @override
  String get goalDeleteMenuItem => 'Slet mål';

  @override
  String goalDetailAlsoInGoal(String goals) {
    return 'Også i $goals';
  }

  @override
  String get goalDetailCompletionRateTitle => 'Målets gennemførelsesrate';

  @override
  String get goalDetailGoalDaysTitle => 'Måldage';

  @override
  String get goalDetailHealthUnavailable =>
      'Kunne ikke indlæse dette måls tilstand lige nu.';

  @override
  String get goalDetailNoReport =>
      'Ingen rapport endnu. Din coach skriver en efter den første ændring, der betyder noget.';

  @override
  String get goalDetailNotFound => 'Dette mål findes ikke længere.';

  @override
  String goalDetailReadAsOf(String ago) {
    return 'opdateret $ago';
  }

  @override
  String get goalDetailSayingTitle => 'Det siger din agent';

  @override
  String get goalDetailSignalsTitle => 'Målt';

  @override
  String get goalDetailStatementLabel => 'Dit mål';

  @override
  String get goalDetailThisWeekTitle => 'Denne uge';

  @override
  String get goalDetailTimelineTitle => 'Interaktioner';

  @override
  String get goalDetailUpdateFailed => 'Seneste opdatering mislykkedes';

  @override
  String goalDetailUpdateFailedWithReason(String reason) {
    return 'Seneste opdatering mislykkedes — $reason';
  }

  @override
  String get goalDetailWatchingSignals =>
      'Din coach ser kun det, der står her.';

  @override
  String get goalDetailWatchingTitle => 'Følger';

  @override
  String get goalDimensionCategoryTimeSource => 'Sporet kategoritid';

  @override
  String get goalDimensionCheckInTimeSource => 'Tid brugt på check-ins';

  @override
  String goalDimensionHabitReading(int currentCount, int targetCount) {
    return '$currentCount af $targetCount dette vindue';
  }

  @override
  String goalDimensionHabitReadingOverTarget(
    int currentCount,
    int targetCount,
  ) {
    return '$currentCount dette vindue · mål $targetCount';
  }

  @override
  String goalDimensionHabitReadingOverTargetWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount · mål $targetCount · $window';
  }

  @override
  String goalDimensionHabitReadingWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount af $targetCount · $window';
  }

  @override
  String get goalDimensionHabitSource => 'Afslutning af vaner';

  @override
  String get goalDimensionHealthSource => 'Sundhedsdata';

  @override
  String get goalDimensionLabelTimeSource => 'Sporet tid efter etiket';

  @override
  String get goalDimensionMeasurableSource => 'Dine målbare';

  @override
  String goalDimensionMetricReading(String currentValue, String targetValue) {
    return '$currentValue af $targetValue';
  }

  @override
  String goalDimensionMetricReadingWithUnit(
    String currentValue,
    String targetValue,
    String unitName,
  ) {
    return '$currentValue af $targetValue $unitName';
  }

  @override
  String get goalDimensionNeedsAttentionStatus => 'Har brug for opmærksomhed';

  @override
  String get goalDimensionNoDataNote =>
      'Der er ikke nok data til at bedømme denne dimension endnu.';

  @override
  String get goalDimensionOnTargetTodayStatus => 'På målet i dag';

  @override
  String get goalDimensionOnTrackStatus => 'På sporet';

  @override
  String get goalDimensionRecordedByAgent =>
      'Sagt af dig og optaget efter din godkendelse.';

  @override
  String goalDimensionRecordedByAgentDetails(
    String agentName,
    String recordedAt,
  ) {
    return 'Sagt af dig, optaget af $agentName, $recordedAt';
  }

  @override
  String goalDimensionRollingAverageRow(String name) {
    return '$name · 7-dages gennemsnit';
  }

  @override
  String goalDominantIssueBadge(Object dimensionName) {
    return '$dimensionName har brug for opmærksomhed';
  }

  @override
  String get goalEarlierDayAction => 'Tidligere dag';

  @override
  String goalEarlierDayMarked(String day) {
    return 'Markeret som gjort for $day';
  }

  @override
  String get goalEarlierDaysTitle => 'Markér en tidligere dag som gjort';

  @override
  String get goalFormAddDimension => 'Tilføj dimension';

  @override
  String get goalFormAddSignal => 'Tilføj noget at følge';

  @override
  String get goalFormBloodPressureSource =>
      'Systolisk og diastolisk · mmHg · 7-dages gennemsnit';

  @override
  String get goalFormBriefingLanguageAutomatic => 'Automatisk';

  @override
  String goalFormBriefingLanguageAutomaticNamed(String language) {
    return 'Automatisk · $language';
  }

  @override
  String get goalFormBriefingLanguageHelper =>
      'Sproget, jeg skriver dine briefinger på. Automatisk følger din dagbog.';

  @override
  String get goalFormBriefingLanguageLabel => 'Sprog for briefinger';

  @override
  String goalFormBriefingLanguageSuggestion(String language) {
    return 'Din dagbog er nu på $language.';
  }

  @override
  String goalFormBriefingLanguageUse(String language) {
    return 'Brug $language';
  }

  @override
  String goalFormCalendarWeekNote(String habits) {
    return 'Tælles mandag til søndag: $habits.';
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
        '1': 'time',
        'other': 'timer',
      },
    );
    return '$categoryName: $direction $target $_temp0 pr. rullende 7 dage';
  }

  @override
  String get goalFormCategoryTimeSource =>
      'Registreret tid · timer pr. rullende 7 dage';

  @override
  String get goalFormCategoryTimeTarget => 'Timer pr. rullende 7 dage';

  @override
  String get goalFormCheckInMinutesPerDay => 'Minutter om dagen';

  @override
  String get goalFormCheckInMinutesPerWeek => 'Minutter om ugen';

  @override
  String get goalFormCheckInsAreSubstanceSubtitle =>
      'Ikke kun på, om du har tjekket ind.';

  @override
  String get goalFormCheckInsAreSubstanceTitle =>
      'Jeg svarer på det, du fortæller mig';

  @override
  String goalFormCheckInTimeCadence(num minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min check-ins om dagen';
  }

  @override
  String get goalFormCheckInTimeSignal =>
      'minutter brugt på check-ins om dette mål';

  @override
  String get goalFormCheckInTimeTitle => 'Tid til check-in';

  @override
  String get goalFormChooseHabit => 'Vælg en eksisterende vane';

  @override
  String get goalFormCompositeAll => 'Alle dimensioner';

  @override
  String get goalFormCompositeAllHint =>
      'Strengst - hver dimension skal opfyldes.';

  @override
  String get goalFormCompositeAny => 'Enhver dimension';

  @override
  String get goalFormCompositeAnyHint => 'Løst — én opfyldt dimension er nok.';

  @override
  String goalFormCompositeAtLeast(int requiredCount, int dimensionCount) {
    return 'Mindst $requiredCount af $dimensionCount';
  }

  @override
  String get goalFormCompositeAtLeastHint =>
      'Vælg hvor mange dimensioner der skal opfyldes.';

  @override
  String get goalFormCompositeRule => 'Hvordan dette mål hænger sammen';

  @override
  String get goalFormConfirmTitle => 'Mød din coach';

  @override
  String get goalFormContinue => 'Fortsæt';

  @override
  String get goalFormCostHonesty =>
      'Bruger din valgte AI-udbyder. Du kan altid se, hvad det har kostet, på siden for dette mål.';

  @override
  String get goalFormDecreaseTarget => 'Sænk ugemålet';

  @override
  String get goalFormDefaultPersonaName => 'Juno';

  @override
  String get goalFormDiastolicTarget => 'Diastolisk (mmHg)';

  @override
  String get goalFormDirectionAtLeast => 'Mindst';

  @override
  String get goalFormDirectionAtMost => 'Højst';

  @override
  String get goalFormDiscardChangesMessage =>
      'Kassér dine ændringer af dette mål? Den gemte version forbliver som den er.';

  @override
  String get goalFormEditTitle => 'Rediger mål';

  @override
  String goalFormEditVersion(int version) {
    return 'Dette starter version $version. Din historik bevares.';
  }

  @override
  String get goalFormExampleGym => 'træn to gange om ugen';

  @override
  String get goalFormExampleHealth => 'holde mit blodtryk under kontrol';

  @override
  String get goalFormExampleRead => 'læs før sengetid';

  @override
  String get goalFormExampleWalk => 'gå mere';

  @override
  String get goalFormFooter =>
      'Du kan når som helst omdøbe, justere, sætte på pause eller slette dette mål.';

  @override
  String get goalFormGenericIntentionWords =>
      'og,konsekvent,dagligt,daglig,dag,dage,hver,hvert,mål,vane,måned,månedlig,måneder,per,regelmæssig,rutine,tid,gang,gange,uge,ugentlig,uger,år,årlig';

  @override
  String get goalFormGoalNameLabel => 'Målets navn';

  @override
  String get goalFormGoalSectionTitle => 'Dit mål';

  @override
  String goalFormHabitCadence(String habit, int count) {
    return '$habit ($count af de sidste 7 dage)';
  }

  @override
  String get goalFormHabitSignal => 'tæller, når du krydser vanen af';

  @override
  String get goalFormHealthBloodPressureDiastolic => 'Diastolisk blodtryk';

  @override
  String get goalFormHealthBloodPressureSystolic => 'Systolisk blodtryk';

  @override
  String goalFormHealthCadence(
    String healthName,
    String direction,
    String target,
    String unitName,
  ) {
    return '$healthName: 7-dages gennemsnit $direction $target $unitName';
  }

  @override
  String get goalFormHealthData => 'Sundhedsdata';

  @override
  String get goalFormHealthReadingsSignal => 'bruger dine målte værdier';

  @override
  String goalFormHealthSource(String unitName) {
    return 'Sundhedsdata · $unitName · 7-dages gennemsnit';
  }

  @override
  String goalFormHealthTarget(String unitName) {
    return 'Mål ($unitName)';
  }

  @override
  String get goalFormHealthWeight => 'Vægt';

  @override
  String get goalFormIncreaseTarget => 'Hæv ugemålet';

  @override
  String get goalFormIntentionHelper =>
      'Sig det på din måde — sådan vil din coach tale om det.';

  @override
  String get goalFormIntentionHint =>
      'Træn to gange om ugen, og hold fast i mine morgenøvelser.';

  @override
  String get goalFormIntentionPrompt => 'Hvad vil du arbejde hen imod?';

  @override
  String goalFormLabelTimeCadence(
    String labelName,
    String direction,
    String target,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      target,
      {
        '1': 'time',
        'other': 'timer',
      },
    );
    return '$labelName: $direction $target $_temp0 pr. dag';
  }

  @override
  String get goalFormLabelTimeSource =>
      'Registreret tid med denne etiket · timer pr. dag';

  @override
  String get goalFormLabelTimeTarget => 'Timer pr. dag';

  @override
  String get goalFormMappingIntro =>
      'Vælg, hvad der tæller, og angiv de værdier, der passer til dit mål.';

  @override
  String get goalFormMappingTitle => 'Her er det, jeg kan følge';

  @override
  String goalFormMeasurableCadence(String measurableName, String target) {
    return '$measurableName: $target pr. rullende uge';
  }

  @override
  String goalFormMeasurableSource(String unitName) {
    return 'Din målbare · $unitName';
  }

  @override
  String get goalFormMeasurementVerbs =>
      'måle,måler,målt,måling,registrere,registrerer,registreret,registrering,notere,noterer,noteret,notat,tjekke,tjekker,tjekket,følge,følger,fulgt,overvåge,overvåger,overvåget';

  @override
  String get goalFormNoHabits => 'Der er endnu ingen aktive vaner.';

  @override
  String get goalFormOpenHabits => 'Opret en vane først';

  @override
  String get goalFormPersonaLabel => 'Coachens navn';

  @override
  String get goalFormPreservedCriteriaSummary =>
      'Det, der følges, og tidsplanen bevares uændret.';

  @override
  String goalFormProgress(int step, int total) {
    return 'Trin $step af $total';
  }

  @override
  String get goalFormRefusalBody =>
      'Tilføj noget at følge: en vane, en måling eller tid brugt på check-in.';

  @override
  String get goalFormRefusalTitle => 'Hvordan vil du følge med?';

  @override
  String goalFormRestatement(String signals) {
    return 'Jeg følger $signals.';
  }

  @override
  String get goalFormRollingNote =>
      'Ugemål tæller i dag og de foregående 6 dage.';

  @override
  String get goalFormRollingNoteOthers =>
      'Andre ugemål tæller i dag og de foregående 6 dage.';

  @override
  String get goalFormSaveChanges => 'Gem ny version';

  @override
  String get goalFormStatementInWordsLabel => 'Med dine ord';

  @override
  String get goalFormStatementLabel => 'Dit mål, med dine ord';

  @override
  String goalFormStepsCadence(String target) {
    return 'i gennemsnit $target skridt om dagen over 7 dage';
  }

  @override
  String get goalFormStepsDailyTarget => 'Dagligt mål';

  @override
  String get goalFormStepsSignal => 'automatisk skridttælling';

  @override
  String get goalFormSuggestedSignals => 'Foreslåede';

  @override
  String get goalFormSystolicTarget => 'Systolisk (mmHg)';

  @override
  String get goalFormUnsupportedCriteria =>
      'Dette mål bruger en kobling, som editoren ikke sikkert kan ændre. Du kan stadig omdøbe målet, intentionen og coachen.';

  @override
  String get goalFormValidationIdentity => 'Giv målet og agenten et navn.';

  @override
  String get goalFormValidationIntention =>
      'Beskriv først, hvad du vil arbejde hen imod.';

  @override
  String get goalFormValidationMapping =>
      'Vælg mindst én ting, som din coach faktisk kan se.';

  @override
  String get goalFormValidationPersona => 'Giv din coach et navn.';

  @override
  String get goalFormValidationTarget => 'Angiv et mål for at fortsætte.';

  @override
  String get goalFormValidationTitle => 'Giv dit mål et navn.';

  @override
  String goalFormWeeklyTarget(int count) {
    return '$count×/uge';
  }

  @override
  String get goalFormYourMeasurables => 'Dine målbare';

  @override
  String get goalHabitAdd => 'Tilføj en vane';

  @override
  String get goalHabitCheckOffAction => 'Markér som gjort';

  @override
  String goalHabitCheckOffSuggestion(String dimension) {
    return '$dimension registreret i dag — vil du markere vanen som gjort?';
  }

  @override
  String get goalHabitChecksOff => 'Krydses af ud fra';

  @override
  String get goalHabitDays => 'Dage allerede udført';

  @override
  String goalHabitDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dage allerede udført',
      one: '1 dag allerede udført',
    );
    return '$_temp0';
  }

  @override
  String get goalHabitDaysEarlier => 'Vis tidligere dage';

  @override
  String get goalHabitDaysHelp =>
      'Tryk på en dag for at tilføje eller fjerne den. Dage, du allerede har registreret, ændres ikke.';

  @override
  String goalHabitDaysSaid(String words) {
    return 'Udledt af “$words”. Tjek det gerne.';
  }

  @override
  String goalHabitDoneProposalSummary(String title, String day) {
    return 'Markér som gjort: $title, $day';
  }

  @override
  String get goalHabitEveryDay => 'Hver dag';

  @override
  String get goalHabitExisting => 'Findes allerede i dine vaner';

  @override
  String get goalHabitMakeNew => 'Opret en ny vane';

  @override
  String goalHabitMatchDone(int count) {
    return 'Udført $count af de sidste 28 dage';
  }

  @override
  String goalHabitMayBe(String name) {
    return 'Måske har du den allerede: $name';
  }

  @override
  String get goalHabitMayExist => 'Måske har du den allerede';

  @override
  String get goalHabitName => 'Det gør du';

  @override
  String get goalHabitPickSignals => 'Vælg målinger';

  @override
  String get goalHabitReview => 'Tjek og ret';

  @override
  String get goalHabitTitle => 'Vane';

  @override
  String get goalHealthTrendDown => 'Falder';

  @override
  String get goalHealthTrendFlat => 'Holder stabilt';

  @override
  String get goalHealthTrendUp => 'Stiger';

  @override
  String goalHomeCatchUp(String name) {
    return 'Indhent i dag: $name';
  }

  @override
  String goalHomeCountDays(int done, int target, int days) {
    return '$done af $target på $days dage';
  }

  @override
  String goalHomeCountMonth(int done, int target) {
    return '$done af $target i denne måned';
  }

  @override
  String goalHomeCountWeek(int done, int target) {
    return '$done af $target i denne uge';
  }

  @override
  String get goalHomeGroupAnyDay => 'En hvilken som helst dag i denne uge';

  @override
  String get goalHomeGroupNotToday => 'Ikke i dag';

  @override
  String goalHomeMarkedDone(String name) {
    return 'Markeret som gjort: $name';
  }

  @override
  String goalHomeNextStepOn(String day, String title) {
    return '$day: $title';
  }

  @override
  String goalHomeNextStepSince(String day, String title) {
    return 'Siden $day, næste skridt: $title';
  }

  @override
  String goalHomeNextStepToday(String title) {
    return 'I dag, næste skridt: $title';
  }

  @override
  String goalHomeTodayItem(String name) {
    return 'I dag: $name';
  }

  @override
  String goalHomeToLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I dag: $count vaner at registrere',
      one: 'I dag: 1 vane at registrere',
    );
    return '$_temp0';
  }

  @override
  String goalHomeToLogAnyDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vaner at registrere',
      one: '1 vane at registrere',
    );
    return '$_temp0';
  }

  @override
  String get goalLogTodayLinkedHint => 'Opdateres fra sin tilknyttede kilde';

  @override
  String get goalLogTodayTitle => 'Registrér i dag';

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
        'missing': '$date: ingen værdi; mål $target',
        'met': '$date: $value; mål $target; nået',
        'other': '$date: $value; mål $target; ikke nået',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalMetricLegendOffTarget => 'Under målet';

  @override
  String get goalMetricLegendOnTarget => 'På målet';

  @override
  String get goalNextStepAdd => 'Tilføj næste skridt';

  @override
  String get goalNextStepAddFailed => 'Næste skridt kunne ikke tilføjes.';

  @override
  String get goalNextStepAllDone =>
      'Alle skridt indtil nu er klaret. Hvad kommer så?';

  @override
  String goalNextStepDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klaret',
      one: '1 klaret',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepDue(String date) {
    return 'Senest $date';
  }

  @override
  String goalNextStepMoreOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mere tilbage',
      one: '1 mere tilbage',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepProposalSummary(String title) {
    return 'Næste skridt: $title';
  }

  @override
  String get goalNextStepTitle => 'Næste skridt';

  @override
  String get goalNextStepUntitled => 'Opgave uden titel';

  @override
  String get goalNudgeStatusDismissed => 'Afvist';

  @override
  String get goalNudgeStatusExpired => 'Udløbet';

  @override
  String get goalNudgeStatusRetired => 'Trukket tilbage';

  @override
  String get goalNudgeStatusSuperseded => 'Erstattet';

  @override
  String get goalOffTrackNotificationBody =>
      'Et godt tidspunkt at komme tilbage på sporet.';

  @override
  String goalOffTrackNotificationTitle(String goal) {
    return '$goal er bagud';
  }

  @override
  String get goalPageLoadFailed => 'Siden for dette mål blev ikke indlæst.';

  @override
  String goalPanelAddTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Føj til i dag',
        'yesterday': 'Føj til i går',
        'other': 'Føj til $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelAlreadyCounted => 'Tæller allerede';

  @override
  String goalPanelAnotherFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Endnu en optagelse for i dag',
        'yesterday': 'Endnu en optagelse for i går',
        'other': 'Endnu en optagelse for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelConfirmFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Bekræft for i dag',
        'yesterday': 'Bekræft for i går',
        'other': 'Bekræft for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCounted => 'Tæller';

  @override
  String goalPanelCountedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Tæller for i dag',
        'yesterday': 'Tæller for i går',
        'other': 'Tæller for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCountedWithout => 'Markeret som udført uden check-in.';

  @override
  String goalPanelDiscardBody(String length) {
    return '$length optaget. Det kan ikke hentes tilbage.';
  }

  @override
  String get goalPanelDontCount => 'Tæl ikke med';

  @override
  String get goalPanelFullRecording => 'Hele optagelsen';

  @override
  String get goalPanelHereNow => 'Optagelsen er her nu';

  @override
  String get goalPanelKeep => 'Behold den';

  @override
  String goalPanelLastDays(int done, int days) {
    return '$done af de seneste $days dage';
  }

  @override
  String get goalPanelListen => 'Lyt';

  @override
  String get goalPanelMoveAfterStop => 'Du kan flytte den, når du har stoppet.';

  @override
  String get goalPanelMoveCounted =>
      'Intet bliver erstattet. Den tæller for den dag, du vælger.';

  @override
  String goalPanelMoveTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Flyt til i dag',
        'yesterday': 'Flyt til i går',
        'other': 'Flyt til $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelMoveWaiting =>
      'Intet bliver erstattet. Du bekræfter bagefter.';

  @override
  String get goalPanelNothingYet => 'Intet endnu';

  @override
  String get goalPanelOpenNote => 'Åbn note';

  @override
  String get goalPanelOwnWords => 'Med dine ord';

  @override
  String goalPanelPausedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Pause i optagelsen for i dag',
        'yesterday': 'Pause i optagelsen for i går',
        'other': 'Pause i optagelsen for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Optag for i dag',
        'yesterday': 'Optag for i går',
        'other': 'Optag for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Optager for i dag',
        'yesterday': 'Optager for i går',
        'other': 'Optager for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingWaiting(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Gennemgå optagelsen for i dag',
        'yesterday': 'Gennemgå optagelsen for i går',
        'other': 'Gennemgå optagelsen for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelSavedAdd => 'Gemt, men ikke tilføjet endnu.';

  @override
  String get goalPanelSavedConfirm => 'Gemt. Bekræft, så den tæller.';

  @override
  String goalPanelSavedConfirmFirst(int count) {
    return 'Gemt. 1 af $count skal bekræftes.';
  }

  @override
  String get goalPanelSummary => 'Resumé';

  @override
  String get goalPanelSummaryComing => 'Med dine ord. Et resumé er på vej.';

  @override
  String goalPatternBusiestHour(String hour) {
    return 'De fleste sessioner starter omkring $hour:00. Åben indsigt for dybere analyse.';
  }

  @override
  String get goalPatternTitle => 'Timing mønster';

  @override
  String get goalPendingProposalBadge => 'Forslag afventer';

  @override
  String get goalPickerSearchHint => 'Søg i mål';

  @override
  String get goalProgressAgesOut => 'udløber i aften';

  @override
  String goalProgressCompactSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vellykkede dage i de seneste syv dage',
      one: '1 vellykket dag i de seneste syv dage',
      zero: 'Ingen vellykkede dage i de seneste syv dage',
    );
    return '$_temp0';
  }

  @override
  String get goalProgressDone => 'gjort · mål nået';

  @override
  String get goalProgressHabitDayNoEntry => 'Ingen registrering';

  @override
  String goalProgressHabitDaySemantics(String date, String outcome) {
    return '$date: $outcome';
  }

  @override
  String goalProgressHabitTarget(int count) {
    return '$count× pr. 7 dage';
  }

  @override
  String goalProgressHabitTargetWindow(int count, String window) {
    return '$count× · $window';
  }

  @override
  String get goalProgressPartial => 'gjort · mål endnu ikke nået';

  @override
  String get goalProgressStripLoading => 'Daglig oversigt indlæses stadig';

  @override
  String get goalProgressToday => 'i dag';

  @override
  String get goalPromiseAdd => 'Tilføj et løfte';

  @override
  String get goalPromiseEdit => 'Ændr dit løfte';

  @override
  String get goalPromiseKeep => 'Jeg holdt det i dag';

  @override
  String goalPromiseKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Holdt $count gange i denne uge',
      one: 'Holdt én gang i denne uge',
    );
    return '$_temp0';
  }

  @override
  String get goalPromiseKeptToday => 'Holdt i dag';

  @override
  String get goalPromiseThenHint => 'Jeg tager skoene på og går i ti minutter';

  @override
  String get goalPromiseThenLabel => 'Hvad jeg gør så';

  @override
  String get goalPromiseTitle => 'Dit løfte';

  @override
  String get goalPromiseWhenHint =>
      'Når jeg har lyst til at springe en løbetur over';

  @override
  String get goalPromiseWhenLabel => 'Når det bliver svært';

  @override
  String get goalQuestionBannerCta => 'Svar i chatten';

  @override
  String get goalQuestionBannerHeadline => 'Din coach har et spørgsmål';

  @override
  String get goalQuestionDismiss => 'Luk spørgsmålet';

  @override
  String get goalReadingAboveTarget => 'Over målet';

  @override
  String goalReadingAboveTargetNamed(String name) {
    return '$name: over målet';
  }

  @override
  String goalReadingAverage(String average, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dage',
      one: '1 dag',
    );
    return '$average i gennemsnit fra $_temp0 med målinger. Mål: $target.';
  }

  @override
  String get goalReadingBelowTarget => 'Under målet';

  @override
  String goalReadingBelowTargetNamed(String name) {
    return '$name: under målet';
  }

  @override
  String goalReadingFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dage',
      one: '1 dag',
    );
    return 'Indtil nu $_temp0 med målinger. Målinger på et par dage mere giver et rimeligt gennemsnit.';
  }

  @override
  String goalReadingFewNamed(String name) {
    return '$name: for få målinger';
  }

  @override
  String goalReadingNone(String date) {
    return 'Ingen måling for nylig. Den seneste er fra $date.';
  }

  @override
  String get goalReadingOnTarget => 'På målet';

  @override
  String get goalRecordOfferConflict =>
      'Du har allerede logget dette målbare på en af ​​disse dage. Spørg, hvad der skal opbevares, før du optager noget.';

  @override
  String get goalRecordOfferDeselectRow => 'Fravælg række';

  @override
  String get goalRecordOfferDismiss => 'Afvis';

  @override
  String get goalRecordOfferEstimatedSplit =>
      'Estimeret opdeling - rediger om nødvendigt';

  @override
  String get goalRecordOfferIntro =>
      'Jeg fandt en mængde i det du sagde. Tjek værdierne, før der registreres noget.';

  @override
  String get goalRecordOfferInvalidValue => 'Indtast en værdi større end nul.';

  @override
  String get goalRecordOfferNothingSelected =>
      'Vælg mindst én række at optage.';

  @override
  String goalRecordOfferOverline(String agentName, String measurableName) {
    return '$agentName tilbyder · registrer i $measurableName';
  }

  @override
  String goalRecordOfferProvenance(String agentName) {
    return 'Sagt af dig, optaget af $agentName';
  }

  @override
  String goalRecordOfferReceipt(int entryCount, String agentName) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount poster',
      one: '1 post',
    );
    return 'Optaget · $_temp0 · sagt af dig, optaget af $agentName';
  }

  @override
  String goalRecordOfferRecordMany(int entryCount) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount poster',
      one: '1 post',
    );
    return 'Registrer $_temp0';
  }

  @override
  String get goalRecordOfferRecordOne => 'Registrer post';

  @override
  String get goalRecordOfferSelectRow => 'Vælg række';

  @override
  String goalReliabilityWeeks(int achieved) {
    return '$achieved / 6 uger';
  }

  @override
  String goalReportReflectionAnswers(String dates) {
    return 'Om dine check-ins fra $dates';
  }

  @override
  String get goalReportSectionChange => 'Seneste ændring';

  @override
  String get goalReportSectionCoverage => 'Datadækning';

  @override
  String get goalReportSectionNext => 'Hvad nu';

  @override
  String get goalReportSectionReflection => 'Fra dine check-ins';

  @override
  String get goalReportSectionStanding => 'Sådan står det';

  @override
  String get goalReportSectionWindow => 'Det bredere vindue';

  @override
  String goalSentTo(String provider) {
    return 'Sendes til $provider';
  }

  @override
  String get goalSetupAlsoRemember => 'Jeg husker også';

  @override
  String goalSetupAtLeast(String measure, String target) {
    return '$measure: mindst $target';
  }

  @override
  String goalSetupAtMost(String measure, String target) {
    return '$measure: højst $target';
  }

  @override
  String get goalSetupByHand => 'Udfyld det selv';

  @override
  String goalSetupCaption(int number) {
    return 'Nyt mål. Spørgsmål $number';
  }

  @override
  String get goalSetupCaptionProposal => 'Nyt mål. Sidste trin';

  @override
  String get goalSetupCaptionThinking => 'Nyt mål. Næsten færdig';

  @override
  String get goalSetupChangeAnswer => 'Ændr det forrige svar';

  @override
  String goalSetupChangePart(String label, String text) {
    return 'Ændr $label: $text';
  }

  @override
  String get goalSetupFailed =>
      'Jeg kunne ikke sætte det sammen lige nu. Dine svar er her stadig.';

  @override
  String get goalSetupFinish => 'Det var det hele';

  @override
  String get goalSetupHabits => 'Det vil du gøre';

  @override
  String get goalSetupHeardRight =>
      'Hørte jeg rigtigt? Ret ordene, hvis ikke, og send.';

  @override
  String get goalSetupLessOften => 'Sjældnere';

  @override
  String get goalSetupMakeHabit => 'Gør det til en vane';

  @override
  String get goalSetupMeasurablesHelp =>
      'Kun dem, du vælger, sendes, med navn og enhed. Dine registrerede værdier bliver her.';

  @override
  String get goalSetupMedicineCaution =>
      'Det handler om at ændre din medicin, så jeg har ikke taget det med i planen. Spørg din læge eller apoteket, før du ændrer noget.';

  @override
  String get goalSetupMoreOften => 'Oftere';

  @override
  String get goalSetupMySuggestion => 'Mit forslag';

  @override
  String get goalSetupNextThinking => 'Lad mig tænke over det næste spørgsmål.';

  @override
  String get goalSetupNoModel =>
      'Jeg skal bruge en model for at sætte dit mål sammen. Vælg en i Indstillinger, eller udfyld det selv.';

  @override
  String goalSetupNoTarget(String measure) {
    return '$measure: intet mål endnu';
  }

  @override
  String get goalSetupPartGoal => 'Mål';

  @override
  String get goalSetupPartsHint => 'Tryk på en del for at ændre den.';

  @override
  String get goalSetupPartWatch => 'Det holder vi øje med';

  @override
  String goalSetupProposalLine(String title) {
    return 'Det her er dit mål: $title. Skal vi begynde?';
  }

  @override
  String get goalSetupQuestionWant => 'Hvad ønsker du dig i år?';

  @override
  String get goalSetupQuestionWantHelp =>
      'Sig eller skriv det, som du ville sige det til en ven.';

  @override
  String goalSetupSaved(String answer) {
    return 'Noteret: $answer';
  }

  @override
  String get goalSetupSaveFailed => 'Det virkede ikke. Intet er gået tabt.';

  @override
  String get goalSetupShowMeasurables => 'Vis coachen mine målinger';

  @override
  String get goalSetupSkip => 'Spring spørgsmålet over';

  @override
  String get goalSetupSound => 'Lyd';

  @override
  String get goalSetupStart => 'Ja, begynd';

  @override
  String get goalSetupTargetKilograms => 'Mål i kilo';

  @override
  String get goalSetupTargetLower => 'Nederste tal';

  @override
  String get goalSetupTargetUpper => 'Øverste tal';

  @override
  String get goalSetupThinking => 'Jeg sætter dit mål sammen.';

  @override
  String goalSetupTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gange om ugen',
      one: 'Én gang om ugen',
    );
    return '$_temp0';
  }

  @override
  String get goalSetupTitle => 'Nyt mål';

  @override
  String get goalSetupTryAgain => 'Prøv igen';

  @override
  String goalSetupUpperOverLower(String upper, String lower) {
    return '$upper over $lower';
  }

  @override
  String get goalSetupWatchBloodPressure => 'Blodtryk';

  @override
  String get goalSetupWriteHere => 'Skriv her';

  @override
  String get goalsLoadFailed => 'Dine mål blev ikke indlæst.';

  @override
  String get goalStaysOnDevices => 'Bliver på dine enheder';

  @override
  String goalTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get goalTodayBriefingTitle => 'I dag';

  @override
  String get goalTodayRecorded => 'Registreret i dag';

  @override
  String get goalTodaySessionAnswerDone => 'Gjort';

  @override
  String get goalTodaySessionAnswerSkipped => 'Sprunget over i dag';

  @override
  String get goalTodaySessionBackDay => 'Tilbage til din dag';

  @override
  String get goalTodaySessionBackGoals => 'Tilbage til dine mål';

  @override
  String goalTodaySessionCaption(int number, int total) {
    return 'I dag. Mål $number af $total';
  }

  @override
  String get goalTodaySessionCaptionEnd => 'I dag. Færdig';

  @override
  String get goalTodaySessionEnd => 'Det var i dag.';

  @override
  String goalTodaySessionEndTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver venter i din dag.',
      one: 'Én opgave venter i din dag.',
    );
    return '$_temp0';
  }

  @override
  String get goalTodaySessionLater => 'Senere i dag';

  @override
  String get goalTodaySessionOpen => 'Gennemgå mål';

  @override
  String get goalTodaySessionQuestion =>
      'Er det gjort, eller gør du det senere i dag?';

  @override
  String get goalTodaySessionSavedTitle => 'Gemt';

  @override
  String get goalTodaySessionSkipToday => 'Spring over i dag';

  @override
  String get goalTryAgain => 'Prøv igen';

  @override
  String get goalUnitHours => 'h';

  @override
  String get goalUnitMinutes => 'min';

  @override
  String get goalUnsupportedCriterionBody =>
      'Dette mål måler noget, denne version af Lotti endnu ikke kan læse, så dets fremskridt opdateres ikke her, og det kan ikke redigeres på denne enhed. Dine andre enheder holder det opdateret.';

  @override
  String get goalUnsupportedCriterionTitle =>
      'Opdater for at se hele dette mål';

  @override
  String goalWatchingMetric(String windowLabel) {
    return 'Opdateringer fra dens linkede kilde · $windowLabel';
  }

  @override
  String get goalWindowCalendarMonth => 'kalendermåned';

  @override
  String get goalWindowCalendarWeek => 'kalenderuge';

  @override
  String goalWindowRollingDays(int count) {
    return 'løbende $count dage';
  }

  @override
  String get goalWindowSingleDay => 'en enkelt dag';

  @override
  String get goMenuTitle => 'Gå';

  @override
  String get habitActiveFromLabel => 'Startdato';

  @override
  String get habitActiveSwitchDescription => 'Vist på Vaner-siden';

  @override
  String get habitArchivedLabel => 'Arkiveret';

  @override
  String habitAutoCompletedBody(String signal) {
    return 'Krydset af automatisk ud fra $signal.';
  }

  @override
  String habitAutoCompletedCaption(String signal, String time) {
    return 'Krydset af ud fra $signal kl. $time';
  }

  @override
  String habitAutoCompletedGroupTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vaner krydset af automatisk',
      one: '1 vane krydset af automatisk',
    );
    return '$_temp0';
  }

  @override
  String habitAutoCompletedLateBody(String signal, String day) {
    return '$signal blev importeret sent; tæller for $day.';
  }

  @override
  String habitAutoCompletedTitle(String habit) {
    return '✓ $habit gjort';
  }

  @override
  String get habitAutoPillLabel => 'auto';

  @override
  String get habitCategoryHint => 'Vælg en kategori';

  @override
  String get habitCategoryLabel => 'Kategori';

  @override
  String get habitCloseCompletionLabel => 'Luk vaneregistrering';

  @override
  String habitCompleteSemanticLabel(String habit) {
    return 'Registrér $habit';
  }

  @override
  String get habitCompletionStatusCompleted => 'Færdiggjort';

  @override
  String get habitCompletionStatusFailed => 'Mislykkedes';

  @override
  String get habitCompletionStatusOpen => 'Åben';

  @override
  String get habitCompletionStatusSkipped => 'Sprunget over';

  @override
  String get habitDeleteConfirm => 'Ja, slet denne vane';

  @override
  String get habitDeleteQuestion => 'Vil du slette denne vane?';

  @override
  String get habitEditorAddSignal => 'Tilføj et signal';

  @override
  String get habitEditorBack => 'Tilbage';

  @override
  String get habitEditorCompositeAll => 'Alle signaler';

  @override
  String get habitEditorCompositeAny => 'Et hvilket som helst signal';

  @override
  String habitEditorCompositeAtLeast(int count, int total) {
    return 'Mindst $count af $total';
  }

  @override
  String get habitEditorCompositeChange => 'Skift';

  @override
  String get habitEditorCompositeTitle => 'Hvornår vanen tæller som gjort';

  @override
  String get habitEditorContinue => 'Fortsæt';

  @override
  String get habitEditorCreateAction => 'Opret vane';

  @override
  String get habitEditorCreatedToast => 'Vane oprettet';

  @override
  String get habitEditorCreateTitle => 'Ny vane';

  @override
  String get habitEditorEditTitle => 'Rediger vane';

  @override
  String get habitEditorExampleBloodPressure => 'måle blodtryk';

  @override
  String get habitEditorExampleMedication => 'tage medicin';

  @override
  String get habitEditorExamplesHint =>
      'Tryk på et eksempel for at starte derfra – det matchende signal vælges også.';

  @override
  String get habitEditorExampleSteps => '6.000 skridt';

  @override
  String get habitEditorExampleStrength => 'funktionel styrketræning';

  @override
  String get habitEditorManualRowCaption => 'du registrerer den på Vaner-siden';

  @override
  String get habitEditorManualRowTitle => 'Jeg krydser selv af';

  @override
  String get habitEditorNameHeading => 'Hvad vil du fortsætte med?';

  @override
  String get habitEditorNameSubtitle =>
      'Kald den, hvad du vil – sådan står den på din Vaner-side.';

  @override
  String get habitEditorNotifyCaption =>
      'Én besked om dagen, når signaler fuldfører den';

  @override
  String get habitEditorNotifyTitle => 'Giv besked ved automatisk afkrydsning';

  @override
  String get habitEditorPickerEmpty => 'Intet fundet';

  @override
  String get habitEditorPickerHealth => 'Sundhedsdata';

  @override
  String get habitEditorPickerMeasurables => 'Målinger';

  @override
  String get habitEditorPickerSearchHint =>
      'Søg i målinger, sundhedsdata, træninger';

  @override
  String get habitEditorPickerTitle => 'Tilføj et signal';

  @override
  String get habitEditorPickerWorkouts => 'Træninger';

  @override
  String get habitEditorRuleAnyEntry => 'Enhver registrering';

  @override
  String get habitEditorRuleAnyReading => 'Enhver måling';

  @override
  String get habitEditorRuleAnyWorkout => 'Enhver træning';

  @override
  String get habitEditorRuleAtLeast => 'mindst';

  @override
  String get habitEditorRuleAtMost => 'højst';

  @override
  String get habitEditorRuleDailyAtLeast => 'Dagligt ≥';

  @override
  String get habitEditorRuleDailyAtMost => 'Dagligt ≤';

  @override
  String get habitEditorRuleDistance => 'Distance';

  @override
  String get habitEditorRuleDuration => 'Varighed';

  @override
  String get habitEditorRuleEnergy => 'Energi';

  @override
  String get habitEditorRuleTotalAtLeast => 'Mindst';

  @override
  String get habitEditorRuleTotalAtMost => 'Højst';

  @override
  String get habitEditorSectionSettings => 'Indstillinger';

  @override
  String get habitEditorSignalsHeading => 'Hvordan ved vi, at det er gjort?';

  @override
  String get habitEditorSignalsSubtitle =>
      'Registrerede data kan krydse denne vane af for dig.';

  @override
  String habitEditorStepProgress(int step, int total) {
    return 'Trin $step af $total';
  }

  @override
  String get habitEditorThresholdRequired => 'Indtast en værdi for denne regel';

  @override
  String get habitEditorValueBasisEither => 'En af delene';

  @override
  String get habitEditorValueBasisLabel => 'Sammenlign grænsen med';

  @override
  String get habitEditorValueBasisSevenDayAverage => '7-dages gennemsnittet';

  @override
  String get habitEditorValueBasisToday => 'I dag';

  @override
  String get habitHealthBloodPressureDiastolic => 'Diastolisk blodtryk';

  @override
  String get habitHealthBloodPressureSystolic => 'Systolisk blodtryk';

  @override
  String get habitHealthBodyFat => 'Kropsfedt';

  @override
  String get habitHealthBodyMassIndex => 'Body mass index';

  @override
  String get habitHealthDistance => 'Distance';

  @override
  String get habitHealthFlightsClimbed => 'Etager';

  @override
  String get habitHealthHeartRateVariability => 'Pulsvariabilitet';

  @override
  String get habitHealthRestingHeartRate => 'Hvilepuls';

  @override
  String get habitHealthSleepAsleep => 'Søvn';

  @override
  String get habitHealthSleepAwake => 'Vågen i sengen';

  @override
  String get habitHealthSleepDeep => 'Dyb søvn';

  @override
  String get habitHealthSleepInBed => 'Tid i sengen';

  @override
  String get habitHealthSleepLight => 'Let søvn';

  @override
  String get habitHealthSleepRem => 'REM-søvn';

  @override
  String get habitHealthSteps => 'Skridt';

  @override
  String get habitHealthWalkingHeartRate => 'Puls ved gang';

  @override
  String get habitHealthWeight => 'Vægt';

  @override
  String habitHeatmapDaySemantic(String date, int done, int total) {
    return '$date, $done af $total færdig';
  }

  @override
  String get habitLogOtherDayHint => 'Hold for at logge en anden dag';

  @override
  String get habitMedicineDescription =>
      'Registreres som taget eller sprunget over, uden stime. Notifikationer nævner det aldrig.';

  @override
  String get habitMedicineLabel => 'Det er medicin';

  @override
  String habitMedicineLateBody(String day) {
    return 'Tæller for $day. Åbn Lotti for at se, hvad den handler om.';
  }

  @override
  String get habitMedicineOpenToday => 'Ikke registreret i dag';

  @override
  String get habitMedicineReminderBody =>
      'Åbn Lotti for at se, hvad den handler om.';

  @override
  String get habitMedicineReminderTitle => 'En påmindelse fra dig';

  @override
  String get habitMedicineSkipped => 'Sprunget over';

  @override
  String get habitMedicineSkippedToday => 'Sprunget over i dag';

  @override
  String get habitMedicineSource => 'Medicin';

  @override
  String get habitMedicineTaken => 'Taget';

  @override
  String get habitMedicineTakenToday => 'Taget i dag';

  @override
  String get habitNotRecordedLabel => 'Ikke registreret';

  @override
  String get habitPriorityLabel => 'Prioritet';

  @override
  String habitReflectInGoal(String goal) {
    return 'Reflektér over denne dag i $goal';
  }

  @override
  String get habitsAboveGoal => 'På banen';

  @override
  String habitsActiveHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive vaner',
      one: '1 aktiv vane',
    );
    return '$_temp0';
  }

  @override
  String get habitsAllDoneToday => 'Alt færdigt i dag';

  @override
  String get habitsChartUseDynamicBaseline => 'Brug dynamisk grundlinje';

  @override
  String get habitsChartUseZeroBaseline => 'Brug nulgrundlinje';

  @override
  String get habitsCompletedHeader => 'Fuldført';

  @override
  String get habitsCompletionRateTitle => 'Gennemførelsesrate';

  @override
  String get habitsConsistencyTitle => 'Konsistens';

  @override
  String habitsDayFailedPercent(int percent) {
    return '$percent% registrerede fejl';
  }

  @override
  String habitsDaySkippedPercent(int percent) {
    return '$percent% sprunget over';
  }

  @override
  String habitsDaySuccessfulPercent(int percent) {
    return '$percent% succesfuld';
  }

  @override
  String get habitsDoneTodayLabel => 'Vaner udført i dag';

  @override
  String get habitSectionOptionsTitle => 'Muligheder';

  @override
  String get habitsFilterAll => 'Alle';

  @override
  String get habitsFilterCompleted => 'Færdig';

  @override
  String get habitsFilterOpenNow => 'Nu';

  @override
  String get habitsFilterPendingLater => 'Senere';

  @override
  String get habitsGoalLineLabel => 'Mål';

  @override
  String get habitsHeatmapEmpty =>
      'Tilføj en vane for at begynde at opbygge din konsistens';

  @override
  String get habitsHeatmapLess => 'Mindre';

  @override
  String get habitsHeatmapMore => 'Mere';

  @override
  String get habitSheetAutoCompletedBanner =>
      'Gjort automatisk – dataene er registreret. Tilføj en kommentar eller gem bare.';

  @override
  String get habitShowAlertAtLabel => 'Vis alarm på';

  @override
  String get habitShowFromLabel => 'Vis fra';

  @override
  String get habitSignalAnyEntry => 'enhver registrering';

  @override
  String get habitSignalAnyReading => 'enhver måling';

  @override
  String get habitSignalAnyWorkout => 'enhver træning';

  @override
  String get habitSignalHabitDone => 'vane gjort';

  @override
  String get habitSignalRecordOther => 'Andet';

  @override
  String habitSignalSevenDayAverage(String value) {
    return '7-dages gennemsnit: $value';
  }

  @override
  String habitSignalStatusDone(String target) {
    return '$target · gjort';
  }

  @override
  String habitSignalStatusNotYet(String target) {
    return '$target · ikke endnu';
  }

  @override
  String habitSignalStatusSoFar(String target, String value) {
    return '$target · $value indtil videre';
  }

  @override
  String habitSignalToday(String value) {
    return 'i dag: $value';
  }

  @override
  String get habitSignalTodayLogged => 'i dag: registreret';

  @override
  String get habitSignalTodayNone => 'i dag: —';

  @override
  String habitsLaggardHint(String habit, int kept, int active) {
    return '$habit — beholdt $kept af $active';
  }

  @override
  String get habitsOpenHeader => 'Skal gøres nu';

  @override
  String get habitsPendingLaterHeader => 'Senere i dag';

  @override
  String habitsPointsToGoal(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points point til mål',
      one: '1 point til mål',
    );
    return '$_temp0';
  }

  @override
  String get habitsRecordButton => 'Registrér';

  @override
  String get habitsRollingAverageLabel => '7-dages Ø';

  @override
  String get habitsStartStreakToday => 'Start en stime i dag';

  @override
  String habitsStreakLongCount(int count) {
    return '$count på en 7-dages stime';
  }

  @override
  String habitsStreakShortCount(int count) {
    return '$count på en 3-dages stime';
  }

  @override
  String get habitsTapForBreakdown => 'Tap en dag for opdelingen';

  @override
  String habitsToGoCount(int count) {
    return '$count til at tage af sted';
  }

  @override
  String habitStreakDaysSemantic(int count) {
    return '$count-dagsstime';
  }

  @override
  String get habitsVsPreviousWeek => 'vs forrige uge';

  @override
  String get habitUnitKilocalories => 'kcal';

  @override
  String get habitUnitKilometres => 'km';

  @override
  String get habitUnitMinutes => 'min.';

  @override
  String get helpMenuCommandPalette => 'Kommandopalette...';

  @override
  String get helpMenuKeyboardShortcuts => 'Tastaturgenveje...';

  @override
  String get helpMenuTitle => 'Hjælp';

  @override
  String get historyCustomRangeEndTitle => 'Slutdato';

  @override
  String historyCustomRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get historyCustomRangeStartTitle => 'Startdato';

  @override
  String get historyDeleteConfirmAction => 'Fjern';

  @override
  String get historyDeleteConfirmMessage =>
      'Dette besøg fjernes for altid. Selve elementet forbliver uændret.';

  @override
  String get historyDeleteConfirmTitle => 'Fjern fra historik?';

  @override
  String get historyDeleteTooltip => 'Fjern fra historik';

  @override
  String get historyEmptyHint =>
      'Opgaver, indlæg og projekter, du åbner, vises her.';

  @override
  String get historyEmptyTitle => 'Intet her endnu';

  @override
  String get historyEntityGone => 'Ikke længere tilgængelig';

  @override
  String get historyLoadError => 'Din historik kunne ikke indlæses.';

  @override
  String get historyNoMatchesHint =>
      'Prøv en anden søgning eller en længere periode.';

  @override
  String get historyNoMatchesTitle => 'Ingen resultater';

  @override
  String get historyRangeAllTime => 'Alle';

  @override
  String get historyRangeCustom => 'Tilpasset';

  @override
  String get historyRangeLast30Days => '30 dage';

  @override
  String get historyRangeLast7Days => '7 dage';

  @override
  String get historyRangeLast90Days => '90 dage';

  @override
  String get historySearchHint => 'Søg i historik';

  @override
  String historyTimestampToday(String time) {
    return 'I dag, $time';
  }

  @override
  String historyTimestampYesterday(String time) {
    return 'I går, $time';
  }

  @override
  String get historyTitle => 'Historik';

  @override
  String get historyUntitled => 'Uden titel';

  @override
  String get homeWidgetHabits => 'Vaner i dag';

  @override
  String homeWidgetMore(int count) {
    return '+$count mere';
  }

  @override
  String get homeWidgetNoHabits => 'Ingen vaner i dag';

  @override
  String get homeWidgetNote => 'Note';

  @override
  String get homeWidgetNothingDue => 'Intet forfalder';

  @override
  String get homeWidgetOff => 'Slå widgets til i Lotti';

  @override
  String get homeWidgetOverdue => 'Forsinket';

  @override
  String get homeWidgetPhoto => 'Foto';

  @override
  String get homeWidgetStale => 'Åbn Lotti for at opdatere';

  @override
  String get homeWidgetTask => 'Opgave';

  @override
  String get homeWidgetTasksDue => 'Forfaldne opgaver';

  @override
  String get homeWidgetToday => 'I dag';

  @override
  String get homeWidgetVoice => 'Tale';

  @override
  String get imageGenerationError => 'Kunne ikke generere billede';

  @override
  String get imageGenerationGenerating => 'Genererer billede...';

  @override
  String get imageGenerationProviderRejectedTitle =>
      'Billedleverandøren afviste denne anmodning';

  @override
  String imageGenerationWithReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Brug af $count referencebilleder',
      one: ' Brug af 1 referencebillede',
      zero: 'Ingen referencebilleder',
    );
    return '$_temp0';
  }

  @override
  String get imagePromptGenerationCardTitle => 'AI billedprompt';

  @override
  String get imagePromptGenerationCopiedSnackbar =>
      'Billedprompt kopieret til clipboard';

  @override
  String get imagePromptGenerationCopyButton => 'Kopier prompt';

  @override
  String get imagePromptGenerationCopyTooltip =>
      'Kopier billedprompten til udklipsholderen';

  @override
  String get imagePromptGenerationExpandTooltip => 'Vis fuld prompt';

  @override
  String get imagePromptGenerationFullPromptLabel => 'Fuld billedprompt:';

  @override
  String get images => 'Billeder';

  @override
  String get imageViewerDownloadFailed => 'Kunne ikke gemme billedet';

  @override
  String get imageViewerDownloadingTooltip => 'Gem billede';

  @override
  String get imageViewerDownloadPermissionDenied =>
      'Fotoadgang nægtet — aktiver det i Indstillinger';

  @override
  String imageViewerDownloadSaved(String fileName) {
    return 'Reddet $fileName';
  }

  @override
  String get imageViewerDownloadSavedToGallery => 'Gemt som fotos';

  @override
  String get imageViewerDownloadTooltip => 'Download billede';

  @override
  String get imageViewerNextTooltip => 'Næste billede';

  @override
  String get imageViewerPreviousTooltip => 'Forrige billede';

  @override
  String get inactiveLabel => 'Inaktiv';

  @override
  String get inactiveSwitchDescription =>
      'Kan vælges til nye indførsler, når den er på';

  @override
  String get inferenceProfileAudioPostProcessing => 'Efterbehandling af lyd';

  @override
  String get inferenceProfileAudioPostProcessingUsesThinking =>
      'Bruger standardmodellen, når der ikke er valgt en';

  @override
  String get inferenceProfileChat => 'Chatmodel';

  @override
  String get inferenceProfileChatUsesThinking =>
      'Bruger standardmodellen, når der ikke er valgt en';

  @override
  String get inferenceProfileChooseModelTitle => 'Vælg en model';

  @override
  String get inferenceProfileChooseTitle => 'Vælg en inferensprofil';

  @override
  String get inferenceProfileCreateTitle => 'Opret profil';

  @override
  String get inferenceProfileDefaultModelHelper =>
      'Agenter kører på denne model. Chat og efterbehandling af lyd bruger den, når de står tomme.';

  @override
  String get inferenceProfileDescriptionLabel => 'Beskrivelse';

  @override
  String get inferenceProfileDesktopOnly => 'Kun skrivebord';

  @override
  String get inferenceProfileDesktopOnlyDescription =>
      'Kun tilgængelig på desktopplatforme (f.eks. til lokale modeller)';

  @override
  String inferenceProfileDetailLoadError(String error) {
    return 'Kunne ikke indlæse profil: $error';
  }

  @override
  String get inferenceProfileDetailNotFound => 'Profil ikke fundet';

  @override
  String get inferenceProfileEditTitle => 'Rediger profil';

  @override
  String get inferenceProfileImageGeneration => 'Billedgenerering';

  @override
  String get inferenceProfileImageRecognition => 'Billedgenkendelse';

  @override
  String get inferenceProfileModelUnavailable =>
      'Model utilgængelig — dens udbyder kan være blevet fjernet';

  @override
  String get inferenceProfileNameLabel => 'Profilnavn';

  @override
  String get inferenceProfileNameRequired => 'Et profilnavn er påkrævet';

  @override
  String get inferenceProfilePinnedHostHelper =>
      'Når den er sat, kører kun denne enhed automatisk slutning for synkroniserede lydposter, der bruger denne profil.';

  @override
  String get inferenceProfilePinnedHostLabel => 'Fastgjort enhed';

  @override
  String get inferenceProfilePinnedHostNoEligibleNodes =>
      'Ingen kendte enheder reklamerer for de udbydere, denne profil bruger. Åbn Sync-nodeindstillinger på målenheden.';

  @override
  String get inferenceProfilePinnedHostNoneHelper =>
      'Synkroniserede lydposter transskriberes ikke automatisk, når ingen enhed er fastgjort.';

  @override
  String get inferenceProfilePinnedHostNoneLabel =>
      'Ikke fastlåst (ingen auto-trigger)';

  @override
  String get inferenceProfilePinnedHostThisDeviceSuffix => ' (denne enhed)';

  @override
  String get inferenceProfileReadAloud => 'Læs højt';

  @override
  String get inferenceProfileReadAloudHint =>
      'Bruger stemmen på enheden, når intet er valgt';

  @override
  String get inferenceProfileSelectModel => 'Vælg en model...';

  @override
  String get inferenceProfileSelectProfile => 'Vælg en profil...';

  @override
  String get inferenceProfilesEmpty => 'Ingen slutningsprofiler endnu';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Billedanalyse';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Billedanalyse (opgavekontekst)';

  @override
  String inferenceProfileSkillModelRequired(String slotName) {
    return 'Kræver at $slotName-modellen sættes';
  }

  @override
  String get inferenceProfileSkillsSection => 'Automatiserede færdigheder';

  @override
  String get inferenceProfileSkillSummarizeRecording =>
      'Opsummering af optagelse';

  @override
  String get inferenceProfileSkillTranscribe => 'Lydtransskription';

  @override
  String get inferenceProfileSkillTranscribeTaskContext =>
      'Transskription (opgavekontekst)';

  @override
  String inferenceProfileSkillUsesModel(String slotName) {
    return 'Bruger pladsen $slotName';
  }

  @override
  String get inferenceProfilesTitle => 'Inferensprofiler';

  @override
  String get inferenceProfileThinkBeforeAnswering => 'Tænk før svar';

  @override
  String get inferenceProfileThinkBeforeAnsweringDescription =>
      'Modellen tænker problemet igennem først: grundigere svar, men langsommere og flere tokens.';

  @override
  String get inferenceProfileThinking => 'Standardmodel';

  @override
  String get inferenceProfileThinkingHighEnd => 'Avanceret model';

  @override
  String get inferenceProfileThinkingLevel => 'Tænkeniveau';

  @override
  String get inferenceProfileThinkingRequired =>
      'En standardmodel er nødvendig';

  @override
  String get inferenceProfileTranscription => 'Udskrift';

  @override
  String get inferenceProfileUnavailable => 'Inferensprofil ikke tilgængelig';

  @override
  String get inputDataTypeAudioFilesDescription => 'Brug lydfiler som input';

  @override
  String get inputDataTypeAudioFilesName => 'Lydfiler';

  @override
  String get inputDataTypeImagesDescription => 'Brug billeder som input';

  @override
  String get inputDataTypeImagesName => 'Billeder';

  @override
  String get inputDataTypeTaskDescription =>
      'Brug den aktuelle opgave som input';

  @override
  String get inputDataTypeTaskName => 'Opgave';

  @override
  String get inputDataTypeTasksListDescription =>
      'Brug en liste over opgaver som input';

  @override
  String get inputDataTypeTasksListName => 'Opgaveliste';

  @override
  String get insightsChartCompareCaption =>
      'Denne periode sammenlignet med den forrige';

  @override
  String get insightsChartCompareCaptionPartial =>
      'Denne periode indtil videre sammenlignet med den forrige';

  @override
  String get insightsChartCompareHint =>
      'Sammenligning vist i tabellen nedenfor';

  @override
  String get insightsChartCumulativeCaption => 'Løbende total over rækkevidden';

  @override
  String get insightsChartCumulativeShort =>
      'Der er endnu ikke nok dage til en løbende total';

  @override
  String get insightsChartDailyCaption => 'Tid pr. dag';

  @override
  String get insightsChartHourlyCaption => 'Tid pr. time';

  @override
  String get insightsChartPerDay => 'Pr. dag';

  @override
  String get insightsChartPerHour => 'Pr. time';

  @override
  String get insightsChartPerWeek => 'Pr. uge';

  @override
  String get insightsChartRunningTotal => 'Løbende total';

  @override
  String get insightsChartTitle => 'Tid efter kategori';

  @override
  String get insightsChartWeeklyCaption => 'Tid pr. uge';

  @override
  String get insightsChooseFocusCategories => 'Vælg fokuskategorier';

  @override
  String get insightsCompare => 'Sammenlign';

  @override
  String get insightsCompareFullPeriod => 'Fuld periode';

  @override
  String get insightsComparePrevious => 'Tidligere';

  @override
  String get insightsCompareSameDays => 'Samme dage';

  @override
  String get insightsCompareTooltip => 'Sammenlign med den forrige periode';

  @override
  String get insightsCompareVs => 'vs';

  @override
  String get insightsDeletedCategory => 'Slettet kategori';

  @override
  String get insightsDeltaNew => 'Ny';

  @override
  String get insightsEmptyBody =>
      'Tiden du holder styr på på poster og opgaver vil dukke op her.';

  @override
  String get insightsEmptyChart => 'Ingen data i dette område';

  @override
  String get insightsEmptyPreviousPeriod => 'Vis den forrige periode';

  @override
  String get insightsEmptyShowYear => 'Se i år';

  @override
  String get insightsEmptyTitle => 'Ingen sporet tid i dette område';

  @override
  String get insightsFocusCategoriesEmpty => 'Ingen aktive kategorier endnu.';

  @override
  String get insightsFocusCategoriesTitle => 'Fokuskategorier';

  @override
  String get insightsKpiFocus => 'FOKUS';

  @override
  String get insightsKpiFocusHelp => 'Kategorier, du ser';

  @override
  String get insightsKpiOther => 'ANDET';

  @override
  String get insightsKpiOtherHelp => 'Alt andet';

  @override
  String insightsKpiTopCategory(String category, String share) {
    return 'De fleste på $category · $share';
  }

  @override
  String get insightsKpiTotal => 'SAMLET';

  @override
  String get insightsLoadError => 'Kunne ikke indlæse tidsdata';

  @override
  String get insightsOtherCategories => 'Andet';

  @override
  String get insightsPartialWeek => 'Delvis uge';

  @override
  String get insightsPeriodDay => 'Dag';

  @override
  String get insightsPeriodJump => 'Spring til en dato';

  @override
  String get insightsPeriodMonth => 'Måned';

  @override
  String get insightsPeriodNext => 'Næste periode';

  @override
  String get insightsPeriodPrevious => 'Tidligere periode';

  @override
  String get insightsPeriodQuarter => 'Quarter';

  @override
  String get insightsPeriodToDateSuffix => 'indtil videre';

  @override
  String get insightsPeriodWeek => 'Uge';

  @override
  String get insightsPeriodYear => 'År';

  @override
  String get insightsRangeMonthToDate => 'Denne måned indtil videre';

  @override
  String get insightsRangeMtd => 'Denne måned';

  @override
  String get insightsRangeYearToDate => 'Indtil videre i år';

  @override
  String get insightsRangeYtd => 'I år';

  @override
  String get insightsRefreshError =>
      'Kunne ikke opdatere — viser de sidst indlæste data';

  @override
  String get insightsTableAvgPerDay => 'GENNEMSNIT/DAG';

  @override
  String get insightsTableCategory => 'KATEGORI';

  @override
  String get insightsTableCompareNote =>
      'Ændring i forhold til den forrige periode';

  @override
  String get insightsTableCurrent => 'NUVÆRENDE';

  @override
  String get insightsTableDelta => 'Forandring';

  @override
  String get insightsTablePrevious => 'TIDLIGERE';

  @override
  String get insightsTableShare => 'ANDEL';

  @override
  String get insightsTableTotal => 'SAMLET';

  @override
  String get insightsTimeAnalysisTitle => 'Tidsanalyse';

  @override
  String get insightsUncategorized => 'Ukategoriseret';

  @override
  String get journalCopyImageLabel => 'Kopier billedet';

  @override
  String get journalDateFromLabel => 'Dato fra:';

  @override
  String get journalDateInvalid => 'Ugyldigt datointerval';

  @override
  String get journalDateLabel => 'Dato';

  @override
  String get journalDateNowButton => 'Nu';

  @override
  String get journalDateSaveButton => 'Gem';

  @override
  String get journalDateTimeRangeTitle => 'Dato og Tid';

  @override
  String get journalDateToLabel => 'Dato til:';

  @override
  String get journalDeleteConfirm => 'Ja, slet denne post';

  @override
  String get journalDeleteFailed => 'Indlægget kunne ikke slettes — prøv igen';

  @override
  String get journalDeleteHint => 'Slet post';

  @override
  String get journalDeleteQuestion => 'Vil du slette denne dagbogspost?';

  @override
  String get journalDurationLabel => 'Varighed';

  @override
  String get journalEndDateLabel => 'Slutdato';

  @override
  String get journalEndsAnotherDayHint => 'Vælg en separat slutdato';

  @override
  String get journalEndsAnotherDayLabel => 'Slutter på en anden dag';

  @override
  String get journalEndTimeLabel => 'Endetid';

  @override
  String get journalEntryExpandLabel => 'Udvid opslag';

  @override
  String get journalFilterEntryTypesTitle => 'Posttyper';

  @override
  String get journalFilterFlagged => 'Flaget';

  @override
  String get journalFilterPrivate => 'Privat';

  @override
  String get journalFilterShowTitle => 'Vis';

  @override
  String get journalFilterStarred => 'Stjernemarkeret';

  @override
  String get journalFilterTitle => 'Filtrér journal';

  @override
  String get journalHideLinkHint => 'Skjul link';

  @override
  String get journalHideMapHint => 'Skjul kort';

  @override
  String get journalLinkedEntriesActivityFilterAudio => 'Lyd';

  @override
  String get journalLinkedEntriesActivityFilterCode => 'Kode';

  @override
  String get journalLinkedEntriesActivityFilterImages => 'Billeder';

  @override
  String get journalLinkedEntriesActivityFilterTimer => 'Timer';

  @override
  String get journalLinkedEntriesActivityFilterVideos => 'Videoer';

  @override
  String get journalLinkedEntriesFilterModalTitle => 'Filtrér og sortér';

  @override
  String get journalLinkedEntriesShowFlaggedOnly =>
      'Vis kun markerede indgange';

  @override
  String get journalLinkedEntriesShowHidden => 'Vis skjulte indgange';

  @override
  String get journalLinkedEntriesSortLabel => 'Sorter efter';

  @override
  String get journalLinkedEntriesSortNewestFirst => 'Nyeste først';

  @override
  String get journalLinkedEntriesSortOldestFirst => 'Ældste først';

  @override
  String get journalLinkedFromLabel => 'Linket fra:';

  @override
  String get journalLinkFromHint => 'Link fra';

  @override
  String get journalLinkToHint => 'Link til';

  @override
  String journalOvernightNextDay(String date) {
    return 'Slutter $date (næste dag)';
  }

  @override
  String get journalPrivateTooltip => 'Kun privat';

  @override
  String get journalSearchHint => 'Søg i dagbogen...';

  @override
  String get journalSetEndDateTimeNowSemantic =>
      'Sæt slutdato og tidspunkt til nu';

  @override
  String get journalSetStartDateTimeNowSemantic =>
      'Sæt startdato og tidspunkt til nu';

  @override
  String get journalShareHint => 'Del';

  @override
  String get journalShowLinkHint => 'Vis link';

  @override
  String get journalShowMapHint => 'Vis kort';

  @override
  String get journalStartDateLabel => 'Startdato';

  @override
  String get journalStartTimeLabel => 'Starttid';

  @override
  String get journalTodayButton => 'I dag';

  @override
  String get journalToggleFlaggedTitle => 'Flaget';

  @override
  String get journalTogglePrivateTitle => 'Privat';

  @override
  String get journalToggleStarredTitle => 'Favorit';

  @override
  String get journalUnlinkConfirm => 'Ja, frakobl posten';

  @override
  String get journalUnlinkHint => 'Afbryd forbindelsen';

  @override
  String get journalUnlinkQuestion =>
      'Er du sikker på, at du vil fjerne linket til dette indlæg?';

  @override
  String get keyboardCommandActivate => 'Aktiver fokuseret genstand';

  @override
  String get keyboardCommandCategoryCreation => 'Oprettelse';

  @override
  String get keyboardCommandCategoryEditing => 'Redigering';

  @override
  String get keyboardCommandCategoryGeneral => 'Generel';

  @override
  String get keyboardCommandCategoryListsAndControls => 'Lister og kontroller';

  @override
  String get keyboardCommandCategoryNavigation => 'Navigation';

  @override
  String get keyboardCommandCategoryView => 'Udsigt';

  @override
  String get keyboardCommandCreateInContext => 'Opret i aktimens visning';

  @override
  String get keyboardCommandFocusSearch => 'Fokussøgning';

  @override
  String get keyboardCommandMoveDown => 'Flyt fokuseret genstand ned';

  @override
  String get keyboardCommandMoveUp => 'Flyt fokuseret genstand op';

  @override
  String keyboardCommandNavigate(String destination) {
    return 'Gå til $destination';
  }

  @override
  String get keyboardCommandNextRegion => 'Fokus næste felt';

  @override
  String get keyboardCommandOpenPalette => 'Open command-palette';

  @override
  String get keyboardCommandPageDown => 'Flyt dig en side ned';

  @override
  String get keyboardCommandPageUp => 'Flyt en side frem';

  @override
  String get keyboardCommandPreviousRegion => 'Fokus forrige panel';

  @override
  String get keyboardCommandRefresh => 'Opdater den aktuelle visning';

  @override
  String get keyboardCommandRename => 'Omdøb fokuseret element';

  @override
  String get keyboardCommandSelectFirst => 'Vælg første punkt';

  @override
  String get keyboardCommandSelectLast => 'Vælg sidste punkt';

  @override
  String get keyboardCommandSelectNext => 'Vælg næste punkt';

  @override
  String get keyboardCommandSelectPrevious => 'Vælg forrige punkt';

  @override
  String get keyboardCommandToggle => 'Skift fokuseret objekt';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyArrowDown => 'Nedadpil';

  @override
  String get keyboardKeyArrowLeft => 'Venstre pil';

  @override
  String get keyboardKeyArrowRight => 'Højre pil';

  @override
  String get keyboardKeyArrowUp => 'Opadpil';

  @override
  String get keyboardKeyControl => 'Ctrl';

  @override
  String get keyboardKeyDelete => 'Slet';

  @override
  String get keyboardKeyEnd => 'End';

  @override
  String get keyboardKeyEnter => 'Enter';

  @override
  String get keyboardKeyEscape => 'Esc';

  @override
  String get keyboardKeyHome => 'Home';

  @override
  String get keyboardKeyMinus => 'Minus';

  @override
  String get keyboardKeyOr => 'eller';

  @override
  String get keyboardKeyPageDown => 'Page Down';

  @override
  String get keyboardKeyPageUp => 'Page Up';

  @override
  String get keyboardKeyPlus => 'Plus';

  @override
  String get keyboardKeyShift => 'Skift';

  @override
  String get keyboardKeySpace => 'Mellemrum';

  @override
  String get keyboardResizeDividerLabel => 'Tilpas størrelse på ruder';

  @override
  String keyboardResizeDividerValue(int value, int min, int max) {
    return 'Tilpas paneler, $value pixels. Område $min til $max pixels.';
  }

  @override
  String get keyboardShortcutsNoResults => 'Ingen genveje matcher din søgning';

  @override
  String get keyboardShortcutsSearchHint => 'Søgegenveje...';

  @override
  String get keyboardShortcutsSubtitle =>
      'Hver skrivebordskommando og dens nuværende tastaturkombination.';

  @override
  String get keyboardShortcutsTitle => 'Tastaturgenveje';

  @override
  String knowledgeGraphAgeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dage siden',
      one: '1 dag siden',
    );
    return '$_temp0';
  }

  @override
  String knowledgeGraphAgeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count måneder siden',
      one: '1 måned siden',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeToday => 'I dag';

  @override
  String knowledgeGraphAgeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uger siden',
      one: '1 uge siden',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeYesterday => 'I går';

  @override
  String get knowledgeGraphBack => 'Tilbage';

  @override
  String get knowledgeGraphCloseDetails => 'Nære detaljer';

  @override
  String get knowledgeGraphDensity => 'Tæthed';

  @override
  String get knowledgeGraphDensityBalanced => 'Afbalanceret';

  @override
  String get knowledgeGraphDensityCalm => 'Rolig';

  @override
  String get knowledgeGraphDensityExplore => 'Udforsk';

  @override
  String get knowledgeGraphEmpty => 'Ingen links at udforske endnu';

  @override
  String get knowledgeGraphEntryLoadError => 'Kunne ikke indlæse denne indgang';

  @override
  String get knowledgeGraphEntryNotFound => 'Indlæg ikke fundet';

  @override
  String get knowledgeGraphError => 'Kunne ikke indlæse vidensgrafen';

  @override
  String get knowledgeGraphFilterCategories => 'Kategorier';

  @override
  String get knowledgeGraphFilterRecency => 'Aktualitet';

  @override
  String get knowledgeGraphFilterRelations => 'Relationer';

  @override
  String get knowledgeGraphFilters => 'Filtre';

  @override
  String get knowledgeGraphFilterTaskStatus => 'Opgavestatus';

  @override
  String get knowledgeGraphFilterTypes => 'Typer';

  @override
  String get knowledgeGraphForward => 'Frem';

  @override
  String get knowledgeGraphLast30Days => 'Seneste 30 dage';

  @override
  String get knowledgeGraphLast7Days => 'Seneste 7 dage';

  @override
  String get knowledgeGraphLast90Days => 'Seneste 90 dage';

  @override
  String knowledgeGraphLinkedSection(int count) {
    return 'FORBUNDET · $count';
  }

  @override
  String get knowledgeGraphMoreBelow => 'Mere nedenfor';

  @override
  String get knowledgeGraphMoreLinks => 'Flere links';

  @override
  String knowledgeGraphNodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noder',
      one: '1 node',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphNodeTypeAiSummary => 'AI-oversigt';

  @override
  String get knowledgeGraphNodeTypeAudioNote => 'Lydnote';

  @override
  String get knowledgeGraphNodeTypeChecklist => 'Tjekliste';

  @override
  String get knowledgeGraphNodeTypeChecklistItem => 'Tjekliste';

  @override
  String get knowledgeGraphNodeTypeNote => 'Bemærk';

  @override
  String get knowledgeGraphNodeTypePhoto => 'Foto';

  @override
  String get knowledgeGraphNodeTypeProject => 'Projekt';

  @override
  String get knowledgeGraphNodeTypeRating => 'Vurdering';

  @override
  String get knowledgeGraphNodeTypeTask => 'Opgave';

  @override
  String get knowledgeGraphOneHop => '1 led';

  @override
  String get knowledgeGraphOpenDetails => 'Åbne detaljer';

  @override
  String get knowledgeGraphOpenPhoto => 'Vis foto i fuld skærm';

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
  String get knowledgeGraphRecenter => 'Nyere';

  @override
  String get knowledgeGraphRecentToOlder => 'nylige → ældre';

  @override
  String get knowledgeGraphRelationAiSource => 'AI-kilde';

  @override
  String get knowledgeGraphRelationAssociation => 'Tilknyttet post';

  @override
  String get knowledgeGraphRelationChecklist => 'Tjekliste';

  @override
  String get knowledgeGraphRelationInProject => 'i projektet';

  @override
  String get knowledgeGraphRelationLinkedTask => 'Sammenkoblet opgave';

  @override
  String get knowledgeGraphRelationNoteLog => 'Note / log';

  @override
  String get knowledgeGraphRelationRating => 'Vurdering';

  @override
  String get knowledgeGraphSummarySection => 'RESUMÉ';

  @override
  String get knowledgeGraphTitle => 'Vidensgraf';

  @override
  String get knowledgeGraphTooltip => 'Udforsk links';

  @override
  String get knowledgeGraphTopologyOverview => 'Topologioversigt';

  @override
  String get knowledgeGraphTwoHops => '2 led';

  @override
  String get knowledgeGraphViewConnections => 'Forbindelser';

  @override
  String get knowledgeGraphViewGraph => 'Graf';

  @override
  String knowledgeGraphWalkHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noder',
      one: '1 node',
    );
    return 'Tryk på en node for at gå · $_temp0';
  }

  @override
  String get linkBlocksCycleErrorMessage =>
      'Det ville skabe en blokeringscyklus – vælg en anden opgave.';

  @override
  String linkCreatedMessage(String relation, String title) {
    return '$relation: $title';
  }

  @override
  String get linkCreatedUndo => 'Fortryd';

  @override
  String get linkCreateFailedMessage =>
      'Linket kunne ikke oprettes. Prøv igen.';

  @override
  String get linkedTaskImageBadge => 'Fra linket opgave';

  @override
  String get linkedTasksAdd => 'Tilføj linket opgave';

  @override
  String get linkedTasksAddHint => 'Navngiv en ny opgave, eller find en';

  @override
  String get linkedTasksAddTitle => 'Hvad er opgaven?';

  @override
  String linkedTasksAlreadyLinked(String relation) {
    return 'Allerede linket · $relation';
  }

  @override
  String get linkedTasksCreated => 'Oprettet og linket';

  @override
  String linkedTasksCreateNamed(String title) {
    return 'Opret “$title”';
  }

  @override
  String get linkedTasksEdit => 'Rediger linkede opgaver';

  @override
  String get linkedTasksLinked => 'Linket';

  @override
  String get linkedTasksLinkHeading => 'Link en, du har';

  @override
  String get linkedTasksMoreRelations => 'Flere…';

  @override
  String get linkedTasksOrLinkHeading => 'Eller link en, du har';

  @override
  String get linkedTasksRelationQuestion => 'Hvad er forbindelsen?';

  @override
  String get linkedTasksRemove => 'Fjern link';

  @override
  String get linkedTasksRemoved => 'Link fjernet';

  @override
  String linkedTasksShowAll(int count) {
    return 'Vis alle $count';
  }

  @override
  String get linkedTasksTitle => 'Linkede opgaver';

  @override
  String get linkPhraseBasic => 'Relateret';

  @override
  String get linkPhraseBlocksInverse => 'Blokeret af';

  @override
  String get linkPhraseBlocksPrimary => 'Blokerer';

  @override
  String get linkPhraseDuplicatesInverse => 'Duplikeret af';

  @override
  String get linkPhraseDuplicatesPrimary => 'Duplikerer';

  @override
  String get linkPhraseFixesInverse => 'Løst af';

  @override
  String get linkPhraseFixesPrimary => 'Løser';

  @override
  String get linkPhraseFollowsUpInverse => 'Opfølgning';

  @override
  String get linkPhraseFollowsUpPrimary => 'Følger op på';

  @override
  String get linkPhraseSupersedesInverse => 'Erstattet af';

  @override
  String get linkPhraseSupersedesPrimary => 'Erstatter';

  @override
  String get linkSentenceBasic => 'De er bare relaterede';

  @override
  String get linkSentenceBlocksInverse =>
      'Den skal være færdig før denne opgave';

  @override
  String get linkSentenceBlocksPrimary =>
      'Denne opgave skal være færdig før den';

  @override
  String get linkSentenceDuplicatesInverse =>
      'Den er en dublet af denne opgave';

  @override
  String get linkSentenceDuplicatesPrimary =>
      'Denne opgave er en dublet af den';

  @override
  String get linkSentenceFixesInverse => 'Den løser denne opgave';

  @override
  String get linkSentenceFixesPrimary => 'Denne opgave løser den';

  @override
  String get linkSentenceFollowsUpInverse => 'Den kommer efter denne opgave';

  @override
  String get linkSentenceFollowsUpPrimary => 'Denne opgave kommer efter den';

  @override
  String get linkSentenceSupersedesInverse => 'Den erstatter denne opgave';

  @override
  String get linkSentenceSupersedesPrimary => 'Denne opgave erstatter den';

  @override
  String linkSummaryBasic(Object target) {
    return 'Denne opgave relaterer til $target';
  }

  @override
  String linkSummaryBlocksInverse(Object target) {
    return 'Denne opgave blokeres af $target';
  }

  @override
  String linkSummaryBlocksPrimary(Object target) {
    return 'Denne opgave blokerer $target';
  }

  @override
  String linkSummaryDuplicatesInverse(Object target) {
    return 'Denne opgave duplikeres af $target';
  }

  @override
  String linkSummaryDuplicatesPrimary(Object target) {
    return 'Denne opgave duplikerer $target';
  }

  @override
  String linkSummaryFixesInverse(Object target) {
    return 'Denne opgave rettes af $target';
  }

  @override
  String linkSummaryFixesPrimary(Object target) {
    return 'Denne opgave retter $target';
  }

  @override
  String linkSummaryFollowsUpInverse(Object target) {
    return 'Denne opgave har opfølgningen $target';
  }

  @override
  String linkSummaryFollowsUpPrimary(Object target) {
    return 'Denne opgave følger op på $target';
  }

  @override
  String get linkSummaryNewTaskBasic =>
      'Denne opgave relaterer til den nye opgave';

  @override
  String get linkSummaryNewTaskBlocksInverse =>
      'Den nye opgave blokerer denne opgave';

  @override
  String get linkSummaryNewTaskBlocksPrimary =>
      'Denne opgave blokerer den nye opgave';

  @override
  String get linkSummaryNewTaskDuplicatesInverse =>
      'Den nye opgave duplikerer denne opgave';

  @override
  String get linkSummaryNewTaskDuplicatesPrimary =>
      'Denne opgave duplikerer den nye opgave';

  @override
  String get linkSummaryNewTaskFixesInverse =>
      'Den nye opgave retter denne opgave';

  @override
  String get linkSummaryNewTaskFixesPrimary =>
      'Denne opgave retter den nye opgave';

  @override
  String get linkSummaryNewTaskFollowsUpInverse =>
      'Den nye opgave følger op på denne opgave';

  @override
  String get linkSummaryNewTaskFollowsUpPrimary =>
      'Denne opgave følger op på den nye opgave';

  @override
  String get linkSummaryNewTaskSupersedesInverse =>
      'Den nye opgave erstatter denne opgave';

  @override
  String get linkSummaryNewTaskSupersedesPrimary =>
      'Denne opgave erstatter den nye opgave';

  @override
  String linkSummarySupersedesInverse(Object target) {
    return 'Denne opgave erstattes af $target';
  }

  @override
  String linkSummarySupersedesPrimary(Object target) {
    return 'Denne opgave erstatter $target';
  }

  @override
  String listenEpisodeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString episoder',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String get listenOpenInSpotify => 'Åbn i Spotify';

  @override
  String listenPlayedFor(String duration) {
    return 'Afspillet i $duration';
  }

  @override
  String listenSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString sange',
      one: '1 sang',
    );
    return '$_temp0';
  }

  @override
  String get listPaneHideTooltip => 'Skjul liste';

  @override
  String get listPaneShowTooltip => 'Vis liste';

  @override
  String get lockdownMenuActiveHeader => 'Låst';

  @override
  String get lockdownMenuClear => 'Ophæv låsning';

  @override
  String get lockdownMenuHeader => 'Lås til en kategori';

  @override
  String get lockdownMenuNoCategories => 'Ingen kategorier endnu';

  @override
  String get lockdownMenuSemanticsLabel => 'Låsemenu';

  @override
  String get logbookEmptyHint =>
      'Opret din første post for at begynde at skrive dagbog.';

  @override
  String get logbookEmptyTitle => 'Din logbog er tom';

  @override
  String get logbookNewEntriesHint => 'Nye poster åbnes her.';

  @override
  String get logbookNoMatchesHint =>
      'Juster din søgning eller dine filtre for at se mere.';

  @override
  String get logbookNoMatchesTitle => 'Ingen poster matcher';

  @override
  String get loggingDomainAgentRuntime => 'Agentens runtime';

  @override
  String get loggingDomainAgentWorkflow => 'Agentarbejdsgang';

  @override
  String get loggingDomainAi => 'AI';

  @override
  String get loggingDomainCalendar => 'Kalender og tid';

  @override
  String get loggingDomainChat => 'Chat';

  @override
  String get loggingDomainDailyOs => 'Daily OS';

  @override
  String get loggingDomainDatabase => 'Database';

  @override
  String get loggingDomainGeneral => 'Generelt';

  @override
  String get loggingDomainHabits => 'Vaner';

  @override
  String get loggingDomainHealth => 'Helbred';

  @override
  String get loggingDomainLabels => 'Etiketter';

  @override
  String get loggingDomainLocation => 'Placering';

  @override
  String get loggingDomainNavigation => 'Navigation';

  @override
  String get loggingDomainNotifications => 'Notifikationer';

  @override
  String get loggingDomainOnboarding => 'Onboarding & FTUE';

  @override
  String get loggingDomainPersistence => 'Persistens';

  @override
  String get loggingDomainRatings => 'Vurderinger';

  @override
  String get loggingDomainScreenshots => 'Skærmbilleder';

  @override
  String get loggingDomainSettings => 'Indstillinger';

  @override
  String get loggingDomainSpeech => 'Tale og lyd';

  @override
  String get loggingDomainSync => 'Sync';

  @override
  String get loggingDomainTasks => 'Opgaver & tjeklister';

  @override
  String get loggingDomainTheming => 'Tematisering';

  @override
  String get loggingDomainWhatsNew => 'Hvad er nyt';

  @override
  String get maintenanceCheckIntegrity => 'Tjek databasens integritet';

  @override
  String get maintenanceCheckIntegrityDescription =>
      'Kontrollér, at databasefilerne er intakte';

  @override
  String maintenanceCheckIntegrityFailed(String databases) {
    return 'Problemer fundet i: $databases.';
  }

  @override
  String maintenanceCheckIntegrityOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count databaser er intakte.',
      one: 'Databasen er intakt.',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfill => 'Dyb tilbagefyldning';

  @override
  String maintenanceDeepBackfillComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poster listet til dine andre enheder',
      one: '1 post listet til dine andre enheder',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfillConfirm => 'Ja, start';

  @override
  String get maintenanceDeepBackfillDescription =>
      'Sammenlign alle poster med dine andre enheder, og udfyld hullerne';

  @override
  String get maintenanceDeepBackfillMessage =>
      'Dette sender en liste over alle poster på denne enhed, også slettede, til dine andre enheder. Hver af dem sammenligner den med sine egne poster, beder om det, den mangler, og sender det tilbage, som denne enhed mangler. Dine andre enheder skal være online for at svare.';

  @override
  String maintenanceDeepBackfillProgress(int advertised, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'poster',
      one: 'post',
    );
    return '$advertised af $total $_temp0 listet';
  }

  @override
  String get maintenanceDeleteAgentDb => 'Slet agentdatabase';

  @override
  String get maintenanceDeleteAgentDbDescription =>
      'Slet agenternes database og genstart appen';

  @override
  String get maintenanceDeleteDatabaseConfirm => 'Ja, slet databasen';

  @override
  String maintenanceDeleteDatabaseQuestion(String databaseName) {
    return 'Er du sikker på, at du vil slette $databaseName Database?';
  }

  @override
  String get maintenanceDeleteEditorDb => 'Slet editordatabase';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Slet editor drafts-database';

  @override
  String get maintenanceDeleteSyncDb => 'Slet synkroniseringsdatabase';

  @override
  String get maintenanceDeleteSyncDbDescription =>
      'Slet synkroniseringsdatabase';

  @override
  String get maintenanceGenerateEmbeddings => 'Generer indlejringer';

  @override
  String get maintenanceGenerateEmbeddingsCategories => 'Kategorier';

  @override
  String get maintenanceGenerateEmbeddingsConfirm => 'Ja, generer';

  @override
  String get maintenanceGenerateEmbeddingsDescription =>
      'Generer embeddings for poster i udvalgte kategorier';

  @override
  String maintenanceGenerateEmbeddingsProgress(
    int processed,
    int total,
    int embedded,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$processed / $total entries ($embedded indlejret)',
      one: '$processed / $total post ($embedded indlejret)',
    );
    return '$_temp0';
  }

  @override
  String get maintenancePopulatePhaseAgentEntities =>
      'Behandlingsagent-enheder...';

  @override
  String get maintenancePopulatePhaseAgentLinks =>
      'Behandlingsagent-forbindelser...';

  @override
  String get maintenancePopulatePhaseJournal =>
      'Behandler journalindførsler...';

  @override
  String get maintenancePopulatePhaseLinks => 'Behandler indgangslinks...';

  @override
  String get maintenancePopulateSequenceLog =>
      'Udfyld synkroniseringssekvenslogen';

  @override
  String maintenancePopulateSequenceLogComplete(int count) {
    return '$count indekserede opslag';
  }

  @override
  String get maintenancePopulateSequenceLogConfirm => 'Ja, udfyld';

  @override
  String get maintenancePopulateSequenceLogDescription =>
      'Indekser eksisterende poster for backfill-støtte';

  @override
  String get maintenancePopulateSequenceLogMessage =>
      'Dette scanner alle journalposter og tilføjer dem til synkroniseringssekvensloggen. Dette muliggør backfill-svar for poster, der er oprettet før denne funktion blev tilføjet.';

  @override
  String get maintenancePurgeDeleted => 'Rens slettede elementer';

  @override
  String get maintenancePurgeDeletedConfirm => 'Ja, rens ud i alt';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Rens alle slettede elementer permanent';

  @override
  String get maintenancePurgeDeletedMessage =>
      'Er du sikker på, at du vil slette alle slettede elementer? Denne handling kan ikke gøres om.';

  @override
  String get maintenancePurgeSentOutbox => 'Rens gamle udsendte udbakke-varer';

  @override
  String get maintenancePurgeSentOutboxConfirm => 'Ja, ryd op';

  @override
  String get maintenancePurgeSentOutboxDescription =>
      'Slet sendte udbakke-rækker, der er ældre end 7 dage, og genindvind disken';

  @override
  String get maintenancePurgeSentOutboxQuestion =>
      'Udfyldte udbakke-varer ældre end 7 dage? Dette sletter allerede sendte rækker i chunks og kører VACUUM for at genvinde disken. Ventende og fejlposter gemmes.';

  @override
  String get maintenanceRecreateFts5 => 'Genskab fuldtekstindeks';

  @override
  String get maintenanceRecreateFts5Confirm => 'Ja, genskab indekset';

  @override
  String get maintenanceRecreateFts5Description =>
      'Genskab fuldtekst-søgeindeks';

  @override
  String get maintenanceRecreateFts5Message =>
      'Er du sikker på, at du vil genskabe fuldtekstindekset? Det kan tage noget tid.';

  @override
  String get maintenanceRepairScreenshotPaths => 'Reparer skærmbilledlager';

  @override
  String get maintenanceRepairScreenshotPathsDescription =>
      'Flyt skærmbilleder, som ældre versioner gemte, til den korrekte mappe, så AI-billedanalyse kan læse dem.';

  @override
  String maintenanceRepairScreenshotPathsResult(
    int repaired,
    int missing,
    int conflicts,
    int failed,
  ) {
    return 'Reparation af skærmbilleder fuldført: $repaired rettet, $missing mangler, $conflicts konflikter, $failed mislykkedes.';
  }

  @override
  String get maintenanceRestoreMissingSleep => 'Gendan manglende søvn';

  @override
  String get maintenanceRestoreMissingSleepDescription =>
      'Genskaber den lette søvn fra tidligere nætter, som en ældre version udelod fra diagrammet Sover.';

  @override
  String maintenanceRestoreMissingSleepResult(
    int created,
    int scanned,
    int failed,
  ) {
    return 'Søvn gendannet: $created tilføjet ud af $scanned kontrolleret, $failed mislykkedes.';
  }

  @override
  String get maintenanceReSync => 'Beskedhistorik';

  @override
  String get maintenanceReSyncAgentEntities => 'Agentenheder';

  @override
  String get maintenanceReSyncAgentLinks => 'Agentlinks';

  @override
  String get maintenanceReSyncCompleteDescription =>
      'Dine andre enheder modtager dem, når synkroniseringen har indhentet det forsømte.';

  @override
  String get maintenanceReSyncCompleteTitle => 'Beskeder sat i kø';

  @override
  String get maintenanceReSyncCustom => 'Tilpasset';

  @override
  String get maintenanceReSyncDescription =>
      'Sæt beskeder i kø til dine andre enheder';

  @override
  String get maintenanceReSyncEntityTypes => 'Enhedstyper';

  @override
  String get maintenanceReSyncEverything => 'Alt';

  @override
  String get maintenanceReSyncFailed =>
      'Beskederne kunne ikke sættes i kø. Prøv igen.';

  @override
  String get maintenanceReSyncInvalidRange => 'Start skal være før slut';

  @override
  String get maintenanceReSyncJournalEntities => 'Tidsskriftsenheder';

  @override
  String get maintenanceReSyncLast30Days => 'Seneste 30 dage';

  @override
  String maintenanceReSyncPartialDescription(int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed poster mislykkedes. Prøv kun de poster igen.',
      one: '1 post mislykkedes. Prøv kun den post igen.',
    );
    return '$_temp0';
  }

  @override
  String maintenanceReSyncPartialTitle(int succeeded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'beskeder',
      one: 'besked',
    );
    return '$succeeded af $total $_temp0 sat i kø';
  }

  @override
  String get maintenanceReSyncRetryFailed => 'Prøv mislykkede poster igen';

  @override
  String get maintenanceReSyncSelectAtLeastOne => 'Vælg mindst én enhedstype';

  @override
  String get maintenanceReSyncSending => 'Forbereder beskeder';

  @override
  String get maintenanceReSyncStart => 'Start';

  @override
  String get maintenanceSyncDefinitions =>
      'Synkroniser målbare ting, dashboards, vaner, kategorier, AI-indstillinger';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Synkroniser målbare ting, dashboards, vaner, kategorier og AI-indstillinger';

  @override
  String markdownRemoteImageBlocked(String host) {
    return 'Billede fra $host blev ikke indlæst';
  }

  @override
  String get matrixStatsConflicts => 'Konflikter';

  @override
  String get matrixStatsCopyDiagnostics => 'Kopier Diagnostik';

  @override
  String get matrixStatsCopyDiagnosticsTooltip =>
      'Kopier synkroniseringsdiagnostik til udklipsholderen';

  @override
  String get matrixStatsDbApplied => 'DB Applied';

  @override
  String get matrixStatsDbApply => 'DB Ansøg';

  @override
  String get matrixStatsDbIgnoredVectorClock => 'DB ignoreret (VectorClock)';

  @override
  String get matrixStatsDbMissingBase => 'DB Manglende Basis';

  @override
  String matrixStatsDbMissingBaseValue(Object count) {
    return 'DB Manglende Basis: $count';
  }

  @override
  String get matrixStatsDiagnostics => 'Diagnostik';

  @override
  String matrixStatsDroppedByType(Object type) {
    return 'Droppet ($type)';
  }

  @override
  String get matrixStatsEntryLinkNoops => 'EntryLink No-ops';

  @override
  String get matrixStatsForceRescan => 'Force Rescan';

  @override
  String get matrixStatsForceRescanTooltip => 'Force-scan og indhent nu';

  @override
  String get matrixStatsLastIgnored => 'Sidst ignoreret:';

  @override
  String get matrixStatsLegendTooltip =>
      'Legende:\n• dbApplied = skrevne databaserækker\n• dbIgnoredByVectorClock = ældre eller identiske indkommende data ignoreret af databasen\n• conflictsCreated = samtidige vektorure logget\n• dbMissingBase = sprunget over mens en manglende afhængighed afventes\n• dbEntryLinkNoop = link findes allerede, intet skrevet\n• droppedByType.<type> = frasorteringer pr. type efter forsøg eller ignorering af ældre beskeder\n• queueActive = indkommende hændelser der stadig venter på at blive anvendt\n• signalConnectivity = synkroniseringspuf efter at forbindelsen kom tilbage';

  @override
  String get matrixStatsQueueActive => 'Kø (aktiv)';

  @override
  String get matrixStatsRefresh => 'Opfrisk';

  @override
  String get matrixStatsRefreshDiagnosticsTooltip => 'Opdater diagnostik';

  @override
  String get matrixStatsRetryNow => 'Prøv igen nu';

  @override
  String get matrixStatsRetryNowTooltip => 'Prøv igen ventende fejl nu';

  @override
  String get matrixStatsSignals => 'Signaler';

  @override
  String get matrixStatsSignalsConnectivity => 'Signaler (forbindelse)';

  @override
  String get matrixStatsTopKpis => 'Top KPI\'er';

  @override
  String get measurableChoiceNotFound => 'Fjernet valg';

  @override
  String get measurableDeleteConfirm => 'Ja, slet denne målbare værdi';

  @override
  String get measurableDeleteQuestion =>
      'Vil du slette denne målbare datatype?';

  @override
  String get measurableNotFound => 'Målbar ikke fundet';

  @override
  String get measurementChoicePrompt => 'Vælg ét';

  @override
  String measurementChoiceSelectSemantic(String title) {
    return 'Vælg $title';
  }

  @override
  String get measurementCommentHint => 'Tilføj en note (valgfrit)';

  @override
  String get measurementCommentSemantic => 'Kommentar, valgfrit';

  @override
  String measurementObservedAtChangeSemantic(String dateTime) {
    return 'Observeret ved $dateTime. Skift dato og tidspunkt.';
  }

  @override
  String get measurementQuickAddLabel => 'Hurtig log';

  @override
  String measurementQuickLogSemantic(String value) {
    return 'Log $value straks';
  }

  @override
  String get measurementSaveError =>
      'Kunne ikke gemme denne måling. Prøv igen.';

  @override
  String get measurementSetObservedAtNowSemantic =>
      'Sæt dato og tidspunkt for observeret til nu';

  @override
  String get measurementTimeLabel => 'Tidspunkt';

  @override
  String measurementValueSemantic(String measurable) {
    return 'Værdi for $measurable';
  }

  @override
  String get mediaShowInFileExplorerAction => 'Vis i Filfinder';

  @override
  String get mediaShowInFilesAction => 'Vis i filer';

  @override
  String get mediaShowInFinderAction => 'Vis i Finder';

  @override
  String get medicationChoose => 'Vælg i Apple Sundhed';

  @override
  String get medicationDose => 'Sædvanlig dosis om dagen';

  @override
  String get medicationFailed => 'Medicinen kunne ikke læses. Prøv igen.';

  @override
  String get medicationHelp =>
      'Vælg den medicin, vanen handler om, og angiv din sædvanlige dosis. Vanen krydses af, når al medicinen er taget den dag.';

  @override
  String get medicationNone =>
      'Lotti kan ikke se nogen medicin endnu. Vælg i Apple Sundhed, hvad den må læse.';

  @override
  String get medicationTitle => 'Medicin fra Apple Sundhed';

  @override
  String get modalityAudioDescription => 'Lydbehandlingsmuligheder';

  @override
  String get modalityAudioName => 'Lyd';

  @override
  String get modalityImageDescription => 'Billedbehandlingsmuligheder';

  @override
  String get modalityImageName => 'Billede';

  @override
  String get modalityTextDescription => 'Tekstbaseret indhold og behandling';

  @override
  String get modalityTextName => 'Tekst';

  @override
  String get modelAddPageTitle => 'Tilføj model';

  @override
  String get modelChoiceAnswerer => 'Hvem svarer?';

  @override
  String modelChoiceAnswers(String model) {
    return '$model svarer';
  }

  @override
  String get modelChoiceInTheCloud => 'I skyen';

  @override
  String get modelChoiceOnThisDevice => 'På denne enhed';

  @override
  String get modelChoiceRunsHere => 'kører på denne enhed';

  @override
  String modelChoiceSentTo(String provider) {
    return 'sendes til $provider';
  }

  @override
  String get modelChoiceUsual => 'din sædvanlige model';

  @override
  String get modelChoiceWriter => 'Hvem skriver det?';

  @override
  String get modelEditBackTooltip => 'Tilbage';

  @override
  String get modelEditDescriptionHint => 'Beskriv denne model';

  @override
  String get modelEditDescriptionLabel => 'Beskrivelse';

  @override
  String get modelEditDisplayNameHint => 'Et venligt navn til denne model';

  @override
  String get modelEditDisplayNameLabel => 'Visningsnavn';

  @override
  String get modelEditFunctionCallingDescription =>
      'Denne model understøtter funktions- og værktøjskald.';

  @override
  String get modelEditFunctionCallingLabel => 'Funktionskald';

  @override
  String get modelEditGeminiThinkingModeLabel => 'Gemini-tænketilstand';

  @override
  String get modelEditInputModalitiesHint => 'Vælg inputtyper';

  @override
  String get modelEditInputModalitiesLabel => 'Inputmodaliteter';

  @override
  String get modelEditLoadError => 'Kunne ikke indlæse modelkonfiguration';

  @override
  String get modelEditMaxTokensHint =>
      'Valgfrit — lad det stå tomt for ubegrænset';

  @override
  String get modelEditMaxTokensLabel => 'Maks fuldførelsestokens';

  @override
  String get modelEditModalityNoneSelected => 'Ingen udvalgt';

  @override
  String get modelEditOutputModalitiesHint => 'Vælg outputtyper';

  @override
  String get modelEditOutputModalitiesLabel => 'Outputmodaliteter';

  @override
  String get modelEditPageTitle => 'Rediger model';

  @override
  String get modelEditProviderHint => 'Vælg en udbyder';

  @override
  String get modelEditProviderLabel => 'Udbyder';

  @override
  String get modelEditProviderModelIdHint => 'f.eks. GPT-4-turbo';

  @override
  String get modelEditProviderModelIdLabel => 'Udbydermodel-ID';

  @override
  String get modelEditReasoningDescription =>
      'Denne model kan tænke, før den svarer. For understøttede modeller vælger du i profilen, hvor meget.';

  @override
  String get modelEditReasoningLabel => 'Kan tænke';

  @override
  String get modelEditSectionCapabilities => 'Kapaciteter';

  @override
  String get modelEditSectionIdentity => 'Identitet';

  @override
  String modelManagementSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ler',
      one: '',
    );
    return '$count model$_temp0 valgt';
  }

  @override
  String get momentAnswerHint => 'Tag dig god tid';

  @override
  String get momentAnswerLabel => 'Dit svar';

  @override
  String get momentAnswerNotSaved => 'Dit svar er ikke gemt.';

  @override
  String get momentAnswerSave => 'Gem indlæg';

  @override
  String momentMissingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personer kunne ikke tilføjes',
      one: '1 person kunne ikke tilføjes',
    );
    return '$_temp0';
  }

  @override
  String momentMissingPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos eller videoer kunne ikke tilføjes',
      one: '1 foto eller video kunne ikke tilføjes',
    );
    return '$_temp0';
  }

  @override
  String momentNoteMood(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'veryUnpleasant': 'meget ubehageligt',
        'unpleasant': 'ubehageligt',
        'slightlyUnpleasant': 'lidt ubehageligt',
        'slightlyPleasant': 'lidt behageligt',
        'pleasant': 'behageligt',
        'veryPleasant': 'meget behageligt',
        'other': 'neutralt',
      },
    );
    return 'Humør: $_temp0';
  }

  @override
  String momentNotePlace(String places) {
    return 'Sted: $places';
  }

  @override
  String get momentNotesLabel => 'Vil du tilføje noget?';

  @override
  String momentNoteSteps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString skridt',
      one: '1 skridt',
    );
    return '$_temp0';
  }

  @override
  String momentNoteWith(String names) {
    return 'Med: $names';
  }

  @override
  String get momentNoteWorkout => 'Træning';

  @override
  String get momentNotSaved => 'Kladden er ikke gemt.';

  @override
  String momentPhotoRemove(int number) {
    return 'Udelad foto $number';
  }

  @override
  String get momentPick => 'Vælg et øjeblik';

  @override
  String get momentPickFailed => 'Forslagene kunne ikke åbnes';

  @override
  String get momentPickHint =>
      'Fra Apples dagbogsforslag. Lotti ser kun det, du vælger.';

  @override
  String get momentPicturesTitle => 'Fotos og videoer';

  @override
  String get momentPlaceOnMap => 'Et sted på kortet';

  @override
  String get momentPlaceRemove => 'Udelad stedet';

  @override
  String get momentQuestionTitle => 'Et spørgsmål til dig';

  @override
  String get momentReopen => 'Åbn igen';

  @override
  String momentSaving(int number, int total) {
    return 'Tilføjer $number af $total';
  }

  @override
  String momentVideoRemove(int number) {
    return 'Udelad video $number';
  }

  @override
  String get momentWhoIsComing => 'Hvem kommer?';

  @override
  String get multiSelectAddButton => 'Tilføj';

  @override
  String multiSelectAddButtonWithCount(int count) {
    return 'Tilføj ($count)';
  }

  @override
  String get multiSelectNoItemsFound => 'Ingen genstande fundet';

  @override
  String get navSidebarCloseLabel => 'Luk navigationen';

  @override
  String get navSidebarManualBrowserHint => 'Åbner i din browser';

  @override
  String get navSidebarManualLabel => 'Manual';

  @override
  String get navSidebarOpenLabel => 'Åbn navigationen';

  @override
  String get navSidebarRecentsClear => 'Ryd';

  @override
  String get navSidebarRecentsClearSemantics => 'Ryd seneste søgninger';

  @override
  String navSidebarRecentSearchSemantics(String destination, String query) {
    return 'Søg efter $query i $destination';
  }

  @override
  String get navSidebarRecentsTitle => 'Seneste';

  @override
  String get navTabTitleCalendar => 'DailyOS';

  @override
  String get navTabTitleEvents => 'Begivenheder';

  @override
  String get navTabTitleGoals => 'Mål';

  @override
  String get navTabTitleHabits => 'Vaner';

  @override
  String get navTabTitleInsights => 'Indsigter';

  @override
  String get navTabTitleJournal => 'Logbog';

  @override
  String get navTabTitlePeople => 'Personer';

  @override
  String get navTabTitleProjects => 'Projekter';

  @override
  String get navTabTitleSettings => 'Indstillinger';

  @override
  String get navTabTitleTasks => 'Opgaver';

  @override
  String get nestedAiResponsesLoadFailed =>
      'AI-resultaterne for denne post blev ikke indlæst.';

  @override
  String get noDefaultLanguage => 'Intet standardsprog';

  @override
  String get noTasksFound => 'Ingen opgaver fundet';

  @override
  String get noTasksToLink => 'Ingen opgaver tilgængelige at linke';

  @override
  String get notificationBellEmptySemantics =>
      'Notifikationer, ingen ulæste advarsler';

  @override
  String get notificationBellTooltip => 'Notifikationer';

  @override
  String notificationBellUnseenSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'advarsler',
      one: 'advarsel',
    );
    return 'Notifikationer, $count ulæste $_temp0';
  }

  @override
  String get notificationBellVoiceNotesSemantics =>
      'Notifikationer, stemmenoter venter';

  @override
  String get notificationChannelRemindersDescription =>
      'Påmindelser om kontakt, vanepåmindelser og beskeder fra Lotti.';

  @override
  String get notificationChannelRemindersName => 'Påmindelser';

  @override
  String get notificationInboxDismiss => 'Afvis notifikation';

  @override
  String get notificationInboxEmpty => 'Du er helt ajour.';

  @override
  String get notificationInboxError => 'Kunne ikke indlæse notifikationer.';

  @override
  String get notificationInboxTitle => 'Notifikationer';

  @override
  String get notificationSuggestionAttentionBodyFallback =>
      'Åbn opgaven for at gennemgå.';

  @override
  String notificationSuggestionAttentionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count forslag kræver din opmærksomhed',
      one: '1 forslag kræver din opmærksomhed',
    );
    return '$_temp0';
  }

  @override
  String get nudgeBannerDismissForDay => 'Skjul resten af dagen';

  @override
  String nudgeBannerDockPageLabel(int index, int count) {
    return 'Vis banner $index af $count';
  }

  @override
  String get nudgeBannerRateLabel => 'Bedøm';

  @override
  String get nudgeBannerRateTooltip => 'Bedøm dette banner';

  @override
  String get nudgeBannerRatingSkip => 'Spring over';

  @override
  String get nudgeBannerRatingTitle => 'Hvordan var dette banner?';

  @override
  String get nudgeBannerSnoozeEightHours => '8 timer';

  @override
  String get nudgeBannerSnoozeLabel => 'Udsæt';

  @override
  String get nudgeBannerSnoozeOneHour => '1 time';

  @override
  String get nudgeBannerSnoozePrompt => 'Hvornår skal det vises igen?';

  @override
  String get nudgeBannerSnoozeSixHours => '6 timer';

  @override
  String get nudgeBannerSnoozeThreeHours => '3 timer';

  @override
  String get nudgeBannerSnoozeTitle => 'Udsæt banner';

  @override
  String get onboardingApiKeyConnecting => 'Forbinder...';

  @override
  String get onboardingApiKeyEnterKeyHint =>
      'Indtast en gyldig nøgle for at fortsætte.';

  @override
  String get onboardingApiKeyError =>
      'Kunne ikke få forbindelse. Tjek din nøgle og prøv igen.';

  @override
  String get onboardingApiKeyField => 'API-nøgle';

  @override
  String get onboardingApiKeyGetKeyAt => 'Få en nøgle på';

  @override
  String get onboardingApiKeyHide => 'Skjul nøgle';

  @override
  String get onboardingApiKeyInvalid =>
      'Den nøgle blev afvist. Dobbelttjek det og indsæt det igen.';

  @override
  String get onboardingApiKeyLocalNote =>
      'Kører på din enhed — ingen nøgle nødvendig.';

  @override
  String get onboardingApiKeyLocalTitle => 'Lad mig finde den på din enhed.';

  @override
  String get onboardingApiKeyNoKeyHelp =>
      'Ny her? Log ind, opret en API-nøgle, og indsæt den så — gratis at starte med.';

  @override
  String get onboardingApiKeyProviderCaption => 'Din udbyder';

  @override
  String get onboardingApiKeyReveal => 'Show-nøgle';

  @override
  String get onboardingApiKeyTitle => 'Indsæt din API-nøgle';

  @override
  String onboardingApiKeyUnreachable(String providerName) {
    return 'Kunne ikke nå $providerName. Tjek nøglen eller din forbindelse og prøv igen.';
  }

  @override
  String get onboardingApiKeyVerifiedText =>
      'Fortsæt, så sætter jeg det hele op for dig.';

  @override
  String get onboardingApiKeyVerifiedTitle => 'Det virker';

  @override
  String get onboardingApiKeyVerifying => 'Bekræfter...';

  @override
  String get onboardingCaptureThinking => 'At gøre dine ord til en opgave...';

  @override
  String get onboardingCategoryAddOwn => 'Tilføj din egen';

  @override
  String get onboardingCategoryContinue => 'Fortsæt';

  @override
  String get onboardingCategoryExplanation =>
      'Hvert område af dit liv får sit eget rum.';

  @override
  String get onboardingCategoryFamily => 'Familie';

  @override
  String get onboardingCategoryFitness => 'Fitness';

  @override
  String get onboardingCategoryFriends => 'Venner';

  @override
  String get onboardingCategoryPickOne =>
      'Vælg mindst ét område for at fortsætte.';

  @override
  String get onboardingCategoryResolution => 'Sæt et forsæt';

  @override
  String get onboardingCategoryTitle => 'Hvor skal din AI fungere?';

  @override
  String get onboardingCategoryWhy => 'Hvorfor områder?';

  @override
  String onboardingCategoryWhyDetail(String provider) {
    return 'Hvert område kan bruge sin egen AI. $provider vil drive de områder, du vælger her — senere kan du give forskellige områder forskellige AI\'er.';
  }

  @override
  String get onboardingCategoryWork => 'Værk';

  @override
  String get onboardingCompanionGreeting => 'Hej, jeg er Lotti.';

  @override
  String get onboardingCompanionOneKey =>
      'Fortæl mig, hvad du har på hjerte, så laver jeg det om til en plan. Jeg skal kun bruge én nøgle.';

  @override
  String onboardingConnectContinueWith(String provider) {
    return 'Fortsæt med $provider';
  }

  @override
  String get onboardingConnectGeminiName => 'Gemini';

  @override
  String get onboardingConnectGeminiTagline => 'USA';

  @override
  String get onboardingConnectGuide =>
      'Jeg ville vælge Mistral: med den ene nøgle kan jeg tænke, skrive det ned, du siger, og læse højt for dig.';

  @override
  String get onboardingConnectHideOtherProviders => 'Skjul andre udbydere';

  @override
  String get onboardingConnectKeyNote =>
      'En nøgle er en slags adgangskode til en AI-tjeneste.';

  @override
  String get onboardingConnectMistralName => 'Mistral';

  @override
  String get onboardingConnectMistralPitch =>
      'Én nøgle til tænkning, transskription og stemme · hostet i EU';

  @override
  String get onboardingConnectMistralTagline => 'Den Europæiske Union';

  @override
  String get onboardingConnectNotSure => 'Mistral er den anbefalede standard.';

  @override
  String get onboardingConnectOllamaName => 'Ollama';

  @override
  String get onboardingConnectOneKeyTitle => 'Én nøgle er alt, der skal til';

  @override
  String get onboardingConnectOpenAiName => 'OpenAI';

  @override
  String get onboardingConnectOtherProviders => 'Andre udbydere';

  @override
  String get onboardingConnectQwenName => 'Qwen';

  @override
  String get onboardingConnectQwenTagline => 'Kina';

  @override
  String get onboardingConnectRecommended => 'Anbefalet';

  @override
  String get onboardingConnectTinyAsrTagline =>
      'På denne enhed · tale til tekst';

  @override
  String get onboardingFirstTaskCreatedTitle => 'Din første opgave er klar';

  @override
  String get onboardingFirstTaskTitle => 'Lav din første opgave';

  @override
  String get onboardingFirstWordsQuiet =>
      'Vi er forbundet, og jeg kan hjælpe dig.';

  @override
  String get onboardingFirstWordsVoiced => 'Sådan, nu kan du også høre mig!';

  @override
  String get onboardingMetricsActiveDays => 'Aktive dage';

  @override
  String get onboardingMetricsActiveDaysInFirstSeven =>
      'Aktive dage i de første 7';

  @override
  String get onboardingMetricsBaselineCohort => 'Baseline-kohorte (før FTUE)';

  @override
  String get onboardingMetricsInstallFirstSeenUtc =>
      'Installer først set (UTC)';

  @override
  String get onboardingMetricsNo => 'Nej';

  @override
  String get onboardingMetricsReachedRealAha => 'Nåede rigtigt aha';

  @override
  String get onboardingMetricsYes => 'Ja';

  @override
  String get onboardingSpeechModelLanguage => 'Sproget, du taler';

  @override
  String get onboardingSpeechModelText =>
      'Med TinyASR skriver jeg det ned, du siger, på denne enhed og på ét sprog. Til alt det andet, jeg gør med AI, kan du senere tilføje en anden udbyder i Indstillinger.';

  @override
  String get onboardingSpeechModelTitle => 'Ingen nøgle, kun én download.';

  @override
  String onboardingStageProgress(int current, int total) {
    return 'Trin $current af $total';
  }

  @override
  String get onboardingTaskGuideCreatedText =>
      'Sådan fungerer alle opgaver. Du kan redigere alt i den.';

  @override
  String get onboardingTaskGuideDismiss => 'Forstået';

  @override
  String get onboardingTaskGuideInviteText =>
      'Tryk på mikrofonen nedenfor, og sig, hvad der skal gøres. Jeg gør dine ord til en titel og trin.';

  @override
  String get onboardingTaskGuideInviteTitle =>
      'Lad os oprette din første opgave';

  @override
  String get onboardingTaskGuideListeningText =>
      'Sig, hvad der skal gøres, og stop så optagelsen.';

  @override
  String get onboardingTaskGuideListeningTitle => 'Jeg lytter';

  @override
  String get onboardingTaskGuideThinkingText =>
      'Titlen og mine forslag dukker op her om et øjeblik. Du kan også selv skrive en titel.';

  @override
  String get onboardingWelcomeConnectButton => 'Vælg din AI-hjerne';

  @override
  String get onboardingWelcomeMessage =>
      'Forbind din AI-hjerne, sig derefter en tanke og se den blive en struktureret opgave.';

  @override
  String get onboardingWelcomeOneKeyButton => 'Kom i gang med én nøgle';

  @override
  String get onboardingWelcomeSettingsNote =>
      'Du kan ændre det hele senere i Indstillinger.';

  @override
  String get onboardingWelcomeSkipButton => 'Se dig omkring først';

  @override
  String get onboardingWelcomeStepAreas => 'Vælg dine områder';

  @override
  String get onboardingWelcomeStepAreasDetail =>
      'Hver del af dit liv får sit eget rum';

  @override
  String get onboardingWelcomeStepKey => 'Tilslut én nøgle';

  @override
  String get onboardingWelcomeStepKeyDetail =>
      'Så jeg kan tænke, lytte og læse højt';

  @override
  String get onboardingWelcomeStepsCaption => 'Tre ting, så er du i gang';

  @override
  String get onboardingWelcomeStepTaskDetail =>
      'Sig én ting, og se den blive til en opgave';

  @override
  String get onboardingWelcomeTitle => 'Tal. Lotti gør det til en plan.';

  @override
  String get optionalCategoryLabel => 'Kategori (valgfrit)';

  @override
  String get outboxActionRemove => 'Fjern';

  @override
  String get outboxActionRetry => 'Nyt forsøg';

  @override
  String get outboxFailedReassurance =>
      'Den er stadig gemt på denne enhed — den synkroniseres, når problemet er løst.';

  @override
  String get outboxFilterFailed => 'Mislykkedes';

  @override
  String get outboxFilterWaiting => 'Venter';

  @override
  String get outboxMonitorAttachmentLabel => 'Vedhæftning';

  @override
  String get outboxMonitorDelete => 'Slet';

  @override
  String get outboxMonitorDeleteConfirmLabel => 'Slet';

  @override
  String get outboxMonitorDeleteConfirmMessage =>
      'Er du sikker på, at du vil slette dette synkroniseringselement? Denne handling kan ikke gøres om.';

  @override
  String get outboxMonitorDeleteFailed =>
      'Sletning mislykkedes. Prøv venligst igen.';

  @override
  String get outboxMonitorDeleteSuccess => 'Genstanden slettet';

  @override
  String get outboxMonitorEmptyDescription =>
      'Der er ingen synkroniseringselementer i denne visning.';

  @override
  String get outboxMonitorEmptyTitle => 'Udboksen er fri';

  @override
  String get outboxMonitorFetchFailed =>
      'Kunne ikke loade outboxen. Træk for at opdatere og prøv igen.';

  @override
  String get outboxMonitorLabelError => 'fejl';

  @override
  String get outboxMonitorLabelPending => 'Afventer';

  @override
  String get outboxMonitorLabelSent => 'sendt';

  @override
  String get outboxMonitorLabelSuccess => 'Succes';

  @override
  String get outboxMonitorNoAttachment => 'ingen tilknytning';

  @override
  String get outboxMonitorPayloadSizeLabel => 'Størrelse';

  @override
  String get outboxMonitorRetries => 'Forsøg igen';

  @override
  String get outboxMonitorRetriesLabel => 'Forsøg';

  @override
  String get outboxMonitorRetry => 'Forsøg igen';

  @override
  String get outboxMonitorRetryConfirmLabel => 'Prøv igen nu';

  @override
  String get outboxMonitorRetryConfirmMessage =>
      'Prøv dette synkroniseringselement igen nu?';

  @override
  String get outboxMonitorRetryFailed =>
      'Forsøg mislykkedes. Prøv venligst igen.';

  @override
  String get outboxMonitorRetryQueued => 'Omprøvning planlagt';

  @override
  String get outboxMonitorSubjectLabel => 'Emne';

  @override
  String get outboxMonitorVolumeChartTitle => 'Daglig synkroniseringsvolumen';

  @override
  String get outboxRemoveConfirmMessage =>
      'Denne ændring er endnu ikke synkroniseret. Hvis jeg fjerner den her, vil den ikke nå dine andre enheder. Den bliver på denne enhed.';

  @override
  String get outboxRemoveConfirmTitle => 'Fjern fra køen?';

  @override
  String get outboxRetryAll => 'Prøv alle igen';

  @override
  String get outboxShowDetails => 'Tekniske detaljer i programmet';

  @override
  String get outboxStatusFailed => 'Kunne ikke sende';

  @override
  String get outboxStatusSending => 'Sender';

  @override
  String get outboxStatusSent => 'Sendt';

  @override
  String get outboxStatusWaiting => 'Venter på at sende';

  @override
  String outboxSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count genstande kunne ikke sende',
      one: '1 genstand kunne ikke sende',
    );
    return '$_temp0';
  }

  @override
  String outboxSummaryOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count genstande vil blive sendt, når du genforbinder',
      one: '1 genstand vil blive sendt, når du genforbinder',
    );
    return '$_temp0';
  }

  @override
  String outboxSummarySending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sender $count genstande... ',
      one: 'Sender 1 vare... ',
    );
    return '$_temp0';
  }

  @override
  String get outboxSummarySynced => 'Alt er synkroniseret';

  @override
  String outboxSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count genstande, der venter på at blive sendt',
      one: '1 genstand, der venter på at blive sendt',
    );
    return '$_temp0';
  }

  @override
  String outboxTriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prøvede $count gange',
      one: 'Prøvede én gang',
    );
    return '$_temp0';
  }

  @override
  String get panasCompletionText => 'Tak fordi du udfyldte PANAS!';

  @override
  String get panasCompletionTitle => 'Færdig';

  @override
  String get panasEmotionActive => 'Aktiv';

  @override
  String get panasEmotionAfraid => 'Bange';

  @override
  String get panasEmotionAlert => 'Advarsel';

  @override
  String get panasEmotionAshamed => 'Skamfuld';

  @override
  String get panasEmotionAttentive => 'Opmærksomt';

  @override
  String get panasEmotionDetermined => 'Beslutsomt';

  @override
  String get panasEmotionDistressed => 'Bekymret';

  @override
  String get panasEmotionEnthusiastic => 'Entusiastisk';

  @override
  String get panasEmotionExcited => 'Spændt';

  @override
  String get panasEmotionGuilty => 'Skyldig';

  @override
  String get panasEmotionHostile => 'Fjendtlig';

  @override
  String get panasEmotionInspired => 'Inspireret';

  @override
  String get panasEmotionInterested => 'Interesseret';

  @override
  String get panasEmotionIrritable => 'Irritabel';

  @override
  String get panasEmotionJittery => 'Nervøs';

  @override
  String get panasEmotionNervous => 'Nervøs';

  @override
  String get panasEmotionProud => 'Stolt';

  @override
  String get panasEmotionScared => 'Bange';

  @override
  String get panasEmotionStrong => 'Stærk';

  @override
  String get panasEmotionUpset => 'Overraskelse';

  @override
  String get panasInstructionFootnote =>
      'Watson, D., Clark, L. A., & Tellegen, A. (1988). Udvikling og validering af korte målinger af positiv og negativ effekt: PANAS-skalaerne. Journal of Personality and Social Psychology, 54(6), 1063–1070.';

  @override
  String get panasInstructionText =>
      'Angiv, i hvor høj grad du føler sådan lige nu, altså lige nu.\n\n1—Meget lidt eller slet ikke,\n2—Lidt,\n3—Moderat,\n4—En hel del,\n5—Ekstremt';

  @override
  String get panasInstructionTitle =>
      'Positive og Negative Affect Schedule (PANAS; Watson et al., 1988)';

  @override
  String get panasScaleALittle => 'Lidt';

  @override
  String get panasScaleExtremely => 'Ekstremt meget';

  @override
  String get panasScaleModerately => 'Moderat';

  @override
  String get panasScaleQuiteABit => 'En hel del';

  @override
  String get panasScaleVerySlightlyOrNotAtAll => 'Meget lidt eller slet ikke';

  @override
  String get privateLabel => 'Privat';

  @override
  String get privateSwitchDescription => 'Kun synlig, når private bidrag vises';

  @override
  String get projectActionAddTask => 'Tilføj opgave';

  @override
  String get projectActionArchive => 'Arkivér';

  @override
  String get projectActionDelete => 'Slet';

  @override
  String get projectActionEdit => 'Rediger projekt';

  @override
  String get projectAgentNotProvisioned =>
      'Der er endnu ikke udpeget nogen projektagent til dette projekt.';

  @override
  String get projectAgentSectionTitle => 'Agent';

  @override
  String get projectArchiveSuccess => 'Projekt arkiveret';

  @override
  String get projectBriefBlockedLabel => 'Blokeret:';

  @override
  String projectBriefBlockedMore(int count) {
    return '+$count mere';
  }

  @override
  String projectCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projekter',
      one: '$count projekt',
    );
    return '$_temp0';
  }

  @override
  String get projectCreateButton => 'Nyt projekt';

  @override
  String get projectCreateTitle => 'Opret projekt';

  @override
  String get projectDeleteConfirmBody =>
      'Projektet fjernes. Dets opgaver bliver i din journal.';

  @override
  String get projectDeleteConfirmTitle => 'Slet dette projekt?';

  @override
  String get projectDeleteFailed => 'Projektet kunne ikke slettes. Prøv igen.';

  @override
  String get projectDeleteSuccess => 'Projekt slettet';

  @override
  String get projectDetailTitle => 'Projektdetaljer';

  @override
  String get projectErrorCreateFailed => 'Fejloprettelse af projekt.';

  @override
  String get projectErrorLoadFailed => 'Manglende indlæsning af projektdata.';

  @override
  String get projectErrorLoadProjects => 'Fejlindlæsningsprojekter';

  @override
  String get projectErrorUpdateFailed =>
      'Fejlede i at opdatere projektet. Prøv venligst igen.';

  @override
  String get projectFilterLabel => 'Projekt';

  @override
  String get projectHealthBandAtRisk => 'På risiko';

  @override
  String get projectHealthBandBlocked => 'Blokeret';

  @override
  String get projectHealthBandOnTrack => 'På banen';

  @override
  String get projectHealthBandSurviving => 'Overlevende';

  @override
  String get projectHealthBandWatch => 'Se';

  @override
  String projectHealthConfidence(int confidence) {
    return '$confidence % sikkerhed';
  }

  @override
  String get projectHealthEmptyBody =>
      'Kør projektagenten for at oprette en vurdering ud fra den seneste projekt- og opgaveaktivitet.';

  @override
  String get projectHealthEmptyTitle => 'Ingen helbredsvurdering endnu';

  @override
  String get projectHealthRunNow => 'Kør rapport';

  @override
  String get projectHealthSectionTitle => 'Projektets sundhed';

  @override
  String projectHealthSummary(int projectCount, int taskCount) {
    String _temp0 = intl.Intl.pluralLogic(
      projectCount,
      locale: localeName,
      other: '$projectCount projekter',
      one: '$projectCount projekt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      taskCount,
      locale: localeName,
      other: '$taskCount opgaver',
      one: '$taskCount opgave',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get projectHealthTitle => 'Projekter';

  @override
  String projectLinkedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linkede opgaver',
      one: '$count linket opgave',
    );
    return '$_temp0';
  }

  @override
  String get projectManageTooltip => 'Styr projekter';

  @override
  String get projectNeedsYourOkTitle => 'Kræver dit OK';

  @override
  String get projectNextStepAdded => 'Tilføjet';

  @override
  String get projectNextStepCreateFailed =>
      'Opgaven kunne ikke oprettes. Opdater nu for at hente den aktuelle liste, eller prøv igen.';

  @override
  String get projectNextStepCreating => 'Opretter opgave…';

  @override
  String get projectNextStepDismiss => 'Afvis';

  @override
  String get projectNextStepDismissed => 'Afvist';

  @override
  String get projectNextStepDone => 'Færdig';

  @override
  String get projectNextStepOpenTask => 'Åbn opgave';

  @override
  String get projectNextStepRetry => 'Prøv igen';

  @override
  String get projectNextStepsAddAll => 'Tilføj alle som opgaver';

  @override
  String projectNextStepsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dage siden',
      one: '1 dag siden',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count t siden',
      one: '1 t siden',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsAgoJustNow => 'lige nu';

  @override
  String projectNextStepsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min siden',
      one: '1 min siden',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tilføjet',
      one: '1 tilføjet',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDismissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count afvist',
      one: '1 afvist',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count færdige',
      one: '1 færdig',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsDismissAll => 'Afvis alle';

  @override
  String get projectNextStepsEmpty => 'Ingen åbne forslag.';

  @override
  String get projectNextStepsHideHistory => 'Skjul historik';

  @override
  String projectNextStepsLastLooked(String ago) {
    return 'Sidst kigget $ago.';
  }

  @override
  String projectNextStepsLastRun(String summary, String ago) {
    return 'Seneste kørsel: $summary · $ago';
  }

  @override
  String get projectNextStepsShowHistory => 'Vis historik';

  @override
  String projectNextStepsShowMore(int count) {
    return 'Vis $count mere';
  }

  @override
  String get projectNextStepsSwipeHint =>
      'Swipe et skridt til højre for at tilføje det, til venstre for at afvise det.';

  @override
  String get projectNoProjects => 'Ingen projekter endnu';

  @override
  String get projectNotFound => 'Projekt ikke fundet';

  @override
  String projectPickerCreateLabel(String title) {
    return 'Opret projekt “$title”';
  }

  @override
  String get projectPickerLabel => 'Projekt';

  @override
  String projectPickerOpenProject(String project) {
    return 'Åbn $project';
  }

  @override
  String get projectPickerUnassigned => 'Intet projekt';

  @override
  String get projectPickerUpdateFailed =>
      'Opgavens projekt kunne ikke ændres. Kontrollér kategori og privatliv, og prøv igen.';

  @override
  String get projectProposalApply => 'Anvend';

  @override
  String get projectProposalKeep => 'Behold som det er';

  @override
  String get projectProposedTaskSubtitle => 'Opgave, som agenten vil oprette';

  @override
  String get projectProposedTaskTag => 'Foreslået';

  @override
  String get projectRecommendationsTitle => 'Næste';

  @override
  String get projectRecommendationUpdateError =>
      'Kunne ikke opdatere anbefalingen. Prøv venligst igen.';

  @override
  String get projectsClearFilters => 'Ryd filtre';

  @override
  String get projectsEmptyBody =>
      'Opret et projekt for at samle relaterede opgaver, fremskridt og agentindsigt.';

  @override
  String get projectsEmptyCurrentBody =>
      'Afsluttede og arkiverede projekter er gemt væk. Skift til Alle for at se dem igen.';

  @override
  String get projectsEmptyCurrentTitle => 'Ingen aktuelle projekter';

  @override
  String get projectsEmptyFilteredBody =>
      'Juster din søgning eller dine filtre for at vise matchende projekter igen.';

  @override
  String get projectsEmptyFilteredTitle =>
      'Ingen projekter matcher denne visning';

  @override
  String get projectsEmptyTitle => 'Start dit første projekt';

  @override
  String get projectsFilterOnlyOutOfDate => 'Kun forældede resuméer';

  @override
  String get projectsFilterStatusLabel => 'Status:';

  @override
  String get projectsFilterTooltip => 'Filtrér projekter';

  @override
  String get projectShowcaseAiReportTitle => 'AI-rapport';

  @override
  String projectShowcaseBlockedLegend(int count) {
    return '$count Blokeret';
  }

  @override
  String projectShowcaseBlockedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver blokeret',
      one: '$count opgave blokeret',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseCompletedLegend(int count) {
    return '$count Færdiggjort';
  }

  @override
  String get projectShowcaseDescriptionTitle => 'Beskrivelse';

  @override
  String projectShowcaseDueDate(String date) {
    return 'To $date';
  }

  @override
  String get projectShowcaseHealthScoreDescription =>
      'Denne score er baseret på opgavehastighed, blokeringer og tid tilbage til deadline.';

  @override
  String get projectShowcaseHealthScoreTitle => 'Sundhedsscore';

  @override
  String get projectShowcaseNoResults => 'Ingen projekter matcher din søgning.';

  @override
  String get projectShowcaseOneOnOneReviewsTab => 'En-til-en anmeldelser';

  @override
  String get projectShowcaseOngoing => 'Løbende';

  @override
  String get projectShowcaseProjectTasksTab => 'Projektopgaver';

  @override
  String get projectShowcaseSearchHint => 'Søgeprojekter';

  @override
  String projectShowcaseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioner',
      one: '$count sessioner',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseTasksCompleted(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total opgaver fuldført',
      one: '$completed/$total opgave fuldført',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseUpdatedHoursAgo(int hours) {
    return 'Opdateret ${hours}h for længe siden ↻';
  }

  @override
  String projectShowcaseUpdatedMinutesAgo(int minutes) {
    return 'Opdateret ${minutes}m for siden ↻';
  }

  @override
  String get projectShowcaseUsefulness => 'Nytteværdi';

  @override
  String get projectShowcaseViewBlocker => 'Visningsblokker';

  @override
  String get projectsInferenceProfileMissing => 'Inferensprofil mangler';

  @override
  String get projectsInferenceProfileNone => 'Ingen inferensprofil';

  @override
  String get projectsScopeAll => 'Alle';

  @override
  String get projectsScopeCurrent => 'Aktuelle';

  @override
  String get projectsShowInferenceProfile => 'Vis inferensprofil';

  @override
  String get projectsSortActionable => 'Kræver opmærksomhed';

  @override
  String get projectsSortName => 'Navn';

  @override
  String get projectsSortRecent => 'Senest opdateret';

  @override
  String get projectsSortTargetDate => 'Måldato';

  @override
  String get projectsSortTooltip => 'Sortér projekter';

  @override
  String get projectStatusActive => 'Aktiv';

  @override
  String get projectStatusArchived => 'Arkiveret';

  @override
  String get projectStatusChangeTitle => 'Ændre status';

  @override
  String get projectStatusCompleted => 'Fuldført';

  @override
  String get projectStatusMonitoring => 'Overvågning';

  @override
  String get projectStatusOnHold => 'På pause';

  @override
  String get projectStatusOpen => 'Åben';

  @override
  String get projectSummaryOutdated => 'Resumé er forældet.';

  @override
  String projectSummaryOutdatedScheduled(String date, String time) {
    return 'Resumé er forældet. Næste opdatering $date på $time.';
  }

  @override
  String get projectsUnavailableCategory => 'Utilgængelig kategori';

  @override
  String get projectTargetDateLabel => 'Måldato';

  @override
  String get projectTaskProgressNone => 'Ingen opgaver';

  @override
  String get projectTasksDoneInGroups =>
      'Behold færdige opgaver i deres grupper';

  @override
  String get projectTasksDueLater => 'Senere';

  @override
  String get projectTasksDueNone => 'Ingen forfaldsdato';

  @override
  String get projectTasksDueOverdue => 'Forfaldne';

  @override
  String get projectTasksDueThisWeek => 'Denne uge';

  @override
  String get projectTasksGroupBy => 'Gruppér efter';

  @override
  String get projectTasksGroupByCreationMonth => 'Oprettelsesmåned';

  @override
  String get projectTasksGroupByDueWindow => 'Forfald';

  @override
  String get projectTasksGroupByNone => 'Ingen';

  @override
  String get projectTasksGroupByPriority => 'Prioritet';

  @override
  String get projectTasksGroupByStatus => 'Status';

  @override
  String projectTasksGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver',
      one: '1 opgave',
    );
    return '$_temp0';
  }

  @override
  String get projectTasksGroupDone => 'Færdig';

  @override
  String get projectTasksSortActionability => 'Handlingsbehov';

  @override
  String get projectTasksSortAndGroup => 'Sortér og gruppér';

  @override
  String get projectTasksSortBy => 'Sortér efter';

  @override
  String get projectTasksSortCreated => 'Oprettet';

  @override
  String get projectTasksSortDueDate => 'Forfaldsdato';

  @override
  String get projectTasksSortEstimate => 'Estimat';

  @override
  String get projectTasksSortPriority => 'Prioritet';

  @override
  String get projectTasksSortRecentlyUpdated => 'Senest opdateret';

  @override
  String get projectTasksSortTitle => 'Titel';

  @override
  String get projectTimelineTitle => 'Tidslinje';

  @override
  String projectTimeTracked(String duration) {
    return '$duration registreret';
  }

  @override
  String get projectTitleLabel => 'Projekttitel';

  @override
  String get projectTitleRequired => 'Projekttitel kan ikke være tom';

  @override
  String get promptDefaultModelBadge => 'Default';

  @override
  String get promptGenerationCardTitle => 'AI-kodningsprompt';

  @override
  String get promptGenerationCopiedSnackbar => 'Prompt kopieret til clipboard';

  @override
  String get promptGenerationCopyButton => 'Kopier prompt';

  @override
  String get promptGenerationCopyTooltip =>
      'Kopier prompten til udklipsbrættet';

  @override
  String get promptGenerationExpandTooltip => 'Vis fuld prompt';

  @override
  String get promptGenerationFullPromptLabel => 'Fuld prompt:';

  @override
  String get promptGenerationPlayTooltip => 'Læs prompten højt';

  @override
  String get promptSelectionModalTitle => 'Vælg forudkonfigureret prompt';

  @override
  String get provisionedSyncCopiedToClipboard => 'Kopieret til clipboard';

  @override
  String get provisionedSyncDisconnect => 'Stop synkronisering på denne enhed';

  @override
  String get provisionedSyncDone => 'Forbundet';

  @override
  String get provisionedSyncError => 'Den kode virkede ikke';

  @override
  String get provisionedSyncErrorConfigurationFailed =>
      'Noget gik galt under forbindelsen. Prøv igen; hvis det bliver ved med at fejle, så tjek, at den anden enhed stadig synkroniserer.';

  @override
  String get provisionedSyncErrorLoginFailed =>
      'Serveren accepterede ikke kodens loginoplysninger. En kode holder op med at virke, når kontoens adgangskode ændres — hent en frisk kode på din anden enhed, eller prøv bare igen, hvis det kun var forbindelsen.';

  @override
  String get provisionedSyncErrorUntrusted =>
      'Denne kode er ikke signeret af Lotti Sync, så den blev ikke brugt, og intet er ændret på denne enhed. Hent en ny kode fra dit abonnement eller fra en af dine egne enheder.';

  @override
  String get provisionedSyncImportButton => 'Fortsæt';

  @override
  String get provisionedSyncImportHint => 'Indsæt parringskoden her';

  @override
  String get provisionedSyncImportTitle => 'Opsæt synkronisering';

  @override
  String get provisionedSyncJoiningRoom => 'Opsætter delt lager…';

  @override
  String get provisionedSyncLoggingIn =>
      'Forbinder til din synkroniseringskonto…';

  @override
  String get provisionedSyncPasteClipboard => 'Indsæt fra clipboard';

  @override
  String get provisionedSyncRetry => 'Nyt forsøg';

  @override
  String get provisionedSyncRotatingPassword => 'Sikrer denne enhed…';

  @override
  String get provisionedSyncSubtitle => 'Par og administrér dine enheder';

  @override
  String get provisionedSyncSummaryHomeserver => 'Synkroniseringsserver';

  @override
  String get provisionedSyncSummaryUser => 'Synkroniseringskonto';

  @override
  String get provisionedSyncTitle => 'Enheder';

  @override
  String get queryActionsAccept => 'Acceptér';

  @override
  String get queryActionsAcceptAll => 'Acceptér alle';

  @override
  String get queryActionsDismiss => 'Afvis';

  @override
  String get queryActionsDismissAll => 'Afvis alle';

  @override
  String get queryActionsIncomplete =>
      'Nogle ændringer kunne ikke anvendes. Allerede anvendte ændringer gentages ikke, når du prøver igen.';

  @override
  String get queryActionsReview => 'Foreslåede ændringer';

  @override
  String queryActionsTarget(String target) {
    return 'For: $target';
  }

  @override
  String get queryAllSources => 'Alle';

  @override
  String get queryArchiveChat => 'Arkivér chat';

  @override
  String get queryArchiveConfirmation =>
      'Chat arkiveret. Konklusionerne er stadig tilgængelige.';

  @override
  String get queryArchivedChats => 'Arkiverede chats';

  @override
  String get queryArchivedReadOnly =>
      'Denne chat er arkiveret. Gendan den for at fortsætte samtalen.';

  @override
  String get queryAsk => 'Spørg';

  @override
  String get queryAskCategory => 'Spørg om denne kategori';

  @override
  String get queryAskProject => 'Spørg om dette projekt';

  @override
  String get queryAskTask => 'Spørg om denne opgave';

  @override
  String get queryAudioFailed =>
      'Lyden kunne ikke forberedes eller afspilles. Prøv igen.';

  @override
  String queryAudioListen(String start, String end) {
    return 'Lyt · $start–$end';
  }

  @override
  String get queryAudioMissingFile =>
      'Optagelsen er endnu ikke tilgængelig på denne enhed.';

  @override
  String get queryAudioNoMatch =>
      'Citatet kunne ikke knyttes entydigt til optagelsen. Du kan stadig åbne hele posten.';

  @override
  String get queryAudioOpenRecording => 'Åbn optagelse';

  @override
  String queryAudioPlaying(String start, String end) {
    return 'Afspiller $start–$end';
  }

  @override
  String get queryAudioPrepare => 'Forbered lyduddrag';

  @override
  String get queryAudioPreparing => 'Forbereder lyd…';

  @override
  String get queryAudioReadAloud => 'Læs svaret højt';

  @override
  String get queryAudioReading => 'Læser svaret højt';

  @override
  String get queryAudioRetry => 'Prøv lyd igen';

  @override
  String get queryAudioSetupDetails => 'Opsætningsdetaljer';

  @override
  String get queryAudioSetupRequired =>
      'Lyduddrag kræver en kompatibel transskriptionsmodel.';

  @override
  String get queryAudioStale =>
      'Optagelsen er ændret. Forbered tidsstemplerne igen.';

  @override
  String get queryAudioStop => 'Stop afspilningen';

  @override
  String get queryAudioTimingUnavailable =>
      'Vælg Melious Whisper eller en understøttet Mistral Voxtral-transskriptionsmodel i agentens inferensprofil for at klargøre lyduddrag. Udbyderens URL skal bruge HTTPS.';

  @override
  String get queryAudioTooLarge =>
      'Tidsstempler kan klargøres til optagelser på op til 25 MB. Vælg en mindre optagelse.';

  @override
  String get queryAudioUploadNotice =>
      'Når tidsstempler forberedes, sendes denne optagelse til den transskriptionsudbyder, der er konfigureret for denne agent.';

  @override
  String get queryCategoryAgent => 'Kategoriagent';

  @override
  String get queryChats => 'Chats';

  @override
  String queryChecked(int count) {
    return 'Tjekkede kilder: $count';
  }

  @override
  String get queryCloseChat => 'Luk chat';

  @override
  String get queryCopied => 'Kopieret';

  @override
  String get queryCopyQuote => 'Kopiér citat';

  @override
  String get queryCoverage => 'Hvad blev søgt igennem?';

  @override
  String get queryCoverageCategory => 'Denne kategori';

  @override
  String get queryCoverageExcluded => 'Andre kategorier blev ikke gennemsøgt.';

  @override
  String get queryCoverageUnreadable =>
      'Ingen søgbar tekst, da dette svar blev skrevet. Åbn optagelsen for at lytte til den.';

  @override
  String get queryCoverageWider => 'Andre poster i denne kategori';

  @override
  String get queryDeleteChat => 'Slet chat';

  @override
  String get queryDeleteExplanation =>
      'Slet denne samtale? Vælg, hvad der sker med dens delte konklusioner. Kildeindlæg påvirkes ikke.';

  @override
  String get queryDeleteForget => 'Slet og glem konklusioner';

  @override
  String get queryDeleteKeep => 'Slet og behold konklusioner';

  @override
  String get queryDictated =>
      'Du kan redigere transskriptionen, før du sender dit spørgsmål. Lyden kan allerede være sendt til din transskriptionsudbyder.';

  @override
  String get queryDraftProvisional => 'Udkast · endnu ikke verificeret';

  @override
  String get queryDraftRetracted =>
      'Udkastet til svaret kunne ikke verificeres. Prøv igen.';

  @override
  String get queryEarlierTextOmitted => '[Tidligere tekst vises ikke]';

  @override
  String get queryEmptyBody =>
      'Spørg om beslutninger og tidligere arbejde. Svar skelner mellem opsummeringer og ordrette passager.';

  @override
  String get queryEmptyBodyTask =>
      'Spørg om denne opgave, eller få noget ændret eller skrevet. Det, du siger her, hører til opgaven ligesom en note.';

  @override
  String get queryExactStoredText => 'Præcis gemt tekst';

  @override
  String get queryExactText => 'Vis nøjagtig tekst';

  @override
  String get queryExampleDecision => 'Hvad blev vi enige om?';

  @override
  String get queryExampleMeeting => 'På hvilket møde talte vi om det?';

  @override
  String get queryExampleSuggestion =>
      'Var det en beslutning eller et forslag?';

  @override
  String get queryExpanding => 'Kontrollerer andre poster i denne kategori…';

  @override
  String get queryFailed => 'Søgningen kunne ikke afsluttes. Prøv igen.';

  @override
  String get queryForgetConclusions => 'Glem konklusioner';

  @override
  String get queryHideExactText => 'Skjul præcis tekst';

  @override
  String get queryHideSurrounding => 'Skjul omgivende tekst';

  @override
  String get queryHomeOnly => 'Kun udgangsområdet';

  @override
  String get queryHomeScope => 'Udgangsområde';

  @override
  String get queryIncomplete =>
      'Søgningen er ufuldstændig. Manglende belæg betyder ikke, at samtalen aldrig fandt sted.';

  @override
  String get queryIncompleteShort => 'Nogle kilder kunne ikke kontrolleres.';

  @override
  String get queryInferenceUnavailable =>
      'Ingen brugbar AI-opsætning. Konfigurér agentens model eller kategoriens standardprofil, og prøv igen.';

  @override
  String get queryKeepConclusions => 'Behold konklusioner';

  @override
  String get queryLaterTextOmitted => '[Senere tekst vises ikke]';

  @override
  String get queryMachineTranscript =>
      'Maskintransskription: nøjagtig gemt ordlyd, ikke kontrolleret mod lyden.';

  @override
  String queryMemoryCount(int count) {
    return 'Tilgængelige konklusioner fra tidligere chats: $count';
  }

  @override
  String queryMissingTranscripts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count optagelser havde ingen søgbar tekst, da dette svar blev skrevet.',
      one: '1 optagelse havde ingen søgbar tekst, da dette svar blev skrevet.',
    );
    return '$_temp0';
  }

  @override
  String get queryNewChat => 'Ny chat';

  @override
  String get queryNoAgent =>
      'Dette område har brug for sin sædvanlige agent. Gå tilbage til detaljerne for at tildele den.';

  @override
  String get queryNotes => 'Noter';

  @override
  String get queryOpenCurrentEntry => 'Åbn den aktuelle post';

  @override
  String get queryOpenEntry => 'Åbn indlæg';

  @override
  String get queryOriginalsHome =>
      'Gennemgår kun denne opgave og dens direkte tilknyttede poster.';

  @override
  String get queryOtherProject => 'Uden for udgangsområdet';

  @override
  String get queryPreparingAnswer => 'Forbereder et svar…';

  @override
  String queryReachCategory(String category) {
    return 'Søger i dette område og i $category.';
  }

  @override
  String queryReachCategoryOnly(String category) {
    return 'Søger inden for $category.';
  }

  @override
  String get queryReachHome =>
      'Søger kun i dette område og dets tilknyttede poster.';

  @override
  String get queryReachUncategorized =>
      'Søger kun i denne opgave og dens direkte tilknyttede indlæg uden kategori.';

  @override
  String get queryRecall => 'Dette svar brugte gemte konklusioner.';

  @override
  String get queryRecordings => 'Optagelser';

  @override
  String get queryRecordingTranscript => 'Optagelsens transskription';

  @override
  String get queryRenameChat => 'Omdøb chat';

  @override
  String get queryRestoreChat => 'Gendan chat';

  @override
  String querySavedConclusion(String date) {
    return 'Konklusion gemt $date';
  }

  @override
  String get querySavedQuote =>
      'Dette gemte citat afspejler kilden, da svaret blev skrevet.';

  @override
  String querySavedVersion(String version) {
    return 'Gemt version: $version';
  }

  @override
  String get querySavedVersionUnavailable => 'Versionsdato er ikke tilgængelig';

  @override
  String get querySearching => 'Gennemgår tilgængelige oplysninger…';

  @override
  String get querySearchScope => 'Søgeområde og filtre';

  @override
  String querySourceAction(String action, String source) {
    return '$action: $source';
  }

  @override
  String get querySourceChanged => 'Kilden er ændret';

  @override
  String get querySourceDeleted => 'Kilde slettet';

  @override
  String get querySourceMoved => 'Kilde flyttet til en anden kategori';

  @override
  String get querySummaryBased => 'Baseret på opsummeringer';

  @override
  String get querySummaryCoverage =>
      'Dette svar bruger opsummeringer af opgaver eller projekter. De oprindelige poster blev ikke gennemgået.';

  @override
  String get querySummaryCurrent =>
      'Åbn en opgave eller et projekt for at læse den aktuelle opsummering. Den kan være ændret siden dette svar.';

  @override
  String get querySummaryIncomplete =>
      'Der mangler oplysninger i de tilgængelige opsummeringer.';

  @override
  String get querySummaryOwners => 'Om dette svar';

  @override
  String get querySurroundingLimit =>
      'Dette er det gemte uddrag, som muligvis ikke indeholder hele diskussionen.';

  @override
  String get querySurroundingText => 'Vis omgivende tekst';

  @override
  String get queryTranscribing =>
      'Transskriberer din optagelse. Lyden kan allerede være hos din udbyder.';

  @override
  String get queryUnavailable =>
      'Dette område er ikke længere tilgængeligt med dine nuværende synlighedsindstillinger.';

  @override
  String get queryUnread => 'Nyt svar';

  @override
  String queryWelcomeCategory(String agentName) {
    return 'Spørg $agentName om denne kategori';
  }

  @override
  String queryWelcomeProject(String agentName) {
    return 'Spørg $agentName om dette projekt';
  }

  @override
  String queryWelcomeTask(String agentName) {
    return 'Spørg $agentName om denne opgave';
  }

  @override
  String get queryWriteItNow => 'Skriv det nu';

  @override
  String get queueCatchUpNowButton => 'Indhent nu';

  @override
  String get queueCatchUpNowDone =>
      'Indhentning er smidt i gang — køen dræner mig.';

  @override
  String queueCatchUpNowError(String reason) {
    return 'Indhentning mislykkedes: $reason';
  }

  @override
  String get queueDepthCardEmpty => 'Køen er tom — medarbejderen er forsinket.';

  @override
  String get queueDepthCardLoading => 'Læse-kødybde...';

  @override
  String get queueDepthCardTitle => 'Indkommende kø';

  @override
  String get queueFetchAllHistoryCancel => 'Annuller';

  @override
  String queueFetchAllHistoryCancelled(int events) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events begivenheder',
      one: '1 begivenhed',
      zero: ' ingen begivenheder',
    );
    return 'Aflyst — $_temp0 hentet indtil videre.';
  }

  @override
  String get queueFetchAllHistoryClose => 'Luk';

  @override
  String get queueFetchAllHistoryDescription =>
      'Går hele rummets synlige historie ind i køen. Sikkert at aflyse; En senere gennemspilning genoptages, hvor pagineringen stoppede.';

  @override
  String queueFetchAllHistoryDone(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages sider',
      one: '1 side',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages sider',
      one: '1 side',
    );
    String _temp2 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Hentede $events begivenheder på tværs af $_temp0. ',
      one: 'Hentede 1 begivenhed over $_temp1. ',
      zero: 'Ingen begivenheder hentes. ',
    );
    return '$_temp2';
  }

  @override
  String queueFetchAllHistoryError(String reason) {
    return 'Hent stoppet: $reason';
  }

  @override
  String get queueFetchAllHistoryErrorUnknown => 'Apport stoppede uventet.';

  @override
  String queueFetchAllHistoryProgress(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: ' side $pages ·  $events begivenheder hentet',
      one: 'Side $pages ·  1 begivenhed hentet',
    );
    return '$_temp0';
  }

  @override
  String get queueFetchAllHistoryTitle => 'Hentehistorik';

  @override
  String queueSkippedBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sprunget ',
      one: '1 springet over',
    );
    return '$_temp0 over';
  }

  @override
  String queueSkippedCardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count synkroniserer begivenheder, som køen opgav. Tryk på prøv igen for at forsøge igen. ',
      one: '1 synkroniseringsbegivenhed, som køen opgav på. Tryk på prøv igen for at forsøge igen. ',
    );
    return '$_temp0';
  }

  @override
  String get queueSkippedCardTitle => 'Sprunget begivenheder over';

  @override
  String get queueSkippedRetryAll => 'Gentagne overspringsbegivenheder';

  @override
  String queueSkippedRetryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count begivenheder i kø til genforsøg. ',
      one: '1 event i kø til genforsøg. ',
      zero: 'Ingen springede events over at prøve igen. ',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedRetryAllError(String reason) {
    return 'Forsøg mislykkedes: $reason';
  }

  @override
  String get readAloudBack => '15 sekunder tilbage';

  @override
  String get readAloudContinue => 'Fortsæt oplæsning';

  @override
  String get readAloudFollow => 'Læs med';

  @override
  String get readAloudForward => '15 sekunder frem';

  @override
  String readAloudListen(int minutes) {
    return 'Lyt · ca. $minutes min';
  }

  @override
  String get readAloudPause => 'Sæt oplæsning på pause';

  @override
  String get readAloudPlayAgain => 'Afspil igen';

  @override
  String get readAloudPosition => 'Læseposition';

  @override
  String readAloudSpeed(String speed) {
    return 'Oplæsningshastighed $speed×';
  }

  @override
  String recordingStripBackTo(String subject) {
    return 'Tilbage til $subject';
  }

  @override
  String get recordingStripPausedFor => 'På pause';

  @override
  String get recordingStripPausedHere => 'På pause her';

  @override
  String get recordingStripRecordingFor => 'Optager til';

  @override
  String get recordingStripRecordingHere => 'Optager her';

  @override
  String get recordingStripVoiceNote => 'Talenote';

  @override
  String get referenceImageContinue => 'Fortsæt';

  @override
  String referenceImageContinueWithCount(int count) {
    return 'Fortsæt ($count)';
  }

  @override
  String get referenceImageLoadError =>
      'Kunne ikke indlæse billeder. Prøv venligst igen.';

  @override
  String referenceImageSelectionSubtitle(int maxImages) {
    return 'Vælg op til $maxImages billeder for at styre AI\'ens visuelle stil';
  }

  @override
  String get referenceImageSelectionTitle => 'Vælg referencebilleder';

  @override
  String get referenceImageSkip => 'Spring over';

  @override
  String relationshipAboutShowAll(int count) {
    return 'Vis alle ($count)';
  }

  @override
  String get relationshipAboutShowLess => 'Vis færre';

  @override
  String relationshipAboutTitle(String name) {
    return 'Om $name';
  }

  @override
  String get relationshipActionCall => 'Ring op';

  @override
  String get relationshipActionEmail => 'E-mail';

  @override
  String get relationshipActionFailed => 'Intet på denne enhed kan åbne det';

  @override
  String get relationshipActionMessage => 'Besked';

  @override
  String get relationshipAddChannelButton => 'Tilføj kontaktoplysning';

  @override
  String get relationshipAddChannelFromContacts => 'eller fra kontakter';

  @override
  String relationshipAddNote(String name) {
    return 'Tilføj en note om $name';
  }

  @override
  String get relationshipAddPhotos => 'Tilføj fotos';

  @override
  String relationshipAddToTimeline(String name) {
    return 'Tilføj til tidslinjen for $name';
  }

  @override
  String get relationshipAgentFailedBody =>
      'Udbyderen svarede med en fejl, før briefingen blev skrevet. Dine check-ins er uændrede.';

  @override
  String get relationshipAgentFailedNoModel =>
      'Der er ikke sat en model op til briefinger. Vælg en, eller tilføj en under AI-indstillinger.';

  @override
  String get relationshipAgentFailedPlain => 'Seneste kørsel mislykkedes';

  @override
  String relationshipAgentLastRunFailed(String time) {
    return 'Seneste kørsel mislykkedes · $time';
  }

  @override
  String relationshipAgentNoBriefingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ingen briefing endnu. „Opdater nu“ skriver en ud fra dine $count check-ins; den ser aldrig telefonnummer eller e-mail.',
      one: 'Ingen briefing endnu. „Opdater nu“ skriver en ud fra dit check-in; den ser aldrig telefonnummer eller e-mail.',
      zero: 'Ingen briefing endnu. „Opdater nu“ skriver en, når du har logget et check-in; den ser aldrig telefonnummer eller e-mail.',
    );
    return '$_temp0';
  }

  @override
  String relationshipAgentNotEnrolledBody(String name) {
    return 'Slå påmindelser til for $name for at få en chat, et prik når der er gået et stykke tid, og en briefing.';
  }

  @override
  String get relationshipAgentPausedBody =>
      'Briefinger holder pause, mens denne person er i dvale eller arkiveret.';

  @override
  String relationshipAgentSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
    );
    return 'Kilder: $_temp0 · kontaktkanaler sendes aldrig';
  }

  @override
  String get relationshipAgentTryAgain => 'Prøv igen';

  @override
  String get relationshipAgentWatching => 'Agenten holder øje';

  @override
  String relationshipAgentWatchingNextLook(String day) {
    return 'Agenten holder øje · næste kig $day';
  }

  @override
  String get relationshipAgentWriting => 'Skriver briefingen…';

  @override
  String relationshipBannerSemanticLabel(String personName) {
    return 'Relationsbanner for $personName';
  }

  @override
  String get relationshipBirthdayAdd => 'Tilføj fødselsdag';

  @override
  String get relationshipBirthdayLabel => 'Fødselsdag';

  @override
  String get relationshipBriefingRequestFailed =>
      'Kunne ikke bestille briefingen.';

  @override
  String get relationshipBriefingTitle => 'Briefing';

  @override
  String relationshipBringUpBefore(String day) {
    return 'Tag op før $day';
  }

  @override
  String relationshipCadenceEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Hver $days. dag',
      one: 'Hver dag',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCadenceFortnightly => 'Hver anden uge';

  @override
  String get relationshipCadenceMonthly => 'Månedligt';

  @override
  String get relationshipCadenceOnTrack => 'på sporet';

  @override
  String get relationshipCadencePromptLabel => 'Hvor ofte?';

  @override
  String get relationshipCadenceQuarterly => 'Hvert kvartal';

  @override
  String get relationshipCadenceWeekly => 'Ugentligt';

  @override
  String relationshipCallConfirmTitle(String name) {
    return 'Ring til $name?';
  }

  @override
  String get relationshipCaptureCheckIn => 'Registrér som check-in';

  @override
  String relationshipCaptureDue(String day) {
    return 'Forfalder $day';
  }

  @override
  String relationshipCaptureFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tilføj $count punkter',
      one: 'Tilføj 1 punkt',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCaptureFileFailed =>
      'Nogle punkter kunne ikke tilføjes. De er her stadig.';

  @override
  String get relationshipCaptureHeard => 'Det her hørte jeg';

  @override
  String get relationshipCaptureKeepVoiceNote => 'Behold som stemmenote';

  @override
  String get relationshipCaptureKeptNoSorter =>
      'Gemt som stemmenote med sine ord. Ingen model kan sortere den.';

  @override
  String get relationshipCaptureKeptNothingToFile =>
      'Gemt som stemmenote – intet i den at tilføje for sig.';

  @override
  String get relationshipCaptureKeptNoTranscriber =>
      'Gemt som stemmenote. Intet kan transskribere den endnu.';

  @override
  String get relationshipCaptureKeptNoWords =>
      'Gemt som stemmenote. Ingen ord kom igennem.';

  @override
  String get relationshipCaptureKeptSortFailed =>
      'Gemt som stemmenote med sine ord. Sorteringen virkede ikke – prøv Sortér på dens række senere.';

  @override
  String get relationshipCaptureListening => 'Lytter…';

  @override
  String get relationshipCaptureMeeting => 'Planlæg et møde';

  @override
  String get relationshipCaptureNoDue => 'Ingen forfaldsdato';

  @override
  String get relationshipCaptureNote => 'Behold som note';

  @override
  String relationshipCaptureNotPlaced(String name) {
    return 'Optagelsen er gemt i din dagbog, men den kunne ikke lægges på tidslinjen for $name.';
  }

  @override
  String get relationshipCaptureSorting => 'Sorterer det, du sagde…';

  @override
  String get relationshipCaptureTask => 'Tilføj en opgave';

  @override
  String relationshipCaptureTitle(String name) {
    return 'Tal om $name';
  }

  @override
  String relationshipCaptureUnsortedTitle(String name) {
    return 'Sortér det, du sagde om $name?';
  }

  @override
  String get relationshipChatAgentName => 'Briefingagent';

  @override
  String get relationshipChatAgentSubtitle =>
      'Kender dine check-ins, ikke kontaktvejene';

  @override
  String relationshipChatAgentTitle(String name) {
    return '$name · briefingagent';
  }

  @override
  String relationshipChatEmpty(String name) {
    return 'Start en samtale med briefingagenten om $name.';
  }

  @override
  String relationshipChatPlaceholder(String name) {
    return 'Tal med agenten om $name…';
  }

  @override
  String get relationshipChatTooltip => 'Chat om denne person';

  @override
  String get relationshipChatUnavailable =>
      'Ingen agent endnu — slå først påmindelser til for personen.';

  @override
  String get relationshipCheckInAddComment => 'Tilføj kommentar';

  @override
  String get relationshipCheckInAddPhoto => 'Foto';

  @override
  String relationshipCheckInCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kommentarer',
      one: '1 kommentar',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInEmpty =>
      'Intet tilføjet endnu. Tilføj en kommentar, en optagelse eller et foto.';

  @override
  String get relationshipCheckInGone => 'Dette check-in findes ikke længere.';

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
      other: '$count optagelser',
      one: '1 optagelse',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInReminderBody =>
      'Et godt tidspunkt at tage kontakt.';

  @override
  String relationshipCheckInReminderTitle(String name) {
    return 'Tag kontakt til $name?';
  }

  @override
  String get relationshipCheckInsLabel => 'Check-ins';

  @override
  String relationshipCheckInTitle(String name) {
    return 'Check-in med $name';
  }

  @override
  String relationshipCheckInVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videoer',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get relationshipContactLinked => 'Kontaktoplysninger kopieret';

  @override
  String get relationshipContactLinkFailed =>
      'Kunne ikke gemme kontaktoplysningerne';

  @override
  String get relationshipContactMissing =>
      'Den kontakt findes ikke på denne enhed';

  @override
  String get relationshipContactNoChanges => 'Intet nyt at kopiere';

  @override
  String relationshipCreateTask(String name) {
    return 'Tilføj en opgave til $name';
  }

  @override
  String get relationshipCreateTitle => 'Tilføj person';

  @override
  String relationshipDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dage forsinket',
      one: '1 dag forsinket',
    );
    return '$_temp0';
  }

  @override
  String get relationshipDeleteConfirmMessage =>
      'Deres check-ins slettes også. Det kan ikke fortrydes.';

  @override
  String relationshipDeleteConfirmTitle(String name) {
    return 'Slet $name?';
  }

  @override
  String get relationshipDeleteMenuItem => 'Slet person';

  @override
  String get relationshipDiscardChangesMessage =>
      'Kassér ændringerne? Intet af det, du har skrevet, er gemt.';

  @override
  String relationshipDueDay(String day) {
    return 'Senest $day';
  }

  @override
  String get relationshipDueToday => 'Skal kontaktes i dag';

  @override
  String relationshipDurationHours(int hours) {
    return '$hours t';
  }

  @override
  String relationshipDurationHoursMinutes(int hours, String minutes) {
    return '$hours t $minutes';
  }

  @override
  String relationshipDurationMinutes(int count) {
    return '$count min';
  }

  @override
  String get relationshipEditTitle => 'Redigér person';

  @override
  String get relationshipErrorCreateFailed =>
      'Personen kunne ikke gemmes. Prøv igen.';

  @override
  String get relationshipErrorDeleteFailed =>
      'Personen kunne ikke slettes. Prøv igen.';

  @override
  String get relationshipErrorLinkTaskFailed =>
      'Opgaven kunne ikke tilknyttes. Prøv igen.';

  @override
  String get relationshipErrorUpdateFailed =>
      'Ændringerne kunne ikke gemmes. Prøv igen.';

  @override
  String get relationshipFormCategoryProfileHint =>
      'Medmindre du selv vælger en AI-opsætning til deres agent, laver den briefinger med den AI-profil, som denne kategori angiver, eller med din standard, når den ikke angiver nogen.';

  @override
  String get relationshipFormImportantBody =>
      'Slår en briefing, påmindelser og en chat til. Noter fra check-ins går til agenten, kontaktveje aldrig.';

  @override
  String relationshipFormImportantBodyNamed(String name) {
    return 'Slår en briefing, påmindelser og en chat til for $name. Noter fra check-ins går til agenten, kontaktveje aldrig.';
  }

  @override
  String get relationshipFormReachTitle => 'Sådan får du fat i dem';

  @override
  String get relationshipFormWhoTitle => 'Hvem';

  @override
  String get relationshipHealthNeedsAttention => 'Kræver opmærksomhed';

  @override
  String get relationshipHealthSteady => 'Stabil';

  @override
  String get relationshipHealthStrained => 'Anstrengt';

  @override
  String get relationshipHealthThriving => 'Blomstrer';

  @override
  String get relationshipImportAction => 'Importer fra kontakter';

  @override
  String relationshipImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personer tilføjet',
      one: '1 person tilføjet',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportConfirmButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tilføj $count personer',
      one: 'Tilføj 1 person',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportEmpty => 'Ingen kontakter på denne enhed';

  @override
  String get relationshipImportFailed => 'Kunne ikke tilføje nogen';

  @override
  String get relationshipImportGrantButton => 'Tillad adgang';

  @override
  String get relationshipImportImportantBody =>
      'Briefinger, påmindelser og en chat. Uden det kører intet af sig selv.';

  @override
  String get relationshipImportNoMatches =>
      'Ingen kontakter matcher din søgning';

  @override
  String get relationshipImportOpenSettings => 'Åbn indstillinger';

  @override
  String get relationshipImportPermissionBody =>
      'Lotti læser kun dine kontakter, mens denne vælger er åben, og kopierer kun de personer, du vælger.';

  @override
  String get relationshipImportRetry => 'Prøv igen';

  @override
  String relationshipImportReviewButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gennemse $count',
      one: 'Gennemse 1',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportReviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count personer valgt · kontaktoplysningerne bliver på denne enhed',
      one: '1 person valgt · kontaktoplysningerne bliver på denne enhed',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportReviewTitle => 'Før du tilføjer dem';

  @override
  String get relationshipImportSearchHint => 'Søg i kontakter';

  @override
  String get relationshipImportSelectHint =>
      'Sæt flueben ved dem, du vil tilføje. I næste trin vælger du, hvem du vil have påmindelser om.';

  @override
  String get relationshipImportSettingsBody =>
      'Adgang til kontakter er slået fra. Slå den til i systemindstillingerne for at importere personer.';

  @override
  String get relationshipImportTitle => 'Tilføj personer';

  @override
  String get relationshipImportUnsupported =>
      'Kontaktimport findes på telefoner og tablets. Tilføj kontaktoplysninger i hånden her.';

  @override
  String get relationshipJustAdded => 'Netop tilføjet';

  @override
  String get relationshipKnownTermsBody =>
      'Personer, dyr og steder, du nævner i forbindelse med dem, adskilt med semikolon. Dikterede check-ins staver dem sådan.';

  @override
  String get relationshipKnownTermsHint => 'Sam; Luna; Lissabon';

  @override
  String get relationshipKnownTermsLabel => 'Navne, der dukker op';

  @override
  String relationshipLastSpoke(String time) {
    return 'sidst talt $time';
  }

  @override
  String get relationshipLinkContact => 'Tilknyt kontakt';

  @override
  String get relationshipLinkedTasksLabel => 'Opgaver';

  @override
  String get relationshipLogCheckIn => 'Registrér check-in';

  @override
  String relationshipMeetingDefaultTitle(String name) {
    return 'Møde med $name';
  }

  @override
  String get relationshipMeetingSave => 'Planlæg møde';

  @override
  String get relationshipMeetingSaveFailed => 'Mødet kunne ikke planlægges.';

  @override
  String get relationshipMeetingStartsLabel => 'Starter';

  @override
  String relationshipMeetingStartsSemantics(String time) {
    return 'Starter: $time. Skift';
  }

  @override
  String get relationshipMeetingTitleLabel => 'Titel';

  @override
  String get relationshipMoreActions => 'Flere handlinger';

  @override
  String get relationshipNameLabel => 'Navn';

  @override
  String get relationshipNameRequired => 'Navn er påkrævet';

  @override
  String relationshipNextDueOn(String day) {
    return 'Næste gang $day';
  }

  @override
  String get relationshipNextMeetingLabel => 'Næste møde';

  @override
  String relationshipNextTimeFromEarlier(String day) {
    return 'Fra dit tjek-ind $day';
  }

  @override
  String get relationshipNicknameLabel => 'Kaldenavn';

  @override
  String get relationshipNoteHint =>
      'Hvor I mødtes, hvad de elsker, en gaveidé …';

  @override
  String get relationshipNotEnrolled => 'Uden påmindelser';

  @override
  String get relationshipNotePin => 'Fastgør til Om';

  @override
  String get relationshipNoteSaveFailed => 'Noten kunne ikke gemmes.';

  @override
  String relationshipNoteSheetTitle(String name) {
    return 'Note om $name';
  }

  @override
  String get relationshipNotFound => 'Denne person følges ikke længere.';

  @override
  String get relationshipPageLoadFailed =>
      'Denne persons side blev ikke indlæst.';

  @override
  String get relationshipPayAttentionTo => 'Vær opmærksom på';

  @override
  String get relationshipPhotoAddBanner => 'Tilføj banner';

  @override
  String get relationshipPhotoAdjustCrop => 'Justér beskæring';

  @override
  String get relationshipPhotoBanner => 'Banner';

  @override
  String get relationshipPhotoCardTitle => 'Foto';

  @override
  String get relationshipPhotoChange => 'Skift';

  @override
  String get relationshipPhotoChoose => 'Vælg fra biblioteket';

  @override
  String get relationshipPhotoDragToReposition => 'Træk for at flytte';

  @override
  String get relationshipPhotoFace => 'Ansigt';

  @override
  String get relationshipPhotoPaste => 'Indsæt';

  @override
  String get relationshipPhotoPrivacy =>
      'Kun på dine enheder · agenten ser det aldrig';

  @override
  String get relationshipPhotoRemove => 'Fjern foto';

  @override
  String get relationshipPhotoRemoveAction => 'Fjern';

  @override
  String get relationshipPhotoSaveFailed => 'Kunne ikke gemme fotoet';

  @override
  String get relationshipPhotoSectionIntro =>
      'Kun på dine enheder · agenten ser det aldrig · ændringer gemmes med det samme';

  @override
  String relationshipPhotoSheetTitle(String name) {
    return 'Foto af $name';
  }

  @override
  String get relationshipPickerSearchHint => 'Søg efter personer';

  @override
  String relationshipPlanMeeting(String name) {
    return 'Planlæg et møde med $name';
  }

  @override
  String relationshipPostCallAskCall(String name) {
    return 'Fik du fat i $name?';
  }

  @override
  String relationshipPostCallAskMessage(String name) {
    return 'Fik du skrevet til $name?';
  }

  @override
  String get relationshipPostCallDismiss => 'Ikke denne gang';

  @override
  String relationshipPostCallMeta(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'cirka $minutes min',
      one: 'cirka 1 min',
      zero: 'under et minut',
    );
    return 'startede kl. $time · $_temp0';
  }

  @override
  String get relationshipPostCallYes => 'Ja, log det';

  @override
  String relationshipProposalAdded(String title) {
    return 'Tilføjet → $title';
  }

  @override
  String relationshipProposalEvidence(String date) {
    return 'Fra check-in den $date';
  }

  @override
  String get relationshipProposalUndoFailed =>
      'Kunne ikke fortryde. Opgaven kan være blevet ændret.';

  @override
  String get relationshipReachPrivacy =>
      'Bliver på denne enhed · deles aldrig med AI\'en';

  @override
  String get relationshipRelinkContact => 'Tilknyt en anden kontakt';

  @override
  String get relationshipReminderPausedBody =>
      'Den kommer igen til den tid, medmindre du registrerer et check-in forinden.';

  @override
  String relationshipReminderPausedTitle(String time) {
    return 'Påmindelsen er sat på pause til $time';
  }

  @override
  String get relationshipReminderSnoozeLonger => 'Udsæt længere';

  @override
  String get relationshipRemindersOfferTitle => 'Påmindelser og briefinger';

  @override
  String relationshipRemindersPillSemantics(String cadence) {
    return 'Påmindelser: $cadence. Tryk for at ændre.';
  }

  @override
  String get relationshipRemindersSheetTitle => 'Påmindelser';

  @override
  String get relationshipRemindersSwitchLabel =>
      'Mind mig om at holde kontakten';

  @override
  String get relationshipsEmptyHint =>
      'Skriv en linje, når I har talt sammen. Lotti viser, hvem du ikke har talt med i et stykke tid, og minder dig om det, hvis du vil.';

  @override
  String get relationshipsEmptyState =>
      'Tilføj de mennesker, du vil holde kontakten med.';

  @override
  String get relationshipsGroupDue => 'Skal kontaktes';

  @override
  String get relationshipsLoadFailed => 'Dine personer blev ikke indlæst.';

  @override
  String get relationshipSortThis => 'Sortér';

  @override
  String get relationshipsPageTitle => 'Personer';

  @override
  String relationshipsSearchNoMatch(String query) {
    return 'Ingen matcher “$query”';
  }

  @override
  String get relationshipsSelectPersonHint =>
      'Vælg en person for at se deres side.';

  @override
  String get relationshipsSummaryDueNow => 'Skal kontaktes nu';

  @override
  String relationshipsSummaryEnrolled(int count) {
    return '/ $count med påmindelser';
  }

  @override
  String relationshipsSummaryNextDue(String name, String day) {
    return 'Næste: $name · $day';
  }

  @override
  String get relationshipsSummaryNextDueCaption => 'Næste gang';

  @override
  String get relationshipsSummaryNoneDue => 'Ingen venter';

  @override
  String relationshipsSummaryNotEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personer uden påmindelser',
      one: '1 person uden påmindelser',
    );
    return '$_temp0';
  }

  @override
  String get relationshipStatusActive => 'Aktiv';

  @override
  String get relationshipStatusArchived => 'Arkiveret';

  @override
  String get relationshipStatusDormant => 'Hvilende';

  @override
  String get relationshipStatusFieldLabel => 'Status';

  @override
  String relationshipStatusLineAdded(String cadence) {
    return 'Lige tilføjet · $cadence';
  }

  @override
  String relationshipStatusLineAddedFirstDue(String cadence, String day) {
    return 'Lige tilføjet · $cadence · første gang senest $day';
  }

  @override
  String get relationshipStatusLineAddedNoCadence => 'Lige tilføjet';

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
    return 'Intet her endnu. Tal efter din samtale med $name, eller tilføj en note, en opgave eller fotos.';
  }

  @override
  String get relationshipTimelineFilterAll => 'Alle';

  @override
  String get relationshipTimelineFilterEmpty =>
      'Intet under dette filter endnu.';

  @override
  String get relationshipTimelineFilterMeetings => 'Begivenheder';

  @override
  String get relationshipTimelineFilterNotes => 'Noter';

  @override
  String get relationshipTimelineFilterPhotos => 'Fotos';

  @override
  String get relationshipTimelineMeeting => 'Begivenhed';

  @override
  String get relationshipTimelineMeetingCalledOff => 'Aflyst';

  @override
  String get relationshipTimelineNote => 'Note';

  @override
  String relationshipTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get relationshipTimelineShowAll => 'Vis alle';

  @override
  String get relationshipTimelineTask => 'Opgave';

  @override
  String relationshipTimelineTaskDoneAt(String time) {
    return 'Udført $time';
  }

  @override
  String relationshipTimelineTaskOverdue(String day) {
    return 'Forfalden siden $day';
  }

  @override
  String get relationshipTimelineThisWeek => 'Denne uge';

  @override
  String get relationshipTimelineTitle => 'Tidslinje';

  @override
  String get relationshipTimelineToday => 'I dag';

  @override
  String get relationshipTimelineUpcoming => 'Kommende';

  @override
  String get relationshipTimelineVoiceNote => 'Talenote';

  @override
  String get relationshipTimestampToday => 'I dag';

  @override
  String get relationshipTimestampYesterday => 'I går';

  @override
  String get relationshipTryAgain => 'Prøv igen';

  @override
  String get relationshipTurnOnReminders => 'Slå påmindelser til';

  @override
  String get relationshipTurnRemindersOff => 'Slå påmindelser fra';

  @override
  String get relationshipUpdateFromContact => 'Opdater fra kontakt';

  @override
  String get reportTodoAddFailed => 'Kunne ikke føjes til tjeklisten';

  @override
  String get reportTodoAddToChecklist => 'Føj til tjeklisten';

  @override
  String get reportTodoOnChecklist => 'Står på tjeklisten';

  @override
  String get researchPromptGenerationCardTitle => 'Researchprompt';

  @override
  String get saveButton => 'Gem';

  @override
  String get saveButtonLabel => 'Gem';

  @override
  String get saveFailedRetry => 'Det blev ikke gemt — prøv venligst igen.';

  @override
  String get saveLabel => 'Gem';

  @override
  String get saveShortcutTooltip => 'Gem — Ctrl+S (⌘S på Mac)';

  @override
  String get saveSuccessful => 'Reddet med succes';

  @override
  String get searchHint => 'Søg...';

  @override
  String get searchRelatedByMeaningSection => 'Beslægtede i betydning';

  @override
  String get searchTasksHint => 'Søgeopgaver…';

  @override
  String get selectButton => 'Vælg';

  @override
  String get selectColor => 'Vælg en farve';

  @override
  String get selectLanguage => 'Vælg sprog';

  @override
  String get sessionRatingCardLabel => 'Session-vurdering';

  @override
  String get sessionRatingChallengeJustRight => 'Lige tilpas';

  @override
  String get sessionRatingChallengeTooEasy => 'Alt for nemt';

  @override
  String get sessionRatingChallengeTooHard => 'For udfordrende';

  @override
  String get sessionRatingDifficultyLabel => 'Dette arbejde føltes...';

  @override
  String get sessionRatingEditButton => 'Rediger vurdering';

  @override
  String get sessionRatingEnergyQuestion => 'Hvor energisk følte du dig?';

  @override
  String get sessionRatingFocusQuestion => 'Hvor fokuseret var du?';

  @override
  String get sessionRatingNoteHint => 'Hurtig note (valgfrit)';

  @override
  String get sessionRatingProductivityQuestion =>
      'Hvor produktiv var denne session?';

  @override
  String get sessionRatingRateAction => 'Rate Session';

  @override
  String get sessionRatingSaveButton => 'Gem';

  @override
  String get sessionRatingSaveError =>
      'Gemte ikke bedømmelse. Prøv venligst igen.';

  @override
  String get sessionRatingSkipButton => 'Spring over';

  @override
  String get sessionRatingTitle => 'Bedøm denne session';

  @override
  String get sessionRatingViewAction => 'Visningsvurdering';

  @override
  String get settingsAboutAppInformation => 'App-information';

  @override
  String get settingsAboutAppTagline => 'Din personlige dagbog';

  @override
  String get settingsAboutBuildType => 'Byggetype';

  @override
  String get settingsAboutDailyOsPersonalizationTitle =>
      'Daily OS-personalisering';

  @override
  String get settingsAboutDailyOsUserNameHelper =>
      'Bruges til Daily OS-hilsen og synkroniseres på tværs af dine enheder.';

  @override
  String get settingsAboutDailyOsUserNameLabel => 'Dit navn';

  @override
  String get settingsAboutJournalEntries => 'Dagbogsindlæg';

  @override
  String get settingsAboutPlatform => 'Platform';

  @override
  String get settingsAboutTitle => 'Om Lotti';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutYourData => 'Dine data';

  @override
  String get settingsAdvancedAboutSubtitle => 'Lær mere om Lotti-applikationen';

  @override
  String get settingsAdvancedHealthImportSubtitle =>
      'Importer sundhedsrelaterede data fra eksterne kilder';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Udfør vedligeholdelsesopgaver for at optimere applikationsydelsen';

  @override
  String get settingsAdvancedManualLanguageSubtitle =>
      'Vælg hvilket sprog du vil åbne Lotti-manualen på';

  @override
  String get settingsAdvancedOutboxSubtitle =>
      'Administrer synkroniserede elementer';

  @override
  String get settingsAdvancedSubtitle =>
      'Avancerede indstillinger og vedligeholdelse';

  @override
  String get settingsAdvancedTitle => 'Avancerede indstillinger';

  @override
  String get settingsAgentsInstancesSubtitle => 'Kørende agenter';

  @override
  String get settingsAgentsPendingWakesSubtitle => 'Planlagte vækningstimere';

  @override
  String get settingsAgentsSoulsSubtitle => 'Langlivede agentpersonligheder';

  @override
  String get settingsAgentsTemplatesSubtitle => 'Fælles agent-blueprints';

  @override
  String get settingsAiModelsSubtitle =>
      'Per-leverandør modelrækker og kapabiliteter';

  @override
  String get settingsAiModelsTitle => 'Modeller';

  @override
  String get settingsAiProfilesSubtitle => 'Udbydere og modeller';

  @override
  String get settingsAiProfilesTitle => 'Inferensprofiler';

  @override
  String get settingsAiProvidersSubtitle => 'Forbundne AI-udbydere og nøgler';

  @override
  String get settingsAiProvidersTitle => 'Udbydere';

  @override
  String get settingsAiSkillsSubtitle => 'Hvordan agenten skriver dokumenter';

  @override
  String get settingsAiSubtitle =>
      'Konfigurer AI-udbydere, modeller og prompts';

  @override
  String get settingsAiTitle => 'AI-indstillinger';

  @override
  String get settingsAiUsageSubtitle =>
      'Omkostninger, energi og CO₂e af AI-opkald';

  @override
  String get settingsAiUsageTitle => 'Anvendelse og indvirkning';

  @override
  String get settingsBeamPageEditModelTitle => 'Rediger model';

  @override
  String get settingsBeamPageEditProfileTitle => 'Rediger profil';

  @override
  String get settingsCategoriesCreateTitle => 'Opret kategori';

  @override
  String get settingsCategoriesDetailsLabel => 'Rediger kategori';

  @override
  String get settingsCategoriesEmptyState => 'Ingen kategorier endnu';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Opret en kategori til at organisere dine bidrag';

  @override
  String get settingsCategoriesErrorLoading => 'Fejlindlæsningskategorier';

  @override
  String get settingsCategoriesNameLabel => 'Kategorinavn';

  @override
  String settingsCategoriesNoMatchQuery(String query) {
    return 'Ingen kategorier matcher \"$query\"';
  }

  @override
  String get settingsCategoriesSearchHint => 'Søgekategorier...';

  @override
  String get settingsCategoriesSubtitle => 'Kategorier med AI-indstillinger';

  @override
  String settingsCategoriesTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver',
      one: '$count opgave',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTitle => 'Kategorier';

  @override
  String get settingsCelebrationsChecklistDescription =>
      'Et pop og gnister, når du krydser en genstand af';

  @override
  String get settingsCelebrationsChecklistTitle => 'Tjeklistepunkter';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Tilpas';

  @override
  String get settingsCelebrationsCustomizeTooltip => 'Tilpas denne stil';

  @override
  String get settingsCelebrationsEnabledDescription =>
      'Master switch til fuldførelsesudsmykninger. Off skjuler alle animationer; Haptikere beholder deres egen kontakt.';

  @override
  String get settingsCelebrationsEnabledTitle => 'Fejringsanimationer';

  @override
  String get settingsCelebrationsGroupLook => 'Se';

  @override
  String get settingsCelebrationsGroupMotion => 'Bevægelse';

  @override
  String get settingsCelebrationsGroupShape => 'Form';

  @override
  String get settingsCelebrationsHabitsDescription =>
      'Glød og gnistrede, når du gennemfører en vane';

  @override
  String get settingsCelebrationsHabitsTitle => 'Vaner';

  @override
  String get settingsCelebrationsHapticsDescription =>
      'En kort summen, når du er færdig med noget — uafhængigt af animationen.';

  @override
  String get settingsCelebrationsHapticsTitle => 'Haptik ved fuldførelse';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Mellemrum';

  @override
  String get settingsCelebrationsKnobCount => 'Partikler';

  @override
  String get settingsCelebrationsKnobDescClearCenter => 'Tomt rum i midten';

  @override
  String get settingsCelebrationsKnobDescCount =>
      'Hvor mange partikler flyver ud';

  @override
  String get settingsCelebrationsKnobDescFallout =>
      'Hvor langt gnister driver ned';

  @override
  String get settingsCelebrationsKnobDescFanSpread => 'Bredde på ventilatoren';

  @override
  String get settingsCelebrationsKnobDescGlow => 'Styrken af gløden';

  @override
  String get settingsCelebrationsKnobDescGravity =>
      'Hvor hurtigt partikler falder';

  @override
  String get settingsCelebrationsKnobDescHalo => 'Haloens styrke';

  @override
  String get settingsCelebrationsKnobDescInnerRing =>
      'Størrelsen på den indre ring';

  @override
  String get settingsCelebrationsKnobDescLaunch => 'Forsinkelse før udbruddet';

  @override
  String get settingsCelebrationsKnobDescPop => 'Når de springer';

  @override
  String get settingsCelebrationsKnobDescReach =>
      'Hvor langt partikler bevæger sig';

  @override
  String get settingsCelebrationsKnobDescRise =>
      'Hvordan partikler stiger højt';

  @override
  String get settingsCelebrationsKnobDescSize => 'Hvor stor hver partikel er';

  @override
  String get settingsCelebrationsKnobDescSpeedSpread =>
      'Variation i partikelhastighed';

  @override
  String get settingsCelebrationsKnobDescSpin =>
      'Hvor hurtigt brikkerne drejer';

  @override
  String get settingsCelebrationsKnobDescSpread => 'Bredden af sprøjtet';

  @override
  String get settingsCelebrationsKnobDescSway => 'Hvor meget brikkerne svajer';

  @override
  String get settingsCelebrationsKnobDescSwell => 'Hvor meget de vokser';

  @override
  String get settingsCelebrationsKnobDescTrail => 'Længde af hver sti';

  @override
  String get settingsCelebrationsKnobDescTwinkle =>
      'Hvor meget partikler blinker';

  @override
  String get settingsCelebrationsKnobDescUpward => 'Hvor stærkt de stiger';

  @override
  String get settingsCelebrationsKnobDescWobble => 'Hvor meget brikker vipper';

  @override
  String get settingsCelebrationsKnobFallout => 'Eftervirkninger';

  @override
  String get settingsCelebrationsKnobFanSpread => 'Viftespredning';

  @override
  String get settingsCelebrationsKnobGlow => 'Glød';

  @override
  String get settingsCelebrationsKnobGravity => 'Tyngdekraft';

  @override
  String get settingsCelebrationsKnobHalo => 'Halo';

  @override
  String get settingsCelebrationsKnobInnerRing => 'Indre ring';

  @override
  String get settingsCelebrationsKnobLaunch => 'Opsendelsestid';

  @override
  String get settingsCelebrationsKnobPop => 'Poppunkt';

  @override
  String get settingsCelebrationsKnobReach => 'Rækkevidde';

  @override
  String get settingsCelebrationsKnobRise => 'Højde';

  @override
  String get settingsCelebrationsKnobSize => 'Størrelse';

  @override
  String get settingsCelebrationsKnobSpeedSpread => 'Hastighedsvariation';

  @override
  String get settingsCelebrationsKnobSpin => 'Spin';

  @override
  String get settingsCelebrationsKnobSpread => 'Spredningsbue';

  @override
  String get settingsCelebrationsKnobSway => 'Svaj';

  @override
  String get settingsCelebrationsKnobSwell => 'Svulme';

  @override
  String get settingsCelebrationsKnobTrail => 'Stiens længde';

  @override
  String get settingsCelebrationsKnobTwinkle => 'Blink';

  @override
  String get settingsCelebrationsKnobUpward => 'Stigning';

  @override
  String get settingsCelebrationsKnobWobble => 'Vippe';

  @override
  String get settingsCelebrationsPlaygroundHint =>
      'Tryk på den fremhævede række for at forhåndsvise';

  @override
  String get settingsCelebrationsPlaygroundLiveNote =>
      'Ændringer gemmer og gælder overalt med det samme';

  @override
  String get settingsCelebrationsPreviewChecklistItem => 'Tjek mig';

  @override
  String get settingsCelebrationsPreviewDescription =>
      'Tryk på en kontrol for at spille din valgte stil.';

  @override
  String get settingsCelebrationsPreviewDone => 'Færdig';

  @override
  String get settingsCelebrationsPreviewHabit => 'Habit';

  @override
  String get settingsCelebrationsPreviewSample1 => 'Morgentur';

  @override
  String get settingsCelebrationsPreviewSample2 => 'Færdiggør rapporten';

  @override
  String get settingsCelebrationsPreviewSample3 => 'Vand planterne';

  @override
  String get settingsCelebrationsPreviewTitle => 'Prøv det';

  @override
  String get settingsCelebrationsReplay => 'Omkamp';

  @override
  String get settingsCelebrationsResetToast => 'Stilnulstilling til standard';

  @override
  String get settingsCelebrationsResetToDefault => 'Nulstil til standard';

  @override
  String get settingsCelebrationsResetUndo => 'Fortryd';

  @override
  String get settingsCelebrationsSectionDescription =>
      'Spil et flourish, når du er færdig med noget. At slå én fra bevarer fuldførelsen, og den er haptisk — den springer bare animationen over.';

  @override
  String get settingsCelebrationsSectionTitle => 'Fejring af færdiggørelse';

  @override
  String get settingsCelebrationsStyleDescription =>
      'Tryk på et kort for at forhåndsvise en feststil og gør den til din.';

  @override
  String get settingsCelebrationsStyleTitle => 'Stil';

  @override
  String get settingsCelebrationsSubtitle => 'Fejring af færdiggørelse';

  @override
  String get settingsCelebrationsTasksDescription =>
      'Gløder og gnistrer, når du flytter en opgave til Færdig';

  @override
  String get settingsCelebrationsTasksTitle => 'Opgaver';

  @override
  String get settingsCelebrationsTitle => 'Animationer';

  @override
  String get settingsCelebrationsVariantBubbles => 'Bobler';

  @override
  String get settingsCelebrationsVariantCombine => 'Kombiner to';

  @override
  String get settingsCelebrationsVariantCombineDescription =>
      'To tilfældige stilarter, lagdelt, hver gang';

  @override
  String get settingsCelebrationsVariantConfetti => 'Konfetti';

  @override
  String get settingsCelebrationsVariantEmbers => 'Embers';

  @override
  String get settingsCelebrationsVariantFireworks => 'Fyrværkeri';

  @override
  String get settingsCelebrationsVariantRandom => 'Tilfældigt';

  @override
  String get settingsCelebrationsVariantRandomDescription =>
      'En frisk stil ved hver færdiggørelse';

  @override
  String get settingsCelebrationsVariantSparks => 'Sparks';

  @override
  String get settingsCompanionSubtitle => 'Udseende, stemme og personlighed';

  @override
  String get settingsCompanionTitle => 'Følgesvend';

  @override
  String get settingsConflictsTitle => 'Synkroniseringskonflikter';

  @override
  String get settingsDashboardDetailsLabel => 'Rediger dashboard';

  @override
  String get settingsDashboardSaveLabel => 'Gem';

  @override
  String get settingsDashboardsCreateTitle => 'Opret dashboard';

  @override
  String get settingsDashboardsEmptyState => 'Ingen dashboards endnu';

  @override
  String get settingsDashboardsEmptyStateHint =>
      'Tryk på +-knappen for at oprette dit første dashboard.';

  @override
  String get settingsDashboardsErrorLoading => 'Fejlindlæsning af dashboards';

  @override
  String settingsDashboardsNoMatchQuery(String query) {
    return 'Ingen dashboards matcher \"$query\"';
  }

  @override
  String get settingsDashboardsSearchHint => 'Søge dashboards...';

  @override
  String get settingsDashboardsSubtitle => 'Tilpas dine dashboardvisninger';

  @override
  String get settingsDashboardsTitle => 'Dashboards';

  @override
  String settingsDefinitionCreatedAt(String timestamp) {
    return 'Oprettet $timestamp';
  }

  @override
  String get settingsDefinitionsSubtitle =>
      'Vaner, kategorier, etiketter, dashboards og målbare ting';

  @override
  String get settingsDefinitionsTitle => 'Definitioner';

  @override
  String settingsDefinitionUpdatedAt(String timestamp) {
    return 'Sidst ændret $timestamp';
  }

  @override
  String get settingsFlagsEmptySearch => 'Ingen flag matcher din søgning';

  @override
  String get settingsFlagsEmptySearchSectionsHint =>
      'Leder du efter Vaner, Projekter eller Daily OS? De findes under Indstillinger → Sektioner.';

  @override
  String get settingsFlagsGroupAdvanced => 'AVANCERET OG EKSPERIMENTELT';

  @override
  String get settingsFlagsGroupPreferences => 'PRÆFERENCER';

  @override
  String get settingsFlagsSearchHint => 'Søg i flag';

  @override
  String get settingsFlagsSubtitle =>
      'Konfigurer funktionsflag og indstillinger';

  @override
  String get settingsFlagsTitle => 'Konfigurationsflag';

  @override
  String get settingsGitHubSubtitle =>
      'Dit token til at knytte pull requests til opgaver';

  @override
  String get settingsGitHubTitle => 'GitHub';

  @override
  String get settingsHabitsCreateTitle => 'Opret vane';

  @override
  String get settingsHabitsDeleteTooltip => 'Slet vane';

  @override
  String get settingsHabitsDescriptionLabel => 'Beskrivelse (valgfrit)';

  @override
  String get settingsHabitsEmptyState => 'Ingen vaner endnu';

  @override
  String get settingsHabitsEmptyStateHint =>
      'Tryk på +-knappen for at oprette din første vane.';

  @override
  String get settingsHabitsErrorLoading => 'Fejlindlæsningsvaner';

  @override
  String get settingsHabitsNameLabel => 'Vanens navn';

  @override
  String settingsHabitsNoMatchQuery(String query) {
    return 'Ingen vaner matcher \"$query\"';
  }

  @override
  String get settingsHabitsPrivateLabel => 'Privat: ';

  @override
  String get settingsHabitsSaveLabel => 'Gem';

  @override
  String get settingsHabitsSearchHint => 'Søgevaner...';

  @override
  String get settingsHabitsSubtitle => 'Styr dine vaner og rutiner';

  @override
  String get settingsHabitsTitle => 'Vaner';

  @override
  String get settingsHealthImportAccessHint =>
      'Nogle data kunne ikke læses. Hvis du har slået Lottis adgang fra i enhedens privatlivsindstillinger for sundhed, kan Lotti ikke bede om den igen — slå den til der.';

  @override
  String get settingsHealthImportActivity => 'Aktivitet';

  @override
  String get settingsHealthImportActivityDescription =>
      'Skridt, etager og gåafstand';

  @override
  String get settingsHealthImportAll => 'Importér alt';

  @override
  String get settingsHealthImportBloodPressure => 'Blodtryk';

  @override
  String get settingsHealthImportBloodPressureDescription =>
      'Systoliske og diastoliske værdier';

  @override
  String get settingsHealthImportBodyMeasurement => 'Kropsmål';

  @override
  String get settingsHealthImportBodyMeasurementDescription =>
      'Vægt, kropsfedt, BMI og højde';

  @override
  String get settingsHealthImportDataSectionTitle => 'Data der skal importeres';

  @override
  String get settingsHealthImportFromDate => 'Start';

  @override
  String get settingsHealthImportHeartRate => 'Puls';

  @override
  String get settingsHealthImportHeartRateDescription =>
      'Hvilepuls, gangpuls og variabilitet';

  @override
  String get settingsHealthImportOpenSettings => 'Åbn indstillinger';

  @override
  String settingsHealthImportQuickRange(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Seneste $days dage',
      one: 'Seneste døgn',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportRangeSectionTitle => 'Tidsrum';

  @override
  String get settingsHealthImportSleep => 'Søvn';

  @override
  String get settingsHealthImportSleepDescription =>
      'Tid i sengen og søvnfaser';

  @override
  String get settingsHealthImportStatusFailed =>
      'Import mislykkedes — se logfilerne';

  @override
  String settingsHealthImportStatusImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count værdier importeret',
      one: '1 værdi importeret',
      zero: 'Ingen nye værdier',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportStatusNoDataOrAccess =>
      'Ingen data — tjek Lottis adgang i din sundhedsapp';

  @override
  String get settingsHealthImportStatusPermissionDenied =>
      'Adgang nægtet — giv Lotti adgang i din sundhedsapp';

  @override
  String get settingsHealthImportStatusRunning => 'Importerer…';

  @override
  String get settingsHealthImportStatusUnsupportedType =>
      'Denne datatype understøttes ikke længere';

  @override
  String get settingsHealthImportSubtitle =>
      'Importér fra Apple Health eller Health Connect';

  @override
  String get settingsHealthImportTitle => 'Sundhedsimport';

  @override
  String get settingsHealthImportToDate => 'Slut';

  @override
  String get settingsHealthImportUnavailable =>
      'Sundhedsdata er kun tilgængelige på iOS og Android';

  @override
  String get settingsHealthImportWorkout => 'Træning';

  @override
  String get settingsHealthImportWorkoutDescription =>
      'Træning med distance og forbrændt energi';

  @override
  String get settingsKeyboardShortcutsSubtitle =>
      'Lær tastaturkombinationerne for hurtigere navigation og redigering på skrivebordet';

  @override
  String get settingsKeyboardShortcutsTitle => 'Tastaturgenveje';

  @override
  String get settingsLabelsCategoriesAdd => 'Tilføj kategori';

  @override
  String get settingsLabelsCategoriesHeading => 'Relevante kategorier';

  @override
  String get settingsLabelsCategoriesNone => 'Gælder for alle kategorier';

  @override
  String get settingsLabelsCategoriesRemoveTooltip => 'Fjern';

  @override
  String get settingsLabelsColorHeading => 'Farve';

  @override
  String get settingsLabelsColorSubheading => 'Hurtige forudindstillinger';

  @override
  String get settingsLabelsCreateTitle => 'Opret label';

  @override
  String get settingsLabelsDeleteConfirmAction => 'Slet';

  @override
  String settingsLabelsDeleteConfirmMessage(Object labelName) {
    return 'Er du sikker på, at du vil slette \"$labelName\"? Opgaver med denne etiket mister opgaven.';
  }

  @override
  String get settingsLabelsDeleteConfirmTitle => 'Slet label';

  @override
  String settingsLabelsDeleteSuccess(Object labelName) {
    return 'Label \"$labelName\" slettet';
  }

  @override
  String get settingsLabelsDescriptionHint =>
      'Forklar, hvornår du skal anvende denne mærkat.';

  @override
  String get settingsLabelsDescriptionLabel => 'Beskrivelse (valgfrit)';

  @override
  String get settingsLabelsEditTitle => 'Rediger label';

  @override
  String get settingsLabelsEmptyState => 'Ingen etiketter endnu';

  @override
  String get settingsLabelsEmptyStateHint =>
      'Tryk på +-knappen for at oprette din første label.';

  @override
  String get settingsLabelsErrorLoading => 'Ikke indlæst etiketter';

  @override
  String get settingsLabelsNameHint =>
      'Fejl, frigivelsesblokering, synkronisering...';

  @override
  String get settingsLabelsNameLabel => 'Labelnavn';

  @override
  String settingsLabelsNoMatchCreate(String query) {
    return 'Opret \"$query\"-mærkaten';
  }

  @override
  String settingsLabelsNoMatchQuery(String query) {
    return 'Ingen etiketter matcher \"$query\"';
  }

  @override
  String get settingsLabelsPrivateDescription =>
      'Kun synlig, når private bidrag vises';

  @override
  String get settingsLabelsPrivateTitle => 'Privat';

  @override
  String get settingsLabelsSearchHint => 'Søgeetiketter...';

  @override
  String get settingsLabelsSubtitle =>
      'Organiser opgaver med farvede etiketter';

  @override
  String get settingsLabelsTitle => 'Etiketter';

  @override
  String settingsLabelsUsageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver',
      one: '1 opgave',
    );
    return '$_temp0';
  }

  @override
  String get settingsLoggingDomainsSubtitle =>
      'Styr hvilke domæner der skriver til loggen';

  @override
  String get settingsLoggingDomainsTitle => 'Logningsdomæner';

  @override
  String get settingsLoggingGlobalToggle => 'Aktiver logning';

  @override
  String get settingsLoggingGlobalToggleSubtitle =>
      'Hovedkontakt til al logning';

  @override
  String get settingsLoggingSlowQueries => 'Langsomme databaseforespørgsler';

  @override
  String get settingsLoggingSlowQueriesSubtitle =>
      'Skriver langsomme forespørgsler til slow_queries-YYYY-MM-DD.log';

  @override
  String get settingsMaintenanceOnboardingAnimationGallerySubtitle =>
      'Sammenlign velkomstanimationer + forbind side live (fejlsøgning)';

  @override
  String get settingsMaintenanceOnboardingAnimationGalleryTitle =>
      'Onboarding animationsgalleri';

  @override
  String get settingsMaintenanceOnboardingWelcomeSubtitle =>
      'Forhåndsvisning af FTUE-velkomsten + udbyderfliser (fejlfinding)';

  @override
  String get settingsMaintenanceOnboardingWelcomeTitle =>
      'Vis onboarding-velkomst';

  @override
  String get settingsMaintenanceTitle => 'Vedligeholdelse';

  @override
  String get settingsManualLanguageCzechTitle => 'Tjekkisk';

  @override
  String get settingsManualLanguageDanishTitle => 'Dansk';

  @override
  String get settingsManualLanguageDutchTitle => 'Hollandsk';

  @override
  String get settingsManualLanguageEnglishTitle => 'Engelsk';

  @override
  String get settingsManualLanguageFollowSystemSubtitle =>
      'Brug dit enhedssprog, når manualen understøtter det; ellers brug engelsk.';

  @override
  String get settingsManualLanguageFollowSystemTitle => 'Følg systemet';

  @override
  String get settingsManualLanguageFrenchTitle => 'Fransk';

  @override
  String get settingsManualLanguageGermanTitle => 'Tysk';

  @override
  String get settingsManualLanguageItalianTitle => 'Italiensk';

  @override
  String get settingsManualLanguagePortugueseTitle => 'Portugisisk';

  @override
  String get settingsManualLanguageRomanianTitle => 'Rumænsk';

  @override
  String get settingsManualLanguageSpanishTitle => 'Spansk';

  @override
  String get settingsManualLanguageSwedishTitle => 'Svensk';

  @override
  String get settingsManualLanguageTitle => 'Sprog';

  @override
  String get settingsMatrixAcceptVerificationLabel =>
      'Anden enhed viser emojis, fortsæt';

  @override
  String get settingsMatrixCancel => 'Annuller';

  @override
  String get settingsMatrixContinueVerificationLabel =>
      'Accepter på en anden enhed for at fortsætte';

  @override
  String get settingsMatrixDiagnosticCopied =>
      'Diagnostisk info kopieret til clipboard';

  @override
  String get settingsMatrixDiagnosticCopyButton => 'Kopier til udklipsholderen';

  @override
  String get settingsMatrixDiagnosticDialogTitle =>
      'Synkroniseringsdiagnostisk info';

  @override
  String get settingsMatrixDiagnosticShowButton => 'Tekniske detaljer';

  @override
  String get settingsMatrixLastUpdated => 'Sidst opdateret:';

  @override
  String get settingsMatrixMaintenanceSubtitle =>
      'Matrix-vedligeholdelse og gendannelse';

  @override
  String get settingsMatrixMaintenanceTitle => 'Vedligeholdelse';

  @override
  String get settingsMatrixMetrics => 'Synkroniseringsmålinger';

  @override
  String get settingsMatrixNextPage => 'Næste side';

  @override
  String get settingsMatrixPreviousPage => 'Forrige side';

  @override
  String get settingsMatrixSentMessagesLabel => 'Sendte beskeder:';

  @override
  String settingsMatrixSentMessageType(String eventType) {
    return 'Sendt ($eventType)';
  }

  @override
  String get settingsMatrixStartVerificationLabel => 'Start verifikation';

  @override
  String get settingsMatrixStatsTitle => 'Matrixstatistikker';

  @override
  String get settingsMatrixTitle => 'Synkroniseringsindstillinger';

  @override
  String get settingsMatrixVerificationCancelledLabel =>
      'Annulleret på anden enhed...';

  @override
  String get settingsMatrixVerificationSuccessConfirm => 'Forstået';

  @override
  String get settingsMatrixVerifyLabel => 'Bekræft';

  @override
  String get settingsMeasurableAggregationHelper =>
      'Hvordan dagens indgange kombineres på diagrammer';

  @override
  String get settingsMeasurableAggregationLabel => 'Standard aggregeringstype';

  @override
  String get settingsMeasurableChoiceAdd => 'Tilføj valg';

  @override
  String settingsMeasurableChoiceArchive(String title) {
    return 'Arkivér $title';
  }

  @override
  String get settingsMeasurableChoiceNameHint => 'Navn på valg';

  @override
  String get settingsMeasurableChoiceNameRequired => 'Giv dette valg et navn';

  @override
  String settingsMeasurableChoiceReorder(String title) {
    return 'Flyt $title';
  }

  @override
  String settingsMeasurableChoiceRestore(String title) {
    return 'Gendan $title';
  }

  @override
  String get settingsMeasurableChoicesArchivedDescription =>
      'Skjult ved registrering; poster, der brugte dem, viser stadig deres navn.';

  @override
  String get settingsMeasurableChoicesArchivedTitle => 'Arkiverede valg';

  @override
  String get settingsMeasurableChoicesDescription =>
      'Når du registrerer, vælger du ét af dem. Omdøb eller omarranger dem når som helst – allerede registrerede poster beholder deres valg.';

  @override
  String get settingsMeasurableChoicesRequired => 'Tilføj mindst ét valg';

  @override
  String get settingsMeasurableChoicesTitle => 'Valgmuligheder';

  @override
  String get settingsMeasurableDeleteTooltip => 'Slet målbar type';

  @override
  String get settingsMeasurableDescriptionLabel => 'Beskrivelse (valgfrit)';

  @override
  String get settingsMeasurableDetailsLabel => 'Rediger målbar';

  @override
  String get settingsMeasurableNameLabel => 'Målbart navn';

  @override
  String get settingsMeasurablePrivateLabel => 'Privat: ';

  @override
  String get settingsMeasurableSaveLabel => 'Gem';

  @override
  String get settingsMeasurablesCreateTitle => 'Opret målbar';

  @override
  String get settingsMeasurablesEmptyState => 'Ingen målbare ting endnu';

  @override
  String get settingsMeasurablesEmptyStateHint =>
      'Målbare er værdier, du følger over tid — vægt, vand, skridt eller et valg som hvor udhvilet du føler dig.';

  @override
  String get settingsMeasurablesErrorLoading => 'Fejlindlæsning af målbare';

  @override
  String settingsMeasurablesNoMatchQuery(String query) {
    return 'Ingen målbare størrelser matcher \"$query\"';
  }

  @override
  String get settingsMeasurablesSearchHint => 'Søgemål...';

  @override
  String get settingsMeasurablesSubtitle => 'Konfigurér målbare datatyper';

  @override
  String get settingsMeasurablesTitle => 'Målbare ting';

  @override
  String get settingsMeasurableUnitLabel => 'Enhedsforkortelse (valgfrit)';

  @override
  String get settingsMeasurableValueKindChoice => 'Valg';

  @override
  String get settingsMeasurableValueKindHelper =>
      'Et tal med enhed, eller et af de valg, du selv definerer';

  @override
  String get settingsMeasurableValueKindLabel => 'Registreres som';

  @override
  String get settingsMeasurableValueKindNumber => 'Tal';

  @override
  String get settingsNotificationsAgentCopyDescription =>
      'En mål- eller kontaktadvarsel bruger ordene fra agentens banner i stedet for en fast linje. Den kan nævne detaljer og vises på låseskærmen.';

  @override
  String get settingsNotificationsAgentCopyTitle =>
      'Advarsler med agentens egne ord';

  @override
  String get settingsNotificationsAllowTitle => 'Tillad notifikationer';

  @override
  String get settingsNotificationsBadgeDescription =>
      'Viser på appikonet, hvor mange opgaver der er i gang.';

  @override
  String get settingsNotificationsBadgeTitle => 'Antal opgaver på appikonet';

  @override
  String get settingsNotificationsCheckInRemindersDescription =>
      'Når det er tid til at kontakte nogen.';

  @override
  String get settingsNotificationsCheckInRemindersTitle => 'Kontaktpåmindelser';

  @override
  String get settingsNotificationsExplanation =>
      'Advarsler kommer via din enheds notifikationer. Vælg, hvilke der er en notifikation værd. Alt undtagen vanepåmindelser havner også under Notifikationer i Lotti.';

  @override
  String get settingsNotificationsGoalAlertsDescription =>
      'Når et mål kommer ud af kurs.';

  @override
  String get settingsNotificationsGoalAlertsTitle => 'Måladvarsler';

  @override
  String get settingsNotificationsHabitAutoCompletionsDescription =>
      'Når Lotti afkrydser en vane for dig ud fra dine data.';

  @override
  String get settingsNotificationsHabitAutoCompletionsTitle =>
      'Automatisk afkrydsede vaner';

  @override
  String get settingsNotificationsHabitRemindersDescription =>
      'På det tidspunkt, du har sat for en vane.';

  @override
  String get settingsNotificationsHabitRemindersTitle => 'Vanepåmindelser';

  @override
  String get settingsNotificationsKindsHeading => 'Giv mig besked om';

  @override
  String get settingsNotificationsKindsNote =>
      'Slår du en type fra, stopper kun dens advarsler. Dens poster bliver under Notifikationer, undtagen vanepåmindelser, som ikke har nogen post der.';

  @override
  String get settingsNotificationsSubtitle =>
      'Hvilke advarsler der når dig som notifikationer';

  @override
  String get settingsNotificationsSyncConflictsDescription =>
      'Når en post er redigeret på to enheder og kræver din gennemgang.';

  @override
  String get settingsNotificationsSyncConflictsTitle =>
      'Synkroniseringskonflikter';

  @override
  String get settingsNotificationsTaskSuggestionsDescription =>
      'Når en agent har forslag til en opgave, eller en opgave er forsinket.';

  @override
  String get settingsNotificationsTaskSuggestionsTitle => 'Opgaveforslag';

  @override
  String get settingsNotificationsTitle => 'Notifikationer';

  @override
  String get settingsNotificationsWordingHeading => 'Formulering';

  @override
  String get settingsOnboardingActionSubtitle =>
      'Genopblæs velkomstflowet — forbind din AI-hjerne og skab en opgave';

  @override
  String get settingsOnboardingMetricsSubtitle =>
      'FTUE-tragt — installation, aktivering, fastholdelse (fejlsøgning)';

  @override
  String get settingsOnboardingMetricsTitle => 'Onboarding-målinger';

  @override
  String get settingsOnboardingReplayTitle => 'Afspil onboarding igen';

  @override
  String get settingsOnboardingStartTitle => 'Start onboarding';

  @override
  String get settingsOnboardingStatusActivated =>
      'Du har skabt din første AI-opgave';

  @override
  String get settingsOnboardingStatusLoading => 'Indlæser...';

  @override
  String get settingsOnboardingStatusNotActivated => 'Ikke begyndt endnu';

  @override
  String get settingsOnboardingStatusTitle => 'Status';

  @override
  String get settingsOnboardingSubtitle =>
      'Afspil velkomstflowet når som helst';

  @override
  String get settingsOnboardingTestResetConfirm => 'Nulstil';

  @override
  String get settingsOnboardingTestResetConfirmQuestion =>
      'Klar onboarding-prompthistorik og målinger? Eksisterende Daily OS-planer er stadig tilgængelige, så brug en ren profil til at teste den komplette første gennemgang af Daily OS.';

  @override
  String get settingsOnboardingTestResetSubtitle =>
      'Klar prompthistorik og målinger; eksisterende Daily OS-planer er fortsat (fejlfinding)';

  @override
  String get settingsOnboardingTestResetTitle =>
      'Nulstil onboarding-teststatus';

  @override
  String get settingsOnboardingTitle => 'Onboarding';

  @override
  String get settingsOptionsTitle => 'Muligheder';

  @override
  String get settingsPreferencesSubtitle =>
      'Tematisering, animationer, notifikationer, tale og genveje';

  @override
  String get settingsPreferencesTitle => 'Præferencer';

  @override
  String get settingsResetGeminiConfirm => 'Nulstil';

  @override
  String get settingsResetGeminiConfirmQuestion =>
      'Dette vil vise Gemini-opsætningsdialogen igen. Fortsæt?';

  @override
  String get settingsResetGeminiSubtitle =>
      'Vis Gemini AI opsætningsdialogen igen';

  @override
  String get settingsResetGeminiTitle => 'Nulstil Gemini opsætningsdialog';

  @override
  String get settingsResetHintsConfirm => 'Bekræft';

  @override
  String get settingsResetHintsConfirmQuestion =>
      'Nulstille hints i appen, der vises på tværs af appen?';

  @override
  String settingsResetHintsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nulstil $count hints',
      one: 'Nulstil ét hint',
      zero: 'Nul hints',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetHintsSubtitle =>
      'Klare engangstips og onboarding-tips';

  @override
  String get settingsResetHintsTitle => 'Nulstil tips i appen';

  @override
  String get settingsSaveFailedToast => 'Dine ændringer kunne ikke gemmes';

  @override
  String get settingsSectionsIntro =>
      'Hver sektion, du slår til, får sin egen plads i navigationen. Slår du den fra, bliver den blot skjult – intet af det, du har registreret, bliver slettet.';

  @override
  String get settingsSectionsSubtitle => 'Vælg hvilke dele af Lotti du bruger';

  @override
  String get settingsSectionsTitle => 'Sektioner';

  @override
  String get settingsSpeechDictionaryAllCategories => 'Alle kategorier';

  @override
  String get settingsSpeechDictionaryCategoriesChoose => 'Vælg kategorier';

  @override
  String get settingsSpeechDictionaryCategoriesDescription =>
      'Brug kun termen til optagelser i disse kategorier, så fagudtryk ikke sniger sig ind i urelaterede transskriptioner. Uden valg gælder den overalt.';

  @override
  String get settingsSpeechDictionaryCategoriesHeading => 'Kategorier';

  @override
  String get settingsSpeechDictionaryCreateTitle => 'Tilføj term';

  @override
  String settingsSpeechDictionaryDeleteConfirmMessage(String term) {
    return '»$term« bruges ikke længere til at rette transskriptioner.';
  }

  @override
  String get settingsSpeechDictionaryDeleteConfirmTitle => 'Slet term';

  @override
  String settingsSpeechDictionaryDeleteSuccess(String term) {
    return 'Termen »$term« blev slettet';
  }

  @override
  String get settingsSpeechDictionaryEditTitle => 'Rediger term';

  @override
  String get settingsSpeechDictionaryEmptyState => 'Ingen termer endnu';

  @override
  String get settingsSpeechDictionaryEmptyStateHint =>
      'Tilføj navne, steder og fagudtryk, som talegenkendelsen staver forkert.';

  @override
  String get settingsSpeechDictionaryErrorEmpty => 'Indtast en term';

  @override
  String get settingsSpeechDictionaryErrorLoading =>
      'Ordbogen kunne ikke indlæses';

  @override
  String get settingsSpeechDictionaryMisheardDescription =>
      'Stavemåder, termen ofte bliver til, adskilt af semikolon. De hjælper korrekturtrinnet med at genkende den, som stadig afgør ud fra sammenhængen.';

  @override
  String get settingsSpeechDictionaryMisheardHeading => 'Fejlhørt som';

  @override
  String get settingsSpeechDictionaryMisheardHint =>
      'Cuban Eddies; Cooper Netties';

  @override
  String settingsSpeechDictionaryNoMatchCreate(String query) {
    return 'Tilføj »$query«';
  }

  @override
  String settingsSpeechDictionaryNoMatchQuery(String query) {
    return 'Ingen termer matcher »$query«';
  }

  @override
  String get settingsSpeechDictionarySearchHint => 'Søg i termer…';

  @override
  String get settingsSpeechDictionarySubtitle =>
      'Navne, steder og fagudtryk til transskription';

  @override
  String get settingsSpeechDictionaryTermHint => 'Kubernetes';

  @override
  String get settingsSpeechDictionaryTermLabel => 'Term';

  @override
  String get settingsSpeechDictionaryTitle => 'Taleordbog';

  @override
  String get settingsSpeechSubtitle => 'Stemme og højtlæsning';

  @override
  String get settingsSpeechTitle => 'Tale';

  @override
  String get settingsSyncConflictsSubtitle => 'Løs synkroniseringskonflikter';

  @override
  String get settingsSyncNodeProfileCapabilitiesEmpty =>
      'Ingen opdaget — automatisk udløser af synkroniseret lydinferens vil ikke målrette denne enhed.';

  @override
  String get settingsSyncNodeProfileCapabilitiesLabel =>
      'Opdagede AI-kapaciteter';

  @override
  String get settingsSyncNodeProfileCapabilityOllamaLlm => 'Ollama LLM';

  @override
  String get settingsSyncNodeProfileCapabilityOmlxLlm => 'oMLX LLM';

  @override
  String get settingsSyncNodeProfileCapabilityVoxtral => 'Voxtral (lokal)';

  @override
  String get settingsSyncNodeProfileCapabilityWhisper => 'Whisper (lokal)';

  @override
  String get settingsSyncNodeProfileDisplayNameHelper =>
      'Synligt for dine andre enheder, når du vælger, hvilken profil du vil fastgøre til.';

  @override
  String get settingsSyncNodeProfileDisplayNameLabel => 'Enhedsnavn';

  @override
  String get settingsSyncNodeProfileKnownNodesEmpty =>
      'Ingen andre enheder har endnu offentliggjort en profil.';

  @override
  String get settingsSyncNodeProfileKnownNodesTitle =>
      'Kendte synkroniseringsenheder';

  @override
  String get settingsSyncNodeProfileSaveButton => 'Gem';

  @override
  String get settingsSyncNodeProfileSubtitle => 'Enhedsnavn og funktioner';

  @override
  String get settingsSyncNodeProfileTitle => 'Denne enhed';

  @override
  String get settingsSyncOutboxTitle => 'Synkroniseringsudbakke';

  @override
  String get settingsSyncStatsSubtitle =>
      'Inspicer synkroniserings-pipelinemetrikker';

  @override
  String get settingsSyncSubtitle =>
      'Konfigurer synkronisering og vis statistikker';

  @override
  String get settingsSystemHealthSubtitle =>
      'Analysér de seneste logfiler og kopiér en rapport, du kan dele';

  @override
  String get settingsSystemHealthTitle => 'Systemtilstand';

  @override
  String get settingsThemingAutomatic => 'Automatisk';

  @override
  String get settingsThemingDark => 'Mørkt udseende';

  @override
  String get settingsThemingLight => 'Lys udseende';

  @override
  String get settingsThemingSubtitle => 'Tilpas appens udseende og temaer';

  @override
  String get settingsThemingTitle => 'Tematisering';

  @override
  String get settingsTreeCategoryEmptyBody =>
      'Vælg en underindstilling til venstre.';

  @override
  String get settingsTreeEmptyStateBody =>
      'Vælg et afsnit til venstre for at begynde.';

  @override
  String get settingsTreeResizeHandleLabel =>
      'Tilpas størrelsen på indstillingstræet';

  @override
  String get settingsTreeRootCrumb => 'Indstillinger';

  @override
  String get settingsWhatsNewSubtitle =>
      'Se de seneste opdateringer og funktioner';

  @override
  String get settingsWhatsNewTitle => 'Hvad er nyt';

  @override
  String get settingsYearInSpaceSubtitle => 'Flyv gennem dit seneste år i 3D';

  @override
  String get sherpaAllFamilies => 'Alle familier';

  @override
  String sherpaCatalogMatches(int count, int total) {
    return '$count af $total modeller';
  }

  @override
  String sherpaDeleteModel(String model) {
    return 'Fjern $model fra denne enhed';
  }

  @override
  String get sherpaDownloadAction => 'Download';

  @override
  String sherpaDownloadModel(String model) {
    return 'Download $model';
  }

  @override
  String get sherpaInstalledModelsTitle => 'Installerede modeller';

  @override
  String get sherpaInstallingModel => 'Installerer model';

  @override
  String get sherpaLanguageCantonese => 'Kantonesisk';

  @override
  String get sherpaModelCatalogTitle => 'Modelkatalog';

  @override
  String get sherpaModelConfigurationError =>
      'Modellen er downloadet, men dens konfiguration kunne ikke gemmes.';

  @override
  String get sherpaModelError => 'Modelhandlingen mislykkedes. Prøv igen.';

  @override
  String get sherpaModelFamily => 'Modelfamilie';

  @override
  String get sherpaModelInstalled => 'Downloadet';

  @override
  String get sherpaModelNotInstalled => 'Download en model på denne enhed';

  @override
  String sherpaModelSizeGB(String size) {
    return '$size GB · Flersproget';
  }

  @override
  String sherpaModelSizeMB(String size) {
    return '$size MB · Flersproget';
  }

  @override
  String get sherpaProviderDescription =>
      'Transskriber på denne enhed uden en server. Download en model, og vælg den derefter i din inferensprofil.';

  @override
  String get sidebarActiveSectionTitle => 'Aktivitet';

  @override
  String get sidebarActivityCollapseTooltip => 'Skjul aktivitet';

  @override
  String get sidebarActivityExpandTooltip => 'Udvid aktiviteten';

  @override
  String get sidebarAudioRecordingStatusLabel => 'Indspilning';

  @override
  String get sidebarRunningTimerLabel => 'Kørende timer';

  @override
  String get sidebarRunningTimerStopTooltip => 'Stop timer';

  @override
  String get sidebarTimerStatusLabel => 'Timer';

  @override
  String get sidebarToggleCollapseLabel => 'Skjul sidebjælken';

  @override
  String get sidebarToggleExpandLabel => 'Udvid sidebjælken';

  @override
  String sidebarWakesActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive',
      one: '1 aktiv',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesCancelTooltip => 'Annullér agent';

  @override
  String get sidebarWakesHeader => 'Agenter';

  @override
  String get sidebarWakesNow => 'nu';

  @override
  String get sidebarWakesOpenList => 'Åbn liste';

  @override
  String get sidebarWakesOpenTask => 'Åbn opgave';

  @override
  String sidebarWakesQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count i kø',
      one: '1 i kø',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesQueuedLabel => 'Sat i kø';

  @override
  String get sidebarWakesWorkingLabel => 'Arbejder';

  @override
  String get skillsSectionTitle => 'Færdigheder';

  @override
  String get socialImportAddFile => 'Tilføj endnu en fil';

  @override
  String get socialImportAnother => 'Importér endnu en eksport';

  @override
  String get socialImportBrokenBody =>
      'Enheden kunne ikke gemme en fil. Tjek, at der er nok ledig plads, og fortsæt så. Intet importeres to gange.';

  @override
  String get socialImportBrokenTitle => 'Importen stoppede';

  @override
  String get socialImportCanLeave =>
      'Du kan forlade denne side. Importen fortsætter.';

  @override
  String get socialImportCategory => 'Kategori (valgfrit)';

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

    return 'Opslag pr. år, $from til $to. Flest i $year: $countString.';
  }

  @override
  String get socialImportChooseFiles => 'Vælg ZIP-filer';

  @override
  String get socialImportChooseOther => 'Vælg en anden fil';

  @override
  String get socialImportCityCredit => 'Bynavne: GeoNames, CC BY 4.0';

  @override
  String get socialImportDamagedBody =>
      'Måske er downloadet ufuldstændigt. Download eksporten igen, og vælg så den nye fil.';

  @override
  String get socialImportDamagedTitle => 'Denne fil kan ikke læses';

  @override
  String socialImportDeletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString opslag, du har slettet, forbliver slettet.',
      one: '1 opslag, du har slettet, forbliver slettet.',
    );
    return '$_temp0';
  }

  @override
  String get socialImportDeleteZips =>
      'Du kan nu slette ZIP-filerne. Lotti har sine egne kopier af billederne og videoerne.';

  @override
  String get socialImportDoneBody => 'Nu i din tidslinje.';

  @override
  String socialImportFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString poster kunne ikke gemmes',
      one: '1 post kunne ikke gemmes',
    );
    return '$_temp0';
  }

  @override
  String get socialImportFilesTitle => '2. Tilføj filerne her';

  @override
  String get socialImportGoOn => 'Fortsæt';

  @override
  String get socialImportGoToBeginning => 'Gå til begyndelsen';

  @override
  String get socialImportHtmlBody =>
      'Lotti kan kun læse JSON-formatet. Bed om eksporten igen, og vælg JSON som format.';

  @override
  String get socialImportHtmlTitle => 'Denne eksport er i HTML';

  @override
  String socialImportJoined(String date) {
    return 'Du blev medlem den $date. Det bliver begyndelsen på din tidslinje.';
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
          '$countString opslag er her allerede. Dine noter, billeder og ændringer bliver, som de er.',
      one: '1 opslag er her allerede. Dine noter, billeder og ændringer bliver, som de er.',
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
      other: '$countString elementer kunne ikke importeres',
      one: '1 element kunne ikke importeres',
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
      other: '$countString opslag viser deres likes',
      one: '1 opslag viser sine likes',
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
      other: '$countString billeder eller videoer er ikke i eksporten',
      one: '1 billede eller video er ikke i eksporten',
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
      other: '$countString nye opslag',
      one: '1 nyt opslag',
    );
    return '$_temp0';
  }

  @override
  String get socialImportNothingNew => 'Alt i denne eksport er her allerede';

  @override
  String get socialImportPartBody =>
      'Opslagene nævner dem, men de er ikke i disse filer. Din eksport kom sandsynligvis i flere dele. Tilføj de andre, eller importér uden dem.';

  @override
  String socialImportPartTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString billeder og videoer mangler',
      one: '1 billede eller video mangler',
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
      other: '$countString billeder',
      one: '1 billede',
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
      other: '$countString opslag har et sted',
      one: '1 opslag har et sted',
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
      other: '$countString opslag',
      one: '1 opslag',
    );
    return '$_temp0';
  }

  @override
  String get socialImportPrivacy =>
      'Filerne læses på denne enhed. Importerede opslag synkroniseres derefter til dine egne enheder, som alle dine poster. De sendes ikke til nogen AI.';

  @override
  String socialImportProgress(int total, String year) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'af $totalString. Nu ved $year.';
  }

  @override
  String get socialImportReading => 'Læser din eksport…';

  @override
  String get socialImportShowInLogbook => 'Vis i logbogen';

  @override
  String socialImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importér $countString opslag',
      one: 'Importér 1 opslag',
    );
    return '$_temp0';
  }

  @override
  String get socialImportStep1Body =>
      'Dine oplysninger og tilladelser, og derefter eksportér dine oplysninger.';

  @override
  String get socialImportStep1Title => 'Åbn Kontocenter';

  @override
  String get socialImportStep2Body =>
      'Vælg også dine historier ved Instagram. HTML-formatet kan ikke læses.';

  @override
  String get socialImportStep2Title => 'Vælg opslag, og JSON som format';

  @override
  String get socialImportStep3Body =>
      'Det kan tage timer eller dage. Download derefter ZIP-filerne.';

  @override
  String get socialImportStep3Title => 'Vent på mailen';

  @override
  String get socialImportStepsTitle =>
      '1. Hent din eksport fra Facebook eller Instagram';

  @override
  String get socialImportStop => 'Stop importen';

  @override
  String socialImportStoppedBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString mangler endnu. Intet importeres to gange, så du kan fortsætte når som helst.';
  }

  @override
  String get socialImportStopping => 'Stopper…';

  @override
  String socialImportStoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eksporten har $countString historier',
      one: 'Eksporten har 1 historie',
    );
    return '$_temp0';
  }

  @override
  String get socialImportSubtitle => 'Hent gamle opslag ind i din tidslinje';

  @override
  String get socialImportTitle => 'Importér sociale medier';

  @override
  String socialImportUndated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString opslag har ingen dato',
      one: '1 opslag har ingen dato',
    );
    return '$_temp0';
  }

  @override
  String get socialImportUnknownBody =>
      'Det ligner ikke en eksport fra Facebook, Instagram eller X. Tjek, at du har valgt den rigtige fil.';

  @override
  String get socialImportUnknownTitle => 'Ingen opslag fundet';

  @override
  String socialImportUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString billeder eller videoer kan ikke læses',
      one: '1 billede eller video kan ikke læses',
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
      other: '$countString videoer',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get socialImportXStep1Body =>
      'Din konto, og derefter Download et arkiv med dine data.';

  @override
  String get socialImportXStep1Title => 'Åbn Indstillinger og privatliv';

  @override
  String get socialImportXStep2Body =>
      'X beder om din adgangskode og sender dig måske en kode.';

  @override
  String get socialImportXStep2Title =>
      'Bekræft, at det er dig, og anmod om arkivet';

  @override
  String get socialImportXStep3Body =>
      'X sender en mail og en notifikation, når arkivet er klar. Det kan tage et døgn eller længere. Download derefter ZIP-filen.';

  @override
  String get socialImportXStep3Title => 'Vent på beskeden';

  @override
  String get socialImportXStepsTitle => 'Eller hent dit arkiv fra X';

  @override
  String get socialImportYourFiles => 'Dine filer';

  @override
  String get socialPostAddLikes => 'Tilføj likes';

  @override
  String socialPostJoined(String platform) {
    return 'Du blev medlem af $platform';
  }

  @override
  String socialPostLikes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString likes',
      one: '1 like',
    );
    return '$_temp0';
  }

  @override
  String get socialPostLikesHint =>
      'Alle reaktioner tilsammen. Lad feltet være tomt, hvis du ikke ved det.';

  @override
  String get socialPostLikesInvalid => 'Skriv et helt tal.';

  @override
  String get socialPostLikesTitle => 'Likes';

  @override
  String socialPostStory(String platform) {
    return '$platform-historie';
  }

  @override
  String socialPostWith(String names) {
    return 'med $names';
  }

  @override
  String get speechLanguageAfrikaans => 'Afrikaans';

  @override
  String get speechLanguageAlbanian => 'Albansk';

  @override
  String get speechLanguageAmharic => 'Amharisk';

  @override
  String get speechLanguageArmenian => 'Armensk';

  @override
  String get speechLanguageAssamese => 'Assamesisk';

  @override
  String get speechLanguageAzerbaijani => 'Aserbajdsjansk';

  @override
  String get speechLanguageBashkir => 'Bashkir';

  @override
  String get speechLanguageBelarusian => 'Belarusisk';

  @override
  String get speechLanguageBosnian => 'Bosnisk';

  @override
  String get speechLanguageBurmese => 'Burmesisk';

  @override
  String get speechLanguageChineseSimplified => 'Forenklet kinesisk';

  @override
  String get speechLanguageChineseTraditional => 'Traditionelt kinesisk';

  @override
  String get speechLanguageGeorgian => 'Georgisk';

  @override
  String get speechLanguageGujarati => 'Gujarati';

  @override
  String get speechLanguageIcelandic => 'Islandsk';

  @override
  String get speechLanguageKannada => 'Kannada';

  @override
  String get speechLanguageKazakh => 'Kasakhisk';

  @override
  String get speechLanguageKhmer => 'Khmer';

  @override
  String get speechLanguageKurdishKurmanji => 'Kurdisk (Kurmancî)';

  @override
  String get speechLanguageKurdishSorani => 'Kurdisk (Soranî)';

  @override
  String get speechLanguageKyrgyz => 'Kirgisisk';

  @override
  String get speechLanguageLao => 'Lao';

  @override
  String get speechLanguageMacedonian => 'Makedonsk';

  @override
  String get speechLanguageMalay => 'Malajisk';

  @override
  String get speechLanguageMalayalam => 'Malayalam';

  @override
  String get speechLanguageMarathi => 'Marathi';

  @override
  String get speechLanguageMongolian => 'Mongolsk';

  @override
  String get speechLanguageNorwegianBokmal => 'Bokmål';

  @override
  String get speechLanguageNorwegianNynorsk => 'Nynorsk';

  @override
  String get speechLanguageOdia => 'Oriya';

  @override
  String get speechLanguagePersian => 'Persisk';

  @override
  String get speechLanguagePunjabi => 'Punjabi';

  @override
  String get speechLanguageSerbianCyrillic => 'Serbisk (kyrillisk)';

  @override
  String get speechLanguageSerbianLatin => 'Serbisk (latinsk)';

  @override
  String get speechLanguageSinhala => 'Singalesisk';

  @override
  String get speechLanguageTajik => 'Tadsjikisk';

  @override
  String get speechLanguageTamil => 'Tamil';

  @override
  String get speechLanguageTatar => 'Tatarisk';

  @override
  String get speechLanguageTelugu => 'Telugu';

  @override
  String get speechLanguageTurkmen => 'Turkmensk';

  @override
  String get speechLanguageUrdu => 'Urdu';

  @override
  String get speechLanguageUzbekCyrillic => 'Usbekisk (kyrillisk)';

  @override
  String get speechLanguageUzbekLatin => 'Usbekisk (latinsk)';

  @override
  String get speechModalSelectLanguage => 'Vælg sprog';

  @override
  String get speechModalTitle => 'Talutegenkendelse';

  @override
  String get speechNoAudioRecorded =>
      'Der blev ikke optaget noget lyd. Prøv igen.';

  @override
  String get speechSettingsAutoPrepareChatAudio => 'Klargør chatlyd automatisk';

  @override
  String get speechSettingsChatAudioDescription =>
      'Klargør nye chatsvar på denne enhed, så afspilningen starter hurtigere. Lyden afspilles først, når du trykker på afspil.';

  @override
  String get speechSettingsChatAudioLabel => 'Chatlyd';

  @override
  String speechSettingsCloudVoiceChanged(String language, String voice) {
    return 'Stemme til $language: $voice';
  }

  @override
  String get speechSettingsCloudVoiceChosenTag => 'Dit valg';

  @override
  String speechSettingsCloudVoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stemmer',
      one: '1 stemme',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCloudVoiceDefaultTag => 'Standard';

  @override
  String speechSettingsCloudVoiceInUse(String voice) {
    return 'I brug: $voice';
  }

  @override
  String speechSettingsCloudVoiceListen(String voice) {
    return 'Lyt til $voice';
  }

  @override
  String get speechSettingsCloudVoicePickerHint =>
      'Tryk på en stemme for at høre og bruge den.';

  @override
  String get speechSettingsCloudVoicePreviousTag => 'Forrige';

  @override
  String get speechSettingsCloudVoiceSample =>
      'Hej! Sådan lyder jeg, når jeg læser dine resuméer højt.';

  @override
  String get speechSettingsCloudVoicesDescription =>
      'Hvert sprog læses op med stemmen, der vises her. Tryk for at høre eller skifte den.';

  @override
  String get speechSettingsCloudVoicesFewerLanguages => 'Færre sprog';

  @override
  String speechSettingsCloudVoiceSheetTitle(String language) {
    return 'Stemme: $language';
  }

  @override
  String get speechSettingsCloudVoicesLabel => 'Cloud-stemmer';

  @override
  String get speechSettingsCloudVoicesLoading => 'Indlæser stemmer';

  @override
  String get speechSettingsCloudVoicesNone =>
      'Oplæsning bruger stemmen på enheden. Vælg en oplæsningsmodel i en inferensprofil for at bruge en cloud-stemme.';

  @override
  String speechSettingsCloudVoicesOtherLanguages(int count) {
    return 'Andre sprog ($count)';
  }

  @override
  String get speechSettingsCloudVoicesRetry => 'Prøv igen';

  @override
  String get speechSettingsCloudVoicesUnavailable =>
      'Stemmerne kunne ikke indlæses. Tjek forbindelsen og udbyderens API-nøgle.';

  @override
  String speechSettingsCloudVoicesWithChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count har flere stemmer at vælge mellem',
      one: '1 har flere stemmer at vælge mellem',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCoachSoundDescription =>
      'I spørgsmålene til et nyt mål og i »Gennemgå mål« stiller din coach hvert spørgsmål højt. Det er kontakten »Lyd« øverst i en session.';

  @override
  String get speechSettingsCoachSoundLabel => 'Sessioner med din coach';

  @override
  String get speechSettingsCoachSoundTitle => 'Stil en sessions spørgsmål højt';

  @override
  String get speechSettingsModelDescription => 'On-device talemodel';

  @override
  String speechSettingsModelDownloadSize(String size) {
    return '$size · hentes én gang, første gang du får læst op';
  }

  @override
  String get speechSettingsModelLabel => 'Model';

  @override
  String get speechSettingsRecommendedBadge => 'Anbefalet';

  @override
  String get speechSettingsSpeedDescription => 'Hvor hurtigt resuméer læses';

  @override
  String get speechSettingsSpeedLabel => 'Læsehastighed';

  @override
  String get speechSettingsVoiceDescription => 'Til profiler uden cloud-stemme';

  @override
  String get speechSettingsVoiceLabel => 'Stemme på enheden';

  @override
  String get speechVoiceGenderFemale => 'Kvinde';

  @override
  String get speechVoiceGenderMale => 'Mand';

  @override
  String get speechVoicePreviewTooltip => 'Forhåndsvisning af stemme';

  @override
  String get spotifyImportAccountDataBody =>
      'Kontodata (Account data) dækker kun det seneste år. Bed Spotify om udvidet streaminghistorik (Extended streaming history).';

  @override
  String get spotifyImportAccountDataTitle => 'Det er den anden pakke';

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

    return 'Afspilninger pr. år, $from til $to. Flest i $year: $countString.';
  }

  @override
  String spotifyImportCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString afspilninger',
      one: '1 afspilning',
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
      other: '$countString afspilninger, du har slettet, forbliver slettet.',
      one: '1 afspilning, du har slettet, forbliver slettet.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportDone =>
      'Du finder dem på dagssiden. Logbogen viser dem, når du vælger Musik i filteret.';

  @override
  String get spotifyImportFrom => 'Begynd med';

  @override
  String spotifyImportKnown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString afspilninger er her allerede.',
      one: '1 afspilning er her allerede.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportPrivacy =>
      'Filerne læses på denne enhed. De indeholder også IP-adresser, enheder og lande, som ikke kommer med i dine poster. Sangene synkroniseres derefter til dine egne enheder, som alle dine poster. De sendes ikke til nogen AI.';

  @override
  String spotifyImportShort(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString afspilninger under 30 sekunder udelades.',
      one: '1 afspilning under 30 sekunder udelades.',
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
      other: 'Importér $countString afspilninger',
      one: 'Importér 1 afspilning',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportStep1Body =>
      'Log ind, og rul ned til download af dine data.';

  @override
  String get spotifyImportStep1Title => 'Åbn spotify.com/account/privacy';

  @override
  String get spotifyImportStep2Body =>
      'Den dækker alle dine år på Spotify. Kontodata (Account data) dækker kun det seneste.';

  @override
  String get spotifyImportStep2Title =>
      'Vælg udvidet streaminghistorik (Extended streaming history)';

  @override
  String get spotifyImportStepsTitle => '1. Hent din historik fra Spotify';

  @override
  String get spotifyImportSubtitle => 'Behold de sange, du har lyttet til';

  @override
  String get spotifyImportTitle => 'Importér Spotify-historik';

  @override
  String get spotifyImportUnknownBody =>
      'Vælg den ZIP-fil, som Spotify har lavet af din udvidede streaminghistorik (Extended streaming history).';

  @override
  String get spotifyImportUnknownTitle => 'Det er ikke en Spotify-historik';

  @override
  String spotifyImportUnnamed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString afspilninger med manglende oplysninger udelades.',
      one: '1 afspilning med manglende oplysninger udelades.',
    );
    return '$_temp0';
  }

  @override
  String get surveyBackButton => 'Tilbage';

  @override
  String get surveyCancelConfirmation => 'Aflys undersøgelsen?';

  @override
  String get surveyChooseOneOption => 'Vælg én mulighed';

  @override
  String get surveyChooseOneOrMoreOptions => 'Vælg en eller flere muligheder';

  @override
  String get surveyDiscardConfirmation => 'Kassere resultater og stoppe?';

  @override
  String get surveyInputNumberValidation => 'Indtast et nummer';

  @override
  String get surveyNextButton => 'Næste';

  @override
  String get surveyNoButton => 'Nej';

  @override
  String get surveyProgressOf => 'af';

  @override
  String get surveyTapToAnswer => 'Tryk for at svare';

  @override
  String get surveyValueAnd => 'og';

  @override
  String get surveyValueBetween => 'Må være imellem';

  @override
  String get surveyYesButton => 'Ja';

  @override
  String get syncAddDeviceAction => 'Tilføj enhed';

  @override
  String get syncAddDeviceConnected =>
      'Den nye enhed er kommet med – fuldfør emoji-bekræftelsen, før du sender.';

  @override
  String get syncAddDeviceCopyCode => 'Kopiér parringskode';

  @override
  String get syncAddDeviceGenerateFailed =>
      'Parringskoden kunne ikke oprettes. Prøv igen.';

  @override
  String get syncAddDeviceHideCode => 'Skjul parringskoden';

  @override
  String get syncAddDeviceIntro =>
      'Installér Lotti dér, åbn Indstillinger → Synkronisering → Enheder, og vælg Opsæt synkronisering.';

  @override
  String get syncAddDeviceRevealCode => 'Vis parringskoden som tekst';

  @override
  String get syncAddDeviceRosterError =>
      'Det kunne ikke tjekkes, om den nye enhed er kommet med.';

  @override
  String get syncAddDeviceSecurityNote =>
      'Denne kode er en nøgle til din konto — vis den kun til din egen nye enhed.';

  @override
  String get syncAddDeviceSendMessages => 'Send beskedhistorik';

  @override
  String get syncAddDeviceSendSettings => 'Send indstillinger';

  @override
  String get syncAddDeviceSendSettingsReady =>
      'Den nye enhed er bekræftet – klar til at sende.';

  @override
  String get syncAddDeviceStepScanTitle => 'Scan denne på den nye enhed';

  @override
  String get syncAddDeviceTimelineJoined =>
      'Tilsluttet — bekræft emojierne på begge skærme';

  @override
  String get syncAddDeviceTimelineVerified =>
      'Verificeret — klar til overdragelse';

  @override
  String get syncAddDeviceTimelineWaiting => 'Venter på den nye enhed…';

  @override
  String get syncAddDeviceUnavailable =>
      'Opsæt synkronisering på denne enhed, før du tilføjer en ny.';

  @override
  String get syncAddDeviceUnlockHint =>
      'Låses op efter emoji-matchet — før det kan den nye enhed alligevel ikke dekryptere dem.';

  @override
  String get syncCredentialsEditDetails => 'Rediger loginoplysninger';

  @override
  String get syncCredentialsErrorConfigurationFailed =>
      'Logget ind, men syncrummet kunne ikke oprettes. Prøv igen; hvis det bliver ved med at fejle, så tjek, at kontoen må oprette rum.';

  @override
  String get syncCredentialsErrorHomeserver =>
      'Indtast serveren som en webadresse, der begynder med https://.';

  @override
  String get syncCredentialsErrorLoginFailed =>
      'Serveren accepterede ikke de loginoplysninger. Tjek serveradressen, Matrix-ID\'et og adgangskoden, og prøv igen.';

  @override
  String get syncCredentialsErrorPassword => 'Indtast kontoens adgangskode.';

  @override
  String get syncCredentialsErrorUser =>
      'Indtast dit fulde Matrix-ID, f.eks. @navn:example.com.';

  @override
  String get syncCredentialsFailedTitle => 'Det login virkede ikke';

  @override
  String get syncCredentialsHidePassword => 'Skjul adgangskode';

  @override
  String get syncCredentialsHomeserverHint => 'https://matrix.example.com';

  @override
  String get syncCredentialsHomeserverLabel => 'Serveradresse';

  @override
  String get syncCredentialsIntro =>
      'Lotti logger ind og opretter et krypteret syncrum på den konto. Brug en konto, der kun er til sync, ikke en du chatter med.';

  @override
  String get syncCredentialsKeptOnDevice =>
      'Din adgangskode bliver i denne enheds sikre lager, og Lotti ændrer den aldrig. Kun den server, du indtaster, ser den — samt de parringskoder, du senere laver til dine egne enheder, som bærer den med, så de også kan logge ind.';

  @override
  String get syncCredentialsPasswordLabel => 'Adgangskode';

  @override
  String get syncCredentialsShowPassword => 'Vis adgangskode';

  @override
  String get syncCredentialsSubmit => 'Log ind og sæt sync op';

  @override
  String get syncCredentialsTitle => 'Log ind med din Matrix-konto';

  @override
  String get syncCredentialsUsePairingCode =>
      'Har du en parringskode? Brug den i stedet';

  @override
  String get syncCredentialsUserHint => '@navn:example.com';

  @override
  String get syncCredentialsUserLabel => 'Matrix-ID';

  @override
  String get syncDeleteConfigConfirm => 'Stop synkronisering';

  @override
  String get syncDeleteConfigQuestion => 'Stop synkronisering på denne enhed?';

  @override
  String get syncDeviceRemovalInProgress => 'Fjerner enheden…';

  @override
  String syncDevicesCount(num count, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enheder på $server',
      one: '1 enhed på $server',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesJustJoined(String deviceName) {
    return '$deviceName er lige tilsluttet og er verificeret';
  }

  @override
  String get syncDevicesJustJoinedHint =>
      'Giv den dine indstillinger og beskedhistorik nu.';

  @override
  String get syncDevicesKeylessHint =>
      'Parringen blev aldrig fuldført — den kan kun fjernes.';

  @override
  String syncDevicesLastSeen(String date) {
    return 'Sidst set $date';
  }

  @override
  String get syncDevicesLoadFailed => 'Enhedslisten kunne ikke indlæses.';

  @override
  String get syncDevicesOnlyThisDevice => 'Ingen andre enheder er logget ind.';

  @override
  String syncDevicesPaired(String date) {
    return 'Parret $date';
  }

  @override
  String syncDevicesPausedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ubekræftede enheder kan ikke læse nye poster — slet eller bekræft dem nedenfor.',
      one: '1 ubekræftet enhed kan ikke læse nye poster — slet eller bekræft den nedenfor.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerDeleteOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ubekræftede enheder kan ikke læse nye poster — slet dem nedenfor.',
      one: '1 ubekræftet enhed kan ikke læse nye poster — slet den nedenfor.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerVerifyOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ubekræftede enheder kan ikke læse nye poster — bekræft dem nedenfor.',
      one:
          '1 ubekræftet enhed kan ikke læse nye poster — bekræft den nedenfor.',
    );
    return '$_temp0';
  }

  @override
  String get syncDevicesStaleHint => 'Sandsynligvis ikke længere i brug';

  @override
  String get syncDevicesSyncResumed =>
      'Alle parrede enheder kan læse dine poster igen.';

  @override
  String get syncDevicesThisDeviceChip => 'Denne enhed';

  @override
  String get syncDevicesUnverifiedChip => 'Ubekræftet';

  @override
  String get syncDevicesVerifiedChip => 'Bekræftet';

  @override
  String get syncDisconnectExplanation =>
      'Dine noter bliver på denne enhed. Den logges ud af synkroniseringskontoen og skal bruge en ny parringskode for at synkronisere igen. Dine andre enheder påvirkes ikke.';

  @override
  String get syncDisconnectFailed =>
      'Synkroniseringen for denne enhed kunne ikke stoppes. Tjek din forbindelse, og prøv igen.';

  @override
  String get syncEntitiesConfirm => 'Start synk';

  @override
  String get syncEntitiesMessage => 'Vælg de enheder, du vil synkronisere.';

  @override
  String get syncEntitiesSuccessDescription => 'Alt er opdateret.';

  @override
  String get syncEntitiesSuccessTitle => 'Synkronisering fuldført';

  @override
  String get syncHealthSubtitle => 'Tjek, at dine enheder har de samme data';

  @override
  String get syncHealthTitle => 'Synkroniseringstilstand';

  @override
  String syncListCountSummary(String label, int itemCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount genstande',
      one: '1 genstand',
      zero: '0 genstande',
    );
    return '$label · $_temp0';
  }

  @override
  String get syncListPayloadKindLabel => 'Nyttelast';

  @override
  String get syncListUnknownPayload => 'Ukendt nyttelast';

  @override
  String get syncManageSubscription => 'Administrer abonnement';

  @override
  String get syncManageSubscriptionFailed =>
      'Kunne ikke åbne abonnementssiden. Prøv igen senere.';

  @override
  String get syncNotLoggedInToast => 'Sync er ikke logget ind';

  @override
  String get syncPairBack => 'Tilbage';

  @override
  String get syncPairCameraDenied =>
      'Lotti skal bruge adgang til kameraet for at scanne. Tillad det i systemindstillingerne, eller indtast koden manuelt.';

  @override
  String get syncPairCameraRetry => 'Prøv kameraet igen';

  @override
  String get syncPairCheckAgain => 'Tjek igen';

  @override
  String get syncPairCheckCode =>
      'Den nye enhed viser den samme kode, før den forbinder — sammenlign dem.';

  @override
  String get syncPairCheckCodeLabel => 'Kontrolkode';

  @override
  String get syncPairClipboardEmpty =>
      'Der er intet at indsætte. Kopiér først parringskoden på din anden enhed.';

  @override
  String get syncPairClipboardUnavailable =>
      'Udklipsholderen kunne ikke læses. Indsæt koden direkte i feltet.';

  @override
  String get syncPairConnectButton => 'Koderne matcher — forbind';

  @override
  String get syncPairDiscardCode => 'De matcher ikke';

  @override
  String get syncPairedFirstDeviceBody =>
      'Det er den første på din konto. Tilføj en anden, når du har lyst — alt, hvad du skriver her, venter på den.';

  @override
  String get syncPairedFirstDeviceTitle =>
      'Synkronisering er sat op på denne enhed';

  @override
  String get syncPairedSettingsStep =>
      'Kategorier, vaner, dashboards og AI-opsætning — sendes fra din anden enhed, når emojierne matcher.';

  @override
  String get syncPairedSettingsStepFallback =>
      'Hvis du lukkede den, skal du på den anden enhed åbne Indstillinger → Synkroniseringsindstillinger → Vedligeholdelse, køre indstillingssynkroniseringen og derefter vælge Beskedhistorik.';

  @override
  String get syncPairedSettingsStepTitle => 'Modtag dine indstillinger';

  @override
  String get syncPairedStepsLeft =>
      'To trin tilbage, før denne enhed kan læse din dagbog.';

  @override
  String get syncPairedVerifyFallback =>
      'Ingen emojis endnu? Tjek igen – eller åbn Enheder og start den derfra.';

  @override
  String get syncPairedVerifyStep =>
      'Begge enheder viser om lidt syv emojier. Indtil de matcher, ser denne enhed kun krypteret tekst.';

  @override
  String get syncPairedVerifyStepDone =>
      'Emojier stemmer – denne enhed kan læse dine noter';

  @override
  String get syncPairedVerifyStepTitle => 'Bekræft emojierne';

  @override
  String get syncPairedVerifyWaiting => 'Venter på, at emojierne dukker op…';

  @override
  String get syncPairEnterManually => 'Indsæt koden i stedet';

  @override
  String get syncPairEnterNewCode => 'Indtast en ny kode';

  @override
  String get syncPairErrorMalformed =>
      'Det ligner ikke en parringskode. Tjek, at du kopierede det hele – tryk på Kopiér parringskode igen på den anden enhed.';

  @override
  String get syncPairErrorVersion =>
      'Denne kode kommer fra en anden version af Lotti. Opdater begge enheder, og prøv igen.';

  @override
  String get syncPairFirstDeviceHint =>
      'Der er endnu ingen anden enhed at kopiere fra — din første kode kommer fra synkroniseringsserverens provisioneringsværktøj.';

  @override
  String get syncPairFirstDeviceHintWithAccount =>
      'Der er endnu ingen anden enhed at kopiere fra. Din første kode kommer fra syncserverens provisioneringsværktøj — eller spring koden over og log ind med en Matrix-konto.';

  @override
  String get syncPairFirstDeviceTitle => 'Sætter du din første enhed op?';

  @override
  String get syncPairGoToDevices => 'Gå til Enheder';

  @override
  String get syncPairMismatchWarning =>
      'Forskellige koder betyder, at denne ikke er fra din enhed. Opret ikke forbindelse — hent en frisk kode fra din egen enhed.';

  @override
  String get syncPairOnlyOwnCode =>
      'Koden er en nøgle til din konto. Brug kun en fra din egen enhed — en andens kode sender alt, hvad du skriver, til dem.';

  @override
  String get syncPairOpenManual => 'Åbn guiden til den første enhed';

  @override
  String get syncPairPasteTitle => 'Indsæt parringskoden';

  @override
  String get syncPairRetryThisCode => 'Prøv denne kode igen';

  @override
  String get syncPairReviewIntro =>
      'Din anden enhed viser en kontrolkode under sin QR. Den skal være præcis denne:';

  @override
  String get syncPairReviewTitle => 'Sammenlign, før du forbinder';

  @override
  String get syncPairSameCodeQuestion => 'Samme kode på begge skærme?';

  @override
  String get syncPairScanHint =>
      'Peg på QR-koden under Tilføj enhed på din anden enhed.';

  @override
  String get syncPairScanLink => 'Har du et kamera? Scan QR-koden i stedet';

  @override
  String get syncPairScannerRejected =>
      'Det er den kode, du afviste. Scan koden, din egen enhed viser, eller indsæt den nedenfor.';

  @override
  String get syncPairScanTitle => 'Scan parringskoden';

  @override
  String get syncPairShowEmoji => 'Vis emojierne';

  @override
  String get syncPairSignInWithAccount => 'Log ind med en Matrix-konto';

  @override
  String get syncPairWhereToFind =>
      'Den findes på din anden enhed under Tilføj enhed — kopiér den dér, og indsæt den her.';

  @override
  String get syncPayloadAgentBundle => 'Agentbundt';

  @override
  String get syncPayloadAgentEntity => 'Agentenhed';

  @override
  String get syncPayloadAgentLink => 'Agentlink';

  @override
  String get syncPayloadAgentWakeCoordination => 'Koordinering af agentkørsler';

  @override
  String get syncPayloadAiConfig => 'AI-konfiguration';

  @override
  String get syncPayloadAiConfigDelete => 'AI-konfigurationssletning';

  @override
  String get syncPayloadBackfillRequest => 'Anmodning om tilbagefyldning';

  @override
  String get syncPayloadBackfillResponse => 'Tilbagefyldningsrespons';

  @override
  String get syncPayloadCompanionCustomization => 'Følgesvendens udseende';

  @override
  String get syncPayloadConfigFlag => 'Konfigurationsflag';

  @override
  String get syncPayloadConsumptionEvent => 'AI-forbrug';

  @override
  String get syncPayloadDailyOsUserName => 'Daily OS-navn';

  @override
  String get syncPayloadDeepBackfillInventory =>
      'Oversigt til dyb tilbagefyldning';

  @override
  String get syncPayloadDeepBackfillRequest =>
      'Anmodning om dyb tilbagefyldning';

  @override
  String get syncPayloadEmbeddingVectors => 'Indlejringsvektorer';

  @override
  String get syncPayloadEntityDefinition => 'Entitetsdefinition';

  @override
  String get syncPayloadEntryLink => 'Indgangslink';

  @override
  String get syncPayloadGitHubAccount => 'GitHub-konto';

  @override
  String get syncPayloadJournalEntity => 'Dagbogsindlæg';

  @override
  String get syncPayloadMediaRequest => 'Medieanmodning';

  @override
  String get syncPayloadNotification => 'Underretning';

  @override
  String get syncPayloadNotificationStateUpdate =>
      'Opdatering af notifikationsstatus';

  @override
  String get syncPayloadOutboxBundle => 'Udboks-bundt';

  @override
  String get syncPayloadSavedTaskFilter => 'Gemt opgavefilter';

  @override
  String get syncPayloadSavedTaskFilterDelete =>
      'Slet filter for gemte opgaver';

  @override
  String get syncPayloadSyncNodeProfile => 'Synkroniseringsnodeprofil';

  @override
  String get syncPayloadThemingSelection => 'Valg af tema';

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
    return 'Indbakke: $count';
  }

  @override
  String syncQueueOutgoingSemanticLabel(int count) {
    return 'Udboks: $count';
  }

  @override
  String syncReauthExplanation(String deviceName) {
    return 'Synkroniseringsserveren accepterede ikke den gemte adgangskode. Indtast den aktuelle adgangskode til din synkroniseringskonto for at fjerne $deviceName.';
  }

  @override
  String get syncReauthInvalidPassword =>
      'Den adgangskode virkede ikke. Tjek den, og prøv igen.';

  @override
  String get syncReauthPasswordLabel => 'Adgangskode til synkroniseringskonto';

  @override
  String get syncReauthTitle => 'Bekræft, at det er dig';

  @override
  String get syncSetupCta => 'Konfigurer synkronisering';

  @override
  String get syncSetupEmptyFootnote =>
      'Kører på din egen synkroniseringsserver · intet forlader dine enheder ukrypteret';

  @override
  String get syncSetupEmptyFootnoteHosted =>
      'Din egen synkroniseringsserver eller Lotti Sync · intet forlader dine enheder ukrypteret';

  @override
  String get syncSetupEmptyHint =>
      'Din dagbog på alle dine enheder. End-to-end-krypteret, kun mellem dine enheder — ingen cloudkonto.';

  @override
  String get syncSetupEmptyTitle => 'Synkronisér dine enheder';

  @override
  String get syncSetupUseAccountLink => 'Log i stedet ind med en Matrix-konto';

  @override
  String get syncStepAiSettings => 'AI-indstillinger';

  @override
  String get syncStepCategories => 'Kategorier';

  @override
  String get syncStepDashboards => 'Dashboards';

  @override
  String get syncStepHabits => 'Vaner';

  @override
  String get syncStepLabels => 'Etiketter';

  @override
  String get syncStepMeasurables => 'Målbare ting';

  @override
  String get syncStepPreferences => 'Tema, hilsen og flag';

  @override
  String get syncStepSavedTaskFilters => 'Gemte opgavefiltre';

  @override
  String get syncStepSpeechDictionary => 'Taleordbog';

  @override
  String get syncSubscribeAnnual => 'Abonnér årligt';

  @override
  String get syncSubscribeAwaiting =>
      'Gennemfør betalingen i din browser. Skærmen fortsætter af sig selv, når den er modtaget.';

  @override
  String get syncSubscribeClaiming =>
      'Betaling modtaget. Opretter din synkroniseringskonto…';

  @override
  String get syncSubscribeEntry => 'Få Lotti Sync';

  @override
  String get syncSubscribeErrorAlreadySetUp =>
      'Kontoen for dette abonnement er allerede oprettet. Tilføj denne enhed fra en af dine enheder, der allerede synkroniserer.';

  @override
  String get syncSubscribeErrorBrowser =>
      'Der kunne ikke åbnes en browser til betalingen.';

  @override
  String get syncSubscribeErrorInvalidBundle =>
      'Appen afviste den konto, dit abonnement leverede. Opdater Lotti, og prøv igen.';

  @override
  String get syncSubscribeErrorOffline =>
      'Kunne ikke nå Lotti Sync. Tjek din forbindelse, og prøv igen.';

  @override
  String get syncSubscribeErrorService =>
      'Lotti Sync kunne ikke gennemføre det lige nu. Prøv igen om et par minutter.';

  @override
  String get syncSubscribeExpired =>
      'Betalingen udløb, før den blev gennemført. Vælg et abonnement for at starte igen.';

  @override
  String get syncSubscribeFootnote =>
      'Betales med kort eller PayPal via Paddle, vores betalingsudbyder. Opsig når som helst.';

  @override
  String get syncSubscribeIntro =>
      'Lotti står for synkroniseringen mellem dine enheder. Alt forbliver end-to-end-krypteret, så kun dine egne enheder — ikke engang Lotti — kan læse dine indlæg.';

  @override
  String get syncSubscribeMonthly => 'Abonnér månedligt';

  @override
  String get syncSubscribeOpening => 'Åbner den sikre betaling…';

  @override
  String get syncSubscribeReopen => 'Åbn betalingen igen';

  @override
  String get syncSubscribeTitle => 'Lotti Sync';

  @override
  String get syncVerifiedCelebrationBody =>
      'Fra nu af synkroniseres alt, hvad du skriver — end-to-end-krypteret, maskine til maskine.';

  @override
  String get syncVerifiedCelebrationTitle => 'Dine enheder stoler på hinanden';

  @override
  String get syncVerifyModalTitle => 'Bekræft din enhed';

  @override
  String get syncVerifyPromptLine1 => 'Begge skærme viser syv emojier.';

  @override
  String get syncVerifyPromptQuestion => 'Samme emojier, samme rækkefølge?';

  @override
  String get syncVerifyStaleConfirm => 'Bekræft alligevel';

  @override
  String syncVerifyStaleMessage(String deviceName) {
    return '$deviceName har ikke meldt sig i et stykke tid. Bekræftelse virker kun, mens den er vågen, online og viser Lotti — ellers venter emoji-tjekket på et svar, der aldrig kommer.';
  }

  @override
  String get syncVerifyStaleTitle => 'Denne enhed er måske offline';

  @override
  String get syncVerifyTheyDiffer => 'De er forskellige — annullér';

  @override
  String get syncVerifyTheyMatch => 'De matcher';

  @override
  String get syncWizardStepCheck => 'Tjek';

  @override
  String get syncWizardStepConnect => 'Forbind';

  @override
  String get syncWizardStepGetCode => 'Hent kode';

  @override
  String syncWizardStepStatus(int step, String label) {
    return 'Trin $step af 3: $label';
  }

  @override
  String systemHealthAnalyzedWindow(String start, String end) {
    return 'Analyseret $start → $end';
  }

  @override
  String get systemHealthChooseModelTitle => 'Vælg model';

  @override
  String get systemHealthCopiedToast =>
      'Rapporten er kopieret. Kendte mønstre af personlige data er fjernet.';

  @override
  String get systemHealthCopyButton => 'Kopiér rapport';

  @override
  String get systemHealthCustomFromLabel => 'Fra';

  @override
  String get systemHealthCustomToLabel => 'Til';

  @override
  String get systemHealthDescription =>
      'Gennemgår logfilerne på denne enhed for fejl, advarsler og langsomme forespørgsler, fjerner kendte mønstre af personlige data og skriver en kort rapport, som du kan indsætte i en kodeassistent.';

  @override
  String get systemHealthDomainsDescription =>
      'De domæner, der er slået til her, er dem, der analyseres – samme indstilling som afgør, hvad der logges. Langsomme forespørgsler tages med, når logning af dem er slået til.';

  @override
  String get systemHealthDomainsTitle => 'Logdomæner';

  @override
  String get systemHealthFailedTitle => 'Analysen mislykkedes';

  @override
  String systemHealthGeneratedAt(String time) {
    return 'Oprettet $time';
  }

  @override
  String get systemHealthHideDigest => 'Skjul sammendrag';

  @override
  String get systemHealthModelDescription =>
      'Skriver fundene ud fra det anonymiserede sammendrag. Foreslår tænkemodellen fra din standardprofil.';

  @override
  String get systemHealthModelNone => 'Kun sammendrag, ingen model';

  @override
  String get systemHealthModelNoneDescription =>
      'Vælg en standardprofil til inferens, eller tilføj en agentisk tekstmodel for at få fund.';

  @override
  String get systemHealthModelTitle => 'Model';

  @override
  String get systemHealthPresetCustom => 'Brugerdefineret';

  @override
  String get systemHealthPresetLast14Days => '14 dage';

  @override
  String get systemHealthPresetLast24Hours => '24 t';

  @override
  String get systemHealthPresetLast7Days => '7 dage';

  @override
  String get systemHealthPreviousReportsDescription =>
      'Hver rapport gemmes på denne enhed. Tryk på en for at vise den igen.';

  @override
  String get systemHealthPreviousReportsTitle => 'Tidligere rapporter';

  @override
  String get systemHealthRangeTitle => 'Tidsrum';

  @override
  String get systemHealthReportTitle => 'Rapport';

  @override
  String get systemHealthRunButton => 'Kør analyse';

  @override
  String systemHealthSavedTo(String path) {
    return 'Gemt i $path';
  }

  @override
  String get systemHealthShowDigest => 'Vis sammendrag';

  @override
  String get taskActionBarAudioRecordingActive => 'Lydoptagelse i gang';

  @override
  String get taskActionBarMoreActions => 'Flere aktioner';

  @override
  String get taskActionBarOpenRunningTimer => 'Åbn kørende timer';

  @override
  String get taskActionBarStopTracking => 'Stop tidsregistrering';

  @override
  String get taskActionBarTrackTime => 'Registrér tid';

  @override
  String get taskAgentAssignHint =>
      'Udarbejder trin og opsummeringer med indbygget AI.';

  @override
  String get taskAgentAttributionUnavailable => 'Kilde ikke tilgængelig';

  @override
  String get taskAgentAutomaticUpdatesLabel => 'Automatiske opdateringer';

  @override
  String get taskAgentAutomaticUpdatesNeedsSetup =>
      'Vælg en AI-opsætning, før du aktiverer automatiske opdateringer.';

  @override
  String get taskAgentCancelTimerTooltip =>
      'Annuller afventende automatisk opdatering';

  @override
  String get taskAgentChangeSetupTooltip => 'Skift AI-opsætning';

  @override
  String get taskAgentChooseModel => 'Vælg en tænkemodel';

  @override
  String get taskAgentChooseProfile => 'Vælg en inferensprofil';

  @override
  String taskAgentCountdownTooltip(String countdown) {
    return 'Næste auto-run i $countdown';
  }

  @override
  String get taskAgentCreateChipLabel => 'Tildel agent';

  @override
  String taskAgentCreateError(String error) {
    return 'Fejlede i at oprette agent: $error';
  }

  @override
  String get taskAgentCurrentSetupHeader => 'Nuværende opsætning';

  @override
  String get taskAgentCurrentSetupLabel => 'Nuværende opsætning';

  @override
  String get taskAgentDirectModelOverride => 'Direkte modeloverstyring';

  @override
  String get taskAgentDisableConfirmAction => 'Sluk';

  @override
  String get taskAgentDisableConfirmBody =>
      'Den aktuelle rapport forbliver synlig, men denne agent kan ikke køre, før du vælger en opsætning.';

  @override
  String get taskAgentDisableConfirmTitle =>
      'Skal jeg slå AI fra for denne agent?';

  @override
  String get taskAgentInferenceProfileLabel => 'Inferensprofil';

  @override
  String get taskAgentModelPickerTitle => 'Vælg tænkemodel';

  @override
  String taskAgentNextUpdateIn(String countdown) {
    return 'Næste opdatering i $countdown';
  }

  @override
  String taskAgentNextUpdateInShort(String countdown) {
    return 'om $countdown';
  }

  @override
  String get taskAgentNoAiSetup => 'Ingen AI-opsætning';

  @override
  String get taskAgentNoAiSetupDescription =>
      'Pauser agentens slutning, indtil du vælger en profil eller model.';

  @override
  String get taskAgentNoModelsAvailable =>
      'Ingen kompatible tænkemodeller tilgængelige';

  @override
  String get taskAgentNoProfilesAvailable =>
      'Ingen profiler tilgængelige på denne enhed';

  @override
  String get taskAgentNoProfileSelected => 'Ingen AI-opsætning';

  @override
  String get taskAgentNoProfileSelectedDescription =>
      'Vælg en gemt opsætning eller tænkemodel, før denne agent kan køre.';

  @override
  String taskAgentProfileChangedToast(String profile) {
    return 'Bruger $profile til hver fremtidig agentopdatering, indtil du ændrer det.';
  }

  @override
  String get taskAgentProfileDefaultBadge => 'Profilstandard';

  @override
  String get taskAgentReportOutdatedTitle => 'Dette resumé er forældet';

  @override
  String get taskAgentReportUpToDate => 'Resuméet er opdateret';

  @override
  String get taskAgentRouteVia => 'Gade';

  @override
  String get taskAgentRunNowTooltip => 'Løb nu';

  @override
  String get taskAgentSavingSetup => 'Opsætning af spareagent';

  @override
  String taskAgentSetupAndReportSemantics(String identity) {
    return 'Denne rapport og nuværende opsætning bruger $identity. Aktiver for at ændre opsætningen.';
  }

  @override
  String get taskAgentSetupBroken => 'Valgt AI-opsætning er ikke tilgængelig';

  @override
  String taskAgentSetupChangedToast(String model) {
    return 'Bruger $model til hver fremtidig agentopdatering, indtil du ændrer det.';
  }

  @override
  String get taskAgentSetupChoiceHelp =>
      'Vælg en profil for dens standardindstillinger, eller tilsidesæt kun tænkemodellen.';

  @override
  String get taskAgentSetupOriginCategory =>
      'Kopieret fra kategoristandarden, da denne agent blev oprettet';

  @override
  String get taskAgentSetupOriginDisabled => 'Handicappet';

  @override
  String get taskAgentSetupOriginLegacy => 'Legacy-opsætning';

  @override
  String get taskAgentSetupOriginTemplate => 'Kopieret fra skabelonen';

  @override
  String get taskAgentSetupOriginUser => 'Du valgte denne til denne agent';

  @override
  String get taskAgentSetupPersistenceDescription =>
      'Ændringer gælder for alle fremtidige opdateringer, indtil du ændrer dem.';

  @override
  String taskAgentSetupSemantics(String identity) {
    return 'Nuværende opsætning: $identity. Aktiver for at ændre opsætningen.';
  }

  @override
  String get taskAgentSetupTitle => 'Agentopsætning';

  @override
  String get taskAgentSkipScheduledUpdate => 'Spring over én gang';

  @override
  String get taskAgentStatusOutOfDate => 'Forældet';

  @override
  String get taskAgentStatusUpToDate => 'Opdateret';

  @override
  String get taskAgentThinkingModelLabel => 'Tænkningsmodel';

  @override
  String get taskAgentThisReportHeader => 'Denne rapport';

  @override
  String get taskAgentTurnOffSetup => 'Sluk AI for denne agent';

  @override
  String get taskAgentUpdateNow => 'Opdater nu';

  @override
  String get taskAgentUpdatesOnChange => 'Opdateres ved ændringer';

  @override
  String get taskAgentUseCategoryDefault => 'Kopier kategori standard';

  @override
  String get taskAgentUseCategoryDefaultDescription =>
      'Kopierer kategoriens nuværende opsætning. Senere kategoriændringer vil ikke påvirke denne agent.';

  @override
  String get taskAgentUseProfileDefault => 'Brug profilstandard';

  @override
  String taskBlockedByChipLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Blokeret af $count opgaver',
      one: 'Blokeret af 1 opgave',
    );
    return '$_temp0';
  }

  @override
  String taskBlockedByChipTooltip(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tryk for at se $count blokeringer',
      one: 'Blokeret af $title',
    );
    return '$_temp0';
  }

  @override
  String get taskBlockedByUnresolvedLabel =>
      'Blokering ikke synkroniseret endnu';

  @override
  String get taskBlockedInCycleChipLabel => 'Blokeret i en cyklus';

  @override
  String get taskBlockedInCycleTooltip =>
      'Denne opgave indgår i en blokeringscyklus: gennem sine blokerende opgaver venter den på sig selv. Afslut en opgave i cyklussen, eller fjern et af dens links, for at bryde den.';

  @override
  String taskBlockedReason(String title) {
    return 'Blokeret af: $title';
  }

  @override
  String get taskBlockerPickerTitle => 'Hvad blokerer dette?';

  @override
  String get taskCategoryAllLabel => 'Alle';

  @override
  String get taskCategoryLabel => 'Kategori:';

  @override
  String get taskCategoryUnassignedLabel => 'Ikke tildelt';

  @override
  String get taskDetailLoadFailed => 'Opgaven kunne ikke indlæses';

  @override
  String get taskDetailNotFound => 'Denne opgave findes ikke længere';

  @override
  String get taskDetailRetry => 'Prøv igen';

  @override
  String get taskDocumentsAddAction => 'Skriv et dokument';

  @override
  String get taskDocumentsAddActionHint =>
      'Sig i chatten, hvad du har brug for, eller skriv det selv.';

  @override
  String get taskDocumentsClose => 'Luk dokument';

  @override
  String get taskDocumentsCopied => 'Markdown kopieret';

  @override
  String get taskDocumentsCopy => 'Kopiér som Markdown';

  @override
  String get taskDocumentsCopyText => 'Kopiér tekst';

  @override
  String get taskDocumentsCurrent => 'Aktuel';

  @override
  String get taskDocumentsDeleteMessage =>
      'Dokumentet og alle dets versioner fjernes fra denne opgave på alle enheder.';

  @override
  String get taskDocumentsDeleteTitle => 'Slet dette dokument?';

  @override
  String get taskDocumentsEdit => 'Rediger dokument';

  @override
  String get taskDocumentsEditAction => 'Rediger';

  @override
  String get taskDocumentsEmpty =>
      'Noter, specifikationer, breve: skriv dem selv, eller få dem skrevet.';

  @override
  String get taskDocumentsGone => 'Dette dokument er slettet.';

  @override
  String get taskDocumentsHistory => 'Versioner';

  @override
  String get taskDocumentsModelUnknown => 'en model, der ikke blev registreret';

  @override
  String get taskDocumentsMore => 'Mere';

  @override
  String get taskDocumentsNew => 'Nyt dokument';

  @override
  String get taskDocumentsNoText => 'Ingen tekst endnu';

  @override
  String get taskDocumentsRestored => 'Version gendannet';

  @override
  String get taskDocumentsRestoredByYou => 'Gendannet af dig';

  @override
  String get taskDocumentsRestoreStale =>
      'Der er kommet en nyere version i mellemtiden. Se den, og gendan så igen.';

  @override
  String get taskDocumentsStale =>
      'Dokumentet blev ændret, mens du redigerede det. Gem igen for at beholde din tekst; den anden version bliver under Versioner.';

  @override
  String get taskDocumentsTextHint => 'Begynd at skrive';

  @override
  String get taskDocumentsTextLabel => 'Tekst';

  @override
  String get taskDocumentsTextUnavailable =>
      'Teksten er endnu ikke tilgængelig på denne enhed';

  @override
  String get taskDocumentsTitle => 'Dokumenter';

  @override
  String get taskDocumentsTitleLabel => 'Titel';

  @override
  String get taskDocumentsUntitled => 'Uden titel';

  @override
  String taskDocumentsVersion(int number) {
    return 'v$number';
  }

  @override
  String get taskDocumentsWrittenByAgent => 'Skrevet af agenten';

  @override
  String taskDocumentsWrittenByModel(String model) {
    return 'Skrevet af $model';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModel(
    String model,
    String changer,
  ) {
    return 'Skrevet af $model, ændret af $changer';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModelAndYou(
    String model,
    String changer,
  ) {
    return 'Skrevet af $model, ændret af $changer og dig';
  }

  @override
  String taskDocumentsWrittenByModelEditedByYou(String model) {
    return 'Skrevet af $model, redigeret af dig';
  }

  @override
  String get taskDocumentsWrittenByYou => 'Skrevet af dig';

  @override
  String taskDocumentsWrittenByYouChangedByModel(String model) {
    return 'Skrevet af dig, ændret af $model';
  }

  @override
  String get taskDueDateLabel => 'Forfaldsdato';

  @override
  String taskDueDateWithDate(String date) {
    return 'To: $date';
  }

  @override
  String taskDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dage',
      one: '1 dag',
    );
    return 'Afleveringsfrist om $_temp0';
  }

  @override
  String get taskDueToday => 'Forfalder i dag';

  @override
  String get taskDueTomorrow => 'Afleveres i morgen';

  @override
  String get taskDueYesterday => 'Afleveres i går';

  @override
  String get taskEditTitleLabel => 'Rediger opgavetitel';

  @override
  String get taskEstimateLabel => 'Estimat:';

  @override
  String get taskEstimateModalTitle => 'Estimat';

  @override
  String taskEstimateProgressLabel(String tracked, String estimate) {
    return '$tracked af $estimate';
  }

  @override
  String get taskEstimateQuickPickHint => 'Tryk for at gemme og lukke';

  @override
  String taskEstimateQuickPickSemanticsLabel(String duration) {
    return 'Sæt estimat til $duration';
  }

  @override
  String taskEstimateTooltip(String tracked, String estimate) {
    return 'Tid registreret: $tracked af $estimate estimeret';
  }

  @override
  String get taskFirstRunAddChecklist => 'Tilføj en tjekliste';

  @override
  String get taskFirstRunAddChecklistHint =>
      'Tilføjer en liste med trin, du kan afkrydse.';

  @override
  String get taskFirstRunAssignAgent => 'Tildel en agent';

  @override
  String get taskFirstRunRecordAudio => 'Optag en talenote';

  @override
  String get taskFirstRunRecordAudioHint =>
      'Åbner optageren uden at starte optagelsen.';

  @override
  String get taskFirstRunWriteNote => 'Skriv en note';

  @override
  String get taskFirstRunWriteNoteHint =>
      'Tilføjer en tilknyttet note til detaljer og tanker.';

  @override
  String get taskGoalsPickerTitle => 'Mål, som denne opgave er til';

  @override
  String get taskGoalsSaveFailed =>
      'Målene for denne opgave kunne ikke opdateres.';

  @override
  String get taskHistoryTitle => 'Historik';

  @override
  String taskLabelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etiketter',
      one: '1 etiket',
    );
    return '$_temp0';
  }

  @override
  String taskLabelsMoreCount(int count) {
    return '+$count';
  }

  @override
  String get taskLabelsShowFewer => 'Vis færre';

  @override
  String get taskLanguageArabic => 'Arabisk';

  @override
  String get taskLanguageBengali => 'Bengali';

  @override
  String get taskLanguageBulgarian => 'Bulgarsk';

  @override
  String get taskLanguageCatalan => 'Catalansk';

  @override
  String get taskLanguageChinese => 'Kinesisk';

  @override
  String get taskLanguageCroatian => 'Kroatisk';

  @override
  String get taskLanguageCzech => 'Tjekkisk';

  @override
  String get taskLanguageDanish => 'Dansk';

  @override
  String get taskLanguageDutch => 'Hollandsk';

  @override
  String get taskLanguageEnglish => 'Engelsk';

  @override
  String get taskLanguageEstonian => 'Estisk';

  @override
  String get taskLanguageFinnish => 'Finsk';

  @override
  String get taskLanguageFrench => 'Fransk';

  @override
  String get taskLanguageGerman => 'Tysk';

  @override
  String get taskLanguageGreek => 'Græsk';

  @override
  String get taskLanguageHebrew => 'Hebraisk';

  @override
  String get taskLanguageHindi => 'Hindi';

  @override
  String get taskLanguageHungarian => 'Ungarsk';

  @override
  String get taskLanguageIgbo => 'Igbo';

  @override
  String get taskLanguageIndonesian => 'Indonesisk';

  @override
  String get taskLanguageItalian => 'Italiensk';

  @override
  String get taskLanguageJapanese => 'Japansk';

  @override
  String get taskLanguageKorean => 'Koreansk';

  @override
  String get taskLanguageLabel => 'Sprog';

  @override
  String get taskLanguageLatvian => 'Lettisk';

  @override
  String get taskLanguageLithuanian => 'Litauisk';

  @override
  String get taskLanguageNigerianPidgin => 'Nigeriansk Pidgin';

  @override
  String get taskLanguageNorwegian => 'Norsk';

  @override
  String get taskLanguagePolish => 'Polsk';

  @override
  String get taskLanguagePortuguese => 'Portugisisk';

  @override
  String get taskLanguageRomanian => 'Rumænsk';

  @override
  String get taskLanguageRussian => 'Russisk';

  @override
  String get taskLanguageSelectedLabel => 'Valgt nu';

  @override
  String get taskLanguageSerbian => 'Serbisk';

  @override
  String get taskLanguageSetAction => 'Sætsprog';

  @override
  String get taskLanguageSlovak => 'Slovakisk';

  @override
  String get taskLanguageSlovenian => 'Slovensk';

  @override
  String get taskLanguageSpanish => 'Spansk';

  @override
  String get taskLanguageSwahili => 'Swahili';

  @override
  String get taskLanguageSwedish => 'Svensk';

  @override
  String get taskLanguageThai => 'Thai';

  @override
  String get taskLanguageTurkish => 'Tyrkisk';

  @override
  String get taskLanguageTwi => 'Twi';

  @override
  String get taskLanguageUkrainian => 'Ukrainsk';

  @override
  String get taskLanguageVietnamese => 'Vietnamesisk';

  @override
  String get taskLanguageYoruba => 'Yoruba';

  @override
  String get taskMetaAiSpendLabel => 'AI-forbrug';

  @override
  String get taskMetaDetailsButton => 'Detaljer';

  @override
  String get taskMetaDueDateLabel => 'Forfaldsdato';

  @override
  String get taskMetaEstimateLabel => 'Estimat';

  @override
  String get taskMetaGoalsLabel => 'Mål';

  @override
  String get taskMetaLabelsLabel => 'Labels';

  @override
  String get taskMetaPeopleLabel => 'Personer';

  @override
  String get taskMetaPriorityLabel => 'Prioritet';

  @override
  String get taskMetaSheetTitle => 'Opgavedetaljer';

  @override
  String get taskMetaValueNotSet => 'Ikke sat';

  @override
  String get taskNoDueDateLabel => 'Ingen forfaldsdato';

  @override
  String get taskNoEstimateLabel => 'Intet estimat';

  @override
  String taskOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dage',
      one: '1 dag',
    );
    return 'Forfalden med $_temp0';
  }

  @override
  String taskPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personer',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get taskPeoplePickerTitle => 'Personer på denne opgave';

  @override
  String get taskPeopleSaveFailed =>
      'Kunne ikke opdatere personerne på denne opgave.';

  @override
  String get taskPreviewNoSummary => 'Ingen opsummering endnu.';

  @override
  String get taskPreviewOpenTask => 'Åbn opgave';

  @override
  String get taskPriorityHigh => 'Høj';

  @override
  String get taskPriorityLow => 'Lavt';

  @override
  String get taskPriorityMedium => 'Medium';

  @override
  String taskPriorityTooltip(String priority) {
    return 'Prioritet: $priority';
  }

  @override
  String get taskPriorityUrgent => 'Hastende';

  @override
  String get tasksAddLabelButton => 'Tilføj label';

  @override
  String get tasksAgentFilterAll => 'Alle';

  @override
  String get tasksAgentFilterHasAgent => 'Har agent';

  @override
  String get tasksAgentFilterNoAgent => 'Ingen agent';

  @override
  String get tasksAgentFilterTitle => 'Agent';

  @override
  String tasksCompactFilterCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filtre',
      one: '$count filter',
    );
    return '$_temp0';
  }

  @override
  String get tasksDueViewDueToday => 'Forfalder i dag';

  @override
  String get tasksDueViewOverdue => 'Forfaldne';

  @override
  String get tasksDueViewsSemantics => 'Visninger efter forfaldsdato';

  @override
  String get tasksEmptyClearFilters => 'Ryd filtre';

  @override
  String get tasksEmptyClearSearch => 'Ryd søgning';

  @override
  String get tasksEmptyFilterMiss => 'Ingen opgaver matcher disse filtre';

  @override
  String get tasksEmptyNoOpenTasks => 'Ingen åbne opgaver';

  @override
  String tasksEmptySearchMiss(String query) {
    return 'Intet matcher »$query«';
  }

  @override
  String get taskSetCategoryLabel => 'Vælg kategori';

  @override
  String get taskSetDueDateLabel => 'Angiv forfaldsdato';

  @override
  String get taskSetEstimateLabel => 'Tilføj estimat';

  @override
  String get tasksFilterApplyTitle => 'Anvend filter';

  @override
  String get tasksFilterClearAll => 'Ryd alt';

  @override
  String get tasksFilterIgnoredBySearch =>
      'Søgningen ser bort fra dette filter';

  @override
  String get tasksFilterTitle => 'Filtrér opgaver';

  @override
  String get taskShowcaseAudio => 'Lyd';

  @override
  String taskShowcaseCompletedCount(int completed, int total) {
    return '$completed / $total færdig';
  }

  @override
  String taskShowcaseDueDate(String date) {
    return 'To: $date';
  }

  @override
  String get taskShowcaseJumpToSection => 'Spring til sektion';

  @override
  String get taskShowcaseLinked => 'Links';

  @override
  String get taskShowcaseNoResults => 'Ingen opgaver matcher din søgning.';

  @override
  String get taskShowcaseReadMore => 'Læs mere';

  @override
  String taskShowcaseRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count optagelser',
      one: '1 optagelse',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver',
      one: '1 opgave',
    );
    return '$_temp0';
  }

  @override
  String get taskShowcaseTaskDescription => 'Opgavebeskrivelse';

  @override
  String get taskShowcaseTimeTracker => 'Tidssporer';

  @override
  String get taskShowcaseTodo => 'Alle';

  @override
  String get taskShowcaseTodos => 'Alle';

  @override
  String get tasksLabelFilterAll => 'Alle';

  @override
  String get tasksLabelFilterTitle => 'Label';

  @override
  String get tasksLabelFilterUnlabeled => 'Umærket';

  @override
  String get tasksLabelsDialogClose => 'Luk';

  @override
  String get tasksLabelsSheetApply => 'Anvend';

  @override
  String get tasksLabelsSheetSearchHint => 'Søgeetiketter...';

  @override
  String get tasksLabelsUpdateFailed => 'Undlod at opdatere etiketter';

  @override
  String get tasksListCompactModeTooltip => 'Kompakt liste';

  @override
  String get tasksListExpandedModeTooltip => 'Detaljeret liste';

  @override
  String get tasksListLoadFailed => 'Dine opgaver kunne ikke indlæses';

  @override
  String get tasksListRetry => 'Prøv igen';

  @override
  String get tasksPriorityFilterAll => 'Alle';

  @override
  String get tasksPriorityFilterTitle => 'Prioritet';

  @override
  String get tasksPriorityP0Description => 'Hastende (ASAP)';

  @override
  String get tasksPriorityP1Description => 'Høj (snart)';

  @override
  String get tasksPriorityP2Description => 'Medium (Standard)';

  @override
  String get tasksPriorityP3Description => 'Lav (når som helst)';

  @override
  String get tasksPriorityPickerTitle => 'Vælg prioritet';

  @override
  String get tasksQuickFilterUnassignedLabel => 'Ikke tildelt';

  @override
  String get tasksSavedFilterDeleteConfirmTooltip => 'Tryk igen for at slette';

  @override
  String get tasksSavedFilterDeleteTooltip => 'Slet gemt filter';

  @override
  String get tasksSavedFilterDragHandleSemantics => 'Træk for at omorganisere';

  @override
  String get tasksSavedFilterDueTodayMarker =>
      'Har opgaver, der forfalder i dag';

  @override
  String get tasksSavedFilterOverdueMarker => 'Har forfaldne opgaver';

  @override
  String get tasksSavedFilterRenameSemantics => 'Omdøb det gemte filter';

  @override
  String get tasksSavedFiltersAllShort => 'Alle';

  @override
  String get tasksSavedFiltersAllTasks => 'Alle opgaver';

  @override
  String get tasksSavedFiltersCustom => 'Tilpasset';

  @override
  String get tasksSavedFiltersDeleteConfirmAction => 'Slet';

  @override
  String tasksSavedFiltersDeleteConfirmMessage(String name) {
    return 'Slette det gemte filter \'$name\'? Det kan ikke gøres om.';
  }

  @override
  String tasksSavedFiltersDeleteConfirmNamed(String name) {
    return 'Bekræft slet $name';
  }

  @override
  String tasksSavedFiltersDeleteNamed(String name) {
    return 'Slet $name';
  }

  @override
  String get tasksSavedFiltersDone => 'Færdig';

  @override
  String get tasksSavedFiltersEdit => 'Rediger';

  @override
  String get tasksSavedFiltersFilterNameLabel => 'Filternavn';

  @override
  String get tasksSavedFiltersGroupSemantics => 'Opgavefiltre';

  @override
  String get tasksSavedFiltersManageTooltip => 'Administrer opgavefiltre';

  @override
  String tasksSavedFiltersPinNamed(String name) {
    return 'Fastgør $name';
  }

  @override
  String get tasksSavedFiltersPinnedOnly => 'Kun fastgjorte';

  @override
  String get tasksSavedFiltersPinnedOnlyEmpty =>
      'Ingen fastgjorte filtre endnu. Slå „Kun fastgjorte“ fra, og fastgør de filtre, du vil have for øje.';

  @override
  String get tasksSavedFiltersRailButton => 'Visninger';

  @override
  String tasksSavedFiltersRenameNamed(String name) {
    return 'Omdøb $name';
  }

  @override
  String get tasksSavedFiltersReorderHelper =>
      'Træk for at sætte rækkefølgen. De første fem filtre vises i sidebaren.';

  @override
  String get tasksSavedFiltersReorderHelperPinned =>
      'Træk for at sætte rækkefølgen. Fastgjorte filtre vises i sidebaren.';

  @override
  String get tasksSavedFiltersSaveAsNewButtonLabel => 'Gem som ny...';

  @override
  String get tasksSavedFiltersSaveAsNewDescription =>
      'Behold det eksisterende filter uændret og lav et separat.';

  @override
  String get tasksSavedFiltersSaveAsNewTitle => 'Gem som et nyt filter';

  @override
  String get tasksSavedFiltersSaveButtonLabel => 'Gem filter...';

  @override
  String get tasksSavedFiltersSaveChoiceIntro =>
      'Vælg om du vil opdatere det gemte filter eller oprette et separat.';

  @override
  String get tasksSavedFiltersSaveChoiceTitle => 'Gem filter';

  @override
  String get tasksSavedFiltersSaveError =>
      'Kunne ikke gemme dette filter. Prøv igen.';

  @override
  String get tasksSavedFiltersSavePageHelper =>
      'Giv dette filter et kort navn. Du kan omarrangere det senere i Task-filtrene.';

  @override
  String get tasksSavedFiltersSavePopupCancel => 'Annuller';

  @override
  String get tasksSavedFiltersSavePopupHint =>
      'f.eks. blokeret eller på ventehold';

  @override
  String get tasksSavedFiltersSavePopupSave => 'Gem';

  @override
  String get tasksSavedFiltersSavePopupTitle => 'Navngiv dette filter';

  @override
  String get tasksSavedFiltersSheetTitle => 'Opgavefiltre';

  @override
  String get tasksSavedFiltersShowLess => 'Vis færre';

  @override
  String tasksSavedFiltersShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flere gemte filtre',
      one: '1 flere gemte filtre',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver',
      one: '1 opgave',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersUnpinNamed(String name) {
    return 'Frigør $name';
  }

  @override
  String get tasksSavedFiltersUpdateButtonLabel => 'Opdater filter';

  @override
  String get tasksSavedFiltersUpdateExistingDescription =>
      'Erstat de gemte kriterier med den nuværende filterkonfiguration.';

  @override
  String get tasksSavedFiltersUpdateExistingTitle =>
      'Opdater eksisterende filter';

  @override
  String get tasksSavedFilterToastDeleted => 'Filter slettet';

  @override
  String tasksSavedFilterToastSaved(String name) {
    return 'Gemt \'$name\'';
  }

  @override
  String tasksSavedFilterToastUpdated(String name) {
    return 'Opdateret \'$name\'';
  }

  @override
  String get tasksSearchNoLinkedTasks =>
      'Ingen tilknyttede opgaver fundet for denne pull request.';

  @override
  String get tasksSearchResultsSection => 'Resultater';

  @override
  String get tasksShowCreationDate => 'Vis oprettelsesdato på kortene';

  @override
  String get tasksShowDueDate => 'Vis afleveringsdato på kortene';

  @override
  String get tasksSortByCreationDate => 'Oprettet';

  @override
  String get tasksSortByDueDate => 'Forfaldsdato';

  @override
  String get tasksSortByLabel => 'Sorter efter';

  @override
  String get tasksSortByPriority => 'Prioritet';

  @override
  String get taskStatusAll => 'Alle';

  @override
  String get taskStatusBlocked => 'Blokeret';

  @override
  String get taskStatusDone => 'Færdig';

  @override
  String get taskStatusGroomed => 'Forberedt';

  @override
  String get taskStatusInProgress => 'I gang';

  @override
  String get taskStatusLabel => 'Status:';

  @override
  String get taskStatusOnHold => 'På pause';

  @override
  String get taskStatusOpen => 'Åben';

  @override
  String get taskStatusRejected => 'Afvist';

  @override
  String get taskTitleEmpty => 'Ingen titel';

  @override
  String get taskTitlePrompt => 'Giv opgaven et navn';

  @override
  String get taskUntitled => '(uden titel)';

  @override
  String get thinkingDisclosureCopied => 'Begrundelse kopieret';

  @override
  String get thinkingDisclosureCopy => 'Kopiræsonnement';

  @override
  String get thinkingDisclosureHide => 'Skjul ræsonnement';

  @override
  String get thinkingDisclosureShow => 'Show-ræsonnement';

  @override
  String get thinkingDisclosureStateCollapsed => 'kollapsede';

  @override
  String get thinkingDisclosureStateExpanded => 'Udvidet';

  @override
  String get timeEntryItemEnd => 'Slut';

  @override
  String get timeEntryItemRunning => 'Løb';

  @override
  String get timeEntryItemStart => 'Start';

  @override
  String get timelineDayToday => 'I dag';

  @override
  String get timelineDayYesterday => 'I går';

  @override
  String get timelineLoadOlder => 'Indlæs ældre';

  @override
  String get timelineRetryTranscription => 'Prøv igen';

  @override
  String get timelineShowLess => 'Vis mindre';

  @override
  String get timelineShowMore => 'Vis mere';

  @override
  String get timelineTranscribing => 'Transskriberer…';

  @override
  String get timelineTranscriptionFailed => 'Transskription mislykkedes';

  @override
  String get timelineTranscriptMissing => 'Ikke transskriberet';

  @override
  String timeTunnelAddToEvent(String title) {
    return 'Føj til $title';
  }

  @override
  String timeTunnelAfter(String memory) {
    return 'Efter: $memory';
  }

  @override
  String get timeTunnelAllMonths => 'Alle måneder';

  @override
  String get timeTunnelAllOfDay => 'Alt fra den dag';

  @override
  String timeTunnelAround(String title) {
    return 'Omkring $title';
  }

  @override
  String get timeTunnelBackToToday => 'Tilbage til i dag';

  @override
  String timeTunnelBefore(String memory) {
    return 'Før: $memory';
  }

  @override
  String get timeTunnelBegins => 'Hvor det begynder';

  @override
  String get timeTunnelBiographer => 'Biografiassistent';

  @override
  String get timeTunnelBiographerBusy => 'Et øjeblik…';

  @override
  String get timeTunnelBiographerChanged =>
      'Noget har ændret sig i mellemtiden. Prøv igen.';

  @override
  String get timeTunnelBiographerEmpty => 'Hvad skal være anderledes?';

  @override
  String get timeTunnelBiographerHint => 'Sig det med dine egne ord';

  @override
  String get timeTunnelBiographerNoModel =>
      'Der er endnu ingen AI-model at bruge. Vælg en standardprofil i indstillingerne, eller skriv selv.';

  @override
  String get timeTunnelBiographerReady => 'Sådan kunne det lyde.';

  @override
  String get timeTunnelBiographerShorter => 'Gør det kortere';

  @override
  String timeTunnelBiographerTitle(String month) {
    return 'Om $month';
  }

  @override
  String get timeTunnelBiographerWriteNow => 'Skriv det nu';

  @override
  String timeTunnelChapter(String month) {
    return 'Din $month';
  }

  @override
  String timeTunnelChapterChangedSince(String date) {
    return 'Bekræftet $date, ændret siden';
  }

  @override
  String get timeTunnelChapterConfirm => 'Bekræft';

  @override
  String timeTunnelChapterConfirmedOn(String date) {
    return 'Bekræftet $date';
  }

  @override
  String get timeTunnelChapterDeleteMessage =>
      'Teksten og dens tidligere versioner fjernes på alle enheder. Dine noter og samtalen bliver.';

  @override
  String get timeTunnelChapterDeleteTitle => 'Slet denne tekst?';

  @override
  String get timeTunnelChapterEdit => 'Rediger teksten';

  @override
  String get timeTunnelChapterGoOn => 'Tal videre';

  @override
  String timeTunnelChapterOffer(String month) {
    return 'Hvordan var $month for dig? Fortæl mig om det, så hjælper jeg dig med at sige det i nogle få sætninger.';
  }

  @override
  String get timeTunnelChapterTalk => 'Tal om det';

  @override
  String get timeTunnelChooseQuote => 'Vælg et sted';

  @override
  String get timeTunnelChooseQuoteHint => 'Tryk på de ord, du vil høre igen.';

  @override
  String timeTunnelChooseSpan(String shown) {
    return '$shown, vælg hvad du flyver igennem';
  }

  @override
  String get timeTunnelEmpty =>
      'Dette år er stadig åbent, mørkt rum. Begivenheder, du gemmer, tid, du bruger på et projekt, og check-ins med mennesker får det til at lyse.';

  @override
  String get timeTunnelEventAround => 'Alt omkring det';

  @override
  String get timeTunnelEverything => 'Alt';

  @override
  String timeTunnelFirstEntry(String date) {
    return 'Første post, $date';
  }

  @override
  String get timeTunnelFlight => 'Flyvning';

  @override
  String get timeTunnelFlyThrough => 'Flyv gennem';

  @override
  String timeTunnelFlyThroughMonth(String month) {
    return 'Flyv gennem $month';
  }

  @override
  String timeTunnelGoalAverage(String goal, String value) {
    return '$goal: gns. $value';
  }

  @override
  String timeTunnelGoalPerDay(String goal, String value) {
    return '$goal: gns. $value om dagen';
  }

  @override
  String timeTunnelGoalPerWeek(String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gange den uge',
      one: 'én gang den uge',
    );
    return '$goal: $_temp0';
  }

  @override
  String get timeTunnelGoTo => 'Gå til';

  @override
  String timeTunnelGoToYear(String year) {
    return 'Gå til $year';
  }

  @override
  String get timeTunnelKeepQuiet => 'Lad det hvile';

  @override
  String timeTunnelLightHint(String goal) {
    return '$goal: varmere i de gode uger';
  }

  @override
  String get timeTunnelLightTitle => 'Hvad der oplyser året';

  @override
  String get timeTunnelLoadError => 'Året kunne ikke læses på denne enhed.';

  @override
  String get timeTunnelMakeEvent => 'Gør det til en begivenhed';

  @override
  String get timeTunnelMattered => 'Det her betød noget';

  @override
  String timeTunnelMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minder',
      one: 'Ét minde',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelMonthBannerCta => 'Se tilbage';

  @override
  String timeTunnelMonthBannerHeadline(String month) {
    return 'Din $month er klar.';
  }

  @override
  String timeTunnelMonthBannerSemanticLabel(String month) {
    return 'Banner om din $month';
  }

  @override
  String get timeTunnelMonthEmpty => 'Ingen minder';

  @override
  String get timeTunnelMonthNoteFailed =>
      'Noten kunne ikke gemmes. Dine ord er her stadig.';

  @override
  String timeTunnelMonthNoteHint(String month) {
    return 'Hvordan var $month?';
  }

  @override
  String get timeTunnelMonthNotes => 'Dine noter';

  @override
  String get timeTunnelMonthOthers => 'Også denne måned';

  @override
  String get timeTunnelMonths => 'Måneder';

  @override
  String get timeTunnelMonthTime => 'Hvor tiden gik hen';

  @override
  String get timeTunnelNewerMemory => 'Nyere minde';

  @override
  String get timeTunnelNextMemory => 'Næste minde';

  @override
  String get timeTunnelNothingTracked => 'Ingen tid registreret';

  @override
  String get timeTunnelOlderMemory => 'Ældre minde';

  @override
  String get timeTunnelOpenCheckIn => 'Åbn check-in';

  @override
  String get timeTunnelOpenDay => 'Åbn dag';

  @override
  String get timeTunnelOpenEvent => 'Åbn begivenhed';

  @override
  String get timeTunnelOpenPerson => 'Åbn person';

  @override
  String get timeTunnelOpenProject => 'Åbn projekt';

  @override
  String get timeTunnelOpenReport => 'Åbn rapporten';

  @override
  String get timeTunnelOurTime => 'Vores tid';

  @override
  String get timeTunnelOwnWords => 'Med dine egne ord';

  @override
  String get timeTunnelPicturedPosts => 'Kun opslag med billeder eller videoer';

  @override
  String get timeTunnelPlay => 'Afspil mit år';

  @override
  String get timeTunnelPlayRecording => 'Afspil hele optagelsen';

  @override
  String get timeTunnelQuieted =>
      'Hviler nu: et lyspunkt, indtil du trykker på det.';

  @override
  String get timeTunnelQuietMemory => 'Hvilende minde';

  @override
  String timeTunnelRailLabel(String year) {
    return 'Minder fra $year';
  }

  @override
  String get timeTunnelRemoveQuote => 'Fjern citatet';

  @override
  String get timeTunnelReport => 'Rapport';

  @override
  String get timeTunnelShowEverything => 'Vis alt';

  @override
  String get timeTunnelShowIn => 'Vis i tidstunnelen';

  @override
  String get timeTunnelShowPosts => 'Vis opslag fra sociale medier';

  @override
  String get timeTunnelShowQuiet => 'Vis hvilende minder';

  @override
  String get timeTunnelShowQuietHint => 'Indtil du forlader tunnelen';

  @override
  String get timeTunnelShowThatWeek => 'Vis hele den uge';

  @override
  String get timeTunnelShowTime => 'Vis registreret tid';

  @override
  String get timeTunnelShowTimeHint => 'Timerne for hver uge, ved minderne';

  @override
  String timeTunnelStepsPerDay(String steps) {
    return 'Gns. $steps skridt om dagen';
  }

  @override
  String timeTunnelSummaryProjectDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projekt, $count dage',
      one: 'Projekt, en dag',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryProjectWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projekt, $count uger',
      one: 'Projekt, en uge',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rejse, $count dage',
      one: 'Rejse, en dag',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rejse, $count uger',
      one: 'Rejse, en uge',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelThatWeek => 'Den uge';

  @override
  String get timeTunnelThisWeek => 'Denne uge';

  @override
  String get timeTunnelTick => 'Let tik';

  @override
  String get timeTunnelTickHint => 'Et kort tryk for hvert minde, du passerer';

  @override
  String get timeTunnelTitle => 'Tidstunnel';

  @override
  String get timeTunnelTogetherToday => 'I to, i dag';

  @override
  String timeTunnelTracked(String time) {
    return '$time registreret';
  }

  @override
  String get timeTunnelTrailAll => 'Alt';

  @override
  String get timeTunnelViewOptions => 'Visning';

  @override
  String timeTunnelWeeksBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uger tilbage',
      one: 'En uge tilbage',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelWith(String name) {
    return 'Med $name';
  }

  @override
  String timeTunnelYearsBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count år tilbage',
      one: 'Et år tilbage',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelYourDay => 'Din dag';

  @override
  String tinyAsrModelSize(String size) {
    return '$size MB';
  }

  @override
  String get tinyAsrProviderDescription =>
      'Transskriber tale på denne enhed uden en server. Download de sprog, du taler, og vælg derefter ét i din inferensprofil.';

  @override
  String get tinyAsrSearchHint => 'Søg efter sprog';

  @override
  String get transcriptCorrectionNotSaved =>
      'Dit svar kunne ikke gemmes. Prøv igen.';

  @override
  String transcriptCorrectionSemantics(String heard, String term) {
    return '$heard, foreslået rettelse: $term';
  }

  @override
  String get transcriptCorrectionsHint =>
      'Dine ord bliver, som de er, indtil du accepterer en rettelse.';

  @override
  String get transcriptCorrectionsHintSummaryWaits =>
      'Dine ord bliver, som de er, indtil du accepterer en rettelse. Resuméet venter på dit svar.';

  @override
  String transcriptCorrectionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Er de her hørt rigtigt?',
      one: 'Er det her hørt rigtigt?',
    );
    return '$_temp0';
  }

  @override
  String transcriptLanguageLabel(String language) {
    return 'Sprog: $language';
  }

  @override
  String transcriptModelLabel(String provider, String model) {
    return 'Model: $provider, $model';
  }

  @override
  String ttsModelDownloadConfirm(String size) {
    return 'Hent ($size)';
  }

  @override
  String ttsModelDownloadMessage(String size) {
    return 'Oplæsning kører på denne enhed og kræver en engangsdownload af stemmemodellen på $size. Wi-Fi anbefales.';
  }

  @override
  String get ttsModelDownloadTitle => 'Hent stemmemodellen?';

  @override
  String unifiedGoalsArchivedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Arkiverede mål · $count',
      one: 'Arkiveret mål · 1',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsEmptyInvitation =>
      'Fortæl din coach, hvad du vil i år. Det bliver til et mål med ét første skridt.';

  @override
  String get unifiedGoalStatusAchieved => 'Mål nået';

  @override
  String get unifiedGoalStatusAtRisk => 'I farezonen';

  @override
  String get unifiedGoalStatusRecovering => 'På vej tilbage i rytmen';

  @override
  String unifiedGoalSummaryAllOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Alle $count vaner er på rette spor – der er ikke noget, du skal gøre i dag.',
      one: 'Din vane er på rette spor – der er ikke noget, du skal gøre i dag.',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalSummaryNoData =>
      'Intet registreret endnu. Registrér en vane, eller tilføj noget at følge.';

  @override
  String unifiedGoalSummaryPartial(int onTrack, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$onTrack af $total vaner på rette spor',
      one: '$onTrack af 1 vane på rette spor',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsUngroupedHabitsHeader => 'Uden mål';

  @override
  String get unlinkButton => 'Fjern tilknytning';

  @override
  String unlinkTaskConfirmNamed(String title) {
    return 'Koble „$title“ fra? Selve opgaven bliver ikke slettet.';
  }

  @override
  String get unlinkTaskFailedMessage =>
      'Opgaven kunne ikke kobles fra. Prøv igen.';

  @override
  String get unlinkTaskTitle => 'Afkoblingsopgave';

  @override
  String get videoCannotPlay => 'Denne video kan ikke afspilles.';

  @override
  String get videoExitFullScreen => 'Afslut fuld skærm';

  @override
  String get videoFullScreen => 'Fuld skærm';

  @override
  String get videoNotOnThisDevice =>
      'Denne video er ikke på denne enhed endnu. Er den for stor til din synkroniseringsserver, bliver den på den enhed, hvor du tilføjede den.';

  @override
  String get videoPause => 'Sæt video på pause';

  @override
  String get videoPlay => 'Afspil video';

  @override
  String get videoStaysOnThisDevice =>
      'For stor til din synkroniseringsserver, så denne video bliver på denne enhed.';

  @override
  String get videoTimeline => 'Videoens tidslinje';

  @override
  String get viewMenuTitle => 'Udsigt';

  @override
  String get viewMenuZoomIn => 'Zoom ind';

  @override
  String get viewMenuZoomOut => 'Zoom ud';

  @override
  String get viewMenuZoomReset => 'Faktisk størrelse';

  @override
  String get voiceAutoSend => 'Send, når jeg er færdig med at tale';

  @override
  String get voiceNoteInboxDismiss => 'Behold som note';

  @override
  String get voiceNoteInboxKept => 'Fjernet fra denne liste';

  @override
  String get voiceNoteInboxKeptDescription =>
      'Optagelsen ligger stadig i din logbog.';

  @override
  String get voiceNoteInboxMakeTask => 'Gør den til en opgave';

  @override
  String get voiceNoteInboxMakeTaskFailed => 'Opgaven kunne ikke oprettes';

  @override
  String get voiceNoteInboxMakeTaskFailedDescription =>
      'Stemmenoten er her stadig.';

  @override
  String get voiceNoteInboxTitle => 'Stemmenoter uden opgave';

  @override
  String get voiceNoteInboxUntitled => 'Ikke transskriberet endnu';

  @override
  String get whatsNewBadgeNew => 'NYT';

  @override
  String get whatsNewDoneButton => 'Færdig';

  @override
  String get whatsNewSkipButton => 'Spring over';

  @override
  String get yearInSpaceTitle => 'Året i rummet';

  @override
  String get yearInSpaceUnavailable =>
      'Året i rummet kræver 3D-grafik, som ikke startede på denne enhed.';
}
