// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get activeLabel => 'Aktiv';

  @override
  String get addActionAddEvent => 'Lägg till en händelse';

  @override
  String get addActionAddEventHint => 'Skapar en händelse och öppnar den.';

  @override
  String get addActionAddImageFromClipboard => 'Klistra in en bild';

  @override
  String get addActionAddImageFromClipboardHint =>
      'Bifogar bilden från urklipp.';

  @override
  String get addActionAddScreenshot => 'Ta en skärmbild';

  @override
  String get addActionAddScreenshotHint =>
      'Stänger det här arket och tar sedan en bild av skärmen.';

  @override
  String get addActionAddTask => 'Uppgift';

  @override
  String get addActionAddTimer => 'Lägg till timer';

  @override
  String get addActionAddTimeRecording => 'Lägg till tidsregistrering';

  @override
  String get addActionCreateLinkedTask => 'Länka en ny uppgift';

  @override
  String get addActionCreateLinkedTaskHint =>
      'Skapar och öppnar en ny uppgift som är länkad till den här.';

  @override
  String get addActionCreateTask => 'Lägg till en uppgift';

  @override
  String get addActionCreateTaskHint => 'Skapar en ny uppgift och öppnar den.';

  @override
  String get addActionImportImage => 'Importera en bild';

  @override
  String get addActionImportImageHint =>
      'Öppnar ditt galleri eller filväljaren.';

  @override
  String get addActionImportVideo => 'Importera en video';

  @override
  String get addActionPasteImageFailed =>
      'Det gick inte att klistra in en bild från urklippet';

  @override
  String get addActionStartTimer => 'Starta en timer';

  @override
  String get addActionStartTimerHint => 'Börjar spåra tid direkt.';

  @override
  String get addHabitCommentLabel => 'Kommentar';

  @override
  String get addHabitDateLabel => 'Slutförd';

  @override
  String get addLinkedEntryLabel => 'Lägg till länkad post';

  @override
  String get addMeasurementCommentLabel => 'Kommentar';

  @override
  String get addMeasurementDateLabel => 'Observerad vid';

  @override
  String get addMeasurementSaveButton => 'Spara';

  @override
  String get addToDictionary => 'Lägg till i ordbok';

  @override
  String get addToDictionaryDuplicate => 'Termen finns redan i ordboken';

  @override
  String get addToDictionarySaveFailed => 'Misslyckades med att rädda ordboken';

  @override
  String get addToDictionarySuccess => 'Term tillagd i ordboken';

  @override
  String get addToDictionaryTooLong =>
      'Mandatperioden är för lång (max 50 tecken)';

  @override
  String agentABComparisonChoose(String option) {
    return 'Välj $option';
  }

  @override
  String agentABComparisonOption(String option) {
    return 'Alternativ $option';
  }

  @override
  String agentABComparisonPrefer(String option) {
    return 'Jag föredrar Alternativ $option';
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
  String get agentCardSkipNextUpdate => 'Hoppa över nästa uppdatering';

  @override
  String agentCardSummaryAge(String age) {
    return 'Sammanfattning uppdaterad $age';
  }

  @override
  String get agentCardUpdate => 'Uppdatera';

  @override
  String get agentCategoryRatingsScaleMax => 'Fixa först';

  @override
  String get agentCategoryRatingsScaleMin => 'Låt det vara';

  @override
  String agentCategoryRatingsStarLabel(int starIndex, int totalStars) {
    return '$starIndex av $totalStars-stjärnor';
  }

  @override
  String get agentCategoryRatingsSubmit => 'Använd dessa prioriteringar';

  @override
  String get agentCategoryRatingsSubtitle =>
      'Hur viktigt är det att jag fixar var och en av dessa? 1 betyder låt det vara, 5 betyder fixa det först.';

  @override
  String get agentCategoryRatingsTitle => 'Hjälp mig att prioritera';

  @override
  String agentChatFailedOutOfCredit(String message) {
    return 'Ditt konto hos AI-leverantören har slut på kredit: $message';
  }

  @override
  String agentChatFailedProviderSaid(String message) {
    return 'Din AI-leverantör svarade: $message';
  }

  @override
  String agentControlsActionError(String error) {
    return 'Åtgärden misslyckades: $error';
  }

  @override
  String get agentControlsDeleteButton => 'Radera permanent';

  @override
  String get agentControlsDeleteDialogContent =>
      'Detta kommer permanent att radera all data för denna agent, inklusive dess historik, rapporter och observationer. Detta kan inte göras ogjort.';

  @override
  String get agentControlsDeleteDialogTitle => 'Ta bort agenten?';

  @override
  String get agentControlsDestroyButton => 'Förstör';

  @override
  String get agentControlsDestroyDialogContent =>
      'Detta kommer att permanent inaktivera agenten. Dess historia kommer att bevaras för revision.';

  @override
  String get agentControlsDestroyDialogTitle => 'Förstöra agenten?';

  @override
  String get agentControlsDestroyedMessage => 'Denna agent har förstörts.';

  @override
  String get agentControlsPauseButton => 'Paus';

  @override
  String get agentControlsReanalyzeButton => 'Omanalysera';

  @override
  String get agentControlsResumeButton => 'Fortsätt';

  @override
  String get agentConversationEmpty => 'Inga samtal än.';

  @override
  String get agentConversationLiveBanner =>
      'Agenten arbetar fortfarande med den här konversationen. Om du stoppar den behålls sparade meddelanden och svaret som skrivs kastas.';

  @override
  String get agentConversationStopped => 'Stoppad';

  @override
  String agentConversationThreadSummary(
    int messageCount,
    int toolCallCount,
    String shortId,
  ) {
    return '$messageCount meddelanden, $toolCallCount verktygsanrop · $shortId';
  }

  @override
  String agentConversationTokenCount(String tokenCount) {
    return '$tokenCount tokens';
  }

  @override
  String get agentDefaultProfileLabel => 'Standardinferensprofil';

  @override
  String agentDetailErrorLoading(String error) {
    return 'Felladdningsagent: $error';
  }

  @override
  String get agentDetailNotFound => 'Agent ej hittad.';

  @override
  String get agentDetailUnexpectedType => 'Oväntad entitetstyp.';

  @override
  String get agentEvolutionApprovalRate => 'Godkännandegrad';

  @override
  String get agentEvolutionChartMttrTrend => 'MTTR-trend';

  @override
  String get agentEvolutionChartSuccessRateTrend => 'Framgångstrend';

  @override
  String get agentEvolutionChartVersionPerformance => 'Per version';

  @override
  String get agentEvolutionChartWakeHistory => 'Väckningshistorik';

  @override
  String get agentEvolutionChatPlaceholder =>
      'Dela feedback eller fråga om prestation...';

  @override
  String get agentEvolutionCurrentDirectives => 'Nuvarande direktiv';

  @override
  String get agentEvolutionHistoryTitle => 'Evolutionshistoria';

  @override
  String get agentEvolutionMetricActive => 'Aktiv';

  @override
  String get agentEvolutionMetricAvgDuration => 'Genomsnittlig varaktighet';

  @override
  String get agentEvolutionMetricFailures => 'Misslyckanden';

  @override
  String get agentEvolutionMetricSuccess => 'Framgång';

  @override
  String get agentEvolutionMetricWakes => 'Väckningar';

  @override
  String get agentEvolutionNoSessions => 'Inga evolutionssessioner än';

  @override
  String get agentEvolutionNoteRecorded => 'Notering Inspelad';

  @override
  String get agentEvolutionProposalApprovalFailed =>
      'Godkännandet misslyckades — försök igen';

  @override
  String get agentEvolutionProposalRationale => 'Motivering';

  @override
  String get agentEvolutionProposalRejected =>
      'Förslaget avvisas — fortsätt samtalet';

  @override
  String get agentEvolutionProposalTitle => 'Föreslagna förändringar';

  @override
  String get agentEvolutionProposedDirectives => 'Föreslagna direktiv';

  @override
  String get agentEvolutionSessionAbandoned =>
      'Sessionen avslutades utan ändringar';

  @override
  String agentEvolutionSessionCompleted(int version) {
    return 'Session slutförd — version $version skapad';
  }

  @override
  String get agentEvolutionSessionCount => 'Sessioner';

  @override
  String get agentEvolutionSessionError =>
      'Misslyckades med att starta evolutionssessionen';

  @override
  String agentEvolutionSessionProgress(int sessionNumber, int totalSessions) {
    return 'Session $sessionNumber av $totalSessions';
  }

  @override
  String get agentEvolutionSessionStarting => 'Startar evolutionssessionen...';

  @override
  String agentEvolutionSessionTitle(int sessionNumber) {
    return 'Evolution #$sessionNumber';
  }

  @override
  String agentEvolutionSoulCurrentField(String field) {
    return 'Nuvarande — $field';
  }

  @override
  String agentEvolutionSoulProposedField(String field) {
    return 'Föreslagen — $field';
  }

  @override
  String get agentEvolutionStatusAbandoned => 'Övergiven';

  @override
  String get agentEvolutionStatusActive => 'Aktiv';

  @override
  String get agentEvolutionStatusCompleted => 'Färdigställd';

  @override
  String get agentEvolutionTimelineFeedbackLabel => 'Feedback';

  @override
  String get agentEvolutionVersionProposed => 'Föreslagen version';

  @override
  String get agentFeedbackCategoryAccuracy => 'Noggrannhet';

  @override
  String get agentFeedbackCategoryBreakdownTitle => 'Kategoriuppdelning';

  @override
  String get agentFeedbackCategoryCommunication => 'Kommunikation';

  @override
  String get agentFeedbackCategoryGeneral => 'Allmänt';

  @override
  String get agentFeedbackCategoryPrioritization => 'Prioritering';

  @override
  String get agentFeedbackCategoryTimeliness => 'Aktualitet';

  @override
  String get agentFeedbackCategoryTooling => 'Verktyg';

  @override
  String get agentFeedbackClassificationTitle => 'Feedbackklassificering';

  @override
  String get agentFeedbackExcellenceTitle => 'Noter om excellens';

  @override
  String get agentFeedbackGrievancesTitle => 'Klagomål';

  @override
  String get agentFeedbackHighPriorityTitle => 'Högprioriterad återkoppling';

  @override
  String agentFeedbackItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count föremål',
      one: '1 föremål',
    );
    return '$_temp0';
  }

  @override
  String get agentFeedbackSourceDecision => 'Beslut';

  @override
  String get agentFeedbackSourceMetric => 'Metrik';

  @override
  String get agentFeedbackSourceObservation => 'Observation';

  @override
  String get agentFeedbackSourceRating => 'Betyg';

  @override
  String get agentFormSectionTitle => 'Din agent';

  @override
  String get agentInstancesEmptyFiltered => 'Inga exempel matchar dina filter.';

  @override
  String get agentInstancesFilterClearAll => 'Rensa allt';

  @override
  String get agentInstancesFilterClearSection => 'Rensa';

  @override
  String get agentInstancesFilterSectionSoul => 'Själ';

  @override
  String get agentInstancesFilterSectionStatus => 'Status';

  @override
  String get agentInstancesFilterSectionType => 'Typ';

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
  String get agentInstancesGroupBySoul => 'Själ';

  @override
  String get agentInstancesGroupByStatus => 'Status';

  @override
  String get agentInstancesGroupByType => 'Typ';

  @override
  String get agentInstancesKindEvolution => 'Utveckling';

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
    return '$filtered av $total';
  }

  @override
  String get agentInstancesSearchClear => 'Rensa sökning';

  @override
  String get agentInstancesSearchPlaceholder => 'Sökinstanser...';

  @override
  String get agentInstancesSortName => 'Namn';

  @override
  String get agentInstancesSortOldest => 'Äldsta';

  @override
  String get agentInstancesSortRecent => 'Senaste';

  @override
  String get agentInstancesTitle => 'Instanser';

  @override
  String get agentInstancesToolbarFilters => 'Filter';

  @override
  String get agentInstancesToolbarGroupBy => 'Grupp efter';

  @override
  String get agentInstancesUnassignedSoul => 'Otilldelat';

  @override
  String get agentKnowledgeConfirm => 'Bekräfta';

  @override
  String get agentKnowledgeEdit => 'Redigera';

  @override
  String get agentKnowledgeEditCancel => 'Avbryt';

  @override
  String get agentKnowledgeEditHookHint => 'Enradssammanfattning';

  @override
  String get agentKnowledgeEditSave => 'Spara';

  @override
  String get agentKnowledgeEditStatementHint => 'Vad ska jag komma ihåg?';

  @override
  String get agentKnowledgeEditTitle => 'Redigera det jag minns';

  @override
  String get agentKnowledgeEmpty =>
      'Inget än — jag kommer ihåg vad du berättar för mig.';

  @override
  String get agentKnowledgeFactOptions => 'Alternativ för det här faktumet';

  @override
  String get agentKnowledgeLoadError =>
      'Det gick inte att läsa in vad jag har lärt mig.';

  @override
  String get agentKnowledgeProposedHeader => 'Har jag förstått rätt?';

  @override
  String get agentKnowledgeRetract => 'Glöm';

  @override
  String get agentKnowledgeRetry => 'Försök igen';

  @override
  String get agentKnowledgeSaveFailed => 'Det sparades inte. Försök igen.';

  @override
  String get agentKnowledgeStale => 'Stämmer det fortfarande?';

  @override
  String get agentKnowledgeStillTrueYes => 'Ja';

  @override
  String get agentKnowledgeTitle => 'Vad jag har lärt mig';

  @override
  String get agentLifecycleActive => 'Aktiv';

  @override
  String get agentLifecycleCreated => 'Skapad';

  @override
  String get agentLifecycleDestroyed => 'Förstörd';

  @override
  String get agentLifecycleDormant => 'Vilande';

  @override
  String get agentMessageKindAction => 'Strid';

  @override
  String get agentMessageKindMilestone => 'Milstolpe';

  @override
  String get agentMessageKindObservation => 'Observation';

  @override
  String get agentMessageKindRetraction => 'Tillbakadragning';

  @override
  String get agentMessageKindSummary => 'Sammanfattning';

  @override
  String get agentMessageKindSystem => 'System';

  @override
  String get agentMessageKindSystemPrompt => 'Systemprompt';

  @override
  String get agentMessageKindThought => 'Tankar';

  @override
  String get agentMessageKindToolResult => 'Verktygsresultat';

  @override
  String get agentMessageKindUser => 'Användare';

  @override
  String get agentMessagePayloadEmpty => '(inget innehåll)';

  @override
  String get agentMessagesEmpty => 'Inga meddelanden än.';

  @override
  String agentMessagesErrorLoading(String error) {
    return 'Meddelanden kunde inte laddas: $error';
  }

  @override
  String get agentObservationsEmpty =>
      'Inga observationer har ännu registrerats.';

  @override
  String get agentPendingWakesDeleteTooltip => 'Ta bort väckning';

  @override
  String get agentPendingWakesEmptyFiltered =>
      'Inga väckningar matchar dina filter.';

  @override
  String get agentPendingWakesFilterSectionType => 'Typ';

  @override
  String get agentPendingWakesGroupByType => 'Typ';

  @override
  String get agentPendingWakesPendingLabel => 'Väntar';

  @override
  String agentPendingWakesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count väckningar',
      one: '1 väckning',
    );
    return '$_temp0';
  }

  @override
  String agentPendingWakesRunningHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kör nu ($count)',
      one: 'Kör nu',
    );
    return '$_temp0';
  }

  @override
  String get agentPendingWakesScheduledLabel => 'Planerade';

  @override
  String get agentPendingWakesSearchPlaceholder => 'Sök väckningar…';

  @override
  String get agentPendingWakesSortDueLatest => 'Senast planerad';

  @override
  String get agentPendingWakesSortDueSoonest => 'Tidigast planerad';

  @override
  String get agentPendingWakesTitle => 'Väckningscykler';

  @override
  String get agentReportHistoryBadge => 'Rapport';

  @override
  String get agentReportHistoryEmpty => 'Inga rapportbilder än.';

  @override
  String get agentReportHistoryError =>
      'Ett fel uppstod när rapporthistoriken laddades.';

  @override
  String get agentReportNone => 'Ingen rapport finns tillgänglig än.';

  @override
  String get agentRitualContinueAction => 'Fortsätt samtalet';

  @override
  String get agentRitualOpeningHint =>
      'Läser vad som hänt sedan ert senaste samtal …';

  @override
  String get agentRitualReviewAction => 'Starta enskilt samtal';

  @override
  String get agentRitualReviewNegativeSignals => 'Negativt';

  @override
  String get agentRitualReviewNeutralSignals => 'Neutral';

  @override
  String get agentRitualReviewNoFeedback =>
      'Inga återkopplingssignaler i detta fönster';

  @override
  String get agentRitualReviewNoNegativeSignals =>
      'Inga negativa återkopplingssignaler i denna flik';

  @override
  String get agentRitualReviewNoNeutralSignals =>
      'Inga neutrala återkopplingssignaler i denna flik';

  @override
  String get agentRitualReviewNoPositiveSignals =>
      'Inga positiva återkopplingssignaler i denna flik';

  @override
  String get agentRitualReviewPositiveSignals => 'Positivt';

  @override
  String get agentRitualReviewProposalSection => 'Nuvarande förslag';

  @override
  String get agentRitualReviewSessionHistory => 'Tidigare samtal';

  @override
  String get agentRitualReviewTitle => '1-mot-1';

  @override
  String get agentRitualSinceLastHeading => 'Sedan vårt senaste samtal';

  @override
  String get agentRitualStartHeading => 'Starta ett enskilt samtal';

  @override
  String get agentRitualSummaryApprovedChangesHeading =>
      'Godkända förändringar';

  @override
  String get agentRitualSummaryConversationHeading => 'Samtal';

  @override
  String get agentRitualSummaryRecapHeading => 'Sessionssammanfattning';

  @override
  String get agentRitualSummaryRoleAssistant => 'Agent';

  @override
  String get agentRitualSummaryRoleUser => 'Du';

  @override
  String get agentRitualSummaryStartHint =>
      'Gå igenom vad som störde dig, vad som fungerade och vad som bör ändras härnäst.';

  @override
  String get agentRitualSummaryTokensSinceLast => 'Tokens sedan förra 1-mot-1';

  @override
  String get agentRitualSummaryWakeHistory30Days =>
      'Väckningsaktivitet (senaste 30 dagarna)';

  @override
  String get agentRitualSummaryWakesSinceLast =>
      'Väckningar sedan senaste en-mot-en-mötet';

  @override
  String get agentRitualTypingSemantics => 'Agenten skriver ett svar';

  @override
  String agentRitualWakesSinceLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count väckningar sedan ert senaste samtal',
      one: '1 väckning sedan ert senaste samtal',
    );
    return '$_temp0';
  }

  @override
  String get agentRunningIndicator => 'Löpning';

  @override
  String get agentSessionProgressTitle => 'Sessionens framsteg';

  @override
  String get agentSettingsSubtitle => 'Mallar, instanser och övervakning';

  @override
  String get agentSettingsTitle => 'Agenter';

  @override
  String get agentSoulAntiSycophancyLabel => 'Policy mot inställsamhet';

  @override
  String get agentSoulAssignedTemplatesTitle => 'Tilldelade mallar';

  @override
  String get agentSoulAssignmentLabel => 'Själ';

  @override
  String get agentSoulCoachingStyleLabel => 'Coachingstil';

  @override
  String get agentSoulCreatedSuccess => 'Själ skapad';

  @override
  String get agentSoulCreateTitle => 'Skapa själ';

  @override
  String get agentSoulDeleteConfirmBody =>
      'Detta kommer att ta bort själen och alla dess versioner.';

  @override
  String get agentSoulDeleteConfirmTitle => 'Radera själen';

  @override
  String get agentSoulDetailTitle => 'Själsdetalj';

  @override
  String get agentSoulDisplayNameLabel => 'Namn';

  @override
  String get agentSoulEvolutionHistoryTitle => 'Själsutvecklingens historia';

  @override
  String get agentSoulEvolutionNoSessions =>
      'Inga själsutvecklingssessioner än';

  @override
  String get agentSoulFieldAntiSycophancy => 'Anti-smicker';

  @override
  String get agentSoulFieldCoachingStyle => 'Coachingstil';

  @override
  String get agentSoulFieldToneBounds => 'Tongränser';

  @override
  String get agentSoulFieldVoice => 'Röst';

  @override
  String get agentSoulInfoTab => 'Info';

  @override
  String get agentSoulNoneAssigned => 'Ingen själ tilldelad';

  @override
  String get agentSoulNotFound => 'Själ ej hittad';

  @override
  String get agentSoulProposalSubtitle =>
      'Föreslagna personlighetsförändringar';

  @override
  String get agentSoulProposalTitle => 'Själspersonlighetsförslag';

  @override
  String get agentSoulReviewStartAction => 'Starta Personlighetsgranskning';

  @override
  String get agentSoulReviewStartHint =>
      'Starta en personlighetsfokuserad session för att granska feedback och utveckla röst, ton, coachningsstil och direkthet.';

  @override
  String agentSoulReviewTemplateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mallar som delar denna själ',
      one: '1 mall som delar denna själ',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulReviewTitle => 'Soul 1-mot-1';

  @override
  String get agentSoulRollbackAction => 'Rulla tillbaka till denna version';

  @override
  String agentSoulRollbackConfirm(int version) {
    return 'Rulla tillbaka till version $version? Alla mallar som använder denna själ kommer att plocka upp förändringen.';
  }

  @override
  String get agentSoulSelectTitle => 'Välj själ';

  @override
  String get agentSoulsEmptyFiltered => 'Inga själar matchar dina filter.';

  @override
  String get agentSoulSettingsTab => 'Inställningar';

  @override
  String agentSoulsResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count själar',
      one: '1 själ',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulsSearchPlaceholder => 'Sök själar...';

  @override
  String get agentSoulsTitle => 'Själar';

  @override
  String get agentSoulToneBoundsLabel => 'Tongränser';

  @override
  String get agentSoulVersionHistoryTitle => 'Versionshistorik';

  @override
  String agentSoulVersionLabel(int version) {
    return 'Version $version';
  }

  @override
  String get agentSoulVersionSaved => 'Ny själversion räddad';

  @override
  String get agentSoulVoiceDirectiveLabel => 'Röstdirektivet';

  @override
  String get agentsPageEmpty =>
      'Inga målagenter ännu. Skapa en så följer den tyst dina framsteg.';

  @override
  String get agentsPageLoadFailed =>
      'Det gick inte att läsa in dina agenter just nu.';

  @override
  String get agentStateConsecutiveFailures =>
      'På varandra följande misslyckanden';

  @override
  String agentStateErrorLoading(String error) {
    return 'Misslyckades med att ladda tillstånd: $error';
  }

  @override
  String get agentStateHeading => 'Delstatsinformation';

  @override
  String get agentStateLastWake => 'Senaste väckning';

  @override
  String get agentStateNextWake => 'Nästa väckning';

  @override
  String get agentStateRevision => 'Revision';

  @override
  String get agentStateSleepingUntil => 'Sov tills';

  @override
  String get agentStateWakeCount => 'Antal väckningar';

  @override
  String get agentStopWakeStopping => 'Stoppar…';

  @override
  String get agentStopWakeTooltip => 'Stoppa den pågående inferensen';

  @override
  String get agentSuggestionTimeEntryUpdateCurrent => 'Nutid';

  @override
  String get agentSuggestionTimeEntryUpdateNoChange => '(oförändrat)';

  @override
  String get agentSuggestionTimeEntryUpdateProposed => 'Föreslaget';

  @override
  String get agentSuggestionTimeEntryUpdateUnavailable =>
      'Originalbidrag ej tillgängligt';

  @override
  String agentSummaryAddItem(Object title) {
    return 'Lägg till: ”$title”';
  }

  @override
  String agentSummaryArchiveItem(Object title) {
    return 'Arkivera: ”$title”';
  }

  @override
  String agentSummaryAssignLabel(String label) {
    return 'Tilldela etikett: ”$label”';
  }

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Sammanfatta inspelningen från $date i uppgiftens sammanhang';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Sammanfatta inspelningen från $date i evenemangets sammanhang';
  }

  @override
  String agentSummaryBackfillImageAnalysis(Object date) {
    return 'Kör bildanalys i uppgiftens sammanhang för bilden från $date';
  }

  @override
  String agentSummaryBackfillImageAnalysisEvent(Object date) {
    return 'Kör bildanalys i evenemangets sammanhang för bilden från $date';
  }

  @override
  String agentSummaryBackfillTranscription(Object date) {
    return 'Kör taligenkänning i uppgiftens sammanhang för inspelningen från $date';
  }

  @override
  String agentSummaryBackfillTranscriptionEvent(Object date) {
    return 'Kör taligenkänning i evenemangets sammanhang för inspelningen från $date';
  }

  @override
  String agentSummaryCheckItem(Object title) {
    return 'Markera: ”$title”';
  }

  @override
  String agentSummaryCreateDocument(String title) {
    return 'Skapa dokumentet ”$title”';
  }

  @override
  String agentSummaryCreateFollowUp(Object title) {
    return 'Skapa uppföljningsuppgift: ”$title”';
  }

  @override
  String agentSummaryCreateFollowUpRelated(Object title, Object relation) {
    return 'Skapa uppföljningsuppgift: ”$title” — $relation';
  }

  @override
  String agentSummaryCreateProject(Object project) {
    return 'Skapa projektet ”$project” och flytta uppgiften dit';
  }

  @override
  String agentSummaryCreateTask(Object title) {
    return 'Skapa uppgift: $title';
  }

  @override
  String agentSummaryDocumentVersion(String title) {
    return 'Ny version av ”$title”';
  }

  @override
  String agentSummaryFollowUpTask(Object title) {
    return 'Uppföljningsuppgift: $title';
  }

  @override
  String agentSummaryGoalRevisionCadence(String value) {
    return 'Ändra frekvensen till $value';
  }

  @override
  String agentSummaryGoalRevisionPeriod(String value) {
    return 'Ändra perioden till $value';
  }

  @override
  String agentSummaryGoalRevisionScope(String value) {
    return 'gäller $value';
  }

  @override
  String agentSummaryGoalRevisionTarget(String value) {
    return 'Ändra målet till $value';
  }

  @override
  String agentSummaryLinkPullRequest(String number, String title) {
    return 'Koppla pull request #$number ”$title”';
  }

  @override
  String agentSummaryMigrateItem(Object title) {
    return 'Flytta till uppföljningsuppgift: ”$title”';
  }

  @override
  String get agentSummaryRecommendNextSteps => 'Rekommendera nästa steg';

  @override
  String agentSummaryRecommendNextStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rekommendera $count nästa steg',
      one: 'Rekommendera 1 nästa steg',
    );
    return '$_temp0';
  }

  @override
  String agentSummaryRestoreItem(Object title) {
    return 'Återställ: ”$title”';
  }

  @override
  String agentSummaryReviseTimeEntryText(Object summary) {
    return 'Revidera texten i tidsposten: ”$summary”';
  }

  @override
  String agentSummarySetDueDate(Object date) {
    return 'Sätt förfallodatumet till $date';
  }

  @override
  String agentSummarySetEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Sätt uppskattningen till $minutes minuter',
      one: 'Sätt uppskattningen till 1 minut',
    );
    return '$_temp0';
  }

  @override
  String agentSummarySetLanguage(Object language) {
    return 'Sätt språket till ”$language”';
  }

  @override
  String agentSummarySetPriority(Object priority) {
    return 'Sätt prioriteten till $priority';
  }

  @override
  String agentSummarySetProject(Object project) {
    return 'Flytta till projektet ”$project”';
  }

  @override
  String agentSummarySetStatus(Object status) {
    return 'Sätt status till $status';
  }

  @override
  String agentSummarySetTitle(Object title) {
    return 'Sätt titeln till ”$title”';
  }

  @override
  String agentSummarySuggestEventTime(String range) {
    return 'Ställ in evenemangets tid till $range';
  }

  @override
  String get agentSummarySuggestFollowUpTask =>
      'Föreslå en uppföljningsuppgift';

  @override
  String get agentSummarySuggestNote => 'Lägg till anteckningen i evenemanget';

  @override
  String agentSummarySuggestPerson(Object name) {
    return '$name var där';
  }

  @override
  String get agentSummarySuggestPersonUnnamed => 'Någon var där';

  @override
  String agentSummaryTimeEntry(Object range, Object summary) {
    return 'Tidspost $range: ”$summary”';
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
    return 'från $start';
  }

  @override
  String agentSummaryTimeRangeUntil(Object end) {
    return 'till $end';
  }

  @override
  String agentSummaryUncheckItem(Object title) {
    return 'Avmarkera: ”$title”';
  }

  @override
  String agentSummaryUpdateItem(Object title) {
    return 'Ändra: ”$title”';
  }

  @override
  String agentSummaryUpdateProjectStatus(Object status) {
    return 'Sätt projektstatus till $status';
  }

  @override
  String get agentSummaryUpdateTimeEntry => 'Uppdatera tidspost';

  @override
  String agentSummaryUpdateTimeEntryRange(Object range) {
    return 'Uppdatera tidspost $range';
  }

  @override
  String agentSummaryUpdateTimeEntryRangeText(Object range, Object summary) {
    return 'Uppdatera tidspost $range: ”$summary”';
  }

  @override
  String get agentTabActivity => 'Aktivitet';

  @override
  String get agentTabConversations => 'Samtal';

  @override
  String get agentTabObservations => 'Observationer';

  @override
  String get agentTabReports => 'Rapporter';

  @override
  String get agentTabStats => 'Statistik';

  @override
  String get agentTemplateAggregateTokenUsageHeading =>
      'Användning av aggregerad token';

  @override
  String get agentTemplateAssignedLabel => 'Mall';

  @override
  String get agentTemplateCreatedSuccess => 'Mall skapad';

  @override
  String get agentTemplateCreateTitle => 'Skapa mall';

  @override
  String get agentTemplateDeleteConfirm =>
      'Radera den här mallen? Detta kan inte göras ogjort.';

  @override
  String get agentTemplateDeleteHasInstances =>
      'Kan inte ta bort: aktiva agenter använder denna mall.';

  @override
  String get agentTemplateDisplayNameLabel => 'Namn';

  @override
  String get agentTemplateEditTitle => 'Redigera mall';

  @override
  String get agentTemplateEvolutionTab => 'Evolution';

  @override
  String get agentTemplateEvolveApprove => 'Godkänn och spara';

  @override
  String get agentTemplateEvolveReject => 'Avvisa';

  @override
  String get agentTemplateGeneralDirectiveHint =>
      'Definiera agentens personlighet, verktyg, mål och interaktionsstil...';

  @override
  String get agentTemplateGeneralDirectiveLabel => 'Allmänna direktivet';

  @override
  String get agentTemplateInstanceBreakdownHeading => 'Uppdelning per instans';

  @override
  String agentTemplateInstanceLastActive(String date) {
    return 'Senast vaken: $date';
  }

  @override
  String get agentTemplateInstanceNeverActive => 'Aldrig väckt';

  @override
  String get agentTemplateInstanceOpenTask => 'Öppna uppgift';

  @override
  String get agentTemplateInstancesEmpty => 'Inga instanser än.';

  @override
  String get agentTemplateInstancesHeading => 'Instanser';

  @override
  String agentTemplateInstanceStarted(String date) {
    return 'Startad den $date';
  }

  @override
  String get agentTemplateKindDayAgent => 'Dagagent';

  @override
  String get agentTemplateKindEventAgent => 'Händelseagent';

  @override
  String get agentTemplateKindImprover => 'Mallförbättrare';

  @override
  String get agentTemplateKindProjectAgent => 'Projektagent';

  @override
  String get agentTemplateKindTaskAgent => 'Task Agent';

  @override
  String get agentTemplateMetricsTotalWakes => 'Totalt antal väckningar';

  @override
  String get agentTemplateNoneAssigned => 'Ingen mall tilldelad';

  @override
  String get agentTemplateNoTemplates =>
      'Inga mallar tillgängliga. Skapa en i Inställningar först.';

  @override
  String get agentTemplateNotFound => 'Mall ej hittad';

  @override
  String get agentTemplateNoVersions => 'Inga versioner';

  @override
  String get agentTemplateReportDirectiveHint =>
      'Definiera rapportstrukturen, nödvändiga avsnitt och formateringsregler...';

  @override
  String get agentTemplateReportDirectiveLabel => 'Rapportdirektivet';

  @override
  String get agentTemplateReportsEmpty => 'Inga rapporter än.';

  @override
  String get agentTemplateReportsTab => 'Rapporter';

  @override
  String get agentTemplateRollbackAction => 'Rulla tillbaka till denna version';

  @override
  String agentTemplateRollbackConfirm(int version) {
    return 'Rulla tillbaka till version $version? Agenten använder den här versionen vid nästa väckning.';
  }

  @override
  String get agentTemplateSaveNewVersion => 'Spara';

  @override
  String get agentTemplateSelectTitle => 'Välj mall';

  @override
  String get agentTemplatesEmptyFiltered => 'Inga mallar matchar dina filter.';

  @override
  String get agentTemplateSettingsTab => 'Inställningar';

  @override
  String get agentTemplatesFilterSectionKind => 'Typ';

  @override
  String get agentTemplatesGroupByKind => 'Typ';

  @override
  String get agentTemplatesGroupNone => 'Alla';

  @override
  String agentTemplatesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mallar',
      one: '1 mall',
    );
    return '$_temp0';
  }

  @override
  String get agentTemplatesSearchPlaceholder => 'Sök mallar...';

  @override
  String get agentTemplateStatsTab => 'Statistik';

  @override
  String get agentTemplateStatusActive => 'Aktiv';

  @override
  String get agentTemplateStatusArchived => 'Arkiverad';

  @override
  String get agentTemplatesTitle => 'Agentmallar';

  @override
  String get agentTemplateSwitchHint =>
      'För att använda en annan mall, förstör denna agent och skapa en ny.';

  @override
  String get agentTemplateVersionHistoryTitle => 'Versionshistorik';

  @override
  String agentTemplateVersionLabel(int version) {
    return 'Version $version';
  }

  @override
  String get agentTemplateVersionSaved => 'Ny version sparad';

  @override
  String get agentThreadReportLabel =>
      'Rapport skapad under den här väckningen';

  @override
  String get agentTokenUsageCachedTokens => 'Cachad';

  @override
  String get agentTokenUsageCacheHitRate => 'Cacheträffar';

  @override
  String get agentTokenUsageEmpty => 'Ingen tokenanvändning registrerad än.';

  @override
  String agentTokenUsageErrorLoading(String error) {
    return 'Misslyckades med att ladda tokenanvändning: $error';
  }

  @override
  String get agentTokenUsageHeading => 'Tokenanvändning';

  @override
  String get agentTokenUsageInputTokens => 'Indata';

  @override
  String get agentTokenUsageModel => 'Modell';

  @override
  String get agentTokenUsageOutputTokens => 'Utdata';

  @override
  String get agentTokenUsageThoughtsTokens => 'Tankar';

  @override
  String get agentTokenUsageTotalTokens => 'Totalt';

  @override
  String get agentTokenUsageWakeCount => 'Väckningar';

  @override
  String get agentUpdateIntervalDaily => 'En gång om dagen';

  @override
  String get agentUpdateIntervalDecrease => 'Uppdatera oftare';

  @override
  String get agentUpdateIntervalHelp =>
      'En ändring i projektet markerar sammanfattningen som inaktuell; en av dina enheter uppdaterar den vid nästa uppdateringstillfälle. Uppdatera nu gör det direkt.';

  @override
  String get agentUpdateIntervalHint =>
      'Inaktuella sammanfattningar uppdateras högst så här ofta';

  @override
  String agentUpdateIntervalHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Med $hours timmars mellanrum',
      one: 'Varje timme',
    );
    return '$_temp0';
  }

  @override
  String get agentUpdateIntervalIncrease => 'Uppdatera mer sällan';

  @override
  String get agentUpdateIntervalLabel => 'Uppdateringsfrekvens';

  @override
  String get agentWakeBudgetDecrease => 'Sänk den dagliga gränsen';

  @override
  String get agentWakeBudgetExhausted =>
      'Gränsen nådd – automatiska uppdateringar fortsätter i morgon';

  @override
  String get agentWakeBudgetHelp =>
      'Automatiska uppdateringar stoppas när gränsen är nådd. Uppdatera nu fungerar fortfarande, upp till dubbla gränsen.';

  @override
  String get agentWakeBudgetIncrease => 'Höj den dagliga gränsen';

  @override
  String get agentWakeBudgetLabel => 'Daglig gräns för väckningar';

  @override
  String agentWakeBudgetUsage(int used, int max) {
    return '$used av $max använda i dag';
  }

  @override
  String agentWakeBudgetValue(int count) {
    return '$count per dag';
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
  String get agentWakeCadenceHourly => 'Högst varje timme';

  @override
  String get agentWakeCadenceLabel => 'Uppdateringsrytm';

  @override
  String get agentWakeCadenceLive => '2 minuter efter en ändring';

  @override
  String get agentWakeCadenceRecordingsOnly => 'Bara efter inspelningar';

  @override
  String get aggregationDailyAvg => 'Dagligt genomsnitt';

  @override
  String get aggregationDailyMax => 'Daglig maxgräns';

  @override
  String get aggregationDailySum => 'Daglig summa';

  @override
  String get aggregationHourlySum => 'Timsumma';

  @override
  String get aggregationNone => 'Råa värden';

  @override
  String get aiAssistantTitle => 'Generera...';

  @override
  String get aiAttributionAgent => 'Agent';

  @override
  String get aiAttributionArtifactOutput => 'Utdata';

  @override
  String get aiAttributionCompletedAt => 'Slutförd';

  @override
  String get aiAttributionCost => 'Kostnad';

  @override
  String get aiAttributionCostUnknown => 'Kostnad okänd';

  @override
  String get aiAttributionCreator => 'Skapad av';

  @override
  String get aiAttributionDiagnostics => 'Diagnostik';

  @override
  String get aiAttributionDuration => 'Varaktighet';

  @override
  String get aiAttributionInteractions => 'Interaktioner';

  @override
  String get aiAttributionLoading => 'Läser in AI-ursprung…';

  @override
  String get aiAttributionNoInteractionDetails =>
      'Det finns inga detaljer om interaktionerna.';

  @override
  String get aiAttributionNotRecorded => 'Ursprung inte registrerat';

  @override
  String get aiAttributionOpenTask => 'Öppna uppgiften';

  @override
  String get aiAttributionProfile => 'Profil';

  @override
  String get aiAttributionRequestEvidence => 'Underlag för begäran';

  @override
  String get aiAttributionResponseEvidence => 'Underlag för svaret';

  @override
  String aiAttributionSecondary(String model, String time, int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount anrop',
      one: '1 anrop',
      zero: 'inga anrop',
    );
    return '$model · $time · $_temp0';
  }

  @override
  String get aiAttributionSkill => 'Färdighet';

  @override
  String get aiAttributionSource => 'Källa';

  @override
  String get aiAttributionStartedAt => 'Startad';

  @override
  String get aiAttributionStatus => 'Status';

  @override
  String get aiAttributionStatusCancelled => 'Avbruten';

  @override
  String get aiAttributionStatusFailed => 'Misslyckades';

  @override
  String get aiAttributionStatusPartial => 'Delvis';

  @override
  String get aiAttributionStatusSucceeded => 'Slutförd';

  @override
  String aiAttributionSummary(String actor, String trigger, String status) {
    return '$actor · $trigger · $status';
  }

  @override
  String get aiAttributionTask => 'Uppgift';

  @override
  String get aiAttributionTitle => 'AI-ursprung';

  @override
  String aiAttributionTokenBreakdown(
    String input,
    String output,
    String cached,
    String reasoning,
  ) {
    return 'Indata: $input · Utdata: $output · Cachat: $cached · Resonemang: $reasoning';
  }

  @override
  String get aiAttributionTokens => 'Tokens';

  @override
  String get aiAttributionTokenUsageUnknown => 'Tokenanvändning okänd';

  @override
  String get aiAttributionTrigger => 'Utlösare';

  @override
  String get aiAttributionTriggerAgent => 'Agent';

  @override
  String get aiAttributionTriggerAutomatic => 'Automatisk';

  @override
  String get aiAttributionTriggerImported => 'Importerad';

  @override
  String get aiAttributionTriggerManual => 'Manuell';

  @override
  String get aiAttributionTriggerScheduled => 'Schemalagd';

  @override
  String get aiAttributionTriggerSynced => 'Från synkronisering';

  @override
  String get aiAttributionUnavailable => 'AI-ursprunget är inte tillgängligt.';

  @override
  String get aiAttributionUnknownCreator => 'Okänd skapare';

  @override
  String get aiAttributionUnknownModel => 'Okänd modell';

  @override
  String get aiAttributionYou => 'Du';

  @override
  String get aiCapabilityChipImageGeneration => 'Bildgenerering';

  @override
  String get aiCapabilityChipImageRecognition => 'Bildigenkänning';

  @override
  String get aiCapabilityChipThinking => 'Tänkande';

  @override
  String get aiCapabilityChipTranscription => 'Transkription';

  @override
  String get aiCardCompanionOpenFullScreen => 'Visa följeslagaren i helskärm';

  @override
  String get aiCardCompanionStageNextOutfit => 'Byt kläder';

  @override
  String get aiCardCompanionStageTitle => 'Följeslagaren i helskärm';

  @override
  String aiCardHistoryToggle(int count) {
    return 'Historik · $count';
  }

  @override
  String get aiCardMenuActionDelete => 'Radera';

  @override
  String get aiCardMenuActionDuplicate => 'Duplicera';

  @override
  String get aiCardMenuActionEdit => 'Redigera';

  @override
  String get aiCardMenuActionReset => 'Återställ standard';

  @override
  String get aiCardMenuTooltip => 'Fler åtgärder';

  @override
  String get aiCardProposalConfirmed => 'Bekräftat';

  @override
  String get aiCardProposalDismissed => 'Avfärdad';

  @override
  String get aiCardProposalKindAdd => 'Lägg till';

  @override
  String get aiCardProposalKindDue => 'Förfaller';

  @override
  String get aiCardProposalKindEstimate => 'Uppskattning';

  @override
  String get aiCardProposalKindLabel => 'Etikett';

  @override
  String get aiCardProposalKindMedia => 'Media';

  @override
  String get aiCardProposalKindNote => 'Anteckning';

  @override
  String get aiCardProposalKindPriority => 'Prioritet';

  @override
  String get aiCardProposalKindRemove => 'Ta bort';

  @override
  String get aiCardProposalKindStatus => 'Status';

  @override
  String get aiCardProposalKindUpdate => 'Uppdatering';

  @override
  String get aiCardReadMore => 'mer';

  @override
  String get aiCardShowLess => 'mindre';

  @override
  String get aiCardStatusChangesHint =>
      'Bekräfta var och en för sig. En klar uppgift försvinner från dina listor med öppna uppgifter.';

  @override
  String get aiCardStatusChangesTitle => 'Statusändringar';

  @override
  String get aiCardTitle => 'AI-sammanfattning';

  @override
  String get aiCardUnmetRequestNoReason =>
      'Mina observationer förklarar vad som gick fel.';

  @override
  String get aiCardUnmetRequestShowObservations => 'Visa observationer';

  @override
  String get aiCardUnmetRequestTitle => 'Jag kunde inte göra det du bad om';

  @override
  String get aiConfigFailedToLoadModelsGeneric =>
      'Misslyckades med att ladda modellerna. Försök igen, tack.';

  @override
  String get aiConfigNoModelsAvailable =>
      'Inga AI-modeller är konfigurerade än. Vänligen lägg till en i inställningarna.';

  @override
  String get aiConfigNoSuitableModelsAvailable =>
      'Inga modeller uppfyller kraven för denna prompt. Vänligen konfigurera modeller som stödjer de nödvändiga funktionerna.';

  @override
  String get aiConfigSelectProviderModalTitle => 'Välj inferensleverantör';

  @override
  String get aiConfigSelectProviderTypeModalTitle => 'Välj leverantörstyp';

  @override
  String get aiConfigUseReasoningFieldLabel => 'Använd resonemang';

  @override
  String aiConsumptionAttributionReference(String id) {
    return 'Ursprung $id';
  }

  @override
  String aiConsumptionCallsLine(int count, int measured) {
    return 'AI-anrop: $count · Påverkan mätt för $measured';
  }

  @override
  String aiConsumptionCostLine(String cost) {
    return 'Kostnad: $cost';
  }

  @override
  String get aiConsumptionDurationLessThanMinute => 'Mindre än 1 min';

  @override
  String aiConsumptionDurationLine(String duration) {
    return 'Beräkningstid: $duration';
  }

  @override
  String aiConsumptionImpactLine(String energy, String carbon, String water) {
    return 'Påverkan: $energy · $carbon CO₂e · $water vatten';
  }

  @override
  String aiConsumptionLedgerCap(int limit) {
    return 'Visar de senaste $limit-anropen under denna period';
  }

  @override
  String get aiConsumptionLedgerTitle => 'Senaste samtal';

  @override
  String get aiConsumptionMetricsNotReported => 'Ej rapporterad';

  @override
  String aiConsumptionTokensLabel(String tokens) {
    return '$tokens tokens';
  }

  @override
  String aiConsumptionTokensLine(String input, String output) {
    return 'Tokens: $input i · $output ut';
  }

  @override
  String get aiConsumptionTypeAgentTurn => 'Agentens omgång';

  @override
  String get aiConsumptionTypeAudioSummary => 'Sammanfattning';

  @override
  String get aiConsumptionTypeAudioTranscription => 'Transkription';

  @override
  String get aiConsumptionTypeEmbeddingIndexing => 'Indexering av inbäddningar';

  @override
  String get aiConsumptionTypeImageAnalysis => 'Bildanalys';

  @override
  String get aiConsumptionTypeImageGeneration => 'Bildgenerering';

  @override
  String get aiConsumptionTypePromptGeneration => 'Promptgenerering';

  @override
  String get aiConsumptionTypeTextGeneration => 'Textgenerering';

  @override
  String aiConsumptionWorkGroup(int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount anrop',
      one: '1 anrop',
    );
    return 'AI-arbete · $_temp0';
  }

  @override
  String aiDeleteToastCascadeDescription(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Tog även bort $count modeller: $names',
      one: 'Tog också bort 1 modell: $names',
    );
    return '$_temp0';
  }

  @override
  String aiDeleteToastErrorTitle(String name) {
    return 'Kunde inte radera $name';
  }

  @override
  String get aiDeleteToastModelTitle => 'Modell borttagen';

  @override
  String get aiDeleteToastProfileTitle => 'Profil borttagen';

  @override
  String get aiDeleteToastPromptTitle => 'Prompt borttagen';

  @override
  String get aiDeleteToastProviderTitle => 'Leverantör borttagen';

  @override
  String get aiDeleteToastSkillTitle => 'Färdighet borttagen';

  @override
  String get aiDeleteToastUndoAction => 'Ångra';

  @override
  String get aiFormCancel => 'Avbryt';

  @override
  String get aiFormFixErrors => 'Vänligen rätta fel innan du sparar';

  @override
  String get aiFormNoChanges => 'Inga osparade ändringar';

  @override
  String get aiImageAnalysisPickerDefaultBadge => 'Standard';

  @override
  String get aiImageAnalysisPickerTitle => 'Välj en bildanalysmodell';

  @override
  String get aiImageGenerationPickerTitle => 'Välj en bildgenereringsmodell';

  @override
  String get aiImpactBreakdownBoth => 'Båda';

  @override
  String get aiImpactBreakdownCategory => 'Efter kategori';

  @override
  String get aiImpactBreakdownModel => 'Efter modell';

  @override
  String get aiImpactCategoryTitle => 'Kategoriuppdelning';

  @override
  String get aiImpactChartHint =>
      'Tryck på en stapel för att avgränsa samtal · Tappa en serie för att isolera';

  @override
  String get aiImpactChartShareCaption => 'Sammansättning över tid';

  @override
  String get aiImpactChartShareSegment => 'Dela';

  @override
  String aiImpactChartTitle(String metric) {
    return '$metric efter kategori';
  }

  @override
  String aiImpactChartTitleModel(String metric) {
    return '$metric efter modell';
  }

  @override
  String get aiImpactCoverageNote =>
      'Energi, CO₂e och kostnad mäts endast för molnmodeller.';

  @override
  String get aiImpactEmptyBody =>
      'AI-samtal från dina uppgifter och agenter dyker upp här.';

  @override
  String get aiImpactEmptyTitle => 'Ingen AI-användning inom detta område';

  @override
  String get aiImpactKpiCarbon => 'CO₂E';

  @override
  String get aiImpactKpiCost => 'KOSTNAD';

  @override
  String aiImpactKpiDeltaBaseline(String period) {
    return 'vs $period';
  }

  @override
  String get aiImpactKpiEnergy => 'ENERGI';

  @override
  String get aiImpactKpiRequests => 'FÖRFRÅGNINGAR';

  @override
  String get aiImpactKpiTokens => 'TOKENS';

  @override
  String get aiImpactLedgerClearFilter => 'Visa allt';

  @override
  String get aiImpactLoadError => 'Kunde inte ladda AI-påverkandata';

  @override
  String get aiImpactLocationColumn => 'LÄGE';

  @override
  String get aiImpactLocationTitle => 'Påverkan per plats';

  @override
  String get aiImpactLocationUnknown => 'Okänt';

  @override
  String get aiImpactMetricCarbon => 'CO₂e';

  @override
  String get aiImpactMetricCost => 'Kostnad';

  @override
  String get aiImpactMetricEnergy => 'Energi';

  @override
  String get aiImpactMetricRequests => 'Förfrågningar';

  @override
  String get aiImpactMetricTokens => 'Tokens';

  @override
  String aiImpactModelCallsLabel(String count) {
    return '$count anrop';
  }

  @override
  String get aiImpactModelColumn => 'MODELL';

  @override
  String get aiImpactModelCostHeavy => 'Kostnadstungt';

  @override
  String get aiImpactModelCoverageNote =>
      'Lokala modeller är uteslutna från detta diagram.';

  @override
  String get aiImpactModelOther => 'Andra modeller';

  @override
  String aiImpactModelRatePerMillion(String cost) {
    return '$cost/1M tok';
  }

  @override
  String get aiImpactModelTitle => 'Modelluppdelning';

  @override
  String get aiImpactModelUnknown => 'Okänd modell';

  @override
  String get aiImpactRenewableColumn => 'FÖRNYBART';

  @override
  String get aiImpactTitle => 'AI-påverkan';

  @override
  String get aiInferenceErrorAuthenticationTitle =>
      'Autentisering misslyckades';

  @override
  String get aiInferenceErrorConnectionFailedTitle =>
      'Anslutningen misslyckades';

  @override
  String get aiInferenceErrorInvalidRequestTitle => 'Ogiltig begäran';

  @override
  String get aiInferenceErrorOutOfCreditSuggestion =>
      'Fyll på krediten på ditt konto hos leverantören, eller välj en modell från en annan leverantör i Inställningar.';

  @override
  String get aiInferenceErrorOutOfCreditTitle => 'Slut på kredit';

  @override
  String get aiInferenceErrorRateLimitTitle => 'Hastighetsgräns överskriden';

  @override
  String get aiInferenceErrorRetryButton => 'Försök igen';

  @override
  String get aiInferenceErrorServerTitle => 'Serverfel';

  @override
  String get aiInferenceErrorSuggestionsTitle => 'Förslag:';

  @override
  String get aiInferenceErrorTimeoutTitle => 'Begäran löper ut';

  @override
  String get aiInferenceErrorUnknownTitle => 'Fel';

  @override
  String get aiInternalsTitle => 'Agentdetaljer';

  @override
  String get aiModelCardDeleteTooltip => 'Radera modell';

  @override
  String get aiModelPickerByProviderLabel => 'Välj en leverantör';

  @override
  String get aiModelPickerCurrentDefaultLabel => 'Nuvarande standard';

  @override
  String aiModelPickerProviderModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modeller',
      one: '1 modell',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchBannerCta => 'Visa modeller';

  @override
  String aiModelWatchBannerHeadline(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$provider har $count nya modeller',
      one: '$provider har en ny modell',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerMoreModels(int count, String models) {
    return '$models och $count till';
  }

  @override
  String aiModelWatchBannerSemanticLabel(String providerName) {
    return 'Banner om nya modeller hos $providerName';
  }

  @override
  String get aiModelWatchMarkSeenButton => 'Markera som sedda';

  @override
  String get aiModelWatchNewBadge => 'Ny';

  @override
  String aiModelWatchNewModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nya modeller',
      one: '1 ny modell',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchToggleSubtitle =>
      'Lotti tittar i den här leverantörens modellista med några timmars mellanrum och säger till när det dyker upp en modell som inte fanns där förut.';

  @override
  String get aiModelWatchToggleTitle => 'Säg till om nya modeller';

  @override
  String get aiOllamaInstallButton => 'Installera';

  @override
  String get aiOllamaInstallCommandHint =>
      'Kör det här kommandot i terminalen för att installera den:';

  @override
  String get aiOllamaInstallDiskFull =>
      'Disken är full. Frigör lite utrymme och försök igen.';

  @override
  String aiOllamaInstallFailed(String error) {
    return 'Installationen misslyckades: $error';
  }

  @override
  String get aiOllamaInstallGeneric =>
      'Något gick fel. Kontrollera din Ollama-installation och försök igen.';

  @override
  String get aiOllamaInstalling => 'Installerar modellen…';

  @override
  String get aiOllamaInstallModelNotFound =>
      'Modellen hittades inte i Ollama-biblioteket.';

  @override
  String get aiOllamaInstallQuestion => 'Installera den nu från Lotti?';

  @override
  String get aiOllamaInstallServerUnreachable =>
      'Ollama-servern går inte att nå. Körs den?';

  @override
  String aiOllamaInstallStartFailed(int status) {
    return 'Ollama kunde inte starta nedladdningen (HTTP $status).';
  }

  @override
  String get aiOllamaInstallTimedOut =>
      'Nedladdningen tog för lång tid. Kontrollera anslutningen och försök igen.';

  @override
  String aiOllamaModelInstalledSuccessfully(String modelName) {
    return 'Modell \"$modelName\" installerades framgångsrikt!';
  }

  @override
  String aiOllamaModelNotInstalledMessage(String model) {
    return 'Modellen \"$model\" är inte installerad.';
  }

  @override
  String get aiOllamaModelNotInstalledTitle => 'Modellen är inte installerad';

  @override
  String get aiOllamaProviderMissing =>
      'Ingen Ollama-leverantör är konfigurerad. Lägg till en i inställningarna.';

  @override
  String get aiPickProviderBadgeDesktopOnly => 'ENDAST SKRIVBORD';

  @override
  String get aiPickProviderBadgeNew => 'NYTT';

  @override
  String get aiPickProviderBadgeRecommended => 'REKOMMENDERAT';

  @override
  String get aiPickProviderContinueButton => 'Fortsätt';

  @override
  String get aiPickProviderDontShowAgainButton => 'Visa inte igen';

  @override
  String get aiPickProviderFooterHint =>
      'Du kan lägga till fler vårdgivare senare i Settings → AI. Din API-nyckel lagras lokalt.';

  @override
  String get aiPickProviderModalTitle => 'Ställ in AI-funktioner';

  @override
  String get aiPickProviderSubtitle =>
      'Välj en leverantör för att komma igång. Vi sätter automatiskt upp modeller och en startprofil.';

  @override
  String get aiProfileCardInUseBadge => 'Används';

  @override
  String get aiProfileModelPickerSearchHint => 'Sök modeller...';

  @override
  String get aiProfileSlotModelMissing => 'Saknas';

  @override
  String get aiProviderAlibabaName => 'Alibaba Cloud (Qwen)';

  @override
  String get aiProviderAnthropicName => 'Anthropic Claude';

  @override
  String get aiProviderCardDraftBadge => 'DRAFT';

  @override
  String get aiProviderCardFixButton => 'Åtgärda';

  @override
  String aiProviderCardModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modeller',
      one: '1 modell',
    );
    return '$_temp0';
  }

  @override
  String aiProviderCardModelCountWithLastUsed(int count, String lastUsed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modeller · Senast använd $lastUsed',
      one: '1 modell · Senast använd $lastUsed',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardOllamaHint => 'Se till att Ollama är igång';

  @override
  String aiProviderCardStatusConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ansluten · $count modeller',
      one: 'Ansluten · 1 modell',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardStatusConnectedShort => 'Ansluten';

  @override
  String get aiProviderCardStatusInvalidKey => 'Ogiltig nyckel';

  @override
  String get aiProviderCardStatusOffline =>
      'Offline · Se till att Ollama är igång';

  @override
  String get aiProviderCardStatusOfflineShort => 'Offline';

  @override
  String get aiProviderConnectBackToProviders => 'Tillbaka till leverantörer';

  @override
  String get aiProviderConnectBreadcrumbAdd => 'Lägg till leverantör';

  @override
  String get aiProviderConnectFieldBaseUrlHint =>
      'Lämna tomt för att använda den officiella slutpunkten';

  @override
  String get aiProviderConnectFieldBaseUrlLabelOptional => 'Bas-URL (valfritt)';

  @override
  String get aiProviderConnectFieldBaseUrlPlaceholder =>
      'https://api.example.com';

  @override
  String get aiProviderConnectFieldDisplayNameHint =>
      'Visas i din leverantörslista';

  @override
  String get aiProviderConnectionCheckingLabel =>
      'Kryssar i nyckeln, listar tillgängliga modeller...';

  @override
  String aiProviderConnectionFailedBadResponseDetail(String type) {
    return 'Oväntad responsform: $type';
  }

  @override
  String aiProviderConnectionFailedHttpDetail(int status, String message) {
    return 'HTTP $status · $message';
  }

  @override
  String get aiProviderConnectionFailedInvalidBaseUrlDetail =>
      'Bas-URL:en måste inkludera http(s)-schema och värd (t.ex. https://api.example.com)';

  @override
  String aiProviderConnectionFailedNetworkDetail(String message) {
    return '$message';
  }

  @override
  String get aiProviderConnectionFailedTimeoutDetail => 'Begäran avslutad';

  @override
  String aiProviderConnectionFailedTitle(String providerName) {
    return 'Kunde inte nå $providerName. Kolla nyckeln eller ditt nätverk.';
  }

  @override
  String get aiProviderConnectionRetestButton => 'Testa igen';

  @override
  String get aiProviderConnectionRetryButton => 'Försök igen';

  @override
  String aiProviderConnectionVerifiedSubtitle(int count, int ms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modeller tillgängliga på ditt konto · svarade i ${ms}ms',
      one: '1 modell tillgänglig på ditt konto · Svarade i ${ms}ms',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderConnectionVerifiedTitle => 'Anslutning verifierad';

  @override
  String aiProviderConnectKeyHelperLink(String url) {
    return 'Skaffa en nyckel på $url';
  }

  @override
  String get aiProviderConnectKeyHiddenLabel => 'Dold';

  @override
  String get aiProviderConnectKeyPrivacyHint =>
      'Din API-nyckel lämnar aldrig din enhet.';

  @override
  String aiProviderConnectPageTitle(String providerName) {
    return 'Koppla $providerName';
  }

  @override
  String get aiProviderConnectSaveAndContinue => 'Spara & Fortsätt';

  @override
  String get aiProviderConnectSaveAsDraft => 'Spara som utkast';

  @override
  String get aiProviderConnectSavedAsDraftToast => 'Sparad som utkast';

  @override
  String get aiProviderConnectStepChoose => 'Välj leverantör';

  @override
  String get aiProviderConnectStepConnect => 'Koppla upp';

  @override
  String get aiProviderConnectStepReview => 'Granska';

  @override
  String get aiProviderDetailAddModelButton => 'Lägg till modell';

  @override
  String get aiProviderDetailApiKeyLabel => 'API-nyckel';

  @override
  String get aiProviderDetailBackTooltip => 'Tillbaka';

  @override
  String get aiProviderDetailBaseUrlLabel => 'Bas-URL';

  @override
  String get aiProviderDetailConnectionTitle => 'Anslutning';

  @override
  String get aiProviderDetailDangerZoneTitle => 'Farozon';

  @override
  String get aiProviderDetailDisplayNameLabel => 'Visningsnamn';

  @override
  String get aiProviderDetailEditButton => 'Redigera';

  @override
  String get aiProviderDetailEditTooltip => 'Redigeringsleverantör';

  @override
  String get aiProviderDetailLoadError =>
      'Kunde inte ladda denna leverantör. Försök igen från AI-inställningslistan.';

  @override
  String get aiProviderDetailMissingMessage =>
      'Denna leverantör finns inte längre tillgänglig.';

  @override
  String aiProviderDetailModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modeller · $count',
      one: 'Modeller · 1',
      zero: 'Modeller',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderDetailNoModelsMessage =>
      'Inga modeller än. Lägg till en för att börja använda denna leverantör.';

  @override
  String get aiProviderDetailPageTitle => 'Leverantörsdetaljer';

  @override
  String get aiProviderDetailProfilesUsingTitle =>
      'Profiler som använder den här leverantören';

  @override
  String get aiProviderDetailRemoveButton => 'Ta bort leverantör';

  @override
  String get aiProviderDetailRemoveDescription =>
      'Tar bort leverantören och alla modeller som är beroende av den. Detta kan inte göras ogjort.';

  @override
  String get aiProviderDetailRemoveTitle => 'Ta bort denna leverantör';

  @override
  String get aiProviderDetailValueUnset => 'Inte inställt';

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
  String get aiProviderSherpaName => 'sherpa-onnx (på enheten)';

  @override
  String get aiProviderTaglineAlibaba =>
      'Qwen-modeller · Multimodal · Lång kontext';

  @override
  String get aiProviderTaglineAnthropic => 'Familjen Claude · Lång kontext';

  @override
  String get aiProviderTaglineElevenLabs => 'Naturliga röster för uppläsning';

  @override
  String get aiProviderTaglineGemini => 'Multimodal · Ljudtranskription';

  @override
  String get aiProviderTaglineMelious =>
      'EU-värd · Dynamisk katalog · Eco-ruttning';

  @override
  String get aiProviderTaglineOllama => 'Körs lokalt · inga molnsamtal';

  @override
  String get aiProviderTaglineOmlx => 'Lokal MLX-inferens · OpenAI-kompatibel';

  @override
  String get aiProviderTaglineOpenAi => 'GPT-familjen · Vision + resonemang';

  @override
  String get aiProviderTinyAsrName => 'TinyASR (på enheten)';

  @override
  String get aiProviderUnknownName => 'AI-leverantör';

  @override
  String get aiProviderVoxtralName => 'Voxtral (lokal)';

  @override
  String get aiProviderWhisperName => 'Whisper (lokal)';

  @override
  String get aiResponseDeleteCancel => 'Avbryt';

  @override
  String get aiResponseDeleteConfirm => 'Radera';

  @override
  String get aiResponseDeleteError =>
      'Misslyckades med att ta bort AI-svaret. Försök igen, tack.';

  @override
  String get aiResponseDeleteTitle => 'Ta bort AI-svar';

  @override
  String get aiResponseDeleteWarning =>
      'Är du säker på att du vill ta bort detta AI-svar? Detta kan inte göras ogjort.';

  @override
  String get aiResponseShowLess => 'Visa mindre';

  @override
  String get aiResponseShowMore => 'Visa mer';

  @override
  String get aiRunningActivityOpenProgress => 'Visa AI-framsteg';

  @override
  String get aiRunningAnalyzingImage => 'Analyserar bild';

  @override
  String get aiRunningGeneratingImage => 'Genererar bild';

  @override
  String get aiRunningSummarizingRecording => 'Sammanfattar inspelning';

  @override
  String get aiRunningTranscribingAudio => 'Transkriberar ljud';

  @override
  String get aiRunningWorking => 'AI arbetar';

  @override
  String get aiRunningWritingPrompt => 'Skriver en prompt';

  @override
  String get aiSettingsAddedLabel => 'Tillagd';

  @override
  String get aiSettingsAddModelButton => 'Lägg till modell';

  @override
  String get aiSettingsAddModelErrorDescription =>
      'Något gick fel när jag lade till modellen. Försök igen, tack.';

  @override
  String get aiSettingsAddModelErrorTitle => 'Kunde inte lägga till modellen';

  @override
  String get aiSettingsAddModelTooltip =>
      'Lägg till denna modell i din leverantör';

  @override
  String get aiSettingsAddProfileButton => 'Lägg till profil';

  @override
  String get aiSettingsAddProviderButton => 'Lägg till leverantör';

  @override
  String get aiSettingsAddSkillButton => 'Lägg till skrivfärdighet';

  @override
  String get aiSettingsAgentWakeConcurrencyDescription =>
      'Välj hur många olika agenter som kan köra inferens samtidigt. Högre värden svarar snabbare men använder mer kapacitet för leverantörer och enheter.';

  @override
  String get aiSettingsAgentWakeConcurrencyLabel => 'Samtidiga agentväckningar';

  @override
  String get aiSettingsClearAllFiltersTooltip => 'Rensa alla filter';

  @override
  String get aiSettingsClearFiltersButton => 'Rensa';

  @override
  String get aiSettingsCounterModels => 'Modeller';

  @override
  String get aiSettingsCounterProfiles => 'Profiler';

  @override
  String get aiSettingsCounterProviders => 'Leverantörer';

  @override
  String get aiSettingsDefaultProfileDescription =>
      'Reservprofil för agenter utan en konfigurerad modell på den här enheten.';

  @override
  String get aiSettingsDefaultWakeCadenceDescription =>
      'Hur ofta uppgiftsassistenter uppdaterar sig själva när varken uppgiften eller dess kategori anger det. ”Högst varje timme” uppdaterar ändå direkt efter en inspelning, en stoppad timer eller en uppgift som markerats som klar, och inom en minut efter en bild.';

  @override
  String get aiSettingsEmptyDescription =>
      'Lägg till en för att låsa upp transkription, bildigenkänning, bildgenerering och semantisk sökning.';

  @override
  String get aiSettingsEmptyTitle => 'Inga leverantörer än';

  @override
  String aiSettingsFilterByCapabilityTooltip(String capability) {
    return 'Filtrera efter $capability-funktion';
  }

  @override
  String aiSettingsFilterByProviderTooltip(String provider) {
    return 'Filtrera efter $provider';
  }

  @override
  String get aiSettingsFilterByReasoningTooltip =>
      'Filtrera efter resonemangsförmåga';

  @override
  String get aiSettingsFtueBannerDescription =>
      'Det tar ungefär en minut. Lotti kommer att sätta upp modeller och en startprofil åt dig.';

  @override
  String get aiSettingsFtueBannerStartButton => 'Starta konfiguration';

  @override
  String get aiSettingsFtueBannerTitle => 'Lägg till din första AI-leverantör';

  @override
  String get aiSettingsModalityAudio => 'Ljud';

  @override
  String get aiSettingsModalityText => 'Text';

  @override
  String get aiSettingsModalityVision => 'Vision';

  @override
  String get aiSettingsNoDefaultProfile => 'Ingen standardprofil';

  @override
  String get aiSettingsNoModelsConfigured => 'Inga AI-modeller konfigurerade';

  @override
  String get aiSettingsNoProvidersConfigured =>
      'Inga AI-leverantörer konfigurerade';

  @override
  String get aiSettingsPageLead =>
      'Konfigurera AI-leverantörer, modellerna Lotti kan kalla och inferensprofilerna som avgör vilken modell som hanterar vilken uppgift.';

  @override
  String get aiSettingsPageTitle => 'AI-inställningar';

  @override
  String get aiSettingsReasoningLabel => 'Resonemang';

  @override
  String get aiSettingsRemoveModelTooltip =>
      'Ta bort denna modell från din leverantör';

  @override
  String get aiSettingsSearchHint => 'Sök i AI-inställningar';

  @override
  String get aiSettingsSearchHintShort => 'Sökning';

  @override
  String get aiSettingsTabModels => 'Modeller';

  @override
  String get aiSettingsTabProfiles => 'Profiler';

  @override
  String get aiSettingsTabProviders => 'Leverantörer';

  @override
  String get aiSettingsTabSkills => 'Skrivfärdigheter';

  @override
  String get aiSetupPreviewAcceptButton => 'Acceptera och avsluta';

  @override
  String get aiSetupPreviewAlreadyAddedSectionLabel => 'Redan tillagd';

  @override
  String aiSetupPreviewCategoryFooter(String categoryName) {
    return 'Sätt upp en testkategori $categoryName för att testa det.';
  }

  @override
  String aiSetupPreviewConnectedHeader(String providerName) {
    return '$providerName ansluten';
  }

  @override
  String get aiSetupPreviewCustomizeButton => 'Anpassa';

  @override
  String get aiSetupPreviewLead =>
      'Gå igenom vad Lotti kommer att lägga till. Avmarkera allt du inte vill ha; Du kan alltid sätta upp det senare för hand.';

  @override
  String get aiSetupPreviewLiveBadge => 'Live';

  @override
  String aiSetupPreviewModalTitle(String providerName) {
    return '$providerName uppsättning';
  }

  @override
  String get aiSetupPreviewModelsSectionLabel => 'Modeller';

  @override
  String get aiSetupPreviewProfileSectionLabel => 'Inferensprofil';

  @override
  String get aiSetupPreviewProfileSetActiveBadge => 'Aktivera';

  @override
  String aiSetupResultBulletCategoryCreated(String categoryName) {
    return 'Sätt upp en testkategori $categoryName för att testa det';
  }

  @override
  String aiSetupResultBulletCategoryReused(String categoryName) {
    return 'Återanvända befintlig testkategori $categoryName';
  }

  @override
  String aiSetupResultBulletModels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Konfigurerade $count modeller',
      one: 'Konfigurerad 1 modell',
    );
    return '$_temp0';
  }

  @override
  String aiSetupResultBulletProfile(String profileName) {
    return 'Skapad inferensprofil $profileName';
  }

  @override
  String aiSetupResultErrorsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problem',
      one: '1 problem',
    );
    return '$_temp0 under installationen';
  }

  @override
  String aiSetupResultHeader(String providerName) {
    return '$providerName är sammankopplad';
  }

  @override
  String aiSetupResultKnownModelsMissing(String providerName) {
    return 'Misslyckades med att hitta nödvändiga $providerName modellkonfigurationer';
  }

  @override
  String get aiSetupResultLead =>
      'Vi ordnar allt åt dig. AI-funktioner är redo att användas i din journal.';

  @override
  String aiSetupResultModalTitle(String providerName) {
    return '$providerName redo';
  }

  @override
  String get aiSetupResultStartUsingButton => 'Börja använda AI';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Skapar optimerade modeller, promptar och en testkategori';

  @override
  String aiSetupWizardDescription(String providerName) {
    return 'Ställ in eller uppdatera modeller, promptar och testkategori för $providerName';
  }

  @override
  String get aiSetupWizardRunButton => 'Kör konfiguration';

  @override
  String get aiSetupWizardRunLabel => 'Kör installationsguiden';

  @override
  String get aiSetupWizardRunningButton => 'Körs…';

  @override
  String get aiSetupWizardSafeToRunMultiple =>
      'Säkert att köra flera gånger – befintliga föremål kommer att behållas';

  @override
  String get aiSetupWizardTitle => 'AI-installationsguide';

  @override
  String get aiSkillNoProfileConfigured =>
      'Ingen AI-profil är uppsatt för den här posten, så inget kunde köras.';

  @override
  String get aiSummaryLoadFailed => 'Uppgiftens agent kunde inte läsas in';

  @override
  String get aiSummaryPlayTooltip => 'Spelsammanfattning';

  @override
  String get aiSummaryPreparingTooltip => 'Förberedelse av ljud';

  @override
  String get aiSummaryRetry => 'Försök igen';

  @override
  String get aiSummarySpeakTooltip => 'Läs sammanfattningen högt lokalt';

  @override
  String get aiSummaryStopTooltip => 'Stopp';

  @override
  String get aiSummaryThinkingLabel => 'Tänker...';

  @override
  String get aiSummaryTtsUnavailable => 'Text-till-tal är inte tillgängligt';

  @override
  String get aiTaskSummaryTitle => 'AI-uppgiftssammanfattning';

  @override
  String get aiTranscriptionNoModelConfigured =>
      'Ingen tal-till-text-modell är uppsatt än, så den här inspelningen kunde inte transkriberas. Lägg till en under AI-inställningar och tryck sedan på Försök igen.';

  @override
  String get aiTranscriptionPickerDefaultBadge => 'Standard';

  @override
  String get aiTranscriptionPickerTitle => 'Välj en transkriptionsmodell';

  @override
  String get apiKeyAddPageTitle => 'Lägg till leverantör';

  @override
  String get apiKeyAuthenticationDescription => 'Säkra din API-anslutning';

  @override
  String get apiKeyAuthenticationTitle => 'Autentisering';

  @override
  String get apiKeyAvailableModelsDescription =>
      'Snabbtillägg av förkonfigurerade modeller för denna leverantör';

  @override
  String get apiKeyAvailableModelsTitle => 'Tillgängliga modeller';

  @override
  String get apiKeyBaseUrlLabel => 'Bas-URL';

  @override
  String get apiKeyDisplayNameHint => 'Ange ett vänligt namn';

  @override
  String get apiKeyDisplayNameLabel => 'Visningsnamn';

  @override
  String get apiKeyDynamicModelsDescription =>
      'Sök i denna leverantörs katalog för levande modeller och lägg till vilken modell som helst';

  @override
  String get apiKeyEditGoBackButton => 'Gå tillbaka';

  @override
  String get apiKeyEditLoadError =>
      'Misslyckades med att ladda API-nyckelkonfiguration';

  @override
  String get apiKeyEditLoadErrorRetry => 'Försök igen eller kontakta supporten';

  @override
  String get apiKeyEditPageTitle => 'Redigera leverantör';

  @override
  String get apiKeyHideTooltip => 'Dölj API-nyckel';

  @override
  String get apiKeyInputHint => 'Ange din API-nyckel';

  @override
  String get apiKeyInputLabel => 'API-nyckel';

  @override
  String apiKeyKnownModelInputLabel(String modalities) {
    return 'I: $modalities';
  }

  @override
  String apiKeyKnownModelOutputLabel(String modalities) {
    return 'Ut: $modalities';
  }

  @override
  String get apiKeyProviderConfigDescription =>
      'Konfigurera dina inställningar för AI-inferensleverantör';

  @override
  String get apiKeyProviderConfigTitle => 'Leverantörskonfiguration';

  @override
  String get apiKeyProviderTypeHint => 'Välj en leverantörstyp';

  @override
  String get apiKeyProviderTypeLabel => 'Leverantörstyp';

  @override
  String get apiKeyShowTooltip => 'Visa API-nyckel';

  @override
  String get appClosingMessage => 'Sparar allt. Vänta ett ögonblick.';

  @override
  String get appClosingTitle => 'Stänger Lotti…';

  @override
  String get audioPlayerPause => 'Pausa ljud';

  @override
  String get audioPlayerPlay => 'Spela upp ljud';

  @override
  String audioPlayerPosition(String current, String total) {
    return '$current av $total';
  }

  @override
  String get audioPlayerSeekHint =>
      'Svep uppåt eller nedåt för att söka; tryck eller dra för att spola.';

  @override
  String audioPlayerSpeed(String speed) {
    return 'Uppspelningshastighet, $speed';
  }

  @override
  String get audioPlayerTimeline => 'Ljudtidslinje';

  @override
  String get audioPlayerWaveform => 'Ljudvågform';

  @override
  String get audioRecordingDiscardDialogBody =>
      'Denna inspelning kommer att raderas. Ingen ljudinmatning, transkription eller uppgiftssammanfattning kommer att skapas.';

  @override
  String get audioRecordingDiscardDialogCancel => 'Fortsätt spela in';

  @override
  String get audioRecordingDiscardDialogConfirm => 'Kasta bort';

  @override
  String get audioRecordingDiscardDialogTitle => 'Släng inspelningen?';

  @override
  String get audioRecordingLive => 'Inspelning pågår';

  @override
  String get audioRecordingPause => 'Pausa';

  @override
  String get audioRecordingResume => 'Återuppta';

  @override
  String get audioRecordings => 'Ljudinspelningar';

  @override
  String get audioRecordingStop => 'Stoppa';

  @override
  String get avatarCropHint => 'Dra för att flytta · nyp för att zooma';

  @override
  String get avatarCropPreviewLabel => 'Så här ser det ut i listan';

  @override
  String get avatarCropTitle => 'Välj ansiktet';

  @override
  String get avatarCropUse => 'Använd foto';

  @override
  String backfillAdvancedRecoveryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count handlingar',
      one: '1 åtgärd',
    );
    return '$_temp0';
  }

  @override
  String get backfillAdvancedRecoveryTitle => 'Avancerad återhämtning';

  @override
  String get backfillAskPeersConfirmAccept => 'Fråga kollegor';

  @override
  String backfillAskPeersConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Detta vänder alla $count olösbara sekvensloggposter tillbaka till att saknas, så att den normala backfill-sweepen frågar peers igen. Jämliker som fortfarande har nyttolasten kommer att svara; Verkligt oåterkalleliga inträden kommer att pensioneras igen efter sju dagars amnestifönster. ',
      one: 'Detta vänder tillbaka en olösbar sekvensloggpost till att saknas, så den normala backfill-svepningen frågar om peers. Jämliker som fortfarande har nyttolasten kommer att svara; Verkligt oåterkalleliga inträden kommer att pensioneras igen efter sju dagars amnestifönster. ',
    );
    return '$_temp0';
  }

  @override
  String get backfillAskPeersConfirmTitle =>
      'Fråga kollegor igen om olösbara poster?';

  @override
  String get backfillAskPeersDescription =>
      'Vänd tillbaka varje olösbar sekvensloggpost till saknad och låt den vanliga backfill-sweepen återfråga peers.';

  @override
  String get backfillAskPeersProcessing => 'Återöppnande...';

  @override
  String get backfillAskPeersTitle => 'Fråga peers om olösbar';

  @override
  String backfillAskPeersTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Be peers om $count poster',
      one: 'Be peers om 1 post',
    );
    return '$_temp0';
  }

  @override
  String get backfillCatchUpDescription =>
      'Hämta nyligen saknade poster från kollegor just nu.';

  @override
  String get backfillClocksDescription =>
      'Ge inställningsdefinitioner (kategorier, etiketter, vanor, instrumentpaneler, mätvärden och ordlisteord), länkar mellan poster, agententiteter och agentlänkar som sparades utan vektorklocka en sådan, så att dina andra enheter kan ordna och ta emot dem. Det räcker att köra det på en enhet.';

  @override
  String get backfillClocksFailed =>
      'Det gick inte att reparera vektorklockorna';

  @override
  String get backfillClocksTitle => 'Vektorklockor';

  @override
  String get backfillClocksTrigger => 'Reparera vektorklockor';

  @override
  String backfillDevicesMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enhets-ID:n ',
      one: '1 enhets-ID',
    );
    return '$_temp0';
  }

  @override
  String get backfillManualDescription =>
      'Begär alla saknade poster oavsett ålder. Använd detta för att återställa äldre synkroniseringsluckor.';

  @override
  String get backfillManualProcessing => 'Bearbetar...';

  @override
  String get backfillManualTitle => 'Manuell fyllning';

  @override
  String get backfillManualTrigger => 'Begär saknade poster';

  @override
  String get backfillRecordsAgentEntities => 'Agententiteter';

  @override
  String get backfillRecordsAgentLinks => 'Agentlänkar';

  @override
  String get backfillRecordsAiConfigs => 'AI-inställningar';

  @override
  String get backfillRecordsConsumptionEvents => 'AI-användningshändelser';

  @override
  String get backfillRecordsDefinitions => 'Inställningsdefinitioner';

  @override
  String get backfillRecordsEmbeddingVectors => 'Inbäddningar';

  @override
  String get backfillRecordsEmbeddingVectorsHeld => 'Väntande inbäddningar';

  @override
  String get backfillRecordsEntryLinks => 'Länkar mellan poster';

  @override
  String get backfillRecordsHint =>
      'Raderade ingår. Synkroniserade enheter visar samma siffror här; spårade räknare kan skilja sig mellan dem.';

  @override
  String get backfillRecordsJournal => 'Journalposter';

  @override
  String get backfillRecordsNotifications => 'Aviseringar';

  @override
  String get backfillRecordsTitle => 'Poster på den här enheten';

  @override
  String get backfillReRequestDescription =>
      'Begär om bidrag som efterfrågats men aldrig mottagits. Använd detta när svaren fastnar.';

  @override
  String get backfillReRequestProcessing => 'Begär igen...';

  @override
  String get backfillReRequestTitle => 'Ny begäran pågår';

  @override
  String get backfillReRequestTrigger => 'Begär på nytt väntande poster';

  @override
  String get backfillResetUnresolvableDescription =>
      'Återställ poster markerade som olösbara tillbaka till saknade så att de kan begäras igen. Använd repopulation efter sekvenslogg.';

  @override
  String get backfillResetUnresolvableProcessing => 'Återställer...';

  @override
  String get backfillResetUnresolvableTitle => 'Återställ Olösbar';

  @override
  String get backfillResetUnresolvableTrigger => 'Återställ olösbara poster';

  @override
  String get backfillRetireStuckConfirmAccept => 'Avveckla nu';

  @override
  String backfillRetireStuckConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Detta markerar $count som för närvarande är öppna (saknade eller begärda) sekvensloggposter som olösbara. Använd detta för att avblockera vattenstämpeln när inlägg har fastnat ett tag utan att sjudagarsfönstret för amnesti har passerat. Poster kan fortfarande återupplivas om deras nyttolast senare anländer till disken med en giltig vektorklocka. ',
      one: 'Detta markerar en för närvarande öppen (saknad eller begärd) sekvensloggpost som olösbar. Använd detta för att avblockera vattenstämpeln när inlägg har fastnat ett tag utan att sjudagarsfönstret för amnesti har passerat. Poster kan fortfarande återupplivas om deras nyttolast senare anländer till disken med en giltig vektorklocka. ',
    );
    return '$_temp0';
  }

  @override
  String get backfillRetireStuckConfirmTitle =>
      'Pensionera fastlåsta poster nu?';

  @override
  String get backfillRetireStuckDescription =>
      'Tvinga varje för närvarande öppen saknad eller efterfrågad sekvensloggpost till olösbar. Hoppar över 7-dagars amnestin — använd bara för fastkilade rader som blockerar vattenstämpeln.';

  @override
  String get backfillRetireStuckProcessing => 'Pensionering...';

  @override
  String get backfillRetireStuckTitle => 'Pensionera fastkörda anmälningar';

  @override
  String backfillRetireStuckTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pensionera $count fastna poster',
      one: 'Pensionera 1 fastnade poster',
    );
    return '$_temp0';
  }

  @override
  String get backfillStatsBackfilled => 'Fylld igen';

  @override
  String get backfillStatsBurned => 'Bränd';

  @override
  String get backfillStatsByDevice => 'Spårade räknare per enhet';

  @override
  String get backfillStatsDeleted => 'Raderad';

  @override
  String get backfillStatsMissing => 'Saknad';

  @override
  String get backfillStatsNoData => 'Ingen synkdata tillgänglig';

  @override
  String get backfillStatsReceived => 'Mottaget';

  @override
  String get backfillStatsRefresh => 'Uppdatera statistik';

  @override
  String get backfillStatsRequested => 'Begärd';

  @override
  String get backfillStatsSkipped => 'Hoppade över';

  @override
  String backfillStatsThisDevice(String name) {
    return '$name (den här enheten)';
  }

  @override
  String get backfillStatsTitle => 'Synkstatistik';

  @override
  String get backfillStatsTrackedCounters => 'Spårade räknare';

  @override
  String get backfillStatsUnresolvable => 'Olöslig';

  @override
  String get backfillStatusInboundQueue => 'Inkommande kö';

  @override
  String get backfillStatusMissing => 'Saknad';

  @override
  String get backfillToggleDescription =>
      'Begär saknade poster från de senaste 24 timmarna.';

  @override
  String get backfillToggleTitle => 'Automatisk återfyllning';

  @override
  String get basicSettings => 'Grundläggande miljöer';

  @override
  String get calendarHasPlanLabel => 'Har en plan';

  @override
  String get calendarTodayLabel => 'I dag';

  @override
  String get cancelButton => 'Avbryt';

  @override
  String get categoryActiveDescription =>
      'Inaktiva kategorier kommer inte att synas i urvalslistor';

  @override
  String get categoryActiveSwitchDescription => 'Valbar för nya bidrag';

  @override
  String get categoryAgentWakeCadenceDescription =>
      'Gäller varje uppgift i den här kategorin utan egen rytm, även befintliga uppgifter.';

  @override
  String get categoryAiDefaultsDescription =>
      'Sätt standard-AI-profil och agentmall för nya uppgifter i denna kategori';

  @override
  String get categoryAiDefaultsTitle => 'AI-standardinställningar';

  @override
  String get categoryAutomaticAgentWakesDescription =>
      'Assistenten i den här kategorin startar automatiskt när en uppgift ändras. Gäller nya uppgifter; befintliga behåller sin egen inställning.';

  @override
  String get categoryAutomaticAgentWakesLabel => 'Väck assistenten automatiskt';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Transkribera nytt ljud, analysera nya bilder, sammanfatta pull requests och beskriv dokument du redigerar i den här kategorin automatiskt';

  @override
  String get categoryAutomaticInferenceLabel => 'Automatisk inferens';

  @override
  String get categoryCreationError =>
      'Misslyckades med att skapa kategori. Försök igen, tack.';

  @override
  String get categoryCrumbMovedOut => 'Utan kategori';

  @override
  String categoryCrumbMovedTo(String category) {
    return 'Nu i $category';
  }

  @override
  String get categoryDayPlanDescription =>
      'Gör denna kategori tillgänglig för val i dagsplanen';

  @override
  String get categoryDayPlanLabel => 'Dagsplanering';

  @override
  String get categoryDefaultEventTemplateHint => 'Välj en mall';

  @override
  String get categoryDefaultEventTemplateLabel =>
      'Standardmall för händelseagent';

  @override
  String get categoryDefaultLanguageDescription =>
      'Sätt ett standardspråk för uppgifter i denna kategori';

  @override
  String get categoryDefaultProfileHint => 'Välj en profil';

  @override
  String get categoryDefaultTemplateHint => 'Välj en mall';

  @override
  String get categoryDefaultTemplateLabel => 'Standardagentmall';

  @override
  String get categoryDeleteConfirm => 'Ja, ta bort denna kategori';

  @override
  String get categoryDeleteConfirmation =>
      'Denna åtgärd kan inte göras ogjort. Alla bidrag i denna kategori kommer att finnas kvar men kommer inte längre att kategoriseras.';

  @override
  String get categoryDeleteTitle => 'Ta bort kategori?';

  @override
  String get categoryFavoriteBadgeLabel => 'Favorit';

  @override
  String get categoryFavoriteDescription =>
      'Markera denna kategori som en favorit';

  @override
  String get categoryIconChooseHint => 'Välj en ikon';

  @override
  String get categoryIconCreateHint => 'Välj en ikon';

  @override
  String get categoryIconEditHint => 'Välj en annan ikon';

  @override
  String get categoryIconLabel => 'Ikon';

  @override
  String get categoryIconPickerTitle => 'Välj ikon';

  @override
  String get categoryKnowledgeBriefHint =>
      'Flutter-app, repository på github.com/…, kör tester med make test, …';

  @override
  String get categoryKnowledgeBriefLabel => 'Kunskap om kategorin';

  @override
  String get categoryKnowledgeBriefSectionDescription =>
      'Det varje AI-prompt för uppgifter i den här kategorin bör veta: vad det handlar om, var koden finns, konventioner, fallgropar. Tas med ord för ord.';

  @override
  String get categoryKnowledgeBriefSectionTitle => 'Kunskap om kategorin';

  @override
  String get categoryNameRequired => 'Kategorinamn krävs';

  @override
  String get categoryNotFound => 'Kategori ej hittad';

  @override
  String get categoryPrivateBadgeLabel => 'Privat';

  @override
  String get categoryPrivateDescription =>
      'Endast synligt när privata bidrag visas';

  @override
  String get categorySearchPlaceholder => 'Sökkategorier…';

  @override
  String get changeSetCardTitle => 'Föreslagna förändringar';

  @override
  String get changeSetConfirmAll => 'Bekräfta allt';

  @override
  String get changeSetConfirmError => 'Misslyckades med att ansöka om ändring';

  @override
  String get changeSetItemConfirmed => 'Förändring applicerad';

  @override
  String changeSetItemConfirmedWithWarning(String warning) {
    return 'Applicerad med varning: $warning';
  }

  @override
  String get changeSetItemRejected => 'Förändring avvisad';

  @override
  String changeSetPendingCount(int count) {
    return '$count väntar';
  }

  @override
  String get changeSetSwipeConfirm => 'Bekräfta';

  @override
  String get changeSetSwipeReject => 'Avvisa';

  @override
  String get chatInputCancelRealtime => 'Avbryt (Esc)';

  @override
  String get chatInputCancelRecording => 'Avbryt inspelning (Esc)';

  @override
  String get chatInputConfigureModel => 'Konfigurera modell';

  @override
  String get chatInputFinishRecording => 'Klar — läs innan du skickar';

  @override
  String get chatInputHintDefault =>
      'Fråga om dina uppgifter och produktivitet...';

  @override
  String get chatInputHintSelectModel => 'Välj en modell för att börja chatta';

  @override
  String get chatInputKeyboardHint => 'Enter skickar · Skift+Enter för ny rad';

  @override
  String get chatInputListening => 'Lyssnar...';

  @override
  String get chatInputMentionsLabel => 'Förslag';

  @override
  String get chatInputNoAudioRecorded => 'Inget ljud spelades in. Försök igen.';

  @override
  String get chatInputPleaseWait => 'Vänta, snälla...';

  @override
  String get chatInputProcessing => 'Bearbetar...';

  @override
  String get chatInputRecordingFailed =>
      'Inspelningen misslyckades. Försök igen.';

  @override
  String get chatInputRecordingNoAudioModel =>
      'Ingen transkriberingsmodell är uppsatt än. Lägg till en modell med ljudstöd i AI-inställningarna.';

  @override
  String get chatInputRecordingNoAudioModelKept =>
      'Ingen transkriberingsmodell är uppsatt än. Din inspelning är sparad i loggboken. Lägg till en modell med ljudstöd i AI-inställningarna.';

  @override
  String get chatInputRecordingNoMicPermission =>
      'Lotti kan inte använda mikrofonen. Ge Lotti åtkomst till mikrofonen i systeminställningarna.';

  @override
  String get chatInputRecordVoice => 'Spela in röstmeddelande';

  @override
  String get chatInputSendTooltip => 'Skicka meddelande';

  @override
  String get chatInputStopRealtime => 'Stoppa livetranskriptionen';

  @override
  String get chatInputStopTooltip => 'Stoppa';

  @override
  String get chatInputStopTranscribe => 'Stoppa och transkribera';

  @override
  String get chatInputTranscriptionFailed =>
      'Transkriberingen av inspelningen misslyckades. Försök igen.';

  @override
  String get chatInputTranscriptionFailedKept =>
      'Transkriberingen misslyckades. Din inspelning är sparad i loggboken, så inget har gått förlorat.';

  @override
  String get checkInAddNoteHint => 'Lägg till en anteckning…';

  @override
  String get checkInAvoidLabel => 'Bäst att undvika';

  @override
  String checkInComposerSubtitle(String name, String day) {
    return 'med $name · senast $day';
  }

  @override
  String checkInComposerSubtitleNoContact(String name) {
    return 'med $name · ingen avstämning än';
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
      'Ta bort den här avstämningen? Det går inte att ångra.';

  @override
  String get checkInDictateButton => 'Diktera';

  @override
  String get checkInDiscardDraftAudioKeptMessage =>
      'Släng den här avstämningen? Inspelningen finns kvar i journalen.';

  @override
  String get checkInDiscardDraftMessage =>
      'Släng den här avstämningen? Inget har sparats.';

  @override
  String get checkInDiscardDraftRecordingMessage =>
      'Släng den här avstämningen och inspelningen? Inspelningen tas bort.';

  @override
  String get checkInDiscardRecording => 'Släng';

  @override
  String get checkInDiscardRecordingBody =>
      'Ljudet raderas. Din avstämning förblir öppen.';

  @override
  String get checkInDurationChip => 'Längd';

  @override
  String checkInDurationChipSemantics(String duration) {
    return 'Längd: $duration. Ändra';
  }

  @override
  String get checkInDurationQuickPickHint =>
      'Tryck på en längd för att spara den, eller snurra på hjulet.';

  @override
  String checkInDurationSemanticsLabel(String label) {
    return 'Sätt längden till $label';
  }

  @override
  String get checkInEditTitle => 'Redigera avstämning';

  @override
  String get checkInErrorCreateFailed =>
      'Avstämningen kunde inte sparas. Försök igen.';

  @override
  String get checkInErrorDeleteFailed =>
      'Avstämningen kunde inte tas bort. Försök igen.';

  @override
  String get checkInInteractionCall => 'Samtal';

  @override
  String get checkInInteractionInPerson => 'Personligen';

  @override
  String get checkInInteractionLabel => 'Hur pratade ni?';

  @override
  String get checkInInteractionMessage => 'Meddelande';

  @override
  String get checkInInteractionOther => 'Annat';

  @override
  String get checkInInteractionVideoCall => 'Videosamtal';

  @override
  String get checkInMicrophoneDeniedBody =>
      'Slå på den för Lotti i systeminställningarna och tryck sedan på Diktera. Inget spelades in.';

  @override
  String get checkInMicrophoneDeniedCalloutTitle => 'Tillåt mikrofonåtkomst';

  @override
  String get checkInMoreCaptionFeeling => 'Känsla';

  @override
  String get checkInNarrativeHint => 'Vad pratade ni om? En rad räcker.';

  @override
  String get checkInNoDuration => 'Ingen längd';

  @override
  String get checkInOpenSettingsButton => 'Öppna inställningar';

  @override
  String get checkInPayAttentionLabel => 'Nästa gång: var uppmärksam på';

  @override
  String get checkInPreparingLabel => 'Förbereder ljud…';

  @override
  String get checkInRecorderBusyBody =>
      'Stoppa den först från inspelningsindikatorn och försök igen. Inget nytt spelades in.';

  @override
  String get checkInRecorderBusyTitle => 'En inspelning pågår redan';

  @override
  String get checkInRecordingFailedBody =>
      'Mikrofonen kunde inte startas. Försök igen eller skriv avstämningen. Inget spelades in.';

  @override
  String get checkInRecordingFailedTitle => 'Inspelningen startade inte';

  @override
  String get checkInRecordingNotSavedBody =>
      'Inspelningen kunde inte sparas. Försök igen eller skriv avstämningen.';

  @override
  String get checkInRecordingNotSavedTitle => 'Inspelningen kunde inte sparas';

  @override
  String get checkInRemoveTake => 'Ta bort inspelningen';

  @override
  String get checkInRowDetails => 'Ämnen och nästa gång';

  @override
  String get checkInSaveBlockedEmpty => 'Lägg till några ord för att spara';

  @override
  String get checkInSaveButton => 'Spara avstämning';

  @override
  String get checkInSaveShortButton => 'Spara';

  @override
  String checkInSaveShortcutHint(String shortcut) {
    return '$shortcut för att spara';
  }

  @override
  String get checkInSentimentDelightful => 'Underbart';

  @override
  String get checkInSentimentDifficult => 'Svårt';

  @override
  String get checkInSentimentGood => 'Bra';

  @override
  String get checkInSentimentLabel => 'Hur kändes det?';

  @override
  String get checkInSentimentNeutral => 'Neutralt';

  @override
  String get checkInSentimentOptional => 'Valfritt. Fylls aldrig i av agenten.';

  @override
  String get checkInSentimentStrained => 'Ansträngt';

  @override
  String get checkInSourceCall =>
      'Från samtalet du ringde från den här sidan. Allt går att ändra.';

  @override
  String get checkInSourceDictation =>
      'Från det du sa i din inspelning. Allt går att ändra.';

  @override
  String get checkInSourceMessage =>
      'Från meddelandet du skickade från den här sidan. Allt går att ändra.';

  @override
  String checkInSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuter',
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
  String get checkInStartedLabel => 'Startade';

  @override
  String get checkInStatusPaused => 'Pausad';

  @override
  String get checkInStatusRecording => 'Spelar in';

  @override
  String get checkInTakeRemoved => 'Inspelningen togs bort';

  @override
  String get checkInTakeWordsFollow => 'Du kan spara nu – orden kommer sen.';

  @override
  String checkInTimeChipSemantics(String time) {
    return 'Start: $time. Ändra';
  }

  @override
  String get checkInTopicsHint => 'Kommaseparerade, t.ex. jobb, resor';

  @override
  String get checkInTopicsLabel => 'Ämnen';

  @override
  String get checkInTranscriptionUnavailableTitle =>
      'Ingen transkriptionsmodell inställd';

  @override
  String get checkInTranscriptMissingBody =>
      'Din inspelning finns kvar i journalen, även om du slänger den här avstämningen. Försök igen om en stund.';

  @override
  String get checkInTranscriptUnavailable =>
      'Välj en standardprofil för inferens med en transkriptionsmodell i AI-inställningarna, eller skriv din kontaktanteckning.';

  @override
  String checkInTypeChipSemantics(String type) {
    return 'Typ: $type. Ändra';
  }

  @override
  String get checkInTypeInstead => 'Skriv istället';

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
  String get checklistAddAnother => 'Lägg till ytterligare en checklista';

  @override
  String get checklistAddItem => 'Lägg till punkt';

  @override
  String checklistAiConfidenceLabel(String level) {
    return 'Säkerhet: $level';
  }

  @override
  String get checklistAiMarkComplete => 'Markera Klar';

  @override
  String get checklistAiSuggestionBody => 'Detta verk verkar vara slutfört:';

  @override
  String get checklistAiSuggestionTitle => 'AI-förslag';

  @override
  String checklistAllDoneCount(int count) {
    return 'Alla $count klara';
  }

  @override
  String checklistArchivedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arkiverade',
      one: '1 arkiverad',
    );
    return '$_temp0';
  }

  @override
  String get checklistCollapseTooltip => 'Kollaps';

  @override
  String checklistCompletedShort(int completed, int total) {
    return '$completed/$total färdigt';
  }

  @override
  String get checklistCopied => 'Checklista kopierad';

  @override
  String get checklistCopyAsText => 'Kopiera som text';

  @override
  String get checklistDelete => 'Radera checklista?';

  @override
  String get checklistDeleteAction => 'Ta bort checklista';

  @override
  String checklistDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klara',
      one: '1 klar',
    );
    return '$_temp0';
  }

  @override
  String get checklistExpandTooltip => 'Utöka';

  @override
  String get checklistExportFailed => 'Exporten misslyckades';

  @override
  String checklistItemApprovedInChat(String date) {
    return 'Godkänt av dig i chatten · $date';
  }

  @override
  String get checklistItemArchived => 'Föremål arkiverat';

  @override
  String get checklistItemArchiveUndo => 'Ångra';

  @override
  String get checklistItemDeleteCancel => 'Avbryt';

  @override
  String get checklistItemDeleteConfirm => 'Bekräfta';

  @override
  String get checklistItemDeleted => 'Föremål borttaget';

  @override
  String get checklistItemDeleteWarning =>
      'Denna åtgärd kan inte göras ogjort.';

  @override
  String get checklistItemHint => 'Vad behöver göras?';

  @override
  String get checklistItemsReorder => 'Ändra ordning på punkter';

  @override
  String get checklistItemSwipeArchive => 'Arkivera';

  @override
  String get checklistItemSwipeDelete => 'Ta bort';

  @override
  String get checklistItemSwipeRestore => 'Återställ';

  @override
  String get checklistNothingToExport => 'Inga varor att exportera';

  @override
  String get checklistRename => 'Byt namn';

  @override
  String get checklistRenameTitle => 'Vad heter den?';

  @override
  String get checklistShare => 'Dela';

  @override
  String checklistShowAllOpen(int count) {
    return 'Visa alla $count öppna punkter';
  }

  @override
  String get checklistsReorder => 'Ändra ordning på checklistor';

  @override
  String citationSource(String number) {
    return 'Källa $number';
  }

  @override
  String get clearButton => 'Rensa';

  @override
  String get colorCustomLabel => 'Anpassad';

  @override
  String get colorLabel => 'Färg';

  @override
  String get commandPaletteGoTo => 'Gå till';

  @override
  String get commandPaletteNoResults =>
      'Inga tillgängliga kommandon matchar din sökning';

  @override
  String get commandPaletteNothingFound => 'Inget matchar din sökning';

  @override
  String get commandPaletteSearchEverythingHint =>
      'Sök kommandon, uppgifter, anteckningar, projekt, evenemang och personer';

  @override
  String get commandPaletteSearchHint => 'Sökkommandon...';

  @override
  String get commandPaletteSimilarTitles => 'Liknande titlar';

  @override
  String get commandPaletteTitle => 'Kommandopalett';

  @override
  String get commonError => 'Fel';

  @override
  String get commonLoading => 'Laddar...';

  @override
  String get commonUnknown => 'Okänt';

  @override
  String get companionCardCollapse => 'Fäll ihop';

  @override
  String get companionCardCustomize => 'Anpassa';

  @override
  String get companionCardDemo => 'Demostorlek';

  @override
  String get companionCardDockedLabel =>
      'Följeslagaren. Ändra storlek eller dölj den under alternativen.';

  @override
  String get companionCardExpand => 'Expandera';

  @override
  String get companionCardHide => 'Dölj';

  @override
  String get companionCardLabel =>
      'Följeslagaren. Dra för att flytta; ändra storlek under alternativen.';

  @override
  String get companionCardLarge => 'Stor';

  @override
  String get companionCardOptions => 'Alternativ för följeslagaren';

  @override
  String get companionCardReset => 'Återställ placering och storlek';

  @override
  String get companionCardResize => 'Ändra storlek';

  @override
  String get companionCardSmall => 'Liten';

  @override
  String get companionCardUsualSize => 'Vanlig storlek';

  @override
  String get companionSettingsAdvancedLabel => 'Avancerat';

  @override
  String get companionSettingsCharacterAunt => 'Moster';

  @override
  String get companionSettingsCharacterDescription =>
      'Vem som håller dig sällskap. Var och en har egna kläder; hud, hårfärg och kaxighet förblir som du har valt dem.';

  @override
  String get companionSettingsCharacterGrandpa => 'Morfar';

  @override
  String get companionSettingsCharacterLabel => 'Karaktär';

  @override
  String get companionSettingsCharacterLotti => 'Lotti';

  @override
  String get companionSettingsCharacterUncle => 'Onkel';

  @override
  String get companionSettingsEyeColourAmber => 'Bärnsten';

  @override
  String get companionSettingsEyeColourBlue => 'Blå';

  @override
  String get companionSettingsEyeColourBrown => 'Brun';

  @override
  String get companionSettingsEyeColourDarkBrown => 'Mörkbrun';

  @override
  String get companionSettingsEyeColourGreen => 'Grön';

  @override
  String get companionSettingsEyeColourGrey => 'Grå';

  @override
  String get companionSettingsEyeColourHazel => 'Nötbrun';

  @override
  String get companionSettingsEyeColourLabel => 'Ögonfärg';

  @override
  String get companionSettingsFaceGroup => 'Hud och ögon';

  @override
  String get companionSettingsHairColourAuburn => 'Kopparröd';

  @override
  String get companionSettingsHairColourBlack => 'Svart';

  @override
  String get companionSettingsHairColourBlue => 'Blå';

  @override
  String get companionSettingsHairColourBrown => 'Brun';

  @override
  String get companionSettingsHairColourGrey => 'Grå';

  @override
  String get companionSettingsHairColourLabel => 'Hårfärg';

  @override
  String get companionSettingsHairColourLavender => 'Lavendel';

  @override
  String get companionSettingsHairColourPink => 'Rosa';

  @override
  String get companionSettingsHairColourSilver => 'Silver';

  @override
  String get companionSettingsHairColourWhite => 'Vit';

  @override
  String get companionSettingsHairGroup => 'Hår';

  @override
  String get companionSettingsHairStyleAfro => 'Afro';

  @override
  String get companionSettingsHairStyleBalding => 'Flint';

  @override
  String get companionSettingsHairStyleBob => 'Page';

  @override
  String get companionSettingsHairStyleBun => 'Knut';

  @override
  String get companionSettingsHairStyleCurls => 'Lockar';

  @override
  String get companionSettingsHairStyleLabel => 'Frisyr';

  @override
  String get companionSettingsHairStyleLocs => 'Locs';

  @override
  String get companionSettingsHairStyleLong => 'Långt';

  @override
  String get companionSettingsHairStylePonytail => 'Hästsvans';

  @override
  String get companionSettingsHairStyleShort => 'Kort';

  @override
  String get companionSettingsHairStyleWaves => 'Vågor';

  @override
  String get companionSettingsHearMe => 'Hör mig';

  @override
  String get companionSettingsOutfitDescription =>
      'Välj kläder som får vara kvar, eller få nya varje gång du öppnar appen.';

  @override
  String get companionSettingsOutfitEveryday => 'Vardag';

  @override
  String get companionSettingsOutfitFestival => 'Festival';

  @override
  String get companionSettingsOutfitGarden => 'Trädgård';

  @override
  String get companionSettingsOutfitJazz => 'Jazz';

  @override
  String get companionSettingsOutfitLabel => 'Kläder';

  @override
  String get companionSettingsOutfitLavender => 'Lavendel';

  @override
  String get companionSettingsOutfitMarket => 'Marknadsdag';

  @override
  String get companionSettingsOutfitNight => 'Utekväll';

  @override
  String get companionSettingsOutfitRock => 'Rock';

  @override
  String get companionSettingsOutfitSeaside => 'Vid havet';

  @override
  String get companionSettingsOutfitSkate => 'Skatepark';

  @override
  String get companionSettingsOutfitSnow => 'Snödag';

  @override
  String get companionSettingsOutfitStage => 'Scen';

  @override
  String get companionSettingsOutfitStudio => 'Ateljé';

  @override
  String get companionSettingsOutfitSurprise => 'Överraska mig';

  @override
  String get companionSettingsOutfitWeekend => 'Helg';

  @override
  String get companionSettingsOutfitWinter => 'Vinter';

  @override
  String get companionSettingsSassCheeky => 'Busig';

  @override
  String get companionSettingsSassDescription =>
      'Hur din följeslagare reagerar på det som läses upp för dig: en varm peppning, en busig retning eller kaxighet på full styrka, med himlande ögon och blicken över glasögonen.';

  @override
  String get companionSettingsSassLabel => 'Kaxighet';

  @override
  String get companionSettingsSassSassy => 'Kaxig';

  @override
  String get companionSettingsSassWarm => 'Varm';

  @override
  String companionSettingsSkinTone(int number) {
    return 'Hudton $number';
  }

  @override
  String get companionSettingsSkinToneLabel => 'Hudton';

  @override
  String get companionSettingsSpeakRepliesTitle =>
      'Svara högt på talade frågor';

  @override
  String get companionSettingsTabLook => 'Utseende';

  @override
  String get companionSettingsTabPersonality => 'Personlighet';

  @override
  String get companionSettingsVoiceDescription =>
      'Fråga något med rösten så svarar din följeslagare högt. En skriven fråga får alltid ett skrivet svar.';

  @override
  String get companionSettingsVoiceLabel => 'Röst';

  @override
  String get completeHabitFailButton => 'Missade';

  @override
  String get completeHabitSkipButton => 'Hoppa över';

  @override
  String get completeHabitSuccessButton => 'Framgång';

  @override
  String get configFlagDailyOsOnboardingEnabled => 'Daily OS-genomgång';

  @override
  String get configFlagDailyOsOnboardingEnabledDescription =>
      'Vägled förstagångsanvändare av Daily OS genom en riktig avstämning som förvandlar tal till en uppgift och en dagsplan.';

  @override
  String get configFlagEnableAiStreaming =>
      'Aktivera AI-strömning för uppgiftsåtgärder';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Strömma AI-svar för uppgiftsrelaterade åtgärder. Stäng av för att buffra svar och håll gränssnittet smidigare.';

  @override
  String get configFlagEnableAiSummaryTts => 'Uppläsning';

  @override
  String get configFlagEnableAiSummaryTtsDescription =>
      'Visar högtalarknapparna på sammanfattningar, chattsvar och din coachs kort och låter din coach tala. Avstängt har appen ingen röst.';

  @override
  String get configFlagEnableCompanion => 'Följeslagare';

  @override
  String get configFlagEnableCompanionDescription =>
      'Visa en figur bredvid AI-sammanfattningen som läser upp den, med munnen i takt med rösten. Kräver ”Uppläsning”.';

  @override
  String get configFlagEnableDailyOs => 'Aktivera DailyOS';

  @override
  String get configFlagEnableDailyOsDescription =>
      'Visa DailyOS i huvudnavigeringen.';

  @override
  String get configFlagEnableDashboardsPage => 'Aktivera dashboards-sidan';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Visa sidan Dashboards i huvudnavigeringen. Visa dina data och insikter i anpassningsbara instrumentpaneler.';

  @override
  String get configFlagEnableEvents => 'Aktivera händelser';

  @override
  String get configFlagEnableEventsDescription =>
      'Visa funktionen Händelser för att skapa, följa och hantera händelser i din journal.';

  @override
  String get configFlagEnableForkHealing => 'Agentgaffelläkning';

  @override
  String get configFlagEnableForkHealingDescription =>
      'Läk isärgångna agenthistoriker från användning på flera enheter genom att slå ihop dem vid nästa väckning.';

  @override
  String get configFlagEnableFrontAgent => 'Följeslagarchatt';

  @override
  String get configFlagEnableFrontAgentDescription =>
      'Ett ställe att fråga om allt: följeslagaren hittar den uppgifts-, mål-, projekt- eller personagent som vet och kommer tillbaka med svaret. Experimentellt.';

  @override
  String get configFlagEnableHabitsPage => 'Aktivera Habits-sidan';

  @override
  String get configFlagEnableHabitsPageDescription =>
      'Visa sidan Vanor i huvudnavigeringen. Följ och hantera dina dagliga vanor här.';

  @override
  String get configFlagEnableHomeWidgets => 'Widgetar på hemskärmen';

  @override
  String get configFlagEnableHomeWidgetsDescription =>
      'Visa fångstknappar, förfallna uppgifter och dagens vanor i widgetar på hemskärmen på iPhone och iPad.';

  @override
  String get configFlagEnableLogging => 'Aktivera loggning';

  @override
  String get configFlagEnableLoggingDescription =>
      'Aktivera detaljerad loggning för felsökningsändamål. Detta kan påverka prestandan.';

  @override
  String get configFlagEnableMatrix => 'Aktivera matrissynkronisering';

  @override
  String get configFlagEnableMatrixDescription =>
      'Aktivera Matrix-integrationen för att synkronisera dina poster mellan enheter och med andra Matrix-användare.';

  @override
  String get configFlagEnableNotificationsDescription =>
      'Få notiser om påminnelser, uppdateringar och viktiga evenemang.';

  @override
  String get configFlagEnableProjects => 'Möjliggöra projekt';

  @override
  String get configFlagEnableProjectsDescription =>
      'Visa projektledningsfunktioner för att organisera uppgifter i projekt.';

  @override
  String get configFlagEnableQueryChat => 'Uppgiftschatt';

  @override
  String get configFlagEnableQueryChatDescription =>
      'Visar chattar för uppgifter, projekt och kategorier.';

  @override
  String get configFlagEnableRelationships => 'Aktivera sidan Personer';

  @override
  String get configFlagEnableRelationshipsDescription =>
      'Visa fliken Personer för att vårda dina personliga relationer.';

  @override
  String get configFlagEnableSessionRatings => 'Aktivera sessionsbetyg';

  @override
  String get configFlagEnableSessionRatingsDescription =>
      'Be om en snabb sessionsbedömning när du stoppar en timer.';

  @override
  String get configFlagEnableTaskDocuments => 'Uppgiftsdokument';

  @override
  String get configFlagEnableTaskDocumentsDescription =>
      'Uppgifter kan innehålla Markdown-dokument; uppgiftens agent och chatt skriver och reviderar dem när du ber om det. Experimentellt.';

  @override
  String get configFlagEnableTimeTunnel => 'Tidstunnel';

  @override
  String get configFlagEnableTimeTunnelDescription =>
      'Driv tillbaka genom ditt senaste år: projekt, resor och människor flyter förbi som ljusströmmar. Har en egen plats i navigeringen.';

  @override
  String get configFlagEnableTooltip => 'Aktivera verktygstips';

  @override
  String get configFlagEnableTooltipDescription =>
      'Visa användbara verktygstips genom hela appen för att vägleda dig genom funktioner.';

  @override
  String get configFlagEnableUnifiedGoals => 'Aktivera den samlade målsidan';

  @override
  String get configFlagEnableUnifiedGoalsDescription =>
      'Visa den samlade målsidan i huvudnavigeringen. Mål och deras vanor visas där tillsammans på en sida.';

  @override
  String get configFlagEnableVoiceNoteInbox => 'Röstanteckningar i klockan';

  @override
  String get configFlagEnableVoiceNoteInboxDescription =>
      'Visa röstanteckningar utan uppgift under dina aviseringar, så att du kan göra dem till en uppgift eller avfärda dem.';

  @override
  String get configFlagEnableWhatsNew => 'Visa vad som är nytt';

  @override
  String get configFlagEnableWhatsNewDescription =>
      'Lyft fram nya funktioner och förändringar i Inställningar-trädet.';

  @override
  String get configFlagEnableYearInSpaceDescription =>
      'Flyg genom ditt senaste år i 3D med din följeslagare: en ring för varje månad, dina minnen på glas. Öppnas från inställningarna.';

  @override
  String get configFlagHomeWidgetTitles => 'Uppgiftstitlar i widgetar';

  @override
  String get configFlagHomeWidgetTitlesDescription =>
      'Visa titlarna på dina förfallande uppgifter i widgetar på hemskärmen, där alla som ser din telefon kan läsa dem.';

  @override
  String get configFlagPrivate => 'Visa privata bidrag?';

  @override
  String get configFlagPrivateDescription =>
      'Aktivera detta för att göra dina poster privata som standard. Privata inträde är endast synliga för dig.';

  @override
  String get configFlagRecordLocation => 'Inspelningsplats';

  @override
  String get configFlagRecordLocationDescription =>
      'Registrera automatiskt din plats med nya poster. Detta hjälper till med platsbaserad organisering och sökning.';

  @override
  String get configFlagResendAttachments => 'Skicka bilagor på nytt';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Aktivera detta för att automatiskt skicka om misslyckade bilagor när anslutningen återställs.';

  @override
  String get conflictAddToText => 'Lägg till i din text';

  @override
  String get conflictApplyFailedTitle => 'Kunde inte applicera upplösning';

  @override
  String conflictBannerAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar sedan',
      one: '1 dag sedan',
    );
    return '$_temp0';
  }

  @override
  String conflictBannerAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h sedan',
      one: '1 timme sedan',
    );
    return '$_temp0';
  }

  @override
  String get conflictBannerAgoJustNow => 'Just nu';

  @override
  String conflictBannerAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min sedan',
      one: '1 min sedan',
    );
    return '$_temp0';
  }

  @override
  String conflictChangedWhileDeciding(String changes) {
    return 'Ändrades medan du bestämde dig: $changes. Kontrollera en gång till.';
  }

  @override
  String get conflictCombineStartFrom => 'Börja från';

  @override
  String conflictDeletedName(String name) {
    return 'Raderad: $name';
  }

  @override
  String get conflictDeleteEverywhere => 'Radera på alla enheter';

  @override
  String get conflictDetailEntryNotFoundTitle => 'Inlägg ej hittat';

  @override
  String get conflictDetailLoadErrorTitle => 'Kunde inte ladda konflikt';

  @override
  String get conflictDetailNotFoundTitle => 'Konflikt som inte hittades';

  @override
  String conflictDetailsFollow(String differences) {
    return '$differences. De följer versionen du utgår från.';
  }

  @override
  String conflictDetailsSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andra detaljer är lika på båda.',
      one: '1 annan detalj är lika på båda.',
    );
    return '$_temp0';
  }

  @override
  String conflictDetailsSameAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andra detaljer är lika på alla.',
      one: '1 annan detalj är lika på alla.',
    );
    return '$_temp0';
  }

  @override
  String get conflictDeviceOther => 'En annan enhet';

  @override
  String get conflictDeviceThisComputer => 'Den här datorn';

  @override
  String get conflictDeviceThisMac => 'Den här Macen';

  @override
  String get conflictDeviceThisPhone => 'Den här telefonen';

  @override
  String conflictDifferencesUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skillnader till att se',
      one: '1 skillnad till att se',
    );
    return '$_temp0';
  }

  @override
  String get conflictEditedByYou => 'Redigerad av dig';

  @override
  String get conflictEditText => 'Redigera text';

  @override
  String get conflictEntryChangedTitle =>
      'Posten har ändrats under tiden — kontrollera skillnaden igen';

  @override
  String get conflictFieldArchived => 'Arkiverad';

  @override
  String get conflictFieldBody => 'Kaross';

  @override
  String get conflictFieldCadence => 'Hur ofta ni hörs';

  @override
  String get conflictFieldCategory => 'Kategori';

  @override
  String get conflictFieldChecked => 'Klar';

  @override
  String get conflictFieldCover => 'Omslagsbild';

  @override
  String get conflictFieldDayPlan => 'Plan för dagen';

  @override
  String get conflictFieldDescription => 'Beskrivning';

  @override
  String get conflictFieldDueDate => 'Förfallodatum';

  @override
  String get conflictFieldDuration => 'Varaktighet';

  @override
  String get conflictFieldEnd => 'Slut';

  @override
  String get conflictFieldEstimate => 'Uppskattning';

  @override
  String get conflictFieldFlag => 'Flagga';

  @override
  String get conflictFieldImportant => 'Viktig';

  @override
  String get conflictFieldIntensity => 'Hur starkt känt';

  @override
  String get conflictFieldInteraction => 'Typ av kontakt';

  @override
  String get conflictFieldMemory => 'Minne';

  @override
  String get conflictFieldNovelty => 'Hur nytt';

  @override
  String get conflictFieldOther => 'Övriga detaljer';

  @override
  String get conflictFieldOutcome => 'Resultat';

  @override
  String get conflictFieldPlace => 'Plats';

  @override
  String get conflictFieldPriority => 'Prioritet';

  @override
  String get conflictFieldPrivate => 'Privat';

  @override
  String get conflictFieldRatingAnswers => 'Svar';

  @override
  String get conflictFieldStarred => 'Favorit';

  @override
  String get conflictFieldStars => 'Stjärnor';

  @override
  String get conflictFieldStart => 'Start';

  @override
  String get conflictFieldStatus => 'Status';

  @override
  String get conflictFieldTitle => 'Titel';

  @override
  String get conflictFieldTranscripts => 'Transkriptioner';

  @override
  String get conflictFieldValue => 'Värde';

  @override
  String get conflictFlagFollowUp => 'Uppföljning behövs';

  @override
  String get conflictFlagImport => 'Importerad';

  @override
  String get conflictFlagNone => 'Inga';

  @override
  String get conflictFormattingDiffers => 'Formateringen skiljer sig';

  @override
  String get conflictGoalFollowsCoach =>
      'Målets coach avgör vilken av dem som blir kvar. Öppna målet för att ändra det.';

  @override
  String get conflictKeepEntry => 'Behåll post';

  @override
  String get conflictKeepTask => 'Behåll uppgift';

  @override
  String get conflictLabelUnavailable => 'Otillgänglig etikett';

  @override
  String get conflictLeadBothDeleted =>
      'Raderad på alla enheter som ändrade posten, så det finns inget att bestämma.';

  @override
  String conflictLeadDeletion(String edited, String deleted) {
    return 'Redigerad: $edited. Raderad: $deleted. Det här skulle du behålla.';
  }

  @override
  String conflictLeadParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Redigerad på $count enheter. Du utgår från den nyaste versionen och byter in delar av de andra.',
      two: 'Redigerad på två enheter. Du utgår från den nyaste versionen och byter in delar av den andra.',
    );
    return '$_temp0';
  }

  @override
  String get conflictLeadResolved =>
      'Redan löst. Så här ser posten ut på den här enheten nu, bara för läsning.';

  @override
  String get conflictLeadResolvedDeleted => 'Redan löst. Posten raderades.';

  @override
  String get conflictLeadSame =>
      'Versionerna säger samma sak, så det finns inget att bestämma.';

  @override
  String get conflictLeadTypes =>
      'Versionerna är olika sorters poster. Välj den som ska vara kvar.';

  @override
  String conflictListConflictFrom(String time) {
    return 'Konflikt från $time';
  }

  @override
  String conflictListFieldsDiffer(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$fields skiljer sig',
      one: '$fields skiljer sig',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsDifferToo(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$fields skiljer sig också',
      one: '$fields skiljer sig också',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsJoin(String fields, String last) {
    return '$fields och $last';
  }

  @override
  String get conflictListKept =>
      'Alla versioner sparas tills du bestämmer dig.';

  @override
  String get conflictListPrivateEntry => 'Privat post';

  @override
  String get conflictListsJoined =>
      'Listorna skiljer sig. Det som står i var och en behålls.';

  @override
  String get conflictListTextMissing => 'Utan den här texten';

  @override
  String get conflictListVersionsAgree => 'Alla versioner säger samma sak';

  @override
  String get conflictNext => 'Nästa konflikt';

  @override
  String get conflictNothingRemoved => 'Inget tas bort förrän du väljer.';

  @override
  String conflictNotificationBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poster redigerades på två enheter',
      one: '1 artikel redigerades på två enheter',
    );
    return '$_temp0';
  }

  @override
  String get conflictNotificationTitle => 'Sync behöver din granskning';

  @override
  String get conflictPageTitle => 'Synkroniseringskonflikt';

  @override
  String get conflictPartAllTexts => 'alla texter';

  @override
  String get conflictPartBothTexts => 'båda texterna';

  @override
  String get conflictPartEditedByYou => '1 redigerad av dig';

  @override
  String conflictPartsAllFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alla $count delar från',
      two: 'Båda delarna från',
      one: 'Från',
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'den här telefonen',
        'thisDevice': 'den här enheten',
        'thisMac': 'den här Macen',
        'thisComputer': 'den här datorn',
        'unknown': 'en annan enhet',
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
        'thisPhone': 'den här telefonen',
        'thisDevice': 'den här enheten',
        'thisMac': 'den här Macen',
        'thisComputer': 'den här datorn',
        'unknown': 'en annan enhet',
        'other': '$name',
      },
    );
    return '$count från $_temp0';
  }

  @override
  String get conflictPassage => 'det här stycket';

  @override
  String get conflictPassageAdd => 'Lägg till';

  @override
  String conflictPassageHereOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'den här telefonen',
        'thisDevice': 'den här enheten',
        'thisMac': 'den här Macen',
        'thisComputer': 'den här datorn',
        'unknown': 'en annan enhet',
        'other': '$name',
      },
    );
    return 'På den här platsen på $_temp0';
  }

  @override
  String get conflictPassageLeaveOut => 'Utelämna';

  @override
  String conflictPassageOnlyOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'den här telefonen',
        'thisDevice': 'den här enheten',
        'thisMac': 'den här Macen',
        'thisComputer': 'den här datorn',
        'unknown': 'en annan enhet',
        'other': '$name',
      },
    );
    return 'Bara på $_temp0';
  }

  @override
  String conflictPosition(int position, int total) {
    return '$position av $total';
  }

  @override
  String conflictSavedName(String name) {
    return 'Sparat: $name';
  }

  @override
  String get conflictSaveEntry => 'Spara post';

  @override
  String get conflictSaveTask => 'Spara uppgift';

  @override
  String get conflictsDoneDescription =>
      'Det du behöll går till dina andra enheter vid nästa synkronisering.';

  @override
  String get conflictsDoneTitle => 'Inga konflikter kvar';

  @override
  String get conflictsEmptyDescription =>
      'Allt är i synk just nu. Lösta föremål förblir tillgängliga i det andra filtret.';

  @override
  String get conflictsEmptyTitle => 'Inga konflikter upptäckta';

  @override
  String get conflictSettle => 'Avsluta konflikt';

  @override
  String get conflictShowNextDifference => 'Visa nästa skillnad';

  @override
  String get conflictsResolved => 'Löst';

  @override
  String get conflictsUnresolved => 'Olöst';

  @override
  String conflictSwapSemantics(String field, String value, String device) {
    return 'Använd $field: $value, $device';
  }

  @override
  String get conflictUseAllTexts => 'Använd alla texter';

  @override
  String get conflictUseBothTexts => 'Använd båda texterna';

  @override
  String get conflictUseOneText => 'Använd bara en text';

  @override
  String get conflictValueAbsent => 'Inte inställt';

  @override
  String get conflictValueNo => 'Nej';

  @override
  String get conflictValueNoCategory => 'Ingen kategori';

  @override
  String get conflictValueNoFlag => 'Ingen flagga';

  @override
  String get conflictValueNoLabels => 'Inga etiketter';

  @override
  String get conflictValueNotArchived => 'Inte arkiverad';

  @override
  String get conflictValueNotChecked => 'Inte klar';

  @override
  String get conflictValueNotImportant => 'Inte markerad som viktig';

  @override
  String get conflictValueNotPrivate => 'Inte privat';

  @override
  String get conflictValueNotStarred => 'Inte favorit';

  @override
  String conflictValueStars(String stars) {
    return '$stars av 5 stjärnor';
  }

  @override
  String get conflictValueYes => 'Ja';

  @override
  String conflictVersionArrived(String devices) {
    return 'Medan du bestämde dig kom en version till, från: $devices. Kontrollera skillnaderna en gång till.';
  }

  @override
  String get conflictVersionDeleted => 'Raderad';

  @override
  String get conflictVersionEdited => 'Redigerad';

  @override
  String get contactChannelLabelLabel => 'Etikett (valfri)';

  @override
  String get contactChannelTypeEmail => 'E-post';

  @override
  String get contactChannelTypeMessaging => 'Meddelanden';

  @override
  String get contactChannelTypeMobile => 'Mobil';

  @override
  String get contactChannelTypePhone => 'Telefon';

  @override
  String get contactChannelValueLabel => 'Nummer eller adress';

  @override
  String get contactUsDiscordLabel => 'Discord';

  @override
  String get contactUsEmailSubject => 'Feedback om Lotti';

  @override
  String get contactUsGithubLabel => 'GitHub';

  @override
  String get contactUsLabel => 'Kontakta oss';

  @override
  String get copyAsMarkdown => 'Kopiera som Markdown';

  @override
  String get copyAsText => 'Kopierad som text';

  @override
  String get correctionExampleCancel => 'Avbryt';

  @override
  String correctionExamplePending(int seconds) {
    return 'Sparkorrigering i ${seconds}s...';
  }

  @override
  String get correctionExamplesEmpty =>
      'Inga korrigeringar har fångats än. Redigera en checklista för att lägga till ditt första exempel.';

  @override
  String get correctionExamplesSectionDescription =>
      'När du manuellt korrigerar checklistor sparas dessa korrigeringar här och används för att förbättra AI-förslag.';

  @override
  String get correctionExamplesSectionTitle =>
      'Exempel på checklistkorrigeringar';

  @override
  String correctionExamplesWarning(int count, int max) {
    return 'Du har $count-korrigeringar. Endast den senaste $max kommer att användas i AI-promptar. Överväg att ta bort gamla eller överflödiga exempel.';
  }

  @override
  String get coverArtChipActive => 'Omslag';

  @override
  String get coverArtChipSet => 'Välj omslag';

  @override
  String get coverArtGenerationComplete => 'Omslagskonsten klar!';

  @override
  String get coverArtGenerationDismissHint =>
      'Du kan stänga detta – generationen fortsätter i bakgrunden';

  @override
  String get coverArtPasteFailed => 'Det gick inte att klistra in omslaget';

  @override
  String get coverArtPasteFromClipboard => 'Klistra in som omslag';

  @override
  String get coverArtPasteFromClipboardHint =>
      'Gör bilden i urklippet till uppgiftens omslag.';

  @override
  String get createButton => 'Skapa';

  @override
  String get createCategoryTitle => 'Skapa kategori';

  @override
  String get createEntryLabel => 'Skapa ny post';

  @override
  String get createEntryTitle => 'Lägg till';

  @override
  String get createEntryTriggerHintFull =>
      'Lägg till en anteckning, en checklista, en röstanteckning, en bild med mera';

  @override
  String get customColor => 'Specialfärg';

  @override
  String get dailyOsBriefingEmpty =>
      'Inget har förfallodag, är planerat eller registrerat för den här dagen än.';

  @override
  String dailyOsBriefingFailed(String reason) {
    return 'Genomgången kunde inte skrivas: $reason';
  }

  @override
  String get dailyOsBriefingIntro =>
      'Var dagen står och vad som återstår, skrivet när du ber om det.';

  @override
  String get dailyOsBriefingNoModel =>
      'Ställ in en modell för Daily OS så att den kan skriva genomgången.';

  @override
  String get dailyOsBriefingOpen => 'Genomgång';

  @override
  String dailyOsBriefingOutdated(String time) {
    return 'Skrivet: $time. Dagen har gått vidare.';
  }

  @override
  String get dailyOsBriefingReadAloud => 'Läs upp genomgången';

  @override
  String get dailyOsBriefingTimeLabel => 'Tid';

  @override
  String get dailyOsBriefingUnreadable =>
      'Modellens svar innehöll ingen genomgång. Försök igen.';

  @override
  String get dailyOsBriefingWriting => 'Skriver genomgången';

  @override
  String get dailyOsDayPlan => 'Dagsplan';

  @override
  String get dailyOsDayViewPanelHide => 'Dölj dagsvyn';

  @override
  String get dailyOsDayViewPanelShow => 'Visa dagsvyn';

  @override
  String get dailyOsEveningPlanBannerStart => 'Planera morgondagen, 3 minuter';

  @override
  String get dailyOsEveningPlanBannerStartCta => 'Planera nu';

  @override
  String get dailyOsEveningPlanGoalStatement =>
      'Varje kväll får nästa dag en plan: en sak som måste göras och några till.';

  @override
  String get dailyOsEveningPlanGoalTitle => 'Morgondagen är planerad';

  @override
  String get dailyOsEveningPlanSettingsDescription =>
      'En kort chatt som planerar nästa dag: en sak som måste göras, några till och ett första steg.';

  @override
  String get dailyOsEveningPlanSettingsEnable => 'Erbjud det varje kväll';

  @override
  String get dailyOsEveningPlanSettingsEnableDescription =>
      'Lägger till ett mål som är klart varje dag du sparar en plan.';

  @override
  String get dailyOsEveningPlanSettingsFollow =>
      'Erbjud det så snart det här målet är klart för dagen';

  @override
  String get dailyOsEveningPlanSettingsReminder => 'Erbjud det senast kl.';

  @override
  String get dailyOsEveningPlanStartNow => 'Planera morgondagen';

  @override
  String get dailyOsEveningPlanTitle => 'Kvällsplan';

  @override
  String get dailyOsNextActivityActionFailed =>
      'Åtgärden slutfördes inte. Din inspelning är fortfarande säker – försök igen.';

  @override
  String get dailyOsNextActivityDaySummary => 'Dagssammanfattning';

  @override
  String get dailyOsNextActivityDeleteDialogBody =>
      'Ljudet och dess väntande transkription tas bort från den här dagen.';

  @override
  String get dailyOsNextActivityDeleteDialogTitle =>
      'Radera den här inspelningen?';

  @override
  String get dailyOsNextActivityDeleteRecording => 'Radera';

  @override
  String get dailyOsNextActivityEmpty =>
      'Inga inspelningar eller avstämningar än.';

  @override
  String get dailyOsNextActivityHandled => 'Hanterat';

  @override
  String dailyOsNextActivityHandledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hanterade',
      one: '$count hanterad',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextActivityLoadFailed =>
      'Din sparade aktivitet finns kvar på den här enheten, men den kunde inte läsas in just nu.';

  @override
  String get dailyOsNextActivityMissingAudio =>
      'Posten finns kvar, men ljudfilen är inte tillgänglig på den här enheten. Återställ filen och försök sedan igen.';

  @override
  String get dailyOsNextActivityNeedsAttention => 'Behöver åtgärdas';

  @override
  String get dailyOsNextActivityNeedsYou => 'Väntar på dig';

  @override
  String get dailyOsNextActivityOpenSetup =>
      'Öppna inställningar för transkription';

  @override
  String get dailyOsNextActivityPlanAvailable => 'Din dagsplan är tillgänglig.';

  @override
  String get dailyOsNextActivityPlanCreated => 'Plan skapad';

  @override
  String get dailyOsNextActivityReady => 'Redo att använda';

  @override
  String get dailyOsNextActivityRetry => 'Försök transkribera igen';

  @override
  String get dailyOsNextActivityRetryLoad => 'Försök läsa in igen';

  @override
  String get dailyOsNextActivitySaved => 'Sparad lokalt';

  @override
  String get dailyOsNextActivitySetupRequired =>
      'Din inspelning är säker. Konfigurera en modell för ljudtranskription och försök sedan igen.';

  @override
  String get dailyOsNextActivitySubmitted => 'Tillagd i dagen';

  @override
  String get dailyOsNextActivityTranscribing => 'Transkriberar';

  @override
  String get dailyOsNextActivityTranscriptPending =>
      'Din inspelning är sparad. Transkriptionen väntar fortfarande.';

  @override
  String get dailyOsNextActivityUseToPlan => 'Använd för att skapa planen';

  @override
  String get dailyOsNextActivityUseToRefine => 'Använd för att förfina';

  @override
  String get dailyOsNextActivityVoiceNote => 'Röstanteckning';

  @override
  String dailyOsNextActivityWaitingCount(int count) {
    return '$count väntar';
  }

  @override
  String get dailyOsNextActivityWaitingForNetwork => 'Väntar på anslutning';

  @override
  String dailyOsNextAgendaBudgetLeft(String duration) {
    return '$duration kvar av budgeten';
  }

  @override
  String dailyOsNextAgendaBudgetOver(String duration) {
    return '$duration över budget';
  }

  @override
  String get dailyOsNextAgendaBudgetUsed => 'budgeten slut';

  @override
  String dailyOsNextAgendaCapacityOf(String capacity) {
    return 'av $capacity';
  }

  @override
  String dailyOsNextAgendaDoneOf(int done, int total) {
    return '$done av $total klara';
  }

  @override
  String dailyOsNextAgendaDoneRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punkter klara',
      one: '1 punkt klar',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaDue => 'Förfaller';

  @override
  String get dailyOsNextAgendaDueNotPlanned => 'Förfaller och inte planerat';

  @override
  String get dailyOsNextAgendaFocus => 'Fokus';

  @override
  String get dailyOsNextAgendaFocusClear => 'Ta bort fokus';

  @override
  String get dailyOsNextAgendaFocusDone => 'Klar';

  @override
  String get dailyOsNextAgendaFocusPick => 'Välj dagens fokus';

  @override
  String dailyOsNextAgendaGoalLeft(String amount, int days, String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$amount kvar i dag',
        'week': '$amount kvar den här veckan',
        'month': '$amount kvar den här månaden',
        'other': '$amount kvar · senaste $days dagarna',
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
        'week': '$reading den här veckan',
        'month': '$reading den här månaden',
        'other': '$reading på $days dagar',
      },
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaHideDone => 'Dölj klara punkter';

  @override
  String dailyOsNextAgendaLeftOf(int left, int total) {
    return '$left av $total kvar';
  }

  @override
  String get dailyOsNextAgendaNoPlanTitle => 'Ingen plan än för den här dagen.';

  @override
  String get dailyOsNextAgendaNow => 'Nu';

  @override
  String get dailyOsNextAgendaPlanDone => 'Planen klar';

  @override
  String get dailyOsNextAgendaShowAll => 'Allt';

  @override
  String get dailyOsNextAgendaShowDone => 'Visa klara punkter';

  @override
  String get dailyOsNextAgendaShowLeft => 'Kvar att göra';

  @override
  String dailyOsNextAgendaSoFar(String duration) {
    return '$duration hittills';
  }

  @override
  String dailyOsNextAgendaSpent(String duration) {
    return '$duration använt';
  }

  @override
  String get dailyOsNextAgendaStateDone => 'Klart';

  @override
  String get dailyOsNextAgendaStateInProgress => 'Pågående';

  @override
  String get dailyOsNextAgendaStateOpen => 'Öppet';

  @override
  String get dailyOsNextAgendaStateOverdue => 'Försenad';

  @override
  String get dailyOsNextAgendaStateUntouched => 'Ingen tid registrerad';

  @override
  String dailyOsNextAgendaTimeInAll(String duration) {
    return '$duration totalt';
  }

  @override
  String get dailyOsNextAgendaTimeNoTask => 'Utan uppgift';

  @override
  String get dailyOsNextAgendaTimeSpent => 'Använd tid';

  @override
  String get dailyOsNextAgendaTimeSpentToday => 'Använd tid i dag';

  @override
  String get dailyOsNextBlockCreateEvent => 'Skapa ett evenemang';

  @override
  String get dailyOsNextBlockCreateTask => 'Skapa en uppgift';

  @override
  String get dailyOsNextBlockEditCategoryLabel => 'Kategori';

  @override
  String get dailyOsNextBlockEditFailed =>
      'Kunde inte uppdatera blocket — försök igen.';

  @override
  String get dailyOsNextBlockEditNameLabel => 'Titel';

  @override
  String get dailyOsNextBlockEditOpenEvent => 'Öppna evenemanget';

  @override
  String get dailyOsNextBlockEditOpenTask => 'Öppen uppgift';

  @override
  String get dailyOsNextBlockEditSave => 'Sparändringar';

  @override
  String get dailyOsNextBlockEditSaved => 'Schemat uppdaterat.';

  @override
  String get dailyOsNextBlockEditTimeLabel => 'Start och slut';

  @override
  String get dailyOsNextBlockEditTitle => 'Redigera block';

  @override
  String get dailyOsNextBlockEditTooltip => 'Redigera block';

  @override
  String get dailyOsNextBlockEditWhyLabel => 'Varför den här tiden';

  @override
  String get dailyOsNextBlockEventCreated => 'Evenemang skapat.';

  @override
  String get dailyOsNextBlockEventCreatedNotLinked =>
      'Evenemanget är skapat men inte kopplat till det här blocket.';

  @override
  String get dailyOsNextBlockEventLinked => 'Kopplat till evenemanget.';

  @override
  String get dailyOsNextBlockEventUnlinked => 'Bortkopplat från evenemanget.';

  @override
  String get dailyOsNextBlockLinked => 'Kopplat till uppgiften.';

  @override
  String get dailyOsNextBlockLinkEvent => 'Koppla till ett evenemang';

  @override
  String get dailyOsNextBlockLinkTask => 'Koppla till en uppgift';

  @override
  String get dailyOsNextBlockMoveTooltip => 'Flyttblockering';

  @override
  String get dailyOsNextBlockRemove => 'Ta bort från planen';

  @override
  String get dailyOsNextBlockRemoved => 'Borttaget från planen.';

  @override
  String get dailyOsNextBlockResizeEndTooltip => 'Justera änden';

  @override
  String get dailyOsNextBlockResizeStartTooltip => 'Justera start';

  @override
  String get dailyOsNextBlockTaskCreated => 'Uppgift skapad.';

  @override
  String get dailyOsNextBlockTaskCreatedNotLinked =>
      'Uppgiften är skapad men inte kopplad till det här blocket.';

  @override
  String get dailyOsNextBlockUnlinked => 'Bortkopplat från uppgiften.';

  @override
  String get dailyOsNextBlockUnlinkEvent => 'Koppla bort evenemanget';

  @override
  String get dailyOsNextBlockUnlinkTask => 'Koppla bort uppgiften';

  @override
  String dailyOsNextBriefingBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du har $count block planerade.',
      one: 'Du har ett block planerat.',
      zero: 'Inget är planerat än.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingCapacityLabel(String breakdown) {
    return 'Planerad tid per kategori: $breakdown';
  }

  @override
  String dailyOsNextBriefingDoneCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klara',
      one: '$count klar',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingDueTasks(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done av $total uppgifter med förfallodag klara.',
      one: '$done av 1 uppgift med förfallodag klar.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingFocus(String title) {
    return 'Fokus: $title.';
  }

  @override
  String dailyOsNextBriefingFocusDone(String title) {
    return 'Fokus klart: $title.';
  }

  @override
  String dailyOsNextBriefingFree(String duration) {
    return 'Du har fortfarande $duration ledigt under din dag.';
  }

  @override
  String dailyOsNextBriefingFreeCaption(String duration) {
    return '$duration ledigt';
  }

  @override
  String get dailyOsNextBriefingFullyBooked => 'Din dag är fullbokad.';

  @override
  String dailyOsNextBriefingGoals(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done av $total mål nådda.',
      one: '$done av 1 mål nått.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count timmar',
      one: '1 timme',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHoursAndMinutes(String hours, String minutes) {
    return '$hours och $minutes';
  }

  @override
  String dailyOsNextBriefingLongest(String title, String duration) {
    return 'Det längsta är $title, på $duration.';
  }

  @override
  String dailyOsNextBriefingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuter',
      one: '1 minut',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingMoreCategories(int count) {
    return '+$count till';
  }

  @override
  String dailyOsNextBriefingNext(String time, String title) {
    return 'Härnäst klockan $time: $title.';
  }

  @override
  String dailyOsNextBriefingNextFocus(String time) {
    return 'Härnäst klockan $time: ditt fokus.';
  }

  @override
  String get dailyOsNextBriefingNoPlan =>
      'Det finns ingen plan för den här dagen än. En kort incheckning gör en.';

  @override
  String get dailyOsNextBriefingNothingLeft =>
      'Inget mer är planerat för i dag.';

  @override
  String dailyOsNextBriefingOverCaption(String duration) {
    return '$duration för mycket';
  }

  @override
  String dailyOsNextBriefingPlannedCaption(String duration) {
    return '$duration planerat';
  }

  @override
  String get dailyOsNextBriefingPlayTooltip => 'Lyssna på din dag';

  @override
  String get dailyOsNextBriefingStopTooltip => 'Stoppa genomgången';

  @override
  String dailyOsNextBriefingTrackedCaption(String duration) {
    return '$duration registrerat';
  }

  @override
  String get dailyOsNextCaptureRecordingSavedStatus => 'Inspelning sparad';

  @override
  String get dailyOsNextCapturesPanelTitle => 'Fångster';

  @override
  String get dailyOsNextCategoryFilterAll => 'Alla kategorier';

  @override
  String get dailyOsNextDayAgentStatusAttention => 'Behöver åtgärdas';

  @override
  String get dailyOsNextDayAgentStatusDayClosed => 'Dagen är stängd';

  @override
  String get dailyOsNextDayAgentStatusWorking => 'Planerar…';

  @override
  String dailyOsNextDayAgentTokensToday(int tokens) {
    return '$tokens tokens använda för att planera den här dagen';
  }

  @override
  String get dailyOsNextDayBack => 'Tillbaka';

  @override
  String get dailyOsNextDayDeleteDialogBody =>
      'De utkastade blocken för denna dag kommer att tas bort. Inspelningar och deras ljudinspelningar stannar i din dagbok.';

  @override
  String get dailyOsNextDayDeleteDialogCancel => 'Avbryt';

  @override
  String get dailyOsNextDayDeleteDialogConfirm => 'Radera';

  @override
  String get dailyOsNextDayDeleteDialogTitle => 'Radera den här planen?';

  @override
  String get dailyOsNextDayMenuDeletePlan => 'Ta bort planen';

  @override
  String get dailyOsNextDayMenuSettings => 'Dagliga OS-inställningar';

  @override
  String get dailyOsNextDayMoreTooltip => 'Mer';

  @override
  String dailyOsNextDayOverline(String lead, String detail) {
    return '$lead · $detail';
  }

  @override
  String get dailyOsNextDayRelationToday => 'Idag';

  @override
  String get dailyOsNextDayRelationTomorrow => 'I morgon';

  @override
  String get dailyOsNextDayRelationYesterday => 'Igår';

  @override
  String get dailyOsNextDayTitle => 'Din dag';

  @override
  String get dailyOsNextDayWhyChipLabel => 'Varför';

  @override
  String get dailyOsNextDraftingRetry => 'Försök igen';

  @override
  String get dailyOsNextEditTitleHint => 'Redigera titeln';

  @override
  String get dailyOsNextGenericError =>
      'Något gick fel. Försök igen om en stund.';

  @override
  String dailyOsNextKnowledgeNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saker jag lade märke till — granska',
      one: '1 sak jag lade märke till — granska',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapAfternoon => 'Eftermiddag';

  @override
  String get dailyOsNextMapEarlier => 'Tidigare post';

  @override
  String get dailyOsNextMapEmpty => 'Inget spelades in den här dagen.';

  @override
  String get dailyOsNextMapEvening => 'Kväll';

  @override
  String get dailyOsNextMapHours => 'Dagens timmar';

  @override
  String get dailyOsNextMapLater => 'Senare post';

  @override
  String get dailyOsNextMapMorning => 'Förmiddag';

  @override
  String get dailyOsNextMapNoPosition => 'Ingen plats sparad';

  @override
  String dailyOsNextMapNoPositionBetween(String before, String after) {
    return 'Ingen plats sparad · mellan $before och $after';
  }

  @override
  String get dailyOsNextMapOpenEntry => 'Öppna post';

  @override
  String get dailyOsNextMapRemovePlace => 'Ta bort plats';

  @override
  String get dailyOsNextMapRemovePlaceFailed =>
      'Platsen kunde inte tas bort — försök igen';

  @override
  String get dailyOsNextMapRemovePlaceMessage =>
      'Posten finns kvar. Platsen raderas på alla dina enheter och kan inte återställas.';

  @override
  String dailyOsNextMapRemovePlaceOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count poster till från den här dagen gjordes här och behåller sin plats.',
      one: '1 post till från den här dagen gjordes här och behåller sin plats.',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapRemovePlaceTitle => 'Ta bort den här platsen?';

  @override
  String get dailyOsNextMapRoughPosition => 'Endast en ungefärlig plats sparad';

  @override
  String get dailyOsNextMapTwoFingers => 'Flytta kartan med två fingrar';

  @override
  String get dailyOsNextMapWholeDay => 'Hela dagen';

  @override
  String get dailyOsNextPlanViewActivity => 'Aktivitet';

  @override
  String get dailyOsNextPlanViewAgenda => 'Agenda';

  @override
  String get dailyOsNextPlanViewDay => 'Dag';

  @override
  String get dailyOsNextPlanViewMap => 'Karta';

  @override
  String get dailyOsNextRefineDiffDropped => 'Borttagen';

  @override
  String get dailyOsNextRefineDiffNewTask => 'Ny uppgift';

  @override
  String get dailyOsNextRenameFailed => 'Kunde inte byta namn – försöka igen.';

  @override
  String get dailyOsNextTimelineActual => 'Faktiskt';

  @override
  String get dailyOsNextTimelineArrange => 'Arrangera block';

  @override
  String get dailyOsNextTimelineArrangeShort => 'Ordna';

  @override
  String get dailyOsNextTimelineBothLanes => 'Båda kolumnerna';

  @override
  String get dailyOsNextTimelineOneLane => 'En kolumn';

  @override
  String get dailyOsNextTimelinePlanned => 'Plan';

  @override
  String dailyOsNextTimelineSessionOf(int index, int total) {
    return 'Session $index av $total';
  }

  @override
  String get dailyOsNextTimelineShowBoth =>
      'Showplan och verklighet tillsammans';

  @override
  String get dailyOsNextTimelineShowPaged => 'Visa swipebar plan och faktisk';

  @override
  String get dailyOsNextTimelineTracked => 'spårade';

  @override
  String dailyOsNextTimeSpentEarlierSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tidigare sessioner',
      one: '1 tidigare session',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextTimeSpentShowLess => 'Visa mindre';

  @override
  String dailyOsNextTimeSpentSummary(String duration, int completedCount) {
    return '$duration · $completedCount klart';
  }

  @override
  String get dailyOsNextTimeSpentTitle => 'I dag hittills';

  @override
  String get dailyOsNextWeekStripNextWeek => 'Nästa vecka';

  @override
  String get dailyOsNextWeekStripPreviousWeek => 'Föregående vecka';

  @override
  String dailyOsNextWeekStripSelectDay(String date) {
    return 'Välj $date';
  }

  @override
  String dailyOsPlanCardChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ändringar i planen',
      one: '1 ändring i planen',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardDay(String day) {
    return 'Plan för $day';
  }

  @override
  String get dailyOsPlanCardDiscard => 'Släng';

  @override
  String dailyOsPlanCardDiscardChange(String title) {
    return 'Släng ändringen av $title';
  }

  @override
  String get dailyOsPlanCardDiscarded => 'Slängd';

  @override
  String dailyOsPlanCardFill(String range) {
    return 'Fyll $range';
  }

  @override
  String get dailyOsPlanCardKeep => 'Behåll som utkast';

  @override
  String get dailyOsPlanCardKept => 'Utkast behållet';

  @override
  String dailyOsPlanCardLeftOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppgifter lämnade öppna',
      one: '1 uppgift lämnad öppen',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardNothing => 'Inget att spara';

  @override
  String get dailyOsPlanCardNotSaved => 'Inte sparad';

  @override
  String dailyOsPlanCardOpenDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppgifter som ska vara klara har ingen plats',
      one: '1 uppgift som ska vara klar har ingen plats',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardPutBack => 'Lägg tillbaka';

  @override
  String dailyOsPlanCardPutBackNamed(String title) {
    return 'Lägg tillbaka $title';
  }

  @override
  String dailyOsPlanCardRemove(String title) {
    return 'Ta bort $title';
  }

  @override
  String get dailyOsPlanCardReplaced => 'Ersatt av ett nyare utkast';

  @override
  String get dailyOsPlanCardReview => 'Granska';

  @override
  String dailyOsPlanCardSaveBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spara $count block',
      one: 'Spara 1 block',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spara $count ändringar',
      one: 'Spara 1 ändring',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count block sparade',
      one: '1 block sparat',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ändringar sparade',
      one: '1 ändring sparad',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveLeaveOpen(int count, int open) {
    return 'Spara $count, lämna $open öppna';
  }

  @override
  String get dailyOsPlanCardTimeSuggested => 'Föreslagen tid';

  @override
  String get dailyOsPlanCardToday => 'Dagens plan';

  @override
  String get dailyOsPlanCardWaiting => 'Utkastet är inte sparat';

  @override
  String dailyOsPlanChangeFrom(String time) {
    return 'Från kl. $time';
  }

  @override
  String dailyOsPlannerBriefingDue(int done, int total) {
    return '$done av $total med deadline klara';
  }

  @override
  String dailyOsPlannerBriefingFirst(String time, String title) {
    return 'Först kl. $time: $title.';
  }

  @override
  String dailyOsPlannerBriefingGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mål uppnådda',
      one: '1 mål uppnått',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingLeaving(String time) {
    return 'Går kl. $time';
  }

  @override
  String dailyOsPlannerBriefingNow(String title, String time) {
    return 'Nu: $title, till $time.';
  }

  @override
  String get dailyOsPlannerChatClose => 'Stäng chatten';

  @override
  String get dailyOsPlannerChatEmpty =>
      'Berätta vad den här dagen ska rymma. Jag gör planen bredvid dig och ändrar den medan vi pratar.';

  @override
  String get dailyOsPlannerChatFailedInactive =>
      'Planeraren för den här dagen är inte igång. Öppna dess detaljer högst upp för att fortsätta eller ta bort den.';

  @override
  String get dailyOsPlannerChatFailedNoAnswer =>
      'Planeraren blev inte klar med svaret. Försök igen eller be om mindre på en gång.';

  @override
  String get dailyOsPlannerChatFailedNoChat =>
      'Den här tidigare dagen har ingen egen chatt, så den kan inte ändras här.';

  @override
  String get dailyOsPlannerChatFailedNoModel =>
      'Ingen AI-modell är inställd för planeraren. Välj en i Inställningar.';

  @override
  String get dailyOsPlannerChatHint => 'Vad vill du hinna med?';

  @override
  String get dailyOsPlannerChatOpen => 'Planera';

  @override
  String get dailyOsPlannerChatProposed => 'Föreslagna ändringar';

  @override
  String get dailyOsPlannerChatReadAloud => 'Läs upp svaret';

  @override
  String get dailyOsPlannerChatSending => 'Planerar…';

  @override
  String get dailyOsPlannerChatTitle => 'Planerare';

  @override
  String dailyOsPlannerGoalAskAfter(String item, String block) {
    return 'Ska jag lägga till $item efter $block?';
  }

  @override
  String dailyOsPlannerGoalAskAt(String item, String time) {
    return 'Ska jag lägga till $item kl. $time?';
  }

  @override
  String dailyOsPlannerGoalBehind(String title) {
    return '$title ligger efter.';
  }

  @override
  String dailyOsPlannerGoalBehindCount(String title, String count) {
    return '$title ligger efter, $count.';
  }

  @override
  String get dailyOsPlannerGoalNoRoom => 'Det finns inte plats för det i dag.';

  @override
  String dailyOsPlannerMissedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count planerade uppgifter har ingen registrerad tid. Var ska de hamna?',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerMissedOne(String title, String time) {
    return '$title var planerat till kl. $time och har ingen registrerad tid. Var ska det hamna?';
  }

  @override
  String get dailyOsPlannerOpenerAsk =>
      'Har du några fasta tider innan jag planerar dagen?';

  @override
  String get dailyOsPlannerOpenerAskChange => 'Vad ska ändras?';

  @override
  String get dailyOsPlannerOpenerAskLeaving => 'Måste du gå en viss tid?';

  @override
  String get dailyOsPlannerOpenerAskWithDue =>
      'Dem planerar jag in först. Har du några fasta tider?';

  @override
  String dailyOsPlannerOpenerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppgifter ska vara klara den här dagen:',
      one: 'En uppgift ska vara klar den här dagen:',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerOpenerFull(String planned) {
    return '$planned är planerat, och dagen är full.';
  }

  @override
  String dailyOsPlannerOpenerLeaving(String planned, String time) {
    return '$planned är planerat, och du går kl. $time.';
  }

  @override
  String dailyOsPlannerOpenerMore(int count) {
    return 'och $count till';
  }

  @override
  String dailyOsPlannerOpenerOver(String planned, String over) {
    return '$planned är planerat, $over mer än dagen rymmer.';
  }

  @override
  String get dailyOsPlannerOpenerPlanIt => 'Inga fasta tider, planera min dag';

  @override
  String dailyOsPlannerOpenerPlanned(String planned, String free) {
    return '$planned är planerat och $free är ledigt.';
  }

  @override
  String get dailyOsPlannerReplyAddIt => 'Ja, lägg till det';

  @override
  String get dailyOsPlannerReplyDone => 'Vad fick jag gjort i dag?';

  @override
  String get dailyOsPlannerReplyLeave => 'Jag måste gå kl.…';

  @override
  String get dailyOsPlannerReplyNotToday => 'Inte i dag';

  @override
  String get dailyOsPlannerReplyReplan => 'Planera om resten av dagen';

  @override
  String get dailyOsPlannerReplyTooMuch => 'Det är för mycket för en dag';

  @override
  String dailyOsPlannerSayAddAfter(String item, String block) {
    return 'Lägg till $item efter $block';
  }

  @override
  String dailyOsPlannerSayAddAt(String item, String time) {
    return 'Lägg till $item kl. $time';
  }

  @override
  String get dailyOsPlannerTaskProposalCreate => 'Skapa uppgift';

  @override
  String get dailyOsPlannerTaskProposalSkip => 'Hoppa över';

  @override
  String get dailyOsSettingsChooseModelDescription =>
      'Åsidosätt endast planerarens tänkandemodell.';

  @override
  String get dailyOsSettingsChooseModelTitle => 'Välj modell-överstyrning';

  @override
  String get dailyOsSettingsChooseProfileDescription =>
      'Åsidosätt hela inferensprofilen för denna planerare.';

  @override
  String get dailyOsSettingsChooseProfileTitle => 'Välj Daily OS-profil';

  @override
  String get dailyOsSettingsDataDisclosure =>
      'Daily OS skickar relevanta uppgifter, insamlingar, planer, inlärda preferenser och annan sammansatt planeringskontext till den valda leverantören för bearbetning.';

  @override
  String get dailyOsSettingsDefaultProfileDescription =>
      'Används av Daily OS om inte planerarinstansen har en överskrivning.';

  @override
  String get dailyOsSettingsDefaultProfileMissing => 'Välj en profil';

  @override
  String get dailyOsSettingsDefaultRestored => 'Daily OS-standard återställd';

  @override
  String get dailyOsSettingsDirectOverrideActive =>
      'Direkt modellöverskrivning är aktiv.';

  @override
  String get dailyOsSettingsInferenceTitle => 'Standardinferensprofil';

  @override
  String get dailyOsSettingsInstanceCurrentSetup => 'Nuvarande planerarupplägg';

  @override
  String get dailyOsSettingsInstanceOverrideDescription =>
      'Använd Daily OS standardprofil, välj en profilöverskrivning eller åsidosätt endast denna planerares tänkandemodell.';

  @override
  String get dailyOsSettingsInstanceOverrideTitle => 'Daily OS-inferens';

  @override
  String get dailyOsSettingsLocalDisclosure =>
      'Den valda ändpunkten finns på denna enhet.';

  @override
  String get dailyOsSettingsMapPrecise => 'Dölj oprecisa platser';

  @override
  String get dailyOsSettingsMapPreciseDescription =>
      'På dagar med exakta platser utelämnar fliken Karta dem som kan vara mer än 100 m fel. Dagar utan exakta platser behåller alla.';

  @override
  String dailyOsSettingsModelChanged(String model) {
    return 'Daily OS använder nu $model';
  }

  @override
  String get dailyOsSettingsNameNudgeAction => 'Lägg till namn';

  @override
  String get dailyOsSettingsNameNudgeBody =>
      'Att lägga till ett föredraget namn gör incheckningarna mer personliga. Du kan fortsätta planera utan det.';

  @override
  String get dailyOsSettingsNameNudgeTitle => 'Hur bör Daily OS tilltala dig?';

  @override
  String dailyOsSettingsProfileChanged(String profile) {
    return 'Daily OS använder nu $profile';
  }

  @override
  String get dailyOsSettingsProfileOverrideActive => 'Profilöverstyrning aktiv';

  @override
  String dailyOsSettingsRemoteDisclosure(String provider, String host) {
    return 'Daily OS skickar den sammansatta planeringskontexten till $provider på $host för fjärrbearbetning.';
  }

  @override
  String get dailyOsSettingsSetupAction => 'Sätt upp Daily OS';

  @override
  String get dailyOsSettingsSetupRequiredBody =>
      'Daily OS behöver ditt val av leverantör innan det kan bearbeta din planeringskontext.';

  @override
  String get dailyOsSettingsSetupRequiredTitle => 'Välj en inferensprofil';

  @override
  String get dailyOsSettingsSubtitle =>
      'Välj hur Daily OS adresserar dig och vilken inferensprofil som planerar dina dagar.';

  @override
  String get dailyOsSettingsTitle => 'Daily OS';

  @override
  String get dailyOsSettingsTreeSubtitle =>
      'Leverantör av planering, personalisering och AI';

  @override
  String get dailyOsSettingsUseDefault => 'Använd Daily OS som standard';

  @override
  String get dailyOsSettingsUseDefaultDescription =>
      'Följ profilen som valts i Daily OS-inställningarna.';

  @override
  String get dailyOsTodayButton => 'Idag';

  @override
  String get dashboardActiveLabel => 'Aktiv';

  @override
  String get dashboardActiveSwitchDescription => 'Visas i dashboardlistan';

  @override
  String get dashboardAddChartsTitle => 'Topplistor';

  @override
  String get dashboardAddHabitButton => 'Vanor';

  @override
  String get dashboardAddHabitTitle => 'Vanediagram';

  @override
  String get dashboardAddHealthButton => 'Hälsa';

  @override
  String get dashboardAddHealthTitle => 'Hälsokartor';

  @override
  String get dashboardAddMeasurementButton => 'Mätningar';

  @override
  String get dashboardAddMeasurementTitle => 'Lägg till mätdiagram';

  @override
  String get dashboardAddMeasurementTooltip => 'Lägg till mätning';

  @override
  String get dashboardAddSurveyButton => 'Enkäter';

  @override
  String get dashboardAddSurveyTitle => 'Kartor';

  @override
  String get dashboardAddWorkoutButton => 'Träningspass';

  @override
  String get dashboardAddWorkoutTitle => 'Träningsscheman';

  @override
  String get dashboardAggregationApplyImmediately =>
      'Välj en sammanfattning. Ändringar gäller omedelbart.';

  @override
  String get dashboardAggregationDailyAverage => 'Dagligt genomsnitt';

  @override
  String get dashboardAggregationDailyMax => 'Dagligt max';

  @override
  String get dashboardAggregationDailyTotal => 'Dagligt totalt';

  @override
  String get dashboardAggregationHourlyTotal => 'Timtotal';

  @override
  String get dashboardAggregationLabel => 'Aggregeringstyp:';

  @override
  String get dashboardAggregationTitle => 'Aggregeringstyp';

  @override
  String get dashboardAvailableChartsDescription =>
      'Välj en typ, välj en eller flera diagram, och lägg sedan till dem.';

  @override
  String get dashboardAvailableChartsTitle => 'Lägg till diagram efter typ';

  @override
  String get dashboardCategoryLabel => 'Kategori';

  @override
  String get dashboardChartNoData => 'Inga data i detta intervall';

  @override
  String get dashboardConfigurationDescription =>
      'Spara dashboarden och kopiera sedan dess JSON-konfiguration.';

  @override
  String get dashboardConfigurationTitle => 'Exportkonfiguration';

  @override
  String get dashboardCopyHint => 'Spara och kopiera dashboard-konfigurationen';

  @override
  String get dashboardCopyLabel => 'Spara och kopiera JSON';

  @override
  String get dashboardCurrentChartsDescription =>
      'Dra för att omordna. Mätdiagram kan väljas för att ändra sin aggregering.';

  @override
  String get dashboardCurrentChartsTitle => 'Diagram på denna instrumentpanel';

  @override
  String get dashboardDeleteConfirm => 'Ja, ta bort denna dashboard';

  @override
  String get dashboardDeleteHint => 'Ta bort instrumentpanel';

  @override
  String get dashboardDeleteQuestion => 'Vill du ta bort den här dashboarden?';

  @override
  String get dashboardDescriptionLabel => 'Beskrivning (valfritt)';

  @override
  String get dashboardEditAggregationLabel => 'Redigera aggregering';

  @override
  String get dashboardHealthBloodPressure => 'Blodtryck';

  @override
  String get dashboardHealthDiastolic => 'Diastolisk';

  @override
  String get dashboardHealthSystolic => 'Systolisk';

  @override
  String dashboardMeasurementAddButtonWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Lägg till $count diagram',
      one: 'Lägg till 1 diagram',
    );
    return '$_temp0';
  }

  @override
  String dashboardMeasurementAggregationFor(String name) {
    return 'Diagramläge för $name';
  }

  @override
  String get dashboardMeasurementAggregationHelp =>
      'Välj mätdiagram. Justera diagramläget på valda rader innan du lägger till.';

  @override
  String get dashboardNameLabel => 'Instrumentpanelens namn';

  @override
  String get dashboardNoChartsAdded =>
      'Inga diagram har lagts till än. Lägg till en nedan.';

  @override
  String get dashboardNoHabitsForCharts =>
      'Skapa en vana först för att lägga till vanediagram.';

  @override
  String get dashboardNoMeasurablesForCharts =>
      'Skapa en mätbar första för att lägga till måttdiagram.';

  @override
  String get dashboardNotFound => 'Instrumentpanel hittades inte';

  @override
  String get dashboardPrivateLabel => 'Privat';

  @override
  String get dashboardRemoveChartLabel => 'Ta bort diagram';

  @override
  String get dashboardReorderChartLabel => 'Ändra ordning på diagram';

  @override
  String get dashboardTakeSurveyTooltip => 'Gör en undersökning';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'bedömd som $verdict';
  }

  @override
  String get defaultLanguage => 'Standardspråk';

  @override
  String get deleteButton => 'Radera';

  @override
  String get deleteDeviceLabel => 'Ta bort från synkronisering';

  @override
  String get demoAiNudgeBody =>
      'Demovärlden innehåller fiktiva AI-leverantörer, så AI-åtgärder kan inte köras på riktigt här. Anslut ditt eget AI-konto för att använda riktig AI i demon. Din nyckel stannar i den här demovärlden om du inte kopierar över den när du lämnar den.';

  @override
  String get demoAiNudgeCancel => 'Inte nu';

  @override
  String get demoAiNudgeConfirm => 'Ställ in riktig AI';

  @override
  String get demoAiNudgeTitle => 'AI:n i demon är på låtsas';

  @override
  String get demoAiSetupSuccessBody =>
      'Den här demovärlden använder nu ditt riktiga AI-konto. Din nyckel stannar här om du inte kopierar över den när du lämnar.';

  @override
  String get demoAiSetupSuccessTitle => 'Riktig AI är aktiv';

  @override
  String get demoBannerExit => 'Avsluta';

  @override
  String get demoBannerLabel => 'Demovärld';

  @override
  String get demoBannerSubtitle => 'Din dagbok förblir orörd';

  @override
  String get demoCopyBody =>
      'Välj vilka uppgifter och inlägg du vill kopiera till din dagbok.';

  @override
  String get demoCopyConfirm => 'Kopiera och avsluta';

  @override
  String get demoCopyFailedToast =>
      'Det gick inte att kopiera ditt demoarbete — allt finns kvar i demovärlden, så du kan försöka igen.';

  @override
  String get demoCopyProgress => 'Kopierar ditt arbete…';

  @override
  String get demoCopySectionAiSetup => 'AI-inställning';

  @override
  String get demoCopySectionEntries => 'Dagboksinlägg';

  @override
  String get demoCopySectionTasks => 'Uppgifter';

  @override
  String get demoCopySelectAll => 'Markera alla';

  @override
  String get demoCopyTitle => 'Ta med mitt arbete';

  @override
  String demoCopyToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objekt kopierade till din dagbok',
      one: '1 objekt kopierat till din dagbok',
    );
    return '$_temp0';
  }

  @override
  String get demoDeleteFailedToast =>
      'Demodatan kunde inte raderas — försök igen.';

  @override
  String get demoEnterFailedToast =>
      'Demovärlden kunde inte öppnas — försök igen.';

  @override
  String get demoEnteringProgress => 'Gör i ordning demovärlden…';

  @override
  String get demoExitCandidatesError =>
      'Det gick inte att kontrollera ditt arbete att kopiera. Du kan ändå lämna demon.';

  @override
  String get demoExitConfirm => 'Avsluta demon';

  @override
  String get demoExitFailedToast =>
      'Det gick inte att lämna demon — försök igen.';

  @override
  String get demoExitSheetBody =>
      'Din demovärld sparas — du kan komma tillbaka när som helst.';

  @override
  String get demoExitSheetTitle => 'Lämna demon?';

  @override
  String get demoExitTakeWork => 'Ta med mitt arbete…';

  @override
  String demoMediaDownloadCount(int completed, int total) {
    return '$completed av $total';
  }

  @override
  String get demoMediaDownloadProgress => 'Hämtar demobilder';

  @override
  String get demoMediaDownloadRetry =>
      'Vissa demobilder kunde inte hämtas. Ett nytt försök görs vid nästa start.';

  @override
  String demoMediaPromptDownload(String size) {
    return 'Hämta ($size)';
  }

  @override
  String demoMediaPromptMessage(String size) {
    return 'Demon innehåller exempelfoton, en nedladdning på $size. Du kan utforska den utan dem – suddiga förhandsvisningar visas i stället.';
  }

  @override
  String get demoMediaPromptSkip => 'Fortsätt utan foton';

  @override
  String get demoMediaPromptTitle => 'Hämta demobilderna?';

  @override
  String get demoOnboardingExplore => 'Utforska med exempeldata';

  @override
  String get demoSettingsDeleteConfirm =>
      'Radera demovärlden och alla dess data?';

  @override
  String get demoSettingsDeleteTitle => 'Radera demodata';

  @override
  String get demoSettingsDeleteToast => 'Demodata raderade';

  @override
  String get demoSettingsExitTitle => 'Avsluta demon';

  @override
  String get demoSettingsHealthImportUnavailable =>
      'Import av hälsodata är inte tillgänglig i demovärlden';

  @override
  String get demoSettingsInsideSubtitle =>
      'En pingvinkoloni med uppgifter, vanor och projekt och en resa runt jorden att flyga igenom';

  @override
  String get demoSettingsRealAiActiveSubtitle =>
      'Riktig AI är inställd i den här demovärlden';

  @override
  String get demoSettingsRealAiSubtitle =>
      'Använd ditt eget AI-konto i demovärlden';

  @override
  String get demoSettingsRealAiTitle => 'Aktivera riktig AI i demon';

  @override
  String get demoSettingsResetConfirm =>
      'Återställ demovärlden? Alla dina ändringar där går förlorade.';

  @override
  String get demoSettingsResetTitle => 'Återställ demodata';

  @override
  String get demoSettingsResumeTitle => 'Tillbaka till demovärlden';

  @override
  String get demoSettingsSyncUnavailable =>
      'Synkronisering är inte tillgänglig i demovärlden';

  @override
  String get demoSettingsTrySubtitle =>
      'Utforska Lotti med exempeldata — din dagbok förblir orörd';

  @override
  String get demoSettingsTryTitle => 'Prova demovärlden';

  @override
  String get demoTryButton => 'Prova demon';

  @override
  String get designPromptGenerationCardTitle => 'Designprompt';

  @override
  String get designSystemActionVariantTitle => 'Med handling';

  @override
  String get designSystemActivatedLabel => 'Aktiverad';

  @override
  String get designSystemAvatarAwayLabel => 'Borta';

  @override
  String get designSystemAvatarBusyLabel => 'Upptagen';

  @override
  String get designSystemAvatarConnectedLabel => 'Ansluten';

  @override
  String get designSystemAvatarEnabledLabel => 'Aktiverad';

  @override
  String get designSystemAvatarSizeMatrixTitle => 'Storleksmatris';

  @override
  String get designSystemAvatarStatusMatrixTitle => 'Statusmatris';

  @override
  String get designSystemBackLabel => 'Tillbaka';

  @override
  String get designSystemBreadcrumbCurrentLabel => 'Brödsmulor';

  @override
  String get designSystemBreadcrumbDesignSystemLabel => 'Designsystem';

  @override
  String get designSystemBreadcrumbHomeLabel => 'Hem';

  @override
  String get designSystemBreadcrumbMobileLabel => 'Mobil';

  @override
  String get designSystemBreadcrumbProjectsLabel => 'Projekt';

  @override
  String get designSystemBreadcrumbSampleLabel => 'Brödsmula';

  @override
  String get designSystemBreadcrumbTrailTitle => 'Brödsmulleden';

  @override
  String get designSystemCalendarPickerLabel => 'Kalendervalare';

  @override
  String get designSystemCalendarViewsTitle => 'Kalendervyer';

  @override
  String get designSystemCalloutInfoSample =>
      'En informativ ton: kant och ikon bär färgen, meddelandet förblir lättläst.';

  @override
  String get designSystemCaptionDescriptionSample =>
      'Tar bort alla användare som inte publicerats i detta projekt. Lägg till användare för att publicera det igen.';

  @override
  String get designSystemCaptionIconLeftLabel => 'Vänster ikon';

  @override
  String get designSystemCaptionIconTopLabel => 'Toppikon';

  @override
  String get designSystemCaptionNoIconLabel => 'Ingen ikon';

  @override
  String get designSystemCaptionTitleSample => 'Bildtextens titel';

  @override
  String get designSystemCaptionVariantsTitle => 'Bildtextvarianter';

  @override
  String get designSystemCaptionWithActionsLabel => 'Med handlingar';

  @override
  String get designSystemCaptionWithoutActionsLabel => 'Utan handlingar';

  @override
  String get designSystemChatInputBusyLabel => 'Väntar på svar';

  @override
  String get designSystemChatInputBusySample => 'Svarar…';

  @override
  String get designSystemChatInputDraftSample =>
      'I eftermiddag mellan två och fem vill jag ta tåget till Berlin och göra klart måndagens bilder på vägen. Planera det så att deklarationen är klar innan jag åker.';

  @override
  String get designSystemChatInputErrorLabel => 'Gick inte fram';

  @override
  String get designSystemChatInputErrorSample =>
      'Det gick inte fram. Dina ord finns kvar.';

  @override
  String get designSystemChatInputHelperSample =>
      'Skriv @ för att nämna en kategori';

  @override
  String get designSystemChatInputHintSample => 'Fråga vad som helst…';

  @override
  String get designSystemChatInputIdleLabel => 'Tomt';

  @override
  String get designSystemChatInputMentionDraftSample => 'Vad är försenat i @Ar';

  @override
  String get designSystemChatInputMentionLabel => 'Nämn en kategori med @';

  @override
  String get designSystemChatInputMentionWoodworking => 'Träarbete';

  @override
  String get designSystemChatInputMentionWork => 'Arbete';

  @override
  String get designSystemChatInputMentionWorkshop => 'Arbetsmöte att förbereda';

  @override
  String get designSystemChatInputPartialSample =>
      'I eftermiddag mellan två och fem vill jag';

  @override
  String get designSystemChatInputProofreadLabel => 'Sagt — läs och skicka';

  @override
  String get designSystemChatInputRecordingLabel => 'Spelar in';

  @override
  String get designSystemChatInputStatesTitle => 'Chattfältets lägen';

  @override
  String get designSystemChatInputTranscribingLabel => 'Transkriberar';

  @override
  String get designSystemCheckboxLabel => 'Kryssruta';

  @override
  String get designSystemContextMenuDeleteLabel => 'Radera';

  @override
  String get designSystemContextMenuVariantsTitle => 'Varianter av kontextmeny';

  @override
  String get designSystemCountdownVariantTitle => 'Med nedräkning';

  @override
  String get designSystemDateCardsTitle => 'Datumkort';

  @override
  String get designSystemDefaultLabel => 'Standard';

  @override
  String get designSystemDisabledLabel => 'Funktionsnedsatt';

  @override
  String get designSystemDividerLabelText => 'Uppdelare';

  @override
  String get designSystemDropdownComboboxTitle => 'Combobox';

  @override
  String get designSystemDropdownFieldLabel => 'Etikett';

  @override
  String get designSystemDropdownInputLabel => 'Indata';

  @override
  String get designSystemDropdownListTitle => 'Rullgardinslista';

  @override
  String get designSystemDropdownMultiselectInputLabel => 'Utvalda lag';

  @override
  String get designSystemDropdownMultiselectTitle => 'Multiselect';

  @override
  String get designSystemDropdownOptionAnalytics => 'Analys';

  @override
  String get designSystemDropdownOptionBackend => 'Backend';

  @override
  String get designSystemDropdownOptionDesign => 'Design';

  @override
  String get designSystemDropdownOptionFrontend => 'Frontend';

  @override
  String get designSystemDropdownOptionGrowth => 'Tillväxt';

  @override
  String get designSystemDropdownOptionMobile => 'Mobil';

  @override
  String get designSystemDropdownOptionQa => 'QA';

  @override
  String get designSystemErrorLabel => 'Fel';

  @override
  String get designSystemFileUploadClickLabel => 'Klicka för att ladda upp';

  @override
  String get designSystemFileUploadCompleteLabel => 'Komplett';

  @override
  String get designSystemFileUploadDefaultLabel => 'Standard';

  @override
  String get designSystemFileUploadDragLabel => 'eller dra och släpp';

  @override
  String get designSystemFileUploadDropZoneSectionTitle => 'Nedsläppszon';

  @override
  String get designSystemFileUploadErrorLabel => 'Fel';

  @override
  String get designSystemFileUploadFailedText => 'Uppladdningen misslyckades';

  @override
  String get designSystemFileUploadHintText =>
      'SVG, PNG, JPG eller GIF (max. 800×400px)';

  @override
  String get designSystemFileUploadHoverLabel => 'Hover';

  @override
  String get designSystemFileUploadItemSectionTitle => 'Filobjekt';

  @override
  String get designSystemFileUploadRetryLabel => 'Omprövning';

  @override
  String get designSystemFileUploadUploadingLabel => 'Uppladdning';

  @override
  String get designSystemFilledLabel => 'Fylld';

  @override
  String get designSystemHeaderApiDocumentationLabel => 'API-dokumentation';

  @override
  String get designSystemHeaderBackActionLabel => 'Tillbaka';

  @override
  String get designSystemHeaderDesktopSectionTitle => 'Skrivbord';

  @override
  String get designSystemHeaderHelpActionLabel => 'Hjälp';

  @override
  String get designSystemHeaderMobileSectionTitle => 'Mobil';

  @override
  String get designSystemHeaderNotificationsActionLabel => 'Notiser';

  @override
  String get designSystemHeaderSearchActionLabel => 'Sökning';

  @override
  String get designSystemHorizontalLabel => 'Horisontellt';

  @override
  String get designSystemHoverLabel => 'Hover';

  @override
  String get designSystemInfoLabel => 'Info';

  @override
  String get designSystemInputErrorSample => 'Detta område är obligatoriskt';

  @override
  String get designSystemInputHelperSample => 'Ange ditt namn';

  @override
  String get designSystemInputHintSample => 'Platshållare...';

  @override
  String get designSystemInputLabelSample => 'Etikett';

  @override
  String get designSystemInputVariantsTitle => 'Ingångsvarianter';

  @override
  String get designSystemInputWithErrorLabel => 'Med fel';

  @override
  String get designSystemInputWithHelperLabel => 'Med hjälptext';

  @override
  String get designSystemInputWithIconsLabel => 'Med ikoner';

  @override
  String get designSystemListItemActivatedLabel => 'Aktiverad';

  @override
  String get designSystemListItemOneLineLabel => 'En rad';

  @override
  String get designSystemListItemSubtitleSample => 'Undertext';

  @override
  String get designSystemListItemTitleSample => 'Titel';

  @override
  String get designSystemListItemTwoLinesLabel => 'Två linjer';

  @override
  String get designSystemListItemVariantsTitle => 'Listvarianter';

  @override
  String get designSystemListItemWithDividerLabel => 'Med avskiljare';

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
  String get designSystemNavigationCollapsedLabel => 'Kollapsade';

  @override
  String get designSystemNavigationDailyFilterSectionTitle => 'Daily Filter';

  @override
  String get designSystemNavigationExpandedLabel => 'Utökad';

  @override
  String get designSystemNavigationFilterByBlockLabel => 'Filter per block';

  @override
  String get designSystemNavigationHikingLabel => 'Vandring';

  @override
  String get designSystemNavigationHolidayLabel => 'Semester';

  @override
  String get designSystemNavigationInsightsLabel => 'Insikter';

  @override
  String get designSystemNavigationLottiTasksLabel => 'Lotti-uppgifter';

  @override
  String get designSystemNavigationMyDailyLabel => 'Min dagliga';

  @override
  String get designSystemNavigationNewLabel => 'Nytt';

  @override
  String get designSystemNavigationPlaceholderLabel => 'Platshållare';

  @override
  String get designSystemNavigationSidebarSectionTitle => 'Sidofältsvarianter';

  @override
  String get designSystemNavigationSubComponentsSectionTitle =>
      'Delkomponenter';

  @override
  String get designSystemNavigationTabBarSectionTitle => 'Tabbar-varianter';

  @override
  String get designSystemPressedLabel => 'Pressad';

  @override
  String get designSystemProgressBarChunkyLabel => 'Chunky';

  @override
  String get designSystemProgressBarLabelAndPercentageLabel =>
      'Etikett + Procent';

  @override
  String get designSystemProgressBarLabelOnlyLabel => 'Endast skivbolag';

  @override
  String get designSystemProgressBarOffLabel => 'Av';

  @override
  String get designSystemProgressBarPercentageOnlyLabel => 'Procent';

  @override
  String get designSystemProgressBarQuestBarLabel => 'Uppdragsfältet';

  @override
  String get designSystemProgressBarQuestLabel => 'Megaprismärke';

  @override
  String get designSystemProgressBarSampleLabel => 'Förloppsmätaretikett';

  @override
  String get designSystemRadioButtonLabel => 'Radioknapp';

  @override
  String get designSystemScrollbarSizesTitle => 'Scrollbar-storlekar';

  @override
  String get designSystemSearchClearLabel => 'Rensa sökning';

  @override
  String get designSystemSearchFilledText => 'Lotti-sökningen';

  @override
  String get designSystemSearchHintLabel => 'Typanvändare';

  @override
  String get designSystemSelectedLabel => 'Utvalda';

  @override
  String get designSystemSizeScaleTitle => 'Storleksskala';

  @override
  String get designSystemSmallLabel => 'Liten';

  @override
  String get designSystemSpinnerPlainLabel => 'Plain';

  @override
  String get designSystemSpinnerSkeletonPulseLabel => 'Puls';

  @override
  String get designSystemSpinnerSkeletonsTitle => 'Skelett';

  @override
  String get designSystemSpinnerSkeletonWaveLabel => 'Wave';

  @override
  String get designSystemSpinnerSpinnersTitle => 'Spinners';

  @override
  String get designSystemSpinnerTrackLabel => 'Med spår';

  @override
  String designSystemSplitButtonDropdownSemantics(String label) {
    return 'Öppna $label-alternativ';
  }

  @override
  String get designSystemStateMatrixTitle => 'Tillståndsmatris';

  @override
  String get designSystemSuccessLabel => 'Framgång';

  @override
  String get designSystemTabBarTitle => 'Tabbar';

  @override
  String get designSystemTabHeaderFiltersLabel => 'Filter';

  @override
  String get designSystemTabPendingLabel => 'Väntar';

  @override
  String get designSystemTaskListBlockedLabel => 'Blockerad';

  @override
  String get designSystemTaskListDefaultLabel => 'Standard';

  @override
  String get designSystemTaskListHoverLabel => 'Hover';

  @override
  String get designSystemTaskListItemSectionTitle => 'Uppgiftslistvarianter';

  @override
  String get designSystemTaskListOnHoldLabel => 'På vänt';

  @override
  String get designSystemTaskListOpenLabel => 'Öppet';

  @override
  String get designSystemTaskListPressedLabel => 'Pressad';

  @override
  String get designSystemTaskListSampleTime => '08:00–09:30';

  @override
  String get designSystemTaskListSampleTitle => 'Användartestning';

  @override
  String get designSystemTaskListWithDividerLabel => 'Med avskiljare';

  @override
  String get designSystemTextareaErrorSample => 'Detta område är obligatoriskt';

  @override
  String get designSystemTextareaHelperSample => 'Skriv in ditt meddelande här';

  @override
  String get designSystemTextareaHintSample => 'Skriv något...';

  @override
  String get designSystemTextareaLabelSample => 'Etikett';

  @override
  String get designSystemTextareaVariantsTitle => 'Textarea-varianter';

  @override
  String get designSystemTextareaWithCounterLabel => 'Med räknare';

  @override
  String get designSystemTextareaWithErrorLabel => 'Med fel';

  @override
  String get designSystemTextareaWithHelperLabel => 'Med hjälptext';

  @override
  String get designSystemTieredTextTitle => 'Nivåtext i tre bredder';

  @override
  String get designSystemTimePickerFormatsTitle => 'Tidsformat';

  @override
  String get designSystemTimePickerTwelveHourLabel => '12-timmars';

  @override
  String get designSystemTimePickerTwentyFourHourLabel => '24-timmars';

  @override
  String get designSystemTitleOnlyVariantTitle => 'Endast titelvariant';

  @override
  String get designSystemToastDetailsLabel => 'Meddelandedetaljer';

  @override
  String get designSystemToggleLabel => 'Växlingsetikett';

  @override
  String get designSystemTooltipIconMessageSample =>
      'Hjälpsam information om detta område';

  @override
  String get designSystemTooltipIconVariantsTitle => 'Verktygstips-ikon';

  @override
  String get designSystemUndoLabel => 'Ångra';

  @override
  String get designSystemVariantMatrixTitle => 'Variantmatris';

  @override
  String get designSystemVerticalLabel => 'Vertikalt';

  @override
  String get designSystemWarningLabel => 'Varning';

  @override
  String get designSystemWeeklyCalendarLabel => 'Veckokalender';

  @override
  String get designSystemWithLabelLabel => 'Med skivbolag';

  @override
  String get desktopEmptyStateSelectDashboard =>
      'Välj en instrumentpanel för att visa detaljer';

  @override
  String get desktopEmptyStateSelectProject =>
      'Välj ett projekt för att se detaljer';

  @override
  String get desktopEmptyStateSelectTask =>
      'Välj en uppgift för att visa detaljer';

  @override
  String deviceDeletedSuccess(String deviceName) {
    return '$deviceName borttagen från synkronisering';
  }

  @override
  String get deviceDeleteFailedGeneric =>
      'Enheten kunde inte tas bort. Kontrollera din anslutning och försök igen.';

  @override
  String deviceDeleteQuestion(String deviceName) {
    return 'Ta bort $deviceName från ditt synkroniseringskonto? Enheten loggas ut och måste paras ihop igen innan den kan synkronisera.';
  }

  @override
  String get documentAskClearLine => 'Släpp den här raden';

  @override
  String get documentAskFailed => 'Det gick inte. Dina ord står kvar i fältet.';

  @override
  String get documentAskHint => 'Tryck på en rad eller be om en ändring';

  @override
  String get documentAskLineHint => 'Vad ska ändras här?';

  @override
  String get documentChangeHide => 'Dölj markeringarna';

  @override
  String documentChangeRunning(String model) {
    return '$model arbetar med det';
  }

  @override
  String get documentChangeSee => 'Visa ändringen';

  @override
  String get documentChangeTakenBack => 'Ångrad';

  @override
  String get documentChangeUndoFailed =>
      'Dokumentet har ändrats sedan dess. Gå tillbaka i Versioner i stället.';

  @override
  String documentChatAbout(String title) {
    return 'Om $title';
  }

  @override
  String get documentChatAboutTask => 'Prata om hela uppgiften i stället';

  @override
  String get documentChatOpen => 'Chatt om det här dokumentet';

  @override
  String get documentChatOpenDocument => 'Öppna det';

  @override
  String documentChatWritten(String title) {
    return '”$title” är skrivet.';
  }

  @override
  String get documentDecide => 'Bestäm';

  @override
  String get documentDecideMessage => 'Låt oss bestämma det här.';

  @override
  String get documentEditBold => 'Fet';

  @override
  String get documentEditDiscard => 'Kasta';

  @override
  String get documentEditDiscardMessage =>
      'Det du har skrivit sedan du öppnade försvinner. Dokumentet blir som det var.';

  @override
  String get documentEditDiscardTitle => 'Kasta dina ändringar?';

  @override
  String get documentEditDone => 'Klar';

  @override
  String get documentEditHeading => 'Rubrik';

  @override
  String get documentEditList => 'Lista';

  @override
  String documentHistoryAddedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poster',
      one: '1 post',
    );
    return 'Tillagt från $_temp0';
  }

  @override
  String get documentHistoryClosed => 'Avslutad';

  @override
  String documentHistoryConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meningar bekräftade',
      one: '1 mening bekräftad',
    );
    return '$_temp0';
  }

  @override
  String get documentHistoryFirst => 'Första versionen';

  @override
  String documentHistoryParagraphsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stycken tillagda',
      one: '1 stycke tillagt',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stycken borttagna',
      one: '1 stycke borttaget',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRewritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stycken omskrivna',
      one: '1 stycke omskrivet',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryRenamed(String title) {
    return 'Bytte namn till ”$title”';
  }

  @override
  String documentHistoryRestored(int number) {
    return 'Tillbaka till v$number';
  }

  @override
  String get documentHistoryUnchanged => 'Inga ändringar';

  @override
  String get documentNewNeedHint =>
      'Säg det i en mening: ett brev, en specifikation, mötesanteckningar.';

  @override
  String get documentNewNeedLabel => 'Vad behöver du?';

  @override
  String get documentOpenQuestion => 'Öppen fråga';

  @override
  String get documentProposalChooseModel => 'Välj en modell';

  @override
  String get documentProposalChooseSkill => 'Välj en typ';

  @override
  String documentProposalDefaultValue(String value) {
    return '$value · standard';
  }

  @override
  String get documentProposalDiscuss => 'Diskutera';

  @override
  String documentProposalDiscussMessage(String title) {
    return 'Låt oss gå igenom ”$title” innan du skriver det.';
  }

  @override
  String get documentProposalDismiss => 'Avfärda';

  @override
  String get documentProposalDraftSaved =>
      'Texten är redan skriven. Den behöver bara sparas på uppgiften, utan ett nytt skrivanrop.';

  @override
  String get documentProposalFailed =>
      'Dokumentet kunde inte skrivas. Kontrollera hur det skrivs och försök igen.';

  @override
  String documentProposalImageLabel(int number) {
    return 'Bild $number';
  }

  @override
  String documentProposalImagesHint(int count) {
    return 'Bilder till modellen, upp till $count';
  }

  @override
  String documentProposalOpenQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frågor är fortfarande öppna.',
      one: 'En fråga är fortfarande öppen.',
    );
    return '$_temp0';
  }

  @override
  String get documentProposalOutcomeUnknown =>
      'Det senaste försöket stannade innan texten sparades. Att skriva igen kan kosta pengar igen.';

  @override
  String get documentProposalSkillLabel => 'Typ av dokument';

  @override
  String get documentProposalSourceCategoryKnowledge => 'Kategorins kunskap';

  @override
  String get documentProposalSourceLinkedTasks => 'De länkade uppgifterna';

  @override
  String get documentProposalSourceProject => 'Uppgiftens projekt';

  @override
  String get documentProposalSourcePullRequests => 'Uppgiftens pull requests';

  @override
  String get documentProposalSourcesAlways =>
      'Den här uppgiften och dess logg läses alltid.';

  @override
  String get documentProposalSourcesLabel => 'Vad som läses';

  @override
  String get documentProposalSuggested => 'Föreslaget';

  @override
  String get documentProposalThinkingHint =>
      'Högre nivåer tänker längre: bättre svar, men långsammare och dyrare.';

  @override
  String get documentProposalWrite => 'Skriv det';

  @override
  String get documentProposalWritten => 'Dokumentet är skrivet';

  @override
  String get documentReviewAdded => 'Tillagt i den här versionen';

  @override
  String get documentReviewAfter => 'Efter';

  @override
  String get documentReviewAskForChanges => 'Be om ändringar';

  @override
  String get documentReviewBefore => 'Före';

  @override
  String get documentReviewClose => 'Stäng granskning';

  @override
  String documentReviewCounts(int added, int removed, int rewritten) {
    return '$added tillagda, $removed borttagna, $rewritten omskrivna';
  }

  @override
  String documentReviewNotInVersion(int number) {
    return 'Inte i v$number';
  }

  @override
  String get documentReviewOpen => 'Visa sida vid sida';

  @override
  String get documentReviewRemoved => 'Borttaget i den här versionen';

  @override
  String get documentReviewRewritten => 'Omskrivet i den här versionen';

  @override
  String documentReviewUndo(int number) {
    return 'Återställ v$number';
  }

  @override
  String documentSkillCopyName(String name) {
    return '$name (kopia)';
  }

  @override
  String get documentSkillCreateTitle => 'Ny skrivfärdighet';

  @override
  String get documentSkillCustomizedBadge => 'Anpassad';

  @override
  String get documentSkillDefaultCodingName => 'Specifikation';

  @override
  String get documentSkillDefaultCodingWhen =>
      'Vad som ska byggas, varför, och hur man ser att det är klart. För en människa eller en kodagent som Claude Code eller Codex.';

  @override
  String get documentSkillDefaultEmailName => 'Uppföljningsmejl';

  @override
  String get documentSkillDefaultEmailWhen =>
      'Ett mejl efter ett möte, samtal eller en leverans, klart att skicka.';

  @override
  String get documentSkillDefaultGeneralName => 'Allmänt skrivande';

  @override
  String get documentSkillDefaultGeneralWhen =>
      'När du ber om det: anteckningar, planer, förklaringar och utkast.';

  @override
  String get documentSkillDefaultImageName => 'Bildprompt';

  @override
  String get documentSkillDefaultImageWhen =>
      'En prompt till en AI-bildgenerator, utifrån uppgiften och dess anteckningar.';

  @override
  String get documentSkillDefaultMeetingName => 'Mötesanteckningar';

  @override
  String get documentSkillDefaultMeetingWhen =>
      'En sammanfattning av ett möte eller samtal: beslut, öppna frågor och nästa steg.';

  @override
  String get documentSkillDefaultOnePagerName => 'One-pager';

  @override
  String get documentSkillDefaultOnePagerWhen =>
      'En enda sida som förklarar uppgiften för någon som är ny.';

  @override
  String get documentSkillDefaultStatusName => 'Statusrapport';

  @override
  String get documentSkillDefaultStatusWhen =>
      'Var uppgiften står, för någon utanför: framsteg, risker och vad som kommer härnäst.';

  @override
  String documentSkillDeleteMessage(String name) {
    return '”$name” raderas. Dokument som skrivits med den förblir som de är.';
  }

  @override
  String get documentSkillEditTitle => 'Redigera skrivfärdighet';

  @override
  String get documentSkillGroupBuiltIn => 'Inbyggda';

  @override
  String get documentSkillGroupOwn => 'Dina färdigheter';

  @override
  String get documentSkillInstructionsHelper =>
      'Hur dokumentet skrivs. Sammanfattning och upplägg läggs till åt dig.';

  @override
  String get documentSkillInstructionsLabel => 'Skrivinstruktioner';

  @override
  String get documentSkillModelLabel => 'Skrivmodell';

  @override
  String get documentSkillModelUnavailableBadge =>
      'Modellen är inte tillgänglig';

  @override
  String get documentSkillNameLabel => 'Namn';

  @override
  String get documentSkillNameRequired => 'Ge färdigheten ett namn.';

  @override
  String get documentSkillNotFound =>
      'Den här skrivfärdigheten finns inte längre.';

  @override
  String get documentSkillProfileModelBadge => 'Profilens toppmodell';

  @override
  String get documentSkillResetConfirm => 'Återställ';

  @override
  String documentSkillResetMessage(String name) {
    return 'Dina ändringar i ”$name” går förlorade. Dokument som skrivits med den förblir som de är.';
  }

  @override
  String get documentSkillSyncNote =>
      'Skrivfärdigheter synkas med dina AI-inställningar. Att redigera en kör ingen AI.';

  @override
  String get documentSkillWhenHelper =>
      'Agenten läser detta för att välja färdighet för en förfrågan.';

  @override
  String get documentSkillWhenLabel => 'När den ska användas';

  @override
  String get documentSkillWriteYourself => 'Skriv det själv';

  @override
  String get documentVersionGoBack => 'Gå tillbaka till den här versionen';

  @override
  String documentVersionYouAsked(String text) {
    return 'Du bad om: ”$text”';
  }

  @override
  String documentVersionYouChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du ändrade $count stycken.',
      one: 'Du ändrade 1 stycke.',
    );
    return '$_temp0';
  }

  @override
  String get documentVersionYouRenamed => 'Du ändrade titeln.';

  @override
  String get documentWriterUnnamed => 'Modellen';

  @override
  String get documentWritingHow => 'Hur det skrivs';

  @override
  String documentWritingReads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'läser den här uppgiften och $count källor till',
      one: 'läser den här uppgiften och 1 källa till',
      zero: 'läser den här uppgiften',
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
  String get doneButton => 'Klart';

  @override
  String downloadSizeMegabytes(String megabytes) {
    return '$megabytes MB';
  }

  @override
  String get editLinkTypeFailedMessage =>
      'Relationen kunde inte uppdateras. Försök igen.';

  @override
  String get editMenuTitle => 'Redigering';

  @override
  String get editorDiscardChanges => 'Kasta ändringarna';

  @override
  String get editorInsertDivider => 'Insättningsdelare';

  @override
  String get editorMoreFormatting => 'Mer formatering';

  @override
  String get editorPlaceholder => 'Skriv in anteckningarna…';

  @override
  String get embeddingModelCheckFailed =>
      'Det gick inte att kontrollera modellen på den här enheten.';

  @override
  String get embeddingModelDescription =>
      'Sökning efter betydelse körs på den här enheten. Ladda ner modellen en gång för att använda den.';

  @override
  String get embeddingModelDownloadAction => 'Ladda ner';

  @override
  String get embeddingModelDownloadFailed =>
      'Nedladdningen slutfördes inte. Kontrollera din anslutning och försök igen.';

  @override
  String get embeddingModelDownloading => 'Laddar ner';

  @override
  String embeddingModelDownloadSemantics(String model) {
    return 'Ladda ner $model';
  }

  @override
  String get embeddingModelInstalled => 'På den här enheten';

  @override
  String get embeddingModelRetry => 'Försök igen';

  @override
  String get embeddingModelTerms => 'Gemmas användarvillkor';

  @override
  String get embeddingSelectAll => 'Välj alla';

  @override
  String get embeddingUnselectAll => 'Avmarkera alla';

  @override
  String get enhancedPromptFormPreconfiguredPromptDescription =>
      'Välj bland färdiga promptmallar';

  @override
  String get enterCategoryName => 'Ange kategorinamn';

  @override
  String get entryActionBarAddLinkedTask =>
      'Lägg till en uppgift länkad till den här posten';

  @override
  String get entryActions => 'Åtgärder';

  @override
  String get entryLabelsActionSubtitle =>
      'Tilldela etiketter för att organisera denna post';

  @override
  String get entryLabelsActionTitle => 'Etiketter';

  @override
  String get entryLabelsEditTooltip => 'Redigera etiketter';

  @override
  String get entryLabelsHeaderTitle => 'Etiketter';

  @override
  String get entryLabelsNoLabels => 'Inga etiketter tilldelade';

  @override
  String get entryPlaceCredit =>
      'Ortnamn: GeoNames, CC BY 4.0\nGränser: Overture Maps, OpenStreetMap, ODbL';

  @override
  String get entryTypeLabelAiResponse => 'AI-respons';

  @override
  String get entryTypeLabelCheckIn => 'Avstämning';

  @override
  String get entryTypeLabelChecklist => 'Checklista';

  @override
  String get entryTypeLabelChecklistItem => 'Att göra';

  @override
  String get entryTypeLabelDayPlan => 'Dagsplan';

  @override
  String get entryTypeLabelDocument => 'Dokument';

  @override
  String get entryTypeLabelHabitCompletionEntry => 'Habit';

  @override
  String get entryTypeLabelJournalAudio => 'Ljud';

  @override
  String get entryTypeLabelJournalEntry => 'Text';

  @override
  String get entryTypeLabelJournalEvent => 'Evenemang';

  @override
  String get entryTypeLabelJournalImage => 'Foto';

  @override
  String get entryTypeLabelJournalVideo => 'Video';

  @override
  String get entryTypeLabelListen => 'Musik';

  @override
  String get entryTypeLabelMeasurementEntry => 'Uppmätt';

  @override
  String get entryTypeLabelPerson => 'Person';

  @override
  String get entryTypeLabelPullRequest => 'Pull request';

  @override
  String get entryTypeLabelQuantitativeEntry => 'Hälsa';

  @override
  String get entryTypeLabelSocialPost => 'Inlägg på sociala medier';

  @override
  String get entryTypeLabelSurveyEntry => 'Undersökning';

  @override
  String get entryTypeLabelTask => 'Uppgift';

  @override
  String get entryTypeLabelWorkoutEntry => 'Träning';

  @override
  String get eventAgentAssignHint =>
      'Skriver en sammanfattning utifrån evenemangets foton och notiser med inbyggd AI.';

  @override
  String eventConsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Den får namnet, dina anteckningar, platsen, vilka som var där och $count foton.',
      one: 'Den får namnet, dina anteckningar, platsen, vilka som var där och 1 foto.',
      zero: 'Den får namnet, dina anteckningar, platsen och vilka som var där.',
    );
    return '$_temp0 Det gäller även röstanteckningar, uppgifter och allt annat du lägger till senare, och dina andra agenter kan också läsa det. Med en molnmodell går allt till leverantören.';
  }

  @override
  String get eventConsentLater => 'Låt en agent läsa det';

  @override
  String get eventConsentNoBody =>
      'Inget härifrån går till en modell av sig självt.';

  @override
  String get eventConsentNoTitle => 'Ingen agent för det här evenemanget';

  @override
  String get eventConsentNotNow => 'Inte nu';

  @override
  String get eventConsentTitle => 'Får en agent läsa det här evenemanget?';

  @override
  String get eventConsentYes => 'Ja, den får läsa';

  @override
  String get eventNameLabel => 'Evenemang:';

  @override
  String get eventReportAdd => 'Lägg till';

  @override
  String get eventReportAdding => 'Rapporten ändras…';

  @override
  String get eventReportChange => 'Ändra';

  @override
  String get eventReportChanged =>
      'Rapporten har ändrats under tiden. Försök igen.';

  @override
  String get eventReportClose => 'Avsluta rapporten';

  @override
  String eventReportClosedOn(String date) {
    return 'Avslutad $date';
  }

  @override
  String eventReportClosedOnChanged(String date) {
    return 'Avslutad $date, ändrad sedan dess';
  }

  @override
  String get eventReportCloseHint =>
      'Du säger att rapporten är klar. Du kan fortfarande ändra den senare: varje ändring finns kvar i historiken, och då bekräftar du den igen.';

  @override
  String get eventReportConfirmClose => 'Bekräfta och avsluta';

  @override
  String get eventReportConfirmedByYou => 'Du har sagt att det stämmer.';

  @override
  String get eventReportDeleteMessage =>
      'Rapporten och dess historik tas bort på alla enheter. Dina inspelningar blir kvar.';

  @override
  String get eventReportDeleteTitle => 'Ta bort den här rapporten?';

  @override
  String get eventReportDraft => 'Utkast';

  @override
  String get eventReportEdit => 'Redigera rapporten';

  @override
  String get eventReportFailed => 'Det gick inte. Försök igen.';

  @override
  String get eventReportFromEvent => 'Själva evenemanget';

  @override
  String get eventReportGone => 'Den här rapporten har tagits bort.';

  @override
  String get eventReportKeep => 'Behåll';

  @override
  String get eventReportNoModel =>
      'Ingen AI-modell är inställd för evenemangets kategori. Du kan skriva det själv.';

  @override
  String get eventReportNoSource => 'Inget du har spelat in säger det här.';

  @override
  String get eventReportNothingNew =>
      'Det finns inget nytt att skriva utifrån.';

  @override
  String get eventReportNudge => 'Det har ingen färdig rapport än.';

  @override
  String get eventReportNudgeAction => 'Skriv rapport';

  @override
  String get eventReportOffer =>
      'Hur var det? Säg det i en mening eller i tio. Ju mer du säger, desto längre blir rapporten.';

  @override
  String eventReportPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poster är inte med än.',
      one: '1 post är inte med än.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportRemove => 'Ta bort';

  @override
  String get eventReportSay => 'Säg hur det var';

  @override
  String get eventReportSayChange =>
      'Säg vad som ska ändras: kortare, något bort eller något till.';

  @override
  String get eventReportSentenceTitle => 'Var det här kommer ifrån';

  @override
  String get eventReportShowClosed => 'Läs den avslutade versionen';

  @override
  String get eventReportSourceGone => 'Finns inte längre';

  @override
  String get eventReportTapSentence =>
      'Tryck på en mening för att se var den kommer ifrån.';

  @override
  String get eventReportTitle => 'Rapport';

  @override
  String eventReportToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meningar att kolla',
      one: '1 mening att kolla',
    );
    return '$_temp0';
  }

  @override
  String eventReportUnsourced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count meningar kommer inte från något du har spelat in. Tryck på en för att behålla, ändra eller ta bort den.',
      one: '1 mening kommer inte från något du har spelat in. Tryck på den för att behålla, ändra eller ta bort den.',
    );
    return '$_temp0';
  }

  @override
  String eventReportWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count privata poster hålls utanför, eftersom rapporten inte är privat.',
      one: '1 privat post hålls utanför, eftersom rapporten inte är privat.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportWrite => 'Använd det jag sa senast';

  @override
  String get eventReportWriteByHand => 'Skriv det själv';

  @override
  String get eventReportWriting => 'Rapporten skrivs…';

  @override
  String get eventsAddCoverPhoto => 'Lägg till omslagsfoto';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'Den här händelsens kategori har ingen AI-profil som automatiskt analyserar foton eller transkriberar röstmemon, så dess foton och röstmemon bearbetas inte av sig själva.';

  @override
  String get eventsAutomaticInferenceOff =>
      'Automatisk inferens är avstängd för den här händelsens kategori, så dess foton analyseras inte och dess röstmemon transkriberas inte av sig själva.';

  @override
  String eventsCancelledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inställda',
      one: '1 inställt',
    );
    return '$_temp0';
  }

  @override
  String get eventsChangeCover => 'Byt omslag';

  @override
  String get eventsDeleteEvent => 'Ta bort händelsen';

  @override
  String get eventsEditTitleLabel => 'Redigera evenemangets titel';

  @override
  String get eventsEmptyTitle => 'Inga evenemang än';

  @override
  String get eventsFilterAllExceptCancelled => 'Alla utom inställda';

  @override
  String get eventsFilterToComplete => 'Kvar att färdigställa';

  @override
  String get eventsFilterTooltip => 'Filtrera evenemang';

  @override
  String get eventsFilterWithoutFinalReport => 'Utan färdig rapport';

  @override
  String eventsFromPostAdded(String title) {
    return 'Tillagt i $title';
  }

  @override
  String get eventsFromPostAddFailed => 'Inlägget kunde inte läggas till';

  @override
  String get eventsFromPostAllow => 'Tillåt åtkomst';

  @override
  String get eventsFromPostChooseMore => 'Välj fler';

  @override
  String eventsFromPostChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count valda',
      one: '1 vald',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostFailed => 'Evenemanget kunde inte sparas';

  @override
  String eventsFromPostMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foton kunde inte läggas till',
      one: '1 foto kunde inte läggas till',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostNoAccess => 'Lotti får inte se dina foton.';

  @override
  String get eventsFromPostNoPhotos => 'Inga foton från de här dagarna.';

  @override
  String eventsFromPostOnly(String place) {
    return 'Bara $place';
  }

  @override
  String get eventsFromPostPhotos => 'Foton från då';

  @override
  String eventsFromPostSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Spara evenemang med $count foton',
      one: 'Spara evenemang med 1 foto',
      zero: 'Spara evenemang',
    );
    return '$_temp0';
  }

  @override
  String eventsFromPostSaving(int number, int total) {
    return 'Lägger till foto $number av $total';
  }

  @override
  String get eventsFromPostSayMore => 'Berätta mer';

  @override
  String get eventsFromPostSomeAccess =>
      'Lotti ser bara de foton du har tillåtit.';

  @override
  String get eventsFromPostTell => 'Berätta hur det var';

  @override
  String get eventsFromPostThatDay => 'Den dagen';

  @override
  String get eventsFromPostThreeDays => '± 3 dagar';

  @override
  String get eventsFromPostWeek => '± 1 vecka';

  @override
  String get eventShareAddCaption => 'Lägg till beskrivningen';

  @override
  String eventShareAddPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lägg till $count foton',
      one: 'Lägg till 1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventShareAddTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lägg till $count texter',
      one: 'Lägg till 1 text',
    );
    return '$_temp0';
  }

  @override
  String get eventShareAfterEvent => 'Inspelat efter händelsen';

  @override
  String get eventShareAll => 'Alla';

  @override
  String get eventShareChangeSpot => 'Ändra stället';

  @override
  String get eventShareChooseSpot => 'Välj stället';

  @override
  String get eventShareCredit => 'Skapad med Lotti';

  @override
  String get eventShareCrop => 'Beskär';

  @override
  String eventShareCropTo(String spot) {
    return 'Beskär: $spot';
  }

  @override
  String get eventShareFrameBlurred =>
      'Fotot är inte skarpt nog för att komma närmare.';

  @override
  String get eventShareFrameLarger => 'Större';

  @override
  String get eventShareFramePhoto => 'Zooma in eller beskär';

  @override
  String get eventShareFrameSmaller => 'Mindre';

  @override
  String get eventShareFrameTitle => 'Vad ska synas?';

  @override
  String eventShareGets(Object provider) {
    return '$provider får dina ord, namn på stopp och tider. Inga foton.';
  }

  @override
  String get eventShareHideMap => 'Dölj kartan';

  @override
  String get eventShareHidePeople => 'Utelämna vilka som var med';

  @override
  String get eventShareHideReport => 'Dölj din rapport';

  @override
  String eventShareMoveBefore(String stop, String other) {
    return 'Flytta $stop före $other';
  }

  @override
  String eventShareMoveFirst(Object stop) {
    return 'Flytta $stop först';
  }

  @override
  String eventShareMoveLast(String stop) {
    return 'Flytta $stop sist';
  }

  @override
  String get eventShareNameStop => 'Ge det här stoppet ett namn';

  @override
  String eventShareNameStopAt(String time) {
    return 'Namn på stoppet kl. $time';
  }

  @override
  String get eventShareNoConnection => 'Kräver anslutning';

  @override
  String get eventShareNone => 'Inga';

  @override
  String get eventShareNotWritten => 'Sagt eller importerat';

  @override
  String eventSharePageNumber(int page, int pages) {
    return 'Sida $page av $pages';
  }

  @override
  String eventSharePageOf(int page, int pages) {
    return '$page av $pages';
  }

  @override
  String eventSharePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sidor',
      one: '1 sida',
    );
    return '$_temp0';
  }

  @override
  String get eventSharePause => 'Pausa';

  @override
  String get eventSharePdf => 'PDF';

  @override
  String get eventSharePlay => 'Spela upp';

  @override
  String get eventSharePreview => 'Förhandsvisning';

  @override
  String eventShareProposal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ändringar',
      one: '1 ändring',
    );
    return '$_temp0';
  }

  @override
  String get eventShareRemoveCaption => 'Ta bort beskrivningen';

  @override
  String eventShareRemovePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ta bort $count foton',
      one: 'Ta bort 1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventShareRemoveTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ta bort $count texter',
      one: 'Ta bort 1 text',
    );
    return '$_temp0';
  }

  @override
  String get eventShareReport => 'Din rapport';

  @override
  String get eventShareSave => 'Spara…';

  @override
  String eventShareSaved(String name) {
    return 'Sparat: $name';
  }

  @override
  String get eventShareSayHint => 'Vad ska ändras?';

  @override
  String get eventShareSayNoModel =>
      'Ställ in en AI-modell för den här händelsens kategori för att säga vad som ska ändras.';

  @override
  String get eventShareSayNothing =>
      'Det blev ingen ändring av det. Säg det på ett annat sätt.';

  @override
  String get eventShareShare => 'Dela…';

  @override
  String get eventShareShowMap => 'Visa kartan';

  @override
  String get eventShareShowPeople => 'Säg vilka som var med';

  @override
  String get eventShareShowReport => 'Visa din rapport';

  @override
  String eventShareSlideNumber(int page, int pages) {
    return 'Bild $page av $pages';
  }

  @override
  String get eventShareStory => 'Story';

  @override
  String get eventShareThinking => 'Funderar…';

  @override
  String get eventShareTitle => 'Dela sammanfattning';

  @override
  String get eventShareWhichPhoto => 'Vilket foto?';

  @override
  String get eventShareWholePhoto => 'Visa hela fotot';

  @override
  String eventShareWith(String people) {
    return 'med $people';
  }

  @override
  String get eventShareZoomIn => 'Zooma in';

  @override
  String eventShareZoomInOn(String spot) {
    return 'Zooma in: $spot';
  }

  @override
  String eventsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Om $days dagar',
      one: 'I morgon',
      zero: 'Idag',
    );
    return '$_temp0';
  }

  @override
  String get eventsIntensityClear => 'Tydligt';

  @override
  String get eventsIntensityDeep => 'Djupt';

  @override
  String get eventsIntensityLight => 'Lätt';

  @override
  String get eventsIntensityQuestion => 'Hur starkt kände du det?';

  @override
  String get eventsLanguageLabel => 'Språk';

  @override
  String eventsMetricPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foton',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventsMetricTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppgifter',
      one: '1 uppgift',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewEvent => 'Nytt evenemang';

  @override
  String get eventsNoResults => 'Inga matchande evenemang';

  @override
  String get eventsNoveltyDifferent => 'Lite annorlunda';

  @override
  String get eventsNoveltyFirstTime => 'Första gången';

  @override
  String get eventsNoveltyQuestion => 'Hur nytt var det?';

  @override
  String get eventsNoveltyRoutine => 'Vardag';

  @override
  String get eventsPageTitle => 'Evenemang';

  @override
  String get eventsPeopleAdd => 'Lägg till personer';

  @override
  String get eventsPeopleEdit => 'Redigera personer';

  @override
  String get eventsPeoplePickerTitle => 'Vilka var där?';

  @override
  String get eventsPeopleSaveFailed =>
      'Kunde inte uppdatera vilka som var där.';

  @override
  String get eventsPeopleSection => 'Personer';

  @override
  String get eventsPhotoAnalysisOpen => 'Öppna fotots analys';

  @override
  String get eventsPhotoAnalysisOpenEntry => 'Öppna foto';

  @override
  String get eventsPhotoAnalysisTitle => 'Vad fotot visar';

  @override
  String eventsPhotoPosition(int index, int count) {
    return 'Foto $index av $count';
  }

  @override
  String get eventsPhotosSection => 'Foton';

  @override
  String get eventsPhotoTilesTooltip => 'Fotorutor';

  @override
  String get eventsPlacesNoneDuringEvent =>
      'Ingen plats registrerades mellan händelsens start och slut.';

  @override
  String get eventsPlacesSection => 'Platser';

  @override
  String get eventsPlacesShowAll => 'Visa alla länkade poster';

  @override
  String get eventsProjectAdd => 'Lägg till i projekt';

  @override
  String get eventsProjectEdit => 'Byt projekt';

  @override
  String get eventsProjectSaveFailed =>
      'Kunde inte byta projekt för den här händelsen.';

  @override
  String eventsRatingStarLabel(int starIndex, int totalStars) {
    return 'Ge $starIndex av $totalStars stjärnor';
  }

  @override
  String get eventsRecapAwaitingContent =>
      'Lägg till ett foto eller en notis så visas sammanfattningen här.';

  @override
  String get eventsRecapUnavailable => 'Kunde inte ladda sammanfattningen.';

  @override
  String get eventsSearchHint => 'Sök evenemang';

  @override
  String get eventsSectionUpcoming => 'Kommande';

  @override
  String get eventsStatusCancelled => 'Inställt';

  @override
  String get eventsStatusCompleted => 'Färdigställd';

  @override
  String get eventsStatusMissed => 'Missade';

  @override
  String get eventsStatusOngoing => 'Pågående';

  @override
  String get eventsStatusPickerTitle => 'Status';

  @override
  String get eventsStatusPlanned => 'Planerat';

  @override
  String get eventsStatusPostponed => 'Uppskjuten';

  @override
  String get eventsStatusRescheduled => 'Ombokad';

  @override
  String get eventsStatusTentative => 'Preliminärt';

  @override
  String get eventsSummaryTitle => 'Sammanfattning';

  @override
  String get eventsTasksSection => 'Uppgifter';

  @override
  String get eventsTimelineEmpty =>
      'Lägg till foton, anteckningar eller ett röstmeddelande';

  @override
  String get eventsTimelineNote => 'Anteckning';

  @override
  String get eventsTimelinePhoto => 'Foto';

  @override
  String get eventsTimelineSection => 'Tidslinje';

  @override
  String get eventsTimelineTimeRecording => 'Tidsregistrering';

  @override
  String get eventsTitleHint => 'Evenemangstitel';

  @override
  String get eventsVoiceNote => 'Röstmeddelande';

  @override
  String get favoriteLabel => 'Favorit';

  @override
  String get fileMenuNewEllipsis => 'Nytt ...';

  @override
  String get fileMenuNewEntry => 'Ny del';

  @override
  String get fileMenuNewScreenshot => 'Skärmdump';

  @override
  String get fileMenuNewTask => 'Uppgift';

  @override
  String get fileMenuTitle => 'Fil';

  @override
  String get filterSelectionNoMatches => 'Inga matcher';

  @override
  String get frontChatActionFailed => 'Det gick inte. Försök igen.';

  @override
  String frontChatArchivedRow(int count) {
    return 'Arkiverade chattar · $count';
  }

  @override
  String get frontChatArchivedToast => 'Chatten arkiverad.';

  @override
  String frontChatCategoryChip(String name) {
    return 'Kategori för den här chatten: $name';
  }

  @override
  String get frontChatCategoryEverything => 'Allt';

  @override
  String get frontChatCategorySheetBody =>
      'Från och med nu bygger svaren i den här chatten bara på den här kategorin.';

  @override
  String get frontChatCategorySheetMention =>
      'Skriver du @ i ett meddelande avgränsar du bara just den frågan.';

  @override
  String get frontChatCategorySheetTitle => 'Chatt i en kategori';

  @override
  String get frontChatCompanionShow => 'Visa följeslagare';

  @override
  String get frontChatDeleteExplanation =>
      'Radera den här chatten? Dess meddelanden döljs på alla enheter men raderas inte. Det du har sparat från chatten stannar där det är.';

  @override
  String get frontChatDraftNext => 'Nästa utkast';

  @override
  String frontChatDraftPage(int page, int count) {
    return '$page/$count';
  }

  @override
  String frontChatDraftPageLabel(int page, int count) {
    return 'Utkast $page av $count';
  }

  @override
  String get frontChatDraftPrevious => 'Föregående utkast';

  @override
  String get frontChatDrawerClose => 'Stäng chattar';

  @override
  String get frontChatEmpty =>
      'Fråga om en uppgift, ett mål, ett projekt eller en person, eller berätta vad som hänt. Rätt agent svarar, och inget arkiveras förrän du trycker.';

  @override
  String get frontChatFailedAuthentication =>
      'Din AI-leverantör avvisade API-nyckeln. Kontrollera den i Inställningar.';

  @override
  String get frontChatFailedNetwork =>
      'Det gick inte att nå din AI-leverantör. Kontrollera din anslutning och försök sedan igen.';

  @override
  String get frontChatFailedNoAnswer =>
      'Följeslagaren blev inte klar med svaret. Försök igen eller säg det på ett annat sätt.';

  @override
  String get frontChatFailedNoModel =>
      'Ingen AI-modell är inställd för följeslagaren. Välj en i Inställningar.';

  @override
  String get frontChatFailedProvider =>
      'Din AI-leverantör svarade med ett fel. Försök igen om en stund.';

  @override
  String get frontChatFailedRateLimit =>
      'Din AI-leverantör begränsar förfrågningar just nu. Vänta en stund och försök sedan igen.';

  @override
  String get frontChatFailedTimeout =>
      'Din AI-leverantör tog för lång tid på sig att svara. Försök igen.';

  @override
  String frontChatInboxChip(int count) {
    return 'Inkorg $count';
  }

  @override
  String get frontChatInboxEmpty => 'Inget väntar på dig.';

  @override
  String get frontChatInboxTitle => 'Inkorg';

  @override
  String get frontChatMessageActions => 'Meddelandeåtgärder';

  @override
  String get frontChatMessageBusy => 'Arbetar fortfarande med det';

  @override
  String get frontChatMessageBusyHint =>
      'Stoppa följeslagaren först för att redigera det.';

  @override
  String get frontChatMessageCopied => 'Meddelandet kopierat';

  @override
  String get frontChatMessageCopy => 'Kopiera';

  @override
  String get frontChatMessageEdit => 'Redigera';

  @override
  String frontChatMessageSentAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get frontChatMessageStopped => 'Stoppad';

  @override
  String get frontChatNoChats =>
      'Inga chattar än. Fråga något för att starta en.';

  @override
  String get frontChatNoMatchingChats => 'Ingen chattitel matchar.';

  @override
  String get frontChatOlder => 'Äldre';

  @override
  String get frontChatOpen => 'Fråga följeslagaren';

  @override
  String get frontChatPlaceholder => 'Fråga vad som helst…';

  @override
  String frontChatPlaceholderScoped(String category) {
    return 'Fråga om $category…';
  }

  @override
  String get frontChatPrevious7Days => 'Senaste 7 dagarna';

  @override
  String frontChatProfileChanged(String profile) {
    return 'Följeslagaren använder nu $profile';
  }

  @override
  String get frontChatProfileFollowsDefault =>
      'Följeslagaren följer nu standardprofilen från Inställningar';

  @override
  String get frontChatProfileMenuItem => 'AI-profil';

  @override
  String get frontChatProfileUseDefault => 'Standard från Inställningar';

  @override
  String get frontChatReplayAnswer => 'Säg det igen';

  @override
  String get frontChatResponding => 'Letar efter den som vet…';

  @override
  String get frontChatRowMenuHint => 'Chattåtgärder';

  @override
  String get frontChatSearchChats => 'Sök i chattar';

  @override
  String get frontChatSpokenAnswers => 'Upplästa svar';

  @override
  String get frontChatStarterDueToday => 'Vad ska vara klart i dag?';

  @override
  String get frontChatStarterOverdue => 'Vad är försenat?';

  @override
  String get frontChatStarterThisWeek =>
      'Vad har jag jobbat med den här veckan?';

  @override
  String get frontChatTitle => 'Följeslagare';

  @override
  String get frontChatYesterday => 'Igår';

  @override
  String frontDayPlanMore(int count) {
    return '$count till';
  }

  @override
  String get frontDoorActionFailed => 'Det gick inte igenom.';

  @override
  String get frontDoorAnswerHidden =>
      'Dolt: det bygger på något du inte längre kan se.';

  @override
  String frontDoorAttribution(String owner) {
    return 'Från $owner';
  }

  @override
  String frontDoorAwaitingReply(String owner) {
    return '$owner svarar fortfarande…';
  }

  @override
  String get frontDoorChangeDay => 'Ändra idag';

  @override
  String get frontDoorCoverRequested => 'omslag begärt';

  @override
  String get frontDoorDayPlanned => 'Dagens plan ändrad';

  @override
  String get frontDoorDayProposal => 'Ändra dagens plan?';

  @override
  String get frontDoorDeclined => 'Inte sparat';

  @override
  String get frontDoorEventCreated => 'Gjort till ett evenemang';

  @override
  String frontDoorFailed(String owner) {
    return 'Det gick inte att fråga $owner.';
  }

  @override
  String get frontDoorFile => 'Spara';

  @override
  String frontDoorFiledUnder(String owner) {
    return 'Sparat under $owner';
  }

  @override
  String get frontDoorFromJournal => 'Från din journal';

  @override
  String get frontDoorInbox => 'Vart ska det här?';

  @override
  String get frontDoorInboxInstead => 'Vart ska det här i stället?';

  @override
  String get frontDoorIncomplete => 'kan vara ofullständigt';

  @override
  String frontDoorInferenceUnavailable(String owner) {
    return '$owner har ingen fungerande AI-inställning.';
  }

  @override
  String get frontDoorJournalUnavailable =>
      'Ingen AI-inställning kan svara utifrån din journal.';

  @override
  String get frontDoorKindGoal => 'målet';

  @override
  String get frontDoorKindOther => 'det här';

  @override
  String get frontDoorKindPerson => 'personen';

  @override
  String get frontDoorKindProject => 'projektet';

  @override
  String get frontDoorKindTask => 'uppgiften';

  @override
  String get frontDoorLeaveIt => 'Låt det vara, inget skapas';

  @override
  String get frontDoorLeft => 'Lämnat här i tråden';

  @override
  String get frontDoorMakeEvent => 'Gör till ett evenemang';

  @override
  String get frontDoorMakeEventHint =>
      'Ett preliminärt evenemang med dina ord som titel';

  @override
  String get frontDoorMakePrompt => 'Uppgift med specifikation';

  @override
  String get frontDoorMakePromptHint =>
      'En uppgift och en specifikation av dina ord';

  @override
  String get frontDoorMakeTask => 'Gör till en uppgift';

  @override
  String get frontDoorMakeTaskHint => 'En uppgift av dina ord, efter några val';

  @override
  String get frontDoorNewProject => 'Nytt projekt…';

  @override
  String get frontDoorNewProjectHint => 'Öppnar ett nytt projekt med dina ord';

  @override
  String frontDoorNoAgent(String owner) {
    return '$owner har ännu ingen agent att fråga.';
  }

  @override
  String get frontDoorNoDoor => 'Det finns ännu ingenstans att ta det här.';

  @override
  String get frontDoorNotThis => 'Någon annanstans';

  @override
  String get frontDoorOpen => 'Öppna';

  @override
  String get frontDoorProjectCreated => 'Gjort till ett projekt';

  @override
  String get frontDoorPromptRequested => 'specifikation begärd';

  @override
  String frontDoorProposal(String owner) {
    return 'Spara under $owner?';
  }

  @override
  String get frontDoorSavedAsNote => 'Sparat som anteckning';

  @override
  String get frontDoorSaveNote => 'Spara som anteckning';

  @override
  String get frontDoorSaveNoteHint => 'Behåller dina ord som de är';

  @override
  String get frontDoorSearchingJournal => 'Söker i din journal…';

  @override
  String get frontDoorSources => 'Källor';

  @override
  String get frontDoorStartGoal => 'Starta ett mål…';

  @override
  String get frontDoorStartGoalHint => 'Öppnar målguiden med dina ord';

  @override
  String get frontDoorSuggested => 'Föreslaget';

  @override
  String get frontDoorSummaryBased => 'från sammanfattningar';

  @override
  String get frontDoorTaskCreated => 'Gjort till en uppgift';

  @override
  String get frontDoorTryAgain => 'Försök igen';

  @override
  String get frontDoorUndo => 'Ångra';

  @override
  String frontDoorUnfiled(String owner) {
    return 'Borttaget ur $owner. Spara igen?';
  }

  @override
  String frontDoorWalking(String owner) {
    return 'Frågar $owner…';
  }

  @override
  String frontDueSectionOverdueAndThrough(String date) {
    return 'Försenade uppgifter och uppgifter som förfaller senast $date';
  }

  @override
  String get frontDueSectionOverdueAndToday =>
      'Försenade uppgifter och uppgifter som förfaller i dag';

  @override
  String frontDueSectionThrough(String date) {
    return 'Förfaller senast $date';
  }

  @override
  String get frontLoggedTimeExpand => 'Förstora diagrammet';

  @override
  String get frontPreviewCoverDrawing => 'Ritar omslaget…';

  @override
  String get frontPreviewCoverFailed => 'Omslaget kunde inte ritas';

  @override
  String get frontPreviewPromptFailed => 'Specifikationen kunde inte skrivas';

  @override
  String get frontPreviewPromptToReview =>
      'Specifikationen väntar på din granskning i uppgiften';

  @override
  String get frontPreviewPromptWriting => 'Skriver specifikationen…';

  @override
  String get frontPullRequestsLinesAdded => 'Tillagda rader';

  @override
  String get frontPullRequestsLinesDeleted => 'Borttagna rader';

  @override
  String get frontTaskActions => 'Uppgiftsåtgärder';

  @override
  String get frontTaskChangeStatus => 'Ändra status…';

  @override
  String get frontTaskCreatedSpoken =>
      'Så där, raring, jag har skapat uppgiften.';

  @override
  String get frontTaskMoveToProject => 'Flytta till projekt…';

  @override
  String get frontTaskReschedule => 'Flytta datum…';

  @override
  String get frontTaskSetupAsk => 'Det här hörde jag. Vill du ändra något?';

  @override
  String get frontTaskSetupAskPlain =>
      'Vill du ställa in något innan jag skapar den?';

  @override
  String get frontTaskSetupCover => 'Omslag';

  @override
  String get frontTaskSetupCoverGenerate => 'Generera omslag';

  @override
  String get frontTaskSetupCreate => 'Skapa uppgift';

  @override
  String get frontTaskSetupNoCover => 'Inget omslag';

  @override
  String get frontTaskSetupPickDate => 'Välj ett datum…';

  @override
  String get frontTaskSetupToday => 'I dag';

  @override
  String get frontTaskSetupTomorrow => 'I morgon';

  @override
  String get geminiThinkingModeHighDescription =>
      'Djupaste resonemang; kan öka latens och kostnad.';

  @override
  String get geminiThinkingModeHighLabel => 'Högt';

  @override
  String get geminiThinkingModeLowDescription =>
      'Låg logik för snabba vardagspromptar.';

  @override
  String get geminiThinkingModeLowLabel => 'Lågt';

  @override
  String get geminiThinkingModeMediumDescription =>
      'Balanserat resonemang för mer noggranna svar.';

  @override
  String get geminiThinkingModeMediumLabel => 'Medium';

  @override
  String get geminiThinkingModeMinimalDescription =>
      'Snabbaste inställning; Gemini kan fortfarande tänka kort på komplexa uppmaningar.';

  @override
  String get geminiThinkingModeMinimalLabel => 'Minimal';

  @override
  String get generateCoverArt => 'Generera omslagskonst';

  @override
  String get generateCoverArtSubtitle => 'Skapa bild från röstbeskrivning';

  @override
  String githubAlsoLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kopplad även till $count andra uppgifter',
      one: 'Kopplad även till en annan uppgift',
    );
    return '$_temp0';
  }

  @override
  String githubAlsoLinkedTo(String title) {
    return 'Kopplad även till ”$title”';
  }

  @override
  String get githubChangeOwed =>
      'Sparat på den här enheten. Det gick inte att skicka till dina andra enheter än; Lotti försöker igen vid nästa start.';

  @override
  String get githubCheckOtherDevices => 'Kolla mina andra enheter';

  @override
  String githubChecksFailing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kontroller misslyckades',
      one: '1 kontroll misslyckades',
    );
    return '$_temp0';
  }

  @override
  String get githubChecksHidden =>
      'CI kan vara ofullständig: token kan inte läsa kontroller';

  @override
  String get githubChecksPassing => 'Kontroller godkända';

  @override
  String githubChecksProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed av $total kontroller klara',
      one: '$completed av 1 kontroll klar',
    );
    return '$_temp0';
  }

  @override
  String get githubConnectButton => 'Anslut';

  @override
  String githubConnectedAs(String login) {
    return 'Ansluten som @$login';
  }

  @override
  String githubConnectedToast(String login) {
    return 'Ansluten till GitHub som @$login';
  }

  @override
  String get githubConnectSaveFailed =>
      'GitHub godkände den, men Lotti kunde inte spara den i enhetens nyckelring. Försök igen.';

  @override
  String get githubConnectSaveFailedTitle => 'Token sparades inte';

  @override
  String get githubCreateTokenButton => 'Skapa en token på GitHub';

  @override
  String get githubCreateTokenOpenFailed =>
      'Skapa token på github.com under Settings → Developer settings → Personal access tokens.';

  @override
  String get githubCreateTokenOpenFailedTitle => 'Din webbläsare öppnades inte';

  @override
  String get githubDescriptionHeading => 'Beskrivning';

  @override
  String get githubDisconnectButton => 'Koppla från';

  @override
  String get githubDisconnectedToast => 'Frånkopplad från GitHub';

  @override
  String get githubDisconnectFailed =>
      'Den här enheten kunde inte ta bort token. Försök igen.';

  @override
  String get githubDisconnectFailedTitle => 'Token togs inte bort';

  @override
  String get githubFailureForbidden =>
      'Din token får inte läsa det här. Kontrollera dess behörigheter.';

  @override
  String get githubFailureInvalidResponse =>
      'GitHub skickade ett svar som Lotti inte kunde läsa.';

  @override
  String get githubFailureNotFound =>
      'Hittades inte, eller så kan din token inte se det här repot.';

  @override
  String get githubFailureNoToken =>
      'Lägg först till din GitHub-token under Inställningar → Avancerade inställningar → GitHub.';

  @override
  String get githubFailureOffline =>
      'Det gick inte att nå GitHub. Kontrollera din anslutning.';

  @override
  String githubFailureRateLimited(String time) {
    return 'GitHubs gräns för förfrågningar är nådd. Lotti frågar igen efter $time.';
  }

  @override
  String get githubFailureRateLimitedLater =>
      'GitHubs gräns för förfrågningar är nådd. Försök igen senare.';

  @override
  String get githubFailureServer =>
      'GitHub hade ett problem. Försök igen senare.';

  @override
  String get githubFailureUnauthorized =>
      'GitHub avvisade din token. Den kan ha gått ut eller återkallats.';

  @override
  String get githubImageActions => 'Bildåtgärder';

  @override
  String get githubImageAdded => 'Bilden har lagts till i uppgiften';

  @override
  String get githubImageAddFailed =>
      'Bilden kunde inte läggas till i uppgiften.';

  @override
  String get githubImageAddToTask => 'Lägg till i uppgiften';

  @override
  String githubImageLoading(String host) {
    return 'Laddar bild från $host';
  }

  @override
  String githubImageUnavailable(String host) {
    return 'Bilden från $host kunde inte laddas';
  }

  @override
  String get githubImageViewFullSize => 'Visa i full storlek';

  @override
  String get githubLinkAlreadyLinked =>
      'Den här pull requesten är redan kopplad till den här uppgiften.';

  @override
  String get githubLinkButton => 'Koppla';

  @override
  String githubLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Den här pull requesten är redan kopplad till $count andra uppgifter. Vill du koppla den till den här uppgiften också?',
      one: 'Den här pull requesten är redan kopplad till en annan uppgift. Vill du koppla den till den här uppgiften också?',
    );
    return '$_temp0';
  }

  @override
  String githubLinkedElsewhereNamed(String title) {
    return 'Den här pull requesten är redan kopplad till ”$title”. Vill du koppla den till den här uppgiften också?';
  }

  @override
  String get githubLinkElsewhereDecline => 'Koppla inte';

  @override
  String get githubLinkHereToo => 'Koppla även här';

  @override
  String get githubLinkNotAPullRequest => 'Det är inte en pull request.';

  @override
  String get githubLinkNotGitHub => 'Det är inte en länk till github.com.';

  @override
  String get githubLinkNotStored =>
      'Kopplingen kunde inte sparas. Försök igen.';

  @override
  String get githubLinkPullRequestTitle => 'Koppla en pull request';

  @override
  String get githubLinkUrlHint => 'https://github.com/agare/repo/pull/123';

  @override
  String get githubLinkUrlLabel => 'URL eller ägare/repo#123';

  @override
  String get githubMergeBehind => 'Efter basgrenen';

  @override
  String get githubMergeBlocked => 'Blockerad av grenregler';

  @override
  String get githubMergeConflicts => 'Sammanfogningskonflikter';

  @override
  String get githubNoDescription =>
      'Den här pull requesten har ingen beskrivning.';

  @override
  String get githubNoSummaryYet => 'Inte sammanfattad än.';

  @override
  String get githubNoTokenFromOtherDevices =>
      'Ingen token har kommit från dina andra enheter än. Använd ”Skicka till mina andra enheter” på en enhet som har en.';

  @override
  String get githubNotRefreshed => 'Kunde inte uppdatera';

  @override
  String get githubNotRefreshedYet => 'Inte uppdaterad än';

  @override
  String get githubOpenOnGitHub => 'Öppna på GitHub';

  @override
  String githubPickerEmpty(String repository) {
    return 'Ingen öppen pull request i $repository finns kvar att koppla.';
  }

  @override
  String get githubPickerLinking => 'Kopplar pull request';

  @override
  String get githubPickerLoading => 'Läser in öppna pull requests';

  @override
  String get githubPickerNoRepository =>
      'Tilldela kategorin för den här uppgiften ett GitHub-repo för att välja bland dess öppna pull requests.';

  @override
  String githubPickerOpenIn(String repository) {
    return 'Eller välj en från $repository';
  }

  @override
  String get githubPullRequestActions => 'Åtgärder för pull request';

  @override
  String githubPullRequestSize(int additions, int deletions) {
    return '$additions rader tillagda, $deletions borttagna';
  }

  @override
  String get githubPullRequestsTitle => 'Pull requests';

  @override
  String get githubRefreshingPullRequest => 'Uppdaterar pull request';

  @override
  String get githubRefreshPullRequest => 'Uppdatera pull request';

  @override
  String get githubRepositoryHelper =>
      'agare/repo, eller repots länk på github.com';

  @override
  String get githubRepositoryHint => 'agare/repo';

  @override
  String get githubRepositoryInvalid =>
      'Inte ett GitHub-repo. Skriv agare/repo.';

  @override
  String get githubRepositoryLabel => 'Repo';

  @override
  String get githubRepositorySectionDescription =>
      'Repot som den här kategorins uppgifter arbetar i. När du kopplar en pull request till en av dem kan du välja bland repots öppna pull requests.';

  @override
  String get githubRepositorySectionTitle => 'GitHub';

  @override
  String get githubReviewApproved => 'Godkänd';

  @override
  String get githubReviewChangesRequested => 'Ändringar begärda';

  @override
  String get githubReviewPending => 'Granskning begärd';

  @override
  String get githubSendFailed =>
      'Det gick inte att skicka till dina andra enheter. Försök igen.';

  @override
  String get githubSendToOtherDevices => 'Skicka till mina andra enheter';

  @override
  String get githubSentToOtherDevices =>
      'Skickat. Dina andra enheter hämtar den vid nästa synkronisering.';

  @override
  String get githubStatusClosed => 'Stängd';

  @override
  String get githubStatusDraft => 'Utkast';

  @override
  String get githubStatusMerged => 'Sammanfogad';

  @override
  String get githubStatusOpen => 'Öppen';

  @override
  String get githubSummarize => 'Sammanfatta';

  @override
  String get githubSummarizeAgain => 'Sammanfatta igen';

  @override
  String get githubSummarizing => 'Skriver sammanfattningen';

  @override
  String get githubSummaryAutomaticOff =>
      'Automatiska sammanfattningar är avstängda för den här uppgiftens kategori. Tryck på Sammanfatta för att skriva en.';

  @override
  String get githubSummaryBusy => 'En sammanfattning skrivs redan.';

  @override
  String get githubSummaryFailed =>
      'Sammanfattningen kunde inte skrivas. Försök igen.';

  @override
  String get githubSummaryHeading => 'Kort sagt';

  @override
  String get githubSummaryNoModel =>
      'Det finns ingen modell inställd för den här uppgiftens agent, så inget kan skriva sammanfattningen.';

  @override
  String get githubSummaryOnNextRefresh =>
      'En sammanfattning skrivs nästa gång den här pull requesten uppdateras, eller sammanfatta den nu.';

  @override
  String get githubTokenChecksCaveat =>
      'CI-kontroller i privata repon kan vara ofullständiga: GitHub ger inte dessa tokens åtkomst till check runs.';

  @override
  String get githubTokenHide => 'Dölj token';

  @override
  String get githubTokenIntro =>
      'Lotti läser de pull requests du kopplar till uppgifter med en skrivskyddad token från ditt GitHub-konto. Skapa den på GitHub – behörigheterna är redan ifyllda. Välj dina repon och klistra in token här.';

  @override
  String get githubTokenLabel => 'Personlig åtkomsttoken';

  @override
  String get githubTokenPrivacy =>
      'Token synkas end-to-end-krypterad till dina andra enheter. Lotti använder den bara för förfrågningar till api.github.com.';

  @override
  String get githubTokenShow => 'Visa token';

  @override
  String get githubTrackPullRequests => 'Spårning av pull requests';

  @override
  String get githubTrackPullRequestsHint =>
      'Lägger till ett avsnitt för de pull requests som genomför den här uppgiften.';

  @override
  String get githubUnlinkPullRequest => 'Koppla bort pull request';

  @override
  String get goalAddMenuTitle => 'Lägg till i det här målet';

  @override
  String get goalAddWriteCheckIn => 'Skriv en avstämning';

  @override
  String get goalAssessmentHistoryTitle => 'Dagliga reflektioner';

  @override
  String get goalAssessmentImproving => 'Förbättras';

  @override
  String get goalAssessmentMeasuredReadOnly =>
      'Uppmätt av Lotti — den här delen är inte redigerbar.';

  @override
  String get goalAssessmentMeasuredTitle => 'Vad Lotti mätte';

  @override
  String get goalAssessmentMet => 'Uppfyllt';

  @override
  String get goalAssessmentMissed => 'Ej uppfyllt';

  @override
  String get goalAssessmentMixed => 'Blandat';

  @override
  String get goalAssessmentNote => 'Obs (valfritt)';

  @override
  String get goalAssessmentPerDimension =>
      'Betygsätt individuella dimensioner (valfritt)';

  @override
  String get goalAssessmentRecorded => 'Inspelad';

  @override
  String goalAssessmentRecordFor(String dayName) {
    return 'Rekord för $dayName';
  }

  @override
  String get goalAssessmentReflectToday => 'Reflektera över idag';

  @override
  String goalAssessmentSpecVersion(int version) {
    return 'Mål v$version tillämpat';
  }

  @override
  String goalAssessmentSuggestedProvenance(String agentName) {
    return 'Föreslaget av $agentName och accepterat av dig';
  }

  @override
  String get goalAssessmentSuggestedProvenanceGeneric =>
      'Föreslaget av din målagent och accepterat av dig';

  @override
  String get goalAssessmentSuggestionHint =>
      'Föreslaget utifrån det uppmätta — ändra det om du inte håller med.';

  @override
  String get goalAssessmentUserProvenance => 'Betygsatt av dig';

  @override
  String get goalAssessmentVerdictTitle => 'Hur gick dagen?';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent % av målet';
  }

  @override
  String goalBannerHiddenFromBar(String countdown) {
    return 'Dold från bannerfältet · tillbaka om $countdown';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Målbanner för $goalTitle';
  }

  @override
  String goalBufferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagars marginal',
      one: '1 dags marginal',
      zero: 'Marginalen tar slut idag',
    );
    return '$_temp0';
  }

  @override
  String get goalCharterAdd => 'Skriv om det här målet';

  @override
  String get goalCharterHint =>
      'Vad är det här målet till för, vad är viktigt för dig, och hur ska din coach arbeta med dig? Till exempel: ställ en guidad fråga till mig varje morgon.';

  @override
  String get goalCharterOverBudget =>
      'Din coach kan bara läsa den första delen. Korta ner eller slå ihop anteckningar så att allt blir läst.';

  @override
  String get goalCharterRecord => 'Prata om det här målet';

  @override
  String get goalCharterRecordingKept =>
      'Det gick inte att lägga till i det här målet. Din inspelning är sparad i loggboken.';

  @override
  String get goalCharterSaveFailed => 'Det sparades inte. Försök igen.';

  @override
  String get goalCharterTitle => 'Om det här målet';

  @override
  String get goalChartSevenDayAverage => '7-dagarsgenomsnitt';

  @override
  String get goalChartStepsDaily => 'Steg';

  @override
  String get goalChartStepsPerDay => 'Steg per dag';

  @override
  String goalChatEmpty(String agentName) {
    return 'Starta en konversation med $agentName.';
  }

  @override
  String get goalChatFailed => 'Det skickades inte.';

  @override
  String get goalChatHistoryError =>
      'Det går inte att läsa in konversationen just nu.';

  @override
  String goalChatMessageFooter(Object author, Object time) {
    return '$author · $time';
  }

  @override
  String goalChatMessageSemantics(String author, String time, String message) {
    return '$author, $time: $message';
  }

  @override
  String get goalChatPageTitle => 'Konversation';

  @override
  String goalChatPlaceholder(String agentName) {
    return 'Prata med $agentName…';
  }

  @override
  String goalChatResponding(String agentName) {
    return '$agentName svarar…';
  }

  @override
  String goalChatTalkTo(String agentName) {
    return 'Prata med $agentName';
  }

  @override
  String get goalChatTalkToAgent => 'Prata med agenten';

  @override
  String get goalChatTalkToCoach => 'Prata med din coach';

  @override
  String get goalChatYou => 'Du';

  @override
  String get goalCheckInAddTime => 'Lägg till tid';

  @override
  String get goalCheckInAddVoiceNote => 'Lägg till en röstanteckning';

  @override
  String get goalCheckInClose => 'Stäng';

  @override
  String get goalCheckInDayAction => 'Flytta inspelning';

  @override
  String get goalCheckInDayChange => 'Ändra vilken dag avstämningen gäller';

  @override
  String get goalCheckInDayRecorded => 'Dagen då det spelades in';

  @override
  String get goalCheckInDayTitle => 'Vilken dag?';

  @override
  String goalCheckInDimensionsRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dimensioner betygsatta',
      one: '1 dimension betygsatt',
    );
    return '$_temp0';
  }

  @override
  String get goalCheckInDiscardDraft => 'Släng utkast';

  @override
  String get goalCheckInDraftLocal =>
      'När du stänger sparas utkastet på den här enheten.';

  @override
  String get goalCheckInDraftRestored => 'Utkast återställt';

  @override
  String get goalCheckInHideTimer => 'Dölj timer';

  @override
  String get goalCheckInKindNote => 'Anteckning';

  @override
  String get goalCheckInKindReflection => 'Daglig reflektion';

  @override
  String get goalCheckInKindVoice => 'Röstavstämning';

  @override
  String goalCheckInMinutes(int count) {
    return '$count min';
  }

  @override
  String get goalCheckInNoteKeptSeparate =>
      'Hålls skild från din skrivna anteckning';

  @override
  String goalCheckInRecordedOn(String date, String time) {
    return 'Inspelat $date, $time';
  }

  @override
  String get goalCheckInRecorderBusyBody =>
      'Stoppa den här så sparas den där den startades. Sedan kan du prata.';

  @override
  String get goalCheckInSave => 'Spara avstämning';

  @override
  String get goalCheckInsEmptyInvitation =>
      'Berätta för din coach vad som faktiskt pågår — trettio sekunder, med dina egna ord, när det känns värt det.';

  @override
  String get goalCheckInSessionEdit => 'Ändra tid';

  @override
  String get goalCheckInSessionPause => 'Pausa';

  @override
  String goalCheckInSessionPaused(String elapsed) {
    return 'Pausad · $elapsed';
  }

  @override
  String get goalCheckInSessionResume => 'Fortsätt';

  @override
  String goalCheckInSessionRunning(String elapsed) {
    return 'Reflekterar · $elapsed';
  }

  @override
  String get goalCheckInShowTimer => 'Visa timer';

  @override
  String get goalCheckInsLoadFailed => 'Dina avstämningar kunde inte laddas.';

  @override
  String get goalCheckInsSeeAll => 'Visa alla avstämningar';

  @override
  String get goalCheckInsTitle => 'Avstämningar';

  @override
  String goalCheckInsTitleWithCount(int count) {
    return 'Avstämningar · $count';
  }

  @override
  String get goalCheckInStopRunning => 'Stoppa den inspelningen';

  @override
  String get goalCheckInTimeQuickPickHint =>
      'Hur lång tid tog den här avstämningen?';

  @override
  String goalCheckInTimeSemanticsLabel(String label) {
    return 'Tid som lagts: $label';
  }

  @override
  String get goalCheckInTimeSpentTitle => 'Tid som lagts';

  @override
  String goalCheckInTimeSpentValue(String label) {
    return 'Tid som lagts · $label';
  }

  @override
  String get goalCheckInTranscriptionOff =>
      'Automatiska uppdateringar är av för det här målet, så din avstämning transkriberades inte. Tryck på Försök igen för att transkribera den nu.';

  @override
  String get goalCheckInUnderAMinute => '< 1 min';

  @override
  String get goalCheckInWritePlaceholder => 'Vad pågår?';

  @override
  String goalCoachBehind(String title, int done, int target) {
    return '$title ligger efter: $done av $target.';
  }

  @override
  String goalCoachNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mål behöver dig idag.',
      one: 'Ett mål behöver dig idag.',
    );
    return '$_temp0';
  }

  @override
  String get goalCoachNothingToday => 'Inget behöver dig idag.';

  @override
  String get goalCoachPlayAloud => 'Spela upp högt';

  @override
  String get goalCoachTitle => 'Din coach';

  @override
  String get goalCoachTodayDone => 'Då är idag klart.';

  @override
  String get goalCoarseHealthBehind => 'Ligger efter';

  @override
  String get goalCoarseHealthNotEnoughData => 'För lite data';

  @override
  String get goalCompositeLastSevenDays => 'Senaste 7 dagarna';

  @override
  String goalCompositeProgressSummary(
    int metCount,
    int dimensionCount,
    int requiredCount,
  ) {
    return 'I går: $metCount av $dimensionCount dimensioner · $requiredCount krävs.';
  }

  @override
  String get goalCompositeProgressTitle => 'Hela målet';

  @override
  String get goalCreateFailed => 'Målet kunde inte sparas — försök igen.';

  @override
  String get goalCreateHabitCountLabel => 'Gånger per 7 dagar (varje vana)';

  @override
  String get goalCreateHabitCountRange => 'Antalet måste vara mellan 1 och 7.';

  @override
  String get goalCreateHabitsLabel => 'Vanor att följa';

  @override
  String get goalCreateHabitsLoadFailed =>
      'Det gick inte att läsa in dina vanor just nu — försök igen om en stund.';

  @override
  String get goalCreateNameLabel => 'Namn';

  @override
  String get goalCreateSaveButton => 'Skapa mål';

  @override
  String get goalCreateStatementLabel => 'Målbeskrivning';

  @override
  String get goalCreateStepsTargetLabel => 'Genomsnittliga steg per dag';

  @override
  String get goalCreateTypeHabits => 'Vanerutin';

  @override
  String get goalCreateTypeSteps => 'Dagliga steg (rullande vecka)';

  @override
  String get goalCreateValidationMissing =>
      'Ge målet ett namn och minst ett kriterium.';

  @override
  String goalDayCheckInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avstämningar',
      one: '1 avstämning',
    );
    return '$_temp0';
  }

  @override
  String goalDaysActionsSummary(int met, int total) {
    return 'I går: $met av $total gjorda.';
  }

  @override
  String goalDaysToRecover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lyckade dagar behövs för att komma ikapp',
      one: '1 lyckad dag behövs för att komma ikapp',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteConfirmButton => 'Ta bort mål';

  @override
  String get goalDeleteDialogContent =>
      'Detta tar bort målet och dess coach från din lista på alla enheter. Det går inte att ångra.';

  @override
  String get goalDeleteDialogTitle => 'Ta bort det här målet?';

  @override
  String get goalDeleteMenuItem => 'Ta bort mål';

  @override
  String goalDetailAlsoInGoal(String goals) {
    return 'Även i $goals';
  }

  @override
  String get goalDetailCompletionRateTitle => 'Målets slutförandegrad';

  @override
  String get goalDetailGoalDaysTitle => 'Måldagar';

  @override
  String get goalDetailHealthUnavailable =>
      'Det gick inte att läsa in målets hälsa just nu.';

  @override
  String get goalDetailNoReport =>
      'Ingen rapport ännu. Din coach skriver en efter den första förändringen som spelar roll.';

  @override
  String get goalDetailNotFound => 'Det här målet finns inte längre.';

  @override
  String goalDetailReadAsOf(String ago) {
    return 'uppdaterad $ago';
  }

  @override
  String get goalDetailSayingTitle => 'Det här säger din agent';

  @override
  String get goalDetailSignalsTitle => 'Uppmätt';

  @override
  String get goalDetailStatementLabel => 'Ditt mål';

  @override
  String get goalDetailThisWeekTitle => 'Den här veckan';

  @override
  String get goalDetailTimelineTitle => 'Interaktioner';

  @override
  String get goalDetailUpdateFailed => 'Senaste uppdateringen misslyckades';

  @override
  String goalDetailUpdateFailedWithReason(String reason) {
    return 'Senaste uppdateringen misslyckades — $reason';
  }

  @override
  String get goalDetailWatchingSignals =>
      'Din coach ser bara det som står här.';

  @override
  String get goalDetailWatchingTitle => 'Följer';

  @override
  String get goalDimensionCategoryTimeSource => 'Spårad kategoritid';

  @override
  String get goalDimensionCheckInTimeSource => 'Tid för avstämningar';

  @override
  String goalDimensionHabitReading(int currentCount, int targetCount) {
    return '$currentCount av $targetCount detta fönster';
  }

  @override
  String goalDimensionHabitReadingOverTarget(
    int currentCount,
    int targetCount,
  ) {
    return '$currentCount detta fönster · mål $targetCount';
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
    return '$currentCount av $targetCount · $window';
  }

  @override
  String get goalDimensionHabitSource => 'Vana avslut';

  @override
  String get goalDimensionHealthSource => 'Hälsodata';

  @override
  String get goalDimensionLabelTimeSource => 'Spårad tid per etikett';

  @override
  String get goalDimensionMeasurableSource => 'Dina mätbara';

  @override
  String goalDimensionMetricReading(String currentValue, String targetValue) {
    return '$currentValue av $targetValue';
  }

  @override
  String goalDimensionMetricReadingWithUnit(
    String currentValue,
    String targetValue,
    String unitName,
  ) {
    return '$currentValue av $targetValue $unitName';
  }

  @override
  String get goalDimensionNeedsAttentionStatus => 'Behöver uppmärksamhet';

  @override
  String get goalDimensionNoDataNote =>
      'Det finns inte tillräckligt med data för att bedöma denna dimension ännu.';

  @override
  String get goalDimensionOnTargetTodayStatus => 'På målet i dag';

  @override
  String get goalDimensionOnTrackStatus => 'På rätt spår';

  @override
  String get goalDimensionRecordedByAgent =>
      'Sagt av dig och inspelat efter ditt godkännande.';

  @override
  String goalDimensionRecordedByAgentDetails(
    String agentName,
    String recordedAt,
  ) {
    return 'Sagt av dig, inspelat av $agentName, $recordedAt';
  }

  @override
  String goalDimensionRollingAverageRow(String name) {
    return '$name · 7-dagarsgenomsnitt';
  }

  @override
  String goalDominantIssueBadge(Object dimensionName) {
    return '$dimensionName behöver uppmärksamhet';
  }

  @override
  String get goalEarlierDayAction => 'Tidigare dag';

  @override
  String goalEarlierDayMarked(String day) {
    return 'Markerat som klart för $day';
  }

  @override
  String get goalEarlierDaysTitle => 'Markera en tidigare dag som klar';

  @override
  String get goalFormAddDimension => 'Lägg till dimension';

  @override
  String get goalFormAddSignal => 'Lägg till något att följa';

  @override
  String get goalFormBloodPressureSource =>
      'Systoliskt och diastoliskt · mmHg · 7-dagarsgenomsnitt';

  @override
  String get goalFormBriefingLanguageAutomatic => 'Automatiskt';

  @override
  String goalFormBriefingLanguageAutomaticNamed(String language) {
    return 'Automatiskt · $language';
  }

  @override
  String get goalFormBriefingLanguageHelper =>
      'Språket jag skriver dina sammanfattningar på. Automatiskt följer din dagbok.';

  @override
  String get goalFormBriefingLanguageLabel => 'Språk för sammanfattningar';

  @override
  String goalFormBriefingLanguageSuggestion(String language) {
    return 'Din dagbok är nu på $language.';
  }

  @override
  String goalFormBriefingLanguageUse(String language) {
    return 'Använd $language';
  }

  @override
  String goalFormCalendarWeekNote(String habits) {
    return 'Räknas måndag till söndag: $habits.';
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
        '1': 'timme',
        'other': 'timmar',
      },
    );
    return '$categoryName: $direction $target $_temp0 per rullande 7 dagar';
  }

  @override
  String get goalFormCategoryTimeSource =>
      'Registrerad tid · timmar per rullande 7 dagar';

  @override
  String get goalFormCategoryTimeTarget => 'Timmar per rullande 7 dagar';

  @override
  String get goalFormCheckInMinutesPerDay => 'Minuter per dag';

  @override
  String get goalFormCheckInMinutesPerWeek => 'Minuter per vecka';

  @override
  String get goalFormCheckInsAreSubstanceSubtitle =>
      'Inte bara på om du har stämt av.';

  @override
  String get goalFormCheckInsAreSubstanceTitle =>
      'Jag svarar på det du berättar för mig';

  @override
  String goalFormCheckInTimeCadence(num minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min avstämningar per dag';
  }

  @override
  String get goalFormCheckInTimeSignal =>
      'minuter du lägger på avstämningar för det här målet';

  @override
  String get goalFormCheckInTimeTitle => 'Avstämningstid';

  @override
  String get goalFormChooseHabit => 'Välj en befintlig vana';

  @override
  String get goalFormCompositeAll => 'Alla dimensioner';

  @override
  String get goalFormCompositeAllHint =>
      'Striktast – varje dimension måste uppfyllas.';

  @override
  String get goalFormCompositeAny => 'Vilken dimension som helst';

  @override
  String get goalFormCompositeAnyHint =>
      'Lösast — en uppfylld dimension räcker.';

  @override
  String goalFormCompositeAtLeast(int requiredCount, int dimensionCount) {
    return 'Åtminstone $requiredCount av $dimensionCount';
  }

  @override
  String get goalFormCompositeAtLeastHint =>
      'Välj hur många dimensioner som ska uppfyllas.';

  @override
  String get goalFormCompositeRule => 'Hur detta mål går ihop';

  @override
  String get goalFormConfirmTitle => 'Möt din coach';

  @override
  String get goalFormContinue => 'Fortsätt';

  @override
  String get goalFormCostHonesty =>
      'Använder din konfigurerade AI-leverantör. Du kan när som helst se vad det har kostat på det här målets sida.';

  @override
  String get goalFormDecreaseTarget => 'Sänk veckomålet';

  @override
  String get goalFormDefaultPersonaName => 'Juno';

  @override
  String get goalFormDiastolicTarget => 'Diastoliskt (mmHg)';

  @override
  String get goalFormDirectionAtLeast => 'Minst';

  @override
  String get goalFormDirectionAtMost => 'Högst';

  @override
  String get goalFormDiscardChangesMessage =>
      'Släng dina ändringar av det här målet? Den sparade versionen förblir som den är.';

  @override
  String get goalFormEditTitle => 'Redigera mål';

  @override
  String goalFormEditVersion(int version) {
    return 'Det här startar version $version. Din historik sparas.';
  }

  @override
  String get goalFormExampleGym => 'gymma två gånger i veckan';

  @override
  String get goalFormExampleHealth => 'hålla mitt blodtryck under kontroll';

  @override
  String get goalFormExampleRead => 'läsa före läggdags';

  @override
  String get goalFormExampleWalk => 'promenera mer';

  @override
  String get goalFormFooter =>
      'Du kan när som helst byta namn på, justera, pausa eller ta bort målet.';

  @override
  String get goalFormGenericIntentionWords =>
      'och,konsekvent,dagligen,daglig,dag,dagar,varje,mål,vana,månad,månatlig,månader,per,regelbunden,rutin,tid,gång,gånger,vecka,veckovis,veckor,år,årlig';

  @override
  String get goalFormGoalNameLabel => 'Målets namn';

  @override
  String get goalFormGoalSectionTitle => 'Ditt mål';

  @override
  String goalFormHabitCadence(String habit, int count) {
    return '$habit ($count av de senaste 7 dagarna)';
  }

  @override
  String get goalFormHabitSignal => 'räknas när du bockar av vanan';

  @override
  String get goalFormHealthBloodPressureDiastolic => 'Diastoliskt blodtryck';

  @override
  String get goalFormHealthBloodPressureSystolic => 'Systoliskt blodtryck';

  @override
  String goalFormHealthCadence(
    String healthName,
    String direction,
    String target,
    String unitName,
  ) {
    return '$healthName: 7-dagarsgenomsnitt $direction $target $unitName';
  }

  @override
  String get goalFormHealthData => 'Hälsodata';

  @override
  String get goalFormHealthReadingsSignal => 'använder dina uppmätta värden';

  @override
  String goalFormHealthSource(String unitName) {
    return 'Hälsodata · $unitName · 7-dagarsgenomsnitt';
  }

  @override
  String goalFormHealthTarget(String unitName) {
    return 'Mål ($unitName)';
  }

  @override
  String get goalFormHealthWeight => 'Vikt';

  @override
  String get goalFormIncreaseTarget => 'Höj veckomålet';

  @override
  String get goalFormIntentionHelper =>
      'Säg det på ditt sätt — så kommer din coach att prata om det.';

  @override
  String get goalFormIntentionHint =>
      'Gymma två gånger i veckan och hålla fast vid mina morgonövningar.';

  @override
  String get goalFormIntentionPrompt => 'Vad vill du arbeta mot?';

  @override
  String goalFormLabelTimeCadence(
    String labelName,
    String direction,
    String target,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      target,
      {
        '1': 'timme',
        'other': 'timmar',
      },
    );
    return '$labelName: $direction $target $_temp0 per dag';
  }

  @override
  String get goalFormLabelTimeSource =>
      'Registrerad tid med den här etiketten · timmar per dag';

  @override
  String get goalFormLabelTimeTarget => 'Timmar per dag';

  @override
  String get goalFormMappingIntro =>
      'Välj vad som räknas och ange de värden som passar ditt mål.';

  @override
  String get goalFormMappingTitle => 'Det här kan jag följa';

  @override
  String goalFormMeasurableCadence(String measurableName, String target) {
    return '$measurableName: $target per rullande vecka';
  }

  @override
  String goalFormMeasurableSource(String unitName) {
    return 'Din mätbara · $unitName';
  }

  @override
  String get goalFormMeasurementVerbs =>
      'mäta,mäter,mätt,mätning,registrera,registrerar,registrerat,registrering,notera,noterar,noterat,anteckna,antecknar,antecknat,kolla,kollar,kollat,kontrollera,kontrollerar,kontrollerat,följa,följer,följt';

  @override
  String get goalFormNoHabits => 'Det finns inga aktiva vanor ännu.';

  @override
  String get goalFormOpenHabits => 'Skapa en vana först';

  @override
  String get goalFormPersonaLabel => 'Coachens namn';

  @override
  String get goalFormPreservedCriteriaSummary =>
      'Det som följs och schemat bevaras exakt.';

  @override
  String goalFormProgress(int step, int total) {
    return 'Steg $step av $total';
  }

  @override
  String get goalFormRefusalBody =>
      'Lägg till något att följa: en vana, ett mätvärde eller tid för incheckningar.';

  @override
  String get goalFormRefusalTitle => 'Hur vill du följa upp det här?';

  @override
  String goalFormRestatement(String signals) {
    return 'Jag följer $signals.';
  }

  @override
  String get goalFormRollingNote =>
      'Veckomål räknar i dag och de 6 föregående dagarna.';

  @override
  String get goalFormRollingNoteOthers =>
      'Andra veckomål räknar i dag och de 6 föregående dagarna.';

  @override
  String get goalFormSaveChanges => 'Spara ny version';

  @override
  String get goalFormStatementInWordsLabel => 'Med dina ord';

  @override
  String get goalFormStatementLabel => 'Ditt mål, med dina ord';

  @override
  String goalFormStepsCadence(String target) {
    return 'i snitt $target steg om dagen under 7 dagar';
  }

  @override
  String get goalFormStepsDailyTarget => 'Dagligt mål';

  @override
  String get goalFormStepsSignal => 'automatisk stegräkning';

  @override
  String get goalFormSuggestedSignals => 'Föreslagna';

  @override
  String get goalFormSystolicTarget => 'Systoliskt (mmHg)';

  @override
  String get goalFormUnsupportedCriteria =>
      'Målet använder en koppling som redigeraren inte säkert kan ändra. Du kan fortfarande byta namn på målet, avsikten och coachen.';

  @override
  String get goalFormValidationIdentity => 'Ge målet och agenten ett namn.';

  @override
  String get goalFormValidationIntention =>
      'Beskriv först vad du vill arbeta mot.';

  @override
  String get goalFormValidationMapping =>
      'Välj minst en sak som din coach faktiskt kan se.';

  @override
  String get goalFormValidationPersona => 'Ge din coach ett namn.';

  @override
  String get goalFormValidationTarget => 'Ange ett mål för att fortsätta.';

  @override
  String get goalFormValidationTitle => 'Ge ditt mål ett namn.';

  @override
  String goalFormWeeklyTarget(int count) {
    return '$count×/vecka';
  }

  @override
  String get goalFormYourMeasurables => 'Dina mätbara saker';

  @override
  String get goalHabitAdd => 'Lägg till en vana';

  @override
  String get goalHabitCheckOffAction => 'Markera klart';

  @override
  String goalHabitCheckOffSuggestion(String dimension) {
    return '$dimension registrerat i dag — bocka av vanan?';
  }

  @override
  String get goalHabitChecksOff => 'Bockas av av';

  @override
  String get goalHabitDays => 'Dagar redan gjorda';

  @override
  String goalHabitDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar redan gjorda',
      one: '1 dag redan gjord',
    );
    return '$_temp0';
  }

  @override
  String get goalHabitDaysEarlier => 'Visa tidigare dagar';

  @override
  String get goalHabitDaysHelp =>
      'Tryck på en dag för att lägga till eller ta bort den. Dagar du redan har registrerat ändras inte.';

  @override
  String goalHabitDaysSaid(String words) {
    return 'Uttolkat från ”$words”. Kontrollera gärna.';
  }

  @override
  String goalHabitDoneProposalSummary(String title, String day) {
    return 'Markera som klart: $title, $day';
  }

  @override
  String get goalHabitEveryDay => 'Varje dag';

  @override
  String get goalHabitExisting => 'Finns redan bland dina vanor';

  @override
  String get goalHabitMakeNew => 'Skapa en ny vana';

  @override
  String goalHabitMatchDone(int count) {
    return 'Gjort $count av de senaste 28 dagarna';
  }

  @override
  String goalHabitMayBe(String name) {
    return 'Du kanske redan har den: $name';
  }

  @override
  String get goalHabitMayExist => 'Du kanske redan har den';

  @override
  String get goalHabitName => 'Vad du gör';

  @override
  String get goalHabitPickSignals => 'Välj mätvärden';

  @override
  String get goalHabitReview => 'Kontrollera och ändra';

  @override
  String get goalHabitTitle => 'Vana';

  @override
  String get goalHealthTrendDown => 'Minskar';

  @override
  String get goalHealthTrendFlat => 'Håller sig stabil';

  @override
  String get goalHealthTrendUp => 'Ökar';

  @override
  String goalHomeCatchUp(String name) {
    return 'Ta igen idag: $name';
  }

  @override
  String goalHomeCountDays(int done, int target, int days) {
    return '$done av $target på $days dagar';
  }

  @override
  String goalHomeCountMonth(int done, int target) {
    return '$done av $target den här månaden';
  }

  @override
  String goalHomeCountWeek(int done, int target) {
    return '$done av $target den här veckan';
  }

  @override
  String get goalHomeGroupAnyDay => 'Valfri dag den här veckan';

  @override
  String get goalHomeGroupNotToday => 'Inte idag';

  @override
  String goalHomeMarkedDone(String name) {
    return 'Markerat som klart: $name';
  }

  @override
  String goalHomeNextStepOn(String day, String title) {
    return '$day: $title';
  }

  @override
  String goalHomeNextStepSince(String day, String title) {
    return 'Sedan $day, nästa steg: $title';
  }

  @override
  String goalHomeNextStepToday(String title) {
    return 'Idag, nästa steg: $title';
  }

  @override
  String goalHomeTodayItem(String name) {
    return 'Idag: $name';
  }

  @override
  String goalHomeToLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Idag: $count vanor att logga',
      one: 'Idag: 1 vana att logga',
    );
    return '$_temp0';
  }

  @override
  String goalHomeToLogAnyDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vanor att logga',
      one: '1 vana att logga',
    );
    return '$_temp0';
  }

  @override
  String get goalLogTodayLinkedHint => 'Uppdateras från sin länkade källa';

  @override
  String get goalLogTodayTitle => 'Logga i dag';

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
        'missing': '$date: inget värde; mål $target',
        'met': '$date: $value; mål $target; uppnått',
        'other': '$date: $value; mål $target; inte uppnått',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalMetricLegendOffTarget => 'Under målet';

  @override
  String get goalMetricLegendOnTarget => 'På målet';

  @override
  String get goalNextStepAdd => 'Lägg till nästa steg';

  @override
  String get goalNextStepAddFailed =>
      'Det gick inte att lägga till nästa steg.';

  @override
  String get goalNextStepAllDone =>
      'Alla steg hittills är klara. Vad kommer sedan?';

  @override
  String goalNextStepDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klara',
      one: '1 klart',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepDue(String date) {
    return 'Senast $date';
  }

  @override
  String goalNextStepMoreOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count till att göra',
      one: '1 till att göra',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepProposalSummary(String title) {
    return 'Nästa steg: $title';
  }

  @override
  String get goalNextStepTitle => 'Nästa steg';

  @override
  String get goalNextStepUntitled => 'Uppgift utan titel';

  @override
  String get goalNudgeStatusDismissed => 'Avfärdad';

  @override
  String get goalNudgeStatusExpired => 'Utgången';

  @override
  String get goalNudgeStatusRetired => 'Tillbakadragen';

  @override
  String get goalNudgeStatusSuperseded => 'Ersatt';

  @override
  String get goalOffTrackNotificationBody =>
      'Ett bra tillfälle att komma tillbaka på spåret.';

  @override
  String goalOffTrackNotificationTitle(String goal) {
    return '$goal ligger efter';
  }

  @override
  String get goalPageLoadFailed => 'Sidan för det här målet kunde inte laddas.';

  @override
  String goalPanelAddTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Lägg till för idag',
        'yesterday': 'Lägg till för igår',
        'other': 'Lägg till för $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelAlreadyCounted => 'Räknas redan';

  @override
  String goalPanelAnotherFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'En inspelning till för idag',
        'yesterday': 'En inspelning till för igår',
        'other': 'En inspelning till för $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelConfirmFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Bekräfta för idag',
        'yesterday': 'Bekräfta för igår',
        'other': 'Bekräfta för $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCounted => 'Räknas';

  @override
  String goalPanelCountedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Räknas för idag',
        'yesterday': 'Räknas för igår',
        'other': 'Räknas för $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCountedWithout => 'Markerad som klar utan avstämning.';

  @override
  String goalPanelDiscardBody(String length) {
    return '$length inspelat. Det går inte att få tillbaka.';
  }

  @override
  String get goalPanelDontCount => 'Räkna inte';

  @override
  String get goalPanelFullRecording => 'Hela inspelningen';

  @override
  String get goalPanelHereNow => 'Inspelningen finns här nu';

  @override
  String get goalPanelKeep => 'Behåll den';

  @override
  String goalPanelLastDays(int done, int days) {
    return '$done av de senaste $days dagarna';
  }

  @override
  String get goalPanelListen => 'Lyssna';

  @override
  String get goalPanelMoveAfterStop => 'Du kan flytta den när du har stoppat.';

  @override
  String get goalPanelMoveCounted =>
      'Inget ersätts. Den räknas för dagen du väljer.';

  @override
  String goalPanelMoveTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Flytta till idag',
        'yesterday': 'Flytta till igår',
        'other': 'Flytta till $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelMoveWaiting => 'Inget ersätts. Du bekräftar efteråt.';

  @override
  String get goalPanelNothingYet => 'Inget än';

  @override
  String get goalPanelOpenNote => 'Öppna anteckning';

  @override
  String get goalPanelOwnWords => 'Med dina ord';

  @override
  String goalPanelPausedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Pausad för idag',
        'yesterday': 'Pausad för igår',
        'other': 'Pausad för $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Spela in för idag',
        'yesterday': 'Spela in för igår',
        'other': 'Spela in för $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Spelar in för idag',
        'yesterday': 'Spelar in för igår',
        'other': 'Spelar in för $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingWaiting(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Granska inspelningen för idag',
        'yesterday': 'Granska inspelningen för igår',
        'other': 'Granska inspelningen för $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelSavedAdd => 'Sparad, men inte tillagd än.';

  @override
  String get goalPanelSavedConfirm => 'Sparad. Bekräfta så räknas den.';

  @override
  String goalPanelSavedConfirmFirst(int count) {
    return 'Sparad. 1 av $count att bekräfta.';
  }

  @override
  String get goalPanelSummary => 'Sammanfattning';

  @override
  String get goalPanelSummaryComing =>
      'Med dina ord. En sammanfattning är på väg.';

  @override
  String goalPatternBusiestHour(String hour) {
    return 'De flesta sessioner börjar runt $hour:00. Öppna insikter för djupare analys.';
  }

  @override
  String get goalPatternTitle => 'Tidsmönster';

  @override
  String get goalPendingProposalBadge => 'Förslag väntar';

  @override
  String get goalPickerSearchHint => 'Sök mål';

  @override
  String get goalProgressAgesOut => 'faller bort i kväll';

  @override
  String goalProgressCompactSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lyckade dagar i sjudagarsfönstret',
      one: '1 lyckad dag i sjudagarsfönstret',
      zero: 'Inga lyckade dagar i sjudagarsfönstret',
    );
    return '$_temp0';
  }

  @override
  String get goalProgressDone => 'klart · mål uppnått';

  @override
  String get goalProgressHabitDayNoEntry => 'Ingen registrering';

  @override
  String goalProgressHabitDaySemantics(String date, String outcome) {
    return '$date: $outcome';
  }

  @override
  String goalProgressHabitTarget(int count) {
    return '$count× per 7 dagar';
  }

  @override
  String goalProgressHabitTargetWindow(int count, String window) {
    return '$count× · $window';
  }

  @override
  String get goalProgressPartial => 'klart · mål ännu inte uppnått';

  @override
  String get goalProgressStripLoading => 'Dagsöversikten läses fortfarande in';

  @override
  String get goalProgressToday => 'i dag';

  @override
  String get goalPromiseAdd => 'Lägg till ett löfte';

  @override
  String get goalPromiseEdit => 'Ändra ditt löfte';

  @override
  String get goalPromiseKeep => 'Jag höll det idag';

  @override
  String goalPromiseKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hållet $count gånger den här veckan',
      one: 'Hållet en gång den här veckan',
    );
    return '$_temp0';
  }

  @override
  String get goalPromiseKeptToday => 'Hållet idag';

  @override
  String get goalPromiseThenHint =>
      'Jag tar på mig skorna och går i tio minuter';

  @override
  String get goalPromiseThenLabel => 'Vad jag gör då';

  @override
  String get goalPromiseTitle => 'Ditt löfte';

  @override
  String get goalPromiseWhenHint => 'När jag vill hoppa över en löprunda';

  @override
  String get goalPromiseWhenLabel => 'När det blir svårt';

  @override
  String get goalQuestionBannerCta => 'Svara i chatten';

  @override
  String get goalQuestionBannerHeadline => 'Din coach har en fråga';

  @override
  String get goalQuestionDismiss => 'Stäng frågan';

  @override
  String get goalReadingAboveTarget => 'Över målet';

  @override
  String goalReadingAboveTargetNamed(String name) {
    return '$name: över målet';
  }

  @override
  String goalReadingAverage(String average, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar',
      one: '1 dag',
    );
    return '$average i genomsnitt från $_temp0 med mätningar. Mål: $target.';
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
      other: '$count dagar',
      one: '1 dag',
    );
    return 'Hittills $_temp0 med mätningar. Mätningar på några dagar till ger ett rättvist genomsnitt.';
  }

  @override
  String goalReadingFewNamed(String name) {
    return '$name: för få mätningar';
  }

  @override
  String goalReadingNone(String date) {
    return 'Ingen mätning på sistone. Den senaste är från $date.';
  }

  @override
  String get goalReadingOnTarget => 'På målet';

  @override
  String get goalRecordOfferConflict =>
      'Du har redan loggat detta mätbara en av dessa dagar. Fråga vad som ska sparas innan du spelar in något.';

  @override
  String get goalRecordOfferDeselectRow => 'Avmarkera rad';

  @override
  String get goalRecordOfferDismiss => 'Avfärda';

  @override
  String get goalRecordOfferEstimatedSplit =>
      'Beräknad uppdelning — redigera vid behov';

  @override
  String get goalRecordOfferIntro =>
      'Jag hittade en mängd i det du sa. Kontrollera värdena innan något registreras.';

  @override
  String get goalRecordOfferInvalidValue =>
      'Ange ett värde som är större än noll.';

  @override
  String get goalRecordOfferNothingSelected =>
      'Välj minst en rad att spela in.';

  @override
  String goalRecordOfferOverline(String agentName, String measurableName) {
    return '$agentName föreslår · registrera i $measurableName';
  }

  @override
  String goalRecordOfferProvenance(String agentName) {
    return 'Sagt av dig, inspelat av $agentName';
  }

  @override
  String goalRecordOfferReceipt(int entryCount, String agentName) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount poster',
      one: '1 post',
    );
    return 'Inspelat · $_temp0 · sagt av dig, inspelat av $agentName';
  }

  @override
  String goalRecordOfferRecordMany(int entryCount) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount poster',
      one: '1 post',
    );
    return 'Registrera $_temp0';
  }

  @override
  String get goalRecordOfferRecordOne => 'Registrera post';

  @override
  String get goalRecordOfferSelectRow => 'Markera rad';

  @override
  String goalReliabilityWeeks(int achieved) {
    return '$achieved / 6 veckor';
  }

  @override
  String goalReportReflectionAnswers(String dates) {
    return 'Om dina avstämningar från $dates';
  }

  @override
  String get goalReportSectionChange => 'Senaste förändringen';

  @override
  String get goalReportSectionCoverage => 'Datatäckning';

  @override
  String get goalReportSectionNext => 'Nästa steg';

  @override
  String get goalReportSectionReflection => 'Från dina avstämningar';

  @override
  String get goalReportSectionStanding => 'Hur det ligger till';

  @override
  String get goalReportSectionWindow => 'Det bredare fönstret';

  @override
  String goalSentTo(String provider) {
    return 'Skickas till $provider';
  }

  @override
  String get goalSetupAlsoRemember => 'Jag kommer också ihåg';

  @override
  String goalSetupAtLeast(String measure, String target) {
    return '$measure: minst $target';
  }

  @override
  String goalSetupAtMost(String measure, String target) {
    return '$measure: högst $target';
  }

  @override
  String get goalSetupByHand => 'Fyll i själv';

  @override
  String goalSetupCaption(int number) {
    return 'Nytt mål. Fråga $number';
  }

  @override
  String get goalSetupCaptionProposal => 'Nytt mål. Sista steget';

  @override
  String get goalSetupCaptionThinking => 'Nytt mål. Nästan klart';

  @override
  String get goalSetupChangeAnswer => 'Ändra föregående svar';

  @override
  String goalSetupChangePart(String label, String text) {
    return 'Ändra $label: $text';
  }

  @override
  String get goalSetupFailed =>
      'Jag fick inte ihop det just nu. Dina svar finns kvar.';

  @override
  String get goalSetupFinish => 'Det var allt';

  @override
  String get goalSetupHabits => 'Det här gör du';

  @override
  String get goalSetupHeardRight =>
      'Hörde jag rätt? Ändra orden om inte, och skicka.';

  @override
  String get goalSetupLessOften => 'Mer sällan';

  @override
  String get goalSetupMakeHabit => 'Gör det till en vana';

  @override
  String get goalSetupMeasurablesHelp =>
      'Bara de du väljer skickas, med namn och enhet. Dina registrerade värden stannar här.';

  @override
  String get goalSetupMedicineCaution =>
      'Det här handlar om att ändra din medicin, så jag tog inte med det i planen. Fråga din läkare eller apoteket innan du ändrar något.';

  @override
  String get goalSetupMoreOften => 'Oftare';

  @override
  String get goalSetupMySuggestion => 'Mitt förslag';

  @override
  String get goalSetupNextThinking => 'Jag funderar på nästa fråga.';

  @override
  String get goalSetupNoModel =>
      'Jag behöver en modell för att sätta ihop ditt mål. Välj en i Inställningar eller fyll i själv.';

  @override
  String goalSetupNoTarget(String measure) {
    return '$measure: inget mål än';
  }

  @override
  String get goalSetupPartGoal => 'Mål';

  @override
  String get goalSetupPartsHint => 'Tryck på en del för att ändra den.';

  @override
  String get goalSetupPartWatch => 'Det här följer vi';

  @override
  String goalSetupProposalLine(String title) {
    return 'Det här är ditt mål: $title. Ska vi börja?';
  }

  @override
  String get goalSetupQuestionWant => 'Vad vill du i år?';

  @override
  String get goalSetupQuestionWantHelp =>
      'Säg eller skriv det som du skulle berätta för en vän.';

  @override
  String goalSetupSaved(String answer) {
    return 'Noterat: $answer';
  }

  @override
  String get goalSetupSaveFailed => 'Det gick inte. Inget har gått förlorat.';

  @override
  String get goalSetupShowMeasurables => 'Visa coachen mina mätvärden';

  @override
  String get goalSetupSkip => 'Hoppa över frågan';

  @override
  String get goalSetupSound => 'Ljud';

  @override
  String get goalSetupStart => 'Ja, börja';

  @override
  String get goalSetupTargetKilograms => 'Mål i kilo';

  @override
  String get goalSetupTargetLower => 'Nedre värdet';

  @override
  String get goalSetupTargetUpper => 'Övre värdet';

  @override
  String get goalSetupThinking => 'Jag sätter ihop ditt mål.';

  @override
  String goalSetupTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gånger i veckan',
      one: 'En gång i veckan',
    );
    return '$_temp0';
  }

  @override
  String get goalSetupTitle => 'Nytt mål';

  @override
  String get goalSetupTryAgain => 'Försök igen';

  @override
  String goalSetupUpperOverLower(String upper, String lower) {
    return '$upper över $lower';
  }

  @override
  String get goalSetupWatchBloodPressure => 'Blodtryck';

  @override
  String get goalSetupWriteHere => 'Skriv här';

  @override
  String get goalsLoadFailed => 'Dina mål kunde inte laddas.';

  @override
  String get goalStaysOnDevices => 'Stannar på dina enheter';

  @override
  String goalTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get goalTodayBriefingTitle => 'Idag';

  @override
  String get goalTodayRecorded => 'Registrerat i dag';

  @override
  String get goalTodaySessionAnswerDone => 'Gjort';

  @override
  String get goalTodaySessionAnswerSkipped => 'Överhoppat idag';

  @override
  String get goalTodaySessionBackDay => 'Tillbaka till din dag';

  @override
  String get goalTodaySessionBackGoals => 'Tillbaka till dina mål';

  @override
  String goalTodaySessionCaption(int number, int total) {
    return 'Idag. Mål $number av $total';
  }

  @override
  String get goalTodaySessionCaptionEnd => 'Idag. Klart';

  @override
  String get goalTodaySessionEnd => 'Det var idag.';

  @override
  String goalTodaySessionEndTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppgifter väntar i din dag.',
      one: 'En uppgift väntar i din dag.',
    );
    return '$_temp0';
  }

  @override
  String get goalTodaySessionLater => 'Senare idag';

  @override
  String get goalTodaySessionOpen => 'Gå igenom mål';

  @override
  String get goalTodaySessionQuestion =>
      'Är det gjort, eller gör du det senare idag?';

  @override
  String get goalTodaySessionSavedTitle => 'Sparat';

  @override
  String get goalTodaySessionSkipToday => 'Hoppa över idag';

  @override
  String get goalTryAgain => 'Försök igen';

  @override
  String get goalUnitHours => 'h';

  @override
  String get goalUnitMinutes => 'min';

  @override
  String get goalUnsupportedCriterionBody =>
      'Det här målet mäter något som den här versionen av Lotti ännu inte kan läsa, så framstegen uppdateras inte här och du kan inte redigera det på den här enheten. Dina andra enheter håller det aktuellt.';

  @override
  String get goalUnsupportedCriterionTitle =>
      'Uppdatera appen för att se hela det här målet';

  @override
  String goalWatchingMetric(String windowLabel) {
    return 'Uppdateringar från dess länkade källa · $windowLabel';
  }

  @override
  String get goalWindowCalendarMonth => 'kalendermånad';

  @override
  String get goalWindowCalendarWeek => 'kalendervecka';

  @override
  String goalWindowRollingDays(int count) {
    return 'rullande $count dagar';
  }

  @override
  String get goalWindowSingleDay => 'en enda dag';

  @override
  String get goMenuTitle => 'Gå';

  @override
  String get habitActiveFromLabel => 'Startdatum';

  @override
  String get habitActiveSwitchDescription => 'Visas på sidan Habiter';

  @override
  String get habitArchivedLabel => 'Arkiverad';

  @override
  String habitAutoCompletedBody(String signal) {
    return 'Bockades av automatiskt utifrån $signal.';
  }

  @override
  String habitAutoCompletedCaption(String signal, String time) {
    return 'Avbockad utifrån $signal kl. $time';
  }

  @override
  String habitAutoCompletedGroupTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vanor avbockade automatiskt',
      one: '1 vana avbockad automatiskt',
    );
    return '$_temp0';
  }

  @override
  String habitAutoCompletedLateBody(String signal, String day) {
    return '$signal importerades sent; räknas för $day.';
  }

  @override
  String habitAutoCompletedTitle(String habit) {
    return '✓ $habit klart';
  }

  @override
  String get habitAutoPillLabel => 'auto';

  @override
  String get habitCategoryHint => 'Välj en kategori';

  @override
  String get habitCategoryLabel => 'Kategori';

  @override
  String get habitCloseCompletionLabel => 'Stäng vanregistrering';

  @override
  String habitCompleteSemanticLabel(String habit) {
    return 'Registrera $habit';
  }

  @override
  String get habitCompletionStatusCompleted => 'Färdigställd';

  @override
  String get habitCompletionStatusFailed => 'Misslyckades';

  @override
  String get habitCompletionStatusOpen => 'Öppet';

  @override
  String get habitCompletionStatusSkipped => 'Hoppade över';

  @override
  String get habitDeleteConfirm => 'Ja, radera den här vanan';

  @override
  String get habitDeleteQuestion => 'Vill du ta bort den här vanan?';

  @override
  String get habitEditorAddSignal => 'Lägg till en signal';

  @override
  String get habitEditorBack => 'Tillbaka';

  @override
  String get habitEditorCompositeAll => 'Alla signaler';

  @override
  String get habitEditorCompositeAny => 'Valfri signal';

  @override
  String habitEditorCompositeAtLeast(int count, int total) {
    return 'Minst $count av $total';
  }

  @override
  String get habitEditorCompositeChange => 'Ändra';

  @override
  String get habitEditorCompositeTitle => 'När vanan räknas som gjord';

  @override
  String get habitEditorContinue => 'Fortsätt';

  @override
  String get habitEditorCreateAction => 'Skapa vana';

  @override
  String get habitEditorCreatedToast => 'Vana skapad';

  @override
  String get habitEditorCreateTitle => 'Ny vana';

  @override
  String get habitEditorEditTitle => 'Redigera vana';

  @override
  String get habitEditorExampleBloodPressure => 'mäta blodtrycket';

  @override
  String get habitEditorExampleMedication => 'ta medicin';

  @override
  String get habitEditorExamplesHint =>
      'Tryck på ett exempel för att utgå från det – motsvarande signal förväljs också.';

  @override
  String get habitEditorExampleSteps => '6 000 steg';

  @override
  String get habitEditorExampleStrength => 'funktionell styrketräning';

  @override
  String get habitEditorManualRowCaption =>
      'du registrerar den på sidan Habiter';

  @override
  String get habitEditorManualRowTitle => 'Jag bockar av själv';

  @override
  String get habitEditorNameHeading => 'Vad vill du fortsätta göra?';

  @override
  String get habitEditorNameSubtitle =>
      'Kalla den vad du vill – så står det på sidan Habiter.';

  @override
  String get habitEditorNotifyCaption =>
      'En avisering per dag när signaler bockar av den';

  @override
  String get habitEditorNotifyTitle => 'Meddela vid automatisk avbockning';

  @override
  String get habitEditorPickerEmpty => 'Inget matchar';

  @override
  String get habitEditorPickerHealth => 'Hälsodata';

  @override
  String get habitEditorPickerMeasurables => 'Mätvärden';

  @override
  String get habitEditorPickerSearchHint =>
      'Sök mätvärden, hälsodata, träningspass';

  @override
  String get habitEditorPickerTitle => 'Lägg till en signal';

  @override
  String get habitEditorPickerWorkouts => 'Träningspass';

  @override
  String get habitEditorRuleAnyEntry => 'Valfri post';

  @override
  String get habitEditorRuleAnyReading => 'Valfri mätning';

  @override
  String get habitEditorRuleAnyWorkout => 'Valfritt pass';

  @override
  String get habitEditorRuleAtLeast => 'minst';

  @override
  String get habitEditorRuleAtMost => 'högst';

  @override
  String get habitEditorRuleDailyAtLeast => 'Per dag ≥';

  @override
  String get habitEditorRuleDailyAtMost => 'Per dag ≤';

  @override
  String get habitEditorRuleDistance => 'Sträcka';

  @override
  String get habitEditorRuleDuration => 'Tid';

  @override
  String get habitEditorRuleEnergy => 'Energi';

  @override
  String get habitEditorRuleTotalAtLeast => 'Minst';

  @override
  String get habitEditorRuleTotalAtMost => 'Högst';

  @override
  String get habitEditorSectionSettings => 'Inställningar';

  @override
  String get habitEditorSignalsHeading => 'Hur vet vi att det är gjort?';

  @override
  String get habitEditorSignalsSubtitle =>
      'Registrerad data kan bocka av den här vanan åt dig.';

  @override
  String habitEditorStepProgress(int step, int total) {
    return 'Steg $step av $total';
  }

  @override
  String get habitEditorThresholdRequired =>
      'Ange ett värde för den här regeln';

  @override
  String get habitEditorValueBasisEither => 'Endera värdet';

  @override
  String get habitEditorValueBasisLabel => 'Jämför gränsen med';

  @override
  String get habitEditorValueBasisSevenDayAverage => '7-dagarsgenomsnittet';

  @override
  String get habitEditorValueBasisToday => 'I dag';

  @override
  String get habitHealthBloodPressureDiastolic => 'Diastoliskt blodtryck';

  @override
  String get habitHealthBloodPressureSystolic => 'Systoliskt blodtryck';

  @override
  String get habitHealthBodyFat => 'Kroppsfett';

  @override
  String get habitHealthBodyMassIndex => 'Body mass index';

  @override
  String get habitHealthDistance => 'Sträcka';

  @override
  String get habitHealthFlightsClimbed => 'Våningar';

  @override
  String get habitHealthHeartRateVariability => 'Pulsvariabilitet';

  @override
  String get habitHealthRestingHeartRate => 'Vilopuls';

  @override
  String get habitHealthSleepAsleep => 'Sömn';

  @override
  String get habitHealthSleepAwake => 'Vaken i sängen';

  @override
  String get habitHealthSleepDeep => 'Djupsömn';

  @override
  String get habitHealthSleepInBed => 'Tid i sängen';

  @override
  String get habitHealthSleepLight => 'Lätt sömn';

  @override
  String get habitHealthSleepRem => 'REM-sömn';

  @override
  String get habitHealthSteps => 'Steg';

  @override
  String get habitHealthWalkingHeartRate => 'Puls vid promenad';

  @override
  String get habitHealthWeight => 'Vikt';

  @override
  String habitHeatmapDaySemantic(String date, int done, int total) {
    return '$date, $done av $total gjort';
  }

  @override
  String get habitLogOtherDayHint => 'Håll kvar för att logga en annan dag';

  @override
  String get habitMedicineDescription =>
      'Registreras som tagen eller överhoppad, utan svit. Aviseringar nämner den aldrig.';

  @override
  String get habitMedicineLabel => 'Det här är en medicin';

  @override
  String habitMedicineLateBody(String day) {
    return 'Räknas för $day. Öppna Lotti för att se vad den gäller.';
  }

  @override
  String get habitMedicineOpenToday => 'Inte registrerad i dag';

  @override
  String get habitMedicineReminderBody =>
      'Öppna Lotti för att se vad den gäller.';

  @override
  String get habitMedicineReminderTitle => 'En påminnelse från dig';

  @override
  String get habitMedicineSkipped => 'Överhoppad';

  @override
  String get habitMedicineSkippedToday => 'Överhoppad i dag';

  @override
  String get habitMedicineSource => 'Medicin';

  @override
  String get habitMedicineTaken => 'Tagen';

  @override
  String get habitMedicineTakenToday => 'Tagen i dag';

  @override
  String get habitNotRecordedLabel => 'Ej registrerad';

  @override
  String get habitPriorityLabel => 'Prioritet';

  @override
  String habitReflectInGoal(String goal) {
    return 'Reflektera över den här dagen i $goal';
  }

  @override
  String get habitsAboveGoal => 'På banan';

  @override
  String habitsActiveHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktiva vanor',
      one: '1 aktiv vana',
    );
    return '$_temp0';
  }

  @override
  String get habitsAllDoneToday => 'Allt klart idag';

  @override
  String get habitsChartUseDynamicBaseline => 'Använd dynamisk baslinje';

  @override
  String get habitsChartUseZeroBaseline => 'Använd nollbaslinje';

  @override
  String get habitsCompletedHeader => 'Slutförda';

  @override
  String get habitsCompletionRateTitle => 'Slutförandegrad';

  @override
  String get habitsConsistencyTitle => 'Konsekvens';

  @override
  String habitsDayFailedPercent(int percent) {
    return '$percent% registrerade misslyckanden';
  }

  @override
  String habitsDaySkippedPercent(int percent) {
    return '$percent% hoppades över';
  }

  @override
  String habitsDaySuccessfulPercent(int percent) {
    return '$percent% lyckad';
  }

  @override
  String get habitsDoneTodayLabel => 'Slutförda vanor i dag';

  @override
  String get habitSectionOptionsTitle => 'Alternativ';

  @override
  String get habitsFilterAll => 'Alla';

  @override
  String get habitsFilterCompleted => 'Klart';

  @override
  String get habitsFilterOpenNow => 'Nu';

  @override
  String get habitsFilterPendingLater => 'Senare';

  @override
  String get habitsGoalLineLabel => 'Mål';

  @override
  String get habitsHeatmapEmpty =>
      'Lägg till en vana för att börja bygga din konsekvens';

  @override
  String get habitsHeatmapLess => 'Mindre';

  @override
  String get habitsHeatmapMore => 'Mer';

  @override
  String get habitSheetAutoCompletedBanner =>
      'Avbockad automatiskt – datan är registrerad. Lägg till en kommentar eller spara direkt.';

  @override
  String get habitShowAlertAtLabel => 'Visa varning på';

  @override
  String get habitShowFromLabel => 'Visa från';

  @override
  String get habitSignalAnyEntry => 'valfri post';

  @override
  String get habitSignalAnyReading => 'valfri mätning';

  @override
  String get habitSignalAnyWorkout => 'valfritt träningspass';

  @override
  String get habitSignalHabitDone => 'vana klar';

  @override
  String get habitSignalRecordOther => 'Annat';

  @override
  String habitSignalSevenDayAverage(String value) {
    return '7-dagarsgenomsnitt: $value';
  }

  @override
  String habitSignalStatusDone(String target) {
    return '$target · klart';
  }

  @override
  String habitSignalStatusNotYet(String target) {
    return '$target · inte än';
  }

  @override
  String habitSignalStatusSoFar(String target, String value) {
    return '$target · $value hittills';
  }

  @override
  String habitSignalToday(String value) {
    return 'idag: $value';
  }

  @override
  String get habitSignalTodayLogged => 'idag: registrerat';

  @override
  String get habitSignalTodayNone => 'idag: —';

  @override
  String habitsLaggardHint(String habit, int kept, int active) {
    return '$habit — behöll $kept av $active';
  }

  @override
  String get habitsOpenHeader => 'Att göra nu';

  @override
  String get habitsPendingLaterHeader => 'Senare idag';

  @override
  String habitsPointsToGoal(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points poäng till mål',
      one: '1 poäng till mål',
    );
    return '$_temp0';
  }

  @override
  String get habitsRecordButton => 'Registrera';

  @override
  String get habitsRollingAverageLabel => '7-dagars Ø';

  @override
  String get habitsStartStreakToday => 'Starta en svit idag';

  @override
  String habitsStreakLongCount(int count) {
    return '$count på en sju dagar lång svit';
  }

  @override
  String habitsStreakShortCount(int count) {
    return '$count på en tre dagar lång streak';
  }

  @override
  String get habitsTapForBreakdown => 'Tryck en dag för uppdelningen';

  @override
  String habitsToGoCount(int count) {
    return '$count att gå';
  }

  @override
  String habitStreakDaysSemantic(int count) {
    return '$count-dagssvit';
  }

  @override
  String get habitsVsPreviousWeek => 'Mot föregående vecka';

  @override
  String get habitUnitKilocalories => 'kcal';

  @override
  String get habitUnitKilometres => 'km';

  @override
  String get habitUnitMinutes => 'min';

  @override
  String get helpMenuCommandPalette => 'Kommandopalett...';

  @override
  String get helpMenuKeyboardShortcuts => 'Tangentbordsgenvägar...';

  @override
  String get helpMenuTitle => 'Hjälp';

  @override
  String get historyCustomRangeEndTitle => 'Slutdatum';

  @override
  String historyCustomRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get historyCustomRangeStartTitle => 'Startdatum';

  @override
  String get historyDeleteConfirmAction => 'Ta bort';

  @override
  String get historyDeleteConfirmMessage =>
      'Det här besöket tas bort för gott. Själva objektet förblir som det är.';

  @override
  String get historyDeleteConfirmTitle => 'Ta bort från historiken?';

  @override
  String get historyDeleteTooltip => 'Ta bort från historiken';

  @override
  String get historyEmptyHint =>
      'Uppgifter, anteckningar och projekt som du öppnar visas här.';

  @override
  String get historyEmptyTitle => 'Inget här än';

  @override
  String get historyEntityGone => 'Inte längre tillgänglig';

  @override
  String get historyLoadError => 'Din historik kunde inte läsas in.';

  @override
  String get historyNoMatchesHint =>
      'Prova en annan sökning eller en längre period.';

  @override
  String get historyNoMatchesTitle => 'Inga träffar';

  @override
  String get historyRangeAllTime => 'Allt';

  @override
  String get historyRangeCustom => 'Anpassat';

  @override
  String get historyRangeLast30Days => '30 dagar';

  @override
  String get historyRangeLast7Days => '7 dagar';

  @override
  String get historyRangeLast90Days => '90 dagar';

  @override
  String get historySearchHint => 'Sök i historiken';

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
  String get historyUntitled => 'Utan titel';

  @override
  String get homeWidgetHabits => 'Dagens vanor';

  @override
  String homeWidgetMore(int count) {
    return '+$count till';
  }

  @override
  String get homeWidgetNoHabits => 'Inga vanor idag';

  @override
  String get homeWidgetNote => 'Anteckning';

  @override
  String get homeWidgetNothingDue => 'Inget förfaller';

  @override
  String get homeWidgetOff => 'Slå på widgetar i Lotti';

  @override
  String get homeWidgetOverdue => 'Försenade';

  @override
  String get homeWidgetPhoto => 'Foto';

  @override
  String get homeWidgetStale => 'Öppna Lotti för att uppdatera';

  @override
  String get homeWidgetTask => 'Uppgift';

  @override
  String get homeWidgetTasksDue => 'Uppgifter som förfaller';

  @override
  String get homeWidgetToday => 'Idag';

  @override
  String get homeWidgetVoice => 'Röst';

  @override
  String get imageGenerationError => 'Misslyckades med att generera bilden';

  @override
  String get imageGenerationGenerating => 'Genererar bild...';

  @override
  String get imageGenerationProviderRejectedTitle =>
      'Bildleverantören avslog denna begäran';

  @override
  String imageGenerationWithReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: ' Använder $count referensbilder',
      one: ' Använder 1 referensbild',
      zero: 'Inga referensbilder',
    );
    return '$_temp0';
  }

  @override
  String get imagePromptGenerationCardTitle => 'AI-bildprompt';

  @override
  String get imagePromptGenerationCopiedSnackbar =>
      'Bildprompt kopierad till urklipp';

  @override
  String get imagePromptGenerationCopyButton => 'Kopiera prompt';

  @override
  String get imagePromptGenerationCopyTooltip =>
      'Kopiera bildprompten till urklippstavlan';

  @override
  String get imagePromptGenerationExpandTooltip => 'Visa fullständig prompt';

  @override
  String get imagePromptGenerationFullPromptLabel => 'Fullständig bildprompt:';

  @override
  String get images => 'Bilder';

  @override
  String get imageViewerDownloadFailed => 'Kunde inte spara bilden';

  @override
  String get imageViewerDownloadingTooltip => 'Spara bild';

  @override
  String get imageViewerDownloadPermissionDenied =>
      'Fotoåtkomst nekad — aktivera det i Inställningar';

  @override
  String imageViewerDownloadSaved(String fileName) {
    return 'Räddad $fileName';
  }

  @override
  String get imageViewerDownloadSavedToGallery => 'Sparat till foton';

  @override
  String get imageViewerDownloadTooltip => 'Ladda ner bild';

  @override
  String get imageViewerNextTooltip => 'Nästa bild';

  @override
  String get imageViewerPreviousTooltip => 'Föregående bild';

  @override
  String get inactiveLabel => 'Inaktiv';

  @override
  String get inactiveSwitchDescription =>
      'Kan väljas för nya poster när du är på';

  @override
  String get inferenceProfileAudioPostProcessing => 'Efterbearbetning av ljud';

  @override
  String get inferenceProfileAudioPostProcessingUsesThinking =>
      'Använder standardmodellen om inget väljs';

  @override
  String get inferenceProfileChat => 'Chattmodell';

  @override
  String get inferenceProfileChatUsesThinking =>
      'Använder standardmodellen om inget väljs';

  @override
  String get inferenceProfileChooseModelTitle => 'Välj en modell';

  @override
  String get inferenceProfileChooseTitle => 'Välj en inferensprofil';

  @override
  String get inferenceProfileCreateTitle => 'Skapa profil';

  @override
  String get inferenceProfileDefaultModelHelper =>
      'Agenter körs på den här modellen. Chatt och efterbearbetning av ljud använder den om de lämnas tomma.';

  @override
  String get inferenceProfileDescriptionLabel => 'Beskrivning';

  @override
  String get inferenceProfileDesktopOnly => 'Endast för skrivbord';

  @override
  String get inferenceProfileDesktopOnlyDescription =>
      'Endast tillgängligt på stationära plattformar (t.ex. för lokala modeller)';

  @override
  String inferenceProfileDetailLoadError(String error) {
    return 'Kunde inte ladda profil: $error';
  }

  @override
  String get inferenceProfileDetailNotFound => 'Profil ej hittad';

  @override
  String get inferenceProfileEditTitle => 'Redigera profil';

  @override
  String get inferenceProfileImageGeneration => 'Bildgenerering';

  @override
  String get inferenceProfileImageRecognition => 'Bildigenkänning';

  @override
  String get inferenceProfileModelUnavailable =>
      'Modell otillgänglig — dess leverantör kan ha tagits bort';

  @override
  String get inferenceProfileNameLabel => 'Profilnamn';

  @override
  String get inferenceProfileNameRequired => 'Ett profilnamn krävs';

  @override
  String get inferenceProfilePinnedHostHelper =>
      'När den är inställd kör endast denna enhet automatiskt inferens för synkade ljudposter som använder denna profil.';

  @override
  String get inferenceProfilePinnedHostLabel => 'Fastnålad enhet';

  @override
  String get inferenceProfilePinnedHostNoEligibleNodes =>
      'Inga kända enheter annonserar vilka leverantörer denna profil använder. Öppna Sync-nodinställningarna på målenheten.';

  @override
  String get inferenceProfilePinnedHostNoneHelper =>
      'Synkroniserade ljudposter transkriberas inte automatiskt när ingen enhet är fastnålad.';

  @override
  String get inferenceProfilePinnedHostNoneLabel =>
      'Inte fastnålad (ingen automatisk start)';

  @override
  String get inferenceProfilePinnedHostThisDeviceSuffix => ' (denna apparat)';

  @override
  String get inferenceProfileReadAloud => 'Läs upp';

  @override
  String get inferenceProfileReadAloudHint =>
      'Använder rösten på enheten när inget är valt';

  @override
  String get inferenceProfileSelectModel => 'Välj en modell...';

  @override
  String get inferenceProfileSelectProfile => 'Välj en profil...';

  @override
  String get inferenceProfilesEmpty => 'Inga inferensprofiler än';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Bildanalys';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Bildanalys (uppgiftskontext)';

  @override
  String inferenceProfileSkillModelRequired(String slotName) {
    return 'Kräver att $slotName-modellen sätts';
  }

  @override
  String get inferenceProfileSkillsSection => 'Automatiserade färdigheter';

  @override
  String get inferenceProfileSkillSummarizeRecording =>
      'Sammanfattning av inspelning';

  @override
  String get inferenceProfileSkillTranscribe => 'Ljudtranskription';

  @override
  String get inferenceProfileSkillTranscribeTaskContext =>
      'Transkription (uppgiftskontext)';

  @override
  String inferenceProfileSkillUsesModel(String slotName) {
    return 'Använder platsen $slotName';
  }

  @override
  String get inferenceProfilesTitle => 'Inferensprofiler';

  @override
  String get inferenceProfileThinkBeforeAnswering => 'Tänk före svar';

  @override
  String get inferenceProfileThinkBeforeAnsweringDescription =>
      'Modellen tänker igenom problemet först: grundligare svar, men långsammare och fler tokens.';

  @override
  String get inferenceProfileThinking => 'Standardmodell';

  @override
  String get inferenceProfileThinkingHighEnd => 'Avancerad modell';

  @override
  String get inferenceProfileThinkingLevel => 'Tänkenivå';

  @override
  String get inferenceProfileThinkingRequired => 'En standardmodell krävs';

  @override
  String get inferenceProfileTranscription => 'Transkription';

  @override
  String get inferenceProfileUnavailable => 'Inferensprofil ej tillgänglig';

  @override
  String get inputDataTypeAudioFilesDescription =>
      'Använd ljudfiler som indata';

  @override
  String get inputDataTypeAudioFilesName => 'Ljudfiler';

  @override
  String get inputDataTypeImagesDescription => 'Använd bilder som indata';

  @override
  String get inputDataTypeImagesName => 'Bilder';

  @override
  String get inputDataTypeTaskDescription =>
      'Använd den aktuella uppgiften som indata';

  @override
  String get inputDataTypeTaskName => 'Uppgift';

  @override
  String get inputDataTypeTasksListDescription =>
      'Använd en lista med uppgifter som indata';

  @override
  String get inputDataTypeTasksListName => 'Uppgiftslista';

  @override
  String get insightsChartCompareCaption =>
      'Denna period jämfört med den tidigare';

  @override
  String get insightsChartCompareCaptionPartial =>
      'Denna period hittills jämfört med den tidigare';

  @override
  String get insightsChartCompareHint => 'Jämförelse visas i tabellen nedan';

  @override
  String get insightsChartCumulativeCaption => 'Löpande total över räckvidden';

  @override
  String get insightsChartCumulativeShort =>
      'Inte tillräckligt många dagar än för en löpande total';

  @override
  String get insightsChartDailyCaption => 'Tid per dag';

  @override
  String get insightsChartHourlyCaption => 'Tid per timme';

  @override
  String get insightsChartPerDay => 'Per dag';

  @override
  String get insightsChartPerHour => 'Per timme';

  @override
  String get insightsChartPerWeek => 'Per vecka';

  @override
  String get insightsChartRunningTotal => 'Löpande totalantal';

  @override
  String get insightsChartTitle => 'Tid per kategori';

  @override
  String get insightsChartWeeklyCaption => 'Tid per vecka';

  @override
  String get insightsChooseFocusCategories => 'Välj fokuskategorier';

  @override
  String get insightsCompare => 'Jämför';

  @override
  String get insightsCompareFullPeriod => 'Fullständig period';

  @override
  String get insightsComparePrevious => 'Tidigare';

  @override
  String get insightsCompareSameDays => 'samma dagar';

  @override
  String get insightsCompareTooltip => 'Jämför med föregående period';

  @override
  String get insightsCompareVs => 'vs';

  @override
  String get insightsDeletedCategory => 'Borttagen kategori';

  @override
  String get insightsDeltaNew => 'Ny';

  @override
  String get insightsEmptyBody =>
      'Tiden du spårar poster och uppgifter kommer att visas här.';

  @override
  String get insightsEmptyChart => 'Inga data i detta intervall';

  @override
  String get insightsEmptyPreviousPeriod => 'Visa föregående period';

  @override
  String get insightsEmptyShowYear => 'Se i år';

  @override
  String get insightsEmptyTitle => 'Ingen spårad tid i detta intervall';

  @override
  String get insightsFocusCategoriesEmpty => 'Inga aktiva kategorier än.';

  @override
  String get insightsFocusCategoriesTitle => 'Fokuskategorier';

  @override
  String get insightsKpiFocus => 'FOKUS';

  @override
  String get insightsKpiFocusHelp => 'Kategorier du tittar på';

  @override
  String get insightsKpiOther => 'ÖVRIGT';

  @override
  String get insightsKpiOtherHelp => 'Allt annat';

  @override
  String insightsKpiTopCategory(String category, String share) {
    return 'De flesta på $category · $share';
  }

  @override
  String get insightsKpiTotal => 'TOTALT';

  @override
  String get insightsLoadError => 'Kunde inte ladda tidsdata';

  @override
  String get insightsOtherCategories => 'Övrigt';

  @override
  String get insightsPartialWeek => 'Delvecka';

  @override
  String get insightsPeriodDay => 'Dag';

  @override
  String get insightsPeriodJump => 'Hoppa till ett datum';

  @override
  String get insightsPeriodMonth => 'Månad';

  @override
  String get insightsPeriodNext => 'Nästa period';

  @override
  String get insightsPeriodPrevious => 'Föregående period';

  @override
  String get insightsPeriodQuarter => 'Kvart';

  @override
  String get insightsPeriodToDateSuffix => 'Hittills';

  @override
  String get insightsPeriodWeek => 'Vecka';

  @override
  String get insightsPeriodYear => 'År';

  @override
  String get insightsRangeMonthToDate => 'Den här månaden hittills';

  @override
  String get insightsRangeMtd => 'Den här månaden';

  @override
  String get insightsRangeYearToDate => 'I år hittills';

  @override
  String get insightsRangeYtd => 'I år';

  @override
  String get insightsRefreshError =>
      'Kunde inte uppdatera — visar den senaste laddade datan';

  @override
  String get insightsTableAvgPerDay => 'GENOMSNITT/DAG';

  @override
  String get insightsTableCategory => 'KATEGORI';

  @override
  String get insightsTableCompareNote =>
      'Förändring jämfört med föregående period';

  @override
  String get insightsTableCurrent => 'NUVARANDE';

  @override
  String get insightsTableDelta => 'Förändring';

  @override
  String get insightsTablePrevious => 'TIDIGARE';

  @override
  String get insightsTableShare => 'ANDEL';

  @override
  String get insightsTableTotal => 'TOTALT';

  @override
  String get insightsTimeAnalysisTitle => 'Tidsanalys';

  @override
  String get insightsUncategorized => 'Okategoriserad';

  @override
  String get journalCopyImageLabel => 'Kopiera bilden';

  @override
  String get journalDateFromLabel => 'Datum från:';

  @override
  String get journalDateInvalid => 'Ogiltigt datumintervall';

  @override
  String get journalDateLabel => 'Datum';

  @override
  String get journalDateNowButton => 'Nu';

  @override
  String get journalDateSaveButton => 'Spara';

  @override
  String get journalDateTimeRangeTitle => 'Datum och tid';

  @override
  String get journalDateToLabel => 'Datum till:';

  @override
  String get journalDeleteConfirm => 'Ja, ta bort denna post';

  @override
  String get journalDeleteFailed => 'Posten kunde inte raderas — försök igen';

  @override
  String get journalDeleteHint => 'Ta bort posten';

  @override
  String get journalDeleteQuestion => 'Vill du ta bort denna journalpost?';

  @override
  String get journalDurationLabel => 'Varaktighet';

  @override
  String get journalEndDateLabel => 'Slutdatum';

  @override
  String get journalEndsAnotherDayHint => 'Välj ett separat slutdatum';

  @override
  String get journalEndsAnotherDayLabel => 'Slutar på en annan dag';

  @override
  String get journalEndTimeLabel => 'Sluttid';

  @override
  String get journalEntryExpandLabel => 'Expandera post';

  @override
  String get journalFilterEntryTypesTitle => 'Posttyper';

  @override
  String get journalFilterFlagged => 'Flaggad';

  @override
  String get journalFilterPrivate => 'Privat';

  @override
  String get journalFilterShowTitle => 'Visa';

  @override
  String get journalFilterStarred => 'Stjärnmärkta';

  @override
  String get journalFilterTitle => 'Filtrera journal';

  @override
  String get journalHideLinkHint => 'Dölj länk';

  @override
  String get journalHideMapHint => 'Göm kartan';

  @override
  String get journalLinkedEntriesActivityFilterAudio => 'Ljud';

  @override
  String get journalLinkedEntriesActivityFilterCode => 'Kod';

  @override
  String get journalLinkedEntriesActivityFilterImages => 'Bilder';

  @override
  String get journalLinkedEntriesActivityFilterTimer => 'Timer';

  @override
  String get journalLinkedEntriesActivityFilterVideos => 'Videor';

  @override
  String get journalLinkedEntriesFilterModalTitle => 'Filtrera och sortera';

  @override
  String get journalLinkedEntriesShowFlaggedOnly =>
      'Visa endast flaggade bidrag';

  @override
  String get journalLinkedEntriesShowHidden => 'Visa dolda poster';

  @override
  String get journalLinkedEntriesSortLabel => 'Sortera efter';

  @override
  String get journalLinkedEntriesSortNewestFirst => 'Nyaste först';

  @override
  String get journalLinkedEntriesSortOldestFirst => 'Äldsta först';

  @override
  String get journalLinkedFromLabel => 'Länkad från:';

  @override
  String get journalLinkFromHint => 'Länk från';

  @override
  String get journalLinkToHint => 'Länk till';

  @override
  String journalOvernightNextDay(String date) {
    return 'Slutar $date (nästa dag)';
  }

  @override
  String get journalPrivateTooltip => 'Endast privat';

  @override
  String get journalSearchHint => 'Sökjournal...';

  @override
  String get journalSetEndDateTimeNowSemantic =>
      'Sätt slutdatum och tid till nu';

  @override
  String get journalSetStartDateTimeNowSemantic =>
      'Sätt startdatum och tid till nu';

  @override
  String get journalShareHint => 'Dela';

  @override
  String get journalShowLinkHint => 'Showlänk';

  @override
  String get journalShowMapHint => 'Visa karta';

  @override
  String get journalStartDateLabel => 'Startdatum';

  @override
  String get journalStartTimeLabel => 'Starttid';

  @override
  String get journalTodayButton => 'Idag';

  @override
  String get journalToggleFlaggedTitle => 'Flaggad';

  @override
  String get journalTogglePrivateTitle => 'Privat';

  @override
  String get journalToggleStarredTitle => 'Favorit';

  @override
  String get journalUnlinkConfirm => 'Ja, koppla bort posten';

  @override
  String get journalUnlinkHint => 'Avlänka';

  @override
  String get journalUnlinkQuestion =>
      'Är du säker på att du vill koppla bort detta inlägg?';

  @override
  String get keyboardCommandActivate => 'Aktivera fokuserat föremål';

  @override
  String get keyboardCommandCategoryCreation => 'Skapandet';

  @override
  String get keyboardCommandCategoryEditing => 'Redigering';

  @override
  String get keyboardCommandCategoryGeneral => 'Allmänt';

  @override
  String get keyboardCommandCategoryListsAndControls => 'Listor och kontroller';

  @override
  String get keyboardCommandCategoryNavigation => 'Navigering';

  @override
  String get keyboardCommandCategoryView => 'Vy';

  @override
  String get keyboardCommandCreateInContext => 'Skapa i aktuell vy';

  @override
  String get keyboardCommandFocusSearch => 'Fokussökning';

  @override
  String get keyboardCommandMoveDown => 'Flytta fokuserat föremål nedåt';

  @override
  String get keyboardCommandMoveUp => 'Flytta fokuserat föremål uppåt';

  @override
  String keyboardCommandNavigate(String destination) {
    return 'Gå till $destination';
  }

  @override
  String get keyboardCommandNextRegion => 'Fokusera nästa ruta';

  @override
  String get keyboardCommandOpenPalette => 'Öppna kommandopalett';

  @override
  String get keyboardCommandPageDown => 'Flytta ner en sida';

  @override
  String get keyboardCommandPageUp => 'Flytta fram en sida';

  @override
  String get keyboardCommandPreviousRegion => 'Fokusera föregående panel';

  @override
  String get keyboardCommandRefresh => 'Uppdatera aktuell vy';

  @override
  String get keyboardCommandRename => 'Byt namn på fokuserad artikel';

  @override
  String get keyboardCommandSelectFirst => 'Välj första objektet';

  @override
  String get keyboardCommandSelectLast => 'Välj sista punkten';

  @override
  String get keyboardCommandSelectNext => 'Välj nästa punkt';

  @override
  String get keyboardCommandSelectPrevious => 'Välj föregående punkt';

  @override
  String get keyboardCommandToggle => 'Växla fokuserat föremål';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyArrowDown => 'Nedåtpil';

  @override
  String get keyboardKeyArrowLeft => 'Vänsterpil';

  @override
  String get keyboardKeyArrowRight => 'Högerpil';

  @override
  String get keyboardKeyArrowUp => 'Uppåtpil';

  @override
  String get keyboardKeyControl => 'Ctrl';

  @override
  String get keyboardKeyDelete => 'Radera';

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
  String get keyboardKeySpace => 'Mellanslag';

  @override
  String get keyboardResizeDividerLabel => 'Storleksjustera rutorna';

  @override
  String keyboardResizeDividerValue(int value, int min, int max) {
    return 'Panelstorlek: $value pixlar. Tillåtet intervall: $min–$max pixlar.';
  }

  @override
  String get keyboardShortcutsNoResults => 'Inga genvägar matchar din sökning';

  @override
  String get keyboardShortcutsSearchHint => 'Sökgenvägar...';

  @override
  String get keyboardShortcutsSubtitle =>
      'Varje skrivbordskommando och dess nuvarande tangentbordskombination.';

  @override
  String get keyboardShortcutsTitle => 'Tangentbordsgenvägar';

  @override
  String knowledgeGraphAgeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar sedan',
      one: '1 dag sedan',
    );
    return '$_temp0';
  }

  @override
  String knowledgeGraphAgeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count månader sedan',
      one: '1 månad sedan',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeToday => 'Idag';

  @override
  String knowledgeGraphAgeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veckor sedan',
      one: ' 1 vecka sedan',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeYesterday => 'Igår';

  @override
  String get knowledgeGraphBack => 'Tillbaka';

  @override
  String get knowledgeGraphCloseDetails => 'Närbild';

  @override
  String get knowledgeGraphDensity => 'Täthet';

  @override
  String get knowledgeGraphDensityBalanced => 'Balanserad';

  @override
  String get knowledgeGraphDensityCalm => 'Lugn';

  @override
  String get knowledgeGraphDensityExplore => 'Utforska';

  @override
  String get knowledgeGraphEmpty => 'Inga länkar att utforska än';

  @override
  String get knowledgeGraphEntryLoadError => 'Kunde inte ladda denna post';

  @override
  String get knowledgeGraphEntryNotFound => 'Inlägg ej hittat';

  @override
  String get knowledgeGraphError => 'Kunde inte ladda kunskapsgrafen';

  @override
  String get knowledgeGraphFilterCategories => 'Kategorier';

  @override
  String get knowledgeGraphFilterRecency => 'Aktualitet';

  @override
  String get knowledgeGraphFilterRelations => 'Relationer';

  @override
  String get knowledgeGraphFilters => 'Filter';

  @override
  String get knowledgeGraphFilterTaskStatus => 'Uppgiftsstatus';

  @override
  String get knowledgeGraphFilterTypes => 'Typer';

  @override
  String get knowledgeGraphForward => 'Framåt';

  @override
  String get knowledgeGraphLast30Days => 'Senaste 30 dagarna';

  @override
  String get knowledgeGraphLast7Days => 'Senaste 7 dagarna';

  @override
  String get knowledgeGraphLast90Days => 'Senaste 90 dagarna';

  @override
  String knowledgeGraphLinkedSection(int count) {
    return 'LÄNKAD · $count';
  }

  @override
  String get knowledgeGraphMoreBelow => 'Mer nedan';

  @override
  String get knowledgeGraphMoreLinks => 'fler länkar';

  @override
  String knowledgeGraphNodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noder',
      one: '1 nod',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphNodeTypeAiSummary => 'AI-sammanfattning';

  @override
  String get knowledgeGraphNodeTypeAudioNote => 'Ljudnot';

  @override
  String get knowledgeGraphNodeTypeChecklist => 'Checklista';

  @override
  String get knowledgeGraphNodeTypeChecklistItem => 'Checklista';

  @override
  String get knowledgeGraphNodeTypeNote => 'Not';

  @override
  String get knowledgeGraphNodeTypePhoto => 'Foto';

  @override
  String get knowledgeGraphNodeTypeProject => 'Projekt';

  @override
  String get knowledgeGraphNodeTypeRating => 'Betyg';

  @override
  String get knowledgeGraphNodeTypeTask => 'Uppgift';

  @override
  String get knowledgeGraphOneHop => '1 steg';

  @override
  String get knowledgeGraphOpenDetails => 'Öppna detaljer';

  @override
  String get knowledgeGraphOpenPhoto => 'Visa fotot i helskärm';

  @override
  String knowledgeGraphPhotosSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'FOTON · $count',
      one: 'FOTO · 1',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphRecenter => 'Nyare';

  @override
  String get knowledgeGraphRecentToOlder => 'nyligen → äldre';

  @override
  String get knowledgeGraphRelationAiSource => 'AI-källa';

  @override
  String get knowledgeGraphRelationAssociation => 'Länkad post';

  @override
  String get knowledgeGraphRelationChecklist => 'Checklista';

  @override
  String get knowledgeGraphRelationInProject => 'I projektet';

  @override
  String get knowledgeGraphRelationLinkedTask => 'Länkad uppgift';

  @override
  String get knowledgeGraphRelationNoteLog => 'Anteckning / Logg';

  @override
  String get knowledgeGraphRelationRating => 'Betyg';

  @override
  String get knowledgeGraphSummarySection => 'SAMMANFATTNING';

  @override
  String get knowledgeGraphTitle => 'Kunskapsgraf';

  @override
  String get knowledgeGraphTooltip => 'Utforska länkar';

  @override
  String get knowledgeGraphTopologyOverview => 'Topologiöversikt';

  @override
  String get knowledgeGraphTwoHops => '2 steg';

  @override
  String get knowledgeGraphViewConnections => 'Anslutningar';

  @override
  String get knowledgeGraphViewGraph => 'Graf';

  @override
  String knowledgeGraphWalkHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noder',
      one: '1 nod',
    );
    return 'Tryck på en nod för att gå · $_temp0';
  }

  @override
  String get linkBlocksCycleErrorMessage =>
      'Det skulle skapa en blockeringscykel – välj en annan uppgift.';

  @override
  String linkCreatedMessage(String relation, String title) {
    return '$relation: $title';
  }

  @override
  String get linkCreatedUndo => 'Ångra';

  @override
  String get linkCreateFailedMessage =>
      'Länken kunde inte skapas. Försök igen.';

  @override
  String get linkedTaskImageBadge => 'Från länkad uppgift';

  @override
  String get linkedTasksAdd => 'Lägg till länkad uppgift';

  @override
  String get linkedTasksAddHint => 'Namnge en ny uppgift eller hitta en';

  @override
  String get linkedTasksAddTitle => 'Vad är uppgiften?';

  @override
  String linkedTasksAlreadyLinked(String relation) {
    return 'Redan länkad · $relation';
  }

  @override
  String get linkedTasksCreated => 'Skapad och länkad';

  @override
  String linkedTasksCreateNamed(String title) {
    return 'Skapa ”$title”';
  }

  @override
  String get linkedTasksEdit => 'Redigera länkade uppgifter';

  @override
  String get linkedTasksLinked => 'Länkad';

  @override
  String get linkedTasksLinkHeading => 'Länka en du har';

  @override
  String get linkedTasksMoreRelations => 'Fler…';

  @override
  String get linkedTasksOrLinkHeading => 'Eller länka en du har';

  @override
  String get linkedTasksRelationQuestion => 'Hur hör de ihop?';

  @override
  String get linkedTasksRemove => 'Ta bort länken';

  @override
  String get linkedTasksRemoved => 'Länken borttagen';

  @override
  String linkedTasksShowAll(int count) {
    return 'Visa alla $count';
  }

  @override
  String get linkedTasksTitle => 'Länkade uppgifter';

  @override
  String get linkPhraseBasic => 'Relaterad';

  @override
  String get linkPhraseBlocksInverse => 'Blockeras av';

  @override
  String get linkPhraseBlocksPrimary => 'Blockerar';

  @override
  String get linkPhraseDuplicatesInverse => 'Dupliceras av';

  @override
  String get linkPhraseDuplicatesPrimary => 'Duplicerar';

  @override
  String get linkPhraseFixesInverse => 'Åtgärdas av';

  @override
  String get linkPhraseFixesPrimary => 'Åtgärdar';

  @override
  String get linkPhraseFollowsUpInverse => 'Uppföljning';

  @override
  String get linkPhraseFollowsUpPrimary => 'Följer upp';

  @override
  String get linkPhraseSupersedesInverse => 'Ersätts av';

  @override
  String get linkPhraseSupersedesPrimary => 'Ersätter';

  @override
  String get linkSentenceBasic => 'De är bara relaterade';

  @override
  String get linkSentenceBlocksInverse =>
      'Den måste vara klar före den här uppgiften';

  @override
  String get linkSentenceBlocksPrimary =>
      'Den här uppgiften måste vara klar före den';

  @override
  String get linkSentenceDuplicatesInverse =>
      'Den är en dubblett av den här uppgiften';

  @override
  String get linkSentenceDuplicatesPrimary =>
      'Den här uppgiften är en dubblett av den';

  @override
  String get linkSentenceFixesInverse => 'Den åtgärdar den här uppgiften';

  @override
  String get linkSentenceFixesPrimary => 'Den här uppgiften åtgärdar den';

  @override
  String get linkSentenceFollowsUpInverse =>
      'Den kommer efter den här uppgiften';

  @override
  String get linkSentenceFollowsUpPrimary =>
      'Den här uppgiften kommer efter den';

  @override
  String get linkSentenceSupersedesInverse => 'Den ersätter den här uppgiften';

  @override
  String get linkSentenceSupersedesPrimary => 'Den här uppgiften ersätter den';

  @override
  String linkSummaryBasic(Object target) {
    return 'Denna uppgift relaterar till $target';
  }

  @override
  String linkSummaryBlocksInverse(Object target) {
    return 'Denna uppgift blockeras av $target';
  }

  @override
  String linkSummaryBlocksPrimary(Object target) {
    return 'Denna uppgift blockerar $target';
  }

  @override
  String linkSummaryDuplicatesInverse(Object target) {
    return 'Denna uppgift dupliceras av $target';
  }

  @override
  String linkSummaryDuplicatesPrimary(Object target) {
    return 'Denna uppgift duplicerar $target';
  }

  @override
  String linkSummaryFixesInverse(Object target) {
    return 'Denna uppgift åtgärdas av $target';
  }

  @override
  String linkSummaryFixesPrimary(Object target) {
    return 'Denna uppgift åtgärdar $target';
  }

  @override
  String linkSummaryFollowsUpInverse(Object target) {
    return 'Denna uppgift har uppföljningen $target';
  }

  @override
  String linkSummaryFollowsUpPrimary(Object target) {
    return 'Denna uppgift följer upp $target';
  }

  @override
  String get linkSummaryNewTaskBasic =>
      'Denna uppgift relaterar till den nya uppgiften';

  @override
  String get linkSummaryNewTaskBlocksInverse =>
      'Den nya uppgiften blockerar denna uppgift';

  @override
  String get linkSummaryNewTaskBlocksPrimary =>
      'Denna uppgift blockerar den nya uppgiften';

  @override
  String get linkSummaryNewTaskDuplicatesInverse =>
      'Den nya uppgiften duplicerar denna uppgift';

  @override
  String get linkSummaryNewTaskDuplicatesPrimary =>
      'Denna uppgift duplicerar den nya uppgiften';

  @override
  String get linkSummaryNewTaskFixesInverse =>
      'Den nya uppgiften åtgärdar denna uppgift';

  @override
  String get linkSummaryNewTaskFixesPrimary =>
      'Denna uppgift åtgärdar den nya uppgiften';

  @override
  String get linkSummaryNewTaskFollowsUpInverse =>
      'Den nya uppgiften följer upp denna uppgift';

  @override
  String get linkSummaryNewTaskFollowsUpPrimary =>
      'Denna uppgift följer upp den nya uppgiften';

  @override
  String get linkSummaryNewTaskSupersedesInverse =>
      'Den nya uppgiften ersätter denna uppgift';

  @override
  String get linkSummaryNewTaskSupersedesPrimary =>
      'Denna uppgift ersätter den nya uppgiften';

  @override
  String linkSummarySupersedesInverse(Object target) {
    return 'Denna uppgift ersätts av $target';
  }

  @override
  String linkSummarySupersedesPrimary(Object target) {
    return 'Denna uppgift ersätter $target';
  }

  @override
  String listenEpisodeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString avsnitt',
      one: '1 avsnitt',
    );
    return '$_temp0';
  }

  @override
  String get listenOpenInSpotify => 'Öppna i Spotify';

  @override
  String listenPlayedFor(String duration) {
    return 'Spelades i $duration';
  }

  @override
  String listenSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString låtar',
      one: '1 låt',
    );
    return '$_temp0';
  }

  @override
  String get listPaneHideTooltip => 'Dölj lista';

  @override
  String get listPaneShowTooltip => 'Visa lista';

  @override
  String get lockdownMenuActiveHeader => 'Låst';

  @override
  String get lockdownMenuClear => 'Avsluta låsningen';

  @override
  String get lockdownMenuHeader => 'Lås till en kategori';

  @override
  String get lockdownMenuNoCategories => 'Inga kategorier ännu';

  @override
  String get lockdownMenuSemanticsLabel => 'Låsningsmeny';

  @override
  String get logbookEmptyHint =>
      'Skapa din första post för att börja skriva dagbok.';

  @override
  String get logbookEmptyTitle => 'Din loggbok är tom';

  @override
  String get logbookNewEntriesHint => 'Nya poster öppnas här.';

  @override
  String get logbookNoMatchesHint =>
      'Justera din sökning eller dina filter för att se mer.';

  @override
  String get logbookNoMatchesTitle => 'Inga poster matchar';

  @override
  String get loggingDomainAgentRuntime => 'Agentens runtime';

  @override
  String get loggingDomainAgentWorkflow => 'Agentens arbetsflöde';

  @override
  String get loggingDomainAi => 'AI';

  @override
  String get loggingDomainCalendar => 'Kalender och tid';

  @override
  String get loggingDomainChat => 'Chatt';

  @override
  String get loggingDomainDailyOs => 'Daily OS';

  @override
  String get loggingDomainDatabase => 'Databas';

  @override
  String get loggingDomainGeneral => 'Allmänt';

  @override
  String get loggingDomainHabits => 'Vanor';

  @override
  String get loggingDomainHealth => 'Hälsa';

  @override
  String get loggingDomainLabels => 'Etiketter';

  @override
  String get loggingDomainLocation => 'Plats';

  @override
  String get loggingDomainNavigation => 'Navigering';

  @override
  String get loggingDomainNotifications => 'Notiser';

  @override
  String get loggingDomainOnboarding => 'Onboarding och FTUE';

  @override
  String get loggingDomainPersistence => 'Beständighet';

  @override
  String get loggingDomainRatings => 'Betyg';

  @override
  String get loggingDomainScreenshots => 'Skärmdumpar';

  @override
  String get loggingDomainSettings => 'Inställningar';

  @override
  String get loggingDomainSpeech => 'Tal och ljud';

  @override
  String get loggingDomainSync => 'Synk';

  @override
  String get loggingDomainTasks => 'Uppgifter och checklistor';

  @override
  String get loggingDomainTheming => 'Tematisering';

  @override
  String get loggingDomainWhatsNew => 'Vad är nytt';

  @override
  String get maintenanceCheckIntegrity => 'Kontrollera databasens integritet';

  @override
  String get maintenanceCheckIntegrityDescription =>
      'Kontrollera att databasfilerna är intakta';

  @override
  String maintenanceCheckIntegrityFailed(String databases) {
    return 'Problem hittades i: $databases.';
  }

  @override
  String maintenanceCheckIntegrityOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alla $count databaser är intakta.',
      one: 'Databasen är intakt.',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfill => 'Djup återfyllning';

  @override
  String maintenanceDeepBackfillComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poster listade för dina andra enheter',
      one: '1 post listad för dina andra enheter',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfillConfirm => 'Ja, starta';

  @override
  String get maintenanceDeepBackfillDescription =>
      'Jämför alla poster med dina andra enheter och fyll luckorna';

  @override
  String get maintenanceDeepBackfillMessage =>
      'Detta skickar en lista över alla poster på den här enheten, även raderade, till dina andra enheter. Varje enhet jämför den med sina egna poster, begär det som saknas och skickar tillbaka det som den här enheten saknar. Dina andra enheter måste vara online för att svara.';

  @override
  String maintenanceDeepBackfillProgress(int advertised, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'poster listade',
      one: 'post listad',
    );
    return '$advertised av $total $_temp0';
  }

  @override
  String get maintenanceDeleteAgentDb => 'Databas för borttagningsagenter';

  @override
  String get maintenanceDeleteAgentDbDescription =>
      'Ta bort agentdatabasen och starta om appen';

  @override
  String get maintenanceDeleteDatabaseConfirm => 'Ja, ta bort databasen';

  @override
  String maintenanceDeleteDatabaseQuestion(String databaseName) {
    return 'Är du säker på att du vill radera $databaseName-databasen?';
  }

  @override
  String get maintenanceDeleteEditorDb => 'Ta bort editordatabasen';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Ta bort editor drafts-databasen';

  @override
  String get maintenanceDeleteSyncDb => 'Ta bort synkdatabasen';

  @override
  String get maintenanceDeleteSyncDbDescription => 'Ta bort synkdatabas';

  @override
  String get maintenanceGenerateEmbeddings => 'Generera inbäddningar';

  @override
  String get maintenanceGenerateEmbeddingsCategories => 'Kategorier';

  @override
  String get maintenanceGenerateEmbeddingsConfirm => 'Ja, generera';

  @override
  String get maintenanceGenerateEmbeddingsDescription =>
      'Generera inbäddningar för poster i utvalda kategorier';

  @override
  String maintenanceGenerateEmbeddingsProgress(
    int processed,
    int total,
    int embedded,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$processed / $total poster ($embedded inbäddade)',
      one: '$processed / $total post ($embedded inbäddad)',
    );
    return '$_temp0';
  }

  @override
  String get maintenancePopulatePhaseAgentEntities => 'Bearbetningsagenter...';

  @override
  String get maintenancePopulatePhaseAgentLinks =>
      'Kopplingar till behandlingsagent...';

  @override
  String get maintenancePopulatePhaseJournal =>
      'Bearbetar journalanteckningar...';

  @override
  String get maintenancePopulatePhaseLinks => 'Behandlar inmatningslänkar...';

  @override
  String get maintenancePopulateSequenceLog => 'Fyll i synksekvenslogg';

  @override
  String maintenancePopulateSequenceLogComplete(int count) {
    return '$count indexerade poster';
  }

  @override
  String get maintenancePopulateSequenceLogConfirm => 'Ja, fyll i';

  @override
  String get maintenancePopulateSequenceLogDescription =>
      'Indexera befintliga poster för backfill-stöd';

  @override
  String get maintenancePopulateSequenceLogMessage =>
      'Detta skannar alla journalposter och lägger till dem i synkroniseringssekvensloggen. Detta möjliggör backfill-svar för poster skapade innan denna funktion lades till.';

  @override
  String get maintenancePurgeDeleted => 'Rensa bort raderade objekt';

  @override
  String get maintenancePurgeDeletedConfirm => 'Ja, rensa ut allt';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Rensa alla raderade föremål permanent';

  @override
  String get maintenancePurgeDeletedMessage =>
      'Är du säker på att du vill rensa alla raderade objekt? Denna åtgärd kan inte göras ogjort.';

  @override
  String get maintenancePurgeSentOutbox => 'Rensa gamla ut-ut-varor';

  @override
  String get maintenancePurgeSentOutboxConfirm => 'Ja, rensa';

  @override
  String get maintenancePurgeSentOutboxDescription =>
      'Radera rader som skickats ut käll äldre än 7 dagar och hämta disken';

  @override
  String get maintenancePurgeSentOutboxQuestion =>
      'Purge skickade ut utkorgsartiklar äldre än 7 dagar? Detta raderar redan skickade rader i bitar och kör VACUUM för att återta disken. Väntande och felposter sparas.';

  @override
  String get maintenanceRecreateFts5 => 'Återskapa fulltextindex';

  @override
  String get maintenanceRecreateFts5Confirm => 'Ja, återskapa index';

  @override
  String get maintenanceRecreateFts5Description =>
      'Återskapa fulltext-sökindex';

  @override
  String get maintenanceRecreateFts5Message =>
      'Är du säker på att du vill återskapa fulltextindexet? Detta kan ta lite tid.';

  @override
  String get maintenanceRepairScreenshotPaths =>
      'Reparera lagring av skärmbilder';

  @override
  String get maintenanceRepairScreenshotPathsDescription =>
      'Flytta skärmbilder som äldre versioner sparade till rätt mapp så att AI-bildanalys kan läsa dem.';

  @override
  String maintenanceRepairScreenshotPathsResult(
    int repaired,
    int missing,
    int conflicts,
    int failed,
  ) {
    return 'Reparation av skärmbilder klar: $repaired åtgärdade, $missing saknas, $conflicts konflikter, $failed misslyckades.';
  }

  @override
  String get maintenanceRestoreMissingSleep => 'Återställ saknad sömn';

  @override
  String get maintenanceRestoreMissingSleepDescription =>
      'Bygger upp den lätta sömnen från tidigare nätter, som en äldre version utelämnade ur diagrammet Sover.';

  @override
  String maintenanceRestoreMissingSleepResult(
    int created,
    int scanned,
    int failed,
  ) {
    return 'Sömn återställd: $created tillagda av $scanned kontrollerade, $failed misslyckades.';
  }

  @override
  String get maintenanceReSync => 'Meddelandehistorik';

  @override
  String get maintenanceReSyncAgentEntities => 'Agententiteter';

  @override
  String get maintenanceReSyncAgentLinks => 'Agentlänkar';

  @override
  String get maintenanceReSyncCompleteDescription =>
      'Dina andra enheter får dem när synkroniseringen har hunnit ikapp.';

  @override
  String get maintenanceReSyncCompleteTitle => 'Meddelanden i kö';

  @override
  String get maintenanceReSyncCustom => 'Anpassat';

  @override
  String get maintenanceReSyncDescription =>
      'Köa meddelanden för dina andra enheter';

  @override
  String get maintenanceReSyncEntityTypes => 'Enhetstyper';

  @override
  String get maintenanceReSyncEverything => 'Allt';

  @override
  String get maintenanceReSyncFailed =>
      'Meddelandena kunde inte köas. Försök igen.';

  @override
  String get maintenanceReSyncInvalidRange => 'Start måste vara före slut';

  @override
  String get maintenanceReSyncJournalEntities => 'Tidskriftsenheter';

  @override
  String get maintenanceReSyncLast30Days => 'Senaste 30 dagarna';

  @override
  String maintenanceReSyncPartialDescription(int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed poster misslyckades. Försök bara med de posterna igen.',
      one: '1 post misslyckades. Försök bara med den posten igen.',
    );
    return '$_temp0';
  }

  @override
  String maintenanceReSyncPartialTitle(int succeeded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'meddelanden har lagts',
      one: 'meddelande har lagts',
    );
    return '$succeeded av $total $_temp0 i kö';
  }

  @override
  String get maintenanceReSyncRetryFailed =>
      'Försök igen med misslyckade poster';

  @override
  String get maintenanceReSyncSelectAtLeastOne => 'Välj minst en entitetstyp';

  @override
  String get maintenanceReSyncSending => 'Förbereder meddelanden';

  @override
  String get maintenanceReSyncStart => 'Start';

  @override
  String get maintenanceSyncDefinitions =>
      'Synkronisera mätbara saker, instrumentpaneler, vanor, kategorier, AI-inställningar';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Synkronisera mätbara saker, instrumentpaneler, vanor, kategorier och AI-inställningar';

  @override
  String markdownRemoteImageBlocked(String host) {
    return 'Bild från $host laddades inte';
  }

  @override
  String get matrixStatsConflicts => 'Konflikter';

  @override
  String get matrixStatsCopyDiagnostics => 'Kopiera diagnostik';

  @override
  String get matrixStatsCopyDiagnosticsTooltip =>
      'Kopiera synkdiagnostik till urklippet';

  @override
  String get matrixStatsDbApplied => 'DB Applied';

  @override
  String get matrixStatsDbApply => 'DB Apply';

  @override
  String get matrixStatsDbIgnoredVectorClock => 'DB ignorerad (VectorClock)';

  @override
  String get matrixStatsDbMissingBase => 'DB saknar bas';

  @override
  String matrixStatsDbMissingBaseValue(Object count) {
    return 'DB saknar bas: $count';
  }

  @override
  String get matrixStatsDiagnostics => 'Diagnostik';

  @override
  String matrixStatsDroppedByType(Object type) {
    return 'Tappad ($type)';
  }

  @override
  String get matrixStatsEntryLinkNoops => 'EntryLink No-ops';

  @override
  String get matrixStatsForceRescan => 'Force Omscan';

  @override
  String get matrixStatsForceRescanTooltip => 'Tvinga om och ta igen nu';

  @override
  String get matrixStatsLastIgnored => 'Senast ignorerade:';

  @override
  String get matrixStatsLegendTooltip =>
      'Legend:\n• dbApplied = skrivna databasrader\n• dbIgnoredByVectorClock = äldre eller identiska inkommande data ignorerade av databasen\n• conflictsCreated = samtidiga vektorklockor loggade\n• dbMissingBase = överhoppad i väntan på ett saknat beroende\n• dbEntryLinkNoop = länken finns redan, inget skrevs\n• droppedByType.<type> = bortsorterade per typ efter försök eller ignorerade äldre meddelanden\n• queueActive = inkommande händelser som ännu inte tillämpats\n• signalConnectivity = synkroniseringsknuffar efter att anslutningen kom tillbaka';

  @override
  String get matrixStatsQueueActive => 'Kö (aktiv)';

  @override
  String get matrixStatsRefresh => 'Uppdatera';

  @override
  String get matrixStatsRefreshDiagnosticsTooltip => 'Uppdatera diagnostik';

  @override
  String get matrixStatsRetryNow => 'Försök igen nu';

  @override
  String get matrixStatsRetryNowTooltip =>
      'Försök igen väntade misslyckanden nu';

  @override
  String get matrixStatsSignals => 'Signaler';

  @override
  String get matrixStatsSignalsConnectivity => 'Signaler (anslutning)';

  @override
  String get matrixStatsTopKpis => 'Topp-KPI:er';

  @override
  String get measurableChoiceNotFound => 'Borttaget val';

  @override
  String get measurableDeleteConfirm => 'Ja, radera detta mätvärde';

  @override
  String get measurableDeleteQuestion =>
      'Vill du ta bort denna mätbara datatyp?';

  @override
  String get measurableNotFound => 'Mätbar inte hittad';

  @override
  String get measurementChoicePrompt => 'Välj ett';

  @override
  String measurementChoiceSelectSemantic(String title) {
    return 'Välj $title';
  }

  @override
  String get measurementCommentHint => 'Lägg till en anteckning (valfritt)';

  @override
  String get measurementCommentSemantic => 'Kommentar, valfritt';

  @override
  String measurementObservedAtChangeSemantic(String dateTime) {
    return 'Observerad vid $dateTime. Ändra datum och tid.';
  }

  @override
  String get measurementQuickAddLabel => 'Snabblogg';

  @override
  String measurementQuickLogSemantic(String value) {
    return 'Logga $value omedelbart';
  }

  @override
  String get measurementSaveError =>
      'Kunde inte spara den här mätningen. Försök igen.';

  @override
  String get measurementSetObservedAtNowSemantic =>
      'Sätt datum och tid för observerat till nu';

  @override
  String get measurementTimeLabel => 'Tid';

  @override
  String measurementValueSemantic(String measurable) {
    return 'Värde för $measurable';
  }

  @override
  String get mediaShowInFileExplorerAction => 'Visa i Filutforskaren';

  @override
  String get mediaShowInFilesAction => 'Visa i filer';

  @override
  String get mediaShowInFinderAction => 'Visa i Finder';

  @override
  String get medicationChoose => 'Välj i Apple Hälsa';

  @override
  String get medicationDose => 'Vanlig dos per dag';

  @override
  String get medicationFailed => 'Medicinerna kunde inte läsas. Försök igen.';

  @override
  String get medicationHelp =>
      'Välj medicinerna för den här vanan och ange din vanliga dos. Vanan bockas av när alla har tagits den dagen.';

  @override
  String get medicationNone =>
      'Lotti ser inga mediciner än. Välj i Apple Hälsa vilka den får läsa.';

  @override
  String get medicationTitle => 'Mediciner från Apple Hälsa';

  @override
  String get modalityAudioDescription => 'Ljudbearbetningsmöjligheter';

  @override
  String get modalityAudioName => 'Ljud';

  @override
  String get modalityImageDescription => 'Bildbehandlingsmöjligheter';

  @override
  String get modalityImageName => 'Bild';

  @override
  String get modalityTextDescription => 'Textbaserat innehåll och bearbetning';

  @override
  String get modalityTextName => 'Text';

  @override
  String get modelAddPageTitle => 'Lägg till modell';

  @override
  String get modelChoiceAnswerer => 'Vem svarar?';

  @override
  String modelChoiceAnswers(String model) {
    return '$model svarar';
  }

  @override
  String get modelChoiceInTheCloud => 'I molnet';

  @override
  String get modelChoiceOnThisDevice => 'På den här enheten';

  @override
  String get modelChoiceRunsHere => 'körs på den här enheten';

  @override
  String modelChoiceSentTo(String provider) {
    return 'skickas till $provider';
  }

  @override
  String get modelChoiceUsual => 'din vanliga modell';

  @override
  String get modelChoiceWriter => 'Vem skriver det?';

  @override
  String get modelEditBackTooltip => 'Tillbaka';

  @override
  String get modelEditDescriptionHint => 'Beskriv denna modell';

  @override
  String get modelEditDescriptionLabel => 'Beskrivning';

  @override
  String get modelEditDisplayNameHint => 'Ett vänligt namn för denna modell';

  @override
  String get modelEditDisplayNameLabel => 'Visningsnamn';

  @override
  String get modelEditFunctionCallingDescription =>
      'Denna modell stödjer funktion och verktygsanrop.';

  @override
  String get modelEditFunctionCallingLabel => 'Funktionsanrop';

  @override
  String get modelEditGeminiThinkingModeLabel => 'Gemini-tänkeläge';

  @override
  String get modelEditInputModalitiesHint => 'Välj ingångstyper';

  @override
  String get modelEditInputModalitiesLabel => 'Inmatningsmodaliteter';

  @override
  String get modelEditLoadError =>
      'Misslyckades med att ladda modellkonfigurationen';

  @override
  String get modelEditMaxTokensHint => 'Valfritt — lämna tomt för obegränsat';

  @override
  String get modelEditMaxTokensLabel => 'Max-fullbordande-tokens';

  @override
  String get modelEditModalityNoneSelected => 'Ingen vald';

  @override
  String get modelEditOutputModalitiesHint => 'Välj utdatatyper';

  @override
  String get modelEditOutputModalitiesLabel => 'Utdatamodaliteter';

  @override
  String get modelEditPageTitle => 'Redigera modell';

  @override
  String get modelEditProviderHint => 'Välj en leverantör';

  @override
  String get modelEditProviderLabel => 'Leverantör';

  @override
  String get modelEditProviderModelIdHint => 'T.ex. GPT-4-Turbo';

  @override
  String get modelEditProviderModelIdLabel => 'Leverantörsmodell-ID';

  @override
  String get modelEditReasoningDescription =>
      'Denna modell kan tänka innan den svarar. För modeller som stöds väljer du i profilen hur mycket.';

  @override
  String get modelEditReasoningLabel => 'Kan tänka';

  @override
  String get modelEditSectionCapabilities => 'Kapabiliteter';

  @override
  String get modelEditSectionIdentity => 'Identitet';

  @override
  String modelManagementSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'er',
      one: '',
    );
    return '$count modell$_temp0 vald';
  }

  @override
  String get momentAnswerHint => 'Ta den tid du behöver';

  @override
  String get momentAnswerLabel => 'Ditt svar';

  @override
  String get momentAnswerNotSaved => 'Ditt svar är inte sparat.';

  @override
  String get momentAnswerSave => 'Spara inlägg';

  @override
  String momentMissingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personer kunde inte läggas till',
      one: '1 person kunde inte läggas till',
    );
    return '$_temp0';
  }

  @override
  String momentMissingPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foton eller videor kunde inte läggas till',
      one: '1 foto eller video kunde inte läggas till',
    );
    return '$_temp0';
  }

  @override
  String momentNoteMood(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'veryUnpleasant': 'mycket obehagligt',
        'unpleasant': 'obehagligt',
        'slightlyUnpleasant': 'lite obehagligt',
        'slightlyPleasant': 'lite behagligt',
        'pleasant': 'behagligt',
        'veryPleasant': 'mycket behagligt',
        'other': 'neutralt',
      },
    );
    return 'Humör: $_temp0';
  }

  @override
  String momentNotePlace(String places) {
    return 'Plats: $places';
  }

  @override
  String get momentNotesLabel => 'Vill du lägga till något?';

  @override
  String momentNoteSteps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString steg',
      one: '1 steg',
    );
    return '$_temp0';
  }

  @override
  String momentNoteWith(String names) {
    return 'Med: $names';
  }

  @override
  String get momentNoteWorkout => 'Träning';

  @override
  String get momentNotSaved => 'Utkastet är inte sparat.';

  @override
  String momentPhotoRemove(int number) {
    return 'Ta bort foto $number';
  }

  @override
  String get momentPick => 'Välj ett ögonblick';

  @override
  String get momentPickFailed => 'Förslagen kunde inte öppnas';

  @override
  String get momentPickHint =>
      'Från Apples dagboksförslag. Lotti ser bara det du väljer.';

  @override
  String get momentPicturesTitle => 'Foton och videor';

  @override
  String get momentPlaceOnMap => 'En plats på kartan';

  @override
  String get momentPlaceRemove => 'Ta bort platsen';

  @override
  String get momentQuestionTitle => 'En fråga till dig';

  @override
  String get momentReopen => 'Öppna igen';

  @override
  String momentSaving(int number, int total) {
    return 'Lägger till $number av $total';
  }

  @override
  String momentVideoRemove(int number) {
    return 'Ta bort video $number';
  }

  @override
  String get momentWhoIsComing => 'Vilka kommer?';

  @override
  String get multiSelectAddButton => 'Lägg till';

  @override
  String multiSelectAddButtonWithCount(int count) {
    return 'Lägg till ($count)';
  }

  @override
  String get multiSelectNoItemsFound => 'Inga föremål hittades';

  @override
  String get navSidebarCloseLabel => 'Stäng navigeringen';

  @override
  String get navSidebarManualBrowserHint => 'Öppnas i din webbläsare';

  @override
  String get navSidebarManualLabel => 'Handbok';

  @override
  String get navSidebarOpenLabel => 'Öppna navigeringen';

  @override
  String get navSidebarRecentsClear => 'Rensa';

  @override
  String get navSidebarRecentsClearSemantics => 'Rensa senaste sökningar';

  @override
  String navSidebarRecentSearchSemantics(String destination, String query) {
    return 'Sök efter $query i $destination';
  }

  @override
  String get navSidebarRecentsTitle => 'Senaste';

  @override
  String get navTabTitleCalendar => 'DailyOS';

  @override
  String get navTabTitleEvents => 'Evenemang';

  @override
  String get navTabTitleGoals => 'Mål';

  @override
  String get navTabTitleHabits => 'Vanor';

  @override
  String get navTabTitleInsights => 'Insikter';

  @override
  String get navTabTitleJournal => 'Loggbok';

  @override
  String get navTabTitlePeople => 'Personer';

  @override
  String get navTabTitleProjects => 'Projekt';

  @override
  String get navTabTitleSettings => 'Inställningar';

  @override
  String get navTabTitleTasks => 'Uppgifter';

  @override
  String get nestedAiResponsesLoadFailed =>
      'AI-resultaten för den här posten kunde inte laddas.';

  @override
  String get noDefaultLanguage => 'Inget standardspråk';

  @override
  String get noTasksFound => 'Inga uppgifter hittades';

  @override
  String get noTasksToLink => 'Inga uppgifter tillgängliga att länka';

  @override
  String get notificationBellEmptySemantics =>
      'Notiser, inga olästa aviseringar';

  @override
  String get notificationBellTooltip => 'Notiser';

  @override
  String notificationBellUnseenSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'varningar',
      one: 'varning',
    );
    return 'Notiser, $count olästa $_temp0';
  }

  @override
  String get notificationBellVoiceNotesSemantics =>
      'Aviseringar, röstanteckningar väntar';

  @override
  String get notificationChannelRemindersDescription =>
      'Påminnelser om att höra av dig, vanepåminnelser och aviseringar från Lotti.';

  @override
  String get notificationChannelRemindersName => 'Påminnelser';

  @override
  String get notificationInboxDismiss => 'Avvisa avisering';

  @override
  String get notificationInboxEmpty => 'Du är helt ikapp.';

  @override
  String get notificationInboxError => 'Kunde inte ladda notiser.';

  @override
  String get notificationInboxTitle => 'Notiser';

  @override
  String get notificationSuggestionAttentionBodyFallback =>
      'Öppna uppgiften för att granska.';

  @override
  String notificationSuggestionAttentionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count förslag behöver din uppmärksamhet',
      one: '1 förslag behöver din uppmärksamhet',
    );
    return '$_temp0';
  }

  @override
  String get nudgeBannerDismissForDay => 'Dölj resten av dagen';

  @override
  String nudgeBannerDockPageLabel(int index, int count) {
    return 'Visa banner $index av $count';
  }

  @override
  String get nudgeBannerRateLabel => 'Betygsätt';

  @override
  String get nudgeBannerRateTooltip => 'Betygsätt den här bannern';

  @override
  String get nudgeBannerRatingSkip => 'Hoppa över';

  @override
  String get nudgeBannerRatingTitle => 'Vad tyckte du om den här bannern?';

  @override
  String get nudgeBannerSnoozeEightHours => '8 timmar';

  @override
  String get nudgeBannerSnoozeLabel => 'Snooza';

  @override
  String get nudgeBannerSnoozeOneHour => '1 timme';

  @override
  String get nudgeBannerSnoozePrompt => 'När ska den visas igen?';

  @override
  String get nudgeBannerSnoozeSixHours => '6 timmar';

  @override
  String get nudgeBannerSnoozeThreeHours => '3 timmar';

  @override
  String get nudgeBannerSnoozeTitle => 'Snooza banderollen';

  @override
  String get onboardingApiKeyConnecting => 'Kopplar...';

  @override
  String get onboardingApiKeyEnterKeyHint =>
      'Ange en giltig nyckel för att fortsätta.';

  @override
  String get onboardingApiKeyError =>
      'Kunde inte få kontakt. Kolla din nyckel och försök igen.';

  @override
  String get onboardingApiKeyField => 'API-nyckel';

  @override
  String get onboardingApiKeyGetKeyAt => 'Skaffa en nyckel på';

  @override
  String get onboardingApiKeyHide => 'Göm nyckeln';

  @override
  String get onboardingApiKeyInvalid =>
      'Den nyckeln avvisades. Dubbelkolla och klistra in den igen.';

  @override
  String get onboardingApiKeyLocalNote =>
      'Körs på din enhet — ingen nyckel behövs.';

  @override
  String get onboardingApiKeyLocalTitle => 'Jag letar upp den på din enhet.';

  @override
  String get onboardingApiKeyNoKeyHelp =>
      'Ny här? Logga in, skapa en API-nyckel, klistra in den – gratis att starta.';

  @override
  String get onboardingApiKeyProviderCaption => 'Din leverantör';

  @override
  String get onboardingApiKeyReveal => 'Show-nyckel';

  @override
  String get onboardingApiKeyTitle => 'Klistra in din API-nyckel';

  @override
  String onboardingApiKeyUnreachable(String providerName) {
    return 'Kunde inte nå $providerName. Kontrollera nyckeln eller din anslutning och försök igen.';
  }

  @override
  String get onboardingApiKeyVerifiedText =>
      'Fortsätt, så ställer jag in allt åt dig.';

  @override
  String get onboardingApiKeyVerifiedTitle => 'Det fungerar';

  @override
  String get onboardingApiKeyVerifying => 'Verifierar...';

  @override
  String get onboardingCaptureThinking =>
      'Att göra dina ord till en uppgift...';

  @override
  String get onboardingCategoryAddOwn => 'Lägg till din egen';

  @override
  String get onboardingCategoryContinue => 'Fortsätt';

  @override
  String get onboardingCategoryExplanation =>
      'Varje område i ditt liv får sitt eget utrymme.';

  @override
  String get onboardingCategoryFamily => 'Familj';

  @override
  String get onboardingCategoryFitness => 'Kondition';

  @override
  String get onboardingCategoryFriends => 'Vänner';

  @override
  String get onboardingCategoryPickOne =>
      'Välj minst ett område för att fortsätta.';

  @override
  String get onboardingCategoryResolution => 'Ge ett löfte till dig själv';

  @override
  String get onboardingCategoryTitle => 'Var ska din AI arbeta?';

  @override
  String get onboardingCategoryWhy => 'Varför områden?';

  @override
  String onboardingCategoryWhyDetail(String provider) {
    return 'Varje område kan använda sin egen AI. $provider kommer att driva de områden du väljer här — senare kan du ge olika områden olika AI:er.';
  }

  @override
  String get onboardingCategoryWork => 'Verk';

  @override
  String get onboardingCompanionGreeting => 'Hej, jag är Lotti.';

  @override
  String get onboardingCompanionOneKey =>
      'Berätta vad du har i tankarna så gör jag en plan av det. Jag behöver bara en nyckel.';

  @override
  String onboardingConnectContinueWith(String provider) {
    return 'Fortsätt med $provider';
  }

  @override
  String get onboardingConnectGeminiName => 'Gemini';

  @override
  String get onboardingConnectGeminiTagline => 'USA';

  @override
  String get onboardingConnectGuide =>
      'Jag skulle välja Mistral: med den enda nyckeln kan jag tänka, skriva ner det du säger och läsa högt för dig.';

  @override
  String get onboardingConnectHideOtherProviders => 'Dölj andra leverantörer';

  @override
  String get onboardingConnectKeyNote =>
      'En nyckel är ett slags lösenord till en AI-tjänst.';

  @override
  String get onboardingConnectMistralName => 'Mistral';

  @override
  String get onboardingConnectMistralPitch =>
      'En nyckel för tänkande, transkribering och röst · hostad i EU';

  @override
  String get onboardingConnectMistralTagline => 'Europeiska unionen';

  @override
  String get onboardingConnectNotSure =>
      'Mistral är den rekommenderade standarden.';

  @override
  String get onboardingConnectOllamaName => 'Ollama';

  @override
  String get onboardingConnectOneKeyTitle => 'En nyckel räcker';

  @override
  String get onboardingConnectOpenAiName => 'OpenAI';

  @override
  String get onboardingConnectOtherProviders => 'Andra leverantörer';

  @override
  String get onboardingConnectQwenName => 'Qwen';

  @override
  String get onboardingConnectQwenTagline => 'Kina';

  @override
  String get onboardingConnectRecommended => 'Rekommenderas';

  @override
  String get onboardingConnectTinyAsrTagline =>
      'På den här enheten · tal till text';

  @override
  String get onboardingFirstTaskCreatedTitle => 'Din första uppgift är klar';

  @override
  String get onboardingFirstTaskTitle => 'Skapa din första uppgift';

  @override
  String get onboardingFirstWordsQuiet =>
      'Vi är anslutna, och jag kan hjälpa dig.';

  @override
  String get onboardingFirstWordsVoiced => 'Så, nu kan du höra mig också!';

  @override
  String get onboardingMetricsActiveDays => 'Aktiva dagar';

  @override
  String get onboardingMetricsActiveDaysInFirstSeven =>
      'Aktiva dagar i de första 7';

  @override
  String get onboardingMetricsBaselineCohort => 'Baslinjekohort (före FTUE)';

  @override
  String get onboardingMetricsInstallFirstSeenUtc =>
      'Installation först sedd (UTC)';

  @override
  String get onboardingMetricsNo => 'Nej';

  @override
  String get onboardingMetricsReachedRealAha => 'Nådde riktigt aha';

  @override
  String get onboardingMetricsYes => 'ja';

  @override
  String get onboardingSpeechModelLanguage => 'Språket du talar';

  @override
  String get onboardingSpeechModelText =>
      'Med TinyASR skriver jag ner det du säger, på den här enheten och på ett språk. För allt annat jag gör med AI kan du lägga till en annan leverantör senare i Inställningar.';

  @override
  String get onboardingSpeechModelTitle =>
      'Ingen nyckel behövs, bara en nedladdning.';

  @override
  String onboardingStageProgress(int current, int total) {
    return 'Steg $current av $total';
  }

  @override
  String get onboardingTaskGuideCreatedText =>
      'Så fungerar varje uppgift. Du kan redigera allt i den.';

  @override
  String get onboardingTaskGuideDismiss => 'Uppfattat';

  @override
  String get onboardingTaskGuideInviteText =>
      'Tryck på mikrofonen nedan och säg vad som behöver göras. Jag gör dina ord till en titel och steg.';

  @override
  String get onboardingTaskGuideInviteTitle =>
      'Nu skapar vi din första uppgift';

  @override
  String get onboardingTaskGuideListeningText =>
      'Säg vad som behöver göras och stoppa sedan inspelningen.';

  @override
  String get onboardingTaskGuideListeningTitle => 'Jag lyssnar';

  @override
  String get onboardingTaskGuideThinkingText =>
      'Titeln och mina förslag dyker upp här om en stund. Du kan också skriva en titel själv.';

  @override
  String get onboardingWelcomeConnectButton => 'Välj din AI-hjärna';

  @override
  String get onboardingWelcomeMessage =>
      'Koppla in din AI-hjärna, säg sedan en tanke och se hur den blir en strukturerad uppgift.';

  @override
  String get onboardingWelcomeOneKeyButton => 'Kom igång med en nyckel';

  @override
  String get onboardingWelcomeSettingsNote =>
      'Du kan ändra allt detta senare i Inställningar.';

  @override
  String get onboardingWelcomeSkipButton => 'Titta runt först';

  @override
  String get onboardingWelcomeStepAreas => 'Välj dina områden';

  @override
  String get onboardingWelcomeStepAreasDetail =>
      'Varje del av ditt liv får sitt eget utrymme';

  @override
  String get onboardingWelcomeStepKey => 'Anslut en nyckel';

  @override
  String get onboardingWelcomeStepKeyDetail =>
      'Så att jag kan tänka, lyssna och läsa högt';

  @override
  String get onboardingWelcomeStepsCaption => 'Tre saker, sedan är du igång';

  @override
  String get onboardingWelcomeStepTaskDetail =>
      'Säg en sak och se den bli en uppgift';

  @override
  String get onboardingWelcomeTitle => 'Prata. Lotti gör det till en plan.';

  @override
  String get optionalCategoryLabel => 'Kategori (valfritt)';

  @override
  String get outboxActionRemove => 'Ta bort';

  @override
  String get outboxActionRetry => 'Omprövning';

  @override
  String get outboxFailedReassurance =>
      'Den sparas fortfarande på denna enhet – den synkar när problemet är över.';

  @override
  String get outboxFilterFailed => 'Misslyckades';

  @override
  String get outboxFilterWaiting => 'Väntar';

  @override
  String get outboxMonitorAttachmentLabel => 'Bilaga';

  @override
  String get outboxMonitorDelete => 'Ta bort';

  @override
  String get outboxMonitorDeleteConfirmLabel => 'Radera';

  @override
  String get outboxMonitorDeleteConfirmMessage =>
      'Är du säker på att du vill ta bort detta synkpunkt? Denna åtgärd kan inte göras ogjort.';

  @override
  String get outboxMonitorDeleteFailed =>
      'Borttagningen misslyckades. Försök igen, tack.';

  @override
  String get outboxMonitorDeleteSuccess => 'Föremål borttaget';

  @override
  String get outboxMonitorEmptyDescription =>
      'Det finns inga synkobjekt i denna vy.';

  @override
  String get outboxMonitorEmptyTitle => 'Utkorgen är klar';

  @override
  String get outboxMonitorFetchFailed =>
      'Kunde inte ladda utkorgen. Dra för att uppdatera och försök igen.';

  @override
  String get outboxMonitorLabelError => 'Fel';

  @override
  String get outboxMonitorLabelPending => 'Väntar';

  @override
  String get outboxMonitorLabelSent => 'Skickat';

  @override
  String get outboxMonitorLabelSuccess => 'Framgång';

  @override
  String get outboxMonitorNoAttachment => 'Ingen anknytning';

  @override
  String get outboxMonitorPayloadSizeLabel => 'Storlek';

  @override
  String get outboxMonitorRetries => 'Omprövningar';

  @override
  String get outboxMonitorRetriesLabel => 'Försök';

  @override
  String get outboxMonitorRetry => 'Omprövning';

  @override
  String get outboxMonitorRetryConfirmLabel => 'Försök igen nu';

  @override
  String get outboxMonitorRetryConfirmMessage =>
      'Försök igen med detta synkroniseringsobjekt nu?';

  @override
  String get outboxMonitorRetryFailed =>
      'Omförsök misslyckades. Försök igen, tack.';

  @override
  String get outboxMonitorRetryQueued => 'Omprövning inbokad';

  @override
  String get outboxMonitorSubjectLabel => 'Ämne';

  @override
  String get outboxMonitorVolumeChartTitle => 'Daglig synkroniseringsvolym';

  @override
  String get outboxRemoveConfirmMessage =>
      'Den här förändringen har inte synkats än. Att ta bort den här betyder att den inte når dina andra enheter. Den stannar kvar på den här enheten.';

  @override
  String get outboxRemoveConfirmTitle => 'Ta bort från kön?';

  @override
  String get outboxRetryAll => 'Försök om alla';

  @override
  String get outboxShowDetails => 'Visa tekniska detaljer';

  @override
  String get outboxStatusFailed => 'Kunde inte skicka';

  @override
  String get outboxStatusSending => 'Sändning';

  @override
  String get outboxStatusSent => 'Skickat';

  @override
  String get outboxStatusWaiting => 'Väntar på att skicka';

  @override
  String outboxSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count föremål kunde inte skickas',
      one: '1 föremål kunde inte skickas',
    );
    return '$_temp0';
  }

  @override
  String outboxSummaryOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count föremål skickas när du återansluter',
      one: '1 föremål skickas när du återansluter',
    );
    return '$_temp0';
  }

  @override
  String outboxSummarySending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skickar $count-föremål... ',
      one: 'Skickar 1 föremål... ',
    );
    return '$_temp0';
  }

  @override
  String get outboxSummarySynced => 'Allt är synkat';

  @override
  String outboxSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count föremål som väntar på att skickas',
      one: '1 föremål som väntar på att skickas',
    );
    return '$_temp0';
  }

  @override
  String outboxTriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Försökte $count gånger',
      one: 'Försökte en gång',
    );
    return '$_temp0';
  }

  @override
  String get panasCompletionText => 'Tack för att du fyllde i PANAS!';

  @override
  String get panasCompletionTitle => 'Färdigt';

  @override
  String get panasEmotionActive => 'Aktiv';

  @override
  String get panasEmotionAfraid => 'Rädd';

  @override
  String get panasEmotionAlert => 'Varning';

  @override
  String get panasEmotionAshamed => 'Skäms';

  @override
  String get panasEmotionAttentive => 'Uppmärksam';

  @override
  String get panasEmotionDetermined => 'Bestämd';

  @override
  String get panasEmotionDistressed => 'Upprörd';

  @override
  String get panasEmotionEnthusiastic => 'Entusiastisk';

  @override
  String get panasEmotionExcited => 'Uppspelt';

  @override
  String get panasEmotionGuilty => 'Skyldig';

  @override
  String get panasEmotionHostile => 'Fientlig';

  @override
  String get panasEmotionInspired => 'Inspirerad';

  @override
  String get panasEmotionInterested => 'Intresserad';

  @override
  String get panasEmotionIrritable => 'Irriterad';

  @override
  String get panasEmotionJittery => 'Nervös';

  @override
  String get panasEmotionNervous => 'Nervös';

  @override
  String get panasEmotionProud => 'Stolt';

  @override
  String get panasEmotionScared => 'Rädd';

  @override
  String get panasEmotionStrong => 'Stark';

  @override
  String get panasEmotionUpset => 'Upprörd';

  @override
  String get panasInstructionFootnote =>
      'Watson, D., Clark, L. A., & Tellegen, A. (1988). Utveckling och validering av korta mått på positiv och negativ effekt: PANAS-skalorna. Journal of Personality and Social Psychology, 54(6), 1063–1070.';

  @override
  String get panasInstructionText =>
      'Ange i vilken utsträckning du känner så just nu, alltså just nu.\n\n1—Mycket lite eller inte alls,\n2—Lite,\n3—Måttligt,\n4—Ganska mycket,\n5—Extremt';

  @override
  String get panasInstructionTitle =>
      'Schemat för positiv och negativ affekt (PANAS; Watson et al., 1988)';

  @override
  String get panasScaleALittle => 'Lite';

  @override
  String get panasScaleExtremely => 'Extremt';

  @override
  String get panasScaleModerately => 'Måttligt';

  @override
  String get panasScaleQuiteABit => 'Ganska mycket';

  @override
  String get panasScaleVerySlightlyOrNotAtAll =>
      'Mycket lite grann eller inte alls';

  @override
  String get privateLabel => 'Privat';

  @override
  String get privateSwitchDescription =>
      'Endast synligt när privata bidrag visas';

  @override
  String get projectActionAddTask => 'Lägg till uppgift';

  @override
  String get projectActionArchive => 'Arkivera';

  @override
  String get projectActionDelete => 'Ta bort';

  @override
  String get projectActionEdit => 'Redigera projekt';

  @override
  String get projectAgentNotProvisioned =>
      'Ingen projektagent har ännu tilldelats detta projekt.';

  @override
  String get projectAgentSectionTitle => 'Agent';

  @override
  String get projectArchiveSuccess => 'Projekt arkiverat';

  @override
  String get projectBriefBlockedLabel => 'Blockerad:';

  @override
  String projectBriefBlockedMore(int count) {
    return '+$count till';
  }

  @override
  String projectCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projekt',
      one: '$count projekt',
    );
    return '$_temp0';
  }

  @override
  String get projectCreateButton => 'Nytt projekt';

  @override
  String get projectCreateTitle => 'Skapa projekt';

  @override
  String get projectDeleteConfirmBody =>
      'Projektet tas bort. Uppgifterna finns kvar i din journal.';

  @override
  String get projectDeleteConfirmTitle => 'Ta bort det här projektet?';

  @override
  String get projectDeleteFailed =>
      'Det gick inte att ta bort projektet. Försök igen.';

  @override
  String get projectDeleteSuccess => 'Projekt borttaget';

  @override
  String get projectDetailTitle => 'Projektdetaljer';

  @override
  String get projectErrorCreateFailed => 'Felskapande projekt.';

  @override
  String get projectErrorLoadFailed =>
      'Misslyckades med att ladda projektdata.';

  @override
  String get projectErrorLoadProjects => 'Felladdningsprojekt';

  @override
  String get projectErrorUpdateFailed =>
      'Misslyckades med att uppdatera projektet. Försök igen, tack.';

  @override
  String get projectFilterLabel => 'Projekt';

  @override
  String get projectHealthBandAtRisk => 'I riskzonen';

  @override
  String get projectHealthBandBlocked => 'Blockerad';

  @override
  String get projectHealthBandOnTrack => 'På banan';

  @override
  String get projectHealthBandSurviving => 'Bevarade';

  @override
  String get projectHealthBandWatch => 'Titta';

  @override
  String projectHealthConfidence(int confidence) {
    return '$confidence% tillförlitlighet';
  }

  @override
  String get projectHealthEmptyBody =>
      'Kör projektagenten för att skapa en bedömning från den senaste projekt- och uppgiftsaktiviteten.';

  @override
  String get projectHealthEmptyTitle => 'Ingen hälsobedömning ännu';

  @override
  String get projectHealthRunNow => 'Kör rapport';

  @override
  String get projectHealthSectionTitle => 'Projekthälsa';

  @override
  String projectHealthSummary(int projectCount, int taskCount) {
    String _temp0 = intl.Intl.pluralLogic(
      projectCount,
      locale: localeName,
      other: '$projectCount projekt',
      one: '$projectCount projekt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      taskCount,
      locale: localeName,
      other: '$taskCount uppgifter',
      one: '$taskCount uppgift',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get projectHealthTitle => 'Projekt';

  @override
  String projectLinkedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count länkade uppgifter',
      one: '$count länkad uppgift',
    );
    return '$_temp0';
  }

  @override
  String get projectManageTooltip => 'Hantera projekt';

  @override
  String get projectNeedsYourOkTitle => 'Behöver ditt OK';

  @override
  String get projectNextStepAdded => 'Tillagt';

  @override
  String get projectNextStepCreateFailed =>
      'Uppgiften kunde inte skapas. Uppdatera nu för att läsa in den aktuella listan, eller försök igen.';

  @override
  String get projectNextStepCreating => 'Skapar uppgift…';

  @override
  String get projectNextStepDismiss => 'Avfärda';

  @override
  String get projectNextStepDismissed => 'Avfärdat';

  @override
  String get projectNextStepDone => 'Klart';

  @override
  String get projectNextStepOpenTask => 'Öppna uppgift';

  @override
  String get projectNextStepRetry => 'Försök igen';

  @override
  String get projectNextStepsAddAll => 'Lägg till alla som uppgifter';

  @override
  String projectNextStepsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar sedan',
      one: '1 dag sedan',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h sedan',
      one: '1 h sedan',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsAgoJustNow => 'nyss';

  @override
  String projectNextStepsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min sedan',
      one: '1 min sedan',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tillagda',
      one: '1 tillagt',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDismissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avfärdade',
      one: '1 avfärdat',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klara',
      one: '1 klart',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsDismissAll => 'Avfärda alla';

  @override
  String get projectNextStepsEmpty => 'Inga öppna förslag.';

  @override
  String get projectNextStepsHideHistory => 'Dölj historik';

  @override
  String projectNextStepsLastLooked(String ago) {
    return 'Senast kontrollerat $ago.';
  }

  @override
  String projectNextStepsLastRun(String summary, String ago) {
    return 'Senaste körning: $summary · $ago';
  }

  @override
  String get projectNextStepsShowHistory => 'Visa historik';

  @override
  String projectNextStepsShowMore(int count) {
    return 'Visa $count till';
  }

  @override
  String get projectNextStepsSwipeHint =>
      'Svep ett steg åt höger för att lägga till det, åt vänster för att avfärda det.';

  @override
  String get projectNoProjects => 'Inga projekt än';

  @override
  String get projectNotFound => 'Projekt ej hittat';

  @override
  String projectPickerCreateLabel(String title) {
    return 'Skapa projekt ”$title”';
  }

  @override
  String get projectPickerLabel => 'Projekt';

  @override
  String projectPickerOpenProject(String project) {
    return 'Öppna $project';
  }

  @override
  String get projectPickerUnassigned => 'Inget projekt';

  @override
  String get projectPickerUpdateFailed =>
      'Det gick inte att ändra uppgiftens projekt. Kontrollera kategori och sekretess och försök igen.';

  @override
  String get projectProposalApply => 'Tillämpa';

  @override
  String get projectProposalKeep => 'Behåll som det är';

  @override
  String get projectProposedTaskSubtitle => 'Uppgift som agenten vill skapa';

  @override
  String get projectProposedTaskTag => 'Föreslagen';

  @override
  String get projectRecommendationsTitle => 'Härnäst';

  @override
  String get projectRecommendationUpdateError =>
      'Kunde inte uppdatera rekommendationen. Försök igen, tack.';

  @override
  String get projectsClearFilters => 'Rensa filter';

  @override
  String get projectsEmptyBody =>
      'Skapa ett projekt för att samla relaterade uppgifter, framsteg och agentinsikter.';

  @override
  String get projectsEmptyCurrentBody =>
      'Slutförda och arkiverade projekt är undanstoppade. Byt till Alla för att se dem igen.';

  @override
  String get projectsEmptyCurrentTitle => 'Inga aktuella projekt';

  @override
  String get projectsEmptyFilteredBody =>
      'Justera sökningen eller filtren för att visa matchande projekt igen.';

  @override
  String get projectsEmptyFilteredTitle => 'Inga projekt matchar den här vyn';

  @override
  String get projectsEmptyTitle => 'Starta ditt första projekt';

  @override
  String get projectsFilterOnlyOutOfDate =>
      'Endast inaktuella sammanfattningar';

  @override
  String get projectsFilterStatusLabel => 'Status:';

  @override
  String get projectsFilterTooltip => 'Filtrera projekt';

  @override
  String get projectShowcaseAiReportTitle => 'AI-rapport';

  @override
  String projectShowcaseBlockedLegend(int count) {
    return '$count Blockerad';
  }

  @override
  String projectShowcaseBlockedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppgifter blockerade',
      one: '$count uppgift blockerad',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseCompletedLegend(int count) {
    return '$count Färdigställd';
  }

  @override
  String get projectShowcaseDescriptionTitle => 'Beskrivning';

  @override
  String projectShowcaseDueDate(String date) {
    return 'Förfaller: $date';
  }

  @override
  String get projectShowcaseHealthScoreDescription =>
      'Detta poäng baseras på uppgiftens hastighet, blockerare och tid kvar till deadline.';

  @override
  String get projectShowcaseHealthScoreTitle => 'Hälsopoäng';

  @override
  String get projectShowcaseNoResults => 'Inga projekt matchar din sökning.';

  @override
  String get projectShowcaseOneOnOneReviewsTab => 'Enskilda recensioner';

  @override
  String get projectShowcaseOngoing => 'Pågående';

  @override
  String get projectShowcaseProjectTasksTab => 'Projektuppgifter';

  @override
  String get projectShowcaseSearchHint => 'Sökprojekt';

  @override
  String projectShowcaseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessioner',
      one: '$count session',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseTasksCompleted(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total uppgifter slutförda',
      one: '$completed/$total uppgift slutförd',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseUpdatedHoursAgo(int hours) {
    return 'Uppdaterad $hours för länge sedan ↻';
  }

  @override
  String projectShowcaseUpdatedMinutesAgo(int minutes) {
    return 'Uppdaterad $minutes för länge sedan ↻';
  }

  @override
  String get projectShowcaseUsefulness => 'Användbarhet';

  @override
  String get projectShowcaseViewBlocker => 'Visningsblockerare';

  @override
  String get projectsInferenceProfileMissing => 'Inferensprofil saknas';

  @override
  String get projectsInferenceProfileNone => 'Ingen inferensprofil';

  @override
  String get projectsScopeAll => 'Alla';

  @override
  String get projectsScopeCurrent => 'Aktuella';

  @override
  String get projectsShowInferenceProfile => 'Visa inferensprofil';

  @override
  String get projectsSortActionable => 'Behöver uppmärksamhet';

  @override
  String get projectsSortName => 'Namn';

  @override
  String get projectsSortRecent => 'Nyligen uppdaterade';

  @override
  String get projectsSortTargetDate => 'Måldatum';

  @override
  String get projectsSortTooltip => 'Sortera projekt';

  @override
  String get projectStatusActive => 'Aktiv';

  @override
  String get projectStatusArchived => 'Arkiverad';

  @override
  String get projectStatusChangeTitle => 'Ändra status';

  @override
  String get projectStatusCompleted => 'Slutförd';

  @override
  String get projectStatusMonitoring => 'Övervakning';

  @override
  String get projectStatusOnHold => 'På vänt';

  @override
  String get projectStatusOpen => 'Öppet';

  @override
  String get projectSummaryOutdated => 'Sammanfattning är föråldrad.';

  @override
  String projectSummaryOutdatedScheduled(String date, String time) {
    return 'Sammanfattning är föråldrad. Nästa uppdatering $date på $time.';
  }

  @override
  String get projectsUnavailableCategory => 'Otillgänglig kategori';

  @override
  String get projectTargetDateLabel => 'Måldatum';

  @override
  String get projectTaskProgressNone => 'Inga uppgifter';

  @override
  String get projectTasksDoneInGroups =>
      'Behåll klara uppgifter i sina grupper';

  @override
  String get projectTasksDueLater => 'Senare';

  @override
  String get projectTasksDueNone => 'Utan förfallodatum';

  @override
  String get projectTasksDueOverdue => 'Försenade';

  @override
  String get projectTasksDueThisWeek => 'Denna vecka';

  @override
  String get projectTasksGroupBy => 'Gruppera efter';

  @override
  String get projectTasksGroupByCreationMonth => 'Skapandemånad';

  @override
  String get projectTasksGroupByDueWindow => 'Förfalloperiod';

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
      other: '$count uppgifter',
      one: '1 uppgift',
    );
    return '$_temp0';
  }

  @override
  String get projectTasksGroupDone => 'Klar';

  @override
  String get projectTasksSortActionability => 'Behöver uppmärksamhet';

  @override
  String get projectTasksSortAndGroup => 'Sortera och gruppera';

  @override
  String get projectTasksSortBy => 'Sortera efter';

  @override
  String get projectTasksSortCreated => 'Skapad';

  @override
  String get projectTasksSortDueDate => 'Förfallodatum';

  @override
  String get projectTasksSortEstimate => 'Uppskattning';

  @override
  String get projectTasksSortPriority => 'Prioritet';

  @override
  String get projectTasksSortRecentlyUpdated => 'Senast uppdaterad';

  @override
  String get projectTasksSortTitle => 'Titel';

  @override
  String get projectTimelineTitle => 'Tidslinje';

  @override
  String projectTimeTracked(String duration) {
    return '$duration registrerat';
  }

  @override
  String get projectTitleLabel => 'Projekttitel';

  @override
  String get projectTitleRequired => 'Projekttiteln kan inte vara tom';

  @override
  String get promptDefaultModelBadge => 'Standard';

  @override
  String get promptGenerationCardTitle => 'AI-kodningsprompt';

  @override
  String get promptGenerationCopiedSnackbar =>
      'Prompt kopierad till skrivplatta';

  @override
  String get promptGenerationCopyButton => 'Kopiera prompt';

  @override
  String get promptGenerationCopyTooltip =>
      'Kopiera prompten till urklippstavlan';

  @override
  String get promptGenerationExpandTooltip => 'Visa fullständig prompt';

  @override
  String get promptGenerationFullPromptLabel => 'Fullständig prompt:';

  @override
  String get promptGenerationPlayTooltip => 'Läs upp prompten';

  @override
  String get promptSelectionModalTitle => 'Välj förkonfigurerad prompt';

  @override
  String get provisionedSyncCopiedToClipboard => 'Kopierat till skrivplatta';

  @override
  String get provisionedSyncDisconnect => 'Sluta synka den här enheten';

  @override
  String get provisionedSyncDone => 'Ansluten';

  @override
  String get provisionedSyncError => 'Den koden fungerade inte';

  @override
  String get provisionedSyncErrorConfigurationFailed =>
      'Något gick fel vid anslutningen. Försök igen; om det fortsätter misslyckas, kontrollera att den andra enheten fortfarande synkar.';

  @override
  String get provisionedSyncErrorLoginFailed =>
      'Servern godtog inte kodens inloggningsuppgifter. En kod slutar fungera när kontots lösenord ändras — hämta en färsk kod på din andra enhet, eller försök bara igen om det bara var anslutningen.';

  @override
  String get provisionedSyncErrorUntrusted =>
      'Den här koden är inte signerad av Lotti Sync, så den användes inte och inget har ändrats på den här enheten. Hämta en ny kod från din prenumeration eller från en av dina egna enheter.';

  @override
  String get provisionedSyncImportButton => 'Fortsätt';

  @override
  String get provisionedSyncImportHint => 'Klistra in parkopplingskoden här';

  @override
  String get provisionedSyncImportTitle => 'Ställ in synkronisering';

  @override
  String get provisionedSyncJoiningRoom => 'Ställer in delat lagringsutrymme…';

  @override
  String get provisionedSyncLoggingIn => 'Ansluter till ditt synkkonto…';

  @override
  String get provisionedSyncPasteClipboard => 'Klistra in från skrivplatta';

  @override
  String get provisionedSyncRetry => 'Omprövning';

  @override
  String get provisionedSyncRotatingPassword => 'Säkrar den här enheten…';

  @override
  String get provisionedSyncSubtitle => 'Parkoppla och hantera dina enheter';

  @override
  String get provisionedSyncSummaryHomeserver => 'Synkroniseringsserver';

  @override
  String get provisionedSyncSummaryUser => 'Synkkonto';

  @override
  String get provisionedSyncTitle => 'Enheter';

  @override
  String get queryActionsAccept => 'Godkänn';

  @override
  String get queryActionsAcceptAll => 'Godkänn alla';

  @override
  String get queryActionsDismiss => 'Avfärda';

  @override
  String get queryActionsDismissAll => 'Avfärda alla';

  @override
  String get queryActionsIncomplete =>
      'Vissa ändringar kunde inte tillämpas. Redan tillämpade ändringar upprepas inte när du försöker igen.';

  @override
  String get queryActionsReview => 'Föreslagna ändringar';

  @override
  String queryActionsTarget(String target) {
    return 'För: $target';
  }

  @override
  String get queryAllSources => 'Alla';

  @override
  String get queryArchiveChat => 'Arkivera chatt';

  @override
  String get queryArchiveConfirmation =>
      'Chatten har arkiverats. Slutsatserna är fortfarande tillgängliga.';

  @override
  String get queryArchivedChats => 'Arkiverade chattar';

  @override
  String get queryArchivedReadOnly =>
      'Den här chatten är arkiverad. Återställ den för att fortsätta samtalet.';

  @override
  String get queryAsk => 'Fråga';

  @override
  String get queryAskCategory => 'Fråga om den här kategorin';

  @override
  String get queryAskProject => 'Fråga om det här projektet';

  @override
  String get queryAskTask => 'Fråga om den här uppgiften';

  @override
  String get queryAudioFailed =>
      'Ljudet kunde inte förberedas eller spelas upp. Försök igen.';

  @override
  String queryAudioListen(String start, String end) {
    return 'Lyssna · $start–$end';
  }

  @override
  String get queryAudioMissingFile =>
      'Inspelningen är ännu inte tillgänglig på den här enheten.';

  @override
  String get queryAudioNoMatch =>
      'Citatet kunde inte entydigt kopplas till inspelningen. Du kan fortfarande öppna hela posten.';

  @override
  String get queryAudioOpenRecording => 'Öppna inspelning';

  @override
  String queryAudioPlaying(String start, String end) {
    return 'Spelar $start–$end';
  }

  @override
  String get queryAudioPrepare => 'Förbered ljudutdrag';

  @override
  String get queryAudioPreparing => 'Förbereder ljud…';

  @override
  String get queryAudioReadAloud => 'Läs upp svaret';

  @override
  String get queryAudioReading => 'Läser upp svaret';

  @override
  String get queryAudioRetry => 'Försök med ljud igen';

  @override
  String get queryAudioSetupDetails => 'Inställningsdetaljer';

  @override
  String get queryAudioSetupRequired =>
      'Ljudutdrag kräver en kompatibel transkriptionsmodell.';

  @override
  String get queryAudioStale =>
      'Inspelningen har ändrats. Förbered tidsstämplarna igen.';

  @override
  String get queryAudioStop => 'Stoppa ljudet';

  @override
  String get queryAudioTimingUnavailable =>
      'Välj Melious Whisper eller en Mistral Voxtral-transkriptionsmodell som stöds i agentens inferensprofil för att förbereda ljudklipp. Leverantörens URL måste använda HTTPS.';

  @override
  String get queryAudioTooLarge =>
      'Du kan förbereda tidsstämplar för inspelningar på upp till 25 MB. Välj en mindre inspelning.';

  @override
  String get queryAudioUploadNotice =>
      'När tidsstämplar förbereds skickas inspelningen till transkriberingsleverantören som är inställd för den här agenten.';

  @override
  String get queryCategoryAgent => 'Kategoriagent';

  @override
  String get queryChats => 'Chattar';

  @override
  String queryChecked(int count) {
    return 'Kontrollerade källor: $count';
  }

  @override
  String get queryCloseChat => 'Stäng chatt';

  @override
  String get queryCopied => 'Kopierat';

  @override
  String get queryCopyQuote => 'Kopiera citat';

  @override
  String get queryCoverage => 'Vad genomsöktes?';

  @override
  String get queryCoverageCategory => 'Den här kategorin';

  @override
  String get queryCoverageExcluded => 'Andra kategorier genomsöktes inte.';

  @override
  String get queryCoverageUnreadable =>
      'Ingen sökbar text när detta svar skrevs. Öppna inspelningen för att granska den.';

  @override
  String get queryCoverageWider => 'Andra poster i den här kategorin';

  @override
  String get queryDeleteChat => 'Ta bort chatt';

  @override
  String get queryDeleteExplanation =>
      'Ta bort den här konversationen? Välj vad som händer med dess delade slutsatser. Källinläggen påverkas inte.';

  @override
  String get queryDeleteForget => 'Radera och glöm slutsatser';

  @override
  String get queryDeleteKeep => 'Radera och behåll slutsatser';

  @override
  String get queryDictated =>
      'Du kan redigera transkriptionen innan du skickar din fråga. Ljudet kan redan ha skickats till din transkriberingsleverantör.';

  @override
  String get queryDraftProvisional => 'Utkast · ännu inte verifierat';

  @override
  String get queryDraftRetracted =>
      'Svarsutkastet kunde inte verifieras. Försök igen.';

  @override
  String get queryEarlierTextOmitted => '[Tidigare text visas inte]';

  @override
  String get queryEmptyBody =>
      'Fråga om beslut och tidigare arbete. Svaren skiljer sammanfattningar från exakta textavsnitt.';

  @override
  String get queryEmptyBodyTask =>
      'Fråga om den här uppgiften, eller få något ändrat eller skrivet. Det du säger här hör till uppgiften, som en anteckning.';

  @override
  String get queryExactStoredText => 'Exakt sparad text';

  @override
  String get queryExactText => 'Visa exakt text';

  @override
  String get queryExampleDecision => 'Vad kom vi överens om?';

  @override
  String get queryExampleMeeting => 'På vilket möte diskuterade vi det här?';

  @override
  String get queryExampleSuggestion => 'Var det ett beslut eller ett förslag?';

  @override
  String get queryExpanding => 'Kontrollerar andra poster i den här kategorin…';

  @override
  String get queryFailed => 'Sökningen kunde inte slutföras. Försök igen.';

  @override
  String get queryForgetConclusions => 'Glöm slutsatser';

  @override
  String get queryHideExactText => 'Dölj exakt text';

  @override
  String get queryHideSurrounding => 'Dölj omgivande text';

  @override
  String get queryHomeOnly => 'Endast ursprungsområdet';

  @override
  String get queryHomeScope => 'Ursprungsområde';

  @override
  String get queryIncomplete =>
      'Sökningen är ofullständig. Avsaknad av belägg betyder inte att diskussionen aldrig ägde rum.';

  @override
  String get queryIncompleteShort => 'Vissa källor kunde inte kontrolleras.';

  @override
  String get queryInferenceUnavailable =>
      'Ingen användbar AI-konfiguration. Konfigurera agentens modell eller kategorins standardprofil och försök igen.';

  @override
  String get queryKeepConclusions => 'Behåll slutsatser';

  @override
  String get queryLaterTextOmitted => '[Senare text visas inte]';

  @override
  String get queryMachineTranscript =>
      'Maskintranskription: exakt sparad ordalydelse, inte kontrollerad mot ljudet.';

  @override
  String queryMemoryCount(int count) {
    return 'Tillgängliga slutsatser från tidigare chattar: $count';
  }

  @override
  String queryMissingTranscripts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inspelningar saknade sökbar text när detta svar skrevs.',
      one: '1 inspelning saknade sökbar text när detta svar skrevs.',
    );
    return '$_temp0';
  }

  @override
  String get queryNewChat => 'Ny chatt';

  @override
  String get queryNoAgent =>
      'Det här området behöver sin vanliga agent. Gå tillbaka till detaljerna för att tilldela den.';

  @override
  String get queryNotes => 'Anteckningar';

  @override
  String get queryOpenCurrentEntry => 'Öppna aktuell post';

  @override
  String get queryOpenEntry => 'Öppna inlägg';

  @override
  String get queryOriginalsHome =>
      'Granskar bara den här uppgiften och dess direkt länkade poster.';

  @override
  String get queryOtherProject => 'Utanför ursprungsområdet';

  @override
  String get queryPreparingAnswer => 'Förbereder ett svar…';

  @override
  String queryReachCategory(String category) {
    return 'Söker i detta område och i $category.';
  }

  @override
  String queryReachCategoryOnly(String category) {
    return 'Söker inom $category.';
  }

  @override
  String get queryReachHome =>
      'Söker bara i detta område och dess länkade poster.';

  @override
  String get queryReachUncategorized =>
      'Söker endast i den här uppgiften och dess direkt länkade inlägg utan kategori.';

  @override
  String get queryRecall => 'Det här svaret använde sparade slutsatser.';

  @override
  String get queryRecordings => 'Inspelningar';

  @override
  String get queryRecordingTranscript => 'Inspelningens transkription';

  @override
  String get queryRenameChat => 'Byt namn på chatten';

  @override
  String get queryRestoreChat => 'Återställ chatt';

  @override
  String querySavedConclusion(String date) {
    return 'Slutsats sparad $date';
  }

  @override
  String get querySavedQuote =>
      'Det här sparade citatet återger källan när svaret skrevs.';

  @override
  String querySavedVersion(String version) {
    return 'Sparad version: $version';
  }

  @override
  String get querySavedVersionUnavailable => 'Versionsdatum saknas';

  @override
  String get querySearching => 'Granskar tillgänglig information…';

  @override
  String get querySearchScope => 'Sökområde och filter';

  @override
  String querySourceAction(String action, String source) {
    return '$action: $source';
  }

  @override
  String get querySourceChanged => 'Källan har ändrats';

  @override
  String get querySourceDeleted => 'Källan borttagen';

  @override
  String get querySourceMoved => 'Källan flyttad till en annan kategori';

  @override
  String get querySummaryBased => 'Baserat på sammanfattningar';

  @override
  String get querySummaryCoverage =>
      'Det här svaret använder sammanfattningar av uppgifter eller projekt. De ursprungliga posterna granskades inte.';

  @override
  String get querySummaryCurrent =>
      'Öppna en uppgift eller ett projekt för att läsa den aktuella sammanfattningen. Den kan ha ändrats sedan det här svaret.';

  @override
  String get querySummaryIncomplete =>
      'Viss information saknas i de tillgängliga sammanfattningarna.';

  @override
  String get querySummaryOwners => 'Om det här svaret';

  @override
  String get querySurroundingLimit =>
      'Det här är det sparade utdraget, som kanske inte innehåller hela diskussionen.';

  @override
  String get querySurroundingText => 'Visa omgivande text';

  @override
  String get queryTranscribing =>
      'Transkriberar din inspelning. Ljudet kan redan finnas hos din leverantör.';

  @override
  String get queryUnavailable =>
      'Det här området är inte längre tillgängligt med dina nuvarande synlighetsinställningar.';

  @override
  String get queryUnread => 'Nytt svar';

  @override
  String queryWelcomeCategory(String agentName) {
    return 'Fråga $agentName om den här kategorin';
  }

  @override
  String queryWelcomeProject(String agentName) {
    return 'Fråga $agentName om det här projektet';
  }

  @override
  String queryWelcomeTask(String agentName) {
    return 'Fråga $agentName om den här uppgiften';
  }

  @override
  String get queryWriteItNow => 'Skriv det nu';

  @override
  String get queueCatchUpNowButton => 'Ta igen nu';

  @override
  String get queueCatchUpNowDone => 'Uppskjutning – kön är utmattande.';

  @override
  String queueCatchUpNowError(String reason) {
    return 'Att komma ikapp misslyckades: $reason';
  }

  @override
  String get queueDepthCardEmpty => 'Kön är tom — arbetaren är ikapp.';

  @override
  String get queueDepthCardLoading => 'Läser köens djup...';

  @override
  String get queueDepthCardTitle => 'Inkommande kö';

  @override
  String get queueFetchAllHistoryCancel => 'Avbryt';

  @override
  String queueFetchAllHistoryCancelled(int events) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events evenemang',
      one: '1 händelse',
      zero: 'inga evenemang',
    );
    return 'Inställt — $_temp0 hittills.';
  }

  @override
  String get queueFetchAllHistoryClose => 'Stäng';

  @override
  String get queueFetchAllHistoryDescription =>
      'Går in i rummets hela synliga historia i kön. Säkert att avboka; en senare genomspelning återupptas där pagineringen slutade.';

  @override
  String queueFetchAllHistoryDone(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages sidor',
      one: '1 sida',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages sidor',
      one: '1 sida',
    );
    String _temp2 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Hämtade $events händelser över $_temp0. ',
      one: 'Hämtade 1 händelse över $_temp1. ',
      zero: 'Inga händelser hämtades. ',
    );
    return '$_temp2';
  }

  @override
  String queueFetchAllHistoryError(String reason) {
    return 'Apportering stoppad: $reason';
  }

  @override
  String get queueFetchAllHistoryErrorUnknown => 'Apporten stannade oväntat.';

  @override
  String queueFetchAllHistoryProgress(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: ' sida $pages ·  $events händelser hämtade',
      one: 'Sida $pages ·  1 händelse hämtad',
    );
    return '$_temp0';
  }

  @override
  String get queueFetchAllHistoryTitle => 'Hämtningshistorik';

  @override
  String queueSkippedBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hoppade över ',
      one: '1 hoppade över ',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedCardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count synkhändelser som kön gav upp på. Tryck på försök igen för att försöka igen. ',
      one: '1 synkroniseringshändelse som kön gav upp. Tryck på försök igen för att försöka igen. ',
    );
    return '$_temp0';
  }

  @override
  String get queueSkippedCardTitle => 'Hoppade evenemang';

  @override
  String get queueSkippedRetryAll => 'Omförsök hoppade över evenemang';

  @override
  String queueSkippedRetryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count händelser i kö för omförsök. ',
      one: '1 händelse köad för omförsök. ',
      zero: 'Inga hoppade grenar att försöka om. ',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedRetryAllError(String reason) {
    return 'Försök misslyckades: $reason';
  }

  @override
  String get readAloudBack => '15 sekunder bakåt';

  @override
  String get readAloudContinue => 'Fortsätt uppläsningen';

  @override
  String get readAloudFollow => 'Läs med';

  @override
  String get readAloudForward => '15 sekunder framåt';

  @override
  String readAloudListen(int minutes) {
    return 'Lyssna · ca $minutes min';
  }

  @override
  String get readAloudPause => 'Pausa uppläsningen';

  @override
  String get readAloudPlayAgain => 'Spela igen';

  @override
  String get readAloudPosition => 'Läsposition';

  @override
  String readAloudSpeed(String speed) {
    return 'Uppläsningshastighet $speed×';
  }

  @override
  String recordingStripBackTo(String subject) {
    return 'Tillbaka till $subject';
  }

  @override
  String get recordingStripPausedFor => 'Pausad';

  @override
  String get recordingStripPausedHere => 'Pausad här';

  @override
  String get recordingStripRecordingFor => 'Spelar in för';

  @override
  String get recordingStripRecordingHere => 'Spelar in här';

  @override
  String get recordingStripVoiceNote => 'Röstanteckning';

  @override
  String get referenceImageContinue => 'Fortsätt';

  @override
  String referenceImageContinueWithCount(int count) {
    return 'Fortsätt ($count)';
  }

  @override
  String get referenceImageLoadError =>
      'Misslyckades med att ladda bilder. Försök igen, tack.';

  @override
  String referenceImageSelectionSubtitle(int maxImages) {
    return 'Välj upp till $maxImages bilder för att styra AI:ns visuella stil';
  }

  @override
  String get referenceImageSelectionTitle => 'Välj referensbilder';

  @override
  String get referenceImageSkip => 'Hoppa över';

  @override
  String relationshipAboutShowAll(int count) {
    return 'Visa alla ($count)';
  }

  @override
  String get relationshipAboutShowLess => 'Visa färre';

  @override
  String relationshipAboutTitle(String name) {
    return 'Om $name';
  }

  @override
  String get relationshipActionCall => 'Ring';

  @override
  String get relationshipActionEmail => 'E-post';

  @override
  String get relationshipActionFailed =>
      'Inget på den här enheten kan öppna det';

  @override
  String get relationshipActionMessage => 'Meddelande';

  @override
  String get relationshipAddChannelButton => 'Lägg till kontaktuppgift';

  @override
  String get relationshipAddChannelFromContacts => 'eller från kontakter';

  @override
  String relationshipAddNote(String name) {
    return 'Lägg till en anteckning om $name';
  }

  @override
  String get relationshipAddPhotos => 'Lägg till foton';

  @override
  String relationshipAddToTimeline(String name) {
    return 'Lägg till i tidslinjen för $name';
  }

  @override
  String get relationshipAgentFailedBody =>
      'Leverantören svarade med ett fel innan briefingen skrevs. Dina avstämningar är oförändrade.';

  @override
  String get relationshipAgentFailedNoModel =>
      'Ingen modell är inställd för briefingar. Välj en, eller lägg till en under AI-inställningar.';

  @override
  String get relationshipAgentFailedPlain => 'Senaste körningen misslyckades';

  @override
  String relationshipAgentLastRunFailed(String time) {
    return 'Senaste körningen misslyckades · $time';
  }

  @override
  String relationshipAgentNoBriefingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ingen briefing än. „Uppdatera nu“ skriver en utifrån dina $count avstämningar; den ser aldrig telefonnummer eller e-post.',
      one: 'Ingen briefing än. „Uppdatera nu“ skriver en utifrån din avstämning; den ser aldrig telefonnummer eller e-post.',
      zero: 'Ingen briefing än. „Uppdatera nu“ skriver en så fort du loggat en avstämning; den ser aldrig telefonnummer eller e-post.',
    );
    return '$_temp0';
  }

  @override
  String relationshipAgentNotEnrolledBody(String name) {
    return 'Slå på påminnelser för $name för att få en chatt, en knuff när det gått ett tag och en briefing.';
  }

  @override
  String get relationshipAgentPausedBody =>
      'Briefingar pausas så länge personen är vilande eller arkiverad.';

  @override
  String relationshipAgentSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avstämningar',
      one: '1 avstämning',
    );
    return 'Källor: $_temp0 · kontaktkanaler skickas aldrig';
  }

  @override
  String get relationshipAgentTryAgain => 'Försök igen';

  @override
  String get relationshipAgentWatching => 'Agenten håller koll';

  @override
  String relationshipAgentWatchingNextLook(String day) {
    return 'Agenten håller koll · nästa titt $day';
  }

  @override
  String get relationshipAgentWriting => 'Skriver briefingen…';

  @override
  String relationshipBannerSemanticLabel(String personName) {
    return 'Relationsbanner för $personName';
  }

  @override
  String get relationshipBirthdayAdd => 'Lägg till födelsedag';

  @override
  String get relationshipBirthdayLabel => 'Födelsedag';

  @override
  String get relationshipBriefingRequestFailed =>
      'Det gick inte att begära briefingen.';

  @override
  String get relationshipBriefingTitle => 'Briefing';

  @override
  String relationshipBringUpBefore(String day) {
    return 'Ta upp före $day';
  }

  @override
  String relationshipCadenceEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Var $days:e dag',
      one: 'Varje dag',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCadenceFortnightly => 'Varannan vecka';

  @override
  String get relationshipCadenceMonthly => 'Varje månad';

  @override
  String get relationshipCadenceOnTrack => 'i fas';

  @override
  String get relationshipCadencePromptLabel => 'Hur ofta?';

  @override
  String get relationshipCadenceQuarterly => 'Varje kvartal';

  @override
  String get relationshipCadenceWeekly => 'Varje vecka';

  @override
  String relationshipCallConfirmTitle(String name) {
    return 'Ringa $name?';
  }

  @override
  String get relationshipCaptureCheckIn => 'Logga som avstämning';

  @override
  String relationshipCaptureDue(String day) {
    return 'Förfaller $day';
  }

  @override
  String relationshipCaptureFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lägg till $count saker',
      one: 'Lägg till 1 sak',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCaptureFileFailed =>
      'Vissa saker kunde inte läggas till. De finns kvar här.';

  @override
  String get relationshipCaptureHeard => 'Det här hörde jag';

  @override
  String get relationshipCaptureKeepVoiceNote => 'Behåll som röstanteckning';

  @override
  String get relationshipCaptureKeptNoSorter =>
      'Sparad som röstanteckning, med sina ord. Ingen modell kan sortera den.';

  @override
  String get relationshipCaptureKeptNothingToFile =>
      'Sparad som röstanteckning – inget i den att lägga till för sig.';

  @override
  String get relationshipCaptureKeptNoTranscriber =>
      'Sparad som röstanteckning. Inget kan transkribera den än.';

  @override
  String get relationshipCaptureKeptNoWords =>
      'Sparad som röstanteckning. Inga ord kom fram.';

  @override
  String get relationshipCaptureKeptSortFailed =>
      'Sparad som röstanteckning, med sina ord. Sorteringen fungerade inte – försök senare med Sortera på dess rad.';

  @override
  String get relationshipCaptureListening => 'Lyssnar…';

  @override
  String get relationshipCaptureMeeting => 'Planera ett möte';

  @override
  String get relationshipCaptureNoDue => 'Inget förfallodatum';

  @override
  String get relationshipCaptureNote => 'Behåll som anteckning';

  @override
  String relationshipCaptureNotPlaced(String name) {
    return 'Inspelningen är sparad i din dagbok, men den kunde inte läggas på tidslinjen för $name.';
  }

  @override
  String get relationshipCaptureSorting => 'Sorterar det du sa…';

  @override
  String get relationshipCaptureTask => 'Lägg till en uppgift';

  @override
  String relationshipCaptureTitle(String name) {
    return 'Prata om $name';
  }

  @override
  String relationshipCaptureUnsortedTitle(String name) {
    return 'Sortera det du sa om $name?';
  }

  @override
  String get relationshipChatAgentName => 'Briefingagent';

  @override
  String get relationshipChatAgentSubtitle =>
      'Känner dina avstämningar, inte kontaktvägarna';

  @override
  String relationshipChatAgentTitle(String name) {
    return '$name · briefingagent';
  }

  @override
  String relationshipChatEmpty(String name) {
    return 'Starta ett samtal med briefingagenten om $name.';
  }

  @override
  String relationshipChatPlaceholder(String name) {
    return 'Prata med agenten om $name…';
  }

  @override
  String get relationshipChatTooltip => 'Chatta om den här personen';

  @override
  String get relationshipChatUnavailable =>
      'Ingen agent än — slå först på påminnelser för personen.';

  @override
  String get relationshipCheckInAddComment => 'Lägg till kommentar';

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
      'Inget tillagt än. Lägg till en kommentar, en inspelning eller ett foto.';

  @override
  String get relationshipCheckInGone =>
      'Den här avstämningen finns inte längre.';

  @override
  String relationshipCheckInPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foton',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String relationshipCheckInRecordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inspelningar',
      one: '1 inspelning',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInReminderBody =>
      'Ett bra tillfälle att höra av dig.';

  @override
  String relationshipCheckInReminderTitle(String name) {
    return 'Hör av dig till $name?';
  }

  @override
  String get relationshipCheckInsLabel => 'Avstämningar';

  @override
  String relationshipCheckInTitle(String name) {
    return 'Avstämning med $name';
  }

  @override
  String relationshipCheckInVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videor',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get relationshipContactLinked => 'Kontaktuppgifter kopierade';

  @override
  String get relationshipContactLinkFailed =>
      'Kunde inte spara kontaktuppgifterna';

  @override
  String get relationshipContactMissing =>
      'Den kontakten finns inte på den här enheten';

  @override
  String get relationshipContactNoChanges => 'Inget nytt att kopiera';

  @override
  String relationshipCreateTask(String name) {
    return 'Lägg till en uppgift för $name';
  }

  @override
  String get relationshipCreateTitle => 'Lägg till person';

  @override
  String relationshipDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'försenad med $count dagar',
      one: 'försenad med 1 dag',
    );
    return '$_temp0';
  }

  @override
  String get relationshipDeleteConfirmMessage =>
      'Alla avstämningar tas också bort. Det går inte att ångra.';

  @override
  String relationshipDeleteConfirmTitle(String name) {
    return 'Ta bort $name?';
  }

  @override
  String get relationshipDeleteMenuItem => 'Ta bort person';

  @override
  String get relationshipDiscardChangesMessage =>
      'Kasta ändringarna? Inget av det du skrivit har sparats.';

  @override
  String relationshipDueDay(String day) {
    return 'Senast $day';
  }

  @override
  String get relationshipDueToday => 'Dags i dag';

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
  String get relationshipEditTitle => 'Redigera person';

  @override
  String get relationshipErrorCreateFailed =>
      'Personen kunde inte sparas. Försök igen.';

  @override
  String get relationshipErrorDeleteFailed =>
      'Personen kunde inte tas bort. Försök igen.';

  @override
  String get relationshipErrorLinkTaskFailed =>
      'Uppgiften kunde inte länkas. Försök igen.';

  @override
  String get relationshipErrorUpdateFailed =>
      'Ändringarna kunde inte sparas. Försök igen.';

  @override
  String get relationshipFormCategoryProfileHint =>
      'Om du inte själv väljer en AI-inställning för personens agent skriver den sina genomgångar med den AI-profil som kategorin anger, eller med din standard när den inte anger någon.';

  @override
  String get relationshipFormImportantBody =>
      'Slår på en briefing, påminnelser och en chatt. Anteckningar från avstämningar går till agenten, men kontaktvägar skickas aldrig dit.';

  @override
  String relationshipFormImportantBodyNamed(String name) {
    return 'Slår på en briefing, påminnelser och en chatt för $name. Anteckningar från avstämningar går till agenten, men kontaktvägar skickas aldrig dit.';
  }

  @override
  String get relationshipFormReachTitle => 'Så når du dem';

  @override
  String get relationshipFormWhoTitle => 'Vem';

  @override
  String get relationshipHealthNeedsAttention => 'Behöver uppmärksamhet';

  @override
  String get relationshipHealthSteady => 'Stabil';

  @override
  String get relationshipHealthStrained => 'Ansträngd';

  @override
  String get relationshipHealthThriving => 'Blomstrar';

  @override
  String get relationshipImportAction => 'Importera från kontakter';

  @override
  String relationshipImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personer tillagda',
      one: '1 person tillagd',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportConfirmButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lägg till $count personer',
      one: 'Lägg till 1 person',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportEmpty => 'Inga kontakter på den här enheten';

  @override
  String get relationshipImportFailed => 'Kunde inte lägga till någon';

  @override
  String get relationshipImportGrantButton => 'Tillåt åtkomst';

  @override
  String get relationshipImportImportantBody =>
      'Briefingar, påminnelser och en chatt. Utan det händer inget av sig självt.';

  @override
  String get relationshipImportNoMatches =>
      'Inga kontakter matchar din sökning';

  @override
  String get relationshipImportOpenSettings => 'Öppna inställningar';

  @override
  String get relationshipImportPermissionBody =>
      'Lotti läser dina kontakter bara medan den här väljaren är öppen och kopierar bara de personer du väljer.';

  @override
  String get relationshipImportRetry => 'Försök igen';

  @override
  String relationshipImportReviewButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Granska $count',
      one: 'Granska 1',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportReviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count personer valda · kontaktuppgifterna stannar på den här enheten',
      one: '1 person vald · kontaktuppgifterna stannar på den här enheten',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportReviewTitle => 'Innan du lägger till dem';

  @override
  String get relationshipImportSearchHint => 'Sök kontakter';

  @override
  String get relationshipImportSelectHint =>
      'Bocka för de personer du vill lägga till. I nästa steg väljer du vilka du vill ha påminnelser om.';

  @override
  String get relationshipImportSettingsBody =>
      'Åtkomst till kontakter är avstängd. Slå på den i systeminställningarna för att importera personer.';

  @override
  String get relationshipImportTitle => 'Lägg till personer';

  @override
  String get relationshipImportUnsupported =>
      'Kontaktimport finns på telefoner och surfplattor. Lägg till kontaktuppgifter för hand här.';

  @override
  String get relationshipJustAdded => 'Nyss tillagd';

  @override
  String get relationshipKnownTermsBody =>
      'Personer, djur och platser du nämner i samband med dem, åtskilda med semikolon. Dikterade avstämningar stavar dem så.';

  @override
  String get relationshipKnownTermsHint => 'Sam; Luna; Lissabon';

  @override
  String get relationshipKnownTermsLabel => 'Namn som dyker upp';

  @override
  String relationshipLastSpoke(String time) {
    return 'pratade senast $time';
  }

  @override
  String get relationshipLinkContact => 'Länka kontakt';

  @override
  String get relationshipLinkedTasksLabel => 'Uppgifter';

  @override
  String get relationshipLogCheckIn => 'Logga avstämning';

  @override
  String relationshipMeetingDefaultTitle(String name) {
    return 'Möte med $name';
  }

  @override
  String get relationshipMeetingSave => 'Planera möte';

  @override
  String get relationshipMeetingSaveFailed => 'Mötet kunde inte planeras.';

  @override
  String get relationshipMeetingStartsLabel => 'Börjar';

  @override
  String relationshipMeetingStartsSemantics(String time) {
    return 'Börjar: $time. Ändra';
  }

  @override
  String get relationshipMeetingTitleLabel => 'Titel';

  @override
  String get relationshipMoreActions => 'Fler åtgärder';

  @override
  String get relationshipNameLabel => 'Namn';

  @override
  String get relationshipNameRequired => 'Namn krävs';

  @override
  String relationshipNextDueOn(String day) {
    return 'Nästa gång $day';
  }

  @override
  String get relationshipNextMeetingLabel => 'Nästa möte';

  @override
  String relationshipNextTimeFromEarlier(String day) {
    return 'Från din avstämning $day';
  }

  @override
  String get relationshipNicknameLabel => 'Smeknamn';

  @override
  String get relationshipNoteHint =>
      'Var ni träffades, vad de älskar, en presentidé …';

  @override
  String get relationshipNotEnrolled => 'Utan påminnelser';

  @override
  String get relationshipNotePin => 'Fäst under Om';

  @override
  String get relationshipNoteSaveFailed => 'Anteckningen kunde inte sparas.';

  @override
  String relationshipNoteSheetTitle(String name) {
    return 'Anteckning om $name';
  }

  @override
  String get relationshipNotFound => 'Den här personen följs inte längre.';

  @override
  String get relationshipPageLoadFailed =>
      'Den här personens sida kunde inte laddas.';

  @override
  String get relationshipPayAttentionTo => 'Var uppmärksam på';

  @override
  String get relationshipPhotoAddBanner => 'Lägg till banner';

  @override
  String get relationshipPhotoAdjustCrop => 'Justera beskärning';

  @override
  String get relationshipPhotoBanner => 'Banner';

  @override
  String get relationshipPhotoCardTitle => 'Foto';

  @override
  String get relationshipPhotoChange => 'Byt';

  @override
  String get relationshipPhotoChoose => 'Välj från biblioteket';

  @override
  String get relationshipPhotoDragToReposition => 'Dra för att flytta';

  @override
  String get relationshipPhotoFace => 'Ansikte';

  @override
  String get relationshipPhotoPaste => 'Klistra in';

  @override
  String get relationshipPhotoPrivacy =>
      'Bara på dina enheter · agenten ser det aldrig';

  @override
  String get relationshipPhotoRemove => 'Ta bort foto';

  @override
  String get relationshipPhotoRemoveAction => 'Ta bort';

  @override
  String get relationshipPhotoSaveFailed => 'Det gick inte att spara fotot';

  @override
  String get relationshipPhotoSectionIntro =>
      'Bara på dina enheter · agenten ser det aldrig · ändringar sparas direkt';

  @override
  String relationshipPhotoSheetTitle(String name) {
    return 'Foto på $name';
  }

  @override
  String get relationshipPickerSearchHint => 'Sök personer';

  @override
  String relationshipPlanMeeting(String name) {
    return 'Planera ett möte med $name';
  }

  @override
  String relationshipPostCallAskCall(String name) {
    return 'Fick du tag på $name?';
  }

  @override
  String relationshipPostCallAskMessage(String name) {
    return 'Skrev du till $name?';
  }

  @override
  String get relationshipPostCallDismiss => 'Inte den här gången';

  @override
  String relationshipPostCallMeta(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'cirka $minutes min',
      one: 'cirka 1 min',
      zero: 'under en minut',
    );
    return 'började kl. $time · $_temp0';
  }

  @override
  String get relationshipPostCallYes => 'Ja, logga det';

  @override
  String relationshipProposalAdded(String title) {
    return 'Tillagd → $title';
  }

  @override
  String relationshipProposalEvidence(String date) {
    return 'Från avstämningen den $date';
  }

  @override
  String get relationshipProposalUndoFailed =>
      'Kunde inte ångra. Uppgiften kan ha ändrats.';

  @override
  String get relationshipReachPrivacy =>
      'Stannar på den här enheten · delas aldrig med AI:n';

  @override
  String get relationshipRelinkContact => 'Länka en annan kontakt';

  @override
  String get relationshipReminderPausedBody =>
      'Den kommer tillbaka då, om du inte loggar en avstämning innan.';

  @override
  String relationshipReminderPausedTitle(String time) {
    return 'Påminnelsen pausad till $time';
  }

  @override
  String get relationshipReminderSnoozeLonger => 'Snooza längre';

  @override
  String get relationshipRemindersOfferTitle => 'Påminnelser och briefingar';

  @override
  String relationshipRemindersPillSemantics(String cadence) {
    return 'Påminnelser: $cadence. Tryck för att ändra.';
  }

  @override
  String get relationshipRemindersSheetTitle => 'Påminnelser';

  @override
  String get relationshipRemindersSwitchLabel =>
      'Påminn mig om att hålla kontakten';

  @override
  String get relationshipsEmptyHint =>
      'Skriv en rad när ni har pratat. Lotti visar vem du inte har pratat med på ett tag och påminner dig om du vill.';

  @override
  String get relationshipsEmptyState =>
      'Lägg till människorna du vill hålla kontakten med.';

  @override
  String get relationshipsGroupDue => 'Dags';

  @override
  String get relationshipsLoadFailed => 'Dina personer kunde inte laddas.';

  @override
  String get relationshipSortThis => 'Sortera';

  @override
  String get relationshipsPageTitle => 'Personer';

  @override
  String relationshipsSearchNoMatch(String query) {
    return 'Ingen matchar ”$query”';
  }

  @override
  String get relationshipsSelectPersonHint =>
      'Välj en person för att se deras sida.';

  @override
  String get relationshipsSummaryDueNow => 'Dags nu';

  @override
  String relationshipsSummaryEnrolled(int count) {
    return '/ $count med påminnelser';
  }

  @override
  String relationshipsSummaryNextDue(String name, String day) {
    return 'Nästa: $name · $day';
  }

  @override
  String get relationshipsSummaryNextDueCaption => 'Nästa';

  @override
  String get relationshipsSummaryNoneDue => 'Ingen väntar';

  @override
  String relationshipsSummaryNotEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personer utan påminnelser',
      one: '1 person utan påminnelser',
    );
    return '$_temp0';
  }

  @override
  String get relationshipStatusActive => 'Aktiv';

  @override
  String get relationshipStatusArchived => 'Arkiverad';

  @override
  String get relationshipStatusDormant => 'Vilande';

  @override
  String get relationshipStatusFieldLabel => 'Status';

  @override
  String relationshipStatusLineAdded(String cadence) {
    return 'Nyss tillagd · $cadence';
  }

  @override
  String relationshipStatusLineAddedFirstDue(String cadence, String day) {
    return 'Nyss tillagd · $cadence · första gången senast $day';
  }

  @override
  String get relationshipStatusLineAddedNoCadence => 'Nyss tillagd';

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
    return 'Inget här än. Prata efter ditt samtal med $name, eller lägg till en anteckning, en uppgift eller foton.';
  }

  @override
  String get relationshipTimelineFilterAll => 'Alla';

  @override
  String get relationshipTimelineFilterEmpty =>
      'Inget under det här filtret än.';

  @override
  String get relationshipTimelineFilterMeetings => 'Evenemang';

  @override
  String get relationshipTimelineFilterNotes => 'Anteckningar';

  @override
  String get relationshipTimelineFilterPhotos => 'Foton';

  @override
  String get relationshipTimelineMeeting => 'Evenemang';

  @override
  String get relationshipTimelineMeetingCalledOff => 'Inställt';

  @override
  String get relationshipTimelineNote => 'Anteckning';

  @override
  String relationshipTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get relationshipTimelineShowAll => 'Visa alla';

  @override
  String get relationshipTimelineTask => 'Uppgift';

  @override
  String relationshipTimelineTaskDoneAt(String time) {
    return 'Klar $time';
  }

  @override
  String relationshipTimelineTaskOverdue(String day) {
    return 'Försenad sedan $day';
  }

  @override
  String get relationshipTimelineThisWeek => 'Den här veckan';

  @override
  String get relationshipTimelineTitle => 'Tidslinje';

  @override
  String get relationshipTimelineToday => 'I dag';

  @override
  String get relationshipTimelineUpcoming => 'Kommande';

  @override
  String get relationshipTimelineVoiceNote => 'Röstanteckning';

  @override
  String get relationshipTimestampToday => 'Idag';

  @override
  String get relationshipTimestampYesterday => 'Igår';

  @override
  String get relationshipTryAgain => 'Försök igen';

  @override
  String get relationshipTurnOnReminders => 'Slå på påminnelser';

  @override
  String get relationshipTurnRemindersOff => 'Stäng av påminnelser';

  @override
  String get relationshipUpdateFromContact => 'Uppdatera från kontakt';

  @override
  String get reportTodoAddFailed => 'Kunde inte läggas till i checklistan';

  @override
  String get reportTodoAddToChecklist => 'Lägg till i checklistan';

  @override
  String get reportTodoOnChecklist => 'Finns i checklistan';

  @override
  String get researchPromptGenerationCardTitle => 'Researchprompt';

  @override
  String get saveButton => 'Spara';

  @override
  String get saveButtonLabel => 'Spara';

  @override
  String get saveFailedRetry => 'Det sparades inte — försök igen.';

  @override
  String get saveLabel => 'Spara';

  @override
  String get saveShortcutTooltip => 'Spara — Ctrl+S (⌘S på Mac)';

  @override
  String get saveSuccessful => 'Räddad framgångsrikt';

  @override
  String get searchHint => 'Sök...';

  @override
  String get searchRelatedByMeaningSection => 'Besläktade i betydelse';

  @override
  String get searchTasksHint => 'Sökuppgifter…';

  @override
  String get selectButton => 'Välj';

  @override
  String get selectColor => 'Välj en färg';

  @override
  String get selectLanguage => 'Välj språk';

  @override
  String get sessionRatingCardLabel => 'Sessionsbetyg';

  @override
  String get sessionRatingChallengeJustRight => 'Precis lagom';

  @override
  String get sessionRatingChallengeTooEasy => 'För lätt';

  @override
  String get sessionRatingChallengeTooHard => 'För utmanande';

  @override
  String get sessionRatingDifficultyLabel => 'Det här arbetet kändes...';

  @override
  String get sessionRatingEditButton => 'Redigera betyg';

  @override
  String get sessionRatingEnergyQuestion => 'Hur energisk kände du dig?';

  @override
  String get sessionRatingFocusQuestion => 'Hur fokuserad var du?';

  @override
  String get sessionRatingNoteHint => 'Snabb notis (valfritt)';

  @override
  String get sessionRatingProductivityQuestion =>
      'Hur produktiv var den här sessionen?';

  @override
  String get sessionRatingRateAction => 'Prissession';

  @override
  String get sessionRatingSaveButton => 'Spara';

  @override
  String get sessionRatingSaveError =>
      'Misslyckades med att rädda. Försök igen, tack.';

  @override
  String get sessionRatingSkipButton => 'Hoppa över';

  @override
  String get sessionRatingTitle => 'Betygsätt denna session';

  @override
  String get sessionRatingViewAction => 'Visningsbetyg';

  @override
  String get settingsAboutAppInformation => 'Appinformation';

  @override
  String get settingsAboutAppTagline => 'Din personliga dagbok';

  @override
  String get settingsAboutBuildType => 'Byggtyp';

  @override
  String get settingsAboutDailyOsPersonalizationTitle =>
      'Personalisering av Daily OS';

  @override
  String get settingsAboutDailyOsUserNameHelper =>
      'Används för Daily OS-hälsningen och synkroniseras mellan dina enheter.';

  @override
  String get settingsAboutDailyOsUserNameLabel => 'Ditt namn';

  @override
  String get settingsAboutJournalEntries => 'Dagboksanteckningar';

  @override
  String get settingsAboutPlatform => 'Plattform';

  @override
  String get settingsAboutTitle => 'Om Lotti';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutYourData => 'Dina data';

  @override
  String get settingsAdvancedAboutSubtitle =>
      'Lär dig mer om Lotti-applikationen';

  @override
  String get settingsAdvancedHealthImportSubtitle =>
      'Importera hälsodata från externa källor';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Utför underhållsuppgifter för att optimera applikationsprestandan';

  @override
  String get settingsAdvancedManualLanguageSubtitle =>
      'Välj vilket språk du ska öppna Lotti-manualen på';

  @override
  String get settingsAdvancedOutboxSubtitle => 'Hantera synkobjekt';

  @override
  String get settingsAdvancedSubtitle =>
      'Avancerade inställningar och underhåll';

  @override
  String get settingsAdvancedTitle => 'Avancerade inställningar';

  @override
  String get settingsAgentsInstancesSubtitle => 'Drivande agenter';

  @override
  String get settingsAgentsPendingWakesSubtitle => 'Schemalagda väckningstider';

  @override
  String get settingsAgentsSoulsSubtitle => 'Långlivade agentpersonligheter';

  @override
  String get settingsAgentsTemplatesSubtitle => 'Ritningar för delade agenter';

  @override
  String get settingsAiModelsSubtitle =>
      'Per-leverantörsmodellrader och kapabiliteter';

  @override
  String get settingsAiModelsTitle => 'Modeller';

  @override
  String get settingsAiProfilesSubtitle => 'Leverantörer och modeller';

  @override
  String get settingsAiProfilesTitle => 'Inferensprofiler';

  @override
  String get settingsAiProvidersSubtitle =>
      'Leverantörer och nycklar av uppkopplad AI-intelligens';

  @override
  String get settingsAiProvidersTitle => 'Leverantörer';

  @override
  String get settingsAiSkillsSubtitle => 'Hur agenten skriver dokument';

  @override
  String get settingsAiSubtitle =>
      'Konfigurera AI-leverantörer, modeller och prompts';

  @override
  String get settingsAiTitle => 'AI-inställningar';

  @override
  String get settingsAiUsageSubtitle =>
      'Kostnad, energi och CO₂e för AI-samtal';

  @override
  String get settingsAiUsageTitle => 'Användning och påverkan';

  @override
  String get settingsBeamPageEditModelTitle => 'Redigera modell';

  @override
  String get settingsBeamPageEditProfileTitle => 'Redigera profil';

  @override
  String get settingsCategoriesCreateTitle => 'Skapa kategori';

  @override
  String get settingsCategoriesDetailsLabel => 'Redigera kategori';

  @override
  String get settingsCategoriesEmptyState => 'Inga kategorier än';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Skapa en kategori för att organisera dina bidrag';

  @override
  String get settingsCategoriesErrorLoading => 'Felladdningskategorier';

  @override
  String get settingsCategoriesNameLabel => 'Kategorinamn';

  @override
  String settingsCategoriesNoMatchQuery(String query) {
    return 'Inga kategorier matchar \"$query\"';
  }

  @override
  String get settingsCategoriesSearchHint => 'Sökkategorier...';

  @override
  String get settingsCategoriesSubtitle => 'Kategorier med AI-inställningar';

  @override
  String settingsCategoriesTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppgifter',
      one: '$count uppgift',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTitle => 'Kategorier';

  @override
  String get settingsCelebrationsChecklistDescription =>
      'Ett popp och gnistor när du bockar av en vara';

  @override
  String get settingsCelebrationsChecklistTitle => 'Checklistpunkter';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Anpassa';

  @override
  String get settingsCelebrationsCustomizeTooltip => 'Anpassa denna stil';

  @override
  String get settingsCelebrationsEnabledDescription =>
      'Huvudbrytare för fullbordande flourishes. Off döljer alla animationer; Haptiker behåller sin egen switch.';

  @override
  String get settingsCelebrationsEnabledTitle => 'Firandeanimationer';

  @override
  String get settingsCelebrationsGroupLook => 'Titta';

  @override
  String get settingsCelebrationsGroupMotion => 'Rörelse';

  @override
  String get settingsCelebrationsGroupShape => 'Form';

  @override
  String get settingsCelebrationsHabitsDescription =>
      'Lyser och gnistrar när du fullföljer en vana';

  @override
  String get settingsCelebrationsHabitsTitle => 'Vanor';

  @override
  String get settingsCelebrationsHapticsDescription =>
      'Ett kort surr när du är klar med något – oberoende av animationen.';

  @override
  String get settingsCelebrationsHapticsTitle => 'Haptik vid slutförande';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Mittgap';

  @override
  String get settingsCelebrationsKnobCount => 'Partiklar';

  @override
  String get settingsCelebrationsKnobDescClearCenter =>
      'Tomt utrymme i centrum';

  @override
  String get settingsCelebrationsKnobDescCount =>
      'Hur många partiklar flyger ut';

  @override
  String get settingsCelebrationsKnobDescFallout =>
      'Hur långt gnistor driver ner';

  @override
  String get settingsCelebrationsKnobDescFanSpread => 'Fläktens bredd';

  @override
  String get settingsCelebrationsKnobDescGlow => 'Styrkan i glöden';

  @override
  String get settingsCelebrationsKnobDescGravity =>
      'Hur snabbt partiklar faller';

  @override
  String get settingsCelebrationsKnobDescHalo => 'Glorians styrka';

  @override
  String get settingsCelebrationsKnobDescInnerRing =>
      'Storleken på den inre ringen';

  @override
  String get settingsCelebrationsKnobDescLaunch => 'Vänta innan utbrottet';

  @override
  String get settingsCelebrationsKnobDescPop => 'När de spricker';

  @override
  String get settingsCelebrationsKnobDescReach => 'Hur långt partiklar färdas';

  @override
  String get settingsCelebrationsKnobDescRise => 'Hur partiklar stiger högt';

  @override
  String get settingsCelebrationsKnobDescSize => 'Hur stor varje partikel är';

  @override
  String get settingsCelebrationsKnobDescSpeedSpread =>
      'Variation i partikelhastighet';

  @override
  String get settingsCelebrationsKnobDescSpin => 'Hur snabbt bitarna snurrar';

  @override
  String get settingsCelebrationsKnobDescSpread => 'Bredden på sprayen';

  @override
  String get settingsCelebrationsKnobDescSway => 'Hur mycket pjäserna svajar';

  @override
  String get settingsCelebrationsKnobDescSwell => 'Hur mycket de växer';

  @override
  String get settingsCelebrationsKnobDescTrail => 'Längd på varje led';

  @override
  String get settingsCelebrationsKnobDescTwinkle =>
      'Hur mycket partiklar flimrar';

  @override
  String get settingsCelebrationsKnobDescUpward => 'Hur starkt de stiger';

  @override
  String get settingsCelebrationsKnobDescWobble => 'Hur mycket bitar vaggar';

  @override
  String get settingsCelebrationsKnobFallout => 'Efterspel';

  @override
  String get settingsCelebrationsKnobFanSpread => 'Spridning av solfjädrar';

  @override
  String get settingsCelebrationsKnobGlow => 'Glöd';

  @override
  String get settingsCelebrationsKnobGravity => 'Gravitation';

  @override
  String get settingsCelebrationsKnobHalo => 'Halo';

  @override
  String get settingsCelebrationsKnobInnerRing => 'Inre ring';

  @override
  String get settingsCelebrationsKnobLaunch => 'Uppskjutningstid';

  @override
  String get settingsCelebrationsKnobPop => 'Pop point';

  @override
  String get settingsCelebrationsKnobReach => 'Reach';

  @override
  String get settingsCelebrationsKnobRise => 'Höjd';

  @override
  String get settingsCelebrationsKnobSize => 'Storlek';

  @override
  String get settingsCelebrationsKnobSpeedSpread => 'Hastighetsvariation';

  @override
  String get settingsCelebrationsKnobSpin => 'Snurr';

  @override
  String get settingsCelebrationsKnobSpread => 'Spridningsbåge';

  @override
  String get settingsCelebrationsKnobSway => 'Svaj';

  @override
  String get settingsCelebrationsKnobSwell => 'Svällning';

  @override
  String get settingsCelebrationsKnobTrail => 'Ledens längd';

  @override
  String get settingsCelebrationsKnobTwinkle => 'Blinka';

  @override
  String get settingsCelebrationsKnobUpward => 'Uppgång';

  @override
  String get settingsCelebrationsKnobWobble => 'Vobbla';

  @override
  String get settingsCelebrationsPlaygroundHint =>
      'Tryck på den markerade raden för att förhandsgranska';

  @override
  String get settingsCelebrationsPlaygroundLiveNote =>
      'Ändringar sparar och gäller överallt omedelbart';

  @override
  String get settingsCelebrationsPreviewChecklistItem => 'Kolla mig';

  @override
  String get settingsCelebrationsPreviewDescription =>
      'Tryck på en kontroll för att spela din valda stil.';

  @override
  String get settingsCelebrationsPreviewDone => 'Klart';

  @override
  String get settingsCelebrationsPreviewHabit => 'Habit';

  @override
  String get settingsCelebrationsPreviewSample1 => 'Morgonpromenad';

  @override
  String get settingsCelebrationsPreviewSample2 => 'Avsluta rapporten';

  @override
  String get settingsCelebrationsPreviewSample3 => 'Vattna växterna';

  @override
  String get settingsCelebrationsPreviewTitle => 'Prova';

  @override
  String get settingsCelebrationsReplay => 'Omspel';

  @override
  String get settingsCelebrationsResetToast =>
      'Stilåterställning till standard';

  @override
  String get settingsCelebrationsResetToDefault => 'Återställ till standard';

  @override
  String get settingsCelebrationsResetUndo => 'Ångra';

  @override
  String get settingsCelebrationsSectionDescription =>
      'Spela en flourish när du är klar med något. Att stänga av en håller slutförandet och det är haptiskt — det hoppar bara över animationen.';

  @override
  String get settingsCelebrationsSectionTitle => 'Firanden vid slutförande';

  @override
  String get settingsCelebrationsStyleDescription =>
      'Tryck på ett kort för att förhandsgranska en feststil och gör den till din.';

  @override
  String get settingsCelebrationsStyleTitle => 'Stil';

  @override
  String get settingsCelebrationsSubtitle => 'Färdigställandefiranden';

  @override
  String get settingsCelebrationsTasksDescription =>
      'Lyser och gnistrar när du flyttar en uppgift till Klart';

  @override
  String get settingsCelebrationsTasksTitle => 'Uppgifter';

  @override
  String get settingsCelebrationsTitle => 'Animationer';

  @override
  String get settingsCelebrationsVariantBubbles => 'Bubblor';

  @override
  String get settingsCelebrationsVariantCombine => 'Kombinera två';

  @override
  String get settingsCelebrationsVariantCombineDescription =>
      'Två slumpmässiga stilar, lager på lager, varje gång';

  @override
  String get settingsCelebrationsVariantConfetti => 'Konfetti';

  @override
  String get settingsCelebrationsVariantEmbers => 'Glöd';

  @override
  String get settingsCelebrationsVariantFireworks => 'Fyrverkerier';

  @override
  String get settingsCelebrationsVariantRandom => 'Slumpmässigt';

  @override
  String get settingsCelebrationsVariantRandomDescription =>
      'En fräsch stil vid varje avslut';

  @override
  String get settingsCelebrationsVariantSparks => 'Gnistor';

  @override
  String get settingsCompanionSubtitle => 'Utseende, röst och personlighet';

  @override
  String get settingsCompanionTitle => 'Följeslagare';

  @override
  String get settingsConflictsTitle => 'Synkroniseringskonflikter';

  @override
  String get settingsDashboardDetailsLabel => 'Redigera instrumentpanel';

  @override
  String get settingsDashboardSaveLabel => 'Spara';

  @override
  String get settingsDashboardsCreateTitle => 'Skapa instrumentpanel';

  @override
  String get settingsDashboardsEmptyState => 'Inga dashboards än';

  @override
  String get settingsDashboardsEmptyStateHint =>
      'Tryck på +-knappen för att skapa din första dashboard.';

  @override
  String get settingsDashboardsErrorLoading => 'Felladdningsinstrumentpaneler';

  @override
  String settingsDashboardsNoMatchQuery(String query) {
    return 'Inga dashboards matchar \"$query\"';
  }

  @override
  String get settingsDashboardsSearchHint => 'Sök i instrumentpaneler...';

  @override
  String get settingsDashboardsSubtitle => 'Anpassa dina dashboardvyer';

  @override
  String get settingsDashboardsTitle => 'Instrumentpaneler';

  @override
  String settingsDefinitionCreatedAt(String timestamp) {
    return 'Skapades $timestamp';
  }

  @override
  String get settingsDefinitionsSubtitle =>
      'Vanor, kategorier, etiketter, instrumentpaneler och mätbara saker';

  @override
  String get settingsDefinitionsTitle => 'Definitioner';

  @override
  String settingsDefinitionUpdatedAt(String timestamp) {
    return 'Ändrades senast $timestamp';
  }

  @override
  String get settingsFlagsEmptySearch => 'Inga flaggor matchar din sökning';

  @override
  String get settingsFlagsEmptySearchSectionsHint =>
      'Letar du efter Vanor, Projekt eller Daily OS? De finns under Inställningar → Sektioner.';

  @override
  String get settingsFlagsGroupAdvanced => 'AVANCERAT OCH EXPERIMENTELLT';

  @override
  String get settingsFlagsGroupPreferences => 'PREFERENSER';

  @override
  String get settingsFlagsSearchHint => 'Sök flaggor';

  @override
  String get settingsFlagsSubtitle =>
      'Konfigurera funktionsflaggor och alternativ';

  @override
  String get settingsFlagsTitle => 'Konfigurationsflaggor';

  @override
  String get settingsGitHubSubtitle =>
      'Din token för att koppla pull requests till uppgifter';

  @override
  String get settingsGitHubTitle => 'GitHub';

  @override
  String get settingsHabitsCreateTitle => 'Skapa vana';

  @override
  String get settingsHabitsDeleteTooltip => 'Radera vana';

  @override
  String get settingsHabitsDescriptionLabel => 'Beskrivning (valfritt)';

  @override
  String get settingsHabitsEmptyState => 'Inga vanor än';

  @override
  String get settingsHabitsEmptyStateHint =>
      'Tryck på +-knappen för att skapa din första vana.';

  @override
  String get settingsHabitsErrorLoading => 'Felladdningsvanor';

  @override
  String get settingsHabitsNameLabel => 'Vanans namn';

  @override
  String settingsHabitsNoMatchQuery(String query) {
    return 'Inga vanor matchar \"$query\"';
  }

  @override
  String get settingsHabitsPrivateLabel => 'Privat: ';

  @override
  String get settingsHabitsSaveLabel => 'Spara';

  @override
  String get settingsHabitsSearchHint => 'Sökvanor...';

  @override
  String get settingsHabitsSubtitle => 'Hantera dina vanor och rutiner';

  @override
  String get settingsHabitsTitle => 'Vanor';

  @override
  String get settingsHealthImportAccessHint =>
      'Vissa data kunde inte läsas. Om du stängde av Lottis åtkomst i enhetens sekretessinställningar för hälsa kan Lotti inte begära den igen — slå på åtkomsten där.';

  @override
  String get settingsHealthImportActivity => 'Aktivitet';

  @override
  String get settingsHealthImportActivityDescription =>
      'Steg, trappor och gångavstånd';

  @override
  String get settingsHealthImportAll => 'Importera allt';

  @override
  String get settingsHealthImportBloodPressure => 'Blodtryck';

  @override
  String get settingsHealthImportBloodPressureDescription =>
      'Systoliska och diastoliska värden';

  @override
  String get settingsHealthImportBodyMeasurement => 'Kroppsmått';

  @override
  String get settingsHealthImportBodyMeasurementDescription =>
      'Vikt, kroppsfett, BMI och längd';

  @override
  String get settingsHealthImportDataSectionTitle => 'Data att importera';

  @override
  String get settingsHealthImportFromDate => 'Start';

  @override
  String get settingsHealthImportHeartRate => 'Puls';

  @override
  String get settingsHealthImportHeartRateDescription =>
      'Vilopuls, gångpuls och variabilitet';

  @override
  String get settingsHealthImportOpenSettings => 'Öppna inställningar';

  @override
  String settingsHealthImportQuickRange(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Senaste $days dagarna',
      one: 'Senaste dygnet',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportRangeSectionTitle => 'Tidsperiod';

  @override
  String get settingsHealthImportSleep => 'Sömn';

  @override
  String get settingsHealthImportSleepDescription =>
      'Tid i sängen och sömnfaser';

  @override
  String get settingsHealthImportStatusFailed =>
      'Importen misslyckades — kolla loggarna';

  @override
  String settingsHealthImportStatusImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count värden importerade',
      one: '1 värde importerat',
      zero: 'Inga nya värden',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportStatusNoDataOrAccess =>
      'Inga data — kontrollera Lottis åtkomst i din hälsoapp';

  @override
  String get settingsHealthImportStatusPermissionDenied =>
      'Åtkomst nekad — tillåt Lotti i din hälsoapp';

  @override
  String get settingsHealthImportStatusRunning => 'Importerar…';

  @override
  String get settingsHealthImportStatusUnsupportedType =>
      'Den här datatypen stöds inte längre';

  @override
  String get settingsHealthImportSubtitle =>
      'Importera från Apple Hälsa eller Health Connect';

  @override
  String get settingsHealthImportTitle => 'Hälsoimport';

  @override
  String get settingsHealthImportToDate => 'Slut';

  @override
  String get settingsHealthImportUnavailable =>
      'Hälsodata finns bara på iOS och Android';

  @override
  String get settingsHealthImportWorkout => 'Träningspass';

  @override
  String get settingsHealthImportWorkoutDescription =>
      'Träningspass med distans och förbrukad energi';

  @override
  String get settingsKeyboardShortcutsSubtitle =>
      'Lär dig tangentbordskombinationerna för snabbare navigering och redigering på skrivbordet';

  @override
  String get settingsKeyboardShortcutsTitle => 'Tangentbordsgenvägar';

  @override
  String get settingsLabelsCategoriesAdd => 'Lägg till kategori';

  @override
  String get settingsLabelsCategoriesHeading => 'Tillämpliga kategorier';

  @override
  String get settingsLabelsCategoriesNone => 'Gäller för alla kategorier';

  @override
  String get settingsLabelsCategoriesRemoveTooltip => 'Ta bort';

  @override
  String get settingsLabelsColorHeading => 'Färg';

  @override
  String get settingsLabelsColorSubheading => 'Snabba förinställningar';

  @override
  String get settingsLabelsCreateTitle => 'Skapa etikett';

  @override
  String get settingsLabelsDeleteConfirmAction => 'Radera';

  @override
  String settingsLabelsDeleteConfirmMessage(Object labelName) {
    return 'Är du säker på att du vill radera \"$labelName\"? Uppgifter med denna etikett förlorar tilldelningen.';
  }

  @override
  String get settingsLabelsDeleteConfirmTitle => 'Ta bort etiketten';

  @override
  String settingsLabelsDeleteSuccess(Object labelName) {
    return 'Etikett \"$labelName\" borttagen';
  }

  @override
  String get settingsLabelsDescriptionHint =>
      'Förklara när du ska applicera denna etikett';

  @override
  String get settingsLabelsDescriptionLabel => 'Beskrivning (valfritt)';

  @override
  String get settingsLabelsEditTitle => 'Redigera etikett';

  @override
  String get settingsLabelsEmptyState => 'Inga etiketter än';

  @override
  String get settingsLabelsEmptyStateHint =>
      'Tryck på +-knappen för att skapa din första etikett.';

  @override
  String get settingsLabelsErrorLoading =>
      'Misslyckades med att ladda etiketter';

  @override
  String get settingsLabelsNameHint => 'Bugg, frisättningsblockerare, synk...';

  @override
  String get settingsLabelsNameLabel => 'Etikettnamn';

  @override
  String settingsLabelsNoMatchCreate(String query) {
    return 'Skapa etiketten \"$query\"';
  }

  @override
  String settingsLabelsNoMatchQuery(String query) {
    return 'Inga etiketter matchar \"$query\"';
  }

  @override
  String get settingsLabelsPrivateDescription =>
      'Endast synligt när privata bidrag visas';

  @override
  String get settingsLabelsPrivateTitle => 'Privat';

  @override
  String get settingsLabelsSearchHint => 'Söketiketter...';

  @override
  String get settingsLabelsSubtitle =>
      'Organisera uppgifter med färgade etiketter';

  @override
  String get settingsLabelsTitle => 'Etiketter';

  @override
  String settingsLabelsUsageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppgifter',
      one: '1 uppgift',
    );
    return '$_temp0';
  }

  @override
  String get settingsLoggingDomainsSubtitle =>
      'Kontrollera vilka domäner som skriver till loggen';

  @override
  String get settingsLoggingDomainsTitle => 'Loggningsdomäner';

  @override
  String get settingsLoggingGlobalToggle => 'Aktivera loggning';

  @override
  String get settingsLoggingGlobalToggleSubtitle =>
      'Huvudreglage för all loggning';

  @override
  String get settingsLoggingSlowQueries => 'Långsamma databasfrågor';

  @override
  String get settingsLoggingSlowQueriesSubtitle =>
      'Skriver långsamma frågor till slow_queries-YYYY-MM-DD.log';

  @override
  String get settingsMaintenanceOnboardingAnimationGallerySubtitle =>
      'Jämför välkomstanimationer + koppla sida live (felsökning)';

  @override
  String get settingsMaintenanceOnboardingAnimationGalleryTitle =>
      'Introduktionsanimationsgalleri';

  @override
  String get settingsMaintenanceOnboardingWelcomeSubtitle =>
      'Förhandsgranska FTUE-välkomsten + leverantörsrutor (felsökning)';

  @override
  String get settingsMaintenanceOnboardingWelcomeTitle =>
      'Visa onboarding-välkomst';

  @override
  String get settingsMaintenanceTitle => 'Underhåll';

  @override
  String get settingsManualLanguageCzechTitle => 'Tjeckiska';

  @override
  String get settingsManualLanguageDanishTitle => 'Dansk';

  @override
  String get settingsManualLanguageDutchTitle => 'Nederländska';

  @override
  String get settingsManualLanguageEnglishTitle => 'Engelska';

  @override
  String get settingsManualLanguageFollowSystemSubtitle =>
      'Använd ditt enhetsspråk när manualen stöder det; annars använd engelska.';

  @override
  String get settingsManualLanguageFollowSystemTitle => 'Följ systemet';

  @override
  String get settingsManualLanguageFrenchTitle => 'Franska';

  @override
  String get settingsManualLanguageGermanTitle => 'Tyska';

  @override
  String get settingsManualLanguageItalianTitle => 'Italienska';

  @override
  String get settingsManualLanguagePortugueseTitle => 'Portugisiska';

  @override
  String get settingsManualLanguageRomanianTitle => 'Rumänska';

  @override
  String get settingsManualLanguageSpanishTitle => 'Spanska';

  @override
  String get settingsManualLanguageSwedishTitle => 'Svenska';

  @override
  String get settingsManualLanguageTitle => 'Språk';

  @override
  String get settingsMatrixAcceptVerificationLabel =>
      'Annan enhet visar emojis, fortsätt';

  @override
  String get settingsMatrixCancel => 'Avbryt';

  @override
  String get settingsMatrixContinueVerificationLabel =>
      'Acceptera på annan enhet för att fortsätta';

  @override
  String get settingsMatrixDiagnosticCopied =>
      'Diagnostisk information kopierad till skrivplatta';

  @override
  String get settingsMatrixDiagnosticCopyButton => 'Kopiera till urklipp';

  @override
  String get settingsMatrixDiagnosticDialogTitle =>
      'Diagnostisk information för synk';

  @override
  String get settingsMatrixDiagnosticShowButton => 'Tekniska detaljer';

  @override
  String get settingsMatrixLastUpdated => 'Senast uppdaterad:';

  @override
  String get settingsMatrixMaintenanceSubtitle =>
      'Matrix-underhåll och återställning';

  @override
  String get settingsMatrixMaintenanceTitle => 'Underhåll';

  @override
  String get settingsMatrixMetrics => 'Synkroniseringsmått';

  @override
  String get settingsMatrixNextPage => 'Nästa sida';

  @override
  String get settingsMatrixPreviousPage => 'Föregående sida';

  @override
  String get settingsMatrixSentMessagesLabel => 'Skickade meddelanden:';

  @override
  String settingsMatrixSentMessageType(String eventType) {
    return 'Skickad ($eventType)';
  }

  @override
  String get settingsMatrixStartVerificationLabel => 'Starta verifiering';

  @override
  String get settingsMatrixStatsTitle => 'Matrix-statistik';

  @override
  String get settingsMatrixTitle => 'Synkroniseringsinställningar';

  @override
  String get settingsMatrixVerificationCancelledLabel =>
      'Avbrutet på annan enhet...';

  @override
  String get settingsMatrixVerificationSuccessConfirm => 'Fattar';

  @override
  String get settingsMatrixVerifyLabel => 'Verifiera';

  @override
  String get settingsMeasurableAggregationHelper =>
      'Hur dagens poster kombineras på diagram';

  @override
  String get settingsMeasurableAggregationLabel => 'Standardaggregeringstyp';

  @override
  String get settingsMeasurableChoiceAdd => 'Lägg till val';

  @override
  String settingsMeasurableChoiceArchive(String title) {
    return 'Arkivera $title';
  }

  @override
  String get settingsMeasurableChoiceNameHint => 'Namn på valet';

  @override
  String get settingsMeasurableChoiceNameRequired =>
      'Ge det här valet ett namn';

  @override
  String settingsMeasurableChoiceReorder(String title) {
    return 'Flytta $title';
  }

  @override
  String settingsMeasurableChoiceRestore(String title) {
    return 'Återställ $title';
  }

  @override
  String get settingsMeasurableChoicesArchivedDescription =>
      'Dolda vid registrering; poster som använde dem visar fortfarande sitt namn.';

  @override
  String get settingsMeasurableChoicesArchivedTitle => 'Arkiverade val';

  @override
  String get settingsMeasurableChoicesDescription =>
      'När du registrerar väljer du ett av dem. Byt namn eller ordning när som helst – redan registrerade poster behåller sitt val.';

  @override
  String get settingsMeasurableChoicesRequired => 'Lägg till minst ett val';

  @override
  String get settingsMeasurableChoicesTitle => 'Valmöjligheter';

  @override
  String get settingsMeasurableDeleteTooltip => 'Ta bort mätbar typ';

  @override
  String get settingsMeasurableDescriptionLabel => 'Beskrivning (valfritt)';

  @override
  String get settingsMeasurableDetailsLabel => 'Redigera mätbar';

  @override
  String get settingsMeasurableNameLabel => 'Mätbart namn';

  @override
  String get settingsMeasurablePrivateLabel => 'Privat: ';

  @override
  String get settingsMeasurableSaveLabel => 'Spara';

  @override
  String get settingsMeasurablesCreateTitle => 'Skapa mätbart';

  @override
  String get settingsMeasurablesEmptyState => 'Inga mätbara faktorer än';

  @override
  String get settingsMeasurablesEmptyStateHint =>
      'Mätvärden är sådant du följer över tid — vikt, vatten, steg eller ett val för hur utvilad du känner dig.';

  @override
  String get settingsMeasurablesErrorLoading => 'Fellastningsmätbara';

  @override
  String settingsMeasurablesNoMatchQuery(String query) {
    return 'Inga mätbara värden matchar \"$query\"';
  }

  @override
  String get settingsMeasurablesSearchHint => 'Sök mätbara saker...';

  @override
  String get settingsMeasurablesSubtitle => 'Konfigurera mätbara datatyper';

  @override
  String get settingsMeasurablesTitle => 'Mätbara egenskaper';

  @override
  String get settingsMeasurableUnitLabel => 'Enhetsförkortning (valfritt)';

  @override
  String get settingsMeasurableValueKindChoice => 'Val';

  @override
  String get settingsMeasurableValueKindHelper =>
      'Ett tal med enhet, eller ett av de val du själv definierar';

  @override
  String get settingsMeasurableValueKindLabel => 'Registreras som';

  @override
  String get settingsMeasurableValueKindNumber => 'Tal';

  @override
  String get settingsNotificationsAgentCopyDescription =>
      'En mål- eller kontaktvarning använder orden från agentens banner i stället för en fast rad. Den kan nämna detaljer och visas på låsskärmen.';

  @override
  String get settingsNotificationsAgentCopyTitle =>
      'Varningar med agentens egna ord';

  @override
  String get settingsNotificationsAllowTitle => 'Tillåt aviseringar';

  @override
  String get settingsNotificationsBadgeDescription =>
      'Visar på appikonen hur många uppgifter som pågår.';

  @override
  String get settingsNotificationsBadgeTitle => 'Antal uppgifter på appikonen';

  @override
  String get settingsNotificationsCheckInRemindersDescription =>
      'När det är dags att höra av dig till någon.';

  @override
  String get settingsNotificationsCheckInRemindersTitle => 'Kontaktpåminnelser';

  @override
  String get settingsNotificationsExplanation =>
      'Varningar kommer via enhetens aviseringar. Välj vilka som är värda en avisering. Allt utom vanepåminnelser hamnar också under Notiser i Lotti.';

  @override
  String get settingsNotificationsGoalAlertsDescription =>
      'När ett mål kommer ur kurs.';

  @override
  String get settingsNotificationsGoalAlertsTitle => 'Målvarningar';

  @override
  String get settingsNotificationsHabitAutoCompletionsDescription =>
      'När Lotti bockar av en vana åt dig utifrån dina data.';

  @override
  String get settingsNotificationsHabitAutoCompletionsTitle =>
      'Automatiskt avbockade vanor';

  @override
  String get settingsNotificationsHabitRemindersDescription =>
      'Vid den tid du ställt in för en vana.';

  @override
  String get settingsNotificationsHabitRemindersTitle => 'Vanepåminnelser';

  @override
  String get settingsNotificationsKindsHeading => 'Avisera mig om';

  @override
  String get settingsNotificationsKindsNote =>
      'Att stänga av en typ stoppar bara dess varningar. Dess poster finns kvar under Notiser, utom vanepåminnelser, som inte har någon post där.';

  @override
  String get settingsNotificationsSubtitle =>
      'Vilka varningar som når dig som aviseringar';

  @override
  String get settingsNotificationsSyncConflictsDescription =>
      'När en post har redigerats på två enheter och behöver din granskning.';

  @override
  String get settingsNotificationsSyncConflictsTitle => 'Synkkonflikter';

  @override
  String get settingsNotificationsTaskSuggestionsDescription =>
      'När en agent har förslag på en uppgift, eller en uppgift är försenad.';

  @override
  String get settingsNotificationsTaskSuggestionsTitle => 'Uppgiftsförslag';

  @override
  String get settingsNotificationsTitle => 'Aviseringar';

  @override
  String get settingsNotificationsWordingHeading => 'Formulering';

  @override
  String get settingsOnboardingActionSubtitle =>
      'Öppna välkomstflödet igen – koppla upp din AI-hjärna och skapa en uppgift';

  @override
  String get settingsOnboardingMetricsSubtitle =>
      'FTUE-tratten — installation, aktivering, retention (felsökning)';

  @override
  String get settingsOnboardingMetricsTitle => 'Onboarding-mått';

  @override
  String get settingsOnboardingReplayTitle => 'Spela upp introduktionen igen';

  @override
  String get settingsOnboardingStartTitle => 'Börja onboarding';

  @override
  String get settingsOnboardingStatusActivated =>
      'Du har skapat din första AI-uppgift';

  @override
  String get settingsOnboardingStatusLoading => 'Laddar...';

  @override
  String get settingsOnboardingStatusNotActivated => 'Inte påbörjad än';

  @override
  String get settingsOnboardingStatusTitle => 'Status';

  @override
  String get settingsOnboardingSubtitle =>
      'Spela upp välkomstflödet när som helst';

  @override
  String get settingsOnboardingTestResetConfirm => 'Återställ';

  @override
  String get settingsOnboardingTestResetConfirmQuestion =>
      'Tydlig onboarding-historik och mätvärden? Befintliga Daily OS-planer finns kvar, så använd en ren profil för att testa den kompletta första genomgången av Daily OS.';

  @override
  String get settingsOnboardingTestResetSubtitle =>
      'Tydlig prompthistorik och mätvärden; befintliga Daily OS-planer finns kvar (felsökning)';

  @override
  String get settingsOnboardingTestResetTitle =>
      'Återställ onboarding-teststatus';

  @override
  String get settingsOnboardingTitle => 'Onboarding';

  @override
  String get settingsOptionsTitle => 'Alternativ';

  @override
  String get settingsPreferencesSubtitle =>
      'Tematisering, animationer, aviseringar, tal och genvägar';

  @override
  String get settingsPreferencesTitle => 'Preferenser';

  @override
  String get settingsResetGeminiConfirm => 'Återställ';

  @override
  String get settingsResetGeminiConfirmQuestion =>
      'Detta visar Gemini-inställningsdialogen igen. Fortsätta?';

  @override
  String get settingsResetGeminiSubtitle =>
      'Visa Gemini AI-inställningsdialogen igen';

  @override
  String get settingsResetGeminiTitle =>
      'Återställ Gemini-inställningsdialogen';

  @override
  String get settingsResetHintsConfirm => 'Bekräfta';

  @override
  String get settingsResetHintsConfirmQuestion =>
      'Återställa ledtrådar i appen som visas i hela appen?';

  @override
  String settingsResetHintsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Återställ $count ledtrådar',
      one: 'Återställ en ledtråd',
      zero: 'Återställ noll ledtrådar',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetHintsSubtitle =>
      'Tydliga engångstips och introduktionstips';

  @override
  String get settingsResetHintsTitle => 'Återställ tips i appen';

  @override
  String get settingsSaveFailedToast => 'Dina ändringar kunde inte sparas';

  @override
  String get settingsSectionsIntro =>
      'Varje sektion du aktiverar får sin egen plats i navigeringen. Att stänga av den döljer den bara – inget av det du har registrerat raderas.';

  @override
  String get settingsSectionsSubtitle =>
      'Välj vilka delar av Lotti du använder';

  @override
  String get settingsSectionsTitle => 'Sektioner';

  @override
  String get settingsSpeechDictionaryAllCategories => 'Alla kategorier';

  @override
  String get settingsSpeechDictionaryCategoriesChoose => 'Välj kategorier';

  @override
  String get settingsSpeechDictionaryCategoriesDescription =>
      'Använd termen bara för inspelningar i de här kategorierna, så att fackord inte smyger sig in i orelaterade transkriptioner. Utan val gäller den överallt.';

  @override
  String get settingsSpeechDictionaryCategoriesHeading => 'Kategorier';

  @override
  String get settingsSpeechDictionaryCreateTitle => 'Lägg till term';

  @override
  String settingsSpeechDictionaryDeleteConfirmMessage(String term) {
    return '”$term” används inte längre för att rätta transkriptioner.';
  }

  @override
  String get settingsSpeechDictionaryDeleteConfirmTitle => 'Ta bort term';

  @override
  String settingsSpeechDictionaryDeleteSuccess(String term) {
    return 'Termen ”$term” togs bort';
  }

  @override
  String get settingsSpeechDictionaryEditTitle => 'Redigera term';

  @override
  String get settingsSpeechDictionaryEmptyState => 'Inga termer än';

  @override
  String get settingsSpeechDictionaryEmptyStateHint =>
      'Lägg till namn, platser och fackord som taligenkänningen stavar fel.';

  @override
  String get settingsSpeechDictionaryErrorEmpty => 'Ange en term';

  @override
  String get settingsSpeechDictionaryErrorLoading =>
      'Det gick inte att läsa in ordlistan';

  @override
  String get settingsSpeechDictionaryMisheardDescription =>
      'Stavningar som termen ofta blir, åtskilda med semikolon. De hjälper korrigeringssteget att känna igen den, som ändå avgör utifrån sammanhanget.';

  @override
  String get settingsSpeechDictionaryMisheardHeading => 'Felhört som';

  @override
  String get settingsSpeechDictionaryMisheardHint =>
      'Cuban Eddies; Cooper Netties';

  @override
  String settingsSpeechDictionaryNoMatchCreate(String query) {
    return 'Lägg till ”$query”';
  }

  @override
  String settingsSpeechDictionaryNoMatchQuery(String query) {
    return 'Inga termer matchar ”$query”';
  }

  @override
  String get settingsSpeechDictionarySearchHint => 'Sök termer…';

  @override
  String get settingsSpeechDictionarySubtitle =>
      'Namn, platser och fackord för transkribering';

  @override
  String get settingsSpeechDictionaryTermHint => 'Kubernetes';

  @override
  String get settingsSpeechDictionaryTermLabel => 'Term';

  @override
  String get settingsSpeechDictionaryTitle => 'Röstordlista';

  @override
  String get settingsSpeechSubtitle => 'Röst och högläsning';

  @override
  String get settingsSpeechTitle => 'Tal';

  @override
  String get settingsSyncConflictsSubtitle => 'Lös synkkonflikter';

  @override
  String get settingsSyncNodeProfileCapabilitiesEmpty =>
      'Ingen upptäckt — automatisk utlösning av synkroniserad ljudinferens riktar inte in sig på denna enhet.';

  @override
  String get settingsSyncNodeProfileCapabilitiesLabel =>
      'Upptäckta AI-förmågor';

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
      'Synligt för dina andra enheter när du väljer vilken du ska fästa en profil på.';

  @override
  String get settingsSyncNodeProfileDisplayNameLabel => 'Enhetens visningsnamn';

  @override
  String get settingsSyncNodeProfileKnownNodesEmpty =>
      'Inga andra enheter har ännu publicerat en profil.';

  @override
  String get settingsSyncNodeProfileKnownNodesTitle => 'Kända synkenheter';

  @override
  String get settingsSyncNodeProfileSaveButton => 'Spara';

  @override
  String get settingsSyncNodeProfileSubtitle => 'Enhetsnamn och funktioner';

  @override
  String get settingsSyncNodeProfileTitle => 'Den här enheten';

  @override
  String get settingsSyncOutboxTitle => 'Synkutkorg';

  @override
  String get settingsSyncStatsSubtitle => 'Inspektera synkpipeline-metrik';

  @override
  String get settingsSyncSubtitle => 'Konfigurera synk och visa statistik';

  @override
  String get settingsSystemHealthSubtitle =>
      'Analysera de senaste loggarna och kopiera en delbar rapport';

  @override
  String get settingsSystemHealthTitle => 'Systemstatus';

  @override
  String get settingsThemingAutomatic => 'Automatisk';

  @override
  String get settingsThemingDark => 'Mörkt utseende';

  @override
  String get settingsThemingLight => 'Ljust utseende';

  @override
  String get settingsThemingSubtitle => 'Anpassa appens utseende och teman';

  @override
  String get settingsThemingTitle => 'Tematisering';

  @override
  String get settingsTreeCategoryEmptyBody =>
      'Välj en underinställning till vänster.';

  @override
  String get settingsTreeEmptyStateBody =>
      'Välj en sektion till vänster för att börja.';

  @override
  String get settingsTreeResizeHandleLabel =>
      'Ändra storlek på inställningsträdet';

  @override
  String get settingsTreeRootCrumb => 'Inställningar';

  @override
  String get settingsWhatsNewSubtitle =>
      'Se de senaste uppdateringarna och funktionerna';

  @override
  String get settingsWhatsNewTitle => 'Vad är nytt';

  @override
  String get settingsYearInSpaceSubtitle => 'Flyg genom ditt senaste år i 3D';

  @override
  String get sherpaAllFamilies => 'Alla familjer';

  @override
  String sherpaCatalogMatches(int count, int total) {
    return '$count av $total modeller';
  }

  @override
  String sherpaDeleteModel(String model) {
    return 'Ta bort $model från den här enheten';
  }

  @override
  String get sherpaDownloadAction => 'Ladda ner';

  @override
  String sherpaDownloadModel(String model) {
    return 'Ladda ner $model';
  }

  @override
  String get sherpaInstalledModelsTitle => 'Installerade modeller';

  @override
  String get sherpaInstallingModel => 'Installerar modell';

  @override
  String get sherpaLanguageCantonese => 'Kantonesiska';

  @override
  String get sherpaModelCatalogTitle => 'Modellkatalog';

  @override
  String get sherpaModelConfigurationError =>
      'Modellen har laddats ner, men dess konfiguration kunde inte sparas.';

  @override
  String get sherpaModelError => 'Modellåtgärden misslyckades. Försök igen.';

  @override
  String get sherpaModelFamily => 'Modellfamilj';

  @override
  String get sherpaModelInstalled => 'Nedladdad';

  @override
  String get sherpaModelNotInstalled =>
      'Ladda ner en modell på den här enheten';

  @override
  String sherpaModelSizeGB(String size) {
    return '$size GB · Flerspråkig';
  }

  @override
  String sherpaModelSizeMB(String size) {
    return '$size MB · Flerspråkig';
  }

  @override
  String get sherpaProviderDescription =>
      'Transkribera på den här enheten utan server. Ladda ner en modell och välj den sedan i din inferensprofil.';

  @override
  String get sidebarActiveSectionTitle => 'Aktivitet';

  @override
  String get sidebarActivityCollapseTooltip => 'Fäll ihop aktivitet';

  @override
  String get sidebarActivityExpandTooltip => 'Fäll ut aktivitet';

  @override
  String get sidebarAudioRecordingStatusLabel => 'Inspelning';

  @override
  String get sidebarRunningTimerLabel => 'Pågående timer';

  @override
  String get sidebarRunningTimerStopTooltip => 'Stoppa timer';

  @override
  String get sidebarTimerStatusLabel => 'Timer';

  @override
  String get sidebarToggleCollapseLabel => 'Fäll ihop sidofältet';

  @override
  String get sidebarToggleExpandLabel => 'Fäll ut sidofältet';

  @override
  String sidebarWakesActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktiva',
      one: '1 aktiv',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesCancelTooltip => 'Avbryt agent';

  @override
  String get sidebarWakesHeader => 'Agenter';

  @override
  String get sidebarWakesNow => 'nu';

  @override
  String get sidebarWakesOpenList => 'Öppna lista';

  @override
  String get sidebarWakesOpenTask => 'Öppna uppgift';

  @override
  String sidebarWakesQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count köade',
      one: '1 köad',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesQueuedLabel => 'Köad';

  @override
  String get sidebarWakesWorkingLabel => 'Arbetar';

  @override
  String get skillsSectionTitle => 'Färdigheter';

  @override
  String get socialImportAddFile => 'Lägg till en fil till';

  @override
  String get socialImportAnother => 'Importera en export till';

  @override
  String get socialImportBrokenBody =>
      'Enheten kunde inte spara en fil. Kontrollera att det finns tillräckligt med ledigt utrymme och fortsätt sedan. Inget importeras två gånger.';

  @override
  String get socialImportBrokenTitle => 'Importen stannade';

  @override
  String get socialImportCanLeave =>
      'Du kan lämna den här sidan. Importen fortsätter.';

  @override
  String get socialImportCategory => 'Kategori (valfritt)';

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

    return 'Inlägg per år, $from till $to. Flest $year: $countString.';
  }

  @override
  String get socialImportChooseFiles => 'Välj ZIP-filer';

  @override
  String get socialImportChooseOther => 'Välj en annan fil';

  @override
  String get socialImportCityCredit => 'Ortnamn: GeoNames, CC BY 4.0';

  @override
  String get socialImportDamagedBody =>
      'Nedladdningen kan vara ofullständig. Ladda ner exporten igen och välj sedan den nya filen.';

  @override
  String get socialImportDamagedTitle => 'Den här filen går inte att läsa';

  @override
  String socialImportDeletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString inlägg som du har raderat förblir raderade.',
      one: '1 inlägg som du har raderat förblir raderat.',
    );
    return '$_temp0';
  }

  @override
  String get socialImportDeleteZips =>
      'Nu kan du radera ZIP-filerna. Lotti har egna kopior av fotona och videorna.';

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
      other: '$countString poster kunde inte sparas',
      one: '1 post kunde inte sparas',
    );
    return '$_temp0';
  }

  @override
  String get socialImportFilesTitle => '2. Lägg till filerna här';

  @override
  String get socialImportGoOn => 'Fortsätt';

  @override
  String get socialImportGoToBeginning => 'Gå till början';

  @override
  String get socialImportHtmlBody =>
      'Lotti kan bara läsa JSON-formatet. Be om exporten igen och välj JSON som format.';

  @override
  String get socialImportHtmlTitle => 'Den här exporten är i HTML';

  @override
  String socialImportJoined(String date) {
    return 'Du gick med den $date. Det blir början på din tidslinje.';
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
          '$countString inlägg finns redan här. Dina anteckningar, foton och ändringar förblir som de är.',
      one: '1 inlägg finns redan här. Dina anteckningar, foton och ändringar förblir som de är.',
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
      other: '$countString objekt kunde inte importeras',
      one: '1 objekt kunde inte importeras',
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
      other: '$countString inlägg visar sina gilla-markeringar',
      one: '1 inlägg visar sina gilla-markeringar',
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
      other: '$countString foton eller videor finns inte i exporten',
      one: '1 foto eller video finns inte i exporten',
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
      other: '$countString nya inlägg',
      one: '1 nytt inlägg',
    );
    return '$_temp0';
  }

  @override
  String get socialImportNothingNew =>
      'Allt i den här exporten finns redan här';

  @override
  String get socialImportPartBody =>
      'Inläggen nämner dem, men de finns inte i de här filerna. Din export kom troligen i flera delar. Lägg till de andra, eller importera utan dem.';

  @override
  String socialImportPartTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString foton och videor saknas',
      one: '1 foto eller video saknas',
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
      other: '$countString foton',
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
      other: '$countString inlägg har en plats',
      one: '1 inlägg har en plats',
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
      other: '$countString inlägg',
      one: '1 inlägg',
    );
    return '$_temp0';
  }

  @override
  String get socialImportPrivacy =>
      'Filerna läses på den här enheten. Importerade inlägg synkas sedan till dina egna enheter, som alla dina poster. De skickas inte till någon AI.';

  @override
  String socialImportProgress(int total, String year) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'av $totalString. Nu vid $year.';
  }

  @override
  String get socialImportReading => 'Läser din export…';

  @override
  String get socialImportShowInLogbook => 'Visa i loggboken';

  @override
  String socialImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importera $countString inlägg',
      one: 'Importera 1 inlägg',
    );
    return '$_temp0';
  }

  @override
  String get socialImportStep1Body =>
      'Din information och behörigheter, och sedan exportera din information.';

  @override
  String get socialImportStep1Title => 'Öppna Kontocenter';

  @override
  String get socialImportStep2Body =>
      'Välj även dina händelser för Instagram. HTML-formatet kan inte läsas.';

  @override
  String get socialImportStep2Title => 'Välj inlägg, och JSON som format';

  @override
  String get socialImportStep3Body =>
      'Det kan ta timmar eller dagar. Ladda sedan ner ZIP-filerna.';

  @override
  String get socialImportStep3Title => 'Vänta på mejlet';

  @override
  String get socialImportStepsTitle =>
      '1. Hämta din export från Facebook eller Instagram';

  @override
  String get socialImportStop => 'Stoppa importen';

  @override
  String socialImportStoppedBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString återstår. Inget importeras två gånger, så du kan fortsätta när som helst.';
  }

  @override
  String get socialImportStopping => 'Stoppar…';

  @override
  String socialImportStoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exporten har $countString händelser',
      one: 'Exporten har 1 händelse',
    );
    return '$_temp0';
  }

  @override
  String get socialImportSubtitle => 'Hämta in gamla inlägg i din tidslinje';

  @override
  String get socialImportTitle => 'Importera sociala medier';

  @override
  String socialImportUndated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString inlägg saknar datum',
      one: '1 inlägg saknar datum',
    );
    return '$_temp0';
  }

  @override
  String get socialImportUnknownBody =>
      'Det här ser inte ut som en export från Facebook, Instagram eller X. Kontrollera att du valde rätt fil.';

  @override
  String get socialImportUnknownTitle => 'Inga inlägg hittades';

  @override
  String socialImportUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString foton eller videor går inte att läsa',
      one: '1 foto eller video går inte att läsa',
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
      other: '$countString videor',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get socialImportXStep1Body =>
      'Ditt konto, och sedan Ladda ned ett arkiv med dina data.';

  @override
  String get socialImportXStep1Title => 'Öppna Inställningar och integritet';

  @override
  String get socialImportXStep2Body =>
      'X ber om ditt lösenord och kan skicka en kod till dig.';

  @override
  String get socialImportXStep2Title =>
      'Bekräfta att det är du och begär arkivet';

  @override
  String get socialImportXStep3Body =>
      'X skickar ett mejl och en avisering när arkivet är klart. Det kan ta ett dygn eller längre. Ladda sedan ner ZIP-filen.';

  @override
  String get socialImportXStep3Title => 'Vänta på beskedet';

  @override
  String get socialImportXStepsTitle => 'Eller hämta ditt arkiv från X';

  @override
  String get socialImportYourFiles => 'Dina filer';

  @override
  String get socialPostAddLikes => 'Lägg till gilla-markeringar';

  @override
  String socialPostJoined(String platform) {
    return 'Du gick med i $platform';
  }

  @override
  String socialPostLikes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString gilla-markeringar',
      one: '1 gilla-markering',
    );
    return '$_temp0';
  }

  @override
  String get socialPostLikesHint =>
      'Alla reaktioner tillsammans. Lämna tomt om du inte vet.';

  @override
  String get socialPostLikesInvalid => 'Skriv ett heltal.';

  @override
  String get socialPostLikesTitle => 'Gilla-markeringar';

  @override
  String socialPostStory(String platform) {
    return '$platform-händelse';
  }

  @override
  String socialPostWith(String names) {
    return 'med $names';
  }

  @override
  String get speechLanguageAfrikaans => 'Afrikaans';

  @override
  String get speechLanguageAlbanian => 'Albanska';

  @override
  String get speechLanguageAmharic => 'Amhariska';

  @override
  String get speechLanguageArmenian => 'Armeniska';

  @override
  String get speechLanguageAssamese => 'Assamesiska';

  @override
  String get speechLanguageAzerbaijani => 'Azerbajdzjanska';

  @override
  String get speechLanguageBashkir => 'Basjkiriska';

  @override
  String get speechLanguageBelarusian => 'Belarusiska';

  @override
  String get speechLanguageBosnian => 'Bosniska';

  @override
  String get speechLanguageBurmese => 'Burmesiska';

  @override
  String get speechLanguageChineseSimplified => 'Förenklad kinesiska';

  @override
  String get speechLanguageChineseTraditional => 'Traditionell kinesiska';

  @override
  String get speechLanguageGeorgian => 'Georgiska';

  @override
  String get speechLanguageGujarati => 'Gujarati';

  @override
  String get speechLanguageIcelandic => 'Isländska';

  @override
  String get speechLanguageKannada => 'Kannada';

  @override
  String get speechLanguageKazakh => 'Kazakiska';

  @override
  String get speechLanguageKhmer => 'Kambodjanska';

  @override
  String get speechLanguageKurdishKurmanji => 'Kurdiska (Kurmancî)';

  @override
  String get speechLanguageKurdishSorani => 'Kurdiska (Soranî)';

  @override
  String get speechLanguageKyrgyz => 'Kirgiziska';

  @override
  String get speechLanguageLao => 'Laotiska';

  @override
  String get speechLanguageMacedonian => 'Makedonska';

  @override
  String get speechLanguageMalay => 'Malajiska';

  @override
  String get speechLanguageMalayalam => 'Malayalam';

  @override
  String get speechLanguageMarathi => 'Marathi';

  @override
  String get speechLanguageMongolian => 'Mongoliska';

  @override
  String get speechLanguageNorwegianBokmal => 'Norskt bokmål';

  @override
  String get speechLanguageNorwegianNynorsk => 'Nynorska';

  @override
  String get speechLanguageOdia => 'Oriya';

  @override
  String get speechLanguagePersian => 'Persiska';

  @override
  String get speechLanguagePunjabi => 'Punjabi';

  @override
  String get speechLanguageSerbianCyrillic => 'Serbiska (kyrilliska)';

  @override
  String get speechLanguageSerbianLatin => 'Serbiska (latinska)';

  @override
  String get speechLanguageSinhala => 'Singalesiska';

  @override
  String get speechLanguageTajik => 'Tadzjikiska';

  @override
  String get speechLanguageTamil => 'Tamil';

  @override
  String get speechLanguageTatar => 'Tatariska';

  @override
  String get speechLanguageTelugu => 'Telugu';

  @override
  String get speechLanguageTurkmen => 'Turkmeniska';

  @override
  String get speechLanguageUrdu => 'Urdu';

  @override
  String get speechLanguageUzbekCyrillic => 'Uzbekiska (kyrilliska)';

  @override
  String get speechLanguageUzbekLatin => 'Uzbekiska (latinska)';

  @override
  String get speechModalSelectLanguage => 'Välj språk';

  @override
  String get speechModalTitle => 'Taligenkänning';

  @override
  String get speechNoAudioRecorded => 'Inget ljud spelades in. Försök igen.';

  @override
  String get speechSettingsAutoPrepareChatAudio =>
      'Förbered chattljud automatiskt';

  @override
  String get speechSettingsChatAudioDescription =>
      'Förbered nya chattsvar på den här enheten så att uppspelningen börjar snabbare. Ljudet spelas bara upp när du trycker på spela upp.';

  @override
  String get speechSettingsChatAudioLabel => 'Chattljud';

  @override
  String speechSettingsCloudVoiceChanged(String language, String voice) {
    return 'Röst för $language: $voice';
  }

  @override
  String get speechSettingsCloudVoiceChosenTag => 'Ditt val';

  @override
  String speechSettingsCloudVoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count röster',
      one: '1 röst',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCloudVoiceDefaultTag => 'Standard';

  @override
  String speechSettingsCloudVoiceInUse(String voice) {
    return 'Används: $voice';
  }

  @override
  String speechSettingsCloudVoiceListen(String voice) {
    return 'Lyssna på $voice';
  }

  @override
  String get speechSettingsCloudVoicePickerHint =>
      'Tryck på en röst för att höra och använda den.';

  @override
  String get speechSettingsCloudVoicePreviousTag => 'Föregående';

  @override
  String get speechSettingsCloudVoiceSample =>
      'Hej! Så här låter jag när jag läser upp dina sammanfattningar.';

  @override
  String get speechSettingsCloudVoicesDescription =>
      'Varje språk läses upp med rösten som visas. Tryck för att höra eller byta den.';

  @override
  String get speechSettingsCloudVoicesFewerLanguages => 'Färre språk';

  @override
  String speechSettingsCloudVoiceSheetTitle(String language) {
    return 'Röst: $language';
  }

  @override
  String get speechSettingsCloudVoicesLabel => 'Molnröster';

  @override
  String get speechSettingsCloudVoicesLoading => 'Läser in röster';

  @override
  String get speechSettingsCloudVoicesNone =>
      'Uppläsning använder rösten på enheten. Välj en uppläsningsmodell i en inferensprofil för att använda en molnröst.';

  @override
  String speechSettingsCloudVoicesOtherLanguages(int count) {
    return 'Andra språk ($count)';
  }

  @override
  String get speechSettingsCloudVoicesRetry => 'Försök igen';

  @override
  String get speechSettingsCloudVoicesUnavailable =>
      'Rösterna kunde inte läsas in. Kontrollera anslutningen och leverantörens API-nyckel.';

  @override
  String speechSettingsCloudVoicesWithChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count har flera röster att välja mellan',
      one: '1 har flera röster att välja mellan',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCoachSoundDescription =>
      'I frågorna för ett nytt mål och i ”Gå igenom mål” ställer din coach varje fråga högt. Det är reglaget ”Ljud” högst upp i en session.';

  @override
  String get speechSettingsCoachSoundLabel => 'Sessioner med din coach';

  @override
  String get speechSettingsCoachSoundTitle => 'Ställ en sessions frågor högt';

  @override
  String get speechSettingsModelDescription => 'Talmodell på enheten';

  @override
  String speechSettingsModelDownloadSize(String size) {
    return '$size · hämtas en gång, första gången du låter läsa upp';
  }

  @override
  String get speechSettingsModelLabel => 'Modell';

  @override
  String get speechSettingsRecommendedBadge => 'Rekommenderas';

  @override
  String get speechSettingsSpeedDescription =>
      'Hur snabbt sammanfattningar läses';

  @override
  String get speechSettingsSpeedLabel => 'Läshastighet';

  @override
  String get speechSettingsVoiceDescription => 'För profiler utan molnröst';

  @override
  String get speechSettingsVoiceLabel => 'Röst på enheten';

  @override
  String get speechVoiceGenderFemale => 'Kvinna';

  @override
  String get speechVoiceGenderMale => 'Manlig';

  @override
  String get speechVoicePreviewTooltip => 'Förhandsvisningsröst';

  @override
  String get spotifyImportAccountDataBody =>
      'Kontodata (Account data) omfattar bara det senaste året. Be Spotify om utökad streaminghistorik (Extended streaming history).';

  @override
  String get spotifyImportAccountDataTitle => 'Det här är det andra paketet';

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

    return 'Uppspelningar per år, $from till $to. Flest $year: $countString.';
  }

  @override
  String spotifyImportCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString uppspelningar',
      one: '1 uppspelning',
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
      other: '$countString uppspelningar som du har raderat förblir raderade.',
      one: '1 uppspelning som du har raderat förblir raderad.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportDone =>
      'Du hittar dem på dagsidan. Loggboken visar dem när du väljer Musik i filtret.';

  @override
  String get spotifyImportFrom => 'Börja med';

  @override
  String spotifyImportKnown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString uppspelningar finns redan här.',
      one: '1 uppspelning finns redan här.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportPrivacy =>
      'Filerna läses på den här enheten. De innehåller också IP-adresser, enheter och länder, som inte kommer med i dina poster. Låtarna synkas sedan till dina egna enheter, som alla dina poster. De skickas inte till någon AI.';

  @override
  String spotifyImportShort(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString uppspelningar under 30 sekunder utelämnas.',
      one: '1 uppspelning under 30 sekunder utelämnas.',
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
      other: 'Importera $countString uppspelningar',
      one: 'Importera 1 uppspelning',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportStep1Body =>
      'Logga in och rulla ner till nedladdning av dina data.';

  @override
  String get spotifyImportStep1Title => 'Öppna spotify.com/account/privacy';

  @override
  String get spotifyImportStep2Body =>
      'Den omfattar alla dina år på Spotify. Kontodata (Account data) omfattar bara det senaste.';

  @override
  String get spotifyImportStep2Title =>
      'Välj utökad streaminghistorik (Extended streaming history)';

  @override
  String get spotifyImportStepsTitle => '1. Hämta din historik från Spotify';

  @override
  String get spotifyImportSubtitle => 'Behåll låtarna du har lyssnat på';

  @override
  String get spotifyImportTitle => 'Importera Spotify-historik';

  @override
  String get spotifyImportUnknownBody =>
      'Välj ZIP-filen som Spotify har gjort av din utökade streaminghistorik (Extended streaming history).';

  @override
  String get spotifyImportUnknownTitle => 'Det här är ingen Spotify-historik';

  @override
  String spotifyImportUnnamed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString uppspelningar med ofullständiga uppgifter utelämnas.',
      one: '1 uppspelning med ofullständiga uppgifter utelämnas.',
    );
    return '$_temp0';
  }

  @override
  String get surveyBackButton => 'Tillbaka';

  @override
  String get surveyCancelConfirmation => 'Avbryta undersökningen?';

  @override
  String get surveyChooseOneOption => 'Välj ett alternativ';

  @override
  String get surveyChooseOneOrMoreOptions => 'Välj ett eller flera alternativ';

  @override
  String get surveyDiscardConfirmation => 'Kassera resultaten och sluta?';

  @override
  String get surveyInputNumberValidation => 'Ange ett nummer';

  @override
  String get surveyNextButton => 'Nästa';

  @override
  String get surveyNoButton => 'Nej';

  @override
  String get surveyProgressOf => 'av';

  @override
  String get surveyTapToAnswer => 'Tryck för att svara';

  @override
  String get surveyValueAnd => 'och';

  @override
  String get surveyValueBetween => 'Måste vara mitt emellan';

  @override
  String get surveyYesButton => 'Ja';

  @override
  String get syncAddDeviceAction => 'Lägg till enhet';

  @override
  String get syncAddDeviceConnected =>
      'Den nya enheten har anslutit – slutför emoji-verifieringen innan du skickar.';

  @override
  String get syncAddDeviceCopyCode => 'Kopiera parkopplingskod';

  @override
  String get syncAddDeviceGenerateFailed =>
      'Det gick inte att skapa en parkopplingskod. Försök igen.';

  @override
  String get syncAddDeviceHideCode => 'Dölj parkopplingskoden';

  @override
  String get syncAddDeviceIntro =>
      'Installera Lotti där, öppna Inställningar → Synkronisering → Enheter och välj Ställ in synkronisering.';

  @override
  String get syncAddDeviceRevealCode => 'Visa parkopplingskoden som text';

  @override
  String get syncAddDeviceRosterError =>
      'Det gick inte att kontrollera om den nya enheten har anslutit.';

  @override
  String get syncAddDeviceSecurityNote =>
      'Den här koden är en nyckel till ditt konto — visa den bara för din egen nya enhet.';

  @override
  String get syncAddDeviceSendMessages => 'Skicka meddelandehistorik';

  @override
  String get syncAddDeviceSendSettings => 'Skicka inställningar';

  @override
  String get syncAddDeviceSendSettingsReady =>
      'Den nya enheten är verifierad – klar att skicka.';

  @override
  String get syncAddDeviceStepScanTitle => 'Skanna detta på den nya enheten';

  @override
  String get syncAddDeviceTimelineJoined =>
      'Ansluten — bekräfta emojierna på båda skärmarna';

  @override
  String get syncAddDeviceTimelineVerified =>
      'Verifierad — redo för överlämning';

  @override
  String get syncAddDeviceTimelineWaiting => 'Väntar på den nya enheten…';

  @override
  String get syncAddDeviceUnavailable =>
      'Ställ in synk på den här enheten innan du lägger till en till.';

  @override
  String get syncAddDeviceUnlockHint =>
      'Låses upp efter emoji-matchningen — innan dess kan den nya enheten ändå inte dekryptera dem.';

  @override
  String get syncCredentialsEditDetails => 'Ändra inloggningsuppgifter';

  @override
  String get syncCredentialsErrorConfigurationFailed =>
      'Inloggad, men synkroniseringsrummet kunde inte skapas. Försök igen; om det fortsätter misslyckas, kontrollera att kontot får skapa rum.';

  @override
  String get syncCredentialsErrorHomeserver =>
      'Ange servern som en webbadress som börjar med https://.';

  @override
  String get syncCredentialsErrorLoginFailed =>
      'Servern godtog inte de inloggningsuppgifterna. Kontrollera serveradressen, Matrix-ID:t och lösenordet och försök igen.';

  @override
  String get syncCredentialsErrorPassword => 'Ange kontots lösenord.';

  @override
  String get syncCredentialsErrorUser =>
      'Ange ditt fullständiga Matrix-ID, till exempel @namn:example.com.';

  @override
  String get syncCredentialsFailedTitle => 'Den inloggningen fungerade inte';

  @override
  String get syncCredentialsHidePassword => 'Dölj lösenord';

  @override
  String get syncCredentialsHomeserverHint => 'https://matrix.example.com';

  @override
  String get syncCredentialsHomeserverLabel => 'Serveradress';

  @override
  String get syncCredentialsIntro =>
      'Lotti loggar in och skapar ett krypterat synkroniseringsrum på det kontot. Använd ett konto som är avsett för synkronisering, inte ett du chattar med.';

  @override
  String get syncCredentialsKeptOnDevice =>
      'Ditt lösenord stannar i den här enhetens säkra lagring och Lotti ändrar det aldrig. Bara servern du anger ser det — samt de parkopplingskoder du senare skapar för dina egna enheter, som bär med sig det så att även de kan logga in.';

  @override
  String get syncCredentialsPasswordLabel => 'Lösenord';

  @override
  String get syncCredentialsShowPassword => 'Visa lösenord';

  @override
  String get syncCredentialsSubmit => 'Logga in och konfigurera synk';

  @override
  String get syncCredentialsTitle => 'Logga in med ditt Matrix-konto';

  @override
  String get syncCredentialsUsePairingCode =>
      'Har du en parkopplingskod? Använd den i stället';

  @override
  String get syncCredentialsUserHint => '@namn:example.com';

  @override
  String get syncCredentialsUserLabel => 'Matrix-ID';

  @override
  String get syncDeleteConfigConfirm => 'Sluta synka';

  @override
  String get syncDeleteConfigQuestion => 'Sluta synka den här enheten?';

  @override
  String get syncDeviceRemovalInProgress => 'Tar bort enheten…';

  @override
  String syncDevicesCount(num count, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enheter på $server',
      one: '1 enhet på $server',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesJustJoined(String deviceName) {
    return '$deviceName anslöt nyss och är verifierad';
  }

  @override
  String get syncDevicesJustJoinedHint =>
      'Ge den dina inställningar och meddelandehistorik nu.';

  @override
  String get syncDevicesKeylessHint =>
      'Ihopparningen slutfördes aldrig — enheten kan bara tas bort.';

  @override
  String syncDevicesLastSeen(String date) {
    return 'Senast sedd $date';
  }

  @override
  String get syncDevicesLoadFailed => 'Det gick inte att läsa in enhetslistan.';

  @override
  String get syncDevicesOnlyThisDevice => 'Inga andra enheter är inloggade.';

  @override
  String syncDevicesPaired(String date) {
    return 'Parkopplad $date';
  }

  @override
  String syncDevicesPausedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count overifierade enheter kan inte läsa nya poster — ta bort eller verifiera dem nedan.',
      one: '1 overifierad enhet kan inte läsa nya poster — ta bort eller verifiera den nedan.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerDeleteOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count overifierade enheter kan inte läsa nya poster — ta bort dem nedan.',
      one: '1 overifierad enhet kan inte läsa nya poster — ta bort den nedan.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerVerifyOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count overifierade enheter kan inte läsa nya poster — verifiera dem nedan.',
      one:
          '1 overifierad enhet kan inte läsa nya poster — verifiera den nedan.',
    );
    return '$_temp0';
  }

  @override
  String get syncDevicesStaleHint => 'Används förmodligen inte längre';

  @override
  String get syncDevicesSyncResumed =>
      'Alla ihopparade enheter kan läsa dina poster igen.';

  @override
  String get syncDevicesThisDeviceChip => 'Den här enheten';

  @override
  String get syncDevicesUnverifiedChip => 'Overifierad';

  @override
  String get syncDevicesVerifiedChip => 'Verifierad';

  @override
  String get syncDisconnectExplanation =>
      'Dina anteckningar stannar på den här enheten. Den loggas ut från synkkontot och behöver en ny parkopplingskod för att synka igen. Dina andra enheter påverkas inte.';

  @override
  String get syncDisconnectFailed =>
      'Det gick inte att stoppa synkroniseringen för den här enheten. Kontrollera din anslutning och försök igen.';

  @override
  String get syncEntitiesConfirm => 'Starta synkronisering';

  @override
  String get syncEntitiesMessage => 'Välj de enheter du vill synka.';

  @override
  String get syncEntitiesSuccessDescription => 'Allt är uppdaterat.';

  @override
  String get syncEntitiesSuccessTitle => 'Synkronisering klar';

  @override
  String get syncHealthSubtitle =>
      'Kontrollera att dina enheter har samma data';

  @override
  String get syncHealthTitle => 'Synkroniseringsstatus';

  @override
  String syncListCountSummary(String label, int itemCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount föremål',
      one: '1 föremål',
      zero: '0 föremål',
    );
    return '$label · $_temp0';
  }

  @override
  String get syncListPayloadKindLabel => 'Nyttolast';

  @override
  String get syncListUnknownPayload => 'Okänd last';

  @override
  String get syncManageSubscription => 'Hantera prenumeration';

  @override
  String get syncManageSubscriptionFailed =>
      'Det gick inte att öppna prenumerationssidan. Försök igen senare.';

  @override
  String get syncNotLoggedInToast => 'Sync är inte inloggad';

  @override
  String get syncPairBack => 'Tillbaka';

  @override
  String get syncPairCameraDenied =>
      'Lotti behöver kameraåtkomst för att skanna. Tillåt det i systeminställningarna, eller ange koden manuellt.';

  @override
  String get syncPairCameraRetry => 'Försök med kameran igen';

  @override
  String get syncPairCheckAgain => 'Kontrollera igen';

  @override
  String get syncPairCheckCode =>
      'Den nya enheten visar samma kod innan den ansluter — jämför dem.';

  @override
  String get syncPairCheckCodeLabel => 'Kontrollkod';

  @override
  String get syncPairClipboardEmpty =>
      'Det finns inget att klistra in. Kopiera först parkopplingskoden på din andra enhet.';

  @override
  String get syncPairClipboardUnavailable =>
      'Det gick inte att läsa urklipp. Klistra in koden direkt i fältet.';

  @override
  String get syncPairConnectButton => 'Koderna stämmer — anslut';

  @override
  String get syncPairDiscardCode => 'De stämmer inte';

  @override
  String get syncPairedFirstDeviceBody =>
      'Det är den första på ditt konto. Lägg till en till när du vill — allt du skriver här väntar på den.';

  @override
  String get syncPairedFirstDeviceTitle =>
      'Synkronisering är konfigurerad på den här enheten';

  @override
  String get syncPairedSettingsStep =>
      'Kategorier, vanor, paneler och AI-konfiguration — skickas från din andra enhet efter att emojierna stämt.';

  @override
  String get syncPairedSettingsStepFallback =>
      'Om du stängde den öppnar du på den andra enheten Inställningar → Synkroniseringsinställningar → Underhåll, kör inställningssynkroniseringen och väljer sedan Meddelandehistorik.';

  @override
  String get syncPairedSettingsStepTitle => 'Ta emot dina inställningar';

  @override
  String get syncPairedStepsLeft =>
      'Två steg kvar innan den här enheten kan läsa din dagbok.';

  @override
  String get syncPairedVerifyFallback =>
      'Inga emojier än? Kontrollera igen – eller öppna Enheter och starta därifrån.';

  @override
  String get syncPairedVerifyStep =>
      'Båda enheterna visar strax sju emojier. Tills de stämmer ser den här enheten bara krypterad text.';

  @override
  String get syncPairedVerifyStepDone =>
      'Emojier stämmer – den här enheten kan läsa dina anteckningar';

  @override
  String get syncPairedVerifyStepTitle => 'Bekräfta emojierna';

  @override
  String get syncPairedVerifyWaiting => 'Väntar på att emojierna ska dyka upp…';

  @override
  String get syncPairEnterManually => 'Klistra in koden i stället';

  @override
  String get syncPairEnterNewCode => 'Ange en ny kod';

  @override
  String get syncPairErrorMalformed =>
      'Det ser inte ut som en parkopplingskod. Kontrollera att du kopierade hela – tryck på Kopiera parkopplingskod igen på den andra enheten.';

  @override
  String get syncPairErrorVersion =>
      'Koden kommer från en annan version av Lotti. Uppdatera båda enheterna och försök igen.';

  @override
  String get syncPairFirstDeviceHint =>
      'Det finns ingen annan enhet att kopiera från ännu — din första kod kommer från synkroniseringsserverns provisioneringsverktyg.';

  @override
  String get syncPairFirstDeviceHintWithAccount =>
      'Det finns ingen annan enhet att kopiera från ännu. Din första kod kommer från synkroniseringsserverns provisioneringsverktyg — eller hoppa över koden och logga in med ett Matrix-konto.';

  @override
  String get syncPairFirstDeviceTitle => 'Ställer du in din första enhet?';

  @override
  String get syncPairGoToDevices => 'Gå till Enheter';

  @override
  String get syncPairMismatchWarning =>
      'Olika koder betyder att den här inte kommer från din enhet. Anslut inte — hämta en ny kod från din egen enhet.';

  @override
  String get syncPairOnlyOwnCode =>
      'Koden är en nyckel till ditt konto. Använd bara en från din egen enhet — någon annans kod skickar allt du skriver till dem.';

  @override
  String get syncPairOpenManual => 'Öppna guiden för första enheten';

  @override
  String get syncPairPasteTitle => 'Klistra in parkopplingskoden';

  @override
  String get syncPairRetryThisCode => 'Försök igen med den här koden';

  @override
  String get syncPairReviewIntro =>
      'Din andra enhet visar en kontrollkod under sin QR. Den måste vara exakt denna:';

  @override
  String get syncPairReviewTitle => 'Jämför innan du ansluter';

  @override
  String get syncPairSameCodeQuestion => 'Samma kod på båda skärmarna?';

  @override
  String get syncPairScanHint =>
      'Rikta mot QR-koden under Lägg till enhet på din andra enhet.';

  @override
  String get syncPairScanLink => 'Har du en kamera? Skanna QR-koden i stället';

  @override
  String get syncPairScannerRejected =>
      'Det är koden du avvisade. Skanna den kod som din egen enhet visar, eller klistra in den nedan.';

  @override
  String get syncPairScanTitle => 'Skanna parkopplingskoden';

  @override
  String get syncPairShowEmoji => 'Visa emojierna';

  @override
  String get syncPairSignInWithAccount => 'Logga in med ett Matrix-konto';

  @override
  String get syncPairWhereToFind =>
      'Den finns på din andra enhet under Lägg till enhet — kopiera den där och klistra in den här.';

  @override
  String get syncPayloadAgentBundle => 'Agentbunt';

  @override
  String get syncPayloadAgentEntity => 'Agentenhet';

  @override
  String get syncPayloadAgentLink => 'Agentlänk';

  @override
  String get syncPayloadAgentWakeCoordination => 'Samordning av agentkörningar';

  @override
  String get syncPayloadAiConfig => 'AI-konfiguration';

  @override
  String get syncPayloadAiConfigDelete => 'AI-konfigurationsborttagning';

  @override
  String get syncPayloadBackfillRequest => 'Begäran om återfyllning';

  @override
  String get syncPayloadBackfillResponse => 'Återfyllningsrespons';

  @override
  String get syncPayloadCompanionCustomization => 'Följeslagarens utseende';

  @override
  String get syncPayloadConfigFlag => 'Konfigurationsflagga';

  @override
  String get syncPayloadConsumptionEvent => 'AI-konsumtion';

  @override
  String get syncPayloadDailyOsUserName => 'Daily OS-namn';

  @override
  String get syncPayloadDeepBackfillInventory =>
      'Förteckning för djup återfyllning';

  @override
  String get syncPayloadDeepBackfillRequest => 'Begäran om djup återfyllning';

  @override
  String get syncPayloadEmbeddingVectors => 'Inbäddningsvektorer';

  @override
  String get syncPayloadEntityDefinition => 'Entitetsdefinition';

  @override
  String get syncPayloadEntryLink => 'Inträdeslänk';

  @override
  String get syncPayloadGitHubAccount => 'GitHub-konto';

  @override
  String get syncPayloadJournalEntity => 'Dagboksanteckning';

  @override
  String get syncPayloadMediaRequest => 'Mediebegäran';

  @override
  String get syncPayloadNotification => 'Meddelande';

  @override
  String get syncPayloadNotificationStateUpdate =>
      'Uppdatering av notifikationstillstånd';

  @override
  String get syncPayloadOutboxBundle => 'Utboxspaket';

  @override
  String get syncPayloadSavedTaskFilter => 'Sparat uppgiftsfilter';

  @override
  String get syncPayloadSavedTaskFilterDelete =>
      'Sparad uppgiftsfilter borttagning';

  @override
  String get syncPayloadSyncNodeProfile => 'Synknodprofil';

  @override
  String get syncPayloadThemingSelection => 'Tematval';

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
    return 'Inkorg: $count';
  }

  @override
  String syncQueueOutgoingSemanticLabel(int count) {
    return 'Utkorg: $count';
  }

  @override
  String syncReauthExplanation(String deviceName) {
    return 'Synkroniseringsservern accepterade inte det sparade lösenordet. Ange det aktuella lösenordet för ditt synkroniseringskonto för att ta bort $deviceName.';
  }

  @override
  String get syncReauthInvalidPassword =>
      'Det lösenordet fungerade inte. Kontrollera det och försök igen.';

  @override
  String get syncReauthPasswordLabel => 'Lösenord för synkroniseringskonto';

  @override
  String get syncReauthTitle => 'Bekräfta att det är du';

  @override
  String get syncSetupCta => 'Konfigurera synk';

  @override
  String get syncSetupEmptyFootnote =>
      'Körs på din egen synkroniseringsserver · inget lämnar dina enheter okrypterat';

  @override
  String get syncSetupEmptyFootnoteHosted =>
      'Din egen synkserver eller Lotti Sync · inget lämnar dina enheter okrypterat';

  @override
  String get syncSetupEmptyHint =>
      'Din dagbok på alla dina enheter. Totalsträckskrypterad, bara mellan dina enheter — inget molnkonto.';

  @override
  String get syncSetupEmptyTitle => 'Synka dina enheter';

  @override
  String get syncSetupUseAccountLink =>
      'Logga in med ett Matrix-konto i stället';

  @override
  String get syncStepAiSettings => 'AI-inställningar';

  @override
  String get syncStepCategories => 'Kategorier';

  @override
  String get syncStepDashboards => 'Instrumentpaneler';

  @override
  String get syncStepHabits => 'Habiter';

  @override
  String get syncStepLabels => 'Etiketter';

  @override
  String get syncStepMeasurables => 'Mätbara egenskaper';

  @override
  String get syncStepPreferences => 'Tema, hälsning och flaggor';

  @override
  String get syncStepSavedTaskFilters => 'Sparade uppgiftsfilter';

  @override
  String get syncStepSpeechDictionary => 'Röstordlista';

  @override
  String get syncSubscribeAnnual => 'Prenumerera årsvis';

  @override
  String get syncSubscribeAwaiting =>
      'Slutför betalningen i webbläsaren. Den här skärmen fortsätter av sig själv när den har kommit fram.';

  @override
  String get syncSubscribeClaiming =>
      'Betalningen har kommit fram. Ditt synkkonto konfigureras…';

  @override
  String get syncSubscribeEntry => 'Skaffa Lotti Sync';

  @override
  String get syncSubscribeErrorAlreadySetUp =>
      'Kontot för den här prenumerationen är redan konfigurerat. Lägg till enheten från en av dina enheter som redan synkar.';

  @override
  String get syncSubscribeErrorBrowser =>
      'Ingen webbläsare kunde öppnas för betalningen.';

  @override
  String get syncSubscribeErrorInvalidBundle =>
      'Appen avvisade kontot som din prenumeration levererade. Uppdatera Lotti och försök igen.';

  @override
  String get syncSubscribeErrorOffline =>
      'Det gick inte att nå Lotti Sync. Kontrollera anslutningen och försök igen.';

  @override
  String get syncSubscribeErrorService =>
      'Lotti Sync kunde inte slutföra det just nu. Försök igen om några minuter.';

  @override
  String get syncSubscribeExpired =>
      'Betalningen gick ut innan den genomfördes. Välj en plan för att börja om.';

  @override
  String get syncSubscribeFootnote =>
      'Betalas med kort eller PayPal via Paddle, vår betalleverantör. Avsluta när du vill.';

  @override
  String get syncSubscribeIntro =>
      'Lotti står för synkroniseringen mellan dina enheter. Allt förblir krypterat hela vägen, så bara dina egna enheter — inte ens Lotti — kan läsa dina inlägg.';

  @override
  String get syncSubscribeMonthly => 'Prenumerera månadsvis';

  @override
  String get syncSubscribeOpening => 'Öppnar den säkra betalningen…';

  @override
  String get syncSubscribeReopen => 'Öppna betalningen igen';

  @override
  String get syncSubscribeTitle => 'Lotti Sync';

  @override
  String get syncVerifiedCelebrationBody =>
      'Från och med nu synkas allt du skriver — totalsträckskrypterat, maskin till maskin.';

  @override
  String get syncVerifiedCelebrationTitle => 'Dina enheter litar på varandra';

  @override
  String get syncVerifyModalTitle => 'Bekräfta din enhet';

  @override
  String get syncVerifyPromptLine1 => 'Båda skärmarna visar sju emojier.';

  @override
  String get syncVerifyPromptQuestion => 'Samma emojier, samma ordning?';

  @override
  String get syncVerifyStaleConfirm => 'Verifiera ändå';

  @override
  String syncVerifyStaleMessage(String deviceName) {
    return '$deviceName har inte hört av sig på ett tag. Verifieringen fungerar bara medan den är påslagen, online och visar Lotti — annars väntar emoji-kontrollen på ett svar som aldrig kommer.';
  }

  @override
  String get syncVerifyStaleTitle => 'Den här enheten kan vara offline';

  @override
  String get syncVerifyTheyDiffer => 'De skiljer sig — avbryt';

  @override
  String get syncVerifyTheyMatch => 'De stämmer';

  @override
  String get syncWizardStepCheck => 'Kontrollera';

  @override
  String get syncWizardStepConnect => 'Anslut';

  @override
  String get syncWizardStepGetCode => 'Hämta kod';

  @override
  String syncWizardStepStatus(int step, String label) {
    return 'Steg $step av 3: $label';
  }

  @override
  String systemHealthAnalyzedWindow(String start, String end) {
    return 'Analyserat $start → $end';
  }

  @override
  String get systemHealthChooseModelTitle => 'Välj modell';

  @override
  String get systemHealthCopiedToast =>
      'Rapporten är kopierad. Kända mönster av personuppgifter har maskerats.';

  @override
  String get systemHealthCopyButton => 'Kopiera rapport';

  @override
  String get systemHealthCustomFromLabel => 'Från';

  @override
  String get systemHealthCustomToLabel => 'Till';

  @override
  String get systemHealthDescription =>
      'Söker igenom loggfilerna på den här enheten efter fel, varningar och långsamma frågor, maskerar kända mönster av personuppgifter och skriver en kort rapport som du kan klistra in i en kodassistent.';

  @override
  String get systemHealthDomainsDescription =>
      'De domäner som är påslagna här analyseras – samma inställning som avgör vad som loggas. Långsamma frågor tas med när loggning av dem är på.';

  @override
  String get systemHealthDomainsTitle => 'Loggdomäner';

  @override
  String get systemHealthFailedTitle => 'Analysen misslyckades';

  @override
  String systemHealthGeneratedAt(String time) {
    return 'Skapad $time';
  }

  @override
  String get systemHealthHideDigest => 'Dölj sammanfattning';

  @override
  String get systemHealthModelDescription =>
      'Skriver slutsatserna utifrån den anonymiserade sammanfattningen. Föreslår tankemodellen i din standardprofil.';

  @override
  String get systemHealthModelNone => 'Bara sammanfattning, ingen modell';

  @override
  String get systemHealthModelNoneDescription =>
      'Ange en standardprofil för inferens eller lägg till en agentisk textmodell för att få slutsatser.';

  @override
  String get systemHealthModelTitle => 'Modell';

  @override
  String get systemHealthPresetCustom => 'Anpassat';

  @override
  String get systemHealthPresetLast14Days => '14 dagar';

  @override
  String get systemHealthPresetLast24Hours => '24 h';

  @override
  String get systemHealthPresetLast7Days => '7 dagar';

  @override
  String get systemHealthPreviousReportsDescription =>
      'Varje rapport sparas på den här enheten. Tryck på en för att visa den igen.';

  @override
  String get systemHealthPreviousReportsTitle => 'Tidigare rapporter';

  @override
  String get systemHealthRangeTitle => 'Tidsintervall';

  @override
  String get systemHealthReportTitle => 'Rapport';

  @override
  String get systemHealthRunButton => 'Kör analys';

  @override
  String systemHealthSavedTo(String path) {
    return 'Sparad i $path';
  }

  @override
  String get systemHealthShowDigest => 'Visa sammanfattning';

  @override
  String get taskActionBarAudioRecordingActive => 'Ljudinspelning pågår';

  @override
  String get taskActionBarMoreActions => 'Fler åtgärder';

  @override
  String get taskActionBarOpenRunningTimer => 'Öppna pågående timer';

  @override
  String get taskActionBarStopTracking => 'Stoppa tidsregistrering';

  @override
  String get taskActionBarTrackTime => 'Registrera tid';

  @override
  String get taskAgentAssignHint =>
      'Utarbetar steg och sammanfattningar med inbyggd AI.';

  @override
  String get taskAgentAttributionUnavailable => 'Källa otillgänglig';

  @override
  String get taskAgentAutomaticUpdatesLabel => 'Automatiska uppdateringar';

  @override
  String get taskAgentAutomaticUpdatesNeedsSetup =>
      'Välj en AI-lösning innan du slår på automatiska uppdateringar.';

  @override
  String get taskAgentCancelTimerTooltip =>
      'Avboka väntande automatisk uppdatering';

  @override
  String get taskAgentChangeSetupTooltip => 'Ändra AI-inställning';

  @override
  String get taskAgentChooseModel => 'Välj en tänkande modell';

  @override
  String get taskAgentChooseProfile => 'Välj en inferensprofil';

  @override
  String taskAgentCountdownTooltip(String countdown) {
    return 'Nästa auto-körning i $countdown';
  }

  @override
  String get taskAgentCreateChipLabel => 'Tilldela agent';

  @override
  String taskAgentCreateError(String error) {
    return 'Misslyckades med att skapa agent: $error';
  }

  @override
  String get taskAgentCurrentSetupHeader => 'Nuvarande upplägg';

  @override
  String get taskAgentCurrentSetupLabel => 'Nuvarande upplägg';

  @override
  String get taskAgentDirectModelOverride => 'Direkt modellöverstyrning';

  @override
  String get taskAgentDisableConfirmAction => 'Stäng av';

  @override
  String get taskAgentDisableConfirmBody =>
      'Den aktuella rapporten förblir synlig, men denna agent kan inte köras förrän du väljer en setup.';

  @override
  String get taskAgentDisableConfirmTitle => 'Stänga av AI för denna agent?';

  @override
  String get taskAgentInferenceProfileLabel => 'Inferensprofil';

  @override
  String get taskAgentModelPickerTitle => 'Välj tänkandemodell';

  @override
  String taskAgentNextUpdateIn(String countdown) {
    return 'Nästa uppdatering i $countdown';
  }

  @override
  String taskAgentNextUpdateInShort(String countdown) {
    return 'om $countdown';
  }

  @override
  String get taskAgentNoAiSetup => 'Ingen AI-installation';

  @override
  String get taskAgentNoAiSetupDescription =>
      'Pausar agentens inferens tills du väljer en profil eller modell.';

  @override
  String get taskAgentNoModelsAvailable =>
      'Inga kompatibla tänkande modeller tillgängliga';

  @override
  String get taskAgentNoProfilesAvailable =>
      'Inga profiler tillgängliga på denna enhet';

  @override
  String get taskAgentNoProfileSelected => 'Ingen AI-installation';

  @override
  String get taskAgentNoProfileSelectedDescription =>
      'Välj en sparad setup eller tänkmodell innan denna agent kan köras.';

  @override
  String taskAgentProfileChangedToast(String profile) {
    return 'Använder $profile för varje framtida agentuppdatering tills du ändrar den.';
  }

  @override
  String get taskAgentProfileDefaultBadge => 'Profilstandard';

  @override
  String get taskAgentReportOutdatedTitle =>
      'Denna sammanfattning är föråldrad';

  @override
  String get taskAgentReportUpToDate => 'Sammanfattningen är uppdaterad';

  @override
  String get taskAgentRouteVia => 'Gata';

  @override
  String get taskAgentRunNowTooltip => 'Spring nu';

  @override
  String get taskAgentSavingSetup => 'Inställning av sparande agenter';

  @override
  String taskAgentSetupAndReportSemantics(String identity) {
    return 'Denna rapport och nuvarande setup använder $identity. Aktivera för att ändra inställningen.';
  }

  @override
  String get taskAgentSetupBroken => 'Vald AI-installation är inte tillgänglig';

  @override
  String taskAgentSetupChangedToast(String model) {
    return 'Använder $model för varje framtida agentuppdatering tills du ändrar den.';
  }

  @override
  String get taskAgentSetupChoiceHelp =>
      'Välj en profil för dess standardvärden, eller åsidosätt bara tänkande modellen.';

  @override
  String get taskAgentSetupOriginCategory =>
      'Kopierat från kategoristandarden när denna agent skapades';

  @override
  String get taskAgentSetupOriginDisabled => 'Funktionsnedsatt';

  @override
  String get taskAgentSetupOriginLegacy => 'Legacy-upplägg';

  @override
  String get taskAgentSetupOriginTemplate => 'Kopierat från mallen';

  @override
  String get taskAgentSetupOriginUser => 'Du valde det här för den här agenten';

  @override
  String get taskAgentSetupPersistenceDescription =>
      'Ändringar gäller för varje framtida uppdatering tills du ändrar dem.';

  @override
  String taskAgentSetupSemantics(String identity) {
    return 'Nuvarande uppställning: $identity. Aktivera för att ändra inställningen.';
  }

  @override
  String get taskAgentSetupTitle => 'Agentuppsättning';

  @override
  String get taskAgentSkipScheduledUpdate => 'Hoppa över en gång';

  @override
  String get taskAgentStatusOutOfDate => 'Inaktuell';

  @override
  String get taskAgentStatusUpToDate => 'Uppdaterad';

  @override
  String get taskAgentThinkingModelLabel => 'Tänkande modell';

  @override
  String get taskAgentThisReportHeader => 'Denna rapport';

  @override
  String get taskAgentTurnOffSetup => 'Stäng av AI för denna agent';

  @override
  String get taskAgentUpdateNow => 'Uppdatera nu';

  @override
  String get taskAgentUpdatesOnChange => 'Uppdateras vid ändringar';

  @override
  String get taskAgentUseCategoryDefault => 'Kopiera kategori standard';

  @override
  String get taskAgentUseCategoryDefaultDescription =>
      'Kopierar kategorins nuvarande uppställning. Senare kategoriändringar påverkar inte denna agent.';

  @override
  String get taskAgentUseProfileDefault => 'Använd profilstandard';

  @override
  String taskBlockedByChipLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Blockeras av $count uppgifter',
      one: 'Blockeras av 1 uppgift',
    );
    return '$_temp0';
  }

  @override
  String taskBlockedByChipTooltip(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tryck för att se $count blockeringar',
      one: 'Blockeras av $title',
    );
    return '$_temp0';
  }

  @override
  String get taskBlockedByUnresolvedLabel =>
      'Blockeringen är inte synkroniserad än';

  @override
  String get taskBlockedInCycleChipLabel => 'Blockerad i en cykel';

  @override
  String get taskBlockedInCycleTooltip =>
      'Den här uppgiften ingår i en blockeringscykel: genom sina blockerande uppgifter väntar den på sig själv. Stäng en uppgift i cykeln eller ta bort en av dess länkar för att bryta den.';

  @override
  String taskBlockedReason(String title) {
    return 'Blockeras av: $title';
  }

  @override
  String get taskBlockerPickerTitle => 'Vad blockerar detta?';

  @override
  String get taskCategoryAllLabel => 'alla';

  @override
  String get taskCategoryLabel => 'Kategori:';

  @override
  String get taskCategoryUnassignedLabel => 'ej tilldelad';

  @override
  String get taskDetailLoadFailed => 'Uppgiften kunde inte läsas in';

  @override
  String get taskDetailNotFound => 'Den här uppgiften finns inte längre';

  @override
  String get taskDetailRetry => 'Försök igen';

  @override
  String get taskDocumentsAddAction => 'Skriv ett dokument';

  @override
  String get taskDocumentsAddActionHint =>
      'Säg i chatten vad du behöver, eller skriv det själv.';

  @override
  String get taskDocumentsClose => 'Stäng dokument';

  @override
  String get taskDocumentsCopied => 'Markdown kopierad';

  @override
  String get taskDocumentsCopy => 'Kopiera som Markdown';

  @override
  String get taskDocumentsCopyText => 'Kopiera text';

  @override
  String get taskDocumentsCurrent => 'Aktuell';

  @override
  String get taskDocumentsDeleteMessage =>
      'Dokumentet och alla dess versioner tas bort från den här uppgiften på alla enheter.';

  @override
  String get taskDocumentsDeleteTitle => 'Ta bort det här dokumentet?';

  @override
  String get taskDocumentsEdit => 'Redigera dokument';

  @override
  String get taskDocumentsEditAction => 'Redigera';

  @override
  String get taskDocumentsEmpty =>
      'Anteckningar, specifikationer, brev: skriv dem själv eller låt dem skrivas.';

  @override
  String get taskDocumentsGone => 'Det här dokumentet har tagits bort.';

  @override
  String get taskDocumentsHistory => 'Versioner';

  @override
  String get taskDocumentsModelUnknown => 'en modell som inte antecknades';

  @override
  String get taskDocumentsMore => 'Mer';

  @override
  String get taskDocumentsNew => 'Nytt dokument';

  @override
  String get taskDocumentsNoText => 'Ingen text ännu';

  @override
  String get taskDocumentsRestored => 'Versionen återställd';

  @override
  String get taskDocumentsRestoredByYou => 'Återställt av dig';

  @override
  String get taskDocumentsRestoreStale =>
      'En nyare version har kommit under tiden. Titta på den och återställ sedan igen.';

  @override
  String get taskDocumentsStale =>
      'Dokumentet ändrades medan du redigerade det. Spara igen för att behålla din text; den andra versionen finns kvar under Versioner.';

  @override
  String get taskDocumentsTextHint => 'Börja skriva';

  @override
  String get taskDocumentsTextLabel => 'Text';

  @override
  String get taskDocumentsTextUnavailable =>
      'Texten är inte tillgänglig på den här enheten än';

  @override
  String get taskDocumentsTitle => 'Dokument';

  @override
  String get taskDocumentsTitleLabel => 'Titel';

  @override
  String get taskDocumentsUntitled => 'Utan titel';

  @override
  String taskDocumentsVersion(int number) {
    return 'v$number';
  }

  @override
  String get taskDocumentsWrittenByAgent => 'Skrivet av agenten';

  @override
  String taskDocumentsWrittenByModel(String model) {
    return 'Skrivet av $model';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModel(
    String model,
    String changer,
  ) {
    return 'Skrivet av $model, ändrat av $changer';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModelAndYou(
    String model,
    String changer,
  ) {
    return 'Skrivet av $model, ändrat av $changer och dig';
  }

  @override
  String taskDocumentsWrittenByModelEditedByYou(String model) {
    return 'Skrivet av $model, redigerat av dig';
  }

  @override
  String get taskDocumentsWrittenByYou => 'Skrivet av dig';

  @override
  String taskDocumentsWrittenByYouChangedByModel(String model) {
    return 'Skrivet av dig, ändrat av $model';
  }

  @override
  String get taskDueDateLabel => 'Förfallodatum';

  @override
  String taskDueDateWithDate(String date) {
    return 'Förfaller: $date';
  }

  @override
  String taskDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar',
      one: '1 dag',
    );
    return 'Förfaller om $_temp0';
  }

  @override
  String get taskDueToday => 'Förfaller i dag';

  @override
  String get taskDueTomorrow => 'Ska vara klar imorgon';

  @override
  String get taskDueYesterday => 'Inlämning igår';

  @override
  String get taskEditTitleLabel => 'Redigera uppgiftstitel';

  @override
  String get taskEstimateLabel => 'Uppskattning:';

  @override
  String get taskEstimateModalTitle => 'Uppskattning';

  @override
  String taskEstimateProgressLabel(String tracked, String estimate) {
    return '$tracked av $estimate';
  }

  @override
  String get taskEstimateQuickPickHint => 'Tryck för att spara och stänga';

  @override
  String taskEstimateQuickPickSemanticsLabel(String duration) {
    return 'Ange uppskattning till $duration';
  }

  @override
  String taskEstimateTooltip(String tracked, String estimate) {
    return 'Tid spårad: $tracked av $estimate uppskattad';
  }

  @override
  String get taskFirstRunAddChecklist => 'Lägg till en checklista';

  @override
  String get taskFirstRunAddChecklistHint =>
      'Lägger till en lista med avprickbara steg.';

  @override
  String get taskFirstRunAssignAgent => 'Tilldela en agent';

  @override
  String get taskFirstRunRecordAudio => 'Spela in en röstanteckning';

  @override
  String get taskFirstRunRecordAudioHint =>
      'Öppnar inspelaren utan att börja spela in.';

  @override
  String get taskFirstRunWriteNote => 'Skriv en anteckning';

  @override
  String get taskFirstRunWriteNoteHint =>
      'Lägger till en länkad anteckning för detaljer och tankar.';

  @override
  String get taskGoalsPickerTitle => 'Mål som den här uppgiften är till för';

  @override
  String get taskGoalsSaveFailed =>
      'Det gick inte att uppdatera målen för den här uppgiften.';

  @override
  String get taskHistoryTitle => 'Historik';

  @override
  String taskLabelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etiketter',
      one: '1 etikett',
    );
    return '$_temp0';
  }

  @override
  String taskLabelsMoreCount(int count) {
    return '+$count';
  }

  @override
  String get taskLabelsShowFewer => 'Visa färre';

  @override
  String get taskLanguageArabic => 'Arabiska';

  @override
  String get taskLanguageBengali => 'Bengali';

  @override
  String get taskLanguageBulgarian => 'Bulgariska';

  @override
  String get taskLanguageCatalan => 'Katalanska';

  @override
  String get taskLanguageChinese => 'Kinesiska';

  @override
  String get taskLanguageCroatian => 'Kroatiska';

  @override
  String get taskLanguageCzech => 'Tjeckiska';

  @override
  String get taskLanguageDanish => 'Danska';

  @override
  String get taskLanguageDutch => 'Nederländska';

  @override
  String get taskLanguageEnglish => 'Engelska';

  @override
  String get taskLanguageEstonian => 'Estniska';

  @override
  String get taskLanguageFinnish => 'Finska';

  @override
  String get taskLanguageFrench => 'Franska';

  @override
  String get taskLanguageGerman => 'Tyska';

  @override
  String get taskLanguageGreek => 'Grekiska';

  @override
  String get taskLanguageHebrew => 'Hebreiska';

  @override
  String get taskLanguageHindi => 'Hindi';

  @override
  String get taskLanguageHungarian => 'Ungerska';

  @override
  String get taskLanguageIgbo => 'Igbo';

  @override
  String get taskLanguageIndonesian => 'Indonesiska';

  @override
  String get taskLanguageItalian => 'Italienska';

  @override
  String get taskLanguageJapanese => 'Japanska';

  @override
  String get taskLanguageKorean => 'Koreanska';

  @override
  String get taskLanguageLabel => 'Språk';

  @override
  String get taskLanguageLatvian => 'Lettiska';

  @override
  String get taskLanguageLithuanian => 'Litauiska';

  @override
  String get taskLanguageNigerianPidgin => 'Nigeriansk Pidgin';

  @override
  String get taskLanguageNorwegian => 'Norska';

  @override
  String get taskLanguagePolish => 'Polska';

  @override
  String get taskLanguagePortuguese => 'Portugisiska';

  @override
  String get taskLanguageRomanian => 'Rumänska';

  @override
  String get taskLanguageRussian => 'Ryska';

  @override
  String get taskLanguageSelectedLabel => 'Valt just nu';

  @override
  String get taskLanguageSerbian => 'Serbiska';

  @override
  String get taskLanguageSetAction => 'Setspråk';

  @override
  String get taskLanguageSlovak => 'Slovakiska';

  @override
  String get taskLanguageSlovenian => 'Slovenska';

  @override
  String get taskLanguageSpanish => 'Spanska';

  @override
  String get taskLanguageSwahili => 'Swahili';

  @override
  String get taskLanguageSwedish => 'Svenska';

  @override
  String get taskLanguageThai => 'Thailändska';

  @override
  String get taskLanguageTurkish => 'Turkiska';

  @override
  String get taskLanguageTwi => 'Twi';

  @override
  String get taskLanguageUkrainian => 'Ukrainska';

  @override
  String get taskLanguageVietnamese => 'Vietnamesiska';

  @override
  String get taskLanguageYoruba => 'Yoruba';

  @override
  String get taskMetaAiSpendLabel => 'AI-utgifter';

  @override
  String get taskMetaDetailsButton => 'Detaljer';

  @override
  String get taskMetaDueDateLabel => 'Förfallodatum';

  @override
  String get taskMetaEstimateLabel => 'Uppskattning';

  @override
  String get taskMetaGoalsLabel => 'Mål';

  @override
  String get taskMetaLabelsLabel => 'Etiketter';

  @override
  String get taskMetaPeopleLabel => 'Personer';

  @override
  String get taskMetaPriorityLabel => 'Prioritet';

  @override
  String get taskMetaSheetTitle => 'Uppgiftsdetaljer';

  @override
  String get taskMetaValueNotSet => 'Inte inställt';

  @override
  String get taskNoDueDateLabel => 'Inget förfallodatum';

  @override
  String get taskNoEstimateLabel => 'Ingen uppskattning';

  @override
  String taskOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagar',
      one: '1 dag',
    );
    return 'försenad med $_temp0';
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
  String get taskPeoplePickerTitle => 'Personer i den här uppgiften';

  @override
  String get taskPeopleSaveFailed =>
      'Kunde inte uppdatera personerna i den här uppgiften.';

  @override
  String get taskPreviewNoSummary => 'Ingen sammanfattning än.';

  @override
  String get taskPreviewOpenTask => 'Öppna uppgift';

  @override
  String get taskPriorityHigh => 'Högt';

  @override
  String get taskPriorityLow => 'Lågt';

  @override
  String get taskPriorityMedium => 'Medium';

  @override
  String taskPriorityTooltip(String priority) {
    return 'Prioritet: $priority';
  }

  @override
  String get taskPriorityUrgent => 'Brådskande';

  @override
  String get tasksAddLabelButton => 'Lägg till etikett';

  @override
  String get tasksAgentFilterAll => 'Alla';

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
      other: '$count filter',
      one: '$count filter',
    );
    return '$_temp0';
  }

  @override
  String get tasksDueViewDueToday => 'Förfaller i dag';

  @override
  String get tasksDueViewOverdue => 'Försenade';

  @override
  String get tasksDueViewsSemantics => 'Vyer efter förfallodatum';

  @override
  String get tasksEmptyClearFilters => 'Rensa filter';

  @override
  String get tasksEmptyClearSearch => 'Rensa sökning';

  @override
  String get tasksEmptyFilterMiss => 'Inga uppgifter matchar de här filtren';

  @override
  String get tasksEmptyNoOpenTasks => 'Inga öppna uppgifter';

  @override
  String tasksEmptySearchMiss(String query) {
    return 'Inget matchar ”$query”';
  }

  @override
  String get taskSetCategoryLabel => 'Välj kategori';

  @override
  String get taskSetDueDateLabel => 'Ange förfallodatum';

  @override
  String get taskSetEstimateLabel => 'Lägg till uppskattning';

  @override
  String get tasksFilterApplyTitle => 'Tillämpa filter';

  @override
  String get tasksFilterClearAll => 'Rensa allt';

  @override
  String get tasksFilterIgnoredBySearch =>
      'Sökningen bortser från det här filtret';

  @override
  String get tasksFilterTitle => 'Filtrera uppgifter';

  @override
  String get taskShowcaseAudio => 'Ljud';

  @override
  String taskShowcaseCompletedCount(int completed, int total) {
    return '$completed / $total färdigt';
  }

  @override
  String taskShowcaseDueDate(String date) {
    return 'Två: $date';
  }

  @override
  String get taskShowcaseJumpToSection => 'Hoppa till avsnitt';

  @override
  String get taskShowcaseLinked => 'Länkad';

  @override
  String get taskShowcaseNoResults => 'Inga uppgifter matchar din sökning.';

  @override
  String get taskShowcaseReadMore => 'Läs mer';

  @override
  String taskShowcaseRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inspelningar',
      one: '1 inspelning',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppgifter',
      one: '1 uppgift',
    );
    return '$_temp0';
  }

  @override
  String get taskShowcaseTaskDescription => 'Uppgiftsbeskrivning';

  @override
  String get taskShowcaseTimeTracker => 'Tidsspårare';

  @override
  String get taskShowcaseTodo => 'Alla';

  @override
  String get taskShowcaseTodos => 'Alla';

  @override
  String get tasksLabelFilterAll => 'Alla';

  @override
  String get tasksLabelFilterTitle => 'Etikett';

  @override
  String get tasksLabelFilterUnlabeled => 'Omärkt';

  @override
  String get tasksLabelsDialogClose => 'Stäng';

  @override
  String get tasksLabelsSheetApply => 'Tillämpa';

  @override
  String get tasksLabelsSheetSearchHint => 'Söketiketter...';

  @override
  String get tasksLabelsUpdateFailed =>
      'Misslyckades med att uppdatera etiketterna';

  @override
  String get tasksListCompactModeTooltip => 'Kompakt lista';

  @override
  String get tasksListExpandedModeTooltip => 'Detaljerad lista';

  @override
  String get tasksListLoadFailed => 'Dina uppgifter kunde inte läsas in';

  @override
  String get tasksListRetry => 'Försök igen';

  @override
  String get tasksPriorityFilterAll => 'Alla';

  @override
  String get tasksPriorityFilterTitle => 'Prioritet';

  @override
  String get tasksPriorityP0Description => 'Brådskande (så snart som möjligt)';

  @override
  String get tasksPriorityP1Description => 'Hög (snart)';

  @override
  String get tasksPriorityP2Description => 'Medium (Standard)';

  @override
  String get tasksPriorityP3Description => 'Lågt (när som helst)';

  @override
  String get tasksPriorityPickerTitle => 'Välj prioritet';

  @override
  String get tasksQuickFilterUnassignedLabel => 'Otilldelat';

  @override
  String get tasksSavedFilterDeleteConfirmTooltip =>
      'Tryck igen för att ta bort';

  @override
  String get tasksSavedFilterDeleteTooltip => 'Ta bort sparat filter';

  @override
  String get tasksSavedFilterDragHandleSemantics => 'Dra för att omordna';

  @override
  String get tasksSavedFilterDueTodayMarker =>
      'Har uppgifter som förfaller i dag';

  @override
  String get tasksSavedFilterOverdueMarker => 'Har försenade uppgifter';

  @override
  String get tasksSavedFilterRenameSemantics => 'Byt namn på sparat filter';

  @override
  String get tasksSavedFiltersAllShort => 'Alla';

  @override
  String get tasksSavedFiltersAllTasks => 'Alla uppgifter';

  @override
  String get tasksSavedFiltersCustom => 'Anpassad';

  @override
  String get tasksSavedFiltersDeleteConfirmAction => 'Radera';

  @override
  String tasksSavedFiltersDeleteConfirmMessage(String name) {
    return 'Radera det sparade filtret \'$name\'? Det här kan inte göras ogjort.';
  }

  @override
  String tasksSavedFiltersDeleteConfirmNamed(String name) {
    return 'Bekräfta ta bort $name';
  }

  @override
  String tasksSavedFiltersDeleteNamed(String name) {
    return 'Radera $name';
  }

  @override
  String get tasksSavedFiltersDone => 'Klart';

  @override
  String get tasksSavedFiltersEdit => 'Redigera';

  @override
  String get tasksSavedFiltersFilterNameLabel => 'Filternamn';

  @override
  String get tasksSavedFiltersGroupSemantics => 'Uppgiftsfilter';

  @override
  String get tasksSavedFiltersManageTooltip => 'Hantera uppgiftsfilter';

  @override
  String tasksSavedFiltersPinNamed(String name) {
    return 'Fäst $name';
  }

  @override
  String get tasksSavedFiltersPinnedOnly => 'Endast fästa';

  @override
  String get tasksSavedFiltersPinnedOnlyEmpty =>
      'Inga fästa filter än. Stäng av ”Endast fästa” och fäst de filter du vill ha i sikte.';

  @override
  String get tasksSavedFiltersRailButton => 'Vyer';

  @override
  String tasksSavedFiltersRenameNamed(String name) {
    return 'Byt namn på $name';
  }

  @override
  String get tasksSavedFiltersReorderHelper =>
      'Dra för att ställa in ordningen. De fem första filtren finns i sidofältet.';

  @override
  String get tasksSavedFiltersReorderHelperPinned =>
      'Dra för att ställa in ordningen. Fästa filter finns i sidofältet.';

  @override
  String get tasksSavedFiltersSaveAsNewButtonLabel => 'Spara som ny...';

  @override
  String get tasksSavedFiltersSaveAsNewDescription =>
      'Låt det befintliga filtret vara oförändrat och skapa ett separat.';

  @override
  String get tasksSavedFiltersSaveAsNewTitle => 'Spara som ett nytt filter';

  @override
  String get tasksSavedFiltersSaveButtonLabel => 'Spara filter...';

  @override
  String get tasksSavedFiltersSaveChoiceIntro =>
      'Välj om du vill uppdatera sparat filter eller skapa ett separat.';

  @override
  String get tasksSavedFiltersSaveChoiceTitle => 'Spara filter';

  @override
  String get tasksSavedFiltersSaveError =>
      'Kunde inte rädda det här filtret. Försök igen.';

  @override
  String get tasksSavedFiltersSavePageHelper =>
      'Ge detta filter ett kort namn. Du kan ordna om det senare i Uppgiftsfiltren.';

  @override
  String get tasksSavedFiltersSavePopupCancel => 'Avbryt';

  @override
  String get tasksSavedFiltersSavePopupHint =>
      't.ex. blockerad eller i vänteläge';

  @override
  String get tasksSavedFiltersSavePopupSave => 'Spara';

  @override
  String get tasksSavedFiltersSavePopupTitle => 'Namnge detta filter';

  @override
  String get tasksSavedFiltersSheetTitle => 'Uppgiftsfilter';

  @override
  String get tasksSavedFiltersShowLess => 'Visa färre';

  @override
  String tasksSavedFiltersShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fler sparade filter',
      one: '1 fler sparade filter',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppgifter',
      one: '1 uppgift',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersUnpinNamed(String name) {
    return 'Lossa $name';
  }

  @override
  String get tasksSavedFiltersUpdateButtonLabel => 'Uppdatera filter';

  @override
  String get tasksSavedFiltersUpdateExistingDescription =>
      'Byt ut dess sparade kriterier mot den nuvarande filterkonfigurationen.';

  @override
  String get tasksSavedFiltersUpdateExistingTitle =>
      'Uppdatera befintligt filter';

  @override
  String get tasksSavedFilterToastDeleted => 'Filter borttaget';

  @override
  String tasksSavedFilterToastSaved(String name) {
    return 'Filtret \'$name\' sparades';
  }

  @override
  String tasksSavedFilterToastUpdated(String name) {
    return 'Filtret \'$name\' uppdaterades';
  }

  @override
  String get tasksSearchNoLinkedTasks =>
      'Inga kopplade uppgifter hittades för den här pull requesten.';

  @override
  String get tasksSearchResultsSection => 'Resultat';

  @override
  String get tasksShowCreationDate => 'Showens skapandedatum på korten';

  @override
  String get tasksShowDueDate => 'Visa inlämningsdatum på korten';

  @override
  String get tasksSortByCreationDate => 'Skapad';

  @override
  String get tasksSortByDueDate => 'Förfallodatum';

  @override
  String get tasksSortByLabel => 'Sortera efter';

  @override
  String get tasksSortByPriority => 'Prioritet';

  @override
  String get taskStatusAll => 'Alla';

  @override
  String get taskStatusBlocked => 'Blockerad';

  @override
  String get taskStatusDone => 'Klart';

  @override
  String get taskStatusGroomed => 'Förberedd';

  @override
  String get taskStatusInProgress => 'Pågående';

  @override
  String get taskStatusLabel => 'Status:';

  @override
  String get taskStatusOnHold => 'På vänt';

  @override
  String get taskStatusOpen => 'Öppet';

  @override
  String get taskStatusRejected => 'Avvisad';

  @override
  String get taskTitleEmpty => 'Ingen titel';

  @override
  String get taskTitlePrompt => 'Ge uppgiften ett namn';

  @override
  String get taskUntitled => '(utan titel)';

  @override
  String get thinkingDisclosureCopied => 'Motivering kopierad';

  @override
  String get thinkingDisclosureCopy => 'Kopiera resonemang';

  @override
  String get thinkingDisclosureHide => 'Göm resonemanget';

  @override
  String get thinkingDisclosureShow => 'Show-resonemang';

  @override
  String get thinkingDisclosureStateCollapsed => 'kollapsade';

  @override
  String get thinkingDisclosureStateExpanded => 'Utökad';

  @override
  String get timeEntryItemEnd => 'Slut';

  @override
  String get timeEntryItemRunning => 'Löpning';

  @override
  String get timeEntryItemStart => 'Start';

  @override
  String get timelineDayToday => 'I dag';

  @override
  String get timelineDayYesterday => 'I går';

  @override
  String get timelineLoadOlder => 'Ladda äldre';

  @override
  String get timelineRetryTranscription => 'Försök igen';

  @override
  String get timelineShowLess => 'Visa mindre';

  @override
  String get timelineShowMore => 'Visa mer';

  @override
  String get timelineTranscribing => 'Transkriberar…';

  @override
  String get timelineTranscriptionFailed => 'Transkriberingen misslyckades';

  @override
  String get timelineTranscriptMissing => 'Inte transkriberad';

  @override
  String timeTunnelAddToEvent(String title) {
    return 'Lägg till i $title';
  }

  @override
  String timeTunnelAfter(String memory) {
    return 'Efter: $memory';
  }

  @override
  String get timeTunnelAllMonths => 'Alla månader';

  @override
  String get timeTunnelAllOfDay => 'Allt från den dagen';

  @override
  String timeTunnelAround(String title) {
    return 'Runt $title';
  }

  @override
  String get timeTunnelBackToToday => 'Tillbaka till i dag';

  @override
  String timeTunnelBefore(String memory) {
    return 'Före: $memory';
  }

  @override
  String get timeTunnelBegins => 'Där det börjar';

  @override
  String get timeTunnelBiographer => 'Biografiassistent';

  @override
  String get timeTunnelBiographerBusy => 'Ett ögonblick…';

  @override
  String get timeTunnelBiographerChanged =>
      'Något har ändrats under tiden. Försök igen.';

  @override
  String get timeTunnelBiographerEmpty => 'Vad ska vara annorlunda?';

  @override
  String get timeTunnelBiographerHint => 'Säg det med dina egna ord';

  @override
  String get timeTunnelBiographerNoModel =>
      'Det finns ingen AI-modell att använda än. Välj en standardprofil i inställningarna, eller skriv själv.';

  @override
  String get timeTunnelBiographerReady => 'Så här skulle det kunna låta.';

  @override
  String get timeTunnelBiographerShorter => 'Gör det kortare';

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
    return 'Bekräftat $date, ändrat sedan dess';
  }

  @override
  String get timeTunnelChapterConfirm => 'Bekräfta';

  @override
  String timeTunnelChapterConfirmedOn(String date) {
    return 'Bekräftat $date';
  }

  @override
  String get timeTunnelChapterDeleteMessage =>
      'Texten och dess tidigare versioner tas bort på alla enheter. Dina anteckningar och samtalet finns kvar.';

  @override
  String get timeTunnelChapterDeleteTitle => 'Radera den här texten?';

  @override
  String get timeTunnelChapterEdit => 'Redigera texten';

  @override
  String get timeTunnelChapterGoOn => 'Prata vidare';

  @override
  String timeTunnelChapterOffer(String month) {
    return 'Hur var $month för dig? Berätta för mig, så hjälper jag dig att säga det med några meningar.';
  }

  @override
  String get timeTunnelChapterTalk => 'Prata om det';

  @override
  String get timeTunnelChooseQuote => 'Välj ett avsnitt';

  @override
  String get timeTunnelChooseQuoteHint => 'Tryck på orden du vill höra igen.';

  @override
  String timeTunnelChooseSpan(String shown) {
    return '$shown, välj vad du flyger genom';
  }

  @override
  String get timeTunnelEmpty =>
      'Det här året är fortfarande öppen, mörk rymd. Händelser du sparar, tid du lägger på ett projekt och avstämningar med människor lyser upp det.';

  @override
  String get timeTunnelEventAround => 'Allt runtomkring';

  @override
  String get timeTunnelEverything => 'Allt';

  @override
  String timeTunnelFirstEntry(String date) {
    return 'Första posten, $date';
  }

  @override
  String get timeTunnelFlight => 'Flygning';

  @override
  String get timeTunnelFlyThrough => 'Flyg genom';

  @override
  String timeTunnelFlyThroughMonth(String month) {
    return 'Flyg genom $month';
  }

  @override
  String timeTunnelGoalAverage(String goal, String value) {
    return '$goal: i snitt $value';
  }

  @override
  String timeTunnelGoalPerDay(String goal, String value) {
    return '$goal: i snitt $value om dagen';
  }

  @override
  String timeTunnelGoalPerWeek(String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gånger den veckan',
      one: 'en gång den veckan',
    );
    return '$goal: $_temp0';
  }

  @override
  String get timeTunnelGoTo => 'Gå till';

  @override
  String timeTunnelGoToYear(String year) {
    return 'Gå till $year';
  }

  @override
  String get timeTunnelKeepQuiet => 'Låt det vila';

  @override
  String timeTunnelLightHint(String goal) {
    return '$goal: varmare under de bra veckorna';
  }

  @override
  String get timeTunnelLightTitle => 'Vad som lyser upp året';

  @override
  String get timeTunnelLoadError => 'Året kunde inte läsas på den här enheten.';

  @override
  String get timeTunnelMakeEvent => 'Gör till evenemang';

  @override
  String get timeTunnelMattered => 'Det här betydde något';

  @override
  String timeTunnelMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minnen',
      one: 'Ett minne',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelMonthBannerCta => 'Se tillbaka';

  @override
  String timeTunnelMonthBannerHeadline(String month) {
    return 'Din $month är klar.';
  }

  @override
  String timeTunnelMonthBannerSemanticLabel(String month) {
    return 'Banner om din $month';
  }

  @override
  String get timeTunnelMonthEmpty => 'Inga minnen';

  @override
  String get timeTunnelMonthNoteFailed =>
      'Anteckningen kunde inte sparas. Dina ord finns kvar här.';

  @override
  String timeTunnelMonthNoteHint(String month) {
    return 'Hur var $month?';
  }

  @override
  String get timeTunnelMonthNotes => 'Dina anteckningar';

  @override
  String get timeTunnelMonthOthers => 'Också den här månaden';

  @override
  String get timeTunnelMonths => 'Månader';

  @override
  String get timeTunnelMonthTime => 'Vart tiden tog vägen';

  @override
  String get timeTunnelNewerMemory => 'Nyare minne';

  @override
  String get timeTunnelNextMemory => 'Nästa minne';

  @override
  String get timeTunnelNothingTracked => 'Ingen tid registrerad';

  @override
  String get timeTunnelOlderMemory => 'Äldre minne';

  @override
  String get timeTunnelOpenCheckIn => 'Öppna avstämning';

  @override
  String get timeTunnelOpenDay => 'Öppna dagen';

  @override
  String get timeTunnelOpenEvent => 'Öppna evenemang';

  @override
  String get timeTunnelOpenPerson => 'Öppna person';

  @override
  String get timeTunnelOpenProject => 'Öppna projekt';

  @override
  String get timeTunnelOpenReport => 'Öppna rapporten';

  @override
  String get timeTunnelOurTime => 'Vår tid';

  @override
  String get timeTunnelOwnWords => 'Med dina egna ord';

  @override
  String get timeTunnelPicturedPosts => 'Bara inlägg med bilder eller videor';

  @override
  String get timeTunnelPlay => 'Spela upp mitt år';

  @override
  String get timeTunnelPlayRecording => 'Spela hela inspelningen';

  @override
  String get timeTunnelQuieted =>
      'Vilar nu: en ljuspunkt tills du trycker på den.';

  @override
  String get timeTunnelQuietMemory => 'Vilande minne';

  @override
  String timeTunnelRailLabel(String year) {
    return 'Minnen från $year';
  }

  @override
  String get timeTunnelRemoveQuote => 'Ta bort citatet';

  @override
  String get timeTunnelReport => 'Rapport';

  @override
  String get timeTunnelShowEverything => 'Visa allt';

  @override
  String get timeTunnelShowIn => 'Visa i tidstunneln';

  @override
  String get timeTunnelShowPosts => 'Visa inlägg från sociala medier';

  @override
  String get timeTunnelShowQuiet => 'Visa vilande minnen';

  @override
  String get timeTunnelShowQuietHint => 'Tills du lämnar tunneln';

  @override
  String get timeTunnelShowThatWeek => 'Visa hela den veckan';

  @override
  String get timeTunnelShowTime => 'Visa registrerad tid';

  @override
  String get timeTunnelShowTimeHint => 'Timmarna för varje vecka, vid minnena';

  @override
  String timeTunnelStepsPerDay(String steps) {
    return 'I snitt $steps steg om dagen';
  }

  @override
  String timeTunnelSummaryProjectDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projekt, $count dagar',
      one: 'Projekt, en dag',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryProjectWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projekt, $count veckor',
      one: 'Projekt, en vecka',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Resa, $count dagar',
      one: 'Resa, en dag',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Resa, $count veckor',
      one: 'Resa, en vecka',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelThatWeek => 'Den veckan';

  @override
  String get timeTunnelThisWeek => 'Den här veckan';

  @override
  String get timeTunnelTick => 'Lätt tick';

  @override
  String get timeTunnelTickHint =>
      'En kort vibration för varje minne du passerar';

  @override
  String get timeTunnelTitle => 'Tidstunnel';

  @override
  String get timeTunnelTogetherToday => 'Ni två, i dag';

  @override
  String timeTunnelTracked(String time) {
    return '$time registrerat';
  }

  @override
  String get timeTunnelTrailAll => 'Allt';

  @override
  String get timeTunnelViewOptions => 'Visning';

  @override
  String timeTunnelWeeksBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veckor tillbaka',
      one: 'En vecka tillbaka',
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
      other: '$count år tillbaka',
      one: 'Ett år tillbaka',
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
      'Transkribera tal på den här enheten utan server. Ladda ner de språk du talar och välj sedan ett i din inferensprofil.';

  @override
  String get tinyAsrSearchHint => 'Sök språk';

  @override
  String get transcriptCorrectionNotSaved =>
      'Ditt svar kunde inte sparas. Försök igen.';

  @override
  String transcriptCorrectionSemantics(String heard, String term) {
    return '$heard, föreslagen rättelse: $term';
  }

  @override
  String get transcriptCorrectionsHint =>
      'Dina ord förblir som de är tills du godkänner en rättelse.';

  @override
  String get transcriptCorrectionsHintSummaryWaits =>
      'Dina ord förblir som de är tills du godkänner en rättelse. Sammanfattningen väntar på ditt svar.';

  @override
  String transcriptCorrectionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hörde jag allt det här rätt?',
      one: 'Hörde jag det här rätt?',
    );
    return '$_temp0';
  }

  @override
  String transcriptLanguageLabel(String language) {
    return 'Språk: $language';
  }

  @override
  String transcriptModelLabel(String provider, String model) {
    return 'Modell: $provider, $model';
  }

  @override
  String ttsModelDownloadConfirm(String size) {
    return 'Hämta ($size)';
  }

  @override
  String ttsModelDownloadMessage(String size) {
    return 'Uppläsning körs på den här enheten och kräver en engångsnedladdning av röstmodellen på $size. Wi-Fi rekommenderas.';
  }

  @override
  String get ttsModelDownloadTitle => 'Hämta röstmodellen?';

  @override
  String unifiedGoalsArchivedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Arkiverade mål · $count',
      one: 'Arkiverat mål · 1',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsEmptyInvitation =>
      'Berätta för din coach vad du vill i år. Det blir ett mål med ett första steg.';

  @override
  String get unifiedGoalStatusAchieved => 'Målet nått';

  @override
  String get unifiedGoalStatusAtRisk => 'I riskzonen';

  @override
  String get unifiedGoalStatusRecovering => 'På väg tillbaka';

  @override
  String unifiedGoalSummaryAllOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alla $count vanor är på rätt spår – inget behövs i dag.',
      one: 'Din vana är på rätt spår – inget behövs i dag.',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalSummaryNoData =>
      'Inget registrerat ännu. Logga en vana eller lägg till något att följa.';

  @override
  String unifiedGoalSummaryPartial(int onTrack, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$onTrack av $total vanor på rätt spår',
      one: '$onTrack av 1 vana på rätt spår',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsUngroupedHabitsHeader => 'Utan mål';

  @override
  String get unlinkButton => 'Avlänka';

  @override
  String unlinkTaskConfirmNamed(String title) {
    return 'Koppla bort „$title“? Själva uppgiften raderas inte.';
  }

  @override
  String get unlinkTaskFailedMessage =>
      'Det gick inte att koppla bort uppgiften. Försök igen.';

  @override
  String get unlinkTaskTitle => 'Koppla bort uppgiften';

  @override
  String get videoCannotPlay => 'Den här videon kan inte spelas upp.';

  @override
  String get videoExitFullScreen => 'Avsluta helskärm';

  @override
  String get videoFullScreen => 'Helskärm';

  @override
  String get videoNotOnThisDevice =>
      'Den här videon finns inte på den här enheten än. Är den för stor för din synkserver stannar den på enheten där du lade till den.';

  @override
  String get videoPause => 'Pausa video';

  @override
  String get videoPlay => 'Spela upp video';

  @override
  String get videoStaysOnThisDevice =>
      'För stor för din synkserver, så den här videon stannar på den här enheten.';

  @override
  String get videoTimeline => 'Videons tidslinje';

  @override
  String get viewMenuTitle => 'Vy';

  @override
  String get viewMenuZoomIn => 'Zooma in';

  @override
  String get viewMenuZoomOut => 'Zooma ut';

  @override
  String get viewMenuZoomReset => 'Faktisk storlek';

  @override
  String get voiceAutoSend => 'Skicka när jag har talat klart';

  @override
  String get voiceNoteInboxDismiss => 'Behåll som anteckning';

  @override
  String get voiceNoteInboxKept => 'Borttagen från den här listan';

  @override
  String get voiceNoteInboxKeptDescription =>
      'Inspelningen finns kvar i din loggbok.';

  @override
  String get voiceNoteInboxMakeTask => 'Gör den till en uppgift';

  @override
  String get voiceNoteInboxMakeTaskFailed =>
      'Det gick inte att skapa uppgiften';

  @override
  String get voiceNoteInboxMakeTaskFailedDescription =>
      'Röstanteckningen finns kvar.';

  @override
  String get voiceNoteInboxTitle => 'Röstanteckningar utan uppgift';

  @override
  String get voiceNoteInboxUntitled => 'Inte transkriberad än';

  @override
  String get whatsNewBadgeNew => 'NYTT';

  @override
  String get whatsNewDoneButton => 'Klart';

  @override
  String get whatsNewSkipButton => 'Hoppa över';

  @override
  String get yearInSpaceTitle => 'Året i rymden';

  @override
  String get yearInSpaceUnavailable =>
      'Året i rymden behöver 3D-grafik, som inte startade på den här enheten.';
}
