// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get activeLabel => 'Aktivní';

  @override
  String get addActionAddEvent => 'Přidat událost';

  @override
  String get addActionAddEventHint => 'Vytvoří událost a otevře ji.';

  @override
  String get addActionAddImageFromClipboard => 'Vložit obrázek';

  @override
  String get addActionAddImageFromClipboardHint =>
      'Připojí obrázek ze schránky.';

  @override
  String get addActionAddScreenshot => 'Pořídit snímek obrazovky';

  @override
  String get addActionAddScreenshotHint =>
      'Zavře tuto nabídku a poté zachytí obrazovku.';

  @override
  String get addActionAddTask => 'Úkol';

  @override
  String get addActionAddTimer => 'Časovač';

  @override
  String get addActionAddTimeRecording => 'Záznam času';

  @override
  String get addActionCreateLinkedTask => 'Propojit nový úkol';

  @override
  String get addActionCreateLinkedTaskHint =>
      'Vytvoří a otevře nový úkol propojený s tímto.';

  @override
  String get addActionCreateTask => 'Přidat úkol';

  @override
  String get addActionCreateTaskHint => 'Vytvoří nový úkol a otevře ho.';

  @override
  String get addActionImportImage => 'Importovat obrázek';

  @override
  String get addActionImportImageHint => 'Otevře galerii nebo výběr souborů.';

  @override
  String get addActionImportVideo => 'Importovat video';

  @override
  String get addActionPasteImageFailed =>
      'Obrázek ze schránky se nepodařilo vložit';

  @override
  String get addActionStartTimer => 'Spustit časovač';

  @override
  String get addActionStartTimerHint => 'Okamžitě začne měřit čas.';

  @override
  String get addHabitCommentLabel => 'Komentář';

  @override
  String get addHabitDateLabel => 'Dokončeno dne';

  @override
  String get addLinkedEntryLabel => 'Přidat propojený záznam';

  @override
  String get addMeasurementCommentLabel => 'Komentář';

  @override
  String get addMeasurementDateLabel => 'Pozorováno dne';

  @override
  String get addMeasurementSaveButton => 'Uložit';

  @override
  String get addToDictionary => 'Přidat do slovníku';

  @override
  String get addToDictionaryDuplicate => 'Výraz již ve slovníku existuje';

  @override
  String get addToDictionarySaveFailed => 'Nepodařilo se uložit slovník';

  @override
  String get addToDictionarySuccess => 'Výraz byl přidán do slovníku';

  @override
  String get addToDictionaryTooLong => 'Výraz je příliš dlouhý (max. 50 znaků)';

  @override
  String agentABComparisonChoose(String option) {
    return 'Zvolit $option';
  }

  @override
  String agentABComparisonOption(String option) {
    return 'Možnost $option';
  }

  @override
  String agentABComparisonPrefer(String option) {
    return 'Dávám přednost možnosti $option';
  }

  @override
  String get agentBinaryChoiceNo => 'Ne';

  @override
  String get agentBinaryChoiceYes => 'Ano';

  @override
  String agentCardListenMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get agentCardSkipNextUpdate => 'Přeskočit další aktualizaci';

  @override
  String agentCardSummaryAge(String age) {
    return 'Souhrn aktualizován $age';
  }

  @override
  String get agentCardUpdate => 'Aktualizovat';

  @override
  String get agentCategoryRatingsScaleMax => 'Opravit první';

  @override
  String get agentCategoryRatingsScaleMin => 'Nechat být';

  @override
  String agentCategoryRatingsStarLabel(int starIndex, int totalStars) {
    return '$starIndex z $totalStars hvězdiček';
  }

  @override
  String get agentCategoryRatingsSubmit => 'Použít tyto priority';

  @override
  String get agentCategoryRatingsSubtitle =>
      'Jak důležité je, abych každou z těchto věcí opravil? 1 znamená nechat být, 5 znamená opravit jako první.';

  @override
  String get agentCategoryRatingsTitle => 'Pomoz mi s prioritami';

  @override
  String agentChatFailedOutOfCredit(String message) {
    return 'Tvůj účet u poskytovatele AI nemá kredit: $message';
  }

  @override
  String agentChatFailedProviderSaid(String message) {
    return 'Tvůj poskytovatel AI odpověděl: $message';
  }

  @override
  String agentControlsActionError(String error) {
    return 'Akce se nezdařila: $error';
  }

  @override
  String get agentControlsDeleteButton => 'Smazat trvale';

  @override
  String get agentControlsDeleteDialogContent =>
      'Všechna data tohoto agenta budou trvale smazána, včetně historie, reportů a pozorování. Tuto akci nelze vrátit zpět.';

  @override
  String get agentControlsDeleteDialogTitle => 'Smazat agenta?';

  @override
  String get agentControlsDestroyButton => 'Zničit';

  @override
  String get agentControlsDestroyDialogContent =>
      'Agent bude trvale deaktivován. Jeho historie bude zachována pro audit.';

  @override
  String get agentControlsDestroyDialogTitle => 'Zničit agenta?';

  @override
  String get agentControlsDestroyedMessage => 'Tento agent byl zničen.';

  @override
  String get agentControlsPauseButton => 'Pozastavit';

  @override
  String get agentControlsReanalyzeButton => 'Znovu analyzovat';

  @override
  String get agentControlsResumeButton => 'Pokračovat';

  @override
  String get agentConversationEmpty => 'Zatím žádné konverzace.';

  @override
  String get agentConversationLiveBanner =>
      'Agent na této konverzaci ještě pracuje. Když ho zastavíš, uložené zprávy zůstanou a rozepsaná odpověď se zahodí.';

  @override
  String get agentConversationStopped => 'Zastaveno';

  @override
  String agentConversationThreadSummary(
    int messageCount,
    int toolCallCount,
    String shortId,
  ) {
    return '$messageCount zpráv, $toolCallCount volání nástrojů · $shortId';
  }

  @override
  String agentConversationTokenCount(String tokenCount) {
    return '$tokenCount tokenů';
  }

  @override
  String get agentDefaultProfileLabel => 'Výchozí inferenční profil';

  @override
  String agentDetailErrorLoading(String error) {
    return 'Chyba při načítání agenta: $error';
  }

  @override
  String get agentDetailNotFound => 'Agent nebyl nalezen.';

  @override
  String get agentDetailUnexpectedType => 'Neočekávaný typ entity.';

  @override
  String get agentEvolutionApprovalRate => 'Míra schválení';

  @override
  String get agentEvolutionChartMttrTrend => 'Trend MTTR';

  @override
  String get agentEvolutionChartSuccessRateTrend => 'Trend úspěšnosti';

  @override
  String get agentEvolutionChartVersionPerformance => 'Podle verze';

  @override
  String get agentEvolutionChartWakeHistory => 'Historie probuzení';

  @override
  String get agentEvolutionChatPlaceholder =>
      'Sdílej zpětnou vazbu nebo se zeptej na výkon…';

  @override
  String get agentEvolutionCurrentDirectives => 'Aktuální direktivy';

  @override
  String get agentEvolutionHistoryTitle => 'Historie vývoje';

  @override
  String get agentEvolutionMetricActive => 'Aktivní';

  @override
  String get agentEvolutionMetricAvgDuration => 'Průměrná doba trvání';

  @override
  String get agentEvolutionMetricFailures => 'Selhání';

  @override
  String get agentEvolutionMetricSuccess => 'Úspěch';

  @override
  String get agentEvolutionMetricWakes => 'Probuzení';

  @override
  String get agentEvolutionNoSessions => 'Zatím žádné relace vývoje';

  @override
  String get agentEvolutionNoteRecorded => 'Poznámka uložena';

  @override
  String get agentEvolutionProposalApprovalFailed =>
      'Schválení se nezdařilo — zkus to znovu';

  @override
  String get agentEvolutionProposalRationale => 'Odůvodnění';

  @override
  String get agentEvolutionProposalRejected =>
      'Návrh zamítnut — pokračuj v konverzaci';

  @override
  String get agentEvolutionProposalTitle => 'Navržené změny';

  @override
  String get agentEvolutionProposedDirectives => 'Navržené direktivy';

  @override
  String get agentEvolutionSessionAbandoned => 'Relace skončila bez změn';

  @override
  String agentEvolutionSessionCompleted(int version) {
    return 'Relace dokončena — vytvořena verze $version';
  }

  @override
  String get agentEvolutionSessionCount => 'Relace';

  @override
  String get agentEvolutionSessionError =>
      'Nepodařilo se zahájit relaci vývoje';

  @override
  String agentEvolutionSessionProgress(int sessionNumber, int totalSessions) {
    return 'Relace $sessionNumber z $totalSessions';
  }

  @override
  String get agentEvolutionSessionStarting => 'Zahajuji relaci vývoje…';

  @override
  String agentEvolutionSessionTitle(int sessionNumber) {
    return 'Vývoj č. $sessionNumber';
  }

  @override
  String agentEvolutionSoulCurrentField(String field) {
    return 'Aktuální — $field';
  }

  @override
  String agentEvolutionSoulProposedField(String field) {
    return 'Navrhované — $field';
  }

  @override
  String get agentEvolutionStatusAbandoned => 'Opuštěno';

  @override
  String get agentEvolutionStatusActive => 'Aktivní';

  @override
  String get agentEvolutionStatusCompleted => 'Dokončeno';

  @override
  String get agentEvolutionTimelineFeedbackLabel => 'Zpětná vazba';

  @override
  String get agentEvolutionVersionProposed => 'Navržena verze';

  @override
  String get agentFeedbackCategoryAccuracy => 'Přesnost';

  @override
  String get agentFeedbackCategoryBreakdownTitle => 'Rozložení podle kategorií';

  @override
  String get agentFeedbackCategoryCommunication => 'Komunikace';

  @override
  String get agentFeedbackCategoryGeneral => 'Obecné';

  @override
  String get agentFeedbackCategoryPrioritization => 'Prioritizace';

  @override
  String get agentFeedbackCategoryTimeliness => 'Včasnost';

  @override
  String get agentFeedbackCategoryTooling => 'Nástroje';

  @override
  String get agentFeedbackClassificationTitle => 'Klasifikace zpětné vazby';

  @override
  String get agentFeedbackExcellenceTitle => 'Vynikající výkony';

  @override
  String get agentFeedbackGrievancesTitle => 'Stížnosti';

  @override
  String get agentFeedbackHighPriorityTitle => 'Vysoce prioritní zpětná vazba';

  @override
  String agentFeedbackItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count položek',
      few: '$count položky',
      one: '1 položka',
    );
    return '$_temp0';
  }

  @override
  String get agentFeedbackSourceDecision => 'Rozhodnutí';

  @override
  String get agentFeedbackSourceMetric => 'Metrika';

  @override
  String get agentFeedbackSourceObservation => 'Pozorování';

  @override
  String get agentFeedbackSourceRating => 'Hodnocení';

  @override
  String get agentFormSectionTitle => 'Tvůj agent';

  @override
  String get agentInstancesEmptyFiltered =>
      'Žádné instance neodpovídají tvým filtrům.';

  @override
  String get agentInstancesFilterClearAll => 'Vymazat vše';

  @override
  String get agentInstancesFilterClearSection => 'Vymazat';

  @override
  String get agentInstancesFilterSectionSoul => 'Duše';

  @override
  String get agentInstancesFilterSectionStatus => 'Stav';

  @override
  String get agentInstancesFilterSectionType => 'Typ';

  @override
  String agentInstancesGroupActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktivních',
      few: '$count aktivní',
      one: '1 aktivní',
    );
    return '$_temp0';
  }

  @override
  String get agentInstancesGroupBySoul => 'Duše';

  @override
  String get agentInstancesGroupByStatus => 'Stav';

  @override
  String get agentInstancesGroupByType => 'Typ';

  @override
  String get agentInstancesKindEvolution => 'Evoluce';

  @override
  String get agentInstancesKindTaskAgent => 'Agent úkolů';

  @override
  String get agentInstancesPageTitle => 'Instance agentů';

  @override
  String agentInstancesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instancí',
      few: '$count instance',
      one: '1 instance',
    );
    return '$_temp0';
  }

  @override
  String agentInstancesResultCountFiltered(int filtered, int total) {
    return '$filtered z $total';
  }

  @override
  String get agentInstancesSearchClear => 'Vymazat hledání';

  @override
  String get agentInstancesSearchPlaceholder => 'Hledat instance…';

  @override
  String get agentInstancesSortName => 'Název';

  @override
  String get agentInstancesSortOldest => 'Nejstarší';

  @override
  String get agentInstancesSortRecent => 'Nejnovější';

  @override
  String get agentInstancesTitle => 'Instance';

  @override
  String get agentInstancesToolbarFilters => 'Filtry';

  @override
  String get agentInstancesToolbarGroupBy => 'Seskupit podle';

  @override
  String get agentInstancesUnassignedSoul => 'Nepřiřazeno';

  @override
  String get agentKnowledgeConfirm => 'Potvrdit';

  @override
  String get agentKnowledgeEdit => 'Upravit';

  @override
  String get agentKnowledgeEditCancel => 'Zrušit';

  @override
  String get agentKnowledgeEditHookHint => 'Jednořádkové shrnutí';

  @override
  String get agentKnowledgeEditSave => 'Uložit';

  @override
  String get agentKnowledgeEditStatementHint => 'Co si mám zapamatovat?';

  @override
  String get agentKnowledgeEditTitle => 'Uprav, co si pamatuju';

  @override
  String get agentKnowledgeEmpty => 'Zatím nic — zapamatuji si, co mi řekneš.';

  @override
  String get agentKnowledgeFactOptions => 'Možnosti tohoto faktu';

  @override
  String get agentKnowledgeLoadError =>
      'Nepodařilo se načíst, co jsem se naučil.';

  @override
  String get agentKnowledgeProposedHeader => 'Pochopil jsem to správně?';

  @override
  String get agentKnowledgeRetract => 'Zapomenout';

  @override
  String get agentKnowledgeRetry => 'Zkusit znovu';

  @override
  String get agentKnowledgeSaveFailed => 'Neuložilo se to. Zkus to znovu.';

  @override
  String get agentKnowledgeStale => 'Platí to stále?';

  @override
  String get agentKnowledgeStillTrueYes => 'Ano';

  @override
  String get agentKnowledgeTitle => 'Co jsem se naučil';

  @override
  String get agentLifecycleActive => 'Aktivní';

  @override
  String get agentLifecycleCreated => 'Vytvořen';

  @override
  String get agentLifecycleDestroyed => 'Zničen';

  @override
  String get agentLifecycleDormant => 'Neaktivní';

  @override
  String get agentMessageKindAction => 'Akce';

  @override
  String get agentMessageKindMilestone => 'Milník';

  @override
  String get agentMessageKindObservation => 'Pozorování';

  @override
  String get agentMessageKindRetraction => 'Stažení';

  @override
  String get agentMessageKindSummary => 'Shrnutí';

  @override
  String get agentMessageKindSystem => 'Systém';

  @override
  String get agentMessageKindSystemPrompt => 'Systémový prompt';

  @override
  String get agentMessageKindThought => 'Myšlenka';

  @override
  String get agentMessageKindToolResult => 'Výsledek nástroje';

  @override
  String get agentMessageKindUser => 'Uživatel';

  @override
  String get agentMessagePayloadEmpty => '(bez obsahu)';

  @override
  String get agentMessagesEmpty => 'Zatím žádné zprávy.';

  @override
  String agentMessagesErrorLoading(String error) {
    return 'Nepodařilo se načíst zprávy: $error';
  }

  @override
  String get agentObservationsEmpty => 'Zatím žádná zaznamenaná pozorování.';

  @override
  String get agentPendingWakesDeleteTooltip => 'Odstranit probuzení';

  @override
  String get agentPendingWakesEmptyFiltered =>
      'Žádná probuzení neodpovídají tvým filtrům.';

  @override
  String get agentPendingWakesFilterSectionType => 'Typ';

  @override
  String get agentPendingWakesGroupByType => 'Typ';

  @override
  String get agentPendingWakesPendingLabel => 'Čekající';

  @override
  String agentPendingWakesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count probuzení',
      few: '$count probuzení',
      one: '1 probuzení',
    );
    return '$_temp0';
  }

  @override
  String agentPendingWakesRunningHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Právě běží ($count)',
      one: 'Právě běží',
    );
    return '$_temp0';
  }

  @override
  String get agentPendingWakesScheduledLabel => 'Naplánované';

  @override
  String get agentPendingWakesSearchPlaceholder => 'Hledat probuzení…';

  @override
  String get agentPendingWakesSortDueLatest => 'Spustí se nejpozději';

  @override
  String get agentPendingWakesSortDueSoonest => 'Spustí se nejdříve';

  @override
  String get agentPendingWakesTitle => 'Cykly probouzení';

  @override
  String get agentReportHistoryBadge => 'Zpráva';

  @override
  String get agentReportHistoryEmpty => 'Zatím žádné uložené snímky zpráv.';

  @override
  String get agentReportHistoryError =>
      'Při načítání historie zpráv došlo k chybě.';

  @override
  String get agentReportNone => 'Report zatím není k dispozici.';

  @override
  String get agentRitualContinueAction => 'Pokračovat v 1-on-1';

  @override
  String get agentRitualOpeningHint =>
      'Čte, co se stalo od vašeho posledního rozhovoru…';

  @override
  String get agentRitualReviewAction => 'Zahájit 1-on-1';

  @override
  String get agentRitualReviewNegativeSignals => 'Negativní';

  @override
  String get agentRitualReviewNeutralSignals => 'Neutrální';

  @override
  String get agentRitualReviewNoFeedback =>
      'V tomto okně nejsou žádné signály zpětné vazby';

  @override
  String get agentRitualReviewNoNegativeSignals =>
      'V této záložce nejsou žádné negativní signály zpětné vazby';

  @override
  String get agentRitualReviewNoNeutralSignals =>
      'V této záložce nejsou žádné neutrální signály zpětné vazby';

  @override
  String get agentRitualReviewNoPositiveSignals =>
      'V této záložce nejsou žádné pozitivní signály zpětné vazby';

  @override
  String get agentRitualReviewPositiveSignals => 'Pozitivní';

  @override
  String get agentRitualReviewProposalSection => 'Aktuální návrh';

  @override
  String get agentRitualReviewSessionHistory => 'Předchozí 1-on-1';

  @override
  String get agentRitualReviewTitle => '1-on-1';

  @override
  String get agentRitualSinceLastHeading => 'Od našeho posledního rozhovoru';

  @override
  String get agentRitualStartHeading => 'Zahájit 1-on-1';

  @override
  String get agentRitualSummaryApprovedChangesHeading => 'Schválené změny';

  @override
  String get agentRitualSummaryConversationHeading => 'Konverzace';

  @override
  String get agentRitualSummaryRecapHeading => 'Shrnutí relace';

  @override
  String get agentRitualSummaryRoleAssistant => 'Agent';

  @override
  String get agentRitualSummaryRoleUser => 'Ty';

  @override
  String get agentRitualSummaryStartHint =>
      'Projděte, co vás štvalo, co fungovalo a co by se mělo změnit dál.';

  @override
  String get agentRitualSummaryTokensSinceLast => 'Tokeny od posledního 1-on-1';

  @override
  String get agentRitualSummaryWakeHistory30Days =>
      'Aktivita probuzení (posledních 30 dní)';

  @override
  String get agentRitualSummaryWakesSinceLast =>
      'Probuzení od posledního 1-on-1';

  @override
  String get agentRitualTypingSemantics => 'Agent připravuje odpověď';

  @override
  String agentRitualWakesSinceLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count probuzení od posledního 1-on-1',
      few: '$count probuzení od posledního 1-on-1',
      one: '1 probuzení od posledního 1-on-1',
    );
    return '$_temp0';
  }

  @override
  String get agentRunningIndicator => 'Běží';

  @override
  String get agentSessionProgressTitle => 'Průběh relace';

  @override
  String get agentSettingsSubtitle => 'Šablony, instance a sledování';

  @override
  String get agentSettingsTitle => 'Agenti';

  @override
  String get agentSoulAntiSycophancyLabel => 'Zásady proti pochlebování';

  @override
  String get agentSoulAssignedTemplatesTitle => 'Přiřazené šablony';

  @override
  String get agentSoulAssignmentLabel => 'Duše';

  @override
  String get agentSoulCoachingStyleLabel => 'Styl koučování';

  @override
  String get agentSoulCreatedSuccess => 'Duše vytvořena';

  @override
  String get agentSoulCreateTitle => 'Vytvořit duši';

  @override
  String get agentSoulDeleteConfirmBody =>
      'Tím se odstraní duše a všechny její verze.';

  @override
  String get agentSoulDeleteConfirmTitle => 'Smazat duši';

  @override
  String get agentSoulDetailTitle => 'Detail duše';

  @override
  String get agentSoulDisplayNameLabel => 'Název';

  @override
  String get agentSoulEvolutionHistoryTitle => 'Historie vývoje duše';

  @override
  String get agentSoulEvolutionNoSessions => 'Zatím žádné relace vývoje duše';

  @override
  String get agentSoulFieldAntiSycophancy => 'Zásady proti pochlebování';

  @override
  String get agentSoulFieldCoachingStyle => 'Styl koučování';

  @override
  String get agentSoulFieldToneBounds => 'Hranice tónu';

  @override
  String get agentSoulFieldVoice => 'Hlas';

  @override
  String get agentSoulInfoTab => 'Info';

  @override
  String get agentSoulNoneAssigned => 'Žádná duše přiřazena';

  @override
  String get agentSoulNotFound => 'Duše nenalezena';

  @override
  String get agentSoulProposalSubtitle => 'Navržené změny osobnosti';

  @override
  String get agentSoulProposalTitle => 'Návrh změn osobnosti duše';

  @override
  String get agentSoulReviewStartAction => 'Zahájit revizi osobnosti';

  @override
  String get agentSoulReviewStartHint =>
      'Zahaj relaci zaměřenou na osobnost, kde projdeš zpětnou vazbu a rozvineš hlas, tón, styl koučování a přímost.';

  @override
  String agentSoulReviewTemplateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count šablon sdílejících tuto duši',
      one: '1 šablona sdílející tuto duši',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulReviewTitle => 'Duše 1-on-1';

  @override
  String get agentSoulRollbackAction => 'Vrátit na tuto verzi';

  @override
  String agentSoulRollbackConfirm(int version) {
    return 'Vrátit na verzi $version? Všechny šablony používající tuto duši budou ovlivněny.';
  }

  @override
  String get agentSoulSelectTitle => 'Vybrat duši';

  @override
  String get agentSoulsEmptyFiltered => 'Žádné duše neodpovídají tvým filtrům.';

  @override
  String get agentSoulSettingsTab => 'Nastavení';

  @override
  String agentSoulsResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duší',
      few: '$count duše',
      one: '1 duše',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulsSearchPlaceholder => 'Hledat duše…';

  @override
  String get agentSoulsTitle => 'Duše';

  @override
  String get agentSoulToneBoundsLabel => 'Hranice tónu';

  @override
  String get agentSoulVersionHistoryTitle => 'Historie verzí';

  @override
  String agentSoulVersionLabel(int version) {
    return 'Verze $version';
  }

  @override
  String get agentSoulVersionSaved => 'Nová verze duše uložena';

  @override
  String get agentSoulVoiceDirectiveLabel => 'Hlasová direktiva';

  @override
  String get agentsPageEmpty =>
      'Zatím žádní cíloví agenti. Vytvoř jednoho a bude tiše sledovat tvůj pokrok.';

  @override
  String get agentsPageLoadFailed => 'Agenty se teď nepodařilo načíst.';

  @override
  String get agentStateConsecutiveFailures => 'Po sobě jdoucí selhání';

  @override
  String agentStateErrorLoading(String error) {
    return 'Nepodařilo se načíst stav: $error';
  }

  @override
  String get agentStateHeading => 'Informace o stavu';

  @override
  String get agentStateLastWake => 'Poslední probuzení';

  @override
  String get agentStateNextWake => 'Příští probuzení';

  @override
  String get agentStateRevision => 'Revize';

  @override
  String get agentStateSleepingUntil => 'Spí do';

  @override
  String get agentStateWakeCount => 'Počet probuzení';

  @override
  String get agentStopWakeStopping => 'Zastavuji…';

  @override
  String get agentStopWakeTooltip => 'Zastav běžící inferenci';

  @override
  String get agentSuggestionTimeEntryUpdateCurrent => 'Aktuální';

  @override
  String get agentSuggestionTimeEntryUpdateNoChange => '(beze změny)';

  @override
  String get agentSuggestionTimeEntryUpdateProposed => 'Navrhované';

  @override
  String get agentSuggestionTimeEntryUpdateUnavailable =>
      'Původní záznam není k dispozici';

  @override
  String agentSummaryAddItem(Object title) {
    return 'Přidat: „$title“';
  }

  @override
  String agentSummaryArchiveItem(Object title) {
    return 'Archivovat: „$title“';
  }

  @override
  String agentSummaryAssignLabel(String label) {
    return 'Přiřadit štítek: „$label“';
  }

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Shrnout nahrávku z $date v kontextu úkolu';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Shrnout nahrávku z $date v kontextu události';
  }

  @override
  String agentSummaryBackfillImageAnalysis(Object date) {
    return 'Spustit analýzu obrázku v kontextu úkolu pro obrázek z $date';
  }

  @override
  String agentSummaryBackfillImageAnalysisEvent(Object date) {
    return 'Spustit analýzu obrázku v kontextu události pro obrázek z $date';
  }

  @override
  String agentSummaryBackfillTranscription(Object date) {
    return 'Spustit rozpoznávání řeči v kontextu úkolu pro nahrávku z $date';
  }

  @override
  String agentSummaryBackfillTranscriptionEvent(Object date) {
    return 'Spustit rozpoznávání řeči v kontextu události pro nahrávku z $date';
  }

  @override
  String agentSummaryCheckItem(Object title) {
    return 'Odškrtnout: „$title“';
  }

  @override
  String agentSummaryCreateDocument(String title) {
    return 'Vytvořit dokument „$title“';
  }

  @override
  String agentSummaryCreateFollowUp(Object title) {
    return 'Vytvořit navazující úkol: „$title“';
  }

  @override
  String agentSummaryCreateFollowUpRelated(Object title, Object relation) {
    return 'Vytvořit navazující úkol: „$title“ — $relation';
  }

  @override
  String agentSummaryCreateProject(Object project) {
    return 'Vytvořit projekt „$project“ a přesunout do něj úkol';
  }

  @override
  String agentSummaryCreateTask(Object title) {
    return 'Vytvořit úkol: $title';
  }

  @override
  String agentSummaryDocumentVersion(String title) {
    return 'Nová verze „$title“';
  }

  @override
  String agentSummaryFollowUpTask(Object title) {
    return 'Navazující úkol: $title';
  }

  @override
  String agentSummaryGoalRevisionCadence(String value) {
    return 'Změnit frekvenci na $value';
  }

  @override
  String agentSummaryGoalRevisionPeriod(String value) {
    return 'Změnit období na $value';
  }

  @override
  String agentSummaryGoalRevisionScope(String value) {
    return 'platí pro $value';
  }

  @override
  String agentSummaryGoalRevisionTarget(String value) {
    return 'Změnit cíl na $value';
  }

  @override
  String agentSummaryLinkPullRequest(String number, String title) {
    return 'Propojit pull request #$number „$title“';
  }

  @override
  String agentSummaryMigrateItem(Object title) {
    return 'Přesunout do navazujícího úkolu: „$title“';
  }

  @override
  String get agentSummaryRecommendNextSteps => 'Doporučit další kroky';

  @override
  String agentSummaryRecommendNextStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Doporučit $count dalších kroků',
      few: 'Doporučit $count další kroky',
      one: 'Doporučit 1 další krok',
    );
    return '$_temp0';
  }

  @override
  String agentSummaryRestoreItem(Object title) {
    return 'Obnovit: „$title“';
  }

  @override
  String agentSummaryReviseTimeEntryText(Object summary) {
    return 'Přepsat text časového záznamu: „$summary“';
  }

  @override
  String agentSummarySetDueDate(Object date) {
    return 'Nastavit termín na $date';
  }

  @override
  String agentSummarySetEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Nastavit odhad na $minutes minut',
      many: 'Nastavit odhad na $minutes minut',
      few: 'Nastavit odhad na $minutes minuty',
      one: 'Nastavit odhad na 1 minutu',
    );
    return '$_temp0';
  }

  @override
  String agentSummarySetLanguage(Object language) {
    return 'Nastavit jazyk na „$language“';
  }

  @override
  String agentSummarySetPriority(Object priority) {
    return 'Nastavit prioritu na $priority';
  }

  @override
  String agentSummarySetProject(Object project) {
    return 'Přesunout do projektu „$project“';
  }

  @override
  String agentSummarySetStatus(Object status) {
    return 'Nastavit stav na $status';
  }

  @override
  String agentSummarySetTitle(Object title) {
    return 'Nastavit název na „$title“';
  }

  @override
  String agentSummarySuggestEventTime(String range) {
    return 'Nastavit čas události na $range';
  }

  @override
  String get agentSummarySuggestFollowUpTask => 'Navrhnout navazující úkol';

  @override
  String get agentSummarySuggestNote => 'Přidat tuto poznámku k události';

  @override
  String agentSummarySuggestPerson(Object name) {
    return '$name tam byl/a';
  }

  @override
  String get agentSummarySuggestPersonUnnamed => 'Někdo tam byl';

  @override
  String agentSummaryTimeEntry(Object range, Object summary) {
    return 'Časový záznam $range: „$summary“';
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
    return 'od $start';
  }

  @override
  String agentSummaryTimeRangeUntil(Object end) {
    return 'do $end';
  }

  @override
  String agentSummaryUncheckItem(Object title) {
    return 'Zrušit odškrtnutí: „$title“';
  }

  @override
  String agentSummaryUpdateItem(Object title) {
    return 'Změnit: „$title“';
  }

  @override
  String agentSummaryUpdateProjectStatus(Object status) {
    return 'Nastavit stav projektu na $status';
  }

  @override
  String get agentSummaryUpdateTimeEntry => 'Upravit časový záznam';

  @override
  String agentSummaryUpdateTimeEntryRange(Object range) {
    return 'Upravit časový záznam $range';
  }

  @override
  String agentSummaryUpdateTimeEntryRangeText(Object range, Object summary) {
    return 'Upravit časový záznam $range: „$summary“';
  }

  @override
  String get agentTabActivity => 'Aktivita';

  @override
  String get agentTabConversations => 'Konverzace';

  @override
  String get agentTabObservations => 'Pozorování';

  @override
  String get agentTabReports => 'Zprávy';

  @override
  String get agentTabStats => 'Statistiky';

  @override
  String get agentTemplateAggregateTokenUsageHeading =>
      'Celkové využití tokenů';

  @override
  String get agentTemplateAssignedLabel => 'Šablona';

  @override
  String get agentTemplateCreatedSuccess => 'Šablona vytvořena';

  @override
  String get agentTemplateCreateTitle => 'Vytvořit šablonu';

  @override
  String get agentTemplateDeleteConfirm =>
      'Smazat tuto šablonu? Tuto akci nelze vrátit zpět.';

  @override
  String get agentTemplateDeleteHasInstances =>
      'Nelze smazat: tuto šablonu používají aktivní agenti.';

  @override
  String get agentTemplateDisplayNameLabel => 'Název';

  @override
  String get agentTemplateEditTitle => 'Upravit šablonu';

  @override
  String get agentTemplateEvolutionTab => 'Evoluce';

  @override
  String get agentTemplateEvolveApprove => 'Schválit a uložit';

  @override
  String get agentTemplateEvolveReject => 'Zamítnout';

  @override
  String get agentTemplateGeneralDirectiveHint =>
      'Definuj osobnost, nástroje, cíle a styl interakce agenta...';

  @override
  String get agentTemplateGeneralDirectiveLabel => 'Obecná direktiva';

  @override
  String get agentTemplateInstanceBreakdownHeading => 'Rozpis podle instancí';

  @override
  String agentTemplateInstanceLastActive(String date) {
    return 'Poslední probuzení: $date';
  }

  @override
  String get agentTemplateInstanceNeverActive => 'Nikdy neprobuzená';

  @override
  String get agentTemplateInstanceOpenTask => 'Otevřít úkol';

  @override
  String get agentTemplateInstancesEmpty => 'Zatím žádné instance.';

  @override
  String get agentTemplateInstancesHeading => 'Instance';

  @override
  String agentTemplateInstanceStarted(String date) {
    return 'Spuštěna $date';
  }

  @override
  String get agentTemplateKindDayAgent => 'Denní agent';

  @override
  String get agentTemplateKindEventAgent => 'Agent události';

  @override
  String get agentTemplateKindImprover => 'Zlepšovač šablon';

  @override
  String get agentTemplateKindProjectAgent => 'Agent projektu';

  @override
  String get agentTemplateKindTaskAgent => 'Agent úkolů';

  @override
  String get agentTemplateMetricsTotalWakes => 'Celkový počet probuzení';

  @override
  String get agentTemplateNoneAssigned => 'Není přiřazena žádná šablona';

  @override
  String get agentTemplateNoTemplates =>
      'Nejsou k dispozici žádné šablony. Nejdřív vytvoř šablonu v Nastavení.';

  @override
  String get agentTemplateNotFound => 'Šablona nenalezena';

  @override
  String get agentTemplateNoVersions => 'Žádné verze';

  @override
  String get agentTemplateReportDirectiveHint =>
      'Definuj strukturu reportu, povinné sekce a pravidla formátování...';

  @override
  String get agentTemplateReportDirectiveLabel => 'Direktiva reportu';

  @override
  String get agentTemplateReportsEmpty => 'Zatím žádné zprávy.';

  @override
  String get agentTemplateReportsTab => 'Reporty';

  @override
  String get agentTemplateRollbackAction => 'Vrátit tuto verzi';

  @override
  String agentTemplateRollbackConfirm(int version) {
    return 'Vrátit na verzi $version? Agent tuto verzi použije při příštím probuzení.';
  }

  @override
  String get agentTemplateSaveNewVersion => 'Uložit';

  @override
  String get agentTemplateSelectTitle => 'Vybrat šablonu';

  @override
  String get agentTemplatesEmptyFiltered =>
      'Žádné šablony neodpovídají tvým filtrům.';

  @override
  String get agentTemplateSettingsTab => 'Nastavení';

  @override
  String get agentTemplatesFilterSectionKind => 'Druh';

  @override
  String get agentTemplatesGroupByKind => 'Druh';

  @override
  String get agentTemplatesGroupNone => 'Vše';

  @override
  String agentTemplatesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count šablon',
      few: '$count šablony',
      one: '1 šablona',
    );
    return '$_temp0';
  }

  @override
  String get agentTemplatesSearchPlaceholder => 'Hledat šablony…';

  @override
  String get agentTemplateStatsTab => 'Statistiky';

  @override
  String get agentTemplateStatusActive => 'Aktivní';

  @override
  String get agentTemplateStatusArchived => 'Archivovaná';

  @override
  String get agentTemplatesTitle => 'Šablony agentů';

  @override
  String get agentTemplateSwitchHint =>
      'Chceš-li použít jinou šablonu, znič tohoto agenta a vytvoř nového.';

  @override
  String get agentTemplateVersionHistoryTitle => 'Historie verzí';

  @override
  String agentTemplateVersionLabel(int version) {
    return 'Verze $version';
  }

  @override
  String get agentTemplateVersionSaved => 'Nová verze šablony uložena';

  @override
  String get agentThreadReportLabel =>
      'Zpráva vytvořená během tohoto probuzení';

  @override
  String get agentTokenUsageCachedTokens => 'Z mezipaměti';

  @override
  String get agentTokenUsageCacheHitRate => 'Zásahy cache';

  @override
  String get agentTokenUsageEmpty =>
      'Zatím nebyla zaznamenána žádná spotřeba tokenů.';

  @override
  String agentTokenUsageErrorLoading(String error) {
    return 'Nepodařilo se načíst spotřebu tokenů: $error';
  }

  @override
  String get agentTokenUsageHeading => 'Spotřeba tokenů';

  @override
  String get agentTokenUsageInputTokens => 'Vstup';

  @override
  String get agentTokenUsageModel => 'Model';

  @override
  String get agentTokenUsageOutputTokens => 'Výstup';

  @override
  String get agentTokenUsageThoughtsTokens => 'Úvahy';

  @override
  String get agentTokenUsageTotalTokens => 'Celkem';

  @override
  String get agentTokenUsageWakeCount => 'Probuzení';

  @override
  String get agentUpdateIntervalDaily => 'Jednou denně';

  @override
  String get agentUpdateIntervalDecrease => 'Aktualizovat častěji';

  @override
  String get agentUpdateIntervalHelp =>
      'Změna v projektu označí souhrn jako neaktuální; jedno z tvých zařízení ho obnoví v příštím termínu aktualizace. Aktualizovat nyní ho obnoví hned.';

  @override
  String get agentUpdateIntervalHint =>
      'Neaktuální souhrny se obnovují nejvýše takto často';

  @override
  String agentUpdateIntervalHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Každých $hours hodin',
      few: 'Každé $hours hodiny',
      one: 'Každou hodinu',
    );
    return '$_temp0';
  }

  @override
  String get agentUpdateIntervalIncrease => 'Aktualizovat méně často';

  @override
  String get agentUpdateIntervalLabel => 'Frekvence aktualizací';

  @override
  String get agentWakeBudgetDecrease => 'Snížit denní limit';

  @override
  String get agentWakeBudgetExhausted =>
      'Limit dosažen — automatické aktualizace pokračují zítra';

  @override
  String get agentWakeBudgetHelp =>
      'Automatické aktualizace se po dosažení limitu zastaví. Aktualizovat teď funguje dál, až do dvojnásobku limitu.';

  @override
  String get agentWakeBudgetIncrease => 'Zvýšit denní limit';

  @override
  String get agentWakeBudgetLabel => 'Denní limit probuzení';

  @override
  String agentWakeBudgetUsage(int used, int max) {
    return 'Dnes využito $used z $max';
  }

  @override
  String agentWakeBudgetValue(int count) {
    return '$count denně';
  }

  @override
  String agentWakeCadenceFollowCategory(String cadence) {
    return 'Kategorie: $cadence';
  }

  @override
  String agentWakeCadenceFollowDefault(String cadence) {
    return 'Výchozí: $cadence';
  }

  @override
  String get agentWakeCadenceHourly => 'Nejvýše každou hodinu';

  @override
  String get agentWakeCadenceLabel => 'Frekvence aktualizací';

  @override
  String get agentWakeCadenceLive => '2 minuty po změně';

  @override
  String get agentWakeCadenceRecordingsOnly => 'Jen po nahrávkách';

  @override
  String get aggregationDailyAvg => 'Denní průměr';

  @override
  String get aggregationDailyMax => 'Denní maximum';

  @override
  String get aggregationDailySum => 'Denní součet';

  @override
  String get aggregationHourlySum => 'Hodinový součet';

  @override
  String get aggregationNone => 'Surové hodnoty';

  @override
  String get aiAssistantTitle => 'Generovat…';

  @override
  String get aiAttributionAgent => 'Agent';

  @override
  String get aiAttributionArtifactOutput => 'Výstup';

  @override
  String get aiAttributionCompletedAt => 'Dokončeno';

  @override
  String get aiAttributionCost => 'Cena';

  @override
  String get aiAttributionCostUnknown => 'Cena neznámá';

  @override
  String get aiAttributionCreator => 'Tvůrce';

  @override
  String get aiAttributionDiagnostics => 'Diagnostika';

  @override
  String get aiAttributionDuration => 'Doba trvání';

  @override
  String get aiAttributionInteractions => 'Interakce';

  @override
  String get aiAttributionLoading => 'Načítá se přiřazení AI…';

  @override
  String get aiAttributionNoInteractionDetails =>
      'Nejsou dostupné žádné podrobnosti interakce.';

  @override
  String get aiAttributionNotRecorded => 'Původ nezaznamenán';

  @override
  String get aiAttributionOpenTask => 'Otevřít úkol';

  @override
  String get aiAttributionProfile => 'Profil';

  @override
  String get aiAttributionRequestEvidence => 'Doklad požadavku';

  @override
  String get aiAttributionResponseEvidence => 'Doklad odpovědi';

  @override
  String aiAttributionSecondary(String model, String time, int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount volání',
      one: '1 volání',
      zero: 'žádná volání',
    );
    return '$model · $time · $_temp0';
  }

  @override
  String get aiAttributionSkill => 'Dovednost';

  @override
  String get aiAttributionSource => 'Zdroj';

  @override
  String get aiAttributionStartedAt => 'Zahájeno';

  @override
  String get aiAttributionStatus => 'Stav';

  @override
  String get aiAttributionStatusCancelled => 'Zrušeno';

  @override
  String get aiAttributionStatusFailed => 'Selhalo';

  @override
  String get aiAttributionStatusPartial => 'Částečné';

  @override
  String get aiAttributionStatusSucceeded => 'Dokončeno';

  @override
  String aiAttributionSummary(String actor, String trigger, String status) {
    return '$actor · $trigger · $status';
  }

  @override
  String get aiAttributionTask => 'Úkol';

  @override
  String get aiAttributionTitle => 'Přiřazení AI';

  @override
  String aiAttributionTokenBreakdown(
    String input,
    String output,
    String cached,
    String reasoning,
  ) {
    return 'Vstup: $input · Výstup: $output · V mezipaměti: $cached · Uvažování: $reasoning';
  }

  @override
  String get aiAttributionTokens => 'Tokeny';

  @override
  String get aiAttributionTokenUsageUnknown => 'Využití tokenů není známé';

  @override
  String get aiAttributionTrigger => 'Spouštěč';

  @override
  String get aiAttributionTriggerAgent => 'Agent';

  @override
  String get aiAttributionTriggerAutomatic => 'Automaticky';

  @override
  String get aiAttributionTriggerImported => 'Importováno';

  @override
  String get aiAttributionTriggerManual => 'Ručně';

  @override
  String get aiAttributionTriggerScheduled => 'Naplánováno';

  @override
  String get aiAttributionTriggerSynced => 'Ze synchronizace';

  @override
  String get aiAttributionUnavailable => 'Přiřazení AI není dostupné.';

  @override
  String get aiAttributionUnknownCreator => 'Neznámý tvůrce';

  @override
  String get aiAttributionUnknownModel => 'Neznámý model';

  @override
  String get aiAttributionYou => 'Ty';

  @override
  String get aiCapabilityChipImageGeneration => 'Generování obrázků';

  @override
  String get aiCapabilityChipImageRecognition => 'Rozpoznávání obrázků';

  @override
  String get aiCapabilityChipThinking => 'Uvažování';

  @override
  String get aiCapabilityChipTranscription => 'Přepis';

  @override
  String get aiCardCompanionOpenFullScreen =>
      'Zobrazit společníka na celé obrazovce';

  @override
  String get aiCardCompanionStageNextOutfit => 'Změnit oblečení';

  @override
  String get aiCardCompanionStageTitle => 'Společník na celé obrazovce';

  @override
  String aiCardHistoryToggle(int count) {
    return 'Historie · $count';
  }

  @override
  String get aiCardMenuActionDelete => 'Smazat';

  @override
  String get aiCardMenuActionDuplicate => 'Duplikovat';

  @override
  String get aiCardMenuActionEdit => 'Upravit';

  @override
  String get aiCardMenuActionReset => 'Obnovit výchozí';

  @override
  String get aiCardMenuTooltip => 'Další akce';

  @override
  String get aiCardProposalConfirmed => 'Potvrzeno';

  @override
  String get aiCardProposalDismissed => 'Zamítnuto';

  @override
  String get aiCardProposalKindAdd => 'Přidat';

  @override
  String get aiCardProposalKindDue => 'Termín';

  @override
  String get aiCardProposalKindEstimate => 'Odhad';

  @override
  String get aiCardProposalKindLabel => 'Štítek';

  @override
  String get aiCardProposalKindMedia => 'Média';

  @override
  String get aiCardProposalKindNote => 'Poznámka';

  @override
  String get aiCardProposalKindPriority => 'Priorita';

  @override
  String get aiCardProposalKindRemove => 'Odstranit';

  @override
  String get aiCardProposalKindStatus => 'Stav';

  @override
  String get aiCardProposalKindUpdate => 'Aktualizovat';

  @override
  String get aiCardReadMore => 'více';

  @override
  String get aiCardShowLess => 'méně';

  @override
  String get aiCardStatusChangesHint =>
      'Potvrď každou zvlášť. Hotový úkol zmizí z tvých seznamů otevřených úkolů.';

  @override
  String get aiCardStatusChangesTitle => 'Změny stavu';

  @override
  String get aiCardTitle => 'Souhrn AI';

  @override
  String get aiCardUnmetRequestNoReason =>
      'Co se pokazilo, najdeš v mých pozorováních.';

  @override
  String get aiCardUnmetRequestShowObservations => 'Zobrazit pozorování';

  @override
  String get aiCardUnmetRequestTitle =>
      'Tvůj požadavek se mi nepodařilo splnit';

  @override
  String get aiConfigFailedToLoadModelsGeneric =>
      'Nepodařilo se načíst modely. Prosím, zkuste to znovu.';

  @override
  String get aiConfigNoModelsAvailable =>
      'Žádné AI modely zatím nejsou konfigurovány. Prosím, přidejte je v nastavení.';

  @override
  String get aiConfigNoSuitableModelsAvailable =>
      'Žádný model nesplňuje požadavky pro tento prompt. Prosím, nakonfigurujte modely, které podporují požadované schopnosti.';

  @override
  String get aiConfigSelectProviderModalTitle =>
      'Vyber poskytovatele inferencí';

  @override
  String get aiConfigSelectProviderTypeModalTitle => 'Vyber typ poskytovatele';

  @override
  String get aiConfigUseReasoningFieldLabel => 'Použít uvažování';

  @override
  String aiConsumptionAttributionReference(String id) {
    return 'Atribuce $id';
  }

  @override
  String aiConsumptionCallsLine(int count, int measured) {
    return 'AI volání: $count · dopad změřen u $measured';
  }

  @override
  String aiConsumptionCostLine(String cost) {
    return 'Náklady: $cost';
  }

  @override
  String get aiConsumptionDurationLessThanMinute => 'Méně než 1 min';

  @override
  String aiConsumptionDurationLine(String duration) {
    return 'Doba výpočtu: $duration';
  }

  @override
  String aiConsumptionImpactLine(String energy, String carbon, String water) {
    return 'Dopad: $energy · $carbon CO₂e · $water vody';
  }

  @override
  String aiConsumptionLedgerCap(int limit) {
    return 'Zobrazuje nejnovějších $limit volání v tomto období';
  }

  @override
  String get aiConsumptionLedgerTitle => 'Nedávná volání';

  @override
  String get aiConsumptionMetricsNotReported => 'Nenahlášeno';

  @override
  String aiConsumptionTokensLabel(String tokens) {
    return '$tokens tokenů';
  }

  @override
  String aiConsumptionTokensLine(String input, String output) {
    return 'Tokeny: $input vstup · $output výstup';
  }

  @override
  String get aiConsumptionTypeAgentTurn => 'Tah agenta';

  @override
  String get aiConsumptionTypeAudioSummary => 'Shrnutí';

  @override
  String get aiConsumptionTypeAudioTranscription => 'Přepis';

  @override
  String get aiConsumptionTypeEmbeddingIndexing => 'Indexování embeddingů';

  @override
  String get aiConsumptionTypeImageAnalysis => 'Analýza obrázku';

  @override
  String get aiConsumptionTypeImageGeneration => 'Generování obrázku';

  @override
  String get aiConsumptionTypePromptGeneration => 'Generování promptu';

  @override
  String get aiConsumptionTypeTextGeneration => 'Generování textu';

  @override
  String aiConsumptionWorkGroup(int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount volání',
      few: '$callCount volání',
      one: '1 volání',
    );
    return 'Práce AI · $_temp0';
  }

  @override
  String aiDeleteToastCascadeDescription(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odebráno také $count modelů: $names',
      few: 'Odebrány také $count modely: $names',
      one: 'Odebrán také 1 model: $names',
    );
    return '$_temp0';
  }

  @override
  String aiDeleteToastErrorTitle(String name) {
    return 'Nepodařilo se smazat $name';
  }

  @override
  String get aiDeleteToastModelTitle => 'Model smazán';

  @override
  String get aiDeleteToastProfileTitle => 'Profil smazán';

  @override
  String get aiDeleteToastPromptTitle => 'Prompt smazán';

  @override
  String get aiDeleteToastProviderTitle => 'Poskytovatel smazán';

  @override
  String get aiDeleteToastSkillTitle => 'Dovednost smazána';

  @override
  String get aiDeleteToastUndoAction => 'Zpět';

  @override
  String get aiFormCancel => 'Zrušit';

  @override
  String get aiFormFixErrors => 'Před uložením oprav chyby';

  @override
  String get aiFormNoChanges => 'Žádné neuložené změny';

  @override
  String get aiImageAnalysisPickerDefaultBadge => 'Výchozí';

  @override
  String get aiImageAnalysisPickerTitle => 'Vyber model pro analýzu obrázků';

  @override
  String get aiImageGenerationPickerTitle =>
      'Vyber model pro generování obrázků';

  @override
  String get aiImpactBreakdownBoth => 'Obojí';

  @override
  String get aiImpactBreakdownCategory => 'Podle kategorie';

  @override
  String get aiImpactBreakdownModel => 'Podle modelu';

  @override
  String get aiImpactCategoryTitle => 'Rozpad podle kategorií';

  @override
  String get aiImpactChartHint =>
      'Klepni na sloupec pro volání · na sérii pro izolaci';

  @override
  String get aiImpactChartShareCaption => 'Složení v čase';

  @override
  String get aiImpactChartShareSegment => 'Podíl';

  @override
  String aiImpactChartTitle(String metric) {
    return '$metric podle kategorie';
  }

  @override
  String aiImpactChartTitleModel(String metric) {
    return '$metric podle modelu';
  }

  @override
  String get aiImpactCoverageNote =>
      'Energie, CO₂e a náklady se měří jen u cloudových modelů.';

  @override
  String get aiImpactEmptyBody =>
      'AI volání z tvých úkolů a agentů se zobrazí zde.';

  @override
  String get aiImpactEmptyTitle => 'Žádné využití AI v tomto období';

  @override
  String get aiImpactKpiCarbon => 'CO₂E';

  @override
  String get aiImpactKpiCost => 'NÁKLADY';

  @override
  String aiImpactKpiDeltaBaseline(String period) {
    return 'vs $period';
  }

  @override
  String get aiImpactKpiEnergy => 'ENERGIE';

  @override
  String get aiImpactKpiRequests => 'POŽADAVKY';

  @override
  String get aiImpactKpiTokens => 'TOKENY';

  @override
  String get aiImpactLedgerClearFilter => 'Zobrazit vše';

  @override
  String get aiImpactLoadError => 'Data o dopadu AI se nepodařilo načíst';

  @override
  String get aiImpactLocationColumn => 'LOKACE';

  @override
  String get aiImpactLocationTitle => 'Dopad podle lokace';

  @override
  String get aiImpactLocationUnknown => 'Neznámé';

  @override
  String get aiImpactMetricCarbon => 'CO₂e';

  @override
  String get aiImpactMetricCost => 'Náklady';

  @override
  String get aiImpactMetricEnergy => 'Energie';

  @override
  String get aiImpactMetricRequests => 'Požadavky';

  @override
  String get aiImpactMetricTokens => 'Tokeny';

  @override
  String aiImpactModelCallsLabel(String count) {
    return '$count volání';
  }

  @override
  String get aiImpactModelColumn => 'MODEL';

  @override
  String get aiImpactModelCostHeavy => 'nákladné';

  @override
  String get aiImpactModelCoverageNote =>
      'Místní modely jsou z tohoto grafu vyloučené.';

  @override
  String get aiImpactModelOther => 'Ostatní modely';

  @override
  String aiImpactModelRatePerMillion(String cost) {
    return '$cost/1M tok';
  }

  @override
  String get aiImpactModelTitle => 'Rozpad podle modelů';

  @override
  String get aiImpactModelUnknown => 'Neznámý model';

  @override
  String get aiImpactRenewableColumn => 'OBNOVITELNÉ';

  @override
  String get aiImpactTitle => 'Dopad AI';

  @override
  String get aiInferenceErrorAuthenticationTitle => 'Autentizace selhala';

  @override
  String get aiInferenceErrorConnectionFailedTitle => 'Připojení selhalo';

  @override
  String get aiInferenceErrorInvalidRequestTitle => 'Neplatný požadavek';

  @override
  String get aiInferenceErrorOutOfCreditSuggestion =>
      'Dobij si kredit u tohoto poskytovatele, nebo si v Nastavení vyber model od jiného poskytovatele.';

  @override
  String get aiInferenceErrorOutOfCreditTitle => 'Kredit vyčerpán';

  @override
  String get aiInferenceErrorRateLimitTitle => 'Limit rychlosti překročen';

  @override
  String get aiInferenceErrorRetryButton => 'Zkusit znovu';

  @override
  String get aiInferenceErrorServerTitle => 'Chyba serveru';

  @override
  String get aiInferenceErrorSuggestionsTitle => 'Návrhy:';

  @override
  String get aiInferenceErrorTimeoutTitle => 'Požadavek vypršel';

  @override
  String get aiInferenceErrorUnknownTitle => 'Chyba';

  @override
  String get aiInternalsTitle => 'Podrobnosti agenta';

  @override
  String get aiModelCardDeleteTooltip => 'Smazat model';

  @override
  String get aiModelPickerByProviderLabel => 'Vyber poskytovatele';

  @override
  String get aiModelPickerCurrentDefaultLabel => 'Aktuální výchozí';

  @override
  String aiModelPickerProviderModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelů',
      few: '$count modely',
      one: '1 model',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchBannerCta => 'Prohlédnout modely';

  @override
  String aiModelWatchBannerHeadline(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$provider má $count nových modelů',
      many: '$provider má $count nového modelu',
      few: '$provider má $count nové modely',
      one: '$provider má nový model',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerMoreModels(int count, String models) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$models a $count dalších',
      many: '$models a $count dalšího',
      few: '$models a $count další',
      one: '$models a 1 další',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerSemanticLabel(String providerName) {
    return 'Banner s novými modely poskytovatele $providerName';
  }

  @override
  String get aiModelWatchMarkSeenButton => 'Označit jako zobrazené';

  @override
  String get aiModelWatchNewBadge => 'Nové';

  @override
  String aiModelWatchNewModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nových modelů',
      many: '$count nového modelu',
      few: '$count nové modely',
      one: '1 nový model',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchToggleSubtitle =>
      'Lotti se každých pár hodin podívá do seznamu modelů tohoto poskytovatele a dá ti vědět, když se objeví model, který tam dřív nebyl.';

  @override
  String get aiModelWatchToggleTitle => 'Upozornit mě na nové modely';

  @override
  String get aiOllamaInstallButton => 'Nainstalovat';

  @override
  String get aiOllamaInstallCommandHint =>
      'Pro instalaci spusť v terminálu tento příkaz:';

  @override
  String get aiOllamaInstallDiskFull =>
      'Disk je plný. Uvolni místo a zkus to znovu.';

  @override
  String aiOllamaInstallFailed(String error) {
    return 'Instalace selhala: $error';
  }

  @override
  String get aiOllamaInstallGeneric =>
      'Něco se pokazilo. Zkontroluj instalaci Ollamy a zkus to znovu.';

  @override
  String get aiOllamaInstalling => 'Model se instaluje…';

  @override
  String get aiOllamaInstallModelNotFound =>
      'Model se v knihovně Ollama nenašel.';

  @override
  String get aiOllamaInstallQuestion => 'Nainstalovat ho teď z Lotti?';

  @override
  String get aiOllamaInstallServerUnreachable =>
      'Server Ollama není dostupný. Běží?';

  @override
  String aiOllamaInstallStartFailed(int status) {
    return 'Ollama nemohla spustit stahování (HTTP $status).';
  }

  @override
  String get aiOllamaInstallTimedOut =>
      'Stahování trvalo příliš dlouho. Zkontroluj připojení a zkus to znovu.';

  @override
  String aiOllamaModelInstalledSuccessfully(String modelName) {
    return 'Model „$modelName“ byl úspěšně nainstalován';
  }

  @override
  String aiOllamaModelNotInstalledMessage(String model) {
    return 'Model „$model“ není nainstalovaný.';
  }

  @override
  String get aiOllamaModelNotInstalledTitle => 'Model není nainstalovaný';

  @override
  String get aiOllamaProviderMissing =>
      'Není nastavený žádný poskytovatel Ollama. Přidej ho v nastavení.';

  @override
  String get aiPickProviderBadgeDesktopOnly => 'POUZE DESKTOP';

  @override
  String get aiPickProviderBadgeNew => 'NOVÉ';

  @override
  String get aiPickProviderBadgeRecommended => 'DOPORUČENO';

  @override
  String get aiPickProviderContinueButton => 'Pokračovat';

  @override
  String get aiPickProviderDontShowAgainButton => 'Příště nezobrazovat';

  @override
  String get aiPickProviderFooterHint =>
      'Další poskytovatele můžeš přidat později v Nastavení → AI. Tvůj API klíč je uložen lokálně.';

  @override
  String get aiPickProviderModalTitle => 'Nastav AI funkce';

  @override
  String get aiPickProviderSubtitle =>
      'Vyber poskytovatele a začni. Modely a počáteční profil nastavíme automaticky.';

  @override
  String get aiProfileCardInUseBadge => 'Používá se';

  @override
  String get aiProfileModelPickerSearchHint => 'Hledat modely…';

  @override
  String get aiProfileSlotModelMissing => 'chybí';

  @override
  String get aiProviderAlibabaName => 'Alibaba Cloud (Qwen)';

  @override
  String get aiProviderAnthropicName => 'Anthropic Claude';

  @override
  String get aiProviderCardDraftBadge => 'KONCEPT';

  @override
  String get aiProviderCardFixButton => 'Opravit';

  @override
  String aiProviderCardModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelů',
      few: '$count modely',
      one: '1 model',
    );
    return '$_temp0';
  }

  @override
  String aiProviderCardModelCountWithLastUsed(int count, String lastUsed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelů · naposledy použito $lastUsed',
      few: '$count modely · naposledy použity $lastUsed',
      one: '1 model · naposledy použit $lastUsed',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardOllamaHint => 'Ujisti se, že Ollama běží';

  @override
  String aiProviderCardStatusConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Připojeno · $count modelů',
      few: 'Připojeno · $count modely',
      one: 'Připojeno · 1 model',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardStatusConnectedShort => 'Připojeno';

  @override
  String get aiProviderCardStatusInvalidKey => 'Neplatný klíč';

  @override
  String get aiProviderCardStatusOffline =>
      'Offline · Ujisti se, že Ollama běží';

  @override
  String get aiProviderCardStatusOfflineShort => 'Offline';

  @override
  String get aiProviderConnectBackToProviders => 'Zpět na poskytovatele';

  @override
  String get aiProviderConnectBreadcrumbAdd => 'Přidat poskytovatele';

  @override
  String get aiProviderConnectFieldBaseUrlHint =>
      'Ponech prázdné pro použití oficiálního koncového bodu';

  @override
  String get aiProviderConnectFieldBaseUrlLabelOptional =>
      'Základní URL (volitelné)';

  @override
  String get aiProviderConnectFieldBaseUrlPlaceholder =>
      'https://api.example.com';

  @override
  String get aiProviderConnectFieldDisplayNameHint =>
      'Zobrazí se v tvém seznamu poskytovatelů';

  @override
  String get aiProviderConnectionCheckingLabel =>
      'Ověřuji klíč, načítám dostupné modely…';

  @override
  String aiProviderConnectionFailedBadResponseDetail(String type) {
    return 'Neočekávaný tvar odpovědi: $type';
  }

  @override
  String aiProviderConnectionFailedHttpDetail(int status, String message) {
    return 'HTTP $status · $message';
  }

  @override
  String get aiProviderConnectionFailedInvalidBaseUrlDetail =>
      'Základní URL musí obsahovat schéma http(s) a hostitele (např. https://api.example.com)';

  @override
  String aiProviderConnectionFailedNetworkDetail(String message) {
    return '$message';
  }

  @override
  String get aiProviderConnectionFailedTimeoutDetail => 'Požadavek vypršel';

  @override
  String aiProviderConnectionFailedTitle(String providerName) {
    return 'Nelze se připojit k $providerName. Zkontroluj klíč nebo síť.';
  }

  @override
  String get aiProviderConnectionRetestButton => 'Otestovat znovu';

  @override
  String get aiProviderConnectionRetryButton => 'Zkusit znovu';

  @override
  String aiProviderConnectionVerifiedSubtitle(int count, int ms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelů dostupných na tvém účtu · odpověď za $ms ms',
      few: '$count modely dostupné na tvém účtu · odpověď za $ms ms',
      one: '1 model dostupný na tvém účtu · odpověď za $ms ms',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderConnectionVerifiedTitle => 'Připojení ověřeno';

  @override
  String aiProviderConnectKeyHelperLink(String url) {
    return 'Klíč získáš na $url';
  }

  @override
  String get aiProviderConnectKeyHiddenLabel => 'Skryto';

  @override
  String get aiProviderConnectKeyPrivacyHint =>
      'Tvůj API klíč nikdy neopustí toto zařízení.';

  @override
  String aiProviderConnectPageTitle(String providerName) {
    return 'Připojit $providerName';
  }

  @override
  String get aiProviderConnectSaveAndContinue => 'Uložit a pokračovat';

  @override
  String get aiProviderConnectSaveAsDraft => 'Uložit jako koncept';

  @override
  String get aiProviderConnectSavedAsDraftToast => 'Uloženo jako koncept';

  @override
  String get aiProviderConnectStepChoose => 'Vyber poskytovatele';

  @override
  String get aiProviderConnectStepConnect => 'Připojit';

  @override
  String get aiProviderConnectStepReview => 'Zkontrolovat';

  @override
  String get aiProviderDetailAddModelButton => 'Přidat model';

  @override
  String get aiProviderDetailApiKeyLabel => 'API klíč';

  @override
  String get aiProviderDetailBackTooltip => 'Zpět';

  @override
  String get aiProviderDetailBaseUrlLabel => 'Základní URL';

  @override
  String get aiProviderDetailConnectionTitle => 'Připojení';

  @override
  String get aiProviderDetailDangerZoneTitle => 'Nebezpečná zóna';

  @override
  String get aiProviderDetailDisplayNameLabel => 'Zobrazované jméno';

  @override
  String get aiProviderDetailEditButton => 'Upravit';

  @override
  String get aiProviderDetailEditTooltip => 'Upravit poskytovatele';

  @override
  String get aiProviderDetailLoadError =>
      'Poskytovatele se nepodařilo načíst. Zkus to znovu z nastavení AI.';

  @override
  String get aiProviderDetailMissingMessage =>
      'Tento poskytovatel již není dostupný.';

  @override
  String aiProviderDetailModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modelů · $count',
      many: 'Modelů · $count',
      few: 'Modely · $count',
      one: 'Model · 1',
      zero: 'Modely',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderDetailNoModelsMessage =>
      'Zatím žádné modely. Přidej jeden, abys mohl tohoto poskytovatele používat.';

  @override
  String get aiProviderDetailPageTitle => 'Detail poskytovatele';

  @override
  String get aiProviderDetailProfilesUsingTitle =>
      'Profily využívající tohoto poskytovatele';

  @override
  String get aiProviderDetailRemoveButton => 'Odstranit poskytovatele';

  @override
  String get aiProviderDetailRemoveDescription =>
      'Smaže poskytovatele a všechny modely, které jej používají. Tuto akci nelze vrátit.';

  @override
  String get aiProviderDetailRemoveTitle => 'Odstranit tohoto poskytovatele';

  @override
  String get aiProviderDetailValueUnset => 'Nenastaveno';

  @override
  String get aiProviderElevenLabsName => 'ElevenLabs';

  @override
  String get aiProviderGeminiName => 'Google Gemini';

  @override
  String get aiProviderGenericOpenAiName => 'Kompatibilní s OpenAI';

  @override
  String get aiProviderMeliousName => 'Melious.ai';

  @override
  String get aiProviderMistralName => 'Mistral';

  @override
  String get aiProviderNebiusAiStudioName => 'Nebius AI Studio';

  @override
  String get aiProviderOllamaName => 'Ollama';

  @override
  String get aiProviderOmlxName => 'oMLX (lokálně)';

  @override
  String get aiProviderOpenAiName => 'OpenAI';

  @override
  String get aiProviderOpenRouterName => 'OpenRouter';

  @override
  String get aiProviderSherpaName => 'sherpa-onnx (v zařízení)';

  @override
  String get aiProviderTaglineAlibaba =>
      'Modely Qwen · multimodální · dlouhý kontext';

  @override
  String get aiProviderTaglineAnthropic => 'Rodina Claude · dlouhý kontext';

  @override
  String get aiProviderTaglineElevenLabs => 'Přirozené hlasy pro čtení nahlas';

  @override
  String get aiProviderTaglineGemini => 'Multimodální · přepis zvuku';

  @override
  String get aiProviderTaglineMelious =>
      'Hostováno v EU · dynamický katalog · eko směrování';

  @override
  String get aiProviderTaglineOllama => 'Běží lokálně · bez cloudových volání';

  @override
  String get aiProviderTaglineOmlx =>
      'Lokální MLX inference · kompatibilní s OpenAI';

  @override
  String get aiProviderTaglineOpenAi => 'Rodina GPT · vize + uvažování';

  @override
  String get aiProviderTinyAsrName => 'TinyASR (v zařízení)';

  @override
  String get aiProviderUnknownName => 'AI poskytovatel';

  @override
  String get aiProviderVoxtralName => 'Voxtral (lokální)';

  @override
  String get aiProviderWhisperName => 'Whisper (lokální)';

  @override
  String get aiResponseDeleteCancel => 'Zrušit';

  @override
  String get aiResponseDeleteConfirm => 'Smazat';

  @override
  String get aiResponseDeleteError =>
      'Nepodařilo se smazat odpověď AI. Prosím, zkuste to znovu.';

  @override
  String get aiResponseDeleteTitle => 'Smazat AI odpověď';

  @override
  String get aiResponseDeleteWarning =>
      'Jste si jistý, že chcete tuto AI odpověď smazat? To nelze vzít zpět.';

  @override
  String get aiResponseShowLess => 'Zobrazit méně';

  @override
  String get aiResponseShowMore => 'Zobrazit více';

  @override
  String get aiRunningActivityOpenProgress => 'Zobrazit průběh AI';

  @override
  String get aiRunningAnalyzingImage => 'Analyzuji obrázek';

  @override
  String get aiRunningGeneratingImage => 'Generuji obrázek';

  @override
  String get aiRunningSummarizingRecording => 'Shrnuji nahrávku';

  @override
  String get aiRunningTranscribingAudio => 'Přepisuji zvuk';

  @override
  String get aiRunningWorking => 'AI pracuje';

  @override
  String get aiRunningWritingPrompt => 'Píšu prompt';

  @override
  String get aiSettingsAddedLabel => 'Přidáno';

  @override
  String get aiSettingsAddModelButton => 'Přidat model';

  @override
  String get aiSettingsAddModelErrorDescription =>
      'Při přidávání modelu se něco pokazilo. Zkus to prosím znovu.';

  @override
  String get aiSettingsAddModelErrorTitle => 'Model se nepodařilo přidat';

  @override
  String get aiSettingsAddModelTooltip =>
      'Přidat tento model ke svému poskytovateli';

  @override
  String get aiSettingsAddProfileButton => 'Přidat profil';

  @override
  String get aiSettingsAddProviderButton => 'Přidat poskytovatele';

  @override
  String get aiSettingsAddSkillButton => 'Přidat dovednost psaní';

  @override
  String get aiSettingsAgentWakeConcurrencyDescription =>
      'Zvol, kolik různých agentů může současně spouštět inferenci. Vyšší hodnoty zrychlí odpovědi, ale více zatíží poskytovatele i zařízení.';

  @override
  String get aiSettingsAgentWakeConcurrencyLabel => 'Souběžná probuzení agentů';

  @override
  String get aiSettingsClearAllFiltersTooltip => 'Vymazat všechny filtry';

  @override
  String get aiSettingsClearFiltersButton => 'Vymazat';

  @override
  String get aiSettingsCounterModels => 'Modely';

  @override
  String get aiSettingsCounterProfiles => 'Profily';

  @override
  String get aiSettingsCounterProviders => 'Poskytovatelé';

  @override
  String get aiSettingsDefaultProfileDescription =>
      'Záložní profil pro agenty bez nastaveného modelu na tomto zařízení.';

  @override
  String get aiSettingsDefaultWakeCadenceDescription =>
      'Jak často se asistenti úkolů sami aktualizují, když to neurčuje úkol ani jeho kategorie. „Nejvýše každou hodinu“ se přesto aktualizuje hned po nahrávce, zastaveném časovači nebo dokončeném úkolu a do minuty po obrázku.';

  @override
  String get aiSettingsEmptyDescription =>
      'Přidej jednoho a odemkni přepis, rozpoznávání obrázků, generování obrázků a sémantické vyhledávání.';

  @override
  String get aiSettingsEmptyTitle => 'Zatím žádní poskytovatelé';

  @override
  String aiSettingsFilterByCapabilityTooltip(String capability) {
    return 'Filtrovat podle schopnosti $capability';
  }

  @override
  String aiSettingsFilterByProviderTooltip(String provider) {
    return 'Filtrovat podle $provider';
  }

  @override
  String get aiSettingsFilterByReasoningTooltip =>
      'Filtrovat podle schopnosti uvažování';

  @override
  String get aiSettingsFtueBannerDescription =>
      'Trvá asi minutu. Lotti za tebe nastaví modely a počáteční profil.';

  @override
  String get aiSettingsFtueBannerStartButton => 'Spustit nastavení';

  @override
  String get aiSettingsFtueBannerTitle =>
      'Přidej svého prvního AI poskytovatele';

  @override
  String get aiSettingsModalityAudio => 'Audio';

  @override
  String get aiSettingsModalityText => 'Text';

  @override
  String get aiSettingsModalityVision => 'Obraz';

  @override
  String get aiSettingsNoDefaultProfile => 'Žádný výchozí profil';

  @override
  String get aiSettingsNoModelsConfigured =>
      'Nejsou nakonfigurovány žádné AI modely';

  @override
  String get aiSettingsNoProvidersConfigured =>
      'Nejsou nakonfigurovány žádní poskytovatelé AI';

  @override
  String get aiSettingsPageLead =>
      'Nakonfiguruj AI poskytovatele, modely, které Lotti může volat, a inferenční profily, které rozhodují, který model zpracovává který úkol.';

  @override
  String get aiSettingsPageTitle => 'Nastavení AI';

  @override
  String get aiSettingsReasoningLabel => 'Uvažování';

  @override
  String get aiSettingsRemoveModelTooltip =>
      'Odebrat tento model od svého poskytovatele';

  @override
  String get aiSettingsSearchHint => 'Hledat v nastavení AI';

  @override
  String get aiSettingsSearchHintShort => 'Hledat';

  @override
  String get aiSettingsTabModels => 'Modely';

  @override
  String get aiSettingsTabProfiles => 'Profily';

  @override
  String get aiSettingsTabProviders => 'Poskytovatelé';

  @override
  String get aiSettingsTabSkills => 'Dovednosti psaní';

  @override
  String get aiSetupPreviewAcceptButton => 'Přijmout a dokončit';

  @override
  String get aiSetupPreviewAlreadyAddedSectionLabel => 'Již přidané';

  @override
  String aiSetupPreviewCategoryFooter(String categoryName) {
    return 'Vytvořit testovací kategorii $categoryName pro vyzkoušení.';
  }

  @override
  String aiSetupPreviewConnectedHeader(String providerName) {
    return '$providerName připojeno';
  }

  @override
  String get aiSetupPreviewCustomizeButton => 'Přizpůsobit';

  @override
  String get aiSetupPreviewLead =>
      'Zkontroluj, co Lotti přidá. Odškrtni, co nechceš — vždy to můžeš nastavit ručně později.';

  @override
  String get aiSetupPreviewLiveBadge => 'Živě';

  @override
  String aiSetupPreviewModalTitle(String providerName) {
    return 'Nastavení $providerName';
  }

  @override
  String get aiSetupPreviewModelsSectionLabel => 'Modely';

  @override
  String get aiSetupPreviewProfileSectionLabel => 'Inferenční profil';

  @override
  String get aiSetupPreviewProfileSetActiveBadge => 'Aktivovat';

  @override
  String aiSetupResultBulletCategoryCreated(String categoryName) {
    return 'Vytvořena testovací kategorie $categoryName';
  }

  @override
  String aiSetupResultBulletCategoryReused(String categoryName) {
    return 'Použije se existující testovací kategorie $categoryName';
  }

  @override
  String aiSetupResultBulletModels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nakonfigurováno $count modelů',
      few: 'Nakonfigurovány $count modely',
      one: 'Nakonfigurován 1 model',
    );
    return '$_temp0';
  }

  @override
  String aiSetupResultBulletProfile(String profileName) {
    return 'Vytvořen inferenční profil $profileName';
  }

  @override
  String aiSetupResultErrorsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problémů',
      few: '$count problémy',
      one: '1 problém',
    );
    return '$_temp0 při nastavení';
  }

  @override
  String aiSetupResultHeader(String providerName) {
    return '$providerName je připojeno';
  }

  @override
  String aiSetupResultKnownModelsMissing(String providerName) {
    return 'Nepodařilo se najít požadované konfigurace modelů pro $providerName';
  }

  @override
  String get aiSetupResultLead =>
      'Vše jsme za tebe nastavili. Funkce AI jsou připraveny v tvém deníku.';

  @override
  String aiSetupResultModalTitle(String providerName) {
    return '$providerName připraveno';
  }

  @override
  String get aiSetupResultStartUsingButton => 'Začít používat AI';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Vytváří optimalizované modely, výzvy a testovací kategorii';

  @override
  String aiSetupWizardDescription(String providerName) {
    return 'Nastavte nebo aktualizujte modely, výzvy a testovací kategorii pro $providerName';
  }

  @override
  String get aiSetupWizardRunButton => 'Spustit nastavení';

  @override
  String get aiSetupWizardRunLabel => 'Spustit průvodce nastavením';

  @override
  String get aiSetupWizardRunningButton => 'Probíhá...';

  @override
  String get aiSetupWizardSafeToRunMultiple =>
      'Bezpečné spustit vícekrát - existující položky budou zachovány';

  @override
  String get aiSetupWizardTitle => 'Průvodce nastavením AI';

  @override
  String get aiSkillNoProfileConfigured =>
      'Pro tento záznam není nastavený žádný AI profil, takže se nedalo nic spustit.';

  @override
  String get aiSummaryLoadFailed => 'Agenta tohoto úkolu se nepodařilo načíst';

  @override
  String get aiSummaryPlayTooltip => 'Přečíst shrnutí';

  @override
  String get aiSummaryPreparingTooltip => 'Příprava zvuku';

  @override
  String get aiSummaryRetry => 'Zkusit znovu';

  @override
  String get aiSummarySpeakTooltip => 'Přečíst souhrn nahlas lokálně';

  @override
  String get aiSummaryStopTooltip => 'Zastavit';

  @override
  String get aiSummaryThinkingLabel => 'Přemýšlí…';

  @override
  String get aiSummaryTtsUnavailable => 'Předčítání není k dispozici';

  @override
  String get aiTaskSummaryTitle => 'Shrnutí úkolu AI';

  @override
  String get aiTranscriptionNoModelConfigured =>
      'Zatím není nastavený žádný model pro převod řeči na text, takže tuhle nahrávku nešlo přepsat. Přidej si ho v nastavení AI a pak klepni na Zkusit znovu.';

  @override
  String get aiTranscriptionPickerDefaultBadge => 'Výchozí';

  @override
  String get aiTranscriptionPickerTitle => 'Vyber model pro přepis';

  @override
  String get apiKeyAddPageTitle => 'Přidat poskytovatele';

  @override
  String get apiKeyAuthenticationDescription => 'Zabezpeč své připojení k API';

  @override
  String get apiKeyAuthenticationTitle => 'Ověření';

  @override
  String get apiKeyAvailableModelsDescription =>
      'Rychle přidej předkonfigurované modely pro tohoto poskytovatele';

  @override
  String get apiKeyAvailableModelsTitle => 'Dostupné modely';

  @override
  String get apiKeyBaseUrlLabel => 'Základní URL';

  @override
  String get apiKeyDisplayNameHint => 'Zadej přívětivý název';

  @override
  String get apiKeyDisplayNameLabel => 'Zobrazovaný název';

  @override
  String get apiKeyDynamicModelsDescription =>
      'Prohledej živý katalog modelů tohoto poskytovatele a přidej jakýkoli model';

  @override
  String get apiKeyEditGoBackButton => 'Zpět';

  @override
  String get apiKeyEditLoadError =>
      'Nepodařilo se načíst konfiguraci API klíče';

  @override
  String get apiKeyEditLoadErrorRetry =>
      'Zkus to prosím znovu nebo kontaktuj podporu';

  @override
  String get apiKeyEditPageTitle => 'Upravit poskytovatele';

  @override
  String get apiKeyHideTooltip => 'Skrýt API klíč';

  @override
  String get apiKeyInputHint => 'Zadej svůj API klíč';

  @override
  String get apiKeyInputLabel => 'API klíč';

  @override
  String apiKeyKnownModelInputLabel(String modalities) {
    return 'Vstup: $modalities';
  }

  @override
  String apiKeyKnownModelOutputLabel(String modalities) {
    return 'Výstup: $modalities';
  }

  @override
  String get apiKeyProviderConfigDescription =>
      'Nakonfiguruj nastavení poskytovatele AI inference';

  @override
  String get apiKeyProviderConfigTitle => 'Konfigurace poskytovatele';

  @override
  String get apiKeyProviderTypeHint => 'Vyber typ poskytovatele';

  @override
  String get apiKeyProviderTypeLabel => 'Typ poskytovatele';

  @override
  String get apiKeyShowTooltip => 'Zobrazit API klíč';

  @override
  String get appClosingMessage => 'Ukládám všechno. Chvilku vydrž.';

  @override
  String get appClosingTitle => 'Zavírám Lotti…';

  @override
  String get audioPlayerPause => 'Pozastavit zvuk';

  @override
  String get audioPlayerPlay => 'Přehrát zvuk';

  @override
  String audioPlayerPosition(String current, String total) {
    return '$current z $total';
  }

  @override
  String get audioPlayerSeekHint =>
      'Přejetím nahoru nebo dolů posuň přehrávání; klepnutím nebo tažením procházej záznam.';

  @override
  String audioPlayerSpeed(String speed) {
    return 'Rychlost přehrávání: $speed';
  }

  @override
  String get audioPlayerTimeline => 'Časová osa zvuku';

  @override
  String get audioPlayerWaveform => 'Zvuková křivka';

  @override
  String get audioRecordingDiscardDialogBody =>
      'Tahle nahrávka se smaže. Nevytvoří se žádný audiozáznam, přepis ani shrnutí úkolu.';

  @override
  String get audioRecordingDiscardDialogCancel => 'Pokračovat v nahrávání';

  @override
  String get audioRecordingDiscardDialogConfirm => 'Zahodit';

  @override
  String get audioRecordingDiscardDialogTitle => 'Zahodit nahrávku?';

  @override
  String get audioRecordingLive => 'Nahrávání zahájeno';

  @override
  String get audioRecordingPause => 'Pozastavit';

  @override
  String get audioRecordingResume => 'Pokračovat';

  @override
  String get audioRecordings => 'Audiozáznamy';

  @override
  String get audioRecordingStop => 'Stop';

  @override
  String get avatarCropHint => 'Tažením posuneš · stažením přiblížíš';

  @override
  String get avatarCropPreviewLabel => 'Takhle to bude vypadat v seznamu';

  @override
  String get avatarCropTitle => 'Vyber obličej';

  @override
  String get avatarCropUse => 'Použít fotku';

  @override
  String backfillAdvancedRecoveryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count akcí',
      few: '$count akce',
      one: '1 akce',
    );
    return '$_temp0';
  }

  @override
  String get backfillAdvancedRecoveryTitle => 'Pokročilé obnovení';

  @override
  String get backfillAskPeersConfirmAccept => 'Zeptat se peerů';

  @override
  String backfillAskPeersConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Toto vrátí všech $count neřešitelných záznamů sekvenčního logu zpět na chybějící, aby se normální backfill znovu zeptal peerů. Peeři, kteří data stále mají, odpoví; skutečně neobnovitelné záznamy se znovu stáhnou po 7denní amnestii.',
      few:
          'Toto vrátí všechny $count neřešitelné záznamy sekvenčního logu zpět na chybějící, aby se normální backfill znovu zeptal peerů. Peeři, kteří data stále mají, odpoví; skutečně neobnovitelné záznamy se znovu stáhnou po 7denní amnestii.',
      one: 'Toto vrátí 1 neřešitelný záznam sekvenčního logu zpět na chybějící, aby se normální backfill znovu zeptal peerů. Peeři, kteří data stále mají, odpoví; skutečně neobnovitelné záznamy se znovu stáhnou po 7denní amnestii.',
    );
    return '$_temp0';
  }

  @override
  String get backfillAskPeersConfirmTitle =>
      'Zeptat se peerů znovu na neřešitelné záznamy?';

  @override
  String get backfillAskPeersDescription =>
      'Vrátí každý neřešitelný záznam sekvenčního logu zpět na chybějící a nechá normální backfill znovu se zeptat peerů.';

  @override
  String get backfillAskPeersProcessing => 'Znovu otevírám…';

  @override
  String get backfillAskPeersTitle => 'Zeptat se peerů na neřešitelné';

  @override
  String backfillAskPeersTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zeptat se peerů na $count záznamů',
      few: 'Zeptat se peerů na $count záznamy',
      one: 'Zeptat se peerů na 1 záznam',
    );
    return '$_temp0';
  }

  @override
  String get backfillCatchUpDescription =>
      'Stáhni od peerů nedávné chybějící položky hned teď.';

  @override
  String get backfillClocksDescription =>
      'Doplň vektorové hodiny definicím nastavení (kategoriím, štítkům, návykům, nástěnkám, měřitelným veličinám a slovníkovým výrazům), odkazům mezi záznamy, entitám agentů a odkazům agentů, které byly uloženy bez nich, aby je tvá další zařízení mohla seřadit a přijmout. Stačí to spustit na jednom zařízení.';

  @override
  String get backfillClocksFailed => 'Vektorové hodiny se nepodařilo opravit';

  @override
  String get backfillClocksTitle => 'Vektorové hodiny';

  @override
  String get backfillClocksTrigger => 'Opravit vektorové hodiny';

  @override
  String backfillDevicesMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zařízení',
      few: '$count zařízení',
      one: '1 zařízení',
    );
    return '$_temp0';
  }

  @override
  String get backfillManualDescription =>
      'Požádejte o všechny chybějící záznamy bez ohledu na jejich stáří. Použijte toto pro obnovení starších mezer ve synchronizaci.';

  @override
  String get backfillManualProcessing => 'Probíhá zpracování...';

  @override
  String get backfillManualTitle => 'Ruční doplnění';

  @override
  String get backfillManualTrigger => 'Požádat o chybějící záznamy';

  @override
  String get backfillRecordsAgentEntities => 'Entity agentů';

  @override
  String get backfillRecordsAgentLinks => 'Odkazy agentů';

  @override
  String get backfillRecordsAiConfigs => 'Nastavení AI';

  @override
  String get backfillRecordsConsumptionEvents => 'Události využití AI';

  @override
  String get backfillRecordsDefinitions => 'Definice nastavení';

  @override
  String get backfillRecordsEmbeddingVectors => 'Vektory';

  @override
  String get backfillRecordsEmbeddingVectorsHeld => 'Čekající vektory';

  @override
  String get backfillRecordsEntryLinks => 'Odkazy mezi záznamy';

  @override
  String get backfillRecordsHint =>
      'Včetně smazaných. Synchronizovaná zařízení tu ukazují stejná čísla; sledované čítače se mezi nimi mohou lišit.';

  @override
  String get backfillRecordsJournal => 'Záznamy deníku';

  @override
  String get backfillRecordsNotifications => 'Oznámení';

  @override
  String get backfillRecordsTitle => 'Záznamy na tomto zařízení';

  @override
  String get backfillReRequestDescription =>
      'Požádejte znovu o položky, které byly požadovány, ale nikdy nedoručeny. Použijte toto, když jsou odpovědi zaseknuté.';

  @override
  String get backfillReRequestProcessing => 'Znovu se žádá...';

  @override
  String get backfillReRequestTitle => 'Znovu požádat o čekající';

  @override
  String get backfillReRequestTrigger => 'Požádat znovu o čekající položky';

  @override
  String get backfillResetUnresolvableDescription =>
      'Resetuje záznamy označené jako neřešitelné zpět na chybějící, aby mohly být znovu požadovány. Použijte po opětovném naplnění sekvenčního logu.';

  @override
  String get backfillResetUnresolvableProcessing => 'Resetování...';

  @override
  String get backfillResetUnresolvableTitle => 'Resetovat neřešitelné';

  @override
  String get backfillResetUnresolvableTrigger =>
      'Resetovat neřešitelné záznamy';

  @override
  String get backfillRetireStuckConfirmAccept => 'Vyřadit nyní';

  @override
  String backfillRetireStuckConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Označí $count aktuálně otevřených (chybějících nebo požadovaných) záznamů sekvenčního logu jako neřešitelných. Použij k odblokování watermarku, když jsou záznamy zaseknuté, aniž by uplynulo 7denní okno amnestie. Záznamy lze později vzkřísit, pokud jejich data dorazí na disk s platnými vektorovými hodinami.',
      few:
          'Označí $count aktuálně otevřené (chybějící nebo požadované) záznamy sekvenčního logu jako neřešitelné. Použij k odblokování watermarku, když jsou záznamy zaseknuté, aniž by uplynulo 7denní okno amnestie. Záznamy lze později vzkřísit, pokud jejich data dorazí na disk s platnými vektorovými hodinami.',
      one: 'Označí 1 aktuálně otevřený (chybějící nebo požadovaný) záznam sekvenčního logu jako neřešitelný. Použij k odblokování watermarku, když jsou záznamy zaseknuté, aniž by uplynulo 7denní okno amnestie. Záznamy lze později vzkřísit, pokud jejich data dorazí na disk s platnými vektorovými hodinami.',
    );
    return '$_temp0';
  }

  @override
  String get backfillRetireStuckConfirmTitle =>
      'Vyřadit zaseknuté záznamy nyní?';

  @override
  String get backfillRetireStuckDescription =>
      'Vynutí, aby se každý aktuálně otevřený chybějící nebo požadovaný záznam sekvenčního logu stal neřešitelným. Přeskakuje 7denní amnestii — používej jen pro zaseknuté řádky blokující watermark.';

  @override
  String get backfillRetireStuckProcessing => 'Vyřazování…';

  @override
  String get backfillRetireStuckTitle => 'Vyřadit zaseknuté záznamy';

  @override
  String backfillRetireStuckTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vyřadit $count zaseknutých záznamů',
      few: 'Vyřadit $count zaseknuté záznamy',
      one: 'Vyřadit 1 zaseknutý záznam',
    );
    return '$_temp0';
  }

  @override
  String get backfillStatsBackfilled => 'Doplněno';

  @override
  String get backfillStatsBurned => 'Anulováno';

  @override
  String get backfillStatsByDevice => 'Sledované čítače podle zařízení';

  @override
  String get backfillStatsDeleted => 'Smazáno';

  @override
  String get backfillStatsMissing => 'Chybí';

  @override
  String get backfillStatsNoData => 'Žádná dostupná data synchronizace';

  @override
  String get backfillStatsReceived => 'Přijato';

  @override
  String get backfillStatsRefresh => 'Aktualizovat statistiky';

  @override
  String get backfillStatsRequested => 'Požadováno';

  @override
  String get backfillStatsSkipped => 'Přeskočeno';

  @override
  String backfillStatsThisDevice(String name) {
    return '$name (toto zařízení)';
  }

  @override
  String get backfillStatsTitle => 'Statistiky synchronizace';

  @override
  String get backfillStatsTrackedCounters => 'Sledované čítače';

  @override
  String get backfillStatsUnresolvable => 'Nevyřešitelné';

  @override
  String get backfillStatusInboundQueue => 'Příchozí fronta';

  @override
  String get backfillStatusMissing => 'Chybí';

  @override
  String get backfillToggleDescription =>
      'Žádá o chybějící položky za posledních 24 hodin.';

  @override
  String get backfillToggleTitle => 'Automatické zpětné doplňování';

  @override
  String get basicSettings => 'Základní nastavení';

  @override
  String get calendarHasPlanLabel => 'Má plán';

  @override
  String get calendarTodayLabel => 'Dnes';

  @override
  String get cancelButton => 'Zrušit';

  @override
  String get categoryActiveDescription =>
      'Neaktivní kategorie se nebudou zobrazovat ve výběrových seznamech';

  @override
  String get categoryActiveSwitchDescription => 'Volitelné pro nové záznamy';

  @override
  String get categoryAgentWakeCadenceDescription =>
      'Platí pro každý úkol v této kategorii, který nemá vlastní frekvenci, i pro existující úkoly.';

  @override
  String get categoryAiDefaultsDescription =>
      'Nastav výchozí AI profil a šablonu agenta pro nové úkoly v této kategorii';

  @override
  String get categoryAiDefaultsTitle => 'Výchozí hodnoty AI';

  @override
  String get categoryAutomaticAgentWakesDescription =>
      'Nech asistenta v této kategorii, ať se sám aktualizuje při změně úkolu. Platí pro nové úkoly; stávající si ponechají vlastní nastavení.';

  @override
  String get categoryAutomaticAgentWakesLabel =>
      'Probouzet asistenta automaticky';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Automaticky přepisovat nové audio, analyzovat nové obrázky, shrnovat pull requesty a popisovat dokumenty, které upravíš, v této kategorii';

  @override
  String get categoryAutomaticInferenceLabel => 'Automatická inference';

  @override
  String get categoryCreationError => 'Nepodařilo se vytvořit kategorii.';

  @override
  String get categoryCrumbMovedOut => 'Bez kategorie';

  @override
  String categoryCrumbMovedTo(String category) {
    return 'Nyní v kategorii $category';
  }

  @override
  String get categoryDayPlanDescription =>
      'Zpřístupnit tuto kategorii pro výběr v denním plánu';

  @override
  String get categoryDayPlanLabel => 'Denní plánování';

  @override
  String get categoryDefaultEventTemplateHint => 'Vyber šablonu…';

  @override
  String get categoryDefaultEventTemplateLabel =>
      'Výchozí šablona agenta událostí';

  @override
  String get categoryDefaultLanguageDescription =>
      'Nastav výchozí jazyk pro úkoly v této kategorii';

  @override
  String get categoryDefaultProfileHint => 'Vyber profil…';

  @override
  String get categoryDefaultTemplateHint => 'Vyber šablonu…';

  @override
  String get categoryDefaultTemplateLabel => 'Výchozí šablona agenta';

  @override
  String get categoryDeleteConfirm => 'Ano, smazat tuto kategorii';

  @override
  String get categoryDeleteConfirmation =>
      'Tuto akci nelze vrátit zpět. Všechny položky v této kategorii zůstanou, ale již nebudou přiřazeny k žádné kategorii.';

  @override
  String get categoryDeleteTitle => 'Smazat kategorii?';

  @override
  String get categoryFavoriteBadgeLabel => 'Oblíbená';

  @override
  String get categoryFavoriteDescription =>
      'Označit tuto kategorii jako oblíbenou';

  @override
  String get categoryIconChooseHint => 'Vyber ikonu';

  @override
  String get categoryIconCreateHint => 'Vyber ikonu';

  @override
  String get categoryIconEditHint => 'Vyber jinou ikonu';

  @override
  String get categoryIconLabel => 'Ikona';

  @override
  String get categoryIconPickerTitle => 'Vybrat ikonu';

  @override
  String get categoryKnowledgeBriefHint =>
      'Aplikace ve Flutteru, repozitář na github.com/…, testy přes make test, …';

  @override
  String get categoryKnowledgeBriefLabel => 'Znalosti o kategorii';

  @override
  String get categoryKnowledgeBriefSectionDescription =>
      'Co by měl vědět každý AI prompt pro úkoly v této kategorii: o co jde, kde je kód, konvence, úskalí. Vkládá se doslova.';

  @override
  String get categoryKnowledgeBriefSectionTitle => 'Znalosti o kategorii';

  @override
  String get categoryNameRequired => 'Název kategorie je povinný';

  @override
  String get categoryNotFound => 'Kategorie nenalezena';

  @override
  String get categoryPrivateBadgeLabel => 'Soukromá';

  @override
  String get categoryPrivateDescription =>
      'Viditelné pouze při zobrazení soukromých záznamů';

  @override
  String get categorySearchPlaceholder => 'Vyhledávat kategorie…';

  @override
  String get changeSetCardTitle => 'Navržené změny';

  @override
  String get changeSetConfirmAll => 'Potvrdit vše';

  @override
  String get changeSetConfirmError => 'Nepodařilo se použít změnu';

  @override
  String get changeSetItemConfirmed => 'Změna použita';

  @override
  String changeSetItemConfirmedWithWarning(String warning) {
    return 'Použito s upozorněním: $warning';
  }

  @override
  String get changeSetItemRejected => 'Změna zamítnuta';

  @override
  String changeSetPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count čekajících',
      few: '$count čekající',
      one: '1 čekající',
    );
    return '$_temp0';
  }

  @override
  String get changeSetSwipeConfirm => 'Potvrdit';

  @override
  String get changeSetSwipeReject => 'Zamítnout';

  @override
  String get chatInputCancelRealtime => 'Zrušit (Esc)';

  @override
  String get chatInputCancelRecording => 'Zrušit nahrávání (Esc)';

  @override
  String get chatInputConfigureModel => 'Konfigurovat model';

  @override
  String get chatInputFinishRecording => 'Hotovo — před odesláním si to přečti';

  @override
  String get chatInputHintDefault => 'Ptejte se na své úkoly a produktivitu...';

  @override
  String get chatInputHintSelectModel => 'Vyber model pro zahájení chatu';

  @override
  String get chatInputKeyboardHint => 'Enter odešle · Shift+Enter nový řádek';

  @override
  String get chatInputListening => 'Naslouchám...';

  @override
  String get chatInputMentionsLabel => 'Návrhy';

  @override
  String get chatInputNoAudioRecorded =>
      'Nebyl nahrán žádný zvuk. Zkus to znovu.';

  @override
  String get chatInputPleaseWait => 'Počkej prosím...';

  @override
  String get chatInputProcessing => 'Zpracování...';

  @override
  String get chatInputRecordingFailed => 'Nahrávání selhalo. Zkus to znovu.';

  @override
  String get chatInputRecordingNoAudioModel =>
      'Zatím není nastavený žádný přepisovací model. Přidej v nastavení AI model podporující zvuk.';

  @override
  String get chatInputRecordingNoAudioModelKept =>
      'Zatím není nastavený žádný přepisovací model. Nahrávka je uložená v zápisníku. Přidej v nastavení AI model podporující zvuk.';

  @override
  String get chatInputRecordingNoMicPermission =>
      'Lotti nemůže použít mikrofon. Povol Lotti přístup k mikrofonu v nastavení systému.';

  @override
  String get chatInputRecordVoice => 'Nahrát hlasovou zprávu';

  @override
  String get chatInputSendTooltip => 'Odeslat zprávu';

  @override
  String get chatInputStopRealtime => 'Zastavit živý přepis';

  @override
  String get chatInputStopTooltip => 'Zastavit';

  @override
  String get chatInputStopTranscribe => 'Zastavit a přepsat';

  @override
  String get chatInputTranscriptionFailed =>
      'Přepis nahrávky se nezdařil. Zkus to prosím znovu.';

  @override
  String get chatInputTranscriptionFailedKept =>
      'Přepis se nezdařil. Nahrávka je uložená v zápisníku, takže se nic neztratilo.';

  @override
  String get checkInAddNoteHint => 'Přidej poznámku…';

  @override
  String get checkInAvoidLabel => 'Raději se vyhnout';

  @override
  String checkInComposerSubtitle(String name, String day) {
    return 's $name · naposledy $day';
  }

  @override
  String checkInComposerSubtitleNoContact(String name) {
    return 's $name · zatím žádný check-in';
  }

  @override
  String checkInComposerWithName(String name) {
    return 's $name';
  }

  @override
  String checkInContextSummary(String type, String time, String duration) {
    return '$type · $time · $duration';
  }

  @override
  String get checkInDeleteConfirmMessage =>
      'Smazat tento záznam? Tohle nelze vrátit zpět.';

  @override
  String get checkInDictateButton => 'Diktovat';

  @override
  String get checkInDiscardDraftAudioKeptMessage =>
      'Zahodit tento check-in? Nahrávka zůstane v deníku.';

  @override
  String get checkInDiscardDraftMessage =>
      'Zahodit tento check-in? Nic se neuložilo.';

  @override
  String get checkInDiscardDraftRecordingMessage =>
      'Zahodit tento check-in i nahrávku? Nahrávka se smaže.';

  @override
  String get checkInDiscardRecording => 'Zahodit';

  @override
  String get checkInDiscardRecordingBody =>
      'Zvuk se smaže. Tvůj check-in zůstane otevřený.';

  @override
  String get checkInDurationChip => 'Délka';

  @override
  String checkInDurationChipSemantics(String duration) {
    return 'Délka: $duration. Změnit';
  }

  @override
  String get checkInDurationQuickPickHint =>
      'Klepni na délku a uloží se, nebo otoč kolečkem.';

  @override
  String checkInDurationSemanticsLabel(String label) {
    return 'Nastavit délku na $label';
  }

  @override
  String get checkInEditTitle => 'Upravit záznam';

  @override
  String get checkInErrorCreateFailed =>
      'Záznam se nepodařilo uložit. Zkus to prosím znovu.';

  @override
  String get checkInErrorDeleteFailed =>
      'Záznam se nepodařilo smazat. Zkus to prosím znovu.';

  @override
  String get checkInInteractionCall => 'Hovor';

  @override
  String get checkInInteractionInPerson => 'Osobně';

  @override
  String get checkInInteractionLabel => 'Jak jste se spojili?';

  @override
  String get checkInInteractionMessage => 'Zpráva';

  @override
  String get checkInInteractionOther => 'Jinak';

  @override
  String get checkInInteractionVideoCall => 'Videohovor';

  @override
  String get checkInMicrophoneDeniedBody =>
      'Zapni ho pro Lotti v nastavení systému a pak klepni na Diktovat. Nic se nenahrálo.';

  @override
  String get checkInMicrophoneDeniedCalloutTitle => 'Povol přístup k mikrofonu';

  @override
  String get checkInMoreCaptionFeeling => 'Pocit';

  @override
  String get checkInNarrativeHint => 'O čem jste mluvili? Stačí jeden řádek.';

  @override
  String get checkInNoDuration => 'Bez délky';

  @override
  String get checkInOpenSettingsButton => 'Otevřít nastavení';

  @override
  String get checkInPayAttentionLabel => 'Příště se zaměřit na';

  @override
  String get checkInPreparingLabel => 'Příprava zvuku…';

  @override
  String get checkInRecorderBusyBody =>
      'Nejdřív ji zastav v indikátoru nahrávání a pak to zkus znovu. Nic nového se nenahrálo.';

  @override
  String get checkInRecorderBusyTitle => 'Už běží jiná nahrávka';

  @override
  String get checkInRecordingFailedBody =>
      'Mikrofon se nepodařilo spustit. Zkus to znovu, nebo check-in napiš. Nic se nenahrálo.';

  @override
  String get checkInRecordingFailedTitle => 'Nahrávání se nespustilo';

  @override
  String get checkInRecordingNotSavedBody =>
      'Nahrávku se nepodařilo uložit. Zkus to znovu, nebo check-in napiš.';

  @override
  String get checkInRecordingNotSavedTitle => 'Nahrávku se nepodařilo uložit';

  @override
  String get checkInRemoveTake => 'Odebrat nahrávku';

  @override
  String get checkInRowDetails => 'Témata a příště';

  @override
  String get checkInSaveBlockedEmpty => 'Napiš pár slov, aby šlo uložit';

  @override
  String get checkInSaveButton => 'Uložit check-in';

  @override
  String get checkInSaveShortButton => 'Uložit';

  @override
  String checkInSaveShortcutHint(String shortcut) {
    return '$shortcut pro uložení';
  }

  @override
  String get checkInSentimentDelightful => 'Skvělé';

  @override
  String get checkInSentimentDifficult => 'Těžké';

  @override
  String get checkInSentimentGood => 'Dobré';

  @override
  String get checkInSentimentLabel => 'Jaké to bylo?';

  @override
  String get checkInSentimentNeutral => 'Neutrální';

  @override
  String get checkInSentimentOptional =>
      'Volitelné. Agent to nikdy nevyplňuje.';

  @override
  String get checkInSentimentStrained => 'Napjaté';

  @override
  String get checkInSourceCall =>
      'Z hovoru, který jsi zahájil/a z této stránky. Vše jde upravit.';

  @override
  String get checkInSourceDictation =>
      'Z toho, co jsi řekl/a v nahrávce. Vše jde upravit.';

  @override
  String get checkInSourceMessage =>
      'Ze zprávy, kterou jsi poslal/a z této stránky. Vše jde upravit.';

  @override
  String checkInSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minut',
      few: '$count minuty',
      one: '1 minuta',
    );
    return '$_temp0';
  }

  @override
  String checkInSpokenSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sekund',
      few: '$count sekundy',
      one: '1 sekunda',
    );
    return '$_temp0';
  }

  @override
  String get checkInStartedLabel => 'Začátek';

  @override
  String get checkInStatusPaused => 'Pozastaveno';

  @override
  String get checkInStatusRecording => 'Nahrává se';

  @override
  String get checkInTakeRemoved => 'Nahrávka odebrána';

  @override
  String get checkInTakeWordsFollow =>
      'Už můžeš uložit – slova dorazí později.';

  @override
  String checkInTimeChipSemantics(String time) {
    return 'Začátek: $time. Změnit';
  }

  @override
  String get checkInTopicsHint => 'Oddělená čárkami, např. práce, cestování';

  @override
  String get checkInTopicsLabel => 'Témata';

  @override
  String get checkInTranscriptionUnavailableTitle =>
      'Není nastavený žádný model pro přepis';

  @override
  String get checkInTranscriptMissingBody =>
      'Nahrávka zůstane uložená v deníku, i když tento záznam zahodíš. Zkus to za chvíli znovu.';

  @override
  String get checkInTranscriptUnavailable =>
      'V nastavení AI vyber výchozí inferenční profil s modelem pro přepis, nebo svůj kontakt zapiš.';

  @override
  String checkInTypeChipSemantics(String type) {
    return 'Typ: $type. Změnit';
  }

  @override
  String get checkInTypeInstead => 'Raději napsat';

  @override
  String checkInWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slov',
      few: '$count slova',
      one: '1 slovo',
    );
    return '$_temp0';
  }

  @override
  String get checklistAddAnother => 'Přidat další kontrolní seznam';

  @override
  String get checklistAddItem => 'Přidat položku';

  @override
  String checklistAiConfidenceLabel(String level) {
    return 'Jistota: $level';
  }

  @override
  String get checklistAiMarkComplete => 'Označit jako dokončeno';

  @override
  String get checklistAiSuggestionBody => 'Tato položka se zdá být dokončena:';

  @override
  String get checklistAiSuggestionTitle => 'Návrh AI';

  @override
  String checklistAllDoneCount(int count) {
    return 'Vše hotovo ($count)';
  }

  @override
  String checklistArchivedCount(int count) {
    return 'Archivováno: $count';
  }

  @override
  String get checklistCollapseTooltip => 'Sbalit';

  @override
  String checklistCompletedShort(int completed, int total) {
    return '$completed/$total hotovo';
  }

  @override
  String get checklistCopied => 'Kontrolní seznam zkopírován';

  @override
  String get checklistCopyAsText => 'Kopírovat jako text';

  @override
  String get checklistDelete => 'Smazat kontrolní seznam?';

  @override
  String get checklistDeleteAction => 'Smazat kontrolní seznam';

  @override
  String checklistDoneCount(int count) {
    return 'Hotovo: $count';
  }

  @override
  String get checklistExpandTooltip => 'Rozbalit';

  @override
  String get checklistExportFailed => 'Export selhal';

  @override
  String checklistItemApprovedInChat(String date) {
    return 'Schváleno tebou v chatu · $date';
  }

  @override
  String get checklistItemArchived => 'Položka archivována';

  @override
  String get checklistItemArchiveUndo => 'Zpět';

  @override
  String get checklistItemDeleteCancel => 'Zrušit';

  @override
  String get checklistItemDeleteConfirm => 'Potvrdit';

  @override
  String get checklistItemDeleted => 'Položka smazána';

  @override
  String get checklistItemDeleteWarning => 'Tuto akci nelze vrátit zpět.';

  @override
  String get checklistItemHint => 'Co je potřeba udělat?';

  @override
  String get checklistItemsReorder => 'Změnit pořadí položek';

  @override
  String get checklistItemSwipeArchive => 'Archivovat';

  @override
  String get checklistItemSwipeDelete => 'Smazat';

  @override
  String get checklistItemSwipeRestore => 'Obnovit';

  @override
  String get checklistNothingToExport => 'Žádné položky k exportu';

  @override
  String get checklistRename => 'Přejmenovat';

  @override
  String get checklistRenameTitle => 'Jak se jmenuje?';

  @override
  String get checklistShare => 'Sdílet';

  @override
  String checklistShowAllOpen(int count) {
    return 'Zobrazit všechny otevřené položky ($count)';
  }

  @override
  String get checklistsReorder => 'Změnit pořadí seznamů';

  @override
  String citationSource(String number) {
    return 'Zdroj $number';
  }

  @override
  String get clearButton => 'Vymazat';

  @override
  String get colorCustomLabel => 'Vlastní';

  @override
  String get colorLabel => 'Barva';

  @override
  String get commandPaletteGoTo => 'Přejít na';

  @override
  String get commandPaletteNoResults =>
      'Tvému hledání neodpovídají žádné dostupné příkazy';

  @override
  String get commandPaletteNothingFound => 'Tvému hledání nic neodpovídá';

  @override
  String get commandPaletteSearchEverythingHint =>
      'Hledej příkazy, úkoly, záznamy, projekty, události a lidi';

  @override
  String get commandPaletteSearchHint => 'Hledat příkazy…';

  @override
  String get commandPaletteSimilarTitles => 'Podobné názvy';

  @override
  String get commandPaletteTitle => 'Paleta příkazů';

  @override
  String get commonError => 'Chyba';

  @override
  String get commonLoading => 'Načítání...';

  @override
  String get commonUnknown => 'Neznámé';

  @override
  String get companionCardCollapse => 'Sbalit';

  @override
  String get companionCardCustomize => 'Přizpůsobit';

  @override
  String get companionCardDemo => 'Velikost pro ukázku';

  @override
  String get companionCardDockedLabel =>
      'Společník. Velikost změníš nebo ho skryješ v jeho možnostech.';

  @override
  String get companionCardExpand => 'Rozbalit';

  @override
  String get companionCardHide => 'Skrýt';

  @override
  String get companionCardLabel =>
      'Společník. Přetažením přesuneš, velikost změníš v jeho možnostech.';

  @override
  String get companionCardLarge => 'Velký';

  @override
  String get companionCardOptions => 'Možnosti společníka';

  @override
  String get companionCardReset => 'Obnovit polohu a velikost';

  @override
  String get companionCardResize => 'Změnit velikost';

  @override
  String get companionCardSmall => 'Malý';

  @override
  String get companionCardUsualSize => 'Obvyklá velikost';

  @override
  String get companionSettingsAdvancedLabel => 'Pokročilé';

  @override
  String get companionSettingsCharacterAunt => 'Teta';

  @override
  String get companionSettingsCharacterDescription =>
      'Kdo ti dělá společnost. Každá postava má vlastní oblečení; pleť, barva vlasů a drzost zůstanou, jak je nastavíš.';

  @override
  String get companionSettingsCharacterGrandpa => 'Děda';

  @override
  String get companionSettingsCharacterLabel => 'Postava';

  @override
  String get companionSettingsCharacterLotti => 'Lotti';

  @override
  String get companionSettingsCharacterUncle => 'Strejda';

  @override
  String get companionSettingsEyeColourAmber => 'Jantarové';

  @override
  String get companionSettingsEyeColourBlue => 'Modré';

  @override
  String get companionSettingsEyeColourBrown => 'Hnědé';

  @override
  String get companionSettingsEyeColourDarkBrown => 'Tmavě hnědé';

  @override
  String get companionSettingsEyeColourGreen => 'Zelené';

  @override
  String get companionSettingsEyeColourGrey => 'Šedé';

  @override
  String get companionSettingsEyeColourHazel => 'Oříškové';

  @override
  String get companionSettingsEyeColourLabel => 'Barva očí';

  @override
  String get companionSettingsFaceGroup => 'Pleť a oči';

  @override
  String get companionSettingsHairColourAuburn => 'Kaštanová';

  @override
  String get companionSettingsHairColourBlack => 'Černá';

  @override
  String get companionSettingsHairColourBlue => 'Modrá';

  @override
  String get companionSettingsHairColourBrown => 'Hnědá';

  @override
  String get companionSettingsHairColourGrey => 'Šedá';

  @override
  String get companionSettingsHairColourLabel => 'Barva vlasů';

  @override
  String get companionSettingsHairColourLavender => 'Levandulová';

  @override
  String get companionSettingsHairColourPink => 'Růžová';

  @override
  String get companionSettingsHairColourSilver => 'Stříbrná';

  @override
  String get companionSettingsHairColourWhite => 'Bílá';

  @override
  String get companionSettingsHairGroup => 'Vlasy';

  @override
  String get companionSettingsHairStyleAfro => 'Afro';

  @override
  String get companionSettingsHairStyleBalding => 'Pleš';

  @override
  String get companionSettingsHairStyleBob => 'Mikádo';

  @override
  String get companionSettingsHairStyleBun => 'Drdol';

  @override
  String get companionSettingsHairStyleCurls => 'Kudrny';

  @override
  String get companionSettingsHairStyleLabel => 'Účes';

  @override
  String get companionSettingsHairStyleLocs => 'Dredy';

  @override
  String get companionSettingsHairStyleLong => 'Dlouhé';

  @override
  String get companionSettingsHairStylePonytail => 'Culík';

  @override
  String get companionSettingsHairStyleShort => 'Krátké';

  @override
  String get companionSettingsHairStyleWaves => 'Vlny';

  @override
  String get companionSettingsHearMe => 'Poslechni si mě';

  @override
  String get companionSettingsOutfitDescription =>
      'Vyber oblečení natrvalo, nebo dostaň při každém otevření aplikace nové.';

  @override
  String get companionSettingsOutfitEveryday => 'Všední';

  @override
  String get companionSettingsOutfitFestival => 'Festival';

  @override
  String get companionSettingsOutfitGarden => 'Zahrada';

  @override
  String get companionSettingsOutfitJazz => 'Jazz';

  @override
  String get companionSettingsOutfitLabel => 'Oblečení';

  @override
  String get companionSettingsOutfitLavender => 'Levandule';

  @override
  String get companionSettingsOutfitMarket => 'Trh';

  @override
  String get companionSettingsOutfitNight => 'Večer venku';

  @override
  String get companionSettingsOutfitRock => 'Rock';

  @override
  String get companionSettingsOutfitSeaside => 'U moře';

  @override
  String get companionSettingsOutfitSkate => 'Skatepark';

  @override
  String get companionSettingsOutfitSnow => 'Sněhový den';

  @override
  String get companionSettingsOutfitStage => 'Pódium';

  @override
  String get companionSettingsOutfitStudio => 'Ateliér';

  @override
  String get companionSettingsOutfitSurprise => 'Překvap mě';

  @override
  String get companionSettingsOutfitWeekend => 'Víkend';

  @override
  String get companionSettingsOutfitWinter => 'Zima';

  @override
  String get companionSettingsSassCheeky => 'Šibalství';

  @override
  String get companionSettingsSassDescription =>
      'Jak tvůj společník bere to, co ti čte: vřelé povzbuzení, šibalské popíchnutí, nebo drzost naplno, s obracením očí v sloup a pohledem přes brýle.';

  @override
  String get companionSettingsSassLabel => 'Drzost';

  @override
  String get companionSettingsSassSassy => 'Drzost';

  @override
  String get companionSettingsSassWarm => 'Vřelost';

  @override
  String companionSettingsSkinTone(int number) {
    return 'Odstín pleti $number';
  }

  @override
  String get companionSettingsSkinToneLabel => 'Odstín pleti';

  @override
  String get companionSettingsSpeakRepliesTitle =>
      'Odpovídat nahlas na mluvené otázky';

  @override
  String get companionSettingsTabLook => 'Vzhled';

  @override
  String get companionSettingsTabPersonality => 'Povaha';

  @override
  String get companionSettingsVoiceDescription =>
      'Zeptej se hlasem a tvůj společník odpoví nahlas. Na napsanou otázku vždy odpoví písemně.';

  @override
  String get companionSettingsVoiceLabel => 'Hlas';

  @override
  String get completeHabitFailButton => 'Zmeškáno';

  @override
  String get completeHabitSkipButton => 'Přeskočit';

  @override
  String get completeHabitSuccessButton => 'Úspěch';

  @override
  String get configFlagDailyOsOnboardingEnabled => 'Průvodce Daily OS';

  @override
  String get configFlagDailyOsOnboardingEnabledDescription =>
      'Proveď nové uživatele Daily OS skutečným check-inem, který promění řeč v úkol a plán dne.';

  @override
  String get configFlagEnableAiStreaming =>
      'Povolit AI streamování pro akce úkolů';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Streamujte AI odpovědi pro akce související s úkoly. Vypněte, pokud chcete odpovědi bufferovat a udržet plynulejší rozhraní.';

  @override
  String get configFlagEnableAiSummaryTts => 'Čtení nahlas';

  @override
  String get configFlagEnableAiSummaryTtsDescription =>
      'Zobrazí tlačítka reproduktoru u souhrnů, odpovědí v chatu a karet tvého kouče a nechá tvého kouče mluvit. Když je vypnuté, aplikace nemá hlas.';

  @override
  String get configFlagEnableCompanion => 'Společník';

  @override
  String get configFlagEnableCompanionDescription =>
      'Zobrazí postavu vedle AI souhrnu, která ho předčítá a hýbe ústy podle hlasu. Vyžaduje „Čtení nahlas“.';

  @override
  String get configFlagEnableDailyOs => 'Povolit DailyOS';

  @override
  String get configFlagEnableDailyOsDescription =>
      'Zobrazit DailyOS v hlavní navigaci.';

  @override
  String get configFlagEnableDashboardsPage => 'Povolit stránku Dashboardů';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Zobrazit stránku Přehledy v hlavní navigaci. Prohlížejte svá data a poznatky na přizpůsobitelných přehledech.';

  @override
  String get configFlagEnableEvents => 'Povolit události';

  @override
  String get configFlagEnableEventsDescription =>
      'Zobrazit funkci Události pro vytváření, sledování a správu událostí ve vašem deníku.';

  @override
  String get configFlagEnableForkHealing => 'Slučování větví agenta';

  @override
  String get configFlagEnableForkHealingDescription =>
      'Sloučí rozvětvené historie agenta z více zařízení při příštím probuzení.';

  @override
  String get configFlagEnableFrontAgent => 'Chat se společníkem';

  @override
  String get configFlagEnableFrontAgentDescription =>
      'Jedno místo pro jakoukoli otázku: společník najde agenta úkolu, cíle, projektu nebo člověka, který to ví, a přinese jeho odpověď. Experimentální.';

  @override
  String get configFlagEnableHabitsPage => 'Povolit stránku Návyků';

  @override
  String get configFlagEnableHabitsPageDescription =>
      'Zobrazit stránku Návyky v hlavní navigaci. Zde sledujte a spravujte své denní návyky.';

  @override
  String get configFlagEnableHomeWidgets => 'Widgety na ploše';

  @override
  String get configFlagEnableHomeWidgetsDescription =>
      'Zobrazuj tlačítka pro záznam, úkoly s termínem a dnešní návyky ve widgetech na ploše iPhonu a iPadu.';

  @override
  String get configFlagEnableLogging => 'Povolit protokolování';

  @override
  String get configFlagEnableLoggingDescription =>
      'Povolit podrobné protokolování pro účely ladění. To může ovlivnit výkon.';

  @override
  String get configFlagEnableMatrix => 'Povolit synchronizaci s Matrixem';

  @override
  String get configFlagEnableMatrixDescription =>
      'Povolit integraci s Matrix pro synchronizaci vašich záznamů mezi zařízeními a s ostatními uživateli Matrix.';

  @override
  String get configFlagEnableNotificationsDescription =>
      'Přijímejte upozornění na připomínky, aktualizace a důležité události.';

  @override
  String get configFlagEnableProjects => 'Povolit projekty';

  @override
  String get configFlagEnableProjectsDescription =>
      'Zobrazit funkce správy projektů pro organizaci úkolů do projektů.';

  @override
  String get configFlagEnableQueryChat => 'Chat k úkolům';

  @override
  String get configFlagEnableQueryChatDescription =>
      'Zobrazí chaty pro úkoly, projekty a kategorie.';

  @override
  String get configFlagEnableRelationships => 'Zapnout stránku Lidé';

  @override
  String get configFlagEnableRelationshipsDescription =>
      'Zobrazit záložku Lidé pro péči o tvoje osobní vztahy.';

  @override
  String get configFlagEnableSessionRatings => 'Povolit hodnocení relací';

  @override
  String get configFlagEnableSessionRatingsDescription =>
      'Po zastavení časovače zobrazit rychlé hodnocení relace.';

  @override
  String get configFlagEnableTaskDocuments => 'Dokumenty úkolů';

  @override
  String get configFlagEnableTaskDocumentsDescription =>
      'Úkoly mohou obsahovat dokumenty v Markdownu; agent úkolu a chat úkolu je píšou a upravují, když o to požádáš. Experimentální.';

  @override
  String get configFlagEnableTimeTunnel => 'Tunel času';

  @override
  String get configFlagEnableTimeTunnelDescription =>
      'Vrať se zpět svým posledním rokem: projekty, cesty a lidé plynou kolem jako proudy světla. Má vlastní místo v navigaci.';

  @override
  String get configFlagEnableTooltip => 'Povolit nápovědy';

  @override
  String get configFlagEnableTooltipDescription =>
      'Zobrazit užitečné nápovědy v celé aplikaci, které vás provedou funkcemi.';

  @override
  String get configFlagEnableUnifiedGoals => 'Zapnout sjednocenou stránku Cíle';

  @override
  String get configFlagEnableUnifiedGoalsDescription =>
      'Zobrazí sjednocenou stránku Cíle v hlavní navigaci – cíle s jejich návyky uvnitř, jedna plocha pro obojí.';

  @override
  String get configFlagEnableVoiceNoteInbox => 'Hlasové poznámky ve zvonku';

  @override
  String get configFlagEnableVoiceNoteInboxDescription =>
      'Zobrazuj hlasové poznámky bez úkolu pod svými oznámeními, abys z nich mohl udělat úkol nebo je skrýt z tohoto seznamu.';

  @override
  String get configFlagEnableWhatsNew => 'Zobrazit „Co je nového\"';

  @override
  String get configFlagEnableWhatsNewDescription =>
      'Zvýrazňuje nové funkce a změny ve stromu Nastavení.';

  @override
  String get configFlagEnableYearInSpaceDescription =>
      'Proleť se společníkem svým posledním rokem ve 3D: prstenec za každý měsíc a tvé vzpomínky na skle. Otevírá se z nastavení.';

  @override
  String get configFlagHomeWidgetTitles => 'Názvy úkolů ve widgetech';

  @override
  String get configFlagHomeWidgetTitlesDescription =>
      'Zobrazuj názvy úkolů s termínem ve widgetech na ploše, kde si je přečte každý, kdo uvidí tvůj telefon.';

  @override
  String get configFlagPrivate => 'Zobrazit soukromé záznamy?';

  @override
  String get configFlagPrivateDescription =>
      'Povolte to, aby vaše záznamy byly ve výchozím nastavení soukromé. Soukromé záznamy jsou viditelné jen pro vás.';

  @override
  String get configFlagRecordLocation => 'Zaznamenat polohu';

  @override
  String get configFlagRecordLocationDescription =>
      'Automaticky zaznamenejte vaši polohu s novými záznamy. To pomáhá s organizací a vyhledáváním podle polohy.';

  @override
  String get configFlagResendAttachments => 'Odeslat přílohy znovu';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Povolte toto nastavení pro automatické opětovné odeslání neúspěšného nahrávání příloh po obnovení připojení.';

  @override
  String get conflictAddToText => 'Přidat k tvému textu';

  @override
  String get conflictApplyFailedTitle => 'Konflikt se nepodařilo vyřešit';

  @override
  String conflictBannerAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'před $count dní',
      few: 'před $count dny',
      one: 'před 1 dnem',
    );
    return '$_temp0';
  }

  @override
  String conflictBannerAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'před $count h',
      one: 'před 1 h',
    );
    return '$_temp0';
  }

  @override
  String get conflictBannerAgoJustNow => 'právě teď';

  @override
  String conflictBannerAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'před $count min',
      one: 'před 1 min',
    );
    return '$_temp0';
  }

  @override
  String conflictChangedWhileDeciding(String changes) {
    return 'Během rozhodování se změnilo: $changes. Zkontroluj to ještě jednou.';
  }

  @override
  String get conflictCombineStartFrom => 'Vyjít z';

  @override
  String conflictDeletedName(String name) {
    return 'Smazáno: $name';
  }

  @override
  String get conflictDeleteEverywhere => 'Smazat na všech zařízeních';

  @override
  String get conflictDetailEntryNotFoundTitle => 'Záznam nenalezen';

  @override
  String get conflictDetailLoadErrorTitle => 'Konflikt se nepodařilo načíst';

  @override
  String get conflictDetailNotFoundTitle => 'Konflikt nenalezen';

  @override
  String conflictDetailsFollow(String differences) {
    return '$differences. Řídí se verzí, ze které vycházíš.';
  }

  @override
  String conflictDetailsSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dalších podrobností je na obou stejných.',
      few: '$count další podrobnosti jsou na obou stejné.',
      one: '1 další podrobnost je na obou stejná.',
    );
    return '$_temp0';
  }

  @override
  String conflictDetailsSameAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dalších podrobností je na všech stejných.',
      few: '$count další podrobnosti jsou na všech stejné.',
      one: '1 další podrobnost je na všech stejná.',
    );
    return '$_temp0';
  }

  @override
  String get conflictDeviceOther => 'Jiné zařízení';

  @override
  String get conflictDeviceThisComputer => 'Tento počítač';

  @override
  String get conflictDeviceThisMac => 'Tento Mac';

  @override
  String get conflictDeviceThisPhone => 'Tento telefon';

  @override
  String conflictDifferencesUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zbývá zobrazit $count rozdílů',
      few: 'Zbývá zobrazit $count rozdíly',
      one: 'Zbývá zobrazit 1 rozdíl',
    );
    return '$_temp0';
  }

  @override
  String get conflictEditedByYou => 'Tvoje úprava';

  @override
  String get conflictEditText => 'Upravit text';

  @override
  String get conflictEntryChangedTitle =>
      'Záznam se mezitím změnil — zkontroluj rozdíl znovu';

  @override
  String get conflictFieldArchived => 'Archivováno';

  @override
  String get conflictFieldBody => 'Text';

  @override
  String get conflictFieldCadence => 'Jak často se ozvat';

  @override
  String get conflictFieldCategory => 'kategorie';

  @override
  String get conflictFieldChecked => 'Hotovo';

  @override
  String get conflictFieldCover => 'Titulní obrázek';

  @override
  String get conflictFieldDayPlan => 'Plán dne';

  @override
  String get conflictFieldDescription => 'Popis';

  @override
  String get conflictFieldDueDate => 'datum splnění';

  @override
  String get conflictFieldDuration => 'trvání';

  @override
  String get conflictFieldEnd => 'Konec';

  @override
  String get conflictFieldEstimate => 'odhad';

  @override
  String get conflictFieldFlag => 'Označení';

  @override
  String get conflictFieldImportant => 'Důležité';

  @override
  String get conflictFieldIntensity => 'Jak silně prožito';

  @override
  String get conflictFieldInteraction => 'Druh kontaktu';

  @override
  String get conflictFieldMemory => 'Vzpomínka';

  @override
  String get conflictFieldNovelty => 'Jak nové';

  @override
  String get conflictFieldOther => 'Další podrobnosti';

  @override
  String get conflictFieldOutcome => 'Výsledek';

  @override
  String get conflictFieldPlace => 'Místo';

  @override
  String get conflictFieldPriority => 'priorita';

  @override
  String get conflictFieldPrivate => 'Soukromé';

  @override
  String get conflictFieldRatingAnswers => 'Odpovědi';

  @override
  String get conflictFieldStarred => 'Oblíbené';

  @override
  String get conflictFieldStars => 'Hvězdičky';

  @override
  String get conflictFieldStart => 'Začátek';

  @override
  String get conflictFieldStatus => 'stav';

  @override
  String get conflictFieldTitle => 'Titulek';

  @override
  String get conflictFieldTranscripts => 'Přepisy';

  @override
  String get conflictFieldValue => 'Hodnota';

  @override
  String get conflictFlagFollowUp => 'Vyžaduje pozornost';

  @override
  String get conflictFlagImport => 'Importováno';

  @override
  String get conflictFlagNone => 'Žádné';

  @override
  String get conflictFormattingDiffers => 'Liší se formátování';

  @override
  String get conflictGoalFollowsCoach =>
      'O tom, která z nich zůstane, rozhoduje kouč cíle. Pokud chceš cíl změnit, otevři ho.';

  @override
  String get conflictKeepEntry => 'Ponechat záznam';

  @override
  String get conflictKeepTask => 'Ponechat úkol';

  @override
  String get conflictLabelUnavailable => 'Nedostupný štítek';

  @override
  String get conflictLeadBothDeleted =>
      'Smazáno na každém zařízení, které záznam změnilo, není o čem rozhodovat.';

  @override
  String conflictLeadDeletion(String edited, String deleted) {
    return 'Upraveno: $edited. Smazáno: $deleted. Tohle by zůstalo zachováno.';
  }

  @override
  String conflictLeadParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Upraveno na $count zařízeních. Začínáš s nejnovější verzí a přebíráš části těch ostatních.',
      two: 'Upraveno na dvou zařízeních. Začínáš s nejnovější verzí a přebíráš části té druhé.',
    );
    return '$_temp0';
  }

  @override
  String get conflictLeadResolved =>
      'Už vyřešeno. Takto má záznam toto zařízení teď, jen pro čtení.';

  @override
  String get conflictLeadResolvedDeleted => 'Už vyřešeno. Záznam byl smazán.';

  @override
  String get conflictLeadSame => 'Verze se shodují, není o čem rozhodovat.';

  @override
  String get conflictLeadTypes =>
      'Verze jsou záznamy různého druhu. Vyber tu, která má zůstat.';

  @override
  String conflictListConflictFrom(String time) {
    return 'Konflikt z $time';
  }

  @override
  String conflictListFieldsDiffer(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Liší se: $fields',
      one: 'Liší se: $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsDifferToo(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Liší se také: $fields',
      one: 'Liší se také: $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsJoin(String fields, String last) {
    return '$fields a $last';
  }

  @override
  String get conflictListKept =>
      'Všechny verze zůstanou zachované, dokud se nerozhodneš.';

  @override
  String get conflictListPrivateEntry => 'Soukromá položka';

  @override
  String get conflictListsJoined =>
      'Seznamy se liší. Obsah každého z nich zůstane zachovaný.';

  @override
  String get conflictListTextMissing => 'Bez tohoto textu';

  @override
  String get conflictListVersionsAgree => 'Všechny verze se shodují';

  @override
  String get conflictNext => 'Další konflikt';

  @override
  String get conflictNothingRemoved => 'Dokud si nevybereš, nic se neodstraní.';

  @override
  String conflictNotificationBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count položek bylo upraveno na dvou zařízeních',
      few: '$count položky byly upraveny na dvou zařízeních',
      one: '1 položka byla upravena na dvou zařízeních',
    );
    return '$_temp0';
  }

  @override
  String get conflictNotificationTitle =>
      'Synchronizace vyžaduje tvou pozornost';

  @override
  String get conflictPageTitle => 'Konflikt synchronizace';

  @override
  String get conflictPartAllTexts => 'všechny texty';

  @override
  String get conflictPartBothTexts => 'oba texty';

  @override
  String get conflictPartEditedByYou => '1 upravená tebou';

  @override
  String conflictPartsAllFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Všech $count částí z',
      few: 'Všechny $count části z',
      two: 'Obě části z',
      one: 'Z',
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'tohoto telefonu',
        'thisDevice': 'tohoto zařízení',
        'thisMac': 'tohoto Macu',
        'thisComputer': 'tohoto počítače',
        'unknown': 'jiného zařízení',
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
        'thisPhone': 'tohoto telefonu',
        'thisDevice': 'tohoto zařízení',
        'thisMac': 'tohoto Macu',
        'thisComputer': 'tohoto počítače',
        'unknown': 'jiného zařízení',
        'other': '$name',
      },
    );
    return '$count z $_temp0';
  }

  @override
  String get conflictPassage => 'tento odstavec';

  @override
  String get conflictPassageAdd => 'Přidat';

  @override
  String conflictPassageHereOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'tomto telefonu',
        'thisDevice': 'tomto zařízení',
        'thisMac': 'tomto Macu',
        'thisComputer': 'tomto počítači',
        'unknown': 'jiném zařízení',
        'other': '$name',
      },
    );
    return 'Na tomto místě na $_temp0';
  }

  @override
  String get conflictPassageLeaveOut => 'Vynechat';

  @override
  String conflictPassageOnlyOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'tomto telefonu',
        'thisDevice': 'tomto zařízení',
        'thisMac': 'tomto Macu',
        'thisComputer': 'tomto počítači',
        'unknown': 'jiném zařízení',
        'other': '$name',
      },
    );
    return 'Jen na $_temp0';
  }

  @override
  String conflictPosition(int position, int total) {
    return '$position z $total';
  }

  @override
  String conflictSavedName(String name) {
    return 'Uloženo: $name';
  }

  @override
  String get conflictSaveEntry => 'Uložit záznam';

  @override
  String get conflictSaveTask => 'Uložit úkol';

  @override
  String get conflictsDoneDescription =>
      'Co zůstalo zachováno, se při příští synchronizaci přenese na tvá další zařízení.';

  @override
  String get conflictsDoneTitle => 'Žádné další konflikty';

  @override
  String get conflictsEmptyDescription =>
      'Všechno je teď synchronizované. Vyřešené položky zůstávají dostupné v druhém filtru.';

  @override
  String get conflictsEmptyTitle => 'Nebyly zjištěny žádné konflikty';

  @override
  String get conflictSettle => 'Uzavřít konflikt';

  @override
  String get conflictShowNextDifference => 'Ukázat další rozdíl';

  @override
  String get conflictsResolved => 'Vyřešeno';

  @override
  String get conflictsUnresolved => 'Nevyřešeno';

  @override
  String conflictSwapSemantics(String field, String value, String device) {
    return 'Použít $field: $value, $device';
  }

  @override
  String get conflictUseAllTexts => 'Použít všechny texty';

  @override
  String get conflictUseBothTexts => 'Použít oba texty';

  @override
  String get conflictUseOneText => 'Použít jen jeden text';

  @override
  String get conflictValueAbsent => 'Nenastaveno';

  @override
  String get conflictValueNo => 'Ne';

  @override
  String get conflictValueNoCategory => 'Bez kategorie';

  @override
  String get conflictValueNoFlag => 'Bez označení';

  @override
  String get conflictValueNoLabels => 'Bez štítků';

  @override
  String get conflictValueNotArchived => 'Nearchivováno';

  @override
  String get conflictValueNotChecked => 'Nehotovo';

  @override
  String get conflictValueNotImportant => 'Neoznačeno jako důležité';

  @override
  String get conflictValueNotPrivate => 'Není soukromé';

  @override
  String get conflictValueNotStarred => 'Není oblíbené';

  @override
  String conflictValueStars(String stars) {
    return '$stars z 5 hvězdiček';
  }

  @override
  String get conflictValueYes => 'Ano';

  @override
  String conflictVersionArrived(String devices) {
    return 'Během tvého rozhodování přišla další verze, odkud: $devices. Zkontroluj rozdíly ještě jednou.';
  }

  @override
  String get conflictVersionDeleted => 'Smazáno';

  @override
  String get conflictVersionEdited => 'Upraveno';

  @override
  String get contactChannelLabelLabel => 'Popisek (volitelný)';

  @override
  String get contactChannelTypeEmail => 'E-mail';

  @override
  String get contactChannelTypeMessaging => 'Zprávy';

  @override
  String get contactChannelTypeMobile => 'Mobil';

  @override
  String get contactChannelTypePhone => 'Telefon';

  @override
  String get contactChannelValueLabel => 'Číslo nebo adresa';

  @override
  String get contactUsDiscordLabel => 'Discord';

  @override
  String get contactUsEmailSubject => 'Zpětná vazba k Lotti';

  @override
  String get contactUsGithubLabel => 'GitHub';

  @override
  String get contactUsLabel => 'Kontaktuj nás';

  @override
  String get copyAsMarkdown => 'Kopírovat jako Markdown';

  @override
  String get copyAsText => 'Kopírovat jako text';

  @override
  String get correctionExampleCancel => 'Zrušit';

  @override
  String correctionExamplePending(int seconds) {
    return 'Ukládání opravy za $seconds s...';
  }

  @override
  String get correctionExamplesEmpty =>
      'Zatím žádné opravy. Upravte položku kontrolního seznamu a přidejte svůj první příklad.';

  @override
  String get correctionExamplesSectionDescription =>
      'Když ručně opravujete položky kontrolního seznamu, tyto opravy se uloží zde a použijí ke zlepšení AI návrhů.';

  @override
  String get correctionExamplesSectionTitle =>
      'Příklady opravy kontrolního seznamu';

  @override
  String correctionExamplesWarning(int count, int max) {
    return 'Máte $count oprav. V AI promptech se použije pouze nejnovějších $max. Zvažte smazání starých nebo nadbytečných příkladů.';
  }

  @override
  String get coverArtChipActive => 'Obálka';

  @override
  String get coverArtChipSet => 'Nastavit obálku';

  @override
  String get coverArtGenerationComplete => 'Obálka je připravena!';

  @override
  String get coverArtGenerationDismissHint =>
      'Můžeš to zavřít — generování pokračuje na pozadí';

  @override
  String get coverArtPasteFailed => 'Obálku se nepodařilo vložit';

  @override
  String get coverArtPasteFromClipboard => 'Vložit jako obálku';

  @override
  String get coverArtPasteFromClipboardHint =>
      'Z obrázku ve schránce udělá obálku tohoto úkolu.';

  @override
  String get createButton => 'Vytvořit';

  @override
  String get createCategoryTitle => 'Vytvořit kategorii';

  @override
  String get createEntryLabel => 'Vytvořit novou položku';

  @override
  String get createEntryTitle => 'Přidat';

  @override
  String get createEntryTriggerHintFull =>
      'Přidat poznámku, seznam, hlasovou poznámku, obrázek a další';

  @override
  String get customColor => 'Vlastní barva';

  @override
  String get dailyOsBriefingEmpty =>
      'Pro tento den zatím nic není splatné, naplánované ani zaznamenané.';

  @override
  String dailyOsBriefingFailed(String reason) {
    return 'Přehled se nepodařilo napsat: $reason';
  }

  @override
  String get dailyOsBriefingIntro =>
      'Jak si den stojí a co zbývá, napsané, když o to požádáš.';

  @override
  String get dailyOsBriefingNoModel =>
      'Nastav model pro Daily OS, aby mohl přehled napsat.';

  @override
  String get dailyOsBriefingOpen => 'Přehled';

  @override
  String dailyOsBriefingOutdated(String time) {
    return 'Napsáno: $time. Den mezitím pokročil.';
  }

  @override
  String get dailyOsBriefingReadAloud => 'Přečíst přehled nahlas';

  @override
  String get dailyOsBriefingTimeLabel => 'Čas';

  @override
  String get dailyOsBriefingUnreadable =>
      'Odpověď modelu neobsahovala žádný přehled. Zkus to znovu.';

  @override
  String get dailyOsBriefingWriting => 'Píšu přehled';

  @override
  String get dailyOsDayPlan => 'Plán dne';

  @override
  String get dailyOsDayViewPanelHide => 'Skrýt denní přehled';

  @override
  String get dailyOsDayViewPanelShow => 'Zobrazit denní přehled';

  @override
  String get dailyOsEveningPlanBannerStart => 'Naplánuj zítřek, 3 minuty';

  @override
  String get dailyOsEveningPlanBannerStartCta => 'Naplánovat';

  @override
  String get dailyOsEveningPlanGoalStatement =>
      'Každý večer dostane další den plán: jednu nutnou věc a pár dalších.';

  @override
  String get dailyOsEveningPlanGoalTitle => 'Zítřek je naplánovaný';

  @override
  String get dailyOsEveningPlanSettingsDescription =>
      'Krátký chat, který naplánuje další den: jednu nutnou věc, pár dalších a první krok.';

  @override
  String get dailyOsEveningPlanSettingsEnable => 'Nabízet každý večer';

  @override
  String get dailyOsEveningPlanSettingsEnableDescription =>
      'Přidá cíl, který je splněný každý den, kdy uložíš plán.';

  @override
  String get dailyOsEveningPlanSettingsFollow =>
      'Nabídnout hned, jak je tento cíl pro daný den splněný';

  @override
  String get dailyOsEveningPlanSettingsReminder => 'Nabídnout nejpozději v';

  @override
  String get dailyOsEveningPlanStartNow => 'Naplánovat zítřek';

  @override
  String get dailyOsEveningPlanTitle => 'Večerní plán';

  @override
  String get dailyOsNextActivityActionFailed =>
      'Akci se nepodařilo dokončit. Nahrávka je pořád v bezpečí — zkus to znovu.';

  @override
  String get dailyOsNextActivityDaySummary => 'Shrnutí dne';

  @override
  String get dailyOsNextActivityDeleteDialogBody =>
      'Zvuk a jeho čekající přepis budou z tohoto dne odstraněny.';

  @override
  String get dailyOsNextActivityDeleteDialogTitle => 'Smazat tuto nahrávku?';

  @override
  String get dailyOsNextActivityDeleteRecording => 'Smazat';

  @override
  String get dailyOsNextActivityEmpty =>
      'Zatím tu nejsou žádné nahrávky ani check-iny.';

  @override
  String get dailyOsNextActivityHandled => 'Vyřízeno';

  @override
  String dailyOsNextActivityHandledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vyřízených',
      few: '$count vyřízené',
      one: '$count vyřízená',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextActivityLoadFailed =>
      'Tvoje uložená aktivita je pořád v tomto zařízení, ale teď ji nejde načíst.';

  @override
  String get dailyOsNextActivityMissingAudio =>
      'Tento záznam zůstal uložený, ale zvukový soubor v tomto zařízení není dostupný. Obnov soubor a pak to zkus znovu.';

  @override
  String get dailyOsNextActivityNeedsAttention => 'Vyžaduje pozornost';

  @override
  String get dailyOsNextActivityNeedsYou => 'Čeká na tebe';

  @override
  String get dailyOsNextActivityOpenSetup => 'Otevřít nastavení přepisu';

  @override
  String get dailyOsNextActivityPlanAvailable =>
      'Tvůj denní plán je k dispozici.';

  @override
  String get dailyOsNextActivityPlanCreated => 'Plán vytvořen';

  @override
  String get dailyOsNextActivityReady => 'Připraveno k použití';

  @override
  String get dailyOsNextActivityRetry => 'Zkusit přepis znovu';

  @override
  String get dailyOsNextActivityRetryLoad => 'Zkusit načíst znovu';

  @override
  String get dailyOsNextActivitySaved => 'Uloženo místně';

  @override
  String get dailyOsNextActivitySetupRequired =>
      'Nahrávka je v bezpečí. Nastav model pro přepis zvuku a pak to zkus znovu.';

  @override
  String get dailyOsNextActivitySubmitted => 'Přidáno ke dni';

  @override
  String get dailyOsNextActivityTranscribing => 'Přepisuji';

  @override
  String get dailyOsNextActivityTranscriptPending =>
      'Nahrávka je uložená. Přepis ještě čeká.';

  @override
  String get dailyOsNextActivityUseToPlan => 'Použít k vytvoření plánu';

  @override
  String get dailyOsNextActivityUseToRefine => 'Použít k úpravě';

  @override
  String get dailyOsNextActivityVoiceNote => 'Hlasová poznámka';

  @override
  String dailyOsNextActivityWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Čeká $count',
      few: 'Čekají $count',
      one: 'Čeká $count',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextActivityWaitingForNetwork => 'Čekám na připojení';

  @override
  String dailyOsNextAgendaBudgetLeft(String duration) {
    return 'z rozpočtu zbývá $duration';
  }

  @override
  String dailyOsNextAgendaBudgetOver(String duration) {
    return '$duration nad rozpočet';
  }

  @override
  String get dailyOsNextAgendaBudgetUsed => 'rozpočet vyčerpán';

  @override
  String dailyOsNextAgendaCapacityOf(String capacity) {
    return 'z $capacity';
  }

  @override
  String dailyOsNextAgendaDoneOf(int done, int total) {
    return '$done z $total hotovo';
  }

  @override
  String dailyOsNextAgendaDoneRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count položek hotových',
      few: '$count položky hotové',
      one: '1 položka hotová',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaDue => 'Splatné';

  @override
  String get dailyOsNextAgendaDueNotPlanned => 'Splatné a nenaplánované';

  @override
  String get dailyOsNextAgendaFocus => 'Priorita';

  @override
  String get dailyOsNextAgendaFocusClear => 'Odebrat prioritu';

  @override
  String get dailyOsNextAgendaFocusDone => 'Hotovo';

  @override
  String get dailyOsNextAgendaFocusPick => 'Vyber prioritu dne';

  @override
  String dailyOsNextAgendaGoalLeft(String amount, int days, String period) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'posledních $days dní',
      few: 'poslední $days dny',
    );
    String _temp1 = intl.Intl.selectLogic(
      period,
      {
        'day': 'dnes ještě $amount',
        'week': 'tento týden ještě $amount',
        'month': 'tento měsíc ještě $amount',
        'other': 'ještě $amount · $_temp0',
      },
    );
    return '$_temp1';
  }

  @override
  String dailyOsNextAgendaGoalReached(int days, String period, String reading) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      few: '$days dny',
    );
    String _temp1 = intl.Intl.selectLogic(
      period,
      {
        'day': '$reading dnes',
        'week': '$reading tento týden',
        'month': '$reading tento měsíc',
        'other': '$reading za $_temp0',
      },
    );
    return '$_temp1';
  }

  @override
  String get dailyOsNextAgendaHideDone => 'Skrýt hotové položky';

  @override
  String dailyOsNextAgendaLeftOf(int left, int total) {
    return 'ještě $left z $total';
  }

  @override
  String get dailyOsNextAgendaNoPlanTitle => 'Pro tento den zatím žádný plán.';

  @override
  String get dailyOsNextAgendaNow => 'Teď';

  @override
  String get dailyOsNextAgendaPlanDone => 'Plán hotový';

  @override
  String get dailyOsNextAgendaShowAll => 'Vše';

  @override
  String get dailyOsNextAgendaShowDone => 'Zobrazit hotové položky';

  @override
  String get dailyOsNextAgendaShowLeft => 'Co zbývá';

  @override
  String dailyOsNextAgendaSoFar(String duration) {
    return 'zatím $duration';
  }

  @override
  String dailyOsNextAgendaSpent(String duration) {
    return 'stráveno $duration';
  }

  @override
  String get dailyOsNextAgendaStateDone => 'Hotovo';

  @override
  String get dailyOsNextAgendaStateInProgress => 'Probíhá';

  @override
  String get dailyOsNextAgendaStateOpen => 'Otevřené';

  @override
  String get dailyOsNextAgendaStateOverdue => 'Po termínu';

  @override
  String get dailyOsNextAgendaStateUntouched => 'Žádný zaznamenaný čas';

  @override
  String dailyOsNextAgendaTimeInAll(String duration) {
    return 'celkem $duration';
  }

  @override
  String get dailyOsNextAgendaTimeNoTask => 'Mimo úkoly';

  @override
  String get dailyOsNextAgendaTimeSpent => 'Strávený čas';

  @override
  String get dailyOsNextAgendaTimeSpentToday => 'Čas strávený dnes';

  @override
  String get dailyOsNextBlockCreateEvent => 'Vytvořit událost';

  @override
  String get dailyOsNextBlockCreateTask => 'Vytvořit úkol';

  @override
  String get dailyOsNextBlockEditCategoryLabel => 'Kategorie';

  @override
  String get dailyOsNextBlockEditFailed =>
      'Blok se nepodařilo upravit — zkus to znovu.';

  @override
  String get dailyOsNextBlockEditNameLabel => 'Název';

  @override
  String get dailyOsNextBlockEditOpenEvent => 'Otevřít událost';

  @override
  String get dailyOsNextBlockEditOpenTask => 'Otevřít úkol';

  @override
  String get dailyOsNextBlockEditSave => 'Uložit změny';

  @override
  String get dailyOsNextBlockEditSaved => 'Plán byl upraven.';

  @override
  String get dailyOsNextBlockEditTimeLabel => 'Začátek a konec';

  @override
  String get dailyOsNextBlockEditTitle => 'Upravit blok';

  @override
  String get dailyOsNextBlockEditTooltip => 'Upravit blok';

  @override
  String get dailyOsNextBlockEditWhyLabel => 'Proč v tento čas';

  @override
  String get dailyOsNextBlockEventCreated => 'Událost vytvořena.';

  @override
  String get dailyOsNextBlockEventCreatedNotLinked =>
      'Událost je vytvořená, ale s tímto blokem se nepropojila.';

  @override
  String get dailyOsNextBlockEventLinked => 'Propojeno s událostí.';

  @override
  String get dailyOsNextBlockEventUnlinked => 'Propojení s událostí zrušeno.';

  @override
  String get dailyOsNextBlockLinked => 'Propojeno s úkolem.';

  @override
  String get dailyOsNextBlockLinkEvent => 'Propojit s událostí';

  @override
  String get dailyOsNextBlockLinkTask => 'Propojit s úkolem';

  @override
  String get dailyOsNextBlockMoveTooltip => 'Přesunout blok';

  @override
  String get dailyOsNextBlockRemove => 'Odebrat z plánu';

  @override
  String get dailyOsNextBlockRemoved => 'Odebráno z plánu.';

  @override
  String get dailyOsNextBlockResizeEndTooltip => 'Upravit konec';

  @override
  String get dailyOsNextBlockResizeStartTooltip => 'Upravit začátek';

  @override
  String get dailyOsNextBlockTaskCreated => 'Úkol vytvořen.';

  @override
  String get dailyOsNextBlockTaskCreatedNotLinked =>
      'Úkol je vytvořený, ale s tímto blokem se nepropojil.';

  @override
  String get dailyOsNextBlockUnlinked => 'Propojení s úkolem zrušeno.';

  @override
  String get dailyOsNextBlockUnlinkEvent => 'Zrušit propojení';

  @override
  String get dailyOsNextBlockUnlinkTask => 'Zrušit propojení';

  @override
  String dailyOsNextBriefingBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Máš naplánováno $count bloků.',
      few: 'Máš naplánované $count bloky.',
      one: 'Máš naplánovaný jeden blok.',
      zero: 'Zatím nemáš nic naplánováno.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingCapacityLabel(String breakdown) {
    return 'Plánovaný čas podle kategorie: $breakdown';
  }

  @override
  String dailyOsNextBriefingDoneCaption(int count) {
    return '$count hotovo';
  }

  @override
  String dailyOsNextBriefingDueTasks(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Hotovo $done z $total splatných úkolů.',
      one: 'Hotovo $done z 1 splatného úkolu.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingFocus(String title) {
    return 'Priorita: $title.';
  }

  @override
  String dailyOsNextBriefingFocusDone(String title) {
    return 'Priorita hotová: $title.';
  }

  @override
  String dailyOsNextBriefingFree(String duration) {
    return 'Ve tvém dni zbývá ještě $duration volného času.';
  }

  @override
  String dailyOsNextBriefingFreeCaption(String duration) {
    return '$duration volno';
  }

  @override
  String get dailyOsNextBriefingFullyBooked => 'Tvůj den je plně obsazený.';

  @override
  String dailyOsNextBriefingGoals(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Splněno $done z $total cílů.',
      one: 'Splněno $done z 1 cíle.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hodin',
      few: '$count hodiny',
      one: '1 hodina',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHoursAndMinutes(String hours, String minutes) {
    return '$hours a $minutes';
  }

  @override
  String dailyOsNextBriefingLongest(String title, String duration) {
    return 'Nejdelší je $title, s délkou $duration.';
  }

  @override
  String dailyOsNextBriefingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minut',
      few: '$count minuty',
      one: '1 minuta',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingMoreCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count dalších',
      few: '+$count další',
      one: '+$count další',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingNext(String time, String title) {
    return 'Další v $time: $title.';
  }

  @override
  String dailyOsNextBriefingNextFocus(String time) {
    return 'Další v $time: tvoje priorita.';
  }

  @override
  String get dailyOsNextBriefingNoPlan =>
      'Pro tento den zatím nemáš plán. Krátký check‑in ho vytvoří.';

  @override
  String get dailyOsNextBriefingNothingLeft =>
      'Na dnešek už nemáš nic naplánováno.';

  @override
  String dailyOsNextBriefingOverCaption(String duration) {
    return '$duration navíc';
  }

  @override
  String dailyOsNextBriefingPlannedCaption(String duration) {
    return '$duration naplánováno';
  }

  @override
  String get dailyOsNextBriefingPlayTooltip => 'Poslechni si svůj den';

  @override
  String get dailyOsNextBriefingStopTooltip => 'Zastavit přehled';

  @override
  String dailyOsNextBriefingTrackedCaption(String duration) {
    return '$duration zaznamenáno';
  }

  @override
  String get dailyOsNextCaptureRecordingSavedStatus => 'Nahrávka je uložená';

  @override
  String get dailyOsNextCapturesPanelTitle => 'Záznamy';

  @override
  String get dailyOsNextCategoryFilterAll => 'Všechny kategorie';

  @override
  String get dailyOsNextDayAgentStatusAttention => 'Vyžaduje pozornost';

  @override
  String get dailyOsNextDayAgentStatusDayClosed => 'Den uzavřen';

  @override
  String get dailyOsNextDayAgentStatusWorking => 'Plánuji…';

  @override
  String dailyOsNextDayAgentTokensToday(int tokens) {
    return '$tokens tokenů spotřebováno na plánování tohoto dne';
  }

  @override
  String get dailyOsNextDayBack => 'Zpět';

  @override
  String get dailyOsNextDayDeleteDialogBody =>
      'Naplánované bloky pro tento den budou odstraněny. Tvoje záznamy a jejich audio nahrávky zůstávají v tvém deníku.';

  @override
  String get dailyOsNextDayDeleteDialogCancel => 'Zrušit';

  @override
  String get dailyOsNextDayDeleteDialogConfirm => 'Smazat';

  @override
  String get dailyOsNextDayDeleteDialogTitle => 'Smazat tento plán?';

  @override
  String get dailyOsNextDayMenuDeletePlan => 'Smazat plán';

  @override
  String get dailyOsNextDayMenuSettings => 'Nastavení Daily OS';

  @override
  String get dailyOsNextDayMoreTooltip => 'Více';

  @override
  String dailyOsNextDayOverline(String lead, String detail) {
    return '$lead · $detail';
  }

  @override
  String get dailyOsNextDayRelationToday => 'Dnes';

  @override
  String get dailyOsNextDayRelationTomorrow => 'Zítra';

  @override
  String get dailyOsNextDayRelationYesterday => 'Včera';

  @override
  String get dailyOsNextDayTitle => 'Tvůj den';

  @override
  String get dailyOsNextDayWhyChipLabel => 'Proč';

  @override
  String get dailyOsNextDraftingRetry => 'Zkusit znovu';

  @override
  String get dailyOsNextEditTitleHint => 'Upravit název';

  @override
  String get dailyOsNextGenericError =>
      'Něco se pokazilo. Zkus to za chvíli znovu.';

  @override
  String dailyOsNextKnowledgeNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count postřehů — zkontrolovat',
      few: '$count postřehy — zkontrolovat',
      one: '1 postřeh — zkontrolovat',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapAfternoon => 'Odpoledne';

  @override
  String get dailyOsNextMapEarlier => 'Dřívější záznam';

  @override
  String get dailyOsNextMapEmpty => 'Tento den nebylo nic zaznamenáno.';

  @override
  String get dailyOsNextMapEvening => 'Večer';

  @override
  String get dailyOsNextMapHours => 'Hodiny dne';

  @override
  String get dailyOsNextMapLater => 'Pozdější záznam';

  @override
  String get dailyOsNextMapMorning => 'Dopoledne';

  @override
  String get dailyOsNextMapNoPosition => 'Poloha není uložená';

  @override
  String dailyOsNextMapNoPositionBetween(String before, String after) {
    return 'Poloha není uložená · mezi $before a $after';
  }

  @override
  String get dailyOsNextMapOpenEntry => 'Otevřít záznam';

  @override
  String get dailyOsNextMapRemovePlace => 'Odebrat polohu';

  @override
  String get dailyOsNextMapRemovePlaceFailed =>
      'Polohu se nepodařilo odebrat — zkus to znovu';

  @override
  String get dailyOsNextMapRemovePlaceMessage =>
      'Záznam zůstane. Jeho poloha se smaže na všech tvých zařízeních a nepůjde obnovit.';

  @override
  String dailyOsNextMapRemovePlaceOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vzniklo tu ještě $count záznamů z tohoto dne a svou polohu si ponechají.',
      few:
          'Vznikly tu ještě $count záznamy z tohoto dne a svou polohu si ponechají.',
      one: 'Vznikl tu ještě 1 záznam z tohoto dne a svou polohu si ponechá.',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapRemovePlaceTitle => 'Odebrat tuto polohu?';

  @override
  String get dailyOsNextMapRoughPosition => 'Uložena jen přibližná poloha';

  @override
  String get dailyOsNextMapTwoFingers => 'Mapu posuneš dvěma prsty';

  @override
  String get dailyOsNextMapWholeDay => 'Celý den';

  @override
  String get dailyOsNextPlanViewActivity => 'Aktivita';

  @override
  String get dailyOsNextPlanViewAgenda => 'Agenda';

  @override
  String get dailyOsNextPlanViewDay => 'Den';

  @override
  String get dailyOsNextPlanViewMap => 'Mapa';

  @override
  String get dailyOsNextRefineDiffDropped => 'Odstraněno';

  @override
  String get dailyOsNextRefineDiffNewTask => 'Nový úkol';

  @override
  String get dailyOsNextRenameFailed =>
      'Přejmenování se nepovedlo — zkus to znovu.';

  @override
  String get dailyOsNextTimelineActual => 'Skutečnost';

  @override
  String get dailyOsNextTimelineArrange => 'Uspořádat bloky';

  @override
  String get dailyOsNextTimelineArrangeShort => 'Uspořádat';

  @override
  String get dailyOsNextTimelineBothLanes => 'Oba pruhy';

  @override
  String get dailyOsNextTimelineOneLane => 'Jeden pruh';

  @override
  String get dailyOsNextTimelinePlanned => 'Plán';

  @override
  String dailyOsNextTimelineSessionOf(int index, int total) {
    return 'Sezení $index z $total';
  }

  @override
  String get dailyOsNextTimelineShowBoth =>
      'Zobrazit plán a skutečnost společně';

  @override
  String get dailyOsNextTimelineShowPaged =>
      'Zobrazit plán a skutečnost posouváním';

  @override
  String get dailyOsNextTimelineTracked => 'zaznamenáno';

  @override
  String dailyOsNextTimeSpentEarlierSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count starších záznamů',
      few: '$count starší záznamy',
      one: '1 starší záznam',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextTimeSpentShowLess => 'Zobrazit méně';

  @override
  String dailyOsNextTimeSpentSummary(String duration, int completedCount) {
    return '$duration · $completedCount hotovo';
  }

  @override
  String get dailyOsNextTimeSpentTitle => 'Dnes zatím';

  @override
  String get dailyOsNextWeekStripNextWeek => 'Příští týden';

  @override
  String get dailyOsNextWeekStripPreviousWeek => 'Předchozí týden';

  @override
  String dailyOsNextWeekStripSelectDay(String date) {
    return 'Vybrat $date';
  }

  @override
  String dailyOsPlanCardChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count změn plánu',
      few: '$count změny plánu',
      one: '1 změna plánu',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardDay(String day) {
    return 'Plán na $day';
  }

  @override
  String get dailyOsPlanCardDiscard => 'Zahodit';

  @override
  String dailyOsPlanCardDiscardChange(String title) {
    return 'Zahodit změnu: $title';
  }

  @override
  String get dailyOsPlanCardDiscarded => 'Zahozeno';

  @override
  String dailyOsPlanCardFill(String range) {
    return 'Vyplnit $range';
  }

  @override
  String get dailyOsPlanCardKeep => 'Nechat jako koncept';

  @override
  String get dailyOsPlanCardKept => 'Koncept ponechán';

  @override
  String dailyOsPlanCardLeftOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count úkolů s termínem zůstalo otevřených',
      few: '$count úkoly s termínem zůstaly otevřené',
      one: '1 úkol s termínem zůstal otevřený',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardNothing => 'Není co uložit';

  @override
  String get dailyOsPlanCardNotSaved => 'Neuloženo';

  @override
  String dailyOsPlanCardOpenDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count úkolů s termínem nemá místo',
      few: '$count úkoly s termínem nemají místo',
      one: '1 úkol s termínem nemá místo',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardPutBack => 'Vrátit';

  @override
  String dailyOsPlanCardPutBackNamed(String title) {
    return 'Vrátit $title';
  }

  @override
  String dailyOsPlanCardRemove(String title) {
    return 'Odebrat $title';
  }

  @override
  String get dailyOsPlanCardReplaced => 'Nahrazeno novějším konceptem';

  @override
  String get dailyOsPlanCardReview => 'Zobrazit';

  @override
  String dailyOsPlanCardSaveBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uložit $count bloků',
      few: 'Uložit $count bloky',
      one: 'Uložit 1 blok',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uložit $count změn',
      few: 'Uložit $count změny',
      one: 'Uložit 1 změnu',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uloženo $count bloků',
      few: 'Uloženy $count bloky',
      one: 'Uložen 1 blok',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uloženo $count změn',
      few: 'Uloženy $count změny',
      one: 'Uložena 1 změna',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveLeaveOpen(int count, int open) {
    return 'Uložit $count, nechat $open otevřených';
  }

  @override
  String get dailyOsPlanCardTimeSuggested => 'Navržený čas';

  @override
  String get dailyOsPlanCardToday => 'Dnešní plán';

  @override
  String get dailyOsPlanCardWaiting => 'Koncept není uložený';

  @override
  String dailyOsPlanChangeFrom(String time) {
    return 'Od $time';
  }

  @override
  String dailyOsPlannerBriefingDue(int done, int total) {
    return 'Hotovo $done z $total s termínem v tento den';
  }

  @override
  String dailyOsPlannerBriefingFirst(String time, String title) {
    return 'Nejdřív v $time: $title.';
  }

  @override
  String dailyOsPlannerBriefingGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cílů splněno',
      few: '$count cíle splněny',
      one: '1 cíl splněn',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingLeaving(String time) {
    return 'Odchod v $time';
  }

  @override
  String dailyOsPlannerBriefingNow(String title, String time) {
    return 'Teď: $title, do $time.';
  }

  @override
  String get dailyOsPlannerChatClose => 'Zavřít chat';

  @override
  String get dailyOsPlannerChatEmpty =>
      'Řekni mi, co má tento den obsahovat. Navrhnu plán vedle tebe a budu ho měnit, jak spolu mluvíme.';

  @override
  String get dailyOsPlannerChatFailedInactive =>
      'Plánovač tohoto dne neběží. Otevři nahoře jeho podrobnosti a nech ho pokračovat, nebo ho odstraň.';

  @override
  String get dailyOsPlannerChatFailedNoAnswer =>
      'Plánovač nedokončil odpověď. Zkus to znovu, nebo chtěj méně najednou.';

  @override
  String get dailyOsPlannerChatFailedNoChat =>
      'Tento minulý den nemá vlastní chat, takže ho tady nejde změnit.';

  @override
  String get dailyOsPlannerChatFailedNoModel =>
      'Pro plánovač není nastavený žádný model AI. Vyber nějaký v Nastavení.';

  @override
  String get dailyOsPlannerChatHint => 'Co chceš stihnout?';

  @override
  String get dailyOsPlannerChatOpen => 'Plánuj';

  @override
  String get dailyOsPlannerChatProposed => 'Navržené změny';

  @override
  String get dailyOsPlannerChatReadAloud => 'Přečíst odpověď nahlas';

  @override
  String get dailyOsPlannerChatSending => 'Plánuji…';

  @override
  String get dailyOsPlannerChatTitle => 'Plánovač';

  @override
  String dailyOsPlannerGoalAskAfter(String item, String block) {
    return 'Mám přidat $item po bloku $block?';
  }

  @override
  String dailyOsPlannerGoalAskAt(String item, String time) {
    return 'Mám přidat $item na $time?';
  }

  @override
  String dailyOsPlannerGoalBehind(String title) {
    return '$title je pozadu.';
  }

  @override
  String dailyOsPlannerGoalBehindCount(String title, String count) {
    return '$title je pozadu, $count.';
  }

  @override
  String get dailyOsPlannerGoalNoRoom => 'Dnes už na to není místo.';

  @override
  String dailyOsPlannerMissedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count naplánovaných úkolů nemá zaznamenaný čas. Kam s nimi?',
      few: '$count naplánované úkoly nemají zaznamenaný čas. Kam s nimi?',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerMissedOne(String title, String time) {
    return '$title bylo v plánu na $time a nemá zaznamenaný žádný čas. Kam s tím?';
  }

  @override
  String get dailyOsPlannerOpenerAsk =>
      'Máš nějaké pevné schůzky, než naplánuju den?';

  @override
  String get dailyOsPlannerOpenerAskChange => 'Co se má změnit?';

  @override
  String get dailyOsPlannerOpenerAskLeaving => 'Musíš odejít v určitý čas?';

  @override
  String get dailyOsPlannerOpenerAskWithDue =>
      'Ty naplánuju jako první. Máš nějaké pevné schůzky?';

  @override
  String dailyOsPlannerOpenerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count úkolů má termín tento den:',
      few: '$count úkoly mají termín tento den:',
      one: 'Jeden úkol má termín tento den:',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerOpenerFull(String planned) {
    return 'Naplánováno je $planned a den je plný.';
  }

  @override
  String dailyOsPlannerOpenerLeaving(String planned, String time) {
    return 'Naplánováno je $planned a odcházíš v $time.';
  }

  @override
  String dailyOsPlannerOpenerMore(int count) {
    return 'a $count další';
  }

  @override
  String dailyOsPlannerOpenerOver(String planned, String over) {
    return 'Naplánováno je $planned, o $over víc, než se do dne vejde.';
  }

  @override
  String get dailyOsPlannerOpenerPlanIt =>
      'Žádné pevné schůzky, naplánuj můj den';

  @override
  String dailyOsPlannerOpenerPlanned(String planned, String free) {
    return 'Naplánováno je $planned, volno je $free.';
  }

  @override
  String get dailyOsPlannerReplyAddIt => 'Ano, přidej to';

  @override
  String get dailyOsPlannerReplyDone => 'Co mám dnes hotové?';

  @override
  String get dailyOsPlannerReplyLeave => 'Musím odejít v…';

  @override
  String get dailyOsPlannerReplyNotToday => 'Dnes ne';

  @override
  String get dailyOsPlannerReplyReplan => 'Přeplánuj zbytek dne';

  @override
  String get dailyOsPlannerReplyTooMuch => 'To je na jeden den moc';

  @override
  String dailyOsPlannerSayAddAfter(String item, String block) {
    return 'Přidej $item po bloku $block';
  }

  @override
  String dailyOsPlannerSayAddAt(String item, String time) {
    return 'Přidej $item na $time';
  }

  @override
  String get dailyOsPlannerTaskProposalCreate => 'Vytvořit úkol';

  @override
  String get dailyOsPlannerTaskProposalSkip => 'Přeskočit';

  @override
  String get dailyOsSettingsChooseModelDescription =>
      'Přepiš pouze model uvažování plánovače.';

  @override
  String get dailyOsSettingsChooseModelTitle => 'Vybrat přepsání modelu';

  @override
  String get dailyOsSettingsChooseProfileDescription =>
      'Přepiš celý inferenční profil pro tento plánovač.';

  @override
  String get dailyOsSettingsChooseProfileTitle => 'Vybrat profil Daily OS';

  @override
  String get dailyOsSettingsDataDisclosure =>
      'Daily OS odesílá relevantní úkoly, záznamy, plány, naučené preference a další sestavený kontext plánování vybranému poskytovateli ke zpracování.';

  @override
  String get dailyOsSettingsDefaultProfileDescription =>
      'Daily OS ho použije, pokud instance plánovače nemá vlastní nastavení.';

  @override
  String get dailyOsSettingsDefaultProfileMissing => 'Vyber profil';

  @override
  String get dailyOsSettingsDefaultRestored =>
      'Výchozí nastavení Daily OS obnoveno';

  @override
  String get dailyOsSettingsDirectOverrideActive =>
      'Přímé přepsání modelu je aktivní.';

  @override
  String get dailyOsSettingsInferenceTitle => 'Výchozí inferenční profil';

  @override
  String get dailyOsSettingsInstanceCurrentSetup =>
      'Aktuální nastavení plánovače';

  @override
  String get dailyOsSettingsInstanceOverrideDescription =>
      'Použij výchozí profil Daily OS, vyber přepsání profilu nebo přepiš jen model uvažování tohoto plánovače.';

  @override
  String get dailyOsSettingsInstanceOverrideTitle => 'Inference pro Daily OS';

  @override
  String get dailyOsSettingsLocalDisclosure =>
      'Vybraný koncový bod je na tomto zařízení.';

  @override
  String get dailyOsSettingsMapPrecise => 'Skrýt nepřesné polohy';

  @override
  String get dailyOsSettingsMapPreciseDescription =>
      'Ve dnech s přesnými polohami karta Mapa vynechá ty, které se mohou lišit o více než 100 m. Dny bez přesných poloh si ponechají všechny.';

  @override
  String dailyOsSettingsModelChanged(String model) {
    return 'Daily OS nyní používá $model';
  }

  @override
  String get dailyOsSettingsNameNudgeAction => 'Přidat jméno';

  @override
  String get dailyOsSettingsNameNudgeBody =>
      'Preferované jméno udělá check-iny osobnější. Plánovat můžeš i bez něj.';

  @override
  String get dailyOsSettingsNameNudgeTitle => 'Jak tě má Daily OS oslovovat?';

  @override
  String dailyOsSettingsProfileChanged(String profile) {
    return 'Daily OS nyní používá $profile';
  }

  @override
  String get dailyOsSettingsProfileOverrideActive =>
      'Přepsání profilu je aktivní';

  @override
  String dailyOsSettingsRemoteDisclosure(String provider, String host) {
    return 'Daily OS odesílá sestavený kontext plánování poskytovateli $provider na $host ke vzdálenému zpracování.';
  }

  @override
  String get dailyOsSettingsSetupAction => 'Nastavit Daily OS';

  @override
  String get dailyOsSettingsSetupRequiredBody =>
      'Daily OS potřebuje tvou volbu poskytovatele, než může zpracovat kontext plánování.';

  @override
  String get dailyOsSettingsSetupRequiredTitle => 'Vyber inferenční profil';

  @override
  String get dailyOsSettingsSubtitle =>
      'Zvol, jak tě má Daily OS oslovovat a který inferenční profil má plánovat tvé dny.';

  @override
  String get dailyOsSettingsTitle => 'Daily OS';

  @override
  String get dailyOsSettingsTreeSubtitle =>
      'Plánování, přizpůsobení a poskytovatel AI';

  @override
  String get dailyOsSettingsUseDefault => 'Použít výchozí nastavení Daily OS';

  @override
  String get dailyOsSettingsUseDefaultDescription =>
      'Použije profil vybraný v nastavení Daily OS.';

  @override
  String get dailyOsTodayButton => 'Dnes';

  @override
  String get dashboardActiveLabel => 'Aktivní';

  @override
  String get dashboardActiveSwitchDescription =>
      'Zobrazuje se v seznamu panelů';

  @override
  String get dashboardAddChartsTitle => 'Grafy';

  @override
  String get dashboardAddHabitButton => 'Návyky';

  @override
  String get dashboardAddHabitTitle => 'Návykové grafy';

  @override
  String get dashboardAddHealthButton => 'Zdraví';

  @override
  String get dashboardAddHealthTitle => 'Zdravotní grafy';

  @override
  String get dashboardAddMeasurementButton => 'Měření';

  @override
  String get dashboardAddMeasurementTitle => 'Přidat grafy měření';

  @override
  String get dashboardAddMeasurementTooltip => 'Přidat měření';

  @override
  String get dashboardAddSurveyButton => 'Průzkumy';

  @override
  String get dashboardAddSurveyTitle => 'Grafy průzkumů';

  @override
  String get dashboardAddWorkoutButton => 'Cvičení';

  @override
  String get dashboardAddWorkoutTitle => 'Grafy cvičení';

  @override
  String get dashboardAggregationApplyImmediately =>
      'Vyber souhrn. Změny se použijí hned.';

  @override
  String get dashboardAggregationDailyAverage => 'Denní průměr';

  @override
  String get dashboardAggregationDailyMax => 'Denní maximum';

  @override
  String get dashboardAggregationDailyTotal => 'Denní součet';

  @override
  String get dashboardAggregationHourlyTotal => 'Hodinový součet';

  @override
  String get dashboardAggregationLabel => 'Typ agregace:';

  @override
  String get dashboardAggregationTitle => 'Typ agregace';

  @override
  String get dashboardAvailableChartsDescription =>
      'Vyber typ, označ jeden nebo více grafů a přidej je.';

  @override
  String get dashboardAvailableChartsTitle => 'Přidat grafy podle typu';

  @override
  String get dashboardCategoryLabel => 'Kategorie';

  @override
  String get dashboardChartNoData => 'Žádná data v tomto rozsahu';

  @override
  String get dashboardConfigurationDescription =>
      'Ulož panel a zkopíruj jeho konfiguraci ve formátu JSON.';

  @override
  String get dashboardConfigurationTitle => 'Export konfigurace';

  @override
  String get dashboardCopyHint => 'Uložit a zkopírovat konfiguraci panelu';

  @override
  String get dashboardCopyLabel => 'Uložit a zkopírovat JSON';

  @override
  String get dashboardCurrentChartsDescription =>
      'Přetažením změníš pořadí. U grafů měření můžeš změnit agregaci.';

  @override
  String get dashboardCurrentChartsTitle => 'Grafy na tomto panelu';

  @override
  String get dashboardDeleteConfirm => 'Ano, smazat tento panel';

  @override
  String get dashboardDeleteHint => 'Smazat panel';

  @override
  String get dashboardDeleteQuestion => 'Opravdu chceš smazat tento panel?';

  @override
  String get dashboardDescriptionLabel => 'Popis (volitelné)';

  @override
  String get dashboardEditAggregationLabel => 'Upravit agregaci';

  @override
  String get dashboardHealthBloodPressure => 'Krevní tlak';

  @override
  String get dashboardHealthDiastolic => 'Diastolický';

  @override
  String get dashboardHealthSystolic => 'Systolický';

  @override
  String dashboardMeasurementAddButtonWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Přidat $count grafů',
      few: 'Přidat $count grafy',
      one: 'Přidat 1 graf',
    );
    return '$_temp0';
  }

  @override
  String dashboardMeasurementAggregationFor(String name) {
    return 'Režim grafu pro $name';
  }

  @override
  String get dashboardMeasurementAggregationHelp =>
      'Vyber grafy měření. Před přidáním uprav režim grafu na vybraných řádcích.';

  @override
  String get dashboardNameLabel => 'Název panelu';

  @override
  String get dashboardNoChartsAdded => 'Zatím žádné grafy. Přidej jeden níže.';

  @override
  String get dashboardNoHabitsForCharts =>
      'Nejdřív si vytvoř návyk, abys mohl/a přidat grafy návyků.';

  @override
  String get dashboardNoMeasurablesForCharts =>
      'Nejdřív si vytvoř měřitelnou hodnotu, abys mohl/a přidat grafy měření.';

  @override
  String get dashboardNotFound => 'Panel nenalezen';

  @override
  String get dashboardPrivateLabel => 'Soukromý';

  @override
  String get dashboardRemoveChartLabel => 'Odebrat graf';

  @override
  String get dashboardReorderChartLabel => 'Změnit pořadí grafu';

  @override
  String get dashboardTakeSurveyTooltip => 'Vyplnit dotazník';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'hodnoceno jako $verdict';
  }

  @override
  String get defaultLanguage => 'Výchozí jazyk';

  @override
  String get deleteButton => 'Smazat';

  @override
  String get deleteDeviceLabel => 'Odebrat ze synchronizace';

  @override
  String get demoAiNudgeBody =>
      'Demo svět obsahuje fiktivní poskytovatele AI, takže AI akce tady doopravdy neproběhnou. Připoj svůj vlastní AI účet a používej v demu skutečnou AI. Tvůj klíč zůstane v tomto demo světě, pokud si ho při odchodu nezkopíruješ.';

  @override
  String get demoAiNudgeCancel => 'Teď ne';

  @override
  String get demoAiNudgeConfirm => 'Nastavit skutečnou AI';

  @override
  String get demoAiNudgeTitle => 'AI v demu je jen jako';

  @override
  String get demoAiSetupSuccessBody =>
      'Tento demo svět teď používá tvůj skutečný AI účet. Tvůj klíč zůstane tady, pokud si ho při odchodu nezkopíruješ.';

  @override
  String get demoAiSetupSuccessTitle => 'Skutečná AI je zapnutá';

  @override
  String get demoBannerExit => 'Ukončit';

  @override
  String get demoBannerLabel => 'Demo svět';

  @override
  String get demoBannerSubtitle => 'Tvůj deník zůstává nedotčený';

  @override
  String get demoCopyBody =>
      'Vyber úkoly a záznamy, které chceš zkopírovat do svého deníku.';

  @override
  String get demoCopyConfirm => 'Zkopírovat a ukončit';

  @override
  String get demoCopyFailedToast =>
      'Kopírování tvé práce z dema se nepodařilo — v demo světě je vše zachováno, takže to můžeš zkusit znovu.';

  @override
  String get demoCopyProgress => 'Kopíruji tvou práci…';

  @override
  String get demoCopySectionAiSetup => 'Nastavení AI';

  @override
  String get demoCopySectionEntries => 'Záznamy v deníku';

  @override
  String get demoCopySectionTasks => 'Úkoly';

  @override
  String get demoCopySelectAll => 'Vybrat vše';

  @override
  String get demoCopyTitle => 'Vzít si práci s sebou';

  @override
  String demoCopyToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count položek zkopírováno do tvého deníku',
      few: '$count položky zkopírovány do tvého deníku',
      one: '1 položka zkopírována do tvého deníku',
    );
    return '$_temp0';
  }

  @override
  String get demoDeleteFailedToast =>
      'Demo data se nepodařilo smazat — zkus to znovu.';

  @override
  String get demoEnterFailedToast =>
      'Demo svět se nepodařilo otevřít — zkus to znovu.';

  @override
  String get demoEnteringProgress => 'Připravuji demo svět…';

  @override
  String get demoExitCandidatesError =>
      'Nepodařilo se zkontrolovat práci ke zkopírování. Demo můžeš přesto opustit.';

  @override
  String get demoExitConfirm => 'Ukončit demo';

  @override
  String get demoExitFailedToast =>
      'Odchod z dema se nepodařilo dokončit — zkus to znovu.';

  @override
  String get demoExitSheetBody =>
      'Tvůj demo svět zůstane uložený — můžeš se kdykoli vrátit.';

  @override
  String get demoExitSheetTitle => 'Opustit demo?';

  @override
  String get demoExitTakeWork => 'Vzít si práci s sebou…';

  @override
  String demoMediaDownloadCount(int completed, int total) {
    return '$completed z $total';
  }

  @override
  String get demoMediaDownloadProgress => 'Stahují se ukázkové obrázky';

  @override
  String get demoMediaDownloadRetry =>
      'Některé ukázkové obrázky se nepodařilo stáhnout. Při příštím spuštění to zkusíme znovu.';

  @override
  String demoMediaPromptDownload(String size) {
    return 'Stáhnout ($size)';
  }

  @override
  String demoMediaPromptMessage(String size) {
    return 'Demo obsahuje ukázkové fotky o velikosti $size. Můžeš ho prozkoumat i bez nich – místo fotek uvidíš rozmazané náhledy.';
  }

  @override
  String get demoMediaPromptSkip => 'Pokračovat bez fotek';

  @override
  String get demoMediaPromptTitle => 'Stáhnout ukázkové fotky?';

  @override
  String get demoOnboardingExplore => 'Prozkoumat s ukázkovými daty';

  @override
  String get demoSettingsDeleteConfirm =>
      'Smazat demo svět a všechna jeho data?';

  @override
  String get demoSettingsDeleteTitle => 'Smazat demo data';

  @override
  String get demoSettingsDeleteToast => 'Demo data smazána';

  @override
  String get demoSettingsExitTitle => 'Ukončit demo';

  @override
  String get demoSettingsHealthImportUnavailable =>
      'Import zdravotních dat není v demo světě dostupný';

  @override
  String get demoSettingsInsideSubtitle =>
      'Kolonie tučňáků s úkoly, zvyky a projekty a cesta kolem Země, kterou můžeš proletět';

  @override
  String get demoSettingsRealAiActiveSubtitle =>
      'Skutečná AI je v tomto demo světě nastavená';

  @override
  String get demoSettingsRealAiSubtitle =>
      'Používej v demo světě svůj vlastní AI účet';

  @override
  String get demoSettingsRealAiTitle => 'Zapnout skutečnou AI v demu';

  @override
  String get demoSettingsResetConfirm =>
      'Obnovit demo svět do výchozího stavu? Všechny tvé změny tam budou ztraceny.';

  @override
  String get demoSettingsResetTitle => 'Obnovit demo data';

  @override
  String get demoSettingsResumeTitle => 'Vrátit se do demo světa';

  @override
  String get demoSettingsSyncUnavailable =>
      'Synchronizace není v demo světě dostupná';

  @override
  String get demoSettingsTrySubtitle =>
      'Prozkoumej Lotti s ukázkovými daty — tvůj deník zůstane nedotčený';

  @override
  String get demoSettingsTryTitle => 'Vyzkoušet demo svět';

  @override
  String get demoTryButton => 'Vyzkoušet demo';

  @override
  String get designPromptGenerationCardTitle => 'Prompt pro design';

  @override
  String get designSystemActionVariantTitle => 'S akcí';

  @override
  String get designSystemActivatedLabel => 'Aktivní';

  @override
  String get designSystemAvatarAwayLabel => 'Nepřítomen';

  @override
  String get designSystemAvatarBusyLabel => 'Zaneprázdněn';

  @override
  String get designSystemAvatarConnectedLabel => 'Připojen';

  @override
  String get designSystemAvatarEnabledLabel => 'Aktivní';

  @override
  String get designSystemAvatarSizeMatrixTitle => 'Matice velikostí';

  @override
  String get designSystemAvatarStatusMatrixTitle => 'Matice stavů';

  @override
  String get designSystemBackLabel => 'Zpět';

  @override
  String get designSystemBreadcrumbCurrentLabel => 'Breadcrumbs';

  @override
  String get designSystemBreadcrumbDesignSystemLabel => 'Design System';

  @override
  String get designSystemBreadcrumbHomeLabel => 'Domů';

  @override
  String get designSystemBreadcrumbMobileLabel => 'Mobil';

  @override
  String get designSystemBreadcrumbProjectsLabel => 'Projekty';

  @override
  String get designSystemBreadcrumbSampleLabel => 'Breadcrumb';

  @override
  String get designSystemBreadcrumbTrailTitle => 'Ukázka breadcrumbů';

  @override
  String get designSystemCalendarPickerLabel => 'Výběr data';

  @override
  String get designSystemCalendarViewsTitle => 'Zobrazení kalendáře';

  @override
  String get designSystemCalloutInfoSample =>
      'Informační tón: rámeček a ikona nesou barvu, zpráva zůstává dobře čitelná.';

  @override
  String get designSystemCaptionDescriptionSample =>
      'Odebrání všech uživatelů zrušilo publikování tohoto projektu. Přidejte uživatele pro opětovné publikování.';

  @override
  String get designSystemCaptionIconLeftLabel => 'Ikona vlevo';

  @override
  String get designSystemCaptionIconTopLabel => 'Ikona nahoře';

  @override
  String get designSystemCaptionNoIconLabel => 'Bez ikony';

  @override
  String get designSystemCaptionTitleSample => 'Nadpis';

  @override
  String get designSystemCaptionVariantsTitle => 'Varianty captionů';

  @override
  String get designSystemCaptionWithActionsLabel => 'S akcemi';

  @override
  String get designSystemCaptionWithoutActionsLabel => 'Bez akcí';

  @override
  String get designSystemChatInputBusyLabel => 'Čeká se na odpověď';

  @override
  String get designSystemChatInputBusySample => 'Odpovídá…';

  @override
  String get designSystemChatInputDraftSample =>
      'Dnes odpoledne od dvou do pěti chci jet vlakem do Berlína a cestou dodělat prezentaci na pondělí. Naplánuj to tak, aby bylo daňové přiznání hotové ještě předtím.';

  @override
  String get designSystemChatInputErrorLabel => 'Neodešlo se';

  @override
  String get designSystemChatInputErrorSample =>
      'Neodešlo se to. Tvoje slova tu zůstala.';

  @override
  String get designSystemChatInputHelperSample =>
      'Napiš @ a pojmenuj kategorii';

  @override
  String get designSystemChatInputHintSample => 'Zeptej se na cokoli…';

  @override
  String get designSystemChatInputIdleLabel => 'Nečinné';

  @override
  String get designSystemChatInputMentionDraftSample =>
      'Co je po termínu v @Pr';

  @override
  String get designSystemChatInputMentionLabel =>
      'Pojmenování kategorie přes @';

  @override
  String get designSystemChatInputMentionWoodworking => 'Práce se dřevem';

  @override
  String get designSystemChatInputMentionWork => 'Práce';

  @override
  String get designSystemChatInputMentionWorkshop =>
      'Pracovní dílna – příprava';

  @override
  String get designSystemChatInputPartialSample =>
      'Dnes odpoledne od dvou do pěti chci';

  @override
  String get designSystemChatInputProofreadLabel => 'Řečeno — přečti a odešli';

  @override
  String get designSystemChatInputRecordingLabel => 'Nahrávání';

  @override
  String get designSystemChatInputStatesTitle => 'Stavy pole zprávy';

  @override
  String get designSystemChatInputTranscribingLabel => 'Přepis';

  @override
  String get designSystemCheckboxLabel => 'Zaškrtávací políčko';

  @override
  String get designSystemContextMenuDeleteLabel => 'Smazat';

  @override
  String get designSystemContextMenuVariantsTitle =>
      'Varianty kontextového menu';

  @override
  String get designSystemCountdownVariantTitle => 'S odpočtem';

  @override
  String get designSystemDateCardsTitle => 'Datumové karty';

  @override
  String get designSystemDefaultLabel => 'Výchozí';

  @override
  String get designSystemDisabledLabel => 'Zakázáno';

  @override
  String get designSystemDividerLabelText => 'Štítek oddělovače';

  @override
  String get designSystemDropdownComboboxTitle => 'Kombobox';

  @override
  String get designSystemDropdownFieldLabel => 'Štítek';

  @override
  String get designSystemDropdownInputLabel => 'Vstup';

  @override
  String get designSystemDropdownListTitle => 'Rozbalovací seznam';

  @override
  String get designSystemDropdownMultiselectInputLabel => 'Vyber týmy';

  @override
  String get designSystemDropdownMultiselectTitle => 'Vícenásobný výběr';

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
  String get designSystemErrorLabel => 'Chyba';

  @override
  String get designSystemFileUploadClickLabel => 'Klikni pro nahrání';

  @override
  String get designSystemFileUploadCompleteLabel => 'Dokončeno';

  @override
  String get designSystemFileUploadDefaultLabel => 'Výchozí';

  @override
  String get designSystemFileUploadDragLabel => 'nebo přetáhni';

  @override
  String get designSystemFileUploadDropZoneSectionTitle => 'Oblast pro nahrání';

  @override
  String get designSystemFileUploadErrorLabel => 'Chyba';

  @override
  String get designSystemFileUploadFailedText => 'Nahrání selhalo';

  @override
  String get designSystemFileUploadHintText =>
      'SVG, PNG, JPG nebo GIF (max. 800×400px)';

  @override
  String get designSystemFileUploadHoverLabel => 'Najetí';

  @override
  String get designSystemFileUploadItemSectionTitle => 'Položky souborů';

  @override
  String get designSystemFileUploadRetryLabel => 'Zkusit znovu';

  @override
  String get designSystemFileUploadUploadingLabel => 'Nahrávání';

  @override
  String get designSystemFilledLabel => 'Vyplněné';

  @override
  String get designSystemHeaderApiDocumentationLabel => 'Dokumentace API';

  @override
  String get designSystemHeaderBackActionLabel => 'Zpět';

  @override
  String get designSystemHeaderDesktopSectionTitle => 'Desktop';

  @override
  String get designSystemHeaderHelpActionLabel => 'Nápověda';

  @override
  String get designSystemHeaderMobileSectionTitle => 'Mobil';

  @override
  String get designSystemHeaderNotificationsActionLabel => 'Oznámení';

  @override
  String get designSystemHeaderSearchActionLabel => 'Hledat';

  @override
  String get designSystemHorizontalLabel => 'Vodorovný';

  @override
  String get designSystemHoverLabel => 'Přejetí';

  @override
  String get designSystemInfoLabel => 'Info';

  @override
  String get designSystemInputErrorSample => 'Toto pole je povinné';

  @override
  String get designSystemInputHelperSample => 'Zadej své jméno';

  @override
  String get designSystemInputHintSample => 'Zástupný text...';

  @override
  String get designSystemInputLabelSample => 'Štítek';

  @override
  String get designSystemInputVariantsTitle => 'Varianty vstupního pole';

  @override
  String get designSystemInputWithErrorLabel => 'S chybou';

  @override
  String get designSystemInputWithHelperLabel => 'S nápovědou';

  @override
  String get designSystemInputWithIconsLabel => 'S ikonami';

  @override
  String get designSystemListItemActivatedLabel => 'Aktivní';

  @override
  String get designSystemListItemOneLineLabel => 'Jednořádkový';

  @override
  String get designSystemListItemSubtitleSample => 'Podtitulek';

  @override
  String get designSystemListItemTitleSample => 'Název';

  @override
  String get designSystemListItemTwoLinesLabel => 'Dvouřádkový';

  @override
  String get designSystemListItemVariantsTitle => 'Varianty položky seznamu';

  @override
  String get designSystemListItemWithDividerLabel => 'S oddělovačem';

  @override
  String get designSystemMediumLabel => 'Střední';

  @override
  String designSystemMyDailyDurationHoursMinutesCompact(
    int hours,
    int minutes,
  ) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get designSystemNavigationCollapsedLabel => 'Sbalené';

  @override
  String get designSystemNavigationDailyFilterSectionTitle => 'Denní filtr';

  @override
  String get designSystemNavigationExpandedLabel => 'Rozbalené';

  @override
  String get designSystemNavigationFilterByBlockLabel =>
      'Filtrovat podle bloku';

  @override
  String get designSystemNavigationHikingLabel => 'Turistika';

  @override
  String get designSystemNavigationHolidayLabel => 'Dovolená';

  @override
  String get designSystemNavigationInsightsLabel => 'Přehledy';

  @override
  String get designSystemNavigationLottiTasksLabel => 'Úkoly Lotti';

  @override
  String get designSystemNavigationMyDailyLabel => 'Můj den';

  @override
  String get designSystemNavigationNewLabel => 'Nové';

  @override
  String get designSystemNavigationPlaceholderLabel => 'Zástupný text';

  @override
  String get designSystemNavigationSidebarSectionTitle =>
      'Varianty postranního panelu';

  @override
  String get designSystemNavigationSubComponentsSectionTitle => 'Podkomponenty';

  @override
  String get designSystemNavigationTabBarSectionTitle =>
      'Varianty lišty záložek';

  @override
  String get designSystemPressedLabel => 'Stisknuto';

  @override
  String get designSystemProgressBarChunkyLabel => 'Segmentovaný';

  @override
  String get designSystemProgressBarLabelAndPercentageLabel =>
      'Štítek + procento';

  @override
  String get designSystemProgressBarLabelOnlyLabel => 'Jen štítek';

  @override
  String get designSystemProgressBarOffLabel => 'Vypnuto';

  @override
  String get designSystemProgressBarPercentageOnlyLabel => 'Procento';

  @override
  String get designSystemProgressBarQuestBarLabel => 'Quest lišta';

  @override
  String get designSystemProgressBarQuestLabel => 'Štítek mega odměny';

  @override
  String get designSystemProgressBarSampleLabel => 'Štítek ukazatele průběhu';

  @override
  String get designSystemRadioButtonLabel => 'Přepínač';

  @override
  String get designSystemScrollbarSizesTitle => 'Velikosti posuvníku';

  @override
  String get designSystemSearchClearLabel => 'Vymazat hledání';

  @override
  String get designSystemSearchFilledText => 'Hledání Lotti';

  @override
  String get designSystemSearchHintLabel => 'Zadej uživatele';

  @override
  String get designSystemSelectedLabel => 'Vybrané';

  @override
  String get designSystemSizeScaleTitle => 'Škála velikostí';

  @override
  String get designSystemSmallLabel => 'Malý';

  @override
  String get designSystemSpinnerPlainLabel => 'Bez pozadí';

  @override
  String get designSystemSpinnerSkeletonPulseLabel => 'Pulz';

  @override
  String get designSystemSpinnerSkeletonsTitle => 'Skelety';

  @override
  String get designSystemSpinnerSkeletonWaveLabel => 'Vlna';

  @override
  String get designSystemSpinnerSpinnersTitle => 'Spinnery';

  @override
  String get designSystemSpinnerTrackLabel => 'Se stopou';

  @override
  String designSystemSplitButtonDropdownSemantics(String label) {
    return 'Otevřít možnosti pro $label';
  }

  @override
  String get designSystemStateMatrixTitle => 'Matice stavů';

  @override
  String get designSystemSuccessLabel => 'Úspěch';

  @override
  String get designSystemTabBarTitle => 'Panel záložek';

  @override
  String get designSystemTabHeaderFiltersLabel => 'Filtry';

  @override
  String get designSystemTabPendingLabel => 'Čekající';

  @override
  String get designSystemTaskListBlockedLabel => 'Blokováno';

  @override
  String get designSystemTaskListDefaultLabel => 'Výchozí';

  @override
  String get designSystemTaskListHoverLabel => 'Přejetí';

  @override
  String get designSystemTaskListItemSectionTitle =>
      'Varianty položky seznamu úkolů';

  @override
  String get designSystemTaskListOnHoldLabel => 'Pozastaveno';

  @override
  String get designSystemTaskListOpenLabel => 'Otevřeno';

  @override
  String get designSystemTaskListPressedLabel => 'Stisknuto';

  @override
  String get designSystemTaskListSampleTime => '8:00-9:30';

  @override
  String get designSystemTaskListSampleTitle => 'Testování uživatelů';

  @override
  String get designSystemTaskListWithDividerLabel => 'S oddělovačem';

  @override
  String get designSystemTextareaErrorSample => 'Toto pole je povinné';

  @override
  String get designSystemTextareaHelperSample => 'Zadej svou zprávu zde';

  @override
  String get designSystemTextareaHintSample => 'Napiš něco...';

  @override
  String get designSystemTextareaLabelSample => 'Štítek';

  @override
  String get designSystemTextareaVariantsTitle => 'Varianty textarea';

  @override
  String get designSystemTextareaWithCounterLabel => 'S počítadlem';

  @override
  String get designSystemTextareaWithErrorLabel => 'S chybou';

  @override
  String get designSystemTextareaWithHelperLabel => 'S nápovědou';

  @override
  String get designSystemTieredTextTitle => 'Stupňovitý text ve třech šířkách';

  @override
  String get designSystemTimePickerFormatsTitle => 'Formáty času';

  @override
  String get designSystemTimePickerTwelveHourLabel => '12hodinový';

  @override
  String get designSystemTimePickerTwentyFourHourLabel => '24hodinový';

  @override
  String get designSystemTitleOnlyVariantTitle => 'Varianta pouze s názvem';

  @override
  String get designSystemToastDetailsLabel => 'Detaily oznámení';

  @override
  String get designSystemToggleLabel => 'Popisek přepínače';

  @override
  String get designSystemTooltipIconMessageSample =>
      'Užitečné informace o tomto poli';

  @override
  String get designSystemTooltipIconVariantsTitle => 'Ikona nápovědy';

  @override
  String get designSystemUndoLabel => 'Zpět';

  @override
  String get designSystemVariantMatrixTitle => 'Matice variant';

  @override
  String get designSystemVerticalLabel => 'Svislý';

  @override
  String get designSystemWarningLabel => 'Varování';

  @override
  String get designSystemWeeklyCalendarLabel => 'Týdenní kalendář';

  @override
  String get designSystemWithLabelLabel => 'Se štítkem';

  @override
  String get desktopEmptyStateSelectDashboard =>
      'Vyber panel, jehož podrobnosti chceš zobrazit';

  @override
  String get desktopEmptyStateSelectProject =>
      'Vyber projekt pro zobrazení podrobností';

  @override
  String get desktopEmptyStateSelectTask =>
      'Vyber úkol pro zobrazení podrobností';

  @override
  String deviceDeletedSuccess(String deviceName) {
    return '$deviceName odebráno ze synchronizace';
  }

  @override
  String get deviceDeleteFailedGeneric =>
      'Zařízení se nepodařilo odebrat. Zkontroluj připojení a zkus to znovu.';

  @override
  String deviceDeleteQuestion(String deviceName) {
    return 'Odebrat $deviceName z tvého synchronizačního účtu? Zařízení bude odhlášeno a před další synchronizací ho bude nutné znovu spárovat.';
  }

  @override
  String get documentAskClearLine => 'Pustit tento řádek';

  @override
  String get documentAskFailed =>
      'To se nepovedlo. Tvoje slova jsou pořád v poli.';

  @override
  String get documentAskHint => 'Klepni na řádek nebo si řekni o změnu';

  @override
  String get documentAskLineHint => 'Co se tu má změnit?';

  @override
  String get documentChangeHide => 'Skrýt značky';

  @override
  String documentChangeRunning(String model) {
    return '$model na tom pracuje';
  }

  @override
  String get documentChangeSee => 'Ukázat změnu';

  @override
  String get documentChangeTakenBack => 'Vzato zpět';

  @override
  String get documentChangeUndoFailed =>
      'Dokument se mezitím změnil. Vrať se raději ve Verzích.';

  @override
  String documentChatAbout(String title) {
    return 'O dokumentu $title';
  }

  @override
  String get documentChatAboutTask => 'Mluvit raději o celém úkolu';

  @override
  String get documentChatOpen => 'Chat o tomto dokumentu';

  @override
  String get documentChatOpenDocument => 'Otevřít';

  @override
  String documentChatWritten(String title) {
    return 'Dokument „$title“ je napsaný.';
  }

  @override
  String get documentDecide => 'Rozhodnout';

  @override
  String get documentDecideMessage => 'Pojďme to rozhodnout.';

  @override
  String get documentEditBold => 'Tučně';

  @override
  String get documentEditDiscard => 'Zahodit';

  @override
  String get documentEditDiscardMessage =>
      'Text přidaný od otevření se ztratí. Dokument zůstane, jaký byl.';

  @override
  String get documentEditDiscardTitle => 'Zahodit změny?';

  @override
  String get documentEditDone => 'Hotovo';

  @override
  String get documentEditHeading => 'Nadpis';

  @override
  String get documentEditList => 'Seznam';

  @override
  String documentHistoryAddedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count záznamů',
      one: '1 záznamu',
    );
    return 'Doplněno z $_temp0';
  }

  @override
  String get documentHistoryClosed => 'Uzavřeno';

  @override
  String documentHistoryConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vět potvrzeno',
      few: '$count věty potvrzeny',
      one: '1 věta potvrzena',
    );
    return '$_temp0';
  }

  @override
  String get documentHistoryFirst => 'První verze';

  @override
  String documentHistoryParagraphsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count odstavců přidáno',
      few: '$count odstavce přidány',
      one: '1 odstavec přidán',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count odstavců odebráno',
      few: '$count odstavce odebrány',
      one: '1 odstavec odebrán',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRewritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count odstavců přepsáno',
      few: '$count odstavce přepsány',
      one: '1 odstavec přepsán',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryRenamed(String title) {
    return 'Přejmenováno na „$title“';
  }

  @override
  String documentHistoryRestored(int number) {
    return 'Zpět na v$number';
  }

  @override
  String get documentHistoryUnchanged => 'Beze změn';

  @override
  String get documentNewNeedHint =>
      'Řekni to jednou větou: dopis, specifikace, zápis ze schůzky.';

  @override
  String get documentNewNeedLabel => 'Co potřebuješ?';

  @override
  String get documentOpenQuestion => 'Otevřená otázka';

  @override
  String get documentProposalChooseModel => 'Vyber model';

  @override
  String get documentProposalChooseSkill => 'Vyber druh';

  @override
  String documentProposalDefaultValue(String value) {
    return '$value · výchozí';
  }

  @override
  String get documentProposalDiscuss => 'Probrat';

  @override
  String documentProposalDiscussMessage(String title) {
    return 'Než „$title“ napíšeš, pojďme to projít.';
  }

  @override
  String get documentProposalDismiss => 'Zahodit';

  @override
  String get documentProposalDraftSaved =>
      'Text je už napsaný. Stačí ho uložit k úkolu, bez nového volání psaní.';

  @override
  String get documentProposalFailed =>
      'Dokument se nepodařilo napsat. Zkontroluj, jak se píše, a zkus to znovu.';

  @override
  String documentProposalImageLabel(int number) {
    return 'Obrázek $number';
  }

  @override
  String documentProposalImagesHint(int count) {
    return 'Obrázky pro model, nejvýše $count';
  }

  @override
  String documentProposalOpenQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ještě je otevřených $count otázek.',
      few: 'Ještě jsou otevřené $count otázky.',
      one: 'Jedna otázka je ještě otevřená.',
    );
    return '$_temp0';
  }

  @override
  String get documentProposalOutcomeUnknown =>
      'Poslední pokus skončil dřív, než se jeho text uložil. Nové psaní může znovu stát peníze.';

  @override
  String get documentProposalSkillLabel => 'Druh dokumentu';

  @override
  String get documentProposalSourceCategoryKnowledge => 'Znalosti kategorie';

  @override
  String get documentProposalSourceLinkedTasks => 'Propojené úkoly';

  @override
  String get documentProposalSourceProject => 'Projekt úkolu';

  @override
  String get documentProposalSourcePullRequests => 'Pull requesty úkolu';

  @override
  String get documentProposalSourcesAlways =>
      'Tento úkol a jeho záznam se čtou vždy.';

  @override
  String get documentProposalSourcesLabel => 'Co se čte';

  @override
  String get documentProposalSuggested => 'Navrženo';

  @override
  String get documentProposalThinkingHint =>
      'Vyšší úrovně přemýšlejí déle: lepší odpovědi, ale pomaleji a dráž.';

  @override
  String get documentProposalWrite => 'Napsat';

  @override
  String get documentProposalWritten => 'Dokument je napsaný';

  @override
  String get documentReviewAdded => 'Přidáno v této verzi';

  @override
  String get documentReviewAfter => 'Potom';

  @override
  String get documentReviewAskForChanges => 'Požádat o změny';

  @override
  String get documentReviewBefore => 'Předtím';

  @override
  String get documentReviewClose => 'Zavřít kontrolu';

  @override
  String documentReviewCounts(int added, int removed, int rewritten) {
    return 'Přidáno: $added, odebráno: $removed, přepsáno: $rewritten';
  }

  @override
  String documentReviewNotInVersion(int number) {
    return 'Není ve v$number';
  }

  @override
  String get documentReviewOpen => 'Zobrazit vedle sebe';

  @override
  String get documentReviewRemoved => 'Odebráno v této verzi';

  @override
  String get documentReviewRewritten => 'Přepsáno v této verzi';

  @override
  String documentReviewUndo(int number) {
    return 'Obnovit v$number';
  }

  @override
  String documentSkillCopyName(String name) {
    return '$name (kopie)';
  }

  @override
  String get documentSkillCreateTitle => 'Nová dovednost psaní';

  @override
  String get documentSkillCustomizedBadge => 'Upraveno';

  @override
  String get documentSkillDefaultCodingName => 'Specifikace';

  @override
  String get documentSkillDefaultCodingWhen =>
      'Co vytvořit, proč a jak poznat, že je hotovo. Pro člověka nebo programovacího agenta, jako je Claude Code nebo Codex.';

  @override
  String get documentSkillDefaultEmailName => 'Navazující e-mail';

  @override
  String get documentSkillDefaultEmailWhen =>
      'E-mail po schůzce, hovoru nebo dodávce, připravený k odeslání.';

  @override
  String get documentSkillDefaultGeneralName => 'Obecné psaní';

  @override
  String get documentSkillDefaultGeneralWhen =>
      'Když o to požádáš: poznámky, plány, vysvětlení a koncepty.';

  @override
  String get documentSkillDefaultImageName => 'Prompt pro obrázek';

  @override
  String get documentSkillDefaultImageWhen =>
      'Prompt pro AI generátor obrázků z úkolu a jeho poznámek.';

  @override
  String get documentSkillDefaultMeetingName => 'Shrnutí schůzky';

  @override
  String get documentSkillDefaultMeetingWhen =>
      'Shrnutí schůzky nebo hovoru: rozhodnutí, otevřené otázky a další kroky.';

  @override
  String get documentSkillDefaultOnePagerName => 'Jednostránkový přehled';

  @override
  String get documentSkillDefaultOnePagerWhen =>
      'Jediná stránka, která úkol vysvětlí nováčkovi.';

  @override
  String get documentSkillDefaultStatusName => 'Zpráva o stavu';

  @override
  String get documentSkillDefaultStatusWhen =>
      'Kde úkol stojí, pro někoho zvenku: pokrok, rizika a co přijde dál.';

  @override
  String documentSkillDeleteMessage(String name) {
    return '„$name“ bude smazána. Dokumenty, které s ní vznikly, zůstanou, jak jsou.';
  }

  @override
  String get documentSkillEditTitle => 'Upravit dovednost psaní';

  @override
  String get documentSkillGroupBuiltIn => 'Vestavěné';

  @override
  String get documentSkillGroupOwn => 'Tvoje dovednosti';

  @override
  String get documentSkillInstructionsHelper =>
      'Jak se dokument píše. Shrnutí a strukturu doplníme za tebe.';

  @override
  String get documentSkillInstructionsLabel => 'Pokyny pro psaní';

  @override
  String get documentSkillModelLabel => 'Model pro psaní';

  @override
  String get documentSkillModelUnavailableBadge => 'Model není k dispozici';

  @override
  String get documentSkillNameLabel => 'Název';

  @override
  String get documentSkillNameRequired => 'Pojmenuj dovednost.';

  @override
  String get documentSkillNotFound => 'Tato dovednost psaní už neexistuje.';

  @override
  String get documentSkillProfileModelBadge => 'Špičkový model profilu';

  @override
  String get documentSkillResetConfirm => 'Obnovit';

  @override
  String documentSkillResetMessage(String name) {
    return 'Tvé změny v „$name“ se ztratí. Dokumenty, které s ní vznikly, zůstanou, jak jsou.';
  }

  @override
  String get documentSkillSyncNote =>
      'Dovednosti psaní se synchronizují s tvým nastavením AI. Úprava nespouští žádnou AI.';

  @override
  String get documentSkillWhenHelper =>
      'Agent podle toho vybírá dovednost pro požadavek.';

  @override
  String get documentSkillWhenLabel => 'Kdy ji použít';

  @override
  String get documentSkillWriteYourself => 'Napsat ručně';

  @override
  String get documentVersionGoBack => 'Vrátit se k této verzi';

  @override
  String documentVersionYouAsked(String text) {
    return 'Tvoje přání: „$text“';
  }

  @override
  String documentVersionYouChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tvoje změny v $count odstavcích.',
      one: 'Tvoje změna v 1 odstavci.',
    );
    return '$_temp0';
  }

  @override
  String get documentVersionYouRenamed => 'Tvoje změna názvu.';

  @override
  String get documentWriterUnnamed => 'Model';

  @override
  String get documentWritingHow => 'Jak se píše';

  @override
  String documentWritingReads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'čte tento úkol a $count dalších zdrojů',
      few: 'čte tento úkol a $count další zdroje',
      one: 'čte tento úkol a 1 další zdroj',
      zero: 'čte tento úkol',
    );
    return '$_temp0';
  }

  @override
  String documentWritingRunning(String model) {
    return '$model píše';
  }

  @override
  String documentWritingWriter(String model) {
    return '$model to napíše';
  }

  @override
  String get doneButton => 'Hotovo';

  @override
  String downloadSizeMegabytes(String megabytes) {
    return '$megabytes MB';
  }

  @override
  String get editLinkTypeFailedMessage =>
      'Vztah se nepodařilo upravit. Zkuste to prosím znovu.';

  @override
  String get editMenuTitle => 'Upravit';

  @override
  String get editorDiscardChanges => 'Zahodit změny';

  @override
  String get editorInsertDivider => 'Vložit oddělovač';

  @override
  String get editorMoreFormatting => 'Více formátování';

  @override
  String get editorPlaceholder => 'Zadej poznámky…';

  @override
  String get embeddingModelCheckFailed =>
      'Model v tomto zařízení se nepodařilo zkontrolovat.';

  @override
  String get embeddingModelDescription =>
      'Vyhledávání podle významu běží na tomto zařízení. Stáhni si model jednou a můžeš ho používat.';

  @override
  String get embeddingModelDownloadAction => 'Stáhnout';

  @override
  String get embeddingModelDownloadFailed =>
      'Stahování se nedokončilo. Zkontroluj připojení a zkus to znovu.';

  @override
  String get embeddingModelDownloading => 'Stahuje se';

  @override
  String embeddingModelDownloadSemantics(String model) {
    return 'Stáhnout $model';
  }

  @override
  String get embeddingModelInstalled => 'V tomto zařízení';

  @override
  String get embeddingModelRetry => 'Zkusit znovu';

  @override
  String get embeddingModelTerms => 'Podmínky použití Gemma';

  @override
  String get embeddingSelectAll => 'Vybrat vše';

  @override
  String get embeddingUnselectAll => 'Zrušit výběr';

  @override
  String get enhancedPromptFormPreconfiguredPromptDescription =>
      'Vyber z připravených šablon výzev';

  @override
  String get enterCategoryName => 'Zadej název kategorie';

  @override
  String get entryActionBarAddLinkedTask =>
      'Přidat úkol propojený s tímto záznamem';

  @override
  String get entryActions => 'Akce';

  @override
  String get entryLabelsActionSubtitle =>
      'Přiřadit štítky pro organizaci tohoto záznamu';

  @override
  String get entryLabelsActionTitle => 'Štítky';

  @override
  String get entryLabelsEditTooltip => 'Upravit štítky';

  @override
  String get entryLabelsHeaderTitle => 'Štítky';

  @override
  String get entryLabelsNoLabels => 'Žádné přiřazené štítky';

  @override
  String get entryPlaceCredit =>
      'Názvy míst: GeoNames, CC BY 4.0\nHranice: Overture Maps, OpenStreetMap, ODbL';

  @override
  String get entryTypeLabelAiResponse => 'Odpověď AI';

  @override
  String get entryTypeLabelCheckIn => 'Kontakt';

  @override
  String get entryTypeLabelChecklist => 'Kontrolní seznam';

  @override
  String get entryTypeLabelChecklistItem => 'Úkol';

  @override
  String get entryTypeLabelDayPlan => 'Denní plán';

  @override
  String get entryTypeLabelDocument => 'Dokument';

  @override
  String get entryTypeLabelHabitCompletionEntry => 'Návyk';

  @override
  String get entryTypeLabelJournalAudio => 'Audio';

  @override
  String get entryTypeLabelJournalEntry => 'Text';

  @override
  String get entryTypeLabelJournalEvent => 'Událost';

  @override
  String get entryTypeLabelJournalImage => 'Fotografie';

  @override
  String get entryTypeLabelJournalVideo => 'Video';

  @override
  String get entryTypeLabelListen => 'Hudba';

  @override
  String get entryTypeLabelMeasurementEntry => 'Naměřeno';

  @override
  String get entryTypeLabelPerson => 'Osoba';

  @override
  String get entryTypeLabelPullRequest => 'Pull request';

  @override
  String get entryTypeLabelQuantitativeEntry => 'Zdraví';

  @override
  String get entryTypeLabelSocialPost => 'Příspěvek ze sociálních sítí';

  @override
  String get entryTypeLabelSurveyEntry => 'Průzkum';

  @override
  String get entryTypeLabelTask => 'Úkol';

  @override
  String get entryTypeLabelWorkoutEntry => 'Cvičení';

  @override
  String get eventAgentAssignHint =>
      'Sepíše shrnutí z fotek a poznámek události pomocí vestavěné AI.';

  @override
  String eventConsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Dostane název, tvoje poznámky, místo, kdo tam byl, a $count fotek.',
      few: 'Dostane název, tvoje poznámky, místo, kdo tam byl, a $count fotky.',
      one: 'Dostane název, tvoje poznámky, místo, kdo tam byl, a 1 fotku.',
      zero: 'Dostane název, tvoje poznámky, místo a kdo tam byl.',
    );
    return '$_temp0 Patří k tomu i hlasové poznámky, úkoly a všechno další, co přidáš později, a přečíst si to můžou i tvoji ostatní agenti. U cloudového modelu jde vše k poskytovateli.';
  }

  @override
  String get eventConsentLater => 'Nechat ji přečíst agentem';

  @override
  String get eventConsentNoBody => 'Nic odsud nejde samo do žádného modelu.';

  @override
  String get eventConsentNoTitle => 'Tato událost nemá agenta';

  @override
  String get eventConsentNotNow => 'Teď ne';

  @override
  String get eventConsentTitle => 'Smí si agent tuto událost přečíst?';

  @override
  String get eventConsentYes => 'Ano, smí číst';

  @override
  String get eventNameLabel => 'Událost:';

  @override
  String get eventReportAdd => 'Doplnit';

  @override
  String get eventReportAdding => 'Upravuje se zpráva…';

  @override
  String get eventReportChange => 'Změnit';

  @override
  String get eventReportChanged => 'Zpráva se mezitím změnila. Zkus to znovu.';

  @override
  String get eventReportClose => 'Uzavřít zprávu';

  @override
  String eventReportClosedOn(String date) {
    return 'Uzavřeno $date';
  }

  @override
  String eventReportClosedOnChanged(String date) {
    return 'Uzavřeno $date, od té doby změněno';
  }

  @override
  String get eventReportCloseHint =>
      'Říkáš tím, že je zpráva hotová. Později ji ještě můžeš změnit: každá změna zůstane v historii a zprávu pak potvrdíš znovu.';

  @override
  String get eventReportConfirmClose => 'Potvrdit a uzavřít';

  @override
  String get eventReportConfirmedByYou => 'Potvrzeno tebou.';

  @override
  String get eventReportDeleteMessage =>
      'Zpráva i její historie se odstraní na všech zařízeních. Tvoje nahrávky zůstanou.';

  @override
  String get eventReportDeleteTitle => 'Smazat tuto zprávu?';

  @override
  String get eventReportDraft => 'Koncept';

  @override
  String get eventReportEdit => 'Upravit zprávu';

  @override
  String get eventReportFailed => 'To se nepovedlo. Zkus to znovu.';

  @override
  String get eventReportFromEvent => 'Samotná událost';

  @override
  String get eventReportGone => 'Tato zpráva byla smazána.';

  @override
  String get eventReportKeep => 'Ponechat';

  @override
  String get eventReportNoModel =>
      'Pro kategorii této události není nastaven žádný model AI. Můžeš to napsat vlastními slovy.';

  @override
  String get eventReportNoSource => 'V tvých záznamech to není.';

  @override
  String get eventReportNothingNew => 'Není nic nového, z čeho psát.';

  @override
  String get eventReportNudge => 'Zatím nemá hotovou zprávu.';

  @override
  String get eventReportNudgeAction => 'Napsat zprávu';

  @override
  String get eventReportOffer =>
      'Jaké to bylo? Řekni to jednou větou, nebo třeba deseti. Čím víc řekneš, tím delší bude zpráva.';

  @override
  String eventReportPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count záznamů tu ještě není.',
      few: '$count záznamy tu ještě nejsou.',
      one: '1 záznam tu ještě není.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportRemove => 'Odebrat';

  @override
  String get eventReportSay => 'Říct, jaké to bylo';

  @override
  String get eventReportSayChange =>
      'Řekni, co změnit: zkrátit, něco vynechat nebo něco přidat.';

  @override
  String get eventReportSentenceTitle => 'Odkud to je';

  @override
  String get eventReportShowClosed => 'Přečíst uzavřenou verzi';

  @override
  String get eventReportSourceGone => 'Už neexistuje';

  @override
  String get eventReportTapSentence => 'Klepni na větu a uvidíš, odkud je.';

  @override
  String get eventReportTitle => 'Zpráva';

  @override
  String eventReportToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vět ke kontrole',
      few: '$count věty ke kontrole',
      one: '1 věta ke kontrole',
    );
    return '$_temp0';
  }

  @override
  String eventReportUnsourced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vět nevychází z tvých záznamů. Klepni na některou a ponech ji, změň nebo odeber.',
      few:
          '$count věty nevycházejí z tvých záznamů. Klepni na některou a ponech ji, změň nebo odeber.',
      one: '1 věta nevychází z tvých záznamů. Klepni na ni a ponech ji, změň nebo odeber.',
    );
    return '$_temp0';
  }

  @override
  String eventReportWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count soukromých záznamů zůstává stranou, protože zpráva není soukromá.',
      few:
          '$count soukromé záznamy zůstávají stranou, protože zpráva není soukromá.',
      one: '1 soukromý záznam zůstává stranou, protože zpráva není soukromá.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportWrite => 'Použít moje poslední slova';

  @override
  String get eventReportWriteByHand => 'Napsat vlastními slovy';

  @override
  String get eventReportWriting => 'Zpráva se píše…';

  @override
  String get eventsAddCoverPhoto => 'Přidat titulní fotku';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'Kategorie této události nemá žádný AI profil, který by automaticky analyzoval fotky nebo přepisoval hlasové poznámky, takže se její fotky a hlasové poznámky samy nezpracují.';

  @override
  String get eventsAutomaticInferenceOff =>
      'Automatická inference je pro kategorii této události vypnutá, takže její fotky se samy neanalyzují a hlasové poznámky se samy nepřepíšou.';

  @override
  String eventsCancelledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zrušených',
      few: '$count zrušené',
      one: '1 zrušená',
    );
    return '$_temp0';
  }

  @override
  String get eventsChangeCover => 'Změnit obálku';

  @override
  String get eventsDeleteEvent => 'Smazat událost';

  @override
  String get eventsEditTitleLabel => 'Upravit název události';

  @override
  String get eventsEmptyTitle => 'Zatím žádné události';

  @override
  String get eventsFilterAllExceptCancelled => 'Vše kromě zrušených';

  @override
  String get eventsFilterToComplete => 'Ještě k dokončení';

  @override
  String get eventsFilterTooltip => 'Filtrovat události';

  @override
  String get eventsFilterWithoutFinalReport => 'Bez hotové zprávy';

  @override
  String eventsFromPostAdded(String title) {
    return 'Přidáno k: $title';
  }

  @override
  String get eventsFromPostAddFailed => 'Příspěvek se nepodařilo přidat';

  @override
  String get eventsFromPostAllow => 'Povolit přístup';

  @override
  String get eventsFromPostChooseMore => 'Vybrat další';

  @override
  String eventsFromPostChosen(int count) {
    return 'Vybráno: $count';
  }

  @override
  String get eventsFromPostFailed => 'Událost se nepodařilo uložit';

  @override
  String eventsFromPostMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotek se nepodařilo přidat',
      few: '$count fotky se nepodařilo přidat',
      one: '1 fotku se nepodařilo přidat',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostNoAccess => 'Lotti nemá přístup ke tvým fotkám.';

  @override
  String get eventsFromPostNoPhotos => 'Z těchto dnů tu nejsou žádné fotky.';

  @override
  String eventsFromPostOnly(String place) {
    return 'Jen $place';
  }

  @override
  String get eventsFromPostPhotos => 'Fotky z té doby';

  @override
  String eventsFromPostSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uložit událost s $count fotkami',
      one: 'Uložit událost s 1 fotkou',
      zero: 'Uložit událost',
    );
    return '$_temp0';
  }

  @override
  String eventsFromPostSaving(int number, int total) {
    return 'Přidávání fotky $number z $total';
  }

  @override
  String get eventsFromPostSayMore => 'Říct víc';

  @override
  String get eventsFromPostSomeAccess =>
      'Lotti vidí jen fotky, které máš povolené.';

  @override
  String get eventsFromPostTell => 'Řekni, jaké to bylo';

  @override
  String get eventsFromPostThatDay => 'Ten den';

  @override
  String get eventsFromPostThreeDays => '± 3 dny';

  @override
  String get eventsFromPostWeek => '± 1 týden';

  @override
  String get eventShareAddCaption => 'Přidat popis';

  @override
  String eventShareAddPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Přidat $count fotek',
      few: 'Přidat $count fotky',
      one: 'Přidat 1 fotku',
    );
    return '$_temp0';
  }

  @override
  String eventShareAddTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Přidat $count textů',
      few: 'Přidat $count texty',
      one: 'Přidat 1 text',
    );
    return '$_temp0';
  }

  @override
  String get eventShareAfterEvent => 'Zaznamenáno po události';

  @override
  String get eventShareAll => 'Vše';

  @override
  String get eventShareChangeSpot => 'Změnit místo';

  @override
  String get eventShareChooseSpot => 'Vybrat místo';

  @override
  String get eventShareCredit => 'Vytvořeno v Lotti';

  @override
  String get eventShareCrop => 'Oříznout';

  @override
  String eventShareCropTo(String spot) {
    return 'Oříznout: $spot';
  }

  @override
  String get eventShareFrameBlurred =>
      'Fotka není dost ostrá na větší přiblížení.';

  @override
  String get eventShareFrameLarger => 'Větší';

  @override
  String get eventShareFramePhoto => 'Přiblížit nebo oříznout';

  @override
  String get eventShareFrameSmaller => 'Menší';

  @override
  String get eventShareFrameTitle => 'Co má být vidět?';

  @override
  String eventShareGets(Object provider) {
    return '$provider dostane tvá slova, názvy zastávek a časy. Žádné fotky.';
  }

  @override
  String get eventShareHideMap => 'Skrýt mapu';

  @override
  String get eventShareHidePeople => 'Neuvádět, kdo tam byl';

  @override
  String get eventShareHideReport => 'Skrýt tvou zprávu';

  @override
  String eventShareMoveBefore(String stop, String other) {
    return 'Přesunout $stop před $other';
  }

  @override
  String eventShareMoveFirst(Object stop) {
    return 'Přesunout $stop na začátek';
  }

  @override
  String eventShareMoveLast(String stop) {
    return 'Přesunout $stop na konec';
  }

  @override
  String get eventShareNameStop => 'Pojmenuj tuto zastávku';

  @override
  String eventShareNameStopAt(String time) {
    return 'Název zastávky v $time';
  }

  @override
  String get eventShareNoConnection => 'Vyžaduje připojení';

  @override
  String get eventShareNone => 'Nic';

  @override
  String get eventShareNotWritten => 'Řečeno nebo importováno';

  @override
  String eventSharePageNumber(int page, int pages) {
    return 'Strana $page z $pages';
  }

  @override
  String eventSharePageOf(int page, int pages) {
    return '$page z $pages';
  }

  @override
  String eventSharePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stran',
      few: '$count strany',
      one: '1 strana',
    );
    return '$_temp0';
  }

  @override
  String get eventSharePause => 'Pozastavit';

  @override
  String get eventSharePdf => 'PDF';

  @override
  String get eventSharePlay => 'Přehrát';

  @override
  String get eventSharePreview => 'Náhled';

  @override
  String eventShareProposal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count změn',
      few: '$count změny',
      one: '1 změna',
    );
    return '$_temp0';
  }

  @override
  String get eventShareRemoveCaption => 'Odebrat popis';

  @override
  String eventShareRemovePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odebrat $count fotek',
      few: 'Odebrat $count fotky',
      one: 'Odebrat 1 fotku',
    );
    return '$_temp0';
  }

  @override
  String eventShareRemoveTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odebrat $count textů',
      few: 'Odebrat $count texty',
      one: 'Odebrat 1 text',
    );
    return '$_temp0';
  }

  @override
  String get eventShareReport => 'Tvá zpráva';

  @override
  String get eventShareSave => 'Uložit…';

  @override
  String eventShareSaved(String name) {
    return 'Uloženo: $name';
  }

  @override
  String get eventShareSayHint => 'Co se má změnit?';

  @override
  String get eventShareSayNoModel =>
      'Nastav pro kategorii této události model AI a pak můžeš říct, co se má změnit.';

  @override
  String get eventShareSayNothing =>
      'Nevzešla z toho žádná změna. Řekni to jinak.';

  @override
  String get eventShareShare => 'Sdílet…';

  @override
  String get eventShareShowMap => 'Zobrazit mapu';

  @override
  String get eventShareShowPeople => 'Uvést, kdo tam byl';

  @override
  String get eventShareShowReport => 'Zobrazit tvou zprávu';

  @override
  String eventShareSlideNumber(int page, int pages) {
    return 'Snímek $page z $pages';
  }

  @override
  String get eventShareStory => 'Příběh';

  @override
  String get eventShareThinking => 'Přemýšlí se…';

  @override
  String get eventShareTitle => 'Sdílet shrnutí';

  @override
  String get eventShareWhichPhoto => 'Která fotka?';

  @override
  String get eventShareWholePhoto => 'Zobrazit celou fotku';

  @override
  String eventShareWith(String people) {
    return 'lidé: $people';
  }

  @override
  String get eventShareZoomIn => 'Přiblížit';

  @override
  String eventShareZoomInOn(String spot) {
    return 'Přiblížit: $spot';
  }

  @override
  String eventsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Za $days dní',
      few: 'Za $days dny',
      one: 'Zítra',
      zero: 'Dnes',
    );
    return '$_temp0';
  }

  @override
  String get eventsIntensityClear => 'Zřetelně';

  @override
  String get eventsIntensityDeep => 'Hluboce';

  @override
  String get eventsIntensityLight => 'Lehce';

  @override
  String get eventsIntensityQuestion => 'Jak silně to na tebe zapůsobilo?';

  @override
  String get eventsLanguageLabel => 'Jazyk';

  @override
  String eventsMetricPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotek',
      few: '$count fotky',
      one: '1 fotka',
    );
    return '$_temp0';
  }

  @override
  String eventsMetricTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count úkolů',
      few: '$count úkoly',
      one: '1 úkol',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewEvent => 'Nová událost';

  @override
  String get eventsNoResults => 'Žádné odpovídající události';

  @override
  String get eventsNoveltyDifferent => 'Trochu jiné';

  @override
  String get eventsNoveltyFirstTime => 'Poprvé';

  @override
  String get eventsNoveltyQuestion => 'Jak nové to bylo?';

  @override
  String get eventsNoveltyRoutine => 'Rutina';

  @override
  String get eventsPageTitle => 'Události';

  @override
  String get eventsPeopleAdd => 'Přidat lidi';

  @override
  String get eventsPeopleEdit => 'Upravit lidi';

  @override
  String get eventsPeoplePickerTitle => 'Kdo tam byl?';

  @override
  String get eventsPeopleSaveFailed => 'Nepodařilo se upravit, kdo tam byl.';

  @override
  String get eventsPeopleSection => 'Lidé';

  @override
  String get eventsPhotoAnalysisOpen => 'Otevřít analýzu fotky';

  @override
  String get eventsPhotoAnalysisOpenEntry => 'Otevřít fotku';

  @override
  String get eventsPhotoAnalysisTitle => 'Co fotka ukazuje';

  @override
  String eventsPhotoPosition(int index, int count) {
    return 'Fotka $index z $count';
  }

  @override
  String get eventsPhotosSection => 'Fotky';

  @override
  String get eventsPhotoTilesTooltip => 'Dlaždice s fotkami';

  @override
  String get eventsPlacesNoneDuringEvent =>
      'Mezi začátkem a koncem události nebylo zaznamenáno žádné místo.';

  @override
  String get eventsPlacesSection => 'Místa';

  @override
  String get eventsPlacesShowAll => 'Zobrazit všechny propojené záznamy';

  @override
  String get eventsProjectAdd => 'Přidat do projektu';

  @override
  String get eventsProjectEdit => 'Změnit projekt';

  @override
  String get eventsProjectSaveFailed =>
      'Projekt této události se nepodařilo změnit.';

  @override
  String eventsRatingStarLabel(int starIndex, int totalStars) {
    return 'Ohodnoť $starIndex z $totalStars hvězdiček';
  }

  @override
  String get eventsRecapAwaitingContent =>
      'Přidej fotku nebo poznámku a tady se objeví shrnutí.';

  @override
  String get eventsRecapUnavailable => 'Shrnutí se nepodařilo načíst.';

  @override
  String get eventsSearchHint => 'Hledat události';

  @override
  String get eventsSectionUpcoming => 'Nadcházející';

  @override
  String get eventsStatusCancelled => 'Zrušeno';

  @override
  String get eventsStatusCompleted => 'Dokončeno';

  @override
  String get eventsStatusMissed => 'Zmeškáno';

  @override
  String get eventsStatusOngoing => 'Probíhá';

  @override
  String get eventsStatusPickerTitle => 'Stav';

  @override
  String get eventsStatusPlanned => 'Naplánováno';

  @override
  String get eventsStatusPostponed => 'Odloženo';

  @override
  String get eventsStatusRescheduled => 'Přeplánováno';

  @override
  String get eventsStatusTentative => 'Předběžně';

  @override
  String get eventsSummaryTitle => 'Souhrn';

  @override
  String get eventsTasksSection => 'Úkoly';

  @override
  String get eventsTimelineEmpty =>
      'Přidej fotky, poznámky nebo hlasovou poznámku';

  @override
  String get eventsTimelineNote => 'Poznámka';

  @override
  String get eventsTimelinePhoto => 'Fotka';

  @override
  String get eventsTimelineSection => 'Časová osa';

  @override
  String get eventsTimelineTimeRecording => 'Záznam času';

  @override
  String get eventsTitleHint => 'Název události';

  @override
  String get eventsVoiceNote => 'Hlasová poznámka';

  @override
  String get favoriteLabel => 'Oblíbené';

  @override
  String get fileMenuNewEllipsis => 'Nový ...';

  @override
  String get fileMenuNewEntry => 'Nový záznam';

  @override
  String get fileMenuNewScreenshot => 'Snímek obrazovky';

  @override
  String get fileMenuNewTask => 'Úkol';

  @override
  String get fileMenuTitle => 'Soubor';

  @override
  String get filterSelectionNoMatches => 'Žádné shody';

  @override
  String get frontChatActionFailed => 'Nepovedlo se. Zkus to znovu.';

  @override
  String frontChatArchivedRow(int count) {
    return 'Archivované chaty · $count';
  }

  @override
  String get frontChatArchivedToast => 'Chat archivován.';

  @override
  String frontChatCategoryChip(String name) {
    return 'Kategorie tohoto chatu: $name';
  }

  @override
  String get frontChatCategoryEverything => 'Vše';

  @override
  String get frontChatCategorySheetBody =>
      'Od teď vycházejí odpovědi v tomto chatu jen z této kategorie.';

  @override
  String get frontChatCategorySheetMention =>
      'Když ve zprávě napíšeš @, zúžíš jen tu jednu otázku.';

  @override
  String get frontChatCategorySheetTitle => 'Chat v kategorii';

  @override
  String get frontChatCompanionShow => 'Zobrazit společníka';

  @override
  String get frontChatDeleteExplanation =>
      'Smazat tento chat? Jeho zprávy se skryjí na všech zařízeních, nevymažou se. Co sis z tohoto chatu uložil, zůstane, kde je.';

  @override
  String get frontChatDraftNext => 'Další koncept';

  @override
  String frontChatDraftPage(int page, int count) {
    return '$page/$count';
  }

  @override
  String frontChatDraftPageLabel(int page, int count) {
    return 'Koncept $page z $count';
  }

  @override
  String get frontChatDraftPrevious => 'Předchozí koncept';

  @override
  String get frontChatDrawerClose => 'Zavřít chaty';

  @override
  String get frontChatEmpty =>
      'Zeptej se na úkol, cíl, projekt nebo osobu, nebo řekni, co se stalo. Odpoví správný agent a nic se neuloží, dokud neťukneš.';

  @override
  String get frontChatFailedAuthentication =>
      'Tvůj poskytovatel AI odmítl klíč API. Zkontroluj ho v Nastavení.';

  @override
  String get frontChatFailedNetwork =>
      'Tvůj poskytovatel AI není dostupný. Zkontroluj připojení a pak to zkus znovu.';

  @override
  String get frontChatFailedNoAnswer =>
      'Společník nedokončil odpověď. Zkus to znovu, nebo to řekni jinak.';

  @override
  String get frontChatFailedNoModel =>
      'Pro společníka není nastavený žádný model AI. Vyber nějaký v Nastavení.';

  @override
  String get frontChatFailedProvider =>
      'Tvůj poskytovatel AI odpověděl chybou. Zkus to za chvíli znovu.';

  @override
  String get frontChatFailedRateLimit =>
      'Tvůj poskytovatel AI právě omezuje požadavky. Chvíli počkej a pak to zkus znovu.';

  @override
  String get frontChatFailedTimeout =>
      'Tvému poskytovateli AI trvala odpověď příliš dlouho. Zkus to znovu.';

  @override
  String frontChatInboxChip(int count) {
    return 'Příchozí $count';
  }

  @override
  String get frontChatInboxEmpty => 'Nic na tebe nečeká.';

  @override
  String get frontChatInboxTitle => 'Příchozí';

  @override
  String get frontChatMessageActions => 'Akce se zprávou';

  @override
  String get frontChatMessageBusy => 'Ještě se na tom pracuje';

  @override
  String get frontChatMessageBusyHint =>
      'Nejdřív zastav společníka, pak to můžeš upravit.';

  @override
  String get frontChatMessageCopied => 'Zpráva zkopírována';

  @override
  String get frontChatMessageCopy => 'Kopírovat';

  @override
  String get frontChatMessageEdit => 'Upravit';

  @override
  String frontChatMessageSentAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get frontChatMessageStopped => 'Zastaveno';

  @override
  String get frontChatNoChats =>
      'Zatím žádné chaty. Na něco se zeptej a jeden začne.';

  @override
  String get frontChatNoMatchingChats => 'Žádný název chatu neodpovídá.';

  @override
  String get frontChatOlder => 'Starší';

  @override
  String get frontChatOpen => 'Zeptat se společníka';

  @override
  String get frontChatPlaceholder => 'Zeptej se na cokoli…';

  @override
  String frontChatPlaceholderScoped(String category) {
    return 'Zeptej se na téma $category…';
  }

  @override
  String get frontChatPrevious7Days => 'Posledních 7 dní';

  @override
  String frontChatProfileChanged(String profile) {
    return 'Společník nyní používá $profile';
  }

  @override
  String get frontChatProfileFollowsDefault =>
      'Společník nyní sleduje výchozí profil z Nastavení';

  @override
  String get frontChatProfileMenuItem => 'AI profil';

  @override
  String get frontChatProfileUseDefault => 'Výchozí z Nastavení';

  @override
  String get frontChatReplayAnswer => 'Řekni to znovu';

  @override
  String get frontChatResponding => 'Hledá, kdo to ví…';

  @override
  String get frontChatRowMenuHint => 'Akce chatu';

  @override
  String get frontChatSearchChats => 'Hledat v chatech';

  @override
  String get frontChatSpokenAnswers => 'Mluvené odpovědi';

  @override
  String get frontChatStarterDueToday => 'Co je dnes potřeba dokončit?';

  @override
  String get frontChatStarterOverdue => 'Co je po termínu?';

  @override
  String get frontChatStarterThisWeek => 'Na čem se tento týden pracovalo?';

  @override
  String get frontChatTitle => 'Společník';

  @override
  String get frontChatYesterday => 'Včera';

  @override
  String frontDayPlanMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dalších',
      few: '$count další',
      one: '1 další',
    );
    return '$_temp0';
  }

  @override
  String get frontDoorActionFailed => 'To se nepovedlo.';

  @override
  String get frontDoorAnswerHidden =>
      'Skryto: vychází z něčeho, co už nevidíš.';

  @override
  String frontDoorAttribution(String owner) {
    return 'Od: $owner';
  }

  @override
  String frontDoorAwaitingReply(String owner) {
    return '$owner ještě odpovídá…';
  }

  @override
  String get frontDoorChangeDay => 'Změnit dnešek';

  @override
  String get frontDoorCoverRequested => 'obálka vyžádána';

  @override
  String get frontDoorDayPlanned => 'Dnešní plán změněn';

  @override
  String get frontDoorDayProposal => 'Změnit dnešní plán?';

  @override
  String get frontDoorDeclined => 'Neuloženo';

  @override
  String get frontDoorEventCreated => 'Vytvořena událost';

  @override
  String frontDoorFailed(String owner) {
    return 'Dotaz na $owner selhal.';
  }

  @override
  String get frontDoorFile => 'Uložit';

  @override
  String frontDoorFiledUnder(String owner) {
    return 'Uloženo pod $owner';
  }

  @override
  String get frontDoorFromJournal => 'Z tvého deníku';

  @override
  String get frontDoorInbox => 'Kam s tím?';

  @override
  String get frontDoorInboxInstead => 'Kam s tím místo toho?';

  @override
  String get frontDoorIncomplete => 'může být neúplné';

  @override
  String frontDoorInferenceUnavailable(String owner) {
    return '$owner nemá funkční nastavení AI.';
  }

  @override
  String get frontDoorJournalUnavailable =>
      'Žádné nastavení AI nemůže odpovědět z tvého deníku.';

  @override
  String get frontDoorKindGoal => 'cíl';

  @override
  String get frontDoorKindOther => 'tohle';

  @override
  String get frontDoorKindPerson => 'osoba';

  @override
  String get frontDoorKindProject => 'projekt';

  @override
  String get frontDoorKindTask => 'úkol';

  @override
  String get frontDoorLeaveIt => 'Nechat být, nic se nevytvoří';

  @override
  String get frontDoorLeft => 'Ponecháno tady ve vlákně';

  @override
  String get frontDoorMakeEvent => 'Udělat z toho událost';

  @override
  String get frontDoorMakeEventHint => 'Předběžná událost nazvaná tvými slovy';

  @override
  String get frontDoorMakePrompt => 'Úkol se specifikací';

  @override
  String get frontDoorMakePromptHint => 'Úkol a specifikace z tvých slov';

  @override
  String get frontDoorMakeTask => 'Udělat z toho úkol';

  @override
  String get frontDoorMakeTaskHint => 'Úkol z tvých slov, po pár volbách';

  @override
  String get frontDoorNewProject => 'Nový projekt…';

  @override
  String get frontDoorNewProjectHint => 'Otevře nový projekt s tvými slovy';

  @override
  String frontDoorNoAgent(String owner) {
    return '$owner zatím nemá agenta, kterého by se dalo zeptat.';
  }

  @override
  String get frontDoorNoDoor => 'Zatím to není kam vzít.';

  @override
  String get frontDoorNotThis => 'Někam jinam';

  @override
  String get frontDoorOpen => 'Otevřít';

  @override
  String get frontDoorProjectCreated => 'Vytvořen projekt';

  @override
  String get frontDoorPromptRequested => 'specifikace vyžádána';

  @override
  String frontDoorProposal(String owner) {
    return 'Uložit pod $owner?';
  }

  @override
  String get frontDoorSavedAsNote => 'Uloženo jako poznámka';

  @override
  String get frontDoorSaveNote => 'Uložit jako poznámku';

  @override
  String get frontDoorSaveNoteHint => 'Ponechá tvá slova tak, jak jsou';

  @override
  String get frontDoorSearchingJournal => 'Prohledávám tvůj deník…';

  @override
  String get frontDoorSources => 'Zdroje';

  @override
  String get frontDoorStartGoal => 'Založit cíl…';

  @override
  String get frontDoorStartGoalHint => 'Otevře průvodce cílem s tvými slovy';

  @override
  String get frontDoorSuggested => 'Doporučeno';

  @override
  String get frontDoorSummaryBased => 'ze souhrnů';

  @override
  String get frontDoorTaskCreated => 'Vytvořen úkol';

  @override
  String get frontDoorTryAgain => 'Zkusit znovu';

  @override
  String get frontDoorUndo => 'Zpět';

  @override
  String frontDoorUnfiled(String owner) {
    return 'Vyňato z: $owner. Uložit znovu?';
  }

  @override
  String frontDoorWalking(String owner) {
    return 'Ptá se: $owner…';
  }

  @override
  String frontDueSectionOverdueAndThrough(String date) {
    return 'Po splatnosti a splatné do $date';
  }

  @override
  String get frontDueSectionOverdueAndToday => 'Po splatnosti a dnes splatné';

  @override
  String frontDueSectionThrough(String date) {
    return 'Splatné do $date';
  }

  @override
  String get frontLoggedTimeExpand => 'Zvětšit graf';

  @override
  String get frontPreviewCoverDrawing => 'Kreslím obálku…';

  @override
  String get frontPreviewCoverFailed => 'Obálku se nepodařilo nakreslit';

  @override
  String get frontPreviewPromptFailed => 'Specifikaci se nepodařilo napsat';

  @override
  String get frontPreviewPromptToReview =>
      'Specifikace čeká na kontrolu v úkolu';

  @override
  String get frontPreviewPromptWriting => 'Píšu specifikaci…';

  @override
  String get frontPullRequestsLinesAdded => 'Přidané řádky';

  @override
  String get frontPullRequestsLinesDeleted => 'Smazané řádky';

  @override
  String get frontTaskActions => 'Akce úkolu';

  @override
  String get frontTaskChangeStatus => 'Změnit stav…';

  @override
  String get frontTaskCreatedSpoken =>
      'Hotovo, zlatíčko, ten úkol jsem vytvořila.';

  @override
  String get frontTaskMoveToProject => 'Přesunout do projektu…';

  @override
  String get frontTaskReschedule => 'Přeplánovat…';

  @override
  String get frontTaskSetupAsk => 'Tohle jsem slyšela. Chceš něco změnit?';

  @override
  String get frontTaskSetupAskPlain => 'Chceš něco nastavit, než ho vytvořím?';

  @override
  String get frontTaskSetupCover => 'Obálka';

  @override
  String get frontTaskSetupCoverGenerate => 'Vytvořit obálku';

  @override
  String get frontTaskSetupCreate => 'Vytvořit úkol';

  @override
  String get frontTaskSetupNoCover => 'Bez obálky';

  @override
  String get frontTaskSetupPickDate => 'Vybrat datum…';

  @override
  String get frontTaskSetupToday => 'Dnes';

  @override
  String get frontTaskSetupTomorrow => 'Zítra';

  @override
  String get geminiThinkingModeHighDescription =>
      'Nejhlubší uvažování; může zvýšit latenci a cenu.';

  @override
  String get geminiThinkingModeHighLabel => 'Vysoké';

  @override
  String get geminiThinkingModeLowDescription =>
      'Nízké uvažování pro rychlé každodenní prompty.';

  @override
  String get geminiThinkingModeLowLabel => 'Nízké';

  @override
  String get geminiThinkingModeMediumDescription =>
      'Vyvážené uvažování pro pečlivější odpovědi.';

  @override
  String get geminiThinkingModeMediumLabel => 'Střední';

  @override
  String get geminiThinkingModeMinimalDescription =>
      'Nejrychlejší nastavení; Gemini může u složitých promptů pořád krátce uvažovat.';

  @override
  String get geminiThinkingModeMinimalLabel => 'Minimální';

  @override
  String get generateCoverArt => 'Vytvořit obálku';

  @override
  String get generateCoverArtSubtitle => 'Vytvořit obrázek z hlasového popisu';

  @override
  String githubAlsoLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Propojeno i s $count dalšími úkoly',
      few: 'Propojeno i s $count dalšími úkoly',
      one: 'Propojeno i s jiným úkolem',
    );
    return '$_temp0';
  }

  @override
  String githubAlsoLinkedTo(String title) {
    return 'Propojeno i s „$title“';
  }

  @override
  String get githubChangeOwed =>
      'Uloženo v tomto zařízení. Na tvá další zařízení se zatím nepodařilo odeslat; Lotti to zkusí znovu při příštím spuštění.';

  @override
  String get githubCheckOtherDevices => 'Zkontrolovat má další zařízení';

  @override
  String githubChecksFailing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kontrol selhalo',
      few: '$count kontroly selhaly',
      one: '1 kontrola selhala',
    );
    return '$_temp0';
  }

  @override
  String get githubChecksHidden =>
      'CI může být neúplné: token nemůže číst kontroly';

  @override
  String get githubChecksPassing => 'Kontroly prošly';

  @override
  String githubChecksProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'Dokončeno $completed z $total kontrol',
      few: 'Dokončeno $completed z $total kontrol',
      one: 'Dokončeno $completed z 1 kontroly',
    );
    return '$_temp0';
  }

  @override
  String get githubConnectButton => 'Připojit';

  @override
  String githubConnectedAs(String login) {
    return 'Připojeno jako @$login';
  }

  @override
  String githubConnectedToast(String login) {
    return 'Připojeno ke GitHubu jako @$login';
  }

  @override
  String get githubConnectSaveFailed =>
      'GitHub ho přijal, ale do klíčenky zařízení se ho nepodařilo uložit. Zkus to znovu.';

  @override
  String get githubConnectSaveFailedTitle => 'Token nebyl uložen';

  @override
  String get githubCreateTokenButton => 'Vytvořit token na GitHubu';

  @override
  String get githubCreateTokenOpenFailed =>
      'Vytvoř token na github.com v Settings → Developer settings → Personal access tokens.';

  @override
  String get githubCreateTokenOpenFailedTitle => 'Prohlížeč se neotevřel';

  @override
  String get githubDescriptionHeading => 'Popis';

  @override
  String get githubDisconnectButton => 'Odpojit';

  @override
  String get githubDisconnectedToast => 'Odpojeno od GitHubu';

  @override
  String get githubDisconnectFailed =>
      'Toto zařízení nedokázalo token odebrat. Zkus to znovu.';

  @override
  String get githubDisconnectFailedTitle => 'Token nebyl odebrán';

  @override
  String get githubFailureForbidden =>
      'Token nemá oprávnění tohle číst. Zkontroluj jeho oprávnění.';

  @override
  String get githubFailureInvalidResponse =>
      'GitHub poslal odpověď, kterou Lotti nedokázal přečíst.';

  @override
  String get githubFailureNotFound =>
      'Nenalezeno, nebo tvůj token tento repozitář nevidí.';

  @override
  String get githubFailureNoToken =>
      'Nejdřív přidej svůj token GitHubu v Nastavení → Pokročilá nastavení → GitHub.';

  @override
  String get githubFailureOffline =>
      'GitHub není dostupný. Zkontroluj připojení.';

  @override
  String githubFailureRateLimited(String time) {
    return 'Byl dosažen limit požadavků GitHubu. Lotti se znovu zeptá po $time.';
  }

  @override
  String get githubFailureRateLimitedLater =>
      'Byl dosažen limit požadavků GitHubu. Zkus to později.';

  @override
  String get githubFailureServer => 'GitHub měl problém. Zkus to později.';

  @override
  String get githubFailureUnauthorized =>
      'GitHub token odmítl. Možná vypršel nebo byl zrušen.';

  @override
  String get githubImageActions => 'Akce s obrázkem';

  @override
  String get githubImageAdded => 'Obrázek přidán k úkolu';

  @override
  String get githubImageAddFailed => 'Obrázek se nepodařilo přidat k úkolu.';

  @override
  String get githubImageAddToTask => 'Přidat k úkolu';

  @override
  String githubImageLoading(String host) {
    return 'Načítání obrázku z $host';
  }

  @override
  String githubImageUnavailable(String host) {
    return 'Obrázek z $host se nepodařilo načíst';
  }

  @override
  String get githubImageViewFullSize => 'Zobrazit v plné velikosti';

  @override
  String get githubLinkAlreadyLinked =>
      'Tento pull request už je s tímto úkolem propojený.';

  @override
  String get githubLinkButton => 'Propojit';

  @override
  String githubLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tento pull request už je propojený s $count dalšími úkoly. Propojit ho i s tímto úkolem?',
      few:
          'Tento pull request už je propojený s $count dalšími úkoly. Propojit ho i s tímto úkolem?',
      one: 'Tento pull request už je propojený s jiným úkolem. Propojit ho i s tímto úkolem?',
    );
    return '$_temp0';
  }

  @override
  String githubLinkedElsewhereNamed(String title) {
    return 'Tento pull request už je propojený s „$title“. Propojit ho i s tímto úkolem?';
  }

  @override
  String get githubLinkElsewhereDecline => 'Nepropojovat';

  @override
  String get githubLinkHereToo => 'Propojit i sem';

  @override
  String get githubLinkNotAPullRequest => 'To není pull request.';

  @override
  String get githubLinkNotGitHub => 'To není odkaz na github.com.';

  @override
  String get githubLinkNotStored =>
      'Propojení se nepodařilo uložit. Zkus to znovu.';

  @override
  String get githubLinkPullRequestTitle => 'Propojit pull request';

  @override
  String get githubLinkUrlHint => 'https://github.com/vlastnik/repo/pull/123';

  @override
  String get githubLinkUrlLabel => 'URL nebo vlastnik/repo#123';

  @override
  String get githubMergeBehind => 'Za základní větví';

  @override
  String get githubMergeBlocked => 'Blokováno pravidly větve';

  @override
  String get githubMergeConflicts => 'Konflikty při slučování';

  @override
  String get githubNoDescription => 'Tento pull request nemá popis.';

  @override
  String get githubNoSummaryYet => 'Zatím bez shrnutí.';

  @override
  String get githubNoTokenFromOtherDevices =>
      'Z tvých dalších zařízení zatím žádný token nedorazil. Na zařízení, které ho má, použij „Poslat na má další zařízení“.';

  @override
  String get githubNotRefreshed => 'Aktualizace se nezdařila';

  @override
  String get githubNotRefreshedYet => 'Zatím neaktualizováno';

  @override
  String get githubOpenOnGitHub => 'Otevřít na GitHubu';

  @override
  String githubPickerEmpty(String repository) {
    return 'V $repository už nezbývá žádný otevřený pull request k propojení.';
  }

  @override
  String get githubPickerLinking => 'Propojuje se pull request';

  @override
  String get githubPickerLoading => 'Načítají se otevřené pull requesty';

  @override
  String get githubPickerNoRepository =>
      'Přiřaď kategorii tohoto úkolu repozitář GitHubu a vybírej z jeho otevřených pull requestů.';

  @override
  String githubPickerOpenIn(String repository) {
    return 'Nebo vyber jeden z $repository';
  }

  @override
  String get githubPullRequestActions => 'Akce pull requestu';

  @override
  String githubPullRequestSize(int additions, int deletions) {
    return 'Přidáno řádků: $additions, odebráno: $deletions';
  }

  @override
  String get githubPullRequestsTitle => 'Pull requesty';

  @override
  String get githubRefreshingPullRequest => 'Pull request se aktualizuje';

  @override
  String get githubRefreshPullRequest => 'Aktualizovat pull request';

  @override
  String get githubRepositoryHelper =>
      'vlastnik/repo, nebo odkaz repozitáře na github.com';

  @override
  String get githubRepositoryHint => 'vlastnik/repo';

  @override
  String get githubRepositoryInvalid =>
      'Není to repozitář GitHubu. Napiš vlastnik/repo.';

  @override
  String get githubRepositoryLabel => 'Repozitář';

  @override
  String get githubRepositorySectionDescription =>
      'Repozitář, ve kterém pracují úkoly této kategorie. Když k některému z nich propojuješ pull request, můžeš vybírat z otevřených pull requestů tohoto repozitáře.';

  @override
  String get githubRepositorySectionTitle => 'GitHub';

  @override
  String get githubReviewApproved => 'Schváleno';

  @override
  String get githubReviewChangesRequested => 'Vyžádány změny';

  @override
  String get githubReviewPending => 'Vyžádána revize';

  @override
  String get githubSendFailed =>
      'Nepodařilo se ho poslat na tvá další zařízení. Zkus to znovu.';

  @override
  String get githubSendToOtherDevices => 'Poslat na má další zařízení';

  @override
  String get githubSentToOtherDevices =>
      'Odesláno. Tvá další zařízení si ho převezmou při příští synchronizaci.';

  @override
  String get githubStatusClosed => 'Uzavřený';

  @override
  String get githubStatusDraft => 'Koncept';

  @override
  String get githubStatusMerged => 'Sloučený';

  @override
  String get githubStatusOpen => 'Otevřený';

  @override
  String get githubSummarize => 'Shrnout';

  @override
  String get githubSummarizeAgain => 'Shrnout znovu';

  @override
  String get githubSummarizing => 'Píšu shrnutí';

  @override
  String get githubSummaryAutomaticOff =>
      'Automatická shrnutí jsou pro kategorii tohoto úkolu vypnutá. Klepni na Shrnout a napiš ho.';

  @override
  String get githubSummaryBusy => 'Shrnutí se už píše.';

  @override
  String get githubSummaryFailed =>
      'Shrnutí se nepodařilo napsat. Zkus to znovu.';

  @override
  String get githubSummaryHeading => 'Ve zkratce';

  @override
  String get githubSummaryNoModel =>
      'Agent tohoto úkolu nemá nastavený model, takže shrnutí nemá kdo napsat.';

  @override
  String get githubSummaryOnNextRefresh =>
      'Shrnutí se napíše při příští aktualizaci tohoto pull requestu, nebo ho shrň hned teď.';

  @override
  String get githubTokenChecksCaveat =>
      'CI kontroly soukromých repozitářů můžou být neúplné: GitHub těmto tokenům nedává přístup ke check runs.';

  @override
  String get githubTokenHide => 'Skrýt token';

  @override
  String get githubTokenIntro =>
      'Lotti čte pull requesty, které propojíš s úkoly, pomocí tokenu jen pro čtení z tvého účtu GitHub. Vytvoř ho na GitHubu – oprávnění jsou už vyplněná –, vyber své repozitáře a token sem vlož.';

  @override
  String get githubTokenLabel => 'Osobní přístupový token';

  @override
  String get githubTokenPrivacy =>
      'Token se synchronizuje na tvá další zařízení s koncovým šifrováním. Lotti ho používá jen pro požadavky na api.github.com.';

  @override
  String get githubTokenShow => 'Zobrazit token';

  @override
  String get githubTrackPullRequests => 'Sledování pull requestů';

  @override
  String get githubTrackPullRequestsHint =>
      'Přidá sekci pro pull requesty, které tento úkol realizují.';

  @override
  String get githubUnlinkPullRequest => 'Odpojit pull request';

  @override
  String get goalAddMenuTitle => 'Přidat k tomuto cíli';

  @override
  String get goalAddWriteCheckIn => 'Napsat hlášení';

  @override
  String get goalAssessmentHistoryTitle => 'Denní úvahy';

  @override
  String get goalAssessmentImproving => 'Zlepšuje se';

  @override
  String get goalAssessmentMeasuredReadOnly =>
      'Měřeno Lotti – tuto část nelze upravovat.';

  @override
  String get goalAssessmentMeasuredTitle => 'Co Lotti změřila';

  @override
  String get goalAssessmentMet => 'Splněno';

  @override
  String get goalAssessmentMissed => 'Nesplněno';

  @override
  String get goalAssessmentMixed => 'Smíšené';

  @override
  String get goalAssessmentNote => 'Poznámka (volitelné)';

  @override
  String get goalAssessmentPerDimension =>
      'Ohodnoť jednotlivé dimenze (volitelné)';

  @override
  String get goalAssessmentRecorded => 'Zaznamenáno';

  @override
  String goalAssessmentRecordFor(String dayName) {
    return 'Záznam pro $dayName';
  }

  @override
  String get goalAssessmentReflectToday => 'Zamysli se nad dneškem';

  @override
  String goalAssessmentSpecVersion(int version) {
    return 'Cíl v$version byl použit';
  }

  @override
  String goalAssessmentSuggestedProvenance(String agentName) {
    return '$agentName navrhl, ty jsi přijal(a)';
  }

  @override
  String get goalAssessmentSuggestedProvenanceGeneric =>
      'Agent cíle navrhl, ty jsi přijal(a)';

  @override
  String get goalAssessmentSuggestionHint =>
      'Návrh podle naměřených dat — pokud nesouhlasíš, změň ho.';

  @override
  String get goalAssessmentUserProvenance => 'Hodnoceno tebou';

  @override
  String get goalAssessmentVerdictTitle => 'Jak den dopadl?';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent % cíle';
  }

  @override
  String goalBannerHiddenFromBar(String countdown) {
    return 'Skryto z lišty bannerů · zpět za $countdown';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Banner cíle $goalTitle';
  }

  @override
  String goalBufferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní rezervy',
      few: '$count dny rezervy',
      one: '1 den rezervy',
      zero: 'Rezerva dnes končí',
    );
    return '$_temp0';
  }

  @override
  String get goalCharterAdd => 'Napsat o tomto cíli';

  @override
  String get goalCharterHint =>
      'K čemu tento cíl je, na čem ti záleží a jak s tebou má tvůj kouč pracovat? Například: polož mi každé ráno jednu otázku k zamyšlení.';

  @override
  String get goalCharterOverBudget =>
      'Tvůj kouč dokáže přečíst jen první část. Zkrať nebo spoj záznamy, aby se přečetlo všechno.';

  @override
  String get goalCharterRecord => 'Mluvit o tomto cíli';

  @override
  String get goalCharterRecordingKept =>
      'K tomuto cíli se to nepodařilo přidat. Nahrávka je uložená v zápisníku.';

  @override
  String get goalCharterSaveFailed => 'Neuložilo se to. Zkus to znovu.';

  @override
  String get goalCharterTitle => 'O tomto cíli';

  @override
  String get goalChartSevenDayAverage => '7denní průměr';

  @override
  String get goalChartStepsDaily => 'Kroky';

  @override
  String get goalChartStepsPerDay => 'Kroky za den';

  @override
  String goalChatEmpty(String agentName) {
    return 'Začni konverzaci s agentem $agentName.';
  }

  @override
  String get goalChatFailed => 'To se neodeslalo.';

  @override
  String get goalChatHistoryError => 'Tuto konverzaci teď nelze načíst.';

  @override
  String goalChatMessageFooter(Object author, Object time) {
    return '$author · $time';
  }

  @override
  String goalChatMessageSemantics(String author, String time, String message) {
    return '$author, $time: $message';
  }

  @override
  String get goalChatPageTitle => 'Konverzace';

  @override
  String goalChatPlaceholder(String agentName) {
    return 'Promluv si s agentem $agentName…';
  }

  @override
  String goalChatResponding(String agentName) {
    return '$agentName odpovídá…';
  }

  @override
  String goalChatTalkTo(String agentName) {
    return 'Promluvit si s agentem $agentName';
  }

  @override
  String get goalChatTalkToAgent => 'Mluvit s agentem';

  @override
  String get goalChatTalkToCoach => 'Mluvit s koučem';

  @override
  String get goalChatYou => 'Ty';

  @override
  String get goalCheckInAddTime => 'Přidat čas';

  @override
  String get goalCheckInAddVoiceNote => 'Přidat hlasovou poznámku';

  @override
  String get goalCheckInClose => 'Zavřít';

  @override
  String get goalCheckInDayAction => 'Přesunout nahrávku';

  @override
  String get goalCheckInDayChange => 'Změnit den, o kterém toto hlášení je';

  @override
  String get goalCheckInDayRecorded => 'Den nahrávky';

  @override
  String get goalCheckInDayTitle => 'Který den?';

  @override
  String goalCheckInDimensionsRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ohodnoceno $count dimenzí',
      few: 'Ohodnoceny $count dimenze',
      one: 'Ohodnocena 1 dimenze',
    );
    return '$_temp0';
  }

  @override
  String get goalCheckInDiscardDraft => 'Zahodit koncept';

  @override
  String get goalCheckInDraftLocal =>
      'Po zavření zůstane koncept na tomto zařízení.';

  @override
  String get goalCheckInDraftRestored => 'Koncept obnoven';

  @override
  String get goalCheckInHideTimer => 'Skrýt časomíru';

  @override
  String get goalCheckInKindNote => 'Poznámka';

  @override
  String get goalCheckInKindReflection => 'Denní ohlédnutí';

  @override
  String get goalCheckInKindVoice => 'Hlasové hlášení';

  @override
  String goalCheckInMinutes(int count) {
    return '$count min';
  }

  @override
  String get goalCheckInNoteKeptSeparate =>
      'Uchováno odděleně od napsané poznámky';

  @override
  String goalCheckInRecordedOn(String date, String time) {
    return 'Nahráno $date, $time';
  }

  @override
  String get goalCheckInRecorderBusyBody =>
      'Zastav ji tady a uloží se tam, kde začala. Pak můžeš mluvit.';

  @override
  String get goalCheckInSave => 'Uložit hlášení';

  @override
  String get goalCheckInsEmptyInvitation =>
      'Řekni svému kouči, co se skutečně děje — třicet sekund, vlastními slovy, kdykoli to stojí za řeč.';

  @override
  String get goalCheckInSessionEdit => 'Upravit čas';

  @override
  String get goalCheckInSessionPause => 'Pozastavit';

  @override
  String goalCheckInSessionPaused(String elapsed) {
    return 'Pozastaveno · $elapsed';
  }

  @override
  String get goalCheckInSessionResume => 'Pokračovat';

  @override
  String goalCheckInSessionRunning(String elapsed) {
    return 'Přemýšlíš · $elapsed';
  }

  @override
  String get goalCheckInShowTimer => 'Zobrazit časomíru';

  @override
  String get goalCheckInsLoadFailed => 'Tvoje hlášení se nenačetla.';

  @override
  String get goalCheckInsSeeAll => 'Zobrazit všechna hlášení';

  @override
  String get goalCheckInsTitle => 'Hlášení';

  @override
  String goalCheckInsTitleWithCount(int count) {
    return 'Hlášení · $count';
  }

  @override
  String get goalCheckInStopRunning => 'Zastavit tu nahrávku';

  @override
  String get goalCheckInTimeQuickPickHint =>
      'Jak dlouho ti tohle hlášení trvalo?';

  @override
  String goalCheckInTimeSemanticsLabel(String label) {
    return 'Strávený čas: $label';
  }

  @override
  String get goalCheckInTimeSpentTitle => 'Strávený čas';

  @override
  String goalCheckInTimeSpentValue(String label) {
    return 'Strávený čas · $label';
  }

  @override
  String get goalCheckInTranscriptionOff =>
      'Automatické aktualizace jsou pro tento cíl vypnuté, takže tvoje ohlášení nebylo přepsáno. Klepni na Zkusit znovu a přepiš ho hned.';

  @override
  String get goalCheckInUnderAMinute => '< 1 min';

  @override
  String get goalCheckInWritePlaceholder => 'Co se děje?';

  @override
  String goalCoachBehind(String title, int done, int target) {
    return '$title je pozadu: $done z $target.';
  }

  @override
  String goalCoachNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cílů tě dnes potřebuje.',
      few: '$count cíle tě dnes potřebují.',
      one: 'Jeden cíl tě dnes potřebuje.',
    );
    return '$_temp0';
  }

  @override
  String get goalCoachNothingToday => 'Dnes tě nic nepotřebuje.';

  @override
  String get goalCoachPlayAloud => 'Přehrát nahlas';

  @override
  String get goalCoachTitle => 'Tvůj kouč';

  @override
  String get goalCoachTodayDone => 'Dnešek je hotový.';

  @override
  String get goalCoarseHealthBehind => 'Pozadu';

  @override
  String get goalCoarseHealthNotEnoughData => 'Málo dat';

  @override
  String get goalCompositeLastSevenDays => 'Posledních 7 dní';

  @override
  String goalCompositeProgressSummary(
    int metCount,
    int dimensionCount,
    int requiredCount,
  ) {
    return 'Včera: $metCount z $dimensionCount dimenzí · potřeba: $requiredCount.';
  }

  @override
  String get goalCompositeProgressTitle => 'Celý cíl';

  @override
  String get goalCreateFailed => 'Cíl se nepodařilo uložit — zkus to znovu.';

  @override
  String get goalCreateHabitCountLabel =>
      'Kolikrát za 7 dní (u každého návyku)';

  @override
  String get goalCreateHabitCountRange => 'Počet musí být mezi 1 a 7.';

  @override
  String get goalCreateHabitsLabel => 'Sledované návyky';

  @override
  String get goalCreateHabitsLoadFailed =>
      'Návyky se teď nepodařilo načíst — zkus to za chvíli znovu.';

  @override
  String get goalCreateNameLabel => 'Název';

  @override
  String get goalCreateSaveButton => 'Vytvořit cíl';

  @override
  String get goalCreateStatementLabel => 'Znění cíle';

  @override
  String get goalCreateStepsTargetLabel => 'Průměr kroků za den';

  @override
  String get goalCreateTypeHabits => 'Rutina návyků';

  @override
  String get goalCreateTypeSteps => 'Denní kroky (klouzavý týden)';

  @override
  String get goalCreateValidationMissing =>
      'Pojmenuj cíl a zadej alespoň jedno kritérium.';

  @override
  String goalDayCheckInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hlášení',
      one: '1 hlášení',
    );
    return '$_temp0';
  }

  @override
  String goalDaysActionsSummary(int met, int total) {
    return 'Včera: hotovo $met z $total.';
  }

  @override
  String goalDaysToRecover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'K návratu na správnou cestu je potřeba $count úspěšných dní',
      few: 'K návratu na správnou cestu jsou potřeba $count úspěšné dny',
      one: 'K návratu na správnou cestu je potřeba 1 úspěšný den',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteConfirmButton => 'Smazat cíl';

  @override
  String get goalDeleteDialogContent =>
      'Tím se cíl i jeho kouč odstraní ze tvého seznamu na všech zařízeních. Tuto akci nelze vrátit zpět.';

  @override
  String get goalDeleteDialogTitle => 'Smazat tento cíl?';

  @override
  String get goalDeleteMenuItem => 'Smazat cíl';

  @override
  String goalDetailAlsoInGoal(String goals) {
    return 'Také v $goals';
  }

  @override
  String get goalDetailCompletionRateTitle => 'Míra plnění cíle';

  @override
  String get goalDetailGoalDaysTitle => 'Dny cíle';

  @override
  String get goalDetailHealthUnavailable =>
      'Zdraví tohoto cíle se teď nepodařilo načíst.';

  @override
  String get goalDetailNoReport =>
      'Zatím žádná zpráva. Tvůj kouč ji napíše po první podstatné změně.';

  @override
  String get goalDetailNotFound => 'Tento cíl už neexistuje.';

  @override
  String goalDetailReadAsOf(String ago) {
    return 'aktualizováno $ago';
  }

  @override
  String get goalDetailSayingTitle => 'Co říká tvůj agent';

  @override
  String get goalDetailSignalsTitle => 'Měřeno';

  @override
  String get goalDetailStatementLabel => 'Tvůj cíl';

  @override
  String get goalDetailThisWeekTitle => 'Tento týden';

  @override
  String get goalDetailTimelineTitle => 'Interakce';

  @override
  String get goalDetailUpdateFailed => 'Poslední aktualizace se nezdařila';

  @override
  String goalDetailUpdateFailedWithReason(String reason) {
    return 'Poslední aktualizace se nezdařila — $reason';
  }

  @override
  String get goalDetailWatchingSignals =>
      'Tvůj kouč vidí jen to, co je uvedeno zde.';

  @override
  String get goalDetailWatchingTitle => 'Sleduje';

  @override
  String get goalDimensionCategoryTimeSource => 'Čas sledované kategorie';

  @override
  String get goalDimensionCheckInTimeSource => 'Čas strávený hlášeními';

  @override
  String goalDimensionHabitReading(int currentCount, int targetCount) {
    return '$currentCount z $targetCount tohoto okna';
  }

  @override
  String goalDimensionHabitReadingOverTarget(
    int currentCount,
    int targetCount,
  ) {
    return '$currentCount tohoto okna · cíl $targetCount';
  }

  @override
  String goalDimensionHabitReadingOverTargetWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount · cíl $targetCount · $window';
  }

  @override
  String goalDimensionHabitReadingWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount z $targetCount · $window';
  }

  @override
  String get goalDimensionHabitSource => 'Dokončení návyků';

  @override
  String get goalDimensionHealthSource => 'Zdravotní údaje';

  @override
  String get goalDimensionLabelTimeSource => 'Čas sledovaný podle štítku';

  @override
  String get goalDimensionMeasurableSource => 'Tvoje měřitelná veličina';

  @override
  String goalDimensionMetricReading(String currentValue, String targetValue) {
    return '$currentValue z $targetValue';
  }

  @override
  String goalDimensionMetricReadingWithUnit(
    String currentValue,
    String targetValue,
    String unitName,
  ) {
    return '$currentValue z $targetValue $unitName';
  }

  @override
  String get goalDimensionNeedsAttentionStatus => 'Vyžaduje pozornost';

  @override
  String get goalDimensionNoDataNote =>
      'K posouzení této dimenze zatím není dostatek údajů.';

  @override
  String get goalDimensionOnTargetTodayStatus => 'Cíl dnes splněn';

  @override
  String get goalDimensionOnTrackStatus => 'Na cestě';

  @override
  String get goalDimensionRecordedByAgent =>
      'Řekl(a) jsi to ty a po tvém schválení to bylo zaznamenáno.';

  @override
  String goalDimensionRecordedByAgentDetails(
    String agentName,
    String recordedAt,
  ) {
    return 'Řekl(a) jsi to ty, zaznamenal(a) $agentName, $recordedAt';
  }

  @override
  String goalDimensionRollingAverageRow(String name) {
    return '$name · 7denní průměr';
  }

  @override
  String goalDominantIssueBadge(Object dimensionName) {
    return '$dimensionName vyžaduje pozornost';
  }

  @override
  String get goalEarlierDayAction => 'Dřívější den';

  @override
  String goalEarlierDayMarked(String day) {
    return 'Označeno jako hotové pro $day';
  }

  @override
  String get goalEarlierDaysTitle => 'Označit dřívější den jako hotový';

  @override
  String get goalFormAddDimension => 'Přidat rozměr';

  @override
  String get goalFormAddSignal => 'Přidat, co sledovat';

  @override
  String get goalFormBloodPressureSource =>
      'Systolický a diastolický · mmHg · 7denní průměr';

  @override
  String get goalFormBriefingLanguageAutomatic => 'Automaticky';

  @override
  String goalFormBriefingLanguageAutomaticNamed(String language) {
    return 'Automaticky · $language';
  }

  @override
  String get goalFormBriefingLanguageHelper =>
      'Jazyk, ve kterém ti píšu přehledy. Automaticky se řídí tvým deníkem.';

  @override
  String get goalFormBriefingLanguageLabel => 'Jazyk přehledů';

  @override
  String goalFormBriefingLanguageSuggestion(String language) {
    return 'Tvůj deník je teď v jazyce $language.';
  }

  @override
  String goalFormBriefingLanguageUse(String language) {
    return 'Použít $language';
  }

  @override
  String goalFormCalendarWeekNote(String habits) {
    return 'Počítá se od pondělí do neděle: $habits.';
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
        '1': 'hodinu',
        '2': 'hodiny',
        '3': 'hodiny',
        '4': 'hodiny',
        'other': 'hodin',
      },
    );
    return '$categoryName: $direction $target $_temp0 za klouzavých 7 dní';
  }

  @override
  String get goalFormCategoryTimeSource =>
      'Zaznamenaný čas · hodiny za klouzavých 7 dní';

  @override
  String get goalFormCategoryTimeTarget => 'Hodiny za klouzavých 7 dní';

  @override
  String get goalFormCheckInMinutesPerDay => 'Minut denně';

  @override
  String get goalFormCheckInMinutesPerWeek => 'Minut týdně';

  @override
  String get goalFormCheckInsAreSubstanceSubtitle =>
      'Nejen na to, jestli máš hlášení hotové.';

  @override
  String get goalFormCheckInsAreSubstanceTitle => 'Odpovím na to, co mi řekneš';

  @override
  String goalFormCheckInTimeCadence(num minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min hlášení denně';
  }

  @override
  String get goalFormCheckInTimeSignal =>
      'minuty strávené hlášeními k tomuto cíli';

  @override
  String get goalFormCheckInTimeTitle => 'Čas na hlášení';

  @override
  String get goalFormChooseHabit => 'Vyber existující návyk';

  @override
  String get goalFormCompositeAll => 'Všechny rozměry';

  @override
  String get goalFormCompositeAllHint =>
      'Nejpřísnější – musí být splněna každá dimenze.';

  @override
  String get goalFormCompositeAny => 'Jakýkoli rozměr';

  @override
  String get goalFormCompositeAnyHint =>
      'Nejvolnější — stačí jedna splněná dimenze.';

  @override
  String goalFormCompositeAtLeast(int requiredCount, int dimensionCount) {
    return 'Alespoň $requiredCount z $dimensionCount';
  }

  @override
  String get goalFormCompositeAtLeastHint =>
      'Vyber, kolik rozměrů musí být splněno.';

  @override
  String get goalFormCompositeRule => 'Jak se tento cíl spojuje';

  @override
  String get goalFormConfirmTitle => 'Seznam se se svým koučem';

  @override
  String get goalFormContinue => 'Pokračovat';

  @override
  String get goalFormCostHonesty =>
      'Používá tvého nastaveného poskytovatele AI. Kolik to stálo, uvidíš kdykoli na stránce tohoto cíle.';

  @override
  String get goalFormDecreaseTarget => 'Snížit týdenní cíl';

  @override
  String get goalFormDefaultPersonaName => 'Juno';

  @override
  String get goalFormDiastolicTarget => 'Diastolický (mmHg)';

  @override
  String get goalFormDirectionAtLeast => 'Alespoň';

  @override
  String get goalFormDirectionAtMost => 'Nejvýše';

  @override
  String get goalFormDiscardChangesMessage =>
      'Zahodit tvoje změny tohoto cíle? Uložená verze zůstane, jak je.';

  @override
  String get goalFormEditTitle => 'Upravit cíl';

  @override
  String goalFormEditVersion(int version) {
    return 'Tím vznikne verze $version. Historie zůstane zachovaná.';
  }

  @override
  String get goalFormExampleGym => 'dvakrát týdně do posilovny';

  @override
  String get goalFormExampleHealth => 'udržet krevní tlak pod kontrolou';

  @override
  String get goalFormExampleRead => 'číst před spaním';

  @override
  String get goalFormExampleWalk => 'víc chodit';

  @override
  String get goalFormFooter =>
      'Cíl můžeš kdykoli přejmenovat, upravit, pozastavit nebo smazat.';

  @override
  String get goalFormGenericIntentionWords =>
      'konzistentní,pravidelně,denně,den,dny,dní,každý,každá,cíl,návyk,zvyk,měsíc,měsíčně,měsíce,pravidelný,rutina,čas,krát,týden,týdně,týdny,rok,ročně,roky,let,každé,denní,týdenní,měsíční,roční,dnů,týdnů,měsíců';

  @override
  String get goalFormGoalNameLabel => 'Název cíle';

  @override
  String get goalFormGoalSectionTitle => 'Tvůj cíl';

  @override
  String goalFormHabitCadence(String habit, int count) {
    return '$habit ($count z posledních 7 dní)';
  }

  @override
  String get goalFormHabitSignal => 'počítá se, když návyk odškrtneš';

  @override
  String get goalFormHealthBloodPressureDiastolic => 'Diastolický krevní tlak';

  @override
  String get goalFormHealthBloodPressureSystolic => 'Systolický krevní tlak';

  @override
  String goalFormHealthCadence(
    String healthName,
    String direction,
    String target,
    String unitName,
  ) {
    return '$healthName: 7denní průměr $direction $target $unitName';
  }

  @override
  String get goalFormHealthData => 'Zdravotní data';

  @override
  String get goalFormHealthReadingsSignal => 'používá tvoje naměřené hodnoty';

  @override
  String goalFormHealthSource(String unitName) {
    return 'Zdravotní data · $unitName · 7denní průměr';
  }

  @override
  String goalFormHealthTarget(String unitName) {
    return 'Cíl ($unitName)';
  }

  @override
  String get goalFormHealthWeight => 'Hmotnost';

  @override
  String get goalFormIncreaseTarget => 'Zvýšit týdenní cíl';

  @override
  String get goalFormIntentionHelper =>
      'Řekni to po svém — takhle o tom bude tvůj kouč mluvit.';

  @override
  String get goalFormIntentionHint =>
      'Dvakrát týdně jít do posilovny a držet se ranního cvičení.';

  @override
  String get goalFormIntentionPrompt => 'K čemu chceš směřovat?';

  @override
  String goalFormLabelTimeCadence(
    String labelName,
    String direction,
    String target,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      target,
      {
        '1': 'hodinu',
        '2': 'hodiny',
        '3': 'hodiny',
        '4': 'hodiny',
        'other': 'hodin',
      },
    );
    return '$labelName: $direction $target $_temp0 denně';
  }

  @override
  String get goalFormLabelTimeSource =>
      'Zaznamenaný čas s tímto štítkem · hodiny denně';

  @override
  String get goalFormLabelTimeTarget => 'Hodiny denně';

  @override
  String get goalFormMappingIntro =>
      'Vyber, co se má počítat, a zadej hodnoty, které odpovídají tvému cíli.';

  @override
  String get goalFormMappingTitle => 'Tohle můžu sledovat';

  @override
  String goalFormMeasurableCadence(String measurableName, String target) {
    return '$measurableName: $target za válcovaný týden';
  }

  @override
  String goalFormMeasurableSource(String unitName) {
    return 'Tvoje měřitelná veličina · $unitName';
  }

  @override
  String get goalFormMeasurementVerbs =>
      'měřit,měří,měření,zaznamenat,zaznamenává,záznam,zapisovat,zapisuje,zápis,sledovat,sleduje,sledování,kontrolovat,kontroluje,kontrola,evidovat,eviduje,evidence';

  @override
  String get goalFormNoHabits =>
      'Zatím nejsou k dispozici žádné aktivní návyky.';

  @override
  String get goalFormOpenHabits => 'Nejdřív vytvořit návyk';

  @override
  String get goalFormPersonaLabel => 'Jméno kouče';

  @override
  String get goalFormPreservedCriteriaSummary =>
      'To, co se sleduje, i plán zůstanou přesně zachované.';

  @override
  String goalFormProgress(int step, int total) {
    return 'Krok $step z $total';
  }

  @override
  String get goalFormRefusalBody =>
      'Přidej, co sledovat: návyk, měření nebo čas strávený zápisy.';

  @override
  String get goalFormRefusalTitle => 'Jak chceš sledovat pokrok?';

  @override
  String goalFormRestatement(String signals) {
    return 'Budu sledovat $signals.';
  }

  @override
  String get goalFormRollingNote =>
      'Týdenní cíle zahrnují dnešek a předchozích 6 dní.';

  @override
  String get goalFormRollingNoteOthers =>
      'Ostatní týdenní cíle zahrnují dnešek a předchozích 6 dní.';

  @override
  String get goalFormSaveChanges => 'Uložit novou verzi';

  @override
  String get goalFormStatementInWordsLabel => 'Tvými slovy';

  @override
  String get goalFormStatementLabel => 'Tvůj cíl, tvými slovy';

  @override
  String goalFormStepsCadence(String target) {
    return 'průměrně $target kroků denně za 7 dní';
  }

  @override
  String get goalFormStepsDailyTarget => 'Denní cíl';

  @override
  String get goalFormStepsSignal => 'automatický počet kroků';

  @override
  String get goalFormSuggestedSignals => 'Navrhované';

  @override
  String get goalFormSystolicTarget => 'Systolický (mmHg)';

  @override
  String get goalFormUnsupportedCriteria =>
      'Tento cíl používá mapování, které editor nedokáže bezpečně změnit. Stále můžeš přejmenovat cíl, záměr a kouče.';

  @override
  String get goalFormValidationIdentity => 'Pojmenuj cíl i jeho agenta.';

  @override
  String get goalFormValidationIntention =>
      'Nejdřív popiš, k čemu chceš směřovat.';

  @override
  String get goalFormValidationMapping =>
      'Vyber alespoň jednu věc, kterou tvůj kouč opravdu uvidí.';

  @override
  String get goalFormValidationPersona => 'Dej svému kouči jméno.';

  @override
  String get goalFormValidationTarget =>
      'Pro pokračování nastav cílovou hodnotu.';

  @override
  String get goalFormValidationTitle => 'Pojmenuj svůj cíl.';

  @override
  String goalFormWeeklyTarget(int count) {
    return '$count×/týden';
  }

  @override
  String get goalFormYourMeasurables => 'Tvoje měřitelné veličiny';

  @override
  String get goalHabitAdd => 'Přidat návyk';

  @override
  String get goalHabitCheckOffAction => 'Hotovo';

  @override
  String goalHabitCheckOffSuggestion(String dimension) {
    return '$dimension dnes zaznamenáno — odškrtnout tento návyk?';
  }

  @override
  String get goalHabitChecksOff => 'Odškrtne se podle';

  @override
  String get goalHabitDays => 'Už splněné dny';

  @override
  String goalHabitDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnů už splněno',
      few: '$count dny už splněny',
      one: '1 den už splněn',
    );
    return '$_temp0';
  }

  @override
  String get goalHabitDaysEarlier => 'Zobrazit dřívější dny';

  @override
  String get goalHabitDaysHelp =>
      'Klepnutím den přidáš nebo odebereš. Dny, které už máš zaznamenané, zůstanou beze změny.';

  @override
  String goalHabitDaysSaid(String words) {
    return 'Odvozeno z „$words“. Zkontroluj to prosím.';
  }

  @override
  String goalHabitDoneProposalSummary(String title, String day) {
    return 'Označit jako hotové: $title, $day';
  }

  @override
  String get goalHabitEveryDay => 'Každý den';

  @override
  String get goalHabitExisting => 'Už ho máš v návycích';

  @override
  String get goalHabitMakeNew => 'Vytvořit nový návyk';

  @override
  String goalHabitMatchDone(int count) {
    return 'Splněno $count z posledních 28 dnů';
  }

  @override
  String goalHabitMayBe(String name) {
    return 'Možná už ho máš: $name';
  }

  @override
  String get goalHabitMayExist => 'Možná už ho máš';

  @override
  String get goalHabitName => 'Co děláš';

  @override
  String get goalHabitPickSignals => 'Vybrat měření';

  @override
  String get goalHabitReview => 'Zkontrolovat a upravit';

  @override
  String get goalHabitTitle => 'Návyk';

  @override
  String get goalHealthTrendDown => 'Klesá';

  @override
  String get goalHealthTrendFlat => 'Drží se';

  @override
  String get goalHealthTrendUp => 'Roste';

  @override
  String goalHomeCatchUp(String name) {
    return 'Dnes dohnat: $name';
  }

  @override
  String goalHomeCountDays(int done, int target, int days) {
    return '$done z $target za $days dní';
  }

  @override
  String goalHomeCountMonth(int done, int target) {
    return '$done z $target tento měsíc';
  }

  @override
  String goalHomeCountWeek(int done, int target) {
    return '$done z $target tento týden';
  }

  @override
  String get goalHomeGroupAnyDay => 'Kterýkoli den tento týden';

  @override
  String get goalHomeGroupNotToday => 'Dnes ne';

  @override
  String goalHomeMarkedDone(String name) {
    return 'Označeno jako hotové: $name';
  }

  @override
  String goalHomeNextStepOn(String day, String title) {
    return '$day: $title';
  }

  @override
  String goalHomeNextStepSince(String day, String title) {
    return 'Od $day, další krok: $title';
  }

  @override
  String goalHomeNextStepToday(String title) {
    return 'Dnes, další krok: $title';
  }

  @override
  String goalHomeTodayItem(String name) {
    return 'Dnes: $name';
  }

  @override
  String goalHomeToLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dnes: $count návyků k zapsání',
      few: 'Dnes: $count návyky k zapsání',
      one: 'Dnes: 1 návyk k zapsání',
    );
    return '$_temp0';
  }

  @override
  String goalHomeToLogAnyDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count návyků k zapsání',
      few: '$count návyky k zapsání',
      one: '1 návyk k zapsání',
    );
    return '$_temp0';
  }

  @override
  String get goalLogTodayLinkedHint => 'Aktualizuje se z propojeného zdroje';

  @override
  String get goalLogTodayTitle => 'Zaznamenat dnešek';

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
        'missing': '$date: bez hodnoty; cíl $target',
        'met': '$date: $value; cíl $target; splněno',
        'other': '$date: $value; cíl $target; nesplněno',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalMetricLegendOffTarget => 'Mimo cíl';

  @override
  String get goalMetricLegendOnTarget => 'V cíli';

  @override
  String get goalNextStepAdd => 'Přidat další krok';

  @override
  String get goalNextStepAddFailed => 'Další krok se nepodařilo přidat.';

  @override
  String get goalNextStepAllDone =>
      'Všechny dosavadní kroky jsou hotové. Co bude dál?';

  @override
  String goalNextStepDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hotových',
      few: '$count hotové',
      one: '1 hotový',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepDue(String date) {
    return 'Do $date';
  }

  @override
  String goalNextStepMoreOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zbývá $count dalších',
      few: 'zbývají $count další',
      one: 'zbývá 1 další',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepProposalSummary(String title) {
    return 'Další krok: $title';
  }

  @override
  String get goalNextStepTitle => 'Další krok';

  @override
  String get goalNextStepUntitled => 'Úkol bez názvu';

  @override
  String get goalNudgeStatusDismissed => 'Odmítnuto';

  @override
  String get goalNudgeStatusExpired => 'Vypršelo';

  @override
  String get goalNudgeStatusRetired => 'Staženo';

  @override
  String get goalNudgeStatusSuperseded => 'Nahrazeno';

  @override
  String get goalOffTrackNotificationBody => 'Dobrá chvíle se k tomu vrátit.';

  @override
  String goalOffTrackNotificationTitle(String goal) {
    return '$goal: jsi pozadu';
  }

  @override
  String get goalPageLoadFailed => 'Stránka tohoto cíle se nenačetla.';

  @override
  String goalPanelAddTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Přidat k dnešku',
        'yesterday': 'Přidat ke včerejšku',
        'other': 'Přidat: $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelAlreadyCounted => 'Už se počítá';

  @override
  String goalPanelAnotherFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Další nahrávka za dnešek',
        'yesterday': 'Další nahrávka za včerejšek',
        'other': 'Další nahrávka: $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelConfirmFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Potvrdit za dnešek',
        'yesterday': 'Potvrdit za včerejšek',
        'other': 'Potvrdit: $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCounted => 'Počítá se';

  @override
  String goalPanelCountedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Počítá se za dnešek',
        'yesterday': 'Počítá se za včerejšek',
        'other': 'Počítá se: $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCountedWithout => 'Označeno jako splněné bez záznamu.';

  @override
  String goalPanelDiscardBody(String length) {
    return 'Nahráno $length. Nejde to vrátit.';
  }

  @override
  String get goalPanelDontCount => 'Nepočítat';

  @override
  String get goalPanelFullRecording => 'Celá nahrávka';

  @override
  String get goalPanelHereNow => 'Nahrávka je teď tady';

  @override
  String get goalPanelKeep => 'Ponechat';

  @override
  String goalPanelLastDays(int done, int days) {
    return '$done z posledních $days dnů';
  }

  @override
  String get goalPanelListen => 'Poslechnout';

  @override
  String get goalPanelMoveAfterStop => 'Po zastavení ji můžeš přesunout.';

  @override
  String get goalPanelMoveCounted =>
      'Nic se nepřepíše. Počítá se za den, který vybereš.';

  @override
  String goalPanelMoveTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Přesunout na dnešek',
        'yesterday': 'Přesunout na včerejšek',
        'other': 'Přesunout: $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelMoveWaiting => 'Nic se nepřepíše. Potvrdíš ji potom.';

  @override
  String get goalPanelNothingYet => 'Zatím nic';

  @override
  String get goalPanelOpenNote => 'Otevřít poznámku';

  @override
  String get goalPanelOwnWords => 'Tvými slovy';

  @override
  String goalPanelPausedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Pozastaveno za dnešek',
        'yesterday': 'Pozastaveno za včerejšek',
        'other': 'Pozastaveno: $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Nahrát za dnešek',
        'yesterday': 'Nahrát za včerejšek',
        'other': 'Nahrát: $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Nahrává se za dnešek',
        'yesterday': 'Nahrává se za včerejšek',
        'other': 'Nahrává se: $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingWaiting(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Zkontrolovat nahrávku za dnešek',
        'yesterday': 'Zkontrolovat nahrávku za včerejšek',
        'other': 'Zkontrolovat nahrávku: $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelSavedAdd => 'Uloženo, ale zatím nepřidáno.';

  @override
  String get goalPanelSavedConfirm => 'Uloženo. Potvrď, aby se počítala.';

  @override
  String goalPanelSavedConfirmFirst(int count) {
    return 'Uloženo. K potvrzení: 1 z $count.';
  }

  @override
  String get goalPanelSummary => 'Shrnutí';

  @override
  String get goalPanelSummaryComing => 'Tvými slovy. Shrnutí je na cestě.';

  @override
  String goalPatternBusiestHour(String hour) {
    return 'Většina relací začíná kolem $hour:00. Pro podrobnější analýzu otevři Přehledy.';
  }

  @override
  String get goalPatternTitle => 'Vzorek časování';

  @override
  String get goalPendingProposalBadge => 'Návrh čeká na posouzení';

  @override
  String get goalPickerSearchHint => 'Hledat cíle';

  @override
  String get goalProgressAgesOut => 'dnes vypadne';

  @override
  String goalProgressCompactSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count úspěšných dní za posledních sedm dní',
      few: '$count úspěšné dny za posledních sedm dní',
      one: '1 úspěšný den za posledních sedm dní',
      zero: 'Žádný úspěšný den za posledních sedm dní',
    );
    return '$_temp0';
  }

  @override
  String get goalProgressDone => 'hotovo · cíl splněn';

  @override
  String get goalProgressHabitDayNoEntry => 'Bez záznamu';

  @override
  String goalProgressHabitDaySemantics(String date, String outcome) {
    return '$date: $outcome';
  }

  @override
  String goalProgressHabitTarget(int count) {
    return '$count× za 7 dní';
  }

  @override
  String goalProgressHabitTargetWindow(int count, String window) {
    return '$count× · $window';
  }

  @override
  String get goalProgressPartial => 'hotovo · cíl zatím nesplněn';

  @override
  String get goalProgressStripLoading => 'Denní záznam se ještě načítá';

  @override
  String get goalProgressToday => 'dnes';

  @override
  String get goalPromiseAdd => 'Přidat slib';

  @override
  String get goalPromiseEdit => 'Změnit slib';

  @override
  String get goalPromiseKeep => 'Označit jako dodržené';

  @override
  String goalPromiseKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tento týden dodrženo ${count}krát',
      few: 'Tento týden dodrženo ${count}krát',
      one: 'Tento týden dodrženo jednou',
    );
    return '$_temp0';
  }

  @override
  String get goalPromiseKeptToday => 'Dnes dodrženo';

  @override
  String get goalPromiseThenHint => 'Obuju si boty a jdu deset minut pěšky';

  @override
  String get goalPromiseThenLabel => 'Co pak udělám';

  @override
  String get goalPromiseTitle => 'Tvůj slib';

  @override
  String get goalPromiseWhenHint => 'Když budu chtít vynechat běh';

  @override
  String get goalPromiseWhenLabel => 'Když to bude těžké';

  @override
  String get goalQuestionBannerCta => 'Odpovědět v chatu';

  @override
  String get goalQuestionBannerHeadline => 'Tvůj kouč má otázku';

  @override
  String get goalQuestionDismiss => 'Zavřít otázku';

  @override
  String get goalReadingAboveTarget => 'Nad cílem';

  @override
  String goalReadingAboveTargetNamed(String name) {
    return '$name: nad cílem';
  }

  @override
  String goalReadingAverage(String average, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'z $count dnů',
      one: 'z 1 dne',
    );
    return 'V průměru $average, $_temp0 s měřením. Cíl: $target.';
  }

  @override
  String get goalReadingBelowTarget => 'Pod cílem';

  @override
  String goalReadingBelowTargetNamed(String name) {
    return '$name: pod cílem';
  }

  @override
  String goalReadingFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnů',
      few: '$count dny',
      one: '1 den',
    );
    return 'Zatím $_temp0 s měřením. Měření v několika dalších dnech dá spravedlivý průměr.';
  }

  @override
  String goalReadingFewNamed(String name) {
    return '$name: málo měření';
  }

  @override
  String goalReadingNone(String date) {
    return 'V poslední době žádné měření. Poslední je z $date.';
  }

  @override
  String get goalReadingOnTarget => 'V cíli';

  @override
  String get goalRecordOfferConflict =>
      'V jeden z těchto dnů už máš tuto veličinu zaznamenanou. Než něco uložíš, ujasni si, který záznam se má zachovat.';

  @override
  String get goalRecordOfferDeselectRow => 'Zrušit výběr řádku';

  @override
  String get goalRecordOfferDismiss => 'Zahodit';

  @override
  String get goalRecordOfferEstimatedSplit =>
      'Odhadované rozdělení — v případě potřeby upravte';

  @override
  String get goalRecordOfferIntro =>
      'V tom, co jsi řekl(a), jsem našel množství. Než se cokoli zaznamená, zkontroluj hodnoty.';

  @override
  String get goalRecordOfferInvalidValue => 'Zadej hodnotu větší než nula.';

  @override
  String get goalRecordOfferNothingSelected =>
      'Vyber alespoň jeden řádek k zaznamenání.';

  @override
  String goalRecordOfferOverline(String agentName, String measurableName) {
    return '$agentName nabízí · zaznamenat do $measurableName';
  }

  @override
  String goalRecordOfferProvenance(String agentName) {
    return 'Řekl(a) jsi to ty, zaznamenal(a) $agentName';
  }

  @override
  String goalRecordOfferReceipt(int entryCount, String agentName) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount záznamů',
      one: '1 záznam',
    );
    return 'Zaznamenáno · $_temp0 · řekl(a) jsi to ty, zaznamenal(a) $agentName';
  }

  @override
  String goalRecordOfferRecordMany(int entryCount) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount záznamů',
      one: '1 záznam',
    );
    return 'Záznam $_temp0';
  }

  @override
  String get goalRecordOfferRecordOne => 'Záznam záznamu';

  @override
  String get goalRecordOfferSelectRow => 'Vybrat řádek';

  @override
  String goalReliabilityWeeks(int achieved) {
    return '$achieved / 6 týdnů';
  }

  @override
  String goalReportReflectionAnswers(String dates) {
    return 'O tvých hlášeních z $dates';
  }

  @override
  String get goalReportSectionChange => 'Poslední změna';

  @override
  String get goalReportSectionCoverage => 'Pokrytí dat';

  @override
  String get goalReportSectionNext => 'Co dál';

  @override
  String get goalReportSectionReflection => 'Z tvých hlášení';

  @override
  String get goalReportSectionStanding => 'Jak to vypadá';

  @override
  String get goalReportSectionWindow => 'Širší okno';

  @override
  String goalSentTo(String provider) {
    return 'Odesílá se do $provider';
  }

  @override
  String get goalSetupAlsoRemember => 'Budu si také pamatovat';

  @override
  String goalSetupAtLeast(String measure, String target) {
    return '$measure: aspoň $target';
  }

  @override
  String goalSetupAtMost(String measure, String target) {
    return '$measure: nejvýš $target';
  }

  @override
  String get goalSetupByHand => 'Vyplnit ručně';

  @override
  String goalSetupCaption(int number) {
    return 'Nový cíl. Otázka $number';
  }

  @override
  String get goalSetupCaptionProposal => 'Nový cíl. Poslední krok';

  @override
  String get goalSetupCaptionThinking => 'Nový cíl. Skoro hotovo';

  @override
  String get goalSetupChangeAnswer => 'Změnit předchozí odpověď';

  @override
  String goalSetupChangePart(String label, String text) {
    return 'Změnit $label: $text';
  }

  @override
  String get goalSetupFailed =>
      'Teď se mi to nepodařilo dát dohromady. Tvoje odpovědi tu pořád jsou.';

  @override
  String get goalSetupFinish => 'To je vše';

  @override
  String get goalSetupHabits => 'Co budeš dělat';

  @override
  String get goalSetupHeardRight =>
      'Je to tak správně? Když ne, uprav slova a odešli.';

  @override
  String get goalSetupLessOften => 'Méně často';

  @override
  String get goalSetupMakeHabit => 'Udělat z toho návyk';

  @override
  String get goalSetupMeasurablesHelp =>
      'Odešlou se jen ty, které vybereš, a to název a jednotka. Zaznamenané hodnoty zůstanou tady.';

  @override
  String get goalSetupMedicineCaution =>
      'Tohle se týká změny tvých léků, proto jsem to do plánu nedala. Než cokoli změníš, zeptej se lékaře nebo lékárníka.';

  @override
  String get goalSetupMoreOften => 'Častěji';

  @override
  String get goalSetupMySuggestion => 'Můj návrh';

  @override
  String get goalSetupNextThinking => 'Přemýšlím, na co se zeptat dál.';

  @override
  String get goalSetupNoModel =>
      'K sestavení cíle potřebuji model. Vyber ho v Nastavení, nebo cíl vyplň sám.';

  @override
  String goalSetupNoTarget(String measure) {
    return '$measure: zatím bez cíle';
  }

  @override
  String get goalSetupPartGoal => 'Cíl';

  @override
  String get goalSetupPartsHint => 'Klepni na část a změň ji.';

  @override
  String get goalSetupPartWatch => 'Co sledujeme';

  @override
  String goalSetupProposalLine(String title) {
    return 'Tohle je tvůj cíl: $title. Začneme?';
  }

  @override
  String get goalSetupQuestionWant => 'Co si letos přeješ?';

  @override
  String get goalSetupQuestionWantHelp =>
      'Řekni nebo napiš to tak, jak to říkáš kamarádům.';

  @override
  String goalSetupSaved(String answer) {
    return 'Zapsáno: $answer';
  }

  @override
  String get goalSetupSaveFailed => 'To se nepovedlo. Nic se neztratilo.';

  @override
  String get goalSetupShowMeasurables => 'Ukázat kouči moje měření';

  @override
  String get goalSetupSkip => 'Přeskočit otázku';

  @override
  String get goalSetupSound => 'Zvuk';

  @override
  String get goalSetupStart => 'Ano, začít';

  @override
  String get goalSetupTargetKilograms => 'Cíl v kilogramech';

  @override
  String get goalSetupTargetLower => 'Dolní hodnota';

  @override
  String get goalSetupTargetUpper => 'Horní hodnota';

  @override
  String get goalSetupThinking => 'Dávám tvůj cíl dohromady.';

  @override
  String goalSetupTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}krát týdně',
      one: 'Jednou týdně',
    );
    return '$_temp0';
  }

  @override
  String get goalSetupTitle => 'Nový cíl';

  @override
  String get goalSetupTryAgain => 'Zkusit znovu';

  @override
  String goalSetupUpperOverLower(String upper, String lower) {
    return '$upper na $lower';
  }

  @override
  String get goalSetupWatchBloodPressure => 'Krevní tlak';

  @override
  String get goalSetupWriteHere => 'Piš sem';

  @override
  String get goalsLoadFailed => 'Tvoje cíle se nenačetly.';

  @override
  String get goalStaysOnDevices => 'Zůstává ve tvých zařízeních';

  @override
  String goalTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get goalTodayBriefingTitle => 'Dnes';

  @override
  String get goalTodayRecorded => 'Dnes zaznamenáno';

  @override
  String get goalTodaySessionAnswerDone => 'Hotovo';

  @override
  String get goalTodaySessionAnswerSkipped => 'Dnes vynecháno';

  @override
  String get goalTodaySessionBackDay => 'Zpět k tvému dni';

  @override
  String get goalTodaySessionBackGoals => 'Zpět k tvým cílům';

  @override
  String goalTodaySessionCaption(int number, int total) {
    return 'Dnes. Cíl $number z $total';
  }

  @override
  String get goalTodaySessionCaptionEnd => 'Dnes. Hotovo';

  @override
  String get goalTodaySessionEnd => 'To je dnešek.';

  @override
  String goalTodaySessionEndTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ve tvém dni čeká $count úkolů.',
      many: 'Ve tvém dni čeká $count úkolu.',
      few: 'Ve tvém dni čekají $count úkoly.',
      one: 'Ve tvém dni čeká jeden úkol.',
    );
    return '$_temp0';
  }

  @override
  String get goalTodaySessionLater => 'Později dnes';

  @override
  String get goalTodaySessionOpen => 'Projít cíle';

  @override
  String get goalTodaySessionQuestion =>
      'Je to hotové, nebo to uděláš později dnes?';

  @override
  String get goalTodaySessionSavedTitle => 'Uloženo';

  @override
  String get goalTodaySessionSkipToday => 'Dnes vynechat';

  @override
  String get goalTryAgain => 'Zkusit znovu';

  @override
  String get goalUnitHours => 'h';

  @override
  String get goalUnitMinutes => 'min';

  @override
  String get goalUnsupportedCriterionBody =>
      'Tento cíl měří něco, co tato verze Lotti zatím neumí přečíst, takže se tu jeho pokrok neaktualizuje a na tomto zařízení ho nelze upravit. Tvoje ostatní zařízení ho udržují aktuální.';

  @override
  String get goalUnsupportedCriterionTitle =>
      'Aktualizuj aplikaci, abys tento cíl viděl celý';

  @override
  String goalWatchingMetric(String windowLabel) {
    return 'Aktualizace z propojeného zdroje · $windowLabel';
  }

  @override
  String get goalWindowCalendarMonth => 'kalendářní měsíc';

  @override
  String get goalWindowCalendarWeek => 'kalendářní týden';

  @override
  String goalWindowRollingDays(int count) {
    return 'posledních $count dní';
  }

  @override
  String get goalWindowSingleDay => 'jeden den';

  @override
  String get goMenuTitle => 'Přejít';

  @override
  String get habitActiveFromLabel => 'Datum začátku';

  @override
  String get habitActiveSwitchDescription => 'Zobrazuje se na stránce Návyky';

  @override
  String get habitArchivedLabel => 'Archivováno';

  @override
  String habitAutoCompletedBody(String signal) {
    return 'Automaticky odškrtnuto podle $signal.';
  }

  @override
  String habitAutoCompletedCaption(String signal, String time) {
    return 'Odškrtnuto podle $signal v $time';
  }

  @override
  String habitAutoCompletedGroupTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count návyků automaticky odškrtnuto',
      few: '$count návyky automaticky odškrtnuty',
      one: '1 návyk automaticky odškrtnut',
    );
    return '$_temp0';
  }

  @override
  String habitAutoCompletedLateBody(String signal, String day) {
    return '$signal dorazilo pozdě; počítá se pro $day.';
  }

  @override
  String habitAutoCompletedTitle(String habit) {
    return '✓ $habit hotovo';
  }

  @override
  String get habitAutoPillLabel => 'auto';

  @override
  String get habitCategoryHint => 'Vyber kategorii';

  @override
  String get habitCategoryLabel => 'Kategorie';

  @override
  String get habitCloseCompletionLabel => 'Zavřít záznam návyku';

  @override
  String habitCompleteSemanticLabel(String habit) {
    return 'Zaznamenat $habit';
  }

  @override
  String get habitCompletionStatusCompleted => 'Hotovo';

  @override
  String get habitCompletionStatusFailed => 'Nezdařeno';

  @override
  String get habitCompletionStatusOpen => 'Otevřeno';

  @override
  String get habitCompletionStatusSkipped => 'Přeskočeno';

  @override
  String get habitDeleteConfirm => 'Ano, smazat tento návyk';

  @override
  String get habitDeleteQuestion => 'Chceš tento návyk smazat?';

  @override
  String get habitEditorAddSignal => 'Přidat signál';

  @override
  String get habitEditorBack => 'Zpět';

  @override
  String get habitEditorCompositeAll => 'Všechny signály';

  @override
  String get habitEditorCompositeAny => 'Libovolný signál';

  @override
  String habitEditorCompositeAtLeast(int count, int total) {
    return 'Alespoň $count z $total';
  }

  @override
  String get habitEditorCompositeChange => 'Změnit';

  @override
  String get habitEditorCompositeTitle => 'Kdy se návyk počítá jako splněný';

  @override
  String get habitEditorContinue => 'Pokračovat';

  @override
  String get habitEditorCreateAction => 'Vytvořit návyk';

  @override
  String get habitEditorCreatedToast => 'Návyk vytvořen';

  @override
  String get habitEditorCreateTitle => 'Nový návyk';

  @override
  String get habitEditorEditTitle => 'Upravit návyk';

  @override
  String get habitEditorExampleBloodPressure => 'změřit tlak';

  @override
  String get habitEditorExampleMedication => 'vzít si léky';

  @override
  String get habitEditorExamplesHint =>
      'Klepni na příklad a začni od něj – rovnou se vybere i odpovídající signál.';

  @override
  String get habitEditorExampleSteps => '6 000 kroků';

  @override
  String get habitEditorExampleStrength => 'funkční silový trénink';

  @override
  String get habitEditorManualRowCaption => 'zaznamenáš to na stránce Návyky';

  @override
  String get habitEditorManualRowTitle => 'Odškrtnu si to sám/sama';

  @override
  String get habitEditorNameHeading => 'V čem chceš pokračovat?';

  @override
  String get habitEditorNameSubtitle =>
      'Pojmenuj to po svém – tak se to zobrazí na stránce Návyky.';

  @override
  String get habitEditorNotifyCaption =>
      'Jedno upozornění denně, když ho signály splní';

  @override
  String get habitEditorNotifyTitle => 'Upozornit při automatickém odškrtnutí';

  @override
  String get habitEditorPickerEmpty => 'Nic nenalezeno';

  @override
  String get habitEditorPickerHealth => 'Zdravotní data';

  @override
  String get habitEditorPickerMeasurables => 'Měření';

  @override
  String get habitEditorPickerSearchHint =>
      'Hledat měření, zdravotní data, tréninky';

  @override
  String get habitEditorPickerTitle => 'Přidat signál';

  @override
  String get habitEditorPickerWorkouts => 'Tréninky';

  @override
  String get habitEditorRuleAnyEntry => 'Jakýkoli záznam';

  @override
  String get habitEditorRuleAnyReading => 'Jakékoli měření';

  @override
  String get habitEditorRuleAnyWorkout => 'Jakýkoli trénink';

  @override
  String get habitEditorRuleAtLeast => 'alespoň';

  @override
  String get habitEditorRuleAtMost => 'nejvýše';

  @override
  String get habitEditorRuleDailyAtLeast => 'Denně ≥';

  @override
  String get habitEditorRuleDailyAtMost => 'Denně ≤';

  @override
  String get habitEditorRuleDistance => 'Vzdálenost';

  @override
  String get habitEditorRuleDuration => 'Doba';

  @override
  String get habitEditorRuleEnergy => 'Energie';

  @override
  String get habitEditorRuleTotalAtLeast => 'Alespoň';

  @override
  String get habitEditorRuleTotalAtMost => 'Nejvýše';

  @override
  String get habitEditorSectionSettings => 'Nastavení';

  @override
  String get habitEditorSignalsHeading => 'Jak poznáme, že je hotovo?';

  @override
  String get habitEditorSignalsSubtitle =>
      'Zaznamenaná data mohou tento návyk odškrtnout za tebe.';

  @override
  String habitEditorStepProgress(int step, int total) {
    return 'Krok $step z $total';
  }

  @override
  String get habitEditorThresholdRequired => 'Zadej hodnotu pro toto pravidlo';

  @override
  String get habitEditorValueBasisEither => 'Kteroukoli hodnotou';

  @override
  String get habitEditorValueBasisLabel => 'Porovnat hranici s';

  @override
  String get habitEditorValueBasisSevenDayAverage => '7denním průměrem';

  @override
  String get habitEditorValueBasisToday => 'Dnešní hodnotou';

  @override
  String get habitHealthBloodPressureDiastolic => 'Diastolický tlak';

  @override
  String get habitHealthBloodPressureSystolic => 'Systolický tlak';

  @override
  String get habitHealthBodyFat => 'Tělesný tuk';

  @override
  String get habitHealthBodyMassIndex => 'Index tělesné hmotnosti';

  @override
  String get habitHealthDistance => 'Vzdálenost';

  @override
  String get habitHealthFlightsClimbed => 'Vystoupaná patra';

  @override
  String get habitHealthHeartRateVariability => 'Variabilita tepové frekvence';

  @override
  String get habitHealthRestingHeartRate => 'Klidová tepová frekvence';

  @override
  String get habitHealthSleepAsleep => 'Spánek';

  @override
  String get habitHealthSleepAwake => 'Vzhůru v posteli';

  @override
  String get habitHealthSleepDeep => 'Hluboký spánek';

  @override
  String get habitHealthSleepInBed => 'Čas v posteli';

  @override
  String get habitHealthSleepLight => 'Lehký spánek';

  @override
  String get habitHealthSleepRem => 'REM spánek';

  @override
  String get habitHealthSteps => 'Kroky';

  @override
  String get habitHealthWalkingHeartRate => 'Tepová frekvence při chůzi';

  @override
  String get habitHealthWeight => 'Váha';

  @override
  String habitHeatmapDaySemantic(String date, int done, int total) {
    return '$date, $done z $total splněno';
  }

  @override
  String get habitLogOtherDayHint => 'Podržením zaznamenáš jiný den';

  @override
  String get habitMedicineDescription =>
      'Zaznamenává se jako užito nebo vynecháno, bez série. Oznámení ho nikdy nejmenují.';

  @override
  String get habitMedicineLabel => 'Jde o lék';

  @override
  String habitMedicineLateBody(String day) {
    return 'Počítá se pro $day. Otevři Lotti a uvidíš, čeho se týká.';
  }

  @override
  String get habitMedicineOpenToday => 'Dnes nezaznamenáno';

  @override
  String get habitMedicineReminderBody =>
      'Otevři Lotti a uvidíš, čeho se týká.';

  @override
  String get habitMedicineReminderTitle => 'Připomínka od tebe';

  @override
  String get habitMedicineSkipped => 'Vynecháno';

  @override
  String get habitMedicineSkippedToday => 'Dnes vynecháno';

  @override
  String get habitMedicineSource => 'Lék';

  @override
  String get habitMedicineTaken => 'Užito';

  @override
  String get habitMedicineTakenToday => 'Dnes užito';

  @override
  String get habitNotRecordedLabel => 'Nezaznamenáno';

  @override
  String get habitPriorityLabel => 'Priorita';

  @override
  String habitReflectInGoal(String goal) {
    return 'Zamysli se nad tímto dnem v cíli $goal';
  }

  @override
  String get habitsAboveGoal => 'Podle plánu';

  @override
  String habitsActiveHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktivních návyků',
      few: '$count aktivní návyky',
      one: '1 aktivní návyk',
    );
    return '$_temp0';
  }

  @override
  String get habitsAllDoneToday => 'Dnes hotovo vše';

  @override
  String get habitsChartUseDynamicBaseline =>
      'Použít dynamickou základní linii';

  @override
  String get habitsChartUseZeroBaseline => 'Použít nulovou základní linii';

  @override
  String get habitsCompletedHeader => 'Dokončeno';

  @override
  String get habitsCompletionRateTitle => 'Míra plnění';

  @override
  String get habitsConsistencyTitle => 'Důslednost';

  @override
  String habitsDayFailedPercent(int percent) {
    return '$percent% zaznamenáno jako zmeškané';
  }

  @override
  String habitsDaySkippedPercent(int percent) {
    return '$percent% přeskočeno';
  }

  @override
  String habitsDaySuccessfulPercent(int percent) {
    return '$percent% úspěšně';
  }

  @override
  String get habitsDoneTodayLabel => 'Dnes splněné návyky';

  @override
  String get habitSectionOptionsTitle => 'Možnosti';

  @override
  String get habitsFilterAll => 'Všechny';

  @override
  String get habitsFilterCompleted => 'Hotovo';

  @override
  String get habitsFilterOpenNow => 'Nyní';

  @override
  String get habitsFilterPendingLater => 'Později';

  @override
  String get habitsGoalLineLabel => 'Cíl';

  @override
  String get habitsHeatmapEmpty =>
      'Přidej návyk a začni budovat svou důslednost';

  @override
  String get habitsHeatmapLess => 'Méně';

  @override
  String get habitsHeatmapMore => 'Více';

  @override
  String get habitSheetAutoCompletedBanner =>
      'Splněno automaticky – data jsou zaznamenána. Přidej komentář, nebo prostě ulož.';

  @override
  String get habitShowAlertAtLabel => 'Zobrazit upozornění v';

  @override
  String get habitShowFromLabel => 'Zobrazit od';

  @override
  String get habitSignalAnyEntry => 'jakýkoli záznam';

  @override
  String get habitSignalAnyReading => 'jakékoli měření';

  @override
  String get habitSignalAnyWorkout => 'jakýkoli trénink';

  @override
  String get habitSignalHabitDone => 'návyk splněn';

  @override
  String get habitSignalRecordOther => 'Jiná hodnota';

  @override
  String habitSignalSevenDayAverage(String value) {
    return '7denní průměr: $value';
  }

  @override
  String habitSignalStatusDone(String target) {
    return '$target · hotovo';
  }

  @override
  String habitSignalStatusNotYet(String target) {
    return '$target · zatím ne';
  }

  @override
  String habitSignalStatusSoFar(String target, String value) {
    return '$target · zatím $value';
  }

  @override
  String habitSignalToday(String value) {
    return 'dnes: $value';
  }

  @override
  String get habitSignalTodayLogged => 'dnes: zaznamenáno';

  @override
  String get habitSignalTodayNone => 'dnes: —';

  @override
  String habitsLaggardHint(String habit, int kept, int active) {
    return '$habit — splněno $kept z $active';
  }

  @override
  String get habitsOpenHeader => 'K splnění';

  @override
  String get habitsPendingLaterHeader => 'Později dnes';

  @override
  String habitsPointsToGoal(int points) {
    return '$points b. k cíli';
  }

  @override
  String get habitsRecordButton => 'Zaznamenat';

  @override
  String get habitsRollingAverageLabel => '7denní Ø';

  @override
  String get habitsStartStreakToday => 'Začni sérii ještě dnes';

  @override
  String habitsStreakLongCount(int count) {
    return '$count se sérií 7 dnů';
  }

  @override
  String habitsStreakShortCount(int count) {
    return '$count se sérií 3 dnů';
  }

  @override
  String get habitsTapForBreakdown => 'Klepnutím na den zobrazíš rozpis';

  @override
  String habitsToGoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zbývá $count',
      few: 'zbývají $count',
      one: 'zbývá 1',
    );
    return '$_temp0';
  }

  @override
  String habitStreakDaysSemantic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní v řadě',
      few: '$count dny v řadě',
      one: '1 den v řadě',
    );
    return '$_temp0';
  }

  @override
  String get habitsVsPreviousWeek => 'vs. minulý týden';

  @override
  String get habitUnitKilocalories => 'kcal';

  @override
  String get habitUnitKilometres => 'km';

  @override
  String get habitUnitMinutes => 'min';

  @override
  String get helpMenuCommandPalette => 'Paleta příkazů…';

  @override
  String get helpMenuKeyboardShortcuts => 'Klávesové zkratky…';

  @override
  String get helpMenuTitle => 'Nápověda';

  @override
  String get historyCustomRangeEndTitle => 'Datum konce';

  @override
  String historyCustomRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get historyCustomRangeStartTitle => 'Datum začátku';

  @override
  String get historyDeleteConfirmAction => 'Odebrat';

  @override
  String get historyDeleteConfirmMessage =>
      'Tahle návštěva bude odebrána natrvalo. Samotná položka zůstane beze změny.';

  @override
  String get historyDeleteConfirmTitle => 'Odebrat z historie?';

  @override
  String get historyDeleteTooltip => 'Odebrat z historie';

  @override
  String get historyEmptyHint =>
      'Úkoly, záznamy a projekty, které otevřeš, se objeví tady.';

  @override
  String get historyEmptyTitle => 'Zatím tu nic není';

  @override
  String get historyEntityGone => 'Už není k dispozici';

  @override
  String get historyLoadError => 'Historii se nepodařilo načíst.';

  @override
  String get historyNoMatchesHint => 'Zkus jiné hledání nebo delší období.';

  @override
  String get historyNoMatchesTitle => 'Žádné výsledky';

  @override
  String get historyRangeAllTime => 'Vše';

  @override
  String get historyRangeCustom => 'Vlastní';

  @override
  String get historyRangeLast30Days => '30 dní';

  @override
  String get historyRangeLast7Days => '7 dní';

  @override
  String get historyRangeLast90Days => '90 dní';

  @override
  String get historySearchHint => 'Hledat v historii';

  @override
  String historyTimestampToday(String time) {
    return 'Dnes, $time';
  }

  @override
  String historyTimestampYesterday(String time) {
    return 'Včera, $time';
  }

  @override
  String get historyTitle => 'Historie';

  @override
  String get historyUntitled => 'Bez názvu';

  @override
  String get homeWidgetHabits => 'Dnešní návyky';

  @override
  String homeWidgetMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count dalších',
      few: '+$count další',
      one: '+$count další',
    );
    return '$_temp0';
  }

  @override
  String get homeWidgetNoHabits => 'Dnes žádné návyky';

  @override
  String get homeWidgetNote => 'Poznámka';

  @override
  String get homeWidgetNothingDue => 'Nic na dnešek';

  @override
  String get homeWidgetOff => 'Zapni widgety v Lotti';

  @override
  String get homeWidgetOverdue => 'Po termínu';

  @override
  String get homeWidgetPhoto => 'Fotka';

  @override
  String get homeWidgetStale => 'Otevři Lotti pro obnovení';

  @override
  String get homeWidgetTask => 'Úkol';

  @override
  String get homeWidgetTasksDue => 'Úkoly s termínem';

  @override
  String get homeWidgetToday => 'Dnes';

  @override
  String get homeWidgetVoice => 'Hlas';

  @override
  String get imageGenerationError => 'Nepodařilo se vygenerovat obrázek';

  @override
  String get imageGenerationGenerating => 'Generování obrázku...';

  @override
  String get imageGenerationProviderRejectedTitle =>
      'Poskytovatel obrázků tuto žádost odmítl';

  @override
  String imageGenerationWithReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Používá se $count referenčních obrázků',
      one: 'Používá se 1 referenční obrázek',
      zero: 'Žádné referenční obrázky',
    );
    return '$_temp0';
  }

  @override
  String get imagePromptGenerationCardTitle => 'AI prompt pro obrázek';

  @override
  String get imagePromptGenerationCopiedSnackbar =>
      'Prompt obrázku byl zkopírován do schránky';

  @override
  String get imagePromptGenerationCopyButton => 'Kopírovat prompt';

  @override
  String get imagePromptGenerationCopyTooltip =>
      'Kopírovat prompt obrázku do schránky';

  @override
  String get imagePromptGenerationExpandTooltip => 'Zobrazit celý prompt';

  @override
  String get imagePromptGenerationFullPromptLabel => 'Celý prompt obrázku:';

  @override
  String get images => 'Obrázky';

  @override
  String get imageViewerDownloadFailed => 'Obrázek se nepodařilo uložit';

  @override
  String get imageViewerDownloadingTooltip => 'Ukládám obrázek';

  @override
  String get imageViewerDownloadPermissionDenied =>
      'Přístup k fotkám zamítnut – povol jej v Nastavení';

  @override
  String imageViewerDownloadSaved(String fileName) {
    return 'Uloženo $fileName';
  }

  @override
  String get imageViewerDownloadSavedToGallery => 'Uloženo do Fotek';

  @override
  String get imageViewerDownloadTooltip => 'Stáhnout obrázek';

  @override
  String get imageViewerNextTooltip => 'Další obrázek';

  @override
  String get imageViewerPreviousTooltip => 'Předchozí obrázek';

  @override
  String get inactiveLabel => 'Neaktivní';

  @override
  String get inactiveSwitchDescription =>
      'Lze vybrat pro nové záznamy, když je zapnuto';

  @override
  String get inferenceProfileAudioPostProcessing => 'Následné zpracování zvuku';

  @override
  String get inferenceProfileAudioPostProcessingUsesThinking =>
      'Pokud není nastaven, použije se výchozí model';

  @override
  String get inferenceProfileChat => 'Model pro chat';

  @override
  String get inferenceProfileChatUsesThinking =>
      'Pokud není nastaven, použije se výchozí model';

  @override
  String get inferenceProfileChooseModelTitle => 'Vyber model';

  @override
  String get inferenceProfileChooseTitle => 'Vyber profil inference';

  @override
  String get inferenceProfileCreateTitle => 'Vytvořit profil';

  @override
  String get inferenceProfileDefaultModelHelper =>
      'Na tomto modelu běží agenti. Chat a následné zpracování zvuku ho použijí, když zůstanou prázdné.';

  @override
  String get inferenceProfileDescriptionLabel => 'Popis';

  @override
  String get inferenceProfileDesktopOnly => 'Jen pro počítač';

  @override
  String get inferenceProfileDesktopOnlyDescription =>
      'K dispozici jen na počítačových platformách (např. pro místní modely)';

  @override
  String inferenceProfileDetailLoadError(String error) {
    return 'Profil se nepodařilo načíst: $error';
  }

  @override
  String get inferenceProfileDetailNotFound => 'Profil nenalezen';

  @override
  String get inferenceProfileEditTitle => 'Upravit profil';

  @override
  String get inferenceProfileImageGeneration => 'Generování obrázků';

  @override
  String get inferenceProfileImageRecognition => 'Rozpoznávání obrázků';

  @override
  String get inferenceProfileModelUnavailable =>
      'Model není dostupný — jeho poskytovatel byl možná odebrán';

  @override
  String get inferenceProfileNameLabel => 'Název profilu';

  @override
  String get inferenceProfileNameRequired => 'Název profilu je povinný';

  @override
  String get inferenceProfilePinnedHostHelper =>
      'Když je nastaveno, pouze toto zařízení automaticky spouští inference pro synchronizované zvukové záznamy používající tento profil.';

  @override
  String get inferenceProfilePinnedHostLabel => 'Připnuté zařízení';

  @override
  String get inferenceProfilePinnedHostNoEligibleNodes =>
      'Žádné známé zařízení neoznamuje poskytovatele, které tento profil používá. Otevři nastavení synchronizačních uzlů na cílovém zařízení.';

  @override
  String get inferenceProfilePinnedHostNoneHelper =>
      'Synchronizované zvukové záznamy se nebudou automaticky přepisovat, dokud nebude připnuté nějaké zařízení.';

  @override
  String get inferenceProfilePinnedHostNoneLabel =>
      'Nepřipnuto (bez automatického spuštění)';

  @override
  String get inferenceProfilePinnedHostThisDeviceSuffix => ' (toto zařízení)';

  @override
  String get inferenceProfileReadAloud => 'Předčítání';

  @override
  String get inferenceProfileReadAloudHint =>
      'Bez výběru se použije hlas v zařízení';

  @override
  String get inferenceProfileSelectModel => 'Vyber model…';

  @override
  String get inferenceProfileSelectProfile => 'Vyber profil…';

  @override
  String get inferenceProfilesEmpty => 'Zatím žádné inferenční profily';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Analýza obrázku';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Analýza obrázku (kontext úkolu)';

  @override
  String inferenceProfileSkillModelRequired(String slotName) {
    return 'Vyžaduje nastavení modelu $slotName';
  }

  @override
  String get inferenceProfileSkillsSection => 'Automatizované dovednosti';

  @override
  String get inferenceProfileSkillSummarizeRecording => 'Shrnutí nahrávky';

  @override
  String get inferenceProfileSkillTranscribe => 'Přepis zvuku';

  @override
  String get inferenceProfileSkillTranscribeTaskContext =>
      'Přepis (kontext úkolu)';

  @override
  String inferenceProfileSkillUsesModel(String slotName) {
    return 'Používá místo $slotName';
  }

  @override
  String get inferenceProfilesTitle => 'Inferenční profily';

  @override
  String get inferenceProfileThinkBeforeAnswering => 'Přemýšlet před odpovědí';

  @override
  String get inferenceProfileThinkBeforeAnsweringDescription =>
      'Model nejdřív promyslí problém: důkladnější odpovědi, ale pomalejší a s více tokeny.';

  @override
  String get inferenceProfileThinking => 'Výchozí model';

  @override
  String get inferenceProfileThinkingHighEnd => 'Pokročilý model';

  @override
  String get inferenceProfileThinkingLevel => 'Úroveň přemýšlení';

  @override
  String get inferenceProfileThinkingRequired => 'Je potřeba výchozí model';

  @override
  String get inferenceProfileTranscription => 'Přepis';

  @override
  String get inferenceProfileUnavailable =>
      'Inferenční profil není k dispozici';

  @override
  String get inputDataTypeAudioFilesDescription =>
      'Použij audio soubory jako vstup';

  @override
  String get inputDataTypeAudioFilesName => 'Audio soubory';

  @override
  String get inputDataTypeImagesDescription => 'Použij obrázky jako vstup';

  @override
  String get inputDataTypeImagesName => 'Obrázky';

  @override
  String get inputDataTypeTaskDescription => 'Použij aktuální úkol jako vstup';

  @override
  String get inputDataTypeTaskName => 'Úkol';

  @override
  String get inputDataTypeTasksListDescription =>
      'Použij seznam úkolů jako vstup';

  @override
  String get inputDataTypeTasksListName => 'Seznam úkolů';

  @override
  String get insightsChartCompareCaption => 'Toto období vs. předchozí';

  @override
  String get insightsChartCompareCaptionPartial =>
      'Toto období zatím vs. předchozí';

  @override
  String get insightsChartCompareHint => 'Porovnání v tabulce níže';

  @override
  String get insightsChartCumulativeCaption => 'Průběžný součet za období';

  @override
  String get insightsChartCumulativeShort =>
      'Zatím málo dní pro průběžný součet';

  @override
  String get insightsChartDailyCaption => 'Čas za den';

  @override
  String get insightsChartHourlyCaption => 'Čas za hodinu';

  @override
  String get insightsChartPerDay => 'Za den';

  @override
  String get insightsChartPerHour => 'Za hodinu';

  @override
  String get insightsChartPerWeek => 'Za týden';

  @override
  String get insightsChartRunningTotal => 'Průběžný součet';

  @override
  String get insightsChartTitle => 'Čas podle kategorie';

  @override
  String get insightsChartWeeklyCaption => 'Čas za týden';

  @override
  String get insightsChooseFocusCategories => 'Vybrat sledované kategorie';

  @override
  String get insightsCompare => 'Porovnat';

  @override
  String get insightsCompareFullPeriod => 'celé období';

  @override
  String get insightsComparePrevious => 'Předchozí';

  @override
  String get insightsCompareSameDays => 'stejné dny';

  @override
  String get insightsCompareTooltip => 'Porovnat s předchozím obdobím';

  @override
  String get insightsCompareVs => 'vs';

  @override
  String get insightsDeletedCategory => 'Smazaná kategorie';

  @override
  String get insightsDeltaNew => 'nový';

  @override
  String get insightsEmptyBody =>
      'Čas, který zaznamenáš u záznamů a úkolů, se zobrazí tady.';

  @override
  String get insightsEmptyChart => 'V tomto období nejsou žádná data';

  @override
  String get insightsEmptyPreviousPeriod => 'Zobrazit předchozí období';

  @override
  String get insightsEmptyShowYear => 'Zobrazit tento rok';

  @override
  String get insightsEmptyTitle => 'V tomto období není zaznamenaný žádný čas';

  @override
  String get insightsFocusCategoriesEmpty => 'Zatím žádné aktivní kategorie.';

  @override
  String get insightsFocusCategoriesTitle => 'Sledované kategorie';

  @override
  String get insightsKpiFocus => 'FOKUS';

  @override
  String get insightsKpiFocusHelp => 'Kategorie, které sleduješ';

  @override
  String get insightsKpiOther => 'OSTATNÍ';

  @override
  String get insightsKpiOtherHelp => 'Vše ostatní';

  @override
  String insightsKpiTopCategory(String category, String share) {
    return 'Nejvíce na $category · $share';
  }

  @override
  String get insightsKpiTotal => 'CELKEM';

  @override
  String get insightsLoadError => 'Data o čase se nepodařilo načíst';

  @override
  String get insightsOtherCategories => 'Ostatní';

  @override
  String get insightsPartialWeek => 'část týdne';

  @override
  String get insightsPeriodDay => 'Den';

  @override
  String get insightsPeriodJump => 'Přejít na datum';

  @override
  String get insightsPeriodMonth => 'Měsíc';

  @override
  String get insightsPeriodNext => 'Další období';

  @override
  String get insightsPeriodPrevious => 'Předchozí období';

  @override
  String get insightsPeriodQuarter => 'Čtvrtletí';

  @override
  String get insightsPeriodToDateSuffix => 'zatím';

  @override
  String get insightsPeriodWeek => 'Týden';

  @override
  String get insightsPeriodYear => 'Rok';

  @override
  String get insightsRangeMonthToDate => 'Tento měsíc zatím';

  @override
  String get insightsRangeMtd => 'Tento měsíc';

  @override
  String get insightsRangeYearToDate => 'Tento rok zatím';

  @override
  String get insightsRangeYtd => 'Tento rok';

  @override
  String get insightsRefreshError =>
      'Nepodařilo se obnovit — zobrazují se naposledy načtená data';

  @override
  String get insightsTableAvgPerDay => 'Ø/DEN';

  @override
  String get insightsTableCategory => 'KATEGORIE';

  @override
  String get insightsTableCompareNote => 'Změna oproti předchozímu období';

  @override
  String get insightsTableCurrent => 'AKTUÁLNÍ';

  @override
  String get insightsTableDelta => 'Změna';

  @override
  String get insightsTablePrevious => 'PŘEDCHOZÍ';

  @override
  String get insightsTableShare => 'PODÍL';

  @override
  String get insightsTableTotal => 'CELKEM';

  @override
  String get insightsTimeAnalysisTitle => 'Analýza času';

  @override
  String get insightsUncategorized => 'Bez kategorie';

  @override
  String get journalCopyImageLabel => 'Kopírovat obrázek';

  @override
  String get journalDateFromLabel => 'Datum od:';

  @override
  String get journalDateInvalid => 'Neplatné časové rozmezí';

  @override
  String get journalDateLabel => 'Datum';

  @override
  String get journalDateNowButton => 'Nyní';

  @override
  String get journalDateSaveButton => 'Uložit';

  @override
  String get journalDateTimeRangeTitle => 'Datum a čas';

  @override
  String get journalDateToLabel => 'Datum do:';

  @override
  String get journalDeleteConfirm => 'Ano, smazat tento záznam';

  @override
  String get journalDeleteFailed =>
      'Záznam se nepodařilo smazat — zkus to znovu';

  @override
  String get journalDeleteHint => 'Smazat záznam';

  @override
  String get journalDeleteQuestion =>
      'Opravdu chceš smazat tento deníkový záznam?';

  @override
  String get journalDurationLabel => 'Doba trvání';

  @override
  String get journalEndDateLabel => 'Datum konce';

  @override
  String get journalEndsAnotherDayHint => 'Vyber samostatné datum konce';

  @override
  String get journalEndsAnotherDayLabel => 'Končí jiný den';

  @override
  String get journalEndTimeLabel => 'Čas konce';

  @override
  String get journalEntryExpandLabel => 'Rozbalit záznam';

  @override
  String get journalFilterEntryTypesTitle => 'Typy záznamů';

  @override
  String get journalFilterFlagged => 'Označené';

  @override
  String get journalFilterPrivate => 'Soukromé';

  @override
  String get journalFilterShowTitle => 'Zobrazit';

  @override
  String get journalFilterStarred => 'Oblíbené';

  @override
  String get journalFilterTitle => 'Filtrovat deník';

  @override
  String get journalHideLinkHint => 'Skrýt odkaz';

  @override
  String get journalHideMapHint => 'Skrýt mapu';

  @override
  String get journalLinkedEntriesActivityFilterAudio => 'Audio';

  @override
  String get journalLinkedEntriesActivityFilterCode => 'Kód';

  @override
  String get journalLinkedEntriesActivityFilterImages => 'Obrázky';

  @override
  String get journalLinkedEntriesActivityFilterTimer => 'Časovač';

  @override
  String get journalLinkedEntriesActivityFilterVideos => 'Videa';

  @override
  String get journalLinkedEntriesFilterModalTitle => 'Filtrovat a řadit';

  @override
  String get journalLinkedEntriesShowFlaggedOnly =>
      'Zobrazit pouze označené záznamy';

  @override
  String get journalLinkedEntriesShowHidden => 'Zobrazit skryté záznamy';

  @override
  String get journalLinkedEntriesSortLabel => 'Řadit podle';

  @override
  String get journalLinkedEntriesSortNewestFirst => 'Nejnovější první';

  @override
  String get journalLinkedEntriesSortOldestFirst => 'Nejstarší první';

  @override
  String get journalLinkedFromLabel => 'Odkaz z:';

  @override
  String get journalLinkFromHint => 'Odkaz z';

  @override
  String get journalLinkToHint => 'Odkaz na';

  @override
  String journalOvernightNextDay(String date) {
    return 'Končí $date (další den)';
  }

  @override
  String get journalPrivateTooltip => 'pouze soukromé';

  @override
  String get journalSearchHint => 'Hledat deník...';

  @override
  String get journalSetEndDateTimeNowSemantic =>
      'Nastavit koncové datum a čas na teď';

  @override
  String get journalSetStartDateTimeNowSemantic =>
      'Nastavit počáteční datum a čas na teď';

  @override
  String get journalShareHint => 'Sdílet';

  @override
  String get journalShowLinkHint => 'Zobrazit odkaz';

  @override
  String get journalShowMapHint => 'Zobrazit mapu';

  @override
  String get journalStartDateLabel => 'Datum začátku';

  @override
  String get journalStartTimeLabel => 'Čas začátku';

  @override
  String get journalTodayButton => 'Dnes';

  @override
  String get journalToggleFlaggedTitle => 'Označené';

  @override
  String get journalTogglePrivateTitle => 'Soukromé';

  @override
  String get journalToggleStarredTitle => 'Oblíbené';

  @override
  String get journalUnlinkConfirm => 'Ano, odepnout záznam';

  @override
  String get journalUnlinkHint => 'Odepnout';

  @override
  String get journalUnlinkQuestion => 'Opravdu chceš tento záznam odepnout?';

  @override
  String get keyboardCommandActivate => 'Aktivovat zaměřenou položku';

  @override
  String get keyboardCommandCategoryCreation => 'Vytváření';

  @override
  String get keyboardCommandCategoryEditing => 'Úpravy';

  @override
  String get keyboardCommandCategoryGeneral => 'Obecné';

  @override
  String get keyboardCommandCategoryListsAndControls =>
      'Seznamy a ovládací prvky';

  @override
  String get keyboardCommandCategoryNavigation => 'Navigace';

  @override
  String get keyboardCommandCategoryView => 'Zobrazení';

  @override
  String get keyboardCommandCreateInContext => 'Vytvořit v aktuálním zobrazení';

  @override
  String get keyboardCommandFocusSearch => 'Zaměřit hledání';

  @override
  String get keyboardCommandMoveDown => 'Přesunout zaměřenou položku dolů';

  @override
  String get keyboardCommandMoveUp => 'Přesunout zaměřenou položku nahoru';

  @override
  String keyboardCommandNavigate(String destination) {
    return 'Přejít na $destination';
  }

  @override
  String get keyboardCommandNextRegion => 'Zaměřit další panel';

  @override
  String get keyboardCommandOpenPalette => 'Otevřít paletu příkazů';

  @override
  String get keyboardCommandPageDown => 'Posunout o stránku dolů';

  @override
  String get keyboardCommandPageUp => 'Posunout o stránku nahoru';

  @override
  String get keyboardCommandPreviousRegion => 'Zaměřit předchozí panel';

  @override
  String get keyboardCommandRefresh => 'Obnovit aktuální zobrazení';

  @override
  String get keyboardCommandRename => 'Přejmenovat zaměřenou položku';

  @override
  String get keyboardCommandSelectFirst => 'Vybrat první položku';

  @override
  String get keyboardCommandSelectLast => 'Vybrat poslední položku';

  @override
  String get keyboardCommandSelectNext => 'Vybrat další položku';

  @override
  String get keyboardCommandSelectPrevious => 'Vybrat předchozí položku';

  @override
  String get keyboardCommandToggle => 'Přepnout zaměřenou položku';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyArrowDown => 'Šipka dolů';

  @override
  String get keyboardKeyArrowLeft => 'Šipka doleva';

  @override
  String get keyboardKeyArrowRight => 'Šipka doprava';

  @override
  String get keyboardKeyArrowUp => 'Šipka nahoru';

  @override
  String get keyboardKeyControl => 'Ctrl';

  @override
  String get keyboardKeyDelete => 'Delete';

  @override
  String get keyboardKeyEnd => 'End';

  @override
  String get keyboardKeyEnter => 'Enter';

  @override
  String get keyboardKeyEscape => 'Esc';

  @override
  String get keyboardKeyHome => 'Home';

  @override
  String get keyboardKeyMinus => 'Mínus';

  @override
  String get keyboardKeyOr => 'nebo';

  @override
  String get keyboardKeyPageDown => 'Page Down';

  @override
  String get keyboardKeyPageUp => 'Page Up';

  @override
  String get keyboardKeyPlus => 'Plus';

  @override
  String get keyboardKeyShift => 'Shift';

  @override
  String get keyboardKeySpace => 'Mezerník';

  @override
  String get keyboardResizeDividerLabel => 'Změnit velikost panelů';

  @override
  String keyboardResizeDividerValue(int value, int min, int max) {
    return 'Změnit velikost panelů, $value pixelů. Rozsah $min až $max pixelů.';
  }

  @override
  String get keyboardShortcutsNoResults =>
      'Tvému hledání neodpovídají žádné zkratky';

  @override
  String get keyboardShortcutsSearchHint => 'Hledat zkratky…';

  @override
  String get keyboardShortcutsSubtitle =>
      'Všechny příkazy pro počítač a jejich aktuální klávesové kombinace.';

  @override
  String get keyboardShortcutsTitle => 'Klávesové zkratky';

  @override
  String knowledgeGraphAgeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'před $count dny',
      few: 'před $count dny',
      one: 'před 1 dnem',
    );
    return '$_temp0';
  }

  @override
  String knowledgeGraphAgeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'před $count měsíci',
      few: 'před $count měsíci',
      one: 'před 1 měsícem',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeToday => 'Dnes';

  @override
  String knowledgeGraphAgeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'před $count týdny',
      few: 'před $count týdny',
      one: 'před 1 týdnem',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeYesterday => 'Včera';

  @override
  String get knowledgeGraphBack => 'Zpět';

  @override
  String get knowledgeGraphCloseDetails => 'Zavřít podrobnosti';

  @override
  String get knowledgeGraphDensity => 'Hustota';

  @override
  String get knowledgeGraphDensityBalanced => 'Vyvážené';

  @override
  String get knowledgeGraphDensityCalm => 'Klidné';

  @override
  String get knowledgeGraphDensityExplore => 'Průzkum';

  @override
  String get knowledgeGraphEmpty => 'Zatím žádné odkazy k prozkoumání';

  @override
  String get knowledgeGraphEntryLoadError =>
      'Tento záznam se nepodařilo načíst';

  @override
  String get knowledgeGraphEntryNotFound => 'Záznam nebyl nalezen';

  @override
  String get knowledgeGraphError => 'Znalostní graf se nepodařilo načíst';

  @override
  String get knowledgeGraphFilterCategories => 'Kategorie';

  @override
  String get knowledgeGraphFilterRecency => 'Aktuálnost';

  @override
  String get knowledgeGraphFilterRelations => 'Vztahy';

  @override
  String get knowledgeGraphFilters => 'Filtry';

  @override
  String get knowledgeGraphFilterTaskStatus => 'Stav úkolu';

  @override
  String get knowledgeGraphFilterTypes => 'Typy';

  @override
  String get knowledgeGraphForward => 'Vpřed';

  @override
  String get knowledgeGraphLast30Days => 'Posledních 30 dní';

  @override
  String get knowledgeGraphLast7Days => 'Posledních 7 dní';

  @override
  String get knowledgeGraphLast90Days => 'Posledních 90 dní';

  @override
  String knowledgeGraphLinkedSection(int count) {
    return 'PROPOJENO · $count';
  }

  @override
  String get knowledgeGraphMoreBelow => 'Níže je toho víc';

  @override
  String get knowledgeGraphMoreLinks => 'Další propojení';

  @override
  String knowledgeGraphNodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uzlů',
      few: '$count uzly',
      one: '1 uzel',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphNodeTypeAiSummary => 'Souhrn AI';

  @override
  String get knowledgeGraphNodeTypeAudioNote => 'Zvuková poznámka';

  @override
  String get knowledgeGraphNodeTypeChecklist => 'Kontrolní seznam';

  @override
  String get knowledgeGraphNodeTypeChecklistItem =>
      'Položka kontrolního seznamu';

  @override
  String get knowledgeGraphNodeTypeNote => 'Poznámka';

  @override
  String get knowledgeGraphNodeTypePhoto => 'Fotka';

  @override
  String get knowledgeGraphNodeTypeProject => 'Projekt';

  @override
  String get knowledgeGraphNodeTypeRating => 'Hodnocení';

  @override
  String get knowledgeGraphNodeTypeTask => 'Úkol';

  @override
  String get knowledgeGraphOneHop => '1 krok';

  @override
  String get knowledgeGraphOpenDetails => 'Otevřít podrobnosti';

  @override
  String get knowledgeGraphOpenPhoto => 'Zobrazit fotku na celé obrazovce';

  @override
  String knowledgeGraphPhotosSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'FOTOGRAFIE · $count',
      one: 'FOTOGRAFIE · 1',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphRecenter => 'Znovu vystředit';

  @override
  String get knowledgeGraphRecentToOlder => 'Novější → starší';

  @override
  String get knowledgeGraphRelationAiSource => 'Zdroj AI';

  @override
  String get knowledgeGraphRelationAssociation => 'Propojený záznam';

  @override
  String get knowledgeGraphRelationChecklist => 'Kontrolní seznam';

  @override
  String get knowledgeGraphRelationInProject => 'V projektu';

  @override
  String get knowledgeGraphRelationLinkedTask => 'Propojený úkol';

  @override
  String get knowledgeGraphRelationNoteLog => 'Poznámka / záznam';

  @override
  String get knowledgeGraphRelationRating => 'Hodnocení';

  @override
  String get knowledgeGraphSummarySection => 'SOUHRN';

  @override
  String get knowledgeGraphTitle => 'Graf znalostí';

  @override
  String get knowledgeGraphTooltip => 'Prozkoumat odkazy';

  @override
  String get knowledgeGraphTopologyOverview => 'Přehled topologie';

  @override
  String get knowledgeGraphTwoHops => '2 kroky';

  @override
  String get knowledgeGraphViewConnections => 'Spojení';

  @override
  String get knowledgeGraphViewGraph => 'Graf';

  @override
  String knowledgeGraphWalkHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uzlů',
      few: '$count uzly',
      one: '1 uzel',
    );
    return 'Klepni na uzel a přejdi dál · $_temp0';
  }

  @override
  String get linkBlocksCycleErrorMessage =>
      'Tím by vznikl blokující cyklus — vyber jiný úkol.';

  @override
  String linkCreatedMessage(String relation, String title) {
    return '$relation: $title';
  }

  @override
  String get linkCreatedUndo => 'Zpět';

  @override
  String get linkCreateFailedMessage =>
      'Propojení se nepodařilo vytvořit. Zkus to prosím znovu.';

  @override
  String get linkedTaskImageBadge => 'Z propojené úlohy';

  @override
  String get linkedTasksAdd => 'Přidat propojený úkol';

  @override
  String get linkedTasksAddHint => 'Pojmenuj nový úkol, nebo nějaký najdi';

  @override
  String get linkedTasksAddTitle => 'O jaký úkol jde?';

  @override
  String linkedTasksAlreadyLinked(String relation) {
    return 'Už propojeno · $relation';
  }

  @override
  String get linkedTasksCreated => 'Vytvořeno a propojeno';

  @override
  String linkedTasksCreateNamed(String title) {
    return 'Vytvořit „$title“';
  }

  @override
  String get linkedTasksEdit => 'Upravit propojené úkoly';

  @override
  String get linkedTasksLinked => 'Propojeno';

  @override
  String get linkedTasksLinkHeading => 'Propojit existující';

  @override
  String get linkedTasksMoreRelations => 'Více…';

  @override
  String get linkedTasksOrLinkHeading => 'Nebo propojit existující';

  @override
  String get linkedTasksRelationQuestion => 'Jak spolu souvisí?';

  @override
  String get linkedTasksRemove => 'Odebrat propojení';

  @override
  String get linkedTasksRemoved => 'Propojení odebráno';

  @override
  String linkedTasksShowAll(int count) {
    return 'Zobrazit všech $count';
  }

  @override
  String get linkedTasksTitle => 'Propojené úkoly';

  @override
  String get linkPhraseBasic => 'Související';

  @override
  String get linkPhraseBlocksInverse => 'Blokováno';

  @override
  String get linkPhraseBlocksPrimary => 'Blokuje';

  @override
  String get linkPhraseDuplicatesInverse => 'Duplikováno';

  @override
  String get linkPhraseDuplicatesPrimary => 'Duplikuje';

  @override
  String get linkPhraseFixesInverse => 'Opraveno';

  @override
  String get linkPhraseFixesPrimary => 'Opravuje';

  @override
  String get linkPhraseFollowsUpInverse => 'Navazující';

  @override
  String get linkPhraseFollowsUpPrimary => 'Navazuje na';

  @override
  String get linkPhraseSupersedesInverse => 'Nahrazeno';

  @override
  String get linkPhraseSupersedesPrimary => 'Nahrazuje';

  @override
  String get linkSentenceBasic => 'Jen spolu souvisejí';

  @override
  String get linkSentenceBlocksInverse => 'Musí být hotový před tímto úkolem';

  @override
  String get linkSentenceBlocksPrimary => 'Tento úkol musí být hotový před ním';

  @override
  String get linkSentenceDuplicatesInverse => 'Je duplikátem tohoto úkolu';

  @override
  String get linkSentenceDuplicatesPrimary => 'Tento úkol je jeho duplikátem';

  @override
  String get linkSentenceFixesInverse => 'Opravuje tento úkol';

  @override
  String get linkSentenceFixesPrimary => 'Tento úkol ho opravuje';

  @override
  String get linkSentenceFollowsUpInverse => 'Navazuje na tento úkol';

  @override
  String get linkSentenceFollowsUpPrimary => 'Tento úkol navazuje na něj';

  @override
  String get linkSentenceSupersedesInverse => 'Nahrazuje tento úkol';

  @override
  String get linkSentenceSupersedesPrimary => 'Tento úkol ho nahrazuje';

  @override
  String linkSummaryBasic(Object target) {
    return 'Tento úkol souvisí s $target';
  }

  @override
  String linkSummaryBlocksInverse(Object target) {
    return 'Tento úkol je blokován úkolem $target';
  }

  @override
  String linkSummaryBlocksPrimary(Object target) {
    return 'Tento úkol blokuje $target';
  }

  @override
  String linkSummaryDuplicatesInverse(Object target) {
    return 'Tento úkol je duplikován úkolem $target';
  }

  @override
  String linkSummaryDuplicatesPrimary(Object target) {
    return 'Tento úkol duplikuje $target';
  }

  @override
  String linkSummaryFixesInverse(Object target) {
    return 'Tento úkol je řešen úkolem $target';
  }

  @override
  String linkSummaryFixesPrimary(Object target) {
    return 'Tento úkol řeší $target';
  }

  @override
  String linkSummaryFollowsUpInverse(Object target) {
    return 'Tento úkol má navazující úkol $target';
  }

  @override
  String linkSummaryFollowsUpPrimary(Object target) {
    return 'Tento úkol navazuje na $target';
  }

  @override
  String get linkSummaryNewTaskBasic => 'Tento úkol souvisí s novým úkolem';

  @override
  String get linkSummaryNewTaskBlocksInverse => 'Nový úkol blokuje tento úkol';

  @override
  String get linkSummaryNewTaskBlocksPrimary => 'Tento úkol blokuje nový úkol';

  @override
  String get linkSummaryNewTaskDuplicatesInverse =>
      'Nový úkol duplikuje tento úkol';

  @override
  String get linkSummaryNewTaskDuplicatesPrimary =>
      'Tento úkol duplikuje nový úkol';

  @override
  String get linkSummaryNewTaskFixesInverse => 'Nový úkol řeší tento úkol';

  @override
  String get linkSummaryNewTaskFixesPrimary => 'Tento úkol řeší nový úkol';

  @override
  String get linkSummaryNewTaskFollowsUpInverse =>
      'Nový úkol navazuje na tento úkol';

  @override
  String get linkSummaryNewTaskFollowsUpPrimary =>
      'Tento úkol navazuje na nový úkol';

  @override
  String get linkSummaryNewTaskSupersedesInverse =>
      'Nový úkol nahrazuje tento úkol';

  @override
  String get linkSummaryNewTaskSupersedesPrimary =>
      'Tento úkol nahrazuje nový úkol';

  @override
  String linkSummarySupersedesInverse(Object target) {
    return 'Tento úkol je nahrazen úkolem $target';
  }

  @override
  String linkSummarySupersedesPrimary(Object target) {
    return 'Tento úkol nahrazuje $target';
  }

  @override
  String listenEpisodeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString epizod',
      few: '$countString epizody',
      one: '1 epizoda',
    );
    return '$_temp0';
  }

  @override
  String get listenOpenInSpotify => 'Otevřít ve Spotify';

  @override
  String listenPlayedFor(String duration) {
    return 'Přehráváno $duration';
  }

  @override
  String listenSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString skladeb',
      few: '$countString skladby',
      one: '1 skladba',
    );
    return '$_temp0';
  }

  @override
  String get listPaneHideTooltip => 'Skrýt seznam';

  @override
  String get listPaneShowTooltip => 'Zobrazit seznam';

  @override
  String get lockdownMenuActiveHeader => 'Omezeno';

  @override
  String get lockdownMenuClear => 'Zrušit omezení';

  @override
  String get lockdownMenuHeader => 'Omezit na kategorii';

  @override
  String get lockdownMenuNoCategories => 'Zatím žádné kategorie';

  @override
  String get lockdownMenuSemanticsLabel => 'Nabídka omezení';

  @override
  String get logbookEmptyHint =>
      'Vytvoř svůj první záznam a začni si psát deník.';

  @override
  String get logbookEmptyTitle => 'Tvůj deník je prázdný';

  @override
  String get logbookNewEntriesHint => 'Nové záznamy se otevřou tady.';

  @override
  String get logbookNoMatchesHint =>
      'Uprav hledání nebo filtry, abys viděl víc.';

  @override
  String get logbookNoMatchesTitle => 'Žádné záznamy neodpovídají';

  @override
  String get loggingDomainAgentRuntime => 'Běh agentů';

  @override
  String get loggingDomainAgentWorkflow => 'Pracovní postup agentů';

  @override
  String get loggingDomainAi => 'AI';

  @override
  String get loggingDomainCalendar => 'Kalendář a čas';

  @override
  String get loggingDomainChat => 'Chat';

  @override
  String get loggingDomainDailyOs => 'Daily OS';

  @override
  String get loggingDomainDatabase => 'Databáze';

  @override
  String get loggingDomainGeneral => 'Obecné';

  @override
  String get loggingDomainHabits => 'Návyky';

  @override
  String get loggingDomainHealth => 'Zdraví';

  @override
  String get loggingDomainLabels => 'Štítky';

  @override
  String get loggingDomainLocation => 'Poloha';

  @override
  String get loggingDomainNavigation => 'Navigace';

  @override
  String get loggingDomainNotifications => 'Oznámení';

  @override
  String get loggingDomainOnboarding => 'Onboarding a FTUE';

  @override
  String get loggingDomainPersistence => 'Perzistence';

  @override
  String get loggingDomainRatings => 'Hodnocení';

  @override
  String get loggingDomainScreenshots => 'Snímky obrazovky';

  @override
  String get loggingDomainSettings => 'Nastavení';

  @override
  String get loggingDomainSpeech => 'Řeč a zvuk';

  @override
  String get loggingDomainSync => 'Synchronizace';

  @override
  String get loggingDomainTasks => 'Úkoly a seznamy';

  @override
  String get loggingDomainTheming => 'Motivy';

  @override
  String get loggingDomainWhatsNew => 'Novinky';

  @override
  String get maintenanceCheckIntegrity => 'Zkontrolovat integritu databáze';

  @override
  String get maintenanceCheckIntegrityDescription =>
      'Ověř, že jsou soubory databáze v pořádku';

  @override
  String maintenanceCheckIntegrityFailed(String databases) {
    return 'Nalezeny problémy v: $databases.';
  }

  @override
  String maintenanceCheckIntegrityOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Všech $count databází je v pořádku.',
      few: 'Všechny $count databáze jsou v pořádku.',
      one: 'Databáze je v pořádku.',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfill => 'Hloubkové doplnění';

  @override
  String maintenanceDeepBackfillComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count záznamů uvedeno pro tvá další zařízení',
      few: '$count záznamy uvedeny pro tvá další zařízení',
      one: '1 záznam uveden pro tvá další zařízení',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfillConfirm => 'Ano, spustit';

  @override
  String get maintenanceDeepBackfillDescription =>
      'Porovnej všechny záznamy se svými dalšími zařízeními a doplň mezery';

  @override
  String get maintenanceDeepBackfillMessage =>
      'Tím se tvým dalším zařízením pošle seznam všech záznamů na tomto zařízení, včetně smazaných. Každé ho porovná se svými záznamy, vyžádá si, co mu chybí, a pošle zpět, co chybí tomuto zařízení. Tvá další zařízení musí být online, aby mohla odpovědět.';

  @override
  String maintenanceDeepBackfillProgress(int advertised, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total záznamů',
      one: '1 záznamu',
    );
    return 'Uvedeno $advertised z $_temp0';
  }

  @override
  String get maintenanceDeleteAgentDb => 'Smazat databázi agentů';

  @override
  String get maintenanceDeleteAgentDbDescription =>
      'Smazat databázi agentů a restartovat aplikaci';

  @override
  String get maintenanceDeleteDatabaseConfirm => 'Ano, smazat databázi';

  @override
  String maintenanceDeleteDatabaseQuestion(String databaseName) {
    return 'Opravdu chceš smazat databázi $databaseName?';
  }

  @override
  String get maintenanceDeleteEditorDb => 'Smazat databázi editoru';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Smazat databázi konceptů editoru';

  @override
  String get maintenanceDeleteSyncDb => 'Smazat synchronizační databázi';

  @override
  String get maintenanceDeleteSyncDbDescription =>
      'Smazat synchronizační databázi';

  @override
  String get maintenanceGenerateEmbeddings => 'Generovat vektory';

  @override
  String get maintenanceGenerateEmbeddingsCategories => 'Kategorie';

  @override
  String get maintenanceGenerateEmbeddingsConfirm => 'Ano, generovat';

  @override
  String get maintenanceGenerateEmbeddingsDescription =>
      'Generovat vektory pro záznamy ve vybraných kategoriích';

  @override
  String maintenanceGenerateEmbeddingsProgress(
    int processed,
    int total,
    int embedded,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      embedded,
      locale: localeName,
      other: '$embedded vektorů vloženo',
      few: '$embedded vektory vloženy',
      one: '1 vektor vložen',
    );
    String _temp1 = intl.Intl.pluralLogic(
      embedded,
      locale: localeName,
      other: '$embedded vektorů vloženo',
      few: '$embedded vektory vloženy',
      one: '1 vektor vložen',
    );
    String _temp2 = intl.Intl.pluralLogic(
      embedded,
      locale: localeName,
      other: '$embedded vektorů vloženo',
      few: '$embedded vektory vloženy',
      one: '1 vektor vložen',
    );
    String _temp3 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$processed / $total záznamů ($_temp0)',
      few: '$processed / $total záznamy ($_temp1)',
      one: '$processed / $total záznam ($_temp2)',
    );
    return '$_temp3';
  }

  @override
  String get maintenancePopulatePhaseAgentEntities =>
      'Zpracování entit agentů...';

  @override
  String get maintenancePopulatePhaseAgentLinks =>
      'Zpracování propojení agentů...';

  @override
  String get maintenancePopulatePhaseJournal => 'Zpracování záznamů deníku...';

  @override
  String get maintenancePopulatePhaseLinks => 'Zpracování propojení záznamů...';

  @override
  String get maintenancePopulateSequenceLog =>
      'Naplnit protokol synchronizační sekvence';

  @override
  String maintenancePopulateSequenceLogComplete(int count) {
    return '$count záznamů indexováno';
  }

  @override
  String get maintenancePopulateSequenceLogConfirm => 'Ano, naplnit';

  @override
  String get maintenancePopulateSequenceLogDescription =>
      'Indexovat existující položky pro podporu doplňování';

  @override
  String get maintenancePopulateSequenceLogMessage =>
      'Toto prohledá všechny záznamy deníku a přidá je do protokolu synchronizační sekvence. To umožní zpětné zpracování odpovědí pro záznamy vytvořené před přidáním této funkce.';

  @override
  String get maintenancePurgeDeleted => 'Vyčistit smazané položky';

  @override
  String get maintenancePurgeDeletedConfirm => 'Ano, vyčistit všechny';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Vymazat všechny smazané položky trvale';

  @override
  String get maintenancePurgeDeletedMessage =>
      'Jste si jistý, že chcete vymazat všechny smazané položky? Tuto akci nelze vzít zpět.';

  @override
  String get maintenancePurgeSentOutbox =>
      'Vyčistit staré odeslané položky odchozí pošty';

  @override
  String get maintenancePurgeSentOutboxConfirm => 'Ano, vyčistit';

  @override
  String get maintenancePurgeSentOutboxDescription =>
      'Smazat řádky odchozí pošty odeslané před více než 7 dny a uvolnit místo na disku';

  @override
  String get maintenancePurgeSentOutboxQuestion =>
      'Vyčistit položky odchozí pošty odeslané před více než 7 dny? Tato akce smaže již odeslané řádky po blocích a spustí VACUUM pro uvolnění místa na disku. Čekající a chybové položky zůstanou zachovány.';

  @override
  String get maintenanceRecreateFts5 => 'Znovu vytvořit index plného textu';

  @override
  String get maintenanceRecreateFts5Confirm => 'Ano, znovu vytvořit index';

  @override
  String get maintenanceRecreateFts5Description =>
      'Znovu vytvořit index fulltextového vyhledávání';

  @override
  String get maintenanceRecreateFts5Message =>
      'Opravdu chcete znovu vytvořit index fulltextového vyhledávání? Toto může chvíli trvat.';

  @override
  String get maintenanceRepairScreenshotPaths =>
      'Opravit úložiště snímků obrazovky';

  @override
  String get maintenanceRepairScreenshotPathsDescription =>
      'Přesune snímky obrazovky uložené staršími verzemi do správné složky, aby je analýza obrázků pomocí AI mohla načíst.';

  @override
  String maintenanceRepairScreenshotPathsResult(
    int repaired,
    int missing,
    int conflicts,
    int failed,
  ) {
    return 'Oprava snímků obrazovky dokončena: opraveno $repaired, chybí $missing, konflikty $conflicts, selhalo $failed.';
  }

  @override
  String get maintenanceRestoreMissingSleep => 'Obnovit chybějící spánek';

  @override
  String get maintenanceRestoreMissingSleepDescription =>
      'Doplní lehký spánek z minulých nocí, který starší verze vynechávala z grafu Spánek.';

  @override
  String maintenanceRestoreMissingSleepResult(
    int created,
    int scanned,
    int failed,
  ) {
    return 'Spánek obnoven: $created doplněno z $scanned zkontrolovaných, $failed selhalo.';
  }

  @override
  String get maintenanceReSync => 'Historie zpráv';

  @override
  String get maintenanceReSyncAgentEntities => 'Entity agentů';

  @override
  String get maintenanceReSyncAgentLinks => 'Vazby agentů';

  @override
  String get maintenanceReSyncCompleteDescription =>
      'Tvoje ostatní zařízení je obdrží, jakmile se synchronizace dožene.';

  @override
  String get maintenanceReSyncCompleteTitle => 'Zprávy zařazeny do fronty';

  @override
  String get maintenanceReSyncCustom => 'Vlastní';

  @override
  String get maintenanceReSyncDescription =>
      'Zařadit zprávy do fronty pro ostatní zařízení';

  @override
  String get maintenanceReSyncEntityTypes => 'Typy entit';

  @override
  String get maintenanceReSyncEverything => 'Vše';

  @override
  String get maintenanceReSyncFailed =>
      'Zprávy se nepodařilo zařadit do fronty. Zkus to znovu.';

  @override
  String get maintenanceReSyncInvalidRange => 'Začátek musí být před koncem';

  @override
  String get maintenanceReSyncJournalEntities => 'Záznamy v deníku';

  @override
  String get maintenanceReSyncLast30Days => 'Posledních 30 dní';

  @override
  String maintenanceReSyncPartialDescription(int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other:
          '$failed položek se nepodařilo zařadit. Zkus znovu jen tyto položky.',
      few:
          '$failed položky se nepodařilo zařadit. Zkus znovu jen tyto položky.',
      one: '1 položku se nepodařilo zařadit. Zkus znovu jen tuto položku.',
    );
    return '$_temp0';
  }

  @override
  String maintenanceReSyncPartialTitle(int succeeded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total zpráv',
      one: '1 zprávy',
    );
    return 'Zařazeno $succeeded z $_temp0';
  }

  @override
  String get maintenanceReSyncRetryFailed => 'Zkusit znovu neúspěšné položky';

  @override
  String get maintenanceReSyncSelectAtLeastOne =>
      'Vyber alespoň jeden typ entity';

  @override
  String get maintenanceReSyncSending => 'Připravuji zprávy';

  @override
  String get maintenanceReSyncStart => 'Spustit';

  @override
  String get maintenanceSyncDefinitions =>
      'Synchronizovat měřitelné údaje, dashboardy, návyky, kategorie, AI nastavení';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Synchronizovat měřitelné údaje, dashboardy, návyky, kategorie a AI nastavení';

  @override
  String markdownRemoteImageBlocked(String host) {
    return 'Obrázek z $host nebyl načten';
  }

  @override
  String get matrixStatsConflicts => 'Konflikty';

  @override
  String get matrixStatsCopyDiagnostics => 'Kopírovat diagnostiku';

  @override
  String get matrixStatsCopyDiagnosticsTooltip =>
      'Kopírovat diagnostiku synchronizace do schránky';

  @override
  String get matrixStatsDbApplied => 'Aplikováno do databáze';

  @override
  String get matrixStatsDbApply => 'Aplikace do databáze';

  @override
  String get matrixStatsDbIgnoredVectorClock =>
      'Ignorováno databází (VectorClock)';

  @override
  String get matrixStatsDbMissingBase => 'Chybí základ databáze';

  @override
  String matrixStatsDbMissingBaseValue(Object count) {
    return 'Chybí základ databáze: $count';
  }

  @override
  String get matrixStatsDiagnostics => 'Diagnostika';

  @override
  String matrixStatsDroppedByType(Object type) {
    return 'Zahozeno ($type)';
  }

  @override
  String get matrixStatsEntryLinkNoops => 'Prázdné operace EntryLink';

  @override
  String get matrixStatsForceRescan => 'Vynutit nové skenování';

  @override
  String get matrixStatsForceRescanTooltip =>
      'Vynutit nové skenování a dohnání nyní';

  @override
  String get matrixStatsLastIgnored => 'Naposledy ignorováno:';

  @override
  String get matrixStatsLegendTooltip =>
      'Legenda:\n• dbApplied = zapsané řádky databáze\n• dbIgnoredByVectorClock = starší nebo stejné příchozí údaje ignorované databází\n• conflictsCreated = zaznamenané souběžné vektorové hodiny\n• dbMissingBase = přeskočeno při čekání na chybějící závislost\n• dbEntryLinkNoop = propojení už existuje, nic se nezapsalo\n• droppedByType.<type> = zahozené zprávy podle typu po opakováních nebo ignorování starších zpráv\n• queueActive = příchozí události čekající na použití\n• signalConnectivity = podněty k synchronizaci po obnovení připojení';

  @override
  String get matrixStatsQueueActive => 'Fronta (aktivní)';

  @override
  String get matrixStatsRefresh => 'Obnovit';

  @override
  String get matrixStatsRefreshDiagnosticsTooltip => 'Obnovit diagnostiku';

  @override
  String get matrixStatsRetryNow => 'Zkusit znovu';

  @override
  String get matrixStatsRetryNowTooltip => 'Zkusit nyní znovu čekající selhání';

  @override
  String get matrixStatsSignals => 'Signály';

  @override
  String get matrixStatsSignalsConnectivity => 'Signály (připojení)';

  @override
  String get matrixStatsTopKpis => 'Hlavní ukazatele';

  @override
  String get measurableChoiceNotFound => 'Odstraněná volba';

  @override
  String get measurableDeleteConfirm => 'Ano, smazat tuto měřitelnou veličinu';

  @override
  String get measurableDeleteQuestion =>
      'Chceš tento měřitelný datový typ smazat?';

  @override
  String get measurableNotFound => 'Měřitelný typ nenalezen';

  @override
  String get measurementChoicePrompt => 'Vyber jednu';

  @override
  String measurementChoiceSelectSemantic(String title) {
    return 'Vybrat $title';
  }

  @override
  String get measurementCommentHint => 'Přidat poznámku (volitelné)';

  @override
  String get measurementCommentSemantic => 'Poznámka, volitelná';

  @override
  String measurementObservedAtChangeSemantic(String dateTime) {
    return 'Naměřeno $dateTime. Změnit datum a čas.';
  }

  @override
  String get measurementQuickAddLabel => 'Rychlé zapsání';

  @override
  String measurementQuickLogSemantic(String value) {
    return 'Okamžitě zapsat $value';
  }

  @override
  String get measurementSaveError =>
      'Měření se nepodařilo uložit. Zkus to znovu.';

  @override
  String get measurementSetObservedAtNowSemantic =>
      'Nastavit datum a čas měření na teď';

  @override
  String get measurementTimeLabel => 'Čas';

  @override
  String measurementValueSemantic(String measurable) {
    return 'Hodnota pro $measurable';
  }

  @override
  String get mediaShowInFileExplorerAction => 'Zobrazit v Průzkumníku souborů';

  @override
  String get mediaShowInFilesAction => 'Zobrazit v Souborech';

  @override
  String get mediaShowInFinderAction => 'Zobrazit ve Finderu';

  @override
  String get medicationChoose => 'Vybrat v Apple Zdraví';

  @override
  String get medicationDose => 'Obvyklá denní dávka';

  @override
  String get medicationFailed =>
      'Léky se nepodařilo načíst. Zkus to prosím znovu.';

  @override
  String get medicationHelp =>
      'Vyber léky, kterých se návyk týká, a nastav obvyklou dávku. Návyk se odškrtne, až budou ten den užity všechny.';

  @override
  String get medicationNone =>
      'Lotti zatím žádné léky nevidí. V Apple Zdraví vyber, které může číst.';

  @override
  String get medicationTitle => 'Léky z Apple Zdraví';

  @override
  String get modalityAudioDescription => 'Schopnosti zpracování zvuku';

  @override
  String get modalityAudioName => 'Audio';

  @override
  String get modalityImageDescription => 'Schopnosti zpracování obrazu';

  @override
  String get modalityImageName => 'Obraz';

  @override
  String get modalityTextDescription => 'Textový obsah a zpracování';

  @override
  String get modalityTextName => 'Text';

  @override
  String get modelAddPageTitle => 'Přidat model';

  @override
  String get modelChoiceAnswerer => 'Kdo odpovídá?';

  @override
  String modelChoiceAnswers(String model) {
    return '$model odpovídá';
  }

  @override
  String get modelChoiceInTheCloud => 'V cloudu';

  @override
  String get modelChoiceOnThisDevice => 'Na tomto zařízení';

  @override
  String get modelChoiceRunsHere => 'běží na tomto zařízení';

  @override
  String modelChoiceSentTo(String provider) {
    return 'posílá se do $provider';
  }

  @override
  String get modelChoiceUsual => 'tvůj obvyklý model';

  @override
  String get modelChoiceWriter => 'Kdo to napíše?';

  @override
  String get modelEditBackTooltip => 'Zpět';

  @override
  String get modelEditDescriptionHint => 'Popiš tento model';

  @override
  String get modelEditDescriptionLabel => 'Popis';

  @override
  String get modelEditDisplayNameHint => 'Přívětivý název pro tento model';

  @override
  String get modelEditDisplayNameLabel => 'Zobrazované jméno';

  @override
  String get modelEditFunctionCallingDescription =>
      'Tento model podporuje volání funkcí a nástrojů.';

  @override
  String get modelEditFunctionCallingLabel => 'Volání funkcí';

  @override
  String get modelEditGeminiThinkingModeLabel => 'Režim uvažování Gemini';

  @override
  String get modelEditInputModalitiesHint => 'Vyber vstupní typy';

  @override
  String get modelEditInputModalitiesLabel => 'Vstupní modality';

  @override
  String get modelEditLoadError => 'Nepodařilo se načíst konfiguraci modelu';

  @override
  String get modelEditMaxTokensHint =>
      'Volitelné — ponech prázdné pro neomezeno';

  @override
  String get modelEditMaxTokensLabel => 'Maximální počet completion tokenů';

  @override
  String get modelEditModalityNoneSelected => 'Nic nevybráno';

  @override
  String get modelEditOutputModalitiesHint => 'Vyber výstupní typy';

  @override
  String get modelEditOutputModalitiesLabel => 'Výstupní modality';

  @override
  String get modelEditPageTitle => 'Upravit model';

  @override
  String get modelEditProviderHint => 'Vyber poskytovatele';

  @override
  String get modelEditProviderLabel => 'Poskytovatel';

  @override
  String get modelEditProviderModelIdHint => 'např. gpt-4-turbo';

  @override
  String get modelEditProviderModelIdLabel => 'ID modelu u poskytovatele';

  @override
  String get modelEditReasoningDescription =>
      'Tento model umí před odpovědí přemýšlet. U podporovaných modelů se míra přemýšlení nastavuje v profilu.';

  @override
  String get modelEditReasoningLabel => 'Umí přemýšlet';

  @override
  String get modelEditSectionCapabilities => 'Schopnosti';

  @override
  String get modelEditSectionIdentity => 'Identita';

  @override
  String modelManagementSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modelů vybráno',
      one: '1 model vybrán',
    );
    return '$_temp0';
  }

  @override
  String get momentAnswerHint => 'Nespěchej';

  @override
  String get momentAnswerLabel => 'Tvoje odpověď';

  @override
  String get momentAnswerNotSaved => 'Tvoje odpověď není uložená.';

  @override
  String get momentAnswerSave => 'Uložit záznam';

  @override
  String momentMissingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count osob se nepodařilo přidat',
      few: '$count osoby se nepodařilo přidat',
      one: '1 osobu se nepodařilo přidat',
    );
    return '$_temp0';
  }

  @override
  String momentMissingPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotek nebo videí se nepodařilo přidat',
      few: '$count fotky nebo videa se nepodařilo přidat',
      one: '1 fotku nebo video se nepodařilo přidat',
    );
    return '$_temp0';
  }

  @override
  String momentNoteMood(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'veryUnpleasant': 'velmi nepříjemná',
        'unpleasant': 'nepříjemná',
        'slightlyUnpleasant': 'mírně nepříjemná',
        'slightlyPleasant': 'mírně příjemná',
        'pleasant': 'příjemná',
        'veryPleasant': 'velmi příjemná',
        'other': 'neutrální',
      },
    );
    return 'Nálada: $_temp0';
  }

  @override
  String momentNotePlace(String places) {
    return 'Místo: $places';
  }

  @override
  String get momentNotesLabel => 'Chceš něco dodat?';

  @override
  String momentNoteSteps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString kroků',
      few: '$countString kroky',
      one: '1 krok',
    );
    return '$_temp0';
  }

  @override
  String momentNoteWith(String names) {
    return 'S kým: $names';
  }

  @override
  String get momentNoteWorkout => 'Cvičení';

  @override
  String get momentNotSaved => 'Koncept není uložený.';

  @override
  String momentPhotoRemove(int number) {
    return 'Vynechat fotku $number';
  }

  @override
  String get momentPick => 'Vybrat okamžik';

  @override
  String get momentPickFailed => 'Návrhy se nepodařilo otevřít';

  @override
  String get momentPickHint =>
      'Z návrhů deníku od Applu. Lotti vidí jen to, co vybereš.';

  @override
  String get momentPicturesTitle => 'Fotky a videa';

  @override
  String get momentPlaceOnMap => 'Místo na mapě';

  @override
  String get momentPlaceRemove => 'Vynechat místo';

  @override
  String get momentQuestionTitle => 'Otázka pro tebe';

  @override
  String get momentReopen => 'Znovu otevřít';

  @override
  String momentSaving(int number, int total) {
    return 'Přidávání $number z $total';
  }

  @override
  String momentVideoRemove(int number) {
    return 'Vynechat video $number';
  }

  @override
  String get momentWhoIsComing => 'Kdo přijde?';

  @override
  String get multiSelectAddButton => 'Přidat';

  @override
  String multiSelectAddButtonWithCount(int count) {
    return 'Přidat ($count)';
  }

  @override
  String get multiSelectNoItemsFound => 'Žádné položky nenalezeny';

  @override
  String get navSidebarCloseLabel => 'Zavřít navigaci';

  @override
  String get navSidebarManualBrowserHint => 'Otevře se v prohlížeči';

  @override
  String get navSidebarManualLabel => 'Příručka';

  @override
  String get navSidebarOpenLabel => 'Otevřít navigaci';

  @override
  String get navSidebarRecentsClear => 'Vymazat';

  @override
  String get navSidebarRecentsClearSemantics => 'Vymazat nedávná hledání';

  @override
  String navSidebarRecentSearchSemantics(String destination, String query) {
    return 'Hledat $query v sekci $destination';
  }

  @override
  String get navSidebarRecentsTitle => 'Nedávné';

  @override
  String get navTabTitleCalendar => 'DailyOS';

  @override
  String get navTabTitleEvents => 'Události';

  @override
  String get navTabTitleGoals => 'Cíle';

  @override
  String get navTabTitleHabits => 'Zvyky';

  @override
  String get navTabTitleInsights => 'Přehledy';

  @override
  String get navTabTitleJournal => 'Zápisník';

  @override
  String get navTabTitlePeople => 'Lidé';

  @override
  String get navTabTitleProjects => 'Projekty';

  @override
  String get navTabTitleSettings => 'Nastavení';

  @override
  String get navTabTitleTasks => 'Úkoly';

  @override
  String get nestedAiResponsesLoadFailed =>
      'Výsledky AI k tomuto záznamu se nenačetly.';

  @override
  String get noDefaultLanguage => 'Žádný výchozí jazyk';

  @override
  String get noTasksFound => 'Nebyly nalezeny žádné úkoly';

  @override
  String get noTasksToLink => 'Žádné dostupné úkoly k propojení';

  @override
  String get notificationBellEmptySemantics =>
      'Oznámení, žádná nepřečtená upozornění';

  @override
  String get notificationBellTooltip => 'Oznámení';

  @override
  String notificationBellUnseenSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oznámení, $count nepřečtených upozornění',
      few: 'Oznámení, $count nepřečtená upozornění',
      one: 'Oznámení, 1 nepřečtené upozornění',
    );
    return '$_temp0';
  }

  @override
  String get notificationBellVoiceNotesSemantics =>
      'Oznámení, čekají hlasové poznámky';

  @override
  String get notificationChannelRemindersDescription =>
      'Připomenutí kontaktu, připomenutí návyků a upozornění z Lotti.';

  @override
  String get notificationChannelRemindersName => 'Připomenutí';

  @override
  String get notificationInboxDismiss => 'Zavřít oznámení';

  @override
  String get notificationInboxEmpty => 'Máš všechno přečtené.';

  @override
  String get notificationInboxError => 'Oznámení se nepodařilo načíst.';

  @override
  String get notificationInboxTitle => 'Oznámení';

  @override
  String get notificationSuggestionAttentionBodyFallback =>
      'Otevři úkol a zkontroluj jej.';

  @override
  String notificationSuggestionAttentionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count návrhů potřebuje tvou pozornost',
      few: '$count návrhy potřebují tvou pozornost',
      one: '1 návrh potřebuje tvou pozornost',
    );
    return '$_temp0';
  }

  @override
  String get nudgeBannerDismissForDay => 'Skrýt na dnešek';

  @override
  String nudgeBannerDockPageLabel(int index, int count) {
    return 'Zobrazit banner $index z $count';
  }

  @override
  String get nudgeBannerRateLabel => 'Ohodnotit';

  @override
  String get nudgeBannerRateTooltip => 'Ohodnotit tento banner';

  @override
  String get nudgeBannerRatingSkip => 'Přeskočit';

  @override
  String get nudgeBannerRatingTitle => 'Jaký byl tento banner?';

  @override
  String get nudgeBannerSnoozeEightHours => '8 hodin';

  @override
  String get nudgeBannerSnoozeLabel => 'Odložit';

  @override
  String get nudgeBannerSnoozeOneHour => '1 hodina';

  @override
  String get nudgeBannerSnoozePrompt => 'Kdy se má znovu zobrazit?';

  @override
  String get nudgeBannerSnoozeSixHours => '6 hodin';

  @override
  String get nudgeBannerSnoozeThreeHours => '3 hodiny';

  @override
  String get nudgeBannerSnoozeTitle => 'Odložit banner';

  @override
  String get onboardingApiKeyConnecting => 'Připojuji…';

  @override
  String get onboardingApiKeyEnterKeyHint =>
      'Zadej platný klíč pro pokračování.';

  @override
  String get onboardingApiKeyError =>
      'Připojení selhalo. Zkontroluj klíč a zkus to znovu.';

  @override
  String get onboardingApiKeyField => 'API klíč';

  @override
  String get onboardingApiKeyGetKeyAt => 'Klíč získáš na';

  @override
  String get onboardingApiKeyHide => 'Skrýt klíč';

  @override
  String get onboardingApiKeyInvalid =>
      'Tento klíč byl odmítnut. Zkontroluj ho a vlož ho znovu.';

  @override
  String get onboardingApiKeyLocalNote =>
      'Běží na tvém zařízení – klíč není potřeba.';

  @override
  String get onboardingApiKeyLocalTitle => 'Najdu ho ve tvém zařízení.';

  @override
  String get onboardingApiKeyNoKeyHelp =>
      'Poprvé tady? Přihlas se, vytvoř API klíč a vlož ho – zdarma na začátek.';

  @override
  String get onboardingApiKeyProviderCaption => 'Tvůj poskytovatel';

  @override
  String get onboardingApiKeyReveal => 'Zobrazit klíč';

  @override
  String get onboardingApiKeyTitle => 'Vlož svůj API klíč';

  @override
  String onboardingApiKeyUnreachable(String providerName) {
    return 'Nepodařilo se spojit s $providerName. Zkontroluj klíč nebo připojení a zkus to znovu.';
  }

  @override
  String get onboardingApiKeyVerifiedText => 'Pokračuj a já všechno nastavím.';

  @override
  String get onboardingApiKeyVerifiedTitle => 'Funguje to';

  @override
  String get onboardingApiKeyVerifying => 'Ověřuji…';

  @override
  String get onboardingCaptureThinking => 'Měním tvá slova v úkol…';

  @override
  String get onboardingCategoryAddOwn => 'Přidat vlastní';

  @override
  String get onboardingCategoryContinue => 'Pokračovat';

  @override
  String get onboardingCategoryExplanation =>
      'Každá oblast života má vlastní prostor.';

  @override
  String get onboardingCategoryFamily => 'Rodina';

  @override
  String get onboardingCategoryFitness => 'Fitness';

  @override
  String get onboardingCategoryFriends => 'Přátelé';

  @override
  String get onboardingCategoryPickOne =>
      'Pro pokračování vyber aspoň jednu oblast.';

  @override
  String get onboardingCategoryResolution => 'Dát si předsevzetí';

  @override
  String get onboardingCategoryTitle => 'Kde má tvoje AI pracovat?';

  @override
  String get onboardingCategoryWhy => 'Proč oblasti?';

  @override
  String onboardingCategoryWhyDetail(String provider) {
    return 'Každá oblast může používat vlastní AI. $provider bude pohánět oblasti, které zde vybereš — později můžeš různým oblastem přiřadit různé AI.';
  }

  @override
  String get onboardingCategoryWork => 'Práce';

  @override
  String get onboardingCompanionGreeting => 'Ahoj, já jsem Lotti.';

  @override
  String get onboardingCompanionOneKey =>
      'Řekni mi, co máš na mysli, a udělám z toho plán. Stačí mi jeden klíč.';

  @override
  String onboardingConnectContinueWith(String provider) {
    return 'Pokračovat s $provider';
  }

  @override
  String get onboardingConnectGeminiName => 'Gemini';

  @override
  String get onboardingConnectGeminiTagline => 'Spojené státy';

  @override
  String get onboardingConnectGuide =>
      'Doporučuji Mistral: s jeho jediným klíčem umím přemýšlet, přepisovat, co říkáš, a předčítat ti.';

  @override
  String get onboardingConnectHideOtherProviders => 'Skrýt další poskytovatele';

  @override
  String get onboardingConnectKeyNote =>
      'Klíč je něco jako heslo ke službě AI.';

  @override
  String get onboardingConnectMistralName => 'Mistral';

  @override
  String get onboardingConnectMistralPitch =>
      'Jeden klíč pro přemýšlení, přepis i hlas · hostováno v EU';

  @override
  String get onboardingConnectMistralTagline => 'Evropská unie';

  @override
  String get onboardingConnectNotSure => 'Mistral je doporučená výchozí volba.';

  @override
  String get onboardingConnectOllamaName => 'Ollama';

  @override
  String get onboardingConnectOneKeyTitle => 'Stačí jeden klíč';

  @override
  String get onboardingConnectOpenAiName => 'OpenAI';

  @override
  String get onboardingConnectOtherProviders => 'Další poskytovatelé';

  @override
  String get onboardingConnectQwenName => 'Qwen';

  @override
  String get onboardingConnectQwenTagline => 'Čína';

  @override
  String get onboardingConnectRecommended => 'Doporučeno';

  @override
  String get onboardingConnectTinyAsrTagline =>
      'V tomto zařízení · řeč na text';

  @override
  String get onboardingFirstTaskCreatedTitle => 'Tvůj první úkol je připraven';

  @override
  String get onboardingFirstTaskTitle => 'Vytvoř svůj první úkol';

  @override
  String get onboardingFirstWordsQuiet => 'Jsme propojení a můžu ti pomáhat.';

  @override
  String get onboardingFirstWordsVoiced => 'A teď mě i uslyšíš!';

  @override
  String get onboardingMetricsActiveDays => 'Aktivní dny';

  @override
  String get onboardingMetricsActiveDaysInFirstSeven =>
      'Aktivní dny během prvních 7 dnů';

  @override
  String get onboardingMetricsBaselineCohort => 'Výchozí kohorta (před FTUE)';

  @override
  String get onboardingMetricsInstallFirstSeenUtc =>
      'První zaznamenaná instalace (UTC)';

  @override
  String get onboardingMetricsNo => 'ne';

  @override
  String get onboardingMetricsReachedRealAha =>
      'Dosaženo skutečného aha momentu';

  @override
  String get onboardingMetricsYes => 'ano';

  @override
  String get onboardingSpeechModelLanguage => 'Jazyk, kterým mluvíš';

  @override
  String get onboardingSpeechModelText =>
      'S TinyASR přepisuji, co říkáš, přímo v tomto zařízení a v jednom jazyce. Na všechno ostatní, co dělám s AI, přidej později v Nastavení dalšího poskytovatele.';

  @override
  String get onboardingSpeechModelTitle =>
      'Klíč není potřeba, stačí jedno stažení.';

  @override
  String onboardingStageProgress(int current, int total) {
    return 'Krok $current z $total';
  }

  @override
  String get onboardingTaskGuideCreatedText =>
      'Takhle funguje každý úkol. Všechno v něm můžeš upravit.';

  @override
  String get onboardingTaskGuideDismiss => 'Rozumím';

  @override
  String get onboardingTaskGuideInviteText =>
      'Klepni níže na mikrofon a řekni, co je potřeba udělat. Z tvých slov udělám název a kroky.';

  @override
  String get onboardingTaskGuideInviteTitle =>
      'Pojďme vytvořit tvůj první úkol';

  @override
  String get onboardingTaskGuideListeningText =>
      'Řekni, co je potřeba udělat, a pak nahrávání ukonči.';

  @override
  String get onboardingTaskGuideListeningTitle => 'Poslouchám';

  @override
  String get onboardingTaskGuideThinkingText =>
      'Název a moje návrhy se tu za chvíli objeví. Název můžeš také napsat ručně.';

  @override
  String get onboardingWelcomeConnectButton => 'Vybrat AI mozek';

  @override
  String get onboardingWelcomeMessage =>
      'Připoj svůj AI mozek, vyslov myšlenku a sleduj, jak se mění ve strukturovaný úkol.';

  @override
  String get onboardingWelcomeOneKeyButton => 'Začít s jedním klíčem';

  @override
  String get onboardingWelcomeSettingsNote =>
      'Všechno to můžeš později změnit v Nastavení.';

  @override
  String get onboardingWelcomeSkipButton => 'Nejdřív se rozhlédnout';

  @override
  String get onboardingWelcomeStepAreas => 'Vyber své oblasti';

  @override
  String get onboardingWelcomeStepAreasDetail =>
      'Každá část tvého života má vlastní prostor';

  @override
  String get onboardingWelcomeStepKey => 'Připoj jeden klíč';

  @override
  String get onboardingWelcomeStepKeyDetail =>
      'Ať můžu přemýšlet, poslouchat a číst nahlas';

  @override
  String get onboardingWelcomeStepsCaption => 'Tři věci a jsi uvnitř';

  @override
  String get onboardingWelcomeStepTaskDetail =>
      'Řekni jednu věc a sleduj, jak se z ní stane úkol';

  @override
  String get onboardingWelcomeTitle => 'Mluv. Lotti z toho udělá plán.';

  @override
  String get optionalCategoryLabel => 'Kategorie (volitelné)';

  @override
  String get outboxActionRemove => 'Odebrat';

  @override
  String get outboxActionRetry => 'Zkusit znovu';

  @override
  String get outboxFailedReassurance =>
      'Stále uloženo v tomto zařízení – synchronizace proběhne, jakmile se problém vyřeší.';

  @override
  String get outboxFilterFailed => 'Selhalo';

  @override
  String get outboxFilterWaiting => 'Čeká';

  @override
  String get outboxMonitorAttachmentLabel => 'Příloha';

  @override
  String get outboxMonitorDelete => 'smazat';

  @override
  String get outboxMonitorDeleteConfirmLabel => 'Smazat';

  @override
  String get outboxMonitorDeleteConfirmMessage =>
      'Opravdu chcete tuto synchronizační položku smazat? Tuto akci nelze vrátit zpět.';

  @override
  String get outboxMonitorDeleteFailed =>
      'Smazání selhalo. Zkus to prosím znovu.';

  @override
  String get outboxMonitorDeleteSuccess => 'Položka smazána';

  @override
  String get outboxMonitorEmptyDescription =>
      'V tomto zobrazení nejsou žádné synchronizační položky.';

  @override
  String get outboxMonitorEmptyTitle => 'Odchozí pošta je prázdná';

  @override
  String get outboxMonitorFetchFailed =>
      'Odchozí poštu se nepodařilo načíst. Stáhněte dolů pro obnovení a zkuste to znovu.';

  @override
  String get outboxMonitorLabelError => 'chyba';

  @override
  String get outboxMonitorLabelPending => 'čeká';

  @override
  String get outboxMonitorLabelSent => 'odesláno';

  @override
  String get outboxMonitorLabelSuccess => 'úspěch';

  @override
  String get outboxMonitorNoAttachment => 'žádná příloha';

  @override
  String get outboxMonitorPayloadSizeLabel => 'Velikost';

  @override
  String get outboxMonitorRetries => 'pokusy';

  @override
  String get outboxMonitorRetriesLabel => 'Počet pokusů';

  @override
  String get outboxMonitorRetry => 'zkusit znovu';

  @override
  String get outboxMonitorRetryConfirmLabel => 'Zkusit nyní';

  @override
  String get outboxMonitorRetryConfirmMessage =>
      'Chceš tuto synchronizaci zkusit znovu hned?';

  @override
  String get outboxMonitorRetryFailed =>
      'Opakování selhalo. Zkus to prosím znovu.';

  @override
  String get outboxMonitorRetryQueued => 'Opakování naplánováno';

  @override
  String get outboxMonitorSubjectLabel => 'Předmět';

  @override
  String get outboxMonitorVolumeChartTitle => 'Denní objem synchronizace';

  @override
  String get outboxRemoveConfirmMessage =>
      'Tato změna ještě nebyla synchronizována. Když ji zde odeberete, nedostane se na vaše ostatní zařízení. V tomto zařízení zůstane.';

  @override
  String get outboxRemoveConfirmTitle => 'Odebrat z fronty?';

  @override
  String get outboxRetryAll => 'Zkusit vše znovu';

  @override
  String get outboxShowDetails => 'Zobrazit technické podrobnosti';

  @override
  String get outboxStatusFailed => 'Nepodařilo se odeslat';

  @override
  String get outboxStatusSending => 'Odesílá se';

  @override
  String get outboxStatusSent => 'Odesláno';

  @override
  String get outboxStatusWaiting => 'Čeká na odeslání';

  @override
  String outboxSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count položek se nepodařilo odeslat',
      few: '$count položky se nepodařilo odeslat',
      one: '1 položku se nepodařilo odeslat',
    );
    return '$_temp0';
  }

  @override
  String outboxSummaryOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count položek se odešle po opětovném připojení',
      few: '$count položky se odešlou po opětovném připojení',
      one: '1 položka se odešle po opětovném připojení',
    );
    return '$_temp0';
  }

  @override
  String outboxSummarySending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odesílá se $count položek…',
      few: 'Odesílají se $count položky…',
      one: 'Odesílá se 1 položka…',
    );
    return '$_temp0';
  }

  @override
  String get outboxSummarySynced => 'Vše synchronizováno';

  @override
  String outboxSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count položek čeká na odeslání',
      few: '$count položky čekají na odeslání',
      one: '1 položka čeká na odeslání',
    );
    return '$_temp0';
  }

  @override
  String outboxTriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zkusil $count×',
      few: 'Zkusil $count×',
      one: 'Zkusil jednou',
    );
    return '$_temp0';
  }

  @override
  String get panasCompletionText => 'Děkujeme za vyplnění dotazníku PANAS!';

  @override
  String get panasCompletionTitle => 'Hotovo';

  @override
  String get panasEmotionActive => 'Aktivní';

  @override
  String get panasEmotionAfraid => 'Bojácný';

  @override
  String get panasEmotionAlert => 'Pozorný';

  @override
  String get panasEmotionAshamed => 'Zahanbený';

  @override
  String get panasEmotionAttentive => 'Soustředěný';

  @override
  String get panasEmotionDetermined => 'Odhodlaný';

  @override
  String get panasEmotionDistressed => 'V tísni';

  @override
  String get panasEmotionEnthusiastic => 'Plný nadšení';

  @override
  String get panasEmotionExcited => 'Vzrušený';

  @override
  String get panasEmotionGuilty => 'Provinilý';

  @override
  String get panasEmotionHostile => 'Nepřátelský';

  @override
  String get panasEmotionInspired => 'Inspirovaný';

  @override
  String get panasEmotionInterested => 'Zaujatý';

  @override
  String get panasEmotionIrritable => 'Podrážděný';

  @override
  String get panasEmotionJittery => 'Roztěkaný';

  @override
  String get panasEmotionNervous => 'Nervózní';

  @override
  String get panasEmotionProud => 'Hrdý';

  @override
  String get panasEmotionScared => 'Vystrašený';

  @override
  String get panasEmotionStrong => 'Silný';

  @override
  String get panasEmotionUpset => 'Rozčilený';

  @override
  String get panasInstructionFootnote =>
      'Watson, D., Clark, L. A., & Tellegen, A. (1988). Development and validation of brief measures of positive and negative affect: The PANAS scales. Journal of Personality and Social Psychology, 54(6), 1063–1070.';

  @override
  String get panasInstructionText =>
      'Uveď, do jaké míry se takto cítíš právě teď, v tomto okamžiku.\n\n1—Vůbec nebo jen velmi málo,\n2—Trochu,\n3—Středně,\n4—Docela hodně,\n5—Extrémně';

  @override
  String get panasInstructionTitle =>
      'Škála pozitivních a negativních emocí (PANAS; Watson et al., 1988)';

  @override
  String get panasScaleALittle => 'Trochu';

  @override
  String get panasScaleExtremely => 'Extrémně';

  @override
  String get panasScaleModerately => 'Středně';

  @override
  String get panasScaleQuiteABit => 'Docela hodně';

  @override
  String get panasScaleVerySlightlyOrNotAtAll => 'Vůbec nebo jen velmi málo';

  @override
  String get privateLabel => 'Soukromé';

  @override
  String get privateSwitchDescription =>
      'Viditelné pouze při zobrazení soukromých záznamů';

  @override
  String get projectActionAddTask => 'Přidat úkol';

  @override
  String get projectActionArchive => 'Archivovat';

  @override
  String get projectActionDelete => 'Smazat';

  @override
  String get projectActionEdit => 'Upravit projekt';

  @override
  String get projectAgentNotProvisioned =>
      'Pro tento projekt ještě nebyl nastaven žádný projektový agent.';

  @override
  String get projectAgentSectionTitle => 'Agent';

  @override
  String get projectArchiveSuccess => 'Projekt archivován';

  @override
  String get projectBriefBlockedLabel => 'Blokováno:';

  @override
  String projectBriefBlockedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count dalších',
      few: '+$count další',
      one: '+$count další',
    );
    return '$_temp0';
  }

  @override
  String projectCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projektů',
      few: '$count projekty',
      one: '$count projekt',
    );
    return '$_temp0';
  }

  @override
  String get projectCreateButton => 'Nový projekt';

  @override
  String get projectCreateTitle => 'Vytvořit projekt';

  @override
  String get projectDeleteConfirmBody =>
      'Projekt bude odstraněn. Jeho úkoly zůstanou ve tvém deníku.';

  @override
  String get projectDeleteConfirmTitle => 'Smazat tento projekt?';

  @override
  String get projectDeleteFailed =>
      'Projekt se nepodařilo smazat. Zkus to znovu.';

  @override
  String get projectDeleteSuccess => 'Projekt smazán';

  @override
  String get projectDetailTitle => 'Detail projektu';

  @override
  String get projectErrorCreateFailed => 'Chyba při vytváření projektu.';

  @override
  String get projectErrorLoadFailed => 'Nepodařilo se načíst data projektu.';

  @override
  String get projectErrorLoadProjects => 'Chyba při načítání projektů';

  @override
  String get projectErrorUpdateFailed =>
      'Nepodařilo se aktualizovat projekt. Zkuste to prosím znovu.';

  @override
  String get projectFilterLabel => 'Projekt';

  @override
  String get projectHealthBandAtRisk => 'V ohrožení';

  @override
  String get projectHealthBandBlocked => 'Blokováno';

  @override
  String get projectHealthBandOnTrack => 'Na dobré cestě';

  @override
  String get projectHealthBandSurviving => 'Drží se';

  @override
  String get projectHealthBandWatch => 'Sledovat';

  @override
  String projectHealthConfidence(int confidence) {
    return 'Jistota $confidence %';
  }

  @override
  String get projectHealthEmptyBody =>
      'Spusť agenta projektu, aby vytvořil hodnocení z nejnovější aktivity projektu a úkolů.';

  @override
  String get projectHealthEmptyTitle => 'Zatím žádné hodnocení stavu';

  @override
  String get projectHealthRunNow => 'Spustit zprávu';

  @override
  String get projectHealthSectionTitle => 'Stav projektu';

  @override
  String projectHealthSummary(int projectCount, int taskCount) {
    String _temp0 = intl.Intl.pluralLogic(
      projectCount,
      locale: localeName,
      other: '$projectCount projektů',
      few: '$projectCount projekty',
      one: '$projectCount projekt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      taskCount,
      locale: localeName,
      other: '$taskCount úkolů',
      few: '$taskCount úkoly',
      one: '$taskCount úkol',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get projectHealthTitle => 'Projekty';

  @override
  String projectLinkedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count propojených úkolů',
      few: '$count propojené úkoly',
      one: '$count propojený úkol',
    );
    return '$_temp0';
  }

  @override
  String get projectManageTooltip => 'Správa projektů';

  @override
  String get projectNeedsYourOkTitle => 'Čeká na tvé schválení';

  @override
  String get projectNextStepAdded => 'Přidáno';

  @override
  String get projectNextStepCreateFailed =>
      'Úkol se nepodařilo vytvořit. Aktualizuj teď, aby se načetl aktuální seznam, nebo to zkus znovu.';

  @override
  String get projectNextStepCreating => 'Vytvářím úkol…';

  @override
  String get projectNextStepDismiss => 'Zahodit';

  @override
  String get projectNextStepDismissed => 'Zahozeno';

  @override
  String get projectNextStepDone => 'Hotovo';

  @override
  String get projectNextStepOpenTask => 'Otevřít úkol';

  @override
  String get projectNextStepRetry => 'Zkusit znovu';

  @override
  String get projectNextStepsAddAll => 'Přidat vše jako úkoly';

  @override
  String projectNextStepsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'před $count dny',
      one: 'před 1 dnem',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'před $count h',
      one: 'před 1 h',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsAgoJustNow => 'právě teď';

  @override
  String projectNextStepsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'před $count min',
      one: 'před 1 min',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count přidaných',
      many: '$count přidaných',
      few: '$count přidané',
      one: '1 přidaný',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDismissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zahozených',
      many: '$count zahozených',
      few: '$count zahozené',
      one: '1 zahozený',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hotových',
      many: '$count hotových',
      few: '$count hotové',
      one: '1 hotový',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsDismissAll => 'Zahodit vše';

  @override
  String get projectNextStepsEmpty => 'Žádné otevřené návrhy.';

  @override
  String get projectNextStepsHideHistory => 'Skrýt historii';

  @override
  String projectNextStepsLastLooked(String ago) {
    return 'Naposledy zkontrolováno $ago.';
  }

  @override
  String projectNextStepsLastRun(String summary, String ago) {
    return 'Poslední běh: $summary · $ago';
  }

  @override
  String get projectNextStepsShowHistory => 'Zobrazit historii';

  @override
  String projectNextStepsShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zobrazit $count dalších',
      many: 'Zobrazit $count dalších',
      few: 'Zobrazit $count další',
      one: 'Zobrazit 1 další',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsSwipeHint =>
      'Přejeď krokem doprava pro přidání, doleva pro zahození.';

  @override
  String get projectNoProjects => 'Zatím žádné projekty';

  @override
  String get projectNotFound => 'Projekt nenalezen';

  @override
  String projectPickerCreateLabel(String title) {
    return 'Vytvořit projekt „$title“';
  }

  @override
  String get projectPickerLabel => 'Projekt';

  @override
  String projectPickerOpenProject(String project) {
    return 'Otevřít $project';
  }

  @override
  String get projectPickerUnassigned => 'Žádný projekt';

  @override
  String get projectPickerUpdateFailed =>
      'Projekt úkolu se nepodařilo změnit. Zkontroluj kategorii a soukromí a zkus to znovu.';

  @override
  String get projectProposalApply => 'Použít';

  @override
  String get projectProposalKeep => 'Ponechat';

  @override
  String get projectProposedTaskSubtitle => 'Úkol, který chce agent vytvořit';

  @override
  String get projectProposedTaskTag => 'Navrženo';

  @override
  String get projectRecommendationsTitle => 'Na řadě';

  @override
  String get projectRecommendationUpdateError =>
      'Doporučení se nepodařilo aktualizovat. Zkus to prosím znovu.';

  @override
  String get projectsClearFilters => 'Vymazat filtry';

  @override
  String get projectsEmptyBody =>
      'Vytvoř projekt a spoj související úkoly, postup a poznatky agenta.';

  @override
  String get projectsEmptyCurrentBody =>
      'Dokončené a archivované projekty jsou skryté. Přepni na Vše a vrať se k nim.';

  @override
  String get projectsEmptyCurrentTitle => 'Žádné aktuální projekty';

  @override
  String get projectsEmptyFilteredBody =>
      'Uprav hledání nebo filtry a zobraz odpovídající projekty.';

  @override
  String get projectsEmptyFilteredTitle =>
      'Tomuto zobrazení neodpovídají žádné projekty';

  @override
  String get projectsEmptyTitle => 'Začni prvním projektem';

  @override
  String get projectsFilterOnlyOutOfDate => 'Jen neaktuální souhrny';

  @override
  String get projectsFilterStatusLabel => 'Stav:';

  @override
  String get projectsFilterTooltip => 'Filtrovat projekty';

  @override
  String get projectShowcaseAiReportTitle => 'AI report';

  @override
  String projectShowcaseBlockedLegend(int count) {
    return '$count blokováno';
  }

  @override
  String projectShowcaseBlockedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blokovaných úkolů',
      few: '$count blokované úkoly',
      one: '$count blokovaný úkol',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseCompletedLegend(int count) {
    return '$count dokončeno';
  }

  @override
  String get projectShowcaseDescriptionTitle => 'Popis';

  @override
  String projectShowcaseDueDate(String date) {
    return 'Termín $date';
  }

  @override
  String get projectShowcaseHealthScoreDescription =>
      'Tohle skóre vychází z rychlosti postupu úkolů, blokátorů a času do termínu.';

  @override
  String get projectShowcaseHealthScoreTitle => 'Skóre zdraví';

  @override
  String get projectShowcaseNoResults =>
      'Žádné projekty neodpovídají tvému hledání.';

  @override
  String get projectShowcaseOneOnOneReviewsTab => '1:1 hodnocení';

  @override
  String get projectShowcaseOngoing => 'Průběžně';

  @override
  String get projectShowcaseProjectTasksTab => 'Projektové úkoly';

  @override
  String get projectShowcaseSearchHint => 'Hledat projekty';

  @override
  String projectShowcaseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sezení',
      few: '$count sezení',
      one: '$count sezení',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseTasksCompleted(int completed, int total) {
    return '$completed z $total úkolů dokončeno';
  }

  @override
  String projectShowcaseUpdatedHoursAgo(int hours) {
    return 'Aktualizováno před $hours hod. ↻';
  }

  @override
  String projectShowcaseUpdatedMinutesAgo(int minutes) {
    return 'Aktualizováno před $minutes min ↻';
  }

  @override
  String get projectShowcaseUsefulness => 'Užitečnost';

  @override
  String get projectShowcaseViewBlocker => 'Zobrazit blokátor';

  @override
  String get projectsInferenceProfileMissing => 'Profil inference chybí';

  @override
  String get projectsInferenceProfileNone => 'Bez profilu inference';

  @override
  String get projectsScopeAll => 'Vše';

  @override
  String get projectsScopeCurrent => 'Aktuální';

  @override
  String get projectsShowInferenceProfile => 'Zobrazit profil inference';

  @override
  String get projectsSortActionable => 'Vyžaduje pozornost';

  @override
  String get projectsSortName => 'Název';

  @override
  String get projectsSortRecent => 'Nedávno aktualizované';

  @override
  String get projectsSortTargetDate => 'Cílové datum';

  @override
  String get projectsSortTooltip => 'Seřadit projekty';

  @override
  String get projectStatusActive => 'Aktivní';

  @override
  String get projectStatusArchived => 'Archivovaný';

  @override
  String get projectStatusChangeTitle => 'Změnit stav';

  @override
  String get projectStatusCompleted => 'Dokončený';

  @override
  String get projectStatusMonitoring => 'Sledování';

  @override
  String get projectStatusOnHold => 'Pozastavený';

  @override
  String get projectStatusOpen => 'Otevřený';

  @override
  String get projectSummaryOutdated => 'Shrnutí je zastaralé.';

  @override
  String projectSummaryOutdatedScheduled(String date, String time) {
    return 'Shrnutí je zastaralé. Další aktualizace $date v $time.';
  }

  @override
  String get projectsUnavailableCategory => 'Nedostupná kategorie';

  @override
  String get projectTargetDateLabel => 'Cílové datum';

  @override
  String get projectTaskProgressNone => 'Žádné úkoly';

  @override
  String get projectTasksDoneInGroups =>
      'Nechat hotové úkoly v jejich skupinách';

  @override
  String get projectTasksDueLater => 'Později';

  @override
  String get projectTasksDueNone => 'Bez termínu';

  @override
  String get projectTasksDueOverdue => 'Po termínu';

  @override
  String get projectTasksDueThisWeek => 'Tento týden';

  @override
  String get projectTasksGroupBy => 'Seskupit podle';

  @override
  String get projectTasksGroupByCreationMonth => 'Měsíc vytvoření';

  @override
  String get projectTasksGroupByDueWindow => 'Termín';

  @override
  String get projectTasksGroupByNone => 'Žádné';

  @override
  String get projectTasksGroupByPriority => 'Priorita';

  @override
  String get projectTasksGroupByStatus => 'Stav';

  @override
  String projectTasksGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count úkolů',
      few: '$count úkoly',
      one: '1 úkol',
    );
    return '$_temp0';
  }

  @override
  String get projectTasksGroupDone => 'Hotovo';

  @override
  String get projectTasksSortActionability => 'Vyžaduje pozornost';

  @override
  String get projectTasksSortAndGroup => 'Řadit a seskupit';

  @override
  String get projectTasksSortBy => 'Řadit podle';

  @override
  String get projectTasksSortCreated => 'Vytvořeno';

  @override
  String get projectTasksSortDueDate => 'Datum termínu';

  @override
  String get projectTasksSortEstimate => 'Odhad';

  @override
  String get projectTasksSortPriority => 'Priorita';

  @override
  String get projectTasksSortRecentlyUpdated => 'Naposledy upraveno';

  @override
  String get projectTasksSortTitle => 'Název';

  @override
  String get projectTimelineTitle => 'Časová osa';

  @override
  String projectTimeTracked(String duration) {
    return '$duration zaznamenáno';
  }

  @override
  String get projectTitleLabel => 'Název projektu';

  @override
  String get projectTitleRequired => 'Název projektu nesmí být prázdný';

  @override
  String get promptDefaultModelBadge => 'Výchozí';

  @override
  String get promptGenerationCardTitle => 'AI kódovací prompt';

  @override
  String get promptGenerationCopiedSnackbar => 'Prompt zkopírován do schránky';

  @override
  String get promptGenerationCopyButton => 'Zkopírovat prompt';

  @override
  String get promptGenerationCopyTooltip => 'Zkopírovat prompt do schránky';

  @override
  String get promptGenerationExpandTooltip => 'Zobrazit celý prompt';

  @override
  String get promptGenerationFullPromptLabel => 'Celý prompt:';

  @override
  String get promptGenerationPlayTooltip => 'Přečíst prompt nahlas';

  @override
  String get promptSelectionModalTitle => 'Vyber přednastavenou výzvu';

  @override
  String get provisionedSyncCopiedToClipboard => 'Zkopírováno do schránky';

  @override
  String get provisionedSyncDisconnect =>
      'Ukončit synchronizaci na tomto zařízení';

  @override
  String get provisionedSyncDone => 'Připojeno';

  @override
  String get provisionedSyncError => 'Tenhle kód nezabral';

  @override
  String get provisionedSyncErrorConfigurationFailed =>
      'Při připojování se něco pokazilo. Zkus to znovu; pokud to selhává dál, zkontroluj, že druhé zařízení pořád synchronizuje.';

  @override
  String get provisionedSyncErrorLoginFailed =>
      'Server nepřijal přihlašovací údaje z kódu. Kód přestane fungovat, jakmile se změní heslo účtu — vezmi si nový kód z druhého zařízení, nebo to prostě zkus znovu, pokud jen vypadlo připojení.';

  @override
  String get provisionedSyncErrorUntrusted =>
      'Tento kód není podepsaný službou Lotti Sync, proto nebyl použit a na tomto zařízení se nic nezměnilo. Získej nový kód ze svého předplatného nebo z některého ze svých zařízení.';

  @override
  String get provisionedSyncImportButton => 'Pokračovat';

  @override
  String get provisionedSyncImportHint => 'Sem vlož párovací kód';

  @override
  String get provisionedSyncImportTitle => 'Nastavit synchronizaci';

  @override
  String get provisionedSyncJoiningRoom => 'Nastavování sdíleného úložiště…';

  @override
  String get provisionedSyncLoggingIn =>
      'Připojování k tvému synchronizačnímu účtu…';

  @override
  String get provisionedSyncPasteClipboard => 'Vložit ze schránky';

  @override
  String get provisionedSyncRetry => 'Zkusit znovu';

  @override
  String get provisionedSyncRotatingPassword =>
      'Zabezpečování tohoto zařízení…';

  @override
  String get provisionedSyncSubtitle => 'Spáruj a spravuj svá zařízení';

  @override
  String get provisionedSyncSummaryHomeserver => 'Server synchronizace';

  @override
  String get provisionedSyncSummaryUser => 'Synchronizační účet';

  @override
  String get provisionedSyncTitle => 'Zařízení';

  @override
  String get queryActionsAccept => 'Přijmout';

  @override
  String get queryActionsAcceptAll => 'Přijmout vše';

  @override
  String get queryActionsDismiss => 'Zamítnout';

  @override
  String get queryActionsDismissAll => 'Zamítnout vše';

  @override
  String get queryActionsIncomplete =>
      'Některé změny se nepodařilo provést. Při dalším pokusu se již provedené změny nebudou opakovat.';

  @override
  String get queryActionsReview => 'Navržené změny';

  @override
  String queryActionsTarget(String target) {
    return 'Pro: $target';
  }

  @override
  String get queryAllSources => 'Vše';

  @override
  String get queryArchiveChat => 'Archivovat chat';

  @override
  String get queryArchiveConfirmation =>
      'Chat archivován. Jeho závěry zůstávají dostupné.';

  @override
  String get queryArchivedChats => 'Archivované chaty';

  @override
  String get queryArchivedReadOnly =>
      'Tento chat je archivovaný. Obnov ho, pokud chceš pokračovat.';

  @override
  String get queryAsk => 'Zeptat se';

  @override
  String get queryAskCategory => 'Zeptat se na tuto kategorii';

  @override
  String get queryAskProject => 'Zeptat se na tento projekt';

  @override
  String get queryAskTask => 'Zeptat se na tento úkol';

  @override
  String get queryAudioFailed =>
      'Zvuk se nepodařilo připravit nebo přehrát. Zkus to znovu.';

  @override
  String queryAudioListen(String start, String end) {
    return 'Poslechnout · $start–$end';
  }

  @override
  String get queryAudioMissingFile =>
      'Nahrávka na tomto zařízení zatím není dostupná.';

  @override
  String get queryAudioNoMatch =>
      'Tento citát se nepodařilo jednoznačně přiřadit k nahrávce. Stále můžeš otevřít celý záznam.';

  @override
  String get queryAudioOpenRecording => 'Otevřít nahrávku';

  @override
  String queryAudioPlaying(String start, String end) {
    return 'Přehrávání $start–$end';
  }

  @override
  String get queryAudioPrepare => 'Připravit zvukový úryvek';

  @override
  String get queryAudioPreparing => 'Připravuji zvuk…';

  @override
  String get queryAudioReadAloud => 'Přečíst odpověď nahlas';

  @override
  String get queryAudioReading => 'Odpověď se čte nahlas';

  @override
  String get queryAudioRetry => 'Zkusit zvuk znovu';

  @override
  String get queryAudioSetupDetails => 'Podrobnosti nastavení';

  @override
  String get queryAudioSetupRequired =>
      'Zvukové úryvky vyžadují kompatibilní model přepisu.';

  @override
  String get queryAudioStale =>
      'Nahrávka se změnila. Připrav časové značky znovu.';

  @override
  String get queryAudioStop => 'Zastavit zvuk';

  @override
  String get queryAudioTimingUnavailable =>
      'Pro přípravu úryvků vyber v inferenčním profilu tohoto agenta Melious Whisper nebo podporovaný přepisovací model Mistral Voxtral. URL poskytovatele musí používat HTTPS.';

  @override
  String get queryAudioTooLarge =>
      'Časové značky lze připravit pro nahrávky do 25 MB. Vyber menší nahrávku.';

  @override
  String get queryAudioUploadNotice =>
      'Při přípravě časových značek se tato nahrávka odešle poskytovateli přepisu nastavenému pro tohoto agenta.';

  @override
  String get queryCategoryAgent => 'Agent kategorie';

  @override
  String get queryChats => 'Chaty';

  @override
  String queryChecked(int count) {
    return 'Zkontrolované zdroje: $count';
  }

  @override
  String get queryCloseChat => 'Zavřít chat';

  @override
  String get queryCopied => 'Zkopírováno';

  @override
  String get queryCopyQuote => 'Kopírovat citaci';

  @override
  String get queryCoverage => 'Co bylo prohledáno';

  @override
  String get queryCoverageCategory => 'Tato kategorie';

  @override
  String get queryCoverageExcluded => 'Ostatní kategorie nebyly prohledány.';

  @override
  String get queryCoverageUnreadable =>
      'Při vytvoření této odpovědi nebyl dostupný prohledávatelný text. Otevři nahrávku a prohlédni si ji.';

  @override
  String get queryCoverageWider => 'Další záznamy v této kategorii';

  @override
  String get queryDeleteChat => 'Smazat chat';

  @override
  String get queryDeleteExplanation =>
      'Smazat tuto konverzaci? Vyber, co se stane se sdílenými závěry. Zdrojové záznamy zůstanou zachovány.';

  @override
  String get queryDeleteForget => 'Smazat a zapomenout závěry';

  @override
  String get queryDeleteKeep => 'Smazat a ponechat závěry';

  @override
  String get queryDictated =>
      'Přepis můžeš upravit před odesláním otázky. Zvuk už mohl být odeslán tvému poskytovateli přepisu.';

  @override
  String get queryDraftProvisional => 'Návrh · zatím neověřený';

  @override
  String get queryDraftRetracted =>
      'Návrh odpovědi se nepodařilo ověřit. Zkus to znovu.';

  @override
  String get queryEarlierTextOmitted => '[Dřívější text není zobrazen]';

  @override
  String get queryEmptyBody =>
      'Ptej se na rozhodnutí a dřívější práci. Odpovědi rozlišují souhrny od přesných pasáží.';

  @override
  String get queryEmptyBodyTask =>
      'Zeptej se na tento úkol nebo si nech něco změnit či napsat. Co tu řekneš, patří k úkolu stejně jako poznámka.';

  @override
  String get queryExactStoredText => 'Přesný uložený text';

  @override
  String get queryExactText => 'Zobrazit přesný text';

  @override
  String get queryExampleDecision => 'Na čem jsme se dohodli?';

  @override
  String get queryExampleMeeting => 'Na které schůzce jsme to probírali?';

  @override
  String get queryExampleSuggestion => 'Bylo to rozhodnutí, nebo návrh?';

  @override
  String get queryExpanding => 'Kontrola dalších záznamů v této kategorii…';

  @override
  String get queryFailed => 'Hledání se nepodařilo dokončit. Zkus to znovu.';

  @override
  String get queryForgetConclusions => 'Zapomenout závěry';

  @override
  String get queryHideExactText => 'Skrýt přesný text';

  @override
  String get queryHideSurrounding => 'Skrýt okolní text';

  @override
  String get queryHomeOnly => 'Jen základní rozsah';

  @override
  String get queryHomeScope => 'Základní rozsah';

  @override
  String get queryIncomplete =>
      'Hledání není úplné. Chybějící důkazy neznamenají, že diskuze nikdy neproběhla.';

  @override
  String get queryIncompleteShort =>
      'Některé zdroje se nepodařilo zkontrolovat.';

  @override
  String get queryInferenceUnavailable =>
      'Chybí použitelná konfigurace AI. Nastav model agenta nebo výchozí profil kategorie a zkus to znovu.';

  @override
  String get queryKeepConclusions => 'Ponechat závěry';

  @override
  String get queryLaterTextOmitted => '[Pozdější text není zobrazen]';

  @override
  String get queryMachineTranscript =>
      'Strojový přepis: přesné uložené znění, neověřené podle zvuku.';

  @override
  String queryMemoryCount(int count) {
    return 'Dostupné závěry z dřívějších chatů: $count';
  }

  @override
  String queryMissingTranscripts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count nahrávek při vytvoření této odpovědi nemělo prohledávatelný text.',
      few:
          '$count nahrávky při vytvoření této odpovědi neměly prohledávatelný text.',
      one:
          '1 nahrávka při vytvoření této odpovědi neměla prohledávatelný text.',
    );
    return '$_temp0';
  }

  @override
  String get queryNewChat => 'Nový chat';

  @override
  String get queryNoAgent =>
      'Tento rozsah potřebuje svého obvyklého agenta. Vrať se do detailů a přiřaď ho.';

  @override
  String get queryNotes => 'Poznámky';

  @override
  String get queryOpenCurrentEntry => 'Otevřít aktuální záznam';

  @override
  String get queryOpenEntry => 'Otevřít záznam';

  @override
  String get queryOriginalsHome =>
      'Prohlíží pouze tento úkol a jeho přímo propojené záznamy.';

  @override
  String get queryOtherProject => 'Mimo základní rozsah';

  @override
  String get queryPreparingAnswer => 'Připravuji odpověď…';

  @override
  String queryReachCategory(String category) {
    return 'Prohledává tuto oblast a kategorii $category.';
  }

  @override
  String queryReachCategoryOnly(String category) {
    return 'Hledá v kategorii $category.';
  }

  @override
  String get queryReachHome =>
      'Prohledává pouze tuto oblast a její propojené záznamy.';

  @override
  String get queryReachUncategorized =>
      'Hledá pouze v tomto úkolu a přímo propojených záznamech bez kategorie.';

  @override
  String get queryRecall => 'Tato odpověď využila uložené závěry.';

  @override
  String get queryRecordings => 'Nahrávky';

  @override
  String get queryRecordingTranscript => 'Přepis nahrávky';

  @override
  String get queryRenameChat => 'Přejmenovat chat';

  @override
  String get queryRestoreChat => 'Obnovit chat';

  @override
  String querySavedConclusion(String date) {
    return 'Závěr uložen $date';
  }

  @override
  String get querySavedQuote =>
      'Tato uložená citace odpovídá zdroji v době odpovědi.';

  @override
  String querySavedVersion(String version) {
    return 'Uložená verze: $version';
  }

  @override
  String get querySavedVersionUnavailable => 'Datum verze není k dispozici';

  @override
  String get querySearching => 'Prohlížení dostupných informací…';

  @override
  String get querySearchScope => 'Rozsah hledání a filtry';

  @override
  String querySourceAction(String action, String source) {
    return '$action: $source';
  }

  @override
  String get querySourceChanged => 'Zdroj byl změněn';

  @override
  String get querySourceDeleted => 'Zdroj smazán';

  @override
  String get querySourceMoved => 'Zdroj přesunut do jiné kategorie';

  @override
  String get querySummaryBased => 'Na základě souhrnů';

  @override
  String get querySummaryCoverage =>
      'Tato odpověď využívá souhrny úkolů nebo projektů. Původní záznamy nebyly prohlédnuty.';

  @override
  String get querySummaryCurrent =>
      'Otevři úkol nebo projekt a prohlédni si jeho aktuální souhrn. Od této odpovědi se mohl změnit.';

  @override
  String get querySummaryIncomplete =>
      'V dostupných souhrnech chybí některé informace.';

  @override
  String get querySummaryOwners => 'O této odpovědi';

  @override
  String get querySurroundingLimit =>
      'Toto je uložený úryvek, který nemusí obsahovat celou diskusi.';

  @override
  String get querySurroundingText => 'Zobrazit okolní text';

  @override
  String get queryTranscribing =>
      'Přepisování tvé nahrávky. Poskytovatel už mohl zvuk obdržet.';

  @override
  String get queryUnavailable =>
      'Tento rozsah už není s tvým nastavením viditelnosti dostupný.';

  @override
  String get queryUnread => 'Nová odpověď';

  @override
  String queryWelcomeCategory(String agentName) {
    return 'Zeptej se agenta $agentName na tuto kategorii';
  }

  @override
  String queryWelcomeProject(String agentName) {
    return 'Zeptej se agenta $agentName na tento projekt';
  }

  @override
  String queryWelcomeTask(String agentName) {
    return 'Zeptej se agenta $agentName na tento úkol';
  }

  @override
  String get queryWriteItNow => 'Napiš to hned';

  @override
  String get queueCatchUpNowButton => 'Dohnat nyní';

  @override
  String get queueCatchUpNowDone =>
      'Dohánění spuštěno — fronta se vyprazdňuje.';

  @override
  String queueCatchUpNowError(String reason) {
    return 'Dohánění selhalo: $reason';
  }

  @override
  String get queueDepthCardEmpty => 'Fronta je prázdná — worker je aktuální.';

  @override
  String get queueDepthCardLoading => 'Čtení hloubky fronty…';

  @override
  String get queueDepthCardTitle => 'Vstupní fronta';

  @override
  String get queueFetchAllHistoryCancel => 'Zrušit';

  @override
  String queueFetchAllHistoryCancelled(int events) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'zatím načteno $events událostí',
      few: 'zatím načteny $events události',
      one: 'zatím načtena 1 událost',
      zero: 'zatím žádné události',
    );
    return 'Zrušeno — $_temp0.';
  }

  @override
  String get queueFetchAllHistoryClose => 'Zavřít';

  @override
  String get queueFetchAllHistoryDescription =>
      'Prochází celou viditelnou historii místnosti do fronty. Lze kdykoli zrušit; pozdější spuštění pokračuje tam, kde stránkování skončilo.';

  @override
  String queueFetchAllHistoryDone(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages stránkách',
      few: '$pages stránkách',
      one: '1 stránce',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages stránkách',
      few: '$pages stránkách',
      one: '1 stránce',
    );
    String _temp2 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages stránkách',
      few: '$pages stránkách',
      one: '1 stránce',
    );
    String _temp3 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Načteno $events událostí na $_temp0.',
      few: 'Načteny $events události na $_temp1.',
      one: 'Načtena 1 událost na $_temp2.',
      zero: 'Žádné události.',
    );
    return '$_temp3';
  }

  @override
  String queueFetchAllHistoryError(String reason) {
    return 'Načítání zastaveno: $reason';
  }

  @override
  String get queueFetchAllHistoryErrorUnknown =>
      'Načítání se neočekávaně zastavilo.';

  @override
  String queueFetchAllHistoryProgress(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Strana $pages  ·  $events událostí načteno',
      few: 'Strana $pages  ·  $events události načteny',
      one: 'Strana $pages  ·  1 událost načtena',
    );
    return '$_temp0';
  }

  @override
  String get queueFetchAllHistoryTitle => 'Načítání historie';

  @override
  String queueSkippedBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count přeskočeno',
      few: '$count přeskočeny',
      one: '1 přeskočena',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedCardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count synchronizačních událostí, které fronta vzdala. Klepni na opakovat pro nový pokus.',
      few:
          '$count synchronizační události, které fronta vzdala. Klepni na opakovat pro nový pokus.',
      one: '1 synchronizační událost, kterou fronta vzdala. Klepni na opakovat pro nový pokus.',
    );
    return '$_temp0';
  }

  @override
  String get queueSkippedCardTitle => 'Přeskočené události';

  @override
  String get queueSkippedRetryAll => 'Opakovat přeskočené události';

  @override
  String queueSkippedRetryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count událostí zařazeno k opakování.',
      few: '$count události zařazeny k opakování.',
      one: '1 událost zařazena k opakování.',
      zero: 'Žádné přeskočené události.',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedRetryAllError(String reason) {
    return 'Opakování selhalo: $reason';
  }

  @override
  String get readAloudBack => 'Zpět o 15 sekund';

  @override
  String get readAloudContinue => 'Pokračovat ve čtení';

  @override
  String get readAloudFollow => 'Číst s hlasem';

  @override
  String get readAloudForward => 'Vpřed o 15 sekund';

  @override
  String readAloudListen(int minutes) {
    return 'Poslechnout · asi $minutes min';
  }

  @override
  String get readAloudPause => 'Pozastavit čtení';

  @override
  String get readAloudPlayAgain => 'Přehrát znovu';

  @override
  String get readAloudPosition => 'Pozice čtení';

  @override
  String readAloudSpeed(String speed) {
    return 'Rychlost čtení $speed×';
  }

  @override
  String recordingStripBackTo(String subject) {
    return 'Zpět na $subject';
  }

  @override
  String get recordingStripPausedFor => 'Pozastaveno';

  @override
  String get recordingStripPausedHere => 'Pozastaveno zde';

  @override
  String get recordingStripRecordingFor => 'Nahrávání pro';

  @override
  String get recordingStripRecordingHere => 'Nahrávání zde';

  @override
  String get recordingStripVoiceNote => 'Hlasová poznámka';

  @override
  String get referenceImageContinue => 'Pokračovat';

  @override
  String referenceImageContinueWithCount(int count) {
    return 'Pokračovat ($count)';
  }

  @override
  String get referenceImageLoadError =>
      'Nepodařilo se načíst obrázky. Zkus to prosím znovu.';

  @override
  String referenceImageSelectionSubtitle(int maxImages) {
    return 'Vyber až $maxImages obrázků, které pomohou AI určit vizuální styl';
  }

  @override
  String get referenceImageSelectionTitle => 'Vyber referenční obrázky';

  @override
  String get referenceImageSkip => 'Přeskočit';

  @override
  String relationshipAboutShowAll(int count) {
    return 'Zobrazit vše ($count)';
  }

  @override
  String get relationshipAboutShowLess => 'Zobrazit méně';

  @override
  String relationshipAboutTitle(String name) {
    return 'O osobě $name';
  }

  @override
  String get relationshipActionCall => 'Zavolat';

  @override
  String get relationshipActionEmail => 'E-mail';

  @override
  String get relationshipActionFailed =>
      'Nic v tomto zařízení to nedokáže otevřít';

  @override
  String get relationshipActionMessage => 'Zpráva';

  @override
  String get relationshipAddChannelButton => 'Přidat kontakt';

  @override
  String get relationshipAddChannelFromContacts => 'nebo z kontaktů';

  @override
  String relationshipAddNote(String name) {
    return 'Přidat poznámku o osobě $name';
  }

  @override
  String get relationshipAddPhotos => 'Přidat fotky';

  @override
  String relationshipAddToTimeline(String name) {
    return 'Přidat na časovou osu: $name';
  }

  @override
  String get relationshipAgentFailedBody =>
      'Poskytovatel vrátil chybu dřív, než se briefing napsal. Tvoje check-iny zůstaly beze změny.';

  @override
  String get relationshipAgentFailedNoModel =>
      'Pro briefingy není nastaven žádný model. Vyber ho, nebo ho přidej v Nastavení AI.';

  @override
  String get relationshipAgentFailedPlain => 'Poslední běh selhal';

  @override
  String relationshipAgentLastRunFailed(String time) {
    return 'Poslední běh selhal · $time';
  }

  @override
  String relationshipAgentNoBriefingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Zatím žádný briefing. „Aktualizovat nyní“ ho napíše z tvých $count check-inů; telefon ani e-mail nikdy nevidí.',
      few:
          'Zatím žádný briefing. „Aktualizovat nyní“ ho napíše z tvých $count check-inů; telefon ani e-mail nikdy nevidí.',
      one: 'Zatím žádný briefing. „Aktualizovat nyní“ ho napíše z tvého check-inu; telefon ani e-mail nikdy nevidí.',
      zero: 'Zatím žádný briefing. „Aktualizovat nyní“ ho napíše, jakmile zaznamenáš check-in; telefon ani e-mail nikdy nevidí.',
    );
    return '$_temp0';
  }

  @override
  String relationshipAgentNotEnrolledBody(String name) {
    return 'Zapni připomínky pro $name a získáš chat, pobídku po delší odmlce a briefing.';
  }

  @override
  String get relationshipAgentPausedBody =>
      'Briefingy se pozastaví, dokud je tato osoba neaktivní nebo archivovaná.';

  @override
  String relationshipAgentSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-inů',
      few: '$count check-iny',
      one: '1 check-in',
    );
    return 'Zdroje: $_temp0 · kontaktní kanály se nikdy neposílají';
  }

  @override
  String get relationshipAgentTryAgain => 'Zkusit znovu';

  @override
  String get relationshipAgentWatching => 'Agent sleduje';

  @override
  String relationshipAgentWatchingNextLook(String day) {
    return 'Agent sleduje · příště $day';
  }

  @override
  String get relationshipAgentWriting => 'Píše se briefing…';

  @override
  String relationshipBannerSemanticLabel(String personName) {
    return 'Banner vztahu s $personName';
  }

  @override
  String get relationshipBirthdayAdd => 'Přidat narozeniny';

  @override
  String get relationshipBirthdayLabel => 'Narozeniny';

  @override
  String get relationshipBriefingRequestFailed =>
      'Briefing se nepodařilo vyžádat.';

  @override
  String get relationshipBriefingTitle => 'Briefing';

  @override
  String relationshipBringUpBefore(String day) {
    return 'Zmínit před $day';
  }

  @override
  String relationshipCadenceEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Každých $days dní',
      few: 'Každé $days dny',
      one: 'Každý den',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCadenceFortnightly => 'Každé dva týdny';

  @override
  String get relationshipCadenceMonthly => 'Každý měsíc';

  @override
  String get relationshipCadenceOnTrack => 'v rytmu';

  @override
  String get relationshipCadencePromptLabel => 'Jak často?';

  @override
  String get relationshipCadenceQuarterly => 'Každé čtvrtletí';

  @override
  String get relationshipCadenceWeekly => 'Každý týden';

  @override
  String relationshipCallConfirmTitle(String name) {
    return 'Zavolat osobě $name?';
  }

  @override
  String get relationshipCaptureCheckIn => 'Zapsat jako check-in';

  @override
  String relationshipCaptureDue(String day) {
    return 'Termín $day';
  }

  @override
  String relationshipCaptureFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zařadit $count položek',
      few: 'Zařadit $count položky',
      one: 'Zařadit 1 položku',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCaptureFileFailed =>
      'Některé položky nešlo zařadit. Pořád jsou tady.';

  @override
  String get relationshipCaptureHeard => 'Tohle zaznělo';

  @override
  String get relationshipCaptureKeepVoiceNote =>
      'Ponechat jako hlasovou poznámku';

  @override
  String get relationshipCaptureKeptNoSorter =>
      'Uloženo jako hlasová poznámka i se slovy. Žádný model ji neumí roztřídit.';

  @override
  String get relationshipCaptureKeptNothingToFile =>
      'Uloženo jako hlasová poznámka – nic v ní nestojí za samostatné zařazení.';

  @override
  String get relationshipCaptureKeptNoTranscriber =>
      'Uloženo jako hlasová poznámka. Zatím ji nic neumí přepsat.';

  @override
  String get relationshipCaptureKeptNoWords =>
      'Uloženo jako hlasová poznámka. Neprošla žádná slova.';

  @override
  String get relationshipCaptureKeptSortFailed =>
      'Uloženo jako hlasová poznámka i se slovy. Třídění nevyšlo – zkus to později přes Roztřídit na jejím řádku.';

  @override
  String get relationshipCaptureListening => 'Poslouchám…';

  @override
  String get relationshipCaptureMeeting => 'Naplánovat schůzku';

  @override
  String get relationshipCaptureNoDue => 'Bez termínu';

  @override
  String get relationshipCaptureNote => 'Ponechat jako poznámku';

  @override
  String relationshipCaptureNotPlaced(String name) {
    return 'Nahrávka je uložená v tvém deníku, ale nepodařilo se ji přidat na časovou osu osoby $name.';
  }

  @override
  String get relationshipCaptureSorting => 'Třídím, co jsi řekl/a…';

  @override
  String get relationshipCaptureTask => 'Přidat úkol';

  @override
  String relationshipCaptureTitle(String name) {
    return 'Mluv o osobě $name';
  }

  @override
  String relationshipCaptureUnsortedTitle(String name) {
    return 'Roztřídit, co jsi řekl/a o osobě $name?';
  }

  @override
  String get relationshipChatAgentName => 'Briefingový agent';

  @override
  String get relationshipChatAgentSubtitle =>
      'Zná tvé check-iny, ne kontaktní údaje';

  @override
  String relationshipChatAgentTitle(String name) {
    return '$name · briefingový agent';
  }

  @override
  String relationshipChatEmpty(String name) {
    return 'Začni konverzaci s briefingovým agentem o osobě $name.';
  }

  @override
  String relationshipChatPlaceholder(String name) {
    return 'Mluv s agentem o osobě $name…';
  }

  @override
  String get relationshipChatTooltip => 'Chatovat o této osobě';

  @override
  String get relationshipChatUnavailable =>
      'Zatím žádný agent — nejprve pro tuto osobu zapni připomínky.';

  @override
  String get relationshipCheckInAddComment => 'Přidat komentář';

  @override
  String get relationshipCheckInAddPhoto => 'Fotka';

  @override
  String relationshipCheckInCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count komentářů',
      few: '$count komentáře',
      one: '1 komentář',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInEmpty =>
      'Zatím nic. Přidej komentář, nahrávku nebo fotku.';

  @override
  String get relationshipCheckInGone => 'Tento check-in už neexistuje.';

  @override
  String relationshipCheckInPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotek',
      few: '$count fotky',
      one: '1 fotka',
    );
    return '$_temp0';
  }

  @override
  String relationshipCheckInRecordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nahrávek',
      few: '$count nahrávky',
      one: '1 nahrávka',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInReminderBody => 'Dobrá chvíle se ozvat.';

  @override
  String relationshipCheckInReminderTitle(String name) {
    return 'Ozvat se: $name?';
  }

  @override
  String get relationshipCheckInsLabel => 'Záznamy kontaktů';

  @override
  String relationshipCheckInTitle(String name) {
    return 'Kontakt s $name';
  }

  @override
  String relationshipCheckInVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videí',
      few: '$count videa',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get relationshipContactLinked => 'Kontaktní údaje zkopírovány';

  @override
  String get relationshipContactLinkFailed =>
      'Kontaktní údaje se nepodařilo uložit';

  @override
  String get relationshipContactMissing =>
      'Tento kontakt v tomto zařízení není';

  @override
  String get relationshipContactNoChanges => 'Není co nového zkopírovat';

  @override
  String relationshipCreateTask(String name) {
    return 'Přidat úkol pro osobu $name';
  }

  @override
  String get relationshipCreateTitle => 'Přidat osobu';

  @override
  String relationshipDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní po termínu',
      few: '$count dny po termínu',
      one: '1 den po termínu',
    );
    return '$_temp0';
  }

  @override
  String get relationshipDeleteConfirmMessage =>
      'Smažou se i všechny záznamy kontaktů. Tohle nelze vrátit zpět.';

  @override
  String relationshipDeleteConfirmTitle(String name) {
    return 'Smazat $name?';
  }

  @override
  String get relationshipDeleteMenuItem => 'Smazat osobu';

  @override
  String get relationshipDiscardChangesMessage =>
      'Zahodit změny? Nic z toho, co jsi zadal, se neuložilo.';

  @override
  String relationshipDueDay(String day) {
    return 'Do $day';
  }

  @override
  String get relationshipDueToday => 'Dnes na řadě';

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
  String get relationshipEditTitle => 'Upravit osobu';

  @override
  String get relationshipErrorCreateFailed =>
      'Osobu se nepodařilo uložit. Zkus to prosím znovu.';

  @override
  String get relationshipErrorDeleteFailed =>
      'Osobu se nepodařilo smazat. Zkus to prosím znovu.';

  @override
  String get relationshipErrorLinkTaskFailed =>
      'Úkol se nepodařilo propojit. Zkus to prosím znovu.';

  @override
  String get relationshipErrorUpdateFailed =>
      'Změny se nepodařilo uložit. Zkus to prosím znovu.';

  @override
  String get relationshipFormCategoryProfileHint =>
      'Pokud jejich agentovi sám nevybereš nastavení AI, připravuje přehledy s AI profilem této kategorie, nebo s tvým výchozím, když žádný neurčuje.';

  @override
  String get relationshipFormImportantBody =>
      'Zapne briefing, připomínky a chat. Poznámky z check-inů jdou agentovi, kontaktní údaje nikdy.';

  @override
  String relationshipFormImportantBodyNamed(String name) {
    return 'Zapne briefing, připomínky a chat pro osobu $name. Poznámky z check-inů jdou agentovi, kontaktní údaje nikdy.';
  }

  @override
  String get relationshipFormReachTitle => 'Jak je zastihnout';

  @override
  String get relationshipFormWhoTitle => 'Kdo';

  @override
  String get relationshipHealthNeedsAttention => 'Vyžaduje pozornost';

  @override
  String get relationshipHealthSteady => 'Stabilní';

  @override
  String get relationshipHealthStrained => 'Napjatý';

  @override
  String get relationshipHealthThriving => 'Vzkvétá';

  @override
  String get relationshipImportAction => 'Importovat z kontaktů';

  @override
  String relationshipImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Přidáno $count osob',
      few: 'Přidány $count osoby',
      one: 'Přidána 1 osoba',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportConfirmButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Přidat $count osob',
      few: 'Přidat $count osoby',
      one: 'Přidat 1 osobu',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportEmpty =>
      'V tomto zařízení nejsou žádné kontakty';

  @override
  String get relationshipImportFailed => 'Nepodařilo se přidat nikoho';

  @override
  String get relationshipImportGrantButton => 'Povolit přístup';

  @override
  String get relationshipImportImportantBody =>
      'Briefingy, připomínky a chat. Bez toho se nic nespustí samo.';

  @override
  String get relationshipImportNoMatches =>
      'Tvému hledání neodpovídají žádné kontakty';

  @override
  String get relationshipImportOpenSettings => 'Otevřít nastavení';

  @override
  String get relationshipImportPermissionBody =>
      'Lotti čte tvé kontakty jen po dobu, kdy je tento výběr otevřený, a zkopíruje jen lidi, které vybereš.';

  @override
  String get relationshipImportRetry => 'Zkusit znovu';

  @override
  String relationshipImportReviewButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zkontrolovat $count',
      few: 'Zkontrolovat $count',
      one: 'Zkontrolovat 1',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportReviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count vybraných osob · kontaktní údaje zůstanou v tomto zařízení',
      few: '$count vybrané osoby · kontaktní údaje zůstanou v tomto zařízení',
      one: '1 vybraná osoba · kontaktní údaje zůstanou v tomto zařízení',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportReviewTitle => 'Než je přidáš';

  @override
  String get relationshipImportSearchHint => 'Hledat kontakty';

  @override
  String get relationshipImportSelectHint =>
      'Zaškrtni lidi, které chceš přidat. V dalším kroku vybereš, u koho chceš připomínky.';

  @override
  String get relationshipImportSettingsBody =>
      'Přístup ke kontaktům je vypnutý. Zapni ho v nastavení systému, abys mohl lidi importovat.';

  @override
  String get relationshipImportTitle => 'Přidat lidi';

  @override
  String get relationshipImportUnsupported =>
      'Import kontaktů je dostupný na telefonech a tabletech. Kontaktní údaje sem zadej ručně.';

  @override
  String get relationshipJustAdded => 'Právě přidáno';

  @override
  String get relationshipKnownTermsBody =>
      'Lidé, zvířata a místa, o kterých v souvislosti s nimi mluvíš, oddělené středníky. Diktované check-iny je napíšou přesně takhle.';

  @override
  String get relationshipKnownTermsHint => 'Sam; Luna; Lisabon';

  @override
  String get relationshipKnownTermsLabel => 'Jména, která zmiňuješ';

  @override
  String relationshipLastSpoke(String time) {
    return 'naposledy mluvili $time';
  }

  @override
  String get relationshipLinkContact => 'Propojit kontakt';

  @override
  String get relationshipLinkedTasksLabel => 'Úkoly';

  @override
  String get relationshipLogCheckIn => 'Zaznamenat kontakt';

  @override
  String relationshipMeetingDefaultTitle(String name) {
    return 'Schůzka: $name';
  }

  @override
  String get relationshipMeetingSave => 'Naplánovat schůzku';

  @override
  String get relationshipMeetingSaveFailed =>
      'Schůzku se nepodařilo naplánovat.';

  @override
  String get relationshipMeetingStartsLabel => 'Začátek';

  @override
  String relationshipMeetingStartsSemantics(String time) {
    return 'Začátek: $time. Změnit';
  }

  @override
  String get relationshipMeetingTitleLabel => 'Název';

  @override
  String get relationshipMoreActions => 'Další akce';

  @override
  String get relationshipNameLabel => 'Jméno';

  @override
  String get relationshipNameRequired => 'Jméno je povinné';

  @override
  String relationshipNextDueOn(String day) {
    return 'Příště $day';
  }

  @override
  String get relationshipNextMeetingLabel => 'Příští schůzka';

  @override
  String relationshipNextTimeFromEarlier(String day) {
    return 'Z tvého check-inu $day';
  }

  @override
  String get relationshipNicknameLabel => 'Přezdívka';

  @override
  String get relationshipNoteHint =>
      'Kde jste se poznali, co má rád, nápad na dárek…';

  @override
  String get relationshipNotEnrolled => 'Bez připomínek';

  @override
  String get relationshipNotePin => 'Připnout k sekci O osobě';

  @override
  String get relationshipNoteSaveFailed => 'Poznámku se nepodařilo uložit.';

  @override
  String relationshipNoteSheetTitle(String name) {
    return 'Poznámka o osobě $name';
  }

  @override
  String get relationshipNotFound => 'Tahle osoba už není sledovaná.';

  @override
  String get relationshipPageLoadFailed => 'Stránka této osoby se nenačetla.';

  @override
  String get relationshipPayAttentionTo => 'Dávej pozor na';

  @override
  String get relationshipPhotoAddBanner => 'Přidat banner';

  @override
  String get relationshipPhotoAdjustCrop => 'Upravit ořez';

  @override
  String get relationshipPhotoBanner => 'Banner';

  @override
  String get relationshipPhotoCardTitle => 'Fotka';

  @override
  String get relationshipPhotoChange => 'Změnit';

  @override
  String get relationshipPhotoChoose => 'Vybrat z knihovny';

  @override
  String get relationshipPhotoDragToReposition => 'Tažením posuneš';

  @override
  String get relationshipPhotoFace => 'Obličej';

  @override
  String get relationshipPhotoPaste => 'Vložit';

  @override
  String get relationshipPhotoPrivacy =>
      'Jen na tvých zařízeních · agent ji nikdy nevidí';

  @override
  String get relationshipPhotoRemove => 'Odebrat fotku';

  @override
  String get relationshipPhotoRemoveAction => 'Odebrat';

  @override
  String get relationshipPhotoSaveFailed => 'Fotku se nepodařilo uložit';

  @override
  String get relationshipPhotoSectionIntro =>
      'Jen na tvých zařízeních · agent ji nikdy nevidí · změny se ukládají hned';

  @override
  String relationshipPhotoSheetTitle(String name) {
    return 'Fotka – $name';
  }

  @override
  String get relationshipPickerSearchHint => 'Hledat lidi';

  @override
  String relationshipPlanMeeting(String name) {
    return 'Naplánovat schůzku s osobou $name';
  }

  @override
  String relationshipPostCallAskCall(String name) {
    return 'Podařilo se ti zastihnout $name?';
  }

  @override
  String relationshipPostCallAskMessage(String name) {
    return 'Odešla tvoje zpráva pro $name?';
  }

  @override
  String get relationshipPostCallDismiss => 'Teď ne';

  @override
  String relationshipPostCallMeta(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'asi $minutes min',
      one: 'asi 1 min',
      zero: 'necelá minuta',
    );
    return 'začátek v $time · $_temp0';
  }

  @override
  String get relationshipPostCallYes => 'Ano, zapsat';

  @override
  String relationshipProposalAdded(String title) {
    return 'Přidáno → $title';
  }

  @override
  String relationshipProposalEvidence(String date) {
    return 'Z kontaktu dne $date';
  }

  @override
  String get relationshipProposalUndoFailed =>
      'Akci se nepodařilo vrátit. Úkol se možná změnil.';

  @override
  String get relationshipReachPrivacy =>
      'Zůstává v tomto zařízení · nikdy se nesdílí s AI';

  @override
  String get relationshipRelinkContact => 'Propojit jiný kontakt';

  @override
  String get relationshipReminderPausedBody =>
      'Pak se vrátí, pokud předtím nezaznamenáš kontakt.';

  @override
  String relationshipReminderPausedTitle(String time) {
    return 'Připomínka pozastavena do $time';
  }

  @override
  String get relationshipReminderSnoozeLonger => 'Odložit na déle';

  @override
  String get relationshipRemindersOfferTitle => 'Připomínky a briefingy';

  @override
  String relationshipRemindersPillSemantics(String cadence) {
    return 'Připomínky: $cadence. Klepnutím změníš.';
  }

  @override
  String get relationshipRemindersSheetTitle => 'Připomínky';

  @override
  String get relationshipRemindersSwitchLabel =>
      'Připomínej mi, ať zůstaneme v kontaktu';

  @override
  String get relationshipsEmptyHint =>
      'Po rozhovoru si zapiš pár slov. Lotti ti ukáže, s kým už dlouho nejsi v kontaktu, a když chceš, připomene ti to.';

  @override
  String get relationshipsEmptyState =>
      'Přidej lidi, se kterými chceš zůstat v kontaktu.';

  @override
  String get relationshipsGroupDue => 'Na řadě';

  @override
  String get relationshipsLoadFailed => 'Tvoji lidé se nenačetli.';

  @override
  String get relationshipSortThis => 'Roztřídit';

  @override
  String get relationshipsPageTitle => 'Lidé';

  @override
  String relationshipsSearchNoMatch(String query) {
    return 'Nikdo neodpovídá „$query“';
  }

  @override
  String get relationshipsSelectPersonHint =>
      'Vyber osobu a zobrazí se její stránka.';

  @override
  String get relationshipsSummaryDueNow => 'Teď na řadě';

  @override
  String relationshipsSummaryEnrolled(int count) {
    return '/ $count s připomínkami';
  }

  @override
  String relationshipsSummaryNextDue(String name, String day) {
    return 'Další: $name · $day';
  }

  @override
  String get relationshipsSummaryNextDueCaption => 'Další na řadě';

  @override
  String get relationshipsSummaryNoneDue => 'Nikdo není na řadě';

  @override
  String relationshipsSummaryNotEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count osob bez připomínek',
      few: '$count osoby bez připomínek',
      one: '1 osoba bez připomínek',
    );
    return '$_temp0';
  }

  @override
  String get relationshipStatusActive => 'Aktivní';

  @override
  String get relationshipStatusArchived => 'Archivované';

  @override
  String get relationshipStatusDormant => 'Spící';

  @override
  String get relationshipStatusFieldLabel => 'Stav';

  @override
  String relationshipStatusLineAdded(String cadence) {
    return 'Právě přidáno · $cadence';
  }

  @override
  String relationshipStatusLineAddedFirstDue(String cadence, String day) {
    return 'Právě přidáno · $cadence · poprvé do $day';
  }

  @override
  String get relationshipStatusLineAddedNoCadence => 'Právě přidáno';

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
    return 'Zatím tu nic není. Promluv po rozhovoru s $name, nebo přidej poznámku, úkol či fotky.';
  }

  @override
  String get relationshipTimelineFilterAll => 'Vše';

  @override
  String get relationshipTimelineFilterEmpty =>
      'S tímto filtrem tu zatím nic není.';

  @override
  String get relationshipTimelineFilterMeetings => 'Události';

  @override
  String get relationshipTimelineFilterNotes => 'Poznámky';

  @override
  String get relationshipTimelineFilterPhotos => 'Fotky';

  @override
  String get relationshipTimelineMeeting => 'Událost';

  @override
  String get relationshipTimelineMeetingCalledOff => 'Zrušeno';

  @override
  String get relationshipTimelineNote => 'Poznámka';

  @override
  String relationshipTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get relationshipTimelineShowAll => 'Zobrazit vše';

  @override
  String get relationshipTimelineTask => 'Úkol';

  @override
  String relationshipTimelineTaskDoneAt(String time) {
    return 'Hotovo $time';
  }

  @override
  String relationshipTimelineTaskOverdue(String day) {
    return 'Po termínu od $day';
  }

  @override
  String get relationshipTimelineThisWeek => 'Tento týden';

  @override
  String get relationshipTimelineTitle => 'Časová osa';

  @override
  String get relationshipTimelineToday => 'Dnes';

  @override
  String get relationshipTimelineUpcoming => 'Nadcházející';

  @override
  String get relationshipTimelineVoiceNote => 'Hlasová poznámka';

  @override
  String get relationshipTimestampToday => 'Dnes';

  @override
  String get relationshipTimestampYesterday => 'Včera';

  @override
  String get relationshipTryAgain => 'Zkusit znovu';

  @override
  String get relationshipTurnOnReminders => 'Zapnout připomínky';

  @override
  String get relationshipTurnRemindersOff => 'Vypnout připomínky';

  @override
  String get relationshipUpdateFromContact => 'Aktualizovat z kontaktu';

  @override
  String get reportTodoAddFailed =>
      'Nepodařilo se přidat do kontrolního seznamu';

  @override
  String get reportTodoAddToChecklist => 'Přidat do kontrolního seznamu';

  @override
  String get reportTodoOnChecklist => 'Je v kontrolním seznamu';

  @override
  String get researchPromptGenerationCardTitle => 'Prompt pro výzkum';

  @override
  String get saveButton => 'Uložit';

  @override
  String get saveButtonLabel => 'Uložit';

  @override
  String get saveFailedRetry => 'To se neuložilo — zkus to prosím znovu.';

  @override
  String get saveLabel => 'Uložit';

  @override
  String get saveShortcutTooltip => 'Uložit — Ctrl+S (⌘S na Macu)';

  @override
  String get saveSuccessful => 'Úspěšně uloženo';

  @override
  String get searchHint => 'Hledat...';

  @override
  String get searchRelatedByMeaningSection => 'Významově související';

  @override
  String get searchTasksHint => 'Hledat úkoly…';

  @override
  String get selectButton => 'Vybrat';

  @override
  String get selectColor => 'Vyber barvu';

  @override
  String get selectLanguage => 'Vybrat jazyk';

  @override
  String get sessionRatingCardLabel => 'Hodnocení sezení';

  @override
  String get sessionRatingChallengeJustRight => 'Tak akorát';

  @override
  String get sessionRatingChallengeTooEasy => 'Příliš snadné';

  @override
  String get sessionRatingChallengeTooHard => 'Příliš náročné';

  @override
  String get sessionRatingDifficultyLabel => 'Tato práce byla...';

  @override
  String get sessionRatingEditButton => 'Upravit hodnocení';

  @override
  String get sessionRatingEnergyQuestion => 'Kolik jsi měl/a energie?';

  @override
  String get sessionRatingFocusQuestion =>
      'Jak dobře ses dokázal/a soustředit?';

  @override
  String get sessionRatingNoteHint => 'Krátká poznámka (volitelné)';

  @override
  String get sessionRatingProductivityQuestion =>
      'Jak produktivní bylo toto sezení?';

  @override
  String get sessionRatingRateAction => 'Ohodnotit sezení';

  @override
  String get sessionRatingSaveButton => 'Uložit';

  @override
  String get sessionRatingSaveError =>
      'Nepodařilo se uložit hodnocení. Zkuste to prosím znovu.';

  @override
  String get sessionRatingSkipButton => 'Přeskočit';

  @override
  String get sessionRatingTitle => 'Ohodnoť toto sezení';

  @override
  String get sessionRatingViewAction => 'Zobrazit hodnocení';

  @override
  String get settingsAboutAppInformation => 'Informace o aplikaci';

  @override
  String get settingsAboutAppTagline => 'Tvůj osobní deník';

  @override
  String get settingsAboutBuildType => 'Typ sestavení';

  @override
  String get settingsAboutDailyOsPersonalizationTitle =>
      'Přizpůsobení Daily OS';

  @override
  String get settingsAboutDailyOsUserNameHelper =>
      'Používá se pro pozdrav Daily OS a synchronizuje se mezi tvými zařízeními.';

  @override
  String get settingsAboutDailyOsUserNameLabel => 'Tvoje jméno';

  @override
  String get settingsAboutJournalEntries => 'Záznamy v deníku';

  @override
  String get settingsAboutPlatform => 'Platforma';

  @override
  String get settingsAboutTitle => 'O Lotti';

  @override
  String get settingsAboutVersion => 'Verze';

  @override
  String get settingsAboutYourData => 'Tvoje data';

  @override
  String get settingsAdvancedAboutSubtitle => 'Zjisti více o aplikaci Lotti';

  @override
  String get settingsAdvancedHealthImportSubtitle =>
      'Importuj zdravotní údaje z externích zdrojů';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Provádějte údržbové úkoly pro optimalizaci výkonu aplikace';

  @override
  String get settingsAdvancedManualLanguageSubtitle =>
      'Vyber jazyk, ve kterém se má otevřít příručka Lotti';

  @override
  String get settingsAdvancedOutboxSubtitle => 'Spravuj položky synchronizace';

  @override
  String get settingsAdvancedSubtitle => 'Pokročilá nastavení a údržba';

  @override
  String get settingsAdvancedTitle => 'Pokročilá nastavení';

  @override
  String get settingsAgentsInstancesSubtitle => 'Běžící agenti';

  @override
  String get settingsAgentsPendingWakesSubtitle => 'Naplánované wake timery';

  @override
  String get settingsAgentsSoulsSubtitle => 'Dlouhodobé osobnosti agentů';

  @override
  String get settingsAgentsTemplatesSubtitle => 'Sdílené šablony agentů';

  @override
  String get settingsAiModelsSubtitle =>
      'Modely a schopnosti podle poskytovatele';

  @override
  String get settingsAiModelsTitle => 'Modely';

  @override
  String get settingsAiProfilesSubtitle => 'Poskytovatelé a modely';

  @override
  String get settingsAiProfilesTitle => 'Inferenční profily';

  @override
  String get settingsAiProvidersSubtitle =>
      'Připojení poskytovatelé AI a klíče';

  @override
  String get settingsAiProvidersTitle => 'Poskytovatelé';

  @override
  String get settingsAiSkillsSubtitle => 'Jak agent píše dokumenty';

  @override
  String get settingsAiSubtitle =>
      'Konfigurace poskytovatelů AI, modelů a promptů';

  @override
  String get settingsAiTitle => 'Nastavení AI';

  @override
  String get settingsAiUsageSubtitle => 'Náklady, energie a CO₂e AI volání';

  @override
  String get settingsAiUsageTitle => 'Využití a dopad';

  @override
  String get settingsBeamPageEditModelTitle => 'Upravit model';

  @override
  String get settingsBeamPageEditProfileTitle => 'Upravit profil';

  @override
  String get settingsCategoriesCreateTitle => 'Vytvořit kategorii';

  @override
  String get settingsCategoriesDetailsLabel => 'Upravit kategorii';

  @override
  String get settingsCategoriesEmptyState => 'Zatím žádné kategorie';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Vytvoř kategorii pro organizaci svých záznamů';

  @override
  String get settingsCategoriesErrorLoading => 'Chyba při načítání kategorií';

  @override
  String get settingsCategoriesNameLabel => 'Název kategorie';

  @override
  String settingsCategoriesNoMatchQuery(String query) {
    return 'Žádné kategorie neodpovídají dotazu \"$query\"';
  }

  @override
  String get settingsCategoriesSearchHint => 'Hledat kategorie…';

  @override
  String get settingsCategoriesSubtitle => 'Kategorie s nastavením AI';

  @override
  String settingsCategoriesTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count úkolů',
      few: '$count úkoly',
      one: '$count úkol',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTitle => 'Kategorie';

  @override
  String get settingsCelebrationsChecklistDescription =>
      'Cuknutí a jiskry, když odškrtneš položku';

  @override
  String get settingsCelebrationsChecklistTitle => 'Položky seznamu';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Přizpůsobit';

  @override
  String get settingsCelebrationsCustomizeTooltip => 'Přizpůsobit tento styl';

  @override
  String get settingsCelebrationsEnabledDescription =>
      'Hlavní vypínač efektů dokončení. Vypnuto skryje všechny animace; haptika má vlastní přepínač.';

  @override
  String get settingsCelebrationsEnabledTitle => 'Animace dokončení';

  @override
  String get settingsCelebrationsGroupLook => 'Vzhled';

  @override
  String get settingsCelebrationsGroupMotion => 'Pohyb';

  @override
  String get settingsCelebrationsGroupShape => 'Tvar';

  @override
  String get settingsCelebrationsHabitsDescription =>
      'Záře a jiskry, když dokončíš návyk';

  @override
  String get settingsCelebrationsHabitsTitle => 'Návyky';

  @override
  String get settingsCelebrationsHapticsDescription =>
      'Krátké zavibrování, když něco dokončíš – nezávislé na animaci.';

  @override
  String get settingsCelebrationsHapticsTitle => 'Haptika při dokončení';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Středová mezera';

  @override
  String get settingsCelebrationsKnobCount => 'Částice';

  @override
  String get settingsCelebrationsKnobDescClearCenter => 'Volné místo uprostřed';

  @override
  String get settingsCelebrationsKnobDescCount => 'Kolik částic vylétne';

  @override
  String get settingsCelebrationsKnobDescFallout => 'Jak daleko jiskry padají';

  @override
  String get settingsCelebrationsKnobDescFanSpread => 'Šířka vějíře';

  @override
  String get settingsCelebrationsKnobDescGlow => 'Síla záře';

  @override
  String get settingsCelebrationsKnobDescGravity => 'Jak rychle padají';

  @override
  String get settingsCelebrationsKnobDescHalo => 'Síla svatozáře';

  @override
  String get settingsCelebrationsKnobDescInnerRing =>
      'Velikost vnitřního prstence';

  @override
  String get settingsCelebrationsKnobDescLaunch => 'Prodleva před výbuchem';

  @override
  String get settingsCelebrationsKnobDescPop => 'Kdy prasknou';

  @override
  String get settingsCelebrationsKnobDescReach => 'Jak daleko doletí';

  @override
  String get settingsCelebrationsKnobDescRise => 'Jak vysoko stoupají';

  @override
  String get settingsCelebrationsKnobDescSize => 'Jak velká je každá částice';

  @override
  String get settingsCelebrationsKnobDescSpeedSpread => 'Rozdíl v rychlosti';

  @override
  String get settingsCelebrationsKnobDescSpin => 'Jak rychle se točí';

  @override
  String get settingsCelebrationsKnobDescSpread => 'Šířka rozstřiku';

  @override
  String get settingsCelebrationsKnobDescSway => 'Jak moc se kývají';

  @override
  String get settingsCelebrationsKnobDescSwell => 'Jak moc rostou';

  @override
  String get settingsCelebrationsKnobDescTrail => 'Délka stopy';

  @override
  String get settingsCelebrationsKnobDescTwinkle => 'Jak moc se třpytí';

  @override
  String get settingsCelebrationsKnobDescUpward => 'Jak silně stoupají';

  @override
  String get settingsCelebrationsKnobDescWobble => 'Jak moc se viklají';

  @override
  String get settingsCelebrationsKnobFallout => 'Dopad';

  @override
  String get settingsCelebrationsKnobFanSpread => 'Rozevření vějíře';

  @override
  String get settingsCelebrationsKnobGlow => 'Záře';

  @override
  String get settingsCelebrationsKnobGravity => 'Gravitace';

  @override
  String get settingsCelebrationsKnobHalo => 'Halo';

  @override
  String get settingsCelebrationsKnobInnerRing => 'Vnitřní prstenec';

  @override
  String get settingsCelebrationsKnobLaunch => 'Čas startu';

  @override
  String get settingsCelebrationsKnobPop => 'Bod prasknutí';

  @override
  String get settingsCelebrationsKnobReach => 'Dosah';

  @override
  String get settingsCelebrationsKnobRise => 'Výška stoupání';

  @override
  String get settingsCelebrationsKnobSize => 'Velikost';

  @override
  String get settingsCelebrationsKnobSpeedSpread => 'Proměnlivost rychlosti';

  @override
  String get settingsCelebrationsKnobSpin => 'Rotace';

  @override
  String get settingsCelebrationsKnobSpread => 'Úhel rozptylu';

  @override
  String get settingsCelebrationsKnobSway => 'Houpání';

  @override
  String get settingsCelebrationsKnobSwell => 'Bobtnání';

  @override
  String get settingsCelebrationsKnobTrail => 'Délka stopy';

  @override
  String get settingsCelebrationsKnobTwinkle => 'Třpyt';

  @override
  String get settingsCelebrationsKnobUpward => 'Stoupání';

  @override
  String get settingsCelebrationsKnobWobble => 'Chvění';

  @override
  String get settingsCelebrationsPlaygroundHint =>
      'Klepni na zvýrazněný řádek pro náhled';

  @override
  String get settingsCelebrationsPlaygroundLiveNote =>
      'Změny se okamžitě uloží a použijí všude';

  @override
  String get settingsCelebrationsPreviewChecklistItem => 'Odškrtni mě';

  @override
  String get settingsCelebrationsPreviewDescription =>
      'Klepnutím na ovládací prvek přehraješ svůj styl.';

  @override
  String get settingsCelebrationsPreviewDone => 'Hotovo';

  @override
  String get settingsCelebrationsPreviewHabit => 'Návyk';

  @override
  String get settingsCelebrationsPreviewSample1 => 'Ranní procházka';

  @override
  String get settingsCelebrationsPreviewSample2 => 'Dokončit zprávu';

  @override
  String get settingsCelebrationsPreviewSample3 => 'Zalít rostliny';

  @override
  String get settingsCelebrationsPreviewTitle => 'Vyzkoušet';

  @override
  String get settingsCelebrationsReplay => 'Přehrát znovu';

  @override
  String get settingsCelebrationsResetToast => 'Styl obnoven na výchozí';

  @override
  String get settingsCelebrationsResetToDefault => 'Obnovit výchozí';

  @override
  String get settingsCelebrationsResetUndo => 'Zpět';

  @override
  String get settingsCelebrationsSectionDescription =>
      'Malá oslava, když něco dokončíš. Když některou vypneš, dokončení (i jeho vibrace) zůstane — jen se vynechá animace.';

  @override
  String get settingsCelebrationsSectionTitle => 'Oslavy při dokončení';

  @override
  String get settingsCelebrationsStyleDescription =>
      'Klepnutím na kartu zobrazíš náhled stylu a vybereš ho.';

  @override
  String get settingsCelebrationsStyleTitle => 'Styl';

  @override
  String get settingsCelebrationsSubtitle => 'Oslavy při dokončení';

  @override
  String get settingsCelebrationsTasksDescription =>
      'Záře a jiskry, když přesuneš úkol na Hotovo';

  @override
  String get settingsCelebrationsTasksTitle => 'Úkoly';

  @override
  String get settingsCelebrationsTitle => 'Animace';

  @override
  String get settingsCelebrationsVariantBubbles => 'Bubliny';

  @override
  String get settingsCelebrationsVariantCombine => 'Zkombinovat dva';

  @override
  String get settingsCelebrationsVariantCombineDescription =>
      'Pokaždé dva náhodné styly přes sebe';

  @override
  String get settingsCelebrationsVariantConfetti => 'Konfety';

  @override
  String get settingsCelebrationsVariantEmbers => 'Žhavé uhlíky';

  @override
  String get settingsCelebrationsVariantFireworks => 'Ohňostroj';

  @override
  String get settingsCelebrationsVariantRandom => 'Náhodně';

  @override
  String get settingsCelebrationsVariantRandomDescription =>
      'Pokaždé jiný styl';

  @override
  String get settingsCelebrationsVariantSparks => 'Jiskry';

  @override
  String get settingsCompanionSubtitle => 'Vzhled, hlas a povaha';

  @override
  String get settingsCompanionTitle => 'Společník';

  @override
  String get settingsConflictsTitle => 'Konflikty synchronizace';

  @override
  String get settingsDashboardDetailsLabel => 'Upravit panel';

  @override
  String get settingsDashboardSaveLabel => 'Uložit';

  @override
  String get settingsDashboardsCreateTitle => 'Vytvořit panel';

  @override
  String get settingsDashboardsEmptyState => 'Zatím žádné panely';

  @override
  String get settingsDashboardsEmptyStateHint =>
      'Klepni na tlačítko + a vytvoř první panel.';

  @override
  String get settingsDashboardsErrorLoading => 'Chyba při načítání panelů';

  @override
  String settingsDashboardsNoMatchQuery(String query) {
    return 'Žádný panel neodpovídá \"$query\"';
  }

  @override
  String get settingsDashboardsSearchHint => 'Hledat panely';

  @override
  String get settingsDashboardsSubtitle => 'Přizpůsob si zobrazení panelu';

  @override
  String get settingsDashboardsTitle => 'Panely';

  @override
  String settingsDefinitionCreatedAt(String timestamp) {
    return 'Vytvořeno $timestamp';
  }

  @override
  String get settingsDefinitionsSubtitle =>
      'Návyky, kategorie, štítky, panely a měřitelné údaje';

  @override
  String get settingsDefinitionsTitle => 'Definice';

  @override
  String settingsDefinitionUpdatedAt(String timestamp) {
    return 'Naposledy upraveno $timestamp';
  }

  @override
  String get settingsFlagsEmptySearch =>
      'Žádné příznaky neodpovídají vašemu hledání';

  @override
  String get settingsFlagsEmptySearchSectionsHint =>
      'Hledáš Návyky, Projekty nebo Daily OS? Najdeš je v Nastavení → Sekce.';

  @override
  String get settingsFlagsGroupAdvanced => 'POKROČILÉ A EXPERIMENTÁLNÍ';

  @override
  String get settingsFlagsGroupPreferences => 'PŘEDVOLBY';

  @override
  String get settingsFlagsSearchHint => 'Hledat příznaky';

  @override
  String get settingsFlagsSubtitle => 'Konfigurace příznaků a možností';

  @override
  String get settingsFlagsTitle => 'Konfigurační příznaky';

  @override
  String get settingsGitHubSubtitle =>
      'Tvůj token pro propojení pull requestů s úkoly';

  @override
  String get settingsGitHubTitle => 'GitHub';

  @override
  String get settingsHabitsCreateTitle => 'Vytvořit návyk';

  @override
  String get settingsHabitsDeleteTooltip => 'Smazat návyk';

  @override
  String get settingsHabitsDescriptionLabel => 'Popis (volitelné)';

  @override
  String get settingsHabitsEmptyState => 'Zatím žádné návyky';

  @override
  String get settingsHabitsEmptyStateHint =>
      'Klepněte na tlačítko + pro vytvoření prvního návyku.';

  @override
  String get settingsHabitsErrorLoading => 'Chyba při načítání návyků';

  @override
  String get settingsHabitsNameLabel => 'Název návyku';

  @override
  String settingsHabitsNoMatchQuery(String query) {
    return 'Žádný návyk neodpovídá \"$query\"';
  }

  @override
  String get settingsHabitsPrivateLabel => 'Soukromé: ';

  @override
  String get settingsHabitsSaveLabel => 'Uložit';

  @override
  String get settingsHabitsSearchHint => 'Hledat návyky';

  @override
  String get settingsHabitsSubtitle => 'Spravovat návyky a rutiny';

  @override
  String get settingsHabitsTitle => 'Návyky';

  @override
  String get settingsHealthImportAccessHint =>
      'Některá data se nepodařilo načíst. Pokud jsi přístup Lotti vypnul v nastavení soukromí zdraví na svém zařízení, Lotti o něj už nemůže požádat znovu — zapni ho tam.';

  @override
  String get settingsHealthImportActivity => 'Aktivita';

  @override
  String get settingsHealthImportActivityDescription =>
      'Kroky, vyšlapaná patra a ušlá vzdálenost';

  @override
  String get settingsHealthImportAll => 'Importovat vše';

  @override
  String get settingsHealthImportBloodPressure => 'Krevní tlak';

  @override
  String get settingsHealthImportBloodPressureDescription =>
      'Systolické a diastolické hodnoty';

  @override
  String get settingsHealthImportBodyMeasurement => 'Tělesné míry';

  @override
  String get settingsHealthImportBodyMeasurementDescription =>
      'Váha, tělesný tuk, BMI a výška';

  @override
  String get settingsHealthImportDataSectionTitle => 'Data k importu';

  @override
  String get settingsHealthImportFromDate => 'Začátek';

  @override
  String get settingsHealthImportHeartRate => 'Tepová frekvence';

  @override
  String get settingsHealthImportHeartRateDescription =>
      'Klidový tep, tep při chůzi a jeho variabilita';

  @override
  String get settingsHealthImportOpenSettings => 'Otevřít nastavení';

  @override
  String settingsHealthImportQuickRange(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Posledních $days dnů',
      few: 'Poslední $days dny',
      one: 'Poslední den',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportRangeSectionTitle => 'Období';

  @override
  String get settingsHealthImportSleep => 'Spánek';

  @override
  String get settingsHealthImportSleepDescription =>
      'Čas v posteli a fáze spánku';

  @override
  String get settingsHealthImportStatusFailed =>
      'Import selhal — zkontroluj protokoly';

  @override
  String settingsHealthImportStatusImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importováno $count hodnot',
      few: 'Importovány $count hodnoty',
      one: '1 hodnota importována',
      zero: 'Žádné nové hodnoty',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportStatusNoDataOrAccess =>
      'Žádná data — zkontroluj přístup Lotti ve zdravotní aplikaci';

  @override
  String get settingsHealthImportStatusPermissionDenied =>
      'Přístup odepřen — povol Lotti ve své zdravotní aplikaci';

  @override
  String get settingsHealthImportStatusRunning => 'Importuje se…';

  @override
  String get settingsHealthImportStatusUnsupportedType =>
      'Tento typ dat už není podporován';

  @override
  String get settingsHealthImportSubtitle =>
      'Import z Apple Health nebo Health Connect';

  @override
  String get settingsHealthImportTitle => 'Import zdraví';

  @override
  String get settingsHealthImportToDate => 'Konec';

  @override
  String get settingsHealthImportUnavailable =>
      'Zdravotní data jsou dostupná jen na iOS a Androidu';

  @override
  String get settingsHealthImportWorkout => 'Tréninky';

  @override
  String get settingsHealthImportWorkoutDescription =>
      'Tréninky se vzdáleností a spálenou energií';

  @override
  String get settingsKeyboardShortcutsSubtitle =>
      'Nauč se klávesové kombinace pro rychlejší navigaci a úpravy na počítači';

  @override
  String get settingsKeyboardShortcutsTitle => 'Klávesové zkratky';

  @override
  String get settingsLabelsCategoriesAdd => 'Přidat kategorii';

  @override
  String get settingsLabelsCategoriesHeading => 'Použitelné kategorie';

  @override
  String get settingsLabelsCategoriesNone => 'Platí pro všechny kategorie';

  @override
  String get settingsLabelsCategoriesRemoveTooltip => 'Odstranit';

  @override
  String get settingsLabelsColorHeading => 'Barva';

  @override
  String get settingsLabelsColorSubheading => 'Rychlé přednastavení';

  @override
  String get settingsLabelsCreateTitle => 'Vytvořit štítek';

  @override
  String get settingsLabelsDeleteConfirmAction => 'Smazat';

  @override
  String settingsLabelsDeleteConfirmMessage(Object labelName) {
    return 'Opravdu chcete smazat štítek \"$labelName\"? Úkoly s tímto štítkem ztratí přiřazení.';
  }

  @override
  String get settingsLabelsDeleteConfirmTitle => 'Smazat štítek';

  @override
  String settingsLabelsDeleteSuccess(Object labelName) {
    return 'Štítek \"$labelName\" smazán';
  }

  @override
  String get settingsLabelsDescriptionHint =>
      'Vysvětli, kdy použít tento štítek';

  @override
  String get settingsLabelsDescriptionLabel => 'Popis (volitelné)';

  @override
  String get settingsLabelsEditTitle => 'Upravit štítek';

  @override
  String get settingsLabelsEmptyState => 'Zatím žádné štítky';

  @override
  String get settingsLabelsEmptyStateHint =>
      'Klepněte na tlačítko + pro vytvoření prvního štítku.';

  @override
  String get settingsLabelsErrorLoading => 'Nepodařilo se načíst štítky';

  @override
  String get settingsLabelsNameHint =>
      'Chyba, Zabránění vydání, Synchronizace…';

  @override
  String get settingsLabelsNameLabel => 'Název štítku';

  @override
  String settingsLabelsNoMatchCreate(String query) {
    return 'Vytvořit štítek \"$query\"';
  }

  @override
  String settingsLabelsNoMatchQuery(String query) {
    return 'Žádný štítek neodpovídá \"$query\"';
  }

  @override
  String get settingsLabelsPrivateDescription =>
      'Viditelné pouze při zobrazení soukromých záznamů';

  @override
  String get settingsLabelsPrivateTitle => 'Soukromé';

  @override
  String get settingsLabelsSearchHint => 'Hledat štítky';

  @override
  String get settingsLabelsSubtitle => 'Organizuj úkoly barevnými štítky';

  @override
  String get settingsLabelsTitle => 'Štítky';

  @override
  String settingsLabelsUsageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count úkolů',
      few: '$count úkoly',
      one: '1 úkol',
    );
    return '$_temp0';
  }

  @override
  String get settingsLoggingDomainsSubtitle =>
      'Nastav, které oblasti zapisují do logu';

  @override
  String get settingsLoggingDomainsTitle => 'Oblasti protokolování';

  @override
  String get settingsLoggingGlobalToggle => 'Zapnout protokolování';

  @override
  String get settingsLoggingGlobalToggleSubtitle =>
      'Hlavní přepínač pro veškeré protokolování';

  @override
  String get settingsLoggingSlowQueries => 'Pomalé databázové dotazy';

  @override
  String get settingsLoggingSlowQueriesSubtitle =>
      'Pomalé dotazy se zapisují do slow_queries-YYYY-MM-DD.log';

  @override
  String get settingsMaintenanceOnboardingAnimationGallerySubtitle =>
      'Porovnej uvítací animace a stránku připojení živě (ladění)';

  @override
  String get settingsMaintenanceOnboardingAnimationGalleryTitle =>
      'Galerie animací onboardingu';

  @override
  String get settingsMaintenanceOnboardingWelcomeSubtitle =>
      'Náhled uvítání FTUE a dlaždic poskytovatelů (ladění)';

  @override
  String get settingsMaintenanceOnboardingWelcomeTitle =>
      'Zobrazit uvítání onboardingu';

  @override
  String get settingsMaintenanceTitle => 'Údržba';

  @override
  String get settingsManualLanguageCzechTitle => 'Čeština';

  @override
  String get settingsManualLanguageDanishTitle => 'Dánština';

  @override
  String get settingsManualLanguageDutchTitle => 'Nizozemština';

  @override
  String get settingsManualLanguageEnglishTitle => 'Angličtina';

  @override
  String get settingsManualLanguageFollowSystemSubtitle =>
      'Použij jazyk zařízení v Lotti i v příručce, pokud je podporován; jinak angličtinu.';

  @override
  String get settingsManualLanguageFollowSystemTitle =>
      'Používat jazyk systému';

  @override
  String get settingsManualLanguageFrenchTitle => 'Francouzština';

  @override
  String get settingsManualLanguageGermanTitle => 'Němčina';

  @override
  String get settingsManualLanguageItalianTitle => 'Italština';

  @override
  String get settingsManualLanguagePortugueseTitle => 'Portugalština';

  @override
  String get settingsManualLanguageRomanianTitle => 'Rumunština';

  @override
  String get settingsManualLanguageSpanishTitle => 'Španělština';

  @override
  String get settingsManualLanguageSwedishTitle => 'Švédština';

  @override
  String get settingsManualLanguageTitle => 'Jazyk';

  @override
  String get settingsMatrixAcceptVerificationLabel =>
      'Jiné zařízení zobrazuje emoji, pokračovat';

  @override
  String get settingsMatrixCancel => 'Zrušit';

  @override
  String get settingsMatrixContinueVerificationLabel =>
      'Pro pokračování přijmi na jiném zařízení';

  @override
  String get settingsMatrixDiagnosticCopied =>
      'Diagnostické informace zkopírovány do schránky';

  @override
  String get settingsMatrixDiagnosticCopyButton => 'Kopírovat do schránky';

  @override
  String get settingsMatrixDiagnosticDialogTitle =>
      'Diagnostické informace synchronizace';

  @override
  String get settingsMatrixDiagnosticShowButton => 'Technické podrobnosti';

  @override
  String get settingsMatrixLastUpdated => 'Naposledy aktualizováno:';

  @override
  String get settingsMatrixMaintenanceSubtitle => 'Údržba a obnova Matrixu';

  @override
  String get settingsMatrixMaintenanceTitle => 'Údržba';

  @override
  String get settingsMatrixMetrics => 'Metriky synchronizace';

  @override
  String get settingsMatrixNextPage => 'Další stránka';

  @override
  String get settingsMatrixPreviousPage => 'Předchozí stránka';

  @override
  String get settingsMatrixSentMessagesLabel => 'Odeslané zprávy:';

  @override
  String settingsMatrixSentMessageType(String eventType) {
    return 'Odesláno ($eventType)';
  }

  @override
  String get settingsMatrixStartVerificationLabel => 'Spustit ověření';

  @override
  String get settingsMatrixStatsTitle => 'Statistiky Matrix';

  @override
  String get settingsMatrixTitle => 'Nastavení synchronizace';

  @override
  String get settingsMatrixVerificationCancelledLabel =>
      'Zrušeno na jiném zařízení...';

  @override
  String get settingsMatrixVerificationSuccessConfirm => 'Rozumím';

  @override
  String get settingsMatrixVerifyLabel => 'Ověřit';

  @override
  String get settingsMeasurableAggregationHelper =>
      'Jak se záznamy jednoho dne kombinují v grafech';

  @override
  String get settingsMeasurableAggregationLabel => 'Výchozí agregace';

  @override
  String get settingsMeasurableChoiceAdd => 'Přidat volbu';

  @override
  String settingsMeasurableChoiceArchive(String title) {
    return 'Archivovat $title';
  }

  @override
  String get settingsMeasurableChoiceNameHint => 'Název volby';

  @override
  String get settingsMeasurableChoiceNameRequired => 'Pojmenuj tuto volbu';

  @override
  String settingsMeasurableChoiceReorder(String title) {
    return 'Přesunout $title';
  }

  @override
  String settingsMeasurableChoiceRestore(String title) {
    return 'Obnovit $title';
  }

  @override
  String get settingsMeasurableChoicesArchivedDescription =>
      'Při zaznamenávání skryté; položky, které je použily, dál ukazují jejich název.';

  @override
  String get settingsMeasurableChoicesArchivedTitle => 'Archivované volby';

  @override
  String get settingsMeasurableChoicesDescription =>
      'Při zaznamenávání si jednu vybereš. Kdykoli je můžeš přejmenovat nebo přeuspořádat – už zaznamenané položky si svou volbu ponechají.';

  @override
  String get settingsMeasurableChoicesRequired => 'Přidej alespoň jednu volbu';

  @override
  String get settingsMeasurableChoicesTitle => 'Volby';

  @override
  String get settingsMeasurableDeleteTooltip => 'Smazat měřitelný typ';

  @override
  String get settingsMeasurableDescriptionLabel => 'Popis (volitelné)';

  @override
  String get settingsMeasurableDetailsLabel => 'Upravit měřitelný typ';

  @override
  String get settingsMeasurableNameLabel => 'Název měřitelného';

  @override
  String get settingsMeasurablePrivateLabel => 'Soukromé: ';

  @override
  String get settingsMeasurableSaveLabel => 'Uložit';

  @override
  String get settingsMeasurablesCreateTitle => 'Vytvořit měřitelný typ';

  @override
  String get settingsMeasurablesEmptyState => 'Zatím žádné měřitelné typy';

  @override
  String get settingsMeasurablesEmptyStateHint =>
      'Měřitelné typy jsou hodnoty sledované v čase — váha, voda, kroky nebo volba jako to, jak odpočatě se cítíš.';

  @override
  String get settingsMeasurablesErrorLoading =>
      'Chyba při načítání měřitelných typů';

  @override
  String settingsMeasurablesNoMatchQuery(String query) {
    return 'Žádný měřitelný typ neodpovídá \"$query\"';
  }

  @override
  String get settingsMeasurablesSearchHint => 'Hledat měřitelné typy';

  @override
  String get settingsMeasurablesSubtitle =>
      'Konfigurace měřitelných datových typů';

  @override
  String get settingsMeasurablesTitle => 'Měřitelné typy';

  @override
  String get settingsMeasurableUnitLabel => 'Zkratka jednotky (volitelné)';

  @override
  String get settingsMeasurableValueKindChoice => 'Volba';

  @override
  String get settingsMeasurableValueKindHelper =>
      'Číslo s jednotkou, nebo jedna z voleb, které si nastavíš';

  @override
  String get settingsMeasurableValueKindLabel => 'Zaznamenává se jako';

  @override
  String get settingsMeasurableValueKindNumber => 'Číslo';

  @override
  String get settingsNotificationsAgentCopyDescription =>
      'Upozornění na cíl nebo kontakt použije slova z banneru agenta místo pevné věty. Může zmínit podrobnosti a zobrazí se na zamykací obrazovce.';

  @override
  String get settingsNotificationsAgentCopyTitle => 'Upozornění slovy agenta';

  @override
  String get settingsNotificationsAllowTitle => 'Povolit oznámení';

  @override
  String get settingsNotificationsBadgeDescription =>
      'Zobrazí na ikoně aplikace, kolik úkolů je rozpracovaných.';

  @override
  String get settingsNotificationsBadgeTitle => 'Počet úkolů na ikoně aplikace';

  @override
  String get settingsNotificationsCheckInRemindersDescription =>
      'Když je čas se někomu ozvat.';

  @override
  String get settingsNotificationsCheckInRemindersTitle =>
      'Připomínky kontaktu';

  @override
  String get settingsNotificationsExplanation =>
      'Upozornění přicházejí přes oznámení tvého zařízení. Vyber, co za oznámení stojí. Všechno kromě připomínek návyků zůstane i ve zvonečku v Lotti.';

  @override
  String get settingsNotificationsGoalAlertsDescription =>
      'Když se cíl odchýlí od kurzu.';

  @override
  String get settingsNotificationsGoalAlertsTitle => 'Upozornění na cíle';

  @override
  String get settingsNotificationsHabitAutoCompletionsDescription =>
      'Když Lotti odškrtne návyk za tebe podle tvých dat.';

  @override
  String get settingsNotificationsHabitAutoCompletionsTitle =>
      'Automaticky odškrtnuté návyky';

  @override
  String get settingsNotificationsHabitRemindersDescription =>
      'V čase nastaveném u návyku.';

  @override
  String get settingsNotificationsHabitRemindersTitle => 'Připomínky návyků';

  @override
  String get settingsNotificationsKindsHeading => 'Upozorňovat mě na';

  @override
  String get settingsNotificationsKindsNote =>
      'Vypnutí druhu zastaví jen jeho upozornění. Jeho položky zůstanou ve zvonečku, kromě připomínek návyků, které tam položku nemají.';

  @override
  String get settingsNotificationsSubtitle =>
      'Která upozornění tě zastihnou jako oznámení';

  @override
  String get settingsNotificationsSyncConflictsDescription =>
      'Když byla položka upravena na dvou zařízeních a potřebuje tvou kontrolu.';

  @override
  String get settingsNotificationsSyncConflictsTitle =>
      'Konflikty synchronizace';

  @override
  String get settingsNotificationsTaskSuggestionsDescription =>
      'Když má agent návrhy k úkolu nebo je úkol po termínu.';

  @override
  String get settingsNotificationsTaskSuggestionsTitle => 'Návrhy k úkolům';

  @override
  String get settingsNotificationsTitle => 'Oznámení';

  @override
  String get settingsNotificationsWordingHeading => 'Znění';

  @override
  String get settingsOnboardingActionSubtitle =>
      'Znovu otevři uvítací postup — připoj svou AI a vytvoř úkol';

  @override
  String get settingsOnboardingMetricsSubtitle =>
      'FTUE trychtýř — instalace, aktivace, retence (ladění)';

  @override
  String get settingsOnboardingMetricsTitle => 'Metriky onboardingu';

  @override
  String get settingsOnboardingReplayTitle => 'Zopakovat onboarding';

  @override
  String get settingsOnboardingStartTitle => 'Spustit onboarding';

  @override
  String get settingsOnboardingStatusActivated => 'Máš vytvořený první AI úkol';

  @override
  String get settingsOnboardingStatusLoading => 'Načítání…';

  @override
  String get settingsOnboardingStatusNotActivated => 'Zatím nezahájeno';

  @override
  String get settingsOnboardingStatusTitle => 'Stav';

  @override
  String get settingsOnboardingSubtitle =>
      'Kdykoli si znovu spusť uvítací postup';

  @override
  String get settingsOnboardingTestResetConfirm => 'Resetovat';

  @override
  String get settingsOnboardingTestResetConfirmQuestion =>
      'Vymazat historii onboardingových výzev a metriky? Existující plány Daily OS zůstanou, takže pro otestování celého prvního průchodu Daily OS použij čistý profil.';

  @override
  String get settingsOnboardingTestResetSubtitle =>
      'Vymaže historii výzev a metriky; existující plány Daily OS zůstanou (ladění)';

  @override
  String get settingsOnboardingTestResetTitle =>
      'Resetovat testovací stav onboardingu';

  @override
  String get settingsOnboardingTitle => 'Onboarding';

  @override
  String get settingsOptionsTitle => 'Možnosti';

  @override
  String get settingsPreferencesSubtitle =>
      'Vzhled, animace, oznámení, řeč a klávesové zkratky';

  @override
  String get settingsPreferencesTitle => 'Předvolby';

  @override
  String get settingsResetGeminiConfirm => 'Obnovit';

  @override
  String get settingsResetGeminiConfirmQuestion =>
      'Tímto se znovu zobrazí dialog nastavení Gemini. Pokračovat?';

  @override
  String get settingsResetGeminiSubtitle =>
      'Zobrazit znovu dialog pro nastavení Gemini AI';

  @override
  String get settingsResetGeminiTitle => 'Obnovit dialog nastavení Gemini';

  @override
  String get settingsResetHintsConfirm => 'Potvrdit';

  @override
  String get settingsResetHintsConfirmQuestion =>
      'Resetovat nápovědy v aplikaci zobrazené v celé aplikaci?';

  @override
  String settingsResetHintsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Resetováno $count nápověd',
      one: 'Resetována jedna nápověda',
      zero: 'Resetováno nula nápověd',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetHintsSubtitle =>
      'Vymazat jednorázové tipy a tipy pro onboarding';

  @override
  String get settingsResetHintsTitle => 'Resetovat nápovědy v aplikaci';

  @override
  String get settingsSaveFailedToast => 'Změny se nepodařilo uložit';

  @override
  String get settingsSectionsIntro =>
      'Každá sekce, kterou zapneš, dostane své vlastní místo v navigaci. Vypnutím se pouze skryje – nic z toho, co jsi zaznamenal, se nesmaže.';

  @override
  String get settingsSectionsSubtitle => 'Vyber si, které části Lotti používáš';

  @override
  String get settingsSectionsTitle => 'Sekce';

  @override
  String get settingsSpeechDictionaryAllCategories => 'Všechny kategorie';

  @override
  String get settingsSpeechDictionaryCategoriesChoose => 'Vybrat kategorie';

  @override
  String get settingsSpeechDictionaryCategoriesDescription =>
      'Používej tento výraz jen pro nahrávky v těchto kategoriích, aby se odborné výrazy nedostaly do nesouvisejících přepisů. Bez výběru platí všude.';

  @override
  String get settingsSpeechDictionaryCategoriesHeading => 'Kategorie';

  @override
  String get settingsSpeechDictionaryCreateTitle => 'Přidat výraz';

  @override
  String settingsSpeechDictionaryDeleteConfirmMessage(String term) {
    return '„$term“ se už nebude používat k opravě přepisů.';
  }

  @override
  String get settingsSpeechDictionaryDeleteConfirmTitle => 'Smazat výraz';

  @override
  String settingsSpeechDictionaryDeleteSuccess(String term) {
    return 'Výraz „$term“ smazán';
  }

  @override
  String get settingsSpeechDictionaryEditTitle => 'Upravit výraz';

  @override
  String get settingsSpeechDictionaryEmptyState => 'Zatím žádné výrazy';

  @override
  String get settingsSpeechDictionaryEmptyStateHint =>
      'Přidej jména, místa a odborné výrazy, které rozpoznávání řeči píše špatně.';

  @override
  String get settingsSpeechDictionaryErrorEmpty => 'Zadej výraz';

  @override
  String get settingsSpeechDictionaryErrorLoading =>
      'Slovník se nepodařilo načíst';

  @override
  String get settingsSpeechDictionaryMisheardDescription =>
      'Podoby, ve kterých tento výraz často vychází, oddělené středníky. Pomáhají kroku opravy ho rozpoznat, ten však stále rozhoduje podle kontextu.';

  @override
  String get settingsSpeechDictionaryMisheardHeading => 'Přeslechnuto jako';

  @override
  String get settingsSpeechDictionaryMisheardHint =>
      'Cuban Eddies; Cooper Netties';

  @override
  String settingsSpeechDictionaryNoMatchCreate(String query) {
    return 'Přidat „$query“';
  }

  @override
  String settingsSpeechDictionaryNoMatchQuery(String query) {
    return 'Žádný výraz neodpovídá „$query“';
  }

  @override
  String get settingsSpeechDictionarySearchHint => 'Hledat výrazy…';

  @override
  String get settingsSpeechDictionarySubtitle =>
      'Jména, místa a odborné výrazy pro přepis';

  @override
  String get settingsSpeechDictionaryTermHint => 'Kubernetes';

  @override
  String get settingsSpeechDictionaryTermLabel => 'Výraz';

  @override
  String get settingsSpeechDictionaryTitle => 'Slovník pro přepis řeči';

  @override
  String get settingsSpeechSubtitle => 'Hlas a předčítání';

  @override
  String get settingsSpeechTitle => 'Řeč';

  @override
  String get settingsSyncConflictsSubtitle => 'Vyřeš konflikty synchronizace';

  @override
  String get settingsSyncNodeProfileCapabilitiesEmpty =>
      'Žádné detekovány — automatické spuštění inference pro synchronizovaný zvuk nebude na toto zařízení směrováno.';

  @override
  String get settingsSyncNodeProfileCapabilitiesLabel =>
      'Detekované AI schopnosti';

  @override
  String get settingsSyncNodeProfileCapabilityOllamaLlm => 'Ollama LLM';

  @override
  String get settingsSyncNodeProfileCapabilityOmlxLlm => 'oMLX LLM';

  @override
  String get settingsSyncNodeProfileCapabilityVoxtral => 'Voxtral (lokální)';

  @override
  String get settingsSyncNodeProfileCapabilityWhisper => 'Whisper (lokální)';

  @override
  String get settingsSyncNodeProfileDisplayNameHelper =>
      'Viditelné pro tvá další zařízení při výběru, ke kterému profil připnout.';

  @override
  String get settingsSyncNodeProfileDisplayNameLabel =>
      'Zobrazované jméno zařízení';

  @override
  String get settingsSyncNodeProfileKnownNodesEmpty =>
      'Žádné jiné zařízení dosud nepublikovalo profil.';

  @override
  String get settingsSyncNodeProfileKnownNodesTitle =>
      'Známá synchronizační zařízení';

  @override
  String get settingsSyncNodeProfileSaveButton => 'Uložit';

  @override
  String get settingsSyncNodeProfileSubtitle => 'Název a schopnosti zařízení';

  @override
  String get settingsSyncNodeProfileTitle => 'Toto zařízení';

  @override
  String get settingsSyncOutboxTitle => 'Odchozí fronta synchronizace';

  @override
  String get settingsSyncStatsSubtitle =>
      'Prohlédni si metriky synchronizačního procesu';

  @override
  String get settingsSyncSubtitle => 'Nastav synchronizaci a zobraz statistiky';

  @override
  String get settingsSystemHealthSubtitle =>
      'Analyzovat nedávné logy a zkopírovat sdílitelnou zprávu';

  @override
  String get settingsSystemHealthTitle => 'Stav systému';

  @override
  String get settingsThemingAutomatic => 'Automaticky';

  @override
  String get settingsThemingDark => 'Tmavé prostředí';

  @override
  String get settingsThemingLight => 'Světlé prostředí';

  @override
  String get settingsThemingSubtitle => 'Přizpůsobit vzhled a témata aplikace';

  @override
  String get settingsThemingTitle => 'Vzhled';

  @override
  String get settingsTreeCategoryEmptyBody => 'Vyber pod-nastavení vlevo.';

  @override
  String get settingsTreeEmptyStateBody =>
      'Vyber sekci vlevo, abys mohl začít.';

  @override
  String get settingsTreeResizeHandleLabel =>
      'Změnit velikost stromu nastavení';

  @override
  String get settingsTreeRootCrumb => 'Nastavení';

  @override
  String get settingsWhatsNewSubtitle =>
      'Podívej se na nejnovější aktualizace a funkce';

  @override
  String get settingsWhatsNewTitle => 'Co je nového';

  @override
  String get settingsYearInSpaceSubtitle => 'Proleť svým posledním rokem ve 3D';

  @override
  String get sherpaAllFamilies => 'Všechny rodiny';

  @override
  String sherpaCatalogMatches(int count, int total) {
    return '$count z $total modelů';
  }

  @override
  String sherpaDeleteModel(String model) {
    return 'Odebrat $model z tohoto zařízení';
  }

  @override
  String get sherpaDownloadAction => 'Stáhnout';

  @override
  String sherpaDownloadModel(String model) {
    return 'Stáhnout $model';
  }

  @override
  String get sherpaInstalledModelsTitle => 'Nainstalované modely';

  @override
  String get sherpaInstallingModel => 'Instalace modelu';

  @override
  String get sherpaLanguageCantonese => 'Kantonština';

  @override
  String get sherpaModelCatalogTitle => 'Katalog modelů';

  @override
  String get sherpaModelConfigurationError =>
      'Model je stažený, ale jeho konfiguraci se nepodařilo uložit.';

  @override
  String get sherpaModelError =>
      'Operace s modelem se nezdařila. Zkus to znovu.';

  @override
  String get sherpaModelFamily => 'Rodina modelů';

  @override
  String get sherpaModelInstalled => 'Staženo';

  @override
  String get sherpaModelNotInstalled => 'Stáhni si model do tohoto zařízení';

  @override
  String sherpaModelSizeGB(String size) {
    return '$size GB · Vícejazyčný';
  }

  @override
  String sherpaModelSizeMB(String size) {
    return '$size MB · Vícejazyčný';
  }

  @override
  String get sherpaProviderDescription =>
      'Přepisuj na tomto zařízení bez serveru. Stáhni model a pak ho vyber ve svém inferenčním profilu.';

  @override
  String get sidebarActiveSectionTitle => 'Aktivita';

  @override
  String get sidebarActivityCollapseTooltip => 'Sbalit aktivitu';

  @override
  String get sidebarActivityExpandTooltip => 'Rozbalit aktivitu';

  @override
  String get sidebarAudioRecordingStatusLabel => 'Nahrávání';

  @override
  String get sidebarRunningTimerLabel => 'Běžící časovač';

  @override
  String get sidebarRunningTimerStopTooltip => 'Zastavit časovač';

  @override
  String get sidebarTimerStatusLabel => 'Časovač';

  @override
  String get sidebarToggleCollapseLabel => 'Sbalit postranní panel';

  @override
  String get sidebarToggleExpandLabel => 'Rozbalit postranní panel';

  @override
  String sidebarWakesActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktivních',
      few: '$count aktivní',
      one: '1 aktivní',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesCancelTooltip => 'Zrušit agenta';

  @override
  String get sidebarWakesHeader => 'Agenti';

  @override
  String get sidebarWakesNow => 'nyní';

  @override
  String get sidebarWakesOpenList => 'Otevřít seznam';

  @override
  String get sidebarWakesOpenTask => 'Otevřít úkol';

  @override
  String sidebarWakesQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ve frontě',
      few: '$count ve frontě',
      one: '1 ve frontě',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesQueuedLabel => 'Ve frontě';

  @override
  String get sidebarWakesWorkingLabel => 'Pracuje';

  @override
  String get skillsSectionTitle => 'Dovednosti';

  @override
  String get socialImportAddFile => 'Přidat další soubor';

  @override
  String get socialImportAnother => 'Importovat další export';

  @override
  String get socialImportBrokenBody =>
      'Zařízení nemohlo uložit soubor. Zkontroluj, že je dost volného místa, a pak pokračuj. Nic se neimportuje dvakrát.';

  @override
  String get socialImportBrokenTitle => 'Import se zastavil';

  @override
  String get socialImportCanLeave =>
      'Tuto stránku můžeš opustit. Import pokračuje.';

  @override
  String get socialImportCategory => 'Kategorie (nepovinné)';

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

    return 'Příspěvky podle let, $from až $to. Nejvíc v roce $year: $countString.';
  }

  @override
  String get socialImportChooseFiles => 'Vybrat soubory ZIP';

  @override
  String get socialImportChooseOther => 'Vybrat jiný soubor';

  @override
  String get socialImportCityCredit => 'Názvy měst: GeoNames, CC BY 4.0';

  @override
  String get socialImportDamagedBody =>
      'Stažení možná není úplné. Stáhni export znovu a pak vyber nový soubor.';

  @override
  String get socialImportDamagedTitle => 'Tento soubor nelze přečíst';

  @override
  String socialImportDeletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString smazaných příspěvků zůstane smazaných.',
      few: '$countString smazané příspěvky zůstanou smazané.',
      one: '1 smazaný příspěvek zůstane smazaný.',
    );
    return '$_temp0';
  }

  @override
  String get socialImportDeleteZips =>
      'Soubory ZIP teď můžeš smazat. Lotti má vlastní kopie fotek a videí.';

  @override
  String get socialImportDoneBody => 'Teď na tvé časové ose.';

  @override
  String socialImportFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString záznamů nešlo uložit',
      few: '$countString záznamy nešlo uložit',
      one: '1 záznam nešlo uložit',
    );
    return '$_temp0';
  }

  @override
  String get socialImportFilesTitle => '2. Přidej soubory sem';

  @override
  String get socialImportGoOn => 'Pokračovat';

  @override
  String get socialImportGoToBeginning => 'Přejít na začátek';

  @override
  String get socialImportHtmlBody =>
      'Lotti umí číst jen formát JSON. Požádej o export znovu a vyber formát JSON.';

  @override
  String get socialImportHtmlTitle => 'Tento export je v HTML';

  @override
  String socialImportJoined(String date) {
    return 'Registrace proběhla $date. To bude začátek tvé časové osy.';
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
          '$countString příspěvků už tu je. Tvé poznámky, fotky a změny zůstanou, jak jsou.',
      few:
          '$countString příspěvky už tu jsou. Tvé poznámky, fotky a změny zůstanou, jak jsou.',
      one: '1 příspěvek už tu je. Tvé poznámky, fotky a změny zůstanou, jak jsou.',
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
      other: '$countString položek nešlo importovat',
      few: '$countString položky nešlo importovat',
      one: '1 položku nešlo importovat',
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
      other: '$countString příspěvků ukazuje, kolika lidem se líbily',
      few: '$countString příspěvky ukazují, kolika lidem se líbily',
      one: '1 příspěvek ukazuje, kolika lidem se líbil',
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
      other: '$countString fotek nebo videí není v exportu',
      few: '$countString fotky nebo videa nejsou v exportu',
      one: '1 fotka nebo video není v exportu',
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
      other: '$countString nových příspěvků',
      few: '$countString nové příspěvky',
      one: '1 nový příspěvek',
    );
    return '$_temp0';
  }

  @override
  String get socialImportNothingNew => 'Vše z tohoto exportu už tu je';

  @override
  String get socialImportPartBody =>
      'Příspěvky je zmiňují, ale v těchto souborech nejsou. Tvůj export nejspíš přišel ve více částech. Přidej ostatní, nebo importuj bez nich.';

  @override
  String socialImportPartTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chybí $countString fotek a videí',
      few: 'Chybí $countString fotky a videa',
      one: 'Chybí 1 fotka nebo video',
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
      other: '$countString fotek',
      few: '$countString fotky',
      one: '1 fotka',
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
      other: '$countString příspěvků má místo',
      few: '$countString příspěvky mají místo',
      one: '1 příspěvek má místo',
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
      other: '$countString příspěvků',
      few: '$countString příspěvky',
      one: '1 příspěvek',
    );
    return '$_temp0';
  }

  @override
  String get socialImportPrivacy =>
      'Soubory se čtou v tomto zařízení. Importované příspěvky se pak synchronizují do tvých vlastních zařízení jako všechny tvé záznamy. Neposílají se žádné AI.';

  @override
  String socialImportProgress(int total, String year) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'z $totalString. Právě rok $year.';
  }

  @override
  String get socialImportReading => 'Čtu tvůj export…';

  @override
  String get socialImportShowInLogbook => 'Zobrazit v Zápisníku';

  @override
  String socialImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importovat $countString příspěvků',
      few: 'Importovat $countString příspěvky',
      one: 'Importovat 1 příspěvek',
    );
    return '$_temp0';
  }

  @override
  String get socialImportStep1Body =>
      'Tvoje informace a oprávnění, pak export tvých informací.';

  @override
  String get socialImportStep1Title => 'Otevři Centrum účtů';

  @override
  String get socialImportStep2Body =>
      'U Instagramu vyber i své příběhy. Formát HTML nelze přečíst.';

  @override
  String get socialImportStep2Title => 'Vyber příspěvky a formát JSON';

  @override
  String get socialImportStep3Body =>
      'Může to trvat hodiny i dny. Pak si stáhni soubory ZIP.';

  @override
  String get socialImportStep3Title => 'Počkej na e-mail';

  @override
  String get socialImportStepsTitle =>
      '1. Získej svůj export z Facebooku nebo Instagramu';

  @override
  String get socialImportStop => 'Zastavit import';

  @override
  String socialImportStoppedBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Zbývá $countString. Nic se neimportuje dvakrát, takže můžeš kdykoli pokračovat.';
  }

  @override
  String get socialImportStopping => 'Zastavuji…';

  @override
  String socialImportStoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'V exportu je $countString příběhů',
      few: 'V exportu jsou $countString příběhy',
      one: 'V exportu je 1 příběh',
    );
    return '$_temp0';
  }

  @override
  String get socialImportSubtitle =>
      'Přenes staré příspěvky na svou časovou osu';

  @override
  String get socialImportTitle => 'Importovat sociální sítě';

  @override
  String socialImportUndated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString příspěvků nemá datum',
      few: '$countString příspěvky nemají datum',
      one: '1 příspěvek nemá datum',
    );
    return '$_temp0';
  }

  @override
  String get socialImportUnknownBody =>
      'Tohle nevypadá jako export z Facebooku, Instagramu nebo X. Zkontroluj, že máš vybraný správný soubor.';

  @override
  String get socialImportUnknownTitle => 'Nenalezeny žádné příspěvky';

  @override
  String socialImportUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString fotek nebo videí nelze přečíst',
      few: '$countString fotky nebo videa nelze přečíst',
      one: '1 fotku nebo video nelze přečíst',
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
      other: '$countString videí',
      few: '$countString videa',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get socialImportXStep1Body =>
      'Tvůj účet, pak Stáhnout archiv tvých dat.';

  @override
  String get socialImportXStep1Title => 'Otevři Nastavení a soukromí';

  @override
  String get socialImportXStep2Body =>
      'X se zeptá na tvé heslo a může ti poslat kód.';

  @override
  String get socialImportXStep2Title =>
      'Potvrď, že jsi to ty, a vyžádej si archiv';

  @override
  String get socialImportXStep3Body =>
      'X pošle e-mail a oznámení, až bude archiv připravený. Může to trvat den i déle. Pak si stáhni soubor ZIP.';

  @override
  String get socialImportXStep3Title => 'Počkej na oznámení';

  @override
  String get socialImportXStepsTitle => 'Nebo získej svůj archiv z X';

  @override
  String get socialImportYourFiles => 'Tvoje soubory';

  @override
  String get socialPostAddLikes => 'Přidat počet lajků';

  @override
  String socialPostJoined(String platform) {
    return 'Registrace na $platform';
  }

  @override
  String socialPostLikes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Líbí se $countString lidem',
      one: 'Líbí se 1 člověku',
    );
    return '$_temp0';
  }

  @override
  String get socialPostLikesHint =>
      'Všechny reakce dohromady. Když počet neznáš, nech pole prázdné.';

  @override
  String get socialPostLikesInvalid => 'Zadej celé číslo.';

  @override
  String get socialPostLikesTitle => 'Lajky';

  @override
  String socialPostStory(String platform) {
    return 'Příběh · $platform';
  }

  @override
  String socialPostWith(String names) {
    return 's $names';
  }

  @override
  String get speechLanguageAfrikaans => 'Afrikánština';

  @override
  String get speechLanguageAlbanian => 'Albánština';

  @override
  String get speechLanguageAmharic => 'Amharština';

  @override
  String get speechLanguageArmenian => 'Arménština';

  @override
  String get speechLanguageAssamese => 'Ásámština';

  @override
  String get speechLanguageAzerbaijani => 'Ázerbájdžánština';

  @override
  String get speechLanguageBashkir => 'Baškirština';

  @override
  String get speechLanguageBelarusian => 'Běloruština';

  @override
  String get speechLanguageBosnian => 'Bosenština';

  @override
  String get speechLanguageBurmese => 'Barmština';

  @override
  String get speechLanguageChineseSimplified => 'Čínština (zjednodušená)';

  @override
  String get speechLanguageChineseTraditional => 'Čínština (tradiční)';

  @override
  String get speechLanguageGeorgian => 'Gruzínština';

  @override
  String get speechLanguageGujarati => 'Gudžarátština';

  @override
  String get speechLanguageIcelandic => 'Islandština';

  @override
  String get speechLanguageKannada => 'Kannadština';

  @override
  String get speechLanguageKazakh => 'Kazaština';

  @override
  String get speechLanguageKhmer => 'Khmérština';

  @override
  String get speechLanguageKurdishKurmanji => 'Kurdština (Kurmancî)';

  @override
  String get speechLanguageKurdishSorani => 'Kurdština (Soranî)';

  @override
  String get speechLanguageKyrgyz => 'Kyrgyzština';

  @override
  String get speechLanguageLao => 'Laoština';

  @override
  String get speechLanguageMacedonian => 'Makedonština';

  @override
  String get speechLanguageMalay => 'Malajština';

  @override
  String get speechLanguageMalayalam => 'Malajálamština';

  @override
  String get speechLanguageMarathi => 'Maráthština';

  @override
  String get speechLanguageMongolian => 'Mongolština';

  @override
  String get speechLanguageNorwegianBokmal => 'Norština (bokmål)';

  @override
  String get speechLanguageNorwegianNynorsk => 'Norština (nynorsk)';

  @override
  String get speechLanguageOdia => 'Urijština';

  @override
  String get speechLanguagePersian => 'Perština';

  @override
  String get speechLanguagePunjabi => 'Paňdžábština';

  @override
  String get speechLanguageSerbianCyrillic => 'Srbština (cyrilice)';

  @override
  String get speechLanguageSerbianLatin => 'Srbština (latinka)';

  @override
  String get speechLanguageSinhala => 'Sinhálština';

  @override
  String get speechLanguageTajik => 'Tádžičtina';

  @override
  String get speechLanguageTamil => 'Tamilština';

  @override
  String get speechLanguageTatar => 'Tatarština';

  @override
  String get speechLanguageTelugu => 'Telugština';

  @override
  String get speechLanguageTurkmen => 'Turkmenština';

  @override
  String get speechLanguageUrdu => 'Urdština';

  @override
  String get speechLanguageUzbekCyrillic => 'Uzbečtina (cyrilice)';

  @override
  String get speechLanguageUzbekLatin => 'Uzbečtina (latinka)';

  @override
  String get speechModalSelectLanguage => 'Vyber jazyk';

  @override
  String get speechModalTitle => 'Rozpoznávání řeči';

  @override
  String get speechNoAudioRecorded => 'Nebyl nahrán žádný zvuk. Zkus to znovu.';

  @override
  String get speechSettingsAutoPrepareChatAudio =>
      'Automaticky připravovat zvuk chatu';

  @override
  String get speechSettingsChatAudioDescription =>
      'Připrav nové odpovědi chatu v tomto zařízení, aby přehrávání začalo dříve. Zvuk se přehraje až po klepnutí na přehrát.';

  @override
  String get speechSettingsChatAudioLabel => 'Zvuk chatu';

  @override
  String speechSettingsCloudVoiceChanged(String language, String voice) {
    return 'Hlas – $language: $voice';
  }

  @override
  String get speechSettingsCloudVoiceChosenTag => 'Tvoje volba';

  @override
  String speechSettingsCloudVoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hlasů',
      few: '$count hlasy',
      one: '1 hlas',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCloudVoiceDefaultTag => 'Výchozí';

  @override
  String speechSettingsCloudVoiceInUse(String voice) {
    return 'Používá se: $voice';
  }

  @override
  String speechSettingsCloudVoiceListen(String voice) {
    return 'Poslechnout hlas $voice';
  }

  @override
  String get speechSettingsCloudVoicePickerHint =>
      'Klepnutím na hlas si ho poslechneš a použiješ.';

  @override
  String get speechSettingsCloudVoicePreviousTag => 'Předchozí';

  @override
  String get speechSettingsCloudVoiceSample =>
      'Ahoj! Takhle zním, když ti předčítám shrnutí.';

  @override
  String get speechSettingsCloudVoicesDescription =>
      'Každý jazyk se čte hlasem, který je tu uvedený. Klepnutím si ho poslechneš nebo změníš.';

  @override
  String get speechSettingsCloudVoicesFewerLanguages => 'Méně jazyků';

  @override
  String speechSettingsCloudVoiceSheetTitle(String language) {
    return 'Hlas: $language';
  }

  @override
  String get speechSettingsCloudVoicesLabel => 'Cloudové hlasy';

  @override
  String get speechSettingsCloudVoicesLoading => 'Načítání hlasů';

  @override
  String get speechSettingsCloudVoicesNone =>
      'Předčítání používá hlas v zařízení. Pro cloudový hlas vyber model pro předčítání v profilu inference.';

  @override
  String speechSettingsCloudVoicesOtherLanguages(int count) {
    return 'Ostatní jazyky ($count)';
  }

  @override
  String get speechSettingsCloudVoicesRetry => 'Zkusit znovu';

  @override
  String get speechSettingsCloudVoicesUnavailable =>
      'Hlasy se nepodařilo načíst. Zkontroluj připojení a klíč API poskytovatele.';

  @override
  String speechSettingsCloudVoicesWithChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count má na výběr více hlasů',
      few: '$count mají na výběr více hlasů',
      one: '1 má na výběr více hlasů',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCoachSoundDescription =>
      'V otázkách k novému cíli a v „Projít cíle“ ti kouč každou otázku položí nahlas. Je to přepínač „Zvuk“ nahoře v sezení.';

  @override
  String get speechSettingsCoachSoundLabel => 'Sezení s koučem';

  @override
  String get speechSettingsCoachSoundTitle => 'Pokládat otázky sezení nahlas';

  @override
  String get speechSettingsModelDescription => 'Hlasový model v zařízení';

  @override
  String speechSettingsModelDownloadSize(String size) {
    return '$size · stáhne se jednou, když poprvé necháš předčítat';
  }

  @override
  String get speechSettingsModelLabel => 'Model';

  @override
  String get speechSettingsRecommendedBadge => 'Doporučeno';

  @override
  String get speechSettingsSpeedDescription =>
      'Jak rychle se shrnutí předčítají';

  @override
  String get speechSettingsSpeedLabel => 'Rychlost čtení';

  @override
  String get speechSettingsVoiceDescription =>
      'Pro profily bez cloudového hlasu';

  @override
  String get speechSettingsVoiceLabel => 'Hlas v zařízení';

  @override
  String get speechVoiceGenderFemale => 'Ženský';

  @override
  String get speechVoiceGenderMale => 'Mužský';

  @override
  String get speechVoicePreviewTooltip => 'Přehrát ukázku hlasu';

  @override
  String get spotifyImportAccountDataBody =>
      'Data účtu (Account data) zahrnují jen poslední rok. Požádej Spotify o rozšířenou historii streamování (Extended streaming history).';

  @override
  String get spotifyImportAccountDataTitle => 'Tohle je ten druhý balíček';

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

    return 'Přehrání za rok, $from až $to. Nejvíc v roce $year: $countString.';
  }

  @override
  String spotifyImportCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString přehrání',
      one: '1 přehrání',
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
      other: '$countString smazaných přehrání zůstane smazaných.',
      few: '$countString smazaná přehrání zůstanou smazaná.',
      one: '1 smazané přehrání zůstane smazané.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportDone =>
      'Najdeš je na stránce dne. Zápisník je zobrazí, když ve filtru vybereš Hudba.';

  @override
  String get spotifyImportFrom => 'Začít od';

  @override
  String spotifyImportKnown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString přehrání už tu je.',
      few: '$countString přehrání už tu jsou.',
      one: '1 přehrání už tu je.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportPrivacy =>
      'Soubory se čtou v tomto zařízení. Obsahují i IP adresy, zařízení a země, které se do tvých záznamů nedostanou. Skladby se pak synchronizují do tvých vlastních zařízení jako všechny tvé záznamy. Neposílají se žádné AI.';

  @override
  String spotifyImportShort(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString přehrání kratších než 30 sekund se vynechá.',
      few: '$countString přehrání kratší než 30 sekund se vynechají.',
      one: '1 přehrání kratší než 30 sekund se vynechá.',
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
      other: 'Importovat $countString přehrání',
      one: 'Importovat 1 přehrání',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportStep1Body =>
      'Přihlas se a sjeď dolů ke stažení svých dat.';

  @override
  String get spotifyImportStep1Title => 'Otevři spotify.com/account/privacy';

  @override
  String get spotifyImportStep2Body =>
      'Zahrnuje všechny tvé roky na Spotify. Data účtu (Account data) zahrnují jen ten poslední.';

  @override
  String get spotifyImportStep2Title =>
      'Vyber rozšířenou historii streamování (Extended streaming history)';

  @override
  String get spotifyImportStepsTitle => '1. Získej svou historii ze Spotify';

  @override
  String get spotifyImportSubtitle => 'Uchovej si skladby, které posloucháš';

  @override
  String get spotifyImportTitle => 'Importovat historii Spotify';

  @override
  String get spotifyImportUnknownBody =>
      'Vyber soubor ZIP, který Spotify vytvořilo z tvé rozšířené historie streamování (Extended streaming history).';

  @override
  String get spotifyImportUnknownTitle => 'Tohle není historie Spotify';

  @override
  String spotifyImportUnnamed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString přehrání s chybějícími údaji se vynechá.',
      few: '$countString přehrání s chybějícími údaji se vynechají.',
      one: '1 přehrání s chybějícími údaji se vynechá.',
    );
    return '$_temp0';
  }

  @override
  String get surveyBackButton => 'Zpět';

  @override
  String get surveyCancelConfirmation => 'Zrušit dotazník?';

  @override
  String get surveyChooseOneOption => 'Vyber jednu možnost';

  @override
  String get surveyChooseOneOrMoreOptions => 'Vyber jednu nebo více možností';

  @override
  String get surveyDiscardConfirmation => 'Zahodit výsledky a ukončit?';

  @override
  String get surveyInputNumberValidation => 'Zadej číslo';

  @override
  String get surveyNextButton => 'Další';

  @override
  String get surveyNoButton => 'Ne';

  @override
  String get surveyProgressOf => 'z';

  @override
  String get surveyTapToAnswer => 'Klepni pro odpověď';

  @override
  String get surveyValueAnd => 'a';

  @override
  String get surveyValueBetween => 'Musí být mezi';

  @override
  String get surveyYesButton => 'Ano';

  @override
  String get syncAddDeviceAction => 'Přidat zařízení';

  @override
  String get syncAddDeviceConnected =>
      'Nové zařízení se připojilo – před odesláním dokonči ověření pomocí emoji.';

  @override
  String get syncAddDeviceCopyCode => 'Kopírovat párovací kód';

  @override
  String get syncAddDeviceGenerateFailed =>
      'Párovací kód se nepodařilo vytvořit. Zkus to znovu.';

  @override
  String get syncAddDeviceHideCode => 'Skrýt párovací kód';

  @override
  String get syncAddDeviceIntro =>
      'Nainstaluj tam Lotti, otevři Nastavení → Synchronizace → Zařízení a zvol Nastavit synchronizaci.';

  @override
  String get syncAddDeviceRevealCode => 'Zobrazit párovací kód jako text';

  @override
  String get syncAddDeviceRosterError =>
      'Nepodařilo se ověřit, jestli se nové zařízení připojilo.';

  @override
  String get syncAddDeviceSecurityNote =>
      'Tenhle kód je klíčem k tvému účtu — ukaž ho jen svému vlastnímu novému zařízení.';

  @override
  String get syncAddDeviceSendMessages => 'Odeslat historii zpráv';

  @override
  String get syncAddDeviceSendSettings => 'Odeslat nastavení';

  @override
  String get syncAddDeviceSendSettingsReady =>
      'Nové zařízení je ověřené – můžeš odesílat.';

  @override
  String get syncAddDeviceStepScanTitle => 'Naskenuj to na novém zařízení';

  @override
  String get syncAddDeviceTimelineJoined =>
      'Připojeno — potvrď emoji na obou obrazovkách';

  @override
  String get syncAddDeviceTimelineVerified => 'Ověřeno — připraveno k předání';

  @override
  String get syncAddDeviceTimelineWaiting => 'Čekám na nové zařízení…';

  @override
  String get syncAddDeviceUnavailable =>
      'Než přidáš další zařízení, nastav na tomto synchronizaci.';

  @override
  String get syncAddDeviceUnlockHint =>
      'Odemkne se po shodě emoji — do té doby by je nové zařízení stejně nerozšifrovalo.';

  @override
  String get syncCredentialsEditDetails => 'Upravit přihlašovací údaje';

  @override
  String get syncCredentialsErrorConfigurationFailed =>
      'Přihlášení proběhlo, ale synchronizační místnost se nepodařilo vytvořit. Zkus to znovu; pokud to selhává dál, ověř, že účet smí vytvářet místnosti.';

  @override
  String get syncCredentialsErrorHomeserver =>
      'Zadej server jako webovou adresu začínající na https://.';

  @override
  String get syncCredentialsErrorLoginFailed =>
      'Server tyto přihlašovací údaje nepřijal. Zkontroluj adresu serveru, Matrix ID a heslo a zkus to znovu.';

  @override
  String get syncCredentialsErrorPassword => 'Zadej heslo k účtu.';

  @override
  String get syncCredentialsErrorUser =>
      'Zadej své úplné Matrix ID, například @jmeno:example.com.';

  @override
  String get syncCredentialsFailedTitle => 'Toto přihlášení nevyšlo';

  @override
  String get syncCredentialsHidePassword => 'Skrýt heslo';

  @override
  String get syncCredentialsHomeserverHint => 'https://matrix.example.com';

  @override
  String get syncCredentialsHomeserverLabel => 'Adresa serveru';

  @override
  String get syncCredentialsIntro =>
      'Lotti se přihlásí a v tom účtu vytvoří šifrovanou synchronizační místnost. Použij účet vyhrazený pro synchronizaci, ne ten, přes který chatuješ.';

  @override
  String get syncCredentialsKeptOnDevice =>
      'Tvoje heslo zůstává v zabezpečeném úložišti tohoto zařízení a Lotti ho nikdy nemění. Vidí ho jen server, který zadáš — a párovací kódy, které si později vytvoříš pro svá vlastní zařízení: nesou ho v sobě, aby se mohla přihlásit i ona.';

  @override
  String get syncCredentialsPasswordLabel => 'Heslo';

  @override
  String get syncCredentialsShowPassword => 'Zobrazit heslo';

  @override
  String get syncCredentialsSubmit => 'Přihlásit se a nastavit synchronizaci';

  @override
  String get syncCredentialsTitle => 'Přihlas se svým účtem Matrix';

  @override
  String get syncCredentialsUsePairingCode =>
      'Máš párovací kód? Použij radši ten';

  @override
  String get syncCredentialsUserHint => '@jmeno:example.com';

  @override
  String get syncCredentialsUserLabel => 'Matrix ID';

  @override
  String get syncDeleteConfigConfirm => 'Ukončit synchronizaci';

  @override
  String get syncDeleteConfigQuestion =>
      'Ukončit synchronizaci na tomto zařízení?';

  @override
  String get syncDeviceRemovalInProgress => 'Odebírání zařízení…';

  @override
  String syncDevicesCount(num count, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zařízení na $server',
      few: '$count zařízení na $server',
      one: '1 zařízení na $server',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesJustJoined(String deviceName) {
    return '$deviceName se právě připojilo a je ověřené';
  }

  @override
  String get syncDevicesJustJoinedHint =>
      'Předej mu teď svá nastavení a historii zpráv.';

  @override
  String get syncDevicesKeylessHint =>
      'Párování nebylo nikdy dokončeno — zařízení lze pouze odebrat.';

  @override
  String syncDevicesLastSeen(String date) {
    return 'Naposledy aktivní $date';
  }

  @override
  String get syncDevicesLoadFailed => 'Seznam zařízení se nepodařilo načíst.';

  @override
  String get syncDevicesOnlyThisDevice =>
      'Nejsou přihlášena žádná další zařízení.';

  @override
  String syncDevicesPaired(String date) {
    return 'Spárováno $date';
  }

  @override
  String syncDevicesPausedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count neověřených zařízení nemůže číst nové záznamy — odstraň je nebo ověř níže.',
      few:
          '$count neověřená zařízení nemohou číst nové záznamy — odstraň je nebo ověř níže.',
      one: '1 neověřené zařízení nemůže číst nové záznamy — odstraň ho nebo ověř níže.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerDeleteOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count neověřených zařízení nemůže číst nové záznamy — odstraň je níže.',
      few:
          '$count neověřená zařízení nemohou číst nové záznamy — odstraň je níže.',
      one: '1 neověřené zařízení nemůže číst nové záznamy — odstraň ho níže.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerVerifyOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count neověřených zařízení nemůže číst nové záznamy — ověř je níže.',
      few:
          '$count neověřená zařízení nemohou číst nové záznamy — ověř je níže.',
      one: '1 neověřené zařízení nemůže číst nové záznamy — ověř ho níže.',
    );
    return '$_temp0';
  }

  @override
  String get syncDevicesStaleHint => 'Pravděpodobně se už nepoužívá';

  @override
  String get syncDevicesSyncResumed =>
      'Každé spárované zařízení může znovu číst tvé záznamy.';

  @override
  String get syncDevicesThisDeviceChip => 'Toto zařízení';

  @override
  String get syncDevicesUnverifiedChip => 'Neověřeno';

  @override
  String get syncDevicesVerifiedChip => 'Ověřeno';

  @override
  String get syncDisconnectExplanation =>
      'Tvé záznamy zůstanou na tomto zařízení. Bude odhlášeno ze synchronizačního účtu a k opětovné synchronizaci bude potřebovat nový párovací kód. Ostatní zařízení to neovlivní.';

  @override
  String get syncDisconnectFailed =>
      'Synchronizaci tohoto zařízení se nepodařilo zastavit. Zkontroluj připojení a zkus to znovu.';

  @override
  String get syncEntitiesConfirm => 'Spustit synchronizaci';

  @override
  String get syncEntitiesMessage => 'Vyber entity, které chceš synchronizovat.';

  @override
  String get syncEntitiesSuccessDescription => 'Vše je aktuální.';

  @override
  String get syncEntitiesSuccessTitle => 'Synchronizace dokončena';

  @override
  String get syncHealthSubtitle =>
      'Zkontroluj, že tvá zařízení mají stejná data';

  @override
  String get syncHealthTitle => 'Stav synchronizace';

  @override
  String syncListCountSummary(String label, int itemCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount položek',
      one: '1 položka',
      zero: '0 položek',
    );
    return '$label · $_temp0';
  }

  @override
  String get syncListPayloadKindLabel => 'Obsah';

  @override
  String get syncListUnknownPayload => 'Neznámý obsah';

  @override
  String get syncManageSubscription => 'Spravovat předplatné';

  @override
  String get syncManageSubscriptionFailed =>
      'Stránku předplatného se nepodařilo otevřít. Zkus to později.';

  @override
  String get syncNotLoggedInToast => 'Synchronizace není přihlášena';

  @override
  String get syncPairBack => 'Zpět';

  @override
  String get syncPairCameraDenied =>
      'Lotti potřebuje přístup k fotoaparátu. Povol ho v nastavení systému, nebo zadej kód ručně.';

  @override
  String get syncPairCameraRetry => 'Zkusit kameru znovu';

  @override
  String get syncPairCheckAgain => 'Zkontrolovat znovu';

  @override
  String get syncPairCheckCode =>
      'Nové zařízení ukáže stejný kód, než se připojí — porovnej je.';

  @override
  String get syncPairCheckCodeLabel => 'Kontrolní kód';

  @override
  String get syncPairClipboardEmpty =>
      'Není co vložit. Nejdřív zkopíruj párovací kód na druhém zařízení.';

  @override
  String get syncPairClipboardUnavailable =>
      'Schránku se nepodařilo přečíst. Vlož kód rovnou do pole.';

  @override
  String get syncPairConnectButton => 'Kódy se shodují — připojit';

  @override
  String get syncPairDiscardCode => 'Neshodují se';

  @override
  String get syncPairedFirstDeviceBody =>
      'Je to první zařízení na tvém účtu. Další přidej, kdykoli budeš chtít — všechno, co tady napíšeš, na něj počká.';

  @override
  String get syncPairedFirstDeviceTitle =>
      'Synchronizace je na tomhle zařízení nastavená';

  @override
  String get syncPairedSettingsStep =>
      'Kategorie, návyky, přehledy a nastavení AI — pošlou se z druhého zařízení po shodě emoji.';

  @override
  String get syncPairedSettingsStepFallback =>
      'Pokud jsi ji zavřel, otevři na druhém zařízení Nastavení → Nastavení synchronizace → Údržba, spusť synchronizaci nastavení a potom zvol Historie zpráv.';

  @override
  String get syncPairedSettingsStepTitle => 'Přijmi svá nastavení';

  @override
  String get syncPairedStepsLeft =>
      'Zbývají dva kroky, než tohle zařízení přečte tvůj deník.';

  @override
  String get syncPairedVerifyFallback =>
      'Emodži se ještě neobjevila? Zkontroluj to znovu – nebo otevři Zařízení a spusť ověření odtamtud.';

  @override
  String get syncPairedVerifyStep =>
      'Obě zařízení za chvíli zobrazí sedm emoji. Dokud se neshodují, vidí tohle zařízení jen zašifrovaný text.';

  @override
  String get syncPairedVerifyStepDone =>
      'Emodži se shodovala – tohle zařízení vidí tvé záznamy';

  @override
  String get syncPairedVerifyStepTitle => 'Potvrď emoji';

  @override
  String get syncPairedVerifyWaiting => 'Čekání, až se objeví emodži…';

  @override
  String get syncPairEnterManually => 'Raději kód vložit';

  @override
  String get syncPairEnterNewCode => 'Zadat nový kód';

  @override
  String get syncPairErrorMalformed =>
      'Tohle nevypadá jako párovací kód. Zkontroluj, že jsi zkopíroval celý – na druhém zařízení znovu stiskni Kopírovat párovací kód.';

  @override
  String get syncPairErrorVersion =>
      'Tento kód pochází z jiné verze Lotti. Aktualizuj obě zařízení a zkus to znovu.';

  @override
  String get syncPairFirstDeviceHint =>
      'Zatím není žádné jiné zařízení, ze kterého bys kopíroval(a) — první kód pochází z provisioning nástroje tvého synchronizačního serveru.';

  @override
  String get syncPairFirstDeviceHintWithAccount =>
      'Zatím není jiné zařízení, ze kterého by šlo kopírovat. Tvůj první kód pochází z provisioningového nástroje tvého synchronizačního serveru — nebo kód přeskoč a přihlas se účtem Matrix.';

  @override
  String get syncPairFirstDeviceTitle => 'Nastavuješ své první zařízení?';

  @override
  String get syncPairGoToDevices => 'Přejít na Zařízení';

  @override
  String get syncPairMismatchWarning =>
      'Odlišné kódy znamenají, že tenhle není z tvého zařízení. Nepřipojuj se — vezmi si čerstvý kód z vlastního zařízení.';

  @override
  String get syncPairOnlyOwnCode =>
      'Kód je klíčem k tvému účtu. Použij jen kód z vlastního zařízení — cizí kód pošle všechno, co napíšeš, jeho majiteli.';

  @override
  String get syncPairOpenManual => 'Otevřít návod pro první zařízení';

  @override
  String get syncPairPasteTitle => 'Vlož párovací kód';

  @override
  String get syncPairRetryThisCode => 'Zkusit tenhle kód znovu';

  @override
  String get syncPairReviewIntro =>
      'Druhé zařízení ukazuje pod svým QR kontrolní kód. Musí být přesně tento:';

  @override
  String get syncPairReviewTitle => 'Než se připojíš, porovnej';

  @override
  String get syncPairSameCodeQuestion => 'Stejný kód na obou obrazovkách?';

  @override
  String get syncPairScanHint =>
      'Namiř na QR kód pod Přidat zařízení na druhém zařízení.';

  @override
  String get syncPairScanLink => 'Máš fotoaparát? Raději naskenuj QR';

  @override
  String get syncPairScannerRejected =>
      'To je kód, který jsi odmítl. Naskenuj kód, který ukazuje tvoje vlastní zařízení, nebo ho vlož níže.';

  @override
  String get syncPairScanTitle => 'Naskenuj párovací kód';

  @override
  String get syncPairShowEmoji => 'Zobrazit emoji';

  @override
  String get syncPairSignInWithAccount => 'Přihlásit se účtem Matrix';

  @override
  String get syncPairWhereToFind =>
      'Najdeš ho na druhém zařízení v části Přidat zařízení — tam ho zkopíruj a sem vlož.';

  @override
  String get syncPayloadAgentBundle => 'Balíček agenta';

  @override
  String get syncPayloadAgentEntity => 'Entita agenta';

  @override
  String get syncPayloadAgentLink => 'Propojení agenta';

  @override
  String get syncPayloadAgentWakeCoordination => 'Koordinace probuzení agenta';

  @override
  String get syncPayloadAiConfig => 'Nastavení AI';

  @override
  String get syncPayloadAiConfigDelete => 'Smazání nastavení AI';

  @override
  String get syncPayloadBackfillRequest => 'Žádost o doplnění';

  @override
  String get syncPayloadBackfillResponse => 'Odpověď na doplnění';

  @override
  String get syncPayloadCompanionCustomization => 'Vzhled společníka';

  @override
  String get syncPayloadConfigFlag => 'Konfigurační příznak';

  @override
  String get syncPayloadConsumptionEvent => 'Spotřeba AI';

  @override
  String get syncPayloadDailyOsUserName => 'Jméno Daily OS';

  @override
  String get syncPayloadDeepBackfillInventory =>
      'Soupis pro hloubkové doplnění';

  @override
  String get syncPayloadDeepBackfillRequest => 'Žádost o hloubkové doplnění';

  @override
  String get syncPayloadEmbeddingVectors => 'Vektory';

  @override
  String get syncPayloadEntityDefinition => 'Definice entity';

  @override
  String get syncPayloadEntryLink => 'Odkaz na položku';

  @override
  String get syncPayloadGitHubAccount => 'Účet GitHub';

  @override
  String get syncPayloadJournalEntity => 'Položka deníku';

  @override
  String get syncPayloadMediaRequest => 'Žádost o média';

  @override
  String get syncPayloadNotification => 'Oznámení';

  @override
  String get syncPayloadNotificationStateUpdate => 'Aktualizace stavu oznámení';

  @override
  String get syncPayloadOutboxBundle => 'Odchozí balíček';

  @override
  String get syncPayloadSavedTaskFilter => 'Uložený filtr úkolů';

  @override
  String get syncPayloadSavedTaskFilterDelete =>
      'Smazání uloženého filtru úkolů';

  @override
  String get syncPayloadSyncNodeProfile => 'Profil synchronizačního uzlu';

  @override
  String get syncPayloadThemingSelection => 'Výběr tématu';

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
    return 'Příchozí: $count';
  }

  @override
  String syncQueueOutgoingSemanticLabel(int count) {
    return 'Odchozí: $count';
  }

  @override
  String syncReauthExplanation(String deviceName) {
    return 'Server synchronizace uložené heslo nepřijal. Zadej aktuální heslo ke svému synchronizačnímu účtu a odeber $deviceName.';
  }

  @override
  String get syncReauthInvalidPassword =>
      'Toto heslo nefungovalo. Zkontroluj ho a zkus to znovu.';

  @override
  String get syncReauthPasswordLabel => 'Heslo k synchronizačnímu účtu';

  @override
  String get syncReauthTitle => 'Potvrď, že jsi to ty';

  @override
  String get syncSetupCta => 'Nastavit synchronizaci';

  @override
  String get syncSetupEmptyFootnote =>
      'Běží na tvém vlastním synchronizačním serveru · nic neopouští tvá zařízení nešifrované';

  @override
  String get syncSetupEmptyFootnoteHosted =>
      'Tvůj vlastní synchronizační server nebo Lotti Sync · nic neopustí tvá zařízení nešifrované';

  @override
  String get syncSetupEmptyHint =>
      'Tvůj deník na každém tvém zařízení. End-to-end šifrovaný, jen mezi tvými zařízeními — bez cloudového účtu.';

  @override
  String get syncSetupEmptyTitle => 'Synchronizuj svá zařízení';

  @override
  String get syncSetupUseAccountLink => 'Místo toho se přihlásit účtem Matrix';

  @override
  String get syncStepAiSettings => 'AI nastavení';

  @override
  String get syncStepCategories => 'Kategorie';

  @override
  String get syncStepDashboards => 'Dashboardy';

  @override
  String get syncStepHabits => 'Zvyky';

  @override
  String get syncStepLabels => 'Štítky';

  @override
  String get syncStepMeasurables => 'Měřitelné hodnoty';

  @override
  String get syncStepPreferences => 'Motiv, oslovení a přepínače';

  @override
  String get syncStepSavedTaskFilters => 'Uložené filtry úkolů';

  @override
  String get syncStepSpeechDictionary => 'Slovník pro přepis řeči';

  @override
  String get syncSubscribeAnnual => 'Předplatit na rok';

  @override
  String get syncSubscribeAwaiting =>
      'Dokonči platbu v prohlížeči. Jakmile dorazí, tahle obrazovka bude pokračovat sama.';

  @override
  String get syncSubscribeClaiming =>
      'Platba přijata. Nastavuji tvůj účet pro synchronizaci…';

  @override
  String get syncSubscribeEntry => 'Pořídit Lotti Sync';

  @override
  String get syncSubscribeErrorAlreadySetUp =>
      'Účet tohoto předplatného už je nastavený. Přidej toto zařízení z některého zařízení, které už synchronizuje.';

  @override
  String get syncSubscribeErrorBrowser =>
      'Pro platbu se nepodařilo otevřít žádný prohlížeč.';

  @override
  String get syncSubscribeErrorInvalidBundle =>
      'Tahle aplikace odmítla účet, který tvé předplatné doručilo. Aktualizuj Lotti a zkus to znovu.';

  @override
  String get syncSubscribeErrorOffline =>
      'Nepodařilo se spojit s Lotti Sync. Zkontroluj připojení a zkus to znovu.';

  @override
  String get syncSubscribeErrorService =>
      'Lotti Sync to teď nedokázal dokončit. Zkus to znovu za pár minut.';

  @override
  String get syncSubscribeExpired =>
      'Platba vypršela dřív, než byla zaplacena. Vyber si plán a začni znovu.';

  @override
  String get syncSubscribeFootnote =>
      'Platba kartou nebo přes PayPal přes Paddle, našeho poskytovatele plateb. Zrušit můžeš kdykoli.';

  @override
  String get syncSubscribeIntro =>
      'Lotti zajistí synchronizaci mezi tvými zařízeními. Vše zůstává koncově šifrované, takže tvé záznamy můžou číst jen tvá vlastní zařízení — ani Lotti ne.';

  @override
  String get syncSubscribeMonthly => 'Předplatit na měsíc';

  @override
  String get syncSubscribeOpening => 'Otevírám zabezpečenou platbu…';

  @override
  String get syncSubscribeReopen => 'Znovu otevřít platbu';

  @override
  String get syncSubscribeTitle => 'Lotti Sync';

  @override
  String get syncVerifiedCelebrationBody =>
      'Odteď se všechno, co napíšeš, synchronizuje — end-to-end šifrované, ze stroje na stroj.';

  @override
  String get syncVerifiedCelebrationTitle => 'Tvoje zařízení si navzájem věří';

  @override
  String get syncVerifyModalTitle => 'Potvrď své zařízení';

  @override
  String get syncVerifyPromptLine1 => 'Obě obrazovky zobrazují sedm emoji.';

  @override
  String get syncVerifyPromptQuestion => 'Stejná emoji, stejné pořadí?';

  @override
  String get syncVerifyStaleConfirm => 'Přesto ověřit';

  @override
  String syncVerifyStaleMessage(String deviceName) {
    return '$deviceName se už nějakou dobu neozvalo. Ověření funguje, jen když je zapnuté, online a má otevřenou Lotti — jinak bude kontrola emoji čekat na odpověď, která nikdy nepřijde.';
  }

  @override
  String get syncVerifyStaleTitle => 'Toto zařízení může být offline';

  @override
  String get syncVerifyTheyDiffer => 'Liší se — zrušit';

  @override
  String get syncVerifyTheyMatch => 'Shodují se';

  @override
  String get syncWizardStepCheck => 'Zkontrolovat';

  @override
  String get syncWizardStepConnect => 'Připojit';

  @override
  String get syncWizardStepGetCode => 'Získat kód';

  @override
  String syncWizardStepStatus(int step, String label) {
    return 'Krok $step ze 3: $label';
  }

  @override
  String systemHealthAnalyzedWindow(String start, String end) {
    return 'Analyzováno $start → $end';
  }

  @override
  String get systemHealthChooseModelTitle => 'Vybrat model';

  @override
  String get systemHealthCopiedToast =>
      'Zpráva zkopírována. Známé vzory osobních údajů byly odstraněny.';

  @override
  String get systemHealthCopyButton => 'Kopírovat zprávu';

  @override
  String get systemHealthCustomFromLabel => 'Od';

  @override
  String get systemHealthCustomToLabel => 'Do';

  @override
  String get systemHealthDescription =>
      'Prohledá soubory logů v tomto zařízení a najde chyby, varování a pomalé dotazy, odstraní známé vzory osobních údajů a napíše krátkou zprávu, kterou můžeš vložit do programovacího asistenta.';

  @override
  String get systemHealthDomainsDescription =>
      'Analyzují se domény, které jsou zde zapnuté – stejné nastavení určuje, co se loguje. Pomalé dotazy jsou zahrnuty, když je zapnuté jejich logování.';

  @override
  String get systemHealthDomainsTitle => 'Domény logování';

  @override
  String get systemHealthFailedTitle => 'Analýza selhala';

  @override
  String systemHealthGeneratedAt(String time) {
    return 'Vytvořeno $time';
  }

  @override
  String get systemHealthHideDigest => 'Skrýt přehled';

  @override
  String get systemHealthModelDescription =>
      'Napíše zjištění z anonymizovaného přehledu. Navrhuje myslicí model tvého výchozího profilu.';

  @override
  String get systemHealthModelNone => 'Jen přehled, bez modelu';

  @override
  String get systemHealthModelNoneDescription =>
      'Nastav výchozí inferenční profil nebo přidej agentní textový model, abys získal zjištění.';

  @override
  String get systemHealthModelTitle => 'Model';

  @override
  String get systemHealthPresetCustom => 'Vlastní';

  @override
  String get systemHealthPresetLast14Days => '14 dní';

  @override
  String get systemHealthPresetLast24Hours => '24 h';

  @override
  String get systemHealthPresetLast7Days => '7 dní';

  @override
  String get systemHealthPreviousReportsDescription =>
      'Každá zpráva zůstává v tomto zařízení. Klepni na některou a zobrazí se znovu.';

  @override
  String get systemHealthPreviousReportsTitle => 'Předchozí zprávy';

  @override
  String get systemHealthRangeTitle => 'Časové období';

  @override
  String get systemHealthReportTitle => 'Zpráva';

  @override
  String get systemHealthRunButton => 'Spustit analýzu';

  @override
  String systemHealthSavedTo(String path) {
    return 'Uloženo do $path';
  }

  @override
  String get systemHealthShowDigest => 'Zobrazit přehled';

  @override
  String get taskActionBarAudioRecordingActive => 'Probíhá nahrávání zvuku';

  @override
  String get taskActionBarMoreActions => 'Další akce';

  @override
  String get taskActionBarOpenRunningTimer => 'Otevřít aktivní časovač';

  @override
  String get taskActionBarStopTracking => 'Zastavit sledování času';

  @override
  String get taskActionBarTrackTime => 'Sledovat čas';

  @override
  String get taskAgentAssignHint =>
      'Navrhne kroky a shrnutí pomocí vestavěné AI.';

  @override
  String get taskAgentAttributionUnavailable => 'Autorství není dostupné';

  @override
  String get taskAgentAutomaticUpdatesLabel => 'Automatické aktualizace';

  @override
  String get taskAgentAutomaticUpdatesNeedsSetup =>
      'Než zapneš automatické aktualizace, vyber nastavení AI.';

  @override
  String get taskAgentCancelTimerTooltip =>
      'Zrušit čekající automatickou aktualizaci';

  @override
  String get taskAgentChangeSetupTooltip => 'Změnit nastavení AI';

  @override
  String get taskAgentChooseModel => 'Vybrat model pro uvažování';

  @override
  String get taskAgentChooseProfile => 'Vyber profil inference';

  @override
  String taskAgentCountdownTooltip(String countdown) {
    return 'Příští automatické spuštění za $countdown';
  }

  @override
  String get taskAgentCreateChipLabel => 'Přiřadit agenta';

  @override
  String taskAgentCreateError(String error) {
    return 'Nepodařilo se vytvořit agenta: $error';
  }

  @override
  String get taskAgentCurrentSetupHeader => 'Aktuální nastavení';

  @override
  String get taskAgentCurrentSetupLabel => 'Aktuální nastavení';

  @override
  String get taskAgentDirectModelOverride => 'Přímé přepsání modelu';

  @override
  String get taskAgentDisableConfirmAction => 'Vypnout';

  @override
  String get taskAgentDisableConfirmBody =>
      'Aktuální zpráva zůstane viditelná, ale agent se nespustí, dokud nevybereš nastavení.';

  @override
  String get taskAgentDisableConfirmTitle => 'Vypnout AI pro tohoto agenta?';

  @override
  String get taskAgentInferenceProfileLabel => 'Inferenční profil';

  @override
  String get taskAgentModelPickerTitle => 'Vybrat model pro uvažování';

  @override
  String taskAgentNextUpdateIn(String countdown) {
    return 'Další aktualizace za $countdown';
  }

  @override
  String taskAgentNextUpdateInShort(String countdown) {
    return 'za $countdown';
  }

  @override
  String get taskAgentNoAiSetup => 'Bez nastavení AI';

  @override
  String get taskAgentNoAiSetupDescription =>
      'Pozastaví inferenci, dokud nevybereš profil nebo model.';

  @override
  String get taskAgentNoModelsAvailable =>
      'Nejsou dostupné žádné kompatibilní modely';

  @override
  String get taskAgentNoProfilesAvailable =>
      'Na tomto zařízení nejsou dostupné žádné profily';

  @override
  String get taskAgentNoProfileSelected => 'Žádné nastavení AI';

  @override
  String get taskAgentNoProfileSelectedDescription =>
      'Než agenta spustíš, vyber uložené nastavení nebo model.';

  @override
  String taskAgentProfileChangedToast(String profile) {
    return 'Pro všechny budoucí aktualizace agenta se bude používat $profile, dokud ho nezměníš.';
  }

  @override
  String get taskAgentProfileDefaultBadge => 'Výchozí model profilu';

  @override
  String get taskAgentReportOutdatedTitle => 'Tento souhrn je zastaralý';

  @override
  String get taskAgentReportUpToDate => 'Souhrn je aktuální';

  @override
  String get taskAgentRouteVia => 'přes';

  @override
  String get taskAgentRunNowTooltip => 'Spustit nyní';

  @override
  String get taskAgentSavingSetup => 'Ukládání nastavení agenta';

  @override
  String taskAgentSetupAndReportSemantics(String identity) {
    return 'Tato zpráva i aktuální nastavení používají $identity. Aktivuj pro změnu nastavení.';
  }

  @override
  String get taskAgentSetupBroken => 'Vybrané nastavení AI není dostupné';

  @override
  String taskAgentSetupChangedToast(String model) {
    return 'Pro všechny budoucí aktualizace se bude používat $model, dokud ho nezměníš.';
  }

  @override
  String get taskAgentSetupChoiceHelp =>
      'Vyber profil pro výchozí nastavení, nebo přepiš jen model pro uvažování.';

  @override
  String get taskAgentSetupOriginCategory =>
      'Zkopírováno z výchozího nastavení kategorie při vytvoření agenta';

  @override
  String get taskAgentSetupOriginDisabled => 'Vypnuto';

  @override
  String get taskAgentSetupOriginLegacy => 'Starší nastavení';

  @override
  String get taskAgentSetupOriginTemplate => 'Zkopírováno ze šablony';

  @override
  String get taskAgentSetupOriginUser =>
      'Toto nastavení jsi vybral pro tohoto agenta';

  @override
  String get taskAgentSetupPersistenceDescription =>
      'Změny platí pro každou budoucí aktualizaci, dokud je znovu nezměníš.';

  @override
  String taskAgentSetupSemantics(String identity) {
    return 'Aktuální nastavení: $identity. Aktivuj pro změnu nastavení.';
  }

  @override
  String get taskAgentSetupTitle => 'Nastavení agenta';

  @override
  String get taskAgentSkipScheduledUpdate => 'Přeskočit jednou';

  @override
  String get taskAgentStatusOutOfDate => 'Neaktuální';

  @override
  String get taskAgentStatusUpToDate => 'Aktuální';

  @override
  String get taskAgentThinkingModelLabel => 'Model pro uvažování';

  @override
  String get taskAgentThisReportHeader => 'Tato zpráva';

  @override
  String get taskAgentTurnOffSetup => 'Vypnout AI pro tohoto agenta';

  @override
  String get taskAgentUpdateNow => 'Aktualizovat nyní';

  @override
  String get taskAgentUpdatesOnChange => 'Aktualizace při změnách';

  @override
  String get taskAgentUseCategoryDefault =>
      'Zkopírovat výchozí nastavení kategorie';

  @override
  String get taskAgentUseCategoryDefaultDescription =>
      'Zkopíruje aktuální nastavení kategorie. Pozdější změny kategorie tohoto agenta neovlivní.';

  @override
  String get taskAgentUseProfileDefault => 'Použít výchozí model profilu';

  @override
  String taskBlockedByChipLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Blokováno $count úkoly',
      one: 'Blokováno 1 úkolem',
    );
    return '$_temp0';
  }

  @override
  String taskBlockedByChipTooltip(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Klepni pro zobrazení $count blokujících úkolů',
      one: 'Blokováno úkolem $title',
    );
    return '$_temp0';
  }

  @override
  String get taskBlockedByUnresolvedLabel =>
      'Blokující úkol není synchronizován';

  @override
  String get taskBlockedInCycleChipLabel => 'Blokováno v cyklu';

  @override
  String get taskBlockedInCycleTooltip =>
      'Tento úkol je součástí cyklu blokování: přes své blokující úkoly čeká sám na sebe. Dokonči některý úkol v cyklu nebo odeber jedno z jeho propojení, a cyklus se přeruší.';

  @override
  String taskBlockedReason(String title) {
    return 'Blokováno úkolem: $title';
  }

  @override
  String get taskBlockerPickerTitle => 'Co ho blokuje?';

  @override
  String get taskCategoryAllLabel => 'vše';

  @override
  String get taskCategoryLabel => 'Kategorie:';

  @override
  String get taskCategoryUnassignedLabel => 'nepřiřazeno';

  @override
  String get taskDetailLoadFailed => 'Tento úkol se nepodařilo načíst';

  @override
  String get taskDetailNotFound => 'Tento úkol už neexistuje';

  @override
  String get taskDetailRetry => 'Zkusit znovu';

  @override
  String get taskDocumentsAddAction => 'Napsat dokument';

  @override
  String get taskDocumentsAddActionHint =>
      'Řekni v chatu, co potřebuješ, nebo ho napiš ručně.';

  @override
  String get taskDocumentsClose => 'Zavřít dokument';

  @override
  String get taskDocumentsCopied => 'Markdown zkopírován';

  @override
  String get taskDocumentsCopy => 'Kopírovat jako Markdown';

  @override
  String get taskDocumentsCopyText => 'Kopírovat text';

  @override
  String get taskDocumentsCurrent => 'Aktuální';

  @override
  String get taskDocumentsDeleteMessage =>
      'Dokument a všechny jeho verze budou z tohoto úkolu odstraněny na všech zařízeních.';

  @override
  String get taskDocumentsDeleteTitle => 'Smazat tento dokument?';

  @override
  String get taskDocumentsEdit => 'Upravit dokument';

  @override
  String get taskDocumentsEditAction => 'Upravit';

  @override
  String get taskDocumentsEmpty =>
      'Poznámky, specifikace, dopisy: napiš je ručně, nebo si je nech napsat.';

  @override
  String get taskDocumentsGone => 'Tento dokument byl smazán.';

  @override
  String get taskDocumentsHistory => 'Verze';

  @override
  String get taskDocumentsModelUnknown => 'model, který nebyl zaznamenán';

  @override
  String get taskDocumentsMore => 'Více';

  @override
  String get taskDocumentsNew => 'Nový dokument';

  @override
  String get taskDocumentsNoText => 'Zatím bez textu';

  @override
  String get taskDocumentsRestored => 'Verze obnovena';

  @override
  String get taskDocumentsRestoredByYou => 'Obnoveno tebou';

  @override
  String get taskDocumentsRestoreStale =>
      'Mezitím přibyla novější verze. Podívej se na ni a pak obnov znovu.';

  @override
  String get taskDocumentsStale =>
      'Tento dokument se mezitím změnil. Ulož znovu, ať ti tvůj text zůstane; druhá verze zůstane mezi verzemi.';

  @override
  String get taskDocumentsTextHint => 'Začni psát';

  @override
  String get taskDocumentsTextLabel => 'Text';

  @override
  String get taskDocumentsTextUnavailable =>
      'Text na tomto zařízení zatím není k dispozici';

  @override
  String get taskDocumentsTitle => 'Dokumenty';

  @override
  String get taskDocumentsTitleLabel => 'Název';

  @override
  String get taskDocumentsUntitled => 'Bez názvu';

  @override
  String taskDocumentsVersion(int number) {
    return 'v$number';
  }

  @override
  String get taskDocumentsWrittenByAgent => 'Napsáno agentem';

  @override
  String taskDocumentsWrittenByModel(String model) {
    return 'Napsáno modelem $model';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModel(
    String model,
    String changer,
  ) {
    return 'Autor: $model, změny: $changer';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModelAndYou(
    String model,
    String changer,
  ) {
    return 'Autor: $model, změny: $changer a ty';
  }

  @override
  String taskDocumentsWrittenByModelEditedByYou(String model) {
    return 'Autor: $model, tvoje úpravy';
  }

  @override
  String get taskDocumentsWrittenByYou => 'Napsáno tebou';

  @override
  String taskDocumentsWrittenByYouChangedByModel(String model) {
    return 'Napsáno tebou, změny: $model';
  }

  @override
  String get taskDueDateLabel => 'Datum splnění';

  @override
  String taskDueDateWithDate(String date) {
    return 'Splnit do: $date';
  }

  @override
  String taskDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      one: '1 den',
    );
    return 'Splatné za $_temp0';
  }

  @override
  String get taskDueToday => 'Dnes splatné';

  @override
  String get taskDueTomorrow => 'Zítra splatné';

  @override
  String get taskDueYesterday => 'Včera splatné';

  @override
  String get taskEditTitleLabel => 'Upravit název úkolu';

  @override
  String get taskEstimateLabel => 'Odhad:';

  @override
  String get taskEstimateModalTitle => 'Odhad';

  @override
  String taskEstimateProgressLabel(String tracked, String estimate) {
    return '$tracked z $estimate';
  }

  @override
  String get taskEstimateQuickPickHint => 'Klepni pro uložení a zavření';

  @override
  String taskEstimateQuickPickSemanticsLabel(String duration) {
    return 'Nastavit odhad na $duration';
  }

  @override
  String taskEstimateTooltip(String tracked, String estimate) {
    return 'Zaznamenaný čas: $tracked z odhadovaných $estimate';
  }

  @override
  String get taskFirstRunAddChecklist => 'Přidat kontrolní seznam';

  @override
  String get taskFirstRunAddChecklistHint =>
      'Přidá seznam odškrtávatelných kroků.';

  @override
  String get taskFirstRunAssignAgent => 'Přiřadit agenta';

  @override
  String get taskFirstRunRecordAudio => 'Nahrát hlasovou poznámku';

  @override
  String get taskFirstRunRecordAudioHint =>
      'Otevře rekordér, aniž by spustil nahrávání.';

  @override
  String get taskFirstRunWriteNote => 'Napsat poznámku';

  @override
  String get taskFirstRunWriteNoteHint =>
      'Přidá propojenou poznámku na podrobnosti a myšlenky.';

  @override
  String get taskGoalsPickerTitle => 'Cíle, kterým tento úkol slouží';

  @override
  String get taskGoalsSaveFailed =>
      'Cíle tohoto úkolu se nepodařilo aktualizovat.';

  @override
  String get taskHistoryTitle => 'Historie';

  @override
  String taskLabelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count štítků',
      few: '$count štítky',
      one: '1 štítek',
    );
    return '$_temp0';
  }

  @override
  String taskLabelsMoreCount(int count) {
    return '+$count';
  }

  @override
  String get taskLabelsShowFewer => 'Zobrazit méně';

  @override
  String get taskLanguageArabic => 'Arabština';

  @override
  String get taskLanguageBengali => 'Bengálština';

  @override
  String get taskLanguageBulgarian => 'Bulharština';

  @override
  String get taskLanguageCatalan => 'Katalánština';

  @override
  String get taskLanguageChinese => 'Čínština';

  @override
  String get taskLanguageCroatian => 'Chorvatština';

  @override
  String get taskLanguageCzech => 'Čeština';

  @override
  String get taskLanguageDanish => 'Dánština';

  @override
  String get taskLanguageDutch => 'Nizozemština';

  @override
  String get taskLanguageEnglish => 'Angličtina';

  @override
  String get taskLanguageEstonian => 'Estonština';

  @override
  String get taskLanguageFinnish => 'Finština';

  @override
  String get taskLanguageFrench => 'Francouzština';

  @override
  String get taskLanguageGerman => 'Němčina';

  @override
  String get taskLanguageGreek => 'Řečtina';

  @override
  String get taskLanguageHebrew => 'Hebrejština';

  @override
  String get taskLanguageHindi => 'Hindština';

  @override
  String get taskLanguageHungarian => 'Maďarština';

  @override
  String get taskLanguageIgbo => 'Igboština';

  @override
  String get taskLanguageIndonesian => 'Indonéština';

  @override
  String get taskLanguageItalian => 'Italština';

  @override
  String get taskLanguageJapanese => 'Japonština';

  @override
  String get taskLanguageKorean => 'Korejština';

  @override
  String get taskLanguageLabel => 'Jazyk';

  @override
  String get taskLanguageLatvian => 'Lotyština';

  @override
  String get taskLanguageLithuanian => 'Litevština';

  @override
  String get taskLanguageNigerianPidgin => 'Nigerijský pidžin';

  @override
  String get taskLanguageNorwegian => 'Norština';

  @override
  String get taskLanguagePolish => 'Polština';

  @override
  String get taskLanguagePortuguese => 'Portugalština';

  @override
  String get taskLanguageRomanian => 'Rumunština';

  @override
  String get taskLanguageRussian => 'Ruština';

  @override
  String get taskLanguageSelectedLabel => 'Aktuálně vybráno';

  @override
  String get taskLanguageSerbian => 'Srbština';

  @override
  String get taskLanguageSetAction => 'Nastavit jazyk';

  @override
  String get taskLanguageSlovak => 'Slovenština';

  @override
  String get taskLanguageSlovenian => 'Slovinština';

  @override
  String get taskLanguageSpanish => 'Španělština';

  @override
  String get taskLanguageSwahili => 'Svahilština';

  @override
  String get taskLanguageSwedish => 'Švédština';

  @override
  String get taskLanguageThai => 'Thajština';

  @override
  String get taskLanguageTurkish => 'Turečtina';

  @override
  String get taskLanguageTwi => 'Twi';

  @override
  String get taskLanguageUkrainian => 'Ukrajinština';

  @override
  String get taskLanguageVietnamese => 'Vietnamština';

  @override
  String get taskLanguageYoruba => 'Jorubština';

  @override
  String get taskMetaAiSpendLabel => 'Výdaje na AI';

  @override
  String get taskMetaDetailsButton => 'Podrobnosti';

  @override
  String get taskMetaDueDateLabel => 'Datum splnění';

  @override
  String get taskMetaEstimateLabel => 'Odhad';

  @override
  String get taskMetaGoalsLabel => 'Cíle';

  @override
  String get taskMetaLabelsLabel => 'Štítky';

  @override
  String get taskMetaPeopleLabel => 'Lidé';

  @override
  String get taskMetaPriorityLabel => 'Priorita';

  @override
  String get taskMetaSheetTitle => 'Podrobnosti úkolu';

  @override
  String get taskMetaValueNotSet => 'Nenastaveno';

  @override
  String get taskNoDueDateLabel => 'Bez data splnění';

  @override
  String get taskNoEstimateLabel => 'Bez odhadu';

  @override
  String taskOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      one: '1 den',
    );
    return 'Po splatnosti o $_temp0';
  }

  @override
  String taskPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count osob',
      few: '$count osoby',
      one: '1 osoba',
    );
    return '$_temp0';
  }

  @override
  String get taskPeoplePickerTitle => 'Lidé u tohoto úkolu';

  @override
  String get taskPeopleSaveFailed =>
      'Lidi u tohoto úkolu se nepodařilo aktualizovat.';

  @override
  String get taskPreviewNoSummary => 'Zatím bez shrnutí.';

  @override
  String get taskPreviewOpenTask => 'Otevřít úkol';

  @override
  String get taskPriorityHigh => 'Vysoká';

  @override
  String get taskPriorityLow => 'Nízká';

  @override
  String get taskPriorityMedium => 'Střední';

  @override
  String taskPriorityTooltip(String priority) {
    return 'Priorita: $priority';
  }

  @override
  String get taskPriorityUrgent => 'Naléhavá';

  @override
  String get tasksAddLabelButton => 'Přidat štítek';

  @override
  String get tasksAgentFilterAll => 'Vše';

  @override
  String get tasksAgentFilterHasAgent => 'Má agenta';

  @override
  String get tasksAgentFilterNoAgent => 'Bez agenta';

  @override
  String get tasksAgentFilterTitle => 'Agent';

  @override
  String tasksCompactFilterCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filtrů',
      few: '$count filtry',
      one: '$count filtr',
    );
    return '$_temp0';
  }

  @override
  String get tasksDueViewDueToday => 'Dnes splatné';

  @override
  String get tasksDueViewOverdue => 'Po splatnosti';

  @override
  String get tasksDueViewsSemantics => 'Zobrazení podle termínu';

  @override
  String get tasksEmptyClearFilters => 'Zrušit filtry';

  @override
  String get tasksEmptyClearSearch => 'Vymazat hledání';

  @override
  String get tasksEmptyFilterMiss => 'Těmto filtrům neodpovídá žádný úkol';

  @override
  String get tasksEmptyNoOpenTasks => 'Žádné otevřené úkoly';

  @override
  String tasksEmptySearchMiss(String query) {
    return 'Nic neodpovídá „$query“';
  }

  @override
  String get taskSetCategoryLabel => 'Nastavit kategorii';

  @override
  String get taskSetDueDateLabel => 'Nastavit termín';

  @override
  String get taskSetEstimateLabel => 'Přidat odhad';

  @override
  String get tasksFilterApplyTitle => 'Použít filtr';

  @override
  String get tasksFilterClearAll => 'Vymazat vše';

  @override
  String get tasksFilterIgnoredBySearch => 'Hledání tento filtr nebere v úvahu';

  @override
  String get tasksFilterTitle => 'Filtrovat úkoly';

  @override
  String get taskShowcaseAudio => 'Audio';

  @override
  String taskShowcaseCompletedCount(int completed, int total) {
    return '$completed / $total hotovo';
  }

  @override
  String taskShowcaseDueDate(String date) {
    return 'Termín: $date';
  }

  @override
  String get taskShowcaseJumpToSection => 'Přejít na sekci';

  @override
  String get taskShowcaseLinked => 'Propojené';

  @override
  String get taskShowcaseNoResults => 'Žádné úkoly neodpovídají tvému hledání.';

  @override
  String get taskShowcaseReadMore => 'Číst dále';

  @override
  String taskShowcaseRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nahrávek',
      few: '$count nahrávky',
      one: '1 nahrávka',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count úkolů',
      few: '$count úkoly',
      one: '1 úkol',
    );
    return '$_temp0';
  }

  @override
  String get taskShowcaseTaskDescription => 'Popis úkolu';

  @override
  String get taskShowcaseTimeTracker => 'Sledování času';

  @override
  String get taskShowcaseTodo => 'Úkol';

  @override
  String get taskShowcaseTodos => 'Úkoly';

  @override
  String get tasksLabelFilterAll => 'Vše';

  @override
  String get tasksLabelFilterTitle => 'Štítek';

  @override
  String get tasksLabelFilterUnlabeled => 'Bez štítku';

  @override
  String get tasksLabelsDialogClose => 'Zavřít';

  @override
  String get tasksLabelsSheetApply => 'Použít';

  @override
  String get tasksLabelsSheetSearchHint => 'Hledat štítky…';

  @override
  String get tasksLabelsUpdateFailed => 'Nepodařilo se aktualizovat štítky';

  @override
  String get tasksListCompactModeTooltip => 'Kompaktní seznam';

  @override
  String get tasksListExpandedModeTooltip => 'Podrobný seznam';

  @override
  String get tasksListLoadFailed => 'Tvoje úkoly se nepodařilo načíst';

  @override
  String get tasksListRetry => 'Zkusit znovu';

  @override
  String get tasksPriorityFilterAll => 'Vše';

  @override
  String get tasksPriorityFilterTitle => 'Priorita';

  @override
  String get tasksPriorityP0Description => 'Naléhavé (co nejdříve)';

  @override
  String get tasksPriorityP1Description => 'Vysoká (brzy)';

  @override
  String get tasksPriorityP2Description => 'Střední (výchozí)';

  @override
  String get tasksPriorityP3Description => 'Nízká (kdykoliv)';

  @override
  String get tasksPriorityPickerTitle => 'Vyber prioritu';

  @override
  String get tasksQuickFilterUnassignedLabel => 'Nepřiřazeno';

  @override
  String get tasksSavedFilterDeleteConfirmTooltip => 'Klepni znovu pro smazání';

  @override
  String get tasksSavedFilterDeleteTooltip => 'Smazat uložený filtr';

  @override
  String get tasksSavedFilterDragHandleSemantics => 'Přetáhni pro změnu pořadí';

  @override
  String get tasksSavedFilterDueTodayMarker => 'Obsahuje úkoly splatné dnes';

  @override
  String get tasksSavedFilterOverdueMarker => 'Obsahuje úkoly po splatnosti';

  @override
  String get tasksSavedFilterRenameSemantics => 'Přejmenovat uložený filtr';

  @override
  String get tasksSavedFiltersAllShort => 'Vše';

  @override
  String get tasksSavedFiltersAllTasks => 'Všechny úkoly';

  @override
  String get tasksSavedFiltersCustom => 'Vlastní';

  @override
  String get tasksSavedFiltersDeleteConfirmAction => 'Smazat';

  @override
  String tasksSavedFiltersDeleteConfirmMessage(String name) {
    return 'Smazat uložený filtr „$name“? Tuto akci nelze vrátit zpět.';
  }

  @override
  String tasksSavedFiltersDeleteConfirmNamed(String name) {
    return 'Potvrdit smazání $name';
  }

  @override
  String tasksSavedFiltersDeleteNamed(String name) {
    return 'Smazat $name';
  }

  @override
  String get tasksSavedFiltersDone => 'Hotovo';

  @override
  String get tasksSavedFiltersEdit => 'Upravit';

  @override
  String get tasksSavedFiltersFilterNameLabel => 'Název filtru';

  @override
  String get tasksSavedFiltersGroupSemantics => 'Filtry úkolů';

  @override
  String get tasksSavedFiltersManageTooltip => 'Spravovat filtry úkolů';

  @override
  String tasksSavedFiltersPinNamed(String name) {
    return 'Připnout $name';
  }

  @override
  String get tasksSavedFiltersPinnedOnly => 'Jen připnuté';

  @override
  String get tasksSavedFiltersPinnedOnlyEmpty =>
      'Zatím nemáš žádné připnuté filtry. Vypni „Jen připnuté“ a připni filtry, které chceš mít na očích.';

  @override
  String get tasksSavedFiltersRailButton => 'Pohledy';

  @override
  String tasksSavedFiltersRenameNamed(String name) {
    return 'Přejmenovat $name';
  }

  @override
  String get tasksSavedFiltersReorderHelper =>
      'Přetažením nastavíš pořadí. Prvních pět filtrů se zobrazí v postranním panelu.';

  @override
  String get tasksSavedFiltersReorderHelperPinned =>
      'Přetažením nastavíš pořadí. Připnuté filtry se zobrazí v postranním panelu.';

  @override
  String get tasksSavedFiltersSaveAsNewButtonLabel => 'Uložit jako nový…';

  @override
  String get tasksSavedFiltersSaveAsNewDescription =>
      'Ponech stávající filtr beze změny a vytvoř samostatný.';

  @override
  String get tasksSavedFiltersSaveAsNewTitle => 'Uložit jako nový filtr';

  @override
  String get tasksSavedFiltersSaveButtonLabel => 'Uložit filtr…';

  @override
  String get tasksSavedFiltersSaveChoiceIntro =>
      'Zvol, jestli chceš aktualizovat uložený filtr, nebo vytvořit samostatný.';

  @override
  String get tasksSavedFiltersSaveChoiceTitle => 'Uložit filtr';

  @override
  String get tasksSavedFiltersSaveError =>
      'Filtr se nepodařilo uložit. Zkus to znovu.';

  @override
  String get tasksSavedFiltersSavePageHelper =>
      'Dej filtru krátký název. Pořadí můžeš později změnit ve Filtrech úkolů.';

  @override
  String get tasksSavedFiltersSavePopupCancel => 'Zrušit';

  @override
  String get tasksSavedFiltersSavePopupHint =>
      'např. Blokované nebo pozastavené';

  @override
  String get tasksSavedFiltersSavePopupSave => 'Uložit';

  @override
  String get tasksSavedFiltersSavePopupTitle => 'Pojmenuj tento filtr';

  @override
  String get tasksSavedFiltersSheetTitle => 'Filtry úkolů';

  @override
  String get tasksSavedFiltersShowLess => 'Zobrazit méně';

  @override
  String tasksSavedFiltersShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dalších uložených filtrů',
      few: '$count další uložené filtry',
      one: '1 další uložený filtr',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count úkolů',
      few: '$count úkoly',
      one: '1 úkol',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersUnpinNamed(String name) {
    return 'Odepnout $name';
  }

  @override
  String get tasksSavedFiltersUpdateButtonLabel => 'Aktualizovat filtr';

  @override
  String get tasksSavedFiltersUpdateExistingDescription =>
      'Nahraď jeho uložená kritéria aktuálním nastavením filtru.';

  @override
  String get tasksSavedFiltersUpdateExistingTitle =>
      'Aktualizovat stávající filtr';

  @override
  String get tasksSavedFilterToastDeleted => 'Filtr smazán';

  @override
  String tasksSavedFilterToastSaved(String name) {
    return 'Uloženo „$name“';
  }

  @override
  String tasksSavedFilterToastUpdated(String name) {
    return 'Aktualizováno „$name“';
  }

  @override
  String get tasksSearchNoLinkedTasks =>
      'Nenašly se žádné úkoly propojené s tímto pull requestem.';

  @override
  String get tasksSearchResultsSection => 'Výsledky';

  @override
  String get tasksShowCreationDate => 'Zobrazit datum vytvoření na kartách';

  @override
  String get tasksShowDueDate => 'Zobrazit datum splnění na kartách';

  @override
  String get tasksSortByCreationDate => 'Vytvořeno';

  @override
  String get tasksSortByDueDate => 'Termín dokončení';

  @override
  String get tasksSortByLabel => 'Seřadit podle';

  @override
  String get tasksSortByPriority => 'Priorita';

  @override
  String get taskStatusAll => 'Vše';

  @override
  String get taskStatusBlocked => 'Blokováno';

  @override
  String get taskStatusDone => 'Hotovo';

  @override
  String get taskStatusGroomed => 'Připraveno';

  @override
  String get taskStatusInProgress => 'Probíhá';

  @override
  String get taskStatusLabel => 'Stav:';

  @override
  String get taskStatusOnHold => 'Pozastaveno';

  @override
  String get taskStatusOpen => 'Otevřeno';

  @override
  String get taskStatusRejected => 'Odmítnuto';

  @override
  String get taskTitleEmpty => 'Bez názvu';

  @override
  String get taskTitlePrompt => 'Pojmenuj tento úkol';

  @override
  String get taskUntitled => '(bez názvu)';

  @override
  String get thinkingDisclosureCopied => 'Úvaha zkopírována';

  @override
  String get thinkingDisclosureCopy => 'Kopírovat úvahu';

  @override
  String get thinkingDisclosureHide => 'Skrýt úvahu';

  @override
  String get thinkingDisclosureShow => 'Zobrazit úvahu';

  @override
  String get thinkingDisclosureStateCollapsed => 'sbaleno';

  @override
  String get thinkingDisclosureStateExpanded => 'rozbaleno';

  @override
  String get timeEntryItemEnd => 'Konec';

  @override
  String get timeEntryItemRunning => 'Probíhá';

  @override
  String get timeEntryItemStart => 'Začátek';

  @override
  String get timelineDayToday => 'Dnes';

  @override
  String get timelineDayYesterday => 'Včera';

  @override
  String get timelineLoadOlder => 'Načíst starší';

  @override
  String get timelineRetryTranscription => 'Zkusit znovu';

  @override
  String get timelineShowLess => 'Zobrazit méně';

  @override
  String get timelineShowMore => 'Zobrazit více';

  @override
  String get timelineTranscribing => 'Přepisuji…';

  @override
  String get timelineTranscriptionFailed => 'Přepis selhal';

  @override
  String get timelineTranscriptMissing => 'Nepřepsáno';

  @override
  String timeTunnelAddToEvent(String title) {
    return 'Přidat k: $title';
  }

  @override
  String timeTunnelAfter(String memory) {
    return 'Potom: $memory';
  }

  @override
  String get timeTunnelAllMonths => 'Všechny měsíce';

  @override
  String get timeTunnelAllOfDay => 'Vše z toho dne';

  @override
  String timeTunnelAround(String title) {
    return 'Kolem: $title';
  }

  @override
  String get timeTunnelBackToToday => 'Zpět na dnešek';

  @override
  String timeTunnelBefore(String memory) {
    return 'Předtím: $memory';
  }

  @override
  String get timeTunnelBegins => 'Kde to začíná';

  @override
  String get timeTunnelBiographer => 'Průvodce životopisem';

  @override
  String get timeTunnelBiographerBusy => 'Okamžik…';

  @override
  String get timeTunnelBiographerChanged =>
      'Mezitím se něco změnilo. Zkus to znovu.';

  @override
  String get timeTunnelBiographerEmpty => 'Co má být jinak?';

  @override
  String get timeTunnelBiographerHint => 'Řekni to vlastními slovy';

  @override
  String get timeTunnelBiographerNoModel =>
      'Zatím není k dispozici žádný model AI. Vyber v nastavení výchozí profil, nebo napiš text vlastní rukou.';

  @override
  String get timeTunnelBiographerReady => 'Takhle by to mohlo znít.';

  @override
  String get timeTunnelBiographerShorter => 'Zkrať to';

  @override
  String timeTunnelBiographerTitle(String month) {
    return 'Rozhovor: $month';
  }

  @override
  String get timeTunnelBiographerWriteNow => 'Napiš to hned';

  @override
  String timeTunnelChapter(String month) {
    return 'Tvůj měsíc: $month';
  }

  @override
  String timeTunnelChapterChangedSince(String date) {
    return 'Potvrzeno $date, od té doby změněno';
  }

  @override
  String get timeTunnelChapterConfirm => 'Potvrdit';

  @override
  String timeTunnelChapterConfirmedOn(String date) {
    return 'Potvrzeno $date';
  }

  @override
  String get timeTunnelChapterDeleteMessage =>
      'Text a jeho dřívější verze se odstraní na všech zařízeních. Tvoje poznámky a rozhovor zůstanou.';

  @override
  String get timeTunnelChapterDeleteTitle => 'Smazat tento text?';

  @override
  String get timeTunnelChapterEdit => 'Upravit text';

  @override
  String get timeTunnelChapterGoOn => 'Mluvit dál';

  @override
  String timeTunnelChapterOffer(String month) {
    return 'Jaký pro tebe byl $month? Povídej mi o něm a já ti to pomůžu říct několika větami.';
  }

  @override
  String get timeTunnelChapterTalk => 'Mluvit o tom';

  @override
  String get timeTunnelChooseQuote => 'Vybrat úryvek';

  @override
  String get timeTunnelChooseQuoteHint =>
      'Klepni na slova, která chceš znovu slyšet.';

  @override
  String timeTunnelChooseSpan(String shown) {
    return '$shown, vyber, čím proletíš';
  }

  @override
  String get timeTunnelEmpty =>
      'Tento rok je zatím otevřený temný prostor. Události, které zaznamenáš, čas, který věnuješ projektu, a check-iny s lidmi ho rozsvítí.';

  @override
  String get timeTunnelEventAround => 'Všechno kolem';

  @override
  String get timeTunnelEverything => 'Vše';

  @override
  String timeTunnelFirstEntry(String date) {
    return 'První záznam, $date';
  }

  @override
  String get timeTunnelFlight => 'Let';

  @override
  String get timeTunnelFlyThrough => 'Proletět';

  @override
  String timeTunnelFlyThroughMonth(String month) {
    return 'Proletět měsíc $month';
  }

  @override
  String timeTunnelGoalAverage(String goal, String value) {
    return '$goal: Ø $value';
  }

  @override
  String timeTunnelGoalPerDay(String goal, String value) {
    return '$goal: Ø $value denně';
  }

  @override
  String timeTunnelGoalPerWeek(String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}krát za ten týden',
      few: '${count}krát za ten týden',
      one: 'jednou za ten týden',
    );
    return '$goal: $_temp0';
  }

  @override
  String get timeTunnelGoTo => 'Přejít na';

  @override
  String timeTunnelGoToYear(String year) {
    return 'Přejít na $year';
  }

  @override
  String get timeTunnelKeepQuiet => 'Nechat v tichosti';

  @override
  String timeTunnelLightHint(String goal) {
    return '$goal: teplejší v dobrých týdnech';
  }

  @override
  String get timeTunnelLightTitle => 'Co rozsvěcuje rok';

  @override
  String get timeTunnelLoadError =>
      'Rok se na tomto zařízení nepodařilo načíst.';

  @override
  String get timeTunnelMakeEvent => 'Udělat z toho událost';

  @override
  String get timeTunnelMattered => 'Tohle bylo důležité';

  @override
  String timeTunnelMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vzpomínek',
      few: '$count vzpomínky',
      one: 'Jedna vzpomínka',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelMonthBannerCta => 'Ohlédnout se';

  @override
  String timeTunnelMonthBannerHeadline(String month) {
    return 'Tvůj měsíc $month je připravený.';
  }

  @override
  String timeTunnelMonthBannerSemanticLabel(String month) {
    return 'Banner o tvém měsíci $month';
  }

  @override
  String get timeTunnelMonthEmpty => 'Žádné vzpomínky';

  @override
  String get timeTunnelMonthNoteFailed =>
      'Poznámku se nepodařilo uložit. Tvá slova tu zůstala.';

  @override
  String timeTunnelMonthNoteHint(String month) {
    return 'Jaký byl měsíc $month?';
  }

  @override
  String get timeTunnelMonthNotes => 'Tvoje poznámky';

  @override
  String get timeTunnelMonthOthers => 'Také tento měsíc';

  @override
  String get timeTunnelMonths => 'Měsíce';

  @override
  String get timeTunnelMonthTime => 'Kam šel čas';

  @override
  String get timeTunnelNewerMemory => 'Novější vzpomínka';

  @override
  String get timeTunnelNextMemory => 'Další vzpomínka';

  @override
  String get timeTunnelNothingTracked => 'Žádný zaznamenaný čas';

  @override
  String get timeTunnelOlderMemory => 'Starší vzpomínka';

  @override
  String get timeTunnelOpenCheckIn => 'Otevřít check-in';

  @override
  String get timeTunnelOpenDay => 'Otevřít den';

  @override
  String get timeTunnelOpenEvent => 'Otevřít událost';

  @override
  String get timeTunnelOpenPerson => 'Otevřít osobu';

  @override
  String get timeTunnelOpenProject => 'Otevřít projekt';

  @override
  String get timeTunnelOpenReport => 'Otevřít zprávu';

  @override
  String get timeTunnelOurTime => 'Náš čas';

  @override
  String get timeTunnelOwnWords => 'Tvými vlastními slovy';

  @override
  String get timeTunnelPicturedPosts => 'Jen příspěvky s fotkami nebo videi';

  @override
  String get timeTunnelPlay => 'Přehrát můj rok';

  @override
  String get timeTunnelPlayRecording => 'Přehrát celou nahrávku';

  @override
  String get timeTunnelQuieted =>
      'V tichosti: zůstane světelným bodem, dokud na něj neklepneš.';

  @override
  String get timeTunnelQuietMemory => 'Tichá vzpomínka';

  @override
  String timeTunnelRailLabel(String year) {
    return 'Vzpomínky z roku $year';
  }

  @override
  String get timeTunnelRemoveQuote => 'Odebrat citát';

  @override
  String get timeTunnelReport => 'Zpráva';

  @override
  String get timeTunnelShowEverything => 'Zobrazit vše';

  @override
  String get timeTunnelShowIn => 'Zobrazit v tunelu času';

  @override
  String get timeTunnelShowPosts => 'Zobrazit příspěvky ze sociálních sítí';

  @override
  String get timeTunnelShowQuiet => 'Zobrazit tiché vzpomínky';

  @override
  String get timeTunnelShowQuietHint => 'Dokud tunel neopustíš';

  @override
  String get timeTunnelShowThatWeek => 'Zobrazit celý ten týden';

  @override
  String get timeTunnelShowTime => 'Zobrazit zaznamenaný čas';

  @override
  String get timeTunnelShowTimeHint => 'Hodiny každého týdne u vzpomínek';

  @override
  String timeTunnelStepsPerDay(String steps) {
    return 'Ø $steps kroků denně';
  }

  @override
  String timeTunnelSummaryProjectDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projekt, $count dní',
      many: 'Projekt, $count dne',
      few: 'Projekt, $count dny',
      one: 'Projekt, jeden den',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryProjectWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projekt, $count týdnů',
      many: 'Projekt, $count týdne',
      few: 'Projekt, $count týdny',
      one: 'Projekt, jeden týden',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cesta, $count dní',
      many: 'Cesta, $count dne',
      few: 'Cesta, $count dny',
      one: 'Cesta, jeden den',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cesta, $count týdnů',
      many: 'Cesta, $count týdne',
      few: 'Cesta, $count týdny',
      one: 'Cesta, jeden týden',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelThatWeek => 'Ten týden';

  @override
  String get timeTunnelThisWeek => 'Tento týden';

  @override
  String get timeTunnelTick => 'Lehké tiknutí';

  @override
  String get timeTunnelTickHint =>
      'Krátké ťuknutí za každou vzpomínku, kterou mineš';

  @override
  String get timeTunnelTitle => 'Tunel času';

  @override
  String get timeTunnelTogetherToday => 'Váš vztah dnes';

  @override
  String timeTunnelTracked(String time) {
    return 'Zaznamenáno $time';
  }

  @override
  String get timeTunnelTrailAll => 'Vše';

  @override
  String get timeTunnelViewOptions => 'Možnosti zobrazení';

  @override
  String timeTunnelWeeksBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Před $count týdny',
      many: 'Před $count týdne',
      few: 'Před $count týdny',
      one: 'Před týdnem',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelWith(String name) {
    return 'S osobou $name';
  }

  @override
  String timeTunnelYearsBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Před $count lety',
      many: 'Před $count roku',
      few: 'Před $count lety',
      one: 'Před rokem',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelYourDay => 'Tvůj den';

  @override
  String tinyAsrModelSize(String size) {
    return '$size MB';
  }

  @override
  String get tinyAsrProviderDescription =>
      'Přepisuj řeč na tomto zařízení bez serveru. Stáhni jazyky, kterými mluvíš, a pak jeden vyber ve svém inferenčním profilu.';

  @override
  String get tinyAsrSearchHint => 'Hledat jazyky';

  @override
  String get transcriptCorrectionNotSaved =>
      'Tvou odpověď se nepodařilo uložit. Zkus to znovu.';

  @override
  String transcriptCorrectionSemantics(String heard, String term) {
    return '$heard, navržená oprava: $term';
  }

  @override
  String get transcriptCorrectionsHint =>
      'Tvoje slova zůstanou, jak jsou, dokud opravu nepřijmeš.';

  @override
  String get transcriptCorrectionsHintSummaryWaits =>
      'Tvoje slova zůstanou, jak jsou, dokud opravu nepřijmeš. Shrnutí čeká na tvou odpověď.';

  @override
  String transcriptCorrectionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Je to slyšet správně?',
      many: 'Je to slyšet správně?',
      few: 'Je to slyšet správně?',
      one: 'Je to slyšet správně?',
    );
    return '$_temp0';
  }

  @override
  String transcriptLanguageLabel(String language) {
    return 'Jazyk: $language';
  }

  @override
  String transcriptModelLabel(String provider, String model) {
    return 'Model: $provider, $model';
  }

  @override
  String ttsModelDownloadConfirm(String size) {
    return 'Stáhnout ($size)';
  }

  @override
  String ttsModelDownloadMessage(String size) {
    return 'Předčítání běží na tomto zařízení a vyžaduje jednorázové stažení hlasového modelu o velikosti $size. Doporučujeme Wi-Fi.';
  }

  @override
  String get ttsModelDownloadTitle => 'Stáhnout hlasový model?';

  @override
  String unifiedGoalsArchivedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Archivovaných cílů · $count',
      few: 'Archivované cíle · $count',
      one: 'Archivovaný cíl · 1',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsEmptyInvitation =>
      'Řekni svému kouči, co letos chceš. Vznikne z toho cíl s jedním prvním krokem.';

  @override
  String get unifiedGoalStatusAchieved => 'Cíl splněn';

  @override
  String get unifiedGoalStatusAtRisk => 'V ohrožení';

  @override
  String get unifiedGoalStatusRecovering => 'Návrat do tempa';

  @override
  String unifiedGoalSummaryAllOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Všech $count návyků je na dobré cestě – dnes není potřeba nic.',
      few: 'Všechny $count návyky jsou na dobré cestě – dnes není potřeba nic.',
      one: 'Tvůj návyk je na dobré cestě – dnes není potřeba nic.',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalSummaryNoData =>
      'Zatím nic zaznamenáno. Zaznamenej návyk nebo přidej, co sledovat.';

  @override
  String unifiedGoalSummaryPartial(int onTrack, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$onTrack z $total návyků na dobré cestě',
      few: '$onTrack z $total návyků na dobré cestě',
      one: '$onTrack z 1 návyku na dobré cestě',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsUngroupedHabitsHeader => 'Bez cíle';

  @override
  String get unlinkButton => 'Zrušit propojení';

  @override
  String unlinkTaskConfirmNamed(String title) {
    return 'Odpojit „$title“? Samotný úkol se nesmaže.';
  }

  @override
  String get unlinkTaskFailedMessage =>
      'Propojení úkolu se nepodařilo zrušit. Zkus to prosím znovu.';

  @override
  String get unlinkTaskTitle => 'Zrušit propojení úkolu';

  @override
  String get videoCannotPlay => 'Toto video nelze přehrát.';

  @override
  String get videoExitFullScreen => 'Ukončit celou obrazovku';

  @override
  String get videoFullScreen => 'Celá obrazovka';

  @override
  String get videoNotOnThisDevice =>
      'Toto video zatím není v tomto zařízení. Pokud je pro tvůj synchronizační server příliš velké, zůstává v zařízení, kde bylo přidáno.';

  @override
  String get videoPause => 'Pozastavit video';

  @override
  String get videoPlay => 'Přehrát video';

  @override
  String get videoStaysOnThisDevice =>
      'Příliš velké pro tvůj synchronizační server, proto toto video zůstává v tomto zařízení.';

  @override
  String get videoTimeline => 'Časová osa videa';

  @override
  String get viewMenuTitle => 'Zobrazit';

  @override
  String get viewMenuZoomIn => 'Přiblížit';

  @override
  String get viewMenuZoomOut => 'Oddálit';

  @override
  String get viewMenuZoomReset => 'Skutečná velikost';

  @override
  String get voiceAutoSend => 'Odeslat, když domluvím';

  @override
  String get voiceNoteInboxDismiss => 'Nechat jako poznámku';

  @override
  String get voiceNoteInboxKept => 'Odebráno z tohoto seznamu';

  @override
  String get voiceNoteInboxKeptDescription =>
      'Nahrávka zůstává ve tvém deníku.';

  @override
  String get voiceNoteInboxMakeTask => 'Udělat z ní úkol';

  @override
  String get voiceNoteInboxMakeTaskFailed => 'Úkol se nepodařilo vytvořit';

  @override
  String get voiceNoteInboxMakeTaskFailedDescription =>
      'Hlasová poznámka tu zůstává.';

  @override
  String get voiceNoteInboxTitle => 'Hlasové poznámky bez úkolu';

  @override
  String get voiceNoteInboxUntitled => 'Zatím nepřepsáno';

  @override
  String get whatsNewBadgeNew => 'NOVÉ';

  @override
  String get whatsNewDoneButton => 'Hotovo';

  @override
  String get whatsNewSkipButton => 'Přeskočit';

  @override
  String get yearInSpaceTitle => 'Rok ve vesmíru';

  @override
  String get yearInSpaceUnavailable =>
      'Rok ve vesmíru potřebuje 3D grafiku, která se na tomto zařízení nespustila.';
}
