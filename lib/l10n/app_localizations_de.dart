// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get activeLabel => 'Aktiv';

  @override
  String get addActionAddEvent => 'Termin hinzufügen';

  @override
  String get addActionAddEventHint => 'Erstellt einen Termin und öffnet ihn.';

  @override
  String get addActionAddImageFromClipboard => 'Bild einfügen';

  @override
  String get addActionAddImageFromClipboardHint =>
      'Hängt das Bild aus deiner Zwischenablage an.';

  @override
  String get addActionAddScreenshot => 'Bildschirmfoto aufnehmen';

  @override
  String get addActionAddScreenshotHint =>
      'Schließt dieses Menü und nimmt dann den Bildschirm auf.';

  @override
  String get addActionAddTask => 'Aufgabe';

  @override
  String get addActionAddTimer => 'Timer';

  @override
  String get addActionAddTimeRecording => 'Zeiteingabe';

  @override
  String get addActionCreateLinkedTask => 'Neue Aufgabe verknüpfen';

  @override
  String get addActionCreateLinkedTaskHint =>
      'Erstellt eine neue, mit dieser verknüpfte Aufgabe und öffnet sie.';

  @override
  String get addActionCreateTask => 'Aufgabe hinzufügen';

  @override
  String get addActionCreateTaskHint =>
      'Erstellt eine neue Aufgabe und öffnet sie.';

  @override
  String get addActionImportImage => 'Bild importieren';

  @override
  String get addActionImportImageHint =>
      'Öffnet deine Galerie oder Dateiauswahl.';

  @override
  String get addActionImportVideo => 'Video importieren';

  @override
  String get addActionPasteImageFailed =>
      'Es konnte kein Bild aus der Zwischenablage eingefügt werden';

  @override
  String get addActionStartTimer => 'Timer starten';

  @override
  String get addActionStartTimerHint => 'Beginnt sofort mit der Zeiterfassung.';

  @override
  String get addHabitCommentLabel => 'Kommentar';

  @override
  String get addHabitDateLabel => 'Abgeschlossen um';

  @override
  String get addLinkedEntryLabel => 'Verknüpften Eintrag hinzufügen';

  @override
  String get addMeasurementCommentLabel => 'Kommentar';

  @override
  String get addMeasurementDateLabel => 'Erfasst um';

  @override
  String get addMeasurementSaveButton => 'Speichern';

  @override
  String get addToDictionary => 'Zum Wörterbuch hinzufügen';

  @override
  String get addToDictionaryDuplicate =>
      'Begriff bereits im Wörterbuch vorhanden';

  @override
  String get addToDictionarySaveFailed =>
      'Wörterbuch konnte nicht gespeichert werden';

  @override
  String get addToDictionarySuccess => 'Begriff zum Wörterbuch hinzugefügt';

  @override
  String get addToDictionaryTooLong => 'Begriff zu lang (max. 50 Zeichen)';

  @override
  String agentABComparisonChoose(String option) {
    return 'Wähle $option';
  }

  @override
  String agentABComparisonOption(String option) {
    return 'Option $option';
  }

  @override
  String agentABComparisonPrefer(String option) {
    return 'Ich bevorzuge Option $option';
  }

  @override
  String get agentBinaryChoiceNo => 'Nein';

  @override
  String get agentBinaryChoiceYes => 'Ja';

  @override
  String agentCardListenMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get agentCardSkipNextUpdate => 'Nächste Aktualisierung überspringen';

  @override
  String agentCardSummaryAge(String age) {
    return 'Zusammenfassung aktualisiert $age';
  }

  @override
  String get agentCardUpdate => 'Aktualisieren';

  @override
  String get agentCategoryRatingsScaleMax => 'Zuerst beheben';

  @override
  String get agentCategoryRatingsScaleMin => 'So lassen';

  @override
  String agentCategoryRatingsStarLabel(int starIndex, int totalStars) {
    return '$starIndex von $totalStars Sternen';
  }

  @override
  String get agentCategoryRatingsSubmit => 'Diese Prioritäten nutzen';

  @override
  String get agentCategoryRatingsSubtitle =>
      'Wie wichtig ist es, dass ich das jeweils behebe? 1 heißt: so lassen. 5 heißt: als Erstes beheben.';

  @override
  String get agentCategoryRatingsTitle => 'Hilf mir beim Priorisieren';

  @override
  String agentChatFailedOutOfCredit(String message) {
    return 'Das Guthaben bei deinem KI-Anbieter ist aufgebraucht: $message';
  }

  @override
  String agentChatFailedProviderSaid(String message) {
    return 'Dein KI-Anbieter hat geantwortet: $message';
  }

  @override
  String agentControlsActionError(String error) {
    return 'Aktion fehlgeschlagen: $error';
  }

  @override
  String get agentControlsDeleteButton => 'Endgültig löschen';

  @override
  String get agentControlsDeleteDialogContent =>
      'Alle Daten dieses Agenten werden dauerhaft gelöscht, einschließlich Verlauf, Berichte und Beobachtungen. Dies kann nicht rückgängig gemacht werden.';

  @override
  String get agentControlsDeleteDialogTitle => 'Agent löschen?';

  @override
  String get agentControlsDestroyButton => 'Zerstören';

  @override
  String get agentControlsDestroyDialogContent =>
      'Der Agent wird dauerhaft deaktiviert. Sein Verlauf wird zur Nachverfolgung aufbewahrt.';

  @override
  String get agentControlsDestroyDialogTitle => 'Agent zerstören?';

  @override
  String get agentControlsDestroyedMessage => 'Dieser Agent wurde zerstört.';

  @override
  String get agentControlsPauseButton => 'Pausieren';

  @override
  String get agentControlsReanalyzeButton => 'Erneut analysieren';

  @override
  String get agentControlsResumeButton => 'Fortsetzen';

  @override
  String get agentConversationEmpty => 'Noch keine Konversationen.';

  @override
  String get agentConversationLiveBanner =>
      'Der Agent arbeitet noch an dieser Unterhaltung. Wenn du ihn stoppst, bleiben gespeicherte Nachrichten erhalten und die angefangene Antwort wird verworfen.';

  @override
  String get agentConversationStopped => 'Gestoppt';

  @override
  String agentConversationThreadSummary(
    int messageCount,
    int toolCallCount,
    String shortId,
  ) {
    return '$messageCount Nachrichten, $toolCallCount Tool-Aufrufe · $shortId';
  }

  @override
  String agentConversationTokenCount(String tokenCount) {
    return '$tokenCount Tokens';
  }

  @override
  String get agentDefaultProfileLabel => 'Standard-Inferenzprofil';

  @override
  String agentDetailErrorLoading(String error) {
    return 'Fehler beim Laden des Agenten: $error';
  }

  @override
  String get agentDetailNotFound => 'Agent nicht gefunden.';

  @override
  String get agentDetailUnexpectedType => 'Unerwarteter Entitätstyp.';

  @override
  String get agentEvolutionApprovalRate => 'Genehmigungsrate';

  @override
  String get agentEvolutionChartMttrTrend => 'MTTR-Trend';

  @override
  String get agentEvolutionChartSuccessRateTrend => 'Erfolgstrend';

  @override
  String get agentEvolutionChartVersionPerformance => 'Nach Version';

  @override
  String get agentEvolutionChartWakeHistory => 'Aufwachverlauf';

  @override
  String get agentEvolutionChatPlaceholder =>
      'Feedback teilen oder nach Leistung fragen...';

  @override
  String get agentEvolutionCurrentDirectives => 'Aktuelle Anweisungen';

  @override
  String get agentEvolutionHistoryTitle => 'Evolutionsverlauf';

  @override
  String get agentEvolutionMetricActive => 'Aktiv';

  @override
  String get agentEvolutionMetricAvgDuration => 'Durchschn. Dauer';

  @override
  String get agentEvolutionMetricFailures => 'Fehler';

  @override
  String get agentEvolutionMetricSuccess => 'Erfolg';

  @override
  String get agentEvolutionMetricWakes => 'Aufrufe';

  @override
  String get agentEvolutionNoSessions => 'Noch keine Evolutionssitzungen';

  @override
  String get agentEvolutionNoteRecorded => 'Notiz aufgezeichnet';

  @override
  String get agentEvolutionProposalApprovalFailed =>
      'Genehmigung fehlgeschlagen — bitte versuche es erneut';

  @override
  String get agentEvolutionProposalRationale => 'Begründung';

  @override
  String get agentEvolutionProposalRejected =>
      'Vorschlag abgelehnt — Gespräch fortsetzen';

  @override
  String get agentEvolutionProposalTitle => 'Vorgeschlagene Änderungen';

  @override
  String get agentEvolutionProposedDirectives => 'Vorgeschlagene Anweisungen';

  @override
  String get agentEvolutionSessionAbandoned =>
      'Sitzung ohne Änderungen beendet';

  @override
  String agentEvolutionSessionCompleted(int version) {
    return 'Sitzung abgeschlossen — Version $version erstellt';
  }

  @override
  String get agentEvolutionSessionCount => 'Sitzungen';

  @override
  String get agentEvolutionSessionError =>
      'Evolution-Sitzung konnte nicht gestartet werden';

  @override
  String agentEvolutionSessionProgress(int sessionNumber, int totalSessions) {
    return 'Sitzung $sessionNumber von $totalSessions';
  }

  @override
  String get agentEvolutionSessionStarting =>
      'Evolution-Sitzung wird gestartet...';

  @override
  String agentEvolutionSessionTitle(int sessionNumber) {
    return 'Entwicklung #$sessionNumber';
  }

  @override
  String agentEvolutionSoulCurrentField(String field) {
    return 'Aktuell — $field';
  }

  @override
  String agentEvolutionSoulProposedField(String field) {
    return 'Vorgeschlagen — $field';
  }

  @override
  String get agentEvolutionStatusAbandoned => 'Abgebrochen';

  @override
  String get agentEvolutionStatusActive => 'Aktiv';

  @override
  String get agentEvolutionStatusCompleted => 'Abgeschlossen';

  @override
  String get agentEvolutionTimelineFeedbackLabel => 'Feedback';

  @override
  String get agentEvolutionVersionProposed => 'Version vorgeschlagen';

  @override
  String get agentFeedbackCategoryAccuracy => 'Genauigkeit';

  @override
  String get agentFeedbackCategoryBreakdownTitle => 'Kategorieaufschlüsselung';

  @override
  String get agentFeedbackCategoryCommunication => 'Kommunikation';

  @override
  String get agentFeedbackCategoryGeneral => 'Allgemein';

  @override
  String get agentFeedbackCategoryPrioritization => 'Priorisierung';

  @override
  String get agentFeedbackCategoryTimeliness => 'Zeitnähe';

  @override
  String get agentFeedbackCategoryTooling => 'Werkzeuge';

  @override
  String get agentFeedbackClassificationTitle => 'Feedback-Klassifizierung';

  @override
  String get agentFeedbackExcellenceTitle => 'Herausragendes';

  @override
  String get agentFeedbackGrievancesTitle => 'Beschwerden';

  @override
  String get agentFeedbackHighPriorityTitle => 'Hochprioritäres Feedback';

  @override
  String agentFeedbackItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0';
  }

  @override
  String get agentFeedbackSourceDecision => 'Entscheidung';

  @override
  String get agentFeedbackSourceMetric => 'Metrik';

  @override
  String get agentFeedbackSourceObservation => 'Beobachtung';

  @override
  String get agentFeedbackSourceRating => 'Bewertung';

  @override
  String get agentFormSectionTitle => 'Dein Agent';

  @override
  String get agentInstancesEmptyFiltered =>
      'Keine Instanzen passen zu deinen Filtern.';

  @override
  String get agentInstancesFilterClearAll => 'Alles löschen';

  @override
  String get agentInstancesFilterClearSection => 'Löschen';

  @override
  String get agentInstancesFilterSectionSoul => 'Seele';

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
  String get agentInstancesGroupBySoul => 'Seele';

  @override
  String get agentInstancesGroupByStatus => 'Status';

  @override
  String get agentInstancesGroupByType => 'Typ';

  @override
  String get agentInstancesKindEvolution => 'Entwicklung';

  @override
  String get agentInstancesKindTaskAgent => 'Aufgaben-Agent';

  @override
  String get agentInstancesPageTitle => 'Agenten-Instanzen';

  @override
  String agentInstancesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Instanzen',
      one: '1 Instanz',
    );
    return '$_temp0';
  }

  @override
  String agentInstancesResultCountFiltered(int filtered, int total) {
    return '$filtered von $total';
  }

  @override
  String get agentInstancesSearchClear => 'Suche löschen';

  @override
  String get agentInstancesSearchPlaceholder => 'Instanzen suchen…';

  @override
  String get agentInstancesSortName => 'Name';

  @override
  String get agentInstancesSortOldest => 'Älteste';

  @override
  String get agentInstancesSortRecent => 'Neueste';

  @override
  String get agentInstancesTitle => 'Instanzen';

  @override
  String get agentInstancesToolbarFilters => 'Filter';

  @override
  String get agentInstancesToolbarGroupBy => 'Gruppieren nach';

  @override
  String get agentInstancesUnassignedSoul => 'Nicht zugewiesen';

  @override
  String get agentKnowledgeConfirm => 'Bestätigen';

  @override
  String get agentKnowledgeEdit => 'Bearbeiten';

  @override
  String get agentKnowledgeEditCancel => 'Abbrechen';

  @override
  String get agentKnowledgeEditHookHint => 'Einzeilige Zusammenfassung';

  @override
  String get agentKnowledgeEditSave => 'Speichern';

  @override
  String get agentKnowledgeEditStatementHint => 'Woran soll ich mich erinnern?';

  @override
  String get agentKnowledgeEditTitle => 'Bearbeite, was ich mir merke';

  @override
  String get agentKnowledgeEmpty =>
      'Noch nichts — ich merke mir, was du mir sagst.';

  @override
  String get agentKnowledgeFactOptions => 'Optionen für diesen Fakt';

  @override
  String get agentKnowledgeLoadError =>
      'Was ich gelernt habe, konnte nicht geladen werden.';

  @override
  String get agentKnowledgeProposedHeader => 'Habe ich das richtig verstanden?';

  @override
  String get agentKnowledgeRetract => 'Vergessen';

  @override
  String get agentKnowledgeRetry => 'Noch mal versuchen';

  @override
  String get agentKnowledgeSaveFailed =>
      'Das wurde nicht gespeichert. Versuch es noch mal.';

  @override
  String get agentKnowledgeStale => 'Stimmt das noch?';

  @override
  String get agentKnowledgeStillTrueYes => 'Ja';

  @override
  String get agentKnowledgeTitle => 'Was ich gelernt habe';

  @override
  String get agentLifecycleActive => 'Aktiv';

  @override
  String get agentLifecycleCreated => 'Erstellt';

  @override
  String get agentLifecycleDestroyed => 'Zerstört';

  @override
  String get agentLifecycleDormant => 'Ruhend';

  @override
  String get agentMessageKindAction => 'Aktion';

  @override
  String get agentMessageKindMilestone => 'Meilenstein';

  @override
  String get agentMessageKindObservation => 'Beobachtung';

  @override
  String get agentMessageKindRetraction => 'Zurücknahme';

  @override
  String get agentMessageKindSummary => 'Zusammenfassung';

  @override
  String get agentMessageKindSystem => 'System';

  @override
  String get agentMessageKindSystemPrompt => 'System-Prompt';

  @override
  String get agentMessageKindThought => 'Gedanke';

  @override
  String get agentMessageKindToolResult => 'Werkzeugergebnis';

  @override
  String get agentMessageKindUser => 'Benutzer';

  @override
  String get agentMessagePayloadEmpty => '(kein Inhalt)';

  @override
  String get agentMessagesEmpty => 'Noch keine Nachrichten.';

  @override
  String agentMessagesErrorLoading(String error) {
    return 'Nachrichten konnten nicht geladen werden: $error';
  }

  @override
  String get agentObservationsEmpty =>
      'Noch keine Beobachtungen aufgezeichnet.';

  @override
  String get agentPendingWakesDeleteTooltip => 'Weckvorgang entfernen';

  @override
  String get agentPendingWakesEmptyFiltered =>
      'Keine Weckvorgänge passen zu deinen Filtern.';

  @override
  String get agentPendingWakesFilterSectionType => 'Typ';

  @override
  String get agentPendingWakesGroupByType => 'Typ';

  @override
  String get agentPendingWakesPendingLabel => 'Ausstehend';

  @override
  String agentPendingWakesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Weckvorgänge',
      one: '1 Weckvorgang',
    );
    return '$_temp0';
  }

  @override
  String agentPendingWakesRunningHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Läuft jetzt ($count)',
      one: 'Läuft jetzt',
    );
    return '$_temp0';
  }

  @override
  String get agentPendingWakesScheduledLabel => 'Geplant';

  @override
  String get agentPendingWakesSearchPlaceholder => 'Weckvorgänge suchen…';

  @override
  String get agentPendingWakesSortDueLatest => 'Fällig zuletzt';

  @override
  String get agentPendingWakesSortDueSoonest => 'Fällig zuerst';

  @override
  String get agentPendingWakesTitle => 'Weckzyklen';

  @override
  String get agentReportHistoryBadge => 'Bericht';

  @override
  String get agentReportHistoryEmpty => 'Noch keine Berichts-Snapshots.';

  @override
  String get agentReportHistoryError =>
      'Fehler beim Laden der Berichtshistorie.';

  @override
  String get agentReportNone => 'Noch kein Bericht verfügbar.';

  @override
  String get agentRitualContinueAction => 'Einzelgespräch fortsetzen';

  @override
  String get agentRitualOpeningHint =>
      'Liest, was seit eurem letzten Gespräch passiert ist …';

  @override
  String get agentRitualReviewAction => 'Einzelgespräch starten';

  @override
  String get agentRitualReviewNegativeSignals => 'Negativ';

  @override
  String get agentRitualReviewNeutralSignals => 'Neutral';

  @override
  String get agentRitualReviewNoFeedback =>
      'Keine Feedback-Signale in diesem Zeitfenster';

  @override
  String get agentRitualReviewNoNegativeSignals =>
      'Keine negativen Feedback-Signale in diesem Tab';

  @override
  String get agentRitualReviewNoNeutralSignals =>
      'Keine neutralen Feedback-Signale in diesem Tab';

  @override
  String get agentRitualReviewNoPositiveSignals =>
      'Keine positiven Feedback-Signale in diesem Tab';

  @override
  String get agentRitualReviewPositiveSignals => 'Positiv';

  @override
  String get agentRitualReviewProposalSection => 'Aktueller Vorschlag';

  @override
  String get agentRitualReviewSessionHistory => 'Frühere Einzelgespräche';

  @override
  String get agentRitualReviewTitle => 'Einzelgespräch';

  @override
  String get agentRitualSinceLastHeading => 'Seit unserem letzten Gespräch';

  @override
  String get agentRitualStartHeading => 'Einzelgespräch starten';

  @override
  String get agentRitualSummaryApprovedChangesHeading =>
      'Bestätigte Änderungen';

  @override
  String get agentRitualSummaryConversationHeading => 'Gespräch';

  @override
  String get agentRitualSummaryRecapHeading => 'Sitzungszusammenfassung';

  @override
  String get agentRitualSummaryRoleAssistant => 'Agent';

  @override
  String get agentRitualSummaryRoleUser => 'Du';

  @override
  String get agentRitualSummaryStartHint =>
      'Geh durch, was dich gestört hat, was gut lief und was sich als Nächstes ändern sollte.';

  @override
  String get agentRitualSummaryTokensSinceLast =>
      'Token seit dem letzten Einzelgespräch';

  @override
  String get agentRitualSummaryWakeHistory30Days =>
      'Aufwachaktivität (letzte 30 Tage)';

  @override
  String get agentRitualSummaryWakesSinceLast =>
      'Aufwachvorgänge seit dem letzten Einzelgespräch';

  @override
  String get agentRitualTypingSemantics => 'Der Agent formuliert eine Antwort';

  @override
  String agentRitualWakesSinceLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufwachvorgänge seit eurem letzten Einzelgespräch',
      one: '1 Aufwachvorgang seit eurem letzten Einzelgespräch',
    );
    return '$_temp0';
  }

  @override
  String get agentRunningIndicator => 'Läuft';

  @override
  String get agentSessionProgressTitle => 'Sitzungsfortschritt';

  @override
  String get agentSettingsSubtitle => 'Vorlagen, Instanzen und Überwachung';

  @override
  String get agentSettingsTitle => 'Agenten';

  @override
  String get agentSoulAntiSycophancyLabel => 'Anti-Speichelleckerei-Richtlinie';

  @override
  String get agentSoulAssignedTemplatesTitle => 'Zugewiesene Vorlagen';

  @override
  String get agentSoulAssignmentLabel => 'Seele';

  @override
  String get agentSoulCoachingStyleLabel => 'Coaching-Stil';

  @override
  String get agentSoulCreatedSuccess => 'Seele erstellt';

  @override
  String get agentSoulCreateTitle => 'Seele erstellen';

  @override
  String get agentSoulDeleteConfirmBody =>
      'Das entfernt die Seele und alle ihre Versionen.';

  @override
  String get agentSoulDeleteConfirmTitle => 'Seele löschen';

  @override
  String get agentSoulDetailTitle => 'Seelen-Details';

  @override
  String get agentSoulDisplayNameLabel => 'Name';

  @override
  String get agentSoulEvolutionHistoryTitle => 'Seelen-Evolutionsverlauf';

  @override
  String get agentSoulEvolutionNoSessions =>
      'Noch keine Seelen-Evolutionssitzungen';

  @override
  String get agentSoulFieldAntiSycophancy => 'Anti-Schmeichelei';

  @override
  String get agentSoulFieldCoachingStyle => 'Coaching-Stil';

  @override
  String get agentSoulFieldToneBounds => 'Tonale Grenzen';

  @override
  String get agentSoulFieldVoice => 'Stimme';

  @override
  String get agentSoulInfoTab => 'Info';

  @override
  String get agentSoulNoneAssigned => 'Keine Seele zugewiesen';

  @override
  String get agentSoulNotFound => 'Seele nicht gefunden';

  @override
  String get agentSoulProposalSubtitle =>
      'Vorgeschlagene Persönlichkeitsänderungen';

  @override
  String get agentSoulProposalTitle => 'Seelen-Persönlichkeitsvorschlag';

  @override
  String get agentSoulReviewStartAction => 'Persönlichkeitsüberprüfung starten';

  @override
  String get agentSoulReviewStartHint =>
      'Starte eine persönlichkeitsfokussierte Sitzung, um Feedback durchzugehen und Stimme, Ton, Coaching-Stil und Direktheit weiterzuentwickeln.';

  @override
  String agentSoulReviewTemplateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorlagen teilen diese Seele',
      one: '1 Vorlage teilt diese Seele',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulReviewTitle => 'Seelen-Einzelgespräch';

  @override
  String get agentSoulRollbackAction => 'Auf diese Version zurücksetzen';

  @override
  String agentSoulRollbackConfirm(int version) {
    return 'Auf Version $version zurücksetzen? Alle Vorlagen, die diese Seele verwenden, werden die Änderung übernehmen.';
  }

  @override
  String get agentSoulSelectTitle => 'Seele auswählen';

  @override
  String get agentSoulsEmptyFiltered =>
      'Keine Seelen passen zu deinen Filtern.';

  @override
  String get agentSoulSettingsTab => 'Einstellungen';

  @override
  String agentSoulsResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seelen',
      one: '1 Seele',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulsSearchPlaceholder => 'Seelen suchen…';

  @override
  String get agentSoulsTitle => 'Seelen';

  @override
  String get agentSoulToneBoundsLabel => 'Tonfall-Grenzen';

  @override
  String get agentSoulVersionHistoryTitle => 'Versionsverlauf';

  @override
  String agentSoulVersionLabel(int version) {
    return 'Version $version';
  }

  @override
  String get agentSoulVersionSaved => 'Neue Seelenversion gespeichert';

  @override
  String get agentSoulVoiceDirectiveLabel => 'Stimm-Direktive';

  @override
  String get agentsPageEmpty =>
      'Noch keine Ziel-Agenten. Erstelle einen und er behält deinen Fortschritt im Blick.';

  @override
  String get agentsPageLoadFailed =>
      'Deine Agenten konnten gerade nicht geladen werden.';

  @override
  String get agentStateConsecutiveFailures => 'Aufeinanderfolgende Fehler';

  @override
  String agentStateErrorLoading(String error) {
    return 'Status konnte nicht geladen werden: $error';
  }

  @override
  String get agentStateHeading => 'Statusinformationen';

  @override
  String get agentStateLastWake => 'Letztes Aufwachen';

  @override
  String get agentStateNextWake => 'Nächstes Aufwachen';

  @override
  String get agentStateRevision => 'Überarbeitung';

  @override
  String get agentStateSleepingUntil => 'Schlafend bis';

  @override
  String get agentStateWakeCount => 'Aufwachzähler';

  @override
  String get agentStopWakeStopping => 'Wird gestoppt…';

  @override
  String get agentStopWakeTooltip => 'Laufende Inferenz stoppen';

  @override
  String get agentSuggestionTimeEntryUpdateCurrent => 'Aktuell';

  @override
  String get agentSuggestionTimeEntryUpdateNoChange => '(unverändert)';

  @override
  String get agentSuggestionTimeEntryUpdateProposed => 'Vorgeschlagen';

  @override
  String get agentSuggestionTimeEntryUpdateUnavailable =>
      'Ursprünglicher Eintrag nicht verfügbar';

  @override
  String agentSummaryAddItem(Object title) {
    return 'Hinzufügen: „$title“';
  }

  @override
  String agentSummaryArchiveItem(Object title) {
    return 'Archivieren: „$title“';
  }

  @override
  String agentSummaryAssignLabel(String label) {
    return 'Label „$label“ zuweisen';
  }

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Aufnahme vom $date im Aufgabenkontext zusammenfassen';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Aufnahme vom $date im Ereigniskontext zusammenfassen';
  }

  @override
  String agentSummaryBackfillImageAnalysis(Object date) {
    return 'Bildanalyse im Aufgabenkontext für das Bild vom $date ausführen';
  }

  @override
  String agentSummaryBackfillImageAnalysisEvent(Object date) {
    return 'Bildanalyse im Ereigniskontext für das Bild vom $date ausführen';
  }

  @override
  String agentSummaryBackfillTranscription(Object date) {
    return 'Spracherkennung im Aufgabenkontext für die Aufnahme vom $date ausführen';
  }

  @override
  String agentSummaryBackfillTranscriptionEvent(Object date) {
    return 'Spracherkennung im Ereigniskontext für die Aufnahme vom $date ausführen';
  }

  @override
  String agentSummaryCheckItem(Object title) {
    return 'Abhaken: „$title“';
  }

  @override
  String agentSummaryCreateDocument(String title) {
    return 'Dokument „$title“ anlegen';
  }

  @override
  String agentSummaryCreateFollowUp(Object title) {
    return 'Folgeaufgabe erstellen: „$title“';
  }

  @override
  String agentSummaryCreateFollowUpRelated(Object title, Object relation) {
    return 'Folgeaufgabe erstellen: „$title“ — $relation';
  }

  @override
  String agentSummaryCreateProject(Object project) {
    return 'Projekt „$project“ erstellen und die Aufgabe dorthin verschieben';
  }

  @override
  String agentSummaryCreateTask(Object title) {
    return 'Aufgabe erstellen: $title';
  }

  @override
  String agentSummaryDocumentVersion(String title) {
    return 'Neue Version von „$title“';
  }

  @override
  String agentSummaryFollowUpTask(Object title) {
    return 'Folgeaufgabe: $title';
  }

  @override
  String agentSummaryGoalRevisionCadence(String value) {
    return 'Häufigkeit auf $value ändern';
  }

  @override
  String agentSummaryGoalRevisionPeriod(String value) {
    return 'Zeitraum auf $value ändern';
  }

  @override
  String agentSummaryGoalRevisionScope(String value) {
    return 'gilt für $value';
  }

  @override
  String agentSummaryGoalRevisionTarget(String value) {
    return 'Zielwert auf $value ändern';
  }

  @override
  String agentSummaryLinkPullRequest(String number, String title) {
    return 'Pull-Request #$number „$title“ verknüpfen';
  }

  @override
  String agentSummaryMigrateItem(Object title) {
    return 'In die Folgeaufgabe verschieben: „$title“';
  }

  @override
  String get agentSummaryRecommendNextSteps => 'Nächste Schritte vorschlagen';

  @override
  String agentSummaryRecommendNextStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nächste Schritte vorschlagen',
      one: '1 nächsten Schritt vorschlagen',
    );
    return '$_temp0';
  }

  @override
  String agentSummaryRestoreItem(Object title) {
    return 'Wiederherstellen: „$title“';
  }

  @override
  String agentSummaryReviseTimeEntryText(Object summary) {
    return 'Text des Zeiteintrags überarbeiten: „$summary“';
  }

  @override
  String agentSummarySetDueDate(Object date) {
    return 'Fälligkeitsdatum auf $date setzen';
  }

  @override
  String agentSummarySetEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Schätzung auf $minutes Minuten setzen',
      one: 'Schätzung auf 1 Minute setzen',
    );
    return '$_temp0';
  }

  @override
  String agentSummarySetLanguage(Object language) {
    return 'Sprache auf „$language“ setzen';
  }

  @override
  String agentSummarySetPriority(Object priority) {
    return 'Priorität auf $priority setzen';
  }

  @override
  String agentSummarySetProject(Object project) {
    return 'In Projekt „$project“ verschieben';
  }

  @override
  String agentSummarySetStatus(Object status) {
    return 'Status auf $status setzen';
  }

  @override
  String agentSummarySetTitle(Object title) {
    return 'Titel auf „$title“ setzen';
  }

  @override
  String agentSummarySuggestEventTime(String range) {
    return 'Zeit des Ereignisses auf $range setzen';
  }

  @override
  String get agentSummarySuggestFollowUpTask => 'Eine Folgeaufgabe vorschlagen';

  @override
  String get agentSummarySuggestNote => 'Diese Notiz zum Ereignis hinzufügen';

  @override
  String agentSummarySuggestPerson(Object name) {
    return '$name war dabei';
  }

  @override
  String get agentSummarySuggestPersonUnnamed => 'Jemand war dabei';

  @override
  String agentSummaryTimeEntry(Object range, Object summary) {
    return 'Zeiteintrag $range: „$summary“';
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
    return 'ab $start';
  }

  @override
  String agentSummaryTimeRangeUntil(Object end) {
    return 'bis $end';
  }

  @override
  String agentSummaryUncheckItem(Object title) {
    return 'Häkchen entfernen: „$title“';
  }

  @override
  String agentSummaryUpdateItem(Object title) {
    return 'Ändern: „$title“';
  }

  @override
  String agentSummaryUpdateProjectStatus(Object status) {
    return 'Projektstatus auf $status setzen';
  }

  @override
  String get agentSummaryUpdateTimeEntry => 'Zeiteintrag aktualisieren';

  @override
  String agentSummaryUpdateTimeEntryRange(Object range) {
    return 'Zeiteintrag $range aktualisieren';
  }

  @override
  String agentSummaryUpdateTimeEntryRangeText(Object range, Object summary) {
    return 'Zeiteintrag $range aktualisieren: „$summary“';
  }

  @override
  String get agentTabActivity => 'Aktivität';

  @override
  String get agentTabConversations => 'Konversationen';

  @override
  String get agentTabObservations => 'Beobachtungen';

  @override
  String get agentTabReports => 'Berichte';

  @override
  String get agentTabStats => 'Statistik';

  @override
  String get agentTemplateAggregateTokenUsageHeading =>
      'Token-Verbrauch (gesamt)';

  @override
  String get agentTemplateAssignedLabel => 'Vorlage';

  @override
  String get agentTemplateCreatedSuccess => 'Vorlage erstellt';

  @override
  String get agentTemplateCreateTitle => 'Vorlage erstellen';

  @override
  String get agentTemplateDeleteConfirm =>
      'Diese Vorlage löschen? Das kann nicht rückgängig gemacht werden.';

  @override
  String get agentTemplateDeleteHasInstances =>
      'Kann nicht gelöscht werden: Aktive Agenten verwenden diese Vorlage.';

  @override
  String get agentTemplateDisplayNameLabel => 'Name';

  @override
  String get agentTemplateEditTitle => 'Vorlage bearbeiten';

  @override
  String get agentTemplateEvolutionTab => 'Evolution';

  @override
  String get agentTemplateEvolveApprove => 'Genehmigen & Speichern';

  @override
  String get agentTemplateEvolveReject => 'Ablehnen';

  @override
  String get agentTemplateGeneralDirectiveHint =>
      'Definiere die Persönlichkeit, Tools, Ziele und den Interaktionsstil des Agenten...';

  @override
  String get agentTemplateGeneralDirectiveLabel => 'Allgemeine Anweisung';

  @override
  String get agentTemplateInstanceBreakdownHeading =>
      'Aufschlüsselung nach Instanz';

  @override
  String agentTemplateInstanceLastActive(String date) {
    return 'Zuletzt aufgewacht: $date';
  }

  @override
  String get agentTemplateInstanceNeverActive => 'Nie aufgewacht';

  @override
  String get agentTemplateInstanceOpenTask => 'Aufgabe öffnen';

  @override
  String get agentTemplateInstancesEmpty => 'Noch keine Instanzen.';

  @override
  String get agentTemplateInstancesHeading => 'Instanzen';

  @override
  String agentTemplateInstanceStarted(String date) {
    return 'Gestartet am $date';
  }

  @override
  String get agentTemplateKindDayAgent => 'Tages-Agent';

  @override
  String get agentTemplateKindEventAgent => 'Ereignis-Agent';

  @override
  String get agentTemplateKindImprover => 'Vorlagen-Verbesserer';

  @override
  String get agentTemplateKindProjectAgent => 'Projekt-Agent';

  @override
  String get agentTemplateKindTaskAgent => 'Aufgaben-Agent';

  @override
  String get agentTemplateMetricsTotalWakes => 'Aktivierungen gesamt';

  @override
  String get agentTemplateNoneAssigned => 'Keine Vorlage zugewiesen';

  @override
  String get agentTemplateNoTemplates =>
      'Keine Vorlagen verfügbar. Erstelle zuerst eine in den Einstellungen.';

  @override
  String get agentTemplateNotFound => 'Vorlage nicht gefunden';

  @override
  String get agentTemplateNoVersions => 'Keine Versionen';

  @override
  String get agentTemplateReportDirectiveHint =>
      'Definiere die Berichtsstruktur, erforderliche Abschnitte und Formatierungsregeln...';

  @override
  String get agentTemplateReportDirectiveLabel => 'Berichtsanweisung';

  @override
  String get agentTemplateReportsEmpty => 'Noch keine Berichte.';

  @override
  String get agentTemplateReportsTab => 'Berichte';

  @override
  String get agentTemplateRollbackAction => 'Auf diese Version zurücksetzen';

  @override
  String agentTemplateRollbackConfirm(int version) {
    return 'Auf Version $version zurücksetzen? Der Agent wird diese Version beim nächsten Aufwachen verwenden.';
  }

  @override
  String get agentTemplateSaveNewVersion => 'Speichern';

  @override
  String get agentTemplateSelectTitle => 'Vorlage auswählen';

  @override
  String get agentTemplatesEmptyFiltered =>
      'Keine Vorlagen passen zu deinen Filtern.';

  @override
  String get agentTemplateSettingsTab => 'Einstellungen';

  @override
  String get agentTemplatesFilterSectionKind => 'Art';

  @override
  String get agentTemplatesGroupByKind => 'Art';

  @override
  String get agentTemplatesGroupNone => 'Alle';

  @override
  String agentTemplatesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorlagen',
      one: '1 Vorlage',
    );
    return '$_temp0';
  }

  @override
  String get agentTemplatesSearchPlaceholder => 'Vorlagen suchen…';

  @override
  String get agentTemplateStatsTab => 'Statistiken';

  @override
  String get agentTemplateStatusActive => 'Aktiv';

  @override
  String get agentTemplateStatusArchived => 'Archiviert';

  @override
  String get agentTemplatesTitle => 'Agenten-Vorlagen';

  @override
  String get agentTemplateSwitchHint =>
      'Um eine andere Vorlage zu verwenden, lösche diesen Agenten und erstelle einen neuen.';

  @override
  String get agentTemplateVersionHistoryTitle => 'Versionshistorie';

  @override
  String agentTemplateVersionLabel(int version) {
    return 'Version $version';
  }

  @override
  String get agentTemplateVersionSaved => 'Neue Version gespeichert';

  @override
  String get agentThreadReportLabel => 'Bericht aus diesem Aufwachzyklus';

  @override
  String get agentTokenUsageCachedTokens => 'Gecacht';

  @override
  String get agentTokenUsageCacheHitRate => 'Cache-Treffer';

  @override
  String get agentTokenUsageEmpty => 'Noch kein Token-Verbrauch aufgezeichnet.';

  @override
  String agentTokenUsageErrorLoading(String error) {
    return 'Fehler beim Laden des Token-Verbrauchs: $error';
  }

  @override
  String get agentTokenUsageHeading => 'Token-Verbrauch';

  @override
  String get agentTokenUsageInputTokens => 'Eingabe';

  @override
  String get agentTokenUsageModel => 'Modell';

  @override
  String get agentTokenUsageOutputTokens => 'Ausgabe';

  @override
  String get agentTokenUsageThoughtsTokens => 'Gedanken';

  @override
  String get agentTokenUsageTotalTokens => 'Gesamt';

  @override
  String get agentTokenUsageWakeCount => 'Aufwachvorgänge';

  @override
  String get agentUpdateIntervalDaily => 'Einmal täglich';

  @override
  String get agentUpdateIntervalDecrease => 'Öfter aktualisieren';

  @override
  String get agentUpdateIntervalHelp =>
      'Eine Änderung am Projekt markiert die Zusammenfassung als veraltet; eines deiner Geräte aktualisiert sie im nächsten Aktualisierungsfenster. Jetzt aktualisieren tut es sofort.';

  @override
  String get agentUpdateIntervalHint =>
      'Veraltete Zusammenfassungen werden höchstens so oft aktualisiert';

  @override
  String agentUpdateIntervalHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Alle $hours Stunden',
      one: 'Stündlich',
    );
    return '$_temp0';
  }

  @override
  String get agentUpdateIntervalIncrease => 'Seltener aktualisieren';

  @override
  String get agentUpdateIntervalLabel => 'Aktualisierungsintervall';

  @override
  String get agentWakeBudgetDecrease => 'Tageslimit senken';

  @override
  String get agentWakeBudgetExhausted =>
      'Limit erreicht – automatische Updates gehen morgen weiter';

  @override
  String get agentWakeBudgetHelp =>
      'Automatische Updates stoppen, sobald das Limit erreicht ist. Jetzt aktualisieren funktioniert weiter, bis zum doppelten Limit.';

  @override
  String get agentWakeBudgetIncrease => 'Tageslimit erhöhen';

  @override
  String get agentWakeBudgetLabel => 'Tägliches Aufwachlimit';

  @override
  String agentWakeBudgetUsage(int used, int max) {
    return 'Heute $used von $max genutzt';
  }

  @override
  String agentWakeBudgetValue(int count) {
    return '$count pro Tag';
  }

  @override
  String agentWakeCadenceFollowCategory(String cadence) {
    return 'Kategorie: $cadence';
  }

  @override
  String agentWakeCadenceFollowDefault(String cadence) {
    return 'App-Standard: $cadence';
  }

  @override
  String get agentWakeCadenceHourly => 'Höchstens stündlich';

  @override
  String get agentWakeCadenceLabel => 'Aktualisierungsrhythmus';

  @override
  String get agentWakeCadenceLive => '2 Minuten nach einer Änderung';

  @override
  String get agentWakeCadenceRecordingsOnly => 'Nur nach Aufnahmen';

  @override
  String get aggregationDailyAvg => 'Tagesdurchschnitt';

  @override
  String get aggregationDailyMax => 'Tagesmaximum';

  @override
  String get aggregationDailySum => 'Tagessumme';

  @override
  String get aggregationHourlySum => 'Stundensumme';

  @override
  String get aggregationNone => 'Rohwerte';

  @override
  String get aiAssistantTitle => 'Generieren…';

  @override
  String get aiAttributionAgent => 'Agent';

  @override
  String get aiAttributionArtifactOutput => 'Ausgabe';

  @override
  String get aiAttributionCompletedAt => 'Abgeschlossen am';

  @override
  String get aiAttributionCost => 'Kosten';

  @override
  String get aiAttributionCostUnknown => 'Kosten unbekannt';

  @override
  String get aiAttributionCreator => 'Erstellt von';

  @override
  String get aiAttributionDiagnostics => 'Diagnose';

  @override
  String get aiAttributionDuration => 'Dauer';

  @override
  String get aiAttributionInteractions => 'Interaktionen';

  @override
  String get aiAttributionLoading => 'KI-Zuordnung wird geladen…';

  @override
  String get aiAttributionNoInteractionDetails =>
      'Keine Interaktionsdetails verfügbar.';

  @override
  String get aiAttributionNotRecorded => 'Herkunft nicht erfasst';

  @override
  String get aiAttributionOpenTask => 'Aufgabe öffnen';

  @override
  String get aiAttributionProfile => 'Profil';

  @override
  String get aiAttributionRequestEvidence => 'Anfrage-Nachweis';

  @override
  String get aiAttributionResponseEvidence => 'Antwort-Nachweis';

  @override
  String aiAttributionSecondary(String model, String time, int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount Aufrufe',
      one: '1 Aufruf',
      zero: 'keine Aufrufe',
    );
    return '$model · $time · $_temp0';
  }

  @override
  String get aiAttributionSkill => 'Fähigkeit';

  @override
  String get aiAttributionSource => 'Quelle';

  @override
  String get aiAttributionStartedAt => 'Gestartet am';

  @override
  String get aiAttributionStatus => 'Status';

  @override
  String get aiAttributionStatusCancelled => 'Abgebrochen';

  @override
  String get aiAttributionStatusFailed => 'Fehlgeschlagen';

  @override
  String get aiAttributionStatusPartial => 'Teilweise';

  @override
  String get aiAttributionStatusSucceeded => 'Abgeschlossen';

  @override
  String aiAttributionSummary(String actor, String trigger, String status) {
    return '$actor · $trigger · $status';
  }

  @override
  String get aiAttributionTask => 'Aufgabe';

  @override
  String get aiAttributionTitle => 'KI-Zuordnung';

  @override
  String aiAttributionTokenBreakdown(
    String input,
    String output,
    String cached,
    String reasoning,
  ) {
    return 'Eingabe: $input · Ausgabe: $output · Zwischengespeichert: $cached · Denken: $reasoning';
  }

  @override
  String get aiAttributionTokens => 'Tokens';

  @override
  String get aiAttributionTokenUsageUnknown => 'Token-Nutzung unbekannt';

  @override
  String get aiAttributionTrigger => 'Auslöser';

  @override
  String get aiAttributionTriggerAgent => 'Agent';

  @override
  String get aiAttributionTriggerAutomatic => 'Automatisch';

  @override
  String get aiAttributionTriggerImported => 'Importiert';

  @override
  String get aiAttributionTriggerManual => 'Manuell';

  @override
  String get aiAttributionTriggerScheduled => 'Geplant';

  @override
  String get aiAttributionTriggerSynced => 'Aus Sync';

  @override
  String get aiAttributionUnavailable => 'KI-Zuordnung ist nicht verfügbar.';

  @override
  String get aiAttributionUnknownCreator => 'Unbekannte Person';

  @override
  String get aiAttributionUnknownModel => 'Unbekanntes Modell';

  @override
  String get aiAttributionYou => 'Du';

  @override
  String get aiCapabilityChipImageGeneration => 'Bildgenerierung';

  @override
  String get aiCapabilityChipImageRecognition => 'Bilderkennung';

  @override
  String get aiCapabilityChipThinking => 'Denken';

  @override
  String get aiCapabilityChipTranscription => 'Transkription';

  @override
  String get aiCardCompanionOpenFullScreen => 'Begleitung im Vollbild ansehen';

  @override
  String get aiCardCompanionStageNextOutfit => 'Outfit wechseln';

  @override
  String get aiCardCompanionStageTitle => 'Begleitung im Vollbild';

  @override
  String aiCardHistoryToggle(int count) {
    return 'Verlauf · $count';
  }

  @override
  String get aiCardMenuActionDelete => 'Löschen';

  @override
  String get aiCardMenuActionDuplicate => 'Duplizieren';

  @override
  String get aiCardMenuActionEdit => 'Bearbeiten';

  @override
  String get aiCardMenuActionReset => 'Auf Standard zurücksetzen';

  @override
  String get aiCardMenuTooltip => 'Weitere Aktionen';

  @override
  String get aiCardProposalConfirmed => 'Bestätigt';

  @override
  String get aiCardProposalDismissed => 'Abgelehnt';

  @override
  String get aiCardProposalKindAdd => 'Hinzufügen';

  @override
  String get aiCardProposalKindDue => 'Fällig';

  @override
  String get aiCardProposalKindEstimate => 'Schätzung';

  @override
  String get aiCardProposalKindLabel => 'Label';

  @override
  String get aiCardProposalKindMedia => 'Medien';

  @override
  String get aiCardProposalKindNote => 'Notiz';

  @override
  String get aiCardProposalKindPriority => 'Priorität';

  @override
  String get aiCardProposalKindRemove => 'Entfernen';

  @override
  String get aiCardProposalKindStatus => 'Status';

  @override
  String get aiCardProposalKindUpdate => 'Aktualisieren';

  @override
  String get aiCardReadMore => 'mehr';

  @override
  String get aiCardShowLess => 'weniger';

  @override
  String get aiCardStatusChangesHint =>
      'Bestätige jede einzeln. Eine erledigte Aufgabe verschwindet aus deinen offenen Aufgabenlisten.';

  @override
  String get aiCardStatusChangesTitle => 'Statusänderungen';

  @override
  String get aiCardTitle => 'KI-Zusammenfassung';

  @override
  String get aiCardUnmetRequestNoReason =>
      'Meine Beobachtungen sagen, was schiefgelaufen ist.';

  @override
  String get aiCardUnmetRequestShowObservations => 'Beobachtungen ansehen';

  @override
  String get aiCardUnmetRequestTitle =>
      'Ich konnte nicht tun, worum du gebeten hast';

  @override
  String get aiConfigFailedToLoadModelsGeneric =>
      'Fehler beim Laden der Modelle. Bitte versuche es erneut.';

  @override
  String get aiConfigNoModelsAvailable =>
      'Noch keine KI-Modelle konfiguriert. Bitte füge eines in den Einstellungen hinzu.';

  @override
  String get aiConfigNoSuitableModelsAvailable =>
      'Keine Modelle erfüllen die Anforderungen für diesen Prompt. Bitte konfiguriere Modelle mit den erforderlichen Fähigkeiten.';

  @override
  String get aiConfigSelectProviderModalTitle => 'Inferenz-Anbieter auswählen';

  @override
  String get aiConfigSelectProviderTypeModalTitle => 'Anbietertyp auswählen';

  @override
  String get aiConfigUseReasoningFieldLabel => 'Schlussfolgerung verwenden';

  @override
  String aiConsumptionAttributionReference(String id) {
    return 'Zuordnung $id';
  }

  @override
  String aiConsumptionCallsLine(int count, int measured) {
    return 'KI-Aufrufe: $count · Impact gemessen bei $measured';
  }

  @override
  String aiConsumptionCostLine(String cost) {
    return 'Kosten: $cost';
  }

  @override
  String get aiConsumptionDurationLessThanMinute => 'Unter 1 Min.';

  @override
  String aiConsumptionDurationLine(String duration) {
    return 'Rechenzeit: $duration';
  }

  @override
  String aiConsumptionImpactLine(String energy, String carbon, String water) {
    return 'Impact: $energy · $carbon CO₂e · $water Wasser';
  }

  @override
  String aiConsumptionLedgerCap(int limit) {
    return 'Zeigt die neuesten $limit Aufrufe in diesem Zeitraum';
  }

  @override
  String get aiConsumptionLedgerTitle => 'Letzte Aufrufe';

  @override
  String get aiConsumptionMetricsNotReported => 'Nicht gemeldet';

  @override
  String aiConsumptionTokensLabel(String tokens) {
    return '$tokens Tokens';
  }

  @override
  String aiConsumptionTokensLine(String input, String output) {
    return 'Tokens: $input rein · $output raus';
  }

  @override
  String get aiConsumptionTypeAgentTurn => 'Agentendurchlauf';

  @override
  String get aiConsumptionTypeAudioSummary => 'Zusammenfassung';

  @override
  String get aiConsumptionTypeAudioTranscription => 'Transkription';

  @override
  String get aiConsumptionTypeEmbeddingIndexing => 'Embedding-Indexierung';

  @override
  String get aiConsumptionTypeImageAnalysis => 'Bildanalyse';

  @override
  String get aiConsumptionTypeImageGeneration => 'Bildgenerierung';

  @override
  String get aiConsumptionTypePromptGeneration => 'Prompt-Generierung';

  @override
  String get aiConsumptionTypeTextGeneration => 'Textgenerierung';

  @override
  String aiConsumptionWorkGroup(int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount Aufrufe',
      one: '1 Aufruf',
    );
    return 'KI-Arbeit · $_temp0';
  }

  @override
  String aiDeleteToastCascadeDescription(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Außerdem entfernt: $count Modelle ($names)',
      one: 'Außerdem entfernt: 1 Modell ($names)',
    );
    return '$_temp0';
  }

  @override
  String aiDeleteToastErrorTitle(String name) {
    return 'Löschen von $name fehlgeschlagen';
  }

  @override
  String get aiDeleteToastModelTitle => 'Modell gelöscht';

  @override
  String get aiDeleteToastProfileTitle => 'Profil gelöscht';

  @override
  String get aiDeleteToastPromptTitle => 'Prompt gelöscht';

  @override
  String get aiDeleteToastProviderTitle => 'Anbieter gelöscht';

  @override
  String get aiDeleteToastSkillTitle => 'Fähigkeit gelöscht';

  @override
  String get aiDeleteToastUndoAction => 'Rückgängig';

  @override
  String get aiFormCancel => 'Abbrechen';

  @override
  String get aiFormFixErrors => 'Bitte behebe die Fehler vor dem Speichern';

  @override
  String get aiFormNoChanges => 'Keine ungespeicherten Änderungen';

  @override
  String get aiImageAnalysisPickerDefaultBadge => 'Standard';

  @override
  String get aiImageAnalysisPickerTitle => 'Wähle ein Bildanalysemodell';

  @override
  String get aiImageGenerationPickerTitle => 'Wähle ein Bildgenerierungsmodell';

  @override
  String get aiImpactBreakdownBoth => 'Beide';

  @override
  String get aiImpactBreakdownCategory => 'Nach Kategorie';

  @override
  String get aiImpactBreakdownModel => 'Nach Modell';

  @override
  String get aiImpactCategoryTitle => 'Aufschlüsselung nach Kategorie';

  @override
  String get aiImpactChartHint =>
      'Tippe auf einen Balken für Aufrufe · auf eine Serie zum Isolieren';

  @override
  String get aiImpactChartShareCaption => 'Zusammensetzung über die Zeit';

  @override
  String get aiImpactChartShareSegment => 'Anteil';

  @override
  String aiImpactChartTitle(String metric) {
    return '$metric nach Kategorie';
  }

  @override
  String aiImpactChartTitleModel(String metric) {
    return '$metric nach Modell';
  }

  @override
  String get aiImpactCoverageNote =>
      'Energie, CO₂e und Kosten werden nur für Cloud-Modelle gemessen.';

  @override
  String get aiImpactEmptyBody =>
      'KI-Aufrufe aus deinen Aufgaben und Agenten erscheinen hier.';

  @override
  String get aiImpactEmptyTitle => 'Keine KI-Nutzung in diesem Zeitraum';

  @override
  String get aiImpactKpiCarbon => 'CO₂E';

  @override
  String get aiImpactKpiCost => 'KOSTEN';

  @override
  String aiImpactKpiDeltaBaseline(String period) {
    return 'ggü. $period';
  }

  @override
  String get aiImpactKpiEnergy => 'ENERGIE';

  @override
  String get aiImpactKpiRequests => 'ANFRAGEN';

  @override
  String get aiImpactKpiTokens => 'TOKENS';

  @override
  String get aiImpactLedgerClearFilter => 'Alle anzeigen';

  @override
  String get aiImpactLoadError =>
      'KI-Impact-Daten konnten nicht geladen werden';

  @override
  String get aiImpactLocationColumn => 'STANDORT';

  @override
  String get aiImpactLocationTitle => 'Impact nach Standort';

  @override
  String get aiImpactLocationUnknown => 'Unbekannt';

  @override
  String get aiImpactMetricCarbon => 'CO₂e';

  @override
  String get aiImpactMetricCost => 'Kosten';

  @override
  String get aiImpactMetricEnergy => 'Energie';

  @override
  String get aiImpactMetricRequests => 'Anfragen';

  @override
  String get aiImpactMetricTokens => 'Tokens';

  @override
  String aiImpactModelCallsLabel(String count) {
    return '$count Aufrufe';
  }

  @override
  String get aiImpactModelColumn => 'MODELL';

  @override
  String get aiImpactModelCostHeavy => 'kostenintensiv';

  @override
  String get aiImpactModelCoverageNote =>
      'Lokale Modelle sind in diesem Diagramm nicht enthalten.';

  @override
  String get aiImpactModelOther => 'Andere Modelle';

  @override
  String aiImpactModelRatePerMillion(String cost) {
    return '$cost/1 Mio. Tok.';
  }

  @override
  String get aiImpactModelTitle => 'Modellaufschlüsselung';

  @override
  String get aiImpactModelUnknown => 'Unbekanntes Modell';

  @override
  String get aiImpactRenewableColumn => 'ERNEUERBAR';

  @override
  String get aiImpactTitle => 'KI-Impact';

  @override
  String get aiInferenceErrorAuthenticationTitle =>
      'Authentifizierung fehlgeschlagen';

  @override
  String get aiInferenceErrorConnectionFailedTitle =>
      'Verbindung fehlgeschlagen';

  @override
  String get aiInferenceErrorInvalidRequestTitle => 'Ungültige Anfrage';

  @override
  String get aiInferenceErrorOutOfCreditSuggestion =>
      'Lade dein Guthaben bei diesem Anbieter auf oder wähle in den Einstellungen ein Modell eines anderen Anbieters.';

  @override
  String get aiInferenceErrorOutOfCreditTitle => 'Guthaben aufgebraucht';

  @override
  String get aiInferenceErrorRateLimitTitle => 'Ratenlimit überschritten';

  @override
  String get aiInferenceErrorRetryButton => 'Erneut versuchen';

  @override
  String get aiInferenceErrorServerTitle => 'Serverfehler';

  @override
  String get aiInferenceErrorSuggestionsTitle => 'Vorschläge:';

  @override
  String get aiInferenceErrorTimeoutTitle => 'Zeitüberschreitung';

  @override
  String get aiInferenceErrorUnknownTitle => 'Fehler';

  @override
  String get aiInternalsTitle => 'Agent-Details';

  @override
  String get aiModelCardDeleteTooltip => 'Modell löschen';

  @override
  String get aiModelPickerByProviderLabel => 'Anbieter wählen';

  @override
  String get aiModelPickerCurrentDefaultLabel => 'Aktueller Standard';

  @override
  String aiModelPickerProviderModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Modelle',
      one: '1 Modell',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchBannerCta => 'Modelle ansehen';

  @override
  String aiModelWatchBannerHeadline(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$provider hat $count neue Modelle',
      one: '$provider hat ein neues Modell',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerMoreModels(int count, String models) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$models und $count weitere',
      one: '$models und 1 weiteres',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerSemanticLabel(String providerName) {
    return 'Banner zu neuen Modellen von $providerName';
  }

  @override
  String get aiModelWatchMarkSeenButton => 'Als gesehen markieren';

  @override
  String get aiModelWatchNewBadge => 'Neu';

  @override
  String aiModelWatchNewModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Modelle',
      one: '1 neues Modell',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchToggleSubtitle =>
      'Lotti sieht alle paar Stunden in die Modellliste dieses Anbieters und sagt dir Bescheid, wenn ein Modell auftaucht, das vorher nicht dabei war.';

  @override
  String get aiModelWatchToggleTitle => 'Über neue Modelle informieren';

  @override
  String get aiOllamaInstallButton => 'Installieren';

  @override
  String get aiOllamaInstallCommandHint =>
      'Führe zum Installieren diesen Befehl im Terminal aus:';

  @override
  String get aiOllamaInstallDiskFull =>
      'Der Speicher ist voll. Gib etwas Platz frei und versuche es erneut.';

  @override
  String aiOllamaInstallFailed(String error) {
    return 'Installation fehlgeschlagen: $error';
  }

  @override
  String get aiOllamaInstallGeneric =>
      'Etwas ist schiefgelaufen. Prüfe deine Ollama-Installation und versuche es erneut.';

  @override
  String get aiOllamaInstalling => 'Modell wird installiert…';

  @override
  String get aiOllamaInstallModelNotFound =>
      'Das Modell wurde in der Ollama-Bibliothek nicht gefunden.';

  @override
  String get aiOllamaInstallQuestion => 'Jetzt aus Lotti installieren?';

  @override
  String get aiOllamaInstallServerUnreachable =>
      'Der Ollama-Server ist nicht erreichbar. Läuft er?';

  @override
  String aiOllamaInstallStartFailed(int status) {
    return 'Ollama konnte den Download nicht starten (HTTP $status).';
  }

  @override
  String get aiOllamaInstallTimedOut =>
      'Der Download hat zu lange gedauert. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String aiOllamaModelInstalledSuccessfully(String modelName) {
    return 'Modell \"$modelName\" erfolgreich installiert!';
  }

  @override
  String aiOllamaModelNotInstalledMessage(String model) {
    return 'Das Modell „$model“ ist nicht installiert.';
  }

  @override
  String get aiOllamaModelNotInstalledTitle => 'Modell nicht installiert';

  @override
  String get aiOllamaProviderMissing =>
      'Kein Ollama-Anbieter eingerichtet. Füge einen in den Einstellungen hinzu.';

  @override
  String get aiPickProviderBadgeDesktopOnly => 'NUR DESKTOP';

  @override
  String get aiPickProviderBadgeNew => 'NEU';

  @override
  String get aiPickProviderBadgeRecommended => 'EMPFOHLEN';

  @override
  String get aiPickProviderContinueButton => 'Weiter';

  @override
  String get aiPickProviderDontShowAgainButton => 'Nicht mehr anzeigen';

  @override
  String get aiPickProviderFooterHint =>
      'Du kannst später in Einstellungen → KI weitere Anbieter hinzufügen. Dein API-Schlüssel wird lokal gespeichert.';

  @override
  String get aiPickProviderModalTitle => 'KI-Funktionen einrichten';

  @override
  String get aiPickProviderSubtitle =>
      'Wähl einen Anbieter zum Loslegen. Wir richten Modelle und ein Startprofil automatisch für dich ein.';

  @override
  String get aiProfileCardInUseBadge => 'In Benutzung';

  @override
  String get aiProfileModelPickerSearchHint => 'Modelle suchen…';

  @override
  String get aiProfileSlotModelMissing => 'fehlt';

  @override
  String get aiProviderAlibabaName => 'Alibaba Cloud (Qwen)';

  @override
  String get aiProviderAnthropicName => 'Anthropic Claude';

  @override
  String get aiProviderCardDraftBadge => 'ENTWURF';

  @override
  String get aiProviderCardFixButton => 'Beheben';

  @override
  String aiProviderCardModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Modelle',
      one: '1 Modell',
    );
    return '$_temp0';
  }

  @override
  String aiProviderCardModelCountWithLastUsed(int count, String lastUsed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Modelle · zuletzt verwendet $lastUsed',
      one: '1 Modell · zuletzt verwendet $lastUsed',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardOllamaHint => 'Stelle sicher, dass Ollama läuft';

  @override
  String aiProviderCardStatusConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verbunden · $count Modelle',
      one: 'Verbunden · 1 Modell',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardStatusConnectedShort => 'Verbunden';

  @override
  String get aiProviderCardStatusInvalidKey => 'Ungültiger Schlüssel';

  @override
  String get aiProviderCardStatusOffline =>
      'Offline · Stelle sicher, dass Ollama läuft';

  @override
  String get aiProviderCardStatusOfflineShort => 'Offline';

  @override
  String get aiProviderConnectBackToProviders => 'Zurück zu den Anbietern';

  @override
  String get aiProviderConnectBreadcrumbAdd => 'Anbieter hinzufügen';

  @override
  String get aiProviderConnectFieldBaseUrlHint =>
      'Leer lassen, um den offiziellen Endpunkt zu verwenden';

  @override
  String get aiProviderConnectFieldBaseUrlLabelOptional =>
      'Basis-URL (optional)';

  @override
  String get aiProviderConnectFieldBaseUrlPlaceholder =>
      'https://api.example.com';

  @override
  String get aiProviderConnectFieldDisplayNameHint =>
      'Wird in deiner Anbieterliste angezeigt';

  @override
  String get aiProviderConnectionCheckingLabel =>
      'Schlüssel wird geprüft, verfügbare Modelle werden geladen…';

  @override
  String aiProviderConnectionFailedBadResponseDetail(String type) {
    return 'Unerwartete Antwortform: $type';
  }

  @override
  String aiProviderConnectionFailedHttpDetail(int status, String message) {
    return 'HTTP $status · $message';
  }

  @override
  String get aiProviderConnectionFailedInvalidBaseUrlDetail =>
      'Die Basis-URL muss ein http(s)-Schema und einen Host enthalten (z. B. https://api.example.com)';

  @override
  String aiProviderConnectionFailedNetworkDetail(String message) {
    return '$message';
  }

  @override
  String get aiProviderConnectionFailedTimeoutDetail =>
      'Zeitüberschreitung bei der Anfrage';

  @override
  String aiProviderConnectionFailedTitle(String providerName) {
    return '$providerName ist nicht erreichbar. Prüfe den Schlüssel oder dein Netzwerk.';
  }

  @override
  String get aiProviderConnectionRetestButton => 'Erneut testen';

  @override
  String get aiProviderConnectionRetryButton => 'Erneut versuchen';

  @override
  String aiProviderConnectionVerifiedSubtitle(int count, int ms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Modelle für dein Konto verfügbar · Antwort in $ms ms',
      one: '1 Modell für dein Konto verfügbar · Antwort in $ms ms',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderConnectionVerifiedTitle => 'Verbindung bestätigt';

  @override
  String aiProviderConnectKeyHelperLink(String url) {
    return 'Schlüssel holen auf $url';
  }

  @override
  String get aiProviderConnectKeyHiddenLabel => 'Verborgen';

  @override
  String get aiProviderConnectKeyPrivacyHint =>
      'Dein API-Schlüssel verlässt nie dein Gerät.';

  @override
  String aiProviderConnectPageTitle(String providerName) {
    return '$providerName verbinden';
  }

  @override
  String get aiProviderConnectSaveAndContinue => 'Speichern und fortfahren';

  @override
  String get aiProviderConnectSaveAsDraft => 'Als Entwurf speichern';

  @override
  String get aiProviderConnectSavedAsDraftToast => 'Als Entwurf gespeichert';

  @override
  String get aiProviderConnectStepChoose => 'Anbieter wählen';

  @override
  String get aiProviderConnectStepConnect => 'Verbinden';

  @override
  String get aiProviderConnectStepReview => 'Überprüfen';

  @override
  String get aiProviderDetailAddModelButton => 'Modell hinzufügen';

  @override
  String get aiProviderDetailApiKeyLabel => 'API-Schlüssel';

  @override
  String get aiProviderDetailBackTooltip => 'Zurück';

  @override
  String get aiProviderDetailBaseUrlLabel => 'Basis-URL';

  @override
  String get aiProviderDetailConnectionTitle => 'Verbindung';

  @override
  String get aiProviderDetailDangerZoneTitle => 'Gefahrenzone';

  @override
  String get aiProviderDetailDisplayNameLabel => 'Anzeigename';

  @override
  String get aiProviderDetailEditButton => 'Bearbeiten';

  @override
  String get aiProviderDetailEditTooltip => 'Anbieter bearbeiten';

  @override
  String get aiProviderDetailLoadError =>
      'Anbieter konnte nicht geladen werden. Versuche es erneut über die KI-Einstellungen.';

  @override
  String get aiProviderDetailMissingMessage =>
      'Dieser Anbieter ist nicht mehr verfügbar.';

  @override
  String aiProviderDetailModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modelle · $count',
      one: 'Modelle · 1',
      zero: 'Modelle',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderDetailNoModelsMessage =>
      'Noch keine Modelle. Füge eines hinzu, um diesen Anbieter zu nutzen.';

  @override
  String get aiProviderDetailPageTitle => 'Anbieter-Details';

  @override
  String get aiProviderDetailProfilesUsingTitle =>
      'Profile, die diesen Anbieter nutzen';

  @override
  String get aiProviderDetailRemoveButton => 'Anbieter entfernen';

  @override
  String get aiProviderDetailRemoveDescription =>
      'Löscht den Anbieter und alle Modelle, die ihn nutzen. Das lässt sich nicht rückgängig machen.';

  @override
  String get aiProviderDetailRemoveTitle => 'Diesen Anbieter entfernen';

  @override
  String get aiProviderDetailValueUnset => 'Nicht gesetzt';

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
  String get aiProviderSherpaName => 'sherpa-onnx (auf dem Gerät)';

  @override
  String get aiProviderTaglineAlibaba =>
      'Qwen-Modelle · multimodal · langer Kontext';

  @override
  String get aiProviderTaglineAnthropic => 'Claude-Familie · langer Kontext';

  @override
  String get aiProviderTaglineElevenLabs => 'Natürliche Stimmen zum Vorlesen';

  @override
  String get aiProviderTaglineGemini => 'Multimodal · Audiotranskription';

  @override
  String get aiProviderTaglineMelious =>
      'EU-gehostet · dynamischer Katalog · Eco-Routing';

  @override
  String get aiProviderTaglineOllama => 'Läuft lokal · keine Cloud-Aufrufe';

  @override
  String get aiProviderTaglineOmlx => 'Lokale MLX-Inferenz · OpenAI-kompatibel';

  @override
  String get aiProviderTaglineOpenAi => 'GPT-Familie · Vision + Reasoning';

  @override
  String get aiProviderTinyAsrName => 'TinyASR (auf dem Gerät)';

  @override
  String get aiProviderUnknownName => 'KI-Anbieter';

  @override
  String get aiProviderVoxtralName => 'Voxtral (lokal)';

  @override
  String get aiProviderWhisperName => 'Whisper (lokal)';

  @override
  String get aiResponseDeleteCancel => 'Abbrechen';

  @override
  String get aiResponseDeleteConfirm => 'Löschen';

  @override
  String get aiResponseDeleteError =>
      'KI-Antwort konnte nicht gelöscht werden. Bitte versuche es erneut.';

  @override
  String get aiResponseDeleteTitle => 'KI-Antwort löschen';

  @override
  String get aiResponseDeleteWarning =>
      'Möchtest du diese KI-Antwort wirklich löschen? Dies kann nicht rückgängig gemacht werden.';

  @override
  String get aiResponseShowLess => 'Weniger anzeigen';

  @override
  String get aiResponseShowMore => 'Mehr anzeigen';

  @override
  String get aiRunningActivityOpenProgress => 'KI-Fortschritt anzeigen';

  @override
  String get aiRunningAnalyzingImage => 'Bild wird analysiert';

  @override
  String get aiRunningGeneratingImage => 'Bild wird erzeugt';

  @override
  String get aiRunningSummarizingRecording => 'Aufnahme wird zusammengefasst';

  @override
  String get aiRunningTranscribingAudio => 'Audio wird transkribiert';

  @override
  String get aiRunningWorking => 'KI arbeitet';

  @override
  String get aiRunningWritingPrompt => 'Prompt wird geschrieben';

  @override
  String get aiSettingsAddedLabel => 'Hinzugefügt';

  @override
  String get aiSettingsAddModelButton => 'Modell hinzufügen';

  @override
  String get aiSettingsAddModelErrorDescription =>
      'Beim Hinzufügen des Modells ist etwas schiefgelaufen. Bitte versuche es erneut.';

  @override
  String get aiSettingsAddModelErrorTitle =>
      'Modell konnte nicht hinzugefügt werden';

  @override
  String get aiSettingsAddModelTooltip =>
      'Dieses Modell zu deinem Anbieter hinzufügen';

  @override
  String get aiSettingsAddProfileButton => 'Profil hinzufügen';

  @override
  String get aiSettingsAddProviderButton => 'Anbieter hinzufügen';

  @override
  String get aiSettingsAddSkillButton => 'Schreib-Skill hinzufügen';

  @override
  String get aiSettingsAgentWakeConcurrencyDescription =>
      'Wähle, wie viele verschiedene Agenten gleichzeitig Inferenz ausführen dürfen. Höhere Werte liefern schnellere Antworten, beanspruchen aber mehr Kapazität beim Anbieter und auf deinem Gerät.';

  @override
  String get aiSettingsAgentWakeConcurrencyLabel =>
      'Parallele Agenten-Aktivierungen';

  @override
  String get aiSettingsClearAllFiltersTooltip => 'Alle Filter zurücksetzen';

  @override
  String get aiSettingsClearFiltersButton => 'Löschen';

  @override
  String get aiSettingsCounterModels => 'Modelle';

  @override
  String get aiSettingsCounterProfiles => 'Profile';

  @override
  String get aiSettingsCounterProviders => 'Anbieter';

  @override
  String get aiSettingsDefaultProfileDescription =>
      'Ersatzprofil für Agenten ohne konfigurierte Inferenz auf diesem Gerät.';

  @override
  String get aiSettingsDefaultWakeCadenceDescription =>
      'Wie oft sich Aufgaben-Assistenten von selbst aktualisieren, wenn weder die Aufgabe noch ihre Kategorie es festlegt. „Höchstens stündlich“ aktualisiert trotzdem sofort nach einer Aufnahme, einem gestoppten Timer oder einer erledigten Aufgabe und innerhalb einer Minute nach einem Bild.';

  @override
  String get aiSettingsEmptyDescription =>
      'Füge einen hinzu, um Transkription, Bilderkennung, Bildgenerierung und semantische Suche freizuschalten.';

  @override
  String get aiSettingsEmptyTitle => 'Noch keine Anbieter';

  @override
  String aiSettingsFilterByCapabilityTooltip(String capability) {
    return 'Nach Fähigkeit $capability filtern';
  }

  @override
  String aiSettingsFilterByProviderTooltip(String provider) {
    return 'Nach $provider filtern';
  }

  @override
  String get aiSettingsFilterByReasoningTooltip =>
      'Nach Schlussfolgerungsfähigkeit filtern';

  @override
  String get aiSettingsFtueBannerDescription =>
      'Dauert etwa eine Minute. Lotti richtet Modelle und ein Startprofil für dich ein.';

  @override
  String get aiSettingsFtueBannerStartButton => 'Einrichtung starten';

  @override
  String get aiSettingsFtueBannerTitle =>
      'Füge deinen ersten KI-Anbieter hinzu';

  @override
  String get aiSettingsModalityAudio => 'Audio';

  @override
  String get aiSettingsModalityText => 'Text';

  @override
  String get aiSettingsModalityVision => 'Bild';

  @override
  String get aiSettingsNoDefaultProfile => 'Kein Standardprofil';

  @override
  String get aiSettingsNoModelsConfigured => 'Keine KI-Modelle konfiguriert';

  @override
  String get aiSettingsNoProvidersConfigured =>
      'Keine KI-Anbieter konfiguriert';

  @override
  String get aiSettingsPageLead =>
      'Richte KI-Anbieter ein, die Modelle, die Lotti nutzen kann, und die Inferenzprofile, die entscheiden, welches Modell welche Aufgabe übernimmt.';

  @override
  String get aiSettingsPageTitle => 'KI-Einstellungen';

  @override
  String get aiSettingsReasoningLabel => 'Schlussfolgerung';

  @override
  String get aiSettingsRemoveModelTooltip =>
      'Dieses Modell von deinem Anbieter entfernen';

  @override
  String get aiSettingsSearchHint => 'KI-Einstellungen durchsuchen';

  @override
  String get aiSettingsSearchHintShort => 'Suchen';

  @override
  String get aiSettingsTabModels => 'Modelle';

  @override
  String get aiSettingsTabProfiles => 'Profile';

  @override
  String get aiSettingsTabProviders => 'Anbieter';

  @override
  String get aiSettingsTabSkills => 'Schreib-Skills';

  @override
  String get aiSetupPreviewAcceptButton => 'Übernehmen & abschließen';

  @override
  String get aiSetupPreviewAlreadyAddedSectionLabel => 'Bereits hinzugefügt';

  @override
  String aiSetupPreviewCategoryFooter(String categoryName) {
    return 'Richte Testkategorie $categoryName ein, um es auszuprobieren.';
  }

  @override
  String aiSetupPreviewConnectedHeader(String providerName) {
    return '$providerName verbunden';
  }

  @override
  String get aiSetupPreviewCustomizeButton => 'Anpassen';

  @override
  String get aiSetupPreviewLead =>
      'Sieh dir an, was Lotti hinzufügen wird. Hake ab, was du nicht möchtest — du kannst es später jederzeit manuell einrichten.';

  @override
  String get aiSetupPreviewLiveBadge => 'Live';

  @override
  String aiSetupPreviewModalTitle(String providerName) {
    return 'Einrichtung $providerName';
  }

  @override
  String get aiSetupPreviewModelsSectionLabel => 'Modelle';

  @override
  String get aiSetupPreviewProfileSectionLabel => 'Inferenzprofil';

  @override
  String get aiSetupPreviewProfileSetActiveBadge => 'Aktiv setzen';

  @override
  String aiSetupResultBulletCategoryCreated(String categoryName) {
    return 'Testkategorie $categoryName eingerichtet';
  }

  @override
  String aiSetupResultBulletCategoryReused(String categoryName) {
    return 'Vorhandene Testkategorie $categoryName wird wiederverwendet';
  }

  @override
  String aiSetupResultBulletModels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Modelle eingerichtet',
      one: '1 Modell eingerichtet',
    );
    return '$_temp0';
  }

  @override
  String aiSetupResultBulletProfile(String profileName) {
    return 'Inferenzprofil $profileName erstellt';
  }

  @override
  String aiSetupResultErrorsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Probleme',
      one: '1 Problem',
    );
    return '$_temp0 bei der Einrichtung';
  }

  @override
  String aiSetupResultHeader(String providerName) {
    return '$providerName ist verbunden';
  }

  @override
  String aiSetupResultKnownModelsMissing(String providerName) {
    return 'Erforderliche Modellkonfigurationen für $providerName konnten nicht gefunden werden';
  }

  @override
  String get aiSetupResultLead =>
      'Wir haben alles für dich eingerichtet. Die KI-Funktionen stehen in deinem Journal bereit.';

  @override
  String aiSetupResultModalTitle(String providerName) {
    return '$providerName bereit';
  }

  @override
  String get aiSetupResultStartUsingButton => 'KI verwenden';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Erstellt optimierte Modelle, Prompts und eine Testkategorie';

  @override
  String aiSetupWizardDescription(String providerName) {
    return 'Modelle, Prompts und Testkategorie für $providerName einrichten oder aktualisieren';
  }

  @override
  String get aiSetupWizardRunButton => 'Einrichtung starten';

  @override
  String get aiSetupWizardRunLabel => 'Einrichtungsassistent ausführen';

  @override
  String get aiSetupWizardRunningButton => 'Wird ausgeführt...';

  @override
  String get aiSetupWizardSafeToRunMultiple =>
      'Kann mehrfach ausgeführt werden - vorhandene Elemente werden beibehalten';

  @override
  String get aiSetupWizardTitle => 'KI-Einrichtungsassistent';

  @override
  String get aiSkillNoProfileConfigured =>
      'Für diesen Eintrag ist kein KI-Profil eingerichtet, deshalb konnte nichts laufen.';

  @override
  String get aiSummaryLoadFailed =>
      'Der Agent dieser Aufgabe konnte nicht geladen werden';

  @override
  String get aiSummaryPlayTooltip => 'Zusammenfassung vorlesen';

  @override
  String get aiSummaryPreparingTooltip => 'Audio wird vorbereitet';

  @override
  String get aiSummaryRetry => 'Erneut versuchen';

  @override
  String get aiSummarySpeakTooltip => 'Zusammenfassung lokal vorlesen';

  @override
  String get aiSummaryStopTooltip => 'Stopp';

  @override
  String get aiSummaryThinkingLabel => 'Denkt nach …';

  @override
  String get aiSummaryTtsUnavailable => 'Sprachausgabe ist nicht verfügbar';

  @override
  String get aiTaskSummaryTitle => 'KI-Aufgabenzusammenfassung';

  @override
  String get aiTranscriptionNoModelConfigured =>
      'Es ist noch kein Spracherkennungsmodell eingerichtet, deshalb konnte diese Aufnahme nicht transkribiert werden. Richte eins in den KI-Einstellungen ein und tippe dann auf Wiederholen.';

  @override
  String get aiTranscriptionPickerDefaultBadge => 'Standard';

  @override
  String get aiTranscriptionPickerTitle => 'Wähle ein Transkriptionsmodell';

  @override
  String get apiKeyAddPageTitle => 'Anbieter hinzufügen';

  @override
  String get apiKeyAuthenticationDescription => 'Sichere deine API-Verbindung';

  @override
  String get apiKeyAuthenticationTitle => 'Authentifizierung';

  @override
  String get apiKeyAvailableModelsDescription =>
      'Vorkonfigurierte Modelle für diesen Anbieter schnell hinzufügen';

  @override
  String get apiKeyAvailableModelsTitle => 'Verfügbare Modelle';

  @override
  String get apiKeyBaseUrlLabel => 'Basis-URL';

  @override
  String get apiKeyDisplayNameHint => 'Gib einen Anzeigenamen ein';

  @override
  String get apiKeyDisplayNameLabel => 'Anzeigename';

  @override
  String get apiKeyDynamicModelsDescription =>
      'Durchsuche den Live-Modellkatalog dieses Anbieters und füge jedes Modell hinzu';

  @override
  String get apiKeyEditGoBackButton => 'Zurück';

  @override
  String get apiKeyEditLoadError =>
      'API-Schlüssel-Konfiguration konnte nicht geladen werden';

  @override
  String get apiKeyEditLoadErrorRetry =>
      'Bitte versuche es erneut oder kontaktiere den Support';

  @override
  String get apiKeyEditPageTitle => 'Anbieter bearbeiten';

  @override
  String get apiKeyHideTooltip => 'API-Schlüssel ausblenden';

  @override
  String get apiKeyInputHint => 'Gib deinen API-Schlüssel ein';

  @override
  String get apiKeyInputLabel => 'API-Schlüssel';

  @override
  String apiKeyKnownModelInputLabel(String modalities) {
    return 'Eingabe: $modalities';
  }

  @override
  String apiKeyKnownModelOutputLabel(String modalities) {
    return 'Ausgabe: $modalities';
  }

  @override
  String get apiKeyProviderConfigDescription =>
      'Konfiguriere die Einstellungen deines KI-Inferenzanbieters';

  @override
  String get apiKeyProviderConfigTitle => 'Anbieterkonfiguration';

  @override
  String get apiKeyProviderTypeHint => 'Anbietertyp auswählen';

  @override
  String get apiKeyProviderTypeLabel => 'Anbietertyp';

  @override
  String get apiKeyShowTooltip => 'API-Schlüssel anzeigen';

  @override
  String get appClosingMessage => 'Alles wird gespeichert. Einen Moment noch.';

  @override
  String get appClosingTitle => 'Lotti wird geschlossen…';

  @override
  String get audioPlayerPause => 'Audio pausieren';

  @override
  String get audioPlayerPlay => 'Audio abspielen';

  @override
  String audioPlayerPosition(String current, String total) {
    return '$current von $total';
  }

  @override
  String get audioPlayerSeekHint =>
      'Wische zum Spulen nach oben oder unten; tippe oder ziehe zum Navigieren.';

  @override
  String audioPlayerSpeed(String speed) {
    return 'Wiedergabegeschwindigkeit, $speed';
  }

  @override
  String get audioPlayerTimeline => 'Audio-Zeitleiste';

  @override
  String get audioPlayerWaveform => 'Audio-Wellenform';

  @override
  String get audioRecordingDiscardDialogBody =>
      'Diese Aufnahme wird gelöscht. Es wird kein Audioeintrag, Transkript oder Aufgaben-Zusammenfassung erstellt.';

  @override
  String get audioRecordingDiscardDialogCancel => 'Weiter aufnehmen';

  @override
  String get audioRecordingDiscardDialogConfirm => 'Verwerfen';

  @override
  String get audioRecordingDiscardDialogTitle => 'Aufnahme verwerfen?';

  @override
  String get audioRecordingLive => 'Aufnahme gestartet';

  @override
  String get audioRecordingPause => 'Pause';

  @override
  String get audioRecordingResume => 'Fortsetzen';

  @override
  String get audioRecordings => 'Audioaufnahmen';

  @override
  String get audioRecordingStop => 'Stopp';

  @override
  String get avatarCropHint =>
      'Ziehen zum Verschieben · Zusammenziehen zum Zoomen';

  @override
  String get avatarCropPreviewLabel => 'So sieht es in der Liste aus';

  @override
  String get avatarCropTitle => 'Gesicht wählen';

  @override
  String get avatarCropUse => 'Foto verwenden';

  @override
  String backfillAdvancedRecoveryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aktionen',
      one: '1 Aktion',
    );
    return '$_temp0';
  }

  @override
  String get backfillAdvancedRecoveryTitle => 'Erweiterte Wiederherstellung';

  @override
  String get backfillAskPeersConfirmAccept => 'Peers fragen';

  @override
  String backfillAskPeersConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Setzt alle $count unlösbaren Sequenzlog-Einträge zurück auf fehlend, damit der reguläre Backfill-Sweep Peers erneut fragt. Peers, die die Daten noch haben, antworten; wirklich nicht wiederherstellbare Einträge werden nach dem 7-Tage-Schonfenster erneut zurückgezogen.',
      one: 'Setzt 1 unlösbaren Sequenzlog-Eintrag zurück auf fehlend, damit der reguläre Backfill-Sweep Peers erneut fragt. Peers, die die Daten noch haben, antworten; wirklich nicht wiederherstellbare Einträge werden nach dem 7-Tage-Schonfenster erneut zurückgezogen.',
    );
    return '$_temp0';
  }

  @override
  String get backfillAskPeersConfirmTitle =>
      'Peers erneut nach unlösbaren Einträgen fragen?';

  @override
  String get backfillAskPeersDescription =>
      'Setzt jeden unlösbaren Sequenzlog-Eintrag zurück auf fehlend und lässt den regulären Backfill-Sweep Peers erneut fragen.';

  @override
  String get backfillAskPeersProcessing => 'Wird wiedereröffnet…';

  @override
  String get backfillAskPeersTitle => 'Peers nach unlösbaren Einträgen fragen';

  @override
  String backfillAskPeersTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Peers nach $count Einträgen fragen',
      one: 'Peers nach 1 Eintrag fragen',
    );
    return '$_temp0';
  }

  @override
  String get backfillCatchUpDescription =>
      'Fordere fehlende Einträge der letzten Zeit jetzt von Peers an.';

  @override
  String get backfillClocksDescription =>
      'Versieh Einstellungsdefinitionen (Kategorien, Labels, Gewohnheiten, Dashboards, Messgrößen und Wörterbuchbegriffe), Eintragsverknüpfungen, Agenten-Entitäten und Agenten-Verknüpfungen, die ohne Vektoruhr gespeichert wurden, nachträglich mit einer, damit deine anderen Geräte sie einordnen und empfangen können. Es reicht, das auf einem Gerät auszuführen.';

  @override
  String get backfillClocksFailed =>
      'Vektoruhren konnten nicht repariert werden';

  @override
  String get backfillClocksTitle => 'Vektoruhren';

  @override
  String get backfillClocksTrigger => 'Vektoruhren reparieren';

  @override
  String backfillDevicesMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Geräte-IDs',
      one: '1 Geräte-ID',
    );
    return '$_temp0';
  }

  @override
  String get backfillManualDescription =>
      'Alle fehlenden Einträge unabhängig vom Alter anfordern. Nutze dies zur Wiederherstellung älterer Synchronisierungslücken.';

  @override
  String get backfillManualProcessing => 'Verarbeitung...';

  @override
  String get backfillManualTitle => 'Manuelle Nachfüllung';

  @override
  String get backfillManualTrigger => 'Fehlende Einträge anfordern';

  @override
  String get backfillRecordsAgentEntities => 'Agenten-Entitäten';

  @override
  String get backfillRecordsAgentLinks => 'Agenten-Verknüpfungen';

  @override
  String get backfillRecordsAiConfigs => 'KI-Einstellungen';

  @override
  String get backfillRecordsConsumptionEvents => 'KI-Nutzungsereignisse';

  @override
  String get backfillRecordsDefinitions => 'Einstellungsdefinitionen';

  @override
  String get backfillRecordsEmbeddingVectors => 'Einbettungen';

  @override
  String get backfillRecordsEmbeddingVectorsHeld => 'Wartende Einbettungen';

  @override
  String get backfillRecordsEntryLinks => 'Eintragsverknüpfungen';

  @override
  String get backfillRecordsHint =>
      'Gelöschte eingeschlossen. Synchrone Geräte zeigen hier dieselben Zahlen; die erfassten Zähler können sich zwischen ihnen unterscheiden.';

  @override
  String get backfillRecordsJournal => 'Journaleinträge';

  @override
  String get backfillRecordsNotifications => 'Benachrichtigungen';

  @override
  String get backfillRecordsTitle => 'Einträge auf diesem Gerät';

  @override
  String get backfillReRequestDescription =>
      'Einträge erneut anfordern, die angefordert aber nie empfangen wurden. Nutze dies bei hängenden Antworten.';

  @override
  String get backfillReRequestProcessing => 'Erneut anfordern...';

  @override
  String get backfillReRequestTitle => 'Ausstehende erneut anfordern';

  @override
  String get backfillReRequestTrigger =>
      'Ausstehende Einträge erneut anfordern';

  @override
  String get backfillResetUnresolvableDescription =>
      'Setze als unlösbar markierte Einträge auf fehlend zurück, damit sie erneut angefordert werden können. Verwende dies nach der Sequenzlog-Neubefüllung.';

  @override
  String get backfillResetUnresolvableProcessing => 'Wird zurückgesetzt...';

  @override
  String get backfillResetUnresolvableTitle => 'Unlösbare zurücksetzen';

  @override
  String get backfillResetUnresolvableTrigger =>
      'Unlösbare Einträge zurücksetzen';

  @override
  String get backfillRetireStuckConfirmAccept => 'Jetzt zurückziehen';

  @override
  String backfillRetireStuckConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Markiert $count aktuell offene (fehlende oder angeforderte) Sequenzlog-Einträge als unlösbar. Nutze dies, um den Watermark zu entsperren, wenn Einträge bereits eine Weile feststecken, ohne dass das 7-Tage-Schonfenster abgelaufen ist. Einträge können später wiederhergestellt werden, wenn ihre Nutzdaten mit gültiger Vector Clock auf der Festplatte ankommen.',
      one: 'Markiert 1 aktuell offenen (fehlenden oder angeforderten) Sequenzlog-Eintrag als unlösbar. Nutze dies, um den Watermark zu entsperren, wenn Einträge bereits eine Weile feststecken, ohne dass das 7-Tage-Schonfenster abgelaufen ist. Einträge können später wiederhergestellt werden, wenn ihre Nutzdaten mit gültiger Vector Clock auf der Festplatte ankommen.',
    );
    return '$_temp0';
  }

  @override
  String get backfillRetireStuckConfirmTitle =>
      'Festsitzende Einträge jetzt zurückziehen?';

  @override
  String get backfillRetireStuckDescription =>
      'Setzt jeden aktuell offenen fehlenden oder angeforderten Sequenzlog-Eintrag auf unlösbar. Überspringt das 7-Tage-Schonfenster — verwende dies nur für festsitzende Einträge, die den Watermark blockieren.';

  @override
  String get backfillRetireStuckProcessing => 'Wird zurückgezogen…';

  @override
  String get backfillRetireStuckTitle => 'Festsitzende Einträge zurückziehen';

  @override
  String backfillRetireStuckTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count festsitzende Einträge zurückziehen',
      one: '1 festsitzenden Eintrag zurückziehen',
    );
    return '$_temp0';
  }

  @override
  String get backfillStatsBackfilled => 'Nachgefüllt';

  @override
  String get backfillStatsBurned => 'Entwertet';

  @override
  String get backfillStatsByDevice => 'Erfasste Zähler nach Gerät';

  @override
  String get backfillStatsDeleted => 'Gelöscht';

  @override
  String get backfillStatsMissing => 'Fehlend';

  @override
  String get backfillStatsNoData => 'Keine Synchronisierungsdaten verfügbar';

  @override
  String get backfillStatsReceived => 'Empfangen';

  @override
  String get backfillStatsRefresh => 'Statistiken aktualisieren';

  @override
  String get backfillStatsRequested => 'Angefordert';

  @override
  String get backfillStatsSkipped => 'Übersprungen';

  @override
  String backfillStatsThisDevice(String name) {
    return '$name (dieses Gerät)';
  }

  @override
  String get backfillStatsTitle => 'Synchronisierungsstatistiken';

  @override
  String get backfillStatsTrackedCounters => 'Erfasste Zähler';

  @override
  String get backfillStatsUnresolvable => 'Nicht auflösbar';

  @override
  String get backfillStatusInboundQueue => 'Eingangswarteschlange';

  @override
  String get backfillStatusMissing => 'Fehlend';

  @override
  String get backfillToggleDescription =>
      'Fordert fehlende Einträge der letzten 24 Stunden an.';

  @override
  String get backfillToggleTitle => 'Automatische Nachfüllung';

  @override
  String get basicSettings => 'Grundeinstellungen';

  @override
  String get calendarHasPlanLabel => 'Hat einen Plan';

  @override
  String get calendarTodayLabel => 'Heute';

  @override
  String get cancelButton => 'Abbrechen';

  @override
  String get categoryActiveDescription =>
      'Inaktive Kategorien erscheinen nicht in Auswahllisten';

  @override
  String get categoryActiveSwitchDescription => 'Für neue Einträge wählbar';

  @override
  String get categoryAgentWakeCadenceDescription =>
      'Gilt für jede Aufgabe dieser Kategorie ohne eigenen Rhythmus, auch für bestehende Aufgaben.';

  @override
  String get categoryAiDefaultsDescription =>
      'Standard-KI-Profil und Agenten-Vorlage für neue Aufgaben in dieser Kategorie festlegen';

  @override
  String get categoryAiDefaultsTitle => 'KI-Standardwerte';

  @override
  String get categoryAutomaticAgentWakesDescription =>
      'Lass den Assistenten in dieser Kategorie sich selbst aktualisieren, wenn sich eine Aufgabe ändert. Gilt für neue Aufgaben; bestehende behalten ihre eigene Einstellung.';

  @override
  String get categoryAutomaticAgentWakesLabel => 'Assistent automatisch wecken';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Neue Audioaufnahmen und Bilder in dieser Kategorie automatisch auswerten, Pull-Requests zusammenfassen und von dir bearbeitete Dokumente beschreiben';

  @override
  String get categoryAutomaticInferenceLabel => 'Automatische Inferenz';

  @override
  String get categoryCreationError =>
      'Kategorie konnte nicht erstellt werden. Bitte versuche es erneut.';

  @override
  String get categoryCrumbMovedOut => 'Ohne Kategorie';

  @override
  String categoryCrumbMovedTo(String category) {
    return 'Jetzt in $category';
  }

  @override
  String get categoryDayPlanDescription =>
      'Diese Kategorie für die Auswahl im Tagesplan verfügbar machen';

  @override
  String get categoryDayPlanLabel => 'Tagesplanung';

  @override
  String get categoryDefaultEventTemplateHint => 'Vorlage auswählen…';

  @override
  String get categoryDefaultEventTemplateLabel =>
      'Standard-Ereignis-Agenten-Vorlage';

  @override
  String get categoryDefaultLanguageDescription =>
      'Standardsprache für Aufgaben in dieser Kategorie festlegen';

  @override
  String get categoryDefaultProfileHint => 'Profil auswählen…';

  @override
  String get categoryDefaultTemplateHint => 'Vorlage auswählen…';

  @override
  String get categoryDefaultTemplateLabel => 'Standard-Agenten-Vorlage';

  @override
  String get categoryDeleteConfirm => 'Ja, diese Kategorie löschen';

  @override
  String get categoryDeleteConfirmation =>
      'Diese Aktion kann nicht rückgängig gemacht werden. Alle Einträge in dieser Kategorie bleiben erhalten, werden aber nicht mehr kategorisiert.';

  @override
  String get categoryDeleteTitle => 'Kategorie löschen?';

  @override
  String get categoryFavoriteBadgeLabel => 'Favorit';

  @override
  String get categoryFavoriteDescription =>
      'Diese Kategorie als Favorit markieren';

  @override
  String get categoryIconChooseHint => 'Symbol auswählen';

  @override
  String get categoryIconCreateHint => 'Symbol auswählen';

  @override
  String get categoryIconEditHint => 'Anderes Symbol auswählen';

  @override
  String get categoryIconLabel => 'Symbol';

  @override
  String get categoryIconPickerTitle => 'Symbol auswählen';

  @override
  String get categoryKnowledgeBriefHint =>
      'Flutter-App, Repository unter github.com/…, Tests laufen mit make test, …';

  @override
  String get categoryKnowledgeBriefLabel => 'Wissen zur Kategorie';

  @override
  String get categoryKnowledgeBriefSectionDescription =>
      'Was jeder KI-Prompt für Aufgaben in dieser Kategorie wissen sollte: worum es geht, wo der Code liegt, Konventionen, Stolperfallen. Wird wörtlich übernommen.';

  @override
  String get categoryKnowledgeBriefSectionTitle => 'Wissen zur Kategorie';

  @override
  String get categoryNameRequired => 'Kategoriename ist erforderlich';

  @override
  String get categoryNotFound => 'Kategorie nicht gefunden';

  @override
  String get categoryPrivateBadgeLabel => 'Privat';

  @override
  String get categoryPrivateDescription =>
      'Nur sichtbar, wenn private Einträge angezeigt werden';

  @override
  String get categorySearchPlaceholder => 'Kategorien suchen…';

  @override
  String get changeSetCardTitle => 'Vorgeschlagene Änderungen';

  @override
  String get changeSetConfirmAll => 'Alle bestätigen';

  @override
  String get changeSetConfirmError => 'Änderung konnte nicht angewendet werden';

  @override
  String get changeSetItemConfirmed => 'Änderung angewendet';

  @override
  String changeSetItemConfirmedWithWarning(String warning) {
    return 'Angewendet mit Warnung: $warning';
  }

  @override
  String get changeSetItemRejected => 'Änderung abgelehnt';

  @override
  String changeSetPendingCount(int count) {
    return '$count ausstehend';
  }

  @override
  String get changeSetSwipeConfirm => 'Bestätigen';

  @override
  String get changeSetSwipeReject => 'Ablehnen';

  @override
  String get chatInputCancelRealtime => 'Abbrechen (Esc)';

  @override
  String get chatInputCancelRecording => 'Aufnahme abbrechen (Esc)';

  @override
  String get chatInputConfigureModel => 'Modell konfigurieren';

  @override
  String get chatInputFinishRecording => 'Fertig — vor dem Senden lesen';

  @override
  String get chatInputHintDefault =>
      'Fragen zu deinen Aufgaben und Produktivität...';

  @override
  String get chatInputHintSelectModel => 'Wähle ein Modell zum Chatten';

  @override
  String get chatInputKeyboardHint =>
      'Enter sendet · Shift+Enter für eine neue Zeile';

  @override
  String get chatInputListening => 'Hört zu...';

  @override
  String get chatInputMentionsLabel => 'Vorschläge';

  @override
  String get chatInputNoAudioRecorded =>
      'Es wurde kein Audio aufgenommen. Versuch es noch einmal.';

  @override
  String get chatInputPleaseWait => 'Bitte warten...';

  @override
  String get chatInputProcessing => 'Verarbeitung...';

  @override
  String get chatInputRecordingFailed =>
      'Aufnahme fehlgeschlagen. Bitte erneut versuchen.';

  @override
  String get chatInputRecordingNoAudioModel =>
      'Es ist noch kein Transkriptionsmodell eingerichtet. Füge in den KI-Einstellungen ein Modell mit Audio-Unterstützung hinzu.';

  @override
  String get chatInputRecordingNoAudioModelKept =>
      'Es ist noch kein Transkriptionsmodell eingerichtet. Deine Aufnahme ist im Logbuch gespeichert. Füge in den KI-Einstellungen ein Modell mit Audio-Unterstützung hinzu.';

  @override
  String get chatInputRecordingNoMicPermission =>
      'Lotti kann das Mikrofon nicht nutzen. Erlaube Lotti den Mikrofonzugriff in deinen Systemeinstellungen.';

  @override
  String get chatInputRecordVoice => 'Sprachnachricht aufnehmen';

  @override
  String get chatInputSendTooltip => 'Nachricht senden';

  @override
  String get chatInputStopRealtime => 'Live-Transkription beenden';

  @override
  String get chatInputStopTooltip => 'Stoppen';

  @override
  String get chatInputStopTranscribe => 'Stoppen und transkribieren';

  @override
  String get chatInputTranscriptionFailed =>
      'Die Transkription der Aufnahme ist fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get chatInputTranscriptionFailedKept =>
      'Die Transkription ist fehlgeschlagen. Deine Aufnahme ist im Logbuch gespeichert, es ist also nichts verloren.';

  @override
  String get checkInAddNoteHint => 'Notiz hinzufügen…';

  @override
  String get checkInAvoidLabel => 'Besser vermeiden';

  @override
  String checkInComposerSubtitle(String name, String day) {
    return 'mit $name · zuletzt gesprochen $day';
  }

  @override
  String checkInComposerSubtitleNoContact(String name) {
    return 'mit $name · noch kein Check-in';
  }

  @override
  String checkInComposerWithName(String name) {
    return 'mit $name';
  }

  @override
  String checkInContextSummary(String type, String time, String duration) {
    return '$type · $time · $duration';
  }

  @override
  String get checkInDeleteConfirmMessage =>
      'Diesen Check-in löschen? Das lässt sich nicht rückgängig machen.';

  @override
  String get checkInDictateButton => 'Diktieren';

  @override
  String get checkInDiscardDraftAudioKeptMessage =>
      'Diesen Check-in verwerfen? Die Aufnahme bleibt im Journal.';

  @override
  String get checkInDiscardDraftMessage =>
      'Diesen Check-in verwerfen? Es wurde nichts gespeichert.';

  @override
  String get checkInDiscardDraftRecordingMessage =>
      'Diesen Check-in und die Aufnahme verwerfen? Die Aufnahme wird gelöscht.';

  @override
  String get checkInDiscardRecording => 'Verwerfen';

  @override
  String get checkInDiscardRecordingBody =>
      'Die Aufnahme wird gelöscht. Dein Check-in bleibt offen.';

  @override
  String get checkInDurationChip => 'Dauer';

  @override
  String checkInDurationChipSemantics(String duration) {
    return 'Dauer: $duration. Ändern';
  }

  @override
  String get checkInDurationQuickPickHint =>
      'Tippe eine Länge an, um sie zu übernehmen, oder dreh das Rad.';

  @override
  String checkInDurationSemanticsLabel(String label) {
    return 'Dauer auf $label setzen';
  }

  @override
  String get checkInEditTitle => 'Check-in bearbeiten';

  @override
  String get checkInErrorCreateFailed =>
      'Check-in konnte nicht gespeichert werden. Bitte versuch es erneut.';

  @override
  String get checkInErrorDeleteFailed =>
      'Check-in konnte nicht gelöscht werden. Bitte versuch es erneut.';

  @override
  String get checkInInteractionCall => 'Anruf';

  @override
  String get checkInInteractionInPerson => 'Persönlich';

  @override
  String get checkInInteractionLabel => 'Wie habt ihr gesprochen?';

  @override
  String get checkInInteractionMessage => 'Nachricht';

  @override
  String get checkInInteractionOther => 'Anderes';

  @override
  String get checkInInteractionVideoCall => 'Videoanruf';

  @override
  String get checkInMicrophoneDeniedBody =>
      'Schalte ihn für Lotti in den Systemeinstellungen ein und tippe dann auf Diktieren. Es wurde nichts aufgenommen.';

  @override
  String get checkInMicrophoneDeniedCalloutTitle => 'Mikrofonzugriff erlauben';

  @override
  String get checkInMoreCaptionFeeling => 'Stimmung';

  @override
  String get checkInNarrativeHint =>
      'Worüber habt ihr gesprochen? Eine Zeile reicht.';

  @override
  String get checkInNoDuration => 'Keine Dauer';

  @override
  String get checkInOpenSettingsButton => 'Einstellungen öffnen';

  @override
  String get checkInPayAttentionLabel => 'Nächstes Mal achten auf';

  @override
  String get checkInPreparingLabel => 'Audio wird vorbereitet…';

  @override
  String get checkInRecorderBusyBody =>
      'Beende sie zuerst über die Aufnahmeanzeige und versuch es dann erneut. Es wurde nichts Neues aufgenommen.';

  @override
  String get checkInRecorderBusyTitle => 'Es läuft bereits eine Aufnahme';

  @override
  String get checkInRecordingFailedBody =>
      'Das Mikrofon konnte nicht gestartet werden. Versuch es erneut oder tippe den Check-in ein. Es wurde nichts aufgenommen.';

  @override
  String get checkInRecordingFailedTitle => 'Aufnahme nicht gestartet';

  @override
  String get checkInRecordingNotSavedBody =>
      'Die Aufnahme konnte nicht gespeichert werden. Versuch es erneut oder tippe den Check-in ein.';

  @override
  String get checkInRecordingNotSavedTitle =>
      'Aufnahme konnte nicht gespeichert werden';

  @override
  String get checkInRemoveTake => 'Aufnahme entfernen';

  @override
  String get checkInRowDetails => 'Themen und nächstes Mal';

  @override
  String get checkInSaveBlockedEmpty => 'Ein paar Worte genügen zum Speichern';

  @override
  String get checkInSaveButton => 'Check-in speichern';

  @override
  String get checkInSaveShortButton => 'Speichern';

  @override
  String checkInSaveShortcutHint(String shortcut) {
    return '$shortcut zum Speichern';
  }

  @override
  String get checkInSentimentDelightful => 'Wunderbar';

  @override
  String get checkInSentimentDifficult => 'Schwierig';

  @override
  String get checkInSentimentGood => 'Gut';

  @override
  String get checkInSentimentLabel => 'Wie hat es sich angefühlt?';

  @override
  String get checkInSentimentNeutral => 'Neutral';

  @override
  String get checkInSentimentOptional =>
      'Optional. Wird nie vom Agenten ausgefüllt.';

  @override
  String get checkInSentimentStrained => 'Angespannt';

  @override
  String get checkInSourceCall =>
      'Aus dem Anruf, den du von dieser Seite aus gestartet hast. Alles lässt sich ändern.';

  @override
  String get checkInSourceDictation =>
      'Aus dem, was du in deiner Aufnahme gesagt hast. Alles lässt sich ändern.';

  @override
  String get checkInSourceMessage =>
      'Aus der Nachricht, die du von dieser Seite aus geschickt hast. Alles lässt sich ändern.';

  @override
  String checkInSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String checkInSpokenSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sekunden',
      one: '1 Sekunde',
    );
    return '$_temp0';
  }

  @override
  String get checkInStartedLabel => 'Begonnen';

  @override
  String get checkInStatusPaused => 'Pausiert';

  @override
  String get checkInStatusRecording => 'Aufnahme läuft';

  @override
  String get checkInTakeRemoved => 'Aufnahme entfernt';

  @override
  String get checkInTakeWordsFollow =>
      'Du kannst schon speichern – die Worte kommen nach.';

  @override
  String checkInTimeChipSemantics(String time) {
    return 'Beginn: $time. Ändern';
  }

  @override
  String get checkInTopicsHint => 'Kommagetrennt, z. B. Arbeit, Reisen';

  @override
  String get checkInTopicsLabel => 'Themen';

  @override
  String get checkInTranscriptionUnavailableTitle =>
      'Kein Transkriptionsmodell eingerichtet';

  @override
  String get checkInTranscriptMissingBody =>
      'Deine Aufnahme bleibt im Journal gespeichert, auch wenn du diesen Check-in abbrichst. Versuch es gleich noch einmal.';

  @override
  String get checkInTranscriptUnavailable =>
      'Wähle in den KI-Einstellungen ein Standard-Inferenzprofil mit einem Transkriptionsmodell oder schreibe deinen Check-in.';

  @override
  String checkInTypeChipSemantics(String type) {
    return 'Kontaktart: $type. Ändern';
  }

  @override
  String get checkInTypeInstead => 'Stattdessen tippen';

  @override
  String checkInWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter',
      one: '1 Wort',
    );
    return '$_temp0';
  }

  @override
  String get checklistAddAnother => 'Weitere Checkliste hinzufügen';

  @override
  String get checklistAddItem => 'Element hinzufügen';

  @override
  String checklistAiConfidenceLabel(String level) {
    return 'Konfidenz: $level';
  }

  @override
  String get checklistAiMarkComplete => 'Als erledigt markieren';

  @override
  String get checklistAiSuggestionBody =>
      'Diese Aufgabe scheint erledigt zu sein:';

  @override
  String get checklistAiSuggestionTitle => 'KI-Vorschlag';

  @override
  String checklistAllDoneCount(int count) {
    return 'Alle $count erledigt';
  }

  @override
  String checklistArchivedCount(int count) {
    return '$count archiviert';
  }

  @override
  String get checklistCollapseTooltip => 'Einklappen';

  @override
  String checklistCompletedShort(int completed, int total) {
    return '$completed/$total erledigt';
  }

  @override
  String get checklistCopied => 'Checkliste kopiert';

  @override
  String get checklistCopyAsText => 'Als Text kopieren';

  @override
  String get checklistDelete => 'Checkliste löschen?';

  @override
  String get checklistDeleteAction => 'Checkliste löschen';

  @override
  String checklistDoneCount(int count) {
    return '$count erledigt';
  }

  @override
  String get checklistExpandTooltip => 'Ausklappen';

  @override
  String get checklistExportFailed => 'Export fehlgeschlagen';

  @override
  String checklistItemApprovedInChat(String date) {
    return 'Von dir im Chat bestätigt · $date';
  }

  @override
  String get checklistItemArchived => 'Element archiviert';

  @override
  String get checklistItemArchiveUndo => 'Rückgängig';

  @override
  String get checklistItemDeleteCancel => 'Abbrechen';

  @override
  String get checklistItemDeleteConfirm => 'Bestätigen';

  @override
  String get checklistItemDeleted => 'Element gelöscht';

  @override
  String get checklistItemDeleteWarning =>
      'Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get checklistItemHint => 'Was ist zu tun?';

  @override
  String get checklistItemsReorder => 'Elemente sortieren';

  @override
  String get checklistItemSwipeArchive => 'Archivieren';

  @override
  String get checklistItemSwipeDelete => 'Löschen';

  @override
  String get checklistItemSwipeRestore => 'Wiederherstellen';

  @override
  String get checklistNothingToExport => 'Keine Einträge zum Exportieren';

  @override
  String get checklistRename => 'Umbenennen';

  @override
  String get checklistRenameTitle => 'Wie heißt sie?';

  @override
  String get checklistShare => 'Teilen';

  @override
  String checklistShowAllOpen(int count) {
    return 'Alle $count offenen Elemente anzeigen';
  }

  @override
  String get checklistsReorder => 'Checklisten sortieren';

  @override
  String citationSource(String number) {
    return 'Quelle $number';
  }

  @override
  String get clearButton => 'Löschen';

  @override
  String get colorCustomLabel => 'Benutzerdefiniert';

  @override
  String get colorLabel => 'Farbe';

  @override
  String get commandPaletteGoTo => 'Gehe zu';

  @override
  String get commandPaletteNoResults =>
      'Keine verfügbaren Befehle passen zu deiner Suche';

  @override
  String get commandPaletteNothingFound => 'Nichts passt zu deiner Suche';

  @override
  String get commandPaletteSearchEverythingHint =>
      'Befehle, Aufgaben, Einträge, Projekte, Ereignisse und Personen suchen';

  @override
  String get commandPaletteSearchHint => 'Befehle suchen…';

  @override
  String get commandPaletteSimilarTitles => 'Ähnliche Titel';

  @override
  String get commandPaletteTitle => 'Befehlspalette';

  @override
  String get commonError => 'Fehler';

  @override
  String get commonLoading => 'Laden...';

  @override
  String get commonUnknown => 'Unbekannt';

  @override
  String get companionCardCollapse => 'Einklappen';

  @override
  String get companionCardCustomize => 'Anpassen';

  @override
  String get companionCardDemo => 'Demogröße';

  @override
  String get companionCardDockedLabel =>
      'Begleitung. In den Optionen änderst du die Größe oder blendest sie aus.';

  @override
  String get companionCardExpand => 'Ausklappen';

  @override
  String get companionCardHide => 'Ausblenden';

  @override
  String get companionCardLabel =>
      'Begleitung. Zum Verschieben ziehen; die Größe änderst du in den Optionen.';

  @override
  String get companionCardLarge => 'Groß';

  @override
  String get companionCardOptions => 'Optionen der Begleitung';

  @override
  String get companionCardReset => 'Position und Größe zurücksetzen';

  @override
  String get companionCardResize => 'Größe ändern';

  @override
  String get companionCardSmall => 'Klein';

  @override
  String get companionCardUsualSize => 'Normale Größe';

  @override
  String get companionSettingsAdvancedLabel => 'Erweitert';

  @override
  String get companionSettingsCharacterAunt => 'Tante';

  @override
  String get companionSettingsCharacterDescription =>
      'Wer dir Gesellschaft leistet. Jede Figur hat eigene Outfits; Haut, Haarfarbe und Frechheit bleiben, wie du sie eingestellt hast.';

  @override
  String get companionSettingsCharacterGrandpa => 'Opa';

  @override
  String get companionSettingsCharacterLabel => 'Figur';

  @override
  String get companionSettingsCharacterLotti => 'Lotti';

  @override
  String get companionSettingsCharacterUncle => 'Onkel';

  @override
  String get companionSettingsEyeColourAmber => 'Bernstein';

  @override
  String get companionSettingsEyeColourBlue => 'Blau';

  @override
  String get companionSettingsEyeColourBrown => 'Braun';

  @override
  String get companionSettingsEyeColourDarkBrown => 'Dunkelbraun';

  @override
  String get companionSettingsEyeColourGreen => 'Grün';

  @override
  String get companionSettingsEyeColourGrey => 'Grau';

  @override
  String get companionSettingsEyeColourHazel => 'Haselnuss';

  @override
  String get companionSettingsEyeColourLabel => 'Augenfarbe';

  @override
  String get companionSettingsFaceGroup => 'Haut und Augen';

  @override
  String get companionSettingsHairColourAuburn => 'Kupferrot';

  @override
  String get companionSettingsHairColourBlack => 'Schwarz';

  @override
  String get companionSettingsHairColourBlue => 'Blau';

  @override
  String get companionSettingsHairColourBrown => 'Braun';

  @override
  String get companionSettingsHairColourGrey => 'Grau';

  @override
  String get companionSettingsHairColourLabel => 'Haarfarbe';

  @override
  String get companionSettingsHairColourLavender => 'Lavendel';

  @override
  String get companionSettingsHairColourPink => 'Rosa';

  @override
  String get companionSettingsHairColourSilver => 'Silber';

  @override
  String get companionSettingsHairColourWhite => 'Weiß';

  @override
  String get companionSettingsHairGroup => 'Haare';

  @override
  String get companionSettingsHairStyleAfro => 'Afro';

  @override
  String get companionSettingsHairStyleBalding => 'Halbglatze';

  @override
  String get companionSettingsHairStyleBob => 'Bob';

  @override
  String get companionSettingsHairStyleBun => 'Dutt';

  @override
  String get companionSettingsHairStyleCurls => 'Locken';

  @override
  String get companionSettingsHairStyleLabel => 'Frisur';

  @override
  String get companionSettingsHairStyleLocs => 'Locs';

  @override
  String get companionSettingsHairStyleLong => 'Lang';

  @override
  String get companionSettingsHairStylePonytail => 'Pferdeschwanz';

  @override
  String get companionSettingsHairStyleShort => 'Kurz';

  @override
  String get companionSettingsHairStyleWaves => 'Wellen';

  @override
  String get companionSettingsHearMe => 'Hör mich an';

  @override
  String get companionSettingsOutfitDescription =>
      'Wähle ein Outfit, das bleibt, oder bekomm bei jedem Öffnen der App ein neues.';

  @override
  String get companionSettingsOutfitEveryday => 'Alltag';

  @override
  String get companionSettingsOutfitFestival => 'Festival';

  @override
  String get companionSettingsOutfitGarden => 'Garten';

  @override
  String get companionSettingsOutfitJazz => 'Jazz';

  @override
  String get companionSettingsOutfitLabel => 'Outfit';

  @override
  String get companionSettingsOutfitLavender => 'Lavendel';

  @override
  String get companionSettingsOutfitMarket => 'Markttag';

  @override
  String get companionSettingsOutfitNight => 'Ausgehen';

  @override
  String get companionSettingsOutfitRock => 'Rock';

  @override
  String get companionSettingsOutfitSeaside => 'Am Meer';

  @override
  String get companionSettingsOutfitSkate => 'Skatepark';

  @override
  String get companionSettingsOutfitSnow => 'Schneetag';

  @override
  String get companionSettingsOutfitStage => 'Bühne';

  @override
  String get companionSettingsOutfitStudio => 'Atelier';

  @override
  String get companionSettingsOutfitSurprise => 'Überrasch mich';

  @override
  String get companionSettingsOutfitWeekend => 'Wochenende';

  @override
  String get companionSettingsOutfitWinter => 'Winter';

  @override
  String get companionSettingsSassCheeky => 'Frech';

  @override
  String get companionSettingsSassDescription =>
      'Wie deine Begleitung auf das reagiert, was sie dir vorliest: herzlich aufmunternd, frech neckend oder volle Frechheit, mit Augenrollen und dem Blick über die Brille.';

  @override
  String get companionSettingsSassLabel => 'Frechheit';

  @override
  String get companionSettingsSassSassy => 'Schnippisch';

  @override
  String get companionSettingsSassWarm => 'Herzlich';

  @override
  String companionSettingsSkinTone(int number) {
    return 'Hautton $number';
  }

  @override
  String get companionSettingsSkinToneLabel => 'Hautton';

  @override
  String get companionSettingsSpeakRepliesTitle =>
      'Gesprochene Fragen laut beantworten';

  @override
  String get companionSettingsTabLook => 'Aussehen';

  @override
  String get companionSettingsTabPersonality => 'Persönlichkeit';

  @override
  String get companionSettingsVoiceDescription =>
      'Frag etwas per Stimme, und deine Begleitung antwortet laut. Eine getippte Frage bekommt immer eine geschriebene Antwort.';

  @override
  String get companionSettingsVoiceLabel => 'Stimme';

  @override
  String get completeHabitFailButton => 'Verpasst';

  @override
  String get completeHabitSkipButton => 'Überspringen';

  @override
  String get completeHabitSuccessButton => 'Erfolgreich';

  @override
  String get configFlagDailyOsOnboardingEnabled => 'Daily-OS-Einführung';

  @override
  String get configFlagDailyOsOnboardingEnabledDescription =>
      'Führe neue Daily-OS-Nutzer durch ein echtes Check-in, das Sprache in eine Aufgabe und einen Tagesplan verwandelt.';

  @override
  String get configFlagEnableAiStreaming =>
      'KI-Streaming für Aufgabenaktionen aktivieren';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Streame KI-Antworten für aufgabenbezogene Aktionen. Deaktivieren, um Antworten zu puffern und die UI flüssiger zu halten.';

  @override
  String get configFlagEnableAiSummaryTts => 'Vorlesen';

  @override
  String get configFlagEnableAiSummaryTtsDescription =>
      'Zeigt die Lautsprecher-Schaltflächen bei Zusammenfassungen, Chat-Antworten und den Karten deines Coachs und lässt deinen Coach sprechen. Ausgeschaltet hat die App keine Stimme.';

  @override
  String get configFlagEnableCompanion => 'Begleitung';

  @override
  String get configFlagEnableCompanionDescription =>
      'Zeigt neben der KI-Zusammenfassung eine Figur, die sie vorliest – ihr Mund folgt der Stimme. Braucht „Vorlesen“.';

  @override
  String get configFlagEnableDailyOs => 'DailyOS aktivieren';

  @override
  String get configFlagEnableDailyOsDescription =>
      'DailyOS in der Hauptnavigation anzeigen.';

  @override
  String get configFlagEnableDashboardsPage => 'Seite Dashboards aktivieren';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Zeigt die Dashboard-Seite in der Hauptnavigation an. Zeige deine Daten und Erkenntnisse in anpassbaren Dashboards an.';

  @override
  String get configFlagEnableEvents => 'Ereignisse aktivieren';

  @override
  String get configFlagEnableEventsDescription =>
      'Ereignisfunktion anzeigen, um Ereignisse in deinem Journal zu erstellen, zu verfolgen und zu verwalten.';

  @override
  String get configFlagEnableForkHealing => 'Agenten-Fork-Heilung';

  @override
  String get configFlagEnableForkHealingDescription =>
      'Auseinandergelaufene Agenten-Verläufe aus der Nutzung mehrerer Geräte beim nächsten Aufwachen zusammenführen.';

  @override
  String get configFlagEnableFrontAgent => 'Chat mit der Begleitung';

  @override
  String get configFlagEnableFrontAgentDescription =>
      'Ein Ort für alle Fragen: Die Begleitung findet den Aufgaben-, Ziel-, Projekt- oder Personen-Agenten, der es weiß, und bringt seine Antwort mit. Experimentell.';

  @override
  String get configFlagEnableHabitsPage => 'Seite Gewohnheiten aktivieren';

  @override
  String get configFlagEnableHabitsPageDescription =>
      'Zeigt die Seite \"Gewohnheiten\" in der Hauptnavigation an. Verfolge und verwalte hier deine täglichen Gewohnheiten.';

  @override
  String get configFlagEnableHomeWidgets => 'Homescreen-Widgets';

  @override
  String get configFlagEnableHomeWidgetsDescription =>
      'Zeige Erfassen-Tasten, fällige Aufgaben und die heutigen Gewohnheiten in Widgets auf dem Homescreen von iPhone und iPad.';

  @override
  String get configFlagEnableLogging => 'Protokollierung aktivieren';

  @override
  String get configFlagEnableLoggingDescription =>
      'Aktiviert die detaillierte Protokollierung für Debugging-Zwecke. Dies kann die Leistung beeinträchtigen.';

  @override
  String get configFlagEnableMatrix => 'Matrix-Synchronisation aktivieren';

  @override
  String get configFlagEnableMatrixDescription =>
      'Aktiviert die Matrix-Integration, um deine Einträge geräteübergreifend und mit anderen Matrix-Benutzern zu synchronisieren.';

  @override
  String get configFlagEnableNotificationsDescription =>
      'Erhalte Benachrichtigungen für Erinnerungen, Aktualisierungen und wichtige Ereignisse.';

  @override
  String get configFlagEnableProjects => 'Projekte aktivieren';

  @override
  String get configFlagEnableProjectsDescription =>
      'Projektverwaltung zum Organisieren von Aufgaben in Projekten anzeigen.';

  @override
  String get configFlagEnableQueryChat => 'Aufgabenchat';

  @override
  String get configFlagEnableQueryChatDescription =>
      'Zeigt Chats für Aufgaben, Projekte und Kategorien.';

  @override
  String get configFlagEnableRelationships => 'Menschen-Seite aktivieren';

  @override
  String get configFlagEnableRelationshipsDescription =>
      'Zeigt den Menschen-Tab zur Pflege deiner persönlichen Beziehungen.';

  @override
  String get configFlagEnableSessionRatings => 'Sitzungsbewertungen aktivieren';

  @override
  String get configFlagEnableSessionRatingsDescription =>
      'Nach dem Stoppen eines Timers eine schnelle Sitzungsbewertung anzeigen.';

  @override
  String get configFlagEnableTaskDocuments => 'Aufgabendokumente';

  @override
  String get configFlagEnableTaskDocumentsDescription =>
      'Aufgaben können Markdown-Dokumente enthalten; der Aufgaben-Agent und der Chat der Aufgabe schreiben und überarbeiten sie, wenn du darum bittest. Experimentell.';

  @override
  String get configFlagEnableTimeTunnel => 'Zeittunnel';

  @override
  String get configFlagEnableTimeTunnelDescription =>
      'Treibe durch dein letztes Jahr zurück: Projekte, Reisen und Menschen ziehen als Lichtströme vorbei. Hat einen eigenen Platz in der Navigation.';

  @override
  String get configFlagEnableTooltip => 'Tooltips aktivieren';

  @override
  String get configFlagEnableTooltipDescription =>
      'Zeigt hilfreiche Tooltips in der gesamten App an, um dich durch die Funktionen zu führen.';

  @override
  String get configFlagEnableUnifiedGoals =>
      'Einheitliche Zielseite aktivieren';

  @override
  String get configFlagEnableUnifiedGoalsDescription =>
      'Zeigt die einheitliche Zielseite in der Hauptnavigation. Ziele und ihre Gewohnheiten erscheinen dort gemeinsam auf einer Seite.';

  @override
  String get configFlagEnableVoiceNoteInbox => 'Sprachnotizen in der Glocke';

  @override
  String get configFlagEnableVoiceNoteInboxDescription =>
      'Liste Sprachnotizen ohne Aufgabe unter deinen Benachrichtigungen auf, damit du sie in eine Aufgabe verwandeln oder ausblenden kannst.';

  @override
  String get configFlagEnableWhatsNew => '„Neu\"-Hinweise anzeigen';

  @override
  String get configFlagEnableWhatsNewDescription =>
      'Hebt neue Funktionen und Änderungen im Einstellungsbaum hervor.';

  @override
  String get configFlagEnableYearInSpaceDescription =>
      'Flieg mit deiner Begleitung in 3D durch dein letztes Jahr: ein Ring für jeden Monat, deine Erinnerungen auf Glas. Öffnet sich aus den Einstellungen.';

  @override
  String get configFlagHomeWidgetTitles => 'Aufgabentitel in Widgets';

  @override
  String get configFlagHomeWidgetTitlesDescription =>
      'Zeige die Titel deiner fälligen Aufgaben in Homescreen-Widgets, wo jeder sie lesen kann, der dein Handy sieht.';

  @override
  String get configFlagPrivate => 'Private Einträge anzeigen?';

  @override
  String get configFlagPrivateDescription =>
      'Aktiviere diese Option, um deine Einträge standardmäßig privat zu machen. Private Einträge sind nur für dich sichtbar.';

  @override
  String get configFlagRecordLocation => 'Standort aufzeichnen';

  @override
  String get configFlagRecordLocationDescription =>
      'Zeichnet automatisch deinen Standort mit neuen Einträgen auf. Dies hilft bei der ortsbezogenen Organisation und Suche.';

  @override
  String get configFlagResendAttachments => 'Anhänge erneut senden';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Aktiviere diese Option, um fehlgeschlagene Anlagen-Uploads automatisch erneut zu senden, wenn die Verbindung wiederhergestellt ist.';

  @override
  String get conflictAddToText => 'An deinen Text anhängen';

  @override
  String get conflictApplyFailedTitle =>
      'Konflikt konnte nicht angewendet werden';

  @override
  String conflictBannerAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String conflictBannerAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Std.',
      one: 'vor 1 Std.',
    );
    return '$_temp0';
  }

  @override
  String get conflictBannerAgoJustNow => 'gerade eben';

  @override
  String conflictBannerAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Min.',
      one: 'vor 1 Min.',
    );
    return '$_temp0';
  }

  @override
  String conflictChangedWhileDeciding(String changes) {
    return 'Geändert, während du entschieden hast: $changes. Prüf es noch einmal.';
  }

  @override
  String get conflictCombineStartFrom => 'Ausgehen von';

  @override
  String conflictDeletedName(String name) {
    return 'Gelöscht: $name';
  }

  @override
  String get conflictDeleteEverywhere => 'Auf allen Geräten löschen';

  @override
  String get conflictDetailEntryNotFoundTitle => 'Eintrag nicht gefunden';

  @override
  String get conflictDetailLoadErrorTitle =>
      'Konflikt konnte nicht geladen werden';

  @override
  String get conflictDetailNotFoundTitle => 'Konflikt nicht gefunden';

  @override
  String conflictDetailsFollow(String differences) {
    return '$differences. Sie folgen der Version, von der du ausgehst.';
  }

  @override
  String conflictDetailsSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Details sind auf beiden gleich.',
      one: '1 weiteres Detail ist auf beiden gleich.',
    );
    return '$_temp0';
  }

  @override
  String conflictDetailsSameAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Details sind auf allen gleich.',
      one: '1 weiteres Detail ist auf allen gleich.',
    );
    return '$_temp0';
  }

  @override
  String get conflictDeviceOther => 'Ein anderes Gerät';

  @override
  String get conflictDeviceThisComputer => 'Dieser Computer';

  @override
  String get conflictDeviceThisMac => 'Dieser Mac';

  @override
  String get conflictDeviceThisPhone => 'Dieses Telefon';

  @override
  String conflictDifferencesUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Unterschiede anzusehen',
      one: 'Noch 1 Unterschied anzusehen',
    );
    return '$_temp0';
  }

  @override
  String get conflictEditedByYou => 'Von dir bearbeitet';

  @override
  String get conflictEditText => 'Text bearbeiten';

  @override
  String get conflictEntryChangedTitle =>
      'Der Eintrag hat sich inzwischen geändert — prüf den Unterschied noch einmal';

  @override
  String get conflictFieldArchived => 'Archiviert';

  @override
  String get conflictFieldBody => 'Text';

  @override
  String get conflictFieldCadence => 'Wie oft melden';

  @override
  String get conflictFieldCategory => 'Kategorie';

  @override
  String get conflictFieldChecked => 'Erledigt';

  @override
  String get conflictFieldCover => 'Titelbild';

  @override
  String get conflictFieldDayPlan => 'Plan für den Tag';

  @override
  String get conflictFieldDescription => 'Beschreibung';

  @override
  String get conflictFieldDueDate => 'Fälligkeitsdatum';

  @override
  String get conflictFieldDuration => 'Dauer';

  @override
  String get conflictFieldEnd => 'Ende';

  @override
  String get conflictFieldEstimate => 'Schätzung';

  @override
  String get conflictFieldFlag => 'Markierung';

  @override
  String get conflictFieldImportant => 'Wichtig';

  @override
  String get conflictFieldIntensity => 'Wie stark gespürt';

  @override
  String get conflictFieldInteraction => 'Art des Kontakts';

  @override
  String get conflictFieldMemory => 'Erinnerung';

  @override
  String get conflictFieldNovelty => 'Wie neu';

  @override
  String get conflictFieldOther => 'Weitere Details';

  @override
  String get conflictFieldOutcome => 'Ergebnis';

  @override
  String get conflictFieldPlace => 'Ort';

  @override
  String get conflictFieldPriority => 'Priorität';

  @override
  String get conflictFieldPrivate => 'Privat';

  @override
  String get conflictFieldRatingAnswers => 'Antworten';

  @override
  String get conflictFieldStarred => 'Favorit';

  @override
  String get conflictFieldStars => 'Sterne';

  @override
  String get conflictFieldStart => 'Beginn';

  @override
  String get conflictFieldStatus => 'Status';

  @override
  String get conflictFieldTitle => 'Titel';

  @override
  String get conflictFieldTranscripts => 'Transkripte';

  @override
  String get conflictFieldValue => 'Wert';

  @override
  String get conflictFlagFollowUp => 'Nachverfolgung nötig';

  @override
  String get conflictFlagImport => 'Importiert';

  @override
  String get conflictFlagNone => 'Keine';

  @override
  String get conflictFormattingDiffers => 'Formatierung weicht ab';

  @override
  String get conflictGoalFollowsCoach =>
      'Welche Fassung bleibt, entscheidet der Coach des Ziels. Wenn du das Ziel ändern willst, öffne es.';

  @override
  String get conflictKeepEntry => 'Eintrag behalten';

  @override
  String get conflictKeepTask => 'Aufgabe behalten';

  @override
  String get conflictLabelUnavailable => 'Nicht verfügbares Label';

  @override
  String get conflictLeadBothDeleted =>
      'Auf jedem Gerät gelöscht, das den Eintrag geändert hat. Es gibt nichts zu entscheiden.';

  @override
  String conflictLeadDeletion(String edited, String deleted) {
    return 'Bearbeitet: $edited. Gelöscht: $deleted. Das würdest du behalten.';
  }

  @override
  String conflictLeadParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Auf $count Geräten bearbeitet. Du startest mit der neuesten Version und übernimmst Teile der anderen.',
      two: 'Auf zwei Geräten bearbeitet. Du startest mit der neuesten Version und übernimmst Teile der anderen.',
    );
    return '$_temp0';
  }

  @override
  String get conflictLeadResolved =>
      'Schon gelöst. So liegt der Eintrag jetzt auf diesem Gerät, nur zum Lesen.';

  @override
  String get conflictLeadResolvedDeleted =>
      'Schon gelöst. Der Eintrag wurde gelöscht.';

  @override
  String get conflictLeadSame =>
      'Die Versionen sagen dasselbe, es gibt nichts zu entscheiden.';

  @override
  String get conflictLeadTypes =>
      'Die Versionen sind verschiedene Arten von Einträgen. Wähl die, die bleiben soll.';

  @override
  String conflictListConflictFrom(String time) {
    return 'Konflikt vom $time';
  }

  @override
  String conflictListFieldsDiffer(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$fields weichen ab',
      one: '$fields weicht ab',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsDifferToo(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$fields weichen auch ab',
      one: '$fields weicht auch ab',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsJoin(String fields, String last) {
    return '$fields und $last';
  }

  @override
  String get conflictListKept =>
      'Jede Version bleibt erhalten, bis du entscheidest.';

  @override
  String get conflictListPrivateEntry => 'Privater Eintrag';

  @override
  String get conflictListsJoined =>
      'Die Listen sind verschieden. Was in jeder steht, bleibt erhalten.';

  @override
  String get conflictListTextMissing => 'Ohne diesen Text';

  @override
  String get conflictListVersionsAgree => 'Alle Versionen sagen dasselbe';

  @override
  String get conflictNext => 'Nächster Konflikt';

  @override
  String get conflictNothingRemoved =>
      'Es wird nichts entfernt, bis du dich entscheidest.';

  @override
  String conflictNotificationBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge wurden auf zwei Geräten bearbeitet',
      one: '1 Eintrag wurde auf zwei Geräten bearbeitet',
    );
    return '$_temp0';
  }

  @override
  String get conflictNotificationTitle => 'Sync braucht deine Aufmerksamkeit';

  @override
  String get conflictPageTitle => 'Sync-Konflikt';

  @override
  String get conflictPartAllTexts => 'alle Texte';

  @override
  String get conflictPartBothTexts => 'beide Texte';

  @override
  String get conflictPartEditedByYou => '1 von dir bearbeitet';

  @override
  String conflictPartsAllFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Teile von',
      two: 'Beide Teile von',
      one: 'Von',
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'diesem Telefon',
        'thisDevice': 'diesem Gerät',
        'thisMac': 'diesem Mac',
        'thisComputer': 'diesem Computer',
        'unknown': 'einem anderen Gerät',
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
        'thisPhone': 'diesem Telefon',
        'thisDevice': 'diesem Gerät',
        'thisMac': 'diesem Mac',
        'thisComputer': 'diesem Computer',
        'unknown': 'einem anderen Gerät',
        'other': '$name',
      },
    );
    return '$count von $_temp0';
  }

  @override
  String get conflictPassage => 'Diesen Absatz';

  @override
  String get conflictPassageAdd => 'Hinzufügen';

  @override
  String conflictPassageHereOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'diesem Telefon',
        'thisDevice': 'diesem Gerät',
        'thisMac': 'diesem Mac',
        'thisComputer': 'diesem Computer',
        'unknown': 'einem anderen Gerät',
        'other': '$name',
      },
    );
    return 'An dieser Stelle auf $_temp0';
  }

  @override
  String get conflictPassageLeaveOut => 'Weglassen';

  @override
  String conflictPassageOnlyOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'diesem Telefon',
        'thisDevice': 'diesem Gerät',
        'thisMac': 'diesem Mac',
        'thisComputer': 'diesem Computer',
        'unknown': 'einem anderen Gerät',
        'other': '$name',
      },
    );
    return 'Nur auf $_temp0';
  }

  @override
  String conflictPosition(int position, int total) {
    return '$position von $total';
  }

  @override
  String conflictSavedName(String name) {
    return 'Gespeichert: $name';
  }

  @override
  String get conflictSaveEntry => 'Eintrag speichern';

  @override
  String get conflictSaveTask => 'Aufgabe speichern';

  @override
  String get conflictsDoneDescription =>
      'Was du behalten hast, geht mit der nächsten Synchronisierung an deine anderen Geräte.';

  @override
  String get conflictsDoneTitle => 'Keine Konflikte mehr';

  @override
  String get conflictsEmptyDescription =>
      'Alles ist synchronisiert. Gelöste Einträge bleiben im anderen Filter verfügbar.';

  @override
  String get conflictsEmptyTitle => 'Keine Konflikte erkannt';

  @override
  String get conflictSettle => 'Konflikt abschließen';

  @override
  String get conflictShowNextDifference => 'Nächsten Unterschied zeigen';

  @override
  String get conflictsResolved => 'Gelöst';

  @override
  String get conflictsUnresolved => 'Ungelöst';

  @override
  String conflictSwapSemantics(String field, String value, String device) {
    return '$field übernehmen: $value, $device';
  }

  @override
  String get conflictUseAllTexts => 'Alle Texte nehmen';

  @override
  String get conflictUseBothTexts => 'Beide Texte nehmen';

  @override
  String get conflictUseOneText => 'Nur einen Text nehmen';

  @override
  String get conflictValueAbsent => 'Nicht gesetzt';

  @override
  String get conflictValueNo => 'Nein';

  @override
  String get conflictValueNoCategory => 'Keine Kategorie';

  @override
  String get conflictValueNoFlag => 'Keine Markierung';

  @override
  String get conflictValueNoLabels => 'Keine Labels';

  @override
  String get conflictValueNotArchived => 'Nicht archiviert';

  @override
  String get conflictValueNotChecked => 'Nicht erledigt';

  @override
  String get conflictValueNotImportant => 'Nicht als wichtig markiert';

  @override
  String get conflictValueNotPrivate => 'Nicht privat';

  @override
  String get conflictValueNotStarred => 'Kein Favorit';

  @override
  String conflictValueStars(String stars) {
    return '$stars von 5 Sternen';
  }

  @override
  String get conflictValueYes => 'Ja';

  @override
  String conflictVersionArrived(String devices) {
    return 'Während du entschieden hast, kam eine weitere Version an, von: $devices. Prüf die Unterschiede noch einmal.';
  }

  @override
  String get conflictVersionDeleted => 'Gelöscht';

  @override
  String get conflictVersionEdited => 'Bearbeitet';

  @override
  String get contactChannelLabelLabel => 'Bezeichnung (optional)';

  @override
  String get contactChannelTypeEmail => 'E-Mail';

  @override
  String get contactChannelTypeMessaging => 'Messenger';

  @override
  String get contactChannelTypeMobile => 'Mobil';

  @override
  String get contactChannelTypePhone => 'Telefon';

  @override
  String get contactChannelValueLabel => 'Nummer oder Adresse';

  @override
  String get contactUsDiscordLabel => 'Discord';

  @override
  String get contactUsEmailSubject => 'Lotti-Feedback';

  @override
  String get contactUsGithubLabel => 'GitHub';

  @override
  String get contactUsLabel => 'Kontaktiere uns';

  @override
  String get copyAsMarkdown => 'Als Markdown kopieren';

  @override
  String get copyAsText => 'Als Text kopieren';

  @override
  String get correctionExampleCancel => 'Abbrechen';

  @override
  String correctionExamplePending(int seconds) {
    return 'Korrektur wird in ${seconds}s gespeichert...';
  }

  @override
  String get correctionExamplesEmpty =>
      'Noch keine Korrekturen erfasst. Bearbeite ein Checklistenelement, um dein erstes Beispiel hinzuzufügen.';

  @override
  String get correctionExamplesSectionDescription =>
      'Wenn du Checklistenelemente manuell korrigierst, werden diese Korrekturen hier gespeichert und zur Verbesserung der KI-Vorschläge verwendet.';

  @override
  String get correctionExamplesSectionTitle => 'Checklisten-Korrekturbeispiele';

  @override
  String correctionExamplesWarning(int count, int max) {
    return 'Du hast $count Korrekturen. Nur die neuesten $max werden in KI-Prompts verwendet. Erwäge, alte oder redundante Beispiele zu löschen.';
  }

  @override
  String get coverArtChipActive => 'Titelbild';

  @override
  String get coverArtChipSet => 'Titelbild setzen';

  @override
  String get coverArtGenerationComplete => 'Titelbild fertig!';

  @override
  String get coverArtGenerationDismissHint =>
      'Du kannst dies schließen — die Generierung läuft im Hintergrund weiter';

  @override
  String get coverArtPasteFailed => 'Titelbild konnte nicht eingefügt werden';

  @override
  String get coverArtPasteFromClipboard => 'Als Titelbild einfügen';

  @override
  String get coverArtPasteFromClipboardHint =>
      'Macht das Bild aus deiner Zwischenablage zum Titelbild dieser Aufgabe.';

  @override
  String get createButton => 'Erstellen';

  @override
  String get createCategoryTitle => 'Kategorie erstellen';

  @override
  String get createEntryLabel => 'Neuen Eintrag erstellen';

  @override
  String get createEntryTitle => 'Hinzufügen';

  @override
  String get createEntryTriggerHintFull =>
      'Notiz, Checkliste, Sprachnotiz, Bild und mehr hinzufügen';

  @override
  String get customColor => 'Benutzerdefinierte Farbe';

  @override
  String get dailyOsBriefingEmpty =>
      'Für diesen Tag ist noch nichts fällig, geplant oder erfasst.';

  @override
  String dailyOsBriefingFailed(String reason) {
    return 'Das Briefing konnte nicht geschrieben werden: $reason';
  }

  @override
  String get dailyOsBriefingIntro =>
      'Wo der Tag steht und was noch bleibt, geschrieben, wenn du fragst.';

  @override
  String get dailyOsBriefingNoModel =>
      'Richte ein Modell für Daily OS ein, damit es das Briefing schreiben kann.';

  @override
  String get dailyOsBriefingOpen => 'Briefing';

  @override
  String dailyOsBriefingOutdated(String time) {
    return 'Geschrieben: $time. Der Tag ist weitergegangen.';
  }

  @override
  String get dailyOsBriefingReadAloud => 'Briefing vorlesen';

  @override
  String get dailyOsBriefingTimeLabel => 'Zeit';

  @override
  String get dailyOsBriefingUnreadable =>
      'Die Antwort des Modells enthielt kein Briefing. Versuch es noch einmal.';

  @override
  String get dailyOsBriefingWriting => 'Briefing wird geschrieben';

  @override
  String get dailyOsDayPlan => 'Tagesplan';

  @override
  String get dailyOsDayViewPanelHide => 'Tagesansicht ausblenden';

  @override
  String get dailyOsDayViewPanelShow => 'Tagesansicht anzeigen';

  @override
  String get dailyOsEveningPlanBannerStart => 'Morgen planen, 3 Minuten';

  @override
  String get dailyOsEveningPlanBannerStartCta => 'Jetzt planen';

  @override
  String get dailyOsEveningPlanGoalStatement =>
      'Jeden Abend bekommt der nächste Tag einen Plan: eine wichtigste Aufgabe und ein paar weitere.';

  @override
  String get dailyOsEveningPlanGoalTitle => 'Morgen ist geplant';

  @override
  String get dailyOsEveningPlanSettingsDescription =>
      'Ein kurzer Chat, der den nächsten Tag plant: eine wichtigste Aufgabe, ein paar weitere und ein erster Schritt.';

  @override
  String get dailyOsEveningPlanSettingsEnable => 'Jeden Abend anbieten';

  @override
  String get dailyOsEveningPlanSettingsEnableDescription =>
      'Legt ein Ziel an, das an jedem Tag erledigt ist, an dem du einen Plan speicherst.';

  @override
  String get dailyOsEveningPlanSettingsFollow =>
      'Direkt anbieten, sobald dieses Ziel für den Tag erledigt ist';

  @override
  String get dailyOsEveningPlanSettingsReminder => 'Spätestens anbieten um';

  @override
  String get dailyOsEveningPlanStartNow => 'Morgen planen';

  @override
  String get dailyOsEveningPlanTitle => 'Abendplanung';

  @override
  String get dailyOsNextActivityActionFailed =>
      'Die Aktion wurde nicht abgeschlossen. Deine Aufnahme ist weiterhin sicher — versuch es erneut.';

  @override
  String get dailyOsNextActivityDaySummary => 'Tageszusammenfassung';

  @override
  String get dailyOsNextActivityDeleteDialogBody =>
      'Die Aufnahme und ihre ausstehende Transkription werden aus diesem Tag entfernt.';

  @override
  String get dailyOsNextActivityDeleteDialogTitle => 'Diese Aufnahme löschen?';

  @override
  String get dailyOsNextActivityDeleteRecording => 'Löschen';

  @override
  String get dailyOsNextActivityEmpty => 'Noch keine Aufnahmen oder Check-ins.';

  @override
  String get dailyOsNextActivityHandled => 'Erledigt';

  @override
  String dailyOsNextActivityHandledCount(int count) {
    return '$count erledigt';
  }

  @override
  String get dailyOsNextActivityLoadFailed =>
      'Deine gespeicherte Aktivität ist weiterhin auf diesem Gerät, konnte aber gerade nicht geladen werden.';

  @override
  String get dailyOsNextActivityMissingAudio =>
      'Dieser Eintrag bleibt erhalten, aber die Audiodatei ist auf diesem Gerät nicht verfügbar. Stell die Datei wieder her und versuch es dann erneut.';

  @override
  String get dailyOsNextActivityNeedsAttention => 'Prüfung nötig';

  @override
  String get dailyOsNextActivityNeedsYou => 'Wartet auf dich';

  @override
  String get dailyOsNextActivityOpenSetup => 'Transkription einrichten';

  @override
  String get dailyOsNextActivityPlanAvailable =>
      'Dein Tagesplan ist verfügbar.';

  @override
  String get dailyOsNextActivityPlanCreated => 'Plan erstellt';

  @override
  String get dailyOsNextActivityReady => 'Bereit';

  @override
  String get dailyOsNextActivityRetry => 'Transkription erneut versuchen';

  @override
  String get dailyOsNextActivityRetryLoad => 'Erneut laden';

  @override
  String get dailyOsNextActivitySaved => 'Lokal gespeichert';

  @override
  String get dailyOsNextActivitySetupRequired =>
      'Deine Aufnahme ist sicher. Richte ein Modell für Audiotranskription ein und versuch es dann erneut.';

  @override
  String get dailyOsNextActivitySubmitted => 'Zum Tag hinzugefügt';

  @override
  String get dailyOsNextActivityTranscribing => 'Wird transkribiert';

  @override
  String get dailyOsNextActivityTranscriptPending =>
      'Deine Aufnahme ist gespeichert. Das Transkript steht noch aus.';

  @override
  String get dailyOsNextActivityUseToPlan => 'Für den Tagesplan verwenden';

  @override
  String get dailyOsNextActivityUseToRefine => 'Zum Anpassen verwenden';

  @override
  String get dailyOsNextActivityVoiceNote => 'Sprachnotiz';

  @override
  String dailyOsNextActivityWaitingCount(int count) {
    return '$count offen';
  }

  @override
  String get dailyOsNextActivityWaitingForNetwork => 'Warte auf Verbindung';

  @override
  String dailyOsNextAgendaBudgetLeft(String duration) {
    return 'noch $duration Budget';
  }

  @override
  String dailyOsNextAgendaBudgetOver(String duration) {
    return '$duration über Budget';
  }

  @override
  String get dailyOsNextAgendaBudgetUsed => 'Budget aufgebraucht';

  @override
  String dailyOsNextAgendaCapacityOf(String capacity) {
    return 'von $capacity';
  }

  @override
  String dailyOsNextAgendaDoneOf(int done, int total) {
    return '$done von $total erledigt';
  }

  @override
  String dailyOsNextAgendaDoneRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Punkte erledigt',
      one: '1 Punkt erledigt',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaDue => 'Fällig';

  @override
  String get dailyOsNextAgendaDueNotPlanned => 'Fällig und nicht geplant';

  @override
  String get dailyOsNextAgendaFocus => 'Fokus';

  @override
  String get dailyOsNextAgendaFocusClear => 'Fokus entfernen';

  @override
  String get dailyOsNextAgendaFocusDone => 'Erledigt';

  @override
  String get dailyOsNextAgendaFocusPick => 'Wähle den Fokus des Tages';

  @override
  String dailyOsNextAgendaGoalLeft(String amount, int days, String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': 'heute noch $amount',
        'week': 'diese Woche noch $amount',
        'month': 'diesen Monat noch $amount',
        'other': 'noch $amount · letzte $days Tage',
      },
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextAgendaGoalReached(int days, String period, String reading) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$reading heute',
        'week': '$reading diese Woche',
        'month': '$reading diesen Monat',
        'other': '$reading in $days Tagen',
      },
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaHideDone => 'Erledigte Punkte ausblenden';

  @override
  String dailyOsNextAgendaLeftOf(int left, int total) {
    return '$left von $total offen';
  }

  @override
  String get dailyOsNextAgendaNoPlanTitle => 'Noch kein Plan für diesen Tag.';

  @override
  String get dailyOsNextAgendaNow => 'Jetzt';

  @override
  String get dailyOsNextAgendaPlanDone => 'Plan erledigt';

  @override
  String get dailyOsNextAgendaShowAll => 'Alles';

  @override
  String get dailyOsNextAgendaShowDone => 'Erledigte Punkte zeigen';

  @override
  String get dailyOsNextAgendaShowLeft => 'Noch offen';

  @override
  String dailyOsNextAgendaSoFar(String duration) {
    return 'bisher $duration';
  }

  @override
  String dailyOsNextAgendaSpent(String duration) {
    return '$duration aufgewendet';
  }

  @override
  String get dailyOsNextAgendaStateDone => 'Erledigt';

  @override
  String get dailyOsNextAgendaStateInProgress => 'In Arbeit';

  @override
  String get dailyOsNextAgendaStateOpen => 'Offen';

  @override
  String get dailyOsNextAgendaStateOverdue => 'Überfällig';

  @override
  String get dailyOsNextAgendaStateUntouched => 'Keine Zeit erfasst';

  @override
  String dailyOsNextAgendaTimeInAll(String duration) {
    return '$duration insgesamt';
  }

  @override
  String get dailyOsNextAgendaTimeNoTask => 'Ohne Aufgabe';

  @override
  String get dailyOsNextAgendaTimeSpent => 'Aufgewendete Zeit';

  @override
  String get dailyOsNextAgendaTimeSpentToday => 'Heute aufgewendete Zeit';

  @override
  String get dailyOsNextBlockCreateEvent => 'Ereignis erstellen';

  @override
  String get dailyOsNextBlockCreateTask => 'Aufgabe erstellen';

  @override
  String get dailyOsNextBlockEditCategoryLabel => 'Kategorie';

  @override
  String get dailyOsNextBlockEditFailed =>
      'Der Block konnte nicht aktualisiert werden — versuch es nochmal.';

  @override
  String get dailyOsNextBlockEditNameLabel => 'Titel';

  @override
  String get dailyOsNextBlockEditOpenEvent => 'Ereignis öffnen';

  @override
  String get dailyOsNextBlockEditOpenTask => 'Aufgabe öffnen';

  @override
  String get dailyOsNextBlockEditSave => 'Änderungen speichern';

  @override
  String get dailyOsNextBlockEditSaved => 'Zeitplan aktualisiert.';

  @override
  String get dailyOsNextBlockEditTimeLabel => 'Start und Ende';

  @override
  String get dailyOsNextBlockEditTitle => 'Block bearbeiten';

  @override
  String get dailyOsNextBlockEditTooltip => 'Block bearbeiten';

  @override
  String get dailyOsNextBlockEditWhyLabel => 'Warum zu dieser Zeit';

  @override
  String get dailyOsNextBlockEventCreated => 'Ereignis erstellt.';

  @override
  String get dailyOsNextBlockEventCreatedNotLinked =>
      'Ereignis erstellt, aber nicht mit diesem Block verknüpft.';

  @override
  String get dailyOsNextBlockEventLinked => 'Mit dem Ereignis verknüpft.';

  @override
  String get dailyOsNextBlockEventUnlinked =>
      'Verknüpfung mit dem Ereignis gelöst.';

  @override
  String get dailyOsNextBlockLinked => 'Mit der Aufgabe verknüpft.';

  @override
  String get dailyOsNextBlockLinkEvent => 'Mit Ereignis verknüpfen';

  @override
  String get dailyOsNextBlockLinkTask => 'Mit Aufgabe verknüpfen';

  @override
  String get dailyOsNextBlockMoveTooltip => 'Block verschieben';

  @override
  String get dailyOsNextBlockRemove => 'Aus dem Plan entfernen';

  @override
  String get dailyOsNextBlockRemoved => 'Aus dem Plan entfernt.';

  @override
  String get dailyOsNextBlockResizeEndTooltip => 'Ende anpassen';

  @override
  String get dailyOsNextBlockResizeStartTooltip => 'Start anpassen';

  @override
  String get dailyOsNextBlockTaskCreated => 'Aufgabe erstellt.';

  @override
  String get dailyOsNextBlockTaskCreatedNotLinked =>
      'Aufgabe erstellt, aber nicht mit diesem Block verknüpft.';

  @override
  String get dailyOsNextBlockUnlinked => 'Verknüpfung mit der Aufgabe gelöst.';

  @override
  String get dailyOsNextBlockUnlinkEvent => 'Verknüpfung lösen';

  @override
  String get dailyOsNextBlockUnlinkTask => 'Verknüpfung lösen';

  @override
  String dailyOsNextBriefingBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du hast $count Blöcke geplant.',
      one: 'Du hast einen Block geplant.',
      zero: 'Noch ist nichts geplant.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingCapacityLabel(String breakdown) {
    return 'Geplante Zeit nach Kategorie: $breakdown';
  }

  @override
  String dailyOsNextBriefingDoneCaption(int count) {
    return '$count erledigt';
  }

  @override
  String dailyOsNextBriefingDueTasks(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done von $total fälligen Aufgaben erledigt.',
      one: '$done von 1 fälligen Aufgabe erledigt.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingFocus(String title) {
    return 'Fokus: $title.';
  }

  @override
  String dailyOsNextBriefingFocusDone(String title) {
    return 'Fokus erledigt: $title.';
  }

  @override
  String dailyOsNextBriefingFree(String duration) {
    return 'Du hast noch $duration frei.';
  }

  @override
  String dailyOsNextBriefingFreeCaption(String duration) {
    return '$duration frei';
  }

  @override
  String get dailyOsNextBriefingFullyBooked => 'Dein Tag ist voll verplant.';

  @override
  String dailyOsNextBriefingGoals(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done von $total Zielen erreicht.',
      one: '$done von 1 Ziel erreicht.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHoursAndMinutes(String hours, String minutes) {
    return '$hours und $minutes';
  }

  @override
  String dailyOsNextBriefingLongest(String title, String duration) {
    return 'Am längsten ist $title, mit $duration.';
  }

  @override
  String dailyOsNextBriefingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingMoreCategories(int count) {
    return '+$count weitere';
  }

  @override
  String dailyOsNextBriefingNext(String time, String title) {
    return 'Als Nächstes um $time: $title.';
  }

  @override
  String dailyOsNextBriefingNextFocus(String time) {
    return 'Als Nächstes um $time: dein Fokus.';
  }

  @override
  String get dailyOsNextBriefingNoPlan =>
      'Für diesen Tag gibt es noch keinen Plan. Ein kurzes Check-in erstellt einen.';

  @override
  String get dailyOsNextBriefingNothingLeft =>
      'Für heute ist nichts mehr geplant.';

  @override
  String dailyOsNextBriefingOverCaption(String duration) {
    return '$duration zu viel';
  }

  @override
  String dailyOsNextBriefingPlannedCaption(String duration) {
    return '$duration geplant';
  }

  @override
  String get dailyOsNextBriefingPlayTooltip => 'Deinen Tag anhören';

  @override
  String get dailyOsNextBriefingStopTooltip => 'Briefing stoppen';

  @override
  String dailyOsNextBriefingTrackedCaption(String duration) {
    return '$duration erfasst';
  }

  @override
  String get dailyOsNextCaptureRecordingSavedStatus => 'Aufnahme gespeichert';

  @override
  String get dailyOsNextCapturesPanelTitle => 'Aufnahmen';

  @override
  String get dailyOsNextCategoryFilterAll => 'Alle Kategorien';

  @override
  String get dailyOsNextDayAgentStatusAttention => 'Braucht Aufmerksamkeit';

  @override
  String get dailyOsNextDayAgentStatusDayClosed => 'Tag abgeschlossen';

  @override
  String get dailyOsNextDayAgentStatusWorking => 'Plant…';

  @override
  String dailyOsNextDayAgentTokensToday(int tokens) {
    return '$tokens Tokens für die Planung dieses Tages';
  }

  @override
  String get dailyOsNextDayBack => 'Zurück';

  @override
  String get dailyOsNextDayDeleteDialogBody =>
      'Die geplanten Blöcke für diesen Tag werden entfernt. Deine Aufnahmen und ihre Audio-Dateien bleiben in deinem Journal.';

  @override
  String get dailyOsNextDayDeleteDialogCancel => 'Abbrechen';

  @override
  String get dailyOsNextDayDeleteDialogConfirm => 'Löschen';

  @override
  String get dailyOsNextDayDeleteDialogTitle => 'Diesen Plan löschen?';

  @override
  String get dailyOsNextDayMenuDeletePlan => 'Plan löschen';

  @override
  String get dailyOsNextDayMenuSettings => 'Daily-OS-Einstellungen';

  @override
  String get dailyOsNextDayMoreTooltip => 'Mehr';

  @override
  String dailyOsNextDayOverline(String lead, String detail) {
    return '$lead · $detail';
  }

  @override
  String get dailyOsNextDayRelationToday => 'Heute';

  @override
  String get dailyOsNextDayRelationTomorrow => 'Morgen';

  @override
  String get dailyOsNextDayRelationYesterday => 'Gestern';

  @override
  String get dailyOsNextDayTitle => 'Dein Tag';

  @override
  String get dailyOsNextDayWhyChipLabel => 'Warum';

  @override
  String get dailyOsNextDraftingRetry => 'Erneut versuchen';

  @override
  String get dailyOsNextEditTitleHint => 'Titel bearbeiten';

  @override
  String get dailyOsNextGenericError =>
      'Etwas ist schiefgelaufen. Versuch es gleich noch mal.';

  @override
  String dailyOsNextKnowledgeNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Beobachtungen — prüfen',
      one: '1 Beobachtung — prüfen',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapAfternoon => 'Nachmittag';

  @override
  String get dailyOsNextMapEarlier => 'Früherer Eintrag';

  @override
  String get dailyOsNextMapEmpty => 'An diesem Tag wurde nichts aufgezeichnet.';

  @override
  String get dailyOsNextMapEvening => 'Abend';

  @override
  String get dailyOsNextMapHours => 'Stunden des Tages';

  @override
  String get dailyOsNextMapLater => 'Späterer Eintrag';

  @override
  String get dailyOsNextMapMorning => 'Vormittag';

  @override
  String get dailyOsNextMapNoPosition => 'Kein Standort gespeichert';

  @override
  String dailyOsNextMapNoPositionBetween(String before, String after) {
    return 'Kein Standort gespeichert · zwischen $before und $after';
  }

  @override
  String get dailyOsNextMapOpenEntry => 'Eintrag öffnen';

  @override
  String get dailyOsNextMapRemovePlace => 'Standort entfernen';

  @override
  String get dailyOsNextMapRemovePlaceFailed =>
      'Der Standort konnte nicht entfernt werden — versuch es noch einmal';

  @override
  String get dailyOsNextMapRemovePlaceMessage =>
      'Der Eintrag bleibt. Sein Standort wird auf all deinen Geräten gelöscht und lässt sich nicht wiederherstellen.';

  @override
  String dailyOsNextMapRemovePlaceOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count weitere Einträge dieses Tages sind hier entstanden und behalten ihren Standort.',
      one: '1 weiterer Eintrag dieses Tages ist hier entstanden und behält seinen Standort.',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapRemovePlaceTitle => 'Diesen Standort entfernen?';

  @override
  String get dailyOsNextMapRoughPosition =>
      'Nur ein ungefährer Standort gespeichert';

  @override
  String get dailyOsNextMapTwoFingers => 'Karte mit zwei Fingern bewegen';

  @override
  String get dailyOsNextMapWholeDay => 'Ganzer Tag';

  @override
  String get dailyOsNextPlanViewActivity => 'Aktivität';

  @override
  String get dailyOsNextPlanViewAgenda => 'Agenda';

  @override
  String get dailyOsNextPlanViewDay => 'Tag';

  @override
  String get dailyOsNextPlanViewMap => 'Karte';

  @override
  String get dailyOsNextRefineDiffDropped => 'Verworfen';

  @override
  String get dailyOsNextRefineDiffNewTask => 'Neue Aufgabe';

  @override
  String get dailyOsNextRenameFailed =>
      'Umbenennen fehlgeschlagen — versuch es nochmal.';

  @override
  String get dailyOsNextTimelineActual => 'Ist';

  @override
  String get dailyOsNextTimelineArrange => 'Blöcke anordnen';

  @override
  String get dailyOsNextTimelineArrangeShort => 'Anordnen';

  @override
  String get dailyOsNextTimelineBothLanes => 'Beide Spalten';

  @override
  String get dailyOsNextTimelineOneLane => 'Eine Spalte';

  @override
  String get dailyOsNextTimelinePlanned => 'Plan';

  @override
  String dailyOsNextTimelineSessionOf(int index, int total) {
    return 'Sitzung $index von $total';
  }

  @override
  String get dailyOsNextTimelineShowBoth => 'Plan und Ist gemeinsam anzeigen';

  @override
  String get dailyOsNextTimelineShowPaged =>
      'Plan und Ist zum Wischen anzeigen';

  @override
  String get dailyOsNextTimelineTracked => 'erfasst';

  @override
  String dailyOsNextTimeSpentEarlierSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frühere Sitzungen',
      one: '1 frühere Sitzung',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextTimeSpentShowLess => 'Weniger anzeigen';

  @override
  String dailyOsNextTimeSpentSummary(String duration, int completedCount) {
    return '$duration · $completedCount erledigt';
  }

  @override
  String get dailyOsNextTimeSpentTitle => 'Heute bisher';

  @override
  String get dailyOsNextWeekStripNextWeek => 'Nächste Woche';

  @override
  String get dailyOsNextWeekStripPreviousWeek => 'Vorige Woche';

  @override
  String dailyOsNextWeekStripSelectDay(String date) {
    return '$date auswählen';
  }

  @override
  String dailyOsPlanCardChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen am Plan',
      one: '1 Änderung am Plan',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardDay(String day) {
    return 'Plan für $day';
  }

  @override
  String get dailyOsPlanCardDiscard => 'Verwerfen';

  @override
  String dailyOsPlanCardDiscardChange(String title) {
    return 'Änderung an $title verwerfen';
  }

  @override
  String get dailyOsPlanCardDiscarded => 'Verworfen';

  @override
  String dailyOsPlanCardFill(String range) {
    return '$range füllen';
  }

  @override
  String get dailyOsPlanCardKeep => 'Als Entwurf behalten';

  @override
  String get dailyOsPlanCardKept => 'Entwurf behalten';

  @override
  String dailyOsPlanCardLeftOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fällige Aufgaben offen gelassen',
      one: '1 fällige Aufgabe offen gelassen',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardNothing => 'Nichts zu speichern';

  @override
  String get dailyOsPlanCardNotSaved => 'Nicht gespeichert';

  @override
  String dailyOsPlanCardOpenDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fällige Aufgaben haben keinen Platz',
      one: '1 fällige Aufgabe hat keinen Platz',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardPutBack => 'Zurückholen';

  @override
  String dailyOsPlanCardPutBackNamed(String title) {
    return '$title zurückholen';
  }

  @override
  String dailyOsPlanCardRemove(String title) {
    return '$title entfernen';
  }

  @override
  String get dailyOsPlanCardReplaced => 'Durch einen neueren Entwurf ersetzt';

  @override
  String get dailyOsPlanCardReview => 'Ansehen';

  @override
  String dailyOsPlanCardSaveBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Blöcke speichern',
      one: '1 Block speichern',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen speichern',
      one: '1 Änderung speichern',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Blöcke gespeichert',
      one: '1 Block gespeichert',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen gespeichert',
      one: '1 Änderung gespeichert',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveLeaveOpen(int count, int open) {
    return '$count speichern, $open offen lassen';
  }

  @override
  String get dailyOsPlanCardTimeSuggested => 'Zeit vorgeschlagen';

  @override
  String get dailyOsPlanCardToday => 'Plan für heute';

  @override
  String get dailyOsPlanCardWaiting => 'Entwurf nicht gespeichert';

  @override
  String dailyOsPlanChangeFrom(String time) {
    return 'Ab $time';
  }

  @override
  String dailyOsPlannerBriefingDue(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done von $total fälligen Aufgaben erledigt',
      one: '$done von 1 fälligen Aufgabe erledigt',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingFirst(String time, String title) {
    return 'Zuerst um $time: $title.';
  }

  @override
  String dailyOsPlannerBriefingGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ziele erreicht',
      one: '1 Ziel erreicht',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingLeaving(String time) {
    return 'Aufbruch um $time';
  }

  @override
  String dailyOsPlannerBriefingNow(String title, String time) {
    return 'Jetzt: $title, bis $time.';
  }

  @override
  String get dailyOsPlannerChatClose => 'Chat schließen';

  @override
  String get dailyOsPlannerChatEmpty =>
      'Sag mir, was dieser Tag enthalten soll. Ich entwerfe den Plan neben dir und passe ihn an, während wir reden.';

  @override
  String get dailyOsPlannerChatFailedInactive =>
      'Der Planer für diesen Tag läuft nicht. Öffne oben seine Details, um ihn fortzusetzen oder zu entfernen.';

  @override
  String get dailyOsPlannerChatFailedNoAnswer =>
      'Der Planer hat keine Antwort fertiggebracht. Versuch es noch einmal oder bitte um weniger auf einmal.';

  @override
  String get dailyOsPlannerChatFailedNoChat =>
      'Dieser vergangene Tag hat keinen eigenen Chat. Er lässt sich hier nicht ändern.';

  @override
  String get dailyOsPlannerChatFailedNoModel =>
      'Für den Planer ist kein KI-Modell eingerichtet. Wähl eines in den Einstellungen.';

  @override
  String get dailyOsPlannerChatHint => 'Was willst du schaffen?';

  @override
  String get dailyOsPlannerChatOpen => 'Planen';

  @override
  String get dailyOsPlannerChatProposed => 'Vorgeschlagene Änderungen';

  @override
  String get dailyOsPlannerChatReadAloud => 'Antwort vorlesen';

  @override
  String get dailyOsPlannerChatSending => 'Plane…';

  @override
  String get dailyOsPlannerChatTitle => 'Planer';

  @override
  String dailyOsPlannerGoalAskAfter(String item, String block) {
    return 'Soll ich $item nach $block einplanen?';
  }

  @override
  String dailyOsPlannerGoalAskAt(String item, String time) {
    return 'Soll ich $item um $time einplanen?';
  }

  @override
  String dailyOsPlannerGoalBehind(String title) {
    return '$title liegt zurück.';
  }

  @override
  String dailyOsPlannerGoalBehindCount(String title, String count) {
    return '$title liegt zurück, $count.';
  }

  @override
  String get dailyOsPlannerGoalNoRoom => 'Heute ist dafür kein Platz mehr.';

  @override
  String dailyOsPlannerMissedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Für $count geplante Aufgaben ist keine Zeit erfasst. Wohin damit?',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerMissedOne(String title, String time) {
    return '$title war für $time geplant, und es ist keine Zeit dafür erfasst. Wohin damit?';
  }

  @override
  String get dailyOsPlannerOpenerAsk =>
      'Hast du feste Termine, bevor ich den Tag plane?';

  @override
  String get dailyOsPlannerOpenerAskChange => 'Was soll sich ändern?';

  @override
  String get dailyOsPlannerOpenerAskLeaving =>
      'Musst du zu einer bestimmten Zeit los?';

  @override
  String get dailyOsPlannerOpenerAskWithDue =>
      'Die plane ich zuerst ein. Hast du feste Termine?';

  @override
  String dailyOsPlannerOpenerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben sind an diesem Tag fällig:',
      one: 'Eine Aufgabe ist an diesem Tag fällig:',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerOpenerFull(String planned) {
    return 'Geplant: $planned. Der Tag ist voll.';
  }

  @override
  String dailyOsPlannerOpenerLeaving(String planned, String time) {
    return 'Geplant: $planned. Du gehst um $time.';
  }

  @override
  String dailyOsPlannerOpenerMore(int count) {
    return 'und $count weitere';
  }

  @override
  String dailyOsPlannerOpenerOver(String planned, String over) {
    return 'Geplant: $planned. Das ist $over mehr, als in den Tag passt.';
  }

  @override
  String get dailyOsPlannerOpenerPlanIt =>
      'Keine festen Termine, plan meinen Tag';

  @override
  String dailyOsPlannerOpenerPlanned(String planned, String free) {
    return 'Geplant: $planned. Noch frei: $free.';
  }

  @override
  String get dailyOsPlannerReplyAddIt => 'Ja, plan es ein';

  @override
  String get dailyOsPlannerReplyDone => 'Was habe ich heute geschafft?';

  @override
  String get dailyOsPlannerReplyLeave => 'Ich muss los um…';

  @override
  String get dailyOsPlannerReplyNotToday => 'Heute nicht';

  @override
  String get dailyOsPlannerReplyReplan => 'Plane den Rest des Tages neu';

  @override
  String get dailyOsPlannerReplyTooMuch => 'Das ist zu viel für einen Tag';

  @override
  String dailyOsPlannerSayAddAfter(String item, String block) {
    return 'Plan $item nach $block ein';
  }

  @override
  String dailyOsPlannerSayAddAt(String item, String time) {
    return 'Plan $item um $time ein';
  }

  @override
  String get dailyOsPlannerTaskProposalCreate => 'Aufgabe anlegen';

  @override
  String get dailyOsPlannerTaskProposalSkip => 'Überspringen';

  @override
  String get dailyOsSettingsChooseModelDescription =>
      'Überschreibe nur das Denkmodell des Planers.';

  @override
  String get dailyOsSettingsChooseModelTitle =>
      'Modellüberschreibung auswählen';

  @override
  String get dailyOsSettingsChooseProfileDescription =>
      'Überschreibe das gesamte Inferenzprofil für diesen Planer.';

  @override
  String get dailyOsSettingsChooseProfileTitle => 'Daily-OS-Profil auswählen';

  @override
  String get dailyOsSettingsDataDisclosure =>
      'Daily OS sendet relevante Aufgaben, Erfassungen, Pläne, gelernte Präferenzen und weiteren zusammengestellten Planungskontext zur Verarbeitung an den ausgewählten Anbieter.';

  @override
  String get dailyOsSettingsDefaultProfileDescription =>
      'Wird von Daily OS verwendet, sofern die Planer-Instanz keine Überschreibung hat.';

  @override
  String get dailyOsSettingsDefaultProfileMissing => 'Profil auswählen';

  @override
  String get dailyOsSettingsDefaultRestored =>
      'Daily-OS-Standard wiederhergestellt';

  @override
  String get dailyOsSettingsDirectOverrideActive =>
      'Direkte Modellüberschreibung ist aktiv.';

  @override
  String get dailyOsSettingsInferenceTitle => 'Standard-Inferenzprofil';

  @override
  String get dailyOsSettingsInstanceCurrentSetup =>
      'Aktuelle Planer-Konfiguration';

  @override
  String get dailyOsSettingsInstanceOverrideDescription =>
      'Verwende das Daily-OS-Standardprofil, wähle eine Profilüberschreibung oder überschreibe nur das Denkmodell dieses Planers.';

  @override
  String get dailyOsSettingsInstanceOverrideTitle => 'Daily-OS-Inferenz';

  @override
  String get dailyOsSettingsLocalDisclosure =>
      'Der ausgewählte Endpunkt befindet sich auf diesem Gerät.';

  @override
  String get dailyOsSettingsMapPrecise => 'Ungenaue Standorte ausblenden';

  @override
  String get dailyOsSettingsMapPreciseDescription =>
      'An Tagen mit genauen Standorten lässt der Tab „Karte“ solche weg, die mehr als 100 m danebenliegen können. Tage ohne genaue behalten alle.';

  @override
  String dailyOsSettingsModelChanged(String model) {
    return 'Daily OS verwendet jetzt $model';
  }

  @override
  String get dailyOsSettingsNameNudgeAction => 'Namen hinzufügen';

  @override
  String get dailyOsSettingsNameNudgeBody =>
      'Mit einem bevorzugten Namen werden Check-ins persönlicher. Du kannst auch ohne ihn weiterplanen.';

  @override
  String get dailyOsSettingsNameNudgeTitle =>
      'Wie soll Daily OS dich ansprechen?';

  @override
  String dailyOsSettingsProfileChanged(String profile) {
    return 'Daily OS verwendet jetzt $profile';
  }

  @override
  String get dailyOsSettingsProfileOverrideActive =>
      'Profilüberschreibung aktiv';

  @override
  String dailyOsSettingsRemoteDisclosure(String provider, String host) {
    return 'Daily OS sendet den zusammengestellten Planungskontext zur entfernten Verarbeitung an $provider unter $host.';
  }

  @override
  String get dailyOsSettingsSetupAction => 'Daily OS einrichten';

  @override
  String get dailyOsSettingsSetupRequiredBody =>
      'Daily OS braucht deine Anbieterwahl, bevor dein Planungskontext verarbeitet werden kann.';

  @override
  String get dailyOsSettingsSetupRequiredTitle => 'Inferenzprofil auswählen';

  @override
  String get dailyOsSettingsSubtitle =>
      'Lege fest, wie Daily OS dich anspricht und welches Inferenzprofil deine Tage plant.';

  @override
  String get dailyOsSettingsTitle => 'Daily OS';

  @override
  String get dailyOsSettingsTreeSubtitle =>
      'Planung, Personalisierung und KI-Anbieter';

  @override
  String get dailyOsSettingsUseDefault => 'Daily-OS-Standard verwenden';

  @override
  String get dailyOsSettingsUseDefaultDescription =>
      'Folge dem in den Daily-OS-Einstellungen ausgewählten Profil.';

  @override
  String get dailyOsTodayButton => 'Heute';

  @override
  String get dashboardActiveLabel => 'Aktiv';

  @override
  String get dashboardActiveSwitchDescription =>
      'Wird in der Dashboard-Liste angezeigt';

  @override
  String get dashboardAddChartsTitle => 'Diagramme';

  @override
  String get dashboardAddHabitButton => 'Gewohnheiten';

  @override
  String get dashboardAddHabitTitle => 'Gewohnheitsdiagramme';

  @override
  String get dashboardAddHealthButton => 'Gesundheit';

  @override
  String get dashboardAddHealthTitle => 'Gesundheitsdiagramme';

  @override
  String get dashboardAddMeasurementButton => 'Messungen';

  @override
  String get dashboardAddMeasurementTitle => 'Messdiagramme hinzufügen';

  @override
  String get dashboardAddMeasurementTooltip => 'Messung hinzufügen';

  @override
  String get dashboardAddSurveyButton => 'Umfragen';

  @override
  String get dashboardAddSurveyTitle => 'Umfragediagramme';

  @override
  String get dashboardAddWorkoutButton => 'Trainings';

  @override
  String get dashboardAddWorkoutTitle => 'Trainingsdiagramme';

  @override
  String get dashboardAggregationApplyImmediately =>
      'Wähle eine Zusammenfassung. Änderungen gelten sofort.';

  @override
  String get dashboardAggregationDailyAverage => 'Tagesdurchschnitt';

  @override
  String get dashboardAggregationDailyMax => 'Tägliches Maximum';

  @override
  String get dashboardAggregationDailyTotal => 'Tägliche Summe';

  @override
  String get dashboardAggregationHourlyTotal => 'Stündliche Summe';

  @override
  String get dashboardAggregationLabel => 'Aggregationsart:';

  @override
  String get dashboardAggregationTitle => 'Aggregationsart';

  @override
  String get dashboardAvailableChartsDescription =>
      'Wähle einen Typ, markiere ein oder mehrere Diagramme und füge sie hinzu.';

  @override
  String get dashboardAvailableChartsTitle => 'Diagramme nach Typ hinzufügen';

  @override
  String get dashboardCategoryLabel => 'Kategorie';

  @override
  String get dashboardChartNoData => 'Keine Daten in diesem Zeitraum';

  @override
  String get dashboardConfigurationDescription =>
      'Speichere das Dashboard und kopiere dann seine JSON-Konfiguration.';

  @override
  String get dashboardConfigurationTitle => 'Konfiguration exportieren';

  @override
  String get dashboardCopyHint =>
      'Dashboard-Konfiguration speichern & kopieren';

  @override
  String get dashboardCopyLabel => 'Speichern und JSON kopieren';

  @override
  String get dashboardCurrentChartsDescription =>
      'Ziehe zum Sortieren. Bei Messdiagrammen kannst du die Aggregation ändern.';

  @override
  String get dashboardCurrentChartsTitle => 'Diagramme auf diesem Dashboard';

  @override
  String get dashboardDeleteConfirm => 'Ja, dieses Dashboard löschen';

  @override
  String get dashboardDeleteHint => 'Dashboard löschen';

  @override
  String get dashboardDeleteQuestion => 'Möchtest du dieses Dashboard löschen?';

  @override
  String get dashboardDescriptionLabel => 'Beschreibung (optional)';

  @override
  String get dashboardEditAggregationLabel => 'Aggregation bearbeiten';

  @override
  String get dashboardHealthBloodPressure => 'Blutdruck';

  @override
  String get dashboardHealthDiastolic => 'Diastolisch';

  @override
  String get dashboardHealthSystolic => 'Systolisch';

  @override
  String dashboardMeasurementAddButtonWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Diagramme hinzufügen',
      one: '1 Diagramm hinzufügen',
    );
    return '$_temp0';
  }

  @override
  String dashboardMeasurementAggregationFor(String name) {
    return 'Diagrammmodus für $name';
  }

  @override
  String get dashboardMeasurementAggregationHelp =>
      'Wähle Messdiagramme aus. Passe den Diagrammmodus in ausgewählten Zeilen vor dem Hinzufügen an.';

  @override
  String get dashboardNameLabel => 'Dashboard-Name';

  @override
  String get dashboardNoChartsAdded =>
      'Noch keine Diagramme. Füge unten eins hinzu.';

  @override
  String get dashboardNoHabitsForCharts =>
      'Erstelle zuerst eine Gewohnheit, um Gewohnheitsdiagramme hinzuzufügen.';

  @override
  String get dashboardNoMeasurablesForCharts =>
      'Erstelle zuerst einen messbaren Wert, um Messdiagramme hinzuzufügen.';

  @override
  String get dashboardNotFound => 'Dashboard nicht gefunden';

  @override
  String get dashboardPrivateLabel => 'Privat';

  @override
  String get dashboardRemoveChartLabel => 'Diagramm entfernen';

  @override
  String get dashboardReorderChartLabel => 'Diagramm neu anordnen';

  @override
  String get dashboardTakeSurveyTooltip => 'Umfrage ausfüllen';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'beurteilt als $verdict';
  }

  @override
  String get defaultLanguage => 'Standardsprache';

  @override
  String get deleteButton => 'Löschen';

  @override
  String get deleteDeviceLabel => 'Aus Sync entfernen';

  @override
  String get demoAiNudgeBody =>
      'Die Demo-Welt enthält fiktive KI-Anbieter, daher können KI-Aktionen hier nicht wirklich laufen. Verbinde dein eigenes KI-Konto, um echte KI in der Demo zu nutzen. Dein Schlüssel bleibt in dieser Demo-Welt, außer du kopierst ihn beim Verlassen mit.';

  @override
  String get demoAiNudgeCancel => 'Jetzt nicht';

  @override
  String get demoAiNudgeConfirm => 'Echte KI einrichten';

  @override
  String get demoAiNudgeTitle => 'Die KI in der Demo ist nur gespielt';

  @override
  String get demoAiSetupSuccessBody =>
      'Diese Demo-Welt nutzt jetzt dein echtes KI-Konto. Dein Schlüssel bleibt hier, außer du kopierst ihn beim Verlassen mit.';

  @override
  String get demoAiSetupSuccessTitle => 'Echte KI ist aktiv';

  @override
  String get demoBannerExit => 'Beenden';

  @override
  String get demoBannerLabel => 'Demo-Welt';

  @override
  String get demoBannerSubtitle => 'Dein Journal bleibt unberührt';

  @override
  String get demoCopyBody =>
      'Wähle aus, welche Aufgaben und Einträge in dein Journal kopiert werden sollen.';

  @override
  String get demoCopyConfirm => 'Kopieren und beenden';

  @override
  String get demoCopyFailedToast =>
      'Das Kopieren deiner Demo-Daten hat nicht geklappt — in der Demo-Welt ist noch alles da, versuch es noch mal.';

  @override
  String get demoCopyProgress => 'Deine Arbeit wird kopiert…';

  @override
  String get demoCopySectionAiSetup => 'KI-Einrichtung';

  @override
  String get demoCopySectionEntries => 'Journaleinträge';

  @override
  String get demoCopySectionTasks => 'Aufgaben';

  @override
  String get demoCopySelectAll => 'Alle auswählen';

  @override
  String get demoCopyTitle => 'Meine Arbeit mitnehmen';

  @override
  String demoCopyToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge in dein Journal kopiert',
      one: '1 Eintrag in dein Journal kopiert',
    );
    return '$_temp0';
  }

  @override
  String get demoDeleteFailedToast =>
      'Die Demo-Daten konnten nicht gelöscht werden — versuch es noch mal.';

  @override
  String get demoEnterFailedToast =>
      'Die Demo-Welt konnte nicht geöffnet werden — versuch es noch mal.';

  @override
  String get demoEnteringProgress => 'Demo-Welt wird eingerichtet…';

  @override
  String get demoExitCandidatesError =>
      'Deine Arbeit zum Kopieren konnte nicht geprüft werden. Du kannst die Demo trotzdem verlassen.';

  @override
  String get demoExitConfirm => 'Demo beenden';

  @override
  String get demoExitFailedToast =>
      'Das Verlassen der Demo hat nicht geklappt — versuch es noch mal.';

  @override
  String get demoExitSheetBody =>
      'Deine Demo-Welt bleibt gespeichert — du kannst jederzeit zurückkommen.';

  @override
  String get demoExitSheetTitle => 'Demo verlassen?';

  @override
  String get demoExitTakeWork => 'Meine Arbeit mitnehmen…';

  @override
  String demoMediaDownloadCount(int completed, int total) {
    return '$completed von $total';
  }

  @override
  String get demoMediaDownloadProgress => 'Demo-Bilder werden heruntergeladen';

  @override
  String get demoMediaDownloadRetry =>
      'Einige Demo-Bilder konnten nicht heruntergeladen werden. Beim nächsten Start wird es erneut versucht.';

  @override
  String demoMediaPromptDownload(String size) {
    return 'Herunterladen ($size)';
  }

  @override
  String demoMediaPromptMessage(String size) {
    return 'Die Demo enthält Beispielfotos – ein Download von $size. Du kannst sie auch ohne erkunden: Unscharfe Vorschauen stehen dann für die Fotos.';
  }

  @override
  String get demoMediaPromptSkip => 'Ohne Fotos fortfahren';

  @override
  String get demoMediaPromptTitle => 'Demo-Fotos herunterladen?';

  @override
  String get demoOnboardingExplore => 'Mit Beispieldaten erkunden';

  @override
  String get demoSettingsDeleteConfirm =>
      'Demo-Welt und alle zugehörigen Daten löschen?';

  @override
  String get demoSettingsDeleteTitle => 'Demo-Daten löschen';

  @override
  String get demoSettingsDeleteToast => 'Demo-Daten gelöscht';

  @override
  String get demoSettingsExitTitle => 'Demo beenden';

  @override
  String get demoSettingsHealthImportUnavailable =>
      'Der Import von Gesundheitsdaten ist in der Demo-Welt nicht verfügbar';

  @override
  String get demoSettingsInsideSubtitle =>
      'Eine Pinguinkolonie mit Aufgaben, Gewohnheiten und Projekten und eine Reise um die Erde zum Durchfliegen';

  @override
  String get demoSettingsRealAiActiveSubtitle =>
      'Echte KI ist in dieser Demo-Welt eingerichtet';

  @override
  String get demoSettingsRealAiSubtitle =>
      'Nutze dein eigenes KI-Konto in der Demo-Welt';

  @override
  String get demoSettingsRealAiTitle => 'Echte KI in der Demo aktivieren';

  @override
  String get demoSettingsResetConfirm =>
      'Demo-Welt zurücksetzen? Alle deine Änderungen dort gehen verloren.';

  @override
  String get demoSettingsResetTitle => 'Demo-Daten zurücksetzen';

  @override
  String get demoSettingsResumeTitle => 'Zurück zur Demo-Welt';

  @override
  String get demoSettingsSyncUnavailable =>
      'Sync ist in der Demo-Welt nicht verfügbar';

  @override
  String get demoSettingsTrySubtitle =>
      'Erkunde Lotti mit Beispieldaten — dein Journal bleibt unberührt';

  @override
  String get demoSettingsTryTitle => 'Demo-Welt ausprobieren';

  @override
  String get demoTryButton => 'Demo ausprobieren';

  @override
  String get designPromptGenerationCardTitle => 'Design-Prompt';

  @override
  String get designSystemActionVariantTitle => 'Mit Aktion';

  @override
  String get designSystemActivatedLabel => 'Aktiv';

  @override
  String get designSystemAvatarAwayLabel => 'Abwesend';

  @override
  String get designSystemAvatarBusyLabel => 'Beschäftigt';

  @override
  String get designSystemAvatarConnectedLabel => 'Verbunden';

  @override
  String get designSystemAvatarEnabledLabel => 'Aktiviert';

  @override
  String get designSystemAvatarSizeMatrixTitle => 'Größenmatrix';

  @override
  String get designSystemAvatarStatusMatrixTitle => 'Statusmatrix';

  @override
  String get designSystemBackLabel => 'Zurück';

  @override
  String get designSystemBreadcrumbCurrentLabel => 'Breadcrumbs';

  @override
  String get designSystemBreadcrumbDesignSystemLabel => 'Design System';

  @override
  String get designSystemBreadcrumbHomeLabel => 'Start';

  @override
  String get designSystemBreadcrumbMobileLabel => 'Mobil';

  @override
  String get designSystemBreadcrumbProjectsLabel => 'Projekte';

  @override
  String get designSystemBreadcrumbSampleLabel => 'Breadcrumb';

  @override
  String get designSystemBreadcrumbTrailTitle => 'Breadcrumb-Pfad';

  @override
  String get designSystemCalendarPickerLabel => 'Kalenderauswahl';

  @override
  String get designSystemCalendarViewsTitle => 'Kalenderansichten';

  @override
  String get designSystemCalloutInfoSample =>
      'Ein informativer Ton: Rahmen und Symbol tragen die Farbe, die Nachricht bleibt kontrastreich.';

  @override
  String get designSystemCaptionDescriptionSample =>
      'Das Entfernen aller Benutzer hat dieses Projekt zurückgezogen. Füge Benutzer hinzu, um es erneut zu veröffentlichen.';

  @override
  String get designSystemCaptionIconLeftLabel => 'Symbol links';

  @override
  String get designSystemCaptionIconTopLabel => 'Symbol oben';

  @override
  String get designSystemCaptionNoIconLabel => 'Ohne Symbol';

  @override
  String get designSystemCaptionTitleSample => 'Überschrift';

  @override
  String get designSystemCaptionVariantsTitle => 'Caption-Varianten';

  @override
  String get designSystemCaptionWithActionsLabel => 'Mit Aktionen';

  @override
  String get designSystemCaptionWithoutActionsLabel => 'Ohne Aktionen';

  @override
  String get designSystemChatInputBusyLabel => 'Wartet auf eine Antwort';

  @override
  String get designSystemChatInputBusySample => 'Antwortet…';

  @override
  String get designSystemChatInputDraftSample =>
      'Heute Nachmittag von zwei bis fünf will ich mit dem Zug nach Berlin fahren und unterwegs die Folien für Montag fertig machen. Plan es so, dass die Steuer vorher erledigt ist.';

  @override
  String get designSystemChatInputErrorLabel => 'Nicht angekommen';

  @override
  String get designSystemChatInputErrorSample =>
      'Das ist nicht angekommen. Deine Worte sind noch da.';

  @override
  String get designSystemChatInputHelperSample =>
      'Tippe @, um eine Kategorie zu nennen';

  @override
  String get designSystemChatInputHintSample => 'Frag irgendwas…';

  @override
  String get designSystemChatInputIdleLabel => 'Leer';

  @override
  String get designSystemChatInputMentionDraftSample =>
      'Was ist überfällig in @Ar';

  @override
  String get designSystemChatInputMentionLabel => 'Eine Kategorie mit @ nennen';

  @override
  String get designSystemChatInputMentionWoodworking => 'Holzarbeiten';

  @override
  String get designSystemChatInputMentionWork => 'Arbeit';

  @override
  String get designSystemChatInputMentionWorkshop =>
      'Arbeitstreffen vorbereiten';

  @override
  String get designSystemChatInputPartialSample =>
      'Heute Nachmittag von zwei bis fünf will ich';

  @override
  String get designSystemChatInputProofreadLabel =>
      'Gesagt — lesen, dann senden';

  @override
  String get designSystemChatInputRecordingLabel => 'Aufnahme';

  @override
  String get designSystemChatInputStatesTitle => 'Zustände der Chat-Eingabe';

  @override
  String get designSystemChatInputTranscribingLabel => 'Transkription';

  @override
  String get designSystemCheckboxLabel => 'Checkbox';

  @override
  String get designSystemContextMenuDeleteLabel => 'Löschen';

  @override
  String get designSystemContextMenuVariantsTitle => 'Kontextmenü-Varianten';

  @override
  String get designSystemCountdownVariantTitle => 'Mit Countdown';

  @override
  String get designSystemDateCardsTitle => 'Datumskarten';

  @override
  String get designSystemDefaultLabel => 'Standard';

  @override
  String get designSystemDisabledLabel => 'Deaktiviert';

  @override
  String get designSystemDividerLabelText => 'Trennlinienlabel';

  @override
  String get designSystemDropdownComboboxTitle => 'Kombinationsfeld';

  @override
  String get designSystemDropdownFieldLabel => 'Label';

  @override
  String get designSystemDropdownInputLabel => 'Eingabe';

  @override
  String get designSystemDropdownListTitle => 'Dropdown-Liste';

  @override
  String get designSystemDropdownMultiselectInputLabel => 'Teams auswählen';

  @override
  String get designSystemDropdownMultiselectTitle => 'Mehrfachauswahl';

  @override
  String get designSystemDropdownOptionAnalytics => 'Analytics';

  @override
  String get designSystemDropdownOptionBackend => 'Backend';

  @override
  String get designSystemDropdownOptionDesign => 'Design';

  @override
  String get designSystemDropdownOptionFrontend => 'Frontend';

  @override
  String get designSystemDropdownOptionGrowth => 'Growth';

  @override
  String get designSystemDropdownOptionMobile => 'Mobile';

  @override
  String get designSystemDropdownOptionQa => 'QA';

  @override
  String get designSystemErrorLabel => 'Fehler';

  @override
  String get designSystemFileUploadClickLabel => 'Zum Hochladen klicken';

  @override
  String get designSystemFileUploadCompleteLabel => 'Fertig';

  @override
  String get designSystemFileUploadDefaultLabel => 'Standard';

  @override
  String get designSystemFileUploadDragLabel => 'oder per Drag & Drop';

  @override
  String get designSystemFileUploadDropZoneSectionTitle => 'Ablagezone';

  @override
  String get designSystemFileUploadErrorLabel => 'Fehler';

  @override
  String get designSystemFileUploadFailedText => 'Upload fehlgeschlagen';

  @override
  String get designSystemFileUploadHintText =>
      'SVG, PNG, JPG oder GIF (max. 800×400px)';

  @override
  String get designSystemFileUploadHoverLabel => 'Hover';

  @override
  String get designSystemFileUploadItemSectionTitle => 'Datei-Elemente';

  @override
  String get designSystemFileUploadRetryLabel => 'Erneut versuchen';

  @override
  String get designSystemFileUploadUploadingLabel => 'Wird hochgeladen';

  @override
  String get designSystemFilledLabel => 'Gefüllt';

  @override
  String get designSystemHeaderApiDocumentationLabel => 'API-Dokumentation';

  @override
  String get designSystemHeaderBackActionLabel => 'Zurück';

  @override
  String get designSystemHeaderDesktopSectionTitle => 'Desktop';

  @override
  String get designSystemHeaderHelpActionLabel => 'Hilfe';

  @override
  String get designSystemHeaderMobileSectionTitle => 'Mobil';

  @override
  String get designSystemHeaderNotificationsActionLabel => 'Benachrichtigungen';

  @override
  String get designSystemHeaderSearchActionLabel => 'Suchen';

  @override
  String get designSystemHorizontalLabel => 'Horizontal';

  @override
  String get designSystemHoverLabel => 'Hover';

  @override
  String get designSystemInfoLabel => 'Info';

  @override
  String get designSystemInputErrorSample => 'Dieses Feld ist erforderlich';

  @override
  String get designSystemInputHelperSample => 'Gib deinen Namen ein';

  @override
  String get designSystemInputHintSample => 'Platzhalter...';

  @override
  String get designSystemInputLabelSample => 'Label';

  @override
  String get designSystemInputVariantsTitle => 'Eingabefeld-Varianten';

  @override
  String get designSystemInputWithErrorLabel => 'Mit Fehler';

  @override
  String get designSystemInputWithHelperLabel => 'Mit Hilfstext';

  @override
  String get designSystemInputWithIconsLabel => 'Mit Symbolen';

  @override
  String get designSystemListItemActivatedLabel => 'Aktiviert';

  @override
  String get designSystemListItemOneLineLabel => 'Einzeilig';

  @override
  String get designSystemListItemSubtitleSample => 'Untertitel';

  @override
  String get designSystemListItemTitleSample => 'Titel';

  @override
  String get designSystemListItemTwoLinesLabel => 'Zweizeilig';

  @override
  String get designSystemListItemVariantsTitle => 'Listenelement-Varianten';

  @override
  String get designSystemListItemWithDividerLabel => 'Mit Trennlinie';

  @override
  String get designSystemMediumLabel => 'Mittel';

  @override
  String designSystemMyDailyDurationHoursMinutesCompact(
    int hours,
    int minutes,
  ) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get designSystemNavigationCollapsedLabel => 'Eingeklappt';

  @override
  String get designSystemNavigationDailyFilterSectionTitle => 'Tagesfilter';

  @override
  String get designSystemNavigationExpandedLabel => 'Ausgeklappt';

  @override
  String get designSystemNavigationFilterByBlockLabel => 'Nach Block filtern';

  @override
  String get designSystemNavigationHikingLabel => 'Wandern';

  @override
  String get designSystemNavigationHolidayLabel => 'Urlaub';

  @override
  String get designSystemNavigationInsightsLabel => 'Einblicke';

  @override
  String get designSystemNavigationLottiTasksLabel => 'Lotti-Aufgaben';

  @override
  String get designSystemNavigationMyDailyLabel => 'Mein Tag';

  @override
  String get designSystemNavigationNewLabel => 'Neu';

  @override
  String get designSystemNavigationPlaceholderLabel => 'Platzhalter';

  @override
  String get designSystemNavigationSidebarSectionTitle => 'Sidebar-Varianten';

  @override
  String get designSystemNavigationSubComponentsSectionTitle =>
      'Unterkomponenten';

  @override
  String get designSystemNavigationTabBarSectionTitle => 'Tableisten-Varianten';

  @override
  String get designSystemPressedLabel => 'Gedrückt';

  @override
  String get designSystemProgressBarChunkyLabel => 'Chunky';

  @override
  String get designSystemProgressBarLabelAndPercentageLabel =>
      'Label + Prozent';

  @override
  String get designSystemProgressBarLabelOnlyLabel => 'Nur Label';

  @override
  String get designSystemProgressBarOffLabel => 'Aus';

  @override
  String get designSystemProgressBarPercentageOnlyLabel => 'Prozent';

  @override
  String get designSystemProgressBarQuestBarLabel => 'Quest-Leiste';

  @override
  String get designSystemProgressBarQuestLabel => 'Mega-Preis-Label';

  @override
  String get designSystemProgressBarSampleLabel => 'Progress-Bar-Label';

  @override
  String get designSystemRadioButtonLabel => 'Radio-Button';

  @override
  String get designSystemScrollbarSizesTitle => 'Scrollbar-Größen';

  @override
  String get designSystemSearchClearLabel => 'Suche löschen';

  @override
  String get designSystemSearchFilledText => 'Lotti-Suche';

  @override
  String get designSystemSearchHintLabel => 'Benutzer eingeben';

  @override
  String get designSystemSelectedLabel => 'Ausgewählt';

  @override
  String get designSystemSizeScaleTitle => 'Größenskala';

  @override
  String get designSystemSmallLabel => 'Klein';

  @override
  String get designSystemSpinnerPlainLabel => 'Ohne Spur';

  @override
  String get designSystemSpinnerSkeletonPulseLabel => 'Puls';

  @override
  String get designSystemSpinnerSkeletonsTitle => 'Skelette';

  @override
  String get designSystemSpinnerSkeletonWaveLabel => 'Welle';

  @override
  String get designSystemSpinnerSpinnersTitle => 'Spinner';

  @override
  String get designSystemSpinnerTrackLabel => 'Mit Spur';

  @override
  String designSystemSplitButtonDropdownSemantics(String label) {
    return 'Optionen für $label öffnen';
  }

  @override
  String get designSystemStateMatrixTitle => 'Statusmatrix';

  @override
  String get designSystemSuccessLabel => 'Erfolg';

  @override
  String get designSystemTabBarTitle => 'Tab-Leiste';

  @override
  String get designSystemTabHeaderFiltersLabel => 'Filter';

  @override
  String get designSystemTabPendingLabel => 'Ausstehend';

  @override
  String get designSystemTaskListBlockedLabel => 'Blockiert';

  @override
  String get designSystemTaskListDefaultLabel => 'Standard';

  @override
  String get designSystemTaskListHoverLabel => 'Hover';

  @override
  String get designSystemTaskListItemSectionTitle => 'Aufgabenlisten-Varianten';

  @override
  String get designSystemTaskListOnHoldLabel => 'Pausiert';

  @override
  String get designSystemTaskListOpenLabel => 'Offen';

  @override
  String get designSystemTaskListPressedLabel => 'Gedrückt';

  @override
  String get designSystemTaskListSampleTime => '8:00-9:30';

  @override
  String get designSystemTaskListSampleTitle => 'Benutzertest';

  @override
  String get designSystemTaskListWithDividerLabel => 'Mit Trennlinie';

  @override
  String get designSystemTextareaErrorSample => 'Dieses Feld ist erforderlich';

  @override
  String get designSystemTextareaHelperSample => 'Gib deine Nachricht hier ein';

  @override
  String get designSystemTextareaHintSample => 'Etwas eingeben...';

  @override
  String get designSystemTextareaLabelSample => 'Label';

  @override
  String get designSystemTextareaVariantsTitle => 'Textarea-Varianten';

  @override
  String get designSystemTextareaWithCounterLabel => 'Mit Zähler';

  @override
  String get designSystemTextareaWithErrorLabel => 'Mit Fehler';

  @override
  String get designSystemTextareaWithHelperLabel => 'Mit Hilfstext';

  @override
  String get designSystemTieredTextTitle => 'Gestufter Text in drei Breiten';

  @override
  String get designSystemTimePickerFormatsTitle => 'Zeitformate';

  @override
  String get designSystemTimePickerTwelveHourLabel => '12-Stunden';

  @override
  String get designSystemTimePickerTwentyFourHourLabel => '24-Stunden';

  @override
  String get designSystemTitleOnlyVariantTitle => 'Nur-Titel-Variante';

  @override
  String get designSystemToastDetailsLabel => 'Benachrichtigungsdetails';

  @override
  String get designSystemToggleLabel => 'Toggle-Label';

  @override
  String get designSystemTooltipIconMessageSample =>
      'Hilfreiche Informationen zu diesem Feld';

  @override
  String get designSystemTooltipIconVariantsTitle => 'Tooltip-Symbol';

  @override
  String get designSystemUndoLabel => 'Rückgängig';

  @override
  String get designSystemVariantMatrixTitle => 'Variantenmatrix';

  @override
  String get designSystemVerticalLabel => 'Vertikal';

  @override
  String get designSystemWarningLabel => 'Warnung';

  @override
  String get designSystemWeeklyCalendarLabel => 'Wochenkalender';

  @override
  String get designSystemWithLabelLabel => 'Mit Label';

  @override
  String get desktopEmptyStateSelectDashboard =>
      'Wähle ein Dashboard aus, um Details anzuzeigen';

  @override
  String get desktopEmptyStateSelectProject =>
      'Wähle ein Projekt aus, um Details anzuzeigen';

  @override
  String get desktopEmptyStateSelectTask =>
      'Wähle eine Aufgabe aus, um Details anzuzeigen';

  @override
  String deviceDeletedSuccess(String deviceName) {
    return '$deviceName aus Sync entfernt';
  }

  @override
  String get deviceDeleteFailedGeneric =>
      'Das Gerät konnte nicht entfernt werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String deviceDeleteQuestion(String deviceName) {
    return '$deviceName aus deinem Sync-Konto entfernen? Das Gerät wird abgemeldet und muss neu gekoppelt werden, bevor es wieder synchronisieren kann.';
  }

  @override
  String get documentAskClearLine => 'Diese Zeile loslassen';

  @override
  String get documentAskFailed =>
      'Das hat nicht geklappt. Deine Worte stehen noch im Feld.';

  @override
  String get documentAskHint =>
      'Tippe eine Zeile an oder bitte um eine Änderung';

  @override
  String get documentAskLineHint => 'Was soll sich hier ändern?';

  @override
  String get documentChangeHide => 'Markierungen ausblenden';

  @override
  String documentChangeRunning(String model) {
    return '$model arbeitet daran';
  }

  @override
  String get documentChangeSee => 'Änderung ansehen';

  @override
  String get documentChangeTakenBack => 'Zurückgenommen';

  @override
  String get documentChangeUndoFailed =>
      'Das Dokument hat sich seitdem geändert. Geh stattdessen in den Versionen zurück.';

  @override
  String documentChatAbout(String title) {
    return 'Über $title';
  }

  @override
  String get documentChatAboutTask =>
      'Stattdessen über die ganze Aufgabe reden';

  @override
  String get documentChatOpen => 'Chat über dieses Dokument';

  @override
  String get documentChatOpenDocument => 'Öffnen';

  @override
  String documentChatWritten(String title) {
    return '„$title“ ist geschrieben.';
  }

  @override
  String get documentDecide => 'Entscheiden';

  @override
  String get documentDecideMessage => 'Lass uns das entscheiden.';

  @override
  String get documentEditBold => 'Fett';

  @override
  String get documentEditDiscard => 'Verwerfen';

  @override
  String get documentEditDiscardMessage =>
      'Was du seit dem Öffnen geschrieben hast, geht verloren. Das Dokument bleibt, wie es war.';

  @override
  String get documentEditDiscardTitle => 'Deine Änderungen verwerfen?';

  @override
  String get documentEditDone => 'Fertig';

  @override
  String get documentEditHeading => 'Überschrift';

  @override
  String get documentEditList => 'Liste';

  @override
  String documentHistoryAddedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträgen',
      one: '1 Eintrag',
    );
    return 'Ergänzt aus $_temp0';
  }

  @override
  String get documentHistoryClosed => 'Abgeschlossen';

  @override
  String documentHistoryConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze bestätigt',
      one: '1 Satz bestätigt',
    );
    return '$_temp0';
  }

  @override
  String get documentHistoryFirst => 'Erste Version';

  @override
  String documentHistoryParagraphsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Absätze hinzugefügt',
      one: '1 Absatz hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Absätze entfernt',
      one: '1 Absatz entfernt',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRewritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Absätze umgeschrieben',
      one: '1 Absatz umgeschrieben',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryRenamed(String title) {
    return 'Umbenannt in „$title“';
  }

  @override
  String documentHistoryRestored(int number) {
    return 'Zurück zu v$number';
  }

  @override
  String get documentHistoryUnchanged => 'Keine Änderungen';

  @override
  String get documentNewNeedHint =>
      'Sag es in einem Satz: ein Brief, eine Spezifikation, Notizen zu einem Treffen.';

  @override
  String get documentNewNeedLabel => 'Was brauchst du?';

  @override
  String get documentOpenQuestion => 'Offene Frage';

  @override
  String get documentProposalChooseModel => 'Wähle ein Modell';

  @override
  String get documentProposalChooseSkill => 'Wähle eine Art';

  @override
  String documentProposalDefaultValue(String value) {
    return '$value · Standard';
  }

  @override
  String get documentProposalDiscuss => 'Besprechen';

  @override
  String documentProposalDiscussMessage(String title) {
    return 'Lass uns „$title“ durchgehen, bevor du es schreibst.';
  }

  @override
  String get documentProposalDismiss => 'Verwerfen';

  @override
  String get documentProposalDraftSaved =>
      'Der Text ist schon geschrieben. Er muss nur bei der Aufgabe gespeichert werden, ohne neuen Schreibaufruf.';

  @override
  String get documentProposalFailed =>
      'Das Dokument konnte nicht geschrieben werden. Prüfe, wie es geschrieben wird, und versuche es noch einmal.';

  @override
  String documentProposalImageLabel(int number) {
    return 'Bild $number';
  }

  @override
  String documentProposalImagesHint(int count) {
    return 'Bilder für das Modell, bis zu $count';
  }

  @override
  String documentProposalOpenQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fragen sind noch offen.',
      one: 'Eine Frage ist noch offen.',
    );
    return '$_temp0';
  }

  @override
  String get documentProposalOutcomeUnknown =>
      'Der letzte Versuch brach ab, bevor sein Text gespeichert war. Erneutes Schreiben kann erneut Geld kosten.';

  @override
  String get documentProposalSkillLabel => 'Art des Dokuments';

  @override
  String get documentProposalSourceCategoryKnowledge =>
      'Das Wissen der Kategorie';

  @override
  String get documentProposalSourceLinkedTasks => 'Die verknüpften Aufgaben';

  @override
  String get documentProposalSourceProject => 'Das Projekt';

  @override
  String get documentProposalSourcePullRequests => 'Die Pull Requests';

  @override
  String get documentProposalSourcesAlways =>
      'Diese Aufgabe und ihr Verlauf werden immer gelesen.';

  @override
  String get documentProposalSourcesLabel => 'Was gelesen wird';

  @override
  String get documentProposalSuggested => 'Vorgeschlagen';

  @override
  String get documentProposalThinkingHint =>
      'Höhere Stufen denken länger nach: bessere Antworten, aber langsamer und teurer.';

  @override
  String get documentProposalWrite => 'Schreiben';

  @override
  String get documentProposalWritten => 'Dokument geschrieben';

  @override
  String get documentReviewAdded => 'In dieser Version hinzugefügt';

  @override
  String get documentReviewAfter => 'Nachher';

  @override
  String get documentReviewAskForChanges => 'Änderungen erbitten';

  @override
  String get documentReviewBefore => 'Vorher';

  @override
  String get documentReviewClose => 'Prüfung schließen';

  @override
  String documentReviewCounts(int added, int removed, int rewritten) {
    return '$added hinzugefügt, $removed entfernt, $rewritten umgeschrieben';
  }

  @override
  String documentReviewNotInVersion(int number) {
    return 'Nicht in v$number';
  }

  @override
  String get documentReviewOpen => 'Nebeneinander zeigen';

  @override
  String get documentReviewRemoved => 'In dieser Version entfernt';

  @override
  String get documentReviewRewritten => 'In dieser Version umgeschrieben';

  @override
  String documentReviewUndo(int number) {
    return 'v$number wiederherstellen';
  }

  @override
  String documentSkillCopyName(String name) {
    return '$name (Kopie)';
  }

  @override
  String get documentSkillCreateTitle => 'Neuer Schreib-Skill';

  @override
  String get documentSkillCustomizedBadge => 'Angepasst';

  @override
  String get documentSkillDefaultCodingName => 'Spezifikation';

  @override
  String get documentSkillDefaultCodingWhen =>
      'Was gebaut werden soll, warum, und woran man erkennt, dass es fertig ist. Für Menschen oder einen Coding-Agenten wie Claude Code oder Codex.';

  @override
  String get documentSkillDefaultEmailName => 'Follow-up-E-Mail';

  @override
  String get documentSkillDefaultEmailWhen =>
      'Eine E-Mail nach einem Meeting, Anruf oder einer Lieferung, fertig zum Senden.';

  @override
  String get documentSkillDefaultGeneralName => 'Allgemeines Schreiben';

  @override
  String get documentSkillDefaultGeneralWhen =>
      'Wenn du danach fragst: Notizen, Pläne, Erklärungen und Entwürfe.';

  @override
  String get documentSkillDefaultImageName => 'Bild-Prompt';

  @override
  String get documentSkillDefaultImageWhen =>
      'Ein Prompt für einen KI-Bildgenerator, aus der Aufgabe und ihren Notizen.';

  @override
  String get documentSkillDefaultMeetingName => 'Besprechungsprotokoll';

  @override
  String get documentSkillDefaultMeetingWhen =>
      'Eine Zusammenfassung eines Meetings oder Anrufs: Entscheidungen, offene Fragen und nächste Schritte.';

  @override
  String get documentSkillDefaultOnePagerName => 'One-Pager';

  @override
  String get documentSkillDefaultOnePagerWhen =>
      'Eine einzelne Seite, die die Aufgabe jemandem Neuen erklärt.';

  @override
  String get documentSkillDefaultStatusName => 'Statusbericht';

  @override
  String get documentSkillDefaultStatusWhen =>
      'Wo die Aufgabe steht, für jemanden von außen: Fortschritt, Risiken und wie es weitergeht.';

  @override
  String documentSkillDeleteMessage(String name) {
    return '„$name“ wird gelöscht. Damit geschriebene Dokumente bleiben, wie sie sind.';
  }

  @override
  String get documentSkillEditTitle => 'Schreib-Skill bearbeiten';

  @override
  String get documentSkillGroupBuiltIn => 'Mitgeliefert';

  @override
  String get documentSkillGroupOwn => 'Deine Skills';

  @override
  String get documentSkillInstructionsHelper =>
      'Wie das Dokument geschrieben wird. Zusammenfassung und Aufbau ergänzen wir für dich.';

  @override
  String get documentSkillInstructionsLabel => 'Schreibanweisungen';

  @override
  String get documentSkillModelLabel => 'Schreibmodell';

  @override
  String get documentSkillModelUnavailableBadge => 'Modell nicht verfügbar';

  @override
  String get documentSkillNameLabel => 'Name';

  @override
  String get documentSkillNameRequired => 'Gib dem Skill einen Namen.';

  @override
  String get documentSkillNotFound =>
      'Diesen Schreib-Skill gibt es nicht mehr.';

  @override
  String get documentSkillProfileModelBadge => 'High-End-Modell des Profils';

  @override
  String get documentSkillResetConfirm => 'Zurücksetzen';

  @override
  String documentSkillResetMessage(String name) {
    return 'Deine Änderungen an „$name“ gehen verloren. Damit geschriebene Dokumente bleiben, wie sie sind.';
  }

  @override
  String get documentSkillSyncNote =>
      'Schreib-Skills werden mit deinen KI-Einstellungen synchronisiert. Beim Bearbeiten läuft keine KI.';

  @override
  String get documentSkillWhenHelper =>
      'Der Agent liest das, um für eine Anfrage einen Skill zu wählen.';

  @override
  String get documentSkillWhenLabel => 'Wann einsetzen';

  @override
  String get documentSkillWriteYourself => 'Selbst schreiben';

  @override
  String get documentVersionGoBack => 'Zu dieser Version zurückgehen';

  @override
  String documentVersionYouAsked(String text) {
    return 'Deine Bitte: „$text“';
  }

  @override
  String documentVersionYouChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du hast $count Absätze geändert.',
      one: 'Du hast 1 Absatz geändert.',
    );
    return '$_temp0';
  }

  @override
  String get documentVersionYouRenamed => 'Du hast den Titel geändert.';

  @override
  String get documentWriterUnnamed => 'Das Modell';

  @override
  String get documentWritingHow => 'Wie es geschrieben wird';

  @override
  String documentWritingReads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'liest diese Aufgabe und $count weitere Quellen',
      one: 'liest diese Aufgabe und 1 weitere Quelle',
      zero: 'liest diese Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String documentWritingRunning(String model) {
    return '$model schreibt';
  }

  @override
  String documentWritingWriter(String model) {
    return '$model schreibt es';
  }

  @override
  String get doneButton => 'Fertig';

  @override
  String downloadSizeMegabytes(String megabytes) {
    return '$megabytes MB';
  }

  @override
  String get editLinkTypeFailedMessage =>
      'Die Beziehung konnte nicht aktualisiert werden. Bitte versuch es erneut.';

  @override
  String get editMenuTitle => 'Bearbeiten';

  @override
  String get editorDiscardChanges => 'Änderungen verwerfen';

  @override
  String get editorInsertDivider => 'Trennlinie einfügen';

  @override
  String get editorMoreFormatting => 'Mehr Formatierung';

  @override
  String get editorPlaceholder => 'Notizen eingeben…';

  @override
  String get embeddingModelCheckFailed =>
      'Das Modell auf diesem Gerät konnte nicht geprüft werden.';

  @override
  String get embeddingModelDescription =>
      'Die Suche nach Bedeutung läuft auf diesem Gerät. Lade das Modell einmal herunter, um sie zu nutzen.';

  @override
  String get embeddingModelDownloadAction => 'Herunterladen';

  @override
  String get embeddingModelDownloadFailed =>
      'Der Download wurde nicht abgeschlossen. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get embeddingModelDownloading => 'Wird heruntergeladen';

  @override
  String embeddingModelDownloadSemantics(String model) {
    return '$model herunterladen';
  }

  @override
  String get embeddingModelInstalled => 'Auf diesem Gerät';

  @override
  String get embeddingModelRetry => 'Erneut versuchen';

  @override
  String get embeddingModelTerms => 'Gemma-Nutzungsbedingungen';

  @override
  String get embeddingSelectAll => 'Alle auswählen';

  @override
  String get embeddingUnselectAll => 'Alle abwählen';

  @override
  String get enhancedPromptFormPreconfiguredPromptDescription =>
      'Aus vorgefertigten Prompt-Vorlagen wählen';

  @override
  String get enterCategoryName => 'Kategorienamen eingeben';

  @override
  String get entryActionBarAddLinkedTask =>
      'Aufgabe hinzufügen, verknüpft mit diesem Eintrag';

  @override
  String get entryActions => 'Aktionen';

  @override
  String get entryLabelsActionSubtitle =>
      'Labels zuweisen, um diesen Eintrag zu organisieren';

  @override
  String get entryLabelsActionTitle => 'Labels';

  @override
  String get entryLabelsEditTooltip => 'Labels bearbeiten';

  @override
  String get entryLabelsHeaderTitle => 'Labels';

  @override
  String get entryLabelsNoLabels => 'Keine Labels zugewiesen';

  @override
  String get entryPlaceCredit =>
      'Ortsnamen: GeoNames, CC BY 4.0\nGrenzen: Overture Maps, OpenStreetMap, ODbL';

  @override
  String get entryTypeLabelAiResponse => 'KI-Antwort';

  @override
  String get entryTypeLabelCheckIn => 'Check-in';

  @override
  String get entryTypeLabelChecklist => 'Checkliste';

  @override
  String get entryTypeLabelChecklistItem => 'Aufgabe';

  @override
  String get entryTypeLabelDayPlan => 'Tagesplan';

  @override
  String get entryTypeLabelDocument => 'Dokument';

  @override
  String get entryTypeLabelHabitCompletionEntry => 'Gewohnheit';

  @override
  String get entryTypeLabelJournalAudio => 'Audio';

  @override
  String get entryTypeLabelJournalEntry => 'Text';

  @override
  String get entryTypeLabelJournalEvent => 'Ereignis';

  @override
  String get entryTypeLabelJournalImage => 'Foto';

  @override
  String get entryTypeLabelJournalVideo => 'Video';

  @override
  String get entryTypeLabelListen => 'Musik';

  @override
  String get entryTypeLabelMeasurementEntry => 'Messung';

  @override
  String get entryTypeLabelPerson => 'Person';

  @override
  String get entryTypeLabelPullRequest => 'Pull request';

  @override
  String get entryTypeLabelQuantitativeEntry => 'Gesundheit';

  @override
  String get entryTypeLabelSocialPost => 'Social-Media-Beitrag';

  @override
  String get entryTypeLabelSurveyEntry => 'Umfrage';

  @override
  String get entryTypeLabelTask => 'Aufgabe';

  @override
  String get entryTypeLabelWorkoutEntry => 'Training';

  @override
  String get eventAgentAssignHint =>
      'Schreibt mit eingebauter KI eine Zusammenfassung aus den Fotos und Notizen des Ereignisses.';

  @override
  String eventConsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Er bekommt den Namen, deine Notizen, den Ort, wer dabei war und $count Fotos.',
      one: 'Er bekommt den Namen, deine Notizen, den Ort, wer dabei war und 1 Foto.',
      zero: 'Er bekommt den Namen, deine Notizen, den Ort und wer dabei war.',
    );
    return '$_temp0 Dazu gehören auch Sprachnotizen, Aufgaben und alles andere, was du später ergänzt, und deine anderen Agenten können es ebenfalls lesen. Bei einem Cloud-Modell geht das alles an den Anbieter.';
  }

  @override
  String get eventConsentLater => 'Von einem Agenten lesen lassen';

  @override
  String get eventConsentNoBody =>
      'Nichts davon geht von selbst an ein Modell.';

  @override
  String get eventConsentNoTitle => 'Kein Agent für dieses Ereignis';

  @override
  String get eventConsentNotNow => 'Nicht jetzt';

  @override
  String get eventConsentTitle => 'Darf ein Agent dieses Ereignis lesen?';

  @override
  String get eventConsentYes => 'Ja, er darf lesen';

  @override
  String get eventNameLabel => 'Ereignis:';

  @override
  String get eventReportAdd => 'Ergänzen';

  @override
  String get eventReportAdding => 'Bericht wird geändert…';

  @override
  String get eventReportChange => 'Ändern';

  @override
  String get eventReportChanged =>
      'Der Bericht hat sich inzwischen geändert. Versuch es noch einmal.';

  @override
  String get eventReportClose => 'Bericht abschließen';

  @override
  String eventReportClosedOn(String date) {
    return 'Abgeschlossen am $date';
  }

  @override
  String eventReportClosedOnChanged(String date) {
    return 'Abgeschlossen am $date, seitdem geändert';
  }

  @override
  String get eventReportCloseHint =>
      'Du sagst damit, dass der Bericht fertig ist. Du kannst ihn später noch ändern: Jede Änderung bleibt im Verlauf, und du bestätigst ihn dann erneut.';

  @override
  String get eventReportConfirmClose => 'Bestätigen und abschließen';

  @override
  String get eventReportConfirmedByYou => 'Du hast gesagt, dass das stimmt.';

  @override
  String get eventReportDeleteMessage =>
      'Der Bericht und sein Verlauf werden auf allen Geräten entfernt. Deine Aufnahmen bleiben.';

  @override
  String get eventReportDeleteTitle => 'Diesen Bericht löschen?';

  @override
  String get eventReportDraft => 'Entwurf';

  @override
  String get eventReportEdit => 'Bericht bearbeiten';

  @override
  String get eventReportFailed =>
      'Das hat nicht geklappt. Versuch es noch einmal.';

  @override
  String get eventReportFromEvent => 'Das Ereignis selbst';

  @override
  String get eventReportGone => 'Dieser Bericht wurde gelöscht.';

  @override
  String get eventReportKeep => 'Behalten';

  @override
  String get eventReportNoModel =>
      'Für die Kategorie dieses Ereignisses ist kein KI-Modell eingerichtet. Du kannst es selbst schreiben.';

  @override
  String get eventReportNoSource => 'Das steht in keiner deiner Aufnahmen.';

  @override
  String get eventReportNothingNew =>
      'Es gibt nichts Neues, woraus sich etwas schreiben ließe.';

  @override
  String get eventReportNudge => 'Es hat noch keinen fertigen Bericht.';

  @override
  String get eventReportNudgeAction => 'Bericht schreiben';

  @override
  String get eventReportOffer =>
      'Wie war es? Sag es in einem Satz oder in zehn. Je mehr du sagst, desto länger wird der Bericht.';

  @override
  String eventReportPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge fehlen hier noch.',
      one: '1 Eintrag fehlt hier noch.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportRemove => 'Entfernen';

  @override
  String get eventReportSay => 'Sagen, wie es war';

  @override
  String get eventReportSayChange =>
      'Sag, was anders werden soll: kürzer, etwas weg oder etwas dazu.';

  @override
  String get eventReportSentenceTitle => 'Woher das kommt';

  @override
  String get eventReportShowClosed => 'Abgeschlossene Fassung lesen';

  @override
  String get eventReportSourceGone => 'Nicht mehr vorhanden';

  @override
  String get eventReportTapSentence =>
      'Tippe auf einen Satz, um zu sehen, woher er kommt.';

  @override
  String get eventReportTitle => 'Bericht';

  @override
  String eventReportToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sätze zu prüfen',
      one: '1 Satz zu prüfen',
    );
    return '$_temp0';
  }

  @override
  String eventReportUnsourced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Sätze stammen nicht aus deinen Aufnahmen. Tippe auf einen, um ihn zu behalten, zu ändern oder zu entfernen.',
      one: '1 Satz stammt nicht aus deinen Aufnahmen. Tippe darauf, um ihn zu behalten, zu ändern oder zu entfernen.',
    );
    return '$_temp0';
  }

  @override
  String eventReportWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count private Einträge bleiben außen vor, weil der Bericht nicht privat ist.',
      one: '1 privater Eintrag bleibt außen vor, weil der Bericht nicht privat ist.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportWrite => 'Nimm, was ich zuletzt gesagt habe';

  @override
  String get eventReportWriteByHand => 'Selbst schreiben';

  @override
  String get eventReportWriting => 'Der Bericht wird geschrieben…';

  @override
  String get eventsAddCoverPhoto => 'Titelbild hinzufügen';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'Die Kategorie dieses Events hat kein KI-Profil, das Fotos automatisch analysiert oder Sprachnotizen transkribiert, daher werden seine Fotos und Sprachnotizen nicht von selbst verarbeitet.';

  @override
  String get eventsAutomaticInferenceOff =>
      'Die automatische Inferenz ist für die Kategorie dieses Events aus, daher werden seine Fotos nicht von selbst analysiert und seine Sprachnotizen nicht von selbst transkribiert.';

  @override
  String eventsCancelledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count abgesagt',
    );
    return '$_temp0';
  }

  @override
  String get eventsChangeCover => 'Titelbild ändern';

  @override
  String get eventsDeleteEvent => 'Ereignis löschen';

  @override
  String get eventsEditTitleLabel => 'Titel des Ereignisses bearbeiten';

  @override
  String get eventsEmptyTitle => 'Noch keine Ereignisse';

  @override
  String get eventsFilterAllExceptCancelled => 'Alle außer abgesagten';

  @override
  String get eventsFilterToComplete => 'Noch abzuschließen';

  @override
  String get eventsFilterTooltip => 'Ereignisse filtern';

  @override
  String get eventsFilterWithoutFinalReport => 'Ohne fertigen Bericht';

  @override
  String eventsFromPostAdded(String title) {
    return 'Zu $title hinzugefügt';
  }

  @override
  String get eventsFromPostAddFailed =>
      'Der Beitrag konnte nicht hinzugefügt werden';

  @override
  String get eventsFromPostAllow => 'Zugriff erlauben';

  @override
  String get eventsFromPostChooseMore => 'Mehr auswählen';

  @override
  String eventsFromPostChosen(int count) {
    return '$count ausgewählt';
  }

  @override
  String get eventsFromPostFailed =>
      'Das Ereignis konnte nicht gespeichert werden';

  @override
  String eventsFromPostMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos konnten nicht hinzugefügt werden',
      one: '1 Foto konnte nicht hinzugefügt werden',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostNoAccess => 'Lotti darf deine Fotos nicht sehen.';

  @override
  String get eventsFromPostNoPhotos => 'Keine Fotos aus diesen Tagen.';

  @override
  String eventsFromPostOnly(String place) {
    return 'Nur $place';
  }

  @override
  String get eventsFromPostPhotos => 'Fotos von damals';

  @override
  String eventsFromPostSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ereignis mit $count Fotos speichern',
      one: 'Ereignis mit 1 Foto speichern',
      zero: 'Ereignis speichern',
    );
    return '$_temp0';
  }

  @override
  String eventsFromPostSaving(int number, int total) {
    return 'Foto $number von $total wird hinzugefügt';
  }

  @override
  String get eventsFromPostSayMore => 'Mehr erzählen';

  @override
  String get eventsFromPostSomeAccess =>
      'Lotti sieht nur die Fotos, die du erlaubt hast.';

  @override
  String get eventsFromPostTell => 'Erzähl, wie es war';

  @override
  String get eventsFromPostThatDay => 'An dem Tag';

  @override
  String get eventsFromPostThreeDays => '± 3 Tage';

  @override
  String get eventsFromPostWeek => '± 1 Woche';

  @override
  String get eventShareAddCaption => 'Beschreibung hinzufügen';

  @override
  String eventShareAddPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos hinzufügen',
      one: '1 Foto hinzufügen',
    );
    return '$_temp0';
  }

  @override
  String eventShareAddTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Texte hinzufügen',
      one: '1 Text hinzufügen',
    );
    return '$_temp0';
  }

  @override
  String get eventShareAfterEvent => 'Nach dem Ereignis aufgenommen';

  @override
  String get eventShareAll => 'Alle';

  @override
  String get eventShareChangeSpot => 'Stelle ändern';

  @override
  String get eventShareChooseSpot => 'Stelle wählen';

  @override
  String get eventShareCredit => 'Erstellt mit Lotti';

  @override
  String get eventShareCrop => 'Zuschneiden';

  @override
  String eventShareCropTo(String spot) {
    return 'Zuschneiden: $spot';
  }

  @override
  String get eventShareFrameBlurred =>
      'Das Foto ist nicht scharf genug, um näher heranzugehen.';

  @override
  String get eventShareFrameLarger => 'Größer';

  @override
  String get eventShareFramePhoto => 'Heranzoomen oder zuschneiden';

  @override
  String get eventShareFrameSmaller => 'Kleiner';

  @override
  String get eventShareFrameTitle => 'Was soll zu sehen sein?';

  @override
  String eventShareGets(Object provider) {
    return '$provider bekommt deine Worte, Namen der Stationen und Zeiten. Keine Fotos.';
  }

  @override
  String get eventShareHideMap => 'Karte ausblenden';

  @override
  String get eventShareHidePeople => 'Weglassen, wer dabei war';

  @override
  String get eventShareHideReport => 'Deinen Bericht ausblenden';

  @override
  String eventShareMoveBefore(String stop, String other) {
    return '$stop vor $other schieben';
  }

  @override
  String eventShareMoveFirst(Object stop) {
    return '$stop an den Anfang schieben';
  }

  @override
  String eventShareMoveLast(String stop) {
    return '$stop ans Ende schieben';
  }

  @override
  String get eventShareNameStop => 'Gib diesem Halt einen Namen';

  @override
  String eventShareNameStopAt(String time) {
    return 'Name des Halts um $time';
  }

  @override
  String get eventShareNoConnection => 'Braucht eine Verbindung';

  @override
  String get eventShareNone => 'Keine';

  @override
  String get eventShareNotWritten => 'Gesagt oder importiert';

  @override
  String eventSharePageNumber(int page, int pages) {
    return 'Seite $page von $pages';
  }

  @override
  String eventSharePageOf(int page, int pages) {
    return '$page von $pages';
  }

  @override
  String eventSharePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seiten',
      one: '1 Seite',
    );
    return '$_temp0';
  }

  @override
  String get eventSharePause => 'Pausieren';

  @override
  String get eventSharePdf => 'PDF';

  @override
  String get eventSharePlay => 'Abspielen';

  @override
  String get eventSharePreview => 'Vorschau';

  @override
  String eventShareProposal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen',
      one: '1 Änderung',
    );
    return '$_temp0';
  }

  @override
  String get eventShareRemoveCaption => 'Beschreibung entfernen';

  @override
  String eventShareRemovePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos entfernen',
      one: '1 Foto entfernen',
    );
    return '$_temp0';
  }

  @override
  String eventShareRemoveTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Texte entfernen',
      one: '1 Text entfernen',
    );
    return '$_temp0';
  }

  @override
  String get eventShareReport => 'Dein Bericht';

  @override
  String get eventShareSave => 'Speichern…';

  @override
  String eventShareSaved(String name) {
    return 'Gespeichert: $name';
  }

  @override
  String get eventShareSayHint => 'Was soll sich ändern?';

  @override
  String get eventShareSayNoModel =>
      'Richte für die Kategorie dieses Ereignisses ein KI-Modell ein, um zu sagen, was sich ändern soll.';

  @override
  String get eventShareSayNothing =>
      'Daraus wurde keine Änderung. Sag es anders.';

  @override
  String get eventShareShare => 'Teilen…';

  @override
  String get eventShareShowMap => 'Karte zeigen';

  @override
  String get eventShareShowPeople => 'Sagen, wer dabei war';

  @override
  String get eventShareShowReport => 'Deinen Bericht zeigen';

  @override
  String eventShareSlideNumber(int page, int pages) {
    return 'Bild $page von $pages';
  }

  @override
  String get eventShareStory => 'Story';

  @override
  String get eventShareThinking => 'Wird überlegt …';

  @override
  String get eventShareTitle => 'Zusammenfassung teilen';

  @override
  String get eventShareWhichPhoto => 'Welches Foto?';

  @override
  String get eventShareWholePhoto => 'Das ganze Foto zeigen';

  @override
  String eventShareWith(String people) {
    return 'mit $people';
  }

  @override
  String get eventShareZoomIn => 'Heranzoomen';

  @override
  String eventShareZoomInOn(String spot) {
    return 'Heranzoomen: $spot';
  }

  @override
  String eventsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days Tagen',
      one: 'Morgen',
      zero: 'Heute',
    );
    return '$_temp0';
  }

  @override
  String get eventsIntensityClear => 'Deutlich';

  @override
  String get eventsIntensityDeep => 'Tief';

  @override
  String get eventsIntensityLight => 'Leicht';

  @override
  String get eventsIntensityQuestion => 'Wie stark hast du es gespürt?';

  @override
  String get eventsLanguageLabel => 'Sprache';

  @override
  String eventsMetricPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos',
      one: '1 Foto',
    );
    return '$_temp0';
  }

  @override
  String eventsMetricTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewEvent => 'Neues Ereignis';

  @override
  String get eventsNoResults => 'Keine passenden Ereignisse';

  @override
  String get eventsNoveltyDifferent => 'Etwas anders';

  @override
  String get eventsNoveltyFirstTime => 'Zum ersten Mal';

  @override
  String get eventsNoveltyQuestion => 'Wie neu war das?';

  @override
  String get eventsNoveltyRoutine => 'Alltag';

  @override
  String get eventsPageTitle => 'Ereignisse';

  @override
  String get eventsPeopleAdd => 'Personen hinzufügen';

  @override
  String get eventsPeopleEdit => 'Personen bearbeiten';

  @override
  String get eventsPeoplePickerTitle => 'Wer war dabei?';

  @override
  String get eventsPeopleSaveFailed => 'Konnte nicht speichern, wer dabei war.';

  @override
  String get eventsPeopleSection => 'Personen';

  @override
  String get eventsPhotoAnalysisOpen => 'Bildanalyse öffnen';

  @override
  String get eventsPhotoAnalysisOpenEntry => 'Foto öffnen';

  @override
  String get eventsPhotoAnalysisTitle => 'Was das Foto zeigt';

  @override
  String eventsPhotoPosition(int index, int count) {
    return 'Foto $index von $count';
  }

  @override
  String get eventsPhotosSection => 'Fotos';

  @override
  String get eventsPhotoTilesTooltip => 'Fotokacheln';

  @override
  String get eventsPlacesNoneDuringEvent =>
      'Zwischen Beginn und Ende des Ereignisses wurde kein Ort aufgezeichnet.';

  @override
  String get eventsPlacesSection => 'Orte';

  @override
  String get eventsPlacesShowAll => 'Alle verknüpften Einträge anzeigen';

  @override
  String get eventsProjectAdd => 'Zu Projekt hinzufügen';

  @override
  String get eventsProjectEdit => 'Projekt ändern';

  @override
  String get eventsProjectSaveFailed =>
      'Das Projekt dieses Ereignisses konnte nicht geändert werden.';

  @override
  String eventsRatingStarLabel(int starIndex, int totalStars) {
    return '$starIndex von $totalStars Sternen vergeben';
  }

  @override
  String get eventsRecapAwaitingContent =>
      'Füge ein Foto oder eine Notiz hinzu, dann erscheint hier die Zusammenfassung.';

  @override
  String get eventsRecapUnavailable =>
      'Die Zusammenfassung konnte nicht geladen werden.';

  @override
  String get eventsSearchHint => 'Ereignisse suchen';

  @override
  String get eventsSectionUpcoming => 'Bevorstehend';

  @override
  String get eventsStatusCancelled => 'Abgesagt';

  @override
  String get eventsStatusCompleted => 'Abgeschlossen';

  @override
  String get eventsStatusMissed => 'Verpasst';

  @override
  String get eventsStatusOngoing => 'Läuft';

  @override
  String get eventsStatusPickerTitle => 'Status';

  @override
  String get eventsStatusPlanned => 'Geplant';

  @override
  String get eventsStatusPostponed => 'Verschoben';

  @override
  String get eventsStatusRescheduled => 'Neu geplant';

  @override
  String get eventsStatusTentative => 'Vorläufig';

  @override
  String get eventsSummaryTitle => 'Zusammenfassung';

  @override
  String get eventsTasksSection => 'Aufgaben';

  @override
  String get eventsTimelineEmpty =>
      'Füge Fotos, Notizen oder eine Sprachnotiz hinzu';

  @override
  String get eventsTimelineNote => 'Notiz';

  @override
  String get eventsTimelinePhoto => 'Foto';

  @override
  String get eventsTimelineSection => 'Zeitleiste';

  @override
  String get eventsTimelineTimeRecording => 'Zeiterfassung';

  @override
  String get eventsTitleHint => 'Ereignistitel';

  @override
  String get eventsVoiceNote => 'Sprachnotiz';

  @override
  String get favoriteLabel => 'Favorit';

  @override
  String get fileMenuNewEllipsis => 'Neu ...';

  @override
  String get fileMenuNewEntry => 'Neuer Eintrag';

  @override
  String get fileMenuNewScreenshot => 'Screenshot';

  @override
  String get fileMenuNewTask => 'Aufgabe';

  @override
  String get fileMenuTitle => 'Datei';

  @override
  String get filterSelectionNoMatches => 'Keine Treffer';

  @override
  String get frontChatActionFailed =>
      'Das hat nicht geklappt. Versuch es noch mal.';

  @override
  String frontChatArchivedRow(int count) {
    return 'Archivierte Chats · $count';
  }

  @override
  String get frontChatArchivedToast => 'Chat archiviert.';

  @override
  String frontChatCategoryChip(String name) {
    return 'Kategorie für diesen Chat: $name';
  }

  @override
  String get frontChatCategoryEverything => 'Alles';

  @override
  String get frontChatCategorySheetBody =>
      'Ab jetzt stützen sich die Antworten in diesem Chat nur auf diese Kategorie.';

  @override
  String get frontChatCategorySheetMention =>
      'Mit @ in einer Nachricht grenzt du nur diese eine Frage ein.';

  @override
  String get frontChatCategorySheetTitle => 'Chat in einer Kategorie';

  @override
  String get frontChatCompanionShow => 'Begleitung zeigen';

  @override
  String get frontChatDeleteExplanation =>
      'Diesen Chat löschen? Seine Nachrichten werden auf allen Geräten ausgeblendet, nicht gelöscht. Was du aus diesem Chat abgelegt hast, bleibt, wo es ist.';

  @override
  String get frontChatDraftNext => 'Nächster Entwurf';

  @override
  String frontChatDraftPage(int page, int count) {
    return '$page/$count';
  }

  @override
  String frontChatDraftPageLabel(int page, int count) {
    return 'Entwurf $page von $count';
  }

  @override
  String get frontChatDraftPrevious => 'Vorheriger Entwurf';

  @override
  String get frontChatDrawerClose => 'Chats schließen';

  @override
  String get frontChatEmpty =>
      'Frag nach einer Aufgabe, einem Ziel, einem Projekt oder einer Person, oder erzähl, was passiert ist. Der passende Agent antwortet, und abgelegt wird erst, wenn du tippst.';

  @override
  String get frontChatFailedAuthentication =>
      'Dein KI-Anbieter hat den API-Schlüssel abgelehnt. Prüf ihn in den Einstellungen.';

  @override
  String get frontChatFailedNetwork =>
      'Dein KI-Anbieter ist nicht erreichbar. Prüf deine Verbindung und versuch es dann noch einmal.';

  @override
  String get frontChatFailedNoAnswer =>
      'Die Begleitung hat keine Antwort fertiggebracht. Versuch es noch einmal oder formulier es anders.';

  @override
  String get frontChatFailedNoModel =>
      'Für die Begleitung ist kein KI-Modell eingerichtet. Wähl eines in den Einstellungen.';

  @override
  String get frontChatFailedProvider =>
      'Dein KI-Anbieter hat mit einem Fehler geantwortet. Versuch es gleich noch einmal.';

  @override
  String get frontChatFailedRateLimit =>
      'Dein KI-Anbieter begrenzt gerade die Anfragen. Warte kurz und versuch es dann noch einmal.';

  @override
  String get frontChatFailedTimeout =>
      'Dein KI-Anbieter hat zu lange für die Antwort gebraucht. Versuch es noch einmal.';

  @override
  String frontChatInboxChip(int count) {
    return 'Eingang $count';
  }

  @override
  String get frontChatInboxEmpty => 'Hier wartet nichts auf dich.';

  @override
  String get frontChatInboxTitle => 'Eingang';

  @override
  String get frontChatMessageActions => 'Aktionen für die Nachricht';

  @override
  String get frontChatMessageBusy => 'Wird noch bearbeitet';

  @override
  String get frontChatMessageBusyHint =>
      'Stopp die Begleitung zuerst, dann kannst du es bearbeiten.';

  @override
  String get frontChatMessageCopied => 'Nachricht kopiert';

  @override
  String get frontChatMessageCopy => 'Kopieren';

  @override
  String get frontChatMessageEdit => 'Bearbeiten';

  @override
  String frontChatMessageSentAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get frontChatMessageStopped => 'Gestoppt';

  @override
  String get frontChatNoChats =>
      'Noch keine Chats. Frag etwas, um einen zu beginnen.';

  @override
  String get frontChatNoMatchingChats => 'Kein Chattitel passt.';

  @override
  String get frontChatOlder => 'Älter';

  @override
  String get frontChatOpen => 'Begleitung fragen';

  @override
  String get frontChatPlaceholder => 'Frag irgendwas…';

  @override
  String frontChatPlaceholderScoped(String category) {
    return 'Frag zu $category…';
  }

  @override
  String get frontChatPrevious7Days => 'Letzte 7 Tage';

  @override
  String frontChatProfileChanged(String profile) {
    return 'Die Begleitung verwendet jetzt $profile';
  }

  @override
  String get frontChatProfileFollowsDefault =>
      'Die Begleitung folgt jetzt dem Standardprofil aus den Einstellungen';

  @override
  String get frontChatProfileMenuItem => 'KI-Profil';

  @override
  String get frontChatProfileUseDefault => 'Standard aus den Einstellungen';

  @override
  String get frontChatReplayAnswer => 'Sag es noch mal';

  @override
  String get frontChatResponding => 'Sucht, wer es weiß…';

  @override
  String get frontChatRowMenuHint => 'Chat-Aktionen';

  @override
  String get frontChatSearchChats => 'Chats durchsuchen';

  @override
  String get frontChatSpokenAnswers => 'Gesprochene Antworten';

  @override
  String get frontChatStarterDueToday => 'Was ist heute fällig?';

  @override
  String get frontChatStarterOverdue => 'Was ist überfällig?';

  @override
  String get frontChatStarterThisWeek =>
      'Woran habe ich diese Woche gearbeitet?';

  @override
  String get frontChatTitle => 'Begleitung';

  @override
  String get frontChatYesterday => 'Gestern';

  @override
  String frontDayPlanMore(int count) {
    return '$count weitere';
  }

  @override
  String get frontDoorActionFailed => 'Das hat nicht geklappt.';

  @override
  String get frontDoorAnswerHidden =>
      'Ausgeblendet: Es stützt sich auf etwas, das du nicht mehr sehen kannst.';

  @override
  String frontDoorAttribution(String owner) {
    return 'Von $owner';
  }

  @override
  String frontDoorAwaitingReply(String owner) {
    return '$owner antwortet noch…';
  }

  @override
  String get frontDoorChangeDay => 'Heute ändern';

  @override
  String get frontDoorCoverRequested => 'Titelbild angefordert';

  @override
  String get frontDoorDayPlanned => 'Heutiger Plan geändert';

  @override
  String get frontDoorDayProposal => 'Den heutigen Plan ändern?';

  @override
  String get frontDoorDeclined => 'Nicht abgelegt';

  @override
  String get frontDoorEventCreated => 'Zum Ereignis gemacht';

  @override
  String frontDoorFailed(String owner) {
    return '$owner zu fragen ist fehlgeschlagen.';
  }

  @override
  String get frontDoorFile => 'Ablegen';

  @override
  String frontDoorFiledUnder(String owner) {
    return 'Abgelegt unter $owner';
  }

  @override
  String get frontDoorFromJournal => 'Aus deinem Journal';

  @override
  String get frontDoorInbox => 'Wohin damit?';

  @override
  String get frontDoorInboxInstead => 'Wohin stattdessen?';

  @override
  String get frontDoorIncomplete => 'womöglich unvollständig';

  @override
  String frontDoorInferenceUnavailable(String owner) {
    return '$owner hat keine funktionierende KI-Einrichtung.';
  }

  @override
  String get frontDoorJournalUnavailable =>
      'Keine KI-Einrichtung kann aus deinem Journal antworten.';

  @override
  String get frontDoorKindGoal => 'das Ziel';

  @override
  String get frontDoorKindOther => 'das';

  @override
  String get frontDoorKindPerson => 'die Person';

  @override
  String get frontDoorKindProject => 'das Projekt';

  @override
  String get frontDoorKindTask => 'die Aufgabe';

  @override
  String get frontDoorLeaveIt => 'So lassen, es wird nichts angelegt';

  @override
  String get frontDoorLeft => 'Hier im Verlauf gelassen';

  @override
  String get frontDoorMakeEvent => 'Zum Ereignis machen';

  @override
  String get frontDoorMakeEventHint =>
      'Ein vorläufiges Ereignis mit deinen Worten als Titel';

  @override
  String get frontDoorMakePrompt => 'Aufgabe mit Spezifikation';

  @override
  String get frontDoorMakePromptHint =>
      'Eine Aufgabe und eine Spezifikation aus deinen Worten';

  @override
  String get frontDoorMakeTask => 'Zur Aufgabe machen';

  @override
  String get frontDoorMakeTaskHint =>
      'Eine Aufgabe aus deinen Worten, nach ein paar Angaben';

  @override
  String get frontDoorNewProject => 'Neues Projekt…';

  @override
  String get frontDoorNewProjectHint =>
      'Öffnet ein neues Projekt mit deinen Worten';

  @override
  String frontDoorNoAgent(String owner) {
    return '$owner hat noch keinen Agenten, den man fragen könnte.';
  }

  @override
  String get frontDoorNoDoor => 'Dafür gibt es noch keinen Ort.';

  @override
  String get frontDoorNotThis => 'Woandershin';

  @override
  String get frontDoorOpen => 'Öffnen';

  @override
  String get frontDoorProjectCreated => 'Zum Projekt gemacht';

  @override
  String get frontDoorPromptRequested => 'Spezifikation angefordert';

  @override
  String frontDoorProposal(String owner) {
    return 'Unter $owner ablegen?';
  }

  @override
  String get frontDoorSavedAsNote => 'Als Notiz gespeichert';

  @override
  String get frontDoorSaveNote => 'Als Notiz speichern';

  @override
  String get frontDoorSaveNoteHint => 'Behält deine Worte, wie sie sind';

  @override
  String get frontDoorSearchingJournal => 'Durchsucht dein Journal…';

  @override
  String get frontDoorSources => 'Quellen';

  @override
  String get frontDoorStartGoal => 'Ziel starten…';

  @override
  String get frontDoorStartGoalHint =>
      'Öffnet den Ziel-Assistenten mit deinen Worten';

  @override
  String get frontDoorSuggested => 'Vorschlag';

  @override
  String get frontDoorSummaryBased => 'aus Zusammenfassungen';

  @override
  String get frontDoorTaskCreated => 'Zur Aufgabe gemacht';

  @override
  String get frontDoorTryAgain => 'Noch einmal';

  @override
  String get frontDoorUndo => 'Rückgängig';

  @override
  String frontDoorUnfiled(String owner) {
    return 'Aus $owner herausgenommen. Noch einmal ablegen?';
  }

  @override
  String frontDoorWalking(String owner) {
    return 'Fragt $owner…';
  }

  @override
  String frontDueSectionOverdueAndThrough(String date) {
    return 'Überfällig und fällig bis $date';
  }

  @override
  String get frontDueSectionOverdueAndToday => 'Überfällig und heute fällig';

  @override
  String frontDueSectionThrough(String date) {
    return 'Fällig bis $date';
  }

  @override
  String get frontLoggedTimeExpand => 'Diagramm vergrößern';

  @override
  String get frontPreviewCoverDrawing => 'Titelbild wird gezeichnet…';

  @override
  String get frontPreviewCoverFailed =>
      'Das Titelbild konnte nicht gezeichnet werden';

  @override
  String get frontPreviewPromptFailed =>
      'Die Spezifikation konnte nicht geschrieben werden';

  @override
  String get frontPreviewPromptToReview =>
      'Spezifikation wartet in der Aufgabe auf deine Prüfung';

  @override
  String get frontPreviewPromptWriting => 'Spezifikation wird geschrieben…';

  @override
  String get frontPullRequestsLinesAdded => 'Hinzugefügte Zeilen';

  @override
  String get frontPullRequestsLinesDeleted => 'Gelöschte Zeilen';

  @override
  String get frontTaskActions => 'Aufgabenaktionen';

  @override
  String get frontTaskChangeStatus => 'Status ändern…';

  @override
  String get frontTaskCreatedSpoken =>
      'So, mein Schatz, ich habe die Aufgabe angelegt.';

  @override
  String get frontTaskMoveToProject => 'In Projekt verschieben…';

  @override
  String get frontTaskReschedule => 'Fälligkeit ändern…';

  @override
  String get frontTaskSetupAsk =>
      'Das habe ich verstanden. Möchtest du etwas ändern?';

  @override
  String get frontTaskSetupAskPlain =>
      'Möchtest du etwas festlegen, bevor ich sie anlege?';

  @override
  String get frontTaskSetupCover => 'Titelbild';

  @override
  String get frontTaskSetupCoverGenerate => 'Titelbild generieren';

  @override
  String get frontTaskSetupCreate => 'Aufgabe anlegen';

  @override
  String get frontTaskSetupNoCover => 'Kein Titelbild';

  @override
  String get frontTaskSetupPickDate => 'Datum wählen…';

  @override
  String get frontTaskSetupToday => 'Heute';

  @override
  String get frontTaskSetupTomorrow => 'Morgen';

  @override
  String get geminiThinkingModeHighDescription =>
      'Tiefstes Reasoning; kann Latenz und Kosten erhöhen.';

  @override
  String get geminiThinkingModeHighLabel => 'Hoch';

  @override
  String get geminiThinkingModeLowDescription =>
      'Wenig Reasoning für schnelle Alltagsprompts.';

  @override
  String get geminiThinkingModeLowLabel => 'Niedrig';

  @override
  String get geminiThinkingModeMediumDescription =>
      'Ausgewogenes Reasoning für sorgfältigere Antworten.';

  @override
  String get geminiThinkingModeMediumLabel => 'Mittel';

  @override
  String get geminiThinkingModeMinimalDescription =>
      'Schnellste Einstellung; Gemini kann bei komplexen Prompts trotzdem kurz denken.';

  @override
  String get geminiThinkingModeMinimalLabel => 'Minimal';

  @override
  String get generateCoverArt => 'Titelbild generieren';

  @override
  String get generateCoverArtSubtitle =>
      'Bild aus einer Beschreibung erstellen';

  @override
  String githubAlsoLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auch mit $count anderen Aufgaben verknüpft',
      one: 'Auch mit einer anderen Aufgabe verknüpft',
    );
    return '$_temp0';
  }

  @override
  String githubAlsoLinkedTo(String title) {
    return 'Auch mit „$title“ verknüpft';
  }

  @override
  String get githubChangeOwed =>
      'Auf diesem Gerät gespeichert. An deine anderen Geräte konnte es noch nicht gesendet werden; Lotti versucht es beim nächsten Start erneut.';

  @override
  String get githubCheckOtherDevices => 'Meine anderen Geräte prüfen';

  @override
  String githubChecksFailing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Checks fehlgeschlagen',
      one: '1 Check fehlgeschlagen',
    );
    return '$_temp0';
  }

  @override
  String get githubChecksHidden =>
      'CI evtl. unvollständig: Der Token kann keine Checks lesen';

  @override
  String get githubChecksPassing => 'Checks bestanden';

  @override
  String githubChecksProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed von $total Checks abgeschlossen',
      one: '$completed von 1 Check abgeschlossen',
    );
    return '$_temp0';
  }

  @override
  String get githubConnectButton => 'Verbinden';

  @override
  String githubConnectedAs(String login) {
    return 'Verbunden als @$login';
  }

  @override
  String githubConnectedToast(String login) {
    return 'Mit GitHub verbunden als @$login';
  }

  @override
  String get githubConnectSaveFailed =>
      'GitHub hat ihn akzeptiert, aber Lotti konnte ihn nicht im Schlüsselbund speichern. Versuch es erneut.';

  @override
  String get githubConnectSaveFailedTitle => 'Token nicht gespeichert';

  @override
  String get githubCreateTokenButton => 'Token auf GitHub erstellen';

  @override
  String get githubCreateTokenOpenFailed =>
      'Erstelle den Token auf github.com unter Settings → Developer settings → Personal access tokens.';

  @override
  String get githubCreateTokenOpenFailedTitle =>
      'Dein Browser hat sich nicht geöffnet';

  @override
  String get githubDescriptionHeading => 'Beschreibung';

  @override
  String get githubDisconnectButton => 'Trennen';

  @override
  String get githubDisconnectedToast => 'Von GitHub getrennt';

  @override
  String get githubDisconnectFailed =>
      'Dieses Gerät konnte den Token nicht entfernen. Versuch es noch einmal.';

  @override
  String get githubDisconnectFailedTitle => 'Token nicht entfernt';

  @override
  String get githubFailureForbidden =>
      'Der Token darf das nicht lesen. Prüfe seine Berechtigungen.';

  @override
  String get githubFailureInvalidResponse =>
      'GitHub hat eine Antwort geschickt, die Lotti nicht lesen konnte.';

  @override
  String get githubFailureNotFound =>
      'Nicht gefunden, oder dein Token sieht dieses Repository nicht.';

  @override
  String get githubFailureNoToken =>
      'Hinterlege zuerst deinen GitHub-Token unter Einstellungen → Erweiterte Einstellungen → GitHub.';

  @override
  String get githubFailureOffline =>
      'GitHub ist nicht erreichbar. Prüfe deine Verbindung.';

  @override
  String githubFailureRateLimited(String time) {
    return 'Das Rate-Limit von GitHub ist erreicht. Lotti fragt ab $time wieder.';
  }

  @override
  String get githubFailureRateLimitedLater =>
      'Das Rate-Limit von GitHub ist erreicht. Versuch es später noch einmal.';

  @override
  String get githubFailureServer =>
      'GitHub hatte ein Problem. Versuch es später noch einmal.';

  @override
  String get githubFailureUnauthorized =>
      'GitHub hat den Token abgelehnt. Er ist vielleicht abgelaufen oder wurde widerrufen.';

  @override
  String get githubImageActions => 'Bildaktionen';

  @override
  String get githubImageAdded => 'Bild zur Aufgabe hinzugefügt';

  @override
  String get githubImageAddFailed =>
      'Das Bild konnte nicht zur Aufgabe hinzugefügt werden.';

  @override
  String get githubImageAddToTask => 'Zur Aufgabe hinzufügen';

  @override
  String githubImageLoading(String host) {
    return 'Bild von $host wird geladen';
  }

  @override
  String githubImageUnavailable(String host) {
    return 'Bild von $host konnte nicht geladen werden';
  }

  @override
  String get githubImageViewFullSize => 'In voller Größe ansehen';

  @override
  String get githubLinkAlreadyLinked =>
      'Dieser Pull-Request ist schon mit dieser Aufgabe verknüpft.';

  @override
  String get githubLinkButton => 'Verknüpfen';

  @override
  String githubLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Dieser Pull-Request ist schon mit $count anderen Aufgaben verknüpft. Auch mit dieser Aufgabe verknüpfen?',
      one: 'Dieser Pull-Request ist schon mit einer anderen Aufgabe verknüpft. Auch mit dieser Aufgabe verknüpfen?',
    );
    return '$_temp0';
  }

  @override
  String githubLinkedElsewhereNamed(String title) {
    return 'Dieser Pull-Request ist schon mit „$title“ verknüpft. Auch mit dieser Aufgabe verknüpfen?';
  }

  @override
  String get githubLinkElsewhereDecline => 'Nicht verknüpfen';

  @override
  String get githubLinkHereToo => 'Auch hier verknüpfen';

  @override
  String get githubLinkNotAPullRequest => 'Das ist kein Pull-Request.';

  @override
  String get githubLinkNotGitHub => 'Das ist kein Link zu github.com.';

  @override
  String get githubLinkNotStored =>
      'Die Verknüpfung konnte nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String get githubLinkPullRequestTitle => 'Pull-Request verknüpfen';

  @override
  String get githubLinkUrlHint => 'https://github.com/besitzer/repo/pull/123';

  @override
  String get githubLinkUrlLabel => 'URL oder besitzer/repo#123';

  @override
  String get githubMergeBehind => 'Hinter dem Basis-Branch';

  @override
  String get githubMergeBlocked => 'Durch Branch-Regeln blockiert';

  @override
  String get githubMergeConflicts => 'Merge-Konflikte';

  @override
  String get githubNoDescription =>
      'Dieser Pull-Request hat keine Beschreibung.';

  @override
  String get githubNoSummaryYet => 'Noch nicht zusammengefasst.';

  @override
  String get githubNoTokenFromOtherDevices =>
      'Von deinen anderen Geräten ist noch kein Token angekommen. Nutze auf einem Gerät, das einen hat, „An meine anderen Geräte senden“.';

  @override
  String get githubNotRefreshed => 'Aktualisierung fehlgeschlagen';

  @override
  String get githubNotRefreshedYet => 'Noch nicht aktualisiert';

  @override
  String get githubOpenOnGitHub => 'Auf GitHub öffnen';

  @override
  String githubPickerEmpty(String repository) {
    return 'In $repository ist kein offener Pull-Request mehr zum Verknüpfen übrig.';
  }

  @override
  String get githubPickerLinking => 'Pull-Request wird verknüpft';

  @override
  String get githubPickerLoading => 'Offene Pull-Requests werden geladen';

  @override
  String get githubPickerNoRepository =>
      'Weise der Kategorie dieser Aufgabe ein GitHub-Repository zu, um aus seinen offenen Pull-Requests zu wählen.';

  @override
  String githubPickerOpenIn(String repository) {
    return 'Oder wähl einen aus $repository';
  }

  @override
  String get githubPullRequestActions => 'Aktionen für den Pull-Request';

  @override
  String githubPullRequestSize(int additions, int deletions) {
    return '$additions Zeilen hinzugefügt, $deletions entfernt';
  }

  @override
  String get githubPullRequestsTitle => 'Pull-Requests';

  @override
  String get githubRefreshingPullRequest => 'Pull-Request wird aktualisiert';

  @override
  String get githubRefreshPullRequest => 'Pull-Request aktualisieren';

  @override
  String get githubRepositoryHelper =>
      'besitzer/repo oder der Link des Repositorys auf github.com';

  @override
  String get githubRepositoryHint => 'besitzer/repo';

  @override
  String get githubRepositoryInvalid =>
      'Kein GitHub-Repository. Schreib besitzer/repo.';

  @override
  String get githubRepositoryLabel => 'Repository';

  @override
  String get githubRepositorySectionDescription =>
      'Das Repository, in dem die Aufgaben dieser Kategorie bearbeitet werden. Wenn du einen Pull-Request mit einer davon verknüpfst, kannst du aus den offenen Pull-Requests dieses Repositorys wählen.';

  @override
  String get githubRepositorySectionTitle => 'GitHub';

  @override
  String get githubReviewApproved => 'Freigegeben';

  @override
  String get githubReviewChangesRequested => 'Änderungen angefordert';

  @override
  String get githubReviewPending => 'Review angefragt';

  @override
  String get githubSendFailed =>
      'Konnte nicht an deine anderen Geräte gesendet werden. Versuch es noch einmal.';

  @override
  String get githubSendToOtherDevices => 'An meine anderen Geräte senden';

  @override
  String get githubSentToOtherDevices =>
      'Gesendet. Deine anderen Geräte übernehmen ihn bei der nächsten Synchronisierung.';

  @override
  String get githubStatusClosed => 'Geschlossen';

  @override
  String get githubStatusDraft => 'Entwurf';

  @override
  String get githubStatusMerged => 'Gemergt';

  @override
  String get githubStatusOpen => 'Offen';

  @override
  String get githubSummarize => 'Zusammenfassen';

  @override
  String get githubSummarizeAgain => 'Neu zusammenfassen';

  @override
  String get githubSummarizing => 'Zusammenfassung wird geschrieben';

  @override
  String get githubSummaryAutomaticOff =>
      'Automatische Zusammenfassungen sind für die Kategorie dieser Aufgabe aus. Tipp auf Zusammenfassen, um eine zu schreiben.';

  @override
  String get githubSummaryBusy =>
      'Eine Zusammenfassung wird bereits geschrieben.';

  @override
  String get githubSummaryFailed =>
      'Die Zusammenfassung konnte nicht geschrieben werden. Versuch es noch einmal.';

  @override
  String get githubSummaryHeading => 'Kurz gesagt';

  @override
  String get githubSummaryNoModel =>
      'Für den Agenten dieser Aufgabe ist kein Modell eingerichtet, also kann niemand die Zusammenfassung schreiben.';

  @override
  String get githubSummaryOnNextRefresh =>
      'Eine Zusammenfassung wird beim nächsten Aktualisieren dieses Pull-Requests geschrieben – oder fass ihn jetzt zusammen.';

  @override
  String get githubTokenChecksCaveat =>
      'CI-Checks privater Repositories können unvollständig sein: GitHub gibt diesen Tokens keinen Zugriff auf Check-Runs.';

  @override
  String get githubTokenHide => 'Token verbergen';

  @override
  String get githubTokenIntro =>
      'Lotti liest die Pull-Requests, die du mit Aufgaben verknüpfst, mit einem Token deines GitHub-Kontos, der nur lesen darf. Erstelle ihn auf GitHub – die Berechtigungen sind schon ausgefüllt –, wähle deine Repositories und füge den Token hier ein.';

  @override
  String get githubTokenLabel => 'Personal Access Token';

  @override
  String get githubTokenPrivacy =>
      'Der Token wird Ende-zu-Ende-verschlüsselt mit deinen anderen Geräten synchronisiert. Lotti nutzt ihn nur für Anfragen an api.github.com.';

  @override
  String get githubTokenShow => 'Token anzeigen';

  @override
  String get githubTrackPullRequests => 'Pull-Request-Tracking';

  @override
  String get githubTrackPullRequestsHint =>
      'Fügt einen Abschnitt für die Pull-Requests hinzu, die diese Aufgabe umsetzen.';

  @override
  String get githubUnlinkPullRequest => 'Pull-Request lösen';

  @override
  String get goalAddMenuTitle => 'Zu diesem Ziel hinzufügen';

  @override
  String get goalAddWriteCheckIn => 'Check-in schreiben';

  @override
  String get goalAssessmentHistoryTitle => 'Tägliche Reflexionen';

  @override
  String get goalAssessmentImproving => 'Verbessert sich';

  @override
  String get goalAssessmentMeasuredReadOnly =>
      'Gemessen von Lotti – dieser Teil kann nicht bearbeitet werden.';

  @override
  String get goalAssessmentMeasuredTitle => 'Was Lotti gemessen hat';

  @override
  String get goalAssessmentMet => 'Erreicht';

  @override
  String get goalAssessmentMissed => 'Verpasst';

  @override
  String get goalAssessmentMixed => 'Gemischt';

  @override
  String get goalAssessmentNote => 'Hinweis (optional)';

  @override
  String get goalAssessmentPerDimension =>
      'Einzelne Dimensionen bewerten (optional)';

  @override
  String get goalAssessmentRecorded => 'Aufgezeichnet';

  @override
  String goalAssessmentRecordFor(String dayName) {
    return 'Eintrag für $dayName';
  }

  @override
  String get goalAssessmentReflectToday => 'Über den heutigen Tag nachdenken';

  @override
  String goalAssessmentSpecVersion(int version) {
    return 'Ziel v$version angewendet';
  }

  @override
  String goalAssessmentSuggestedProvenance(String agentName) {
    return 'Von $agentName vorgeschlagen, von dir angenommen';
  }

  @override
  String get goalAssessmentSuggestedProvenanceGeneric =>
      'Von deinem Ziel-Agenten vorgeschlagen, von dir angenommen';

  @override
  String get goalAssessmentSuggestionHint =>
      'Vorschlag aus den gemessenen Daten — ändere ihn, wenn du anderer Meinung bist.';

  @override
  String get goalAssessmentUserProvenance => 'Von dir bewertet';

  @override
  String get goalAssessmentVerdictTitle => 'Wie lief der Tag?';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent % des Ziels';
  }

  @override
  String goalBannerHiddenFromBar(String countdown) {
    return 'Aus der Bannerleiste ausgeblendet · wieder in $countdown';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Ziel-Banner für $goalTitle';
  }

  @override
  String goalBufferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage Puffer',
      one: '1 Tag Puffer',
      zero: 'Puffer endet heute',
    );
    return '$_temp0';
  }

  @override
  String get goalCharterAdd => 'Über dieses Ziel schreiben';

  @override
  String get goalCharterHint =>
      'Wofür ist dieses Ziel da, was ist dir wichtig, und wie soll dein Coach mit dir arbeiten? Zum Beispiel: Stell mir jeden Morgen eine geführte Frage.';

  @override
  String get goalCharterOverBudget =>
      'Dein Coach kann nur den ersten Teil davon lesen. Kürze Einträge oder fasse sie zusammen, damit alles gelesen wird.';

  @override
  String get goalCharterRecord => 'Über dieses Ziel sprechen';

  @override
  String get goalCharterRecordingKept =>
      'Das konnte diesem Ziel nicht hinzugefügt werden. Deine Aufnahme ist im Logbuch gespeichert.';

  @override
  String get goalCharterSaveFailed =>
      'Das wurde nicht gespeichert. Versuch es noch einmal.';

  @override
  String get goalCharterTitle => 'Über dieses Ziel';

  @override
  String get goalChartSevenDayAverage => '7-Tage-Durchschnitt';

  @override
  String get goalChartStepsDaily => 'Schritte';

  @override
  String get goalChartStepsPerDay => 'Schritte pro Tag';

  @override
  String goalChatEmpty(String agentName) {
    return 'Beginne ein Gespräch mit $agentName.';
  }

  @override
  String get goalChatFailed => 'Das wurde nicht gesendet.';

  @override
  String get goalChatHistoryError =>
      'Dieses Gespräch konnte gerade nicht geladen werden.';

  @override
  String goalChatMessageFooter(Object author, Object time) {
    return '$author · $time';
  }

  @override
  String goalChatMessageSemantics(String author, String time, String message) {
    return '$author, $time: $message';
  }

  @override
  String get goalChatPageTitle => 'Gespräch';

  @override
  String goalChatPlaceholder(String agentName) {
    return 'Sprich mit $agentName…';
  }

  @override
  String goalChatResponding(String agentName) {
    return '$agentName antwortet…';
  }

  @override
  String goalChatTalkTo(String agentName) {
    return 'Mit $agentName sprechen';
  }

  @override
  String get goalChatTalkToAgent => 'Mit dem Agenten sprechen';

  @override
  String get goalChatTalkToCoach => 'Mit deinem Coach sprechen';

  @override
  String get goalChatYou => 'Du';

  @override
  String get goalCheckInAddTime => 'Zeit hinzufügen';

  @override
  String get goalCheckInAddVoiceNote => 'Sprachnotiz hinzufügen';

  @override
  String get goalCheckInClose => 'Schließen';

  @override
  String get goalCheckInDayAction => 'Aufnahme verschieben';

  @override
  String get goalCheckInDayChange =>
      'Tag ändern, um den es in diesem Check-in geht';

  @override
  String get goalCheckInDayRecorded => 'Der Tag der Aufnahme';

  @override
  String get goalCheckInDayTitle => 'Welcher Tag?';

  @override
  String goalCheckInDimensionsRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dimensionen bewertet',
      one: '1 Dimension bewertet',
    );
    return '$_temp0';
  }

  @override
  String get goalCheckInDiscardDraft => 'Entwurf verwerfen';

  @override
  String get goalCheckInDraftLocal =>
      'Beim Schließen bleibt der Entwurf auf diesem Gerät.';

  @override
  String get goalCheckInDraftRestored => 'Entwurf wiederhergestellt';

  @override
  String get goalCheckInHideTimer => 'Timer ausblenden';

  @override
  String get goalCheckInKindNote => 'Notiz';

  @override
  String get goalCheckInKindReflection => 'Tagesrückblick';

  @override
  String get goalCheckInKindVoice => 'Sprach-Check-in';

  @override
  String goalCheckInMinutes(int count) {
    return '$count Min.';
  }

  @override
  String get goalCheckInNoteKeptSeparate =>
      'Getrennt von deiner getippten Notiz';

  @override
  String goalCheckInRecordedOn(String date, String time) {
    return 'Aufgenommen am $date, $time';
  }

  @override
  String get goalCheckInRecorderBusyBody =>
      'Stoppe sie hier, dann wird sie dort gespeichert, wo sie gestartet wurde. Danach kannst du sprechen.';

  @override
  String get goalCheckInSave => 'Check-in speichern';

  @override
  String get goalCheckInsEmptyInvitation =>
      'Erzähl deinem Coach, was gerade wirklich los ist — dreißig Sekunden, in deinen eigenen Worten, wann immer es sich lohnt.';

  @override
  String get goalCheckInSessionEdit => 'Zeit ändern';

  @override
  String get goalCheckInSessionPause => 'Pausieren';

  @override
  String goalCheckInSessionPaused(String elapsed) {
    return 'Pausiert · $elapsed';
  }

  @override
  String get goalCheckInSessionResume => 'Fortsetzen';

  @override
  String goalCheckInSessionRunning(String elapsed) {
    return 'Du reflektierst · $elapsed';
  }

  @override
  String get goalCheckInShowTimer => 'Timer einblenden';

  @override
  String get goalCheckInsLoadFailed => 'Deine Check-ins wurden nicht geladen.';

  @override
  String get goalCheckInsSeeAll => 'Alle Check-ins ansehen';

  @override
  String get goalCheckInsTitle => 'Check-ins';

  @override
  String goalCheckInsTitleWithCount(int count) {
    return 'Check-ins · $count';
  }

  @override
  String get goalCheckInStopRunning => 'Diese Aufnahme stoppen';

  @override
  String get goalCheckInTimeQuickPickHint =>
      'Wie lange hat dieser Check-in gedauert?';

  @override
  String goalCheckInTimeSemanticsLabel(String label) {
    return 'Aufgewendete Zeit: $label';
  }

  @override
  String get goalCheckInTimeSpentTitle => 'Aufgewendete Zeit';

  @override
  String goalCheckInTimeSpentValue(String label) {
    return 'Aufgewendete Zeit · $label';
  }

  @override
  String get goalCheckInTranscriptionOff =>
      'Automatische Updates sind für dieses Ziel aus, deshalb wurde dein Check-in nicht transkribiert. Tippe auf Wiederholen, um es jetzt zu transkribieren.';

  @override
  String get goalCheckInUnderAMinute => '< 1 Min.';

  @override
  String get goalCheckInWritePlaceholder => 'Was ist gerade los?';

  @override
  String goalCoachBehind(String title, int done, int target) {
    return '$title liegt zurück: $done von $target.';
  }

  @override
  String goalCoachNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ziele brauchen dich heute.',
      one: 'Ein Ziel braucht dich heute.',
    );
    return '$_temp0';
  }

  @override
  String get goalCoachNothingToday => 'Heute braucht dich nichts.';

  @override
  String get goalCoachPlayAloud => 'Vorlesen';

  @override
  String get goalCoachTitle => 'Dein Coach';

  @override
  String get goalCoachTodayDone => 'Damit ist heute geschafft.';

  @override
  String get goalCoarseHealthBehind => 'Im Rückstand';

  @override
  String get goalCoarseHealthNotEnoughData => 'Zu wenig Daten';

  @override
  String get goalCompositeLastSevenDays => 'Letzte 7 Tage';

  @override
  String goalCompositeProgressSummary(
    int metCount,
    int dimensionCount,
    int requiredCount,
  ) {
    return 'Gestern: $metCount von $dimensionCount Dimensionen · $requiredCount nötig.';
  }

  @override
  String get goalCompositeProgressTitle => 'Das ganze Ziel';

  @override
  String get goalCreateFailed =>
      'Das Ziel konnte nicht gespeichert werden — versuch es noch einmal.';

  @override
  String get goalCreateHabitCountLabel => 'Mal pro 7 Tage (je Gewohnheit)';

  @override
  String get goalCreateHabitCountRange =>
      'Die Anzahl muss zwischen 1 und 7 liegen.';

  @override
  String get goalCreateHabitsLabel => 'Zu beobachtende Gewohnheiten';

  @override
  String get goalCreateHabitsLoadFailed =>
      'Deine Gewohnheiten konnten gerade nicht geladen werden — versuch es gleich noch einmal.';

  @override
  String get goalCreateNameLabel => 'Name';

  @override
  String get goalCreateSaveButton => 'Ziel anlegen';

  @override
  String get goalCreateStatementLabel => 'Zielbeschreibung';

  @override
  String get goalCreateStepsTargetLabel => 'Durchschnittliche Schritte pro Tag';

  @override
  String get goalCreateTypeHabits => 'Gewohnheits-Routine';

  @override
  String get goalCreateTypeSteps => 'Tägliche Schritte (rollierende Woche)';

  @override
  String get goalCreateValidationMissing =>
      'Gib dem Ziel einen Namen und mindestens ein Kriterium.';

  @override
  String goalDayCheckInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Check-ins',
      one: '1 Check-in',
    );
    return '$_temp0';
  }

  @override
  String goalDaysActionsSummary(int met, int total) {
    return 'Gestern: $met von $total erledigt.';
  }

  @override
  String goalDaysToRecover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erfolgreiche Tage nötig, um wieder auf Kurs zu kommen',
      one: '1 erfolgreicher Tag nötig, um wieder auf Kurs zu kommen',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteConfirmButton => 'Ziel löschen';

  @override
  String get goalDeleteDialogContent =>
      'Damit werden das Ziel und sein Coach auf allen Geräten aus deiner Liste entfernt. Das lässt sich nicht rückgängig machen.';

  @override
  String get goalDeleteDialogTitle => 'Dieses Ziel löschen?';

  @override
  String get goalDeleteMenuItem => 'Ziel löschen';

  @override
  String goalDetailAlsoInGoal(String goals) {
    return 'Auch in $goals';
  }

  @override
  String get goalDetailCompletionRateTitle => 'Ziel-Erfolgsquote';

  @override
  String get goalDetailGoalDaysTitle => 'Zieltage';

  @override
  String get goalDetailHealthUnavailable =>
      'Der Zustand dieses Ziels konnte gerade nicht geladen werden.';

  @override
  String get goalDetailNoReport =>
      'Noch kein Bericht. Dein Coach schreibt einen nach der ersten Änderung, die zählt.';

  @override
  String get goalDetailNotFound => 'Dieses Ziel gibt es nicht mehr.';

  @override
  String goalDetailReadAsOf(String ago) {
    return 'Stand: $ago';
  }

  @override
  String get goalDetailSayingTitle => 'Das sagt dein Agent';

  @override
  String get goalDetailSignalsTitle => 'Gemessen';

  @override
  String get goalDetailStatementLabel => 'Dein Ziel';

  @override
  String get goalDetailThisWeekTitle => 'Diese Woche';

  @override
  String get goalDetailTimelineTitle => 'Interaktionen';

  @override
  String get goalDetailUpdateFailed => 'Letzte Aktualisierung fehlgeschlagen';

  @override
  String goalDetailUpdateFailedWithReason(String reason) {
    return 'Letzte Aktualisierung fehlgeschlagen — $reason';
  }

  @override
  String get goalDetailWatchingSignals =>
      'Dein Coach sieht nur, was hier aufgeführt ist.';

  @override
  String get goalDetailWatchingTitle => 'Beobachtet';

  @override
  String get goalDimensionCategoryTimeSource => 'Verfolgte Kategoriezeit';

  @override
  String get goalDimensionCheckInTimeSource => 'Zeit für Check-ins';

  @override
  String goalDimensionHabitReading(int currentCount, int targetCount) {
    return '$currentCount von $targetCount in diesem Zeitraum';
  }

  @override
  String goalDimensionHabitReadingOverTarget(
    int currentCount,
    int targetCount,
  ) {
    return '$currentCount in diesem Zeitraum · Ziel $targetCount';
  }

  @override
  String goalDimensionHabitReadingOverTargetWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount · Ziel $targetCount · $window';
  }

  @override
  String goalDimensionHabitReadingWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount von $targetCount · $window';
  }

  @override
  String get goalDimensionHabitSource => 'Gewohnheitsvervollständigungen';

  @override
  String get goalDimensionHealthSource => 'Gesundheitsdaten';

  @override
  String get goalDimensionLabelTimeSource => 'Nach Label erfasste Zeit';

  @override
  String get goalDimensionMeasurableSource => 'Deine Messgröße';

  @override
  String goalDimensionMetricReading(String currentValue, String targetValue) {
    return '$currentValue von $targetValue';
  }

  @override
  String goalDimensionMetricReadingWithUnit(
    String currentValue,
    String targetValue,
    String unitName,
  ) {
    return '$currentValue von $targetValue $unitName';
  }

  @override
  String get goalDimensionNeedsAttentionStatus => 'Braucht Aufmerksamkeit';

  @override
  String get goalDimensionNoDataNote =>
      'Es liegen noch nicht genügend Daten vor, um diese Dimension beurteilen zu können.';

  @override
  String get goalDimensionOnTargetTodayStatus => 'Heute im Zielbereich';

  @override
  String get goalDimensionOnTrackStatus => 'Auf dem richtigen Weg';

  @override
  String get goalDimensionRecordedByAgent =>
      'Von dir gesagt und nach deiner Zustimmung aufgezeichnet.';

  @override
  String goalDimensionRecordedByAgentDetails(
    String agentName,
    String recordedAt,
  ) {
    return 'Von dir gesagt, von $agentName aufgezeichnet, $recordedAt';
  }

  @override
  String goalDimensionRollingAverageRow(String name) {
    return '$name · 7-Tage-Durchschnitt';
  }

  @override
  String goalDominantIssueBadge(Object dimensionName) {
    return '$dimensionName braucht Aufmerksamkeit';
  }

  @override
  String get goalEarlierDayAction => 'Früherer Tag';

  @override
  String goalEarlierDayMarked(String day) {
    return 'Als erledigt markiert für $day';
  }

  @override
  String get goalEarlierDaysTitle => 'Früheren Tag als erledigt markieren';

  @override
  String get goalFormAddDimension => 'Dimension hinzufügen';

  @override
  String get goalFormAddSignal => 'Etwas zum Erfassen hinzufügen';

  @override
  String get goalFormBloodPressureSource =>
      'Systolisch und diastolisch · mmHg · 7-Tage-Durchschnitt';

  @override
  String get goalFormBriefingLanguageAutomatic => 'Automatisch';

  @override
  String goalFormBriefingLanguageAutomaticNamed(String language) {
    return 'Automatisch · $language';
  }

  @override
  String get goalFormBriefingLanguageHelper =>
      'Die Sprache, in der ich deine Briefings schreibe. Automatisch folgt deinem Journal.';

  @override
  String get goalFormBriefingLanguageLabel => 'Sprache der Briefings';

  @override
  String goalFormBriefingLanguageSuggestion(String language) {
    return 'Dein Journal ist jetzt auf $language.';
  }

  @override
  String goalFormBriefingLanguageUse(String language) {
    return '$language verwenden';
  }

  @override
  String goalFormCalendarWeekNote(String habits) {
    return 'Zählt von Montag bis Sonntag: $habits.';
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
        '1': 'Stunde',
        'other': 'Stunden',
      },
    );
    return '$categoryName: $direction $target $_temp0 pro rollierende 7 Tage';
  }

  @override
  String get goalFormCategoryTimeSource =>
      'Erfasste Zeit · Stunden pro rollierende 7 Tage';

  @override
  String get goalFormCategoryTimeTarget => 'Stunden pro rollierende 7 Tage';

  @override
  String get goalFormCheckInMinutesPerDay => 'Minuten pro Tag';

  @override
  String get goalFormCheckInMinutesPerWeek => 'Minuten pro Woche';

  @override
  String get goalFormCheckInsAreSubstanceSubtitle =>
      'Nicht nur darauf, ob du eingecheckt hast.';

  @override
  String get goalFormCheckInsAreSubstanceTitle =>
      'Ich gehe auf das ein, was du mir erzählst';

  @override
  String goalFormCheckInTimeCadence(num minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString Min. Check-ins pro Tag';
  }

  @override
  String get goalFormCheckInTimeSignal =>
      'Minuten für Check-ins zu diesem Ziel';

  @override
  String get goalFormCheckInTimeTitle => 'Check-in-Zeit';

  @override
  String get goalFormChooseHabit => 'Vorhandene Gewohnheit wählen';

  @override
  String get goalFormCompositeAll => 'Alle Maße';

  @override
  String get goalFormCompositeAllHint =>
      'Am strengsten – jede Dimension muss erfüllt sein.';

  @override
  String get goalFormCompositeAny => 'Eine beliebige Dimension';

  @override
  String get goalFormCompositeAnyHint =>
      'Am lockersten – eine erfüllte Dimension genügt.';

  @override
  String goalFormCompositeAtLeast(int requiredCount, int dimensionCount) {
    return 'Zumindest $requiredCount von $dimensionCount';
  }

  @override
  String get goalFormCompositeAtLeastHint =>
      'Wähle, wie viele Dimensionen erfüllt sein müssen.';

  @override
  String get goalFormCompositeRule => 'Wie dieses Ziel zusammenkommt';

  @override
  String get goalFormConfirmTitle => 'Lern deinen Coach kennen';

  @override
  String get goalFormContinue => 'Weiter';

  @override
  String get goalFormCostHonesty =>
      'Verwendet deinen konfigurierten KI-Anbieter. Was es gekostet hat, siehst du jederzeit auf der Seite dieses Ziels.';

  @override
  String get goalFormDecreaseTarget => 'Wochenziel verringern';

  @override
  String get goalFormDefaultPersonaName => 'Juno';

  @override
  String get goalFormDiastolicTarget => 'Diastolisch (mmHg)';

  @override
  String get goalFormDirectionAtLeast => 'Mindestens';

  @override
  String get goalFormDirectionAtMost => 'Höchstens';

  @override
  String get goalFormDiscardChangesMessage =>
      'Deine Änderungen an diesem Ziel verwerfen? Die gespeicherte Version bleibt, wie sie ist.';

  @override
  String get goalFormEditTitle => 'Ziel bearbeiten';

  @override
  String goalFormEditVersion(int version) {
    return 'Damit beginnt Version $version. Dein Verlauf bleibt erhalten.';
  }

  @override
  String get goalFormExampleGym => 'zweimal pro Woche ins Fitnessstudio';

  @override
  String get goalFormExampleHealth => 'meinen Blutdruck im Griff behalten';

  @override
  String get goalFormExampleRead => 'vor dem Schlafengehen lesen';

  @override
  String get goalFormExampleWalk => 'mehr spazieren gehen';

  @override
  String get goalFormFooter =>
      'Du kannst dieses Ziel jederzeit umbenennen, neu ausrichten, pausieren oder löschen.';

  @override
  String get goalFormGenericIntentionWords =>
      'und,konsequent,konstant,täglich,tag,tage,tagen,jeder,jede,jeden,ziel,gewohnheit,monat,monatlich,monate,pro,regelmäßig,routine,zeit,mal,woche,wöchentlich,wochen,jahr,jährlich,jahre,jedes';

  @override
  String get goalFormGoalNameLabel => 'Name des Ziels';

  @override
  String get goalFormGoalSectionTitle => 'Dein Ziel';

  @override
  String goalFormHabitCadence(String habit, int count) {
    return '$habit ($count der letzten 7 Tage)';
  }

  @override
  String get goalFormHabitSignal => 'zählt, wenn du die Gewohnheit abhakst';

  @override
  String get goalFormHealthBloodPressureDiastolic => 'Diastolischer Blutdruck';

  @override
  String get goalFormHealthBloodPressureSystolic => 'Systolischer Blutdruck';

  @override
  String goalFormHealthCadence(
    String healthName,
    String direction,
    String target,
    String unitName,
  ) {
    return '$healthName: 7-Tage-Durchschnitt $direction $target $unitName';
  }

  @override
  String get goalFormHealthData => 'Gesundheitsdaten';

  @override
  String get goalFormHealthReadingsSignal => 'nutzt deine gemessenen Werte';

  @override
  String goalFormHealthSource(String unitName) {
    return 'Gesundheitsdaten · $unitName · 7-Tage-Durchschnitt';
  }

  @override
  String goalFormHealthTarget(String unitName) {
    return 'Ziel ($unitName)';
  }

  @override
  String get goalFormHealthWeight => 'Gewicht';

  @override
  String get goalFormIncreaseTarget => 'Wochenziel erhöhen';

  @override
  String get goalFormIntentionHelper =>
      'Sag es auf deine Art — so wird dein Coach darüber sprechen.';

  @override
  String get goalFormIntentionHint =>
      'Zweimal pro Woche ins Fitnessstudio gehen und meine Morgenübungen beibehalten.';

  @override
  String get goalFormIntentionPrompt => 'Worauf möchtest du hinarbeiten?';

  @override
  String goalFormLabelTimeCadence(
    String labelName,
    String direction,
    String target,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      target,
      {
        '1': 'Stunde',
        'other': 'Stunden',
      },
    );
    return '$labelName: $direction $target $_temp0 pro Tag';
  }

  @override
  String get goalFormLabelTimeSource =>
      'Erfasste Zeit mit diesem Label · Stunden pro Tag';

  @override
  String get goalFormLabelTimeTarget => 'Stunden pro Tag';

  @override
  String get goalFormMappingIntro =>
      'Wähle, was zählt, und trage die Werte ein, die zu deinem Ziel passen.';

  @override
  String get goalFormMappingTitle => 'Das kann ich beobachten';

  @override
  String goalFormMeasurableCadence(String measurableName, String target) {
    return '$measurableName: $target pro rollierende Woche';
  }

  @override
  String goalFormMeasurableSource(String unitName) {
    return 'Deine Messgröße · $unitName';
  }

  @override
  String get goalFormMeasurementVerbs =>
      'messen,misst,gemessen,messung,tracken,trackt,getrackt,tracking,notieren,notiert,notiz,protokollieren,protokolliert,protokoll,prüfen,prüft,geprüft,kontrollieren,kontrolliert,kontrolle,erfassen,erfasst,überwachen,überwacht,aufzeichnen,aufgezeichnet,dokumentieren,dokumentiert,eintragen,eingetragen';

  @override
  String get goalFormNoHabits => 'Es gibt noch keine aktiven Gewohnheiten.';

  @override
  String get goalFormOpenHabits => 'Erst eine Gewohnheit erstellen';

  @override
  String get goalFormPersonaLabel => 'Name des Coachs';

  @override
  String get goalFormPreservedCriteriaSummary =>
      'Was erfasst wird und der Zeitplan bleiben unverändert erhalten.';

  @override
  String goalFormProgress(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String get goalFormRefusalBody =>
      'Füge etwas zum Erfassen hinzu: eine Gewohnheit, einen Messwert oder die Zeit für Check-ins.';

  @override
  String get goalFormRefusalTitle => 'Wie möchtest du das festhalten?';

  @override
  String goalFormRestatement(String signals) {
    return 'Ich achte auf $signals.';
  }

  @override
  String get goalFormRollingNote =>
      'Für Wochenziele zählen heute und die letzten 6 Tage davor.';

  @override
  String get goalFormRollingNoteOthers =>
      'Für andere Wochenziele zählen heute und die letzten 6 Tage davor.';

  @override
  String get goalFormSaveChanges => 'Neue Version speichern';

  @override
  String get goalFormStatementInWordsLabel => 'In deinen Worten';

  @override
  String get goalFormStatementLabel => 'Dein Ziel, in deinen Worten';

  @override
  String goalFormStepsCadence(String target) {
    return 'im 7-Tage-Schnitt $target Schritte am Tag';
  }

  @override
  String get goalFormStepsDailyTarget => 'Tagesziel';

  @override
  String get goalFormStepsSignal => 'automatische Schrittzählung';

  @override
  String get goalFormSuggestedSignals => 'Vorgeschlagen';

  @override
  String get goalFormSystolicTarget => 'Systolisch (mmHg)';

  @override
  String get goalFormUnsupportedCriteria =>
      'Dieses Ziel verwendet eine Zuordnung, die dieser Editor nicht sicher ändern kann. Namen, Vorhaben und Coach kannst du trotzdem umbenennen.';

  @override
  String get goalFormValidationIdentity =>
      'Gib dem Ziel und seinem Agenten einen Namen.';

  @override
  String get goalFormValidationIntention =>
      'Beschreib zuerst, worauf du hinarbeiten möchtest.';

  @override
  String get goalFormValidationMapping =>
      'Wähle mindestens eine Sache, die dein Coach tatsächlich sehen kann.';

  @override
  String get goalFormValidationPersona => 'Gib deinem Coach einen Namen.';

  @override
  String get goalFormValidationTarget => 'Leg ein Ziel fest, um fortzufahren.';

  @override
  String get goalFormValidationTitle => 'Gib deinem Ziel einen Namen.';

  @override
  String goalFormWeeklyTarget(int count) {
    return '$count×/Woche';
  }

  @override
  String get goalFormYourMeasurables => 'Deine Messgrößen';

  @override
  String get goalHabitAdd => 'Gewohnheit hinzufügen';

  @override
  String get goalHabitCheckOffAction => 'Erledigt';

  @override
  String goalHabitCheckOffSuggestion(String dimension) {
    return '$dimension heute erfasst — Gewohnheit abhaken?';
  }

  @override
  String get goalHabitChecksOff => 'Wird abgehakt durch';

  @override
  String get goalHabitDays => 'Schon erledigte Tage';

  @override
  String goalHabitDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage schon erledigt',
      one: '1 Tag schon erledigt',
    );
    return '$_temp0';
  }

  @override
  String get goalHabitDaysEarlier => 'Frühere Tage zeigen';

  @override
  String get goalHabitDaysHelp =>
      'Tippe auf einen Tag, um ihn hinzuzufügen oder zu entfernen. Schon erfasste Tage bleiben, wie sie sind.';

  @override
  String goalHabitDaysSaid(String words) {
    return 'Abgeleitet aus „$words“. Bitte prüf es.';
  }

  @override
  String goalHabitDoneProposalSummary(String title, String day) {
    return 'Als erledigt markieren: $title, $day';
  }

  @override
  String get goalHabitEveryDay => 'Jeden Tag';

  @override
  String get goalHabitExisting => 'Schon in deinen Gewohnheiten';

  @override
  String get goalHabitMakeNew => 'Neue Gewohnheit anlegen';

  @override
  String goalHabitMatchDone(int count) {
    return 'An $count der letzten 28 Tage erledigt';
  }

  @override
  String goalHabitMayBe(String name) {
    return 'Vielleicht hast du sie schon: $name';
  }

  @override
  String get goalHabitMayExist => 'Vielleicht hast du sie schon';

  @override
  String get goalHabitName => 'Was du machst';

  @override
  String get goalHabitPickSignals => 'Messgrößen wählen';

  @override
  String get goalHabitReview => 'Prüfen und ändern';

  @override
  String get goalHabitTitle => 'Gewohnheit';

  @override
  String get goalHealthTrendDown => 'Fällt ab';

  @override
  String get goalHealthTrendFlat => 'Bleibt stabil';

  @override
  String get goalHealthTrendUp => 'Steigt';

  @override
  String goalHomeCatchUp(String name) {
    return 'Heute nachholen: $name';
  }

  @override
  String goalHomeCountDays(int done, int target, int days) {
    return '$done von $target in $days Tagen';
  }

  @override
  String goalHomeCountMonth(int done, int target) {
    return '$done von $target diesen Monat';
  }

  @override
  String goalHomeCountWeek(int done, int target) {
    return '$done von $target diese Woche';
  }

  @override
  String get goalHomeGroupAnyDay => 'Irgendwann diese Woche';

  @override
  String get goalHomeGroupNotToday => 'Nicht heute';

  @override
  String goalHomeMarkedDone(String name) {
    return 'Als erledigt markiert: $name';
  }

  @override
  String goalHomeNextStepOn(String day, String title) {
    return '$day: $title';
  }

  @override
  String goalHomeNextStepSince(String day, String title) {
    return 'Seit $day, nächster Schritt: $title';
  }

  @override
  String goalHomeNextStepToday(String title) {
    return 'Heute, nächster Schritt: $title';
  }

  @override
  String goalHomeTodayItem(String name) {
    return 'Heute: $name';
  }

  @override
  String goalHomeToLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heute: $count Gewohnheiten einzutragen',
      one: 'Heute: 1 Gewohnheit einzutragen',
    );
    return '$_temp0';
  }

  @override
  String goalHomeToLogAnyDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gewohnheiten einzutragen',
      one: '1 Gewohnheit einzutragen',
    );
    return '$_temp0';
  }

  @override
  String get goalLogTodayLinkedHint =>
      'Aktualisiert sich aus der verknüpften Quelle';

  @override
  String get goalLogTodayTitle => 'Heute erfassen';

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
        'missing': '$date: kein Wert; Ziel $target',
        'met': '$date: $value; Ziel $target; erreicht',
        'other': '$date: $value; Ziel $target; nicht erreicht',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalMetricLegendOffTarget => 'Nicht im Ziel';

  @override
  String get goalMetricLegendOnTarget => 'Im Ziel';

  @override
  String get goalNextStepAdd => 'Nächsten Schritt hinzufügen';

  @override
  String get goalNextStepAddFailed =>
      'Der nächste Schritt konnte nicht hinzugefügt werden.';

  @override
  String get goalNextStepAllDone =>
      'Alle bisherigen Schritte sind erledigt. Was kommt als Nächstes?';

  @override
  String goalNextStepDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erledigt',
      one: '1 erledigt',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepDue(String date) {
    return 'Bis $date';
  }

  @override
  String goalNextStepMoreOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere offen',
      one: '1 weitere offen',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepProposalSummary(String title) {
    return 'Nächster Schritt: $title';
  }

  @override
  String get goalNextStepTitle => 'Nächster Schritt';

  @override
  String get goalNextStepUntitled => 'Aufgabe ohne Titel';

  @override
  String get goalNudgeStatusDismissed => 'Verworfen';

  @override
  String get goalNudgeStatusExpired => 'Abgelaufen';

  @override
  String get goalNudgeStatusRetired => 'Zurückgezogen';

  @override
  String get goalNudgeStatusSuperseded => 'Überholt';

  @override
  String get goalOffTrackNotificationBody =>
      'Ein guter Moment, wieder dranzubleiben.';

  @override
  String goalOffTrackNotificationTitle(String goal) {
    return '$goal läuft nicht nach Plan';
  }

  @override
  String get goalPageLoadFailed =>
      'Die Seite dieses Ziels wurde nicht geladen.';

  @override
  String goalPanelAddTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Zu heute hinzufügen',
        'yesterday': 'Zu gestern hinzufügen',
        'other': 'Zu $weekday hinzufügen',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelAlreadyCounted => 'Zählt schon';

  @override
  String goalPanelAnotherFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Noch eine Aufnahme für heute',
        'yesterday': 'Noch eine Aufnahme für gestern',
        'other': 'Noch eine Aufnahme für $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelConfirmFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Für heute bestätigen',
        'yesterday': 'Für gestern bestätigen',
        'other': 'Für $weekday bestätigen',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCounted => 'Zählt';

  @override
  String goalPanelCountedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Zählt für heute',
        'yesterday': 'Zählt für gestern',
        'other': 'Zählt für $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCountedWithout => 'Ohne Check-in als erledigt markiert.';

  @override
  String goalPanelDiscardBody(String length) {
    return '$length aufgenommen. Das lässt sich nicht zurückholen.';
  }

  @override
  String get goalPanelDontCount => 'Nicht zählen';

  @override
  String get goalPanelFullRecording => 'Ganze Aufnahme';

  @override
  String get goalPanelHereNow => 'Hier ist die Aufnahme jetzt';

  @override
  String get goalPanelKeep => 'Behalten';

  @override
  String goalPanelLastDays(int done, int days) {
    return '$done der letzten $days Tage';
  }

  @override
  String get goalPanelListen => 'Anhören';

  @override
  String get goalPanelMoveAfterStop =>
      'Nach dem Stopp kannst du sie verschieben.';

  @override
  String get goalPanelMoveCounted =>
      'Nichts wird ersetzt. Sie zählt für den Tag, den du wählst.';

  @override
  String goalPanelMoveTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Auf heute verschieben',
        'yesterday': 'Auf gestern verschieben',
        'other': 'Auf $weekday verschieben',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelMoveWaiting =>
      'Nichts wird ersetzt. Du bestätigst danach.';

  @override
  String get goalPanelNothingYet => 'Noch nichts';

  @override
  String get goalPanelOpenNote => 'Notiz öffnen';

  @override
  String get goalPanelOwnWords => 'In deinen Worten';

  @override
  String goalPanelPausedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Aufnahme für heute pausiert',
        'yesterday': 'Aufnahme für gestern pausiert',
        'other': 'Aufnahme für $weekday pausiert',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Für heute aufnehmen',
        'yesterday': 'Für gestern aufnehmen',
        'other': 'Für $weekday aufnehmen',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Aufnahme für heute läuft',
        'yesterday': 'Aufnahme für gestern läuft',
        'other': 'Aufnahme für $weekday läuft',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingWaiting(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Aufnahme für heute prüfen',
        'yesterday': 'Aufnahme für gestern prüfen',
        'other': 'Aufnahme für $weekday prüfen',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelSavedAdd => 'Gespeichert, aber noch nicht hinzugefügt.';

  @override
  String get goalPanelSavedConfirm => 'Gespeichert. Bestätige, damit es zählt.';

  @override
  String goalPanelSavedConfirmFirst(int count) {
    return 'Gespeichert. 1 von $count zu bestätigen.';
  }

  @override
  String get goalPanelSummary => 'Zusammenfassung';

  @override
  String get goalPanelSummaryComing =>
      'In deinen Worten. Eine Zusammenfassung kommt gleich.';

  @override
  String goalPatternBusiestHour(String hour) {
    return 'Die meisten Sitzungen beginnen gegen $hour:00. Öffne Insights für eine genauere Analyse.';
  }

  @override
  String get goalPatternTitle => 'Zeitmuster';

  @override
  String get goalPendingProposalBadge => 'Vorschlag wartet auf Prüfung';

  @override
  String get goalPickerSearchHint => 'Ziele suchen';

  @override
  String get goalProgressAgesOut => 'fällt heute Abend raus';

  @override
  String goalProgressCompactSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erfolgreiche Tage im Sieben-Tage-Fenster',
      one: '1 erfolgreicher Tag im Sieben-Tage-Fenster',
      zero: 'Keine erfolgreichen Tage im Sieben-Tage-Fenster',
    );
    return '$_temp0';
  }

  @override
  String get goalProgressDone => 'erledigt · Ziel erreicht';

  @override
  String get goalProgressHabitDayNoEntry => 'Kein Eintrag';

  @override
  String goalProgressHabitDaySemantics(String date, String outcome) {
    return '$date: $outcome';
  }

  @override
  String goalProgressHabitTarget(int count) {
    return '$count× pro 7 Tage';
  }

  @override
  String goalProgressHabitTargetWindow(int count, String window) {
    return '$count× · $window';
  }

  @override
  String get goalProgressPartial => 'erledigt · Ziel noch offen';

  @override
  String get goalProgressStripLoading => 'Tagesübersicht wird noch geladen';

  @override
  String get goalProgressToday => 'heute';

  @override
  String get goalPromiseAdd => 'Versprechen hinzufügen';

  @override
  String get goalPromiseEdit => 'Versprechen ändern';

  @override
  String get goalPromiseKeep => 'Ich habe es heute gehalten';

  @override
  String goalPromiseKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Diese Woche $count-mal gehalten',
      one: 'Diese Woche einmal gehalten',
    );
    return '$_temp0';
  }

  @override
  String get goalPromiseKeptToday => 'Heute gehalten';

  @override
  String get goalPromiseThenHint =>
      'Ich ziehe meine Schuhe an und gehe zehn Minuten';

  @override
  String get goalPromiseThenLabel => 'Was ich dann tue';

  @override
  String get goalPromiseTitle => 'Dein Versprechen';

  @override
  String get goalPromiseWhenHint => 'Wenn ich einen Lauf ausfallen lassen will';

  @override
  String get goalPromiseWhenLabel => 'Wenn es schwer wird';

  @override
  String get goalQuestionBannerCta => 'Im Chat antworten';

  @override
  String get goalQuestionBannerHeadline => 'Dein Coach hat eine Frage';

  @override
  String get goalQuestionDismiss => 'Frage ausblenden';

  @override
  String get goalReadingAboveTarget => 'Über dem Ziel';

  @override
  String goalReadingAboveTargetNamed(String name) {
    return '$name: über dem Ziel';
  }

  @override
  String goalReadingAverage(String average, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tagen',
      one: '1 Tag',
    );
    return 'Im Schnitt $average, aus $_temp0 mit Messwerten. Ziel: $target.';
  }

  @override
  String get goalReadingBelowTarget => 'Unter dem Ziel';

  @override
  String goalReadingBelowTargetNamed(String name) {
    return '$name: unter dem Ziel';
  }

  @override
  String goalReadingFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return 'Bisher $_temp0 mit Messwerten. Messwerte an ein paar weiteren Tagen ergeben einen fairen Schnitt.';
  }

  @override
  String goalReadingFewNamed(String name) {
    return '$name: zu wenige Messwerte';
  }

  @override
  String goalReadingNone(String date) {
    return 'In letzter Zeit kein Messwert. Der letzte ist vom $date.';
  }

  @override
  String get goalReadingOnTarget => 'Im Zielbereich';

  @override
  String get goalRecordOfferConflict =>
      'Du hast diese Messgröße an einem dieser Tage bereits protokolliert. Kläre vor dem Aufzeichnen, welcher Eintrag erhalten bleiben soll.';

  @override
  String get goalRecordOfferDeselectRow => 'Zeilenauswahl aufheben';

  @override
  String get goalRecordOfferDismiss => 'Verwerfen';

  @override
  String get goalRecordOfferEstimatedSplit =>
      'Geschätzte Aufteilung – bei Bedarf bearbeiten';

  @override
  String get goalRecordOfferIntro =>
      'Ich habe in deiner Aussage eine Menge gefunden. Prüfe die Werte, bevor etwas aufgezeichnet wird.';

  @override
  String get goalRecordOfferInvalidValue =>
      'Gib einen Wert größer als null ein.';

  @override
  String get goalRecordOfferNothingSelected =>
      'Wähle mindestens eine Zeile zum Aufzeichnen aus.';

  @override
  String goalRecordOfferOverline(String agentName, String measurableName) {
    return '$agentName bietet an · in $measurableName eintragen';
  }

  @override
  String goalRecordOfferProvenance(String agentName) {
    return 'Von dir gesagt, von $agentName aufgezeichnet';
  }

  @override
  String goalRecordOfferReceipt(int entryCount, String agentName) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount Einträge',
      one: '1 Eintrag',
    );
    return 'Aufgezeichnet · $_temp0 · von dir gesagt, von $agentName aufgezeichnet';
  }

  @override
  String goalRecordOfferRecordMany(int entryCount) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount Einträge',
      one: '1 Eintrag',
    );
    return '$_temp0 aufzeichnen';
  }

  @override
  String get goalRecordOfferRecordOne => 'Eintrag aufzeichnen';

  @override
  String get goalRecordOfferSelectRow => 'Zeile auswählen';

  @override
  String goalReliabilityWeeks(int achieved) {
    return '$achieved / 6 Wochen';
  }

  @override
  String goalReportReflectionAnswers(String dates) {
    return 'Zu deinen Check-ins: $dates';
  }

  @override
  String get goalReportSectionChange => 'Letzte Änderung';

  @override
  String get goalReportSectionCoverage => 'Datenabdeckung';

  @override
  String get goalReportSectionNext => 'Wie es weitergeht';

  @override
  String get goalReportSectionReflection => 'Aus deinen Check-ins';

  @override
  String get goalReportSectionStanding => 'Wie es steht';

  @override
  String get goalReportSectionWindow => 'Das größere Fenster';

  @override
  String goalSentTo(String provider) {
    return 'Geht an $provider';
  }

  @override
  String get goalSetupAlsoRemember => 'Ich merke mir auch';

  @override
  String goalSetupAtLeast(String measure, String target) {
    return '$measure: mindestens $target';
  }

  @override
  String goalSetupAtMost(String measure, String target) {
    return '$measure: höchstens $target';
  }

  @override
  String get goalSetupByHand => 'Selbst ausfüllen';

  @override
  String goalSetupCaption(int number) {
    return 'Neues Ziel. Frage $number';
  }

  @override
  String get goalSetupCaptionProposal => 'Neues Ziel. Letzter Schritt';

  @override
  String get goalSetupCaptionThinking => 'Neues Ziel. Fast fertig';

  @override
  String get goalSetupChangeAnswer => 'Vorherige Antwort ändern';

  @override
  String goalSetupChangePart(String label, String text) {
    return '$label ändern: $text';
  }

  @override
  String get goalSetupFailed =>
      'Das hat gerade nicht geklappt. Deine Antworten sind noch da.';

  @override
  String get goalSetupFinish => 'Das ist alles';

  @override
  String get goalSetupHabits => 'Das machst du';

  @override
  String get goalSetupHeardRight =>
      'Habe ich dich richtig verstanden? Ändere die Worte, wenn nicht, und sende.';

  @override
  String get goalSetupLessOften => 'Seltener';

  @override
  String get goalSetupMakeHabit => 'Zur Gewohnheit machen';

  @override
  String get goalSetupMeasurablesHelp =>
      'Nur was du auswählst, wird gesendet, mit Name und Einheit. Deine erfassten Werte bleiben hier.';

  @override
  String get goalSetupMedicineCaution =>
      'Hier geht es um eine Änderung deiner Medikamente, deshalb habe ich es nicht in den Plan aufgenommen. Bitte frag deine Ärztin, deinen Arzt oder die Apotheke, bevor du etwas änderst.';

  @override
  String get goalSetupMoreOften => 'Öfter';

  @override
  String get goalSetupMySuggestion => 'Mein Vorschlag';

  @override
  String get goalSetupNextThinking => 'Ich überlege mir die nächste Frage.';

  @override
  String get goalSetupNoModel =>
      'Ich brauche ein Modell, um dein Ziel zusammenzustellen. Wähle eines in den Einstellungen oder fülle es selbst aus.';

  @override
  String goalSetupNoTarget(String measure) {
    return '$measure: noch kein Zielwert';
  }

  @override
  String get goalSetupPartGoal => 'Ziel';

  @override
  String get goalSetupPartsHint => 'Tippe auf einen Teil, um ihn zu ändern.';

  @override
  String get goalSetupPartWatch => 'Das behalten wir im Blick';

  @override
  String goalSetupProposalLine(String title) {
    return 'Das ist dein Ziel: $title. Wollen wir anfangen?';
  }

  @override
  String get goalSetupQuestionWant => 'Was wünschst du dir für dieses Jahr?';

  @override
  String get goalSetupQuestionWantHelp =>
      'Sag oder schreib es so, wie du es guten Freunden erzählen würdest.';

  @override
  String goalSetupSaved(String answer) {
    return 'Notiert: $answer';
  }

  @override
  String get goalSetupSaveFailed =>
      'Das hat nicht geklappt. Nichts ist verloren.';

  @override
  String get goalSetupShowMeasurables => 'Dem Coach meine Messgrößen zeigen';

  @override
  String get goalSetupSkip => 'Frage überspringen';

  @override
  String get goalSetupSound => 'Ton';

  @override
  String get goalSetupStart => 'Ja, anfangen';

  @override
  String get goalSetupTargetKilograms => 'Zielwert in Kilogramm';

  @override
  String get goalSetupTargetLower => 'Unterer Wert';

  @override
  String get goalSetupTargetUpper => 'Oberer Wert';

  @override
  String get goalSetupThinking => 'Ich stelle dein Ziel zusammen.';

  @override
  String goalSetupTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal pro Woche',
      one: 'Einmal pro Woche',
    );
    return '$_temp0';
  }

  @override
  String get goalSetupTitle => 'Neues Ziel';

  @override
  String get goalSetupTryAgain => 'Noch einmal versuchen';

  @override
  String goalSetupUpperOverLower(String upper, String lower) {
    return '$upper zu $lower';
  }

  @override
  String get goalSetupWatchBloodPressure => 'Blutdruck';

  @override
  String get goalSetupWriteHere => 'Hier schreiben';

  @override
  String get goalsLoadFailed => 'Deine Ziele wurden nicht geladen.';

  @override
  String get goalStaysOnDevices => 'Bleibt auf deinen Geräten';

  @override
  String goalTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get goalTodayBriefingTitle => 'Heute';

  @override
  String get goalTodayRecorded => 'Heute erfasst';

  @override
  String get goalTodaySessionAnswerDone => 'Erledigt';

  @override
  String get goalTodaySessionAnswerSkipped => 'Heute ausgelassen';

  @override
  String get goalTodaySessionBackDay => 'Zurück zu deinem Tag';

  @override
  String get goalTodaySessionBackGoals => 'Zurück zu deinen Zielen';

  @override
  String goalTodaySessionCaption(int number, int total) {
    return 'Heute. Ziel $number von $total';
  }

  @override
  String get goalTodaySessionCaptionEnd => 'Heute. Fertig';

  @override
  String get goalTodaySessionEnd => 'Das ist heute.';

  @override
  String goalTodaySessionEndTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben warten in deinem Tag.',
      one: 'Eine Aufgabe wartet in deinem Tag.',
    );
    return '$_temp0';
  }

  @override
  String get goalTodaySessionLater => 'Später heute';

  @override
  String get goalTodaySessionOpen => 'Ziele durchgehen';

  @override
  String get goalTodaySessionQuestion =>
      'Ist es erledigt, oder machst du es später heute?';

  @override
  String get goalTodaySessionSavedTitle => 'Gespeichert';

  @override
  String get goalTodaySessionSkipToday => 'Heute auslassen';

  @override
  String get goalTryAgain => 'Erneut versuchen';

  @override
  String get goalUnitHours => 'Std.';

  @override
  String get goalUnitMinutes => 'Min.';

  @override
  String get goalUnsupportedCriterionBody =>
      'Dieses Ziel misst etwas, das diese Version von Lotti noch nicht lesen kann. Sein Fortschritt wird hier deshalb nicht aktualisiert, und auf diesem Gerät kannst du es nicht bearbeiten. Deine anderen Geräte halten es aktuell.';

  @override
  String get goalUnsupportedCriterionTitle =>
      'Aktualisiere die App, um dieses Ziel vollständig zu sehen';

  @override
  String goalWatchingMetric(String windowLabel) {
    return 'Updates von der verlinkten Quelle · $windowLabel';
  }

  @override
  String get goalWindowCalendarMonth => 'Kalendermonat';

  @override
  String get goalWindowCalendarWeek => 'Kalenderwoche';

  @override
  String goalWindowRollingDays(int count) {
    return 'rollierende $count Tage';
  }

  @override
  String get goalWindowSingleDay => 'ein einzelner Tag';

  @override
  String get goMenuTitle => 'Gehe zu';

  @override
  String get habitActiveFromLabel => 'Startdatum';

  @override
  String get habitActiveSwitchDescription =>
      'Wird auf der Gewohnheiten-Seite angezeigt';

  @override
  String get habitArchivedLabel => 'Archiviert';

  @override
  String habitAutoCompletedBody(String signal) {
    return 'Automatisch abgehakt anhand von $signal.';
  }

  @override
  String habitAutoCompletedCaption(String signal, String time) {
    return 'Abgehakt anhand von $signal um $time';
  }

  @override
  String habitAutoCompletedGroupTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gewohnheiten automatisch abgehakt',
      one: '1 Gewohnheit automatisch abgehakt',
    );
    return '$_temp0';
  }

  @override
  String habitAutoCompletedLateBody(String signal, String day) {
    return '$signal kam verspätet an; zählt für $day.';
  }

  @override
  String habitAutoCompletedTitle(String habit) {
    return '✓ $habit erledigt';
  }

  @override
  String get habitAutoPillLabel => 'auto';

  @override
  String get habitCategoryHint => 'Kategorie auswählen';

  @override
  String get habitCategoryLabel => 'Kategorie';

  @override
  String get habitCloseCompletionLabel => 'Gewohnheitserfassung schließen';

  @override
  String habitCompleteSemanticLabel(String habit) {
    return '$habit eintragen';
  }

  @override
  String get habitCompletionStatusCompleted => 'Erledigt';

  @override
  String get habitCompletionStatusFailed => 'Fehlgeschlagen';

  @override
  String get habitCompletionStatusOpen => 'Offen';

  @override
  String get habitCompletionStatusSkipped => 'Übersprungen';

  @override
  String get habitDeleteConfirm => 'Ja, diese Gewohnheit löschen';

  @override
  String get habitDeleteQuestion => 'Möchtest du diese Gewohnheit löschen?';

  @override
  String get habitEditorAddSignal => 'Signal hinzufügen';

  @override
  String get habitEditorBack => 'Zurück';

  @override
  String get habitEditorCompositeAll => 'Alle Signale';

  @override
  String get habitEditorCompositeAny => 'Ein beliebiges Signal';

  @override
  String habitEditorCompositeAtLeast(int count, int total) {
    return 'Mindestens $count von $total';
  }

  @override
  String get habitEditorCompositeChange => 'Ändern';

  @override
  String get habitEditorCompositeTitle =>
      'Wann gilt die Gewohnheit als erledigt?';

  @override
  String get habitEditorContinue => 'Weiter';

  @override
  String get habitEditorCreateAction => 'Gewohnheit anlegen';

  @override
  String get habitEditorCreatedToast => 'Gewohnheit angelegt';

  @override
  String get habitEditorCreateTitle => 'Neue Gewohnheit';

  @override
  String get habitEditorEditTitle => 'Gewohnheit bearbeiten';

  @override
  String get habitEditorExampleBloodPressure => 'Blutdruck messen';

  @override
  String get habitEditorExampleMedication => 'Medikamente nehmen';

  @override
  String get habitEditorExamplesHint =>
      'Tippe auf ein Beispiel, um damit zu starten – das passende Signal wird gleich mit ausgewählt.';

  @override
  String get habitEditorExampleSteps => '6.000 Schritte';

  @override
  String get habitEditorExampleStrength => 'funktionelles Krafttraining';

  @override
  String get habitEditorManualRowCaption =>
      'du erfasst es auf der Gewohnheiten-Seite';

  @override
  String get habitEditorManualRowTitle => 'Ich hake selbst ab';

  @override
  String get habitEditorNameHeading => 'Was willst du beibehalten?';

  @override
  String get habitEditorNameSubtitle =>
      'Nenn es, wie du willst – so steht es auf deiner Gewohnheiten-Seite.';

  @override
  String get habitEditorNotifyCaption =>
      'Eine Benachrichtigung pro Tag, wenn Signale sie abhaken';

  @override
  String get habitEditorNotifyTitle =>
      'Bei automatischem Abhaken benachrichtigen';

  @override
  String get habitEditorPickerEmpty => 'Nichts gefunden';

  @override
  String get habitEditorPickerHealth => 'Gesundheitsdaten';

  @override
  String get habitEditorPickerMeasurables => 'Messgrößen';

  @override
  String get habitEditorPickerSearchHint =>
      'Messgrößen, Gesundheitsdaten, Workouts suchen';

  @override
  String get habitEditorPickerTitle => 'Signal hinzufügen';

  @override
  String get habitEditorPickerWorkouts => 'Workouts';

  @override
  String get habitEditorRuleAnyEntry => 'Beliebiger Eintrag';

  @override
  String get habitEditorRuleAnyReading => 'Beliebiger Messwert';

  @override
  String get habitEditorRuleAnyWorkout => 'Beliebiges Workout';

  @override
  String get habitEditorRuleAtLeast => 'mindestens';

  @override
  String get habitEditorRuleAtMost => 'höchstens';

  @override
  String get habitEditorRuleDailyAtLeast => 'Täglich ≥';

  @override
  String get habitEditorRuleDailyAtMost => 'Täglich ≤';

  @override
  String get habitEditorRuleDistance => 'Distanz';

  @override
  String get habitEditorRuleDuration => 'Dauer';

  @override
  String get habitEditorRuleEnergy => 'Energie';

  @override
  String get habitEditorRuleTotalAtLeast => 'Mindestens';

  @override
  String get habitEditorRuleTotalAtMost => 'Höchstens';

  @override
  String get habitEditorSectionSettings => 'Einstellungen';

  @override
  String get habitEditorSignalsHeading =>
      'Woran erkennen wir, dass es erledigt ist?';

  @override
  String get habitEditorSignalsSubtitle =>
      'Erfasste Daten können diese Gewohnheit für dich abhaken.';

  @override
  String habitEditorStepProgress(int step, int total) {
    return 'Schritt $step von $total';
  }

  @override
  String get habitEditorThresholdRequired =>
      'Gib einen Wert für diese Regel ein';

  @override
  String get habitEditorValueBasisEither => 'Einen der beiden Werte';

  @override
  String get habitEditorValueBasisLabel => 'Schwellenwert vergleichen mit';

  @override
  String get habitEditorValueBasisSevenDayAverage => '7-Tage-Durchschnitt';

  @override
  String get habitEditorValueBasisToday => 'Heute';

  @override
  String get habitHealthBloodPressureDiastolic => 'Diastolischer Blutdruck';

  @override
  String get habitHealthBloodPressureSystolic => 'Systolischer Blutdruck';

  @override
  String get habitHealthBodyFat => 'Körperfett';

  @override
  String get habitHealthBodyMassIndex => 'Body-Mass-Index';

  @override
  String get habitHealthDistance => 'Distanz';

  @override
  String get habitHealthFlightsClimbed => 'Gestiegene Stockwerke';

  @override
  String get habitHealthHeartRateVariability => 'Herzfrequenzvariabilität';

  @override
  String get habitHealthRestingHeartRate => 'Ruhepuls';

  @override
  String get habitHealthSleepAsleep => 'Schlaf';

  @override
  String get habitHealthSleepAwake => 'Wach im Bett';

  @override
  String get habitHealthSleepDeep => 'Tiefschlaf';

  @override
  String get habitHealthSleepInBed => 'Zeit im Bett';

  @override
  String get habitHealthSleepLight => 'Leichter Schlaf';

  @override
  String get habitHealthSleepRem => 'REM-Schlaf';

  @override
  String get habitHealthSteps => 'Schritte';

  @override
  String get habitHealthWalkingHeartRate => 'Gehpuls';

  @override
  String get habitHealthWeight => 'Gewicht';

  @override
  String habitHeatmapDaySemantic(String date, int done, int total) {
    return '$date, $done von $total erledigt';
  }

  @override
  String get habitLogOtherDayHint => 'Halten, um einen anderen Tag einzutragen';

  @override
  String get habitMedicineDescription =>
      'Wird als genommen oder ausgelassen erfasst, ohne Serie. Mitteilungen nennen es nie.';

  @override
  String get habitMedicineLabel => 'Das ist ein Medikament';

  @override
  String habitMedicineLateBody(String day) {
    return 'Zählt für $day. Öffne Lotti, um zu sehen, worum es geht.';
  }

  @override
  String get habitMedicineOpenToday => 'Heute noch nicht erfasst';

  @override
  String get habitMedicineReminderBody =>
      'Öffne Lotti, um zu sehen, worum es geht.';

  @override
  String get habitMedicineReminderTitle => 'Eine Erinnerung von dir';

  @override
  String get habitMedicineSkipped => 'Ausgelassen';

  @override
  String get habitMedicineSkippedToday => 'Heute ausgelassen';

  @override
  String get habitMedicineSource => 'Medikament';

  @override
  String get habitMedicineTaken => 'Genommen';

  @override
  String get habitMedicineTakenToday => 'Heute genommen';

  @override
  String get habitNotRecordedLabel => 'Nicht erfasst';

  @override
  String get habitPriorityLabel => 'Priorität';

  @override
  String habitReflectInGoal(String goal) {
    return 'Diesen Tag in $goal reflektieren';
  }

  @override
  String get habitsAboveGoal => 'Im Plan';

  @override
  String habitsActiveHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktive Gewohnheiten',
      one: '1 aktive Gewohnheit',
    );
    return '$_temp0';
  }

  @override
  String get habitsAllDoneToday => 'Heute alles erledigt';

  @override
  String get habitsChartUseDynamicBaseline => 'Dynamische Basislinie verwenden';

  @override
  String get habitsChartUseZeroBaseline => 'Null-Basislinie verwenden';

  @override
  String get habitsCompletedHeader => 'Abgeschlossen';

  @override
  String get habitsCompletionRateTitle => 'Erfolgsquote';

  @override
  String get habitsConsistencyTitle => 'Beständigkeit';

  @override
  String habitsDayFailedPercent(int percent) {
    return '$percent% als verpasst erfasst';
  }

  @override
  String habitsDaySkippedPercent(int percent) {
    return '$percent% übersprungen';
  }

  @override
  String habitsDaySuccessfulPercent(int percent) {
    return '$percent% erfolgreich';
  }

  @override
  String get habitsDoneTodayLabel => 'Heute erledigte Gewohnheiten';

  @override
  String get habitSectionOptionsTitle => 'Optionen';

  @override
  String get habitsFilterAll => 'Alle';

  @override
  String get habitsFilterCompleted => 'Erledigt';

  @override
  String get habitsFilterOpenNow => 'Fällig';

  @override
  String get habitsFilterPendingLater => 'Später';

  @override
  String get habitsGoalLineLabel => 'Ziel';

  @override
  String get habitsHeatmapEmpty =>
      'Füge eine Gewohnheit hinzu, um deine Beständigkeit aufzubauen';

  @override
  String get habitsHeatmapLess => 'Weniger';

  @override
  String get habitsHeatmapMore => 'Mehr';

  @override
  String get habitSheetAutoCompletedBanner =>
      'Automatisch erledigt – die Daten sind erfasst. Füge einen Kommentar hinzu oder tippe einfach auf Speichern.';

  @override
  String get habitShowAlertAtLabel => 'Alarm anzeigen um';

  @override
  String get habitShowFromLabel => 'Anzeigen ab';

  @override
  String get habitSignalAnyEntry => 'beliebiger Eintrag';

  @override
  String get habitSignalAnyReading => 'beliebiger Messwert';

  @override
  String get habitSignalAnyWorkout => 'beliebiges Workout';

  @override
  String get habitSignalHabitDone => 'Gewohnheit erledigt';

  @override
  String get habitSignalRecordOther => 'Anderer Wert';

  @override
  String habitSignalSevenDayAverage(String value) {
    return '7-Tage-Durchschnitt: $value';
  }

  @override
  String habitSignalStatusDone(String target) {
    return '$target · erledigt';
  }

  @override
  String habitSignalStatusNotYet(String target) {
    return '$target · noch nicht';
  }

  @override
  String habitSignalStatusSoFar(String target, String value) {
    return '$target · bisher $value';
  }

  @override
  String habitSignalToday(String value) {
    return 'heute: $value';
  }

  @override
  String get habitSignalTodayLogged => 'heute: erfasst';

  @override
  String get habitSignalTodayNone => 'heute: —';

  @override
  String habitsLaggardHint(String habit, int kept, int active) {
    return '$habit — $kept von $active geschafft';
  }

  @override
  String get habitsOpenHeader => 'Jetzt fällig';

  @override
  String get habitsPendingLaterHeader => 'Später heute';

  @override
  String habitsPointsToGoal(int points) {
    return '$points Pkt. bis zum Ziel';
  }

  @override
  String get habitsRecordButton => 'Eintragen';

  @override
  String get habitsRollingAverageLabel => '7-Tage-Ø';

  @override
  String get habitsStartStreakToday => 'Starte heute eine Serie';

  @override
  String habitsStreakLongCount(int count) {
    return '$count mit 7-Tage-Serie';
  }

  @override
  String habitsStreakShortCount(int count) {
    return '$count mit 3-Tage-Serie';
  }

  @override
  String get habitsTapForBreakdown =>
      'Tippe auf einen Tag für die Aufschlüsselung';

  @override
  String habitsToGoCount(int count) {
    return 'noch $count';
  }

  @override
  String habitStreakDaysSemantic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '1 Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get habitsVsPreviousWeek => 'ggü. Vorwoche';

  @override
  String get habitUnitKilocalories => 'kcal';

  @override
  String get habitUnitKilometres => 'km';

  @override
  String get habitUnitMinutes => 'Min.';

  @override
  String get helpMenuCommandPalette => 'Befehlspalette…';

  @override
  String get helpMenuKeyboardShortcuts => 'Tastaturkurzbefehle…';

  @override
  String get helpMenuTitle => 'Hilfe';

  @override
  String get historyCustomRangeEndTitle => 'Enddatum';

  @override
  String historyCustomRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get historyCustomRangeStartTitle => 'Startdatum';

  @override
  String get historyDeleteConfirmAction => 'Entfernen';

  @override
  String get historyDeleteConfirmMessage =>
      'Dieser Besuch wird endgültig entfernt. Das Element selbst bleibt unverändert.';

  @override
  String get historyDeleteConfirmTitle => 'Aus dem Verlauf entfernen?';

  @override
  String get historyDeleteTooltip => 'Aus dem Verlauf entfernen';

  @override
  String get historyEmptyHint =>
      'Aufgaben, Einträge und Projekte, die du öffnest, erscheinen hier.';

  @override
  String get historyEmptyTitle => 'Noch nichts hier';

  @override
  String get historyEntityGone => 'Nicht mehr verfügbar';

  @override
  String get historyLoadError => 'Dein Verlauf konnte nicht geladen werden.';

  @override
  String get historyNoMatchesHint =>
      'Versuch eine andere Suche oder einen längeren Zeitraum.';

  @override
  String get historyNoMatchesTitle => 'Keine Treffer';

  @override
  String get historyRangeAllTime => 'Gesamt';

  @override
  String get historyRangeCustom => 'Zeitraum';

  @override
  String get historyRangeLast30Days => '30 Tage';

  @override
  String get historyRangeLast7Days => '7 Tage';

  @override
  String get historyRangeLast90Days => '90 Tage';

  @override
  String get historySearchHint => 'Verlauf durchsuchen';

  @override
  String historyTimestampToday(String time) {
    return 'Heute, $time';
  }

  @override
  String historyTimestampYesterday(String time) {
    return 'Gestern, $time';
  }

  @override
  String get historyTitle => 'Verlauf';

  @override
  String get historyUntitled => 'Ohne Titel';

  @override
  String get homeWidgetHabits => 'Gewohnheiten heute';

  @override
  String homeWidgetMore(int count) {
    return '+$count weitere';
  }

  @override
  String get homeWidgetNoHabits => 'Heute keine Gewohnheiten';

  @override
  String get homeWidgetNote => 'Notiz';

  @override
  String get homeWidgetNothingDue => 'Nichts fällig';

  @override
  String get homeWidgetOff => 'Widgets in Lotti einschalten';

  @override
  String get homeWidgetOverdue => 'Überfällig';

  @override
  String get homeWidgetPhoto => 'Foto';

  @override
  String get homeWidgetStale => 'Öffne Lotti zum Aktualisieren';

  @override
  String get homeWidgetTask => 'Aufgabe';

  @override
  String get homeWidgetTasksDue => 'Fällige Aufgaben';

  @override
  String get homeWidgetToday => 'Heute';

  @override
  String get homeWidgetVoice => 'Sprache';

  @override
  String get imageGenerationError => 'Bildgenerierung fehlgeschlagen';

  @override
  String get imageGenerationGenerating => 'Bild wird generiert...';

  @override
  String get imageGenerationProviderRejectedTitle =>
      'Der Bildanbieter hat diese Anfrage abgelehnt';

  @override
  String imageGenerationWithReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mit $count Referenzbildern',
      one: 'Mit 1 Referenzbild',
      zero: 'Keine Referenzbilder',
    );
    return '$_temp0';
  }

  @override
  String get imagePromptGenerationCardTitle => 'KI-Bild-Prompt';

  @override
  String get imagePromptGenerationCopiedSnackbar =>
      'Bild-Prompt in Zwischenablage kopiert';

  @override
  String get imagePromptGenerationCopyButton => 'Prompt kopieren';

  @override
  String get imagePromptGenerationCopyTooltip =>
      'Bild-Prompt in Zwischenablage kopieren';

  @override
  String get imagePromptGenerationExpandTooltip =>
      'Vollständigen Prompt anzeigen';

  @override
  String get imagePromptGenerationFullPromptLabel =>
      'Vollständiger Bild-Prompt:';

  @override
  String get images => 'Bilder';

  @override
  String get imageViewerDownloadFailed =>
      'Bild konnte nicht gespeichert werden';

  @override
  String get imageViewerDownloadingTooltip => 'Bild wird gespeichert';

  @override
  String get imageViewerDownloadPermissionDenied =>
      'Fotozugriff verweigert – aktiviere ihn in den Einstellungen';

  @override
  String imageViewerDownloadSaved(String fileName) {
    return '$fileName gespeichert';
  }

  @override
  String get imageViewerDownloadSavedToGallery => 'In Fotos gespeichert';

  @override
  String get imageViewerDownloadTooltip => 'Bild herunterladen';

  @override
  String get imageViewerNextTooltip => 'Nächstes Bild';

  @override
  String get imageViewerPreviousTooltip => 'Vorheriges Bild';

  @override
  String get inactiveLabel => 'Inaktiv';

  @override
  String get inactiveSwitchDescription =>
      'Kann für neue Einträge gewählt werden, wenn aktiv';

  @override
  String get inferenceProfileAudioPostProcessing => 'Audio-Nachbearbeitung';

  @override
  String get inferenceProfileAudioPostProcessingUsesThinking =>
      'Ohne Auswahl wird das Standardmodell verwendet';

  @override
  String get inferenceProfileChat => 'Chat-Modell';

  @override
  String get inferenceProfileChatUsesThinking =>
      'Ohne Auswahl wird das Standardmodell verwendet';

  @override
  String get inferenceProfileChooseModelTitle => 'Modell auswählen';

  @override
  String get inferenceProfileChooseTitle => 'Inferenzprofil auswählen';

  @override
  String get inferenceProfileCreateTitle => 'Profil erstellen';

  @override
  String get inferenceProfileDefaultModelHelper =>
      'Agenten laufen auf diesem Modell. Chat und Audio-Nachbearbeitung nutzen es, wenn sie leer bleiben.';

  @override
  String get inferenceProfileDescriptionLabel => 'Beschreibung';

  @override
  String get inferenceProfileDesktopOnly => 'Nur Desktop';

  @override
  String get inferenceProfileDesktopOnlyDescription =>
      'Nur auf Desktop-Plattformen verfügbar (z.B. für lokale Modelle)';

  @override
  String inferenceProfileDetailLoadError(String error) {
    return 'Profil konnte nicht geladen werden: $error';
  }

  @override
  String get inferenceProfileDetailNotFound => 'Profil nicht gefunden';

  @override
  String get inferenceProfileEditTitle => 'Profil bearbeiten';

  @override
  String get inferenceProfileImageGeneration => 'Bilderzeugung';

  @override
  String get inferenceProfileImageRecognition => 'Bilderkennung';

  @override
  String get inferenceProfileModelUnavailable =>
      'Modell nicht verfügbar – sein Anbieter wurde möglicherweise entfernt';

  @override
  String get inferenceProfileNameLabel => 'Profilname';

  @override
  String get inferenceProfileNameRequired => 'Ein Profilname ist erforderlich';

  @override
  String get inferenceProfilePinnedHostHelper =>
      'Wenn gesetzt, führt nur dieses Gerät die Inferenz für synchronisierte Audio-Einträge automatisch aus, die dieses Profil verwenden.';

  @override
  String get inferenceProfilePinnedHostLabel => 'Verknüpftes Gerät';

  @override
  String get inferenceProfilePinnedHostNoEligibleNodes =>
      'Keine bekannten Geräte bieten die Anbieter, die dieses Profil verwendet. Öffne die Sync-Knoten-Einstellungen auf dem Zielgerät.';

  @override
  String get inferenceProfilePinnedHostNoneHelper =>
      'Synchronisierte Audio-Einträge werden nicht automatisch transkribiert, wenn kein Gerät verknüpft ist.';

  @override
  String get inferenceProfilePinnedHostNoneLabel =>
      'Nicht verknüpft (kein Auto-Trigger)';

  @override
  String get inferenceProfilePinnedHostThisDeviceSuffix => ' (dieses Gerät)';

  @override
  String get inferenceProfileReadAloud => 'Vorlesen';

  @override
  String get inferenceProfileReadAloudHint =>
      'Ohne Auswahl wird die Stimme auf dem Gerät verwendet';

  @override
  String get inferenceProfileSelectModel => 'Modell auswählen…';

  @override
  String get inferenceProfileSelectProfile => 'Profil auswählen…';

  @override
  String get inferenceProfilesEmpty => 'Noch keine Inferenz-Profile';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Bildanalyse';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Bildanalyse (Aufgabenkontext)';

  @override
  String inferenceProfileSkillModelRequired(String slotName) {
    return '$slotName-Modell muss gesetzt sein';
  }

  @override
  String get inferenceProfileSkillsSection => 'Automatisierte Fähigkeiten';

  @override
  String get inferenceProfileSkillSummarizeRecording =>
      'Aufnahme-Zusammenfassung';

  @override
  String get inferenceProfileSkillTranscribe => 'Audiotranskription';

  @override
  String get inferenceProfileSkillTranscribeTaskContext =>
      'Transkription (Aufgabenkontext)';

  @override
  String inferenceProfileSkillUsesModel(String slotName) {
    return 'Verwendet den Platz $slotName';
  }

  @override
  String get inferenceProfilesTitle => 'Inferenz-Profile';

  @override
  String get inferenceProfileThinkBeforeAnswering =>
      'Vor dem Antworten nachdenken';

  @override
  String get inferenceProfileThinkBeforeAnsweringDescription =>
      'Das Modell denkt das Problem zuerst durch: gründlichere Antworten, aber langsamer und mehr Tokens.';

  @override
  String get inferenceProfileThinking => 'Standardmodell';

  @override
  String get inferenceProfileThinkingHighEnd => 'High-End-Modell';

  @override
  String get inferenceProfileThinkingLevel => 'Denkstufe';

  @override
  String get inferenceProfileThinkingRequired =>
      'Ein Standardmodell ist erforderlich';

  @override
  String get inferenceProfileTranscription => 'Transkription';

  @override
  String get inferenceProfileUnavailable => 'Inferenzprofil nicht verfügbar';

  @override
  String get inputDataTypeAudioFilesDescription =>
      'Audiodateien als Eingabe verwenden';

  @override
  String get inputDataTypeAudioFilesName => 'Audiodateien';

  @override
  String get inputDataTypeImagesDescription => 'Bilder als Eingabe verwenden';

  @override
  String get inputDataTypeImagesName => 'Bilder';

  @override
  String get inputDataTypeTaskDescription =>
      'Aktuelle Aufgabe als Eingabe verwenden';

  @override
  String get inputDataTypeTaskName => 'Aufgabe';

  @override
  String get inputDataTypeTasksListDescription =>
      'Aufgabenliste als Eingabe verwenden';

  @override
  String get inputDataTypeTasksListName => 'Aufgabenliste';

  @override
  String get insightsChartCompareCaption => 'Dieser Zeitraum vs. der vorige';

  @override
  String get insightsChartCompareCaptionPartial =>
      'Dieser Zeitraum bisher vs. der vorige';

  @override
  String get insightsChartCompareHint => 'Vergleich in der Tabelle unten';

  @override
  String get insightsChartCumulativeCaption => 'Laufende Summe im Zeitraum';

  @override
  String get insightsChartCumulativeShort =>
      'Noch zu wenige Tage für eine laufende Summe';

  @override
  String get insightsChartDailyCaption => 'Zeit pro Tag';

  @override
  String get insightsChartHourlyCaption => 'Zeit pro Stunde';

  @override
  String get insightsChartPerDay => 'Pro Tag';

  @override
  String get insightsChartPerHour => 'Pro Stunde';

  @override
  String get insightsChartPerWeek => 'Pro Woche';

  @override
  String get insightsChartRunningTotal => 'Laufende Summe';

  @override
  String get insightsChartTitle => 'Zeit nach Kategorie';

  @override
  String get insightsChartWeeklyCaption => 'Zeit pro Woche';

  @override
  String get insightsChooseFocusCategories => 'Fokus-Kategorien wählen';

  @override
  String get insightsCompare => 'Vergleichen';

  @override
  String get insightsCompareFullPeriod => 'ganzer Zeitraum';

  @override
  String get insightsComparePrevious => 'Vorher';

  @override
  String get insightsCompareSameDays => 'gleiche Tage';

  @override
  String get insightsCompareTooltip => 'Mit dem vorigen Zeitraum vergleichen';

  @override
  String get insightsCompareVs => 'vs';

  @override
  String get insightsDeletedCategory => 'Gelöschte Kategorie';

  @override
  String get insightsDeltaNew => 'neu';

  @override
  String get insightsEmptyBody =>
      'Zeit, die du auf Einträgen und Aufgaben erfasst, erscheint hier.';

  @override
  String get insightsEmptyChart => 'Keine Daten in diesem Zeitraum';

  @override
  String get insightsEmptyPreviousPeriod => 'Vorigen Zeitraum anzeigen';

  @override
  String get insightsEmptyShowYear => 'Dieses Jahr anzeigen';

  @override
  String get insightsEmptyTitle => 'Keine erfasste Zeit in diesem Zeitraum';

  @override
  String get insightsFocusCategoriesEmpty => 'Noch keine aktiven Kategorien.';

  @override
  String get insightsFocusCategoriesTitle => 'Fokus-Kategorien';

  @override
  String get insightsKpiFocus => 'FOKUS';

  @override
  String get insightsKpiFocusHelp => 'Kategorien, die du beobachtest';

  @override
  String get insightsKpiOther => 'SONSTIGES';

  @override
  String get insightsKpiOtherHelp => 'Alles andere';

  @override
  String insightsKpiTopCategory(String category, String share) {
    return 'Meiste Zeit für $category · $share';
  }

  @override
  String get insightsKpiTotal => 'GESAMT';

  @override
  String get insightsLoadError => 'Zeitdaten konnten nicht geladen werden';

  @override
  String get insightsOtherCategories => 'Sonstiges';

  @override
  String get insightsPartialWeek => 'Teilwoche';

  @override
  String get insightsPeriodDay => 'Tag';

  @override
  String get insightsPeriodJump => 'Zu einem Datum springen';

  @override
  String get insightsPeriodMonth => 'Monat';

  @override
  String get insightsPeriodNext => 'Nächster Zeitraum';

  @override
  String get insightsPeriodPrevious => 'Vorheriger Zeitraum';

  @override
  String get insightsPeriodQuarter => 'Quartal';

  @override
  String get insightsPeriodToDateSuffix => 'bisher';

  @override
  String get insightsPeriodWeek => 'Woche';

  @override
  String get insightsPeriodYear => 'Jahr';

  @override
  String get insightsRangeMonthToDate => 'Dieser Monat bisher';

  @override
  String get insightsRangeMtd => 'Dieser Monat';

  @override
  String get insightsRangeYearToDate => 'Dieses Jahr bisher';

  @override
  String get insightsRangeYtd => 'Dieses Jahr';

  @override
  String get insightsRefreshError =>
      'Aktualisierung fehlgeschlagen — zuletzt geladene Daten werden angezeigt';

  @override
  String get insightsTableAvgPerDay => 'Ø/TAG';

  @override
  String get insightsTableCategory => 'KATEGORIE';

  @override
  String get insightsTableCompareNote => 'Änderung ggü. dem vorigen Zeitraum';

  @override
  String get insightsTableCurrent => 'AKTUELL';

  @override
  String get insightsTableDelta => 'Änderung';

  @override
  String get insightsTablePrevious => 'VORHER';

  @override
  String get insightsTableShare => 'ANTEIL';

  @override
  String get insightsTableTotal => 'GESAMT';

  @override
  String get insightsTimeAnalysisTitle => 'Zeitanalyse';

  @override
  String get insightsUncategorized => 'Ohne Kategorie';

  @override
  String get journalCopyImageLabel => 'Bild kopieren';

  @override
  String get journalDateFromLabel => 'Datum von:';

  @override
  String get journalDateInvalid => 'Ungültiger Datumsbereich';

  @override
  String get journalDateLabel => 'Datum';

  @override
  String get journalDateNowButton => 'Jetzt';

  @override
  String get journalDateSaveButton => 'Speichern';

  @override
  String get journalDateTimeRangeTitle => 'Datum & Uhrzeit';

  @override
  String get journalDateToLabel => 'Datum bis:';

  @override
  String get journalDeleteConfirm => 'Ja, diesen Eintrag löschen';

  @override
  String get journalDeleteFailed =>
      'Der Eintrag konnte nicht gelöscht werden — versuch es noch einmal';

  @override
  String get journalDeleteHint => 'Eintrag löschen';

  @override
  String get journalDeleteQuestion =>
      'Möchtest du diesen Journaleintrag löschen?';

  @override
  String get journalDurationLabel => 'Dauer';

  @override
  String get journalEndDateLabel => 'Enddatum';

  @override
  String get journalEndsAnotherDayHint => 'Eigenes Enddatum wählen';

  @override
  String get journalEndsAnotherDayLabel => 'Endet an einem anderen Tag';

  @override
  String get journalEndTimeLabel => 'Endzeit';

  @override
  String get journalEntryExpandLabel => 'Eintrag erweitern';

  @override
  String get journalFilterEntryTypesTitle => 'Eintragstypen';

  @override
  String get journalFilterFlagged => 'Markiert';

  @override
  String get journalFilterPrivate => 'Privat';

  @override
  String get journalFilterShowTitle => 'Anzeigen';

  @override
  String get journalFilterStarred => 'Favoriten';

  @override
  String get journalFilterTitle => 'Tagebuch filtern';

  @override
  String get journalHideLinkHint => 'Link ausblenden';

  @override
  String get journalHideMapHint => 'Karte ausblenden';

  @override
  String get journalLinkedEntriesActivityFilterAudio => 'Audio';

  @override
  String get journalLinkedEntriesActivityFilterCode => 'Code';

  @override
  String get journalLinkedEntriesActivityFilterImages => 'Bilder';

  @override
  String get journalLinkedEntriesActivityFilterTimer => 'Timer';

  @override
  String get journalLinkedEntriesActivityFilterVideos => 'Videos';

  @override
  String get journalLinkedEntriesFilterModalTitle => 'Filtern & Sortieren';

  @override
  String get journalLinkedEntriesShowFlaggedOnly =>
      'Nur markierte Einträge anzeigen';

  @override
  String get journalLinkedEntriesShowHidden => 'Versteckte Einträge anzeigen';

  @override
  String get journalLinkedEntriesSortLabel => 'Sortieren nach';

  @override
  String get journalLinkedEntriesSortNewestFirst => 'Neueste zuerst';

  @override
  String get journalLinkedEntriesSortOldestFirst => 'Älteste zuerst';

  @override
  String get journalLinkedFromLabel => 'Verknüpft von:';

  @override
  String get journalLinkFromHint => 'Verknüpfen von';

  @override
  String get journalLinkToHint => 'Verknüpfen mit';

  @override
  String journalOvernightNextDay(String date) {
    return 'Endet $date (nächster Tag)';
  }

  @override
  String get journalPrivateTooltip => 'nur privat';

  @override
  String get journalSearchHint => 'Tagebuch durchsuchen...';

  @override
  String get journalSetEndDateTimeNowSemantic =>
      'Enddatum und -zeit auf jetzt setzen';

  @override
  String get journalSetStartDateTimeNowSemantic =>
      'Startdatum und -zeit auf jetzt setzen';

  @override
  String get journalShareHint => 'Teilen';

  @override
  String get journalShowLinkHint => 'Link anzeigen';

  @override
  String get journalShowMapHint => 'Karte anzeigen';

  @override
  String get journalStartDateLabel => 'Startdatum';

  @override
  String get journalStartTimeLabel => 'Startzeit';

  @override
  String get journalTodayButton => 'Heute';

  @override
  String get journalToggleFlaggedTitle => 'Markiert';

  @override
  String get journalTogglePrivateTitle => 'Privat';

  @override
  String get journalToggleStarredTitle => 'Favorit';

  @override
  String get journalUnlinkConfirm => 'Ja, Eintrag trennen';

  @override
  String get journalUnlinkHint => 'Trennen';

  @override
  String get journalUnlinkQuestion =>
      'Möchtest du diesen Eintrag wirklich trennen?';

  @override
  String get keyboardCommandActivate => 'Fokussiertes Element aktivieren';

  @override
  String get keyboardCommandCategoryCreation => 'Erstellen';

  @override
  String get keyboardCommandCategoryEditing => 'Bearbeiten';

  @override
  String get keyboardCommandCategoryGeneral => 'Allgemein';

  @override
  String get keyboardCommandCategoryListsAndControls =>
      'Listen und Bedienelemente';

  @override
  String get keyboardCommandCategoryNavigation => 'Navigation';

  @override
  String get keyboardCommandCategoryView => 'Ansicht';

  @override
  String get keyboardCommandCreateInContext =>
      'In der aktuellen Ansicht erstellen';

  @override
  String get keyboardCommandFocusSearch => 'Suche fokussieren';

  @override
  String get keyboardCommandMoveDown =>
      'Fokussiertes Element nach unten verschieben';

  @override
  String get keyboardCommandMoveUp =>
      'Fokussiertes Element nach oben verschieben';

  @override
  String keyboardCommandNavigate(String destination) {
    return 'Zu $destination wechseln';
  }

  @override
  String get keyboardCommandNextRegion => 'Nächsten Bereich fokussieren';

  @override
  String get keyboardCommandOpenPalette => 'Befehlspalette öffnen';

  @override
  String get keyboardCommandPageDown => 'Eine Seite nach unten';

  @override
  String get keyboardCommandPageUp => 'Eine Seite nach oben';

  @override
  String get keyboardCommandPreviousRegion => 'Vorherigen Bereich fokussieren';

  @override
  String get keyboardCommandRefresh => 'Aktuelle Ansicht aktualisieren';

  @override
  String get keyboardCommandRename => 'Fokussiertes Element umbenennen';

  @override
  String get keyboardCommandSelectFirst => 'Erstes Element auswählen';

  @override
  String get keyboardCommandSelectLast => 'Letztes Element auswählen';

  @override
  String get keyboardCommandSelectNext => 'Nächstes Element auswählen';

  @override
  String get keyboardCommandSelectPrevious => 'Vorheriges Element auswählen';

  @override
  String get keyboardCommandToggle => 'Fokussiertes Element umschalten';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyArrowDown => 'Pfeil nach unten';

  @override
  String get keyboardKeyArrowLeft => 'Pfeil nach links';

  @override
  String get keyboardKeyArrowRight => 'Pfeil nach rechts';

  @override
  String get keyboardKeyArrowUp => 'Pfeil nach oben';

  @override
  String get keyboardKeyControl => 'Strg';

  @override
  String get keyboardKeyDelete => 'Entf';

  @override
  String get keyboardKeyEnd => 'Ende';

  @override
  String get keyboardKeyEnter => 'Eingabe';

  @override
  String get keyboardKeyEscape => 'Esc';

  @override
  String get keyboardKeyHome => 'Pos 1';

  @override
  String get keyboardKeyMinus => 'Minus';

  @override
  String get keyboardKeyOr => 'oder';

  @override
  String get keyboardKeyPageDown => 'Bild ab';

  @override
  String get keyboardKeyPageUp => 'Bild auf';

  @override
  String get keyboardKeyPlus => 'Plus';

  @override
  String get keyboardKeyShift => 'Umschalt';

  @override
  String get keyboardKeySpace => 'Leertaste';

  @override
  String get keyboardResizeDividerLabel => 'Bereiche anpassen';

  @override
  String keyboardResizeDividerValue(int value, int min, int max) {
    return 'Bereiche anpassen, $value Pixel. Bereich $min bis $max Pixel.';
  }

  @override
  String get keyboardShortcutsNoResults =>
      'Keine Kurzbefehle passen zu deiner Suche';

  @override
  String get keyboardShortcutsSearchHint => 'Kurzbefehle suchen…';

  @override
  String get keyboardShortcutsSubtitle =>
      'Alle Desktop-Befehle und ihre aktuellen Tastenkombinationen.';

  @override
  String get keyboardShortcutsTitle => 'Tastaturkurzbefehle';

  @override
  String knowledgeGraphAgeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String knowledgeGraphAgeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Monaten',
      one: 'vor 1 Monat',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeToday => 'Heute';

  @override
  String knowledgeGraphAgeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Wochen',
      one: 'vor 1 Woche',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeYesterday => 'Gestern';

  @override
  String get knowledgeGraphBack => 'Zurück';

  @override
  String get knowledgeGraphCloseDetails => 'Details schließen';

  @override
  String get knowledgeGraphDensity => 'Dichte';

  @override
  String get knowledgeGraphDensityBalanced => 'Ausgewogen';

  @override
  String get knowledgeGraphDensityCalm => 'Ruhig';

  @override
  String get knowledgeGraphDensityExplore => 'Erkunden';

  @override
  String get knowledgeGraphEmpty => 'Noch keine Verknüpfungen zum Erkunden';

  @override
  String get knowledgeGraphEntryLoadError =>
      'Dieser Eintrag konnte nicht geladen werden';

  @override
  String get knowledgeGraphEntryNotFound => 'Eintrag nicht gefunden';

  @override
  String get knowledgeGraphError => 'Wissensgraph konnte nicht geladen werden';

  @override
  String get knowledgeGraphFilterCategories => 'Kategorien';

  @override
  String get knowledgeGraphFilterRecency => 'Aktualität';

  @override
  String get knowledgeGraphFilterRelations => 'Beziehungen';

  @override
  String get knowledgeGraphFilters => 'Filter';

  @override
  String get knowledgeGraphFilterTaskStatus => 'Aufgabenstatus';

  @override
  String get knowledgeGraphFilterTypes => 'Typen';

  @override
  String get knowledgeGraphForward => 'Vorwärts';

  @override
  String get knowledgeGraphLast30Days => 'Letzte 30 Tage';

  @override
  String get knowledgeGraphLast7Days => 'Letzte 7 Tage';

  @override
  String get knowledgeGraphLast90Days => 'Letzte 90 Tage';

  @override
  String knowledgeGraphLinkedSection(int count) {
    return 'VERKNÜPFT · $count';
  }

  @override
  String get knowledgeGraphMoreBelow => 'Weiter unten';

  @override
  String get knowledgeGraphMoreLinks => 'Weitere Verknüpfungen';

  @override
  String knowledgeGraphNodeCount(int count) {
    return 'Knoten: $count';
  }

  @override
  String get knowledgeGraphNodeTypeAiSummary => 'KI-Zusammenfassung';

  @override
  String get knowledgeGraphNodeTypeAudioNote => 'Audionotiz';

  @override
  String get knowledgeGraphNodeTypeChecklist => 'Checkliste';

  @override
  String get knowledgeGraphNodeTypeChecklistItem => 'Checklisteneintrag';

  @override
  String get knowledgeGraphNodeTypeNote => 'Notiz';

  @override
  String get knowledgeGraphNodeTypePhoto => 'Foto';

  @override
  String get knowledgeGraphNodeTypeProject => 'Projekt';

  @override
  String get knowledgeGraphNodeTypeRating => 'Bewertung';

  @override
  String get knowledgeGraphNodeTypeTask => 'Aufgabe';

  @override
  String get knowledgeGraphOneHop => '1 Schritt';

  @override
  String get knowledgeGraphOpenDetails => 'Details öffnen';

  @override
  String get knowledgeGraphOpenPhoto => 'Foto im Vollbild ansehen';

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
  String get knowledgeGraphRecenter => 'Neu zentrieren';

  @override
  String get knowledgeGraphRecentToOlder => 'Neu → älter';

  @override
  String get knowledgeGraphRelationAiSource => 'KI-Quelle';

  @override
  String get knowledgeGraphRelationAssociation => 'Verknüpfter Eintrag';

  @override
  String get knowledgeGraphRelationChecklist => 'Checkliste';

  @override
  String get knowledgeGraphRelationInProject => 'Im Projekt';

  @override
  String get knowledgeGraphRelationLinkedTask => 'Verknüpfte Aufgabe';

  @override
  String get knowledgeGraphRelationNoteLog => 'Notiz / Protokoll';

  @override
  String get knowledgeGraphRelationRating => 'Bewertung';

  @override
  String get knowledgeGraphSummarySection => 'ZUSAMMENFASSUNG';

  @override
  String get knowledgeGraphTitle => 'Wissensgraph';

  @override
  String get knowledgeGraphTooltip => 'Verknüpfungen erkunden';

  @override
  String get knowledgeGraphTopologyOverview => 'Topologieübersicht';

  @override
  String get knowledgeGraphTwoHops => '2 Schritte';

  @override
  String get knowledgeGraphViewConnections => 'Verbindungen';

  @override
  String get knowledgeGraphViewGraph => 'Graph';

  @override
  String knowledgeGraphWalkHint(int count) {
    return 'Tippe auf einen Knoten · Knoten: $count';
  }

  @override
  String get linkBlocksCycleErrorMessage =>
      'Das würde einen blockierenden Kreislauf erzeugen — wähle eine andere Aufgabe.';

  @override
  String linkCreatedMessage(String relation, String title) {
    return '$relation: $title';
  }

  @override
  String get linkCreatedUndo => 'Rückgängig';

  @override
  String get linkCreateFailedMessage =>
      'Die Verknüpfung konnte nicht erstellt werden. Bitte versuche es erneut.';

  @override
  String get linkedTaskImageBadge => 'Von verknüpfter Aufgabe';

  @override
  String get linkedTasksAdd => 'Verknüpfte Aufgabe hinzufügen';

  @override
  String get linkedTasksAddHint => 'Neue Aufgabe benennen oder eine finden';

  @override
  String get linkedTasksAddTitle => 'Was ist die Aufgabe?';

  @override
  String linkedTasksAlreadyLinked(String relation) {
    return 'Schon verknüpft · $relation';
  }

  @override
  String get linkedTasksCreated => 'Erstellt und verknüpft';

  @override
  String linkedTasksCreateNamed(String title) {
    return '„$title“ erstellen';
  }

  @override
  String get linkedTasksEdit => 'Verknüpfte Aufgaben bearbeiten';

  @override
  String get linkedTasksLinked => 'Verknüpft';

  @override
  String get linkedTasksLinkHeading => 'Eine vorhandene verknüpfen';

  @override
  String get linkedTasksMoreRelations => 'Mehr…';

  @override
  String get linkedTasksOrLinkHeading => 'Oder eine vorhandene verknüpfen';

  @override
  String get linkedTasksRelationQuestion => 'Was verbindet sie?';

  @override
  String get linkedTasksRemove => 'Verknüpfung entfernen';

  @override
  String get linkedTasksRemoved => 'Verknüpfung entfernt';

  @override
  String linkedTasksShowAll(int count) {
    return 'Alle $count anzeigen';
  }

  @override
  String get linkedTasksTitle => 'Verknüpfte Aufgaben';

  @override
  String get linkPhraseBasic => 'Verwandt';

  @override
  String get linkPhraseBlocksInverse => 'Blockiert von';

  @override
  String get linkPhraseBlocksPrimary => 'Blockiert';

  @override
  String get linkPhraseDuplicatesInverse => 'Dupliziert von';

  @override
  String get linkPhraseDuplicatesPrimary => 'Dupliziert';

  @override
  String get linkPhraseFixesInverse => 'Behoben durch';

  @override
  String get linkPhraseFixesPrimary => 'Behebt';

  @override
  String get linkPhraseFollowsUpInverse => 'Folgeaufgabe';

  @override
  String get linkPhraseFollowsUpPrimary => 'Folgt auf';

  @override
  String get linkPhraseSupersedesInverse => 'Ersetzt durch';

  @override
  String get linkPhraseSupersedesPrimary => 'Ersetzt';

  @override
  String get linkSentenceBasic => 'Sie gehören einfach zusammen';

  @override
  String get linkSentenceBlocksInverse =>
      'Sie muss vor dieser Aufgabe erledigt sein';

  @override
  String get linkSentenceBlocksPrimary =>
      'Diese Aufgabe muss vorher erledigt sein';

  @override
  String get linkSentenceDuplicatesInverse =>
      'Sie ist ein Duplikat dieser Aufgabe';

  @override
  String get linkSentenceDuplicatesPrimary =>
      'Diese Aufgabe ist ein Duplikat davon';

  @override
  String get linkSentenceFixesInverse => 'Sie behebt diese Aufgabe';

  @override
  String get linkSentenceFixesPrimary => 'Diese Aufgabe behebt sie';

  @override
  String get linkSentenceFollowsUpInverse => 'Sie folgt auf diese Aufgabe';

  @override
  String get linkSentenceFollowsUpPrimary => 'Diese Aufgabe folgt auf sie';

  @override
  String get linkSentenceSupersedesInverse => 'Sie ersetzt diese Aufgabe';

  @override
  String get linkSentenceSupersedesPrimary => 'Diese Aufgabe ersetzt sie';

  @override
  String linkSummaryBasic(Object target) {
    return 'Diese Aufgabe bezieht sich auf $target';
  }

  @override
  String linkSummaryBlocksInverse(Object target) {
    return 'Diese Aufgabe wird blockiert von $target';
  }

  @override
  String linkSummaryBlocksPrimary(Object target) {
    return 'Diese Aufgabe blockiert $target';
  }

  @override
  String linkSummaryDuplicatesInverse(Object target) {
    return 'Diese Aufgabe wird dupliziert von $target';
  }

  @override
  String linkSummaryDuplicatesPrimary(Object target) {
    return 'Diese Aufgabe dupliziert $target';
  }

  @override
  String linkSummaryFixesInverse(Object target) {
    return 'Diese Aufgabe wird durch $target behoben';
  }

  @override
  String linkSummaryFixesPrimary(Object target) {
    return 'Diese Aufgabe behebt $target';
  }

  @override
  String linkSummaryFollowsUpInverse(Object target) {
    return 'Diese Aufgabe hat die Folgeaufgabe $target';
  }

  @override
  String linkSummaryFollowsUpPrimary(Object target) {
    return 'Diese Aufgabe knüpft an $target an';
  }

  @override
  String get linkSummaryNewTaskBasic =>
      'Diese Aufgabe bezieht sich auf die neue Aufgabe';

  @override
  String get linkSummaryNewTaskBlocksInverse =>
      'Die neue Aufgabe blockiert diese Aufgabe';

  @override
  String get linkSummaryNewTaskBlocksPrimary =>
      'Diese Aufgabe blockiert die neue Aufgabe';

  @override
  String get linkSummaryNewTaskDuplicatesInverse =>
      'Die neue Aufgabe dupliziert diese Aufgabe';

  @override
  String get linkSummaryNewTaskDuplicatesPrimary =>
      'Diese Aufgabe dupliziert die neue Aufgabe';

  @override
  String get linkSummaryNewTaskFixesInverse =>
      'Die neue Aufgabe behebt diese Aufgabe';

  @override
  String get linkSummaryNewTaskFixesPrimary =>
      'Diese Aufgabe behebt die neue Aufgabe';

  @override
  String get linkSummaryNewTaskFollowsUpInverse =>
      'Die neue Aufgabe knüpft an diese Aufgabe an';

  @override
  String get linkSummaryNewTaskFollowsUpPrimary =>
      'Diese Aufgabe knüpft an die neue Aufgabe an';

  @override
  String get linkSummaryNewTaskSupersedesInverse =>
      'Die neue Aufgabe ersetzt diese Aufgabe';

  @override
  String get linkSummaryNewTaskSupersedesPrimary =>
      'Diese Aufgabe ersetzt die neue Aufgabe';

  @override
  String linkSummarySupersedesInverse(Object target) {
    return 'Diese Aufgabe wird durch $target ersetzt';
  }

  @override
  String linkSummarySupersedesPrimary(Object target) {
    return 'Diese Aufgabe ersetzt $target';
  }

  @override
  String listenEpisodeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Folgen',
      one: '1 Folge',
    );
    return '$_temp0';
  }

  @override
  String get listenOpenInSpotify => 'In Spotify öffnen';

  @override
  String listenPlayedFor(String duration) {
    return '$duration lang gehört';
  }

  @override
  String listenSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Songs',
      one: '1 Song',
    );
    return '$_temp0';
  }

  @override
  String get listPaneHideTooltip => 'Liste ausblenden';

  @override
  String get listPaneShowTooltip => 'Liste anzeigen';

  @override
  String get lockdownMenuActiveHeader => 'Beschränkt';

  @override
  String get lockdownMenuClear => 'Beschränkung aufheben';

  @override
  String get lockdownMenuHeader => 'Auf eine Kategorie beschränken';

  @override
  String get lockdownMenuNoCategories => 'Noch keine Kategorien';

  @override
  String get lockdownMenuSemanticsLabel => 'Beschränkungsmenü';

  @override
  String get logbookEmptyHint =>
      'Erstelle deinen ersten Eintrag, um mit dem Logbuch zu starten.';

  @override
  String get logbookEmptyTitle => 'Dein Logbuch ist leer';

  @override
  String get logbookNewEntriesHint => 'Neue Einträge erscheinen hier.';

  @override
  String get logbookNoMatchesHint =>
      'Passe deine Suche oder Filter an, um mehr zu sehen.';

  @override
  String get logbookNoMatchesTitle => 'Keine passenden Einträge';

  @override
  String get loggingDomainAgentRuntime => 'Agent-Runtime';

  @override
  String get loggingDomainAgentWorkflow => 'Agent-Workflow';

  @override
  String get loggingDomainAi => 'KI';

  @override
  String get loggingDomainCalendar => 'Kalender & Zeit';

  @override
  String get loggingDomainChat => 'Chat';

  @override
  String get loggingDomainDailyOs => 'Daily OS';

  @override
  String get loggingDomainDatabase => 'Datenbank';

  @override
  String get loggingDomainGeneral => 'Allgemein';

  @override
  String get loggingDomainHabits => 'Gewohnheiten';

  @override
  String get loggingDomainHealth => 'Gesundheit';

  @override
  String get loggingDomainLabels => 'Labels';

  @override
  String get loggingDomainLocation => 'Standort';

  @override
  String get loggingDomainNavigation => 'Navigation';

  @override
  String get loggingDomainNotifications => 'Benachrichtigungen';

  @override
  String get loggingDomainOnboarding => 'Onboarding & FTUE';

  @override
  String get loggingDomainPersistence => 'Persistenz';

  @override
  String get loggingDomainRatings => 'Bewertungen';

  @override
  String get loggingDomainScreenshots => 'Screenshots';

  @override
  String get loggingDomainSettings => 'Einstellungen';

  @override
  String get loggingDomainSpeech => 'Sprache & Audio';

  @override
  String get loggingDomainSync => 'Sync';

  @override
  String get loggingDomainTasks => 'Aufgaben & Checklisten';

  @override
  String get loggingDomainTheming => 'Themes';

  @override
  String get loggingDomainWhatsNew => 'Neuigkeiten';

  @override
  String get maintenanceCheckIntegrity => 'Datenbank-Integrität prüfen';

  @override
  String get maintenanceCheckIntegrityDescription =>
      'Prüfen, ob die Datenbankdateien intakt sind';

  @override
  String maintenanceCheckIntegrityFailed(String databases) {
    return 'Probleme gefunden in: $databases.';
  }

  @override
  String maintenanceCheckIntegrityOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Datenbanken sind intakt.',
      one: 'Die Datenbank ist intakt.',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfill => 'Tiefes Nachfüllen';

  @override
  String maintenanceDeepBackfillComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge für deine anderen Geräte aufgelistet',
      one: '1 Eintrag für deine anderen Geräte aufgelistet',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfillConfirm => 'Ja, starten';

  @override
  String get maintenanceDeepBackfillDescription =>
      'Alle Einträge mit deinen anderen Geräten abgleichen und Lücken schließen';

  @override
  String get maintenanceDeepBackfillMessage =>
      'Dabei wird eine Liste aller Einträge auf diesem Gerät, auch der gelöschten, an deine anderen Geräte gesendet. Jedes vergleicht sie mit den eigenen Einträgen, fordert an, was ihm fehlt, und schickt zurück, was diesem Gerät fehlt. Deine anderen Geräte müssen online sein, um zu antworten.';

  @override
  String maintenanceDeepBackfillProgress(int advertised, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total Einträgen',
      one: '1 Eintrag',
    );
    return '$advertised von $_temp0 aufgelistet';
  }

  @override
  String get maintenanceDeleteAgentDb => 'Agenten-Datenbank löschen';

  @override
  String get maintenanceDeleteAgentDbDescription =>
      'Agenten-Datenbank löschen und App neu starten';

  @override
  String get maintenanceDeleteDatabaseConfirm => 'Ja, Datenbank löschen';

  @override
  String maintenanceDeleteDatabaseQuestion(String databaseName) {
    return 'Bist du sicher, dass du die $databaseName-Datenbank löschen möchtest?';
  }

  @override
  String get maintenanceDeleteEditorDb => 'Entwürfe-Datenbank löschen';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Editor-Entwürfe-Datenbank löschen';

  @override
  String get maintenanceDeleteSyncDb => 'Synchronisierungsdatenbank löschen';

  @override
  String get maintenanceDeleteSyncDbDescription =>
      'Synchronisierungsdatenbank löschen';

  @override
  String get maintenanceGenerateEmbeddings => 'Embeddings generieren';

  @override
  String get maintenanceGenerateEmbeddingsCategories => 'Kategorien';

  @override
  String get maintenanceGenerateEmbeddingsConfirm => 'Ja, generieren';

  @override
  String get maintenanceGenerateEmbeddingsDescription =>
      'Embeddings für Einträge ausgewählter Kategorien generieren';

  @override
  String maintenanceGenerateEmbeddingsProgress(
    int processed,
    int total,
    int embedded,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$processed / $total Einträge ($embedded eingebettet)',
      one: '$processed / $total Eintrag ($embedded eingebettet)',
    );
    return '$_temp0';
  }

  @override
  String get maintenancePopulatePhaseAgentEntities =>
      'Agenten-Entitäten werden verarbeitet...';

  @override
  String get maintenancePopulatePhaseAgentLinks =>
      'Agenten-Verknüpfungen werden verarbeitet...';

  @override
  String get maintenancePopulatePhaseJournal =>
      'Journaleinträge werden verarbeitet...';

  @override
  String get maintenancePopulatePhaseLinks =>
      'Eintragsverknüpfungen werden verarbeitet...';

  @override
  String get maintenancePopulateSequenceLog => 'Sync-Sequenzprotokoll befüllen';

  @override
  String maintenancePopulateSequenceLogComplete(int count) {
    return '$count Einträge indexiert';
  }

  @override
  String get maintenancePopulateSequenceLogConfirm => 'Ja, befüllen';

  @override
  String get maintenancePopulateSequenceLogDescription =>
      'Bestehende Einträge für Nachfüllunterstützung indexieren';

  @override
  String get maintenancePopulateSequenceLogMessage =>
      'Dies scannt alle Journaleinträge und fügt sie dem Sync-Sequenzprotokoll hinzu. Dies ermöglicht Nachfüllantworten für Einträge, die vor dieser Funktion erstellt wurden.';

  @override
  String get maintenancePurgeDeleted => 'Gelöschte Elemente löschen';

  @override
  String get maintenancePurgeDeletedConfirm => 'Ja, alle löschen';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Alle gelöschten Einträge endgültig entfernen';

  @override
  String get maintenancePurgeDeletedMessage =>
      'Möchtest du wirklich alle gelöschten Einträge endgültig entfernen? Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get maintenancePurgeSentOutbox =>
      'Alte gesendete Outbox-Einträge löschen';

  @override
  String get maintenancePurgeSentOutboxConfirm => 'Ja, löschen';

  @override
  String get maintenancePurgeSentOutboxDescription =>
      'Gesendete Outbox-Zeilen, die älter als 7 Tage sind, löschen und Speicherplatz freigeben';

  @override
  String get maintenancePurgeSentOutboxQuestion =>
      'Gesendete Outbox-Einträge löschen, die älter als 7 Tage sind? Bereits gesendete Zeilen werden in Blöcken gelöscht und VACUUM gibt Speicherplatz frei. Ausstehende und fehlerhafte Einträge bleiben erhalten.';

  @override
  String get maintenanceRecreateFts5 => 'Volltextindex neu erstellen';

  @override
  String get maintenanceRecreateFts5Confirm => 'Ja, Index neu erstellen';

  @override
  String get maintenanceRecreateFts5Description =>
      'Volltextsuchindex neu erstellen';

  @override
  String get maintenanceRecreateFts5Message =>
      'Möchtest du den Volltextindex wirklich neu erstellen? Dies kann einige Zeit dauern.';

  @override
  String get maintenanceRepairScreenshotPaths =>
      'Screenshot-Speicher reparieren';

  @override
  String get maintenanceRepairScreenshotPathsDescription =>
      'Verschiebe Screenshots aus älteren Versionen in den richtigen Ordner, damit die KI-Bildanalyse sie lesen kann.';

  @override
  String maintenanceRepairScreenshotPathsResult(
    int repaired,
    int missing,
    int conflicts,
    int failed,
  ) {
    return 'Screenshot-Reparatur abgeschlossen: $repaired repariert, $missing fehlen, $conflicts Konflikte, $failed fehlgeschlagen.';
  }

  @override
  String get maintenanceRestoreMissingSleep =>
      'Fehlenden Schlaf wiederherstellen';

  @override
  String get maintenanceRestoreMissingSleepDescription =>
      'Ergänzt den Leichtschlaf vergangener Nächte, den eine ältere Version im Diagramm „Schlafend“ weggelassen hat.';

  @override
  String maintenanceRestoreMissingSleepResult(
    int created,
    int scanned,
    int failed,
  ) {
    return 'Schlaf wiederhergestellt: $created von $scanned geprüften ergänzt, $failed fehlgeschlagen.';
  }

  @override
  String get maintenanceReSync => 'Nachrichtenverlauf';

  @override
  String get maintenanceReSyncAgentEntities => 'Agenten-Entitäten';

  @override
  String get maintenanceReSyncAgentLinks => 'Agenten-Verknüpfungen';

  @override
  String get maintenanceReSyncCompleteDescription =>
      'Deine anderen Geräte erhalten sie, sobald die Synchronisierung aufgeholt hat.';

  @override
  String get maintenanceReSyncCompleteTitle => 'Nachrichten eingereiht';

  @override
  String get maintenanceReSyncCustom => 'Benutzerdefiniert';

  @override
  String get maintenanceReSyncDescription =>
      'Nachrichten für deine anderen Geräte einreihen';

  @override
  String get maintenanceReSyncEntityTypes => 'Entitätstypen';

  @override
  String get maintenanceReSyncEverything => 'Alles';

  @override
  String get maintenanceReSyncFailed =>
      'Nachrichten konnten nicht eingereiht werden. Versuch es erneut.';

  @override
  String get maintenanceReSyncInvalidRange =>
      'Der Start muss vor dem Ende liegen';

  @override
  String get maintenanceReSyncJournalEntities => 'Journal-Einträge';

  @override
  String get maintenanceReSyncLast30Days => 'Letzte 30 Tage';

  @override
  String maintenanceReSyncPartialDescription(int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other:
          '$failed Einträge sind fehlgeschlagen. Versuche nur diese Einträge erneut.',
      one: '1 Eintrag ist fehlgeschlagen. Versuche nur diesen Eintrag erneut.',
    );
    return '$_temp0';
  }

  @override
  String maintenanceReSyncPartialTitle(int succeeded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Einträge',
      one: 'Eintrag',
    );
    return '$succeeded von $total $_temp0 eingereiht';
  }

  @override
  String get maintenanceReSyncRetryFailed =>
      'Fehlgeschlagene Einträge erneut versuchen';

  @override
  String get maintenanceReSyncSelectAtLeastOne =>
      'Wähle mindestens einen Entitätstyp aus';

  @override
  String get maintenanceReSyncSending => 'Nachrichten werden vorbereitet';

  @override
  String get maintenanceReSyncStart => 'Starten';

  @override
  String get maintenanceSyncDefinitions =>
      'Messgrößen, Dashboards, Gewohnheiten, Kategorien, KI-Einstellungen synchronisieren';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Messgrößen, Dashboards, Gewohnheiten, Kategorien und KI-Einstellungen synchronisieren';

  @override
  String markdownRemoteImageBlocked(String host) {
    return 'Bild von $host nicht geladen';
  }

  @override
  String get matrixStatsConflicts => 'Konflikte';

  @override
  String get matrixStatsCopyDiagnostics => 'Diagnosen kopieren';

  @override
  String get matrixStatsCopyDiagnosticsTooltip =>
      'Synchronisierungsdiagnosen in die Zwischenablage kopieren';

  @override
  String get matrixStatsDbApplied => 'Datenbank angewendet';

  @override
  String get matrixStatsDbApply => 'Datenbankanwendung';

  @override
  String get matrixStatsDbIgnoredVectorClock =>
      'Von Datenbank ignoriert (VectorClock)';

  @override
  String get matrixStatsDbMissingBase => 'Fehlende Datenbankbasis';

  @override
  String matrixStatsDbMissingBaseValue(Object count) {
    return 'Fehlende Datenbankbasis: $count';
  }

  @override
  String get matrixStatsDiagnostics => 'Diagnose';

  @override
  String matrixStatsDroppedByType(Object type) {
    return 'Verworfen ($type)';
  }

  @override
  String get matrixStatsEntryLinkNoops => 'EntryLink-Nulloperationen';

  @override
  String get matrixStatsForceRescan => 'Erneut scannen erzwingen';

  @override
  String get matrixStatsForceRescanTooltip =>
      'Jetzt erneut scannen und nachholen';

  @override
  String get matrixStatsLastIgnored => 'Zuletzt ignoriert:';

  @override
  String get matrixStatsLegendTooltip =>
      'Legende:\n• dbApplied = geschriebene Datenbankzeilen\n• dbIgnoredByVectorClock = von der Datenbank ignorierte ältere oder identische eingehende Daten\n• conflictsCreated = protokollierte gleichzeitige Vector Clocks\n• dbMissingBase = übersprungen, während eine fehlende Abhängigkeit erwartet wird\n• dbEntryLinkNoop = Verknüpfung bereits vorhanden, nichts geschrieben\n• droppedByType.<type> = verworfene Nachrichten pro Typ nach Wiederholungen oder Ignorieren älterer Nachrichten\n• queueActive = eingehende Ereignisse, die noch angewendet werden müssen\n• signalConnectivity = Sync-Anstöße nach Wiederkehr der Verbindung';

  @override
  String get matrixStatsQueueActive => 'Warteschlange (aktiv)';

  @override
  String get matrixStatsRefresh => 'Aktualisieren';

  @override
  String get matrixStatsRefreshDiagnosticsTooltip => 'Diagnose aktualisieren';

  @override
  String get matrixStatsRetryNow => 'Jetzt wiederholen';

  @override
  String get matrixStatsRetryNowTooltip =>
      'Ausstehende Fehler jetzt erneut versuchen';

  @override
  String get matrixStatsSignals => 'Signale';

  @override
  String get matrixStatsSignalsConnectivity => 'Signale (Verbindung)';

  @override
  String get matrixStatsTopKpis => 'Wichtigste KPIs';

  @override
  String get measurableChoiceNotFound => 'Entfernte Auswahl';

  @override
  String get measurableDeleteConfirm => 'Ja, diese Messgröße löschen';

  @override
  String get measurableDeleteQuestion =>
      'Möchtest du diesen Messgrößen-Datentyp löschen?';

  @override
  String get measurableNotFound => 'Messgröße nicht gefunden';

  @override
  String get measurementChoicePrompt => 'Wähle eine';

  @override
  String measurementChoiceSelectSemantic(String title) {
    return '$title auswählen';
  }

  @override
  String get measurementCommentHint => 'Notiz hinzufügen (optional)';

  @override
  String get measurementCommentSemantic => 'Kommentar, optional';

  @override
  String measurementObservedAtChangeSemantic(String dateTime) {
    return 'Erfasst am $dateTime. Datum und Uhrzeit ändern.';
  }

  @override
  String get measurementQuickAddLabel => 'Schnell erfassen';

  @override
  String measurementQuickLogSemantic(String value) {
    return '$value sofort erfassen';
  }

  @override
  String get measurementSaveError =>
      'Die Messung konnte nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String get measurementSetObservedAtNowSemantic =>
      'Erfassungsdatum und -uhrzeit auf jetzt setzen';

  @override
  String get measurementTimeLabel => 'Uhrzeit';

  @override
  String measurementValueSemantic(String measurable) {
    return 'Wert für $measurable';
  }

  @override
  String get mediaShowInFileExplorerAction => 'Im Datei-Explorer anzeigen';

  @override
  String get mediaShowInFilesAction => 'In Dateien anzeigen';

  @override
  String get mediaShowInFinderAction => 'Im Finder anzeigen';

  @override
  String get medicationChoose => 'In Apple Health auswählen';

  @override
  String get medicationDose => 'Übliche Tagesdosis';

  @override
  String get medicationFailed =>
      'Die Medikamente konnten nicht gelesen werden. Bitte versuch es noch einmal.';

  @override
  String get medicationHelp =>
      'Wähle die Medikamente für diese Gewohnheit und stell deine übliche Dosis ein. Sie wird abgehakt, sobald an dem Tag alle genommen wurden.';

  @override
  String get medicationNone =>
      'Lotti sieht noch keine Medikamente. Wähle in Apple Health aus, welche es lesen darf.';

  @override
  String get medicationTitle => 'Medikamente aus Apple Health';

  @override
  String get modalityAudioDescription => 'Audio-Verarbeitungsfähigkeiten';

  @override
  String get modalityAudioName => 'Audio';

  @override
  String get modalityImageDescription => 'Bild-Verarbeitungsfähigkeiten';

  @override
  String get modalityImageName => 'Bild';

  @override
  String get modalityTextDescription => 'Textbasierte Inhalte und Verarbeitung';

  @override
  String get modalityTextName => 'Text';

  @override
  String get modelAddPageTitle => 'Modell hinzufügen';

  @override
  String get modelChoiceAnswerer => 'Wer antwortet?';

  @override
  String modelChoiceAnswers(String model) {
    return '$model antwortet';
  }

  @override
  String get modelChoiceInTheCloud => 'In der Cloud';

  @override
  String get modelChoiceOnThisDevice => 'Auf diesem Gerät';

  @override
  String get modelChoiceRunsHere => 'läuft auf diesem Gerät';

  @override
  String modelChoiceSentTo(String provider) {
    return 'geht an $provider';
  }

  @override
  String get modelChoiceUsual => 'dein übliches Modell';

  @override
  String get modelChoiceWriter => 'Wer schreibt es?';

  @override
  String get modelEditBackTooltip => 'Zurück';

  @override
  String get modelEditDescriptionHint => 'Beschreibe dieses Modell';

  @override
  String get modelEditDescriptionLabel => 'Beschreibung';

  @override
  String get modelEditDisplayNameHint =>
      'Ein einprägsamer Name für dieses Modell';

  @override
  String get modelEditDisplayNameLabel => 'Anzeigename';

  @override
  String get modelEditFunctionCallingDescription =>
      'Dieses Modell unterstützt Function- und Tool-Calling.';

  @override
  String get modelEditFunctionCallingLabel => 'Function Calling';

  @override
  String get modelEditGeminiThinkingModeLabel => 'Gemini-Denkmodus';

  @override
  String get modelEditInputModalitiesHint => 'Eingabetypen auswählen';

  @override
  String get modelEditInputModalitiesLabel => 'Eingabemodalitäten';

  @override
  String get modelEditLoadError =>
      'Modellkonfiguration konnte nicht geladen werden';

  @override
  String get modelEditMaxTokensHint => 'Optional — leer lassen für unbegrenzt';

  @override
  String get modelEditMaxTokensLabel => 'Maximale Completion-Tokens';

  @override
  String get modelEditModalityNoneSelected => 'Nichts ausgewählt';

  @override
  String get modelEditOutputModalitiesHint => 'Ausgabetypen auswählen';

  @override
  String get modelEditOutputModalitiesLabel => 'Ausgabemodalitäten';

  @override
  String get modelEditPageTitle => 'Modell bearbeiten';

  @override
  String get modelEditProviderHint => 'Anbieter auswählen';

  @override
  String get modelEditProviderLabel => 'Anbieter';

  @override
  String get modelEditProviderModelIdHint => 'z. B. gpt-4-turbo';

  @override
  String get modelEditProviderModelIdLabel => 'Anbieter-Modell-ID';

  @override
  String get modelEditReasoningDescription =>
      'Dieses Modell kann vor dem Antworten nachdenken. Bei unterstützten Modellen stellst du im Profil ein, wie viel.';

  @override
  String get modelEditReasoningLabel => 'Kann nachdenken';

  @override
  String get modelEditSectionCapabilities => 'Fähigkeiten';

  @override
  String get modelEditSectionIdentity => 'Identität';

  @override
  String modelManagementSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'e',
      one: '',
    );
    return '$count Modell$_temp0 ausgewählt';
  }

  @override
  String get momentAnswerHint => 'Lass dir Zeit';

  @override
  String get momentAnswerLabel => 'Deine Antwort';

  @override
  String get momentAnswerNotSaved => 'Deine Antwort ist nicht gespeichert.';

  @override
  String get momentAnswerSave => 'Eintrag speichern';

  @override
  String momentMissingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen konnten nicht hinzugefügt werden',
      one: '1 Person konnte nicht hinzugefügt werden',
    );
    return '$_temp0';
  }

  @override
  String momentMissingPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos oder Videos konnten nicht hinzugefügt werden',
      one: '1 Foto oder Video konnte nicht hinzugefügt werden',
    );
    return '$_temp0';
  }

  @override
  String momentNoteMood(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'veryUnpleasant': 'sehr unangenehm',
        'unpleasant': 'unangenehm',
        'slightlyUnpleasant': 'etwas unangenehm',
        'slightlyPleasant': 'etwas angenehm',
        'pleasant': 'angenehm',
        'veryPleasant': 'sehr angenehm',
        'other': 'neutral',
      },
    );
    return 'Stimmung: $_temp0';
  }

  @override
  String momentNotePlace(String places) {
    return 'Ort: $places';
  }

  @override
  String get momentNotesLabel => 'Möchtest du etwas ergänzen?';

  @override
  String momentNoteSteps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Schritte',
      one: '1 Schritt',
    );
    return '$_temp0';
  }

  @override
  String momentNoteWith(String names) {
    return 'Mit: $names';
  }

  @override
  String get momentNoteWorkout => 'Training';

  @override
  String get momentNotSaved => 'Der Entwurf ist nicht gespeichert.';

  @override
  String momentPhotoRemove(int number) {
    return 'Foto $number weglassen';
  }

  @override
  String get momentPick => 'Moment auswählen';

  @override
  String get momentPickFailed => 'Die Vorschläge konnten nicht geöffnet werden';

  @override
  String get momentPickHint =>
      'Aus Apples Journal-Vorschlägen. Lotti sieht nur, was du auswählst.';

  @override
  String get momentPicturesTitle => 'Fotos und Videos';

  @override
  String get momentPlaceOnMap => 'Ein Ort auf der Karte';

  @override
  String get momentPlaceRemove => 'Ort weglassen';

  @override
  String get momentQuestionTitle => 'Eine Frage an dich';

  @override
  String get momentReopen => 'Wieder öffnen';

  @override
  String momentSaving(int number, int total) {
    return '$number von $total wird hinzugefügt';
  }

  @override
  String momentVideoRemove(int number) {
    return 'Video $number weglassen';
  }

  @override
  String get momentWhoIsComing => 'Wer kommt mit?';

  @override
  String get multiSelectAddButton => 'Hinzufügen';

  @override
  String multiSelectAddButtonWithCount(int count) {
    return 'Hinzufügen ($count)';
  }

  @override
  String get multiSelectNoItemsFound => 'Keine Einträge gefunden';

  @override
  String get navSidebarCloseLabel => 'Navigation schließen';

  @override
  String get navSidebarManualBrowserHint => 'Wird in deinem Browser geöffnet';

  @override
  String get navSidebarManualLabel => 'Handbuch';

  @override
  String get navSidebarOpenLabel => 'Navigation öffnen';

  @override
  String get navSidebarRecentsClear => 'Löschen';

  @override
  String get navSidebarRecentsClearSemantics => 'Letzte Suchen löschen';

  @override
  String navSidebarRecentSearchSemantics(String destination, String query) {
    return 'In $destination nach $query suchen';
  }

  @override
  String get navSidebarRecentsTitle => 'Zuletzt';

  @override
  String get navTabTitleCalendar => 'DailyOS';

  @override
  String get navTabTitleEvents => 'Ereignisse';

  @override
  String get navTabTitleGoals => 'Ziele';

  @override
  String get navTabTitleHabits => 'Gewohnheiten';

  @override
  String get navTabTitleInsights => 'Einblicke';

  @override
  String get navTabTitleJournal => 'Logbuch';

  @override
  String get navTabTitlePeople => 'Menschen';

  @override
  String get navTabTitleProjects => 'Projekte';

  @override
  String get navTabTitleSettings => 'Einstellungen';

  @override
  String get navTabTitleTasks => 'Aufgaben';

  @override
  String get nestedAiResponsesLoadFailed =>
      'Die KI-Ergebnisse zu diesem Eintrag wurden nicht geladen.';

  @override
  String get noDefaultLanguage => 'Keine Standardsprache';

  @override
  String get noTasksFound => 'Keine Aufgaben gefunden';

  @override
  String get noTasksToLink => 'Keine Aufgaben zum Verknüpfen verfügbar';

  @override
  String get notificationBellEmptySemantics =>
      'Mitteilungen, keine ungelesenen Mitteilungen';

  @override
  String get notificationBellTooltip => 'Mitteilungen';

  @override
  String notificationBellUnseenSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mitteilungen',
      one: 'Mitteilung',
    );
    return 'Mitteilungen, $count ungelesene $_temp0';
  }

  @override
  String get notificationBellVoiceNotesSemantics =>
      'Benachrichtigungen, Sprachnotizen warten';

  @override
  String get notificationChannelRemindersDescription =>
      'Check-in-Erinnerungen, Gewohnheits-Erinnerungen und Hinweise von Lotti.';

  @override
  String get notificationChannelRemindersName => 'Erinnerungen';

  @override
  String get notificationInboxDismiss => 'Mitteilung verwerfen';

  @override
  String get notificationInboxEmpty => 'Du bist auf dem neuesten Stand.';

  @override
  String get notificationInboxError =>
      'Mitteilungen konnten nicht geladen werden.';

  @override
  String get notificationInboxTitle => 'Mitteilungen';

  @override
  String get notificationSuggestionAttentionBodyFallback =>
      'Öffne die Aufgabe zur Prüfung.';

  @override
  String notificationSuggestionAttentionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vorschläge brauchen deine Aufmerksamkeit',
      one: '1 Vorschlag braucht deine Aufmerksamkeit',
    );
    return '$_temp0';
  }

  @override
  String get nudgeBannerDismissForDay => 'Für heute ausblenden';

  @override
  String nudgeBannerDockPageLabel(int index, int count) {
    return 'Banner $index von $count anzeigen';
  }

  @override
  String get nudgeBannerRateLabel => 'Bewerten';

  @override
  String get nudgeBannerRateTooltip => 'Dieses Banner bewerten';

  @override
  String get nudgeBannerRatingSkip => 'Überspringen';

  @override
  String get nudgeBannerRatingTitle => 'Wie fandest du dieses Banner?';

  @override
  String get nudgeBannerSnoozeEightHours => '8 Stunden';

  @override
  String get nudgeBannerSnoozeLabel => 'Pausieren';

  @override
  String get nudgeBannerSnoozeOneHour => '1 Stunde';

  @override
  String get nudgeBannerSnoozePrompt => 'Wann soll es wieder erscheinen?';

  @override
  String get nudgeBannerSnoozeSixHours => '6 Stunden';

  @override
  String get nudgeBannerSnoozeThreeHours => '3 Stunden';

  @override
  String get nudgeBannerSnoozeTitle => 'Banner pausieren';

  @override
  String get onboardingApiKeyConnecting => 'Verbinde…';

  @override
  String get onboardingApiKeyEnterKeyHint =>
      'Gib einen gültigen Schlüssel ein, um fortzufahren.';

  @override
  String get onboardingApiKeyError =>
      'Verbindung fehlgeschlagen. Prüfe deinen Schlüssel und versuch es erneut.';

  @override
  String get onboardingApiKeyField => 'API-Schlüssel';

  @override
  String get onboardingApiKeyGetKeyAt => 'Schlüssel erhältst du bei';

  @override
  String get onboardingApiKeyHide => 'Schlüssel verbergen';

  @override
  String get onboardingApiKeyInvalid =>
      'Dieser Schlüssel wurde abgelehnt. Prüf ihn und füg ihn noch mal ein.';

  @override
  String get onboardingApiKeyLocalNote =>
      'Läuft auf deinem Gerät – kein Schlüssel nötig.';

  @override
  String get onboardingApiKeyLocalTitle => 'Ich suche es auf deinem Gerät.';

  @override
  String get onboardingApiKeyNoKeyHelp =>
      'Neu hier? Anmelden, API-Schlüssel erstellen, einfügen – kostenlos zum Starten.';

  @override
  String get onboardingApiKeyProviderCaption => 'Dein Anbieter';

  @override
  String get onboardingApiKeyReveal => 'Schlüssel anzeigen';

  @override
  String get onboardingApiKeyTitle => 'Füge deinen API-Schlüssel ein';

  @override
  String onboardingApiKeyUnreachable(String providerName) {
    return '$providerName ist nicht erreichbar. Prüf den Schlüssel oder deine Verbindung und versuch es noch mal.';
  }

  @override
  String get onboardingApiKeyVerifiedText =>
      'Mach weiter, und ich richte alles für dich ein.';

  @override
  String get onboardingApiKeyVerifiedTitle => 'Das klappt';

  @override
  String get onboardingApiKeyVerifying => 'Wird geprüft…';

  @override
  String get onboardingCaptureThinking =>
      'Ich verwandle deine Worte in eine Aufgabe…';

  @override
  String get onboardingCategoryAddOwn => 'Eigene hinzufügen';

  @override
  String get onboardingCategoryContinue => 'Weiter';

  @override
  String get onboardingCategoryExplanation =>
      'Jeder Lebensbereich bekommt seinen eigenen Raum.';

  @override
  String get onboardingCategoryFamily => 'Familie';

  @override
  String get onboardingCategoryFitness => 'Fitness';

  @override
  String get onboardingCategoryFriends => 'Freunde';

  @override
  String get onboardingCategoryPickOne =>
      'Wähle mindestens einen Bereich, um weiterzumachen.';

  @override
  String get onboardingCategoryResolution => 'Einen Vorsatz fassen';

  @override
  String get onboardingCategoryTitle => 'Wo soll deine KI arbeiten?';

  @override
  String get onboardingCategoryWhy => 'Warum Bereiche?';

  @override
  String onboardingCategoryWhyDetail(String provider) {
    return 'Jeder Bereich kann seine eigene KI nutzen. $provider betreibt die hier gewählten Bereiche — später kannst du verschiedenen Bereichen verschiedene KIs geben.';
  }

  @override
  String get onboardingCategoryWork => 'Arbeit';

  @override
  String get onboardingCompanionGreeting => 'Hallo, ich bin Lotti.';

  @override
  String get onboardingCompanionOneKey =>
      'Erzähl mir, was dich beschäftigt, und ich mache einen Plan daraus. Ich brauche nur einen Schlüssel.';

  @override
  String onboardingConnectContinueWith(String provider) {
    return 'Weiter mit $provider';
  }

  @override
  String get onboardingConnectGeminiName => 'Gemini';

  @override
  String get onboardingConnectGeminiTagline => 'USA';

  @override
  String get onboardingConnectGuide =>
      'Ich würde Mistral nehmen: Mit diesem einen Schlüssel kann ich denken, aufschreiben, was du sagst, und dir vorlesen.';

  @override
  String get onboardingConnectHideOtherProviders =>
      'Andere Anbieter ausblenden';

  @override
  String get onboardingConnectKeyNote =>
      'Ein Schlüssel ist eine Art Passwort für einen KI-Dienst.';

  @override
  String get onboardingConnectMistralName => 'Mistral';

  @override
  String get onboardingConnectMistralPitch =>
      'Ein Schlüssel für Denken, Transkription und Stimme · in der EU gehostet';

  @override
  String get onboardingConnectMistralTagline => 'Europäische Union';

  @override
  String get onboardingConnectNotSure =>
      'Mistral ist die empfohlene Voreinstellung.';

  @override
  String get onboardingConnectOllamaName => 'Ollama';

  @override
  String get onboardingConnectOneKeyTitle => 'Ein Schlüssel genügt';

  @override
  String get onboardingConnectOpenAiName => 'OpenAI';

  @override
  String get onboardingConnectOtherProviders => 'Andere Anbieter';

  @override
  String get onboardingConnectQwenName => 'Qwen';

  @override
  String get onboardingConnectQwenTagline => 'China';

  @override
  String get onboardingConnectRecommended => 'Empfohlen';

  @override
  String get onboardingConnectTinyAsrTagline =>
      'Auf diesem Gerät · Sprache zu Text';

  @override
  String get onboardingFirstTaskCreatedTitle =>
      'Deine erste Aufgabe ist fertig';

  @override
  String get onboardingFirstTaskTitle => 'Erstelle deine erste Aufgabe';

  @override
  String get onboardingFirstWordsQuiet =>
      'Wir sind verbunden, und ich bin bereit zu helfen.';

  @override
  String get onboardingFirstWordsVoiced =>
      'So, jetzt kannst du mich auch hören!';

  @override
  String get onboardingMetricsActiveDays => 'Aktive Tage';

  @override
  String get onboardingMetricsActiveDaysInFirstSeven =>
      'Aktive Tage in den ersten 7 Tagen';

  @override
  String get onboardingMetricsBaselineCohort => 'Baseline-Kohorte (vor FTUE)';

  @override
  String get onboardingMetricsInstallFirstSeenUtc =>
      'Installation erstmals erfasst (UTC)';

  @override
  String get onboardingMetricsNo => 'nein';

  @override
  String get onboardingMetricsReachedRealAha =>
      'Den echten Aha-Moment erreicht';

  @override
  String get onboardingMetricsYes => 'ja';

  @override
  String get onboardingSpeechModelLanguage => 'Sprache, die du sprichst';

  @override
  String get onboardingSpeechModelText =>
      'Mit TinyASR schreibe ich auf, was du sagst, auf diesem Gerät und in einer Sprache. Für alles andere, was ich mit KI mache, füge später in den Einstellungen einen weiteren Anbieter hinzu.';

  @override
  String get onboardingSpeechModelTitle =>
      'Kein Schlüssel nötig, nur ein Download.';

  @override
  String onboardingStageProgress(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get onboardingTaskGuideCreatedText =>
      'So funktioniert jede Aufgabe. Alles daran kannst du bearbeiten.';

  @override
  String get onboardingTaskGuideDismiss => 'Verstanden';

  @override
  String get onboardingTaskGuideInviteText =>
      'Tippe unten auf das Mikrofon und sag, was zu tun ist. Ich mache aus deinen Worten einen Titel und Schritte.';

  @override
  String get onboardingTaskGuideInviteTitle =>
      'Lass uns deine erste Aufgabe erstellen';

  @override
  String get onboardingTaskGuideListeningText =>
      'Sag, was zu tun ist, und beende dann die Aufnahme.';

  @override
  String get onboardingTaskGuideListeningTitle => 'Ich höre zu';

  @override
  String get onboardingTaskGuideThinkingText =>
      'Der Titel und meine Vorschläge erscheinen gleich hier. Du kannst auch selbst einen Titel eintippen.';

  @override
  String get onboardingWelcomeConnectButton => 'KI-Gehirn wählen';

  @override
  String get onboardingWelcomeMessage =>
      'Verbinde dein KI-Gehirn, sprich einen Gedanken aus und sieh zu, wie er zur strukturierten Aufgabe wird.';

  @override
  String get onboardingWelcomeOneKeyButton => 'Mit einem Schlüssel loslegen';

  @override
  String get onboardingWelcomeSettingsNote =>
      'Das alles kannst du später in den Einstellungen ändern.';

  @override
  String get onboardingWelcomeSkipButton => 'Erst umsehen';

  @override
  String get onboardingWelcomeStepAreas => 'Deine Bereiche wählen';

  @override
  String get onboardingWelcomeStepAreasDetail =>
      'Jeder Teil deines Lebens bekommt seinen eigenen Raum';

  @override
  String get onboardingWelcomeStepKey => 'Einen Schlüssel verbinden';

  @override
  String get onboardingWelcomeStepKeyDetail =>
      'Damit ich denken, zuhören und vorlesen kann';

  @override
  String get onboardingWelcomeStepsCaption => 'Drei Dinge, dann bist du drin';

  @override
  String get onboardingWelcomeStepTaskDetail =>
      'Sag eine Sache und sieh zu, wie daraus eine Aufgabe wird';

  @override
  String get onboardingWelcomeTitle => 'Sprich. Lotti macht einen Plan daraus.';

  @override
  String get optionalCategoryLabel => 'Kategorie (optional)';

  @override
  String get outboxActionRemove => 'Entfernen';

  @override
  String get outboxActionRetry => 'Erneut versuchen';

  @override
  String get outboxFailedReassurance =>
      'Weiterhin auf diesem Gerät gespeichert – wird synchronisiert, sobald das Problem behoben ist.';

  @override
  String get outboxFilterFailed => 'Fehlgeschlagen';

  @override
  String get outboxFilterWaiting => 'Wartet';

  @override
  String get outboxMonitorAttachmentLabel => 'Anhang';

  @override
  String get outboxMonitorDelete => 'Löschen';

  @override
  String get outboxMonitorDeleteConfirmLabel => 'Löschen';

  @override
  String get outboxMonitorDeleteConfirmMessage =>
      'Möchtest du dieses Sync-Element wirklich löschen? Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get outboxMonitorDeleteFailed =>
      'Löschen fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get outboxMonitorDeleteSuccess => 'Element gelöscht';

  @override
  String get outboxMonitorEmptyDescription =>
      'In dieser Ansicht befinden sich keine Sync-Elemente.';

  @override
  String get outboxMonitorEmptyTitle => 'Postausgang ist leer';

  @override
  String get outboxMonitorFetchFailed =>
      'Der Postausgang konnte nicht geladen werden. Zieh zum Aktualisieren und versuch es erneut.';

  @override
  String get outboxMonitorLabelError => 'Fehler';

  @override
  String get outboxMonitorLabelPending => 'ausstehend';

  @override
  String get outboxMonitorLabelSent => 'gesendet';

  @override
  String get outboxMonitorLabelSuccess => 'Erfolgreich';

  @override
  String get outboxMonitorNoAttachment => 'kein Anhang';

  @override
  String get outboxMonitorPayloadSizeLabel => 'Größe';

  @override
  String get outboxMonitorRetries => 'Wiederholungen';

  @override
  String get outboxMonitorRetriesLabel => 'Wiederholungen';

  @override
  String get outboxMonitorRetry => 'wiederholen';

  @override
  String get outboxMonitorRetryConfirmLabel => 'Jetzt wiederholen';

  @override
  String get outboxMonitorRetryConfirmMessage =>
      'Dieses Sync-Element jetzt erneut versuchen?';

  @override
  String get outboxMonitorRetryFailed =>
      'Wiederholung fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get outboxMonitorRetryQueued => 'Wiederholung geplant';

  @override
  String get outboxMonitorSubjectLabel => 'Betreff';

  @override
  String get outboxMonitorVolumeChartTitle => 'Tägliches Sync-Volumen';

  @override
  String get outboxRemoveConfirmMessage =>
      'Diese Änderung wurde noch nicht synchronisiert. Wenn du sie hier entfernst, erreicht sie deine anderen Geräte nicht. Auf diesem Gerät bleibt sie erhalten.';

  @override
  String get outboxRemoveConfirmTitle => 'Aus der Warteschlange entfernen?';

  @override
  String get outboxRetryAll => 'Alle erneut senden';

  @override
  String get outboxShowDetails => 'Technische Details anzeigen';

  @override
  String get outboxStatusFailed => 'Senden fehlgeschlagen';

  @override
  String get outboxStatusSending => 'Wird gesendet';

  @override
  String get outboxStatusSent => 'Gesendet';

  @override
  String get outboxStatusWaiting => 'Wartet auf Senden';

  @override
  String outboxSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente konnten nicht gesendet werden',
      one: '1 Element konnte nicht gesendet werden',
    );
    return '$_temp0';
  }

  @override
  String outboxSummaryOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente werden gesendet, sobald du wieder verbunden bist',
      one: '1 Element wird gesendet, sobald du wieder verbunden bist',
    );
    return '$_temp0';
  }

  @override
  String outboxSummarySending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente werden gesendet…',
      one: '1 Element wird gesendet…',
    );
    return '$_temp0';
  }

  @override
  String get outboxSummarySynced => 'Alles synchronisiert';

  @override
  String outboxSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente warten auf Senden',
      one: '1 Element wartet auf Senden',
    );
    return '$_temp0';
  }

  @override
  String outboxTriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal versucht',
      one: '1-mal versucht',
    );
    return '$_temp0';
  }

  @override
  String get panasCompletionText => 'Danke, dass du PANAS ausgefüllt hast!';

  @override
  String get panasCompletionTitle => 'Fertig';

  @override
  String get panasEmotionActive => 'Aktiv';

  @override
  String get panasEmotionAfraid => 'Verängstigt';

  @override
  String get panasEmotionAlert => 'Wachsam';

  @override
  String get panasEmotionAshamed => 'Beschämt';

  @override
  String get panasEmotionAttentive => 'Aufmerksam';

  @override
  String get panasEmotionDetermined => 'Entschlossen';

  @override
  String get panasEmotionDistressed => 'Bedrückt';

  @override
  String get panasEmotionEnthusiastic => 'Enthusiastisch';

  @override
  String get panasEmotionExcited => 'Aufgeregt';

  @override
  String get panasEmotionGuilty => 'Schuldig';

  @override
  String get panasEmotionHostile => 'Feindselig';

  @override
  String get panasEmotionInspired => 'Inspiriert';

  @override
  String get panasEmotionInterested => 'Interessiert';

  @override
  String get panasEmotionIrritable => 'Reizbar';

  @override
  String get panasEmotionJittery => 'Zittrig';

  @override
  String get panasEmotionNervous => 'Nervös';

  @override
  String get panasEmotionProud => 'Stolz';

  @override
  String get panasEmotionScared => 'Ängstlich';

  @override
  String get panasEmotionStrong => 'Stark';

  @override
  String get panasEmotionUpset => 'Verärgert';

  @override
  String get panasInstructionFootnote =>
      'Watson, D., Clark, L. A., & Tellegen, A. (1988). Development and validation of brief measures of positive and negative affect: The PANAS scales. Journal of Personality and Social Psychology, 54(6), 1063–1070.';

  @override
  String get panasInstructionText =>
      'Gib an, wie stark du dich genau jetzt, in diesem Moment, so fühlst.\n\n1—Gar nicht oder nur sehr wenig,\n2—Ein wenig,\n3—Mäßig,\n4—Ziemlich,\n5—Extrem';

  @override
  String get panasInstructionTitle =>
      'Skala für positive und negative Affekte (PANAS; Watson et al., 1988)';

  @override
  String get panasScaleALittle => 'Ein wenig';

  @override
  String get panasScaleExtremely => 'Extrem';

  @override
  String get panasScaleModerately => 'Mäßig';

  @override
  String get panasScaleQuiteABit => 'Ziemlich';

  @override
  String get panasScaleVerySlightlyOrNotAtAll =>
      'Gar nicht oder nur sehr wenig';

  @override
  String get privateLabel => 'Privat';

  @override
  String get privateSwitchDescription =>
      'Nur sichtbar, wenn private Einträge angezeigt werden';

  @override
  String get projectActionAddTask => 'Aufgabe hinzufügen';

  @override
  String get projectActionArchive => 'Archivieren';

  @override
  String get projectActionDelete => 'Löschen';

  @override
  String get projectActionEdit => 'Projekt bearbeiten';

  @override
  String get projectAgentNotProvisioned =>
      'Für dieses Projekt wurde noch kein Projekt-Agent eingerichtet.';

  @override
  String get projectAgentSectionTitle => 'Agent';

  @override
  String get projectArchiveSuccess => 'Projekt archiviert';

  @override
  String get projectBriefBlockedLabel => 'Blockiert:';

  @override
  String projectBriefBlockedMore(int count) {
    return '+$count weitere';
  }

  @override
  String projectCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Projekte',
      one: '$count Projekt',
    );
    return '$_temp0';
  }

  @override
  String get projectCreateButton => 'Neues Projekt';

  @override
  String get projectCreateTitle => 'Projekt erstellen';

  @override
  String get projectDeleteConfirmBody =>
      'Das Projekt wird entfernt. Seine Aufgaben bleiben in deinem Journal.';

  @override
  String get projectDeleteConfirmTitle => 'Dieses Projekt löschen?';

  @override
  String get projectDeleteFailed =>
      'Das Projekt konnte nicht gelöscht werden. Versuch es erneut.';

  @override
  String get projectDeleteSuccess => 'Projekt gelöscht';

  @override
  String get projectDetailTitle => 'Projektdetails';

  @override
  String get projectErrorCreateFailed => 'Fehler beim Erstellen des Projekts.';

  @override
  String get projectErrorLoadFailed =>
      'Projektdaten konnten nicht geladen werden.';

  @override
  String get projectErrorLoadProjects => 'Fehler beim Laden der Projekte';

  @override
  String get projectErrorUpdateFailed =>
      'Projekt konnte nicht aktualisiert werden. Bitte versuche es erneut.';

  @override
  String get projectFilterLabel => 'Projekt';

  @override
  String get projectHealthBandAtRisk => 'Riskant';

  @override
  String get projectHealthBandBlocked => 'Blockiert';

  @override
  String get projectHealthBandOnTrack => 'Im Plan';

  @override
  String get projectHealthBandSurviving => 'Über Wasser';

  @override
  String get projectHealthBandWatch => 'Beobachten';

  @override
  String projectHealthConfidence(int confidence) {
    return '$confidence % Sicherheit';
  }

  @override
  String get projectHealthEmptyBody =>
      'Starte den Projektagenten, um aus den neuesten Projekt- und Aufgabenaktivitäten eine Einschätzung zu erstellen.';

  @override
  String get projectHealthEmptyTitle => 'Noch keine Zustandsbewertung';

  @override
  String get projectHealthRunNow => 'Bericht erstellen';

  @override
  String get projectHealthSectionTitle => 'Projektgesundheit';

  @override
  String projectHealthSummary(int projectCount, int taskCount) {
    String _temp0 = intl.Intl.pluralLogic(
      projectCount,
      locale: localeName,
      other: '$projectCount Projekte',
      one: '$projectCount Projekt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      taskCount,
      locale: localeName,
      other: '$taskCount Aufgaben',
      one: '$taskCount Aufgabe',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get projectHealthTitle => 'Projekte';

  @override
  String projectLinkedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verknüpfte Aufgaben',
      one: '$count verknüpfte Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get projectManageTooltip => 'Projekte verwalten';

  @override
  String get projectNeedsYourOkTitle => 'Braucht dein OK';

  @override
  String get projectNextStepAdded => 'Hinzugefügt';

  @override
  String get projectNextStepCreateFailed =>
      'Die Aufgabe konnte nicht erstellt werden. Aktualisiere jetzt, um die aktuelle Liste zu laden, oder versuche es erneut.';

  @override
  String get projectNextStepCreating => 'Aufgabe wird erstellt…';

  @override
  String get projectNextStepDismiss => 'Übergehen';

  @override
  String get projectNextStepDismissed => 'Übergangen';

  @override
  String get projectNextStepDone => 'Erledigt';

  @override
  String get projectNextStepOpenTask => 'Aufgabe öffnen';

  @override
  String get projectNextStepRetry => 'Erneut versuchen';

  @override
  String get projectNextStepsAddAll => 'Alle als Aufgaben hinzufügen';

  @override
  String projectNextStepsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Tagen',
      one: 'vor 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Std.',
      one: 'vor 1 Std.',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsAgoJustNow => 'gerade eben';

  @override
  String projectNextStepsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vor $count Min.',
      one: 'vor 1 Min.',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hinzugefügt',
      one: '1 hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDismissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count übergangen',
      one: '1 übergangen',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erledigt',
      one: '1 erledigt',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsDismissAll => 'Alle übergehen';

  @override
  String get projectNextStepsEmpty => 'Keine offenen Vorschläge.';

  @override
  String get projectNextStepsHideHistory => 'Verlauf ausblenden';

  @override
  String projectNextStepsLastLooked(String ago) {
    return 'Zuletzt geprüft $ago.';
  }

  @override
  String projectNextStepsLastRun(String summary, String ago) {
    return 'Letzter Lauf: $summary · $ago';
  }

  @override
  String get projectNextStepsShowHistory => 'Verlauf anzeigen';

  @override
  String projectNextStepsShowMore(int count) {
    return '$count weitere anzeigen';
  }

  @override
  String get projectNextStepsSwipeHint =>
      'Wische einen Schritt nach rechts, um ihn hinzuzufügen, nach links, um ihn zu übergehen.';

  @override
  String get projectNoProjects => 'Noch keine Projekte';

  @override
  String get projectNotFound => 'Projekt nicht gefunden';

  @override
  String projectPickerCreateLabel(String title) {
    return 'Projekt „$title“ erstellen';
  }

  @override
  String get projectPickerLabel => 'Projekt';

  @override
  String projectPickerOpenProject(String project) {
    return '$project öffnen';
  }

  @override
  String get projectPickerUnassigned => 'Kein Projekt';

  @override
  String get projectPickerUpdateFailed =>
      'Das Projekt der Aufgabe konnte nicht geändert werden. Prüfe Kategorie und Datenschutz und versuche es erneut.';

  @override
  String get projectProposalApply => 'Übernehmen';

  @override
  String get projectProposalKeep => 'Beibehalten';

  @override
  String get projectProposedTaskSubtitle =>
      'Aufgabe, die der Agent anlegen möchte';

  @override
  String get projectProposedTaskTag => 'Vorgeschlagen';

  @override
  String get projectRecommendationsTitle => 'Als Nächstes';

  @override
  String get projectRecommendationUpdateError =>
      'Die Empfehlung konnte nicht aktualisiert werden. Bitte versuche es erneut.';

  @override
  String get projectsClearFilters => 'Filter löschen';

  @override
  String get projectsEmptyBody =>
      'Erstelle ein Projekt, um zusammengehörige Aufgaben, Fortschritt und Agenten-Einblicke zu bündeln.';

  @override
  String get projectsEmptyCurrentBody =>
      'Abgeschlossene und archivierte Projekte sind ausgeblendet. Wechsle zu Alle, um sie wiederzusehen.';

  @override
  String get projectsEmptyCurrentTitle => 'Keine aktuellen Projekte';

  @override
  String get projectsEmptyFilteredBody =>
      'Passe Suche oder Filter an, um passende Projekte wieder anzuzeigen.';

  @override
  String get projectsEmptyFilteredTitle =>
      'Keine Projekte passen zu dieser Ansicht';

  @override
  String get projectsEmptyTitle => 'Starte dein erstes Projekt';

  @override
  String get projectsFilterOnlyOutOfDate => 'Nur veraltete Zusammenfassungen';

  @override
  String get projectsFilterStatusLabel => 'Status:';

  @override
  String get projectsFilterTooltip => 'Projekte filtern';

  @override
  String get projectShowcaseAiReportTitle => 'KI-Bericht';

  @override
  String projectShowcaseBlockedLegend(int count) {
    return '$count Blockiert';
  }

  @override
  String projectShowcaseBlockedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blockierte Aufgaben',
      one: '$count blockierte Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseCompletedLegend(int count) {
    return '$count Abgeschlossen';
  }

  @override
  String get projectShowcaseDescriptionTitle => 'Beschreibung';

  @override
  String projectShowcaseDueDate(String date) {
    return 'Fällig $date';
  }

  @override
  String get projectShowcaseHealthScoreDescription =>
      'Dieser Wert basiert auf Aufgabentempo, Blockern und der verbleibenden Zeit bis zur Deadline.';

  @override
  String get projectShowcaseHealthScoreTitle => 'Gesundheitswert';

  @override
  String get projectShowcaseNoResults =>
      'Keine Projekte passen zu deiner Suche.';

  @override
  String get projectShowcaseOneOnOneReviewsTab => '1:1-Reviews';

  @override
  String get projectShowcaseOngoing => 'Laufend';

  @override
  String get projectShowcaseProjectTasksTab => 'Projektaufgaben';

  @override
  String get projectShowcaseSearchHint => 'Projekte suchen';

  @override
  String projectShowcaseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sitzungen',
      one: '$count Sitzung',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseTasksCompleted(int completed, int total) {
    return '$completed/$total Aufgaben abgeschlossen';
  }

  @override
  String projectShowcaseUpdatedHoursAgo(int hours) {
    return 'Aktualisiert vor $hours Std. ↻';
  }

  @override
  String projectShowcaseUpdatedMinutesAgo(int minutes) {
    return 'Aktualisiert vor $minutes Min. ↻';
  }

  @override
  String get projectShowcaseUsefulness => 'Nützlichkeit';

  @override
  String get projectShowcaseViewBlocker => 'Blocker ansehen';

  @override
  String get projectsInferenceProfileMissing => 'Inferenzprofil fehlt';

  @override
  String get projectsInferenceProfileNone => 'Kein Inferenzprofil';

  @override
  String get projectsScopeAll => 'Alle';

  @override
  String get projectsScopeCurrent => 'Aktuell';

  @override
  String get projectsShowInferenceProfile => 'Inferenzprofil anzeigen';

  @override
  String get projectsSortActionable => 'Aufmerksamkeit nötig';

  @override
  String get projectsSortName => 'Name';

  @override
  String get projectsSortRecent => 'Kürzlich aktualisiert';

  @override
  String get projectsSortTargetDate => 'Zieldatum';

  @override
  String get projectsSortTooltip => 'Projekte sortieren';

  @override
  String get projectStatusActive => 'Aktiv';

  @override
  String get projectStatusArchived => 'Archiviert';

  @override
  String get projectStatusChangeTitle => 'Status ändern';

  @override
  String get projectStatusCompleted => 'Abgeschlossen';

  @override
  String get projectStatusMonitoring => 'Beobachtung';

  @override
  String get projectStatusOnHold => 'Pausiert';

  @override
  String get projectStatusOpen => 'Offen';

  @override
  String get projectSummaryOutdated => 'Zusammenfassung ist veraltet.';

  @override
  String projectSummaryOutdatedScheduled(String date, String time) {
    return 'Zusammenfassung ist veraltet. Nächste Aktualisierung am $date um $time.';
  }

  @override
  String get projectsUnavailableCategory => 'Nicht verfügbare Kategorie';

  @override
  String get projectTargetDateLabel => 'Zieldatum';

  @override
  String get projectTaskProgressNone => 'Keine Aufgaben';

  @override
  String get projectTasksDoneInGroups =>
      'Erledigte Aufgaben in ihren Gruppen lassen';

  @override
  String get projectTasksDueLater => 'Später';

  @override
  String get projectTasksDueNone => 'Ohne Fälligkeit';

  @override
  String get projectTasksDueOverdue => 'Überfällig';

  @override
  String get projectTasksDueThisWeek => 'Diese Woche';

  @override
  String get projectTasksGroupBy => 'Gruppieren nach';

  @override
  String get projectTasksGroupByCreationMonth => 'Erstellungsmonat';

  @override
  String get projectTasksGroupByDueWindow => 'Fälligkeit';

  @override
  String get projectTasksGroupByNone => 'Keine';

  @override
  String get projectTasksGroupByPriority => 'Priorität';

  @override
  String get projectTasksGroupByStatus => 'Status';

  @override
  String projectTasksGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get projectTasksGroupDone => 'Erledigt';

  @override
  String get projectTasksSortActionability => 'Handlungsbedarf';

  @override
  String get projectTasksSortAndGroup => 'Sortieren und gruppieren';

  @override
  String get projectTasksSortBy => 'Sortieren nach';

  @override
  String get projectTasksSortCreated => 'Erstellt';

  @override
  String get projectTasksSortDueDate => 'Fälligkeitsdatum';

  @override
  String get projectTasksSortEstimate => 'Schätzung';

  @override
  String get projectTasksSortPriority => 'Priorität';

  @override
  String get projectTasksSortRecentlyUpdated => 'Zuletzt geändert';

  @override
  String get projectTasksSortTitle => 'Titel';

  @override
  String get projectTimelineTitle => 'Zeitleiste';

  @override
  String projectTimeTracked(String duration) {
    return '$duration erfasst';
  }

  @override
  String get projectTitleLabel => 'Projekttitel';

  @override
  String get projectTitleRequired => 'Der Projekttitel darf nicht leer sein';

  @override
  String get promptDefaultModelBadge => 'Standard';

  @override
  String get promptGenerationCardTitle => 'KI-Coding-Prompt';

  @override
  String get promptGenerationCopiedSnackbar =>
      'Prompt in Zwischenablage kopiert';

  @override
  String get promptGenerationCopyButton => 'Prompt kopieren';

  @override
  String get promptGenerationCopyTooltip => 'Prompt in Zwischenablage kopieren';

  @override
  String get promptGenerationExpandTooltip => 'Vollständigen Prompt anzeigen';

  @override
  String get promptGenerationFullPromptLabel => 'Vollständiger Prompt:';

  @override
  String get promptGenerationPlayTooltip => 'Prompt vorlesen';

  @override
  String get promptSelectionModalTitle => 'Vorkonfigurierten Prompt auswählen';

  @override
  String get provisionedSyncCopiedToClipboard =>
      'In die Zwischenablage kopiert';

  @override
  String get provisionedSyncDisconnect => 'Sync auf diesem Gerät beenden';

  @override
  String get provisionedSyncDone => 'Verbunden';

  @override
  String get provisionedSyncError => 'Dieser Code hat nicht funktioniert';

  @override
  String get provisionedSyncErrorConfigurationFailed =>
      'Beim Verbinden ist etwas schiefgegangen. Versuche es erneut; wenn es weiter fehlschlägt, prüfe, ob das andere Gerät noch synchronisiert.';

  @override
  String get provisionedSyncErrorLoginFailed =>
      'Der Server hat die Zugangsdaten aus dem Code nicht akzeptiert. Ein Code funktioniert nicht mehr, sobald sich das Passwort des Kontos ändert — hol dir einen frischen Code von deinem anderen Gerät, oder versuch es einfach nochmal, falls nur die Verbindung abgebrochen ist.';

  @override
  String get provisionedSyncErrorUntrusted =>
      'Dieser Code ist nicht von Lotti Sync signiert. Er wurde deshalb nicht verwendet, und auf diesem Gerät hat sich nichts geändert. Hol dir einen neuen Code aus deinem Abo oder von einem deiner eigenen Geräte.';

  @override
  String get provisionedSyncImportButton => 'Weiter';

  @override
  String get provisionedSyncImportHint => 'Kopplungscode hier einfügen';

  @override
  String get provisionedSyncImportTitle => 'Sync einrichten';

  @override
  String get provisionedSyncJoiningRoom =>
      'Gemeinsamer Speicher wird eingerichtet…';

  @override
  String get provisionedSyncLoggingIn => 'Verbindung zu deinem Sync-Konto…';

  @override
  String get provisionedSyncPasteClipboard => 'Aus Zwischenablage einfügen';

  @override
  String get provisionedSyncRetry => 'Erneut versuchen';

  @override
  String get provisionedSyncRotatingPassword =>
      'Dieses Gerät wird abgesichert…';

  @override
  String get provisionedSyncSubtitle => 'Geräte koppeln und verwalten';

  @override
  String get provisionedSyncSummaryHomeserver => 'Sync-Server';

  @override
  String get provisionedSyncSummaryUser => 'Sync-Konto';

  @override
  String get provisionedSyncTitle => 'Geräte';

  @override
  String get queryActionsAccept => 'Annehmen';

  @override
  String get queryActionsAcceptAll => 'Alle annehmen';

  @override
  String get queryActionsDismiss => 'Verwerfen';

  @override
  String get queryActionsDismissAll => 'Alle verwerfen';

  @override
  String get queryActionsIncomplete =>
      'Einige Änderungen konnten nicht angewendet werden. Bereits angewendete Änderungen werden beim erneuten Versuch nicht wiederholt.';

  @override
  String get queryActionsReview => 'Vorgeschlagene Änderungen';

  @override
  String queryActionsTarget(String target) {
    return 'Für: $target';
  }

  @override
  String get queryAllSources => 'Alle';

  @override
  String get queryArchiveChat => 'Chat archivieren';

  @override
  String get queryArchiveConfirmation =>
      'Chat archiviert. Seine Erkenntnisse bleiben verfügbar.';

  @override
  String get queryArchivedChats => 'Archivierte Chats';

  @override
  String get queryArchivedReadOnly =>
      'Dieser Chat ist archiviert. Stelle ihn wieder her, um weiterzuschreiben.';

  @override
  String get queryAsk => 'Fragen';

  @override
  String get queryAskCategory => 'Zu dieser Kategorie fragen';

  @override
  String get queryAskProject => 'Zu diesem Projekt fragen';

  @override
  String get queryAskTask => 'Zu dieser Aufgabe fragen';

  @override
  String get queryAudioFailed =>
      'Das Audio konnte nicht vorbereitet oder abgespielt werden. Versuch es erneut.';

  @override
  String queryAudioListen(String start, String end) {
    return 'Anhören · $start–$end';
  }

  @override
  String get queryAudioMissingFile =>
      'Die Aufnahme ist auf diesem Gerät noch nicht verfügbar.';

  @override
  String get queryAudioNoMatch =>
      'Dieses Zitat ließ sich der Aufnahme nicht eindeutig zuordnen. Du kannst weiterhin den vollständigen Eintrag öffnen.';

  @override
  String get queryAudioOpenRecording => 'Aufnahme öffnen';

  @override
  String queryAudioPlaying(String start, String end) {
    return 'Wiedergabe $start–$end';
  }

  @override
  String get queryAudioPrepare => 'Audioausschnitt vorbereiten';

  @override
  String get queryAudioPreparing => 'Audio wird vorbereitet…';

  @override
  String get queryAudioReadAloud => 'Antwort vorlesen';

  @override
  String get queryAudioReading => 'Antwort wird vorgelesen';

  @override
  String get queryAudioRetry => 'Audio erneut versuchen';

  @override
  String get queryAudioSetupDetails => 'Details zur Einrichtung';

  @override
  String get queryAudioSetupRequired =>
      'Audioausschnitte benötigen ein kompatibles Transkriptionsmodell.';

  @override
  String get queryAudioStale =>
      'Die Aufnahme hat sich geändert. Erstelle die Zeitmarken erneut.';

  @override
  String get queryAudioStop => 'Audio stoppen';

  @override
  String get queryAudioTimingUnavailable =>
      'Wähle Melious Whisper oder ein unterstütztes Mistral-Voxtral-Transkriptionsmodell im Inferenzprofil dieses Agenten, um Audioausschnitte vorzubereiten. Die Anbieter-URL muss HTTPS verwenden.';

  @override
  String get queryAudioTooLarge =>
      'Zeitstempel können für Aufnahmen bis 25 MB vorbereitet werden. Wähle eine kleinere Aufnahme.';

  @override
  String get queryAudioUploadNotice =>
      'Zum Erstellen der Zeitmarken wird diese Aufnahme an den für diesen Agenten konfigurierten Transkriptionsanbieter gesendet.';

  @override
  String get queryCategoryAgent => 'Kategorie-Agent';

  @override
  String get queryChats => 'Chats';

  @override
  String queryChecked(int count) {
    return 'Geprüfte Quellen: $count';
  }

  @override
  String get queryCloseChat => 'Chat schließen';

  @override
  String get queryCopied => 'Kopiert';

  @override
  String get queryCopyQuote => 'Zitat kopieren';

  @override
  String get queryCoverage => 'Was wurde durchsucht?';

  @override
  String get queryCoverageCategory => 'Diese Kategorie';

  @override
  String get queryCoverageExcluded =>
      'Andere Kategorien wurden nicht durchsucht.';

  @override
  String get queryCoverageUnreadable =>
      'Als diese Antwort entstand, gab es keinen durchsuchbaren Text. Öffne die Aufnahme, um sie anzuhören.';

  @override
  String get queryCoverageWider => 'Weitere Einträge in dieser Kategorie';

  @override
  String get queryDeleteChat => 'Chat löschen';

  @override
  String get queryDeleteExplanation =>
      'Diesen Chat löschen? Wähle, was mit seinen geteilten Erkenntnissen geschieht. Quelleneinträge bleiben erhalten.';

  @override
  String get queryDeleteForget => 'Löschen und Erkenntnisse vergessen';

  @override
  String get queryDeleteKeep => 'Löschen und Erkenntnisse behalten';

  @override
  String get queryDictated =>
      'Du kannst das Transkript bearbeiten, bevor du deine Frage sendest. Das Audio wurde möglicherweise bereits an deinen Transkriptionsanbieter gesendet.';

  @override
  String get queryDraftProvisional => 'Entwurf · noch nicht geprüft';

  @override
  String get queryDraftRetracted =>
      'Der Antwortentwurf konnte nicht geprüft werden. Versuch es erneut.';

  @override
  String get queryEarlierTextOmitted => '[Vorheriger Text nicht angezeigt]';

  @override
  String get queryEmptyBody =>
      'Frag nach Entscheidungen und früherer Arbeit. Antworten unterscheiden Zusammenfassungen von genauen Textstellen.';

  @override
  String get queryEmptyBodyTask =>
      'Frag nach dieser Aufgabe oder lass etwas ändern oder schreiben. Was du hier sagst, gehört zur Aufgabe wie eine Notiz.';

  @override
  String get queryExactStoredText => 'Exakter gespeicherter Text';

  @override
  String get queryExactText => 'Genauen Text anzeigen';

  @override
  String get queryExampleDecision => 'Was haben wir vereinbart?';

  @override
  String get queryExampleMeeting =>
      'In welcher Besprechung haben wir das diskutiert?';

  @override
  String get queryExampleSuggestion =>
      'War das eine Entscheidung oder ein Vorschlag?';

  @override
  String get queryExpanding =>
      'Weitere Einträge in dieser Kategorie werden geprüft…';

  @override
  String get queryFailed =>
      'Die Suche konnte nicht beendet werden. Versuche es erneut.';

  @override
  String get queryForgetConclusions => 'Erkenntnisse vergessen';

  @override
  String get queryHideExactText => 'Exakten Text ausblenden';

  @override
  String get queryHideSurrounding => 'Umgebenden Text ausblenden';

  @override
  String get queryHomeOnly => 'Nur Ausgangsbereich';

  @override
  String get queryHomeScope => 'Ausgangsbereich';

  @override
  String get queryIncomplete =>
      'Die Suche ist unvollständig. Fehlende Belege bedeuten nicht, dass die Diskussion nie stattgefunden hat.';

  @override
  String get queryIncompleteShort =>
      'Einige Quellen konnten nicht geprüft werden.';

  @override
  String get queryInferenceUnavailable =>
      'Keine nutzbare KI-Konfiguration. Richte das Modell des Agenten oder das Standardprofil der Kategorie ein und versuche es erneut.';

  @override
  String get queryKeepConclusions => 'Erkenntnisse behalten';

  @override
  String get queryLaterTextOmitted => '[Nachfolgender Text nicht angezeigt]';

  @override
  String get queryMachineTranscript =>
      'Maschinelles Transkript: genauer gespeicherter Wortlaut, nicht mit dem Audio abgeglichen.';

  @override
  String queryMemoryCount(int count) {
    return 'Verfügbare Erkenntnisse aus früheren Chats: $count';
  }

  @override
  String queryMissingTranscripts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Aufnahmen hatten keinen durchsuchbaren Text, als diese Antwort entstand.',
      one: '1 Aufnahme hatte keinen durchsuchbaren Text, als diese Antwort entstand.',
    );
    return '$_temp0';
  }

  @override
  String get queryNewChat => 'Neuer Chat';

  @override
  String get queryNoAgent =>
      'Dieser Bereich benötigt seine übliche Agentenzuweisung. Kehre zu den Details zurück, um sie einzurichten.';

  @override
  String get queryNotes => 'Notizen';

  @override
  String get queryOpenCurrentEntry => 'Aktuellen Eintrag öffnen';

  @override
  String get queryOpenEntry => 'Eintrag öffnen';

  @override
  String get queryOriginalsHome =>
      'Prüft nur diese Aufgabe und ihre direkt verknüpften Einträge.';

  @override
  String get queryOtherProject => 'Außerhalb des Ausgangsbereichs';

  @override
  String get queryPreparingAnswer => 'Antwort wird vorbereitet…';

  @override
  String queryReachCategory(String category) {
    return 'Durchsucht diesen Bereich und $category.';
  }

  @override
  String queryReachCategoryOnly(String category) {
    return 'Durchsucht $category.';
  }

  @override
  String get queryReachHome =>
      'Durchsucht nur diesen Bereich und seine verknüpften Einträge.';

  @override
  String get queryReachUncategorized =>
      'Durchsucht nur diese Aufgabe und ihre direkt verknüpften Einträge ohne Kategorie.';

  @override
  String get queryRecall =>
      'Diese Antwort hat gespeicherte Schlussfolgerungen verwendet.';

  @override
  String get queryRecordings => 'Aufnahmen';

  @override
  String get queryRecordingTranscript => 'Transkript der Aufnahme';

  @override
  String get queryRenameChat => 'Chat umbenennen';

  @override
  String get queryRestoreChat => 'Chat wiederherstellen';

  @override
  String querySavedConclusion(String date) {
    return 'Schlussfolgerung gespeichert am $date';
  }

  @override
  String get querySavedQuote =>
      'Dieses gespeicherte Zitat entspricht der Quelle zum Zeitpunkt der Antwort.';

  @override
  String querySavedVersion(String version) {
    return 'Gespeicherte Version: $version';
  }

  @override
  String get querySavedVersionUnavailable => 'Versionsdatum nicht verfügbar';

  @override
  String get querySearching => 'Verfügbare Informationen werden geprüft…';

  @override
  String get querySearchScope => 'Suchbereich und Filter';

  @override
  String querySourceAction(String action, String source) {
    return '$action: $source';
  }

  @override
  String get querySourceChanged => 'Quelle wurde geändert';

  @override
  String get querySourceDeleted => 'Quelle gelöscht';

  @override
  String get querySourceMoved => 'Quelle in eine andere Kategorie verschoben';

  @override
  String get querySummaryBased => 'Basiert auf Zusammenfassungen';

  @override
  String get querySummaryCoverage =>
      'Diese Antwort nutzt Aufgaben- oder Projektzusammenfassungen. Originaleinträge wurden nicht geprüft.';

  @override
  String get querySummaryCurrent =>
      'Öffne eine Aufgabe oder ein Projekt, um die aktuelle Zusammenfassung zu prüfen. Sie kann sich seit dieser Antwort geändert haben.';

  @override
  String get querySummaryIncomplete =>
      'In den verfügbaren Zusammenfassungen fehlen einige Informationen.';

  @override
  String get querySummaryOwners => 'Über diese Antwort';

  @override
  String get querySurroundingLimit =>
      'Dies ist der gespeicherte Ausschnitt. Er enthält möglicherweise nicht die gesamte Diskussion.';

  @override
  String get querySurroundingText => 'Umgebenden Text anzeigen';

  @override
  String get queryTranscribing =>
      'Deine Aufnahme wird transkribiert. Das Audio kann bereits bei deinem Anbieter sein.';

  @override
  String get queryUnavailable =>
      'Dieser Bereich ist mit deinen aktuellen Sichtbarkeitseinstellungen nicht mehr verfügbar.';

  @override
  String get queryUnread => 'Neue Antwort';

  @override
  String queryWelcomeCategory(String agentName) {
    return 'Frag $agentName zu dieser Kategorie';
  }

  @override
  String queryWelcomeProject(String agentName) {
    return 'Frag $agentName zu diesem Projekt';
  }

  @override
  String queryWelcomeTask(String agentName) {
    return 'Frag $agentName zu dieser Aufgabe';
  }

  @override
  String get queryWriteItNow => 'Schreib es jetzt';

  @override
  String get queueCatchUpNowButton => 'Jetzt aufholen';

  @override
  String get queueCatchUpNowDone =>
      'Aufholen gestartet — die Warteschlange wird abgearbeitet.';

  @override
  String queueCatchUpNowError(String reason) {
    return 'Aufholen fehlgeschlagen: $reason';
  }

  @override
  String get queueDepthCardEmpty => 'Warteschlange leer — Worker ist aktuell.';

  @override
  String get queueDepthCardLoading => 'Warteschlangenfüllung wird gelesen…';

  @override
  String get queueDepthCardTitle => 'Eingangs-Warteschlange';

  @override
  String get queueFetchAllHistoryCancel => 'Abbrechen';

  @override
  String queueFetchAllHistoryCancelled(int events) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events Ereignisse',
      one: '1 Ereignis',
      zero: 'keine Ereignisse',
    );
    return 'Abgebrochen — bisher $_temp0 abgerufen.';
  }

  @override
  String get queueFetchAllHistoryClose => 'Schließen';

  @override
  String get queueFetchAllHistoryDescription =>
      'Lädt den gesamten sichtbaren Verlauf des Raums in die Warteschlange. Jederzeit abbrechbar; ein späterer Durchlauf setzt dort an, wo die Paginierung gestoppt hat.';

  @override
  String queueFetchAllHistoryDone(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages Seiten',
      one: '1 Seite',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages Seiten',
      one: '1 Seite',
    );
    String _temp2 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events Ereignisse über $_temp0 abgerufen.',
      one: '1 Ereignis über $_temp1 abgerufen.',
      zero: 'Keine Ereignisse abgerufen.',
    );
    return '$_temp2';
  }

  @override
  String queueFetchAllHistoryError(String reason) {
    return 'Abruf gestoppt: $reason';
  }

  @override
  String get queueFetchAllHistoryErrorUnknown => 'Abruf unerwartet gestoppt.';

  @override
  String queueFetchAllHistoryProgress(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Seite $pages  ·  $events Ereignisse abgerufen',
      one: 'Seite $pages  ·  1 Ereignis abgerufen',
    );
    return '$_temp0';
  }

  @override
  String get queueFetchAllHistoryTitle => 'Verlauf wird geholt';

  @override
  String queueSkippedBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count übersprungen',
      one: '1 übersprungen',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedCardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Sync-Ereignisse, die die Warteschlange aufgegeben hat. Tippe auf Wiederholen, um sie erneut zu versuchen.',
      one: '1 Sync-Ereignis, das die Warteschlange aufgegeben hat. Tippe auf Wiederholen, um es erneut zu versuchen.',
    );
    return '$_temp0';
  }

  @override
  String get queueSkippedCardTitle => 'Übersprungene Ereignisse';

  @override
  String get queueSkippedRetryAll => 'Übersprungene Ereignisse wiederholen';

  @override
  String queueSkippedRetryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Ereignisse zur Wiederholung eingereiht.',
      one: '1 Ereignis zur Wiederholung eingereiht.',
      zero: 'Keine übersprungenen Ereignisse.',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedRetryAllError(String reason) {
    return 'Wiederholung fehlgeschlagen: $reason';
  }

  @override
  String get readAloudBack => '15 Sekunden zurück';

  @override
  String get readAloudContinue => 'Weiter vorlesen';

  @override
  String get readAloudFollow => 'Mitlesen';

  @override
  String get readAloudForward => '15 Sekunden vor';

  @override
  String readAloudListen(int minutes) {
    return 'Anhören · etwa $minutes Min.';
  }

  @override
  String get readAloudPause => 'Vorlesen pausieren';

  @override
  String get readAloudPlayAgain => 'Nochmal abspielen';

  @override
  String get readAloudPosition => 'Leseposition';

  @override
  String readAloudSpeed(String speed) {
    return 'Vorlesetempo $speed×';
  }

  @override
  String recordingStripBackTo(String subject) {
    return 'Zurück zu $subject';
  }

  @override
  String get recordingStripPausedFor => 'Pausiert';

  @override
  String get recordingStripPausedHere => 'Pausiert hier';

  @override
  String get recordingStripRecordingFor => 'Aufnahme für';

  @override
  String get recordingStripRecordingHere => 'Aufnahme hier';

  @override
  String get recordingStripVoiceNote => 'Sprachnotiz';

  @override
  String get referenceImageContinue => 'Weiter';

  @override
  String referenceImageContinueWithCount(int count) {
    return 'Weiter ($count)';
  }

  @override
  String get referenceImageLoadError =>
      'Bilder konnten nicht geladen werden. Bitte versuche es erneut.';

  @override
  String referenceImageSelectionSubtitle(int maxImages) {
    return 'Wähle bis zu $maxImages Bilder, um den visuellen Stil der KI zu leiten';
  }

  @override
  String get referenceImageSelectionTitle => 'Referenzbilder auswählen';

  @override
  String get referenceImageSkip => 'Überspringen';

  @override
  String relationshipAboutShowAll(int count) {
    return 'Alle anzeigen ($count)';
  }

  @override
  String get relationshipAboutShowLess => 'Weniger anzeigen';

  @override
  String relationshipAboutTitle(String name) {
    return 'Über $name';
  }

  @override
  String get relationshipActionCall => 'Anrufen';

  @override
  String get relationshipActionEmail => 'E-Mail';

  @override
  String get relationshipActionFailed =>
      'Auf diesem Gerät kann das nichts öffnen';

  @override
  String get relationshipActionMessage => 'Nachricht';

  @override
  String get relationshipAddChannelButton => 'Kontaktweg hinzufügen';

  @override
  String get relationshipAddChannelFromContacts => 'oder aus Kontakten';

  @override
  String relationshipAddNote(String name) {
    return 'Notiz über $name hinzufügen';
  }

  @override
  String get relationshipAddPhotos => 'Fotos hinzufügen';

  @override
  String relationshipAddToTimeline(String name) {
    return 'Zur Zeitleiste von $name hinzufügen';
  }

  @override
  String get relationshipAgentFailedBody =>
      'Der Anbieter hat einen Fehler gemeldet, bevor das Briefing geschrieben wurde. Deine Check-ins sind unverändert.';

  @override
  String get relationshipAgentFailedNoModel =>
      'Für Briefings ist kein Modell eingerichtet. Wähle eins aus oder füge eins in den KI-Einstellungen hinzu.';

  @override
  String get relationshipAgentFailedPlain => 'Letzter Lauf fehlgeschlagen';

  @override
  String relationshipAgentLastRunFailed(String time) {
    return 'Letzter Lauf fehlgeschlagen · $time';
  }

  @override
  String relationshipAgentNoBriefingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Noch kein Briefing. „Jetzt aktualisieren“ schreibt eins aus deinen $count Check-ins; Telefonnummer und E-Mail sieht es nie.',
      one: 'Noch kein Briefing. „Jetzt aktualisieren“ schreibt eins aus deinem Check-in; Telefonnummer und E-Mail sieht es nie.',
      zero: 'Noch kein Briefing. „Jetzt aktualisieren“ schreibt eins, sobald du einen Check-in erfasst hast; Telefonnummer und E-Mail sieht es nie.',
    );
    return '$_temp0';
  }

  @override
  String relationshipAgentNotEnrolledBody(String name) {
    return 'Schalte Erinnerungen für $name ein, um einen Chat, einen Anstoß nach längerer Funkstille und ein Briefing zu bekommen.';
  }

  @override
  String get relationshipAgentPausedBody =>
      'Briefings pausieren, solange diese Person ruht oder archiviert ist.';

  @override
  String relationshipAgentSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Check-ins',
      one: '1 Check-in',
    );
    return 'Quellen: $_temp0 · Kontaktkanäle werden nie gesendet';
  }

  @override
  String get relationshipAgentTryAgain => 'Erneut versuchen';

  @override
  String get relationshipAgentWatching => 'Agent beobachtet';

  @override
  String relationshipAgentWatchingNextLook(String day) {
    return 'Agent beobachtet · nächster Blick $day';
  }

  @override
  String get relationshipAgentWriting => 'Briefing wird geschrieben…';

  @override
  String relationshipBannerSemanticLabel(String personName) {
    return 'Beziehungs-Banner für $personName';
  }

  @override
  String get relationshipBirthdayAdd => 'Geburtstag hinzufügen';

  @override
  String get relationshipBirthdayLabel => 'Geburtstag';

  @override
  String get relationshipBriefingRequestFailed =>
      'Briefing konnte nicht angefragt werden.';

  @override
  String get relationshipBriefingTitle => 'Briefing';

  @override
  String relationshipBringUpBefore(String day) {
    return 'Vor $day ansprechen';
  }

  @override
  String relationshipCadenceEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Alle $days Tage',
      one: 'Jeden Tag',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCadenceFortnightly => 'Alle zwei Wochen';

  @override
  String get relationshipCadenceMonthly => 'Monatlich';

  @override
  String get relationshipCadenceOnTrack => 'im Rhythmus';

  @override
  String get relationshipCadencePromptLabel => 'Wie oft?';

  @override
  String get relationshipCadenceQuarterly => 'Vierteljährlich';

  @override
  String get relationshipCadenceWeekly => 'Wöchentlich';

  @override
  String relationshipCallConfirmTitle(String name) {
    return '$name anrufen?';
  }

  @override
  String get relationshipCaptureCheckIn => 'Als Check-in erfassen';

  @override
  String relationshipCaptureDue(String day) {
    return 'Fällig $day';
  }

  @override
  String relationshipCaptureFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge ablegen',
      one: '1 Eintrag ablegen',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCaptureFileFailed =>
      'Einige Einträge konnten nicht abgelegt werden. Sie sind noch hier.';

  @override
  String get relationshipCaptureHeard => 'Das habe ich gehört';

  @override
  String get relationshipCaptureKeepVoiceNote => 'Als Sprachnotiz behalten';

  @override
  String get relationshipCaptureKeptNoSorter =>
      'Als Sprachnotiz gespeichert, mit ihren Worten. Kein Modell kann sie sortieren.';

  @override
  String get relationshipCaptureKeptNothingToFile =>
      'Als Sprachnotiz gespeichert – nichts darin, das einzeln abzulegen wäre.';

  @override
  String get relationshipCaptureKeptNoTranscriber =>
      'Als Sprachnotiz gespeichert. Noch kann nichts sie transkribieren.';

  @override
  String get relationshipCaptureKeptNoWords =>
      'Als Sprachnotiz gespeichert. Es kamen keine Worte durch.';

  @override
  String get relationshipCaptureKeptSortFailed =>
      'Als Sprachnotiz gespeichert, mit ihren Worten. Das Sortieren hat nicht geklappt – versuch es später mit „Sortieren“ in ihrer Zeile.';

  @override
  String get relationshipCaptureListening => 'Wird angehört…';

  @override
  String get relationshipCaptureMeeting => 'Ein Treffen planen';

  @override
  String get relationshipCaptureNoDue => 'Kein Fälligkeitsdatum';

  @override
  String get relationshipCaptureNote => 'Als Notiz behalten';

  @override
  String relationshipCaptureNotPlaced(String name) {
    return 'Die Aufnahme ist in deinem Journal gespeichert, konnte aber nicht auf die Zeitleiste von $name gelegt werden.';
  }

  @override
  String get relationshipCaptureSorting => 'Ich sortiere, was du gesagt hast…';

  @override
  String get relationshipCaptureTask => 'Eine Aufgabe anlegen';

  @override
  String relationshipCaptureTitle(String name) {
    return 'Sprich über $name';
  }

  @override
  String relationshipCaptureUnsortedTitle(String name) {
    return 'Sortieren, was du über $name gesagt hast?';
  }

  @override
  String get relationshipChatAgentName => 'Briefing-Agent';

  @override
  String get relationshipChatAgentSubtitle =>
      'Kennt deine Check-ins, nicht die Kontaktwege';

  @override
  String relationshipChatAgentTitle(String name) {
    return '$name · Briefing-Agent';
  }

  @override
  String relationshipChatEmpty(String name) {
    return 'Starte ein Gespräch mit dem Briefing-Agenten über $name.';
  }

  @override
  String relationshipChatPlaceholder(String name) {
    return 'Sprich mit dem Agenten über $name…';
  }

  @override
  String get relationshipChatTooltip => 'Über diese Person chatten';

  @override
  String get relationshipChatUnavailable =>
      'Noch kein Agent — schalte zuerst Erinnerungen für diese Person ein.';

  @override
  String get relationshipCheckInAddComment => 'Kommentar hinzufügen';

  @override
  String get relationshipCheckInAddPhoto => 'Foto';

  @override
  String relationshipCheckInCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kommentare',
      one: '1 Kommentar',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInEmpty =>
      'Noch nichts hinzugefügt. Füge einen Kommentar, eine Aufnahme oder ein Foto hinzu.';

  @override
  String get relationshipCheckInGone => 'Diesen Check-in gibt es nicht mehr.';

  @override
  String relationshipCheckInPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos',
      one: '1 Foto',
    );
    return '$_temp0';
  }

  @override
  String relationshipCheckInRecordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufnahmen',
      one: '1 Aufnahme',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInReminderBody =>
      'Ein guter Moment, dich zu melden.';

  @override
  String relationshipCheckInReminderTitle(String name) {
    return 'Bei $name melden?';
  }

  @override
  String get relationshipCheckInsLabel => 'Check-ins';

  @override
  String relationshipCheckInTitle(String name) {
    return 'Check-in mit $name';
  }

  @override
  String relationshipCheckInVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Videos',
      one: '1 Video',
    );
    return '$_temp0';
  }

  @override
  String get relationshipContactLinked => 'Kontaktdaten übernommen';

  @override
  String get relationshipContactLinkFailed =>
      'Kontaktdaten konnten nicht gespeichert werden';

  @override
  String get relationshipContactMissing =>
      'Dieser Kontakt ist nicht auf diesem Gerät';

  @override
  String get relationshipContactNoChanges => 'Nichts Neues zu übernehmen';

  @override
  String relationshipCreateTask(String name) {
    return 'Aufgabe für $name hinzufügen';
  }

  @override
  String get relationshipCreateTitle => 'Person hinzufügen';

  @override
  String relationshipDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage überfällig',
      one: '1 Tag überfällig',
    );
    return '$_temp0';
  }

  @override
  String get relationshipDeleteConfirmMessage =>
      'Auch alle Check-ins werden gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String relationshipDeleteConfirmTitle(String name) {
    return '$name löschen?';
  }

  @override
  String get relationshipDeleteMenuItem => 'Person löschen';

  @override
  String get relationshipDiscardChangesMessage =>
      'Änderungen verwerfen? Nichts von dem, was du eingegeben hast, wurde gespeichert.';

  @override
  String relationshipDueDay(String day) {
    return 'Fällig $day';
  }

  @override
  String get relationshipDueToday => 'Heute fällig';

  @override
  String relationshipDurationHours(int hours) {
    return '$hours Std.';
  }

  @override
  String relationshipDurationHoursMinutes(int hours, String minutes) {
    return '$hours Std. $minutes';
  }

  @override
  String relationshipDurationMinutes(int count) {
    return '$count Min.';
  }

  @override
  String get relationshipEditTitle => 'Person bearbeiten';

  @override
  String get relationshipErrorCreateFailed =>
      'Person konnte nicht gespeichert werden. Bitte versuch es erneut.';

  @override
  String get relationshipErrorDeleteFailed =>
      'Person konnte nicht gelöscht werden. Bitte versuch es erneut.';

  @override
  String get relationshipErrorLinkTaskFailed =>
      'Aufgabe konnte nicht verknüpft werden. Bitte versuch es erneut.';

  @override
  String get relationshipErrorUpdateFailed =>
      'Änderungen konnten nicht gespeichert werden. Bitte versuch es erneut.';

  @override
  String get relationshipFormCategoryProfileHint =>
      'Solange du für den Agenten dieser Person kein eigenes KI-Setup wählst, schreibt er seine Briefings mit dem KI-Profil dieser Kategorie – oder mit deinem Standard, wenn sie keins nennt.';

  @override
  String get relationshipFormImportantBody =>
      'Schaltet Briefing, Erinnerungen und einen Chat ein. Notizen zu Check-ins gehen an den Agenten, Kontaktwege nie.';

  @override
  String relationshipFormImportantBodyNamed(String name) {
    return 'Schaltet Briefing, Erinnerungen und einen Chat für $name ein. Notizen zu Check-ins gehen an den Agenten, Kontaktwege nie.';
  }

  @override
  String get relationshipFormReachTitle => 'Kontaktmöglichkeiten';

  @override
  String get relationshipFormWhoTitle => 'Wer';

  @override
  String get relationshipHealthNeedsAttention => 'Braucht Aufmerksamkeit';

  @override
  String get relationshipHealthSteady => 'Stabil';

  @override
  String get relationshipHealthStrained => 'Angespannt';

  @override
  String get relationshipHealthThriving => 'Blüht auf';

  @override
  String get relationshipImportAction => 'Aus Kontakten importieren';

  @override
  String relationshipImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen hinzugefügt',
      one: '1 Person hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportConfirmButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen hinzufügen',
      one: '1 Person hinzufügen',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportEmpty => 'Keine Kontakte auf diesem Gerät';

  @override
  String get relationshipImportFailed => 'Es konnte niemand hinzugefügt werden';

  @override
  String get relationshipImportGrantButton => 'Zugriff erlauben';

  @override
  String get relationshipImportImportantBody =>
      'Briefings, Erinnerungen und ein Chat. Ohne das läuft nichts von allein.';

  @override
  String get relationshipImportNoMatches =>
      'Keine Kontakte passen zu deiner Suche';

  @override
  String get relationshipImportOpenSettings => 'Einstellungen öffnen';

  @override
  String get relationshipImportPermissionBody =>
      'Lotti liest deine Kontakte nur, solange diese Auswahl offen ist, und übernimmt nur die Personen, die du auswählst.';

  @override
  String get relationshipImportRetry => 'Erneut versuchen';

  @override
  String relationshipImportReviewButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prüfen',
      one: '1 prüfen',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportReviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Personen ausgewählt · Kontaktdaten bleiben auf diesem Gerät',
      one: '1 Person ausgewählt · Kontaktdaten bleiben auf diesem Gerät',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportReviewTitle => 'Bevor du sie hinzufügst';

  @override
  String get relationshipImportSearchHint => 'Kontakte durchsuchen';

  @override
  String get relationshipImportSelectHint =>
      'Hake die Personen an, die du hinzufügen möchtest. Im nächsten Schritt wählst du, an wen du erinnert werden willst.';

  @override
  String get relationshipImportSettingsBody =>
      'Der Kontaktzugriff ist deaktiviert. Aktiviere ihn in den Systemeinstellungen, um Personen zu importieren.';

  @override
  String get relationshipImportTitle => 'Personen hinzufügen';

  @override
  String get relationshipImportUnsupported =>
      'Der Kontaktimport ist auf Smartphones und Tablets verfügbar. Trag die Kontaktdaten hier von Hand ein.';

  @override
  String get relationshipJustAdded => 'Gerade hinzugefügt';

  @override
  String get relationshipKnownTermsBody =>
      'Menschen, Tiere und Orte, die du im Zusammenhang erwähnst, getrennt durch Semikolons. Diktierte Check-ins schreiben sie genau so.';

  @override
  String get relationshipKnownTermsHint => 'Sam; Luna; Lissabon';

  @override
  String get relationshipKnownTermsLabel => 'Namen, die vorkommen';

  @override
  String relationshipLastSpoke(String time) {
    return 'zuletzt gesprochen $time';
  }

  @override
  String get relationshipLinkContact => 'Kontakt verknüpfen';

  @override
  String get relationshipLinkedTasksLabel => 'Aufgaben';

  @override
  String get relationshipLogCheckIn => 'Check-in erfassen';

  @override
  String relationshipMeetingDefaultTitle(String name) {
    return '$name treffen';
  }

  @override
  String get relationshipMeetingSave => 'Treffen planen';

  @override
  String get relationshipMeetingSaveFailed =>
      'Das Treffen konnte nicht geplant werden.';

  @override
  String get relationshipMeetingStartsLabel => 'Beginn';

  @override
  String relationshipMeetingStartsSemantics(String time) {
    return 'Beginn: $time. Ändern';
  }

  @override
  String get relationshipMeetingTitleLabel => 'Titel';

  @override
  String get relationshipMoreActions => 'Weitere Aktionen';

  @override
  String get relationshipNameLabel => 'Name';

  @override
  String get relationshipNameRequired => 'Ein Name ist erforderlich';

  @override
  String relationshipNextDueOn(String day) {
    return 'Nächste Fälligkeit $day';
  }

  @override
  String get relationshipNextMeetingLabel => 'Nächstes Treffen';

  @override
  String relationshipNextTimeFromEarlier(String day) {
    return 'Aus deinem Check-in vom $day';
  }

  @override
  String get relationshipNicknameLabel => 'Spitzname';

  @override
  String get relationshipNoteHint =>
      'Wo ihr euch kennengelernt habt, was die Person liebt, eine Geschenkidee …';

  @override
  String get relationshipNotEnrolled => 'Ohne Erinnerungen';

  @override
  String get relationshipNotePin => 'An „Über“ anheften';

  @override
  String get relationshipNoteSaveFailed =>
      'Die Notiz konnte nicht gespeichert werden.';

  @override
  String relationshipNoteSheetTitle(String name) {
    return 'Notiz über $name';
  }

  @override
  String get relationshipNotFound =>
      'Diese Person ist nicht mehr in deiner Liste.';

  @override
  String get relationshipPageLoadFailed =>
      'Die Seite dieser Person wurde nicht geladen.';

  @override
  String get relationshipPayAttentionTo => 'Darauf achten';

  @override
  String get relationshipPhotoAddBanner => 'Banner hinzufügen';

  @override
  String get relationshipPhotoAdjustCrop => 'Ausschnitt anpassen';

  @override
  String get relationshipPhotoBanner => 'Banner';

  @override
  String get relationshipPhotoCardTitle => 'Foto';

  @override
  String get relationshipPhotoChange => 'Ändern';

  @override
  String get relationshipPhotoChoose => 'Aus der Mediathek wählen';

  @override
  String get relationshipPhotoDragToReposition => 'Ziehen zum Verschieben';

  @override
  String get relationshipPhotoFace => 'Gesicht';

  @override
  String get relationshipPhotoPaste => 'Einfügen';

  @override
  String get relationshipPhotoPrivacy =>
      'Nur auf deinen Geräten · der Agent sieht es nie';

  @override
  String get relationshipPhotoRemove => 'Foto entfernen';

  @override
  String get relationshipPhotoRemoveAction => 'Entfernen';

  @override
  String get relationshipPhotoSaveFailed =>
      'Foto konnte nicht gespeichert werden';

  @override
  String get relationshipPhotoSectionIntro =>
      'Nur auf deinen Geräten · der Agent sieht es nie · Änderungen werden sofort gespeichert';

  @override
  String relationshipPhotoSheetTitle(String name) {
    return 'Foto von $name';
  }

  @override
  String get relationshipPickerSearchHint => 'Personen suchen';

  @override
  String relationshipPlanMeeting(String name) {
    return 'Treffen mit $name planen';
  }

  @override
  String relationshipPostCallAskCall(String name) {
    return 'Hast du $name erreicht?';
  }

  @override
  String relationshipPostCallAskMessage(String name) {
    return 'Hast du $name geschrieben?';
  }

  @override
  String get relationshipPostCallDismiss => 'Diesmal nicht';

  @override
  String relationshipPostCallMeta(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'etwa $minutes Min.',
      one: 'etwa 1 Min.',
      zero: 'unter einer Minute',
    );
    return 'begonnen um $time · $_temp0';
  }

  @override
  String get relationshipPostCallYes => 'Ja, festhalten';

  @override
  String relationshipProposalAdded(String title) {
    return 'Hinzugefügt → $title';
  }

  @override
  String relationshipProposalEvidence(String date) {
    return 'Aus dem Check-in vom $date';
  }

  @override
  String get relationshipProposalUndoFailed =>
      'Rückgängig machen nicht möglich. Die Aufgabe wurde möglicherweise geändert.';

  @override
  String get relationshipReachPrivacy =>
      'Bleibt auf diesem Gerät · nie mit der KI geteilt';

  @override
  String get relationshipRelinkContact => 'Anderen Kontakt verknüpfen';

  @override
  String get relationshipReminderPausedBody =>
      'Sie kommt dann wieder, außer du trägst vorher einen Check-in ein.';

  @override
  String relationshipReminderPausedTitle(String time) {
    return 'Erinnerung pausiert bis $time';
  }

  @override
  String get relationshipReminderSnoozeLonger => 'Länger pausieren';

  @override
  String get relationshipRemindersOfferTitle => 'Erinnerungen und Briefings';

  @override
  String relationshipRemindersPillSemantics(String cadence) {
    return 'Erinnerungen: $cadence. Tippen zum Ändern.';
  }

  @override
  String get relationshipRemindersSheetTitle => 'Erinnerungen';

  @override
  String get relationshipRemindersSwitchLabel =>
      'Erinnere mich daran, in Kontakt zu bleiben';

  @override
  String get relationshipsEmptyHint =>
      'Notiere nach einem Gespräch eine Zeile. Lotti zeigt dir, mit wem du länger nicht gesprochen hast, und erinnert dich, wenn du möchtest.';

  @override
  String get relationshipsEmptyState =>
      'Füge die Menschen hinzu, denen du nah bleiben willst.';

  @override
  String get relationshipsGroupDue => 'Fällig';

  @override
  String get relationshipsLoadFailed => 'Deine Personen wurden nicht geladen.';

  @override
  String get relationshipSortThis => 'Sortieren';

  @override
  String get relationshipsPageTitle => 'Menschen';

  @override
  String relationshipsSearchNoMatch(String query) {
    return 'Niemand passt zu „$query“';
  }

  @override
  String get relationshipsSelectPersonHint =>
      'Wähle eine Person, um ihre Seite zu sehen.';

  @override
  String get relationshipsSummaryDueNow => 'Jetzt fällig';

  @override
  String relationshipsSummaryEnrolled(int count) {
    return '/ $count mit Erinnerungen';
  }

  @override
  String relationshipsSummaryNextDue(String name, String day) {
    return 'Als Nächstes fällig: $name · $day';
  }

  @override
  String get relationshipsSummaryNextDueCaption => 'Als Nächstes';

  @override
  String get relationshipsSummaryNoneDue => 'Niemand fällig';

  @override
  String relationshipsSummaryNotEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen ohne Erinnerungen',
      one: '1 Person ohne Erinnerungen',
    );
    return '$_temp0';
  }

  @override
  String get relationshipStatusActive => 'Aktiv';

  @override
  String get relationshipStatusArchived => 'Archiviert';

  @override
  String get relationshipStatusDormant => 'Ruhend';

  @override
  String get relationshipStatusFieldLabel => 'Status';

  @override
  String relationshipStatusLineAdded(String cadence) {
    return 'Gerade hinzugefügt · $cadence';
  }

  @override
  String relationshipStatusLineAddedFirstDue(String cadence, String day) {
    return 'Gerade hinzugefügt · $cadence · erstmals fällig am $day';
  }

  @override
  String get relationshipStatusLineAddedNoCadence => 'Gerade hinzugefügt';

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
    return 'Noch nichts hier. Sprich nach deinem Gespräch mit $name oder füge eine Notiz, eine Aufgabe oder Fotos hinzu.';
  }

  @override
  String get relationshipTimelineFilterAll => 'Alle';

  @override
  String get relationshipTimelineFilterEmpty =>
      'Unter diesem Filter gibt es noch nichts.';

  @override
  String get relationshipTimelineFilterMeetings => 'Ereignisse';

  @override
  String get relationshipTimelineFilterNotes => 'Notizen';

  @override
  String get relationshipTimelineFilterPhotos => 'Fotos';

  @override
  String get relationshipTimelineMeeting => 'Ereignis';

  @override
  String get relationshipTimelineMeetingCalledOff => 'Abgesagt';

  @override
  String get relationshipTimelineNote => 'Notiz';

  @override
  String relationshipTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get relationshipTimelineShowAll => 'Alle zeigen';

  @override
  String get relationshipTimelineTask => 'Aufgabe';

  @override
  String relationshipTimelineTaskDoneAt(String time) {
    return 'Erledigt $time';
  }

  @override
  String relationshipTimelineTaskOverdue(String day) {
    return 'Überfällig seit $day';
  }

  @override
  String get relationshipTimelineThisWeek => 'Diese Woche';

  @override
  String get relationshipTimelineTitle => 'Zeitleiste';

  @override
  String get relationshipTimelineToday => 'Heute';

  @override
  String get relationshipTimelineUpcoming => 'Demnächst';

  @override
  String get relationshipTimelineVoiceNote => 'Sprachnotiz';

  @override
  String get relationshipTimestampToday => 'Heute';

  @override
  String get relationshipTimestampYesterday => 'Gestern';

  @override
  String get relationshipTryAgain => 'Erneut versuchen';

  @override
  String get relationshipTurnOnReminders => 'Erinnerungen einschalten';

  @override
  String get relationshipTurnRemindersOff => 'Erinnerungen ausschalten';

  @override
  String get relationshipUpdateFromContact => 'Aus Kontakt aktualisieren';

  @override
  String get reportTodoAddFailed =>
      'Konnte nicht zur Checkliste hinzugefügt werden';

  @override
  String get reportTodoAddToChecklist => 'Zur Checkliste hinzufügen';

  @override
  String get reportTodoOnChecklist => 'Steht auf der Checkliste';

  @override
  String get researchPromptGenerationCardTitle => 'Recherche-Prompt';

  @override
  String get saveButton => 'Speichern';

  @override
  String get saveButtonLabel => 'Speichern';

  @override
  String get saveFailedRetry =>
      'Das wurde nicht gespeichert — bitte versuch es noch einmal.';

  @override
  String get saveLabel => 'Speichern';

  @override
  String get saveShortcutTooltip => 'Speichern — Strg+S (⌘S auf dem Mac)';

  @override
  String get saveSuccessful => 'Erfolgreich gespeichert';

  @override
  String get searchHint => 'Suchen...';

  @override
  String get searchRelatedByMeaningSection => 'Inhaltlich verwandt';

  @override
  String get searchTasksHint => 'Aufgaben suchen…';

  @override
  String get selectButton => 'Auswählen';

  @override
  String get selectColor => 'Farbe auswählen';

  @override
  String get selectLanguage => 'Sprache auswählen';

  @override
  String get sessionRatingCardLabel => 'Sitzungsbewertung';

  @override
  String get sessionRatingChallengeJustRight => 'Genau richtig';

  @override
  String get sessionRatingChallengeTooEasy => 'Zu einfach';

  @override
  String get sessionRatingChallengeTooHard => 'Zu herausfordernd';

  @override
  String get sessionRatingDifficultyLabel => 'Diese Arbeit fühlte sich an...';

  @override
  String get sessionRatingEditButton => 'Bewertung bearbeiten';

  @override
  String get sessionRatingEnergyQuestion =>
      'Wie energiegeladen hast du dich gefühlt?';

  @override
  String get sessionRatingFocusQuestion => 'Wie fokussiert warst du?';

  @override
  String get sessionRatingNoteHint => 'Kurze Notiz (optional)';

  @override
  String get sessionRatingProductivityQuestion =>
      'Wie produktiv war diese Sitzung?';

  @override
  String get sessionRatingRateAction => 'Sitzung bewerten';

  @override
  String get sessionRatingSaveButton => 'Speichern';

  @override
  String get sessionRatingSaveError =>
      'Bewertung konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get sessionRatingSkipButton => 'Überspringen';

  @override
  String get sessionRatingTitle => 'Sitzung bewerten';

  @override
  String get sessionRatingViewAction => 'Bewertung anzeigen';

  @override
  String get settingsAboutAppInformation => 'App-Informationen';

  @override
  String get settingsAboutAppTagline => 'Dein persönliches Tagebuch';

  @override
  String get settingsAboutBuildType => 'Build-Typ';

  @override
  String get settingsAboutDailyOsPersonalizationTitle =>
      'Daily-OS-Personalisierung';

  @override
  String get settingsAboutDailyOsUserNameHelper =>
      'Wird für die Daily-OS-Begrüßung verwendet und mit deinen Geräten synchronisiert.';

  @override
  String get settingsAboutDailyOsUserNameLabel => 'Dein Name';

  @override
  String get settingsAboutJournalEntries => 'Tagebucheinträge';

  @override
  String get settingsAboutPlatform => 'Plattform';

  @override
  String get settingsAboutTitle => 'Über Lotti';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutYourData => 'Deine Daten';

  @override
  String get settingsAdvancedAboutSubtitle =>
      'Erfahre mehr über die Lotti-Anwendung';

  @override
  String get settingsAdvancedHealthImportSubtitle =>
      'Gesundheitsbezogene Daten aus externen Quellen importieren';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Wartungsaufgaben durchführen, um die Anwendungsleistung zu optimieren';

  @override
  String get settingsAdvancedManualLanguageSubtitle =>
      'Wähle die Sprache, in der das Lotti-Handbuch geöffnet wird';

  @override
  String get settingsAdvancedOutboxSubtitle =>
      'Elemente anzeigen und verwalten, die auf Synchronisierung warten';

  @override
  String get settingsAdvancedSubtitle => 'Erweiterte Einstellungen und Wartung';

  @override
  String get settingsAdvancedTitle => 'Erweiterte Einstellungen';

  @override
  String get settingsAgentsInstancesSubtitle => 'Laufende Agenten';

  @override
  String get settingsAgentsPendingWakesSubtitle => 'Geplante Aufwachzyklen';

  @override
  String get settingsAgentsSoulsSubtitle =>
      'Langlebige Agenten-Persönlichkeiten';

  @override
  String get settingsAgentsTemplatesSubtitle => 'Geteilte Agenten-Vorlagen';

  @override
  String get settingsAiModelsSubtitle =>
      'Modellzeilen und Fähigkeiten je Anbieter';

  @override
  String get settingsAiModelsTitle => 'Modelle';

  @override
  String get settingsAiProfilesSubtitle => 'Anbieter und Modelle';

  @override
  String get settingsAiProfilesTitle => 'Inferenzprofile';

  @override
  String get settingsAiProvidersSubtitle =>
      'Verbundene KI-Anbieter und Schlüssel';

  @override
  String get settingsAiProvidersTitle => 'Anbieter';

  @override
  String get settingsAiSkillsSubtitle => 'Wie der Agent Dokumente schreibt';

  @override
  String get settingsAiSubtitle =>
      'KI-Anbieter, Modelle und Prompts konfigurieren';

  @override
  String get settingsAiTitle => 'KI-Einstellungen';

  @override
  String get settingsAiUsageSubtitle =>
      'Kosten, Energie und CO₂e deiner KI-Aufrufe';

  @override
  String get settingsAiUsageTitle => 'Verbrauch & Impact';

  @override
  String get settingsBeamPageEditModelTitle => 'Modell bearbeiten';

  @override
  String get settingsBeamPageEditProfileTitle => 'Profil bearbeiten';

  @override
  String get settingsCategoriesCreateTitle => 'Kategorie erstellen';

  @override
  String get settingsCategoriesDetailsLabel => 'Kategorie bearbeiten';

  @override
  String get settingsCategoriesEmptyState => 'Noch keine Kategorien';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Erstelle eine Kategorie, um deine Einträge zu organisieren';

  @override
  String get settingsCategoriesErrorLoading =>
      'Fehler beim Laden der Kategorien';

  @override
  String get settingsCategoriesNameLabel => 'Kategoriename';

  @override
  String settingsCategoriesNoMatchQuery(String query) {
    return 'Keine Kategorien stimmen mit \"$query\" überein';
  }

  @override
  String get settingsCategoriesSearchHint => 'Kategorien suchen…';

  @override
  String get settingsCategoriesSubtitle => 'Kategorien mit KI-Einstellungen';

  @override
  String settingsCategoriesTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '$count Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTitle => 'Kategorien';

  @override
  String get settingsCelebrationsChecklistDescription =>
      'Ein Pop und Funken, wenn du einen Eintrag abhakst';

  @override
  String get settingsCelebrationsChecklistTitle => 'Checklisten-Einträge';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Anpassen';

  @override
  String get settingsCelebrationsCustomizeTooltip => 'Diesen Stil anpassen';

  @override
  String get settingsCelebrationsEnabledDescription =>
      'Hauptschalter für alle Abschluss-Effekte. Aus blendet jede Animation aus; Haptik hat ihren eigenen Schalter.';

  @override
  String get settingsCelebrationsEnabledTitle => 'Abschluss-Animationen';

  @override
  String get settingsCelebrationsGroupLook => 'Aussehen';

  @override
  String get settingsCelebrationsGroupMotion => 'Bewegung';

  @override
  String get settingsCelebrationsGroupShape => 'Form';

  @override
  String get settingsCelebrationsHabitsDescription =>
      'Leuchten und Funken, wenn du eine Gewohnheit abschließt';

  @override
  String get settingsCelebrationsHabitsTitle => 'Gewohnheiten';

  @override
  String get settingsCelebrationsHapticsDescription =>
      'Ein kurzes Vibrieren, wenn du etwas abschließt – unabhängig von der Animation.';

  @override
  String get settingsCelebrationsHapticsTitle => 'Abschluss-Haptik';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Mittelabstand';

  @override
  String get settingsCelebrationsKnobCount => 'Partikel';

  @override
  String get settingsCelebrationsKnobDescClearCenter =>
      'Freier Raum in der Mitte';

  @override
  String get settingsCelebrationsKnobDescCount =>
      'Wie viele Partikel herausfliegen';

  @override
  String get settingsCelebrationsKnobDescFallout =>
      'Wie weit Funken herabrieseln';

  @override
  String get settingsCelebrationsKnobDescFanSpread => 'Breite des Fächers';

  @override
  String get settingsCelebrationsKnobDescGlow => 'Stärke des Leuchtens';

  @override
  String get settingsCelebrationsKnobDescGravity =>
      'Wie schnell Partikel fallen';

  @override
  String get settingsCelebrationsKnobDescHalo => 'Stärke des Halos';

  @override
  String get settingsCelebrationsKnobDescInnerRing => 'Größe des inneren Rings';

  @override
  String get settingsCelebrationsKnobDescLaunch =>
      'Verzögerung vor dem Ausbruch';

  @override
  String get settingsCelebrationsKnobDescPop => 'Wann sie platzen';

  @override
  String get settingsCelebrationsKnobDescReach => 'Wie weit Partikel fliegen';

  @override
  String get settingsCelebrationsKnobDescRise => 'Wie hoch Partikel aufsteigen';

  @override
  String get settingsCelebrationsKnobDescSize => 'Wie groß jedes Partikel ist';

  @override
  String get settingsCelebrationsKnobDescSpeedSpread =>
      'Unterschied in der Geschwindigkeit';

  @override
  String get settingsCelebrationsKnobDescSpin =>
      'Wie schnell Teile sich drehen';

  @override
  String get settingsCelebrationsKnobDescSpread => 'Breite des Sprühens';

  @override
  String get settingsCelebrationsKnobDescSway => 'Wie stark Teile schwanken';

  @override
  String get settingsCelebrationsKnobDescSwell => 'Wie stark sie wachsen';

  @override
  String get settingsCelebrationsKnobDescTrail => 'Länge der Spur';

  @override
  String get settingsCelebrationsKnobDescTwinkle =>
      'Wie stark Partikel funkeln';

  @override
  String get settingsCelebrationsKnobDescUpward => 'Wie stark sie aufsteigen';

  @override
  String get settingsCelebrationsKnobDescWobble => 'Wie stark Teile wackeln';

  @override
  String get settingsCelebrationsKnobFallout => 'Niederfall';

  @override
  String get settingsCelebrationsKnobFanSpread => 'Fächerbreite';

  @override
  String get settingsCelebrationsKnobGlow => 'Leuchten';

  @override
  String get settingsCelebrationsKnobGravity => 'Schwerkraft';

  @override
  String get settingsCelebrationsKnobHalo => 'Halo';

  @override
  String get settingsCelebrationsKnobInnerRing => 'Innerer Ring';

  @override
  String get settingsCelebrationsKnobLaunch => 'Startzeit';

  @override
  String get settingsCelebrationsKnobPop => 'Platzpunkt';

  @override
  String get settingsCelebrationsKnobReach => 'Reichweite';

  @override
  String get settingsCelebrationsKnobRise => 'Steighöhe';

  @override
  String get settingsCelebrationsKnobSize => 'Größe';

  @override
  String get settingsCelebrationsKnobSpeedSpread => 'Geschwindigkeitsvariation';

  @override
  String get settingsCelebrationsKnobSpin => 'Drehung';

  @override
  String get settingsCelebrationsKnobSpread => 'Streuwinkel';

  @override
  String get settingsCelebrationsKnobSway => 'Schwanken';

  @override
  String get settingsCelebrationsKnobSwell => 'Anschwellen';

  @override
  String get settingsCelebrationsKnobTrail => 'Schweiflänge';

  @override
  String get settingsCelebrationsKnobTwinkle => 'Funkeln';

  @override
  String get settingsCelebrationsKnobUpward => 'Aufstieg';

  @override
  String get settingsCelebrationsKnobWobble => 'Wackeln';

  @override
  String get settingsCelebrationsPlaygroundHint =>
      'Tippe die markierte Zeile an für eine Vorschau';

  @override
  String get settingsCelebrationsPlaygroundLiveNote =>
      'Änderungen werden sofort überall gespeichert und angewendet';

  @override
  String get settingsCelebrationsPreviewChecklistItem => 'Hak mich ab';

  @override
  String get settingsCelebrationsPreviewDescription =>
      'Tippe ein Element an, um deinen Stil abzuspielen.';

  @override
  String get settingsCelebrationsPreviewDone => 'Erledigt';

  @override
  String get settingsCelebrationsPreviewHabit => 'Gewohnheit';

  @override
  String get settingsCelebrationsPreviewSample1 => 'Morgenspaziergang';

  @override
  String get settingsCelebrationsPreviewSample2 => 'Bericht fertigstellen';

  @override
  String get settingsCelebrationsPreviewSample3 => 'Pflanzen gießen';

  @override
  String get settingsCelebrationsPreviewTitle => 'Ausprobieren';

  @override
  String get settingsCelebrationsReplay => 'Erneut abspielen';

  @override
  String get settingsCelebrationsResetToast =>
      'Stil auf Standard zurückgesetzt';

  @override
  String get settingsCelebrationsResetToDefault => 'Auf Standard zurücksetzen';

  @override
  String get settingsCelebrationsResetUndo => 'Rückgängig';

  @override
  String get settingsCelebrationsSectionDescription =>
      'Eine kleine Feier, wenn du etwas abschließt. Schaltest du eine aus, bleibt der Abschluss samt Haptik erhalten – nur die Animation entfällt.';

  @override
  String get settingsCelebrationsSectionTitle => 'Feiern beim Abschließen';

  @override
  String get settingsCelebrationsStyleDescription =>
      'Tippe eine Karte an, um einen Stil vorzuschauen und auszuwählen.';

  @override
  String get settingsCelebrationsStyleTitle => 'Stil';

  @override
  String get settingsCelebrationsSubtitle => 'Feiern beim Abschließen';

  @override
  String get settingsCelebrationsTasksDescription =>
      'Leuchten und Funken, wenn du eine Aufgabe auf Erledigt setzt';

  @override
  String get settingsCelebrationsTasksTitle => 'Aufgaben';

  @override
  String get settingsCelebrationsTitle => 'Animationen';

  @override
  String get settingsCelebrationsVariantBubbles => 'Blasen';

  @override
  String get settingsCelebrationsVariantCombine => 'Zwei kombinieren';

  @override
  String get settingsCelebrationsVariantCombineDescription =>
      'Jedes Mal zwei zufällige Stile, überlagert';

  @override
  String get settingsCelebrationsVariantConfetti => 'Konfetti';

  @override
  String get settingsCelebrationsVariantEmbers => 'Glut';

  @override
  String get settingsCelebrationsVariantFireworks => 'Feuerwerk';

  @override
  String get settingsCelebrationsVariantRandom => 'Zufällig';

  @override
  String get settingsCelebrationsVariantRandomDescription =>
      'Jedes Mal ein neuer Stil';

  @override
  String get settingsCelebrationsVariantSparks => 'Funken';

  @override
  String get settingsCompanionSubtitle => 'Aussehen, Stimme und Persönlichkeit';

  @override
  String get settingsCompanionTitle => 'Begleitung';

  @override
  String get settingsConflictsTitle => 'Synchronisierungskonflikte';

  @override
  String get settingsDashboardDetailsLabel => 'Dashboard bearbeiten';

  @override
  String get settingsDashboardSaveLabel => 'Speichern';

  @override
  String get settingsDashboardsCreateTitle => 'Dashboard erstellen';

  @override
  String get settingsDashboardsEmptyState => 'Noch keine Dashboards';

  @override
  String get settingsDashboardsEmptyStateHint =>
      'Tippe auf +, um dein erstes Dashboard zu erstellen.';

  @override
  String get settingsDashboardsErrorLoading =>
      'Fehler beim Laden der Dashboards';

  @override
  String settingsDashboardsNoMatchQuery(String query) {
    return 'Keine Dashboards passend zu \"$query\"';
  }

  @override
  String get settingsDashboardsSearchHint => 'Dashboards durchsuchen…';

  @override
  String get settingsDashboardsSubtitle => 'Deine Dashboard-Ansichten anpassen';

  @override
  String get settingsDashboardsTitle => 'Dashboards';

  @override
  String settingsDefinitionCreatedAt(String timestamp) {
    return 'Erstellt am $timestamp';
  }

  @override
  String get settingsDefinitionsSubtitle =>
      'Gewohnheiten, Kategorien, Labels, Dashboards und Messgrößen';

  @override
  String get settingsDefinitionsTitle => 'Definitionen';

  @override
  String settingsDefinitionUpdatedAt(String timestamp) {
    return 'Zuletzt geändert am $timestamp';
  }

  @override
  String get settingsFlagsEmptySearch => 'Keine Flags entsprechen deiner Suche';

  @override
  String get settingsFlagsEmptySearchSectionsHint =>
      'Du suchst Gewohnheiten, Projekte oder Daily OS? Die findest du unter Einstellungen → Bereiche.';

  @override
  String get settingsFlagsGroupAdvanced => 'ERWEITERT & EXPERIMENTELL';

  @override
  String get settingsFlagsGroupPreferences => 'PERSÖNLICHE EINSTELLUNGEN';

  @override
  String get settingsFlagsSearchHint => 'Flags durchsuchen';

  @override
  String get settingsFlagsSubtitle =>
      'Feature-Flags und Optionen konfigurieren';

  @override
  String get settingsFlagsTitle => 'Konfigurationsflags';

  @override
  String get settingsGitHubSubtitle =>
      'Dein Token, um Pull-Requests mit Aufgaben zu verknüpfen';

  @override
  String get settingsGitHubTitle => 'GitHub';

  @override
  String get settingsHabitsCreateTitle => 'Gewohnheit erstellen';

  @override
  String get settingsHabitsDeleteTooltip => 'Gewohnheit löschen';

  @override
  String get settingsHabitsDescriptionLabel => 'Beschreibung (optional)';

  @override
  String get settingsHabitsEmptyState => 'Noch keine Gewohnheiten';

  @override
  String get settingsHabitsEmptyStateHint =>
      'Tippe auf +, um deine erste Gewohnheit zu erstellen.';

  @override
  String get settingsHabitsErrorLoading => 'Fehler beim Laden der Gewohnheiten';

  @override
  String get settingsHabitsNameLabel => 'Name der Gewohnheit';

  @override
  String settingsHabitsNoMatchQuery(String query) {
    return 'Keine Gewohnheiten passend zu \"$query\"';
  }

  @override
  String get settingsHabitsPrivateLabel => 'Privat: ';

  @override
  String get settingsHabitsSaveLabel => 'Speichern';

  @override
  String get settingsHabitsSearchHint => 'Gewohnheiten durchsuchen…';

  @override
  String get settingsHabitsSubtitle =>
      'Deine Gewohnheiten und Routinen verwalten';

  @override
  String get settingsHabitsTitle => 'Gewohnheiten';

  @override
  String get settingsHealthImportAccessHint =>
      'Einige Daten konnten nicht gelesen werden. Wenn du Lottis Zugriff in den Health-Datenschutzeinstellungen deines Geräts deaktiviert hast, kann Lotti ihn nicht erneut anfordern – schalte ihn dort wieder ein.';

  @override
  String get settingsHealthImportActivity => 'Aktivität';

  @override
  String get settingsHealthImportActivityDescription =>
      'Schritte, Stockwerke und Gehstrecke';

  @override
  String get settingsHealthImportAll => 'Alles importieren';

  @override
  String get settingsHealthImportBloodPressure => 'Blutdruck';

  @override
  String get settingsHealthImportBloodPressureDescription =>
      'Systolische und diastolische Werte';

  @override
  String get settingsHealthImportBodyMeasurement => 'Körpermaße';

  @override
  String get settingsHealthImportBodyMeasurementDescription =>
      'Gewicht, Körperfett, BMI und Größe';

  @override
  String get settingsHealthImportDataSectionTitle => 'Zu importierende Daten';

  @override
  String get settingsHealthImportFromDate => 'Start';

  @override
  String get settingsHealthImportHeartRate => 'Herzfrequenz';

  @override
  String get settingsHealthImportHeartRateDescription =>
      'Ruhepuls, Gehpuls und Variabilität';

  @override
  String get settingsHealthImportOpenSettings => 'Einstellungen öffnen';

  @override
  String settingsHealthImportQuickRange(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Letzte $days Tage',
      one: 'Letzter Tag',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportRangeSectionTitle => 'Zeitraum';

  @override
  String get settingsHealthImportSleep => 'Schlaf';

  @override
  String get settingsHealthImportSleepDescription =>
      'Bettzeit und Schlafphasen';

  @override
  String get settingsHealthImportStatusFailed =>
      'Import fehlgeschlagen – sieh in die Logs';

  @override
  String settingsHealthImportStatusImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Werte importiert',
      one: '1 Wert importiert',
      zero: 'Keine neuen Werte',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportStatusNoDataOrAccess =>
      'Keine Daten – prüfe Lottis Zugriff in deiner Health-App';

  @override
  String get settingsHealthImportStatusPermissionDenied =>
      'Zugriff verweigert – erlaube Lotti den Zugriff in deiner Health-App';

  @override
  String get settingsHealthImportStatusRunning => 'Wird importiert …';

  @override
  String get settingsHealthImportStatusUnsupportedType =>
      'Dieser Datentyp wird nicht mehr unterstützt';

  @override
  String get settingsHealthImportSubtitle =>
      'Aus Apple Health oder Health Connect importieren';

  @override
  String get settingsHealthImportTitle => 'Gesundheitsdatenimport';

  @override
  String get settingsHealthImportToDate => 'Ende';

  @override
  String get settingsHealthImportUnavailable =>
      'Gesundheitsdaten gibt es nur unter iOS und Android';

  @override
  String get settingsHealthImportWorkout => 'Trainings';

  @override
  String get settingsHealthImportWorkoutDescription =>
      'Trainings mit Strecke und verbrauchter Energie';

  @override
  String get settingsKeyboardShortcutsSubtitle =>
      'Lerne die Tastenkombinationen für schnellere Navigation und Bearbeitung am Desktop kennen';

  @override
  String get settingsKeyboardShortcutsTitle => 'Tastaturkurzbefehle';

  @override
  String get settingsLabelsCategoriesAdd => 'Kategorie hinzufügen';

  @override
  String get settingsLabelsCategoriesHeading => 'Anwendbare Kategorien';

  @override
  String get settingsLabelsCategoriesNone => 'Gilt für alle Kategorien';

  @override
  String get settingsLabelsCategoriesRemoveTooltip => 'Entfernen';

  @override
  String get settingsLabelsColorHeading => 'Farbe';

  @override
  String get settingsLabelsColorSubheading => 'Schnellauswahl';

  @override
  String get settingsLabelsCreateTitle => 'Label erstellen';

  @override
  String get settingsLabelsDeleteConfirmAction => 'Löschen';

  @override
  String settingsLabelsDeleteConfirmMessage(Object labelName) {
    return 'Möchtest du das Label \"$labelName\" wirklich löschen? Aufgaben mit diesem Label verlieren die Zuordnung.';
  }

  @override
  String get settingsLabelsDeleteConfirmTitle => 'Label löschen';

  @override
  String settingsLabelsDeleteSuccess(Object labelName) {
    return 'Label \"$labelName\" wurde gelöscht';
  }

  @override
  String get settingsLabelsDescriptionHint =>
      'Erkläre, wann dieses Label verwendet werden soll';

  @override
  String get settingsLabelsDescriptionLabel => 'Beschreibung (optional)';

  @override
  String get settingsLabelsEditTitle => 'Label bearbeiten';

  @override
  String get settingsLabelsEmptyState => 'Noch keine Labels';

  @override
  String get settingsLabelsEmptyStateHint =>
      'Tippe auf +, um dein erstes Label zu erstellen.';

  @override
  String get settingsLabelsErrorLoading =>
      'Labels konnten nicht geladen werden';

  @override
  String get settingsLabelsNameHint => 'Fehler, Release-Blocker, Sync…';

  @override
  String get settingsLabelsNameLabel => 'Labelname';

  @override
  String settingsLabelsNoMatchCreate(String query) {
    return 'Label \"$query\" erstellen';
  }

  @override
  String settingsLabelsNoMatchQuery(String query) {
    return 'Keine Labels passend zu \"$query\"';
  }

  @override
  String get settingsLabelsPrivateDescription =>
      'Nur sichtbar, wenn private Einträge angezeigt werden';

  @override
  String get settingsLabelsPrivateTitle => 'Privat';

  @override
  String get settingsLabelsSearchHint => 'Labels durchsuchen…';

  @override
  String get settingsLabelsSubtitle =>
      'Aufgaben mit farbigen Labels organisieren';

  @override
  String get settingsLabelsTitle => 'Labels';

  @override
  String settingsLabelsUsageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get settingsLoggingDomainsSubtitle =>
      'Steuere, welche Bereiche ins Protokoll schreiben';

  @override
  String get settingsLoggingDomainsTitle => 'Protokoll-Bereiche';

  @override
  String get settingsLoggingGlobalToggle => 'Protokollierung aktivieren';

  @override
  String get settingsLoggingGlobalToggleSubtitle =>
      'Hauptschalter für die gesamte Protokollierung';

  @override
  String get settingsLoggingSlowQueries => 'Langsame Datenbankabfragen';

  @override
  String get settingsLoggingSlowQueriesSubtitle =>
      'Langsame Abfragen werden in slow_queries-YYYY-MM-DD.log geschrieben';

  @override
  String get settingsMaintenanceOnboardingAnimationGallerySubtitle =>
      'Vergleiche Begrüßungsanimationen und die Verbindungsseite live (Debug)';

  @override
  String get settingsMaintenanceOnboardingAnimationGalleryTitle =>
      'Onboarding-Animationsgalerie';

  @override
  String get settingsMaintenanceOnboardingWelcomeSubtitle =>
      'Vorschau der FTUE-Begrüßung und Anbieter-Kacheln (Debug)';

  @override
  String get settingsMaintenanceOnboardingWelcomeTitle =>
      'Onboarding-Begrüßung anzeigen';

  @override
  String get settingsMaintenanceTitle => 'Wartung';

  @override
  String get settingsManualLanguageCzechTitle => 'Tschechisch';

  @override
  String get settingsManualLanguageDanishTitle => 'Dänisch';

  @override
  String get settingsManualLanguageDutchTitle => 'Niederländisch';

  @override
  String get settingsManualLanguageEnglishTitle => 'Englisch';

  @override
  String get settingsManualLanguageFollowSystemSubtitle =>
      'Verwende die Sprache deines Geräts in Lotti und im Handbuch, wenn sie unterstützt wird; andernfalls Englisch.';

  @override
  String get settingsManualLanguageFollowSystemTitle =>
      'Systemsprache verwenden';

  @override
  String get settingsManualLanguageFrenchTitle => 'Französisch';

  @override
  String get settingsManualLanguageGermanTitle => 'Deutsch';

  @override
  String get settingsManualLanguageItalianTitle => 'Italienisch';

  @override
  String get settingsManualLanguagePortugueseTitle => 'Portugiesisch';

  @override
  String get settingsManualLanguageRomanianTitle => 'Rumänisch';

  @override
  String get settingsManualLanguageSpanishTitle => 'Spanisch';

  @override
  String get settingsManualLanguageSwedishTitle => 'Schwedisch';

  @override
  String get settingsManualLanguageTitle => 'Sprache';

  @override
  String get settingsMatrixAcceptVerificationLabel =>
      'Anderes Gerät zeigt Emojis, fortfahren';

  @override
  String get settingsMatrixCancel => 'Abbrechen';

  @override
  String get settingsMatrixContinueVerificationLabel =>
      'Auf anderem Gerät akzeptieren, um fortzufahren';

  @override
  String get settingsMatrixDiagnosticCopied =>
      'Diagnoseinfos in die Zwischenablage kopiert';

  @override
  String get settingsMatrixDiagnosticCopyButton => 'In Zwischenablage kopieren';

  @override
  String get settingsMatrixDiagnosticDialogTitle => 'Sync-Diagnoseinfos';

  @override
  String get settingsMatrixDiagnosticShowButton => 'Technische Details';

  @override
  String get settingsMatrixLastUpdated => 'Zuletzt aktualisiert:';

  @override
  String get settingsMatrixMaintenanceSubtitle =>
      'Matrix-Wartung und Wiederherstellung';

  @override
  String get settingsMatrixMaintenanceTitle => 'Wartung';

  @override
  String get settingsMatrixMetrics => 'Sync-Metriken';

  @override
  String get settingsMatrixNextPage => 'Nächste Seite';

  @override
  String get settingsMatrixPreviousPage => 'Vorherige Seite';

  @override
  String get settingsMatrixSentMessagesLabel => 'Gesendete Nachrichten:';

  @override
  String settingsMatrixSentMessageType(String eventType) {
    return 'Gesendet ($eventType)';
  }

  @override
  String get settingsMatrixStartVerificationLabel => 'Verifizierung starten';

  @override
  String get settingsMatrixStatsTitle => 'Matrix-Statistiken';

  @override
  String get settingsMatrixTitle => 'Synchronisierungseinstellungen';

  @override
  String get settingsMatrixVerificationCancelledLabel =>
      'Auf anderem Gerät abgebrochen...';

  @override
  String get settingsMatrixVerificationSuccessConfirm => 'Verstanden';

  @override
  String get settingsMatrixVerifyLabel => 'Verifizieren';

  @override
  String get settingsMeasurableAggregationHelper =>
      'Wie die Einträge eines Tages in Diagrammen zusammengefasst werden';

  @override
  String get settingsMeasurableAggregationLabel => 'Standard-Aggregation';

  @override
  String get settingsMeasurableChoiceAdd => 'Auswahl hinzufügen';

  @override
  String settingsMeasurableChoiceArchive(String title) {
    return '$title archivieren';
  }

  @override
  String get settingsMeasurableChoiceNameHint => 'Name der Auswahl';

  @override
  String get settingsMeasurableChoiceNameRequired =>
      'Gib dieser Auswahl einen Namen';

  @override
  String settingsMeasurableChoiceReorder(String title) {
    return '$title verschieben';
  }

  @override
  String settingsMeasurableChoiceRestore(String title) {
    return '$title wiederherstellen';
  }

  @override
  String get settingsMeasurableChoicesArchivedDescription =>
      'Beim Erfassen ausgeblendet; Einträge, die sie verwendet haben, zeigen weiterhin ihren Namen.';

  @override
  String get settingsMeasurableChoicesArchivedTitle =>
      'Archivierte Auswahlmöglichkeiten';

  @override
  String get settingsMeasurableChoicesDescription =>
      'Beim Erfassen wählst du eine davon. Du kannst sie jederzeit umbenennen oder neu anordnen – bereits erfasste Einträge behalten ihre Auswahl.';

  @override
  String get settingsMeasurableChoicesRequired =>
      'Füge mindestens eine Auswahl hinzu';

  @override
  String get settingsMeasurableChoicesTitle => 'Auswahlmöglichkeiten';

  @override
  String get settingsMeasurableDeleteTooltip => 'Messgröße löschen';

  @override
  String get settingsMeasurableDescriptionLabel => 'Beschreibung (optional)';

  @override
  String get settingsMeasurableDetailsLabel => 'Messgröße bearbeiten';

  @override
  String get settingsMeasurableNameLabel => 'Name der Messgröße';

  @override
  String get settingsMeasurablePrivateLabel => 'Privat: ';

  @override
  String get settingsMeasurableSaveLabel => 'Speichern';

  @override
  String get settingsMeasurablesCreateTitle => 'Messgröße erstellen';

  @override
  String get settingsMeasurablesEmptyState => 'Noch keine Messgrößen';

  @override
  String get settingsMeasurablesEmptyStateHint =>
      'Messgrößen sind Werte, die du über die Zeit verfolgst — Gewicht, Wasser, Schritte oder eine Auswahl wie „wie ausgeruht du bist“.';

  @override
  String get settingsMeasurablesErrorLoading =>
      'Fehler beim Laden der Messgrößen';

  @override
  String settingsMeasurablesNoMatchQuery(String query) {
    return 'Keine Messgrößen passend zu \"$query\"';
  }

  @override
  String get settingsMeasurablesSearchHint => 'Messgrößen durchsuchen…';

  @override
  String get settingsMeasurablesSubtitle => 'Messbare Datentypen konfigurieren';

  @override
  String get settingsMeasurablesTitle => 'Messgrößen';

  @override
  String get settingsMeasurableUnitLabel => 'Einheitenabkürzung (optional)';

  @override
  String get settingsMeasurableValueKindChoice => 'Auswahl';

  @override
  String get settingsMeasurableValueKindHelper =>
      'Eine Zahl mit Einheit oder eine der Auswahlmöglichkeiten, die du festlegst';

  @override
  String get settingsMeasurableValueKindLabel => 'Erfasst als';

  @override
  String get settingsMeasurableValueKindNumber => 'Zahl';

  @override
  String get settingsNotificationsAgentCopyDescription =>
      'Ein Ziel- oder Kontakt-Hinweis übernimmt die Worte des Agenten-Banners statt einer festen Zeile. Er kann Details nennen und erscheint auf dem Sperrbildschirm.';

  @override
  String get settingsNotificationsAgentCopyTitle =>
      'Hinweise in den Worten des Agenten';

  @override
  String get settingsNotificationsAllowTitle => 'Benachrichtigungen erlauben';

  @override
  String get settingsNotificationsBadgeDescription =>
      'Zeigt auf dem App-Symbol, wie viele Aufgaben in Arbeit sind.';

  @override
  String get settingsNotificationsBadgeTitle =>
      'Aufgabenzahl auf dem App-Symbol';

  @override
  String get settingsNotificationsCheckInRemindersDescription =>
      'Wenn es Zeit ist, dich bei jemandem zu melden.';

  @override
  String get settingsNotificationsCheckInRemindersTitle =>
      'Kontakt-Erinnerungen';

  @override
  String get settingsNotificationsExplanation =>
      'Hinweise kommen über die Benachrichtigungen deines Geräts. Wähle, was dir eine Benachrichtigung wert ist. Alles außer Gewohnheits-Erinnerungen landet auch in der Glocke in Lotti.';

  @override
  String get settingsNotificationsGoalAlertsDescription =>
      'Wenn ein Ziel vom Kurs abkommt.';

  @override
  String get settingsNotificationsGoalAlertsTitle => 'Ziel-Hinweise';

  @override
  String get settingsNotificationsHabitAutoCompletionsDescription =>
      'Wenn Lotti eine Gewohnheit anhand deiner Daten für dich abhakt.';

  @override
  String get settingsNotificationsHabitAutoCompletionsTitle =>
      'Automatisch abgehakte Gewohnheiten';

  @override
  String get settingsNotificationsHabitRemindersDescription =>
      'Zu der Uhrzeit, die du bei einer Gewohnheit eingestellt hast.';

  @override
  String get settingsNotificationsHabitRemindersTitle =>
      'Gewohnheits-Erinnerungen';

  @override
  String get settingsNotificationsKindsHeading => 'Benachrichtige mich bei';

  @override
  String get settingsNotificationsKindsNote =>
      'Eine Art auszuschalten stoppt nur ihre Hinweise. Ihre Einträge erscheinen weiterhin in der Glocke – außer Gewohnheits-Erinnerungen, die dort keinen Eintrag haben.';

  @override
  String get settingsNotificationsSubtitle =>
      'Welche Hinweise dich als Benachrichtigung erreichen';

  @override
  String get settingsNotificationsSyncConflictsDescription =>
      'Wenn ein Eintrag auf zwei Geräten bearbeitet wurde und deine Prüfung braucht.';

  @override
  String get settingsNotificationsSyncConflictsTitle => 'Sync-Konflikte';

  @override
  String get settingsNotificationsTaskSuggestionsDescription =>
      'Wenn ein Agent Vorschläge zu einer Aufgabe hat oder eine Aufgabe überfällig ist.';

  @override
  String get settingsNotificationsTaskSuggestionsTitle => 'Aufgabenvorschläge';

  @override
  String get settingsNotificationsTitle => 'Benachrichtigungen';

  @override
  String get settingsNotificationsWordingHeading => 'Wortlaut';

  @override
  String get settingsOnboardingActionSubtitle =>
      'Öffne den Willkommens-Ablauf erneut – verbinde dein KI-Gehirn und erstelle eine Aufgabe';

  @override
  String get settingsOnboardingMetricsSubtitle =>
      'FTUE-Funnel – Installation, Aktivierung, Bindung (Debug)';

  @override
  String get settingsOnboardingMetricsTitle => 'Onboarding-Metriken';

  @override
  String get settingsOnboardingReplayTitle => 'Onboarding wiederholen';

  @override
  String get settingsOnboardingStartTitle => 'Onboarding starten';

  @override
  String get settingsOnboardingStatusActivated =>
      'Du hast deine erste KI-Aufgabe erstellt';

  @override
  String get settingsOnboardingStatusLoading => 'Wird geladen…';

  @override
  String get settingsOnboardingStatusNotActivated => 'Noch nicht gestartet';

  @override
  String get settingsOnboardingStatusTitle => 'Status';

  @override
  String get settingsOnboardingSubtitle =>
      'Den Willkommens-Ablauf jederzeit erneut anzeigen';

  @override
  String get settingsOnboardingTestResetConfirm => 'Zurücksetzen';

  @override
  String get settingsOnboardingTestResetConfirmQuestion =>
      'Onboarding-Hinweisverlauf und Metriken löschen? Bestehende Daily-OS-Pläne bleiben erhalten. Nutze daher ein neues Profil, um den vollständigen ersten Daily-OS-Durchlauf zu testen.';

  @override
  String get settingsOnboardingTestResetSubtitle =>
      'Löscht Hinweisverlauf und Metriken; bestehende Daily-OS-Pläne bleiben erhalten (Debug)';

  @override
  String get settingsOnboardingTestResetTitle =>
      'Onboarding-Teststatus zurücksetzen';

  @override
  String get settingsOnboardingTitle => 'Onboarding';

  @override
  String get settingsOptionsTitle => 'Optionen';

  @override
  String get settingsPreferencesSubtitle =>
      'Farbschema, Animationen, Benachrichtigungen, Sprachausgabe und Tastenkürzel';

  @override
  String get settingsPreferencesTitle => 'Persönliche Einstellungen';

  @override
  String get settingsResetGeminiConfirm => 'Zurücksetzen';

  @override
  String get settingsResetGeminiConfirmQuestion =>
      'Der Gemini-Einrichtungsdialog wird erneut angezeigt. Fortfahren?';

  @override
  String get settingsResetGeminiSubtitle =>
      'Den Gemini-KI-Einrichtungsdialog erneut anzeigen';

  @override
  String get settingsResetGeminiTitle =>
      'Gemini-Einrichtungsdialog zurücksetzen';

  @override
  String get settingsResetHintsConfirm => 'Bestätigen';

  @override
  String get settingsResetHintsConfirmQuestion =>
      'In-App-Hinweise in der gesamten App zurücksetzen?';

  @override
  String settingsResetHintsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hinweise zurückgesetzt',
      one: 'Einen Hinweis zurückgesetzt',
      zero: 'Keine Hinweise zurückgesetzt',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetHintsSubtitle =>
      'Einmalige Tipps und Einführungshinweise löschen';

  @override
  String get settingsResetHintsTitle => 'In-App-Hinweise zurücksetzen';

  @override
  String get settingsSaveFailedToast =>
      'Deine Änderungen konnten nicht gespeichert werden';

  @override
  String get settingsSectionsIntro =>
      'Jeder Bereich, den du einschaltest, bekommt seinen eigenen Platz in der Navigation. Ausschalten blendet ihn nur aus – nichts von dem, was du erfasst hast, wird gelöscht.';

  @override
  String get settingsSectionsSubtitle =>
      'Wähle, welche Teile von Lotti du nutzt';

  @override
  String get settingsSectionsTitle => 'Bereiche';

  @override
  String get settingsSpeechDictionaryAllCategories => 'Alle Kategorien';

  @override
  String get settingsSpeechDictionaryCategoriesChoose => 'Kategorien wählen';

  @override
  String get settingsSpeechDictionaryCategoriesDescription =>
      'Verwende diesen Begriff nur für Aufnahmen in diesen Kategorien, damit Spezialwörter nicht in fremde Transkripte rutschen. Ohne Auswahl gilt er überall.';

  @override
  String get settingsSpeechDictionaryCategoriesHeading => 'Kategorien';

  @override
  String get settingsSpeechDictionaryCreateTitle => 'Begriff hinzufügen';

  @override
  String settingsSpeechDictionaryDeleteConfirmMessage(String term) {
    return '„$term“ wird nicht mehr zur Korrektur von Transkripten verwendet.';
  }

  @override
  String get settingsSpeechDictionaryDeleteConfirmTitle => 'Begriff löschen';

  @override
  String settingsSpeechDictionaryDeleteSuccess(String term) {
    return 'Begriff „$term“ gelöscht';
  }

  @override
  String get settingsSpeechDictionaryEditTitle => 'Begriff bearbeiten';

  @override
  String get settingsSpeechDictionaryEmptyState => 'Noch keine Begriffe';

  @override
  String get settingsSpeechDictionaryEmptyStateHint =>
      'Füge Namen, Orte und Fachbegriffe hinzu, die die Spracherkennung falsch schreibt.';

  @override
  String get settingsSpeechDictionaryErrorEmpty => 'Gib einen Begriff ein';

  @override
  String get settingsSpeechDictionaryErrorLoading =>
      'Das Wörterbuch konnte nicht geladen werden';

  @override
  String get settingsSpeechDictionaryMisheardDescription =>
      'Schreibweisen, als die dieser Begriff oft herauskommt, durch Semikolons getrennt. Sie helfen dem Korrekturschritt, ihn zu erkennen – entschieden wird weiterhin nach Kontext.';

  @override
  String get settingsSpeechDictionaryMisheardHeading => 'Verhört als';

  @override
  String get settingsSpeechDictionaryMisheardHint =>
      'Cuban Eddies; Cooper Netties';

  @override
  String settingsSpeechDictionaryNoMatchCreate(String query) {
    return '„$query“ hinzufügen';
  }

  @override
  String settingsSpeechDictionaryNoMatchQuery(String query) {
    return 'Keine Begriffe passen zu „$query“';
  }

  @override
  String get settingsSpeechDictionarySearchHint => 'Begriffe durchsuchen…';

  @override
  String get settingsSpeechDictionarySubtitle =>
      'Namen, Orte und Fachbegriffe für die Transkription';

  @override
  String get settingsSpeechDictionaryTermHint => 'Kubernetes';

  @override
  String get settingsSpeechDictionaryTermLabel => 'Begriff';

  @override
  String get settingsSpeechDictionaryTitle => 'Sprachwörterbuch';

  @override
  String get settingsSpeechSubtitle => 'Stimme und Vorlesen';

  @override
  String get settingsSpeechTitle => 'Sprache';

  @override
  String get settingsSyncConflictsSubtitle => 'Sync-Konflikte auflösen';

  @override
  String get settingsSyncNodeProfileCapabilitiesEmpty =>
      'Keine erkannt — der Auto-Trigger für synchronisierte Audio-Inferenz zielt nicht auf dieses Gerät.';

  @override
  String get settingsSyncNodeProfileCapabilitiesLabel =>
      'Erkannte KI-Fähigkeiten';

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
      'Wird auf deinen anderen Geräten angezeigt, wenn du auswählst, an welches du ein Profil verknüpfst.';

  @override
  String get settingsSyncNodeProfileDisplayNameLabel =>
      'Anzeigename des Geräts';

  @override
  String get settingsSyncNodeProfileKnownNodesEmpty =>
      'Noch keine anderen Geräte haben ein Profil veröffentlicht.';

  @override
  String get settingsSyncNodeProfileKnownNodesTitle => 'Bekannte Sync-Geräte';

  @override
  String get settingsSyncNodeProfileSaveButton => 'Speichern';

  @override
  String get settingsSyncNodeProfileSubtitle => 'Gerätename und Fähigkeiten';

  @override
  String get settingsSyncNodeProfileTitle => 'Dieses Gerät';

  @override
  String get settingsSyncOutboxTitle => 'Sync-Postausgang';

  @override
  String get settingsSyncStatsSubtitle => 'Sync-Pipeline-Metriken überprüfen';

  @override
  String get settingsSyncSubtitle =>
      'Synchronisierung konfigurieren und Statistiken anzeigen';

  @override
  String get settingsSystemHealthSubtitle =>
      'Aktuelle Logs analysieren und einen teilbaren Bericht kopieren';

  @override
  String get settingsSystemHealthTitle => 'Systemzustand';

  @override
  String get settingsThemingAutomatic => 'Automatisch';

  @override
  String get settingsThemingDark => 'Dunkles Erscheinungsbild';

  @override
  String get settingsThemingLight => 'Helles Erscheinungsbild';

  @override
  String get settingsThemingSubtitle =>
      'App-Erscheinungsbild und Themes anpassen';

  @override
  String get settingsThemingTitle => 'Farbschema';

  @override
  String get settingsTreeCategoryEmptyBody =>
      'Wähle links eine Unter-Einstellung aus.';

  @override
  String get settingsTreeEmptyStateBody =>
      'Wähle links einen Bereich aus, um zu beginnen.';

  @override
  String get settingsTreeResizeHandleLabel => 'Einstellungsbaum anpassen';

  @override
  String get settingsTreeRootCrumb => 'Einstellungen';

  @override
  String get settingsWhatsNewSubtitle =>
      'Sieh dir die neuesten Neuigkeiten und Funktionen an';

  @override
  String get settingsWhatsNewTitle => 'Was gibt\'s Neues';

  @override
  String get settingsYearInSpaceSubtitle =>
      'Flieg in 3D durch dein letztes Jahr';

  @override
  String get sherpaAllFamilies => 'Alle Familien';

  @override
  String sherpaCatalogMatches(int count, int total) {
    return '$count von $total Modellen';
  }

  @override
  String sherpaDeleteModel(String model) {
    return '$model von diesem Gerät entfernen';
  }

  @override
  String get sherpaDownloadAction => 'Herunterladen';

  @override
  String sherpaDownloadModel(String model) {
    return '$model herunterladen';
  }

  @override
  String get sherpaInstalledModelsTitle => 'Installierte Modelle';

  @override
  String get sherpaInstallingModel => 'Modell wird installiert';

  @override
  String get sherpaLanguageCantonese => 'Kantonesisch';

  @override
  String get sherpaModelCatalogTitle => 'Modellkatalog';

  @override
  String get sherpaModelConfigurationError =>
      'Das Modell wurde heruntergeladen, aber seine Konfiguration konnte nicht gespeichert werden.';

  @override
  String get sherpaModelError =>
      'Modellaktion fehlgeschlagen. Versuch es erneut.';

  @override
  String get sherpaModelFamily => 'Modellfamilie';

  @override
  String get sherpaModelInstalled => 'Heruntergeladen';

  @override
  String get sherpaModelNotInstalled =>
      'Lade ein Modell auf dieses Gerät herunter';

  @override
  String sherpaModelSizeGB(String size) {
    return '$size GB · Mehrsprachig';
  }

  @override
  String sherpaModelSizeMB(String size) {
    return '$size MB · Mehrsprachig';
  }

  @override
  String get sherpaProviderDescription =>
      'Transkribiere auf diesem Gerät ohne Server. Lade ein Modell herunter und wähle es dann in deinem Inferenzprofil aus.';

  @override
  String get sidebarActiveSectionTitle => 'Aktivität';

  @override
  String get sidebarActivityCollapseTooltip => 'Aktivität einklappen';

  @override
  String get sidebarActivityExpandTooltip => 'Aktivität ausklappen';

  @override
  String get sidebarAudioRecordingStatusLabel => 'Aufnahme';

  @override
  String get sidebarRunningTimerLabel => 'Laufender Timer';

  @override
  String get sidebarRunningTimerStopTooltip => 'Timer stoppen';

  @override
  String get sidebarTimerStatusLabel => 'Timer';

  @override
  String get sidebarToggleCollapseLabel => 'Seitenleiste einklappen';

  @override
  String get sidebarToggleExpandLabel => 'Seitenleiste ausklappen';

  @override
  String sidebarWakesActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktiv',
      one: '1 aktiv',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesCancelTooltip => 'Agent abbrechen';

  @override
  String get sidebarWakesHeader => 'Agenten';

  @override
  String get sidebarWakesNow => 'jetzt';

  @override
  String get sidebarWakesOpenList => 'Liste öffnen';

  @override
  String get sidebarWakesOpenTask => 'Aufgabe öffnen';

  @override
  String sidebarWakesQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count in Warteschlange',
      one: '1 in Warteschlange',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesQueuedLabel => 'In Warteschlange';

  @override
  String get sidebarWakesWorkingLabel => 'Arbeitet';

  @override
  String get skillsSectionTitle => 'Skills';

  @override
  String get socialImportAddFile => 'Weitere Datei hinzufügen';

  @override
  String get socialImportAnother => 'Weiteren Export importieren';

  @override
  String get socialImportBrokenBody =>
      'Dieses Gerät konnte eine Datei nicht speichern. Prüf, ob genug Speicherplatz frei ist, und mach dann weiter. Nichts wird doppelt importiert.';

  @override
  String get socialImportBrokenTitle => 'Der Import wurde unterbrochen';

  @override
  String get socialImportCanLeave =>
      'Du kannst diese Seite verlassen. Der Import läuft weiter.';

  @override
  String get socialImportCategory => 'Kategorie (optional)';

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

    return 'Beiträge pro Jahr, $from bis $to. Die meisten $year: $countString.';
  }

  @override
  String get socialImportChooseFiles => 'ZIP-Dateien wählen';

  @override
  String get socialImportChooseOther => 'Andere Datei wählen';

  @override
  String get socialImportCityCredit => 'Städtenamen: GeoNames, CC BY 4.0';

  @override
  String get socialImportDamagedBody =>
      'Vielleicht ist der Download unvollständig. Lade den Export noch einmal herunter und wähle dann die neue Datei.';

  @override
  String get socialImportDamagedTitle => 'Diese Datei ist nicht lesbar';

  @override
  String socialImportDeletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Beiträge, die du gelöscht hast, bleiben gelöscht.',
      one: '1 Beitrag, den du gelöscht hast, bleibt gelöscht.',
    );
    return '$_temp0';
  }

  @override
  String get socialImportDeleteZips =>
      'Du kannst die ZIP-Dateien jetzt löschen. Lotti hat eigene Kopien der Fotos und Videos.';

  @override
  String get socialImportDoneBody => 'Jetzt in deiner Timeline.';

  @override
  String socialImportFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Einträge konnten nicht gespeichert werden',
      one: '1 Eintrag konnte nicht gespeichert werden',
    );
    return '$_temp0';
  }

  @override
  String get socialImportFilesTitle => '2. Füg die Dateien hier hinzu';

  @override
  String get socialImportGoOn => 'Weitermachen';

  @override
  String get socialImportGoToBeginning => 'Zum Anfang gehen';

  @override
  String get socialImportHtmlBody =>
      'Lotti kann nur das JSON-Format lesen. Fordere den Export noch einmal an und wähle JSON als Format.';

  @override
  String get socialImportHtmlTitle => 'Dieser Export ist in HTML';

  @override
  String socialImportJoined(String date) {
    return 'Du bist seit dem $date dabei. Das wird der Anfang deiner Timeline.';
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
          '$countString Beiträge sind schon da. Deine Notizen, Fotos und Änderungen daran bleiben, wie sie sind.',
      one: '1 Beitrag ist schon da. Deine Notizen, Fotos und Änderungen daran bleiben, wie sie sind.',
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
      other: '$countString Elemente konnten nicht importiert werden',
      one: '1 Element konnte nicht importiert werden',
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
      other: '$countString Beiträge zeigen ihre Likes',
      one: '1 Beitrag zeigt seine Likes',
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
      other: '$countString Fotos oder Videos sind nicht im Export',
      one: '1 Foto oder Video ist nicht im Export',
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
      other: '$countString neue Beiträge',
      one: '1 neuer Beitrag',
    );
    return '$_temp0';
  }

  @override
  String get socialImportNothingNew => 'Alles aus diesem Export ist schon da';

  @override
  String get socialImportPartBody =>
      'Die Beiträge erwähnen sie, aber sie sind nicht in diesen Dateien. Wahrscheinlich kam dein Export in mehreren Teilen. Füg die anderen hinzu oder importiere ohne sie.';

  @override
  String socialImportPartTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Fotos und Videos fehlen',
      one: '1 Foto oder Video fehlt',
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
      other: '$countString Fotos',
      one: '1 Foto',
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
      other: '$countString Beiträge haben einen Ort',
      one: '1 Beitrag hat einen Ort',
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
      other: '$countString Beiträge',
      one: '1 Beitrag',
    );
    return '$_temp0';
  }

  @override
  String get socialImportPrivacy =>
      'Die Dateien werden auf diesem Gerät gelesen. Importierte Beiträge werden dann wie alle deine Einträge mit deinen eigenen Geräten synchronisiert. Sie gehen an keine KI.';

  @override
  String socialImportProgress(int total, String year) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'von $totalString. Gerade bei $year.';
  }

  @override
  String get socialImportReading => 'Dein Export wird gelesen …';

  @override
  String get socialImportShowInLogbook => 'Im Logbuch zeigen';

  @override
  String socialImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Beiträge importieren',
      one: '1 Beitrag importieren',
    );
    return '$_temp0';
  }

  @override
  String get socialImportStep1Body =>
      'Deine Informationen und Berechtigungen, dann deine Informationen exportieren.';

  @override
  String get socialImportStep1Title => 'Kontenübersicht öffnen';

  @override
  String get socialImportStep2Body =>
      'Wähle bei Instagram auch deine Storys. Das HTML-Format kann nicht gelesen werden.';

  @override
  String get socialImportStep2Title => 'Beiträge wählen, und JSON als Format';

  @override
  String get socialImportStep3Body =>
      'Das kann Stunden oder Tage dauern. Lade dann die ZIP-Dateien herunter.';

  @override
  String get socialImportStep3Title => 'Auf die E-Mail warten';

  @override
  String get socialImportStepsTitle =>
      '1. Hol dir deinen Export von Facebook oder Instagram';

  @override
  String get socialImportStop => 'Import stoppen';

  @override
  String socialImportStoppedBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Noch offen: $countString. Nichts wird doppelt importiert, du kannst also jederzeit weitermachen.';
  }

  @override
  String get socialImportStopping => 'Wird gestoppt …';

  @override
  String socialImportStoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Im Export sind $countString Storys',
      one: 'Im Export ist 1 Story',
    );
    return '$_temp0';
  }

  @override
  String get socialImportSubtitle => 'Hol alte Beiträge in deine Timeline';

  @override
  String get socialImportTitle => 'Social Media importieren';

  @override
  String socialImportUndated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Beiträge haben kein Datum',
      one: '1 Beitrag hat kein Datum',
    );
    return '$_temp0';
  }

  @override
  String get socialImportUnknownBody =>
      'Das sieht nicht nach einem Export von Facebook, Instagram oder X aus. Prüf, ob du die richtige Datei gewählt hast.';

  @override
  String get socialImportUnknownTitle => 'Keine Beiträge gefunden';

  @override
  String socialImportUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Fotos oder Videos sind nicht lesbar',
      one: '1 Foto oder Video ist nicht lesbar',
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
      other: '$countString Videos',
      one: '1 Video',
    );
    return '$_temp0';
  }

  @override
  String get socialImportXStep1Body =>
      'Dein Account, dann Ein Archiv deiner Daten herunterladen.';

  @override
  String get socialImportXStep1Title => 'Einstellungen und Datenschutz öffnen';

  @override
  String get socialImportXStep2Body =>
      'X fragt nach deinem Passwort und schickt dir vielleicht einen Code.';

  @override
  String get socialImportXStep2Title =>
      'Bestätigen, dass du es bist, und das Archiv anfordern';

  @override
  String get socialImportXStep3Body =>
      'X schickt eine E-Mail und eine Mitteilung, wenn das Archiv fertig ist. Das kann einen Tag oder länger dauern. Lade dann die ZIP-Datei herunter.';

  @override
  String get socialImportXStep3Title => 'Auf die Nachricht warten';

  @override
  String get socialImportXStepsTitle => 'Oder hol dir dein Archiv von X';

  @override
  String get socialImportYourFiles => 'Deine Dateien';

  @override
  String get socialPostAddLikes => 'Likes hinzufügen';

  @override
  String socialPostJoined(String platform) {
    return 'Du bist jetzt bei $platform';
  }

  @override
  String socialPostLikes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Likes',
      one: '1 Like',
    );
    return '$_temp0';
  }

  @override
  String get socialPostLikesHint =>
      'Alle Reaktionen zusammen. Lass es leer, wenn du es nicht weißt.';

  @override
  String get socialPostLikesInvalid => 'Gib eine ganze Zahl ein.';

  @override
  String get socialPostLikesTitle => 'Likes';

  @override
  String socialPostStory(String platform) {
    return '$platform-Story';
  }

  @override
  String socialPostWith(String names) {
    return 'mit $names';
  }

  @override
  String get speechLanguageAfrikaans => 'Afrikaans';

  @override
  String get speechLanguageAlbanian => 'Albanisch';

  @override
  String get speechLanguageAmharic => 'Amharisch';

  @override
  String get speechLanguageArmenian => 'Armenisch';

  @override
  String get speechLanguageAssamese => 'Assamesisch';

  @override
  String get speechLanguageAzerbaijani => 'Aserbaidschanisch';

  @override
  String get speechLanguageBashkir => 'Baschkirisch';

  @override
  String get speechLanguageBelarusian => 'Belarussisch';

  @override
  String get speechLanguageBosnian => 'Bosnisch';

  @override
  String get speechLanguageBurmese => 'Birmanisch';

  @override
  String get speechLanguageChineseSimplified => 'Chinesisch (vereinfacht)';

  @override
  String get speechLanguageChineseTraditional => 'Chinesisch (traditionell)';

  @override
  String get speechLanguageGeorgian => 'Georgisch';

  @override
  String get speechLanguageGujarati => 'Gujarati';

  @override
  String get speechLanguageIcelandic => 'Isländisch';

  @override
  String get speechLanguageKannada => 'Kannada';

  @override
  String get speechLanguageKazakh => 'Kasachisch';

  @override
  String get speechLanguageKhmer => 'Khmer';

  @override
  String get speechLanguageKurdishKurmanji => 'Kurdisch (Kurmancî)';

  @override
  String get speechLanguageKurdishSorani => 'Kurdisch (Soranî)';

  @override
  String get speechLanguageKyrgyz => 'Kirgisisch';

  @override
  String get speechLanguageLao => 'Laotisch';

  @override
  String get speechLanguageMacedonian => 'Mazedonisch';

  @override
  String get speechLanguageMalay => 'Malaiisch';

  @override
  String get speechLanguageMalayalam => 'Malayalam';

  @override
  String get speechLanguageMarathi => 'Marathi';

  @override
  String get speechLanguageMongolian => 'Mongolisch';

  @override
  String get speechLanguageNorwegianBokmal => 'Norwegisch (Bokmål)';

  @override
  String get speechLanguageNorwegianNynorsk => 'Norwegisch (Nynorsk)';

  @override
  String get speechLanguageOdia => 'Oriya';

  @override
  String get speechLanguagePersian => 'Persisch';

  @override
  String get speechLanguagePunjabi => 'Punjabi';

  @override
  String get speechLanguageSerbianCyrillic => 'Serbisch (Kyrillisch)';

  @override
  String get speechLanguageSerbianLatin => 'Serbisch (Lateinisch)';

  @override
  String get speechLanguageSinhala => 'Singhalesisch';

  @override
  String get speechLanguageTajik => 'Tadschikisch';

  @override
  String get speechLanguageTamil => 'Tamil';

  @override
  String get speechLanguageTatar => 'Tatarisch';

  @override
  String get speechLanguageTelugu => 'Telugu';

  @override
  String get speechLanguageTurkmen => 'Turkmenisch';

  @override
  String get speechLanguageUrdu => 'Urdu';

  @override
  String get speechLanguageUzbekCyrillic => 'Usbekisch (Kyrillisch)';

  @override
  String get speechLanguageUzbekLatin => 'Usbekisch (Lateinisch)';

  @override
  String get speechModalSelectLanguage => 'Sprache auswählen';

  @override
  String get speechModalTitle => 'Spracherkennung';

  @override
  String get speechNoAudioRecorded =>
      'Es wurde kein Audio aufgenommen. Versuch es noch einmal.';

  @override
  String get speechSettingsAutoPrepareChatAudio =>
      'Chat-Audio automatisch vorbereiten';

  @override
  String get speechSettingsChatAudioDescription =>
      'Bereite neue Chat-Antworten auf diesem Gerät vor, damit die Wiedergabe früher startet. Audio wird erst abgespielt, wenn du auf Wiedergabe tippst.';

  @override
  String get speechSettingsChatAudioLabel => 'Chat-Audio';

  @override
  String speechSettingsCloudVoiceChanged(String language, String voice) {
    return 'Stimme für $language: $voice';
  }

  @override
  String get speechSettingsCloudVoiceChosenTag => 'Deine Wahl';

  @override
  String speechSettingsCloudVoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stimmen',
      one: '1 Stimme',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCloudVoiceDefaultTag => 'Standard';

  @override
  String speechSettingsCloudVoiceInUse(String voice) {
    return 'In Verwendung: $voice';
  }

  @override
  String speechSettingsCloudVoiceListen(String voice) {
    return '$voice anhören';
  }

  @override
  String get speechSettingsCloudVoicePickerHint =>
      'Tippe auf eine Stimme, um sie zu hören und zu verwenden.';

  @override
  String get speechSettingsCloudVoicePreviousTag => 'Vorherige';

  @override
  String get speechSettingsCloudVoiceSample =>
      'Hallo! So klinge ich, wenn ich dir deine Zusammenfassungen vorlese.';

  @override
  String get speechSettingsCloudVoicesDescription =>
      'Jede Sprache wird mit der gezeigten Stimme vorgelesen. Tippe, um sie zu hören oder zu ändern.';

  @override
  String get speechSettingsCloudVoicesFewerLanguages => 'Weniger Sprachen';

  @override
  String speechSettingsCloudVoiceSheetTitle(String language) {
    return 'Stimme: $language';
  }

  @override
  String get speechSettingsCloudVoicesLabel => 'Cloud-Stimmen';

  @override
  String get speechSettingsCloudVoicesLoading => 'Stimmen werden geladen';

  @override
  String get speechSettingsCloudVoicesNone =>
      'Vorlesen nutzt die Stimme auf dem Gerät. Für eine Cloud-Stimme wähle ein Vorlese-Modell in einem Inferenzprofil.';

  @override
  String speechSettingsCloudVoicesOtherLanguages(int count) {
    return 'Andere Sprachen ($count)';
  }

  @override
  String get speechSettingsCloudVoicesRetry => 'Erneut versuchen';

  @override
  String get speechSettingsCloudVoicesUnavailable =>
      'Die Stimmen konnten nicht geladen werden. Prüfe die Verbindung und den API-Schlüssel des Anbieters.';

  @override
  String speechSettingsCloudVoicesWithChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mit mehreren Stimmen zur Wahl',
      one: '1 mit mehreren Stimmen zur Wahl',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCoachSoundDescription =>
      'Bei den Fragen zu einem neuen Ziel und bei „Ziele durchgehen“ stellt dein Coach jede Frage laut. Das ist der Schalter „Ton“ oben in einer Sitzung.';

  @override
  String get speechSettingsCoachSoundLabel => 'Coach-Sitzungen';

  @override
  String get speechSettingsCoachSoundTitle =>
      'Fragen einer Sitzung laut stellen';

  @override
  String get speechSettingsModelDescription => 'Lokales Sprachmodell';

  @override
  String speechSettingsModelDownloadSize(String size) {
    return '$size · wird einmal geladen, wenn du zum ersten Mal vorlesen lässt';
  }

  @override
  String get speechSettingsModelLabel => 'Modell';

  @override
  String get speechSettingsRecommendedBadge => 'Empfohlen';

  @override
  String get speechSettingsSpeedDescription =>
      'Wie schnell Zusammenfassungen vorgelesen werden';

  @override
  String get speechSettingsSpeedLabel => 'Lesegeschwindigkeit';

  @override
  String get speechSettingsVoiceDescription => 'Für Profile ohne Cloud-Stimme';

  @override
  String get speechSettingsVoiceLabel => 'Stimme auf dem Gerät';

  @override
  String get speechVoiceGenderFemale => 'Weiblich';

  @override
  String get speechVoiceGenderMale => 'Männlich';

  @override
  String get speechVoicePreviewTooltip => 'Stimme anhören';

  @override
  String get spotifyImportAccountDataBody =>
      'Die Kontodaten (Account data) umfassen nur das letzte Jahr. Fordere bei Spotify den erweiterten Streamingverlauf (Extended streaming history) an.';

  @override
  String get spotifyImportAccountDataTitle => 'Das ist das andere Paket';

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

    return 'Wiedergaben pro Jahr, $from bis $to. Die meisten in $year: $countString.';
  }

  @override
  String spotifyImportCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Wiedergaben',
      one: '1 Wiedergabe',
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
          '$countString Wiedergaben, die du gelöscht hast, bleiben gelöscht.',
      one: '1 Wiedergabe, die du gelöscht hast, bleibt gelöscht.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportDone =>
      'Du findest sie auf der Tagesseite. Das Logbuch zeigt sie, wenn du in seinem Filter Musik wählst.';

  @override
  String get spotifyImportFrom => 'Beginnen mit';

  @override
  String spotifyImportKnown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Wiedergaben sind schon hier.',
      one: '1 Wiedergabe ist schon hier.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportPrivacy =>
      'Die Dateien werden auf diesem Gerät gelesen. Sie enthalten auch IP-Adressen, Geräte und Länder, die nicht in deine Einträge kommen. Die Songs werden dann wie alle deine Einträge mit deinen eigenen Geräten synchronisiert. Sie gehen an keine KI.';

  @override
  String spotifyImportShort(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Wiedergaben unter 30 Sekunden werden ausgelassen.',
      one: '1 Wiedergabe unter 30 Sekunden wird ausgelassen.',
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
      other: '$countString Wiedergaben importieren',
      one: '1 Wiedergabe importieren',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportStep1Body =>
      'Melde dich an und scrolle zum Herunterladen deiner Daten.';

  @override
  String get spotifyImportStep1Title => 'Öffne spotify.com/account/privacy';

  @override
  String get spotifyImportStep2Body =>
      'Er umfasst alle deine Jahre bei Spotify. Die Kontodaten (Account data) umfassen nur das letzte.';

  @override
  String get spotifyImportStep2Title =>
      'Wähle den erweiterten Streamingverlauf (Extended streaming history)';

  @override
  String get spotifyImportStepsTitle => '1. Hol dir deinen Verlauf von Spotify';

  @override
  String get spotifyImportSubtitle => 'Behalte die Songs, die du gehört hast';

  @override
  String get spotifyImportTitle => 'Spotify-Verlauf importieren';

  @override
  String get spotifyImportUnknownBody =>
      'Wähle die ZIP-Datei, die Spotify von deinem erweiterten Streamingverlauf (Extended streaming history) erstellt hat.';

  @override
  String get spotifyImportUnknownTitle => 'Das ist kein Spotify-Verlauf';

  @override
  String spotifyImportUnnamed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString Wiedergaben mit fehlenden Angaben werden ausgelassen.',
      one: '1 Wiedergabe mit fehlenden Angaben wird ausgelassen.',
    );
    return '$_temp0';
  }

  @override
  String get surveyBackButton => 'Zurück';

  @override
  String get surveyCancelConfirmation => 'Umfrage abbrechen?';

  @override
  String get surveyChooseOneOption => 'Wähle eine Option';

  @override
  String get surveyChooseOneOrMoreOptions => 'Wähle eine oder mehrere Optionen';

  @override
  String get surveyDiscardConfirmation => 'Ergebnisse verwerfen und beenden?';

  @override
  String get surveyInputNumberValidation => 'Gib eine Zahl ein';

  @override
  String get surveyNextButton => 'Weiter';

  @override
  String get surveyNoButton => 'Nein';

  @override
  String get surveyProgressOf => 'von';

  @override
  String get surveyTapToAnswer => 'Zum Antworten tippen';

  @override
  String get surveyValueAnd => 'und';

  @override
  String get surveyValueBetween => 'Muss zwischen liegen';

  @override
  String get surveyYesButton => 'Ja';

  @override
  String get syncAddDeviceAction => 'Gerät hinzufügen';

  @override
  String get syncAddDeviceConnected =>
      'Das neue Gerät ist beigetreten – schließe vor dem Senden die Emoji-Verifizierung ab.';

  @override
  String get syncAddDeviceCopyCode => 'Kopplungscode kopieren';

  @override
  String get syncAddDeviceGenerateFailed =>
      'Der Kopplungscode konnte nicht erstellt werden. Versuche es erneut.';

  @override
  String get syncAddDeviceHideCode => 'Kopplungscode ausblenden';

  @override
  String get syncAddDeviceIntro =>
      'Installiere Lotti dort, öffne Einstellungen → Sync-Einstellungen → Geräte und wähle „Sync einrichten“.';

  @override
  String get syncAddDeviceRevealCode => 'Kopplungscode als Text anzeigen';

  @override
  String get syncAddDeviceRosterError =>
      'Es konnte nicht geprüft werden, ob das neue Gerät beigetreten ist.';

  @override
  String get syncAddDeviceSecurityNote =>
      'Dieser Code ist ein Schlüssel zu deinem Konto — zeig ihn nur deinem eigenen neuen Gerät.';

  @override
  String get syncAddDeviceSendMessages => 'Nachrichtenverlauf senden';

  @override
  String get syncAddDeviceSendSettings => 'Einstellungen senden';

  @override
  String get syncAddDeviceSendSettingsReady =>
      'Neues Gerät verifiziert – bereit zum Senden.';

  @override
  String get syncAddDeviceStepScanTitle => 'Auf dem neuen Gerät scannen';

  @override
  String get syncAddDeviceTimelineJoined =>
      'Beigetreten — bestätige die Emoji auf beiden Bildschirmen';

  @override
  String get syncAddDeviceTimelineVerified =>
      'Verifiziert — bereit zur Übergabe';

  @override
  String get syncAddDeviceTimelineWaiting => 'Warten auf das neue Gerät …';

  @override
  String get syncAddDeviceUnavailable =>
      'Richte Sync auf diesem Gerät ein, bevor du ein weiteres hinzufügst.';

  @override
  String get syncAddDeviceUnlockHint =>
      'Wird nach dem Emoji-Abgleich freigeschaltet — vorher könnte das neue Gerät sie ohnehin nicht entschlüsseln.';

  @override
  String get syncCredentialsEditDetails => 'Zugangsdaten bearbeiten';

  @override
  String get syncCredentialsErrorConfigurationFailed =>
      'Angemeldet, aber der Sync-Raum konnte nicht erstellt werden. Versuch es nochmal; wenn es weiter fehlschlägt, prüf, ob das Konto Räume erstellen darf.';

  @override
  String get syncCredentialsErrorHomeserver =>
      'Gib den Server als Webadresse ein, die mit https:// beginnt.';

  @override
  String get syncCredentialsErrorLoginFailed =>
      'Der Server hat diese Zugangsdaten nicht akzeptiert. Prüf Serveradresse, Matrix-ID und Passwort und versuch es dann nochmal.';

  @override
  String get syncCredentialsErrorPassword => 'Gib das Passwort des Kontos ein.';

  @override
  String get syncCredentialsErrorUser =>
      'Gib deine vollständige Matrix-ID ein, etwa @name:example.com.';

  @override
  String get syncCredentialsFailedTitle =>
      'Diese Anmeldung hat nicht funktioniert';

  @override
  String get syncCredentialsHidePassword => 'Passwort verbergen';

  @override
  String get syncCredentialsHomeserverHint => 'https://matrix.example.com';

  @override
  String get syncCredentialsHomeserverLabel => 'Serveradresse';

  @override
  String get syncCredentialsIntro =>
      'Lotti meldet sich an und erstellt in diesem Konto einen verschlüsselten Sync-Raum. Nimm ein Konto, das nur für Sync da ist — keins, mit dem du chattest.';

  @override
  String get syncCredentialsKeptOnDevice =>
      'Dein Passwort bleibt im sicheren Speicher dieses Geräts, und Lotti ändert es nie. Nur der Server, den du eingibst, sieht es — und die Pairing-Codes, die du später für deine eigenen Geräte erstellst: Sie enthalten es, damit auch diese sich anmelden können.';

  @override
  String get syncCredentialsPasswordLabel => 'Passwort';

  @override
  String get syncCredentialsShowPassword => 'Passwort anzeigen';

  @override
  String get syncCredentialsSubmit => 'Anmelden und Sync einrichten';

  @override
  String get syncCredentialsTitle => 'Mit deinem Matrix-Konto anmelden';

  @override
  String get syncCredentialsUsePairingCode =>
      'Du hast einen Pairing-Code? Dann nimm den';

  @override
  String get syncCredentialsUserHint => '@name:example.com';

  @override
  String get syncCredentialsUserLabel => 'Matrix-ID';

  @override
  String get syncDeleteConfigConfirm => 'Sync beenden';

  @override
  String get syncDeleteConfigQuestion => 'Sync auf diesem Gerät beenden?';

  @override
  String get syncDeviceRemovalInProgress => 'Gerät wird entfernt …';

  @override
  String syncDevicesCount(num count, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Geräte auf $server',
      one: '1 Gerät auf $server',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesJustJoined(String deviceName) {
    return '$deviceName ist gerade beigetreten und verifiziert';
  }

  @override
  String get syncDevicesJustJoinedHint =>
      'Übergib ihm jetzt deine Einstellungen und deinen Nachrichtenverlauf.';

  @override
  String get syncDevicesKeylessHint =>
      'Die Kopplung wurde nie abgeschlossen — das Gerät kann nur entfernt werden.';

  @override
  String syncDevicesLastSeen(String date) {
    return 'Zuletzt gesehen $date';
  }

  @override
  String get syncDevicesLoadFailed =>
      'Die Geräteliste konnte nicht geladen werden.';

  @override
  String get syncDevicesOnlyThisDevice =>
      'Keine anderen Geräte sind angemeldet.';

  @override
  String syncDevicesPaired(String date) {
    return 'Gekoppelt am $date';
  }

  @override
  String syncDevicesPausedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count nicht verifizierte Geräte können neue Einträge nicht lesen — lösche oder verifiziere sie unten.',
      one: '1 nicht verifiziertes Gerät kann neue Einträge nicht lesen — lösche oder verifiziere es unten.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerDeleteOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count nicht verifizierte Geräte können neue Einträge nicht lesen — lösche sie unten.',
      one: '1 nicht verifiziertes Gerät kann neue Einträge nicht lesen — lösche es unten.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerVerifyOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count nicht verifizierte Geräte können neue Einträge nicht lesen — verifiziere sie unten.',
      one: '1 nicht verifiziertes Gerät kann neue Einträge nicht lesen — verifiziere es unten.',
    );
    return '$_temp0';
  }

  @override
  String get syncDevicesStaleHint => 'Wahrscheinlich nicht mehr in Gebrauch';

  @override
  String get syncDevicesSyncResumed =>
      'Jedes gekoppelte Gerät kann deine Einträge wieder lesen.';

  @override
  String get syncDevicesThisDeviceChip => 'Dieses Gerät';

  @override
  String get syncDevicesUnverifiedChip => 'Nicht verifiziert';

  @override
  String get syncDevicesVerifiedChip => 'Verifiziert';

  @override
  String get syncDisconnectExplanation =>
      'Deine Einträge bleiben auf diesem Gerät. Es wird vom Sync-Konto abgemeldet und braucht einen neuen Kopplungscode, um wieder zu synchronisieren. Deine anderen Geräte sind nicht betroffen.';

  @override
  String get syncDisconnectFailed =>
      'Die Synchronisierung dieses Geräts konnte nicht beendet werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get syncEntitiesConfirm => 'Sync starten';

  @override
  String get syncEntitiesMessage =>
      'Wähle die Daten, die du synchronisieren möchtest.';

  @override
  String get syncEntitiesSuccessDescription =>
      'Alles ist auf dem neuesten Stand.';

  @override
  String get syncEntitiesSuccessTitle => 'Synchronisierung abgeschlossen';

  @override
  String get syncHealthSubtitle =>
      'Prüf, ob deine Geräte dieselben Daten haben';

  @override
  String get syncHealthTitle => 'Sync-Zustand';

  @override
  String syncListCountSummary(String label, int itemCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount Elemente',
      one: '1 Element',
      zero: '0 Elemente',
    );
    return '$label · $_temp0';
  }

  @override
  String get syncListPayloadKindLabel => 'Nutzlast';

  @override
  String get syncListUnknownPayload => 'Unbekannte Nutzlast';

  @override
  String get syncManageSubscription => 'Abo verwalten';

  @override
  String get syncManageSubscriptionFailed =>
      'Die Abo-Seite konnte nicht geöffnet werden. Versuch es später noch einmal.';

  @override
  String get syncNotLoggedInToast => 'Sync ist nicht angemeldet';

  @override
  String get syncPairBack => 'Zurück';

  @override
  String get syncPairCameraDenied =>
      'Lotti braucht Kamerazugriff zum Scannen. Erlaube ihn in den Systemeinstellungen oder gib den Code manuell ein.';

  @override
  String get syncPairCameraRetry => 'Kamera erneut versuchen';

  @override
  String get syncPairCheckAgain => 'Erneut prüfen';

  @override
  String get syncPairCheckCode =>
      'Das neue Gerät zeigt denselben Code, bevor es sich verbindet — vergleiche beide.';

  @override
  String get syncPairCheckCodeLabel => 'Prüfcode';

  @override
  String get syncPairClipboardEmpty =>
      'Nichts zum Einfügen. Kopiere zuerst den Kopplungscode auf deinem anderen Gerät.';

  @override
  String get syncPairClipboardUnavailable =>
      'Die Zwischenablage konnte nicht gelesen werden. Füge den Code direkt in das Feld ein.';

  @override
  String get syncPairConnectButton => 'Die Codes stimmen überein — verbinden';

  @override
  String get syncPairDiscardCode => 'Sie stimmen nicht überein';

  @override
  String get syncPairedFirstDeviceBody =>
      'Es ist das erste Gerät auf deinem Konto. Füge jederzeit ein weiteres hinzu — alles, was du hier schreibst, wartet dann darauf.';

  @override
  String get syncPairedFirstDeviceTitle =>
      'Die Synchronisierung ist auf diesem Gerät eingerichtet';

  @override
  String get syncPairedSettingsStep =>
      'Kategorien, Gewohnheiten, Dashboards und KI-Einrichtung — kommen nach dem Emoji-Abgleich von deinem anderen Gerät.';

  @override
  String get syncPairedSettingsStepFallback =>
      'Falls du ihn geschlossen hast, öffne auf dem anderen Gerät Einstellungen → Synchronisierungseinstellungen → Wartung, führe die Einstellungssynchronisierung aus und wähle danach Nachrichtenverlauf.';

  @override
  String get syncPairedSettingsStepTitle => 'Deine Einstellungen empfangen';

  @override
  String get syncPairedStepsLeft =>
      'Noch zwei Schritte, bis dieses Gerät dein Tagebuch lesen kann.';

  @override
  String get syncPairedVerifyFallback =>
      'Noch keine Emojis? Prüfe erneut – oder öffne Geräte und starte die Prüfung dort.';

  @override
  String get syncPairedVerifyStep =>
      'Beide Geräte zeigen gleich sieben Emoji. Bis sie übereinstimmen, sieht dieses Gerät nur verschlüsselte Daten.';

  @override
  String get syncPairedVerifyStepDone =>
      'Emojis stimmen überein – dieses Gerät kann deine Einträge lesen';

  @override
  String get syncPairedVerifyStepTitle => 'Emoji bestätigen';

  @override
  String get syncPairedVerifyWaiting =>
      'Warte darauf, dass die Emojis erscheinen…';

  @override
  String get syncPairEnterManually => 'Code stattdessen einfügen';

  @override
  String get syncPairEnterNewCode => 'Neuen Code eingeben';

  @override
  String get syncPairErrorMalformed =>
      'Das sieht nicht nach einem Kopplungscode aus. Prüfe, ob du ihn vollständig kopiert hast – drücke auf dem anderen Gerät erneut Kopplungscode kopieren.';

  @override
  String get syncPairErrorVersion =>
      'Dieser Code stammt aus einer anderen Lotti-Version. Aktualisiere beide Geräte und versuche es erneut.';

  @override
  String get syncPairFirstDeviceHint =>
      'Es gibt noch kein anderes Gerät zum Kopieren — dein erster Code kommt aus dem Provisionierungs-Werkzeug deines Sync-Servers.';

  @override
  String get syncPairFirstDeviceHintWithAccount =>
      'Es gibt noch kein anderes Gerät zum Kopieren. Dein erster Code kommt aus dem Provisionierungs-Werkzeug deines Sync-Servers — oder du lässt den Code weg und meldest dich mit einem Matrix-Konto an.';

  @override
  String get syncPairFirstDeviceTitle => 'Richtest du dein erstes Gerät ein?';

  @override
  String get syncPairGoToDevices => 'Zu Geräte';

  @override
  String get syncPairMismatchWarning =>
      'Unterschiedliche Codes bedeuten: Dieser stammt nicht von deinem Gerät. Verbinde dich nicht — hol dir einen frischen Code von deinem eigenen Gerät.';

  @override
  String get syncPairOnlyOwnCode =>
      'Der Code ist ein Schlüssel zu deinem Konto. Verwende nur einen von deinem eigenen Gerät — mit dem Code einer anderen Person geht alles, was du schreibst, an sie.';

  @override
  String get syncPairOpenManual => 'Anleitung für das erste Gerät öffnen';

  @override
  String get syncPairPasteTitle => 'Kopplungscode einfügen';

  @override
  String get syncPairRetryThisCode => 'Diesen Code erneut versuchen';

  @override
  String get syncPairReviewIntro =>
      'Dein anderes Gerät zeigt unter seinem QR-Code einen Prüfcode. Er muss genau so lauten:';

  @override
  String get syncPairReviewTitle => 'Vergleiche, bevor du dich verbindest';

  @override
  String get syncPairSameCodeQuestion =>
      'Derselbe Code auf beiden Bildschirmen?';

  @override
  String get syncPairScanHint =>
      'Richte die Kamera auf den QR-Code unter „Gerät hinzufügen“ auf deinem anderen Gerät.';

  @override
  String get syncPairScanLink =>
      'Kamera zur Hand? Scanne stattdessen den QR-Code';

  @override
  String get syncPairScannerRejected =>
      'Das ist der Code, den du abgelehnt hast. Scanne den Code, den dein eigenes Gerät anzeigt, oder füge ihn unten ein.';

  @override
  String get syncPairScanTitle => 'Pairing-Code scannen';

  @override
  String get syncPairShowEmoji => 'Emoji anzeigen';

  @override
  String get syncPairSignInWithAccount => 'Mit einem Matrix-Konto anmelden';

  @override
  String get syncPairWhereToFind =>
      'Er ist auf deinem anderen Gerät unter „Gerät hinzufügen“ — dort kopieren, hier einfügen.';

  @override
  String get syncPayloadAgentBundle => 'Agent-Bündel';

  @override
  String get syncPayloadAgentEntity => 'Agent-Entität';

  @override
  String get syncPayloadAgentLink => 'Agent-Link';

  @override
  String get syncPayloadAgentWakeCoordination =>
      'Koordination von Agentenläufen';

  @override
  String get syncPayloadAiConfig => 'KI-Konfiguration';

  @override
  String get syncPayloadAiConfigDelete => 'KI-Konfiguration löschen';

  @override
  String get syncPayloadBackfillRequest => 'Nachfüllanfrage';

  @override
  String get syncPayloadBackfillResponse => 'Nachfüllantwort';

  @override
  String get syncPayloadCompanionCustomization => 'Aussehen der Begleitung';

  @override
  String get syncPayloadConfigFlag => 'Konfigurationsflag';

  @override
  String get syncPayloadConsumptionEvent => 'KI-Verbrauch';

  @override
  String get syncPayloadDailyOsUserName => 'Daily-OS-Name';

  @override
  String get syncPayloadDeepBackfillInventory =>
      'Bestandsliste zum tiefen Nachfüllen';

  @override
  String get syncPayloadDeepBackfillRequest => 'Anfrage zum tiefen Nachfüllen';

  @override
  String get syncPayloadEmbeddingVectors => 'Einbettungsvektoren';

  @override
  String get syncPayloadEntityDefinition => 'Entitätsdefinition';

  @override
  String get syncPayloadEntryLink => 'Eintragsverknüpfung';

  @override
  String get syncPayloadGitHubAccount => 'GitHub-Konto';

  @override
  String get syncPayloadJournalEntity => 'Journaleintrag';

  @override
  String get syncPayloadMediaRequest => 'Medienanfrage';

  @override
  String get syncPayloadNotification => 'Hinweis';

  @override
  String get syncPayloadNotificationStateUpdate =>
      'Hinweisstatus-Aktualisierung';

  @override
  String get syncPayloadOutboxBundle => 'Outbox-Bündel';

  @override
  String get syncPayloadSavedTaskFilter => 'Gespeicherter Aufgabenfilter';

  @override
  String get syncPayloadSavedTaskFilterDelete =>
      'Gespeicherter Aufgabenfilter gelöscht';

  @override
  String get syncPayloadSyncNodeProfile => 'Sync-Knoten-Profil';

  @override
  String get syncPayloadThemingSelection => 'Designauswahl';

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
    return 'Posteingang: $count';
  }

  @override
  String syncQueueOutgoingSemanticLabel(int count) {
    return 'Postausgang: $count';
  }

  @override
  String syncReauthExplanation(String deviceName) {
    return 'Der Sync-Server hat das gespeicherte Passwort nicht akzeptiert. Gib das aktuelle Passwort deines Sync-Kontos ein, um $deviceName zu entfernen.';
  }

  @override
  String get syncReauthInvalidPassword =>
      'Dieses Passwort hat nicht funktioniert. Prüf es und versuch es noch einmal.';

  @override
  String get syncReauthPasswordLabel => 'Passwort des Sync-Kontos';

  @override
  String get syncReauthTitle => 'Bist du das?';

  @override
  String get syncSetupCta => 'Sync einrichten';

  @override
  String get syncSetupEmptyFootnote =>
      'Läuft auf deinem eigenen Sync-Server · nichts verlässt deine Geräte unverschlüsselt';

  @override
  String get syncSetupEmptyFootnoteHosted =>
      'Dein eigener Sync-Server oder Lotti Sync · nichts verlässt deine Geräte unverschlüsselt';

  @override
  String get syncSetupEmptyHint =>
      'Dein Tagebuch auf jedem deiner Geräte. Ende-zu-Ende-verschlüsselt, nur zwischen deinen Geräten — ohne Cloud-Konto.';

  @override
  String get syncSetupEmptyTitle => 'Geräte synchronisieren';

  @override
  String get syncSetupUseAccountLink =>
      'Stattdessen mit einem Matrix-Konto anmelden';

  @override
  String get syncStepAiSettings => 'KI-Einstellungen';

  @override
  String get syncStepCategories => 'Kategorien';

  @override
  String get syncStepDashboards => 'Dashboards';

  @override
  String get syncStepHabits => 'Gewohnheiten';

  @override
  String get syncStepLabels => 'Labels';

  @override
  String get syncStepMeasurables => 'Messgrößen';

  @override
  String get syncStepPreferences => 'Design, Begrüßung und Schalter';

  @override
  String get syncStepSavedTaskFilters => 'Gespeicherte Aufgabenfilter';

  @override
  String get syncStepSpeechDictionary => 'Sprachwörterbuch';

  @override
  String get syncSubscribeAnnual => 'Jährlich abonnieren';

  @override
  String get syncSubscribeAwaiting =>
      'Schließ die Zahlung in deinem Browser ab. Sobald sie eingegangen ist, geht es hier von selbst weiter.';

  @override
  String get syncSubscribeClaiming =>
      'Zahlung eingegangen. Dein Sync-Konto wird eingerichtet …';

  @override
  String get syncSubscribeEntry => 'Lotti Sync holen';

  @override
  String get syncSubscribeErrorAlreadySetUp =>
      'Das Konto dieses Abos ist schon eingerichtet. Füg dieses Gerät von einem deiner Geräte hinzu, das bereits synchronisiert.';

  @override
  String get syncSubscribeErrorBrowser =>
      'Für die Bezahlung konnte kein Browser geöffnet werden.';

  @override
  String get syncSubscribeErrorInvalidBundle =>
      'Diese App hat das Konto abgelehnt, das dein Abo geliefert hat. Aktualisier Lotti und versuch es noch einmal.';

  @override
  String get syncSubscribeErrorOffline =>
      'Lotti Sync ist nicht erreichbar. Prüf deine Verbindung und versuch es noch einmal.';

  @override
  String get syncSubscribeErrorService =>
      'Lotti Sync konnte das gerade nicht abschließen. Versuch es in ein paar Minuten noch einmal.';

  @override
  String get syncSubscribeExpired =>
      'Diese Bezahlseite ist abgelaufen, bevor bezahlt wurde. Wähl einen Tarif, um neu zu starten.';

  @override
  String get syncSubscribeFootnote =>
      'Bezahlt per Karte oder PayPal über Paddle, unseren Zahlungsanbieter. Jederzeit kündbar.';

  @override
  String get syncSubscribeIntro =>
      'Lotti betreibt die Synchronisierung zwischen deinen Geräten. Alles bleibt Ende-zu-Ende-verschlüsselt, sodass nur deine eigenen Geräte deine Einträge lesen können — nicht einmal Lotti.';

  @override
  String get syncSubscribeMonthly => 'Monatlich abonnieren';

  @override
  String get syncSubscribeOpening => 'Sichere Bezahlseite wird geöffnet …';

  @override
  String get syncSubscribeReopen => 'Bezahlseite erneut öffnen';

  @override
  String get syncSubscribeTitle => 'Lotti Sync';

  @override
  String get syncVerifiedCelebrationBody =>
      'Ab jetzt synchronisiert sich alles, was du schreibst — Ende-zu-Ende-verschlüsselt, von Gerät zu Gerät.';

  @override
  String get syncVerifiedCelebrationTitle => 'Deine Geräte vertrauen einander';

  @override
  String get syncVerifyModalTitle => 'Bestätige dein Gerät';

  @override
  String get syncVerifyPromptLine1 => 'Beide Bildschirme zeigen sieben Emoji.';

  @override
  String get syncVerifyPromptQuestion => 'Gleiche Emoji, gleiche Reihenfolge?';

  @override
  String get syncVerifyStaleConfirm => 'Trotzdem bestätigen';

  @override
  String syncVerifyStaleMessage(String deviceName) {
    return '$deviceName hat sich eine Weile nicht gemeldet. Das Bestätigen klappt nur, solange es wach und online ist und Lotti zeigt — sonst wartet der Emoji-Abgleich auf eine Antwort, die nie kommt.';
  }

  @override
  String get syncVerifyStaleTitle => 'Dieses Gerät ist vielleicht offline';

  @override
  String get syncVerifyTheyDiffer => 'Sie unterscheiden sich — abbrechen';

  @override
  String get syncVerifyTheyMatch => 'Sie stimmen überein';

  @override
  String get syncWizardStepCheck => 'Prüfen';

  @override
  String get syncWizardStepConnect => 'Verbinden';

  @override
  String get syncWizardStepGetCode => 'Code holen';

  @override
  String syncWizardStepStatus(int step, String label) {
    return 'Schritt $step von 3: $label';
  }

  @override
  String systemHealthAnalyzedWindow(String start, String end) {
    return 'Analysiert $start → $end';
  }

  @override
  String get systemHealthChooseModelTitle => 'Modell wählen';

  @override
  String get systemHealthCopiedToast =>
      'Bericht kopiert. Bekannte Muster persönlicher Daten wurden entfernt.';

  @override
  String get systemHealthCopyButton => 'Bericht kopieren';

  @override
  String get systemHealthCustomFromLabel => 'Von';

  @override
  String get systemHealthCustomToLabel => 'Bis';

  @override
  String get systemHealthDescription =>
      'Durchsucht die Logdateien auf diesem Gerät nach Fehlern, Warnungen und langsamen Abfragen, entfernt bekannte Muster persönlicher Daten und schreibt einen kurzen Bericht, den du in einen Coding-Assistenten einfügen kannst.';

  @override
  String get systemHealthDomainsDescription =>
      'Die hier eingeschalteten Domänen werden analysiert – dieselbe Einstellung, die bestimmt, was protokolliert wird. Langsame Abfragen sind enthalten, wenn deren Protokollierung aktiv ist.';

  @override
  String get systemHealthDomainsTitle => 'Log-Domänen';

  @override
  String get systemHealthFailedTitle => 'Analyse fehlgeschlagen';

  @override
  String systemHealthGeneratedAt(String time) {
    return 'Erstellt $time';
  }

  @override
  String get systemHealthHideDigest => 'Zusammenfassung ausblenden';

  @override
  String get systemHealthModelDescription =>
      'Schreibt die Erkenntnisse aus der anonymisierten Zusammenfassung. Vorgeschlagen wird das Denkmodell deines Standardprofils.';

  @override
  String get systemHealthModelNone => 'Nur Zusammenfassung, kein Modell';

  @override
  String get systemHealthModelNoneDescription =>
      'Lege ein Standard-Inferenzprofil fest oder füge ein agentisches Textmodell hinzu, um Erkenntnisse zu erhalten.';

  @override
  String get systemHealthModelTitle => 'Modell';

  @override
  String get systemHealthPresetCustom => 'Eigener';

  @override
  String get systemHealthPresetLast14Days => '14 Tage';

  @override
  String get systemHealthPresetLast24Hours => '24 h';

  @override
  String get systemHealthPresetLast7Days => '7 Tage';

  @override
  String get systemHealthPreviousReportsDescription =>
      'Jeder Bericht bleibt auf diesem Gerät. Tippe einen an, um ihn wieder anzuzeigen.';

  @override
  String get systemHealthPreviousReportsTitle => 'Frühere Berichte';

  @override
  String get systemHealthRangeTitle => 'Zeitraum';

  @override
  String get systemHealthReportTitle => 'Bericht';

  @override
  String get systemHealthRunButton => 'Analyse starten';

  @override
  String systemHealthSavedTo(String path) {
    return 'Gespeichert unter $path';
  }

  @override
  String get systemHealthShowDigest => 'Zusammenfassung anzeigen';

  @override
  String get taskActionBarAudioRecordingActive => 'Audioaufnahme läuft';

  @override
  String get taskActionBarMoreActions => 'Weitere Aktionen';

  @override
  String get taskActionBarOpenRunningTimer => 'Laufenden Timer öffnen';

  @override
  String get taskActionBarStopTracking => 'Zeiterfassung beenden';

  @override
  String get taskActionBarTrackTime => 'Zeit erfassen';

  @override
  String get taskAgentAssignHint =>
      'Entwirft Schritte und Zusammenfassungen mit eingebauter KI.';

  @override
  String get taskAgentAttributionUnavailable => 'Zuordnung nicht verfügbar';

  @override
  String get taskAgentAutomaticUpdatesLabel => 'Automatische Aktualisierungen';

  @override
  String get taskAgentAutomaticUpdatesNeedsSetup =>
      'Wähle eine KI-Einrichtung, bevor du automatische Aktualisierungen einschaltest.';

  @override
  String get taskAgentCancelTimerTooltip =>
      'Ausstehende automatische Aktualisierung abbrechen';

  @override
  String get taskAgentChangeSetupTooltip => 'KI-Setup ändern';

  @override
  String get taskAgentChooseModel => 'Denkmodell wählen';

  @override
  String get taskAgentChooseProfile => 'Inferenzprofil auswählen';

  @override
  String taskAgentCountdownTooltip(String countdown) {
    return 'Nächster automatischer Lauf in $countdown';
  }

  @override
  String get taskAgentCreateChipLabel => 'Agent zuweisen';

  @override
  String taskAgentCreateError(String error) {
    return 'Agent konnte nicht erstellt werden: $error';
  }

  @override
  String get taskAgentCurrentSetupHeader => 'Aktuelle Einrichtung';

  @override
  String get taskAgentCurrentSetupLabel => 'Aktuelle Einrichtung';

  @override
  String get taskAgentDirectModelOverride => 'Direkte Modellüberschreibung';

  @override
  String get taskAgentDisableConfirmAction => 'Ausschalten';

  @override
  String get taskAgentDisableConfirmBody =>
      'Der aktuelle Bericht bleibt sichtbar, aber der Agent kann erst wieder laufen, wenn du eine Einrichtung auswählst.';

  @override
  String get taskAgentDisableConfirmTitle =>
      'KI für diesen Agenten ausschalten?';

  @override
  String get taskAgentInferenceProfileLabel => 'Inferenzprofil';

  @override
  String get taskAgentModelPickerTitle => 'Denkmodell wählen';

  @override
  String taskAgentNextUpdateIn(String countdown) {
    return 'Nächste Aktualisierung in $countdown';
  }

  @override
  String taskAgentNextUpdateInShort(String countdown) {
    return 'in $countdown';
  }

  @override
  String get taskAgentNoAiSetup => 'Keine KI-Einrichtung';

  @override
  String get taskAgentNoAiSetupDescription =>
      'Pausiert die Inferenz, bis du ein Profil oder Modell auswählst.';

  @override
  String get taskAgentNoModelsAvailable =>
      'Keine kompatiblen Denkmodelle verfügbar';

  @override
  String get taskAgentNoProfilesAvailable =>
      'Auf diesem Gerät sind keine Profile verfügbar';

  @override
  String get taskAgentNoProfileSelected => 'Kein KI-Setup';

  @override
  String get taskAgentNoProfileSelectedDescription =>
      'Wähle eine gespeicherte Einrichtung oder ein Denkmodell, bevor der Agent laufen kann.';

  @override
  String taskAgentProfileChangedToast(String profile) {
    return '$profile wird für jede künftige Aktualisierung des Agenten verwendet, bis du es änderst.';
  }

  @override
  String get taskAgentProfileDefaultBadge => 'Profilstandard';

  @override
  String get taskAgentReportOutdatedTitle =>
      'Diese Zusammenfassung ist veraltet';

  @override
  String get taskAgentReportUpToDate => 'Zusammenfassung ist aktuell';

  @override
  String get taskAgentRouteVia => 'über';

  @override
  String get taskAgentRunNowTooltip => 'Jetzt ausführen';

  @override
  String get taskAgentSavingSetup => 'Agent-Einrichtung wird gespeichert';

  @override
  String taskAgentSetupAndReportSemantics(String identity) {
    return 'Dieser Bericht und die aktuelle Einrichtung verwenden $identity. Aktivieren, um die Einrichtung zu ändern.';
  }

  @override
  String get taskAgentSetupBroken =>
      'Die ausgewählte KI-Einrichtung ist nicht verfügbar';

  @override
  String taskAgentSetupChangedToast(String model) {
    return '$model wird für jede künftige Aktualisierung des Agenten verwendet, bis du es änderst.';
  }

  @override
  String get taskAgentSetupChoiceHelp =>
      'Wähle ein Profil für die Standardwerte oder überschreibe nur das Denkmodell.';

  @override
  String get taskAgentSetupOriginCategory =>
      'Beim Erstellen dieses Agenten aus dem Kategorie-Standard kopiert';

  @override
  String get taskAgentSetupOriginDisabled => 'Deaktiviert';

  @override
  String get taskAgentSetupOriginLegacy => 'Alte Einrichtung';

  @override
  String get taskAgentSetupOriginTemplate => 'Aus der Vorlage kopiert';

  @override
  String get taskAgentSetupOriginUser =>
      'Du hast dies für diesen Agenten ausgewählt';

  @override
  String get taskAgentSetupPersistenceDescription =>
      'Änderungen gelten für alle künftigen Aktualisierungen, bis du sie wieder änderst.';

  @override
  String taskAgentSetupSemantics(String identity) {
    return 'Aktuelle Einrichtung: $identity. Aktivieren, um die Einrichtung zu ändern.';
  }

  @override
  String get taskAgentSetupTitle => 'Agent-Einrichtung';

  @override
  String get taskAgentSkipScheduledUpdate => 'Einmal überspringen';

  @override
  String get taskAgentStatusOutOfDate => 'Veraltet';

  @override
  String get taskAgentStatusUpToDate => 'Aktuell';

  @override
  String get taskAgentThinkingModelLabel => 'Denkmodell';

  @override
  String get taskAgentThisReportHeader => 'Dieser Bericht';

  @override
  String get taskAgentTurnOffSetup => 'KI für diesen Agenten ausschalten';

  @override
  String get taskAgentUpdateNow => 'Jetzt aktualisieren';

  @override
  String get taskAgentUpdatesOnChange => 'Aktualisiert bei Änderungen';

  @override
  String get taskAgentUseCategoryDefault => 'Kategorie-Standard kopieren';

  @override
  String get taskAgentUseCategoryDefaultDescription =>
      'Kopiert das aktuelle Setup der Kategorie. Spätere Kategorieänderungen wirken sich nicht auf diesen Agenten aus.';

  @override
  String get taskAgentUseProfileDefault => 'Profilstandard verwenden';

  @override
  String taskBlockedByChipLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Blockiert von $count Aufgaben',
      one: 'Blockiert von 1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String taskBlockedByChipTooltip(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tippe für $count Blocker',
      one: 'Blockiert von $title',
    );
    return '$_temp0';
  }

  @override
  String get taskBlockedByUnresolvedLabel =>
      'Blockierende Aufgabe noch nicht synchronisiert';

  @override
  String get taskBlockedInCycleChipLabel => 'In einem Zyklus blockiert';

  @override
  String get taskBlockedInCycleTooltip =>
      'Diese Aufgabe ist Teil eines Blockier-Zyklus: Über ihre blockierenden Aufgaben wartet sie auf sich selbst. Schließ eine Aufgabe im Zyklus ab oder entferne eine seiner Verknüpfungen, um ihn aufzulösen.';

  @override
  String taskBlockedReason(String title) {
    return 'Blockiert von: $title';
  }

  @override
  String get taskBlockerPickerTitle => 'Was blockiert sie?';

  @override
  String get taskCategoryAllLabel => 'Alle';

  @override
  String get taskCategoryLabel => 'Kategorie:';

  @override
  String get taskCategoryUnassignedLabel => 'Nicht zugewiesen';

  @override
  String get taskDetailLoadFailed =>
      'Diese Aufgabe konnte nicht geladen werden';

  @override
  String get taskDetailNotFound => 'Diese Aufgabe gibt es nicht mehr';

  @override
  String get taskDetailRetry => 'Erneut versuchen';

  @override
  String get taskDocumentsAddAction => 'Dokument schreiben';

  @override
  String get taskDocumentsAddActionHint =>
      'Sag im Chat, was du brauchst, oder schreib es selbst.';

  @override
  String get taskDocumentsClose => 'Dokument schließen';

  @override
  String get taskDocumentsCopied => 'Markdown kopiert';

  @override
  String get taskDocumentsCopy => 'Als Markdown kopieren';

  @override
  String get taskDocumentsCopyText => 'Text kopieren';

  @override
  String get taskDocumentsCurrent => 'Aktuell';

  @override
  String get taskDocumentsDeleteMessage =>
      'Das Dokument und alle seine Versionen werden auf allen Geräten aus dieser Aufgabe entfernt.';

  @override
  String get taskDocumentsDeleteTitle => 'Dieses Dokument löschen?';

  @override
  String get taskDocumentsEdit => 'Dokument bearbeiten';

  @override
  String get taskDocumentsEditAction => 'Bearbeiten';

  @override
  String get taskDocumentsEmpty =>
      'Notizen, Spezifikationen, Briefe: schreib sie selbst oder lass sie schreiben.';

  @override
  String get taskDocumentsGone => 'Dieses Dokument wurde gelöscht.';

  @override
  String get taskDocumentsHistory => 'Versionen';

  @override
  String get taskDocumentsModelUnknown =>
      'einem Modell, das nicht festgehalten wurde';

  @override
  String get taskDocumentsMore => 'Mehr';

  @override
  String get taskDocumentsNew => 'Neues Dokument';

  @override
  String get taskDocumentsNoText => 'Noch kein Text';

  @override
  String get taskDocumentsRestored => 'Version wiederhergestellt';

  @override
  String get taskDocumentsRestoredByYou => 'Von dir wiederhergestellt';

  @override
  String get taskDocumentsRestoreStale =>
      'Inzwischen ist eine neuere Version da. Sieh sie dir an und stelle dann erneut wieder her.';

  @override
  String get taskDocumentsStale =>
      'Dieses Dokument hat sich geändert, während du es bearbeitet hast. Speichere noch einmal, um deinen Text zu behalten; die andere Version bleibt unter Versionen.';

  @override
  String get taskDocumentsTextHint => 'Schreib los';

  @override
  String get taskDocumentsTextLabel => 'Text';

  @override
  String get taskDocumentsTextUnavailable =>
      'Der Text ist auf diesem Gerät noch nicht verfügbar';

  @override
  String get taskDocumentsTitle => 'Dokumente';

  @override
  String get taskDocumentsTitleLabel => 'Titel';

  @override
  String get taskDocumentsUntitled => 'Ohne Titel';

  @override
  String taskDocumentsVersion(int number) {
    return 'v$number';
  }

  @override
  String get taskDocumentsWrittenByAgent => 'Vom Agenten geschrieben';

  @override
  String taskDocumentsWrittenByModel(String model) {
    return 'Von $model geschrieben';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModel(
    String model,
    String changer,
  ) {
    return 'Geschrieben von $model, geändert von $changer';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModelAndYou(
    String model,
    String changer,
  ) {
    return 'Geschrieben von $model, geändert von $changer und dir';
  }

  @override
  String taskDocumentsWrittenByModelEditedByYou(String model) {
    return 'Geschrieben von $model, von dir bearbeitet';
  }

  @override
  String get taskDocumentsWrittenByYou => 'Von dir geschrieben';

  @override
  String taskDocumentsWrittenByYouChangedByModel(String model) {
    return 'Von dir geschrieben, geändert von $model';
  }

  @override
  String get taskDueDateLabel => 'Fälligkeitsdatum';

  @override
  String taskDueDateWithDate(String date) {
    return 'Fällig: $date';
  }

  @override
  String taskDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tagen',
      one: 'einem Tag',
    );
    return 'Fällig in $_temp0';
  }

  @override
  String get taskDueToday => 'Heute fällig';

  @override
  String get taskDueTomorrow => 'Morgen fällig';

  @override
  String get taskDueYesterday => 'Gestern fällig';

  @override
  String get taskEditTitleLabel => 'Aufgabentitel bearbeiten';

  @override
  String get taskEstimateLabel => 'Schätzung:';

  @override
  String get taskEstimateModalTitle => 'Schätzung';

  @override
  String taskEstimateProgressLabel(String tracked, String estimate) {
    return '$tracked von $estimate';
  }

  @override
  String get taskEstimateQuickPickHint => 'Tippen zum Speichern und Schließen';

  @override
  String taskEstimateQuickPickSemanticsLabel(String duration) {
    return 'Schätzung auf $duration setzen';
  }

  @override
  String taskEstimateTooltip(String tracked, String estimate) {
    return 'Erfasste Zeit: $tracked von $estimate geschätzt';
  }

  @override
  String get taskFirstRunAddChecklist => 'Checkliste hinzufügen';

  @override
  String get taskFirstRunAddChecklistHint =>
      'Fügt eine Liste abhakbarer Schritte hinzu.';

  @override
  String get taskFirstRunAssignAgent => 'Agent zuweisen';

  @override
  String get taskFirstRunRecordAudio => 'Sprachnotiz aufnehmen';

  @override
  String get taskFirstRunRecordAudioHint =>
      'Öffnet die Aufnahme, ohne sie zu starten.';

  @override
  String get taskFirstRunWriteNote => 'Notiz schreiben';

  @override
  String get taskFirstRunWriteNoteHint =>
      'Fügt eine verknüpfte Notiz für Details und Gedanken hinzu.';

  @override
  String get taskGoalsPickerTitle => 'Ziele, denen diese Aufgabe dient';

  @override
  String get taskGoalsSaveFailed =>
      'Die Ziele dieser Aufgabe konnten nicht aktualisiert werden.';

  @override
  String get taskHistoryTitle => 'Verlauf';

  @override
  String taskLabelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Labels',
      one: '1 Label',
    );
    return '$_temp0';
  }

  @override
  String taskLabelsMoreCount(int count) {
    return '+$count';
  }

  @override
  String get taskLabelsShowFewer => 'Weniger anzeigen';

  @override
  String get taskLanguageArabic => 'Arabisch';

  @override
  String get taskLanguageBengali => 'Bengalisch';

  @override
  String get taskLanguageBulgarian => 'Bulgarisch';

  @override
  String get taskLanguageCatalan => 'Katalanisch';

  @override
  String get taskLanguageChinese => 'Chinesisch';

  @override
  String get taskLanguageCroatian => 'Kroatisch';

  @override
  String get taskLanguageCzech => 'Tschechisch';

  @override
  String get taskLanguageDanish => 'Dänisch';

  @override
  String get taskLanguageDutch => 'Niederländisch';

  @override
  String get taskLanguageEnglish => 'Englisch';

  @override
  String get taskLanguageEstonian => 'Estnisch';

  @override
  String get taskLanguageFinnish => 'Finnisch';

  @override
  String get taskLanguageFrench => 'Französisch';

  @override
  String get taskLanguageGerman => 'Deutsch';

  @override
  String get taskLanguageGreek => 'Griechisch';

  @override
  String get taskLanguageHebrew => 'Hebräisch';

  @override
  String get taskLanguageHindi => 'Hindi';

  @override
  String get taskLanguageHungarian => 'Ungarisch';

  @override
  String get taskLanguageIgbo => 'Igbo';

  @override
  String get taskLanguageIndonesian => 'Indonesisch';

  @override
  String get taskLanguageItalian => 'Italienisch';

  @override
  String get taskLanguageJapanese => 'Japanisch';

  @override
  String get taskLanguageKorean => 'Koreanisch';

  @override
  String get taskLanguageLabel => 'Sprache';

  @override
  String get taskLanguageLatvian => 'Lettisch';

  @override
  String get taskLanguageLithuanian => 'Litauisch';

  @override
  String get taskLanguageNigerianPidgin => 'Nigerianisches Pidgin';

  @override
  String get taskLanguageNorwegian => 'Norwegisch';

  @override
  String get taskLanguagePolish => 'Polnisch';

  @override
  String get taskLanguagePortuguese => 'Portugiesisch';

  @override
  String get taskLanguageRomanian => 'Rumänisch';

  @override
  String get taskLanguageRussian => 'Russisch';

  @override
  String get taskLanguageSelectedLabel => 'Aktuell ausgewählt';

  @override
  String get taskLanguageSerbian => 'Serbisch';

  @override
  String get taskLanguageSetAction => 'Sprache festlegen';

  @override
  String get taskLanguageSlovak => 'Slowakisch';

  @override
  String get taskLanguageSlovenian => 'Slowenisch';

  @override
  String get taskLanguageSpanish => 'Spanisch';

  @override
  String get taskLanguageSwahili => 'Swahili';

  @override
  String get taskLanguageSwedish => 'Schwedisch';

  @override
  String get taskLanguageThai => 'Thailändisch';

  @override
  String get taskLanguageTurkish => 'Türkisch';

  @override
  String get taskLanguageTwi => 'Twi';

  @override
  String get taskLanguageUkrainian => 'Ukrainisch';

  @override
  String get taskLanguageVietnamese => 'Vietnamesisch';

  @override
  String get taskLanguageYoruba => 'Yoruba';

  @override
  String get taskMetaAiSpendLabel => 'KI-Ausgaben';

  @override
  String get taskMetaDetailsButton => 'Details';

  @override
  String get taskMetaDueDateLabel => 'Fälligkeitsdatum';

  @override
  String get taskMetaEstimateLabel => 'Schätzung';

  @override
  String get taskMetaGoalsLabel => 'Ziele';

  @override
  String get taskMetaLabelsLabel => 'Labels';

  @override
  String get taskMetaPeopleLabel => 'Personen';

  @override
  String get taskMetaPriorityLabel => 'Priorität';

  @override
  String get taskMetaSheetTitle => 'Aufgabendetails';

  @override
  String get taskMetaValueNotSet => 'Nicht gesetzt';

  @override
  String get taskNoDueDateLabel => 'Kein Fälligkeitsdatum';

  @override
  String get taskNoEstimateLabel => 'Keine Schätzung';

  @override
  String taskOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return '$_temp0 überfällig';
  }

  @override
  String taskPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen',
      one: '1 Person',
    );
    return '$_temp0';
  }

  @override
  String get taskPeoplePickerTitle => 'Personen bei dieser Aufgabe';

  @override
  String get taskPeopleSaveFailed =>
      'Die Personen bei dieser Aufgabe konnten nicht aktualisiert werden.';

  @override
  String get taskPreviewNoSummary => 'Noch keine Zusammenfassung.';

  @override
  String get taskPreviewOpenTask => 'Aufgabe öffnen';

  @override
  String get taskPriorityHigh => 'Hoch';

  @override
  String get taskPriorityLow => 'Niedrig';

  @override
  String get taskPriorityMedium => 'Mittel';

  @override
  String taskPriorityTooltip(String priority) {
    return 'Priorität: $priority';
  }

  @override
  String get taskPriorityUrgent => 'Dringend';

  @override
  String get tasksAddLabelButton => 'Label hinzufügen';

  @override
  String get tasksAgentFilterAll => 'Alle';

  @override
  String get tasksAgentFilterHasAgent => 'Hat Agent';

  @override
  String get tasksAgentFilterNoAgent => 'Kein Agent';

  @override
  String get tasksAgentFilterTitle => 'Agent';

  @override
  String tasksCompactFilterCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Filter',
      one: '$count Filter',
    );
    return '$_temp0';
  }

  @override
  String get tasksDueViewDueToday => 'Heute fällig';

  @override
  String get tasksDueViewOverdue => 'Überfällig';

  @override
  String get tasksDueViewsSemantics => 'Ansichten nach Fälligkeit';

  @override
  String get tasksEmptyClearFilters => 'Filter zurücksetzen';

  @override
  String get tasksEmptyClearSearch => 'Suche löschen';

  @override
  String get tasksEmptyFilterMiss => 'Keine Aufgaben passen zu diesen Filtern';

  @override
  String get tasksEmptyNoOpenTasks => 'Keine offenen Aufgaben';

  @override
  String tasksEmptySearchMiss(String query) {
    return 'Nichts passt zu „$query“';
  }

  @override
  String get taskSetCategoryLabel => 'Kategorie festlegen';

  @override
  String get taskSetDueDateLabel => 'Fälligkeit setzen';

  @override
  String get taskSetEstimateLabel => 'Aufwand schätzen';

  @override
  String get tasksFilterApplyTitle => 'Filter anwenden';

  @override
  String get tasksFilterClearAll => 'Alles löschen';

  @override
  String get tasksFilterIgnoredBySearch => 'Die Suche ignoriert diesen Filter';

  @override
  String get tasksFilterTitle => 'Aufgaben filtern';

  @override
  String get taskShowcaseAudio => 'Audio';

  @override
  String taskShowcaseCompletedCount(int completed, int total) {
    return '$completed / $total erledigt';
  }

  @override
  String taskShowcaseDueDate(String date) {
    return 'Fällig: $date';
  }

  @override
  String get taskShowcaseJumpToSection => 'Zum Abschnitt springen';

  @override
  String get taskShowcaseLinked => 'Verknüpft';

  @override
  String get taskShowcaseNoResults =>
      'Keine Aufgaben stimmen mit deiner Suche überein.';

  @override
  String get taskShowcaseReadMore => 'Mehr lesen';

  @override
  String taskShowcaseRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufnahmen',
      one: '1 Aufnahme',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get taskShowcaseTaskDescription => 'Aufgabenbeschreibung';

  @override
  String get taskShowcaseTimeTracker => 'Zeiterfassung';

  @override
  String get taskShowcaseTodo => 'Todo';

  @override
  String get taskShowcaseTodos => 'Todos';

  @override
  String get tasksLabelFilterAll => 'Alle';

  @override
  String get tasksLabelFilterTitle => 'Label';

  @override
  String get tasksLabelFilterUnlabeled => 'Ohne Label';

  @override
  String get tasksLabelsDialogClose => 'Schließen';

  @override
  String get tasksLabelsSheetApply => 'Anwenden';

  @override
  String get tasksLabelsSheetSearchHint => 'Labels suchen…';

  @override
  String get tasksLabelsUpdateFailed =>
      'Labels konnten nicht aktualisiert werden';

  @override
  String get tasksListCompactModeTooltip => 'Kompakte Liste';

  @override
  String get tasksListExpandedModeTooltip => 'Detaillierte Liste';

  @override
  String get tasksListLoadFailed =>
      'Deine Aufgaben konnten nicht geladen werden';

  @override
  String get tasksListRetry => 'Erneut versuchen';

  @override
  String get tasksPriorityFilterAll => 'Alle';

  @override
  String get tasksPriorityFilterTitle => 'Priorität';

  @override
  String get tasksPriorityP0Description => 'Dringend (ASAP)';

  @override
  String get tasksPriorityP1Description => 'Hoch (Bald)';

  @override
  String get tasksPriorityP2Description => 'Mittel (Standard)';

  @override
  String get tasksPriorityP3Description => 'Niedrig (Irgendwann)';

  @override
  String get tasksPriorityPickerTitle => 'Priorität auswählen';

  @override
  String get tasksQuickFilterUnassignedLabel => 'Nicht zugewiesen';

  @override
  String get tasksSavedFilterDeleteConfirmTooltip =>
      'Zum Löschen erneut tippen';

  @override
  String get tasksSavedFilterDeleteTooltip => 'Gespeicherten Filter löschen';

  @override
  String get tasksSavedFilterDragHandleSemantics =>
      'Ziehen, um die Reihenfolge zu ändern';

  @override
  String get tasksSavedFilterDueTodayMarker => 'Hat heute fällige Aufgaben';

  @override
  String get tasksSavedFilterOverdueMarker => 'Hat überfällige Aufgaben';

  @override
  String get tasksSavedFilterRenameSemantics =>
      'Gespeicherten Filter umbenennen';

  @override
  String get tasksSavedFiltersAllShort => 'Alle';

  @override
  String get tasksSavedFiltersAllTasks => 'Alle Aufgaben';

  @override
  String get tasksSavedFiltersCustom => 'Eigene';

  @override
  String get tasksSavedFiltersDeleteConfirmAction => 'Löschen';

  @override
  String tasksSavedFiltersDeleteConfirmMessage(String name) {
    return 'Den gespeicherten Filter „$name“ löschen? Das lässt sich nicht rückgängig machen.';
  }

  @override
  String tasksSavedFiltersDeleteConfirmNamed(String name) {
    return 'Löschen von $name bestätigen';
  }

  @override
  String tasksSavedFiltersDeleteNamed(String name) {
    return '$name löschen';
  }

  @override
  String get tasksSavedFiltersDone => 'Fertig';

  @override
  String get tasksSavedFiltersEdit => 'Bearbeiten';

  @override
  String get tasksSavedFiltersFilterNameLabel => 'Filtername';

  @override
  String get tasksSavedFiltersGroupSemantics => 'Aufgabenfilter';

  @override
  String get tasksSavedFiltersManageTooltip => 'Aufgabenfilter verwalten';

  @override
  String tasksSavedFiltersPinNamed(String name) {
    return '$name anheften';
  }

  @override
  String get tasksSavedFiltersPinnedOnly => 'Nur angeheftete';

  @override
  String get tasksSavedFiltersPinnedOnlyEmpty =>
      'Noch keine angehefteten Filter. Schalte „Nur angeheftete“ aus und hefte die Filter an, die du im Blick behalten willst.';

  @override
  String get tasksSavedFiltersRailButton => 'Ansichten';

  @override
  String tasksSavedFiltersRenameNamed(String name) {
    return '$name umbenennen';
  }

  @override
  String get tasksSavedFiltersReorderHelper =>
      'Zieh die Filter in die gewünschte Reihenfolge. Die ersten fünf erscheinen in der Seitenleiste.';

  @override
  String get tasksSavedFiltersReorderHelperPinned =>
      'Zieh die Filter in die gewünschte Reihenfolge. Angeheftete erscheinen in der Seitenleiste.';

  @override
  String get tasksSavedFiltersSaveAsNewButtonLabel =>
      'Als neuen Filter speichern…';

  @override
  String get tasksSavedFiltersSaveAsNewDescription =>
      'Der bestehende Filter bleibt unverändert und ein separater wird erstellt.';

  @override
  String get tasksSavedFiltersSaveAsNewTitle => 'Als neuen Filter speichern';

  @override
  String get tasksSavedFiltersSaveButtonLabel => 'Filter speichern…';

  @override
  String get tasksSavedFiltersSaveChoiceIntro =>
      'Wähle, ob du den gespeicherten Filter aktualisieren oder einen separaten erstellen möchtest.';

  @override
  String get tasksSavedFiltersSaveChoiceTitle => 'Filter speichern';

  @override
  String get tasksSavedFiltersSaveError =>
      'Der Filter konnte nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String get tasksSavedFiltersSavePageHelper =>
      'Gib diesem Filter einen kurzen Namen. Du kannst ihn später in den Aufgabenfiltern neu anordnen.';

  @override
  String get tasksSavedFiltersSavePopupCancel => 'Abbrechen';

  @override
  String get tasksSavedFiltersSavePopupHint => 'z. B. Blockiert oder pausiert';

  @override
  String get tasksSavedFiltersSavePopupSave => 'Speichern';

  @override
  String get tasksSavedFiltersSavePopupTitle => 'Diesen Filter benennen';

  @override
  String get tasksSavedFiltersSheetTitle => 'Aufgabenfilter';

  @override
  String get tasksSavedFiltersShowLess => 'Weniger anzeigen';

  @override
  String tasksSavedFiltersShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere gespeicherte Filter',
      one: '1 weiterer gespeicherter Filter',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersUnpinNamed(String name) {
    return '$name lösen';
  }

  @override
  String get tasksSavedFiltersUpdateButtonLabel => 'Filter aktualisieren';

  @override
  String get tasksSavedFiltersUpdateExistingDescription =>
      'Ersetze seine gespeicherten Kriterien durch die aktuelle Filterkonfiguration.';

  @override
  String get tasksSavedFiltersUpdateExistingTitle =>
      'Bestehenden Filter aktualisieren';

  @override
  String get tasksSavedFilterToastDeleted => 'Filter gelöscht';

  @override
  String tasksSavedFilterToastSaved(String name) {
    return '„$name“ gespeichert';
  }

  @override
  String tasksSavedFilterToastUpdated(String name) {
    return '„$name“ aktualisiert';
  }

  @override
  String get tasksSearchNoLinkedTasks =>
      'Keine verknüpften Aufgaben für diesen Pull-Request gefunden.';

  @override
  String get tasksSearchResultsSection => 'Ergebnisse';

  @override
  String get tasksShowCreationDate => 'Erstellungsdatum auf Karten anzeigen';

  @override
  String get tasksShowDueDate => 'Fälligkeitsdatum auf Karten anzeigen';

  @override
  String get tasksSortByCreationDate => 'Erstellt';

  @override
  String get tasksSortByDueDate => 'Fälligkeit';

  @override
  String get tasksSortByLabel => 'Sortieren nach';

  @override
  String get tasksSortByPriority => 'Priorität';

  @override
  String get taskStatusAll => 'Alle';

  @override
  String get taskStatusBlocked => 'Blockiert';

  @override
  String get taskStatusDone => 'Erledigt';

  @override
  String get taskStatusGroomed => 'Gepflegt';

  @override
  String get taskStatusInProgress => 'In Bearbeitung';

  @override
  String get taskStatusLabel => 'Status:';

  @override
  String get taskStatusOnHold => 'Zurückgestellt';

  @override
  String get taskStatusOpen => 'Offen';

  @override
  String get taskStatusRejected => 'Abgelehnt';

  @override
  String get taskTitleEmpty => 'Kein Titel';

  @override
  String get taskTitlePrompt => 'Aufgabe benennen';

  @override
  String get taskUntitled => '(ohne Titel)';

  @override
  String get thinkingDisclosureCopied => 'Begründung kopiert';

  @override
  String get thinkingDisclosureCopy => 'Begründung kopieren';

  @override
  String get thinkingDisclosureHide => 'Begründung ausblenden';

  @override
  String get thinkingDisclosureShow => 'Begründung anzeigen';

  @override
  String get thinkingDisclosureStateCollapsed => 'eingeklappt';

  @override
  String get thinkingDisclosureStateExpanded => 'ausgeklappt';

  @override
  String get timeEntryItemEnd => 'Ende';

  @override
  String get timeEntryItemRunning => 'Läuft';

  @override
  String get timeEntryItemStart => 'Start';

  @override
  String get timelineDayToday => 'Heute';

  @override
  String get timelineDayYesterday => 'Gestern';

  @override
  String get timelineLoadOlder => 'Ältere laden';

  @override
  String get timelineRetryTranscription => 'Erneut versuchen';

  @override
  String get timelineShowLess => 'Weniger anzeigen';

  @override
  String get timelineShowMore => 'Mehr anzeigen';

  @override
  String get timelineTranscribing => 'Wird transkribiert…';

  @override
  String get timelineTranscriptionFailed => 'Transkription fehlgeschlagen';

  @override
  String get timelineTranscriptMissing => 'Nicht transkribiert';

  @override
  String timeTunnelAddToEvent(String title) {
    return 'Zu $title hinzufügen';
  }

  @override
  String timeTunnelAfter(String memory) {
    return 'Danach: $memory';
  }

  @override
  String get timeTunnelAllMonths => 'Alle Monate';

  @override
  String get timeTunnelAllOfDay => 'Alles von diesem Tag';

  @override
  String timeTunnelAround(String title) {
    return 'Rund um $title';
  }

  @override
  String get timeTunnelBackToToday => 'Zurück zu heute';

  @override
  String timeTunnelBefore(String memory) {
    return 'Davor: $memory';
  }

  @override
  String get timeTunnelBegins => 'Wo es beginnt';

  @override
  String get timeTunnelBiographer => 'Biografie-Begleitung';

  @override
  String get timeTunnelBiographerBusy => 'Einen Moment…';

  @override
  String get timeTunnelBiographerChanged =>
      'In der Zwischenzeit hat sich etwas geändert. Versuch es noch einmal.';

  @override
  String get timeTunnelBiographerEmpty => 'Was soll anders sein?';

  @override
  String get timeTunnelBiographerHint => 'Sag es mit deinen eigenen Worten';

  @override
  String get timeTunnelBiographerNoModel =>
      'Es gibt noch kein KI-Modell dafür. Wähle ein Standardprofil in den Einstellungen, oder schreib selbst.';

  @override
  String get timeTunnelBiographerReady => 'So könnte es klingen.';

  @override
  String get timeTunnelBiographerShorter => 'Mach es kürzer';

  @override
  String timeTunnelBiographerTitle(String month) {
    return 'Über $month';
  }

  @override
  String get timeTunnelBiographerWriteNow => 'Schreib es jetzt';

  @override
  String timeTunnelChapter(String month) {
    return 'Dein $month';
  }

  @override
  String timeTunnelChapterChangedSince(String date) {
    return 'Bestätigt am $date, seitdem geändert';
  }

  @override
  String get timeTunnelChapterConfirm => 'Bestätigen';

  @override
  String timeTunnelChapterConfirmedOn(String date) {
    return 'Bestätigt am $date';
  }

  @override
  String get timeTunnelChapterDeleteMessage =>
      'Der Text und seine früheren Versionen werden auf allen Geräten entfernt. Deine Notizen und das Gespräch bleiben.';

  @override
  String get timeTunnelChapterDeleteTitle => 'Diesen Text löschen?';

  @override
  String get timeTunnelChapterEdit => 'Text bearbeiten';

  @override
  String get timeTunnelChapterGoOn => 'Weiterreden';

  @override
  String timeTunnelChapterOffer(String month) {
    return 'Wie war der $month für dich? Erzähl mir davon, und ich helfe dir, es in ein paar Sätze zu fassen.';
  }

  @override
  String get timeTunnelChapterTalk => 'Darüber reden';

  @override
  String get timeTunnelChooseQuote => 'Stelle auswählen';

  @override
  String get timeTunnelChooseQuoteHint =>
      'Tippe auf die Worte, die du wieder hören möchtest.';

  @override
  String timeTunnelChooseSpan(String shown) {
    return '$shown, auswählen, wodurch du fliegst';
  }

  @override
  String get timeTunnelEmpty =>
      'Dieses Jahr ist noch offener, dunkler Raum. Ereignisse, die du festhältst, Zeit, die du für ein Projekt erfasst, und Check-ins mit Menschen bringen es zum Leuchten.';

  @override
  String get timeTunnelEventAround => 'Alles drumherum';

  @override
  String get timeTunnelEverything => 'Alles';

  @override
  String timeTunnelFirstEntry(String date) {
    return 'Erster Eintrag, $date';
  }

  @override
  String get timeTunnelFlight => 'Flug';

  @override
  String get timeTunnelFlyThrough => 'Fliegen durch';

  @override
  String timeTunnelFlyThroughMonth(String month) {
    return 'Durch den $month fliegen';
  }

  @override
  String timeTunnelGoalAverage(String goal, String value) {
    return '$goal: Ø $value';
  }

  @override
  String timeTunnelGoalPerDay(String goal, String value) {
    return '$goal: Ø $value am Tag';
  }

  @override
  String timeTunnelGoalPerWeek(String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal in der Woche',
      one: 'einmal in der Woche',
    );
    return '$goal: $_temp0';
  }

  @override
  String get timeTunnelGoTo => 'Gehe zu';

  @override
  String timeTunnelGoToYear(String year) {
    return 'Gehe zu $year';
  }

  @override
  String get timeTunnelKeepQuiet => 'Ruhen lassen';

  @override
  String timeTunnelLightHint(String goal) {
    return '$goal: wärmer in den guten Wochen';
  }

  @override
  String get timeTunnelLightTitle => 'Was das Jahr erhellt';

  @override
  String get timeTunnelLoadError =>
      'Das Jahr konnte auf diesem Gerät nicht gelesen werden.';

  @override
  String get timeTunnelMakeEvent => 'Zum Ereignis machen';

  @override
  String get timeTunnelMattered => 'Das war wichtig';

  @override
  String timeTunnelMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Erinnerungen',
      one: 'Eine Erinnerung',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelMonthBannerCta => 'Zurückblicken';

  @override
  String timeTunnelMonthBannerHeadline(String month) {
    return 'Dein $month ist bereit.';
  }

  @override
  String timeTunnelMonthBannerSemanticLabel(String month) {
    return 'Banner zu deinem $month';
  }

  @override
  String get timeTunnelMonthEmpty => 'Keine Erinnerungen';

  @override
  String get timeTunnelMonthNoteFailed =>
      'Die Notiz konnte nicht gespeichert werden. Deine Worte sind noch da.';

  @override
  String timeTunnelMonthNoteHint(String month) {
    return 'Wie war der $month?';
  }

  @override
  String get timeTunnelMonthNotes => 'Deine Notizen';

  @override
  String get timeTunnelMonthOthers => 'Auch in diesem Monat';

  @override
  String get timeTunnelMonths => 'Monate';

  @override
  String get timeTunnelMonthTime => 'Wohin die Zeit ging';

  @override
  String get timeTunnelNewerMemory => 'Neuere Erinnerung';

  @override
  String get timeTunnelNextMemory => 'Nächste Erinnerung';

  @override
  String get timeTunnelNothingTracked => 'Keine Zeit erfasst';

  @override
  String get timeTunnelOlderMemory => 'Ältere Erinnerung';

  @override
  String get timeTunnelOpenCheckIn => 'Check-in öffnen';

  @override
  String get timeTunnelOpenDay => 'Tag öffnen';

  @override
  String get timeTunnelOpenEvent => 'Ereignis öffnen';

  @override
  String get timeTunnelOpenPerson => 'Person öffnen';

  @override
  String get timeTunnelOpenProject => 'Projekt öffnen';

  @override
  String get timeTunnelOpenReport => 'Bericht öffnen';

  @override
  String get timeTunnelOurTime => 'Unsere Zeit';

  @override
  String get timeTunnelOwnWords => 'In deinen eigenen Worten';

  @override
  String get timeTunnelPicturedPosts => 'Nur Beiträge mit Fotos oder Videos';

  @override
  String get timeTunnelPlay => 'Mein Jahr abspielen';

  @override
  String get timeTunnelPlayRecording => 'Ganze Aufnahme abspielen';

  @override
  String get timeTunnelQuieted =>
      'Ruht jetzt: ein Lichtpunkt, bis du ihn antippst.';

  @override
  String get timeTunnelQuietMemory => 'Ruhende Erinnerung';

  @override
  String timeTunnelRailLabel(String year) {
    return 'Erinnerungen aus $year';
  }

  @override
  String get timeTunnelRemoveQuote => 'Zitat entfernen';

  @override
  String get timeTunnelReport => 'Bericht';

  @override
  String get timeTunnelShowEverything => 'Alles zeigen';

  @override
  String get timeTunnelShowIn => 'Im Zeittunnel zeigen';

  @override
  String get timeTunnelShowPosts => 'Social-Media-Beiträge zeigen';

  @override
  String get timeTunnelShowQuiet => 'Ruhende Erinnerungen zeigen';

  @override
  String get timeTunnelShowQuietHint => 'Bis du den Tunnel verlässt';

  @override
  String get timeTunnelShowThatWeek => 'Die ganze Woche zeigen';

  @override
  String get timeTunnelShowTime => 'Erfasste Zeit zeigen';

  @override
  String get timeTunnelShowTimeHint =>
      'Die Stunden jeder Woche, bei den Erinnerungen';

  @override
  String timeTunnelStepsPerDay(String steps) {
    return 'Ø $steps Schritte am Tag';
  }

  @override
  String timeTunnelSummaryProjectDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projekt, $count Tage',
      one: 'Projekt, ein Tag',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryProjectWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projekt, $count Wochen',
      one: 'Projekt, eine Woche',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reise, $count Tage',
      one: 'Reise, ein Tag',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reise, $count Wochen',
      one: 'Reise, eine Woche',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelThatWeek => 'Die Woche';

  @override
  String get timeTunnelThisWeek => 'Diese Woche';

  @override
  String get timeTunnelTick => 'Leichtes Ticken';

  @override
  String get timeTunnelTickHint =>
      'Ein kurzes Tippen bei jeder Erinnerung, an der du vorbeikommst';

  @override
  String get timeTunnelTitle => 'Zeittunnel';

  @override
  String get timeTunnelTogetherToday => 'Ihr beide, heute';

  @override
  String timeTunnelTracked(String time) {
    return '$time erfasst';
  }

  @override
  String get timeTunnelTrailAll => 'Alles';

  @override
  String get timeTunnelViewOptions => 'Ansicht';

  @override
  String timeTunnelWeeksBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vor $count Wochen',
      one: 'Vor einer Woche',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelWith(String name) {
    return 'Mit $name';
  }

  @override
  String timeTunnelYearsBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vor $count Jahren',
      one: 'Vor einem Jahr',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelYourDay => 'Dein Tag';

  @override
  String tinyAsrModelSize(String size) {
    return '$size MB';
  }

  @override
  String get tinyAsrProviderDescription =>
      'Transkribiere Sprache auf diesem Gerät ohne Server. Lade die Sprachen herunter, die du sprichst, und wähle dann eine in deinem Inferenzprofil aus.';

  @override
  String get tinyAsrSearchHint => 'Sprachen durchsuchen';

  @override
  String get transcriptCorrectionNotSaved =>
      'Deine Antwort konnte nicht gespeichert werden. Versuch es noch einmal.';

  @override
  String transcriptCorrectionSemantics(String heard, String term) {
    return '$heard, vorgeschlagene Korrektur: $term';
  }

  @override
  String get transcriptCorrectionsHint =>
      'Deine Worte bleiben, wie sie sind, bis du eine Korrektur annimmst.';

  @override
  String get transcriptCorrectionsHintSummaryWaits =>
      'Deine Worte bleiben, wie sie sind, bis du eine Korrektur annimmst. Die Zusammenfassung wartet auf deine Antwort.';

  @override
  String transcriptCorrectionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Habe ich das alles richtig gehört?',
      one: 'Habe ich das richtig gehört?',
    );
    return '$_temp0';
  }

  @override
  String transcriptLanguageLabel(String language) {
    return 'Sprache: $language';
  }

  @override
  String transcriptModelLabel(String provider, String model) {
    return 'Modell: $provider, $model';
  }

  @override
  String ttsModelDownloadConfirm(String size) {
    return 'Herunterladen ($size)';
  }

  @override
  String ttsModelDownloadMessage(String size) {
    return 'Vorlesen läuft auf diesem Gerät und braucht einmalig einen Download des Sprachmodells von $size. WLAN wird empfohlen.';
  }

  @override
  String get ttsModelDownloadTitle => 'Sprachmodell herunterladen?';

  @override
  String unifiedGoalsArchivedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Archivierte Ziele · $count',
      one: 'Archiviertes Ziel · 1',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsEmptyInvitation =>
      'Sag deinem Coach, was du dir für dieses Jahr vornimmst. Daraus wird ein Ziel mit einem ersten Schritt.';

  @override
  String get unifiedGoalStatusAchieved => 'Ziel erreicht';

  @override
  String get unifiedGoalStatusAtRisk => 'Gefährdet';

  @override
  String get unifiedGoalStatusRecovering => 'Wieder im Takt';

  @override
  String unifiedGoalSummaryAllOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Gewohnheiten auf Kurs – heute ist nichts nötig.',
      one: 'Deine Gewohnheit ist auf Kurs – heute ist nichts nötig.',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalSummaryNoData =>
      'Noch nichts erfasst. Erfasse eine Gewohnheit oder füge etwas zum Erfassen hinzu.';

  @override
  String unifiedGoalSummaryPartial(int onTrack, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$onTrack von $total Gewohnheiten auf Kurs',
      one: '$onTrack von 1 Gewohnheit auf Kurs',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsUngroupedHabitsHeader => 'Keinem Ziel zugeordnet';

  @override
  String get unlinkButton => 'Verknüpfung aufheben';

  @override
  String unlinkTaskConfirmNamed(String title) {
    return '„$title“ trennen? Die Aufgabe selbst wird nicht gelöscht.';
  }

  @override
  String get unlinkTaskFailedMessage =>
      'Die Verknüpfung konnte nicht aufgehoben werden. Bitte versuch es erneut.';

  @override
  String get unlinkTaskTitle => 'Verknüpfung aufheben';

  @override
  String get videoCannotPlay => 'Dieses Video lässt sich nicht abspielen.';

  @override
  String get videoExitFullScreen => 'Vollbild beenden';

  @override
  String get videoFullScreen => 'Vollbild';

  @override
  String get videoNotOnThisDevice =>
      'Dieses Video ist noch nicht auf diesem Gerät. Ist es zu groß für deinen Sync-Server, bleibt es auf dem Gerät, auf dem du es hinzugefügt hast.';

  @override
  String get videoPause => 'Video pausieren';

  @override
  String get videoPlay => 'Video abspielen';

  @override
  String get videoStaysOnThisDevice =>
      'Zu groß für deinen Sync-Server, deshalb bleibt dieses Video auf diesem Gerät.';

  @override
  String get videoTimeline => 'Video-Zeitleiste';

  @override
  String get viewMenuTitle => 'Ansicht';

  @override
  String get viewMenuZoomIn => 'Vergrößern';

  @override
  String get viewMenuZoomOut => 'Verkleinern';

  @override
  String get viewMenuZoomReset => 'Originalgröße';

  @override
  String get voiceAutoSend => 'Senden, wenn ich fertig gesprochen habe';

  @override
  String get voiceNoteInboxDismiss => 'Als Notiz behalten';

  @override
  String get voiceNoteInboxKept => 'Von dieser Liste genommen';

  @override
  String get voiceNoteInboxKeptDescription =>
      'Die Aufnahme ist weiter in deinem Logbuch.';

  @override
  String get voiceNoteInboxMakeTask => 'Aufgabe daraus machen';

  @override
  String get voiceNoteInboxMakeTaskFailed =>
      'Die Aufgabe konnte nicht erstellt werden';

  @override
  String get voiceNoteInboxMakeTaskFailedDescription =>
      'Die Sprachnotiz ist noch da.';

  @override
  String get voiceNoteInboxTitle => 'Sprachnotizen ohne Aufgabe';

  @override
  String get voiceNoteInboxUntitled => 'Noch nicht transkribiert';

  @override
  String get whatsNewBadgeNew => 'NEU';

  @override
  String get whatsNewDoneButton => 'Fertig';

  @override
  String get whatsNewSkipButton => 'Überspringen';

  @override
  String get yearInSpaceTitle => 'Jahr im Weltraum';

  @override
  String get yearInSpaceUnavailable =>
      'Das Jahr im Weltraum braucht 3D-Grafik, die auf diesem Gerät nicht gestartet ist.';
}
