// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get activeLabel => 'Actief';

  @override
  String get addActionAddEvent => 'Evenement toevoegen';

  @override
  String get addActionAddEventHint => 'Maakt een evenement en opent het.';

  @override
  String get addActionAddImageFromClipboard => 'Afbeelding plakken';

  @override
  String get addActionAddImageFromClipboardHint =>
      'Voegt de afbeelding van je klembord toe.';

  @override
  String get addActionAddScreenshot => 'Schermafbeelding maken';

  @override
  String get addActionAddScreenshotHint =>
      'Sluit dit menu en legt daarna het scherm vast.';

  @override
  String get addActionAddTask => 'Taak';

  @override
  String get addActionAddTimer => 'Timer';

  @override
  String get addActionAddTimeRecording => 'Timerinvoer';

  @override
  String get addActionCreateLinkedTask => 'Nieuwe taak koppelen';

  @override
  String get addActionCreateLinkedTaskHint =>
      'Maakt en opent een nieuwe taak die aan deze gekoppeld is.';

  @override
  String get addActionCreateTask => 'Taak toevoegen';

  @override
  String get addActionCreateTaskHint => 'Maakt een nieuwe taak en opent die.';

  @override
  String get addActionImportImage => 'Afbeelding importeren';

  @override
  String get addActionImportImageHint => 'Opent je galerij of bestandskiezer.';

  @override
  String get addActionImportVideo => 'Video importeren';

  @override
  String get addActionPasteImageFailed =>
      'Kon geen afbeelding van het klembord plakken';

  @override
  String get addActionStartTimer => 'Timer starten';

  @override
  String get addActionStartTimerHint => 'Begint meteen met tijdregistratie.';

  @override
  String get addHabitCommentLabel => 'Opmerking';

  @override
  String get addHabitDateLabel => 'Voltooid op';

  @override
  String get addLinkedEntryLabel => 'Gekoppeld item toevoegen';

  @override
  String get addMeasurementCommentLabel => 'Opmerking';

  @override
  String get addMeasurementDateLabel => 'Waargenomen bij';

  @override
  String get addMeasurementSaveButton => 'Opslaan';

  @override
  String get addToDictionary => 'Toevoegen aan woordenboek';

  @override
  String get addToDictionaryDuplicate => 'Term bestaat al in woordenboek';

  @override
  String get addToDictionarySaveFailed => 'Opslaan woordenboek mislukt';

  @override
  String get addToDictionarySuccess => 'Term toegevoegd aan woordenboek';

  @override
  String get addToDictionaryTooLong => 'Te lang looptijd (max 50 tekens)';

  @override
  String agentABComparisonChoose(String option) {
    return 'Kies $option';
  }

  @override
  String agentABComparisonOption(String option) {
    return 'Optie $option';
  }

  @override
  String agentABComparisonPrefer(String option) {
    return 'Ik verkies optie $option';
  }

  @override
  String get agentBinaryChoiceNo => 'Nee';

  @override
  String get agentBinaryChoiceYes => 'Ja';

  @override
  String agentCardListenMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get agentCardSkipNextUpdate => 'Volgende update overslaan';

  @override
  String agentCardSummaryAge(String age) {
    return 'Samenvatting bijgewerkt $age';
  }

  @override
  String get agentCardUpdate => 'Bijwerken';

  @override
  String get agentCategoryRatingsScaleMax => 'Eerst repareren';

  @override
  String get agentCategoryRatingsScaleMin => 'Laat maar';

  @override
  String agentCategoryRatingsStarLabel(int starIndex, int totalStars) {
    return '$starIndex van $totalStars sterren';
  }

  @override
  String get agentCategoryRatingsSubmit => 'Gebruik deze prioriteiten';

  @override
  String get agentCategoryRatingsSubtitle =>
      'Hoe belangrijk is het dat ik elk van deze repareer? 1 betekent laat het met rust, 5 betekent het eerst oplossen.';

  @override
  String get agentCategoryRatingsTitle => 'Help me prioriteren';

  @override
  String agentChatFailedOutOfCredit(String message) {
    return 'Het tegoed bij je AI-provider is op: $message';
  }

  @override
  String agentChatFailedProviderSaid(String message) {
    return 'Je AI-provider antwoordde: $message';
  }

  @override
  String agentControlsActionError(String error) {
    return 'Actie mislukt: $error';
  }

  @override
  String get agentControlsDeleteButton => 'Permanent verwijderen';

  @override
  String get agentControlsDeleteDialogContent =>
      'Dit zal alle gegevens voor deze agent permanent verwijderen, inclusief de geschiedenis, rapporten en observaties. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get agentControlsDeleteDialogTitle => 'Agent verwijderen?';

  @override
  String get agentControlsDestroyButton => 'Vernietigen';

  @override
  String get agentControlsDestroyDialogContent =>
      'Dit zal de agent permanent uitschakelen en de geschiedenis zal bewaard blijven voor controle.';

  @override
  String get agentControlsDestroyDialogTitle => 'Agent vernietigen?';

  @override
  String get agentControlsDestroyedMessage => 'Deze agent is vernietigd.';

  @override
  String get agentControlsPauseButton => 'Pauze';

  @override
  String get agentControlsReanalyzeButton => 'Heranalyseren';

  @override
  String get agentControlsResumeButton => 'Hervatten';

  @override
  String get agentConversationEmpty => 'Nog geen gesprekken.';

  @override
  String get agentConversationLiveBanner =>
      'De agent werkt nog aan dit gesprek. Als je hem stopt, blijven opgeslagen berichten bewaard en wordt het antwoord in uitvoering weggegooid.';

  @override
  String get agentConversationStopped => 'Gestopt';

  @override
  String agentConversationThreadSummary(
    int messageCount,
    int toolCallCount,
    String shortId,
  ) {
    return '$messageCount berichten, $toolCallCount tool calls · $shortId';
  }

  @override
  String agentConversationTokenCount(String tokenCount) {
    return '$tokenCount tokens';
  }

  @override
  String get agentDefaultProfileLabel => 'Standaard inferentieprofiel';

  @override
  String agentDetailErrorLoading(String error) {
    return 'Fout bij laden: $error';
  }

  @override
  String get agentDetailNotFound => 'Agent niet gevonden.';

  @override
  String get agentDetailUnexpectedType => 'Onverwacht entiteitstype.';

  @override
  String get agentEvolutionApprovalRate => 'Goedkeuringssnelheid';

  @override
  String get agentEvolutionChartMttrTrend => 'MTTR Trend';

  @override
  String get agentEvolutionChartSuccessRateTrend => 'Trend voor succes';

  @override
  String get agentEvolutionChartVersionPerformance => 'Op versie';

  @override
  String get agentEvolutionChartWakeHistory => 'Geschiedenis van wekmomenten';

  @override
  String get agentEvolutionChatPlaceholder =>
      'Deel feedback of vraag naar prestaties...';

  @override
  String get agentEvolutionCurrentDirectives => 'Huidige richtlijnen';

  @override
  String get agentEvolutionHistoryTitle => 'Evolution-geschiedenis';

  @override
  String get agentEvolutionMetricActive => 'Actief';

  @override
  String get agentEvolutionMetricAvgDuration => 'Gem. duur';

  @override
  String get agentEvolutionMetricFailures => 'Mislukt';

  @override
  String get agentEvolutionMetricSuccess => 'Succes';

  @override
  String get agentEvolutionMetricWakes => 'Wekmomenten';

  @override
  String get agentEvolutionNoSessions => 'Nog geen evolutiesessies';

  @override
  String get agentEvolutionNoteRecorded => 'Notitie opgenomen';

  @override
  String get agentEvolutionProposalApprovalFailed => 'Goedkeuring mislukt';

  @override
  String get agentEvolutionProposalRationale => 'Rationeel';

  @override
  String get agentEvolutionProposalRejected => 'Voorstel verworpen';

  @override
  String get agentEvolutionProposalTitle => 'Voorgestelde wijzigingen';

  @override
  String get agentEvolutionProposedDirectives => 'Voorgestelde richtlijnen';

  @override
  String get agentEvolutionSessionAbandoned =>
      'Sessie beëindigd zonder wijzigingen';

  @override
  String agentEvolutionSessionCompleted(int version) {
    return 'Sessie voltooid $version aangemaakt';
  }

  @override
  String get agentEvolutionSessionCount => 'Sessies';

  @override
  String get agentEvolutionSessionError =>
      'Evolution-sessie starten is mislukt';

  @override
  String agentEvolutionSessionProgress(int sessionNumber, int totalSessions) {
    return 'Directoraat $sessionNumber van $totalSessions';
  }

  @override
  String get agentEvolutionSessionStarting => 'Evolution sessie starten...';

  @override
  String agentEvolutionSessionTitle(int sessionNumber) {
    return 'Evolution #$sessionNumber';
  }

  @override
  String agentEvolutionSoulCurrentField(String field) {
    return 'Huidige $field';
  }

  @override
  String agentEvolutionSoulProposedField(String field) {
    return 'Vooruitlopend $field';
  }

  @override
  String get agentEvolutionStatusAbandoned => 'Verlaten';

  @override
  String get agentEvolutionStatusActive => 'Actief';

  @override
  String get agentEvolutionStatusCompleted => 'Voltooid';

  @override
  String get agentEvolutionTimelineFeedbackLabel => 'Terugkoppeling';

  @override
  String get agentEvolutionVersionProposed => 'Voorgestelde versie';

  @override
  String get agentFeedbackCategoryAccuracy => 'Nauwkeurigheid';

  @override
  String get agentFeedbackCategoryBreakdownTitle => 'Indeling van de categorie';

  @override
  String get agentFeedbackCategoryCommunication => 'Mededeling';

  @override
  String get agentFeedbackCategoryGeneral => 'Algemeen';

  @override
  String get agentFeedbackCategoryPrioritization => 'Prioriteit';

  @override
  String get agentFeedbackCategoryTimeliness => 'Tijdigheid';

  @override
  String get agentFeedbackCategoryTooling => 'Gereedschap';

  @override
  String get agentFeedbackClassificationTitle => 'Indeling van feedback';

  @override
  String get agentFeedbackExcellenceTitle => 'Excellentienotities';

  @override
  String get agentFeedbackGrievancesTitle => 'Grieven';

  @override
  String get agentFeedbackHighPriorityTitle => 'Feedback met hoge prioriteit';

  @override
  String agentFeedbackItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count onderdelen',
      one: '1 onderdeel',
    );
    return '$_temp0';
  }

  @override
  String get agentFeedbackSourceDecision => 'Besluit';

  @override
  String get agentFeedbackSourceMetric => 'Metrisch';

  @override
  String get agentFeedbackSourceObservation => 'Opmerkingen';

  @override
  String get agentFeedbackSourceRating => 'Waardering';

  @override
  String get agentFormSectionTitle => 'Je agent';

  @override
  String get agentInstancesEmptyFiltered =>
      'Geen instantie die overeenkomt met uw filters.';

  @override
  String get agentInstancesFilterClearAll => 'Alles wissen';

  @override
  String get agentInstancesFilterClearSection => 'Wissen';

  @override
  String get agentInstancesFilterSectionSoul => 'Ziel';

  @override
  String get agentInstancesFilterSectionStatus => 'Status';

  @override
  String get agentInstancesFilterSectionType => 'Type';

  @override
  String agentInstancesGroupActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actief',
      one: '1 actief',
    );
    return '$_temp0';
  }

  @override
  String get agentInstancesGroupBySoul => 'Ziel';

  @override
  String get agentInstancesGroupByStatus => 'Status';

  @override
  String get agentInstancesGroupByType => 'Type';

  @override
  String get agentInstancesKindEvolution => 'Evolution';

  @override
  String get agentInstancesKindTaskAgent => 'Taakbeheerder';

  @override
  String get agentInstancesPageTitle => 'Ambtenaren';

  @override
  String agentInstancesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instanties',
      one: '1 instantie',
    );
    return '$_temp0';
  }

  @override
  String agentInstancesResultCountFiltered(int filtered, int total) {
    return '$filtered van $total';
  }

  @override
  String get agentInstancesSearchClear => 'Zoeken wissen';

  @override
  String get agentInstancesSearchPlaceholder => 'Zoeken naar instanties...';

  @override
  String get agentInstancesSortName => 'Naam';

  @override
  String get agentInstancesSortOldest => 'Oudste';

  @override
  String get agentInstancesSortRecent => 'Recent';

  @override
  String get agentInstancesTitle => 'Instanties';

  @override
  String get agentInstancesToolbarFilters => 'Filters';

  @override
  String get agentInstancesToolbarGroupBy => 'Groeperen op';

  @override
  String get agentInstancesUnassignedSoul => 'Niet toegewezen';

  @override
  String get agentKnowledgeConfirm => 'Bevestigen';

  @override
  String get agentKnowledgeEdit => 'Bewerken';

  @override
  String get agentKnowledgeEditCancel => 'Annuleren';

  @override
  String get agentKnowledgeEditHookHint => 'Samenvatting in één regel';

  @override
  String get agentKnowledgeEditSave => 'Opslaan';

  @override
  String get agentKnowledgeEditStatementHint => 'Wat moet ik me herinneren?';

  @override
  String get agentKnowledgeEditTitle => 'Bewerk wat ik onthoud';

  @override
  String get agentKnowledgeEmpty =>
      'Nog niets. Ik zal onthouden wat je me vertelt.';

  @override
  String get agentKnowledgeFactOptions => 'Opties voor dit feit';

  @override
  String get agentKnowledgeLoadError =>
      'Wat ik heb geleerd kon niet worden geladen.';

  @override
  String get agentKnowledgeProposedHeader => 'Heb ik dit goed begrepen?';

  @override
  String get agentKnowledgeRetract => 'Vergeten';

  @override
  String get agentKnowledgeRetry => 'Opnieuw proberen';

  @override
  String get agentKnowledgeSaveFailed =>
      'Dat is niet opgeslagen. Probeer het opnieuw.';

  @override
  String get agentKnowledgeStale => 'Nog steeds waar?';

  @override
  String get agentKnowledgeStillTrueYes => 'Ja';

  @override
  String get agentKnowledgeTitle => 'Wat ik heb geleerd';

  @override
  String get agentLifecycleActive => 'Actief';

  @override
  String get agentLifecycleCreated => 'Aangemaakt';

  @override
  String get agentLifecycleDestroyed => 'Vernietigd';

  @override
  String get agentLifecycleDormant => 'Slapend';

  @override
  String get agentMessageKindAction => 'Actie';

  @override
  String get agentMessageKindMilestone => 'Mijlpaal';

  @override
  String get agentMessageKindObservation => 'Opmerkingen';

  @override
  String get agentMessageKindRetraction => 'Intrekking';

  @override
  String get agentMessageKindSummary => 'Samenvatting';

  @override
  String get agentMessageKindSystem => 'Systeem';

  @override
  String get agentMessageKindSystemPrompt => 'Systeemprompt';

  @override
  String get agentMessageKindThought => 'Dacht';

  @override
  String get agentMessageKindToolResult => 'Resultaat gereedschap';

  @override
  String get agentMessageKindUser => 'Gebruiker';

  @override
  String get agentMessagePayloadEmpty => '(geen inhoud)';

  @override
  String get agentMessagesEmpty => 'Nog geen berichten.';

  @override
  String agentMessagesErrorLoading(String error) {
    return 'Kon berichten niet laden: $error';
  }

  @override
  String get agentObservationsEmpty => 'Nog geen waarnemingen.';

  @override
  String get agentPendingWakesDeleteTooltip => 'Wekmoment verwijderen';

  @override
  String get agentPendingWakesEmptyFiltered =>
      'Geen wekmomenten die overeenkomen met je filters.';

  @override
  String get agentPendingWakesFilterSectionType => 'Type';

  @override
  String get agentPendingWakesGroupByType => 'Type';

  @override
  String get agentPendingWakesPendingLabel => 'In afwachting';

  @override
  String agentPendingWakesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wekmomenten',
      one: '1 wekmoment',
    );
    return '$_temp0';
  }

  @override
  String agentPendingWakesRunningHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nu aan de gang ($count)',
      one: 'Nu aan het werk',
    );
    return '$_temp0';
  }

  @override
  String get agentPendingWakesScheduledLabel => 'Gepland';

  @override
  String get agentPendingWakesSearchPlaceholder => 'Wekmomenten zoeken…';

  @override
  String get agentPendingWakesSortDueLatest => 'Laatst gepland';

  @override
  String get agentPendingWakesSortDueSoonest => 'Vroegst gepland';

  @override
  String get agentPendingWakesTitle => 'Wekcycli';

  @override
  String get agentReportHistoryBadge => 'Verslag';

  @override
  String get agentReportHistoryEmpty => 'Nog geen foto\'s van het rapport.';

  @override
  String get agentReportHistoryError =>
      'Er is een fout opgetreden bij het laden van de rapportgeschiedenis.';

  @override
  String get agentReportNone => 'Nog geen rapport beschikbaar.';

  @override
  String get agentRitualContinueAction => '1-op-1 voortzetten';

  @override
  String get agentRitualOpeningHint =>
      'Leest wat er is gebeurd sinds jullie laatste gesprek…';

  @override
  String get agentRitualReviewAction => '1-op-1 starten';

  @override
  String get agentRitualReviewNegativeSignals => 'Negatief';

  @override
  String get agentRitualReviewNeutralSignals => 'Neutraal';

  @override
  String get agentRitualReviewNoFeedback =>
      'Geen feedbacksignalen in dit venster';

  @override
  String get agentRitualReviewNoNegativeSignals =>
      'Geen negatieve feedbacksignalen in dit tabblad';

  @override
  String get agentRitualReviewNoNeutralSignals =>
      'Geen neutrale feedbacksignalen in dit tabblad';

  @override
  String get agentRitualReviewNoPositiveSignals =>
      'Geen positieve feedbacksignalen in dit tabblad';

  @override
  String get agentRitualReviewPositiveSignals => 'Positief';

  @override
  String get agentRitualReviewProposalSection => 'Huidig voorstel';

  @override
  String get agentRitualReviewSessionHistory => 'Eerdere 1-op-1\'s';

  @override
  String get agentRitualReviewTitle => '1-op-1';

  @override
  String get agentRitualSinceLastHeading => 'Sinds ons laatste gesprek';

  @override
  String get agentRitualStartHeading => 'Een 1-op-1 starten';

  @override
  String get agentRitualSummaryApprovedChangesHeading =>
      'Goedgekeurde wijzigingen';

  @override
  String get agentRitualSummaryConversationHeading => 'Gesprek';

  @override
  String get agentRitualSummaryRecapHeading => 'Sessie Hersluiten';

  @override
  String get agentRitualSummaryRoleAssistant => 'Agent';

  @override
  String get agentRitualSummaryRoleUser => 'Jij';

  @override
  String get agentRitualSummaryStartHint =>
      'Bekijk wat je dwarszat, wat werkte en wat er daarna zou moeten veranderen.';

  @override
  String get agentRitualSummaryTokensSinceLast =>
      'Tokens sinds de laatste 1-op-1';

  @override
  String get agentRitualSummaryWakeHistory30Days =>
      'Activiteit van wekmomenten (laatste 30 dagen)';

  @override
  String get agentRitualSummaryWakesSinceLast =>
      'Wekmomenten sinds de laatste 1-op-1';

  @override
  String get agentRitualTypingSemantics => 'De agent stelt een antwoord op';

  @override
  String agentRitualWakesSinceLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wekmomenten sinds jullie laatste 1-op-1',
      one: '1 wekmoment sinds jullie laatste 1-op-1',
    );
    return '$_temp0';
  }

  @override
  String get agentRunningIndicator => 'Uitvoeren';

  @override
  String get agentSessionProgressTitle => 'Voortgang van de zitting';

  @override
  String get agentSettingsSubtitle => 'Sjablonen, instanties en monitoring';

  @override
  String get agentSettingsTitle => 'Agents';

  @override
  String get agentSoulAntiSycophancyLabel => 'Antisycophancybeleid';

  @override
  String get agentSoulAssignedTemplatesTitle => 'Toegewezen sjablonen';

  @override
  String get agentSoulAssignmentLabel => 'Ziel';

  @override
  String get agentSoulCoachingStyleLabel => 'Coaching Style';

  @override
  String get agentSoulCreatedSuccess => 'Ziel aangemaakt';

  @override
  String get agentSoulCreateTitle => 'Ziel aanmaken';

  @override
  String get agentSoulDeleteConfirmBody =>
      'Dit zal de ziel en al zijn versies verwijderen.';

  @override
  String get agentSoulDeleteConfirmTitle => 'Ziel verwijderen';

  @override
  String get agentSoulDetailTitle => 'Zieldetail';

  @override
  String get agentSoulDisplayNameLabel => 'Naam';

  @override
  String get agentSoulEvolutionHistoryTitle => 'Ziel Evolution geschiedenis';

  @override
  String get agentSoulEvolutionNoSessions => 'Nog geen zielen evolutiesessies';

  @override
  String get agentSoulFieldAntiSycophancy => 'Antisycophancy';

  @override
  String get agentSoulFieldCoachingStyle => 'Coaching Style';

  @override
  String get agentSoulFieldToneBounds => 'Toongrenzen';

  @override
  String get agentSoulFieldVoice => 'Stem';

  @override
  String get agentSoulInfoTab => 'Informatie';

  @override
  String get agentSoulNoneAssigned => 'Geen ziel toegewezen';

  @override
  String get agentSoulNotFound => 'Ziel niet gevonden';

  @override
  String get agentSoulProposalSubtitle =>
      'Voorgestelde persoonlijkheidsveranderingen';

  @override
  String get agentSoulProposalTitle => 'Soul Personality Voorstel';

  @override
  String get agentSoulReviewStartAction => 'Persoonlijkheidstoets starten';

  @override
  String get agentSoulReviewStartHint =>
      'Start een persoonlijkheidsgerichte sessie om feedback te beoordelen en stem, toon, coaching stijl en directheid te ontwikkelen.';

  @override
  String agentSoulReviewTemplateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count templates die deze ziel delen',
      one: '1 template delen van deze ziel',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulReviewTitle => 'Ziel 1-op-1';

  @override
  String get agentSoulRollbackAction => 'Terug naar deze versie draaien';

  @override
  String agentSoulRollbackConfirm(int version) {
    return 'Terugdraaien naar versie $version? Alle sjablonen met behulp van deze ziel zal oppakken van de verandering.';
  }

  @override
  String get agentSoulSelectTitle => 'Selecteer Ziel';

  @override
  String get agentSoulsEmptyFiltered =>
      'Geen zielen die overeenkomen met je filters.';

  @override
  String get agentSoulSettingsTab => 'Instellingen';

  @override
  String agentSoulsResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zielen',
      one: '1 ziel',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulsSearchPlaceholder => 'Zoek zielen...';

  @override
  String get agentSoulsTitle => 'Zielen';

  @override
  String get agentSoulToneBoundsLabel => 'Toongrenzen';

  @override
  String get agentSoulVersionHistoryTitle => 'Versiegeschiedenis';

  @override
  String agentSoulVersionLabel(int version) {
    return 'Versie $version';
  }

  @override
  String get agentSoulVersionSaved => 'Nieuwe ziel versie opgeslagen';

  @override
  String get agentSoulVoiceDirectiveLabel => 'Spraakrichtlijn';

  @override
  String get agentsPageEmpty =>
      'Nog geen doelagenten. Maak er een aan en hij volgt stilletjes je voortgang.';

  @override
  String get agentsPageLoadFailed =>
      'Je agenten konden nu niet worden geladen.';

  @override
  String get agentStateConsecutiveFailures => 'Consecutieve storingen';

  @override
  String agentStateErrorLoading(String error) {
    return 'Laden van status is mislukt: $error';
  }

  @override
  String get agentStateHeading => 'State Info';

  @override
  String get agentStateLastWake => 'Laatste wekmoment';

  @override
  String get agentStateNextWake => 'Volgende wekmoment';

  @override
  String get agentStateRevision => 'Herziening';

  @override
  String get agentStateSleepingUntil => 'Slapen tot';

  @override
  String get agentStateWakeCount => 'Aantal wekmomenten';

  @override
  String get agentStopWakeStopping => 'Bezig met stoppen…';

  @override
  String get agentStopWakeTooltip => 'Stop de lopende inferentie';

  @override
  String get agentSuggestionTimeEntryUpdateCurrent => 'Lopend';

  @override
  String get agentSuggestionTimeEntryUpdateNoChange => '(ongewijzigd)';

  @override
  String get agentSuggestionTimeEntryUpdateProposed => 'Voorgesteld';

  @override
  String get agentSuggestionTimeEntryUpdateUnavailable =>
      'Oorspronkelijk item niet beschikbaar';

  @override
  String agentSummaryAddItem(Object title) {
    return 'Toevoegen: \"$title\"';
  }

  @override
  String agentSummaryArchiveItem(Object title) {
    return 'Archiveren: \"$title\"';
  }

  @override
  String agentSummaryAssignLabel(String label) {
    return 'Label toewijzen: ‘$label’';
  }

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Opname van $date in taakcontext samenvatten';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Opname van $date in de context van de gebeurtenis samenvatten';
  }

  @override
  String agentSummaryBackfillImageAnalysis(Object date) {
    return 'Beeldanalyse in taakcontext uitvoeren voor de afbeelding van $date';
  }

  @override
  String agentSummaryBackfillImageAnalysisEvent(Object date) {
    return 'Beeldanalyse in de context van de gebeurtenis uitvoeren voor de afbeelding van $date';
  }

  @override
  String agentSummaryBackfillTranscription(Object date) {
    return 'Spraakherkenning in taakcontext uitvoeren voor de opname van $date';
  }

  @override
  String agentSummaryBackfillTranscriptionEvent(Object date) {
    return 'Spraakherkenning in de context van de gebeurtenis uitvoeren voor de opname van $date';
  }

  @override
  String agentSummaryCheckItem(Object title) {
    return 'Afvinken: \"$title\"';
  }

  @override
  String agentSummaryCreateDocument(String title) {
    return 'Document \"$title\" aanmaken';
  }

  @override
  String agentSummaryCreateFollowUp(Object title) {
    return 'Vervolgtaak maken: \"$title\"';
  }

  @override
  String agentSummaryCreateFollowUpRelated(Object title, Object relation) {
    return 'Vervolgtaak maken: \"$title\" — $relation';
  }

  @override
  String agentSummaryCreateProject(Object project) {
    return 'Project \"$project\" maken en de taak erheen verplaatsen';
  }

  @override
  String agentSummaryCreateTask(Object title) {
    return 'Taak maken: $title';
  }

  @override
  String agentSummaryDocumentVersion(String title) {
    return 'Nieuwe versie van \"$title\"';
  }

  @override
  String agentSummaryFollowUpTask(Object title) {
    return 'Vervolgtaak: $title';
  }

  @override
  String agentSummaryGoalRevisionCadence(String value) {
    return 'Frequentie wijzigen naar $value';
  }

  @override
  String agentSummaryGoalRevisionPeriod(String value) {
    return 'Periode wijzigen naar $value';
  }

  @override
  String agentSummaryGoalRevisionScope(String value) {
    return 'geldt voor $value';
  }

  @override
  String agentSummaryGoalRevisionTarget(String value) {
    return 'Doel wijzigen naar $value';
  }

  @override
  String agentSummaryLinkPullRequest(String number, String title) {
    return 'Pull request #$number \"$title\" koppelen';
  }

  @override
  String agentSummaryMigrateItem(Object title) {
    return 'Verplaatsen naar vervolgtaak: \"$title\"';
  }

  @override
  String get agentSummaryRecommendNextSteps => 'Volgende stappen voorstellen';

  @override
  String agentSummaryRecommendNextStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volgende stappen voorstellen',
      one: '1 volgende stap voorstellen',
    );
    return '$_temp0';
  }

  @override
  String agentSummaryRestoreItem(Object title) {
    return 'Herstellen: \"$title\"';
  }

  @override
  String agentSummaryReviseTimeEntryText(Object summary) {
    return 'Tekst van de tijdregistratie herzien: \"$summary\"';
  }

  @override
  String agentSummarySetDueDate(Object date) {
    return 'Deadline instellen op $date';
  }

  @override
  String agentSummarySetEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Schatting instellen op $minutes minuten',
      one: 'Schatting instellen op 1 minuut',
    );
    return '$_temp0';
  }

  @override
  String agentSummarySetLanguage(Object language) {
    return 'Taal instellen op \"$language\"';
  }

  @override
  String agentSummarySetPriority(Object priority) {
    return 'Prioriteit instellen op $priority';
  }

  @override
  String agentSummarySetProject(Object project) {
    return 'Verplaatsen naar project \"$project\"';
  }

  @override
  String agentSummarySetStatus(Object status) {
    return 'Status instellen op $status';
  }

  @override
  String agentSummarySetTitle(Object title) {
    return 'Titel instellen op \"$title\"';
  }

  @override
  String agentSummarySuggestEventTime(String range) {
    return 'Tijd van de gebeurtenis instellen op $range';
  }

  @override
  String get agentSummarySuggestFollowUpTask => 'Een vervolgtaak voorstellen';

  @override
  String get agentSummarySuggestNote =>
      'Deze notitie aan de gebeurtenis toevoegen';

  @override
  String agentSummarySuggestPerson(Object name) {
    return '$name was erbij';
  }

  @override
  String get agentSummarySuggestPersonUnnamed => 'Iemand was erbij';

  @override
  String agentSummaryTimeEntry(Object range, Object summary) {
    return 'Tijdregistratie $range: \"$summary\"';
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
    return 'vanaf $start';
  }

  @override
  String agentSummaryTimeRangeUntil(Object end) {
    return 'tot $end';
  }

  @override
  String agentSummaryUncheckItem(Object title) {
    return 'Vinkje verwijderen: \"$title\"';
  }

  @override
  String agentSummaryUpdateItem(Object title) {
    return 'Wijzigen: \"$title\"';
  }

  @override
  String agentSummaryUpdateProjectStatus(Object status) {
    return 'Projectstatus instellen op $status';
  }

  @override
  String get agentSummaryUpdateTimeEntry => 'Tijdregistratie bijwerken';

  @override
  String agentSummaryUpdateTimeEntryRange(Object range) {
    return 'Tijdregistratie $range bijwerken';
  }

  @override
  String agentSummaryUpdateTimeEntryRangeText(Object range, Object summary) {
    return 'Tijdregistratie $range bijwerken: \"$summary\"';
  }

  @override
  String get agentTabActivity => 'Activiteit';

  @override
  String get agentTabConversations => 'Gesprekken';

  @override
  String get agentTabObservations => 'Opmerkingen';

  @override
  String get agentTabReports => 'Verslagen';

  @override
  String get agentTabStats => 'Statistieken';

  @override
  String get agentTemplateAggregateTokenUsageHeading =>
      'Geaggregeerd Tokengebruik';

  @override
  String get agentTemplateAssignedLabel => 'Sjabloon';

  @override
  String get agentTemplateCreatedSuccess => 'Sjabloon aangemaakt';

  @override
  String get agentTemplateCreateTitle => 'Sjabloon aanmaken';

  @override
  String get agentTemplateDeleteConfirm =>
      'Deze sjabloon verwijderen? Dit kan niet ongedaan worden gemaakt.';

  @override
  String get agentTemplateDeleteHasInstances =>
      'Kan niet verwijderen: actieve agenten gebruiken dit sjabloon.';

  @override
  String get agentTemplateDisplayNameLabel => 'Naam';

  @override
  String get agentTemplateEditTitle => 'Sjabloon bewerken';

  @override
  String get agentTemplateEvolutionTab => 'Evolutie';

  @override
  String get agentTemplateEvolveApprove => 'Afstemming & Opslaan';

  @override
  String get agentTemplateEvolveReject => 'Weigeren';

  @override
  String get agentTemplateGeneralDirectiveHint =>
      'Definieer de persoonlijkheid, instrumenten, doelstellingen en interactiestijl van de agent...';

  @override
  String get agentTemplateGeneralDirectiveLabel => 'Algemene richtlijn';

  @override
  String get agentTemplateInstanceBreakdownHeading => 'Verdeling per ingang';

  @override
  String agentTemplateInstanceLastActive(String date) {
    return 'Laatste wake: $date';
  }

  @override
  String get agentTemplateInstanceNeverActive => 'Nooit gewekt';

  @override
  String get agentTemplateInstanceOpenTask => 'Taak openen';

  @override
  String get agentTemplateInstancesEmpty => 'Nog geen instanties.';

  @override
  String get agentTemplateInstancesHeading => 'Instanties';

  @override
  String agentTemplateInstanceStarted(String date) {
    return 'Gestart op $date';
  }

  @override
  String get agentTemplateKindDayAgent => 'Dagagent';

  @override
  String get agentTemplateKindEventAgent => 'Gebeurtenisagent';

  @override
  String get agentTemplateKindImprover => 'Sjabloonverbeteraar';

  @override
  String get agentTemplateKindProjectAgent => 'Projectagent';

  @override
  String get agentTemplateKindTaskAgent => 'Taakbeheerder';

  @override
  String get agentTemplateMetricsTotalWakes => 'Totaal aantal wekmomenten';

  @override
  String get agentTemplateNoneAssigned => 'Geen sjabloon toegewezen';

  @override
  String get agentTemplateNoTemplates =>
      'Geen sjablonen beschikbaar. Maak er eerst een in Instellingen.';

  @override
  String get agentTemplateNotFound => 'Sjabloon niet gevonden';

  @override
  String get agentTemplateNoVersions => 'Geen versies';

  @override
  String get agentTemplateReportDirectiveHint =>
      'Definieer de rapportstructuur, vereiste secties en opmaakregels...';

  @override
  String get agentTemplateReportDirectiveLabel => 'Verslagleggingsrichtlijn';

  @override
  String get agentTemplateReportsEmpty => 'Nog geen rapporten.';

  @override
  String get agentTemplateReportsTab => 'Verslagen';

  @override
  String get agentTemplateRollbackAction => 'Terug naar deze versie draaien';

  @override
  String agentTemplateRollbackConfirm(int version) {
    return 'Terugdraaien naar versie $version? De agent gebruikt deze versie bij zijn volgende wekmoment.';
  }

  @override
  String get agentTemplateSaveNewVersion => 'Opslaan';

  @override
  String get agentTemplateSelectTitle => 'Selecteer sjabloon';

  @override
  String get agentTemplatesEmptyFiltered =>
      'Geen sjablonen die overeenkomen met uw filters.';

  @override
  String get agentTemplateSettingsTab => 'Instellingen';

  @override
  String get agentTemplatesFilterSectionKind => 'Soort';

  @override
  String get agentTemplatesGroupByKind => 'Aardig';

  @override
  String get agentTemplatesGroupNone => 'Alles';

  @override
  String agentTemplatesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sjablonen',
      one: '1 sjabloon',
    );
    return '$_temp0';
  }

  @override
  String get agentTemplatesSearchPlaceholder => 'Sjablonen zoeken...';

  @override
  String get agentTemplateStatsTab => 'Statistieken';

  @override
  String get agentTemplateStatusActive => 'Actief';

  @override
  String get agentTemplateStatusArchived => 'Gearchiveerd';

  @override
  String get agentTemplatesTitle => 'Agent-sjablonen';

  @override
  String get agentTemplateSwitchHint =>
      'Om een ander sjabloon te gebruiken, vernietig dit middel en maak een nieuwe.';

  @override
  String get agentTemplateVersionHistoryTitle => 'Versiegeschiedenis';

  @override
  String agentTemplateVersionLabel(int version) {
    return 'Versie $version';
  }

  @override
  String get agentTemplateVersionSaved => 'Nieuwe versie opgeslagen';

  @override
  String get agentThreadReportLabel =>
      'Verslag opgesteld tijdens dit wekmoment';

  @override
  String get agentTokenUsageCachedTokens => 'In cache';

  @override
  String get agentTokenUsageCacheHitRate => 'Cachehits';

  @override
  String get agentTokenUsageEmpty =>
      'Nog geen gebruik van token geregistreerd.';

  @override
  String agentTokenUsageErrorLoading(String error) {
    return 'Laden van tokengebruik mislukt: $error';
  }

  @override
  String get agentTokenUsageHeading => 'Tokengebruik';

  @override
  String get agentTokenUsageInputTokens => 'Invoer';

  @override
  String get agentTokenUsageModel => 'Model';

  @override
  String get agentTokenUsageOutputTokens => 'Uitvoer';

  @override
  String get agentTokenUsageThoughtsTokens => 'Gedachten';

  @override
  String get agentTokenUsageTotalTokens => 'Totaal';

  @override
  String get agentTokenUsageWakeCount => 'Wekmomenten';

  @override
  String get agentUpdateIntervalDaily => 'Eén keer per dag';

  @override
  String get agentUpdateIntervalDecrease => 'Vaker bijwerken';

  @override
  String get agentUpdateIntervalHelp =>
      'Een wijziging in het project markeert de samenvatting als verouderd; een van je apparaten werkt hem bij in het volgende updatemoment. Nu bijwerken doet het meteen.';

  @override
  String get agentUpdateIntervalHint =>
      'Verouderde samenvattingen worden hooguit zo vaak bijgewerkt';

  @override
  String agentUpdateIntervalHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Elke $hours uur',
      one: 'Elk uur',
    );
    return '$_temp0';
  }

  @override
  String get agentUpdateIntervalIncrease => 'Minder vaak bijwerken';

  @override
  String get agentUpdateIntervalLabel => 'Updatefrequentie';

  @override
  String get agentWakeBudgetDecrease => 'Daglimiet verlagen';

  @override
  String get agentWakeBudgetExhausted =>
      'Limiet bereikt — automatische updates gaan morgen verder';

  @override
  String get agentWakeBudgetHelp =>
      'Automatische updates stoppen zodra de limiet is bereikt. Nu bijwerken werkt nog steeds, tot twee keer de limiet.';

  @override
  String get agentWakeBudgetIncrease => 'Daglimiet verhogen';

  @override
  String get agentWakeBudgetLabel => 'Dagelijkse limiet voor wekmomenten';

  @override
  String agentWakeBudgetUsage(int used, int max) {
    return 'Vandaag $used van $max gebruikt';
  }

  @override
  String agentWakeBudgetValue(int count) {
    return '$count per dag';
  }

  @override
  String agentWakeCadenceFollowCategory(String cadence) {
    return 'Categorie: $cadence';
  }

  @override
  String agentWakeCadenceFollowDefault(String cadence) {
    return 'App-standaard: $cadence';
  }

  @override
  String get agentWakeCadenceHourly => 'Hooguit elk uur';

  @override
  String get agentWakeCadenceLabel => 'Updateritme';

  @override
  String get agentWakeCadenceLive => '2 minuten na een wijziging';

  @override
  String get agentWakeCadenceRecordingsOnly => 'Alleen na opnames';

  @override
  String get aggregationDailyAvg => 'Daggemiddelde';

  @override
  String get aggregationDailyMax => 'Dagelijks maximum';

  @override
  String get aggregationDailySum => 'Dagelijks bedrag';

  @override
  String get aggregationHourlySum => 'Uurbedrag';

  @override
  String get aggregationNone => 'Grondwaarden';

  @override
  String get aiAssistantTitle => 'Genereren...';

  @override
  String get aiAttributionAgent => 'Agent';

  @override
  String get aiAttributionArtifactOutput => 'Uitvoer';

  @override
  String get aiAttributionCompletedAt => 'Voltooid om';

  @override
  String get aiAttributionCost => 'Kosten';

  @override
  String get aiAttributionCostUnknown => 'Kosten onbekend';

  @override
  String get aiAttributionCreator => 'Gemaakt door';

  @override
  String get aiAttributionDiagnostics => 'Diagnostiek';

  @override
  String get aiAttributionDuration => 'Duur';

  @override
  String get aiAttributionInteractions => 'Interacties';

  @override
  String get aiAttributionLoading => 'AI-herkomst laden…';

  @override
  String get aiAttributionNoInteractionDetails =>
      'Er zijn geen details over de interacties.';

  @override
  String get aiAttributionNotRecorded => 'Herkomst niet vastgelegd';

  @override
  String get aiAttributionOpenTask => 'Taak openen';

  @override
  String get aiAttributionProfile => 'Profiel';

  @override
  String get aiAttributionRequestEvidence => 'Gegevens van het verzoek';

  @override
  String get aiAttributionResponseEvidence => 'Gegevens van het antwoord';

  @override
  String aiAttributionSecondary(String model, String time, int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount aanroepen',
      one: '1 aanroep',
      zero: 'geen aanroepen',
    );
    return '$model · $time · $_temp0';
  }

  @override
  String get aiAttributionSkill => 'Vaardigheid';

  @override
  String get aiAttributionSource => 'Bron';

  @override
  String get aiAttributionStartedAt => 'Gestart om';

  @override
  String get aiAttributionStatus => 'Status';

  @override
  String get aiAttributionStatusCancelled => 'Geannuleerd';

  @override
  String get aiAttributionStatusFailed => 'Mislukt';

  @override
  String get aiAttributionStatusPartial => 'Gedeeltelijk';

  @override
  String get aiAttributionStatusSucceeded => 'Voltooid';

  @override
  String aiAttributionSummary(String actor, String trigger, String status) {
    return '$actor · $trigger · $status';
  }

  @override
  String get aiAttributionTask => 'Taak';

  @override
  String get aiAttributionTitle => 'AI-herkomst';

  @override
  String aiAttributionTokenBreakdown(
    String input,
    String output,
    String cached,
    String reasoning,
  ) {
    return 'Invoer: $input · Uitvoer: $output · Gecachet: $cached · Redenering: $reasoning';
  }

  @override
  String get aiAttributionTokens => 'Tokens';

  @override
  String get aiAttributionTokenUsageUnknown => 'Tokengebruik onbekend';

  @override
  String get aiAttributionTrigger => 'Aanleiding';

  @override
  String get aiAttributionTriggerAgent => 'Agent';

  @override
  String get aiAttributionTriggerAutomatic => 'Automatisch';

  @override
  String get aiAttributionTriggerImported => 'Geïmporteerd';

  @override
  String get aiAttributionTriggerManual => 'Handmatig';

  @override
  String get aiAttributionTriggerScheduled => 'Gepland';

  @override
  String get aiAttributionTriggerSynced => 'Via synchronisatie';

  @override
  String get aiAttributionUnavailable => 'De AI-herkomst is niet beschikbaar.';

  @override
  String get aiAttributionUnknownCreator => 'Onbekende maker';

  @override
  String get aiAttributionUnknownModel => 'Onbekend model';

  @override
  String get aiAttributionYou => 'Jij';

  @override
  String get aiCapabilityChipImageGeneration => 'Beeldgeneratie';

  @override
  String get aiCapabilityChipImageRecognition => 'Beeldherkenning';

  @override
  String get aiCapabilityChipThinking => 'Denken';

  @override
  String get aiCapabilityChipTranscription => 'Transcriptie';

  @override
  String get aiCardCompanionOpenFullScreen =>
      'Metgezel op volledig scherm bekijken';

  @override
  String get aiCardCompanionStageNextOutfit => 'Andere outfit';

  @override
  String get aiCardCompanionStageTitle => 'Metgezel op volledig scherm';

  @override
  String aiCardHistoryToggle(int count) {
    return 'Geschiedenis · $count';
  }

  @override
  String get aiCardMenuActionDelete => 'Verwijderen';

  @override
  String get aiCardMenuActionDuplicate => 'Dupliceren';

  @override
  String get aiCardMenuActionEdit => 'Bewerken';

  @override
  String get aiCardMenuActionReset => 'Standaard herstellen';

  @override
  String get aiCardMenuTooltip => 'Meer acties';

  @override
  String get aiCardProposalConfirmed => 'Bevestigd';

  @override
  String get aiCardProposalDismissed => 'Genegeerd';

  @override
  String get aiCardProposalKindAdd => 'Toevoegen';

  @override
  String get aiCardProposalKindDue => 'Deadline';

  @override
  String get aiCardProposalKindEstimate => 'Raming';

  @override
  String get aiCardProposalKindLabel => 'Label';

  @override
  String get aiCardProposalKindMedia => 'Media';

  @override
  String get aiCardProposalKindNote => 'Notitie';

  @override
  String get aiCardProposalKindPriority => 'Prioriteit';

  @override
  String get aiCardProposalKindRemove => 'Verwijderen';

  @override
  String get aiCardProposalKindStatus => 'Status';

  @override
  String get aiCardProposalKindUpdate => 'Bijwerken';

  @override
  String get aiCardReadMore => 'meer';

  @override
  String get aiCardShowLess => 'minder';

  @override
  String get aiCardStatusChangesHint =>
      'Bevestig ze één voor één. Een afgeronde taak verdwijnt uit je lijsten met open taken.';

  @override
  String get aiCardStatusChangesTitle => 'Statuswijzigingen';

  @override
  String get aiCardTitle => 'Samenvatting van de AI';

  @override
  String get aiCardUnmetRequestNoReason =>
      'Mijn opmerkingen leggen uit wat er misging.';

  @override
  String get aiCardUnmetRequestShowObservations => 'Opmerkingen bekijken';

  @override
  String get aiCardUnmetRequestTitle => 'Ik kon niet doen wat je vroeg';

  @override
  String get aiConfigFailedToLoadModelsGeneric =>
      'Laden van modellen is mislukt. Probeer het opnieuw.';

  @override
  String get aiConfigNoModelsAvailable =>
      'Er zijn nog geen AI-modellen geconfigureerd. Voeg er een toe in instellingen.';

  @override
  String get aiConfigNoSuitableModelsAvailable =>
      'Geen modellen voldoen aan de eisen voor deze prompt. Stel modellen in die de vereiste mogelijkheden ondersteunen.';

  @override
  String get aiConfigSelectProviderModalTitle =>
      'Selecteer Inferentie Provider';

  @override
  String get aiConfigSelectProviderTypeModalTitle =>
      'Selecteer het type provider';

  @override
  String get aiConfigUseReasoningFieldLabel => 'Redenering gebruiken';

  @override
  String aiConsumptionAttributionReference(String id) {
    return 'Herkomst $id';
  }

  @override
  String aiConsumptionCallsLine(int count, int measured) {
    return 'AI roept: $count · impact gemeten voor $measured';
  }

  @override
  String aiConsumptionCostLine(String cost) {
    return 'Kosten: $cost';
  }

  @override
  String get aiConsumptionDurationLessThanMinute => 'Minder dan 1 min';

  @override
  String aiConsumptionDurationLine(String duration) {
    return 'Rekentijd: $duration';
  }

  @override
  String aiConsumptionImpactLine(String energy, String carbon, String water) {
    return 'Effect: $energy · $carbon CO2e $water water';
  }

  @override
  String aiConsumptionLedgerCap(int limit) {
    return 'Nieuwste tonen $limit oproepen in deze periode';
  }

  @override
  String get aiConsumptionLedgerTitle => 'Recente oproepen';

  @override
  String get aiConsumptionMetricsNotReported => 'Niet gerapporteerd';

  @override
  String aiConsumptionTokensLabel(String tokens) {
    return '$tokens tokens';
  }

  @override
  String aiConsumptionTokensLine(String input, String output) {
    return 'Tokens: $input in · $output uit';
  }

  @override
  String get aiConsumptionTypeAgentTurn => 'Agent Turn';

  @override
  String get aiConsumptionTypeAudioSummary => 'Samenvatting';

  @override
  String get aiConsumptionTypeAudioTranscription => 'Transcriptie';

  @override
  String get aiConsumptionTypeEmbeddingIndexing => 'Embeddings indexeren';

  @override
  String get aiConsumptionTypeImageAnalysis => 'Afbeeldingsanalyse';

  @override
  String get aiConsumptionTypeImageGeneration => 'Beeldgeneratie';

  @override
  String get aiConsumptionTypePromptGeneration => 'Snelle generatie';

  @override
  String get aiConsumptionTypeTextGeneration => 'Tekstgeneratie';

  @override
  String aiConsumptionWorkGroup(int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount aanroepen',
      one: '1 aanroep',
    );
    return 'AI-werk · $_temp0';
  }

  @override
  String aiDeleteToastCascadeDescription(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ook verwijderd $count modellen: $names',
      one: 'Ook verwijderd 1 model: $names',
    );
    return '$_temp0';
  }

  @override
  String aiDeleteToastErrorTitle(String name) {
    return 'Kon niet verwijderen $name';
  }

  @override
  String get aiDeleteToastModelTitle => 'Model geschrapt';

  @override
  String get aiDeleteToastProfileTitle => 'Profiel verwijderd';

  @override
  String get aiDeleteToastPromptTitle => 'Waarschuwing verwijderd';

  @override
  String get aiDeleteToastProviderTitle => 'Verlener verwijderd';

  @override
  String get aiDeleteToastSkillTitle => 'Vaardigheid verwijderd';

  @override
  String get aiDeleteToastUndoAction => 'Ongedaan maken';

  @override
  String get aiFormCancel => 'Annuleren';

  @override
  String get aiFormFixErrors => 'Herstel de fouten voordat je opslaat';

  @override
  String get aiFormNoChanges => 'Geen niet opgeslagen wijzigingen';

  @override
  String get aiImageAnalysisPickerDefaultBadge => 'Standaard';

  @override
  String get aiImageAnalysisPickerTitle => 'Kies een model voor beeldanalyse';

  @override
  String get aiImageGenerationPickerTitle =>
      'Kies een model voor het genereren van afbeeldingen';

  @override
  String get aiImpactBreakdownBoth => 'Beide';

  @override
  String get aiImpactBreakdownCategory => 'Per categorie';

  @override
  String get aiImpactBreakdownModel => 'Op model';

  @override
  String get aiImpactCategoryTitle => 'Indeling naar categorie';

  @override
  String get aiImpactChartHint =>
      'Tik op een balk om te scope calls · tik op een serie om te isoleren';

  @override
  String get aiImpactChartShareCaption =>
      'Samenstelling in de loop van de tijd';

  @override
  String get aiImpactChartShareSegment => 'Delen';

  @override
  String aiImpactChartTitle(String metric) {
    return '$metric per categorie';
  }

  @override
  String aiImpactChartTitleModel(String metric) {
    return '$metric op model';
  }

  @override
  String get aiImpactCoverageNote =>
      'Energie, CO2e en kosten worden alleen gemeten voor cloudmodellen.';

  @override
  String get aiImpactEmptyBody =>
      'Al belt van je taken en agenten zullen hier komen.';

  @override
  String get aiImpactEmptyTitle => 'Geen AI-gebruik in dit bereik';

  @override
  String get aiImpactKpiCarbon => 'CO2E';

  @override
  String get aiImpactKpiCost => 'KOSTEN';

  @override
  String aiImpactKpiDeltaBaseline(String period) {
    return 'vs $period';
  }

  @override
  String get aiImpactKpiEnergy => 'ENERGIE';

  @override
  String get aiImpactKpiRequests => 'VERZOEKEN';

  @override
  String get aiImpactKpiTokens => 'TOKENS';

  @override
  String get aiImpactLedgerClearFilter => 'Alles tonen';

  @override
  String get aiImpactLoadError => 'Kon AI-effectgegevens niet laden';

  @override
  String get aiImpactLocationColumn => 'PLAATS';

  @override
  String get aiImpactLocationTitle => 'Invloed op de locatie';

  @override
  String get aiImpactLocationUnknown => 'Onbekend';

  @override
  String get aiImpactMetricCarbon => 'CO2e';

  @override
  String get aiImpactMetricCost => 'Kosten';

  @override
  String get aiImpactMetricEnergy => 'Energie';

  @override
  String get aiImpactMetricRequests => 'Verzoeken';

  @override
  String get aiImpactMetricTokens => 'Tokens';

  @override
  String aiImpactModelCallsLabel(String count) {
    return '$count oproepen';
  }

  @override
  String get aiImpactModelColumn => 'MODEL';

  @override
  String get aiImpactModelCostHeavy => 'kosten-zwaar';

  @override
  String get aiImpactModelCoverageNote =>
      'Lokale modellen zijn uitgesloten van deze grafiek.';

  @override
  String get aiImpactModelOther => 'Andere modellen';

  @override
  String aiImpactModelRatePerMillion(String cost) {
    return '$cost/1M tok';
  }

  @override
  String get aiImpactModelTitle => 'Modelindeling';

  @override
  String get aiImpactModelUnknown => 'Onbekend model';

  @override
  String get aiImpactRenewableColumn => 'HERNIEUWBARE';

  @override
  String get aiImpactTitle => 'AI Impact';

  @override
  String get aiInferenceErrorAuthenticationTitle => 'Aanmelding mislukt';

  @override
  String get aiInferenceErrorConnectionFailedTitle => 'Verbinding mislukt';

  @override
  String get aiInferenceErrorInvalidRequestTitle => 'Ongeldig verzoek';

  @override
  String get aiInferenceErrorOutOfCreditSuggestion =>
      'Waardeer je tegoed bij deze provider op, of kies in Instellingen een model van een andere provider.';

  @override
  String get aiInferenceErrorOutOfCreditTitle => 'Tegoed op';

  @override
  String get aiInferenceErrorRateLimitTitle => 'Maximumwaarde overschreden';

  @override
  String get aiInferenceErrorRetryButton => 'Opnieuw proberen';

  @override
  String get aiInferenceErrorServerTitle => 'Serverfout';

  @override
  String get aiInferenceErrorSuggestionsTitle => 'Suggesties:';

  @override
  String get aiInferenceErrorTimeoutTitle =>
      'Verzoek om beëindiging van de termijn';

  @override
  String get aiInferenceErrorUnknownTitle => 'Fout';

  @override
  String get aiInternalsTitle => 'Agentdetails';

  @override
  String get aiModelCardDeleteTooltip => 'Model verwijderen';

  @override
  String get aiModelPickerByProviderLabel => 'Kies een provider';

  @override
  String get aiModelPickerCurrentDefaultLabel => 'Huidige standaard';

  @override
  String aiModelPickerProviderModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modellen',
      one: '1 model',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchBannerCta => 'Modellen bekijken';

  @override
  String aiModelWatchBannerHeadline(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$provider heeft $count nieuwe modellen',
      one: '$provider heeft een nieuw model',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerMoreModels(int count, String models) {
    return '$models en nog $count';
  }

  @override
  String aiModelWatchBannerSemanticLabel(String providerName) {
    return 'Banner over nieuwe modellen van $providerName';
  }

  @override
  String get aiModelWatchMarkSeenButton => 'Als gezien markeren';

  @override
  String get aiModelWatchNewBadge => 'Nieuw';

  @override
  String aiModelWatchNewModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieuwe modellen',
      one: '1 nieuw model',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchToggleSubtitle =>
      'Lotti kijkt om de paar uur in de modellenlijst van deze provider en laat het je weten als er een model bij komt dat er eerder niet was.';

  @override
  String get aiModelWatchToggleTitle => 'Laat het me weten bij nieuwe modellen';

  @override
  String get aiOllamaInstallButton => 'Installeren';

  @override
  String get aiOllamaInstallCommandHint =>
      'Voer deze opdracht uit in je terminal om het te installeren:';

  @override
  String get aiOllamaInstallDiskFull =>
      'De schijf is vol. Maak ruimte vrij en probeer het opnieuw.';

  @override
  String aiOllamaInstallFailed(String error) {
    return 'Installatie mislukt: $error';
  }

  @override
  String get aiOllamaInstallGeneric =>
      'Er ging iets mis. Controleer je Ollama-installatie en probeer het opnieuw.';

  @override
  String get aiOllamaInstalling => 'Model wordt geïnstalleerd…';

  @override
  String get aiOllamaInstallModelNotFound =>
      'Het model is niet gevonden in de Ollama-bibliotheek.';

  @override
  String get aiOllamaInstallQuestion => 'Nu installeren vanuit Lotti?';

  @override
  String get aiOllamaInstallServerUnreachable =>
      'De Ollama-server is niet bereikbaar. Draait hij?';

  @override
  String aiOllamaInstallStartFailed(int status) {
    return 'Ollama kon het downloaden niet starten (HTTP $status).';
  }

  @override
  String get aiOllamaInstallTimedOut =>
      'Het downloaden duurde te lang. Controleer je verbinding en probeer het opnieuw.';

  @override
  String aiOllamaModelInstalledSuccessfully(String modelName) {
    return 'Model \"$modelName\" met succes geïnstalleerd!';
  }

  @override
  String aiOllamaModelNotInstalledMessage(String model) {
    return 'Het model \"$model\" is niet geïnstalleerd.';
  }

  @override
  String get aiOllamaModelNotInstalledTitle => 'Model niet geïnstalleerd';

  @override
  String get aiOllamaProviderMissing =>
      'Er is geen Ollama-provider ingesteld. Voeg er een toe in de instellingen.';

  @override
  String get aiPickProviderBadgeDesktopOnly => 'ALLEEN DESKTOP';

  @override
  String get aiPickProviderBadgeNew => 'NIEUW';

  @override
  String get aiPickProviderBadgeRecommended => 'AANBEVOLEN';

  @override
  String get aiPickProviderContinueButton => 'Doorgaan';

  @override
  String get aiPickProviderDontShowAgainButton => 'Niet meer tonen';

  @override
  String get aiPickProviderFooterHint =>
      'U kunt later meer providers toevoegen in Instellingen → AI. Uw API-sleutel wordt lokaal opgeslagen.';

  @override
  String get aiPickProviderModalTitle => 'AI-functies instellen';

  @override
  String get aiPickProviderSubtitle =>
      'Kies een provider om te beginnen. We zetten modellen en een startprofiel automatisch op.';

  @override
  String get aiProfileCardInUseBadge => 'In gebruik';

  @override
  String get aiProfileModelPickerSearchHint => 'Zoeken naar modellen...';

  @override
  String get aiProfileSlotModelMissing => 'ontbrekend';

  @override
  String get aiProviderAlibabaName => 'Alibaba Cloud (Qwen)';

  @override
  String get aiProviderAnthropicName => 'Anthropic Claude';

  @override
  String get aiProviderCardDraftBadge => 'ONTWERP';

  @override
  String get aiProviderCardFixButton => 'Oplossen';

  @override
  String aiProviderCardModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modellen',
      one: '1 model',
    );
    return '$_temp0';
  }

  @override
  String aiProviderCardModelCountWithLastUsed(int count, String lastUsed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modellen · laatst gebruikt $lastUsed',
      one: '1 model · laatst gebruikt $lastUsed',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardOllamaHint => 'Zorg ervoor dat Ollama draait';

  @override
  String aiProviderCardStatusConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verbonden · $count modellen',
      one: 'Verbonden · 1 model',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardStatusConnectedShort => 'Verbonden';

  @override
  String get aiProviderCardStatusInvalidKey => 'Ongeldige sleutel';

  @override
  String get aiProviderCardStatusOffline =>
      'Offline · Zorg ervoor dat Ollama draait';

  @override
  String get aiProviderCardStatusOfflineShort => 'Offline';

  @override
  String get aiProviderConnectBackToProviders => 'Terug naar providers';

  @override
  String get aiProviderConnectBreadcrumbAdd => 'Leverancier toevoegen';

  @override
  String get aiProviderConnectFieldBaseUrlHint =>
      'Laat leeg om het officiële eindpunt te gebruiken';

  @override
  String get aiProviderConnectFieldBaseUrlLabelOptional =>
      'Basis-URL (facultatief)';

  @override
  String get aiProviderConnectFieldBaseUrlPlaceholder =>
      'https://api.example.com';

  @override
  String get aiProviderConnectFieldDisplayNameHint =>
      'Getoond in je providerlijst';

  @override
  String get aiProviderConnectionCheckingLabel =>
      'Sleutel controleren, beschikbare modellen weergeven...';

  @override
  String aiProviderConnectionFailedBadResponseDetail(String type) {
    return 'Onverwachte responsvorm: $type';
  }

  @override
  String aiProviderConnectionFailedHttpDetail(int status, String message) {
    return 'HTTP $status · $message';
  }

  @override
  String get aiProviderConnectionFailedInvalidBaseUrlDetail =>
      'Basis-URL moet http(s) schema en host bevatten (bv. https://api.example.com)';

  @override
  String aiProviderConnectionFailedNetworkDetail(String message) {
    return '$message';
  }

  @override
  String get aiProviderConnectionFailedTimeoutDetail => 'Verzoek is getimed';

  @override
  String aiProviderConnectionFailedTitle(String providerName) {
    return 'Kon niet bereiken ${providerName}Controleer de sleutel of uw netwerk.';
  }

  @override
  String get aiProviderConnectionRetestButton => 'Opnieuw testen';

  @override
  String get aiProviderConnectionRetryButton => 'Opnieuw proberen';

  @override
  String aiProviderConnectionVerifiedSubtitle(int count, int ms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count modellen beschikbaar op uw account · gereageerd in ${ms}ms',
      one: '1 model beschikbaar op uw rekening · gereageerd in ${ms}ms',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderConnectionVerifiedTitle => 'Verbinding geverifieerd';

  @override
  String aiProviderConnectKeyHelperLink(String url) {
    return 'Pak een sleutel bij $url';
  }

  @override
  String get aiProviderConnectKeyHiddenLabel => 'Verborgen';

  @override
  String get aiProviderConnectKeyPrivacyHint =>
      'Je API sleutel blijft nooit achter bij je apparaat.';

  @override
  String aiProviderConnectPageTitle(String providerName) {
    return 'Verbinden $providerName';
  }

  @override
  String get aiProviderConnectSaveAndContinue => 'Opslaan & doorgaan';

  @override
  String get aiProviderConnectSaveAsDraft => 'Als concept opslaan';

  @override
  String get aiProviderConnectSavedAsDraftToast => 'Opgeslagen als concept';

  @override
  String get aiProviderConnectStepChoose => 'Kies provider';

  @override
  String get aiProviderConnectStepConnect => 'Verbinden';

  @override
  String get aiProviderConnectStepReview => 'Evaluatie';

  @override
  String get aiProviderDetailAddModelButton => 'Model toevoegen';

  @override
  String get aiProviderDetailApiKeyLabel => 'API-sleutel';

  @override
  String get aiProviderDetailBackTooltip => 'Terug';

  @override
  String get aiProviderDetailBaseUrlLabel => 'Basis-URL';

  @override
  String get aiProviderDetailConnectionTitle => 'Verbinding';

  @override
  String get aiProviderDetailDangerZoneTitle => 'Gevaarszone';

  @override
  String get aiProviderDetailDisplayNameLabel => 'Weergavenaam';

  @override
  String get aiProviderDetailEditButton => 'Bewerken';

  @override
  String get aiProviderDetailEditTooltip => 'Verwerker bewerken';

  @override
  String get aiProviderDetailLoadError =>
      'Kon deze provider niet laden. Probeer het opnieuw vanuit de lijst met instellingen voor AI.';

  @override
  String get aiProviderDetailMissingMessage =>
      'Deze provider is niet meer beschikbaar.';

  @override
  String aiProviderDetailModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modellen · $count',
      one: 'Modellen · 1',
      zero: 'Modellen',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderDetailNoModelsMessage =>
      'Nog geen modellen. Voeg er een toe om met deze provider te beginnen.';

  @override
  String get aiProviderDetailPageTitle => 'Gegevens van de aanbieder';

  @override
  String get aiProviderDetailProfilesUsingTitle =>
      'Profielen die deze provider gebruiken';

  @override
  String get aiProviderDetailRemoveButton => 'Verwijder provider';

  @override
  String get aiProviderDetailRemoveDescription =>
      'Verwijdert de provider en elk model dat ervan afhangt. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get aiProviderDetailRemoveTitle => 'Deze provider verwijderen';

  @override
  String get aiProviderDetailValueUnset => 'Niet ingesteld';

  @override
  String get aiProviderElevenLabsName => 'ElevenLabs';

  @override
  String get aiProviderGeminiName => 'Google Gemini';

  @override
  String get aiProviderGenericOpenAiName => 'OpenAI Compatible';

  @override
  String get aiProviderMeliousName => 'Melious.ai';

  @override
  String get aiProviderMistralName => 'Mistral';

  @override
  String get aiProviderNebiusAiStudioName => 'Nebius AI Studio';

  @override
  String get aiProviderOllamaName => 'Ollama';

  @override
  String get aiProviderOmlxName => 'oMLX (lokaal)';

  @override
  String get aiProviderOpenAiName => 'OpenAI';

  @override
  String get aiProviderOpenRouterName => 'OpenRouter';

  @override
  String get aiProviderSherpaName => 'sherpa-onnx (op dit apparaat)';

  @override
  String get aiProviderTaglineAlibaba =>
      'Qwen modellen · multimodaal · lange context';

  @override
  String get aiProviderTaglineAnthropic => 'Claude familie · lange context';

  @override
  String get aiProviderTaglineElevenLabs =>
      'Natuurlijke stemmen om voor te lezen';

  @override
  String get aiProviderTaglineGemini => 'Multimodal · audio transcriptie';

  @override
  String get aiProviderTaglineMelious =>
      'EU-gehoste · dynamische catalogus · eco routing';

  @override
  String get aiProviderTaglineOllama => 'Lokaal draait · geen cloudgesprekken';

  @override
  String get aiProviderTaglineOmlx =>
      'Lokale MLX-inferentie · OpenAI-compatibel';

  @override
  String get aiProviderTaglineOpenAi => 'GPT-familie · zicht + redenering';

  @override
  String get aiProviderTinyAsrName => 'TinyASR (op dit apparaat)';

  @override
  String get aiProviderUnknownName => 'AI-aanbieder';

  @override
  String get aiProviderVoxtralName => 'Voxtral (lokaal)';

  @override
  String get aiProviderWhisperName => 'Whisper (lokaal)';

  @override
  String get aiResponseDeleteCancel => 'Annuleren';

  @override
  String get aiResponseDeleteConfirm => 'Verwijderen';

  @override
  String get aiResponseDeleteError =>
      'Verwijderen van AI-antwoord is mislukt. Probeer het opnieuw.';

  @override
  String get aiResponseDeleteTitle => 'AI-respons verwijderen';

  @override
  String get aiResponseDeleteWarning =>
      'Weet u zeker dat u dit AI-antwoord wilt verwijderen? Dit kan niet ongedaan worden gemaakt.';

  @override
  String get aiResponseShowLess => 'Minder tonen';

  @override
  String get aiResponseShowMore => 'Meer tonen';

  @override
  String get aiRunningActivityOpenProgress => 'AI-voortgang tonen';

  @override
  String get aiRunningAnalyzingImage => 'Afbeelding analyseren';

  @override
  String get aiRunningGeneratingImage => 'Afbeelding genereren';

  @override
  String get aiRunningSummarizingRecording => 'Opname samenvatten';

  @override
  String get aiRunningTranscribingAudio => 'Audio transcriberen';

  @override
  String get aiRunningWorking => 'AI is bezig';

  @override
  String get aiRunningWritingPrompt => 'Prompt schrijven';

  @override
  String get aiSettingsAddedLabel => 'Toegevoegd';

  @override
  String get aiSettingsAddModelButton => 'Model toevoegen';

  @override
  String get aiSettingsAddModelErrorDescription =>
      'Er is iets misgegaan bij het toevoegen van het model. Probeer het opnieuw.';

  @override
  String get aiSettingsAddModelErrorTitle => 'Kon model niet toevoegen';

  @override
  String get aiSettingsAddModelTooltip => 'Voeg dit model toe aan uw provider';

  @override
  String get aiSettingsAddProfileButton => 'Profiel toevoegen';

  @override
  String get aiSettingsAddProviderButton => 'Leverancier toevoegen';

  @override
  String get aiSettingsAddSkillButton => 'Schrijfvaardigheid toevoegen';

  @override
  String get aiSettingsAgentWakeConcurrencyDescription =>
      'Kies hoeveel verschillende agenten in één keer gevolgtrekkingen kunnen uitvoeren. Hogere waarden reageren sneller maar gebruiken meer provider- en apparaatcapaciteit.';

  @override
  String get aiSettingsAgentWakeConcurrencyLabel =>
      'Gelijktijdige wekmomenten van agents';

  @override
  String get aiSettingsClearAllFiltersTooltip => 'Alle filters wissen';

  @override
  String get aiSettingsClearFiltersButton => 'Wissen';

  @override
  String get aiSettingsCounterModels => 'Modellen';

  @override
  String get aiSettingsCounterProfiles => 'Profielen';

  @override
  String get aiSettingsCounterProviders => 'Aanbieders';

  @override
  String get aiSettingsDefaultProfileDescription =>
      'Terugvalprofiel voor agents zonder ingesteld model op dit apparaat.';

  @override
  String get aiSettingsDefaultWakeCadenceDescription =>
      'Hoe vaak taakassistenten zichzelf bijwerken als de taak en haar categorie het niet bepalen. „Hooguit elk uur” werkt toch meteen bij na een opname, een gestopte timer of een taak die je als klaar markeert, en binnen een minuut na een afbeelding.';

  @override
  String get aiSettingsEmptyDescription =>
      'Voeg er een toe om transcriptie, beeldherkenning, beeldgeneratie en semantische zoekopdrachten te ontgrendelen.';

  @override
  String get aiSettingsEmptyTitle => 'Nog geen providers';

  @override
  String aiSettingsFilterByCapabilityTooltip(String capability) {
    return 'Filteren op $capability vermogen';
  }

  @override
  String aiSettingsFilterByProviderTooltip(String provider) {
    return 'Filteren op $provider';
  }

  @override
  String get aiSettingsFilterByReasoningTooltip =>
      'Filteren op redeneervermogen';

  @override
  String get aiSettingsFtueBannerDescription =>
      'Lotti zal modellen en een startprofiel voor je opzetten.';

  @override
  String get aiSettingsFtueBannerStartButton => 'Instellen starten';

  @override
  String get aiSettingsFtueBannerTitle => 'Voeg je eerste AI-provider toe';

  @override
  String get aiSettingsModalityAudio => 'Audio';

  @override
  String get aiSettingsModalityText => 'Tekst';

  @override
  String get aiSettingsModalityVision => 'Beeld';

  @override
  String get aiSettingsNoDefaultProfile => 'Geen standaardprofiel';

  @override
  String get aiSettingsNoModelsConfigured => 'Geen AI-modellen geconfigureerd';

  @override
  String get aiSettingsNoProvidersConfigured =>
      'Geen AI providers geconfigureerd';

  @override
  String get aiSettingsPageLead =>
      'Configure AI providers, de modellen Lotti kunnen bellen, en de gevolgtrekkingen profielen die bepalen welke model verwerkt welke taak.';

  @override
  String get aiSettingsPageTitle => 'AI-instellingen';

  @override
  String get aiSettingsReasoningLabel => 'Redenering';

  @override
  String get aiSettingsRemoveModelTooltip =>
      'Verwijder dit model van je provider';

  @override
  String get aiSettingsSearchHint => 'Zoek in AI-instellingen';

  @override
  String get aiSettingsSearchHintShort => 'Zoeken';

  @override
  String get aiSettingsTabModels => 'Modellen';

  @override
  String get aiSettingsTabProfiles => 'Profielen';

  @override
  String get aiSettingsTabProviders => 'Aanbieders';

  @override
  String get aiSettingsTabSkills => 'Schrijfvaardigheden';

  @override
  String get aiSetupPreviewAcceptButton => 'Accepteren en afronden';

  @override
  String get aiSetupPreviewAlreadyAddedSectionLabel => 'Reeds toegevoegd';

  @override
  String aiSetupPreviewCategoryFooter(String categoryName) {
    return 'Stel een testcategorie in $categoryName om het uit te proberen.';
  }

  @override
  String aiSetupPreviewConnectedHeader(String providerName) {
    return '$providerName verbonden';
  }

  @override
  String get aiSetupPreviewCustomizeButton => 'Aanpassen';

  @override
  String get aiSetupPreviewLead =>
      'Bekijk wat Lotti zal toevoegen. Controleer alles wat je niet wilt, je kunt het altijd later met de hand instellen.';

  @override
  String get aiSetupPreviewLiveBadge => 'Levende';

  @override
  String aiSetupPreviewModalTitle(String providerName) {
    return '$providerName setup';
  }

  @override
  String get aiSetupPreviewModelsSectionLabel => 'Modellen';

  @override
  String get aiSetupPreviewProfileSectionLabel => 'Inferentieprofiel';

  @override
  String get aiSetupPreviewProfileSetActiveBadge => 'Actief instellen';

  @override
  String aiSetupResultBulletCategoryCreated(String categoryName) {
    return 'Stel een testcategorie in $categoryName om het uit te proberen';
  }

  @override
  String aiSetupResultBulletCategoryReused(String categoryName) {
    return 'Hergebruik van bestaande testcategorie $categoryName';
  }

  @override
  String aiSetupResultBulletModels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Geconfigureerd $count modellen',
      one: '1 model geconfigureerd',
    );
    return '$_temp0';
  }

  @override
  String aiSetupResultBulletProfile(String profileName) {
    return 'Inferentieprofiel aangemaakt $profileName';
  }

  @override
  String aiSetupResultErrorsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problemen',
      one: '1 probleem',
    );
    return '$_temp0 tijdens de configuratie';
  }

  @override
  String aiSetupResultHeader(String providerName) {
    return '$providerName is verbonden';
  }

  @override
  String aiSetupResultKnownModelsMissing(String providerName) {
    return 'Kon niet vinden wat nodig is $providerName modelconfiguraties';
  }

  @override
  String get aiSetupResultLead => 'We hebben alles voor je geregeld.';

  @override
  String aiSetupResultModalTitle(String providerName) {
    return '$providerName klaar';
  }

  @override
  String get aiSetupResultStartUsingButton => 'Begin met het gebruik van AI';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Maakt geoptimaliseerde modellen, prompts en een testcategorie';

  @override
  String aiSetupWizardDescription(String providerName) {
    return 'Stel modellen, prompts en testcategorie op of ververs ze voor $providerName';
  }

  @override
  String get aiSetupWizardRunButton => 'Instellen';

  @override
  String get aiSetupWizardRunLabel => 'Instellen-assistent uitvoeren';

  @override
  String get aiSetupWizardRunningButton => 'Bezig…';

  @override
  String get aiSetupWizardSafeToRunMultiple =>
      'Veilig meerdere keren draaien - bestaande items worden bewaard';

  @override
  String get aiSetupWizardTitle => 'AI-instellingsassistent';

  @override
  String get aiSkillNoProfileConfigured =>
      'Er is geen AI-profiel ingesteld voor dit item, dus er kon niets draaien.';

  @override
  String get aiSummaryLoadFailed =>
      'De agent van deze taak kon niet worden geladen';

  @override
  String get aiSummaryPlayTooltip => 'Samenvatting afspelen';

  @override
  String get aiSummaryPreparingTooltip => 'Audio wordt voorbereid';

  @override
  String get aiSummaryRetry => 'Opnieuw proberen';

  @override
  String get aiSummarySpeakTooltip => 'Samenvatting lokaal voorlezen';

  @override
  String get aiSummaryStopTooltip => 'Stoppen';

  @override
  String get aiSummaryThinkingLabel => 'Denken...';

  @override
  String get aiSummaryTtsUnavailable => 'Tekst-tot-spraak is niet beschikbaar';

  @override
  String get aiTaskSummaryTitle => 'Samenvatting van de AI-taak';

  @override
  String get aiTranscriptionNoModelConfigured =>
      'Er is nog geen spraak-naar-tekstmodel ingesteld, dus deze opname kon niet worden getranscribeerd. Voeg er een toe bij de AI-instellingen en tik dan op Opnieuw.';

  @override
  String get aiTranscriptionPickerDefaultBadge => 'Standaard';

  @override
  String get aiTranscriptionPickerTitle => 'Kies een transcriptiemodel';

  @override
  String get apiKeyAddPageTitle => 'Aanbieder toevoegen';

  @override
  String get apiKeyAuthenticationDescription => 'Beveilig je API-verbinding';

  @override
  String get apiKeyAuthenticationTitle => 'Authenticatie';

  @override
  String get apiKeyAvailableModelsDescription =>
      'Quick-add voorgeconfigureerde modellen voor deze provider';

  @override
  String get apiKeyAvailableModelsTitle => 'Beschikbare modellen';

  @override
  String get apiKeyBaseUrlLabel => 'Basis-URL';

  @override
  String get apiKeyDisplayNameHint => 'Een vriendschappelijke naam invoeren';

  @override
  String get apiKeyDisplayNameLabel => 'Weergavenaam';

  @override
  String get apiKeyDynamicModelsDescription =>
      'Zoek in de live modelcatalogus van deze provider en voeg elk model toe';

  @override
  String get apiKeyEditGoBackButton => 'Ga terug';

  @override
  String get apiKeyEditLoadError =>
      'Laden van API-sleutelconfiguratie is mislukt';

  @override
  String get apiKeyEditLoadErrorRetry =>
      'Probeer opnieuw of contacteer ondersteuning';

  @override
  String get apiKeyEditPageTitle => 'Aanbieder bewerken';

  @override
  String get apiKeyHideTooltip => 'API-sleutel verbergen';

  @override
  String get apiKeyInputHint => 'Voer je API-sleutel in';

  @override
  String get apiKeyInputLabel => 'API-sleutel';

  @override
  String apiKeyKnownModelInputLabel(String modalities) {
    return 'In: $modalities';
  }

  @override
  String apiKeyKnownModelOutputLabel(String modalities) {
    return 'Uit: $modalities';
  }

  @override
  String get apiKeyProviderConfigDescription =>
      'Configureer je instellingen voor AI-inferentieproviders';

  @override
  String get apiKeyProviderConfigTitle => 'Configuratie van de provider';

  @override
  String get apiKeyProviderTypeHint => 'Selecteer een providertype';

  @override
  String get apiKeyProviderTypeLabel => 'Type aanbieder';

  @override
  String get apiKeyShowTooltip => 'API-sleutel tonen';

  @override
  String get appClosingMessage => 'Alles wordt opgeslagen. Even geduld.';

  @override
  String get appClosingTitle => 'Lotti wordt afgesloten…';

  @override
  String get audioPlayerPause => 'Audio pauzeren';

  @override
  String get audioPlayerPlay => 'Audio afspelen';

  @override
  String audioPlayerPosition(String current, String total) {
    return '$current van $total';
  }

  @override
  String get audioPlayerSeekHint =>
      'Veeg omhoog of omlaag om te zoeken; tik of sleep om te scrubben.';

  @override
  String audioPlayerSpeed(String speed) {
    return 'Afspeelsnelheid, $speed';
  }

  @override
  String get audioPlayerTimeline => 'Audiotijdlijn';

  @override
  String get audioPlayerWaveform => 'Audiogolfvorm';

  @override
  String get audioRecordingDiscardDialogBody =>
      'Deze opname wordt verwijderd. Er zal geen audio-invoer, transcript of taaksamenvatting worden aangemaakt.';

  @override
  String get audioRecordingDiscardDialogCancel => 'Blijf opnemen';

  @override
  String get audioRecordingDiscardDialogConfirm => 'Weggooien';

  @override
  String get audioRecordingDiscardDialogTitle => 'Opname weggooien?';

  @override
  String get audioRecordingLive => 'Opname bezig';

  @override
  String get audioRecordingPause => 'Pauzeren';

  @override
  String get audioRecordingResume => 'Hervatten';

  @override
  String get audioRecordings => 'Audio-opnames';

  @override
  String get audioRecordingStop => 'Stoppen';

  @override
  String get avatarCropHint => 'Sleep om te verplaatsen · knijp om te zoomen';

  @override
  String get avatarCropPreviewLabel => 'Zo ziet het eruit in de lijst';

  @override
  String get avatarCropTitle => 'Kies het gezicht';

  @override
  String get avatarCropUse => 'Foto gebruiken';

  @override
  String backfillAdvancedRecoveryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count acties',
      one: '1 actie',
    );
    return '$_temp0';
  }

  @override
  String get backfillAdvancedRecoveryTitle => 'Geavanceerd herstel';

  @override
  String get backfillAskPeersConfirmAccept => 'Vragen aan gelijken';

  @override
  String backfillAskPeersConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Hiermee worden alle $count onherstelbare vermeldingen in het sequentielogboek weer als ontbrekend gemarkeerd, zodat de normale inhaalslag andere apparaten opnieuw bevraagt. Apparaten die de gegevens nog hebben, reageren; echt onherstelbare vermeldingen worden na het amnestievenster van zeven dagen opnieuw als onherstelbaar aangemerkt.',
      one: 'Hiermee wordt 1 onherstelbare vermelding in het sequentielogboek weer als ontbrekend gemarkeerd, zodat de normale inhaalslag andere apparaten opnieuw bevraagt. Apparaten die de gegevens nog hebben, reageren; echt onherstelbare vermeldingen worden na het amnestievenster van zeven dagen opnieuw als onherstelbaar aangemerkt.',
    );
    return '$_temp0';
  }

  @override
  String get backfillAskPeersConfirmTitle =>
      'Vragen collega\'s opnieuw om onoplosbaar items?';

  @override
  String get backfillAskPeersDescription =>
      'Draai elke niet op te lossen sequence-log entry terug naar ontbrekende en laat de normale backfill sweep opnieuw vragen peers.';

  @override
  String get backfillAskPeersProcessing => 'Heropenen...';

  @override
  String get backfillAskPeersTitle => 'Vragen aan gelijken voor onoplosbaar';

  @override
  String backfillAskPeersTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vraag naar collega\'s $count items',
      one: 'Vraag peers om 1 ingang',
    );
    return '$_temp0';
  }

  @override
  String get backfillCatchUpDescription =>
      'Trek recente ontbrekende items uit van collega\'s nu.';

  @override
  String get backfillClocksDescription =>
      'Geef instellingsdefinities (categorieën, labels, gewoontes, dashboards, meetwaarden en woordenboektermen), koppelingen tussen items, agententiteiten en agentkoppelingen die zonder vectorklok zijn opgeslagen er alsnog een, zodat je andere apparaten ze kunnen ordenen en ontvangen. Het is genoeg om dit op één apparaat uit te voeren.';

  @override
  String get backfillClocksFailed =>
      'Vectorklokken konden niet worden hersteld';

  @override
  String get backfillClocksTitle => 'Vectorklokken';

  @override
  String get backfillClocksTrigger => 'Vectorklokken herstellen';

  @override
  String backfillDevicesMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apparaat-ID\'s',
      one: '1 apparaat-ID',
    );
    return '$_temp0';
  }

  @override
  String get backfillManualDescription =>
      'Verzoek alle ontbrekende items ongeacht leeftijd. Gebruik dit om oudere synchronisatiekloven te herstellen.';

  @override
  String get backfillManualProcessing => 'Bezig met verwerken...';

  @override
  String get backfillManualTitle => 'Handmatig backfill';

  @override
  String get backfillManualTrigger => 'Verzoek ontbrekende items';

  @override
  String get backfillRecordsAgentEntities => 'Agententiteiten';

  @override
  String get backfillRecordsAgentLinks => 'Agentkoppelingen';

  @override
  String get backfillRecordsAiConfigs => 'AI-instellingen';

  @override
  String get backfillRecordsConsumptionEvents => 'AI-gebruiksgebeurtenissen';

  @override
  String get backfillRecordsDefinitions => 'Instellingsdefinities';

  @override
  String get backfillRecordsEmbeddingVectors => 'Inbeddingen';

  @override
  String get backfillRecordsEmbeddingVectorsHeld => 'Wachtende inbeddingen';

  @override
  String get backfillRecordsEntryLinks => 'Koppelingen tussen items';

  @override
  String get backfillRecordsHint =>
      'Inclusief verwijderde. Gesynchroniseerde apparaten tonen hier dezelfde aantallen; de bijgehouden tellers kunnen tussen hen verschillen.';

  @override
  String get backfillRecordsJournal => 'Dagboekitems';

  @override
  String get backfillRecordsNotifications => 'Meldingen';

  @override
  String get backfillRecordsTitle => 'Records op dit apparaat';

  @override
  String get backfillReRequestDescription =>
      'Re-verzoeken die werden aangevraagd maar nooit ontvangen. Gebruik dit wanneer de antwoorden vastzitten.';

  @override
  String get backfillReRequestProcessing => 'Her-verzoek...';

  @override
  String get backfillReRequestTitle => 'Heraanvraag in afwachting';

  @override
  String get backfillReRequestTrigger => 'In te vullen';

  @override
  String get backfillResetUnresolvableDescription =>
      'Ingangen die gemarkeerd zijn als niet-oplosbare terugzetten naar ontbrekende gegevens, zodat ze opnieuw kunnen worden aangevraagd. Gebruik na herpopulatie van de volgordelog.';

  @override
  String get backfillResetUnresolvableProcessing => 'Herstellen...';

  @override
  String get backfillResetUnresolvableTitle => 'Onoplosbaar herstellen';

  @override
  String get backfillResetUnresolvableTrigger => 'Onoplosbare items herstellen';

  @override
  String get backfillRetireStuckConfirmAccept => 'Nu buiten gebruik stellen';

  @override
  String backfillRetireStuckConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Dit markeert $count momenteel-openen (ontbrekende of gevraagde) sequence-log ingangen als niet-oplosbaar. Gebruik dit om het watermerk te deblokkeren wanneer de ingangen een tijdje vastzitten zonder dat het 7-daagse amnestie venster is voorbijgegaan. Inzendingen kunnen nog steeds worden opgewekt als hun lading later op de schijf aankomt met een geldige vectorklok.',
      one: 'Dit markeert 1 momenteel open (ontbrekende of gevraagde) sequence-log invoer als niet op te lossen. Gebruik dit om het watermerk te deblokkeren wanneer de ingangen zijn vastgezet voor een tijdje zonder de 7-daagse amnestie venster is voorbij. Inzendingen kunnen nog steeds worden opgewekt als hun lading later aankomt op de schijf met een geldige vector klok.',
    );
    return '$_temp0';
  }

  @override
  String get backfillRetireStuckConfirmTitle => 'Nu met pensioen?';

  @override
  String get backfillRetireStuckDescription =>
      'Dwing elke momenteel geopende of gevraagde reeks-log invoer tot onoplosbaar. Sla de 7-daagse amnestie ..gebruik alleen voor vastzittende rijen blokkeren van het watermerk.';

  @override
  String get backfillRetireStuckProcessing => 'Met pensioen...';

  @override
  String get backfillRetireStuckTitle => 'Geplakte items met pensioen';

  @override
  String backfillRetireStuckTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Met pensioen gaan $count vastgelopen items',
      one: 'Terugtrekken 1 vastgelopen ingang',
    );
    return '$_temp0';
  }

  @override
  String get backfillStatsBackfilled => 'Achterin gevuld';

  @override
  String get backfillStatsBurned => 'Verbrand';

  @override
  String get backfillStatsByDevice => 'Bijgehouden tellers per apparaat';

  @override
  String get backfillStatsDeleted => 'Verwijderd';

  @override
  String get backfillStatsMissing => 'Ontbrekend';

  @override
  String get backfillStatsNoData => 'Geen synchronisatiegegevens beschikbaar';

  @override
  String get backfillStatsReceived => 'Ontvangen';

  @override
  String get backfillStatsRefresh => 'Statistieken vernieuwen';

  @override
  String get backfillStatsRequested => 'Verzoek';

  @override
  String get backfillStatsSkipped => 'Overgeslagen';

  @override
  String backfillStatsThisDevice(String name) {
    return '$name (dit apparaat)';
  }

  @override
  String get backfillStatsTitle => 'Synchronisatiestatistieken';

  @override
  String get backfillStatsTrackedCounters => 'Bijgehouden tellers';

  @override
  String get backfillStatsUnresolvable => 'Onoplosbaar';

  @override
  String get backfillStatusInboundQueue => 'Inkomende wachtrij';

  @override
  String get backfillStatusMissing => 'Ontbrekend';

  @override
  String get backfillToggleDescription =>
      'Verzoek om ontbrekende gegevens van de laatste 24 uur.';

  @override
  String get backfillToggleTitle => 'Automatische backfill';

  @override
  String get basicSettings => 'Basisinstellingen';

  @override
  String get calendarHasPlanLabel => 'Heeft een plan';

  @override
  String get calendarTodayLabel => 'Vandaag';

  @override
  String get cancelButton => 'Annuleren';

  @override
  String get categoryActiveDescription =>
      'Inactieve categorieën zullen niet in selectielijsten verschijnen';

  @override
  String get categoryActiveSwitchDescription =>
      'Selecteerbaar voor nieuwe items';

  @override
  String get categoryAgentWakeCadenceDescription =>
      'Geldt voor elke taak in deze categorie zonder eigen ritme, ook voor bestaande taken.';

  @override
  String get categoryAiDefaultsDescription =>
      'Standaard AI-profiel en agent-sjabloon instellen voor nieuwe taken in deze categorie';

  @override
  String get categoryAiDefaultsTitle => 'AI standaard';

  @override
  String get categoryAutomaticAgentWakesDescription =>
      'Wanneer een taak verandert, wordt de assistent in deze categorie automatisch geactiveerd. Geldt voor nieuwe taken; bestaande houden hun eigen instelling.';

  @override
  String get categoryAutomaticAgentWakesLabel =>
      'De assistent automatisch activeren';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Nieuwe audio automatisch transcriberen, nieuwe afbeeldingen analyseren, pull requests samenvatten en documenten die je bewerkt beschrijven in deze categorie';

  @override
  String get categoryAutomaticInferenceLabel => 'Automatische inferentie';

  @override
  String get categoryCreationError =>
      'Aanmaken van categorie is mislukt. Probeer het opnieuw.';

  @override
  String get categoryCrumbMovedOut => 'Zonder categorie';

  @override
  String categoryCrumbMovedTo(String category) {
    return 'Nu in $category';
  }

  @override
  String get categoryDayPlanDescription =>
      'Maak deze categorie beschikbaar voor selectie in het dagplan';

  @override
  String get categoryDayPlanLabel => 'Dagplanning';

  @override
  String get categoryDefaultEventTemplateHint => 'Selecteer een sjabloon';

  @override
  String get categoryDefaultEventTemplateLabel =>
      'Standaard gebeurtenisagent-sjabloon';

  @override
  String get categoryDefaultLanguageDescription =>
      'Een standaardtaal instellen voor taken in deze categorie';

  @override
  String get categoryDefaultProfileHint => 'Selecteer een profiel';

  @override
  String get categoryDefaultTemplateHint => 'Selecteer een sjabloon';

  @override
  String get categoryDefaultTemplateLabel => 'Standaard agent template';

  @override
  String get categoryDeleteConfirm => 'Ja, verwijder deze categorie';

  @override
  String get categoryDeleteConfirmation =>
      'Deze actie kan niet ongedaan worden gemaakt. Alle items in deze categorie blijven behouden maar zullen niet langer worden gecategoriseerd.';

  @override
  String get categoryDeleteTitle => 'Categorie verwijderen?';

  @override
  String get categoryFavoriteBadgeLabel => 'Favoriet';

  @override
  String get categoryFavoriteDescription =>
      'Deze categorie markeren als favoriet';

  @override
  String get categoryIconChooseHint => 'Selecteer een pictogram';

  @override
  String get categoryIconCreateHint => 'Selecteer een pictogram';

  @override
  String get categoryIconEditHint => 'Selecteer een ander pictogram';

  @override
  String get categoryIconLabel => 'Pictogram';

  @override
  String get categoryIconPickerTitle => 'Pictogram kiezen';

  @override
  String get categoryKnowledgeBriefHint =>
      'Flutter-app, repository op github.com/…, tests draaien met make test, …';

  @override
  String get categoryKnowledgeBriefLabel => 'Kennis over de categorie';

  @override
  String get categoryKnowledgeBriefSectionDescription =>
      'Wat elke AI-prompt voor taken in deze categorie moet weten: waar het om gaat, waar de code staat, conventies, valkuilen. Wordt woordelijk overgenomen.';

  @override
  String get categoryKnowledgeBriefSectionTitle => 'Kennis over de categorie';

  @override
  String get categoryNameRequired => 'Categorienaam is vereist';

  @override
  String get categoryNotFound => 'Categorie niet gevonden';

  @override
  String get categoryPrivateBadgeLabel => 'Privé';

  @override
  String get categoryPrivateDescription =>
      'Alleen zichtbaar wanneer privé-items getoond worden';

  @override
  String get categorySearchPlaceholder => 'Zoeken in categorieën…';

  @override
  String get changeSetCardTitle => 'Voorgestelde wijzigingen';

  @override
  String get changeSetConfirmAll => 'Alles bevestigen';

  @override
  String get changeSetConfirmError => 'Toepassen van wijziging is mislukt';

  @override
  String get changeSetItemConfirmed => 'Toegepaste wijziging';

  @override
  String changeSetItemConfirmedWithWarning(String warning) {
    return 'Toegepast met waarschuwing: $warning';
  }

  @override
  String get changeSetItemRejected => 'Wijziging verworpen';

  @override
  String changeSetPendingCount(int count) {
    return '$count in behandeling';
  }

  @override
  String get changeSetSwipeConfirm => 'Bevestigen';

  @override
  String get changeSetSwipeReject => 'Weigeren';

  @override
  String get chatInputCancelRealtime => 'Annuleren (Esc)';

  @override
  String get chatInputCancelRecording => 'Opname annuleren (Esc)';

  @override
  String get chatInputConfigureModel => 'Model instellen';

  @override
  String get chatInputFinishRecording =>
      'Klaar — lees het voor je het verstuurt';

  @override
  String get chatInputHintDefault => 'Vraag naar je taken en productiviteit...';

  @override
  String get chatInputHintSelectModel =>
      'Selecteer een model om te beginnen met chatten';

  @override
  String get chatInputKeyboardHint =>
      'Enter verstuurt · Shift+Enter voor een nieuwe regel';

  @override
  String get chatInputListening => 'Luisteren...';

  @override
  String get chatInputMentionsLabel => 'Suggesties';

  @override
  String get chatInputNoAudioRecorded =>
      'Er is geen audio opgenomen. Probeer het opnieuw.';

  @override
  String get chatInputPleaseWait => 'Wacht even...';

  @override
  String get chatInputProcessing => 'Bezig met verwerken...';

  @override
  String get chatInputRecordingFailed => 'Opname mislukt. Probeer het opnieuw.';

  @override
  String get chatInputRecordingNoAudioModel =>
      'Er is nog geen transcriptiemodel ingesteld. Voeg een model met audio-ondersteuning toe in de AI-instellingen.';

  @override
  String get chatInputRecordingNoAudioModelKept =>
      'Er is nog geen transcriptiemodel ingesteld. Je opname is opgeslagen in het logboek. Voeg een model met audio-ondersteuning toe in de AI-instellingen.';

  @override
  String get chatInputRecordingNoMicPermission =>
      'Lotti kan de microfoon niet gebruiken. Geef Lotti toegang tot de microfoon in je systeeminstellingen.';

  @override
  String get chatInputRecordVoice => 'Voicemail opnemen';

  @override
  String get chatInputSendTooltip => 'Bericht versturen';

  @override
  String get chatInputStopRealtime => 'Stop live transcriptie';

  @override
  String get chatInputStopTooltip => 'Stoppen';

  @override
  String get chatInputStopTranscribe => 'Stoppen en transcriberen';

  @override
  String get chatInputTranscriptionFailed =>
      'Het transcriberen van de opname is mislukt. Probeer het opnieuw.';

  @override
  String get chatInputTranscriptionFailedKept =>
      'Het transcriberen is mislukt. Je opname is opgeslagen in het logboek, dus er is niets verloren.';

  @override
  String get checkInAddNoteHint => 'Voeg een notitie toe…';

  @override
  String get checkInAvoidLabel => 'Beter vermijden';

  @override
  String checkInComposerSubtitle(String name, String day) {
    return 'met $name · laatst gesproken $day';
  }

  @override
  String checkInComposerSubtitleNoContact(String name) {
    return 'met $name · nog geen check-in';
  }

  @override
  String checkInComposerWithName(String name) {
    return 'met $name';
  }

  @override
  String checkInContextSummary(String type, String time, String duration) {
    return '$type · $time · $duration';
  }

  @override
  String get checkInDeleteConfirmMessage =>
      'Deze check-in verwijderen? Dit kan niet ongedaan worden gemaakt.';

  @override
  String get checkInDictateButton => 'Dicteren';

  @override
  String get checkInDiscardDraftAudioKeptMessage =>
      'Deze check-in weggooien? De opname blijft in het journaal.';

  @override
  String get checkInDiscardDraftMessage =>
      'Deze check-in weggooien? Er is niets opgeslagen.';

  @override
  String get checkInDiscardDraftRecordingMessage =>
      'Deze check-in en de opname weggooien? De opname wordt verwijderd.';

  @override
  String get checkInDiscardRecording => 'Weggooien';

  @override
  String get checkInDiscardRecordingBody =>
      'De audio wordt verwijderd. Je check-in blijft open.';

  @override
  String get checkInDurationChip => 'Duur';

  @override
  String checkInDurationChipSemantics(String duration) {
    return 'Duur: $duration. Wijzigen';
  }

  @override
  String get checkInDurationQuickPickHint =>
      'Tik op een duur om die te bewaren, of draai aan het wiel.';

  @override
  String checkInDurationSemanticsLabel(String label) {
    return 'Duur instellen op $label';
  }

  @override
  String get checkInEditTitle => 'Check-in bewerken';

  @override
  String get checkInErrorCreateFailed =>
      'Kon de check-in niet opslaan. Probeer het opnieuw.';

  @override
  String get checkInErrorDeleteFailed =>
      'Kon de check-in niet verwijderen. Probeer het opnieuw.';

  @override
  String get checkInInteractionCall => 'Telefoontje';

  @override
  String get checkInInteractionInPerson => 'In persoon';

  @override
  String get checkInInteractionLabel => 'Hoe hadden jullie contact?';

  @override
  String get checkInInteractionMessage => 'Bericht';

  @override
  String get checkInInteractionOther => 'Anders';

  @override
  String get checkInInteractionVideoCall => 'Videogesprek';

  @override
  String get checkInMicrophoneDeniedBody =>
      'Zet het aan voor Lotti in de systeeminstellingen en tik dan op Dicteren. Er is niets opgenomen.';

  @override
  String get checkInMicrophoneDeniedCalloutTitle => 'Sta microfoontoegang toe';

  @override
  String get checkInMoreCaptionFeeling => 'Gevoel';

  @override
  String get checkInNarrativeHint =>
      'Waar hebben jullie het over gehad? Eén regel is genoeg.';

  @override
  String get checkInNoDuration => 'Geen duur';

  @override
  String get checkInOpenSettingsButton => 'Instellingen openen';

  @override
  String get checkInPayAttentionLabel => 'Let de volgende keer op';

  @override
  String get checkInPreparingLabel => 'Audio voorbereiden…';

  @override
  String get checkInRecorderBusyBody =>
      'Stop die eerst via de opname-indicator en probeer het opnieuw. Er is niets nieuws opgenomen.';

  @override
  String get checkInRecorderBusyTitle => 'Er loopt al een opname';

  @override
  String get checkInRecordingFailedBody =>
      'De microfoon kon niet worden gestart. Probeer het opnieuw of typ de check-in. Er is niets opgenomen.';

  @override
  String get checkInRecordingFailedTitle => 'Opname niet gestart';

  @override
  String get checkInRecordingNotSavedBody =>
      'De opname kon niet worden opgeslagen. Probeer het opnieuw of typ de check-in.';

  @override
  String get checkInRecordingNotSavedTitle =>
      'Opname kon niet worden opgeslagen';

  @override
  String get checkInRemoveTake => 'Opname verwijderen';

  @override
  String get checkInRowDetails => 'Onderwerpen en volgende keer';

  @override
  String get checkInSaveBlockedEmpty =>
      'Voeg een paar woorden toe om op te slaan';

  @override
  String get checkInSaveButton => 'Check-in opslaan';

  @override
  String get checkInSaveShortButton => 'Opslaan';

  @override
  String checkInSaveShortcutHint(String shortcut) {
    return '$shortcut om op te slaan';
  }

  @override
  String get checkInSentimentDelightful => 'Heerlijk';

  @override
  String get checkInSentimentDifficult => 'Moeilijk';

  @override
  String get checkInSentimentGood => 'Goed';

  @override
  String get checkInSentimentLabel => 'Hoe voelde het?';

  @override
  String get checkInSentimentNeutral => 'Neutraal';

  @override
  String get checkInSentimentOptional =>
      'Optioneel. Wordt nooit door de agent ingevuld.';

  @override
  String get checkInSentimentStrained => 'Gespannen';

  @override
  String get checkInSourceCall =>
      'Van het gesprek dat je vanaf deze pagina begon. Alles is aan te passen.';

  @override
  String get checkInSourceDictation =>
      'Uit wat je in je opname zei. Alles is aan te passen.';

  @override
  String get checkInSourceMessage =>
      'Van het bericht dat je vanaf deze pagina stuurde. Alles is aan te passen.';

  @override
  String checkInSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuten',
      one: '1 minuut',
    );
    return '$_temp0';
  }

  @override
  String checkInSpokenSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconden',
      one: '1 seconde',
    );
    return '$_temp0';
  }

  @override
  String get checkInStartedLabel => 'Begonnen';

  @override
  String get checkInStatusPaused => 'Gepauzeerd';

  @override
  String get checkInStatusRecording => 'Opname loopt';

  @override
  String get checkInTakeRemoved => 'Opname verwijderd';

  @override
  String get checkInTakeWordsFollow =>
      'Je kunt nu al opslaan – de woorden volgen.';

  @override
  String checkInTimeChipSemantics(String time) {
    return 'Begin: $time. Wijzigen';
  }

  @override
  String get checkInTopicsHint => 'Kommagescheiden, bijv. werk, reizen';

  @override
  String get checkInTopicsLabel => 'Onderwerpen';

  @override
  String get checkInTranscriptionUnavailableTitle =>
      'Geen transcriptiemodel ingesteld';

  @override
  String get checkInTranscriptMissingBody =>
      'Je opname blijft in het journaal bewaard, ook als je deze check-in weggooit. Probeer het zo nog eens.';

  @override
  String get checkInTranscriptUnavailable =>
      'Kies in de AI-instellingen een standaard inferentieprofiel met een transcriptiemodel, of schrijf je contactmoment op.';

  @override
  String checkInTypeChipSemantics(String type) {
    return 'Soort: $type. Wijzigen';
  }

  @override
  String get checkInTypeInstead => 'Liever typen';

  @override
  String checkInWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count woorden',
      one: '1 woord',
    );
    return '$_temp0';
  }

  @override
  String get checklistAddAnother => 'Nog een checklist toevoegen';

  @override
  String get checklistAddItem => 'Item toevoegen';

  @override
  String checklistAiConfidenceLabel(String level) {
    return 'Vertrouwen: $level';
  }

  @override
  String get checklistAiMarkComplete => 'Markeren voltooid';

  @override
  String get checklistAiSuggestionBody => 'Deze post lijkt te zijn ingevuld:';

  @override
  String get checklistAiSuggestionTitle => 'AI Suggestie';

  @override
  String checklistAllDoneCount(int count) {
    return 'Alle $count klaar';
  }

  @override
  String checklistArchivedCount(int count) {
    return '$count gearchiveerd';
  }

  @override
  String get checklistCollapseTooltip => 'Inklappen';

  @override
  String checklistCompletedShort(int completed, int total) {
    return '$completed/$total klaar';
  }

  @override
  String get checklistCopied => 'Checklist gekopieerd';

  @override
  String get checklistCopyAsText => 'Kopiëren als tekst';

  @override
  String get checklistDelete => 'Checklist verwijderen?';

  @override
  String get checklistDeleteAction => 'Checklist verwijderen';

  @override
  String checklistDoneCount(int count) {
    return '$count klaar';
  }

  @override
  String get checklistExpandTooltip => 'Uitvouwen';

  @override
  String get checklistExportFailed => 'Exporteren mislukt';

  @override
  String checklistItemApprovedInChat(String date) {
    return 'Door jou goedgekeurd in de chat · $date';
  }

  @override
  String get checklistItemArchived => 'Gearchiveerd item';

  @override
  String get checklistItemArchiveUndo => 'Ongedaan maken';

  @override
  String get checklistItemDeleteCancel => 'Annuleren';

  @override
  String get checklistItemDeleteConfirm => 'Bevestigen';

  @override
  String get checklistItemDeleted => 'Item verwijderd';

  @override
  String get checklistItemDeleteWarning =>
      'Deze actie kan niet ongedaan worden gemaakt.';

  @override
  String get checklistItemHint => 'Wat moet er gebeuren?';

  @override
  String get checklistItemsReorder => 'Volgorde van items wijzigen';

  @override
  String get checklistItemSwipeArchive => 'Archiveren';

  @override
  String get checklistItemSwipeDelete => 'Verwijderen';

  @override
  String get checklistItemSwipeRestore => 'Herstellen';

  @override
  String get checklistNothingToExport => 'Geen items om uit te voeren';

  @override
  String get checklistRename => 'Hernoemen';

  @override
  String get checklistRenameTitle => 'Hoe heet deze?';

  @override
  String get checklistShare => 'Delen';

  @override
  String checklistShowAllOpen(int count) {
    return 'Alle $count open items tonen';
  }

  @override
  String get checklistsReorder => 'Volgorde van checklists wijzigen';

  @override
  String citationSource(String number) {
    return 'Bron $number';
  }

  @override
  String get clearButton => 'Wissen';

  @override
  String get colorCustomLabel => 'Aangepast';

  @override
  String get colorLabel => 'Kleur';

  @override
  String get commandPaletteGoTo => 'Ga naar';

  @override
  String get commandPaletteNoResults =>
      'Geen beschikbare commando\'s die overeenkomen met uw zoekopdracht';

  @override
  String get commandPaletteNothingFound =>
      'Niets komt overeen met je zoekopdracht';

  @override
  String get commandPaletteSearchEverythingHint =>
      'Zoek opdrachten, taken, notities, projecten, gebeurtenissen en personen';

  @override
  String get commandPaletteSearchHint => 'Zoeken op commando\'s...';

  @override
  String get commandPaletteSimilarTitles => 'Vergelijkbare titels';

  @override
  String get commandPaletteTitle => 'Opdrachtpalet';

  @override
  String get commonError => 'Fout';

  @override
  String get commonLoading => 'Laden...';

  @override
  String get commonUnknown => 'Onbekend';

  @override
  String get companionCardCollapse => 'Inklappen';

  @override
  String get companionCardCustomize => 'Aanpassen';

  @override
  String get companionCardDemo => 'Demogrootte';

  @override
  String get companionCardDockedLabel =>
      'Metgezel. Wijzig de grootte of verberg hem via de opties.';

  @override
  String get companionCardExpand => 'Uitvouwen';

  @override
  String get companionCardHide => 'Verbergen';

  @override
  String get companionCardLabel =>
      'Metgezel. Sleep om te verplaatsen; wijzig de grootte via de opties.';

  @override
  String get companionCardLarge => 'Groot';

  @override
  String get companionCardOptions => 'Opties van de metgezel';

  @override
  String get companionCardReset => 'Positie en grootte herstellen';

  @override
  String get companionCardResize => 'Formaat wijzigen';

  @override
  String get companionCardSmall => 'Klein';

  @override
  String get companionCardUsualSize => 'Normale grootte';

  @override
  String get companionSettingsAdvancedLabel => 'Geavanceerd';

  @override
  String get companionSettingsCharacterAunt => 'Tante';

  @override
  String get companionSettingsCharacterDescription =>
      'Wie je gezelschap houdt. Elk personage heeft eigen outfits; huid, haarkleur en pit blijven zoals je ze hebt ingesteld.';

  @override
  String get companionSettingsCharacterGrandpa => 'Opa';

  @override
  String get companionSettingsCharacterLabel => 'Personage';

  @override
  String get companionSettingsCharacterLotti => 'Lotti';

  @override
  String get companionSettingsCharacterUncle => 'Oom';

  @override
  String get companionSettingsEyeColourAmber => 'Amber';

  @override
  String get companionSettingsEyeColourBlue => 'Blauw';

  @override
  String get companionSettingsEyeColourBrown => 'Bruin';

  @override
  String get companionSettingsEyeColourDarkBrown => 'Donkerbruin';

  @override
  String get companionSettingsEyeColourGreen => 'Groen';

  @override
  String get companionSettingsEyeColourGrey => 'Grijs';

  @override
  String get companionSettingsEyeColourHazel => 'Hazelnoot';

  @override
  String get companionSettingsEyeColourLabel => 'Oogkleur';

  @override
  String get companionSettingsFaceGroup => 'Huid en ogen';

  @override
  String get companionSettingsHairColourAuburn => 'Koperrood';

  @override
  String get companionSettingsHairColourBlack => 'Zwart';

  @override
  String get companionSettingsHairColourBlue => 'Blauw';

  @override
  String get companionSettingsHairColourBrown => 'Bruin';

  @override
  String get companionSettingsHairColourGrey => 'Grijs';

  @override
  String get companionSettingsHairColourLabel => 'Haarkleur';

  @override
  String get companionSettingsHairColourLavender => 'Lavendel';

  @override
  String get companionSettingsHairColourPink => 'Roze';

  @override
  String get companionSettingsHairColourSilver => 'Zilver';

  @override
  String get companionSettingsHairColourWhite => 'Wit';

  @override
  String get companionSettingsHairGroup => 'Haar';

  @override
  String get companionSettingsHairStyleAfro => 'Afro';

  @override
  String get companionSettingsHairStyleBalding => 'Kalend';

  @override
  String get companionSettingsHairStyleBob => 'Bob';

  @override
  String get companionSettingsHairStyleBun => 'Knot';

  @override
  String get companionSettingsHairStyleCurls => 'Krullen';

  @override
  String get companionSettingsHairStyleLabel => 'Kapsel';

  @override
  String get companionSettingsHairStyleLocs => 'Locs';

  @override
  String get companionSettingsHairStyleLong => 'Lang';

  @override
  String get companionSettingsHairStylePonytail => 'Paardenstaart';

  @override
  String get companionSettingsHairStyleShort => 'Kort';

  @override
  String get companionSettingsHairStyleWaves => 'Golven';

  @override
  String get companionSettingsHearMe => 'Hoor mij';

  @override
  String get companionSettingsOutfitDescription =>
      'Kies een outfit om te houden, of krijg er elke keer dat je de app opent een nieuwe.';

  @override
  String get companionSettingsOutfitEveryday => 'Dagelijks';

  @override
  String get companionSettingsOutfitFestival => 'Festival';

  @override
  String get companionSettingsOutfitGarden => 'Tuin';

  @override
  String get companionSettingsOutfitJazz => 'Jazz';

  @override
  String get companionSettingsOutfitLabel => 'Outfit';

  @override
  String get companionSettingsOutfitLavender => 'Lavendel';

  @override
  String get companionSettingsOutfitMarket => 'Marktdag';

  @override
  String get companionSettingsOutfitNight => 'Avondje uit';

  @override
  String get companionSettingsOutfitRock => 'Rock';

  @override
  String get companionSettingsOutfitSeaside => 'Aan zee';

  @override
  String get companionSettingsOutfitSkate => 'Skatepark';

  @override
  String get companionSettingsOutfitSnow => 'Sneeuwdag';

  @override
  String get companionSettingsOutfitStage => 'Podium';

  @override
  String get companionSettingsOutfitStudio => 'Atelier';

  @override
  String get companionSettingsOutfitSurprise => 'Verras me';

  @override
  String get companionSettingsOutfitWeekend => 'Weekend';

  @override
  String get companionSettingsOutfitWinter => 'Winter';

  @override
  String get companionSettingsSassCheeky => 'Ondeugend';

  @override
  String get companionSettingsSassDescription =>
      'Hoe je maatje opvat wat het je voorleest: warm aanmoedigend, ondeugend plagend of volle pit, met rollende ogen en de blik over de bril.';

  @override
  String get companionSettingsSassLabel => 'Pit';

  @override
  String get companionSettingsSassSassy => 'Brutaal';

  @override
  String get companionSettingsSassWarm => 'Warm';

  @override
  String companionSettingsSkinTone(int number) {
    return 'Huidskleur $number';
  }

  @override
  String get companionSettingsSkinToneLabel => 'Huidskleur';

  @override
  String get companionSettingsSpeakRepliesTitle =>
      'Gesproken vragen hardop beantwoorden';

  @override
  String get companionSettingsTabLook => 'Uiterlijk';

  @override
  String get companionSettingsTabPersonality => 'Persoonlijkheid';

  @override
  String get companionSettingsVoiceDescription =>
      'Vraag iets met je stem en je maatje antwoordt hardop. Een getypte vraag krijgt altijd een geschreven antwoord.';

  @override
  String get companionSettingsVoiceLabel => 'Stem';

  @override
  String get completeHabitFailButton => 'Gemist';

  @override
  String get completeHabitSkipButton => 'Overslaan';

  @override
  String get completeHabitSuccessButton => 'Succes';

  @override
  String get configFlagDailyOsOnboardingEnabled => 'Daily OS-rondleiding';

  @override
  String get configFlagDailyOsOnboardingEnabledDescription =>
      'Begeleid de eerste keer Dagelijkse OS gebruikers door een echte check-in die spraak verandert in een taak en een dagplan.';

  @override
  String get configFlagEnableAiStreaming =>
      'AI-streaming inschakelen voor taakacties';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Stream AI-responsen voor taakgerelateerde acties. Schakel de bufferresponsen uit en houd de UI soepeler.';

  @override
  String get configFlagEnableAiSummaryTts => 'Voorlezen';

  @override
  String get configFlagEnableAiSummaryTtsDescription =>
      'Toont de luidsprekerknoppen bij samenvattingen, chatantwoorden en de kaarten van je coach, en laat je coach spreken. Uit heeft de app geen stem.';

  @override
  String get configFlagEnableCompanion => 'Metgezel';

  @override
  String get configFlagEnableCompanionDescription =>
      'Toon naast de AI-samenvatting een personage dat de samenvatting voorleest, met lippen die synchroon met de stem bewegen. Vereist ‘Voorlezen’.';

  @override
  String get configFlagEnableDailyOs => 'DailyOS inschakelen';

  @override
  String get configFlagEnableDailyOsDescription =>
      'Toon DailyOS in de hoofdnavigatie.';

  @override
  String get configFlagEnableDashboardsPage => 'Dashboards-pagina inschakelen';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Toon de Dashboards pagina in de hoofdnavigatie. Bekijk uw gegevens en inzichten in aanpasbare dashboards.';

  @override
  String get configFlagEnableEvents => 'Gebeurtenissen inschakelen';

  @override
  String get configFlagEnableEventsDescription =>
      'Toon de functie Evenementen om gebeurtenissen aan te maken, te volgen en te beheren in uw journal.';

  @override
  String get configFlagEnableForkHealing => 'Agent vork genezing';

  @override
  String get configFlagEnableForkHealingDescription =>
      'Herstel uiteengelopen agentgeschiedenissen door gebruik op meerdere apparaten door ze bij het volgende wekmoment samen te voegen.';

  @override
  String get configFlagEnableFrontAgent => 'Metgezel-chat';

  @override
  String get configFlagEnableFrontAgentDescription =>
      'Eén plek om alles te vragen: de metgezel vindt de taak-, doel-, project- of persoonsagent die het weet en brengt diens antwoord terug. Experimenteel.';

  @override
  String get configFlagEnableHabitsPage => 'Gewoontespagina inschakelen';

  @override
  String get configFlagEnableHabitsPageDescription =>
      'Toon de Habits pagina in de hoofdnavigatie. Volg en beheer uw dagelijkse gewoonten hier.';

  @override
  String get configFlagEnableHomeWidgets => 'Widgets op het beginscherm';

  @override
  String get configFlagEnableHomeWidgetsDescription =>
      'Toon vastlegknoppen, vervallende taken en de gewoontes van vandaag in widgets op het beginscherm van iPhone en iPad.';

  @override
  String get configFlagEnableLogging => 'Loggen inschakelen';

  @override
  String get configFlagEnableLoggingDescription =>
      'Schakel gedetailleerde logging in voor debugdoeleinden. Dit kan de prestaties beïnvloeden.';

  @override
  String get configFlagEnableMatrix => 'Matrix-synchronisatie inschakelen';

  @override
  String get configFlagEnableMatrixDescription =>
      'Schakel de integratie van Matrix in om uw items te synchroniseren tussen apparaten en met andere Matrix-gebruikers.';

  @override
  String get configFlagEnableNotificationsDescription =>
      'Ontvang meldingen voor herinneringen, updates en belangrijke gebeurtenissen.';

  @override
  String get configFlagEnableProjects => 'Projecten inschakelen';

  @override
  String get configFlagEnableProjectsDescription =>
      'Functies voor projectbeheer tonen voor het organiseren van taken in projecten.';

  @override
  String get configFlagEnableQueryChat => 'Taakchat';

  @override
  String get configFlagEnableQueryChatDescription =>
      'Toont chats voor taken, projecten en categorieën.';

  @override
  String get configFlagEnableRelationships => 'Mensen-pagina inschakelen';

  @override
  String get configFlagEnableRelationshipsDescription =>
      'Toon het tabblad Mensen om je persoonlijke relaties te onderhouden.';

  @override
  String get configFlagEnableSessionRatings =>
      'Sessie-waarderingen inschakelen';

  @override
  String get configFlagEnableSessionRatingsDescription =>
      'Vraag om een snelle sessie rating wanneer u een timer stopt.';

  @override
  String get configFlagEnableTaskDocuments => 'Taakdocumenten';

  @override
  String get configFlagEnableTaskDocumentsDescription =>
      'Taken kunnen Markdown-documenten bevatten; de taakagent en de chat van de taak schrijven en herzien ze wanneer je erom vraagt. Experimenteel.';

  @override
  String get configFlagEnableTimeTunnel => 'Tijdtunnel';

  @override
  String get configFlagEnableTimeTunnelDescription =>
      'Drijf terug door je afgelopen jaar: projecten, reizen en mensen stromen voorbij als lichtstromen. Heeft een eigen plek in de navigatie.';

  @override
  String get configFlagEnableTooltip => 'Hulpballonnen inschakelen';

  @override
  String get configFlagEnableTooltipDescription =>
      'Toon handige tooltips in de hele app om u door functies te leiden.';

  @override
  String get configFlagEnableUnifiedGoals =>
      'Uniforme doelenpagina inschakelen';

  @override
  String get configFlagEnableUnifiedGoalsDescription =>
      'Toon de uniforme doelenpagina in de hoofdnavigatie. Doelen en hun gewoontes verschijnen daar samen op één pagina.';

  @override
  String get configFlagEnableVoiceNoteInbox => 'Spraaknotities in de bel';

  @override
  String get configFlagEnableVoiceNoteInboxDescription =>
      'Toon spraaknotities zonder taak onder je meldingen, zodat je er een taak van kunt maken of ze kunt negeren.';

  @override
  String get configFlagEnableWhatsNew => 'Toon wat nieuw is';

  @override
  String get configFlagEnableWhatsNewDescription =>
      'Nieuwe functies en wijzigingen in de instellingenboom markeren.';

  @override
  String get configFlagEnableYearInSpaceDescription =>
      'Vlieg in 3D door je afgelopen jaar, samen met je metgezel: een ring voor elke maand, je herinneringen op glas. Opent vanuit de instellingen.';

  @override
  String get configFlagHomeWidgetTitles => 'Taaktitels in widgets';

  @override
  String get configFlagHomeWidgetTitlesDescription =>
      'Toon de titels van je vervallende taken in widgets op het beginscherm, waar iedereen die je telefoon ziet ze kan lezen.';

  @override
  String get configFlagPrivate => 'Privé-items tonen?';

  @override
  String get configFlagPrivateDescription =>
      'Schakel dit in om uw inzendingen standaard privé te maken. Privé-items zijn alleen zichtbaar voor u.';

  @override
  String get configFlagRecordLocation => 'Location van het record';

  @override
  String get configFlagRecordLocationDescription =>
      'Automatisch uw locatie registreren met nieuwe items. Dit helpt bij locatie-gebaseerde organisatie en zoeken.';

  @override
  String get configFlagResendAttachments => 'Bijlages opnieuw versturen';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Schakel dit in om mislukte bijlageuploads automatisch opnieuw te verzenden wanneer de verbinding hersteld is.';

  @override
  String get conflictAddToText => 'Aan jouw tekst toevoegen';

  @override
  String get conflictApplyFailedTitle => 'Kon resolutie niet toepassen';

  @override
  String conflictBannerAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen geleden',
      one: '1 dag geleden',
    );
    return '$_temp0';
  }

  @override
  String conflictBannerAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h geleden',
      one: '1 uur geleden',
    );
    return '$_temp0';
  }

  @override
  String get conflictBannerAgoJustNow => 'zojuist';

  @override
  String conflictBannerAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min geleden',
      one: '1 min geleden',
    );
    return '$_temp0';
  }

  @override
  String conflictChangedWhileDeciding(String changes) {
    return 'Gewijzigd terwijl je besliste: $changes. Kijk het nog eens na.';
  }

  @override
  String get conflictCombineStartFrom => 'Beginnen vanaf';

  @override
  String conflictDeletedName(String name) {
    return 'Verwijderd: $name';
  }

  @override
  String get conflictDeleteEverywhere => 'Op alle apparaten verwijderen';

  @override
  String get conflictDetailEntryNotFoundTitle => 'Niet gevonden';

  @override
  String get conflictDetailLoadErrorTitle => 'Kon conflict niet laden';

  @override
  String get conflictDetailNotFoundTitle => 'Conflict niet gevonden';

  @override
  String conflictDetailsFollow(String differences) {
    return '$differences. Ze volgen de versie waarmee je begint.';
  }

  @override
  String conflictDetailsSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andere details zijn op beide gelijk.',
      one: '1 ander detail is op beide gelijk.',
    );
    return '$_temp0';
  }

  @override
  String conflictDetailsSameAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andere details zijn op alle gelijk.',
      one: '1 ander detail is op alle gelijk.',
    );
    return '$_temp0';
  }

  @override
  String get conflictDeviceOther => 'Een ander apparaat';

  @override
  String get conflictDeviceThisComputer => 'Deze computer';

  @override
  String get conflictDeviceThisMac => 'Deze Mac';

  @override
  String get conflictDeviceThisPhone => 'Deze telefoon';

  @override
  String conflictDifferencesUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count verschillen te bekijken',
      one: 'Nog 1 verschil te bekijken',
    );
    return '$_temp0';
  }

  @override
  String get conflictEditedByYou => 'Door jou bewerkt';

  @override
  String get conflictEditText => 'Tekst bewerken';

  @override
  String get conflictEntryChangedTitle =>
      'Het item is intussen gewijzigd — bekijk het verschil opnieuw';

  @override
  String get conflictFieldArchived => 'Gearchiveerd';

  @override
  String get conflictFieldBody => 'Lichaam';

  @override
  String get conflictFieldCadence => 'Hoe vaak contact';

  @override
  String get conflictFieldCategory => 'Categorie';

  @override
  String get conflictFieldChecked => 'Gedaan';

  @override
  String get conflictFieldCover => 'Omslagafbeelding';

  @override
  String get conflictFieldDayPlan => 'Plan voor de dag';

  @override
  String get conflictFieldDescription => 'Beschrijving';

  @override
  String get conflictFieldDueDate => 'Verloopdatum';

  @override
  String get conflictFieldDuration => 'Duur';

  @override
  String get conflictFieldEnd => 'Einde';

  @override
  String get conflictFieldEstimate => 'Raming';

  @override
  String get conflictFieldFlag => 'Vlag';

  @override
  String get conflictFieldImportant => 'Belangrijk';

  @override
  String get conflictFieldIntensity => 'Hoe sterk gevoeld';

  @override
  String get conflictFieldInteraction => 'Soort contact';

  @override
  String get conflictFieldMemory => 'Herinnering';

  @override
  String get conflictFieldNovelty => 'Hoe nieuw';

  @override
  String get conflictFieldOther => 'Overige details';

  @override
  String get conflictFieldOutcome => 'Resultaat';

  @override
  String get conflictFieldPlace => 'Plaats';

  @override
  String get conflictFieldPriority => 'Prioriteit';

  @override
  String get conflictFieldPrivate => 'Privé';

  @override
  String get conflictFieldRatingAnswers => 'Antwoorden';

  @override
  String get conflictFieldStarred => 'Met ster';

  @override
  String get conflictFieldStars => 'Sterren';

  @override
  String get conflictFieldStart => 'Begin';

  @override
  String get conflictFieldStatus => 'Status';

  @override
  String get conflictFieldTitle => 'Titel';

  @override
  String get conflictFieldTranscripts => 'Transcripties';

  @override
  String get conflictFieldValue => 'Waarde';

  @override
  String get conflictFlagFollowUp => 'Follow-up nodig';

  @override
  String get conflictFlagImport => 'Geïmporteerd';

  @override
  String get conflictFlagNone => 'Geen';

  @override
  String get conflictFormattingDiffers => 'Opmaak verschilt';

  @override
  String get conflictGoalFollowsCoach =>
      'De coach van het doel bepaalt welke hiervan blijft. Open het doel om het te wijzigen.';

  @override
  String get conflictKeepEntry => 'Item behouden';

  @override
  String get conflictKeepTask => 'Taak behouden';

  @override
  String get conflictLabelUnavailable => 'Label niet beschikbaar';

  @override
  String get conflictLeadBothDeleted =>
      'Verwijderd op elk apparaat dat het item wijzigde, er valt niets te beslissen.';

  @override
  String conflictLeadDeletion(String edited, String deleted) {
    return 'Bewerkt: $edited. Verwijderd: $deleted. Dit zou je behouden.';
  }

  @override
  String conflictLeadParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Bewerkt op $count apparaten. Je begint met de nieuwste versie en neemt delen van de andere over.',
      two: 'Bewerkt op twee apparaten. Je begint met de nieuwste versie en neemt delen van de andere over.',
    );
    return '$_temp0';
  }

  @override
  String get conflictLeadResolved =>
      'Al opgelost. Zo staat het item nu op dit apparaat, alleen om te lezen.';

  @override
  String get conflictLeadResolvedDeleted =>
      'Al opgelost. Het item is verwijderd.';

  @override
  String get conflictLeadSame =>
      'De versies zeggen hetzelfde, er valt niets te beslissen.';

  @override
  String get conflictLeadTypes =>
      'De versies zijn verschillende soorten items. Kies welke je wilt behouden.';

  @override
  String conflictListConflictFrom(String time) {
    return 'Conflict van $time';
  }

  @override
  String conflictListFieldsDiffer(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$fields verschillen',
      one: '$fields verschilt',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsDifferToo(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$fields verschillen ook',
      one: '$fields verschilt ook',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsJoin(String fields, String last) {
    return '$fields en $last';
  }

  @override
  String get conflictListKept => 'Elke versie blijft bewaard tot je beslist.';

  @override
  String get conflictListPrivateEntry => 'Privé-item';

  @override
  String get conflictListsJoined =>
      'De lijsten verschillen. Wat in elk ervan staat, blijft bewaard.';

  @override
  String get conflictListTextMissing => 'Zonder deze tekst';

  @override
  String get conflictListVersionsAgree => 'Alle versies zeggen hetzelfde';

  @override
  String get conflictNext => 'Volgend conflict';

  @override
  String get conflictNothingRemoved =>
      'Er wordt niets verwijderd tot je kiest.';

  @override
  String conflictNotificationBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items werden bewerkt op twee apparaten',
      one: '1 ingang werd bewerkt op twee apparaten',
    );
    return '$_temp0';
  }

  @override
  String get conflictNotificationTitle => 'Synchroniseren moet je beoordelen';

  @override
  String get conflictPageTitle => 'Conflict synchroniseren';

  @override
  String get conflictPartAllTexts => 'alle teksten';

  @override
  String get conflictPartBothTexts => 'beide teksten';

  @override
  String get conflictPartEditedByYou => '1 door jou bewerkt';

  @override
  String conflictPartsAllFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count delen van',
      two: 'Beide delen van',
      one: 'Van',
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'deze telefoon',
        'thisDevice': 'dit apparaat',
        'thisMac': 'deze Mac',
        'thisComputer': 'deze computer',
        'unknown': 'een ander apparaat',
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
        'thisPhone': 'deze telefoon',
        'thisDevice': 'dit apparaat',
        'thisMac': 'deze Mac',
        'thisComputer': 'deze computer',
        'unknown': 'een ander apparaat',
        'other': '$name',
      },
    );
    return '$count van $_temp0';
  }

  @override
  String get conflictPassage => 'deze alinea';

  @override
  String get conflictPassageAdd => 'Toevoegen';

  @override
  String conflictPassageHereOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'deze telefoon',
        'thisDevice': 'dit apparaat',
        'thisMac': 'deze Mac',
        'thisComputer': 'deze computer',
        'unknown': 'een ander apparaat',
        'other': '$name',
      },
    );
    return 'Op deze plek op $_temp0';
  }

  @override
  String get conflictPassageLeaveOut => 'Weglaten';

  @override
  String conflictPassageOnlyOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'deze telefoon',
        'thisDevice': 'dit apparaat',
        'thisMac': 'deze Mac',
        'thisComputer': 'deze computer',
        'unknown': 'een ander apparaat',
        'other': '$name',
      },
    );
    return 'Alleen op $_temp0';
  }

  @override
  String conflictPosition(int position, int total) {
    return '$position van $total';
  }

  @override
  String conflictSavedName(String name) {
    return 'Opgeslagen: $name';
  }

  @override
  String get conflictSaveEntry => 'Item opslaan';

  @override
  String get conflictSaveTask => 'Taak opslaan';

  @override
  String get conflictsDoneDescription =>
      'Wat je hebt behouden, gaat bij de volgende synchronisatie naar je andere apparaten.';

  @override
  String get conflictsDoneTitle => 'Geen conflicten meer';

  @override
  String get conflictsEmptyDescription =>
      'Alles is nu in sync. Opgelost items blijven beschikbaar in de andere filter.';

  @override
  String get conflictsEmptyTitle => 'Geen conflicten gevonden';

  @override
  String get conflictSettle => 'Conflict afronden';

  @override
  String get conflictShowNextDifference => 'Volgend verschil tonen';

  @override
  String get conflictsResolved => 'Opgelost';

  @override
  String get conflictsUnresolved => 'Onopgelost';

  @override
  String conflictSwapSemantics(String field, String value, String device) {
    return 'Gebruik $field: $value, $device';
  }

  @override
  String get conflictUseAllTexts => 'Alle teksten gebruiken';

  @override
  String get conflictUseBothTexts => 'Beide teksten gebruiken';

  @override
  String get conflictUseOneText => 'Eén tekst gebruiken';

  @override
  String get conflictValueAbsent => 'Niet ingesteld';

  @override
  String get conflictValueNo => 'Nee';

  @override
  String get conflictValueNoCategory => 'Geen categorie';

  @override
  String get conflictValueNoFlag => 'Geen markering';

  @override
  String get conflictValueNoLabels => 'Geen labels';

  @override
  String get conflictValueNotArchived => 'Niet gearchiveerd';

  @override
  String get conflictValueNotChecked => 'Niet gedaan';

  @override
  String get conflictValueNotImportant => 'Niet als belangrijk gemarkeerd';

  @override
  String get conflictValueNotPrivate => 'Niet privé';

  @override
  String get conflictValueNotStarred => 'Geen ster';

  @override
  String conflictValueStars(String stars) {
    return '$stars van 5 sterren';
  }

  @override
  String get conflictValueYes => 'Ja';

  @override
  String conflictVersionArrived(String devices) {
    return 'Terwijl je aan het beslissen was, kwam er nog een versie binnen, van: $devices. Bekijk de verschillen nog een keer.';
  }

  @override
  String get conflictVersionDeleted => 'Verwijderd';

  @override
  String get conflictVersionEdited => 'Bewerkt';

  @override
  String get contactChannelLabelLabel => 'Label (optioneel)';

  @override
  String get contactChannelTypeEmail => 'E-mail';

  @override
  String get contactChannelTypeMessaging => 'Berichten';

  @override
  String get contactChannelTypeMobile => 'Mobiel';

  @override
  String get contactChannelTypePhone => 'Telefoon';

  @override
  String get contactChannelValueLabel => 'Nummer of adres';

  @override
  String get contactUsDiscordLabel => 'Discord';

  @override
  String get contactUsEmailSubject => 'Feedback over Lotti';

  @override
  String get contactUsGithubLabel => 'GitHub';

  @override
  String get contactUsLabel => 'Neem contact op';

  @override
  String get copyAsMarkdown => 'Kopiëren als markdown';

  @override
  String get copyAsText => 'Als tekst kopiëren';

  @override
  String get correctionExampleCancel => 'Annuleren';

  @override
  String correctionExamplePending(int seconds) {
    return 'Correctie opslaan in ${seconds}S...';
  }

  @override
  String get correctionExamplesEmpty =>
      'Nog geen correcties vastgelegd. Bewerk een checklist-item om uw eerste voorbeeld toe te voegen.';

  @override
  String get correctionExamplesSectionDescription =>
      'Wanneer u handmatig checklist items corrigeert, worden deze correcties hier opgeslagen en gebruikt om AI suggesties te verbeteren.';

  @override
  String get correctionExamplesSectionTitle =>
      'Voorbeelden van correctie van de Checklist';

  @override
  String correctionExamplesWarning(int count, int max) {
    return 'Dat heb je. $count correcties. Alleen de meest recente $max zal worden gebruikt in AI-prompts. Overweeg het verwijderen van oude of redundante voorbeelden.';
  }

  @override
  String get coverArtChipActive => 'Omslag';

  @override
  String get coverArtChipSet => 'Omslag instellen';

  @override
  String get coverArtGenerationComplete => 'Dek de kunst klaar!';

  @override
  String get coverArtGenerationDismissHint =>
      'U kunt deze .. generatie blijft op de achtergrond';

  @override
  String get coverArtPasteFailed => 'Kon de omslag niet plakken';

  @override
  String get coverArtPasteFromClipboard => 'Plakken als omslag';

  @override
  String get coverArtPasteFromClipboardHint =>
      'Maakt de afbeelding op je klembord tot de omslag van deze taak.';

  @override
  String get createButton => 'Aanmaken';

  @override
  String get createCategoryTitle => 'Categorie aanmaken';

  @override
  String get createEntryLabel => 'Nieuw item aanmaken';

  @override
  String get createEntryTitle => 'Toevoegen';

  @override
  String get createEntryTriggerHintFull =>
      'Notitie, checklist, spraaknotitie, afbeelding en meer toevoegen';

  @override
  String get customColor => 'Aangepaste kleur';

  @override
  String get dailyOsBriefingEmpty =>
      'Voor deze dag heeft nog niets een deadline, is niets gepland of vastgelegd.';

  @override
  String dailyOsBriefingFailed(String reason) {
    return 'De briefing kon niet worden geschreven: $reason';
  }

  @override
  String get dailyOsBriefingIntro =>
      'Hoe de dag ervoor staat en wat er nog over is, geschreven wanneer je erom vraagt.';

  @override
  String get dailyOsBriefingNoModel =>
      'Stel een model in voor Daily OS om de briefing te schrijven.';

  @override
  String get dailyOsBriefingOpen => 'Briefing';

  @override
  String dailyOsBriefingOutdated(String time) {
    return 'Geschreven: $time. De dag is verdergegaan.';
  }

  @override
  String get dailyOsBriefingReadAloud => 'Briefing voorlezen';

  @override
  String get dailyOsBriefingTimeLabel => 'Tijd';

  @override
  String get dailyOsBriefingUnreadable =>
      'Het antwoord van het model bevatte geen briefing. Probeer het opnieuw.';

  @override
  String get dailyOsBriefingWriting => 'Briefing wordt geschreven';

  @override
  String get dailyOsDayPlan => 'Dagplan';

  @override
  String get dailyOsDayViewPanelHide => 'Dagweergave verbergen';

  @override
  String get dailyOsDayViewPanelShow => 'Dagweergave tonen';

  @override
  String get dailyOsEveningPlanBannerStart => 'Morgen plannen, 3 minuten';

  @override
  String get dailyOsEveningPlanBannerStartCta => 'Nu plannen';

  @override
  String get dailyOsEveningPlanGoalStatement =>
      'Elke avond krijgt de volgende dag een plan: één ding dat moet en een paar andere.';

  @override
  String get dailyOsEveningPlanGoalTitle => 'Morgen is gepland';

  @override
  String get dailyOsEveningPlanSettingsDescription =>
      'Een korte chat die de volgende dag plant: één ding dat moet, een paar andere en een eerste stap.';

  @override
  String get dailyOsEveningPlanSettingsEnable => 'Elke avond aanbieden';

  @override
  String get dailyOsEveningPlanSettingsEnableDescription =>
      'Voegt een doel toe dat klaar is op elke dag dat je een plan opslaat.';

  @override
  String get dailyOsEveningPlanSettingsFollow =>
      'Meteen aanbieden zodra dit doel voor vandaag klaar is';

  @override
  String get dailyOsEveningPlanSettingsReminder => 'Uiterlijk aanbieden om';

  @override
  String get dailyOsEveningPlanStartNow => 'Morgen plannen';

  @override
  String get dailyOsEveningPlanTitle => 'Avondplanning';

  @override
  String get dailyOsNextActivityActionFailed =>
      'Die actie is niet afgerond. Je opname is nog veilig – probeer het opnieuw.';

  @override
  String get dailyOsNextActivityDaySummary => 'Dagoverzicht';

  @override
  String get dailyOsNextActivityDeleteDialogBody =>
      'De audio en de transcriptie die nog in behandeling is, worden van deze dag verwijderd.';

  @override
  String get dailyOsNextActivityDeleteDialogTitle => 'Deze opname verwijderen?';

  @override
  String get dailyOsNextActivityDeleteRecording => 'Verwijderen';

  @override
  String get dailyOsNextActivityEmpty => 'Nog geen opnames of check-ins.';

  @override
  String get dailyOsNextActivityHandled => 'Afgehandeld';

  @override
  String dailyOsNextActivityHandledCount(int count) {
    return '$count afgehandeld';
  }

  @override
  String get dailyOsNextActivityLoadFailed =>
      'Je opgeslagen activiteit staat nog op dit apparaat, maar kon nu niet worden geladen.';

  @override
  String get dailyOsNextActivityMissingAudio =>
      'Dit item is bewaard, maar het audiobestand is niet beschikbaar op dit apparaat. Herstel het bestand en probeer het daarna opnieuw.';

  @override
  String get dailyOsNextActivityNeedsAttention => 'Vraagt aandacht';

  @override
  String get dailyOsNextActivityNeedsYou => 'Wacht op jou';

  @override
  String get dailyOsNextActivityOpenSetup => 'Transcriptie-instellingen openen';

  @override
  String get dailyOsNextActivityPlanAvailable => 'Je dagplan is beschikbaar.';

  @override
  String get dailyOsNextActivityPlanCreated => 'Plan gemaakt';

  @override
  String get dailyOsNextActivityReady => 'Klaar voor gebruik';

  @override
  String get dailyOsNextActivityRetry => 'Transcriptie opnieuw proberen';

  @override
  String get dailyOsNextActivityRetryLoad => 'Opnieuw laden';

  @override
  String get dailyOsNextActivitySaved => 'Lokaal opgeslagen';

  @override
  String get dailyOsNextActivitySetupRequired =>
      'Je opname is veilig. Stel een model voor audiotranscriptie in en probeer het daarna opnieuw.';

  @override
  String get dailyOsNextActivitySubmitted => 'Aan de dag toegevoegd';

  @override
  String get dailyOsNextActivityTranscribing => 'Bezig met transcriberen';

  @override
  String get dailyOsNextActivityTranscriptPending =>
      'Je opname is opgeslagen. De transcriptie volgt nog.';

  @override
  String get dailyOsNextActivityUseToPlan => 'Gebruiken om het plan te maken';

  @override
  String get dailyOsNextActivityUseToRefine => 'Gebruiken om te verfijnen';

  @override
  String get dailyOsNextActivityVoiceNote => 'Spraakmemo';

  @override
  String dailyOsNextActivityWaitingCount(int count) {
    return '$count wachtend';
  }

  @override
  String get dailyOsNextActivityWaitingForNetwork => 'Wachten op verbinding';

  @override
  String dailyOsNextAgendaBudgetLeft(String duration) {
    return 'nog $duration budget';
  }

  @override
  String dailyOsNextAgendaBudgetOver(String duration) {
    return '$duration boven budget';
  }

  @override
  String get dailyOsNextAgendaBudgetUsed => 'budget op';

  @override
  String dailyOsNextAgendaCapacityOf(String capacity) {
    return 'van $capacity';
  }

  @override
  String dailyOsNextAgendaDoneOf(int done, int total) {
    return '$done van $total klaar';
  }

  @override
  String dailyOsNextAgendaDoneRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items klaar',
      one: '1 item klaar',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaDue => 'Vervalt';

  @override
  String get dailyOsNextAgendaDueNotPlanned => 'Vervalt en niet gepland';

  @override
  String get dailyOsNextAgendaFocus => 'Focus';

  @override
  String get dailyOsNextAgendaFocusClear => 'Focus wissen';

  @override
  String get dailyOsNextAgendaFocusDone => 'Klaar';

  @override
  String get dailyOsNextAgendaFocusPick => 'Kies de focus van de dag';

  @override
  String dailyOsNextAgendaGoalLeft(String amount, int days, String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': 'vandaag nog $amount',
        'week': 'deze week nog $amount',
        'month': 'deze maand nog $amount',
        'other': 'nog $amount · laatste $days dagen',
      },
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextAgendaGoalReached(int days, String period, String reading) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$reading vandaag',
        'week': '$reading deze week',
        'month': '$reading deze maand',
        'other': '$reading in $days dagen',
      },
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaHideDone => 'Verberg afgeronde items';

  @override
  String dailyOsNextAgendaLeftOf(int left, int total) {
    return '$left van $total te gaan';
  }

  @override
  String get dailyOsNextAgendaNoPlanTitle => 'Nog geen plan voor deze dag.';

  @override
  String get dailyOsNextAgendaNow => 'Nu';

  @override
  String get dailyOsNextAgendaPlanDone => 'Plan klaar';

  @override
  String get dailyOsNextAgendaShowAll => 'Alles';

  @override
  String get dailyOsNextAgendaShowDone => 'Toon afgeronde items';

  @override
  String get dailyOsNextAgendaShowLeft => 'Wat er nog is';

  @override
  String dailyOsNextAgendaSoFar(String duration) {
    return '$duration tot nu toe';
  }

  @override
  String dailyOsNextAgendaSpent(String duration) {
    return '$duration besteed';
  }

  @override
  String get dailyOsNextAgendaStateDone => 'Klaar';

  @override
  String get dailyOsNextAgendaStateInProgress => 'In behandeling';

  @override
  String get dailyOsNextAgendaStateOpen => 'Openen';

  @override
  String get dailyOsNextAgendaStateOverdue => 'Te laat';

  @override
  String get dailyOsNextAgendaStateUntouched => 'Geen tijd vastgelegd';

  @override
  String dailyOsNextAgendaTimeInAll(String duration) {
    return '$duration in totaal';
  }

  @override
  String get dailyOsNextAgendaTimeNoTask => 'Zonder taak';

  @override
  String get dailyOsNextAgendaTimeSpent => 'Bestede tijd';

  @override
  String get dailyOsNextAgendaTimeSpentToday => 'Vandaag bestede tijd';

  @override
  String get dailyOsNextBlockCreateEvent => 'Gebeurtenis maken';

  @override
  String get dailyOsNextBlockCreateTask => 'Taak maken';

  @override
  String get dailyOsNextBlockEditCategoryLabel => 'Categorie';

  @override
  String get dailyOsNextBlockEditFailed =>
      'Kon het blok niet bijwerken . Probeer het opnieuw.';

  @override
  String get dailyOsNextBlockEditNameLabel => 'Titel';

  @override
  String get dailyOsNextBlockEditOpenEvent => 'Gebeurtenis openen';

  @override
  String get dailyOsNextBlockEditOpenTask => 'Open taak';

  @override
  String get dailyOsNextBlockEditSave => 'Wijzigingen opslaan';

  @override
  String get dailyOsNextBlockEditSaved => 'Schema bijgewerkt.';

  @override
  String get dailyOsNextBlockEditTimeLabel => 'Begin en einde';

  @override
  String get dailyOsNextBlockEditTitle => 'Blok bewerken';

  @override
  String get dailyOsNextBlockEditTooltip => 'Blok bewerken';

  @override
  String get dailyOsNextBlockEditWhyLabel => 'Waarom dit tijdstip';

  @override
  String get dailyOsNextBlockEventCreated => 'Gebeurtenis gemaakt.';

  @override
  String get dailyOsNextBlockEventCreatedNotLinked =>
      'Gebeurtenis gemaakt, maar niet aan dit blok gekoppeld.';

  @override
  String get dailyOsNextBlockEventLinked => 'Gekoppeld aan de gebeurtenis.';

  @override
  String get dailyOsNextBlockEventUnlinked =>
      'Losgekoppeld van de gebeurtenis.';

  @override
  String get dailyOsNextBlockLinked => 'Gekoppeld aan de taak.';

  @override
  String get dailyOsNextBlockLinkEvent => 'Koppelen aan een gebeurtenis';

  @override
  String get dailyOsNextBlockLinkTask => 'Koppelen aan een taak';

  @override
  String get dailyOsNextBlockMoveTooltip => 'Blok verplaatsen';

  @override
  String get dailyOsNextBlockRemove => 'Uit het plan halen';

  @override
  String get dailyOsNextBlockRemoved => 'Uit het plan gehaald.';

  @override
  String get dailyOsNextBlockResizeEndTooltip => 'Einde aanpassen';

  @override
  String get dailyOsNextBlockResizeStartTooltip => 'Start aanpassen';

  @override
  String get dailyOsNextBlockTaskCreated => 'Taak gemaakt.';

  @override
  String get dailyOsNextBlockTaskCreatedNotLinked =>
      'Taak gemaakt, maar niet aan dit blok gekoppeld.';

  @override
  String get dailyOsNextBlockUnlinked => 'Losgekoppeld van de taak.';

  @override
  String get dailyOsNextBlockUnlinkEvent => 'Gebeurtenis ontkoppelen';

  @override
  String get dailyOsNextBlockUnlinkTask => 'Taak ontkoppelen';

  @override
  String dailyOsNextBriefingBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Je hebt $count blokken gepland.',
      one: 'Je hebt één blok gepland.',
      zero: 'Er is nog niets gepland.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingCapacityLabel(String breakdown) {
    return 'Geplande tijd per categorie: $breakdown';
  }

  @override
  String dailyOsNextBriefingDoneCaption(int count) {
    return '$count klaar';
  }

  @override
  String dailyOsNextBriefingDueTasks(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done van $total taken die vervallen klaar.',
      one: '$done van 1 taak die vervalt klaar.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingFocus(String title) {
    return 'Focus: $title.';
  }

  @override
  String dailyOsNextBriefingFocusDone(String title) {
    return 'Focus klaar: $title.';
  }

  @override
  String dailyOsNextBriefingFree(String duration) {
    return 'Er is nog $duration van je dag vrij.';
  }

  @override
  String dailyOsNextBriefingFreeCaption(String duration) {
    return '$duration vrij';
  }

  @override
  String get dailyOsNextBriefingFullyBooked => 'Je dag zit vol.';

  @override
  String dailyOsNextBriefingGoals(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done van $total doelen gehaald.',
      one: '$done van 1 doel gehaald.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uur',
      one: '1 uur',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHoursAndMinutes(String hours, String minutes) {
    return '$hours en $minutes';
  }

  @override
  String dailyOsNextBriefingLongest(String title, String duration) {
    return 'Het langste is $title, met $duration.';
  }

  @override
  String dailyOsNextBriefingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuten',
      one: '1 minuut',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingMoreCategories(int count) {
    return '+$count meer';
  }

  @override
  String dailyOsNextBriefingNext(String time, String title) {
    return 'Hierna om $time: $title.';
  }

  @override
  String dailyOsNextBriefingNextFocus(String time) {
    return 'Hierna om $time: je focus.';
  }

  @override
  String get dailyOsNextBriefingNoPlan =>
      'Er is nog geen plan voor deze dag. Een korte check‑in maakt er een.';

  @override
  String get dailyOsNextBriefingNothingLeft =>
      'Voor vandaag staat er niets meer gepland.';

  @override
  String dailyOsNextBriefingOverCaption(String duration) {
    return '$duration te veel';
  }

  @override
  String dailyOsNextBriefingPlannedCaption(String duration) {
    return '$duration gepland';
  }

  @override
  String get dailyOsNextBriefingPlayTooltip => 'Luister naar je dag';

  @override
  String get dailyOsNextBriefingStopTooltip => 'Stop de briefing';

  @override
  String dailyOsNextBriefingTrackedCaption(String duration) {
    return '$duration bijgehouden';
  }

  @override
  String get dailyOsNextCaptureRecordingSavedStatus => 'Opname opgeslagen';

  @override
  String get dailyOsNextCapturesPanelTitle => 'Opnames';

  @override
  String get dailyOsNextCategoryFilterAll => 'Alle categorieën';

  @override
  String get dailyOsNextDayAgentStatusAttention => 'Vraagt aandacht';

  @override
  String get dailyOsNextDayAgentStatusDayClosed => 'Dag afgesloten';

  @override
  String get dailyOsNextDayAgentStatusWorking => 'Bezig met plannen…';

  @override
  String dailyOsNextDayAgentTokensToday(int tokens) {
    return '$tokens tokens gebruikt om deze dag te plannen';
  }

  @override
  String get dailyOsNextDayBack => 'Terug';

  @override
  String get dailyOsNextDayDeleteDialogBody =>
      'De opgestelde blokken voor deze dag zullen worden verwijderd. Opnames en hun audio opnames blijven in uw dagboek.';

  @override
  String get dailyOsNextDayDeleteDialogCancel => 'Annuleren';

  @override
  String get dailyOsNextDayDeleteDialogConfirm => 'Verwijderen';

  @override
  String get dailyOsNextDayDeleteDialogTitle => 'Dit plan verwijderen?';

  @override
  String get dailyOsNextDayMenuDeletePlan => 'Plan verwijderen';

  @override
  String get dailyOsNextDayMenuSettings => 'Dagelijkse OS-instellingen';

  @override
  String get dailyOsNextDayMoreTooltip => 'Meer';

  @override
  String dailyOsNextDayOverline(String lead, String detail) {
    return '$lead · $detail';
  }

  @override
  String get dailyOsNextDayRelationToday => 'Vandaag';

  @override
  String get dailyOsNextDayRelationTomorrow => 'Morgen';

  @override
  String get dailyOsNextDayRelationYesterday => 'Gisteren';

  @override
  String get dailyOsNextDayTitle => 'Jouw dag';

  @override
  String get dailyOsNextDayWhyChipLabel => 'Waarom';

  @override
  String get dailyOsNextDraftingRetry => 'Probeer het opnieuw';

  @override
  String get dailyOsNextEditTitleHint => 'Titel bewerken';

  @override
  String get dailyOsNextGenericError => 'Er is iets misgegaan.';

  @override
  String dailyOsNextKnowledgeNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dingen die ik merkte .. beoordeling',
      one: '1 ding dat ik merkte .. beoordeling',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapAfternoon => 'Middag';

  @override
  String get dailyOsNextMapEarlier => 'Eerder item';

  @override
  String get dailyOsNextMapEmpty => 'Op deze dag is niets vastgelegd.';

  @override
  String get dailyOsNextMapEvening => 'Avond';

  @override
  String get dailyOsNextMapHours => 'Uren van de dag';

  @override
  String get dailyOsNextMapLater => 'Later item';

  @override
  String get dailyOsNextMapMorning => 'Ochtend';

  @override
  String get dailyOsNextMapNoPosition => 'Geen locatie opgeslagen';

  @override
  String dailyOsNextMapNoPositionBetween(String before, String after) {
    return 'Geen locatie opgeslagen · tussen $before en $after';
  }

  @override
  String get dailyOsNextMapOpenEntry => 'Item openen';

  @override
  String get dailyOsNextMapRemovePlace => 'Locatie verwijderen';

  @override
  String get dailyOsNextMapRemovePlaceFailed =>
      'De locatie kon niet worden verwijderd — probeer het opnieuw';

  @override
  String get dailyOsNextMapRemovePlaceMessage =>
      'Het item blijft. De locatie wordt op al je apparaten verwijderd en is niet terug te halen.';

  @override
  String dailyOsNextMapRemovePlaceOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Er zijn hier nog $count items van deze dag gemaakt. Die houden hun locatie.',
      one:
          'Er is hier nog 1 item van deze dag gemaakt. Dat houdt zijn locatie.',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapRemovePlaceTitle => 'Deze locatie verwijderen?';

  @override
  String get dailyOsNextMapRoughPosition =>
      'Alleen een globale locatie opgeslagen';

  @override
  String get dailyOsNextMapTwoFingers => 'Beweeg de kaart met twee vingers';

  @override
  String get dailyOsNextMapWholeDay => 'Hele dag';

  @override
  String get dailyOsNextPlanViewActivity => 'Activiteit';

  @override
  String get dailyOsNextPlanViewAgenda => 'Agenda';

  @override
  String get dailyOsNextPlanViewDay => 'Dag';

  @override
  String get dailyOsNextPlanViewMap => 'Kaart';

  @override
  String get dailyOsNextRefineDiffDropped => 'Geschrapt';

  @override
  String get dailyOsNextRefineDiffNewTask => 'Nieuwe taak';

  @override
  String get dailyOsNextRenameFailed => 'Kon de naam van';

  @override
  String get dailyOsNextTimelineActual => 'Werkelijk';

  @override
  String get dailyOsNextTimelineArrange => 'Blokjes ordenen';

  @override
  String get dailyOsNextTimelineArrangeShort => 'Ordenen';

  @override
  String get dailyOsNextTimelineBothLanes => 'Beide banen';

  @override
  String get dailyOsNextTimelineOneLane => 'Eén baan';

  @override
  String get dailyOsNextTimelinePlanned => 'Plan';

  @override
  String dailyOsNextTimelineSessionOf(int index, int total) {
    return 'Directoraat $index van $total';
  }

  @override
  String get dailyOsNextTimelineShowBoth => 'Plan en werkelijke samen tonen';

  @override
  String get dailyOsNextTimelineShowPaged =>
      'Bewegingsbaar plan en werkelijke tonen';

  @override
  String get dailyOsNextTimelineTracked => 'traced';

  @override
  String dailyOsNextTimeSpentEarlierSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eerdere sessies',
      one: '1 vorige zitting',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextTimeSpentShowLess => 'Minder tonen';

  @override
  String dailyOsNextTimeSpentSummary(String duration, int completedCount) {
    return '$duration · $completedCount klaar';
  }

  @override
  String get dailyOsNextTimeSpentTitle => 'Vandaag tot nu toe';

  @override
  String get dailyOsNextWeekStripNextWeek => 'Volgende week';

  @override
  String get dailyOsNextWeekStripPreviousWeek => 'Vorige week';

  @override
  String dailyOsNextWeekStripSelectDay(String date) {
    return '$date selecteren';
  }

  @override
  String dailyOsPlanCardChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wijzigingen in het plan',
      one: '1 wijziging in het plan',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardDay(String day) {
    return 'Plan voor $day';
  }

  @override
  String get dailyOsPlanCardDiscard => 'Weggooien';

  @override
  String dailyOsPlanCardDiscardChange(String title) {
    return 'Wijziging van $title weggooien';
  }

  @override
  String get dailyOsPlanCardDiscarded => 'Weggegooid';

  @override
  String dailyOsPlanCardFill(String range) {
    return '$range vullen';
  }

  @override
  String get dailyOsPlanCardKeep => 'Als concept bewaren';

  @override
  String get dailyOsPlanCardKept => 'Concept bewaard';

  @override
  String dailyOsPlanCardLeftOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken voor deze dag open gelaten',
      one: '1 taak voor deze dag open gelaten',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardNothing => 'Niets om op te slaan';

  @override
  String get dailyOsPlanCardNotSaved => 'Niet opgeslagen';

  @override
  String dailyOsPlanCardOpenDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken voor deze dag hebben geen plek',
      one: '1 taak voor deze dag heeft geen plek',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardPutBack => 'Terugzetten';

  @override
  String dailyOsPlanCardPutBackNamed(String title) {
    return '$title terugzetten';
  }

  @override
  String dailyOsPlanCardRemove(String title) {
    return '$title weghalen';
  }

  @override
  String get dailyOsPlanCardReplaced => 'Vervangen door een nieuwer concept';

  @override
  String get dailyOsPlanCardReview => 'Bekijken';

  @override
  String dailyOsPlanCardSaveBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blokken opslaan',
      one: '1 blok opslaan',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wijzigingen opslaan',
      one: '1 wijziging opslaan',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blokken opgeslagen',
      one: '1 blok opgeslagen',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wijzigingen opgeslagen',
      one: '1 wijziging opgeslagen',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveLeaveOpen(int count, int open) {
    return '$count opslaan, $open open laten';
  }

  @override
  String get dailyOsPlanCardTimeSuggested => 'Tijd voorgesteld';

  @override
  String get dailyOsPlanCardToday => 'Plan voor vandaag';

  @override
  String get dailyOsPlanCardWaiting => 'Concept niet opgeslagen';

  @override
  String dailyOsPlanChangeFrom(String time) {
    return 'Vanaf $time';
  }

  @override
  String dailyOsPlannerBriefingDue(int done, int total) {
    return '$done van $total met deadline klaar';
  }

  @override
  String dailyOsPlannerBriefingFirst(String time, String title) {
    return 'Eerst om $time: $title.';
  }

  @override
  String dailyOsPlannerBriefingGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doelen gehaald',
      one: '1 doel gehaald',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingLeaving(String time) {
    return 'Weg om $time';
  }

  @override
  String dailyOsPlannerBriefingNow(String title, String time) {
    return 'Nu: $title, tot $time.';
  }

  @override
  String get dailyOsPlannerChatClose => 'Chat sluiten';

  @override
  String get dailyOsPlannerChatEmpty =>
      'Vertel me wat deze dag moet bevatten. Ik maak het plan naast je en pas het aan terwijl we praten.';

  @override
  String get dailyOsPlannerChatFailedInactive =>
      'De planner van deze dag is niet actief. Open bovenaan de details om hem te hervatten of te verwijderen.';

  @override
  String get dailyOsPlannerChatFailedNoAnswer =>
      'De planner heeft geen antwoord afgemaakt. Probeer het opnieuw of vraag minder tegelijk.';

  @override
  String get dailyOsPlannerChatFailedNoChat =>
      'Deze voorbije dag heeft geen eigen chat, dus je kunt hem hier niet wijzigen.';

  @override
  String get dailyOsPlannerChatFailedNoModel =>
      'Er is geen AI-model ingesteld voor de planner. Kies er een in Instellingen.';

  @override
  String get dailyOsPlannerChatHint => 'Wat wil je gedaan krijgen?';

  @override
  String get dailyOsPlannerChatOpen => 'Plannen';

  @override
  String get dailyOsPlannerChatProposed => 'Voorgestelde wijzigingen';

  @override
  String get dailyOsPlannerChatReadAloud => 'Antwoord voorlezen';

  @override
  String get dailyOsPlannerChatSending => 'Aan het plannen…';

  @override
  String get dailyOsPlannerChatTitle => 'Planner';

  @override
  String dailyOsPlannerGoalAskAfter(String item, String block) {
    return 'Zal ik $item na $block toevoegen?';
  }

  @override
  String dailyOsPlannerGoalAskAt(String item, String time) {
    return 'Zal ik $item om $time toevoegen?';
  }

  @override
  String dailyOsPlannerGoalBehind(String title) {
    return '$title loopt achter.';
  }

  @override
  String dailyOsPlannerGoalBehindCount(String title, String count) {
    return '$title loopt achter, $count.';
  }

  @override
  String get dailyOsPlannerGoalNoRoom => 'Daar is vandaag geen plek meer voor.';

  @override
  String dailyOsPlannerMissedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Voor $count geplande taken is geen tijd vastgelegd. Waar moeten ze heen?',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerMissedOne(String title, String time) {
    return '$title stond om $time gepland en er is geen tijd voor vastgelegd. Waar moet het heen?';
  }

  @override
  String get dailyOsPlannerOpenerAsk =>
      'Heb je vaste afspraken voordat ik de dag plan?';

  @override
  String get dailyOsPlannerOpenerAskChange => 'Wat moet er anders?';

  @override
  String get dailyOsPlannerOpenerAskLeaving => 'Moet je op een vaste tijd weg?';

  @override
  String get dailyOsPlannerOpenerAskWithDue =>
      'Die plan ik eerst in. Heb je vaste afspraken?';

  @override
  String dailyOsPlannerOpenerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken moeten deze dag af:',
      one: 'Eén taak moet deze dag af:',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerOpenerFull(String planned) {
    return '$planned is gepland, en de dag is vol.';
  }

  @override
  String dailyOsPlannerOpenerLeaving(String planned, String time) {
    return '$planned is gepland, en je gaat om $time weg.';
  }

  @override
  String dailyOsPlannerOpenerMore(int count) {
    return 'en nog $count';
  }

  @override
  String dailyOsPlannerOpenerOver(String planned, String over) {
    return '$planned is gepland, $over meer dan er in de dag past.';
  }

  @override
  String get dailyOsPlannerOpenerPlanIt =>
      'Geen vaste afspraken, plan mijn dag';

  @override
  String dailyOsPlannerOpenerPlanned(String planned, String free) {
    return '$planned is gepland en $free is vrij.';
  }

  @override
  String get dailyOsPlannerReplyAddIt => 'Ja, voeg het toe';

  @override
  String get dailyOsPlannerReplyDone => 'Wat heb ik vandaag gedaan?';

  @override
  String get dailyOsPlannerReplyLeave => 'Ik moet weg om…';

  @override
  String get dailyOsPlannerReplyNotToday => 'Vandaag niet';

  @override
  String get dailyOsPlannerReplyReplan => 'Plan de rest van de dag opnieuw';

  @override
  String get dailyOsPlannerReplyTooMuch => 'Dat is te veel voor één dag';

  @override
  String dailyOsPlannerSayAddAfter(String item, String block) {
    return 'Voeg $item toe na $block';
  }

  @override
  String dailyOsPlannerSayAddAt(String item, String time) {
    return 'Voeg $item toe om $time';
  }

  @override
  String get dailyOsPlannerTaskProposalCreate => 'Taak aanmaken';

  @override
  String get dailyOsPlannerTaskProposalSkip => 'Overslaan';

  @override
  String get dailyOsSettingsChooseModelDescription =>
      'Overschrijf alleen het denkmodel van de planner.';

  @override
  String get dailyOsSettingsChooseModelTitle => 'Kies modeloverschrijven';

  @override
  String get dailyOsSettingsChooseProfileDescription =>
      'Overschrijf het volledige inleidende profiel van deze planner.';

  @override
  String get dailyOsSettingsChooseProfileTitle => 'Kies dagelijks OS-profiel';

  @override
  String get dailyOsSettingsDataDisclosure =>
      'Dagelijkse OS stuurt relevante taken, captures, plannen, geleerde voorkeuren, en andere samengestelde planning context naar de geselecteerde provider voor verwerking.';

  @override
  String get dailyOsSettingsDefaultProfileDescription =>
      'Gebruikt door Daily OS tenzij de planner instantie een override heeft.';

  @override
  String get dailyOsSettingsDefaultProfileMissing => 'Kies een profiel';

  @override
  String get dailyOsSettingsDefaultRestored => 'Daily OS-standaard hersteld';

  @override
  String get dailyOsSettingsDirectOverrideActive =>
      'Direct model override is actief.';

  @override
  String get dailyOsSettingsInferenceTitle => 'Standaard inferentieprofiel';

  @override
  String get dailyOsSettingsInstanceCurrentSetup =>
      'Huidige planner-configuratie';

  @override
  String get dailyOsSettingsInstanceOverrideDescription =>
      'Gebruik het standaardprofiel van Daily OS, kies een ander profiel of vervang alleen het denkmodel van deze planner.';

  @override
  String get dailyOsSettingsInstanceOverrideTitle => 'Dagelijkse OS-inferentie';

  @override
  String get dailyOsSettingsLocalDisclosure =>
      'Het geselecteerde eindpunt is op dit apparaat.';

  @override
  String get dailyOsSettingsMapPrecise => 'Onnauwkeurige locaties verbergen';

  @override
  String get dailyOsSettingsMapPreciseDescription =>
      'Op dagen met nauwkeurige locaties laat het tabblad Kaart locaties weg die er meer dan 100 m naast kunnen zitten. Dagen zonder nauwkeurige locaties houden ze allemaal.';

  @override
  String dailyOsSettingsModelChanged(String model) {
    return 'Daily OS gebruikt nu $model';
  }

  @override
  String get dailyOsSettingsNameNudgeAction => 'Naam toevoegen';

  @override
  String get dailyOsSettingsNameNudgeBody =>
      'Een voorkeursnaam toevoegen maakt check-ins persoonlijker. U kunt zonder deze plannen blijven plannen.';

  @override
  String get dailyOsSettingsNameNudgeTitle => 'Hoe mag Daily OS je aanspreken?';

  @override
  String dailyOsSettingsProfileChanged(String profile) {
    return 'Daily OS gebruikt nu $profile';
  }

  @override
  String get dailyOsSettingsProfileOverrideActive =>
      'Profieloverschrijven actief';

  @override
  String dailyOsSettingsRemoteDisclosure(String provider, String host) {
    return 'Dagelijkse OS stuurt de samengestelde planning context naar $provider op $host voor verwerking op afstand.';
  }

  @override
  String get dailyOsSettingsSetupAction => 'Dagelijkse OS instellen';

  @override
  String get dailyOsSettingsSetupRequiredBody =>
      'Daily OS heeft je providerkeuze nodig voordat het je planningscontext kan verwerken.';

  @override
  String get dailyOsSettingsSetupRequiredTitle => 'Kies een inferentieprofiel';

  @override
  String get dailyOsSettingsSubtitle =>
      'Kies hoe Daily OS u aanspreekt en welk gevolggevingsprofiel uw dagen plant.';

  @override
  String get dailyOsSettingsTitle => 'Daily OS';

  @override
  String get dailyOsSettingsTreeSubtitle =>
      'Planning, personalisatie en AI provider';

  @override
  String get dailyOsSettingsUseDefault => 'Dagelijkse OS-standaard gebruiken';

  @override
  String get dailyOsSettingsUseDefaultDescription =>
      'Volg het profiel dat geselecteerd is in de Daily OS-instellingen.';

  @override
  String get dailyOsTodayButton => 'Vandaag';

  @override
  String get dashboardActiveLabel => 'Actief';

  @override
  String get dashboardActiveSwitchDescription =>
      'In de dashboardslijst getoond';

  @override
  String get dashboardAddChartsTitle => 'Grafieken';

  @override
  String get dashboardAddHabitButton => 'Gewoontes';

  @override
  String get dashboardAddHabitTitle => 'Gewoontegrafieken';

  @override
  String get dashboardAddHealthButton => 'Gezondheid';

  @override
  String get dashboardAddHealthTitle => 'Gezondheidskaarten';

  @override
  String get dashboardAddMeasurementButton => 'Metingen';

  @override
  String get dashboardAddMeasurementTitle => 'Meetkaarten toevoegen';

  @override
  String get dashboardAddMeasurementTooltip => 'Meting toevoegen';

  @override
  String get dashboardAddSurveyButton => 'Enquêtes';

  @override
  String get dashboardAddSurveyTitle => 'Overzichtsgrafieken';

  @override
  String get dashboardAddWorkoutButton => 'Trainingen';

  @override
  String get dashboardAddWorkoutTitle => 'Werkschema\'s';

  @override
  String get dashboardAggregationApplyImmediately =>
      'Kies een samenvatting. Wijzigingen zijn onmiddellijk van toepassing.';

  @override
  String get dashboardAggregationDailyAverage => 'Daggemiddelde';

  @override
  String get dashboardAggregationDailyMax => 'Dagelijks max.';

  @override
  String get dashboardAggregationDailyTotal => 'Dagelijks totaal';

  @override
  String get dashboardAggregationHourlyTotal => 'Totaal uur';

  @override
  String get dashboardAggregationLabel => 'Samenvoegtype:';

  @override
  String get dashboardAggregationTitle => 'Samenvoegtype';

  @override
  String get dashboardAvailableChartsDescription =>
      'Kies een type, selecteer een of meer grafieken, voeg ze dan toe.';

  @override
  String get dashboardAvailableChartsTitle =>
      'Toevoegen van grafieken per type';

  @override
  String get dashboardCategoryLabel => 'Categorie';

  @override
  String get dashboardChartNoData => 'Geen gegevens in dit bereik';

  @override
  String get dashboardConfigurationDescription =>
      'Sla het dashboard op en kopieer vervolgens de JSON configuratie.';

  @override
  String get dashboardConfigurationTitle => 'Export configuratie';

  @override
  String get dashboardCopyHint => '& Kopieer dashboard-configuratie opslaan';

  @override
  String get dashboardCopyLabel => 'JSON opslaan en kopiëren';

  @override
  String get dashboardCurrentChartsDescription =>
      'Sleep naar herschikken. Meetkaarten kunnen worden geselecteerd om hun aggregatie te wijzigen.';

  @override
  String get dashboardCurrentChartsTitle => 'Grafieken op dit dashboard';

  @override
  String get dashboardDeleteConfirm => 'Ja, verwijder dit dashboard';

  @override
  String get dashboardDeleteHint => 'Dashboard verwijderen';

  @override
  String get dashboardDeleteQuestion => 'Wil je dit dashboard verwijderen?';

  @override
  String get dashboardDescriptionLabel => 'Beschrijving (facultatief)';

  @override
  String get dashboardEditAggregationLabel => 'Aggregatie bewerken';

  @override
  String get dashboardHealthBloodPressure => 'Bloeddruk';

  @override
  String get dashboardHealthDiastolic => 'Diastomisch';

  @override
  String get dashboardHealthSystolic => 'Systolisch';

  @override
  String dashboardMeasurementAddButtonWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Toevoegen $count grafieken',
      one: 'Toevoegen 1 grafiek',
    );
    return '$_temp0';
  }

  @override
  String dashboardMeasurementAggregationFor(String name) {
    return 'Grafiekmodus voor $name';
  }

  @override
  String get dashboardMeasurementAggregationHelp =>
      'Selecteer meetkaarten. Pas de grafiekmodus aan in de geselecteerde rijen voordat u deze toevoegt.';

  @override
  String get dashboardNameLabel => 'Naam dashboard';

  @override
  String get dashboardNoChartsAdded => 'Nog geen grafieken toegevoegd.';

  @override
  String get dashboardNoHabitsForCharts =>
      'Maak eerst een gewoonte om gewoontediagrammen toe te voegen.';

  @override
  String get dashboardNoMeasurablesForCharts =>
      'Maak eerst een meetbaar om meetkaarten toe te voegen.';

  @override
  String get dashboardNotFound => 'Dashboard niet gevonden';

  @override
  String get dashboardPrivateLabel => 'Privé';

  @override
  String get dashboardRemoveChartLabel => 'Grafiek verwijderen';

  @override
  String get dashboardReorderChartLabel => 'Grafiek herschikken';

  @override
  String get dashboardTakeSurveyTooltip => 'Onderzoek uitvoeren';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'beoordeeld als $verdict';
  }

  @override
  String get defaultLanguage => 'Standaardtaal';

  @override
  String get deleteButton => 'Verwijderen';

  @override
  String get deleteDeviceLabel => 'Uit synchronisatie verwijderen';

  @override
  String get demoAiNudgeBody =>
      'De demowereld bevat fictieve AI-providers, dus AI-acties kunnen hier niet echt draaien. Koppel je eigen AI-account om echte AI in de demo te gebruiken. Je sleutel blijft in deze demowereld, tenzij je hem meekopieert bij het verlaten.';

  @override
  String get demoAiNudgeCancel => 'Niet nu';

  @override
  String get demoAiNudgeConfirm => 'Echte AI instellen';

  @override
  String get demoAiNudgeTitle => 'De AI in de demo doet alsof';

  @override
  String get demoAiSetupSuccessBody =>
      'Deze demowereld gebruikt nu je echte AI-account. Je sleutel blijft hier, tenzij je hem meekopieert bij het verlaten.';

  @override
  String get demoAiSetupSuccessTitle => 'Echte AI is actief';

  @override
  String get demoBannerExit => 'Afsluiten';

  @override
  String get demoBannerLabel => 'Demowereld';

  @override
  String get demoBannerSubtitle => 'Je dagboek blijft onaangeroerd';

  @override
  String get demoCopyBody =>
      'Kies de taken en notities die je naar je dagboek wilt kopiëren.';

  @override
  String get demoCopyConfirm => 'Kopiëren en afsluiten';

  @override
  String get demoCopyFailedToast =>
      'Het kopiëren van je demowerk is mislukt — alles staat nog in de demowereld, dus je kunt het opnieuw proberen.';

  @override
  String get demoCopyProgress => 'Je werk wordt gekopieerd…';

  @override
  String get demoCopySectionAiSetup => 'AI-configuratie';

  @override
  String get demoCopySectionEntries => 'Dagboeknotities';

  @override
  String get demoCopySectionTasks => 'Taken';

  @override
  String get demoCopySelectAll => 'Alles selecteren';

  @override
  String get demoCopyTitle => 'Mijn werk meenemen';

  @override
  String demoCopyToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items naar je dagboek gekopieerd',
      one: '1 item naar je dagboek gekopieerd',
    );
    return '$_temp0';
  }

  @override
  String get demoDeleteFailedToast =>
      'Kon de demogegevens niet verwijderen — probeer het opnieuw.';

  @override
  String get demoEnterFailedToast =>
      'Kon de demowereld niet openen — probeer het opnieuw.';

  @override
  String get demoEnteringProgress => 'Demowereld wordt klaargezet…';

  @override
  String get demoExitCandidatesError =>
      'Kon je werk om te kopiëren niet controleren. Je kunt de demo toch verlaten.';

  @override
  String get demoExitConfirm => 'Demo afsluiten';

  @override
  String get demoExitFailedToast =>
      'Kon de demo niet verlaten — probeer het opnieuw.';

  @override
  String get demoExitSheetBody =>
      'Je demowereld blijft bewaard — je kunt altijd terugkomen.';

  @override
  String get demoExitSheetTitle => 'Demo verlaten?';

  @override
  String get demoExitTakeWork => 'Mijn werk meenemen…';

  @override
  String demoMediaDownloadCount(int completed, int total) {
    return '$completed van $total';
  }

  @override
  String get demoMediaDownloadProgress => 'Demofoto\'s downloaden';

  @override
  String get demoMediaDownloadRetry =>
      'Sommige demofoto\'s konden niet worden gedownload. Bij de volgende start wordt het opnieuw geprobeerd.';

  @override
  String demoMediaPromptDownload(String size) {
    return 'Downloaden ($size)';
  }

  @override
  String demoMediaPromptMessage(String size) {
    return 'De demo bevat voorbeeldfoto\'s, een download van $size. Je kunt hem ook zonder verkennen: wazige voorbeelden nemen dan de plaats van de foto\'s in.';
  }

  @override
  String get demoMediaPromptSkip => 'Doorgaan zonder foto\'s';

  @override
  String get demoMediaPromptTitle => 'Demofoto\'s downloaden?';

  @override
  String get demoOnboardingExplore => 'Verkennen met voorbeeldgegevens';

  @override
  String get demoSettingsDeleteConfirm =>
      'Demowereld en alle bijbehorende gegevens verwijderen?';

  @override
  String get demoSettingsDeleteTitle => 'Demogegevens verwijderen';

  @override
  String get demoSettingsDeleteToast => 'Demogegevens verwijderd';

  @override
  String get demoSettingsExitTitle => 'Demo afsluiten';

  @override
  String get demoSettingsHealthImportUnavailable =>
      'Import van gezondheidsgegevens is niet beschikbaar in de demowereld';

  @override
  String get demoSettingsInsideSubtitle =>
      'Een pinguïnkolonie met taken, gewoontes en projecten, en een reis om de aarde om doorheen te vliegen';

  @override
  String get demoSettingsRealAiActiveSubtitle =>
      'Echte AI is ingesteld in deze demowereld';

  @override
  String get demoSettingsRealAiSubtitle =>
      'Gebruik je eigen AI-account in de demowereld';

  @override
  String get demoSettingsRealAiTitle => 'Echte AI in de demo inschakelen';

  @override
  String get demoSettingsResetConfirm =>
      'Demowereld opnieuw instellen? Al je wijzigingen daar gaan verloren.';

  @override
  String get demoSettingsResetTitle => 'Demogegevens opnieuw instellen';

  @override
  String get demoSettingsResumeTitle => 'Terug naar de demowereld';

  @override
  String get demoSettingsSyncUnavailable =>
      'Synchronisatie is niet beschikbaar in de demowereld';

  @override
  String get demoSettingsTrySubtitle =>
      'Verken Lotti met voorbeeldgegevens — je dagboek blijft onaangeroerd';

  @override
  String get demoSettingsTryTitle => 'Demowereld uitproberen';

  @override
  String get demoTryButton => 'Demo uitproberen';

  @override
  String get designPromptGenerationCardTitle => 'Ontwerpprompt';

  @override
  String get designSystemActionVariantTitle => 'Met actie';

  @override
  String get designSystemActivatedLabel => 'Geactiveerd';

  @override
  String get designSystemAvatarAwayLabel => 'Weg';

  @override
  String get designSystemAvatarBusyLabel => 'Bezet';

  @override
  String get designSystemAvatarConnectedLabel => 'Verbonden';

  @override
  String get designSystemAvatarEnabledLabel => 'Ingeschakeld';

  @override
  String get designSystemAvatarSizeMatrixTitle => 'Matrixgrootte';

  @override
  String get designSystemAvatarStatusMatrixTitle => 'Statusmatrix';

  @override
  String get designSystemBackLabel => 'Terug';

  @override
  String get designSystemBreadcrumbCurrentLabel => 'Broodkruimels';

  @override
  String get designSystemBreadcrumbDesignSystemLabel => 'Ontwerpsysteem';

  @override
  String get designSystemBreadcrumbHomeLabel => 'Begin';

  @override
  String get designSystemBreadcrumbMobileLabel => 'Mobiel';

  @override
  String get designSystemBreadcrumbProjectsLabel => 'Projecten';

  @override
  String get designSystemBreadcrumbSampleLabel => 'Broodkruimels';

  @override
  String get designSystemBreadcrumbTrailTitle => 'Broodkruimelpad';

  @override
  String get designSystemCalendarPickerLabel => 'Agendapicker';

  @override
  String get designSystemCalendarViewsTitle => 'Agendaweergaven';

  @override
  String get designSystemCalloutInfoSample =>
      'Een informatieve toon: rand en pictogram dragen de kleur, het bericht blijft goed leesbaar.';

  @override
  String get designSystemCaptionDescriptionSample =>
      'Verwijderen van alle gebruikers ongepubliceerd dit project. Voeg gebruikers om het opnieuw te publiceren.';

  @override
  String get designSystemCaptionIconLeftLabel => 'Links pictogram';

  @override
  String get designSystemCaptionIconTopLabel => 'Bovenpictogram';

  @override
  String get designSystemCaptionNoIconLabel => 'Geen pictogram';

  @override
  String get designSystemCaptionTitleSample => 'Titel';

  @override
  String get designSystemCaptionVariantsTitle => 'Bijschrift Varianten';

  @override
  String get designSystemCaptionWithActionsLabel => 'Met acties';

  @override
  String get designSystemCaptionWithoutActionsLabel => 'Zonder maatregelen';

  @override
  String get designSystemChatInputBusyLabel => 'Wacht op een antwoord';

  @override
  String get designSystemChatInputBusySample => 'Antwoordt…';

  @override
  String get designSystemChatInputDraftSample =>
      'Vanmiddag van twee tot vijf wil ik met de trein naar Berlijn en onderweg de slides voor maandag afmaken. Plan het zo dat de belastingaangifte vóór vertrek klaar is.';

  @override
  String get designSystemChatInputErrorLabel => 'Niet aangekomen';

  @override
  String get designSystemChatInputErrorSample =>
      'Dat is niet aangekomen. Je woorden staan er nog.';

  @override
  String get designSystemChatInputHelperSample =>
      'Typ @ om een categorie te noemen';

  @override
  String get designSystemChatInputHintSample => 'Vraag maar raak…';

  @override
  String get designSystemChatInputIdleLabel => 'Leeg';

  @override
  String get designSystemChatInputMentionDraftSample => 'Wat is te laat in @We';

  @override
  String get designSystemChatInputMentionLabel => 'Een categorie noemen met @';

  @override
  String get designSystemChatInputMentionWoodworking => 'Houtbewerking';

  @override
  String get designSystemChatInputMentionWork => 'Werk';

  @override
  String get designSystemChatInputMentionWorkshop => 'Werkplaats voorbereiden';

  @override
  String get designSystemChatInputPartialSample =>
      'Vanmiddag van twee tot vijf wil ik';

  @override
  String get designSystemChatInputProofreadLabel =>
      'Gezegd — lees het, en verstuur';

  @override
  String get designSystemChatInputRecordingLabel => 'Opnemen';

  @override
  String get designSystemChatInputStatesTitle => 'Statussen van het chatveld';

  @override
  String get designSystemChatInputTranscribingLabel => 'Transcriberen';

  @override
  String get designSystemCheckboxLabel => 'Controlevakje';

  @override
  String get designSystemContextMenuDeleteLabel => 'Verwijderen';

  @override
  String get designSystemContextMenuVariantsTitle => 'Context menu Varianten';

  @override
  String get designSystemCountdownVariantTitle => 'Met aftellen';

  @override
  String get designSystemDateCardsTitle => 'Datumkaarten';

  @override
  String get designSystemDefaultLabel => 'Standaard';

  @override
  String get designSystemDisabledLabel => 'Uitgeschakeld';

  @override
  String get designSystemDividerLabelText => 'Verdeellabel';

  @override
  String get designSystemDropdownComboboxTitle => 'Combobox';

  @override
  String get designSystemDropdownFieldLabel => 'Label';

  @override
  String get designSystemDropdownInputLabel => 'Invoer';

  @override
  String get designSystemDropdownListTitle => 'Lijst met uitloop';

  @override
  String get designSystemDropdownMultiselectInputLabel => 'Selecteer teams';

  @override
  String get designSystemDropdownMultiselectTitle => 'Meer selecteren';

  @override
  String get designSystemDropdownOptionAnalytics => 'Analytics';

  @override
  String get designSystemDropdownOptionBackend => 'Backend';

  @override
  String get designSystemDropdownOptionDesign => 'Ontwerp';

  @override
  String get designSystemDropdownOptionFrontend => 'Frontend';

  @override
  String get designSystemDropdownOptionGrowth => 'Groei';

  @override
  String get designSystemDropdownOptionMobile => 'Mobiel';

  @override
  String get designSystemDropdownOptionQa => 'QA';

  @override
  String get designSystemErrorLabel => 'Fout';

  @override
  String get designSystemFileUploadClickLabel => 'Klik om te uploaden';

  @override
  String get designSystemFileUploadCompleteLabel => 'Voltooid';

  @override
  String get designSystemFileUploadDefaultLabel => 'Standaard';

  @override
  String get designSystemFileUploadDragLabel => 'of sleep en drop';

  @override
  String get designSystemFileUploadDropZoneSectionTitle =>
      'Gebied waar de vangst plaatsvindt';

  @override
  String get designSystemFileUploadErrorLabel => 'Fout';

  @override
  String get designSystemFileUploadFailedText => 'Uploaden mislukt';

  @override
  String get designSystemFileUploadHintText =>
      'SVG, PNG, JPG of GIF (max. 800×400px)';

  @override
  String get designSystemFileUploadHoverLabel => 'Hover';

  @override
  String get designSystemFileUploadItemSectionTitle => 'Bestandsitems';

  @override
  String get designSystemFileUploadRetryLabel => 'Opnieuw proberen';

  @override
  String get designSystemFileUploadUploadingLabel => 'Uploaden';

  @override
  String get designSystemFilledLabel => 'Voltooid';

  @override
  String get designSystemHeaderApiDocumentationLabel => 'API-documentatie';

  @override
  String get designSystemHeaderBackActionLabel => 'Terug';

  @override
  String get designSystemHeaderDesktopSectionTitle => 'Bureaublad';

  @override
  String get designSystemHeaderHelpActionLabel => 'Hulp';

  @override
  String get designSystemHeaderMobileSectionTitle => 'Mobiel';

  @override
  String get designSystemHeaderNotificationsActionLabel => 'Kennisgevingen';

  @override
  String get designSystemHeaderSearchActionLabel => 'Zoeken';

  @override
  String get designSystemHorizontalLabel => 'Horizontaal';

  @override
  String get designSystemHoverLabel => 'Hover';

  @override
  String get designSystemInfoLabel => 'Informatie';

  @override
  String get designSystemInputErrorSample => 'Dit veld is vereist';

  @override
  String get designSystemInputHelperSample => 'Voer uw naam in';

  @override
  String get designSystemInputHintSample => 'Plaatshouder...';

  @override
  String get designSystemInputLabelSample => 'Label';

  @override
  String get designSystemInputVariantsTitle => 'Invoervarianten';

  @override
  String get designSystemInputWithErrorLabel => 'Met fout';

  @override
  String get designSystemInputWithHelperLabel => 'Met hulptekst';

  @override
  String get designSystemInputWithIconsLabel => 'Met pictogrammen';

  @override
  String get designSystemListItemActivatedLabel => 'Geactiveerd';

  @override
  String get designSystemListItemOneLineLabel => 'Eén regel';

  @override
  String get designSystemListItemSubtitleSample => 'Ondertiteling';

  @override
  String get designSystemListItemTitleSample => 'Titel';

  @override
  String get designSystemListItemTwoLinesLabel => 'Twee regels';

  @override
  String get designSystemListItemVariantsTitle => 'Lijst Item Varianten';

  @override
  String get designSystemListItemWithDividerLabel => 'met scheidingswand';

  @override
  String get designSystemMediumLabel => 'Middel';

  @override
  String designSystemMyDailyDurationHoursMinutesCompact(
    int hours,
    int minutes,
  ) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get designSystemNavigationCollapsedLabel => 'Ingestort';

  @override
  String get designSystemNavigationDailyFilterSectionTitle =>
      'Dagelijks filter';

  @override
  String get designSystemNavigationExpandedLabel => 'Uitbreid';

  @override
  String get designSystemNavigationFilterByBlockLabel => 'Filteren op blok';

  @override
  String get designSystemNavigationHikingLabel => 'Wandelen';

  @override
  String get designSystemNavigationHolidayLabel => 'Vakantie';

  @override
  String get designSystemNavigationInsightsLabel => 'Inzichten';

  @override
  String get designSystemNavigationLottiTasksLabel => 'Taken van Lotti';

  @override
  String get designSystemNavigationMyDailyLabel => 'Mijn dag';

  @override
  String get designSystemNavigationNewLabel => 'Nieuw';

  @override
  String get designSystemNavigationPlaceholderLabel => 'Plaatshouder';

  @override
  String get designSystemNavigationSidebarSectionTitle => 'Zijbalk Varianten';

  @override
  String get designSystemNavigationSubComponentsSectionTitle =>
      'Subcomponenten';

  @override
  String get designSystemNavigationTabBarSectionTitle =>
      'Tabbladbalk Varianten';

  @override
  String get designSystemPressedLabel => 'Gedrukt';

  @override
  String get designSystemProgressBarChunkyLabel => 'Chunky';

  @override
  String get designSystemProgressBarLabelAndPercentageLabel =>
      'Label + percentage';

  @override
  String get designSystemProgressBarLabelOnlyLabel => 'Alleen label';

  @override
  String get designSystemProgressBarOffLabel => 'Uit';

  @override
  String get designSystemProgressBarPercentageOnlyLabel => 'Percentage';

  @override
  String get designSystemProgressBarQuestBarLabel => 'Quest-balk';

  @override
  String get designSystemProgressBarQuestLabel => 'Mega prijzenlabel';

  @override
  String get designSystemProgressBarSampleLabel => 'Voortgangsbalk-label';

  @override
  String get designSystemRadioButtonLabel => 'Radioknop';

  @override
  String get designSystemScrollbarSizesTitle => 'Schuifbalkgroottes';

  @override
  String get designSystemSearchClearLabel => 'Zoekopdracht wissen';

  @override
  String get designSystemSearchFilledText => 'Lotti-zoekopdracht';

  @override
  String get designSystemSearchHintLabel => 'Type gebruiker';

  @override
  String get designSystemSelectedLabel => 'Geselecteerd';

  @override
  String get designSystemSizeScaleTitle => 'Grootteschaal';

  @override
  String get designSystemSmallLabel => 'Klein';

  @override
  String get designSystemSpinnerPlainLabel => 'Normaal';

  @override
  String get designSystemSpinnerSkeletonPulseLabel => 'Pols';

  @override
  String get designSystemSpinnerSkeletonsTitle => 'Skeletten';

  @override
  String get designSystemSpinnerSkeletonWaveLabel => 'Golf';

  @override
  String get designSystemSpinnerSpinnersTitle => 'Spinners';

  @override
  String get designSystemSpinnerTrackLabel => 'met track';

  @override
  String designSystemSplitButtonDropdownSemantics(String label) {
    return 'Openen $label opties';
  }

  @override
  String get designSystemStateMatrixTitle => 'Statusmatrix';

  @override
  String get designSystemSuccessLabel => 'Succes';

  @override
  String get designSystemTabBarTitle => 'Tabbalk';

  @override
  String get designSystemTabHeaderFiltersLabel => 'Filters';

  @override
  String get designSystemTabPendingLabel => 'In afwachting';

  @override
  String get designSystemTaskListBlockedLabel => 'Geblokkeerd';

  @override
  String get designSystemTaskListDefaultLabel => 'Standaard';

  @override
  String get designSystemTaskListHoverLabel => 'Hover';

  @override
  String get designSystemTaskListItemSectionTitle => 'Taaklijst Item Varianten';

  @override
  String get designSystemTaskListOnHoldLabel => 'In wacht';

  @override
  String get designSystemTaskListOpenLabel => 'Openen';

  @override
  String get designSystemTaskListPressedLabel => 'Gedrukt';

  @override
  String get designSystemTaskListSampleTime => '8:00-9:30';

  @override
  String get designSystemTaskListSampleTitle => 'Gebruikerstest';

  @override
  String get designSystemTaskListWithDividerLabel => 'met scheidingswand';

  @override
  String get designSystemTextareaErrorSample => 'Dit veld is vereist';

  @override
  String get designSystemTextareaHelperSample => 'Voer hier uw bericht in';

  @override
  String get designSystemTextareaHintSample => 'Typ iets...';

  @override
  String get designSystemTextareaLabelSample => 'Label';

  @override
  String get designSystemTextareaVariantsTitle => 'Tekstgebied Varianten';

  @override
  String get designSystemTextareaWithCounterLabel => 'met teller';

  @override
  String get designSystemTextareaWithErrorLabel => 'Met fout';

  @override
  String get designSystemTextareaWithHelperLabel => 'Met hulptekst';

  @override
  String get designSystemTieredTextTitle => 'Getrapte tekst in drie breedtes';

  @override
  String get designSystemTimePickerFormatsTitle => 'Tijdsformaten';

  @override
  String get designSystemTimePickerTwelveHourLabel => '12 uur';

  @override
  String get designSystemTimePickerTwentyFourHourLabel => '24 uur';

  @override
  String get designSystemTitleOnlyVariantTitle => 'Alleen titel Variant';

  @override
  String get designSystemToastDetailsLabel => 'Kennisgevings-gegevens';

  @override
  String get designSystemToggleLabel => 'Schakel label in/uit';

  @override
  String get designSystemTooltipIconMessageSample =>
      'Hulpzame informatie over dit veld';

  @override
  String get designSystemTooltipIconVariantsTitle =>
      'Pictogram voor gereedschapsbalk';

  @override
  String get designSystemUndoLabel => 'Ongedaan maken';

  @override
  String get designSystemVariantMatrixTitle => 'Variant Matrix';

  @override
  String get designSystemVerticalLabel => 'Verticaal';

  @override
  String get designSystemWarningLabel => 'Waarschuwing';

  @override
  String get designSystemWeeklyCalendarLabel => 'Wekelijkse agenda';

  @override
  String get designSystemWithLabelLabel => 'Met label';

  @override
  String get desktopEmptyStateSelectDashboard =>
      'Selecteer een dashboard om details te bekijken';

  @override
  String get desktopEmptyStateSelectProject =>
      'Selecteer een project om details te bekijken';

  @override
  String get desktopEmptyStateSelectTask =>
      'Selecteer een taak om details te bekijken';

  @override
  String deviceDeletedSuccess(String deviceName) {
    return '$deviceName uit synchronisatie verwijderd';
  }

  @override
  String get deviceDeleteFailedGeneric =>
      'Het apparaat kon niet worden verwijderd. Controleer je verbinding en probeer het opnieuw.';

  @override
  String deviceDeleteQuestion(String deviceName) {
    return '$deviceName uit je synchronisatieaccount verwijderen? Het apparaat wordt afgemeld en moet opnieuw worden gekoppeld voordat het kan synchroniseren.';
  }

  @override
  String get documentAskClearLine => 'Deze regel loslaten';

  @override
  String get documentAskFailed =>
      'Dat is niet gelukt. Je woorden staan nog in het veld.';

  @override
  String get documentAskHint => 'Tik op een regel of vraag om een wijziging';

  @override
  String get documentAskLineHint => 'Wat moet hier anders?';

  @override
  String get documentChangeHide => 'Markeringen verbergen';

  @override
  String documentChangeRunning(String model) {
    return '$model is ermee bezig';
  }

  @override
  String get documentChangeSee => 'Wijziging bekijken';

  @override
  String get documentChangeTakenBack => 'Teruggedraaid';

  @override
  String get documentChangeUndoFailed =>
      'Het document is intussen gewijzigd. Ga terug via Versies.';

  @override
  String documentChatAbout(String title) {
    return 'Over $title';
  }

  @override
  String get documentChatAboutTask => 'Liever over de hele taak praten';

  @override
  String get documentChatOpen => 'Chat over dit document';

  @override
  String get documentChatOpenDocument => 'Openen';

  @override
  String documentChatWritten(String title) {
    return '“$title” is geschreven.';
  }

  @override
  String get documentDecide => 'Beslissen';

  @override
  String get documentDecideMessage => 'Laten we dit beslissen.';

  @override
  String get documentEditBold => 'Vet';

  @override
  String get documentEditDiscard => 'Weggooien';

  @override
  String get documentEditDiscardMessage =>
      'Wat je sinds het openen hebt getypt, gaat verloren. Het document blijft zoals het was.';

  @override
  String get documentEditDiscardTitle => 'Je wijzigingen weggooien?';

  @override
  String get documentEditDone => 'Klaar';

  @override
  String get documentEditHeading => 'Kop';

  @override
  String get documentEditList => 'Lijst';

  @override
  String documentHistoryAddedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Toegevoegd uit $_temp0';
  }

  @override
  String get documentHistoryClosed => 'Afgesloten';

  @override
  String documentHistoryConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zinnen bevestigd',
      one: '1 zin bevestigd',
    );
    return '$_temp0';
  }

  @override
  String get documentHistoryFirst => 'Eerste versie';

  @override
  String documentHistoryParagraphsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alinea\'s toegevoegd',
      one: '1 alinea toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alinea\'s verwijderd',
      one: '1 alinea verwijderd',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRewritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alinea\'s herschreven',
      one: '1 alinea herschreven',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryRenamed(String title) {
    return 'Hernoemd naar “$title”';
  }

  @override
  String documentHistoryRestored(int number) {
    return 'Terug naar v$number';
  }

  @override
  String get documentHistoryUnchanged => 'Geen wijzigingen';

  @override
  String get documentNewNeedHint =>
      'Zeg het in één zin: een brief, een specificatie, notulen.';

  @override
  String get documentNewNeedLabel => 'Wat heb je nodig?';

  @override
  String get documentOpenQuestion => 'Open vraag';

  @override
  String get documentProposalChooseModel => 'Kies een model';

  @override
  String get documentProposalChooseSkill => 'Kies een soort';

  @override
  String documentProposalDefaultValue(String value) {
    return '$value · standaard';
  }

  @override
  String get documentProposalDiscuss => 'Bespreken';

  @override
  String documentProposalDiscussMessage(String title) {
    return 'Laten we ‘$title’ doornemen voordat je het schrijft.';
  }

  @override
  String get documentProposalDismiss => 'Negeren';

  @override
  String get documentProposalDraftSaved =>
      'De tekst is al geschreven. Hij hoeft alleen nog bij de taak te worden opgeslagen, zonder nieuwe schrijfaanroep.';

  @override
  String get documentProposalFailed =>
      'Het document kon niet worden geschreven. Controleer hoe het wordt geschreven en probeer het opnieuw.';

  @override
  String documentProposalImageLabel(int number) {
    return 'Afbeelding $number';
  }

  @override
  String documentProposalImagesHint(int count) {
    return 'Afbeeldingen voor het model, tot $count';
  }

  @override
  String documentProposalOpenQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vragen staan nog open.',
      one: 'Eén vraag staat nog open.',
    );
    return '$_temp0';
  }

  @override
  String get documentProposalOutcomeUnknown =>
      'De laatste poging stopte voordat de tekst was opgeslagen. Opnieuw schrijven kan opnieuw geld kosten.';

  @override
  String get documentProposalSkillLabel => 'Soort document';

  @override
  String get documentProposalSourceCategoryKnowledge =>
      'De kennis van de categorie';

  @override
  String get documentProposalSourceLinkedTasks => 'De gekoppelde taken';

  @override
  String get documentProposalSourceProject => 'Het project van de taak';

  @override
  String get documentProposalSourcePullRequests =>
      'De pull requests van de taak';

  @override
  String get documentProposalSourcesAlways =>
      'Deze taak en haar logboek worden altijd gelezen.';

  @override
  String get documentProposalSourcesLabel => 'Wat wordt gelezen';

  @override
  String get documentProposalSuggested => 'Voorgesteld';

  @override
  String get documentProposalThinkingHint =>
      'Hogere niveaus denken langer na: betere antwoorden, maar trager en duurder.';

  @override
  String get documentProposalWrite => 'Schrijven';

  @override
  String get documentProposalWritten => 'Document geschreven';

  @override
  String get documentReviewAdded => 'Toegevoegd in deze versie';

  @override
  String get documentReviewAfter => 'Na';

  @override
  String get documentReviewAskForChanges => 'Om wijzigingen vragen';

  @override
  String get documentReviewBefore => 'Voor';

  @override
  String get documentReviewClose => 'Beoordeling sluiten';

  @override
  String documentReviewCounts(int added, int removed, int rewritten) {
    return '$added toegevoegd, $removed verwijderd, $rewritten herschreven';
  }

  @override
  String documentReviewNotInVersion(int number) {
    return 'Niet in v$number';
  }

  @override
  String get documentReviewOpen => 'Naast elkaar tonen';

  @override
  String get documentReviewRemoved => 'Verwijderd in deze versie';

  @override
  String get documentReviewRewritten => 'Herschreven in deze versie';

  @override
  String documentReviewUndo(int number) {
    return 'v$number herstellen';
  }

  @override
  String documentSkillCopyName(String name) {
    return '$name (kopie)';
  }

  @override
  String get documentSkillCreateTitle => 'Nieuwe schrijfvaardigheid';

  @override
  String get documentSkillCustomizedBadge => 'Aangepast';

  @override
  String get documentSkillDefaultCodingName => 'Specificatie';

  @override
  String get documentSkillDefaultCodingWhen =>
      'Wat er gebouwd moet worden, waarom, en hoe je ziet dat het klaar is. Voor een mens of een codeeragent zoals Claude Code of Codex.';

  @override
  String get documentSkillDefaultEmailName => 'Follow-upmail';

  @override
  String get documentSkillDefaultEmailWhen =>
      'Een e-mail na een vergadering, gesprek of levering, klaar om te versturen.';

  @override
  String get documentSkillDefaultGeneralName => 'Algemeen schrijven';

  @override
  String get documentSkillDefaultGeneralWhen =>
      'Als je erom vraagt: notities, plannen, uitleg en concepten.';

  @override
  String get documentSkillDefaultImageName => 'Afbeeldingsprompt';

  @override
  String get documentSkillDefaultImageWhen =>
      'Een prompt voor een AI-beeldgenerator, uit de taak en haar notities.';

  @override
  String get documentSkillDefaultMeetingName => 'Vergaderverslag';

  @override
  String get documentSkillDefaultMeetingWhen =>
      'Een samenvatting van een vergadering of gesprek: besluiten, open vragen en volgende stappen.';

  @override
  String get documentSkillDefaultOnePagerName => 'One-pager';

  @override
  String get documentSkillDefaultOnePagerWhen =>
      'Eén pagina die de taak uitlegt aan iemand die nieuw is.';

  @override
  String get documentSkillDefaultStatusName => 'Statusrapport';

  @override
  String get documentSkillDefaultStatusWhen =>
      'Waar de taak staat, voor iemand van buiten: voortgang, risico\'s en wat er volgt.';

  @override
  String documentSkillDeleteMessage(String name) {
    return '‘$name’ wordt verwijderd. Documenten die ermee geschreven zijn blijven zoals ze zijn.';
  }

  @override
  String get documentSkillEditTitle => 'Schrijfvaardigheid bewerken';

  @override
  String get documentSkillGroupBuiltIn => 'Ingebouwd';

  @override
  String get documentSkillGroupOwn => 'Jouw vaardigheden';

  @override
  String get documentSkillInstructionsHelper =>
      'Hoe het document geschreven wordt. Samenvatting en opmaak voegen we voor je toe.';

  @override
  String get documentSkillInstructionsLabel => 'Schrijfinstructies';

  @override
  String get documentSkillModelLabel => 'Schrijfmodel';

  @override
  String get documentSkillModelUnavailableBadge => 'Model niet beschikbaar';

  @override
  String get documentSkillNameLabel => 'Naam';

  @override
  String get documentSkillNameRequired => 'Geef de vaardigheid een naam.';

  @override
  String get documentSkillNotFound =>
      'Deze schrijfvaardigheid bestaat niet meer.';

  @override
  String get documentSkillProfileModelBadge => 'Topmodel van het profiel';

  @override
  String get documentSkillResetConfirm => 'Herstellen';

  @override
  String documentSkillResetMessage(String name) {
    return 'Je wijzigingen aan ‘$name’ gaan verloren. Documenten die ermee geschreven zijn blijven zoals ze zijn.';
  }

  @override
  String get documentSkillSyncNote =>
      'Schrijfvaardigheden synchroniseren met je AI-instellingen. Bewerken draait geen AI.';

  @override
  String get documentSkillWhenHelper =>
      'De agent leest dit om voor een verzoek een vaardigheid te kiezen.';

  @override
  String get documentSkillWhenLabel => 'Wanneer gebruiken';

  @override
  String get documentSkillWriteYourself => 'Zelf schrijven';

  @override
  String get documentVersionGoBack => 'Naar deze versie teruggaan';

  @override
  String documentVersionYouAsked(String text) {
    return 'Je vroeg: “$text”';
  }

  @override
  String documentVersionYouChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Je hebt $count alinea’s gewijzigd.',
      one: 'Je hebt 1 alinea gewijzigd.',
    );
    return '$_temp0';
  }

  @override
  String get documentVersionYouRenamed => 'Je hebt de titel gewijzigd.';

  @override
  String get documentWriterUnnamed => 'Het model';

  @override
  String get documentWritingHow => 'Hoe het wordt geschreven';

  @override
  String documentWritingReads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'leest deze taak en $count andere bronnen',
      one: 'leest deze taak en 1 andere bron',
      zero: 'leest deze taak',
    );
    return '$_temp0';
  }

  @override
  String documentWritingRunning(String model) {
    return '$model schrijft';
  }

  @override
  String documentWritingWriter(String model) {
    return '$model schrijft het';
  }

  @override
  String get doneButton => 'Klaar';

  @override
  String downloadSizeMegabytes(String megabytes) {
    return '$megabytes MB';
  }

  @override
  String get editLinkTypeFailedMessage =>
      'De relatie kon niet worden bijgewerkt. Probeer het opnieuw.';

  @override
  String get editMenuTitle => 'Bewerken';

  @override
  String get editorDiscardChanges => 'Wijzigingen verwerpen';

  @override
  String get editorInsertDivider => 'Schakel de scheidingstekens in';

  @override
  String get editorMoreFormatting => 'Meer opmaak';

  @override
  String get editorPlaceholder => 'Notities invoeren…';

  @override
  String get embeddingModelCheckFailed =>
      'Het model op dit apparaat kon niet worden gecontroleerd.';

  @override
  String get embeddingModelDescription =>
      'Zoeken op betekenis werkt op dit apparaat. Download het model één keer om het te gebruiken.';

  @override
  String get embeddingModelDownloadAction => 'Downloaden';

  @override
  String get embeddingModelDownloadFailed =>
      'De download is niet voltooid. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get embeddingModelDownloading => 'Bezig met downloaden';

  @override
  String embeddingModelDownloadSemantics(String model) {
    return '$model downloaden';
  }

  @override
  String get embeddingModelInstalled => 'Op dit apparaat';

  @override
  String get embeddingModelRetry => 'Opnieuw proberen';

  @override
  String get embeddingModelTerms => 'Gebruiksvoorwaarden van Gemma';

  @override
  String get embeddingSelectAll => 'Alles selecteren';

  @override
  String get embeddingUnselectAll => 'Alles deselecteren';

  @override
  String get enhancedPromptFormPreconfiguredPromptDescription =>
      'Kies uit kant-en-klare prompt templates';

  @override
  String get enterCategoryName => 'Categorienaam invoeren';

  @override
  String get entryActionBarAddLinkedTask =>
      'Taak toevoegen, gekoppeld aan dit item';

  @override
  String get entryActions => 'Acties';

  @override
  String get entryLabelsActionSubtitle =>
      'Labels toewijzen om dit item te organiseren';

  @override
  String get entryLabelsActionTitle => 'Labels';

  @override
  String get entryLabelsEditTooltip => 'Labels bewerken';

  @override
  String get entryLabelsHeaderTitle => 'Labels';

  @override
  String get entryLabelsNoLabels => 'Geen labels toegewezen';

  @override
  String get entryPlaceCredit =>
      'Plaatsnamen: GeoNames, CC BY 4.0\nGrenzen: Overture Maps, OpenStreetMap, ODbL';

  @override
  String get entryTypeLabelAiResponse => 'AI-respons';

  @override
  String get entryTypeLabelCheckIn => 'Check-in';

  @override
  String get entryTypeLabelChecklist => 'Checklist';

  @override
  String get entryTypeLabelChecklistItem => 'Te doen';

  @override
  String get entryTypeLabelDayPlan => 'Dagplan';

  @override
  String get entryTypeLabelDocument => 'Document';

  @override
  String get entryTypeLabelHabitCompletionEntry => 'Gewoonte';

  @override
  String get entryTypeLabelJournalAudio => 'Audio';

  @override
  String get entryTypeLabelJournalEntry => 'Tekst';

  @override
  String get entryTypeLabelJournalEvent => 'Gebeurtenis';

  @override
  String get entryTypeLabelJournalImage => 'Foto';

  @override
  String get entryTypeLabelJournalVideo => 'Video';

  @override
  String get entryTypeLabelListen => 'Muziek';

  @override
  String get entryTypeLabelMeasurementEntry => 'Gemeten';

  @override
  String get entryTypeLabelPerson => 'Persoon';

  @override
  String get entryTypeLabelPullRequest => 'Pull request';

  @override
  String get entryTypeLabelQuantitativeEntry => 'Gezondheid';

  @override
  String get entryTypeLabelSocialPost => 'Bericht op sociale media';

  @override
  String get entryTypeLabelSurveyEntry => 'Onderzoek';

  @override
  String get entryTypeLabelTask => 'Taak';

  @override
  String get entryTypeLabelWorkoutEntry => 'Workout';

  @override
  String get eventAgentAssignHint =>
      'Schrijft met ingebouwde AI een samenvatting op basis van de foto\'s en notities van de gebeurtenis.';

  @override
  String eventConsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die krijgt de naam, je notities, de plaats, wie erbij waren en $count foto’s.',
      one: 'Die krijgt de naam, je notities, de plaats, wie erbij waren en 1 foto.',
      zero: 'Die krijgt de naam, je notities, de plaats en wie erbij waren.',
    );
    return '$_temp0 Dat geldt ook voor spraaknotities, taken en al het andere dat je later toevoegt, en je andere agents kunnen het ook lezen. Met een cloudmodel gaat dat allemaal naar de aanbieder.';
  }

  @override
  String get eventConsentLater => 'Door een agent laten lezen';

  @override
  String get eventConsentNoBody => 'Niets hiervan gaat vanzelf naar een model.';

  @override
  String get eventConsentNoTitle => 'Geen agent bij deze gebeurtenis';

  @override
  String get eventConsentNotNow => 'Niet nu';

  @override
  String get eventConsentTitle => 'Mag een agent deze gebeurtenis lezen?';

  @override
  String get eventConsentYes => 'Ja, dat mag';

  @override
  String get eventNameLabel => 'Gebeurtenis:';

  @override
  String get eventReportAdd => 'Toevoegen';

  @override
  String get eventReportAdding => 'Verslag wordt aangepast…';

  @override
  String get eventReportChange => 'Wijzigen';

  @override
  String get eventReportChanged =>
      'Het verslag is intussen gewijzigd. Probeer het opnieuw.';

  @override
  String get eventReportClose => 'Verslag afsluiten';

  @override
  String eventReportClosedOn(String date) {
    return 'Afgesloten op $date';
  }

  @override
  String eventReportClosedOnChanged(String date) {
    return 'Afgesloten op $date, sindsdien gewijzigd';
  }

  @override
  String get eventReportCloseHint =>
      'Je zegt hiermee dat het verslag af is. Je kunt het later nog wijzigen: elke wijziging blijft in de geschiedenis, en je bevestigt het dan opnieuw.';

  @override
  String get eventReportConfirmClose => 'Bevestigen en afsluiten';

  @override
  String get eventReportConfirmedByYou => 'Jij hebt gezegd dat dit klopt.';

  @override
  String get eventReportDeleteMessage =>
      'Het verslag en de geschiedenis ervan worden op elk apparaat verwijderd. Je opnames blijven.';

  @override
  String get eventReportDeleteTitle => 'Dit verslag verwijderen?';

  @override
  String get eventReportDraft => 'Concept';

  @override
  String get eventReportEdit => 'Verslag bewerken';

  @override
  String get eventReportFailed => 'Dat lukte niet. Probeer het opnieuw.';

  @override
  String get eventReportFromEvent => 'De gebeurtenis zelf';

  @override
  String get eventReportGone => 'Dit verslag is verwijderd.';

  @override
  String get eventReportKeep => 'Behouden';

  @override
  String get eventReportNoModel =>
      'Er is geen AI-model ingesteld voor de categorie van deze gebeurtenis. Je kunt het zelf schrijven.';

  @override
  String get eventReportNoSource => 'Niets wat je hebt opgenomen zegt dit.';

  @override
  String get eventReportNothingNew => 'Er is niets nieuws om uit te schrijven.';

  @override
  String get eventReportNudge => 'Er is nog geen definitief verslag.';

  @override
  String get eventReportNudgeAction => 'Verslag schrijven';

  @override
  String get eventReportOffer =>
      'Hoe was het? Zeg het in één zin of in tien. Hoe meer je zegt, hoe langer het verslag.';

  @override
  String eventReportPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items staan hier nog niet in.',
      one: '1 item staat hier nog niet in.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportRemove => 'Verwijderen';

  @override
  String get eventReportSay => 'Zeg hoe het was';

  @override
  String get eventReportSayChange =>
      'Zeg wat er anders moet: korter, iets weg of iets erbij.';

  @override
  String get eventReportSentenceTitle => 'Waar dit vandaan komt';

  @override
  String get eventReportShowClosed => 'Lees de afgesloten versie';

  @override
  String get eventReportSourceGone => 'Bestaat niet meer';

  @override
  String get eventReportTapSentence =>
      'Tik op een zin om te zien waar die vandaan komt.';

  @override
  String get eventReportTitle => 'Verslag';

  @override
  String eventReportToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zinnen om na te kijken',
      one: '1 zin om na te kijken',
    );
    return '$_temp0';
  }

  @override
  String eventReportUnsourced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count zinnen komen niet uit iets wat je hebt opgenomen. Tik op een zin om die te behouden, te wijzigen of te verwijderen.',
      one: '1 zin komt niet uit iets wat je hebt opgenomen. Tik erop om die te behouden, te wijzigen of te verwijderen.',
    );
    return '$_temp0';
  }

  @override
  String eventReportWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count privé-items blijven erbuiten, omdat het verslag niet privé is.',
      one: '1 privé-item blijft erbuiten, omdat het verslag niet privé is.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportWrite => 'Gebruik wat ik het laatst zei';

  @override
  String get eventReportWriteByHand => 'Zelf schrijven';

  @override
  String get eventReportWriting => 'Het verslag wordt geschreven…';

  @override
  String get eventsAddCoverPhoto => 'Hoesfoto toevoegen';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'De categorie van dit evenement heeft geen AI-profiel dat foto\'s automatisch analyseert of spraakmemo\'s transcribeert, dus de foto\'s en spraakmemo\'s worden niet vanzelf verwerkt.';

  @override
  String get eventsAutomaticInferenceOff =>
      'Automatische inferentie staat uit voor de categorie van dit evenement, dus de foto\'s worden niet vanzelf geanalyseerd en de spraakmemo\'s niet vanzelf getranscribeerd.';

  @override
  String eventsCancelledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count geannuleerd',
    );
    return '$_temp0';
  }

  @override
  String get eventsChangeCover => 'Omslag wijzigen';

  @override
  String get eventsDeleteEvent => 'Gebeurtenis verwijderen';

  @override
  String get eventsEditTitleLabel => 'Titel van de gebeurtenis bewerken';

  @override
  String get eventsEmptyTitle => 'Nog geen gebeurtenissen';

  @override
  String get eventsFilterAllExceptCancelled => 'Alle behalve geannuleerde';

  @override
  String get eventsFilterToComplete => 'Nog te voltooien';

  @override
  String get eventsFilterTooltip => 'Gebeurtenissen filteren';

  @override
  String get eventsFilterWithoutFinalReport => 'Zonder definitief verslag';

  @override
  String eventsFromPostAdded(String title) {
    return 'Toegevoegd aan $title';
  }

  @override
  String get eventsFromPostAddFailed =>
      'Het bericht kon niet worden toegevoegd';

  @override
  String get eventsFromPostAllow => 'Toegang geven';

  @override
  String get eventsFromPostChooseMore => 'Meer kiezen';

  @override
  String eventsFromPostChosen(int count) {
    return '$count gekozen';
  }

  @override
  String get eventsFromPostFailed =>
      'De gebeurtenis kon niet worden opgeslagen';

  @override
  String eventsFromPostMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto’s konden niet worden toegevoegd',
      one: '1 foto kon niet worden toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostNoAccess => 'Lotti mag je foto’s niet zien.';

  @override
  String get eventsFromPostNoPhotos => 'Geen foto’s van deze dagen.';

  @override
  String eventsFromPostOnly(String place) {
    return 'Alleen $place';
  }

  @override
  String get eventsFromPostPhotos => 'Foto’s van toen';

  @override
  String eventsFromPostSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gebeurtenis opslaan met $count foto’s',
      one: 'Gebeurtenis opslaan met 1 foto',
      zero: 'Gebeurtenis opslaan',
    );
    return '$_temp0';
  }

  @override
  String eventsFromPostSaving(int number, int total) {
    return 'Foto $number van $total toevoegen';
  }

  @override
  String get eventsFromPostSayMore => 'Vertel meer';

  @override
  String get eventsFromPostSomeAccess =>
      'Lotti ziet alleen de foto’s die je hebt toegestaan.';

  @override
  String get eventsFromPostTell => 'Vertel hoe het was';

  @override
  String get eventsFromPostThatDay => 'Die dag';

  @override
  String get eventsFromPostThreeDays => '± 3 dagen';

  @override
  String get eventsFromPostWeek => '± 1 week';

  @override
  String get eventShareAddCaption => 'Beschrijving toevoegen';

  @override
  String eventShareAddPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto’s toevoegen',
      one: '1 foto toevoegen',
    );
    return '$_temp0';
  }

  @override
  String eventShareAddTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teksten toevoegen',
      one: '1 tekst toevoegen',
    );
    return '$_temp0';
  }

  @override
  String get eventShareAfterEvent => 'Vastgelegd na de gebeurtenis';

  @override
  String get eventShareAll => 'Alle';

  @override
  String get eventShareChangeSpot => 'Plek wijzigen';

  @override
  String get eventShareChooseSpot => 'Kies de plek';

  @override
  String get eventShareCredit => 'Gemaakt met Lotti';

  @override
  String get eventShareCrop => 'Bijsnijden';

  @override
  String eventShareCropTo(String spot) {
    return 'Bijsnijden: $spot';
  }

  @override
  String get eventShareFrameBlurred =>
      'De foto is niet scherp genoeg om dichterbij te gaan.';

  @override
  String get eventShareFrameLarger => 'Groter';

  @override
  String get eventShareFramePhoto => 'Inzoomen of bijsnijden';

  @override
  String get eventShareFrameSmaller => 'Kleiner';

  @override
  String get eventShareFrameTitle => 'Wat moet er te zien zijn?';

  @override
  String eventShareGets(Object provider) {
    return '$provider krijgt je woorden, namen van stops en tijden. Geen foto\'s.';
  }

  @override
  String get eventShareHideMap => 'Kaart verbergen';

  @override
  String get eventShareHidePeople => 'Niet zeggen wie erbij was';

  @override
  String get eventShareHideReport => 'Je verslag verbergen';

  @override
  String eventShareMoveBefore(String stop, String other) {
    return '$stop vóór $other zetten';
  }

  @override
  String eventShareMoveFirst(Object stop) {
    return '$stop aan het begin zetten';
  }

  @override
  String eventShareMoveLast(String stop) {
    return '$stop aan het eind zetten';
  }

  @override
  String get eventShareNameStop => 'Geef deze stop een naam';

  @override
  String eventShareNameStopAt(String time) {
    return 'Naam van de stop om $time';
  }

  @override
  String get eventShareNoConnection => 'Heeft een verbinding nodig';

  @override
  String get eventShareNone => 'Geen';

  @override
  String get eventShareNotWritten => 'Gezegd of geïmporteerd';

  @override
  String eventSharePageNumber(int page, int pages) {
    return 'Pagina $page van $pages';
  }

  @override
  String eventSharePageOf(int page, int pages) {
    return '$page van $pages';
  }

  @override
  String eventSharePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagina’s',
      one: '1 pagina',
    );
    return '$_temp0';
  }

  @override
  String get eventSharePause => 'Pauze';

  @override
  String get eventSharePdf => 'PDF';

  @override
  String get eventSharePlay => 'Afspelen';

  @override
  String get eventSharePreview => 'Voorbeeld';

  @override
  String eventShareProposal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wijzigingen',
      one: '1 wijziging',
    );
    return '$_temp0';
  }

  @override
  String get eventShareRemoveCaption => 'Beschrijving weghalen';

  @override
  String eventShareRemovePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto’s weghalen',
      one: '1 foto weghalen',
    );
    return '$_temp0';
  }

  @override
  String eventShareRemoveTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teksten weghalen',
      one: '1 tekst weghalen',
    );
    return '$_temp0';
  }

  @override
  String get eventShareReport => 'Jouw verslag';

  @override
  String get eventShareSave => 'Opslaan…';

  @override
  String eventShareSaved(String name) {
    return 'Opgeslagen: $name';
  }

  @override
  String get eventShareSayHint => 'Wat moet er anders?';

  @override
  String get eventShareSayNoModel =>
      'Stel een AI-model in voor de categorie van deze gebeurtenis om te zeggen wat er anders moet.';

  @override
  String get eventShareSayNothing =>
      'Daar kwam geen wijziging uit. Zeg het anders.';

  @override
  String get eventShareShare => 'Delen…';

  @override
  String get eventShareShowMap => 'Kaart tonen';

  @override
  String get eventShareShowPeople => 'Zeggen wie erbij was';

  @override
  String get eventShareShowReport => 'Je verslag tonen';

  @override
  String eventShareSlideNumber(int page, int pages) {
    return 'Beeld $page van $pages';
  }

  @override
  String get eventShareStory => 'Story';

  @override
  String get eventShareThinking => 'Even nadenken…';

  @override
  String get eventShareTitle => 'Samenvatting delen';

  @override
  String get eventShareWhichPhoto => 'Welke foto?';

  @override
  String get eventShareWholePhoto => 'De hele foto tonen';

  @override
  String eventShareWith(String people) {
    return 'met $people';
  }

  @override
  String get eventShareZoomIn => 'Inzoomen';

  @override
  String eventShareZoomInOn(String spot) {
    return 'Inzoomen: $spot';
  }

  @override
  String eventsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Over $days dagen',
      one: 'Morgen',
      zero: 'Vandaag',
    );
    return '$_temp0';
  }

  @override
  String get eventsIntensityClear => 'Duidelijk';

  @override
  String get eventsIntensityDeep => 'Diep';

  @override
  String get eventsIntensityLight => 'Licht';

  @override
  String get eventsIntensityQuestion => 'Hoe sterk voelde je het?';

  @override
  String get eventsLanguageLabel => 'Taal';

  @override
  String eventsMetricPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String eventsMetricTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken',
      one: '1 taak',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewEvent => 'Nieuwe gebeurtenis';

  @override
  String get eventsNoResults => 'Geen overeenkomende gebeurtenissen';

  @override
  String get eventsNoveltyDifferent => 'Net even anders';

  @override
  String get eventsNoveltyFirstTime => 'Eerste keer';

  @override
  String get eventsNoveltyQuestion => 'Hoe nieuw was het?';

  @override
  String get eventsNoveltyRoutine => 'Routine';

  @override
  String get eventsPageTitle => 'Gebeurtenissen';

  @override
  String get eventsPeopleAdd => 'Mensen toevoegen';

  @override
  String get eventsPeopleEdit => 'Mensen bewerken';

  @override
  String get eventsPeoplePickerTitle => 'Wie waren erbij?';

  @override
  String get eventsPeopleSaveFailed => 'Kon niet bijwerken wie erbij waren.';

  @override
  String get eventsPeopleSection => 'Mensen';

  @override
  String get eventsPhotoAnalysisOpen => 'Analyse van de foto openen';

  @override
  String get eventsPhotoAnalysisOpenEntry => 'Foto openen';

  @override
  String get eventsPhotoAnalysisTitle => 'Wat de foto laat zien';

  @override
  String eventsPhotoPosition(int index, int count) {
    return 'Foto $index van $count';
  }

  @override
  String get eventsPhotosSection => 'Foto\'s';

  @override
  String get eventsPhotoTilesTooltip => 'Fototegels';

  @override
  String get eventsPlacesNoneDuringEvent =>
      'Er is geen plaats vastgelegd tussen het begin en einde van de gebeurtenis.';

  @override
  String get eventsPlacesSection => 'Plaatsen';

  @override
  String get eventsPlacesShowAll => 'Alle gekoppelde items tonen';

  @override
  String get eventsProjectAdd => 'Aan project toevoegen';

  @override
  String get eventsProjectEdit => 'Project wijzigen';

  @override
  String get eventsProjectSaveFailed =>
      'Kon het project van deze gebeurtenis niet wijzigen.';

  @override
  String eventsRatingStarLabel(int starIndex, int totalStars) {
    return 'Geef $starIndex van $totalStars sterren';
  }

  @override
  String get eventsRecapAwaitingContent =>
      'Voeg een foto of notitie toe en de samenvatting verschijnt hier.';

  @override
  String get eventsRecapUnavailable => 'Kon de samenvatting niet laden.';

  @override
  String get eventsSearchHint => 'Gebeurtenissen zoeken';

  @override
  String get eventsSectionUpcoming => 'Binnenkort';

  @override
  String get eventsStatusCancelled => 'Geannuleerd';

  @override
  String get eventsStatusCompleted => 'Voltooid';

  @override
  String get eventsStatusMissed => 'Gemiste';

  @override
  String get eventsStatusOngoing => 'Lopende';

  @override
  String get eventsStatusPickerTitle => 'Status';

  @override
  String get eventsStatusPlanned => 'Gepland';

  @override
  String get eventsStatusPostponed => 'Uitgesteld';

  @override
  String get eventsStatusRescheduled => 'Herschikt';

  @override
  String get eventsStatusTentative => 'Voorlopig';

  @override
  String get eventsSummaryTitle => 'Samenvatting';

  @override
  String get eventsTasksSection => 'Taken';

  @override
  String get eventsTimelineEmpty =>
      'Foto\'s, notities of een spraakmemo toevoegen';

  @override
  String get eventsTimelineNote => 'Notitie';

  @override
  String get eventsTimelinePhoto => 'Foto';

  @override
  String get eventsTimelineSection => 'Tijdslijn';

  @override
  String get eventsTimelineTimeRecording => 'Tijdregistratie';

  @override
  String get eventsTitleHint => 'Titel van de gebeurtenis';

  @override
  String get eventsVoiceNote => 'Stemnotitie';

  @override
  String get favoriteLabel => 'Favoriet';

  @override
  String get fileMenuNewEllipsis => 'Nieuw...';

  @override
  String get fileMenuNewEntry => 'Nieuwe invoer';

  @override
  String get fileMenuNewScreenshot => 'Schermafdruk';

  @override
  String get fileMenuNewTask => 'Taak';

  @override
  String get fileMenuTitle => 'Bestand';

  @override
  String get filterSelectionNoMatches => 'Geen overeenkomsten';

  @override
  String get frontChatActionFailed =>
      'Dat is niet gelukt. Probeer het opnieuw.';

  @override
  String frontChatArchivedRow(int count) {
    return 'Gearchiveerde chats · $count';
  }

  @override
  String get frontChatArchivedToast => 'Chat gearchiveerd.';

  @override
  String frontChatCategoryChip(String name) {
    return 'Categorie van deze chat: $name';
  }

  @override
  String get frontChatCategoryEverything => 'Alles';

  @override
  String get frontChatCategorySheetBody =>
      'Vanaf nu putten de antwoorden in deze chat alleen uit deze categorie.';

  @override
  String get frontChatCategorySheetMention =>
      'Typ je @ in een bericht, dan beperk je alleen die ene vraag.';

  @override
  String get frontChatCategorySheetTitle => 'Chat in een categorie';

  @override
  String get frontChatCompanionShow => 'Metgezel tonen';

  @override
  String get frontChatDeleteExplanation =>
      'Deze chat verwijderen? Zijn berichten worden op al je apparaten verborgen, niet gewist. Wat je uit deze chat hebt opgeslagen, blijft waar het is.';

  @override
  String get frontChatDraftNext => 'Volgend concept';

  @override
  String frontChatDraftPage(int page, int count) {
    return '$page/$count';
  }

  @override
  String frontChatDraftPageLabel(int page, int count) {
    return 'Concept $page van $count';
  }

  @override
  String get frontChatDraftPrevious => 'Vorig concept';

  @override
  String get frontChatDrawerClose => 'Chats sluiten';

  @override
  String get frontChatEmpty =>
      'Vraag naar een taak, een doel, een project of een persoon, of vertel wat er gebeurd is. De juiste agent antwoordt, en er wordt niets opgeborgen tot je tikt.';

  @override
  String get frontChatFailedAuthentication =>
      'Je AI-provider heeft de API-sleutel geweigerd. Controleer hem in Instellingen.';

  @override
  String get frontChatFailedNetwork =>
      'Je AI-provider is niet bereikbaar. Controleer je verbinding en probeer het dan opnieuw.';

  @override
  String get frontChatFailedNoAnswer =>
      'De metgezel heeft geen antwoord afgemaakt. Probeer het opnieuw of zeg het anders.';

  @override
  String get frontChatFailedNoModel =>
      'Er is geen AI-model ingesteld voor de metgezel. Kies er een in Instellingen.';

  @override
  String get frontChatFailedProvider =>
      'Je AI-provider antwoordde met een fout. Probeer het zo opnieuw.';

  @override
  String get frontChatFailedRateLimit =>
      'Je AI-provider beperkt nu het aantal verzoeken. Wacht even en probeer het dan opnieuw.';

  @override
  String get frontChatFailedTimeout =>
      'Je AI-provider deed te lang over het antwoord. Probeer het opnieuw.';

  @override
  String frontChatInboxChip(int count) {
    return 'Inbox $count';
  }

  @override
  String get frontChatInboxEmpty => 'Er wacht niets op je.';

  @override
  String get frontChatInboxTitle => 'Inbox';

  @override
  String get frontChatMessageActions => 'Berichtacties';

  @override
  String get frontChatMessageBusy => 'Wordt nog aan gewerkt';

  @override
  String get frontChatMessageBusyHint =>
      'Stop eerst de metgezel om het te bewerken.';

  @override
  String get frontChatMessageCopied => 'Bericht gekopieerd';

  @override
  String get frontChatMessageCopy => 'Kopiëren';

  @override
  String get frontChatMessageEdit => 'Bewerken';

  @override
  String frontChatMessageSentAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get frontChatMessageStopped => 'Gestopt';

  @override
  String get frontChatNoChats =>
      'Nog geen chats. Stel een vraag om er een te beginnen.';

  @override
  String get frontChatNoMatchingChats => 'Geen chattitel komt overeen.';

  @override
  String get frontChatOlder => 'Ouder';

  @override
  String get frontChatOpen => 'Vraag het de metgezel';

  @override
  String get frontChatPlaceholder => 'Vraag wat je wilt…';

  @override
  String frontChatPlaceholderScoped(String category) {
    return 'Vraag iets over $category…';
  }

  @override
  String get frontChatPrevious7Days => 'Afgelopen 7 dagen';

  @override
  String frontChatProfileChanged(String profile) {
    return 'De metgezel gebruikt nu $profile';
  }

  @override
  String get frontChatProfileFollowsDefault =>
      'De metgezel volgt nu het standaardprofiel uit Instellingen';

  @override
  String get frontChatProfileMenuItem => 'AI-profiel';

  @override
  String get frontChatProfileUseDefault => 'Standaard uit Instellingen';

  @override
  String get frontChatReplayAnswer => 'Zeg het nog eens';

  @override
  String get frontChatResponding => 'Zoekt wie het weet…';

  @override
  String get frontChatRowMenuHint => 'Chatacties';

  @override
  String get frontChatSearchChats => 'Chats doorzoeken';

  @override
  String get frontChatSpokenAnswers => 'Gesproken antwoorden';

  @override
  String get frontChatStarterDueToday => 'Wat moet vandaag af?';

  @override
  String get frontChatStarterOverdue => 'Wat is over tijd?';

  @override
  String get frontChatStarterThisWeek => 'Waar heb ik deze week aan gewerkt?';

  @override
  String get frontChatTitle => 'Metgezel';

  @override
  String get frontChatYesterday => 'Gisteren';

  @override
  String frontDayPlanMore(int count) {
    return 'Nog $count';
  }

  @override
  String get frontDoorActionFailed => 'Dat is niet gelukt.';

  @override
  String get frontDoorAnswerHidden =>
      'Verborgen: het steunt op iets wat je niet meer kunt zien.';

  @override
  String frontDoorAttribution(String owner) {
    return 'Van $owner';
  }

  @override
  String frontDoorAwaitingReply(String owner) {
    return '$owner antwoordt nog…';
  }

  @override
  String get frontDoorChangeDay => 'Vandaag aanpassen';

  @override
  String get frontDoorCoverRequested => 'omslag aangevraagd';

  @override
  String get frontDoorDayPlanned => 'Plan van vandaag aangepast';

  @override
  String get frontDoorDayProposal => 'Het plan van vandaag aanpassen?';

  @override
  String get frontDoorDeclined => 'Niet opgeborgen';

  @override
  String get frontDoorEventCreated => 'Omgezet in een gebeurtenis';

  @override
  String frontDoorFailed(String owner) {
    return 'Het vragen aan $owner is mislukt.';
  }

  @override
  String get frontDoorFile => 'Opbergen';

  @override
  String frontDoorFiledUnder(String owner) {
    return 'Opgeborgen onder $owner';
  }

  @override
  String get frontDoorFromJournal => 'Uit je dagboek';

  @override
  String get frontDoorInbox => 'Waar moet dit heen?';

  @override
  String get frontDoorInboxInstead => 'Waar moet dit dan heen?';

  @override
  String get frontDoorIncomplete => 'mogelijk onvolledig';

  @override
  String frontDoorInferenceUnavailable(String owner) {
    return '$owner heeft geen werkende AI-instelling.';
  }

  @override
  String get frontDoorJournalUnavailable =>
      'Geen AI-instelling kan antwoorden vanuit je dagboek.';

  @override
  String get frontDoorKindGoal => 'het doel';

  @override
  String get frontDoorKindOther => 'dit';

  @override
  String get frontDoorKindPerson => 'de persoon';

  @override
  String get frontDoorKindProject => 'het project';

  @override
  String get frontDoorKindTask => 'de taak';

  @override
  String get frontDoorLeaveIt => 'Laat maar, er wordt niets gemaakt';

  @override
  String get frontDoorLeft => 'Hier in het gesprek gelaten';

  @override
  String get frontDoorMakeEvent => 'Maak er een gebeurtenis van';

  @override
  String get frontDoorMakeEventHint =>
      'Een voorlopige gebeurtenis met je woorden als titel';

  @override
  String get frontDoorMakePrompt => 'Taak met een specificatie';

  @override
  String get frontDoorMakePromptHint =>
      'Een taak en een specificatie uit je woorden';

  @override
  String get frontDoorMakeTask => 'Maak er een taak van';

  @override
  String get frontDoorMakeTaskHint =>
      'Een taak uit je woorden, na een paar keuzes';

  @override
  String get frontDoorNewProject => 'Nieuw project…';

  @override
  String get frontDoorNewProjectHint =>
      'Opent een nieuw project met je woorden';

  @override
  String frontDoorNoAgent(String owner) {
    return '$owner heeft nog geen agent om het aan te vragen.';
  }

  @override
  String get frontDoorNoDoor => 'Hier is nog geen plek voor.';

  @override
  String get frontDoorNotThis => 'Ergens anders';

  @override
  String get frontDoorOpen => 'Openen';

  @override
  String get frontDoorProjectCreated => 'Omgezet in een project';

  @override
  String get frontDoorPromptRequested => 'specificatie aangevraagd';

  @override
  String frontDoorProposal(String owner) {
    return 'Opbergen onder $owner?';
  }

  @override
  String get frontDoorSavedAsNote => 'Opgeslagen als notitie';

  @override
  String get frontDoorSaveNote => 'Opslaan als notitie';

  @override
  String get frontDoorSaveNoteHint => 'Bewaart je woorden zoals ze zijn';

  @override
  String get frontDoorSearchingJournal => 'Doorzoekt je dagboek…';

  @override
  String get frontDoorSources => 'Bronnen';

  @override
  String get frontDoorStartGoal => 'Doel starten…';

  @override
  String get frontDoorStartGoalHint => 'Opent de doelwizard met je woorden';

  @override
  String get frontDoorSuggested => 'Voorgesteld';

  @override
  String get frontDoorSummaryBased => 'uit samenvattingen';

  @override
  String get frontDoorTaskCreated => 'Omgezet in een taak';

  @override
  String get frontDoorTryAgain => 'Opnieuw proberen';

  @override
  String get frontDoorUndo => 'Ongedaan maken';

  @override
  String frontDoorUnfiled(String owner) {
    return 'Uit $owner gehaald. Opnieuw opbergen?';
  }

  @override
  String frontDoorWalking(String owner) {
    return 'Vraagt $owner…';
  }

  @override
  String frontDueSectionOverdueAndThrough(String date) {
    return 'Te late taken en taken tot en met $date';
  }

  @override
  String get frontDueSectionOverdueAndToday =>
      'Te late taken en taken voor vandaag';

  @override
  String frontDueSectionThrough(String date) {
    return 'Vervalt uiterlijk $date';
  }

  @override
  String get frontLoggedTimeExpand => 'Grafiek vergroten';

  @override
  String get frontPreviewCoverDrawing => 'Omslag wordt getekend…';

  @override
  String get frontPreviewCoverFailed => 'De omslag kon niet worden getekend';

  @override
  String get frontPreviewPromptFailed =>
      'De specificatie kon niet worden geschreven';

  @override
  String get frontPreviewPromptToReview =>
      'Specificatie wacht op je controle bij de taak';

  @override
  String get frontPreviewPromptWriting => 'Specificatie wordt geschreven…';

  @override
  String get frontPullRequestsLinesAdded => 'Toegevoegde regels';

  @override
  String get frontPullRequestsLinesDeleted => 'Verwijderde regels';

  @override
  String get frontTaskActions => 'Taakacties';

  @override
  String get frontTaskChangeStatus => 'Status wijzigen…';

  @override
  String get frontTaskCreatedSpoken =>
      'Zo, lieverd, ik heb die taak aangemaakt.';

  @override
  String get frontTaskMoveToProject => 'Naar project verplaatsen…';

  @override
  String get frontTaskReschedule => 'Vervaldatum wijzigen…';

  @override
  String get frontTaskSetupAsk => 'Dit heb ik gehoord. Wil je iets aanpassen?';

  @override
  String get frontTaskSetupAskPlain =>
      'Wil je iets instellen voordat ik hem aanmaak?';

  @override
  String get frontTaskSetupCover => 'Omslag';

  @override
  String get frontTaskSetupCoverGenerate => 'Omslag genereren';

  @override
  String get frontTaskSetupCreate => 'Taak aanmaken';

  @override
  String get frontTaskSetupNoCover => 'Geen omslag';

  @override
  String get frontTaskSetupPickDate => 'Kies een datum…';

  @override
  String get frontTaskSetupToday => 'Vandaag';

  @override
  String get frontTaskSetupTomorrow => 'Morgen';

  @override
  String get geminiThinkingModeHighDescription =>
      'De diepste redenering; kan latency en kosten verhogen.';

  @override
  String get geminiThinkingModeHighLabel => 'Hoog';

  @override
  String get geminiThinkingModeLowDescription =>
      'Lage redenatie voor snelle dagelijkse prompts.';

  @override
  String get geminiThinkingModeLowLabel => 'Laag';

  @override
  String get geminiThinkingModeMediumDescription =>
      'Evenwichtige redenering voor meer zorgvuldige antwoorden.';

  @override
  String get geminiThinkingModeMediumLabel => 'Middel';

  @override
  String get geminiThinkingModeMinimalDescription =>
      'Snelste instelling; Tweelingen kunnen nog kort denken op complexe aanwijzingen.';

  @override
  String get geminiThinkingModeMinimalLabel => 'Minimaal';

  @override
  String get generateCoverArt => 'Omslagkunst genereren';

  @override
  String get generateCoverArtSubtitle =>
      'Afbeelding aanmaken van spraakbeschrijving';

  @override
  String githubAlsoLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ook aan $count andere taken gekoppeld',
      one: 'Ook aan een andere taak gekoppeld',
    );
    return '$_temp0';
  }

  @override
  String githubAlsoLinkedTo(String title) {
    return 'Ook aan ‘$title’ gekoppeld';
  }

  @override
  String get githubChangeOwed =>
      'Op dit apparaat opgeslagen. Het kon nog niet naar je andere apparaten worden gestuurd; Lotti probeert het opnieuw bij de volgende start.';

  @override
  String get githubCheckOtherDevices => 'Mijn andere apparaten controleren';

  @override
  String githubChecksFailing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count checks mislukt',
      one: '1 check mislukt',
    );
    return '$_temp0';
  }

  @override
  String get githubChecksHidden =>
      'CI is mogelijk onvolledig: het token kan geen checks lezen';

  @override
  String get githubChecksPassing => 'Checks geslaagd';

  @override
  String githubChecksProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed van $total checks voltooid',
      one: '$completed van 1 check voltooid',
    );
    return '$_temp0';
  }

  @override
  String get githubConnectButton => 'Verbinden';

  @override
  String githubConnectedAs(String login) {
    return 'Verbonden als @$login';
  }

  @override
  String githubConnectedToast(String login) {
    return 'Verbonden met GitHub als @$login';
  }

  @override
  String get githubConnectSaveFailed =>
      'GitHub heeft het geaccepteerd, maar Lotti kon het niet in de sleutelhanger opslaan. Probeer het opnieuw.';

  @override
  String get githubConnectSaveFailedTitle => 'Token niet opgeslagen';

  @override
  String get githubCreateTokenButton => 'Token aanmaken op GitHub';

  @override
  String get githubCreateTokenOpenFailed =>
      'Maak het token aan op github.com onder Settings → Developer settings → Personal access tokens.';

  @override
  String get githubCreateTokenOpenFailedTitle => 'Je browser ging niet open';

  @override
  String get githubDescriptionHeading => 'Beschrijving';

  @override
  String get githubDisconnectButton => 'Verbinding verbreken';

  @override
  String get githubDisconnectedToast => 'Verbinding met GitHub verbroken';

  @override
  String get githubDisconnectFailed =>
      'Dit apparaat kon het token niet verwijderen. Probeer het opnieuw.';

  @override
  String get githubDisconnectFailedTitle => 'Token niet verwijderd';

  @override
  String get githubFailureForbidden =>
      'Het token mag dit niet lezen. Controleer de rechten ervan.';

  @override
  String get githubFailureInvalidResponse =>
      'GitHub stuurde een antwoord dat Lotti niet kon lezen.';

  @override
  String get githubFailureNotFound =>
      'Niet gevonden, of je token kan deze repository niet zien.';

  @override
  String get githubFailureNoToken =>
      'Voeg eerst je GitHub-token toe via Instellingen → Geavanceerde instellingen → GitHub.';

  @override
  String get githubFailureOffline =>
      'GitHub is niet bereikbaar. Controleer je verbinding.';

  @override
  String githubFailureRateLimited(String time) {
    return 'De limiet van GitHub is bereikt. Lotti vraagt het na $time opnieuw.';
  }

  @override
  String get githubFailureRateLimitedLater =>
      'De limiet van GitHub is bereikt. Probeer het later opnieuw.';

  @override
  String get githubFailureServer =>
      'GitHub had een probleem. Probeer het later opnieuw.';

  @override
  String get githubFailureUnauthorized =>
      'GitHub heeft het token geweigerd. Het is misschien verlopen of ingetrokken.';

  @override
  String get githubImageActions => 'Afbeeldingsacties';

  @override
  String get githubImageAdded => 'Afbeelding toegevoegd aan de taak';

  @override
  String get githubImageAddFailed =>
      'De afbeelding kon niet aan de taak worden toegevoegd.';

  @override
  String get githubImageAddToTask => 'Toevoegen aan taak';

  @override
  String githubImageLoading(String host) {
    return 'Afbeelding van $host wordt geladen';
  }

  @override
  String githubImageUnavailable(String host) {
    return 'Afbeelding van $host kon niet worden geladen';
  }

  @override
  String get githubImageViewFullSize => 'Op volledige grootte bekijken';

  @override
  String get githubLinkAlreadyLinked =>
      'Deze pull request is al aan deze taak gekoppeld.';

  @override
  String get githubLinkButton => 'Koppelen';

  @override
  String githubLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Deze pull request is al aan $count andere taken gekoppeld. Ook aan deze taak koppelen?',
      one: 'Deze pull request is al aan een andere taak gekoppeld. Ook aan deze taak koppelen?',
    );
    return '$_temp0';
  }

  @override
  String githubLinkedElsewhereNamed(String title) {
    return 'Deze pull request is al aan ‘$title’ gekoppeld. Ook aan deze taak koppelen?';
  }

  @override
  String get githubLinkElsewhereDecline => 'Niet koppelen';

  @override
  String get githubLinkHereToo => 'Ook hier koppelen';

  @override
  String get githubLinkNotAPullRequest => 'Dat is geen pull request.';

  @override
  String get githubLinkNotGitHub => 'Dat is geen link naar github.com.';

  @override
  String get githubLinkNotStored =>
      'De koppeling kon niet worden opgeslagen. Probeer het opnieuw.';

  @override
  String get githubLinkPullRequestTitle => 'Pull request koppelen';

  @override
  String get githubLinkUrlHint => 'https://github.com/eigenaar/repo/pull/123';

  @override
  String get githubLinkUrlLabel => 'URL of eigenaar/repo#123';

  @override
  String get githubMergeBehind => 'Achter op de basisbranch';

  @override
  String get githubMergeBlocked => 'Geblokkeerd door branchregels';

  @override
  String get githubMergeConflicts => 'Mergeconflicten';

  @override
  String get githubNoDescription =>
      'Deze pull request heeft geen beschrijving.';

  @override
  String get githubNoSummaryYet => 'Nog niet samengevat.';

  @override
  String get githubNoTokenFromOtherDevices =>
      'Er is nog geen token van je andere apparaten binnengekomen. Gebruik op een apparaat dat er een heeft ‘Naar mijn andere apparaten sturen’.';

  @override
  String get githubNotRefreshed => 'Vernieuwen mislukt';

  @override
  String get githubNotRefreshedYet => 'Nog niet vernieuwd';

  @override
  String get githubOpenOnGitHub => 'Openen op GitHub';

  @override
  String githubPickerEmpty(String repository) {
    return 'Er is geen open pull request in $repository meer om te koppelen.';
  }

  @override
  String get githubPickerLinking => 'Pull request wordt gekoppeld';

  @override
  String get githubPickerLoading => 'Open pull requests worden geladen';

  @override
  String get githubPickerNoRepository =>
      'Wijs de categorie van deze taak een GitHub-repository toe om uit de open pull requests te kiezen.';

  @override
  String githubPickerOpenIn(String repository) {
    return 'Of kies er een uit $repository';
  }

  @override
  String get githubPullRequestActions => 'Acties voor de pull request';

  @override
  String githubPullRequestSize(int additions, int deletions) {
    return '$additions regels toegevoegd, $deletions verwijderd';
  }

  @override
  String get githubPullRequestsTitle => 'Pull requests';

  @override
  String get githubRefreshingPullRequest => 'Pull request wordt vernieuwd';

  @override
  String get githubRefreshPullRequest => 'Pull request vernieuwen';

  @override
  String get githubRepositoryHelper =>
      'eigenaar/repo, of de link van de repository op github.com';

  @override
  String get githubRepositoryHint => 'eigenaar/repo';

  @override
  String get githubRepositoryInvalid =>
      'Geen GitHub-repository. Schrijf eigenaar/repo.';

  @override
  String get githubRepositoryLabel => 'Repository';

  @override
  String get githubRepositorySectionDescription =>
      'De repository waarin de taken van deze categorie werken. Als je een pull request aan een ervan koppelt, kun je kiezen uit de open pull requests van deze repository.';

  @override
  String get githubRepositorySectionTitle => 'GitHub';

  @override
  String get githubReviewApproved => 'Goedgekeurd';

  @override
  String get githubReviewChangesRequested => 'Wijzigingen gevraagd';

  @override
  String get githubReviewPending => 'Review gevraagd';

  @override
  String get githubSendFailed =>
      'Kon niet naar je andere apparaten worden gestuurd. Probeer het opnieuw.';

  @override
  String get githubSendToOtherDevices => 'Naar mijn andere apparaten sturen';

  @override
  String get githubSentToOtherDevices =>
      'Verstuurd. Je andere apparaten nemen het over bij de volgende synchronisatie.';

  @override
  String get githubStatusClosed => 'Gesloten';

  @override
  String get githubStatusDraft => 'Concept';

  @override
  String get githubStatusMerged => 'Samengevoegd';

  @override
  String get githubStatusOpen => 'Open';

  @override
  String get githubSummarize => 'Samenvatten';

  @override
  String get githubSummarizeAgain => 'Opnieuw samenvatten';

  @override
  String get githubSummarizing => 'Samenvatting wordt geschreven';

  @override
  String get githubSummaryAutomaticOff =>
      'Automatische samenvattingen staan uit voor de categorie van deze taak. Tik op Samenvatten om er een te schrijven.';

  @override
  String get githubSummaryBusy => 'Er wordt al een samenvatting geschreven.';

  @override
  String get githubSummaryFailed =>
      'De samenvatting kon niet worden geschreven. Probeer het opnieuw.';

  @override
  String get githubSummaryHeading => 'In het kort';

  @override
  String get githubSummaryNoModel =>
      'Er is geen model ingesteld voor de agent van deze taak, dus niets kan de samenvatting schrijven.';

  @override
  String get githubSummaryOnNextRefresh =>
      'Er wordt een samenvatting geschreven wanneer deze pull request de volgende keer wordt vernieuwd, of vat hem nu samen.';

  @override
  String get githubTokenChecksCaveat =>
      'CI-checks van privérepository\'s kunnen onvolledig zijn: GitHub geeft deze tokens geen toegang tot check runs.';

  @override
  String get githubTokenHide => 'Token verbergen';

  @override
  String get githubTokenIntro =>
      'Lotti leest de pull requests die je aan taken koppelt met een alleen-lezen token van je GitHub-account. Maak er een aan op GitHub — de rechten zijn al ingevuld. Kies je repository\'s en plak het token hier.';

  @override
  String get githubTokenLabel => 'Persoonlijk toegangstoken';

  @override
  String get githubTokenPrivacy =>
      'Het token synchroniseert end-to-end versleuteld met je andere apparaten. Lotti gebruikt het alleen voor verzoeken aan api.github.com.';

  @override
  String get githubTokenShow => 'Token tonen';

  @override
  String get githubTrackPullRequests => 'Pull requests volgen';

  @override
  String get githubTrackPullRequestsHint =>
      'Voegt een sectie toe voor de pull requests die deze taak implementeren.';

  @override
  String get githubUnlinkPullRequest => 'Pull request ontkoppelen';

  @override
  String get goalAddMenuTitle => 'Aan dit doel toevoegen';

  @override
  String get goalAddWriteCheckIn => 'Schrijf een check-in';

  @override
  String get goalAssessmentHistoryTitle => 'Dagelijkse reflecties';

  @override
  String get goalAssessmentImproving => 'Verbeterend';

  @override
  String get goalAssessmentMeasuredReadOnly =>
      'Gemeten door Lotti — dit deel kan niet worden bewerkt.';

  @override
  String get goalAssessmentMeasuredTitle => 'Wat Lotti heeft gemeten';

  @override
  String get goalAssessmentMet => 'Behaald';

  @override
  String get goalAssessmentMissed => 'Niet behaald';

  @override
  String get goalAssessmentMixed => 'Gemengd';

  @override
  String get goalAssessmentNote => 'Opmerking (optioneel)';

  @override
  String get goalAssessmentPerDimension =>
      'Beoordeel individuele dimensies (optioneel)';

  @override
  String get goalAssessmentRecorded => 'Opgenomen';

  @override
  String goalAssessmentRecordFor(String dayName) {
    return 'Opnemen voor $dayName';
  }

  @override
  String get goalAssessmentReflectToday => 'Denk na over vandaag';

  @override
  String goalAssessmentSpecVersion(int version) {
    return 'Doel v$version toegepast';
  }

  @override
  String goalAssessmentSuggestedProvenance(String agentName) {
    return '$agentName stelde het voor, jij accepteerde';
  }

  @override
  String get goalAssessmentSuggestedProvenanceGeneric =>
      'Je doelagent stelde het voor, jij accepteerde';

  @override
  String get goalAssessmentSuggestionHint =>
      'Voorgesteld op basis van de metingen — pas het aan als je het er niet mee eens bent.';

  @override
  String get goalAssessmentUserProvenance => 'Beoordeeld door jou';

  @override
  String get goalAssessmentVerdictTitle => 'Hoe ging de dag?';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent% van het doel';
  }

  @override
  String goalBannerHiddenFromBar(String countdown) {
    return 'Verborgen uit de bannerbalk · terug over $countdown';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Doelbanner voor $goalTitle';
  }

  @override
  String goalBufferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen buffer',
      one: '1 dag buffer',
      zero: 'Buffer loopt vandaag af',
    );
    return '$_temp0';
  }

  @override
  String get goalCharterAdd => 'Schrijf over dit doel';

  @override
  String get goalCharterHint =>
      'Waar is dit doel voor, wat is belangrijk voor je, en hoe moet je coach je begeleiden? Bijvoorbeeld: stel me elke ochtend één begeleidende vraag.';

  @override
  String get goalCharterOverBudget =>
      'Je coach kan alleen het eerste deel hiervan lezen. Kort notities in of voeg ze samen, zodat alles gelezen wordt.';

  @override
  String get goalCharterRecord => 'Inspreken over dit doel';

  @override
  String get goalCharterRecordingKept =>
      'Dat kon niet aan dit doel worden toegevoegd. Je opname is opgeslagen in het logboek.';

  @override
  String get goalCharterSaveFailed =>
      'Dat is niet opgeslagen. Probeer het opnieuw.';

  @override
  String get goalCharterTitle => 'Over dit doel';

  @override
  String get goalChartSevenDayAverage => '7-daags gemiddelde';

  @override
  String get goalChartStepsDaily => 'Stappen';

  @override
  String get goalChartStepsPerDay => 'Stappen per dag';

  @override
  String goalChatEmpty(String agentName) {
    return 'Begin een gesprek met $agentName.';
  }

  @override
  String get goalChatFailed => 'Dat is niet verzonden.';

  @override
  String get goalChatHistoryError => 'Dit gesprek kan nu niet worden geladen.';

  @override
  String goalChatMessageFooter(Object author, Object time) {
    return '$author · $time';
  }

  @override
  String goalChatMessageSemantics(String author, String time, String message) {
    return '$author, $time: $message';
  }

  @override
  String get goalChatPageTitle => 'Gesprek';

  @override
  String goalChatPlaceholder(String agentName) {
    return 'Praat met $agentName…';
  }

  @override
  String goalChatResponding(String agentName) {
    return '$agentName antwoordt…';
  }

  @override
  String goalChatTalkTo(String agentName) {
    return 'Praat met $agentName';
  }

  @override
  String get goalChatTalkToAgent => 'Praat met de agent';

  @override
  String get goalChatTalkToCoach => 'Praat met je coach';

  @override
  String get goalChatYou => 'Jij';

  @override
  String get goalCheckInAddTime => 'Tijd toevoegen';

  @override
  String get goalCheckInAddVoiceNote => 'Spraaknotitie toevoegen';

  @override
  String get goalCheckInClose => 'Sluiten';

  @override
  String get goalCheckInDayAction => 'Opname verplaatsen';

  @override
  String get goalCheckInDayChange =>
      'De dag wijzigen waar deze check-in over gaat';

  @override
  String get goalCheckInDayRecorded => 'De dag van de opname';

  @override
  String get goalCheckInDayTitle => 'Welke dag?';

  @override
  String goalCheckInDimensionsRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dimensies beoordeeld',
      one: '1 dimensie beoordeeld',
    );
    return '$_temp0';
  }

  @override
  String get goalCheckInDiscardDraft => 'Concept verwijderen';

  @override
  String get goalCheckInDraftLocal =>
      'Bij sluiten blijft je concept op dit apparaat staan.';

  @override
  String get goalCheckInDraftRestored => 'Concept hersteld';

  @override
  String get goalCheckInHideTimer => 'Timer verbergen';

  @override
  String get goalCheckInKindNote => 'Notitie';

  @override
  String get goalCheckInKindReflection => 'Dagelijkse reflectie';

  @override
  String get goalCheckInKindVoice => 'Spraak-check-in';

  @override
  String goalCheckInMinutes(int count) {
    return '$count min';
  }

  @override
  String get goalCheckInNoteKeptSeparate =>
      'Los van je getypte notitie bewaard';

  @override
  String goalCheckInRecordedOn(String date, String time) {
    return 'Opgenomen op $date, $time';
  }

  @override
  String get goalCheckInRecorderBusyBody =>
      'Stop die hier, dan wordt die opgeslagen waar die is gestart. Daarna kun je inspreken.';

  @override
  String get goalCheckInSave => 'Check-in opslaan';

  @override
  String get goalCheckInsEmptyInvitation =>
      'Vertel je coach wat er echt speelt — dertig seconden, in je eigen woorden, wanneer het de moeite waard is.';

  @override
  String get goalCheckInSessionEdit => 'Tijd aanpassen';

  @override
  String get goalCheckInSessionPause => 'Pauzeren';

  @override
  String goalCheckInSessionPaused(String elapsed) {
    return 'Gepauzeerd · $elapsed';
  }

  @override
  String get goalCheckInSessionResume => 'Hervatten';

  @override
  String goalCheckInSessionRunning(String elapsed) {
    return 'Aan het reflecteren · $elapsed';
  }

  @override
  String get goalCheckInShowTimer => 'Timer tonen';

  @override
  String get goalCheckInsLoadFailed => 'Je check-ins zijn niet geladen.';

  @override
  String get goalCheckInsSeeAll => 'Alle check-ins bekijken';

  @override
  String get goalCheckInsTitle => 'Check-ins';

  @override
  String goalCheckInsTitleWithCount(int count) {
    return 'Check-ins · $count';
  }

  @override
  String get goalCheckInStopRunning => 'Die opname stoppen';

  @override
  String get goalCheckInTimeQuickPickHint => 'Hoe lang duurde deze check-in?';

  @override
  String goalCheckInTimeSemanticsLabel(String label) {
    return 'Bestede tijd: $label';
  }

  @override
  String get goalCheckInTimeSpentTitle => 'Bestede tijd';

  @override
  String goalCheckInTimeSpentValue(String label) {
    return 'Bestede tijd · $label';
  }

  @override
  String get goalCheckInTranscriptionOff =>
      'Automatische updates staan uit voor dit doel, dus je check-in is niet getranscribeerd. Tik op Opnieuw om het nu te transcriberen.';

  @override
  String get goalCheckInUnderAMinute => '< 1 min';

  @override
  String get goalCheckInWritePlaceholder => 'Wat speelt er?';

  @override
  String goalCoachBehind(String title, int done, int target) {
    return '$title loopt achter: $done van $target.';
  }

  @override
  String goalCoachNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doelen hebben je vandaag nodig.',
      one: 'Eén doel heeft je vandaag nodig.',
    );
    return '$_temp0';
  }

  @override
  String get goalCoachNothingToday => 'Vandaag heeft niets je nodig.';

  @override
  String get goalCoachPlayAloud => 'Hardop afspelen';

  @override
  String get goalCoachTitle => 'Je coach';

  @override
  String get goalCoachTodayDone => 'Daarmee is vandaag klaar.';

  @override
  String get goalCoarseHealthBehind => 'Achterop';

  @override
  String get goalCoarseHealthNotEnoughData => 'Te weinig gegevens';

  @override
  String get goalCompositeLastSevenDays => 'Laatste 7 dagen';

  @override
  String goalCompositeProgressSummary(
    int metCount,
    int dimensionCount,
    int requiredCount,
  ) {
    return 'Gisteren: $metCount van $dimensionCount dimensies · $requiredCount vereist.';
  }

  @override
  String get goalCompositeProgressTitle => 'Het hele doel';

  @override
  String get goalCreateFailed =>
      'Het doel kon niet worden opgeslagen — probeer het opnieuw.';

  @override
  String get goalCreateHabitCountLabel => 'Keer per 7 dagen (per gewoonte)';

  @override
  String get goalCreateHabitCountRange =>
      'Het aantal moet tussen 1 en 7 liggen.';

  @override
  String get goalCreateHabitsLabel => 'Te volgen gewoontes';

  @override
  String get goalCreateHabitsLoadFailed =>
      'Je gewoontes konden nu niet worden geladen — probeer het zo opnieuw.';

  @override
  String get goalCreateNameLabel => 'Naam';

  @override
  String get goalCreateSaveButton => 'Doel aanmaken';

  @override
  String get goalCreateStatementLabel => 'Doelomschrijving';

  @override
  String get goalCreateStepsTargetLabel => 'Gemiddeld aantal stappen per dag';

  @override
  String get goalCreateTypeHabits => 'Gewoonteroutine';

  @override
  String get goalCreateTypeSteps => 'Dagelijkse stappen (lopende week)';

  @override
  String get goalCreateValidationMissing =>
      'Geef het doel een naam en minstens één criterium.';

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
    return 'Gisteren: $met van $total gedaan.';
  }

  @override
  String goalDaysToRecover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count succesvolle dagen nodig om te herstellen',
      one: '1 succesvolle dag nodig om te herstellen',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteConfirmButton => 'Doel verwijderen';

  @override
  String get goalDeleteDialogContent =>
      'Hiermee worden het doel en de bijbehorende coach van je lijst op al je apparaten verwijderd. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get goalDeleteDialogTitle => 'Dit doel verwijderen?';

  @override
  String get goalDeleteMenuItem => 'Doel verwijderen';

  @override
  String goalDetailAlsoInGoal(String goals) {
    return 'Ook in $goals';
  }

  @override
  String get goalDetailCompletionRateTitle =>
      'Afrondingspercentage van het doel';

  @override
  String get goalDetailGoalDaysTitle => 'Doeldagen';

  @override
  String get goalDetailHealthUnavailable =>
      'De gezondheid van dit doel kon nu niet worden geladen.';

  @override
  String get goalDetailNoReport =>
      'Nog geen rapport. Je coach schrijft er een na de eerste verandering die ertoe doet.';

  @override
  String get goalDetailNotFound => 'Dit doel bestaat niet meer.';

  @override
  String goalDetailReadAsOf(String ago) {
    return 'bijgewerkt $ago';
  }

  @override
  String get goalDetailSayingTitle => 'Wat je agent zegt';

  @override
  String get goalDetailSignalsTitle => 'Gemeten';

  @override
  String get goalDetailStatementLabel => 'Jouw doel';

  @override
  String get goalDetailThisWeekTitle => 'Deze week';

  @override
  String get goalDetailTimelineTitle => 'Interacties';

  @override
  String get goalDetailUpdateFailed => 'Laatste update mislukt';

  @override
  String goalDetailUpdateFailedWithReason(String reason) {
    return 'Laatste update mislukt — $reason';
  }

  @override
  String get goalDetailWatchingSignals =>
      'Je coach ziet alleen wat hier staat.';

  @override
  String get goalDetailWatchingTitle => 'Volgt';

  @override
  String get goalDimensionCategoryTimeSource => 'Bijgehouden categorietijd';

  @override
  String get goalDimensionCheckInTimeSource => 'Tijd besteed aan check-ins';

  @override
  String goalDimensionHabitReading(int currentCount, int targetCount) {
    return '$currentCount van $targetCount in dit venster';
  }

  @override
  String goalDimensionHabitReadingOverTarget(
    int currentCount,
    int targetCount,
  ) {
    return '$currentCount in dit venster · doel $targetCount';
  }

  @override
  String goalDimensionHabitReadingOverTargetWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount · doel $targetCount · $window';
  }

  @override
  String goalDimensionHabitReadingWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount van $targetCount · $window';
  }

  @override
  String get goalDimensionHabitSource => 'Gewoontevoltooiingen';

  @override
  String get goalDimensionHealthSource => 'Gezondheidsgegevens';

  @override
  String get goalDimensionLabelTimeSource => 'Tijd bijgehouden per label';

  @override
  String get goalDimensionMeasurableSource => 'Jouw meetbare';

  @override
  String goalDimensionMetricReading(String currentValue, String targetValue) {
    return '$currentValue van $targetValue';
  }

  @override
  String goalDimensionMetricReadingWithUnit(
    String currentValue,
    String targetValue,
    String unitName,
  ) {
    return '$currentValue van $targetValue $unitName';
  }

  @override
  String get goalDimensionNeedsAttentionStatus => 'Heeft aandacht nodig';

  @override
  String get goalDimensionNoDataNote =>
      'Er zijn nog niet voldoende gegevens om deze dimensie te beoordelen.';

  @override
  String get goalDimensionOnTargetTodayStatus => 'Vandaag op doel';

  @override
  String get goalDimensionOnTrackStatus => 'Op koers';

  @override
  String get goalDimensionRecordedByAgent =>
      'Door u gezegd en na uw goedkeuring opgenomen.';

  @override
  String goalDimensionRecordedByAgentDetails(
    String agentName,
    String recordedAt,
  ) {
    return 'Door jou gezegd, opgenomen door $agentName, $recordedAt';
  }

  @override
  String goalDimensionRollingAverageRow(String name) {
    return '$name · 7-daags gemiddelde';
  }

  @override
  String goalDominantIssueBadge(Object dimensionName) {
    return '$dimensionName heeft aandacht nodig';
  }

  @override
  String get goalEarlierDayAction => 'Eerdere dag';

  @override
  String goalEarlierDayMarked(String day) {
    return 'Afgevinkt voor $day';
  }

  @override
  String get goalEarlierDaysTitle => 'Een eerdere dag afvinken';

  @override
  String get goalFormAddDimension => 'Voeg dimensie toe';

  @override
  String get goalFormAddSignal => 'Iets toevoegen om bij te houden';

  @override
  String get goalFormBloodPressureSource =>
      'Systolisch en diastolisch · mmHg · 7-daags gemiddelde';

  @override
  String get goalFormBriefingLanguageAutomatic => 'Automatisch';

  @override
  String goalFormBriefingLanguageAutomaticNamed(String language) {
    return 'Automatisch · $language';
  }

  @override
  String get goalFormBriefingLanguageHelper =>
      'De taal waarin ik je briefings schrijf. Automatisch volgt je dagboek.';

  @override
  String get goalFormBriefingLanguageLabel => 'Taal van de briefings';

  @override
  String goalFormBriefingLanguageSuggestion(String language) {
    return 'Je dagboek is nu in het $language.';
  }

  @override
  String goalFormBriefingLanguageUse(String language) {
    return '$language gebruiken';
  }

  @override
  String goalFormCalendarWeekNote(String habits) {
    return 'Telt van maandag tot en met zondag: $habits.';
  }

  @override
  String goalFormCategoryTimeCadence(
    String categoryName,
    String direction,
    String target,
  ) {
    return '$categoryName: $direction $target uur per voortschrijdende 7 dagen';
  }

  @override
  String get goalFormCategoryTimeSource =>
      'Bijgehouden tijd · uren per voortschrijdende 7 dagen';

  @override
  String get goalFormCategoryTimeTarget => 'Uren per voortschrijdende 7 dagen';

  @override
  String get goalFormCheckInMinutesPerDay => 'Minuten per dag';

  @override
  String get goalFormCheckInMinutesPerWeek => 'Minuten per week';

  @override
  String get goalFormCheckInsAreSubstanceSubtitle =>
      'Niet alleen op of je hebt ingecheckt.';

  @override
  String get goalFormCheckInsAreSubstanceTitle =>
      'Ik reageer op wat je me vertelt';

  @override
  String goalFormCheckInTimeCadence(num minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min check-ins per dag';
  }

  @override
  String get goalFormCheckInTimeSignal =>
      'minuten besteed aan check-ins over dit doel';

  @override
  String get goalFormCheckInTimeTitle => 'Check-in-tijd';

  @override
  String get goalFormChooseHabit => 'Kies een bestaande gewoonte';

  @override
  String get goalFormCompositeAll => 'Alle dimensies';

  @override
  String get goalFormCompositeAllHint =>
      'Strikt – aan elke dimensie moet worden voldaan.';

  @override
  String get goalFormCompositeAny => 'Een van de dimensies';

  @override
  String get goalFormCompositeAnyHint =>
      'Losser — aan één dimensie voldoen is voldoende.';

  @override
  String goalFormCompositeAtLeast(int requiredCount, int dimensionCount) {
    return 'Minstens $requiredCount van $dimensionCount';
  }

  @override
  String get goalFormCompositeAtLeastHint =>
      'Kies aan hoeveel dimensies moet worden voldaan.';

  @override
  String get goalFormCompositeRule => 'Hoe dit doel tot stand komt';

  @override
  String get goalFormConfirmTitle => 'Maak kennis met je coach';

  @override
  String get goalFormContinue => 'Doorgaan';

  @override
  String get goalFormCostHonesty =>
      'Gebruikt je ingestelde AI-provider. Wat het heeft gekost, zie je altijd op de pagina van dit doel.';

  @override
  String get goalFormDecreaseTarget => 'Weekdoel verlagen';

  @override
  String get goalFormDefaultPersonaName => 'Juno';

  @override
  String get goalFormDiastolicTarget => 'Diastolisch (mmHg)';

  @override
  String get goalFormDirectionAtLeast => 'Minstens';

  @override
  String get goalFormDirectionAtMost => 'Maximaal';

  @override
  String get goalFormDiscardChangesMessage =>
      'Je wijzigingen aan dit doel weggooien? De bewaarde versie blijft zoals ze is.';

  @override
  String get goalFormEditTitle => 'Doel bewerken';

  @override
  String goalFormEditVersion(int version) {
    return 'Hiermee start versie $version. Je geschiedenis blijft bewaard.';
  }

  @override
  String get goalFormExampleGym => 'twee keer per week naar de sportschool';

  @override
  String get goalFormExampleHealth => 'mijn bloeddruk onder controle houden';

  @override
  String get goalFormExampleRead => 'lezen voor het slapengaan';

  @override
  String get goalFormExampleWalk => 'meer wandelen';

  @override
  String get goalFormFooter =>
      'Je kunt dit doel altijd hernoemen, bijstellen, pauzeren of verwijderen.';

  @override
  String get goalFormGenericIntentionWords =>
      'en,consistent,consequent,dagelijks,dag,dagen,elke,elk,doel,gewoonte,maand,maandelijks,maanden,per,regelmatig,routine,tijd,keer,week,wekelijks,weken,jaar,jaarlijks,jaren';

  @override
  String get goalFormGoalNameLabel => 'Naam van het doel';

  @override
  String get goalFormGoalSectionTitle => 'Je doel';

  @override
  String goalFormHabitCadence(String habit, int count) {
    return '$habit ($count van de afgelopen 7 dagen)';
  }

  @override
  String get goalFormHabitSignal => 'telt wanneer je de gewoonte afvinkt';

  @override
  String get goalFormHealthBloodPressureDiastolic => 'Diastolische bloeddruk';

  @override
  String get goalFormHealthBloodPressureSystolic => 'Systolische bloeddruk';

  @override
  String goalFormHealthCadence(
    String healthName,
    String direction,
    String target,
    String unitName,
  ) {
    return '$healthName: 7-daags gemiddelde $direction $target $unitName';
  }

  @override
  String get goalFormHealthData => 'Gezondheidsgegevens';

  @override
  String get goalFormHealthReadingsSignal => 'gebruikt je gemeten waarden';

  @override
  String goalFormHealthSource(String unitName) {
    return 'Gezondheidsgegevens · $unitName · 7-daags gemiddelde';
  }

  @override
  String goalFormHealthTarget(String unitName) {
    return 'Doel ($unitName)';
  }

  @override
  String get goalFormHealthWeight => 'Gewicht';

  @override
  String get goalFormIncreaseTarget => 'Weekdoel verhogen';

  @override
  String get goalFormIntentionHelper =>
      'Zeg het op jouw manier — zo praat je coach erover.';

  @override
  String get goalFormIntentionHint =>
      'Twee keer per week naar de sportschool gaan en mijn ochtendoefeningen volhouden.';

  @override
  String get goalFormIntentionPrompt => 'Waar wil je naartoe werken?';

  @override
  String goalFormLabelTimeCadence(
    String labelName,
    String direction,
    String target,
  ) {
    return '$labelName: $direction $target uur per dag';
  }

  @override
  String get goalFormLabelTimeSource =>
      'Bijgehouden tijd met dit label · uren per dag';

  @override
  String get goalFormLabelTimeTarget => 'Uren per dag';

  @override
  String get goalFormMappingIntro =>
      'Kies wat meetelt en vul de waarden in die bij je doel passen.';

  @override
  String get goalFormMappingTitle => 'Dit kan ik volgen';

  @override
  String goalFormMeasurableCadence(String measurableName, String target) {
    return '$measurableName: $target per voortschrijdende week';
  }

  @override
  String goalFormMeasurableSource(String unitName) {
    return 'Jouw meetbare · $unitName';
  }

  @override
  String get goalFormMeasurementVerbs =>
      'meten,meet,gemeten,meting,bijhouden,houdt,bijgehouden,noteren,noteert,genoteerd,notitie,registreren,registreert,geregistreerd,controleren,controleert,gecontroleerd,controle,checken,checkt,gecheckt,volgen,volgt,gevolgd';

  @override
  String get goalFormNoHabits =>
      'Er zijn nog geen actieve gewoonten beschikbaar.';

  @override
  String get goalFormOpenHabits => 'Maak eerst een gewoonte';

  @override
  String get goalFormPersonaLabel => 'Naam van je coach';

  @override
  String get goalFormPreservedCriteriaSummary =>
      'Wat wordt bijgehouden en de planning blijven exact behouden.';

  @override
  String goalFormProgress(int step, int total) {
    return 'Stap $step van $total';
  }

  @override
  String get goalFormRefusalBody =>
      'Voeg iets toe om bij te houden: een gewoonte, een meting of tijd voor check-ins.';

  @override
  String get goalFormRefusalTitle => 'Hoe wil je dit bijhouden?';

  @override
  String goalFormRestatement(String signals) {
    return 'Ik volg $signals.';
  }

  @override
  String get goalFormRollingNote =>
      'Weekdoelen tellen vandaag en de 6 voorgaande dagen mee.';

  @override
  String get goalFormRollingNoteOthers =>
      'Andere weekdoelen tellen vandaag en de 6 voorgaande dagen mee.';

  @override
  String get goalFormSaveChanges => 'Nieuwe versie opslaan';

  @override
  String get goalFormStatementInWordsLabel => 'In je eigen woorden';

  @override
  String get goalFormStatementLabel => 'Je doel, in je eigen woorden';

  @override
  String goalFormStepsCadence(String target) {
    return 'gemiddeld $target stappen per dag over 7 dagen';
  }

  @override
  String get goalFormStepsDailyTarget => 'Dagelijks doel';

  @override
  String get goalFormStepsSignal => 'automatische stappentelling';

  @override
  String get goalFormSuggestedSignals => 'Voorgesteld';

  @override
  String get goalFormSystolicTarget => 'Systolisch (mmHg)';

  @override
  String get goalFormUnsupportedCriteria =>
      'Dit doel gebruikt een koppeling die deze editor niet veilig kan wijzigen. Je kunt het doel, de intentie en de coach wel hernoemen.';

  @override
  String get goalFormValidationIdentity =>
      'Geef het doel en de agent een naam.';

  @override
  String get goalFormValidationIntention =>
      'Beschrijf eerst waar je naartoe wilt werken.';

  @override
  String get goalFormValidationMapping =>
      'Kies minstens één ding dat je coach echt kan zien.';

  @override
  String get goalFormValidationPersona => 'Geef je coach een naam.';

  @override
  String get goalFormValidationTarget => 'Stel een doel in om door te gaan.';

  @override
  String get goalFormValidationTitle => 'Geef je doel een naam.';

  @override
  String goalFormWeeklyTarget(int count) {
    return '$count×/week';
  }

  @override
  String get goalFormYourMeasurables => 'Jouw meetbare gegevens';

  @override
  String get goalHabitAdd => 'Gewoonte toevoegen';

  @override
  String get goalHabitCheckOffAction => 'Afvinken';

  @override
  String goalHabitCheckOffSuggestion(String dimension) {
    return '$dimension vandaag vastgelegd — gewoonte afvinken?';
  }

  @override
  String get goalHabitChecksOff => 'Afgevinkt door';

  @override
  String get goalHabitDays => 'Dagen al gedaan';

  @override
  String goalHabitDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen al gedaan',
      one: '1 dag al gedaan',
    );
    return '$_temp0';
  }

  @override
  String get goalHabitDaysEarlier => 'Toon eerdere dagen';

  @override
  String get goalHabitDaysHelp =>
      'Tik op een dag om die toe te voegen of weg te halen. Al vastgelegde dagen blijven zoals ze zijn.';

  @override
  String goalHabitDaysSaid(String words) {
    return 'Afgeleid uit “$words”. Controleer het even.';
  }

  @override
  String goalHabitDoneProposalSummary(String title, String day) {
    return 'Afvinken: $title, $day';
  }

  @override
  String get goalHabitEveryDay => 'Elke dag';

  @override
  String get goalHabitExisting => 'Staat al bij je gewoonten';

  @override
  String get goalHabitMakeNew => 'Maak een nieuwe gewoonte';

  @override
  String goalHabitMatchDone(int count) {
    return 'Gedaan op $count van de laatste 28 dagen';
  }

  @override
  String goalHabitMayBe(String name) {
    return 'Misschien heb je hem al: $name';
  }

  @override
  String get goalHabitMayExist => 'Misschien heb je deze al';

  @override
  String get goalHabitName => 'Wat je doet';

  @override
  String get goalHabitPickSignals => 'Meetwaarden kiezen';

  @override
  String get goalHabitReview => 'Bekijken en aanpassen';

  @override
  String get goalHabitTitle => 'Gewoonte';

  @override
  String get goalHealthTrendDown => 'Daalt';

  @override
  String get goalHealthTrendFlat => 'Blijft stabiel';

  @override
  String get goalHealthTrendUp => 'Stijgt';

  @override
  String goalHomeCatchUp(String name) {
    return 'Vandaag inhalen: $name';
  }

  @override
  String goalHomeCountDays(int done, int target, int days) {
    return '$done van $target in $days dagen';
  }

  @override
  String goalHomeCountMonth(int done, int target) {
    return '$done van $target deze maand';
  }

  @override
  String goalHomeCountWeek(int done, int target) {
    return '$done van $target deze week';
  }

  @override
  String get goalHomeGroupAnyDay => 'Een dag naar keuze deze week';

  @override
  String get goalHomeGroupNotToday => 'Niet vandaag';

  @override
  String goalHomeMarkedDone(String name) {
    return 'Afgevinkt: $name';
  }

  @override
  String goalHomeNextStepOn(String day, String title) {
    return '$day: $title';
  }

  @override
  String goalHomeNextStepSince(String day, String title) {
    return 'Sinds $day, volgende stap: $title';
  }

  @override
  String goalHomeNextStepToday(String title) {
    return 'Vandaag, volgende stap: $title';
  }

  @override
  String goalHomeTodayItem(String name) {
    return 'Vandaag: $name';
  }

  @override
  String goalHomeToLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vandaag: $count gewoontes te noteren',
      one: 'Vandaag: 1 gewoonte te noteren',
    );
    return '$_temp0';
  }

  @override
  String goalHomeToLogAnyDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gewoontes te noteren',
      one: '1 gewoonte te noteren',
    );
    return '$_temp0';
  }

  @override
  String get goalLogTodayLinkedHint =>
      'Wordt bijgewerkt vanuit de gekoppelde bron';

  @override
  String get goalLogTodayTitle => 'Vandaag vastleggen';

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
        'missing': '$date: geen waarde; doel $target',
        'met': '$date: $value; doel $target; behaald',
        'other': '$date: $value; doel $target; niet behaald',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalMetricLegendOffTarget => 'Niet op doel';

  @override
  String get goalMetricLegendOnTarget => 'Op doel';

  @override
  String get goalNextStepAdd => 'Volgende stap toevoegen';

  @override
  String get goalNextStepAddFailed =>
      'De volgende stap kon niet worden toegevoegd.';

  @override
  String get goalNextStepAllDone =>
      'Alle stappen tot nu toe zijn gedaan. Wat komt hierna?';

  @override
  String goalNextStepDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gedaan',
      one: '1 gedaan',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepDue(String date) {
    return 'Uiterlijk $date';
  }

  @override
  String goalNextStepMoreOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nog $count te doen',
      one: 'nog 1 te doen',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepProposalSummary(String title) {
    return 'Volgende stap: $title';
  }

  @override
  String get goalNextStepTitle => 'Volgende stap';

  @override
  String get goalNextStepUntitled => 'Taak zonder titel';

  @override
  String get goalNudgeStatusDismissed => 'Weggeveegd';

  @override
  String get goalNudgeStatusExpired => 'Verlopen';

  @override
  String get goalNudgeStatusRetired => 'Teruggetrokken';

  @override
  String get goalNudgeStatusSuperseded => 'Vervangen';

  @override
  String get goalOffTrackNotificationBody =>
      'Een goed moment om de draad weer op te pakken.';

  @override
  String goalOffTrackNotificationTitle(String goal) {
    return '$goal loopt achter';
  }

  @override
  String get goalPageLoadFailed => 'De pagina van dit doel is niet geladen.';

  @override
  String goalPanelAddTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Toevoegen aan vandaag',
        'yesterday': 'Toevoegen aan gisteren',
        'other': 'Toevoegen aan $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelAlreadyCounted => 'Telt al mee';

  @override
  String goalPanelAnotherFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Nog een opname voor vandaag',
        'yesterday': 'Nog een opname voor gisteren',
        'other': 'Nog een opname voor $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelConfirmFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Bevestigen voor vandaag',
        'yesterday': 'Bevestigen voor gisteren',
        'other': 'Bevestigen voor $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCounted => 'Telt mee';

  @override
  String goalPanelCountedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Telt mee voor vandaag',
        'yesterday': 'Telt mee voor gisteren',
        'other': 'Telt mee voor $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCountedWithout =>
      'Als gedaan gemarkeerd zonder check-in.';

  @override
  String goalPanelDiscardBody(String length) {
    return '$length opgenomen. Dit is niet terug te halen.';
  }

  @override
  String get goalPanelDontCount => 'Niet meetellen';

  @override
  String get goalPanelFullRecording => 'Hele opname';

  @override
  String get goalPanelHereNow => 'De opname staat nu hier';

  @override
  String get goalPanelKeep => 'Bewaren';

  @override
  String goalPanelLastDays(int done, int days) {
    return '$done van de laatste $days dagen';
  }

  @override
  String get goalPanelListen => 'Luisteren';

  @override
  String get goalPanelMoveAfterStop =>
      'Je kunt hem verplaatsen na het stoppen.';

  @override
  String get goalPanelMoveCounted =>
      'Er wordt niets vervangen. Hij telt voor de dag die je kiest.';

  @override
  String goalPanelMoveTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Verplaats naar vandaag',
        'yesterday': 'Verplaats naar gisteren',
        'other': 'Verplaats naar $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelMoveWaiting =>
      'Er wordt niets vervangen. Je bevestigt daarna.';

  @override
  String get goalPanelNothingYet => 'Nog niets';

  @override
  String get goalPanelOpenNote => 'Notitie openen';

  @override
  String get goalPanelOwnWords => 'In jouw woorden';

  @override
  String goalPanelPausedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Gepauzeerd voor vandaag',
        'yesterday': 'Gepauzeerd voor gisteren',
        'other': 'Gepauzeerd voor $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Opnemen voor vandaag',
        'yesterday': 'Opnemen voor gisteren',
        'other': 'Opnemen voor $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Bezig met opnemen voor vandaag',
        'yesterday': 'Bezig met opnemen voor gisteren',
        'other': 'Bezig met opnemen voor $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingWaiting(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Bekijk de opname voor vandaag',
        'yesterday': 'Bekijk de opname voor gisteren',
        'other': 'Bekijk de opname voor $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelSavedAdd => 'Bewaard, maar nog niet toegevoegd.';

  @override
  String get goalPanelSavedConfirm => 'Bewaard. Bevestig om mee te tellen.';

  @override
  String goalPanelSavedConfirmFirst(int count) {
    return 'Bewaard. 1 van $count te bevestigen.';
  }

  @override
  String get goalPanelSummary => 'Samenvatting';

  @override
  String get goalPanelSummaryComing =>
      'In jouw woorden. Er komt een samenvatting aan.';

  @override
  String goalPatternBusiestHour(String hour) {
    return 'De meeste sessies beginnen rond $hour:00. Open Insights voor diepere analyses.';
  }

  @override
  String get goalPatternTitle => 'Timingpatroon';

  @override
  String get goalPendingProposalBadge => 'Voorstel wacht op beoordeling';

  @override
  String get goalPickerSearchHint => 'Doelen zoeken';

  @override
  String get goalProgressAgesOut => 'valt vanavond weg';

  @override
  String goalProgressCompactSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count succesvolle dagen in het venster van zeven dagen',
      one: '1 succesvolle dag in het venster van zeven dagen',
      zero: 'Geen succesvolle dagen in het venster van zeven dagen',
    );
    return '$_temp0';
  }

  @override
  String get goalProgressDone => 'gedaan · doel gehaald';

  @override
  String get goalProgressHabitDayNoEntry => 'Geen invoer';

  @override
  String goalProgressHabitDaySemantics(String date, String outcome) {
    return '$date: $outcome';
  }

  @override
  String goalProgressHabitTarget(int count) {
    return '$count× per 7 dagen';
  }

  @override
  String goalProgressHabitTargetWindow(int count, String window) {
    return '$count× · $window';
  }

  @override
  String get goalProgressPartial => 'gedaan · doel nog niet gehaald';

  @override
  String get goalProgressStripLoading => 'Dagoverzicht wordt nog geladen';

  @override
  String get goalProgressToday => 'vandaag';

  @override
  String get goalPromiseAdd => 'Belofte toevoegen';

  @override
  String get goalPromiseEdit => 'Je belofte wijzigen';

  @override
  String get goalPromiseKeep => 'Ik heb me er vandaag aan gehouden';

  @override
  String goalPromiseKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deze week $count keer gehouden',
      one: 'Deze week één keer gehouden',
    );
    return '$_temp0';
  }

  @override
  String get goalPromiseKeptToday => 'Vandaag gehouden';

  @override
  String get goalPromiseThenHint =>
      'Ik trek mijn schoenen aan en wandel tien minuten';

  @override
  String get goalPromiseThenLabel => 'Wat ik dan doe';

  @override
  String get goalPromiseTitle => 'Je belofte';

  @override
  String get goalPromiseWhenHint => 'Als ik een loopje wil overslaan';

  @override
  String get goalPromiseWhenLabel => 'Als het moeilijk wordt';

  @override
  String get goalQuestionBannerCta => 'Antwoord in de chat';

  @override
  String get goalQuestionBannerHeadline => 'Je coach heeft een vraag';

  @override
  String get goalQuestionDismiss => 'Vraag sluiten';

  @override
  String get goalReadingAboveTarget => 'Boven doel';

  @override
  String goalReadingAboveTargetNamed(String name) {
    return '$name: boven doel';
  }

  @override
  String goalReadingAverage(String average, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return 'Gemiddeld $average, uit $_temp0 met metingen. Doel: $target.';
  }

  @override
  String get goalReadingBelowTarget => 'Onder doel';

  @override
  String goalReadingBelowTargetNamed(String name) {
    return '$name: onder doel';
  }

  @override
  String goalReadingFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return 'Tot nu toe $_temp0 met metingen. Metingen op nog een paar dagen geven een eerlijk gemiddelde.';
  }

  @override
  String goalReadingFewNamed(String name) {
    return '$name: te weinig metingen';
  }

  @override
  String goalReadingNone(String date) {
    return 'De laatste tijd geen meting. De laatste is van $date.';
  }

  @override
  String get goalReadingOnTarget => 'Op doel';

  @override
  String get goalRecordOfferConflict =>
      'Je hebt dit op één van deze dagen al meetbaar vastgelegd. Vraag wat u moet bewaren voordat u iets opneemt.';

  @override
  String get goalRecordOfferDeselectRow => 'Rij deselecteren';

  @override
  String get goalRecordOfferDismiss => 'Negeren';

  @override
  String get goalRecordOfferEstimatedSplit =>
      'Geschatte splitsing: bewerk indien nodig';

  @override
  String get goalRecordOfferIntro =>
      'Ik heb een hoeveelheid gevonden in wat je zei. Controleer de waarden voordat er iets wordt vastgelegd.';

  @override
  String get goalRecordOfferInvalidValue =>
      'Voer een waarde in die groter is dan nul.';

  @override
  String get goalRecordOfferNothingSelected =>
      'Kies ten minste één rij om op te nemen.';

  @override
  String goalRecordOfferOverline(String agentName, String measurableName) {
    return '$agentName stelt voor · vastleggen in $measurableName';
  }

  @override
  String goalRecordOfferProvenance(String agentName) {
    return 'Door jou gezegd, opgenomen door $agentName';
  }

  @override
  String goalRecordOfferReceipt(int entryCount, String agentName) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount invoeren',
      one: '1 invoer',
    );
    return 'Opgenomen · $_temp0 · door jou gezegd, opgenomen door $agentName';
  }

  @override
  String goalRecordOfferRecordMany(int entryCount) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount invoeren',
      one: '1 invoer',
    );
    return '$_temp0 vastleggen';
  }

  @override
  String get goalRecordOfferRecordOne => 'Invoer vastleggen';

  @override
  String get goalRecordOfferSelectRow => 'Rij selecteren';

  @override
  String goalReliabilityWeeks(int achieved) {
    return '$achieved / 6 weken';
  }

  @override
  String goalReportReflectionAnswers(String dates) {
    return 'Over je check-ins van $dates';
  }

  @override
  String get goalReportSectionChange => 'Laatste verandering';

  @override
  String get goalReportSectionCoverage => 'Datadekking';

  @override
  String get goalReportSectionNext => 'Wat nu';

  @override
  String get goalReportSectionReflection => 'Uit je check-ins';

  @override
  String get goalReportSectionStanding => 'Hoe het ervoor staat';

  @override
  String get goalReportSectionWindow => 'Het bredere venster';

  @override
  String goalSentTo(String provider) {
    return 'Gaat naar $provider';
  }

  @override
  String get goalSetupAlsoRemember => 'Ik onthoud ook';

  @override
  String goalSetupAtLeast(String measure, String target) {
    return '$measure: minstens $target';
  }

  @override
  String goalSetupAtMost(String measure, String target) {
    return '$measure: hoogstens $target';
  }

  @override
  String get goalSetupByHand => 'Zelf invullen';

  @override
  String goalSetupCaption(int number) {
    return 'Nieuw doel. Vraag $number';
  }

  @override
  String get goalSetupCaptionProposal => 'Nieuw doel. Laatste stap';

  @override
  String get goalSetupCaptionThinking => 'Nieuw doel. Bijna klaar';

  @override
  String get goalSetupChangeAnswer => 'Vorige antwoord wijzigen';

  @override
  String goalSetupChangePart(String label, String text) {
    return '$label wijzigen: $text';
  }

  @override
  String get goalSetupFailed =>
      'Het lukte me nu even niet. Je antwoorden staan er nog.';

  @override
  String get goalSetupFinish => 'Dat is alles';

  @override
  String get goalSetupHabits => 'Wat je gaat doen';

  @override
  String get goalSetupHeardRight =>
      'Heb ik je goed gehoord? Pas de woorden aan als dat niet zo is, en verstuur.';

  @override
  String get goalSetupLessOften => 'Minder vaak';

  @override
  String get goalSetupMakeHabit => 'Maak er een gewoonte van';

  @override
  String get goalSetupMeasurablesHelp =>
      'Alleen wat je kiest wordt verstuurd, met naam en eenheid. Je vastgelegde waarden blijven hier.';

  @override
  String get goalSetupMedicineCaution =>
      'Dit gaat over een verandering van je medicijnen, dus ik heb het niet in het plan gezet. Vraag het je arts of apotheker voordat je iets verandert.';

  @override
  String get goalSetupMoreOften => 'Vaker';

  @override
  String get goalSetupMySuggestion => 'Mijn voorstel';

  @override
  String get goalSetupNextThinking => 'Ik denk na over de volgende vraag.';

  @override
  String get goalSetupNoModel =>
      'Ik heb een model nodig om je doel in elkaar te zetten. Kies er een in Instellingen of vul het zelf in.';

  @override
  String goalSetupNoTarget(String measure) {
    return '$measure: nog geen streefwaarde';
  }

  @override
  String get goalSetupPartGoal => 'Doel';

  @override
  String get goalSetupPartsHint => 'Tik op een deel om het te wijzigen.';

  @override
  String get goalSetupPartWatch => 'Wat we volgen';

  @override
  String goalSetupProposalLine(String title) {
    return 'Dit is je doel: $title. Zullen we beginnen?';
  }

  @override
  String get goalSetupQuestionWant => 'Wat wil je dit jaar?';

  @override
  String get goalSetupQuestionWantHelp =>
      'Zeg of schrijf het zoals je het een vriend zou vertellen.';

  @override
  String goalSetupSaved(String answer) {
    return 'Genoteerd: $answer';
  }

  @override
  String get goalSetupSaveFailed => 'Dat lukte niet. Er is niets verloren.';

  @override
  String get goalSetupShowMeasurables => 'Laat de coach mijn meetwaarden zien';

  @override
  String get goalSetupSkip => 'Vraag overslaan';

  @override
  String get goalSetupSound => 'Geluid';

  @override
  String get goalSetupStart => 'Ja, beginnen';

  @override
  String get goalSetupTargetKilograms => 'Streefgewicht in kilo';

  @override
  String get goalSetupTargetLower => 'Onderwaarde';

  @override
  String get goalSetupTargetUpper => 'Bovenwaarde';

  @override
  String get goalSetupThinking => 'Ik zet je doel in elkaar.';

  @override
  String goalSetupTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keer per week',
      one: 'Eén keer per week',
    );
    return '$_temp0';
  }

  @override
  String get goalSetupTitle => 'Nieuw doel';

  @override
  String get goalSetupTryAgain => 'Opnieuw proberen';

  @override
  String goalSetupUpperOverLower(String upper, String lower) {
    return '$upper over $lower';
  }

  @override
  String get goalSetupWatchBloodPressure => 'Bloeddruk';

  @override
  String get goalSetupWriteHere => 'Schrijf hier';

  @override
  String get goalsLoadFailed => 'Je doelen zijn niet geladen.';

  @override
  String get goalStaysOnDevices => 'Blijft op je apparaten';

  @override
  String goalTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get goalTodayBriefingTitle => 'Vandaag';

  @override
  String get goalTodayRecorded => 'Vandaag geregistreerd';

  @override
  String get goalTodaySessionAnswerDone => 'Gedaan';

  @override
  String get goalTodaySessionAnswerSkipped => 'Vandaag overgeslagen';

  @override
  String get goalTodaySessionBackDay => 'Terug naar je dag';

  @override
  String get goalTodaySessionBackGoals => 'Terug naar je doelen';

  @override
  String goalTodaySessionCaption(int number, int total) {
    return 'Vandaag. Doel $number van $total';
  }

  @override
  String get goalTodaySessionCaptionEnd => 'Vandaag. Klaar';

  @override
  String get goalTodaySessionEnd => 'Dat is vandaag.';

  @override
  String goalTodaySessionEndTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken wachten in je dag.',
      one: 'Eén taak wacht in je dag.',
    );
    return '$_temp0';
  }

  @override
  String get goalTodaySessionLater => 'Later vandaag';

  @override
  String get goalTodaySessionOpen => 'Doelen doorlopen';

  @override
  String get goalTodaySessionQuestion =>
      'Is het gedaan, of doe je het later vandaag?';

  @override
  String get goalTodaySessionSavedTitle => 'Opgeslagen';

  @override
  String get goalTodaySessionSkipToday => 'Vandaag overslaan';

  @override
  String get goalTryAgain => 'Opnieuw proberen';

  @override
  String get goalUnitHours => 'h';

  @override
  String get goalUnitMinutes => 'min';

  @override
  String get goalUnsupportedCriterionBody =>
      'Dit doel meet iets wat deze versie van Lotti nog niet kan lezen, dus de voortgang wordt hier niet bijgewerkt en je kunt het op dit apparaat niet bewerken. Je andere apparaten houden het actueel.';

  @override
  String get goalUnsupportedCriterionTitle =>
      'Werk de app bij om dit doel volledig te zien';

  @override
  String goalWatchingMetric(String windowLabel) {
    return 'Updates van de gekoppelde bron · $windowLabel';
  }

  @override
  String get goalWindowCalendarMonth => 'kalendermaand';

  @override
  String get goalWindowCalendarWeek => 'kalenderweek';

  @override
  String goalWindowRollingDays(int count) {
    return 'voortschrijdende $count dagen';
  }

  @override
  String get goalWindowSingleDay => 'één dag';

  @override
  String get goMenuTitle => 'Ga';

  @override
  String get habitActiveFromLabel => 'Begindatum';

  @override
  String get habitActiveSwitchDescription => 'Getoond op de pagina Habits';

  @override
  String get habitArchivedLabel => 'Gearchiveerd';

  @override
  String habitAutoCompletedBody(String signal) {
    return 'Automatisch afgevinkt op basis van $signal.';
  }

  @override
  String habitAutoCompletedCaption(String signal, String time) {
    return 'Afgevinkt op basis van $signal om $time';
  }

  @override
  String habitAutoCompletedGroupTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gewoontes automatisch afgevinkt',
      one: '1 gewoonte automatisch afgevinkt',
    );
    return '$_temp0';
  }

  @override
  String habitAutoCompletedLateBody(String signal, String day) {
    return '$signal kwam laat binnen; telt voor $day.';
  }

  @override
  String habitAutoCompletedTitle(String habit) {
    return '✓ $habit gedaan';
  }

  @override
  String get habitAutoPillLabel => 'auto';

  @override
  String get habitCategoryHint => 'Een categorie selecteren';

  @override
  String get habitCategoryLabel => 'Categorie';

  @override
  String get habitCloseCompletionLabel => 'Afronding van de gewoonte sluiten';

  @override
  String habitCompleteSemanticLabel(String habit) {
    return '$habit registreren';
  }

  @override
  String get habitCompletionStatusCompleted => 'Voltooid';

  @override
  String get habitCompletionStatusFailed => 'Fout';

  @override
  String get habitCompletionStatusOpen => 'Openen';

  @override
  String get habitCompletionStatusSkipped => 'Overgeslagen';

  @override
  String get habitDeleteConfirm => 'Ja, verwijder deze gewoonte';

  @override
  String get habitDeleteQuestion => 'Wil je deze gewoonte verwijderen?';

  @override
  String get habitEditorAddSignal => 'Signaal toevoegen';

  @override
  String get habitEditorBack => 'Terug';

  @override
  String get habitEditorCompositeAll => 'Alle signalen';

  @override
  String get habitEditorCompositeAny => 'Eén van de signalen';

  @override
  String habitEditorCompositeAtLeast(int count, int total) {
    return 'Minstens $count van $total';
  }

  @override
  String get habitEditorCompositeChange => 'Wijzigen';

  @override
  String get habitEditorCompositeTitle => 'Wanneer de gewoonte als gedaan telt';

  @override
  String get habitEditorContinue => 'Doorgaan';

  @override
  String get habitEditorCreateAction => 'Gewoonte aanmaken';

  @override
  String get habitEditorCreatedToast => 'Gewoonte aangemaakt';

  @override
  String get habitEditorCreateTitle => 'Nieuwe gewoonte';

  @override
  String get habitEditorEditTitle => 'Gewoonte bewerken';

  @override
  String get habitEditorExampleBloodPressure => 'bloeddruk meten';

  @override
  String get habitEditorExampleMedication => 'medicijnen innemen';

  @override
  String get habitEditorExamplesHint =>
      'Tik op een voorbeeld om ermee te beginnen – het bijbehorende signaal wordt meteen aangevinkt.';

  @override
  String get habitEditorExampleSteps => '6.000 stappen';

  @override
  String get habitEditorExampleStrength => 'functionele krachttraining';

  @override
  String get habitEditorManualRowCaption =>
      'je legt het vast op de Gewoontes-pagina';

  @override
  String get habitEditorManualRowTitle => 'Ik vink het zelf af';

  @override
  String get habitEditorNameHeading => 'Wat wil je blijven doen?';

  @override
  String get habitEditorNameSubtitle =>
      'Noem het zoals je wilt – zo staat het op je Gewoontes-pagina.';

  @override
  String get habitEditorNotifyCaption =>
      'Eén melding per dag als signalen de gewoonte afronden';

  @override
  String get habitEditorNotifyTitle => 'Melding bij automatisch afvinken';

  @override
  String get habitEditorPickerEmpty => 'Niets gevonden';

  @override
  String get habitEditorPickerHealth => 'Gezondheidsgegevens';

  @override
  String get habitEditorPickerMeasurables => 'Meetwaarden';

  @override
  String get habitEditorPickerSearchHint =>
      'Zoek meetwaarden, gezondheidsgegevens, workouts';

  @override
  String get habitEditorPickerTitle => 'Signaal toevoegen';

  @override
  String get habitEditorPickerWorkouts => 'Workouts';

  @override
  String get habitEditorRuleAnyEntry => 'Een invoer';

  @override
  String get habitEditorRuleAnyReading => 'Een meting';

  @override
  String get habitEditorRuleAnyWorkout => 'Een workout';

  @override
  String get habitEditorRuleAtLeast => 'minstens';

  @override
  String get habitEditorRuleAtMost => 'hoogstens';

  @override
  String get habitEditorRuleDailyAtLeast => 'Per dag ≥';

  @override
  String get habitEditorRuleDailyAtMost => 'Per dag ≤';

  @override
  String get habitEditorRuleDistance => 'Afstand';

  @override
  String get habitEditorRuleDuration => 'Duur';

  @override
  String get habitEditorRuleEnergy => 'Energie';

  @override
  String get habitEditorRuleTotalAtLeast => 'Minstens';

  @override
  String get habitEditorRuleTotalAtMost => 'Hoogstens';

  @override
  String get habitEditorSectionSettings => 'Instellingen';

  @override
  String get habitEditorSignalsHeading => 'Hoe weten we dat het gedaan is?';

  @override
  String get habitEditorSignalsSubtitle =>
      'Vastgelegde gegevens kunnen deze gewoonte voor je afvinken.';

  @override
  String habitEditorStepProgress(int step, int total) {
    return 'Stap $step van $total';
  }

  @override
  String get habitEditorThresholdRequired =>
      'Vul een waarde in voor deze regel';

  @override
  String get habitEditorValueBasisEither => 'Een van beide';

  @override
  String get habitEditorValueBasisLabel => 'Vergelijk de drempel met';

  @override
  String get habitEditorValueBasisSevenDayAverage => '7-daags gemiddelde';

  @override
  String get habitEditorValueBasisToday => 'Vandaag';

  @override
  String get habitHealthBloodPressureDiastolic => 'Diastolische bloeddruk';

  @override
  String get habitHealthBloodPressureSystolic => 'Systolische bloeddruk';

  @override
  String get habitHealthBodyFat => 'Lichaamsvet';

  @override
  String get habitHealthBodyMassIndex => 'Body mass index';

  @override
  String get habitHealthDistance => 'Afstand';

  @override
  String get habitHealthFlightsClimbed => 'Verdiepingen beklommen';

  @override
  String get habitHealthHeartRateVariability => 'Hartslagvariabiliteit';

  @override
  String get habitHealthRestingHeartRate => 'Rusthartslag';

  @override
  String get habitHealthSleepAsleep => 'Slaap';

  @override
  String get habitHealthSleepAwake => 'Wakker in bed';

  @override
  String get habitHealthSleepDeep => 'Diepe slaap';

  @override
  String get habitHealthSleepInBed => 'Tijd in bed';

  @override
  String get habitHealthSleepLight => 'Lichte slaap';

  @override
  String get habitHealthSleepRem => 'REM-slaap';

  @override
  String get habitHealthSteps => 'Stappen';

  @override
  String get habitHealthWalkingHeartRate => 'Hartslag bij wandelen';

  @override
  String get habitHealthWeight => 'Gewicht';

  @override
  String habitHeatmapDaySemantic(String date, int done, int total) {
    return '$date, $done van $total klaar';
  }

  @override
  String get habitLogOtherDayHint => 'Wacht om een andere dag in te loggen';

  @override
  String get habitMedicineDescription =>
      'Vastgelegd als ingenomen of overgeslagen, zonder reeks. Meldingen noemen het nooit.';

  @override
  String get habitMedicineLabel => 'Dit is een medicijn';

  @override
  String habitMedicineLateBody(String day) {
    return 'Telt voor $day. Open Lotti om te zien waar het om gaat.';
  }

  @override
  String get habitMedicineOpenToday => 'Vandaag niet vastgelegd';

  @override
  String get habitMedicineReminderBody =>
      'Open Lotti om te zien waar het om gaat.';

  @override
  String get habitMedicineReminderTitle => 'Een herinnering van jezelf';

  @override
  String get habitMedicineSkipped => 'Overgeslagen';

  @override
  String get habitMedicineSkippedToday => 'Vandaag overgeslagen';

  @override
  String get habitMedicineSource => 'Medicijn';

  @override
  String get habitMedicineTaken => 'Ingenomen';

  @override
  String get habitMedicineTakenToday => 'Vandaag ingenomen';

  @override
  String get habitNotRecordedLabel => 'Niet geregistreerd';

  @override
  String get habitPriorityLabel => 'Prioriteit';

  @override
  String habitReflectInGoal(String goal) {
    return 'Reflecteer op deze dag in $goal';
  }

  @override
  String get habitsAboveGoal => 'Op het spoor';

  @override
  String habitsActiveHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actieve gewoonten',
      one: '1 actieve gewoonte',
    );
    return '$_temp0';
  }

  @override
  String get habitsAllDoneToday => 'Alles klaar vandaag';

  @override
  String get habitsChartUseDynamicBaseline => 'Dynamische basislijn gebruiken';

  @override
  String get habitsChartUseZeroBaseline => 'Nulbasislijn gebruiken';

  @override
  String get habitsCompletedHeader => 'Voltooid';

  @override
  String get habitsCompletionRateTitle => 'Afrondingspercentage';

  @override
  String get habitsConsistencyTitle => 'Samenhang';

  @override
  String habitsDayFailedPercent(int percent) {
    return '$percent% geregistreerd mislukt';
  }

  @override
  String habitsDaySkippedPercent(int percent) {
    return '$percent% overgeslagen';
  }

  @override
  String habitsDaySuccessfulPercent(int percent) {
    return '$percent% succesvol';
  }

  @override
  String get habitsDoneTodayLabel => 'Vandaag voltooide gewoonten';

  @override
  String get habitSectionOptionsTitle => 'Opties';

  @override
  String get habitsFilterAll => 'Alle';

  @override
  String get habitsFilterCompleted => 'Klaar';

  @override
  String get habitsFilterOpenNow => 'Te doen';

  @override
  String get habitsFilterPendingLater => 'Later';

  @override
  String get habitsGoalLineLabel => 'Doel';

  @override
  String get habitsHeatmapEmpty =>
      'Voeg een gewoonte toe om uw consistentie te bouwen';

  @override
  String get habitsHeatmapLess => 'Minder';

  @override
  String get habitsHeatmapMore => 'Meer';

  @override
  String get habitSheetAutoCompletedBanner =>
      'Automatisch afgerond – de gegevens staan erin. Voeg een opmerking toe of sla gewoon op.';

  @override
  String get habitShowAlertAtLabel => 'Alert tonen op';

  @override
  String get habitShowFromLabel => 'Tonen van';

  @override
  String get habitSignalAnyEntry => 'elke invoer';

  @override
  String get habitSignalAnyReading => 'elke meting';

  @override
  String get habitSignalAnyWorkout => 'elke workout';

  @override
  String get habitSignalHabitDone => 'gewoonte gedaan';

  @override
  String get habitSignalRecordOther => 'Anders';

  @override
  String habitSignalSevenDayAverage(String value) {
    return '7-daags gemiddelde: $value';
  }

  @override
  String habitSignalStatusDone(String target) {
    return '$target · gedaan';
  }

  @override
  String habitSignalStatusNotYet(String target) {
    return '$target · nog niet';
  }

  @override
  String habitSignalStatusSoFar(String target, String value) {
    return '$target · $value tot nu toe';
  }

  @override
  String habitSignalToday(String value) {
    return 'vandaag: $value';
  }

  @override
  String get habitSignalTodayLogged => 'vandaag: vastgelegd';

  @override
  String get habitSignalTodayNone => 'vandaag: —';

  @override
  String habitsLaggardHint(String habit, int kept, int active) {
    return '$habit  — kept  $kept van $active';
  }

  @override
  String get habitsOpenHeader => 'Nu te doen';

  @override
  String get habitsPendingLaterHeader => 'Later vandaag';

  @override
  String habitsPointsToGoal(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pts to goal',
      one: '1 pt tot doel',
    );
    return '$_temp0';
  }

  @override
  String get habitsRecordButton => 'Registreren';

  @override
  String get habitsRollingAverageLabel => '7-daags Ø';

  @override
  String get habitsStartStreakToday => 'Begin vandaag met een streak';

  @override
  String habitsStreakLongCount(int count) {
    return '$count op een 7-daagse streep';
  }

  @override
  String habitsStreakShortCount(int count) {
    return '$count op een 3-daagse streep';
  }

  @override
  String get habitsTapForBreakdown => 'Tik op een dag voor de instorting';

  @override
  String habitsToGoCount(int count) {
    return '$count om te gaan';
  }

  @override
  String habitStreakDaysSemantic(int count) {
    return '$count-dagstreak';
  }

  @override
  String get habitsVsPreviousWeek => 'vs vorige week';

  @override
  String get habitUnitKilocalories => 'kcal';

  @override
  String get habitUnitKilometres => 'km';

  @override
  String get habitUnitMinutes => 'min';

  @override
  String get helpMenuCommandPalette => 'Commandopalet...';

  @override
  String get helpMenuKeyboardShortcuts => 'Sneltoetsen...';

  @override
  String get helpMenuTitle => 'Hulp';

  @override
  String get historyCustomRangeEndTitle => 'Einddatum';

  @override
  String historyCustomRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get historyCustomRangeStartTitle => 'Begindatum';

  @override
  String get historyDeleteConfirmAction => 'Verwijderen';

  @override
  String get historyDeleteConfirmMessage =>
      'Dit bezoek wordt definitief verwijderd. Het item zelf blijft zoals het is.';

  @override
  String get historyDeleteConfirmTitle => 'Uit geschiedenis verwijderen?';

  @override
  String get historyDeleteTooltip => 'Uit geschiedenis verwijderen';

  @override
  String get historyEmptyHint =>
      'Taken, items en projecten die je opent, verschijnen hier.';

  @override
  String get historyEmptyTitle => 'Nog niets hier';

  @override
  String get historyEntityGone => 'Niet meer beschikbaar';

  @override
  String get historyLoadError => 'Je geschiedenis kon niet worden geladen.';

  @override
  String get historyNoMatchesHint =>
      'Probeer een andere zoekopdracht of een langere periode.';

  @override
  String get historyNoMatchesTitle => 'Geen resultaten';

  @override
  String get historyRangeAllTime => 'Alles';

  @override
  String get historyRangeCustom => 'Aangepast';

  @override
  String get historyRangeLast30Days => '30 dagen';

  @override
  String get historyRangeLast7Days => '7 dagen';

  @override
  String get historyRangeLast90Days => '90 dagen';

  @override
  String get historySearchHint => 'Geschiedenis doorzoeken';

  @override
  String historyTimestampToday(String time) {
    return 'Vandaag, $time';
  }

  @override
  String historyTimestampYesterday(String time) {
    return 'Gisteren, $time';
  }

  @override
  String get historyTitle => 'Geschiedenis';

  @override
  String get historyUntitled => 'Zonder titel';

  @override
  String get homeWidgetHabits => 'Gewoontes vandaag';

  @override
  String homeWidgetMore(int count) {
    return '+$count meer';
  }

  @override
  String get homeWidgetNoHabits => 'Geen gewoontes vandaag';

  @override
  String get homeWidgetNote => 'Notitie';

  @override
  String get homeWidgetNothingDue => 'Niets vervalt vandaag';

  @override
  String get homeWidgetOff => 'Zet widgets aan in Lotti';

  @override
  String get homeWidgetOverdue => 'Te laat';

  @override
  String get homeWidgetPhoto => 'Foto';

  @override
  String get homeWidgetStale => 'Open Lotti om te vernieuwen';

  @override
  String get homeWidgetTask => 'Taak';

  @override
  String get homeWidgetTasksDue => 'Vervallende taken';

  @override
  String get homeWidgetToday => 'Vandaag';

  @override
  String get homeWidgetVoice => 'Spraak';

  @override
  String get imageGenerationError => 'Kon afbeelding niet aanmaken';

  @override
  String get imageGenerationGenerating => 'Afbeelding aanmaken...';

  @override
  String get imageGenerationProviderRejectedTitle =>
      'De image provider heeft dit verzoek afgewezen';

  @override
  String imageGenerationWithReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gebruik $count referentieafbeeldingen',
      one: '1 referentieafbeelding gebruiken',
      zero: 'Geen referentieafbeeldingen',
    );
    return '$_temp0';
  }

  @override
  String get imagePromptGenerationCardTitle => 'AI-afbeeldingsprompt';

  @override
  String get imagePromptGenerationCopiedSnackbar =>
      'Afbeeldingsprompt gekopieerd naar klembord';

  @override
  String get imagePromptGenerationCopyButton => 'Prompt kopiëren';

  @override
  String get imagePromptGenerationCopyTooltip =>
      'Afbeeldingsprompt naar klembord kopiëren';

  @override
  String get imagePromptGenerationExpandTooltip => 'Volledige prompt tonen';

  @override
  String get imagePromptGenerationFullPromptLabel =>
      'Volledige afbeeldingsprompt:';

  @override
  String get images => 'Afbeeldingen';

  @override
  String get imageViewerDownloadFailed => 'Kon afbeelding niet opslaan';

  @override
  String get imageViewerDownloadingTooltip => 'Afbeelding opslaan';

  @override
  String get imageViewerDownloadPermissionDenied => 'Fototoegang geweigerd';

  @override
  String imageViewerDownloadSaved(String fileName) {
    return 'Opgeslagen $fileName';
  }

  @override
  String get imageViewerDownloadSavedToGallery => 'Opgeslagen in foto\'s';

  @override
  String get imageViewerDownloadTooltip => 'Afbeelding downloaden';

  @override
  String get imageViewerNextTooltip => 'Volgende afbeelding';

  @override
  String get imageViewerPreviousTooltip => 'Vorige afbeelding';

  @override
  String get inactiveLabel => 'Inactief';

  @override
  String get inactiveSwitchDescription =>
      'Kan worden gekozen voor nieuwe items wanneer op';

  @override
  String get inferenceProfileAudioPostProcessing => 'Audio-nabewerking';

  @override
  String get inferenceProfileAudioPostProcessingUsesThinking =>
      'Gebruikt het standaardmodel als er niets is ingesteld';

  @override
  String get inferenceProfileChat => 'Chatmodel';

  @override
  String get inferenceProfileChatUsesThinking =>
      'Gebruikt het standaardmodel als er niets is ingesteld';

  @override
  String get inferenceProfileChooseModelTitle => 'Kies een model';

  @override
  String get inferenceProfileChooseTitle => 'Kies een inferentieprofiel';

  @override
  String get inferenceProfileCreateTitle => 'Profiel aanmaken';

  @override
  String get inferenceProfileDefaultModelHelper =>
      'Agents draaien op dit model. Chat en audionabewerking gebruiken het als ze leeg blijven.';

  @override
  String get inferenceProfileDescriptionLabel => 'Omschrijving';

  @override
  String get inferenceProfileDesktopOnly => 'Alleen bureaublad';

  @override
  String get inferenceProfileDesktopOnlyDescription =>
      'Alleen beschikbaar op desktopplatforms (bv. voor lokale modellen)';

  @override
  String inferenceProfileDetailLoadError(String error) {
    return 'Kon profiel niet laden: $error';
  }

  @override
  String get inferenceProfileDetailNotFound => 'Profiel niet gevonden';

  @override
  String get inferenceProfileEditTitle => 'Profiel bewerken';

  @override
  String get inferenceProfileImageGeneration => 'Afbeeldingsgeneratie';

  @override
  String get inferenceProfileImageRecognition => 'Beeldherkenning';

  @override
  String get inferenceProfileModelUnavailable =>
      'Model niet beschikbaar . . zijn provider kan zijn verwijderd';

  @override
  String get inferenceProfileNameLabel => 'Profielnaam';

  @override
  String get inferenceProfileNameRequired => 'Een profielnaam is vereist';

  @override
  String get inferenceProfilePinnedHostHelper =>
      'Wanneer ingesteld, alleen dit apparaat automatisch-runs gevolggeving voor gesynchroniseerde audio-items die dit profiel gebruiken.';

  @override
  String get inferenceProfilePinnedHostLabel => 'Gepind apparaat';

  @override
  String get inferenceProfilePinnedHostNoEligibleNodes =>
      'Geen bekende apparaten adverteren de providers die dit profiel gebruikt. Open Sync knooppuntinstellingen op het doelapparaat.';

  @override
  String get inferenceProfilePinnedHostNoneHelper =>
      'Gesynchroniseerde audio-items worden niet automatisch getranscribeerd wanneer geen apparaat is gepind.';

  @override
  String get inferenceProfilePinnedHostNoneLabel =>
      'Niet gepind (geen autotrigger)';

  @override
  String get inferenceProfilePinnedHostThisDeviceSuffix => ' (dit apparaat)';

  @override
  String get inferenceProfileReadAloud => 'Voorlezen';

  @override
  String get inferenceProfileReadAloudHint =>
      'Gebruikt de stem op het apparaat als er niets is gekozen';

  @override
  String get inferenceProfileSelectModel => 'Kies een model...';

  @override
  String get inferenceProfileSelectProfile => 'Kies een profiel...';

  @override
  String get inferenceProfilesEmpty => 'Nog geen gevolgtrekkingensprofielen';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Afbeeldingsanalyse';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Afbeeldingsanalyse (taakcontext)';

  @override
  String inferenceProfileSkillModelRequired(String slotName) {
    return 'Vereist $slotName in te stellen model';
  }

  @override
  String get inferenceProfileSkillsSection => 'Geautomatiseerde vaardigheden';

  @override
  String get inferenceProfileSkillSummarizeRecording =>
      'Samenvatting van opname';

  @override
  String get inferenceProfileSkillTranscribe => 'Audiotranscriptie';

  @override
  String get inferenceProfileSkillTranscribeTaskContext =>
      'Transcriptie (taakcontext)';

  @override
  String inferenceProfileSkillUsesModel(String slotName) {
    return 'Gebruikt de plek $slotName';
  }

  @override
  String get inferenceProfilesTitle => 'Inferentieprofielen';

  @override
  String get inferenceProfileThinkBeforeAnswering =>
      'Nadenken voor het antwoord';

  @override
  String get inferenceProfileThinkBeforeAnsweringDescription =>
      'Het model denkt eerst over het probleem na: grondigere antwoorden, maar trager en meer tokens.';

  @override
  String get inferenceProfileThinking => 'Standaardmodel';

  @override
  String get inferenceProfileThinkingHighEnd => 'High-end model';

  @override
  String get inferenceProfileThinkingLevel => 'Denkniveau';

  @override
  String get inferenceProfileThinkingRequired =>
      'Een standaardmodel is vereist';

  @override
  String get inferenceProfileTranscription => 'Transcriptie';

  @override
  String get inferenceProfileUnavailable =>
      'Inferentieprofiel niet beschikbaar';

  @override
  String get inputDataTypeAudioFilesDescription =>
      'Gebruik audiobestanden als invoer';

  @override
  String get inputDataTypeAudioFilesName => 'Audiobestanden';

  @override
  String get inputDataTypeImagesDescription =>
      'Afbeeldingen als invoer gebruiken';

  @override
  String get inputDataTypeImagesName => 'Afbeeldingen';

  @override
  String get inputDataTypeTaskDescription =>
      'Gebruik de huidige taak als invoer';

  @override
  String get inputDataTypeTaskName => 'Taak';

  @override
  String get inputDataTypeTasksListDescription =>
      'Een lijst van taken als invoer gebruiken';

  @override
  String get inputDataTypeTasksListName => 'Takenlijst';

  @override
  String get insightsChartCompareCaption => 'Deze periode vs. de vorige';

  @override
  String get insightsChartCompareCaptionPartial =>
      'Deze periode tot dusver vs. de vorige';

  @override
  String get insightsChartCompareHint =>
      'Vergelijking weergegeven in onderstaande tabel';

  @override
  String get insightsChartCumulativeCaption => 'Totaal over het bereik lopen';

  @override
  String get insightsChartCumulativeShort =>
      'Nog niet genoeg dagen voor een hardlooptotaal';

  @override
  String get insightsChartDailyCaption => 'Tijd per dag';

  @override
  String get insightsChartHourlyCaption => 'Tijd per uur';

  @override
  String get insightsChartPerDay => 'Per dag';

  @override
  String get insightsChartPerHour => 'Per uur';

  @override
  String get insightsChartPerWeek => 'Per week';

  @override
  String get insightsChartRunningTotal => 'Totaal';

  @override
  String get insightsChartTitle => 'Tijd per categorie';

  @override
  String get insightsChartWeeklyCaption => 'Tijd per week';

  @override
  String get insightsChooseFocusCategories => 'Kies focuscategorieën';

  @override
  String get insightsCompare => 'Vergelijken';

  @override
  String get insightsCompareFullPeriod => 'volledige periode';

  @override
  String get insightsComparePrevious => 'Vorige';

  @override
  String get insightsCompareSameDays => 'dezelfde dagen';

  @override
  String get insightsCompareTooltip => 'Vergelijk met de vorige periode';

  @override
  String get insightsCompareVs => 'vs';

  @override
  String get insightsDeletedCategory => 'Verwijderde categorie';

  @override
  String get insightsDeltaNew => 'nieuw';

  @override
  String get insightsEmptyBody =>
      'Tijd die je bijhoudt bij inzendingen en taken zal hier verschijnen.';

  @override
  String get insightsEmptyChart => 'Geen gegevens in dit bereik';

  @override
  String get insightsEmptyPreviousPeriod => 'De vorige periode tonen';

  @override
  String get insightsEmptyShowYear => 'Bekijk dit jaar';

  @override
  String get insightsEmptyTitle => 'Geen getraceerde tijd in dit bereik';

  @override
  String get insightsFocusCategoriesEmpty => 'Nog geen actieve categorieën.';

  @override
  String get insightsFocusCategoriesTitle => 'Focuscategorieën';

  @override
  String get insightsKpiFocus => 'FOCUS';

  @override
  String get insightsKpiFocusHelp => 'Categorieën die je bekijkt';

  @override
  String get insightsKpiOther => 'OVERIGE';

  @override
  String get insightsKpiOtherHelp => 'Al het andere';

  @override
  String insightsKpiTopCategory(String category, String share) {
    return 'Meest op $category · $share';
  }

  @override
  String get insightsKpiTotal => 'TOTAAL';

  @override
  String get insightsLoadError => 'Kon tijdgegevens niet laden';

  @override
  String get insightsOtherCategories => 'Overige gevallen';

  @override
  String get insightsPartialWeek => 'gedeeltelijke week';

  @override
  String get insightsPeriodDay => 'Dag';

  @override
  String get insightsPeriodJump => 'Naar een datum springen';

  @override
  String get insightsPeriodMonth => 'Maand';

  @override
  String get insightsPeriodNext => 'Volgende periode';

  @override
  String get insightsPeriodPrevious => 'Vorige periode';

  @override
  String get insightsPeriodQuarter => 'Kwartaal';

  @override
  String get insightsPeriodToDateSuffix => 'tot dusver';

  @override
  String get insightsPeriodWeek => 'Week';

  @override
  String get insightsPeriodYear => 'Jaar';

  @override
  String get insightsRangeMonthToDate => 'Deze maand tot nu toe';

  @override
  String get insightsRangeMtd => 'Deze maand';

  @override
  String get insightsRangeYearToDate => 'Tot dusver dit jaar';

  @override
  String get insightsRangeYtd => 'Dit jaar';

  @override
  String get insightsRefreshError => 'Kon niet vernieuwen';

  @override
  String get insightsTableAvgPerDay => 'GEM./DAG';

  @override
  String get insightsTableCategory => 'CATEGORIE';

  @override
  String get insightsTableCompareNote => 'Verandering is vs de vorige periode';

  @override
  String get insightsTableCurrent => 'HUIDIGE';

  @override
  String get insightsTableDelta => 'Verschil';

  @override
  String get insightsTablePrevious => 'VORIGE';

  @override
  String get insightsTableShare => 'AANDEEL';

  @override
  String get insightsTableTotal => 'TOTAAL';

  @override
  String get insightsTimeAnalysisTitle => 'Tijdsanalyse';

  @override
  String get insightsUncategorized => 'Niet-gecategoriseerd';

  @override
  String get journalCopyImageLabel => 'Afbeelding kopiëren';

  @override
  String get journalDateFromLabel => 'Datum van:';

  @override
  String get journalDateInvalid => 'Ongeldige datumbereik';

  @override
  String get journalDateLabel => 'Datum';

  @override
  String get journalDateNowButton => 'Nu';

  @override
  String get journalDateSaveButton => 'Opslaan';

  @override
  String get journalDateTimeRangeTitle => 'Datum & tijd';

  @override
  String get journalDateToLabel => 'Datum tot:';

  @override
  String get journalDeleteConfirm => 'Ja, verwijder dit item';

  @override
  String get journalDeleteFailed =>
      'Het item kon niet worden verwijderd — probeer het opnieuw';

  @override
  String get journalDeleteHint => 'item verwijderen';

  @override
  String get journalDeleteQuestion => 'Wil je dit journaalitem verwijderen?';

  @override
  String get journalDurationLabel => 'Duur';

  @override
  String get journalEndDateLabel => 'Einddatum';

  @override
  String get journalEndsAnotherDayHint => 'Kies een aparte einddatum';

  @override
  String get journalEndsAnotherDayLabel => 'Eindigt op een andere dag';

  @override
  String get journalEndTimeLabel => 'Eindtijd';

  @override
  String get journalEntryExpandLabel => 'Item uitklappen';

  @override
  String get journalFilterEntryTypesTitle => 'Typen invoer';

  @override
  String get journalFilterFlagged => 'Gevlagd';

  @override
  String get journalFilterPrivate => 'Privé';

  @override
  String get journalFilterShowTitle => 'Tonen';

  @override
  String get journalFilterStarred => 'Met ster';

  @override
  String get journalFilterTitle => 'Journaal filteren';

  @override
  String get journalHideLinkHint => 'Verwijzing verbergen';

  @override
  String get journalHideMapHint => 'Kaart verbergen';

  @override
  String get journalLinkedEntriesActivityFilterAudio => 'Audio';

  @override
  String get journalLinkedEntriesActivityFilterCode => 'Code';

  @override
  String get journalLinkedEntriesActivityFilterImages => 'Afbeeldingen';

  @override
  String get journalLinkedEntriesActivityFilterTimer => 'Timer';

  @override
  String get journalLinkedEntriesActivityFilterVideos => 'Video\'s';

  @override
  String get journalLinkedEntriesFilterModalTitle => 'Filteren & sorteren';

  @override
  String get journalLinkedEntriesShowFlaggedOnly =>
      'Alleen gemarkeerde items tonen';

  @override
  String get journalLinkedEntriesShowHidden => 'Verborgen items tonen';

  @override
  String get journalLinkedEntriesSortLabel => 'Sorteren op';

  @override
  String get journalLinkedEntriesSortNewestFirst => 'Eerst nieuwste';

  @override
  String get journalLinkedEntriesSortOldestFirst => 'Oudste eerst';

  @override
  String get journalLinkedFromLabel => 'Gekoppeld vanuit:';

  @override
  String get journalLinkFromHint => 'Link van';

  @override
  String get journalLinkToHint => 'Link naar';

  @override
  String journalOvernightNextDay(String date) {
    return 'Einde $date (volgende dag)';
  }

  @override
  String get journalPrivateTooltip => 'uitsluitend privé';

  @override
  String get journalSearchHint => 'Zoekdagboek...';

  @override
  String get journalSetEndDateTimeNowSemantic =>
      'Einddatum en tijd instellen op nu';

  @override
  String get journalSetStartDateTimeNowSemantic =>
      'Begindatum en -tijd instellen op nu';

  @override
  String get journalShareHint => 'Delen';

  @override
  String get journalShowLinkHint => 'Verwijzing tonen';

  @override
  String get journalShowMapHint => 'Kaart tonen';

  @override
  String get journalStartDateLabel => 'Begindatum';

  @override
  String get journalStartTimeLabel => 'Begintijd';

  @override
  String get journalTodayButton => 'Vandaag';

  @override
  String get journalToggleFlaggedTitle => 'Gevlagd';

  @override
  String get journalTogglePrivateTitle => 'Privé';

  @override
  String get journalToggleStarredTitle => 'Favoriet';

  @override
  String get journalUnlinkConfirm => 'Ja, ontkoppel dit item';

  @override
  String get journalUnlinkHint => 'Verbinding verbreken';

  @override
  String get journalUnlinkQuestion =>
      'Weet u zeker dat u dit item wilt losmaken?';

  @override
  String get keyboardCommandActivate => 'Gericht item activeren';

  @override
  String get keyboardCommandCategoryCreation => 'Aanmaken';

  @override
  String get keyboardCommandCategoryEditing => 'Bewerken';

  @override
  String get keyboardCommandCategoryGeneral => 'Algemeen';

  @override
  String get keyboardCommandCategoryListsAndControls => 'Lijsten en controles';

  @override
  String get keyboardCommandCategoryNavigation => 'Navigatie';

  @override
  String get keyboardCommandCategoryView => 'Beeld';

  @override
  String get keyboardCommandCreateInContext => 'In huidige weergave aanmaken';

  @override
  String get keyboardCommandFocusSearch => 'Focus zoeken';

  @override
  String get keyboardCommandMoveDown =>
      'Gerichte item naar beneden verplaatsen';

  @override
  String get keyboardCommandMoveUp => 'Gerichte item omhoog verplaatsen';

  @override
  String keyboardCommandNavigate(String destination) {
    return 'Ga naar $destination';
  }

  @override
  String get keyboardCommandNextRegion => 'Volgende paneel focussen';

  @override
  String get keyboardCommandOpenPalette => 'Open commandopalet';

  @override
  String get keyboardCommandPageDown => 'Eén pagina omlaag verplaatsen';

  @override
  String get keyboardCommandPageUp => 'Eén pagina omhoog verplaatsen';

  @override
  String get keyboardCommandPreviousRegion => 'Vorig paneel focussen';

  @override
  String get keyboardCommandRefresh => 'Huidige weergave vernieuwen';

  @override
  String get keyboardCommandRename => 'Gerichte item hernoemen';

  @override
  String get keyboardCommandSelectFirst => 'Eerste item selecteren';

  @override
  String get keyboardCommandSelectLast => 'Laatste item selecteren';

  @override
  String get keyboardCommandSelectNext => 'Volgende item selecteren';

  @override
  String get keyboardCommandSelectPrevious => 'Vorige item selecteren';

  @override
  String get keyboardCommandToggle => 'Gericht item aan/uit';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyArrowDown => 'Pijl omlaag';

  @override
  String get keyboardKeyArrowLeft => 'Pijl links';

  @override
  String get keyboardKeyArrowRight => 'Pijl rechts';

  @override
  String get keyboardKeyArrowUp => 'Pijl omhoog';

  @override
  String get keyboardKeyControl => 'Ctrl';

  @override
  String get keyboardKeyDelete => 'Verwijderen';

  @override
  String get keyboardKeyEnd => 'Einde';

  @override
  String get keyboardKeyEnter => 'Enter';

  @override
  String get keyboardKeyEscape => 'Esc';

  @override
  String get keyboardKeyHome => 'Home';

  @override
  String get keyboardKeyMinus => 'Min';

  @override
  String get keyboardKeyOr => 'of';

  @override
  String get keyboardKeyPageDown => 'Pagina omlaag';

  @override
  String get keyboardKeyPageUp => 'Pagina omhoog';

  @override
  String get keyboardKeyPlus => 'Plus';

  @override
  String get keyboardKeyShift => 'Shift';

  @override
  String get keyboardKeySpace => 'Spatie';

  @override
  String get keyboardResizeDividerLabel => 'Deelvensters vergroten/verkleinen';

  @override
  String keyboardResizeDividerValue(int value, int min, int max) {
    return 'Panelen aanpassen, $value pixels. Bereik $min tot $max pixels.';
  }

  @override
  String get keyboardShortcutsNoResults =>
      'Geen sneltoetsen gevonden voor je zoekopdracht';

  @override
  String get keyboardShortcutsSearchHint => 'Sneltoetsen zoeken...';

  @override
  String get keyboardShortcutsSubtitle =>
      'Elke desktop commando en de huidige toetsenbord combinatie.';

  @override
  String get keyboardShortcutsTitle => 'Sneltoetsen';

  @override
  String knowledgeGraphAgeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen geleden',
      one: '1 dag geleden',
    );
    return '$_temp0';
  }

  @override
  String knowledgeGraphAgeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maanden geleden',
      one: '1 maand geleden',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeToday => 'vandaag';

  @override
  String knowledgeGraphAgeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weken geleden',
      one: '1 week geleden',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeYesterday => 'gisteren';

  @override
  String get knowledgeGraphBack => 'Terug';

  @override
  String get knowledgeGraphCloseDetails => 'Details sluiten';

  @override
  String get knowledgeGraphDensity => 'Dichtheid';

  @override
  String get knowledgeGraphDensityBalanced => 'Gebalanceerd';

  @override
  String get knowledgeGraphDensityCalm => 'Rustig';

  @override
  String get knowledgeGraphDensityExplore => 'Verkennen';

  @override
  String get knowledgeGraphEmpty => 'Nog geen links te verkennen';

  @override
  String get knowledgeGraphEntryLoadError => 'Kon dit item niet laden';

  @override
  String get knowledgeGraphEntryNotFound => 'Niet gevonden';

  @override
  String get knowledgeGraphError => 'Kon de kennisgrafiek niet laden';

  @override
  String get knowledgeGraphFilterCategories => 'Categorieën';

  @override
  String get knowledgeGraphFilterRecency => 'Recentheid';

  @override
  String get knowledgeGraphFilterRelations => 'Relaties';

  @override
  String get knowledgeGraphFilters => 'Filters';

  @override
  String get knowledgeGraphFilterTaskStatus => 'Taakstatus';

  @override
  String get knowledgeGraphFilterTypes => 'Typen';

  @override
  String get knowledgeGraphForward => 'Vooruit';

  @override
  String get knowledgeGraphLast30Days => 'Afgelopen 30 dagen';

  @override
  String get knowledgeGraphLast7Days => 'Afgelopen 7 dagen';

  @override
  String get knowledgeGraphLast90Days => 'Afgelopen 90 dagen';

  @override
  String knowledgeGraphLinkedSection(int count) {
    return 'GELINKEERD $count';
  }

  @override
  String get knowledgeGraphMoreBelow => 'Meer hieronder';

  @override
  String get knowledgeGraphMoreLinks => 'meer links';

  @override
  String knowledgeGraphNodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nodes',
      one: '1 knoop',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphNodeTypeAiSummary => 'Samenvatting van de AI';

  @override
  String get knowledgeGraphNodeTypeAudioNote => 'Geluidsnotitie';

  @override
  String get knowledgeGraphNodeTypeChecklist => 'Checklist';

  @override
  String get knowledgeGraphNodeTypeChecklistItem => 'Controlelijst-item';

  @override
  String get knowledgeGraphNodeTypeNote => 'Opmerking';

  @override
  String get knowledgeGraphNodeTypePhoto => 'Foto';

  @override
  String get knowledgeGraphNodeTypeProject => 'Project';

  @override
  String get knowledgeGraphNodeTypeRating => 'Waardering';

  @override
  String get knowledgeGraphNodeTypeTask => 'Taak';

  @override
  String get knowledgeGraphOneHop => '1 stap';

  @override
  String get knowledgeGraphOpenDetails => 'Open details';

  @override
  String get knowledgeGraphOpenPhoto => 'Foto op volledig scherm bekijken';

  @override
  String knowledgeGraphPhotosSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'FOTO\'S · $count',
      one: 'FOTO · 1',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphRecenter => 'Recent';

  @override
  String get knowledgeGraphRecentToOlder => 'recent → ouder';

  @override
  String get knowledgeGraphRelationAiSource => 'AI bron';

  @override
  String get knowledgeGraphRelationAssociation => 'Gekoppeld item';

  @override
  String get knowledgeGraphRelationChecklist => 'checklist';

  @override
  String get knowledgeGraphRelationInProject => 'in project';

  @override
  String get knowledgeGraphRelationLinkedTask => 'verbonden taak';

  @override
  String get knowledgeGraphRelationNoteLog => 'notitie / log';

  @override
  String get knowledgeGraphRelationRating => 'rating';

  @override
  String get knowledgeGraphSummarySection => 'SAMENVATTING';

  @override
  String get knowledgeGraphTitle => 'Kennisgrafiek';

  @override
  String get knowledgeGraphTooltip => 'Verkennen van links';

  @override
  String get knowledgeGraphTopologyOverview => 'Topologieoverzicht';

  @override
  String get knowledgeGraphTwoHops => '2 stappen';

  @override
  String get knowledgeGraphViewConnections => 'Verbindingen';

  @override
  String get knowledgeGraphViewGraph => 'Grafiek';

  @override
  String knowledgeGraphWalkHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nodes',
      one: '1 knoop',
    );
    return 'Tik op een knooppunt om te lopen · $_temp0';
  }

  @override
  String get linkBlocksCycleErrorMessage =>
      'Dit zou een blokkeringscyclus maken – kies een andere taak.';

  @override
  String linkCreatedMessage(String relation, String title) {
    return '$relation: $title';
  }

  @override
  String get linkCreatedUndo => 'Ongedaan maken';

  @override
  String get linkCreateFailedMessage =>
      'De koppeling kon niet worden gemaakt. Probeer het opnieuw.';

  @override
  String get linkedTaskImageBadge => 'Van verbonden taak';

  @override
  String get linkedTasksAdd => 'Gekoppelde taak toevoegen';

  @override
  String get linkedTasksAddHint =>
      'Geef een nieuwe taak een naam of zoek er een';

  @override
  String get linkedTasksAddTitle => 'Wat is de taak?';

  @override
  String linkedTasksAlreadyLinked(String relation) {
    return 'Al gekoppeld · $relation';
  }

  @override
  String get linkedTasksCreated => 'Aangemaakt en gekoppeld';

  @override
  String linkedTasksCreateNamed(String title) {
    return '“$title” aanmaken';
  }

  @override
  String get linkedTasksEdit => 'Gekoppelde taken bewerken';

  @override
  String get linkedTasksLinked => 'Gekoppeld';

  @override
  String get linkedTasksLinkHeading => 'Koppel er een die je al hebt';

  @override
  String get linkedTasksMoreRelations => 'Meer…';

  @override
  String get linkedTasksOrLinkHeading => 'Of koppel er een die je al hebt';

  @override
  String get linkedTasksRelationQuestion => 'Wat is het verband?';

  @override
  String get linkedTasksRemove => 'Koppeling verwijderen';

  @override
  String get linkedTasksRemoved => 'Koppeling verwijderd';

  @override
  String linkedTasksShowAll(int count) {
    return 'Alle $count tonen';
  }

  @override
  String get linkedTasksTitle => 'Gekoppelde taken';

  @override
  String get linkPhraseBasic => 'Gerelateerd';

  @override
  String get linkPhraseBlocksInverse => 'Geblokkeerd door';

  @override
  String get linkPhraseBlocksPrimary => 'Blokkeert';

  @override
  String get linkPhraseDuplicatesInverse => 'Gedupliceerd door';

  @override
  String get linkPhraseDuplicatesPrimary => 'Dupliceert';

  @override
  String get linkPhraseFixesInverse => 'Opgelost door';

  @override
  String get linkPhraseFixesPrimary => 'Lost op';

  @override
  String get linkPhraseFollowsUpInverse => 'Vervolg';

  @override
  String get linkPhraseFollowsUpPrimary => 'Is een vervolg op';

  @override
  String get linkPhraseSupersedesInverse => 'Vervangen door';

  @override
  String get linkPhraseSupersedesPrimary => 'Vervangt';

  @override
  String get linkSentenceBasic => 'Ze horen gewoon bij elkaar';

  @override
  String get linkSentenceBlocksInverse => 'Die moet af zijn vóór deze taak';

  @override
  String get linkSentenceBlocksPrimary => 'Deze taak moet eerst af zijn';

  @override
  String get linkSentenceDuplicatesInverse => 'Die is een dubbel van deze taak';

  @override
  String get linkSentenceDuplicatesPrimary => 'Deze taak is er een dubbel van';

  @override
  String get linkSentenceFixesInverse => 'Die lost deze taak op';

  @override
  String get linkSentenceFixesPrimary => 'Deze taak lost die op';

  @override
  String get linkSentenceFollowsUpInverse => 'Die komt na deze taak';

  @override
  String get linkSentenceFollowsUpPrimary => 'Deze taak komt erna';

  @override
  String get linkSentenceSupersedesInverse => 'Die vervangt deze taak';

  @override
  String get linkSentenceSupersedesPrimary => 'Deze taak vervangt die';

  @override
  String linkSummaryBasic(Object target) {
    return 'Deze taak heeft betrekking op $target';
  }

  @override
  String linkSummaryBlocksInverse(Object target) {
    return 'Deze taak wordt geblokkeerd door $target';
  }

  @override
  String linkSummaryBlocksPrimary(Object target) {
    return 'Deze taak blokkeert $target';
  }

  @override
  String linkSummaryDuplicatesInverse(Object target) {
    return 'Deze taak wordt gedupliceerd door $target';
  }

  @override
  String linkSummaryDuplicatesPrimary(Object target) {
    return 'Deze taak dupliceert $target';
  }

  @override
  String linkSummaryFixesInverse(Object target) {
    return 'Deze taak wordt opgelost door $target';
  }

  @override
  String linkSummaryFixesPrimary(Object target) {
    return 'Deze taak lost $target op';
  }

  @override
  String linkSummaryFollowsUpInverse(Object target) {
    return 'Deze taak heeft als vervolg $target';
  }

  @override
  String linkSummaryFollowsUpPrimary(Object target) {
    return 'Deze taak volgt op $target';
  }

  @override
  String get linkSummaryNewTaskBasic =>
      'Deze taak heeft betrekking op de nieuwe taak';

  @override
  String get linkSummaryNewTaskBlocksInverse =>
      'De nieuwe taak blokkeert deze taak';

  @override
  String get linkSummaryNewTaskBlocksPrimary =>
      'Deze taak blokkeert de nieuwe taak';

  @override
  String get linkSummaryNewTaskDuplicatesInverse =>
      'De nieuwe taak dupliceert deze taak';

  @override
  String get linkSummaryNewTaskDuplicatesPrimary =>
      'Deze taak dupliceert de nieuwe taak';

  @override
  String get linkSummaryNewTaskFixesInverse =>
      'De nieuwe taak lost deze taak op';

  @override
  String get linkSummaryNewTaskFixesPrimary =>
      'Deze taak lost de nieuwe taak op';

  @override
  String get linkSummaryNewTaskFollowsUpInverse =>
      'De nieuwe taak volgt op deze taak';

  @override
  String get linkSummaryNewTaskFollowsUpPrimary =>
      'Deze taak volgt op de nieuwe taak';

  @override
  String get linkSummaryNewTaskSupersedesInverse =>
      'De nieuwe taak vervangt deze taak';

  @override
  String get linkSummaryNewTaskSupersedesPrimary =>
      'Deze taak vervangt de nieuwe taak';

  @override
  String linkSummarySupersedesInverse(Object target) {
    return 'Deze taak wordt vervangen door $target';
  }

  @override
  String linkSummarySupersedesPrimary(Object target) {
    return 'Deze taak vervangt $target';
  }

  @override
  String listenEpisodeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString afleveringen',
      one: '1 aflevering',
    );
    return '$_temp0';
  }

  @override
  String get listenOpenInSpotify => 'Openen in Spotify';

  @override
  String listenPlayedFor(String duration) {
    return '$duration beluisterd';
  }

  @override
  String listenSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString nummers',
      one: '1 nummer',
    );
    return '$_temp0';
  }

  @override
  String get listPaneHideTooltip => 'Lijst verbergen';

  @override
  String get listPaneShowTooltip => 'Lijst tonen';

  @override
  String get lockdownMenuActiveHeader => 'Vergrendeld';

  @override
  String get lockdownMenuClear => 'Vergrendeling opheffen';

  @override
  String get lockdownMenuHeader => 'Vergrendelen op een categorie';

  @override
  String get lockdownMenuNoCategories => 'Nog geen categorieën';

  @override
  String get lockdownMenuSemanticsLabel => 'Vergrendelingsmenu';

  @override
  String get logbookEmptyHint =>
      'Maak je eerste item om met je dagboek te beginnen.';

  @override
  String get logbookEmptyTitle => 'Je logboek is leeg';

  @override
  String get logbookNewEntriesHint => 'Nieuwe items worden hier geopend.';

  @override
  String get logbookNoMatchesHint =>
      'Pas je zoekopdracht of filters aan om meer te zien.';

  @override
  String get logbookNoMatchesTitle => 'Geen items gevonden';

  @override
  String get loggingDomainAgentRuntime => 'Agent runtime';

  @override
  String get loggingDomainAgentWorkflow => 'Agent-werkstroom';

  @override
  String get loggingDomainAi => 'AI';

  @override
  String get loggingDomainCalendar => 'Agenda & tijd';

  @override
  String get loggingDomainChat => 'Gesprek';

  @override
  String get loggingDomainDailyOs => 'Daily OS';

  @override
  String get loggingDomainDatabase => 'Database';

  @override
  String get loggingDomainGeneral => 'Algemeen';

  @override
  String get loggingDomainHabits => 'Gewoontes';

  @override
  String get loggingDomainHealth => 'Gezondheid';

  @override
  String get loggingDomainLabels => 'Labels';

  @override
  String get loggingDomainLocation => 'Locatie';

  @override
  String get loggingDomainNavigation => 'Navigatie';

  @override
  String get loggingDomainNotifications => 'Meldingen';

  @override
  String get loggingDomainOnboarding => 'Onboarding & FTUE';

  @override
  String get loggingDomainPersistence => 'Persistentie';

  @override
  String get loggingDomainRatings => 'Waarderingen';

  @override
  String get loggingDomainScreenshots => 'Schermafbeeldingen';

  @override
  String get loggingDomainSettings => 'Instellingen';

  @override
  String get loggingDomainSpeech => 'Spraak & audio';

  @override
  String get loggingDomainSync => 'Synchroniseren';

  @override
  String get loggingDomainTasks => 'Taken & controlelijsten';

  @override
  String get loggingDomainTheming => 'Thema';

  @override
  String get loggingDomainWhatsNew => 'Wat is er nieuw?';

  @override
  String get maintenanceCheckIntegrity => 'Database-integriteit controleren';

  @override
  String get maintenanceCheckIntegrityDescription =>
      'Controleer of de databasebestanden in orde zijn';

  @override
  String maintenanceCheckIntegrityFailed(String databases) {
    return 'Problemen gevonden in: $databases.';
  }

  @override
  String maintenanceCheckIntegrityOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count databases zijn in orde.',
      one: 'De database is in orde.',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfill => 'Diep terugvullen';

  @override
  String maintenanceDeepBackfillComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records opgesomd voor je andere apparaten',
      one: '1 record opgesomd voor je andere apparaten',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfillConfirm => 'Ja, starten';

  @override
  String get maintenanceDeepBackfillDescription =>
      'Vergelijk alle records met je andere apparaten en vul de gaten';

  @override
  String get maintenanceDeepBackfillMessage =>
      'Hiermee stuur je een lijst van alle records op dit apparaat, ook verwijderde, naar je andere apparaten. Elk apparaat vergelijkt die met de eigen records, vraagt op wat het mist en stuurt terug wat dit apparaat mist. Je andere apparaten moeten online zijn om te antwoorden.';

  @override
  String maintenanceDeepBackfillProgress(int advertised, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'records',
      one: 'record',
    );
    return '$advertised van $total $_temp0 opgesomd';
  }

  @override
  String get maintenanceDeleteAgentDb => 'Database verwijderen';

  @override
  String get maintenanceDeleteAgentDbDescription =>
      'Database verwijderen en app herstarten';

  @override
  String get maintenanceDeleteDatabaseConfirm => 'Ja, database verwijderen';

  @override
  String maintenanceDeleteDatabaseQuestion(String databaseName) {
    return 'Weet u zeker dat u wilt verwijderen $databaseName Database?';
  }

  @override
  String get maintenanceDeleteEditorDb => 'Editordatabase verwijderen';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Editor concepts database verwijderen';

  @override
  String get maintenanceDeleteSyncDb => 'Synchronisatiedatabase verwijderen';

  @override
  String get maintenanceDeleteSyncDbDescription => 'Sync-database verwijderen';

  @override
  String get maintenanceGenerateEmbeddings => 'Inbeddingen genereren';

  @override
  String get maintenanceGenerateEmbeddingsCategories => 'Categorieën';

  @override
  String get maintenanceGenerateEmbeddingsConfirm => 'Ja, genereren';

  @override
  String get maintenanceGenerateEmbeddingsDescription =>
      'Inbeddingen voor items in geselecteerde categorieën genereren';

  @override
  String maintenanceGenerateEmbeddingsProgress(
    int processed,
    int total,
    int embedded,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$processed \' $total vermeldingen ($embedded ingesloten)',
      one: '$processed \' $total vermelding ($embedded ingesloten)',
    );
    return '$_temp0';
  }

  @override
  String get maintenancePopulatePhaseAgentEntities =>
      'Bezig met verwerken van agent entiteiten...';

  @override
  String get maintenancePopulatePhaseAgentLinks => 'Verwerkers...';

  @override
  String get maintenancePopulatePhaseJournal => 'Journalen worden verwerkt...';

  @override
  String get maintenancePopulatePhaseLinks => 'Verwerken van invoerlinks...';

  @override
  String get maintenancePopulateSequenceLog =>
      'Sync-sequentielogboek populeren';

  @override
  String maintenancePopulateSequenceLogComplete(int count) {
    return '$count geïndexeerde vermeldingen';
  }

  @override
  String get maintenancePopulateSequenceLogConfirm => 'Ja, vullen';

  @override
  String get maintenancePopulateSequenceLogDescription =>
      'Bestaande items indexeren voor backfill ondersteuning';

  @override
  String get maintenancePopulateSequenceLogMessage =>
      'Dit zal alle journaal-items scannen en ze toevoegen aan het sync-sequentielogboek. Dit maakt backfill-responsen mogelijk voor items die zijn gemaakt voordat deze functie is toegevoegd.';

  @override
  String get maintenancePurgeDeleted => 'Verwijderde items verwijderen';

  @override
  String get maintenancePurgeDeletedConfirm =>
      'Ja, alles definitief verwijderen';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Alle verwijderde items permanent verwijderen';

  @override
  String get maintenancePurgeDeletedMessage =>
      'Weet u zeker dat u alle verwijderde items wilt verwijderen? Deze actie kan niet ongedaan worden gemaakt.';

  @override
  String get maintenancePurgeSentOutbox =>
      'Oude verzonden postvak UIT verwijderen';

  @override
  String get maintenancePurgeSentOutboxConfirm => 'Ja, opschonen';

  @override
  String get maintenancePurgeSentOutboxDescription =>
      'Verwijder verzonden outbox rijen ouder dan 7 dagen en recupereer schijf';

  @override
  String get maintenancePurgeSentOutboxQuestion =>
      'Verwijder verzonden postvak UIT items ouder dan 7 dagen? Dit verwijdert reeds verzonden rijen in blokken en draait VACUUM om schijf terug te vorderen. In afwachting en fout items worden bewaard.';

  @override
  String get maintenanceRecreateFts5 =>
      'Volledige tekst-index opnieuw aanmaken';

  @override
  String get maintenanceRecreateFts5Confirm => 'Ja, index opnieuw aanmaken';

  @override
  String get maintenanceRecreateFts5Description =>
      'Volledige-tekstzoekindex opnieuw aanmaken';

  @override
  String get maintenanceRecreateFts5Message =>
      'Weet u zeker dat u de volledige tekstindex wilt namaken? Dit kan enige tijd duren.';

  @override
  String get maintenanceRepairScreenshotPaths => 'Screenshotopslag herstellen';

  @override
  String get maintenanceRepairScreenshotPathsDescription =>
      'Verplaats screenshots die door oudere versies zijn opgeslagen naar de juiste map, zodat AI-beeldanalyse ze kan lezen.';

  @override
  String maintenanceRepairScreenshotPathsResult(
    int repaired,
    int missing,
    int conflicts,
    int failed,
  ) {
    return 'Screenshotherstel voltooid: $repaired hersteld, $missing ontbrekend, $conflicts conflicten, $failed mislukt.';
  }

  @override
  String get maintenanceRestoreMissingSleep => 'Ontbrekende slaap herstellen';

  @override
  String get maintenanceRestoreMissingSleepDescription =>
      'Vult de lichte slaap van eerdere nachten aan, die een oudere versie wegliet uit de grafiek Slapend.';

  @override
  String maintenanceRestoreMissingSleepResult(
    int created,
    int scanned,
    int failed,
  ) {
    return 'Slaap hersteld: $created toegevoegd van $scanned gecontroleerd, $failed mislukt.';
  }

  @override
  String get maintenanceReSync => 'Berichtgeschiedenis';

  @override
  String get maintenanceReSyncAgentEntities => 'Agententiteiten';

  @override
  String get maintenanceReSyncAgentLinks => 'Agentkoppelingen';

  @override
  String get maintenanceReSyncCompleteDescription =>
      'Je andere apparaten ontvangen ze zodra de synchronisatie is bijgewerkt.';

  @override
  String get maintenanceReSyncCompleteTitle => 'Berichten in wachtrij';

  @override
  String get maintenanceReSyncCustom => 'Aangepast';

  @override
  String get maintenanceReSyncDescription =>
      'Zet berichten klaar voor je andere apparaten';

  @override
  String get maintenanceReSyncEntityTypes => 'Soorten entiteiten';

  @override
  String get maintenanceReSyncEverything => 'Alles';

  @override
  String get maintenanceReSyncFailed =>
      'Berichten konden niet in de wachtrij worden gezet. Probeer het opnieuw.';

  @override
  String get maintenanceReSyncInvalidRange =>
      'Het begin moet voor het einde liggen';

  @override
  String get maintenanceReSyncJournalEntities => 'Journalentiteiten';

  @override
  String get maintenanceReSyncLast30Days => 'Afgelopen 30 dagen';

  @override
  String maintenanceReSyncPartialDescription(int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed items zijn mislukt. Probeer alleen die items opnieuw.',
      one: '1 item is mislukt. Probeer alleen dat item opnieuw.',
    );
    return '$_temp0';
  }

  @override
  String maintenanceReSyncPartialTitle(int succeeded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'berichten',
      one: 'bericht',
    );
    return '$succeeded van $total $_temp0 in de wachtrij';
  }

  @override
  String get maintenanceReSyncRetryFailed => 'Mislukte items opnieuw proberen';

  @override
  String get maintenanceReSyncSelectAtLeastOne =>
      'Selecteer ten minste één entiteitstype';

  @override
  String get maintenanceReSyncSending => 'Berichten voorbereiden';

  @override
  String get maintenanceReSyncStart => 'Begin';

  @override
  String get maintenanceSyncDefinitions =>
      'Meetbare gegevens synchroniseren, dashboards, gewoonten, categorieën, AI-instellingen';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Meetbare gegevens synchroniseren, dashboards, gewoonten, categorieën en AI-instellingen';

  @override
  String markdownRemoteImageBlocked(String host) {
    return 'Afbeelding van $host niet geladen';
  }

  @override
  String get matrixStatsConflicts => 'Conflicten';

  @override
  String get matrixStatsCopyDiagnostics => 'Diagnostiek kopiëren';

  @override
  String get matrixStatsCopyDiagnosticsTooltip =>
      'Sync diagnostics kopiëren naar het klembord';

  @override
  String get matrixStatsDbApplied => 'DB Toegepast';

  @override
  String get matrixStatsDbApply => 'DB toepassen';

  @override
  String get matrixStatsDbIgnoredVectorClock => 'DB-geïngeneerd (Vectorklok)';

  @override
  String get matrixStatsDbMissingBase => 'Ontbrekende DB-basis';

  @override
  String matrixStatsDbMissingBaseValue(Object count) {
    return 'Ontbrekende DB-basis: $count';
  }

  @override
  String get matrixStatsDiagnostics => 'Diagnostiek';

  @override
  String matrixStatsDroppedByType(Object type) {
    return 'Gedropt ($type)';
  }

  @override
  String get matrixStatsEntryLinkNoops => 'EntryLink No-ops';

  @override
  String get matrixStatsForceRescan => 'Herscanen forceren';

  @override
  String get matrixStatsForceRescanTooltip => 'Herscannen en nu inhalen.';

  @override
  String get matrixStatsLastIgnored => 'Laatst genegeerd:';

  @override
  String get matrixStatsLegendTooltip =>
      'Legende:\n• dbApplied = geschreven databaserijen\n• dbIgnoredByVectorClock = oudere of identieke inkomende gegevens genegeerd door de database\n• conflictsCreated = gelijktijdige vectorklokken gelogd\n• dbMissingBase = overgeslagen terwijl op een ontbrekende afhankelijkheid wordt gewacht\n• dbEntryLinkNoop = koppeling bestaat al, niets geschreven\n• droppedByType.<type> = weggegooid per type na pogingen of het negeren van oudere berichten\n• queueActive = inkomende gebeurtenissen die nog toegepast moeten worden\n• signalConnectivity = synchronisatiezetjes nadat de verbinding terug was';

  @override
  String get matrixStatsQueueActive => 'Wachtrij (actief)';

  @override
  String get matrixStatsRefresh => 'Verversen';

  @override
  String get matrixStatsRefreshDiagnosticsTooltip => 'Diagnostiek verversen';

  @override
  String get matrixStatsRetryNow => 'Nu opnieuw proberen';

  @override
  String get matrixStatsRetryNowTooltip =>
      'Herstarten van nog niet-afgebroken programma';

  @override
  String get matrixStatsSignals => 'Signalen';

  @override
  String get matrixStatsSignalsConnectivity => 'Signalen (connectiviteit)';

  @override
  String get matrixStatsTopKpis => 'Top KPI\'s';

  @override
  String get measurableChoiceNotFound => 'Verwijderde keuze';

  @override
  String get measurableDeleteConfirm =>
      'Ja, verwijder dit meetbare gegevenstype';

  @override
  String get measurableDeleteQuestion =>
      'Wil je dit meetbare gegevenstype verwijderen?';

  @override
  String get measurableNotFound => 'Maattabel niet gevonden';

  @override
  String get measurementChoicePrompt => 'Kies er een';

  @override
  String measurementChoiceSelectSemantic(String title) {
    return '$title selecteren';
  }

  @override
  String get measurementCommentHint => 'Nota toevoegen (facultatief)';

  @override
  String get measurementCommentSemantic => 'Opmerking, facultatief';

  @override
  String measurementObservedAtChangeSemantic(String dateTime) {
    return 'Waargenomen bij $dateTime. Wijziging datum en tijd.';
  }

  @override
  String get measurementQuickAddLabel => 'Snel loggen';

  @override
  String measurementQuickLogSemantic(String value) {
    return 'Log $value onmiddellijk';
  }

  @override
  String get measurementSaveError =>
      'Kon deze meting niet opslaan. Probeer het opnieuw.';

  @override
  String get measurementSetObservedAtNowSemantic =>
      'Stel de waargenomen datum en tijd in tot nu';

  @override
  String get measurementTimeLabel => 'Tijd';

  @override
  String measurementValueSemantic(String measurable) {
    return 'Waarde voor $measurable';
  }

  @override
  String get mediaShowInFileExplorerAction => 'Toon in bestandsverkenner';

  @override
  String get mediaShowInFilesAction => 'In bestanden tonen';

  @override
  String get mediaShowInFinderAction => 'Toon in zoeker';

  @override
  String get medicationChoose => 'Kies in Apple Gezondheid';

  @override
  String get medicationDose => 'Gebruikelijke dosis per dag';

  @override
  String get medicationFailed =>
      'De medicijnen konden niet worden gelezen. Probeer het opnieuw.';

  @override
  String get medicationHelp =>
      'Kies de medicijnen voor deze gewoonte en stel je gebruikelijke dosis in. De gewoonte wordt afgevinkt als ze die dag allemaal zijn genomen.';

  @override
  String get medicationNone =>
      'Lotti ziet nog geen medicijnen. Kies in Apple Gezondheid welke het mag lezen.';

  @override
  String get medicationTitle => 'Medicijnen uit Apple Gezondheid';

  @override
  String get modalityAudioDescription => 'Audiobewerkingsmogelijkheden';

  @override
  String get modalityAudioName => 'Audio';

  @override
  String get modalityImageDescription => 'Afbeeldingsbewerkingsmogelijkheden';

  @override
  String get modalityImageName => 'Afbeelding';

  @override
  String get modalityTextDescription => 'Tekstgebaseerde inhoud en verwerking';

  @override
  String get modalityTextName => 'Tekst';

  @override
  String get modelAddPageTitle => 'Model toevoegen';

  @override
  String get modelChoiceAnswerer => 'Wie antwoordt?';

  @override
  String modelChoiceAnswers(String model) {
    return '$model antwoordt';
  }

  @override
  String get modelChoiceInTheCloud => 'In de cloud';

  @override
  String get modelChoiceOnThisDevice => 'Op dit apparaat';

  @override
  String get modelChoiceRunsHere => 'draait op dit apparaat';

  @override
  String modelChoiceSentTo(String provider) {
    return 'gaat naar $provider';
  }

  @override
  String get modelChoiceUsual => 'je gebruikelijke model';

  @override
  String get modelChoiceWriter => 'Wie schrijft het?';

  @override
  String get modelEditBackTooltip => 'Terug';

  @override
  String get modelEditDescriptionHint => 'Beschrijf dit model';

  @override
  String get modelEditDescriptionLabel => 'Omschrijving';

  @override
  String get modelEditDisplayNameHint => 'Een vriendelijke naam voor dit model';

  @override
  String get modelEditDisplayNameLabel => 'Weergavenaam';

  @override
  String get modelEditFunctionCallingDescription =>
      'Dit model ondersteunt functie en tool calling.';

  @override
  String get modelEditFunctionCallingLabel => 'Functie aanroepen';

  @override
  String get modelEditGeminiThinkingModeLabel => 'Gemini-denkmodus';

  @override
  String get modelEditInputModalitiesHint => 'Selecteer invoertypen';

  @override
  String get modelEditInputModalitiesLabel => 'Invoermodaliteiten';

  @override
  String get modelEditLoadError => 'Laden van modelconfiguratie is mislukt';

  @override
  String get modelEditMaxTokensHint => 'Optioneel';

  @override
  String get modelEditMaxTokensLabel => 'Max. aanvultekens';

  @override
  String get modelEditModalityNoneSelected => 'Geen geselecteerd';

  @override
  String get modelEditOutputModalitiesHint => 'Selecteer uitvoertypen';

  @override
  String get modelEditOutputModalitiesLabel => 'Uitvoermodaliteiten';

  @override
  String get modelEditPageTitle => 'Model bewerken';

  @override
  String get modelEditProviderHint => 'Selecteer een provider';

  @override
  String get modelEditProviderLabel => 'Aanbieder';

  @override
  String get modelEditProviderModelIdHint => 'bv. gpt-4-turbo';

  @override
  String get modelEditProviderModelIdLabel =>
      'ID van het model van de aanbieder';

  @override
  String get modelEditReasoningDescription =>
      'Dit model kan nadenken voordat het antwoordt. Bij ondersteunde modellen stel je in het profiel in hoeveel.';

  @override
  String get modelEditReasoningLabel => 'Kan nadenken';

  @override
  String get modelEditSectionCapabilities => 'Mogelijkheden';

  @override
  String get modelEditSectionIdentity => 'Identiteit';

  @override
  String modelManagementSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 's',
      one: '',
    );
    return '$count model$_temp0 geselecteerd';
  }

  @override
  String get momentAnswerHint => 'Neem je tijd';

  @override
  String get momentAnswerLabel => 'Je antwoord';

  @override
  String get momentAnswerNotSaved => 'Je antwoord is niet opgeslagen.';

  @override
  String get momentAnswerSave => 'Item opslaan';

  @override
  String momentMissingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personen konden niet worden toegevoegd',
      one: '1 persoon kon niet worden toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String momentMissingPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto’s of video’s konden niet worden toegevoegd',
      one: '1 foto of video kon niet worden toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String momentNoteMood(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'veryUnpleasant': 'heel onaangenaam',
        'unpleasant': 'onaangenaam',
        'slightlyUnpleasant': 'een beetje onaangenaam',
        'slightlyPleasant': 'een beetje aangenaam',
        'pleasant': 'aangenaam',
        'veryPleasant': 'heel aangenaam',
        'other': 'neutraal',
      },
    );
    return 'Stemming: $_temp0';
  }

  @override
  String momentNotePlace(String places) {
    return 'Plaats: $places';
  }

  @override
  String get momentNotesLabel => 'Wil je iets toevoegen?';

  @override
  String momentNoteSteps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString stappen',
      one: '1 stap',
    );
    return '$_temp0';
  }

  @override
  String momentNoteWith(String names) {
    return 'Met: $names';
  }

  @override
  String get momentNoteWorkout => 'Training';

  @override
  String get momentNotSaved => 'Het concept is niet opgeslagen.';

  @override
  String momentPhotoRemove(int number) {
    return 'Foto $number weglaten';
  }

  @override
  String get momentPick => 'Kies een moment';

  @override
  String get momentPickFailed => 'De suggesties konden niet worden geopend';

  @override
  String get momentPickHint =>
      'Uit de dagboeksuggesties van Apple. Lotti ziet alleen wat je kiest.';

  @override
  String get momentPicturesTitle => 'Foto’s en video’s';

  @override
  String get momentPlaceOnMap => 'Een plaats op de kaart';

  @override
  String get momentPlaceRemove => 'Plaats weglaten';

  @override
  String get momentQuestionTitle => 'Een vraag voor jou';

  @override
  String get momentReopen => 'Opnieuw openen';

  @override
  String momentSaving(int number, int total) {
    return '$number van $total toevoegen';
  }

  @override
  String momentVideoRemove(int number) {
    return 'Video $number weglaten';
  }

  @override
  String get momentWhoIsComing => 'Wie komen er?';

  @override
  String get multiSelectAddButton => 'Toevoegen';

  @override
  String multiSelectAddButtonWithCount(int count) {
    return 'Toevoegen ($count)';
  }

  @override
  String get multiSelectNoItemsFound => 'Geen items gevonden';

  @override
  String get navSidebarCloseLabel => 'Navigatie sluiten';

  @override
  String get navSidebarManualBrowserHint => 'Opent in je browser';

  @override
  String get navSidebarManualLabel => 'Handleiding';

  @override
  String get navSidebarOpenLabel => 'Navigatie openen';

  @override
  String get navSidebarRecentsClear => 'Wissen';

  @override
  String get navSidebarRecentsClearSemantics => 'Recente zoekopdrachten wissen';

  @override
  String navSidebarRecentSearchSemantics(String destination, String query) {
    return 'Zoek naar $query in $destination';
  }

  @override
  String get navSidebarRecentsTitle => 'Recent';

  @override
  String get navTabTitleCalendar => 'DailyOS';

  @override
  String get navTabTitleEvents => 'Gebeurtenissen';

  @override
  String get navTabTitleGoals => 'Doelen';

  @override
  String get navTabTitleHabits => 'Gewoontes';

  @override
  String get navTabTitleInsights => 'Inzichten';

  @override
  String get navTabTitleJournal => 'Logboek';

  @override
  String get navTabTitlePeople => 'Mensen';

  @override
  String get navTabTitleProjects => 'Projecten';

  @override
  String get navTabTitleSettings => 'Instellingen';

  @override
  String get navTabTitleTasks => 'Taken';

  @override
  String get nestedAiResponsesLoadFailed =>
      'De AI-resultaten bij dit item zijn niet geladen.';

  @override
  String get noDefaultLanguage => 'Geen standaardtaal';

  @override
  String get noTasksFound => 'Geen taken gevonden';

  @override
  String get noTasksToLink => 'Geen taken beschikbaar om te koppelen';

  @override
  String get notificationBellEmptySemantics =>
      'Meldingen, geen ongelezen waarschuwingen';

  @override
  String get notificationBellTooltip => 'Kennisgevingen';

  @override
  String notificationBellUnseenSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'signaleringen',
      one: 'alarm',
    );
    return 'Kennisgevingen, $count ongelezen $_temp0';
  }

  @override
  String get notificationBellVoiceNotesSemantics =>
      'Meldingen, spraaknotities wachten';

  @override
  String get notificationChannelRemindersDescription =>
      'Contactherinneringen, gewoonteherinneringen en meldingen van Lotti.';

  @override
  String get notificationChannelRemindersName => 'Herinneringen';

  @override
  String get notificationInboxDismiss => 'Melding sluiten';

  @override
  String get notificationInboxEmpty => 'Je bent helemaal bij.';

  @override
  String get notificationInboxError => 'Kon notificatieberichten niet laden.';

  @override
  String get notificationInboxTitle => 'Kennisgevingen';

  @override
  String get notificationSuggestionAttentionBodyFallback =>
      'Open de taak om te beoordelen.';

  @override
  String notificationSuggestionAttentionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggesties hebben uw aandacht nodig',
      one: '1 suggestie heeft uw aandacht nodig',
    );
    return '$_temp0';
  }

  @override
  String get nudgeBannerDismissForDay => 'Voor vandaag verbergen';

  @override
  String nudgeBannerDockPageLabel(int index, int count) {
    return 'Banner $index van $count tonen';
  }

  @override
  String get nudgeBannerRateLabel => 'Beoordelen';

  @override
  String get nudgeBannerRateTooltip => 'Beoordeel deze banner';

  @override
  String get nudgeBannerRatingSkip => 'Overslaan';

  @override
  String get nudgeBannerRatingTitle => 'Wat vond je van deze banner?';

  @override
  String get nudgeBannerSnoozeEightHours => '8 uur';

  @override
  String get nudgeBannerSnoozeLabel => 'Snoozen';

  @override
  String get nudgeBannerSnoozeOneHour => '1 uur';

  @override
  String get nudgeBannerSnoozePrompt => 'Wanneer moet deze terugkomen?';

  @override
  String get nudgeBannerSnoozeSixHours => '6 uur';

  @override
  String get nudgeBannerSnoozeThreeHours => '3 uur';

  @override
  String get nudgeBannerSnoozeTitle => 'Banner snoozen';

  @override
  String get onboardingApiKeyConnecting => 'Verbinden...';

  @override
  String get onboardingApiKeyEnterKeyHint =>
      'Voer een geldige sleutel in om door te gaan.';

  @override
  String get onboardingApiKeyError =>
      'Kon geen verbinding maken. Controleer je sleutel en probeer het opnieuw.';

  @override
  String get onboardingApiKeyField => 'API-sleutel';

  @override
  String get onboardingApiKeyGetKeyAt => 'Pak een sleutel bij';

  @override
  String get onboardingApiKeyHide => 'Sleutel verbergen';

  @override
  String get onboardingApiKeyInvalid =>
      'Die sleutel is geweigerd, dubbel gecontroleerd en opnieuw geplakt.';

  @override
  String get onboardingApiKeyLocalNote =>
      'Runs op uw apparaat .. geen sleutel nodig.';

  @override
  String get onboardingApiKeyLocalTitle => 'Ik zoek het op je apparaat.';

  @override
  String get onboardingApiKeyNoKeyHelp =>
      'Hier nieuw? Meld je aan, maak een API-toets en plak deze vervolgens gratis om te beginnen.';

  @override
  String get onboardingApiKeyProviderCaption => 'Je aanbieder';

  @override
  String get onboardingApiKeyReveal => 'Sleutel tonen';

  @override
  String get onboardingApiKeyTitle => 'Plak je API-sleutel';

  @override
  String onboardingApiKeyUnreachable(String providerName) {
    return 'Kon niet bereiken ${providerName}Controleer de sleutel of uw verbinding en probeer het opnieuw.';
  }

  @override
  String get onboardingApiKeyVerifiedText =>
      'Ga verder, dan stel ik alles voor je in.';

  @override
  String get onboardingApiKeyVerifiedTitle => 'Dat werkt';

  @override
  String get onboardingApiKeyVerifying => 'Verifiëren...';

  @override
  String get onboardingCaptureThinking =>
      'Je woorden veranderen in een taak...';

  @override
  String get onboardingCategoryAddOwn => 'Voeg je eigen toe';

  @override
  String get onboardingCategoryContinue => 'Doorgaan';

  @override
  String get onboardingCategoryExplanation =>
      'Elk gebied van je leven krijgt zijn eigen ruimte.';

  @override
  String get onboardingCategoryFamily => 'Familie';

  @override
  String get onboardingCategoryFitness => 'Fitness';

  @override
  String get onboardingCategoryFriends => 'Vrienden';

  @override
  String get onboardingCategoryPickOne =>
      'Kies minstens één gebied om verder te gaan.';

  @override
  String get onboardingCategoryResolution => 'Maak een voornemen';

  @override
  String get onboardingCategoryTitle => 'Waar moet je AI werken?';

  @override
  String get onboardingCategoryWhy => 'Waarom gebieden?';

  @override
  String onboardingCategoryWhyDetail(String provider) {
    return 'Elk gebied kan zijn eigen AI gebruiken. $provider zal de gebieden die u hier kiest stroom . Later kunt u verschillende gebieden verschillende AI\'s.';
  }

  @override
  String get onboardingCategoryWork => 'Werk';

  @override
  String get onboardingCompanionGreeting => 'Hoi, ik ben Lotti.';

  @override
  String get onboardingCompanionOneKey =>
      'Vertel me wat je bezighoudt en ik maak er een plan van. Ik heb maar één sleutel nodig.';

  @override
  String onboardingConnectContinueWith(String provider) {
    return 'Verder met $provider';
  }

  @override
  String get onboardingConnectGeminiName => 'Gemini';

  @override
  String get onboardingConnectGeminiTagline => 'Verenigde Staten';

  @override
  String get onboardingConnectGuide =>
      'Ik zou Mistral kiezen: met die ene sleutel kan ik nadenken, uitschrijven wat je zegt en je voorlezen.';

  @override
  String get onboardingConnectHideOtherProviders =>
      'Andere aanbieders verbergen';

  @override
  String get onboardingConnectKeyNote =>
      'Een sleutel is een soort wachtwoord voor een AI-dienst.';

  @override
  String get onboardingConnectMistralName => 'Mistral';

  @override
  String get onboardingConnectMistralPitch =>
      'Eén sleutel voor denken, transcriptie en stem · gehost in de EU';

  @override
  String get onboardingConnectMistralTagline => 'Europese Unie';

  @override
  String get onboardingConnectNotSure => 'Mistral is de aanbevolen standaard.';

  @override
  String get onboardingConnectOllamaName => 'Ollama';

  @override
  String get onboardingConnectOneKeyTitle => 'Eén sleutel is genoeg';

  @override
  String get onboardingConnectOpenAiName => 'OpenAI';

  @override
  String get onboardingConnectOtherProviders => 'Andere aanbieders';

  @override
  String get onboardingConnectQwenName => 'Qwen';

  @override
  String get onboardingConnectQwenTagline => 'China';

  @override
  String get onboardingConnectRecommended => 'Aanbevolen';

  @override
  String get onboardingConnectTinyAsrTagline =>
      'Op dit apparaat · spraak naar tekst';

  @override
  String get onboardingFirstTaskCreatedTitle => 'Je eerste taak is klaar.';

  @override
  String get onboardingFirstTaskTitle => 'Maak je eerste taak aan';

  @override
  String get onboardingFirstWordsQuiet =>
      'We zijn verbonden, en ik kan je helpen.';

  @override
  String get onboardingFirstWordsVoiced => 'Zo, nu kun je me ook horen!';

  @override
  String get onboardingMetricsActiveDays => 'Actieve dagen';

  @override
  String get onboardingMetricsActiveDaysInFirstSeven =>
      'Actieve dagen in eerste 7';

  @override
  String get onboardingMetricsBaselineCohort => 'Basiscohort (pre-FTUE)';

  @override
  String get onboardingMetricsInstallFirstSeenUtc =>
      'Installeer eerst gezien (UTC)';

  @override
  String get onboardingMetricsNo => 'nee';

  @override
  String get onboardingMetricsReachedRealAha => 'Reached real aha';

  @override
  String get onboardingMetricsYes => 'ja';

  @override
  String get onboardingSpeechModelLanguage => 'Taal die je spreekt';

  @override
  String get onboardingSpeechModelText =>
      'Met TinyASR schrijf ik uit wat je zegt, op dit apparaat en in één taal. Voor al het andere dat ik met AI doe, voeg je later in Instellingen een andere aanbieder toe.';

  @override
  String get onboardingSpeechModelTitle =>
      'Geen sleutel nodig, alleen één download.';

  @override
  String onboardingStageProgress(int current, int total) {
    return 'Stap $current van $total';
  }

  @override
  String get onboardingTaskGuideCreatedText =>
      'Zo werkt elke taak. Je kunt alles erin aanpassen.';

  @override
  String get onboardingTaskGuideDismiss => 'Begrepen';

  @override
  String get onboardingTaskGuideInviteText =>
      'Tik hieronder op de microfoon en zeg wat er moet gebeuren. Ik maak van je woorden een titel en stappen.';

  @override
  String get onboardingTaskGuideInviteTitle => 'Laten we je eerste taak maken';

  @override
  String get onboardingTaskGuideListeningText =>
      'Zeg wat er moet gebeuren en stop dan de opname.';

  @override
  String get onboardingTaskGuideListeningTitle => 'Ik luister';

  @override
  String get onboardingTaskGuideThinkingText =>
      'De titel en mijn suggesties verschijnen hier zo. Je kunt ook zelf een titel typen.';

  @override
  String get onboardingWelcomeConnectButton => 'Kies je AI-brein';

  @override
  String get onboardingWelcomeMessage =>
      'Sluit je AI-hersenen aan, spreek dan een gedachte en kijk hoe het een gestructureerde taak wordt.';

  @override
  String get onboardingWelcomeOneKeyButton => 'Begin met één sleutel';

  @override
  String get onboardingWelcomeSettingsNote =>
      'Je kunt dit allemaal later wijzigen in Instellingen.';

  @override
  String get onboardingWelcomeSkipButton => 'Eerst rondkijken';

  @override
  String get onboardingWelcomeStepAreas => 'Kies je gebieden';

  @override
  String get onboardingWelcomeStepAreasDetail =>
      'Elk deel van je leven krijgt zijn eigen ruimte';

  @override
  String get onboardingWelcomeStepKey => 'Koppel één sleutel';

  @override
  String get onboardingWelcomeStepKeyDetail =>
      'Zodat ik kan denken, luisteren en voorlezen';

  @override
  String get onboardingWelcomeStepsCaption => 'Drie dingen, dan ben je binnen';

  @override
  String get onboardingWelcomeStepTaskDetail =>
      'Zeg één ding en zie het een taak worden';

  @override
  String get onboardingWelcomeTitle => 'Lotti maakt er een plan van.';

  @override
  String get optionalCategoryLabel => 'Categorie (facultatief)';

  @override
  String get outboxActionRemove => 'Verwijderen';

  @override
  String get outboxActionRetry => 'Opnieuw proberen';

  @override
  String get outboxFailedReassurance =>
      'Nog steeds opgeslagen op dit apparaat . . Het zal synchroniseren zodra het probleem opgelost.';

  @override
  String get outboxFilterFailed => 'Fout';

  @override
  String get outboxFilterWaiting => 'Wachtend';

  @override
  String get outboxMonitorAttachmentLabel => 'Bijlage';

  @override
  String get outboxMonitorDelete => 'verwijderen';

  @override
  String get outboxMonitorDeleteConfirmLabel => 'Verwijderen';

  @override
  String get outboxMonitorDeleteConfirmMessage =>
      'Weet u zeker dat u dit synchronisatie-item wilt verwijderen? Deze actie kan niet ongedaan worden gemaakt.';

  @override
  String get outboxMonitorDeleteFailed =>
      'Verwijderen mislukt. Probeer het opnieuw.';

  @override
  String get outboxMonitorDeleteSuccess => 'Item verwijderd';

  @override
  String get outboxMonitorEmptyDescription =>
      'Er zijn geen synchronisatie-items in deze weergave.';

  @override
  String get outboxMonitorEmptyTitle => 'Outbox is leeg';

  @override
  String get outboxMonitorFetchFailed =>
      'Kon de outbox niet laden. Trek om te vernieuwen en probeer het opnieuw.';

  @override
  String get outboxMonitorLabelError => 'fout';

  @override
  String get outboxMonitorLabelPending => 'in behandeling';

  @override
  String get outboxMonitorLabelSent => 'verzonden';

  @override
  String get outboxMonitorLabelSuccess => 'succes';

  @override
  String get outboxMonitorNoAttachment => 'geen bijlage';

  @override
  String get outboxMonitorPayloadSizeLabel => 'Grootte';

  @override
  String get outboxMonitorRetries => 'opnieuw';

  @override
  String get outboxMonitorRetriesLabel => 'Pogingen';

  @override
  String get outboxMonitorRetry => 'opnieuw proberen';

  @override
  String get outboxMonitorRetryConfirmLabel => 'Nu opnieuw proberen';

  @override
  String get outboxMonitorRetryConfirmMessage =>
      'Dit synchronisatie-item nu opnieuw proberen?';

  @override
  String get outboxMonitorRetryFailed =>
      'Opnieuw proberen mislukt. Probeer het opnieuw.';

  @override
  String get outboxMonitorRetryQueued => 'Gepland opnieuw proberen';

  @override
  String get outboxMonitorSubjectLabel => 'Onderwerp';

  @override
  String get outboxMonitorVolumeChartTitle => 'Dagelijks synchroniseren volume';

  @override
  String get outboxRemoveConfirmMessage =>
      'Deze verandering is nog niet gesynchroniseerd. Het verwijderen van het hier betekent dat het niet bij je andere apparaten zal komen. Het blijft op dit apparaat.';

  @override
  String get outboxRemoveConfirmTitle => 'Uit de wachtrij verwijderen?';

  @override
  String get outboxRetryAll => 'Alles opnieuw proberen';

  @override
  String get outboxShowDetails => 'Technische details tonen';

  @override
  String get outboxStatusFailed => 'Kon niet verzenden';

  @override
  String get outboxStatusSending => 'Verzenden';

  @override
  String get outboxStatusSent => 'Verzonden';

  @override
  String get outboxStatusWaiting => 'Wachten om te verzenden';

  @override
  String outboxSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items konden niet verzonden worden',
      one: '1 item kon niet versturen',
    );
    return '$_temp0';
  }

  @override
  String outboxSummaryOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items zullen versturen wanneer u opnieuw verbinding maakt',
      one: '1 item zal versturen wanneer u opnieuw verbinding maakt',
    );
    return '$_temp0';
  }

  @override
  String outboxSummarySending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verzenden $count items...',
      one: 'Een item versturen...',
    );
    return '$_temp0';
  }

  @override
  String get outboxSummarySynced => 'Alles is gesynchroniseerd';

  @override
  String outboxSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items die wachten om te versturen',
      one: '1 item wacht om te versturen',
    );
    return '$_temp0';
  }

  @override
  String outboxTriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Geprobeerd $count tijden',
      one: 'Ik heb het ooit geprobeerd.',
    );
    return '$_temp0';
  }

  @override
  String get panasCompletionText => 'Bedankt voor het invullen van de Panatas!';

  @override
  String get panasCompletionTitle => 'Afgewerkt';

  @override
  String get panasEmotionActive => 'Actief';

  @override
  String get panasEmotionAfraid => 'Bang';

  @override
  String get panasEmotionAlert => 'Waarschuwing';

  @override
  String get panasEmotionAshamed => 'Beschaamd';

  @override
  String get panasEmotionAttentive => 'Aanwezig';

  @override
  String get panasEmotionDetermined => 'Vastgesteld';

  @override
  String get panasEmotionDistressed => 'Gestresst';

  @override
  String get panasEmotionEnthusiastic => 'Enthousiaste';

  @override
  String get panasEmotionExcited => 'Opgewonden';

  @override
  String get panasEmotionGuilty => 'Schuldig';

  @override
  String get panasEmotionHostile => 'Vijandelijk';

  @override
  String get panasEmotionInspired => 'Geïnspireerd';

  @override
  String get panasEmotionInterested => 'Geïnteresseerd';

  @override
  String get panasEmotionIrritable => 'Irriteerbaar';

  @override
  String get panasEmotionJittery => 'Jittery';

  @override
  String get panasEmotionNervous => 'Zenuwachtig';

  @override
  String get panasEmotionProud => 'Trots';

  @override
  String get panasEmotionScared => 'Bang';

  @override
  String get panasEmotionStrong => 'Sterk';

  @override
  String get panasEmotionUpset => 'Overstuur';

  @override
  String get panasInstructionFootnote =>
      'Watson, D., Clark, L.A., & Tellegen, A. (1988). Ontwikkeling en validatie van korte maatregelen van positieve en negatieve invloed: De Panaceeënschalen. Journal of Personality and Social Psychology, 54(6), 1063';

  @override
  String get panasInstructionText =>
      'Geef aan in welke mate je je nu zo voelt, dat wil zeggen, op het huidige moment. 1 .Zeer licht of helemaal niet, 2 .Een beetje, 3 . Moderately, 4 .';

  @override
  String get panasInstructionTitle =>
      'Het schema van positieve en negatieve effecten (PANAS; Watson et al., 1988)';

  @override
  String get panasScaleALittle => 'Een beetje';

  @override
  String get panasScaleExtremely => 'Extreem';

  @override
  String get panasScaleModerately => 'Matig';

  @override
  String get panasScaleQuiteABit => 'Behoorlijk';

  @override
  String get panasScaleVerySlightlyOrNotAtAll => 'Zeer licht of helemaal niet';

  @override
  String get privateLabel => 'Privé';

  @override
  String get privateSwitchDescription =>
      'Alleen zichtbaar wanneer privé-items getoond worden';

  @override
  String get projectActionAddTask => 'Taak toevoegen';

  @override
  String get projectActionArchive => 'Archiveren';

  @override
  String get projectActionDelete => 'Verwijderen';

  @override
  String get projectActionEdit => 'Project bewerken';

  @override
  String get projectAgentNotProvisioned =>
      'Er is nog geen projectmanager voor dit project voorzien.';

  @override
  String get projectAgentSectionTitle => 'Agent';

  @override
  String get projectArchiveSuccess => 'Project gearchiveerd';

  @override
  String get projectBriefBlockedLabel => 'Geblokkeerd:';

  @override
  String projectBriefBlockedMore(int count) {
    return '+$count meer';
  }

  @override
  String projectCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projecten',
      one: '$count project',
    );
    return '$_temp0';
  }

  @override
  String get projectCreateButton => 'Nieuw project';

  @override
  String get projectCreateTitle => 'Project aanmaken';

  @override
  String get projectDeleteConfirmBody =>
      'Het project wordt verwijderd. De taken blijven in je dagboek staan.';

  @override
  String get projectDeleteConfirmTitle => 'Dit project verwijderen?';

  @override
  String get projectDeleteFailed =>
      'Het project kon niet worden verwijderd. Probeer het opnieuw.';

  @override
  String get projectDeleteSuccess => 'Project verwijderd';

  @override
  String get projectDetailTitle => 'Projectdetails';

  @override
  String get projectErrorCreateFailed => 'Fout bij het aanmaken van project.';

  @override
  String get projectErrorLoadFailed => 'Kon projectgegevens niet laden.';

  @override
  String get projectErrorLoadProjects => 'Fout bij laden van projecten';

  @override
  String get projectErrorUpdateFailed =>
      'Bijwerken van project is mislukt. Probeer het opnieuw.';

  @override
  String get projectFilterLabel => 'Project';

  @override
  String get projectHealthBandAtRisk => 'Risico';

  @override
  String get projectHealthBandBlocked => 'Geblokkeerd';

  @override
  String get projectHealthBandOnTrack => 'Op spoor';

  @override
  String get projectHealthBandSurviving => 'Overleven';

  @override
  String get projectHealthBandWatch => 'Kijk';

  @override
  String projectHealthConfidence(int confidence) {
    return '$confidence% zekerheid';
  }

  @override
  String get projectHealthEmptyBody =>
      'Voer de projectagent uit om een beoordeling te maken op basis van de nieuwste project- en taakactiviteit.';

  @override
  String get projectHealthEmptyTitle => 'Nog geen gezondheidsbeoordeling';

  @override
  String get projectHealthRunNow => 'Rapport uitvoeren';

  @override
  String get projectHealthSectionTitle => 'Gezondheid van projecten';

  @override
  String projectHealthSummary(int projectCount, int taskCount) {
    String _temp0 = intl.Intl.pluralLogic(
      projectCount,
      locale: localeName,
      other: '$projectCount projecten',
      one: '$projectCount project',
    );
    String _temp1 = intl.Intl.pluralLogic(
      taskCount,
      locale: localeName,
      other: '$taskCount taken',
      one: '$taskCount taak',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get projectHealthTitle => 'Projecten';

  @override
  String projectLinkedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verbonden taken',
      one: '$count verbonden taak',
    );
    return '$_temp0';
  }

  @override
  String get projectManageTooltip => 'Projecten beheren';

  @override
  String get projectNeedsYourOkTitle => 'Wacht op jouw akkoord';

  @override
  String get projectNextStepAdded => 'Toegevoegd';

  @override
  String get projectNextStepCreateFailed =>
      'De taak kon niet worden aangemaakt. Werk nu bij om de actuele lijst te laden, of probeer het opnieuw.';

  @override
  String get projectNextStepCreating => 'Taak wordt aangemaakt…';

  @override
  String get projectNextStepDismiss => 'Negeren';

  @override
  String get projectNextStepDismissed => 'Genegeerd';

  @override
  String get projectNextStepDone => 'Klaar';

  @override
  String get projectNextStepOpenTask => 'Taak openen';

  @override
  String get projectNextStepRetry => 'Opnieuw proberen';

  @override
  String get projectNextStepsAddAll => 'Alles als taken toevoegen';

  @override
  String projectNextStepsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen geleden',
      one: '1 dag geleden',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count u geleden',
      one: '1 u geleden',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsAgoJustNow => 'zojuist';

  @override
  String projectNextStepsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min geleden',
      one: '1 min geleden',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count toegevoegd',
      one: '1 toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDismissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count genegeerd',
      one: '1 genegeerd',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count klaar',
      one: '1 klaar',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsDismissAll => 'Alles negeren';

  @override
  String get projectNextStepsEmpty => 'Geen open suggesties.';

  @override
  String get projectNextStepsHideHistory => 'Geschiedenis verbergen';

  @override
  String projectNextStepsLastLooked(String ago) {
    return 'Laatst bekeken $ago.';
  }

  @override
  String projectNextStepsLastRun(String summary, String ago) {
    return 'Laatste run: $summary · $ago';
  }

  @override
  String get projectNextStepsShowHistory => 'Geschiedenis tonen';

  @override
  String projectNextStepsShowMore(int count) {
    return 'Nog $count tonen';
  }

  @override
  String get projectNextStepsSwipeHint =>
      'Veeg een stap naar rechts om hem toe te voegen, naar links om hem te negeren.';

  @override
  String get projectNoProjects => 'Nog geen projecten';

  @override
  String get projectNotFound => 'Project niet gevonden';

  @override
  String projectPickerCreateLabel(String title) {
    return 'Project “$title” maken';
  }

  @override
  String get projectPickerLabel => 'Project';

  @override
  String projectPickerOpenProject(String project) {
    return '$project openen';
  }

  @override
  String get projectPickerUnassigned => 'Geen project';

  @override
  String get projectPickerUpdateFailed =>
      'Het project van de taak kon niet worden gewijzigd. Controleer de categorie en privacy en probeer het opnieuw.';

  @override
  String get projectProposalApply => 'Toepassen';

  @override
  String get projectProposalKeep => 'Laten zoals het is';

  @override
  String get projectProposedTaskSubtitle => 'Taak die de agent wil aanmaken';

  @override
  String get projectProposedTaskTag => 'Voorgesteld';

  @override
  String get projectRecommendationsTitle => 'Hierna';

  @override
  String get projectRecommendationUpdateError =>
      'Ik kon de aanbeveling niet bijwerken.';

  @override
  String get projectsClearFilters => 'Filters wissen';

  @override
  String get projectsEmptyBody =>
      'Maak een project om samenhangende taken, voortgang en agentinzichten te bundelen.';

  @override
  String get projectsEmptyCurrentBody =>
      'Voltooide en gearchiveerde projecten zijn uit beeld. Schakel naar Alles om ze opnieuw te bekijken.';

  @override
  String get projectsEmptyCurrentTitle => 'Geen actuele projecten';

  @override
  String get projectsEmptyFilteredBody =>
      'Pas je zoekopdracht of filters aan om overeenkomende projecten weer te tonen.';

  @override
  String get projectsEmptyFilteredTitle =>
      'Geen projecten passen bij deze weergave';

  @override
  String get projectsEmptyTitle => 'Start je eerste project';

  @override
  String get projectsFilterOnlyOutOfDate => 'Alleen verouderde samenvattingen';

  @override
  String get projectsFilterStatusLabel => 'Status:';

  @override
  String get projectsFilterTooltip => 'Projecten filteren';

  @override
  String get projectShowcaseAiReportTitle => 'AI-verslag';

  @override
  String projectShowcaseBlockedLegend(int count) {
    return '$count Geblokkeerd';
  }

  @override
  String projectShowcaseBlockedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken geblokkeerd',
      one: '$count taak geblokkeerd',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseCompletedLegend(int count) {
    return '$count Voltooid';
  }

  @override
  String get projectShowcaseDescriptionTitle => 'Omschrijving';

  @override
  String projectShowcaseDueDate(String date) {
    return 'Verloopdatum $date';
  }

  @override
  String get projectShowcaseHealthScoreDescription =>
      'Deze score is gebaseerd op taaksnelheid, blokkers en de tijd die nog rest tot de deadline.';

  @override
  String get projectShowcaseHealthScoreTitle => 'Gezondheidsscore';

  @override
  String get projectShowcaseNoResults =>
      'Geen projecten gevonden die overeenkomen met uw zoekopdracht.';

  @override
  String get projectShowcaseOneOnOneReviewsTab => 'One-on-one Reviews';

  @override
  String get projectShowcaseOngoing => 'Lopende';

  @override
  String get projectShowcaseProjectTasksTab => 'Projecttaken';

  @override
  String get projectShowcaseSearchHint => 'Zoeken in projecten';

  @override
  String projectShowcaseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessies',
      one: '$count zitting',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseTasksCompleted(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total voltooide taken',
      one: '$completed/$total taak voltooid',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseUpdatedHoursAgo(int hours) {
    return 'Bijgewerkt ${hours}h geleden';
  }

  @override
  String projectShowcaseUpdatedMinutesAgo(int minutes) {
    return 'Bijgewerkt ${minutes}m geleden';
  }

  @override
  String get projectShowcaseUsefulness => 'Nuttige';

  @override
  String get projectShowcaseViewBlocker => 'Beeldblokker';

  @override
  String get projectsInferenceProfileMissing => 'Inferentieprofiel ontbreekt';

  @override
  String get projectsInferenceProfileNone => 'Geen inferentieprofiel';

  @override
  String get projectsScopeAll => 'Alles';

  @override
  String get projectsScopeCurrent => 'Actueel';

  @override
  String get projectsShowInferenceProfile => 'Inferentieprofiel tonen';

  @override
  String get projectsSortActionable => 'Aandacht nodig';

  @override
  String get projectsSortName => 'Naam';

  @override
  String get projectsSortRecent => 'Recent bijgewerkt';

  @override
  String get projectsSortTargetDate => 'Streefdatum';

  @override
  String get projectsSortTooltip => 'Projecten sorteren';

  @override
  String get projectStatusActive => 'Actief';

  @override
  String get projectStatusArchived => 'Gearchiveerd';

  @override
  String get projectStatusChangeTitle => 'Status wijzigen';

  @override
  String get projectStatusCompleted => 'Voltooid';

  @override
  String get projectStatusMonitoring => 'Toezicht';

  @override
  String get projectStatusOnHold => 'In de wacht';

  @override
  String get projectStatusOpen => 'Open';

  @override
  String get projectSummaryOutdated => 'Samenvatting verouderd.';

  @override
  String projectSummaryOutdatedScheduled(String date, String time) {
    return 'Samenvatting verouderd. Volgende update $date op $time.';
  }

  @override
  String get projectsUnavailableCategory => 'Niet-beschikbare categorie';

  @override
  String get projectTargetDateLabel => 'Streefdatum';

  @override
  String get projectTaskProgressNone => 'Geen taken';

  @override
  String get projectTasksDoneInGroups => 'Afgeronde taken in hun groepen laten';

  @override
  String get projectTasksDueLater => 'Later';

  @override
  String get projectTasksDueNone => 'Geen deadline';

  @override
  String get projectTasksDueOverdue => 'Te laat';

  @override
  String get projectTasksDueThisWeek => 'Deze week';

  @override
  String get projectTasksGroupBy => 'Groeperen op';

  @override
  String get projectTasksGroupByCreationMonth => 'Aanmaakmaand';

  @override
  String get projectTasksGroupByDueWindow => 'Termijn';

  @override
  String get projectTasksGroupByNone => 'Geen';

  @override
  String get projectTasksGroupByPriority => 'Prioriteit';

  @override
  String get projectTasksGroupByStatus => 'Status';

  @override
  String projectTasksGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken',
      one: '1 taak',
    );
    return '$_temp0';
  }

  @override
  String get projectTasksGroupDone => 'Klaar';

  @override
  String get projectTasksSortActionability => 'Aandacht nodig';

  @override
  String get projectTasksSortAndGroup => 'Sorteren en groeperen';

  @override
  String get projectTasksSortBy => 'Sorteren op';

  @override
  String get projectTasksSortCreated => 'Aangemaakt';

  @override
  String get projectTasksSortDueDate => 'Deadline';

  @override
  String get projectTasksSortEstimate => 'Schatting';

  @override
  String get projectTasksSortPriority => 'Prioriteit';

  @override
  String get projectTasksSortRecentlyUpdated => 'Laatst bijgewerkt';

  @override
  String get projectTasksSortTitle => 'Titel';

  @override
  String get projectTimelineTitle => 'Tijdlijn';

  @override
  String projectTimeTracked(String duration) {
    return '$duration bijgehouden';
  }

  @override
  String get projectTitleLabel => 'Projecttitel';

  @override
  String get projectTitleRequired => 'Projecttitel kan niet leeg zijn';

  @override
  String get promptDefaultModelBadge => 'Standaard';

  @override
  String get promptGenerationCardTitle => 'AI Coding Prompt';

  @override
  String get promptGenerationCopiedSnackbar => 'Naar klembord gekopieerd';

  @override
  String get promptGenerationCopyButton => 'Prompt kopiëren';

  @override
  String get promptGenerationCopyTooltip => 'Prompt naar klembord kopiëren';

  @override
  String get promptGenerationExpandTooltip => 'Volledige prompt tonen';

  @override
  String get promptGenerationFullPromptLabel => 'Volledige prompt:';

  @override
  String get promptGenerationPlayTooltip => 'Prompt voorlezen';

  @override
  String get promptSelectionModalTitle =>
      'Voorgeconfigureerde prompt selecteren';

  @override
  String get provisionedSyncCopiedToClipboard => 'Naar klembord gekopieerd';

  @override
  String get provisionedSyncDisconnect =>
      'Synchroniseren op dit apparaat stoppen';

  @override
  String get provisionedSyncDone => 'Verbonden';

  @override
  String get provisionedSyncError => 'Die code werkte niet';

  @override
  String get provisionedSyncErrorConfigurationFailed =>
      'Er ging iets mis tijdens het verbinden. Probeer het opnieuw; blijft het misgaan, controleer dan of het andere apparaat nog synchroniseert.';

  @override
  String get provisionedSyncErrorLoginFailed =>
      'De server accepteerde de inloggegevens van die code niet. Een code werkt niet meer zodra het wachtwoord van het account verandert — haal een verse code op je andere apparaat, of probeer het gewoon opnieuw als alleen de verbinding wegviel.';

  @override
  String get provisionedSyncErrorUntrusted =>
      'Deze code is niet ondertekend door Lotti Sync. Hij is daarom niet gebruikt en er is niets veranderd op dit apparaat. Haal een nieuwe code uit je abonnement of van een van je eigen apparaten.';

  @override
  String get provisionedSyncImportButton => 'Doorgaan';

  @override
  String get provisionedSyncImportHint => 'Plak hier de koppelcode';

  @override
  String get provisionedSyncImportTitle => 'Synchronisatie instellen';

  @override
  String get provisionedSyncJoiningRoom => 'Gedeelde opslag instellen…';

  @override
  String get provisionedSyncLoggingIn => 'Verbinden met je sync-account…';

  @override
  String get provisionedSyncPasteClipboard => 'Plakken vanaf klembord';

  @override
  String get provisionedSyncRetry => 'Opnieuw proberen';

  @override
  String get provisionedSyncRotatingPassword => 'Dit apparaat beveiligen…';

  @override
  String get provisionedSyncSubtitle => 'Apparaten koppelen en beheren';

  @override
  String get provisionedSyncSummaryHomeserver => 'Synchronisatieserver';

  @override
  String get provisionedSyncSummaryUser => 'Sync-account';

  @override
  String get provisionedSyncTitle => 'Apparaten';

  @override
  String get queryActionsAccept => 'Accepteren';

  @override
  String get queryActionsAcceptAll => 'Alles accepteren';

  @override
  String get queryActionsDismiss => 'Afwijzen';

  @override
  String get queryActionsDismissAll => 'Alles afwijzen';

  @override
  String get queryActionsIncomplete =>
      'Sommige wijzigingen konden niet worden toegepast. Reeds toegepaste wijzigingen worden niet herhaald wanneer je het opnieuw probeert.';

  @override
  String get queryActionsReview => 'Voorgestelde wijzigingen';

  @override
  String queryActionsTarget(String target) {
    return 'Voor: $target';
  }

  @override
  String get queryAllSources => 'Alles';

  @override
  String get queryArchiveChat => 'Chat archiveren';

  @override
  String get queryArchiveConfirmation =>
      'Chat gearchiveerd. De conclusies blijven beschikbaar.';

  @override
  String get queryArchivedChats => 'Gearchiveerde chats';

  @override
  String get queryArchivedReadOnly =>
      'Deze chat is gearchiveerd. Herstel deze om het gesprek voort te zetten.';

  @override
  String get queryAsk => 'Vragen';

  @override
  String get queryAskCategory => 'Vraag over deze categorie';

  @override
  String get queryAskProject => 'Vraag over dit project';

  @override
  String get queryAskTask => 'Vraag over deze taak';

  @override
  String get queryAudioFailed =>
      'De audio kon niet worden voorbereid of afgespeeld. Probeer het opnieuw.';

  @override
  String queryAudioListen(String start, String end) {
    return 'Luisteren · $start–$end';
  }

  @override
  String get queryAudioMissingFile =>
      'De opname is nog niet beschikbaar op dit apparaat.';

  @override
  String get queryAudioNoMatch =>
      'Dit citaat kon niet eenduidig aan de opname worden gekoppeld. Je kunt nog steeds het volledige item openen.';

  @override
  String get queryAudioOpenRecording => 'Opname openen';

  @override
  String queryAudioPlaying(String start, String end) {
    return 'Speelt $start–$end af';
  }

  @override
  String get queryAudioPrepare => 'Audiofragment voorbereiden';

  @override
  String get queryAudioPreparing => 'Audio voorbereiden…';

  @override
  String get queryAudioReadAloud => 'Antwoord voorlezen';

  @override
  String get queryAudioReading => 'Antwoord wordt voorgelezen';

  @override
  String get queryAudioRetry => 'Audio opnieuw proberen';

  @override
  String get queryAudioSetupDetails => 'Instellingsdetails';

  @override
  String get queryAudioSetupRequired =>
      'Audiofragmenten vereisen een compatibel transcriptiemodel.';

  @override
  String get queryAudioStale =>
      'De opname is gewijzigd. Bereid de tijdstempels opnieuw voor.';

  @override
  String get queryAudioStop => 'Audio stoppen';

  @override
  String get queryAudioTimingUnavailable =>
      'Selecteer Melious Whisper of een ondersteund Mistral Voxtral-transcriptiemodel in het inferentieprofiel van deze agent om audiofragmenten voor te bereiden. De URL van de provider moet HTTPS gebruiken.';

  @override
  String get queryAudioTooLarge =>
      'Je kunt tijdstempels voorbereiden voor opnamen tot 25 MB. Kies een kleinere opname.';

  @override
  String get queryAudioUploadNotice =>
      'Bij het voorbereiden van tijdstempels wordt deze opname naar de transcriptieprovider gestuurd die voor deze agent is ingesteld.';

  @override
  String get queryCategoryAgent => 'Categorie-agent';

  @override
  String get queryChats => 'Chats';

  @override
  String queryChecked(int count) {
    return 'Gecontroleerde bronnen: $count';
  }

  @override
  String get queryCloseChat => 'Chat sluiten';

  @override
  String get queryCopied => 'Gekopieerd';

  @override
  String get queryCopyQuote => 'Citaat kopiëren';

  @override
  String get queryCoverage => 'Wat is doorzocht?';

  @override
  String get queryCoverageCategory => 'Deze categorie';

  @override
  String get queryCoverageExcluded => 'Andere categorieën zijn niet doorzocht.';

  @override
  String get queryCoverageUnreadable =>
      'Geen doorzoekbare tekst toen dit antwoord werd geschreven. Open de opname om deze te bekijken.';

  @override
  String get queryCoverageWider => 'Andere items in deze categorie';

  @override
  String get queryDeleteChat => 'Chat verwijderen';

  @override
  String get queryDeleteExplanation =>
      'Deze conversatie verwijderen? Kies wat er met de gedeelde conclusies gebeurt. Bronitems blijven intact.';

  @override
  String get queryDeleteForget => 'Verwijderen en conclusies vergeten';

  @override
  String get queryDeleteKeep => 'Verwijderen en conclusies bewaren';

  @override
  String get queryDictated =>
      'Je kunt de transcriptie bewerken voordat je je vraag verstuurt. De audio kan al naar je transcriptieaanbieder zijn verstuurd.';

  @override
  String get queryDraftProvisional => 'Concept · nog niet geverifieerd';

  @override
  String get queryDraftRetracted =>
      'Het conceptantwoord kon niet worden geverifieerd. Probeer het opnieuw.';

  @override
  String get queryEarlierTextOmitted => '[Eerdere tekst niet getoond]';

  @override
  String get queryEmptyBody =>
      'Vraag naar beslissingen en eerder werk. Antwoorden maken onderscheid tussen samenvattingen en exacte passages.';

  @override
  String get queryEmptyBodyTask =>
      'Vraag iets over deze taak, of laat iets wijzigen of schrijven. Wat je hier zegt, hoort bij de taak, net als een notitie.';

  @override
  String get queryExactStoredText => 'Exact opgeslagen tekst';

  @override
  String get queryExactText => 'Exacte tekst tonen';

  @override
  String get queryExampleDecision => 'Wat hebben we afgesproken?';

  @override
  String get queryExampleMeeting =>
      'In welke vergadering hebben we dit besproken?';

  @override
  String get queryExampleSuggestion => 'Was dat een besluit of een voorstel?';

  @override
  String get queryExpanding => 'Andere items in deze categorie controleren…';

  @override
  String get queryFailed =>
      'De zoekopdracht kon niet worden voltooid. Probeer opnieuw.';

  @override
  String get queryForgetConclusions => 'Conclusies vergeten';

  @override
  String get queryHideExactText => 'Exacte tekst verbergen';

  @override
  String get queryHideSurrounding => 'Omringende tekst verbergen';

  @override
  String get queryHomeOnly => 'Alleen eigen bereik';

  @override
  String get queryHomeScope => 'Eigen bereik';

  @override
  String get queryIncomplete =>
      'De zoekdekking is onvolledig. Ontbrekend bewijs betekent niet dat het gesprek nooit heeft plaatsgevonden.';

  @override
  String get queryIncompleteShort =>
      'Sommige bronnen konden niet worden gecontroleerd.';

  @override
  String get queryInferenceUnavailable =>
      'Geen bruikbare AI-configuratie. Stel het model van de agent of het standaardprofiel van de categorie in en probeer opnieuw.';

  @override
  String get queryKeepConclusions => 'Conclusies bewaren';

  @override
  String get queryLaterTextOmitted => '[Latere tekst niet getoond]';

  @override
  String get queryMachineTranscript =>
      'Automatische transcriptie: exacte opgeslagen tekst, niet gecontroleerd aan de hand van de audio.';

  @override
  String queryMemoryCount(int count) {
    return 'Beschikbare conclusies uit eerdere chats: $count';
  }

  @override
  String queryMissingTranscripts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count opnamen hadden geen doorzoekbare tekst toen dit antwoord werd geschreven.',
      one: '1 opname had geen doorzoekbare tekst toen dit antwoord werd geschreven.',
    );
    return '$_temp0';
  }

  @override
  String get queryNewChat => 'Nieuwe chat';

  @override
  String get queryNoAgent =>
      'Dit bereik heeft zijn gebruikelijke agent nodig. Ga terug naar de details om die toe te wijzen.';

  @override
  String get queryNotes => 'Notities';

  @override
  String get queryOpenCurrentEntry => 'Huidig item openen';

  @override
  String get queryOpenEntry => 'Item openen';

  @override
  String get queryOriginalsHome =>
      'Raadpleegt alleen deze taak en de direct gekoppelde items.';

  @override
  String get queryOtherProject => 'Buiten het eigen bereik';

  @override
  String get queryPreparingAnswer => 'Antwoord voorbereiden…';

  @override
  String queryReachCategory(String category) {
    return 'Zoekt binnen dit bereik en in $category.';
  }

  @override
  String queryReachCategoryOnly(String category) {
    return 'Zoekt binnen $category.';
  }

  @override
  String get queryReachHome =>
      'Zoekt alleen binnen dit bereik en de gekoppelde items.';

  @override
  String get queryReachUncategorized =>
      'Zoekt alleen in deze taak en de rechtstreeks gekoppelde items zonder categorie.';

  @override
  String get queryRecall => 'Dit antwoord gebruikte opgeslagen conclusies.';

  @override
  String get queryRecordings => 'Opnamen';

  @override
  String get queryRecordingTranscript => 'Transcript van de opname';

  @override
  String get queryRenameChat => 'Chat hernoemen';

  @override
  String get queryRestoreChat => 'Chat herstellen';

  @override
  String querySavedConclusion(String date) {
    return 'Conclusie opgeslagen op $date';
  }

  @override
  String get querySavedQuote =>
      'Dit opgeslagen citaat geeft de bron weer op het moment van het antwoord.';

  @override
  String querySavedVersion(String version) {
    return 'Opgeslagen versie: $version';
  }

  @override
  String get querySavedVersionUnavailable => 'Versiedatum niet beschikbaar';

  @override
  String get querySearching => 'Beschikbare informatie raadplegen…';

  @override
  String get querySearchScope => 'Zoekbereik en filters';

  @override
  String querySourceAction(String action, String source) {
    return '$action: $source';
  }

  @override
  String get querySourceChanged => 'Bron is gewijzigd';

  @override
  String get querySourceDeleted => 'Bron verwijderd';

  @override
  String get querySourceMoved => 'Bron verplaatst naar een andere categorie';

  @override
  String get querySummaryBased => 'Gebaseerd op samenvattingen';

  @override
  String get querySummaryCoverage =>
      'Dit antwoord gebruikt taak- of projectsamenvattingen. De oorspronkelijke items zijn niet geraadpleegd.';

  @override
  String get querySummaryCurrent =>
      'Open een taak of project om de huidige samenvatting te bekijken. Die kan sinds dit antwoord zijn gewijzigd.';

  @override
  String get querySummaryIncomplete =>
      'Er ontbreekt informatie in de beschikbare samenvattingen.';

  @override
  String get querySummaryOwners => 'Over dit antwoord';

  @override
  String get querySurroundingLimit =>
      'Dit is het opgeslagen fragment, dat mogelijk niet het hele gesprek bevat.';

  @override
  String get querySurroundingText => 'Omringende tekst tonen';

  @override
  String get queryTranscribing =>
      'Je opname wordt uitgeschreven. Je aanbieder heeft de audio mogelijk al ontvangen.';

  @override
  String get queryUnavailable =>
      'Dit bereik is niet meer beschikbaar met je huidige zichtbaarheidsinstellingen.';

  @override
  String get queryUnread => 'Nieuw antwoord';

  @override
  String queryWelcomeCategory(String agentName) {
    return 'Vraag $agentName naar deze categorie';
  }

  @override
  String queryWelcomeProject(String agentName) {
    return 'Vraag $agentName naar dit project';
  }

  @override
  String queryWelcomeTask(String agentName) {
    return 'Vraag $agentName naar deze taak';
  }

  @override
  String get queryWriteItNow => 'Schrijf het nu';

  @override
  String get queueCatchUpNowButton => 'Nu inhalen';

  @override
  String get queueCatchUpNowDone => 'De inhaalslag is aan het draineren.';

  @override
  String queueCatchUpNowError(String reason) {
    return 'Inhaalactie mislukt: $reason';
  }

  @override
  String get queueDepthCardEmpty => 'Wachtrij leeg .. werknemer is ingehaald.';

  @override
  String get queueDepthCardLoading => 'Lezen van wachtrijdiepte...';

  @override
  String get queueDepthCardTitle => 'Inkomende wachtrij';

  @override
  String get queueFetchAllHistoryCancel => 'Annuleren';

  @override
  String queueFetchAllHistoryCancelled(int events) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events gebeurtenissen',
      one: '1 gebeurtenis',
      zero: 'geen gebeurtenissen',
    );
    return 'Geannuleerd $_temp0 Tot nu toe gehaald.';
  }

  @override
  String get queueFetchAllHistoryClose => 'Sluiten';

  @override
  String get queueFetchAllHistoryDescription =>
      'Loopt de hele zichtbare geschiedenis van de kamer in de wachtrij. Veilig te annuleren; een latere run hervat van waar de paginatie gestopt is.';

  @override
  String queueFetchAllHistoryDone(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pagina\'s',
      one: '1 pagina',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pagina\'s',
      one: '1 pagina',
    );
    String _temp2 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events gebeurtenissen opgehaald in $_temp0.',
      one: '1 gebeurtenis opgehaald in $_temp1.',
      zero: 'Geen gebeurtenissen opgehaald.',
    );
    return '$_temp2';
  }

  @override
  String queueFetchAllHistoryError(String reason) {
    return 'Ophalen gestopt: $reason';
  }

  @override
  String get queueFetchAllHistoryErrorUnknown =>
      'De ophaalhaling stopte onverwacht.';

  @override
  String queueFetchAllHistoryProgress(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Pagina $pages · $events gebeurtenissen opgehaald',
      one: 'Pagina $pages · 1 gebeurtenis opgehaald',
    );
    return '$_temp0';
  }

  @override
  String get queueFetchAllHistoryTitle => 'Geschiedenis ophalen';

  @override
  String queueSkippedBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overgeslagen',
      one: '1 overgeslagen',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedCardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Synchroniseer gebeurtenissen die de wachtrij heeft opgegeven. Tik op opnieuw proberen om opnieuw te starten.',
      one: '1 synchronisatie-gebeurtenis waarmee de wachtrij is gestopt. Tik op opnieuw proberen om opnieuw te vervoegen.',
    );
    return '$_temp0';
  }

  @override
  String get queueSkippedCardTitle => 'Overgeslagen gebeurtenissen';

  @override
  String get queueSkippedRetryAll =>
      'Overgeslagen gebeurtenissen opnieuw proberen';

  @override
  String queueSkippedRetryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gebeurtenissen in de wachtrij voor opnieuw proberen.',
      one: '1 gebeurtenis in de wachtrij voor opnieuw proberen.',
      zero: 'Geen overgeslagen gebeurtenissen om opnieuw te proberen.',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedRetryAllError(String reason) {
    return 'Opnieuw proberen mislukt: $reason';
  }

  @override
  String get readAloudBack => '15 seconden terug';

  @override
  String get readAloudContinue => 'Verder voorlezen';

  @override
  String get readAloudFollow => 'Meelezen';

  @override
  String get readAloudForward => '15 seconden vooruit';

  @override
  String readAloudListen(int minutes) {
    return 'Luisteren · ongeveer $minutes min';
  }

  @override
  String get readAloudPause => 'Voorlezen pauzeren';

  @override
  String get readAloudPlayAgain => 'Opnieuw afspelen';

  @override
  String get readAloudPosition => 'Leespositie';

  @override
  String readAloudSpeed(String speed) {
    return 'Voorleessnelheid $speed×';
  }

  @override
  String recordingStripBackTo(String subject) {
    return 'Terug naar $subject';
  }

  @override
  String get recordingStripPausedFor => 'Gepauzeerd';

  @override
  String get recordingStripPausedHere => 'Gepauzeerd hier';

  @override
  String get recordingStripRecordingFor => 'Opname voor';

  @override
  String get recordingStripRecordingHere => 'Opname hier';

  @override
  String get recordingStripVoiceNote => 'Spraaknotitie';

  @override
  String get referenceImageContinue => 'Doorgaan';

  @override
  String referenceImageContinueWithCount(int count) {
    return 'Doorgaan ($count)';
  }

  @override
  String get referenceImageLoadError =>
      'Kon afbeeldingen niet laden. Probeer het opnieuw.';

  @override
  String referenceImageSelectionSubtitle(int maxImages) {
    return 'Kies maximaal $maxImages afbeeldingen om de visuele stijl van de AI te begeleiden';
  }

  @override
  String get referenceImageSelectionTitle => 'Selecteer referentieafbeeldingen';

  @override
  String get referenceImageSkip => 'Overslaan';

  @override
  String relationshipAboutShowAll(int count) {
    return 'Alles tonen ($count)';
  }

  @override
  String get relationshipAboutShowLess => 'Minder tonen';

  @override
  String relationshipAboutTitle(String name) {
    return 'Over $name';
  }

  @override
  String get relationshipActionCall => 'Bellen';

  @override
  String get relationshipActionEmail => 'E-mail';

  @override
  String get relationshipActionFailed => 'Niets op dit apparaat kan dat openen';

  @override
  String get relationshipActionMessage => 'Bericht';

  @override
  String get relationshipAddChannelButton => 'Contactgegeven toevoegen';

  @override
  String get relationshipAddChannelFromContacts => 'of uit contacten';

  @override
  String relationshipAddNote(String name) {
    return 'Notitie over $name toevoegen';
  }

  @override
  String get relationshipAddPhotos => 'Foto’s toevoegen';

  @override
  String relationshipAddToTimeline(String name) {
    return 'Toevoegen aan de tijdlijn van $name';
  }

  @override
  String get relationshipAgentFailedBody =>
      'De provider gaf een fout voordat de briefing geschreven was. Je check-ins zijn ongewijzigd.';

  @override
  String get relationshipAgentFailedNoModel =>
      'Er is geen model ingesteld voor briefings. Kies er een, of voeg er een toe in AI-instellingen.';

  @override
  String get relationshipAgentFailedPlain => 'Laatste run mislukt';

  @override
  String relationshipAgentLastRunFailed(String time) {
    return 'Laatste run mislukt · $time';
  }

  @override
  String relationshipAgentNoBriefingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Nog geen briefing. „Nu bijwerken“ schrijft er een op basis van je $count check-ins; het ziet nooit het telefoonnummer of het e-mailadres.',
      one: 'Nog geen briefing. „Nu bijwerken“ schrijft er een op basis van je check-in; het ziet nooit het telefoonnummer of het e-mailadres.',
      zero: 'Nog geen briefing. „Nu bijwerken“ schrijft er een zodra je een check-in hebt gelogd; het ziet nooit het telefoonnummer of het e-mailadres.',
    );
    return '$_temp0';
  }

  @override
  String relationshipAgentNotEnrolledBody(String name) {
    return 'Zet herinneringen aan voor $name voor een chat, een seintje als het even geleden is, en een briefing.';
  }

  @override
  String get relationshipAgentPausedBody =>
      'Briefings pauzeren zolang deze persoon slapend of gearchiveerd is.';

  @override
  String relationshipAgentSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
    );
    return 'Bronnen: $_temp0 · contactkanalen worden nooit verstuurd';
  }

  @override
  String get relationshipAgentTryAgain => 'Opnieuw proberen';

  @override
  String get relationshipAgentWatching => 'Agent houdt het in de gaten';

  @override
  String relationshipAgentWatchingNextLook(String day) {
    return 'Agent houdt het in de gaten · volgende blik $day';
  }

  @override
  String get relationshipAgentWriting => 'Briefing wordt geschreven…';

  @override
  String relationshipBannerSemanticLabel(String personName) {
    return 'Relatiebanner voor $personName';
  }

  @override
  String get relationshipBirthdayAdd => 'Verjaardag toevoegen';

  @override
  String get relationshipBirthdayLabel => 'Verjaardag';

  @override
  String get relationshipBriefingRequestFailed =>
      'Kon de briefing niet aanvragen.';

  @override
  String get relationshipBriefingTitle => 'Briefing';

  @override
  String relationshipBringUpBefore(String day) {
    return 'Bespreken vóór $day';
  }

  @override
  String relationshipCadenceEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Elke $days dagen',
      one: 'Elke dag',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCadenceFortnightly => 'Om de twee weken';

  @override
  String get relationshipCadenceMonthly => 'Maandelijks';

  @override
  String get relationshipCadenceOnTrack => 'op schema';

  @override
  String get relationshipCadencePromptLabel => 'Hoe vaak?';

  @override
  String get relationshipCadenceQuarterly => 'Elk kwartaal';

  @override
  String get relationshipCadenceWeekly => 'Wekelijks';

  @override
  String relationshipCallConfirmTitle(String name) {
    return '$name bellen?';
  }

  @override
  String get relationshipCaptureCheckIn => 'Vastleggen als check-in';

  @override
  String relationshipCaptureDue(String day) {
    return 'Vervalt $day';
  }

  @override
  String relationshipCaptureFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items opbergen',
      one: '1 item opbergen',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCaptureFileFailed =>
      'Sommige items konden niet worden opgeborgen. Ze staan er nog.';

  @override
  String get relationshipCaptureHeard => 'Dit heb ik gehoord';

  @override
  String get relationshipCaptureKeepVoiceNote => 'Bewaren als spraaknotitie';

  @override
  String get relationshipCaptureKeptNoSorter =>
      'Opgeslagen als spraaknotitie, met haar woorden. Geen model kan haar sorteren.';

  @override
  String get relationshipCaptureKeptNothingToFile =>
      'Opgeslagen als spraaknotitie – er staat niets in om apart op te bergen.';

  @override
  String get relationshipCaptureKeptNoTranscriber =>
      'Opgeslagen als spraaknotitie. Nog niets kan haar transcriberen.';

  @override
  String get relationshipCaptureKeptNoWords =>
      'Opgeslagen als spraaknotitie. Er kwamen geen woorden door.';

  @override
  String get relationshipCaptureKeptSortFailed =>
      'Opgeslagen als spraaknotitie, met haar woorden. Sorteren lukte niet – probeer later Sorteren op haar regel.';

  @override
  String get relationshipCaptureListening => 'Luisteren…';

  @override
  String get relationshipCaptureMeeting => 'Een afspraak plannen';

  @override
  String get relationshipCaptureNoDue => 'Geen vervaldatum';

  @override
  String get relationshipCaptureNote => 'Bewaren als notitie';

  @override
  String relationshipCaptureNotPlaced(String name) {
    return 'De opname staat in je dagboek, maar kon niet op de tijdlijn van $name worden gezet.';
  }

  @override
  String get relationshipCaptureSorting => 'Ik sorteer wat je zei…';

  @override
  String get relationshipCaptureTask => 'Een taak toevoegen';

  @override
  String relationshipCaptureTitle(String name) {
    return 'Praat over $name';
  }

  @override
  String relationshipCaptureUnsortedTitle(String name) {
    return 'Sorteren wat je over $name zei?';
  }

  @override
  String get relationshipChatAgentName => 'Briefingagent';

  @override
  String get relationshipChatAgentSubtitle =>
      'Kent je check-ins, niet de contactgegevens';

  @override
  String relationshipChatAgentTitle(String name) {
    return '$name · briefingagent';
  }

  @override
  String relationshipChatEmpty(String name) {
    return 'Begin een gesprek met de briefingagent over $name.';
  }

  @override
  String relationshipChatPlaceholder(String name) {
    return 'Praat met de agent over $name…';
  }

  @override
  String get relationshipChatTooltip => 'Chat over deze persoon';

  @override
  String get relationshipChatUnavailable =>
      'Nog geen agent — zet eerst herinneringen aan voor deze persoon.';

  @override
  String get relationshipCheckInAddComment => 'Opmerking toevoegen';

  @override
  String get relationshipCheckInAddPhoto => 'Foto';

  @override
  String relationshipCheckInCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opmerkingen',
      one: '1 opmerking',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInEmpty =>
      'Nog niets toegevoegd. Voeg een opmerking, een opname of een foto toe.';

  @override
  String get relationshipCheckInGone => 'Deze check-in bestaat niet meer.';

  @override
  String relationshipCheckInPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String relationshipCheckInRecordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opnames',
      one: '1 opname',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInReminderBody =>
      'Een goed moment om contact op te nemen.';

  @override
  String relationshipCheckInReminderTitle(String name) {
    return 'Even contact met $name?';
  }

  @override
  String get relationshipCheckInsLabel => 'Check-ins';

  @override
  String relationshipCheckInTitle(String name) {
    return 'Check-in met $name';
  }

  @override
  String relationshipCheckInVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count video\'s',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get relationshipContactLinked => 'Contactgegevens gekopieerd';

  @override
  String get relationshipContactLinkFailed =>
      'Kon de contactgegevens niet opslaan';

  @override
  String get relationshipContactMissing =>
      'Dat contact staat niet op dit apparaat';

  @override
  String get relationshipContactNoChanges => 'Niets nieuws om te kopiëren';

  @override
  String relationshipCreateTask(String name) {
    return 'Taak voor $name toevoegen';
  }

  @override
  String get relationshipCreateTitle => 'Persoon toevoegen';

  @override
  String relationshipDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen te laat',
      one: '1 dag te laat',
    );
    return '$_temp0';
  }

  @override
  String get relationshipDeleteConfirmMessage =>
      'Ook alle check-ins worden verwijderd. Dit kan niet ongedaan worden gemaakt.';

  @override
  String relationshipDeleteConfirmTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get relationshipDeleteMenuItem => 'Persoon verwijderen';

  @override
  String get relationshipDiscardChangesMessage =>
      'Je wijzigingen verwerpen? Niets van wat je hebt ingevuld is opgeslagen.';

  @override
  String relationshipDueDay(String day) {
    return 'Voor $day';
  }

  @override
  String get relationshipDueToday => 'Vandaag aan de beurt';

  @override
  String relationshipDurationHours(int hours) {
    return '$hours u';
  }

  @override
  String relationshipDurationHoursMinutes(int hours, String minutes) {
    return '$hours u $minutes';
  }

  @override
  String relationshipDurationMinutes(int count) {
    return '$count min';
  }

  @override
  String get relationshipEditTitle => 'Persoon bewerken';

  @override
  String get relationshipErrorCreateFailed =>
      'Kon de persoon niet opslaan. Probeer het opnieuw.';

  @override
  String get relationshipErrorDeleteFailed =>
      'Kon de persoon niet verwijderen. Probeer het opnieuw.';

  @override
  String get relationshipErrorLinkTaskFailed =>
      'Kon de taak niet koppelen. Probeer het opnieuw.';

  @override
  String get relationshipErrorUpdateFailed =>
      'Kon de wijzigingen niet opslaan. Probeer het opnieuw.';

  @override
  String get relationshipFormCategoryProfileHint =>
      'Tenzij je zelf een AI-instelling voor hun agent kiest, maakt die briefings met het AI-profiel dat deze categorie noemt, of met je standaard als ze er geen noemt.';

  @override
  String get relationshipFormImportantBody =>
      'Zet een briefing, seintjes en een chat aan. Notities van check-ins gaan naar de agent, contactgegevens nooit.';

  @override
  String relationshipFormImportantBodyNamed(String name) {
    return 'Zet een briefing, seintjes en een chat aan voor $name. Notities van check-ins gaan naar de agent, contactgegevens nooit.';
  }

  @override
  String get relationshipFormReachTitle => 'Hoe je ze bereikt';

  @override
  String get relationshipFormWhoTitle => 'Wie';

  @override
  String get relationshipHealthNeedsAttention => 'Vraagt aandacht';

  @override
  String get relationshipHealthSteady => 'Stabiel';

  @override
  String get relationshipHealthStrained => 'Gespannen';

  @override
  String get relationshipHealthThriving => 'Bloeiend';

  @override
  String get relationshipImportAction => 'Importeren uit contacten';

  @override
  String relationshipImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personen toegevoegd',
      one: '1 persoon toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportConfirmButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personen toevoegen',
      one: '1 persoon toevoegen',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportEmpty => 'Geen contacten op dit apparaat';

  @override
  String get relationshipImportFailed => 'Kon niemand toevoegen';

  @override
  String get relationshipImportGrantButton => 'Toegang toestaan';

  @override
  String get relationshipImportImportantBody =>
      'Briefings, seintjes en een chat. Zonder dit loopt er niets vanzelf.';

  @override
  String get relationshipImportNoMatches =>
      'Geen contacten komen overeen met je zoekopdracht';

  @override
  String get relationshipImportOpenSettings => 'Instellingen openen';

  @override
  String get relationshipImportPermissionBody =>
      'Lotti leest je contacten alleen zolang deze kiezer open is en kopieert alleen de personen die je kiest.';

  @override
  String get relationshipImportRetry => 'Opnieuw proberen';

  @override
  String relationshipImportReviewButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nakijken',
      one: '1 nakijken',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportReviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count personen geselecteerd · contactgegevens blijven op dit apparaat',
      one: '1 persoon geselecteerd · contactgegevens blijven op dit apparaat',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportReviewTitle => 'Voordat je ze toevoegt';

  @override
  String get relationshipImportSearchHint => 'Contacten zoeken';

  @override
  String get relationshipImportSelectHint =>
      'Vink de mensen aan die je wilt toevoegen. In de volgende stap kies je voor wie je herinneringen wilt.';

  @override
  String get relationshipImportSettingsBody =>
      'Toegang tot contacten staat uit. Zet het aan in de systeeminstellingen om personen te importeren.';

  @override
  String get relationshipImportTitle => 'Personen toevoegen';

  @override
  String get relationshipImportUnsupported =>
      'Contacten importeren kan op telefoons en tablets. Voer de contactgegevens hier met de hand in.';

  @override
  String get relationshipJustAdded => 'Net toegevoegd';

  @override
  String get relationshipKnownTermsBody =>
      'Mensen, huisdieren en plekken die je bij hen noemt, gescheiden door puntkomma\'s. Ingesproken check-ins spellen ze zo.';

  @override
  String get relationshipKnownTermsHint => 'Sam; Luna; Lissabon';

  @override
  String get relationshipKnownTermsLabel => 'Namen die langskomen';

  @override
  String relationshipLastSpoke(String time) {
    return 'laatst gesproken $time';
  }

  @override
  String get relationshipLinkContact => 'Contact koppelen';

  @override
  String get relationshipLinkedTasksLabel => 'Taken';

  @override
  String get relationshipLogCheckIn => 'Check-in vastleggen';

  @override
  String relationshipMeetingDefaultTitle(String name) {
    return 'Afspraak met $name';
  }

  @override
  String get relationshipMeetingSave => 'Afspraak plannen';

  @override
  String get relationshipMeetingSaveFailed =>
      'De afspraak kon niet worden gepland.';

  @override
  String get relationshipMeetingStartsLabel => 'Begint';

  @override
  String relationshipMeetingStartsSemantics(String time) {
    return 'Begint: $time. Wijzigen';
  }

  @override
  String get relationshipMeetingTitleLabel => 'Titel';

  @override
  String get relationshipMoreActions => 'Meer acties';

  @override
  String get relationshipNameLabel => 'Naam';

  @override
  String get relationshipNameRequired => 'Een naam is verplicht';

  @override
  String relationshipNextDueOn(String day) {
    return 'Volgende keer $day';
  }

  @override
  String get relationshipNextMeetingLabel => 'Volgende afspraak';

  @override
  String relationshipNextTimeFromEarlier(String day) {
    return 'Uit je check-in van $day';
  }

  @override
  String get relationshipNicknameLabel => 'Bijnaam';

  @override
  String get relationshipNoteHint =>
      'Waar jullie elkaar ontmoetten, waar ze van houden, een cadeau-idee…';

  @override
  String get relationshipNotEnrolled => 'Zonder herinneringen';

  @override
  String get relationshipNotePin => 'Vastzetten bij Over';

  @override
  String get relationshipNoteSaveFailed =>
      'De notitie kon niet worden opgeslagen.';

  @override
  String relationshipNoteSheetTitle(String name) {
    return 'Notitie over $name';
  }

  @override
  String get relationshipNotFound =>
      'Deze persoon staat niet meer in je lijst.';

  @override
  String get relationshipPageLoadFailed =>
      'De pagina van deze persoon is niet geladen.';

  @override
  String get relationshipPayAttentionTo => 'Let op';

  @override
  String get relationshipPhotoAddBanner => 'Banner toevoegen';

  @override
  String get relationshipPhotoAdjustCrop => 'Uitsnede aanpassen';

  @override
  String get relationshipPhotoBanner => 'Banner';

  @override
  String get relationshipPhotoCardTitle => 'Foto';

  @override
  String get relationshipPhotoChange => 'Wijzigen';

  @override
  String get relationshipPhotoChoose => 'Kiezen uit bibliotheek';

  @override
  String get relationshipPhotoDragToReposition => 'Sleep om te verplaatsen';

  @override
  String get relationshipPhotoFace => 'Gezicht';

  @override
  String get relationshipPhotoPaste => 'Plakken';

  @override
  String get relationshipPhotoPrivacy =>
      'Alleen op je apparaten · de agent ziet hem nooit';

  @override
  String get relationshipPhotoRemove => 'Foto verwijderen';

  @override
  String get relationshipPhotoRemoveAction => 'Verwijderen';

  @override
  String get relationshipPhotoSaveFailed => 'Kon de foto niet opslaan';

  @override
  String get relationshipPhotoSectionIntro =>
      'Alleen op je apparaten · de agent ziet hem nooit · wijzigingen worden meteen bewaard';

  @override
  String relationshipPhotoSheetTitle(String name) {
    return 'Foto van $name';
  }

  @override
  String get relationshipPickerSearchHint => 'Mensen zoeken';

  @override
  String relationshipPlanMeeting(String name) {
    return 'Plan een afspraak met $name';
  }

  @override
  String relationshipPostCallAskCall(String name) {
    return 'Heb je $name bereikt?';
  }

  @override
  String relationshipPostCallAskMessage(String name) {
    return 'Heb je $name geschreven?';
  }

  @override
  String get relationshipPostCallDismiss => 'Niet deze keer';

  @override
  String relationshipPostCallMeta(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'ongeveer $minutes min',
      one: 'ongeveer 1 min',
      zero: 'minder dan een minuut',
    );
    return 'begonnen om $time · $_temp0';
  }

  @override
  String get relationshipPostCallYes => 'Ja, vastleggen';

  @override
  String relationshipProposalAdded(String title) {
    return 'Toegevoegd → $title';
  }

  @override
  String relationshipProposalEvidence(String date) {
    return 'Uit de check-in van $date';
  }

  @override
  String get relationshipProposalUndoFailed =>
      'Ongedaan maken is mislukt. De taak is mogelijk gewijzigd.';

  @override
  String get relationshipReachPrivacy =>
      'Blijft op dit apparaat · nooit gedeeld met de AI';

  @override
  String get relationshipRelinkContact => 'Ander contact koppelen';

  @override
  String get relationshipReminderPausedBody =>
      'Dan komt hij terug, tenzij je eerst een check-in vastlegt.';

  @override
  String relationshipReminderPausedTitle(String time) {
    return 'Herinnering gepauzeerd tot $time';
  }

  @override
  String get relationshipReminderSnoozeLonger => 'Langer snoozen';

  @override
  String get relationshipRemindersOfferTitle => 'Herinneringen en briefings';

  @override
  String relationshipRemindersPillSemantics(String cadence) {
    return 'Herinneringen: $cadence. Tik om te wijzigen.';
  }

  @override
  String get relationshipRemindersSheetTitle => 'Herinneringen';

  @override
  String get relationshipRemindersSwitchLabel =>
      'Herinner me eraan contact te houden';

  @override
  String get relationshipsEmptyHint =>
      'Noteer een regel nadat jullie gesproken hebben. Lotti laat zien wie je al een tijd niet hebt gesproken en herinnert je eraan als je dat wilt.';

  @override
  String get relationshipsEmptyState =>
      'Voeg de mensen toe met wie je dichtbij wilt blijven.';

  @override
  String get relationshipsGroupDue => 'Aan de beurt';

  @override
  String get relationshipsLoadFailed => 'Je personen zijn niet geladen.';

  @override
  String get relationshipSortThis => 'Sorteren';

  @override
  String get relationshipsPageTitle => 'Mensen';

  @override
  String relationshipsSearchNoMatch(String query) {
    return 'Niemand komt overeen met „$query“';
  }

  @override
  String get relationshipsSelectPersonHint =>
      'Kies iemand om de pagina te zien.';

  @override
  String get relationshipsSummaryDueNow => 'Nu aan de beurt';

  @override
  String relationshipsSummaryEnrolled(int count) {
    return '/ $count met herinneringen';
  }

  @override
  String relationshipsSummaryNextDue(String name, String day) {
    return 'Volgende: $name · $day';
  }

  @override
  String get relationshipsSummaryNextDueCaption => 'Eerstvolgende';

  @override
  String get relationshipsSummaryNoneDue => 'Niemand aan de beurt';

  @override
  String relationshipsSummaryNotEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personen zonder herinneringen',
      one: '1 persoon zonder herinneringen',
    );
    return '$_temp0';
  }

  @override
  String get relationshipStatusActive => 'Actief';

  @override
  String get relationshipStatusArchived => 'Gearchiveerd';

  @override
  String get relationshipStatusDormant => 'Sluimerend';

  @override
  String get relationshipStatusFieldLabel => 'Status';

  @override
  String relationshipStatusLineAdded(String cadence) {
    return 'Net toegevoegd · $cadence';
  }

  @override
  String relationshipStatusLineAddedFirstDue(String cadence, String day) {
    return 'Net toegevoegd · $cadence · eerste keer voor $day';
  }

  @override
  String get relationshipStatusLineAddedNoCadence => 'Net toegevoegd';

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
    return 'Nog niets hier. Spreek in na je gesprek met $name, of voeg een notitie, een taak of foto’s toe.';
  }

  @override
  String get relationshipTimelineFilterAll => 'Alles';

  @override
  String get relationshipTimelineFilterEmpty => 'Nog niets onder dit filter.';

  @override
  String get relationshipTimelineFilterMeetings => 'Gebeurtenissen';

  @override
  String get relationshipTimelineFilterNotes => 'Notities';

  @override
  String get relationshipTimelineFilterPhotos => 'Foto’s';

  @override
  String get relationshipTimelineMeeting => 'Gebeurtenis';

  @override
  String get relationshipTimelineMeetingCalledOff => 'Afgezegd';

  @override
  String get relationshipTimelineNote => 'Notitie';

  @override
  String relationshipTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get relationshipTimelineShowAll => 'Alles tonen';

  @override
  String get relationshipTimelineTask => 'Taak';

  @override
  String relationshipTimelineTaskDoneAt(String time) {
    return 'Klaar $time';
  }

  @override
  String relationshipTimelineTaskOverdue(String day) {
    return 'Te laat sinds $day';
  }

  @override
  String get relationshipTimelineThisWeek => 'Deze week';

  @override
  String get relationshipTimelineTitle => 'Tijdlijn';

  @override
  String get relationshipTimelineToday => 'Vandaag';

  @override
  String get relationshipTimelineUpcoming => 'Binnenkort';

  @override
  String get relationshipTimelineVoiceNote => 'Spraaknotitie';

  @override
  String get relationshipTimestampToday => 'Vandaag';

  @override
  String get relationshipTimestampYesterday => 'Gisteren';

  @override
  String get relationshipTryAgain => 'Opnieuw proberen';

  @override
  String get relationshipTurnOnReminders => 'Herinneringen aanzetten';

  @override
  String get relationshipTurnRemindersOff => 'Herinneringen uitzetten';

  @override
  String get relationshipUpdateFromContact => 'Bijwerken vanuit contact';

  @override
  String get reportTodoAddFailed =>
      'Kon niet aan de checklist worden toegevoegd';

  @override
  String get reportTodoAddToChecklist => 'Aan checklist toevoegen';

  @override
  String get reportTodoOnChecklist => 'Staat op de checklist';

  @override
  String get researchPromptGenerationCardTitle => 'Onderzoeksprompt';

  @override
  String get saveButton => 'Opslaan';

  @override
  String get saveButtonLabel => 'Opslaan';

  @override
  String get saveFailedRetry => 'Dat is niet opgeslagen — probeer het opnieuw.';

  @override
  String get saveLabel => 'Opslaan';

  @override
  String get saveShortcutTooltip => 'Opslaan';

  @override
  String get saveSuccessful => 'Opgeslagen met succes';

  @override
  String get searchHint => 'Zoeken...';

  @override
  String get searchRelatedByMeaningSection => 'Verwant qua betekenis';

  @override
  String get searchTasksHint => 'Zoeken taken…';

  @override
  String get selectButton => 'Selecteren';

  @override
  String get selectColor => 'Een kleur selecteren';

  @override
  String get selectLanguage => 'Taal selecteren';

  @override
  String get sessionRatingCardLabel => 'Sessiebeoordeling';

  @override
  String get sessionRatingChallengeJustRight => 'Precies goed';

  @override
  String get sessionRatingChallengeTooEasy => 'Te makkelijk';

  @override
  String get sessionRatingChallengeTooHard => 'Te uitdagend';

  @override
  String get sessionRatingDifficultyLabel => 'Dit werk voelde...';

  @override
  String get sessionRatingEditButton => 'Waardering bewerken';

  @override
  String get sessionRatingEnergyQuestion => 'Hoe energiek voelde je je?';

  @override
  String get sessionRatingFocusQuestion => 'Hoe geconcentreerd was je?';

  @override
  String get sessionRatingNoteHint => 'Snelnote (facultatief)';

  @override
  String get sessionRatingProductivityQuestion =>
      'Hoe productief was deze sessie?';

  @override
  String get sessionRatingRateAction => 'Sessie beoordelen';

  @override
  String get sessionRatingSaveButton => 'Opslaan';

  @override
  String get sessionRatingSaveError =>
      'Opslaan van rating is mislukt. Probeer het opnieuw.';

  @override
  String get sessionRatingSkipButton => 'Overslaan';

  @override
  String get sessionRatingTitle => 'Deze sessie beoordelen';

  @override
  String get sessionRatingViewAction => 'Waardering weergeven';

  @override
  String get settingsAboutAppInformation => 'App-informatie';

  @override
  String get settingsAboutAppTagline => 'Je persoonlijke dagboek';

  @override
  String get settingsAboutBuildType => 'Bouwtype';

  @override
  String get settingsAboutDailyOsPersonalizationTitle =>
      'Daily OS-personalisatie';

  @override
  String get settingsAboutDailyOsUserNameHelper =>
      'Gebruikt voor de dagelijkse OS begroeting en gesynchroniseerd op uw apparaten.';

  @override
  String get settingsAboutDailyOsUserNameLabel => 'Je naam';

  @override
  String get settingsAboutJournalEntries => 'Journal Inzendingen';

  @override
  String get settingsAboutPlatform => 'Platform';

  @override
  String get settingsAboutTitle => 'Over Lotti';

  @override
  String get settingsAboutVersion => 'Versie';

  @override
  String get settingsAboutYourData => 'Je gegevens';

  @override
  String get settingsAdvancedAboutSubtitle =>
      'Meer informatie over de Lotti-toepassing';

  @override
  String get settingsAdvancedHealthImportSubtitle =>
      'Invoer van gezondheidsgerelateerde gegevens uit externe bronnen';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Onderhoudstaken uitvoeren om de prestaties van de toepassing te optimaliseren';

  @override
  String get settingsAdvancedManualLanguageSubtitle =>
      'Kies welke taal u de Lotti handleiding in opent';

  @override
  String get settingsAdvancedOutboxSubtitle => 'Synchronisatie-items beheren';

  @override
  String get settingsAdvancedSubtitle =>
      'Geavanceerde instellingen en onderhoud';

  @override
  String get settingsAdvancedTitle => 'Geavanceerde instellingen';

  @override
  String get settingsAgentsInstancesSubtitle => 'Werktuig';

  @override
  String get settingsAgentsPendingWakesSubtitle => 'Geplande wektimers';

  @override
  String get settingsAgentsSoulsSubtitle =>
      'Lange-levende agent persoonlijkheden';

  @override
  String get settingsAgentsTemplatesSubtitle => 'Gedeelde agent blauwdrukken';

  @override
  String get settingsAiModelsSubtitle =>
      'Per provider model rijen en mogelijkheden';

  @override
  String get settingsAiModelsTitle => 'Modellen';

  @override
  String get settingsAiProfilesSubtitle => 'Aanbieders en modellen';

  @override
  String get settingsAiProfilesTitle => 'Inferentieprofielen';

  @override
  String get settingsAiProvidersSubtitle =>
      'Aangesloten AI-providers en sleutels';

  @override
  String get settingsAiProvidersTitle => 'Aanbieders';

  @override
  String get settingsAiSkillsSubtitle => 'Hoe de agent documenten schrijft';

  @override
  String get settingsAiSubtitle =>
      'AI providers, modellen en prompts configureren';

  @override
  String get settingsAiTitle => 'AI-instellingen';

  @override
  String get settingsAiUsageSubtitle =>
      'Kosten, energie en CO2e van AI-oproepen';

  @override
  String get settingsAiUsageTitle => 'Gebruik & impact';

  @override
  String get settingsBeamPageEditModelTitle => 'Model bewerken';

  @override
  String get settingsBeamPageEditProfileTitle => 'Profiel bewerken';

  @override
  String get settingsCategoriesCreateTitle => 'Categorie aanmaken';

  @override
  String get settingsCategoriesDetailsLabel => 'Categorie bewerken';

  @override
  String get settingsCategoriesEmptyState => 'Nog geen categorieën';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Maak een categorie om uw items te organiseren';

  @override
  String get settingsCategoriesErrorLoading => 'Fout bij laden categorieën';

  @override
  String get settingsCategoriesNameLabel => 'Categorienaam';

  @override
  String settingsCategoriesNoMatchQuery(String query) {
    return 'Geen categorieën overeenkomen \"$query\"';
  }

  @override
  String get settingsCategoriesSearchHint => 'Zoeken in categorieën...';

  @override
  String get settingsCategoriesSubtitle => 'Categorieën met AI-instellingen';

  @override
  String settingsCategoriesTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken',
      one: '$count taak',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTitle => 'Categorieën';

  @override
  String get settingsCelebrationsChecklistDescription =>
      'Een pop en vonken wanneer u een item uit controleren';

  @override
  String get settingsCelebrationsChecklistTitle => 'Checklist-items';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Aanpassen';

  @override
  String get settingsCelebrationsCustomizeTooltip => 'Deze stijl aanpassen';

  @override
  String get settingsCelebrationsEnabledDescription =>
      'Meester schakelaar voor voltooiing bloeit. Af verbergt elke animatie; haptici houden hun eigen schakelaar.';

  @override
  String get settingsCelebrationsEnabledTitle => 'Feestanimaties';

  @override
  String get settingsCelebrationsGroupLook => 'Uiterlijk';

  @override
  String get settingsCelebrationsGroupMotion => 'Beweging';

  @override
  String get settingsCelebrationsGroupShape => 'Vorm';

  @override
  String get settingsCelebrationsHabitsDescription =>
      'Gloeien en vonken wanneer je een gewoonte voltooit';

  @override
  String get settingsCelebrationsHabitsTitle => 'Gewoontes';

  @override
  String get settingsCelebrationsHapticsDescription =>
      'Een korte buzz als je iets afmaakt .. onafhankelijk van de animatie.';

  @override
  String get settingsCelebrationsHapticsTitle => 'Haptiek bij afronden';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Middenspleet';

  @override
  String get settingsCelebrationsKnobCount => 'Deeltjes';

  @override
  String get settingsCelebrationsKnobDescClearCenter =>
      'Lege ruimte in het midden';

  @override
  String get settingsCelebrationsKnobDescCount =>
      'Hoeveel deeltjes vliegen er uit?';

  @override
  String get settingsCelebrationsKnobDescFallout =>
      'Hoe ver vonken naar beneden drijven';

  @override
  String get settingsCelebrationsKnobDescFanSpread =>
      'Breedte van de ventilator';

  @override
  String get settingsCelebrationsKnobDescGlow => 'Sterkte van de gloed';

  @override
  String get settingsCelebrationsKnobDescGravity => 'Hoe snel deeltjes vallen';

  @override
  String get settingsCelebrationsKnobDescHalo => 'Sterkte van de halo';

  @override
  String get settingsCelebrationsKnobDescInnerRing =>
      'Grootte van de binnenring';

  @override
  String get settingsCelebrationsKnobDescLaunch => 'Vertraging voor de barst';

  @override
  String get settingsCelebrationsKnobDescPop => 'Als ze verschijnen';

  @override
  String get settingsCelebrationsKnobDescReach => 'Hoe ver deeltjes reizen';

  @override
  String get settingsCelebrationsKnobDescRise => 'Hoe hoog de deeltjes stijgen';

  @override
  String get settingsCelebrationsKnobDescSize => 'Hoe groot elk deeltje is';

  @override
  String get settingsCelebrationsKnobDescSpeedSpread =>
      'Variatie in deeltjessnelheid';

  @override
  String get settingsCelebrationsKnobDescSpin => 'Hoe snel stukken draaien';

  @override
  String get settingsCelebrationsKnobDescSpread => 'Breedte van de spray';

  @override
  String get settingsCelebrationsKnobDescSway => 'Hoeveel stukken swingen?';

  @override
  String get settingsCelebrationsKnobDescSwell => 'Hoeveel ze groeien.';

  @override
  String get settingsCelebrationsKnobDescTrail => 'Lengte van elk spoor';

  @override
  String get settingsCelebrationsKnobDescTwinkle =>
      'Hoeveel deeltjes flikkeren er?';

  @override
  String get settingsCelebrationsKnobDescUpward => 'Hoe sterk ze stijgen';

  @override
  String get settingsCelebrationsKnobDescWobble =>
      'Hoeveel stukjes wiebelen er?';

  @override
  String get settingsCelebrationsKnobFallout => 'Fallout';

  @override
  String get settingsCelebrationsKnobFanSpread => 'Ventilatorspreiding';

  @override
  String get settingsCelebrationsKnobGlow => 'Gloeien';

  @override
  String get settingsCelebrationsKnobGravity => 'Zwaartekracht';

  @override
  String get settingsCelebrationsKnobHalo => 'Halo';

  @override
  String get settingsCelebrationsKnobInnerRing => 'Binnenring';

  @override
  String get settingsCelebrationsKnobLaunch => 'Starttijd';

  @override
  String get settingsCelebrationsKnobPop => 'Pop-punt';

  @override
  String get settingsCelebrationsKnobReach => 'Bereiken';

  @override
  String get settingsCelebrationsKnobRise => 'Hoogte van de rijhoogte';

  @override
  String get settingsCelebrationsKnobSize => 'Grootte';

  @override
  String get settingsCelebrationsKnobSpeedSpread => 'Snelheidsvariatie';

  @override
  String get settingsCelebrationsKnobSpin => 'Draaien';

  @override
  String get settingsCelebrationsKnobSpread => 'Spread boog';

  @override
  String get settingsCelebrationsKnobSway => 'Sway';

  @override
  String get settingsCelebrationsKnobSwell => 'Zwellen';

  @override
  String get settingsCelebrationsKnobTrail => 'Lengte van het spoor';

  @override
  String get settingsCelebrationsKnobTwinkle => 'Twinkelen';

  @override
  String get settingsCelebrationsKnobUpward => 'Stijgen';

  @override
  String get settingsCelebrationsKnobWobble => 'Wobble';

  @override
  String get settingsCelebrationsPlaygroundHint =>
      'Tik op de gemarkeerde rij om een voorbeeld te geven';

  @override
  String get settingsCelebrationsPlaygroundLiveNote =>
      'Wijzigingen overal direct opslaan en toepassen';

  @override
  String get settingsCelebrationsPreviewChecklistItem => 'Vink me af';

  @override
  String get settingsCelebrationsPreviewDescription =>
      'Tik op een knop om de gekozen stijl af te spelen.';

  @override
  String get settingsCelebrationsPreviewDone => 'Klaar';

  @override
  String get settingsCelebrationsPreviewHabit => 'Gewoonte';

  @override
  String get settingsCelebrationsPreviewSample1 => 'Ochtendwandeling';

  @override
  String get settingsCelebrationsPreviewSample2 => 'Het verslag afronden';

  @override
  String get settingsCelebrationsPreviewSample3 => 'Water de planten';

  @override
  String get settingsCelebrationsPreviewTitle => 'Probeer het';

  @override
  String get settingsCelebrationsReplay => 'Herspelen';

  @override
  String get settingsCelebrationsResetToast => 'Standaard stijl terugzetten';

  @override
  String get settingsCelebrationsResetToDefault => 'Standaard terugzetten';

  @override
  String get settingsCelebrationsResetUndo => 'Ongedaan maken';

  @override
  String get settingsCelebrationsSectionDescription =>
      'Speel een bloeiende wanneer je iets af te maken. Schakel een uit houdt de voltooiing en de haptische . . het slaat gewoon de animatie.';

  @override
  String get settingsCelebrationsSectionTitle => 'Vieringen bij afronden';

  @override
  String get settingsCelebrationsStyleDescription =>
      'Tik op een kaart om een preview van een feestelijke stijl en maak het van jou.';

  @override
  String get settingsCelebrationsStyleTitle => 'Stijl';

  @override
  String get settingsCelebrationsSubtitle => 'Afrondingsfeesten';

  @override
  String get settingsCelebrationsTasksDescription =>
      'Gloeien en vonken wanneer u een taak naar gedaan verplaatsen';

  @override
  String get settingsCelebrationsTasksTitle => 'Taken';

  @override
  String get settingsCelebrationsTitle => 'Animaties';

  @override
  String get settingsCelebrationsVariantBubbles => 'Bubbels';

  @override
  String get settingsCelebrationsVariantCombine => 'Combineer twee';

  @override
  String get settingsCelebrationsVariantCombineDescription =>
      'Twee willekeurige stijlen, gelaagd, elke keer';

  @override
  String get settingsCelebrationsVariantConfetti => 'ConfettiCity in Italy';

  @override
  String get settingsCelebrationsVariantEmbers =>
      'EmbersCity in Ontario Canada';

  @override
  String get settingsCelebrationsVariantFireworks => 'Vuurwerk';

  @override
  String get settingsCelebrationsVariantRandom => 'Willekeurig';

  @override
  String get settingsCelebrationsVariantRandomDescription =>
      'Een frisse stijl bij elke voltooiing';

  @override
  String get settingsCelebrationsVariantSparks => 'Vonken';

  @override
  String get settingsCompanionSubtitle => 'Uiterlijk, stem en persoonlijkheid';

  @override
  String get settingsCompanionTitle => 'Metgezel';

  @override
  String get settingsConflictsTitle => 'Synchronisatieconflicten';

  @override
  String get settingsDashboardDetailsLabel => 'Dashboard bewerken';

  @override
  String get settingsDashboardSaveLabel => 'Opslaan';

  @override
  String get settingsDashboardsCreateTitle => 'Dashboard aanmaken';

  @override
  String get settingsDashboardsEmptyState => 'Nog geen dashboards';

  @override
  String get settingsDashboardsEmptyStateHint =>
      'Tik op de + knop om uw eerste dashboard te maken.';

  @override
  String get settingsDashboardsErrorLoading => 'Fout bij laden dashboards';

  @override
  String settingsDashboardsNoMatchQuery(String query) {
    return 'Geen dashboards komen overeen met \"$query\"';
  }

  @override
  String get settingsDashboardsSearchHint => 'Zoek dashboards...';

  @override
  String get settingsDashboardsSubtitle => 'Pas je dashboardweergaven aan';

  @override
  String get settingsDashboardsTitle => 'Dashboards';

  @override
  String settingsDefinitionCreatedAt(String timestamp) {
    return 'Aangemaakt op $timestamp';
  }

  @override
  String get settingsDefinitionsSubtitle =>
      'Gewoontes, categorieën, etiketten, dashboards en meetbare gegevens';

  @override
  String get settingsDefinitionsTitle => 'Definities';

  @override
  String settingsDefinitionUpdatedAt(String timestamp) {
    return 'Laatst gewijzigd op $timestamp';
  }

  @override
  String get settingsFlagsEmptySearch =>
      'Geen vlaggen gevonden voor je zoekopdracht';

  @override
  String get settingsFlagsEmptySearchSectionsHint =>
      'Zoek je Gewoontes, Projecten of Daily OS? Die vind je onder Instellingen → Onderdelen.';

  @override
  String get settingsFlagsGroupAdvanced => 'GEAVANCEERD EN EXPERIMENTEEL';

  @override
  String get settingsFlagsGroupPreferences => 'VOORKEUREN';

  @override
  String get settingsFlagsSearchHint => 'Zoekvlaggen';

  @override
  String get settingsFlagsSubtitle => 'Functievlaggen en -opties configureren';

  @override
  String get settingsFlagsTitle => 'Configuratievlaggen';

  @override
  String get settingsGitHubSubtitle =>
      'Je token om pull requests aan taken te koppelen';

  @override
  String get settingsGitHubTitle => 'GitHub';

  @override
  String get settingsHabitsCreateTitle => 'Gewoonte aanmaken';

  @override
  String get settingsHabitsDeleteTooltip => 'Gewoonte verwijderen';

  @override
  String get settingsHabitsDescriptionLabel => 'Beschrijving (facultatief)';

  @override
  String get settingsHabitsEmptyState => 'Nog geen gewoontes';

  @override
  String get settingsHabitsEmptyStateHint =>
      'Tik op de + knop om uw eerste gewoonte te maken.';

  @override
  String get settingsHabitsErrorLoading => 'Fout bij laden';

  @override
  String get settingsHabitsNameLabel => 'Naam van de gewoonte';

  @override
  String settingsHabitsNoMatchQuery(String query) {
    return 'Geen gewoontes komen overeen met \"$query\"';
  }

  @override
  String get settingsHabitsPrivateLabel => 'Privé: ';

  @override
  String get settingsHabitsSaveLabel => 'Opslaan';

  @override
  String get settingsHabitsSearchHint => 'Zoekgewoonten...';

  @override
  String get settingsHabitsSubtitle => 'Beheer je gewoonten en routines';

  @override
  String get settingsHabitsTitle => 'Gewoontes';

  @override
  String get settingsHealthImportAccessHint =>
      'Sommige gegevens konden niet worden gelezen. Als je Lotti’s toegang hebt uitgeschakeld in de gezondheidsprivacyinstellingen van je apparaat, kan Lotti er niet opnieuw om vragen — zet die daar weer aan.';

  @override
  String get settingsHealthImportActivity => 'Activiteit';

  @override
  String get settingsHealthImportActivityDescription =>
      'Stappen, traplopen en wandelafstand';

  @override
  String get settingsHealthImportAll => 'Alles importeren';

  @override
  String get settingsHealthImportBloodPressure => 'Bloeddruk';

  @override
  String get settingsHealthImportBloodPressureDescription =>
      'Systolische en diastolische waarden';

  @override
  String get settingsHealthImportBodyMeasurement => 'Lichaamsmaten';

  @override
  String get settingsHealthImportBodyMeasurementDescription =>
      'Gewicht, lichaamsvet, BMI en lengte';

  @override
  String get settingsHealthImportDataSectionTitle => 'Te importeren gegevens';

  @override
  String get settingsHealthImportFromDate => 'Begin';

  @override
  String get settingsHealthImportHeartRate => 'Hartslag';

  @override
  String get settingsHealthImportHeartRateDescription =>
      'Rust, wandelen en variabiliteit';

  @override
  String get settingsHealthImportOpenSettings => 'Instellingen openen';

  @override
  String settingsHealthImportQuickRange(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Laatste $days dagen',
      one: 'Laatste dag',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportRangeSectionTitle => 'Periode';

  @override
  String get settingsHealthImportSleep => 'Slaap';

  @override
  String get settingsHealthImportSleepDescription =>
      'Tijd in bed en slaapfasen';

  @override
  String get settingsHealthImportStatusFailed =>
      'Importeren mislukt — bekijk de logs';

  @override
  String settingsHealthImportStatusImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waarden geïmporteerd',
      one: '1 waarde geïmporteerd',
      zero: 'Geen nieuwe waarden',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportStatusNoDataOrAccess =>
      'Geen gegevens — controleer Lotti’s toegang in je gezondheidsapp';

  @override
  String get settingsHealthImportStatusPermissionDenied =>
      'Toegang geweigerd — geef Lotti toegang in je gezondheidsapp';

  @override
  String get settingsHealthImportStatusRunning => 'Bezig met importeren…';

  @override
  String get settingsHealthImportStatusUnsupportedType =>
      'Dit gegevenstype wordt niet meer ondersteund';

  @override
  String get settingsHealthImportSubtitle =>
      'Importeer uit Apple Health of Health Connect';

  @override
  String get settingsHealthImportTitle => 'Gezondheidsimport';

  @override
  String get settingsHealthImportToDate => 'Einde';

  @override
  String get settingsHealthImportUnavailable =>
      'Gezondheidsgegevens zijn alleen beschikbaar op iOS en Android';

  @override
  String get settingsHealthImportWorkout => 'Workouts';

  @override
  String get settingsHealthImportWorkoutDescription =>
      'Workouts met afstand en verbruikte energie';

  @override
  String get settingsKeyboardShortcutsSubtitle =>
      'De toetsenbordcombinaties leren voor snellere desktopnavigatie en bewerken';

  @override
  String get settingsKeyboardShortcutsTitle => 'Sneltoetsen';

  @override
  String get settingsLabelsCategoriesAdd => 'Categorie toevoegen';

  @override
  String get settingsLabelsCategoriesHeading => 'Toepasselijke categorieën';

  @override
  String get settingsLabelsCategoriesNone => 'Geldt voor alle categorieën';

  @override
  String get settingsLabelsCategoriesRemoveTooltip => 'Verwijderen';

  @override
  String get settingsLabelsColorHeading => 'Kleur';

  @override
  String get settingsLabelsColorSubheading => 'Snelle voorinstellingen';

  @override
  String get settingsLabelsCreateTitle => 'Label aanmaken';

  @override
  String get settingsLabelsDeleteConfirmAction => 'Verwijderen';

  @override
  String settingsLabelsDeleteConfirmMessage(Object labelName) {
    return 'Weet je zeker dat je \"$labelName\" wilt verwijderen? Taken met dit label raken het kwijt.';
  }

  @override
  String get settingsLabelsDeleteConfirmTitle => 'Label verwijderen';

  @override
  String settingsLabelsDeleteSuccess(Object labelName) {
    return 'Label \"$labelName\" geschrapt';
  }

  @override
  String get settingsLabelsDescriptionHint =>
      'Leg uit wanneer dit label moet worden toegepast';

  @override
  String get settingsLabelsDescriptionLabel => 'Beschrijving (facultatief)';

  @override
  String get settingsLabelsEditTitle => 'Label bewerken';

  @override
  String get settingsLabelsEmptyState => 'Nog geen labels';

  @override
  String get settingsLabelsEmptyStateHint =>
      'Tik op de + knop om uw eerste label aan te maken.';

  @override
  String get settingsLabelsErrorLoading => 'Kon labels niet laden';

  @override
  String get settingsLabelsNameHint =>
      'Bug, laat de blokker los, synchroniseer...';

  @override
  String get settingsLabelsNameLabel => 'Labelnaam';

  @override
  String settingsLabelsNoMatchCreate(String query) {
    return 'Creëer \"$query\" label';
  }

  @override
  String settingsLabelsNoMatchQuery(String query) {
    return 'Geen labels die overeenkomen met \"$query\"';
  }

  @override
  String get settingsLabelsPrivateDescription =>
      'Alleen zichtbaar wanneer privé-items getoond worden';

  @override
  String get settingsLabelsPrivateTitle => 'Privé';

  @override
  String get settingsLabelsSearchHint => 'Zoeken naar labels...';

  @override
  String get settingsLabelsSubtitle => 'Taken met gekleurde labels organiseren';

  @override
  String get settingsLabelsTitle => 'Labels';

  @override
  String settingsLabelsUsageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken',
      one: '1 taak',
    );
    return '$_temp0';
  }

  @override
  String get settingsLoggingDomainsSubtitle =>
      'Bepaal welke domeinen naar het logboek schrijven';

  @override
  String get settingsLoggingDomainsTitle => 'Logdomeinen';

  @override
  String get settingsLoggingGlobalToggle => 'Loggen inschakelen';

  @override
  String get settingsLoggingGlobalToggleSubtitle =>
      'Hoofdschakelaar voor alle logging';

  @override
  String get settingsLoggingSlowQueries => 'Langzame database-vragen';

  @override
  String get settingsLoggingSlowQueriesSubtitle =>
      'Schrijft trage vragen naar slow_queries-JJJJ-MM-DD.log';

  @override
  String get settingsMaintenanceOnboardingAnimationGallerySubtitle =>
      'Vergelijk welkomst animaties + verbinding pagina live (debug)';

  @override
  String get settingsMaintenanceOnboardingAnimationGalleryTitle =>
      'Onboarding-animatiegalerij';

  @override
  String get settingsMaintenanceOnboardingWelcomeSubtitle =>
      'Bekijk de FTUE welkomst + providertegels (debug)';

  @override
  String get settingsMaintenanceOnboardingWelcomeTitle =>
      'Onboarding-welkom tonen';

  @override
  String get settingsMaintenanceTitle => 'Onderhoud';

  @override
  String get settingsManualLanguageCzechTitle => 'Tsjechisch';

  @override
  String get settingsManualLanguageDanishTitle => 'Deens';

  @override
  String get settingsManualLanguageDutchTitle => 'Nederlands';

  @override
  String get settingsManualLanguageEnglishTitle => 'Engels';

  @override
  String get settingsManualLanguageFollowSystemSubtitle =>
      'Gebruik de taal van je apparaat als die beschikbaar is.';

  @override
  String get settingsManualLanguageFollowSystemTitle => 'Systeem volgen';

  @override
  String get settingsManualLanguageFrenchTitle => 'Frans';

  @override
  String get settingsManualLanguageGermanTitle => 'Duits';

  @override
  String get settingsManualLanguageItalianTitle => 'Italiaans';

  @override
  String get settingsManualLanguagePortugueseTitle => 'Portugees';

  @override
  String get settingsManualLanguageRomanianTitle => 'Roemeens';

  @override
  String get settingsManualLanguageSpanishTitle => 'Spaans';

  @override
  String get settingsManualLanguageSwedishTitle => 'Zweeds';

  @override
  String get settingsManualLanguageTitle => 'Taal';

  @override
  String get settingsMatrixAcceptVerificationLabel =>
      'Andere apparaat toont emojis, ga door';

  @override
  String get settingsMatrixCancel => 'Annuleren';

  @override
  String get settingsMatrixContinueVerificationLabel =>
      'Accepteer op een ander apparaat om door te gaan';

  @override
  String get settingsMatrixDiagnosticCopied =>
      'Diagnostische informatie gekopieerd naar klembord';

  @override
  String get settingsMatrixDiagnosticCopyButton => 'Kopiëren naar klembord';

  @override
  String get settingsMatrixDiagnosticDialogTitle =>
      'Diagnose-informatie synchronisatie';

  @override
  String get settingsMatrixDiagnosticShowButton => 'Technische details';

  @override
  String get settingsMatrixLastUpdated => 'Laatst bijgewerkt:';

  @override
  String get settingsMatrixMaintenanceSubtitle => 'Matrix-onderhoud en herstel';

  @override
  String get settingsMatrixMaintenanceTitle => 'Onderhoud';

  @override
  String get settingsMatrixMetrics => 'Synchroniseren metrics';

  @override
  String get settingsMatrixNextPage => 'Volgende pagina';

  @override
  String get settingsMatrixPreviousPage => 'Vorige pagina';

  @override
  String get settingsMatrixSentMessagesLabel => 'Verzonden berichten:';

  @override
  String settingsMatrixSentMessageType(String eventType) {
    return 'Verzonden ($eventType)';
  }

  @override
  String get settingsMatrixStartVerificationLabel => 'Verificatie starten';

  @override
  String get settingsMatrixStatsTitle => 'Matrix Stats';

  @override
  String get settingsMatrixTitle => 'Synchronisatie-instellingen';

  @override
  String get settingsMatrixVerificationCancelledLabel =>
      'Geannuleerd op een ander apparaat...';

  @override
  String get settingsMatrixVerificationSuccessConfirm => 'Begrepen';

  @override
  String get settingsMatrixVerifyLabel => 'Verifiëren';

  @override
  String get settingsMeasurableAggregationHelper =>
      'Hoe een dag inzendingen combineren op grafieken';

  @override
  String get settingsMeasurableAggregationLabel => 'Standaard aggregatietype';

  @override
  String get settingsMeasurableChoiceAdd => 'Keuze toevoegen';

  @override
  String settingsMeasurableChoiceArchive(String title) {
    return '$title archiveren';
  }

  @override
  String get settingsMeasurableChoiceNameHint => 'Naam van de keuze';

  @override
  String get settingsMeasurableChoiceNameRequired => 'Geef deze keuze een naam';

  @override
  String settingsMeasurableChoiceReorder(String title) {
    return '$title verplaatsen';
  }

  @override
  String settingsMeasurableChoiceRestore(String title) {
    return '$title terugzetten';
  }

  @override
  String get settingsMeasurableChoicesArchivedDescription =>
      'Verborgen bij het vastleggen; items die ze gebruikten tonen nog steeds hun naam.';

  @override
  String get settingsMeasurableChoicesArchivedTitle => 'Gearchiveerde keuzes';

  @override
  String get settingsMeasurableChoicesDescription =>
      'Bij het vastleggen kies je er een. Je kunt ze altijd hernoemen of herschikken – al vastgelegde items houden hun keuze.';

  @override
  String get settingsMeasurableChoicesRequired => 'Voeg minstens één keuze toe';

  @override
  String get settingsMeasurableChoicesTitle => 'Keuzes';

  @override
  String get settingsMeasurableDeleteTooltip => 'Meetbaar type verwijderen';

  @override
  String get settingsMeasurableDescriptionLabel => 'Beschrijving (facultatief)';

  @override
  String get settingsMeasurableDetailsLabel => 'Meetbaar bewerken';

  @override
  String get settingsMeasurableNameLabel => 'Naam';

  @override
  String get settingsMeasurablePrivateLabel => 'Privé: ';

  @override
  String get settingsMeasurableSaveLabel => 'Opslaan';

  @override
  String get settingsMeasurablesCreateTitle => 'Meetbare waarde aanmaken';

  @override
  String get settingsMeasurablesEmptyState => 'Nog geen meetbare waarden';

  @override
  String get settingsMeasurablesEmptyStateHint =>
      'Meetwaarden zijn waarden die je in de tijd volgt — gewicht, water, stappen, of een keuze zoals hoe uitgerust je je voelt.';

  @override
  String get settingsMeasurablesErrorLoading =>
      'Fout bij laden van meetbare gegevens';

  @override
  String settingsMeasurablesNoMatchQuery(String query) {
    return 'Geen meetbare overeenkomst \"$query\"';
  }

  @override
  String get settingsMeasurablesSearchHint => 'Meetbare zoekresultaten...';

  @override
  String get settingsMeasurablesSubtitle =>
      'Meetbare gegevenstypen configureren';

  @override
  String get settingsMeasurablesTitle => 'Meetbare';

  @override
  String get settingsMeasurableUnitLabel => 'Eenheidsafkorting (facultatief)';

  @override
  String get settingsMeasurableValueKindChoice => 'Keuze';

  @override
  String get settingsMeasurableValueKindHelper =>
      'Een getal met eenheid, of een van de keuzes die je zelf bepaalt';

  @override
  String get settingsMeasurableValueKindLabel => 'Vastgelegd als';

  @override
  String get settingsMeasurableValueKindNumber => 'Getal';

  @override
  String get settingsNotificationsAgentCopyDescription =>
      'Een doel- of contactwaarschuwing gebruikt de woorden van de banner van de agent in plaats van een vaste regel. Die kan details noemen en verschijnt op het vergrendelscherm.';

  @override
  String get settingsNotificationsAgentCopyTitle =>
      'Waarschuwingen in de woorden van de agent';

  @override
  String get settingsNotificationsAllowTitle => 'Meldingen toestaan';

  @override
  String get settingsNotificationsBadgeDescription =>
      'Toont op het app-icoon hoeveel taken in uitvoering zijn.';

  @override
  String get settingsNotificationsBadgeTitle => 'Aantal taken op het app-icoon';

  @override
  String get settingsNotificationsCheckInRemindersDescription =>
      'Wanneer het tijd is om contact op te nemen met iemand.';

  @override
  String get settingsNotificationsCheckInRemindersTitle =>
      'Contactherinneringen';

  @override
  String get settingsNotificationsExplanation =>
      'Waarschuwingen komen via de meldingen van je apparaat. Kies welke een melding waard zijn. Alles behalve gewoonteherinneringen blijft ook in de bel in Lotti staan.';

  @override
  String get settingsNotificationsGoalAlertsDescription =>
      'Wanneer een doel van koers raakt.';

  @override
  String get settingsNotificationsGoalAlertsTitle => 'Doelwaarschuwingen';

  @override
  String get settingsNotificationsHabitAutoCompletionsDescription =>
      'Wanneer Lotti een gewoonte voor je afvinkt op basis van je gegevens.';

  @override
  String get settingsNotificationsHabitAutoCompletionsTitle =>
      'Automatisch afgevinkte gewoontes';

  @override
  String get settingsNotificationsHabitRemindersDescription =>
      'Op de tijd die je bij een gewoonte hebt ingesteld.';

  @override
  String get settingsNotificationsHabitRemindersTitle =>
      'Gewoonteherinneringen';

  @override
  String get settingsNotificationsKindsHeading => 'Waarschuw me bij';

  @override
  String get settingsNotificationsKindsNote =>
      'Een soort uitzetten stopt alleen de waarschuwingen ervan. De items blijven in de bel staan, behalve gewoonteherinneringen, die daar geen item hebben.';

  @override
  String get settingsNotificationsSubtitle =>
      'Welke waarschuwingen je als melding bereiken';

  @override
  String get settingsNotificationsSyncConflictsDescription =>
      'Wanneer een item op twee apparaten is bewerkt en jouw beoordeling nodig heeft.';

  @override
  String get settingsNotificationsSyncConflictsTitle =>
      'Synchronisatieconflicten';

  @override
  String get settingsNotificationsTaskSuggestionsDescription =>
      'Wanneer een agent suggesties heeft bij een taak, of een taak te laat is.';

  @override
  String get settingsNotificationsTaskSuggestionsTitle => 'Taaksuggesties';

  @override
  String get settingsNotificationsTitle => 'Meldingen';

  @override
  String get settingsNotificationsWordingHeading => 'Bewoording';

  @override
  String get settingsOnboardingActionSubtitle =>
      'Open de welkomststroom . . Sluit uw AI-hersenen en maak een taak';

  @override
  String get settingsOnboardingMetricsSubtitle => 'FTUE trechter';

  @override
  String get settingsOnboardingMetricsTitle => 'Onboarding-statistieken';

  @override
  String get settingsOnboardingReplayTitle => 'Onboarding opnieuw afspelen';

  @override
  String get settingsOnboardingStartTitle => 'Onboarding starten';

  @override
  String get settingsOnboardingStatusActivated =>
      'Je hebt je eerste AI taak gemaakt.';

  @override
  String get settingsOnboardingStatusLoading => 'Laden...';

  @override
  String get settingsOnboardingStatusNotActivated => 'Nog niet gestart';

  @override
  String get settingsOnboardingStatusTitle => 'Status';

  @override
  String get settingsOnboardingSubtitle =>
      'De welkome flow op elk moment opnieuw afspelen';

  @override
  String get settingsOnboardingTestResetConfirm => 'Terugzetten';

  @override
  String get settingsOnboardingTestResetConfirmQuestion =>
      'Ontruim de prompt geschiedenis en metrics van het boordsysteem? Bestaande dagelijkse OS plannen blijven bestaan, dus gebruik een schoon profiel om de volledige eerste-run Daily OS doorlooptest te doen.';

  @override
  String get settingsOnboardingTestResetSubtitle =>
      'Wis de promptgeschiedenis en -gegevens; de bestaande dagelijkse OS-plannen blijven bestaan (debug)';

  @override
  String get settingsOnboardingTestResetTitle =>
      'Onboarding-teststatus resetten';

  @override
  String get settingsOnboardingTitle => 'Onboarding';

  @override
  String get settingsOptionsTitle => 'Opties';

  @override
  String get settingsPreferencesSubtitle =>
      'Thema, animaties, meldingen, spraak en sneltoetsen';

  @override
  String get settingsPreferencesTitle => 'Voorkeuren';

  @override
  String get settingsResetGeminiConfirm => 'Terugzetten';

  @override
  String get settingsResetGeminiConfirmQuestion =>
      'Dit zal het Tweelingen instellingendialoogvenster weer tonen. Ga verder?';

  @override
  String get settingsResetGeminiSubtitle =>
      'Het Gemini AI-instellingenvenster opnieuw tonen';

  @override
  String get settingsResetGeminiTitle =>
      'Gemini instellen dialoogvenster resetten';

  @override
  String get settingsResetHintsConfirm => 'Bevestigen';

  @override
  String get settingsResetHintsConfirmQuestion =>
      'In-app-hints in de app resetten?';

  @override
  String settingsResetHintsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Terugzetten $count hints',
      one: 'Een hint resetten',
      zero: 'Geen hints terugzetten',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetHintsSubtitle =>
      'Eenmalige tips en onboarding-hints wissen';

  @override
  String get settingsResetHintsTitle => 'In-app hints resetten';

  @override
  String get settingsSaveFailedToast =>
      'Je wijzigingen konden niet worden opgeslagen';

  @override
  String get settingsSectionsIntro =>
      'Elk onderdeel dat je inschakelt krijgt zijn eigen plek in de navigatie. Uitschakelen verbergt het alleen – niets van wat je hebt vastgelegd wordt verwijderd.';

  @override
  String get settingsSectionsSubtitle =>
      'Kies welke onderdelen van Lotti je gebruikt';

  @override
  String get settingsSectionsTitle => 'Onderdelen';

  @override
  String get settingsSpeechDictionaryAllCategories => 'Alle categorieën';

  @override
  String get settingsSpeechDictionaryCategoriesChoose => 'Categorieën kiezen';

  @override
  String get settingsSpeechDictionaryCategoriesDescription =>
      'Gebruik deze term alleen voor opnames in deze categorieën, zodat vakjargon niet in andere transcripties belandt. Zonder keuze geldt hij overal.';

  @override
  String get settingsSpeechDictionaryCategoriesHeading => 'Categorieën';

  @override
  String get settingsSpeechDictionaryCreateTitle => 'Term toevoegen';

  @override
  String settingsSpeechDictionaryDeleteConfirmMessage(String term) {
    return '‘$term’ wordt niet meer gebruikt om transcripties te corrigeren.';
  }

  @override
  String get settingsSpeechDictionaryDeleteConfirmTitle => 'Term verwijderen';

  @override
  String settingsSpeechDictionaryDeleteSuccess(String term) {
    return 'Term ‘$term’ verwijderd';
  }

  @override
  String get settingsSpeechDictionaryEditTitle => 'Term bewerken';

  @override
  String get settingsSpeechDictionaryEmptyState => 'Nog geen termen';

  @override
  String get settingsSpeechDictionaryEmptyStateHint =>
      'Voeg namen, plaatsen en vaktermen toe die spraakherkenning verkeerd schrijft.';

  @override
  String get settingsSpeechDictionaryErrorEmpty => 'Voer een term in';

  @override
  String get settingsSpeechDictionaryErrorLoading =>
      'Woordenboek kon niet worden geladen';

  @override
  String get settingsSpeechDictionaryMisheardDescription =>
      'Spellingen waarin deze term vaak terechtkomt, gescheiden door puntkomma’s. Ze helpen de correctiestap hem te herkennen, die nog steeds op basis van context beslist.';

  @override
  String get settingsSpeechDictionaryMisheardHeading => 'Verkeerd verstaan als';

  @override
  String get settingsSpeechDictionaryMisheardHint =>
      'Cuban Eddies; Cooper Netties';

  @override
  String settingsSpeechDictionaryNoMatchCreate(String query) {
    return '‘$query’ toevoegen';
  }

  @override
  String settingsSpeechDictionaryNoMatchQuery(String query) {
    return 'Geen termen komen overeen met ‘$query’';
  }

  @override
  String get settingsSpeechDictionarySearchHint => 'Termen zoeken…';

  @override
  String get settingsSpeechDictionarySubtitle =>
      'Namen, plaatsen en vaktermen voor transcriptie';

  @override
  String get settingsSpeechDictionaryTermHint => 'Kubernetes';

  @override
  String get settingsSpeechDictionaryTermLabel => 'Term';

  @override
  String get settingsSpeechDictionaryTitle => 'Spraakwoordenboek';

  @override
  String get settingsSpeechSubtitle => 'Stem en hardop lezen';

  @override
  String get settingsSpeechTitle => 'Spraak';

  @override
  String get settingsSyncConflictsSubtitle =>
      'Synchronisatieconflicten oplossen';

  @override
  String get settingsSyncNodeProfileCapabilitiesEmpty =>
      'Geen enkele gedetecteerde .. auto-trigger van gesynchroniseerde audio-inferentie zal niet gericht op dit apparaat.';

  @override
  String get settingsSyncNodeProfileCapabilitiesLabel =>
      'Gedetecteerde AI-mogelijkheden';

  @override
  String get settingsSyncNodeProfileCapabilityOllamaLlm => 'Ollama LLM';

  @override
  String get settingsSyncNodeProfileCapabilityOmlxLlm => 'oMLX LLM';

  @override
  String get settingsSyncNodeProfileCapabilityVoxtral => 'Voxtral (lokaal)';

  @override
  String get settingsSyncNodeProfileCapabilityWhisper => 'Whisper (lokaal)';

  @override
  String get settingsSyncNodeProfileDisplayNameHelper =>
      'Zichtbaar voor uw andere apparaten bij het kiezen van welke een om een profiel vast te pin.';

  @override
  String get settingsSyncNodeProfileDisplayNameLabel =>
      'Weergavenaam van apparaat';

  @override
  String get settingsSyncNodeProfileKnownNodesEmpty =>
      'Nog geen andere apparaten hebben een profiel gepubliceerd.';

  @override
  String get settingsSyncNodeProfileKnownNodesTitle =>
      'Bekende synchronisatieapparaten';

  @override
  String get settingsSyncNodeProfileSaveButton => 'Opslaan';

  @override
  String get settingsSyncNodeProfileSubtitle => 'Apparaatnaam en mogelijkheden';

  @override
  String get settingsSyncNodeProfileTitle => 'Dit apparaat';

  @override
  String get settingsSyncOutboxTitle => 'Synchronisatie-uitbox';

  @override
  String get settingsSyncStatsSubtitle =>
      'Synchronisatiepijplijngegevens inspecteren';

  @override
  String get settingsSyncSubtitle =>
      'Synchronisatie- en weergavestatistieken instellen';

  @override
  String get settingsSystemHealthSubtitle =>
      'Recente logs analyseren en een deelbaar rapport kopiëren';

  @override
  String get settingsSystemHealthTitle => 'Systeemstatus';

  @override
  String get settingsThemingAutomatic => 'Automatisch';

  @override
  String get settingsThemingDark => 'Donker uiterlijk';

  @override
  String get settingsThemingLight => 'Licht uiterlijk';

  @override
  String get settingsThemingSubtitle => 'Pas app uiterlijk en thema\'s';

  @override
  String get settingsThemingTitle => 'Thema';

  @override
  String get settingsTreeCategoryEmptyBody =>
      'Kies een subset aan de linkerkant.';

  @override
  String get settingsTreeEmptyStateBody =>
      'Kies een sectie links om te beginnen.';

  @override
  String get settingsTreeResizeHandleLabel =>
      'Grootte van instellingenboom wijzigen';

  @override
  String get settingsTreeRootCrumb => 'Instellingen';

  @override
  String get settingsWhatsNewSubtitle => 'Zie de laatste updates en functies';

  @override
  String get settingsWhatsNewTitle => 'Wat is er nieuw';

  @override
  String get settingsYearInSpaceSubtitle =>
      'Vlieg in 3D door je afgelopen jaar';

  @override
  String get sherpaAllFamilies => 'Alle families';

  @override
  String sherpaCatalogMatches(int count, int total) {
    return '$count van $total modellen';
  }

  @override
  String sherpaDeleteModel(String model) {
    return '$model van dit apparaat verwijderen';
  }

  @override
  String get sherpaDownloadAction => 'Downloaden';

  @override
  String sherpaDownloadModel(String model) {
    return '$model downloaden';
  }

  @override
  String get sherpaInstalledModelsTitle => 'Geïnstalleerde modellen';

  @override
  String get sherpaInstallingModel => 'Model installeren';

  @override
  String get sherpaLanguageCantonese => 'Kantonees';

  @override
  String get sherpaModelCatalogTitle => 'Modelcatalogus';

  @override
  String get sherpaModelConfigurationError =>
      'Het model is gedownload, maar de configuratie kon niet worden opgeslagen.';

  @override
  String get sherpaModelError => 'Modelbewerking mislukt. Probeer het opnieuw.';

  @override
  String get sherpaModelFamily => 'Modelfamilie';

  @override
  String get sherpaModelInstalled => 'Gedownload';

  @override
  String get sherpaModelNotInstalled => 'Download een model op dit apparaat';

  @override
  String sherpaModelSizeGB(String size) {
    return '$size GB · Meertalig';
  }

  @override
  String sherpaModelSizeMB(String size) {
    return '$size MB · Meertalig';
  }

  @override
  String get sherpaProviderDescription =>
      'Transcribeer op dit apparaat zonder server. Download een model en selecteer het vervolgens in je inferentieprofiel.';

  @override
  String get sidebarActiveSectionTitle => 'Activiteit';

  @override
  String get sidebarActivityCollapseTooltip => 'Activiteit inklappen';

  @override
  String get sidebarActivityExpandTooltip => 'Activiteit uitklappen';

  @override
  String get sidebarAudioRecordingStatusLabel => 'Opname';

  @override
  String get sidebarRunningTimerLabel => 'Lopende timer';

  @override
  String get sidebarRunningTimerStopTooltip => 'Timer stoppen';

  @override
  String get sidebarTimerStatusLabel => 'Timer';

  @override
  String get sidebarToggleCollapseLabel => 'Zijbalk invouwen';

  @override
  String get sidebarToggleExpandLabel => 'Zijbalk uitvouwen';

  @override
  String sidebarWakesActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actief',
      one: '1 actief',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesCancelTooltip => 'Agent annuleren';

  @override
  String get sidebarWakesHeader => 'Agents';

  @override
  String get sidebarWakesNow => 'nu';

  @override
  String get sidebarWakesOpenList => 'Lijst openen';

  @override
  String get sidebarWakesOpenTask => 'Taak openen';

  @override
  String sidebarWakesQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in wachtrij',
      one: '1 in wachtrij',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesQueuedLabel => 'In wachtrij';

  @override
  String get sidebarWakesWorkingLabel => 'Bezig';

  @override
  String get skillsSectionTitle => 'Vaardigheden';

  @override
  String get socialImportAddFile => 'Nog een bestand toevoegen';

  @override
  String get socialImportAnother => 'Nog een export importeren';

  @override
  String get socialImportBrokenBody =>
      'Dit apparaat kon een bestand niet opslaan. Controleer of er genoeg vrije ruimte is en ga dan verder. Niets wordt dubbel geïmporteerd.';

  @override
  String get socialImportBrokenTitle => 'Het importeren is gestopt';

  @override
  String get socialImportCanLeave =>
      'Je kunt deze pagina verlaten. Het importeren gaat door.';

  @override
  String get socialImportCategory => 'Categorie (optioneel)';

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

    return 'Berichten per jaar, $from tot $to. De meeste in $year: $countString.';
  }

  @override
  String get socialImportChooseFiles => 'ZIP-bestanden kiezen';

  @override
  String get socialImportChooseOther => 'Een ander bestand kiezen';

  @override
  String get socialImportCityCredit => 'Plaatsnamen: GeoNames, CC BY 4.0';

  @override
  String get socialImportDamagedBody =>
      'Misschien is de download niet volledig. Download de export opnieuw en kies dan het nieuwe bestand.';

  @override
  String get socialImportDamagedTitle => 'Dit bestand is niet leesbaar';

  @override
  String socialImportDeletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString berichten die je hebt verwijderd, blijven verwijderd.',
      one: '1 bericht dat je hebt verwijderd, blijft verwijderd.',
    );
    return '$_temp0';
  }

  @override
  String get socialImportDeleteZips =>
      'Je kunt de ZIP-bestanden nu verwijderen. Lotti heeft eigen kopieën van de foto’s en video’s.';

  @override
  String get socialImportDoneBody => 'Nu in je tijdlijn.';

  @override
  String socialImportFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString items konden niet worden opgeslagen',
      one: '1 item kon niet worden opgeslagen',
    );
    return '$_temp0';
  }

  @override
  String get socialImportFilesTitle => '2. Voeg de bestanden hier toe';

  @override
  String get socialImportGoOn => 'Verdergaan';

  @override
  String get socialImportGoToBeginning => 'Naar het begin';

  @override
  String get socialImportHtmlBody =>
      'Lotti kan alleen de JSON-indeling lezen. Vraag de export opnieuw aan en kies JSON als indeling.';

  @override
  String get socialImportHtmlTitle => 'Deze export is in HTML';

  @override
  String socialImportJoined(String date) {
    return 'Je werd lid op $date. Dat wordt het begin van je tijdlijn.';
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
          '$countString berichten staan er al. Je notities, foto’s en wijzigingen blijven zoals ze zijn.',
      one: '1 bericht staat er al. Je notities, foto’s en wijzigingen blijven zoals ze zijn.',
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
      other: '$countString onderdelen konden niet worden geïmporteerd',
      one: '1 onderdeel kon niet worden geïmporteerd',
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
      other: '$countString berichten tonen hun likes',
      one: '1 bericht toont zijn likes',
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
      other: '$countString foto’s of video’s zitten niet in de export',
      one: '1 foto of video zit niet in de export',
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
      other: '$countString nieuwe berichten',
      one: '1 nieuw bericht',
    );
    return '$_temp0';
  }

  @override
  String get socialImportNothingNew => 'Alles in deze export staat er al';

  @override
  String get socialImportPartBody =>
      'De berichten noemen ze, maar ze zitten niet in deze bestanden. Waarschijnlijk kwam je export in meerdere delen. Voeg de andere toe, of importeer zonder.';

  @override
  String socialImportPartTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Er ontbreken $countString foto’s en video’s',
      one: 'Er ontbreekt 1 foto of video',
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
      other: '$countString foto’s',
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
      other: '$countString berichten hebben een plaats',
      one: '1 bericht heeft een plaats',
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
      other: '$countString berichten',
      one: '1 bericht',
    );
    return '$_temp0';
  }

  @override
  String get socialImportPrivacy =>
      'De bestanden worden op dit apparaat gelezen. Geïmporteerde berichten worden daarna met je eigen apparaten gesynchroniseerd, net als al je items. Ze gaan naar geen enkele AI.';

  @override
  String socialImportProgress(int total, String year) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'van $totalString. Nu bij $year.';
  }

  @override
  String get socialImportReading => 'Je export wordt gelezen…';

  @override
  String get socialImportShowInLogbook => 'Tonen in het logboek';

  @override
  String socialImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString berichten importeren',
      one: '1 bericht importeren',
    );
    return '$_temp0';
  }

  @override
  String get socialImportStep1Body =>
      'Je gegevens en toestemmingen, en daarna je gegevens exporteren.';

  @override
  String get socialImportStep1Title => 'Open Accountcentrum';

  @override
  String get socialImportStep2Body =>
      'Kies bij Instagram ook je verhalen. De HTML-indeling kan niet worden gelezen.';

  @override
  String get socialImportStep2Title => 'Kies berichten, en JSON als indeling';

  @override
  String get socialImportStep3Body =>
      'Dat kan uren of dagen duren. Download daarna de ZIP-bestanden.';

  @override
  String get socialImportStep3Title => 'Wacht op de e-mail';

  @override
  String get socialImportStepsTitle =>
      '1. Haal je export op bij Facebook of Instagram';

  @override
  String get socialImportStop => 'Importeren stoppen';

  @override
  String socialImportStoppedBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Nog te gaan: $countString. Niets wordt dubbel geïmporteerd, dus je kunt altijd verdergaan.';
  }

  @override
  String get socialImportStopping => 'Bezig met stoppen…';

  @override
  String socialImportStoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De export bevat $countString verhalen',
      one: 'De export bevat 1 verhaal',
    );
    return '$_temp0';
  }

  @override
  String get socialImportSubtitle => 'Haal oude berichten naar je tijdlijn';

  @override
  String get socialImportTitle => 'Sociale media importeren';

  @override
  String socialImportUndated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString berichten hebben geen datum',
      one: '1 bericht heeft geen datum',
    );
    return '$_temp0';
  }

  @override
  String get socialImportUnknownBody =>
      'Dit lijkt geen export van Facebook, Instagram of X. Controleer of je het juiste bestand hebt gekozen.';

  @override
  String get socialImportUnknownTitle => 'Geen berichten gevonden';

  @override
  String socialImportUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString foto’s of video’s zijn niet leesbaar',
      one: '1 foto of video is niet leesbaar',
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
      other: '$countString video’s',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get socialImportXStep1Body =>
      'Je account, en daarna Een archief van je gegevens downloaden.';

  @override
  String get socialImportXStep1Title => 'Open Instellingen en privacy';

  @override
  String get socialImportXStep2Body =>
      'X vraagt om je wachtwoord en stuurt je misschien een code.';

  @override
  String get socialImportXStep2Title =>
      'Bevestig dat jij het bent en vraag het archief aan';

  @override
  String get socialImportXStep3Body =>
      'X stuurt een e-mail en een melding als het archief klaar is. Dat kan een dag of langer duren. Download daarna het ZIP-bestand.';

  @override
  String get socialImportXStep3Title => 'Wacht op het bericht';

  @override
  String get socialImportXStepsTitle => 'Of haal je archief op bij X';

  @override
  String get socialImportYourFiles => 'Je bestanden';

  @override
  String get socialPostAddLikes => 'Likes toevoegen';

  @override
  String socialPostJoined(String platform) {
    return 'Je werd lid van $platform';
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
      'Alle reacties samen. Laat het leeg als je het niet weet.';

  @override
  String get socialPostLikesInvalid => 'Vul een heel getal in.';

  @override
  String get socialPostLikesTitle => 'Likes';

  @override
  String socialPostStory(String platform) {
    return '$platform-verhaal';
  }

  @override
  String socialPostWith(String names) {
    return 'met $names';
  }

  @override
  String get speechLanguageAfrikaans => 'Afrikaans';

  @override
  String get speechLanguageAlbanian => 'Albanees';

  @override
  String get speechLanguageAmharic => 'Amhaars';

  @override
  String get speechLanguageArmenian => 'Armeens';

  @override
  String get speechLanguageAssamese => 'Assamees';

  @override
  String get speechLanguageAzerbaijani => 'Azerbeidzjaans';

  @override
  String get speechLanguageBashkir => 'Basjkiers';

  @override
  String get speechLanguageBelarusian => 'Belarussisch';

  @override
  String get speechLanguageBosnian => 'Bosnisch';

  @override
  String get speechLanguageBurmese => 'Birmaans';

  @override
  String get speechLanguageChineseSimplified => 'Chinees (vereenvoudigd)';

  @override
  String get speechLanguageChineseTraditional => 'Chinees (traditioneel)';

  @override
  String get speechLanguageGeorgian => 'Georgisch';

  @override
  String get speechLanguageGujarati => 'Gujarati';

  @override
  String get speechLanguageIcelandic => 'IJslands';

  @override
  String get speechLanguageKannada => 'Kannada';

  @override
  String get speechLanguageKazakh => 'Kazachs';

  @override
  String get speechLanguageKhmer => 'Khmer';

  @override
  String get speechLanguageKurdishKurmanji => 'Koerdisch (Kurmancî)';

  @override
  String get speechLanguageKurdishSorani => 'Koerdisch (Soranî)';

  @override
  String get speechLanguageKyrgyz => 'Kirgizisch';

  @override
  String get speechLanguageLao => 'Laotiaans';

  @override
  String get speechLanguageMacedonian => 'Macedonisch';

  @override
  String get speechLanguageMalay => 'Maleis';

  @override
  String get speechLanguageMalayalam => 'Malayalam';

  @override
  String get speechLanguageMarathi => 'Marathi';

  @override
  String get speechLanguageMongolian => 'Mongools';

  @override
  String get speechLanguageNorwegianBokmal => 'Noors - Bokmål';

  @override
  String get speechLanguageNorwegianNynorsk => 'Noors - Nynorsk';

  @override
  String get speechLanguageOdia => 'Odia';

  @override
  String get speechLanguagePersian => 'Perzisch';

  @override
  String get speechLanguagePunjabi => 'Punjabi';

  @override
  String get speechLanguageSerbianCyrillic => 'Servisch (Cyrillisch)';

  @override
  String get speechLanguageSerbianLatin => 'Servisch (Latijns)';

  @override
  String get speechLanguageSinhala => 'Singalees';

  @override
  String get speechLanguageTajik => 'Tadzjieks';

  @override
  String get speechLanguageTamil => 'Tamil';

  @override
  String get speechLanguageTatar => 'Tataars';

  @override
  String get speechLanguageTelugu => 'Telugu';

  @override
  String get speechLanguageTurkmen => 'Turkmeens';

  @override
  String get speechLanguageUrdu => 'Urdu';

  @override
  String get speechLanguageUzbekCyrillic => 'Oezbeeks (Cyrillisch)';

  @override
  String get speechLanguageUzbekLatin => 'Oezbeeks (Latijns)';

  @override
  String get speechModalSelectLanguage => 'Taal selecteren';

  @override
  String get speechModalTitle => 'Erkenning van spraak';

  @override
  String get speechNoAudioRecorded =>
      'Er is geen audio opgenomen. Probeer het opnieuw.';

  @override
  String get speechSettingsAutoPrepareChatAudio =>
      'Chataudio automatisch voorbereiden';

  @override
  String get speechSettingsChatAudioDescription =>
      'Bereid nieuwe chatantwoorden op dit apparaat voor, zodat het afspelen sneller begint. Audio speelt pas af als je op afspelen tikt.';

  @override
  String get speechSettingsChatAudioLabel => 'Chataudio';

  @override
  String speechSettingsCloudVoiceChanged(String language, String voice) {
    return 'Stem voor $language: $voice';
  }

  @override
  String get speechSettingsCloudVoiceChosenTag => 'Jouw keuze';

  @override
  String speechSettingsCloudVoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stemmen',
      one: '1 stem',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCloudVoiceDefaultTag => 'Standaard';

  @override
  String speechSettingsCloudVoiceInUse(String voice) {
    return 'In gebruik: $voice';
  }

  @override
  String speechSettingsCloudVoiceListen(String voice) {
    return 'Luister naar $voice';
  }

  @override
  String get speechSettingsCloudVoicePickerHint =>
      'Tik op een stem om hem te horen en te gebruiken.';

  @override
  String get speechSettingsCloudVoicePreviousTag => 'Vorige';

  @override
  String get speechSettingsCloudVoiceSample =>
      'Hoi! Zo klink ik als ik je samenvattingen voorlees.';

  @override
  String get speechSettingsCloudVoicesDescription =>
      'Elke taal wordt voorgelezen met de stem die hier staat. Tik om hem te horen of te wijzigen.';

  @override
  String get speechSettingsCloudVoicesFewerLanguages => 'Minder talen';

  @override
  String speechSettingsCloudVoiceSheetTitle(String language) {
    return 'Stem: $language';
  }

  @override
  String get speechSettingsCloudVoicesLabel => 'Cloudstemmen';

  @override
  String get speechSettingsCloudVoicesLoading => 'Stemmen laden';

  @override
  String get speechSettingsCloudVoicesNone =>
      'Voorlezen gebruikt de stem op het apparaat. Kies een voorleesmodel in een inferentieprofiel om een cloudstem te gebruiken.';

  @override
  String speechSettingsCloudVoicesOtherLanguages(int count) {
    return 'Andere talen ($count)';
  }

  @override
  String get speechSettingsCloudVoicesRetry => 'Opnieuw proberen';

  @override
  String get speechSettingsCloudVoicesUnavailable =>
      'De stemmen konden niet worden geladen. Controleer de verbinding en de API-sleutel van de provider.';

  @override
  String speechSettingsCloudVoicesWithChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count met meerdere stemmen om uit te kiezen',
      one: '1 met meerdere stemmen om uit te kiezen',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCoachSoundDescription =>
      'Bij de vragen voor een nieuw doel en in ‘Doelen doorlopen’ stelt je coach elke vraag hardop. Dit is de schakelaar ‘Geluid’ boven in een sessie.';

  @override
  String get speechSettingsCoachSoundLabel => 'Sessies met je coach';

  @override
  String get speechSettingsCoachSoundTitle =>
      'Vragen van een sessie hardop stellen';

  @override
  String get speechSettingsModelDescription => 'Speechmodel voor het apparaat';

  @override
  String speechSettingsModelDownloadSize(String size) {
    return '$size · wordt één keer gedownload, als je voor het eerst laat voorlezen';
  }

  @override
  String get speechSettingsModelLabel => 'Model';

  @override
  String get speechSettingsRecommendedBadge => 'Aanbevolen';

  @override
  String get speechSettingsSpeedDescription =>
      'Hoe snel samenvattingen worden gelezen';

  @override
  String get speechSettingsSpeedLabel => 'Leessnelheid';

  @override
  String get speechSettingsVoiceDescription =>
      'Voor profielen zonder cloudstem';

  @override
  String get speechSettingsVoiceLabel => 'Stem op het apparaat';

  @override
  String get speechVoiceGenderFemale => 'Vrouwen';

  @override
  String get speechVoiceGenderMale => 'Man';

  @override
  String get speechVoicePreviewTooltip => 'Voorbeeld van spraak';

  @override
  String get spotifyImportAccountDataBody =>
      'Accountgegevens (Account data) omvatten alleen het laatste jaar. Vraag Spotify om de uitgebreide streaminggeschiedenis (Extended streaming history).';

  @override
  String get spotifyImportAccountDataTitle => 'Dit is het andere pakket';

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

    return 'Weergaven per jaar, $from tot $to. De meeste in $year: $countString.';
  }

  @override
  String spotifyImportCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString keer afgespeeld',
      one: '1 keer afgespeeld',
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
      other:
          '$countString weergaven die je hebt verwijderd, blijven verwijderd.',
      one: '1 weergave die je hebt verwijderd, blijft verwijderd.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportDone =>
      'Je vindt ze op de dagpagina. Het logboek toont ze als je Muziek kiest in het filter.';

  @override
  String get spotifyImportFrom => 'Beginnen met';

  @override
  String spotifyImportKnown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString weergaven zijn hier al.',
      one: '1 weergave is hier al.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportPrivacy =>
      'De bestanden worden op dit apparaat gelezen. Ze bevatten ook IP-adressen, apparaten en landen, die niet in je items komen. De nummers worden daarna met je eigen apparaten gesynchroniseerd, net als al je items. Ze gaan naar geen enkele AI.';

  @override
  String spotifyImportShort(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString weergaven korter dan 30 seconden worden weggelaten.',
      one: '1 weergave korter dan 30 seconden wordt weggelaten.',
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
      other: '$countString weergaven importeren',
      one: '1 weergave importeren',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportStep1Body =>
      'Log in en scrol naar het downloaden van je gegevens.';

  @override
  String get spotifyImportStep1Title => 'Open spotify.com/account/privacy';

  @override
  String get spotifyImportStep2Body =>
      'Die omvat al je jaren op Spotify. Accountgegevens (Account data) omvatten alleen het laatste.';

  @override
  String get spotifyImportStep2Title =>
      'Kies de uitgebreide streaminggeschiedenis (Extended streaming history)';

  @override
  String get spotifyImportStepsTitle =>
      '1. Haal je geschiedenis op bij Spotify';

  @override
  String get spotifyImportSubtitle =>
      'Bewaar de nummers die je hebt beluisterd';

  @override
  String get spotifyImportTitle => 'Spotify-geschiedenis importeren';

  @override
  String get spotifyImportUnknownBody =>
      'Kies het ZIP-bestand dat Spotify van je uitgebreide streaminggeschiedenis (Extended streaming history) heeft gemaakt.';

  @override
  String get spotifyImportUnknownTitle => 'Dit is geen Spotify-geschiedenis';

  @override
  String spotifyImportUnnamed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString weergaven met ontbrekende gegevens worden weggelaten.',
      one: '1 weergave met ontbrekende gegevens wordt weggelaten.',
    );
    return '$_temp0';
  }

  @override
  String get surveyBackButton => 'Terug';

  @override
  String get surveyCancelConfirmation => 'De enquête annuleren?';

  @override
  String get surveyChooseOneOption => 'Kies één optie';

  @override
  String get surveyChooseOneOrMoreOptions => 'Kies een of meer opties';

  @override
  String get surveyDiscardConfirmation => 'Resultaten verwerpen en stoppen?';

  @override
  String get surveyInputNumberValidation => 'Voer een nummer in';

  @override
  String get surveyNextButton => 'Volgende';

  @override
  String get surveyNoButton => 'Nee';

  @override
  String get surveyProgressOf => 'van';

  @override
  String get surveyTapToAnswer => 'Tik op om te antwoorden';

  @override
  String get surveyValueAnd => 'en';

  @override
  String get surveyValueBetween => 'Moet tussen';

  @override
  String get surveyYesButton => 'Ja';

  @override
  String get syncAddDeviceAction => 'Apparaat toevoegen';

  @override
  String get syncAddDeviceConnected =>
      'Het nieuwe apparaat is toegevoegd — rond de emoji-verificatie af voordat je verstuurt.';

  @override
  String get syncAddDeviceCopyCode => 'Koppelcode kopiëren';

  @override
  String get syncAddDeviceGenerateFailed =>
      'Kon geen koppelcode maken. Probeer het opnieuw.';

  @override
  String get syncAddDeviceHideCode => 'Koppelcode verbergen';

  @override
  String get syncAddDeviceIntro =>
      'Installeer Lotti daar, open Instellingen → Synchronisatie → Apparaten en kies Synchronisatie instellen.';

  @override
  String get syncAddDeviceRevealCode => 'Koppelcode als tekst tonen';

  @override
  String get syncAddDeviceRosterError =>
      'Kon niet controleren of het nieuwe apparaat is toegevoegd.';

  @override
  String get syncAddDeviceSecurityNote =>
      'Deze code is een sleutel tot je account — laat hem alleen aan je eigen nieuwe apparaat zien.';

  @override
  String get syncAddDeviceSendMessages => 'Berichtgeschiedenis verzenden';

  @override
  String get syncAddDeviceSendSettings => 'Instellingen versturen';

  @override
  String get syncAddDeviceSendSettingsReady =>
      'Nieuw apparaat geverifieerd — klaar om te versturen.';

  @override
  String get syncAddDeviceStepScanTitle => 'Scan dit op het nieuwe apparaat';

  @override
  String get syncAddDeviceTimelineJoined =>
      'Toegetreden — bevestig de emoji\'s op beide schermen';

  @override
  String get syncAddDeviceTimelineVerified =>
      'Geverifieerd — klaar voor de overdracht';

  @override
  String get syncAddDeviceTimelineWaiting => 'Wachten op het nieuwe apparaat…';

  @override
  String get syncAddDeviceUnavailable =>
      'Stel sync in op dit apparaat voordat je er een toevoegt.';

  @override
  String get syncAddDeviceUnlockHint =>
      'Wordt ontgrendeld na de emoji-match — daarvoor kan het nieuwe apparaat ze toch niet ontsleutelen.';

  @override
  String get syncCredentialsEditDetails => 'Inloggegevens bewerken';

  @override
  String get syncCredentialsErrorConfigurationFailed =>
      'Ingelogd, maar de synckamer kon niet worden aangemaakt. Probeer het opnieuw; blijft het mislukken, controleer dan of het account kamers mag aanmaken.';

  @override
  String get syncCredentialsErrorHomeserver =>
      'Voer de server in als webadres dat begint met https://.';

  @override
  String get syncCredentialsErrorLoginFailed =>
      'De server accepteerde deze inloggegevens niet. Controleer het serveradres, de Matrix-ID en het wachtwoord en probeer het opnieuw.';

  @override
  String get syncCredentialsErrorPassword =>
      'Voer het wachtwoord van het account in.';

  @override
  String get syncCredentialsErrorUser =>
      'Voer je volledige Matrix-ID in, zoals @naam:example.com.';

  @override
  String get syncCredentialsFailedTitle => 'Dat inloggen is niet gelukt';

  @override
  String get syncCredentialsHidePassword => 'Wachtwoord verbergen';

  @override
  String get syncCredentialsHomeserverHint => 'https://matrix.example.com';

  @override
  String get syncCredentialsHomeserverLabel => 'Serveradres';

  @override
  String get syncCredentialsIntro =>
      'Lotti logt in en maakt in dat account een versleutelde synckamer aan. Gebruik een account dat alleen voor sync is, niet een waarmee je chat.';

  @override
  String get syncCredentialsKeptOnDevice =>
      'Je wachtwoord blijft in de beveiligde opslag van dit apparaat en Lotti wijzigt het nooit. Alleen de server die je invoert ziet het — plus de koppelcodes die je later voor je eigen apparaten maakt: die bevatten het, zodat ook zij kunnen inloggen.';

  @override
  String get syncCredentialsPasswordLabel => 'Wachtwoord';

  @override
  String get syncCredentialsShowPassword => 'Wachtwoord tonen';

  @override
  String get syncCredentialsSubmit => 'Inloggen en sync instellen';

  @override
  String get syncCredentialsTitle => 'Log in met je Matrix-account';

  @override
  String get syncCredentialsUsePairingCode =>
      'Heb je een koppelcode? Gebruik die dan';

  @override
  String get syncCredentialsUserHint => '@naam:example.com';

  @override
  String get syncCredentialsUserLabel => 'Matrix-ID';

  @override
  String get syncDeleteConfigConfirm => 'Stoppen met synchroniseren';

  @override
  String get syncDeleteConfigQuestion =>
      'Synchroniseren op dit apparaat stoppen?';

  @override
  String get syncDeviceRemovalInProgress => 'Apparaat wordt verwijderd…';

  @override
  String syncDevicesCount(num count, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apparaten op $server',
      one: '1 apparaat op $server',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesJustJoined(String deviceName) {
    return '$deviceName is zojuist toegetreden en geverifieerd';
  }

  @override
  String get syncDevicesJustJoinedHint =>
      'Geef het nu je instellingen en berichtgeschiedenis.';

  @override
  String get syncDevicesKeylessHint =>
      'Het koppelen is nooit voltooid — het kan alleen worden verwijderd.';

  @override
  String syncDevicesLastSeen(String date) {
    return 'Laatst gezien op $date';
  }

  @override
  String get syncDevicesLoadFailed =>
      'De apparatenlijst kon niet worden geladen.';

  @override
  String get syncDevicesOnlyThisDevice =>
      'Er zijn geen andere apparaten aangemeld.';

  @override
  String syncDevicesPaired(String date) {
    return 'Gekoppeld op $date';
  }

  @override
  String syncDevicesPausedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count niet-geverifieerde apparaten kunnen nieuwe items niet lezen — verwijder of verifieer ze hieronder.',
      one: '1 niet-geverifieerd apparaat kan nieuwe items niet lezen — verwijder of verifieer het hieronder.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerDeleteOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count niet-geverifieerde apparaten kunnen nieuwe items niet lezen — verwijder ze hieronder.',
      one: '1 niet-geverifieerd apparaat kan nieuwe items niet lezen — verwijder het hieronder.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerVerifyOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count niet-geverifieerde apparaten kunnen nieuwe items niet lezen — verifieer ze hieronder.',
      one: '1 niet-geverifieerd apparaat kan nieuwe items niet lezen — verifieer het hieronder.',
    );
    return '$_temp0';
  }

  @override
  String get syncDevicesStaleHint => 'Waarschijnlijk niet meer in gebruik';

  @override
  String get syncDevicesSyncResumed =>
      'Elk gekoppeld apparaat kan je items weer lezen.';

  @override
  String get syncDevicesThisDeviceChip => 'Dit apparaat';

  @override
  String get syncDevicesUnverifiedChip => 'Niet geverifieerd';

  @override
  String get syncDevicesVerifiedChip => 'Geverifieerd';

  @override
  String get syncDisconnectExplanation =>
      'Je notities blijven op dit apparaat staan. Het wordt afgemeld bij het sync-account en heeft een nieuwe koppelcode nodig om weer te synchroniseren. Je andere apparaten worden niet beïnvloed.';

  @override
  String get syncDisconnectFailed =>
      'Kon de synchronisatie van dit apparaat niet stoppen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get syncEntitiesConfirm => 'Start sync';

  @override
  String get syncEntitiesMessage =>
      'Kies de entiteiten die u wilt synchroniseren.';

  @override
  String get syncEntitiesSuccessDescription => 'Alles is up-to-date.';

  @override
  String get syncEntitiesSuccessTitle => 'Compleet synchroniseren';

  @override
  String get syncHealthSubtitle =>
      'Controleer of je apparaten dezelfde gegevens hebben';

  @override
  String get syncHealthTitle => 'Synchronisatiestatus';

  @override
  String syncListCountSummary(String label, int itemCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount items',
      one: '1 item',
      zero: '0 items',
    );
    return '$label · $_temp0';
  }

  @override
  String get syncListPayloadKindLabel => 'Payload';

  @override
  String get syncListUnknownPayload => 'Onbekende lading';

  @override
  String get syncManageSubscription => 'Abonnement beheren';

  @override
  String get syncManageSubscriptionFailed =>
      'De abonnementspagina kon niet worden geopend. Probeer het later opnieuw.';

  @override
  String get syncNotLoggedInToast => 'Synchronisatie is niet aangemeld';

  @override
  String get syncPairBack => 'Terug';

  @override
  String get syncPairCameraDenied =>
      'Lotti heeft cameratoegang nodig om te scannen. Sta het toe in de systeeminstellingen of voer de code handmatig in.';

  @override
  String get syncPairCameraRetry => 'Camera opnieuw proberen';

  @override
  String get syncPairCheckAgain => 'Opnieuw controleren';

  @override
  String get syncPairCheckCode =>
      'Het nieuwe apparaat toont dezelfde code voordat het verbindt — vergelijk ze.';

  @override
  String get syncPairCheckCodeLabel => 'Controlecode';

  @override
  String get syncPairClipboardEmpty =>
      'Er is niets om te plakken. Kopieer eerst de koppelcode op je andere apparaat.';

  @override
  String get syncPairClipboardUnavailable =>
      'Het klembord kon niet worden gelezen. Plak de code rechtstreeks in het veld.';

  @override
  String get syncPairConnectButton => 'De codes komen overeen — verbinden';

  @override
  String get syncPairDiscardCode => 'Ze komen niet overeen';

  @override
  String get syncPairedFirstDeviceBody =>
      'Het is het eerste apparaat op je account. Voeg er wanneer je wilt een toe — alles wat je hier schrijft staat er dan klaar voor.';

  @override
  String get syncPairedFirstDeviceTitle =>
      'Synchronisatie is ingesteld op dit apparaat';

  @override
  String get syncPairedSettingsStep =>
      'Categorieën, gewoonten, dashboards en AI-configuratie — verstuurd vanaf je andere apparaat nadat de emoji\'s overeenkomen.';

  @override
  String get syncPairedSettingsStepFallback =>
      'Als je het hebt gesloten, open je op het andere apparaat Instellingen → Instellingen synchroniseren → Onderhoud, voer je de instellingensynchronisatie uit en kies je daarna Berichtgeschiedenis.';

  @override
  String get syncPairedSettingsStepTitle => 'Ontvang je instellingen';

  @override
  String get syncPairedStepsLeft =>
      'Nog twee stappen voordat dit apparaat je dagboek kan lezen.';

  @override
  String get syncPairedVerifyFallback =>
      'Nog geen emoji? Controleer opnieuw – of open Apparaten en start het daar.';

  @override
  String get syncPairedVerifyStep =>
      'Beide apparaten laten zo zeven emoji\'s zien. Tot ze overeenkomen, ziet dit apparaat alleen versleutelde tekst.';

  @override
  String get syncPairedVerifyStepDone =>
      'Emoji kloppen – dit apparaat kan je notities lezen';

  @override
  String get syncPairedVerifyStepTitle => 'Bevestig de emoji\'s';

  @override
  String get syncPairedVerifyWaiting => 'Wachten tot de emoji verschijnen…';

  @override
  String get syncPairEnterManually => 'Plak de code in plaats daarvan';

  @override
  String get syncPairEnterNewCode => 'Nieuwe code invoeren';

  @override
  String get syncPairErrorMalformed =>
      'Dit lijkt geen koppelcode. Controleer of je hem helemaal hebt gekopieerd – druk op het andere apparaat opnieuw op Koppelcode kopiëren.';

  @override
  String get syncPairErrorVersion =>
      'Deze code komt van een andere versie van Lotti. Werk beide apparaten bij en probeer het opnieuw.';

  @override
  String get syncPairFirstDeviceHint =>
      'Er is nog geen ander apparaat om van te kopiëren — je eerste code komt uit het provisioningtool van je synchronisatieserver.';

  @override
  String get syncPairFirstDeviceHintWithAccount =>
      'Er is nog geen ander apparaat om van te kopiëren. Je eerste code komt uit de provisioning-tool van je syncserver — of sla de code over en log in met een Matrix-account.';

  @override
  String get syncPairFirstDeviceTitle => 'Je eerste apparaat instellen?';

  @override
  String get syncPairGoToDevices => 'Naar Apparaten';

  @override
  String get syncPairMismatchWarning =>
      'Verschillende codes betekenen dat deze niet van jouw apparaat komt. Verbind niet — haal een verse code van je eigen apparaat.';

  @override
  String get syncPairOnlyOwnCode =>
      'De code is een sleutel tot je account. Gebruik alleen een code van je eigen apparaat — met de code van iemand anders gaat alles wat je schrijft naar diegene.';

  @override
  String get syncPairOpenManual => 'Open de gids voor het eerste apparaat';

  @override
  String get syncPairPasteTitle => 'Plak de koppelcode';

  @override
  String get syncPairRetryThisCode => 'Deze code opnieuw proberen';

  @override
  String get syncPairReviewIntro =>
      'Je andere apparaat toont een controlecode onder zijn QR. Die moet precies deze zijn:';

  @override
  String get syncPairReviewTitle => 'Vergelijk voordat je verbindt';

  @override
  String get syncPairSameCodeQuestion => 'Dezelfde code op beide schermen?';

  @override
  String get syncPairScanHint =>
      'Richt op de QR onder Apparaat toevoegen op je andere apparaat.';

  @override
  String get syncPairScanLink => 'Camera bij de hand? Scan dan de QR';

  @override
  String get syncPairScannerRejected =>
      'Dat is de code die je hebt geweigerd. Scan de code die je eigen apparaat toont, of plak hem hieronder.';

  @override
  String get syncPairScanTitle => 'Scan de koppelcode';

  @override
  String get syncPairShowEmoji => 'Toon de emoji\'s';

  @override
  String get syncPairSignInWithAccount => 'Inloggen met een Matrix-account';

  @override
  String get syncPairWhereToFind =>
      'Hij staat op je andere apparaat, onder Apparaat toevoegen — kopieer hem daar en plak hem hier.';

  @override
  String get syncPayloadAgentBundle => 'Agent bundel';

  @override
  String get syncPayloadAgentEntity => 'Agent-entiteit';

  @override
  String get syncPayloadAgentLink => 'Agentlink';

  @override
  String get syncPayloadAgentWakeCoordination => 'Coördinatie van agentruns';

  @override
  String get syncPayloadAiConfig => 'AI configuratie';

  @override
  String get syncPayloadAiConfigDelete => 'AI configuratie verwijderen';

  @override
  String get syncPayloadBackfillRequest => 'Terugvullen verzoek';

  @override
  String get syncPayloadBackfillResponse => 'Terugvulrespons';

  @override
  String get syncPayloadCompanionCustomization => 'Uiterlijk van de metgezel';

  @override
  String get syncPayloadConfigFlag => 'Configuratievlag';

  @override
  String get syncPayloadConsumptionEvent => 'AI-verbruik';

  @override
  String get syncPayloadDailyOsUserName => 'Daily OS-naam';

  @override
  String get syncPayloadDeepBackfillInventory =>
      'Inventaris voor diep terugvullen';

  @override
  String get syncPayloadDeepBackfillRequest => 'Verzoek voor diep terugvullen';

  @override
  String get syncPayloadEmbeddingVectors => 'Inbeddingsvectoren';

  @override
  String get syncPayloadEntityDefinition => 'De definitie van entiteit';

  @override
  String get syncPayloadEntryLink => 'Verwijzing naar invoer';

  @override
  String get syncPayloadGitHubAccount => 'GitHub-account';

  @override
  String get syncPayloadJournalEntity => 'Journal';

  @override
  String get syncPayloadMediaRequest => 'Media-aanvraag';

  @override
  String get syncPayloadNotification => 'Kennisgeving';

  @override
  String get syncPayloadNotificationStateUpdate =>
      'Actualisering van de status van kennisgeving';

  @override
  String get syncPayloadOutboxBundle => 'Outbox bundel';

  @override
  String get syncPayloadSavedTaskFilter => 'Opgeslagen taakfilter';

  @override
  String get syncPayloadSavedTaskFilterDelete =>
      'Opgeslagen taakfilter verwijderen';

  @override
  String get syncPayloadSyncNodeProfile => 'Knoopprofiel synchroniseren';

  @override
  String get syncPayloadThemingSelection => 'Themaselectie';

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
    return 'Postvak IN: $count';
  }

  @override
  String syncQueueOutgoingSemanticLabel(int count) {
    return 'Postvak UIT: $count';
  }

  @override
  String syncReauthExplanation(String deviceName) {
    return 'De synchronisatieserver accepteerde het opgeslagen wachtwoord niet. Voer het huidige wachtwoord van je synchronisatieaccount in om $deviceName uit de synchronisatie te verwijderen.';
  }

  @override
  String get syncReauthInvalidPassword =>
      'Dat wachtwoord werkte niet. Controleer het en probeer het opnieuw.';

  @override
  String get syncReauthPasswordLabel =>
      'Wachtwoord voor je synchronisatieaccount';

  @override
  String get syncReauthTitle => 'Bevestig dat jij het bent';

  @override
  String get syncSetupCta => 'Synchronisatie instellen';

  @override
  String get syncSetupEmptyFootnote =>
      'Draait op je eigen synchronisatieserver · niets verlaat je apparaten onversleuteld';

  @override
  String get syncSetupEmptyFootnoteHosted =>
      'Je eigen syncserver of Lotti Sync · niets verlaat je apparaten onversleuteld';

  @override
  String get syncSetupEmptyHint =>
      'Je dagboek op elk apparaat dat je bezit. End-to-end versleuteld, alleen tussen jouw apparaten — zonder cloudaccount.';

  @override
  String get syncSetupEmptyTitle => 'Synchroniseer je apparaten';

  @override
  String get syncSetupUseAccountLink =>
      'In plaats daarvan inloggen met een Matrix-account';

  @override
  String get syncStepAiSettings => 'AI-instellingen';

  @override
  String get syncStepCategories => 'Categorieën';

  @override
  String get syncStepDashboards => 'Dashboards';

  @override
  String get syncStepHabits => 'Gewoontes';

  @override
  String get syncStepLabels => 'Labels';

  @override
  String get syncStepMeasurables => 'Meetbare';

  @override
  String get syncStepPreferences => 'Thema, begroeting en schakelaars';

  @override
  String get syncStepSavedTaskFilters => 'Opgeslagen taakfilters';

  @override
  String get syncStepSpeechDictionary => 'Spraakwoordenboek';

  @override
  String get syncSubscribeAnnual => 'Jaarlijks abonneren';

  @override
  String get syncSubscribeAwaiting =>
      'Rond de betaling af in je browser. Dit scherm gaat vanzelf verder zodra die binnen is.';

  @override
  String get syncSubscribeClaiming =>
      'Betaling ontvangen. Je sync-account wordt ingericht…';

  @override
  String get syncSubscribeEntry => 'Lotti Sync nemen';

  @override
  String get syncSubscribeErrorAlreadySetUp =>
      'Het account van dit abonnement is al ingericht. Voeg dit apparaat toe vanaf een van je apparaten dat al synchroniseert.';

  @override
  String get syncSubscribeErrorBrowser =>
      'Er kon geen browser worden geopend voor de betaling.';

  @override
  String get syncSubscribeErrorInvalidBundle =>
      'Deze app weigerde het account dat je abonnement leverde. Werk Lotti bij en probeer het opnieuw.';

  @override
  String get syncSubscribeErrorOffline =>
      'Lotti Sync is niet bereikbaar. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get syncSubscribeErrorService =>
      'Lotti Sync kon dat nu niet afronden. Probeer het over een paar minuten opnieuw.';

  @override
  String get syncSubscribeExpired =>
      'Die betaling is verlopen voordat er betaald was. Kies een abonnement om opnieuw te beginnen.';

  @override
  String get syncSubscribeFootnote =>
      'Betaling met kaart of PayPal via Paddle, onze betaalprovider. Op elk moment opzegbaar.';

  @override
  String get syncSubscribeIntro =>
      'Lotti host de synchronisatie tussen je apparaten. Alles blijft end-to-end versleuteld, dus alleen je eigen apparaten kunnen je items lezen — zelfs Lotti niet.';

  @override
  String get syncSubscribeMonthly => 'Maandelijks abonneren';

  @override
  String get syncSubscribeOpening => 'Beveiligde betaalpagina wordt geopend…';

  @override
  String get syncSubscribeReopen => 'Betaalpagina opnieuw openen';

  @override
  String get syncSubscribeTitle => 'Lotti Sync';

  @override
  String get syncVerifiedCelebrationBody =>
      'Vanaf nu synchroniseert alles wat je schrijft — end-to-end versleuteld, van machine naar machine.';

  @override
  String get syncVerifiedCelebrationTitle => 'Je apparaten vertrouwen elkaar';

  @override
  String get syncVerifyModalTitle => 'Bevestig je apparaat';

  @override
  String get syncVerifyPromptLine1 => 'Beide schermen tonen zeven emoji\'s.';

  @override
  String get syncVerifyPromptQuestion =>
      'Dezelfde emoji\'s, dezelfde volgorde?';

  @override
  String get syncVerifyStaleConfirm => 'Toch verifiëren';

  @override
  String syncVerifyStaleMessage(String deviceName) {
    return '$deviceName heeft zich al een tijd niet gemeld. Verifiëren werkt alleen zolang het wakker is, online is en Lotti toont — anders wacht de emojicontrole op een antwoord dat nooit komt.';
  }

  @override
  String get syncVerifyStaleTitle => 'Dit apparaat is mogelijk offline';

  @override
  String get syncVerifyTheyDiffer => 'Ze verschillen — annuleren';

  @override
  String get syncVerifyTheyMatch => 'Ze komen overeen';

  @override
  String get syncWizardStepCheck => 'Controleren';

  @override
  String get syncWizardStepConnect => 'Verbinden';

  @override
  String get syncWizardStepGetCode => 'Code ophalen';

  @override
  String syncWizardStepStatus(int step, String label) {
    return 'Stap $step van 3: $label';
  }

  @override
  String systemHealthAnalyzedWindow(String start, String end) {
    return 'Geanalyseerd $start → $end';
  }

  @override
  String get systemHealthChooseModelTitle => 'Model kiezen';

  @override
  String get systemHealthCopiedToast =>
      'Rapport gekopieerd. Bekende patronen van persoonlijke gegevens zijn weggelaten.';

  @override
  String get systemHealthCopyButton => 'Rapport kopiëren';

  @override
  String get systemHealthCustomFromLabel => 'Van';

  @override
  String get systemHealthCustomToLabel => 'Tot';

  @override
  String get systemHealthDescription =>
      'Doorzoekt de logbestanden op dit apparaat op fouten, waarschuwingen en trage query\'s, laat bekende patronen van persoonlijke gegevens weg en schrijft een kort rapport dat je in een codeerassistent kunt plakken.';

  @override
  String get systemHealthDomainsDescription =>
      'De domeinen die hier aanstaan worden geanalyseerd, dezelfde instelling die bepaalt wat er wordt gelogd. Trage query\'s worden meegenomen als het loggen daarvan aanstaat.';

  @override
  String get systemHealthDomainsTitle => 'Logdomeinen';

  @override
  String get systemHealthFailedTitle => 'Analyse mislukt';

  @override
  String systemHealthGeneratedAt(String time) {
    return 'Gemaakt $time';
  }

  @override
  String get systemHealthHideDigest => 'Samenvatting verbergen';

  @override
  String get systemHealthModelDescription =>
      'Schrijft de bevindingen op basis van de geanonimiseerde samenvatting. Stelt het denkmodel van je standaardprofiel voor.';

  @override
  String get systemHealthModelNone => 'Alleen samenvatting, geen model';

  @override
  String get systemHealthModelNoneDescription =>
      'Stel een standaard inferentieprofiel in of voeg een agentisch tekstmodel toe om bevindingen te krijgen.';

  @override
  String get systemHealthModelTitle => 'Model';

  @override
  String get systemHealthPresetCustom => 'Aangepast';

  @override
  String get systemHealthPresetLast14Days => '14 dagen';

  @override
  String get systemHealthPresetLast24Hours => '24 u';

  @override
  String get systemHealthPresetLast7Days => '7 dagen';

  @override
  String get systemHealthPreviousReportsDescription =>
      'Elk rapport blijft op dit apparaat bewaard. Tik op een rapport om het opnieuw te tonen.';

  @override
  String get systemHealthPreviousReportsTitle => 'Eerdere rapporten';

  @override
  String get systemHealthRangeTitle => 'Periode';

  @override
  String get systemHealthReportTitle => 'Rapport';

  @override
  String get systemHealthRunButton => 'Analyse starten';

  @override
  String systemHealthSavedTo(String path) {
    return 'Opgeslagen in $path';
  }

  @override
  String get systemHealthShowDigest => 'Samenvatting tonen';

  @override
  String get taskActionBarAudioRecordingActive => 'Audio-opname in uitvoering';

  @override
  String get taskActionBarMoreActions => 'Meer acties';

  @override
  String get taskActionBarOpenRunningTimer => 'Lopende timer openen';

  @override
  String get taskActionBarStopTracking => 'Tijdregistratie stoppen';

  @override
  String get taskActionBarTrackTime => 'Tijd registreren';

  @override
  String get taskAgentAssignHint =>
      'Stelt stappen en samenvattingen op met ingebouwde AI.';

  @override
  String get taskAgentAttributionUnavailable =>
      'Naamsvermelding niet beschikbaar';

  @override
  String get taskAgentAutomaticUpdatesLabel => 'Automatische updates';

  @override
  String get taskAgentAutomaticUpdatesNeedsSetup =>
      'Kies een AI-configuratie voordat u automatisch updates aan zet.';

  @override
  String get taskAgentCancelTimerTooltip =>
      'Annuleren in afwachting van automatische update';

  @override
  String get taskAgentChangeSetupTooltip => 'AI-instelling wijzigen';

  @override
  String get taskAgentChooseModel => 'Kies een denkmodel';

  @override
  String get taskAgentChooseProfile => 'Kies een inferentieprofiel';

  @override
  String taskAgentCountdownTooltip(String countdown) {
    return 'Volgende auto-run in $countdown';
  }

  @override
  String get taskAgentCreateChipLabel => 'Agent toewijzen';

  @override
  String taskAgentCreateError(String error) {
    return 'Aanmaken van agent mislukt: $error';
  }

  @override
  String get taskAgentCurrentSetupHeader => 'Huidige setup';

  @override
  String get taskAgentCurrentSetupLabel => 'Huidige setup';

  @override
  String get taskAgentDirectModelOverride => 'Direct model override';

  @override
  String get taskAgentDisableConfirmAction => 'Uitzetten';

  @override
  String get taskAgentDisableConfirmBody =>
      'Het huidige rapport blijft zichtbaar, maar deze agent kan niet draaien totdat u een setup hebt gekozen.';

  @override
  String get taskAgentDisableConfirmTitle => 'Al uitschakelen voor deze agent?';

  @override
  String get taskAgentInferenceProfileLabel => 'Inferentieprofiel';

  @override
  String get taskAgentModelPickerTitle => 'Kies denkmodel';

  @override
  String taskAgentNextUpdateIn(String countdown) {
    return 'Volgende update in $countdown';
  }

  @override
  String taskAgentNextUpdateInShort(String countdown) {
    return 'over $countdown';
  }

  @override
  String get taskAgentNoAiSetup => 'Geen AI-opstelling';

  @override
  String get taskAgentNoAiSetupDescription =>
      'Pauzeert agent gevolgtrekking totdat u een profiel of model kiest.';

  @override
  String get taskAgentNoModelsAvailable =>
      'Geen compatibele denkmodellen beschikbaar';

  @override
  String get taskAgentNoProfilesAvailable =>
      'Geen profielen beschikbaar op dit apparaat';

  @override
  String get taskAgentNoProfileSelected => 'Geen AI-opstelling';

  @override
  String get taskAgentNoProfileSelectedDescription =>
      'Kies een opgeslagen setup of denkmodel voordat dit middel kan draaien.';

  @override
  String taskAgentProfileChangedToast(String profile) {
    return 'Gebruik $profile voor elke toekomstige agent update totdat je het verandert.';
  }

  @override
  String get taskAgentProfileDefaultBadge => 'Profielstandaard';

  @override
  String get taskAgentReportOutdatedTitle => 'Deze samenvatting is verouderd';

  @override
  String get taskAgentReportUpToDate => 'Samenvatting is bijgewerkt';

  @override
  String get taskAgentRouteVia => 'via';

  @override
  String get taskAgentRunNowTooltip => 'Nu uitvoeren';

  @override
  String get taskAgentSavingSetup =>
      'Instellingen voor opslaan van het bestand';

  @override
  String taskAgentSetupAndReportSemantics(String identity) {
    return 'Dit rapport en huidige installatiegebruik $identity. Activeer om de setup te wijzigen.';
  }

  @override
  String get taskAgentSetupBroken =>
      'Geselecteerde AI-instellingen zijn niet beschikbaar';

  @override
  String taskAgentSetupChangedToast(String model) {
    return 'Gebruik $model voor elke toekomstige agent update totdat je het verandert.';
  }

  @override
  String get taskAgentSetupChoiceHelp =>
      'Kies een profiel voor zijn standaards, of overschrijf alleen het denkmodel.';

  @override
  String get taskAgentSetupOriginCategory =>
      'Gekopiëerd van de categorie standaard wanneer dit programma is aangemaakt';

  @override
  String get taskAgentSetupOriginDisabled => 'Uitgeschakeld';

  @override
  String get taskAgentSetupOriginLegacy => 'Legacy setup';

  @override
  String get taskAgentSetupOriginTemplate => 'Gekopiëerd van het sjabloon';

  @override
  String get taskAgentSetupOriginUser => 'Je koos dit voor deze agent.';

  @override
  String get taskAgentSetupPersistenceDescription =>
      'Wijzigingen zijn van toepassing op elke toekomstige update totdat u ze wijzigt.';

  @override
  String taskAgentSetupSemantics(String identity) {
    return 'Huidige instellingen: $identity. Activeer om de setup te wijzigen.';
  }

  @override
  String get taskAgentSetupTitle => 'Agent setup';

  @override
  String get taskAgentSkipScheduledUpdate => 'Eén keer overslaan';

  @override
  String get taskAgentStatusOutOfDate => 'Verouderd';

  @override
  String get taskAgentStatusUpToDate => 'Actueel';

  @override
  String get taskAgentThinkingModelLabel => 'Denkmodel';

  @override
  String get taskAgentThisReportHeader => 'Dit verslag';

  @override
  String get taskAgentTurnOffSetup => 'Zet AI uit voor deze agent.';

  @override
  String get taskAgentUpdateNow => 'Nu bijwerken';

  @override
  String get taskAgentUpdatesOnChange => 'Werkt bij na wijzigingen';

  @override
  String get taskAgentUseCategoryDefault => 'Standaard categorie kopiëren';

  @override
  String get taskAgentUseCategoryDefaultDescription =>
      'Kopieert de categorie . Huidige setup. Latere categorie wijzigingen zal dit agent niet beïnvloeden.';

  @override
  String get taskAgentUseProfileDefault => 'Standaardprofiel gebruiken';

  @override
  String taskBlockedByChipLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Geblokkeerd door $count taken',
      one: 'Geblokkeerd door 1 taak',
    );
    return '$_temp0';
  }

  @override
  String taskBlockedByChipTooltip(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tik om $count blokkades te zien',
      one: 'Geblokkeerd door $title',
    );
    return '$_temp0';
  }

  @override
  String get taskBlockedByUnresolvedLabel =>
      'Blokkade nog niet gesynchroniseerd';

  @override
  String get taskBlockedInCycleChipLabel => 'Geblokkeerd in een cyclus';

  @override
  String get taskBlockedInCycleTooltip =>
      'Deze taak maakt deel uit van een blokkeringscyclus: via de taken die hem blokkeren wacht hij op zichzelf. Sluit een taak in de cyclus af of verwijder een van de koppelingen om hem te doorbreken.';

  @override
  String taskBlockedReason(String title) {
    return 'Geblokkeerd door: $title';
  }

  @override
  String get taskBlockerPickerTitle => 'Wat blokkeert dit?';

  @override
  String get taskCategoryAllLabel => 'alle';

  @override
  String get taskCategoryLabel => 'Categorie:';

  @override
  String get taskCategoryUnassignedLabel => 'niet toegewezen';

  @override
  String get taskDetailLoadFailed => 'Deze taak kon niet worden geladen';

  @override
  String get taskDetailNotFound => 'Deze taak bestaat niet meer';

  @override
  String get taskDetailRetry => 'Opnieuw proberen';

  @override
  String get taskDocumentsAddAction => 'Een document schrijven';

  @override
  String get taskDocumentsAddActionHint =>
      'Zeg in de chat wat je nodig hebt, of schrijf het zelf.';

  @override
  String get taskDocumentsClose => 'Document sluiten';

  @override
  String get taskDocumentsCopied => 'Markdown gekopieerd';

  @override
  String get taskDocumentsCopy => 'Kopiëren als Markdown';

  @override
  String get taskDocumentsCopyText => 'Tekst kopiëren';

  @override
  String get taskDocumentsCurrent => 'Huidig';

  @override
  String get taskDocumentsDeleteMessage =>
      'Het document en al zijn versies worden op al je apparaten uit deze taak verwijderd.';

  @override
  String get taskDocumentsDeleteTitle => 'Dit document verwijderen?';

  @override
  String get taskDocumentsEdit => 'Document bewerken';

  @override
  String get taskDocumentsEditAction => 'Bewerken';

  @override
  String get taskDocumentsEmpty =>
      'Notities, specificaties, brieven: schrijf ze zelf of laat ze schrijven.';

  @override
  String get taskDocumentsGone => 'Dit document is verwijderd.';

  @override
  String get taskDocumentsHistory => 'Versies';

  @override
  String get taskDocumentsModelUnknown => 'een model dat niet is vastgelegd';

  @override
  String get taskDocumentsMore => 'Meer';

  @override
  String get taskDocumentsNew => 'Nieuw document';

  @override
  String get taskDocumentsNoText => 'Nog geen tekst';

  @override
  String get taskDocumentsRestored => 'Versie hersteld';

  @override
  String get taskDocumentsRestoredByYou => 'Door jou hersteld';

  @override
  String get taskDocumentsRestoreStale =>
      'Er is intussen een nieuwere versie. Bekijk die en herstel daarna opnieuw.';

  @override
  String get taskDocumentsStale =>
      'Dit document is gewijzigd terwijl je het bewerkte. Sla opnieuw op om je tekst te behouden; de andere versie blijft bij Versies.';

  @override
  String get taskDocumentsTextHint => 'Begin met schrijven';

  @override
  String get taskDocumentsTextLabel => 'Tekst';

  @override
  String get taskDocumentsTextUnavailable =>
      'De tekst is nog niet beschikbaar op dit apparaat';

  @override
  String get taskDocumentsTitle => 'Documenten';

  @override
  String get taskDocumentsTitleLabel => 'Titel';

  @override
  String get taskDocumentsUntitled => 'Zonder titel';

  @override
  String taskDocumentsVersion(int number) {
    return 'v$number';
  }

  @override
  String get taskDocumentsWrittenByAgent => 'Door de agent geschreven';

  @override
  String taskDocumentsWrittenByModel(String model) {
    return 'Geschreven door $model';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModel(
    String model,
    String changer,
  ) {
    return 'Geschreven door $model, gewijzigd door $changer';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModelAndYou(
    String model,
    String changer,
  ) {
    return 'Geschreven door $model, gewijzigd door $changer en jou';
  }

  @override
  String taskDocumentsWrittenByModelEditedByYou(String model) {
    return 'Geschreven door $model, door jou bewerkt';
  }

  @override
  String get taskDocumentsWrittenByYou => 'Door jou geschreven';

  @override
  String taskDocumentsWrittenByYouChangedByModel(String model) {
    return 'Door jou geschreven, gewijzigd door $model';
  }

  @override
  String get taskDueDateLabel => 'Vervaldatum';

  @override
  String taskDueDateWithDate(String date) {
    return 'Verloopdatum: $date';
  }

  @override
  String taskDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '1 dag',
    );
    return 'Vervallen $_temp0';
  }

  @override
  String get taskDueToday => 'Vandaag op de vervaldag';

  @override
  String get taskDueTomorrow => 'Morgen';

  @override
  String get taskDueYesterday => 'Gisteren op de vervaldag';

  @override
  String get taskEditTitleLabel => 'Taaktitel bewerken';

  @override
  String get taskEstimateLabel => 'Raming:';

  @override
  String get taskEstimateModalTitle => 'Raming';

  @override
  String taskEstimateProgressLabel(String tracked, String estimate) {
    return '$tracked van $estimate';
  }

  @override
  String get taskEstimateQuickPickHint => 'Tik om op te slaan en te sluiten';

  @override
  String taskEstimateQuickPickSemanticsLabel(String duration) {
    return 'Schatting instellen op $duration';
  }

  @override
  String taskEstimateTooltip(String tracked, String estimate) {
    return 'Gespoorde tijd: $tracked van $estimate geraamd';
  }

  @override
  String get taskFirstRunAddChecklist => 'Een checklist toevoegen';

  @override
  String get taskFirstRunAddChecklistHint =>
      'Voegt een lijst met afvinkbare stappen toe.';

  @override
  String get taskFirstRunAssignAgent => 'Een agent toewijzen';

  @override
  String get taskFirstRunRecordAudio => 'Een spraaknotitie opnemen';

  @override
  String get taskFirstRunRecordAudioHint =>
      'Opent de recorder zonder de opname te starten.';

  @override
  String get taskFirstRunWriteNote => 'Een notitie schrijven';

  @override
  String get taskFirstRunWriteNoteHint =>
      'Voegt een gekoppelde notitie toe voor details en gedachten.';

  @override
  String get taskGoalsPickerTitle => 'Doelen waar deze taak voor is';

  @override
  String get taskGoalsSaveFailed =>
      'De doelen van deze taak konden niet worden bijgewerkt.';

  @override
  String get taskHistoryTitle => 'Geschiedenis';

  @override
  String taskLabelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count labels',
      one: '1 label',
    );
    return '$_temp0';
  }

  @override
  String taskLabelsMoreCount(int count) {
    return '+$count';
  }

  @override
  String get taskLabelsShowFewer => 'Minder tonen';

  @override
  String get taskLanguageArabic => 'Arabisch';

  @override
  String get taskLanguageBengali => 'Bengaals';

  @override
  String get taskLanguageBulgarian => 'Bulgaars';

  @override
  String get taskLanguageCatalan => 'Catalaans';

  @override
  String get taskLanguageChinese => 'Chinees';

  @override
  String get taskLanguageCroatian => 'Kroatisch';

  @override
  String get taskLanguageCzech => 'Tsjechisch';

  @override
  String get taskLanguageDanish => 'Deens';

  @override
  String get taskLanguageDutch => 'Nederlands';

  @override
  String get taskLanguageEnglish => 'Engels';

  @override
  String get taskLanguageEstonian => 'Ests';

  @override
  String get taskLanguageFinnish => 'Fins';

  @override
  String get taskLanguageFrench => 'Frans';

  @override
  String get taskLanguageGerman => 'Duits';

  @override
  String get taskLanguageGreek => 'Grieks';

  @override
  String get taskLanguageHebrew => 'Hebreeuws';

  @override
  String get taskLanguageHindi => 'Hindi';

  @override
  String get taskLanguageHungarian => 'Hongaars';

  @override
  String get taskLanguageIgbo => 'Igbo';

  @override
  String get taskLanguageIndonesian => 'Indonesisch';

  @override
  String get taskLanguageItalian => 'Italiaans';

  @override
  String get taskLanguageJapanese => 'Japans';

  @override
  String get taskLanguageKorean => 'Koreaans';

  @override
  String get taskLanguageLabel => 'Taal';

  @override
  String get taskLanguageLatvian => 'Lets';

  @override
  String get taskLanguageLithuanian => 'Litouws';

  @override
  String get taskLanguageNigerianPidgin => 'Nigeriaanse Pidgin';

  @override
  String get taskLanguageNorwegian => 'Noors';

  @override
  String get taskLanguagePolish => 'Pools';

  @override
  String get taskLanguagePortuguese => 'Portugees';

  @override
  String get taskLanguageRomanian => 'Roemeens';

  @override
  String get taskLanguageRussian => 'Russisch';

  @override
  String get taskLanguageSelectedLabel => 'Geselecteerd';

  @override
  String get taskLanguageSerbian => 'Servisch';

  @override
  String get taskLanguageSetAction => 'Taal instellen';

  @override
  String get taskLanguageSlovak => 'Slowaaks';

  @override
  String get taskLanguageSlovenian => 'Sloveens';

  @override
  String get taskLanguageSpanish => 'Spaans';

  @override
  String get taskLanguageSwahili => 'Swahili';

  @override
  String get taskLanguageSwedish => 'Zweeds';

  @override
  String get taskLanguageThai => 'Thais';

  @override
  String get taskLanguageTurkish => 'Turks';

  @override
  String get taskLanguageTwi => 'Twi';

  @override
  String get taskLanguageUkrainian => 'Oekraïens';

  @override
  String get taskLanguageVietnamese => 'Vietnamees';

  @override
  String get taskLanguageYoruba => 'Yoruba';

  @override
  String get taskMetaAiSpendLabel => 'AI-uitgaven';

  @override
  String get taskMetaDetailsButton => 'Details';

  @override
  String get taskMetaDueDateLabel => 'Vervaldatum';

  @override
  String get taskMetaEstimateLabel => 'Schatting';

  @override
  String get taskMetaGoalsLabel => 'Doelen';

  @override
  String get taskMetaLabelsLabel => 'Labels';

  @override
  String get taskMetaPeopleLabel => 'Mensen';

  @override
  String get taskMetaPriorityLabel => 'Prioriteit';

  @override
  String get taskMetaSheetTitle => 'Taakdetails';

  @override
  String get taskMetaValueNotSet => 'Niet ingesteld';

  @override
  String get taskNoDueDateLabel => 'Geen vervaldatum';

  @override
  String get taskNoEstimateLabel => 'Geen schatting';

  @override
  String taskOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen te laat',
      one: '1 dag te laat',
    );
    return '$_temp0';
  }

  @override
  String taskPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensen',
      one: '1 persoon',
    );
    return '$_temp0';
  }

  @override
  String get taskPeoplePickerTitle => 'Mensen bij deze taak';

  @override
  String get taskPeopleSaveFailed =>
      'Kon de mensen bij deze taak niet bijwerken.';

  @override
  String get taskPreviewNoSummary => 'Nog geen samenvatting.';

  @override
  String get taskPreviewOpenTask => 'Taak openen';

  @override
  String get taskPriorityHigh => 'Hoog';

  @override
  String get taskPriorityLow => 'Laag';

  @override
  String get taskPriorityMedium => 'Middel';

  @override
  String taskPriorityTooltip(String priority) {
    return 'Prioriteit: $priority';
  }

  @override
  String get taskPriorityUrgent => 'Dringend';

  @override
  String get tasksAddLabelButton => 'Label toevoegen';

  @override
  String get tasksAgentFilterAll => 'Alles';

  @override
  String get tasksAgentFilterHasAgent => 'Heeft agent';

  @override
  String get tasksAgentFilterNoAgent => 'Geen agent';

  @override
  String get tasksAgentFilterTitle => 'Agent';

  @override
  String tasksCompactFilterCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filters',
      one: '$count filter',
    );
    return '$_temp0';
  }

  @override
  String get tasksDueViewDueToday => 'Vervalt vandaag';

  @override
  String get tasksDueViewOverdue => 'Te laat';

  @override
  String get tasksDueViewsSemantics => 'Weergaven op vervaldatum';

  @override
  String get tasksEmptyClearFilters => 'Filters wissen';

  @override
  String get tasksEmptyClearSearch => 'Zoekopdracht wissen';

  @override
  String get tasksEmptyFilterMiss => 'Geen taken passen bij deze filters';

  @override
  String get tasksEmptyNoOpenTasks => 'Geen open taken';

  @override
  String tasksEmptySearchMiss(String query) {
    return 'Niets komt overeen met ‘$query’';
  }

  @override
  String get taskSetCategoryLabel => 'Categorie instellen';

  @override
  String get taskSetDueDateLabel => 'Vervaldatum instellen';

  @override
  String get taskSetEstimateLabel => 'Schatting toevoegen';

  @override
  String get tasksFilterApplyTitle => 'Filter toepassen';

  @override
  String get tasksFilterClearAll => 'Alles wissen';

  @override
  String get tasksFilterIgnoredBySearch => 'Zoeken negeert dit filter';

  @override
  String get tasksFilterTitle => 'Taken filteren';

  @override
  String get taskShowcaseAudio => 'Audio';

  @override
  String taskShowcaseCompletedCount(int completed, int total) {
    return '$completed \' $total klaar';
  }

  @override
  String taskShowcaseDueDate(String date) {
    return 'Verloopdatum: $date';
  }

  @override
  String get taskShowcaseJumpToSection => 'Naar sectie springen';

  @override
  String get taskShowcaseLinked => 'Gekoppeld';

  @override
  String get taskShowcaseNoResults =>
      'Geen taken die overeenkomen met uw zoekopdracht.';

  @override
  String get taskShowcaseReadMore => 'Lees meer';

  @override
  String taskShowcaseRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opnames',
      one: '1 opname',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken',
      one: '1 taak',
    );
    return '$_temp0';
  }

  @override
  String get taskShowcaseTaskDescription => 'Taakbeschrijving';

  @override
  String get taskShowcaseTimeTracker => 'Tijdvolger';

  @override
  String get taskShowcaseTodo => 'Taken';

  @override
  String get taskShowcaseTodos => 'Taken';

  @override
  String get tasksLabelFilterAll => 'Alles';

  @override
  String get tasksLabelFilterTitle => 'Label';

  @override
  String get tasksLabelFilterUnlabeled => 'Niet-gelabeld';

  @override
  String get tasksLabelsDialogClose => 'Sluiten';

  @override
  String get tasksLabelsSheetApply => 'Toepassen';

  @override
  String get tasksLabelsSheetSearchHint => 'Zoeken naar labels...';

  @override
  String get tasksLabelsUpdateFailed => 'Bijwerken van labels is mislukt';

  @override
  String get tasksListCompactModeTooltip => 'Compacte lijst';

  @override
  String get tasksListExpandedModeTooltip => 'Gedetailleerde lijst';

  @override
  String get tasksListLoadFailed => 'Je taken konden niet worden geladen';

  @override
  String get tasksListRetry => 'Opnieuw proberen';

  @override
  String get tasksPriorityFilterAll => 'Alles';

  @override
  String get tasksPriorityFilterTitle => 'Prioriteit';

  @override
  String get tasksPriorityP0Description => 'Dringend (ASAP)';

  @override
  String get tasksPriorityP1Description => 'Hoog (binnenkort)';

  @override
  String get tasksPriorityP2Description => 'Middel (Standaard)';

  @override
  String get tasksPriorityP3Description => 'Laag (ooit)';

  @override
  String get tasksPriorityPickerTitle => 'Selecteer prioriteit';

  @override
  String get tasksQuickFilterUnassignedLabel => 'Niet toegewezen';

  @override
  String get tasksSavedFilterDeleteConfirmTooltip =>
      'Tik opnieuw om te verwijderen';

  @override
  String get tasksSavedFilterDeleteTooltip => 'Opgeslagen filter verwijderen';

  @override
  String get tasksSavedFilterDragHandleSemantics => 'Sleep om te herschikken';

  @override
  String get tasksSavedFilterDueTodayMarker =>
      'Bevat taken die vandaag vervallen';

  @override
  String get tasksSavedFilterOverdueMarker => 'Bevat te late taken';

  @override
  String get tasksSavedFilterRenameSemantics => 'Opgeslagen filter hernoemen';

  @override
  String get tasksSavedFiltersAllShort => 'Alles';

  @override
  String get tasksSavedFiltersAllTasks => 'Alle taken';

  @override
  String get tasksSavedFiltersCustom => 'Aangepast';

  @override
  String get tasksSavedFiltersDeleteConfirmAction => 'Verwijderen';

  @override
  String tasksSavedFiltersDeleteConfirmMessage(String name) {
    return 'Het opgeslagen filter verwijderen${name}Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String tasksSavedFiltersDeleteConfirmNamed(String name) {
    return 'Verwijderen bevestigen $name';
  }

  @override
  String tasksSavedFiltersDeleteNamed(String name) {
    return 'Verwijderen $name';
  }

  @override
  String get tasksSavedFiltersDone => 'Klaar';

  @override
  String get tasksSavedFiltersEdit => 'Bewerken';

  @override
  String get tasksSavedFiltersFilterNameLabel => 'Filternaam';

  @override
  String get tasksSavedFiltersGroupSemantics => 'Taakfilters';

  @override
  String get tasksSavedFiltersManageTooltip => 'Taakfilters beheren';

  @override
  String tasksSavedFiltersPinNamed(String name) {
    return '$name vastzetten';
  }

  @override
  String get tasksSavedFiltersPinnedOnly => 'Alleen vastgezet';

  @override
  String get tasksSavedFiltersPinnedOnlyEmpty =>
      'Nog geen vastgezette filters. Zet „Alleen vastgezet” uit en zet de filters vast die je in beeld wilt houden.';

  @override
  String get tasksSavedFiltersRailButton => 'Weergaven';

  @override
  String tasksSavedFiltersRenameNamed(String name) {
    return 'Hernoemen $name';
  }

  @override
  String get tasksSavedFiltersReorderHelper =>
      'Sleep om de volgorde in te stellen. De eerste vijf filters verschijnen in de zijbalk.';

  @override
  String get tasksSavedFiltersReorderHelperPinned =>
      'Sleep om de volgorde in te stellen. Vastgezette filters verschijnen in de zijbalk.';

  @override
  String get tasksSavedFiltersSaveAsNewButtonLabel => 'Opslaan als nieuw...';

  @override
  String get tasksSavedFiltersSaveAsNewDescription =>
      'Houd het bestaande filter ongewijzigd en maak een aparte filter aan.';

  @override
  String get tasksSavedFiltersSaveAsNewTitle => 'Opslaan als nieuw filter';

  @override
  String get tasksSavedFiltersSaveButtonLabel => 'Filter opslaan...';

  @override
  String get tasksSavedFiltersSaveChoiceIntro =>
      'Kies of het opgeslagen filter moet worden bijgewerkt of een aparte filter moet worden aangemaakt.';

  @override
  String get tasksSavedFiltersSaveChoiceTitle => 'Filter opslaan';

  @override
  String get tasksSavedFiltersSaveError =>
      'Kon dit filter niet opslaan. Probeer het opnieuw.';

  @override
  String get tasksSavedFiltersSavePageHelper =>
      'Geef dit filter een korte naam. U kunt het later herschikken in taakfilters.';

  @override
  String get tasksSavedFiltersSavePopupCancel => 'Annuleren';

  @override
  String get tasksSavedFiltersSavePopupHint =>
      'b.v. geblokkeerd of in de wachtstand';

  @override
  String get tasksSavedFiltersSavePopupSave => 'Opslaan';

  @override
  String get tasksSavedFiltersSavePopupTitle => 'Geef dit filter een naam';

  @override
  String get tasksSavedFiltersSheetTitle => 'Taakfilters';

  @override
  String get tasksSavedFiltersShowLess => 'Minder tonen';

  @override
  String tasksSavedFiltersShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meer opgeslagen filters',
      one: '1 meer opgeslagen filter',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken',
      one: '1 taak',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersUnpinNamed(String name) {
    return '$name losmaken';
  }

  @override
  String get tasksSavedFiltersUpdateButtonLabel => 'Filter bijwerken';

  @override
  String get tasksSavedFiltersUpdateExistingDescription =>
      'Vervang de opgeslagen criteria door de huidige filterconfiguratie.';

  @override
  String get tasksSavedFiltersUpdateExistingTitle =>
      'Bestaande filter bijwerken';

  @override
  String get tasksSavedFilterToastDeleted => 'Filter verwijderd';

  @override
  String tasksSavedFilterToastSaved(String name) {
    return 'Opgeslagen \'$name\'';
  }

  @override
  String tasksSavedFilterToastUpdated(String name) {
    return 'Bijgewerkt \'$name\'';
  }

  @override
  String get tasksSearchNoLinkedTasks =>
      'Geen gekoppelde taken gevonden voor deze pull request.';

  @override
  String get tasksSearchResultsSection => 'Resultaten';

  @override
  String get tasksShowCreationDate => 'Aanmaakdatum op kaarten tonen';

  @override
  String get tasksShowDueDate => 'Vervallen datum op kaarten tonen';

  @override
  String get tasksSortByCreationDate => 'Aangemaakt';

  @override
  String get tasksSortByDueDate => 'Deadline';

  @override
  String get tasksSortByLabel => 'Sorteren op';

  @override
  String get tasksSortByPriority => 'Prioriteit';

  @override
  String get taskStatusAll => 'Alles';

  @override
  String get taskStatusBlocked => 'Geblokkeerd';

  @override
  String get taskStatusDone => 'Klaar';

  @override
  String get taskStatusGroomed => 'Verfijnd';

  @override
  String get taskStatusInProgress => 'In behandeling';

  @override
  String get taskStatusLabel => 'Status:';

  @override
  String get taskStatusOnHold => 'In de wacht';

  @override
  String get taskStatusOpen => 'Open';

  @override
  String get taskStatusRejected => 'Afgewezen';

  @override
  String get taskTitleEmpty => 'Geen titel';

  @override
  String get taskTitlePrompt => 'Geef deze taak een naam';

  @override
  String get taskUntitled => '(zonder titel)';

  @override
  String get thinkingDisclosureCopied => 'Redeneren gekopieerd';

  @override
  String get thinkingDisclosureCopy => 'Beredenering kopiëren';

  @override
  String get thinkingDisclosureHide => 'Beredenering verbergen';

  @override
  String get thinkingDisclosureShow => 'Rationationeren tonen';

  @override
  String get thinkingDisclosureStateCollapsed => 'ingestort';

  @override
  String get thinkingDisclosureStateExpanded => 'uitgebreid';

  @override
  String get timeEntryItemEnd => 'Einde';

  @override
  String get timeEntryItemRunning => 'Uitvoeren';

  @override
  String get timeEntryItemStart => 'Begin';

  @override
  String get timelineDayToday => 'Vandaag';

  @override
  String get timelineDayYesterday => 'Gisteren';

  @override
  String get timelineLoadOlder => 'Oudere laden';

  @override
  String get timelineRetryTranscription => 'Opnieuw proberen';

  @override
  String get timelineShowLess => 'Minder tonen';

  @override
  String get timelineShowMore => 'Meer tonen';

  @override
  String get timelineTranscribing => 'Transcriberen…';

  @override
  String get timelineTranscriptionFailed => 'Transcriptie mislukt';

  @override
  String get timelineTranscriptMissing => 'Niet getranscribeerd';

  @override
  String timeTunnelAddToEvent(String title) {
    return 'Toevoegen aan $title';
  }

  @override
  String timeTunnelAfter(String memory) {
    return 'Daarna: $memory';
  }

  @override
  String get timeTunnelAllMonths => 'Alle maanden';

  @override
  String get timeTunnelAllOfDay => 'Alles van die dag';

  @override
  String timeTunnelAround(String title) {
    return 'Rond $title';
  }

  @override
  String get timeTunnelBackToToday => 'Terug naar vandaag';

  @override
  String timeTunnelBefore(String memory) {
    return 'Daarvoor: $memory';
  }

  @override
  String get timeTunnelBegins => 'Waar het begint';

  @override
  String get timeTunnelBiographer => 'Biograaf';

  @override
  String get timeTunnelBiographerBusy => 'Een moment…';

  @override
  String get timeTunnelBiographerChanged =>
      'Er is intussen iets veranderd. Probeer het opnieuw.';

  @override
  String get timeTunnelBiographerEmpty => 'Wat moet er anders?';

  @override
  String get timeTunnelBiographerHint => 'Zeg het in je eigen woorden';

  @override
  String get timeTunnelBiographerNoModel =>
      'Er is nog geen AI-model om te gebruiken. Kies een standaardprofiel in de instellingen, of schrijf het zelf.';

  @override
  String get timeTunnelBiographerReady => 'Zo zou het kunnen klinken.';

  @override
  String get timeTunnelBiographerShorter => 'Maak het korter';

  @override
  String timeTunnelBiographerTitle(String month) {
    return 'Over $month';
  }

  @override
  String get timeTunnelBiographerWriteNow => 'Schrijf het nu';

  @override
  String timeTunnelChapter(String month) {
    return 'Jouw $month';
  }

  @override
  String timeTunnelChapterChangedSince(String date) {
    return 'Bevestigd op $date, sindsdien gewijzigd';
  }

  @override
  String get timeTunnelChapterConfirm => 'Bevestigen';

  @override
  String timeTunnelChapterConfirmedOn(String date) {
    return 'Bevestigd op $date';
  }

  @override
  String get timeTunnelChapterDeleteMessage =>
      'De tekst en eerdere versies worden op elk apparaat verwijderd. Je notities en het gesprek blijven.';

  @override
  String get timeTunnelChapterDeleteTitle => 'Deze tekst verwijderen?';

  @override
  String get timeTunnelChapterEdit => 'Tekst bewerken';

  @override
  String get timeTunnelChapterGoOn => 'Verder praten';

  @override
  String timeTunnelChapterOffer(String month) {
    return 'Hoe was $month voor jou? Vertel het me, dan help ik je het in een paar zinnen te zeggen.';
  }

  @override
  String get timeTunnelChapterTalk => 'Erover praten';

  @override
  String get timeTunnelChooseQuote => 'Fragment kiezen';

  @override
  String get timeTunnelChooseQuoteHint =>
      'Tik op de woorden die je opnieuw wilt horen.';

  @override
  String timeTunnelChooseSpan(String shown) {
    return '$shown, kies waar je doorheen vliegt';
  }

  @override
  String get timeTunnelEmpty =>
      'Dit jaar is nog open, donkere ruimte. Gebeurtenissen die je vastlegt, tijd die je aan een project besteedt en check-ins met mensen laten het oplichten.';

  @override
  String get timeTunnelEventAround => 'Alles eromheen';

  @override
  String get timeTunnelEverything => 'Alles';

  @override
  String timeTunnelFirstEntry(String date) {
    return 'Eerste item, $date';
  }

  @override
  String get timeTunnelFlight => 'Vlucht';

  @override
  String get timeTunnelFlyThrough => 'Vlieg door';

  @override
  String timeTunnelFlyThroughMonth(String month) {
    return 'Vlieg door $month';
  }

  @override
  String timeTunnelGoalAverage(String goal, String value) {
    return '$goal: gem. $value';
  }

  @override
  String timeTunnelGoalPerDay(String goal, String value) {
    return '$goal: gem. $value per dag';
  }

  @override
  String timeTunnelGoalPerWeek(String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keer die week',
      one: 'één keer die week',
    );
    return '$goal: $_temp0';
  }

  @override
  String get timeTunnelGoTo => 'Ga naar';

  @override
  String timeTunnelGoToYear(String year) {
    return 'Ga naar $year';
  }

  @override
  String get timeTunnelKeepQuiet => 'Laten rusten';

  @override
  String timeTunnelLightHint(String goal) {
    return '$goal: warmer in de goede weken';
  }

  @override
  String get timeTunnelLightTitle => 'Wat het jaar verlicht';

  @override
  String get timeTunnelLoadError =>
      'Het jaar kon op dit apparaat niet worden gelezen.';

  @override
  String get timeTunnelMakeEvent => 'Maak er een gebeurtenis van';

  @override
  String get timeTunnelMattered => 'Dit deed ertoe';

  @override
  String timeTunnelMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count herinneringen',
      one: 'Eén herinnering',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelMonthBannerCta => 'Terugkijken';

  @override
  String timeTunnelMonthBannerHeadline(String month) {
    return 'Je $month staat klaar.';
  }

  @override
  String timeTunnelMonthBannerSemanticLabel(String month) {
    return 'Banner over je $month';
  }

  @override
  String get timeTunnelMonthEmpty => 'Geen herinneringen';

  @override
  String get timeTunnelMonthNoteFailed =>
      'De notitie kon niet worden opgeslagen. Je woorden staan er nog.';

  @override
  String timeTunnelMonthNoteHint(String month) {
    return 'Hoe was $month?';
  }

  @override
  String get timeTunnelMonthNotes => 'Je notities';

  @override
  String get timeTunnelMonthOthers => 'Ook deze maand';

  @override
  String get timeTunnelMonths => 'Maanden';

  @override
  String get timeTunnelMonthTime => 'Waar de tijd naartoe ging';

  @override
  String get timeTunnelNewerMemory => 'Nieuwere herinnering';

  @override
  String get timeTunnelNextMemory => 'Volgende herinnering';

  @override
  String get timeTunnelNothingTracked => 'Geen tijd bijgehouden';

  @override
  String get timeTunnelOlderMemory => 'Oudere herinnering';

  @override
  String get timeTunnelOpenCheckIn => 'Check-in openen';

  @override
  String get timeTunnelOpenDay => 'Dag openen';

  @override
  String get timeTunnelOpenEvent => 'Gebeurtenis openen';

  @override
  String get timeTunnelOpenPerson => 'Persoon openen';

  @override
  String get timeTunnelOpenProject => 'Project openen';

  @override
  String get timeTunnelOpenReport => 'Verslag openen';

  @override
  String get timeTunnelOurTime => 'Onze tijd';

  @override
  String get timeTunnelOwnWords => 'In je eigen woorden';

  @override
  String get timeTunnelPicturedPosts =>
      'Alleen berichten met foto’s of video’s';

  @override
  String get timeTunnelPlay => 'Mijn jaar afspelen';

  @override
  String get timeTunnelPlayRecording => 'Hele opname afspelen';

  @override
  String get timeTunnelQuieted => 'Rust nu: een lichtpunt tot je erop tikt.';

  @override
  String get timeTunnelQuietMemory => 'Rustende herinnering';

  @override
  String timeTunnelRailLabel(String year) {
    return 'Herinneringen van $year';
  }

  @override
  String get timeTunnelRemoveQuote => 'Citaat verwijderen';

  @override
  String get timeTunnelReport => 'Verslag';

  @override
  String get timeTunnelShowEverything => 'Toon alles';

  @override
  String get timeTunnelShowIn => 'Tonen in de tijdtunnel';

  @override
  String get timeTunnelShowPosts => 'Berichten van sociale media tonen';

  @override
  String get timeTunnelShowQuiet => 'Rustende herinneringen tonen';

  @override
  String get timeTunnelShowQuietHint => 'Tot je de tunnel verlaat';

  @override
  String get timeTunnelShowThatWeek => 'Toon die hele week';

  @override
  String get timeTunnelShowTime => 'Bijgehouden tijd tonen';

  @override
  String get timeTunnelShowTimeHint =>
      'De uren van elke week, bij de herinneringen';

  @override
  String timeTunnelStepsPerDay(String steps) {
    return 'Gem. $steps stappen per dag';
  }

  @override
  String timeTunnelSummaryProjectDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Project, $count dagen',
      one: 'Project, één dag',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryProjectWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Project, $count weken',
      one: 'Project, één week',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reis, $count dagen',
      one: 'Reis, één dag',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reis, $count weken',
      one: 'Reis, één week',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelThatWeek => 'Die week';

  @override
  String get timeTunnelThisWeek => 'Deze week';

  @override
  String get timeTunnelTick => 'Lichte tik';

  @override
  String get timeTunnelTickHint =>
      'Een korte tik bij elke herinnering die je passeert';

  @override
  String get timeTunnelTitle => 'Tijdtunnel';

  @override
  String get timeTunnelTogetherToday => 'Jullie twee, vandaag';

  @override
  String timeTunnelTracked(String time) {
    return '$time bijgehouden';
  }

  @override
  String get timeTunnelTrailAll => 'Alles';

  @override
  String get timeTunnelViewOptions => 'Weergaveopties';

  @override
  String timeTunnelWeeksBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weken terug',
      one: 'Eén week terug',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelWith(String name) {
    return 'Met $name';
  }

  @override
  String timeTunnelYearsBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jaar terug',
      one: 'Eén jaar terug',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelYourDay => 'Jouw dag';

  @override
  String tinyAsrModelSize(String size) {
    return '$size MB';
  }

  @override
  String get tinyAsrProviderDescription =>
      'Transcribeer spraak op dit apparaat zonder server. Download de talen die je spreekt en selecteer er vervolgens een in je inferentieprofiel.';

  @override
  String get tinyAsrSearchHint => 'Talen zoeken';

  @override
  String get transcriptCorrectionNotSaved =>
      'Je antwoord kon niet worden opgeslagen. Probeer het opnieuw.';

  @override
  String transcriptCorrectionSemantics(String heard, String term) {
    return '$heard, voorgestelde correctie: $term';
  }

  @override
  String get transcriptCorrectionsHint =>
      'Je woorden blijven zoals ze zijn tot je een correctie accepteert.';

  @override
  String get transcriptCorrectionsHintSummaryWaits =>
      'Je woorden blijven zoals ze zijn tot je een correctie accepteert. De samenvatting wacht op je antwoord.';

  @override
  String transcriptCorrectionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heb ik dit allemaal goed gehoord?',
      one: 'Heb ik dit goed gehoord?',
    );
    return '$_temp0';
  }

  @override
  String transcriptLanguageLabel(String language) {
    return 'Taal: $language';
  }

  @override
  String transcriptModelLabel(String provider, String model) {
    return 'Model: $provider, $model';
  }

  @override
  String ttsModelDownloadConfirm(String size) {
    return 'Downloaden ($size)';
  }

  @override
  String ttsModelDownloadMessage(String size) {
    return 'Voorlezen werkt op dit apparaat en vraagt eenmalig een download van het spraakmodel van $size. Wifi wordt aanbevolen.';
  }

  @override
  String get ttsModelDownloadTitle => 'Spraakmodel downloaden?';

  @override
  String unifiedGoalsArchivedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gearchiveerde doelen · $count',
      one: 'Gearchiveerd doel · 1',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsEmptyInvitation =>
      'Vertel je coach wat je dit jaar wilt. Het wordt een doel met één eerste stap.';

  @override
  String get unifiedGoalStatusAchieved => 'Doel bereikt';

  @override
  String get unifiedGoalStatusAtRisk => 'In gevaar';

  @override
  String get unifiedGoalStatusRecovering => 'Weer op tempo';

  @override
  String unifiedGoalSummaryAllOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Alle $count gewoontes liggen op koers – vandaag is er niets nodig.',
      one: 'Je gewoonte ligt op koers – vandaag is er niets nodig.',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalSummaryNoData =>
      'Nog niets vastgelegd. Registreer een gewoonte of voeg iets toe om bij te houden.';

  @override
  String unifiedGoalSummaryPartial(int onTrack, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$onTrack van $total gewoontes op koers',
      one: '$onTrack van 1 gewoonte op koers',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsUngroupedHabitsHeader => 'Zonder doel';

  @override
  String get unlinkButton => 'Ontkoppelen';

  @override
  String unlinkTaskConfirmNamed(String title) {
    return '„$title“ ontkoppelen? De taak zelf wordt niet verwijderd.';
  }

  @override
  String get unlinkTaskFailedMessage =>
      'Ontkoppelen van de taak is mislukt. Probeer het opnieuw.';

  @override
  String get unlinkTaskTitle => 'Taak loskoppelen';

  @override
  String get videoCannotPlay => 'Deze video kan niet worden afgespeeld.';

  @override
  String get videoExitFullScreen => 'Volledig scherm sluiten';

  @override
  String get videoFullScreen => 'Volledig scherm';

  @override
  String get videoNotOnThisDevice =>
      'Deze video staat nog niet op dit apparaat. Is hij te groot voor je synchronisatieserver, dan blijft hij op het apparaat waarop je hem hebt toegevoegd.';

  @override
  String get videoPause => 'Video pauzeren';

  @override
  String get videoPlay => 'Video afspelen';

  @override
  String get videoStaysOnThisDevice =>
      'Te groot voor je synchronisatieserver, dus deze video blijft op dit apparaat.';

  @override
  String get videoTimeline => 'Tijdlijn van de video';

  @override
  String get viewMenuTitle => 'Beeld';

  @override
  String get viewMenuZoomIn => 'Inzoomen';

  @override
  String get viewMenuZoomOut => 'Uitzoomen';

  @override
  String get viewMenuZoomReset => 'Werkelijke grootte';

  @override
  String get voiceAutoSend => 'Verstuur als ik klaar ben met praten';

  @override
  String get voiceNoteInboxDismiss => 'Als notitie bewaren';

  @override
  String get voiceNoteInboxKept => 'Van deze lijst gehaald';

  @override
  String get voiceNoteInboxKeptDescription =>
      'De opname staat nog in je logboek.';

  @override
  String get voiceNoteInboxMakeTask => 'Maak er een taak van';

  @override
  String get voiceNoteInboxMakeTaskFailed => 'De taak kon niet worden gemaakt';

  @override
  String get voiceNoteInboxMakeTaskFailedDescription =>
      'De spraaknotitie staat er nog.';

  @override
  String get voiceNoteInboxTitle => 'Spraaknotities zonder taak';

  @override
  String get voiceNoteInboxUntitled => 'Nog niet getranscribeerd';

  @override
  String get whatsNewBadgeNew => 'NIEUW';

  @override
  String get whatsNewDoneButton => 'Klaar';

  @override
  String get whatsNewSkipButton => 'Overslaan';

  @override
  String get yearInSpaceTitle => 'Jaar in de ruimte';

  @override
  String get yearInSpaceUnavailable =>
      'Het jaar in de ruimte heeft 3D-graphics nodig, die op dit apparaat niet zijn gestart.';
}
