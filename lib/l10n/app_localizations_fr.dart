// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get activeLabel => 'Actif';

  @override
  String get addActionAddEvent => 'Ajouter un événement';

  @override
  String get addActionAddEventHint => 'Crée un événement et l\'ouvre.';

  @override
  String get addActionAddImageFromClipboard => 'Coller une image';

  @override
  String get addActionAddImageFromClipboardHint =>
      'Joint l\'image de ton presse-papiers.';

  @override
  String get addActionAddScreenshot => 'Faire une capture d\'écran';

  @override
  String get addActionAddScreenshotHint =>
      'Ferme ce menu, puis capture l\'écran.';

  @override
  String get addActionAddTask => 'Ajouter une tâche';

  @override
  String get addActionAddTimer => 'Minuteur';

  @override
  String get addActionAddTimeRecording =>
      'Commencer l\'enregistrement du temps';

  @override
  String get addActionCreateLinkedTask => 'Lier une nouvelle tâche';

  @override
  String get addActionCreateLinkedTaskHint =>
      'Crée et ouvre une nouvelle tâche liée à celle-ci.';

  @override
  String get addActionCreateTask => 'Ajouter une tâche';

  @override
  String get addActionCreateTaskHint => 'Crée une nouvelle tâche et l\'ouvre.';

  @override
  String get addActionImportImage => 'Importer une image';

  @override
  String get addActionImportImageHint =>
      'Ouvre ta galerie ou le sélecteur de fichiers.';

  @override
  String get addActionImportVideo => 'Importer une vidéo';

  @override
  String get addActionPasteImageFailed =>
      'Impossible de coller une image du presse-papiers';

  @override
  String get addActionStartTimer => 'Démarrer un minuteur';

  @override
  String get addActionStartTimerHint =>
      'Commence à suivre le temps immédiatement.';

  @override
  String get addHabitCommentLabel => 'Commentaire';

  @override
  String get addHabitDateLabel => 'Terminé à';

  @override
  String get addLinkedEntryLabel => 'Ajouter une entrée liée';

  @override
  String get addMeasurementCommentLabel => 'Commentaire';

  @override
  String get addMeasurementDateLabel => 'Observé à';

  @override
  String get addMeasurementSaveButton => 'Enregistrer';

  @override
  String get addToDictionary => 'Ajouter au dictionnaire';

  @override
  String get addToDictionaryDuplicate =>
      'Le terme existe déjà dans le dictionnaire';

  @override
  String get addToDictionarySaveFailed =>
      'Échec de l\'enregistrement du dictionnaire';

  @override
  String get addToDictionarySuccess => 'Terme ajouté au dictionnaire';

  @override
  String get addToDictionaryTooLong => 'Terme trop long (max 50 caractères)';

  @override
  String agentABComparisonChoose(String option) {
    return 'Choisir $option';
  }

  @override
  String agentABComparisonOption(String option) {
    return 'Option $option';
  }

  @override
  String agentABComparisonPrefer(String option) {
    return 'Je préfère l\'Option $option';
  }

  @override
  String get agentBinaryChoiceNo => 'Non';

  @override
  String get agentBinaryChoiceYes => 'Oui';

  @override
  String agentCardListenMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get agentCardSkipNextUpdate => 'Ignorer la prochaine mise à jour';

  @override
  String agentCardSummaryAge(String age) {
    return 'Résumé mis à jour $age';
  }

  @override
  String get agentCardUpdate => 'Actualiser';

  @override
  String get agentCategoryRatingsScaleMax => 'Corriger d\'abord';

  @override
  String get agentCategoryRatingsScaleMin => 'Laisser';

  @override
  String agentCategoryRatingsStarLabel(int starIndex, int totalStars) {
    return '$starIndex sur $totalStars étoiles';
  }

  @override
  String get agentCategoryRatingsSubmit => 'Utiliser ces priorités';

  @override
  String get agentCategoryRatingsSubtitle =>
      'À quel point c\'est important que je corrige chacun de ces points ? 1 = laisse comme ça, 5 = corrige ça en premier.';

  @override
  String get agentCategoryRatingsTitle => 'Aide-moi à prioriser';

  @override
  String agentChatFailedOutOfCredit(String message) {
    return 'Le crédit de ton compte chez ton fournisseur d\'IA est épuisé : $message';
  }

  @override
  String agentChatFailedProviderSaid(String message) {
    return 'Ton fournisseur d\'IA a répondu : $message';
  }

  @override
  String agentControlsActionError(String error) {
    return 'L\'action a échoué : $error';
  }

  @override
  String get agentControlsDeleteButton => 'Supprimer définitivement';

  @override
  String get agentControlsDeleteDialogContent =>
      'Toutes les données de cet agent seront définitivement supprimées, y compris son historique, ses rapports et ses observations. Cette action est irréversible.';

  @override
  String get agentControlsDeleteDialogTitle => 'Supprimer l\'agent ?';

  @override
  String get agentControlsDestroyButton => 'Détruire';

  @override
  String get agentControlsDestroyDialogContent =>
      'Cela désactivera définitivement l\'agent. Son historique sera conservé pour audit.';

  @override
  String get agentControlsDestroyDialogTitle => 'Détruire l\'agent ?';

  @override
  String get agentControlsDestroyedMessage => 'Cet agent a été détruit.';

  @override
  String get agentControlsPauseButton => 'Pause';

  @override
  String get agentControlsReanalyzeButton => 'Réanalyser';

  @override
  String get agentControlsResumeButton => 'Reprendre';

  @override
  String get agentConversationEmpty => 'Pas encore de conversations.';

  @override
  String get agentConversationLiveBanner =>
      'L’agent travaille encore sur cette conversation. Si tu l’arrêtes, les messages déjà enregistrés sont conservés et la réponse en cours est abandonnée.';

  @override
  String get agentConversationStopped => 'Arrêtée';

  @override
  String agentConversationThreadSummary(
    int messageCount,
    int toolCallCount,
    String shortId,
  ) {
    return '$messageCount messages, $toolCallCount appels d\'outils · $shortId';
  }

  @override
  String agentConversationTokenCount(String tokenCount) {
    return '$tokenCount jetons';
  }

  @override
  String get agentDefaultProfileLabel => 'Profil d\'inférence par défaut';

  @override
  String agentDetailErrorLoading(String error) {
    return 'Erreur lors du chargement de l\'agent : $error';
  }

  @override
  String get agentDetailNotFound => 'Agent introuvable.';

  @override
  String get agentDetailUnexpectedType => 'Type d\'entité inattendu.';

  @override
  String get agentEvolutionApprovalRate => 'Taux d\'approbation';

  @override
  String get agentEvolutionChartMttrTrend => 'Tendance MTTR';

  @override
  String get agentEvolutionChartSuccessRateTrend => 'Taux de réussite';

  @override
  String get agentEvolutionChartVersionPerformance => 'Par version';

  @override
  String get agentEvolutionChartWakeHistory => 'Historique des réveils';

  @override
  String get agentEvolutionChatPlaceholder =>
      'Partage tes retours ou demande des infos sur les performances...';

  @override
  String get agentEvolutionCurrentDirectives => 'Directives actuelles';

  @override
  String get agentEvolutionHistoryTitle => 'Historique d\'évolution';

  @override
  String get agentEvolutionMetricActive => 'Actifs';

  @override
  String get agentEvolutionMetricAvgDuration => 'Durée moy.';

  @override
  String get agentEvolutionMetricFailures => 'Échecs';

  @override
  String get agentEvolutionMetricSuccess => 'Succès';

  @override
  String get agentEvolutionMetricWakes => 'Réveils';

  @override
  String get agentEvolutionNoSessions =>
      'Aucune session d\'évolution pour l\'instant';

  @override
  String get agentEvolutionNoteRecorded => 'Note enregistrée';

  @override
  String get agentEvolutionProposalApprovalFailed =>
      'Échec de l\'approbation — réessaie';

  @override
  String get agentEvolutionProposalRationale => 'Justification';

  @override
  String get agentEvolutionProposalRejected =>
      'Proposition rejetée — continue la conversation';

  @override
  String get agentEvolutionProposalTitle => 'Modifications proposées';

  @override
  String get agentEvolutionProposedDirectives => 'Directives proposées';

  @override
  String get agentEvolutionSessionAbandoned =>
      'Session terminée sans modifications';

  @override
  String agentEvolutionSessionCompleted(int version) {
    return 'Session terminée — version $version créée';
  }

  @override
  String get agentEvolutionSessionCount => 'Sessions';

  @override
  String get agentEvolutionSessionError =>
      'Impossible de démarrer la session d\'évolution';

  @override
  String agentEvolutionSessionProgress(int sessionNumber, int totalSessions) {
    return 'Session $sessionNumber sur $totalSessions';
  }

  @override
  String get agentEvolutionSessionStarting =>
      'Démarrage de la session d\'évolution...';

  @override
  String agentEvolutionSessionTitle(int sessionNumber) {
    return 'Évolution #$sessionNumber';
  }

  @override
  String agentEvolutionSoulCurrentField(String field) {
    return 'Actuel — $field';
  }

  @override
  String agentEvolutionSoulProposedField(String field) {
    return 'Proposé — $field';
  }

  @override
  String get agentEvolutionStatusAbandoned => 'Abandonné';

  @override
  String get agentEvolutionStatusActive => 'Actif';

  @override
  String get agentEvolutionStatusCompleted => 'Terminé';

  @override
  String get agentEvolutionTimelineFeedbackLabel => 'Retours';

  @override
  String get agentEvolutionVersionProposed => 'Version proposée';

  @override
  String get agentFeedbackCategoryAccuracy => 'Précision';

  @override
  String get agentFeedbackCategoryBreakdownTitle => 'Répartition par catégorie';

  @override
  String get agentFeedbackCategoryCommunication => 'Communication';

  @override
  String get agentFeedbackCategoryGeneral => 'Général';

  @override
  String get agentFeedbackCategoryPrioritization => 'Priorisation';

  @override
  String get agentFeedbackCategoryTimeliness => 'Ponctualité';

  @override
  String get agentFeedbackCategoryTooling => 'Outils';

  @override
  String get agentFeedbackClassificationTitle => 'Classification des retours';

  @override
  String get agentFeedbackExcellenceTitle => 'Notes d\'excellence';

  @override
  String get agentFeedbackGrievancesTitle => 'Griefs';

  @override
  String get agentFeedbackHighPriorityTitle => 'Retours hautement prioritaires';

  @override
  String agentFeedbackItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$_temp0';
  }

  @override
  String get agentFeedbackSourceDecision => 'Décision';

  @override
  String get agentFeedbackSourceMetric => 'Métrique';

  @override
  String get agentFeedbackSourceObservation => 'Observation';

  @override
  String get agentFeedbackSourceRating => 'Évaluation';

  @override
  String get agentFormSectionTitle => 'Ton agent';

  @override
  String get agentInstancesEmptyFiltered =>
      'Aucune instance ne correspond à tes filtres.';

  @override
  String get agentInstancesFilterClearAll => 'Tout effacer';

  @override
  String get agentInstancesFilterClearSection => 'Effacer';

  @override
  String get agentInstancesFilterSectionSoul => 'Âme';

  @override
  String get agentInstancesFilterSectionStatus => 'Statut';

  @override
  String get agentInstancesFilterSectionType => 'Type';

  @override
  String agentInstancesGroupActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actifs',
      one: '$count actif',
    );
    return '$_temp0';
  }

  @override
  String get agentInstancesGroupBySoul => 'Âme';

  @override
  String get agentInstancesGroupByStatus => 'Statut';

  @override
  String get agentInstancesGroupByType => 'Type';

  @override
  String get agentInstancesKindEvolution => 'Évolution';

  @override
  String get agentInstancesKindTaskAgent => 'Agent de tâches';

  @override
  String get agentInstancesPageTitle => 'Instances d\'agents';

  @override
  String agentInstancesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instances',
      one: '$count instance',
    );
    return '$_temp0';
  }

  @override
  String agentInstancesResultCountFiltered(int filtered, int total) {
    return '$filtered sur $total';
  }

  @override
  String get agentInstancesSearchClear => 'Effacer la recherche';

  @override
  String get agentInstancesSearchPlaceholder => 'Rechercher des instances…';

  @override
  String get agentInstancesSortName => 'Nom';

  @override
  String get agentInstancesSortOldest => 'Plus anciennes';

  @override
  String get agentInstancesSortRecent => 'Récentes';

  @override
  String get agentInstancesTitle => 'Instances';

  @override
  String get agentInstancesToolbarFilters => 'Filtres';

  @override
  String get agentInstancesToolbarGroupBy => 'Grouper par';

  @override
  String get agentInstancesUnassignedSoul => 'Non attribué';

  @override
  String get agentKnowledgeConfirm => 'Confirmer';

  @override
  String get agentKnowledgeEdit => 'Modifier';

  @override
  String get agentKnowledgeEditCancel => 'Annuler';

  @override
  String get agentKnowledgeEditHookHint => 'Résumé en une ligne';

  @override
  String get agentKnowledgeEditSave => 'Enregistrer';

  @override
  String get agentKnowledgeEditStatementHint => 'Que dois-je retenir ?';

  @override
  String get agentKnowledgeEditTitle => 'Modifie ce dont je me souviens';

  @override
  String get agentKnowledgeEmpty =>
      'Rien pour l\'instant — je retiendrai ce que tu me dis.';

  @override
  String get agentKnowledgeFactOptions => 'Options pour ce fait';

  @override
  String get agentKnowledgeLoadError =>
      'Impossible de charger ce que j\'ai appris.';

  @override
  String get agentKnowledgeProposedHeader => 'Est-ce que j\'ai bien compris ?';

  @override
  String get agentKnowledgeRetract => 'Oublier';

  @override
  String get agentKnowledgeRetry => 'Réessayer';

  @override
  String get agentKnowledgeSaveFailed =>
      'Ça n\'a pas été enregistré. Réessaie.';

  @override
  String get agentKnowledgeStale => 'Toujours vrai ?';

  @override
  String get agentKnowledgeStillTrueYes => 'Oui';

  @override
  String get agentKnowledgeTitle => 'Ce que j\'ai appris';

  @override
  String get agentLifecycleActive => 'Actif';

  @override
  String get agentLifecycleCreated => 'Créé';

  @override
  String get agentLifecycleDestroyed => 'Détruit';

  @override
  String get agentLifecycleDormant => 'En sommeil';

  @override
  String get agentMessageKindAction => 'Action';

  @override
  String get agentMessageKindMilestone => 'Jalon';

  @override
  String get agentMessageKindObservation => 'Observation';

  @override
  String get agentMessageKindRetraction => 'Rétractation';

  @override
  String get agentMessageKindSummary => 'Résumé';

  @override
  String get agentMessageKindSystem => 'Système';

  @override
  String get agentMessageKindSystemPrompt => 'Prompt système';

  @override
  String get agentMessageKindThought => 'Pensée';

  @override
  String get agentMessageKindToolResult => 'Résultat d\'outil';

  @override
  String get agentMessageKindUser => 'Utilisateur';

  @override
  String get agentMessagePayloadEmpty => '(aucun contenu)';

  @override
  String get agentMessagesEmpty => 'Aucun message pour l\'instant.';

  @override
  String agentMessagesErrorLoading(String error) {
    return 'Échec du chargement des messages : $error';
  }

  @override
  String get agentObservationsEmpty =>
      'Aucune observation enregistrée pour le moment.';

  @override
  String get agentPendingWakesDeleteTooltip => 'Supprimer le réveil';

  @override
  String get agentPendingWakesEmptyFiltered =>
      'Aucun réveil ne correspond à tes filtres.';

  @override
  String get agentPendingWakesFilterSectionType => 'Type';

  @override
  String get agentPendingWakesGroupByType => 'Type';

  @override
  String get agentPendingWakesPendingLabel => 'En attente';

  @override
  String agentPendingWakesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réveils',
      one: '$count réveil',
    );
    return '$_temp0';
  }

  @override
  String agentPendingWakesRunningHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En cours ($count)',
      one: 'En cours',
    );
    return '$_temp0';
  }

  @override
  String get agentPendingWakesScheduledLabel => 'Planifié';

  @override
  String get agentPendingWakesSearchPlaceholder => 'Rechercher des réveils…';

  @override
  String get agentPendingWakesSortDueLatest => 'Prévu en dernier';

  @override
  String get agentPendingWakesSortDueSoonest => 'Prévu en premier';

  @override
  String get agentPendingWakesTitle => 'Cycles de réveil';

  @override
  String get agentReportHistoryBadge => 'Rapport';

  @override
  String get agentReportHistoryEmpty => 'Pas encore d\'instantanés de rapport.';

  @override
  String get agentReportHistoryError =>
      'Une erreur est survenue lors du chargement de l\'historique des rapports.';

  @override
  String get agentReportNone => 'Aucun rapport disponible pour l\'instant.';

  @override
  String get agentRitualContinueAction => 'Continuer le 1-on-1';

  @override
  String get agentRitualOpeningHint =>
      'Lecture de ce qui s\'est passé depuis votre dernier échange…';

  @override
  String get agentRitualReviewAction => 'Démarrer le 1-on-1';

  @override
  String get agentRitualReviewNegativeSignals => 'Négatif';

  @override
  String get agentRitualReviewNeutralSignals => 'Neutre';

  @override
  String get agentRitualReviewNoFeedback =>
      'Aucun signal de retour dans cette fenêtre';

  @override
  String get agentRitualReviewNoNegativeSignals =>
      'Aucun signal de retour négatif dans cet onglet';

  @override
  String get agentRitualReviewNoNeutralSignals =>
      'Aucun signal de retour neutre dans cet onglet';

  @override
  String get agentRitualReviewNoPositiveSignals =>
      'Aucun signal de retour positif dans cet onglet';

  @override
  String get agentRitualReviewPositiveSignals => 'Positif';

  @override
  String get agentRitualReviewProposalSection => 'Proposition actuelle';

  @override
  String get agentRitualReviewSessionHistory => '1-on-1 précédents';

  @override
  String get agentRitualReviewTitle => '1-on-1';

  @override
  String get agentRitualSinceLastHeading => 'Depuis notre dernier échange';

  @override
  String get agentRitualStartHeading => 'Démarrer un 1-on-1';

  @override
  String get agentRitualSummaryApprovedChangesHeading =>
      'Modifications validées';

  @override
  String get agentRitualSummaryConversationHeading => 'Conversation';

  @override
  String get agentRitualSummaryRecapHeading => 'Résumé de la session';

  @override
  String get agentRitualSummaryRoleAssistant => 'Agent';

  @override
  String get agentRitualSummaryRoleUser => 'Toi';

  @override
  String get agentRitualSummaryStartHint =>
      'Passe en revue ce qui t\'a dérangé, ce qui a bien marché et ce qui doit changer ensuite.';

  @override
  String get agentRitualSummaryTokensSinceLast =>
      'Jetons depuis le dernier 1-on-1';

  @override
  String get agentRitualSummaryWakeHistory30Days =>
      'Activité des réveils (30 derniers jours)';

  @override
  String get agentRitualSummaryWakesSinceLast =>
      'Réveils depuis le dernier 1-on-1';

  @override
  String get agentRitualTypingSemantics => 'L\'agent rédige une réponse';

  @override
  String agentRitualWakesSinceLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réveils depuis votre dernier 1-on-1',
      one: '1 réveil depuis votre dernier 1-on-1',
    );
    return '$_temp0';
  }

  @override
  String get agentRunningIndicator => 'En cours';

  @override
  String get agentSessionProgressTitle => 'Progression de session';

  @override
  String get agentSettingsSubtitle => 'Modèles, instances et surveillance';

  @override
  String get agentSettingsTitle => 'Agents';

  @override
  String get agentSoulAntiSycophancyLabel => 'Politique anti-flagornerie';

  @override
  String get agentSoulAssignedTemplatesTitle => 'Modèles assignés';

  @override
  String get agentSoulAssignmentLabel => 'Âme';

  @override
  String get agentSoulCoachingStyleLabel => 'Style de coaching';

  @override
  String get agentSoulCreatedSuccess => 'Âme créée';

  @override
  String get agentSoulCreateTitle => 'Créer une âme';

  @override
  String get agentSoulDeleteConfirmBody =>
      'Cela supprimera l\'âme et toutes ses versions.';

  @override
  String get agentSoulDeleteConfirmTitle => 'Supprimer l\'âme';

  @override
  String get agentSoulDetailTitle => 'Détail de l\'âme';

  @override
  String get agentSoulDisplayNameLabel => 'Nom';

  @override
  String get agentSoulEvolutionHistoryTitle =>
      'Historique d\'évolution de l\'âme';

  @override
  String get agentSoulEvolutionNoSessions =>
      'Pas encore de sessions d\'évolution de l\'âme';

  @override
  String get agentSoulFieldAntiSycophancy => 'Anti-flagornerie';

  @override
  String get agentSoulFieldCoachingStyle => 'Style de coaching';

  @override
  String get agentSoulFieldToneBounds => 'Limites de ton';

  @override
  String get agentSoulFieldVoice => 'Voix';

  @override
  String get agentSoulInfoTab => 'Info';

  @override
  String get agentSoulNoneAssigned => 'Aucune âme assignée';

  @override
  String get agentSoulNotFound => 'Âme introuvable';

  @override
  String get agentSoulProposalSubtitle =>
      'Changements de personnalité proposés';

  @override
  String get agentSoulProposalTitle => 'Proposition de personnalité de l\'âme';

  @override
  String get agentSoulReviewStartAction => 'Lancer la revue de personnalité';

  @override
  String get agentSoulReviewStartHint =>
      'Lance une session axée sur la personnalité pour examiner les retours et faire évoluer la voix, le ton, le style de coaching et la franchise.';

  @override
  String agentSoulReviewTemplateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles partagent cette âme',
      one: '1 modèle partage cette âme',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulReviewTitle => 'Âme 1-on-1';

  @override
  String get agentSoulRollbackAction => 'Revenir à cette version';

  @override
  String agentSoulRollbackConfirm(int version) {
    return 'Revenir à la version $version ? Tous les modèles utilisant cette âme seront affectés.';
  }

  @override
  String get agentSoulSelectTitle => 'Sélectionner une âme';

  @override
  String get agentSoulsEmptyFiltered =>
      'Aucune âme ne correspond à tes filtres.';

  @override
  String get agentSoulSettingsTab => 'Paramètres';

  @override
  String agentSoulsResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count âmes',
      one: '$count âme',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulsSearchPlaceholder => 'Rechercher des âmes…';

  @override
  String get agentSoulsTitle => 'Âmes';

  @override
  String get agentSoulToneBoundsLabel => 'Limites de ton';

  @override
  String get agentSoulVersionHistoryTitle => 'Historique des versions';

  @override
  String agentSoulVersionLabel(int version) {
    return 'Version $version';
  }

  @override
  String get agentSoulVersionSaved => 'Nouvelle version d\'âme enregistrée';

  @override
  String get agentSoulVoiceDirectiveLabel => 'Directive vocale';

  @override
  String get agentsPageEmpty =>
      'Pas encore d’agent d’objectif. Crée-en un et il suivra tes progrès discrètement.';

  @override
  String get agentsPageLoadFailed =>
      'Impossible de charger tes agents pour le moment.';

  @override
  String get agentStateConsecutiveFailures => 'Échecs consécutifs';

  @override
  String agentStateErrorLoading(String error) {
    return 'Échec du chargement de l\'état : $error';
  }

  @override
  String get agentStateHeading => 'Informations d\'état';

  @override
  String get agentStateLastWake => 'Dernier réveil';

  @override
  String get agentStateNextWake => 'Prochain réveil';

  @override
  String get agentStateRevision => 'Révision';

  @override
  String get agentStateSleepingUntil => 'En sommeil jusqu\'à';

  @override
  String get agentStateWakeCount => 'Nombre de réveils';

  @override
  String get agentStopWakeStopping => 'Arrêt en cours…';

  @override
  String get agentStopWakeTooltip => 'Arrête l’inférence en cours';

  @override
  String get agentSuggestionTimeEntryUpdateCurrent => 'Actuel';

  @override
  String get agentSuggestionTimeEntryUpdateNoChange => '(inchangé)';

  @override
  String get agentSuggestionTimeEntryUpdateProposed => 'Proposé';

  @override
  String get agentSuggestionTimeEntryUpdateUnavailable =>
      'Entrée d\'origine indisponible';

  @override
  String agentSummaryAddItem(Object title) {
    return 'Ajouter : « $title »';
  }

  @override
  String agentSummaryArchiveItem(Object title) {
    return 'Archiver : « $title »';
  }

  @override
  String agentSummaryAssignLabel(String label) {
    return 'Attribuer l’étiquette « $label »';
  }

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Résumer l’enregistrement du $date dans le contexte de la tâche';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Résumer l’enregistrement du $date dans le contexte de l’événement';
  }

  @override
  String agentSummaryBackfillImageAnalysis(Object date) {
    return 'Lancer l’analyse d’image dans le contexte de la tâche pour l’image du $date';
  }

  @override
  String agentSummaryBackfillImageAnalysisEvent(Object date) {
    return 'Lancer l’analyse d’image dans le contexte de l’événement pour l’image du $date';
  }

  @override
  String agentSummaryBackfillTranscription(Object date) {
    return 'Lancer la reconnaissance vocale dans le contexte de la tâche pour l’enregistrement du $date';
  }

  @override
  String agentSummaryBackfillTranscriptionEvent(Object date) {
    return 'Lancer la reconnaissance vocale dans le contexte de l’événement pour l’enregistrement du $date';
  }

  @override
  String agentSummaryCheckItem(Object title) {
    return 'Cocher : « $title »';
  }

  @override
  String agentSummaryCreateDocument(String title) {
    return 'Créer le document « $title »';
  }

  @override
  String agentSummaryCreateFollowUp(Object title) {
    return 'Créer une tâche de suivi : « $title »';
  }

  @override
  String agentSummaryCreateFollowUpRelated(Object title, Object relation) {
    return 'Créer une tâche de suivi : « $title » — $relation';
  }

  @override
  String agentSummaryCreateProject(Object project) {
    return 'Créer le projet « $project » et y déplacer la tâche';
  }

  @override
  String agentSummaryCreateTask(Object title) {
    return 'Créer une tâche : $title';
  }

  @override
  String agentSummaryDocumentVersion(String title) {
    return 'Nouvelle version de « $title »';
  }

  @override
  String agentSummaryFollowUpTask(Object title) {
    return 'Tâche de suivi : $title';
  }

  @override
  String agentSummaryGoalRevisionCadence(String value) {
    return 'Changer la cadence à $value';
  }

  @override
  String agentSummaryGoalRevisionPeriod(String value) {
    return 'Changer la période à $value';
  }

  @override
  String agentSummaryGoalRevisionScope(String value) {
    return 's\'applique à $value';
  }

  @override
  String agentSummaryGoalRevisionTarget(String value) {
    return 'Changer l\'objectif à $value';
  }

  @override
  String agentSummaryLinkPullRequest(String number, String title) {
    return 'Lier la pull request #$number « $title »';
  }

  @override
  String agentSummaryMigrateItem(Object title) {
    return 'Déplacer vers la tâche de suivi : « $title »';
  }

  @override
  String get agentSummaryRecommendNextSteps =>
      'Recommander les prochaines étapes';

  @override
  String agentSummaryRecommendNextStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recommander $count prochaines étapes',
      one: 'Recommander 1 prochaine étape',
    );
    return '$_temp0';
  }

  @override
  String agentSummaryRestoreItem(Object title) {
    return 'Restaurer : « $title »';
  }

  @override
  String agentSummaryReviseTimeEntryText(Object summary) {
    return 'Réviser le texte de la saisie de temps : « $summary »';
  }

  @override
  String agentSummarySetDueDate(Object date) {
    return 'Définir l’échéance au $date';
  }

  @override
  String agentSummarySetEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Définir l’estimation sur $minutes minutes',
      one: 'Définir l’estimation sur 1 minute',
    );
    return '$_temp0';
  }

  @override
  String agentSummarySetLanguage(Object language) {
    return 'Définir la langue sur « $language »';
  }

  @override
  String agentSummarySetPriority(Object priority) {
    return 'Définir la priorité sur $priority';
  }

  @override
  String agentSummarySetProject(Object project) {
    return 'Déplacer vers le projet « $project »';
  }

  @override
  String agentSummarySetStatus(Object status) {
    return 'Définir le statut sur $status';
  }

  @override
  String agentSummarySetTitle(Object title) {
    return 'Définir le titre sur « $title »';
  }

  @override
  String agentSummarySuggestEventTime(String range) {
    return 'Définir l\'heure de l\'événement : $range';
  }

  @override
  String get agentSummarySuggestFollowUpTask => 'Proposer une tâche de suivi';

  @override
  String get agentSummarySuggestNote => 'Ajouter cette note à l\'événement';

  @override
  String agentSummarySuggestPerson(Object name) {
    return '$name était là';
  }

  @override
  String get agentSummarySuggestPersonUnnamed => 'Quelqu\'un était là';

  @override
  String agentSummaryTimeEntry(Object range, Object summary) {
    return 'Saisie de temps $range : « $summary »';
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
    return 'à partir de $start';
  }

  @override
  String agentSummaryTimeRangeUntil(Object end) {
    return 'jusqu’à $end';
  }

  @override
  String agentSummaryUncheckItem(Object title) {
    return 'Décocher : « $title »';
  }

  @override
  String agentSummaryUpdateItem(Object title) {
    return 'Modifier : « $title »';
  }

  @override
  String agentSummaryUpdateProjectStatus(Object status) {
    return 'Définir le statut du projet sur $status';
  }

  @override
  String get agentSummaryUpdateTimeEntry => 'Mettre à jour la saisie de temps';

  @override
  String agentSummaryUpdateTimeEntryRange(Object range) {
    return 'Mettre à jour la saisie de temps $range';
  }

  @override
  String agentSummaryUpdateTimeEntryRangeText(Object range, Object summary) {
    return 'Mettre à jour la saisie de temps $range : « $summary »';
  }

  @override
  String get agentTabActivity => 'Activité';

  @override
  String get agentTabConversations => 'Conversations';

  @override
  String get agentTabObservations => 'Observations';

  @override
  String get agentTabReports => 'Rapports';

  @override
  String get agentTabStats => 'Statistiques';

  @override
  String get agentTemplateAggregateTokenUsageHeading =>
      'Utilisation totale de jetons';

  @override
  String get agentTemplateAssignedLabel => 'Modèle d\'agent';

  @override
  String get agentTemplateCreatedSuccess => 'Modèle créé';

  @override
  String get agentTemplateCreateTitle => 'Créer un modèle';

  @override
  String get agentTemplateDeleteConfirm =>
      'Supprimer ce modèle ? Cette action est irréversible.';

  @override
  String get agentTemplateDeleteHasInstances =>
      'Impossible de supprimer : des agents actifs utilisent ce modèle.';

  @override
  String get agentTemplateDisplayNameLabel => 'Nom';

  @override
  String get agentTemplateEditTitle => 'Modifier le modèle';

  @override
  String get agentTemplateEvolutionTab => 'Évolution';

  @override
  String get agentTemplateEvolveApprove => 'Approuver et enregistrer';

  @override
  String get agentTemplateEvolveReject => 'Rejeter';

  @override
  String get agentTemplateGeneralDirectiveHint =>
      'Définis la personnalité, les outils, les objectifs et le style d\'interaction de l\'agent...';

  @override
  String get agentTemplateGeneralDirectiveLabel => 'Directive générale';

  @override
  String get agentTemplateInstanceBreakdownHeading => 'Détail par instance';

  @override
  String agentTemplateInstanceLastActive(String date) {
    return 'Dernier réveil : $date';
  }

  @override
  String get agentTemplateInstanceNeverActive => 'Jamais réveillée';

  @override
  String get agentTemplateInstanceOpenTask => 'Ouvrir la tâche';

  @override
  String get agentTemplateInstancesEmpty => 'Aucune instance pour l\'instant.';

  @override
  String get agentTemplateInstancesHeading => 'Instances';

  @override
  String agentTemplateInstanceStarted(String date) {
    return 'Démarrée le $date';
  }

  @override
  String get agentTemplateKindDayAgent => 'Agent de journée';

  @override
  String get agentTemplateKindEventAgent => 'Agent d\'événement';

  @override
  String get agentTemplateKindImprover => 'Améliorateur de modèle';

  @override
  String get agentTemplateKindProjectAgent => 'Agent de projet';

  @override
  String get agentTemplateKindTaskAgent => 'Agent de tâches';

  @override
  String get agentTemplateMetricsTotalWakes => 'Activations totales';

  @override
  String get agentTemplateNoneAssigned => 'Aucun modèle assigné';

  @override
  String get agentTemplateNoTemplates =>
      'Aucun modèle disponible. Crée-en un dans les Paramètres d\'abord.';

  @override
  String get agentTemplateNotFound => 'Modèle introuvable';

  @override
  String get agentTemplateNoVersions => 'Aucune version';

  @override
  String get agentTemplateReportDirectiveHint =>
      'Définis la structure du rapport, les sections requises et les règles de formatage...';

  @override
  String get agentTemplateReportDirectiveLabel => 'Directive de rapport';

  @override
  String get agentTemplateReportsEmpty => 'Pas encore de rapports.';

  @override
  String get agentTemplateReportsTab => 'Rapports';

  @override
  String get agentTemplateRollbackAction => 'Revenir à cette version';

  @override
  String agentTemplateRollbackConfirm(int version) {
    return 'Revenir à la version $version ? L\'agent utilisera cette version lors de son prochain réveil.';
  }

  @override
  String get agentTemplateSaveNewVersion => 'Enregistrer';

  @override
  String get agentTemplateSelectTitle => 'Sélectionner un modèle';

  @override
  String get agentTemplatesEmptyFiltered =>
      'Aucun modèle ne correspond à tes filtres.';

  @override
  String get agentTemplateSettingsTab => 'Paramètres';

  @override
  String get agentTemplatesFilterSectionKind => 'Type';

  @override
  String get agentTemplatesGroupByKind => 'Type';

  @override
  String get agentTemplatesGroupNone => 'Tous';

  @override
  String agentTemplatesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles',
      one: '$count modèle',
    );
    return '$_temp0';
  }

  @override
  String get agentTemplatesSearchPlaceholder => 'Rechercher des modèles…';

  @override
  String get agentTemplateStatsTab => 'Statistiques';

  @override
  String get agentTemplateStatusActive => 'Actif';

  @override
  String get agentTemplateStatusArchived => 'Archivé';

  @override
  String get agentTemplatesTitle => 'Modèles d\'agents';

  @override
  String get agentTemplateSwitchHint =>
      'Pour utiliser un autre modèle, détruis cet agent et crée-en un nouveau.';

  @override
  String get agentTemplateVersionHistoryTitle => 'Historique des versions';

  @override
  String agentTemplateVersionLabel(int version) {
    return 'Version $version';
  }

  @override
  String get agentTemplateVersionSaved => 'Nouvelle version enregistrée';

  @override
  String get agentThreadReportLabel => 'Rapport produit pendant ce cycle';

  @override
  String get agentTokenUsageCachedTokens => 'En cache';

  @override
  String get agentTokenUsageCacheHitRate => 'Succès du cache';

  @override
  String get agentTokenUsageEmpty =>
      'Aucune utilisation de jetons enregistrée.';

  @override
  String agentTokenUsageErrorLoading(String error) {
    return 'Échec du chargement de l\'utilisation des jetons : $error';
  }

  @override
  String get agentTokenUsageHeading => 'Utilisation des jetons';

  @override
  String get agentTokenUsageInputTokens => 'Entrée';

  @override
  String get agentTokenUsageModel => 'Modèle';

  @override
  String get agentTokenUsageOutputTokens => 'Sortie';

  @override
  String get agentTokenUsageThoughtsTokens => 'Pensées';

  @override
  String get agentTokenUsageTotalTokens => 'Total';

  @override
  String get agentTokenUsageWakeCount => 'Réveils';

  @override
  String get agentUpdateIntervalDaily => 'Une fois par jour';

  @override
  String get agentUpdateIntervalDecrease => 'Mettre à jour plus souvent';

  @override
  String get agentUpdateIntervalHelp =>
      'Une modification du projet marque son résumé comme obsolète ; l’un de tes appareils l’actualise au prochain créneau de mise à jour. Mettre à jour l’actualise tout de suite.';

  @override
  String get agentUpdateIntervalHint =>
      'Les résumés obsolètes sont actualisés au plus à cette fréquence';

  @override
  String agentUpdateIntervalHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Toutes les $hours heures',
      one: 'Toutes les heures',
    );
    return '$_temp0';
  }

  @override
  String get agentUpdateIntervalIncrease => 'Mettre à jour moins souvent';

  @override
  String get agentUpdateIntervalLabel => 'Fréquence de mise à jour';

  @override
  String get agentWakeBudgetDecrease => 'Baisser la limite quotidienne';

  @override
  String get agentWakeBudgetExhausted =>
      'Limite atteinte — les mises à jour automatiques reprennent demain';

  @override
  String get agentWakeBudgetHelp =>
      'Les mises à jour automatiques s’arrêtent une fois la limite atteinte. Mettre à jour maintenant fonctionne toujours, jusqu’au double de la limite.';

  @override
  String get agentWakeBudgetIncrease => 'Augmenter la limite quotidienne';

  @override
  String get agentWakeBudgetLabel => 'Limite quotidienne de réveils';

  @override
  String agentWakeBudgetUsage(int used, int max) {
    return '$used sur $max utilisés aujourd’hui';
  }

  @override
  String agentWakeBudgetValue(int count) {
    return '$count par jour';
  }

  @override
  String agentWakeCadenceFollowCategory(String cadence) {
    return 'Catégorie : $cadence';
  }

  @override
  String agentWakeCadenceFollowDefault(String cadence) {
    return 'Par défaut : $cadence';
  }

  @override
  String get agentWakeCadenceHourly => 'Au plus toutes les heures';

  @override
  String get agentWakeCadenceLabel => 'Rythme de mise à jour';

  @override
  String get agentWakeCadenceLive => '2 minutes après un changement';

  @override
  String get agentWakeCadenceRecordingsOnly =>
      'Seulement après les enregistrements';

  @override
  String get aggregationDailyAvg => 'Moyenne quotidienne';

  @override
  String get aggregationDailyMax => 'Maximum quotidien';

  @override
  String get aggregationDailySum => 'Somme quotidienne';

  @override
  String get aggregationHourlySum => 'Somme horaire';

  @override
  String get aggregationNone => 'Valeurs brutes';

  @override
  String get aiAssistantTitle => 'Générer…';

  @override
  String get aiAttributionAgent => 'Agent';

  @override
  String get aiAttributionArtifactOutput => 'Sortie';

  @override
  String get aiAttributionCompletedAt => 'Terminé le';

  @override
  String get aiAttributionCost => 'Coût';

  @override
  String get aiAttributionCostUnknown => 'Coût inconnu';

  @override
  String get aiAttributionCreator => 'Créateur';

  @override
  String get aiAttributionDiagnostics => 'Diagnostic';

  @override
  String get aiAttributionDuration => 'Durée';

  @override
  String get aiAttributionInteractions => 'Interactions';

  @override
  String get aiAttributionLoading => 'Chargement de l’attribution IA…';

  @override
  String get aiAttributionNoInteractionDetails =>
      'Aucun détail d’interaction disponible.';

  @override
  String get aiAttributionNotRecorded => 'Provenance non enregistrée';

  @override
  String get aiAttributionOpenTask => 'Ouvrir la tâche';

  @override
  String get aiAttributionProfile => 'Profil';

  @override
  String get aiAttributionRequestEvidence => 'Preuve de la requête';

  @override
  String get aiAttributionResponseEvidence => 'Preuve de la réponse';

  @override
  String aiAttributionSecondary(String model, String time, int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount appels',
      one: '1 appel',
      zero: 'aucun appel',
    );
    return '$model · $time · $_temp0';
  }

  @override
  String get aiAttributionSkill => 'Compétence';

  @override
  String get aiAttributionSource => 'Source';

  @override
  String get aiAttributionStartedAt => 'Démarré le';

  @override
  String get aiAttributionStatus => 'Statut';

  @override
  String get aiAttributionStatusCancelled => 'Annulé';

  @override
  String get aiAttributionStatusFailed => 'Échec';

  @override
  String get aiAttributionStatusPartial => 'Partiel';

  @override
  String get aiAttributionStatusSucceeded => 'Terminé';

  @override
  String aiAttributionSummary(String actor, String trigger, String status) {
    return '$actor · $trigger · $status';
  }

  @override
  String get aiAttributionTask => 'Tâche';

  @override
  String get aiAttributionTitle => 'Attribution IA';

  @override
  String aiAttributionTokenBreakdown(
    String input,
    String output,
    String cached,
    String reasoning,
  ) {
    return 'Entrée : $input · Sortie : $output · En cache : $cached · Raisonnement : $reasoning';
  }

  @override
  String get aiAttributionTokens => 'Jetons';

  @override
  String get aiAttributionTokenUsageUnknown =>
      'Utilisation des jetons inconnue';

  @override
  String get aiAttributionTrigger => 'Déclencheur';

  @override
  String get aiAttributionTriggerAgent => 'Agent';

  @override
  String get aiAttributionTriggerAutomatic => 'Automatique';

  @override
  String get aiAttributionTriggerImported => 'Importé';

  @override
  String get aiAttributionTriggerManual => 'Manuel';

  @override
  String get aiAttributionTriggerScheduled => 'Planifié';

  @override
  String get aiAttributionTriggerSynced => 'Depuis la synchro';

  @override
  String get aiAttributionUnavailable =>
      'L’attribution IA n’est pas disponible.';

  @override
  String get aiAttributionUnknownCreator => 'Créateur inconnu';

  @override
  String get aiAttributionUnknownModel => 'Modèle inconnu';

  @override
  String get aiAttributionYou => 'Toi';

  @override
  String get aiCapabilityChipImageGeneration => 'Génération d\'images';

  @override
  String get aiCapabilityChipImageRecognition => 'Reconnaissance d\'images';

  @override
  String get aiCapabilityChipThinking => 'Réflexion';

  @override
  String get aiCapabilityChipTranscription => 'Transcription';

  @override
  String get aiCardCompanionOpenFullScreen =>
      'Afficher le compagnon en plein écran';

  @override
  String get aiCardCompanionStageNextOutfit => 'Changer de tenue';

  @override
  String get aiCardCompanionStageTitle => 'Compagnon en plein écran';

  @override
  String aiCardHistoryToggle(int count) {
    return 'Historique · $count';
  }

  @override
  String get aiCardMenuActionDelete => 'Supprimer';

  @override
  String get aiCardMenuActionDuplicate => 'Dupliquer';

  @override
  String get aiCardMenuActionEdit => 'Modifier';

  @override
  String get aiCardMenuActionReset => 'Rétablir par défaut';

  @override
  String get aiCardMenuTooltip => 'Plus d\'actions';

  @override
  String get aiCardProposalConfirmed => 'Confirmée';

  @override
  String get aiCardProposalDismissed => 'Rejetée';

  @override
  String get aiCardProposalKindAdd => 'Ajouter';

  @override
  String get aiCardProposalKindDue => 'Échéance';

  @override
  String get aiCardProposalKindEstimate => 'Estimation';

  @override
  String get aiCardProposalKindLabel => 'Étiquette';

  @override
  String get aiCardProposalKindMedia => 'Média';

  @override
  String get aiCardProposalKindNote => 'Note';

  @override
  String get aiCardProposalKindPriority => 'Priorité';

  @override
  String get aiCardProposalKindRemove => 'Retirer';

  @override
  String get aiCardProposalKindStatus => 'Statut';

  @override
  String get aiCardProposalKindUpdate => 'Mettre à jour';

  @override
  String get aiCardReadMore => 'plus';

  @override
  String get aiCardShowLess => 'moins';

  @override
  String get aiCardStatusChangesHint =>
      'Confirme-les un par un. Une tâche terminée disparaît de tes listes de tâches ouvertes.';

  @override
  String get aiCardStatusChangesTitle => 'Changements de statut';

  @override
  String get aiCardTitle => 'Résumé IA';

  @override
  String get aiCardUnmetRequestNoReason =>
      'Mes observations expliquent ce qui n\'a pas marché.';

  @override
  String get aiCardUnmetRequestShowObservations => 'Voir les observations';

  @override
  String get aiCardUnmetRequestTitle =>
      'Je n\'ai pas pu faire ce que tu m\'as demandé';

  @override
  String get aiConfigFailedToLoadModelsGeneric =>
      'Échec du chargement des modèles. Réessaie s\'il te plaît.';

  @override
  String get aiConfigNoModelsAvailable =>
      'Aucun modèle d\'IA n\'est encore configuré. Ajoute-en un dans les paramètres.';

  @override
  String get aiConfigNoSuitableModelsAvailable =>
      'Aucun modèle ne répond aux exigences de ce prompt. Configure des modèles avec les capacités requises.';

  @override
  String get aiConfigSelectProviderModalTitle =>
      'Sélectionner un fournisseur d\'inférence';

  @override
  String get aiConfigSelectProviderTypeModalTitle =>
      'Sélectionner le type de fournisseur';

  @override
  String get aiConfigUseReasoningFieldLabel => 'Utiliser le raisonnement';

  @override
  String aiConsumptionAttributionReference(String id) {
    return 'Attribution $id';
  }

  @override
  String aiConsumptionCallsLine(int count, int measured) {
    return 'Appels IA : $count · impact mesuré pour $measured';
  }

  @override
  String aiConsumptionCostLine(String cost) {
    return 'Coût : $cost';
  }

  @override
  String get aiConsumptionDurationLessThanMinute => 'Moins de 1 min';

  @override
  String aiConsumptionDurationLine(String duration) {
    return 'Temps de calcul : $duration';
  }

  @override
  String aiConsumptionImpactLine(String energy, String carbon, String water) {
    return 'Impact : $energy · $carbon CO₂e · $water d\'eau';
  }

  @override
  String aiConsumptionLedgerCap(int limit) {
    return 'Affiche les $limit appels les plus récents de cette période';
  }

  @override
  String get aiConsumptionLedgerTitle => 'Appels récents';

  @override
  String get aiConsumptionMetricsNotReported => 'Non renseigné';

  @override
  String aiConsumptionTokensLabel(String tokens) {
    return '$tokens jetons';
  }

  @override
  String aiConsumptionTokensLine(String input, String output) {
    return 'Jetons : $input entrée · $output sortie';
  }

  @override
  String get aiConsumptionTypeAgentTurn => 'Tour d\'agent';

  @override
  String get aiConsumptionTypeAudioSummary => 'Résumé';

  @override
  String get aiConsumptionTypeAudioTranscription => 'Transcription';

  @override
  String get aiConsumptionTypeEmbeddingIndexing => 'Indexation des embeddings';

  @override
  String get aiConsumptionTypeImageAnalysis => 'Analyse d\'image';

  @override
  String get aiConsumptionTypeImageGeneration => 'Génération d\'image';

  @override
  String get aiConsumptionTypePromptGeneration => 'Génération de prompt';

  @override
  String get aiConsumptionTypeTextGeneration => 'Génération de texte';

  @override
  String aiConsumptionWorkGroup(int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount appels',
      one: '1 appel',
    );
    return 'Groupe de travail IA · $_temp0';
  }

  @override
  String aiDeleteToastCascadeDescription(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles aussi supprimés : $names',
      one: '1 modèle aussi supprimé : $names',
    );
    return '$_temp0';
  }

  @override
  String aiDeleteToastErrorTitle(String name) {
    return 'Impossible de supprimer $name';
  }

  @override
  String get aiDeleteToastModelTitle => 'Modèle supprimé';

  @override
  String get aiDeleteToastProfileTitle => 'Profil supprimé';

  @override
  String get aiDeleteToastPromptTitle => 'Prompt supprimé';

  @override
  String get aiDeleteToastProviderTitle => 'Fournisseur supprimé';

  @override
  String get aiDeleteToastSkillTitle => 'Compétence supprimée';

  @override
  String get aiDeleteToastUndoAction => 'Annuler';

  @override
  String get aiFormCancel => 'Annuler';

  @override
  String get aiFormFixErrors => 'Corrige les erreurs avant d\'enregistrer';

  @override
  String get aiFormNoChanges => 'Aucune modification non enregistrée';

  @override
  String get aiImageAnalysisPickerDefaultBadge => 'Par défaut';

  @override
  String get aiImageAnalysisPickerTitle =>
      'Choisis un modèle d\'analyse d\'image';

  @override
  String get aiImageGenerationPickerTitle =>
      'Choisis un modèle de génération d\'images';

  @override
  String get aiImpactBreakdownBoth => 'Les deux';

  @override
  String get aiImpactBreakdownCategory => 'Par catégorie';

  @override
  String get aiImpactBreakdownModel => 'Par modèle';

  @override
  String get aiImpactCategoryTitle => 'Répartition par catégorie';

  @override
  String get aiImpactChartHint =>
      'Touche une barre pour les appels · une série pour l’isoler';

  @override
  String get aiImpactChartShareCaption => 'Composition au fil du temps';

  @override
  String get aiImpactChartShareSegment => 'Part';

  @override
  String aiImpactChartTitle(String metric) {
    return '$metric par catégorie';
  }

  @override
  String aiImpactChartTitleModel(String metric) {
    return '$metric par modèle';
  }

  @override
  String get aiImpactCoverageNote =>
      'L’énergie, le CO₂e et le coût sont mesurés uniquement pour les modèles cloud.';

  @override
  String get aiImpactEmptyBody =>
      'Les appels IA de tes tâches et agents apparaîtront ici.';

  @override
  String get aiImpactEmptyTitle =>
      'Aucune utilisation de l\'IA sur cette période';

  @override
  String get aiImpactKpiCarbon => 'CO₂E';

  @override
  String get aiImpactKpiCost => 'COÛT';

  @override
  String aiImpactKpiDeltaBaseline(String period) {
    return 'vs $period';
  }

  @override
  String get aiImpactKpiEnergy => 'ÉNERGIE';

  @override
  String get aiImpactKpiRequests => 'REQUÊTES';

  @override
  String get aiImpactKpiTokens => 'JETONS';

  @override
  String get aiImpactLedgerClearFilter => 'Tout afficher';

  @override
  String get aiImpactLoadError =>
      'Impossible de charger les données d\'impact IA';

  @override
  String get aiImpactLocationColumn => 'LIEU';

  @override
  String get aiImpactLocationTitle => 'Impact par lieu';

  @override
  String get aiImpactLocationUnknown => 'Inconnu';

  @override
  String get aiImpactMetricCarbon => 'CO₂e';

  @override
  String get aiImpactMetricCost => 'Coût';

  @override
  String get aiImpactMetricEnergy => 'Énergie';

  @override
  String get aiImpactMetricRequests => 'Requêtes';

  @override
  String get aiImpactMetricTokens => 'Jetons';

  @override
  String aiImpactModelCallsLabel(String count) {
    return '$count appels';
  }

  @override
  String get aiImpactModelColumn => 'MODÈLE';

  @override
  String get aiImpactModelCostHeavy => 'coût élevé';

  @override
  String get aiImpactModelCoverageNote =>
      'Les modèles locaux sont exclus de ce graphique.';

  @override
  String get aiImpactModelOther => 'Autres modèles';

  @override
  String aiImpactModelRatePerMillion(String cost) {
    return '$cost/1M jet.';
  }

  @override
  String get aiImpactModelTitle => 'Répartition par modèle';

  @override
  String get aiImpactModelUnknown => 'Modèle inconnu';

  @override
  String get aiImpactRenewableColumn => 'RENOUVELABLE';

  @override
  String get aiImpactTitle => 'Impact IA';

  @override
  String get aiInferenceErrorAuthenticationTitle =>
      'Échec de l\'authentification';

  @override
  String get aiInferenceErrorConnectionFailedTitle => 'Échec de la connexion';

  @override
  String get aiInferenceErrorInvalidRequestTitle => 'Requête invalide';

  @override
  String get aiInferenceErrorOutOfCreditSuggestion =>
      'Recharge le crédit de ton compte chez ce fournisseur, ou choisis dans les Paramètres un modèle d\'un autre fournisseur.';

  @override
  String get aiInferenceErrorOutOfCreditTitle => 'Crédit épuisé';

  @override
  String get aiInferenceErrorRateLimitTitle => 'Limite de requêtes dépassée';

  @override
  String get aiInferenceErrorRetryButton => 'Réessayer';

  @override
  String get aiInferenceErrorServerTitle => 'Erreur serveur';

  @override
  String get aiInferenceErrorSuggestionsTitle => 'Suggestions :';

  @override
  String get aiInferenceErrorTimeoutTitle => 'Délai d\'attente dépassé';

  @override
  String get aiInferenceErrorUnknownTitle => 'Erreur';

  @override
  String get aiInternalsTitle => 'Détails de l\'agent';

  @override
  String get aiModelCardDeleteTooltip => 'Supprimer le modèle';

  @override
  String get aiModelPickerByProviderLabel => 'Choisis un fournisseur';

  @override
  String get aiModelPickerCurrentDefaultLabel => 'Modèle par défaut actuel';

  @override
  String aiModelPickerProviderModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles',
      one: '1 modèle',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchBannerCta => 'Voir les modèles';

  @override
  String aiModelWatchBannerHeadline(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$provider a $count nouveaux modèles',
      one: '$provider a un nouveau modèle',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerMoreModels(int count, String models) {
    return '$models et $count de plus';
  }

  @override
  String aiModelWatchBannerSemanticLabel(String providerName) {
    return 'Bannière des nouveaux modèles de $providerName';
  }

  @override
  String get aiModelWatchMarkSeenButton => 'Marquer comme vus';

  @override
  String get aiModelWatchNewBadge => 'Nouveau';

  @override
  String aiModelWatchNewModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux modèles',
      one: '1 nouveau modèle',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchToggleSubtitle =>
      'Lotti consulte la liste des modèles de ce fournisseur toutes les quelques heures et te prévient quand un modèle apparaît qui n\'y était pas avant.';

  @override
  String get aiModelWatchToggleTitle => 'Me prévenir des nouveaux modèles';

  @override
  String get aiOllamaInstallButton => 'Installer';

  @override
  String get aiOllamaInstallCommandHint =>
      'Pour l’installer, exécute cette commande dans ton terminal :';

  @override
  String get aiOllamaInstallDiskFull =>
      'Le disque est plein. Libère de l’espace et réessaie.';

  @override
  String aiOllamaInstallFailed(String error) {
    return 'Échec de l’installation : $error';
  }

  @override
  String get aiOllamaInstallGeneric =>
      'Un problème est survenu. Vérifie ton installation d’Ollama et réessaie.';

  @override
  String get aiOllamaInstalling => 'Installation du modèle…';

  @override
  String get aiOllamaInstallModelNotFound =>
      'Le modèle est introuvable dans la bibliothèque Ollama.';

  @override
  String get aiOllamaInstallQuestion => 'L’installer maintenant depuis Lotti ?';

  @override
  String get aiOllamaInstallServerUnreachable =>
      'Le serveur Ollama est injoignable. Est-il démarré ?';

  @override
  String aiOllamaInstallStartFailed(int status) {
    return 'Ollama n’a pas pu lancer le téléchargement (HTTP $status).';
  }

  @override
  String get aiOllamaInstallTimedOut =>
      'Le téléchargement a pris trop de temps. Vérifie ta connexion et réessaie.';

  @override
  String aiOllamaModelInstalledSuccessfully(String modelName) {
    return 'Modèle « $modelName » installé avec succès !';
  }

  @override
  String aiOllamaModelNotInstalledMessage(String model) {
    return 'Le modèle « $model » n’est pas installé.';
  }

  @override
  String get aiOllamaModelNotInstalledTitle => 'Modèle non installé';

  @override
  String get aiOllamaProviderMissing =>
      'Aucun fournisseur Ollama n’est configuré. Ajoutes-en un dans les réglages.';

  @override
  String get aiPickProviderBadgeDesktopOnly => 'BUREAU UNIQUEMENT';

  @override
  String get aiPickProviderBadgeNew => 'NOUVEAU';

  @override
  String get aiPickProviderBadgeRecommended => 'RECOMMANDÉ';

  @override
  String get aiPickProviderContinueButton => 'Continuer';

  @override
  String get aiPickProviderDontShowAgainButton => 'Ne plus afficher';

  @override
  String get aiPickProviderFooterHint =>
      'Tu peux ajouter d\'autres fournisseurs plus tard dans Paramètres → IA. Ta clé API est stockée localement.';

  @override
  String get aiPickProviderModalTitle => 'Configure les fonctionnalités IA';

  @override
  String get aiPickProviderSubtitle =>
      'Choisis un fournisseur pour commencer. Lotti configurera automatiquement les modèles et un profil de départ.';

  @override
  String get aiProfileCardInUseBadge => 'Utilisé';

  @override
  String get aiProfileModelPickerSearchHint => 'Rechercher des modèles…';

  @override
  String get aiProfileSlotModelMissing => 'manquant';

  @override
  String get aiProviderAlibabaName => 'Alibaba Cloud (Qwen)';

  @override
  String get aiProviderAnthropicName => 'Anthropic Claude';

  @override
  String get aiProviderCardDraftBadge => 'BROUILLON';

  @override
  String get aiProviderCardFixButton => 'Corriger';

  @override
  String aiProviderCardModelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles',
      one: '1 modèle',
    );
    return '$_temp0';
  }

  @override
  String aiProviderCardModelCountWithLastUsed(int count, String lastUsed) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles · utilisés pour la dernière fois $lastUsed',
      one: '1 modèle · utilisé pour la dernière fois $lastUsed',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardOllamaHint =>
      'Vérifie qu\'Ollama est en cours d\'exécution';

  @override
  String aiProviderCardStatusConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Connecté · $count modèles',
      one: 'Connecté · 1 modèle',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardStatusConnectedShort => 'Connecté';

  @override
  String get aiProviderCardStatusInvalidKey => 'Clé invalide';

  @override
  String get aiProviderCardStatusOffline =>
      'Hors ligne · Vérifie qu\'Ollama est en cours d\'exécution';

  @override
  String get aiProviderCardStatusOfflineShort => 'Hors ligne';

  @override
  String get aiProviderConnectBackToProviders => 'Retour aux fournisseurs';

  @override
  String get aiProviderConnectBreadcrumbAdd => 'Ajouter un fournisseur';

  @override
  String get aiProviderConnectFieldBaseUrlHint =>
      'Laisse vide pour utiliser le point de terminaison officiel';

  @override
  String get aiProviderConnectFieldBaseUrlLabelOptional =>
      'URL de base (optionnel)';

  @override
  String get aiProviderConnectFieldBaseUrlPlaceholder =>
      'https://api.example.com';

  @override
  String get aiProviderConnectFieldDisplayNameHint =>
      'Affiché dans ta liste de fournisseurs';

  @override
  String get aiProviderConnectionCheckingLabel =>
      'Vérification de la clé, liste des modèles disponibles…';

  @override
  String aiProviderConnectionFailedBadResponseDetail(String type) {
    return 'Forme de réponse inattendue : $type';
  }

  @override
  String aiProviderConnectionFailedHttpDetail(int status, String message) {
    return 'HTTP $status · $message';
  }

  @override
  String get aiProviderConnectionFailedInvalidBaseUrlDetail =>
      'L\'URL de base doit inclure un schéma http(s) et un hôte (par ex. https://api.example.com)';

  @override
  String aiProviderConnectionFailedNetworkDetail(String message) {
    return '$message';
  }

  @override
  String get aiProviderConnectionFailedTimeoutDetail => 'La requête a expiré';

  @override
  String aiProviderConnectionFailedTitle(String providerName) {
    return 'Impossible de joindre $providerName. Vérifie la clé ou ton réseau.';
  }

  @override
  String get aiProviderConnectionRetestButton => 'Retester';

  @override
  String get aiProviderConnectionRetryButton => 'Réessayer';

  @override
  String aiProviderConnectionVerifiedSubtitle(int count, int ms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles disponibles sur ton compte · réponse en $ms ms',
      one: '1 modèle disponible sur ton compte · réponse en $ms ms',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderConnectionVerifiedTitle => 'Connexion vérifiée';

  @override
  String aiProviderConnectKeyHelperLink(String url) {
    return 'Obtiens une clé sur $url';
  }

  @override
  String get aiProviderConnectKeyHiddenLabel => 'Masquée';

  @override
  String get aiProviderConnectKeyPrivacyHint =>
      'Ta clé API ne quitte jamais ton appareil.';

  @override
  String aiProviderConnectPageTitle(String providerName) {
    return 'Connecter $providerName';
  }

  @override
  String get aiProviderConnectSaveAndContinue => 'Enregistrer et continuer';

  @override
  String get aiProviderConnectSaveAsDraft => 'Enregistrer comme brouillon';

  @override
  String get aiProviderConnectSavedAsDraftToast => 'Enregistré comme brouillon';

  @override
  String get aiProviderConnectStepChoose => 'Choisir le fournisseur';

  @override
  String get aiProviderConnectStepConnect => 'Connecter';

  @override
  String get aiProviderConnectStepReview => 'Vérifier';

  @override
  String get aiProviderDetailAddModelButton => 'Ajouter un modèle';

  @override
  String get aiProviderDetailApiKeyLabel => 'Clé API';

  @override
  String get aiProviderDetailBackTooltip => 'Retour';

  @override
  String get aiProviderDetailBaseUrlLabel => 'URL de base';

  @override
  String get aiProviderDetailConnectionTitle => 'Connexion';

  @override
  String get aiProviderDetailDangerZoneTitle => 'Zone dangereuse';

  @override
  String get aiProviderDetailDisplayNameLabel => 'Nom d\'affichage';

  @override
  String get aiProviderDetailEditButton => 'Modifier';

  @override
  String get aiProviderDetailEditTooltip => 'Modifier le fournisseur';

  @override
  String get aiProviderDetailLoadError =>
      'Impossible de charger ce fournisseur. Réessaye depuis la liste des réglages IA.';

  @override
  String get aiProviderDetailMissingMessage =>
      'Ce fournisseur n\'est plus disponible.';

  @override
  String aiProviderDetailModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modèles · $count',
      one: 'Modèles · 1',
      zero: 'Modèles',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderDetailNoModelsMessage =>
      'Aucun modèle pour l\'instant. Ajoute-en un pour utiliser ce fournisseur.';

  @override
  String get aiProviderDetailPageTitle => 'Détails du fournisseur';

  @override
  String get aiProviderDetailProfilesUsingTitle =>
      'Profils utilisant ce fournisseur';

  @override
  String get aiProviderDetailRemoveButton => 'Supprimer le fournisseur';

  @override
  String get aiProviderDetailRemoveDescription =>
      'Supprime le fournisseur et tous les modèles qui en dépendent. Action irréversible.';

  @override
  String get aiProviderDetailRemoveTitle => 'Supprimer ce fournisseur';

  @override
  String get aiProviderDetailValueUnset => 'Non défini';

  @override
  String get aiProviderElevenLabsName => 'ElevenLabs';

  @override
  String get aiProviderGeminiName => 'Google Gemini';

  @override
  String get aiProviderGenericOpenAiName => 'Compatible OpenAI';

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
  String get aiProviderSherpaName => 'sherpa-onnx (sur cet appareil)';

  @override
  String get aiProviderTaglineAlibaba =>
      'Modèles Qwen · multimodal · contexte long';

  @override
  String get aiProviderTaglineAnthropic => 'Famille Claude · contexte long';

  @override
  String get aiProviderTaglineElevenLabs =>
      'Des voix naturelles pour la lecture à voix haute';

  @override
  String get aiProviderTaglineGemini => 'Multimodal · transcription audio';

  @override
  String get aiProviderTaglineMelious =>
      'Hébergé dans l’UE · catalogue dynamique · routage éco';

  @override
  String get aiProviderTaglineOllama =>
      'S\'exécute en local · aucun appel cloud';

  @override
  String get aiProviderTaglineOmlx =>
      'Inférence MLX locale · compatible OpenAI';

  @override
  String get aiProviderTaglineOpenAi => 'Famille GPT · vision + raisonnement';

  @override
  String get aiProviderTinyAsrName => 'TinyASR (sur cet appareil)';

  @override
  String get aiProviderUnknownName => 'Fournisseur d\'IA';

  @override
  String get aiProviderVoxtralName => 'Voxtral (local)';

  @override
  String get aiProviderWhisperName => 'Whisper (local)';

  @override
  String get aiResponseDeleteCancel => 'Annuler';

  @override
  String get aiResponseDeleteConfirm => 'Supprimer';

  @override
  String get aiResponseDeleteError =>
      'Échec de la suppression de la réponse IA. Réessaie, s\'il te plaît.';

  @override
  String get aiResponseDeleteTitle => 'Supprimer la réponse IA';

  @override
  String get aiResponseDeleteWarning =>
      'Es-tu sûr de vouloir supprimer cette réponse IA ? Cette action est irréversible.';

  @override
  String get aiResponseShowLess => 'Voir moins';

  @override
  String get aiResponseShowMore => 'Voir plus';

  @override
  String get aiRunningActivityOpenProgress =>
      'Afficher la progression de l\'IA';

  @override
  String get aiRunningAnalyzingImage => 'Analyse de l\'image';

  @override
  String get aiRunningGeneratingImage => 'Génération de l\'image';

  @override
  String get aiRunningSummarizingRecording => 'Résumé de l\'enregistrement';

  @override
  String get aiRunningTranscribingAudio => 'Transcription de l\'audio';

  @override
  String get aiRunningWorking => 'L\'IA travaille';

  @override
  String get aiRunningWritingPrompt => 'Rédaction d\'un prompt';

  @override
  String get aiSettingsAddedLabel => 'Ajouté';

  @override
  String get aiSettingsAddModelButton => 'Ajouter un modèle';

  @override
  String get aiSettingsAddModelErrorDescription =>
      'Une erreur s\'est produite lors de l\'ajout du modèle. Réessaie.';

  @override
  String get aiSettingsAddModelErrorTitle => 'Impossible d\'ajouter le modèle';

  @override
  String get aiSettingsAddModelTooltip => 'Ajouter ce modèle à ton fournisseur';

  @override
  String get aiSettingsAddProfileButton => 'Ajouter un profil';

  @override
  String get aiSettingsAddProviderButton => 'Ajouter un fournisseur';

  @override
  String get aiSettingsAddSkillButton => 'Ajouter une compétence d\'écriture';

  @override
  String get aiSettingsAgentWakeConcurrencyDescription =>
      'Choisis combien d’agents différents peuvent lancer une inférence en même temps. Une valeur élevée accélère les réponses, mais utilise plus de capacité chez le fournisseur et sur ton appareil.';

  @override
  String get aiSettingsAgentWakeConcurrencyLabel =>
      'Réveils d’agents simultanés';

  @override
  String get aiSettingsClearAllFiltersTooltip => 'Effacer tous les filtres';

  @override
  String get aiSettingsClearFiltersButton => 'Effacer';

  @override
  String get aiSettingsCounterModels => 'Modèles';

  @override
  String get aiSettingsCounterProfiles => 'Profils';

  @override
  String get aiSettingsCounterProviders => 'Fournisseurs';

  @override
  String get aiSettingsDefaultProfileDescription =>
      'Profil de secours pour les agents sans modèle configuré sur cet appareil.';

  @override
  String get aiSettingsDefaultWakeCadenceDescription =>
      'À quelle fréquence les assistants de tâches se mettent à jour d’eux-mêmes quand ni la tâche ni sa catégorie ne le précisent. « Au plus toutes les heures » se met quand même à jour tout de suite après un enregistrement, un minuteur arrêté ou une tâche marquée terminée, et dans la minute qui suit une image.';

  @override
  String get aiSettingsEmptyDescription =>
      'Ajoute-en un pour activer la transcription, la reconnaissance d\'images, la génération d\'images et la recherche sémantique.';

  @override
  String get aiSettingsEmptyTitle => 'Aucun fournisseur pour le moment';

  @override
  String aiSettingsFilterByCapabilityTooltip(String capability) {
    return 'Filtrer par capacité $capability';
  }

  @override
  String aiSettingsFilterByProviderTooltip(String provider) {
    return 'Filtrer par $provider';
  }

  @override
  String get aiSettingsFilterByReasoningTooltip =>
      'Filtrer par capacité de raisonnement';

  @override
  String get aiSettingsFtueBannerDescription =>
      'Cela prend environ une minute. Lotti configure des modèles et un profil de départ pour toi.';

  @override
  String get aiSettingsFtueBannerStartButton => 'Commencer la configuration';

  @override
  String get aiSettingsFtueBannerTitle =>
      'Ajoute ton premier fournisseur d\'IA';

  @override
  String get aiSettingsModalityAudio => 'Audio';

  @override
  String get aiSettingsModalityText => 'Texte';

  @override
  String get aiSettingsModalityVision => 'Vision';

  @override
  String get aiSettingsNoDefaultProfile => 'Aucun profil par défaut';

  @override
  String get aiSettingsNoModelsConfigured => 'Aucun modèle d\'IA configuré';

  @override
  String get aiSettingsNoProvidersConfigured =>
      'Aucun fournisseur d\'IA configuré';

  @override
  String get aiSettingsPageLead =>
      'Configure les fournisseurs d\'IA, les modèles que Lotti peut appeler et les profils d\'inférence qui décident quel modèle gère chaque tâche.';

  @override
  String get aiSettingsPageTitle => 'Paramètres IA';

  @override
  String get aiSettingsReasoningLabel => 'Raisonnement';

  @override
  String get aiSettingsRemoveModelTooltip =>
      'Retirer ce modèle de ton fournisseur';

  @override
  String get aiSettingsSearchHint => 'Rechercher dans les réglages IA';

  @override
  String get aiSettingsSearchHintShort => 'Rechercher';

  @override
  String get aiSettingsTabModels => 'Modèles';

  @override
  String get aiSettingsTabProfiles => 'Profils';

  @override
  String get aiSettingsTabProviders => 'Fournisseurs';

  @override
  String get aiSettingsTabSkills => 'Compétences d\'écriture';

  @override
  String get aiSetupPreviewAcceptButton => 'Accepter et terminer';

  @override
  String get aiSetupPreviewAlreadyAddedSectionLabel => 'Déjà ajoutés';

  @override
  String aiSetupPreviewCategoryFooter(String categoryName) {
    return 'Configure la catégorie de test $categoryName pour l\'essayer.';
  }

  @override
  String aiSetupPreviewConnectedHeader(String providerName) {
    return '$providerName connecté';
  }

  @override
  String get aiSetupPreviewCustomizeButton => 'Personnaliser';

  @override
  String get aiSetupPreviewLead =>
      'Vérifie ce que Lotti va ajouter. Décoche ce que tu ne veux pas ; tu pourras toujours le configurer manuellement plus tard.';

  @override
  String get aiSetupPreviewLiveBadge => 'En direct';

  @override
  String aiSetupPreviewModalTitle(String providerName) {
    return 'Configuration $providerName';
  }

  @override
  String get aiSetupPreviewModelsSectionLabel => 'Modèles';

  @override
  String get aiSetupPreviewProfileSectionLabel => 'Profil d\'inférence';

  @override
  String get aiSetupPreviewProfileSetActiveBadge => 'Activer';

  @override
  String aiSetupResultBulletCategoryCreated(String categoryName) {
    return 'Catégorie de test $categoryName configurée pour l\'essayer';
  }

  @override
  String aiSetupResultBulletCategoryReused(String categoryName) {
    return 'Catégorie de test existante $categoryName réutilisée';
  }

  @override
  String aiSetupResultBulletModels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modèles configurés',
      one: '1 modèle configuré',
    );
    return '$_temp0';
  }

  @override
  String aiSetupResultBulletProfile(String profileName) {
    return 'Profil d\'inférence $profileName créé';
  }

  @override
  String aiSetupResultErrorsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problèmes',
      one: '1 problème',
    );
    return '$_temp0 lors de la configuration';
  }

  @override
  String aiSetupResultHeader(String providerName) {
    return '$providerName est connecté';
  }

  @override
  String aiSetupResultKnownModelsMissing(String providerName) {
    return 'Impossible de trouver les configurations de modèle requises pour $providerName';
  }

  @override
  String get aiSetupResultLead =>
      'Tout est configuré pour toi. Les fonctionnalités IA sont prêtes dans ton journal.';

  @override
  String aiSetupResultModalTitle(String providerName) {
    return '$providerName prêt';
  }

  @override
  String get aiSetupResultStartUsingButton => 'Commencer à utiliser l\'IA';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Crée des modèles, prompts et une catégorie de test optimisés';

  @override
  String aiSetupWizardDescription(String providerName) {
    return 'Configurer ou mettre à jour les modèles, prompts et la catégorie de test pour $providerName';
  }

  @override
  String get aiSetupWizardRunButton => 'Lancer la configuration';

  @override
  String get aiSetupWizardRunLabel => 'Lancer l\'assistant de configuration';

  @override
  String get aiSetupWizardRunningButton => 'En cours...';

  @override
  String get aiSetupWizardSafeToRunMultiple =>
      'Peut être exécuté plusieurs fois - les éléments existants seront conservés';

  @override
  String get aiSetupWizardTitle => 'Assistant de configuration IA';

  @override
  String get aiSkillNoProfileConfigured =>
      'Aucun profil IA n\'est configuré pour cette entrée, donc rien n\'a pu s\'exécuter.';

  @override
  String get aiSummaryLoadFailed =>
      'Impossible de charger l\'agent de cette tâche';

  @override
  String get aiSummaryPlayTooltip => 'Lire le résumé';

  @override
  String get aiSummaryPreparingTooltip => 'Préparation de l\'audio';

  @override
  String get aiSummaryRetry => 'Réessayer';

  @override
  String get aiSummarySpeakTooltip => 'Lire le résumé localement à voix haute';

  @override
  String get aiSummaryStopTooltip => 'Arrêter';

  @override
  String get aiSummaryThinkingLabel => 'Réflexion…';

  @override
  String get aiSummaryTtsUnavailable =>
      'La synthèse vocale n\'est pas disponible';

  @override
  String get aiTaskSummaryTitle => 'Résumé de la tâche IA';

  @override
  String get aiTranscriptionNoModelConfigured =>
      'Aucun modèle de reconnaissance vocale n\'est encore configuré, donc cet enregistrement n\'a pas pu être transcrit. Ajoutes-en un dans les réglages IA, puis touche Réessayer.';

  @override
  String get aiTranscriptionPickerDefaultBadge => 'Par défaut';

  @override
  String get aiTranscriptionPickerTitle => 'Choisis un modèle de transcription';

  @override
  String get apiKeyAddPageTitle => 'Ajouter un fournisseur';

  @override
  String get apiKeyAuthenticationDescription =>
      'Sécurise ta connexion à l\'API';

  @override
  String get apiKeyAuthenticationTitle => 'Authentification';

  @override
  String get apiKeyAvailableModelsDescription =>
      'Ajoute rapidement des modèles préconfigurés pour ce fournisseur';

  @override
  String get apiKeyAvailableModelsTitle => 'Modèles disponibles';

  @override
  String get apiKeyBaseUrlLabel => 'URL de base';

  @override
  String get apiKeyDisplayNameHint => 'Saisis un nom convivial';

  @override
  String get apiKeyDisplayNameLabel => 'Nom d\'affichage';

  @override
  String get apiKeyDynamicModelsDescription =>
      'Parcours le catalogue de modèles en direct de ce fournisseur et ajoute n\'importe quel modèle';

  @override
  String get apiKeyEditGoBackButton => 'Retour';

  @override
  String get apiKeyEditLoadError =>
      'Échec du chargement de la configuration de la clé API';

  @override
  String get apiKeyEditLoadErrorRetry => 'Réessaie ou contacte le support';

  @override
  String get apiKeyEditPageTitle => 'Modifier le fournisseur';

  @override
  String get apiKeyHideTooltip => 'Masquer la clé API';

  @override
  String get apiKeyInputHint => 'Saisis ta clé API';

  @override
  String get apiKeyInputLabel => 'Clé API';

  @override
  String apiKeyKnownModelInputLabel(String modalities) {
    return 'Entrée : $modalities';
  }

  @override
  String apiKeyKnownModelOutputLabel(String modalities) {
    return 'Sortie : $modalities';
  }

  @override
  String get apiKeyProviderConfigDescription =>
      'Configure les paramètres de ton fournisseur d\'inférence IA';

  @override
  String get apiKeyProviderConfigTitle => 'Configuration du fournisseur';

  @override
  String get apiKeyProviderTypeHint => 'Sélectionne un type de fournisseur';

  @override
  String get apiKeyProviderTypeLabel => 'Type de fournisseur';

  @override
  String get apiKeyShowTooltip => 'Afficher la clé API';

  @override
  String get appClosingMessage =>
      'Enregistrement en cours. Patiente un instant.';

  @override
  String get appClosingTitle => 'Fermeture de Lotti…';

  @override
  String get audioPlayerPause => 'Mettre l’audio en pause';

  @override
  String get audioPlayerPlay => 'Lire l’audio';

  @override
  String audioPlayerPosition(String current, String total) {
    return '$current sur $total';
  }

  @override
  String get audioPlayerSeekHint =>
      'Balaye vers le haut ou le bas pour avancer ou reculer ; touche ou fais glisser pour parcourir.';

  @override
  String audioPlayerSpeed(String speed) {
    return 'Vitesse de lecture : $speed';
  }

  @override
  String get audioPlayerTimeline => 'Progression audio';

  @override
  String get audioPlayerWaveform => 'Forme d’onde audio';

  @override
  String get audioRecordingDiscardDialogBody =>
      'Cet enregistrement sera supprimé. Aucune entrée audio, transcription ni résumé de tâche ne sera créé.';

  @override
  String get audioRecordingDiscardDialogCancel => 'Continuer l\'enregistrement';

  @override
  String get audioRecordingDiscardDialogConfirm => 'Abandonner';

  @override
  String get audioRecordingDiscardDialogTitle =>
      'Abandonner l\'enregistrement ?';

  @override
  String get audioRecordingLive => 'Enregistrement démarré';

  @override
  String get audioRecordingPause => 'Mettre en pause';

  @override
  String get audioRecordingResume => 'Reprendre';

  @override
  String get audioRecordings => 'Enregistrements audio';

  @override
  String get audioRecordingStop => 'Arrêter';

  @override
  String get avatarCropHint => 'Glisser pour déplacer · pincer pour zoomer';

  @override
  String get avatarCropPreviewLabel => 'Aperçu dans la liste';

  @override
  String get avatarCropTitle => 'Choisir le visage';

  @override
  String get avatarCropUse => 'Utiliser la photo';

  @override
  String backfillAdvancedRecoveryActions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions',
      one: '1 action',
    );
    return '$_temp0';
  }

  @override
  String get backfillAdvancedRecoveryTitle => 'Récupération avancée';

  @override
  String get backfillAskPeersConfirmAccept => 'Demander aux pairs';

  @override
  String backfillAskPeersConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Bascule les $count entrées du journal de séquence irrésolubles vers manquantes pour que le rattrapage normal redemande aux pairs. Les pairs qui ont encore les données répondront ; les entrées vraiment irrécupérables seront retirées à nouveau après la fenêtre d\'amnistie de 7 jours.',
      one: 'Bascule 1 entrée du journal de séquence irrésoluble vers manquante pour que le rattrapage normal redemande aux pairs. Les pairs qui ont encore les données répondront ; les entrées vraiment irrécupérables seront retirées à nouveau après la fenêtre d\'amnistie de 7 jours.',
    );
    return '$_temp0';
  }

  @override
  String get backfillAskPeersConfirmTitle =>
      'Redemander aux pairs les entrées irrésolubles ?';

  @override
  String get backfillAskPeersDescription =>
      'Bascule chaque entrée irrésoluble vers manquante et laisse le rattrapage normal redemander aux pairs.';

  @override
  String get backfillAskPeersProcessing => 'Réouverture…';

  @override
  String get backfillAskPeersTitle => 'Demander aux pairs les irrésolubles';

  @override
  String backfillAskPeersTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Demander aux pairs $count entrées',
      one: 'Demander aux pairs 1 entrée',
    );
    return '$_temp0';
  }

  @override
  String get backfillCatchUpDescription =>
      'Récupère maintenant les entrées manquantes récentes depuis tes pairs.';

  @override
  String get backfillClocksDescription =>
      'Complète les définitions de réglages (catégories, étiquettes, habitudes, tableaux de bord, éléments mesurables et termes du dictionnaire), les liens entre entrées, les entités et les liens d\'agent enregistrés sans horloge vectorielle, pour que tes autres appareils puissent les ordonner et les recevoir. Le lancer sur un seul appareil suffit.';

  @override
  String get backfillClocksFailed =>
      'Impossible de réparer les horloges vectorielles';

  @override
  String get backfillClocksTitle => 'Horloges vectorielles';

  @override
  String get backfillClocksTrigger => 'Réparer les horloges vectorielles';

  @override
  String backfillDevicesMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count IDs d\'appareil',
      one: '1 ID d\'appareil',
    );
    return '$_temp0';
  }

  @override
  String get backfillManualDescription =>
      'Demande toutes les entrées manquantes, quel que soit leur âge. Utilise cette option pour récupérer d\'anciens écarts de synchronisation.';

  @override
  String get backfillManualProcessing => 'Traitement...';

  @override
  String get backfillManualTitle => 'Rattrapage manuel';

  @override
  String get backfillManualTrigger => 'Demander les entrées manquantes';

  @override
  String get backfillRecordsAgentEntities => 'Entités d\'agents';

  @override
  String get backfillRecordsAgentLinks => 'Liens d\'agents';

  @override
  String get backfillRecordsAiConfigs => 'Réglages de l’IA';

  @override
  String get backfillRecordsConsumptionEvents =>
      'Événements d\'utilisation de l\'IA';

  @override
  String get backfillRecordsDefinitions => 'Définitions de réglages';

  @override
  String get backfillRecordsEmbeddingVectors => 'Embeddings';

  @override
  String get backfillRecordsEmbeddingVectorsHeld => 'Embeddings en attente';

  @override
  String get backfillRecordsEntryLinks => 'Liens entre entrées';

  @override
  String get backfillRecordsHint =>
      'Suppressions comprises. Des appareils synchronisés affichent ici les mêmes chiffres ; les compteurs suivis peuvent différer entre eux.';

  @override
  String get backfillRecordsJournal => 'Entrées du journal';

  @override
  String get backfillRecordsNotifications => 'Notifications';

  @override
  String get backfillRecordsTitle => 'Enregistrements sur cet appareil';

  @override
  String get backfillReRequestDescription =>
      'Redemande les entrées demandées mais jamais reçues. Utilise cette option lorsque les réponses sont bloquées.';

  @override
  String get backfillReRequestProcessing => 'Nouvelle demande...';

  @override
  String get backfillReRequestTitle => 'Redemander les en attente';

  @override
  String get backfillReRequestTrigger => 'Redemander les entrées en attente';

  @override
  String get backfillResetUnresolvableDescription =>
      'Ramène les entrées marquées comme irrésolubles à l\'état manquant pour pouvoir les redemander. Utilise cette option après avoir repeuplé le journal de séquence.';

  @override
  String get backfillResetUnresolvableProcessing => 'Réinitialisation...';

  @override
  String get backfillResetUnresolvableTitle =>
      'Réinitialiser les entrées irrésolubles';

  @override
  String get backfillResetUnresolvableTrigger =>
      'Réinitialiser les entrées irrésolubles';

  @override
  String get backfillRetireStuckConfirmAccept => 'Retirer maintenant';

  @override
  String backfillRetireStuckConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Marque les $count entrées actuellement ouvertes (manquantes ou demandées) du journal de séquence comme irrésolubles. Utilise cette action pour débloquer le marqueur de progression si des entrées restent bloquées depuis un moment et que le délai de grâce de 7 jours n\'est pas écoulé. Les entrées peuvent toujours être restaurées si leurs données arrivent plus tard sur le disque avec une horloge vectorielle valide.',
      one: 'Marque 1 entrée actuellement ouverte (manquante ou demandée) du journal de séquence comme irrésoluble. Utilise cette action pour débloquer le marqueur de progression si des entrées restent bloquées depuis un moment et que le délai de grâce de 7 jours n\'est pas écoulé. Une entrée peut toujours être restaurée si ses données arrivent plus tard sur le disque avec une horloge vectorielle valide.',
    );
    return '$_temp0';
  }

  @override
  String get backfillRetireStuckConfirmTitle =>
      'Retirer maintenant les entrées bloquées ?';

  @override
  String get backfillRetireStuckDescription =>
      'Force chaque entrée de journal de séquence manquante ou demandée actuellement ouverte à devenir irrésoluble. Ignore l\'amnistie de 7 jours — à utiliser uniquement pour les lignes bloquées qui bloquent le watermark.';

  @override
  String get backfillRetireStuckProcessing => 'Retrait…';

  @override
  String get backfillRetireStuckTitle => 'Retirer les entrées bloquées';

  @override
  String backfillRetireStuckTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retirer $count entrées bloquées',
      one: 'Retirer 1 entrée bloquée',
    );
    return '$_temp0';
  }

  @override
  String get backfillStatsBackfilled => 'Rattrapé';

  @override
  String get backfillStatsBurned => 'Annulé';

  @override
  String get backfillStatsByDevice => 'Compteurs suivis par appareil';

  @override
  String get backfillStatsDeleted => 'Supprimé';

  @override
  String get backfillStatsMissing => 'Manquant';

  @override
  String get backfillStatsNoData =>
      'Aucune donnée de synchronisation disponible';

  @override
  String get backfillStatsReceived => 'Reçu';

  @override
  String get backfillStatsRefresh => 'Actualiser les statistiques';

  @override
  String get backfillStatsRequested => 'Demandé';

  @override
  String get backfillStatsSkipped => 'Ignoré';

  @override
  String backfillStatsThisDevice(String name) {
    return '$name (cet appareil)';
  }

  @override
  String get backfillStatsTitle => 'Statistiques de synchronisation';

  @override
  String get backfillStatsTrackedCounters => 'Compteurs suivis';

  @override
  String get backfillStatsUnresolvable => 'Non résoluble';

  @override
  String get backfillStatusInboundQueue => 'File entrante';

  @override
  String get backfillStatusMissing => 'Manquant';

  @override
  String get backfillToggleDescription =>
      'Demande les entrées manquantes des dernières 24 heures.';

  @override
  String get backfillToggleTitle => 'Rattrapage automatique';

  @override
  String get basicSettings => 'Paramètres de base';

  @override
  String get calendarHasPlanLabel => 'A un plan';

  @override
  String get calendarTodayLabel => 'Aujourd’hui';

  @override
  String get cancelButton => 'Annuler';

  @override
  String get categoryActiveDescription =>
      'Les catégories inactives n\'apparaîtront pas dans les listes de sélection';

  @override
  String get categoryActiveSwitchDescription =>
      'Sélectionnable pour les nouvelles entrées';

  @override
  String get categoryAgentWakeCadenceDescription =>
      'S’applique à chaque tâche de cette catégorie sans rythme propre, y compris les tâches existantes.';

  @override
  String get categoryAiDefaultsDescription =>
      'Définir le profil IA et le modèle d\'agent par défaut pour les nouvelles tâches de cette catégorie';

  @override
  String get categoryAiDefaultsTitle => 'Paramètres IA par défaut';

  @override
  String get categoryAutomaticAgentWakesDescription =>
      'Laisse l\'assistant de cette catégorie se mettre à jour quand une tâche change. S\'applique aux nouvelles tâches ; les tâches existantes gardent leur propre réglage.';

  @override
  String get categoryAutomaticAgentWakesLabel =>
      'Réveille l\'assistant automatiquement';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Transcris les nouveaux audios, analyse les nouvelles images, résume les pull requests et décris les documents que tu modifies dans cette catégorie automatiquement';

  @override
  String get categoryAutomaticInferenceLabel => 'Inférence automatique';

  @override
  String get categoryCreationError =>
      'Impossible de créer la catégorie. Réessaie s\'il te plaît.';

  @override
  String get categoryCrumbMovedOut => 'Sans catégorie';

  @override
  String categoryCrumbMovedTo(String category) {
    return 'Désormais dans $category';
  }

  @override
  String get categoryDayPlanDescription =>
      'Rendre cette catégorie disponible à la sélection dans le plan de ta journée';

  @override
  String get categoryDayPlanLabel => 'Planification du jour';

  @override
  String get categoryDefaultEventTemplateHint => 'Sélectionner un modèle…';

  @override
  String get categoryDefaultEventTemplateLabel =>
      'Modèle d\'agent d\'événement par défaut';

  @override
  String get categoryDefaultLanguageDescription =>
      'Définir une langue par défaut pour les tâches de cette catégorie';

  @override
  String get categoryDefaultProfileHint => 'Sélectionner un profil…';

  @override
  String get categoryDefaultTemplateHint => 'Sélectionner un modèle…';

  @override
  String get categoryDefaultTemplateLabel => 'Modèle d\'agent par défaut';

  @override
  String get categoryDeleteConfirm => 'Oui, supprimer cette catégorie';

  @override
  String get categoryDeleteConfirmation =>
      'Cette action est irréversible. Toutes les entrées de cette catégorie seront conservées mais ne seront plus catégorisées.';

  @override
  String get categoryDeleteTitle => 'Supprimer la catégorie ?';

  @override
  String get categoryFavoriteBadgeLabel => 'Favori';

  @override
  String get categoryFavoriteDescription =>
      'Marquer cette catégorie comme favorite';

  @override
  String get categoryIconChooseHint => 'Choisir une icône';

  @override
  String get categoryIconCreateHint => 'Choisir une icône';

  @override
  String get categoryIconEditHint => 'Choisir une autre icône';

  @override
  String get categoryIconLabel => 'Icône';

  @override
  String get categoryIconPickerTitle => 'Choisir une icône';

  @override
  String get categoryKnowledgeBriefHint =>
      'Appli Flutter, dépôt sur github.com/…, tests avec make test, …';

  @override
  String get categoryKnowledgeBriefLabel => 'Connaissances de la catégorie';

  @override
  String get categoryKnowledgeBriefSectionDescription =>
      'Ce que chaque prompt IA pour les tâches de cette catégorie doit savoir : de quoi il s\'agit, où se trouve le code, les conventions, les pièges. Repris mot pour mot.';

  @override
  String get categoryKnowledgeBriefSectionTitle =>
      'Connaissances de la catégorie';

  @override
  String get categoryNameRequired => 'Le nom de la catégorie est obligatoire';

  @override
  String get categoryNotFound => 'Catégorie introuvable';

  @override
  String get categoryPrivateBadgeLabel => 'Privée';

  @override
  String get categoryPrivateDescription =>
      'Visible uniquement lorsque les entrées privées sont affichées';

  @override
  String get categorySearchPlaceholder => 'Rechercher des catégories…';

  @override
  String get changeSetCardTitle => 'Modifications proposées';

  @override
  String get changeSetConfirmAll => 'Tout confirmer';

  @override
  String get changeSetConfirmError => 'Impossible d\'appliquer la modification';

  @override
  String get changeSetItemConfirmed => 'Modification appliquée';

  @override
  String changeSetItemConfirmedWithWarning(String warning) {
    return 'Appliquée avec avertissement : $warning';
  }

  @override
  String get changeSetItemRejected => 'Modification rejetée';

  @override
  String changeSetPendingCount(int count) {
    return '$count en attente';
  }

  @override
  String get changeSetSwipeConfirm => 'Confirmer';

  @override
  String get changeSetSwipeReject => 'Rejeter';

  @override
  String get chatInputCancelRealtime => 'Annuler (Échap)';

  @override
  String get chatInputCancelRecording => 'Annuler l\'enregistrement (Échap)';

  @override
  String get chatInputConfigureModel => 'Configurer le modèle';

  @override
  String get chatInputFinishRecording => 'Terminé — relis avant d’envoyer';

  @override
  String get chatInputHintDefault =>
      'Pose tes questions sur tes tâches et ta productivité...';

  @override
  String get chatInputHintSelectModel =>
      'Choisis un modèle pour commencer à discuter';

  @override
  String get chatInputKeyboardHint =>
      'Entrée envoie · Maj+Entrée pour une nouvelle ligne';

  @override
  String get chatInputListening => 'Écoute en cours...';

  @override
  String get chatInputMentionsLabel => 'Suggestions';

  @override
  String get chatInputNoAudioRecorded =>
      'Aucun son n\'a été enregistré. Réessaie.';

  @override
  String get chatInputPleaseWait => 'Patiente un instant...';

  @override
  String get chatInputProcessing => 'Traitement...';

  @override
  String get chatInputRecordingFailed =>
      'Échec de l\'enregistrement. Réessaie.';

  @override
  String get chatInputRecordingNoAudioModel =>
      'Aucun modèle de transcription n\'est configuré. Ajoute un modèle compatible audio dans les paramètres IA.';

  @override
  String get chatInputRecordingNoAudioModelKept =>
      'Aucun modèle de transcription n\'est configuré. Ton enregistrement est sauvegardé dans le journal. Ajoute un modèle compatible audio dans les paramètres IA.';

  @override
  String get chatInputRecordingNoMicPermission =>
      'Lotti ne peut pas utiliser le microphone. Autorise l\'accès au microphone pour Lotti dans les réglages système.';

  @override
  String get chatInputRecordVoice => 'Enregistrer un message vocal';

  @override
  String get chatInputSendTooltip => 'Envoyer le message';

  @override
  String get chatInputStopRealtime => 'Arrêter la transcription en direct';

  @override
  String get chatInputStopTooltip => 'Arrêter';

  @override
  String get chatInputStopTranscribe => 'Arrêter et transcrire';

  @override
  String get chatInputTranscriptionFailed =>
      'La transcription de l\'enregistrement a échoué. Réessaie.';

  @override
  String get chatInputTranscriptionFailedKept =>
      'La transcription a échoué. Ton enregistrement est sauvegardé dans le journal, rien n\'est perdu.';

  @override
  String get checkInAddNoteHint => 'Ajoute une note…';

  @override
  String get checkInAvoidLabel => 'À éviter';

  @override
  String checkInComposerSubtitle(String name, String day) {
    return 'avec $name · dernier échange $day';
  }

  @override
  String checkInComposerSubtitleNoContact(String name) {
    return 'avec $name · aucun point pour l’instant';
  }

  @override
  String checkInComposerWithName(String name) {
    return 'avec $name';
  }

  @override
  String checkInContextSummary(String type, String time, String duration) {
    return '$type · $time · $duration';
  }

  @override
  String get checkInDeleteConfirmMessage =>
      'Supprimer cet échange ? Cette action est irréversible.';

  @override
  String get checkInDictateButton => 'Dicter';

  @override
  String get checkInDiscardDraftAudioKeptMessage =>
      'Abandonner ce point ? L’enregistrement reste dans le journal.';

  @override
  String get checkInDiscardDraftMessage =>
      'Abandonner ce point ? Rien n’a été enregistré.';

  @override
  String get checkInDiscardDraftRecordingMessage =>
      'Abandonner ce point et l’enregistrement ? L’enregistrement sera supprimé.';

  @override
  String get checkInDiscardRecording => 'Abandonner';

  @override
  String get checkInDiscardRecordingBody =>
      'L’audio est supprimé. Ton check-in reste ouvert.';

  @override
  String get checkInDurationChip => 'Durée';

  @override
  String checkInDurationChipSemantics(String duration) {
    return 'Durée : $duration. Modifier';
  }

  @override
  String get checkInDurationQuickPickHint =>
      'Touche une durée pour l’enregistrer, ou fais tourner la molette.';

  @override
  String checkInDurationSemanticsLabel(String label) {
    return 'Régler la durée sur $label';
  }

  @override
  String get checkInEditTitle => 'Modifier l\'échange';

  @override
  String get checkInErrorCreateFailed =>
      'Impossible d\'enregistrer l\'échange. Réessaie.';

  @override
  String get checkInErrorDeleteFailed =>
      'Impossible de supprimer l\'échange. Réessaie.';

  @override
  String get checkInInteractionCall => 'Appel';

  @override
  String get checkInInteractionInPerson => 'En personne';

  @override
  String get checkInInteractionLabel => 'Comment avez-vous échangé ?';

  @override
  String get checkInInteractionMessage => 'Message';

  @override
  String get checkInInteractionOther => 'Autre';

  @override
  String get checkInInteractionVideoCall => 'Visio';

  @override
  String get checkInMicrophoneDeniedBody =>
      'Active-le pour Lotti dans les réglages système, puis touche Dicter. Rien n’a été enregistré.';

  @override
  String get checkInMicrophoneDeniedCalloutTitle => 'Autorise l’accès au micro';

  @override
  String get checkInMoreCaptionFeeling => 'Ressenti';

  @override
  String get checkInNarrativeHint =>
      'De quoi avez-vous parlé ? Une ligne suffit.';

  @override
  String get checkInNoDuration => 'Sans durée';

  @override
  String get checkInOpenSettingsButton => 'Ouvrir les réglages';

  @override
  String get checkInPayAttentionLabel => 'La prochaine fois, fais attention à';

  @override
  String get checkInPreparingLabel => 'Préparation de l’audio…';

  @override
  String get checkInRecorderBusyBody =>
      'Arrête-le d’abord depuis l’indicateur d’enregistrement, puis réessaie. Rien de nouveau n’a été enregistré.';

  @override
  String get checkInRecorderBusyTitle => 'Un enregistrement est déjà en cours';

  @override
  String get checkInRecordingFailedBody =>
      'Le micro n’a pas pu démarrer. Réessaie, ou écris le point. Rien n’a été enregistré.';

  @override
  String get checkInRecordingFailedTitle => 'L’enregistrement n’a pas démarré';

  @override
  String get checkInRecordingNotSavedBody =>
      'L’enregistrement n’a pas pu être sauvegardé. Réessaie, ou écris le point.';

  @override
  String get checkInRecordingNotSavedTitle =>
      'L’enregistrement n’a pas pu être sauvegardé';

  @override
  String get checkInRemoveTake => 'Retirer l\'enregistrement';

  @override
  String get checkInRowDetails => 'Sujets et la prochaine fois';

  @override
  String get checkInSaveBlockedEmpty => 'Ajoute quelques mots pour enregistrer';

  @override
  String get checkInSaveButton => 'Enregistrer le check-in';

  @override
  String get checkInSaveShortButton => 'Enregistrer';

  @override
  String checkInSaveShortcutHint(String shortcut) {
    return '$shortcut pour enregistrer';
  }

  @override
  String get checkInSentimentDelightful => 'Merveilleux';

  @override
  String get checkInSentimentDifficult => 'Difficile';

  @override
  String get checkInSentimentGood => 'Bien';

  @override
  String get checkInSentimentLabel => 'C\'était comment ?';

  @override
  String get checkInSentimentNeutral => 'Neutre';

  @override
  String get checkInSentimentOptional =>
      'Facultatif. Jamais rempli par l’agent.';

  @override
  String get checkInSentimentStrained => 'Tendu';

  @override
  String get checkInSourceCall =>
      'D’après l’appel que tu as passé depuis cette page. Tout est modifiable.';

  @override
  String get checkInSourceDictation =>
      'D’après ce que tu as dit dans ton enregistrement. Tout est modifiable.';

  @override
  String get checkInSourceMessage =>
      'D’après le message que tu as envoyé depuis cette page. Tout est modifiable.';

  @override
  String checkInSpokenMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String checkInSpokenSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondes',
      one: '1 seconde',
    );
    return '$_temp0';
  }

  @override
  String get checkInStartedLabel => 'Commencé';

  @override
  String get checkInStatusPaused => 'En pause';

  @override
  String get checkInStatusRecording => 'Enregistrement';

  @override
  String get checkInTakeRemoved => 'Enregistrement retiré';

  @override
  String get checkInTakeWordsFollow =>
      'Tu peux déjà enregistrer — les mots suivront.';

  @override
  String checkInTimeChipSemantics(String time) {
    return 'Début : $time. Modifier';
  }

  @override
  String get checkInTopicsHint =>
      'Séparés par des virgules, p. ex. travail, voyages';

  @override
  String get checkInTopicsLabel => 'Sujets';

  @override
  String get checkInTranscriptionUnavailableTitle =>
      'Aucun modèle de transcription configuré';

  @override
  String get checkInTranscriptMissingBody =>
      'Ton enregistrement reste conservé dans le journal, même si tu abandonnes l\'échange. Réessaie dans un instant.';

  @override
  String get checkInTranscriptUnavailable =>
      'Choisis un profil d’inférence par défaut avec un modèle de transcription dans les réglages IA, ou écris ton suivi de contact.';

  @override
  String checkInTypeChipSemantics(String type) {
    return 'Type : $type. Modifier';
  }

  @override
  String get checkInTypeInstead => 'Écrire plutôt';

  @override
  String checkInWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots',
      one: '1 mot',
      zero: '0 mots',
    );
    return '$_temp0';
  }

  @override
  String get checklistAddAnother => 'Ajouter une autre liste de contrôle';

  @override
  String get checklistAddItem => 'Ajouter un élément';

  @override
  String checklistAiConfidenceLabel(String level) {
    return 'Confiance : $level';
  }

  @override
  String get checklistAiMarkComplete => 'Marquer comme terminé';

  @override
  String get checklistAiSuggestionBody => 'Cet élément semble être terminé :';

  @override
  String get checklistAiSuggestionTitle => 'Suggestion IA';

  @override
  String checklistAllDoneCount(int count) {
    return 'Tout est terminé ($count)';
  }

  @override
  String checklistArchivedCount(int count) {
    return 'Archivés : $count';
  }

  @override
  String get checklistCollapseTooltip => 'Réduire';

  @override
  String checklistCompletedShort(int completed, int total) {
    return '$completed/$total terminés';
  }

  @override
  String get checklistCopied => 'Liste copiée';

  @override
  String get checklistCopyAsText => 'Copier en texte';

  @override
  String get checklistDelete => 'Supprimer la liste de contrôle ?';

  @override
  String get checklistDeleteAction => 'Supprimer la liste de contrôle';

  @override
  String checklistDoneCount(int count) {
    return 'Terminés : $count';
  }

  @override
  String get checklistExpandTooltip => 'Développer';

  @override
  String get checklistExportFailed => 'Échec de l\'exportation';

  @override
  String checklistItemApprovedInChat(String date) {
    return 'Approuvé par toi dans le chat · $date';
  }

  @override
  String get checklistItemArchived => 'Élément archivé';

  @override
  String get checklistItemArchiveUndo => 'Annuler';

  @override
  String get checklistItemDeleteCancel => 'Annuler';

  @override
  String get checklistItemDeleteConfirm => 'Confirmer';

  @override
  String get checklistItemDeleted => 'Élément supprimé';

  @override
  String get checklistItemDeleteWarning =>
      'Cette action ne peut pas être annulée.';

  @override
  String get checklistItemHint => 'Que faut-il faire ?';

  @override
  String get checklistItemsReorder => 'Réorganiser les éléments';

  @override
  String get checklistItemSwipeArchive => 'Archiver';

  @override
  String get checklistItemSwipeDelete => 'Supprimer';

  @override
  String get checklistItemSwipeRestore => 'Restaurer';

  @override
  String get checklistNothingToExport => 'Aucun élément à exporter';

  @override
  String get checklistRename => 'Renommer';

  @override
  String get checklistRenameTitle => 'Comment s’appelle-t-elle ?';

  @override
  String get checklistShare => 'Partager';

  @override
  String checklistShowAllOpen(int count) {
    return 'Afficher les $count éléments ouverts';
  }

  @override
  String get checklistsReorder => 'Réorganiser les listes';

  @override
  String citationSource(String number) {
    return 'Source $number';
  }

  @override
  String get clearButton => 'Effacer';

  @override
  String get colorCustomLabel => 'Personnalisée';

  @override
  String get colorLabel => 'Couleur';

  @override
  String get commandPaletteGoTo => 'Aller à';

  @override
  String get commandPaletteNoResults =>
      'Aucune commande disponible ne correspond à ta recherche';

  @override
  String get commandPaletteNothingFound => 'Rien ne correspond à ta recherche';

  @override
  String get commandPaletteSearchEverythingHint =>
      'Rechercher des commandes, tâches, entrées, projets, événements et personnes';

  @override
  String get commandPaletteSearchHint => 'Rechercher des commandes…';

  @override
  String get commandPaletteSimilarTitles => 'Titres similaires';

  @override
  String get commandPaletteTitle => 'Palette de commandes';

  @override
  String get commonError => 'Erreur';

  @override
  String get commonLoading => 'Chargement...';

  @override
  String get commonUnknown => 'Inconnu';

  @override
  String get companionCardCollapse => 'Réduire';

  @override
  String get companionCardCustomize => 'Personnaliser';

  @override
  String get companionCardDemo => 'Taille démo';

  @override
  String get companionCardDockedLabel =>
      'Compagnon. Change la taille ou masque-le dans ses options.';

  @override
  String get companionCardExpand => 'Agrandir';

  @override
  String get companionCardHide => 'Masquer';

  @override
  String get companionCardLabel =>
      'Compagnon. Fais glisser pour déplacer ; change la taille dans ses options.';

  @override
  String get companionCardLarge => 'Grand';

  @override
  String get companionCardOptions => 'Options du compagnon';

  @override
  String get companionCardReset => 'Réinitialiser la position et la taille';

  @override
  String get companionCardResize => 'Redimensionner';

  @override
  String get companionCardSmall => 'Petit';

  @override
  String get companionCardUsualSize => 'Taille habituelle';

  @override
  String get companionSettingsAdvancedLabel => 'Avancé';

  @override
  String get companionSettingsCharacterAunt => 'Tata';

  @override
  String get companionSettingsCharacterDescription =>
      'Qui te tient compagnie. Chaque personnage a ses propres tenues ; la peau, la couleur des cheveux et la répartie restent comme tu les as choisies.';

  @override
  String get companionSettingsCharacterGrandpa => 'Papi';

  @override
  String get companionSettingsCharacterLabel => 'Personnage';

  @override
  String get companionSettingsCharacterLotti => 'Lotti';

  @override
  String get companionSettingsCharacterUncle => 'Tonton';

  @override
  String get companionSettingsEyeColourAmber => 'Ambre';

  @override
  String get companionSettingsEyeColourBlue => 'Bleu';

  @override
  String get companionSettingsEyeColourBrown => 'Marron';

  @override
  String get companionSettingsEyeColourDarkBrown => 'Brun foncé';

  @override
  String get companionSettingsEyeColourGreen => 'Vert';

  @override
  String get companionSettingsEyeColourGrey => 'Gris';

  @override
  String get companionSettingsEyeColourHazel => 'Noisette';

  @override
  String get companionSettingsEyeColourLabel => 'Couleur des yeux';

  @override
  String get companionSettingsFaceGroup => 'Peau et yeux';

  @override
  String get companionSettingsHairColourAuburn => 'Auburn';

  @override
  String get companionSettingsHairColourBlack => 'Noir';

  @override
  String get companionSettingsHairColourBlue => 'Bleu';

  @override
  String get companionSettingsHairColourBrown => 'Brun';

  @override
  String get companionSettingsHairColourGrey => 'Gris';

  @override
  String get companionSettingsHairColourLabel => 'Couleur des cheveux';

  @override
  String get companionSettingsHairColourLavender => 'Lavande';

  @override
  String get companionSettingsHairColourPink => 'Rose';

  @override
  String get companionSettingsHairColourSilver => 'Argenté';

  @override
  String get companionSettingsHairColourWhite => 'Blanc';

  @override
  String get companionSettingsHairGroup => 'Cheveux';

  @override
  String get companionSettingsHairStyleAfro => 'Afro';

  @override
  String get companionSettingsHairStyleBalding => 'Dégarni';

  @override
  String get companionSettingsHairStyleBob => 'Carré';

  @override
  String get companionSettingsHairStyleBun => 'Chignon';

  @override
  String get companionSettingsHairStyleCurls => 'Boucles';

  @override
  String get companionSettingsHairStyleLabel => 'Coiffure';

  @override
  String get companionSettingsHairStyleLocs => 'Locks';

  @override
  String get companionSettingsHairStyleLong => 'Longs';

  @override
  String get companionSettingsHairStylePonytail => 'Queue-de-cheval';

  @override
  String get companionSettingsHairStyleShort => 'Court';

  @override
  String get companionSettingsHairStyleWaves => 'Ondulés';

  @override
  String get companionSettingsHearMe => 'Écoute-moi';

  @override
  String get companionSettingsOutfitDescription =>
      'Choisis une tenue à garder, ou reçois-en une nouvelle à chaque ouverture de l\'app.';

  @override
  String get companionSettingsOutfitEveryday => 'Quotidien';

  @override
  String get companionSettingsOutfitFestival => 'Festival';

  @override
  String get companionSettingsOutfitGarden => 'Jardin';

  @override
  String get companionSettingsOutfitJazz => 'Jazz';

  @override
  String get companionSettingsOutfitLabel => 'Tenue';

  @override
  String get companionSettingsOutfitLavender => 'Lavande';

  @override
  String get companionSettingsOutfitMarket => 'Jour de marché';

  @override
  String get companionSettingsOutfitNight => 'Soirée';

  @override
  String get companionSettingsOutfitRock => 'Rock';

  @override
  String get companionSettingsOutfitSeaside => 'Bord de mer';

  @override
  String get companionSettingsOutfitSkate => 'Skatepark';

  @override
  String get companionSettingsOutfitSnow => 'Jour de neige';

  @override
  String get companionSettingsOutfitStage => 'Scène';

  @override
  String get companionSettingsOutfitStudio => 'Atelier';

  @override
  String get companionSettingsOutfitSurprise => 'Surprends-moi';

  @override
  String get companionSettingsOutfitWeekend => 'Week-end';

  @override
  String get companionSettingsOutfitWinter => 'Hiver';

  @override
  String get companionSettingsSassCheeky => 'Espièglerie';

  @override
  String get companionSettingsSassDescription =>
      'Comment ton compagnon prend ce qu\'il te lit : un encouragement chaleureux, une taquinerie espiègle, ou la répartie au complet, yeux au ciel et regard par-dessus les lunettes.';

  @override
  String get companionSettingsSassLabel => 'Répartie';

  @override
  String get companionSettingsSassSassy => 'Insolence';

  @override
  String get companionSettingsSassWarm => 'Chaleur';

  @override
  String companionSettingsSkinTone(int number) {
    return 'Teint $number';
  }

  @override
  String get companionSettingsSkinToneLabel => 'Teint';

  @override
  String get companionSettingsSpeakRepliesTitle =>
      'Répondre à voix haute aux questions posées à l’oral';

  @override
  String get companionSettingsTabLook => 'Apparence';

  @override
  String get companionSettingsTabPersonality => 'Personnalité';

  @override
  String get companionSettingsVoiceDescription =>
      'Pose une question à voix haute et ton compagnon te répond à voix haute. Une question écrite reçoit toujours une réponse écrite.';

  @override
  String get companionSettingsVoiceLabel => 'Voix';

  @override
  String get completeHabitFailButton => 'Manqué';

  @override
  String get completeHabitSkipButton => 'Ignoré';

  @override
  String get completeHabitSuccessButton => 'Réussi';

  @override
  String get configFlagDailyOsOnboardingEnabled => 'Découverte de Daily OS';

  @override
  String get configFlagDailyOsOnboardingEnabledDescription =>
      'Accompagne les nouveaux utilisateurs de Daily OS dans un vrai point de situation qui transforme ta voix en tâche et en plan de journée.';

  @override
  String get configFlagEnableAiStreaming =>
      'Activer le streaming IA pour les actions liées aux tâches';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Diffuser les réponses IA pour les actions liées aux tâches. Désactivez pour mettre les réponses en mémoire tampon et conserver une interface plus fluide.';

  @override
  String get configFlagEnableAiSummaryTts => 'Lecture à voix haute';

  @override
  String get configFlagEnableAiSummaryTtsDescription =>
      'Affiche les boutons haut-parleur sur les résumés, les réponses du chat et les cartes de ton coach, et laisse ton coach parler. Désactivé, l\'application n\'a pas de voix.';

  @override
  String get configFlagEnableCompanion => 'Compagnon';

  @override
  String get configFlagEnableCompanionDescription =>
      'Affiche à côté du résumé IA un personnage qui le lit à voix haute, la bouche calée sur la voix. Nécessite « Lecture à voix haute ».';

  @override
  String get configFlagEnableDailyOs => 'Activer DailyOS';

  @override
  String get configFlagEnableDailyOsDescription =>
      'Afficher DailyOS dans la navigation principale.';

  @override
  String get configFlagEnableDashboardsPage =>
      'Activer la page Tableaux de bord';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Afficher la page Tableaux de bord dans la navigation principale. Affiche tes données et tes informations dans des tableaux de bord personnalisables.';

  @override
  String get configFlagEnableEvents => 'Activer les événements';

  @override
  String get configFlagEnableEventsDescription =>
      'Afficher la fonctionnalité Événements pour créer, suivre et gérer des événements dans ton journal.';

  @override
  String get configFlagEnableForkHealing =>
      'Réparation des bifurcations d’agent';

  @override
  String get configFlagEnableForkHealingDescription =>
      'Fusionne les historiques d’agent divergents issus du multi-appareil au prochain réveil.';

  @override
  String get configFlagEnableFrontAgent => 'Chat avec le compagnon';

  @override
  String get configFlagEnableFrontAgentDescription =>
      'Un seul endroit pour tout demander : le compagnon trouve l’agent de tâche, d’objectif, de projet ou de personne qui sait et rapporte sa réponse. Expérimental.';

  @override
  String get configFlagEnableHabitsPage => 'Activer la page Habitudes';

  @override
  String get configFlagEnableHabitsPageDescription =>
      'Afficher la page Habitudes dans la navigation principale. Suis et gère tes habitudes quotidiennes ici.';

  @override
  String get configFlagEnableHomeWidgets => 'Widgets de l’écran d’accueil';

  @override
  String get configFlagEnableHomeWidgetsDescription =>
      'Affiche les boutons de capture, les tâches à échéance et les habitudes du jour dans des widgets sur l’écran d’accueil de l’iPhone et de l’iPad.';

  @override
  String get configFlagEnableLogging => 'Activer la journalisation';

  @override
  String get configFlagEnableLoggingDescription =>
      'Activer la journalisation détaillée à des fins de débogage. Cela peut avoir un impact sur les performances.';

  @override
  String get configFlagEnableMatrix => 'Activer la synchronisation Matrix';

  @override
  String get configFlagEnableMatrixDescription =>
      'Activer l\'intégration Matrix pour synchroniser tes entrées sur plusieurs appareils et avec d\'autres utilisateurs Matrix.';

  @override
  String get configFlagEnableNotificationsDescription =>
      'Recevoir des notifications pour les rappels, les mises à jour et les événements importants.';

  @override
  String get configFlagEnableProjects => 'Activer les projets';

  @override
  String get configFlagEnableProjectsDescription =>
      'Afficher les fonctions de gestion de projets pour organiser les tâches en projets.';

  @override
  String get configFlagEnableQueryChat => 'Chat de tâche';

  @override
  String get configFlagEnableQueryChatDescription =>
      'Affiche les chats des tâches, projets et catégories.';

  @override
  String get configFlagEnableRelationships => 'Activer la page Proches';

  @override
  String get configFlagEnableRelationshipsDescription =>
      'Affiche l\'onglet Proches pour cultiver tes relations personnelles.';

  @override
  String get configFlagEnableSessionRatings =>
      'Activer les évaluations de session';

  @override
  String get configFlagEnableSessionRatingsDescription =>
      'Proposer une évaluation rapide de session à l\'arrêt d\'un minuteur.';

  @override
  String get configFlagEnableTaskDocuments => 'Documents de tâche';

  @override
  String get configFlagEnableTaskDocumentsDescription =>
      'Les tâches peuvent contenir des documents Markdown ; l’agent de la tâche et son chat les rédigent et les révisent quand tu le demandes. Expérimental.';

  @override
  String get configFlagEnableTimeTunnel => 'Tunnel du temps';

  @override
  String get configFlagEnableTimeTunnelDescription =>
      'Remonte ta dernière année : projets, voyages et personnes défilent comme des courants de lumière. A sa propre place dans la navigation.';

  @override
  String get configFlagEnableTooltip => 'Activer les info-bulles';

  @override
  String get configFlagEnableTooltipDescription =>
      'Afficher des info-bulles utiles dans toute l\'application pour te guider à travers les fonctionnalités.';

  @override
  String get configFlagEnableUnifiedGoals =>
      'Activer la page Objectifs unifiée';

  @override
  String get configFlagEnableUnifiedGoalsDescription =>
      'Affiche la page Objectifs unifiée dans la navigation principale. Les objectifs et leurs habitudes y apparaissent ensemble, sur une seule page.';

  @override
  String get configFlagEnableVoiceNoteInbox => 'Notes vocales dans la cloche';

  @override
  String get configFlagEnableVoiceNoteInboxDescription =>
      'Liste les notes vocales sans tâche sous tes notifications, pour en faire une tâche ou les ignorer.';

  @override
  String get configFlagEnableWhatsNew => 'Afficher « Nouveautés »';

  @override
  String get configFlagEnableWhatsNewDescription =>
      'Met en évidence les nouvelles fonctionnalités et modifications dans l\'arborescence des Réglages.';

  @override
  String get configFlagEnableYearInSpaceDescription =>
      'Traverse ta dernière année en 3D avec ton compagnon : un anneau par mois, tes souvenirs sur des plaques de verre. S’ouvre depuis les réglages.';

  @override
  String get configFlagHomeWidgetTitles => 'Titres des tâches dans les widgets';

  @override
  String get configFlagHomeWidgetTitlesDescription =>
      'Affiche les titres de tes tâches à échéance dans les widgets de l’écran d’accueil, où quiconque voit ton téléphone peut les lire.';

  @override
  String get configFlagPrivate => 'Afficher les entrées privées ?';

  @override
  String get configFlagPrivateDescription =>
      'Active cette option pour rendre tes entrées privées par défaut. Les entrées privées ne sont visibles que par toi.';

  @override
  String get configFlagRecordLocation => 'Enregistrer la localisation';

  @override
  String get configFlagRecordLocationDescription =>
      'Enregistrer automatiquement ta position avec les nouvelles entrées. Cela facilite l\'organisation et la recherche basées sur la localisation.';

  @override
  String get configFlagResendAttachments => 'Renvoyer les pièces jointes';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Active cette option pour renvoyer automatiquement les téléchargements de pièces jointes ayant échoué lorsque la connexion est rétablie.';

  @override
  String get conflictAddToText => 'Ajouter à ton texte';

  @override
  String get conflictApplyFailedTitle =>
      'Impossible d\'appliquer la résolution';

  @override
  String conflictBannerAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'il y a 1 jour',
    );
    return '$_temp0';
  }

  @override
  String conflictBannerAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count h',
      one: 'il y a 1 h',
    );
    return '$_temp0';
  }

  @override
  String get conflictBannerAgoJustNow => 'à l\'instant';

  @override
  String conflictBannerAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count min',
      one: 'il y a 1 min',
    );
    return '$_temp0';
  }

  @override
  String conflictChangedWhileDeciding(String changes) {
    return 'Modifié pendant que tu décidais : $changes. Vérifie encore une fois.';
  }

  @override
  String get conflictCombineStartFrom => 'Partir de';

  @override
  String conflictDeletedName(String name) {
    return 'Supprimé : $name';
  }

  @override
  String get conflictDeleteEverywhere => 'Supprimer sur tous les appareils';

  @override
  String get conflictDetailEntryNotFoundTitle => 'Entrée introuvable';

  @override
  String get conflictDetailLoadErrorTitle => 'Impossible de charger le conflit';

  @override
  String get conflictDetailNotFoundTitle => 'Conflit introuvable';

  @override
  String conflictDetailsFollow(String differences) {
    return '$differences. Ils suivent la version dont tu pars.';
  }

  @override
  String conflictDetailsSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres détails sont identiques sur les deux.',
      one: '1 autre détail est identique sur les deux.',
    );
    return '$_temp0';
  }

  @override
  String conflictDetailsSameAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres détails sont identiques sur tous.',
      one: '1 autre détail est identique sur tous.',
    );
    return '$_temp0';
  }

  @override
  String get conflictDeviceOther => 'Un autre appareil';

  @override
  String get conflictDeviceThisComputer => 'Cet ordinateur';

  @override
  String get conflictDeviceThisMac => 'Ce Mac';

  @override
  String get conflictDeviceThisPhone => 'Ce téléphone';

  @override
  String conflictDifferencesUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count différences à voir',
      one: 'Encore 1 différence à voir',
    );
    return '$_temp0';
  }

  @override
  String get conflictEditedByYou => 'Modifié par toi';

  @override
  String get conflictEditText => 'Modifier le texte';

  @override
  String get conflictEntryChangedTitle =>
      'L\'entrée a changé entre-temps — vérifie à nouveau la différence';

  @override
  String get conflictFieldArchived => 'Archivé';

  @override
  String get conflictFieldBody => 'Corps';

  @override
  String get conflictFieldCadence => 'Fréquence des nouvelles';

  @override
  String get conflictFieldCategory => 'catégorie';

  @override
  String get conflictFieldChecked => 'Fait';

  @override
  String get conflictFieldCover => 'Image de couverture';

  @override
  String get conflictFieldDayPlan => 'Plan de la journée';

  @override
  String get conflictFieldDescription => 'Description';

  @override
  String get conflictFieldDueDate => 'date d\'échéance';

  @override
  String get conflictFieldDuration => 'durée';

  @override
  String get conflictFieldEnd => 'Fin';

  @override
  String get conflictFieldEstimate => 'temps estimé';

  @override
  String get conflictFieldFlag => 'Marqueur';

  @override
  String get conflictFieldImportant => 'Important';

  @override
  String get conflictFieldIntensity => 'Intensité ressentie';

  @override
  String get conflictFieldInteraction => 'Type de contact';

  @override
  String get conflictFieldMemory => 'Souvenir';

  @override
  String get conflictFieldNovelty => 'Nouveauté';

  @override
  String get conflictFieldOther => 'Autres détails';

  @override
  String get conflictFieldOutcome => 'Résultat';

  @override
  String get conflictFieldPlace => 'Lieu';

  @override
  String get conflictFieldPriority => 'priorité';

  @override
  String get conflictFieldPrivate => 'Privé';

  @override
  String get conflictFieldRatingAnswers => 'Réponses';

  @override
  String get conflictFieldStarred => 'Favori';

  @override
  String get conflictFieldStars => 'Étoiles';

  @override
  String get conflictFieldStart => 'Début';

  @override
  String get conflictFieldStatus => 'statut';

  @override
  String get conflictFieldTitle => 'Titre';

  @override
  String get conflictFieldTranscripts => 'Transcriptions';

  @override
  String get conflictFieldValue => 'Valeur';

  @override
  String get conflictFlagFollowUp => 'Suivi nécessaire';

  @override
  String get conflictFlagImport => 'Importé';

  @override
  String get conflictFlagNone => 'Aucun';

  @override
  String get conflictFormattingDiffers => 'La mise en forme diffère';

  @override
  String get conflictGoalFollowsCoach =>
      'C’est le coach de l’objectif qui décide laquelle reste. Pour modifier l’objectif, ouvre-le.';

  @override
  String get conflictKeepEntry => 'Garder l’entrée';

  @override
  String get conflictKeepTask => 'Garder la tâche';

  @override
  String get conflictLabelUnavailable => 'Étiquette indisponible';

  @override
  String get conflictLeadBothDeleted =>
      'Supprimé sur tous les appareils qui ont modifié l’entrée : il n’y a rien à décider.';

  @override
  String conflictLeadDeletion(String edited, String deleted) {
    return 'Modifié : $edited. Supprimé : $deleted. Voici ce que tu garderais.';
  }

  @override
  String conflictLeadParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Modifié sur $count appareils. Tu pars de la version la plus récente et tu reprends des parties des autres.',
      two: 'Modifié sur deux appareils. Tu pars de la version la plus récente et tu reprends des parties de l’autre.',
    );
    return '$_temp0';
  }

  @override
  String get conflictLeadResolved =>
      'Déjà résolu. Voici l’entrée telle qu’elle est sur cet appareil, en lecture seule.';

  @override
  String get conflictLeadResolvedDeleted =>
      'Déjà résolu. L’entrée a été supprimée.';

  @override
  String get conflictLeadSame =>
      'Les versions disent la même chose : il n’y a rien à décider.';

  @override
  String get conflictLeadTypes =>
      'Les versions sont des types d’entrée différents. Choisis celle à garder.';

  @override
  String conflictListConflictFrom(String time) {
    return 'Conflit : $time';
  }

  @override
  String conflictListFieldsDiffer(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Différences : $fields',
      one: 'Différence : $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsDifferToo(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Autres différences : $fields',
      one: 'Autre différence : $fields',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsJoin(String fields, String last) {
    return '$fields et $last';
  }

  @override
  String get conflictListKept =>
      'Toutes les versions sont conservées jusqu\'à ce que tu décides.';

  @override
  String get conflictListPrivateEntry => 'Entrée privée';

  @override
  String get conflictListsJoined =>
      'Les listes diffèrent. Le contenu de chacune est conservé.';

  @override
  String get conflictListTextMissing => 'Sans ce texte';

  @override
  String get conflictListVersionsAgree =>
      'Toutes les versions disent la même chose';

  @override
  String get conflictNext => 'Conflit suivant';

  @override
  String get conflictNothingRemoved =>
      'Rien n’est supprimé tant que tu n’as pas choisi.';

  @override
  String conflictNotificationBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées ont été modifiées sur deux appareils',
      one: '1 entrée a été modifiée sur deux appareils',
    );
    return '$_temp0';
  }

  @override
  String get conflictNotificationTitle => 'La synchronisation a besoin de toi';

  @override
  String get conflictPageTitle => 'Conflit de synchronisation';

  @override
  String get conflictPartAllTexts => 'tous les textes';

  @override
  String get conflictPartBothTexts => 'les deux textes';

  @override
  String get conflictPartEditedByYou => '1 modifiée par toi';

  @override
  String conflictPartsAllFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'de ce téléphone',
        'thisDevice': 'de cet appareil',
        'thisMac': 'de ce Mac',
        'thisComputer': 'de cet ordinateur',
        'unknown': 'd’un autre appareil',
        'other': 'de $name',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'de ce téléphone',
        'thisDevice': 'de cet appareil',
        'thisMac': 'de ce Mac',
        'thisComputer': 'de cet ordinateur',
        'unknown': 'd’un autre appareil',
        'other': 'de $name',
      },
    );
    String _temp2 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'De ce téléphone',
        'thisDevice': 'De cet appareil',
        'thisMac': 'De ce Mac',
        'thisComputer': 'De cet ordinateur',
        'unknown': 'D’un autre appareil',
        'other': 'De $name',
      },
    );
    String _temp3 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count parties $_temp0',
      two: 'Les deux parties $_temp1',
      one: '$_temp2',
    );
    return '$_temp3';
  }

  @override
  String conflictPartsFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'de ce téléphone',
        'thisDevice': 'de cet appareil',
        'thisMac': 'de ce Mac',
        'thisComputer': 'de cet ordinateur',
        'unknown': 'd’un autre appareil',
        'other': 'de $name',
      },
    );
    return '$count $_temp0';
  }

  @override
  String get conflictPassage => 'ce passage';

  @override
  String get conflictPassageAdd => 'Ajouter';

  @override
  String conflictPassageHereOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'ce téléphone',
        'thisDevice': 'cet appareil',
        'thisMac': 'ce Mac',
        'thisComputer': 'cet ordinateur',
        'unknown': 'un autre appareil',
        'other': '$name',
      },
    );
    return 'À cet endroit sur $_temp0';
  }

  @override
  String get conflictPassageLeaveOut => 'Retirer';

  @override
  String conflictPassageOnlyOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'ce téléphone',
        'thisDevice': 'cet appareil',
        'thisMac': 'ce Mac',
        'thisComputer': 'cet ordinateur',
        'unknown': 'un autre appareil',
        'other': '$name',
      },
    );
    return 'Uniquement sur $_temp0';
  }

  @override
  String conflictPosition(int position, int total) {
    return '$position sur $total';
  }

  @override
  String conflictSavedName(String name) {
    return 'Enregistré : $name';
  }

  @override
  String get conflictSaveEntry => 'Enregistrer l’entrée';

  @override
  String get conflictSaveTask => 'Enregistrer la tâche';

  @override
  String get conflictsDoneDescription =>
      'Ce que tu as gardé ira sur tes autres appareils à la prochaine synchronisation.';

  @override
  String get conflictsDoneTitle => 'Plus aucun conflit';

  @override
  String get conflictsEmptyDescription =>
      'Tout est synchronisé. Les éléments résolus restent disponibles dans l\'autre filtre.';

  @override
  String get conflictsEmptyTitle => 'Aucun conflit détecté';

  @override
  String get conflictSettle => 'Clore le conflit';

  @override
  String get conflictShowNextDifference => 'Voir la différence suivante';

  @override
  String get conflictsResolved => 'Résolu';

  @override
  String get conflictsUnresolved => 'Non résolu';

  @override
  String conflictSwapSemantics(String field, String value, String device) {
    return 'Utiliser $field : $value, $device';
  }

  @override
  String get conflictUseAllTexts => 'Garder tous les textes';

  @override
  String get conflictUseBothTexts => 'Garder les deux textes';

  @override
  String get conflictUseOneText => 'Garder un seul texte';

  @override
  String get conflictValueAbsent => 'Non défini';

  @override
  String get conflictValueNo => 'Non';

  @override
  String get conflictValueNoCategory => 'Aucune catégorie';

  @override
  String get conflictValueNoFlag => 'Aucun repère';

  @override
  String get conflictValueNoLabels => 'Aucune étiquette';

  @override
  String get conflictValueNotArchived => 'Pas archivé';

  @override
  String get conflictValueNotChecked => 'Pas fait';

  @override
  String get conflictValueNotImportant => 'Pas marqué comme important';

  @override
  String get conflictValueNotPrivate => 'Non privé';

  @override
  String get conflictValueNotStarred => 'Pas en favori';

  @override
  String conflictValueStars(String stars) {
    return '$stars étoiles sur 5';
  }

  @override
  String get conflictValueYes => 'Oui';

  @override
  String conflictVersionArrived(String devices) {
    return 'Une autre version est arrivée pendant que tu décidais, de : $devices. Vérifie les différences encore une fois.';
  }

  @override
  String get conflictVersionDeleted => 'Supprimé';

  @override
  String get conflictVersionEdited => 'Modifié';

  @override
  String get contactChannelLabelLabel => 'Libellé (facultatif)';

  @override
  String get contactChannelTypeEmail => 'E-mail';

  @override
  String get contactChannelTypeMessaging => 'Messagerie';

  @override
  String get contactChannelTypeMobile => 'Mobile';

  @override
  String get contactChannelTypePhone => 'Téléphone';

  @override
  String get contactChannelValueLabel => 'Numéro ou adresse';

  @override
  String get contactUsDiscordLabel => 'Discord';

  @override
  String get contactUsEmailSubject => 'Retour sur Lotti';

  @override
  String get contactUsGithubLabel => 'GitHub';

  @override
  String get contactUsLabel => 'Contacte-nous';

  @override
  String get copyAsMarkdown => 'Copier en Markdown';

  @override
  String get copyAsText => 'Copier en texte';

  @override
  String get correctionExampleCancel => 'Annuler';

  @override
  String correctionExamplePending(int seconds) {
    return 'Enregistrement de la correction dans ${seconds}s...';
  }

  @override
  String get correctionExamplesEmpty =>
      'Aucune correction capturée pour l\'instant. Modifie un élément de liste pour ajouter ton premier exemple.';

  @override
  String get correctionExamplesSectionDescription =>
      'Lorsque tu corriges manuellement des éléments de liste, ces corrections sont enregistrées ici et utilisées pour améliorer les suggestions de l\'IA.';

  @override
  String get correctionExamplesSectionTitle =>
      'Exemples de Correction de Liste';

  @override
  String correctionExamplesWarning(int count, int max) {
    return 'Tu as $count corrections. Seules les $max plus récentes seront utilisées dans les prompts IA. Pense à supprimer les exemples anciens ou redondants.';
  }

  @override
  String get coverArtChipActive => 'Couverture';

  @override
  String get coverArtChipSet => 'Définir couverture';

  @override
  String get coverArtGenerationComplete => 'Couverture prête !';

  @override
  String get coverArtGenerationDismissHint =>
      'Tu peux fermer ceci — la génération continue en arrière-plan';

  @override
  String get coverArtPasteFailed => 'Impossible de coller la couverture';

  @override
  String get coverArtPasteFromClipboard => 'Coller comme couverture';

  @override
  String get coverArtPasteFromClipboardHint =>
      'Fait de l\'image de ton presse-papiers la couverture de cette tâche.';

  @override
  String get createButton => 'Créer';

  @override
  String get createCategoryTitle => 'Créer une catégorie';

  @override
  String get createEntryLabel => 'Créer une nouvelle entrée';

  @override
  String get createEntryTitle => 'Ajouter';

  @override
  String get createEntryTriggerHintFull =>
      'Ajouter une note, une liste, une note vocale, une image et plus';

  @override
  String get customColor => 'Couleur personnalisée';

  @override
  String get dailyOsBriefingEmpty =>
      'Rien n\'est encore dû, prévu ou enregistré pour ce jour.';

  @override
  String dailyOsBriefingFailed(String reason) {
    return 'Le briefing n\'a pas pu être écrit : $reason';
  }

  @override
  String get dailyOsBriefingIntro =>
      'Où en est la journée et ce qui reste, écrit quand tu le demandes.';

  @override
  String get dailyOsBriefingNoModel =>
      'Configure un modèle pour Daily OS afin qu\'il écrive le briefing.';

  @override
  String get dailyOsBriefingOpen => 'Briefing';

  @override
  String dailyOsBriefingOutdated(String time) {
    return 'Écrit : $time. La journée a avancé.';
  }

  @override
  String get dailyOsBriefingReadAloud => 'Lire le briefing à voix haute';

  @override
  String get dailyOsBriefingTimeLabel => 'Temps';

  @override
  String get dailyOsBriefingUnreadable =>
      'La réponse du modèle ne contenait aucun briefing. Réessaie.';

  @override
  String get dailyOsBriefingWriting => 'Rédaction du briefing';

  @override
  String get dailyOsDayPlan => 'Plan du jour';

  @override
  String get dailyOsDayViewPanelHide => 'Masquer la vue du jour';

  @override
  String get dailyOsDayViewPanelShow => 'Afficher la vue du jour';

  @override
  String get dailyOsEveningPlanBannerStart => 'Planifier demain, 3 minutes';

  @override
  String get dailyOsEveningPlanBannerStartCta => 'Planifier';

  @override
  String get dailyOsEveningPlanGoalStatement =>
      'Chaque soir, le lendemain reçoit un plan : un incontournable et quelques autres tâches.';

  @override
  String get dailyOsEveningPlanGoalTitle => 'Demain est planifié';

  @override
  String get dailyOsEveningPlanSettingsDescription =>
      'Une courte discussion qui planifie le lendemain : un incontournable, quelques autres tâches et un premier pas.';

  @override
  String get dailyOsEveningPlanSettingsEnable => 'Le proposer chaque soir';

  @override
  String get dailyOsEveningPlanSettingsEnableDescription =>
      'Ajoute un objectif atteint chaque jour où tu enregistres un plan.';

  @override
  String get dailyOsEveningPlanSettingsFollow =>
      'Le proposer dès que cet objectif est atteint pour la journée';

  @override
  String get dailyOsEveningPlanSettingsReminder => 'Le proposer au plus tard à';

  @override
  String get dailyOsEveningPlanStartNow => 'Planifier demain';

  @override
  String get dailyOsEveningPlanTitle => 'Plan du soir';

  @override
  String get dailyOsNextActivityActionFailed =>
      'L’action n’a pas abouti. Ton enregistrement est toujours en sécurité — réessaie.';

  @override
  String get dailyOsNextActivityDaySummary => 'Résumé de la journée';

  @override
  String get dailyOsNextActivityDeleteDialogBody =>
      'L\'audio et sa transcription en attente sont retirés de cette journée.';

  @override
  String get dailyOsNextActivityDeleteDialogTitle =>
      'Supprimer cet enregistrement ?';

  @override
  String get dailyOsNextActivityDeleteRecording => 'Supprimer';

  @override
  String get dailyOsNextActivityEmpty =>
      'Pas encore d’enregistrement ni de check-in.';

  @override
  String get dailyOsNextActivityHandled => 'Traité';

  @override
  String dailyOsNextActivityHandledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count traités',
      one: '$count traité',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextActivityLoadFailed =>
      'Ton activité enregistrée est toujours sur cet appareil, mais elle n’a pas pu être chargée pour le moment.';

  @override
  String get dailyOsNextActivityMissingAudio =>
      'Cette entrée est conservée, mais le fichier audio n’est pas disponible sur cet appareil. Restaure le fichier, puis réessaie.';

  @override
  String get dailyOsNextActivityNeedsAttention => 'À vérifier';

  @override
  String get dailyOsNextActivityNeedsYou => 'T\'attend';

  @override
  String get dailyOsNextActivityOpenSetup => 'Configurer la transcription';

  @override
  String get dailyOsNextActivityPlanAvailable =>
      'Ton plan de journée est disponible.';

  @override
  String get dailyOsNextActivityPlanCreated => 'Plan créé';

  @override
  String get dailyOsNextActivityReady => 'Prêt à utiliser';

  @override
  String get dailyOsNextActivityRetry => 'Réessayer la transcription';

  @override
  String get dailyOsNextActivityRetryLoad => 'Recharger';

  @override
  String get dailyOsNextActivitySaved => 'Enregistré localement';

  @override
  String get dailyOsNextActivitySetupRequired =>
      'Ton enregistrement est en sécurité. Configure un modèle de transcription audio, puis réessaie.';

  @override
  String get dailyOsNextActivitySubmitted => 'Ajouté à la journée';

  @override
  String get dailyOsNextActivityTranscribing => 'Transcription en cours';

  @override
  String get dailyOsNextActivityTranscriptPending =>
      'Ton enregistrement est sauvegardé. La transcription est encore en attente.';

  @override
  String get dailyOsNextActivityUseToPlan => 'Utiliser pour créer le plan';

  @override
  String get dailyOsNextActivityUseToRefine => 'Utiliser pour ajuster';

  @override
  String get dailyOsNextActivityVoiceNote => 'Note vocale';

  @override
  String dailyOsNextActivityWaitingCount(int count) {
    return '$count en attente';
  }

  @override
  String get dailyOsNextActivityWaitingForNetwork => 'En attente de connexion';

  @override
  String dailyOsNextAgendaBudgetLeft(String duration) {
    return 'reste $duration de budget';
  }

  @override
  String dailyOsNextAgendaBudgetOver(String duration) {
    return 'budget dépassé de $duration';
  }

  @override
  String get dailyOsNextAgendaBudgetUsed => 'budget épuisé';

  @override
  String dailyOsNextAgendaCapacityOf(String capacity) {
    return 'sur $capacity';
  }

  @override
  String dailyOsNextAgendaDoneOf(int done, int total) {
    return '$done sur $total faits';
  }

  @override
  String dailyOsNextAgendaDoneRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments terminés',
      one: '1 élément terminé',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaDue => 'À échéance';

  @override
  String get dailyOsNextAgendaDueNotPlanned => 'À échéance, non planifié';

  @override
  String get dailyOsNextAgendaFocus => 'Priorité';

  @override
  String get dailyOsNextAgendaFocusClear => 'Retirer la priorité';

  @override
  String get dailyOsNextAgendaFocusDone => 'Fait';

  @override
  String get dailyOsNextAgendaFocusPick => 'Choisis la priorité du jour';

  @override
  String dailyOsNextAgendaGoalLeft(String amount, int days, String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$amount à faire aujourd’hui',
        'week': '$amount à faire cette semaine',
        'month': '$amount à faire ce mois-ci',
        'other': '$amount à faire · $days derniers jours',
      },
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextAgendaGoalReached(int days, String period, String reading) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$reading aujourd’hui',
        'week': '$reading cette semaine',
        'month': '$reading ce mois-ci',
        'other': '$reading en $days jours',
      },
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaHideDone => 'Masquer les éléments terminés';

  @override
  String dailyOsNextAgendaLeftOf(int left, int total) {
    return '$left sur $total à faire';
  }

  @override
  String get dailyOsNextAgendaNoPlanTitle => 'Pas encore de plan pour ce jour.';

  @override
  String get dailyOsNextAgendaNow => 'Maintenant';

  @override
  String get dailyOsNextAgendaPlanDone => 'Plan terminé';

  @override
  String get dailyOsNextAgendaShowAll => 'Tout';

  @override
  String get dailyOsNextAgendaShowDone => 'Afficher les éléments terminés';

  @override
  String get dailyOsNextAgendaShowLeft => 'À faire';

  @override
  String dailyOsNextAgendaSoFar(String duration) {
    return '$duration jusqu’ici';
  }

  @override
  String dailyOsNextAgendaSpent(String duration) {
    return '$duration passé';
  }

  @override
  String get dailyOsNextAgendaStateDone => 'Fait';

  @override
  String get dailyOsNextAgendaStateInProgress => 'En cours';

  @override
  String get dailyOsNextAgendaStateOpen => 'Ouvert';

  @override
  String get dailyOsNextAgendaStateOverdue => 'En retard';

  @override
  String get dailyOsNextAgendaStateUntouched => 'Aucun temps enregistré';

  @override
  String dailyOsNextAgendaTimeInAll(String duration) {
    return '$duration en tout';
  }

  @override
  String get dailyOsNextAgendaTimeNoTask => 'Hors tâche';

  @override
  String get dailyOsNextAgendaTimeSpent => 'Temps passé';

  @override
  String get dailyOsNextAgendaTimeSpentToday => 'Temps passé aujourd’hui';

  @override
  String get dailyOsNextBlockCreateEvent => 'Créer un événement';

  @override
  String get dailyOsNextBlockCreateTask => 'Créer une tâche';

  @override
  String get dailyOsNextBlockEditCategoryLabel => 'Catégorie';

  @override
  String get dailyOsNextBlockEditFailed =>
      'Impossible de mettre à jour le bloc — réessaie.';

  @override
  String get dailyOsNextBlockEditNameLabel => 'Titre';

  @override
  String get dailyOsNextBlockEditOpenEvent => 'Ouvrir l’événement';

  @override
  String get dailyOsNextBlockEditOpenTask => 'Ouvrir la tâche';

  @override
  String get dailyOsNextBlockEditSave => 'Enregistrer les modifications';

  @override
  String get dailyOsNextBlockEditSaved => 'Planning mis à jour.';

  @override
  String get dailyOsNextBlockEditTimeLabel => 'Début et fin';

  @override
  String get dailyOsNextBlockEditTitle => 'Modifier le bloc';

  @override
  String get dailyOsNextBlockEditTooltip => 'Modifier le bloc';

  @override
  String get dailyOsNextBlockEditWhyLabel => 'Pourquoi à cette heure';

  @override
  String get dailyOsNextBlockEventCreated => 'Événement créé.';

  @override
  String get dailyOsNextBlockEventCreatedNotLinked =>
      'Événement créé, mais pas lié à ce bloc.';

  @override
  String get dailyOsNextBlockEventLinked => 'Lié à l’événement.';

  @override
  String get dailyOsNextBlockEventUnlinked => 'Délié de l’événement.';

  @override
  String get dailyOsNextBlockLinked => 'Lié à la tâche.';

  @override
  String get dailyOsNextBlockLinkEvent => 'Lier à un événement';

  @override
  String get dailyOsNextBlockLinkTask => 'Lier à une tâche';

  @override
  String get dailyOsNextBlockMoveTooltip => 'Déplacer le bloc';

  @override
  String get dailyOsNextBlockRemove => 'Retirer du plan';

  @override
  String get dailyOsNextBlockRemoved => 'Retiré du plan.';

  @override
  String get dailyOsNextBlockResizeEndTooltip => 'Ajuster la fin';

  @override
  String get dailyOsNextBlockResizeStartTooltip => 'Ajuster le début';

  @override
  String get dailyOsNextBlockTaskCreated => 'Tâche créée.';

  @override
  String get dailyOsNextBlockTaskCreatedNotLinked =>
      'Tâche créée, mais pas liée à ce bloc.';

  @override
  String get dailyOsNextBlockUnlinked => 'Délié de la tâche.';

  @override
  String get dailyOsNextBlockUnlinkEvent => 'Délier l’événement';

  @override
  String get dailyOsNextBlockUnlinkTask => 'Délier la tâche';

  @override
  String dailyOsNextBriefingBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tu as $count blocs prévus.',
      one: 'Tu as un bloc prévu.',
      zero: 'Rien n\'est encore prévu.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingCapacityLabel(String breakdown) {
    return 'Temps prévu par catégorie : $breakdown';
  }

  @override
  String dailyOsNextBriefingDoneCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terminées',
      one: '$count terminée',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingDueTasks(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done tâches à échéance sur $total faites.',
      one: '$done tâche à échéance sur 1 faite.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingFocus(String title) {
    return 'Priorité : $title.';
  }

  @override
  String dailyOsNextBriefingFocusDone(String title) {
    return 'Priorité faite : $title.';
  }

  @override
  String dailyOsNextBriefingFree(String duration) {
    return 'Il te reste $duration de libre dans ta journée.';
  }

  @override
  String dailyOsNextBriefingFreeCaption(String duration) {
    return '$duration de libre';
  }

  @override
  String get dailyOsNextBriefingFullyBooked => 'Ta journée est complète.';

  @override
  String dailyOsNextBriefingGoals(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done objectifs sur $total atteints.',
      one: '$done objectif sur 1 atteint.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '1 heure',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHoursAndMinutes(String hours, String minutes) {
    return '$hours et $minutes';
  }

  @override
  String dailyOsNextBriefingLongest(String title, String duration) {
    return 'Le plus long est $title, avec $duration.';
  }

  @override
  String dailyOsNextBriefingMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingMoreCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count autres',
      one: '+$count autre',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingNext(String time, String title) {
    return 'Ensuite, à $time : $title.';
  }

  @override
  String dailyOsNextBriefingNextFocus(String time) {
    return 'Ensuite, à $time : ta priorité.';
  }

  @override
  String get dailyOsNextBriefingNoPlan =>
      'Il n\'y a pas encore de plan pour cette journée. Un petit point rapide en créera un.';

  @override
  String get dailyOsNextBriefingNothingLeft =>
      'Plus rien n\'est prévu pour aujourd\'hui.';

  @override
  String dailyOsNextBriefingOverCaption(String duration) {
    return '$duration de trop';
  }

  @override
  String dailyOsNextBriefingPlannedCaption(String duration) {
    return '$duration prévu';
  }

  @override
  String get dailyOsNextBriefingPlayTooltip => 'Écouter ta journée';

  @override
  String get dailyOsNextBriefingStopTooltip => 'Arrêter le résumé';

  @override
  String dailyOsNextBriefingTrackedCaption(String duration) {
    return '$duration enregistré';
  }

  @override
  String get dailyOsNextCaptureRecordingSavedStatus =>
      'Enregistrement sauvegardé';

  @override
  String get dailyOsNextCapturesPanelTitle => 'Captures';

  @override
  String get dailyOsNextCategoryFilterAll => 'Toutes les catégories';

  @override
  String get dailyOsNextDayAgentStatusAttention => 'Attention requise';

  @override
  String get dailyOsNextDayAgentStatusDayClosed => 'Journée clôturée';

  @override
  String get dailyOsNextDayAgentStatusWorking => 'Planification…';

  @override
  String dailyOsNextDayAgentTokensToday(int tokens) {
    return '$tokens tokens utilisés pour planifier cette journée';
  }

  @override
  String get dailyOsNextDayBack => 'Retour';

  @override
  String get dailyOsNextDayDeleteDialogBody =>
      'Les blocs préparés pour cette journée seront supprimés. Tes captures et leurs enregistrements audio restent dans ton journal.';

  @override
  String get dailyOsNextDayDeleteDialogCancel => 'Annuler';

  @override
  String get dailyOsNextDayDeleteDialogConfirm => 'Supprimer';

  @override
  String get dailyOsNextDayDeleteDialogTitle => 'Supprimer ce plan ?';

  @override
  String get dailyOsNextDayMenuDeletePlan => 'Supprimer le plan';

  @override
  String get dailyOsNextDayMenuSettings => 'Réglages Daily OS';

  @override
  String get dailyOsNextDayMoreTooltip => 'Plus';

  @override
  String dailyOsNextDayOverline(String lead, String detail) {
    return '$lead · $detail';
  }

  @override
  String get dailyOsNextDayRelationToday => 'Aujourd\'hui';

  @override
  String get dailyOsNextDayRelationTomorrow => 'Demain';

  @override
  String get dailyOsNextDayRelationYesterday => 'Hier';

  @override
  String get dailyOsNextDayTitle => 'Ta journée';

  @override
  String get dailyOsNextDayWhyChipLabel => 'Pourquoi';

  @override
  String get dailyOsNextDraftingRetry => 'Réessayer';

  @override
  String get dailyOsNextEditTitleHint => 'Modifier le titre';

  @override
  String get dailyOsNextGenericError =>
      'Une erreur est survenue. Réessaie dans un instant.';

  @override
  String dailyOsNextKnowledgeNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count observations — à valider',
      one: '1 observation — à valider',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapAfternoon => 'Après-midi';

  @override
  String get dailyOsNextMapEarlier => 'Entrée précédente';

  @override
  String get dailyOsNextMapEmpty => 'Rien n’a été enregistré ce jour-là.';

  @override
  String get dailyOsNextMapEvening => 'Soir';

  @override
  String get dailyOsNextMapHours => 'Heures de la journée';

  @override
  String get dailyOsNextMapLater => 'Entrée suivante';

  @override
  String get dailyOsNextMapMorning => 'Matin';

  @override
  String get dailyOsNextMapNoPosition => 'Aucun lieu enregistré';

  @override
  String dailyOsNextMapNoPositionBetween(String before, String after) {
    return 'Aucun lieu enregistré · entre $before et $after';
  }

  @override
  String get dailyOsNextMapOpenEntry => 'Ouvrir l’entrée';

  @override
  String get dailyOsNextMapRemovePlace => 'Supprimer le lieu';

  @override
  String get dailyOsNextMapRemovePlaceFailed =>
      'Impossible de supprimer le lieu — réessaie';

  @override
  String get dailyOsNextMapRemovePlaceMessage =>
      'L’entrée reste. Son lieu est supprimé sur tous tes appareils et ne peut pas être récupéré.';

  @override
  String dailyOsNextMapRemovePlaceOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count autres entrées de ce jour ont été faites ici et gardent leur lieu.',
      one: '1 autre entrée de ce jour a été faite ici et garde son lieu.',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapRemovePlaceTitle => 'Supprimer ce lieu ?';

  @override
  String get dailyOsNextMapRoughPosition =>
      'Seul un lieu approximatif est enregistré';

  @override
  String get dailyOsNextMapTwoFingers => 'Déplace la carte avec deux doigts';

  @override
  String get dailyOsNextMapWholeDay => 'Toute la journée';

  @override
  String get dailyOsNextPlanViewActivity => 'Activité';

  @override
  String get dailyOsNextPlanViewAgenda => 'Agenda';

  @override
  String get dailyOsNextPlanViewDay => 'Journée';

  @override
  String get dailyOsNextPlanViewMap => 'Carte';

  @override
  String get dailyOsNextRefineDiffDropped => 'Retiré';

  @override
  String get dailyOsNextRefineDiffNewTask => 'Nouvelle tâche';

  @override
  String get dailyOsNextRenameFailed => 'Impossible de renommer — réessaie.';

  @override
  String get dailyOsNextTimelineActual => 'Réel';

  @override
  String get dailyOsNextTimelineArrange => 'Organiser les blocs';

  @override
  String get dailyOsNextTimelineArrangeShort => 'Organiser';

  @override
  String get dailyOsNextTimelineBothLanes => 'Deux colonnes';

  @override
  String get dailyOsNextTimelineOneLane => 'Une colonne';

  @override
  String get dailyOsNextTimelinePlanned => 'Plan';

  @override
  String dailyOsNextTimelineSessionOf(int index, int total) {
    return 'Session $index sur $total';
  }

  @override
  String get dailyOsNextTimelineShowBoth => 'Afficher plan et réel ensemble';

  @override
  String get dailyOsNextTimelineShowPaged =>
      'Afficher plan et réel en balayage';

  @override
  String get dailyOsNextTimelineTracked => 'suivi';

  @override
  String dailyOsNextTimeSpentEarlierSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions précédentes',
      one: '1 session précédente',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextTimeSpentShowLess => 'Afficher moins';

  @override
  String dailyOsNextTimeSpentSummary(String duration, int completedCount) {
    String _temp0 = intl.Intl.pluralLogic(
      completedCount,
      locale: localeName,
      other: '$completedCount terminées',
      one: '1 terminée',
    );
    return '$duration · $_temp0';
  }

  @override
  String get dailyOsNextTimeSpentTitle => 'Aujourd\'hui jusqu\'ici';

  @override
  String get dailyOsNextWeekStripNextWeek => 'Semaine suivante';

  @override
  String get dailyOsNextWeekStripPreviousWeek => 'Semaine précédente';

  @override
  String dailyOsNextWeekStripSelectDay(String date) {
    return 'Sélectionner $date';
  }

  @override
  String dailyOsPlanCardChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changements au plan',
      one: '1 changement au plan',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardDay(String day) {
    return 'Plan pour $day';
  }

  @override
  String get dailyOsPlanCardDiscard => 'Abandonner';

  @override
  String dailyOsPlanCardDiscardChange(String title) {
    return 'Abandonner le changement de $title';
  }

  @override
  String get dailyOsPlanCardDiscarded => 'Abandonné';

  @override
  String dailyOsPlanCardFill(String range) {
    return 'Remplir $range';
  }

  @override
  String get dailyOsPlanCardKeep => 'Garder en brouillon';

  @override
  String get dailyOsPlanCardKept => 'Brouillon gardé';

  @override
  String dailyOsPlanCardLeftOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches à échéance laissées en attente',
      one: '1 tâche à échéance laissée en attente',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardNothing => 'Rien à enregistrer';

  @override
  String get dailyOsPlanCardNotSaved => 'Non enregistré';

  @override
  String dailyOsPlanCardOpenDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches à échéance n\'ont pas de créneau',
      one: '1 tâche à échéance n\'a pas de créneau',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardPutBack => 'Remettre';

  @override
  String dailyOsPlanCardPutBackNamed(String title) {
    return 'Remettre $title';
  }

  @override
  String dailyOsPlanCardRemove(String title) {
    return 'Retirer $title';
  }

  @override
  String get dailyOsPlanCardReplaced => 'Remplacé par un brouillon plus récent';

  @override
  String get dailyOsPlanCardReview => 'Revoir';

  @override
  String dailyOsPlanCardSaveBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrer $count blocs',
      one: 'Enregistrer 1 bloc',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrer $count changements',
      one: 'Enregistrer 1 changement',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blocs enregistrés',
      one: '1 bloc enregistré',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changements enregistrés',
      one: '1 changement enregistré',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveLeaveOpen(int count, int open) {
    return 'Enregistrer $count, laisser $open en attente';
  }

  @override
  String get dailyOsPlanCardTimeSuggested => 'Heure suggérée';

  @override
  String get dailyOsPlanCardToday => 'Plan du jour';

  @override
  String get dailyOsPlanCardWaiting => 'Brouillon non enregistré';

  @override
  String dailyOsPlanChangeFrom(String time) {
    return 'À partir de $time';
  }

  @override
  String dailyOsPlannerBriefingDue(int done, int total) {
    return '$done sur $total à rendre faites';
  }

  @override
  String dailyOsPlannerBriefingFirst(String time, String title) {
    return 'D\'abord à $time : $title.';
  }

  @override
  String dailyOsPlannerBriefingGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objectifs atteints',
      one: '1 objectif atteint',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingLeaving(String time) {
    return 'Départ à $time';
  }

  @override
  String dailyOsPlannerBriefingNow(String title, String time) {
    return 'Maintenant : $title, jusqu\'à $time.';
  }

  @override
  String get dailyOsPlannerChatClose => 'Fermer le chat';

  @override
  String get dailyOsPlannerChatEmpty =>
      'Dis-moi ce que cette journée doit contenir. Je prépare le plan à côté de toi et je l\'ajuste pendant qu\'on parle.';

  @override
  String get dailyOsPlannerChatFailedInactive =>
      'Le planificateur de ce jour ne tourne pas. Ouvre ses détails en haut pour le reprendre ou le supprimer.';

  @override
  String get dailyOsPlannerChatFailedNoAnswer =>
      'Le planificateur n\'a pas terminé sa réponse. Réessaie, ou demande moins à la fois.';

  @override
  String get dailyOsPlannerChatFailedNoChat =>
      'Ce jour passé n\'a pas de chat à lui, il ne peut donc pas être modifié ici.';

  @override
  String get dailyOsPlannerChatFailedNoModel =>
      'Aucun modèle d\'IA n\'est configuré pour le planificateur. Choisis-en un dans les Paramètres.';

  @override
  String get dailyOsPlannerChatHint => 'Que veux-tu accomplir ?';

  @override
  String get dailyOsPlannerChatOpen => 'Planifie';

  @override
  String get dailyOsPlannerChatProposed => 'Changements proposés';

  @override
  String get dailyOsPlannerChatReadAloud => 'Lire la réponse à voix haute';

  @override
  String get dailyOsPlannerChatSending => 'Planification…';

  @override
  String get dailyOsPlannerChatTitle => 'Planificateur';

  @override
  String dailyOsPlannerGoalAskAfter(String item, String block) {
    return 'J\'ajoute $item après $block ?';
  }

  @override
  String dailyOsPlannerGoalAskAt(String item, String time) {
    return 'J\'ajoute $item à $time ?';
  }

  @override
  String dailyOsPlannerGoalBehind(String title) {
    return '$title est en retard.';
  }

  @override
  String dailyOsPlannerGoalBehindCount(String title, String count) {
    return '$title est en retard, $count.';
  }

  @override
  String get dailyOsPlannerGoalNoRoom =>
      'Il n\'y a plus de place pour ça aujourd\'hui.';

  @override
  String dailyOsPlannerMissedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tâches prévues n\'ont aucun temps enregistré. Où les mettre ?',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerMissedOne(String title, String time) {
    return '$title était prévu à $time, et aucun temps n\'y est enregistré. Où le mettre ?';
  }

  @override
  String get dailyOsPlannerOpenerAsk =>
      'Tu as des rendez-vous fixes avant que je planifie la journée ?';

  @override
  String get dailyOsPlannerOpenerAskChange => 'Que faut-il changer ?';

  @override
  String get dailyOsPlannerOpenerAskLeaving =>
      'Dois-tu partir à une heure précise ?';

  @override
  String get dailyOsPlannerOpenerAskWithDue =>
      'Je les place en premier. Tu as des rendez-vous fixes ?';

  @override
  String dailyOsPlannerOpenerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches sont à faire ce jour-là :',
      one: 'Une tâche est à faire ce jour-là :',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerOpenerFull(String planned) {
    return 'Temps prévu : $planned. La journée est pleine.';
  }

  @override
  String dailyOsPlannerOpenerLeaving(String planned, String time) {
    return 'Temps prévu : $planned. Tu pars à $time.';
  }

  @override
  String dailyOsPlannerOpenerMore(int count) {
    return 'et $count de plus';
  }

  @override
  String dailyOsPlannerOpenerOver(String planned, String over) {
    return 'Temps prévu : $planned, soit $over de plus que ce que la journée peut contenir.';
  }

  @override
  String get dailyOsPlannerOpenerPlanIt =>
      'Pas de rendez-vous fixe, planifie ma journée';

  @override
  String dailyOsPlannerOpenerPlanned(String planned, String free) {
    return 'Temps prévu : $planned. Temps libre : $free.';
  }

  @override
  String get dailyOsPlannerReplyAddIt => 'Oui, ajoute-le';

  @override
  String get dailyOsPlannerReplyDone =>
      'Qu\'est-ce que j\'ai fait aujourd\'hui ?';

  @override
  String get dailyOsPlannerReplyLeave => 'Je dois partir à…';

  @override
  String get dailyOsPlannerReplyNotToday => 'Pas aujourd\'hui';

  @override
  String get dailyOsPlannerReplyReplan => 'Replanifie le reste de la journée';

  @override
  String get dailyOsPlannerReplyTooMuch => 'C\'est trop pour une seule journée';

  @override
  String dailyOsPlannerSayAddAfter(String item, String block) {
    return 'Ajoute $item après $block';
  }

  @override
  String dailyOsPlannerSayAddAt(String item, String time) {
    return 'Ajoute $item à $time';
  }

  @override
  String get dailyOsPlannerTaskProposalCreate => 'Créer la tâche';

  @override
  String get dailyOsPlannerTaskProposalSkip => 'Passer';

  @override
  String get dailyOsSettingsChooseModelDescription =>
      'Remplace uniquement le modèle de réflexion du planificateur.';

  @override
  String get dailyOsSettingsChooseModelTitle =>
      'Choisir un remplacement de modèle';

  @override
  String get dailyOsSettingsChooseProfileDescription =>
      'Remplace le profil d\'inférence complet pour ce planificateur.';

  @override
  String get dailyOsSettingsChooseProfileTitle => 'Choisir le profil Daily OS';

  @override
  String get dailyOsSettingsDataDisclosure =>
      'Daily OS envoie les tâches, captures, plans, préférences apprises et autres éléments de contexte de planification assemblés au fournisseur sélectionné pour traitement.';

  @override
  String get dailyOsSettingsDefaultProfileDescription =>
      'Utilisé par Daily OS sauf si l’instance du planificateur a un remplacement.';

  @override
  String get dailyOsSettingsDefaultProfileMissing => 'Choisis un profil';

  @override
  String get dailyOsSettingsDefaultRestored =>
      'Réglage Daily OS par défaut rétabli';

  @override
  String get dailyOsSettingsDirectOverrideActive =>
      'Le remplacement direct du modèle est actif.';

  @override
  String get dailyOsSettingsInferenceTitle => 'Profil d’inférence par défaut';

  @override
  String get dailyOsSettingsInstanceCurrentSetup =>
      'Configuration actuelle du planificateur';

  @override
  String get dailyOsSettingsInstanceOverrideDescription =>
      'Utilise le profil Daily OS par défaut, choisis un remplacement de profil ou remplace uniquement le modèle de réflexion de ce planificateur.';

  @override
  String get dailyOsSettingsInstanceOverrideTitle => 'Inférence Daily OS';

  @override
  String get dailyOsSettingsLocalDisclosure =>
      'Le point de terminaison sélectionné se trouve sur cet appareil.';

  @override
  String get dailyOsSettingsMapPrecise => 'Masquer les lieux imprécis';

  @override
  String get dailyOsSettingsMapPreciseDescription =>
      'Les jours avec des lieux précis, l’onglet Carte écarte ceux qui peuvent être faux de plus de 100 m. Les jours sans lieu précis les gardent tous.';

  @override
  String dailyOsSettingsModelChanged(String model) {
    return 'Daily OS utilise maintenant $model';
  }

  @override
  String get dailyOsSettingsNameNudgeAction => 'Ajouter un prénom';

  @override
  String get dailyOsSettingsNameNudgeBody =>
      'Ajouter un prénom préféré rend les points de situation plus personnels. Tu peux continuer sans le faire.';

  @override
  String get dailyOsSettingsNameNudgeTitle =>
      'Comment Daily OS doit-il t’appeler ?';

  @override
  String dailyOsSettingsProfileChanged(String profile) {
    return 'Daily OS utilise maintenant $profile';
  }

  @override
  String get dailyOsSettingsProfileOverrideActive =>
      'Remplacement de profil actif';

  @override
  String dailyOsSettingsRemoteDisclosure(String provider, String host) {
    return 'Daily OS envoie le contexte de planification assemblé à $provider sur $host pour un traitement à distance.';
  }

  @override
  String get dailyOsSettingsSetupAction => 'Configurer Daily OS';

  @override
  String get dailyOsSettingsSetupRequiredBody =>
      'Daily OS a besoin de ton choix de fournisseur avant de pouvoir traiter ton contexte de planification.';

  @override
  String get dailyOsSettingsSetupRequiredTitle =>
      'Choisis un profil d’inférence';

  @override
  String get dailyOsSettingsSubtitle =>
      'Choisis comment Daily OS s’adresse à toi et quel profil d’inférence planifie tes journées.';

  @override
  String get dailyOsSettingsTitle => 'Daily OS';

  @override
  String get dailyOsSettingsTreeSubtitle =>
      'Planification, personnalisation et fournisseur d’IA';

  @override
  String get dailyOsSettingsUseDefault =>
      'Utiliser le réglage Daily OS par défaut';

  @override
  String get dailyOsSettingsUseDefaultDescription =>
      'Suis le profil choisi dans les réglages Daily OS.';

  @override
  String get dailyOsTodayButton => 'Aujourd\'hui';

  @override
  String get dashboardActiveLabel => 'Actif';

  @override
  String get dashboardActiveSwitchDescription =>
      'Affiché dans la liste des tableaux de bord';

  @override
  String get dashboardAddChartsTitle => 'Graphiques';

  @override
  String get dashboardAddHabitButton => 'Habitudes';

  @override
  String get dashboardAddHabitTitle => 'Tableaux des habitudes';

  @override
  String get dashboardAddHealthButton => 'Santé';

  @override
  String get dashboardAddHealthTitle => 'Graphiques de santé';

  @override
  String get dashboardAddMeasurementButton => 'Mesures';

  @override
  String get dashboardAddMeasurementTitle => 'Ajouter des graphiques de mesure';

  @override
  String get dashboardAddMeasurementTooltip => 'Ajouter une mesure';

  @override
  String get dashboardAddSurveyButton => 'Questionnaires';

  @override
  String get dashboardAddSurveyTitle => 'Graphiques des questionnaires';

  @override
  String get dashboardAddWorkoutButton => 'Entraînements';

  @override
  String get dashboardAddWorkoutTitle => 'Graphiques d\'entraînement';

  @override
  String get dashboardAggregationApplyImmediately =>
      'Choisis un résumé. Les changements s\'appliquent tout de suite.';

  @override
  String get dashboardAggregationDailyAverage => 'Moyenne quotidienne';

  @override
  String get dashboardAggregationDailyMax => 'Maximum quotidien';

  @override
  String get dashboardAggregationDailyTotal => 'Total quotidien';

  @override
  String get dashboardAggregationHourlyTotal => 'Total horaire';

  @override
  String get dashboardAggregationLabel => 'Type d\'agrégation :';

  @override
  String get dashboardAggregationTitle => 'Type d\'agrégation';

  @override
  String get dashboardAvailableChartsDescription =>
      'Choisis un type, sélectionne un ou plusieurs graphiques, puis ajoute-les.';

  @override
  String get dashboardAvailableChartsTitle => 'Ajouter des graphiques par type';

  @override
  String get dashboardCategoryLabel => 'Catégorie';

  @override
  String get dashboardChartNoData => 'Aucune donnée sur cette période';

  @override
  String get dashboardConfigurationDescription =>
      'Enregistre le tableau de bord, puis copie sa configuration JSON.';

  @override
  String get dashboardConfigurationTitle => 'Exporter la configuration';

  @override
  String get dashboardCopyHint =>
      'Enregistrer et copier la configuration du tableau de bord';

  @override
  String get dashboardCopyLabel => 'Enregistrer et copier le JSON';

  @override
  String get dashboardCurrentChartsDescription =>
      'Fais glisser pour réordonner. Tu peux changer l\'agrégation des graphiques de mesure.';

  @override
  String get dashboardCurrentChartsTitle => 'Graphiques de ce tableau de bord';

  @override
  String get dashboardDeleteConfirm => 'Oui, supprimer ce tableau de bord';

  @override
  String get dashboardDeleteHint => 'Supprimer tableau de bord';

  @override
  String get dashboardDeleteQuestion =>
      'Veux-tu vraiment supprimer ce tableau de bord ?';

  @override
  String get dashboardDescriptionLabel => 'Description';

  @override
  String get dashboardEditAggregationLabel => 'Modifier l\'agrégation';

  @override
  String get dashboardHealthBloodPressure => 'Tension artérielle';

  @override
  String get dashboardHealthDiastolic => 'Diastolique';

  @override
  String get dashboardHealthSystolic => 'Systolique';

  @override
  String dashboardMeasurementAddButtonWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count graphiques',
      one: 'Ajouter 1 graphique',
    );
    return '$_temp0';
  }

  @override
  String dashboardMeasurementAggregationFor(String name) {
    return 'Mode du graphique pour $name';
  }

  @override
  String get dashboardMeasurementAggregationHelp =>
      'Sélectionne des graphiques de mesure. Ajuste le mode du graphique sur les lignes sélectionnées avant l’ajout.';

  @override
  String get dashboardNameLabel => 'Nom du tableau de bord';

  @override
  String get dashboardNoChartsAdded =>
      'Aucun graphique pour l\'instant. Ajoute-en un ci-dessous.';

  @override
  String get dashboardNoHabitsForCharts =>
      'Crée d\'abord une habitude pour ajouter des graphiques d\'habitudes.';

  @override
  String get dashboardNoMeasurablesForCharts =>
      'Crée d\'abord une mesure pour ajouter des graphiques de mesure.';

  @override
  String get dashboardNotFound => 'Tableau de bord non trouvé';

  @override
  String get dashboardPrivateLabel => 'Privé';

  @override
  String get dashboardRemoveChartLabel => 'Retirer le graphique';

  @override
  String get dashboardReorderChartLabel => 'Réordonner le graphique';

  @override
  String get dashboardTakeSurveyTooltip => 'Répondre au questionnaire';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'jugé $verdict';
  }

  @override
  String get defaultLanguage => 'Langue par défaut';

  @override
  String get deleteButton => 'Supprimer';

  @override
  String get deleteDeviceLabel => 'Retirer de la synchronisation';

  @override
  String get demoAiNudgeBody =>
      'Le monde démo contient des fournisseurs d\'IA fictifs, les actions d\'IA ne peuvent donc pas vraiment s\'exécuter ici. Connecte ton propre compte d\'IA pour utiliser une IA réelle dans la démo. Ta clé reste dans ce monde démo, sauf si tu la copies en partant.';

  @override
  String get demoAiNudgeCancel => 'Pas maintenant';

  @override
  String get demoAiNudgeConfirm => 'Configurer l\'IA réelle';

  @override
  String get demoAiNudgeTitle => 'L\'IA de la démo fait semblant';

  @override
  String get demoAiSetupSuccessBody =>
      'Ce monde démo utilise maintenant ton vrai compte d\'IA. Ta clé reste ici, sauf si tu la copies en partant.';

  @override
  String get demoAiSetupSuccessTitle => 'L\'IA réelle est active';

  @override
  String get demoBannerExit => 'Quitter';

  @override
  String get demoBannerLabel => 'Monde démo';

  @override
  String get demoBannerSubtitle => 'Ton journal reste intact';

  @override
  String get demoCopyBody =>
      'Choisis les tâches et les entrées à copier dans ton journal.';

  @override
  String get demoCopyConfirm => 'Copier et quitter';

  @override
  String get demoCopyFailedToast =>
      'La copie de ton travail de démo a échoué — tout est encore dans le monde démo, tu peux réessayer.';

  @override
  String get demoCopyProgress => 'Copie de ton travail…';

  @override
  String get demoCopySectionAiSetup => 'Configuration IA';

  @override
  String get demoCopySectionEntries => 'Entrées de journal';

  @override
  String get demoCopySectionTasks => 'Tâches';

  @override
  String get demoCopySelectAll => 'Tout sélectionner';

  @override
  String get demoCopyTitle => 'Emporter mon travail';

  @override
  String demoCopyToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments copiés dans ton journal',
      one: '1 élément copié dans ton journal',
    );
    return '$_temp0';
  }

  @override
  String get demoDeleteFailedToast =>
      'Impossible de supprimer les données démo — réessaie.';

  @override
  String get demoEnterFailedToast =>
      'Impossible d\'ouvrir le monde démo — réessaie.';

  @override
  String get demoEnteringProgress => 'Préparation du monde démo…';

  @override
  String get demoExitCandidatesError =>
      'Impossible de vérifier ton travail à copier. Tu peux quand même quitter la démo.';

  @override
  String get demoExitConfirm => 'Quitter la démo';

  @override
  String get demoExitFailedToast => 'Impossible de quitter la démo — réessaie.';

  @override
  String get demoExitSheetBody =>
      'Ton monde démo reste enregistré — tu peux revenir à tout moment.';

  @override
  String get demoExitSheetTitle => 'Quitter la démo ?';

  @override
  String get demoExitTakeWork => 'Emporter mon travail…';

  @override
  String demoMediaDownloadCount(int completed, int total) {
    return '$completed sur $total';
  }

  @override
  String get demoMediaDownloadProgress => 'Téléchargement des images de démo';

  @override
  String get demoMediaDownloadRetry =>
      'Certaines images de démo n’ont pas pu être téléchargées. Un nouvel essai aura lieu au prochain démarrage.';

  @override
  String demoMediaPromptDownload(String size) {
    return 'Télécharger ($size)';
  }

  @override
  String demoMediaPromptMessage(String size) {
    return 'La démo contient des photos d\'exemple, soit un téléchargement de $size. Tu peux l\'explorer sans elles : des aperçus flous les remplacent.';
  }

  @override
  String get demoMediaPromptSkip => 'Continuer sans photos';

  @override
  String get demoMediaPromptTitle => 'Télécharger les photos de démo ?';

  @override
  String get demoOnboardingExplore => 'Explorer avec des données d\'exemple';

  @override
  String get demoSettingsDeleteConfirm =>
      'Supprimer le monde démo et toutes ses données ?';

  @override
  String get demoSettingsDeleteTitle => 'Supprimer les données de démo';

  @override
  String get demoSettingsDeleteToast => 'Données de démo supprimées';

  @override
  String get demoSettingsExitTitle => 'Quitter la démo';

  @override
  String get demoSettingsHealthImportUnavailable =>
      'L\'import des données de santé n\'est pas disponible dans le monde démo';

  @override
  String get demoSettingsInsideSubtitle =>
      'Une colonie de manchots avec des tâches, des habitudes et des projets, et un tour de la Terre à survoler';

  @override
  String get demoSettingsRealAiActiveSubtitle =>
      'L\'IA réelle est configurée dans ce monde démo';

  @override
  String get demoSettingsRealAiSubtitle =>
      'Utilise ton propre compte d\'IA dans le monde démo';

  @override
  String get demoSettingsRealAiTitle => 'Activer l\'IA réelle dans la démo';

  @override
  String get demoSettingsResetConfirm =>
      'Réinitialiser le monde démo ? Tous tes changements y seront perdus.';

  @override
  String get demoSettingsResetTitle => 'Réinitialiser les données de démo';

  @override
  String get demoSettingsResumeTitle => 'Revenir au monde démo';

  @override
  String get demoSettingsSyncUnavailable =>
      'La synchronisation n\'est pas disponible dans le monde démo';

  @override
  String get demoSettingsTrySubtitle =>
      'Explore Lotti avec des données d\'exemple — ton journal reste intact';

  @override
  String get demoSettingsTryTitle => 'Essayer le monde démo';

  @override
  String get demoTryButton => 'Essayer la démo';

  @override
  String get designPromptGenerationCardTitle => 'Prompt de design';

  @override
  String get designSystemActionVariantTitle => 'Avec action';

  @override
  String get designSystemActivatedLabel => 'Actif';

  @override
  String get designSystemAvatarAwayLabel => 'Absent';

  @override
  String get designSystemAvatarBusyLabel => 'Occupé';

  @override
  String get designSystemAvatarConnectedLabel => 'Connecté';

  @override
  String get designSystemAvatarEnabledLabel => 'Activé';

  @override
  String get designSystemAvatarSizeMatrixTitle => 'Matrice des tailles';

  @override
  String get designSystemAvatarStatusMatrixTitle => 'Matrice des statuts';

  @override
  String get designSystemBackLabel => 'Retour';

  @override
  String get designSystemBreadcrumbCurrentLabel => 'Fil d\'Ariane';

  @override
  String get designSystemBreadcrumbDesignSystemLabel => 'Système de design';

  @override
  String get designSystemBreadcrumbHomeLabel => 'Accueil';

  @override
  String get designSystemBreadcrumbMobileLabel => 'Mobile';

  @override
  String get designSystemBreadcrumbProjectsLabel => 'Projets';

  @override
  String get designSystemBreadcrumbSampleLabel => 'Fil d\'Ariane';

  @override
  String get designSystemBreadcrumbTrailTitle => 'Chemin du fil d\'Ariane';

  @override
  String get designSystemCalendarPickerLabel => 'Sélecteur de calendrier';

  @override
  String get designSystemCalendarViewsTitle => 'Vues du calendrier';

  @override
  String get designSystemCalloutInfoSample =>
      'Un ton informatif : la bordure et l\'icône portent la couleur, le message reste bien lisible.';

  @override
  String get designSystemCaptionDescriptionSample =>
      'La suppression de tous les utilisateurs a dépublié ce projet. Ajoute des utilisateurs pour republier.';

  @override
  String get designSystemCaptionIconLeftLabel => 'Icône à gauche';

  @override
  String get designSystemCaptionIconTopLabel => 'Icône en haut';

  @override
  String get designSystemCaptionNoIconLabel => 'Sans icône';

  @override
  String get designSystemCaptionTitleSample => 'Titre';

  @override
  String get designSystemCaptionVariantsTitle => 'Variantes de caption';

  @override
  String get designSystemCaptionWithActionsLabel => 'Avec actions';

  @override
  String get designSystemCaptionWithoutActionsLabel => 'Sans actions';

  @override
  String get designSystemChatInputBusyLabel => 'En attente d’une réponse';

  @override
  String get designSystemChatInputBusySample => 'Répond…';

  @override
  String get designSystemChatInputDraftSample =>
      'Cet après-midi, de deux à cinq heures, je veux prendre le train pour Berlin et finir les diapos de lundi en route. Planifie-le pour que la déclaration d’impôts soit faite avant.';

  @override
  String get designSystemChatInputErrorLabel => 'Pas passé';

  @override
  String get designSystemChatInputErrorSample =>
      'Ça n’est pas passé. Tes mots sont toujours là.';

  @override
  String get designSystemChatInputHelperSample =>
      'Tape @ pour nommer une catégorie';

  @override
  String get designSystemChatInputHintSample => 'Demande n’importe quoi…';

  @override
  String get designSystemChatInputIdleLabel => 'Au repos';

  @override
  String get designSystemChatInputMentionDraftSample =>
      'Qu’est-ce qui est en retard dans @Tra';

  @override
  String get designSystemChatInputMentionLabel => 'Nommer une catégorie avec @';

  @override
  String get designSystemChatInputMentionWoodworking => 'Travail du bois';

  @override
  String get designSystemChatInputMentionWork => 'Travail';

  @override
  String get designSystemChatInputMentionWorkshop =>
      'Travaux d’atelier à préparer';

  @override
  String get designSystemChatInputPartialSample =>
      'Cet après-midi, de deux à cinq heures, je veux';

  @override
  String get designSystemChatInputProofreadLabel => 'Dit — relis, puis envoie';

  @override
  String get designSystemChatInputRecordingLabel => 'Enregistrement';

  @override
  String get designSystemChatInputStatesTitle => 'États du champ de discussion';

  @override
  String get designSystemChatInputTranscribingLabel => 'Transcription';

  @override
  String get designSystemCheckboxLabel => 'Case à cocher';

  @override
  String get designSystemContextMenuDeleteLabel => 'Supprimer';

  @override
  String get designSystemContextMenuVariantsTitle =>
      'Variantes de menu contextuel';

  @override
  String get designSystemCountdownVariantTitle => 'Avec compte à rebours';

  @override
  String get designSystemDateCardsTitle => 'Cartes de date';

  @override
  String get designSystemDefaultLabel => 'Par défaut';

  @override
  String get designSystemDisabledLabel => 'Désactivé';

  @override
  String get designSystemDividerLabelText => 'Libellé du séparateur';

  @override
  String get designSystemDropdownComboboxTitle => 'Liste déroulante';

  @override
  String get designSystemDropdownFieldLabel => 'Libellé';

  @override
  String get designSystemDropdownInputLabel => 'Saisie';

  @override
  String get designSystemDropdownListTitle => 'Liste déroulante';

  @override
  String get designSystemDropdownMultiselectInputLabel => 'Choisis des équipes';

  @override
  String get designSystemDropdownMultiselectTitle => 'Sélection multiple';

  @override
  String get designSystemDropdownOptionAnalytics => 'Analyse';

  @override
  String get designSystemDropdownOptionBackend => 'Serveur';

  @override
  String get designSystemDropdownOptionDesign => 'Design';

  @override
  String get designSystemDropdownOptionFrontend => 'Interface';

  @override
  String get designSystemDropdownOptionGrowth => 'Croissance';

  @override
  String get designSystemDropdownOptionMobile => 'Mobile';

  @override
  String get designSystemDropdownOptionQa => 'QA';

  @override
  String get designSystemErrorLabel => 'Erreur';

  @override
  String get designSystemFileUploadClickLabel => 'Cliquer pour téléverser';

  @override
  String get designSystemFileUploadCompleteLabel => 'Terminé';

  @override
  String get designSystemFileUploadDefaultLabel => 'Par défaut';

  @override
  String get designSystemFileUploadDragLabel => 'ou glisser-déposer';

  @override
  String get designSystemFileUploadDropZoneSectionTitle => 'Zone de dépôt';

  @override
  String get designSystemFileUploadErrorLabel => 'Erreur';

  @override
  String get designSystemFileUploadFailedText => 'Échec du téléversement';

  @override
  String get designSystemFileUploadHintText =>
      'SVG, PNG, JPG ou GIF (max. 800×400px)';

  @override
  String get designSystemFileUploadHoverLabel => 'Survol';

  @override
  String get designSystemFileUploadItemSectionTitle => 'Éléments de fichier';

  @override
  String get designSystemFileUploadRetryLabel => 'Réessayer';

  @override
  String get designSystemFileUploadUploadingLabel => 'Téléversement';

  @override
  String get designSystemFilledLabel => 'Rempli';

  @override
  String get designSystemHeaderApiDocumentationLabel => 'Documentation API';

  @override
  String get designSystemHeaderBackActionLabel => 'Retour';

  @override
  String get designSystemHeaderDesktopSectionTitle => 'Bureau';

  @override
  String get designSystemHeaderHelpActionLabel => 'Aide';

  @override
  String get designSystemHeaderMobileSectionTitle => 'Mobile';

  @override
  String get designSystemHeaderNotificationsActionLabel => 'Notifications';

  @override
  String get designSystemHeaderSearchActionLabel => 'Recherche';

  @override
  String get designSystemHorizontalLabel => 'Horizontal';

  @override
  String get designSystemHoverLabel => 'Survol';

  @override
  String get designSystemInfoLabel => 'Info';

  @override
  String get designSystemInputErrorSample => 'Ce champ est obligatoire';

  @override
  String get designSystemInputHelperSample => 'Saisis ton nom';

  @override
  String get designSystemInputHintSample => 'Espace réservé...';

  @override
  String get designSystemInputLabelSample => 'Libellé';

  @override
  String get designSystemInputVariantsTitle => 'Variantes de champ de saisie';

  @override
  String get designSystemInputWithErrorLabel => 'Avec erreur';

  @override
  String get designSystemInputWithHelperLabel => 'Avec texte d\'aide';

  @override
  String get designSystemInputWithIconsLabel => 'Avec icônes';

  @override
  String get designSystemListItemActivatedLabel => 'Activé';

  @override
  String get designSystemListItemOneLineLabel => 'Une ligne';

  @override
  String get designSystemListItemSubtitleSample => 'Sous-titre';

  @override
  String get designSystemListItemTitleSample => 'Titre';

  @override
  String get designSystemListItemTwoLinesLabel => 'Deux lignes';

  @override
  String get designSystemListItemVariantsTitle =>
      'Variantes d\'élément de liste';

  @override
  String get designSystemListItemWithDividerLabel => 'Avec séparateur';

  @override
  String get designSystemMediumLabel => 'Moyen';

  @override
  String designSystemMyDailyDurationHoursMinutesCompact(
    int hours,
    int minutes,
  ) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get designSystemNavigationCollapsedLabel => 'Replié';

  @override
  String get designSystemNavigationDailyFilterSectionTitle =>
      'Filtre quotidien';

  @override
  String get designSystemNavigationExpandedLabel => 'Déployé';

  @override
  String get designSystemNavigationFilterByBlockLabel => 'Filtrer par bloc';

  @override
  String get designSystemNavigationHikingLabel => 'Randonnée';

  @override
  String get designSystemNavigationHolidayLabel => 'Vacances';

  @override
  String get designSystemNavigationInsightsLabel => 'Aperçus';

  @override
  String get designSystemNavigationLottiTasksLabel => 'Tâches Lotti';

  @override
  String get designSystemNavigationMyDailyLabel => 'Mon quotidien';

  @override
  String get designSystemNavigationNewLabel => 'Nouveau';

  @override
  String get designSystemNavigationPlaceholderLabel => 'Espace réservé';

  @override
  String get designSystemNavigationSidebarSectionTitle =>
      'Variantes de barre latérale';

  @override
  String get designSystemNavigationSubComponentsSectionTitle =>
      'Sous-composants';

  @override
  String get designSystemNavigationTabBarSectionTitle =>
      'Variantes de barre d’onglets';

  @override
  String get designSystemPressedLabel => 'Appuyé';

  @override
  String get designSystemProgressBarChunkyLabel => 'Segmenté';

  @override
  String get designSystemProgressBarLabelAndPercentageLabel =>
      'Libellé + pourcentage';

  @override
  String get designSystemProgressBarLabelOnlyLabel => 'Libellé seul';

  @override
  String get designSystemProgressBarOffLabel => 'Désactivé';

  @override
  String get designSystemProgressBarPercentageOnlyLabel => 'Pourcentage';

  @override
  String get designSystemProgressBarQuestBarLabel => 'Barre de quête';

  @override
  String get designSystemProgressBarQuestLabel => 'Libellé de méga lot';

  @override
  String get designSystemProgressBarSampleLabel =>
      'Libellé de barre de progression';

  @override
  String get designSystemRadioButtonLabel => 'Bouton radio';

  @override
  String get designSystemScrollbarSizesTitle =>
      'Tailles de barre de défilement';

  @override
  String get designSystemSearchClearLabel => 'Effacer la recherche';

  @override
  String get designSystemSearchFilledText => 'Recherche Lotti';

  @override
  String get designSystemSearchHintLabel => 'Tape un utilisateur';

  @override
  String get designSystemSelectedLabel => 'Sélectionné';

  @override
  String get designSystemSizeScaleTitle => 'Échelle des tailles';

  @override
  String get designSystemSmallLabel => 'Petit';

  @override
  String get designSystemSpinnerPlainLabel => 'Simple';

  @override
  String get designSystemSpinnerSkeletonPulseLabel => 'Pulsation';

  @override
  String get designSystemSpinnerSkeletonsTitle => 'Squelettes';

  @override
  String get designSystemSpinnerSkeletonWaveLabel => 'Vague';

  @override
  String get designSystemSpinnerSpinnersTitle => 'Indicateurs de chargement';

  @override
  String get designSystemSpinnerTrackLabel => 'Avec piste';

  @override
  String designSystemSplitButtonDropdownSemantics(String label) {
    return 'Ouvrir les options de $label';
  }

  @override
  String get designSystemStateMatrixTitle => 'Matrice d\'états';

  @override
  String get designSystemSuccessLabel => 'Succès';

  @override
  String get designSystemTabBarTitle => 'Barre d\'onglets';

  @override
  String get designSystemTabHeaderFiltersLabel => 'Filtres';

  @override
  String get designSystemTabPendingLabel => 'En attente';

  @override
  String get designSystemTaskListBlockedLabel => 'Bloqué';

  @override
  String get designSystemTaskListDefaultLabel => 'Par défaut';

  @override
  String get designSystemTaskListHoverLabel => 'Survol';

  @override
  String get designSystemTaskListItemSectionTitle =>
      'Variantes d\'élément de liste de tâches';

  @override
  String get designSystemTaskListOnHoldLabel => 'En attente';

  @override
  String get designSystemTaskListOpenLabel => 'Ouvert';

  @override
  String get designSystemTaskListPressedLabel => 'Appuyé';

  @override
  String get designSystemTaskListSampleTime => '8:00-9:30';

  @override
  String get designSystemTaskListSampleTitle => 'Tests utilisateurs';

  @override
  String get designSystemTaskListWithDividerLabel => 'Avec séparateur';

  @override
  String get designSystemTextareaErrorSample => 'Ce champ est obligatoire';

  @override
  String get designSystemTextareaHelperSample => 'Saisis ton message ici';

  @override
  String get designSystemTextareaHintSample => 'Écris quelque chose...';

  @override
  String get designSystemTextareaLabelSample => 'Libellé';

  @override
  String get designSystemTextareaVariantsTitle => 'Variantes de textarea';

  @override
  String get designSystemTextareaWithCounterLabel => 'Avec compteur';

  @override
  String get designSystemTextareaWithErrorLabel => 'Avec erreur';

  @override
  String get designSystemTextareaWithHelperLabel => 'Avec texte d\'aide';

  @override
  String get designSystemTieredTextTitle =>
      'Texte à paliers sur trois largeurs';

  @override
  String get designSystemTimePickerFormatsTitle => 'Formats d\'heure';

  @override
  String get designSystemTimePickerTwelveHourLabel => '12 heures';

  @override
  String get designSystemTimePickerTwentyFourHourLabel => '24 heures';

  @override
  String get designSystemTitleOnlyVariantTitle => 'Variante titre seul';

  @override
  String get designSystemToastDetailsLabel => 'Détails de la notification';

  @override
  String get designSystemToggleLabel => 'Libellé du toggle';

  @override
  String get designSystemTooltipIconMessageSample =>
      'Informations utiles sur ce champ';

  @override
  String get designSystemTooltipIconVariantsTitle => 'Icône d\'info-bulle';

  @override
  String get designSystemUndoLabel => 'Annuler';

  @override
  String get designSystemVariantMatrixTitle => 'Matrice des variantes';

  @override
  String get designSystemVerticalLabel => 'Vertical';

  @override
  String get designSystemWarningLabel => 'Avertissement';

  @override
  String get designSystemWeeklyCalendarLabel => 'Calendrier hebdomadaire';

  @override
  String get designSystemWithLabelLabel => 'Avec libellé';

  @override
  String get desktopEmptyStateSelectDashboard =>
      'Sélectionne un tableau de bord pour voir les détails';

  @override
  String get desktopEmptyStateSelectProject =>
      'Sélectionne un projet pour voir les détails';

  @override
  String get desktopEmptyStateSelectTask =>
      'Sélectionne une tâche pour voir les détails';

  @override
  String deviceDeletedSuccess(String deviceName) {
    return '$deviceName retiré de la synchronisation';
  }

  @override
  String get deviceDeleteFailedGeneric =>
      'Impossible de retirer cet appareil. Vérifie ta connexion et réessaie.';

  @override
  String deviceDeleteQuestion(String deviceName) {
    return 'Supprimer $deviceName de ton compte de synchronisation ? L\'appareil sera déconnecté et devra être appairé à nouveau avant de pouvoir synchroniser.';
  }

  @override
  String get documentAskClearLine => 'Lâcher cette ligne';

  @override
  String get documentAskFailed =>
      'Ça n’a pas marché. Tes mots sont toujours dans le champ.';

  @override
  String get documentAskHint => 'Touche une ligne ou demande une modification';

  @override
  String get documentAskLineHint => 'Que faut-il changer ici ?';

  @override
  String get documentChangeHide => 'Masquer les marques';

  @override
  String documentChangeRunning(String model) {
    return '$model y travaille';
  }

  @override
  String get documentChangeSee => 'Voir la modification';

  @override
  String get documentChangeTakenBack => 'Annulée';

  @override
  String get documentChangeUndoFailed =>
      'Le document a changé depuis. Reviens plutôt en arrière dans Versions.';

  @override
  String documentChatAbout(String title) {
    return 'À propos de $title';
  }

  @override
  String get documentChatAboutTask => 'Parler plutôt de toute la tâche';

  @override
  String get documentChatOpen => 'Discussion sur ce document';

  @override
  String get documentChatOpenDocument => 'L’ouvrir';

  @override
  String documentChatWritten(String title) {
    return '« $title » est écrit.';
  }

  @override
  String get documentDecide => 'Décider';

  @override
  String get documentDecideMessage => 'Décidons ça.';

  @override
  String get documentEditBold => 'Gras';

  @override
  String get documentEditDiscard => 'Abandonner';

  @override
  String get documentEditDiscardMessage =>
      'Ce que tu as écrit depuis l’ouverture est perdu. Le document reste comme il était.';

  @override
  String get documentEditDiscardTitle => 'Abandonner tes modifications ?';

  @override
  String get documentEditDone => 'Terminer';

  @override
  String get documentEditHeading => 'Titre';

  @override
  String get documentEditList => 'Liste';

  @override
  String documentHistoryAddedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées',
      one: '1 entrée',
    );
    return 'Ajouté à partir de $_temp0';
  }

  @override
  String get documentHistoryClosed => 'Clos';

  @override
  String documentHistoryConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phrases confirmées',
      one: '1 phrase confirmée',
    );
    return '$_temp0';
  }

  @override
  String get documentHistoryFirst => 'Première version';

  @override
  String documentHistoryParagraphsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragraphes ajoutés',
      one: '1 paragraphe ajouté',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragraphes retirés',
      one: '1 paragraphe retiré',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRewritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragraphes réécrits',
      one: '1 paragraphe réécrit',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryRenamed(String title) {
    return 'Renommé en « $title »';
  }

  @override
  String documentHistoryRestored(int number) {
    return 'Retour à la v$number';
  }

  @override
  String get documentHistoryUnchanged => 'Aucun changement';

  @override
  String get documentNewNeedHint =>
      'Dis-le en une phrase : une lettre, une spécification, des notes de réunion.';

  @override
  String get documentNewNeedLabel => 'De quoi as-tu besoin ?';

  @override
  String get documentOpenQuestion => 'Question ouverte';

  @override
  String get documentProposalChooseModel => 'Choisis un modèle';

  @override
  String get documentProposalChooseSkill => 'Choisis un type';

  @override
  String documentProposalDefaultValue(String value) {
    return '$value · par défaut';
  }

  @override
  String get documentProposalDiscuss => 'En parler';

  @override
  String documentProposalDiscussMessage(String title) {
    return 'Passons « $title » en revue avant que tu l’écrives.';
  }

  @override
  String get documentProposalDismiss => 'Ignorer';

  @override
  String get documentProposalDraftSaved =>
      'Le texte est déjà écrit. Il reste à l’enregistrer dans la tâche, sans nouvel appel d’écriture.';

  @override
  String get documentProposalFailed =>
      'Le document n’a pas pu être écrit. Vérifie comment il est écrit, puis réessaie.';

  @override
  String documentProposalImageLabel(int number) {
    return 'Image $number';
  }

  @override
  String documentProposalImagesHint(int count) {
    return 'Images à montrer au modèle, jusqu\'à $count';
  }

  @override
  String documentProposalOpenQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions restent ouvertes.',
      one: 'Une question reste ouverte.',
    );
    return '$_temp0';
  }

  @override
  String get documentProposalOutcomeUnknown =>
      'La dernière tentative s’est arrêtée avant que son texte soit enregistré. L’écrire à nouveau peut de nouveau coûter de l’argent.';

  @override
  String get documentProposalSkillLabel => 'Type de document';

  @override
  String get documentProposalSourceCategoryKnowledge =>
      'Les connaissances de la catégorie';

  @override
  String get documentProposalSourceLinkedTasks => 'Ses tâches liées';

  @override
  String get documentProposalSourceProject => 'Son projet';

  @override
  String get documentProposalSourcePullRequests => 'Ses pull requests';

  @override
  String get documentProposalSourcesAlways =>
      'Cette tâche et son journal sont toujours lus.';

  @override
  String get documentProposalSourcesLabel => 'Ce qui est lu';

  @override
  String get documentProposalSuggested => 'Suggéré';

  @override
  String get documentProposalThinkingHint =>
      'Les niveaux élevés réfléchissent plus longtemps : de meilleures réponses, mais plus lentes et plus coûteuses.';

  @override
  String get documentProposalWrite => 'L’écrire';

  @override
  String get documentProposalWritten => 'Document écrit';

  @override
  String get documentReviewAdded => 'Ajouté dans cette version';

  @override
  String get documentReviewAfter => 'Après';

  @override
  String get documentReviewAskForChanges => 'Demander des modifications';

  @override
  String get documentReviewBefore => 'Avant';

  @override
  String get documentReviewClose => 'Fermer la relecture';

  @override
  String documentReviewCounts(int added, int removed, int rewritten) {
    return '$added ajoutés, $removed supprimés, $rewritten réécrits';
  }

  @override
  String documentReviewNotInVersion(int number) {
    return 'Absent de v$number';
  }

  @override
  String get documentReviewOpen => 'Voir côte à côte';

  @override
  String get documentReviewRemoved => 'Supprimé dans cette version';

  @override
  String get documentReviewRewritten => 'Réécrit dans cette version';

  @override
  String documentReviewUndo(int number) {
    return 'Restaurer v$number';
  }

  @override
  String documentSkillCopyName(String name) {
    return '$name (copie)';
  }

  @override
  String get documentSkillCreateTitle => 'Nouvelle compétence d\'écriture';

  @override
  String get documentSkillCustomizedBadge => 'Personnalisée';

  @override
  String get documentSkillDefaultCodingName => 'Spécification';

  @override
  String get documentSkillDefaultCodingWhen =>
      'Ce qu\'il faut construire, pourquoi, et à quoi on voit que c\'est terminé. Pour une personne ou un agent de code comme Claude Code ou Codex.';

  @override
  String get documentSkillDefaultEmailName => 'E-mail de suivi';

  @override
  String get documentSkillDefaultEmailWhen =>
      'Un e-mail après une réunion, un appel ou une livraison, prêt à envoyer.';

  @override
  String get documentSkillDefaultGeneralName => 'Écriture générale';

  @override
  String get documentSkillDefaultGeneralWhen =>
      'Quand tu le demandes : notes, plans, explications et brouillons.';

  @override
  String get documentSkillDefaultImageName => 'Prompt d\'image';

  @override
  String get documentSkillDefaultImageWhen =>
      'Un prompt pour un générateur d\'images IA, à partir de la tâche et de ses notes.';

  @override
  String get documentSkillDefaultMeetingName => 'Compte rendu de réunion';

  @override
  String get documentSkillDefaultMeetingWhen =>
      'Le résumé d\'une réunion ou d\'un appel : décisions, questions ouvertes et prochaines étapes.';

  @override
  String get documentSkillDefaultOnePagerName => 'One-pager';

  @override
  String get documentSkillDefaultOnePagerWhen =>
      'Une seule page qui explique la tâche à quelqu\'un qui la découvre.';

  @override
  String get documentSkillDefaultStatusName => 'Point d\'avancement';

  @override
  String get documentSkillDefaultStatusWhen =>
      'Où en est la tâche, pour quelqu\'un d\'extérieur : avancées, risques et suite.';

  @override
  String documentSkillDeleteMessage(String name) {
    return '« $name » sera supprimée. Les documents écrits avec restent tels quels.';
  }

  @override
  String get documentSkillEditTitle => 'Modifier la compétence d\'écriture';

  @override
  String get documentSkillGroupBuiltIn => 'Intégrées';

  @override
  String get documentSkillGroupOwn => 'Tes compétences';

  @override
  String get documentSkillInstructionsHelper =>
      'Comment le document est écrit. Son résumé et sa mise en forme sont ajoutés pour toi.';

  @override
  String get documentSkillInstructionsLabel => 'Instructions d\'écriture';

  @override
  String get documentSkillModelLabel => 'Modèle d\'écriture';

  @override
  String get documentSkillModelUnavailableBadge => 'Modèle indisponible';

  @override
  String get documentSkillNameLabel => 'Nom';

  @override
  String get documentSkillNameRequired => 'Donne un nom à la compétence.';

  @override
  String get documentSkillNotFound =>
      'Cette compétence d\'écriture n\'existe plus.';

  @override
  String get documentSkillProfileModelBadge => 'Modèle haut de gamme du profil';

  @override
  String get documentSkillResetConfirm => 'Rétablir';

  @override
  String documentSkillResetMessage(String name) {
    return 'Tes modifications de « $name » seront perdues. Les documents écrits avec restent tels quels.';
  }

  @override
  String get documentSkillSyncNote =>
      'Les compétences d\'écriture se synchronisent avec tes réglages d\'IA. En modifier une ne lance aucune IA.';

  @override
  String get documentSkillWhenHelper =>
      'L\'agent lit ceci pour choisir une compétence pour une demande.';

  @override
  String get documentSkillWhenLabel => 'Quand l\'utiliser';

  @override
  String get documentSkillWriteYourself => 'L\'écrire toi-même';

  @override
  String get documentVersionGoBack => 'Revenir à cette version';

  @override
  String documentVersionYouAsked(String text) {
    return 'Tu as demandé : « $text »';
  }

  @override
  String documentVersionYouChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tu as modifié $count paragraphes.',
      one: 'Tu as modifié 1 paragraphe.',
    );
    return '$_temp0';
  }

  @override
  String get documentVersionYouRenamed => 'Tu as modifié le titre.';

  @override
  String get documentWriterUnnamed => 'Le modèle';

  @override
  String get documentWritingHow => 'Comment c’est écrit';

  @override
  String documentWritingReads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'lit cette tâche et $count autres sources',
      one: 'lit cette tâche et 1 autre source',
      zero: 'lit cette tâche',
    );
    return '$_temp0';
  }

  @override
  String documentWritingRunning(String model) {
    return '$model écrit';
  }

  @override
  String documentWritingWriter(String model) {
    return '$model l’écrit';
  }

  @override
  String get doneButton => 'Terminé';

  @override
  String downloadSizeMegabytes(String megabytes) {
    return '$megabytes Mo';
  }

  @override
  String get editLinkTypeFailedMessage =>
      'Impossible de mettre à jour la relation. Réessaie.';

  @override
  String get editMenuTitle => 'Modifier';

  @override
  String get editorDiscardChanges => 'Annuler les modifications';

  @override
  String get editorInsertDivider => 'Insérer un séparateur';

  @override
  String get editorMoreFormatting => 'Plus de mise en forme';

  @override
  String get editorPlaceholder => 'Saisir des notes…';

  @override
  String get embeddingModelCheckFailed =>
      'Impossible de vérifier le modèle sur cet appareil.';

  @override
  String get embeddingModelDescription =>
      'La recherche par le sens fonctionne sur cet appareil. Télécharge le modèle une fois pour l\'utiliser.';

  @override
  String get embeddingModelDownloadAction => 'Télécharger';

  @override
  String get embeddingModelDownloadFailed =>
      'Le téléchargement n\'a pas abouti. Vérifie ta connexion et réessaie.';

  @override
  String get embeddingModelDownloading => 'Téléchargement';

  @override
  String embeddingModelDownloadSemantics(String model) {
    return 'Télécharger $model';
  }

  @override
  String get embeddingModelInstalled => 'Sur cet appareil';

  @override
  String get embeddingModelRetry => 'Réessayer';

  @override
  String get embeddingModelTerms => 'Conditions d\'utilisation de Gemma';

  @override
  String get embeddingSelectAll => 'Tout sélectionner';

  @override
  String get embeddingUnselectAll => 'Tout désélectionner';

  @override
  String get enhancedPromptFormPreconfiguredPromptDescription =>
      'Choisir parmi des modèles de prompt prédéfinis';

  @override
  String get enterCategoryName => 'Saisir le nom de la catégorie';

  @override
  String get entryActionBarAddLinkedTask =>
      'Ajouter une tâche liée à cette entrée';

  @override
  String get entryActions => 'Actions';

  @override
  String get entryLabelsActionSubtitle =>
      'Assigner des étiquettes pour organiser cette entrée';

  @override
  String get entryLabelsActionTitle => 'Étiquettes';

  @override
  String get entryLabelsEditTooltip => 'Modifier les étiquettes';

  @override
  String get entryLabelsHeaderTitle => 'Étiquettes';

  @override
  String get entryLabelsNoLabels => 'Aucune étiquette assignée';

  @override
  String get entryPlaceCredit =>
      'Noms des lieux : GeoNames, CC BY 4.0\nFrontières : Overture Maps, OpenStreetMap, ODbL';

  @override
  String get entryTypeLabelAiResponse => 'Réponse IA';

  @override
  String get entryTypeLabelCheckIn => 'Échange';

  @override
  String get entryTypeLabelChecklist => 'Liste de contrôle';

  @override
  String get entryTypeLabelChecklistItem => 'Élément de liste';

  @override
  String get entryTypeLabelDayPlan => 'Plan du jour';

  @override
  String get entryTypeLabelDocument => 'Document';

  @override
  String get entryTypeLabelHabitCompletionEntry => 'Habitude';

  @override
  String get entryTypeLabelJournalAudio => 'Audio';

  @override
  String get entryTypeLabelJournalEntry => 'Texte';

  @override
  String get entryTypeLabelJournalEvent => 'Événement';

  @override
  String get entryTypeLabelJournalImage => 'Photo';

  @override
  String get entryTypeLabelJournalVideo => 'Vidéo';

  @override
  String get entryTypeLabelListen => 'Musique';

  @override
  String get entryTypeLabelMeasurementEntry => 'Mesure';

  @override
  String get entryTypeLabelPerson => 'Personne';

  @override
  String get entryTypeLabelPullRequest => 'Pull request';

  @override
  String get entryTypeLabelQuantitativeEntry => 'Santé';

  @override
  String get entryTypeLabelSocialPost => 'Publication sur les réseaux sociaux';

  @override
  String get entryTypeLabelSurveyEntry => 'Sondage';

  @override
  String get entryTypeLabelTask => 'Tâche';

  @override
  String get entryTypeLabelWorkoutEntry => 'Entraînement';

  @override
  String get eventAgentAssignHint =>
      'Rédige un récap à partir des photos et des notes de l\'événement avec l\'IA intégrée.';

  @override
  String eventConsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Il reçoit le nom, tes notes, le lieu, qui était là et $count photos.',
      one: 'Il reçoit le nom, tes notes, le lieu, qui était là et 1 photo.',
      zero: 'Il reçoit le nom, tes notes, le lieu et qui était là.',
    );
    return '$_temp0 Cela comprend les notes vocales, les tâches et tout ce que tu ajoutes plus tard, et tes autres agents peuvent aussi le lire. Avec un modèle dans le cloud, tout part chez le fournisseur.';
  }

  @override
  String get eventConsentLater => 'Le faire lire par un agent';

  @override
  String get eventConsentNoBody =>
      'Rien d’ici ne part tout seul vers un modèle.';

  @override
  String get eventConsentNoTitle => 'Pas d’agent pour cet événement';

  @override
  String get eventConsentNotNow => 'Pas maintenant';

  @override
  String get eventConsentTitle => 'Un agent peut-il lire cet événement ?';

  @override
  String get eventConsentYes => 'Oui, il peut lire';

  @override
  String get eventNameLabel => 'Événement :';

  @override
  String get eventReportAdd => 'Ajouter';

  @override
  String get eventReportAdding => 'Modification du compte rendu…';

  @override
  String get eventReportChange => 'Modifier';

  @override
  String get eventReportChanged =>
      'Le compte rendu a changé entre-temps. Réessaie.';

  @override
  String get eventReportClose => 'Clore le compte rendu';

  @override
  String eventReportClosedOn(String date) {
    return 'Clos le $date';
  }

  @override
  String eventReportClosedOnChanged(String date) {
    return 'Clos le $date, modifié depuis';
  }

  @override
  String get eventReportCloseHint =>
      'Tu dis ainsi que le compte rendu est définitif. Tu peux encore le modifier plus tard : chaque modification reste dans l’historique, et tu le confirmes de nouveau.';

  @override
  String get eventReportConfirmClose => 'Confirmer et clore';

  @override
  String get eventReportConfirmedByYou => 'Tu as dit que c’est exact.';

  @override
  String get eventReportDeleteMessage =>
      'Le compte rendu et son historique sont supprimés sur tous les appareils. Tes enregistrements restent.';

  @override
  String get eventReportDeleteTitle => 'Supprimer ce compte rendu ?';

  @override
  String get eventReportDraft => 'Brouillon';

  @override
  String get eventReportEdit => 'Modifier le compte rendu';

  @override
  String get eventReportFailed => 'Ça n’a pas marché. Réessaie.';

  @override
  String get eventReportFromEvent => 'L’événement lui-même';

  @override
  String get eventReportGone => 'Ce compte rendu a été supprimé.';

  @override
  String get eventReportKeep => 'Garder';

  @override
  String get eventReportNoModel =>
      'Aucun modèle d’IA n’est configuré pour la catégorie de cet événement. Tu peux l’écrire toi-même.';

  @override
  String get eventReportNoSource =>
      'Rien de ce que tu as enregistré ne le dit.';

  @override
  String get eventReportNothingNew => 'Il n’y a rien de nouveau à raconter.';

  @override
  String get eventReportNudge => 'Il n’a pas encore de compte rendu définitif.';

  @override
  String get eventReportNudgeAction => 'Écrire le compte rendu';

  @override
  String get eventReportOffer =>
      'C’était comment ? Dis-le en une phrase ou en dix. Plus tu en dis, plus le compte rendu est long.';

  @override
  String eventReportPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrées ne sont pas encore ici.',
      one: '1 entrée n’est pas encore ici.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportRemove => 'Retirer';

  @override
  String get eventReportSay => 'Dire comment c’était';

  @override
  String get eventReportSayChange =>
      'Dis ce qui doit changer : plus court, quelque chose en moins ou quelque chose en plus.';

  @override
  String get eventReportSentenceTitle => 'D’où ça vient';

  @override
  String get eventReportShowClosed => 'Lire la version close';

  @override
  String get eventReportSourceGone => 'N’existe plus';

  @override
  String get eventReportTapSentence =>
      'Touche une phrase pour voir d’où elle vient.';

  @override
  String get eventReportTitle => 'Compte rendu';

  @override
  String eventReportToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count phrases à vérifier',
      one: '1 phrase à vérifier',
    );
    return '$_temp0';
  }

  @override
  String eventReportUnsourced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count phrases ne viennent de rien que tu aies enregistré. Touches-en une pour la garder, la modifier ou la retirer.',
      one: '1 phrase ne vient de rien que tu aies enregistré. Touche-la pour la garder, la modifier ou la retirer.',
    );
    return '$_temp0';
  }

  @override
  String eventReportWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count entrées privées restent à l’écart, car le compte rendu n’est pas privé.',
      one: '1 entrée privée reste à l’écart, car le compte rendu n’est pas privé.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportWrite => 'Utiliser ce que j’ai dit en dernier';

  @override
  String get eventReportWriteByHand => 'L’écrire toi-même';

  @override
  String get eventReportWriting => 'Écriture du compte rendu…';

  @override
  String get eventsAddCoverPhoto => 'Ajouter une photo de couverture';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'La catégorie de cet événement n\'a aucun profil IA qui analyse les photos ou transcrit les mémos vocaux automatiquement : ses photos et mémos vocaux ne sont pas traités d\'eux-mêmes.';

  @override
  String get eventsAutomaticInferenceOff =>
      'L\'inférence automatique est désactivée pour la catégorie de cet événement : ses photos ne seront pas analysées et ses mémos vocaux ne seront pas transcrits d\'eux-mêmes.';

  @override
  String eventsCancelledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count annulés',
      one: '1 annulé',
    );
    return '$_temp0';
  }

  @override
  String get eventsChangeCover => 'Changer la couverture';

  @override
  String get eventsDeleteEvent => 'Supprimer l\'événement';

  @override
  String get eventsEditTitleLabel => 'Modifier le titre de l’événement';

  @override
  String get eventsEmptyTitle => 'Aucun événement pour l’instant';

  @override
  String get eventsFilterAllExceptCancelled => 'Tous sauf les annulés';

  @override
  String get eventsFilterToComplete => 'Encore à terminer';

  @override
  String get eventsFilterTooltip => 'Filtrer les événements';

  @override
  String get eventsFilterWithoutFinalReport => 'Sans compte rendu définitif';

  @override
  String eventsFromPostAdded(String title) {
    return 'Ajouté à $title';
  }

  @override
  String get eventsFromPostAddFailed =>
      'La publication n’a pas pu être ajoutée';

  @override
  String get eventsFromPostAllow => 'Autoriser l’accès';

  @override
  String get eventsFromPostChooseMore => 'En choisir plus';

  @override
  String eventsFromPostChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count choisies',
      one: '1 choisie',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostFailed => 'L’événement n’a pas pu être enregistré';

  @override
  String eventsFromPostMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos n’ont pas pu être ajoutées',
      one: '1 photo n’a pas pu être ajoutée',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostNoAccess =>
      'Lotti n’a pas le droit de voir tes photos.';

  @override
  String get eventsFromPostNoPhotos => 'Aucune photo de ces jours-là.';

  @override
  String eventsFromPostOnly(String place) {
    return 'Seulement $place';
  }

  @override
  String get eventsFromPostPhotos => 'Photos de ce moment-là';

  @override
  String eventsFromPostSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enregistrer l’événement avec $count photos',
      one: 'Enregistrer l’événement avec 1 photo',
      zero: 'Enregistrer l’événement',
    );
    return '$_temp0';
  }

  @override
  String eventsFromPostSaving(int number, int total) {
    return 'Ajout de la photo $number sur $total';
  }

  @override
  String get eventsFromPostSayMore => 'En dire plus';

  @override
  String get eventsFromPostSomeAccess =>
      'Lotti ne voit que les photos que tu as autorisées.';

  @override
  String get eventsFromPostTell => 'Raconte comment c’était';

  @override
  String get eventsFromPostThatDay => 'Ce jour-là';

  @override
  String get eventsFromPostThreeDays => '± 3 jours';

  @override
  String get eventsFromPostWeek => '± 1 semaine';

  @override
  String get eventShareAddCaption => 'Ajouter la description';

  @override
  String eventShareAddPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count photos',
      one: 'Ajouter 1 photo',
    );
    return '$_temp0';
  }

  @override
  String eventShareAddTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count textes',
      one: 'Ajouter 1 texte',
    );
    return '$_temp0';
  }

  @override
  String get eventShareAfterEvent => 'Enregistré après l’événement';

  @override
  String get eventShareAll => 'Toutes';

  @override
  String get eventShareChangeSpot => 'Changer l’endroit';

  @override
  String get eventShareChooseSpot => 'Choisir l’endroit';

  @override
  String get eventShareCredit => 'Créé avec Lotti';

  @override
  String get eventShareCrop => 'Recadrer';

  @override
  String eventShareCropTo(String spot) {
    return 'Recadrer : $spot';
  }

  @override
  String get eventShareFrameBlurred =>
      'La photo n’est pas assez nette pour aller plus près.';

  @override
  String get eventShareFrameLarger => 'Agrandir';

  @override
  String get eventShareFramePhoto => 'Zoomer ou recadrer';

  @override
  String get eventShareFrameSmaller => 'Réduire';

  @override
  String get eventShareFrameTitle => 'Que faut-il voir ?';

  @override
  String eventShareGets(Object provider) {
    return '$provider reçoit tes mots, les noms des étapes et les heures. Aucune photo.';
  }

  @override
  String get eventShareHideMap => 'Masquer la carte';

  @override
  String get eventShareHidePeople => 'Ne pas dire qui était là';

  @override
  String get eventShareHideReport => 'Masquer ton compte rendu';

  @override
  String eventShareMoveBefore(String stop, String other) {
    return 'Mettre $stop avant $other';
  }

  @override
  String eventShareMoveFirst(Object stop) {
    return 'Mettre $stop au début';
  }

  @override
  String eventShareMoveLast(String stop) {
    return 'Mettre $stop à la fin';
  }

  @override
  String get eventShareNameStop => 'Donne un nom à cette étape';

  @override
  String eventShareNameStopAt(String time) {
    return 'Nom de l’étape de $time';
  }

  @override
  String get eventShareNoConnection => 'Nécessite une connexion';

  @override
  String get eventShareNone => 'Aucune';

  @override
  String get eventShareNotWritten => 'Dit ou importé';

  @override
  String eventSharePageNumber(int page, int pages) {
    return 'Page $page sur $pages';
  }

  @override
  String eventSharePageOf(int page, int pages) {
    return '$page sur $pages';
  }

  @override
  String eventSharePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get eventSharePause => 'Mettre en pause';

  @override
  String get eventSharePdf => 'PDF';

  @override
  String get eventSharePlay => 'Lire';

  @override
  String get eventSharePreview => 'Aperçu';

  @override
  String eventShareProposal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changements',
      one: '1 changement',
    );
    return '$_temp0';
  }

  @override
  String get eventShareRemoveCaption => 'Retirer la description';

  @override
  String eventShareRemovePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retirer $count photos',
      one: 'Retirer 1 photo',
    );
    return '$_temp0';
  }

  @override
  String eventShareRemoveTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retirer $count textes',
      one: 'Retirer 1 texte',
    );
    return '$_temp0';
  }

  @override
  String get eventShareReport => 'Ton compte rendu';

  @override
  String get eventShareSave => 'Enregistrer…';

  @override
  String eventShareSaved(String name) {
    return 'Enregistré : $name';
  }

  @override
  String get eventShareSayHint => 'Que faut-il changer ?';

  @override
  String get eventShareSayNoModel =>
      'Configure un modèle d’IA pour la catégorie de cet événement afin de dire ce qui doit changer.';

  @override
  String get eventShareSayNothing =>
      'Aucun changement n’en est ressorti. Dis-le autrement.';

  @override
  String get eventShareShare => 'Partager…';

  @override
  String get eventShareShowMap => 'Afficher la carte';

  @override
  String get eventShareShowPeople => 'Dire qui était là';

  @override
  String get eventShareShowReport => 'Afficher ton compte rendu';

  @override
  String eventShareSlideNumber(int page, int pages) {
    return 'Image $page sur $pages';
  }

  @override
  String get eventShareStory => 'Story';

  @override
  String get eventShareThinking => 'Réflexion en cours…';

  @override
  String get eventShareTitle => 'Partager le résumé';

  @override
  String get eventShareWhichPhoto => 'Quelle photo ?';

  @override
  String get eventShareWholePhoto => 'Afficher la photo entière';

  @override
  String eventShareWith(String people) {
    return 'avec $people';
  }

  @override
  String get eventShareZoomIn => 'Zoomer';

  @override
  String eventShareZoomInOn(String spot) {
    return 'Zoomer : $spot';
  }

  @override
  String eventsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dans $days jours',
      one: 'Demain',
      zero: 'Aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get eventsIntensityClear => 'Nettement';

  @override
  String get eventsIntensityDeep => 'Profondément';

  @override
  String get eventsIntensityLight => 'Légèrement';

  @override
  String get eventsIntensityQuestion => 'Avec quelle force l’as-tu ressenti ?';

  @override
  String get eventsLanguageLabel => 'Langue';

  @override
  String eventsMetricPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String eventsMetricTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches',
      one: '1 tâche',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewEvent => 'Nouvel événement';

  @override
  String get eventsNoResults => 'Aucun événement correspondant';

  @override
  String get eventsNoveltyDifferent => 'Un peu différent';

  @override
  String get eventsNoveltyFirstTime => 'Première fois';

  @override
  String get eventsNoveltyQuestion => 'C\'était nouveau à quel point ?';

  @override
  String get eventsNoveltyRoutine => 'Routine';

  @override
  String get eventsPageTitle => 'Événements';

  @override
  String get eventsPeopleAdd => 'Ajouter des personnes';

  @override
  String get eventsPeopleEdit => 'Modifier les personnes';

  @override
  String get eventsPeoplePickerTitle => 'Qui était là ?';

  @override
  String get eventsPeopleSaveFailed =>
      'Impossible d\'enregistrer qui était là.';

  @override
  String get eventsPeopleSection => 'Personnes';

  @override
  String get eventsPhotoAnalysisOpen => 'Ouvrir l\'analyse de la photo';

  @override
  String get eventsPhotoAnalysisOpenEntry => 'Ouvrir la photo';

  @override
  String get eventsPhotoAnalysisTitle => 'Ce que montre la photo';

  @override
  String eventsPhotoPosition(int index, int count) {
    return 'Photo $index sur $count';
  }

  @override
  String get eventsPhotosSection => 'Photos';

  @override
  String get eventsPhotoTilesTooltip => 'Vignettes avec photo';

  @override
  String get eventsPlacesNoneDuringEvent =>
      'Aucun lieu n\'a été enregistré entre le début et la fin de l\'événement.';

  @override
  String get eventsPlacesSection => 'Lieux';

  @override
  String get eventsPlacesShowAll => 'Afficher toutes les entrées liées';

  @override
  String get eventsProjectAdd => 'Ajouter à un projet';

  @override
  String get eventsProjectEdit => 'Changer de projet';

  @override
  String get eventsProjectSaveFailed =>
      'Impossible de changer le projet de cet événement.';

  @override
  String eventsRatingStarLabel(int starIndex, int totalStars) {
    return 'Attribue $starIndex étoiles sur $totalStars';
  }

  @override
  String get eventsRecapAwaitingContent =>
      'Ajoute une photo ou une note et le récap apparaîtra ici.';

  @override
  String get eventsRecapUnavailable => 'Impossible de charger le récap.';

  @override
  String get eventsSearchHint => 'Rechercher des événements';

  @override
  String get eventsSectionUpcoming => 'À venir';

  @override
  String get eventsStatusCancelled => 'Annulé';

  @override
  String get eventsStatusCompleted => 'Terminé';

  @override
  String get eventsStatusMissed => 'Manqué';

  @override
  String get eventsStatusOngoing => 'En cours';

  @override
  String get eventsStatusPickerTitle => 'Statut';

  @override
  String get eventsStatusPlanned => 'Planifié';

  @override
  String get eventsStatusPostponed => 'Reporté';

  @override
  String get eventsStatusRescheduled => 'Reprogrammé';

  @override
  String get eventsStatusTentative => 'Provisoire';

  @override
  String get eventsSummaryTitle => 'Résumé';

  @override
  String get eventsTasksSection => 'Tâches';

  @override
  String get eventsTimelineEmpty =>
      'Ajoute des photos, des notes ou un mémo vocal';

  @override
  String get eventsTimelineNote => 'Note';

  @override
  String get eventsTimelinePhoto => 'Photo';

  @override
  String get eventsTimelineSection => 'Chronologie';

  @override
  String get eventsTimelineTimeRecording => 'Temps enregistré';

  @override
  String get eventsTitleHint => 'Titre de l\'événement';

  @override
  String get eventsVoiceNote => 'Note vocale';

  @override
  String get favoriteLabel => 'Favori';

  @override
  String get fileMenuNewEllipsis => 'Nouveau...';

  @override
  String get fileMenuNewEntry => 'Nouvelle entrée';

  @override
  String get fileMenuNewScreenshot => 'Capture d\'écran';

  @override
  String get fileMenuNewTask => 'Tâche';

  @override
  String get fileMenuTitle => 'Fichier';

  @override
  String get filterSelectionNoMatches => 'Aucun résultat';

  @override
  String get frontChatActionFailed => 'Ça n\'a pas marché. Réessaie.';

  @override
  String frontChatArchivedRow(int count) {
    return 'Chats archivés · $count';
  }

  @override
  String get frontChatArchivedToast => 'Chat archivé.';

  @override
  String frontChatCategoryChip(String name) {
    return 'Catégorie de ce chat : $name';
  }

  @override
  String get frontChatCategoryEverything => 'Tout';

  @override
  String get frontChatCategorySheetBody =>
      'Désormais, les réponses de ce chat s\'appuient uniquement sur cette catégorie.';

  @override
  String get frontChatCategorySheetMention =>
      'Taper @ dans un message restreint seulement cette question-là.';

  @override
  String get frontChatCategorySheetTitle => 'Chat dans une catégorie';

  @override
  String get frontChatCompanionShow => 'Afficher le compagnon';

  @override
  String get frontChatDeleteExplanation =>
      'Supprimer ce chat ? Ses messages sont masqués sur tous les appareils, pas effacés. Ce que tu as classé à partir de ce chat reste où il est.';

  @override
  String get frontChatDraftNext => 'Brouillon suivant';

  @override
  String frontChatDraftPage(int page, int count) {
    return '$page/$count';
  }

  @override
  String frontChatDraftPageLabel(int page, int count) {
    return 'Brouillon $page sur $count';
  }

  @override
  String get frontChatDraftPrevious => 'Brouillon précédent';

  @override
  String get frontChatDrawerClose => 'Fermer les chats';

  @override
  String get frontChatEmpty =>
      'Demande une tâche, un objectif, un projet ou une personne, ou raconte ce qui s’est passé. Le bon agent répond, et rien n’est rangé tant que tu ne touches pas.';

  @override
  String get frontChatFailedAuthentication =>
      'Ton fournisseur d\'IA a refusé sa clé API. Vérifie-la dans les Paramètres.';

  @override
  String get frontChatFailedNetwork =>
      'Impossible de joindre ton fournisseur d\'IA. Vérifie ta connexion, puis réessaie.';

  @override
  String get frontChatFailedNoAnswer =>
      'Le compagnon n\'a pas terminé sa réponse. Réessaie, ou formule-le autrement.';

  @override
  String get frontChatFailedNoModel =>
      'Aucun modèle d\'IA n\'est configuré pour le compagnon. Choisis-en un dans les Paramètres.';

  @override
  String get frontChatFailedProvider =>
      'Ton fournisseur d\'IA a répondu par une erreur. Réessaie dans un instant.';

  @override
  String get frontChatFailedRateLimit =>
      'Ton fournisseur d\'IA limite les requêtes en ce moment. Attends un instant, puis réessaie.';

  @override
  String get frontChatFailedTimeout =>
      'Ton fournisseur d\'IA a mis trop de temps à répondre. Réessaie.';

  @override
  String frontChatInboxChip(int count) {
    return 'Boîte de réception $count';
  }

  @override
  String get frontChatInboxEmpty => 'Rien ne t’attend.';

  @override
  String get frontChatInboxTitle => 'Boîte de réception';

  @override
  String get frontChatMessageActions => 'Actions du message';

  @override
  String get frontChatMessageBusy => 'Encore en cours';

  @override
  String get frontChatMessageBusyHint =>
      'Arrête d’abord le compagnon pour modifier le message.';

  @override
  String get frontChatMessageCopied => 'Message copié';

  @override
  String get frontChatMessageCopy => 'Copier';

  @override
  String get frontChatMessageEdit => 'Modifier';

  @override
  String frontChatMessageSentAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get frontChatMessageStopped => 'Arrêté';

  @override
  String get frontChatNoChats =>
      'Pas encore de chat. Pose une question pour en commencer un.';

  @override
  String get frontChatNoMatchingChats => 'Aucun titre de chat ne correspond.';

  @override
  String get frontChatOlder => 'Plus anciens';

  @override
  String get frontChatOpen => 'Demander au compagnon';

  @override
  String get frontChatPlaceholder => 'Demande ce que tu veux…';

  @override
  String frontChatPlaceholderScoped(String category) {
    return 'Pose une question sur $category…';
  }

  @override
  String get frontChatPrevious7Days => '7 derniers jours';

  @override
  String frontChatProfileChanged(String profile) {
    return 'Le compagnon utilise maintenant $profile';
  }

  @override
  String get frontChatProfileFollowsDefault =>
      'Le compagnon suit maintenant le profil par défaut des Paramètres';

  @override
  String get frontChatProfileMenuItem => 'Profil d\'IA';

  @override
  String get frontChatProfileUseDefault => 'Par défaut des Paramètres';

  @override
  String get frontChatReplayAnswer => 'Redis-le';

  @override
  String get frontChatResponding => 'Recherche de qui sait…';

  @override
  String get frontChatRowMenuHint => 'Actions du chat';

  @override
  String get frontChatSearchChats => 'Rechercher dans les chats';

  @override
  String get frontChatSpokenAnswers => 'Réponses à voix haute';

  @override
  String get frontChatStarterDueToday =>
      'Qu\'est-ce qui arrive à échéance aujourd\'hui ?';

  @override
  String get frontChatStarterOverdue => 'Qu\'est-ce qui est en retard ?';

  @override
  String get frontChatStarterThisWeek =>
      'Sur quoi ai-je travaillé cette semaine ?';

  @override
  String get frontChatTitle => 'Compagnon';

  @override
  String get frontChatYesterday => 'Hier';

  @override
  String frontDayPlanMore(int count) {
    return '$count de plus';
  }

  @override
  String get frontDoorActionFailed => 'Ça n’est pas passé.';

  @override
  String get frontDoorAnswerHidden =>
      'Masqué : cela s’appuie sur quelque chose que tu ne peux plus voir.';

  @override
  String frontDoorAttribution(String owner) {
    return 'De $owner';
  }

  @override
  String frontDoorAwaitingReply(String owner) {
    return '$owner répond encore…';
  }

  @override
  String get frontDoorChangeDay => 'Modifier aujourd\'hui';

  @override
  String get frontDoorCoverRequested => 'couverture demandée';

  @override
  String get frontDoorDayPlanned => 'Plan du jour modifié';

  @override
  String get frontDoorDayProposal => 'Modifier le plan du jour ?';

  @override
  String get frontDoorDeclined => 'Non classé';

  @override
  String get frontDoorEventCreated => 'Transformé en événement';

  @override
  String frontDoorFailed(String owner) {
    return 'Impossible de demander à $owner.';
  }

  @override
  String get frontDoorFile => 'Classer';

  @override
  String frontDoorFiledUnder(String owner) {
    return 'Classé sous $owner';
  }

  @override
  String get frontDoorFromJournal => 'Tiré de ton journal';

  @override
  String get frontDoorInbox => 'Où ranger ça ?';

  @override
  String get frontDoorInboxInstead => 'Où ranger ça, alors ?';

  @override
  String get frontDoorIncomplete => 'peut être incomplet';

  @override
  String frontDoorInferenceUnavailable(String owner) {
    return '$owner n’a pas de configuration IA fonctionnelle.';
  }

  @override
  String get frontDoorJournalUnavailable =>
      'Aucune configuration IA ne peut répondre à partir de ton journal.';

  @override
  String get frontDoorKindGoal => 'l’objectif';

  @override
  String get frontDoorKindOther => 'ceci';

  @override
  String get frontDoorKindPerson => 'la personne';

  @override
  String get frontDoorKindProject => 'le projet';

  @override
  String get frontDoorKindTask => 'la tâche';

  @override
  String get frontDoorLeaveIt => 'Laisser, rien n\'est créé';

  @override
  String get frontDoorLeft => 'Laissé ici dans le fil';

  @override
  String get frontDoorMakeEvent => 'En faire un événement';

  @override
  String get frontDoorMakeEventHint =>
      'Un événement provisoire intitulé avec tes mots';

  @override
  String get frontDoorMakePrompt => 'Tâche avec une spécification';

  @override
  String get frontDoorMakePromptHint =>
      'Une tâche et une spécification tirées de tes mots';

  @override
  String get frontDoorMakeTask => 'En faire une tâche';

  @override
  String get frontDoorMakeTaskHint =>
      'Une tâche tirée de tes mots, après quelques choix';

  @override
  String get frontDoorNewProject => 'Nouveau projet…';

  @override
  String get frontDoorNewProjectHint => 'Ouvre un nouveau projet avec tes mots';

  @override
  String frontDoorNoAgent(String owner) {
    return '$owner n’a pas encore d’agent à interroger.';
  }

  @override
  String get frontDoorNoDoor => 'Nulle part où porter cela pour l’instant.';

  @override
  String get frontDoorNotThis => 'Ailleurs';

  @override
  String get frontDoorOpen => 'Ouvrir';

  @override
  String get frontDoorProjectCreated => 'Transformé en projet';

  @override
  String get frontDoorPromptRequested => 'spécification demandée';

  @override
  String frontDoorProposal(String owner) {
    return 'Classer sous $owner ?';
  }

  @override
  String get frontDoorSavedAsNote => 'Enregistré comme note';

  @override
  String get frontDoorSaveNote => 'Enregistrer comme note';

  @override
  String get frontDoorSaveNoteHint => 'Garde tes mots tels quels';

  @override
  String get frontDoorSearchingJournal => 'Recherche dans ton journal…';

  @override
  String get frontDoorSources => 'Sources';

  @override
  String get frontDoorStartGoal => 'Lancer un objectif…';

  @override
  String get frontDoorStartGoalHint =>
      'Ouvre l\'assistant d\'objectif avec tes mots';

  @override
  String get frontDoorSuggested => 'Suggéré';

  @override
  String get frontDoorSummaryBased => 'd’après des résumés';

  @override
  String get frontDoorTaskCreated => 'Transformé en tâche';

  @override
  String get frontDoorTryAgain => 'Réessayer';

  @override
  String get frontDoorUndo => 'Annuler';

  @override
  String frontDoorUnfiled(String owner) {
    return 'Retiré de $owner. Classer à nouveau ?';
  }

  @override
  String frontDoorWalking(String owner) {
    return 'Question à $owner…';
  }

  @override
  String frontDueSectionOverdueAndThrough(String date) {
    return 'En retard et échéance d’ici le $date';
  }

  @override
  String get frontDueSectionOverdueAndToday =>
      'En retard et échéance aujourd’hui';

  @override
  String frontDueSectionThrough(String date) {
    return 'Échéance d’ici le $date';
  }

  @override
  String get frontLoggedTimeExpand => 'Agrandir le graphique';

  @override
  String get frontPreviewCoverDrawing => 'Création de la couverture…';

  @override
  String get frontPreviewCoverFailed => 'La couverture n\'a pas pu être créée';

  @override
  String get frontPreviewPromptFailed =>
      'La spécification n\'a pas pu être rédigée';

  @override
  String get frontPreviewPromptToReview =>
      'La spécification attend ta vérification dans la tâche';

  @override
  String get frontPreviewPromptWriting => 'Rédaction de la spécification…';

  @override
  String get frontPullRequestsLinesAdded => 'Lignes ajoutées';

  @override
  String get frontPullRequestsLinesDeleted => 'Lignes supprimées';

  @override
  String get frontTaskActions => 'Actions sur la tâche';

  @override
  String get frontTaskChangeStatus => 'Changer le statut…';

  @override
  String get frontTaskCreatedSpoken =>
      'Voilà, mon chou, j\'ai créé cette tâche.';

  @override
  String get frontTaskMoveToProject => 'Déplacer vers un projet…';

  @override
  String get frontTaskReschedule => 'Replanifier…';

  @override
  String get frontTaskSetupAsk =>
      'Voilà ce que j’ai compris. Tu veux changer quelque chose ?';

  @override
  String get frontTaskSetupAskPlain =>
      'Tu veux régler quelque chose avant que je la crée ?';

  @override
  String get frontTaskSetupCover => 'Couverture';

  @override
  String get frontTaskSetupCoverGenerate => 'Générer une couverture';

  @override
  String get frontTaskSetupCreate => 'Créer la tâche';

  @override
  String get frontTaskSetupNoCover => 'Pas de couverture';

  @override
  String get frontTaskSetupPickDate => 'Choisir une date…';

  @override
  String get frontTaskSetupToday => 'Aujourd’hui';

  @override
  String get frontTaskSetupTomorrow => 'Demain';

  @override
  String get geminiThinkingModeHighDescription =>
      'Raisonnement le plus poussé ; peut augmenter la latence et le coût.';

  @override
  String get geminiThinkingModeHighLabel => 'Élevé';

  @override
  String get geminiThinkingModeLowDescription =>
      'Raisonnement faible pour des prompts quotidiens rapides.';

  @override
  String get geminiThinkingModeLowLabel => 'Faible';

  @override
  String get geminiThinkingModeMediumDescription =>
      'Raisonnement équilibré pour des réponses plus soignées.';

  @override
  String get geminiThinkingModeMediumLabel => 'Moyen';

  @override
  String get geminiThinkingModeMinimalDescription =>
      'Réglage le plus rapide ; Gemini peut quand même réfléchir brièvement sur les prompts complexes.';

  @override
  String get geminiThinkingModeMinimalLabel => 'Minimal';

  @override
  String get generateCoverArt => 'Générer une couverture';

  @override
  String get generateCoverArtSubtitle =>
      'Créer une image à partir de la description vocale';

  @override
  String githubAlsoLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Liée aussi à $count autres tâches',
      one: 'Liée aussi à une autre tâche',
    );
    return '$_temp0';
  }

  @override
  String githubAlsoLinkedTo(String title) {
    return 'Liée aussi à « $title »';
  }

  @override
  String get githubChangeOwed =>
      'Enregistré sur cet appareil. L\'envoi à tes autres appareils n\'a pas encore pu se faire ; Lotti réessaiera à son prochain démarrage.';

  @override
  String get githubCheckOtherDevices => 'Vérifier mes autres appareils';

  @override
  String githubChecksFailing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vérifications en échec',
      one: '1 vérification en échec',
    );
    return '$_temp0';
  }

  @override
  String get githubChecksHidden =>
      'CI peut-être incomplète : le jeton ne peut pas lire les vérifications';

  @override
  String get githubChecksPassing => 'Vérifications réussies';

  @override
  String githubChecksProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed vérifications sur $total terminées',
      one: '$completed vérification sur 1 terminée',
    );
    return '$_temp0';
  }

  @override
  String get githubConnectButton => 'Connecter';

  @override
  String githubConnectedAs(String login) {
    return 'Connecté en tant que @$login';
  }

  @override
  String githubConnectedToast(String login) {
    return 'Connecté à GitHub en tant que @$login';
  }

  @override
  String get githubConnectSaveFailed =>
      'GitHub l\'a accepté, mais Lotti n\'a pas pu l\'enregistrer dans le trousseau. Réessaie.';

  @override
  String get githubConnectSaveFailedTitle => 'Jeton non enregistré';

  @override
  String get githubCreateTokenButton => 'Créer un jeton sur GitHub';

  @override
  String get githubCreateTokenOpenFailed =>
      'Crée le jeton sur github.com sous Settings → Developer settings → Personal access tokens.';

  @override
  String get githubCreateTokenOpenFailedTitle =>
      'Ton navigateur ne s\'est pas ouvert';

  @override
  String get githubDescriptionHeading => 'Description';

  @override
  String get githubDisconnectButton => 'Déconnecter';

  @override
  String get githubDisconnectedToast => 'Déconnecté de GitHub';

  @override
  String get githubDisconnectFailed =>
      'Cet appareil n\'a pas pu supprimer le jeton. Réessaie.';

  @override
  String get githubDisconnectFailedTitle => 'Jeton non supprimé';

  @override
  String get githubFailureForbidden =>
      'Le jeton n\'a pas le droit de lire ceci. Vérifie ses autorisations.';

  @override
  String get githubFailureInvalidResponse =>
      'GitHub a envoyé une réponse que Lotti n\'a pas pu lire.';

  @override
  String get githubFailureNotFound =>
      'Introuvable, ou ton jeton ne voit pas ce dépôt.';

  @override
  String get githubFailureNoToken =>
      'Ajoute d\'abord ton jeton GitHub dans Paramètres → Paramètres avancés → GitHub.';

  @override
  String get githubFailureOffline =>
      'Impossible de joindre GitHub. Vérifie ta connexion.';

  @override
  String githubFailureRateLimited(String time) {
    return 'La limite de requêtes de GitHub est atteinte. Lotti réessaiera après $time.';
  }

  @override
  String get githubFailureRateLimitedLater =>
      'La limite de requêtes de GitHub est atteinte. Réessaie plus tard.';

  @override
  String get githubFailureServer =>
      'GitHub a rencontré un problème. Réessaie plus tard.';

  @override
  String get githubFailureUnauthorized =>
      'GitHub a refusé le jeton. Il a peut-être expiré ou été révoqué.';

  @override
  String get githubImageActions => 'Actions sur l\'image';

  @override
  String get githubImageAdded => 'Image ajoutée à la tâche';

  @override
  String get githubImageAddFailed =>
      'L\'image n\'a pas pu être ajoutée à la tâche.';

  @override
  String get githubImageAddToTask => 'Ajouter à la tâche';

  @override
  String githubImageLoading(String host) {
    return 'Chargement de l\'image depuis $host';
  }

  @override
  String githubImageUnavailable(String host) {
    return 'Impossible de charger l\'image depuis $host';
  }

  @override
  String get githubImageViewFullSize => 'Voir en taille réelle';

  @override
  String get githubLinkAlreadyLinked =>
      'Cette pull request est déjà liée à cette tâche.';

  @override
  String get githubLinkButton => 'Lier';

  @override
  String githubLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Cette pull request est déjà liée à $count autres tâches. La lier aussi à cette tâche ?',
      one: 'Cette pull request est déjà liée à une autre tâche. La lier aussi à cette tâche ?',
    );
    return '$_temp0';
  }

  @override
  String githubLinkedElsewhereNamed(String title) {
    return 'Cette pull request est déjà liée à « $title ». La lier aussi à cette tâche ?';
  }

  @override
  String get githubLinkElsewhereDecline => 'Ne pas lier';

  @override
  String get githubLinkHereToo => 'Lier ici aussi';

  @override
  String get githubLinkNotAPullRequest => 'Ce n\'est pas une pull request.';

  @override
  String get githubLinkNotGitHub => 'Ce n\'est pas un lien vers github.com.';

  @override
  String get githubLinkNotStored =>
      'Le lien n\'a pas pu être enregistré. Réessaie.';

  @override
  String get githubLinkPullRequestTitle => 'Lier une pull request';

  @override
  String get githubLinkUrlHint =>
      'https://github.com/proprietaire/depot/pull/123';

  @override
  String get githubLinkUrlLabel => 'URL ou proprietaire/depot#123';

  @override
  String get githubMergeBehind => 'En retard sur la branche de base';

  @override
  String get githubMergeBlocked => 'Bloquée par les règles de branche';

  @override
  String get githubMergeConflicts => 'Conflits de fusion';

  @override
  String get githubNoDescription =>
      'Cette pull request n\'a pas de description.';

  @override
  String get githubNoSummaryYet => 'Pas encore résumée.';

  @override
  String get githubNoTokenFromOtherDevices =>
      'Aucun jeton n\'est encore arrivé de tes autres appareils. Sur un appareil qui en a un, utilise « Envoyer à mes autres appareils ».';

  @override
  String get githubNotRefreshed => 'Actualisation impossible';

  @override
  String get githubNotRefreshedYet => 'Pas encore actualisée';

  @override
  String get githubOpenOnGitHub => 'Ouvrir sur GitHub';

  @override
  String githubPickerEmpty(String repository) {
    return 'Aucune pull request ouverte de $repository ne reste à lier.';
  }

  @override
  String get githubPickerLinking => 'Liaison de la pull request';

  @override
  String get githubPickerLoading => 'Chargement des pull requests ouvertes';

  @override
  String get githubPickerNoRepository =>
      'Attribue un dépôt GitHub à la catégorie de cette tâche pour choisir parmi ses pull requests ouvertes.';

  @override
  String githubPickerOpenIn(String repository) {
    return 'Ou choisis-en une dans $repository';
  }

  @override
  String get githubPullRequestActions => 'Actions de la pull request';

  @override
  String githubPullRequestSize(int additions, int deletions) {
    return '$additions lignes ajoutées, $deletions supprimées';
  }

  @override
  String get githubPullRequestsTitle => 'Pull requests';

  @override
  String get githubRefreshingPullRequest => 'Actualisation de la pull request';

  @override
  String get githubRefreshPullRequest => 'Actualiser la pull request';

  @override
  String get githubRepositoryHelper =>
      'proprietaire/depot, ou le lien du dépôt sur github.com';

  @override
  String get githubRepositoryHint => 'proprietaire/depot';

  @override
  String get githubRepositoryInvalid =>
      'Ce n\'est pas un dépôt GitHub. Écris proprietaire/depot.';

  @override
  String get githubRepositoryLabel => 'Dépôt';

  @override
  String get githubRepositorySectionDescription =>
      'Le dépôt utilisé par les tâches de cette catégorie. Lorsque tu lies une pull request à l\'une d\'elles, tu peux choisir parmi les pull requests ouvertes de ce dépôt.';

  @override
  String get githubRepositorySectionTitle => 'GitHub';

  @override
  String get githubReviewApproved => 'Approuvée';

  @override
  String get githubReviewChangesRequested => 'Modifications demandées';

  @override
  String get githubReviewPending => 'Revue demandée';

  @override
  String get githubSendFailed =>
      'Impossible de l\'envoyer à tes autres appareils. Réessaie.';

  @override
  String get githubSendToOtherDevices => 'Envoyer à mes autres appareils';

  @override
  String get githubSentToOtherDevices =>
      'Envoyé. Tes autres appareils le récupéreront à la prochaine synchronisation.';

  @override
  String get githubStatusClosed => 'Fermée';

  @override
  String get githubStatusDraft => 'Brouillon';

  @override
  String get githubStatusMerged => 'Fusionnée';

  @override
  String get githubStatusOpen => 'Ouverte';

  @override
  String get githubSummarize => 'Résumer';

  @override
  String get githubSummarizeAgain => 'Résumer à nouveau';

  @override
  String get githubSummarizing => 'Rédaction du résumé';

  @override
  String get githubSummaryAutomaticOff =>
      'Les résumés automatiques sont désactivés pour la catégorie de cette tâche. Touche Résumer pour en rédiger un.';

  @override
  String get githubSummaryBusy => 'Un résumé est déjà en cours de rédaction.';

  @override
  String get githubSummaryFailed =>
      'Le résumé n\'a pas pu être rédigé. Réessaie.';

  @override
  String get githubSummaryHeading => 'En bref';

  @override
  String get githubSummaryNoModel =>
      'Aucun modèle n\'est configuré pour l\'agent de cette tâche, donc rien ne peut rédiger le résumé.';

  @override
  String get githubSummaryOnNextRefresh =>
      'Un résumé sera rédigé à la prochaine actualisation de cette pull request, ou résume-la maintenant.';

  @override
  String get githubTokenChecksCaveat =>
      'Les checks CI des dépôts privés peuvent être incomplets : GitHub ne donne à ces jetons aucun accès aux check runs.';

  @override
  String get githubTokenHide => 'Masquer le jeton';

  @override
  String get githubTokenIntro =>
      'Lotti lit les pull requests que tu lies à tes tâches avec un jeton en lecture seule de ton compte GitHub. Crée-le sur GitHub — les autorisations sont déjà remplies —, choisis tes dépôts, puis colle le jeton ici.';

  @override
  String get githubTokenLabel => 'Jeton d\'accès personnel';

  @override
  String get githubTokenPrivacy =>
      'Le jeton se synchronise chiffré de bout en bout avec tes autres appareils. Lotti ne l\'utilise que pour les requêtes vers api.github.com.';

  @override
  String get githubTokenShow => 'Afficher le jeton';

  @override
  String get githubTrackPullRequests => 'Suivi des pull requests';

  @override
  String get githubTrackPullRequestsHint =>
      'Ajoute une section pour les pull requests qui réalisent cette tâche.';

  @override
  String get githubUnlinkPullRequest => 'Délier la pull request';

  @override
  String get goalAddMenuTitle => 'Ajouter à cet objectif';

  @override
  String get goalAddWriteCheckIn => 'Écrire un point';

  @override
  String get goalAssessmentHistoryTitle => 'Réflexions quotidiennes';

  @override
  String get goalAssessmentImproving => 'En progrès';

  @override
  String get goalAssessmentMeasuredReadOnly =>
      'Mesuré par Lotti — cette partie n\'est pas modifiable.';

  @override
  String get goalAssessmentMeasuredTitle => 'Ce que Lotti a mesuré';

  @override
  String get goalAssessmentMet => 'Atteint';

  @override
  String get goalAssessmentMissed => 'Manqué';

  @override
  String get goalAssessmentMixed => 'Mitigé';

  @override
  String get goalAssessmentNote => 'Remarque (facultatif)';

  @override
  String get goalAssessmentPerDimension =>
      'Évaluer les dimensions individuelles (facultatif)';

  @override
  String get goalAssessmentRecorded => 'Enregistré';

  @override
  String goalAssessmentRecordFor(String dayName) {
    return 'Record pour $dayName';
  }

  @override
  String get goalAssessmentReflectToday => 'Réfléchir à aujourd’hui';

  @override
  String goalAssessmentSpecVersion(int version) {
    return 'Objectif v$version appliqué';
  }

  @override
  String goalAssessmentSuggestedProvenance(String agentName) {
    return '$agentName a suggéré cette évaluation, que tu as acceptée';
  }

  @override
  String get goalAssessmentSuggestedProvenanceGeneric =>
      'Ton agent d’objectif a suggéré cette évaluation, que tu as acceptée';

  @override
  String get goalAssessmentSuggestionHint =>
      'Suggéré d\'après les mesures — change-le si tu n\'es pas d\'accord.';

  @override
  String get goalAssessmentUserProvenance => 'Évalué par toi';

  @override
  String get goalAssessmentVerdictTitle => 'Comment s\'est passée la journée ?';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent % de l’objectif';
  }

  @override
  String goalBannerHiddenFromBar(String countdown) {
    return 'Masquée de la barre de bannières · de retour dans $countdown';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Bannière d’objectif pour $goalTitle';
  }

  @override
  String goalBufferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de marge',
      one: '1 jour de marge',
      zero: 'La marge expire aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String get goalCharterAdd => 'Écrire sur cet objectif';

  @override
  String get goalCharterHint =>
      'À quoi sert cet objectif, qu’est-ce qui compte pour toi, et comment ton coach doit t’accompagner ? Par exemple : pose-moi une question guidée chaque matin.';

  @override
  String get goalCharterOverBudget =>
      'Ton coach ne peut lire que la première partie. Raccourcis ou regroupe des entrées pour que tout soit lu.';

  @override
  String get goalCharterRecord => 'Parler de cet objectif';

  @override
  String get goalCharterRecordingKept =>
      'Impossible de l\'ajouter à cet objectif. Ton enregistrement est sauvegardé dans le journal.';

  @override
  String get goalCharterSaveFailed => 'L\'enregistrement a échoué. Réessaie.';

  @override
  String get goalCharterTitle => 'À propos de cet objectif';

  @override
  String get goalChartSevenDayAverage => 'Moyenne sur 7 jours';

  @override
  String get goalChartStepsDaily => 'Pas';

  @override
  String get goalChartStepsPerDay => 'Pas par jour';

  @override
  String goalChatEmpty(String agentName) {
    return 'Commence une conversation avec $agentName.';
  }

  @override
  String get goalChatFailed => 'Ce message n\'est pas parti.';

  @override
  String get goalChatHistoryError =>
      'Impossible de charger cette conversation pour le moment.';

  @override
  String goalChatMessageFooter(Object author, Object time) {
    return '$author à $time';
  }

  @override
  String goalChatMessageSemantics(String author, String time, String message) {
    return '$author, $time : $message';
  }

  @override
  String get goalChatPageTitle => 'Conversation';

  @override
  String goalChatPlaceholder(String agentName) {
    return 'Parle à $agentName…';
  }

  @override
  String goalChatResponding(String agentName) {
    return '$agentName répond…';
  }

  @override
  String goalChatTalkTo(String agentName) {
    return 'Parler à $agentName';
  }

  @override
  String get goalChatTalkToAgent => 'Parler à l\'agent';

  @override
  String get goalChatTalkToCoach => 'Parler à ton coach';

  @override
  String get goalChatYou => 'Toi';

  @override
  String get goalCheckInAddTime => 'Ajouter du temps';

  @override
  String get goalCheckInAddVoiceNote => 'Ajouter une note vocale';

  @override
  String get goalCheckInClose => 'Fermer';

  @override
  String get goalCheckInDayAction => 'Déplacer';

  @override
  String get goalCheckInDayChange => 'Changer le jour dont parle ce point';

  @override
  String get goalCheckInDayRecorded => 'Le jour de l\'enregistrement';

  @override
  String get goalCheckInDayTitle => 'Quel jour ?';

  @override
  String goalCheckInDimensionsRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dimensions évaluées',
      one: '1 dimension évaluée',
    );
    return '$_temp0';
  }

  @override
  String get goalCheckInDiscardDraft => 'Supprimer le brouillon';

  @override
  String get goalCheckInDraftLocal =>
      'À la fermeture, le brouillon reste sur cet appareil.';

  @override
  String get goalCheckInDraftRestored => 'Brouillon restauré';

  @override
  String get goalCheckInHideTimer => 'Masquer le chrono';

  @override
  String get goalCheckInKindNote => 'Note';

  @override
  String get goalCheckInKindReflection => 'Bilan quotidien';

  @override
  String get goalCheckInKindVoice => 'Point vocal';

  @override
  String goalCheckInMinutes(int count) {
    return '$count min';
  }

  @override
  String get goalCheckInNoteKeptSeparate => 'Gardé séparé de ta note écrite';

  @override
  String goalCheckInRecordedOn(String date, String time) {
    return 'Enregistré le $date, $time';
  }

  @override
  String get goalCheckInRecorderBusyBody =>
      'Arrête-le ici et il sera enregistré là où il a commencé. Tu pourras ensuite parler.';

  @override
  String get goalCheckInSave => 'Enregistrer le point';

  @override
  String get goalCheckInsEmptyInvitation =>
      'Dis à ton coach ce qui se passe vraiment — trente secondes, avec tes mots, dès que ça vaut la peine.';

  @override
  String get goalCheckInSessionEdit => 'Modifier le temps';

  @override
  String get goalCheckInSessionPause => 'Pause';

  @override
  String goalCheckInSessionPaused(String elapsed) {
    return 'En pause · $elapsed';
  }

  @override
  String get goalCheckInSessionResume => 'Reprendre';

  @override
  String goalCheckInSessionRunning(String elapsed) {
    return 'Réflexion en cours · $elapsed';
  }

  @override
  String get goalCheckInShowTimer => 'Afficher le chrono';

  @override
  String get goalCheckInsLoadFailed => 'Tes points n’ont pas pu être chargés.';

  @override
  String get goalCheckInsSeeAll => 'Voir tous les points';

  @override
  String get goalCheckInsTitle => 'Points';

  @override
  String goalCheckInsTitleWithCount(int count) {
    return 'Points · $count';
  }

  @override
  String get goalCheckInStopRunning => 'Arrêter cet enregistrement';

  @override
  String get goalCheckInTimeQuickPickHint =>
      'Combien de temps t\'a pris ce point ?';

  @override
  String goalCheckInTimeSemanticsLabel(String label) {
    return 'Temps passé : $label';
  }

  @override
  String get goalCheckInTimeSpentTitle => 'Temps passé';

  @override
  String goalCheckInTimeSpentValue(String label) {
    return 'Temps passé · $label';
  }

  @override
  String get goalCheckInTranscriptionOff =>
      'Les mises à jour automatiques sont désactivées pour cet objectif, donc ton point n\'a pas été transcrit. Touche Réessayer pour le transcrire maintenant.';

  @override
  String get goalCheckInUnderAMinute => '< 1 min';

  @override
  String get goalCheckInWritePlaceholder => 'Que se passe-t-il ?';

  @override
  String goalCoachBehind(String title, int done, int target) {
    return '$title est en retard : $done sur $target.';
  }

  @override
  String goalCoachNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count objectifs ont besoin de toi aujourd\'hui.',
      one: 'Un objectif a besoin de toi aujourd\'hui.',
    );
    return '$_temp0';
  }

  @override
  String get goalCoachNothingToday => 'Rien n\'a besoin de toi aujourd\'hui.';

  @override
  String get goalCoachPlayAloud => 'Écouter à voix haute';

  @override
  String get goalCoachTitle => 'Ton coach';

  @override
  String get goalCoachTodayDone => 'Voilà, aujourd\'hui est fait.';

  @override
  String get goalCoarseHealthBehind => 'En retard';

  @override
  String get goalCoarseHealthNotEnoughData => 'Trop peu de données';

  @override
  String get goalCompositeLastSevenDays => '7 derniers jours';

  @override
  String goalCompositeProgressSummary(
    int metCount,
    int dimensionCount,
    int requiredCount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      requiredCount,
      locale: localeName,
      other: '$requiredCount requises',
      one: '1 requise',
    );
    return 'Hier : $metCount sur $dimensionCount dimensions · $_temp0.';
  }

  @override
  String get goalCompositeProgressTitle => 'Tout l\'objectif';

  @override
  String get goalCreateFailed =>
      'L’enregistrement de l’objectif a échoué — réessaie.';

  @override
  String get goalCreateHabitCountLabel => 'Fois par 7 jours (par habitude)';

  @override
  String get goalCreateHabitCountRange =>
      'Le nombre doit être compris entre 1 et 7.';

  @override
  String get goalCreateHabitsLabel => 'Habitudes à suivre';

  @override
  String get goalCreateHabitsLoadFailed =>
      'Impossible de charger tes habitudes pour le moment — réessaie dans un instant.';

  @override
  String get goalCreateNameLabel => 'Nom';

  @override
  String get goalCreateSaveButton => 'Créer l’objectif';

  @override
  String get goalCreateStatementLabel => 'Énoncé de l’objectif';

  @override
  String get goalCreateStepsTargetLabel => 'Pas moyens par jour';

  @override
  String get goalCreateTypeHabits => 'Routine d’habitudes';

  @override
  String get goalCreateTypeSteps => 'Pas quotidiens (semaine glissante)';

  @override
  String get goalCreateValidationMissing =>
      'Donne un nom à l’objectif et au moins un critère.';

  @override
  String goalDayCheckInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String goalDaysActionsSummary(int met, int total) {
    return 'Hier : $met sur $total faites.';
  }

  @override
  String goalDaysToRecover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count journées réussies nécessaires pour revenir sur la bonne voie',
      one: '1 journée réussie nécessaire pour revenir sur la bonne voie',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteConfirmButton => 'Supprimer l’objectif';

  @override
  String get goalDeleteDialogContent =>
      'Cela retire l’objectif et son coach de ta liste sur tous tes appareils. C’est irréversible.';

  @override
  String get goalDeleteDialogTitle => 'Supprimer cet objectif ?';

  @override
  String get goalDeleteMenuItem => 'Supprimer l’objectif';

  @override
  String goalDetailAlsoInGoal(String goals) {
    return 'Aussi dans $goals';
  }

  @override
  String get goalDetailCompletionRateTitle => 'Taux de réussite de l’objectif';

  @override
  String get goalDetailGoalDaysTitle => 'Jours de l\'objectif';

  @override
  String get goalDetailHealthUnavailable =>
      'Impossible de charger l\'état de cet objectif pour le moment.';

  @override
  String get goalDetailNoReport =>
      'Pas encore de rapport. Ton coach en écrira un au premier changement qui compte.';

  @override
  String get goalDetailNotFound => 'Cet objectif n’existe plus.';

  @override
  String goalDetailReadAsOf(String ago) {
    return 'mis à jour $ago';
  }

  @override
  String get goalDetailSayingTitle => 'Ce que dit ton agent';

  @override
  String get goalDetailSignalsTitle => 'Mesures';

  @override
  String get goalDetailStatementLabel => 'Ton objectif';

  @override
  String get goalDetailThisWeekTitle => 'Cette semaine';

  @override
  String get goalDetailTimelineTitle => 'Interactions';

  @override
  String get goalDetailUpdateFailed => 'La dernière mise à jour a échoué';

  @override
  String goalDetailUpdateFailedWithReason(String reason) {
    return 'La dernière mise à jour a échoué — $reason';
  }

  @override
  String get goalDetailWatchingSignals =>
      'Ton coach ne voit que ce qui est listé ici.';

  @override
  String get goalDetailWatchingTitle => 'Suit';

  @override
  String get goalDimensionCategoryTimeSource => 'Temps de catégorie suivi';

  @override
  String get goalDimensionCheckInTimeSource => 'Temps passé sur les points';

  @override
  String goalDimensionHabitReading(int currentCount, int targetCount) {
    return '$currentCount de $targetCount cette fenêtre';
  }

  @override
  String goalDimensionHabitReadingOverTarget(
    int currentCount,
    int targetCount,
  ) {
    return '$currentCount cette fenêtre · objectif $targetCount';
  }

  @override
  String goalDimensionHabitReadingOverTargetWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount · objectif $targetCount · $window';
  }

  @override
  String goalDimensionHabitReadingWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount sur $targetCount · $window';
  }

  @override
  String get goalDimensionHabitSource => 'Achèvements d\'habitudes';

  @override
  String get goalDimensionHealthSource => 'Données de santé';

  @override
  String get goalDimensionLabelTimeSource => 'Temps suivi par libellé';

  @override
  String get goalDimensionMeasurableSource => 'Ta mesure';

  @override
  String goalDimensionMetricReading(String currentValue, String targetValue) {
    return '$currentValue sur $targetValue';
  }

  @override
  String goalDimensionMetricReadingWithUnit(
    String currentValue,
    String targetValue,
    String unitName,
  ) {
    return '$currentValue sur $targetValue $unitName';
  }

  @override
  String get goalDimensionNeedsAttentionStatus => 'A besoin d\'attention';

  @override
  String get goalDimensionNoDataNote =>
      'Il n\'y a pas encore suffisamment de données pour juger cette dimension.';

  @override
  String get goalDimensionOnTargetTodayStatus => 'Dans la cible aujourd’hui';

  @override
  String get goalDimensionOnTrackStatus => 'En bonne voie';

  @override
  String get goalDimensionRecordedByAgent =>
      'Dit par toi et enregistré après ton approbation.';

  @override
  String goalDimensionRecordedByAgentDetails(
    String agentName,
    String recordedAt,
  ) {
    return 'Dit par toi, enregistré par $agentName, $recordedAt';
  }

  @override
  String goalDimensionRollingAverageRow(String name) {
    return '$name · moyenne sur 7 jours';
  }

  @override
  String goalDominantIssueBadge(Object dimensionName) {
    return '$dimensionName a besoin d\'attention';
  }

  @override
  String get goalEarlierDayAction => 'Jour précédent';

  @override
  String goalEarlierDayMarked(String day) {
    return 'Marqué comme fait pour $day';
  }

  @override
  String get goalEarlierDaysTitle => 'Marquer un jour précédent comme fait';

  @override
  String get goalFormAddDimension => 'Ajouter une dimension';

  @override
  String get goalFormAddSignal => 'Ajouter quelque chose à suivre';

  @override
  String get goalFormBloodPressureSource =>
      'Systolique et diastolique · mmHg · moyenne sur 7 jours';

  @override
  String get goalFormBriefingLanguageAutomatic => 'Automatique';

  @override
  String goalFormBriefingLanguageAutomaticNamed(String language) {
    return 'Automatique · $language';
  }

  @override
  String get goalFormBriefingLanguageHelper =>
      'La langue dans laquelle j’écris tes briefings. Automatique suit ton journal.';

  @override
  String get goalFormBriefingLanguageLabel => 'Langue des briefings';

  @override
  String goalFormBriefingLanguageSuggestion(String language) {
    return 'Ton journal est maintenant en $language.';
  }

  @override
  String goalFormBriefingLanguageUse(String language) {
    return 'Utiliser $language';
  }

  @override
  String goalFormCalendarWeekNote(String habits) {
    return 'Compté du lundi au dimanche : $habits.';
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
        '1': 'heure',
        'other': 'heures',
      },
    );
    return '$categoryName : $direction $target $_temp0 sur 7 jours glissants';
  }

  @override
  String get goalFormCategoryTimeSource =>
      'Temps suivi · heures sur 7 jours glissants';

  @override
  String get goalFormCategoryTimeTarget => 'Heures sur 7 jours glissants';

  @override
  String get goalFormCheckInMinutesPerDay => 'Minutes par jour';

  @override
  String get goalFormCheckInMinutesPerWeek => 'Minutes par semaine';

  @override
  String get goalFormCheckInsAreSubstanceSubtitle =>
      'Pas seulement au fait que tu as fait le point.';

  @override
  String get goalFormCheckInsAreSubstanceTitle =>
      'Je réponds à ce que tu me racontes';

  @override
  String goalFormCheckInTimeCadence(num minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min de points par jour';
  }

  @override
  String get goalFormCheckInTimeSignal =>
      'minutes passées sur les points de cet objectif';

  @override
  String get goalFormCheckInTimeTitle => 'Temps des points';

  @override
  String get goalFormChooseHabit => 'Choisir une habitude existante';

  @override
  String get goalFormCompositeAll => 'Toutes dimensions';

  @override
  String get goalFormCompositeAllHint =>
      'Le plus strict : chaque dimension doit être respectée.';

  @override
  String get goalFormCompositeAny => 'N\'importe quelle dimension';

  @override
  String get goalFormCompositeAnyHint =>
      'La plus souple — une dimension atteinte suffit.';

  @override
  String goalFormCompositeAtLeast(int requiredCount, int dimensionCount) {
    return 'Au moins $requiredCount sur $dimensionCount';
  }

  @override
  String get goalFormCompositeAtLeastHint =>
      'Choisis combien de dimensions doivent être atteintes.';

  @override
  String get goalFormCompositeRule => 'Comment cet objectif se réalise';

  @override
  String get goalFormConfirmTitle => 'Voici ton coach';

  @override
  String get goalFormContinue => 'Continuer';

  @override
  String get goalFormCostHonesty =>
      'Utilise ton fournisseur d’IA configuré. Tu peux voir à tout moment ce que ça a coûté sur la page de cet objectif.';

  @override
  String get goalFormDecreaseTarget => 'Réduire l’objectif hebdomadaire';

  @override
  String get goalFormDefaultPersonaName => 'Juno';

  @override
  String get goalFormDiastolicTarget => 'Diastolique (mmHg)';

  @override
  String get goalFormDirectionAtLeast => 'Au moins';

  @override
  String get goalFormDirectionAtMost => 'Au maximum';

  @override
  String get goalFormDiscardChangesMessage =>
      'Abandonner tes modifications de cet objectif ? La version enregistrée reste telle quelle.';

  @override
  String get goalFormEditTitle => 'Modifier l’objectif';

  @override
  String goalFormEditVersion(int version) {
    return 'Cela lance la version $version. Ton historique est conservé.';
  }

  @override
  String get goalFormExampleGym => 'aller à la salle deux fois par semaine';

  @override
  String get goalFormExampleHealth => 'garder ma tension sous contrôle';

  @override
  String get goalFormExampleRead => 'lire avant de dormir';

  @override
  String get goalFormExampleWalk => 'marcher davantage';

  @override
  String get goalFormFooter =>
      'Tu peux renommer, réajuster, mettre en pause ou supprimer cet objectif à tout moment.';

  @override
  String get goalFormGenericIntentionWords =>
      'et,constant,constante,régulier,régulière,quotidien,quotidienne,jour,jours,chaque,objectif,habitude,mois,mensuel,mensuelle,par,routine,temps,fois,semaine,hebdomadaire,semaines,année,annuel,an,ans,années';

  @override
  String get goalFormGoalNameLabel => 'Nom de l\'objectif';

  @override
  String get goalFormGoalSectionTitle => 'Ton objectif';

  @override
  String goalFormHabitCadence(String habit, int count) {
    return '$habit ($count des 7 derniers jours)';
  }

  @override
  String get goalFormHabitSignal => 'compte quand tu coches l’habitude';

  @override
  String get goalFormHealthBloodPressureDiastolic =>
      'Tension artérielle diastolique';

  @override
  String get goalFormHealthBloodPressureSystolic =>
      'Tension artérielle systolique';

  @override
  String goalFormHealthCadence(
    String healthName,
    String direction,
    String target,
    String unitName,
  ) {
    return '$healthName : moyenne sur 7 jours $direction $target $unitName';
  }

  @override
  String get goalFormHealthData => 'Données de santé';

  @override
  String get goalFormHealthReadingsSignal => 'utilise tes valeurs mesurées';

  @override
  String goalFormHealthSource(String unitName) {
    return 'Données de santé · $unitName · moyenne sur 7 jours';
  }

  @override
  String goalFormHealthTarget(String unitName) {
    return 'Objectif ($unitName)';
  }

  @override
  String get goalFormHealthWeight => 'Poids';

  @override
  String get goalFormIncreaseTarget => 'Augmenter l’objectif hebdomadaire';

  @override
  String get goalFormIntentionHelper =>
      'Dis-le à ta façon — c’est ainsi que ton coach en parlera.';

  @override
  String get goalFormIntentionHint =>
      'Aller à la salle deux fois par semaine et continuer mes exercices du matin.';

  @override
  String get goalFormIntentionPrompt => 'Vers quoi veux-tu avancer ?';

  @override
  String goalFormLabelTimeCadence(
    String labelName,
    String direction,
    String target,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      target,
      {
        '1': 'heure',
        'other': 'heures',
      },
    );
    return '$labelName : $direction $target $_temp0 par jour';
  }

  @override
  String get goalFormLabelTimeSource =>
      'Temps suivi avec ce libellé · heures par jour';

  @override
  String get goalFormLabelTimeTarget => 'Heures par jour';

  @override
  String get goalFormMappingIntro =>
      'Choisis ce qui compte et indique les valeurs qui correspondent à ton objectif.';

  @override
  String get goalFormMappingTitle => 'Voici ce que je peux observer';

  @override
  String goalFormMeasurableCadence(String measurableName, String target) {
    return '$measurableName : $target par semaine glissante';
  }

  @override
  String goalFormMeasurableSource(String unitName) {
    return 'Ta mesure · $unitName';
  }

  @override
  String get goalFormMeasurementVerbs =>
      'mesurer,mesure,mesures,mesuré,suivre,suivi,suivis,noter,note,notes,noté,enregistrer,enregistre,enregistré,contrôler,contrôle,contrôlé,vérifier,vérifie,vérifié,surveiller,surveille,surveillé,relever,relevé,mesurée,mesurées,suivie,suivies,notée,notées,enregistrée,enregistrées,contrôlée,contrôlées,vérifiée,vérifiées,surveillée,surveillées,relevée,relevées,relevés,mesurés,notés,enregistrés,contrôlés,vérifiés,surveillés';

  @override
  String get goalFormNoHabits =>
      'Aucune habitude active n’est encore disponible.';

  @override
  String get goalFormOpenHabits => 'Créer d’abord une habitude';

  @override
  String get goalFormPersonaLabel => 'Nom de ton coach';

  @override
  String get goalFormPreservedCriteriaSummary =>
      'Ce qui est suivi et le calendrier seront conservés à l’identique.';

  @override
  String goalFormProgress(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get goalFormRefusalBody =>
      'Ajoute quelque chose à suivre : une habitude, une mesure ou le temps passé à faire le point.';

  @override
  String get goalFormRefusalTitle => 'Comment veux-tu suivre tes progrès ?';

  @override
  String goalFormRestatement(String signals) {
    return 'Je suivrai $signals.';
  }

  @override
  String get goalFormRollingNote =>
      'Les objectifs hebdomadaires comptent aujourd’hui et les 6 jours précédents.';

  @override
  String get goalFormRollingNoteOthers =>
      'Les autres objectifs hebdomadaires comptent aujourd’hui et les 6 jours précédents.';

  @override
  String get goalFormSaveChanges => 'Enregistrer la nouvelle version';

  @override
  String get goalFormStatementInWordsLabel => 'Avec tes mots';

  @override
  String get goalFormStatementLabel => 'Ton objectif, avec tes mots';

  @override
  String goalFormStepsCadence(String target) {
    return '$target pas par jour en moyenne sur 7 jours';
  }

  @override
  String get goalFormStepsDailyTarget => 'Objectif quotidien';

  @override
  String get goalFormStepsSignal => 'comptage automatique des pas';

  @override
  String get goalFormSuggestedSignals => 'Suggérés';

  @override
  String get goalFormSystolicTarget => 'Systolique (mmHg)';

  @override
  String get goalFormUnsupportedCriteria =>
      'Cet objectif utilise une association que cet éditeur ne peut pas modifier sans risque. Tu peux tout de même renommer l’objectif, son intention et son coach.';

  @override
  String get goalFormValidationIdentity =>
      'Donne un nom à l’objectif et à son agent.';

  @override
  String get goalFormValidationIntention =>
      'Décris d’abord ce vers quoi tu veux avancer.';

  @override
  String get goalFormValidationMapping =>
      'Choisis au moins une chose que ton coach peut vraiment voir.';

  @override
  String get goalFormValidationPersona => 'Donne un nom à ton coach.';

  @override
  String get goalFormValidationTarget => 'Définis un objectif pour continuer.';

  @override
  String get goalFormValidationTitle => 'Donne un nom à ton objectif.';

  @override
  String goalFormWeeklyTarget(int count) {
    return '$count×/semaine';
  }

  @override
  String get goalFormYourMeasurables => 'Tes mesures';

  @override
  String get goalHabitAdd => 'Ajouter une habitude';

  @override
  String get goalHabitCheckOffAction => 'Marquer fait';

  @override
  String goalHabitCheckOffSuggestion(String dimension) {
    return '$dimension enregistré aujourd\'hui — cocher cette habitude ?';
  }

  @override
  String get goalHabitChecksOff => 'Cochée par';

  @override
  String get goalHabitDays => 'Jours déjà faits';

  @override
  String goalHabitDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours déjà faits',
      one: '1 jour déjà fait',
    );
    return '$_temp0';
  }

  @override
  String get goalHabitDaysEarlier => 'Voir les jours précédents';

  @override
  String get goalHabitDaysHelp =>
      'Touche un jour pour l’ajouter ou l’enlever. Les jours déjà enregistrés ne changent pas.';

  @override
  String goalHabitDaysSaid(String words) {
    return 'Déduit de « $words ». Vérifie, s’il te plaît.';
  }

  @override
  String goalHabitDoneProposalSummary(String title, String day) {
    return 'Marquer comme fait : $title, $day';
  }

  @override
  String get goalHabitEveryDay => 'Tous les jours';

  @override
  String get goalHabitExisting => 'Déjà dans tes habitudes';

  @override
  String get goalHabitMakeNew => 'Créer une nouvelle habitude';

  @override
  String goalHabitMatchDone(int count) {
    return 'Faite $count des 28 derniers jours';
  }

  @override
  String goalHabitMayBe(String name) {
    return 'Tu l’as peut-être déjà : $name';
  }

  @override
  String get goalHabitMayExist => 'Tu l’as peut-être déjà';

  @override
  String get goalHabitName => 'Ce que tu fais';

  @override
  String get goalHabitPickSignals => 'Choisir des mesures';

  @override
  String get goalHabitReview => 'Vérifier et modifier';

  @override
  String get goalHabitTitle => 'Habitude';

  @override
  String get goalHealthTrendDown => 'En baisse';

  @override
  String get goalHealthTrendFlat => 'Stable';

  @override
  String get goalHealthTrendUp => 'En hausse';

  @override
  String goalHomeCatchUp(String name) {
    return 'À rattraper aujourd\'hui : $name';
  }

  @override
  String goalHomeCountDays(int done, int target, int days) {
    return '$done sur $target en $days jours';
  }

  @override
  String goalHomeCountMonth(int done, int target) {
    return '$done sur $target ce mois-ci';
  }

  @override
  String goalHomeCountWeek(int done, int target) {
    return '$done sur $target cette semaine';
  }

  @override
  String get goalHomeGroupAnyDay => 'N\'importe quel jour cette semaine';

  @override
  String get goalHomeGroupNotToday => 'Pas aujourd\'hui';

  @override
  String goalHomeMarkedDone(String name) {
    return 'Marqué comme fait : $name';
  }

  @override
  String goalHomeNextStepOn(String day, String title) {
    return '$day : $title';
  }

  @override
  String goalHomeNextStepSince(String day, String title) {
    return 'Depuis $day, prochaine étape : $title';
  }

  @override
  String goalHomeNextStepToday(String title) {
    return 'Aujourd\'hui, prochaine étape : $title';
  }

  @override
  String goalHomeTodayItem(String name) {
    return 'Aujourd\'hui : $name';
  }

  @override
  String goalHomeToLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aujourd\'hui : $count habitudes à noter',
      one: 'Aujourd\'hui : 1 habitude à noter',
    );
    return '$_temp0';
  }

  @override
  String goalHomeToLogAnyDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habitudes à noter',
      one: '1 habitude à noter',
    );
    return '$_temp0';
  }

  @override
  String get goalLogTodayLinkedHint => 'Se met à jour depuis sa source liée';

  @override
  String get goalLogTodayTitle => 'Consigner aujourd\'hui';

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
        'missing': '$date : aucune valeur ; objectif $target',
        'met': '$date : $value ; objectif $target ; atteint',
        'other': '$date : $value ; objectif $target ; non atteint',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalMetricLegendOffTarget => 'Objectif non atteint';

  @override
  String get goalMetricLegendOnTarget => 'Objectif atteint';

  @override
  String get goalNextStepAdd => 'Ajouter la prochaine étape';

  @override
  String get goalNextStepAddFailed =>
      'Impossible d\'ajouter la prochaine étape.';

  @override
  String get goalNextStepAllDone =>
      'Toutes les étapes jusqu\'ici sont faites. Et ensuite ?';

  @override
  String goalNextStepDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faites',
      one: '1 faite',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepDue(String date) {
    return 'D\'ici le $date';
  }

  @override
  String goalNextStepMoreOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres à faire',
      one: '1 autre à faire',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepProposalSummary(String title) {
    return 'Prochaine étape : $title';
  }

  @override
  String get goalNextStepTitle => 'Prochaine étape';

  @override
  String get goalNextStepUntitled => 'Tâche sans titre';

  @override
  String get goalNudgeStatusDismissed => 'Ignoré';

  @override
  String get goalNudgeStatusExpired => 'Expiré';

  @override
  String get goalNudgeStatusRetired => 'Retiré';

  @override
  String get goalNudgeStatusSuperseded => 'Remplacé';

  @override
  String get goalOffTrackNotificationBody =>
      'Un bon moment pour t\'y remettre.';

  @override
  String goalOffTrackNotificationTitle(String goal) {
    return '$goal : tu prends du retard';
  }

  @override
  String get goalPageLoadFailed =>
      'La page de cet objectif n’a pas pu être chargée.';

  @override
  String goalPanelAddTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Ajouter à aujourd’hui',
        'yesterday': 'Ajouter à hier',
        'other': 'Ajouter à $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelAlreadyCounted => 'Déjà compté';

  @override
  String goalPanelAnotherFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Enregistrer un autre point pour aujourd’hui',
        'yesterday': 'Enregistrer un autre point pour hier',
        'other': 'Enregistrer un autre point pour $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelConfirmFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Confirmer pour aujourd’hui',
        'yesterday': 'Confirmer pour hier',
        'other': 'Confirmer pour $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCounted => 'Compté';

  @override
  String goalPanelCountedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Compté pour aujourd’hui',
        'yesterday': 'Compté pour hier',
        'other': 'Compté pour $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCountedWithout => 'Marqué comme fait sans point.';

  @override
  String goalPanelDiscardBody(String length) {
    return '$length enregistrées. Impossible de les récupérer.';
  }

  @override
  String get goalPanelDontCount => 'Ne pas compter';

  @override
  String get goalPanelFullRecording => 'Enregistrement complet';

  @override
  String get goalPanelHereNow => 'L’enregistrement est ici';

  @override
  String get goalPanelKeep => 'Garder';

  @override
  String goalPanelLastDays(int done, int days) {
    return '$done des $days derniers jours';
  }

  @override
  String get goalPanelListen => 'Écouter';

  @override
  String get goalPanelMoveAfterStop => 'Tu pourras le déplacer après l’arrêt.';

  @override
  String get goalPanelMoveCounted =>
      'Rien n’est remplacé. Il compte pour le jour choisi.';

  @override
  String goalPanelMoveTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Déplacer à aujourd’hui',
        'yesterday': 'Déplacer à hier',
        'other': 'Déplacer à $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelMoveWaiting =>
      'Rien n’est remplacé. Tu confirmes ensuite.';

  @override
  String get goalPanelNothingYet => 'Rien pour l’instant';

  @override
  String get goalPanelOpenNote => 'Ouvrir la note';

  @override
  String get goalPanelOwnWords => 'Avec tes mots';

  @override
  String goalPanelPausedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'En pause pour aujourd’hui',
        'yesterday': 'En pause pour hier',
        'other': 'En pause pour $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Enregistrer pour aujourd’hui',
        'yesterday': 'Enregistrer pour hier',
        'other': 'Enregistrer pour $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Enregistrement en cours pour aujourd’hui',
        'yesterday': 'Enregistrement en cours pour hier',
        'other': 'Enregistrement en cours pour $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingWaiting(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Vérifier l’enregistrement pour aujourd’hui',
        'yesterday': 'Vérifier l’enregistrement pour hier',
        'other': 'Vérifier l’enregistrement pour $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelSavedAdd => 'Enregistré, mais pas encore ajouté.';

  @override
  String get goalPanelSavedConfirm => 'Enregistré. Confirme pour le compter.';

  @override
  String goalPanelSavedConfirmFirst(int count) {
    return 'Enregistré. 1 sur $count à confirmer.';
  }

  @override
  String get goalPanelSummary => 'Résumé';

  @override
  String get goalPanelSummaryComing => 'Avec tes mots. Un résumé arrive.';

  @override
  String goalPatternBusiestHour(String hour) {
    return 'La plupart des sessions commencent vers $hour:00. Ouvre Insights pour une analyse plus approfondie.';
  }

  @override
  String get goalPatternTitle => 'Rythme horaire';

  @override
  String get goalPendingProposalBadge => 'Proposition en attente';

  @override
  String get goalPickerSearchHint => 'Rechercher des objectifs';

  @override
  String get goalProgressAgesOut => 'sort ce soir';

  @override
  String goalProgressCompactSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours réussis dans la fenêtre de sept jours',
      one: '1 jour réussi dans la fenêtre de sept jours',
      zero: 'Aucun jour réussi dans la fenêtre de sept jours',
    );
    return '$_temp0';
  }

  @override
  String get goalProgressDone => 'fait · objectif atteint';

  @override
  String get goalProgressHabitDayNoEntry => 'Aucune entrée';

  @override
  String goalProgressHabitDaySemantics(String date, String outcome) {
    return '$date : $outcome';
  }

  @override
  String goalProgressHabitTarget(int count) {
    return '$count× sur 7 jours';
  }

  @override
  String goalProgressHabitTargetWindow(int count, String window) {
    return '$count× · $window';
  }

  @override
  String get goalProgressPartial => 'fait · objectif pas encore atteint';

  @override
  String get goalProgressStripLoading => 'Le relevé quotidien se charge encore';

  @override
  String get goalProgressToday => 'aujourd’hui';

  @override
  String get goalPromiseAdd => 'Ajouter une promesse';

  @override
  String get goalPromiseEdit => 'Modifier ta promesse';

  @override
  String get goalPromiseKeep => 'Je l\'ai tenue aujourd\'hui';

  @override
  String goalPromiseKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tenue $count fois cette semaine',
      one: 'Tenue une fois cette semaine',
    );
    return '$_temp0';
  }

  @override
  String get goalPromiseKeptToday => 'Tenue aujourd\'hui';

  @override
  String get goalPromiseThenHint =>
      'Je mets mes chaussures et je marche dix minutes';

  @override
  String get goalPromiseThenLabel => 'Ce que je fais alors';

  @override
  String get goalPromiseTitle => 'Ta promesse';

  @override
  String get goalPromiseWhenHint => 'Quand je veux sauter une sortie';

  @override
  String get goalPromiseWhenLabel => 'Quand ça devient difficile';

  @override
  String get goalQuestionBannerCta => 'Répondre dans le chat';

  @override
  String get goalQuestionBannerHeadline => 'Ton coach a une question';

  @override
  String get goalQuestionDismiss => 'Masquer la question';

  @override
  String get goalReadingAboveTarget => 'Au-dessus de la cible';

  @override
  String goalReadingAboveTargetNamed(String name) {
    return '$name : au-dessus de la cible';
  }

  @override
  String goalReadingAverage(String average, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$average en moyenne, sur $_temp0 de mesures. Cible : $target.';
  }

  @override
  String get goalReadingBelowTarget => 'Au-dessous de la cible';

  @override
  String goalReadingBelowTargetNamed(String name) {
    return '$name : au-dessous de la cible';
  }

  @override
  String goalReadingFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0 de mesures pour l’instant. Des mesures sur quelques jours de plus donneront une moyenne juste.';
  }

  @override
  String goalReadingFewNamed(String name) {
    return '$name : trop peu de mesures';
  }

  @override
  String goalReadingNone(String date) {
    return 'Aucune mesure récente. La dernière date du $date.';
  }

  @override
  String get goalReadingOnTarget => 'Dans la cible';

  @override
  String get goalRecordOfferConflict =>
      'Tu as déjà enregistré cette mesure pour l’un de ces jours. Vérifie quel enregistrement garder avant d’en ajouter un autre.';

  @override
  String get goalRecordOfferDeselectRow => 'Désélectionner la ligne';

  @override
  String get goalRecordOfferDismiss => 'Ignorer';

  @override
  String get goalRecordOfferEstimatedSplit =>
      'Répartition estimée – modifier si nécessaire';

  @override
  String get goalRecordOfferIntro =>
      'J’ai trouvé une quantité dans ce que tu as dit. Vérifie les valeurs avant tout enregistrement.';

  @override
  String get goalRecordOfferInvalidValue =>
      'Saisis une valeur supérieure à zéro.';

  @override
  String get goalRecordOfferNothingSelected =>
      'Choisis au moins une ligne à enregistrer.';

  @override
  String goalRecordOfferOverline(String agentName, String measurableName) {
    return '$agentName propose · enregistrer dans $measurableName';
  }

  @override
  String goalRecordOfferProvenance(String agentName) {
    return 'Dit par toi, enregistré par $agentName';
  }

  @override
  String goalRecordOfferReceipt(int entryCount, String agentName) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount entrées',
      one: '1 entrée',
    );
    return 'Enregistré · $_temp0 · dit par toi, enregistré par $agentName';
  }

  @override
  String goalRecordOfferRecordMany(int entryCount) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount entrées',
      one: '1 entrée',
    );
    return 'Enregistrer $_temp0';
  }

  @override
  String get goalRecordOfferRecordOne => 'Enregistrer l’entrée';

  @override
  String get goalRecordOfferSelectRow => 'Sélectionner la ligne';

  @override
  String goalReliabilityWeeks(int achieved) {
    return '$achieved / 6 semaines';
  }

  @override
  String goalReportReflectionAnswers(String dates) {
    return 'Sur tes points : $dates';
  }

  @override
  String get goalReportSectionChange => 'Dernier changement';

  @override
  String get goalReportSectionCoverage => 'Couverture des données';

  @override
  String get goalReportSectionNext => 'Et maintenant';

  @override
  String get goalReportSectionReflection => 'D\'après tes points';

  @override
  String get goalReportSectionStanding => 'Où tu en es';

  @override
  String get goalReportSectionWindow => 'La fenêtre plus large';

  @override
  String goalSentTo(String provider) {
    return 'Envoyé à $provider';
  }

  @override
  String get goalSetupAlsoRemember => 'Je retiendrai aussi';

  @override
  String goalSetupAtLeast(String measure, String target) {
    return '$measure : au moins $target';
  }

  @override
  String goalSetupAtMost(String measure, String target) {
    return '$measure : au plus $target';
  }

  @override
  String get goalSetupByHand => 'Remplir moi-même';

  @override
  String goalSetupCaption(int number) {
    return 'Nouvel objectif. Question $number';
  }

  @override
  String get goalSetupCaptionProposal => 'Nouvel objectif. Dernière étape';

  @override
  String get goalSetupCaptionThinking => 'Nouvel objectif. Presque fini';

  @override
  String get goalSetupChangeAnswer => 'Modifier la réponse précédente';

  @override
  String goalSetupChangePart(String label, String text) {
    return 'Modifier $label : $text';
  }

  @override
  String get goalSetupFailed =>
      'Je n\'ai pas réussi pour l\'instant. Tes réponses sont toujours là.';

  @override
  String get goalSetupFinish => 'C’est tout';

  @override
  String get goalSetupHabits => 'Ce que tu feras';

  @override
  String get goalSetupHeardRight =>
      'Ai-je bien entendu ? Sinon, change les mots, puis envoie.';

  @override
  String get goalSetupLessOften => 'Moins souvent';

  @override
  String get goalSetupMakeHabit => 'En faire une habitude';

  @override
  String get goalSetupMeasurablesHelp =>
      'Seules celles que tu choisis sont envoyées, avec leur nom et leur unité. Tes valeurs enregistrées restent ici.';

  @override
  String get goalSetupMedicineCaution =>
      'Il s\'agit de modifier ton traitement, alors je ne l\'ai pas mis dans le plan. Demande à ton médecin ou à ton pharmacien avant de changer quoi que ce soit.';

  @override
  String get goalSetupMoreOften => 'Plus souvent';

  @override
  String get goalSetupMySuggestion => 'Ma suggestion';

  @override
  String get goalSetupNextThinking => 'Je réfléchis à la prochaine question.';

  @override
  String get goalSetupNoModel =>
      'J\'ai besoin d\'un modèle pour préparer ton objectif. Choisis-en un dans les Réglages ou remplis-le toi-même.';

  @override
  String goalSetupNoTarget(String measure) {
    return '$measure : pas encore d\'objectif';
  }

  @override
  String get goalSetupPartGoal => 'Objectif';

  @override
  String get goalSetupPartsHint => 'Touche une partie pour la modifier.';

  @override
  String get goalSetupPartWatch => 'Ce que nous suivons';

  @override
  String goalSetupProposalLine(String title) {
    return 'Voici ton objectif : $title. On commence ?';
  }

  @override
  String get goalSetupQuestionWant => 'Que veux-tu cette année ?';

  @override
  String get goalSetupQuestionWantHelp =>
      'Dis-le ou écris-le comme tu le dirais à un ami.';

  @override
  String goalSetupSaved(String answer) {
    return 'Noté : $answer';
  }

  @override
  String get goalSetupSaveFailed => 'Ça n\'a pas marché. Rien n\'est perdu.';

  @override
  String get goalSetupShowMeasurables => 'Montrer mes mesures au coach';

  @override
  String get goalSetupSkip => 'Passer cette question';

  @override
  String get goalSetupSound => 'Son';

  @override
  String get goalSetupStart => 'Oui, commencer';

  @override
  String get goalSetupTargetKilograms => 'Objectif en kilogrammes';

  @override
  String get goalSetupTargetLower => 'Chiffre du bas';

  @override
  String get goalSetupTargetUpper => 'Chiffre du haut';

  @override
  String get goalSetupThinking => 'Je mets ton objectif en forme.';

  @override
  String goalSetupTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois par semaine',
      one: 'Une fois par semaine',
    );
    return '$_temp0';
  }

  @override
  String get goalSetupTitle => 'Nouvel objectif';

  @override
  String get goalSetupTryAgain => 'Réessayer';

  @override
  String goalSetupUpperOverLower(String upper, String lower) {
    return '$upper sur $lower';
  }

  @override
  String get goalSetupWatchBloodPressure => 'Tension artérielle';

  @override
  String get goalSetupWriteHere => 'Écris ici';

  @override
  String get goalsLoadFailed => 'Tes objectifs n’ont pas pu être chargés.';

  @override
  String get goalStaysOnDevices => 'Reste sur tes appareils';

  @override
  String goalTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get goalTodayBriefingTitle => 'Aujourd\'hui';

  @override
  String get goalTodayRecorded => 'Enregistré aujourd’hui';

  @override
  String get goalTodaySessionAnswerDone => 'Fait';

  @override
  String get goalTodaySessionAnswerSkipped => 'Passé aujourd\'hui';

  @override
  String get goalTodaySessionBackDay => 'Retour à ta journée';

  @override
  String get goalTodaySessionBackGoals => 'Retour à tes objectifs';

  @override
  String goalTodaySessionCaption(int number, int total) {
    return 'Aujourd\'hui. Objectif $number sur $total';
  }

  @override
  String get goalTodaySessionCaptionEnd => 'Aujourd\'hui. Terminé';

  @override
  String get goalTodaySessionEnd => 'Voilà pour aujourd\'hui.';

  @override
  String goalTodaySessionEndTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches attendent dans ta journée.',
      one: 'Une tâche attend dans ta journée.',
    );
    return '$_temp0';
  }

  @override
  String get goalTodaySessionLater => 'Plus tard aujourd\'hui';

  @override
  String get goalTodaySessionOpen => 'Passer les objectifs en revue';

  @override
  String get goalTodaySessionQuestion =>
      'C\'est fait, ou tu le feras plus tard aujourd\'hui ?';

  @override
  String get goalTodaySessionSavedTitle => 'Enregistré';

  @override
  String get goalTodaySessionSkipToday => 'Passer aujourd\'hui';

  @override
  String get goalTryAgain => 'Réessayer';

  @override
  String get goalUnitHours => 'h';

  @override
  String get goalUnitMinutes => 'min';

  @override
  String get goalUnsupportedCriterionBody =>
      'Cet objectif mesure quelque chose que cette version de Lotti ne sait pas encore lire : sa progression n\'est donc pas mise à jour ici et tu ne peux pas le modifier sur cet appareil. Tes autres appareils le tiennent à jour.';

  @override
  String get goalUnsupportedCriterionTitle =>
      'Mets à jour l\'appli pour voir cet objectif en entier';

  @override
  String goalWatchingMetric(String windowLabel) {
    return 'Mises à jour de sa source liée · $windowLabel';
  }

  @override
  String get goalWindowCalendarMonth => 'mois civil';

  @override
  String get goalWindowCalendarWeek => 'semaine civile';

  @override
  String goalWindowRollingDays(int count) {
    return '$count jours glissants';
  }

  @override
  String get goalWindowSingleDay => 'une seule journée';

  @override
  String get goMenuTitle => 'Aller';

  @override
  String get habitActiveFromLabel => 'Date de début';

  @override
  String get habitActiveSwitchDescription => 'Affichée sur la page Habitudes';

  @override
  String get habitArchivedLabel => 'Archivé';

  @override
  String habitAutoCompletedBody(String signal) {
    return 'Coché automatiquement d’après $signal.';
  }

  @override
  String habitAutoCompletedCaption(String signal, String time) {
    return 'Coché d’après $signal à $time';
  }

  @override
  String habitAutoCompletedGroupTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habitudes cochées automatiquement',
      one: '1 habitude cochée automatiquement',
    );
    return '$_temp0';
  }

  @override
  String habitAutoCompletedLateBody(String signal, String day) {
    return '$signal importé en retard ; compté pour $day.';
  }

  @override
  String habitAutoCompletedTitle(String habit) {
    return '✓ $habit fait';
  }

  @override
  String get habitAutoPillLabel => 'auto';

  @override
  String get habitCategoryHint => 'Choisir une catégorie';

  @override
  String get habitCategoryLabel => 'Catégorie';

  @override
  String get habitCloseCompletionLabel => 'Fermer la saisie d\'habitude';

  @override
  String habitCompleteSemanticLabel(String habit) {
    return 'Enregistrer $habit';
  }

  @override
  String get habitCompletionStatusCompleted => 'Terminé';

  @override
  String get habitCompletionStatusFailed => 'Échoué';

  @override
  String get habitCompletionStatusOpen => 'Ouvert';

  @override
  String get habitCompletionStatusSkipped => 'Ignoré';

  @override
  String get habitDeleteConfirm => 'Oui, supprimer cette habitude';

  @override
  String get habitDeleteQuestion => 'Veux-tu supprimer cette habitude ?';

  @override
  String get habitEditorAddSignal => 'Ajouter un signal';

  @override
  String get habitEditorBack => 'Retour';

  @override
  String get habitEditorCompositeAll => 'Tous les signaux';

  @override
  String get habitEditorCompositeAny => 'N’importe quel signal';

  @override
  String habitEditorCompositeAtLeast(int count, int total) {
    return 'Au moins $count sur $total';
  }

  @override
  String get habitEditorCompositeChange => 'Modifier';

  @override
  String get habitEditorCompositeTitle => 'Quand l’habitude compte comme faite';

  @override
  String get habitEditorContinue => 'Continuer';

  @override
  String get habitEditorCreateAction => 'Créer l’habitude';

  @override
  String get habitEditorCreatedToast => 'Habitude créée';

  @override
  String get habitEditorCreateTitle => 'Nouvelle habitude';

  @override
  String get habitEditorEditTitle => 'Modifier l’habitude';

  @override
  String get habitEditorExampleBloodPressure => 'mesurer la tension';

  @override
  String get habitEditorExampleMedication => 'prendre mes médicaments';

  @override
  String get habitEditorExamplesHint =>
      'Touche un exemple pour partir de lui — le signal correspondant est présélectionné.';

  @override
  String get habitEditorExampleSteps => '6 000 pas';

  @override
  String get habitEditorExampleStrength =>
      'renforcement musculaire fonctionnel';

  @override
  String get habitEditorManualRowCaption =>
      'tu l’enregistres depuis la page Habitudes';

  @override
  String get habitEditorManualRowTitle => 'Je la coche moi-même';

  @override
  String get habitEditorNameHeading => 'Que veux-tu continuer à faire ?';

  @override
  String get habitEditorNameSubtitle =>
      'Nomme-la comme tu veux — c’est ainsi qu’elle apparaîtra sur ta page Habitudes.';

  @override
  String get habitEditorNotifyCaption =>
      'Une notification par jour quand les signaux la valident';

  @override
  String get habitEditorNotifyTitle =>
      'Notifier lors d’une validation automatique';

  @override
  String get habitEditorPickerEmpty => 'Aucun résultat';

  @override
  String get habitEditorPickerHealth => 'Données de santé';

  @override
  String get habitEditorPickerMeasurables => 'Mesures';

  @override
  String get habitEditorPickerSearchHint =>
      'Chercher des mesures, données de santé, entraînements';

  @override
  String get habitEditorPickerTitle => 'Ajouter un signal';

  @override
  String get habitEditorPickerWorkouts => 'Entraînements';

  @override
  String get habitEditorRuleAnyEntry => 'Une entrée';

  @override
  String get habitEditorRuleAnyReading => 'Une mesure';

  @override
  String get habitEditorRuleAnyWorkout => 'Un entraînement';

  @override
  String get habitEditorRuleAtLeast => 'au moins';

  @override
  String get habitEditorRuleAtMost => 'au plus';

  @override
  String get habitEditorRuleDailyAtLeast => 'Par jour ≥';

  @override
  String get habitEditorRuleDailyAtMost => 'Par jour ≤';

  @override
  String get habitEditorRuleDistance => 'Distance';

  @override
  String get habitEditorRuleDuration => 'Durée';

  @override
  String get habitEditorRuleEnergy => 'Énergie';

  @override
  String get habitEditorRuleTotalAtLeast => 'Au moins';

  @override
  String get habitEditorRuleTotalAtMost => 'Au plus';

  @override
  String get habitEditorSectionSettings => 'Réglages';

  @override
  String get habitEditorSignalsHeading => 'Comment savoir que c’est fait ?';

  @override
  String get habitEditorSignalsSubtitle =>
      'Les données enregistrées peuvent cocher cette habitude pour toi.';

  @override
  String habitEditorStepProgress(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get habitEditorThresholdRequired =>
      'Saisis une valeur pour cette règle';

  @override
  String get habitEditorValueBasisEither => 'L’un ou l’autre';

  @override
  String get habitEditorValueBasisLabel => 'Compare le seuil à';

  @override
  String get habitEditorValueBasisSevenDayAverage => 'Moyenne sur 7 jours';

  @override
  String get habitEditorValueBasisToday => 'Aujourd’hui';

  @override
  String get habitHealthBloodPressureDiastolic => 'Tension diastolique';

  @override
  String get habitHealthBloodPressureSystolic => 'Tension systolique';

  @override
  String get habitHealthBodyFat => 'Masse grasse';

  @override
  String get habitHealthBodyMassIndex => 'Indice de masse corporelle';

  @override
  String get habitHealthDistance => 'Distance';

  @override
  String get habitHealthFlightsClimbed => 'Étages montés';

  @override
  String get habitHealthHeartRateVariability =>
      'Variabilité de la fréquence cardiaque';

  @override
  String get habitHealthRestingHeartRate => 'Fréquence cardiaque au repos';

  @override
  String get habitHealthSleepAsleep => 'Sommeil';

  @override
  String get habitHealthSleepAwake => 'Éveillé au lit';

  @override
  String get habitHealthSleepDeep => 'Sommeil profond';

  @override
  String get habitHealthSleepInBed => 'Temps au lit';

  @override
  String get habitHealthSleepLight => 'Sommeil léger';

  @override
  String get habitHealthSleepRem => 'Sommeil paradoxal';

  @override
  String get habitHealthSteps => 'Pas';

  @override
  String get habitHealthWalkingHeartRate => 'Fréquence cardiaque en marchant';

  @override
  String get habitHealthWeight => 'Poids';

  @override
  String habitHeatmapDaySemantic(String date, int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total faits',
      one: '1 fait',
    );
    return '$date, $done sur $_temp0';
  }

  @override
  String get habitLogOtherDayHint =>
      'Maintiens appuyé pour enregistrer un autre jour';

  @override
  String get habitMedicineDescription =>
      'Noté comme pris ou sauté, sans série. Les notifications ne le nomment jamais.';

  @override
  String get habitMedicineLabel => 'C’est un médicament';

  @override
  String habitMedicineLateBody(String day) {
    return 'Compté pour $day. Ouvre Lotti pour voir de quoi il s’agit.';
  }

  @override
  String get habitMedicineOpenToday => 'Pas noté aujourd’hui';

  @override
  String get habitMedicineReminderBody =>
      'Ouvre Lotti pour voir de quoi il s’agit.';

  @override
  String get habitMedicineReminderTitle => 'Un rappel de ta part';

  @override
  String get habitMedicineSkipped => 'Sauté';

  @override
  String get habitMedicineSkippedToday => 'Sauté aujourd’hui';

  @override
  String get habitMedicineSource => 'Médicament';

  @override
  String get habitMedicineTaken => 'Pris';

  @override
  String get habitMedicineTakenToday => 'Pris aujourd’hui';

  @override
  String get habitNotRecordedLabel => 'Non enregistré';

  @override
  String get habitPriorityLabel => 'Priorité';

  @override
  String habitReflectInGoal(String goal) {
    return 'Réfléchir à cette journée dans $goal';
  }

  @override
  String get habitsAboveGoal => 'Dans les clous';

  @override
  String habitsActiveHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habitudes actives',
      one: '1 habitude active',
    );
    return '$_temp0';
  }

  @override
  String get habitsAllDoneToday => 'Tout est fait aujourd\'hui';

  @override
  String get habitsChartUseDynamicBaseline =>
      'Utiliser une ligne de base dynamique';

  @override
  String get habitsChartUseZeroBaseline => 'Utiliser une ligne de base zéro';

  @override
  String get habitsCompletedHeader => 'Terminées';

  @override
  String get habitsCompletionRateTitle => 'Taux de réussite';

  @override
  String get habitsConsistencyTitle => 'Régularité';

  @override
  String habitsDayFailedPercent(int percent) {
    return '$percent% marqués manqués';
  }

  @override
  String habitsDaySkippedPercent(int percent) {
    return '$percent% ignorés';
  }

  @override
  String habitsDaySuccessfulPercent(int percent) {
    return '$percent% réussis';
  }

  @override
  String get habitsDoneTodayLabel => 'Habitudes réalisées aujourd’hui';

  @override
  String get habitSectionOptionsTitle => 'Options';

  @override
  String get habitsFilterAll => 'Toutes';

  @override
  String get habitsFilterCompleted => 'Terminées';

  @override
  String get habitsFilterOpenNow => 'Dues';

  @override
  String get habitsFilterPendingLater => 'Plus tard';

  @override
  String get habitsGoalLineLabel => 'Objectif';

  @override
  String get habitsHeatmapEmpty =>
      'Ajoute une habitude pour commencer à suivre ta régularité';

  @override
  String get habitsHeatmapLess => 'Moins';

  @override
  String get habitsHeatmapMore => 'Plus';

  @override
  String get habitSheetAutoCompletedBanner =>
      'Fait automatiquement — les données sont enregistrées. Ajoute un commentaire ou enregistre directement.';

  @override
  String get habitShowAlertAtLabel => 'Afficher l\'alerte à';

  @override
  String get habitShowFromLabel => 'Afficher à partir de';

  @override
  String get habitSignalAnyEntry => 'une entrée';

  @override
  String get habitSignalAnyReading => 'une mesure';

  @override
  String get habitSignalAnyWorkout => 'un entraînement';

  @override
  String get habitSignalHabitDone => 'habitude faite';

  @override
  String get habitSignalRecordOther => 'Autre';

  @override
  String habitSignalSevenDayAverage(String value) {
    return 'Moyenne sur 7 jours : $value';
  }

  @override
  String habitSignalStatusDone(String target) {
    return '$target · fait';
  }

  @override
  String habitSignalStatusNotYet(String target) {
    return '$target · pas encore';
  }

  @override
  String habitSignalStatusSoFar(String target, String value) {
    return '$target · $value pour l’instant';
  }

  @override
  String habitSignalToday(String value) {
    return 'aujourd’hui : $value';
  }

  @override
  String get habitSignalTodayLogged => 'aujourd\'hui : enregistré';

  @override
  String get habitSignalTodayNone => 'aujourd’hui : —';

  @override
  String habitsLaggardHint(String habit, int kept, int active) {
    return '$habit — $kept sur $active réussis';
  }

  @override
  String get habitsOpenHeader => 'Dues maintenant';

  @override
  String get habitsPendingLaterHeader => 'Plus tard dans la journée';

  @override
  String habitsPointsToGoal(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pts avant l\'\'objectif',
      one: '1 pt avant l\'\'objectif',
    );
    return '$_temp0';
  }

  @override
  String get habitsRecordButton => 'Enregistrer';

  @override
  String get habitsRollingAverageLabel => 'Ø sur 7 j';

  @override
  String get habitsStartStreakToday => 'Commence une série aujourd\'hui';

  @override
  String habitsStreakLongCount(int count) {
    return '$count sur une série de 7 jours';
  }

  @override
  String habitsStreakShortCount(int count) {
    return '$count sur une série de 3 jours';
  }

  @override
  String get habitsTapForBreakdown => 'Touche un jour pour le détail';

  @override
  String habitsToGoCount(int count) {
    return 'encore $count';
  }

  @override
  String habitStreakDaysSemantic(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours d\'\'affilée',
      one: '1 jour d\'\'affilée',
    );
    return '$_temp0';
  }

  @override
  String get habitsVsPreviousWeek => 'vs semaine précédente';

  @override
  String get habitUnitKilocalories => 'kcal';

  @override
  String get habitUnitKilometres => 'km';

  @override
  String get habitUnitMinutes => 'min';

  @override
  String get helpMenuCommandPalette => 'Palette de commandes…';

  @override
  String get helpMenuKeyboardShortcuts => 'Raccourcis clavier…';

  @override
  String get helpMenuTitle => 'Aide';

  @override
  String get historyCustomRangeEndTitle => 'Date de fin';

  @override
  String historyCustomRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get historyCustomRangeStartTitle => 'Date de début';

  @override
  String get historyDeleteConfirmAction => 'Retirer';

  @override
  String get historyDeleteConfirmMessage =>
      'Cette visite sera retirée définitivement. L\'élément lui-même reste inchangé.';

  @override
  String get historyDeleteConfirmTitle => 'Retirer de l\'historique ?';

  @override
  String get historyDeleteTooltip => 'Retirer de l\'historique';

  @override
  String get historyEmptyHint =>
      'Les tâches, entrées et projets que tu ouvres apparaissent ici.';

  @override
  String get historyEmptyTitle => 'Rien pour l\'instant';

  @override
  String get historyEntityGone => 'N\'est plus disponible';

  @override
  String get historyLoadError => 'Impossible de charger ton historique.';

  @override
  String get historyNoMatchesHint =>
      'Essaie une autre recherche ou une période plus large.';

  @override
  String get historyNoMatchesTitle => 'Aucun résultat';

  @override
  String get historyRangeAllTime => 'Tout';

  @override
  String get historyRangeCustom => 'Personnalisé';

  @override
  String get historyRangeLast30Days => '30 jours';

  @override
  String get historyRangeLast7Days => '7 jours';

  @override
  String get historyRangeLast90Days => '90 jours';

  @override
  String get historySearchHint => 'Rechercher dans l\'historique';

  @override
  String historyTimestampToday(String time) {
    return 'Aujourd\'hui, $time';
  }

  @override
  String historyTimestampYesterday(String time) {
    return 'Hier, $time';
  }

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyUntitled => 'Sans titre';

  @override
  String get homeWidgetHabits => 'Habitudes du jour';

  @override
  String homeWidgetMore(int count) {
    return '+$count de plus';
  }

  @override
  String get homeWidgetNoHabits => 'Aucune habitude aujourd’hui';

  @override
  String get homeWidgetNote => 'Note';

  @override
  String get homeWidgetNothingDue => 'Rien à échéance';

  @override
  String get homeWidgetOff => 'Active les widgets dans Lotti';

  @override
  String get homeWidgetOverdue => 'En retard';

  @override
  String get homeWidgetPhoto => 'Photo';

  @override
  String get homeWidgetStale => 'Ouvre Lotti pour actualiser';

  @override
  String get homeWidgetTask => 'Tâche';

  @override
  String get homeWidgetTasksDue => 'Tâches à échéance';

  @override
  String get homeWidgetToday => 'Aujourd’hui';

  @override
  String get homeWidgetVoice => 'Voix';

  @override
  String get imageGenerationError => 'Échec de la génération d\'image';

  @override
  String get imageGenerationGenerating => 'Génération de l\'image...';

  @override
  String get imageGenerationProviderRejectedTitle =>
      'Le fournisseur d\'images a refusé cette demande';

  @override
  String imageGenerationWithReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Avec $count images de référence',
      one: 'Avec 1 image de référence',
      zero: 'Aucune image de référence',
    );
    return '$_temp0';
  }

  @override
  String get imagePromptGenerationCardTitle => 'Prompt d\'image IA';

  @override
  String get imagePromptGenerationCopiedSnackbar =>
      'Prompt d\'image copié dans le presse-papiers';

  @override
  String get imagePromptGenerationCopyButton => 'Copier le prompt';

  @override
  String get imagePromptGenerationCopyTooltip =>
      'Copier le prompt d\'image dans le presse-papiers';

  @override
  String get imagePromptGenerationExpandTooltip => 'Afficher le prompt complet';

  @override
  String get imagePromptGenerationFullPromptLabel => 'Prompt image complet :';

  @override
  String get images => 'Images';

  @override
  String get imageViewerDownloadFailed => 'Impossible d\'enregistrer l\'image';

  @override
  String get imageViewerDownloadingTooltip => 'Enregistrement de l\'image';

  @override
  String get imageViewerDownloadPermissionDenied =>
      'Accès aux photos refusé — active-le dans les Réglages';

  @override
  String imageViewerDownloadSaved(String fileName) {
    return '$fileName enregistré';
  }

  @override
  String get imageViewerDownloadSavedToGallery => 'Enregistré dans Photos';

  @override
  String get imageViewerDownloadTooltip => 'Télécharger l\'image';

  @override
  String get imageViewerNextTooltip => 'Image suivante';

  @override
  String get imageViewerPreviousTooltip => 'Image précédente';

  @override
  String get inactiveLabel => 'Inactif';

  @override
  String get inactiveSwitchDescription =>
      'Peut être choisi pour de nouvelles entrées si actif';

  @override
  String get inferenceProfileAudioPostProcessing => 'Post-traitement audio';

  @override
  String get inferenceProfileAudioPostProcessingUsesThinking =>
      'Utilise le modèle par défaut si aucun n’est choisi';

  @override
  String get inferenceProfileChat => 'Modèle de chat';

  @override
  String get inferenceProfileChatUsesThinking =>
      'Utilise le modèle par défaut si aucun n’est choisi';

  @override
  String get inferenceProfileChooseModelTitle => 'Choisis un modèle';

  @override
  String get inferenceProfileChooseTitle => 'Choisis un profil d’inférence';

  @override
  String get inferenceProfileCreateTitle => 'Créer un profil';

  @override
  String get inferenceProfileDefaultModelHelper =>
      'Les agents tournent sur ce modèle. Le chat et le post-traitement audio l’utilisent s’ils restent vides.';

  @override
  String get inferenceProfileDescriptionLabel => 'Description';

  @override
  String get inferenceProfileDesktopOnly => 'Bureau uniquement';

  @override
  String get inferenceProfileDesktopOnlyDescription =>
      'Disponible uniquement sur les plateformes de bureau (ex. pour les modèles locaux)';

  @override
  String inferenceProfileDetailLoadError(String error) {
    return 'Impossible de charger le profil : $error';
  }

  @override
  String get inferenceProfileDetailNotFound => 'Profil introuvable';

  @override
  String get inferenceProfileEditTitle => 'Modifier le profil';

  @override
  String get inferenceProfileImageGeneration => 'Génération d\'images';

  @override
  String get inferenceProfileImageRecognition => 'Reconnaissance d\'images';

  @override
  String get inferenceProfileModelUnavailable =>
      'Modèle indisponible — son fournisseur a peut-être été supprimé';

  @override
  String get inferenceProfileNameLabel => 'Nom du profil';

  @override
  String get inferenceProfileNameRequired => 'Un nom de profil est requis';

  @override
  String get inferenceProfilePinnedHostHelper =>
      'Lorsque défini, seul cet appareil exécute automatiquement l\'inférence pour les entrées audio synchronisées qui utilisent ce profil.';

  @override
  String get inferenceProfilePinnedHostLabel => 'Appareil épinglé';

  @override
  String get inferenceProfilePinnedHostNoEligibleNodes =>
      'Aucun appareil connu n\'annonce les fournisseurs que ce profil utilise. Ouvre les paramètres des nœuds de synchronisation sur l\'appareil cible.';

  @override
  String get inferenceProfilePinnedHostNoneHelper =>
      'Les entrées audio synchronisées ne sont pas transcrites automatiquement quand aucun appareil n\'est épinglé.';

  @override
  String get inferenceProfilePinnedHostNoneLabel =>
      'Non épinglé (pas de déclenchement auto)';

  @override
  String get inferenceProfilePinnedHostThisDeviceSuffix => ' (cet appareil)';

  @override
  String get inferenceProfileReadAloud => 'Lecture à voix haute';

  @override
  String get inferenceProfileReadAloudHint =>
      'Sans choix, la voix de l’appareil est utilisée';

  @override
  String get inferenceProfileSelectModel => 'Choisis un modèle…';

  @override
  String get inferenceProfileSelectProfile => 'Choisis un profil…';

  @override
  String get inferenceProfilesEmpty => 'Aucun profil d\'inférence';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Analyse d\'image';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Analyse d\'image (contexte de la tâche)';

  @override
  String inferenceProfileSkillModelRequired(String slotName) {
    return 'Nécessite le modèle $slotName';
  }

  @override
  String get inferenceProfileSkillsSection => 'Compétences automatisées';

  @override
  String get inferenceProfileSkillSummarizeRecording =>
      'Résumé de l\'enregistrement';

  @override
  String get inferenceProfileSkillTranscribe => 'Transcription audio';

  @override
  String get inferenceProfileSkillTranscribeTaskContext =>
      'Transcription (contexte de la tâche)';

  @override
  String inferenceProfileSkillUsesModel(String slotName) {
    return 'Utilise l’emplacement $slotName';
  }

  @override
  String get inferenceProfilesTitle => 'Profils d\'inférence';

  @override
  String get inferenceProfileThinkBeforeAnswering =>
      'Réfléchir avant de répondre';

  @override
  String get inferenceProfileThinkBeforeAnsweringDescription =>
      'Le modèle réfléchit d\'abord au problème : des réponses plus approfondies, mais plus lentes et plus de jetons.';

  @override
  String get inferenceProfileThinking => 'Modèle par défaut';

  @override
  String get inferenceProfileThinkingHighEnd => 'Modèle haut de gamme';

  @override
  String get inferenceProfileThinkingLevel => 'Niveau de réflexion';

  @override
  String get inferenceProfileThinkingRequired =>
      'Un modèle par défaut est requis';

  @override
  String get inferenceProfileTranscription => 'Transcription';

  @override
  String get inferenceProfileUnavailable => 'Profil d’inférence indisponible';

  @override
  String get inputDataTypeAudioFilesDescription =>
      'Utiliser des fichiers audio comme entrée';

  @override
  String get inputDataTypeAudioFilesName => 'Fichiers audio';

  @override
  String get inputDataTypeImagesDescription =>
      'Utiliser des images comme entrée';

  @override
  String get inputDataTypeImagesName => 'Images';

  @override
  String get inputDataTypeTaskDescription =>
      'Utiliser la tâche actuelle comme entrée';

  @override
  String get inputDataTypeTaskName => 'Tâche';

  @override
  String get inputDataTypeTasksListDescription =>
      'Utiliser une liste de tâches comme entrée';

  @override
  String get inputDataTypeTasksListName => 'Liste de tâches';

  @override
  String get insightsChartCompareCaption => 'Cette période vs la précédente';

  @override
  String get insightsChartCompareCaptionPartial =>
      'Cette période jusqu\'ici vs la précédente';

  @override
  String get insightsChartCompareHint =>
      'Comparaison affichée dans le tableau ci-dessous';

  @override
  String get insightsChartCumulativeCaption => 'Total cumulé sur la période';

  @override
  String get insightsChartCumulativeShort =>
      'Pas encore assez de jours pour un total cumulé';

  @override
  String get insightsChartDailyCaption => 'Temps par jour';

  @override
  String get insightsChartHourlyCaption => 'Temps par heure';

  @override
  String get insightsChartPerDay => 'Par jour';

  @override
  String get insightsChartPerHour => 'Par heure';

  @override
  String get insightsChartPerWeek => 'Par semaine';

  @override
  String get insightsChartRunningTotal => 'Total cumulé';

  @override
  String get insightsChartTitle => 'Temps par catégorie';

  @override
  String get insightsChartWeeklyCaption => 'Temps par semaine';

  @override
  String get insightsChooseFocusCategories =>
      'Choisir les catégories de concentration';

  @override
  String get insightsCompare => 'Comparer';

  @override
  String get insightsCompareFullPeriod => 'période entière';

  @override
  String get insightsComparePrevious => 'Précédent';

  @override
  String get insightsCompareSameDays => 'mêmes jours';

  @override
  String get insightsCompareTooltip => 'Comparer avec la période précédente';

  @override
  String get insightsCompareVs => 'vs';

  @override
  String get insightsDeletedCategory => 'Catégorie supprimée';

  @override
  String get insightsDeltaNew => 'nouveau';

  @override
  String get insightsEmptyBody =>
      'Le temps que tu suis sur tes notes et tâches apparaîtra ici.';

  @override
  String get insightsEmptyChart => 'Aucune donnée sur cette période';

  @override
  String get insightsEmptyPreviousPeriod => 'Voir la période précédente';

  @override
  String get insightsEmptyShowYear => 'Voir cette année';

  @override
  String get insightsEmptyTitle => 'Aucun temps suivi sur cette période';

  @override
  String get insightsFocusCategoriesEmpty =>
      'Aucune catégorie active pour le moment.';

  @override
  String get insightsFocusCategoriesTitle => 'Catégories de concentration';

  @override
  String get insightsKpiFocus => 'CONCENTRATION';

  @override
  String get insightsKpiFocusHelp => 'Catégories que tu suis';

  @override
  String get insightsKpiOther => 'AUTRE';

  @override
  String get insightsKpiOtherHelp => 'Tout le reste';

  @override
  String insightsKpiTopCategory(String category, String share) {
    return 'Surtout sur $category · $share';
  }

  @override
  String get insightsKpiTotal => 'TOTAL';

  @override
  String get insightsLoadError => 'Impossible de charger les données de temps';

  @override
  String get insightsOtherCategories => 'Autre';

  @override
  String get insightsPartialWeek => 'semaine partielle';

  @override
  String get insightsPeriodDay => 'Jour';

  @override
  String get insightsPeriodJump => 'Aller à une date';

  @override
  String get insightsPeriodMonth => 'Mois';

  @override
  String get insightsPeriodNext => 'Période suivante';

  @override
  String get insightsPeriodPrevious => 'Période précédente';

  @override
  String get insightsPeriodQuarter => 'Trimestre';

  @override
  String get insightsPeriodToDateSuffix => 'jusqu\'ici';

  @override
  String get insightsPeriodWeek => 'Semaine';

  @override
  String get insightsPeriodYear => 'Année';

  @override
  String get insightsRangeMonthToDate => 'Ce mois-ci jusqu\'ici';

  @override
  String get insightsRangeMtd => 'Ce mois-ci';

  @override
  String get insightsRangeYearToDate => 'Cette année jusqu\'ici';

  @override
  String get insightsRangeYtd => 'Cette année';

  @override
  String get insightsRefreshError =>
      'Échec de l\'actualisation — affichage des dernières données chargées';

  @override
  String get insightsTableAvgPerDay => 'MOY./JOUR';

  @override
  String get insightsTableCategory => 'CATÉGORIE';

  @override
  String get insightsTableCompareNote =>
      'Évolution par rapport à la période précédente';

  @override
  String get insightsTableCurrent => 'ACTUEL';

  @override
  String get insightsTableDelta => 'Évolution';

  @override
  String get insightsTablePrevious => 'PRÉCÉDENT';

  @override
  String get insightsTableShare => 'PART';

  @override
  String get insightsTableTotal => 'TOTAL';

  @override
  String get insightsTimeAnalysisTitle => 'Analyse du temps';

  @override
  String get insightsUncategorized => 'Sans catégorie';

  @override
  String get journalCopyImageLabel => 'Copier l\'image';

  @override
  String get journalDateFromLabel => 'Date de début :';

  @override
  String get journalDateInvalid => 'Plage de dates invalide';

  @override
  String get journalDateLabel => 'Date';

  @override
  String get journalDateNowButton => 'Maintenant';

  @override
  String get journalDateSaveButton => 'Enregistrer';

  @override
  String get journalDateTimeRangeTitle => 'Date et heure';

  @override
  String get journalDateToLabel => 'Date de fin :';

  @override
  String get journalDeleteConfirm => 'Oui, supprimer cette entrée';

  @override
  String get journalDeleteFailed =>
      'Impossible de supprimer l\'entrée — réessaie';

  @override
  String get journalDeleteHint => 'Supprimer l\'entrée';

  @override
  String get journalDeleteQuestion =>
      'Veux-tu vraiment supprimer cette entrée ?';

  @override
  String get journalDurationLabel => 'Durée';

  @override
  String get journalEndDateLabel => 'Date de fin';

  @override
  String get journalEndsAnotherDayHint => 'Choisis une date de fin distincte';

  @override
  String get journalEndsAnotherDayLabel => 'Se termine un autre jour';

  @override
  String get journalEndTimeLabel => 'Heure de fin';

  @override
  String get journalEntryExpandLabel => 'Développer l’entrée';

  @override
  String get journalFilterEntryTypesTitle => 'Types d\'entrée';

  @override
  String get journalFilterFlagged => 'Suivis';

  @override
  String get journalFilterPrivate => 'Privés';

  @override
  String get journalFilterShowTitle => 'Afficher';

  @override
  String get journalFilterStarred => 'Favoris';

  @override
  String get journalFilterTitle => 'Filtrer le journal';

  @override
  String get journalHideLinkHint => 'Masquer le lien';

  @override
  String get journalHideMapHint => 'Masquer la carte';

  @override
  String get journalLinkedEntriesActivityFilterAudio => 'Audio';

  @override
  String get journalLinkedEntriesActivityFilterCode => 'Code';

  @override
  String get journalLinkedEntriesActivityFilterImages => 'Images';

  @override
  String get journalLinkedEntriesActivityFilterTimer => 'Minuteur';

  @override
  String get journalLinkedEntriesActivityFilterVideos => 'Vidéos';

  @override
  String get journalLinkedEntriesFilterModalTitle => 'Filtrer et trier';

  @override
  String get journalLinkedEntriesShowFlaggedOnly =>
      'Afficher uniquement les entrées suivies';

  @override
  String get journalLinkedEntriesShowHidden => 'Afficher les entrées masquées';

  @override
  String get journalLinkedEntriesSortLabel => 'Trier par';

  @override
  String get journalLinkedEntriesSortNewestFirst => 'Plus récent d\'abord';

  @override
  String get journalLinkedEntriesSortOldestFirst => 'Plus ancien d\'abord';

  @override
  String get journalLinkedFromLabel => 'Lié depuis :';

  @override
  String get journalLinkFromHint => 'Lié depuis';

  @override
  String get journalLinkToHint => 'Lié à';

  @override
  String journalOvernightNextDay(String date) {
    return 'Fin $date (jour suivant)';
  }

  @override
  String get journalPrivateTooltip => 'Privé';

  @override
  String get journalSearchHint => 'Rechercher journal...';

  @override
  String get journalSetEndDateTimeNowSemantic =>
      'Définir la date et l’heure de fin sur maintenant';

  @override
  String get journalSetStartDateTimeNowSemantic =>
      'Définir la date et l’heure de début sur maintenant';

  @override
  String get journalShareHint => 'Partager';

  @override
  String get journalShowLinkHint => 'Afficher le lien';

  @override
  String get journalShowMapHint => 'Afficher la carte';

  @override
  String get journalStartDateLabel => 'Date de début';

  @override
  String get journalStartTimeLabel => 'Heure de début';

  @override
  String get journalTodayButton => 'Aujourd\'hui';

  @override
  String get journalToggleFlaggedTitle => 'Signalé';

  @override
  String get journalTogglePrivateTitle => 'Privé';

  @override
  String get journalToggleStarredTitle => 'Favori';

  @override
  String get journalUnlinkConfirm => 'Oui, dissocier l\'entrée';

  @override
  String get journalUnlinkHint => 'Dissocier';

  @override
  String get journalUnlinkQuestion =>
      'Es-tu sûr de vouloir dissocier cette entrée ?';

  @override
  String get keyboardCommandActivate => 'Activer l’élément ciblé';

  @override
  String get keyboardCommandCategoryCreation => 'Création';

  @override
  String get keyboardCommandCategoryEditing => 'Modification';

  @override
  String get keyboardCommandCategoryGeneral => 'Général';

  @override
  String get keyboardCommandCategoryListsAndControls => 'Listes et commandes';

  @override
  String get keyboardCommandCategoryNavigation => 'Navigation';

  @override
  String get keyboardCommandCategoryView => 'Affichage';

  @override
  String get keyboardCommandCreateInContext => 'Créer dans la vue actuelle';

  @override
  String get keyboardCommandFocusSearch => 'Cibler la recherche';

  @override
  String get keyboardCommandMoveDown => 'Déplacer l’élément ciblé vers le bas';

  @override
  String get keyboardCommandMoveUp => 'Déplacer l’élément ciblé vers le haut';

  @override
  String keyboardCommandNavigate(String destination) {
    return 'Aller à $destination';
  }

  @override
  String get keyboardCommandNextRegion => 'Cibler le volet suivant';

  @override
  String get keyboardCommandOpenPalette => 'Ouvrir la palette de commandes';

  @override
  String get keyboardCommandPageDown => 'Descendre d’une page';

  @override
  String get keyboardCommandPageUp => 'Monter d’une page';

  @override
  String get keyboardCommandPreviousRegion => 'Cibler le volet précédent';

  @override
  String get keyboardCommandRefresh => 'Actualiser la vue actuelle';

  @override
  String get keyboardCommandRename => 'Renommer l’élément ciblé';

  @override
  String get keyboardCommandSelectFirst => 'Sélectionner le premier élément';

  @override
  String get keyboardCommandSelectLast => 'Sélectionner le dernier élément';

  @override
  String get keyboardCommandSelectNext => 'Sélectionner l’élément suivant';

  @override
  String get keyboardCommandSelectPrevious =>
      'Sélectionner l’élément précédent';

  @override
  String get keyboardCommandToggle => 'Basculer l’élément ciblé';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyArrowDown => 'Flèche vers le bas';

  @override
  String get keyboardKeyArrowLeft => 'Flèche gauche';

  @override
  String get keyboardKeyArrowRight => 'Flèche droite';

  @override
  String get keyboardKeyArrowUp => 'Flèche vers le haut';

  @override
  String get keyboardKeyControl => 'Ctrl';

  @override
  String get keyboardKeyDelete => 'Suppr';

  @override
  String get keyboardKeyEnd => 'Fin';

  @override
  String get keyboardKeyEnter => 'Entrée';

  @override
  String get keyboardKeyEscape => 'Échap';

  @override
  String get keyboardKeyHome => 'Début';

  @override
  String get keyboardKeyMinus => 'Moins';

  @override
  String get keyboardKeyOr => 'ou';

  @override
  String get keyboardKeyPageDown => 'Page suivante';

  @override
  String get keyboardKeyPageUp => 'Page précédente';

  @override
  String get keyboardKeyPlus => 'Plus';

  @override
  String get keyboardKeyShift => 'Maj';

  @override
  String get keyboardKeySpace => 'Espace';

  @override
  String get keyboardResizeDividerLabel => 'Redimensionner les volets';

  @override
  String keyboardResizeDividerValue(int value, int min, int max) {
    return 'Redimensionner les volets, $value pixels. Plage de $min à $max pixels.';
  }

  @override
  String get keyboardShortcutsNoResults =>
      'Aucun raccourci ne correspond à ta recherche';

  @override
  String get keyboardShortcutsSearchHint => 'Rechercher des raccourcis…';

  @override
  String get keyboardShortcutsSubtitle =>
      'Toutes les commandes de l’application de bureau et leurs combinaisons de touches actuelles.';

  @override
  String get keyboardShortcutsTitle => 'Raccourcis clavier';

  @override
  String knowledgeGraphAgeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'il y a 1 jour',
    );
    return '$_temp0';
  }

  @override
  String knowledgeGraphAgeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count mois',
      one: 'il y a 1 mois',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeToday => 'Aujourd’hui';

  @override
  String knowledgeGraphAgeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count semaines',
      one: 'il y a 1 semaine',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeYesterday => 'Hier';

  @override
  String get knowledgeGraphBack => 'Revenir';

  @override
  String get knowledgeGraphCloseDetails => 'Fermer les détails';

  @override
  String get knowledgeGraphDensity => 'Densité';

  @override
  String get knowledgeGraphDensityBalanced => 'Équilibrée';

  @override
  String get knowledgeGraphDensityCalm => 'Calme';

  @override
  String get knowledgeGraphDensityExplore => 'Explorer';

  @override
  String get knowledgeGraphEmpty => 'Aucun lien à explorer pour le moment';

  @override
  String get knowledgeGraphEntryLoadError =>
      'Impossible de charger cette entrée';

  @override
  String get knowledgeGraphEntryNotFound => 'Entrée introuvable';

  @override
  String get knowledgeGraphError =>
      'Impossible de charger le graphe de connaissances';

  @override
  String get knowledgeGraphFilterCategories => 'Catégories';

  @override
  String get knowledgeGraphFilterRecency => 'Récence';

  @override
  String get knowledgeGraphFilterRelations => 'Relations';

  @override
  String get knowledgeGraphFilters => 'Filtres';

  @override
  String get knowledgeGraphFilterTaskStatus => 'État de la tâche';

  @override
  String get knowledgeGraphFilterTypes => 'Types';

  @override
  String get knowledgeGraphForward => 'Suivant';

  @override
  String get knowledgeGraphLast30Days => '30 derniers jours';

  @override
  String get knowledgeGraphLast7Days => '7 derniers jours';

  @override
  String get knowledgeGraphLast90Days => '90 derniers jours';

  @override
  String knowledgeGraphLinkedSection(int count) {
    return 'LIÉS · $count';
  }

  @override
  String get knowledgeGraphMoreBelow => 'Voir plus bas';

  @override
  String get knowledgeGraphMoreLinks => 'Plus de liens';

  @override
  String knowledgeGraphNodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nœuds',
      one: '1 nœud',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphNodeTypeAiSummary => 'Résumé IA';

  @override
  String get knowledgeGraphNodeTypeAudioNote => 'Note audio';

  @override
  String get knowledgeGraphNodeTypeChecklist => 'Liste de contrôle';

  @override
  String get knowledgeGraphNodeTypeChecklistItem => 'Élément de liste';

  @override
  String get knowledgeGraphNodeTypeNote => 'Note';

  @override
  String get knowledgeGraphNodeTypePhoto => 'Photo';

  @override
  String get knowledgeGraphNodeTypeProject => 'Projet';

  @override
  String get knowledgeGraphNodeTypeRating => 'Évaluation';

  @override
  String get knowledgeGraphNodeTypeTask => 'Tâche';

  @override
  String get knowledgeGraphOneHop => '1 niveau';

  @override
  String get knowledgeGraphOpenDetails => 'Ouvrir les détails';

  @override
  String get knowledgeGraphOpenPhoto => 'Afficher la photo en plein écran';

  @override
  String knowledgeGraphPhotosSection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'PHOTOS · $count',
      one: 'PHOTO · 1',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphRecenter => 'Recentrer';

  @override
  String get knowledgeGraphRecentToOlder => 'Récent → ancien';

  @override
  String get knowledgeGraphRelationAiSource => 'Source IA';

  @override
  String get knowledgeGraphRelationAssociation => 'Entrée liée';

  @override
  String get knowledgeGraphRelationChecklist => 'Liste de contrôle';

  @override
  String get knowledgeGraphRelationInProject => 'Dans le projet';

  @override
  String get knowledgeGraphRelationLinkedTask => 'Tâche liée';

  @override
  String get knowledgeGraphRelationNoteLog => 'Note / journal';

  @override
  String get knowledgeGraphRelationRating => 'Évaluation';

  @override
  String get knowledgeGraphSummarySection => 'RÉSUMÉ';

  @override
  String get knowledgeGraphTitle => 'Graphe de connaissances';

  @override
  String get knowledgeGraphTooltip => 'Explorer les liens';

  @override
  String get knowledgeGraphTopologyOverview => 'Vue d’ensemble de la topologie';

  @override
  String get knowledgeGraphTwoHops => '2 niveaux';

  @override
  String get knowledgeGraphViewConnections => 'Connexions';

  @override
  String get knowledgeGraphViewGraph => 'Graphe';

  @override
  String knowledgeGraphWalkHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nœuds',
      one: '1 nœud',
    );
    return 'Touche un nœud pour avancer · $_temp0';
  }

  @override
  String get linkBlocksCycleErrorMessage =>
      'Cela créerait un cycle de blocage — choisis une autre tâche.';

  @override
  String linkCreatedMessage(String relation, String title) {
    return '$relation : $title';
  }

  @override
  String get linkCreatedUndo => 'Annuler';

  @override
  String get linkCreateFailedMessage =>
      'Impossible de créer le lien. Réessaie.';

  @override
  String get linkedTaskImageBadge => 'De la tâche liée';

  @override
  String get linkedTasksAdd => 'Ajouter une tâche liée';

  @override
  String get linkedTasksAddHint => 'Nomme une nouvelle tâche ou trouves-en une';

  @override
  String get linkedTasksAddTitle => 'Quelle est la tâche ?';

  @override
  String linkedTasksAlreadyLinked(String relation) {
    return 'Déjà liée · $relation';
  }

  @override
  String get linkedTasksCreated => 'Créée et liée';

  @override
  String linkedTasksCreateNamed(String title) {
    return 'Créer « $title »';
  }

  @override
  String get linkedTasksEdit => 'Modifier les tâches liées';

  @override
  String get linkedTasksLinked => 'Liée';

  @override
  String get linkedTasksLinkHeading => 'Lier une tâche existante';

  @override
  String get linkedTasksMoreRelations => 'Plus…';

  @override
  String get linkedTasksOrLinkHeading => 'Ou lier une tâche existante';

  @override
  String get linkedTasksRelationQuestion => 'Quel est leur lien ?';

  @override
  String get linkedTasksRemove => 'Supprimer le lien';

  @override
  String get linkedTasksRemoved => 'Lien supprimé';

  @override
  String linkedTasksShowAll(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String get linkedTasksTitle => 'Tâches liées';

  @override
  String get linkPhraseBasic => 'Associée';

  @override
  String get linkPhraseBlocksInverse => 'Bloquée par';

  @override
  String get linkPhraseBlocksPrimary => 'Bloque';

  @override
  String get linkPhraseDuplicatesInverse => 'Dupliquée par';

  @override
  String get linkPhraseDuplicatesPrimary => 'Duplique';

  @override
  String get linkPhraseFixesInverse => 'Corrigée par';

  @override
  String get linkPhraseFixesPrimary => 'Corrige';

  @override
  String get linkPhraseFollowsUpInverse => 'Suite';

  @override
  String get linkPhraseFollowsUpPrimary => 'Fait suite à';

  @override
  String get linkPhraseSupersedesInverse => 'Remplacée par';

  @override
  String get linkPhraseSupersedesPrimary => 'Remplace';

  @override
  String get linkSentenceBasic => 'Elles sont simplement liées';

  @override
  String get linkSentenceBlocksInverse =>
      'Elle doit être faite avant cette tâche';

  @override
  String get linkSentenceBlocksPrimary =>
      'Cette tâche doit être faite avant elle';

  @override
  String get linkSentenceDuplicatesInverse => 'C’est un doublon de cette tâche';

  @override
  String get linkSentenceDuplicatesPrimary => 'Cette tâche en est un doublon';

  @override
  String get linkSentenceFixesInverse => 'Elle corrige cette tâche';

  @override
  String get linkSentenceFixesPrimary => 'Cette tâche la corrige';

  @override
  String get linkSentenceFollowsUpInverse => 'Elle vient après cette tâche';

  @override
  String get linkSentenceFollowsUpPrimary => 'Cette tâche vient après elle';

  @override
  String get linkSentenceSupersedesInverse => 'Elle remplace cette tâche';

  @override
  String get linkSentenceSupersedesPrimary => 'Cette tâche la remplace';

  @override
  String linkSummaryBasic(Object target) {
    return 'Cette tâche est liée à $target';
  }

  @override
  String linkSummaryBlocksInverse(Object target) {
    return 'Cette tâche est bloquée par $target';
  }

  @override
  String linkSummaryBlocksPrimary(Object target) {
    return 'Cette tâche bloque $target';
  }

  @override
  String linkSummaryDuplicatesInverse(Object target) {
    return 'Cette tâche est dupliquée par $target';
  }

  @override
  String linkSummaryDuplicatesPrimary(Object target) {
    return 'Cette tâche duplique $target';
  }

  @override
  String linkSummaryFixesInverse(Object target) {
    return 'Cette tâche est corrigée par $target';
  }

  @override
  String linkSummaryFixesPrimary(Object target) {
    return 'Cette tâche corrige $target';
  }

  @override
  String linkSummaryFollowsUpInverse(Object target) {
    return 'Cette tâche a pour suivi $target';
  }

  @override
  String linkSummaryFollowsUpPrimary(Object target) {
    return 'Cette tâche donne suite à $target';
  }

  @override
  String get linkSummaryNewTaskBasic =>
      'Cette tâche est liée à la nouvelle tâche';

  @override
  String get linkSummaryNewTaskBlocksInverse =>
      'La nouvelle tâche bloque cette tâche';

  @override
  String get linkSummaryNewTaskBlocksPrimary =>
      'Cette tâche bloque la nouvelle tâche';

  @override
  String get linkSummaryNewTaskDuplicatesInverse =>
      'La nouvelle tâche duplique cette tâche';

  @override
  String get linkSummaryNewTaskDuplicatesPrimary =>
      'Cette tâche duplique la nouvelle tâche';

  @override
  String get linkSummaryNewTaskFixesInverse =>
      'La nouvelle tâche corrige cette tâche';

  @override
  String get linkSummaryNewTaskFixesPrimary =>
      'Cette tâche corrige la nouvelle tâche';

  @override
  String get linkSummaryNewTaskFollowsUpInverse =>
      'La nouvelle tâche donne suite à cette tâche';

  @override
  String get linkSummaryNewTaskFollowsUpPrimary =>
      'Cette tâche donne suite à la nouvelle tâche';

  @override
  String get linkSummaryNewTaskSupersedesInverse =>
      'La nouvelle tâche remplace cette tâche';

  @override
  String get linkSummaryNewTaskSupersedesPrimary =>
      'Cette tâche remplace la nouvelle tâche';

  @override
  String linkSummarySupersedesInverse(Object target) {
    return 'Cette tâche est remplacée par $target';
  }

  @override
  String linkSummarySupersedesPrimary(Object target) {
    return 'Cette tâche remplace $target';
  }

  @override
  String listenEpisodeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString épisodes',
      one: '1 épisode',
      zero: '0 épisodes',
    );
    return '$_temp0';
  }

  @override
  String get listenOpenInSpotify => 'Ouvrir dans Spotify';

  @override
  String listenPlayedFor(String duration) {
    return 'Écouté pendant $duration';
  }

  @override
  String listenSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString titres',
      one: '1 titre',
      zero: '0 titres',
    );
    return '$_temp0';
  }

  @override
  String get listPaneHideTooltip => 'Masquer la liste';

  @override
  String get listPaneShowTooltip => 'Afficher la liste';

  @override
  String get lockdownMenuActiveHeader => 'Limité';

  @override
  String get lockdownMenuClear => 'Quitter le mode limité';

  @override
  String get lockdownMenuHeader => 'Limiter à une catégorie';

  @override
  String get lockdownMenuNoCategories => 'Pas encore de catégories';

  @override
  String get lockdownMenuSemanticsLabel => 'Menu du mode limité';

  @override
  String get logbookEmptyHint =>
      'Crée ta première entrée pour commencer ton journal.';

  @override
  String get logbookEmptyTitle => 'Ton journal est vide';

  @override
  String get logbookNewEntriesHint => 'Les nouvelles entrées s’ouvriront ici.';

  @override
  String get logbookNoMatchesHint =>
      'Ajuste ta recherche ou tes filtres pour en voir plus.';

  @override
  String get logbookNoMatchesTitle => 'Aucune entrée ne correspond';

  @override
  String get loggingDomainAgentRuntime => 'Exécution des agents';

  @override
  String get loggingDomainAgentWorkflow => 'Flux des agents';

  @override
  String get loggingDomainAi => 'IA';

  @override
  String get loggingDomainCalendar => 'Calendrier et temps';

  @override
  String get loggingDomainChat => 'Chat';

  @override
  String get loggingDomainDailyOs => 'Daily OS';

  @override
  String get loggingDomainDatabase => 'Base de données';

  @override
  String get loggingDomainGeneral => 'Général';

  @override
  String get loggingDomainHabits => 'Habitudes';

  @override
  String get loggingDomainHealth => 'Santé';

  @override
  String get loggingDomainLabels => 'Étiquettes';

  @override
  String get loggingDomainLocation => 'Localisation';

  @override
  String get loggingDomainNavigation => 'Navigation';

  @override
  String get loggingDomainNotifications => 'Notifications';

  @override
  String get loggingDomainOnboarding => 'Onboarding et FTUE';

  @override
  String get loggingDomainPersistence => 'Persistance';

  @override
  String get loggingDomainRatings => 'Évaluations';

  @override
  String get loggingDomainScreenshots => 'Captures d\'écran';

  @override
  String get loggingDomainSettings => 'Paramètres';

  @override
  String get loggingDomainSpeech => 'Voix et audio';

  @override
  String get loggingDomainSync => 'Synchronisation';

  @override
  String get loggingDomainTasks => 'Tâches et listes';

  @override
  String get loggingDomainTheming => 'Thèmes';

  @override
  String get loggingDomainWhatsNew => 'Nouveautés';

  @override
  String get maintenanceCheckIntegrity =>
      'Vérifier l\'intégrité de la base de données';

  @override
  String get maintenanceCheckIntegrityDescription =>
      'Vérifie que les fichiers de la base de données sont intacts';

  @override
  String maintenanceCheckIntegrityFailed(String databases) {
    return 'Problèmes trouvés dans : $databases.';
  }

  @override
  String maintenanceCheckIntegrityOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count bases de données sont intactes.',
      one: 'La base de données est intacte.',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfill => 'Rattrapage complet';

  @override
  String maintenanceDeepBackfillComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements listés pour tes autres appareils',
      one: '$count enregistrement listé pour tes autres appareils',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfillConfirm => 'Oui, lancer';

  @override
  String get maintenanceDeepBackfillDescription =>
      'Compare chaque enregistrement avec tes autres appareils et comble les manques';

  @override
  String get maintenanceDeepBackfillMessage =>
      'Cela envoie à tes autres appareils la liste de tous les enregistrements de cet appareil, y compris ceux supprimés. Chacun la compare avec ses propres enregistrements, demande ce qui lui manque et renvoie ce qui manque à cet appareil. Tes autres appareils doivent être en ligne pour répondre.';

  @override
  String maintenanceDeepBackfillProgress(int advertised, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      advertised,
      locale: localeName,
      other: 'enregistrements listés',
      one: 'enregistrement listé',
    );
    return '$advertised $_temp0 sur $total';
  }

  @override
  String get maintenanceDeleteAgentDb =>
      'Supprimer la base de données des agents';

  @override
  String get maintenanceDeleteAgentDbDescription =>
      'Supprimer la base de données des agents et redémarrer l\'app';

  @override
  String get maintenanceDeleteDatabaseConfirm =>
      'Oui, supprimer la base de données';

  @override
  String maintenanceDeleteDatabaseQuestion(String databaseName) {
    return 'Es-tu sûr de vouloir supprimer la base de données $databaseName ?';
  }

  @override
  String get maintenanceDeleteEditorDb =>
      'Supprimer la base de données des brouillons';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Supprimer la base de données des brouillons de l\'éditeur';

  @override
  String get maintenanceDeleteSyncDb =>
      'Supprimer la base de données de synchronisation';

  @override
  String get maintenanceDeleteSyncDbDescription =>
      'Supprimer la base de données de synchronisation';

  @override
  String get maintenanceGenerateEmbeddings => 'Générer les embeddings';

  @override
  String get maintenanceGenerateEmbeddingsCategories => 'Catégories';

  @override
  String get maintenanceGenerateEmbeddingsConfirm => 'Oui, générer';

  @override
  String get maintenanceGenerateEmbeddingsDescription =>
      'Générer les embeddings pour les entrées des catégories sélectionnées';

  @override
  String maintenanceGenerateEmbeddingsProgress(
    int processed,
    int total,
    int embedded,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      embedded,
      locale: localeName,
      other: '$embedded embeddings générés',
      one: '1 embedding généré',
    );
    String _temp1 = intl.Intl.pluralLogic(
      embedded,
      locale: localeName,
      other: '$embedded embeddings générés',
      one: '1 embedding généré',
    );
    String _temp2 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$processed / $total entrées ($_temp0)',
      one: '$processed / $total entrée ($_temp1)',
    );
    return '$_temp2';
  }

  @override
  String get maintenancePopulatePhaseAgentEntities =>
      'Traitement des entités d\'agents...';

  @override
  String get maintenancePopulatePhaseAgentLinks =>
      'Traitement des liens d\'agents...';

  @override
  String get maintenancePopulatePhaseJournal =>
      'Traitement des entrées du journal...';

  @override
  String get maintenancePopulatePhaseLinks =>
      'Traitement des liens d\'entrées...';

  @override
  String get maintenancePopulateSequenceLog =>
      'Remplir le journal de séquence de synchronisation';

  @override
  String maintenancePopulateSequenceLogComplete(int count) {
    return '$count entrées indexées';
  }

  @override
  String get maintenancePopulateSequenceLogConfirm => 'Oui, remplir';

  @override
  String get maintenancePopulateSequenceLogDescription =>
      'Indexer les entrées existantes pour le support de rattrapage';

  @override
  String get maintenancePopulateSequenceLogMessage =>
      'Cela analysera toutes les entrées du journal et les ajoutera au journal de séquence de synchronisation. Cela permet les réponses de rattrapage pour les entrées créées avant l\'ajout de cette fonctionnalité.';

  @override
  String get maintenancePurgeDeleted => 'Purger les éléments supprimés';

  @override
  String get maintenancePurgeDeletedConfirm => 'Purger';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Purger définitivement tous les éléments supprimés';

  @override
  String get maintenancePurgeDeletedMessage =>
      'Es-tu sûr de vouloir purger tous les éléments supprimés ? Cette action est irréversible.';

  @override
  String get maintenancePurgeSentOutbox =>
      'Purger les anciens éléments envoyés de la boîte d\'envoi';

  @override
  String get maintenancePurgeSentOutboxConfirm => 'Oui, purger';

  @override
  String get maintenancePurgeSentOutboxDescription =>
      'Supprimer les lignes envoyées de la boîte d\'envoi datant de plus de 7 jours et récupérer l\'espace disque';

  @override
  String get maintenancePurgeSentOutboxQuestion =>
      'Purger les éléments de la boîte d\'envoi envoyés il y a plus de 7 jours ? Cela supprime les lignes déjà envoyées par lots et exécute VACUUM pour récupérer l\'espace disque. Les éléments en attente et en erreur sont conservés.';

  @override
  String get maintenanceRecreateFts5 => 'Recréer l\'index de texte intégral';

  @override
  String get maintenanceRecreateFts5Confirm => 'Oui, recréer l\'index';

  @override
  String get maintenanceRecreateFts5Description =>
      'Recréer l\'index de recherche en texte intégral';

  @override
  String get maintenanceRecreateFts5Message =>
      'Es-tu sûr de vouloir recréer l\'index de recherche en texte intégral ? Cela peut prendre un certain temps.';

  @override
  String get maintenanceRepairScreenshotPaths =>
      'Réparer le stockage des captures d’écran';

  @override
  String get maintenanceRepairScreenshotPathsDescription =>
      'Déplace les captures d’écran enregistrées par d’anciennes versions vers le bon dossier afin que l’analyse d’images par IA puisse les lire.';

  @override
  String maintenanceRepairScreenshotPathsResult(
    int repaired,
    int missing,
    int conflicts,
    int failed,
  ) {
    return 'Réparation des captures d’écran terminée : $repaired corrigées, $missing manquantes, $conflicts conflits, $failed échecs.';
  }

  @override
  String get maintenanceRestoreMissingSleep => 'Restaurer le sommeil manquant';

  @override
  String get maintenanceRestoreMissingSleepDescription =>
      'Reconstitue le sommeil léger des nuits passées, qu\'une version plus ancienne omettait du graphique Endormi.';

  @override
  String maintenanceRestoreMissingSleepResult(
    int created,
    int scanned,
    int failed,
  ) {
    return 'Sommeil restauré : $created ajoutées sur $scanned vérifiées, $failed en échec.';
  }

  @override
  String get maintenanceReSync => 'Historique des messages';

  @override
  String get maintenanceReSyncAgentEntities => 'Entités d\'agent';

  @override
  String get maintenanceReSyncAgentLinks => 'Liens d’agents';

  @override
  String get maintenanceReSyncCompleteDescription =>
      'Tes autres appareils les recevront quand la synchronisation aura rattrapé son retard.';

  @override
  String get maintenanceReSyncCompleteTitle => 'Messages mis en attente';

  @override
  String get maintenanceReSyncCustom => 'Personnalisé';

  @override
  String get maintenanceReSyncDescription =>
      'Mettre les messages en attente pour tes autres appareils';

  @override
  String get maintenanceReSyncEntityTypes => 'Types d\'entités';

  @override
  String get maintenanceReSyncEverything => 'Tout';

  @override
  String get maintenanceReSyncFailed =>
      'Impossible de mettre les messages en attente. Réessaie.';

  @override
  String get maintenanceReSyncInvalidRange => 'Le début doit précéder la fin';

  @override
  String get maintenanceReSyncJournalEntities => 'Entrées du journal';

  @override
  String get maintenanceReSyncLast30Days => '30 derniers jours';

  @override
  String maintenanceReSyncPartialDescription(int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed entrées ont échoué. Réessaie uniquement ces entrées.',
      one: '1 entrée a échoué. Réessaie uniquement cette entrée.',
    );
    return '$_temp0';
  }

  @override
  String maintenanceReSyncPartialTitle(int succeeded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      succeeded,
      locale: localeName,
      other: '$succeeded messages',
      one: '1 message',
    );
    return '$_temp0 sur $total mis en attente';
  }

  @override
  String get maintenanceReSyncRetryFailed => 'Réessayer les entrées échouées';

  @override
  String get maintenanceReSyncSelectAtLeastOne =>
      'Sélectionne au moins un type d\'entité';

  @override
  String get maintenanceReSyncSending => 'Préparation des messages';

  @override
  String get maintenanceReSyncStart => 'Démarrer';

  @override
  String get maintenanceSyncDefinitions =>
      'Synchroniser les mesurables, tableaux de bord, habitudes, catégories et paramètres IA';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Synchroniser les mesurables, tableaux de bord, habitudes, catégories et paramètres IA';

  @override
  String markdownRemoteImageBlocked(String host) {
    return 'Image de $host non chargée';
  }

  @override
  String get matrixStatsConflicts => 'Conflits';

  @override
  String get matrixStatsCopyDiagnostics => 'Copier les diagnostics';

  @override
  String get matrixStatsCopyDiagnosticsTooltip =>
      'Copier les diagnostics de synchronisation dans le presse-papiers';

  @override
  String get matrixStatsDbApplied => 'Base de données appliquée';

  @override
  String get matrixStatsDbApply => 'Application à la base de données';

  @override
  String get matrixStatsDbIgnoredVectorClock =>
      'Ignoré par la base de données (VectorClock)';

  @override
  String get matrixStatsDbMissingBase => 'Base absente dans la BD';

  @override
  String matrixStatsDbMissingBaseValue(Object count) {
    return 'Base absente dans la BD : $count';
  }

  @override
  String get matrixStatsDiagnostics => 'Diagnostics';

  @override
  String matrixStatsDroppedByType(Object type) {
    return 'Abandonné ($type)';
  }

  @override
  String get matrixStatsEntryLinkNoops => 'Opérations nulles EntryLink';

  @override
  String get matrixStatsForceRescan => 'Forcer la nouvelle analyse';

  @override
  String get matrixStatsForceRescanTooltip =>
      'Forcer la nouvelle analyse et le rattrapage maintenant';

  @override
  String get matrixStatsLastIgnored => 'Derniers ignorés :';

  @override
  String get matrixStatsLegendTooltip =>
      'Légende :\n• dbApplied = lignes écrites dans la base de données\n• dbIgnoredByVectorClock = données entrantes anciennes ou identiques ignorées par la base de données\n• conflictsCreated = horloges vectorielles concurrentes enregistrées\n• dbMissingBase = ignoré en attendant une dépendance manquante\n• dbEntryLinkNoop = lien déjà présent, rien d’écrit\n• droppedByType.<type> = abandons par type après tentatives ou ignorance des anciens messages\n• queueActive = événements entrants restant à appliquer\n• signalConnectivity = relances de synchronisation après le retour de la connexion';

  @override
  String get matrixStatsQueueActive => 'File d\'attente (active)';

  @override
  String get matrixStatsRefresh => 'Actualiser';

  @override
  String get matrixStatsRefreshDiagnosticsTooltip =>
      'Actualiser les diagnostics';

  @override
  String get matrixStatsRetryNow => 'Réessayer maintenant';

  @override
  String get matrixStatsRetryNowTooltip =>
      'Réessayer maintenant les échecs en attente';

  @override
  String get matrixStatsSignals => 'Signaux';

  @override
  String get matrixStatsSignalsConnectivity => 'Signaux (connectivité)';

  @override
  String get matrixStatsTopKpis => 'Indicateurs clés';

  @override
  String get measurableChoiceNotFound => 'Choix supprimé';

  @override
  String get measurableDeleteConfirm => 'Oui, supprimer cet élément mesurable';

  @override
  String get measurableDeleteQuestion =>
      'Veux-tu supprimer ce type de données mesurables ?';

  @override
  String get measurableNotFound => 'Élément mesurable introuvable';

  @override
  String get measurementChoicePrompt => 'Choisis-en un';

  @override
  String measurementChoiceSelectSemantic(String title) {
    return 'Sélectionner $title';
  }

  @override
  String get measurementCommentHint => 'Ajoute une note (facultatif)';

  @override
  String get measurementCommentSemantic => 'Commentaire, facultatif';

  @override
  String measurementObservedAtChangeSemantic(String dateTime) {
    return 'Observé le $dateTime. Modifier la date et l’heure.';
  }

  @override
  String get measurementQuickAddLabel => 'Saisie rapide';

  @override
  String measurementQuickLogSemantic(String value) {
    return 'Enregistrer $value immédiatement';
  }

  @override
  String get measurementSaveError =>
      'Impossible d’enregistrer cette mesure. Réessaie.';

  @override
  String get measurementSetObservedAtNowSemantic =>
      'Utiliser la date et l’heure actuelles pour l’observation';

  @override
  String get measurementTimeLabel => 'Heure';

  @override
  String measurementValueSemantic(String measurable) {
    return 'Valeur pour $measurable';
  }

  @override
  String get mediaShowInFileExplorerAction =>
      'Afficher dans l\'Explorateur de fichiers';

  @override
  String get mediaShowInFilesAction => 'Afficher dans Fichiers';

  @override
  String get mediaShowInFinderAction => 'Afficher dans le Finder';

  @override
  String get medicationChoose => 'Choisir dans Apple Santé';

  @override
  String get medicationDose => 'Dose habituelle par jour';

  @override
  String get medicationFailed =>
      'Les médicaments n’ont pas pu être lus. Réessaie.';

  @override
  String get medicationHelp =>
      'Choisis les médicaments de cette habitude et indique ta dose habituelle. Elle est cochée quand tous ont été pris ce jour-là.';

  @override
  String get medicationNone =>
      'Lotti ne voit encore aucun médicament. Choisis dans Apple Santé ceux qu’elle peut lire.';

  @override
  String get medicationTitle => 'Médicaments d’Apple Santé';

  @override
  String get modalityAudioDescription => 'Capacités de traitement audio';

  @override
  String get modalityAudioName => 'Audio';

  @override
  String get modalityImageDescription => 'Capacités de traitement d\'image';

  @override
  String get modalityImageName => 'Image';

  @override
  String get modalityTextDescription =>
      'Contenu et traitement basés sur le texte';

  @override
  String get modalityTextName => 'Texte';

  @override
  String get modelAddPageTitle => 'Ajouter un modèle';

  @override
  String get modelChoiceAnswerer => 'Qui répond ?';

  @override
  String modelChoiceAnswers(String model) {
    return '$model répond';
  }

  @override
  String get modelChoiceInTheCloud => 'Dans le cloud';

  @override
  String get modelChoiceOnThisDevice => 'Sur cet appareil';

  @override
  String get modelChoiceRunsHere => 's’exécute sur cet appareil';

  @override
  String modelChoiceSentTo(String provider) {
    return 'envoyé à $provider';
  }

  @override
  String get modelChoiceUsual => 'ton modèle habituel';

  @override
  String get modelChoiceWriter => 'Qui l’écrit ?';

  @override
  String get modelEditBackTooltip => 'Retour';

  @override
  String get modelEditDescriptionHint => 'Décris ce modèle';

  @override
  String get modelEditDescriptionLabel => 'Description';

  @override
  String get modelEditDisplayNameHint => 'Un nom familier pour ce modèle';

  @override
  String get modelEditDisplayNameLabel => 'Nom d\'affichage';

  @override
  String get modelEditFunctionCallingDescription =>
      'Ce modèle prend en charge l\'appel de fonctions et d\'outils.';

  @override
  String get modelEditFunctionCallingLabel => 'Appel de fonctions';

  @override
  String get modelEditGeminiThinkingModeLabel => 'Mode de réflexion Gemini';

  @override
  String get modelEditInputModalitiesHint => 'Sélectionner les types d\'entrée';

  @override
  String get modelEditInputModalitiesLabel => 'Modalités d\'entrée';

  @override
  String get modelEditLoadError =>
      'Échec du chargement de la configuration du modèle';

  @override
  String get modelEditMaxTokensHint => 'Optionnel — laisser vide pour illimité';

  @override
  String get modelEditMaxTokensLabel =>
      'Nombre maximal de jetons de complétion';

  @override
  String get modelEditModalityNoneSelected => 'Aucun sélectionné';

  @override
  String get modelEditOutputModalitiesHint =>
      'Sélectionner les types de sortie';

  @override
  String get modelEditOutputModalitiesLabel => 'Modalités de sortie';

  @override
  String get modelEditPageTitle => 'Modifier le modèle';

  @override
  String get modelEditProviderHint => 'Sélectionner un fournisseur';

  @override
  String get modelEditProviderLabel => 'Fournisseur';

  @override
  String get modelEditProviderModelIdHint => 'ex. gpt-4-turbo';

  @override
  String get modelEditProviderModelIdLabel => 'ID modèle du fournisseur';

  @override
  String get modelEditReasoningDescription =>
      'Ce modèle peut réfléchir avant de répondre. Pour les modèles pris en charge, tu choisis dans le profil combien il réfléchit.';

  @override
  String get modelEditReasoningLabel => 'Capable de réfléchir';

  @override
  String get modelEditSectionCapabilities => 'Capacités';

  @override
  String get modelEditSectionIdentity => 'Identité';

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
    return '$count modèle$_temp0 sélectionné$_temp1';
  }

  @override
  String get momentAnswerHint => 'Prends ton temps';

  @override
  String get momentAnswerLabel => 'Ta réponse';

  @override
  String get momentAnswerNotSaved => 'Ta réponse n’est pas enregistrée.';

  @override
  String get momentAnswerSave => 'Enregistrer l’entrée';

  @override
  String momentMissingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes n’ont pas pu être ajoutées',
      one: '1 personne n’a pas pu être ajoutée',
    );
    return '$_temp0';
  }

  @override
  String momentMissingPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos ou vidéos n’ont pas pu être ajoutées',
      one: '1 photo ou vidéo n’a pas pu être ajoutée',
    );
    return '$_temp0';
  }

  @override
  String momentNoteMood(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'veryUnpleasant': 'très désagréable',
        'unpleasant': 'désagréable',
        'slightlyUnpleasant': 'un peu désagréable',
        'slightlyPleasant': 'un peu agréable',
        'pleasant': 'agréable',
        'veryPleasant': 'très agréable',
        'other': 'neutre',
      },
    );
    return 'Humeur : $_temp0';
  }

  @override
  String momentNotePlace(String places) {
    return 'Lieu : $places';
  }

  @override
  String get momentNotesLabel => 'Quelque chose à ajouter ?';

  @override
  String momentNoteSteps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString pas',
      one: '1 pas',
    );
    return '$_temp0';
  }

  @override
  String momentNoteWith(String names) {
    return 'Avec : $names';
  }

  @override
  String get momentNoteWorkout => 'Entraînement';

  @override
  String get momentNotSaved => 'Le brouillon n’est pas enregistré.';

  @override
  String momentPhotoRemove(int number) {
    return 'Retirer la photo $number';
  }

  @override
  String get momentPick => 'Choisir un moment';

  @override
  String get momentPickFailed => 'Impossible d’ouvrir les suggestions';

  @override
  String get momentPickHint =>
      'Parmi les suggestions de journal d’Apple. Lotti ne voit que ton choix.';

  @override
  String get momentPicturesTitle => 'Photos et vidéos';

  @override
  String get momentPlaceOnMap => 'Un lieu sur la carte';

  @override
  String get momentPlaceRemove => 'Retirer le lieu';

  @override
  String get momentQuestionTitle => 'Une question pour toi';

  @override
  String get momentReopen => 'Rouvrir';

  @override
  String momentSaving(int number, int total) {
    return 'Ajout $number sur $total';
  }

  @override
  String momentVideoRemove(int number) {
    return 'Retirer la vidéo $number';
  }

  @override
  String get momentWhoIsComing => 'Qui vient ?';

  @override
  String get multiSelectAddButton => 'Ajouter';

  @override
  String multiSelectAddButtonWithCount(int count) {
    return 'Ajouter ($count)';
  }

  @override
  String get multiSelectNoItemsFound => 'Aucun élément trouvé';

  @override
  String get navSidebarCloseLabel => 'Fermer la navigation';

  @override
  String get navSidebarManualBrowserHint => 'S’ouvre dans ton navigateur';

  @override
  String get navSidebarManualLabel => 'Manuel';

  @override
  String get navSidebarOpenLabel => 'Ouvrir la navigation';

  @override
  String get navSidebarRecentsClear => 'Effacer';

  @override
  String get navSidebarRecentsClearSemantics =>
      'Effacer les recherches récentes';

  @override
  String navSidebarRecentSearchSemantics(String destination, String query) {
    return 'Rechercher $query dans $destination';
  }

  @override
  String get navSidebarRecentsTitle => 'Récents';

  @override
  String get navTabTitleCalendar => 'Daily OS';

  @override
  String get navTabTitleEvents => 'Événements';

  @override
  String get navTabTitleGoals => 'Objectifs';

  @override
  String get navTabTitleHabits => 'Habitudes';

  @override
  String get navTabTitleInsights => 'Tableaux de bord';

  @override
  String get navTabTitleJournal => 'Journal';

  @override
  String get navTabTitlePeople => 'Proches';

  @override
  String get navTabTitleProjects => 'Projets';

  @override
  String get navTabTitleSettings => 'Paramètres';

  @override
  String get navTabTitleTasks => 'Tâches';

  @override
  String get nestedAiResponsesLoadFailed =>
      'Les résultats IA de cette entrée n’ont pas pu être chargés.';

  @override
  String get noDefaultLanguage => 'Aucune langue par défaut';

  @override
  String get noTasksFound => 'Aucune tâche trouvée';

  @override
  String get noTasksToLink => 'Aucune tâche disponible à lier';

  @override
  String get notificationBellEmptySemantics =>
      'Notifications, aucune alerte non lue';

  @override
  String get notificationBellTooltip => 'Notifications';

  @override
  String notificationBellUnseenSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'alertes non lues',
      one: 'alerte non lue',
    );
    return 'Notifications, $count $_temp0';
  }

  @override
  String get notificationBellVoiceNotesSemantics =>
      'Notifications, notes vocales en attente';

  @override
  String get notificationChannelRemindersDescription =>
      'Rappels de prise de nouvelles, rappels d\'habitudes et alertes de Lotti.';

  @override
  String get notificationChannelRemindersName => 'Rappels';

  @override
  String get notificationInboxDismiss => 'Ignorer la notification';

  @override
  String get notificationInboxEmpty => 'Tu es à jour.';

  @override
  String get notificationInboxError =>
      'Impossible de charger les notifications.';

  @override
  String get notificationInboxTitle => 'Notifications';

  @override
  String get notificationSuggestionAttentionBodyFallback =>
      'Ouvre la tâche pour la passer en revue.';

  @override
  String notificationSuggestionAttentionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggestions ont besoin de ton attention',
      one: '1 suggestion a besoin de ton attention',
    );
    return '$_temp0';
  }

  @override
  String get nudgeBannerDismissForDay => 'Masquer pour aujourd’hui';

  @override
  String nudgeBannerDockPageLabel(int index, int count) {
    return 'Afficher la bannière $index sur $count';
  }

  @override
  String get nudgeBannerRateLabel => 'Noter';

  @override
  String get nudgeBannerRateTooltip => 'Noter cette bannière';

  @override
  String get nudgeBannerRatingSkip => 'Passer';

  @override
  String get nudgeBannerRatingTitle => 'Tu as trouvé cette bannière comment ?';

  @override
  String get nudgeBannerSnoozeEightHours => '8 heures';

  @override
  String get nudgeBannerSnoozeLabel => 'Reporter';

  @override
  String get nudgeBannerSnoozeOneHour => '1 heure';

  @override
  String get nudgeBannerSnoozePrompt => 'Quand doit-elle réapparaître ?';

  @override
  String get nudgeBannerSnoozeSixHours => '6 heures';

  @override
  String get nudgeBannerSnoozeThreeHours => '3 heures';

  @override
  String get nudgeBannerSnoozeTitle => 'Reporter la bannière';

  @override
  String get onboardingApiKeyConnecting => 'Connexion…';

  @override
  String get onboardingApiKeyEnterKeyHint =>
      'Saisis une clé valide pour continuer.';

  @override
  String get onboardingApiKeyError =>
      'Échec de la connexion. Vérifie ta clé et réessaie.';

  @override
  String get onboardingApiKeyField => 'Clé API';

  @override
  String get onboardingApiKeyGetKeyAt => 'Obtiens une clé sur';

  @override
  String get onboardingApiKeyHide => 'Masquer la clé';

  @override
  String get onboardingApiKeyInvalid =>
      'Cette clé a été refusée. Vérifie-la et colle-la à nouveau.';

  @override
  String get onboardingApiKeyLocalNote =>
      'Fonctionne sur ton appareil — aucune clé requise.';

  @override
  String get onboardingApiKeyLocalTitle => 'Je le cherche sur ton appareil.';

  @override
  String get onboardingApiKeyNoKeyHelp =>
      'Première fois ? Connecte-toi, crée une clé API, puis colle-la — gratuit pour commencer.';

  @override
  String get onboardingApiKeyProviderCaption => 'Ton fournisseur';

  @override
  String get onboardingApiKeyReveal => 'Afficher la clé';

  @override
  String get onboardingApiKeyTitle => 'Colle ta clé API';

  @override
  String onboardingApiKeyUnreachable(String providerName) {
    return 'Impossible de joindre $providerName. Vérifie la clé ou ta connexion et réessaie.';
  }

  @override
  String get onboardingApiKeyVerifiedText =>
      'Continue, et je m\'occupe de tout configurer.';

  @override
  String get onboardingApiKeyVerifiedTitle => 'Ça marche';

  @override
  String get onboardingApiKeyVerifying => 'Vérification…';

  @override
  String get onboardingCaptureThinking => 'Je transforme tes mots en tâche…';

  @override
  String get onboardingCategoryAddOwn => 'Ajouter la tienne';

  @override
  String get onboardingCategoryContinue => 'Continuer';

  @override
  String get onboardingCategoryExplanation =>
      'Chaque domaine de ta vie a son propre espace.';

  @override
  String get onboardingCategoryFamily => 'Famille';

  @override
  String get onboardingCategoryFitness => 'Forme';

  @override
  String get onboardingCategoryFriends => 'Amis';

  @override
  String get onboardingCategoryPickOne =>
      'Choisis au moins un domaine pour continuer.';

  @override
  String get onboardingCategoryResolution => 'Prendre une résolution';

  @override
  String get onboardingCategoryTitle => 'Où ton IA doit-elle aider ?';

  @override
  String get onboardingCategoryWhy => 'Pourquoi des domaines ?';

  @override
  String onboardingCategoryWhyDetail(String provider) {
    return 'Chaque domaine peut utiliser sa propre IA. $provider animera les domaines choisis ici — plus tard, tu pourras attribuer différentes IA à différents domaines.';
  }

  @override
  String get onboardingCategoryWork => 'Travail';

  @override
  String get onboardingCompanionGreeting => 'Salut, moi c\'est Lotti.';

  @override
  String get onboardingCompanionOneKey =>
      'Dis-moi ce qui te trotte dans la tête et j\'en fais un plan. Il me faut juste une clé.';

  @override
  String onboardingConnectContinueWith(String provider) {
    return 'Continuer avec $provider';
  }

  @override
  String get onboardingConnectGeminiName => 'Gemini';

  @override
  String get onboardingConnectGeminiTagline => 'États-Unis';

  @override
  String get onboardingConnectGuide =>
      'Je choisirais Mistral : avec sa seule clé, je peux réfléchir, transcrire ce que tu dis et te lire à voix haute.';

  @override
  String get onboardingConnectHideOtherProviders =>
      'Masquer les autres fournisseurs';

  @override
  String get onboardingConnectKeyNote =>
      'Une clé est une sorte de mot de passe pour un service d\'IA.';

  @override
  String get onboardingConnectMistralName => 'Mistral';

  @override
  String get onboardingConnectMistralPitch =>
      'Une clé pour la réflexion, la transcription et la voix · hébergé dans l\'UE';

  @override
  String get onboardingConnectMistralTagline => 'Union européenne';

  @override
  String get onboardingConnectNotSure =>
      'Mistral est le choix par défaut recommandé.';

  @override
  String get onboardingConnectOllamaName => 'Ollama';

  @override
  String get onboardingConnectOneKeyTitle => 'Une seule clé suffit';

  @override
  String get onboardingConnectOpenAiName => 'OpenAI';

  @override
  String get onboardingConnectOtherProviders => 'Autres fournisseurs';

  @override
  String get onboardingConnectQwenName => 'Qwen';

  @override
  String get onboardingConnectQwenTagline => 'Chine';

  @override
  String get onboardingConnectRecommended => 'Recommandé';

  @override
  String get onboardingConnectTinyAsrTagline =>
      'Sur cet appareil · voix en texte';

  @override
  String get onboardingFirstTaskCreatedTitle => 'Ta première tâche est prête';

  @override
  String get onboardingFirstTaskTitle => 'Crée ta première tâche';

  @override
  String get onboardingFirstWordsQuiet =>
      'On est connectés, et je peux t\'aider.';

  @override
  String get onboardingFirstWordsVoiced =>
      'Voilà, maintenant tu peux aussi m\'entendre !';

  @override
  String get onboardingMetricsActiveDays => 'Jours actifs';

  @override
  String get onboardingMetricsActiveDaysInFirstSeven =>
      'Jours actifs durant les 7 premiers jours';

  @override
  String get onboardingMetricsBaselineCohort =>
      'Cohorte de référence (avant le FTUE)';

  @override
  String get onboardingMetricsInstallFirstSeenUtc =>
      'Première installation détectée (UTC)';

  @override
  String get onboardingMetricsNo => 'non';

  @override
  String get onboardingMetricsReachedRealAha => 'Moment « aha » réel atteint';

  @override
  String get onboardingMetricsYes => 'oui';

  @override
  String get onboardingSpeechModelLanguage => 'Langue que tu parles';

  @override
  String get onboardingSpeechModelText =>
      'Avec TinyASR, j’écris ce que tu dis, sur cet appareil et dans une seule langue. Pour tout ce que je fais d’autre avec l’IA, ajoute plus tard un autre fournisseur dans les Paramètres.';

  @override
  String get onboardingSpeechModelTitle =>
      'Pas de clé, juste un téléchargement.';

  @override
  String onboardingStageProgress(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get onboardingTaskGuideCreatedText =>
      'Toutes les tâches fonctionnent ainsi. Tu peux tout y modifier.';

  @override
  String get onboardingTaskGuideDismiss => 'Compris';

  @override
  String get onboardingTaskGuideInviteText =>
      'Touche le micro ci-dessous et dis ce qu\'il y a à faire. Je transforme tes mots en un titre et des étapes.';

  @override
  String get onboardingTaskGuideInviteTitle => 'Créons ta première tâche';

  @override
  String get onboardingTaskGuideListeningText =>
      'Dis ce qu\'il y a à faire, puis arrête l\'enregistrement.';

  @override
  String get onboardingTaskGuideListeningTitle => 'Je t\'écoute';

  @override
  String get onboardingTaskGuideThinkingText =>
      'Le titre et mes suggestions apparaissent ici dans un instant. Tu peux aussi saisir un titre toi-même.';

  @override
  String get onboardingWelcomeConnectButton => 'Choisir ton cerveau IA';

  @override
  String get onboardingWelcomeMessage =>
      'Connecte ton cerveau IA, exprime une pensée et regarde-la devenir une tâche structurée.';

  @override
  String get onboardingWelcomeOneKeyButton => 'Commencer avec une seule clé';

  @override
  String get onboardingWelcomeSettingsNote =>
      'Tu pourras changer tout cela plus tard dans les Paramètres.';

  @override
  String get onboardingWelcomeSkipButton => 'Explorer d\'abord';

  @override
  String get onboardingWelcomeStepAreas => 'Choisis tes domaines';

  @override
  String get onboardingWelcomeStepAreasDetail =>
      'Chaque partie de ta vie a son propre espace';

  @override
  String get onboardingWelcomeStepKey => 'Connecte une clé';

  @override
  String get onboardingWelcomeStepKeyDetail =>
      'Pour que je puisse réfléchir, écouter et lire à voix haute';

  @override
  String get onboardingWelcomeStepsCaption => 'Trois choses, et tu y es';

  @override
  String get onboardingWelcomeStepTaskDetail =>
      'Dis une chose et regarde-la devenir une tâche';

  @override
  String get onboardingWelcomeTitle => 'Parle. Lotti en fait un plan.';

  @override
  String get optionalCategoryLabel => 'Catégorie (facultatif)';

  @override
  String get outboxActionRemove => 'Retirer';

  @override
  String get outboxActionRetry => 'Réessayer';

  @override
  String get outboxFailedReassurance =>
      'Toujours enregistré sur cet appareil — la synchronisation reprendra une fois le problème résolu.';

  @override
  String get outboxFilterFailed => 'Échec';

  @override
  String get outboxFilterWaiting => 'En attente';

  @override
  String get outboxMonitorAttachmentLabel => 'Pièce jointe';

  @override
  String get outboxMonitorDelete => 'supprimer';

  @override
  String get outboxMonitorDeleteConfirmLabel => 'Supprimer';

  @override
  String get outboxMonitorDeleteConfirmMessage =>
      'Es-tu sûr de vouloir supprimer cet élément de synchronisation ? Cette action est irréversible.';

  @override
  String get outboxMonitorDeleteFailed =>
      'Échec de la suppression. Réessaie s\'il te plaît.';

  @override
  String get outboxMonitorDeleteSuccess => 'Élément supprimé';

  @override
  String get outboxMonitorEmptyDescription =>
      'Il n\'y a aucun élément de synchronisation dans cette vue.';

  @override
  String get outboxMonitorEmptyTitle => 'La boîte d\'envoi est vide';

  @override
  String get outboxMonitorFetchFailed =>
      'Impossible de charger la boîte d\'envoi. Tire vers le bas pour actualiser et réessaie.';

  @override
  String get outboxMonitorLabelError => 'erreur';

  @override
  String get outboxMonitorLabelPending => 'en attente';

  @override
  String get outboxMonitorLabelSent => 'envoyé';

  @override
  String get outboxMonitorLabelSuccess => 'succès';

  @override
  String get outboxMonitorNoAttachment => 'pas de pièce jointe';

  @override
  String get outboxMonitorPayloadSizeLabel => 'Taille';

  @override
  String get outboxMonitorRetries => 'tentatives';

  @override
  String get outboxMonitorRetriesLabel => 'Tentatives';

  @override
  String get outboxMonitorRetry => 'réessayer';

  @override
  String get outboxMonitorRetryConfirmLabel => 'Réessayer maintenant';

  @override
  String get outboxMonitorRetryConfirmMessage =>
      'Réessayer cet élément de synchronisation maintenant ?';

  @override
  String get outboxMonitorRetryFailed =>
      'Échec de la nouvelle tentative. Réessaie s\'il te plaît.';

  @override
  String get outboxMonitorRetryQueued => 'Nouvelle tentative programmée';

  @override
  String get outboxMonitorSubjectLabel => 'Sujet';

  @override
  String get outboxMonitorVolumeChartTitle =>
      'Volume de synchronisation quotidien';

  @override
  String get outboxRemoveConfirmMessage =>
      'Cette modification n\'est pas encore synchronisée. La retirer ici l\'empêchera d\'atteindre tes autres appareils. Elle reste sur cet appareil.';

  @override
  String get outboxRemoveConfirmTitle => 'Retirer de la file ?';

  @override
  String get outboxRetryAll => 'Tout réessayer';

  @override
  String get outboxShowDetails => 'Afficher les détails techniques';

  @override
  String get outboxStatusFailed => 'Échec de l\'envoi';

  @override
  String get outboxStatusSending => 'Envoi en cours';

  @override
  String get outboxStatusSent => 'Envoyé';

  @override
  String get outboxStatusWaiting => 'En attente d\'envoi';

  @override
  String outboxSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments n\'ont pas pu être envoyés',
      one: '1 élément n\'a pas pu être envoyé',
    );
    return '$_temp0';
  }

  @override
  String outboxSummaryOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments seront envoyés une fois reconnecté',
      one: '1 élément sera envoyé une fois reconnecté',
    );
    return '$_temp0';
  }

  @override
  String outboxSummarySending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoi de $count éléments…',
      one: 'Envoi d\'1 élément…',
    );
    return '$_temp0';
  }

  @override
  String get outboxSummarySynced => 'Tout est synchronisé';

  @override
  String outboxSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments en attente d\'envoi',
      one: '1 élément en attente d\'envoi',
    );
    return '$_temp0';
  }

  @override
  String outboxTriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Essayé $count fois',
      one: 'Essayé une fois',
    );
    return '$_temp0';
  }

  @override
  String get panasCompletionText =>
      'Merci d’avoir rempli le questionnaire PANAS !';

  @override
  String get panasCompletionTitle => 'Terminé';

  @override
  String get panasEmotionActive => 'Actif·ve';

  @override
  String get panasEmotionAfraid => 'Effrayé·e';

  @override
  String get panasEmotionAlert => 'Alerte';

  @override
  String get panasEmotionAshamed => 'Honteux·se';

  @override
  String get panasEmotionAttentive => 'Attentif·ve';

  @override
  String get panasEmotionDetermined => 'Déterminé·e';

  @override
  String get panasEmotionDistressed => 'En détresse';

  @override
  String get panasEmotionEnthusiastic => 'Enthousiaste';

  @override
  String get panasEmotionExcited => 'Excité·e';

  @override
  String get panasEmotionGuilty => 'Coupable';

  @override
  String get panasEmotionHostile => 'Hostile';

  @override
  String get panasEmotionInspired => 'Inspiré·e';

  @override
  String get panasEmotionInterested => 'Intéressé·e';

  @override
  String get panasEmotionIrritable => 'Irritable';

  @override
  String get panasEmotionJittery => 'Nerveux·se';

  @override
  String get panasEmotionNervous => 'Anxieux·se';

  @override
  String get panasEmotionProud => 'Fier·ère';

  @override
  String get panasEmotionScared => 'Effrayé·e';

  @override
  String get panasEmotionStrong => 'Fort·e';

  @override
  String get panasEmotionUpset => 'Contrarié·e';

  @override
  String get panasInstructionFootnote =>
      'Watson, D., Clark, L. A., & Tellegen, A. (1988). Development and validation of brief measures of positive and negative affect: The PANAS scales. Journal of Personality and Social Psychology, 54(6), 1063–1070.';

  @override
  String get panasInstructionText =>
      'Indique dans quelle mesure tu ressens cela en ce moment, à l’instant présent.\n\n1—Pas du tout ou très peu,\n2—Un peu,\n3—Modérément,\n4—Beaucoup,\n5—Extrêmement';

  @override
  String get panasInstructionTitle =>
      'Échelle des affects positifs et négatifs (PANAS ; Watson et al., 1988)';

  @override
  String get panasScaleALittle => 'Un peu';

  @override
  String get panasScaleExtremely => 'Extrêmement';

  @override
  String get panasScaleModerately => 'Modérément';

  @override
  String get panasScaleQuiteABit => 'Beaucoup';

  @override
  String get panasScaleVerySlightlyOrNotAtAll => 'Pas du tout ou très peu';

  @override
  String get privateLabel => 'Privé';

  @override
  String get privateSwitchDescription =>
      'Visible uniquement lorsque les entrées privées sont affichées';

  @override
  String get projectActionAddTask => 'Ajouter une tâche';

  @override
  String get projectActionArchive => 'Archiver';

  @override
  String get projectActionDelete => 'Supprimer';

  @override
  String get projectActionEdit => 'Modifier le projet';

  @override
  String get projectAgentNotProvisioned =>
      'Aucun agent de projet n\'a encore été configuré pour ce projet.';

  @override
  String get projectAgentSectionTitle => 'Agent';

  @override
  String get projectArchiveSuccess => 'Projet archivé';

  @override
  String get projectBriefBlockedLabel => 'Bloquée :';

  @override
  String projectBriefBlockedMore(int count) {
    return '+$count de plus';
  }

  @override
  String projectCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projets',
      one: '$count projet',
    );
    return '$_temp0';
  }

  @override
  String get projectCreateButton => 'Créer un projet';

  @override
  String get projectCreateTitle => 'Créer un projet';

  @override
  String get projectDeleteConfirmBody =>
      'Le projet sera supprimé. Ses tâches resteront dans ton journal.';

  @override
  String get projectDeleteConfirmTitle => 'Supprimer ce projet ?';

  @override
  String get projectDeleteFailed =>
      'Impossible de supprimer le projet. Réessaie.';

  @override
  String get projectDeleteSuccess => 'Projet supprimé';

  @override
  String get projectDetailTitle => 'Détails du projet';

  @override
  String get projectErrorCreateFailed =>
      'Erreur lors de la création du projet.';

  @override
  String get projectErrorLoadFailed =>
      'Impossible de charger les données du projet.';

  @override
  String get projectErrorLoadProjects =>
      'Erreur lors du chargement des projets';

  @override
  String get projectErrorUpdateFailed =>
      'Impossible de mettre à jour le projet. Réessaie.';

  @override
  String get projectFilterLabel => 'Projet';

  @override
  String get projectHealthBandAtRisk => 'À risque';

  @override
  String get projectHealthBandBlocked => 'Bloqué';

  @override
  String get projectHealthBandOnTrack => 'Sur la bonne voie';

  @override
  String get projectHealthBandSurviving => 'Ça tient';

  @override
  String get projectHealthBandWatch => 'À surveiller';

  @override
  String projectHealthConfidence(int confidence) {
    return 'Confiance : $confidence %';
  }

  @override
  String get projectHealthEmptyBody =>
      'Lance l’agent du projet pour créer une évaluation à partir de l’activité récente du projet et de ses tâches.';

  @override
  String get projectHealthEmptyTitle =>
      'Aucune évaluation de l’état pour le moment';

  @override
  String get projectHealthRunNow => 'Générer le rapport';

  @override
  String get projectHealthSectionTitle => 'Santé du projet';

  @override
  String projectHealthSummary(int projectCount, int taskCount) {
    String _temp0 = intl.Intl.pluralLogic(
      projectCount,
      locale: localeName,
      other: '$projectCount projets',
      one: '$projectCount projet',
    );
    String _temp1 = intl.Intl.pluralLogic(
      taskCount,
      locale: localeName,
      other: '$taskCount tâches',
      one: '$taskCount tâche',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get projectHealthTitle => 'Projets';

  @override
  String projectLinkedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches liées',
      one: '$count tâche liée',
    );
    return '$_temp0';
  }

  @override
  String get projectManageTooltip => 'Gérer les projets';

  @override
  String get projectNeedsYourOkTitle => 'En attente de ton accord';

  @override
  String get projectNextStepAdded => 'Ajoutée';

  @override
  String get projectNextStepCreateFailed =>
      'Impossible de créer la tâche. Mets à jour maintenant pour charger la liste actuelle, ou réessaie.';

  @override
  String get projectNextStepCreating => 'Création de la tâche…';

  @override
  String get projectNextStepDismiss => 'Ignorer';

  @override
  String get projectNextStepDismissed => 'Ignorée';

  @override
  String get projectNextStepDone => 'Faite';

  @override
  String get projectNextStepOpenTask => 'Ouvrir la tâche';

  @override
  String get projectNextStepRetry => 'Réessayer';

  @override
  String get projectNextStepsAddAll => 'Tout ajouter comme tâches';

  @override
  String projectNextStepsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'il y a 1 jour',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count h',
      one: 'il y a 1 h',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsAgoJustNow => 'à l\'instant';

  @override
  String projectNextStepsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count min',
      one: 'il y a 1 min',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ajoutées',
      one: '1 ajoutée',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDismissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ignorées',
      one: '1 ignorée',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faites',
      one: '1 faite',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsDismissAll => 'Tout ignorer';

  @override
  String get projectNextStepsEmpty => 'Aucune suggestion ouverte.';

  @override
  String get projectNextStepsHideHistory => 'Masquer l\'historique';

  @override
  String projectNextStepsLastLooked(String ago) {
    return 'Dernière vérification $ago.';
  }

  @override
  String projectNextStepsLastRun(String summary, String ago) {
    return 'Dernière exécution : $summary · $ago';
  }

  @override
  String get projectNextStepsShowHistory => 'Afficher l\'historique';

  @override
  String projectNextStepsShowMore(int count) {
    return 'Afficher $count de plus';
  }

  @override
  String get projectNextStepsSwipeHint =>
      'Glisse une étape vers la droite pour l’ajouter, vers la gauche pour l’ignorer.';

  @override
  String get projectNoProjects => 'Pas encore de projets';

  @override
  String get projectNotFound => 'Projet introuvable';

  @override
  String projectPickerCreateLabel(String title) {
    return 'Créer le projet « $title »';
  }

  @override
  String get projectPickerLabel => 'Projet';

  @override
  String projectPickerOpenProject(String project) {
    return 'Ouvrir $project';
  }

  @override
  String get projectPickerUnassigned => 'Aucun projet';

  @override
  String get projectPickerUpdateFailed =>
      'Impossible de modifier le projet de la tâche. Vérifie la catégorie et la confidentialité, puis réessaie.';

  @override
  String get projectProposalApply => 'Appliquer';

  @override
  String get projectProposalKeep => 'Garder tel quel';

  @override
  String get projectProposedTaskSubtitle => 'Tâche que l’agent veut créer';

  @override
  String get projectProposedTaskTag => 'Proposée';

  @override
  String get projectRecommendationsTitle => 'À suivre';

  @override
  String get projectRecommendationUpdateError =>
      'Impossible de mettre à jour la recommandation. Réessaie.';

  @override
  String get projectsClearFilters => 'Effacer les filtres';

  @override
  String get projectsEmptyBody =>
      'Crée un projet pour réunir les tâches associées, la progression et les analyses de l’agent.';

  @override
  String get projectsEmptyCurrentBody =>
      'Les projets terminés et archivés sont mis de côté. Passe à Tous pour les revoir.';

  @override
  String get projectsEmptyCurrentTitle => 'Aucun projet actuel';

  @override
  String get projectsEmptyFilteredBody =>
      'Ajuste ta recherche ou tes filtres pour retrouver les projets correspondants.';

  @override
  String get projectsEmptyFilteredTitle =>
      'Aucun projet ne correspond à cette vue';

  @override
  String get projectsEmptyTitle => 'Lance ton premier projet';

  @override
  String get projectsFilterOnlyOutOfDate => 'Seulement les résumés obsolètes';

  @override
  String get projectsFilterStatusLabel => 'Statut :';

  @override
  String get projectsFilterTooltip => 'Filtrer les projets';

  @override
  String get projectShowcaseAiReportTitle => 'Rapport IA';

  @override
  String projectShowcaseBlockedLegend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bloquées',
      one: '$count bloquée',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseBlockedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches bloquées',
      one: '$count tâche bloquée',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseCompletedLegend(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terminées',
      one: '$count terminée',
    );
    return '$_temp0';
  }

  @override
  String get projectShowcaseDescriptionTitle => 'Description';

  @override
  String projectShowcaseDueDate(String date) {
    return 'Échéance $date';
  }

  @override
  String get projectShowcaseHealthScoreDescription =>
      'Ce score se base sur le rythme des tâches, les blocages et le temps restant avant l\'échéance.';

  @override
  String get projectShowcaseHealthScoreTitle => 'Score de santé';

  @override
  String get projectShowcaseNoResults =>
      'Aucun projet ne correspond à ta recherche.';

  @override
  String get projectShowcaseOneOnOneReviewsTab => 'Revues 1:1';

  @override
  String get projectShowcaseOngoing => 'En cours';

  @override
  String get projectShowcaseProjectTasksTab => 'Tâches du projet';

  @override
  String get projectShowcaseSearchHint => 'Rechercher des projets';

  @override
  String projectShowcaseSessionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '$count session',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseTasksCompleted(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed/$total tâches terminées',
      one: '$completed/$total tâche terminée',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseUpdatedHoursAgo(int hours) {
    return 'Mis à jour il y a $hours h ↻';
  }

  @override
  String projectShowcaseUpdatedMinutesAgo(int minutes) {
    return 'Mis à jour il y a $minutes min ↻';
  }

  @override
  String get projectShowcaseUsefulness => 'Utilité';

  @override
  String get projectShowcaseViewBlocker => 'Voir le blocage';

  @override
  String get projectsInferenceProfileMissing =>
      'Profil d’inférence introuvable';

  @override
  String get projectsInferenceProfileNone => 'Aucun profil d’inférence';

  @override
  String get projectsScopeAll => 'Tous';

  @override
  String get projectsScopeCurrent => 'Actuels';

  @override
  String get projectsShowInferenceProfile => 'Afficher le profil d’inférence';

  @override
  String get projectsSortActionable => 'Nécessite ton attention';

  @override
  String get projectsSortName => 'Nom';

  @override
  String get projectsSortRecent => 'Récemment mis à jour';

  @override
  String get projectsSortTargetDate => 'Date cible';

  @override
  String get projectsSortTooltip => 'Trier les projets';

  @override
  String get projectStatusActive => 'Actif';

  @override
  String get projectStatusArchived => 'Archivé';

  @override
  String get projectStatusChangeTitle => 'Changer le statut';

  @override
  String get projectStatusCompleted => 'Terminé';

  @override
  String get projectStatusMonitoring => 'Surveillance';

  @override
  String get projectStatusOnHold => 'En pause';

  @override
  String get projectStatusOpen => 'Ouvert';

  @override
  String get projectSummaryOutdated => 'Le résumé est obsolète.';

  @override
  String projectSummaryOutdatedScheduled(String date, String time) {
    return 'Le résumé est obsolète. Prochaine mise à jour le $date à $time.';
  }

  @override
  String get projectsUnavailableCategory => 'Catégorie indisponible';

  @override
  String get projectTargetDateLabel => 'Date cible';

  @override
  String get projectTaskProgressNone => 'Aucune tâche';

  @override
  String get projectTasksDoneInGroups =>
      'Garder les tâches faites dans leurs groupes';

  @override
  String get projectTasksDueLater => 'Plus tard';

  @override
  String get projectTasksDueNone => 'Sans échéance';

  @override
  String get projectTasksDueOverdue => 'En retard';

  @override
  String get projectTasksDueThisWeek => 'Cette semaine';

  @override
  String get projectTasksGroupBy => 'Grouper par';

  @override
  String get projectTasksGroupByCreationMonth => 'Mois de création';

  @override
  String get projectTasksGroupByDueWindow => 'Échéance';

  @override
  String get projectTasksGroupByNone => 'Aucun';

  @override
  String get projectTasksGroupByPriority => 'Priorité';

  @override
  String get projectTasksGroupByStatus => 'Statut';

  @override
  String projectTasksGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches',
      one: '1 tâche',
    );
    return '$_temp0';
  }

  @override
  String get projectTasksGroupDone => 'Fait';

  @override
  String get projectTasksSortActionability => 'Nécessite ton attention';

  @override
  String get projectTasksSortAndGroup => 'Trier et grouper';

  @override
  String get projectTasksSortBy => 'Trier par';

  @override
  String get projectTasksSortCreated => 'Création';

  @override
  String get projectTasksSortDueDate => 'Date d\'échéance';

  @override
  String get projectTasksSortEstimate => 'Estimation';

  @override
  String get projectTasksSortPriority => 'Priorité';

  @override
  String get projectTasksSortRecentlyUpdated => 'Dernière modification';

  @override
  String get projectTasksSortTitle => 'Titre';

  @override
  String get projectTimelineTitle => 'Chronologie';

  @override
  String projectTimeTracked(String duration) {
    return '$duration enregistré';
  }

  @override
  String get projectTitleLabel => 'Titre du projet';

  @override
  String get projectTitleRequired => 'Le titre du projet ne peut pas être vide';

  @override
  String get promptDefaultModelBadge => 'Par défaut';

  @override
  String get promptGenerationCardTitle => 'Prompt de code IA';

  @override
  String get promptGenerationCopiedSnackbar =>
      'Prompt copié dans le presse-papiers';

  @override
  String get promptGenerationCopyButton => 'Copier le prompt';

  @override
  String get promptGenerationCopyTooltip =>
      'Copier le prompt dans le presse-papiers';

  @override
  String get promptGenerationExpandTooltip => 'Afficher le prompt complet';

  @override
  String get promptGenerationFullPromptLabel => 'Prompt complet :';

  @override
  String get promptGenerationPlayTooltip => 'Lire le prompt à voix haute';

  @override
  String get promptSelectionModalTitle => 'Sélectionner un prompt préconfiguré';

  @override
  String get provisionedSyncCopiedToClipboard => 'Copié dans le presse-papiers';

  @override
  String get provisionedSyncDisconnect =>
      'Arrêter la synchronisation sur cet appareil';

  @override
  String get provisionedSyncDone => 'Connecté';

  @override
  String get provisionedSyncError => 'Ce code n\'a pas fonctionné';

  @override
  String get provisionedSyncErrorConfigurationFailed =>
      'Un problème est survenu pendant la connexion. Réessaie ; si l’échec persiste, vérifie que l’autre appareil synchronise toujours.';

  @override
  String get provisionedSyncErrorLoginFailed =>
      'Le serveur n\'a pas accepté les identifiants de ce code. Un code cesse de fonctionner dès que le mot de passe du compte change — récupère un code neuf sur ton autre appareil, ou réessaie simplement si la connexion a échoué.';

  @override
  String get provisionedSyncErrorUntrusted =>
      'Ce code n\'est pas signé par Lotti Sync : il n\'a pas été utilisé et rien n\'a changé sur cet appareil. Récupère un nouveau code depuis ton abonnement ou depuis l\'un de tes appareils.';

  @override
  String get provisionedSyncImportButton => 'Continuer';

  @override
  String get provisionedSyncImportHint => 'Colle le code d’appairage ici';

  @override
  String get provisionedSyncImportTitle => 'Configurer la synchronisation';

  @override
  String get provisionedSyncJoiningRoom => 'Configuration du stockage partagé…';

  @override
  String get provisionedSyncLoggingIn =>
      'Connexion à ton compte de synchronisation…';

  @override
  String get provisionedSyncPasteClipboard => 'Coller depuis le presse-papiers';

  @override
  String get provisionedSyncRetry => 'Réessayer';

  @override
  String get provisionedSyncRotatingPassword => 'Sécurisation de cet appareil…';

  @override
  String get provisionedSyncSubtitle => 'Associer et gérer tes appareils';

  @override
  String get provisionedSyncSummaryHomeserver => 'Serveur de synchronisation';

  @override
  String get provisionedSyncSummaryUser => 'Compte de synchronisation';

  @override
  String get provisionedSyncTitle => 'Appareils';

  @override
  String get queryActionsAccept => 'Accepter';

  @override
  String get queryActionsAcceptAll => 'Tout accepter';

  @override
  String get queryActionsDismiss => 'Ignorer';

  @override
  String get queryActionsDismissAll => 'Tout ignorer';

  @override
  String get queryActionsIncomplete =>
      'Certaines modifications n’ont pas pu être appliquées. Les modifications déjà appliquées ne seront pas répétées lors de ta nouvelle tentative.';

  @override
  String get queryActionsReview => 'Modifications proposées';

  @override
  String queryActionsTarget(String target) {
    return 'Pour : $target';
  }

  @override
  String get queryAllSources => 'Tous';

  @override
  String get queryArchiveChat => 'Archiver le chat';

  @override
  String get queryArchiveConfirmation =>
      'Discussion archivée. Ses conclusions restent disponibles.';

  @override
  String get queryArchivedChats => 'Chats archivés';

  @override
  String get queryArchivedReadOnly =>
      'Ce chat est archivé. Restaure-le pour poursuivre la conversation.';

  @override
  String get queryAsk => 'Demander';

  @override
  String get queryAskCategory => 'Poser une question sur cette catégorie';

  @override
  String get queryAskProject => 'Poser une question sur ce projet';

  @override
  String get queryAskTask => 'Poser une question sur cette tâche';

  @override
  String get queryAudioFailed =>
      'Impossible de préparer ou de lire l’audio. Réessaie.';

  @override
  String queryAudioListen(String start, String end) {
    return 'Écouter · $start–$end';
  }

  @override
  String get queryAudioMissingFile =>
      'L’enregistrement n’est pas encore disponible sur cet appareil.';

  @override
  String get queryAudioNoMatch =>
      'Cette citation n’a pas pu être associée sans ambiguïté à l’enregistrement. Tu peux toujours ouvrir l’entrée complète.';

  @override
  String get queryAudioOpenRecording => 'Ouvrir l’enregistrement';

  @override
  String queryAudioPlaying(String start, String end) {
    return 'Lecture de $start à $end';
  }

  @override
  String get queryAudioPrepare => 'Préparer un extrait audio';

  @override
  String get queryAudioPreparing => 'Préparation de l’audio…';

  @override
  String get queryAudioReadAloud => 'Lire la réponse à voix haute';

  @override
  String get queryAudioReading => 'Lecture de la réponse à voix haute';

  @override
  String get queryAudioRetry => 'Réessayer l’audio';

  @override
  String get queryAudioSetupDetails => 'Détails de configuration';

  @override
  String get queryAudioSetupRequired =>
      'Les extraits audio nécessitent un modèle de transcription compatible.';

  @override
  String get queryAudioStale =>
      'L’enregistrement a changé. Prépare à nouveau les horodatages.';

  @override
  String get queryAudioStop => 'Arrêter le son';

  @override
  String get queryAudioTimingUnavailable =>
      'Pour préparer des extraits, sélectionne Melious Whisper ou un modèle de transcription Mistral Voxtral compatible dans le profil d’inférence de cet agent. L’URL du fournisseur doit utiliser HTTPS.';

  @override
  String get queryAudioTooLarge =>
      'Tu peux préparer des horodatages pour des enregistrements de 25 Mo maximum. Choisis un enregistrement plus petit.';

  @override
  String get queryAudioUploadNotice =>
      'La préparation des horodatages envoie cet enregistrement au fournisseur de transcription configuré pour cet agent.';

  @override
  String get queryCategoryAgent => 'Agent de catégorie';

  @override
  String get queryChats => 'Chats';

  @override
  String queryChecked(int count) {
    return 'Sources vérifiées : $count';
  }

  @override
  String get queryCloseChat => 'Fermer le chat';

  @override
  String get queryCopied => 'Copié';

  @override
  String get queryCopyQuote => 'Copier la citation';

  @override
  String get queryCoverage => 'Périmètre de la recherche';

  @override
  String get queryCoverageCategory => 'Cette catégorie';

  @override
  String get queryCoverageExcluded =>
      'Les autres catégories n’ont pas été recherchées.';

  @override
  String get queryCoverageUnreadable =>
      'Aucun texte consultable au moment de cette réponse. Ouvre l’enregistrement pour le consulter.';

  @override
  String get queryCoverageWider => 'Autres entrées de cette catégorie';

  @override
  String get queryDeleteChat => 'Supprimer le chat';

  @override
  String get queryDeleteExplanation =>
      'Supprimer cette conversation ? Choisis le sort de ses conclusions partagées. Les entrées sources restent intactes.';

  @override
  String get queryDeleteForget => 'Supprimer et oublier les conclusions';

  @override
  String get queryDeleteKeep => 'Supprimer et garder les conclusions';

  @override
  String get queryDictated =>
      'Tu peux modifier la transcription avant d’envoyer ta question. L’audio a peut-être déjà été envoyé à ton fournisseur de transcription.';

  @override
  String get queryDraftProvisional => 'Brouillon · pas encore vérifié';

  @override
  String get queryDraftRetracted =>
      'Le brouillon de la réponse n’a pas pu être vérifié. Réessaie.';

  @override
  String get queryEarlierTextOmitted => '[Texte précédent non affiché]';

  @override
  String get queryEmptyBody =>
      'Pose des questions sur les décisions et le travail passé. Les réponses distinguent les résumés des passages exacts.';

  @override
  String get queryEmptyBodyTask =>
      'Pose une question sur cette tâche, ou fais modifier ou rédiger quelque chose. Ce que tu dis ici fait partie de la tâche, comme une note.';

  @override
  String get queryExactStoredText => 'Texte exact enregistré';

  @override
  String get queryExactText => 'Afficher le texte exact';

  @override
  String get queryExampleDecision => 'Qu’avons-nous convenu ?';

  @override
  String get queryExampleMeeting =>
      'Dans quelle réunion en avons-nous discuté ?';

  @override
  String get queryExampleSuggestion =>
      'Était-ce une décision ou une suggestion ?';

  @override
  String get queryExpanding =>
      'Vérification d’autres entrées de cette catégorie…';

  @override
  String get queryFailed => 'La recherche n’a pas pu aboutir. Réessaie.';

  @override
  String get queryForgetConclusions => 'Oublier les conclusions';

  @override
  String get queryHideExactText => 'Masquer le texte exact';

  @override
  String get queryHideSurrounding => 'Masquer le contexte';

  @override
  String get queryHomeOnly => 'Périmètre de départ uniquement';

  @override
  String get queryHomeScope => 'Périmètre de départ';

  @override
  String get queryIncomplete =>
      'La recherche est incomplète. L’absence de preuve ne signifie pas que la discussion n’a jamais eu lieu.';

  @override
  String get queryIncompleteShort =>
      'Certaines sources n’ont pas pu être vérifiées.';

  @override
  String get queryInferenceUnavailable =>
      'Aucune configuration IA utilisable. Configure le modèle de l’agent ou le profil par défaut de la catégorie, puis réessaie.';

  @override
  String get queryKeepConclusions => 'Garder les conclusions';

  @override
  String get queryLaterTextOmitted => '[Texte suivant non affiché]';

  @override
  String get queryMachineTranscript =>
      'Transcription automatique : texte enregistré exact, non vérifié avec l’audio.';

  @override
  String queryMemoryCount(int count) {
    return 'Conclusions disponibles de chats précédents : $count';
  }

  @override
  String queryMissingTranscripts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count enregistrements n’avaient pas de texte consultable au moment de cette réponse.',
      one: '1 enregistrement n’avait pas de texte consultable au moment de cette réponse.',
    );
    return '$_temp0';
  }

  @override
  String get queryNewChat => 'Nouveau chat';

  @override
  String get queryNoAgent =>
      'Ce périmètre a besoin de son agent habituel. Retourne aux détails pour l’attribuer.';

  @override
  String get queryNotes => 'Notes';

  @override
  String get queryOpenCurrentEntry => 'Ouvrir l’entrée actuelle';

  @override
  String get queryOpenEntry => 'Ouvrir l’entrée';

  @override
  String get queryOriginalsHome =>
      'Consulte uniquement cette tâche et ses entrées directement liées.';

  @override
  String get queryOtherProject => 'Hors du périmètre de départ';

  @override
  String get queryPreparingAnswer => 'Préparation de la réponse…';

  @override
  String queryReachCategory(String category) {
    return 'Recherche dans ce périmètre et dans $category.';
  }

  @override
  String queryReachCategoryOnly(String category) {
    return 'Recherche dans $category.';
  }

  @override
  String get queryReachHome =>
      'Recherche uniquement dans ce périmètre et ses entrées liées.';

  @override
  String get queryReachUncategorized =>
      'Recherche uniquement dans cette tâche et ses entrées sans catégorie directement liées.';

  @override
  String get queryRecall =>
      'Cette réponse a utilisé des conclusions enregistrées.';

  @override
  String get queryRecordings => 'Enregistrements';

  @override
  String get queryRecordingTranscript => 'Transcription de l’enregistrement';

  @override
  String get queryRenameChat => 'Renommer le chat';

  @override
  String get queryRestoreChat => 'Restaurer le chat';

  @override
  String querySavedConclusion(String date) {
    return 'Conclusion enregistrée le $date';
  }

  @override
  String get querySavedQuote =>
      'Cette citation sauvegardée reflète la source au moment de la réponse.';

  @override
  String querySavedVersion(String version) {
    return 'Version enregistrée : $version';
  }

  @override
  String get querySavedVersionUnavailable => 'Date de version indisponible';

  @override
  String get querySearching => 'Consultation des informations disponibles…';

  @override
  String get querySearchScope => 'Périmètre de recherche et filtres';

  @override
  String querySourceAction(String action, String source) {
    return '$action : $source';
  }

  @override
  String get querySourceChanged => 'Source modifiée';

  @override
  String get querySourceDeleted => 'Source supprimée';

  @override
  String get querySourceMoved => 'Source déplacée vers une autre catégorie';

  @override
  String get querySummaryBased => 'Basée sur des résumés';

  @override
  String get querySummaryCoverage =>
      'Cette réponse utilise des résumés de tâches ou de projets. Les entrées originales n’ont pas été consultées.';

  @override
  String get querySummaryCurrent =>
      'Ouvre une tâche ou un projet pour consulter son résumé actuel. Il peut avoir changé depuis cette réponse.';

  @override
  String get querySummaryIncomplete =>
      'Certaines informations manquent dans les résumés disponibles.';

  @override
  String get querySummaryOwners => 'À propos de cette réponse';

  @override
  String get querySurroundingLimit =>
      'Ceci est l’extrait enregistré, qui peut ne pas inclure toute la discussion.';

  @override
  String get querySurroundingText => 'Afficher le contexte';

  @override
  String get queryTranscribing =>
      'Transcription de ton enregistrement. L’audio est peut-être déjà chez ton fournisseur.';

  @override
  String get queryUnavailable =>
      'Ce périmètre n’est plus accessible avec tes paramètres de visibilité actuels.';

  @override
  String get queryUnread => 'Nouvelle réponse';

  @override
  String queryWelcomeCategory(String agentName) {
    return 'Interroge $agentName sur cette catégorie';
  }

  @override
  String queryWelcomeProject(String agentName) {
    return 'Interroge $agentName sur ce projet';
  }

  @override
  String queryWelcomeTask(String agentName) {
    return 'Interroge $agentName sur cette tâche';
  }

  @override
  String get queryWriteItNow => 'Écris-le maintenant';

  @override
  String get queueCatchUpNowButton => 'Rattraper maintenant';

  @override
  String get queueCatchUpNowDone => 'Rattrapage lancé — la file se vide.';

  @override
  String queueCatchUpNowError(String reason) {
    return 'Rattrapage échoué : $reason';
  }

  @override
  String get queueDepthCardEmpty => 'File vide — le worker est à jour.';

  @override
  String get queueDepthCardLoading => 'Lecture de la profondeur de la file…';

  @override
  String get queueDepthCardTitle => 'File d\'entrée';

  @override
  String get queueFetchAllHistoryCancel => 'Annuler';

  @override
  String queueFetchAllHistoryCancelled(int events) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events événements',
      one: '1 événement',
      zero: 'aucun événement',
    );
    return 'Annulé — $_temp0 récupéré(s) jusqu\'ici.';
  }

  @override
  String get queueFetchAllHistoryClose => 'Fermer';

  @override
  String get queueFetchAllHistoryDescription =>
      'Parcourt tout l\'historique visible de la salle dans la file. Tu peux annuler à tout moment ; une nouvelle exécution reprend là où la pagination s\'est arrêtée.';

  @override
  String queueFetchAllHistoryDone(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pages',
      one: '1 page',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pages',
      one: '1 page',
    );
    String _temp2 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events événements récupérés sur $_temp0.',
      one: '1 événement récupéré sur $_temp1.',
      zero: 'Aucun événement récupéré.',
    );
    return '$_temp2';
  }

  @override
  String queueFetchAllHistoryError(String reason) {
    return 'Récupération arrêtée : $reason';
  }

  @override
  String get queueFetchAllHistoryErrorUnknown =>
      'Récupération arrêtée de manière inattendue.';

  @override
  String queueFetchAllHistoryProgress(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Page $pages  ·  $events événements récupérés',
      one: 'Page $pages  ·  1 événement récupéré',
    );
    return '$_temp0';
  }

  @override
  String get queueFetchAllHistoryTitle => 'Récupération de l\'historique';

  @override
  String queueSkippedBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ignorés',
      one: '1 ignoré',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedCardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count événements de synchronisation que la file a abandonnés. Appuie sur réessayer pour les retenter.',
      one: '1 événement de synchronisation que la file a abandonné. Appuie sur réessayer pour le retenter.',
    );
    return '$_temp0';
  }

  @override
  String get queueSkippedCardTitle => 'Événements ignorés';

  @override
  String get queueSkippedRetryAll => 'Réessayer les événements ignorés';

  @override
  String queueSkippedRetryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count événements remis en file pour réessai.',
      one: '1 événement remis en file pour réessai.',
      zero: 'Aucun événement ignoré.',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedRetryAllError(String reason) {
    return 'Réessai échoué : $reason';
  }

  @override
  String get readAloudBack => 'Reculer de 15 secondes';

  @override
  String get readAloudContinue => 'Reprendre la lecture';

  @override
  String get readAloudFollow => 'Suivre la lecture';

  @override
  String get readAloudForward => 'Avancer de 15 secondes';

  @override
  String readAloudListen(int minutes) {
    return 'Écouter · environ $minutes min';
  }

  @override
  String get readAloudPause => 'Mettre la lecture en pause';

  @override
  String get readAloudPlayAgain => 'Rejouer';

  @override
  String get readAloudPosition => 'Position de lecture';

  @override
  String readAloudSpeed(String speed) {
    return 'Vitesse de lecture $speed×';
  }

  @override
  String recordingStripBackTo(String subject) {
    return 'Retour à $subject';
  }

  @override
  String get recordingStripPausedFor => 'En pause';

  @override
  String get recordingStripPausedHere => 'En pause ici';

  @override
  String get recordingStripRecordingFor => 'Enregistrement pour';

  @override
  String get recordingStripRecordingHere => 'Enregistrement ici';

  @override
  String get recordingStripVoiceNote => 'Note vocale';

  @override
  String get referenceImageContinue => 'Continuer';

  @override
  String referenceImageContinueWithCount(int count) {
    return 'Continuer ($count)';
  }

  @override
  String get referenceImageLoadError =>
      'Échec du chargement des images. Réessaie s\'il te plaît.';

  @override
  String referenceImageSelectionSubtitle(int maxImages) {
    return 'Choisis jusqu\'à $maxImages images pour guider le style visuel de l\'IA';
  }

  @override
  String get referenceImageSelectionTitle =>
      'Sélectionner des images de référence';

  @override
  String get referenceImageSkip => 'Passer';

  @override
  String relationshipAboutShowAll(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String get relationshipAboutShowLess => 'Afficher moins';

  @override
  String relationshipAboutTitle(String name) {
    return 'À propos de $name';
  }

  @override
  String get relationshipActionCall => 'Appeler';

  @override
  String get relationshipActionEmail => 'E-mail';

  @override
  String get relationshipActionFailed =>
      'Rien sur cet appareil ne peut ouvrir ça';

  @override
  String get relationshipActionMessage => 'Message';

  @override
  String get relationshipAddChannelButton => 'Ajouter un moyen de contact';

  @override
  String get relationshipAddChannelFromContacts => 'ou depuis les contacts';

  @override
  String relationshipAddNote(String name) {
    return 'Ajouter une note sur $name';
  }

  @override
  String get relationshipAddPhotos => 'Ajouter des photos';

  @override
  String relationshipAddToTimeline(String name) {
    return 'Ajouter à la chronologie de $name';
  }

  @override
  String get relationshipAgentFailedBody =>
      'Le fournisseur a renvoyé une erreur avant que le briefing soit rédigé. Tes points sont inchangés.';

  @override
  String get relationshipAgentFailedNoModel =>
      'Aucun modèle n\'est configuré pour les briefings. Choisis-en un ou ajoutes-en un dans Réglages IA.';

  @override
  String get relationshipAgentFailedPlain => 'Dernière exécution échouée';

  @override
  String relationshipAgentLastRunFailed(String time) {
    return 'Dernière exécution échouée · $time';
  }

  @override
  String relationshipAgentNoBriefingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Pas encore de briefing. « Mettre à jour » en rédige un à partir de tes $count check-ins ; il ne voit jamais le numéro ni l\'e-mail.',
      one: 'Pas encore de briefing. « Mettre à jour » en rédige un à partir de ton check-in ; il ne voit jamais le numéro ni l\'e-mail.',
      zero: 'Pas encore de briefing. « Mettre à jour » en rédige un dès que tu as consigné un check-in ; il ne voit jamais le numéro ni l\'e-mail.',
    );
    return '$_temp0';
  }

  @override
  String relationshipAgentNotEnrolledBody(String name) {
    return 'Active les rappels pour $name pour avoir un chat, un rappel quand ça fait un moment, et un briefing.';
  }

  @override
  String get relationshipAgentPausedBody =>
      'Les briefings sont en pause tant que cette personne est en sommeil ou archivée.';

  @override
  String relationshipAgentSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '1 point',
      zero: '0 points',
    );
    return 'Sources : $_temp0 · canaux de contact jamais envoyés';
  }

  @override
  String get relationshipAgentTryAgain => 'Réessayer';

  @override
  String get relationshipAgentWatching => 'Agent en veille';

  @override
  String relationshipAgentWatchingNextLook(String day) {
    return 'Agent en veille · prochain passage $day';
  }

  @override
  String get relationshipAgentWriting => 'Rédaction du briefing…';

  @override
  String relationshipBannerSemanticLabel(String personName) {
    return 'Bannière de relation pour $personName';
  }

  @override
  String get relationshipBirthdayAdd => 'Ajouter un anniversaire';

  @override
  String get relationshipBirthdayLabel => 'Anniversaire';

  @override
  String get relationshipBriefingRequestFailed =>
      'Impossible de demander le briefing.';

  @override
  String get relationshipBriefingTitle => 'Briefing';

  @override
  String relationshipBringUpBefore(String day) {
    return 'À aborder avant le $day';
  }

  @override
  String relationshipCadenceEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tous les $days jours',
      one: 'Chaque jour',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCadenceFortnightly => 'Toutes les deux semaines';

  @override
  String get relationshipCadenceMonthly => 'Chaque mois';

  @override
  String get relationshipCadenceOnTrack => 'à jour';

  @override
  String get relationshipCadencePromptLabel => 'À quelle fréquence ?';

  @override
  String get relationshipCadenceQuarterly => 'Chaque trimestre';

  @override
  String get relationshipCadenceWeekly => 'Chaque semaine';

  @override
  String relationshipCallConfirmTitle(String name) {
    return 'Appeler $name ?';
  }

  @override
  String get relationshipCaptureCheckIn => 'Enregistrer comme check-in';

  @override
  String relationshipCaptureDue(String day) {
    return 'Échéance $day';
  }

  @override
  String relationshipCaptureFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Classer $count éléments',
      one: 'Classer 1 élément',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCaptureFileFailed =>
      'Certains éléments n\'ont pas pu être classés. Ils sont toujours là.';

  @override
  String get relationshipCaptureHeard => 'Voici ce que j\'ai entendu';

  @override
  String get relationshipCaptureKeepVoiceNote => 'Garder comme note vocale';

  @override
  String get relationshipCaptureKeptNoSorter =>
      'Enregistrée comme note vocale, avec ses mots. Aucun modèle ne peut la trier.';

  @override
  String get relationshipCaptureKeptNothingToFile =>
      'Enregistrée comme note vocale : rien dedans à classer à part.';

  @override
  String get relationshipCaptureKeptNoTranscriber =>
      'Enregistrée comme note vocale. Rien ne peut encore la transcrire.';

  @override
  String get relationshipCaptureKeptNoWords =>
      'Enregistrée comme note vocale. Aucun mot n\'est passé.';

  @override
  String get relationshipCaptureKeptSortFailed =>
      'Enregistrée comme note vocale, avec ses mots. Le tri n\'a pas marché : réessaie plus tard avec Trier sur sa ligne.';

  @override
  String get relationshipCaptureListening => 'J\'écoute…';

  @override
  String get relationshipCaptureMeeting => 'Planifier une rencontre';

  @override
  String get relationshipCaptureNoDue => 'Pas d\'échéance';

  @override
  String get relationshipCaptureNote => 'Garder comme note';

  @override
  String relationshipCaptureNotPlaced(String name) {
    return 'L\'enregistrement est sauvegardé dans ton journal, mais il n\'a pas pu être ajouté à la chronologie de $name.';
  }

  @override
  String get relationshipCaptureSorting => 'Je trie ce que tu as dit…';

  @override
  String get relationshipCaptureTask => 'Ajouter une tâche';

  @override
  String relationshipCaptureTitle(String name) {
    return 'Parle de $name';
  }

  @override
  String relationshipCaptureUnsortedTitle(String name) {
    return 'Trier ce que tu as dit sur $name ?';
  }

  @override
  String get relationshipChatAgentName => 'Agent de briefing';

  @override
  String get relationshipChatAgentSubtitle =>
      'Connaît tes points de contact, pas les coordonnées';

  @override
  String relationshipChatAgentTitle(String name) {
    return '$name · agent de briefing';
  }

  @override
  String relationshipChatEmpty(String name) {
    return 'Commence une conversation avec l\'agent de briefing à propos de $name.';
  }

  @override
  String relationshipChatPlaceholder(String name) {
    return 'Parle avec l\'agent à propos de $name…';
  }

  @override
  String get relationshipChatTooltip => 'Discuter de cette personne';

  @override
  String get relationshipChatUnavailable =>
      'Pas encore d\'agent — active d\'abord les rappels pour cette personne.';

  @override
  String get relationshipCheckInAddComment => 'Ajouter un commentaire';

  @override
  String get relationshipCheckInAddPhoto => 'Photo';

  @override
  String relationshipCheckInCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInEmpty =>
      'Rien pour l\'instant. Ajoute un commentaire, un enregistrement ou une photo.';

  @override
  String get relationshipCheckInGone => 'Ce check-in n\'existe plus.';

  @override
  String relationshipCheckInPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String relationshipCheckInRecordingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '1 enregistrement',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInReminderBody =>
      'Un bon moment pour reprendre contact.';

  @override
  String relationshipCheckInReminderTitle(String name) {
    return 'Prendre des nouvelles de $name ?';
  }

  @override
  String get relationshipCheckInsLabel => 'Échanges';

  @override
  String relationshipCheckInTitle(String name) {
    return 'Échange avec $name';
  }

  @override
  String relationshipCheckInVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vidéos',
      one: '1 vidéo',
    );
    return '$_temp0';
  }

  @override
  String get relationshipContactLinked => 'Coordonnées copiées';

  @override
  String get relationshipContactLinkFailed =>
      'Impossible d’enregistrer les coordonnées';

  @override
  String get relationshipContactMissing =>
      'Ce contact n’est pas sur cet appareil';

  @override
  String get relationshipContactNoChanges => 'Rien de nouveau à copier';

  @override
  String relationshipCreateTask(String name) {
    return 'Ajouter une tâche pour $name';
  }

  @override
  String get relationshipCreateTitle => 'Ajouter une personne';

  @override
  String relationshipDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de retard',
      one: '1 jour de retard',
    );
    return '$_temp0';
  }

  @override
  String get relationshipDeleteConfirmMessage =>
      'Tous ses échanges seront aussi supprimés. Cette action est irréversible.';

  @override
  String relationshipDeleteConfirmTitle(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get relationshipDeleteMenuItem => 'Supprimer la personne';

  @override
  String get relationshipDiscardChangesMessage =>
      'Annuler tes modifications ? Rien de ce que tu as saisi n’a été enregistré.';

  @override
  String relationshipDueDay(String day) {
    return 'À relancer $day';
  }

  @override
  String get relationshipDueToday => 'À relancer aujourd\'hui';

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
  String get relationshipEditTitle => 'Modifier la personne';

  @override
  String get relationshipErrorCreateFailed =>
      'Impossible d\'enregistrer la personne. Réessaie.';

  @override
  String get relationshipErrorDeleteFailed =>
      'Impossible de supprimer la personne. Réessaie.';

  @override
  String get relationshipErrorLinkTaskFailed =>
      'Impossible de lier la tâche. Réessaie.';

  @override
  String get relationshipErrorUpdateFailed =>
      'Impossible d\'enregistrer les modifications. Réessaie.';

  @override
  String get relationshipFormCategoryProfileHint =>
      'Sauf si tu choisis toi-même une configuration d\'IA pour son agent, celui-ci rédige ses briefings avec le profil d\'IA de cette catégorie, ou avec ton profil par défaut si elle n\'en indique aucun.';

  @override
  String get relationshipFormImportantBody =>
      'Active un briefing, des rappels et une discussion. Les notes de contact vont à l\'agent, jamais les coordonnées.';

  @override
  String relationshipFormImportantBodyNamed(String name) {
    return 'Active un briefing, des rappels et une discussion pour $name. Les notes de contact vont à l\'agent, jamais les coordonnées.';
  }

  @override
  String get relationshipFormReachTitle => 'Comment les joindre';

  @override
  String get relationshipFormWhoTitle => 'Qui';

  @override
  String get relationshipHealthNeedsAttention => 'A besoin d\'attention';

  @override
  String get relationshipHealthSteady => 'Stable';

  @override
  String get relationshipHealthStrained => 'Tendue';

  @override
  String get relationshipHealthThriving => 'Florissante';

  @override
  String get relationshipImportAction => 'Importer depuis les contacts';

  @override
  String relationshipImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes ajoutées',
      one: '1 personne ajoutée',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportConfirmButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count personnes',
      one: 'Ajouter 1 personne',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportEmpty => 'Aucun contact sur cet appareil';

  @override
  String get relationshipImportFailed => 'Impossible d’ajouter qui que ce soit';

  @override
  String get relationshipImportGrantButton => 'Autoriser l’accès';

  @override
  String get relationshipImportImportantBody =>
      'Briefings, rappels et une discussion. Sans cela, rien ne se lance tout seul.';

  @override
  String get relationshipImportNoMatches =>
      'Aucun contact ne correspond à ta recherche';

  @override
  String get relationshipImportOpenSettings => 'Ouvrir les réglages';

  @override
  String get relationshipImportPermissionBody =>
      'Lotti lit tes contacts uniquement pendant que ce sélecteur est ouvert, et ne copie que les personnes que tu choisis.';

  @override
  String get relationshipImportRetry => 'Réessayer';

  @override
  String relationshipImportReviewButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vérifier $count',
      one: 'Vérifier 1',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportReviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count personnes sélectionnées · les coordonnées restent sur cet appareil',
      one: '1 personne sélectionnée · les coordonnées restent sur cet appareil',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportReviewTitle => 'Avant de les ajouter';

  @override
  String get relationshipImportSearchHint => 'Rechercher des contacts';

  @override
  String get relationshipImportSelectHint =>
      'Coche les personnes que tu veux ajouter. À l\'étape suivante, tu choisis pour qui tu veux des rappels.';

  @override
  String get relationshipImportSettingsBody =>
      'L’accès aux contacts est désactivé. Active-le dans les réglages du système pour importer des personnes.';

  @override
  String get relationshipImportTitle => 'Ajouter des personnes';

  @override
  String get relationshipImportUnsupported =>
      'L’import de contacts est disponible sur téléphone et tablette. Saisis les coordonnées à la main ici.';

  @override
  String get relationshipJustAdded => 'Vient d\'être ajouté';

  @override
  String get relationshipKnownTermsBody =>
      'Personnes, animaux et lieux que tu mentionnes à leur sujet, séparés par des points-virgules. Les check-ins dictés les écrivent ainsi.';

  @override
  String get relationshipKnownTermsHint => 'Sam; Luna; Lisbonne';

  @override
  String get relationshipKnownTermsLabel => 'Noms qui reviennent';

  @override
  String relationshipLastSpoke(String time) {
    return 'dernier échange $time';
  }

  @override
  String get relationshipLinkContact => 'Associer un contact';

  @override
  String get relationshipLinkedTasksLabel => 'Tâches';

  @override
  String get relationshipLogCheckIn => 'Noter un échange';

  @override
  String relationshipMeetingDefaultTitle(String name) {
    return 'Rencontre avec $name';
  }

  @override
  String get relationshipMeetingSave => 'Planifier la rencontre';

  @override
  String get relationshipMeetingSaveFailed =>
      'Impossible de planifier la rencontre.';

  @override
  String get relationshipMeetingStartsLabel => 'Début';

  @override
  String relationshipMeetingStartsSemantics(String time) {
    return 'Début : $time. Modifier';
  }

  @override
  String get relationshipMeetingTitleLabel => 'Titre';

  @override
  String get relationshipMoreActions => 'Plus d\'actions';

  @override
  String get relationshipNameLabel => 'Nom';

  @override
  String get relationshipNameRequired => 'Le nom est obligatoire';

  @override
  String relationshipNextDueOn(String day) {
    return 'Prochaine échéance $day';
  }

  @override
  String get relationshipNextMeetingLabel => 'Prochain rendez-vous';

  @override
  String relationshipNextTimeFromEarlier(String day) {
    return 'D\'après ton point du $day';
  }

  @override
  String get relationshipNicknameLabel => 'Surnom';

  @override
  String get relationshipNoteHint =>
      'Où vous vous êtes rencontrés, ce qu’il ou elle adore, une idée cadeau…';

  @override
  String get relationshipNotEnrolled => 'Sans rappels';

  @override
  String get relationshipNotePin => 'Épingler dans À propos';

  @override
  String get relationshipNoteSaveFailed => 'Impossible d’enregistrer la note.';

  @override
  String relationshipNoteSheetTitle(String name) {
    return 'Note sur $name';
  }

  @override
  String get relationshipNotFound =>
      'Cette personne n\'est plus dans ta liste.';

  @override
  String get relationshipPageLoadFailed =>
      'La page de cette personne n’a pas pu être chargée.';

  @override
  String get relationshipPayAttentionTo => 'Faire attention à';

  @override
  String get relationshipPhotoAddBanner => 'Ajouter une bannière';

  @override
  String get relationshipPhotoAdjustCrop => 'Ajuster le cadrage';

  @override
  String get relationshipPhotoBanner => 'Bannière';

  @override
  String get relationshipPhotoCardTitle => 'Photo';

  @override
  String get relationshipPhotoChange => 'Changer';

  @override
  String get relationshipPhotoChoose => 'Choisir dans la bibliothèque';

  @override
  String get relationshipPhotoDragToReposition => 'Glisser pour repositionner';

  @override
  String get relationshipPhotoFace => 'Visage';

  @override
  String get relationshipPhotoPaste => 'Coller';

  @override
  String get relationshipPhotoPrivacy =>
      'Seulement sur tes appareils · l\'agent ne la voit jamais';

  @override
  String get relationshipPhotoRemove => 'Supprimer la photo';

  @override
  String get relationshipPhotoRemoveAction => 'Supprimer';

  @override
  String get relationshipPhotoSaveFailed =>
      'Impossible d\'enregistrer la photo';

  @override
  String get relationshipPhotoSectionIntro =>
      'Seulement sur tes appareils · l\'agent ne la voit jamais · les changements sont enregistrés tout de suite';

  @override
  String relationshipPhotoSheetTitle(String name) {
    return 'Photo de $name';
  }

  @override
  String get relationshipPickerSearchHint => 'Rechercher des personnes';

  @override
  String relationshipPlanMeeting(String name) {
    return 'Planifier une rencontre avec $name';
  }

  @override
  String relationshipPostCallAskCall(String name) {
    return 'As-tu pu joindre $name ?';
  }

  @override
  String relationshipPostCallAskMessage(String name) {
    return 'As-tu écrit à $name ?';
  }

  @override
  String get relationshipPostCallDismiss => 'Pas cette fois';

  @override
  String relationshipPostCallMeta(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'environ $minutes min',
      one: 'environ 1 min',
      zero: 'moins d\'une minute',
    );
    return 'commencé à $time · $_temp0';
  }

  @override
  String get relationshipPostCallYes => 'Oui, le noter';

  @override
  String relationshipProposalAdded(String title) {
    return 'Ajoutée → $title';
  }

  @override
  String relationshipProposalEvidence(String date) {
    return 'Depuis l’échange du $date';
  }

  @override
  String get relationshipProposalUndoFailed =>
      'Impossible d’annuler. La tâche a peut-être été modifiée.';

  @override
  String get relationshipReachPrivacy =>
      'Reste sur cet appareil · jamais partagé avec l\'IA';

  @override
  String get relationshipRelinkContact => 'Associer un autre contact';

  @override
  String get relationshipReminderPausedBody =>
      'Il reviendra à ce moment-là, sauf si tu enregistres un échange avant.';

  @override
  String relationshipReminderPausedTitle(String time) {
    return 'Rappel en pause jusqu\'à $time';
  }

  @override
  String get relationshipReminderSnoozeLonger => 'Reporter plus longtemps';

  @override
  String get relationshipRemindersOfferTitle => 'Rappels et briefings';

  @override
  String relationshipRemindersPillSemantics(String cadence) {
    return 'Rappels : $cadence. Touche pour modifier.';
  }

  @override
  String get relationshipRemindersSheetTitle => 'Rappels';

  @override
  String get relationshipRemindersSwitchLabel =>
      'Rappelle-moi de garder le contact';

  @override
  String get relationshipsEmptyHint =>
      'Note une ligne après avoir parlé. Lotti te montre à qui tu n\'as pas parlé depuis un moment et, si tu veux, te le rappelle.';

  @override
  String get relationshipsEmptyState =>
      'Ajoute les personnes dont tu veux rester proche.';

  @override
  String get relationshipsGroupDue => 'À relancer';

  @override
  String get relationshipsLoadFailed =>
      'Tes personnes n’ont pas pu être chargées.';

  @override
  String get relationshipSortThis => 'Trier';

  @override
  String get relationshipsPageTitle => 'Proches';

  @override
  String relationshipsSearchNoMatch(String query) {
    return 'Personne ne correspond à « $query »';
  }

  @override
  String get relationshipsSelectPersonHint =>
      'Choisis une personne pour voir sa page.';

  @override
  String get relationshipsSummaryDueNow => 'À relancer maintenant';

  @override
  String relationshipsSummaryEnrolled(int count) {
    return '/ $count avec rappels';
  }

  @override
  String relationshipsSummaryNextDue(String name, String day) {
    return 'Prochaine échéance $name · $day';
  }

  @override
  String get relationshipsSummaryNextDueCaption => 'Prochaine échéance';

  @override
  String get relationshipsSummaryNoneDue => 'Personne à relancer';

  @override
  String relationshipsSummaryNotEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes sans rappels',
      one: '1 personne sans rappels',
    );
    return '$_temp0';
  }

  @override
  String get relationshipStatusActive => 'Active';

  @override
  String get relationshipStatusArchived => 'Archivée';

  @override
  String get relationshipStatusDormant => 'En veille';

  @override
  String get relationshipStatusFieldLabel => 'Statut';

  @override
  String relationshipStatusLineAdded(String cadence) {
    return 'Ajouté à l\'instant · $cadence';
  }

  @override
  String relationshipStatusLineAddedFirstDue(String cadence, String day) {
    return 'Ajouté à l\'instant · $cadence · première échéance $day';
  }

  @override
  String get relationshipStatusLineAddedNoCadence => 'Ajouté à l\'instant';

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
    return 'Rien pour l’instant. Enregistre ce que tu retiens après avoir parlé à $name, ou ajoute une note, une tâche ou des photos.';
  }

  @override
  String get relationshipTimelineFilterAll => 'Tout';

  @override
  String get relationshipTimelineFilterEmpty =>
      'Rien sous ce filtre pour l’instant.';

  @override
  String get relationshipTimelineFilterMeetings => 'Événements';

  @override
  String get relationshipTimelineFilterNotes => 'Notes';

  @override
  String get relationshipTimelineFilterPhotos => 'Photos';

  @override
  String get relationshipTimelineMeeting => 'Événement';

  @override
  String get relationshipTimelineMeetingCalledOff => 'Annulé';

  @override
  String get relationshipTimelineNote => 'Note';

  @override
  String relationshipTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get relationshipTimelineShowAll => 'Tout afficher';

  @override
  String get relationshipTimelineTask => 'Tâche';

  @override
  String relationshipTimelineTaskDoneAt(String time) {
    return 'Fait $time';
  }

  @override
  String relationshipTimelineTaskOverdue(String day) {
    return 'En retard depuis $day';
  }

  @override
  String get relationshipTimelineThisWeek => 'Cette semaine';

  @override
  String get relationshipTimelineTitle => 'Chronologie';

  @override
  String get relationshipTimelineToday => 'Aujourd’hui';

  @override
  String get relationshipTimelineUpcoming => 'À venir';

  @override
  String get relationshipTimelineVoiceNote => 'Note vocale';

  @override
  String get relationshipTimestampToday => 'Aujourd\'hui';

  @override
  String get relationshipTimestampYesterday => 'Hier';

  @override
  String get relationshipTryAgain => 'Réessayer';

  @override
  String get relationshipTurnOnReminders => 'Activer les rappels';

  @override
  String get relationshipTurnRemindersOff => 'Désactiver les rappels';

  @override
  String get relationshipUpdateFromContact => 'Mettre à jour depuis le contact';

  @override
  String get reportTodoAddFailed =>
      'Impossible de l’ajouter à la liste de contrôle';

  @override
  String get reportTodoAddToChecklist => 'Ajouter à la liste de contrôle';

  @override
  String get reportTodoOnChecklist => 'Dans la liste de contrôle';

  @override
  String get researchPromptGenerationCardTitle => 'Prompt de recherche';

  @override
  String get saveButton => 'Enregistrer';

  @override
  String get saveButtonLabel => 'Enregistrer';

  @override
  String get saveFailedRetry =>
      'Ça n\'a pas été enregistré — réessaie, s\'il te plaît.';

  @override
  String get saveLabel => 'Enregistrer';

  @override
  String get saveShortcutTooltip => 'Enregistrer — Ctrl+S (⌘S sur Mac)';

  @override
  String get saveSuccessful => 'Enregistré avec succès';

  @override
  String get searchHint => 'Rechercher...';

  @override
  String get searchRelatedByMeaningSection => 'Proches par le sens';

  @override
  String get searchTasksHint => 'Rechercher des tâches…';

  @override
  String get selectButton => 'Sélectionner';

  @override
  String get selectColor => 'Choisir une couleur';

  @override
  String get selectLanguage => 'Sélectionner une langue';

  @override
  String get sessionRatingCardLabel => 'Évaluation de session';

  @override
  String get sessionRatingChallengeJustRight => 'Juste bien';

  @override
  String get sessionRatingChallengeTooEasy => 'Trop facile';

  @override
  String get sessionRatingChallengeTooHard => 'Trop difficile';

  @override
  String get sessionRatingDifficultyLabel => 'Ce travail semblait...';

  @override
  String get sessionRatingEditButton => 'Modifier l\'évaluation';

  @override
  String get sessionRatingEnergyQuestion =>
      'Quel était ton niveau d\'énergie ?';

  @override
  String get sessionRatingFocusQuestion =>
      'Quel était ton niveau de concentration ?';

  @override
  String get sessionRatingNoteHint => 'Note rapide (optionnelle)';

  @override
  String get sessionRatingProductivityQuestion =>
      'Quelle a été la productivité de cette session ?';

  @override
  String get sessionRatingRateAction => 'Évaluer la session';

  @override
  String get sessionRatingSaveButton => 'Enregistrer';

  @override
  String get sessionRatingSaveError =>
      'Impossible d\'enregistrer l\'évaluation. Réessaie s\'il te plaît.';

  @override
  String get sessionRatingSkipButton => 'Passer';

  @override
  String get sessionRatingTitle => 'Évaluer cette session';

  @override
  String get sessionRatingViewAction => 'Voir l\'évaluation';

  @override
  String get settingsAboutAppInformation => 'Informations sur l\'application';

  @override
  String get settingsAboutAppTagline => 'Ton journal personnel';

  @override
  String get settingsAboutBuildType => 'Type de build';

  @override
  String get settingsAboutDailyOsPersonalizationTitle =>
      'Personnalisation Daily OS';

  @override
  String get settingsAboutDailyOsUserNameHelper =>
      'Utilisé pour la salutation Daily OS et synchronisé sur tes appareils.';

  @override
  String get settingsAboutDailyOsUserNameLabel => 'Ton nom';

  @override
  String get settingsAboutJournalEntries => 'Entrées de journal';

  @override
  String get settingsAboutPlatform => 'Plateforme';

  @override
  String get settingsAboutTitle => 'À propos de Lotti';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutYourData => 'Tes données';

  @override
  String get settingsAdvancedAboutSubtitle =>
      'En savoir plus sur l\'application Lotti';

  @override
  String get settingsAdvancedHealthImportSubtitle =>
      'Importer des données liées à la santé depuis des sources externes';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Effectuer des tâches de maintenance pour optimiser les performances de l\'application';

  @override
  String get settingsAdvancedManualLanguageSubtitle =>
      'Choisis la langue dans laquelle ouvrir le manuel Lotti';

  @override
  String get settingsAdvancedOutboxSubtitle =>
      'Afficher et gérer les éléments en attente de synchronisation';

  @override
  String get settingsAdvancedSubtitle => 'Paramètres avancés et maintenance';

  @override
  String get settingsAdvancedTitle => 'Paramètres avancés';

  @override
  String get settingsAgentsInstancesSubtitle => 'Agents en cours d\'exécution';

  @override
  String get settingsAgentsPendingWakesSubtitle =>
      'Minuteries de réveil programmées';

  @override
  String get settingsAgentsSoulsSubtitle => 'Personnalités d\'agents durables';

  @override
  String get settingsAgentsTemplatesSubtitle => 'Modèles d\'agents partagés';

  @override
  String get settingsAiModelsSubtitle => 'Modèles et capacités par fournisseur';

  @override
  String get settingsAiModelsTitle => 'Modèles';

  @override
  String get settingsAiProfilesSubtitle => 'Fournisseurs et modèles';

  @override
  String get settingsAiProfilesTitle => 'Profils d\'inférence';

  @override
  String get settingsAiProvidersSubtitle => 'Fournisseurs IA connectés et clés';

  @override
  String get settingsAiProvidersTitle => 'Fournisseurs';

  @override
  String get settingsAiSkillsSubtitle => 'Comment l\'agent écrit les documents';

  @override
  String get settingsAiSubtitle =>
      'Configurer les fournisseurs d\'IA, les modèles et les prompts';

  @override
  String get settingsAiTitle => 'Paramètres IA';

  @override
  String get settingsAiUsageSubtitle =>
      'Coût, énergie et CO₂e de tes appels IA';

  @override
  String get settingsAiUsageTitle => 'Utilisation et impact';

  @override
  String get settingsBeamPageEditModelTitle => 'Modifier le modèle';

  @override
  String get settingsBeamPageEditProfileTitle => 'Modifier le profil';

  @override
  String get settingsCategoriesCreateTitle => 'Créer une catégorie';

  @override
  String get settingsCategoriesDetailsLabel => 'Modifier la catégorie';

  @override
  String get settingsCategoriesEmptyState => 'Aucune catégorie pour le moment';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Crée une catégorie pour organiser tes entrées';

  @override
  String get settingsCategoriesErrorLoading =>
      'Erreur lors du chargement des catégories';

  @override
  String get settingsCategoriesNameLabel => 'Nom de la catégorie';

  @override
  String settingsCategoriesNoMatchQuery(String query) {
    return 'Aucune catégorie ne correspond à \"$query\"';
  }

  @override
  String get settingsCategoriesSearchHint => 'Rechercher des catégories…';

  @override
  String get settingsCategoriesSubtitle => 'Catégories avec paramètres IA';

  @override
  String settingsCategoriesTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches',
      one: '$count tâche',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTitle => 'Catégories';

  @override
  String get settingsCelebrationsChecklistDescription =>
      'Un pop et des étincelles quand tu coches un élément';

  @override
  String get settingsCelebrationsChecklistTitle => 'Éléments de liste';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Personnaliser';

  @override
  String get settingsCelebrationsCustomizeTooltip => 'Personnaliser ce style';

  @override
  String get settingsCelebrationsEnabledDescription =>
      'Interrupteur principal des effets de fin. Désactivé, il masque toutes les animations ; le retour haptique garde son propre réglage.';

  @override
  String get settingsCelebrationsEnabledTitle => 'Animations de fin';

  @override
  String get settingsCelebrationsGroupLook => 'Apparence';

  @override
  String get settingsCelebrationsGroupMotion => 'Mouvement';

  @override
  String get settingsCelebrationsGroupShape => 'Forme';

  @override
  String get settingsCelebrationsHabitsDescription =>
      'Lueur et étincelles quand tu accomplis une habitude';

  @override
  String get settingsCelebrationsHabitsTitle => 'Habitudes';

  @override
  String get settingsCelebrationsHapticsDescription =>
      'Une brève vibration quand tu termines quelque chose, indépendante de l\'animation.';

  @override
  String get settingsCelebrationsHapticsTitle => 'Retour haptique de fin';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Espace central';

  @override
  String get settingsCelebrationsKnobCount => 'Particules';

  @override
  String get settingsCelebrationsKnobDescClearCenter =>
      'Espace libre au centre';

  @override
  String get settingsCelebrationsKnobDescCount =>
      'Combien de particules sortent';

  @override
  String get settingsCelebrationsKnobDescFallout =>
      'Jusqu’où les étincelles retombent';

  @override
  String get settingsCelebrationsKnobDescFanSpread => 'Largeur de l’éventail';

  @override
  String get settingsCelebrationsKnobDescGlow => 'Intensité de la lueur';

  @override
  String get settingsCelebrationsKnobDescGravity =>
      'À quelle vitesse elles tombent';

  @override
  String get settingsCelebrationsKnobDescHalo => 'Intensité du halo';

  @override
  String get settingsCelebrationsKnobDescInnerRing =>
      'Taille de l’anneau intérieur';

  @override
  String get settingsCelebrationsKnobDescLaunch => 'Délai avant l’explosion';

  @override
  String get settingsCelebrationsKnobDescPop => 'Quand elles éclatent';

  @override
  String get settingsCelebrationsKnobDescReach =>
      'Jusqu’où vont les particules';

  @override
  String get settingsCelebrationsKnobDescRise => 'Jusqu’où elles montent';

  @override
  String get settingsCelebrationsKnobDescSize =>
      'La taille de chaque particule';

  @override
  String get settingsCelebrationsKnobDescSpeedSpread =>
      'Variation de la vitesse';

  @override
  String get settingsCelebrationsKnobDescSpin =>
      'À quelle vitesse elles tournent';

  @override
  String get settingsCelebrationsKnobDescSpread => 'Largeur de la projection';

  @override
  String get settingsCelebrationsKnobDescSway => 'À quel point elles oscillent';

  @override
  String get settingsCelebrationsKnobDescSwell =>
      'À quel point elles grossissent';

  @override
  String get settingsCelebrationsKnobDescTrail => 'Longueur de la traînée';

  @override
  String get settingsCelebrationsKnobDescTwinkle =>
      'À quel point elles scintillent';

  @override
  String get settingsCelebrationsKnobDescUpward =>
      'Avec quelle force elles montent';

  @override
  String get settingsCelebrationsKnobDescWobble =>
      'À quel point elles vacillent';

  @override
  String get settingsCelebrationsKnobFallout => 'Retombée';

  @override
  String get settingsCelebrationsKnobFanSpread => 'Ouverture de l\'éventail';

  @override
  String get settingsCelebrationsKnobGlow => 'Lueur';

  @override
  String get settingsCelebrationsKnobGravity => 'Gravité';

  @override
  String get settingsCelebrationsKnobHalo => 'Halo';

  @override
  String get settingsCelebrationsKnobInnerRing => 'Anneau intérieur';

  @override
  String get settingsCelebrationsKnobLaunch => 'Temps de lancement';

  @override
  String get settingsCelebrationsKnobPop => 'Point d\'éclatement';

  @override
  String get settingsCelebrationsKnobReach => 'Portée';

  @override
  String get settingsCelebrationsKnobRise => 'Hauteur de montée';

  @override
  String get settingsCelebrationsKnobSize => 'Taille';

  @override
  String get settingsCelebrationsKnobSpeedSpread => 'Variation de vitesse';

  @override
  String get settingsCelebrationsKnobSpin => 'Rotation';

  @override
  String get settingsCelebrationsKnobSpread => 'Angle de dispersion';

  @override
  String get settingsCelebrationsKnobSway => 'Balancement';

  @override
  String get settingsCelebrationsKnobSwell => 'Gonflement';

  @override
  String get settingsCelebrationsKnobTrail => 'Longueur de traînée';

  @override
  String get settingsCelebrationsKnobTwinkle => 'Scintillement';

  @override
  String get settingsCelebrationsKnobUpward => 'Montée';

  @override
  String get settingsCelebrationsKnobWobble => 'Tremblement';

  @override
  String get settingsCelebrationsPlaygroundHint =>
      'Touche la ligne en surbrillance pour prévisualiser';

  @override
  String get settingsCelebrationsPlaygroundLiveNote =>
      'Les modifications sont enregistrées et appliquées partout instantanément';

  @override
  String get settingsCelebrationsPreviewChecklistItem => 'Coche-moi';

  @override
  String get settingsCelebrationsPreviewDescription =>
      'Touche un contrôle pour jouer ton style.';

  @override
  String get settingsCelebrationsPreviewDone => 'Terminé';

  @override
  String get settingsCelebrationsPreviewHabit => 'Habitude';

  @override
  String get settingsCelebrationsPreviewSample1 => 'Promenade matinale';

  @override
  String get settingsCelebrationsPreviewSample2 => 'Finir le rapport';

  @override
  String get settingsCelebrationsPreviewSample3 => 'Arroser les plantes';

  @override
  String get settingsCelebrationsPreviewTitle => 'Essayer';

  @override
  String get settingsCelebrationsReplay => 'Rejouer';

  @override
  String get settingsCelebrationsResetToast => 'Style réinitialisé par défaut';

  @override
  String get settingsCelebrationsResetToDefault => 'Réinitialiser';

  @override
  String get settingsCelebrationsResetUndo => 'Annuler';

  @override
  String get settingsCelebrationsSectionDescription =>
      'Une petite touche festive quand tu termines quelque chose. Si tu en désactives une, l\'achèvement et son retour haptique restent — seule l\'animation est ignorée.';

  @override
  String get settingsCelebrationsSectionTitle => 'Célébrations de fin';

  @override
  String get settingsCelebrationsStyleDescription =>
      'Touche une carte pour prévisualiser un style et le choisir.';

  @override
  String get settingsCelebrationsStyleTitle => 'Style';

  @override
  String get settingsCelebrationsSubtitle => 'Célébrations de fin';

  @override
  String get settingsCelebrationsTasksDescription =>
      'Lueur et étincelles quand tu passes une tâche à Terminé';

  @override
  String get settingsCelebrationsTasksTitle => 'Tâches';

  @override
  String get settingsCelebrationsTitle => 'Animations';

  @override
  String get settingsCelebrationsVariantBubbles => 'Bulles';

  @override
  String get settingsCelebrationsVariantCombine => 'Combiner deux styles';

  @override
  String get settingsCelebrationsVariantCombineDescription =>
      'Deux styles aléatoires superposés à chaque fois';

  @override
  String get settingsCelebrationsVariantConfetti => 'Confettis';

  @override
  String get settingsCelebrationsVariantEmbers => 'Braises';

  @override
  String get settingsCelebrationsVariantFireworks => 'Feux d\'artifice';

  @override
  String get settingsCelebrationsVariantRandom => 'Aléatoire';

  @override
  String get settingsCelebrationsVariantRandomDescription =>
      'Un style différent à chaque fois';

  @override
  String get settingsCelebrationsVariantSparks => 'Étincelles';

  @override
  String get settingsCompanionSubtitle => 'Apparence, voix et personnalité';

  @override
  String get settingsCompanionTitle => 'Compagnon';

  @override
  String get settingsConflictsTitle => 'Conflits de synchronisation';

  @override
  String get settingsDashboardDetailsLabel => 'Modifier le tableau de bord';

  @override
  String get settingsDashboardSaveLabel => 'Enregistrer';

  @override
  String get settingsDashboardsCreateTitle => 'Créer un tableau de bord';

  @override
  String get settingsDashboardsEmptyState =>
      'Aucun tableau de bord pour le moment';

  @override
  String get settingsDashboardsEmptyStateHint =>
      'Appuie sur le bouton + pour créer ton premier tableau de bord.';

  @override
  String get settingsDashboardsErrorLoading =>
      'Erreur lors du chargement des tableaux de bord';

  @override
  String settingsDashboardsNoMatchQuery(String query) {
    return 'Aucun tableau de bord ne correspond à \"$query\"';
  }

  @override
  String get settingsDashboardsSearchHint => 'Rechercher des tableaux de bord…';

  @override
  String get settingsDashboardsSubtitle =>
      'Personnaliser tes vues de tableau de bord';

  @override
  String get settingsDashboardsTitle => 'Gestion du tableau de bord';

  @override
  String settingsDefinitionCreatedAt(String timestamp) {
    return 'Création : $timestamp';
  }

  @override
  String get settingsDefinitionsSubtitle =>
      'Habitudes, catégories, étiquettes, tableaux de bord et mesures';

  @override
  String get settingsDefinitionsTitle => 'Définitions';

  @override
  String settingsDefinitionUpdatedAt(String timestamp) {
    return 'Dernière modification : $timestamp';
  }

  @override
  String get settingsFlagsEmptySearch =>
      'Aucun indicateur ne correspond à ta recherche';

  @override
  String get settingsFlagsEmptySearchSectionsHint =>
      'Tu cherches Habitudes, Projets ou Daily OS ? Ils se trouvent dans Paramètres → Sections.';

  @override
  String get settingsFlagsGroupAdvanced => 'AVANCÉ ET EXPÉRIMENTAL';

  @override
  String get settingsFlagsGroupPreferences => 'PRÉFÉRENCES';

  @override
  String get settingsFlagsSearchHint => 'Rechercher des indicateurs';

  @override
  String get settingsFlagsSubtitle => 'Configurer les indicateurs et options';

  @override
  String get settingsFlagsTitle => 'Flags';

  @override
  String get settingsGitHubSubtitle =>
      'Ton jeton pour lier des pull requests aux tâches';

  @override
  String get settingsGitHubTitle => 'GitHub';

  @override
  String get settingsHabitsCreateTitle => 'Créer une habitude';

  @override
  String get settingsHabitsDeleteTooltip => 'Supprimer l\'habitude';

  @override
  String get settingsHabitsDescriptionLabel => 'Description (facultatif)';

  @override
  String get settingsHabitsEmptyState => 'Aucune habitude pour le moment';

  @override
  String get settingsHabitsEmptyStateHint =>
      'Appuie sur le bouton + pour créer ta première habitude.';

  @override
  String get settingsHabitsErrorLoading =>
      'Erreur lors du chargement des habitudes';

  @override
  String get settingsHabitsNameLabel => 'Nom de l\'habitude';

  @override
  String settingsHabitsNoMatchQuery(String query) {
    return 'Aucune habitude ne correspond à \"$query\"';
  }

  @override
  String get settingsHabitsPrivateLabel => 'Privé : ';

  @override
  String get settingsHabitsSaveLabel => 'Enregistrer';

  @override
  String get settingsHabitsSearchHint => 'Rechercher des habitudes…';

  @override
  String get settingsHabitsSubtitle => 'Gérer tes habitudes et routines';

  @override
  String get settingsHabitsTitle => 'Habitudes';

  @override
  String get settingsHealthImportAccessHint =>
      'Certaines données n’ont pas pu être lues. Si tu as désactivé l’accès de Lotti dans les réglages de confidentialité santé de ton appareil, Lotti ne peut plus le demander — réactive-le là-bas.';

  @override
  String get settingsHealthImportActivity => 'Activité';

  @override
  String get settingsHealthImportActivityDescription =>
      'Pas, étages montés et distance à pied';

  @override
  String get settingsHealthImportAll => 'Tout importer';

  @override
  String get settingsHealthImportBloodPressure => 'Tension artérielle';

  @override
  String get settingsHealthImportBloodPressureDescription =>
      'Valeurs systoliques et diastoliques';

  @override
  String get settingsHealthImportBodyMeasurement => 'Mensurations';

  @override
  String get settingsHealthImportBodyMeasurementDescription =>
      'Poids, masse grasse, IMC et taille';

  @override
  String get settingsHealthImportDataSectionTitle => 'Données à importer';

  @override
  String get settingsHealthImportFromDate => 'Début';

  @override
  String get settingsHealthImportHeartRate => 'Fréquence cardiaque';

  @override
  String get settingsHealthImportHeartRateDescription =>
      'Au repos, à la marche et variabilité cardiaque';

  @override
  String get settingsHealthImportOpenSettings => 'Ouvrir les réglages';

  @override
  String settingsHealthImportQuickRange(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days derniers jours',
      one: 'Dernier jour',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportRangeSectionTitle => 'Période';

  @override
  String get settingsHealthImportSleep => 'Sommeil';

  @override
  String get settingsHealthImportSleepDescription =>
      'Temps au lit et phases de sommeil';

  @override
  String get settingsHealthImportStatusFailed =>
      'Échec de l’import — consulte les journaux';

  @override
  String settingsHealthImportStatusImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesures importées',
      one: '1 mesure importée',
      zero: 'Aucune nouvelle mesure',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportStatusNoDataOrAccess =>
      'Aucune donnée — vérifie l’accès de Lotti dans ton app de santé';

  @override
  String get settingsHealthImportStatusPermissionDenied =>
      'Accès refusé — autorise Lotti dans ton app de santé';

  @override
  String get settingsHealthImportStatusRunning => 'Importation…';

  @override
  String get settingsHealthImportStatusUnsupportedType =>
      'Ce type de données n’est plus pris en charge';

  @override
  String get settingsHealthImportSubtitle =>
      'Importe depuis Apple Santé ou Health Connect';

  @override
  String get settingsHealthImportTitle => 'Importation de données de santé';

  @override
  String get settingsHealthImportToDate => 'Fin';

  @override
  String get settingsHealthImportUnavailable =>
      'Les données de santé ne sont disponibles que sur iOS et Android';

  @override
  String get settingsHealthImportWorkout => 'Entraînements';

  @override
  String get settingsHealthImportWorkoutDescription =>
      'Entraînements avec distance et énergie dépensée';

  @override
  String get settingsKeyboardShortcutsSubtitle =>
      'Découvre les combinaisons de touches pour naviguer et modifier plus vite sur ordinateur';

  @override
  String get settingsKeyboardShortcutsTitle => 'Raccourcis clavier';

  @override
  String get settingsLabelsCategoriesAdd => 'Ajouter une catégorie';

  @override
  String get settingsLabelsCategoriesHeading => 'Catégories applicables';

  @override
  String get settingsLabelsCategoriesNone =>
      'S\'applique à toutes les catégories';

  @override
  String get settingsLabelsCategoriesRemoveTooltip => 'Supprimer';

  @override
  String get settingsLabelsColorHeading => 'Couleur';

  @override
  String get settingsLabelsColorSubheading => 'Préréglages rapides';

  @override
  String get settingsLabelsCreateTitle => 'Créer une étiquette';

  @override
  String get settingsLabelsDeleteConfirmAction => 'Supprimer';

  @override
  String settingsLabelsDeleteConfirmMessage(Object labelName) {
    return 'Es-tu sûr de vouloir supprimer « $labelName » ? Les tâches portant cette étiquette perdront l\'attribution.';
  }

  @override
  String get settingsLabelsDeleteConfirmTitle => 'Supprimer l\'étiquette';

  @override
  String settingsLabelsDeleteSuccess(Object labelName) {
    return 'Étiquette « $labelName » supprimée';
  }

  @override
  String get settingsLabelsDescriptionHint =>
      'Expliquer quand appliquer cette étiquette';

  @override
  String get settingsLabelsDescriptionLabel => 'Description (optionnel)';

  @override
  String get settingsLabelsEditTitle => 'Modifier l\'étiquette';

  @override
  String get settingsLabelsEmptyState => 'Aucune étiquette pour le moment';

  @override
  String get settingsLabelsEmptyStateHint =>
      'Appuie sur le bouton + pour créer ta première étiquette.';

  @override
  String get settingsLabelsErrorLoading => 'Échec du chargement des étiquettes';

  @override
  String get settingsLabelsNameHint => 'Bug, Bloquant, Synchronisation…';

  @override
  String get settingsLabelsNameLabel => 'Nom de l\'étiquette';

  @override
  String settingsLabelsNoMatchCreate(String query) {
    return 'Créer l\'étiquette \"$query\"';
  }

  @override
  String settingsLabelsNoMatchQuery(String query) {
    return 'Aucune étiquette ne correspond à \"$query\"';
  }

  @override
  String get settingsLabelsPrivateDescription =>
      'Visible uniquement lorsque les entrées privées sont affichées';

  @override
  String get settingsLabelsPrivateTitle => 'Privé';

  @override
  String get settingsLabelsSearchHint => 'Rechercher des étiquettes…';

  @override
  String get settingsLabelsSubtitle =>
      'Organiser les tâches avec des étiquettes colorées';

  @override
  String get settingsLabelsTitle => 'Étiquettes';

  @override
  String settingsLabelsUsageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches',
      one: '1 tâche',
    );
    return '$_temp0';
  }

  @override
  String get settingsLoggingDomainsSubtitle =>
      'Contrôle quels domaines écrivent dans le journal';

  @override
  String get settingsLoggingDomainsTitle => 'Domaines de journalisation';

  @override
  String get settingsLoggingGlobalToggle => 'Activer la journalisation';

  @override
  String get settingsLoggingGlobalToggleSubtitle =>
      'Interrupteur principal pour toute la journalisation';

  @override
  String get settingsLoggingSlowQueries => 'Requêtes lentes de la base';

  @override
  String get settingsLoggingSlowQueriesSubtitle =>
      'Les requêtes lentes sont écrites dans slow_queries-YYYY-MM-DD.log';

  @override
  String get settingsMaintenanceOnboardingAnimationGallerySubtitle =>
      'Compare en direct les animations d’accueil et la page de connexion (débogage)';

  @override
  String get settingsMaintenanceOnboardingAnimationGalleryTitle =>
      'Galerie d’animations d’intégration';

  @override
  String get settingsMaintenanceOnboardingWelcomeSubtitle =>
      'Prévisualise l’accueil FTUE et les cartes des fournisseurs (débogage)';

  @override
  String get settingsMaintenanceOnboardingWelcomeTitle =>
      'Afficher l’accueil d’intégration';

  @override
  String get settingsMaintenanceTitle => 'Maintenance';

  @override
  String get settingsManualLanguageCzechTitle => 'Tchèque';

  @override
  String get settingsManualLanguageDanishTitle => 'Danois';

  @override
  String get settingsManualLanguageDutchTitle => 'Néerlandais';

  @override
  String get settingsManualLanguageEnglishTitle => 'Anglais';

  @override
  String get settingsManualLanguageFollowSystemSubtitle =>
      'Utilise la langue de ton appareil dans Lotti et le manuel si elle est prise en charge ; sinon, l’anglais.';

  @override
  String get settingsManualLanguageFollowSystemTitle => 'Suivre le système';

  @override
  String get settingsManualLanguageFrenchTitle => 'Français';

  @override
  String get settingsManualLanguageGermanTitle => 'Allemand';

  @override
  String get settingsManualLanguageItalianTitle => 'Italien';

  @override
  String get settingsManualLanguagePortugueseTitle => 'Portugais';

  @override
  String get settingsManualLanguageRomanianTitle => 'Roumain';

  @override
  String get settingsManualLanguageSpanishTitle => 'Espagnol';

  @override
  String get settingsManualLanguageSwedishTitle => 'Suédois';

  @override
  String get settingsManualLanguageTitle => 'Langue';

  @override
  String get settingsMatrixAcceptVerificationLabel =>
      'L\'autre appareil affiche des emojis, continuer';

  @override
  String get settingsMatrixCancel => 'Annuler';

  @override
  String get settingsMatrixContinueVerificationLabel =>
      'Accepter sur l\'autre appareil pour continuer';

  @override
  String get settingsMatrixDiagnosticCopied =>
      'Informations de diagnostic copiées dans le presse-papiers';

  @override
  String get settingsMatrixDiagnosticCopyButton =>
      'Copier dans le presse-papiers';

  @override
  String get settingsMatrixDiagnosticDialogTitle =>
      'Informations de diagnostic de synchronisation';

  @override
  String get settingsMatrixDiagnosticShowButton => 'Détails techniques';

  @override
  String get settingsMatrixLastUpdated => 'Dernière mise à jour :';

  @override
  String get settingsMatrixMaintenanceSubtitle =>
      'Maintenance et récupération Matrix';

  @override
  String get settingsMatrixMaintenanceTitle => 'Maintenance';

  @override
  String get settingsMatrixMetrics => 'Métriques de synchronisation';

  @override
  String get settingsMatrixNextPage => 'Page suivante';

  @override
  String get settingsMatrixPreviousPage => 'Page précédente';

  @override
  String get settingsMatrixSentMessagesLabel => 'Messages envoyés :';

  @override
  String settingsMatrixSentMessageType(String eventType) {
    return 'Envoyé ($eventType)';
  }

  @override
  String get settingsMatrixStartVerificationLabel => 'Démarrer la vérification';

  @override
  String get settingsMatrixStatsTitle => 'Statistiques Matrix';

  @override
  String get settingsMatrixTitle => 'Paramètres de synchronisation';

  @override
  String get settingsMatrixVerificationCancelledLabel =>
      'Annulé sur un autre appareil…';

  @override
  String get settingsMatrixVerificationSuccessConfirm => 'OK';

  @override
  String get settingsMatrixVerifyLabel => 'Vérifier';

  @override
  String get settingsMeasurableAggregationHelper =>
      'Comment les entrées d\'une journée sont combinées dans les graphiques';

  @override
  String get settingsMeasurableAggregationLabel => 'Agrégation par défaut';

  @override
  String get settingsMeasurableChoiceAdd => 'Ajouter un choix';

  @override
  String settingsMeasurableChoiceArchive(String title) {
    return 'Archiver $title';
  }

  @override
  String get settingsMeasurableChoiceNameHint => 'Nom du choix';

  @override
  String get settingsMeasurableChoiceNameRequired => 'Donne un nom à ce choix';

  @override
  String settingsMeasurableChoiceReorder(String title) {
    return 'Déplacer $title';
  }

  @override
  String settingsMeasurableChoiceRestore(String title) {
    return 'Restaurer $title';
  }

  @override
  String get settingsMeasurableChoicesArchivedDescription =>
      'Masqués à l\'enregistrement ; les entrées qui les ont utilisés affichent toujours leur nom.';

  @override
  String get settingsMeasurableChoicesArchivedTitle => 'Choix archivés';

  @override
  String get settingsMeasurableChoicesDescription =>
      'Tu en choisis un à chaque enregistrement. Renomme-les ou réordonne-les quand tu veux : les entrées déjà enregistrées gardent leur choix.';

  @override
  String get settingsMeasurableChoicesRequired => 'Ajoute au moins un choix';

  @override
  String get settingsMeasurableChoicesTitle => 'Choix possibles';

  @override
  String get settingsMeasurableDeleteTooltip => 'Supprimer type mesurable';

  @override
  String get settingsMeasurableDescriptionLabel => 'Description';

  @override
  String get settingsMeasurableDetailsLabel => 'Modifier l\'élément mesurable';

  @override
  String get settingsMeasurableNameLabel => 'Nom de la mesure';

  @override
  String get settingsMeasurablePrivateLabel => 'Privé :';

  @override
  String get settingsMeasurableSaveLabel => 'Enregistrer';

  @override
  String get settingsMeasurablesCreateTitle => 'Créer un élément mesurable';

  @override
  String get settingsMeasurablesEmptyState =>
      'Aucun élément mesurable pour le moment';

  @override
  String get settingsMeasurablesEmptyStateHint =>
      'Les éléments mesurables sont des valeurs que tu suis dans le temps — poids, eau, pas, ou un choix comme ton niveau de repos.';

  @override
  String get settingsMeasurablesErrorLoading =>
      'Erreur lors du chargement des éléments mesurables';

  @override
  String settingsMeasurablesNoMatchQuery(String query) {
    return 'Aucun élément mesurable ne correspond à \"$query\"';
  }

  @override
  String get settingsMeasurablesSearchHint =>
      'Rechercher des éléments mesurables…';

  @override
  String get settingsMeasurablesSubtitle =>
      'Configurer les types de données mesurables';

  @override
  String get settingsMeasurablesTitle => 'Éléments mesurables';

  @override
  String get settingsMeasurableUnitLabel => 'Abréviation d\'unité';

  @override
  String get settingsMeasurableValueKindChoice => 'Choix';

  @override
  String get settingsMeasurableValueKindHelper =>
      'Un nombre avec une unité, ou l\'un des choix que tu définis';

  @override
  String get settingsMeasurableValueKindLabel => 'Enregistré comme';

  @override
  String get settingsMeasurableValueKindNumber => 'Nombre';

  @override
  String get settingsNotificationsAgentCopyDescription =>
      'Une alerte d’objectif ou de contact reprend les mots de la bannière de l’agent au lieu d’une ligne fixe. Elle peut citer des détails, et elle s’affiche sur l’écran de verrouillage.';

  @override
  String get settingsNotificationsAgentCopyTitle =>
      'Alertes dans les mots de l’agent';

  @override
  String get settingsNotificationsAllowTitle => 'Autoriser les notifications';

  @override
  String get settingsNotificationsBadgeDescription =>
      'Affiche sur l’icône de l’app le nombre de tâches en cours.';

  @override
  String get settingsNotificationsBadgeTitle =>
      'Nombre de tâches sur l’icône de l’app';

  @override
  String get settingsNotificationsCheckInRemindersDescription =>
      'Quand il est temps de reprendre contact avec quelqu’un.';

  @override
  String get settingsNotificationsCheckInRemindersTitle => 'Rappels de contact';

  @override
  String get settingsNotificationsExplanation =>
      'Les alertes arrivent par les notifications de ton appareil. Choisis ce qui en mérite une. Tout, sauf les rappels d’habitude, reste aussi dans la cloche de Lotti.';

  @override
  String get settingsNotificationsGoalAlertsDescription =>
      'Quand un objectif dévie de sa trajectoire.';

  @override
  String get settingsNotificationsGoalAlertsTitle => 'Alertes d’objectif';

  @override
  String get settingsNotificationsHabitAutoCompletionsDescription =>
      'Quand Lotti coche une habitude pour toi à partir de tes données.';

  @override
  String get settingsNotificationsHabitAutoCompletionsTitle =>
      'Habitudes cochées automatiquement';

  @override
  String get settingsNotificationsHabitRemindersDescription =>
      'À l’heure que tu as fixée pour une habitude.';

  @override
  String get settingsNotificationsHabitRemindersTitle => 'Rappels d’habitude';

  @override
  String get settingsNotificationsKindsHeading => 'M’alerter pour';

  @override
  String get settingsNotificationsKindsNote =>
      'Désactiver un type n’arrête que ses alertes. Ses entrées restent visibles dans la cloche, sauf les rappels d’habitude, qui n’y ont pas d’entrée.';

  @override
  String get settingsNotificationsSubtitle =>
      'Quelles alertes t’arrivent en notification';

  @override
  String get settingsNotificationsSyncConflictsDescription =>
      'Quand une entrée a été modifiée sur deux appareils et demande ta relecture.';

  @override
  String get settingsNotificationsSyncConflictsTitle =>
      'Conflits de synchronisation';

  @override
  String get settingsNotificationsTaskSuggestionsDescription =>
      'Quand un agent a des suggestions sur une tâche, ou qu’une tâche est en retard.';

  @override
  String get settingsNotificationsTaskSuggestionsTitle =>
      'Suggestions de tâches';

  @override
  String get settingsNotificationsTitle => 'Notifications';

  @override
  String get settingsNotificationsWordingHeading => 'Formulation';

  @override
  String get settingsOnboardingActionSubtitle =>
      'Rouvre le parcours de bienvenue — connecte ton cerveau IA et crée une tâche';

  @override
  String get settingsOnboardingMetricsSubtitle =>
      'Entonnoir FTUE — installation, activation, rétention (débogage)';

  @override
  String get settingsOnboardingMetricsTitle => 'Métriques d\'intégration';

  @override
  String get settingsOnboardingReplayTitle => 'Revoir l\'intégration';

  @override
  String get settingsOnboardingStartTitle => 'Démarrer l\'intégration';

  @override
  String get settingsOnboardingStatusActivated =>
      'Tu as créé ta première tâche IA';

  @override
  String get settingsOnboardingStatusLoading => 'Chargement…';

  @override
  String get settingsOnboardingStatusNotActivated => 'Pas encore commencé';

  @override
  String get settingsOnboardingStatusTitle => 'Statut';

  @override
  String get settingsOnboardingSubtitle =>
      'Revois le parcours de bienvenue quand tu veux';

  @override
  String get settingsOnboardingTestResetConfirm => 'Réinitialiser';

  @override
  String get settingsOnboardingTestResetConfirmQuestion =>
      'Effacer l’historique des invites et les métriques de l’intégration ? Les plans Daily OS existants sont conservés, alors utilise un profil vierge pour tester tout le premier parcours Daily OS.';

  @override
  String get settingsOnboardingTestResetSubtitle =>
      'Efface l’historique des invites et les métriques ; les plans Daily OS existants sont conservés (débogage)';

  @override
  String get settingsOnboardingTestResetTitle =>
      'Réinitialiser l’état de test de l’intégration';

  @override
  String get settingsOnboardingTitle => 'Intégration';

  @override
  String get settingsOptionsTitle => 'Options';

  @override
  String get settingsPreferencesSubtitle =>
      'Thème, animations, notifications, voix et raccourcis';

  @override
  String get settingsPreferencesTitle => 'Préférences';

  @override
  String get settingsResetGeminiConfirm => 'Réinitialiser';

  @override
  String get settingsResetGeminiConfirmQuestion =>
      'Cela affichera à nouveau la boîte de dialogue de configuration de Gemini. Continuer ?';

  @override
  String get settingsResetGeminiSubtitle =>
      'Afficher à nouveau la boîte de dialogue de configuration de Gemini';

  @override
  String get settingsResetGeminiTitle =>
      'Réinitialiser le dialogue de configuration Gemini';

  @override
  String get settingsResetHintsConfirm => 'Confirmer';

  @override
  String get settingsResetHintsConfirmQuestion =>
      'Réinitialiser les astuces dans l\'application ?';

  @override
  String settingsResetHintsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count astuces réinitialisées',
      one: 'Une astuce réinitialisée',
      zero: 'Aucune astuce réinitialisée',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetHintsSubtitle =>
      'Effacer les conseils ponctuels et les astuces d\'introduction';

  @override
  String get settingsResetHintsTitle =>
      'Réinitialiser les astuces de l\'application';

  @override
  String get settingsSaveFailedToast =>
      'Impossible d\'enregistrer tes modifications';

  @override
  String get settingsSectionsIntro =>
      'Chaque section que tu actives obtient sa propre place dans la navigation. La désactiver ne fait que la masquer – rien de ce que tu as enregistré n’est supprimé.';

  @override
  String get settingsSectionsSubtitle =>
      'Choisis les parties de Lotti que tu utilises';

  @override
  String get settingsSectionsTitle => 'Sections';

  @override
  String get settingsSpeechDictionaryAllCategories => 'Toutes les catégories';

  @override
  String get settingsSpeechDictionaryCategoriesChoose =>
      'Choisir des catégories';

  @override
  String get settingsSpeechDictionaryCategoriesDescription =>
      'N’utilise ce terme que pour les enregistrements de ces catégories, pour que le jargon ne s’invite pas dans des transcriptions sans rapport. Sans sélection, il s’applique partout.';

  @override
  String get settingsSpeechDictionaryCategoriesHeading => 'Catégories';

  @override
  String get settingsSpeechDictionaryCreateTitle => 'Ajouter un terme';

  @override
  String settingsSpeechDictionaryDeleteConfirmMessage(String term) {
    return '« $term » ne servira plus à corriger les transcriptions.';
  }

  @override
  String get settingsSpeechDictionaryDeleteConfirmTitle => 'Supprimer le terme';

  @override
  String settingsSpeechDictionaryDeleteSuccess(String term) {
    return 'Terme « $term » supprimé';
  }

  @override
  String get settingsSpeechDictionaryEditTitle => 'Modifier le terme';

  @override
  String get settingsSpeechDictionaryEmptyState => 'Aucun terme pour l’instant';

  @override
  String get settingsSpeechDictionaryEmptyStateHint =>
      'Ajoute les noms, lieux et termes techniques que la reconnaissance vocale écrit mal.';

  @override
  String get settingsSpeechDictionaryErrorEmpty => 'Saisis un terme';

  @override
  String get settingsSpeechDictionaryErrorLoading =>
      'Impossible de charger le dictionnaire';

  @override
  String get settingsSpeechDictionaryMisheardDescription =>
      'Graphies sous lesquelles ce terme ressort souvent, séparées par des points-virgules. Elles aident l’étape de correction à le repérer, qui décide toujours selon le contexte.';

  @override
  String get settingsSpeechDictionaryMisheardHeading => 'Mal entendu comme';

  @override
  String get settingsSpeechDictionaryMisheardHint =>
      'Cuban Eddies; Cooper Netties';

  @override
  String settingsSpeechDictionaryNoMatchCreate(String query) {
    return 'Ajouter « $query »';
  }

  @override
  String settingsSpeechDictionaryNoMatchQuery(String query) {
    return 'Aucun terme ne correspond à « $query »';
  }

  @override
  String get settingsSpeechDictionarySearchHint => 'Rechercher des termes…';

  @override
  String get settingsSpeechDictionarySubtitle =>
      'Noms, lieux et jargon pour la transcription';

  @override
  String get settingsSpeechDictionaryTermHint => 'Kubernetes';

  @override
  String get settingsSpeechDictionaryTermLabel => 'Terme';

  @override
  String get settingsSpeechDictionaryTitle => 'Dictionnaire vocal';

  @override
  String get settingsSpeechSubtitle => 'Voix et lecture à voix haute';

  @override
  String get settingsSpeechTitle => 'Parole';

  @override
  String get settingsSyncConflictsSubtitle =>
      'Résoudre les conflits de synchro';

  @override
  String get settingsSyncNodeProfileCapabilitiesEmpty =>
      'Aucune détectée — le déclenchement automatique de l\'inférence audio synchronisée ne ciblera pas cet appareil.';

  @override
  String get settingsSyncNodeProfileCapabilitiesLabel =>
      'Capacités d\'IA détectées';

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
      'Visible par tes autres appareils lorsque tu choisis lequel épingler à un profil.';

  @override
  String get settingsSyncNodeProfileDisplayNameLabel => 'Nom de l\'appareil';

  @override
  String get settingsSyncNodeProfileKnownNodesEmpty =>
      'Aucun autre appareil n\'a encore publié de profil.';

  @override
  String get settingsSyncNodeProfileKnownNodesTitle =>
      'Appareils de synchronisation connus';

  @override
  String get settingsSyncNodeProfileSaveButton => 'Enregistrer';

  @override
  String get settingsSyncNodeProfileSubtitle =>
      'Nom et capacités de l’appareil';

  @override
  String get settingsSyncNodeProfileTitle => 'Cet appareil';

  @override
  String get settingsSyncOutboxTitle => 'Boîte d\'envoi de synchronisation';

  @override
  String get settingsSyncStatsSubtitle =>
      'Inspecter les métriques du pipeline de synchronisation';

  @override
  String get settingsSyncSubtitle =>
      'Configurer la synchronisation et voir les statistiques';

  @override
  String get settingsSystemHealthSubtitle =>
      'Analyser les journaux récents et copier un rapport partageable';

  @override
  String get settingsSystemHealthTitle => 'État du système';

  @override
  String get settingsThemingAutomatic => 'Automatique';

  @override
  String get settingsThemingDark => 'Apparence sombre';

  @override
  String get settingsThemingLight => 'Apparence claire';

  @override
  String get settingsThemingSubtitle =>
      'Personnaliser l\'apparence et les thèmes';

  @override
  String get settingsThemingTitle => 'Thème';

  @override
  String get settingsTreeCategoryEmptyBody =>
      'Choisis un sous-réglage à gauche.';

  @override
  String get settingsTreeEmptyStateBody =>
      'Choisis une rubrique à gauche pour commencer.';

  @override
  String get settingsTreeResizeHandleLabel =>
      'Redimensionner l\'arborescence des paramètres';

  @override
  String get settingsTreeRootCrumb => 'Paramètres';

  @override
  String get settingsWhatsNewSubtitle =>
      'Découvre les dernières mises à jour et fonctionnalités';

  @override
  String get settingsWhatsNewTitle => 'Quoi de neuf';

  @override
  String get settingsYearInSpaceSubtitle => 'Traverse ta dernière année en 3D';

  @override
  String get sherpaAllFamilies => 'Toutes les familles';

  @override
  String sherpaCatalogMatches(int count, int total) {
    return '$count sur $total modèles';
  }

  @override
  String sherpaDeleteModel(String model) {
    return 'Supprimer $model de cet appareil';
  }

  @override
  String get sherpaDownloadAction => 'Télécharger';

  @override
  String sherpaDownloadModel(String model) {
    return 'Télécharger $model';
  }

  @override
  String get sherpaInstalledModelsTitle => 'Modèles installés';

  @override
  String get sherpaInstallingModel => 'Installation du modèle';

  @override
  String get sherpaLanguageCantonese => 'Cantonais';

  @override
  String get sherpaModelCatalogTitle => 'Catalogue de modèles';

  @override
  String get sherpaModelConfigurationError =>
      'Le modèle a été téléchargé, mais sa configuration n’a pas pu être enregistrée.';

  @override
  String get sherpaModelError =>
      'L’opération sur le modèle a échoué. Réessaie.';

  @override
  String get sherpaModelFamily => 'Famille de modèles';

  @override
  String get sherpaModelInstalled => 'Téléchargé';

  @override
  String get sherpaModelNotInstalled => 'Télécharge un modèle sur cet appareil';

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
      'Transcris sur cet appareil sans serveur. Télécharge un modèle, puis sélectionne-le dans ton profil d’inférence.';

  @override
  String get sidebarActiveSectionTitle => 'Activité';

  @override
  String get sidebarActivityCollapseTooltip => 'Réduire l’activité';

  @override
  String get sidebarActivityExpandTooltip => 'Développer l’activité';

  @override
  String get sidebarAudioRecordingStatusLabel => 'Enregistrement';

  @override
  String get sidebarRunningTimerLabel => 'Minuteur en cours';

  @override
  String get sidebarRunningTimerStopTooltip => 'Arrêter le minuteur';

  @override
  String get sidebarTimerStatusLabel => 'Minuteur';

  @override
  String get sidebarToggleCollapseLabel => 'Réduire la barre latérale';

  @override
  String get sidebarToggleExpandLabel => 'Développer la barre latérale';

  @override
  String sidebarWakesActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actifs',
      one: '1 actif',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesCancelTooltip => 'Annuler l\'agent';

  @override
  String get sidebarWakesHeader => 'Agents';

  @override
  String get sidebarWakesNow => 'maintenant';

  @override
  String get sidebarWakesOpenList => 'Ouvrir la liste';

  @override
  String get sidebarWakesOpenTask => 'Ouvrir la tâche';

  @override
  String sidebarWakesQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en file',
      one: '1 en file',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesQueuedLabel => 'En file';

  @override
  String get sidebarWakesWorkingLabel => 'En cours';

  @override
  String get skillsSectionTitle => 'Compétences';

  @override
  String get socialImportAddFile => 'Ajouter un autre fichier';

  @override
  String get socialImportAnother => 'Importer un autre export';

  @override
  String get socialImportBrokenBody =>
      'Cet appareil n’a pas pu enregistrer un fichier. Vérifie qu’il reste assez d’espace libre, puis continue. Rien n’est importé deux fois.';

  @override
  String get socialImportBrokenTitle => 'L’import s’est arrêté';

  @override
  String get socialImportCanLeave =>
      'Tu peux quitter cette page. L’import continue.';

  @override
  String get socialImportCategory => 'Catégorie (facultatif)';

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

    return 'Publications par an, de $from à $to. Le plus en $year : $countString.';
  }

  @override
  String get socialImportChooseFiles => 'Choisir des fichiers ZIP';

  @override
  String get socialImportChooseOther => 'Choisir un autre fichier';

  @override
  String get socialImportCityCredit => 'Noms des villes : GeoNames, CC BY 4.0';

  @override
  String get socialImportDamagedBody =>
      'Le téléchargement est peut-être incomplet. Télécharge à nouveau l’export, puis choisis le nouveau fichier.';

  @override
  String get socialImportDamagedTitle => 'Ce fichier est illisible';

  @override
  String socialImportDeletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString publications que tu as supprimées restent supprimées.',
      one: '1 publication que tu as supprimée reste supprimée.',
    );
    return '$_temp0';
  }

  @override
  String get socialImportDeleteZips =>
      'Tu peux maintenant supprimer les fichiers ZIP. Lotti a ses propres copies des photos et vidéos.';

  @override
  String get socialImportDoneBody => 'Désormais dans ta chronologie.';

  @override
  String socialImportFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entrées n’ont pas pu être enregistrées',
      one: '1 entrée n’a pas pu être enregistrée',
    );
    return '$_temp0';
  }

  @override
  String get socialImportFilesTitle => '2. Ajoute les fichiers ici';

  @override
  String get socialImportGoOn => 'Continuer';

  @override
  String get socialImportGoToBeginning => 'Aller au début';

  @override
  String get socialImportHtmlBody =>
      'Lotti ne lit que le format JSON. Redemande l’export et choisis JSON comme format.';

  @override
  String get socialImportHtmlTitle => 'Cet export est au format HTML';

  @override
  String socialImportJoined(String date) {
    return 'Tu t’es inscrit·e le $date. Ce sera le début de ta chronologie.';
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
          '$countString publications sont déjà là. Tes notes, photos et modifications restent telles quelles.',
      one: '1 publication est déjà là. Tes notes, photos et modifications restent telles quelles.',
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
      other: '$countString éléments n’ont pas pu être importés',
      one: '1 élément n’a pas pu être importé',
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
      other: '$countString publications montrent leurs j’aime',
      one: '1 publication montre ses j’aime',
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
      other: '$countString photos ou vidéos ne sont pas dans l’export',
      one: '1 photo ou vidéo n’est pas dans l’export',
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
      other: '$countString nouvelles publications',
      one: '1 nouvelle publication',
      zero: '0 nouvelle publication',
    );
    return '$_temp0';
  }

  @override
  String get socialImportNothingNew =>
      'Tout ce que contient cet export est déjà là';

  @override
  String get socialImportPartBody =>
      'Les publications les mentionnent, mais elles ne sont pas dans ces fichiers. Ton export est sans doute arrivé en plusieurs parties. Ajoute les autres, ou importe sans elles.';

  @override
  String socialImportPartTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il manque $countString photos et vidéos',
      one: 'Il manque 1 photo ou vidéo',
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
      other: '$countString photos',
      one: '1 photo',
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
      other: '$countString publications ont un lieu',
      one: '1 publication a un lieu',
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
      other: '$countString publications',
      one: '1 publication',
      zero: '0 publication',
    );
    return '$_temp0';
  }

  @override
  String get socialImportPrivacy =>
      'Les fichiers sont lus sur cet appareil. Les publications importées se synchronisent ensuite avec tes propres appareils, comme toutes tes entrées. Elles ne sont envoyées à aucune IA.';

  @override
  String socialImportProgress(int total, String year) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'sur $totalString. Actuellement en $year.';
  }

  @override
  String get socialImportReading => 'Lecture de ton export…';

  @override
  String get socialImportShowInLogbook => 'Afficher dans le Journal';

  @override
  String socialImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importer $countString publications',
      one: 'Importer 1 publication',
    );
    return '$_temp0';
  }

  @override
  String get socialImportStep1Body =>
      'Tes informations et autorisations, puis exporter tes informations.';

  @override
  String get socialImportStep1Title => 'Ouvre l’Espace Comptes';

  @override
  String get socialImportStep2Body =>
      'Pour Instagram, choisis aussi tes stories. Le format HTML ne peut pas être lu.';

  @override
  String get socialImportStep2Title =>
      'Choisis les publications, et JSON comme format';

  @override
  String get socialImportStep3Body =>
      'Cela peut prendre des heures ou des jours. Télécharge ensuite les fichiers ZIP.';

  @override
  String get socialImportStep3Title => 'Attends l’e-mail';

  @override
  String get socialImportStepsTitle =>
      '1. Récupère ton export Facebook ou Instagram';

  @override
  String get socialImportStop => 'Arrêter l’import';

  @override
  String socialImportStoppedBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Il en reste $countString. Rien n’est importé deux fois, tu peux donc continuer quand tu veux.';
  }

  @override
  String get socialImportStopping => 'Arrêt en cours…';

  @override
  String socialImportStoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'L’export contient $countString stories',
      one: 'L’export contient 1 story',
    );
    return '$_temp0';
  }

  @override
  String get socialImportSubtitle =>
      'Ramène tes anciennes publications dans ta chronologie';

  @override
  String get socialImportTitle => 'Importer des réseaux sociaux';

  @override
  String socialImportUndated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString publications n’ont pas de date',
      one: '1 publication n’a pas de date',
    );
    return '$_temp0';
  }

  @override
  String get socialImportUnknownBody =>
      'Cela ne ressemble pas à un export Facebook, Instagram ou X. Vérifie que tu as choisi le bon fichier.';

  @override
  String get socialImportUnknownTitle => 'Aucune publication trouvée';

  @override
  String socialImportUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString photos ou vidéos sont illisibles',
      one: '1 photo ou vidéo est illisible',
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
      other: '$countString vidéos',
      one: '1 vidéo',
    );
    return '$_temp0';
  }

  @override
  String get socialImportXStep1Body =>
      'Ton compte, puis Télécharger une archive de tes données.';

  @override
  String get socialImportXStep1Title => 'Ouvre Paramètres et confidentialité';

  @override
  String get socialImportXStep2Body =>
      'X demande ton mot de passe et peut t’envoyer un code.';

  @override
  String get socialImportXStep2Title =>
      'Confirme que c’est bien toi et demande l’archive';

  @override
  String get socialImportXStep3Body =>
      'X envoie un e-mail et une notification quand l’archive est prête. Cela peut prendre un jour ou plus. Télécharge ensuite le fichier ZIP.';

  @override
  String get socialImportXStep3Title => 'Attends l’avis';

  @override
  String get socialImportXStepsTitle => 'Ou récupère ton archive X';

  @override
  String get socialImportYourFiles => 'Tes fichiers';

  @override
  String get socialPostAddLikes => 'Ajouter des j’aime';

  @override
  String socialPostJoined(String platform) {
    return 'Tu as rejoint $platform';
  }

  @override
  String socialPostLikes(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString j’aime',
      one: '1 j’aime',
      zero: '0 j’aime',
    );
    return '$_temp0';
  }

  @override
  String get socialPostLikesHint =>
      'Toutes les réactions ensemble. Laisse vide si tu ne sais pas.';

  @override
  String get socialPostLikesInvalid => 'Saisis un nombre entier.';

  @override
  String get socialPostLikesTitle => 'J’aime';

  @override
  String socialPostStory(String platform) {
    return 'Story $platform';
  }

  @override
  String socialPostWith(String names) {
    return 'avec $names';
  }

  @override
  String get speechLanguageAfrikaans => 'Afrikaans';

  @override
  String get speechLanguageAlbanian => 'Albanais';

  @override
  String get speechLanguageAmharic => 'Amharique';

  @override
  String get speechLanguageArmenian => 'Arménien';

  @override
  String get speechLanguageAssamese => 'Assamais';

  @override
  String get speechLanguageAzerbaijani => 'Azerbaïdjanais';

  @override
  String get speechLanguageBashkir => 'Bachkir';

  @override
  String get speechLanguageBelarusian => 'Biélorusse';

  @override
  String get speechLanguageBosnian => 'Bosniaque';

  @override
  String get speechLanguageBurmese => 'Birman';

  @override
  String get speechLanguageChineseSimplified => 'Chinois simplifié';

  @override
  String get speechLanguageChineseTraditional => 'Chinois traditionnel';

  @override
  String get speechLanguageGeorgian => 'Géorgien';

  @override
  String get speechLanguageGujarati => 'Goudjarati';

  @override
  String get speechLanguageIcelandic => 'Islandais';

  @override
  String get speechLanguageKannada => 'Kannada';

  @override
  String get speechLanguageKazakh => 'Kazakh';

  @override
  String get speechLanguageKhmer => 'Khmer';

  @override
  String get speechLanguageKurdishKurmanji => 'Kurde (Kurmancî)';

  @override
  String get speechLanguageKurdishSorani => 'Kurde (Soranî)';

  @override
  String get speechLanguageKyrgyz => 'Kirghize';

  @override
  String get speechLanguageLao => 'Lao';

  @override
  String get speechLanguageMacedonian => 'Macédonien';

  @override
  String get speechLanguageMalay => 'Malais';

  @override
  String get speechLanguageMalayalam => 'Malayalam';

  @override
  String get speechLanguageMarathi => 'Marathi';

  @override
  String get speechLanguageMongolian => 'Mongol';

  @override
  String get speechLanguageNorwegianBokmal => 'Norvégien bokmål';

  @override
  String get speechLanguageNorwegianNynorsk => 'Norvégien nynorsk';

  @override
  String get speechLanguageOdia => 'Odia';

  @override
  String get speechLanguagePersian => 'Persan';

  @override
  String get speechLanguagePunjabi => 'Pendjabi';

  @override
  String get speechLanguageSerbianCyrillic => 'Serbe (cyrillique)';

  @override
  String get speechLanguageSerbianLatin => 'Serbe (latin)';

  @override
  String get speechLanguageSinhala => 'Cingalais';

  @override
  String get speechLanguageTajik => 'Tadjik';

  @override
  String get speechLanguageTamil => 'Tamoul';

  @override
  String get speechLanguageTatar => 'Tatar';

  @override
  String get speechLanguageTelugu => 'Télougou';

  @override
  String get speechLanguageTurkmen => 'Turkmène';

  @override
  String get speechLanguageUrdu => 'Ourdou';

  @override
  String get speechLanguageUzbekCyrillic => 'Ouzbek (cyrillique)';

  @override
  String get speechLanguageUzbekLatin => 'Ouzbek (latin)';

  @override
  String get speechModalSelectLanguage => 'Sélectionner la langue';

  @override
  String get speechModalTitle => 'Reconnaissance vocale';

  @override
  String get speechNoAudioRecorded =>
      'Aucun son n\'a été enregistré. Réessaie.';

  @override
  String get speechSettingsAutoPrepareChatAudio =>
      'Préparer automatiquement l’audio du chat';

  @override
  String get speechSettingsChatAudioDescription =>
      'Prépare les nouvelles réponses du chat sur cet appareil pour accélérer la lecture. Le son démarre uniquement quand tu appuies sur lecture.';

  @override
  String get speechSettingsChatAudioLabel => 'Audio du chat';

  @override
  String speechSettingsCloudVoiceChanged(String language, String voice) {
    return 'Voix pour $language : $voice';
  }

  @override
  String get speechSettingsCloudVoiceChosenTag => 'Ton choix';

  @override
  String speechSettingsCloudVoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voix',
      one: '1 voix',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCloudVoiceDefaultTag => 'Par défaut';

  @override
  String speechSettingsCloudVoiceInUse(String voice) {
    return 'Utilisée : $voice';
  }

  @override
  String speechSettingsCloudVoiceListen(String voice) {
    return 'Écouter $voice';
  }

  @override
  String get speechSettingsCloudVoicePickerHint =>
      'Touche une voix pour l’écouter et l’utiliser.';

  @override
  String get speechSettingsCloudVoicePreviousTag => 'Précédente';

  @override
  String get speechSettingsCloudVoiceSample =>
      'Salut ! Voici ma voix quand je te lis tes résumés.';

  @override
  String get speechSettingsCloudVoicesDescription =>
      'Chaque langue est lue avec la voix affichée. Touche-la pour l’écouter ou la changer.';

  @override
  String get speechSettingsCloudVoicesFewerLanguages => 'Moins de langues';

  @override
  String speechSettingsCloudVoiceSheetTitle(String language) {
    return 'Voix : $language';
  }

  @override
  String get speechSettingsCloudVoicesLabel => 'Voix dans le cloud';

  @override
  String get speechSettingsCloudVoicesLoading => 'Chargement des voix';

  @override
  String get speechSettingsCloudVoicesNone =>
      'La lecture à voix haute utilise la voix de l’appareil. Pour utiliser une voix dans le cloud, choisis un modèle de lecture à voix haute dans un profil d’inférence.';

  @override
  String speechSettingsCloudVoicesOtherLanguages(int count) {
    return 'Autres langues ($count)';
  }

  @override
  String get speechSettingsCloudVoicesRetry => 'Réessayer';

  @override
  String get speechSettingsCloudVoicesUnavailable =>
      'Impossible de charger les voix. Vérifie la connexion et la clé API du fournisseur.';

  @override
  String speechSettingsCloudVoicesWithChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avec plusieurs voix au choix',
      one: '1 avec plusieurs voix au choix',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCoachSoundDescription =>
      'Dans les questions d\'un nouvel objectif et dans « Passer les objectifs en revue », ton coach pose chaque question à voix haute. C\'est l\'interrupteur « Son » en haut d\'une séance.';

  @override
  String get speechSettingsCoachSoundLabel => 'Séances avec ton coach';

  @override
  String get speechSettingsCoachSoundTitle =>
      'Poser les questions d\'une séance à voix haute';

  @override
  String get speechSettingsModelDescription => 'Modèle vocal sur l\'appareil';

  @override
  String speechSettingsModelDownloadSize(String size) {
    return '$size · téléchargé une seule fois, à ta première lecture à voix haute';
  }

  @override
  String get speechSettingsModelLabel => 'Modèle';

  @override
  String get speechSettingsRecommendedBadge => 'Recommandé';

  @override
  String get speechSettingsSpeedDescription =>
      'À quelle vitesse les résumés sont lus';

  @override
  String get speechSettingsSpeedLabel => 'Vitesse de lecture';

  @override
  String get speechSettingsVoiceDescription =>
      'Pour les profils sans voix dans le cloud';

  @override
  String get speechSettingsVoiceLabel => 'Voix de l’appareil';

  @override
  String get speechVoiceGenderFemale => 'Féminine';

  @override
  String get speechVoiceGenderMale => 'Masculine';

  @override
  String get speechVoicePreviewTooltip => 'Écouter la voix';

  @override
  String get spotifyImportAccountDataBody =>
      'Les données du compte (Account data) ne couvrent que la dernière année. Demande à Spotify l’historique de streaming étendu (Extended streaming history).';

  @override
  String get spotifyImportAccountDataTitle => 'C’est l’autre fichier';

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

    return 'Écoutes par an, de $from à $to. Maximum en $year : $countString.';
  }

  @override
  String spotifyImportCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString écoutes',
      one: '1 écoute',
      zero: '0 écoutes',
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
      other: '$countString écoutes que tu as supprimées restent supprimées.',
      one: '1 écoute que tu as supprimée reste supprimée.',
      zero: '0 écoutes que tu as supprimées restent supprimées.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportDone =>
      'Tu les trouves sur la page du jour. Le Journal les montre quand tu choisis Musique dans son filtre.';

  @override
  String get spotifyImportFrom => 'Commencer par';

  @override
  String spotifyImportKnown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString écoutes sont déjà ici.',
      one: '1 écoute est déjà ici.',
      zero: '0 écoutes sont déjà ici.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportPrivacy =>
      'Les fichiers sont lus sur cet appareil. Ils contiennent aussi des adresses IP, des appareils et des pays, qui ne vont pas dans tes entrées. Les titres se synchronisent ensuite avec tes propres appareils, comme toutes tes entrées. Ils ne sont envoyés à aucune IA.';

  @override
  String spotifyImportShort(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString écoutes de moins de 30 secondes sont laissées de côté.',
      one: '1 écoute de moins de 30 secondes est laissée de côté.',
      zero: '0 écoutes de moins de 30 secondes sont laissées de côté.',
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
      other: 'Importer $countString écoutes',
      one: 'Importer 1 écoute',
      zero: 'Importer 0 écoutes',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportStep1Body =>
      'Connecte-toi, puis descends jusqu’au téléchargement de tes données.';

  @override
  String get spotifyImportStep1Title => 'Ouvre spotify.com/account/privacy';

  @override
  String get spotifyImportStep2Body =>
      'Il couvre toutes tes années sur Spotify. Les données du compte (Account data) ne couvrent que la dernière.';

  @override
  String get spotifyImportStep2Title =>
      'Choisis l’historique de streaming étendu (Extended streaming history)';

  @override
  String get spotifyImportStepsTitle =>
      '1. Récupère ton historique chez Spotify';

  @override
  String get spotifyImportSubtitle => 'Garde les titres que tu as écoutés';

  @override
  String get spotifyImportTitle => 'Importer l’historique Spotify';

  @override
  String get spotifyImportUnknownBody =>
      'Choisis le fichier ZIP que Spotify a créé pour ton historique de streaming étendu (Extended streaming history).';

  @override
  String get spotifyImportUnknownTitle => 'Ce n’est pas un historique Spotify';

  @override
  String spotifyImportUnnamed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$countString écoutes aux informations incomplètes sont laissées de côté.',
      one: '1 écoute aux informations incomplètes est laissée de côté.',
      zero: '0 écoutes aux informations incomplètes sont laissées de côté.',
    );
    return '$_temp0';
  }

  @override
  String get surveyBackButton => 'Retour';

  @override
  String get surveyCancelConfirmation => 'Annuler le questionnaire ?';

  @override
  String get surveyChooseOneOption => 'Choisis une option';

  @override
  String get surveyChooseOneOrMoreOptions => 'Choisis une ou plusieurs options';

  @override
  String get surveyDiscardConfirmation =>
      'Abandonner les réponses et quitter ?';

  @override
  String get surveyInputNumberValidation => 'Saisis un nombre';

  @override
  String get surveyNextButton => 'Suivant';

  @override
  String get surveyNoButton => 'Non';

  @override
  String get surveyProgressOf => 'sur';

  @override
  String get surveyTapToAnswer => 'Appuie pour répondre';

  @override
  String get surveyValueAnd => 'et';

  @override
  String get surveyValueBetween => 'Doit être compris entre';

  @override
  String get surveyYesButton => 'Oui';

  @override
  String get syncAddDeviceAction => 'Ajouter un appareil';

  @override
  String get syncAddDeviceConnected =>
      'Le nouvel appareil a rejoint — termine la vérification par émojis avant l’envoi.';

  @override
  String get syncAddDeviceCopyCode => 'Copier le code d’appairage';

  @override
  String get syncAddDeviceGenerateFailed =>
      'Impossible de créer un code d’appairage. Réessaie.';

  @override
  String get syncAddDeviceHideCode => 'Masquer le code d’appairage';

  @override
  String get syncAddDeviceIntro =>
      'Installe Lotti dessus, ouvre Réglages → Synchronisation → Appareils et choisis « Configurer la synchronisation ».';

  @override
  String get syncAddDeviceRevealCode => 'Afficher le code d’appairage en texte';

  @override
  String get syncAddDeviceRosterError =>
      'Impossible de vérifier si le nouvel appareil a rejoint le compte.';

  @override
  String get syncAddDeviceSecurityNote =>
      'Ce code est une clé de ton compte — ne le montre qu\'à ton propre nouvel appareil.';

  @override
  String get syncAddDeviceSendMessages => 'Envoyer l’historique des messages';

  @override
  String get syncAddDeviceSendSettings => 'Envoyer les réglages';

  @override
  String get syncAddDeviceSendSettingsReady =>
      'Nouvel appareil vérifié — prêt à recevoir.';

  @override
  String get syncAddDeviceStepScanTitle => 'Scanne ceci sur le nouvel appareil';

  @override
  String get syncAddDeviceTimelineJoined =>
      'Connecté — confirme les émojis sur les deux écrans';

  @override
  String get syncAddDeviceTimelineVerified =>
      'Vérifié — prêt pour la passation';

  @override
  String get syncAddDeviceTimelineWaiting => 'En attente du nouvel appareil…';

  @override
  String get syncAddDeviceUnavailable =>
      'Configure la synchronisation sur cet appareil avant d’en ajouter un autre.';

  @override
  String get syncAddDeviceUnlockHint =>
      'Se débloque après la correspondance des émojis — avant cela, le nouvel appareil ne pourrait de toute façon pas les déchiffrer.';

  @override
  String get syncCredentialsEditDetails => 'Modifier les identifiants';

  @override
  String get syncCredentialsErrorConfigurationFailed =>
      'Connecté, mais le salon de synchronisation n\'a pas pu être créé. Réessaie ; si ça continue d\'échouer, vérifie que le compte a le droit de créer des salons.';

  @override
  String get syncCredentialsErrorHomeserver =>
      'Saisis le serveur sous forme d\'adresse web commençant par https://.';

  @override
  String get syncCredentialsErrorLoginFailed =>
      'Le serveur n\'a pas accepté ces identifiants. Vérifie l\'adresse du serveur, l\'identifiant Matrix et le mot de passe, puis réessaie.';

  @override
  String get syncCredentialsErrorPassword =>
      'Saisis le mot de passe du compte.';

  @override
  String get syncCredentialsErrorUser =>
      'Saisis ton identifiant Matrix complet, par exemple @nom:example.com.';

  @override
  String get syncCredentialsFailedTitle =>
      'Cette connexion n\'a pas fonctionné';

  @override
  String get syncCredentialsHidePassword => 'Masquer le mot de passe';

  @override
  String get syncCredentialsHomeserverHint => 'https://matrix.example.com';

  @override
  String get syncCredentialsHomeserverLabel => 'Adresse du serveur';

  @override
  String get syncCredentialsIntro =>
      'Lotti se connecte et crée un salon de synchronisation chiffré sur ce compte. Utilise un compte réservé à la synchronisation, pas celui avec lequel tu discutes.';

  @override
  String get syncCredentialsKeptOnDevice =>
      'Ton mot de passe reste dans le stockage sécurisé de cet appareil et Lotti ne le modifie jamais. Seul le serveur que tu indiques le voit — ainsi que les codes d\'appairage que tu créeras plus tard pour tes propres appareils, qui le contiennent pour qu\'ils puissent se connecter eux aussi.';

  @override
  String get syncCredentialsPasswordLabel => 'Mot de passe';

  @override
  String get syncCredentialsShowPassword => 'Afficher le mot de passe';

  @override
  String get syncCredentialsSubmit =>
      'Se connecter et configurer la synchronisation';

  @override
  String get syncCredentialsTitle => 'Connecte-toi avec ton compte Matrix';

  @override
  String get syncCredentialsUsePairingCode =>
      'Utiliser plutôt un code d\'appairage';

  @override
  String get syncCredentialsUserHint => '@nom:example.com';

  @override
  String get syncCredentialsUserLabel => 'Identifiant Matrix';

  @override
  String get syncDeleteConfigConfirm => 'Arrêter la synchronisation';

  @override
  String get syncDeleteConfigQuestion =>
      'Arrêter la synchronisation sur cet appareil ?';

  @override
  String get syncDeviceRemovalInProgress => 'Suppression de l\'appareil…';

  @override
  String syncDevicesCount(num count, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appareils sur $server',
      one: '1 appareil sur $server',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesJustJoined(String deviceName) {
    return '$deviceName vient de se connecter et est vérifié';
  }

  @override
  String get syncDevicesJustJoinedHint =>
      'Transmets-lui maintenant tes réglages et ton historique de messages.';

  @override
  String get syncDevicesKeylessHint =>
      'L\'appairage n\'a jamais été terminé — il ne peut être que supprimé.';

  @override
  String syncDevicesLastSeen(String date) {
    return 'Vu pour la dernière fois le $date';
  }

  @override
  String get syncDevicesLoadFailed =>
      'Impossible de charger la liste des appareils.';

  @override
  String get syncDevicesOnlyThisDevice =>
      'Aucun autre appareil n\'est connecté.';

  @override
  String syncDevicesPaired(String date) {
    return 'Appairé le $date';
  }

  @override
  String syncDevicesPausedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count appareils non vérifiés ne peuvent pas lire les nouvelles entrées — supprime-les ou vérifie-les ci-dessous.',
      one: '1 appareil non vérifié ne peut pas lire les nouvelles entrées — supprime-le ou vérifie-le ci-dessous.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerDeleteOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count appareils non vérifiés ne peuvent pas lire les nouvelles entrées — supprime-les ci-dessous.',
      one: '1 appareil non vérifié ne peut pas lire les nouvelles entrées — supprime-le ci-dessous.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerVerifyOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count appareils non vérifiés ne peuvent pas lire les nouvelles entrées — vérifie-les ci-dessous.',
      one: '1 appareil non vérifié ne peut pas lire les nouvelles entrées — vérifie-le ci-dessous.',
    );
    return '$_temp0';
  }

  @override
  String get syncDevicesStaleHint => 'Probablement plus utilisé';

  @override
  String get syncDevicesSyncResumed =>
      'Chaque appareil appairé peut à nouveau lire tes entrées.';

  @override
  String get syncDevicesThisDeviceChip => 'Cet appareil';

  @override
  String get syncDevicesUnverifiedChip => 'Non vérifié';

  @override
  String get syncDevicesVerifiedChip => 'Vérifié';

  @override
  String get syncDisconnectExplanation =>
      'Tes entrées restent sur cet appareil. Il est déconnecté du compte de synchronisation et aura besoin d’un nouveau code pour se resynchroniser. Tes autres appareils ne sont pas affectés.';

  @override
  String get syncDisconnectFailed =>
      'Impossible d’arrêter la synchronisation de cet appareil. Vérifie ta connexion et réessaie.';

  @override
  String get syncEntitiesConfirm => 'Démarrer la synchronisation';

  @override
  String get syncEntitiesMessage => 'Choisis les données à synchroniser.';

  @override
  String get syncEntitiesSuccessDescription => 'Tout est à jour.';

  @override
  String get syncEntitiesSuccessTitle => 'Synchronisation terminée';

  @override
  String get syncHealthSubtitle =>
      'Vérifie que tes appareils ont les mêmes données';

  @override
  String get syncHealthTitle => 'Santé de la synchronisation';

  @override
  String syncListCountSummary(String label, int itemCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount éléments',
      one: '1 élément',
      zero: '0 éléments',
    );
    return '$label · $_temp0';
  }

  @override
  String get syncListPayloadKindLabel => 'Contenu';

  @override
  String get syncListUnknownPayload => 'Contenu inconnu';

  @override
  String get syncManageSubscription => 'Gérer l\'abonnement';

  @override
  String get syncManageSubscriptionFailed =>
      'Impossible d\'ouvrir la page de l\'abonnement. Réessaie plus tard.';

  @override
  String get syncNotLoggedInToast => 'La synchronisation n\'est pas connectée';

  @override
  String get syncPairBack => 'Retour';

  @override
  String get syncPairCameraDenied =>
      'Lotti a besoin d’accéder à la caméra pour scanner. Autorise-le dans les réglages système, ou saisis le code manuellement.';

  @override
  String get syncPairCameraRetry => 'Réessayer la caméra';

  @override
  String get syncPairCheckAgain => 'Vérifier à nouveau';

  @override
  String get syncPairCheckCode =>
      'Le nouvel appareil affiche le même code avant de se connecter — compare-les.';

  @override
  String get syncPairCheckCodeLabel => 'Code de contrôle';

  @override
  String get syncPairClipboardEmpty =>
      'Rien à coller. Copie d’abord le code d’appairage sur ton autre appareil.';

  @override
  String get syncPairClipboardUnavailable =>
      'Impossible de lire le presse-papiers. Colle le code directement dans le champ.';

  @override
  String get syncPairConnectButton => 'Les codes correspondent — connecter';

  @override
  String get syncPairDiscardCode => 'Ils ne correspondent pas';

  @override
  String get syncPairedFirstDeviceBody =>
      'C\'est le premier appareil de ton compte. Ajoutes-en un autre quand tu veux — tout ce que tu écris ici l\'attendra.';

  @override
  String get syncPairedFirstDeviceTitle =>
      'La synchronisation est configurée sur cet appareil';

  @override
  String get syncPairedSettingsStep =>
      'Catégories, habitudes, tableaux de bord et configuration IA — envoyés depuis ton autre appareil après la correspondance des émojis.';

  @override
  String get syncPairedSettingsStepFallback =>
      'Si tu l’as fermé, ouvre sur l’autre appareil Paramètres → Paramètres de synchronisation → Maintenance, lance la synchronisation des réglages, puis choisis Historique des messages.';

  @override
  String get syncPairedSettingsStepTitle => 'Recevoir tes réglages';

  @override
  String get syncPairedStepsLeft =>
      'Encore deux étapes avant que cet appareil puisse lire ton journal.';

  @override
  String get syncPairedVerifyFallback =>
      'Pas encore d’émojis ? Vérifie à nouveau — ou ouvre Appareils et lance la vérification depuis là.';

  @override
  String get syncPairedVerifyStep =>
      'Les deux appareils vont afficher sept émojis. Tant qu\'ils ne correspondent pas, cet appareil ne voit que du texte chiffré.';

  @override
  String get syncPairedVerifyStepDone =>
      'Émojis identiques — cet appareil peut lire tes entrées';

  @override
  String get syncPairedVerifyStepTitle => 'Confirmer les émojis';

  @override
  String get syncPairedVerifyWaiting =>
      'En attente de l’apparition des émojis…';

  @override
  String get syncPairEnterManually => 'Coller le code à la place';

  @override
  String get syncPairEnterNewCode => 'Saisir un nouveau code';

  @override
  String get syncPairErrorMalformed =>
      'Cela ne ressemble pas à un code d’appairage. Vérifie que tu l’as copié en entier — sur l’autre appareil, appuie de nouveau sur Copier le code d’appairage.';

  @override
  String get syncPairErrorVersion =>
      'Ce code vient d’une autre version de Lotti. Mets à jour les deux appareils et réessaie.';

  @override
  String get syncPairFirstDeviceHint =>
      'Il n\'y a pas encore d\'autre appareil où le copier — ton premier code vient de l\'outil de provisionnement de ton serveur de synchronisation.';

  @override
  String get syncPairFirstDeviceHintWithAccount =>
      'Il n\'y a pas encore d\'autre appareil où le copier. Ton premier code vient de l\'outil de provisionnement de ton serveur de synchronisation — ou ignore le code et connecte-toi avec un compte Matrix.';

  @override
  String get syncPairFirstDeviceTitle => 'Tu configures ton premier appareil ?';

  @override
  String get syncPairGoToDevices => 'Aller à Appareils';

  @override
  String get syncPairMismatchWarning =>
      'Des codes différents signifient que celui-ci ne vient pas de ton appareil. Ne te connecte pas — récupère un nouveau code sur ton propre appareil.';

  @override
  String get syncPairOnlyOwnCode =>
      'Le code est une clé de ton compte. N\'utilise qu\'un code venant de ton propre appareil — le code de quelqu\'un d\'autre lui envoie tout ce que tu écris.';

  @override
  String get syncPairOpenManual => 'Ouvrir le guide du premier appareil';

  @override
  String get syncPairPasteTitle => 'Colle le code d’appairage';

  @override
  String get syncPairRetryThisCode => 'Réessayer ce code';

  @override
  String get syncPairReviewIntro =>
      'Ton autre appareil affiche un code de contrôle sous son QR. Il doit être exactement celui-ci :';

  @override
  String get syncPairReviewTitle => 'Compare avant de te connecter';

  @override
  String get syncPairSameCodeQuestion => 'Le même code sur les deux écrans ?';

  @override
  String get syncPairScanHint =>
      'Vise le QR affiché sous « Ajouter un appareil » sur ton autre appareil.';

  @override
  String get syncPairScanLink => 'Tu as une caméra ? Scanne plutôt le QR';

  @override
  String get syncPairScannerRejected =>
      'C’est le code que tu as refusé. Scanne celui qu’affiche ton propre appareil, ou colle-le ci-dessous.';

  @override
  String get syncPairScanTitle => 'Scanner le code d\'appairage';

  @override
  String get syncPairShowEmoji => 'Afficher les émojis';

  @override
  String get syncPairSignInWithAccount => 'Se connecter avec un compte Matrix';

  @override
  String get syncPairWhereToFind =>
      'Il se trouve sur ton autre appareil, sous « Ajouter un appareil » — copie-le là-bas, colle-le ici.';

  @override
  String get syncPayloadAgentBundle => 'Lot d\'agent';

  @override
  String get syncPayloadAgentEntity => 'Entité d\'agent';

  @override
  String get syncPayloadAgentLink => 'Lien d\'agent';

  @override
  String get syncPayloadAgentWakeCoordination =>
      'Coordination des réveils d\'agent';

  @override
  String get syncPayloadAiConfig => 'Configuration IA';

  @override
  String get syncPayloadAiConfigDelete => 'Suppression de configuration IA';

  @override
  String get syncPayloadBackfillRequest => 'Demande de rattrapage';

  @override
  String get syncPayloadBackfillResponse => 'Réponse de rattrapage';

  @override
  String get syncPayloadCompanionCustomization => 'Apparence du compagnon';

  @override
  String get syncPayloadConfigFlag => 'Option de configuration';

  @override
  String get syncPayloadConsumptionEvent => 'Consommation IA';

  @override
  String get syncPayloadDailyOsUserName => 'Nom Daily OS';

  @override
  String get syncPayloadDeepBackfillInventory =>
      'Inventaire de rattrapage complet';

  @override
  String get syncPayloadDeepBackfillRequest => 'Demande de rattrapage complet';

  @override
  String get syncPayloadEmbeddingVectors => 'Vecteurs d’embeddings';

  @override
  String get syncPayloadEntityDefinition => 'Définition d\'entité';

  @override
  String get syncPayloadEntryLink => 'Lien d\'entrée';

  @override
  String get syncPayloadGitHubAccount => 'Compte GitHub';

  @override
  String get syncPayloadJournalEntity => 'Entrée de journal';

  @override
  String get syncPayloadMediaRequest => 'Demande de média';

  @override
  String get syncPayloadNotification => 'Notification';

  @override
  String get syncPayloadNotificationStateUpdate =>
      'Mise à jour d\'état de notification';

  @override
  String get syncPayloadOutboxBundle => 'Lot d\'envoi';

  @override
  String get syncPayloadSavedTaskFilter => 'Filtre de tâches enregistré';

  @override
  String get syncPayloadSavedTaskFilterDelete =>
      'Suppression du filtre de tâches enregistré';

  @override
  String get syncPayloadSyncNodeProfile => 'Profil du nœud de synchronisation';

  @override
  String get syncPayloadThemingSelection => 'Sélection de thème';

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
    return 'Entrée : $count';
  }

  @override
  String syncQueueOutgoingSemanticLabel(int count) {
    return 'Sortie : $count';
  }

  @override
  String syncReauthExplanation(String deviceName) {
    return 'Le serveur de synchronisation n’a pas accepté le mot de passe enregistré. Saisis le mot de passe actuel de ton compte de synchronisation pour retirer $deviceName.';
  }

  @override
  String get syncReauthInvalidPassword =>
      'Ce mot de passe n’a pas fonctionné. Vérifie-le et réessaie.';

  @override
  String get syncReauthPasswordLabel =>
      'Mot de passe du compte de synchronisation';

  @override
  String get syncReauthTitle => 'Confirme que c’est toi';

  @override
  String get syncSetupCta => 'Configurer la synchronisation';

  @override
  String get syncSetupEmptyFootnote =>
      'Fonctionne sur ton propre serveur de synchronisation · rien ne quitte tes appareils sans chiffrement';

  @override
  String get syncSetupEmptyFootnoteHosted =>
      'Ton propre serveur de synchronisation ou Lotti Sync · rien ne quitte tes appareils sans chiffrement';

  @override
  String get syncSetupEmptyHint =>
      'Ton journal sur chacun de tes appareils. Chiffré de bout en bout, uniquement entre tes appareils — sans compte cloud.';

  @override
  String get syncSetupEmptyTitle => 'Synchronise tes appareils';

  @override
  String get syncSetupUseAccountLink =>
      'Se connecter avec un compte Matrix à la place';

  @override
  String get syncStepAiSettings => 'Paramètres IA';

  @override
  String get syncStepCategories => 'Catégories';

  @override
  String get syncStepDashboards => 'Tableaux de bord';

  @override
  String get syncStepHabits => 'Habitudes';

  @override
  String get syncStepLabels => 'Étiquettes';

  @override
  String get syncStepMeasurables => 'Mesurables';

  @override
  String get syncStepPreferences => 'Thème, salutation et options';

  @override
  String get syncStepSavedTaskFilters => 'Filtres de tâches enregistrés';

  @override
  String get syncStepSpeechDictionary => 'Dictionnaire vocal';

  @override
  String get syncSubscribeAnnual => 'S\'abonner à l\'année';

  @override
  String get syncSubscribeAwaiting =>
      'Termine le paiement dans ton navigateur. Cet écran continuera tout seul dès sa réception.';

  @override
  String get syncSubscribeClaiming =>
      'Paiement reçu. Configuration de ton compte de synchronisation…';

  @override
  String get syncSubscribeEntry => 'Obtenir Lotti Sync';

  @override
  String get syncSubscribeErrorAlreadySetUp =>
      'Le compte de cet abonnement est déjà configuré. Ajoute cet appareil depuis l\'un de tes appareils qui synchronise déjà.';

  @override
  String get syncSubscribeErrorBrowser =>
      'Aucun navigateur n\'a pu être ouvert pour le paiement.';

  @override
  String get syncSubscribeErrorInvalidBundle =>
      'Cette appli a refusé le compte fourni par ton abonnement. Mets Lotti à jour et réessaie.';

  @override
  String get syncSubscribeErrorOffline =>
      'Impossible de joindre Lotti Sync. Vérifie ta connexion et réessaie.';

  @override
  String get syncSubscribeErrorService =>
      'Lotti Sync n\'a pas pu terminer pour le moment. Réessaie dans quelques minutes.';

  @override
  String get syncSubscribeExpired =>
      'Ce paiement a expiré avant d\'être réglé. Choisis une formule pour recommencer.';

  @override
  String get syncSubscribeFootnote =>
      'Paiement par carte ou PayPal via Paddle, notre prestataire de paiement. Résiliable à tout moment.';

  @override
  String get syncSubscribeIntro =>
      'Lotti héberge la synchronisation entre tes appareils. Tout reste chiffré de bout en bout : seuls tes propres appareils peuvent lire tes entrées, pas même Lotti.';

  @override
  String get syncSubscribeMonthly => 'S\'abonner au mois';

  @override
  String get syncSubscribeOpening => 'Ouverture du paiement sécurisé…';

  @override
  String get syncSubscribeReopen => 'Rouvrir le paiement';

  @override
  String get syncSubscribeTitle => 'Lotti Sync';

  @override
  String get syncVerifiedCelebrationBody =>
      'À partir de maintenant, tout ce que tu écris se synchronise — chiffré de bout en bout, de machine à machine.';

  @override
  String get syncVerifiedCelebrationTitle => 'Tes appareils se font confiance';

  @override
  String get syncVerifyModalTitle => 'Confirme ton appareil';

  @override
  String get syncVerifyPromptLine1 => 'Les deux écrans affichent sept émojis.';

  @override
  String get syncVerifyPromptQuestion => 'Mêmes émojis, même ordre ?';

  @override
  String get syncVerifyStaleConfirm => 'Vérifier quand même';

  @override
  String syncVerifyStaleMessage(String deviceName) {
    return '$deviceName ne s’est pas manifesté depuis un moment. La vérification ne marche que s’il est allumé, en ligne et sur Lotti — sinon la comparaison d’émojis attend une réponse qui ne viendra jamais.';
  }

  @override
  String get syncVerifyStaleTitle => 'Cet appareil est peut-être hors ligne';

  @override
  String get syncVerifyTheyDiffer => 'Ils diffèrent — annuler';

  @override
  String get syncVerifyTheyMatch => 'Ils correspondent';

  @override
  String get syncWizardStepCheck => 'Vérifier';

  @override
  String get syncWizardStepConnect => 'Connecter';

  @override
  String get syncWizardStepGetCode => 'Obtenir le code';

  @override
  String syncWizardStepStatus(int step, String label) {
    return 'Étape $step sur 3 : $label';
  }

  @override
  String systemHealthAnalyzedWindow(String start, String end) {
    return 'Analysé $start → $end';
  }

  @override
  String get systemHealthChooseModelTitle => 'Choisir un modèle';

  @override
  String get systemHealthCopiedToast =>
      'Rapport copié. Les données personnelles reconnues ont été masquées.';

  @override
  String get systemHealthCopyButton => 'Copier le rapport';

  @override
  String get systemHealthCustomFromLabel => 'Du';

  @override
  String get systemHealthCustomToLabel => 'Au';

  @override
  String get systemHealthDescription =>
      'Parcourt les fichiers journaux de cet appareil à la recherche d\'erreurs, d\'avertissements et de requêtes lentes, masque les motifs connus de données personnelles et rédige un court rapport que tu peux coller dans un assistant de codage.';

  @override
  String get systemHealthDomainsDescription =>
      'Les domaines activés ici sont ceux analysés, le même réglage qui décide de ce qui est journalisé. Les requêtes lentes sont incluses quand leur journalisation est active.';

  @override
  String get systemHealthDomainsTitle => 'Domaines de journalisation';

  @override
  String get systemHealthFailedTitle => 'Échec de l\'analyse';

  @override
  String systemHealthGeneratedAt(String time) {
    return 'Généré $time';
  }

  @override
  String get systemHealthHideDigest => 'Masquer le résumé';

  @override
  String get systemHealthModelDescription =>
      'Rédige les constats à partir du résumé anonymisé. Propose le modèle de réflexion de ton profil par défaut.';

  @override
  String get systemHealthModelNone => 'Résumé seul, sans modèle';

  @override
  String get systemHealthModelNoneDescription =>
      'Définis un profil d\'inférence par défaut ou ajoute un modèle texte agentique pour obtenir des constats.';

  @override
  String get systemHealthModelTitle => 'Modèle';

  @override
  String get systemHealthPresetCustom => 'Personnalisée';

  @override
  String get systemHealthPresetLast14Days => '14 jours';

  @override
  String get systemHealthPresetLast24Hours => '24 h';

  @override
  String get systemHealthPresetLast7Days => '7 jours';

  @override
  String get systemHealthPreviousReportsDescription =>
      'Chaque rapport est conservé sur cet appareil. Touche-en un pour l\'afficher à nouveau.';

  @override
  String get systemHealthPreviousReportsTitle => 'Rapports précédents';

  @override
  String get systemHealthRangeTitle => 'Période';

  @override
  String get systemHealthReportTitle => 'Rapport';

  @override
  String get systemHealthRunButton => 'Lancer l\'analyse';

  @override
  String systemHealthSavedTo(String path) {
    return 'Enregistré dans $path';
  }

  @override
  String get systemHealthShowDigest => 'Afficher le résumé';

  @override
  String get taskActionBarAudioRecordingActive =>
      'Enregistrement audio en cours';

  @override
  String get taskActionBarMoreActions => 'Plus d\'actions';

  @override
  String get taskActionBarOpenRunningTimer => 'Ouvrir le minuteur en cours';

  @override
  String get taskActionBarStopTracking => 'Arrêter le suivi';

  @override
  String get taskActionBarTrackTime => 'Suivre le temps';

  @override
  String get taskAgentAssignHint =>
      'Rédige des étapes et des résumés avec l\'IA intégrée.';

  @override
  String get taskAgentAttributionUnavailable => 'Attribution indisponible';

  @override
  String get taskAgentAutomaticUpdatesLabel => 'Mises à jour automatiques';

  @override
  String get taskAgentAutomaticUpdatesNeedsSetup =>
      'Choisis une configuration IA avant d’activer les mises à jour automatiques.';

  @override
  String get taskAgentCancelTimerTooltip =>
      'Annuler la mise à jour automatique en attente';

  @override
  String get taskAgentChangeSetupTooltip => 'Changer la configuration IA';

  @override
  String get taskAgentChooseModel => 'Choisir un modèle de réflexion';

  @override
  String get taskAgentChooseProfile => 'Choisis un profil d’inférence';

  @override
  String taskAgentCountdownTooltip(String countdown) {
    return 'Prochaine exécution auto dans $countdown';
  }

  @override
  String get taskAgentCreateChipLabel => 'Assigner un agent';

  @override
  String taskAgentCreateError(String error) {
    return 'Échec de la création de l\'agent : $error';
  }

  @override
  String get taskAgentCurrentSetupHeader => 'Configuration actuelle';

  @override
  String get taskAgentCurrentSetupLabel => 'Configuration actuelle';

  @override
  String get taskAgentDirectModelOverride => 'Remplacement direct du modèle';

  @override
  String get taskAgentDisableConfirmAction => 'Désactiver';

  @override
  String get taskAgentDisableConfirmBody =>
      'Le rapport actuel reste visible, mais l’agent ne peut plus s’exécuter tant que tu n’as pas choisi de configuration.';

  @override
  String get taskAgentDisableConfirmTitle => 'Désactiver l’IA pour cet agent ?';

  @override
  String get taskAgentInferenceProfileLabel => 'Profil d’inférence';

  @override
  String get taskAgentModelPickerTitle => 'Choisir un modèle de réflexion';

  @override
  String taskAgentNextUpdateIn(String countdown) {
    return 'Prochaine mise à jour dans $countdown';
  }

  @override
  String taskAgentNextUpdateInShort(String countdown) {
    return 'dans $countdown';
  }

  @override
  String get taskAgentNoAiSetup => 'Aucune configuration IA';

  @override
  String get taskAgentNoAiSetupDescription =>
      'Met l’inférence en pause jusqu’à ce que tu choisisses un profil ou un modèle.';

  @override
  String get taskAgentNoModelsAvailable =>
      'Aucun modèle de réflexion compatible disponible';

  @override
  String get taskAgentNoProfilesAvailable =>
      'Aucun profil disponible sur cet appareil';

  @override
  String get taskAgentNoProfileSelected => 'Aucune configuration IA';

  @override
  String get taskAgentNoProfileSelectedDescription =>
      'Choisis une configuration enregistrée ou un modèle avant de lancer l’agent.';

  @override
  String taskAgentProfileChangedToast(String profile) {
    return '$profile sera utilisé pour toutes les futures mises à jour de l’agent jusqu’à ce que tu le changes.';
  }

  @override
  String get taskAgentProfileDefaultBadge => 'Réglage du profil';

  @override
  String get taskAgentReportOutdatedTitle => 'Ce résumé n’est plus à jour';

  @override
  String get taskAgentReportUpToDate => 'Le résumé est à jour';

  @override
  String get taskAgentRouteVia => 'via';

  @override
  String get taskAgentRunNowTooltip => 'Exécuter maintenant';

  @override
  String get taskAgentSavingSetup =>
      'Enregistrement de la configuration de l’agent';

  @override
  String taskAgentSetupAndReportSemantics(String identity) {
    return 'Ce rapport et la configuration actuelle utilisent $identity. Active pour la modifier.';
  }

  @override
  String get taskAgentSetupBroken =>
      'La configuration IA sélectionnée est indisponible';

  @override
  String taskAgentSetupChangedToast(String model) {
    return '$model sera utilisé pour chaque future mise à jour jusqu’à ce que tu le changes.';
  }

  @override
  String get taskAgentSetupChoiceHelp =>
      'Choisis un profil pour les valeurs par défaut ou remplace uniquement le modèle de raisonnement.';

  @override
  String get taskAgentSetupOriginCategory =>
      'Copiée depuis le réglage de la catégorie à la création de cet agent';

  @override
  String get taskAgentSetupOriginDisabled => 'Désactivée';

  @override
  String get taskAgentSetupOriginLegacy => 'Ancienne configuration';

  @override
  String get taskAgentSetupOriginTemplate => 'Copiée depuis le modèle';

  @override
  String get taskAgentSetupOriginUser =>
      'Tu as choisi cette configuration pour cet agent';

  @override
  String get taskAgentSetupPersistenceDescription =>
      'Les changements s’appliquent à toutes les futures mises à jour jusqu’à ce que tu les modifies.';

  @override
  String taskAgentSetupSemantics(String identity) {
    return 'Configuration actuelle : $identity. Active pour la modifier.';
  }

  @override
  String get taskAgentSetupTitle => 'Configuration de l’agent';

  @override
  String get taskAgentSkipScheduledUpdate => 'Ignorer une fois';

  @override
  String get taskAgentStatusOutOfDate => 'Obsolète';

  @override
  String get taskAgentStatusUpToDate => 'À jour';

  @override
  String get taskAgentThinkingModelLabel => 'Modèle de raisonnement';

  @override
  String get taskAgentThisReportHeader => 'Ce rapport';

  @override
  String get taskAgentTurnOffSetup => 'Désactiver l’IA pour cet agent';

  @override
  String get taskAgentUpdateNow => 'Mettre à jour';

  @override
  String get taskAgentUpdatesOnChange => 'Se met à jour lors des changements';

  @override
  String get taskAgentUseCategoryDefault => 'Copier le réglage de la catégorie';

  @override
  String get taskAgentUseCategoryDefaultDescription =>
      'Copie la configuration actuelle de la catégorie. Ses changements ultérieurs n’affecteront pas cet agent.';

  @override
  String get taskAgentUseProfileDefault => 'Utiliser le réglage du profil';

  @override
  String taskBlockedByChipLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bloquée par $count tâches',
      one: 'Bloquée par 1 tâche',
    );
    return '$_temp0';
  }

  @override
  String taskBlockedByChipTooltip(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Touche pour voir $count bloqueurs',
      one: 'Bloquée par $title',
    );
    return '$_temp0';
  }

  @override
  String get taskBlockedByUnresolvedLabel =>
      'Le blocage n\'est pas encore synchronisé';

  @override
  String get taskBlockedInCycleChipLabel => 'Bloquée dans un cycle';

  @override
  String get taskBlockedInCycleTooltip =>
      'Cette tâche fait partie d\'un cycle de blocage : à travers ses tâches bloquantes, elle finit par dépendre d\'elle-même. Termine une tâche du cycle ou supprime l\'un de ses liens pour le rompre.';

  @override
  String taskBlockedReason(String title) {
    return 'Bloquée par : $title';
  }

  @override
  String get taskBlockerPickerTitle => 'Qu’est-ce qui bloque ?';

  @override
  String get taskCategoryAllLabel => 'tout';

  @override
  String get taskCategoryLabel => 'Catégorie :';

  @override
  String get taskCategoryUnassignedLabel => 'non attribué';

  @override
  String get taskDetailLoadFailed => 'Impossible de charger cette tâche';

  @override
  String get taskDetailNotFound => 'Cette tâche n\'existe plus';

  @override
  String get taskDetailRetry => 'Réessayer';

  @override
  String get taskDocumentsAddAction => 'Rédiger un document';

  @override
  String get taskDocumentsAddActionHint =>
      'Dis dans la discussion ce qu’il te faut, ou écris-le toi-même.';

  @override
  String get taskDocumentsClose => 'Fermer le document';

  @override
  String get taskDocumentsCopied => 'Markdown copié';

  @override
  String get taskDocumentsCopy => 'Copier en Markdown';

  @override
  String get taskDocumentsCopyText => 'Copier le texte';

  @override
  String get taskDocumentsCurrent => 'Actuelle';

  @override
  String get taskDocumentsDeleteMessage =>
      'Le document et toutes ses versions sont retirés de cette tâche, sur tous les appareils.';

  @override
  String get taskDocumentsDeleteTitle => 'Supprimer ce document ?';

  @override
  String get taskDocumentsEdit => 'Modifier le document';

  @override
  String get taskDocumentsEditAction => 'Modifier';

  @override
  String get taskDocumentsEmpty =>
      'Notes, spécifications, lettres : écris-les toi-même ou fais-les écrire.';

  @override
  String get taskDocumentsGone => 'Ce document a été supprimé.';

  @override
  String get taskDocumentsHistory => 'Versions';

  @override
  String get taskDocumentsModelUnknown => 'un modèle qui n’a pas été noté';

  @override
  String get taskDocumentsMore => 'Plus';

  @override
  String get taskDocumentsNew => 'Nouveau document';

  @override
  String get taskDocumentsNoText => 'Pas encore de texte';

  @override
  String get taskDocumentsRestored => 'Version restaurée';

  @override
  String get taskDocumentsRestoredByYou => 'Restauré par toi';

  @override
  String get taskDocumentsRestoreStale =>
      'Une version plus récente est arrivée entre-temps. Regarde-la, puis restaure à nouveau.';

  @override
  String get taskDocumentsStale =>
      'Ce document a changé pendant que tu le modifiais. Enregistre à nouveau pour garder ton texte ; l’autre version reste dans Versions.';

  @override
  String get taskDocumentsTextHint => 'Commence à écrire';

  @override
  String get taskDocumentsTextLabel => 'Texte';

  @override
  String get taskDocumentsTextUnavailable =>
      'Le texte n’est pas encore disponible sur cet appareil';

  @override
  String get taskDocumentsTitle => 'Documents';

  @override
  String get taskDocumentsTitleLabel => 'Titre';

  @override
  String get taskDocumentsUntitled => 'Sans titre';

  @override
  String taskDocumentsVersion(int number) {
    return 'v$number';
  }

  @override
  String get taskDocumentsWrittenByAgent => 'Écrit par l\'agent';

  @override
  String taskDocumentsWrittenByModel(String model) {
    return 'Écrit par $model';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModel(
    String model,
    String changer,
  ) {
    return 'Écrit par $model, modifié par $changer';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModelAndYou(
    String model,
    String changer,
  ) {
    return 'Écrit par $model, modifié par $changer et toi';
  }

  @override
  String taskDocumentsWrittenByModelEditedByYou(String model) {
    return 'Écrit par $model, modifié par toi';
  }

  @override
  String get taskDocumentsWrittenByYou => 'Écrit par toi';

  @override
  String taskDocumentsWrittenByYouChangedByModel(String model) {
    return 'Écrit par toi, modifié par $model';
  }

  @override
  String get taskDueDateLabel => 'Date d\'échéance';

  @override
  String taskDueDateWithDate(String date) {
    return 'Échéance : $date';
  }

  @override
  String taskDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return 'Échéance dans $_temp0';
  }

  @override
  String get taskDueToday => 'Échéance aujourd\'hui';

  @override
  String get taskDueTomorrow => 'Échéance demain';

  @override
  String get taskDueYesterday => 'Échéance hier';

  @override
  String get taskEditTitleLabel => 'Modifier le titre de la tâche';

  @override
  String get taskEstimateLabel => 'Temps estimé :';

  @override
  String get taskEstimateModalTitle => 'Temps estimé';

  @override
  String taskEstimateProgressLabel(String tracked, String estimate) {
    return '$tracked sur $estimate';
  }

  @override
  String get taskEstimateQuickPickHint => 'Tape pour enregistrer et fermer';

  @override
  String taskEstimateQuickPickSemanticsLabel(String duration) {
    return 'Définir l\'estimation à $duration';
  }

  @override
  String taskEstimateTooltip(String tracked, String estimate) {
    return 'Temps suivi : $tracked sur $estimate estimé';
  }

  @override
  String get taskFirstRunAddChecklist => 'Ajouter une liste de contrôle';

  @override
  String get taskFirstRunAddChecklistHint =>
      'Ajoute une liste d\'étapes à cocher.';

  @override
  String get taskFirstRunAssignAgent => 'Assigner un agent';

  @override
  String get taskFirstRunRecordAudio => 'Enregistrer une note vocale';

  @override
  String get taskFirstRunRecordAudioHint =>
      'Ouvre l\'enregistreur sans lancer l\'enregistrement.';

  @override
  String get taskFirstRunWriteNote => 'Écrire une note';

  @override
  String get taskFirstRunWriteNoteHint =>
      'Ajoute une note liée pour les détails et les idées.';

  @override
  String get taskGoalsPickerTitle => 'Objectifs que sert cette tâche';

  @override
  String get taskGoalsSaveFailed =>
      'Impossible de mettre à jour les objectifs de cette tâche.';

  @override
  String get taskHistoryTitle => 'Historique';

  @override
  String taskLabelsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étiquettes',
      one: '1 étiquette',
    );
    return '$_temp0';
  }

  @override
  String taskLabelsMoreCount(int count) {
    return '+$count';
  }

  @override
  String get taskLabelsShowFewer => 'Afficher moins';

  @override
  String get taskLanguageArabic => 'Arabe';

  @override
  String get taskLanguageBengali => 'Bengali';

  @override
  String get taskLanguageBulgarian => 'Bulgare';

  @override
  String get taskLanguageCatalan => 'Catalan';

  @override
  String get taskLanguageChinese => 'Chinois';

  @override
  String get taskLanguageCroatian => 'Croate';

  @override
  String get taskLanguageCzech => 'Tchèque';

  @override
  String get taskLanguageDanish => 'Danois';

  @override
  String get taskLanguageDutch => 'Néerlandais';

  @override
  String get taskLanguageEnglish => 'Anglais';

  @override
  String get taskLanguageEstonian => 'Estonien';

  @override
  String get taskLanguageFinnish => 'Finnois';

  @override
  String get taskLanguageFrench => 'Français';

  @override
  String get taskLanguageGerman => 'Allemand';

  @override
  String get taskLanguageGreek => 'Grec';

  @override
  String get taskLanguageHebrew => 'Hébreu';

  @override
  String get taskLanguageHindi => 'Hindi';

  @override
  String get taskLanguageHungarian => 'Hongrois';

  @override
  String get taskLanguageIgbo => 'Igbo';

  @override
  String get taskLanguageIndonesian => 'Indonésien';

  @override
  String get taskLanguageItalian => 'Italien';

  @override
  String get taskLanguageJapanese => 'Japonais';

  @override
  String get taskLanguageKorean => 'Coréen';

  @override
  String get taskLanguageLabel => 'Langue';

  @override
  String get taskLanguageLatvian => 'Letton';

  @override
  String get taskLanguageLithuanian => 'Lituanien';

  @override
  String get taskLanguageNigerianPidgin => 'Pidgin nigérian';

  @override
  String get taskLanguageNorwegian => 'Norvégien';

  @override
  String get taskLanguagePolish => 'Polonais';

  @override
  String get taskLanguagePortuguese => 'Portugais';

  @override
  String get taskLanguageRomanian => 'Roumain';

  @override
  String get taskLanguageRussian => 'Russe';

  @override
  String get taskLanguageSelectedLabel => 'Langue actuelle';

  @override
  String get taskLanguageSerbian => 'Serbe';

  @override
  String get taskLanguageSetAction => 'Définir la langue';

  @override
  String get taskLanguageSlovak => 'Slovaque';

  @override
  String get taskLanguageSlovenian => 'Slovène';

  @override
  String get taskLanguageSpanish => 'Espagnol';

  @override
  String get taskLanguageSwahili => 'Swahili';

  @override
  String get taskLanguageSwedish => 'Suédois';

  @override
  String get taskLanguageThai => 'Thaï';

  @override
  String get taskLanguageTurkish => 'Turc';

  @override
  String get taskLanguageTwi => 'Twi';

  @override
  String get taskLanguageUkrainian => 'Ukrainien';

  @override
  String get taskLanguageVietnamese => 'Vietnamien';

  @override
  String get taskLanguageYoruba => 'Yoruba';

  @override
  String get taskMetaAiSpendLabel => 'Dépenses IA';

  @override
  String get taskMetaDetailsButton => 'Afficher les détails';

  @override
  String get taskMetaDueDateLabel => 'Date d\'échéance';

  @override
  String get taskMetaEstimateLabel => 'Estimation';

  @override
  String get taskMetaGoalsLabel => 'Objectifs';

  @override
  String get taskMetaLabelsLabel => 'Étiquettes';

  @override
  String get taskMetaPeopleLabel => 'Personnes';

  @override
  String get taskMetaPriorityLabel => 'Priorité';

  @override
  String get taskMetaSheetTitle => 'Détails de la tâche';

  @override
  String get taskMetaValueNotSet => 'Non défini';

  @override
  String get taskNoDueDateLabel => 'Pas de date d\'échéance';

  @override
  String get taskNoEstimateLabel => 'Sans estimation';

  @override
  String taskOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return 'En retard de $_temp0';
  }

  @override
  String taskPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String get taskPeoplePickerTitle => 'Personnes de cette tâche';

  @override
  String get taskPeopleSaveFailed =>
      'Impossible de mettre à jour les personnes de cette tâche.';

  @override
  String get taskPreviewNoSummary => 'Pas encore de résumé.';

  @override
  String get taskPreviewOpenTask => 'Ouvrir la tâche';

  @override
  String get taskPriorityHigh => 'Haute';

  @override
  String get taskPriorityLow => 'Basse';

  @override
  String get taskPriorityMedium => 'Moyenne';

  @override
  String taskPriorityTooltip(String priority) {
    return 'Priorité : $priority';
  }

  @override
  String get taskPriorityUrgent => 'Urgente';

  @override
  String get tasksAddLabelButton => 'Ajouter une étiquette';

  @override
  String get tasksAgentFilterAll => 'Tous';

  @override
  String get tasksAgentFilterHasAgent => 'A un agent';

  @override
  String get tasksAgentFilterNoAgent => 'Sans agent';

  @override
  String get tasksAgentFilterTitle => 'Agent';

  @override
  String tasksCompactFilterCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filtres',
      one: '$count filtre',
    );
    return '$_temp0';
  }

  @override
  String get tasksDueViewDueToday => 'Échéance aujourd’hui';

  @override
  String get tasksDueViewOverdue => 'En retard';

  @override
  String get tasksDueViewsSemantics => 'Vues par échéance';

  @override
  String get tasksEmptyClearFilters => 'Effacer les filtres';

  @override
  String get tasksEmptyClearSearch => 'Effacer la recherche';

  @override
  String get tasksEmptyFilterMiss => 'Aucune tâche ne correspond à ces filtres';

  @override
  String get tasksEmptyNoOpenTasks => 'Aucune tâche ouverte';

  @override
  String tasksEmptySearchMiss(String query) {
    return 'Rien ne correspond à « $query »';
  }

  @override
  String get taskSetCategoryLabel => 'Définir la catégorie';

  @override
  String get taskSetDueDateLabel => 'Définir l\'échéance';

  @override
  String get taskSetEstimateLabel => 'Ajouter une estimation';

  @override
  String get tasksFilterApplyTitle => 'Appliquer le filtre';

  @override
  String get tasksFilterClearAll => 'Tout effacer';

  @override
  String get tasksFilterIgnoredBySearch =>
      'La recherche ne tient pas compte de ce filtre';

  @override
  String get tasksFilterTitle => 'Filtrer les tâches';

  @override
  String get taskShowcaseAudio => 'Audio';

  @override
  String taskShowcaseCompletedCount(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed / $total terminés',
      one: '1 / $total terminé',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseDueDate(String date) {
    return 'Échéance : $date';
  }

  @override
  String get taskShowcaseJumpToSection => 'Aller à la section';

  @override
  String get taskShowcaseLinked => 'Lié';

  @override
  String get taskShowcaseNoResults =>
      'Aucune tâche ne correspond à ta recherche.';

  @override
  String get taskShowcaseReadMore => 'Lire la suite';

  @override
  String taskShowcaseRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '1 enregistrement',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches',
      one: '1 tâche',
    );
    return '$_temp0';
  }

  @override
  String get taskShowcaseTaskDescription => 'Description de la tâche';

  @override
  String get taskShowcaseTimeTracker => 'Suivi du temps';

  @override
  String get taskShowcaseTodo => 'À faire';

  @override
  String get taskShowcaseTodos => 'À faire';

  @override
  String get tasksLabelFilterAll => 'Toutes';

  @override
  String get tasksLabelFilterTitle => 'Étiquette';

  @override
  String get tasksLabelFilterUnlabeled => 'Sans étiquette';

  @override
  String get tasksLabelsDialogClose => 'Fermer';

  @override
  String get tasksLabelsSheetApply => 'Appliquer';

  @override
  String get tasksLabelsSheetSearchHint => 'Rechercher des étiquettes…';

  @override
  String get tasksLabelsUpdateFailed =>
      'Échec de la mise à jour des étiquettes';

  @override
  String get tasksListCompactModeTooltip => 'Liste compacte';

  @override
  String get tasksListExpandedModeTooltip => 'Liste détaillée';

  @override
  String get tasksListLoadFailed => 'Impossible de charger tes tâches';

  @override
  String get tasksListRetry => 'Réessayer';

  @override
  String get tasksPriorityFilterAll => 'Toutes';

  @override
  String get tasksPriorityFilterTitle => 'Priorité';

  @override
  String get tasksPriorityP0Description => 'Urgente (Dès que possible)';

  @override
  String get tasksPriorityP1Description => 'Haute (Bientôt)';

  @override
  String get tasksPriorityP2Description => 'Moyenne (Par défaut)';

  @override
  String get tasksPriorityP3Description => 'Basse (Quand possible)';

  @override
  String get tasksPriorityPickerTitle => 'Sélectionner la priorité';

  @override
  String get tasksQuickFilterUnassignedLabel => 'Non attribué';

  @override
  String get tasksSavedFilterDeleteConfirmTooltip =>
      'Appuie à nouveau pour supprimer';

  @override
  String get tasksSavedFilterDeleteTooltip => 'Supprimer le filtre enregistré';

  @override
  String get tasksSavedFilterDragHandleSemantics =>
      'Fais glisser pour réorganiser';

  @override
  String get tasksSavedFilterDueTodayMarker =>
      'Contient des tâches à échéance aujourd’hui';

  @override
  String get tasksSavedFilterOverdueMarker => 'Contient des tâches en retard';

  @override
  String get tasksSavedFilterRenameSemantics => 'Renommer le filtre enregistré';

  @override
  String get tasksSavedFiltersAllShort => 'Toutes';

  @override
  String get tasksSavedFiltersAllTasks => 'Toutes les tâches';

  @override
  String get tasksSavedFiltersCustom => 'Personnalisé';

  @override
  String get tasksSavedFiltersDeleteConfirmAction => 'Supprimer';

  @override
  String tasksSavedFiltersDeleteConfirmMessage(String name) {
    return 'Supprimer le filtre enregistré « $name » ? Cette action est irréversible.';
  }

  @override
  String tasksSavedFiltersDeleteConfirmNamed(String name) {
    return 'Confirmer la suppression de $name';
  }

  @override
  String tasksSavedFiltersDeleteNamed(String name) {
    return 'Supprimer $name';
  }

  @override
  String get tasksSavedFiltersDone => 'Terminé';

  @override
  String get tasksSavedFiltersEdit => 'Modifier';

  @override
  String get tasksSavedFiltersFilterNameLabel => 'Nom du filtre';

  @override
  String get tasksSavedFiltersGroupSemantics => 'Filtres de tâches';

  @override
  String get tasksSavedFiltersManageTooltip => 'Gérer les filtres de tâches';

  @override
  String tasksSavedFiltersPinNamed(String name) {
    return 'Épingler $name';
  }

  @override
  String get tasksSavedFiltersPinnedOnly => 'Épinglés seulement';

  @override
  String get tasksSavedFiltersPinnedOnlyEmpty =>
      'Aucun filtre épinglé pour l’instant. Désactive « Épinglés seulement » et épingle les filtres que tu veux garder sous la main.';

  @override
  String get tasksSavedFiltersRailButton => 'Vues';

  @override
  String tasksSavedFiltersRenameNamed(String name) {
    return 'Renommer $name';
  }

  @override
  String get tasksSavedFiltersReorderHelper =>
      'Fais glisser les filtres pour les ordonner. Les cinq premiers apparaissent dans la barre latérale.';

  @override
  String get tasksSavedFiltersReorderHelperPinned =>
      'Fais glisser les filtres pour les ordonner. Les filtres épinglés apparaissent dans la barre latérale.';

  @override
  String get tasksSavedFiltersSaveAsNewButtonLabel =>
      'Enregistrer comme nouveau…';

  @override
  String get tasksSavedFiltersSaveAsNewDescription =>
      'Garde le filtre existant inchangé et crée-en un autre.';

  @override
  String get tasksSavedFiltersSaveAsNewTitle =>
      'Enregistrer comme nouveau filtre';

  @override
  String get tasksSavedFiltersSaveButtonLabel => 'Enregistrer le filtre…';

  @override
  String get tasksSavedFiltersSaveChoiceIntro =>
      'Choisis entre mettre à jour le filtre enregistré et en créer un autre.';

  @override
  String get tasksSavedFiltersSaveChoiceTitle => 'Enregistrer le filtre';

  @override
  String get tasksSavedFiltersSaveError =>
      'Impossible d’enregistrer ce filtre. Réessaie.';

  @override
  String get tasksSavedFiltersSavePageHelper =>
      'Donne un nom court à ce filtre. Tu pourras le réordonner plus tard dans les filtres de tâches.';

  @override
  String get tasksSavedFiltersSavePopupCancel => 'Annuler';

  @override
  String get tasksSavedFiltersSavePopupHint => 'ex. : Bloquées ou en pause';

  @override
  String get tasksSavedFiltersSavePopupSave => 'Enregistrer';

  @override
  String get tasksSavedFiltersSavePopupTitle => 'Nomme ce filtre';

  @override
  String get tasksSavedFiltersSheetTitle => 'Filtres de tâches';

  @override
  String get tasksSavedFiltersShowLess => 'Afficher moins';

  @override
  String tasksSavedFiltersShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filtres enregistrés de plus',
      one: '1 filtre enregistré de plus',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches',
      one: '1 tâche',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersUnpinNamed(String name) {
    return 'Désépingler $name';
  }

  @override
  String get tasksSavedFiltersUpdateButtonLabel => 'Mettre à jour le filtre';

  @override
  String get tasksSavedFiltersUpdateExistingDescription =>
      'Remplace ses critères enregistrés par la configuration actuelle du filtre.';

  @override
  String get tasksSavedFiltersUpdateExistingTitle =>
      'Mettre à jour le filtre existant';

  @override
  String get tasksSavedFilterToastDeleted => 'Filtre supprimé';

  @override
  String tasksSavedFilterToastSaved(String name) {
    return '« $name » enregistré';
  }

  @override
  String tasksSavedFilterToastUpdated(String name) {
    return '« $name » mis à jour';
  }

  @override
  String get tasksSearchNoLinkedTasks =>
      'Aucune tâche liée à cette pull request.';

  @override
  String get tasksSearchResultsSection => 'Résultats';

  @override
  String get tasksShowCreationDate =>
      'Afficher la date de création sur les cartes';

  @override
  String get tasksShowDueDate => 'Afficher la date d\'échéance sur les cartes';

  @override
  String get tasksSortByCreationDate => 'Création';

  @override
  String get tasksSortByDueDate => 'Échéance';

  @override
  String get tasksSortByLabel => 'Trier par';

  @override
  String get tasksSortByPriority => 'Priorité';

  @override
  String get taskStatusAll => 'Tout';

  @override
  String get taskStatusBlocked => 'Bloquée';

  @override
  String get taskStatusDone => 'Terminée';

  @override
  String get taskStatusGroomed => 'Affinée';

  @override
  String get taskStatusInProgress => 'En cours';

  @override
  String get taskStatusLabel => 'État de la tâche :';

  @override
  String get taskStatusOnHold => 'En attente';

  @override
  String get taskStatusOpen => 'Ouverte';

  @override
  String get taskStatusRejected => 'Rejetée';

  @override
  String get taskTitleEmpty => 'Sans titre';

  @override
  String get taskTitlePrompt => 'Nomme cette tâche';

  @override
  String get taskUntitled => '(sans titre)';

  @override
  String get thinkingDisclosureCopied => 'Raisonnement copié';

  @override
  String get thinkingDisclosureCopy => 'Copier le raisonnement';

  @override
  String get thinkingDisclosureHide => 'Masquer le raisonnement';

  @override
  String get thinkingDisclosureShow => 'Afficher le raisonnement';

  @override
  String get thinkingDisclosureStateCollapsed => 'replié';

  @override
  String get thinkingDisclosureStateExpanded => 'déplié';

  @override
  String get timeEntryItemEnd => 'Fin';

  @override
  String get timeEntryItemRunning => 'En cours';

  @override
  String get timeEntryItemStart => 'Début';

  @override
  String get timelineDayToday => 'Aujourd\'hui';

  @override
  String get timelineDayYesterday => 'Hier';

  @override
  String get timelineLoadOlder => 'Charger les plus anciens';

  @override
  String get timelineRetryTranscription => 'Réessayer';

  @override
  String get timelineShowLess => 'Voir moins';

  @override
  String get timelineShowMore => 'Voir plus';

  @override
  String get timelineTranscribing => 'Transcription en cours…';

  @override
  String get timelineTranscriptionFailed => 'Échec de la transcription';

  @override
  String get timelineTranscriptMissing => 'Non transcrit';

  @override
  String timeTunnelAddToEvent(String title) {
    return 'Ajouter à $title';
  }

  @override
  String timeTunnelAfter(String memory) {
    return 'Après : $memory';
  }

  @override
  String get timeTunnelAllMonths => 'Tous les mois';

  @override
  String get timeTunnelAllOfDay => 'Tout ce jour-là';

  @override
  String timeTunnelAround(String title) {
    return 'Autour de : $title';
  }

  @override
  String get timeTunnelBackToToday => 'Revenir à aujourd’hui';

  @override
  String timeTunnelBefore(String memory) {
    return 'Avant : $memory';
  }

  @override
  String get timeTunnelBegins => 'Là où tout commence';

  @override
  String get timeTunnelBiographer => 'Biographe';

  @override
  String get timeTunnelBiographerBusy => 'Un instant…';

  @override
  String get timeTunnelBiographerChanged =>
      'Quelque chose a changé entre-temps. Réessaie.';

  @override
  String get timeTunnelBiographerEmpty =>
      'Qu\'est-ce qui devrait être différent ?';

  @override
  String get timeTunnelBiographerHint => 'Dis-le avec tes propres mots';

  @override
  String get timeTunnelBiographerNoModel =>
      'Il n\'y a pas encore de modèle d\'IA à utiliser. Choisis un profil par défaut dans les réglages, ou écris-le toi-même.';

  @override
  String get timeTunnelBiographerReady => 'Voilà ce que ça pourrait donner.';

  @override
  String get timeTunnelBiographerShorter => 'Fais plus court';

  @override
  String timeTunnelBiographerTitle(String month) {
    return 'À propos : $month';
  }

  @override
  String get timeTunnelBiographerWriteNow => 'Écris-le maintenant';

  @override
  String timeTunnelChapter(String month) {
    return 'Ton mois : $month';
  }

  @override
  String timeTunnelChapterChangedSince(String date) {
    return 'Confirmé le $date, modifié depuis';
  }

  @override
  String get timeTunnelChapterConfirm => 'Confirmer';

  @override
  String timeTunnelChapterConfirmedOn(String date) {
    return 'Confirmé le $date';
  }

  @override
  String get timeTunnelChapterDeleteMessage =>
      'Le texte et ses versions précédentes sont supprimés sur tous les appareils. Tes notes et la conversation restent.';

  @override
  String get timeTunnelChapterDeleteTitle => 'Supprimer ce texte ?';

  @override
  String get timeTunnelChapterEdit => 'Modifier le texte';

  @override
  String get timeTunnelChapterGoOn => 'Continuer à en parler';

  @override
  String timeTunnelChapterOffer(String month) {
    return 'Comment était $month pour toi ? Raconte-moi, et je t\'aide à le dire en quelques phrases.';
  }

  @override
  String get timeTunnelChapterTalk => 'En parler';

  @override
  String get timeTunnelChooseQuote => 'Choisir un passage';

  @override
  String get timeTunnelChooseQuoteHint =>
      'Touche les mots que tu veux réentendre.';

  @override
  String timeTunnelChooseSpan(String shown) {
    return '$shown, choisir ce que tu parcours';
  }

  @override
  String get timeTunnelEmpty =>
      'Cette année est encore un espace sombre et ouvert. Les événements que tu enregistres, le temps que tu consacres à un projet et les points que tu fais avec les gens l’éclaireront.';

  @override
  String get timeTunnelEventAround => 'Tout ce qui l’entoure';

  @override
  String get timeTunnelEverything => 'Tout';

  @override
  String timeTunnelFirstEntry(String date) {
    return 'Première entrée, $date';
  }

  @override
  String get timeTunnelFlight => 'Vol';

  @override
  String get timeTunnelFlyThrough => 'Parcourir';

  @override
  String timeTunnelFlyThroughMonth(String month) {
    return 'Parcourir le mois : $month';
  }

  @override
  String timeTunnelGoalAverage(String goal, String value) {
    return '$goal : $value en moyenne';
  }

  @override
  String timeTunnelGoalPerDay(String goal, String value) {
    return '$goal : $value par jour en moyenne';
  }

  @override
  String timeTunnelGoalPerWeek(String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois cette semaine-là',
      one: 'une fois cette semaine-là',
      zero: 'aucune fois cette semaine-là',
    );
    return '$goal : $_temp0';
  }

  @override
  String get timeTunnelGoTo => 'Aller à';

  @override
  String timeTunnelGoToYear(String year) {
    return 'Aller à $year';
  }

  @override
  String get timeTunnelKeepQuiet => 'Garder discret';

  @override
  String timeTunnelLightHint(String goal) {
    return '$goal : plus chaud les bonnes semaines';
  }

  @override
  String get timeTunnelLightTitle => 'Ce qui éclaire l’année';

  @override
  String get timeTunnelLoadError =>
      'L’année n’a pas pu être lue sur cet appareil.';

  @override
  String get timeTunnelMakeEvent => 'En faire un événement';

  @override
  String get timeTunnelMattered => 'Celui-ci a compté';

  @override
  String timeTunnelMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souvenirs',
      one: 'Un souvenir',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelMonthBannerCta => 'Regarder en arrière';

  @override
  String timeTunnelMonthBannerHeadline(String month) {
    return 'Ton mois est prêt : $month.';
  }

  @override
  String timeTunnelMonthBannerSemanticLabel(String month) {
    return 'Bannière sur ton mois : $month';
  }

  @override
  String get timeTunnelMonthEmpty => 'Aucun souvenir';

  @override
  String get timeTunnelMonthNoteFailed =>
      'La note n’a pas pu être enregistrée. Tes mots sont toujours là.';

  @override
  String timeTunnelMonthNoteHint(String month) {
    return 'Comment s’est passé ce mois ($month) ?';
  }

  @override
  String get timeTunnelMonthNotes => 'Tes notes';

  @override
  String get timeTunnelMonthOthers => 'Aussi ce mois-ci';

  @override
  String get timeTunnelMonths => 'Mois';

  @override
  String get timeTunnelMonthTime => 'Où est passé le temps';

  @override
  String get timeTunnelNewerMemory => 'Souvenir plus récent';

  @override
  String get timeTunnelNextMemory => 'Souvenir suivant';

  @override
  String get timeTunnelNothingTracked => 'Aucun temps enregistré';

  @override
  String get timeTunnelOlderMemory => 'Souvenir plus ancien';

  @override
  String get timeTunnelOpenCheckIn => 'Ouvrir le point';

  @override
  String get timeTunnelOpenDay => 'Ouvrir la journée';

  @override
  String get timeTunnelOpenEvent => 'Ouvrir l’événement';

  @override
  String get timeTunnelOpenPerson => 'Ouvrir la personne';

  @override
  String get timeTunnelOpenProject => 'Ouvrir le projet';

  @override
  String get timeTunnelOpenReport => 'Ouvrir le compte rendu';

  @override
  String get timeTunnelOurTime => 'Notre histoire';

  @override
  String get timeTunnelOwnWords => 'Avec tes propres mots';

  @override
  String get timeTunnelPicturedPosts => 'Seulement avec photos ou vidéos';

  @override
  String get timeTunnelPlay => 'Revivre mon année';

  @override
  String get timeTunnelPlayRecording => 'Lire tout l’enregistrement';

  @override
  String get timeTunnelQuieted =>
      'Gardé discret : il reste un point de lumière jusqu’à ce que tu le touches.';

  @override
  String get timeTunnelQuietMemory => 'Souvenir discret';

  @override
  String timeTunnelRailLabel(String year) {
    return 'Souvenirs de $year';
  }

  @override
  String get timeTunnelRemoveQuote => 'Retirer cette citation';

  @override
  String get timeTunnelReport => 'Compte rendu';

  @override
  String get timeTunnelShowEverything => 'Tout afficher';

  @override
  String get timeTunnelShowIn => 'Montrer dans le tunnel du temps';

  @override
  String get timeTunnelShowPosts =>
      'Afficher les publications des réseaux sociaux';

  @override
  String get timeTunnelShowQuiet => 'Afficher les souvenirs discrets';

  @override
  String get timeTunnelShowQuietHint => 'Jusqu’à ce que tu quittes le tunnel';

  @override
  String get timeTunnelShowThatWeek => 'Afficher toute cette semaine';

  @override
  String get timeTunnelShowTime => 'Afficher le temps suivi';

  @override
  String get timeTunnelShowTimeHint =>
      'Les heures de chaque semaine, avec les souvenirs';

  @override
  String timeTunnelStepsPerDay(String steps) {
    return 'Moyenne : $steps pas par jour';
  }

  @override
  String timeTunnelSummaryProjectDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projet, $count jours',
      one: 'Projet, un jour',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryProjectWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Projet, $count semaines',
      one: 'Projet, une semaine',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voyage, $count jours',
      one: 'Voyage, un jour',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voyage, $count semaines',
      one: 'Voyage, une semaine',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelThatWeek => 'Cette semaine-là';

  @override
  String get timeTunnelThisWeek => 'Cette semaine';

  @override
  String get timeTunnelTick => 'Léger tic';

  @override
  String get timeTunnelTickHint =>
      'Une brève vibration à chaque souvenir que tu croises';

  @override
  String get timeTunnelTitle => 'Tunnel du temps';

  @override
  String get timeTunnelTogetherToday => 'Votre relation, aujourd’hui';

  @override
  String timeTunnelTracked(String time) {
    return '$time enregistrées';
  }

  @override
  String get timeTunnelTrailAll => 'Tout';

  @override
  String get timeTunnelViewOptions => 'Options d’affichage';

  @override
  String timeTunnelWeeksBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count semaines',
      one: 'Il y a une semaine',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelWith(String name) {
    return 'Avec $name';
  }

  @override
  String timeTunnelYearsBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il y a $count ans',
      one: 'Il y a un an',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelYourDay => 'Ta journée';

  @override
  String tinyAsrModelSize(String size) {
    return '$size MB';
  }

  @override
  String get tinyAsrProviderDescription =>
      'Transcris la voix sur cet appareil sans serveur. Télécharge les langues que tu parles, puis sélectionnes-en une dans ton profil d’inférence.';

  @override
  String get tinyAsrSearchHint => 'Rechercher une langue';

  @override
  String get transcriptCorrectionNotSaved =>
      'Ta réponse n’a pas pu être enregistrée. Réessaie.';

  @override
  String transcriptCorrectionSemantics(String heard, String term) {
    return '$heard, correction proposée : $term';
  }

  @override
  String get transcriptCorrectionsHint =>
      'Tes mots restent tels quels tant que tu n’acceptes pas une correction.';

  @override
  String get transcriptCorrectionsHintSummaryWaits =>
      'Tes mots restent tels quels tant que tu n’acceptes pas une correction. Le résumé attend ta réponse.';

  @override
  String transcriptCorrectionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ai-je bien entendu tout ceci ?',
      many: 'Ai-je bien entendu tout ceci ?',
      one: 'Ai-je bien entendu ?',
    );
    return '$_temp0';
  }

  @override
  String transcriptLanguageLabel(String language) {
    return 'Langue : $language';
  }

  @override
  String transcriptModelLabel(String provider, String model) {
    return 'Modèle : $provider, $model';
  }

  @override
  String ttsModelDownloadConfirm(String size) {
    return 'Télécharger ($size)';
  }

  @override
  String ttsModelDownloadMessage(String size) {
    return 'La lecture à voix haute fonctionne sur cet appareil et nécessite un téléchargement unique du modèle vocal de $size. Le Wi-Fi est recommandé.';
  }

  @override
  String get ttsModelDownloadTitle => 'Télécharger le modèle vocal ?';

  @override
  String unifiedGoalsArchivedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Objectifs archivés · $count',
      one: 'Objectif archivé · 1',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsEmptyInvitation =>
      'Dis à ton coach ce que tu veux cette année. Cela devient un objectif avec un premier pas.';

  @override
  String get unifiedGoalStatusAchieved => 'Objectif atteint';

  @override
  String get unifiedGoalStatusAtRisk => 'À risque';

  @override
  String get unifiedGoalStatusRecovering => 'Tu reprends le rythme';

  @override
  String unifiedGoalSummaryAllOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les $count habitudes sont sur la bonne voie – rien à faire aujourd\'hui.',
      one: 'Ton habitude est sur la bonne voie – rien à faire aujourd\'hui.',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalSummaryNoData =>
      'Rien d’enregistré pour l’instant. Enregistre une habitude ou ajoute quelque chose à suivre.';

  @override
  String unifiedGoalSummaryPartial(int onTrack, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$onTrack sur $total habitudes sur la bonne voie',
      one: '$onTrack sur 1 habitude sur la bonne voie',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsUngroupedHabitsHeader => 'Sans objectif';

  @override
  String get unlinkButton => 'Délier';

  @override
  String unlinkTaskConfirmNamed(String title) {
    return 'Dissocier « $title » ? La tâche elle-même n’est pas supprimée.';
  }

  @override
  String get unlinkTaskFailedMessage =>
      'Impossible de délier la tâche. Réessaie.';

  @override
  String get unlinkTaskTitle => 'Délier la tâche';

  @override
  String get videoCannotPlay => 'Impossible de lire cette vidéo.';

  @override
  String get videoExitFullScreen => 'Quitter le plein écran';

  @override
  String get videoFullScreen => 'Plein écran';

  @override
  String get videoNotOnThisDevice =>
      'Cette vidéo n\'est pas encore sur cet appareil. Si elle est trop volumineuse pour ton serveur de synchronisation, elle reste sur l\'appareil où tu l\'as ajoutée.';

  @override
  String get videoPause => 'Mettre la vidéo en pause';

  @override
  String get videoPlay => 'Lire la vidéo';

  @override
  String get videoStaysOnThisDevice =>
      'Trop volumineuse pour ton serveur de synchronisation : cette vidéo reste sur cet appareil.';

  @override
  String get videoTimeline => 'Chronologie de la vidéo';

  @override
  String get viewMenuTitle => 'Affichage';

  @override
  String get viewMenuZoomIn => 'Agrandir';

  @override
  String get viewMenuZoomOut => 'Réduire';

  @override
  String get viewMenuZoomReset => 'Taille réelle';

  @override
  String get voiceAutoSend => 'Envoyer quand j’ai fini de parler';

  @override
  String get voiceNoteInboxDismiss => 'Garder comme note';

  @override
  String get voiceNoteInboxKept => 'Retirée de cette liste';

  @override
  String get voiceNoteInboxKeptDescription =>
      'L’enregistrement reste dans ton journal.';

  @override
  String get voiceNoteInboxMakeTask => 'En faire une tâche';

  @override
  String get voiceNoteInboxMakeTaskFailed => 'Impossible de créer la tâche';

  @override
  String get voiceNoteInboxMakeTaskFailedDescription =>
      'La note vocale est toujours là.';

  @override
  String get voiceNoteInboxTitle => 'Notes vocales sans tâche';

  @override
  String get voiceNoteInboxUntitled => 'Pas encore transcrite';

  @override
  String get whatsNewBadgeNew => 'NOUVEAU';

  @override
  String get whatsNewDoneButton => 'Terminé';

  @override
  String get whatsNewSkipButton => 'Ignorer';

  @override
  String get yearInSpaceTitle => 'Année dans l’espace';

  @override
  String get yearInSpaceUnavailable =>
      'L’année dans l’espace a besoin de graphismes 3D, qui n’ont pas démarré sur cet appareil.';
}
