// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get activeLabel => 'Active';

  @override
  String get addActionAddEvent => 'Add an event';

  @override
  String get addActionAddEventHint => 'Creates an event and opens it.';

  @override
  String get addActionAddImageFromClipboard => 'Paste an image';

  @override
  String get addActionAddImageFromClipboardHint =>
      'Attaches the image on your clipboard.';

  @override
  String get addActionAddScreenshot => 'Capture a screenshot';

  @override
  String get addActionAddScreenshotHint =>
      'Closes this sheet, then captures the screen.';

  @override
  String get addActionAddTask => 'Task';

  @override
  String get addActionAddTimer => 'Timer';

  @override
  String get addActionAddTimeRecording => 'Timer Entry';

  @override
  String get addActionCreateLinkedTask => 'Link a new task';

  @override
  String get addActionCreateLinkedTaskHint =>
      'Creates and opens a new task linked to this one.';

  @override
  String get addActionCreateTask => 'Add a task';

  @override
  String get addActionCreateTaskHint => 'Creates a new task and opens it.';

  @override
  String get addActionImportImage => 'Import an image';

  @override
  String get addActionImportImageHint => 'Opens your gallery or file picker.';

  @override
  String get addActionImportVideo => 'Import a video';

  @override
  String get addActionPasteImageFailed =>
      'Couldn\'t paste an image from the clipboard';

  @override
  String get addActionStartTimer => 'Start a timer';

  @override
  String get addActionStartTimerHint => 'Begins tracking time right away.';

  @override
  String get addHabitCommentLabel => 'Comment';

  @override
  String get addHabitDateLabel => 'Completed at';

  @override
  String get addLinkedEntryLabel => 'Add linked entry';

  @override
  String get addMeasurementCommentLabel => 'Comment';

  @override
  String get addMeasurementDateLabel => 'Observed at';

  @override
  String get addMeasurementSaveButton => 'Save';

  @override
  String get addToDictionary => 'Add to Dictionary';

  @override
  String get addToDictionaryDuplicate => 'Term already exists in dictionary';

  @override
  String get addToDictionarySaveFailed => 'Failed to save dictionary';

  @override
  String get addToDictionarySuccess => 'Term added to dictionary';

  @override
  String get addToDictionaryTooLong => 'Term too long (max 50 characters)';

  @override
  String agentABComparisonChoose(String option) {
    return 'Choose $option';
  }

  @override
  String agentABComparisonOption(String option) {
    return 'Option $option';
  }

  @override
  String agentABComparisonPrefer(String option) {
    return 'I prefer Option $option';
  }

  @override
  String get agentBinaryChoiceNo => 'No';

  @override
  String get agentBinaryChoiceYes => 'Yes';

  @override
  String agentCardListenMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get agentCardSkipNextUpdate => 'Skip next update';

  @override
  String agentCardSummaryAge(String age) {
    return 'Summary updated $age';
  }

  @override
  String get agentCardUpdate => 'Update';

  @override
  String get agentCategoryRatingsScaleMax => 'Fix first';

  @override
  String get agentCategoryRatingsScaleMin => 'Leave it';

  @override
  String agentCategoryRatingsStarLabel(int starIndex, int totalStars) {
    return '$starIndex of $totalStars stars';
  }

  @override
  String get agentCategoryRatingsSubmit => 'Use These Priorities';

  @override
  String get agentCategoryRatingsSubtitle =>
      'How important is it that I fix each of these? 1 means leave it alone, 5 means fix it first.';

  @override
  String get agentCategoryRatingsTitle => 'Help Me Prioritize';

  @override
  String agentChatFailedOutOfCredit(String message) {
    return 'Your AI provider account is out of credit: $message';
  }

  @override
  String agentChatFailedProviderSaid(String message) {
    return 'Your AI provider answered: $message';
  }

  @override
  String agentControlsActionError(String error) {
    return 'Action failed: $error';
  }

  @override
  String get agentControlsDeleteButton => 'Delete permanently';

  @override
  String get agentControlsDeleteDialogContent =>
      'This will permanently delete all data for this agent, including its history, reports, and observations. This cannot be undone.';

  @override
  String get agentControlsDeleteDialogTitle => 'Delete Agent?';

  @override
  String get agentControlsDestroyButton => 'Destroy';

  @override
  String get agentControlsDestroyDialogContent =>
      'This will permanently deactivate the agent. Its history will be preserved for audit.';

  @override
  String get agentControlsDestroyDialogTitle => 'Destroy Agent?';

  @override
  String get agentControlsDestroyedMessage => 'This agent has been destroyed.';

  @override
  String get agentControlsPauseButton => 'Pause';

  @override
  String get agentControlsReanalyzeButton => 'Re-analyze';

  @override
  String get agentControlsResumeButton => 'Resume';

  @override
  String get agentConversationEmpty => 'No conversations yet.';

  @override
  String get agentConversationLiveBanner =>
      'The agent is still working on this conversation. Stopping the agent keeps its saved messages and drops the reply in progress.';

  @override
  String get agentConversationStopped => 'Stopped';

  @override
  String agentConversationThreadSummary(
    int messageCount,
    int toolCallCount,
    String shortId,
  ) {
    return '$messageCount messages, $toolCallCount tool calls · $shortId';
  }

  @override
  String agentConversationTokenCount(String tokenCount) {
    return '$tokenCount tokens';
  }

  @override
  String get agentDefaultProfileLabel => 'Default inference profile';

  @override
  String agentDetailErrorLoading(String error) {
    return 'Error loading agent: $error';
  }

  @override
  String get agentDetailNotFound => 'Agent not found.';

  @override
  String get agentDetailUnexpectedType => 'Unexpected entity type.';

  @override
  String get agentEvolutionApprovalRate => 'Approval Rate';

  @override
  String get agentEvolutionChartMttrTrend => 'MTTR Trend';

  @override
  String get agentEvolutionChartSuccessRateTrend => 'Success Trend';

  @override
  String get agentEvolutionChartVersionPerformance => 'By Version';

  @override
  String get agentEvolutionChartWakeHistory => 'Wake History';

  @override
  String get agentEvolutionChatPlaceholder =>
      'Share feedback or ask about performance...';

  @override
  String get agentEvolutionCurrentDirectives => 'Current Directives';

  @override
  String get agentEvolutionHistoryTitle => 'Evolution History';

  @override
  String get agentEvolutionMetricActive => 'Active';

  @override
  String get agentEvolutionMetricAvgDuration => 'Avg Duration';

  @override
  String get agentEvolutionMetricFailures => 'Failures';

  @override
  String get agentEvolutionMetricSuccess => 'Success';

  @override
  String get agentEvolutionMetricWakes => 'Wakes';

  @override
  String get agentEvolutionNoSessions => 'No evolution sessions yet';

  @override
  String get agentEvolutionNoteRecorded => 'Note Recorded';

  @override
  String get agentEvolutionProposalApprovalFailed =>
      'Approval failed — please try again';

  @override
  String get agentEvolutionProposalRationale => 'Rationale';

  @override
  String get agentEvolutionProposalRejected =>
      'Proposal rejected — continue the conversation';

  @override
  String get agentEvolutionProposalTitle => 'Proposed Changes';

  @override
  String get agentEvolutionProposedDirectives => 'Proposed Directives';

  @override
  String get agentEvolutionSessionAbandoned => 'Session ended without changes';

  @override
  String agentEvolutionSessionCompleted(int version) {
    return 'Session completed — version $version created';
  }

  @override
  String get agentEvolutionSessionCount => 'Sessions';

  @override
  String get agentEvolutionSessionError => 'Failed to start evolution session';

  @override
  String agentEvolutionSessionProgress(int sessionNumber, int totalSessions) {
    return 'Session $sessionNumber of $totalSessions';
  }

  @override
  String get agentEvolutionSessionStarting => 'Starting evolution session...';

  @override
  String agentEvolutionSessionTitle(int sessionNumber) {
    return 'Evolution #$sessionNumber';
  }

  @override
  String agentEvolutionSoulCurrentField(String field) {
    return 'Current — $field';
  }

  @override
  String agentEvolutionSoulProposedField(String field) {
    return 'Proposed — $field';
  }

  @override
  String get agentEvolutionStatusAbandoned => 'Abandoned';

  @override
  String get agentEvolutionStatusActive => 'Active';

  @override
  String get agentEvolutionStatusCompleted => 'Completed';

  @override
  String get agentEvolutionTimelineFeedbackLabel => 'Feedback';

  @override
  String get agentEvolutionVersionProposed => 'Version proposed';

  @override
  String get agentFeedbackCategoryAccuracy => 'Accuracy';

  @override
  String get agentFeedbackCategoryBreakdownTitle => 'Category Breakdown';

  @override
  String get agentFeedbackCategoryCommunication => 'Communication';

  @override
  String get agentFeedbackCategoryGeneral => 'General';

  @override
  String get agentFeedbackCategoryPrioritization => 'Prioritization';

  @override
  String get agentFeedbackCategoryTimeliness => 'Timeliness';

  @override
  String get agentFeedbackCategoryTooling => 'Tooling';

  @override
  String get agentFeedbackClassificationTitle => 'Feedback Classification';

  @override
  String get agentFeedbackExcellenceTitle => 'Notes of Excellence';

  @override
  String get agentFeedbackGrievancesTitle => 'Grievances';

  @override
  String get agentFeedbackHighPriorityTitle => 'High-Priority Feedback';

  @override
  String agentFeedbackItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get agentFeedbackSourceDecision => 'Decision';

  @override
  String get agentFeedbackSourceMetric => 'Metric';

  @override
  String get agentFeedbackSourceObservation => 'Observation';

  @override
  String get agentFeedbackSourceRating => 'Rating';

  @override
  String get agentFormSectionTitle => 'Your agent';

  @override
  String get agentInstancesEmptyFiltered => 'No instances match your filters.';

  @override
  String get agentInstancesFilterClearAll => 'Clear all';

  @override
  String get agentInstancesFilterClearSection => 'Clear';

  @override
  String get agentInstancesFilterSectionSoul => 'Soul';

  @override
  String get agentInstancesFilterSectionStatus => 'Status';

  @override
  String get agentInstancesFilterSectionType => 'Type';

  @override
  String agentInstancesGroupActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active',
      one: '1 active',
    );
    return '$_temp0';
  }

  @override
  String get agentInstancesGroupBySoul => 'Soul';

  @override
  String get agentInstancesGroupByStatus => 'Status';

  @override
  String get agentInstancesGroupByType => 'Type';

  @override
  String get agentInstancesKindEvolution => 'Evolution';

  @override
  String get agentInstancesKindTaskAgent => 'Task Agent';

  @override
  String get agentInstancesPageTitle => 'Agent Instances';

  @override
  String agentInstancesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instances',
      one: '1 instance',
    );
    return '$_temp0';
  }

  @override
  String agentInstancesResultCountFiltered(int filtered, int total) {
    return '$filtered of $total';
  }

  @override
  String get agentInstancesSearchClear => 'Clear search';

  @override
  String get agentInstancesSearchPlaceholder => 'Search instances…';

  @override
  String get agentInstancesSortName => 'Name';

  @override
  String get agentInstancesSortOldest => 'Oldest';

  @override
  String get agentInstancesSortRecent => 'Recent';

  @override
  String get agentInstancesTitle => 'Instances';

  @override
  String get agentInstancesToolbarFilters => 'Filters';

  @override
  String get agentInstancesToolbarGroupBy => 'Group by';

  @override
  String get agentInstancesUnassignedSoul => 'Unassigned';

  @override
  String get agentKnowledgeConfirm => 'Confirm';

  @override
  String get agentKnowledgeEdit => 'Edit';

  @override
  String get agentKnowledgeEditCancel => 'Cancel';

  @override
  String get agentKnowledgeEditHookHint => 'One-line summary';

  @override
  String get agentKnowledgeEditSave => 'Save';

  @override
  String get agentKnowledgeEditStatementHint => 'What should I remember?';

  @override
  String get agentKnowledgeEditTitle => 'Edit what I remember';

  @override
  String get agentKnowledgeEmpty =>
      'Nothing yet — I\'ll remember what you tell me.';

  @override
  String get agentKnowledgeFactOptions => 'Options for this fact';

  @override
  String get agentKnowledgeLoadError => 'Couldn\'t load what I\'ve learned.';

  @override
  String get agentKnowledgeProposedHeader => 'Did I get this right?';

  @override
  String get agentKnowledgeRetract => 'Forget';

  @override
  String get agentKnowledgeRetry => 'Try again';

  @override
  String get agentKnowledgeSaveFailed => 'That didn\'t save. Try again.';

  @override
  String get agentKnowledgeStale => 'Still true?';

  @override
  String get agentKnowledgeStillTrueYes => 'Yes';

  @override
  String get agentKnowledgeTitle => 'What I\'ve learned';

  @override
  String get agentLifecycleActive => 'Active';

  @override
  String get agentLifecycleCreated => 'Created';

  @override
  String get agentLifecycleDestroyed => 'Destroyed';

  @override
  String get agentLifecycleDormant => 'Dormant';

  @override
  String get agentMessageKindAction => 'Action';

  @override
  String get agentMessageKindMilestone => 'Milestone';

  @override
  String get agentMessageKindObservation => 'Observation';

  @override
  String get agentMessageKindRetraction => 'Retraction';

  @override
  String get agentMessageKindSummary => 'Summary';

  @override
  String get agentMessageKindSystem => 'System';

  @override
  String get agentMessageKindSystemPrompt => 'System Prompt';

  @override
  String get agentMessageKindThought => 'Thought';

  @override
  String get agentMessageKindToolResult => 'Tool Result';

  @override
  String get agentMessageKindUser => 'User';

  @override
  String get agentMessagePayloadEmpty => '(no content)';

  @override
  String get agentMessagesEmpty => 'No messages yet.';

  @override
  String agentMessagesErrorLoading(String error) {
    return 'Failed to load messages: $error';
  }

  @override
  String get agentObservationsEmpty => 'No observations recorded yet.';

  @override
  String get agentPendingWakesDeleteTooltip => 'Remove wake';

  @override
  String get agentPendingWakesEmptyFiltered => 'No wakes match your filters.';

  @override
  String get agentPendingWakesFilterSectionType => 'Type';

  @override
  String get agentPendingWakesGroupByType => 'Type';

  @override
  String get agentPendingWakesPendingLabel => 'Pending';

  @override
  String agentPendingWakesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wakes',
      one: '1 wake',
    );
    return '$_temp0';
  }

  @override
  String agentPendingWakesRunningHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Running now ($count)',
      one: 'Running now',
    );
    return '$_temp0';
  }

  @override
  String get agentPendingWakesScheduledLabel => 'Scheduled';

  @override
  String get agentPendingWakesSearchPlaceholder => 'Search wakes…';

  @override
  String get agentPendingWakesSortDueLatest => 'Due latest';

  @override
  String get agentPendingWakesSortDueSoonest => 'Due soonest';

  @override
  String get agentPendingWakesTitle => 'Wake Cycles';

  @override
  String get agentReportHistoryBadge => 'Report';

  @override
  String get agentReportHistoryEmpty => 'No report snapshots yet.';

  @override
  String get agentReportHistoryError =>
      'An error occurred while loading the report history.';

  @override
  String get agentReportNone => 'No report available yet.';

  @override
  String get agentRitualContinueAction => 'Continue 1-on-1';

  @override
  String get agentRitualOpeningHint =>
      'Reading what happened since you last spoke…';

  @override
  String get agentRitualReviewAction => 'Start 1-on-1';

  @override
  String get agentRitualReviewNegativeSignals => 'Negative';

  @override
  String get agentRitualReviewNeutralSignals => 'Neutral';

  @override
  String get agentRitualReviewNoFeedback =>
      'No feedback signals in this window';

  @override
  String get agentRitualReviewNoNegativeSignals =>
      'No negative feedback signals in this tab';

  @override
  String get agentRitualReviewNoNeutralSignals =>
      'No neutral feedback signals in this tab';

  @override
  String get agentRitualReviewNoPositiveSignals =>
      'No positive feedback signals in this tab';

  @override
  String get agentRitualReviewPositiveSignals => 'Positive';

  @override
  String get agentRitualReviewProposalSection => 'Current Proposal';

  @override
  String get agentRitualReviewSessionHistory => 'Past 1-on-1s';

  @override
  String get agentRitualReviewTitle => '1-on-1';

  @override
  String get agentRitualSinceLastHeading => 'Since we last spoke';

  @override
  String get agentRitualStartHeading => 'Start a 1-on-1';

  @override
  String get agentRitualSummaryApprovedChangesHeading => 'Approved changes';

  @override
  String get agentRitualSummaryConversationHeading => 'Conversation';

  @override
  String get agentRitualSummaryRecapHeading => 'Session Recap';

  @override
  String get agentRitualSummaryRoleAssistant => 'Agent';

  @override
  String get agentRitualSummaryRoleUser => 'You';

  @override
  String get agentRitualSummaryStartHint =>
      'Review what bothered you, what worked, and what should change next.';

  @override
  String get agentRitualSummaryTokensSinceLast => 'Tokens since last 1-on-1';

  @override
  String get agentRitualSummaryWakeHistory30Days =>
      'Wake activity (last 30 days)';

  @override
  String get agentRitualSummaryWakesSinceLast => 'Wakes since last 1-on-1';

  @override
  String get agentRitualTypingSemantics => 'The agent is composing a reply';

  @override
  String agentRitualWakesSinceLastCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wakes since your last 1-on-1',
      one: '1 wake since your last 1-on-1',
    );
    return '$_temp0';
  }

  @override
  String get agentRunningIndicator => 'Running';

  @override
  String get agentSessionProgressTitle => 'Session Progress';

  @override
  String get agentSettingsSubtitle => 'Templates, instances, and monitoring';

  @override
  String get agentSettingsTitle => 'Agents';

  @override
  String get agentSoulAntiSycophancyLabel => 'Anti-Sycophancy Policy';

  @override
  String get agentSoulAssignedTemplatesTitle => 'Assigned Templates';

  @override
  String get agentSoulAssignmentLabel => 'Soul';

  @override
  String get agentSoulCoachingStyleLabel => 'Coaching Style';

  @override
  String get agentSoulCreatedSuccess => 'Soul created';

  @override
  String get agentSoulCreateTitle => 'Create Soul';

  @override
  String get agentSoulDeleteConfirmBody =>
      'This will remove the soul and all its versions.';

  @override
  String get agentSoulDeleteConfirmTitle => 'Delete Soul';

  @override
  String get agentSoulDetailTitle => 'Soul Detail';

  @override
  String get agentSoulDisplayNameLabel => 'Name';

  @override
  String get agentSoulEvolutionHistoryTitle => 'Soul Evolution History';

  @override
  String get agentSoulEvolutionNoSessions => 'No soul evolution sessions yet';

  @override
  String get agentSoulFieldAntiSycophancy => 'Anti-Sycophancy';

  @override
  String get agentSoulFieldCoachingStyle => 'Coaching Style';

  @override
  String get agentSoulFieldToneBounds => 'Tone Bounds';

  @override
  String get agentSoulFieldVoice => 'Voice';

  @override
  String get agentSoulInfoTab => 'Info';

  @override
  String get agentSoulNoneAssigned => 'No soul assigned';

  @override
  String get agentSoulNotFound => 'Soul not found';

  @override
  String get agentSoulProposalSubtitle => 'Proposed personality changes';

  @override
  String get agentSoulProposalTitle => 'Soul Personality Proposal';

  @override
  String get agentSoulReviewStartAction => 'Start Personality Review';

  @override
  String get agentSoulReviewStartHint =>
      'Start a personality-focused session to review feedback and evolve voice, tone, coaching style, and directness.';

  @override
  String agentSoulReviewTemplateCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count templates sharing this soul',
      one: '1 template sharing this soul',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulReviewTitle => 'Soul 1-on-1';

  @override
  String get agentSoulRollbackAction => 'Roll Back to This Version';

  @override
  String agentSoulRollbackConfirm(int version) {
    return 'Roll back to version $version? All templates using this soul will pick up the change.';
  }

  @override
  String get agentSoulSelectTitle => 'Select Soul';

  @override
  String get agentSoulsEmptyFiltered => 'No souls match your filters.';

  @override
  String get agentSoulSettingsTab => 'Settings';

  @override
  String agentSoulsResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souls',
      one: '1 soul',
    );
    return '$_temp0';
  }

  @override
  String get agentSoulsSearchPlaceholder => 'Search souls…';

  @override
  String get agentSoulsTitle => 'Souls';

  @override
  String get agentSoulToneBoundsLabel => 'Tone Bounds';

  @override
  String get agentSoulVersionHistoryTitle => 'Version History';

  @override
  String agentSoulVersionLabel(int version) {
    return 'Version $version';
  }

  @override
  String get agentSoulVersionSaved => 'New soul version saved';

  @override
  String get agentSoulVoiceDirectiveLabel => 'Voice Directive';

  @override
  String get agentsPageEmpty =>
      'No goal agents yet. Create one and it will quietly watch your progress.';

  @override
  String get agentsPageLoadFailed => 'Couldn\'t load your agents right now.';

  @override
  String get agentStateConsecutiveFailures => 'Consecutive failures';

  @override
  String agentStateErrorLoading(String error) {
    return 'Failed to load state: $error';
  }

  @override
  String get agentStateHeading => 'State Info';

  @override
  String get agentStateLastWake => 'Last wake';

  @override
  String get agentStateNextWake => 'Next wake';

  @override
  String get agentStateRevision => 'Revision';

  @override
  String get agentStateSleepingUntil => 'Sleeping until';

  @override
  String get agentStateWakeCount => 'Wake count';

  @override
  String get agentStopWakeStopping => 'Stopping…';

  @override
  String get agentStopWakeTooltip => 'Stop the running inference';

  @override
  String get agentSuggestionTimeEntryUpdateCurrent => 'Current';

  @override
  String get agentSuggestionTimeEntryUpdateNoChange => '(unchanged)';

  @override
  String get agentSuggestionTimeEntryUpdateProposed => 'Proposed';

  @override
  String get agentSuggestionTimeEntryUpdateUnavailable =>
      'Original entry not available';

  @override
  String agentSummaryAddItem(Object title) {
    return 'Add: \"$title\"';
  }

  @override
  String agentSummaryArchiveItem(Object title) {
    return 'Archive: \"$title\"';
  }

  @override
  String agentSummaryAssignLabel(String label) {
    return 'Assign label: \"$label\"';
  }

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Summarize the recording from $date in task context';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Summarize the recording from $date in event context';
  }

  @override
  String agentSummaryBackfillImageAnalysis(Object date) {
    return 'Run image analysis in task context for the image from $date';
  }

  @override
  String agentSummaryBackfillImageAnalysisEvent(Object date) {
    return 'Run image analysis in event context for the image from $date';
  }

  @override
  String agentSummaryBackfillTranscription(Object date) {
    return 'Run speech recognition in task context for the recording from $date';
  }

  @override
  String agentSummaryBackfillTranscriptionEvent(Object date) {
    return 'Run speech recognition in event context for the recording from $date';
  }

  @override
  String agentSummaryCheckItem(Object title) {
    return 'Check: \"$title\"';
  }

  @override
  String agentSummaryCreateDocument(String title) {
    return 'Create document \"$title\"';
  }

  @override
  String agentSummaryCreateFollowUp(Object title) {
    return 'Create follow-up task: \"$title\"';
  }

  @override
  String agentSummaryCreateFollowUpRelated(Object title, Object relation) {
    return 'Create follow-up task: \"$title\" — $relation';
  }

  @override
  String agentSummaryCreateProject(Object project) {
    return 'Create project \"$project\" and move the task into it';
  }

  @override
  String agentSummaryCreateTask(Object title) {
    return 'Create task: $title';
  }

  @override
  String agentSummaryDocumentVersion(String title) {
    return 'New version of \"$title\"';
  }

  @override
  String agentSummaryFollowUpTask(Object title) {
    return 'Follow-up task: $title';
  }

  @override
  String agentSummaryGoalRevisionCadence(String value) {
    return 'Change the cadence to $value';
  }

  @override
  String agentSummaryGoalRevisionPeriod(String value) {
    return 'Change the window to $value';
  }

  @override
  String agentSummaryGoalRevisionScope(String value) {
    return 'applies to $value';
  }

  @override
  String agentSummaryGoalRevisionTarget(String value) {
    return 'Change the target to $value';
  }

  @override
  String agentSummaryLinkPullRequest(String number, String title) {
    return 'Link pull request #$number \"$title\"';
  }

  @override
  String agentSummaryMigrateItem(Object title) {
    return 'Migrate to follow-up: \"$title\"';
  }

  @override
  String get agentSummaryRecommendNextSteps => 'Recommend next steps';

  @override
  String agentSummaryRecommendNextStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recommend $count next steps',
      one: 'Recommend 1 next step',
    );
    return '$_temp0';
  }

  @override
  String agentSummaryRestoreItem(Object title) {
    return 'Restore: \"$title\"';
  }

  @override
  String agentSummaryReviseTimeEntryText(Object summary) {
    return 'Revise time entry text: \"$summary\"';
  }

  @override
  String agentSummarySetDueDate(Object date) {
    return 'Set due date to $date';
  }

  @override
  String agentSummarySetEstimate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Set estimate to $minutes minutes',
      one: 'Set estimate to 1 minute',
    );
    return '$_temp0';
  }

  @override
  String agentSummarySetLanguage(Object language) {
    return 'Set language to \"$language\"';
  }

  @override
  String agentSummarySetPriority(Object priority) {
    return 'Set priority to $priority';
  }

  @override
  String agentSummarySetProject(Object project) {
    return 'Move to project \"$project\"';
  }

  @override
  String agentSummarySetStatus(Object status) {
    return 'Set status to $status';
  }

  @override
  String agentSummarySetTitle(Object title) {
    return 'Set title to \"$title\"';
  }

  @override
  String agentSummarySuggestEventTime(String range) {
    return 'Set the event\'s time to $range';
  }

  @override
  String get agentSummarySuggestFollowUpTask => 'Suggest a follow-up task';

  @override
  String get agentSummarySuggestNote => 'Add this note to the event';

  @override
  String agentSummarySuggestPerson(Object name) {
    return '$name was there';
  }

  @override
  String get agentSummarySuggestPersonUnnamed => 'Someone was there';

  @override
  String agentSummaryTimeEntry(Object range, Object summary) {
    return 'Time entry $range: \"$summary\"';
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
    return 'from $start';
  }

  @override
  String agentSummaryTimeRangeUntil(Object end) {
    return 'until $end';
  }

  @override
  String agentSummaryUncheckItem(Object title) {
    return 'Uncheck: \"$title\"';
  }

  @override
  String agentSummaryUpdateItem(Object title) {
    return 'Update: \"$title\"';
  }

  @override
  String agentSummaryUpdateProjectStatus(Object status) {
    return 'Update project status to $status';
  }

  @override
  String get agentSummaryUpdateTimeEntry => 'Update time entry';

  @override
  String agentSummaryUpdateTimeEntryRange(Object range) {
    return 'Update time entry $range';
  }

  @override
  String agentSummaryUpdateTimeEntryRangeText(Object range, Object summary) {
    return 'Update time entry $range: \"$summary\"';
  }

  @override
  String get agentTabActivity => 'Activity';

  @override
  String get agentTabConversations => 'Conversations';

  @override
  String get agentTabObservations => 'Observations';

  @override
  String get agentTabReports => 'Reports';

  @override
  String get agentTabStats => 'Stats';

  @override
  String get agentTemplateAggregateTokenUsageHeading => 'Aggregate Token Usage';

  @override
  String get agentTemplateAssignedLabel => 'Template';

  @override
  String get agentTemplateCreatedSuccess => 'Template created';

  @override
  String get agentTemplateCreateTitle => 'Create Template';

  @override
  String get agentTemplateDeleteConfirm =>
      'Delete this template? This cannot be undone.';

  @override
  String get agentTemplateDeleteHasInstances =>
      'Cannot delete: active agents are using this template.';

  @override
  String get agentTemplateDisplayNameLabel => 'Name';

  @override
  String get agentTemplateEditTitle => 'Edit Template';

  @override
  String get agentTemplateEvolutionTab => 'Evolution';

  @override
  String get agentTemplateEvolveApprove => 'Approve & Save';

  @override
  String get agentTemplateEvolveReject => 'Reject';

  @override
  String get agentTemplateGeneralDirectiveHint =>
      'Define the agent\'s personality, tools, objectives, and interaction style...';

  @override
  String get agentTemplateGeneralDirectiveLabel => 'General Directive';

  @override
  String get agentTemplateInstanceBreakdownHeading => 'Per-Instance Breakdown';

  @override
  String agentTemplateInstanceLastActive(String date) {
    return 'Last active $date';
  }

  @override
  String get agentTemplateInstanceNeverActive => 'Never woken';

  @override
  String get agentTemplateInstanceOpenTask => 'Open task';

  @override
  String get agentTemplateInstancesEmpty => 'No instances yet.';

  @override
  String get agentTemplateInstancesHeading => 'Instances';

  @override
  String agentTemplateInstanceStarted(String date) {
    return 'Started $date';
  }

  @override
  String get agentTemplateKindDayAgent => 'Day Agent';

  @override
  String get agentTemplateKindEventAgent => 'Event Agent';

  @override
  String get agentTemplateKindImprover => 'Template Improver';

  @override
  String get agentTemplateKindProjectAgent => 'Project Agent';

  @override
  String get agentTemplateKindTaskAgent => 'Task Agent';

  @override
  String get agentTemplateMetricsTotalWakes => 'Total Wakes';

  @override
  String get agentTemplateNoneAssigned => 'No template assigned';

  @override
  String get agentTemplateNoTemplates =>
      'No templates available. Create one in Settings first.';

  @override
  String get agentTemplateNotFound => 'Template not found';

  @override
  String get agentTemplateNoVersions => 'No versions';

  @override
  String get agentTemplateReportDirectiveHint =>
      'Define the report structure, required sections, and formatting rules...';

  @override
  String get agentTemplateReportDirectiveLabel => 'Report Directive';

  @override
  String get agentTemplateReportsEmpty => 'No reports yet.';

  @override
  String get agentTemplateReportsTab => 'Reports';

  @override
  String get agentTemplateRollbackAction => 'Roll Back to This Version';

  @override
  String agentTemplateRollbackConfirm(int version) {
    return 'Roll back to version $version? The agent will use this version on its next wake.';
  }

  @override
  String get agentTemplateSaveNewVersion => 'Save';

  @override
  String get agentTemplateSelectTitle => 'Select Template';

  @override
  String get agentTemplatesEmptyFiltered => 'No templates match your filters.';

  @override
  String get agentTemplateSettingsTab => 'Settings';

  @override
  String get agentTemplatesFilterSectionKind => 'Kind';

  @override
  String get agentTemplatesGroupByKind => 'Kind';

  @override
  String get agentTemplatesGroupNone => 'All';

  @override
  String agentTemplatesResultCountAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count templates',
      one: '1 template',
    );
    return '$_temp0';
  }

  @override
  String get agentTemplatesSearchPlaceholder => 'Search templates…';

  @override
  String get agentTemplateStatsTab => 'Stats';

  @override
  String get agentTemplateStatusActive => 'Active';

  @override
  String get agentTemplateStatusArchived => 'Archived';

  @override
  String get agentTemplatesTitle => 'Agent Templates';

  @override
  String get agentTemplateSwitchHint =>
      'To use a different template, destroy this agent and create a new one.';

  @override
  String get agentTemplateVersionHistoryTitle => 'Version History';

  @override
  String agentTemplateVersionLabel(int version) {
    return 'Version $version';
  }

  @override
  String get agentTemplateVersionSaved => 'New version saved';

  @override
  String get agentThreadReportLabel => 'Report produced during this wake';

  @override
  String get agentTokenUsageCachedTokens => 'Cached';

  @override
  String get agentTokenUsageCacheHitRate => 'Cache hits';

  @override
  String get agentTokenUsageEmpty => 'No token usage recorded yet.';

  @override
  String agentTokenUsageErrorLoading(String error) {
    return 'Failed to load token usage: $error';
  }

  @override
  String get agentTokenUsageHeading => 'Token Usage';

  @override
  String get agentTokenUsageInputTokens => 'Input';

  @override
  String get agentTokenUsageModel => 'Model';

  @override
  String get agentTokenUsageOutputTokens => 'Output';

  @override
  String get agentTokenUsageThoughtsTokens => 'Thoughts';

  @override
  String get agentTokenUsageTotalTokens => 'Total';

  @override
  String get agentTokenUsageWakeCount => 'Wakes';

  @override
  String get agentUpdateIntervalDaily => 'Once a day';

  @override
  String get agentUpdateIntervalDecrease => 'Update more often';

  @override
  String get agentUpdateIntervalHelp =>
      'A change to the project marks its summary out of date; one of your devices refreshes it in the next update slot. Update now refreshes it right away.';

  @override
  String get agentUpdateIntervalHint =>
      'Out-of-date summaries refresh at most this often';

  @override
  String agentUpdateIntervalHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Every $hours hours',
      one: 'Every hour',
    );
    return '$_temp0';
  }

  @override
  String get agentUpdateIntervalIncrease => 'Update less often';

  @override
  String get agentUpdateIntervalLabel => 'Update frequency';

  @override
  String get agentWakeBudgetDecrease => 'Lower the daily limit';

  @override
  String get agentWakeBudgetExhausted =>
      'Limit reached — automatic updates resume tomorrow';

  @override
  String get agentWakeBudgetHelp =>
      'Automatic updates stop once the limit is reached. Update now still works, up to twice the limit.';

  @override
  String get agentWakeBudgetIncrease => 'Raise the daily limit';

  @override
  String get agentWakeBudgetLabel => 'Daily wake limit';

  @override
  String agentWakeBudgetUsage(int used, int max) {
    return '$used of $max used today';
  }

  @override
  String agentWakeBudgetValue(int count) {
    return '$count per day';
  }

  @override
  String agentWakeCadenceFollowCategory(String cadence) {
    return 'Category: $cadence';
  }

  @override
  String agentWakeCadenceFollowDefault(String cadence) {
    return 'App default: $cadence';
  }

  @override
  String get agentWakeCadenceHourly => 'At most hourly';

  @override
  String get agentWakeCadenceLabel => 'Update cadence';

  @override
  String get agentWakeCadenceLive => '2 minutes after a change';

  @override
  String get agentWakeCadenceRecordingsOnly => 'Only after recordings';

  @override
  String get aggregationDailyAvg => 'Daily average';

  @override
  String get aggregationDailyMax => 'Daily maximum';

  @override
  String get aggregationDailySum => 'Daily sum';

  @override
  String get aggregationHourlySum => 'Hourly sum';

  @override
  String get aggregationNone => 'Raw values';

  @override
  String get aiAssistantTitle => 'Generate…';

  @override
  String get aiAttributionAgent => 'Agent';

  @override
  String get aiAttributionArtifactOutput => 'Output';

  @override
  String get aiAttributionCompletedAt => 'Completed at';

  @override
  String get aiAttributionCost => 'Cost';

  @override
  String get aiAttributionCostUnknown => 'Cost unknown';

  @override
  String get aiAttributionCreator => 'Creator';

  @override
  String get aiAttributionDiagnostics => 'Diagnostics';

  @override
  String get aiAttributionDuration => 'Duration';

  @override
  String get aiAttributionInteractions => 'Interactions';

  @override
  String get aiAttributionLoading => 'Loading AI attribution…';

  @override
  String get aiAttributionNoInteractionDetails =>
      'No interaction details are available.';

  @override
  String get aiAttributionNotRecorded => 'Provenance not recorded';

  @override
  String get aiAttributionOpenTask => 'Open task';

  @override
  String get aiAttributionProfile => 'Profile';

  @override
  String get aiAttributionRequestEvidence => 'Request evidence';

  @override
  String get aiAttributionResponseEvidence => 'Response evidence';

  @override
  String aiAttributionSecondary(String model, String time, int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount calls',
      one: '1 call',
      zero: 'no calls',
    );
    return '$model · $time · $_temp0';
  }

  @override
  String get aiAttributionSkill => 'Skill';

  @override
  String get aiAttributionSource => 'Source';

  @override
  String get aiAttributionStartedAt => 'Started at';

  @override
  String get aiAttributionStatus => 'Status';

  @override
  String get aiAttributionStatusCancelled => 'Cancelled';

  @override
  String get aiAttributionStatusFailed => 'Failed';

  @override
  String get aiAttributionStatusPartial => 'Partial';

  @override
  String get aiAttributionStatusSucceeded => 'Completed';

  @override
  String aiAttributionSummary(String actor, String trigger, String status) {
    return '$actor · $trigger · $status';
  }

  @override
  String get aiAttributionTask => 'Task';

  @override
  String get aiAttributionTitle => 'AI attribution';

  @override
  String aiAttributionTokenBreakdown(
    String input,
    String output,
    String cached,
    String reasoning,
  ) {
    return 'Input: $input · Output: $output · Cached: $cached · Reasoning: $reasoning';
  }

  @override
  String get aiAttributionTokens => 'Tokens';

  @override
  String get aiAttributionTokenUsageUnknown => 'Token usage unknown';

  @override
  String get aiAttributionTrigger => 'Trigger';

  @override
  String get aiAttributionTriggerAgent => 'Agent';

  @override
  String get aiAttributionTriggerAutomatic => 'Automatic';

  @override
  String get aiAttributionTriggerImported => 'Imported';

  @override
  String get aiAttributionTriggerManual => 'Manual';

  @override
  String get aiAttributionTriggerScheduled => 'Scheduled';

  @override
  String get aiAttributionTriggerSynced => 'From sync';

  @override
  String get aiAttributionUnavailable => 'AI attribution is unavailable.';

  @override
  String get aiAttributionUnknownCreator => 'Unknown creator';

  @override
  String get aiAttributionUnknownModel => 'Unknown model';

  @override
  String get aiAttributionYou => 'You';

  @override
  String get aiCapabilityChipImageGeneration => 'Image generation';

  @override
  String get aiCapabilityChipImageRecognition => 'Image recognition';

  @override
  String get aiCapabilityChipThinking => 'Thinking';

  @override
  String get aiCapabilityChipTranscription => 'Transcription';

  @override
  String get aiCardCompanionOpenFullScreen => 'View companion full screen';

  @override
  String get aiCardCompanionStageNextOutfit => 'Change outfit';

  @override
  String get aiCardCompanionStageTitle => 'Companion, full screen';

  @override
  String aiCardHistoryToggle(int count) {
    return 'History · $count';
  }

  @override
  String get aiCardMenuActionDelete => 'Delete';

  @override
  String get aiCardMenuActionDuplicate => 'Duplicate';

  @override
  String get aiCardMenuActionEdit => 'Edit';

  @override
  String get aiCardMenuActionReset => 'Reset to default';

  @override
  String get aiCardMenuTooltip => 'More actions';

  @override
  String get aiCardProposalConfirmed => 'Confirmed';

  @override
  String get aiCardProposalDismissed => 'Dismissed';

  @override
  String get aiCardProposalKindAdd => 'Add';

  @override
  String get aiCardProposalKindDue => 'Due';

  @override
  String get aiCardProposalKindEstimate => 'Estimate';

  @override
  String get aiCardProposalKindLabel => 'Label';

  @override
  String get aiCardProposalKindMedia => 'Media';

  @override
  String get aiCardProposalKindNote => 'Note';

  @override
  String get aiCardProposalKindPriority => 'Priority';

  @override
  String get aiCardProposalKindRemove => 'Remove';

  @override
  String get aiCardProposalKindStatus => 'Status';

  @override
  String get aiCardProposalKindUpdate => 'Update';

  @override
  String get aiCardReadMore => 'more';

  @override
  String get aiCardShowLess => 'less';

  @override
  String get aiCardStatusChangesHint =>
      'Confirm each one on its own. A task set to done leaves your open task lists.';

  @override
  String get aiCardStatusChangesTitle => 'Status changes';

  @override
  String get aiCardTitle => 'AI summary';

  @override
  String get aiCardUnmetRequestNoReason =>
      'My observations say what went wrong.';

  @override
  String get aiCardUnmetRequestShowObservations => 'See observations';

  @override
  String get aiCardUnmetRequestTitle => 'I couldn\'t do what you asked';

  @override
  String get aiConfigFailedToLoadModelsGeneric =>
      'Failed to load models. Please try again.';

  @override
  String get aiConfigNoModelsAvailable =>
      'No AI models are configured yet. Please add one in settings.';

  @override
  String get aiConfigNoSuitableModelsAvailable =>
      'No models meet the requirements for this prompt. Please configure models that support the required capabilities.';

  @override
  String get aiConfigSelectProviderModalTitle => 'Select Inference Provider';

  @override
  String get aiConfigSelectProviderTypeModalTitle => 'Select Provider Type';

  @override
  String get aiConfigUseReasoningFieldLabel => 'Use Reasoning';

  @override
  String aiConsumptionAttributionReference(String id) {
    return 'Attribution $id';
  }

  @override
  String aiConsumptionCallsLine(int count, int measured) {
    return 'AI calls: $count · impact measured for $measured';
  }

  @override
  String aiConsumptionCostLine(String cost) {
    return 'Cost: $cost';
  }

  @override
  String get aiConsumptionDurationLessThanMinute => 'Less than 1 min';

  @override
  String aiConsumptionDurationLine(String duration) {
    return 'Compute time: $duration';
  }

  @override
  String aiConsumptionImpactLine(String energy, String carbon, String water) {
    return 'Impact: $energy · $carbon CO₂e · $water water';
  }

  @override
  String aiConsumptionLedgerCap(int limit) {
    return 'Showing the newest $limit calls in this period';
  }

  @override
  String get aiConsumptionLedgerTitle => 'Recent calls';

  @override
  String get aiConsumptionMetricsNotReported => 'Not reported';

  @override
  String aiConsumptionTokensLabel(String tokens) {
    return '$tokens tokens';
  }

  @override
  String aiConsumptionTokensLine(String input, String output) {
    return 'Tokens: $input in · $output out';
  }

  @override
  String get aiConsumptionTypeAgentTurn => 'Agent turn';

  @override
  String get aiConsumptionTypeAudioSummary => 'Summary';

  @override
  String get aiConsumptionTypeAudioTranscription => 'Transcription';

  @override
  String get aiConsumptionTypeEmbeddingIndexing => 'Embedding indexing';

  @override
  String get aiConsumptionTypeImageAnalysis => 'Image analysis';

  @override
  String get aiConsumptionTypeImageGeneration => 'Image generation';

  @override
  String get aiConsumptionTypePromptGeneration => 'Prompt generation';

  @override
  String get aiConsumptionTypeTextGeneration => 'Text generation';

  @override
  String aiConsumptionWorkGroup(int callCount) {
    String _temp0 = intl.Intl.pluralLogic(
      callCount,
      locale: localeName,
      other: '$callCount calls',
      one: '1 call',
    );
    return 'AI work · $_temp0';
  }

  @override
  String aiDeleteToastCascadeDescription(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Also removed $count models: $names',
      one: 'Also removed 1 model: $names',
    );
    return '$_temp0';
  }

  @override
  String aiDeleteToastErrorTitle(String name) {
    return 'Couldn\'t delete $name';
  }

  @override
  String get aiDeleteToastModelTitle => 'Model deleted';

  @override
  String get aiDeleteToastProfileTitle => 'Profile deleted';

  @override
  String get aiDeleteToastPromptTitle => 'Prompt deleted';

  @override
  String get aiDeleteToastProviderTitle => 'Provider deleted';

  @override
  String get aiDeleteToastSkillTitle => 'Skill deleted';

  @override
  String get aiDeleteToastUndoAction => 'Undo';

  @override
  String get aiFormCancel => 'Cancel';

  @override
  String get aiFormFixErrors => 'Please fix errors before saving';

  @override
  String get aiFormNoChanges => 'No unsaved changes';

  @override
  String get aiImageAnalysisPickerDefaultBadge => 'Default';

  @override
  String get aiImageAnalysisPickerTitle => 'Pick an image analysis model';

  @override
  String get aiImageGenerationPickerTitle => 'Pick an image generation model';

  @override
  String get aiImpactBreakdownBoth => 'Both';

  @override
  String get aiImpactBreakdownCategory => 'By category';

  @override
  String get aiImpactBreakdownModel => 'By model';

  @override
  String get aiImpactCategoryTitle => 'Category breakdown';

  @override
  String get aiImpactChartHint =>
      'Tap a bar to scope calls · tap a series to isolate';

  @override
  String get aiImpactChartShareCaption => 'Composition over time';

  @override
  String get aiImpactChartShareSegment => 'Share';

  @override
  String aiImpactChartTitle(String metric) {
    return '$metric by category';
  }

  @override
  String aiImpactChartTitleModel(String metric) {
    return '$metric by model';
  }

  @override
  String get aiImpactCoverageNote =>
      'Energy, CO₂e and cost are measured for cloud models only.';

  @override
  String get aiImpactEmptyBody =>
      'AI calls from your tasks and agents will show up here.';

  @override
  String get aiImpactEmptyTitle => 'No AI usage in this range';

  @override
  String get aiImpactKpiCarbon => 'CO₂E';

  @override
  String get aiImpactKpiCost => 'COST';

  @override
  String aiImpactKpiDeltaBaseline(String period) {
    return 'vs $period';
  }

  @override
  String get aiImpactKpiEnergy => 'ENERGY';

  @override
  String get aiImpactKpiRequests => 'REQUESTS';

  @override
  String get aiImpactKpiTokens => 'TOKENS';

  @override
  String get aiImpactLedgerClearFilter => 'Show all';

  @override
  String get aiImpactLoadError => 'Couldn\'t load AI impact data';

  @override
  String get aiImpactLocationColumn => 'LOCATION';

  @override
  String get aiImpactLocationTitle => 'Impact by location';

  @override
  String get aiImpactLocationUnknown => 'Unknown';

  @override
  String get aiImpactMetricCarbon => 'CO₂e';

  @override
  String get aiImpactMetricCost => 'Cost';

  @override
  String get aiImpactMetricEnergy => 'Energy';

  @override
  String get aiImpactMetricRequests => 'Requests';

  @override
  String get aiImpactMetricTokens => 'Tokens';

  @override
  String aiImpactModelCallsLabel(String count) {
    return '$count calls';
  }

  @override
  String get aiImpactModelColumn => 'MODEL';

  @override
  String get aiImpactModelCostHeavy => 'cost-heavy';

  @override
  String get aiImpactModelCoverageNote =>
      'Local models are excluded from this chart.';

  @override
  String get aiImpactModelOther => 'Other models';

  @override
  String aiImpactModelRatePerMillion(String cost) {
    return '$cost/1M tok';
  }

  @override
  String get aiImpactModelTitle => 'Model breakdown';

  @override
  String get aiImpactModelUnknown => 'Unknown model';

  @override
  String get aiImpactRenewableColumn => 'RENEWABLE';

  @override
  String get aiImpactTitle => 'AI Impact';

  @override
  String get aiInferenceErrorAuthenticationTitle => 'Authentication Failed';

  @override
  String get aiInferenceErrorConnectionFailedTitle => 'Connection Failed';

  @override
  String get aiInferenceErrorInvalidRequestTitle => 'Invalid Request';

  @override
  String get aiInferenceErrorOutOfCreditSuggestion =>
      'Top up your account with this provider, or pick a model from another provider in Settings.';

  @override
  String get aiInferenceErrorOutOfCreditTitle => 'Out of credit';

  @override
  String get aiInferenceErrorRateLimitTitle => 'Rate Limit Exceeded';

  @override
  String get aiInferenceErrorRetryButton => 'Try Again';

  @override
  String get aiInferenceErrorServerTitle => 'Server Error';

  @override
  String get aiInferenceErrorSuggestionsTitle => 'Suggestions:';

  @override
  String get aiInferenceErrorTimeoutTitle => 'Request Timed Out';

  @override
  String get aiInferenceErrorUnknownTitle => 'Error';

  @override
  String get aiInternalsTitle => 'Agent details';

  @override
  String get aiModelCardDeleteTooltip => 'Delete model';

  @override
  String get aiModelPickerByProviderLabel => 'Choose a provider';

  @override
  String get aiModelPickerCurrentDefaultLabel => 'Current default';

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
  String get aiModelWatchBannerCta => 'Review models';

  @override
  String aiModelWatchBannerHeadline(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$provider has $count new models',
      one: '$provider has a new model',
    );
    return '$_temp0';
  }

  @override
  String aiModelWatchBannerMoreModels(int count, String models) {
    return '$models and $count more';
  }

  @override
  String aiModelWatchBannerSemanticLabel(String providerName) {
    return 'New models banner for $providerName';
  }

  @override
  String get aiModelWatchMarkSeenButton => 'Mark as seen';

  @override
  String get aiModelWatchNewBadge => 'New';

  @override
  String aiModelWatchNewModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new models',
      one: '1 new model',
    );
    return '$_temp0';
  }

  @override
  String get aiModelWatchToggleSubtitle =>
      'Lotti looks at this provider\'s model list every few hours and tells you when a model appears that was not there before.';

  @override
  String get aiModelWatchToggleTitle => 'Tell me about new models';

  @override
  String get aiOllamaInstallButton => 'Install';

  @override
  String get aiOllamaInstallCommandHint =>
      'To install it, run this command in your terminal:';

  @override
  String get aiOllamaInstallDiskFull =>
      'The disk is full. Free up some space and try again.';

  @override
  String aiOllamaInstallFailed(String error) {
    return 'Installation failed: $error';
  }

  @override
  String get aiOllamaInstallGeneric =>
      'Something went wrong. Check your Ollama installation and try again.';

  @override
  String get aiOllamaInstalling => 'Installing model…';

  @override
  String get aiOllamaInstallModelNotFound =>
      'The model wasn’t found in the Ollama library.';

  @override
  String get aiOllamaInstallQuestion => 'Install it now from Lotti?';

  @override
  String get aiOllamaInstallServerUnreachable =>
      'The Ollama server can’t be reached. Is it running?';

  @override
  String aiOllamaInstallStartFailed(int status) {
    return 'Ollama couldn’t start the download (HTTP $status).';
  }

  @override
  String get aiOllamaInstallTimedOut =>
      'The download took too long. Check your connection and try again.';

  @override
  String aiOllamaModelInstalledSuccessfully(String modelName) {
    return 'Model \"$modelName\" installed successfully!';
  }

  @override
  String aiOllamaModelNotInstalledMessage(String model) {
    return 'The model \"$model\" isn’t installed.';
  }

  @override
  String get aiOllamaModelNotInstalledTitle => 'Model not installed';

  @override
  String get aiOllamaProviderMissing =>
      'No Ollama provider is set up. Add one in settings.';

  @override
  String get aiPickProviderBadgeDesktopOnly => 'DESKTOP ONLY';

  @override
  String get aiPickProviderBadgeNew => 'NEW';

  @override
  String get aiPickProviderBadgeRecommended => 'RECOMMENDED';

  @override
  String get aiPickProviderContinueButton => 'Continue';

  @override
  String get aiPickProviderDontShowAgainButton => 'Don\'t show again';

  @override
  String get aiPickProviderFooterHint =>
      'You can add more providers later in Settings → AI. Your API key is stored locally.';

  @override
  String get aiPickProviderModalTitle => 'Set up AI features';

  @override
  String get aiPickProviderSubtitle =>
      'Pick a provider to get started. We\'ll set up models and a starting profile automatically.';

  @override
  String get aiProfileCardInUseBadge => 'In use';

  @override
  String get aiProfileModelPickerSearchHint => 'Search models…';

  @override
  String get aiProfileSlotModelMissing => 'missing';

  @override
  String get aiProviderAlibabaName => 'Alibaba Cloud (Qwen)';

  @override
  String get aiProviderAnthropicName => 'Anthropic Claude';

  @override
  String get aiProviderCardDraftBadge => 'DRAFT';

  @override
  String get aiProviderCardFixButton => 'Fix';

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
      other: '$count models · last used $lastUsed',
      one: '1 model · last used $lastUsed',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardOllamaHint => 'Make sure Ollama is running';

  @override
  String aiProviderCardStatusConnected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Connected · $count models',
      one: 'Connected · 1 model',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderCardStatusConnectedShort => 'Connected';

  @override
  String get aiProviderCardStatusInvalidKey => 'Invalid key';

  @override
  String get aiProviderCardStatusOffline =>
      'Offline · Make sure Ollama is running';

  @override
  String get aiProviderCardStatusOfflineShort => 'Offline';

  @override
  String get aiProviderConnectBackToProviders => 'Back to providers';

  @override
  String get aiProviderConnectBreadcrumbAdd => 'Add provider';

  @override
  String get aiProviderConnectFieldBaseUrlHint =>
      'Leave blank to use the official endpoint';

  @override
  String get aiProviderConnectFieldBaseUrlLabelOptional =>
      'Base URL (optional)';

  @override
  String get aiProviderConnectFieldBaseUrlPlaceholder =>
      'https://api.example.com';

  @override
  String get aiProviderConnectFieldDisplayNameHint =>
      'Shown in your provider list';

  @override
  String get aiProviderConnectionCheckingLabel =>
      'Checking key, listing available models…';

  @override
  String aiProviderConnectionFailedBadResponseDetail(String type) {
    return 'Unexpected response shape: $type';
  }

  @override
  String aiProviderConnectionFailedHttpDetail(int status, String message) {
    return 'HTTP $status · $message';
  }

  @override
  String get aiProviderConnectionFailedInvalidBaseUrlDetail =>
      'Base URL must include http(s) scheme and host (e.g. https://api.example.com)';

  @override
  String aiProviderConnectionFailedNetworkDetail(String message) {
    return '$message';
  }

  @override
  String get aiProviderConnectionFailedTimeoutDetail => 'Request timed out';

  @override
  String aiProviderConnectionFailedTitle(String providerName) {
    return 'Couldn\'t reach $providerName. Check the key or your network.';
  }

  @override
  String get aiProviderConnectionRetestButton => 'Re-test';

  @override
  String get aiProviderConnectionRetryButton => 'Retry';

  @override
  String aiProviderConnectionVerifiedSubtitle(int count, int ms) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count models available on your account · responded in ${ms}ms',
      one: '1 model available on your account · responded in ${ms}ms',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderConnectionVerifiedTitle => 'Connection verified';

  @override
  String aiProviderConnectKeyHelperLink(String url) {
    return 'Get a key at $url';
  }

  @override
  String get aiProviderConnectKeyHiddenLabel => 'Hidden';

  @override
  String get aiProviderConnectKeyPrivacyHint =>
      'Your API key never leaves your device.';

  @override
  String aiProviderConnectPageTitle(String providerName) {
    return 'Connect $providerName';
  }

  @override
  String get aiProviderConnectSaveAndContinue => 'Save & continue';

  @override
  String get aiProviderConnectSaveAsDraft => 'Save as draft';

  @override
  String get aiProviderConnectSavedAsDraftToast => 'Saved as draft';

  @override
  String get aiProviderConnectStepChoose => 'Choose provider';

  @override
  String get aiProviderConnectStepConnect => 'Connect';

  @override
  String get aiProviderConnectStepReview => 'Review';

  @override
  String get aiProviderDetailAddModelButton => 'Add model';

  @override
  String get aiProviderDetailApiKeyLabel => 'API key';

  @override
  String get aiProviderDetailBackTooltip => 'Back';

  @override
  String get aiProviderDetailBaseUrlLabel => 'Base URL';

  @override
  String get aiProviderDetailConnectionTitle => 'Connection';

  @override
  String get aiProviderDetailDangerZoneTitle => 'Danger zone';

  @override
  String get aiProviderDetailDisplayNameLabel => 'Display name';

  @override
  String get aiProviderDetailEditButton => 'Edit';

  @override
  String get aiProviderDetailEditTooltip => 'Edit provider';

  @override
  String get aiProviderDetailLoadError =>
      'Could not load this provider. Try again from the AI Settings list.';

  @override
  String get aiProviderDetailMissingMessage =>
      'This provider is no longer available.';

  @override
  String aiProviderDetailModelsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Models · $count',
      one: 'Models · 1',
      zero: 'Models',
    );
    return '$_temp0';
  }

  @override
  String get aiProviderDetailNoModelsMessage =>
      'No models yet. Add one to start using this provider.';

  @override
  String get aiProviderDetailPageTitle => 'Provider details';

  @override
  String get aiProviderDetailProfilesUsingTitle =>
      'Profiles using this provider';

  @override
  String get aiProviderDetailRemoveButton => 'Remove provider';

  @override
  String get aiProviderDetailRemoveDescription =>
      'Deletes the provider and every model that depends on it. This cannot be undone.';

  @override
  String get aiProviderDetailRemoveTitle => 'Remove this provider';

  @override
  String get aiProviderDetailValueUnset => 'Not set';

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
  String get aiProviderOmlxName => 'oMLX (local)';

  @override
  String get aiProviderOpenAiName => 'OpenAI';

  @override
  String get aiProviderOpenRouterName => 'OpenRouter';

  @override
  String get aiProviderSherpaName => 'sherpa-onnx (on device)';

  @override
  String get aiProviderTaglineAlibaba =>
      'Qwen models · multimodal · long context';

  @override
  String get aiProviderTaglineAnthropic => 'Claude family · long context';

  @override
  String get aiProviderTaglineElevenLabs => 'Natural voices for reading aloud';

  @override
  String get aiProviderTaglineGemini => 'Multimodal · audio transcription';

  @override
  String get aiProviderTaglineMelious =>
      'EU-hosted · dynamic catalog · eco routing';

  @override
  String get aiProviderTaglineOllama => 'Runs locally · no cloud calls';

  @override
  String get aiProviderTaglineOmlx => 'Local MLX inference · OpenAI-compatible';

  @override
  String get aiProviderTaglineOpenAi => 'GPT family · vision + reasoning';

  @override
  String get aiProviderTinyAsrName => 'TinyASR (on device)';

  @override
  String get aiProviderUnknownName => 'AI provider';

  @override
  String get aiProviderVoxtralName => 'Voxtral (local)';

  @override
  String get aiProviderWhisperName => 'Whisper (local)';

  @override
  String get aiResponseDeleteCancel => 'Cancel';

  @override
  String get aiResponseDeleteConfirm => 'Delete';

  @override
  String get aiResponseDeleteError =>
      'Failed to delete AI response. Please try again.';

  @override
  String get aiResponseDeleteTitle => 'Delete AI Response';

  @override
  String get aiResponseDeleteWarning =>
      'Are you sure you want to delete this AI response? This cannot be undone.';

  @override
  String get aiResponseShowLess => 'Show less';

  @override
  String get aiResponseShowMore => 'Show more';

  @override
  String get aiRunningActivityOpenProgress => 'Show AI progress';

  @override
  String get aiRunningAnalyzingImage => 'Analyzing image';

  @override
  String get aiRunningGeneratingImage => 'Generating image';

  @override
  String get aiRunningSummarizingRecording => 'Summarizing recording';

  @override
  String get aiRunningTranscribingAudio => 'Transcribing audio';

  @override
  String get aiRunningWorking => 'AI is working';

  @override
  String get aiRunningWritingPrompt => 'Writing a prompt';

  @override
  String get aiSettingsAddedLabel => 'Added';

  @override
  String get aiSettingsAddModelButton => 'Add model';

  @override
  String get aiSettingsAddModelErrorDescription =>
      'Something went wrong while adding the model. Please try again.';

  @override
  String get aiSettingsAddModelErrorTitle => 'Couldn\'t add model';

  @override
  String get aiSettingsAddModelTooltip => 'Add this model to your provider';

  @override
  String get aiSettingsAddProfileButton => 'Add Profile';

  @override
  String get aiSettingsAddProviderButton => 'Add provider';

  @override
  String get aiSettingsAddSkillButton => 'Add writing skill';

  @override
  String get aiSettingsAgentWakeConcurrencyDescription =>
      'Choose how many different agents can run inference at once. Higher values respond faster but use more provider and device capacity.';

  @override
  String get aiSettingsAgentWakeConcurrencyLabel => 'Concurrent agent wakes';

  @override
  String get aiSettingsClearAllFiltersTooltip => 'Clear all filters';

  @override
  String get aiSettingsClearFiltersButton => 'Clear';

  @override
  String get aiSettingsCounterModels => 'Models';

  @override
  String get aiSettingsCounterProfiles => 'Profiles';

  @override
  String get aiSettingsCounterProviders => 'Providers';

  @override
  String get aiSettingsDefaultProfileDescription =>
      'Fallback for agents without a configured inference route on this device.';

  @override
  String get aiSettingsDefaultWakeCadenceDescription =>
      'How often task assistants update on their own when neither the task nor its category sets it. “At most hourly” still updates right away after a recording, a stopped timer or a task marked done, and within a minute of an image.';

  @override
  String get aiSettingsEmptyDescription =>
      'Add one to unlock transcription, image recognition, image generation, and semantic search.';

  @override
  String get aiSettingsEmptyTitle => 'No providers yet';

  @override
  String aiSettingsFilterByCapabilityTooltip(String capability) {
    return 'Filter by $capability capability';
  }

  @override
  String aiSettingsFilterByProviderTooltip(String provider) {
    return 'Filter by $provider';
  }

  @override
  String get aiSettingsFilterByReasoningTooltip =>
      'Filter by reasoning capability';

  @override
  String get aiSettingsFtueBannerDescription =>
      'Takes about a minute. Lotti will set up models and a starting profile for you.';

  @override
  String get aiSettingsFtueBannerStartButton => 'Start setup';

  @override
  String get aiSettingsFtueBannerTitle => 'Add your first AI provider';

  @override
  String get aiSettingsModalityAudio => 'Audio';

  @override
  String get aiSettingsModalityText => 'Text';

  @override
  String get aiSettingsModalityVision => 'Vision';

  @override
  String get aiSettingsNoDefaultProfile => 'No default profile';

  @override
  String get aiSettingsNoModelsConfigured => 'No AI models configured';

  @override
  String get aiSettingsNoProvidersConfigured => 'No AI providers configured';

  @override
  String get aiSettingsPageLead =>
      'Configure AI providers, the models Lotti can call, and the inference profiles that decide which model handles which task.';

  @override
  String get aiSettingsPageTitle => 'AI Settings';

  @override
  String get aiSettingsReasoningLabel => 'Reasoning';

  @override
  String get aiSettingsRemoveModelTooltip =>
      'Remove this model from your provider';

  @override
  String get aiSettingsSearchHint => 'Search AI settings';

  @override
  String get aiSettingsSearchHintShort => 'Search';

  @override
  String get aiSettingsTabModels => 'Models';

  @override
  String get aiSettingsTabProfiles => 'Profiles';

  @override
  String get aiSettingsTabProviders => 'Providers';

  @override
  String get aiSettingsTabSkills => 'Writing skills';

  @override
  String get aiSetupPreviewAcceptButton => 'Accept & finish';

  @override
  String get aiSetupPreviewAlreadyAddedSectionLabel => 'Already added';

  @override
  String aiSetupPreviewCategoryFooter(String categoryName) {
    return 'Set up a test category $categoryName to try it out.';
  }

  @override
  String aiSetupPreviewConnectedHeader(String providerName) {
    return '$providerName connected';
  }

  @override
  String get aiSetupPreviewCustomizeButton => 'Customize';

  @override
  String get aiSetupPreviewLead =>
      'Review what Lotti will add. Uncheck anything you don\'t want; you can always set it up later by hand.';

  @override
  String get aiSetupPreviewLiveBadge => 'Live';

  @override
  String aiSetupPreviewModalTitle(String providerName) {
    return '$providerName setup';
  }

  @override
  String get aiSetupPreviewModelsSectionLabel => 'Models';

  @override
  String get aiSetupPreviewProfileSectionLabel => 'Inference profile';

  @override
  String get aiSetupPreviewProfileSetActiveBadge => 'Set active';

  @override
  String aiSetupResultBulletCategoryCreated(String categoryName) {
    return 'Set up a test category $categoryName to try it out';
  }

  @override
  String aiSetupResultBulletCategoryReused(String categoryName) {
    return 'Reusing existing test category $categoryName';
  }

  @override
  String aiSetupResultBulletModels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Configured $count models',
      one: 'Configured 1 model',
    );
    return '$_temp0';
  }

  @override
  String aiSetupResultBulletProfile(String profileName) {
    return 'Created inference profile $profileName';
  }

  @override
  String aiSetupResultErrorsHeader(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count issues',
      one: '1 issue',
    );
    return '$_temp0 during setup';
  }

  @override
  String aiSetupResultHeader(String providerName) {
    return '$providerName is connected';
  }

  @override
  String aiSetupResultKnownModelsMissing(String providerName) {
    return 'Failed to find required $providerName model configurations';
  }

  @override
  String get aiSetupResultLead =>
      'We set things up for you. AI features are ready to use in your journal.';

  @override
  String aiSetupResultModalTitle(String providerName) {
    return '$providerName ready';
  }

  @override
  String get aiSetupResultStartUsingButton => 'Start using AI';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Creates optimized models, prompts, and a test category';

  @override
  String aiSetupWizardDescription(String providerName) {
    return 'Set up or refresh models, prompts, and test category for $providerName';
  }

  @override
  String get aiSetupWizardRunButton => 'Run Setup';

  @override
  String get aiSetupWizardRunLabel => 'Run Setup Wizard';

  @override
  String get aiSetupWizardRunningButton => 'Running...';

  @override
  String get aiSetupWizardSafeToRunMultiple =>
      'Safe to run multiple times - existing items will be kept';

  @override
  String get aiSetupWizardTitle => 'AI Setup Wizard';

  @override
  String get aiSkillNoProfileConfigured =>
      'No AI profile is set up for this entry, so nothing could run.';

  @override
  String get aiSummaryLoadFailed => 'Couldn\'t load this task\'s agent';

  @override
  String get aiSummaryPlayTooltip => 'Play summary';

  @override
  String get aiSummaryPreparingTooltip => 'Preparing audio';

  @override
  String get aiSummaryRetry => 'Try again';

  @override
  String get aiSummarySpeakTooltip => 'Read summary aloud locally';

  @override
  String get aiSummaryStopTooltip => 'Stop';

  @override
  String get aiSummaryThinkingLabel => 'Thinking…';

  @override
  String get aiSummaryTtsUnavailable => 'Text-to-speech isn\'t available';

  @override
  String get aiTaskSummaryTitle => 'AI Task Summary';

  @override
  String get aiTranscriptionNoModelConfigured =>
      'No speech-to-text model is set up yet, so this recording could not be transcribed. Add one under AI settings, then tap Retry.';

  @override
  String get aiTranscriptionPickerDefaultBadge => 'Default';

  @override
  String get aiTranscriptionPickerTitle => 'Pick a transcription model';

  @override
  String get apiKeyAddPageTitle => 'Add Provider';

  @override
  String get apiKeyAuthenticationDescription => 'Secure your API connection';

  @override
  String get apiKeyAuthenticationTitle => 'Authentication';

  @override
  String get apiKeyAvailableModelsDescription =>
      'Quick-add preconfigured models for this provider';

  @override
  String get apiKeyAvailableModelsTitle => 'Available Models';

  @override
  String get apiKeyBaseUrlLabel => 'Base URL';

  @override
  String get apiKeyDisplayNameHint => 'Enter a friendly name';

  @override
  String get apiKeyDisplayNameLabel => 'Display Name';

  @override
  String get apiKeyDynamicModelsDescription =>
      'Search this provider\'s live model catalog and add any model';

  @override
  String get apiKeyEditGoBackButton => 'Go Back';

  @override
  String get apiKeyEditLoadError => 'Failed to load API key configuration';

  @override
  String get apiKeyEditLoadErrorRetry => 'Please try again or contact support';

  @override
  String get apiKeyEditPageTitle => 'Edit Provider';

  @override
  String get apiKeyHideTooltip => 'Hide API Key';

  @override
  String get apiKeyInputHint => 'Enter your API key';

  @override
  String get apiKeyInputLabel => 'API Key';

  @override
  String apiKeyKnownModelInputLabel(String modalities) {
    return 'In: $modalities';
  }

  @override
  String apiKeyKnownModelOutputLabel(String modalities) {
    return 'Out: $modalities';
  }

  @override
  String get apiKeyProviderConfigDescription =>
      'Configure your AI inference provider settings';

  @override
  String get apiKeyProviderConfigTitle => 'Provider Configuration';

  @override
  String get apiKeyProviderTypeHint => 'Select a provider type';

  @override
  String get apiKeyProviderTypeLabel => 'Provider Type';

  @override
  String get apiKeyShowTooltip => 'Show API Key';

  @override
  String get appClosingMessage => 'Saving everything. Please stand by.';

  @override
  String get appClosingTitle => 'Closing Lotti…';

  @override
  String get audioPlayerPause => 'Pause audio';

  @override
  String get audioPlayerPlay => 'Play audio';

  @override
  String audioPlayerPosition(String current, String total) {
    return '$current of $total';
  }

  @override
  String get audioPlayerSeekHint =>
      'Swipe up or down to seek; tap or drag to scrub.';

  @override
  String audioPlayerSpeed(String speed) {
    return 'Playback speed, $speed';
  }

  @override
  String get audioPlayerTimeline => 'Audio timeline';

  @override
  String get audioPlayerWaveform => 'Audio waveform';

  @override
  String get audioRecordingDiscardDialogBody =>
      'This recording will be deleted. No audio entry, transcript, or task summary will be created.';

  @override
  String get audioRecordingDiscardDialogCancel => 'Keep recording';

  @override
  String get audioRecordingDiscardDialogConfirm => 'Discard';

  @override
  String get audioRecordingDiscardDialogTitle => 'Discard recording?';

  @override
  String get audioRecordingLive => 'Recording started';

  @override
  String get audioRecordingPause => 'Pause';

  @override
  String get audioRecordingResume => 'Resume';

  @override
  String get audioRecordings => 'Audio Recordings';

  @override
  String get audioRecordingStop => 'Stop';

  @override
  String get avatarCropHint => 'Drag to move · pinch to zoom';

  @override
  String get avatarCropPreviewLabel => 'How it will look on the list';

  @override
  String get avatarCropTitle => 'Choose the face';

  @override
  String get avatarCropUse => 'Use photo';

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
  String get backfillAdvancedRecoveryTitle => 'Advanced recovery';

  @override
  String get backfillAskPeersConfirmAccept => 'Ask peers';

  @override
  String backfillAskPeersConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This flips all $count unresolvable sequence-log entries back to missing so the normal backfill sweep re-asks peers. Peers who still have the payload will respond; truly unrecoverable entries will retire again after the 7-day amnesty window.',
      one: 'This flips 1 unresolvable sequence-log entry back to missing so the normal backfill sweep re-asks peers. Peers who still have the payload will respond; truly unrecoverable entries will retire again after the 7-day amnesty window.',
    );
    return '$_temp0';
  }

  @override
  String get backfillAskPeersConfirmTitle =>
      'Ask peers again for unresolvable entries?';

  @override
  String get backfillAskPeersDescription =>
      'Flip every unresolvable sequence-log entry back to missing and let the normal backfill sweep re-ask peers.';

  @override
  String get backfillAskPeersProcessing => 'Reopening…';

  @override
  String get backfillAskPeersTitle => 'Ask peers for unresolvable';

  @override
  String backfillAskPeersTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ask peers for $count entries',
      one: 'Ask peers for 1 entry',
    );
    return '$_temp0';
  }

  @override
  String get backfillCatchUpDescription =>
      'Pull recent missing entries from peers right now.';

  @override
  String get backfillClocksDescription =>
      'Add a vector clock to settings definitions (categories, labels, habits, dashboards, measurables and dictionary terms), entry links, agent entities and agent links that were saved without one, so your other devices can order and receive them. Running it on one device is enough.';

  @override
  String get backfillClocksFailed => 'Could not repair vector clocks';

  @override
  String get backfillClocksTitle => 'Vector clocks';

  @override
  String get backfillClocksTrigger => 'Repair vector clocks';

  @override
  String backfillDevicesMeta(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count device IDs',
      one: '1 device ID',
    );
    return '$_temp0';
  }

  @override
  String get backfillManualDescription =>
      'Request all missing entries regardless of age. Use this to recover older sync gaps.';

  @override
  String get backfillManualProcessing => 'Processing...';

  @override
  String get backfillManualTitle => 'Manual Backfill';

  @override
  String get backfillManualTrigger => 'Request Missing Entries';

  @override
  String get backfillRecordsAgentEntities => 'Agent entities';

  @override
  String get backfillRecordsAgentLinks => 'Agent links';

  @override
  String get backfillRecordsAiConfigs => 'AI settings';

  @override
  String get backfillRecordsConsumptionEvents => 'AI usage events';

  @override
  String get backfillRecordsDefinitions => 'Settings definitions';

  @override
  String get backfillRecordsEmbeddingVectors => 'Embeddings';

  @override
  String get backfillRecordsEmbeddingVectorsHeld => 'Embeddings waiting';

  @override
  String get backfillRecordsEntryLinks => 'Entry links';

  @override
  String get backfillRecordsHint =>
      'Deletions included. Devices that are in sync show the same numbers here; tracked counters can differ between them.';

  @override
  String get backfillRecordsJournal => 'Journal entries';

  @override
  String get backfillRecordsNotifications => 'Notifications';

  @override
  String get backfillRecordsTitle => 'Records on this device';

  @override
  String get backfillReRequestDescription =>
      'Re-request entries that were requested but never received. Use this when responses are stuck.';

  @override
  String get backfillReRequestProcessing => 'Re-requesting...';

  @override
  String get backfillReRequestTitle => 'Re-Request Pending';

  @override
  String get backfillReRequestTrigger => 'Re-Request Pending Entries';

  @override
  String get backfillResetUnresolvableDescription =>
      'Reset entries marked as unresolvable back to missing so they can be re-requested. Use after sequence log repopulation.';

  @override
  String get backfillResetUnresolvableProcessing => 'Resetting...';

  @override
  String get backfillResetUnresolvableTitle => 'Reset Unresolvable';

  @override
  String get backfillResetUnresolvableTrigger => 'Reset Unresolvable Entries';

  @override
  String get backfillRetireStuckConfirmAccept => 'Retire now';

  @override
  String backfillRetireStuckConfirmContent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This marks $count currently-open (missing or requested) sequence-log entries as unresolvable. Use this to unblock the watermark when entries have been stuck for a while without the 7-day amnesty window having passed. Entries can still be resurrected if their payload later arrives on disk with a valid vector clock.',
      one: 'This marks 1 currently-open (missing or requested) sequence-log entry as unresolvable. Use this to unblock the watermark when entries have been stuck for a while without the 7-day amnesty window having passed. Entries can still be resurrected if their payload later arrives on disk with a valid vector clock.',
    );
    return '$_temp0';
  }

  @override
  String get backfillRetireStuckConfirmTitle => 'Retire stuck entries now?';

  @override
  String get backfillRetireStuckDescription =>
      'Force every currently-open missing or requested sequence-log entry to unresolvable. Skips the 7-day amnesty — use only for stuck rows blocking the watermark.';

  @override
  String get backfillRetireStuckProcessing => 'Retiring…';

  @override
  String get backfillRetireStuckTitle => 'Retire stuck entries';

  @override
  String backfillRetireStuckTrigger(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Retire $count stuck entries',
      one: 'Retire 1 stuck entry',
    );
    return '$_temp0';
  }

  @override
  String get backfillStatsBackfilled => 'Backfilled';

  @override
  String get backfillStatsBurned => 'Burned';

  @override
  String get backfillStatsByDevice => 'Tracked counters by device';

  @override
  String get backfillStatsDeleted => 'Deleted';

  @override
  String get backfillStatsMissing => 'Missing';

  @override
  String get backfillStatsNoData => 'No sync data available';

  @override
  String get backfillStatsReceived => 'Received';

  @override
  String get backfillStatsRefresh => 'Refresh stats';

  @override
  String get backfillStatsRequested => 'Requested';

  @override
  String get backfillStatsSkipped => 'Skipped';

  @override
  String backfillStatsThisDevice(String name) {
    return '$name (this device)';
  }

  @override
  String get backfillStatsTitle => 'Sync statistics';

  @override
  String get backfillStatsTrackedCounters => 'Tracked counters';

  @override
  String get backfillStatsUnresolvable => 'Unresolvable';

  @override
  String get backfillStatusInboundQueue => 'Inbound queue';

  @override
  String get backfillStatusMissing => 'Missing';

  @override
  String get backfillToggleDescription =>
      'Requests missing entries from the last 24 hours.';

  @override
  String get backfillToggleTitle => 'Automatic backfill';

  @override
  String get basicSettings => 'Basic settings';

  @override
  String get calendarHasPlanLabel => 'Has plan';

  @override
  String get calendarTodayLabel => 'Today';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get categoryActiveDescription =>
      'Inactive categories won\'t appear in selection lists';

  @override
  String get categoryActiveSwitchDescription => 'Selectable for new entries';

  @override
  String get categoryAgentWakeCadenceDescription =>
      'Used by every task in this category that has no cadence of its own, including existing tasks.';

  @override
  String get categoryAiDefaultsDescription =>
      'Set default AI profile and agent template for new tasks in this category';

  @override
  String get categoryAiDefaultsTitle => 'AI defaults';

  @override
  String get categoryAutomaticAgentWakesDescription =>
      'Let the assistant in this category update itself when a task changes. Applies to new tasks; existing ones keep their own setting.';

  @override
  String get categoryAutomaticAgentWakesLabel =>
      'Wake the assistant automatically';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Transcribe new audio, analyze new images, summarize pull requests and describe documents you edit in this category automatically';

  @override
  String get categoryAutomaticInferenceLabel => 'Automatic inference';

  @override
  String get categoryCreationError =>
      'Failed to create category. Please try again.';

  @override
  String get categoryCrumbMovedOut => 'No category';

  @override
  String categoryCrumbMovedTo(String category) {
    return 'Now in $category';
  }

  @override
  String get categoryDayPlanDescription =>
      'Make this category available for selection in the day plan';

  @override
  String get categoryDayPlanLabel => 'Day planning';

  @override
  String get categoryDefaultEventTemplateHint => 'Select a template';

  @override
  String get categoryDefaultEventTemplateLabel =>
      'Default event agent template';

  @override
  String get categoryDefaultLanguageDescription =>
      'Set a default language for tasks in this category';

  @override
  String get categoryDefaultProfileHint => 'Select a profile';

  @override
  String get categoryDefaultTemplateHint => 'Select a template';

  @override
  String get categoryDefaultTemplateLabel => 'Default agent template';

  @override
  String get categoryDeleteConfirm => 'Yes, delete this category';

  @override
  String get categoryDeleteConfirmation =>
      'This action cannot be undone. All entries in this category will remain but will no longer be categorized.';

  @override
  String get categoryDeleteTitle => 'Delete Category?';

  @override
  String get categoryFavoriteBadgeLabel => 'Favorite';

  @override
  String get categoryFavoriteDescription => 'Mark this category as a favorite';

  @override
  String get categoryIconChooseHint => 'Select an icon';

  @override
  String get categoryIconCreateHint => 'Select an icon';

  @override
  String get categoryIconEditHint => 'Select a different icon';

  @override
  String get categoryIconLabel => 'Icon';

  @override
  String get categoryIconPickerTitle => 'Choose icon';

  @override
  String get categoryKnowledgeBriefHint =>
      'Flutter app, repository at github.com/…, run tests with make test, …';

  @override
  String get categoryKnowledgeBriefLabel => 'Category knowledge';

  @override
  String get categoryKnowledgeBriefSectionDescription =>
      'What every AI prompt for tasks in this category should know: what it is, where the code lives, conventions, pitfalls. Goes in word for word.';

  @override
  String get categoryKnowledgeBriefSectionTitle => 'Category knowledge';

  @override
  String get categoryNameRequired => 'Category name is required';

  @override
  String get categoryNotFound => 'Category not found';

  @override
  String get categoryPrivateBadgeLabel => 'Private';

  @override
  String get categoryPrivateDescription =>
      'Only visible when private entries are shown';

  @override
  String get categorySearchPlaceholder => 'Search categories…';

  @override
  String get changeSetCardTitle => 'Proposed changes';

  @override
  String get changeSetConfirmAll => 'Confirm all';

  @override
  String get changeSetConfirmError => 'Failed to apply change';

  @override
  String get changeSetItemConfirmed => 'Change applied';

  @override
  String changeSetItemConfirmedWithWarning(String warning) {
    return 'Applied with warning: $warning';
  }

  @override
  String get changeSetItemRejected => 'Change rejected';

  @override
  String changeSetPendingCount(int count) {
    return '$count pending';
  }

  @override
  String get changeSetSwipeConfirm => 'Confirm';

  @override
  String get changeSetSwipeReject => 'Reject';

  @override
  String get chatInputCancelRealtime => 'Cancel (Esc)';

  @override
  String get chatInputCancelRecording => 'Cancel recording (Esc)';

  @override
  String get chatInputConfigureModel => 'Configure model';

  @override
  String get chatInputFinishRecording => 'Done — read it before sending';

  @override
  String get chatInputHintDefault => 'Ask about your tasks and productivity...';

  @override
  String get chatInputHintSelectModel => 'Select a model to start chatting';

  @override
  String get chatInputKeyboardHint =>
      'Enter sends · Shift+Enter for a new line';

  @override
  String get chatInputListening => 'Listening...';

  @override
  String get chatInputMentionsLabel => 'Suggestions';

  @override
  String get chatInputNoAudioRecorded => 'No audio was recorded. Try again.';

  @override
  String get chatInputPleaseWait => 'Please wait...';

  @override
  String get chatInputProcessing => 'Processing...';

  @override
  String get chatInputRecordingFailed => 'Recording failed. Please try again.';

  @override
  String get chatInputRecordingNoAudioModel =>
      'No transcription model is set up yet. Add an audio-capable model in AI settings.';

  @override
  String get chatInputRecordingNoAudioModelKept =>
      'No transcription model is set up yet. Your recording is saved in the logbook. Add an audio-capable model in AI settings.';

  @override
  String get chatInputRecordingNoMicPermission =>
      'Lotti can\'t use the microphone. Enable microphone access for Lotti in your system settings.';

  @override
  String get chatInputRecordVoice => 'Record voice message';

  @override
  String get chatInputSendTooltip => 'Send message';

  @override
  String get chatInputStopRealtime => 'Stop live transcription';

  @override
  String get chatInputStopTooltip => 'Stop';

  @override
  String get chatInputStopTranscribe => 'Stop and transcribe';

  @override
  String get chatInputTranscriptionFailed =>
      'Transcribing the recording failed. Please try again.';

  @override
  String get chatInputTranscriptionFailedKept =>
      'Transcribing failed. Your recording is saved in the logbook, so nothing is lost.';

  @override
  String get checkInAddNoteHint => 'Add a note…';

  @override
  String get checkInAvoidLabel => 'Better to avoid';

  @override
  String checkInComposerSubtitle(String name, String day) {
    return 'with $name · last spoke $day';
  }

  @override
  String checkInComposerSubtitleNoContact(String name) {
    return 'with $name · no check-in yet';
  }

  @override
  String checkInComposerWithName(String name) {
    return 'with $name';
  }

  @override
  String checkInContextSummary(String type, String time, String duration) {
    return '$type · $time · $duration';
  }

  @override
  String get checkInDeleteConfirmMessage =>
      'Delete this check-in? This cannot be undone.';

  @override
  String get checkInDictateButton => 'Dictate';

  @override
  String get checkInDiscardDraftAudioKeptMessage =>
      'Discard this check-in? The recording stays in the journal.';

  @override
  String get checkInDiscardDraftMessage =>
      'Discard this check-in? Nothing has been saved.';

  @override
  String get checkInDiscardDraftRecordingMessage =>
      'Discard this check-in and the recording? The recording will be deleted.';

  @override
  String get checkInDiscardRecording => 'Discard';

  @override
  String get checkInDiscardRecordingBody =>
      'The audio is deleted. Your check-in stays open.';

  @override
  String get checkInDurationChip => 'Duration';

  @override
  String checkInDurationChipSemantics(String duration) {
    return 'Duration: $duration. Change';
  }

  @override
  String get checkInDurationQuickPickHint =>
      'Tap a length to save it, or spin the wheel.';

  @override
  String checkInDurationSemanticsLabel(String label) {
    return 'Set duration to $label';
  }

  @override
  String get checkInEditTitle => 'Edit check-in';

  @override
  String get checkInErrorCreateFailed =>
      'Could not save the check-in. Please try again.';

  @override
  String get checkInErrorDeleteFailed =>
      'Could not delete the check-in. Please try again.';

  @override
  String get checkInInteractionCall => 'Call';

  @override
  String get checkInInteractionInPerson => 'In person';

  @override
  String get checkInInteractionLabel => 'How did you connect?';

  @override
  String get checkInInteractionMessage => 'Message';

  @override
  String get checkInInteractionOther => 'Other';

  @override
  String get checkInInteractionVideoCall => 'Video call';

  @override
  String get checkInMicrophoneDeniedBody =>
      'Turn it on for Lotti in system settings, then tap Dictate. Nothing was recorded.';

  @override
  String get checkInMicrophoneDeniedCalloutTitle => 'Allow microphone access';

  @override
  String get checkInMoreCaptionFeeling => 'Feeling';

  @override
  String get checkInNarrativeHint =>
      'What did you talk about? One line is enough.';

  @override
  String get checkInNoDuration => 'No duration';

  @override
  String get checkInOpenSettingsButton => 'Open settings';

  @override
  String get checkInPayAttentionLabel => 'Next time, pay attention to';

  @override
  String get checkInPreparingLabel => 'Preparing audio…';

  @override
  String get checkInRecorderBusyBody =>
      'Stop it from the recording indicator first, then try again. Nothing new was recorded.';

  @override
  String get checkInRecorderBusyTitle => 'A recording is already running';

  @override
  String get checkInRecordingFailedBody =>
      'The microphone could not be started. Try again, or type the check-in. Nothing was recorded.';

  @override
  String get checkInRecordingFailedTitle => 'Recording didn\'t start';

  @override
  String get checkInRecordingNotSavedBody =>
      'The recording could not be saved. Try again, or type the check-in.';

  @override
  String get checkInRecordingNotSavedTitle => 'Recording couldn\'t be saved';

  @override
  String get checkInRemoveTake => 'Remove recording';

  @override
  String get checkInRowDetails => 'Topics and next time';

  @override
  String get checkInSaveBlockedEmpty => 'Add a few words to save';

  @override
  String get checkInSaveButton => 'Save check-in';

  @override
  String get checkInSaveShortButton => 'Save';

  @override
  String checkInSaveShortcutHint(String shortcut) {
    return '$shortcut to save';
  }

  @override
  String get checkInSentimentDelightful => 'Delightful';

  @override
  String get checkInSentimentDifficult => 'Difficult';

  @override
  String get checkInSentimentGood => 'Good';

  @override
  String get checkInSentimentLabel => 'How did it feel?';

  @override
  String get checkInSentimentNeutral => 'Neutral';

  @override
  String get checkInSentimentOptional =>
      'Optional. Never filled in by the agent.';

  @override
  String get checkInSentimentStrained => 'Strained';

  @override
  String get checkInSourceCall =>
      'From the call you placed from this page. Everything is editable.';

  @override
  String get checkInSourceDictation =>
      'From what you said in your recording. Everything is editable.';

  @override
  String get checkInSourceMessage =>
      'From the message you sent from this page. Everything is editable.';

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
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get checkInStartedLabel => 'Started';

  @override
  String get checkInStatusPaused => 'Paused';

  @override
  String get checkInStatusRecording => 'Recording';

  @override
  String get checkInTakeRemoved => 'Recording removed';

  @override
  String get checkInTakeWordsFollow => 'You can save now — the words follow.';

  @override
  String checkInTimeChipSemantics(String time) {
    return 'Started: $time. Change';
  }

  @override
  String get checkInTopicsHint => 'Comma-separated, e.g. work, travel';

  @override
  String get checkInTopicsLabel => 'Topics';

  @override
  String get checkInTranscriptionUnavailableTitle =>
      'No transcription model set up';

  @override
  String get checkInTranscriptMissingBody =>
      'Your recording is saved in the journal, even if you cancel this check-in. Try again in a moment.';

  @override
  String get checkInTranscriptUnavailable =>
      'Choose a default inference profile with a transcription model in AI settings, or write your check-in.';

  @override
  String checkInTypeChipSemantics(String type) {
    return 'Interaction: $type. Change';
  }

  @override
  String get checkInTypeInstead => 'Type instead';

  @override
  String checkInWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get checklistAddAnother => 'Add another checklist';

  @override
  String get checklistAddItem => 'Add an item';

  @override
  String checklistAiConfidenceLabel(String level) {
    return 'Confidence: $level';
  }

  @override
  String get checklistAiMarkComplete => 'Mark Complete';

  @override
  String get checklistAiSuggestionBody => 'This item appears to be completed:';

  @override
  String get checklistAiSuggestionTitle => 'AI Suggestion';

  @override
  String checklistAllDoneCount(int count) {
    return 'All $count done';
  }

  @override
  String checklistArchivedCount(int count) {
    return '$count archived';
  }

  @override
  String get checklistCollapseTooltip => 'Collapse';

  @override
  String checklistCompletedShort(int completed, int total) {
    return '$completed/$total done';
  }

  @override
  String get checklistCopied => 'Checklist copied';

  @override
  String get checklistCopyAsText => 'Copy as text';

  @override
  String get checklistDelete => 'Delete checklist?';

  @override
  String get checklistDeleteAction => 'Delete checklist';

  @override
  String checklistDoneCount(int count) {
    return '$count done';
  }

  @override
  String get checklistExpandTooltip => 'Expand';

  @override
  String get checklistExportFailed => 'Export failed';

  @override
  String checklistItemApprovedInChat(String date) {
    return 'Approved by you in chat · $date';
  }

  @override
  String get checklistItemArchived => 'Item archived';

  @override
  String get checklistItemArchiveUndo => 'Undo';

  @override
  String get checklistItemDeleteCancel => 'Cancel';

  @override
  String get checklistItemDeleteConfirm => 'Confirm';

  @override
  String get checklistItemDeleted => 'Item deleted';

  @override
  String get checklistItemDeleteWarning => 'This action cannot be undone.';

  @override
  String get checklistItemHint => 'What needs to be done?';

  @override
  String get checklistItemsReorder => 'Reorder items';

  @override
  String get checklistItemSwipeArchive => 'Archive';

  @override
  String get checklistItemSwipeDelete => 'Delete';

  @override
  String get checklistItemSwipeRestore => 'Restore';

  @override
  String get checklistNothingToExport => 'No items to export';

  @override
  String get checklistRename => 'Rename';

  @override
  String get checklistRenameTitle => 'What is it called?';

  @override
  String get checklistShare => 'Share';

  @override
  String checklistShowAllOpen(int count) {
    return 'Show all $count open items';
  }

  @override
  String get checklistsReorder => 'Reorder checklists';

  @override
  String citationSource(String number) {
    return 'Source $number';
  }

  @override
  String get clearButton => 'Clear';

  @override
  String get colorCustomLabel => 'Custom';

  @override
  String get colorLabel => 'Color';

  @override
  String get commandPaletteGoTo => 'Go to';

  @override
  String get commandPaletteNoResults =>
      'No available commands match your search';

  @override
  String get commandPaletteNothingFound => 'Nothing matches your search';

  @override
  String get commandPaletteSearchEverythingHint =>
      'Search commands, tasks, entries, projects, events and people';

  @override
  String get commandPaletteSearchHint => 'Search commands…';

  @override
  String get commandPaletteSimilarTitles => 'Similar titles';

  @override
  String get commandPaletteTitle => 'Command palette';

  @override
  String get commonError => 'Error';

  @override
  String get commonLoading => 'Loading...';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get companionCardCollapse => 'Collapse';

  @override
  String get companionCardCustomize => 'Customize';

  @override
  String get companionCardDemo => 'Demo size';

  @override
  String get companionCardDockedLabel =>
      'Companion. Change the size, or hide it, from its options.';

  @override
  String get companionCardExpand => 'Expand';

  @override
  String get companionCardHide => 'Hide';

  @override
  String get companionCardLabel =>
      'Companion. Drag to move; change the size from its options.';

  @override
  String get companionCardLarge => 'Large';

  @override
  String get companionCardOptions => 'Companion options';

  @override
  String get companionCardReset => 'Reset position and size';

  @override
  String get companionCardResize => 'Resize';

  @override
  String get companionCardSmall => 'Small';

  @override
  String get companionCardUsualSize => 'Usual size';

  @override
  String get companionSettingsAdvancedLabel => 'Advanced';

  @override
  String get companionSettingsCharacterAunt => 'Aunt';

  @override
  String get companionSettingsCharacterDescription =>
      'Who keeps you company. Each has their own outfits; skin, hair color and sass stay as you set them.';

  @override
  String get companionSettingsCharacterGrandpa => 'Grandpa';

  @override
  String get companionSettingsCharacterLabel => 'Character';

  @override
  String get companionSettingsCharacterLotti => 'Lotti';

  @override
  String get companionSettingsCharacterUncle => 'Uncle';

  @override
  String get companionSettingsEyeColourAmber => 'Amber';

  @override
  String get companionSettingsEyeColourBlue => 'Blue';

  @override
  String get companionSettingsEyeColourBrown => 'Brown';

  @override
  String get companionSettingsEyeColourDarkBrown => 'Dark brown';

  @override
  String get companionSettingsEyeColourGreen => 'Green';

  @override
  String get companionSettingsEyeColourGrey => 'Gray';

  @override
  String get companionSettingsEyeColourHazel => 'Hazel';

  @override
  String get companionSettingsEyeColourLabel => 'Eye color';

  @override
  String get companionSettingsFaceGroup => 'Skin and eyes';

  @override
  String get companionSettingsHairColourAuburn => 'Auburn';

  @override
  String get companionSettingsHairColourBlack => 'Black';

  @override
  String get companionSettingsHairColourBlue => 'Blue';

  @override
  String get companionSettingsHairColourBrown => 'Brown';

  @override
  String get companionSettingsHairColourGrey => 'Gray';

  @override
  String get companionSettingsHairColourLabel => 'Hair color';

  @override
  String get companionSettingsHairColourLavender => 'Lavender';

  @override
  String get companionSettingsHairColourPink => 'Pink';

  @override
  String get companionSettingsHairColourSilver => 'Silver';

  @override
  String get companionSettingsHairColourWhite => 'White';

  @override
  String get companionSettingsHairGroup => 'Hair';

  @override
  String get companionSettingsHairStyleAfro => 'Afro';

  @override
  String get companionSettingsHairStyleBalding => 'Balding';

  @override
  String get companionSettingsHairStyleBob => 'Bob';

  @override
  String get companionSettingsHairStyleBun => 'Bun';

  @override
  String get companionSettingsHairStyleCurls => 'Curls';

  @override
  String get companionSettingsHairStyleLabel => 'Hairstyle';

  @override
  String get companionSettingsHairStyleLocs => 'Locs';

  @override
  String get companionSettingsHairStyleLong => 'Long';

  @override
  String get companionSettingsHairStylePonytail => 'Ponytail';

  @override
  String get companionSettingsHairStyleShort => 'Short';

  @override
  String get companionSettingsHairStyleWaves => 'Waves';

  @override
  String get companionSettingsHearMe => 'Hear me';

  @override
  String get companionSettingsOutfitDescription =>
      'Choose an outfit to keep, or get a fresh one each time you open the app.';

  @override
  String get companionSettingsOutfitEveryday => 'Everyday';

  @override
  String get companionSettingsOutfitFestival => 'Festival';

  @override
  String get companionSettingsOutfitGarden => 'Garden';

  @override
  String get companionSettingsOutfitJazz => 'Jazz';

  @override
  String get companionSettingsOutfitLabel => 'Outfit';

  @override
  String get companionSettingsOutfitLavender => 'Lavender';

  @override
  String get companionSettingsOutfitMarket => 'Market day';

  @override
  String get companionSettingsOutfitNight => 'Night out';

  @override
  String get companionSettingsOutfitRock => 'Rock';

  @override
  String get companionSettingsOutfitSeaside => 'Seaside';

  @override
  String get companionSettingsOutfitSkate => 'Skate park';

  @override
  String get companionSettingsOutfitSnow => 'Snow day';

  @override
  String get companionSettingsOutfitStage => 'Keynote';

  @override
  String get companionSettingsOutfitStudio => 'Studio';

  @override
  String get companionSettingsOutfitSurprise => 'Surprise me';

  @override
  String get companionSettingsOutfitWeekend => 'Weekend';

  @override
  String get companionSettingsOutfitWinter => 'Winter';

  @override
  String get companionSettingsSassCheeky => 'Cheeky';

  @override
  String get companionSettingsSassDescription =>
      'How your companion reacts to what it reads aloud: warm encouragement, cheeky teasing, or full sass, with eye rolls and a look over the glasses.';

  @override
  String get companionSettingsSassLabel => 'Sass';

  @override
  String get companionSettingsSassSassy => 'Sassy';

  @override
  String get companionSettingsSassWarm => 'Warm';

  @override
  String companionSettingsSkinTone(int number) {
    return 'Skin tone $number';
  }

  @override
  String get companionSettingsSkinToneLabel => 'Skin tone';

  @override
  String get companionSettingsSpeakRepliesTitle =>
      'Answer spoken questions aloud';

  @override
  String get companionSettingsTabLook => 'Look';

  @override
  String get companionSettingsTabPersonality => 'Personality';

  @override
  String get companionSettingsVoiceDescription =>
      'Ask something by voice and your companion answers out loud. A typed question always gets a written answer.';

  @override
  String get companionSettingsVoiceLabel => 'Voice';

  @override
  String get completeHabitFailButton => 'Missed';

  @override
  String get completeHabitSkipButton => 'Skip';

  @override
  String get completeHabitSuccessButton => 'Success';

  @override
  String get configFlagDailyOsOnboardingEnabled => 'Daily OS walkthrough';

  @override
  String get configFlagDailyOsOnboardingEnabledDescription =>
      'Guide first-time Daily OS users through a real check-in that turns speech into a task and a day plan.';

  @override
  String get configFlagEnableAiStreaming =>
      'Enable AI streaming for task actions';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Stream AI responses for task-related actions. Turn off to buffer responses and keep the UI smoother.';

  @override
  String get configFlagEnableAiSummaryTts => 'Read aloud';

  @override
  String get configFlagEnableAiSummaryTtsDescription =>
      'Show the speaker buttons on summaries, chat answers and your coach\'s cards, and let your coach speak. Off, the app has no voice.';

  @override
  String get configFlagEnableCompanion => 'Companion';

  @override
  String get configFlagEnableCompanionDescription =>
      'Show a character beside the AI summary who reads it aloud, lips moving with the voice. Needs Read aloud to be on.';

  @override
  String get configFlagEnableDailyOs => 'Enable DailyOS';

  @override
  String get configFlagEnableDailyOsDescription =>
      'Show the DailyOS page in the main navigation.';

  @override
  String get configFlagEnableDashboardsPage => 'Enable Dashboards page';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Show the Dashboards page in the main navigation. View your data and insights in customizable dashboards.';

  @override
  String get configFlagEnableEvents => 'Enable Events';

  @override
  String get configFlagEnableEventsDescription =>
      'Show the Events feature to create, track, and manage events in your journal.';

  @override
  String get configFlagEnableForkHealing => 'Agent fork healing';

  @override
  String get configFlagEnableForkHealingDescription =>
      'Heal divergent agent histories from multi-device use by merging them at the next wake.';

  @override
  String get configFlagEnableFrontAgent => 'Companion chat';

  @override
  String get configFlagEnableFrontAgentDescription =>
      'One place to ask anything: the companion finds the task, goal, project or person agent that knows and brings back its answer. Experimental.';

  @override
  String get configFlagEnableHabitsPage => 'Enable Habits page';

  @override
  String get configFlagEnableHabitsPageDescription =>
      'Show the Habits page in the main navigation. Track and manage your daily habits here.';

  @override
  String get configFlagEnableHomeWidgets => 'Home screen widgets';

  @override
  String get configFlagEnableHomeWidgetsDescription =>
      'Show capture buttons, due tasks and today\'s habits in widgets on the iPhone and iPad home screen.';

  @override
  String get configFlagEnableLogging => 'Enable logging';

  @override
  String get configFlagEnableLoggingDescription =>
      'Enable detailed logging for debugging purposes. This may impact performance.';

  @override
  String get configFlagEnableMatrix => 'Enable Matrix sync';

  @override
  String get configFlagEnableMatrixDescription =>
      'Enable the Matrix integration to sync your entries across devices and with other Matrix users.';

  @override
  String get configFlagEnableNotificationsDescription =>
      'Receive notifications for reminders, updates, and important events.';

  @override
  String get configFlagEnableProjects => 'Enable Projects';

  @override
  String get configFlagEnableProjectsDescription =>
      'Show project management features for organizing tasks into projects.';

  @override
  String get configFlagEnableQueryChat => 'Task chat';

  @override
  String get configFlagEnableQueryChatDescription =>
      'Show chats for tasks, projects and categories.';

  @override
  String get configFlagEnableRelationships => 'Enable People page';

  @override
  String get configFlagEnableRelationshipsDescription =>
      'Show the People tab for nurturing your personal relationships.';

  @override
  String get configFlagEnableSessionRatings => 'Enable Session Ratings';

  @override
  String get configFlagEnableSessionRatingsDescription =>
      'Prompt for a quick session rating when you stop a timer.';

  @override
  String get configFlagEnableTaskDocuments => 'Task documents';

  @override
  String get configFlagEnableTaskDocumentsDescription =>
      'Tasks can hold markdown documents, and the task agent and the task\'s chat write and revise them when you ask. Experimental.';

  @override
  String get configFlagEnableTimeTunnel => 'Time tunnel';

  @override
  String get configFlagEnableTimeTunnelDescription =>
      'Drift back through your last year: projects, trips and people flow past as currents of light. Has its own place in the navigation.';

  @override
  String get configFlagEnableTooltip => 'Enable tooltips';

  @override
  String get configFlagEnableTooltipDescription =>
      'Show helpful tooltips throughout the app to guide you through features.';

  @override
  String get configFlagEnableUnifiedGoals => 'Enable unified Goals page';

  @override
  String get configFlagEnableUnifiedGoalsDescription =>
      'Show the unified Goals page in the main navigation — goals with their habits inside, one surface for both.';

  @override
  String get configFlagEnableVoiceNoteInbox => 'Voice notes in the bell';

  @override
  String get configFlagEnableVoiceNoteInboxDescription =>
      'List voice notes that belong to no task under your notifications, so you can turn them into a task or dismiss them.';

  @override
  String get configFlagEnableWhatsNew => 'Show What\'s New';

  @override
  String get configFlagEnableWhatsNewDescription =>
      'Highlight new features and changes inside the Settings tree.';

  @override
  String get configFlagEnableYearInSpaceDescription =>
      'Fly through your last year in 3D with your companion: a ring for every month, your memories on panes of glass. Opens from Settings.';

  @override
  String get configFlagHomeWidgetTitles => 'Task titles in widgets';

  @override
  String get configFlagHomeWidgetTitlesDescription =>
      'Show the titles of your due tasks in home screen widgets, where anyone who sees your phone can read them.';

  @override
  String get configFlagPrivate => 'Show private entries?';

  @override
  String get configFlagPrivateDescription =>
      'Enable this to make your entries private by default. Private entries are only visible to you.';

  @override
  String get configFlagRecordLocation => 'Record location';

  @override
  String get configFlagRecordLocationDescription =>
      'Automatically record your location with new entries. This helps with location-based organization and search.';

  @override
  String get configFlagResendAttachments => 'Resend attachments';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Enable this to automatically resend failed attachment uploads when the connection is restored.';

  @override
  String get conflictAddToText => 'Add to your text';

  @override
  String get conflictApplyFailedTitle => 'Couldn\'t apply resolution';

  @override
  String conflictBannerAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String conflictBannerAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h ago',
      one: '1 h ago',
    );
    return '$_temp0';
  }

  @override
  String get conflictBannerAgoJustNow => 'just now';

  @override
  String conflictBannerAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String conflictChangedWhileDeciding(String changes) {
    return 'Changed while you were deciding: $changes. Check it once more.';
  }

  @override
  String get conflictCombineStartFrom => 'Start from';

  @override
  String conflictDeletedName(String name) {
    return 'Deleted: $name';
  }

  @override
  String get conflictDeleteEverywhere => 'Delete on all devices';

  @override
  String get conflictDetailEntryNotFoundTitle => 'Entry not found';

  @override
  String get conflictDetailLoadErrorTitle => 'Couldn\'t load conflict';

  @override
  String get conflictDetailNotFoundTitle => 'Conflict not found';

  @override
  String conflictDetailsFollow(String differences) {
    return '$differences. They follow the version you start from.';
  }

  @override
  String conflictDetailsSame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other details are the same on both.',
      one: '1 other detail is the same on both.',
    );
    return '$_temp0';
  }

  @override
  String conflictDetailsSameAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other details are the same on all.',
      one: '1 other detail is the same on all.',
    );
    return '$_temp0';
  }

  @override
  String get conflictDeviceOther => 'Another device';

  @override
  String get conflictDeviceThisComputer => 'This computer';

  @override
  String get conflictDeviceThisMac => 'This Mac';

  @override
  String get conflictDeviceThisPhone => 'This phone';

  @override
  String conflictDifferencesUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more differences to look at',
      one: '1 more difference to look at',
    );
    return '$_temp0';
  }

  @override
  String get conflictEditedByYou => 'Edited by you';

  @override
  String get conflictEditText => 'Edit text';

  @override
  String get conflictEntryChangedTitle =>
      'The entry changed meanwhile — check the difference again';

  @override
  String get conflictFieldArchived => 'Archived';

  @override
  String get conflictFieldBody => 'Body';

  @override
  String get conflictFieldCadence => 'How often to check in';

  @override
  String get conflictFieldCategory => 'Category';

  @override
  String get conflictFieldChecked => 'Done';

  @override
  String get conflictFieldCover => 'Cover image';

  @override
  String get conflictFieldDayPlan => 'Plan for the day';

  @override
  String get conflictFieldDescription => 'Description';

  @override
  String get conflictFieldDueDate => 'Due date';

  @override
  String get conflictFieldDuration => 'Duration';

  @override
  String get conflictFieldEnd => 'End';

  @override
  String get conflictFieldEstimate => 'Estimate';

  @override
  String get conflictFieldFlag => 'Flag';

  @override
  String get conflictFieldImportant => 'Important';

  @override
  String get conflictFieldIntensity => 'How strongly felt';

  @override
  String get conflictFieldInteraction => 'Kind of contact';

  @override
  String get conflictFieldMemory => 'Memory';

  @override
  String get conflictFieldNovelty => 'How new';

  @override
  String get conflictFieldOther => 'Other details';

  @override
  String get conflictFieldOutcome => 'Outcome';

  @override
  String get conflictFieldPlace => 'Place';

  @override
  String get conflictFieldPriority => 'Priority';

  @override
  String get conflictFieldPrivate => 'Private';

  @override
  String get conflictFieldRatingAnswers => 'Answers';

  @override
  String get conflictFieldStarred => 'Starred';

  @override
  String get conflictFieldStars => 'Stars';

  @override
  String get conflictFieldStart => 'Start';

  @override
  String get conflictFieldStatus => 'Status';

  @override
  String get conflictFieldTitle => 'Title';

  @override
  String get conflictFieldTranscripts => 'Transcripts';

  @override
  String get conflictFieldValue => 'Value';

  @override
  String get conflictFlagFollowUp => 'Follow-up needed';

  @override
  String get conflictFlagImport => 'Imported';

  @override
  String get conflictFlagNone => 'None';

  @override
  String get conflictFormattingDiffers => 'Formatting differs';

  @override
  String get conflictGoalFollowsCoach =>
      'The goal’s coach decides which of these stays. To change the goal, open it.';

  @override
  String get conflictKeepEntry => 'Keep entry';

  @override
  String get conflictKeepTask => 'Keep task';

  @override
  String get conflictLabelUnavailable => 'Unavailable label';

  @override
  String get conflictLeadBothDeleted =>
      'Deleted on every device that changed it, so there is nothing to decide.';

  @override
  String conflictLeadDeletion(String edited, String deleted) {
    return 'Edited: $edited. Deleted: $deleted. Here is what you would keep.';
  }

  @override
  String conflictLeadParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Edited on $count devices. You start with the newest version and swap in parts of the others.',
      two: 'Edited on two devices. You start with the newest version and swap in parts of the other.',
    );
    return '$_temp0';
  }

  @override
  String get conflictLeadResolved =>
      'Already resolved. This is the entry as this device holds it now, for reading only.';

  @override
  String get conflictLeadResolvedDeleted =>
      'Already resolved. The entry was deleted.';

  @override
  String get conflictLeadSame =>
      'The versions say the same, so there is nothing to decide.';

  @override
  String get conflictLeadTypes =>
      'The versions are different kinds of entry. Choose the one to keep.';

  @override
  String conflictListConflictFrom(String time) {
    return 'Conflict from $time';
  }

  @override
  String conflictListFieldsDiffer(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$fields differ',
      one: '$fields differs',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsDifferToo(int count, String fields) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$fields differ too',
      one: '$fields differs too',
    );
    return '$_temp0';
  }

  @override
  String conflictListFieldsJoin(String fields, String last) {
    return '$fields and $last';
  }

  @override
  String get conflictListKept => 'Every version is kept until you decide.';

  @override
  String get conflictListPrivateEntry => 'Private entry';

  @override
  String get conflictListsJoined =>
      'The lists differ. What each of them holds is kept.';

  @override
  String get conflictListTextMissing => 'Without this text';

  @override
  String get conflictListVersionsAgree => 'All versions say the same';

  @override
  String get conflictNext => 'Next conflict';

  @override
  String get conflictNothingRemoved => 'Nothing is removed until you choose.';

  @override
  String conflictNotificationBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries were edited on two devices',
      one: '1 entry was edited on two devices',
    );
    return '$_temp0';
  }

  @override
  String get conflictNotificationTitle => 'Sync needs your review';

  @override
  String get conflictPageTitle => 'Sync conflict';

  @override
  String get conflictPartAllTexts => 'all texts';

  @override
  String get conflictPartBothTexts => 'both texts';

  @override
  String get conflictPartEditedByYou => '1 edited by you';

  @override
  String conflictPartsAllFrom(int count, String device, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count parts from',
      two: 'Both parts from',
      one: 'From',
    );
    String _temp1 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'this phone',
        'thisDevice': 'this device',
        'thisMac': 'this Mac',
        'thisComputer': 'this computer',
        'unknown': 'another device',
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
        'thisPhone': 'this phone',
        'thisDevice': 'this device',
        'thisMac': 'this Mac',
        'thisComputer': 'this computer',
        'unknown': 'another device',
        'other': '$name',
      },
    );
    return '$count from $_temp0';
  }

  @override
  String get conflictPassage => 'this passage';

  @override
  String get conflictPassageAdd => 'Add';

  @override
  String conflictPassageHereOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'this phone',
        'thisDevice': 'this device',
        'thisMac': 'this Mac',
        'thisComputer': 'this computer',
        'unknown': 'another device',
        'other': '$name',
      },
    );
    return 'In this place on $_temp0';
  }

  @override
  String get conflictPassageLeaveOut => 'Leave out';

  @override
  String conflictPassageOnlyOn(String device, String name) {
    String _temp0 = intl.Intl.selectLogic(
      device,
      {
        'thisPhone': 'this phone',
        'thisDevice': 'this device',
        'thisMac': 'this Mac',
        'thisComputer': 'this computer',
        'unknown': 'another device',
        'other': '$name',
      },
    );
    return 'Only on $_temp0';
  }

  @override
  String conflictPosition(int position, int total) {
    return '$position of $total';
  }

  @override
  String conflictSavedName(String name) {
    return 'Saved: $name';
  }

  @override
  String get conflictSaveEntry => 'Save entry';

  @override
  String get conflictSaveTask => 'Save task';

  @override
  String get conflictsDoneDescription =>
      'What you kept goes to your other devices with the next sync.';

  @override
  String get conflictsDoneTitle => 'No conflicts left';

  @override
  String get conflictsEmptyDescription =>
      'Everything is in sync right now. Resolved items stay available in the other filter.';

  @override
  String get conflictsEmptyTitle => 'No conflicts detected';

  @override
  String get conflictSettle => 'Settle conflict';

  @override
  String get conflictShowNextDifference => 'Show next difference';

  @override
  String get conflictsResolved => 'Resolved';

  @override
  String get conflictsUnresolved => 'Unresolved';

  @override
  String conflictSwapSemantics(String field, String value, String device) {
    return 'Use $field $value from $device';
  }

  @override
  String get conflictUseAllTexts => 'Use all texts';

  @override
  String get conflictUseBothTexts => 'Use both texts';

  @override
  String get conflictUseOneText => 'Use one text';

  @override
  String get conflictValueAbsent => 'Not set';

  @override
  String get conflictValueNo => 'No';

  @override
  String get conflictValueNoCategory => 'No category';

  @override
  String get conflictValueNoFlag => 'No flag';

  @override
  String get conflictValueNoLabels => 'No labels';

  @override
  String get conflictValueNotArchived => 'Not archived';

  @override
  String get conflictValueNotChecked => 'Not done';

  @override
  String get conflictValueNotImportant => 'Not marked important';

  @override
  String get conflictValueNotPrivate => 'Not private';

  @override
  String get conflictValueNotStarred => 'Not starred';

  @override
  String conflictValueStars(String stars) {
    return '$stars of 5 stars';
  }

  @override
  String get conflictValueYes => 'Yes';

  @override
  String conflictVersionArrived(String devices) {
    return 'Another version came in while you were deciding, from: $devices. Check the differences once more.';
  }

  @override
  String get conflictVersionDeleted => 'Deleted';

  @override
  String get conflictVersionEdited => 'Edited';

  @override
  String get contactChannelLabelLabel => 'Label (optional)';

  @override
  String get contactChannelTypeEmail => 'Email';

  @override
  String get contactChannelTypeMessaging => 'Messaging';

  @override
  String get contactChannelTypeMobile => 'Mobile';

  @override
  String get contactChannelTypePhone => 'Phone';

  @override
  String get contactChannelValueLabel => 'Number or address';

  @override
  String get contactUsDiscordLabel => 'Discord';

  @override
  String get contactUsEmailSubject => 'Lotti feedback';

  @override
  String get contactUsGithubLabel => 'GitHub';

  @override
  String get contactUsLabel => 'Contact Us';

  @override
  String get copyAsMarkdown => 'Copy as Markdown';

  @override
  String get copyAsText => 'Copy as text';

  @override
  String get correctionExampleCancel => 'Cancel';

  @override
  String correctionExamplePending(int seconds) {
    return 'Saving correction in ${seconds}s...';
  }

  @override
  String get correctionExamplesEmpty =>
      'No corrections captured yet. Edit a checklist item to add your first example.';

  @override
  String get correctionExamplesSectionDescription =>
      'When you manually correct checklist items, those corrections are saved here and used to improve AI suggestions.';

  @override
  String get correctionExamplesSectionTitle => 'Checklist correction examples';

  @override
  String correctionExamplesWarning(int count, int max) {
    return 'You have $count corrections. Only the most recent $max will be used in AI prompts. Consider deleting old or redundant examples.';
  }

  @override
  String get coverArtChipActive => 'Cover';

  @override
  String get coverArtChipSet => 'Set cover';

  @override
  String get coverArtGenerationComplete => 'Cover art ready!';

  @override
  String get coverArtGenerationDismissHint =>
      'You can close this — generation continues in the background';

  @override
  String get coverArtPasteFailed => 'Couldn\'t paste the cover';

  @override
  String get coverArtPasteFromClipboard => 'Paste as cover';

  @override
  String get coverArtPasteFromClipboardHint =>
      'Makes the image on your clipboard this task\'s cover.';

  @override
  String get createButton => 'Create';

  @override
  String get createCategoryTitle => 'Create category';

  @override
  String get createEntryLabel => 'Create new entry';

  @override
  String get createEntryTitle => 'Add';

  @override
  String get createEntryTriggerHintFull =>
      'Add a note, a checklist, a voice note, an image and more';

  @override
  String get customColor => 'Custom Color';

  @override
  String get dailyOsBriefingEmpty =>
      'Nothing is due, planned or recorded for this day yet.';

  @override
  String dailyOsBriefingFailed(String reason) {
    return 'The briefing couldn\'t be written: $reason';
  }

  @override
  String get dailyOsBriefingIntro =>
      'Where the day stands and what remains, written when you ask.';

  @override
  String get dailyOsBriefingNoModel =>
      'Set up a model for Daily OS to write the briefing.';

  @override
  String get dailyOsBriefingOpen => 'Briefing';

  @override
  String dailyOsBriefingOutdated(String time) {
    return 'Written: $time. The day has moved on.';
  }

  @override
  String get dailyOsBriefingReadAloud => 'Read briefing aloud';

  @override
  String get dailyOsBriefingTimeLabel => 'Time';

  @override
  String get dailyOsBriefingUnreadable =>
      'The model\'s answer held no briefing. Try again.';

  @override
  String get dailyOsBriefingWriting => 'Writing the briefing';

  @override
  String get dailyOsDayPlan => 'Day Plan';

  @override
  String get dailyOsDayViewPanelHide => 'Hide day view';

  @override
  String get dailyOsDayViewPanelShow => 'Show day view';

  @override
  String get dailyOsEveningPlanBannerStart => 'Plan tomorrow, 3 minutes';

  @override
  String get dailyOsEveningPlanBannerStartCta => 'Plan now';

  @override
  String get dailyOsEveningPlanGoalStatement =>
      'Every evening, the next day gets a plan: one must-do and a few more.';

  @override
  String get dailyOsEveningPlanGoalTitle => 'Tomorrow is planned';

  @override
  String get dailyOsEveningPlanSettingsDescription =>
      'A short chat that plans tomorrow: one must-do, a few more, and a first step.';

  @override
  String get dailyOsEveningPlanSettingsEnable => 'Offer it every evening';

  @override
  String get dailyOsEveningPlanSettingsEnableDescription =>
      'Adds a goal that is done each day you save a plan.';

  @override
  String get dailyOsEveningPlanSettingsFollow =>
      'Offer it right after this goal is done for the day';

  @override
  String get dailyOsEveningPlanSettingsReminder => 'Offer it at the latest at';

  @override
  String get dailyOsEveningPlanStartNow => 'Plan tomorrow';

  @override
  String get dailyOsEveningPlanTitle => 'Evening plan';

  @override
  String get dailyOsNextActivityActionFailed =>
      'That action didn\'t finish. Your recording is still safe—try again.';

  @override
  String get dailyOsNextActivityDaySummary => 'Day summary';

  @override
  String get dailyOsNextActivityDeleteDialogBody =>
      'The audio and its pending transcription are removed from this day.';

  @override
  String get dailyOsNextActivityDeleteDialogTitle => 'Delete this recording?';

  @override
  String get dailyOsNextActivityDeleteRecording => 'Delete';

  @override
  String get dailyOsNextActivityEmpty => 'No recordings or check-ins yet.';

  @override
  String get dailyOsNextActivityHandled => 'Handled';

  @override
  String dailyOsNextActivityHandledCount(int count) {
    return '$count handled';
  }

  @override
  String get dailyOsNextActivityLoadFailed =>
      'Your saved activity is still on this device, but it couldn\'t be loaded right now.';

  @override
  String get dailyOsNextActivityMissingAudio =>
      'This entry is retained, but its audio file isn\'t available on this device. Restore the file, then retry.';

  @override
  String get dailyOsNextActivityNeedsAttention => 'Needs attention';

  @override
  String get dailyOsNextActivityNeedsYou => 'Needs you';

  @override
  String get dailyOsNextActivityOpenSetup => 'Open transcription setup';

  @override
  String get dailyOsNextActivityPlanAvailable => 'Your day plan is available.';

  @override
  String get dailyOsNextActivityPlanCreated => 'Plan created';

  @override
  String get dailyOsNextActivityReady => 'Ready to use';

  @override
  String get dailyOsNextActivityRetry => 'Retry transcription';

  @override
  String get dailyOsNextActivityRetryLoad => 'Try loading again';

  @override
  String get dailyOsNextActivitySaved => 'Saved locally';

  @override
  String get dailyOsNextActivitySetupRequired =>
      'Your recording is safe. Set up an audio transcription model, then retry.';

  @override
  String get dailyOsNextActivitySubmitted => 'Added to day';

  @override
  String get dailyOsNextActivityTranscribing => 'Transcribing';

  @override
  String get dailyOsNextActivityTranscriptPending =>
      'Your recording is saved. The transcript is still pending.';

  @override
  String get dailyOsNextActivityUseToPlan => 'Use to build plan';

  @override
  String get dailyOsNextActivityUseToRefine => 'Use to refine';

  @override
  String get dailyOsNextActivityVoiceNote => 'Voice note';

  @override
  String dailyOsNextActivityWaitingCount(int count) {
    return '$count waiting';
  }

  @override
  String get dailyOsNextActivityWaitingForNetwork => 'Waiting for connection';

  @override
  String dailyOsNextAgendaBudgetLeft(String duration) {
    return '$duration of budget left';
  }

  @override
  String dailyOsNextAgendaBudgetOver(String duration) {
    return '$duration over budget';
  }

  @override
  String get dailyOsNextAgendaBudgetUsed => 'budget used up';

  @override
  String dailyOsNextAgendaCapacityOf(String capacity) {
    return 'of $capacity';
  }

  @override
  String dailyOsNextAgendaDoneOf(int done, int total) {
    return '$done of $total done';
  }

  @override
  String dailyOsNextAgendaDoneRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items done',
      one: '1 item done',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaDue => 'Due';

  @override
  String get dailyOsNextAgendaDueNotPlanned => 'Due and not planned';

  @override
  String get dailyOsNextAgendaFocus => 'Focus';

  @override
  String get dailyOsNextAgendaFocusClear => 'Clear the focus';

  @override
  String get dailyOsNextAgendaFocusDone => 'Done';

  @override
  String get dailyOsNextAgendaFocusPick => 'Pick the day\'s focus';

  @override
  String dailyOsNextAgendaGoalLeft(String amount, int days, String period) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$amount left today',
        'week': '$amount left this week',
        'month': '$amount left this month',
        'other': '$amount left · last $days days',
      },
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextAgendaGoalReached(int days, String period, String reading) {
    String _temp0 = intl.Intl.selectLogic(
      period,
      {
        'day': '$reading today',
        'week': '$reading this week',
        'month': '$reading this month',
        'other': '$reading in $days days',
      },
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextAgendaHideDone => 'Hide finished items';

  @override
  String dailyOsNextAgendaLeftOf(int left, int total) {
    return '$left of $total left';
  }

  @override
  String get dailyOsNextAgendaNoPlanTitle => 'No plan for this day yet.';

  @override
  String get dailyOsNextAgendaNow => 'Now';

  @override
  String get dailyOsNextAgendaPlanDone => 'Plan done';

  @override
  String get dailyOsNextAgendaShowAll => 'All';

  @override
  String get dailyOsNextAgendaShowDone => 'Show finished items';

  @override
  String get dailyOsNextAgendaShowLeft => 'What’s left';

  @override
  String dailyOsNextAgendaSoFar(String duration) {
    return '$duration so far';
  }

  @override
  String dailyOsNextAgendaSpent(String duration) {
    return '$duration spent';
  }

  @override
  String get dailyOsNextAgendaStateDone => 'Done';

  @override
  String get dailyOsNextAgendaStateInProgress => 'In progress';

  @override
  String get dailyOsNextAgendaStateOpen => 'Open';

  @override
  String get dailyOsNextAgendaStateOverdue => 'Overdue';

  @override
  String get dailyOsNextAgendaStateUntouched => 'No time recorded';

  @override
  String dailyOsNextAgendaTimeInAll(String duration) {
    return '$duration in all';
  }

  @override
  String get dailyOsNextAgendaTimeNoTask => 'Not on a task';

  @override
  String get dailyOsNextAgendaTimeSpent => 'Time spent';

  @override
  String get dailyOsNextAgendaTimeSpentToday => 'Time spent today';

  @override
  String get dailyOsNextBlockCreateEvent => 'Create an event';

  @override
  String get dailyOsNextBlockCreateTask => 'Create a task';

  @override
  String get dailyOsNextBlockEditCategoryLabel => 'Category';

  @override
  String get dailyOsNextBlockEditFailed =>
      'Couldn\'t update the block — try again.';

  @override
  String get dailyOsNextBlockEditNameLabel => 'Title';

  @override
  String get dailyOsNextBlockEditOpenEvent => 'Open event';

  @override
  String get dailyOsNextBlockEditOpenTask => 'Open task';

  @override
  String get dailyOsNextBlockEditSave => 'Save changes';

  @override
  String get dailyOsNextBlockEditSaved => 'Schedule updated.';

  @override
  String get dailyOsNextBlockEditTimeLabel => 'Start & end';

  @override
  String get dailyOsNextBlockEditTitle => 'Edit block';

  @override
  String get dailyOsNextBlockEditTooltip => 'Edit block';

  @override
  String get dailyOsNextBlockEditWhyLabel => 'Why this time';

  @override
  String get dailyOsNextBlockEventCreated => 'Event created.';

  @override
  String get dailyOsNextBlockEventCreatedNotLinked =>
      'Event created, but not linked to this block.';

  @override
  String get dailyOsNextBlockEventLinked => 'Linked to the event.';

  @override
  String get dailyOsNextBlockEventUnlinked => 'Unlinked from the event.';

  @override
  String get dailyOsNextBlockLinked => 'Linked to the task.';

  @override
  String get dailyOsNextBlockLinkEvent => 'Link to an event';

  @override
  String get dailyOsNextBlockLinkTask => 'Link to a task';

  @override
  String get dailyOsNextBlockMoveTooltip => 'Move block';

  @override
  String get dailyOsNextBlockRemove => 'Remove from plan';

  @override
  String get dailyOsNextBlockRemoved => 'Removed from the plan.';

  @override
  String get dailyOsNextBlockResizeEndTooltip => 'Adjust end';

  @override
  String get dailyOsNextBlockResizeStartTooltip => 'Adjust start';

  @override
  String get dailyOsNextBlockTaskCreated => 'Task created.';

  @override
  String get dailyOsNextBlockTaskCreatedNotLinked =>
      'Task created, but not linked to this block.';

  @override
  String get dailyOsNextBlockUnlinked => 'Unlinked from the task.';

  @override
  String get dailyOsNextBlockUnlinkEvent => 'Unlink event';

  @override
  String get dailyOsNextBlockUnlinkTask => 'Unlink task';

  @override
  String dailyOsNextBriefingBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count blocks planned.',
      one: 'You have one block planned.',
      zero: 'Nothing is planned yet.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingCapacityLabel(String breakdown) {
    return 'Planned time by category: $breakdown';
  }

  @override
  String dailyOsNextBriefingDoneCaption(int count) {
    return '$count done';
  }

  @override
  String dailyOsNextBriefingDueTasks(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total due tasks done.',
      one: '$done of 1 due task done.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingFocus(String title) {
    return 'Focus: $title.';
  }

  @override
  String dailyOsNextBriefingFocusDone(String title) {
    return 'Focus done: $title.';
  }

  @override
  String dailyOsNextBriefingFree(String duration) {
    return '$duration of your day is still free.';
  }

  @override
  String dailyOsNextBriefingFreeCaption(String duration) {
    return '$duration free';
  }

  @override
  String get dailyOsNextBriefingFullyBooked => 'Your day is fully booked.';

  @override
  String dailyOsNextBriefingGoals(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total goals met.',
      one: '$done of 1 goal met.',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String dailyOsNextBriefingHoursAndMinutes(String hours, String minutes) {
    return '$hours and $minutes';
  }

  @override
  String dailyOsNextBriefingLongest(String title, String duration) {
    return 'The longest is $title, at $duration.';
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
    return '+$count more';
  }

  @override
  String dailyOsNextBriefingNext(String time, String title) {
    return 'Next up at $time: $title.';
  }

  @override
  String dailyOsNextBriefingNextFocus(String time) {
    return 'Next up at $time: your focus.';
  }

  @override
  String get dailyOsNextBriefingNoPlan =>
      'There\'s no plan for this day yet. A short check‑in will make one.';

  @override
  String get dailyOsNextBriefingNothingLeft =>
      'Nothing else is planned for today.';

  @override
  String dailyOsNextBriefingOverCaption(String duration) {
    return '$duration over';
  }

  @override
  String dailyOsNextBriefingPlannedCaption(String duration) {
    return '$duration planned';
  }

  @override
  String get dailyOsNextBriefingPlayTooltip => 'Hear your day';

  @override
  String get dailyOsNextBriefingStopTooltip => 'Stop the briefing';

  @override
  String dailyOsNextBriefingTrackedCaption(String duration) {
    return '$duration tracked';
  }

  @override
  String get dailyOsNextCaptureRecordingSavedStatus => 'Recording saved';

  @override
  String get dailyOsNextCapturesPanelTitle => 'Captures';

  @override
  String get dailyOsNextCategoryFilterAll => 'All categories';

  @override
  String get dailyOsNextDayAgentStatusAttention => 'Needs attention';

  @override
  String get dailyOsNextDayAgentStatusDayClosed => 'Day closed';

  @override
  String get dailyOsNextDayAgentStatusWorking => 'Planning…';

  @override
  String dailyOsNextDayAgentTokensToday(int tokens) {
    return '$tokens tokens spent planning this day';
  }

  @override
  String get dailyOsNextDayBack => 'Back';

  @override
  String get dailyOsNextDayDeleteDialogBody =>
      'The drafted blocks for this day will be removed. Captures and their audio recordings stay in your journal.';

  @override
  String get dailyOsNextDayDeleteDialogCancel => 'Cancel';

  @override
  String get dailyOsNextDayDeleteDialogConfirm => 'Delete';

  @override
  String get dailyOsNextDayDeleteDialogTitle => 'Delete this plan?';

  @override
  String get dailyOsNextDayMenuDeletePlan => 'Delete plan';

  @override
  String get dailyOsNextDayMenuSettings => 'Daily OS settings';

  @override
  String get dailyOsNextDayMoreTooltip => 'More';

  @override
  String dailyOsNextDayOverline(String lead, String detail) {
    return '$lead · $detail';
  }

  @override
  String get dailyOsNextDayRelationToday => 'Today';

  @override
  String get dailyOsNextDayRelationTomorrow => 'Tomorrow';

  @override
  String get dailyOsNextDayRelationYesterday => 'Yesterday';

  @override
  String get dailyOsNextDayTitle => 'Your day';

  @override
  String get dailyOsNextDayWhyChipLabel => 'Why';

  @override
  String get dailyOsNextDraftingRetry => 'Try again';

  @override
  String get dailyOsNextEditTitleHint => 'Edit title';

  @override
  String get dailyOsNextGenericError =>
      'Something went wrong. Try again in a moment.';

  @override
  String dailyOsNextKnowledgeNudge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things I noticed — review',
      one: '1 thing I noticed — review',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapAfternoon => 'Afternoon';

  @override
  String get dailyOsNextMapEarlier => 'Earlier entry';

  @override
  String get dailyOsNextMapEmpty => 'Nothing was recorded on this day.';

  @override
  String get dailyOsNextMapEvening => 'Evening';

  @override
  String get dailyOsNextMapHours => 'Hours of the day';

  @override
  String get dailyOsNextMapLater => 'Later entry';

  @override
  String get dailyOsNextMapMorning => 'Morning';

  @override
  String get dailyOsNextMapNoPosition => 'No location saved';

  @override
  String dailyOsNextMapNoPositionBetween(String before, String after) {
    return 'No location saved · between $before and $after';
  }

  @override
  String get dailyOsNextMapOpenEntry => 'Open entry';

  @override
  String get dailyOsNextMapRemovePlace => 'Remove location';

  @override
  String get dailyOsNextMapRemovePlaceFailed =>
      'The location could not be removed — try again';

  @override
  String get dailyOsNextMapRemovePlaceMessage =>
      'The entry stays. Its location is deleted on all your devices and can\'t be brought back.';

  @override
  String dailyOsNextMapRemovePlaceOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count more entries of this day were made here and keep their location.',
      one: '1 more entry of this day was made here and keeps its location.',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextMapRemovePlaceTitle => 'Remove this location?';

  @override
  String get dailyOsNextMapRoughPosition => 'Only a rough location saved';

  @override
  String get dailyOsNextMapTwoFingers => 'Move the map with two fingers';

  @override
  String get dailyOsNextMapWholeDay => 'Whole day';

  @override
  String get dailyOsNextPlanViewActivity => 'Activity';

  @override
  String get dailyOsNextPlanViewAgenda => 'Agenda';

  @override
  String get dailyOsNextPlanViewDay => 'Day';

  @override
  String get dailyOsNextPlanViewMap => 'Map';

  @override
  String get dailyOsNextRefineDiffDropped => 'Dropped';

  @override
  String get dailyOsNextRefineDiffNewTask => 'New task';

  @override
  String get dailyOsNextRenameFailed => 'Couldn\'t rename — try again.';

  @override
  String get dailyOsNextTimelineActual => 'Actual';

  @override
  String get dailyOsNextTimelineArrange => 'Arrange blocks';

  @override
  String get dailyOsNextTimelineArrangeShort => 'Arrange';

  @override
  String get dailyOsNextTimelineBothLanes => 'Both lanes';

  @override
  String get dailyOsNextTimelineOneLane => 'One lane';

  @override
  String get dailyOsNextTimelinePlanned => 'Plan';

  @override
  String dailyOsNextTimelineSessionOf(int index, int total) {
    return 'Session $index of $total';
  }

  @override
  String get dailyOsNextTimelineShowBoth => 'Show plan and actual together';

  @override
  String get dailyOsNextTimelineShowPaged => 'Show swipeable plan and actual';

  @override
  String get dailyOsNextTimelineTracked => 'tracked';

  @override
  String dailyOsNextTimeSpentEarlierSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count earlier sessions',
      one: '1 earlier session',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsNextTimeSpentShowLess => 'Show less';

  @override
  String dailyOsNextTimeSpentSummary(String duration, int completedCount) {
    return '$duration · $completedCount done';
  }

  @override
  String get dailyOsNextTimeSpentTitle => 'Today so far';

  @override
  String get dailyOsNextWeekStripNextWeek => 'Next week';

  @override
  String get dailyOsNextWeekStripPreviousWeek => 'Previous week';

  @override
  String dailyOsNextWeekStripSelectDay(String date) {
    return 'Select $date';
  }

  @override
  String dailyOsPlanCardChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes to the plan',
      one: '1 change to the plan',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardDay(String day) {
    return 'Plan for $day';
  }

  @override
  String get dailyOsPlanCardDiscard => 'Discard';

  @override
  String dailyOsPlanCardDiscardChange(String title) {
    return 'Discard the change to $title';
  }

  @override
  String get dailyOsPlanCardDiscarded => 'Discarded';

  @override
  String dailyOsPlanCardFill(String range) {
    return 'Fill $range';
  }

  @override
  String get dailyOsPlanCardKeep => 'Keep as draft';

  @override
  String get dailyOsPlanCardKept => 'Draft kept';

  @override
  String dailyOsPlanCardLeftOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count due tasks left open',
      one: '1 due task left open',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardNothing => 'Nothing to save';

  @override
  String get dailyOsPlanCardNotSaved => 'Not saved';

  @override
  String dailyOsPlanCardOpenDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count due tasks have no slot',
      one: '1 due task has no slot',
    );
    return '$_temp0';
  }

  @override
  String get dailyOsPlanCardPutBack => 'Put back';

  @override
  String dailyOsPlanCardPutBackNamed(String title) {
    return 'Put back $title';
  }

  @override
  String dailyOsPlanCardRemove(String title) {
    return 'Remove $title';
  }

  @override
  String get dailyOsPlanCardReplaced => 'Replaced by a newer draft';

  @override
  String get dailyOsPlanCardReview => 'Review';

  @override
  String dailyOsPlanCardSaveBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count blocks',
      one: 'Save 1 block',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count changes',
      one: 'Save 1 change',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedBlocks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count blocks',
      one: 'Saved 1 block',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSavedChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count changes',
      one: 'Saved 1 change',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlanCardSaveLeaveOpen(int count, int open) {
    return 'Save $count, leave $open open';
  }

  @override
  String get dailyOsPlanCardTimeSuggested => 'Time suggested';

  @override
  String get dailyOsPlanCardToday => 'Today\'s plan';

  @override
  String get dailyOsPlanCardWaiting => 'Draft not saved';

  @override
  String dailyOsPlanChangeFrom(String time) {
    return 'From $time';
  }

  @override
  String dailyOsPlannerBriefingDue(int done, int total) {
    return '$done of $total due done';
  }

  @override
  String dailyOsPlannerBriefingFirst(String time, String title) {
    return 'First at $time: $title.';
  }

  @override
  String dailyOsPlannerBriefingGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count goals met',
      one: '1 goal met',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerBriefingLeaving(String time) {
    return 'Leaving at $time';
  }

  @override
  String dailyOsPlannerBriefingNow(String title, String time) {
    return 'Now: $title, until $time.';
  }

  @override
  String get dailyOsPlannerChatClose => 'Close the chat';

  @override
  String get dailyOsPlannerChatEmpty =>
      'Tell me what this day should hold. I\'ll draft the plan beside you and change it as we talk.';

  @override
  String get dailyOsPlannerChatFailedInactive =>
      'This day\'s planner isn\'t running. Open its details at the top to resume or remove it.';

  @override
  String get dailyOsPlannerChatFailedNoAnswer =>
      'The planner didn\'t finish an answer. Try again, or ask for less at once.';

  @override
  String get dailyOsPlannerChatFailedNoChat =>
      'This past day has no chat of its own, so it can\'t be changed here.';

  @override
  String get dailyOsPlannerChatFailedNoModel =>
      'No AI model is set up for the planner. Choose one in Settings.';

  @override
  String get dailyOsPlannerChatHint => 'What do you want to get done?';

  @override
  String get dailyOsPlannerChatOpen => 'Plan';

  @override
  String get dailyOsPlannerChatProposed => 'Proposed changes';

  @override
  String get dailyOsPlannerChatReadAloud => 'Read reply aloud';

  @override
  String get dailyOsPlannerChatSending => 'Planning…';

  @override
  String get dailyOsPlannerChatTitle => 'Planner';

  @override
  String dailyOsPlannerGoalAskAfter(String item, String block) {
    return 'Shall I add $item after $block?';
  }

  @override
  String dailyOsPlannerGoalAskAt(String item, String time) {
    return 'Shall I add $item at $time?';
  }

  @override
  String dailyOsPlannerGoalBehind(String title) {
    return '$title is behind.';
  }

  @override
  String dailyOsPlannerGoalBehindCount(String title, String count) {
    return '$title is behind, $count.';
  }

  @override
  String get dailyOsPlannerGoalNoRoom => 'There\'s no room left for it today.';

  @override
  String dailyOsPlannerMissedMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count planned tasks have no time recorded. Where should they go?',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerMissedOne(String title, String time) {
    return '$title was planned for $time, and no time is recorded on it. Where should it go?';
  }

  @override
  String get dailyOsPlannerOpenerAsk =>
      'Any fixed appointments before I plan the day?';

  @override
  String get dailyOsPlannerOpenerAskChange => 'What should change?';

  @override
  String get dailyOsPlannerOpenerAskLeaving =>
      'Do you have to leave at a set time?';

  @override
  String get dailyOsPlannerOpenerAskWithDue =>
      'I\'ll plan those in first. Any fixed appointments?';

  @override
  String dailyOsPlannerOpenerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks are due on this day:',
      one: 'One task is due on this day:',
    );
    return '$_temp0';
  }

  @override
  String dailyOsPlannerOpenerFull(String planned) {
    return '$planned is planned, and the day is full.';
  }

  @override
  String dailyOsPlannerOpenerLeaving(String planned, String time) {
    return '$planned is planned, and you leave at $time.';
  }

  @override
  String dailyOsPlannerOpenerMore(int count) {
    return 'and $count more';
  }

  @override
  String dailyOsPlannerOpenerOver(String planned, String over) {
    return '$planned is planned, $over more than the day holds.';
  }

  @override
  String get dailyOsPlannerOpenerPlanIt => 'No fixed appointments, plan my day';

  @override
  String dailyOsPlannerOpenerPlanned(String planned, String free) {
    return '$planned is planned and $free is free.';
  }

  @override
  String get dailyOsPlannerReplyAddIt => 'Yes, add it';

  @override
  String get dailyOsPlannerReplyDone => 'What did I get done today?';

  @override
  String get dailyOsPlannerReplyLeave => 'I have to leave at…';

  @override
  String get dailyOsPlannerReplyNotToday => 'Not today';

  @override
  String get dailyOsPlannerReplyReplan => 'Replan the rest of today';

  @override
  String get dailyOsPlannerReplyTooMuch => 'That\'s too much for one day';

  @override
  String dailyOsPlannerSayAddAfter(String item, String block) {
    return 'Add $item after $block';
  }

  @override
  String dailyOsPlannerSayAddAt(String item, String time) {
    return 'Add $item at $time';
  }

  @override
  String get dailyOsPlannerTaskProposalCreate => 'Create task';

  @override
  String get dailyOsPlannerTaskProposalSkip => 'Skip';

  @override
  String get dailyOsSettingsChooseModelDescription =>
      'Override only the planner\'s thinking model.';

  @override
  String get dailyOsSettingsChooseModelTitle => 'Choose model override';

  @override
  String get dailyOsSettingsChooseProfileDescription =>
      'Override the full inference profile for this planner.';

  @override
  String get dailyOsSettingsChooseProfileTitle => 'Choose Daily OS profile';

  @override
  String get dailyOsSettingsDataDisclosure =>
      'Daily OS sends relevant tasks, captures, plans, learned preferences, and other assembled planning context to the selected provider for processing.';

  @override
  String get dailyOsSettingsDefaultProfileDescription =>
      'Used by Daily OS unless the planner instance has an override.';

  @override
  String get dailyOsSettingsDefaultProfileMissing => 'Choose a profile';

  @override
  String get dailyOsSettingsDefaultRestored => 'Daily OS default restored';

  @override
  String get dailyOsSettingsDirectOverrideActive =>
      'Direct model override is active.';

  @override
  String get dailyOsSettingsInferenceTitle => 'Default inference profile';

  @override
  String get dailyOsSettingsInstanceCurrentSetup => 'Current planner setup';

  @override
  String get dailyOsSettingsInstanceOverrideDescription =>
      'Use the Daily OS default profile, choose a profile override, or override only this planner\'s thinking model.';

  @override
  String get dailyOsSettingsInstanceOverrideTitle => 'Daily OS inference';

  @override
  String get dailyOsSettingsLocalDisclosure =>
      'The selected endpoint is on this device.';

  @override
  String get dailyOsSettingsMapPrecise => 'Hide imprecise locations';

  @override
  String get dailyOsSettingsMapPreciseDescription =>
      'On days with precise locations, the Map tab leaves out those that can be more than 100 m off. Days without any keep them all.';

  @override
  String dailyOsSettingsModelChanged(String model) {
    return 'Daily OS now uses $model';
  }

  @override
  String get dailyOsSettingsNameNudgeAction => 'Add name';

  @override
  String get dailyOsSettingsNameNudgeBody =>
      'Adding a preferred name makes check-ins more personal. You can keep planning without it.';

  @override
  String get dailyOsSettingsNameNudgeTitle =>
      'How should Daily OS address you?';

  @override
  String dailyOsSettingsProfileChanged(String profile) {
    return 'Daily OS now uses $profile';
  }

  @override
  String get dailyOsSettingsProfileOverrideActive => 'Profile override active';

  @override
  String dailyOsSettingsRemoteDisclosure(String provider, String host) {
    return 'Daily OS sends the assembled planning context to $provider at $host for remote processing.';
  }

  @override
  String get dailyOsSettingsSetupAction => 'Set up Daily OS';

  @override
  String get dailyOsSettingsSetupRequiredBody =>
      'Daily OS needs your provider choice before it can process your planning context.';

  @override
  String get dailyOsSettingsSetupRequiredTitle => 'Choose an inference profile';

  @override
  String get dailyOsSettingsSubtitle =>
      'Choose how Daily OS addresses you and which inference profile plans your days.';

  @override
  String get dailyOsSettingsTitle => 'Daily OS';

  @override
  String get dailyOsSettingsTreeSubtitle =>
      'Planning, personalization, and AI provider';

  @override
  String get dailyOsSettingsUseDefault => 'Use Daily OS default';

  @override
  String get dailyOsSettingsUseDefaultDescription =>
      'Follow the profile selected in Daily OS settings.';

  @override
  String get dailyOsTodayButton => 'Today';

  @override
  String get dashboardActiveLabel => 'Active';

  @override
  String get dashboardActiveSwitchDescription => 'Shown in the dashboards list';

  @override
  String get dashboardAddChartsTitle => 'Charts';

  @override
  String get dashboardAddHabitButton => 'Habits';

  @override
  String get dashboardAddHabitTitle => 'Habit Charts';

  @override
  String get dashboardAddHealthButton => 'Health';

  @override
  String get dashboardAddHealthTitle => 'Health Charts';

  @override
  String get dashboardAddMeasurementButton => 'Measurements';

  @override
  String get dashboardAddMeasurementTitle => 'Add Measurement Charts';

  @override
  String get dashboardAddMeasurementTooltip => 'Add measurement';

  @override
  String get dashboardAddSurveyButton => 'Surveys';

  @override
  String get dashboardAddSurveyTitle => 'Survey Charts';

  @override
  String get dashboardAddWorkoutButton => 'Workouts';

  @override
  String get dashboardAddWorkoutTitle => 'Workout Charts';

  @override
  String get dashboardAggregationApplyImmediately =>
      'Choose a summary. Changes apply immediately.';

  @override
  String get dashboardAggregationDailyAverage => 'Daily average';

  @override
  String get dashboardAggregationDailyMax => 'Daily max';

  @override
  String get dashboardAggregationDailyTotal => 'Daily total';

  @override
  String get dashboardAggregationHourlyTotal => 'Hourly total';

  @override
  String get dashboardAggregationLabel => 'Aggregation Type:';

  @override
  String get dashboardAggregationTitle => 'Aggregation type';

  @override
  String get dashboardAvailableChartsDescription =>
      'Choose a type, select one or more charts, then add them.';

  @override
  String get dashboardAvailableChartsTitle => 'Add charts by type';

  @override
  String get dashboardCategoryLabel => 'Category';

  @override
  String get dashboardChartNoData => 'No data in this range';

  @override
  String get dashboardConfigurationDescription =>
      'Save the dashboard, then copy its JSON configuration.';

  @override
  String get dashboardConfigurationTitle => 'Export configuration';

  @override
  String get dashboardCopyHint => 'Save & Copy dashboard config';

  @override
  String get dashboardCopyLabel => 'Save and copy JSON';

  @override
  String get dashboardCurrentChartsDescription =>
      'Drag to reorder. Measurement charts can be selected to change their aggregation.';

  @override
  String get dashboardCurrentChartsTitle => 'Charts on this dashboard';

  @override
  String get dashboardDeleteConfirm => 'Yes, delete this dashboard';

  @override
  String get dashboardDeleteHint => 'Delete dashboard';

  @override
  String get dashboardDeleteQuestion => 'Do you want to delete this dashboard?';

  @override
  String get dashboardDescriptionLabel => 'Description (optional)';

  @override
  String get dashboardEditAggregationLabel => 'Edit aggregation';

  @override
  String get dashboardHealthBloodPressure => 'Blood Pressure';

  @override
  String get dashboardHealthDiastolic => 'Diastolic';

  @override
  String get dashboardHealthSystolic => 'Systolic';

  @override
  String dashboardMeasurementAddButtonWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count charts',
      one: 'Add 1 chart',
    );
    return '$_temp0';
  }

  @override
  String dashboardMeasurementAggregationFor(String name) {
    return 'Chart mode for $name';
  }

  @override
  String get dashboardMeasurementAggregationHelp =>
      'Select measurement charts. Adjust chart mode on selected rows before adding.';

  @override
  String get dashboardNameLabel => 'Dashboard name';

  @override
  String get dashboardNoChartsAdded => 'No charts added yet. Add one below.';

  @override
  String get dashboardNoHabitsForCharts =>
      'Create a habit first to add habit charts.';

  @override
  String get dashboardNoMeasurablesForCharts =>
      'Create a measurable first to add measurement charts.';

  @override
  String get dashboardNotFound => 'Dashboard not found';

  @override
  String get dashboardPrivateLabel => 'Private';

  @override
  String get dashboardRemoveChartLabel => 'Remove chart';

  @override
  String get dashboardReorderChartLabel => 'Reorder chart';

  @override
  String get dashboardTakeSurveyTooltip => 'Take survey';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'judged $verdict';
  }

  @override
  String get defaultLanguage => 'Default Language';

  @override
  String get deleteButton => 'Delete';

  @override
  String get deleteDeviceLabel => 'Remove from sync';

  @override
  String get demoAiNudgeBody =>
      'The demo world ships with fictional AI providers, so AI actions can\'t really run here. Connect your own AI account to use real AI inside the demo. Your key stays in this demo world unless you copy it over when you leave.';

  @override
  String get demoAiNudgeCancel => 'Not now';

  @override
  String get demoAiNudgeConfirm => 'Set up real AI';

  @override
  String get demoAiNudgeTitle => 'AI in the demo is pretend';

  @override
  String get demoAiSetupSuccessBody =>
      'This demo world now uses your real AI account. Your key stays here unless you copy it over when you leave.';

  @override
  String get demoAiSetupSuccessTitle => 'Real AI is live';

  @override
  String get demoBannerExit => 'Exit';

  @override
  String get demoBannerLabel => 'Demo world';

  @override
  String get demoBannerSubtitle => 'Your journal is untouched';

  @override
  String get demoCopyBody =>
      'Choose the tasks and entries to copy into your journal.';

  @override
  String get demoCopyConfirm => 'Copy and exit';

  @override
  String get demoCopyFailedToast =>
      'Copying your demo work failed — everything is still in the demo world, so you can try again.';

  @override
  String get demoCopyProgress => 'Copying your work…';

  @override
  String get demoCopySectionAiSetup => 'AI setup';

  @override
  String get demoCopySectionEntries => 'Journal entries';

  @override
  String get demoCopySectionTasks => 'Tasks';

  @override
  String get demoCopySelectAll => 'Select all';

  @override
  String get demoCopyTitle => 'Take my work with me';

  @override
  String demoCopyToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items copied to your journal',
      one: '1 item copied to your journal',
    );
    return '$_temp0';
  }

  @override
  String get demoDeleteFailedToast =>
      'Couldn\'t delete the demo data — try again.';

  @override
  String get demoEnterFailedToast =>
      'Couldn\'t open the demo world — try again.';

  @override
  String get demoEnteringProgress => 'Setting up the demo world…';

  @override
  String get demoExitCandidatesError =>
      'Couldn\'t check for work to copy. You can still exit the demo.';

  @override
  String get demoExitConfirm => 'Exit demo';

  @override
  String get demoExitFailedToast =>
      'Couldn\'t finish leaving the demo — try again.';

  @override
  String get demoExitSheetBody =>
      'Your demo world stays saved — you can come back anytime.';

  @override
  String get demoExitSheetTitle => 'Leave the demo?';

  @override
  String get demoExitTakeWork => 'Take my work with me…';

  @override
  String demoMediaDownloadCount(int completed, int total) {
    return '$completed of $total';
  }

  @override
  String get demoMediaDownloadProgress => 'Downloading demo images';

  @override
  String get demoMediaDownloadRetry =>
      'Some demo images couldn\'t be downloaded. They\'ll retry next time.';

  @override
  String demoMediaPromptDownload(String size) {
    return 'Download ($size)';
  }

  @override
  String demoMediaPromptMessage(String size) {
    return 'The demo comes with sample photos, a $size download. You can explore without them — blurred previews stand in for the photos.';
  }

  @override
  String get demoMediaPromptSkip => 'Continue without photos';

  @override
  String get demoMediaPromptTitle => 'Download the demo photos?';

  @override
  String get demoOnboardingExplore => 'Explore with sample data';

  @override
  String get demoSettingsDeleteConfirm =>
      'Delete the demo world and everything in it?';

  @override
  String get demoSettingsDeleteTitle => 'Delete demo data';

  @override
  String get demoSettingsDeleteToast => 'Demo data deleted';

  @override
  String get demoSettingsExitTitle => 'Exit demo';

  @override
  String get demoSettingsHealthImportUnavailable =>
      'Health import is not available in the demo workspace';

  @override
  String get demoSettingsInsideSubtitle =>
      'A penguin colony with tasks, habits and projects, and a trip around the Earth to fly through';

  @override
  String get demoSettingsRealAiActiveSubtitle =>
      'Real AI is set up in this demo world';

  @override
  String get demoSettingsRealAiSubtitle =>
      'Use your own AI account inside the demo world';

  @override
  String get demoSettingsRealAiTitle => 'Enable real AI in the demo';

  @override
  String get demoSettingsResetConfirm =>
      'Reset the demo world? Everything you changed there will be lost.';

  @override
  String get demoSettingsResetTitle => 'Reset demo data';

  @override
  String get demoSettingsResumeTitle => 'Return to the demo workspace';

  @override
  String get demoSettingsSyncUnavailable =>
      'Sync is not available in the demo workspace';

  @override
  String get demoSettingsTrySubtitle =>
      'Explore Lotti with sample data — your journal stays untouched';

  @override
  String get demoSettingsTryTitle => 'Try the demo workspace';

  @override
  String get demoTryButton => 'Try the demo';

  @override
  String get designPromptGenerationCardTitle => 'Design prompt';

  @override
  String get designSystemActionVariantTitle => 'With Action';

  @override
  String get designSystemActivatedLabel => 'Activated';

  @override
  String get designSystemAvatarAwayLabel => 'Away';

  @override
  String get designSystemAvatarBusyLabel => 'Busy';

  @override
  String get designSystemAvatarConnectedLabel => 'Connected';

  @override
  String get designSystemAvatarEnabledLabel => 'Enabled';

  @override
  String get designSystemAvatarSizeMatrixTitle => 'Size Matrix';

  @override
  String get designSystemAvatarStatusMatrixTitle => 'Status Matrix';

  @override
  String get designSystemBackLabel => 'Back';

  @override
  String get designSystemBreadcrumbCurrentLabel => 'Breadcrumbs';

  @override
  String get designSystemBreadcrumbDesignSystemLabel => 'Design System';

  @override
  String get designSystemBreadcrumbHomeLabel => 'Home';

  @override
  String get designSystemBreadcrumbMobileLabel => 'Mobile';

  @override
  String get designSystemBreadcrumbProjectsLabel => 'Projects';

  @override
  String get designSystemBreadcrumbSampleLabel => 'Breadcrumb';

  @override
  String get designSystemBreadcrumbTrailTitle => 'Breadcrumb Trail';

  @override
  String get designSystemCalendarPickerLabel => 'Calendar Picker';

  @override
  String get designSystemCalendarViewsTitle => 'Calendar Views';

  @override
  String get designSystemCalloutInfoSample =>
      'An informational tone: the border and glyph carry the hue, the message stays high-emphasis.';

  @override
  String get designSystemCaptionDescriptionSample =>
      'Removing all users unpublished this project. Add users to publish it again.';

  @override
  String get designSystemCaptionIconLeftLabel => 'Left icon';

  @override
  String get designSystemCaptionIconTopLabel => 'Top icon';

  @override
  String get designSystemCaptionNoIconLabel => 'No icon';

  @override
  String get designSystemCaptionTitleSample => 'Caption title';

  @override
  String get designSystemCaptionVariantsTitle => 'Caption Variants';

  @override
  String get designSystemCaptionWithActionsLabel => 'With actions';

  @override
  String get designSystemCaptionWithoutActionsLabel => 'Without actions';

  @override
  String get designSystemChatInputBusyLabel => 'Waiting for an answer';

  @override
  String get designSystemChatInputBusySample => 'Answering…';

  @override
  String get designSystemChatInputDraftSample =>
      'This afternoon, from two to five, I want to take the train to Berlin and finish Monday’s slides on the way. Plan it so the tax return is done before I leave.';

  @override
  String get designSystemChatInputErrorLabel => 'Didn\'t go through';

  @override
  String get designSystemChatInputErrorSample =>
      'That didn\'t go through. Your words are still here.';

  @override
  String get designSystemChatInputHelperSample => 'Type @ to name a category';

  @override
  String get designSystemChatInputHintSample => 'Ask anything…';

  @override
  String get designSystemChatInputIdleLabel => 'Idle';

  @override
  String get designSystemChatInputMentionDraftSample =>
      'What\'s overdue in @Wo';

  @override
  String get designSystemChatInputMentionLabel => 'Naming a category with @';

  @override
  String get designSystemChatInputMentionWoodworking => 'Woodworking';

  @override
  String get designSystemChatInputMentionWork => 'Work';

  @override
  String get designSystemChatInputMentionWorkshop => 'Workshop prep';

  @override
  String get designSystemChatInputPartialSample =>
      'This afternoon, from two to five, I want to';

  @override
  String get designSystemChatInputProofreadLabel => 'Said — read it, then send';

  @override
  String get designSystemChatInputRecordingLabel => 'Recording';

  @override
  String get designSystemChatInputStatesTitle => 'Chat input states';

  @override
  String get designSystemChatInputTranscribingLabel => 'Transcribing';

  @override
  String get designSystemCheckboxLabel => 'Checkbox';

  @override
  String get designSystemContextMenuDeleteLabel => 'Delete';

  @override
  String get designSystemContextMenuVariantsTitle => 'Context Menu Variants';

  @override
  String get designSystemCountdownVariantTitle => 'With Countdown';

  @override
  String get designSystemDateCardsTitle => 'Date Cards';

  @override
  String get designSystemDefaultLabel => 'Default';

  @override
  String get designSystemDisabledLabel => 'Disabled';

  @override
  String get designSystemDividerLabelText => 'Divider label';

  @override
  String get designSystemDropdownComboboxTitle => 'Combobox';

  @override
  String get designSystemDropdownFieldLabel => 'Label';

  @override
  String get designSystemDropdownInputLabel => 'Input';

  @override
  String get designSystemDropdownListTitle => 'Dropdown list';

  @override
  String get designSystemDropdownMultiselectInputLabel => 'Select teams';

  @override
  String get designSystemDropdownMultiselectTitle => 'Multiselect';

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
  String get designSystemErrorLabel => 'Error';

  @override
  String get designSystemFileUploadClickLabel => 'Click to upload';

  @override
  String get designSystemFileUploadCompleteLabel => 'Complete';

  @override
  String get designSystemFileUploadDefaultLabel => 'Default';

  @override
  String get designSystemFileUploadDragLabel => 'or drag and drop';

  @override
  String get designSystemFileUploadDropZoneSectionTitle => 'Drop Zone';

  @override
  String get designSystemFileUploadErrorLabel => 'Error';

  @override
  String get designSystemFileUploadFailedText => 'Upload failed';

  @override
  String get designSystemFileUploadHintText =>
      'SVG, PNG, JPG or GIF (max. 800×400px)';

  @override
  String get designSystemFileUploadHoverLabel => 'Hover';

  @override
  String get designSystemFileUploadItemSectionTitle => 'File Items';

  @override
  String get designSystemFileUploadRetryLabel => 'Retry';

  @override
  String get designSystemFileUploadUploadingLabel => 'Uploading';

  @override
  String get designSystemFilledLabel => 'Filled';

  @override
  String get designSystemHeaderApiDocumentationLabel => 'API Documentation';

  @override
  String get designSystemHeaderBackActionLabel => 'Back';

  @override
  String get designSystemHeaderDesktopSectionTitle => 'Desktop';

  @override
  String get designSystemHeaderHelpActionLabel => 'Help';

  @override
  String get designSystemHeaderMobileSectionTitle => 'Mobile';

  @override
  String get designSystemHeaderNotificationsActionLabel => 'Notifications';

  @override
  String get designSystemHeaderSearchActionLabel => 'Search';

  @override
  String get designSystemHorizontalLabel => 'Horizontal';

  @override
  String get designSystemHoverLabel => 'Hover';

  @override
  String get designSystemInfoLabel => 'Info';

  @override
  String get designSystemInputErrorSample => 'This field is required';

  @override
  String get designSystemInputHelperSample => 'Enter your name';

  @override
  String get designSystemInputHintSample => 'Placeholder...';

  @override
  String get designSystemInputLabelSample => 'Label';

  @override
  String get designSystemInputVariantsTitle => 'Input Variants';

  @override
  String get designSystemInputWithErrorLabel => 'With error';

  @override
  String get designSystemInputWithHelperLabel => 'With helper text';

  @override
  String get designSystemInputWithIconsLabel => 'With icons';

  @override
  String get designSystemListItemActivatedLabel => 'Activated';

  @override
  String get designSystemListItemOneLineLabel => 'One line';

  @override
  String get designSystemListItemSubtitleSample => 'Subtitle';

  @override
  String get designSystemListItemTitleSample => 'Title';

  @override
  String get designSystemListItemTwoLinesLabel => 'Two lines';

  @override
  String get designSystemListItemVariantsTitle => 'List Item Variants';

  @override
  String get designSystemListItemWithDividerLabel => 'With divider';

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
  String get designSystemNavigationCollapsedLabel => 'Collapsed';

  @override
  String get designSystemNavigationDailyFilterSectionTitle => 'Daily Filter';

  @override
  String get designSystemNavigationExpandedLabel => 'Expanded';

  @override
  String get designSystemNavigationFilterByBlockLabel => 'Filter by block';

  @override
  String get designSystemNavigationHikingLabel => 'Hiking';

  @override
  String get designSystemNavigationHolidayLabel => 'Holiday';

  @override
  String get designSystemNavigationInsightsLabel => 'Insights';

  @override
  String get designSystemNavigationLottiTasksLabel => 'Lotti Tasks';

  @override
  String get designSystemNavigationMyDailyLabel => 'My Daily';

  @override
  String get designSystemNavigationNewLabel => 'New';

  @override
  String get designSystemNavigationPlaceholderLabel => 'Placeholder';

  @override
  String get designSystemNavigationSidebarSectionTitle => 'Sidebar Variants';

  @override
  String get designSystemNavigationSubComponentsSectionTitle =>
      'Sub-components';

  @override
  String get designSystemNavigationTabBarSectionTitle => 'Tab Bar Variants';

  @override
  String get designSystemPressedLabel => 'Pressed';

  @override
  String get designSystemProgressBarChunkyLabel => 'Chunky';

  @override
  String get designSystemProgressBarLabelAndPercentageLabel =>
      'Label + Percentage';

  @override
  String get designSystemProgressBarLabelOnlyLabel => 'Label only';

  @override
  String get designSystemProgressBarOffLabel => 'Off';

  @override
  String get designSystemProgressBarPercentageOnlyLabel => 'Percentage';

  @override
  String get designSystemProgressBarQuestBarLabel => 'Quest bar';

  @override
  String get designSystemProgressBarQuestLabel => 'Mega prize label';

  @override
  String get designSystemProgressBarSampleLabel => 'Progress bar label';

  @override
  String get designSystemRadioButtonLabel => 'Radio button';

  @override
  String get designSystemScrollbarSizesTitle => 'Scrollbar Sizes';

  @override
  String get designSystemSearchClearLabel => 'Clear search';

  @override
  String get designSystemSearchFilledText => 'Lotti search';

  @override
  String get designSystemSearchHintLabel => 'Type user';

  @override
  String get designSystemSelectedLabel => 'Selected';

  @override
  String get designSystemSizeScaleTitle => 'Size Scale';

  @override
  String get designSystemSmallLabel => 'Small';

  @override
  String get designSystemSpinnerPlainLabel => 'Plain';

  @override
  String get designSystemSpinnerSkeletonPulseLabel => 'Pulse';

  @override
  String get designSystemSpinnerSkeletonsTitle => 'Skeletons';

  @override
  String get designSystemSpinnerSkeletonWaveLabel => 'Wave';

  @override
  String get designSystemSpinnerSpinnersTitle => 'Spinners';

  @override
  String get designSystemSpinnerTrackLabel => 'With track';

  @override
  String designSystemSplitButtonDropdownSemantics(String label) {
    return 'Open $label options';
  }

  @override
  String get designSystemStateMatrixTitle => 'State Matrix';

  @override
  String get designSystemSuccessLabel => 'Success';

  @override
  String get designSystemTabBarTitle => 'Tab Bar';

  @override
  String get designSystemTabHeaderFiltersLabel => 'Filters';

  @override
  String get designSystemTabPendingLabel => 'Pending';

  @override
  String get designSystemTaskListBlockedLabel => 'Blocked';

  @override
  String get designSystemTaskListDefaultLabel => 'Default';

  @override
  String get designSystemTaskListHoverLabel => 'Hover';

  @override
  String get designSystemTaskListItemSectionTitle => 'Task List Item Variants';

  @override
  String get designSystemTaskListOnHoldLabel => 'On Hold';

  @override
  String get designSystemTaskListOpenLabel => 'Open';

  @override
  String get designSystemTaskListPressedLabel => 'Pressed';

  @override
  String get designSystemTaskListSampleTime => '8:00-9:30am';

  @override
  String get designSystemTaskListSampleTitle => 'User Testing';

  @override
  String get designSystemTaskListWithDividerLabel => 'With divider';

  @override
  String get designSystemTextareaErrorSample => 'This field is required';

  @override
  String get designSystemTextareaHelperSample => 'Enter your message here';

  @override
  String get designSystemTextareaHintSample => 'Type something...';

  @override
  String get designSystemTextareaLabelSample => 'Label';

  @override
  String get designSystemTextareaVariantsTitle => 'Textarea Variants';

  @override
  String get designSystemTextareaWithCounterLabel => 'With counter';

  @override
  String get designSystemTextareaWithErrorLabel => 'With error';

  @override
  String get designSystemTextareaWithHelperLabel => 'With helper text';

  @override
  String get designSystemTieredTextTitle => 'Tiered text at three widths';

  @override
  String get designSystemTimePickerFormatsTitle => 'Time Formats';

  @override
  String get designSystemTimePickerTwelveHourLabel => '12-hour';

  @override
  String get designSystemTimePickerTwentyFourHourLabel => '24-hour';

  @override
  String get designSystemTitleOnlyVariantTitle => 'Title Only Variant';

  @override
  String get designSystemToastDetailsLabel => 'Notification details';

  @override
  String get designSystemToggleLabel => 'Toggle label';

  @override
  String get designSystemTooltipIconMessageSample =>
      'Helpful information about this field';

  @override
  String get designSystemTooltipIconVariantsTitle => 'Tooltip Icon';

  @override
  String get designSystemUndoLabel => 'Undo';

  @override
  String get designSystemVariantMatrixTitle => 'Variant Matrix';

  @override
  String get designSystemVerticalLabel => 'Vertical';

  @override
  String get designSystemWarningLabel => 'Warning';

  @override
  String get designSystemWeeklyCalendarLabel => 'Weekly Calendar';

  @override
  String get designSystemWithLabelLabel => 'With label';

  @override
  String get desktopEmptyStateSelectDashboard =>
      'Select a dashboard to view details';

  @override
  String get desktopEmptyStateSelectProject =>
      'Select a project to view details';

  @override
  String get desktopEmptyStateSelectTask => 'Select a task to view details';

  @override
  String deviceDeletedSuccess(String deviceName) {
    return '$deviceName removed from sync';
  }

  @override
  String get deviceDeleteFailedGeneric =>
      'The device couldn\'t be removed. Check your connection and try again.';

  @override
  String deviceDeleteQuestion(String deviceName) {
    return 'Remove $deviceName from your sync account? It will be signed out and will need to be paired again before it can sync.';
  }

  @override
  String get documentAskClearLine => 'Let go of this line';

  @override
  String get documentAskFailed =>
      'That did not work. Your words are still in the field.';

  @override
  String get documentAskHint => 'Tap a line or ask for a change';

  @override
  String get documentAskLineHint => 'What should change here?';

  @override
  String get documentChangeHide => 'Hide the marks';

  @override
  String documentChangeRunning(String model) {
    return '$model is working on it';
  }

  @override
  String get documentChangeSee => 'See the change';

  @override
  String get documentChangeTakenBack => 'Taken back';

  @override
  String get documentChangeUndoFailed =>
      'The document has changed since. Go back in Versions instead.';

  @override
  String documentChatAbout(String title) {
    return 'About $title';
  }

  @override
  String get documentChatAboutTask => 'Talk about the whole task instead';

  @override
  String get documentChatOpen => 'Chat about this document';

  @override
  String get documentChatOpenDocument => 'Open it';

  @override
  String documentChatWritten(String title) {
    return '“$title” is written.';
  }

  @override
  String get documentDecide => 'Decide';

  @override
  String get documentDecideMessage => 'Let’s decide this.';

  @override
  String get documentEditBold => 'Bold';

  @override
  String get documentEditDiscard => 'Discard';

  @override
  String get documentEditDiscardMessage =>
      'What you typed since you opened the editor is lost. The document stays as it was.';

  @override
  String get documentEditDiscardTitle => 'Discard your changes?';

  @override
  String get documentEditDone => 'Done';

  @override
  String get documentEditHeading => 'Heading';

  @override
  String get documentEditList => 'List';

  @override
  String documentHistoryAddedSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
    );
    return 'Added from $_temp0';
  }

  @override
  String get documentHistoryClosed => 'Closed';

  @override
  String documentHistoryConfirmed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sentences confirmed',
      one: '1 sentence confirmed',
    );
    return '$_temp0';
  }

  @override
  String get documentHistoryFirst => 'First version';

  @override
  String documentHistoryParagraphsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragraphs added',
      one: '1 paragraph added',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragraphs removed',
      one: '1 paragraph removed',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryParagraphsRewritten(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paragraphs rewritten',
      one: '1 paragraph rewritten',
    );
    return '$_temp0';
  }

  @override
  String documentHistoryRenamed(String title) {
    return 'Renamed to “$title”';
  }

  @override
  String documentHistoryRestored(int number) {
    return 'Back to v$number';
  }

  @override
  String get documentHistoryUnchanged => 'No changes';

  @override
  String get documentNewNeedHint =>
      'Say it in a sentence: a letter, a spec, meeting notes.';

  @override
  String get documentNewNeedLabel => 'What do you need?';

  @override
  String get documentOpenQuestion => 'Open question';

  @override
  String get documentProposalChooseModel => 'Choose a model';

  @override
  String get documentProposalChooseSkill => 'Choose a kind';

  @override
  String documentProposalDefaultValue(String value) {
    return '$value · default';
  }

  @override
  String get documentProposalDiscuss => 'Discuss';

  @override
  String documentProposalDiscussMessage(String title) {
    return 'Let’s go through “$title” before you write it.';
  }

  @override
  String get documentProposalDismiss => 'Dismiss';

  @override
  String get documentProposalDraftSaved =>
      'The text is already written. It only has to be saved to the task, with no new writing call.';

  @override
  String get documentProposalFailed =>
      'The document could not be written. Check how it is written, then try again.';

  @override
  String documentProposalImageLabel(int number) {
    return 'Image $number';
  }

  @override
  String documentProposalImagesHint(int count) {
    return 'Images to show the model, up to $count';
  }

  @override
  String documentProposalOpenQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions are still open.',
      one: 'One question is still open.',
    );
    return '$_temp0';
  }

  @override
  String get documentProposalOutcomeUnknown =>
      'The last attempt stopped before its text was saved. Writing it again may cost money again.';

  @override
  String get documentProposalSkillLabel => 'Kind of document';

  @override
  String get documentProposalSourceCategoryKnowledge =>
      'The category\'s knowledge';

  @override
  String get documentProposalSourceLinkedTasks => 'Its linked tasks';

  @override
  String get documentProposalSourceProject => 'Its project';

  @override
  String get documentProposalSourcePullRequests => 'Its pull requests';

  @override
  String get documentProposalSourcesAlways =>
      'This task and its log are always read.';

  @override
  String get documentProposalSourcesLabel => 'What it reads';

  @override
  String get documentProposalSuggested => 'Suggested';

  @override
  String get documentProposalThinkingHint =>
      'Higher levels think longer: better answers, but slower and costlier.';

  @override
  String get documentProposalWrite => 'Write it';

  @override
  String get documentProposalWritten => 'Document written';

  @override
  String get documentReviewAdded => 'Added in this version';

  @override
  String get documentReviewAfter => 'After';

  @override
  String get documentReviewAskForChanges => 'Ask for changes';

  @override
  String get documentReviewBefore => 'Before';

  @override
  String get documentReviewClose => 'Close review';

  @override
  String documentReviewCounts(int added, int removed, int rewritten) {
    return '$added added, $removed removed, $rewritten rewritten';
  }

  @override
  String documentReviewNotInVersion(int number) {
    return 'Not in v$number';
  }

  @override
  String get documentReviewOpen => 'Show side by side';

  @override
  String get documentReviewRemoved => 'Removed in this version';

  @override
  String get documentReviewRewritten => 'Rewritten in this version';

  @override
  String documentReviewUndo(int number) {
    return 'Restore v$number';
  }

  @override
  String documentSkillCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String get documentSkillCreateTitle => 'New writing skill';

  @override
  String get documentSkillCustomizedBadge => 'Customized';

  @override
  String get documentSkillDefaultCodingName => 'Spec';

  @override
  String get documentSkillDefaultCodingWhen =>
      'What to build, why, and how to tell it is done. For a person or a coding agent such as Claude Code or Codex.';

  @override
  String get documentSkillDefaultEmailName => 'Follow-up email';

  @override
  String get documentSkillDefaultEmailWhen =>
      'An email after a meeting, call or delivery, ready to send.';

  @override
  String get documentSkillDefaultGeneralName => 'General writing';

  @override
  String get documentSkillDefaultGeneralWhen =>
      'When you ask for it: notes, plans, explanations and drafts.';

  @override
  String get documentSkillDefaultImageName => 'Image prompt';

  @override
  String get documentSkillDefaultImageWhen =>
      'A prompt for an AI image generator, from the task and its notes.';

  @override
  String get documentSkillDefaultMeetingName => 'Meeting summary';

  @override
  String get documentSkillDefaultMeetingWhen =>
      'A summary of a meeting or call: decisions, open questions and next steps.';

  @override
  String get documentSkillDefaultOnePagerName => 'One-pager';

  @override
  String get documentSkillDefaultOnePagerWhen =>
      'A single page that explains the task to a newcomer.';

  @override
  String get documentSkillDefaultStatusName => 'Status report';

  @override
  String get documentSkillDefaultStatusWhen =>
      'Where the task stands for someone outside it: progress, risks and what comes next.';

  @override
  String documentSkillDeleteMessage(String name) {
    return '\"$name\" is deleted. Documents written with it stay as they are.';
  }

  @override
  String get documentSkillEditTitle => 'Edit writing skill';

  @override
  String get documentSkillGroupBuiltIn => 'Built in';

  @override
  String get documentSkillGroupOwn => 'Your skills';

  @override
  String get documentSkillInstructionsHelper =>
      'How the document is written. Its summary and layout are added for you.';

  @override
  String get documentSkillInstructionsLabel => 'Writing instructions';

  @override
  String get documentSkillModelLabel => 'Writing model';

  @override
  String get documentSkillModelUnavailableBadge => 'Model unavailable';

  @override
  String get documentSkillNameLabel => 'Name';

  @override
  String get documentSkillNameRequired => 'Give the skill a name.';

  @override
  String get documentSkillNotFound => 'This writing skill no longer exists.';

  @override
  String get documentSkillProfileModelBadge => 'Profile\'s high-end model';

  @override
  String get documentSkillResetConfirm => 'Reset';

  @override
  String documentSkillResetMessage(String name) {
    return 'Your changes to \"$name\" are lost. Documents written with it stay as they are.';
  }

  @override
  String get documentSkillSyncNote =>
      'Writing skills sync with your AI settings. Editing one runs no AI.';

  @override
  String get documentSkillWhenHelper =>
      'The agent reads this to choose a skill for a request.';

  @override
  String get documentSkillWhenLabel => 'When to use it';

  @override
  String get documentSkillWriteYourself => 'Write it yourself';

  @override
  String get documentVersionGoBack => 'Go back to this version';

  @override
  String documentVersionYouAsked(String text) {
    return 'You asked: “$text”';
  }

  @override
  String documentVersionYouChanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You changed $count paragraphs.',
      one: 'You changed 1 paragraph.',
    );
    return '$_temp0';
  }

  @override
  String get documentVersionYouRenamed => 'You changed the title.';

  @override
  String get documentWriterUnnamed => 'The model';

  @override
  String get documentWritingHow => 'How it is written';

  @override
  String documentWritingReads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'reads this task and $count other sources',
      one: 'reads this task and 1 other source',
      zero: 'reads this task',
    );
    return '$_temp0';
  }

  @override
  String documentWritingRunning(String model) {
    return '$model is writing';
  }

  @override
  String documentWritingWriter(String model) {
    return '$model writes it';
  }

  @override
  String get doneButton => 'Done';

  @override
  String downloadSizeMegabytes(String megabytes) {
    return '$megabytes MB';
  }

  @override
  String get editLinkTypeFailedMessage =>
      'Couldn\'t update the relationship. Please try again.';

  @override
  String get editMenuTitle => 'Edit';

  @override
  String get editorDiscardChanges => 'Discard changes';

  @override
  String get editorInsertDivider => 'Insert divider';

  @override
  String get editorMoreFormatting => 'More formatting';

  @override
  String get editorPlaceholder => 'Enter notes…';

  @override
  String get embeddingModelCheckFailed =>
      'Couldn\'t check the model on this device.';

  @override
  String get embeddingModelDescription =>
      'Search by meaning runs on this device. Download the model once to use it.';

  @override
  String get embeddingModelDownloadAction => 'Download';

  @override
  String get embeddingModelDownloadFailed =>
      'The download didn\'t finish. Check your connection and try again.';

  @override
  String get embeddingModelDownloading => 'Downloading';

  @override
  String embeddingModelDownloadSemantics(String model) {
    return 'Download $model';
  }

  @override
  String get embeddingModelInstalled => 'On this device';

  @override
  String get embeddingModelRetry => 'Try again';

  @override
  String get embeddingModelTerms => 'Gemma Terms of Use';

  @override
  String get embeddingSelectAll => 'Select All';

  @override
  String get embeddingUnselectAll => 'Deselect All';

  @override
  String get enhancedPromptFormPreconfiguredPromptDescription =>
      'Choose from ready-made prompt templates';

  @override
  String get enterCategoryName => 'Enter category name';

  @override
  String get entryActionBarAddLinkedTask => 'Add a task linked to this entry';

  @override
  String get entryActions => 'Actions';

  @override
  String get entryLabelsActionSubtitle =>
      'Assign labels to organize this entry';

  @override
  String get entryLabelsActionTitle => 'Labels';

  @override
  String get entryLabelsEditTooltip => 'Edit labels';

  @override
  String get entryLabelsHeaderTitle => 'Labels';

  @override
  String get entryLabelsNoLabels => 'No labels assigned';

  @override
  String get entryPlaceCredit =>
      'Place names: GeoNames, CC BY 4.0\nBorders: Overture Maps, OpenStreetMap, ODbL';

  @override
  String get entryTypeLabelAiResponse => 'AI Response';

  @override
  String get entryTypeLabelCheckIn => 'Check-in';

  @override
  String get entryTypeLabelChecklist => 'Checklist';

  @override
  String get entryTypeLabelChecklistItem => 'To Do';

  @override
  String get entryTypeLabelDayPlan => 'Day plan';

  @override
  String get entryTypeLabelDocument => 'Document';

  @override
  String get entryTypeLabelHabitCompletionEntry => 'Habit';

  @override
  String get entryTypeLabelJournalAudio => 'Audio';

  @override
  String get entryTypeLabelJournalEntry => 'Text';

  @override
  String get entryTypeLabelJournalEvent => 'Event';

  @override
  String get entryTypeLabelJournalImage => 'Photo';

  @override
  String get entryTypeLabelJournalVideo => 'Video';

  @override
  String get entryTypeLabelListen => 'Music';

  @override
  String get entryTypeLabelMeasurementEntry => 'Measured';

  @override
  String get entryTypeLabelPerson => 'Person';

  @override
  String get entryTypeLabelPullRequest => 'Pull request';

  @override
  String get entryTypeLabelQuantitativeEntry => 'Health';

  @override
  String get entryTypeLabelSocialPost => 'Social media post';

  @override
  String get entryTypeLabelSurveyEntry => 'Survey';

  @override
  String get entryTypeLabelTask => 'Task';

  @override
  String get entryTypeLabelWorkoutEntry => 'Workout';

  @override
  String get eventAgentAssignHint =>
      'Writes a recap from the event\'s photos and notes with built-in AI.';

  @override
  String eventConsentBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'It gets the name, your notes, the place, who was there and $count photos.',
      one:
          'It gets the name, your notes, the place, who was there and 1 photo.',
      zero: 'It gets the name, your notes, the place and who was there.',
    );
    return '$_temp0 That includes voice notes, tasks and whatever else you add later, and your other agents can read it too. With a cloud model, all of it goes to the provider.';
  }

  @override
  String get eventConsentLater => 'Let an agent read it';

  @override
  String get eventConsentNoBody => 'Nothing here goes to a model on its own.';

  @override
  String get eventConsentNoTitle => 'No agent on this event';

  @override
  String get eventConsentNotNow => 'Not now';

  @override
  String get eventConsentTitle => 'Let an agent read this event?';

  @override
  String get eventConsentYes => 'Yes, let it read';

  @override
  String get eventNameLabel => 'Event:';

  @override
  String get eventReportAdd => 'Add it';

  @override
  String get eventReportAdding => 'Changing the report…';

  @override
  String get eventReportChange => 'Change';

  @override
  String get eventReportChanged =>
      'The report changed in the meantime. Try again.';

  @override
  String get eventReportClose => 'Close the report';

  @override
  String eventReportClosedOn(String date) {
    return 'Closed on $date';
  }

  @override
  String eventReportClosedOnChanged(String date) {
    return 'Closed on $date, changed since';
  }

  @override
  String get eventReportCloseHint =>
      'You say that the report is final. You can still change it later: every change stays in its history, and you confirm it again.';

  @override
  String get eventReportConfirmClose => 'Confirm and close';

  @override
  String get eventReportConfirmedByYou => 'You said this is right.';

  @override
  String get eventReportDeleteMessage =>
      'The report and its history are removed on every device. Your recordings stay.';

  @override
  String get eventReportDeleteTitle => 'Delete this report?';

  @override
  String get eventReportDraft => 'Draft';

  @override
  String get eventReportEdit => 'Edit the report';

  @override
  String get eventReportFailed => 'That didn\'t work. Try again.';

  @override
  String get eventReportFromEvent => 'The event itself';

  @override
  String get eventReportGone => 'This report was deleted.';

  @override
  String get eventReportKeep => 'Keep it';

  @override
  String get eventReportNoModel =>
      'No AI model is set up for this event\'s category. You can write it yourself.';

  @override
  String get eventReportNoSource => 'Nothing you recorded says this.';

  @override
  String get eventReportNothingNew => 'There is nothing new to write from.';

  @override
  String get eventReportNudge => 'It has no final report yet.';

  @override
  String get eventReportNudgeAction => 'Write report';

  @override
  String get eventReportOffer =>
      'How was it? Say it in one sentence or in ten. The more you say, the longer the report.';

  @override
  String eventReportPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries aren\'t in here yet.',
      one: '1 entry isn\'t in here yet.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportRemove => 'Remove';

  @override
  String get eventReportSay => 'Say how it was';

  @override
  String get eventReportSayChange =>
      'Say what should change: shorter, something left out, or something added.';

  @override
  String get eventReportSentenceTitle => 'Where this comes from';

  @override
  String get eventReportShowClosed => 'Read the closed version';

  @override
  String get eventReportSourceGone => 'No longer there';

  @override
  String get eventReportTapSentence =>
      'Tap a sentence to see where it comes from.';

  @override
  String get eventReportTitle => 'Report';

  @override
  String eventReportToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sentences to check',
      one: '1 sentence to check',
    );
    return '$_temp0';
  }

  @override
  String eventReportUnsourced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count sentences don\'t come from anything you recorded. Tap one to keep, change or remove it.',
      one: '1 sentence doesn\'t come from anything you recorded. Tap it to keep, change or remove it.',
    );
    return '$_temp0';
  }

  @override
  String eventReportWithheld(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count private entries stay out, because the report isn\'t private.',
      one: '1 private entry stays out, because the report isn\'t private.',
    );
    return '$_temp0';
  }

  @override
  String get eventReportWrite => 'Use what I said last';

  @override
  String get eventReportWriteByHand => 'Write it yourself';

  @override
  String get eventReportWriting => 'Writing the report…';

  @override
  String get eventsAddCoverPhoto => 'Add cover photo';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'This event\'s category has no AI profile that analyzes photos or transcribes voice memos automatically, so its photos and voice memos aren\'t processed on their own.';

  @override
  String get eventsAutomaticInferenceOff =>
      'Automatic inference is off for this event\'s category, so its photos won\'t be analyzed and its voice memos won\'t be transcribed on their own.';

  @override
  String eventsCancelledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cancelled',
    );
    return '$_temp0';
  }

  @override
  String get eventsChangeCover => 'Change cover';

  @override
  String get eventsDeleteEvent => 'Delete event';

  @override
  String get eventsEditTitleLabel => 'Edit event title';

  @override
  String get eventsEmptyTitle => 'No events yet';

  @override
  String get eventsFilterAllExceptCancelled => 'All except cancelled';

  @override
  String get eventsFilterToComplete => 'Still to complete';

  @override
  String get eventsFilterTooltip => 'Filter events';

  @override
  String get eventsFilterWithoutFinalReport => 'Without a final report';

  @override
  String eventsFromPostAdded(String title) {
    return 'Added to $title';
  }

  @override
  String get eventsFromPostAddFailed => 'The post could not be added';

  @override
  String get eventsFromPostAllow => 'Allow access';

  @override
  String get eventsFromPostChooseMore => 'Choose more';

  @override
  String eventsFromPostChosen(int count) {
    return '$count chosen';
  }

  @override
  String get eventsFromPostFailed => 'The event could not be saved';

  @override
  String eventsFromPostMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos could not be added',
      one: '1 photo could not be added',
    );
    return '$_temp0';
  }

  @override
  String get eventsFromPostNoAccess => 'Lotti may not see your photos.';

  @override
  String get eventsFromPostNoPhotos => 'No photos from these days.';

  @override
  String eventsFromPostOnly(String place) {
    return 'Only $place';
  }

  @override
  String get eventsFromPostPhotos => 'Photos from then';

  @override
  String eventsFromPostSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save event with $count photos',
      one: 'Save event with 1 photo',
      zero: 'Save event',
    );
    return '$_temp0';
  }

  @override
  String eventsFromPostSaving(int number, int total) {
    return 'Adding photo $number of $total';
  }

  @override
  String get eventsFromPostSayMore => 'Say more';

  @override
  String get eventsFromPostSomeAccess =>
      'Lotti sees only the photos you allowed.';

  @override
  String get eventsFromPostTell => 'Tell what it was like';

  @override
  String get eventsFromPostThatDay => 'That day';

  @override
  String get eventsFromPostThreeDays => '± 3 days';

  @override
  String get eventsFromPostWeek => '± 1 week';

  @override
  String get eventShareAddCaption => 'Add the description';

  @override
  String eventShareAddPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count photos',
      one: 'Add 1 photo',
    );
    return '$_temp0';
  }

  @override
  String eventShareAddTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count texts',
      one: 'Add 1 text',
    );
    return '$_temp0';
  }

  @override
  String get eventShareAfterEvent => 'Recorded after the event';

  @override
  String get eventShareAll => 'All';

  @override
  String get eventShareChangeSpot => 'Change the spot';

  @override
  String get eventShareChooseSpot => 'Choose the spot';

  @override
  String get eventShareCredit => 'Generated with Lotti';

  @override
  String get eventShareCrop => 'Crop';

  @override
  String eventShareCropTo(String spot) {
    return 'Crop: $spot';
  }

  @override
  String get eventShareFrameBlurred =>
      'The photo is not sharp enough to go closer.';

  @override
  String get eventShareFrameLarger => 'Larger';

  @override
  String get eventShareFramePhoto => 'Zoom in or crop';

  @override
  String get eventShareFrameSmaller => 'Smaller';

  @override
  String get eventShareFrameTitle => 'What should be seen?';

  @override
  String eventShareGets(Object provider) {
    return '$provider gets your words, stop names and times. No photos.';
  }

  @override
  String get eventShareHideMap => 'Hide the map';

  @override
  String get eventShareHidePeople => 'Leave out who was there';

  @override
  String get eventShareHideReport => 'Hide your report';

  @override
  String eventShareMoveBefore(String stop, String other) {
    return 'Move $stop before $other';
  }

  @override
  String eventShareMoveFirst(Object stop) {
    return 'Move $stop to the start';
  }

  @override
  String eventShareMoveLast(String stop) {
    return 'Move $stop to the end';
  }

  @override
  String get eventShareNameStop => 'Name this stop';

  @override
  String eventShareNameStopAt(String time) {
    return 'Name of the stop at $time';
  }

  @override
  String get eventShareNoConnection => 'Needs a connection';

  @override
  String get eventShareNone => 'None';

  @override
  String get eventShareNotWritten => 'Said or imported';

  @override
  String eventSharePageNumber(int page, int pages) {
    return 'Page $page of $pages';
  }

  @override
  String eventSharePageOf(int page, int pages) {
    return '$page of $pages';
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
  String get eventSharePause => 'Pause';

  @override
  String get eventSharePdf => 'PDF';

  @override
  String get eventSharePlay => 'Play';

  @override
  String get eventSharePreview => 'Preview';

  @override
  String eventShareProposal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes',
      one: '1 change',
    );
    return '$_temp0';
  }

  @override
  String get eventShareRemoveCaption => 'Remove the description';

  @override
  String eventShareRemovePhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remove $count photos',
      one: 'Remove 1 photo',
    );
    return '$_temp0';
  }

  @override
  String eventShareRemoveTexts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remove $count texts',
      one: 'Remove 1 text',
    );
    return '$_temp0';
  }

  @override
  String get eventShareReport => 'Your report';

  @override
  String get eventShareSave => 'Save…';

  @override
  String eventShareSaved(String name) {
    return 'Saved: $name';
  }

  @override
  String get eventShareSayHint => 'What should change?';

  @override
  String get eventShareSayNoModel =>
      'Set up an AI model for this event\'s category to say what should change.';

  @override
  String get eventShareSayNothing =>
      'No change came out of that. Say it another way.';

  @override
  String get eventShareShare => 'Share…';

  @override
  String get eventShareShowMap => 'Show the map';

  @override
  String get eventShareShowPeople => 'Say who was there';

  @override
  String get eventShareShowReport => 'Show your report';

  @override
  String eventShareSlideNumber(int page, int pages) {
    return 'Slide $page of $pages';
  }

  @override
  String get eventShareStory => 'Story';

  @override
  String get eventShareThinking => 'Working it out…';

  @override
  String get eventShareTitle => 'Share summary';

  @override
  String get eventShareWhichPhoto => 'Which photo?';

  @override
  String get eventShareWholePhoto => 'Show the whole photo';

  @override
  String eventShareWith(String people) {
    return 'with $people';
  }

  @override
  String get eventShareZoomIn => 'Zoom in';

  @override
  String eventShareZoomInOn(String spot) {
    return 'Zoom in: $spot';
  }

  @override
  String eventsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get eventsIntensityClear => 'Clearly';

  @override
  String get eventsIntensityDeep => 'Deeply';

  @override
  String get eventsIntensityLight => 'Lightly';

  @override
  String get eventsIntensityQuestion => 'How strongly did you feel it?';

  @override
  String get eventsLanguageLabel => 'Language';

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
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get eventsNewEvent => 'New event';

  @override
  String get eventsNoResults => 'No matching events';

  @override
  String get eventsNoveltyDifferent => 'A bit different';

  @override
  String get eventsNoveltyFirstTime => 'First time';

  @override
  String get eventsNoveltyQuestion => 'How new was it?';

  @override
  String get eventsNoveltyRoutine => 'Routine';

  @override
  String get eventsPageTitle => 'Events';

  @override
  String get eventsPeopleAdd => 'Add people';

  @override
  String get eventsPeopleEdit => 'Edit people';

  @override
  String get eventsPeoplePickerTitle => 'Who was there?';

  @override
  String get eventsPeopleSaveFailed => 'Could not update who was there.';

  @override
  String get eventsPeopleSection => 'People';

  @override
  String get eventsPhotoAnalysisOpen => 'Open the photo\'s analysis';

  @override
  String get eventsPhotoAnalysisOpenEntry => 'Open photo';

  @override
  String get eventsPhotoAnalysisTitle => 'What the photo shows';

  @override
  String eventsPhotoPosition(int index, int count) {
    return 'Photo $index of $count';
  }

  @override
  String get eventsPhotosSection => 'Photos';

  @override
  String get eventsPhotoTilesTooltip => 'Photo tiles';

  @override
  String get eventsPlacesNoneDuringEvent =>
      'No place was recorded between the event\'s start and end.';

  @override
  String get eventsPlacesSection => 'Places';

  @override
  String get eventsPlacesShowAll => 'Show all linked entries';

  @override
  String get eventsProjectAdd => 'Add to project';

  @override
  String get eventsProjectEdit => 'Change project';

  @override
  String get eventsProjectSaveFailed =>
      'Could not change the project of this event.';

  @override
  String eventsRatingStarLabel(int starIndex, int totalStars) {
    return 'Rate $starIndex of $totalStars stars';
  }

  @override
  String get eventsRecapAwaitingContent =>
      'Add a photo or note and the recap will appear here.';

  @override
  String get eventsRecapUnavailable => 'Couldn\'t load the recap.';

  @override
  String get eventsSearchHint => 'Search events';

  @override
  String get eventsSectionUpcoming => 'Upcoming';

  @override
  String get eventsStatusCancelled => 'Cancelled';

  @override
  String get eventsStatusCompleted => 'Completed';

  @override
  String get eventsStatusMissed => 'Missed';

  @override
  String get eventsStatusOngoing => 'Ongoing';

  @override
  String get eventsStatusPickerTitle => 'Status';

  @override
  String get eventsStatusPlanned => 'Planned';

  @override
  String get eventsStatusPostponed => 'Postponed';

  @override
  String get eventsStatusRescheduled => 'Rescheduled';

  @override
  String get eventsStatusTentative => 'Tentative';

  @override
  String get eventsSummaryTitle => 'Summary';

  @override
  String get eventsTasksSection => 'Tasks';

  @override
  String get eventsTimelineEmpty => 'Add photos, notes or a voice memo';

  @override
  String get eventsTimelineNote => 'Note';

  @override
  String get eventsTimelinePhoto => 'Photo';

  @override
  String get eventsTimelineSection => 'Timeline';

  @override
  String get eventsTimelineTimeRecording => 'Time recording';

  @override
  String get eventsTitleHint => 'Event title';

  @override
  String get eventsVoiceNote => 'Voice note';

  @override
  String get favoriteLabel => 'Favorite';

  @override
  String get fileMenuNewEllipsis => 'New ...';

  @override
  String get fileMenuNewEntry => 'New Entry';

  @override
  String get fileMenuNewScreenshot => 'Screenshot';

  @override
  String get fileMenuNewTask => 'Task';

  @override
  String get fileMenuTitle => 'File';

  @override
  String get filterSelectionNoMatches => 'No matches';

  @override
  String get frontChatActionFailed => 'That didn\'t go through. Try again.';

  @override
  String frontChatArchivedRow(int count) {
    return 'Archived chats · $count';
  }

  @override
  String get frontChatArchivedToast => 'Chat archived.';

  @override
  String frontChatCategoryChip(String name) {
    return 'Category for this chat: $name';
  }

  @override
  String get frontChatCategoryEverything => 'Everything';

  @override
  String get frontChatCategorySheetBody =>
      'From here on, the answers in this chat draw on this category only.';

  @override
  String get frontChatCategorySheetMention =>
      'Typing @ in a message narrows just that one question.';

  @override
  String get frontChatCategorySheetTitle => 'Chat in a category';

  @override
  String get frontChatCompanionShow => 'Show companion';

  @override
  String get frontChatDeleteExplanation =>
      'Delete this chat? Its messages are hidden on every device, not erased. Whatever you filed from it stays where it is.';

  @override
  String get frontChatDraftNext => 'Next draft';

  @override
  String frontChatDraftPage(int page, int count) {
    return '$page/$count';
  }

  @override
  String frontChatDraftPageLabel(int page, int count) {
    return 'Draft $page of $count';
  }

  @override
  String get frontChatDraftPrevious => 'Previous draft';

  @override
  String get frontChatDrawerClose => 'Close chats';

  @override
  String get frontChatEmpty =>
      'Ask about a task, a goal, a project or a person, or tell what happened. The right agent answers, and nothing is filed until you tap.';

  @override
  String get frontChatFailedAuthentication =>
      'Your AI provider refused its API key. Check it in Settings.';

  @override
  String get frontChatFailedNetwork =>
      'Couldn\'t reach your AI provider. Check your connection, then try again.';

  @override
  String get frontChatFailedNoAnswer =>
      'The companion didn\'t finish an answer. Try again, or put it another way.';

  @override
  String get frontChatFailedNoModel =>
      'No AI model is set up for the companion. Choose one in Settings.';

  @override
  String get frontChatFailedProvider =>
      'Your AI provider answered with an error. Try again in a moment.';

  @override
  String get frontChatFailedRateLimit =>
      'Your AI provider is limiting requests right now. Wait a moment, then try again.';

  @override
  String get frontChatFailedTimeout =>
      'Your AI provider took too long to answer. Try again.';

  @override
  String frontChatInboxChip(int count) {
    return 'Inbox $count';
  }

  @override
  String get frontChatInboxEmpty => 'Nothing is waiting for you.';

  @override
  String get frontChatInboxTitle => 'Inbox';

  @override
  String get frontChatMessageActions => 'Message actions';

  @override
  String get frontChatMessageBusy => 'Still working on this';

  @override
  String get frontChatMessageBusyHint =>
      'Stop the companion first to edit this message.';

  @override
  String get frontChatMessageCopied => 'Message copied';

  @override
  String get frontChatMessageCopy => 'Copy';

  @override
  String get frontChatMessageEdit => 'Edit';

  @override
  String frontChatMessageSentAt(String day, String time) {
    return '$day, $time';
  }

  @override
  String get frontChatMessageStopped => 'Stopped';

  @override
  String get frontChatNoChats => 'No chats yet. Ask something to start one.';

  @override
  String get frontChatNoMatchingChats => 'No chat title matches.';

  @override
  String get frontChatOlder => 'Older';

  @override
  String get frontChatOpen => 'Ask the companion';

  @override
  String get frontChatPlaceholder => 'Ask anything…';

  @override
  String frontChatPlaceholderScoped(String category) {
    return 'Ask about $category…';
  }

  @override
  String get frontChatPrevious7Days => 'Previous 7 days';

  @override
  String frontChatProfileChanged(String profile) {
    return 'The companion now uses $profile';
  }

  @override
  String get frontChatProfileFollowsDefault =>
      'The companion now follows the Settings default';

  @override
  String get frontChatProfileMenuItem => 'AI profile';

  @override
  String get frontChatProfileUseDefault => 'Settings default';

  @override
  String get frontChatReplayAnswer => 'Say it again';

  @override
  String get frontChatResponding => 'Finding who knows…';

  @override
  String get frontChatRowMenuHint => 'Chat actions';

  @override
  String get frontChatSearchChats => 'Search chats';

  @override
  String get frontChatSpokenAnswers => 'Spoken answers';

  @override
  String get frontChatStarterDueToday => 'What is due today?';

  @override
  String get frontChatStarterOverdue => 'What is overdue?';

  @override
  String get frontChatStarterThisWeek => 'What did I work on this week?';

  @override
  String get frontChatTitle => 'Companion';

  @override
  String get frontChatYesterday => 'Yesterday';

  @override
  String frontDayPlanMore(int count) {
    return '$count more';
  }

  @override
  String get frontDoorActionFailed => 'That did not go through.';

  @override
  String get frontDoorAnswerHidden =>
      'Hidden: it draws on something you can no longer see.';

  @override
  String frontDoorAttribution(String owner) {
    return 'From $owner';
  }

  @override
  String frontDoorAwaitingReply(String owner) {
    return '$owner is still replying…';
  }

  @override
  String get frontDoorChangeDay => 'Change today';

  @override
  String get frontDoorCoverRequested => 'cover art requested';

  @override
  String get frontDoorDayPlanned => 'Today\'s plan changed';

  @override
  String get frontDoorDayProposal => 'Change today\'s plan?';

  @override
  String get frontDoorDeclined => 'Not filed';

  @override
  String get frontDoorEventCreated => 'Made into an event';

  @override
  String frontDoorFailed(String owner) {
    return 'Asking $owner failed.';
  }

  @override
  String get frontDoorFile => 'File it';

  @override
  String frontDoorFiledUnder(String owner) {
    return 'Filed under $owner';
  }

  @override
  String get frontDoorFromJournal => 'From your journal';

  @override
  String get frontDoorInbox => 'Where should this go?';

  @override
  String get frontDoorInboxInstead => 'Where should this go instead?';

  @override
  String get frontDoorIncomplete => 'may be incomplete';

  @override
  String frontDoorInferenceUnavailable(String owner) {
    return '$owner has no working AI setup.';
  }

  @override
  String get frontDoorJournalUnavailable =>
      'No AI setup can answer from your journal.';

  @override
  String get frontDoorKindGoal => 'the goal';

  @override
  String get frontDoorKindOther => 'this';

  @override
  String get frontDoorKindPerson => 'the person';

  @override
  String get frontDoorKindProject => 'the project';

  @override
  String get frontDoorKindTask => 'the task';

  @override
  String get frontDoorLeaveIt => 'Leave it, nothing is made';

  @override
  String get frontDoorLeft => 'Left here in the thread';

  @override
  String get frontDoorMakeEvent => 'Make it an event';

  @override
  String get frontDoorMakeEventHint =>
      'A tentative event titled with your words';

  @override
  String get frontDoorMakePrompt => 'Task with a spec';

  @override
  String get frontDoorMakePromptHint => 'A task, and a spec from your words';

  @override
  String get frontDoorMakeTask => 'Make it a task';

  @override
  String get frontDoorMakeTaskHint =>
      'A task from your words, after a few choices';

  @override
  String get frontDoorNewProject => 'New project…';

  @override
  String get frontDoorNewProjectHint => 'Opens a new project with your words';

  @override
  String frontDoorNoAgent(String owner) {
    return '$owner has no agent to ask yet.';
  }

  @override
  String get frontDoorNoDoor => 'Nowhere to take this yet.';

  @override
  String get frontDoorNotThis => 'Somewhere else';

  @override
  String get frontDoorOpen => 'Open';

  @override
  String get frontDoorProjectCreated => 'Made into a project';

  @override
  String get frontDoorPromptRequested => 'spec requested';

  @override
  String frontDoorProposal(String owner) {
    return 'File this under $owner?';
  }

  @override
  String get frontDoorSavedAsNote => 'Saved as a note';

  @override
  String get frontDoorSaveNote => 'Save as a note';

  @override
  String get frontDoorSaveNoteHint => 'Keeps your words as they are';

  @override
  String get frontDoorSearchingJournal => 'Searching your journal…';

  @override
  String get frontDoorSources => 'Sources';

  @override
  String get frontDoorStartGoal => 'Start a goal…';

  @override
  String get frontDoorStartGoalHint => 'Opens the goal wizard with your words';

  @override
  String get frontDoorSuggested => 'Suggested';

  @override
  String get frontDoorSummaryBased => 'from summaries';

  @override
  String get frontDoorTaskCreated => 'Made into a task';

  @override
  String get frontDoorTryAgain => 'Try again';

  @override
  String get frontDoorUndo => 'Undo';

  @override
  String frontDoorUnfiled(String owner) {
    return 'Taken back out of $owner. File it again?';
  }

  @override
  String frontDoorWalking(String owner) {
    return 'Asking $owner…';
  }

  @override
  String frontDueSectionOverdueAndThrough(String date) {
    return 'Overdue and due through $date';
  }

  @override
  String get frontDueSectionOverdueAndToday => 'Overdue and due today';

  @override
  String frontDueSectionThrough(String date) {
    return 'Due through $date';
  }

  @override
  String get frontLoggedTimeExpand => 'Expand chart';

  @override
  String get frontPreviewCoverDrawing => 'Drawing the cover…';

  @override
  String get frontPreviewCoverFailed => 'The cover could not be drawn';

  @override
  String get frontPreviewPromptFailed => 'The spec could not be written';

  @override
  String get frontPreviewPromptToReview => 'Spec ready to review on the task';

  @override
  String get frontPreviewPromptWriting => 'Writing the spec…';

  @override
  String get frontPullRequestsLinesAdded => 'Lines added';

  @override
  String get frontPullRequestsLinesDeleted => 'Lines deleted';

  @override
  String get frontTaskActions => 'Task actions';

  @override
  String get frontTaskChangeStatus => 'Change status…';

  @override
  String get frontTaskCreatedSpoken => 'Hey, dear, I created that task.';

  @override
  String get frontTaskMoveToProject => 'Move to project…';

  @override
  String get frontTaskReschedule => 'Reschedule…';

  @override
  String get frontTaskSetupAsk => 'Here\'s what I heard. Change anything?';

  @override
  String get frontTaskSetupAskPlain => 'Anything to set before I make it?';

  @override
  String get frontTaskSetupCover => 'Cover art';

  @override
  String get frontTaskSetupCoverGenerate => 'Generate cover art';

  @override
  String get frontTaskSetupCreate => 'Create task';

  @override
  String get frontTaskSetupNoCover => 'No cover art';

  @override
  String get frontTaskSetupPickDate => 'Pick a date…';

  @override
  String get frontTaskSetupToday => 'Today';

  @override
  String get frontTaskSetupTomorrow => 'Tomorrow';

  @override
  String get geminiThinkingModeHighDescription =>
      'Deepest reasoning; can increase latency and cost.';

  @override
  String get geminiThinkingModeHighLabel => 'High';

  @override
  String get geminiThinkingModeLowDescription =>
      'Low reasoning for fast everyday prompts.';

  @override
  String get geminiThinkingModeLowLabel => 'Low';

  @override
  String get geminiThinkingModeMediumDescription =>
      'Balanced reasoning for more careful answers.';

  @override
  String get geminiThinkingModeMediumLabel => 'Medium';

  @override
  String get geminiThinkingModeMinimalDescription =>
      'Fastest setting; Gemini may still think briefly on complex prompts.';

  @override
  String get geminiThinkingModeMinimalLabel => 'Minimal';

  @override
  String get generateCoverArt => 'Generate Cover Art';

  @override
  String get generateCoverArtSubtitle => 'Create image from voice description';

  @override
  String githubAlsoLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Also linked to $count other tasks',
      one: 'Also linked to another task',
    );
    return '$_temp0';
  }

  @override
  String githubAlsoLinkedTo(String title) {
    return 'Also linked to “$title”';
  }

  @override
  String get githubChangeOwed =>
      'Saved on this device. It could not be sent to your other devices yet; Lotti tries again when it next starts.';

  @override
  String get githubCheckOtherDevices => 'Check my other devices';

  @override
  String githubChecksFailing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count checks failing',
      one: '1 check failing',
    );
    return '$_temp0';
  }

  @override
  String get githubChecksHidden =>
      'CI may be incomplete: the token cannot read checks';

  @override
  String get githubChecksPassing => 'Checks passing';

  @override
  String githubChecksProgress(int completed, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$completed of $total checks completed',
      one: '$completed of 1 check completed',
    );
    return '$_temp0';
  }

  @override
  String get githubConnectButton => 'Connect';

  @override
  String githubConnectedAs(String login) {
    return 'Connected as @$login';
  }

  @override
  String githubConnectedToast(String login) {
    return 'Connected to GitHub as @$login';
  }

  @override
  String get githubConnectSaveFailed =>
      'GitHub accepted it, but Lotti couldn\'t save it in this device\'s keychain. Try again.';

  @override
  String get githubConnectSaveFailedTitle => 'Token not stored';

  @override
  String get githubCreateTokenButton => 'Create a token on GitHub';

  @override
  String get githubCreateTokenOpenFailed =>
      'Create the token on github.com under Settings → Developer settings → Personal access tokens.';

  @override
  String get githubCreateTokenOpenFailedTitle => 'Your browser did not open';

  @override
  String get githubDescriptionHeading => 'Description';

  @override
  String get githubDisconnectButton => 'Disconnect';

  @override
  String get githubDisconnectedToast => 'Disconnected from GitHub';

  @override
  String get githubDisconnectFailed =>
      'This device could not remove the token. Try again.';

  @override
  String get githubDisconnectFailedTitle => 'Token not removed';

  @override
  String get githubFailureForbidden =>
      'The token is not allowed to read this. Check its permissions.';

  @override
  String get githubFailureInvalidResponse =>
      'GitHub sent a response Lotti could not read.';

  @override
  String get githubFailureNotFound =>
      'Not found, or your token cannot see this repository.';

  @override
  String get githubFailureNoToken =>
      'Add your GitHub token in Settings → Advanced Settings → GitHub first.';

  @override
  String get githubFailureOffline =>
      'GitHub could not be reached. Check your connection.';

  @override
  String githubFailureRateLimited(String time) {
    return 'GitHub\'s rate limit is reached. Lotti asks again after $time.';
  }

  @override
  String get githubFailureRateLimitedLater =>
      'GitHub\'s rate limit is reached. Try again later.';

  @override
  String get githubFailureServer => 'GitHub had a problem. Try again later.';

  @override
  String get githubFailureUnauthorized =>
      'GitHub rejected the token. It may have expired or been revoked.';

  @override
  String get githubImageActions => 'Image actions';

  @override
  String get githubImageAdded => 'Image added to the task';

  @override
  String get githubImageAddFailed =>
      'The image couldn\'t be added to the task.';

  @override
  String get githubImageAddToTask => 'Add to task';

  @override
  String githubImageLoading(String host) {
    return 'Loading image from $host';
  }

  @override
  String githubImageUnavailable(String host) {
    return 'Couldn\'t load image from $host';
  }

  @override
  String get githubImageViewFullSize => 'View full size';

  @override
  String get githubLinkAlreadyLinked =>
      'This pull request is already linked to this task.';

  @override
  String get githubLinkButton => 'Link';

  @override
  String githubLinkedElsewhere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This pull request is already linked to $count other tasks. Link it to this task as well?',
      one: 'This pull request is already linked to another task. Link it to this task as well?',
    );
    return '$_temp0';
  }

  @override
  String githubLinkedElsewhereNamed(String title) {
    return 'This pull request is already linked to “$title”. Link it to this task as well?';
  }

  @override
  String get githubLinkElsewhereDecline => 'Don\'t link';

  @override
  String get githubLinkHereToo => 'Link here too';

  @override
  String get githubLinkNotAPullRequest => 'That is not a pull request.';

  @override
  String get githubLinkNotGitHub => 'That is not a link to github.com.';

  @override
  String get githubLinkNotStored => 'The link could not be saved. Try again.';

  @override
  String get githubLinkPullRequestTitle => 'Link a pull request';

  @override
  String get githubLinkUrlHint => 'https://github.com/owner/repo/pull/123';

  @override
  String get githubLinkUrlLabel => 'URL or owner/repo#123';

  @override
  String get githubMergeBehind => 'Behind base branch';

  @override
  String get githubMergeBlocked => 'Blocked by branch rules';

  @override
  String get githubMergeConflicts => 'Merge conflicts';

  @override
  String get githubNoDescription => 'This pull request has no description.';

  @override
  String get githubNoSummaryYet => 'Not summarized yet.';

  @override
  String get githubNoTokenFromOtherDevices =>
      'No token has arrived from your other devices yet. On a device that has one, use “Send to my other devices”.';

  @override
  String get githubNotRefreshed => 'Could not refresh';

  @override
  String get githubNotRefreshedYet => 'Not refreshed yet';

  @override
  String get githubOpenOnGitHub => 'Open on GitHub';

  @override
  String githubPickerEmpty(String repository) {
    return 'No open pull request in $repository is left to link.';
  }

  @override
  String get githubPickerLinking => 'Linking pull request';

  @override
  String get githubPickerLoading => 'Loading open pull requests';

  @override
  String get githubPickerNoRepository =>
      'Assign a GitHub repository to this task\'s category to pick from its open pull requests.';

  @override
  String githubPickerOpenIn(String repository) {
    return 'Or pick one from $repository';
  }

  @override
  String get githubPullRequestActions => 'Pull request actions';

  @override
  String githubPullRequestSize(int additions, int deletions) {
    return '$additions lines added, $deletions removed';
  }

  @override
  String get githubPullRequestsTitle => 'Pull requests';

  @override
  String get githubRefreshingPullRequest => 'Refreshing pull request';

  @override
  String get githubRefreshPullRequest => 'Refresh pull request';

  @override
  String get githubRepositoryHelper =>
      'owner/repo, or the repository\'s link on github.com';

  @override
  String get githubRepositoryHint => 'owner/repo';

  @override
  String get githubRepositoryInvalid =>
      'Not a GitHub repository. Write owner/repo.';

  @override
  String get githubRepositoryLabel => 'Repository';

  @override
  String get githubRepositorySectionDescription =>
      'The repository this category\'s tasks work in. When you link a pull request to one of them, you can pick from this repository\'s open pull requests.';

  @override
  String get githubRepositorySectionTitle => 'GitHub';

  @override
  String get githubReviewApproved => 'Approved';

  @override
  String get githubReviewChangesRequested => 'Changes requested';

  @override
  String get githubReviewPending => 'Review requested';

  @override
  String get githubSendFailed =>
      'Could not send it to your other devices. Try again.';

  @override
  String get githubSendToOtherDevices => 'Send to my other devices';

  @override
  String get githubSentToOtherDevices =>
      'Sent. Your other devices pick it up when they next sync.';

  @override
  String get githubStatusClosed => 'Closed';

  @override
  String get githubStatusDraft => 'Draft';

  @override
  String get githubStatusMerged => 'Merged';

  @override
  String get githubStatusOpen => 'Open';

  @override
  String get githubSummarize => 'Summarize';

  @override
  String get githubSummarizeAgain => 'Summarize again';

  @override
  String get githubSummarizing => 'Writing the summary';

  @override
  String get githubSummaryAutomaticOff =>
      'Automatic summaries are off for this task\'s category. Tap Summarize to write one.';

  @override
  String get githubSummaryBusy => 'A summary is already being written.';

  @override
  String get githubSummaryFailed =>
      'The summary couldn\'t be written. Try again.';

  @override
  String get githubSummaryHeading => 'TL;DR';

  @override
  String get githubSummaryNoModel =>
      'There\'s no model set up for this task\'s agent, so nothing can write the summary.';

  @override
  String get githubSummaryOnNextRefresh =>
      'A summary is written the next time this pull request is refreshed, or summarize it now.';

  @override
  String get githubTokenChecksCaveat =>
      'CI checks of private repositories may be incomplete: GitHub gives these tokens no access to check runs.';

  @override
  String get githubTokenHide => 'Hide token';

  @override
  String get githubTokenIntro =>
      'Lotti reads the pull requests you link to tasks with a read-only token from your GitHub account. Create one on GitHub — the permissions are filled in for you — choose your repositories, then paste the token here.';

  @override
  String get githubTokenLabel => 'Personal access token';

  @override
  String get githubTokenPrivacy =>
      'The token syncs end-to-end encrypted to your other devices. Lotti uses it only for requests to api.github.com.';

  @override
  String get githubTokenShow => 'Show token';

  @override
  String get githubTrackPullRequests => 'Pull request tracking';

  @override
  String get githubTrackPullRequestsHint =>
      'Adds a section for the pull requests that implement this task.';

  @override
  String get githubUnlinkPullRequest => 'Unlink pull request';

  @override
  String get goalAddMenuTitle => 'Add to this goal';

  @override
  String get goalAddWriteCheckIn => 'Write a check-in';

  @override
  String get goalAssessmentHistoryTitle => 'Daily reflections';

  @override
  String get goalAssessmentImproving => 'Improving';

  @override
  String get goalAssessmentMeasuredReadOnly =>
      'Measured by Lotti — this part isn’t editable.';

  @override
  String get goalAssessmentMeasuredTitle => 'What Lotti measured';

  @override
  String get goalAssessmentMet => 'Met';

  @override
  String get goalAssessmentMissed => 'Missed';

  @override
  String get goalAssessmentMixed => 'Mixed';

  @override
  String get goalAssessmentNote => 'Note (optional)';

  @override
  String get goalAssessmentPerDimension =>
      'Rate individual dimensions (optional)';

  @override
  String get goalAssessmentRecorded => 'Recorded';

  @override
  String goalAssessmentRecordFor(String dayName) {
    return 'Record for $dayName';
  }

  @override
  String get goalAssessmentReflectToday => 'Reflect on today';

  @override
  String goalAssessmentSpecVersion(int version) {
    return 'Goal v$version applied';
  }

  @override
  String goalAssessmentSuggestedProvenance(String agentName) {
    return '$agentName suggested, you accepted';
  }

  @override
  String get goalAssessmentSuggestedProvenanceGeneric =>
      'Your goal agent suggested, you accepted';

  @override
  String get goalAssessmentSuggestionHint =>
      'Suggested from what was measured — change it if you disagree.';

  @override
  String get goalAssessmentUserProvenance => 'Rated by you';

  @override
  String get goalAssessmentVerdictTitle => 'How did the day go?';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent% of target';
  }

  @override
  String goalBannerHiddenFromBar(String countdown) {
    return 'Hidden from the banner bar · back in $countdown';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Goal banner for $goalTitle';
  }

  @override
  String goalBufferDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days of buffer',
      one: '1 day of buffer',
      zero: 'Buffer runs out today',
    );
    return '$_temp0';
  }

  @override
  String get goalCharterAdd => 'Write about this goal';

  @override
  String get goalCharterHint =>
      'What is this goal for, what matters to you, and how should your coach work with you? For example: ask me one guided question each morning.';

  @override
  String get goalCharterOverBudget =>
      'Your coach can only read the first part of this. Shorten or combine entries so all of it is read.';

  @override
  String get goalCharterRecord => 'Speak about this goal';

  @override
  String get goalCharterRecordingKept =>
      'That couldn\'t be added to this goal. Your recording is saved in the logbook.';

  @override
  String get goalCharterSaveFailed => 'That didn\'t save. Try again.';

  @override
  String get goalCharterTitle => 'About this goal';

  @override
  String get goalChartSevenDayAverage => '7-day average';

  @override
  String get goalChartStepsDaily => 'Steps';

  @override
  String get goalChartStepsPerDay => 'Steps per day';

  @override
  String goalChatEmpty(String agentName) {
    return 'Start a conversation with $agentName.';
  }

  @override
  String get goalChatFailed => 'That didn\'t send.';

  @override
  String get goalChatHistoryError =>
      'Couldn\'t load this conversation right now.';

  @override
  String goalChatMessageFooter(Object author, Object time) {
    return '$author · $time';
  }

  @override
  String goalChatMessageSemantics(String author, String time, String message) {
    return '$author, $time: $message';
  }

  @override
  String get goalChatPageTitle => 'Conversation';

  @override
  String goalChatPlaceholder(String agentName) {
    return 'Talk to $agentName…';
  }

  @override
  String goalChatResponding(String agentName) {
    return '$agentName is replying…';
  }

  @override
  String goalChatTalkTo(String agentName) {
    return 'Talk to $agentName';
  }

  @override
  String get goalChatTalkToAgent => 'Talk to agent';

  @override
  String get goalChatTalkToCoach => 'Talk to your coach';

  @override
  String get goalChatYou => 'You';

  @override
  String get goalCheckInAddTime => 'Add time';

  @override
  String get goalCheckInAddVoiceNote => 'Add a voice note';

  @override
  String get goalCheckInClose => 'Close';

  @override
  String get goalCheckInDayAction => 'Move recording';

  @override
  String get goalCheckInDayChange => 'Change the day this check-in is about';

  @override
  String get goalCheckInDayRecorded => 'The day it was recorded';

  @override
  String get goalCheckInDayTitle => 'Which day?';

  @override
  String goalCheckInDimensionsRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dimensions rated',
      one: '1 dimension rated',
    );
    return '$_temp0';
  }

  @override
  String get goalCheckInDiscardDraft => 'Discard draft';

  @override
  String get goalCheckInDraftLocal => 'Close keeps a draft on this device.';

  @override
  String get goalCheckInDraftRestored => 'Draft restored';

  @override
  String get goalCheckInHideTimer => 'Hide timer';

  @override
  String get goalCheckInKindNote => 'Note';

  @override
  String get goalCheckInKindReflection => 'Daily reflection';

  @override
  String get goalCheckInKindVoice => 'Voice check-in';

  @override
  String goalCheckInMinutes(int count) {
    return '$count min';
  }

  @override
  String get goalCheckInNoteKeptSeparate =>
      'Kept separate from your typed note';

  @override
  String goalCheckInRecordedOn(String date, String time) {
    return 'Recorded $date, $time';
  }

  @override
  String get goalCheckInRecorderBusyBody =>
      'Stop it here and it is saved where it was started. Then you can speak.';

  @override
  String get goalCheckInSave => 'Save check-in';

  @override
  String get goalCheckInsEmptyInvitation =>
      'Tell your coach what is actually going on — thirty seconds, in your own words, whenever it is worth saying.';

  @override
  String get goalCheckInSessionEdit => 'Edit time';

  @override
  String get goalCheckInSessionPause => 'Pause';

  @override
  String goalCheckInSessionPaused(String elapsed) {
    return 'Paused · $elapsed';
  }

  @override
  String get goalCheckInSessionResume => 'Resume';

  @override
  String goalCheckInSessionRunning(String elapsed) {
    return 'Reflecting · $elapsed';
  }

  @override
  String get goalCheckInShowTimer => 'Show timer';

  @override
  String get goalCheckInsLoadFailed => 'Your check-ins didn\'t load.';

  @override
  String get goalCheckInsSeeAll => 'See all check-ins';

  @override
  String get goalCheckInsTitle => 'Check-ins';

  @override
  String goalCheckInsTitleWithCount(int count) {
    return 'Check-ins · $count';
  }

  @override
  String get goalCheckInStopRunning => 'Stop that recording';

  @override
  String get goalCheckInTimeQuickPickHint => 'How long did this check-in take?';

  @override
  String goalCheckInTimeSemanticsLabel(String label) {
    return 'Time spent: $label';
  }

  @override
  String get goalCheckInTimeSpentTitle => 'Time spent';

  @override
  String goalCheckInTimeSpentValue(String label) {
    return 'Time spent · $label';
  }

  @override
  String get goalCheckInTranscriptionOff =>
      'Automatic updates are off for this goal, so your check-in was not transcribed. Tap Retry to transcribe it now.';

  @override
  String get goalCheckInUnderAMinute => '< 1 min';

  @override
  String get goalCheckInWritePlaceholder => 'What is going on?';

  @override
  String goalCoachBehind(String title, int done, int target) {
    return '$title is behind: $done of $target.';
  }

  @override
  String goalCoachNeedYou(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count goals need you today.',
      one: 'One goal needs you today.',
    );
    return '$_temp0';
  }

  @override
  String get goalCoachNothingToday => 'Nothing needs you today.';

  @override
  String get goalCoachPlayAloud => 'Play aloud';

  @override
  String get goalCoachTitle => 'Your coach';

  @override
  String get goalCoachTodayDone => 'That is today done.';

  @override
  String get goalCoarseHealthBehind => 'Behind';

  @override
  String get goalCoarseHealthNotEnoughData => 'Not enough data';

  @override
  String get goalCompositeLastSevenDays => 'Last 7 days';

  @override
  String goalCompositeProgressSummary(
    int metCount,
    int dimensionCount,
    int requiredCount,
  ) {
    return 'Yesterday: $metCount of $dimensionCount dimensions · $requiredCount required.';
  }

  @override
  String get goalCompositeProgressTitle => 'The whole goal';

  @override
  String get goalCreateFailed => 'Saving the goal failed — please try again.';

  @override
  String get goalCreateHabitCountLabel => 'Times per 7 days (each habit)';

  @override
  String get goalCreateHabitCountRange => 'The count must be between 1 and 7.';

  @override
  String get goalCreateHabitsLabel => 'Habits to watch';

  @override
  String get goalCreateHabitsLoadFailed =>
      'Couldn\'t load your habits right now — try again in a moment.';

  @override
  String get goalCreateNameLabel => 'Name';

  @override
  String get goalCreateSaveButton => 'Create goal';

  @override
  String get goalCreateStatementLabel => 'Goal statement';

  @override
  String get goalCreateStepsTargetLabel => 'Average steps per day';

  @override
  String get goalCreateTypeHabits => 'Habit routine';

  @override
  String get goalCreateTypeSteps => 'Daily steps (rolling week)';

  @override
  String get goalCreateValidationMissing =>
      'Give the goal a name and at least one criterion.';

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
    return 'Yesterday: $met of $total done.';
  }

  @override
  String goalDaysToRecover(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count successful days needed to recover',
      one: '1 successful day needed to recover',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteConfirmButton => 'Delete goal';

  @override
  String get goalDeleteDialogContent =>
      'This removes the goal and its coach from your list on every device. This can\'t be undone.';

  @override
  String get goalDeleteDialogTitle => 'Delete this goal?';

  @override
  String get goalDeleteMenuItem => 'Delete goal';

  @override
  String goalDetailAlsoInGoal(String goals) {
    return 'Also in $goals';
  }

  @override
  String get goalDetailCompletionRateTitle => 'Goal completion rate';

  @override
  String get goalDetailGoalDaysTitle => 'Goal days';

  @override
  String get goalDetailHealthUnavailable =>
      'Couldn\'t load this goal\'s health right now.';

  @override
  String get goalDetailNoReport =>
      'No report yet. Your coach writes one after the first change that matters.';

  @override
  String get goalDetailNotFound => 'This goal no longer exists.';

  @override
  String goalDetailReadAsOf(String ago) {
    return 'as of $ago';
  }

  @override
  String get goalDetailSayingTitle => 'What your agent is saying';

  @override
  String get goalDetailSignalsTitle => 'Measured';

  @override
  String get goalDetailStatementLabel => 'Your goal';

  @override
  String get goalDetailThisWeekTitle => 'This week';

  @override
  String get goalDetailTimelineTitle => 'Interactions';

  @override
  String get goalDetailUpdateFailed => 'Last update failed';

  @override
  String goalDetailUpdateFailedWithReason(String reason) {
    return 'Last update failed — $reason';
  }

  @override
  String get goalDetailWatchingSignals =>
      'Your coach only sees what is listed here.';

  @override
  String get goalDetailWatchingTitle => 'Watching';

  @override
  String get goalDimensionCategoryTimeSource => 'Tracked category time';

  @override
  String get goalDimensionCheckInTimeSource => 'Time spent checking in';

  @override
  String goalDimensionHabitReading(int currentCount, int targetCount) {
    return '$currentCount of $targetCount this window';
  }

  @override
  String goalDimensionHabitReadingOverTarget(
    int currentCount,
    int targetCount,
  ) {
    return '$currentCount this window · target $targetCount';
  }

  @override
  String goalDimensionHabitReadingOverTargetWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount · target $targetCount · $window';
  }

  @override
  String goalDimensionHabitReadingWindowed(
    int currentCount,
    int targetCount,
    String window,
  ) {
    return '$currentCount of $targetCount · $window';
  }

  @override
  String get goalDimensionHabitSource => 'Habit completions';

  @override
  String get goalDimensionHealthSource => 'Health data';

  @override
  String get goalDimensionLabelTimeSource => 'Tracked time by label';

  @override
  String get goalDimensionMeasurableSource => 'Your measurable';

  @override
  String goalDimensionMetricReading(String currentValue, String targetValue) {
    return '$currentValue of $targetValue';
  }

  @override
  String goalDimensionMetricReadingWithUnit(
    String currentValue,
    String targetValue,
    String unitName,
  ) {
    return '$currentValue of $targetValue $unitName';
  }

  @override
  String get goalDimensionNeedsAttentionStatus => 'Needs attention';

  @override
  String get goalDimensionNoDataNote =>
      'There is not enough data to judge this dimension yet.';

  @override
  String get goalDimensionOnTargetTodayStatus => 'On target today';

  @override
  String get goalDimensionOnTrackStatus => 'On track';

  @override
  String get goalDimensionRecordedByAgent =>
      'Said by you and recorded after your approval.';

  @override
  String goalDimensionRecordedByAgentDetails(
    String agentName,
    String recordedAt,
  ) {
    return 'Said by you, recorded by $agentName, $recordedAt';
  }

  @override
  String goalDimensionRollingAverageRow(String name) {
    return '$name · 7-day average';
  }

  @override
  String goalDominantIssueBadge(Object dimensionName) {
    return '$dimensionName needs attention';
  }

  @override
  String get goalEarlierDayAction => 'Earlier day';

  @override
  String goalEarlierDayMarked(String day) {
    return 'Marked done for $day';
  }

  @override
  String get goalEarlierDaysTitle => 'Mark an earlier day done';

  @override
  String get goalFormAddDimension => 'Add dimension';

  @override
  String get goalFormAddSignal => 'Add something to track';

  @override
  String get goalFormBloodPressureSource =>
      'Systolic and diastolic · mmHg · 7-day average';

  @override
  String get goalFormBriefingLanguageAutomatic => 'Automatic';

  @override
  String goalFormBriefingLanguageAutomaticNamed(String language) {
    return 'Automatic · $language';
  }

  @override
  String get goalFormBriefingLanguageHelper =>
      'The language I write your briefings in. Automatic follows your journal.';

  @override
  String get goalFormBriefingLanguageLabel => 'Briefing language';

  @override
  String goalFormBriefingLanguageSuggestion(String language) {
    return 'Your journal is in $language now.';
  }

  @override
  String goalFormBriefingLanguageUse(String language) {
    return 'Use $language';
  }

  @override
  String goalFormCalendarWeekNote(String habits) {
    return 'Counted Monday to Sunday: $habits.';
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
        '1': 'hour',
        'other': 'hours',
      },
    );
    return '$categoryName: $direction $target $_temp0 per rolling 7 days';
  }

  @override
  String get goalFormCategoryTimeSource =>
      'Tracked time · hours per rolling 7 days';

  @override
  String get goalFormCategoryTimeTarget => 'Hours per rolling 7 days';

  @override
  String get goalFormCheckInMinutesPerDay => 'Minutes per day';

  @override
  String get goalFormCheckInMinutesPerWeek => 'Minutes per week';

  @override
  String get goalFormCheckInsAreSubstanceSubtitle =>
      'Not just whether you checked in.';

  @override
  String get goalFormCheckInsAreSubstanceTitle =>
      'I\'ll answer what you tell me';

  @override
  String goalFormCheckInTimeCadence(num minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$minutesString min of check-ins a day';
  }

  @override
  String get goalFormCheckInTimeSignal =>
      'minutes spent checking in on this goal';

  @override
  String get goalFormCheckInTimeTitle => 'Check-in time';

  @override
  String get goalFormChooseHabit => 'Choose an existing habit';

  @override
  String get goalFormCompositeAll => 'All dimensions';

  @override
  String get goalFormCompositeAllHint =>
      'Strictest — every dimension must be met.';

  @override
  String get goalFormCompositeAny => 'Any dimension';

  @override
  String get goalFormCompositeAnyHint =>
      'Loosest — one met dimension is enough.';

  @override
  String goalFormCompositeAtLeast(int requiredCount, int dimensionCount) {
    return 'At least $requiredCount of $dimensionCount';
  }

  @override
  String get goalFormCompositeAtLeastHint =>
      'Choose how many dimensions must be met.';

  @override
  String get goalFormCompositeRule => 'How this goal comes together';

  @override
  String get goalFormConfirmTitle => 'Meet your coach';

  @override
  String get goalFormContinue => 'Continue';

  @override
  String get goalFormCostHonesty =>
      'Uses your configured AI provider. You can see what it has cost anytime on this goal\'s page.';

  @override
  String get goalFormDecreaseTarget => 'Decrease weekly target';

  @override
  String get goalFormDefaultPersonaName => 'Juno';

  @override
  String get goalFormDiastolicTarget => 'Diastolic (mmHg)';

  @override
  String get goalFormDirectionAtLeast => 'At least';

  @override
  String get goalFormDirectionAtMost => 'No more than';

  @override
  String get goalFormDiscardChangesMessage =>
      'Discard your changes to this goal? The saved version stays as it is.';

  @override
  String get goalFormEditTitle => 'Edit goal';

  @override
  String goalFormEditVersion(int version) {
    return 'This starts version $version. Your history is kept.';
  }

  @override
  String get goalFormExampleGym => 'gym twice a week';

  @override
  String get goalFormExampleHealth => 'keep my blood pressure under control';

  @override
  String get goalFormExampleRead => 'read before bed';

  @override
  String get goalFormExampleWalk => 'walk more';

  @override
  String get goalFormFooter =>
      'You can rename, retarget, pause or delete this goal anytime.';

  @override
  String get goalFormGenericIntentionWords =>
      'and,consistent,consistently,daily,day,days,each,every,goal,habit,month,monthly,months,per,regular,regularly,routine,time,times,week,weekly,weeks,year,yearly,years';

  @override
  String get goalFormGoalNameLabel => 'Goal name';

  @override
  String get goalFormGoalSectionTitle => 'Your goal';

  @override
  String goalFormHabitCadence(String habit, int count) {
    return '$habit ($count of the last 7 days)';
  }

  @override
  String get goalFormHabitSignal => 'counts when you tick the habit';

  @override
  String get goalFormHealthBloodPressureDiastolic => 'Diastolic blood pressure';

  @override
  String get goalFormHealthBloodPressureSystolic => 'Systolic blood pressure';

  @override
  String goalFormHealthCadence(
    String healthName,
    String direction,
    String target,
    String unitName,
  ) {
    return '$healthName: 7-day average $direction $target $unitName';
  }

  @override
  String get goalFormHealthData => 'Health data';

  @override
  String get goalFormHealthReadingsSignal => 'uses your measured readings';

  @override
  String goalFormHealthSource(String unitName) {
    return 'Health data · $unitName · 7-day average';
  }

  @override
  String goalFormHealthTarget(String unitName) {
    return 'Target ($unitName)';
  }

  @override
  String get goalFormHealthWeight => 'Weight';

  @override
  String get goalFormIncreaseTarget => 'Increase weekly target';

  @override
  String get goalFormIntentionHelper =>
      'Say it your way — this is how your coach will talk about it.';

  @override
  String get goalFormIntentionHint =>
      'Get to the gym twice a week, and keep up my morning exercises.';

  @override
  String get goalFormIntentionPrompt => 'What do you want to work toward?';

  @override
  String goalFormLabelTimeCadence(
    String labelName,
    String direction,
    String target,
  ) {
    String _temp0 = intl.Intl.selectLogic(
      target,
      {
        '1': 'hour',
        'other': 'hours',
      },
    );
    return '$labelName: $direction $target $_temp0 per day';
  }

  @override
  String get goalFormLabelTimeSource =>
      'Tracked time with this label · hours per day';

  @override
  String get goalFormLabelTimeTarget => 'Hours per day';

  @override
  String get goalFormMappingIntro =>
      'Choose what counts and set the targets that fit your goal.';

  @override
  String get goalFormMappingTitle => 'Here’s what I can watch';

  @override
  String goalFormMeasurableCadence(String measurableName, String target) {
    return '$measurableName: $target per rolling week';
  }

  @override
  String goalFormMeasurableSource(String unitName) {
    return 'Your measurable · $unitName';
  }

  @override
  String get goalFormMeasurementVerbs =>
      'measure,measures,measured,measuring,track,tracks,tracked,tracking,log,logs,logged,logging,check,checks,checked,checking,record,records,recorded,recording,monitor,monitors,monitored,monitoring,note,notes,noted,noting,take,takes,taking,took,taken,measurement,measurements,reading,readings,read,reads';

  @override
  String get goalFormNoHabits => 'No active habits are available yet.';

  @override
  String get goalFormOpenHabits => 'Create a habit first';

  @override
  String get goalFormPersonaLabel => 'Coach\'s name';

  @override
  String get goalFormPreservedCriteriaSummary =>
      'What is tracked and its schedule will be kept exactly as they are.';

  @override
  String goalFormProgress(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get goalFormRefusalBody =>
      'Add something to track: a habit, a measurement or time spent checking in.';

  @override
  String get goalFormRefusalTitle => 'How would you like to track this?';

  @override
  String goalFormRestatement(String signals) {
    return 'I’ll watch $signals.';
  }

  @override
  String get goalFormRollingNote =>
      'Weekly targets count today and the previous 6 days.';

  @override
  String get goalFormRollingNoteOthers =>
      'Other weekly targets count today and the previous 6 days.';

  @override
  String get goalFormSaveChanges => 'Save new version';

  @override
  String get goalFormStatementInWordsLabel => 'In your words';

  @override
  String get goalFormStatementLabel => 'Your goal, in your words';

  @override
  String goalFormStepsCadence(String target) {
    return '$target steps a day on average over 7 days';
  }

  @override
  String get goalFormStepsDailyTarget => 'Daily target';

  @override
  String get goalFormStepsSignal => 'automatic step count';

  @override
  String get goalFormSuggestedSignals => 'Suggested';

  @override
  String get goalFormSystolicTarget => 'Systolic (mmHg)';

  @override
  String get goalFormUnsupportedCriteria =>
      'This goal uses a mapping this editor can’t safely rewrite. You can still rename the goal, its intention and its coach.';

  @override
  String get goalFormValidationIdentity =>
      'Give the goal and its agent a name.';

  @override
  String get goalFormValidationIntention =>
      'Describe what you want to work toward first.';

  @override
  String get goalFormValidationMapping =>
      'Choose at least one thing your coach can actually see.';

  @override
  String get goalFormValidationPersona => 'Give your coach a name.';

  @override
  String get goalFormValidationTarget => 'Set a target to continue.';

  @override
  String get goalFormValidationTitle => 'Give your goal a name.';

  @override
  String goalFormWeeklyTarget(int count) {
    return '$count×/week';
  }

  @override
  String get goalFormYourMeasurables => 'Your measurables';

  @override
  String get goalHabitAdd => 'Add a habit';

  @override
  String get goalHabitCheckOffAction => 'Mark done';

  @override
  String goalHabitCheckOffSuggestion(String dimension) {
    return '$dimension recorded today — check off this habit?';
  }

  @override
  String get goalHabitChecksOff => 'Checked off by';

  @override
  String get goalHabitDays => 'Days already done';

  @override
  String goalHabitDaysDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days already done',
      one: '1 day already done',
    );
    return '$_temp0';
  }

  @override
  String get goalHabitDaysEarlier => 'Show earlier days';

  @override
  String get goalHabitDaysHelp =>
      'Tap a day to add it or take it out. Days you already recorded stay as they are.';

  @override
  String goalHabitDaysSaid(String words) {
    return 'Worked out from “$words”. Please check.';
  }

  @override
  String goalHabitDoneProposalSummary(String title, String day) {
    return 'Mark done: $title, $day';
  }

  @override
  String get goalHabitEveryDay => 'Every day';

  @override
  String get goalHabitExisting => 'Already in your habits';

  @override
  String get goalHabitMakeNew => 'Make a new habit';

  @override
  String goalHabitMatchDone(int count) {
    return 'Done on $count of the last 28 days';
  }

  @override
  String goalHabitMayBe(String name) {
    return 'You may already have it: $name';
  }

  @override
  String get goalHabitMayExist => 'You may already have this one';

  @override
  String get goalHabitName => 'What you do';

  @override
  String get goalHabitPickSignals => 'Choose measurements';

  @override
  String get goalHabitReview => 'Check and change';

  @override
  String get goalHabitTitle => 'Habit';

  @override
  String get goalHealthTrendDown => 'Trending down';

  @override
  String get goalHealthTrendFlat => 'Holding steady';

  @override
  String get goalHealthTrendUp => 'Trending up';

  @override
  String goalHomeCatchUp(String name) {
    return 'Catch-up today: $name';
  }

  @override
  String goalHomeCountDays(int done, int target, int days) {
    return '$done of $target in $days days';
  }

  @override
  String goalHomeCountMonth(int done, int target) {
    return '$done of $target this month';
  }

  @override
  String goalHomeCountWeek(int done, int target) {
    return '$done of $target this week';
  }

  @override
  String get goalHomeGroupAnyDay => 'Any day this week';

  @override
  String get goalHomeGroupNotToday => 'Not today';

  @override
  String goalHomeMarkedDone(String name) {
    return 'Marked done: $name';
  }

  @override
  String goalHomeNextStepOn(String day, String title) {
    return '$day: $title';
  }

  @override
  String goalHomeNextStepSince(String day, String title) {
    return 'Since $day, next step: $title';
  }

  @override
  String goalHomeNextStepToday(String title) {
    return 'Today, next step: $title';
  }

  @override
  String goalHomeTodayItem(String name) {
    return 'Today: $name';
  }

  @override
  String goalHomeToLog(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Today: $count habits to log',
      one: 'Today: 1 habit to log',
    );
    return '$_temp0';
  }

  @override
  String goalHomeToLogAnyDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits to log',
      one: '1 habit to log',
    );
    return '$_temp0';
  }

  @override
  String get goalLogTodayLinkedHint => 'Updates from its linked source';

  @override
  String get goalLogTodayTitle => 'Log today';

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
        'missing': '$date: no value; target $target',
        'met': '$date: $value; target $target; met',
        'other': '$date: $value; target $target; not met',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalMetricLegendOffTarget => 'Off target';

  @override
  String get goalMetricLegendOnTarget => 'On target';

  @override
  String get goalNextStepAdd => 'Add next step';

  @override
  String get goalNextStepAddFailed => 'Could not add the next step.';

  @override
  String get goalNextStepAllDone =>
      'Every step so far is done. What comes next?';

  @override
  String goalNextStepDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count done',
      one: '1 done',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepDue(String date) {
    return 'By $date';
  }

  @override
  String goalNextStepMoreOpen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more to do',
      one: '1 more to do',
    );
    return '$_temp0';
  }

  @override
  String goalNextStepProposalSummary(String title) {
    return 'Next step: $title';
  }

  @override
  String get goalNextStepTitle => 'Next step';

  @override
  String get goalNextStepUntitled => 'Task without a title';

  @override
  String get goalNudgeStatusDismissed => 'Dismissed';

  @override
  String get goalNudgeStatusExpired => 'Expired';

  @override
  String get goalNudgeStatusRetired => 'Retired';

  @override
  String get goalNudgeStatusSuperseded => 'Superseded';

  @override
  String get goalOffTrackNotificationBody => 'A good moment to get back on it.';

  @override
  String goalOffTrackNotificationTitle(String goal) {
    return '$goal is off track';
  }

  @override
  String get goalPageLoadFailed => 'This goal\'s page didn\'t load.';

  @override
  String goalPanelAddTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Add to today',
        'yesterday': 'Add to yesterday',
        'other': 'Add to $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelAlreadyCounted => 'Already counted';

  @override
  String goalPanelAnotherFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Record another for today',
        'yesterday': 'Record another for yesterday',
        'other': 'Record another for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelConfirmFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Confirm for today',
        'yesterday': 'Confirm for yesterday',
        'other': 'Confirm for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCounted => 'Counted';

  @override
  String goalPanelCountedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Counted for today',
        'yesterday': 'Counted for yesterday',
        'other': 'Counted for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelCountedWithout => 'Marked done without a check-in.';

  @override
  String goalPanelDiscardBody(String length) {
    return '$length recorded. It cannot be brought back.';
  }

  @override
  String get goalPanelDontCount => 'Don’t count';

  @override
  String get goalPanelFullRecording => 'Full recording';

  @override
  String get goalPanelHereNow => 'The recording is here now';

  @override
  String get goalPanelKeep => 'Keep it';

  @override
  String goalPanelLastDays(int done, int days) {
    return '$done of the last $days days';
  }

  @override
  String get goalPanelListen => 'Listen';

  @override
  String get goalPanelMoveAfterStop => 'You can move it after you stop.';

  @override
  String get goalPanelMoveCounted =>
      'Nothing is replaced. It counts for the day you pick.';

  @override
  String goalPanelMoveTo(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Move it to today',
        'yesterday': 'Move it to yesterday',
        'other': 'Move it to $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelMoveWaiting =>
      'Nothing is replaced. You confirm it afterwards.';

  @override
  String get goalPanelNothingYet => 'Nothing yet';

  @override
  String get goalPanelOpenNote => 'Open note';

  @override
  String get goalPanelOwnWords => 'In your words';

  @override
  String goalPanelPausedFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Paused for today',
        'yesterday': 'Paused for yesterday',
        'other': 'Paused for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Record for today',
        'yesterday': 'Record for yesterday',
        'other': 'Record for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingFor(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Recording for today',
        'yesterday': 'Recording for yesterday',
        'other': 'Recording for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String goalPanelRecordingWaiting(String day, String weekday) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        'today': 'Review recording for today',
        'yesterday': 'Review recording for yesterday',
        'other': 'Review recording for $weekday',
      },
    );
    return '$_temp0';
  }

  @override
  String get goalPanelSavedAdd => 'Saved, but not added yet.';

  @override
  String get goalPanelSavedConfirm => 'Saved. Confirm to count it.';

  @override
  String goalPanelSavedConfirmFirst(int count) {
    return 'Saved. 1 of $count to confirm.';
  }

  @override
  String get goalPanelSummary => 'Summary';

  @override
  String get goalPanelSummaryComing =>
      'In your words. A summary is on its way.';

  @override
  String goalPatternBusiestHour(String hour) {
    return 'Most sessions start around $hour:00. Open Insights for deeper analysis.';
  }

  @override
  String get goalPatternTitle => 'Timing pattern';

  @override
  String get goalPendingProposalBadge => 'Proposal awaiting review';

  @override
  String get goalPickerSearchHint => 'Search goals';

  @override
  String get goalProgressAgesOut => 'ages out tonight';

  @override
  String goalProgressCompactSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count successful days in the trailing seven-day window',
      one: '1 successful day in the trailing seven-day window',
      zero: 'No successful days in the trailing seven-day window',
    );
    return '$_temp0';
  }

  @override
  String get goalProgressDone => 'done · target met';

  @override
  String get goalProgressHabitDayNoEntry => 'No entry';

  @override
  String goalProgressHabitDaySemantics(String date, String outcome) {
    return '$date: $outcome';
  }

  @override
  String goalProgressHabitTarget(int count) {
    return '$count× per 7 days';
  }

  @override
  String goalProgressHabitTargetWindow(int count, String window) {
    return '$count× · $window';
  }

  @override
  String get goalProgressPartial => 'done · target not met yet';

  @override
  String get goalProgressStripLoading => 'Daily record still loading';

  @override
  String get goalProgressToday => 'today';

  @override
  String get goalPromiseAdd => 'Add a promise';

  @override
  String get goalPromiseEdit => 'Change your promise';

  @override
  String get goalPromiseKeep => 'I kept it today';

  @override
  String goalPromiseKeptCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kept $count times this week',
      one: 'Kept once this week',
    );
    return '$_temp0';
  }

  @override
  String get goalPromiseKeptToday => 'Kept today';

  @override
  String get goalPromiseThenHint =>
      'I put on my shoes and walk for ten minutes';

  @override
  String get goalPromiseThenLabel => 'What I do then';

  @override
  String get goalPromiseTitle => 'Your promise';

  @override
  String get goalPromiseWhenHint => 'When I want to skip a run';

  @override
  String get goalPromiseWhenLabel => 'When it gets hard';

  @override
  String get goalQuestionBannerCta => 'Answer in chat';

  @override
  String get goalQuestionBannerHeadline => 'Your coach has a question';

  @override
  String get goalQuestionDismiss => 'Dismiss the question';

  @override
  String get goalReadingAboveTarget => 'Above target';

  @override
  String goalReadingAboveTargetNamed(String name) {
    return '$name: above target';
  }

  @override
  String goalReadingAverage(String average, int count, String target) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$average on average, from $_temp0 of readings. Target: $target.';
  }

  @override
  String get goalReadingBelowTarget => 'Below target';

  @override
  String goalReadingBelowTargetNamed(String name) {
    return '$name: below target';
  }

  @override
  String goalReadingFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0 of readings so far. Readings on a few more days make a fair average.';
  }

  @override
  String goalReadingFewNamed(String name) {
    return '$name: too few readings';
  }

  @override
  String goalReadingNone(String date) {
    return 'No reading lately. The last one is from $date.';
  }

  @override
  String get goalReadingOnTarget => 'On target';

  @override
  String get goalRecordOfferConflict =>
      'You already logged this measurable on one of these days. Ask what should be kept before recording anything.';

  @override
  String get goalRecordOfferDeselectRow => 'Deselect row';

  @override
  String get goalRecordOfferDismiss => 'Dismiss';

  @override
  String get goalRecordOfferEstimatedSplit =>
      'Estimated split — edit if needed';

  @override
  String get goalRecordOfferIntro =>
      'I found a quantity in what you said. Check the values before anything is recorded.';

  @override
  String get goalRecordOfferInvalidValue => 'Enter a value greater than zero.';

  @override
  String get goalRecordOfferNothingSelected =>
      'Choose at least one row to record.';

  @override
  String goalRecordOfferOverline(String agentName, String measurableName) {
    return '$agentName offers · record to $measurableName';
  }

  @override
  String goalRecordOfferProvenance(String agentName) {
    return 'Said by you, recorded by $agentName';
  }

  @override
  String goalRecordOfferReceipt(int entryCount, String agentName) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount entries',
      one: '1 entry',
    );
    return 'Recorded · $_temp0 · said by you, recorded by $agentName';
  }

  @override
  String goalRecordOfferRecordMany(int entryCount) {
    String _temp0 = intl.Intl.pluralLogic(
      entryCount,
      locale: localeName,
      other: '$entryCount entries',
      one: '1 entry',
    );
    return 'Record $_temp0';
  }

  @override
  String get goalRecordOfferRecordOne => 'Record entry';

  @override
  String get goalRecordOfferSelectRow => 'Select row';

  @override
  String goalReliabilityWeeks(int achieved) {
    return '$achieved / 6 weeks';
  }

  @override
  String goalReportReflectionAnswers(String dates) {
    return 'About your check-ins on $dates';
  }

  @override
  String get goalReportSectionChange => 'Latest change';

  @override
  String get goalReportSectionCoverage => 'Data coverage';

  @override
  String get goalReportSectionNext => 'What\'s next';

  @override
  String get goalReportSectionReflection => 'From your check-ins';

  @override
  String get goalReportSectionStanding => 'Where things stand';

  @override
  String get goalReportSectionWindow => 'The wider window';

  @override
  String goalSentTo(String provider) {
    return 'Sent to $provider';
  }

  @override
  String get goalSetupAlsoRemember => 'I will also remember';

  @override
  String goalSetupAtLeast(String measure, String target) {
    return '$measure: at least $target';
  }

  @override
  String goalSetupAtMost(String measure, String target) {
    return '$measure: at most $target';
  }

  @override
  String get goalSetupByHand => 'Fill it in myself';

  @override
  String goalSetupCaption(int number) {
    return 'New goal. Question $number';
  }

  @override
  String get goalSetupCaptionProposal => 'New goal. Last step';

  @override
  String get goalSetupCaptionThinking => 'New goal. Almost done';

  @override
  String get goalSetupChangeAnswer => 'Change my last answer';

  @override
  String goalSetupChangePart(String label, String text) {
    return 'Change $label: $text';
  }

  @override
  String get goalSetupFailed =>
      'I could not put it together just now. Your answers are still here.';

  @override
  String get goalSetupFinish => 'That\'s all';

  @override
  String get goalSetupHabits => 'What you will do';

  @override
  String get goalSetupHeardRight =>
      'Did I hear you right? Change the words if not, then send.';

  @override
  String get goalSetupLessOften => 'Less often';

  @override
  String get goalSetupMakeHabit => 'Make it a habit';

  @override
  String get goalSetupMeasurablesHelp =>
      'Only the ones you pick are sent, by name and unit. Your recorded values stay here.';

  @override
  String get goalSetupMedicineCaution =>
      'This is about changing your medicine, so I left it out of the plan. Please ask your doctor or pharmacist before you change anything.';

  @override
  String get goalSetupMoreOften => 'More often';

  @override
  String get goalSetupMySuggestion => 'My suggestion';

  @override
  String get goalSetupNextThinking => 'Let me think what to ask next.';

  @override
  String get goalSetupNoModel =>
      'I need a model to put your goal together. Choose one in Settings, or fill it in yourself.';

  @override
  String goalSetupNoTarget(String measure) {
    return '$measure: no target yet';
  }

  @override
  String get goalSetupPartGoal => 'Goal';

  @override
  String get goalSetupPartsHint => 'Tap a part to change it.';

  @override
  String get goalSetupPartWatch => 'What we watch';

  @override
  String goalSetupProposalLine(String title) {
    return 'This is your goal: $title. Shall we start?';
  }

  @override
  String get goalSetupQuestionWant => 'What do you want this year?';

  @override
  String get goalSetupQuestionWantHelp =>
      'Say it or write it the way you would tell a friend.';

  @override
  String goalSetupSaved(String answer) {
    return 'Noted: $answer';
  }

  @override
  String get goalSetupSaveFailed => 'That did not work. Nothing is lost.';

  @override
  String get goalSetupShowMeasurables => 'Show the coach my measurements';

  @override
  String get goalSetupSkip => 'Skip this question';

  @override
  String get goalSetupSound => 'Sound';

  @override
  String get goalSetupStart => 'Yes, start';

  @override
  String get goalSetupTargetKilograms => 'Target in kilograms';

  @override
  String get goalSetupTargetLower => 'Lower number';

  @override
  String get goalSetupTargetUpper => 'Upper number';

  @override
  String get goalSetupThinking => 'I am putting your goal together.';

  @override
  String goalSetupTimesPerWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times a week',
      one: 'Once a week',
    );
    return '$_temp0';
  }

  @override
  String get goalSetupTitle => 'New goal';

  @override
  String get goalSetupTryAgain => 'Try again';

  @override
  String goalSetupUpperOverLower(String upper, String lower) {
    return '$upper over $lower';
  }

  @override
  String get goalSetupWatchBloodPressure => 'Blood pressure';

  @override
  String get goalSetupWriteHere => 'Write here';

  @override
  String get goalsLoadFailed => 'Your goals didn\'t load.';

  @override
  String get goalStaysOnDevices => 'Stays on your devices';

  @override
  String goalTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get goalTodayBriefingTitle => 'Today';

  @override
  String get goalTodayRecorded => 'Recorded today';

  @override
  String get goalTodaySessionAnswerDone => 'Done';

  @override
  String get goalTodaySessionAnswerSkipped => 'Skipped today';

  @override
  String get goalTodaySessionBackDay => 'Back to your day';

  @override
  String get goalTodaySessionBackGoals => 'Back to your goals';

  @override
  String goalTodaySessionCaption(int number, int total) {
    return 'Today. Goal $number of $total';
  }

  @override
  String get goalTodaySessionCaptionEnd => 'Today. Finished';

  @override
  String get goalTodaySessionEnd => 'That is today.';

  @override
  String goalTodaySessionEndTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks wait on your day.',
      one: 'One task waits on your day.',
    );
    return '$_temp0';
  }

  @override
  String get goalTodaySessionLater => 'Later today';

  @override
  String get goalTodaySessionOpen => 'Go through goals';

  @override
  String get goalTodaySessionQuestion =>
      'Is it done, or will you do it later today?';

  @override
  String get goalTodaySessionSavedTitle => 'Saved';

  @override
  String get goalTodaySessionSkipToday => 'Skip today';

  @override
  String get goalTryAgain => 'Try again';

  @override
  String get goalUnitHours => 'h';

  @override
  String get goalUnitMinutes => 'min';

  @override
  String get goalUnsupportedCriterionBody =>
      'This goal measures something this version of Lotti cannot read yet, so its progress is not updated here and it cannot be edited on this device. Your other devices keep it current.';

  @override
  String get goalUnsupportedCriterionTitle => 'Update to see this goal in full';

  @override
  String goalWatchingMetric(String windowLabel) {
    return 'Updates from its linked source · $windowLabel';
  }

  @override
  String get goalWindowCalendarMonth => 'calendar month';

  @override
  String get goalWindowCalendarWeek => 'calendar week';

  @override
  String goalWindowRollingDays(int count) {
    return 'rolling $count days';
  }

  @override
  String get goalWindowSingleDay => 'a single day';

  @override
  String get goMenuTitle => 'Go';

  @override
  String get habitActiveFromLabel => 'Start date';

  @override
  String get habitActiveSwitchDescription => 'Shown on the Habits page';

  @override
  String get habitArchivedLabel => 'Archived';

  @override
  String habitAutoCompletedBody(String signal) {
    return 'Checked off automatically from $signal.';
  }

  @override
  String habitAutoCompletedCaption(String signal, String time) {
    return 'Checked off from $signal at $time';
  }

  @override
  String habitAutoCompletedGroupTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habits checked off automatically',
      one: '1 habit checked off automatically',
    );
    return '$_temp0';
  }

  @override
  String habitAutoCompletedLateBody(String signal, String day) {
    return '$signal imported late; counted for $day.';
  }

  @override
  String habitAutoCompletedTitle(String habit) {
    return '✓ $habit done';
  }

  @override
  String get habitAutoPillLabel => 'auto';

  @override
  String get habitCategoryHint => 'Select a category';

  @override
  String get habitCategoryLabel => 'Category';

  @override
  String get habitCloseCompletionLabel => 'Close habit completion';

  @override
  String habitCompleteSemanticLabel(String habit) {
    return 'Record $habit';
  }

  @override
  String get habitCompletionStatusCompleted => 'Completed';

  @override
  String get habitCompletionStatusFailed => 'Failed';

  @override
  String get habitCompletionStatusOpen => 'Open';

  @override
  String get habitCompletionStatusSkipped => 'Skipped';

  @override
  String get habitDeleteConfirm => 'Yes, delete this habit';

  @override
  String get habitDeleteQuestion => 'Do you want to delete this habit?';

  @override
  String get habitEditorAddSignal => 'Add a signal';

  @override
  String get habitEditorBack => 'Back';

  @override
  String get habitEditorCompositeAll => 'All signals';

  @override
  String get habitEditorCompositeAny => 'Any signal';

  @override
  String habitEditorCompositeAtLeast(int count, int total) {
    return 'At least $count of $total';
  }

  @override
  String get habitEditorCompositeChange => 'Change';

  @override
  String get habitEditorCompositeTitle => 'How this habit counts as done';

  @override
  String get habitEditorContinue => 'Continue';

  @override
  String get habitEditorCreateAction => 'Create habit';

  @override
  String get habitEditorCreatedToast => 'Habit created';

  @override
  String get habitEditorCreateTitle => 'New habit';

  @override
  String get habitEditorEditTitle => 'Edit habit';

  @override
  String get habitEditorExampleBloodPressure => 'measure blood pressure';

  @override
  String get habitEditorExampleMedication => 'take medication';

  @override
  String get habitEditorExamplesHint =>
      'Tap an example to start from it — it also pre-selects the matching signal.';

  @override
  String get habitEditorExampleSteps => '6,000 steps';

  @override
  String get habitEditorExampleStrength => 'functional strength training';

  @override
  String get habitEditorManualRowCaption =>
      'you record it from the Habits page';

  @override
  String get habitEditorManualRowTitle => 'I\'ll tick it myself';

  @override
  String get habitEditorNameHeading => 'What do you want to keep doing?';

  @override
  String get habitEditorNameSubtitle =>
      'Name it your way — this is how it reads on your Habits page.';

  @override
  String get habitEditorNotifyCaption =>
      'One notification per day when signals complete it';

  @override
  String get habitEditorNotifyTitle => 'Notify on auto-completion';

  @override
  String get habitEditorPickerEmpty => 'Nothing matches';

  @override
  String get habitEditorPickerHealth => 'Health data';

  @override
  String get habitEditorPickerMeasurables => 'Measurables';

  @override
  String get habitEditorPickerSearchHint =>
      'Search measurables, health data, workouts';

  @override
  String get habitEditorPickerTitle => 'Add a signal';

  @override
  String get habitEditorPickerWorkouts => 'Workouts';

  @override
  String get habitEditorRuleAnyEntry => 'Any entry';

  @override
  String get habitEditorRuleAnyReading => 'Any reading';

  @override
  String get habitEditorRuleAnyWorkout => 'Any workout';

  @override
  String get habitEditorRuleAtLeast => 'at least';

  @override
  String get habitEditorRuleAtMost => 'at most';

  @override
  String get habitEditorRuleDailyAtLeast => 'Daily ≥';

  @override
  String get habitEditorRuleDailyAtMost => 'Daily ≤';

  @override
  String get habitEditorRuleDistance => 'Distance';

  @override
  String get habitEditorRuleDuration => 'Duration';

  @override
  String get habitEditorRuleEnergy => 'Energy';

  @override
  String get habitEditorRuleTotalAtLeast => 'At least';

  @override
  String get habitEditorRuleTotalAtMost => 'At most';

  @override
  String get habitEditorSectionSettings => 'Settings';

  @override
  String get habitEditorSignalsHeading => 'How do we know it\'s done?';

  @override
  String get habitEditorSignalsSubtitle =>
      'Recorded data can check this habit off for you.';

  @override
  String habitEditorStepProgress(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get habitEditorThresholdRequired => 'Enter a value for this rule';

  @override
  String get habitEditorValueBasisEither => 'Either';

  @override
  String get habitEditorValueBasisLabel => 'Compare the threshold with';

  @override
  String get habitEditorValueBasisSevenDayAverage => '7-day average';

  @override
  String get habitEditorValueBasisToday => 'Today';

  @override
  String get habitHealthBloodPressureDiastolic => 'Diastolic blood pressure';

  @override
  String get habitHealthBloodPressureSystolic => 'Systolic blood pressure';

  @override
  String get habitHealthBodyFat => 'Body fat';

  @override
  String get habitHealthBodyMassIndex => 'Body mass index';

  @override
  String get habitHealthDistance => 'Distance';

  @override
  String get habitHealthFlightsClimbed => 'Flights climbed';

  @override
  String get habitHealthHeartRateVariability => 'Heart rate variability';

  @override
  String get habitHealthRestingHeartRate => 'Resting heart rate';

  @override
  String get habitHealthSleepAsleep => 'Sleep';

  @override
  String get habitHealthSleepAwake => 'Awake in bed';

  @override
  String get habitHealthSleepDeep => 'Deep sleep';

  @override
  String get habitHealthSleepInBed => 'Time in bed';

  @override
  String get habitHealthSleepLight => 'Light sleep';

  @override
  String get habitHealthSleepRem => 'REM sleep';

  @override
  String get habitHealthSteps => 'Steps';

  @override
  String get habitHealthWalkingHeartRate => 'Walking heart rate';

  @override
  String get habitHealthWeight => 'Weight';

  @override
  String habitHeatmapDaySemantic(String date, int done, int total) {
    return '$date, $done of $total done';
  }

  @override
  String get habitLogOtherDayHint => 'Hold to log another day';

  @override
  String get habitMedicineDescription =>
      'Recorded as taken or skipped, without a streak. Notifications never name it.';

  @override
  String get habitMedicineLabel => 'This is a medicine';

  @override
  String habitMedicineLateBody(String day) {
    return 'Counted for $day. Open Lotti to see what it is for.';
  }

  @override
  String get habitMedicineOpenToday => 'Not recorded today';

  @override
  String get habitMedicineReminderBody => 'Open Lotti to see what it is for.';

  @override
  String get habitMedicineReminderTitle => 'A reminder from you';

  @override
  String get habitMedicineSkipped => 'Skipped';

  @override
  String get habitMedicineSkippedToday => 'Skipped today';

  @override
  String get habitMedicineSource => 'Medicine';

  @override
  String get habitMedicineTaken => 'Taken';

  @override
  String get habitMedicineTakenToday => 'Taken today';

  @override
  String get habitNotRecordedLabel => 'Not recorded';

  @override
  String get habitPriorityLabel => 'Priority';

  @override
  String habitReflectInGoal(String goal) {
    return 'Reflect on this day in $goal';
  }

  @override
  String get habitsAboveGoal => 'On track';

  @override
  String habitsActiveHabitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active habits',
      one: '1 active habit',
    );
    return '$_temp0';
  }

  @override
  String get habitsAllDoneToday => 'All done today';

  @override
  String get habitsChartUseDynamicBaseline => 'Use dynamic baseline';

  @override
  String get habitsChartUseZeroBaseline => 'Use zero baseline';

  @override
  String get habitsCompletedHeader => 'Completed';

  @override
  String get habitsCompletionRateTitle => 'Completion rate';

  @override
  String get habitsConsistencyTitle => 'Consistency';

  @override
  String habitsDayFailedPercent(int percent) {
    return '$percent% recorded fails';
  }

  @override
  String habitsDaySkippedPercent(int percent) {
    return '$percent% skipped';
  }

  @override
  String habitsDaySuccessfulPercent(int percent) {
    return '$percent% successful';
  }

  @override
  String get habitsDoneTodayLabel => 'Habits done today';

  @override
  String get habitSectionOptionsTitle => 'Options';

  @override
  String get habitsFilterAll => 'All';

  @override
  String get habitsFilterCompleted => 'Done';

  @override
  String get habitsFilterOpenNow => 'Due';

  @override
  String get habitsFilterPendingLater => 'Later';

  @override
  String get habitsGoalLineLabel => 'Goal';

  @override
  String get habitsHeatmapEmpty =>
      'Add a habit to start building your consistency';

  @override
  String get habitsHeatmapLess => 'Less';

  @override
  String get habitsHeatmapMore => 'More';

  @override
  String get habitSheetAutoCompletedBanner =>
      'Auto-completed — the signals are recorded. Add a comment or just Record.';

  @override
  String get habitShowAlertAtLabel => 'Show alert at';

  @override
  String get habitShowFromLabel => 'Show from';

  @override
  String get habitSignalAnyEntry => 'any entry';

  @override
  String get habitSignalAnyReading => 'any reading';

  @override
  String get habitSignalAnyWorkout => 'any workout';

  @override
  String get habitSignalHabitDone => 'habit done';

  @override
  String get habitSignalRecordOther => 'Other';

  @override
  String habitSignalSevenDayAverage(String value) {
    return '7-day average: $value';
  }

  @override
  String habitSignalStatusDone(String target) {
    return '$target · done';
  }

  @override
  String habitSignalStatusNotYet(String target) {
    return '$target · not yet';
  }

  @override
  String habitSignalStatusSoFar(String target, String value) {
    return '$target · $value so far';
  }

  @override
  String habitSignalToday(String value) {
    return 'today: $value';
  }

  @override
  String get habitSignalTodayLogged => 'today: logged';

  @override
  String get habitSignalTodayNone => 'today: —';

  @override
  String habitsLaggardHint(String habit, int kept, int active) {
    return '$habit — kept $kept of $active';
  }

  @override
  String get habitsOpenHeader => 'Due now';

  @override
  String get habitsPendingLaterHeader => 'Later today';

  @override
  String habitsPointsToGoal(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points pts to goal',
      one: '1 pt to goal',
    );
    return '$_temp0';
  }

  @override
  String get habitsRecordButton => 'Record';

  @override
  String get habitsRollingAverageLabel => '7-day Ø';

  @override
  String get habitsStartStreakToday => 'Start a streak today';

  @override
  String habitsStreakLongCount(int count) {
    return '$count on a 7-day streak';
  }

  @override
  String habitsStreakShortCount(int count) {
    return '$count on a 3-day streak';
  }

  @override
  String get habitsTapForBreakdown => 'Tap a day for the breakdown';

  @override
  String habitsToGoCount(int count) {
    return '$count to go';
  }

  @override
  String habitStreakDaysSemantic(int count) {
    return '$count-day streak';
  }

  @override
  String get habitsVsPreviousWeek => 'vs previous week';

  @override
  String get habitUnitKilocalories => 'kcal';

  @override
  String get habitUnitKilometres => 'km';

  @override
  String get habitUnitMinutes => 'min';

  @override
  String get helpMenuCommandPalette => 'Command Palette…';

  @override
  String get helpMenuKeyboardShortcuts => 'Keyboard Shortcuts…';

  @override
  String get helpMenuTitle => 'Help';

  @override
  String get historyCustomRangeEndTitle => 'End date';

  @override
  String historyCustomRangeLabel(String start, String end) {
    return '$start – $end';
  }

  @override
  String get historyCustomRangeStartTitle => 'Start date';

  @override
  String get historyDeleteConfirmAction => 'Remove';

  @override
  String get historyDeleteConfirmMessage =>
      'This visit is removed for good. The item itself stays as it is.';

  @override
  String get historyDeleteConfirmTitle => 'Remove from history?';

  @override
  String get historyDeleteTooltip => 'Remove from history';

  @override
  String get historyEmptyHint =>
      'Tasks, entries and projects you open show up here.';

  @override
  String get historyEmptyTitle => 'Nothing here yet';

  @override
  String get historyEntityGone => 'No longer available';

  @override
  String get historyLoadError => 'Couldn\'t load your history.';

  @override
  String get historyNoMatchesHint =>
      'Try another search or a wider time range.';

  @override
  String get historyNoMatchesTitle => 'No matches';

  @override
  String get historyRangeAllTime => 'All time';

  @override
  String get historyRangeCustom => 'Custom';

  @override
  String get historyRangeLast30Days => '30 days';

  @override
  String get historyRangeLast7Days => '7 days';

  @override
  String get historyRangeLast90Days => '90 days';

  @override
  String get historySearchHint => 'Search history';

  @override
  String historyTimestampToday(String time) {
    return 'Today, $time';
  }

  @override
  String historyTimestampYesterday(String time) {
    return 'Yesterday, $time';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get historyUntitled => 'Untitled';

  @override
  String get homeWidgetHabits => 'Habits today';

  @override
  String homeWidgetMore(int count) {
    return '+$count more';
  }

  @override
  String get homeWidgetNoHabits => 'No habits today';

  @override
  String get homeWidgetNote => 'Note';

  @override
  String get homeWidgetNothingDue => 'Nothing due';

  @override
  String get homeWidgetOff => 'Turn on widgets in Lotti';

  @override
  String get homeWidgetOverdue => 'Overdue';

  @override
  String get homeWidgetPhoto => 'Photo';

  @override
  String get homeWidgetStale => 'Open Lotti to refresh';

  @override
  String get homeWidgetTask => 'Task';

  @override
  String get homeWidgetTasksDue => 'Tasks due';

  @override
  String get homeWidgetToday => 'Today';

  @override
  String get homeWidgetVoice => 'Voice';

  @override
  String get imageGenerationError => 'Failed to generate image';

  @override
  String get imageGenerationGenerating => 'Generating image...';

  @override
  String get imageGenerationProviderRejectedTitle =>
      'The image provider rejected this request';

  @override
  String imageGenerationWithReferences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Using $count reference images',
      one: 'Using 1 reference image',
      zero: 'No reference images',
    );
    return '$_temp0';
  }

  @override
  String get imagePromptGenerationCardTitle => 'AI Image Prompt';

  @override
  String get imagePromptGenerationCopiedSnackbar =>
      'Image prompt copied to clipboard';

  @override
  String get imagePromptGenerationCopyButton => 'Copy Prompt';

  @override
  String get imagePromptGenerationCopyTooltip =>
      'Copy image prompt to clipboard';

  @override
  String get imagePromptGenerationExpandTooltip => 'Show full prompt';

  @override
  String get imagePromptGenerationFullPromptLabel => 'Full Image Prompt:';

  @override
  String get images => 'Images';

  @override
  String get imageViewerDownloadFailed => 'Could not save image';

  @override
  String get imageViewerDownloadingTooltip => 'Saving image';

  @override
  String get imageViewerDownloadPermissionDenied =>
      'Photo access denied — enable it in Settings';

  @override
  String imageViewerDownloadSaved(String fileName) {
    return 'Saved $fileName';
  }

  @override
  String get imageViewerDownloadSavedToGallery => 'Saved to Photos';

  @override
  String get imageViewerDownloadTooltip => 'Download image';

  @override
  String get imageViewerNextTooltip => 'Next image';

  @override
  String get imageViewerPreviousTooltip => 'Previous image';

  @override
  String get inactiveLabel => 'Inactive';

  @override
  String get inactiveSwitchDescription =>
      'Can be chosen for new entries when on';

  @override
  String get inferenceProfileAudioPostProcessing => 'Audio post-processing';

  @override
  String get inferenceProfileAudioPostProcessingUsesThinking =>
      'Uses default model when unset';

  @override
  String get inferenceProfileChat => 'Chat model';

  @override
  String get inferenceProfileChatUsesThinking =>
      'Uses default model when unset';

  @override
  String get inferenceProfileChooseModelTitle => 'Choose a model';

  @override
  String get inferenceProfileChooseTitle => 'Choose an inference profile';

  @override
  String get inferenceProfileCreateTitle => 'Create Profile';

  @override
  String get inferenceProfileDefaultModelHelper =>
      'Agents wake on this model. Chat and audio post-processing use it when left empty.';

  @override
  String get inferenceProfileDescriptionLabel => 'Description';

  @override
  String get inferenceProfileDesktopOnly => 'Desktop Only';

  @override
  String get inferenceProfileDesktopOnlyDescription =>
      'Only available on desktop platforms (e.g. for local models)';

  @override
  String inferenceProfileDetailLoadError(String error) {
    return 'Could not load profile: $error';
  }

  @override
  String get inferenceProfileDetailNotFound => 'Profile not found';

  @override
  String get inferenceProfileEditTitle => 'Edit Profile';

  @override
  String get inferenceProfileImageGeneration => 'Image Generation';

  @override
  String get inferenceProfileImageRecognition => 'Image Recognition';

  @override
  String get inferenceProfileModelUnavailable =>
      'Model unavailable — its provider may have been removed';

  @override
  String get inferenceProfileNameLabel => 'Profile Name';

  @override
  String get inferenceProfileNameRequired => 'A profile name is required';

  @override
  String get inferenceProfilePinnedHostHelper =>
      'When set, only this device auto-runs inference for synced audio entries that use this profile.';

  @override
  String get inferenceProfilePinnedHostLabel => 'Pinned device';

  @override
  String get inferenceProfilePinnedHostNoEligibleNodes =>
      'No known devices advertise the providers this profile uses. Open Sync node settings on the target device.';

  @override
  String get inferenceProfilePinnedHostNoneHelper =>
      'Synced audio entries are not auto-transcribed when no device is pinned.';

  @override
  String get inferenceProfilePinnedHostNoneLabel =>
      'Not pinned (no auto-trigger)';

  @override
  String get inferenceProfilePinnedHostThisDeviceSuffix => ' (this device)';

  @override
  String get inferenceProfileReadAloud => 'Read aloud';

  @override
  String get inferenceProfileReadAloudHint =>
      'Uses the on-device voice when unset';

  @override
  String get inferenceProfileSelectModel => 'Choose a model…';

  @override
  String get inferenceProfileSelectProfile => 'Choose a profile…';

  @override
  String get inferenceProfilesEmpty => 'No inference profiles yet';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Analyze Image';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Analyze Image (Task Context)';

  @override
  String inferenceProfileSkillModelRequired(String slotName) {
    return 'Requires $slotName model to be set';
  }

  @override
  String get inferenceProfileSkillsSection => 'Automated Skills';

  @override
  String get inferenceProfileSkillSummarizeRecording => 'Summarize Recording';

  @override
  String get inferenceProfileSkillTranscribe => 'Transcribe Audio';

  @override
  String get inferenceProfileSkillTranscribeTaskContext =>
      'Transcribe (Task Context)';

  @override
  String inferenceProfileSkillUsesModel(String slotName) {
    return 'Uses the $slotName slot';
  }

  @override
  String get inferenceProfilesTitle => 'Inference Profiles';

  @override
  String get inferenceProfileThinkBeforeAnswering => 'Think before answering';

  @override
  String get inferenceProfileThinkBeforeAnsweringDescription =>
      'The model works through the problem first: deeper answers, but slower and more tokens.';

  @override
  String get inferenceProfileThinking => 'Default model';

  @override
  String get inferenceProfileThinkingHighEnd => 'High-end model';

  @override
  String get inferenceProfileThinkingLevel => 'Thinking level';

  @override
  String get inferenceProfileThinkingRequired => 'A default model is required';

  @override
  String get inferenceProfileTranscription => 'Transcription';

  @override
  String get inferenceProfileUnavailable => 'Inference profile unavailable';

  @override
  String get inputDataTypeAudioFilesDescription => 'Use audio files as input';

  @override
  String get inputDataTypeAudioFilesName => 'Audio Files';

  @override
  String get inputDataTypeImagesDescription => 'Use images as input';

  @override
  String get inputDataTypeImagesName => 'Images';

  @override
  String get inputDataTypeTaskDescription => 'Use the current task as input';

  @override
  String get inputDataTypeTaskName => 'Task';

  @override
  String get inputDataTypeTasksListDescription =>
      'Use a list of tasks as input';

  @override
  String get inputDataTypeTasksListName => 'Tasks List';

  @override
  String get insightsChartCompareCaption => 'This period vs the previous';

  @override
  String get insightsChartCompareCaptionPartial =>
      'This period so far vs the previous';

  @override
  String get insightsChartCompareHint => 'Comparison shown in the table below';

  @override
  String get insightsChartCumulativeCaption => 'Running total over the range';

  @override
  String get insightsChartCumulativeShort =>
      'Not enough days yet for a running total';

  @override
  String get insightsChartDailyCaption => 'Time per day';

  @override
  String get insightsChartHourlyCaption => 'Time per hour';

  @override
  String get insightsChartPerDay => 'Per day';

  @override
  String get insightsChartPerHour => 'Per hour';

  @override
  String get insightsChartPerWeek => 'Per week';

  @override
  String get insightsChartRunningTotal => 'Running total';

  @override
  String get insightsChartTitle => 'Time by category';

  @override
  String get insightsChartWeeklyCaption => 'Time per week';

  @override
  String get insightsChooseFocusCategories => 'Choose focus categories';

  @override
  String get insightsCompare => 'Compare';

  @override
  String get insightsCompareFullPeriod => 'full period';

  @override
  String get insightsComparePrevious => 'Previous';

  @override
  String get insightsCompareSameDays => 'same days';

  @override
  String get insightsCompareTooltip => 'Compare with the previous period';

  @override
  String get insightsCompareVs => 'vs';

  @override
  String get insightsDeletedCategory => 'Deleted category';

  @override
  String get insightsDeltaNew => 'new';

  @override
  String get insightsEmptyBody =>
      'Time you track on entries and tasks will show up here.';

  @override
  String get insightsEmptyChart => 'No data in this range';

  @override
  String get insightsEmptyPreviousPeriod => 'Show the previous period';

  @override
  String get insightsEmptyShowYear => 'View this year';

  @override
  String get insightsEmptyTitle => 'No tracked time in this range';

  @override
  String get insightsFocusCategoriesEmpty => 'No active categories yet.';

  @override
  String get insightsFocusCategoriesTitle => 'Focus categories';

  @override
  String get insightsKpiFocus => 'FOCUS';

  @override
  String get insightsKpiFocusHelp => 'Categories you\'re watching';

  @override
  String get insightsKpiOther => 'OTHER';

  @override
  String get insightsKpiOtherHelp => 'Everything else';

  @override
  String insightsKpiTopCategory(String category, String share) {
    return 'Most on $category · $share';
  }

  @override
  String get insightsKpiTotal => 'TOTAL';

  @override
  String get insightsLoadError => 'Couldn\'t load time data';

  @override
  String get insightsOtherCategories => 'Other';

  @override
  String get insightsPartialWeek => 'partial week';

  @override
  String get insightsPeriodDay => 'Day';

  @override
  String get insightsPeriodJump => 'Jump to a date';

  @override
  String get insightsPeriodMonth => 'Month';

  @override
  String get insightsPeriodNext => 'Next period';

  @override
  String get insightsPeriodPrevious => 'Previous period';

  @override
  String get insightsPeriodQuarter => 'Quarter';

  @override
  String get insightsPeriodToDateSuffix => 'so far';

  @override
  String get insightsPeriodWeek => 'Week';

  @override
  String get insightsPeriodYear => 'Year';

  @override
  String get insightsRangeMonthToDate => 'This month so far';

  @override
  String get insightsRangeMtd => 'This month';

  @override
  String get insightsRangeYearToDate => 'This year so far';

  @override
  String get insightsRangeYtd => 'This year';

  @override
  String get insightsRefreshError =>
      'Couldn\'t refresh — showing the last loaded data';

  @override
  String get insightsTableAvgPerDay => 'AVG/DAY';

  @override
  String get insightsTableCategory => 'CATEGORY';

  @override
  String get insightsTableCompareNote => 'Change is vs the previous period';

  @override
  String get insightsTableCurrent => 'CURRENT';

  @override
  String get insightsTableDelta => 'Change';

  @override
  String get insightsTablePrevious => 'PREVIOUS';

  @override
  String get insightsTableShare => 'SHARE';

  @override
  String get insightsTableTotal => 'TOTAL';

  @override
  String get insightsTimeAnalysisTitle => 'Time Analysis';

  @override
  String get insightsUncategorized => 'Uncategorized';

  @override
  String get journalCopyImageLabel => 'Copy image';

  @override
  String get journalDateFromLabel => 'Date from:';

  @override
  String get journalDateInvalid => 'Invalid Date Range';

  @override
  String get journalDateLabel => 'Date';

  @override
  String get journalDateNowButton => 'Now';

  @override
  String get journalDateSaveButton => 'Save';

  @override
  String get journalDateTimeRangeTitle => 'Date & Time';

  @override
  String get journalDateToLabel => 'Date to:';

  @override
  String get journalDeleteConfirm => 'Yes, delete this entry';

  @override
  String get journalDeleteFailed => 'Couldn\'t delete the entry — try again';

  @override
  String get journalDeleteHint => 'Delete entry';

  @override
  String get journalDeleteQuestion =>
      'Do you want to delete this journal entry?';

  @override
  String get journalDurationLabel => 'Duration';

  @override
  String get journalEndDateLabel => 'End date';

  @override
  String get journalEndsAnotherDayHint => 'Pick a separate end date';

  @override
  String get journalEndsAnotherDayLabel => 'Ends on another day';

  @override
  String get journalEndTimeLabel => 'End time';

  @override
  String get journalEntryExpandLabel => 'Expand entry';

  @override
  String get journalFilterEntryTypesTitle => 'Entry types';

  @override
  String get journalFilterFlagged => 'Flagged';

  @override
  String get journalFilterPrivate => 'Private';

  @override
  String get journalFilterShowTitle => 'Show';

  @override
  String get journalFilterStarred => 'Starred';

  @override
  String get journalFilterTitle => 'Filter journal';

  @override
  String get journalHideLinkHint => 'Hide link';

  @override
  String get journalHideMapHint => 'Hide map';

  @override
  String get journalLinkedEntriesActivityFilterAudio => 'Audio';

  @override
  String get journalLinkedEntriesActivityFilterCode => 'Code';

  @override
  String get journalLinkedEntriesActivityFilterImages => 'Images';

  @override
  String get journalLinkedEntriesActivityFilterTimer => 'Timer';

  @override
  String get journalLinkedEntriesActivityFilterVideos => 'Videos';

  @override
  String get journalLinkedEntriesFilterModalTitle => 'Filter & Sort';

  @override
  String get journalLinkedEntriesShowFlaggedOnly => 'Show flagged entries only';

  @override
  String get journalLinkedEntriesShowHidden => 'Show hidden entries';

  @override
  String get journalLinkedEntriesSortLabel => 'Sort by';

  @override
  String get journalLinkedEntriesSortNewestFirst => 'Newest first';

  @override
  String get journalLinkedEntriesSortOldestFirst => 'Oldest first';

  @override
  String get journalLinkedFromLabel => 'Linked from:';

  @override
  String get journalLinkFromHint => 'Link from';

  @override
  String get journalLinkToHint => 'Link to';

  @override
  String journalOvernightNextDay(String date) {
    return 'Ends $date (next day)';
  }

  @override
  String get journalPrivateTooltip => 'private only';

  @override
  String get journalSearchHint => 'Search journal...';

  @override
  String get journalSetEndDateTimeNowSemantic => 'Set end date and time to now';

  @override
  String get journalSetStartDateTimeNowSemantic =>
      'Set start date and time to now';

  @override
  String get journalShareHint => 'Share';

  @override
  String get journalShowLinkHint => 'Show link';

  @override
  String get journalShowMapHint => 'Show map';

  @override
  String get journalStartDateLabel => 'Start date';

  @override
  String get journalStartTimeLabel => 'Start time';

  @override
  String get journalTodayButton => 'Today';

  @override
  String get journalToggleFlaggedTitle => 'Flagged';

  @override
  String get journalTogglePrivateTitle => 'Private';

  @override
  String get journalToggleStarredTitle => 'Favorite';

  @override
  String get journalUnlinkConfirm => 'Yes, unlink entry';

  @override
  String get journalUnlinkHint => 'Unlink';

  @override
  String get journalUnlinkQuestion =>
      'Are you sure you want to unlink this entry?';

  @override
  String get keyboardCommandActivate => 'Activate focused item';

  @override
  String get keyboardCommandCategoryCreation => 'Creation';

  @override
  String get keyboardCommandCategoryEditing => 'Editing';

  @override
  String get keyboardCommandCategoryGeneral => 'General';

  @override
  String get keyboardCommandCategoryListsAndControls => 'Lists and controls';

  @override
  String get keyboardCommandCategoryNavigation => 'Navigation';

  @override
  String get keyboardCommandCategoryView => 'View';

  @override
  String get keyboardCommandCreateInContext => 'Create in current view';

  @override
  String get keyboardCommandFocusSearch => 'Focus search';

  @override
  String get keyboardCommandMoveDown => 'Move focused item down';

  @override
  String get keyboardCommandMoveUp => 'Move focused item up';

  @override
  String keyboardCommandNavigate(String destination) {
    return 'Go to $destination';
  }

  @override
  String get keyboardCommandNextRegion => 'Focus next pane';

  @override
  String get keyboardCommandOpenPalette => 'Open command palette';

  @override
  String get keyboardCommandPageDown => 'Move down one page';

  @override
  String get keyboardCommandPageUp => 'Move up one page';

  @override
  String get keyboardCommandPreviousRegion => 'Focus previous pane';

  @override
  String get keyboardCommandRefresh => 'Refresh current view';

  @override
  String get keyboardCommandRename => 'Rename focused item';

  @override
  String get keyboardCommandSelectFirst => 'Select first item';

  @override
  String get keyboardCommandSelectLast => 'Select last item';

  @override
  String get keyboardCommandSelectNext => 'Select next item';

  @override
  String get keyboardCommandSelectPrevious => 'Select previous item';

  @override
  String get keyboardCommandToggle => 'Toggle focused item';

  @override
  String get keyboardKeyAlt => 'Alt';

  @override
  String get keyboardKeyArrowDown => 'Down Arrow';

  @override
  String get keyboardKeyArrowLeft => 'Left Arrow';

  @override
  String get keyboardKeyArrowRight => 'Right Arrow';

  @override
  String get keyboardKeyArrowUp => 'Up Arrow';

  @override
  String get keyboardKeyControl => 'Ctrl';

  @override
  String get keyboardKeyDelete => 'Delete';

  @override
  String get keyboardKeyEnd => 'End';

  @override
  String get keyboardKeyEnter => 'Enter';

  @override
  String get keyboardKeyEscape => 'Escape';

  @override
  String get keyboardKeyHome => 'Home';

  @override
  String get keyboardKeyMinus => 'Minus';

  @override
  String get keyboardKeyOr => 'or';

  @override
  String get keyboardKeyPageDown => 'Page Down';

  @override
  String get keyboardKeyPageUp => 'Page Up';

  @override
  String get keyboardKeyPlus => 'Plus';

  @override
  String get keyboardKeyShift => 'Shift';

  @override
  String get keyboardKeySpace => 'Space';

  @override
  String get keyboardResizeDividerLabel => 'Resize panes';

  @override
  String keyboardResizeDividerValue(int value, int min, int max) {
    return 'Resize panes, $value pixels. Range $min to $max pixels.';
  }

  @override
  String get keyboardShortcutsNoResults => 'No shortcuts match your search';

  @override
  String get keyboardShortcutsSearchHint => 'Search shortcuts…';

  @override
  String get keyboardShortcutsSubtitle =>
      'Every desktop command and its current keyboard combination.';

  @override
  String get keyboardShortcutsTitle => 'Keyboard shortcuts';

  @override
  String knowledgeGraphAgeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String knowledgeGraphAgeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeToday => 'today';

  @override
  String knowledgeGraphAgeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphAgeYesterday => 'yesterday';

  @override
  String get knowledgeGraphBack => 'Back';

  @override
  String get knowledgeGraphCloseDetails => 'Close details';

  @override
  String get knowledgeGraphDensity => 'Density';

  @override
  String get knowledgeGraphDensityBalanced => 'Balanced';

  @override
  String get knowledgeGraphDensityCalm => 'Calm';

  @override
  String get knowledgeGraphDensityExplore => 'Explore';

  @override
  String get knowledgeGraphEmpty => 'No links to explore yet';

  @override
  String get knowledgeGraphEntryLoadError => 'Couldn\'t load this entry';

  @override
  String get knowledgeGraphEntryNotFound => 'Entry not found';

  @override
  String get knowledgeGraphError => 'Couldn\'t load the knowledge graph';

  @override
  String get knowledgeGraphFilterCategories => 'Categories';

  @override
  String get knowledgeGraphFilterRecency => 'Recency';

  @override
  String get knowledgeGraphFilterRelations => 'Relationships';

  @override
  String get knowledgeGraphFilters => 'Filters';

  @override
  String get knowledgeGraphFilterTaskStatus => 'Task status';

  @override
  String get knowledgeGraphFilterTypes => 'Types';

  @override
  String get knowledgeGraphForward => 'Forward';

  @override
  String get knowledgeGraphLast30Days => 'Last 30 days';

  @override
  String get knowledgeGraphLast7Days => 'Last 7 days';

  @override
  String get knowledgeGraphLast90Days => 'Last 90 days';

  @override
  String knowledgeGraphLinkedSection(int count) {
    return 'LINKED · $count';
  }

  @override
  String get knowledgeGraphMoreBelow => 'More below';

  @override
  String get knowledgeGraphMoreLinks => 'more links';

  @override
  String knowledgeGraphNodeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nodes',
      one: '1 node',
    );
    return '$_temp0';
  }

  @override
  String get knowledgeGraphNodeTypeAiSummary => 'AI summary';

  @override
  String get knowledgeGraphNodeTypeAudioNote => 'Audio note';

  @override
  String get knowledgeGraphNodeTypeChecklist => 'Checklist';

  @override
  String get knowledgeGraphNodeTypeChecklistItem => 'Checklist item';

  @override
  String get knowledgeGraphNodeTypeNote => 'Note';

  @override
  String get knowledgeGraphNodeTypePhoto => 'Photo';

  @override
  String get knowledgeGraphNodeTypeProject => 'Project';

  @override
  String get knowledgeGraphNodeTypeRating => 'Rating';

  @override
  String get knowledgeGraphNodeTypeTask => 'Task';

  @override
  String get knowledgeGraphOneHop => '1 hop';

  @override
  String get knowledgeGraphOpenDetails => 'Open details';

  @override
  String get knowledgeGraphOpenPhoto => 'View photo full screen';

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
  String get knowledgeGraphRecenter => 'Recenter';

  @override
  String get knowledgeGraphRecentToOlder => 'recent → older';

  @override
  String get knowledgeGraphRelationAiSource => 'AI source';

  @override
  String get knowledgeGraphRelationAssociation => 'linked entry';

  @override
  String get knowledgeGraphRelationChecklist => 'checklist';

  @override
  String get knowledgeGraphRelationInProject => 'in project';

  @override
  String get knowledgeGraphRelationLinkedTask => 'linked task';

  @override
  String get knowledgeGraphRelationNoteLog => 'note / log';

  @override
  String get knowledgeGraphRelationRating => 'rating';

  @override
  String get knowledgeGraphSummarySection => 'SUMMARY';

  @override
  String get knowledgeGraphTitle => 'Knowledge graph';

  @override
  String get knowledgeGraphTooltip => 'Explore links';

  @override
  String get knowledgeGraphTopologyOverview => 'Topology overview';

  @override
  String get knowledgeGraphTwoHops => '2 hops';

  @override
  String get knowledgeGraphViewConnections => 'Connections';

  @override
  String get knowledgeGraphViewGraph => 'Graph';

  @override
  String knowledgeGraphWalkHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nodes',
      one: '1 node',
    );
    return 'Tap a node to walk · $_temp0';
  }

  @override
  String get linkBlocksCycleErrorMessage =>
      'This would create a blocking cycle — choose a different task.';

  @override
  String linkCreatedMessage(String relation, String title) {
    return '$relation: $title';
  }

  @override
  String get linkCreatedUndo => 'Undo';

  @override
  String get linkCreateFailedMessage =>
      'Couldn\'t create the link. Please try again.';

  @override
  String get linkedTaskImageBadge => 'From linked task';

  @override
  String get linkedTasksAdd => 'Add linked task';

  @override
  String get linkedTasksAddHint => 'Name a new task or find one';

  @override
  String get linkedTasksAddTitle => 'What is the task?';

  @override
  String linkedTasksAlreadyLinked(String relation) {
    return 'Already linked · $relation';
  }

  @override
  String get linkedTasksCreated => 'Created and linked';

  @override
  String linkedTasksCreateNamed(String title) {
    return 'Create “$title”';
  }

  @override
  String get linkedTasksEdit => 'Edit linked tasks';

  @override
  String get linkedTasksLinked => 'Linked';

  @override
  String get linkedTasksLinkHeading => 'Link one you have';

  @override
  String get linkedTasksMoreRelations => 'More…';

  @override
  String get linkedTasksOrLinkHeading => 'Or link one you have';

  @override
  String get linkedTasksRelationQuestion => 'How are they related?';

  @override
  String get linkedTasksRemove => 'Remove link';

  @override
  String get linkedTasksRemoved => 'Link removed';

  @override
  String linkedTasksShowAll(int count) {
    return 'Show all $count';
  }

  @override
  String get linkedTasksTitle => 'Linked tasks';

  @override
  String get linkPhraseBasic => 'Related';

  @override
  String get linkPhraseBlocksInverse => 'Blocked by';

  @override
  String get linkPhraseBlocksPrimary => 'Blocks';

  @override
  String get linkPhraseDuplicatesInverse => 'Duplicated by';

  @override
  String get linkPhraseDuplicatesPrimary => 'Duplicate of';

  @override
  String get linkPhraseFixesInverse => 'Fixed by';

  @override
  String get linkPhraseFixesPrimary => 'Fixes';

  @override
  String get linkPhraseFollowsUpInverse => 'Follow-up';

  @override
  String get linkPhraseFollowsUpPrimary => 'Follows up on';

  @override
  String get linkPhraseSupersedesInverse => 'Replaced by';

  @override
  String get linkPhraseSupersedesPrimary => 'Replaces';

  @override
  String get linkSentenceBasic => 'They are just related';

  @override
  String get linkSentenceBlocksInverse => 'It has to be done before this task';

  @override
  String get linkSentenceBlocksPrimary => 'This task has to be done before it';

  @override
  String get linkSentenceDuplicatesInverse => 'It is a duplicate of this task';

  @override
  String get linkSentenceDuplicatesPrimary => 'This task is a duplicate of it';

  @override
  String get linkSentenceFixesInverse => 'It fixes this task';

  @override
  String get linkSentenceFixesPrimary => 'This task fixes it';

  @override
  String get linkSentenceFollowsUpInverse => 'It comes after this task';

  @override
  String get linkSentenceFollowsUpPrimary => 'This task comes after it';

  @override
  String get linkSentenceSupersedesInverse => 'It replaces this task';

  @override
  String get linkSentenceSupersedesPrimary => 'This task replaces it';

  @override
  String linkSummaryBasic(Object target) {
    return 'This task relates to $target';
  }

  @override
  String linkSummaryBlocksInverse(Object target) {
    return 'This task is blocked by $target';
  }

  @override
  String linkSummaryBlocksPrimary(Object target) {
    return 'This task blocks $target';
  }

  @override
  String linkSummaryDuplicatesInverse(Object target) {
    return 'This task is duplicated by $target';
  }

  @override
  String linkSummaryDuplicatesPrimary(Object target) {
    return 'This task duplicates $target';
  }

  @override
  String linkSummaryFixesInverse(Object target) {
    return 'This task is fixed by $target';
  }

  @override
  String linkSummaryFixesPrimary(Object target) {
    return 'This task fixes $target';
  }

  @override
  String linkSummaryFollowsUpInverse(Object target) {
    return 'This task has a follow-up $target';
  }

  @override
  String linkSummaryFollowsUpPrimary(Object target) {
    return 'This task follows up on $target';
  }

  @override
  String get linkSummaryNewTaskBasic => 'This task relates to the new task';

  @override
  String get linkSummaryNewTaskBlocksInverse => 'The new task blocks this task';

  @override
  String get linkSummaryNewTaskBlocksPrimary => 'This task blocks the new task';

  @override
  String get linkSummaryNewTaskDuplicatesInverse =>
      'The new task duplicates this task';

  @override
  String get linkSummaryNewTaskDuplicatesPrimary =>
      'This task duplicates the new task';

  @override
  String get linkSummaryNewTaskFixesInverse => 'The new task fixes this task';

  @override
  String get linkSummaryNewTaskFixesPrimary => 'This task fixes the new task';

  @override
  String get linkSummaryNewTaskFollowsUpInverse =>
      'The new task follows up on this task';

  @override
  String get linkSummaryNewTaskFollowsUpPrimary =>
      'This task follows up on the new task';

  @override
  String get linkSummaryNewTaskSupersedesInverse =>
      'The new task supersedes this task';

  @override
  String get linkSummaryNewTaskSupersedesPrimary =>
      'This task supersedes the new task';

  @override
  String linkSummarySupersedesInverse(Object target) {
    return 'This task is superseded by $target';
  }

  @override
  String linkSummarySupersedesPrimary(Object target) {
    return 'This task supersedes $target';
  }

  @override
  String listenEpisodeCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString episodes',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String get listenOpenInSpotify => 'Open in Spotify';

  @override
  String listenPlayedFor(String duration) {
    return 'Played for $duration';
  }

  @override
  String listenSongCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString songs',
      one: '1 song',
    );
    return '$_temp0';
  }

  @override
  String get listPaneHideTooltip => 'Hide list';

  @override
  String get listPaneShowTooltip => 'Show list';

  @override
  String get lockdownMenuActiveHeader => 'Locked down';

  @override
  String get lockdownMenuClear => 'Exit lockdown';

  @override
  String get lockdownMenuHeader => 'Lock to a category';

  @override
  String get lockdownMenuNoCategories => 'No categories yet';

  @override
  String get lockdownMenuSemanticsLabel => 'Lockdown menu';

  @override
  String get logbookEmptyHint => 'Create your first entry to start journaling.';

  @override
  String get logbookEmptyTitle => 'Your logbook is empty';

  @override
  String get logbookNewEntriesHint => 'New entries will open here.';

  @override
  String get logbookNoMatchesHint =>
      'Adjust your search or filters to see more.';

  @override
  String get logbookNoMatchesTitle => 'No entries match';

  @override
  String get loggingDomainAgentRuntime => 'Agent runtime';

  @override
  String get loggingDomainAgentWorkflow => 'Agent workflow';

  @override
  String get loggingDomainAi => 'AI';

  @override
  String get loggingDomainCalendar => 'Calendar & time';

  @override
  String get loggingDomainChat => 'Chat';

  @override
  String get loggingDomainDailyOs => 'Daily OS';

  @override
  String get loggingDomainDatabase => 'Database';

  @override
  String get loggingDomainGeneral => 'General';

  @override
  String get loggingDomainHabits => 'Habits';

  @override
  String get loggingDomainHealth => 'Health';

  @override
  String get loggingDomainLabels => 'Labels';

  @override
  String get loggingDomainLocation => 'Location';

  @override
  String get loggingDomainNavigation => 'Navigation';

  @override
  String get loggingDomainNotifications => 'Notifications';

  @override
  String get loggingDomainOnboarding => 'Onboarding & FTUE';

  @override
  String get loggingDomainPersistence => 'Persistence';

  @override
  String get loggingDomainRatings => 'Ratings';

  @override
  String get loggingDomainScreenshots => 'Screenshots';

  @override
  String get loggingDomainSettings => 'Settings';

  @override
  String get loggingDomainSpeech => 'Speech & audio';

  @override
  String get loggingDomainSync => 'Sync';

  @override
  String get loggingDomainTasks => 'Tasks & checklists';

  @override
  String get loggingDomainTheming => 'Theming';

  @override
  String get loggingDomainWhatsNew => 'What\'s new';

  @override
  String get maintenanceCheckIntegrity => 'Check database integrity';

  @override
  String get maintenanceCheckIntegrityDescription =>
      'Verify that the database files are sound';

  @override
  String maintenanceCheckIntegrityFailed(String databases) {
    return 'Problems found in: $databases.';
  }

  @override
  String maintenanceCheckIntegrityOk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count databases are sound.',
      one: 'The database is sound.',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfill => 'Deep backfill';

  @override
  String maintenanceDeepBackfillComplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records listed for your other devices',
      one: '1 record listed for your other devices',
    );
    return '$_temp0';
  }

  @override
  String get maintenanceDeepBackfillConfirm => 'Yes, start';

  @override
  String get maintenanceDeepBackfillDescription =>
      'Compare every record with your other devices and fill the gaps';

  @override
  String get maintenanceDeepBackfillMessage =>
      'This sends a list of every record on this device, deletions included, to your other devices. Each one compares it with its own records, asks for what it is missing and sends back what this device lacks. Your other devices need to be online to answer.';

  @override
  String maintenanceDeepBackfillProgress(int advertised, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'records',
      one: 'record',
    );
    return '$advertised of $total $_temp0 listed';
  }

  @override
  String get maintenanceDeleteAgentDb => 'Delete Agents Database';

  @override
  String get maintenanceDeleteAgentDbDescription =>
      'Delete agents database and restart app';

  @override
  String get maintenanceDeleteDatabaseConfirm => 'Yes, delete database';

  @override
  String maintenanceDeleteDatabaseQuestion(String databaseName) {
    return 'Are you sure you want to delete $databaseName Database?';
  }

  @override
  String get maintenanceDeleteEditorDb => 'Delete Editor Database';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Delete editor drafts database';

  @override
  String get maintenanceDeleteSyncDb => 'Delete Sync Database';

  @override
  String get maintenanceDeleteSyncDbDescription => 'Delete sync database';

  @override
  String get maintenanceGenerateEmbeddings => 'Generate Embeddings';

  @override
  String get maintenanceGenerateEmbeddingsCategories => 'Categories';

  @override
  String get maintenanceGenerateEmbeddingsConfirm => 'Yes, generate';

  @override
  String get maintenanceGenerateEmbeddingsDescription =>
      'Generate embeddings for entries in selected categories';

  @override
  String maintenanceGenerateEmbeddingsProgress(
    int processed,
    int total,
    int embedded,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$processed / $total entries ($embedded embedded)',
      one: '$processed / $total entry ($embedded embedded)',
    );
    return '$_temp0';
  }

  @override
  String get maintenancePopulatePhaseAgentEntities =>
      'Processing agent entities...';

  @override
  String get maintenancePopulatePhaseAgentLinks => 'Processing agent links...';

  @override
  String get maintenancePopulatePhaseJournal => 'Processing journal entries...';

  @override
  String get maintenancePopulatePhaseLinks => 'Processing entry links...';

  @override
  String get maintenancePopulateSequenceLog => 'Populate sync sequence log';

  @override
  String maintenancePopulateSequenceLogComplete(int count) {
    return '$count entries indexed';
  }

  @override
  String get maintenancePopulateSequenceLogConfirm => 'Yes, populate';

  @override
  String get maintenancePopulateSequenceLogDescription =>
      'Index existing entries for backfill support';

  @override
  String get maintenancePopulateSequenceLogMessage =>
      'This will scan all journal entries and add them to the sync sequence log. This enables backfill responses for entries created before this feature was added.';

  @override
  String get maintenancePurgeDeleted => 'Purge deleted items';

  @override
  String get maintenancePurgeDeletedConfirm => 'Yes, purge all';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Purge all deleted items permanently';

  @override
  String get maintenancePurgeDeletedMessage =>
      'Are you sure you want to purge all deleted items? This action cannot be undone.';

  @override
  String get maintenancePurgeSentOutbox => 'Purge old sent outbox items';

  @override
  String get maintenancePurgeSentOutboxConfirm => 'Yes, purge';

  @override
  String get maintenancePurgeSentOutboxDescription =>
      'Delete sent outbox rows older than 7 days and reclaim disk';

  @override
  String get maintenancePurgeSentOutboxQuestion =>
      'Purge sent outbox items older than 7 days? This deletes already-sent rows in chunks and runs VACUUM to reclaim disk. Pending and error items are kept.';

  @override
  String get maintenanceRecreateFts5 => 'Recreate full-text index';

  @override
  String get maintenanceRecreateFts5Confirm => 'Yes, recreate index';

  @override
  String get maintenanceRecreateFts5Description =>
      'Recreate full-text search index';

  @override
  String get maintenanceRecreateFts5Message =>
      'Are you sure you want to recreate the full-text index? This may take some time.';

  @override
  String get maintenanceRepairScreenshotPaths => 'Repair screenshot storage';

  @override
  String get maintenanceRepairScreenshotPathsDescription =>
      'Move screenshots saved by older versions into the correct folder so AI image analysis can read them.';

  @override
  String maintenanceRepairScreenshotPathsResult(
    int repaired,
    int missing,
    int conflicts,
    int failed,
  ) {
    return 'Screenshot repair complete: $repaired fixed, $missing missing, $conflicts conflicts, $failed failed.';
  }

  @override
  String get maintenanceRestoreMissingSleep => 'Restore missing sleep';

  @override
  String get maintenanceRestoreMissingSleepDescription =>
      'Rebuild the light-sleep part of past nights, which an older version left out of the Asleep chart.';

  @override
  String maintenanceRestoreMissingSleepResult(
    int created,
    int scanned,
    int failed,
  ) {
    return 'Sleep restored: $created added from $scanned checked, $failed failed.';
  }

  @override
  String get maintenanceReSync => 'Message history';

  @override
  String get maintenanceReSyncAgentEntities => 'Agent entities';

  @override
  String get maintenanceReSyncAgentLinks => 'Agent links';

  @override
  String get maintenanceReSyncCompleteDescription =>
      'Your other devices will receive them as sync catches up.';

  @override
  String get maintenanceReSyncCompleteTitle => 'Messages queued';

  @override
  String get maintenanceReSyncCustom => 'Custom';

  @override
  String get maintenanceReSyncDescription =>
      'Queue messages for your other devices';

  @override
  String get maintenanceReSyncEntityTypes => 'Entity types';

  @override
  String get maintenanceReSyncEverything => 'All';

  @override
  String get maintenanceReSyncFailed =>
      'Messages could not be queued. Try again.';

  @override
  String get maintenanceReSyncInvalidRange => 'Start must be before end';

  @override
  String get maintenanceReSyncJournalEntities => 'Journal entities';

  @override
  String get maintenanceReSyncLast30Days => 'Last 30 days';

  @override
  String maintenanceReSyncPartialDescription(int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed entries failed. Retry just those entries.',
      one: '1 entry failed. Retry just that entry.',
    );
    return '$_temp0';
  }

  @override
  String maintenanceReSyncPartialTitle(int succeeded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'messages',
      one: 'message',
    );
    return '$succeeded of $total $_temp0 queued';
  }

  @override
  String get maintenanceReSyncRetryFailed => 'Retry failed entries';

  @override
  String get maintenanceReSyncSelectAtLeastOne =>
      'Select at least one entity type';

  @override
  String get maintenanceReSyncSending => 'Preparing messages';

  @override
  String get maintenanceReSyncStart => 'Start';

  @override
  String get maintenanceSyncDefinitions =>
      'Sync measurables, dashboards, habits, categories, AI settings';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Sync measurables, dashboards, habits, categories, and AI settings';

  @override
  String markdownRemoteImageBlocked(String host) {
    return 'Image from $host not loaded';
  }

  @override
  String get matrixStatsConflicts => 'Conflicts';

  @override
  String get matrixStatsCopyDiagnostics => 'Copy Diagnostics';

  @override
  String get matrixStatsCopyDiagnosticsTooltip =>
      'Copy sync diagnostics to the clipboard';

  @override
  String get matrixStatsDbApplied => 'DB Applied';

  @override
  String get matrixStatsDbApply => 'DB Apply';

  @override
  String get matrixStatsDbIgnoredVectorClock => 'DB Ignored (VectorClock)';

  @override
  String get matrixStatsDbMissingBase => 'DB Missing Base';

  @override
  String matrixStatsDbMissingBaseValue(Object count) {
    return 'DB Missing Base: $count';
  }

  @override
  String get matrixStatsDiagnostics => 'Diagnostics';

  @override
  String matrixStatsDroppedByType(Object type) {
    return 'Dropped ($type)';
  }

  @override
  String get matrixStatsEntryLinkNoops => 'EntryLink No-ops';

  @override
  String get matrixStatsForceRescan => 'Force Rescan';

  @override
  String get matrixStatsForceRescanTooltip => 'Force rescan and catch up now';

  @override
  String get matrixStatsLastIgnored => 'Last ignored:';

  @override
  String get matrixStatsLegendTooltip =>
      'Legend:\n• dbApplied = database rows written\n• dbIgnoredByVectorClock = older or identical incoming data ignored by the database\n• conflictsCreated = concurrent vector clocks logged\n• dbMissingBase = skipped while awaiting a missing dependency or base row\n• dbEntryLinkNoop = link already present, nothing written\n• droppedByType.<type> = per-type drops after retries or older-message ignores\n• queueActive = inbound events still waiting to be applied\n• signalConnectivity = sync nudges after connectivity returned';

  @override
  String get matrixStatsQueueActive => 'Queue (active)';

  @override
  String get matrixStatsRefresh => 'Refresh';

  @override
  String get matrixStatsRefreshDiagnosticsTooltip => 'Refresh diagnostics';

  @override
  String get matrixStatsRetryNow => 'Retry Now';

  @override
  String get matrixStatsRetryNowTooltip => 'Retry pending failures now';

  @override
  String get matrixStatsSignals => 'Signals';

  @override
  String get matrixStatsSignalsConnectivity => 'Signals (connectivity)';

  @override
  String get matrixStatsTopKpis => 'Top KPIs';

  @override
  String get measurableChoiceNotFound => 'Removed choice';

  @override
  String get measurableDeleteConfirm => 'Yes, delete this measurable';

  @override
  String get measurableDeleteQuestion =>
      'Do you want to delete this measurable data type?';

  @override
  String get measurableNotFound => 'Measurable not found';

  @override
  String get measurementChoicePrompt => 'Pick one';

  @override
  String measurementChoiceSelectSemantic(String title) {
    return 'Select $title';
  }

  @override
  String get measurementCommentHint => 'Add a note (optional)';

  @override
  String get measurementCommentSemantic => 'Comment, optional';

  @override
  String measurementObservedAtChangeSemantic(String dateTime) {
    return 'Observed at $dateTime. Change date and time.';
  }

  @override
  String get measurementQuickAddLabel => 'Quick log';

  @override
  String measurementQuickLogSemantic(String value) {
    return 'Log $value immediately';
  }

  @override
  String get measurementSaveError =>
      'Couldn’t save this measurement. Try again.';

  @override
  String get measurementSetObservedAtNowSemantic =>
      'Set observed date and time to now';

  @override
  String get measurementTimeLabel => 'Time';

  @override
  String measurementValueSemantic(String measurable) {
    return 'Value for $measurable';
  }

  @override
  String get mediaShowInFileExplorerAction => 'Show in File Explorer';

  @override
  String get mediaShowInFilesAction => 'Show in Files';

  @override
  String get mediaShowInFinderAction => 'Show in Finder';

  @override
  String get medicationChoose => 'Choose in Apple Health';

  @override
  String get medicationDose => 'Usual dose a day';

  @override
  String get medicationFailed =>
      'The medicines could not be read. Please try again.';

  @override
  String get medicationHelp =>
      'Pick the medicines this habit is about and set your usual dose. The habit is checked off once each of them was taken that day.';

  @override
  String get medicationNone =>
      'Lotti sees no medicines yet. Choose in Apple Health which ones it may read.';

  @override
  String get medicationTitle => 'Medicines from Apple Health';

  @override
  String get modalityAudioDescription => 'Audio processing capabilities';

  @override
  String get modalityAudioName => 'Audio';

  @override
  String get modalityImageDescription => 'Image processing capabilities';

  @override
  String get modalityImageName => 'Image';

  @override
  String get modalityTextDescription => 'Text-based content and processing';

  @override
  String get modalityTextName => 'Text';

  @override
  String get modelAddPageTitle => 'Add Model';

  @override
  String get modelChoiceAnswerer => 'Who answers?';

  @override
  String modelChoiceAnswers(String model) {
    return '$model answers';
  }

  @override
  String get modelChoiceInTheCloud => 'In the cloud';

  @override
  String get modelChoiceOnThisDevice => 'On this device';

  @override
  String get modelChoiceRunsHere => 'runs on this device';

  @override
  String modelChoiceSentTo(String provider) {
    return 'sent to $provider';
  }

  @override
  String get modelChoiceUsual => 'your usual model';

  @override
  String get modelChoiceWriter => 'Who writes it?';

  @override
  String get modelEditBackTooltip => 'Back';

  @override
  String get modelEditDescriptionHint => 'Describe this model';

  @override
  String get modelEditDescriptionLabel => 'Description';

  @override
  String get modelEditDisplayNameHint => 'A friendly name for this model';

  @override
  String get modelEditDisplayNameLabel => 'Display name';

  @override
  String get modelEditFunctionCallingDescription =>
      'This model supports function and tool calling.';

  @override
  String get modelEditFunctionCallingLabel => 'Function calling';

  @override
  String get modelEditGeminiThinkingModeLabel => 'Gemini thinking mode';

  @override
  String get modelEditInputModalitiesHint => 'Select input types';

  @override
  String get modelEditInputModalitiesLabel => 'Input modalities';

  @override
  String get modelEditLoadError => 'Failed to load model configuration';

  @override
  String get modelEditMaxTokensHint => 'Optional — leave empty for unlimited';

  @override
  String get modelEditMaxTokensLabel => 'Max completion tokens';

  @override
  String get modelEditModalityNoneSelected => 'None selected';

  @override
  String get modelEditOutputModalitiesHint => 'Select output types';

  @override
  String get modelEditOutputModalitiesLabel => 'Output modalities';

  @override
  String get modelEditPageTitle => 'Edit Model';

  @override
  String get modelEditProviderHint => 'Select a provider';

  @override
  String get modelEditProviderLabel => 'Provider';

  @override
  String get modelEditProviderModelIdHint => 'e.g. gpt-4-turbo';

  @override
  String get modelEditProviderModelIdLabel => 'Provider model ID';

  @override
  String get modelEditReasoningDescription =>
      'This model can think before answering. For supported models, a profile sets how much it thinks.';

  @override
  String get modelEditReasoningLabel => 'Capable of thinking';

  @override
  String get modelEditSectionCapabilities => 'Capabilities';

  @override
  String get modelEditSectionIdentity => 'Identity';

  @override
  String modelManagementSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 's',
      one: '',
    );
    return '$count model$_temp0 selected';
  }

  @override
  String get momentAnswerHint => 'Take your time';

  @override
  String get momentAnswerLabel => 'Your answer';

  @override
  String get momentAnswerNotSaved => 'Your answer is not saved.';

  @override
  String get momentAnswerSave => 'Save entry';

  @override
  String momentMissingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people could not be added',
      one: '1 person could not be added',
    );
    return '$_temp0';
  }

  @override
  String momentMissingPictures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos or videos could not be added',
      one: '1 photo or video could not be added',
    );
    return '$_temp0';
  }

  @override
  String momentNoteMood(String mood) {
    String _temp0 = intl.Intl.selectLogic(
      mood,
      {
        'veryUnpleasant': 'very unpleasant',
        'unpleasant': 'unpleasant',
        'slightlyUnpleasant': 'slightly unpleasant',
        'slightlyPleasant': 'slightly pleasant',
        'pleasant': 'pleasant',
        'veryPleasant': 'very pleasant',
        'other': 'neutral',
      },
    );
    return 'Mood: $_temp0';
  }

  @override
  String momentNotePlace(String places) {
    return 'Place: $places';
  }

  @override
  String get momentNotesLabel => 'Anything to add?';

  @override
  String momentNoteSteps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String momentNoteWith(String names) {
    return 'With: $names';
  }

  @override
  String get momentNoteWorkout => 'Workout';

  @override
  String get momentNotSaved => 'The draft is not saved.';

  @override
  String momentPhotoRemove(int number) {
    return 'Leave out photo $number';
  }

  @override
  String get momentPick => 'Pick a moment';

  @override
  String get momentPickFailed => 'The suggestions could not be opened';

  @override
  String get momentPickHint =>
      'From Apple’s journaling suggestions. Lotti sees only what you pick.';

  @override
  String get momentPicturesTitle => 'Photos and videos';

  @override
  String get momentPlaceOnMap => 'A place on the map';

  @override
  String get momentPlaceRemove => 'Leave out the place';

  @override
  String get momentQuestionTitle => 'A question for you';

  @override
  String get momentReopen => 'Reopen';

  @override
  String momentSaving(int number, int total) {
    return 'Adding $number of $total';
  }

  @override
  String momentVideoRemove(int number) {
    return 'Leave out video $number';
  }

  @override
  String get momentWhoIsComing => 'Who is coming?';

  @override
  String get multiSelectAddButton => 'Add';

  @override
  String multiSelectAddButtonWithCount(int count) {
    return 'Add ($count)';
  }

  @override
  String get multiSelectNoItemsFound => 'No items found';

  @override
  String get navSidebarCloseLabel => 'Close navigation';

  @override
  String get navSidebarManualBrowserHint => 'Opens in your browser';

  @override
  String get navSidebarManualLabel => 'Manual';

  @override
  String get navSidebarOpenLabel => 'Open navigation';

  @override
  String get navSidebarRecentsClear => 'Clear';

  @override
  String get navSidebarRecentsClearSemantics => 'Clear recent searches';

  @override
  String navSidebarRecentSearchSemantics(String destination, String query) {
    return 'Search $destination for $query';
  }

  @override
  String get navSidebarRecentsTitle => 'Recents';

  @override
  String get navTabTitleCalendar => 'DailyOS';

  @override
  String get navTabTitleEvents => 'Events';

  @override
  String get navTabTitleGoals => 'Goals';

  @override
  String get navTabTitleHabits => 'Habits';

  @override
  String get navTabTitleInsights => 'Insights';

  @override
  String get navTabTitleJournal => 'Logbook';

  @override
  String get navTabTitlePeople => 'People';

  @override
  String get navTabTitleProjects => 'Projects';

  @override
  String get navTabTitleSettings => 'Settings';

  @override
  String get navTabTitleTasks => 'Tasks';

  @override
  String get nestedAiResponsesLoadFailed =>
      'The AI results for this entry didn\'t load.';

  @override
  String get noDefaultLanguage => 'No default language';

  @override
  String get noTasksFound => 'No tasks found';

  @override
  String get noTasksToLink => 'No tasks available to link';

  @override
  String get notificationBellEmptySemantics =>
      'Notifications, no unread alerts';

  @override
  String get notificationBellTooltip => 'Notifications';

  @override
  String notificationBellUnseenSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'alerts',
      one: 'alert',
    );
    return 'Notifications, $count unread $_temp0';
  }

  @override
  String get notificationBellVoiceNotesSemantics =>
      'Notifications, voice notes waiting';

  @override
  String get notificationChannelRemindersDescription =>
      'Check-in reminders, habit reminders and alerts from Lotti.';

  @override
  String get notificationChannelRemindersName => 'Reminders';

  @override
  String get notificationInboxDismiss => 'Dismiss notification';

  @override
  String get notificationInboxEmpty => 'You\'re all caught up.';

  @override
  String get notificationInboxError => 'Couldn\'t load notifications.';

  @override
  String get notificationInboxTitle => 'Notifications';

  @override
  String get notificationSuggestionAttentionBodyFallback =>
      'Open the task to review.';

  @override
  String notificationSuggestionAttentionTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suggestions need your attention',
      one: '1 suggestion needs your attention',
    );
    return '$_temp0';
  }

  @override
  String get nudgeBannerDismissForDay => 'Dismiss for today';

  @override
  String nudgeBannerDockPageLabel(int index, int count) {
    return 'Show banner $index of $count';
  }

  @override
  String get nudgeBannerRateLabel => 'Rate';

  @override
  String get nudgeBannerRateTooltip => 'Rate this banner';

  @override
  String get nudgeBannerRatingSkip => 'Skip';

  @override
  String get nudgeBannerRatingTitle => 'How was this banner?';

  @override
  String get nudgeBannerSnoozeEightHours => '8 hours';

  @override
  String get nudgeBannerSnoozeLabel => 'Snooze';

  @override
  String get nudgeBannerSnoozeOneHour => '1 hour';

  @override
  String get nudgeBannerSnoozePrompt => 'When should it come back?';

  @override
  String get nudgeBannerSnoozeSixHours => '6 hours';

  @override
  String get nudgeBannerSnoozeThreeHours => '3 hours';

  @override
  String get nudgeBannerSnoozeTitle => 'Snooze banner';

  @override
  String get onboardingApiKeyConnecting => 'Connecting…';

  @override
  String get onboardingApiKeyEnterKeyHint => 'Enter a valid key to continue.';

  @override
  String get onboardingApiKeyError =>
      'Couldn\'t connect. Check your key and try again.';

  @override
  String get onboardingApiKeyField => 'API key';

  @override
  String get onboardingApiKeyGetKeyAt => 'Get a key at';

  @override
  String get onboardingApiKeyHide => 'Hide key';

  @override
  String get onboardingApiKeyInvalid =>
      'That key was rejected. Double-check it and paste it again.';

  @override
  String get onboardingApiKeyLocalNote =>
      'Runs on your device — no key needed.';

  @override
  String get onboardingApiKeyLocalTitle => 'Let me find it on your device.';

  @override
  String get onboardingApiKeyNoKeyHelp =>
      'New here? Sign in, create an API key, then paste it — free to start.';

  @override
  String get onboardingApiKeyProviderCaption => 'Your provider';

  @override
  String get onboardingApiKeyReveal => 'Show key';

  @override
  String get onboardingApiKeyTitle => 'Paste your API key';

  @override
  String onboardingApiKeyUnreachable(String providerName) {
    return 'Couldn\'t reach $providerName. Check the key or your connection and try again.';
  }

  @override
  String get onboardingApiKeyVerifiedText =>
      'Continue, and I\'ll set everything up for you.';

  @override
  String get onboardingApiKeyVerifiedTitle => 'That works';

  @override
  String get onboardingApiKeyVerifying => 'Verifying…';

  @override
  String get onboardingCaptureThinking => 'Turning your words into a task…';

  @override
  String get onboardingCategoryAddOwn => 'Add your own';

  @override
  String get onboardingCategoryContinue => 'Continue';

  @override
  String get onboardingCategoryExplanation =>
      'Each area of your life gets its own space.';

  @override
  String get onboardingCategoryFamily => 'Family';

  @override
  String get onboardingCategoryFitness => 'Fitness';

  @override
  String get onboardingCategoryFriends => 'Friends';

  @override
  String get onboardingCategoryPickOne => 'Pick at least one area to continue.';

  @override
  String get onboardingCategoryResolution => 'Make a resolution';

  @override
  String get onboardingCategoryTitle => 'Where should your AI work?';

  @override
  String get onboardingCategoryWhy => 'Why areas?';

  @override
  String onboardingCategoryWhyDetail(String provider) {
    return 'Each area can use its own AI. $provider will power the areas you pick here — later you can give different areas different AIs.';
  }

  @override
  String get onboardingCategoryWork => 'Work';

  @override
  String get onboardingCompanionGreeting => 'Hi, I\'m Lotti.';

  @override
  String get onboardingCompanionOneKey =>
      'Tell me what\'s on your mind and I\'ll turn it into a plan. All I need is one key.';

  @override
  String onboardingConnectContinueWith(String provider) {
    return 'Continue with $provider';
  }

  @override
  String get onboardingConnectGeminiName => 'Gemini';

  @override
  String get onboardingConnectGeminiTagline => 'United States';

  @override
  String get onboardingConnectGuide =>
      'I\'d go with Mistral: with its one key I can think, transcribe what you say and read aloud to you.';

  @override
  String get onboardingConnectHideOtherProviders => 'Hide other providers';

  @override
  String get onboardingConnectKeyNote =>
      'A key is a kind of password for an AI service.';

  @override
  String get onboardingConnectMistralName => 'Mistral';

  @override
  String get onboardingConnectMistralPitch =>
      'One key for thinking, transcription and voice · hosted in the EU';

  @override
  String get onboardingConnectMistralTagline => 'European Union';

  @override
  String get onboardingConnectNotSure => 'Mistral is the recommended default.';

  @override
  String get onboardingConnectOllamaName => 'Ollama';

  @override
  String get onboardingConnectOneKeyTitle => 'One key is all it takes';

  @override
  String get onboardingConnectOpenAiName => 'OpenAI';

  @override
  String get onboardingConnectOtherProviders => 'Other providers';

  @override
  String get onboardingConnectQwenName => 'Qwen';

  @override
  String get onboardingConnectQwenTagline => 'China';

  @override
  String get onboardingConnectRecommended => 'Recommended';

  @override
  String get onboardingConnectTinyAsrTagline =>
      'On this device · speech to text';

  @override
  String get onboardingFirstTaskCreatedTitle => 'Your first task is ready';

  @override
  String get onboardingFirstTaskTitle => 'Create your first task';

  @override
  String get onboardingFirstWordsQuiet =>
      'We\'re connected, and I\'m ready to help.';

  @override
  String get onboardingFirstWordsVoiced => 'There, now you can hear me too!';

  @override
  String get onboardingMetricsActiveDays => 'Active days';

  @override
  String get onboardingMetricsActiveDaysInFirstSeven =>
      'Active days in first 7';

  @override
  String get onboardingMetricsBaselineCohort => 'Baseline cohort (pre-FTUE)';

  @override
  String get onboardingMetricsInstallFirstSeenUtc => 'Install first seen (UTC)';

  @override
  String get onboardingMetricsNo => 'no';

  @override
  String get onboardingMetricsReachedRealAha => 'Reached real aha';

  @override
  String get onboardingMetricsYes => 'yes';

  @override
  String get onboardingSpeechModelLanguage => 'Language you speak';

  @override
  String get onboardingSpeechModelText =>
      'With TinyASR I write down what you say, on this device and in one language. For everything else I do with AI, add another provider later in Settings.';

  @override
  String get onboardingSpeechModelTitle => 'No key needed, just one download.';

  @override
  String onboardingStageProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingTaskGuideCreatedText =>
      'This is how every task works. Everything on it is yours to edit.';

  @override
  String get onboardingTaskGuideDismiss => 'Got it';

  @override
  String get onboardingTaskGuideInviteText =>
      'Tap the microphone below and say what needs doing. I\'ll turn your words into a title and steps.';

  @override
  String get onboardingTaskGuideInviteTitle => 'Let\'s create your first task';

  @override
  String get onboardingTaskGuideListeningText =>
      'Say what needs doing, then stop the recording.';

  @override
  String get onboardingTaskGuideListeningTitle => 'I\'m listening';

  @override
  String get onboardingTaskGuideThinkingText =>
      'The title and my suggestions appear here in a moment. You can also type a title yourself.';

  @override
  String get onboardingWelcomeConnectButton => 'Choose your AI brain';

  @override
  String get onboardingWelcomeMessage =>
      'Connect your AI brain, then speak a thought and watch it become a structured task.';

  @override
  String get onboardingWelcomeOneKeyButton => 'Get started with one key';

  @override
  String get onboardingWelcomeSettingsNote =>
      'You can change all of this later in Settings.';

  @override
  String get onboardingWelcomeSkipButton => 'Look around first';

  @override
  String get onboardingWelcomeStepAreas => 'Pick your areas';

  @override
  String get onboardingWelcomeStepAreasDetail =>
      'Each part of your life gets its own space';

  @override
  String get onboardingWelcomeStepKey => 'Connect one key';

  @override
  String get onboardingWelcomeStepKeyDetail =>
      'So I can think, listen and read aloud';

  @override
  String get onboardingWelcomeStepsCaption => 'Three things, then you\'re in';

  @override
  String get onboardingWelcomeStepTaskDetail =>
      'Say one thing and watch it become a task';

  @override
  String get onboardingWelcomeTitle => 'Talk. Lotti turns it into a plan.';

  @override
  String get optionalCategoryLabel => 'Category (optional)';

  @override
  String get outboxActionRemove => 'Remove';

  @override
  String get outboxActionRetry => 'Retry';

  @override
  String get outboxFailedReassurance =>
      'Still saved on this device — it\'ll sync once the problem clears.';

  @override
  String get outboxFilterFailed => 'Failed';

  @override
  String get outboxFilterWaiting => 'Waiting';

  @override
  String get outboxMonitorAttachmentLabel => 'Attachment';

  @override
  String get outboxMonitorDelete => 'delete';

  @override
  String get outboxMonitorDeleteConfirmLabel => 'Delete';

  @override
  String get outboxMonitorDeleteConfirmMessage =>
      'Are you sure you want to delete this sync item? This action cannot be undone.';

  @override
  String get outboxMonitorDeleteFailed => 'Delete failed. Please try again.';

  @override
  String get outboxMonitorDeleteSuccess => 'Item deleted';

  @override
  String get outboxMonitorEmptyDescription =>
      'There are no sync items in this view.';

  @override
  String get outboxMonitorEmptyTitle => 'Outbox is clear';

  @override
  String get outboxMonitorFetchFailed =>
      'Couldn\'t load the outbox. Pull to refresh and try again.';

  @override
  String get outboxMonitorLabelError => 'error';

  @override
  String get outboxMonitorLabelPending => 'pending';

  @override
  String get outboxMonitorLabelSent => 'sent';

  @override
  String get outboxMonitorLabelSuccess => 'success';

  @override
  String get outboxMonitorNoAttachment => 'no attachment';

  @override
  String get outboxMonitorPayloadSizeLabel => 'Size';

  @override
  String get outboxMonitorRetries => 'retries';

  @override
  String get outboxMonitorRetriesLabel => 'Retries';

  @override
  String get outboxMonitorRetry => 'retry';

  @override
  String get outboxMonitorRetryConfirmLabel => 'Retry Now';

  @override
  String get outboxMonitorRetryConfirmMessage => 'Retry this sync item now?';

  @override
  String get outboxMonitorRetryFailed => 'Retry failed. Please try again.';

  @override
  String get outboxMonitorRetryQueued => 'Retry scheduled';

  @override
  String get outboxMonitorSubjectLabel => 'Subject';

  @override
  String get outboxMonitorVolumeChartTitle => 'Daily sync volume';

  @override
  String get outboxRemoveConfirmMessage =>
      'This change hasn\'t synced yet. Removing it here means it won\'t reach your other devices. It stays on this device.';

  @override
  String get outboxRemoveConfirmTitle => 'Remove from queue?';

  @override
  String get outboxRetryAll => 'Retry all';

  @override
  String get outboxShowDetails => 'Show technical details';

  @override
  String get outboxStatusFailed => 'Couldn\'t send';

  @override
  String get outboxStatusSending => 'Sending';

  @override
  String get outboxStatusSent => 'Sent';

  @override
  String get outboxStatusWaiting => 'Waiting to send';

  @override
  String outboxSummaryFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items couldn\'t send',
      one: '1 item couldn\'t send',
    );
    return '$_temp0';
  }

  @override
  String outboxSummaryOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items will send when you reconnect',
      one: '1 item will send when you reconnect',
    );
    return '$_temp0';
  }

  @override
  String outboxSummarySending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sending $count items…',
      one: 'Sending 1 item…',
    );
    return '$_temp0';
  }

  @override
  String get outboxSummarySynced => 'Everything\'s synced';

  @override
  String outboxSummaryWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items waiting to send',
      one: '1 item waiting to send',
    );
    return '$_temp0';
  }

  @override
  String outboxTriedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tried $count times',
      one: 'Tried once',
    );
    return '$_temp0';
  }

  @override
  String get panasCompletionText => 'Thank you for filling out the PANAS!';

  @override
  String get panasCompletionTitle => 'Finished';

  @override
  String get panasEmotionActive => 'Active';

  @override
  String get panasEmotionAfraid => 'Afraid';

  @override
  String get panasEmotionAlert => 'Alert';

  @override
  String get panasEmotionAshamed => 'Ashamed';

  @override
  String get panasEmotionAttentive => 'Attentive';

  @override
  String get panasEmotionDetermined => 'Determined';

  @override
  String get panasEmotionDistressed => 'Distressed';

  @override
  String get panasEmotionEnthusiastic => 'Enthusiastic';

  @override
  String get panasEmotionExcited => 'Excited';

  @override
  String get panasEmotionGuilty => 'Guilty';

  @override
  String get panasEmotionHostile => 'Hostile';

  @override
  String get panasEmotionInspired => 'Inspired';

  @override
  String get panasEmotionInterested => 'Interested';

  @override
  String get panasEmotionIrritable => 'Irritable';

  @override
  String get panasEmotionJittery => 'Jittery';

  @override
  String get panasEmotionNervous => 'Nervous';

  @override
  String get panasEmotionProud => 'Proud';

  @override
  String get panasEmotionScared => 'Scared';

  @override
  String get panasEmotionStrong => 'Strong';

  @override
  String get panasEmotionUpset => 'Upset';

  @override
  String get panasInstructionFootnote =>
      'Watson, D., Clark, L. A., & Tellegen, A. (1988). Development and validation of brief measures of positive and negative affect: The PANAS scales. Journal of Personality and Social Psychology, 54(6), 1063–1070.';

  @override
  String get panasInstructionText =>
      'Indicate to what extent you feel this way right now, that is, at the present moment.\n\n1—Very slightly or not at all,\n2—A little,\n3—Moderately,\n4—Quite a bit,\n5—Extremely';

  @override
  String get panasInstructionTitle =>
      'The Positive and Negative Affect Schedule (PANAS; Watson et al., 1988)';

  @override
  String get panasScaleALittle => 'A little';

  @override
  String get panasScaleExtremely => 'Extremely';

  @override
  String get panasScaleModerately => 'Moderately';

  @override
  String get panasScaleQuiteABit => 'Quite a bit';

  @override
  String get panasScaleVerySlightlyOrNotAtAll => 'Very slightly or not at all';

  @override
  String get privateLabel => 'Private';

  @override
  String get privateSwitchDescription =>
      'Only visible when private entries are shown';

  @override
  String get projectActionAddTask => 'Add task';

  @override
  String get projectActionArchive => 'Archive';

  @override
  String get projectActionDelete => 'Delete';

  @override
  String get projectActionEdit => 'Edit project';

  @override
  String get projectAgentNotProvisioned =>
      'No project agent has been provisioned for this project yet.';

  @override
  String get projectAgentSectionTitle => 'Agent';

  @override
  String get projectArchiveSuccess => 'Project archived';

  @override
  String get projectBriefBlockedLabel => 'Blocked:';

  @override
  String projectBriefBlockedMore(int count) {
    return '+$count more';
  }

  @override
  String projectCountSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count projects',
      one: '$count project',
    );
    return '$_temp0';
  }

  @override
  String get projectCreateButton => 'New Project';

  @override
  String get projectCreateTitle => 'Create Project';

  @override
  String get projectDeleteConfirmBody =>
      'The project will be removed. Its tasks will stay in your journal.';

  @override
  String get projectDeleteConfirmTitle => 'Delete this project?';

  @override
  String get projectDeleteFailed =>
      'Failed to delete project. Please try again.';

  @override
  String get projectDeleteSuccess => 'Project deleted';

  @override
  String get projectDetailTitle => 'Project Details';

  @override
  String get projectErrorCreateFailed => 'Error creating project.';

  @override
  String get projectErrorLoadFailed => 'Failed to load project data.';

  @override
  String get projectErrorLoadProjects => 'Error loading projects';

  @override
  String get projectErrorUpdateFailed =>
      'Failed to update project. Please try again.';

  @override
  String get projectFilterLabel => 'Project';

  @override
  String get projectHealthBandAtRisk => 'At Risk';

  @override
  String get projectHealthBandBlocked => 'Blocked';

  @override
  String get projectHealthBandOnTrack => 'On Track';

  @override
  String get projectHealthBandSurviving => 'Surviving';

  @override
  String get projectHealthBandWatch => 'Watch';

  @override
  String projectHealthConfidence(int confidence) {
    return '$confidence% confidence';
  }

  @override
  String get projectHealthEmptyBody =>
      'Run the project agent to create an assessment from the latest project and task activity.';

  @override
  String get projectHealthEmptyTitle => 'No health assessment yet';

  @override
  String get projectHealthRunNow => 'Run report';

  @override
  String get projectHealthSectionTitle => 'Project health';

  @override
  String projectHealthSummary(int projectCount, int taskCount) {
    String _temp0 = intl.Intl.pluralLogic(
      projectCount,
      locale: localeName,
      other: '$projectCount projects',
      one: '$projectCount project',
    );
    String _temp1 = intl.Intl.pluralLogic(
      taskCount,
      locale: localeName,
      other: '$taskCount tasks',
      one: '$taskCount task',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get projectHealthTitle => 'Projects';

  @override
  String projectLinkedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linked tasks',
      one: '$count linked task',
    );
    return '$_temp0';
  }

  @override
  String get projectManageTooltip => 'Manage projects';

  @override
  String get projectNeedsYourOkTitle => 'Needs your OK';

  @override
  String get projectNextStepAdded => 'Added';

  @override
  String get projectNextStepCreateFailed =>
      'Couldn\'t create the task. Update now to load the current list, or retry.';

  @override
  String get projectNextStepCreating => 'Creating task…';

  @override
  String get projectNextStepDismiss => 'Dismiss';

  @override
  String get projectNextStepDismissed => 'Dismissed';

  @override
  String get projectNextStepDone => 'Done';

  @override
  String get projectNextStepOpenTask => 'Open task';

  @override
  String get projectNextStepRetry => 'Retry';

  @override
  String get projectNextStepsAddAll => 'Add all as tasks';

  @override
  String projectNextStepsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h ago',
      one: '1 h ago',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsAgoJustNow => 'just now';

  @override
  String projectNextStepsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count added',
      one: '1 added',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDismissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dismissed',
      one: '1 dismissed',
    );
    return '$_temp0';
  }

  @override
  String projectNextStepsCountDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count done',
      one: '1 done',
    );
    return '$_temp0';
  }

  @override
  String get projectNextStepsDismissAll => 'Dismiss all';

  @override
  String get projectNextStepsEmpty => 'No open suggestions.';

  @override
  String get projectNextStepsHideHistory => 'Hide history';

  @override
  String projectNextStepsLastLooked(String ago) {
    return 'Last looked $ago.';
  }

  @override
  String projectNextStepsLastRun(String summary, String ago) {
    return 'Last run: $summary · $ago';
  }

  @override
  String get projectNextStepsShowHistory => 'Show history';

  @override
  String projectNextStepsShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String get projectNextStepsSwipeHint =>
      'Swipe a step right to add it, left to dismiss it.';

  @override
  String get projectNoProjects => 'No projects yet';

  @override
  String get projectNotFound => 'Project not found';

  @override
  String projectPickerCreateLabel(String title) {
    return 'Create project “$title”';
  }

  @override
  String get projectPickerLabel => 'Project';

  @override
  String projectPickerOpenProject(String project) {
    return 'Open $project';
  }

  @override
  String get projectPickerUnassigned => 'No project';

  @override
  String get projectPickerUpdateFailed =>
      'Could not change this task\'s project. Check its category and privacy, then try again.';

  @override
  String get projectProposalApply => 'Apply';

  @override
  String get projectProposalKeep => 'Keep as is';

  @override
  String get projectProposedTaskSubtitle => 'Task the agent wants to create';

  @override
  String get projectProposedTaskTag => 'Proposed';

  @override
  String get projectRecommendationsTitle => 'Up next';

  @override
  String get projectRecommendationUpdateError =>
      'Couldn\'t update the recommendation. Please try again.';

  @override
  String get projectsClearFilters => 'Clear filters';

  @override
  String get projectsEmptyBody =>
      'Create a project to bring related tasks, progress, and agent insight together.';

  @override
  String get projectsEmptyCurrentBody =>
      'Completed and archived projects are out of the way. Switch to All to revisit them.';

  @override
  String get projectsEmptyCurrentTitle => 'No current projects';

  @override
  String get projectsEmptyFilteredBody =>
      'Adjust your search or filters to bring matching projects back into view.';

  @override
  String get projectsEmptyFilteredTitle => 'No projects match this view';

  @override
  String get projectsEmptyTitle => 'Start your first project';

  @override
  String get projectsFilterOnlyOutOfDate => 'Only out-of-date summaries';

  @override
  String get projectsFilterStatusLabel => 'Status:';

  @override
  String get projectsFilterTooltip => 'Filter projects';

  @override
  String get projectShowcaseAiReportTitle => 'AI Report';

  @override
  String projectShowcaseBlockedLegend(int count) {
    return '$count Blocked';
  }

  @override
  String projectShowcaseBlockedTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks blocked',
      one: '$count task blocked',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseCompletedLegend(int count) {
    return '$count Completed';
  }

  @override
  String get projectShowcaseDescriptionTitle => 'Description';

  @override
  String projectShowcaseDueDate(String date) {
    return 'Due $date';
  }

  @override
  String get projectShowcaseHealthScoreDescription =>
      'This score is based on task velocity, blockers, and time left to deadline.';

  @override
  String get projectShowcaseHealthScoreTitle => 'Health Score';

  @override
  String get projectShowcaseNoResults => 'No projects match your search.';

  @override
  String get projectShowcaseOneOnOneReviewsTab => 'One-on-one Reviews';

  @override
  String get projectShowcaseOngoing => 'Ongoing';

  @override
  String get projectShowcaseProjectTasksTab => 'Project Tasks';

  @override
  String get projectShowcaseSearchHint => 'Search projects';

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
      other: '$completed/$total tasks completed',
      one: '$completed/$total task completed',
    );
    return '$_temp0';
  }

  @override
  String projectShowcaseUpdatedHoursAgo(int hours) {
    return 'Updated ${hours}h ago ↻';
  }

  @override
  String projectShowcaseUpdatedMinutesAgo(int minutes) {
    return 'Updated ${minutes}m ago ↻';
  }

  @override
  String get projectShowcaseUsefulness => 'Usefulness';

  @override
  String get projectShowcaseViewBlocker => 'View blocker';

  @override
  String get projectsInferenceProfileMissing => 'Inference profile missing';

  @override
  String get projectsInferenceProfileNone => 'No inference profile';

  @override
  String get projectsScopeAll => 'All';

  @override
  String get projectsScopeCurrent => 'Current';

  @override
  String get projectsShowInferenceProfile => 'Show inference profile';

  @override
  String get projectsSortActionable => 'Needs attention';

  @override
  String get projectsSortName => 'Name';

  @override
  String get projectsSortRecent => 'Recently updated';

  @override
  String get projectsSortTargetDate => 'Target date';

  @override
  String get projectsSortTooltip => 'Sort projects';

  @override
  String get projectStatusActive => 'Active';

  @override
  String get projectStatusArchived => 'Archived';

  @override
  String get projectStatusChangeTitle => 'Change status';

  @override
  String get projectStatusCompleted => 'Completed';

  @override
  String get projectStatusMonitoring => 'Monitoring';

  @override
  String get projectStatusOnHold => 'On Hold';

  @override
  String get projectStatusOpen => 'Open';

  @override
  String get projectSummaryOutdated => 'Summary outdated.';

  @override
  String projectSummaryOutdatedScheduled(String date, String time) {
    return 'Summary outdated. Next update $date at $time.';
  }

  @override
  String get projectsUnavailableCategory => 'Unavailable category';

  @override
  String get projectTargetDateLabel => 'Target Date';

  @override
  String get projectTaskProgressNone => 'No tasks';

  @override
  String get projectTasksDoneInGroups => 'Keep done tasks in their groups';

  @override
  String get projectTasksDueLater => 'Later';

  @override
  String get projectTasksDueNone => 'No due date';

  @override
  String get projectTasksDueOverdue => 'Overdue';

  @override
  String get projectTasksDueThisWeek => 'This week';

  @override
  String get projectTasksGroupBy => 'Group by';

  @override
  String get projectTasksGroupByCreationMonth => 'Creation month';

  @override
  String get projectTasksGroupByDueWindow => 'Due window';

  @override
  String get projectTasksGroupByNone => 'None';

  @override
  String get projectTasksGroupByPriority => 'Priority';

  @override
  String get projectTasksGroupByStatus => 'Status';

  @override
  String projectTasksGroupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get projectTasksGroupDone => 'Done';

  @override
  String get projectTasksSortActionability => 'Actionability';

  @override
  String get projectTasksSortAndGroup => 'Sort and group';

  @override
  String get projectTasksSortBy => 'Sort by';

  @override
  String get projectTasksSortCreated => 'Created';

  @override
  String get projectTasksSortDueDate => 'Due date';

  @override
  String get projectTasksSortEstimate => 'Estimate';

  @override
  String get projectTasksSortPriority => 'Priority';

  @override
  String get projectTasksSortRecentlyUpdated => 'Recently updated';

  @override
  String get projectTasksSortTitle => 'Title';

  @override
  String get projectTimelineTitle => 'Timeline';

  @override
  String projectTimeTracked(String duration) {
    return '$duration tracked';
  }

  @override
  String get projectTitleLabel => 'Project Title';

  @override
  String get projectTitleRequired => 'Project title cannot be empty';

  @override
  String get promptDefaultModelBadge => 'Default';

  @override
  String get promptGenerationCardTitle => 'AI Coding Prompt';

  @override
  String get promptGenerationCopiedSnackbar => 'Prompt copied to clipboard';

  @override
  String get promptGenerationCopyButton => 'Copy Prompt';

  @override
  String get promptGenerationCopyTooltip => 'Copy prompt to clipboard';

  @override
  String get promptGenerationExpandTooltip => 'Show full prompt';

  @override
  String get promptGenerationFullPromptLabel => 'Full Prompt:';

  @override
  String get promptGenerationPlayTooltip => 'Read prompt aloud';

  @override
  String get promptSelectionModalTitle => 'Select Preconfigured Prompt';

  @override
  String get provisionedSyncCopiedToClipboard => 'Copied to clipboard';

  @override
  String get provisionedSyncDisconnect => 'Stop syncing this device';

  @override
  String get provisionedSyncDone => 'Connected';

  @override
  String get provisionedSyncError => 'That code didn\'t work';

  @override
  String get provisionedSyncErrorConfigurationFailed =>
      'Something went wrong while connecting. Try again; if it keeps failing, check the other device is still syncing.';

  @override
  String get provisionedSyncErrorLoginFailed =>
      'The server didn\'t accept that code\'s sign-in details. A code stops working once the account password changes — get a fresh one from your other device, or just retry if the connection dropped.';

  @override
  String get provisionedSyncErrorUntrusted =>
      'This code isn\'t signed by Lotti Sync, so it wasn\'t used and nothing on this device changed. Get a fresh code from your subscription or from one of your own devices.';

  @override
  String get provisionedSyncImportButton => 'Continue';

  @override
  String get provisionedSyncImportHint => 'Paste the pairing code here';

  @override
  String get provisionedSyncImportTitle => 'Set up sync';

  @override
  String get provisionedSyncJoiningRoom => 'Setting up shared storage…';

  @override
  String get provisionedSyncLoggingIn => 'Connecting to your sync account…';

  @override
  String get provisionedSyncPasteClipboard => 'Paste from clipboard';

  @override
  String get provisionedSyncRetry => 'Retry';

  @override
  String get provisionedSyncRotatingPassword => 'Securing this device…';

  @override
  String get provisionedSyncSubtitle => 'Pair and manage your devices';

  @override
  String get provisionedSyncSummaryHomeserver => 'Sync server';

  @override
  String get provisionedSyncSummaryUser => 'Sync account';

  @override
  String get provisionedSyncTitle => 'Devices';

  @override
  String get queryActionsAccept => 'Accept';

  @override
  String get queryActionsAcceptAll => 'Accept all';

  @override
  String get queryActionsDismiss => 'Dismiss';

  @override
  String get queryActionsDismissAll => 'Dismiss all';

  @override
  String get queryActionsIncomplete =>
      'Some changes could not be applied. Applied changes will not be repeated when you retry.';

  @override
  String get queryActionsReview => 'Proposed changes';

  @override
  String queryActionsTarget(String target) {
    return 'For: $target';
  }

  @override
  String get queryAllSources => 'All';

  @override
  String get queryArchiveChat => 'Archive chat';

  @override
  String get queryArchiveConfirmation =>
      'Chat archived. Its conclusions remain available.';

  @override
  String get queryArchivedChats => 'Archived chats';

  @override
  String get queryArchivedReadOnly =>
      'This chat is archived. Restore it to continue the conversation.';

  @override
  String get queryAsk => 'Ask';

  @override
  String get queryAskCategory => 'Ask about this category';

  @override
  String get queryAskProject => 'Ask about this project';

  @override
  String get queryAskTask => 'Ask about this task';

  @override
  String get queryAudioFailed =>
      'Audio could not be prepared or played. Try again.';

  @override
  String queryAudioListen(String start, String end) {
    return 'Listen · $start–$end';
  }

  @override
  String get queryAudioMissingFile =>
      'The recording isn’t available on this device yet.';

  @override
  String get queryAudioNoMatch =>
      'This quote could not be matched unambiguously to the recording. You can still open the full entry.';

  @override
  String get queryAudioOpenRecording => 'Open recording';

  @override
  String queryAudioPlaying(String start, String end) {
    return 'Playing $start–$end';
  }

  @override
  String get queryAudioPrepare => 'Prepare audio excerpt';

  @override
  String get queryAudioPreparing => 'Preparing audio…';

  @override
  String get queryAudioReadAloud => 'Read answer aloud';

  @override
  String get queryAudioReading => 'Reading answer aloud';

  @override
  String get queryAudioRetry => 'Retry audio';

  @override
  String get queryAudioSetupDetails => 'Setup details';

  @override
  String get queryAudioSetupRequired =>
      'Audio excerpts need a compatible transcription model.';

  @override
  String get queryAudioStale =>
      'The recording has changed. Prepare the timestamps again.';

  @override
  String get queryAudioStop => 'Stop audio';

  @override
  String get queryAudioTimingUnavailable =>
      'To prepare excerpts, select Melious Whisper or a supported Mistral Voxtral transcription model in this agent’s inference profile. The provider URL must use HTTPS.';

  @override
  String get queryAudioTooLarge =>
      'Preparing timestamps supports recordings up to 25 MB. Choose a smaller recording.';

  @override
  String get queryAudioUploadNotice =>
      'Preparing timestamps sends this recording to the transcription provider configured for this agent.';

  @override
  String get queryCategoryAgent => 'Category agent';

  @override
  String get queryChats => 'Chats';

  @override
  String queryChecked(int count) {
    return 'Sources checked: $count';
  }

  @override
  String get queryCloseChat => 'Close chat';

  @override
  String get queryCopied => 'Copied';

  @override
  String get queryCopyQuote => 'Copy quote';

  @override
  String get queryCoverage => 'What was searched';

  @override
  String get queryCoverageCategory => 'This category';

  @override
  String get queryCoverageExcluded => 'Other categories were not searched.';

  @override
  String get queryCoverageUnreadable =>
      'No searchable text when this answer was written. Open the recording to inspect it.';

  @override
  String get queryCoverageWider => 'Other entries in this category';

  @override
  String get queryDeleteChat => 'Delete chat';

  @override
  String get queryDeleteExplanation =>
      'Delete this conversation? Choose what happens to its shared conclusions. Source entries are unaffected.';

  @override
  String get queryDeleteForget => 'Delete and forget conclusions';

  @override
  String get queryDeleteKeep => 'Delete and keep conclusions';

  @override
  String get queryDictated =>
      'You can edit the transcript before sending your question. Audio may already have been sent to your transcription provider.';

  @override
  String get queryDraftProvisional => 'Draft · not yet verified';

  @override
  String get queryDraftRetracted =>
      'The draft answer could not be verified. Try again.';

  @override
  String get queryEarlierTextOmitted => '[Earlier text not shown]';

  @override
  String get queryEmptyBody =>
      'Ask about decisions and earlier work. Answers distinguish summaries from exact passages.';

  @override
  String get queryEmptyBodyTask =>
      'Ask about this task, or have something changed or written. What you say here counts as part of the task, like a note.';

  @override
  String get queryExactStoredText => 'Exact stored text';

  @override
  String get queryExactText => 'Show exact text';

  @override
  String get queryExampleDecision => 'What did we agree on?';

  @override
  String get queryExampleMeeting => 'In which meeting did we discuss this?';

  @override
  String get queryExampleSuggestion => 'Was that a decision or a suggestion?';

  @override
  String get queryExpanding => 'Checking other entries in this category…';

  @override
  String get queryFailed => 'The search could not finish. Try again.';

  @override
  String get queryForgetConclusions => 'Forget conclusions';

  @override
  String get queryHideExactText => 'Hide exact text';

  @override
  String get queryHideSurrounding => 'Hide surrounding text';

  @override
  String get queryHomeOnly => 'Home scope only';

  @override
  String get queryHomeScope => 'Home scope';

  @override
  String get queryIncomplete =>
      'Coverage is incomplete. Missing evidence does not mean the discussion never happened.';

  @override
  String get queryIncompleteShort => 'Some sources could not be checked.';

  @override
  String get queryInferenceUnavailable =>
      'No usable inference setup. Configure the agent’s model or the category’s default profile, then retry.';

  @override
  String get queryKeepConclusions => 'Keep conclusions';

  @override
  String get queryLaterTextOmitted => '[Later text not shown]';

  @override
  String get queryMachineTranscript =>
      'Machine transcript: exact stored wording, not checked against the audio.';

  @override
  String queryMemoryCount(int count) {
    return 'Conclusions available from earlier chats: $count';
  }

  @override
  String queryMissingTranscripts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count recordings had no searchable text when this answer was written.',
      one: '1 recording had no searchable text when this answer was written.',
    );
    return '$_temp0';
  }

  @override
  String get queryNewChat => 'New chat';

  @override
  String get queryNoAgent =>
      'This scope needs its usual agent assignment before you can chat. Return to details to configure it.';

  @override
  String get queryNotes => 'Notes';

  @override
  String get queryOpenCurrentEntry => 'Open current entry';

  @override
  String get queryOpenEntry => 'Open entry';

  @override
  String get queryOriginalsHome =>
      'Checks this task and its directly linked entries only.';

  @override
  String get queryOtherProject => 'Beyond the home scope';

  @override
  String get queryPreparingAnswer => 'Preparing an answer…';

  @override
  String queryReachCategory(String category) {
    return 'Searches this scope and $category.';
  }

  @override
  String queryReachCategoryOnly(String category) {
    return 'Searches within $category.';
  }

  @override
  String get queryReachHome =>
      'Searches only this scope and its linked entries.';

  @override
  String get queryReachUncategorized =>
      'Searches this task and its directly linked uncategorized entries only.';

  @override
  String get queryRecall => 'This answer used saved conclusions.';

  @override
  String get queryRecordings => 'Recordings';

  @override
  String get queryRecordingTranscript => 'Recording transcript';

  @override
  String get queryRenameChat => 'Rename chat';

  @override
  String get queryRestoreChat => 'Restore chat';

  @override
  String querySavedConclusion(String date) {
    return 'Conclusion saved $date';
  }

  @override
  String get querySavedQuote =>
      'This saved quote reflects the source when the answer was written.';

  @override
  String querySavedVersion(String version) {
    return 'Saved version: $version';
  }

  @override
  String get querySavedVersionUnavailable => 'Version date unavailable';

  @override
  String get querySearching => 'Checking available information…';

  @override
  String get querySearchScope => 'Search scope and filters';

  @override
  String querySourceAction(String action, String source) {
    return '$action: $source';
  }

  @override
  String get querySourceChanged => 'Source has changed';

  @override
  String get querySourceDeleted => 'Source deleted';

  @override
  String get querySourceMoved => 'Source moved to another category';

  @override
  String get querySummaryBased => 'Based on summaries';

  @override
  String get querySummaryCoverage =>
      'This answer uses task or project summaries. Original entries were not inspected.';

  @override
  String get querySummaryCurrent =>
      'Open a task or project to inspect its current summary. It may have changed since this answer.';

  @override
  String get querySummaryIncomplete =>
      'Some information is missing from the available summaries.';

  @override
  String get querySummaryOwners => 'About this answer';

  @override
  String get querySurroundingLimit =>
      'This is the saved excerpt, which may not include the full discussion.';

  @override
  String get querySurroundingText => 'Show surrounding text';

  @override
  String get queryTranscribing =>
      'Transcribing your recording. Audio may already be with your provider.';

  @override
  String get queryUnavailable =>
      'This scope is no longer available with your current visibility settings.';

  @override
  String get queryUnread => 'New answer';

  @override
  String queryWelcomeCategory(String agentName) {
    return 'Ask $agentName about this category';
  }

  @override
  String queryWelcomeProject(String agentName) {
    return 'Ask $agentName about this project';
  }

  @override
  String queryWelcomeTask(String agentName) {
    return 'Ask $agentName about this task';
  }

  @override
  String get queryWriteItNow => 'Write it now';

  @override
  String get queueCatchUpNowButton => 'Catch up now';

  @override
  String get queueCatchUpNowDone => 'Catch-up kicked — queue is draining.';

  @override
  String queueCatchUpNowError(String reason) {
    return 'Catch-up failed: $reason';
  }

  @override
  String get queueDepthCardEmpty => 'Queue empty — worker is caught up.';

  @override
  String get queueDepthCardLoading => 'Reading queue depth…';

  @override
  String get queueDepthCardTitle => 'Inbound queue';

  @override
  String get queueFetchAllHistoryCancel => 'Cancel';

  @override
  String queueFetchAllHistoryCancelled(int events) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events events',
      one: '1 event',
      zero: 'no events',
    );
    return 'Cancelled — $_temp0 fetched so far.';
  }

  @override
  String get queueFetchAllHistoryClose => 'Close';

  @override
  String get queueFetchAllHistoryDescription =>
      'Walks the room\'s entire visible history into the queue. Safe to cancel; a later run resumes from where pagination stopped.';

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
      other: 'Fetched $events events across $_temp0.',
      one: 'Fetched 1 event across $_temp1.',
      zero: 'No events fetched.',
    );
    return '$_temp2';
  }

  @override
  String queueFetchAllHistoryError(String reason) {
    return 'Fetch stopped: $reason';
  }

  @override
  String get queueFetchAllHistoryErrorUnknown => 'Fetch stopped unexpectedly.';

  @override
  String queueFetchAllHistoryProgress(int events, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: 'Page $pages  ·  $events events fetched',
      one: 'Page $pages  ·  1 event fetched',
    );
    return '$_temp0';
  }

  @override
  String get queueFetchAllHistoryTitle => 'Fetching history';

  @override
  String queueSkippedBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skipped',
      one: '1 skipped',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedCardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count sync events the queue gave up on. Tap retry to re-attempt.',
      one: '1 sync event the queue gave up on. Tap retry to re-attempt.',
    );
    return '$_temp0';
  }

  @override
  String get queueSkippedCardTitle => 'Skipped events';

  @override
  String get queueSkippedRetryAll => 'Retry skipped events';

  @override
  String queueSkippedRetryAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events queued for retry.',
      one: '1 event queued for retry.',
      zero: 'No skipped events to retry.',
    );
    return '$_temp0';
  }

  @override
  String queueSkippedRetryAllError(String reason) {
    return 'Retry failed: $reason';
  }

  @override
  String get readAloudBack => 'Back 15 seconds';

  @override
  String get readAloudContinue => 'Continue reading';

  @override
  String get readAloudFollow => 'Follow along';

  @override
  String get readAloudForward => 'Forward 15 seconds';

  @override
  String readAloudListen(int minutes) {
    return 'Listen · about $minutes min';
  }

  @override
  String get readAloudPause => 'Pause reading';

  @override
  String get readAloudPlayAgain => 'Play again';

  @override
  String get readAloudPosition => 'Reading position';

  @override
  String readAloudSpeed(String speed) {
    return 'Reading speed $speed×';
  }

  @override
  String recordingStripBackTo(String subject) {
    return 'Back to $subject';
  }

  @override
  String get recordingStripPausedFor => 'Paused';

  @override
  String get recordingStripPausedHere => 'Paused here';

  @override
  String get recordingStripRecordingFor => 'Recording for';

  @override
  String get recordingStripRecordingHere => 'Recording here';

  @override
  String get recordingStripVoiceNote => 'Voice note';

  @override
  String get referenceImageContinue => 'Continue';

  @override
  String referenceImageContinueWithCount(int count) {
    return 'Continue ($count)';
  }

  @override
  String get referenceImageLoadError =>
      'Failed to load images. Please try again.';

  @override
  String referenceImageSelectionSubtitle(int maxImages) {
    return 'Choose up to $maxImages images to guide the AI\'s visual style';
  }

  @override
  String get referenceImageSelectionTitle => 'Select Reference Images';

  @override
  String get referenceImageSkip => 'Skip';

  @override
  String relationshipAboutShowAll(int count) {
    return 'Show all ($count)';
  }

  @override
  String get relationshipAboutShowLess => 'Show less';

  @override
  String relationshipAboutTitle(String name) {
    return 'About $name';
  }

  @override
  String get relationshipActionCall => 'Call';

  @override
  String get relationshipActionEmail => 'Email';

  @override
  String get relationshipActionFailed => 'Nothing on this device can open that';

  @override
  String get relationshipActionMessage => 'Message';

  @override
  String get relationshipAddChannelButton => 'Add channel';

  @override
  String get relationshipAddChannelFromContacts => 'or from contacts';

  @override
  String relationshipAddNote(String name) {
    return 'Add a note about $name';
  }

  @override
  String get relationshipAddPhotos => 'Add photos';

  @override
  String relationshipAddToTimeline(String name) {
    return 'Add to $name\'s timeline';
  }

  @override
  String get relationshipAgentFailedBody =>
      'The provider returned an error before the briefing was written. Your check-ins are unchanged.';

  @override
  String get relationshipAgentFailedNoModel =>
      'No model is set up for briefings. Choose one, or add one in AI Settings.';

  @override
  String get relationshipAgentFailedPlain => 'Last run failed';

  @override
  String relationshipAgentLastRunFailed(String time) {
    return 'Last run failed · $time';
  }

  @override
  String relationshipAgentNoBriefingBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No briefing yet. Update now writes one from your $count check-ins; it never sees the phone number or email.',
      one: 'No briefing yet. Update now writes one from your check-in; it never sees the phone number or email.',
      zero: 'No briefing yet. Update now writes one once you have logged a check-in; it never sees the phone number or email.',
    );
    return '$_temp0';
  }

  @override
  String relationshipAgentNotEnrolledBody(String name) {
    return 'Turn on reminders for $name to get a reminder when it has been a while, a briefing and a chat.';
  }

  @override
  String get relationshipAgentPausedBody =>
      'Briefings pause while this person is dormant or archived.';

  @override
  String relationshipAgentSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count check-ins',
      one: '1 check-in',
    );
    return 'Sources: $_temp0 · contact channels never sent';
  }

  @override
  String get relationshipAgentTryAgain => 'Try again';

  @override
  String get relationshipAgentWatching => 'Agent watching';

  @override
  String relationshipAgentWatchingNextLook(String day) {
    return 'Agent watching · next look $day';
  }

  @override
  String get relationshipAgentWriting => 'Writing the briefing…';

  @override
  String relationshipBannerSemanticLabel(String personName) {
    return 'Relationship banner for $personName';
  }

  @override
  String get relationshipBirthdayAdd => 'Add birthday';

  @override
  String get relationshipBirthdayLabel => 'Birthday';

  @override
  String get relationshipBriefingRequestFailed =>
      'Could not request the briefing.';

  @override
  String get relationshipBriefingTitle => 'Briefing';

  @override
  String relationshipBringUpBefore(String day) {
    return 'Bring up before $day';
  }

  @override
  String relationshipCadenceEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Every $days days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCadenceFortnightly => 'Every two weeks';

  @override
  String get relationshipCadenceMonthly => 'Monthly';

  @override
  String get relationshipCadenceOnTrack => 'On track';

  @override
  String get relationshipCadencePromptLabel => 'How often?';

  @override
  String get relationshipCadenceQuarterly => 'Quarterly';

  @override
  String get relationshipCadenceWeekly => 'Weekly';

  @override
  String relationshipCallConfirmTitle(String name) {
    return 'Call $name?';
  }

  @override
  String get relationshipCaptureCheckIn => 'Log as a check-in';

  @override
  String relationshipCaptureDue(String day) {
    return 'Due $day';
  }

  @override
  String relationshipCaptureFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'File $count items',
      one: 'File 1 item',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCaptureFileFailed =>
      'Some items could not be filed. They are still here.';

  @override
  String get relationshipCaptureHeard => 'Here\'s what I heard';

  @override
  String get relationshipCaptureKeepVoiceNote => 'Keep as a voice note';

  @override
  String get relationshipCaptureKeptNoSorter =>
      'Saved as a voice note, with its words. No model can sort it.';

  @override
  String get relationshipCaptureKeptNothingToFile =>
      'Saved as a voice note — nothing in it to file on its own.';

  @override
  String get relationshipCaptureKeptNoTranscriber =>
      'Saved as a voice note. Nothing can transcribe it yet.';

  @override
  String get relationshipCaptureKeptNoWords =>
      'Saved as a voice note. No words came through.';

  @override
  String get relationshipCaptureKeptSortFailed =>
      'Saved as a voice note, with its words. Sorting did not work — use Sort this on its row to try again.';

  @override
  String get relationshipCaptureListening => 'Listening back…';

  @override
  String get relationshipCaptureMeeting => 'Plan a meeting';

  @override
  String get relationshipCaptureNoDue => 'No due date';

  @override
  String get relationshipCaptureNote => 'Keep as a note';

  @override
  String relationshipCaptureNotPlaced(String name) {
    return 'The recording is saved in your journal, but it could not be put on $name\'s timeline.';
  }

  @override
  String get relationshipCaptureSorting => 'Sorting what you said…';

  @override
  String get relationshipCaptureTask => 'Add a task';

  @override
  String relationshipCaptureTitle(String name) {
    return 'Speak about $name';
  }

  @override
  String relationshipCaptureUnsortedTitle(String name) {
    return 'Sort what you said about $name?';
  }

  @override
  String get relationshipChatAgentName => 'Briefing agent';

  @override
  String get relationshipChatAgentSubtitle =>
      'Knows your check-ins, not the channels';

  @override
  String relationshipChatAgentTitle(String name) {
    return '$name · briefing agent';
  }

  @override
  String relationshipChatEmpty(String name) {
    return 'Start a conversation with the briefing agent about $name.';
  }

  @override
  String relationshipChatPlaceholder(String name) {
    return 'Talk to the agent about $name…';
  }

  @override
  String get relationshipChatTooltip => 'Chat about this person';

  @override
  String get relationshipChatUnavailable =>
      'No agent yet — turn on reminders for this person first.';

  @override
  String get relationshipCheckInAddComment => 'Add comment';

  @override
  String get relationshipCheckInAddPhoto => 'Photo';

  @override
  String relationshipCheckInCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInEmpty =>
      'Nothing added yet. Add a comment, a recording or a photo.';

  @override
  String get relationshipCheckInGone => 'This check-in no longer exists.';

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
      other: '$count recordings',
      one: '1 recording',
    );
    return '$_temp0';
  }

  @override
  String get relationshipCheckInReminderBody => 'A good moment to reach out.';

  @override
  String relationshipCheckInReminderTitle(String name) {
    return 'Check in with $name?';
  }

  @override
  String get relationshipCheckInsLabel => 'Check-ins';

  @override
  String relationshipCheckInTitle(String name) {
    return 'Check-in with $name';
  }

  @override
  String relationshipCheckInVideoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get relationshipContactLinked => 'Contact details copied';

  @override
  String get relationshipContactLinkFailed =>
      'Could not save the contact details';

  @override
  String get relationshipContactMissing => 'That contact isn\'t on this device';

  @override
  String get relationshipContactNoChanges => 'Nothing new to copy';

  @override
  String relationshipCreateTask(String name) {
    return 'Add a task for $name';
  }

  @override
  String get relationshipCreateTitle => 'Add person';

  @override
  String relationshipDaysOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String get relationshipDeleteConfirmMessage =>
      'Their check-ins are deleted too. This cannot be undone.';

  @override
  String relationshipDeleteConfirmTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get relationshipDeleteMenuItem => 'Delete person';

  @override
  String get relationshipDiscardChangesMessage =>
      'Discard your changes? Nothing you typed has been saved.';

  @override
  String relationshipDueDay(String day) {
    return 'Due $day';
  }

  @override
  String get relationshipDueToday => 'Due today';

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
  String get relationshipEditTitle => 'Edit person';

  @override
  String get relationshipErrorCreateFailed =>
      'Could not save this person. Please try again.';

  @override
  String get relationshipErrorDeleteFailed =>
      'Could not delete this person. Please try again.';

  @override
  String get relationshipErrorLinkTaskFailed =>
      'Could not link the task. Please try again.';

  @override
  String get relationshipErrorUpdateFailed =>
      'Could not save the changes. Please try again.';

  @override
  String get relationshipFormCategoryProfileHint =>
      'Unless you choose an AI setup for their agent yourself, it briefs with the AI profile this category names, or with your default when it names none.';

  @override
  String get relationshipFormImportantBody =>
      'Turns on reminders, a briefing and a chat. Check-in notes go to the agent; contact channels never do.';

  @override
  String relationshipFormImportantBodyNamed(String name) {
    return 'Turns on reminders, a briefing and a chat for $name. Check-in notes go to the agent; contact channels never do.';
  }

  @override
  String get relationshipFormReachTitle => 'How to reach them';

  @override
  String get relationshipFormWhoTitle => 'Who';

  @override
  String get relationshipHealthNeedsAttention => 'Needs attention';

  @override
  String get relationshipHealthSteady => 'Steady';

  @override
  String get relationshipHealthStrained => 'Strained';

  @override
  String get relationshipHealthThriving => 'Thriving';

  @override
  String get relationshipImportAction => 'Import from contacts';

  @override
  String relationshipImportAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people added',
      one: '1 person added',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportConfirmButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count people',
      one: 'Add 1 person',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportEmpty => 'No contacts on this device';

  @override
  String get relationshipImportFailed => 'Could not add anyone';

  @override
  String get relationshipImportGrantButton => 'Allow access';

  @override
  String get relationshipImportImportantBody =>
      'Reminders, briefings and a chat. Without it, nothing runs on its own.';

  @override
  String get relationshipImportNoMatches => 'No contacts match your search';

  @override
  String get relationshipImportOpenSettings => 'Open settings';

  @override
  String get relationshipImportPermissionBody =>
      'Lotti reads your contacts only while this picker is open, and copies only the people you choose.';

  @override
  String get relationshipImportRetry => 'Try again';

  @override
  String relationshipImportReviewButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Review $count',
      one: 'Review 1',
    );
    return '$_temp0';
  }

  @override
  String relationshipImportReviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people selected · contact details stay on this device',
      one: '1 person selected · contact details stay on this device',
    );
    return '$_temp0';
  }

  @override
  String get relationshipImportReviewTitle => 'Before you add them';

  @override
  String get relationshipImportSearchHint => 'Search contacts';

  @override
  String get relationshipImportSelectHint =>
      'Tick the people you want to add. You choose who gets reminders in the next step.';

  @override
  String get relationshipImportSettingsBody =>
      'Contact access is turned off. Turn it on in system settings to import people.';

  @override
  String get relationshipImportTitle => 'Add people';

  @override
  String get relationshipImportUnsupported =>
      'Contact import is available on phones and tablets. Add contact details by hand here.';

  @override
  String get relationshipJustAdded => 'Just added';

  @override
  String get relationshipKnownTermsBody =>
      'People, pets and places you mention with them, separated by semicolons. Dictated check-ins spell them this way.';

  @override
  String get relationshipKnownTermsHint => 'Sam; Luna; Lisbon';

  @override
  String get relationshipKnownTermsLabel => 'Names that come up';

  @override
  String relationshipLastSpoke(String time) {
    return 'last spoke $time';
  }

  @override
  String get relationshipLinkContact => 'Link contact';

  @override
  String get relationshipLinkedTasksLabel => 'Tasks';

  @override
  String get relationshipLogCheckIn => 'Log check-in';

  @override
  String relationshipMeetingDefaultTitle(String name) {
    return 'Meet $name';
  }

  @override
  String get relationshipMeetingSave => 'Plan meeting';

  @override
  String get relationshipMeetingSaveFailed => 'Could not plan the meeting.';

  @override
  String get relationshipMeetingStartsLabel => 'Starts';

  @override
  String relationshipMeetingStartsSemantics(String time) {
    return 'Starts: $time. Change';
  }

  @override
  String get relationshipMeetingTitleLabel => 'Title';

  @override
  String get relationshipMoreActions => 'More actions';

  @override
  String get relationshipNameLabel => 'Name';

  @override
  String get relationshipNameRequired => 'A name is required';

  @override
  String relationshipNextDueOn(String day) {
    return 'Next due $day';
  }

  @override
  String get relationshipNextMeetingLabel => 'Next meeting';

  @override
  String relationshipNextTimeFromEarlier(String day) {
    return 'From your check-in on $day';
  }

  @override
  String get relationshipNicknameLabel => 'Nickname';

  @override
  String get relationshipNoteHint =>
      'Where you met, what they love, a gift idea…';

  @override
  String get relationshipNotEnrolled => 'No reminders';

  @override
  String get relationshipNotePin => 'Pin to About';

  @override
  String get relationshipNoteSaveFailed => 'Could not save the note.';

  @override
  String relationshipNoteSheetTitle(String name) {
    return 'Note about $name';
  }

  @override
  String get relationshipNotFound => 'This person is no longer tracked.';

  @override
  String get relationshipPageLoadFailed => 'This person\'s page didn\'t load.';

  @override
  String get relationshipPayAttentionTo => 'Pay attention to';

  @override
  String get relationshipPhotoAddBanner => 'Add banner';

  @override
  String get relationshipPhotoAdjustCrop => 'Adjust crop';

  @override
  String get relationshipPhotoBanner => 'Banner';

  @override
  String get relationshipPhotoCardTitle => 'Photo';

  @override
  String get relationshipPhotoChange => 'Change';

  @override
  String get relationshipPhotoChoose => 'Choose from library';

  @override
  String get relationshipPhotoDragToReposition => 'Drag to reposition';

  @override
  String get relationshipPhotoFace => 'Face';

  @override
  String get relationshipPhotoPaste => 'Paste';

  @override
  String get relationshipPhotoPrivacy =>
      'Only on your devices · the agent never sees it';

  @override
  String get relationshipPhotoRemove => 'Remove photo';

  @override
  String get relationshipPhotoRemoveAction => 'Remove';

  @override
  String get relationshipPhotoSaveFailed => 'Could not save the photo';

  @override
  String get relationshipPhotoSectionIntro =>
      'Only on your devices · the agent never sees it · changes save right away';

  @override
  String relationshipPhotoSheetTitle(String name) {
    return 'Photo of $name';
  }

  @override
  String get relationshipPickerSearchHint => 'Search people';

  @override
  String relationshipPlanMeeting(String name) {
    return 'Plan a meeting with $name';
  }

  @override
  String relationshipPostCallAskCall(String name) {
    return 'Did you reach $name?';
  }

  @override
  String relationshipPostCallAskMessage(String name) {
    return 'Did you write to $name?';
  }

  @override
  String get relationshipPostCallDismiss => 'Not this time';

  @override
  String relationshipPostCallMeta(String time, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'about $minutes min',
      one: 'about 1 min',
      zero: 'under a minute',
    );
    return 'started $time · $_temp0';
  }

  @override
  String get relationshipPostCallYes => 'Yes, log it';

  @override
  String relationshipProposalAdded(String title) {
    return 'Added → $title';
  }

  @override
  String relationshipProposalEvidence(String date) {
    return 'From the check-in on $date';
  }

  @override
  String get relationshipProposalUndoFailed =>
      'Could not undo. The task may have changed.';

  @override
  String get relationshipReachPrivacy =>
      'Stays on this device · never shared with the AI';

  @override
  String get relationshipRelinkContact => 'Link a different contact';

  @override
  String get relationshipReminderPausedBody =>
      'It comes back then, unless you log a check-in first.';

  @override
  String relationshipReminderPausedTitle(String time) {
    return 'Reminder paused until $time';
  }

  @override
  String get relationshipReminderSnoozeLonger => 'Snooze longer';

  @override
  String get relationshipRemindersOfferTitle => 'Reminders and briefings';

  @override
  String relationshipRemindersPillSemantics(String cadence) {
    return 'Reminders: $cadence. Tap to change.';
  }

  @override
  String get relationshipRemindersSheetTitle => 'Reminders';

  @override
  String get relationshipRemindersSwitchLabel => 'Remind me to stay in touch';

  @override
  String get relationshipsEmptyHint =>
      'Jot a line after you talk. Lotti shows who you have not spoken to in a while and, if you like, reminds you.';

  @override
  String get relationshipsEmptyState =>
      'Add the people you want to stay close to.';

  @override
  String get relationshipsGroupDue => 'Due';

  @override
  String get relationshipsLoadFailed => 'Your people didn\'t load.';

  @override
  String get relationshipSortThis => 'Sort this';

  @override
  String get relationshipsPageTitle => 'People';

  @override
  String relationshipsSearchNoMatch(String query) {
    return 'Nobody matches “$query”';
  }

  @override
  String get relationshipsSelectPersonHint =>
      'Select a person to see their page.';

  @override
  String get relationshipsSummaryDueNow => 'Due now';

  @override
  String relationshipsSummaryEnrolled(int count) {
    return '/ $count with reminders';
  }

  @override
  String relationshipsSummaryNextDue(String name, String day) {
    return 'Next due $name · $day';
  }

  @override
  String get relationshipsSummaryNextDueCaption => 'Next due';

  @override
  String get relationshipsSummaryNoneDue => 'No one due';

  @override
  String relationshipsSummaryNotEnrolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people without reminders',
      one: '1 person without reminders',
    );
    return '$_temp0';
  }

  @override
  String get relationshipStatusActive => 'Active';

  @override
  String get relationshipStatusArchived => 'Archived';

  @override
  String get relationshipStatusDormant => 'Dormant';

  @override
  String get relationshipStatusFieldLabel => 'Status';

  @override
  String relationshipStatusLineAdded(String cadence) {
    return 'Just added · $cadence';
  }

  @override
  String relationshipStatusLineAddedFirstDue(String cadence, String day) {
    return 'Just added · $cadence · first due $day';
  }

  @override
  String get relationshipStatusLineAddedNoCadence => 'Just added';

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
    return 'Nothing here yet. Speak after you talk to $name, or add a note, a task or photos.';
  }

  @override
  String get relationshipTimelineFilterAll => 'All';

  @override
  String get relationshipTimelineFilterEmpty =>
      'Nothing under this filter yet.';

  @override
  String get relationshipTimelineFilterMeetings => 'Events';

  @override
  String get relationshipTimelineFilterNotes => 'Notes';

  @override
  String get relationshipTimelineFilterPhotos => 'Photos';

  @override
  String get relationshipTimelineMeeting => 'Event';

  @override
  String get relationshipTimelineMeetingCalledOff => 'Called off';

  @override
  String get relationshipTimelineNote => 'Note';

  @override
  String relationshipTimelineRowLabel(String kind, String time, String text) {
    return '$kind, $time. $text';
  }

  @override
  String get relationshipTimelineShowAll => 'Show all';

  @override
  String get relationshipTimelineTask => 'Task';

  @override
  String relationshipTimelineTaskDoneAt(String time) {
    return 'Done $time';
  }

  @override
  String relationshipTimelineTaskOverdue(String day) {
    return 'Overdue since $day';
  }

  @override
  String get relationshipTimelineThisWeek => 'This week';

  @override
  String get relationshipTimelineTitle => 'Timeline';

  @override
  String get relationshipTimelineToday => 'Today';

  @override
  String get relationshipTimelineUpcoming => 'Upcoming';

  @override
  String get relationshipTimelineVoiceNote => 'Voice note';

  @override
  String get relationshipTimestampToday => 'Today';

  @override
  String get relationshipTimestampYesterday => 'Yesterday';

  @override
  String get relationshipTryAgain => 'Try again';

  @override
  String get relationshipTurnOnReminders => 'Turn on reminders';

  @override
  String get relationshipTurnRemindersOff => 'Turn reminders off';

  @override
  String get relationshipUpdateFromContact => 'Update from contact';

  @override
  String get reportTodoAddFailed => 'Couldn\'t add it to the checklist';

  @override
  String get reportTodoAddToChecklist => 'Add to checklist';

  @override
  String get reportTodoOnChecklist => 'On the checklist';

  @override
  String get researchPromptGenerationCardTitle => 'Research prompt';

  @override
  String get saveButton => 'Save';

  @override
  String get saveButtonLabel => 'Save';

  @override
  String get saveFailedRetry => 'That didn\'t save — please try again.';

  @override
  String get saveLabel => 'Save';

  @override
  String get saveShortcutTooltip => 'Save — Ctrl+S (⌘S on Mac)';

  @override
  String get saveSuccessful => 'Saved successfully';

  @override
  String get searchHint => 'Search...';

  @override
  String get searchRelatedByMeaningSection => 'Related by meaning';

  @override
  String get searchTasksHint => 'Search tasks…';

  @override
  String get selectButton => 'Select';

  @override
  String get selectColor => 'Select a color';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get sessionRatingCardLabel => 'Session Rating';

  @override
  String get sessionRatingChallengeJustRight => 'Just right';

  @override
  String get sessionRatingChallengeTooEasy => 'Too easy';

  @override
  String get sessionRatingChallengeTooHard => 'Too challenging';

  @override
  String get sessionRatingDifficultyLabel => 'This work felt...';

  @override
  String get sessionRatingEditButton => 'Edit Rating';

  @override
  String get sessionRatingEnergyQuestion => 'How energized did you feel?';

  @override
  String get sessionRatingFocusQuestion => 'How focused were you?';

  @override
  String get sessionRatingNoteHint => 'Quick note (optional)';

  @override
  String get sessionRatingProductivityQuestion =>
      'How productive was this session?';

  @override
  String get sessionRatingRateAction => 'Rate Session';

  @override
  String get sessionRatingSaveButton => 'Save';

  @override
  String get sessionRatingSaveError =>
      'Failed to save rating. Please try again.';

  @override
  String get sessionRatingSkipButton => 'Skip';

  @override
  String get sessionRatingTitle => 'Rate this session';

  @override
  String get sessionRatingViewAction => 'View Rating';

  @override
  String get settingsAboutAppInformation => 'App Information';

  @override
  String get settingsAboutAppTagline => 'Your Personal Journal';

  @override
  String get settingsAboutBuildType => 'Build Type';

  @override
  String get settingsAboutDailyOsPersonalizationTitle =>
      'Daily OS personalization';

  @override
  String get settingsAboutDailyOsUserNameHelper =>
      'Used for the Daily OS greeting and synced across your devices.';

  @override
  String get settingsAboutDailyOsUserNameLabel => 'Your name';

  @override
  String get settingsAboutJournalEntries => 'Journal Entries';

  @override
  String get settingsAboutPlatform => 'Platform';

  @override
  String get settingsAboutTitle => 'About Lotti';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutYourData => 'Your Data';

  @override
  String get settingsAdvancedAboutSubtitle =>
      'Learn more about the Lotti application';

  @override
  String get settingsAdvancedHealthImportSubtitle =>
      'Import health-related data from external sources';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Perform maintenance tasks to optimize application performance';

  @override
  String get settingsAdvancedManualLanguageSubtitle =>
      'Choose which language to open the Lotti Manual in';

  @override
  String get settingsAdvancedOutboxSubtitle => 'Manage sync items';

  @override
  String get settingsAdvancedSubtitle => 'Advanced settings and maintenance';

  @override
  String get settingsAdvancedTitle => 'Advanced Settings';

  @override
  String get settingsAgentsInstancesSubtitle => 'Running agents';

  @override
  String get settingsAgentsPendingWakesSubtitle => 'Scheduled wake timers';

  @override
  String get settingsAgentsSoulsSubtitle => 'Long-lived agent personalities';

  @override
  String get settingsAgentsTemplatesSubtitle => 'Shared agent blueprints';

  @override
  String get settingsAiModelsSubtitle =>
      'Per-provider model rows and capabilities';

  @override
  String get settingsAiModelsTitle => 'Models';

  @override
  String get settingsAiProfilesSubtitle => 'Providers and models';

  @override
  String get settingsAiProfilesTitle => 'Inference Profiles';

  @override
  String get settingsAiProvidersSubtitle => 'Connected AI providers and keys';

  @override
  String get settingsAiProvidersTitle => 'Providers';

  @override
  String get settingsAiSkillsSubtitle => 'How the agent writes documents';

  @override
  String get settingsAiSubtitle =>
      'Configure AI providers, models, and prompts';

  @override
  String get settingsAiTitle => 'AI Settings';

  @override
  String get settingsAiUsageSubtitle => 'Cost, energy, and CO₂e of AI calls';

  @override
  String get settingsAiUsageTitle => 'Usage & Impact';

  @override
  String get settingsBeamPageEditModelTitle => 'Edit model';

  @override
  String get settingsBeamPageEditProfileTitle => 'Edit profile';

  @override
  String get settingsCategoriesCreateTitle => 'Create category';

  @override
  String get settingsCategoriesDetailsLabel => 'Edit category';

  @override
  String get settingsCategoriesEmptyState => 'No categories yet';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Create a category to organize your entries';

  @override
  String get settingsCategoriesErrorLoading => 'Error loading categories';

  @override
  String get settingsCategoriesNameLabel => 'Category name';

  @override
  String settingsCategoriesNoMatchQuery(String query) {
    return 'No categories match \"$query\"';
  }

  @override
  String get settingsCategoriesSearchHint => 'Search categories…';

  @override
  String get settingsCategoriesSubtitle => 'Categories with AI settings';

  @override
  String settingsCategoriesTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '$count task',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTitle => 'Categories';

  @override
  String get settingsCelebrationsChecklistDescription =>
      'A pop and sparks when you check an item off';

  @override
  String get settingsCelebrationsChecklistTitle => 'Checklist items';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Customize';

  @override
  String get settingsCelebrationsCustomizeTooltip => 'Customize this style';

  @override
  String get settingsCelebrationsEnabledDescription =>
      'Master switch for completion flourishes. Off hides every animation; haptics keep their own switch.';

  @override
  String get settingsCelebrationsEnabledTitle => 'Celebration animations';

  @override
  String get settingsCelebrationsGroupLook => 'Look';

  @override
  String get settingsCelebrationsGroupMotion => 'Motion';

  @override
  String get settingsCelebrationsGroupShape => 'Shape';

  @override
  String get settingsCelebrationsHabitsDescription =>
      'Glow and sparks when you complete a habit';

  @override
  String get settingsCelebrationsHabitsTitle => 'Habits';

  @override
  String get settingsCelebrationsHapticsDescription =>
      'A short buzz when you finish something — independent of the animation.';

  @override
  String get settingsCelebrationsHapticsTitle => 'Completion haptics';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Center gap';

  @override
  String get settingsCelebrationsKnobCount => 'Particles';

  @override
  String get settingsCelebrationsKnobDescClearCenter =>
      'Empty space at the center';

  @override
  String get settingsCelebrationsKnobDescCount => 'How many particles fly out';

  @override
  String get settingsCelebrationsKnobDescFallout => 'How far sparks drift down';

  @override
  String get settingsCelebrationsKnobDescFanSpread => 'Width of the fan';

  @override
  String get settingsCelebrationsKnobDescGlow => 'Strength of the glow';

  @override
  String get settingsCelebrationsKnobDescGravity =>
      'How quickly particles fall';

  @override
  String get settingsCelebrationsKnobDescHalo => 'Strength of the halo';

  @override
  String get settingsCelebrationsKnobDescInnerRing => 'Size of the inner ring';

  @override
  String get settingsCelebrationsKnobDescLaunch => 'Delay before the burst';

  @override
  String get settingsCelebrationsKnobDescPop => 'When they pop';

  @override
  String get settingsCelebrationsKnobDescReach => 'How far particles travel';

  @override
  String get settingsCelebrationsKnobDescRise => 'How high particles rise';

  @override
  String get settingsCelebrationsKnobDescSize => 'How big each particle is';

  @override
  String get settingsCelebrationsKnobDescSpeedSpread =>
      'Variation in particle speed';

  @override
  String get settingsCelebrationsKnobDescSpin => 'How fast pieces spin';

  @override
  String get settingsCelebrationsKnobDescSpread => 'Width of the spray';

  @override
  String get settingsCelebrationsKnobDescSway => 'How much pieces sway';

  @override
  String get settingsCelebrationsKnobDescSwell => 'How much they grow';

  @override
  String get settingsCelebrationsKnobDescTrail => 'Length of each trail';

  @override
  String get settingsCelebrationsKnobDescTwinkle =>
      'How much particles flicker';

  @override
  String get settingsCelebrationsKnobDescUpward => 'How strongly they rise';

  @override
  String get settingsCelebrationsKnobDescWobble => 'How much pieces wobble';

  @override
  String get settingsCelebrationsKnobFallout => 'Fallout';

  @override
  String get settingsCelebrationsKnobFanSpread => 'Fan spread';

  @override
  String get settingsCelebrationsKnobGlow => 'Glow';

  @override
  String get settingsCelebrationsKnobGravity => 'Gravity';

  @override
  String get settingsCelebrationsKnobHalo => 'Halo';

  @override
  String get settingsCelebrationsKnobInnerRing => 'Inner ring';

  @override
  String get settingsCelebrationsKnobLaunch => 'Launch time';

  @override
  String get settingsCelebrationsKnobPop => 'Pop point';

  @override
  String get settingsCelebrationsKnobReach => 'Reach';

  @override
  String get settingsCelebrationsKnobRise => 'Rise height';

  @override
  String get settingsCelebrationsKnobSize => 'Size';

  @override
  String get settingsCelebrationsKnobSpeedSpread => 'Speed variation';

  @override
  String get settingsCelebrationsKnobSpin => 'Spin';

  @override
  String get settingsCelebrationsKnobSpread => 'Spread arc';

  @override
  String get settingsCelebrationsKnobSway => 'Sway';

  @override
  String get settingsCelebrationsKnobSwell => 'Swell';

  @override
  String get settingsCelebrationsKnobTrail => 'Trail length';

  @override
  String get settingsCelebrationsKnobTwinkle => 'Twinkle';

  @override
  String get settingsCelebrationsKnobUpward => 'Rise';

  @override
  String get settingsCelebrationsKnobWobble => 'Wobble';

  @override
  String get settingsCelebrationsPlaygroundHint =>
      'Tap the highlighted row to preview';

  @override
  String get settingsCelebrationsPlaygroundLiveNote =>
      'Changes save and apply everywhere instantly';

  @override
  String get settingsCelebrationsPreviewChecklistItem => 'Check me';

  @override
  String get settingsCelebrationsPreviewDescription =>
      'Tap a control to play your selected style.';

  @override
  String get settingsCelebrationsPreviewDone => 'Done';

  @override
  String get settingsCelebrationsPreviewHabit => 'Habit';

  @override
  String get settingsCelebrationsPreviewSample1 => 'Morning walk';

  @override
  String get settingsCelebrationsPreviewSample2 => 'Finish the report';

  @override
  String get settingsCelebrationsPreviewSample3 => 'Water the plants';

  @override
  String get settingsCelebrationsPreviewTitle => 'Try it';

  @override
  String get settingsCelebrationsReplay => 'Replay';

  @override
  String get settingsCelebrationsResetToast => 'Style reset to default';

  @override
  String get settingsCelebrationsResetToDefault => 'Reset to default';

  @override
  String get settingsCelebrationsResetUndo => 'Undo';

  @override
  String get settingsCelebrationsSectionDescription =>
      'Play a flourish when you finish something. Switching one off keeps the completion and its haptic — it just skips the animation.';

  @override
  String get settingsCelebrationsSectionTitle => 'Completion celebrations';

  @override
  String get settingsCelebrationsStyleDescription =>
      'Tap a card to preview a celebration style and make it yours.';

  @override
  String get settingsCelebrationsStyleTitle => 'Style';

  @override
  String get settingsCelebrationsSubtitle => 'Completion celebrations';

  @override
  String get settingsCelebrationsTasksDescription =>
      'Glow and sparks when you move a task to Done';

  @override
  String get settingsCelebrationsTasksTitle => 'Tasks';

  @override
  String get settingsCelebrationsTitle => 'Animations';

  @override
  String get settingsCelebrationsVariantBubbles => 'Bubbles';

  @override
  String get settingsCelebrationsVariantCombine => 'Combine two';

  @override
  String get settingsCelebrationsVariantCombineDescription =>
      'Two random styles, layered, each time';

  @override
  String get settingsCelebrationsVariantConfetti => 'Confetti';

  @override
  String get settingsCelebrationsVariantEmbers => 'Embers';

  @override
  String get settingsCelebrationsVariantFireworks => 'Fireworks';

  @override
  String get settingsCelebrationsVariantRandom => 'Random';

  @override
  String get settingsCelebrationsVariantRandomDescription =>
      'A fresh style on every completion';

  @override
  String get settingsCelebrationsVariantSparks => 'Sparks';

  @override
  String get settingsCompanionSubtitle => 'Look, voice and personality';

  @override
  String get settingsCompanionTitle => 'Companion';

  @override
  String get settingsConflictsTitle => 'Sync Conflicts';

  @override
  String get settingsDashboardDetailsLabel => 'Edit dashboard';

  @override
  String get settingsDashboardSaveLabel => 'Save';

  @override
  String get settingsDashboardsCreateTitle => 'Create dashboard';

  @override
  String get settingsDashboardsEmptyState => 'No dashboards yet';

  @override
  String get settingsDashboardsEmptyStateHint =>
      'Tap the + button to create your first dashboard.';

  @override
  String get settingsDashboardsErrorLoading => 'Error loading dashboards';

  @override
  String settingsDashboardsNoMatchQuery(String query) {
    return 'No dashboards match \"$query\"';
  }

  @override
  String get settingsDashboardsSearchHint => 'Search dashboards…';

  @override
  String get settingsDashboardsSubtitle => 'Customize your dashboard views';

  @override
  String get settingsDashboardsTitle => 'Dashboards';

  @override
  String settingsDefinitionCreatedAt(String timestamp) {
    return 'Created $timestamp';
  }

  @override
  String get settingsDefinitionsSubtitle =>
      'Habits, categories, labels, dashboards, and measurables';

  @override
  String get settingsDefinitionsTitle => 'Definitions';

  @override
  String settingsDefinitionUpdatedAt(String timestamp) {
    return 'Last modified $timestamp';
  }

  @override
  String get settingsFlagsEmptySearch => 'No flags match your search';

  @override
  String get settingsFlagsEmptySearchSectionsHint =>
      'Looking for Habits, Projects or Daily OS? They live under Settings → Sections.';

  @override
  String get settingsFlagsGroupAdvanced => 'ADVANCED & EXPERIMENTAL';

  @override
  String get settingsFlagsGroupPreferences => 'PREFERENCES';

  @override
  String get settingsFlagsSearchHint => 'Search flags';

  @override
  String get settingsFlagsSubtitle => 'Configure feature flags and options';

  @override
  String get settingsFlagsTitle => 'Config Flags';

  @override
  String get settingsGitHubSubtitle =>
      'Your token for linking pull requests to tasks';

  @override
  String get settingsGitHubTitle => 'GitHub';

  @override
  String get settingsHabitsCreateTitle => 'Create habit';

  @override
  String get settingsHabitsDeleteTooltip => 'Delete Habit';

  @override
  String get settingsHabitsDescriptionLabel => 'Description (optional)';

  @override
  String get settingsHabitsEmptyState => 'No habits yet';

  @override
  String get settingsHabitsEmptyStateHint =>
      'Tap the + button to create your first habit.';

  @override
  String get settingsHabitsErrorLoading => 'Error loading habits';

  @override
  String get settingsHabitsNameLabel => 'Habit name';

  @override
  String settingsHabitsNoMatchQuery(String query) {
    return 'No habits match \"$query\"';
  }

  @override
  String get settingsHabitsPrivateLabel => 'Private: ';

  @override
  String get settingsHabitsSaveLabel => 'Save';

  @override
  String get settingsHabitsSearchHint => 'Search habits…';

  @override
  String get settingsHabitsSubtitle => 'Manage your habits and routines';

  @override
  String get settingsHabitsTitle => 'Habits';

  @override
  String get settingsHealthImportAccessHint =>
      'Some data could not be read. If you turned Lotti’s access off in your device’s health privacy settings, Lotti cannot ask for it again — turn it back on there.';

  @override
  String get settingsHealthImportActivity => 'Activity';

  @override
  String get settingsHealthImportActivityDescription =>
      'Steps, flights climbed and walking distance';

  @override
  String get settingsHealthImportAll => 'Import all';

  @override
  String get settingsHealthImportBloodPressure => 'Blood Pressure';

  @override
  String get settingsHealthImportBloodPressureDescription =>
      'Systolic and diastolic readings';

  @override
  String get settingsHealthImportBodyMeasurement => 'Body Measurements';

  @override
  String get settingsHealthImportBodyMeasurementDescription =>
      'Weight, body fat, BMI and height';

  @override
  String get settingsHealthImportDataSectionTitle => 'Data to import';

  @override
  String get settingsHealthImportFromDate => 'Start';

  @override
  String get settingsHealthImportHeartRate => 'Heart Rate';

  @override
  String get settingsHealthImportHeartRateDescription =>
      'Resting rate, walking rate and variability';

  @override
  String get settingsHealthImportOpenSettings => 'Open settings';

  @override
  String settingsHealthImportQuickRange(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last $days days',
      one: 'Last day',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportRangeSectionTitle => 'Date range';

  @override
  String get settingsHealthImportSleep => 'Sleep';

  @override
  String get settingsHealthImportSleepDescription =>
      'Time in bed and sleep stages';

  @override
  String get settingsHealthImportStatusFailed =>
      'Import failed — check the logs';

  @override
  String settingsHealthImportStatusImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count samples imported',
      one: '1 sample imported',
      zero: 'No new samples',
    );
    return '$_temp0';
  }

  @override
  String get settingsHealthImportStatusNoDataOrAccess =>
      'No data — check Lotti’s access in your health app';

  @override
  String get settingsHealthImportStatusPermissionDenied =>
      'Access denied — allow Lotti in your health app';

  @override
  String get settingsHealthImportStatusRunning => 'Importing…';

  @override
  String get settingsHealthImportStatusUnsupportedType =>
      'This data type is no longer supported';

  @override
  String get settingsHealthImportSubtitle =>
      'Import from Apple Health or Health Connect';

  @override
  String get settingsHealthImportTitle => 'Health Import';

  @override
  String get settingsHealthImportToDate => 'End';

  @override
  String get settingsHealthImportUnavailable =>
      'Health data is only available on iOS and Android';

  @override
  String get settingsHealthImportWorkout => 'Workouts';

  @override
  String get settingsHealthImportWorkoutDescription =>
      'Workouts with distance and energy burned';

  @override
  String get settingsKeyboardShortcutsSubtitle =>
      'Learn the keyboard combinations for faster desktop navigation and editing';

  @override
  String get settingsKeyboardShortcutsTitle => 'Keyboard shortcuts';

  @override
  String get settingsLabelsCategoriesAdd => 'Add category';

  @override
  String get settingsLabelsCategoriesHeading => 'Applicable categories';

  @override
  String get settingsLabelsCategoriesNone => 'Applies to all categories';

  @override
  String get settingsLabelsCategoriesRemoveTooltip => 'Remove';

  @override
  String get settingsLabelsColorHeading => 'Color';

  @override
  String get settingsLabelsColorSubheading => 'Quick presets';

  @override
  String get settingsLabelsCreateTitle => 'Create label';

  @override
  String get settingsLabelsDeleteConfirmAction => 'Delete';

  @override
  String settingsLabelsDeleteConfirmMessage(Object labelName) {
    return 'Are you sure you want to delete \"$labelName\"? Tasks with this label will lose the assignment.';
  }

  @override
  String get settingsLabelsDeleteConfirmTitle => 'Delete label';

  @override
  String settingsLabelsDeleteSuccess(Object labelName) {
    return 'Label \"$labelName\" deleted';
  }

  @override
  String get settingsLabelsDescriptionHint =>
      'Explain when to apply this label';

  @override
  String get settingsLabelsDescriptionLabel => 'Description (optional)';

  @override
  String get settingsLabelsEditTitle => 'Edit label';

  @override
  String get settingsLabelsEmptyState => 'No labels yet';

  @override
  String get settingsLabelsEmptyStateHint =>
      'Tap the + button to create your first label.';

  @override
  String get settingsLabelsErrorLoading => 'Failed to load labels';

  @override
  String get settingsLabelsNameHint => 'Bug, Release blocker, Sync…';

  @override
  String get settingsLabelsNameLabel => 'Label name';

  @override
  String settingsLabelsNoMatchCreate(String query) {
    return 'Create \"$query\" label';
  }

  @override
  String settingsLabelsNoMatchQuery(String query) {
    return 'No labels match \"$query\"';
  }

  @override
  String get settingsLabelsPrivateDescription =>
      'Only visible when private entries are shown';

  @override
  String get settingsLabelsPrivateTitle => 'Private';

  @override
  String get settingsLabelsSearchHint => 'Search labels…';

  @override
  String get settingsLabelsSubtitle => 'Organize tasks with colored labels';

  @override
  String get settingsLabelsTitle => 'Labels';

  @override
  String settingsLabelsUsageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get settingsLoggingDomainsSubtitle =>
      'Control which domains write to the log';

  @override
  String get settingsLoggingDomainsTitle => 'Logging Domains';

  @override
  String get settingsLoggingGlobalToggle => 'Enable Logging';

  @override
  String get settingsLoggingGlobalToggleSubtitle =>
      'Master switch for all logging';

  @override
  String get settingsLoggingSlowQueries => 'Slow Database Queries';

  @override
  String get settingsLoggingSlowQueriesSubtitle =>
      'Writes slow queries to slow_queries-YYYY-MM-DD.log';

  @override
  String get settingsMaintenanceOnboardingAnimationGallerySubtitle =>
      'Compare welcome animations + connect page live (debug)';

  @override
  String get settingsMaintenanceOnboardingAnimationGalleryTitle =>
      'Onboarding animation gallery';

  @override
  String get settingsMaintenanceOnboardingWelcomeSubtitle =>
      'Preview the FTUE welcome + provider tiles (debug)';

  @override
  String get settingsMaintenanceOnboardingWelcomeTitle =>
      'Show onboarding welcome';

  @override
  String get settingsMaintenanceTitle => 'Maintenance';

  @override
  String get settingsManualLanguageCzechTitle => 'Czech';

  @override
  String get settingsManualLanguageDanishTitle => 'Danish';

  @override
  String get settingsManualLanguageDutchTitle => 'Dutch';

  @override
  String get settingsManualLanguageEnglishTitle => 'English';

  @override
  String get settingsManualLanguageFollowSystemSubtitle =>
      'Use your device language in Lotti and the Manual when it is supported; otherwise use English.';

  @override
  String get settingsManualLanguageFollowSystemTitle => 'Follow system';

  @override
  String get settingsManualLanguageFrenchTitle => 'French';

  @override
  String get settingsManualLanguageGermanTitle => 'German';

  @override
  String get settingsManualLanguageItalianTitle => 'Italian';

  @override
  String get settingsManualLanguagePortugueseTitle => 'Portuguese';

  @override
  String get settingsManualLanguageRomanianTitle => 'Romanian';

  @override
  String get settingsManualLanguageSpanishTitle => 'Spanish';

  @override
  String get settingsManualLanguageSwedishTitle => 'Swedish';

  @override
  String get settingsManualLanguageTitle => 'Language';

  @override
  String get settingsMatrixAcceptVerificationLabel =>
      'Other device shows emojis, continue';

  @override
  String get settingsMatrixCancel => 'Cancel';

  @override
  String get settingsMatrixContinueVerificationLabel =>
      'Accept on other device to continue';

  @override
  String get settingsMatrixDiagnosticCopied =>
      'Diagnostic info copied to clipboard';

  @override
  String get settingsMatrixDiagnosticCopyButton => 'Copy to Clipboard';

  @override
  String get settingsMatrixDiagnosticDialogTitle => 'Sync Diagnostic Info';

  @override
  String get settingsMatrixDiagnosticShowButton => 'Technical details';

  @override
  String get settingsMatrixLastUpdated => 'Last updated:';

  @override
  String get settingsMatrixMaintenanceSubtitle =>
      'Matrix maintenance and recovery';

  @override
  String get settingsMatrixMaintenanceTitle => 'Maintenance';

  @override
  String get settingsMatrixMetrics => 'Sync Metrics';

  @override
  String get settingsMatrixNextPage => 'Next Page';

  @override
  String get settingsMatrixPreviousPage => 'Previous Page';

  @override
  String get settingsMatrixSentMessagesLabel => 'Sent messages:';

  @override
  String settingsMatrixSentMessageType(String eventType) {
    return 'Sent ($eventType)';
  }

  @override
  String get settingsMatrixStartVerificationLabel => 'Start Verification';

  @override
  String get settingsMatrixStatsTitle => 'Matrix Stats';

  @override
  String get settingsMatrixTitle => 'Sync Settings';

  @override
  String get settingsMatrixVerificationCancelledLabel =>
      'Cancelled on other device...';

  @override
  String get settingsMatrixVerificationSuccessConfirm => 'Got it';

  @override
  String get settingsMatrixVerifyLabel => 'Verify';

  @override
  String get settingsMeasurableAggregationHelper =>
      'How a day\'s entries combine on charts';

  @override
  String get settingsMeasurableAggregationLabel => 'Default aggregation type';

  @override
  String get settingsMeasurableChoiceAdd => 'Add choice';

  @override
  String settingsMeasurableChoiceArchive(String title) {
    return 'Archive $title';
  }

  @override
  String get settingsMeasurableChoiceNameHint => 'Choice name';

  @override
  String get settingsMeasurableChoiceNameRequired => 'Give this choice a name';

  @override
  String settingsMeasurableChoiceReorder(String title) {
    return 'Reorder $title';
  }

  @override
  String settingsMeasurableChoiceRestore(String title) {
    return 'Restore $title';
  }

  @override
  String get settingsMeasurableChoicesArchivedDescription =>
      'Hidden when recording; entries that used them still show their name.';

  @override
  String get settingsMeasurableChoicesArchivedTitle => 'Archived choices';

  @override
  String get settingsMeasurableChoicesDescription =>
      'Recording picks one of these. Rename or reorder them any time — entries you already recorded keep their choice.';

  @override
  String get settingsMeasurableChoicesRequired => 'Add at least one choice';

  @override
  String get settingsMeasurableChoicesTitle => 'Choices';

  @override
  String get settingsMeasurableDeleteTooltip => 'Delete measurable type';

  @override
  String get settingsMeasurableDescriptionLabel => 'Description (optional)';

  @override
  String get settingsMeasurableDetailsLabel => 'Edit measurable';

  @override
  String get settingsMeasurableNameLabel => 'Measurable name';

  @override
  String get settingsMeasurablePrivateLabel => 'Private: ';

  @override
  String get settingsMeasurableSaveLabel => 'Save';

  @override
  String get settingsMeasurablesCreateTitle => 'Create measurable';

  @override
  String get settingsMeasurablesEmptyState => 'No measurables yet';

  @override
  String get settingsMeasurablesEmptyStateHint =>
      'Measurables are values you track over time — weight, water, steps, or a choice like how rested you feel.';

  @override
  String get settingsMeasurablesErrorLoading => 'Error loading measurables';

  @override
  String settingsMeasurablesNoMatchQuery(String query) {
    return 'No measurables match \"$query\"';
  }

  @override
  String get settingsMeasurablesSearchHint => 'Search measurables…';

  @override
  String get settingsMeasurablesSubtitle => 'Configure measurable data types';

  @override
  String get settingsMeasurablesTitle => 'Measurables';

  @override
  String get settingsMeasurableUnitLabel => 'Unit abbreviation (optional)';

  @override
  String get settingsMeasurableValueKindChoice => 'Choice';

  @override
  String get settingsMeasurableValueKindHelper =>
      'A number with a unit, or one of the choices you define';

  @override
  String get settingsMeasurableValueKindLabel => 'Recorded as';

  @override
  String get settingsMeasurableValueKindNumber => 'Number';

  @override
  String get settingsNotificationsAgentCopyDescription =>
      'A goal or check-in alert uses the words of the agent\'s banner instead of a fixed line. It can mention details, and it shows on the lock screen.';

  @override
  String get settingsNotificationsAgentCopyTitle =>
      'Alerts in the agent\'s words';

  @override
  String get settingsNotificationsAllowTitle => 'Allow notifications';

  @override
  String get settingsNotificationsBadgeDescription =>
      'Show how many tasks are in progress on the app icon.';

  @override
  String get settingsNotificationsBadgeTitle => 'Task count on the app icon';

  @override
  String get settingsNotificationsCheckInRemindersDescription =>
      'When it is time to get in touch with someone.';

  @override
  String get settingsNotificationsCheckInRemindersTitle => 'Check-in reminders';

  @override
  String get settingsNotificationsExplanation =>
      'Alerts arrive through your device\'s notifications. Choose which are worth a notification. Everything except habit reminders also lands in the bell inside Lotti.';

  @override
  String get settingsNotificationsGoalAlertsDescription =>
      'When a goal slips off track.';

  @override
  String get settingsNotificationsGoalAlertsTitle => 'Goal alerts';

  @override
  String get settingsNotificationsHabitAutoCompletionsDescription =>
      'When Lotti checks a habit off for you from your data.';

  @override
  String get settingsNotificationsHabitAutoCompletionsTitle =>
      'Habits checked off automatically';

  @override
  String get settingsNotificationsHabitRemindersDescription =>
      'At the time you set on a habit.';

  @override
  String get settingsNotificationsHabitRemindersTitle => 'Habit reminders';

  @override
  String get settingsNotificationsKindsHeading => 'Alert me about';

  @override
  String get settingsNotificationsKindsNote =>
      'Switching a kind off only stops its alerts. Its entries still appear in the bell, except habit reminders, which have no entry there.';

  @override
  String get settingsNotificationsSubtitle =>
      'Which alerts reach you as notifications';

  @override
  String get settingsNotificationsSyncConflictsDescription =>
      'When an entry was edited on two devices and needs your review.';

  @override
  String get settingsNotificationsSyncConflictsTitle => 'Sync conflicts';

  @override
  String get settingsNotificationsTaskSuggestionsDescription =>
      'When an agent has suggestions on a task, or a task is overdue.';

  @override
  String get settingsNotificationsTaskSuggestionsTitle => 'Task suggestions';

  @override
  String get settingsNotificationsTitle => 'Notifications';

  @override
  String get settingsNotificationsWordingHeading => 'Wording';

  @override
  String get settingsOnboardingActionSubtitle =>
      'Reopen the welcome flow — connect your AI brain and create a task';

  @override
  String get settingsOnboardingMetricsSubtitle =>
      'FTUE funnel — install, activation, retention (debug)';

  @override
  String get settingsOnboardingMetricsTitle => 'Onboarding Metrics';

  @override
  String get settingsOnboardingReplayTitle => 'Replay onboarding';

  @override
  String get settingsOnboardingStartTitle => 'Start onboarding';

  @override
  String get settingsOnboardingStatusActivated =>
      'You\'ve created your first AI task';

  @override
  String get settingsOnboardingStatusLoading => 'Loading…';

  @override
  String get settingsOnboardingStatusNotActivated => 'Not started yet';

  @override
  String get settingsOnboardingStatusTitle => 'Status';

  @override
  String get settingsOnboardingSubtitle => 'Replay the welcome flow anytime';

  @override
  String get settingsOnboardingTestResetConfirm => 'Reset';

  @override
  String get settingsOnboardingTestResetConfirmQuestion =>
      'Clear onboarding prompt history and metrics? Existing Daily OS plans remain, so use a clean profile to test the complete first-run Daily OS walkthrough.';

  @override
  String get settingsOnboardingTestResetSubtitle =>
      'Clear prompt history and metrics; existing Daily OS plans remain (debug)';

  @override
  String get settingsOnboardingTestResetTitle => 'Reset onboarding test state';

  @override
  String get settingsOnboardingTitle => 'Onboarding';

  @override
  String get settingsOptionsTitle => 'Options';

  @override
  String get settingsPreferencesSubtitle =>
      'Theming, animations, notifications, speech, and shortcuts';

  @override
  String get settingsPreferencesTitle => 'Preferences';

  @override
  String get settingsResetGeminiConfirm => 'Reset';

  @override
  String get settingsResetGeminiConfirmQuestion =>
      'This will show the Gemini setup dialog again. Continue?';

  @override
  String get settingsResetGeminiSubtitle =>
      'Show the Gemini AI setup dialog again';

  @override
  String get settingsResetGeminiTitle => 'Reset Gemini Setup Dialog';

  @override
  String get settingsResetHintsConfirm => 'Confirm';

  @override
  String get settingsResetHintsConfirmQuestion =>
      'Reset in‑app hints shown across the app?';

  @override
  String settingsResetHintsResult(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reset $count hints',
      one: 'Reset one hint',
      zero: 'Reset zero hints',
    );
    return '$_temp0';
  }

  @override
  String get settingsResetHintsSubtitle =>
      'Clear one‑time tips and onboarding hints';

  @override
  String get settingsResetHintsTitle => 'Reset In‑App Hints';

  @override
  String get settingsSaveFailedToast => 'Couldn\'t save your changes';

  @override
  String get settingsSectionsIntro =>
      'Each section you turn on gets its own place in the navigation. Turning one off just hides it — nothing you have recorded is deleted.';

  @override
  String get settingsSectionsSubtitle => 'Choose which parts of Lotti you use';

  @override
  String get settingsSectionsTitle => 'Sections';

  @override
  String get settingsSpeechDictionaryAllCategories => 'All categories';

  @override
  String get settingsSpeechDictionaryCategoriesChoose => 'Choose categories';

  @override
  String get settingsSpeechDictionaryCategoriesDescription =>
      'Use this term only for recordings in these categories, so niche words don\'t creep into unrelated transcripts. With none chosen, it applies everywhere.';

  @override
  String get settingsSpeechDictionaryCategoriesHeading => 'Categories';

  @override
  String get settingsSpeechDictionaryCreateTitle => 'Add term';

  @override
  String settingsSpeechDictionaryDeleteConfirmMessage(String term) {
    return '\"$term\" will no longer be used to correct transcripts.';
  }

  @override
  String get settingsSpeechDictionaryDeleteConfirmTitle => 'Delete term';

  @override
  String settingsSpeechDictionaryDeleteSuccess(String term) {
    return 'Term \"$term\" deleted';
  }

  @override
  String get settingsSpeechDictionaryEditTitle => 'Edit term';

  @override
  String get settingsSpeechDictionaryEmptyState => 'No terms yet';

  @override
  String get settingsSpeechDictionaryEmptyStateHint =>
      'Add names, places and jargon that speech recognition gets wrong.';

  @override
  String get settingsSpeechDictionaryErrorEmpty => 'Enter a term';

  @override
  String get settingsSpeechDictionaryErrorLoading =>
      'Failed to load the dictionary';

  @override
  String get settingsSpeechDictionaryMisheardDescription =>
      'Spellings this term often comes out as, separated by semicolons. They help the correction step spot it, which still decides from context.';

  @override
  String get settingsSpeechDictionaryMisheardHeading => 'Misheard as';

  @override
  String get settingsSpeechDictionaryMisheardHint =>
      'Cuban Eddies; Cooper Netties';

  @override
  String settingsSpeechDictionaryNoMatchCreate(String query) {
    return 'Add \"$query\"';
  }

  @override
  String settingsSpeechDictionaryNoMatchQuery(String query) {
    return 'No terms match \"$query\"';
  }

  @override
  String get settingsSpeechDictionarySearchHint => 'Search terms…';

  @override
  String get settingsSpeechDictionarySubtitle =>
      'Names, places and jargon for transcription';

  @override
  String get settingsSpeechDictionaryTermHint => 'Kubernetes';

  @override
  String get settingsSpeechDictionaryTermLabel => 'Term';

  @override
  String get settingsSpeechDictionaryTitle => 'Speech dictionary';

  @override
  String get settingsSpeechSubtitle => 'Voice and reading aloud';

  @override
  String get settingsSpeechTitle => 'Speech';

  @override
  String get settingsSyncConflictsSubtitle => 'Resolve sync conflicts';

  @override
  String get settingsSyncNodeProfileCapabilitiesEmpty =>
      'None detected — auto-trigger of synced audio inference will not target this device.';

  @override
  String get settingsSyncNodeProfileCapabilitiesLabel =>
      'Detected AI capabilities';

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
      'Visible to your other devices when picking which one to pin a profile to.';

  @override
  String get settingsSyncNodeProfileDisplayNameLabel => 'Device display name';

  @override
  String get settingsSyncNodeProfileKnownNodesEmpty =>
      'No other devices have published a profile yet.';

  @override
  String get settingsSyncNodeProfileKnownNodesTitle => 'Known sync devices';

  @override
  String get settingsSyncNodeProfileSaveButton => 'Save';

  @override
  String get settingsSyncNodeProfileSubtitle => 'Device name and capabilities';

  @override
  String get settingsSyncNodeProfileTitle => 'This device';

  @override
  String get settingsSyncOutboxTitle => 'Sync Outbox';

  @override
  String get settingsSyncStatsSubtitle => 'Inspect sync pipeline metrics';

  @override
  String get settingsSyncSubtitle => 'Configure sync and view stats';

  @override
  String get settingsSystemHealthSubtitle =>
      'Analyze recent logs and copy a shareable report';

  @override
  String get settingsSystemHealthTitle => 'System health';

  @override
  String get settingsThemingAutomatic => 'Automatic';

  @override
  String get settingsThemingDark => 'Dark Appearance';

  @override
  String get settingsThemingLight => 'Light Appearance';

  @override
  String get settingsThemingSubtitle => 'Customize app appearance and themes';

  @override
  String get settingsThemingTitle => 'Theming';

  @override
  String get settingsTreeCategoryEmptyBody => 'Pick a sub-setting on the left.';

  @override
  String get settingsTreeEmptyStateBody =>
      'Pick a section on the left to begin.';

  @override
  String get settingsTreeResizeHandleLabel => 'Resize settings tree';

  @override
  String get settingsTreeRootCrumb => 'Settings';

  @override
  String get settingsWhatsNewSubtitle => 'See the latest updates and features';

  @override
  String get settingsWhatsNewTitle => 'What\'s New';

  @override
  String get settingsYearInSpaceSubtitle => 'Fly through your last year in 3D';

  @override
  String get sherpaAllFamilies => 'All families';

  @override
  String sherpaCatalogMatches(int count, int total) {
    return '$count of $total models';
  }

  @override
  String sherpaDeleteModel(String model) {
    return 'Remove $model from this device';
  }

  @override
  String get sherpaDownloadAction => 'Download';

  @override
  String sherpaDownloadModel(String model) {
    return 'Download $model';
  }

  @override
  String get sherpaInstalledModelsTitle => 'Installed models';

  @override
  String get sherpaInstallingModel => 'Installing model';

  @override
  String get sherpaLanguageCantonese => 'Cantonese';

  @override
  String get sherpaModelCatalogTitle => 'Model catalog';

  @override
  String get sherpaModelConfigurationError =>
      'Model downloaded, but its configuration could not be saved.';

  @override
  String get sherpaModelError => 'Model operation failed. Try again.';

  @override
  String get sherpaModelFamily => 'Model family';

  @override
  String get sherpaModelInstalled => 'Downloaded';

  @override
  String get sherpaModelNotInstalled => 'Download a model on this device';

  @override
  String sherpaModelSizeGB(String size) {
    return '$size GB · Multilingual';
  }

  @override
  String sherpaModelSizeMB(String size) {
    return '$size MB · Multilingual';
  }

  @override
  String get sherpaProviderDescription =>
      'Transcribe on this device without a server. Download a model, then select it in your inference profile.';

  @override
  String get sidebarActiveSectionTitle => 'Activity';

  @override
  String get sidebarActivityCollapseTooltip => 'Collapse activity';

  @override
  String get sidebarActivityExpandTooltip => 'Expand activity';

  @override
  String get sidebarAudioRecordingStatusLabel => 'Recording';

  @override
  String get sidebarRunningTimerLabel => 'Running timer';

  @override
  String get sidebarRunningTimerStopTooltip => 'Stop timer';

  @override
  String get sidebarTimerStatusLabel => 'Timer';

  @override
  String get sidebarToggleCollapseLabel => 'Collapse sidebar';

  @override
  String get sidebarToggleExpandLabel => 'Expand sidebar';

  @override
  String sidebarWakesActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active',
      one: '1 active',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesCancelTooltip => 'Cancel agent';

  @override
  String get sidebarWakesHeader => 'Agents';

  @override
  String get sidebarWakesNow => 'now';

  @override
  String get sidebarWakesOpenList => 'Open list';

  @override
  String get sidebarWakesOpenTask => 'Open task';

  @override
  String sidebarWakesQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count queued',
      one: '1 queued',
    );
    return '$_temp0';
  }

  @override
  String get sidebarWakesQueuedLabel => 'Queued';

  @override
  String get sidebarWakesWorkingLabel => 'Working';

  @override
  String get skillsSectionTitle => 'Skills';

  @override
  String get socialImportAddFile => 'Add another file';

  @override
  String get socialImportAnother => 'Import another export';

  @override
  String get socialImportBrokenBody =>
      'This device could not save a file. Check that there is enough free space, then go on. Nothing is imported twice.';

  @override
  String get socialImportBrokenTitle => 'The import stopped';

  @override
  String get socialImportCanLeave =>
      'You can leave this page. The import goes on.';

  @override
  String get socialImportCategory => 'Category (optional)';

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

    return 'Posts per year, $from to $to. Most in $year: $countString.';
  }

  @override
  String get socialImportChooseFiles => 'Choose ZIP files';

  @override
  String get socialImportChooseOther => 'Choose another file';

  @override
  String get socialImportCityCredit => 'City names: GeoNames, CC BY 4.0';

  @override
  String get socialImportDamagedBody =>
      'The download may be incomplete. Download the export again, then choose the new file.';

  @override
  String get socialImportDamagedTitle => 'This file can’t be read';

  @override
  String socialImportDeletedCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString posts you deleted stay deleted.',
      one: '1 post you deleted stays deleted.',
    );
    return '$_temp0';
  }

  @override
  String get socialImportDeleteZips =>
      'You can now delete the ZIP files. Lotti has its own copies of the photos and videos.';

  @override
  String get socialImportDoneBody => 'Now in your timeline.';

  @override
  String socialImportFailed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString entries could not be saved',
      one: '1 entry could not be saved',
    );
    return '$_temp0';
  }

  @override
  String get socialImportFilesTitle => '2. Add the files here';

  @override
  String get socialImportGoOn => 'Go on';

  @override
  String get socialImportGoToBeginning => 'Go to the beginning';

  @override
  String get socialImportHtmlBody =>
      'Lotti can only read the JSON format. Ask for the export again and choose JSON as the format.';

  @override
  String get socialImportHtmlTitle => 'This export is in HTML';

  @override
  String socialImportJoined(String date) {
    return 'You joined on $date. That becomes the start of your timeline.';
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
          '$countString posts are already here. Your notes, photos and changes on them stay as they are.',
      one: '1 post is already here. Your notes, photos and changes on it stay as they are.',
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
      other: '$countString things could not be imported',
      one: '1 thing could not be imported',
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
      other: '$countString posts show their likes',
      one: '1 post shows its likes',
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
      other: '$countString photos or videos are not in the export',
      one: '1 photo or video is not in the export',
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
      other: '$countString new posts',
      one: '1 new post',
    );
    return '$_temp0';
  }

  @override
  String get socialImportNothingNew =>
      'Everything in this export is already here';

  @override
  String get socialImportPartBody =>
      'The posts mention them, but they aren’t in these files. Your export probably came in several parts. Add the others, or import without them.';

  @override
  String socialImportPartTitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString photos and videos are missing',
      one: '1 photo or video is missing',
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
      other: '$countString posts have a place',
      one: '1 post has a place',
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
      other: '$countString posts',
      one: '1 post',
    );
    return '$_temp0';
  }

  @override
  String get socialImportPrivacy =>
      'The files are read on this device. Imported posts then sync to your own devices, like all your entries. They are not sent to any AI.';

  @override
  String socialImportProgress(int total, String year) {
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'of $totalString. Now at $year.';
  }

  @override
  String get socialImportReading => 'Reading your export…';

  @override
  String get socialImportShowInLogbook => 'Show in the Logbook';

  @override
  String socialImportStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $countString posts',
      one: 'Import 1 post',
    );
    return '$_temp0';
  }

  @override
  String get socialImportStep1Body =>
      'Your information and permissions, then export your information.';

  @override
  String get socialImportStep1Title => 'Open Accounts Center';

  @override
  String get socialImportStep2Body =>
      'For Instagram, choose your stories too. The HTML format can’t be read.';

  @override
  String get socialImportStep2Title => 'Choose posts, and JSON as the format';

  @override
  String get socialImportStep3Body =>
      'It can take hours or days. Then download the ZIP files.';

  @override
  String get socialImportStep3Title => 'Wait for the email';

  @override
  String get socialImportStepsTitle =>
      '1. Get your export from Facebook or Instagram';

  @override
  String get socialImportStop => 'Stop the import';

  @override
  String socialImportStoppedBody(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString still to come. Nothing is imported twice, so you can go on any time.';
  }

  @override
  String get socialImportStopping => 'Stopping…';

  @override
  String socialImportStoryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The export has $countString stories',
      one: 'The export has 1 story',
    );
    return '$_temp0';
  }

  @override
  String get socialImportSubtitle => 'Bring old posts into your timeline';

  @override
  String get socialImportTitle => 'Import social media';

  @override
  String socialImportUndated(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString posts have no date',
      one: '1 post has no date',
    );
    return '$_temp0';
  }

  @override
  String get socialImportUnknownBody =>
      'This doesn’t look like an export from Facebook, Instagram or X. Check that you picked the right file.';

  @override
  String get socialImportUnknownTitle => 'No posts found';

  @override
  String socialImportUnreadable(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString photos or videos can’t be read',
      one: '1 photo or video can’t be read',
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
      other: '$countString videos',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String get socialImportXStep1Body =>
      'Your account, then Download an archive of your data.';

  @override
  String get socialImportXStep1Title => 'Open Settings and privacy';

  @override
  String get socialImportXStep2Body =>
      'X asks for your password and may send you a code.';

  @override
  String get socialImportXStep2Title =>
      'Confirm it’s you and request the archive';

  @override
  String get socialImportXStep3Body =>
      'X sends an email and a notification when the archive is ready. That can take a day or longer. Then download the ZIP file.';

  @override
  String get socialImportXStep3Title => 'Wait for the notice';

  @override
  String get socialImportXStepsTitle => 'Or get your archive from X';

  @override
  String get socialImportYourFiles => 'Your files';

  @override
  String get socialPostAddLikes => 'Add likes';

  @override
  String socialPostJoined(String platform) {
    return 'You joined $platform';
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
      'All reactions together. Leave it empty if you don’t know.';

  @override
  String get socialPostLikesInvalid => 'Enter a whole number.';

  @override
  String get socialPostLikesTitle => 'Likes';

  @override
  String socialPostStory(String platform) {
    return '$platform story';
  }

  @override
  String socialPostWith(String names) {
    return 'with $names';
  }

  @override
  String get speechLanguageAfrikaans => 'Afrikaans';

  @override
  String get speechLanguageAlbanian => 'Albanian';

  @override
  String get speechLanguageAmharic => 'Amharic';

  @override
  String get speechLanguageArmenian => 'Armenian';

  @override
  String get speechLanguageAssamese => 'Assamese';

  @override
  String get speechLanguageAzerbaijani => 'Azerbaijani';

  @override
  String get speechLanguageBashkir => 'Bashkir';

  @override
  String get speechLanguageBelarusian => 'Belarusian';

  @override
  String get speechLanguageBosnian => 'Bosnian';

  @override
  String get speechLanguageBurmese => 'Burmese';

  @override
  String get speechLanguageChineseSimplified => 'Chinese (Simplified)';

  @override
  String get speechLanguageChineseTraditional => 'Chinese (Traditional)';

  @override
  String get speechLanguageGeorgian => 'Georgian';

  @override
  String get speechLanguageGujarati => 'Gujarati';

  @override
  String get speechLanguageIcelandic => 'Icelandic';

  @override
  String get speechLanguageKannada => 'Kannada';

  @override
  String get speechLanguageKazakh => 'Kazakh';

  @override
  String get speechLanguageKhmer => 'Khmer';

  @override
  String get speechLanguageKurdishKurmanji => 'Kurdish (Kurmanji)';

  @override
  String get speechLanguageKurdishSorani => 'Kurdish (Sorani)';

  @override
  String get speechLanguageKyrgyz => 'Kyrgyz';

  @override
  String get speechLanguageLao => 'Lao';

  @override
  String get speechLanguageMacedonian => 'Macedonian';

  @override
  String get speechLanguageMalay => 'Malay';

  @override
  String get speechLanguageMalayalam => 'Malayalam';

  @override
  String get speechLanguageMarathi => 'Marathi';

  @override
  String get speechLanguageMongolian => 'Mongolian';

  @override
  String get speechLanguageNorwegianBokmal => 'Norwegian Bokmål';

  @override
  String get speechLanguageNorwegianNynorsk => 'Norwegian Nynorsk';

  @override
  String get speechLanguageOdia => 'Odia';

  @override
  String get speechLanguagePersian => 'Persian';

  @override
  String get speechLanguagePunjabi => 'Punjabi';

  @override
  String get speechLanguageSerbianCyrillic => 'Serbian (Cyrillic)';

  @override
  String get speechLanguageSerbianLatin => 'Serbian (Latin)';

  @override
  String get speechLanguageSinhala => 'Sinhala';

  @override
  String get speechLanguageTajik => 'Tajik';

  @override
  String get speechLanguageTamil => 'Tamil';

  @override
  String get speechLanguageTatar => 'Tatar';

  @override
  String get speechLanguageTelugu => 'Telugu';

  @override
  String get speechLanguageTurkmen => 'Turkmen';

  @override
  String get speechLanguageUrdu => 'Urdu';

  @override
  String get speechLanguageUzbekCyrillic => 'Uzbek (Cyrillic)';

  @override
  String get speechLanguageUzbekLatin => 'Uzbek (Latin)';

  @override
  String get speechModalSelectLanguage => 'Select Language';

  @override
  String get speechModalTitle => 'Speech Recognition';

  @override
  String get speechNoAudioRecorded => 'No audio was recorded. Try again.';

  @override
  String get speechSettingsAutoPrepareChatAudio =>
      'Prepare chat audio automatically';

  @override
  String get speechSettingsChatAudioDescription =>
      'Prepare new chat replies on this device so playback starts sooner. Audio plays only when you tap play.';

  @override
  String get speechSettingsChatAudioLabel => 'Chat audio';

  @override
  String speechSettingsCloudVoiceChanged(String language, String voice) {
    return '$language now uses $voice';
  }

  @override
  String get speechSettingsCloudVoiceChosenTag => 'Your pick';

  @override
  String speechSettingsCloudVoiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voices',
      one: '1 voice',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCloudVoiceDefaultTag => 'Default';

  @override
  String speechSettingsCloudVoiceInUse(String voice) {
    return 'In use: $voice';
  }

  @override
  String speechSettingsCloudVoiceListen(String voice) {
    return 'Listen to $voice';
  }

  @override
  String get speechSettingsCloudVoicePickerHint =>
      'Tap a voice to hear it and use it.';

  @override
  String get speechSettingsCloudVoicePreviousTag => 'Previous';

  @override
  String get speechSettingsCloudVoiceSample =>
      'Hello! This is how I sound reading your summaries aloud.';

  @override
  String get speechSettingsCloudVoicesDescription =>
      'Each language is read aloud in the voice shown. Tap one to hear or change it.';

  @override
  String get speechSettingsCloudVoicesFewerLanguages => 'Fewer languages';

  @override
  String speechSettingsCloudVoiceSheetTitle(String language) {
    return '$language voice';
  }

  @override
  String get speechSettingsCloudVoicesLabel => 'Cloud voices';

  @override
  String get speechSettingsCloudVoicesLoading => 'Loading voices';

  @override
  String get speechSettingsCloudVoicesNone =>
      'Read-aloud uses the on-device voice. To use a cloud voice, choose a read-aloud model in an inference profile.';

  @override
  String speechSettingsCloudVoicesOtherLanguages(int count) {
    return 'Other languages ($count)';
  }

  @override
  String get speechSettingsCloudVoicesRetry => 'Try again';

  @override
  String get speechSettingsCloudVoicesUnavailable =>
      'The voices could not be loaded. Check the connection and the provider’s API key.';

  @override
  String speechSettingsCloudVoicesWithChoice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count have a choice of voices',
      one: '1 has a choice of voices',
    );
    return '$_temp0';
  }

  @override
  String get speechSettingsCoachSoundDescription =>
      'In the questions of a new goal and in Go through goals, your coach asks each question aloud. This is the Sound switch at the top of a session.';

  @override
  String get speechSettingsCoachSoundLabel => 'Coach sessions';

  @override
  String get speechSettingsCoachSoundTitle => 'Ask session questions aloud';

  @override
  String get speechSettingsModelDescription => 'On-device speech model';

  @override
  String speechSettingsModelDownloadSize(String size) {
    return '$size · downloads once, when you first read aloud';
  }

  @override
  String get speechSettingsModelLabel => 'Model';

  @override
  String get speechSettingsRecommendedBadge => 'Recommended';

  @override
  String get speechSettingsSpeedDescription => 'How fast summaries are read';

  @override
  String get speechSettingsSpeedLabel => 'Reading speed';

  @override
  String get speechSettingsVoiceDescription =>
      'For profiles without a cloud voice';

  @override
  String get speechSettingsVoiceLabel => 'On-device voice';

  @override
  String get speechVoiceGenderFemale => 'Female';

  @override
  String get speechVoiceGenderMale => 'Male';

  @override
  String get speechVoicePreviewTooltip => 'Preview voice';

  @override
  String get spotifyImportAccountDataBody =>
      'Account data covers only the last year. Ask Spotify for Extended streaming history.';

  @override
  String get spotifyImportAccountDataTitle => 'This is the other package';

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

    return 'Plays per year, $from to $to. Most in $year: $countString.';
  }

  @override
  String spotifyImportCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString plays',
      one: '1 play',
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
      other: '$countString plays you deleted stay deleted.',
      one: '1 play you deleted stays deleted.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportDone =>
      'You find them on the Day page. The Logbook shows them when you choose Music in its filter.';

  @override
  String get spotifyImportFrom => 'Start with';

  @override
  String spotifyImportKnown(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString plays are already here.',
      one: '1 play is already here.',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportPrivacy =>
      'The files are read on this device. They also hold IP addresses, devices and countries, which do not go into your entries. The songs then sync to your own devices, like all your entries. They are not sent to any AI.';

  @override
  String spotifyImportShort(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString plays under 30 seconds are left out.',
      one: '1 play under 30 seconds is left out.',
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
      other: 'Import $countString plays',
      one: 'Import 1 play',
    );
    return '$_temp0';
  }

  @override
  String get spotifyImportStep1Body =>
      'Sign in, then scroll to Download your data.';

  @override
  String get spotifyImportStep1Title => 'Open spotify.com/account/privacy';

  @override
  String get spotifyImportStep2Body =>
      'It covers all your years on Spotify. Account data covers only the last one.';

  @override
  String get spotifyImportStep2Title => 'Choose Extended streaming history';

  @override
  String get spotifyImportStepsTitle => '1. Get your history from Spotify';

  @override
  String get spotifyImportSubtitle => 'Keep the songs you listened to';

  @override
  String get spotifyImportTitle => 'Import Spotify history';

  @override
  String get spotifyImportUnknownBody =>
      'Choose the ZIP file that Spotify made of your Extended streaming history.';

  @override
  String get spotifyImportUnknownTitle => 'This is not a Spotify history';

  @override
  String spotifyImportUnnamed(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString plays with missing details are left out.',
      one: '1 play with missing details is left out.',
    );
    return '$_temp0';
  }

  @override
  String get surveyBackButton => 'Back';

  @override
  String get surveyCancelConfirmation => 'Cancel survey?';

  @override
  String get surveyChooseOneOption => 'Choose one option';

  @override
  String get surveyChooseOneOrMoreOptions => 'Choose one or more options';

  @override
  String get surveyDiscardConfirmation => 'Discard results and quit?';

  @override
  String get surveyInputNumberValidation => 'Enter a number';

  @override
  String get surveyNextButton => 'Next';

  @override
  String get surveyNoButton => 'No';

  @override
  String get surveyProgressOf => 'of';

  @override
  String get surveyTapToAnswer => 'Tap to answer';

  @override
  String get surveyValueAnd => 'and';

  @override
  String get surveyValueBetween => 'Must be between';

  @override
  String get surveyYesButton => 'Yes';

  @override
  String get syncAddDeviceAction => 'Add device';

  @override
  String get syncAddDeviceConnected =>
      'New device joined — finish emoji verification to send.';

  @override
  String get syncAddDeviceCopyCode => 'Copy pairing code';

  @override
  String get syncAddDeviceGenerateFailed =>
      'Couldn\'t create a pairing code. Try again.';

  @override
  String get syncAddDeviceHideCode => 'Hide pairing code';

  @override
  String get syncAddDeviceIntro =>
      'Install Lotti there, open Settings → Sync Settings → Devices, and choose Set up sync.';

  @override
  String get syncAddDeviceRevealCode => 'Show pairing code as text';

  @override
  String get syncAddDeviceRosterError =>
      'Couldn\'t check whether the new device has joined.';

  @override
  String get syncAddDeviceSecurityNote =>
      'This code is a key to your account — show it only to your own new device.';

  @override
  String get syncAddDeviceSendMessages => 'Send message history';

  @override
  String get syncAddDeviceSendSettings => 'Send settings';

  @override
  String get syncAddDeviceSendSettingsReady =>
      'New device verified — ready to send.';

  @override
  String get syncAddDeviceStepScanTitle => 'Scan this on the new device';

  @override
  String get syncAddDeviceTimelineJoined =>
      'Joined — confirm the emoji on both screens';

  @override
  String get syncAddDeviceTimelineVerified =>
      'Verified — ready to hand things off';

  @override
  String get syncAddDeviceTimelineWaiting => 'Waiting for the new device…';

  @override
  String get syncAddDeviceUnavailable =>
      'Set up sync on this device before adding another one.';

  @override
  String get syncAddDeviceUnlockHint =>
      'Unlocks after the emoji match — before that, the new device can\'t decrypt them anyway.';

  @override
  String get syncCredentialsEditDetails => 'Edit sign-in details';

  @override
  String get syncCredentialsErrorConfigurationFailed =>
      'Signed in, but the sync room couldn\'t be created. Try again; if it keeps failing, check that the account is allowed to create rooms.';

  @override
  String get syncCredentialsErrorHomeserver =>
      'Enter the server as a web address starting with https://.';

  @override
  String get syncCredentialsErrorLoginFailed =>
      'The server didn\'t accept those sign-in details. Check the server address, Matrix ID and password, then try again.';

  @override
  String get syncCredentialsErrorPassword => 'Enter the account password.';

  @override
  String get syncCredentialsErrorUser =>
      'Enter your full Matrix ID, like @name:example.com.';

  @override
  String get syncCredentialsFailedTitle => 'That sign-in didn\'t work';

  @override
  String get syncCredentialsHidePassword => 'Hide password';

  @override
  String get syncCredentialsHomeserverHint => 'https://matrix.example.com';

  @override
  String get syncCredentialsHomeserverLabel => 'Server address';

  @override
  String get syncCredentialsIntro =>
      'Lotti signs in and creates an encrypted sync room on that account. Use an account set aside for sync, not one you chat with.';

  @override
  String get syncCredentialsKeptOnDevice =>
      'Your password stays in this device\'s secure storage and Lotti never changes it. Only the server you enter sees it — plus the pairing codes you later make for your own devices, which carry it so they can sign in too.';

  @override
  String get syncCredentialsPasswordLabel => 'Password';

  @override
  String get syncCredentialsShowPassword => 'Show password';

  @override
  String get syncCredentialsSubmit => 'Sign in and set up sync';

  @override
  String get syncCredentialsTitle => 'Sign in with your Matrix account';

  @override
  String get syncCredentialsUsePairingCode =>
      'Have a pairing code? Use it instead';

  @override
  String get syncCredentialsUserHint => '@name:example.com';

  @override
  String get syncCredentialsUserLabel => 'Matrix ID';

  @override
  String get syncDeleteConfigConfirm => 'Stop syncing';

  @override
  String get syncDeleteConfigQuestion => 'Stop syncing this device?';

  @override
  String get syncDeviceRemovalInProgress => 'Removing device…';

  @override
  String syncDevicesCount(num count, String server) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devices on $server',
      one: '1 device on $server',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesJustJoined(String deviceName) {
    return '$deviceName just joined and is verified';
  }

  @override
  String get syncDevicesJustJoinedHint =>
      'Hand it your settings and message history now.';

  @override
  String get syncDevicesKeylessHint =>
      'Never finished pairing — it can only be removed.';

  @override
  String syncDevicesLastSeen(String date) {
    return 'Last seen $date';
  }

  @override
  String get syncDevicesLoadFailed => 'Couldn\'t load the device list.';

  @override
  String get syncDevicesOnlyThisDevice => 'No other devices are signed in.';

  @override
  String syncDevicesPaired(String date) {
    return 'Paired $date';
  }

  @override
  String syncDevicesPausedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count unverified devices can\'t read new entries — delete or verify them below.',
      one: '1 unverified device can\'t read new entries — delete or verify it below.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerDeleteOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count unverified devices can\'t read new entries — delete them below.',
      one: '1 unverified device can\'t read new entries — delete it below.',
    );
    return '$_temp0';
  }

  @override
  String syncDevicesPausedBannerVerifyOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count unverified devices can\'t read new entries — verify them below.',
      one: '1 unverified device can\'t read new entries — verify it below.',
    );
    return '$_temp0';
  }

  @override
  String get syncDevicesStaleHint => 'Probably no longer in use';

  @override
  String get syncDevicesSyncResumed =>
      'Every paired device can read your entries again.';

  @override
  String get syncDevicesThisDeviceChip => 'This device';

  @override
  String get syncDevicesUnverifiedChip => 'Unverified';

  @override
  String get syncDevicesVerifiedChip => 'Verified';

  @override
  String get syncDisconnectExplanation =>
      'Your entries stay on this device. It is signed out of the sync account and needs a new pairing code to sync again. Your other devices are not affected.';

  @override
  String get syncDisconnectFailed =>
      'Couldn\'t stop syncing this device. Check your connection and try again.';

  @override
  String get syncEntitiesConfirm => 'Start sync';

  @override
  String get syncEntitiesMessage => 'Choose the entities you want to sync.';

  @override
  String get syncEntitiesSuccessDescription => 'Everything is up to date.';

  @override
  String get syncEntitiesSuccessTitle => 'Sync complete';

  @override
  String get syncHealthSubtitle => 'Check that your devices hold the same data';

  @override
  String get syncHealthTitle => 'Sync health';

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
  String get syncListUnknownPayload => 'Unknown payload';

  @override
  String get syncManageSubscription => 'Manage subscription';

  @override
  String get syncManageSubscriptionFailed =>
      'Couldn\'t open the subscription page. Try again later.';

  @override
  String get syncNotLoggedInToast => 'Sync is not logged in';

  @override
  String get syncPairBack => 'Back';

  @override
  String get syncPairCameraDenied =>
      'Lotti needs camera access to scan. Allow it in system settings, or enter the code manually.';

  @override
  String get syncPairCameraRetry => 'Try the camera again';

  @override
  String get syncPairCheckAgain => 'Check again';

  @override
  String get syncPairCheckCode =>
      'The new device shows the same code before it connects — compare them.';

  @override
  String get syncPairCheckCodeLabel => 'Check code';

  @override
  String get syncPairClipboardEmpty =>
      'Nothing to paste. Copy the pairing code on your other device first.';

  @override
  String get syncPairClipboardUnavailable =>
      'Couldn\'t read the clipboard. Paste the code into the field instead.';

  @override
  String get syncPairConnectButton => 'The codes match — connect';

  @override
  String get syncPairDiscardCode => 'They don\'t match';

  @override
  String get syncPairedFirstDeviceBody =>
      'It\'s the first one on your account. Add another whenever you like — everything you write here will be waiting for it.';

  @override
  String get syncPairedFirstDeviceTitle => 'Sync is set up on this device';

  @override
  String get syncPairedSettingsStep =>
      'Categories, habits, dashboards and AI setup — sent from your other device after the emoji match.';

  @override
  String get syncPairedSettingsStepFallback =>
      'If you closed it, on the other device open Settings → Sync Settings → Maintenance, choose Sync measurables, dashboards, habits, categories, AI settings, then choose Message history.';

  @override
  String get syncPairedSettingsStepTitle => 'Receive your settings';

  @override
  String get syncPairedStepsLeft =>
      'Two steps left before this device can read your journal.';

  @override
  String get syncPairedVerifyFallback =>
      'No emoji yet? Check again — or open Devices and start it from there.';

  @override
  String get syncPairedVerifyStep =>
      'Both devices are about to show seven emoji. Until they match, this device sees only ciphertext.';

  @override
  String get syncPairedVerifyStepDone =>
      'Emoji matched — this device can read your entries';

  @override
  String get syncPairedVerifyStepTitle => 'Confirm the emoji';

  @override
  String get syncPairedVerifyWaiting => 'Waiting for the emoji to appear…';

  @override
  String get syncPairEnterManually => 'Paste the code instead';

  @override
  String get syncPairEnterNewCode => 'Enter a new code';

  @override
  String get syncPairErrorMalformed =>
      'That does not look like a pairing code. Check you copied all of it — on the other device, press Copy pairing code again.';

  @override
  String get syncPairErrorVersion =>
      'This code came from a different version of Lotti. Update both devices and try again.';

  @override
  String get syncPairFirstDeviceHint =>
      'There\'s no other device to copy from yet — your first code comes from the sync server\'s provisioning tool.';

  @override
  String get syncPairFirstDeviceHintWithAccount =>
      'There\'s no other device to copy from yet. Your first code comes from the sync server\'s provisioning tool — or skip the code and sign in with a Matrix account.';

  @override
  String get syncPairFirstDeviceTitle => 'Setting up your first device?';

  @override
  String get syncPairGoToDevices => 'Go to Devices';

  @override
  String get syncPairMismatchWarning =>
      'Different codes mean this one isn\'t from your device. Don\'t connect — get a fresh code from your own device.';

  @override
  String get syncPairOnlyOwnCode =>
      'The code is a key to your account. Only use one from your own device — someone else\'s code sends everything you write to them.';

  @override
  String get syncPairOpenManual => 'Open the first-device guide';

  @override
  String get syncPairPasteTitle => 'Paste the pairing code';

  @override
  String get syncPairRetryThisCode => 'Retry this code';

  @override
  String get syncPairReviewIntro =>
      'Your other device shows a check code under its QR. It must be exactly this:';

  @override
  String get syncPairReviewTitle => 'Compare before you connect';

  @override
  String get syncPairSameCodeQuestion => 'Same code on both screens?';

  @override
  String get syncPairScanHint =>
      'Point at the QR under Add device on your other device.';

  @override
  String get syncPairScanLink => 'Have a camera? Scan the QR instead';

  @override
  String get syncPairScannerRejected =>
      'That\'s the code you declined. Scan the code your own device is showing, or paste it below.';

  @override
  String get syncPairScanTitle => 'Scan the pairing code';

  @override
  String get syncPairShowEmoji => 'Show the emoji';

  @override
  String get syncPairSignInWithAccount => 'Sign in with a Matrix account';

  @override
  String get syncPairWhereToFind =>
      'It\'s on your other device, under Add device — copy it there, paste it here.';

  @override
  String get syncPayloadAgentBundle => 'Agent bundle';

  @override
  String get syncPayloadAgentEntity => 'Agent entity';

  @override
  String get syncPayloadAgentLink => 'Agent link';

  @override
  String get syncPayloadAgentWakeCoordination => 'Agent wake coordination';

  @override
  String get syncPayloadAiConfig => 'AI configuration';

  @override
  String get syncPayloadAiConfigDelete => 'AI configuration delete';

  @override
  String get syncPayloadBackfillRequest => 'Backfill request';

  @override
  String get syncPayloadBackfillResponse => 'Backfill response';

  @override
  String get syncPayloadCompanionCustomization => 'Companion customization';

  @override
  String get syncPayloadConfigFlag => 'Config flag';

  @override
  String get syncPayloadConsumptionEvent => 'AI consumption';

  @override
  String get syncPayloadDailyOsUserName => 'Daily OS name';

  @override
  String get syncPayloadDeepBackfillInventory => 'Deep backfill inventory';

  @override
  String get syncPayloadDeepBackfillRequest => 'Deep backfill request';

  @override
  String get syncPayloadEmbeddingVectors => 'Embedding vectors';

  @override
  String get syncPayloadEntityDefinition => 'Entity definition';

  @override
  String get syncPayloadEntryLink => 'Entry link';

  @override
  String get syncPayloadGitHubAccount => 'GitHub account';

  @override
  String get syncPayloadJournalEntity => 'Journal entry';

  @override
  String get syncPayloadMediaRequest => 'Media request';

  @override
  String get syncPayloadNotification => 'Notification';

  @override
  String get syncPayloadNotificationStateUpdate => 'Notification state update';

  @override
  String get syncPayloadOutboxBundle => 'Outbox bundle';

  @override
  String get syncPayloadSavedTaskFilter => 'Saved task filter';

  @override
  String get syncPayloadSavedTaskFilterDelete => 'Saved task filter delete';

  @override
  String get syncPayloadSyncNodeProfile => 'Sync node profile';

  @override
  String get syncPayloadThemingSelection => 'Theming selection';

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
    return 'Inbox: $count';
  }

  @override
  String syncQueueOutgoingSemanticLabel(int count) {
    return 'Outbox: $count';
  }

  @override
  String syncReauthExplanation(String deviceName) {
    return 'The sync server didn\'t accept the saved password. Enter the current password for your sync account to remove $deviceName.';
  }

  @override
  String get syncReauthInvalidPassword =>
      'That password didn\'t work. Check it and try again.';

  @override
  String get syncReauthPasswordLabel => 'Sync account password';

  @override
  String get syncReauthTitle => 'Confirm it\'s you';

  @override
  String get syncSetupCta => 'Set up sync';

  @override
  String get syncSetupEmptyFootnote =>
      'Runs on your own sync server · nothing leaves your devices unencrypted';

  @override
  String get syncSetupEmptyFootnoteHosted =>
      'Your own sync server or Lotti Sync · nothing leaves your devices unencrypted';

  @override
  String get syncSetupEmptyHint =>
      'Your journal on every device you own. End-to-end encrypted, between your devices only — no cloud account.';

  @override
  String get syncSetupEmptyTitle => 'Sync your devices';

  @override
  String get syncSetupUseAccountLink => 'Sign in with a Matrix account instead';

  @override
  String get syncStepAiSettings => 'AI settings';

  @override
  String get syncStepCategories => 'Categories';

  @override
  String get syncStepDashboards => 'Dashboards';

  @override
  String get syncStepHabits => 'Habits';

  @override
  String get syncStepLabels => 'Labels';

  @override
  String get syncStepMeasurables => 'Measurables';

  @override
  String get syncStepPreferences => 'Theme, greeting and flags';

  @override
  String get syncStepSavedTaskFilters => 'Saved task filters';

  @override
  String get syncStepSpeechDictionary => 'Speech dictionary';

  @override
  String get syncSubscribeAnnual => 'Subscribe yearly';

  @override
  String get syncSubscribeAwaiting =>
      'Finish the payment in your browser. This screen carries on by itself once it arrives.';

  @override
  String get syncSubscribeClaiming =>
      'Payment received. Setting up your sync account…';

  @override
  String get syncSubscribeEntry => 'Get Lotti Sync';

  @override
  String get syncSubscribeErrorAlreadySetUp =>
      'This subscription\'s account is already set up. Add this device from one of your devices that already syncs.';

  @override
  String get syncSubscribeErrorBrowser =>
      'No browser could be opened for the checkout.';

  @override
  String get syncSubscribeErrorInvalidBundle =>
      'This app refused the account your subscription delivered. Update Lotti and try again.';

  @override
  String get syncSubscribeErrorOffline =>
      'Couldn\'t reach Lotti Sync. Check your connection and try again.';

  @override
  String get syncSubscribeErrorService =>
      'Lotti Sync couldn\'t complete that right now. Try again in a few minutes.';

  @override
  String get syncSubscribeExpired =>
      'That checkout timed out before it was paid. Pick a plan to start again.';

  @override
  String get syncSubscribeFootnote =>
      'Paid by card or PayPal through Paddle, our payment provider. Cancel any time.';

  @override
  String get syncSubscribeIntro =>
      'Lotti hosts the sync between your devices. Everything stays end-to-end encrypted, so only your own devices — not even Lotti — can read your entries.';

  @override
  String get syncSubscribeMonthly => 'Subscribe monthly';

  @override
  String get syncSubscribeOpening => 'Opening the secure checkout…';

  @override
  String get syncSubscribeReopen => 'Open checkout again';

  @override
  String get syncSubscribeTitle => 'Lotti Sync';

  @override
  String get syncVerifiedCelebrationBody =>
      'From here on, everything you write syncs — end-to-end encrypted, machine to machine.';

  @override
  String get syncVerifiedCelebrationTitle => 'Your devices trust each other';

  @override
  String get syncVerifyModalTitle => 'Confirm your device';

  @override
  String get syncVerifyPromptLine1 => 'Both screens show seven emoji.';

  @override
  String get syncVerifyPromptQuestion => 'Same emoji, same order?';

  @override
  String get syncVerifyStaleConfirm => 'Verify anyway';

  @override
  String syncVerifyStaleMessage(String deviceName) {
    return '$deviceName hasn\'t checked in for a while. Verifying only works while it is awake, online and showing Lotti — otherwise the emoji check waits for an answer that never comes.';
  }

  @override
  String get syncVerifyStaleTitle => 'This device may be offline';

  @override
  String get syncVerifyTheyDiffer => 'They differ — cancel';

  @override
  String get syncVerifyTheyMatch => 'They match';

  @override
  String get syncWizardStepCheck => 'Check';

  @override
  String get syncWizardStepConnect => 'Connect';

  @override
  String get syncWizardStepGetCode => 'Get code';

  @override
  String syncWizardStepStatus(int step, String label) {
    return 'Step $step of 3: $label';
  }

  @override
  String systemHealthAnalyzedWindow(String start, String end) {
    return 'Analyzed $start → $end';
  }

  @override
  String get systemHealthChooseModelTitle => 'Choose model';

  @override
  String get systemHealthCopiedToast =>
      'Report copied. Known personal-data patterns were redacted.';

  @override
  String get systemHealthCopyButton => 'Copy report';

  @override
  String get systemHealthCustomFromLabel => 'From';

  @override
  String get systemHealthCustomToLabel => 'To';

  @override
  String get systemHealthDescription =>
      'Scans the log files on this device for errors, warnings and slow queries, redacts known personal-data patterns, and writes a short report you can paste into a coding assistant.';

  @override
  String get systemHealthDomainsDescription =>
      'The domains switched on here are the ones analyzed, the same setting that decides what gets logged. Slow queries are included when slow-query logging is on.';

  @override
  String get systemHealthDomainsTitle => 'Log domains';

  @override
  String get systemHealthFailedTitle => 'Analysis failed';

  @override
  String systemHealthGeneratedAt(String time) {
    return 'Generated $time';
  }

  @override
  String get systemHealthHideDigest => 'Hide digest';

  @override
  String get systemHealthModelDescription =>
      'Writes the findings from the redacted digest. Proposes the thinking model of your default profile.';

  @override
  String get systemHealthModelNone => 'Digest only, no model';

  @override
  String get systemHealthModelNoneDescription =>
      'Set a default inference profile or add an agentic text model to get findings.';

  @override
  String get systemHealthModelTitle => 'Model';

  @override
  String get systemHealthPresetCustom => 'Custom';

  @override
  String get systemHealthPresetLast14Days => '14 days';

  @override
  String get systemHealthPresetLast24Hours => '24 h';

  @override
  String get systemHealthPresetLast7Days => '7 days';

  @override
  String get systemHealthPreviousReportsDescription =>
      'Every report is kept on this device. Tap one to show it again.';

  @override
  String get systemHealthPreviousReportsTitle => 'Previous reports';

  @override
  String get systemHealthRangeTitle => 'Time range';

  @override
  String get systemHealthReportTitle => 'Report';

  @override
  String get systemHealthRunButton => 'Run analysis';

  @override
  String systemHealthSavedTo(String path) {
    return 'Saved to $path';
  }

  @override
  String get systemHealthShowDigest => 'Show digest';

  @override
  String get taskActionBarAudioRecordingActive => 'Audio recording in progress';

  @override
  String get taskActionBarMoreActions => 'More actions';

  @override
  String get taskActionBarOpenRunningTimer => 'Open running timer';

  @override
  String get taskActionBarStopTracking => 'Stop time tracking';

  @override
  String get taskActionBarTrackTime => 'Track time';

  @override
  String get taskAgentAssignHint =>
      'Drafts steps and summaries with built-in AI.';

  @override
  String get taskAgentAttributionUnavailable => 'Attribution unavailable';

  @override
  String get taskAgentAutomaticUpdatesLabel => 'Automatic updates';

  @override
  String get taskAgentAutomaticUpdatesNeedsSetup =>
      'Choose an AI setup before turning on automatic updates.';

  @override
  String get taskAgentCancelTimerTooltip => 'Cancel pending automatic update';

  @override
  String get taskAgentChangeSetupTooltip => 'Change AI setup';

  @override
  String get taskAgentChooseModel => 'Choose a thinking model';

  @override
  String get taskAgentChooseProfile => 'Choose an inference profile';

  @override
  String taskAgentCountdownTooltip(String countdown) {
    return 'Next auto-run in $countdown';
  }

  @override
  String get taskAgentCreateChipLabel => 'Assign Agent';

  @override
  String taskAgentCreateError(String error) {
    return 'Failed to create agent: $error';
  }

  @override
  String get taskAgentCurrentSetupHeader => 'Current setup';

  @override
  String get taskAgentCurrentSetupLabel => 'Current setup';

  @override
  String get taskAgentDirectModelOverride => 'Direct model override';

  @override
  String get taskAgentDisableConfirmAction => 'Turn off';

  @override
  String get taskAgentDisableConfirmBody =>
      'The current report stays visible, but this agent cannot run until you choose a setup.';

  @override
  String get taskAgentDisableConfirmTitle => 'Turn off AI for this agent?';

  @override
  String get taskAgentInferenceProfileLabel => 'Inference profile';

  @override
  String get taskAgentModelPickerTitle => 'Choose thinking model';

  @override
  String taskAgentNextUpdateIn(String countdown) {
    return 'Next update in $countdown';
  }

  @override
  String taskAgentNextUpdateInShort(String countdown) {
    return 'in $countdown';
  }

  @override
  String get taskAgentNoAiSetup => 'No AI setup';

  @override
  String get taskAgentNoAiSetupDescription =>
      'Pauses agent inference until you choose a profile or model.';

  @override
  String get taskAgentNoModelsAvailable =>
      'No compatible thinking models available';

  @override
  String get taskAgentNoProfilesAvailable =>
      'No profiles available on this device';

  @override
  String get taskAgentNoProfileSelected => 'No AI setup';

  @override
  String get taskAgentNoProfileSelectedDescription =>
      'Choose a saved setup or thinking model before this agent can run.';

  @override
  String taskAgentProfileChangedToast(String profile) {
    return 'Using $profile for every future agent update until you change it.';
  }

  @override
  String get taskAgentProfileDefaultBadge => 'Profile default';

  @override
  String get taskAgentReportOutdatedTitle => 'This summary is out of date';

  @override
  String get taskAgentReportUpToDate => 'Summary is up to date';

  @override
  String get taskAgentRouteVia => 'via';

  @override
  String get taskAgentRunNowTooltip => 'Run now';

  @override
  String get taskAgentSavingSetup => 'Saving agent setup';

  @override
  String taskAgentSetupAndReportSemantics(String identity) {
    return 'This report and current setup use $identity. Activate to change setup.';
  }

  @override
  String get taskAgentSetupBroken => 'Selected AI setup is unavailable';

  @override
  String taskAgentSetupChangedToast(String model) {
    return 'Using $model for every future agent update until you change it.';
  }

  @override
  String get taskAgentSetupChoiceHelp =>
      'Choose a profile for its defaults, or override only the thinking model.';

  @override
  String get taskAgentSetupOriginCategory =>
      'Copied from the category default when this agent was created';

  @override
  String get taskAgentSetupOriginDisabled => 'Disabled';

  @override
  String get taskAgentSetupOriginLegacy => 'Legacy setup';

  @override
  String get taskAgentSetupOriginTemplate => 'Copied from the template';

  @override
  String get taskAgentSetupOriginUser => 'You chose this for this agent';

  @override
  String get taskAgentSetupPersistenceDescription =>
      'Changes apply to every future update until you change them.';

  @override
  String taskAgentSetupSemantics(String identity) {
    return 'Current setup: $identity. Activate to change setup.';
  }

  @override
  String get taskAgentSetupTitle => 'Agent setup';

  @override
  String get taskAgentSkipScheduledUpdate => 'Skip once';

  @override
  String get taskAgentStatusOutOfDate => 'Out of date';

  @override
  String get taskAgentStatusUpToDate => 'Up to date';

  @override
  String get taskAgentThinkingModelLabel => 'Thinking model';

  @override
  String get taskAgentThisReportHeader => 'This report';

  @override
  String get taskAgentTurnOffSetup => 'Turn off AI for this agent';

  @override
  String get taskAgentUpdateNow => 'Update now';

  @override
  String get taskAgentUpdatesOnChange => 'Updates on changes';

  @override
  String get taskAgentUseCategoryDefault => 'Copy category default';

  @override
  String get taskAgentUseCategoryDefaultDescription =>
      'Copies the category’s current setup. Later category changes won’t affect this agent.';

  @override
  String get taskAgentUseProfileDefault => 'Use profile default';

  @override
  String taskBlockedByChipLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Blocked by $count tasks',
      one: 'Blocked by 1 task',
    );
    return '$_temp0';
  }

  @override
  String taskBlockedByChipTooltip(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tap to see $count blockers',
      one: 'Blocked by $title',
    );
    return '$_temp0';
  }

  @override
  String get taskBlockedByUnresolvedLabel => 'Blocker not synced yet';

  @override
  String get taskBlockedInCycleChipLabel => 'Blocked in a cycle';

  @override
  String get taskBlockedInCycleTooltip =>
      'This task is part of a blocking cycle: it waits, through its blockers, on itself. Close a task in the cycle, or remove one of its links, to break it.';

  @override
  String taskBlockedReason(String title) {
    return 'Blocked by: $title';
  }

  @override
  String get taskBlockerPickerTitle => 'What\'s blocking this?';

  @override
  String get taskCategoryAllLabel => 'all';

  @override
  String get taskCategoryLabel => 'Category:';

  @override
  String get taskCategoryUnassignedLabel => 'Unassigned';

  @override
  String get taskDetailLoadFailed => 'Couldn\'t load this task';

  @override
  String get taskDetailNotFound => 'This task no longer exists';

  @override
  String get taskDetailRetry => 'Try again';

  @override
  String get taskDocumentsAddAction => 'Write a document';

  @override
  String get taskDocumentsAddActionHint =>
      'Say what you need in the chat, or write it yourself.';

  @override
  String get taskDocumentsClose => 'Close document';

  @override
  String get taskDocumentsCopied => 'Markdown copied';

  @override
  String get taskDocumentsCopy => 'Copy as Markdown';

  @override
  String get taskDocumentsCopyText => 'Copy text';

  @override
  String get taskDocumentsCurrent => 'Current';

  @override
  String get taskDocumentsDeleteMessage =>
      'The document and all its versions are removed from this task, on every device.';

  @override
  String get taskDocumentsDeleteTitle => 'Delete this document?';

  @override
  String get taskDocumentsEdit => 'Edit document';

  @override
  String get taskDocumentsEditAction => 'Edit';

  @override
  String get taskDocumentsEmpty =>
      'Notes, specs, letters: write one yourself or have it written.';

  @override
  String get taskDocumentsGone => 'This document was deleted.';

  @override
  String get taskDocumentsHistory => 'Versions';

  @override
  String get taskDocumentsModelUnknown => 'a model that was not recorded';

  @override
  String get taskDocumentsMore => 'More';

  @override
  String get taskDocumentsNew => 'New document';

  @override
  String get taskDocumentsNoText => 'No text yet';

  @override
  String get taskDocumentsRestored => 'Version restored';

  @override
  String get taskDocumentsRestoredByYou => 'Restored by you';

  @override
  String get taskDocumentsRestoreStale =>
      'A newer version arrived meanwhile. Look at it, then restore again.';

  @override
  String get taskDocumentsStale =>
      'This document changed while you were editing. Save again to keep your text; the other version stays in Versions.';

  @override
  String get taskDocumentsTextHint => 'Start writing';

  @override
  String get taskDocumentsTextLabel => 'Text';

  @override
  String get taskDocumentsTextUnavailable =>
      'The text isn’t available on this device yet';

  @override
  String get taskDocumentsTitle => 'Documents';

  @override
  String get taskDocumentsTitleLabel => 'Title';

  @override
  String get taskDocumentsUntitled => 'Untitled';

  @override
  String taskDocumentsVersion(int number) {
    return 'v$number';
  }

  @override
  String get taskDocumentsWrittenByAgent => 'Written by the agent';

  @override
  String taskDocumentsWrittenByModel(String model) {
    return 'Written by $model';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModel(
    String model,
    String changer,
  ) {
    return 'Written by $model, changed by $changer';
  }

  @override
  String taskDocumentsWrittenByModelChangedByModelAndYou(
    String model,
    String changer,
  ) {
    return 'Written by $model, changed by $changer and you';
  }

  @override
  String taskDocumentsWrittenByModelEditedByYou(String model) {
    return 'Written by $model, edited by you';
  }

  @override
  String get taskDocumentsWrittenByYou => 'Written by you';

  @override
  String taskDocumentsWrittenByYouChangedByModel(String model) {
    return 'Written by you, changed by $model';
  }

  @override
  String get taskDueDateLabel => 'Due date';

  @override
  String taskDueDateWithDate(String date) {
    return 'Due: $date';
  }

  @override
  String taskDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Due in $_temp0';
  }

  @override
  String get taskDueToday => 'Due today';

  @override
  String get taskDueTomorrow => 'Due tomorrow';

  @override
  String get taskDueYesterday => 'Due yesterday';

  @override
  String get taskEditTitleLabel => 'Edit task title';

  @override
  String get taskEstimateLabel => 'Estimate:';

  @override
  String get taskEstimateModalTitle => 'Estimate';

  @override
  String taskEstimateProgressLabel(String tracked, String estimate) {
    return '$tracked of $estimate';
  }

  @override
  String get taskEstimateQuickPickHint => 'Tap to save and close';

  @override
  String taskEstimateQuickPickSemanticsLabel(String duration) {
    return 'Set estimate to $duration';
  }

  @override
  String taskEstimateTooltip(String tracked, String estimate) {
    return 'Time tracked: $tracked of $estimate estimated';
  }

  @override
  String get taskFirstRunAddChecklist => 'Add a checklist';

  @override
  String get taskFirstRunAddChecklistHint => 'Adds a list of checkable steps.';

  @override
  String get taskFirstRunAssignAgent => 'Assign an agent';

  @override
  String get taskFirstRunRecordAudio => 'Record a voice note';

  @override
  String get taskFirstRunRecordAudioHint =>
      'Opens the recorder without starting to record.';

  @override
  String get taskFirstRunWriteNote => 'Write a note';

  @override
  String get taskFirstRunWriteNoteHint =>
      'Adds a linked note for details and thoughts.';

  @override
  String get taskGoalsPickerTitle => 'Goals this task is for';

  @override
  String get taskGoalsSaveFailed => 'Could not update the goals of this task.';

  @override
  String get taskHistoryTitle => 'History';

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
  String get taskLabelsShowFewer => 'Show fewer';

  @override
  String get taskLanguageArabic => 'Arabic';

  @override
  String get taskLanguageBengali => 'Bengali';

  @override
  String get taskLanguageBulgarian => 'Bulgarian';

  @override
  String get taskLanguageCatalan => 'Catalan';

  @override
  String get taskLanguageChinese => 'Chinese';

  @override
  String get taskLanguageCroatian => 'Croatian';

  @override
  String get taskLanguageCzech => 'Czech';

  @override
  String get taskLanguageDanish => 'Danish';

  @override
  String get taskLanguageDutch => 'Dutch';

  @override
  String get taskLanguageEnglish => 'English';

  @override
  String get taskLanguageEstonian => 'Estonian';

  @override
  String get taskLanguageFinnish => 'Finnish';

  @override
  String get taskLanguageFrench => 'French';

  @override
  String get taskLanguageGerman => 'German';

  @override
  String get taskLanguageGreek => 'Greek';

  @override
  String get taskLanguageHebrew => 'Hebrew';

  @override
  String get taskLanguageHindi => 'Hindi';

  @override
  String get taskLanguageHungarian => 'Hungarian';

  @override
  String get taskLanguageIgbo => 'Igbo';

  @override
  String get taskLanguageIndonesian => 'Indonesian';

  @override
  String get taskLanguageItalian => 'Italian';

  @override
  String get taskLanguageJapanese => 'Japanese';

  @override
  String get taskLanguageKorean => 'Korean';

  @override
  String get taskLanguageLabel => 'Language';

  @override
  String get taskLanguageLatvian => 'Latvian';

  @override
  String get taskLanguageLithuanian => 'Lithuanian';

  @override
  String get taskLanguageNigerianPidgin => 'Nigerian Pidgin';

  @override
  String get taskLanguageNorwegian => 'Norwegian';

  @override
  String get taskLanguagePolish => 'Polish';

  @override
  String get taskLanguagePortuguese => 'Portuguese';

  @override
  String get taskLanguageRomanian => 'Romanian';

  @override
  String get taskLanguageRussian => 'Russian';

  @override
  String get taskLanguageSelectedLabel => 'Currently selected';

  @override
  String get taskLanguageSerbian => 'Serbian';

  @override
  String get taskLanguageSetAction => 'Set language';

  @override
  String get taskLanguageSlovak => 'Slovak';

  @override
  String get taskLanguageSlovenian => 'Slovenian';

  @override
  String get taskLanguageSpanish => 'Spanish';

  @override
  String get taskLanguageSwahili => 'Swahili';

  @override
  String get taskLanguageSwedish => 'Swedish';

  @override
  String get taskLanguageThai => 'Thai';

  @override
  String get taskLanguageTurkish => 'Turkish';

  @override
  String get taskLanguageTwi => 'Twi';

  @override
  String get taskLanguageUkrainian => 'Ukrainian';

  @override
  String get taskLanguageVietnamese => 'Vietnamese';

  @override
  String get taskLanguageYoruba => 'Yoruba';

  @override
  String get taskMetaAiSpendLabel => 'AI spend';

  @override
  String get taskMetaDetailsButton => 'Details';

  @override
  String get taskMetaDueDateLabel => 'Due date';

  @override
  String get taskMetaEstimateLabel => 'Estimate';

  @override
  String get taskMetaGoalsLabel => 'Goals';

  @override
  String get taskMetaLabelsLabel => 'Labels';

  @override
  String get taskMetaPeopleLabel => 'People';

  @override
  String get taskMetaPriorityLabel => 'Priority';

  @override
  String get taskMetaSheetTitle => 'Task details';

  @override
  String get taskMetaValueNotSet => 'Not set';

  @override
  String get taskNoDueDateLabel => 'No due date';

  @override
  String get taskNoEstimateLabel => 'No estimate';

  @override
  String taskOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Overdue by $_temp0';
  }

  @override
  String taskPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get taskPeoplePickerTitle => 'People on this task';

  @override
  String get taskPeopleSaveFailed =>
      'Could not update the people on this task.';

  @override
  String get taskPreviewNoSummary => 'No summary yet.';

  @override
  String get taskPreviewOpenTask => 'Open task';

  @override
  String get taskPriorityHigh => 'High';

  @override
  String get taskPriorityLow => 'Low';

  @override
  String get taskPriorityMedium => 'Medium';

  @override
  String taskPriorityTooltip(String priority) {
    return 'Priority: $priority';
  }

  @override
  String get taskPriorityUrgent => 'Urgent';

  @override
  String get tasksAddLabelButton => 'Add label';

  @override
  String get tasksAgentFilterAll => 'All';

  @override
  String get tasksAgentFilterHasAgent => 'Has agent';

  @override
  String get tasksAgentFilterNoAgent => 'No agent';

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
  String get tasksDueViewDueToday => 'Due today';

  @override
  String get tasksDueViewOverdue => 'Overdue';

  @override
  String get tasksDueViewsSemantics => 'Due date views';

  @override
  String get tasksEmptyClearFilters => 'Clear filters';

  @override
  String get tasksEmptyClearSearch => 'Clear search';

  @override
  String get tasksEmptyFilterMiss => 'No tasks match these filters';

  @override
  String get tasksEmptyNoOpenTasks => 'No open tasks';

  @override
  String tasksEmptySearchMiss(String query) {
    return 'Nothing matches “$query”';
  }

  @override
  String get taskSetCategoryLabel => 'Set category';

  @override
  String get taskSetDueDateLabel => 'Set due date';

  @override
  String get taskSetEstimateLabel => 'Add estimate';

  @override
  String get tasksFilterApplyTitle => 'Apply filter';

  @override
  String get tasksFilterClearAll => 'Clear all';

  @override
  String get tasksFilterIgnoredBySearch => 'Search looks past this filter';

  @override
  String get tasksFilterTitle => 'Filter tasks';

  @override
  String get taskShowcaseAudio => 'Audio';

  @override
  String taskShowcaseCompletedCount(int completed, int total) {
    return '$completed / $total done';
  }

  @override
  String taskShowcaseDueDate(String date) {
    return 'Due: $date';
  }

  @override
  String get taskShowcaseJumpToSection => 'Jump to section';

  @override
  String get taskShowcaseLinked => 'Linked';

  @override
  String get taskShowcaseNoResults => 'No tasks match your search.';

  @override
  String get taskShowcaseReadMore => 'Read more';

  @override
  String taskShowcaseRecordingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recordings',
      one: '1 recording',
    );
    return '$_temp0';
  }

  @override
  String taskShowcaseTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get taskShowcaseTaskDescription => 'Task description';

  @override
  String get taskShowcaseTimeTracker => 'Time Tracker';

  @override
  String get taskShowcaseTodo => 'Todo';

  @override
  String get taskShowcaseTodos => 'Todos';

  @override
  String get tasksLabelFilterAll => 'All';

  @override
  String get tasksLabelFilterTitle => 'Label';

  @override
  String get tasksLabelFilterUnlabeled => 'Unlabeled';

  @override
  String get tasksLabelsDialogClose => 'Close';

  @override
  String get tasksLabelsSheetApply => 'Apply';

  @override
  String get tasksLabelsSheetSearchHint => 'Search labels…';

  @override
  String get tasksLabelsUpdateFailed => 'Failed to update labels';

  @override
  String get tasksListCompactModeTooltip => 'Compact list';

  @override
  String get tasksListExpandedModeTooltip => 'Detailed list';

  @override
  String get tasksListLoadFailed => 'Couldn\'t load your tasks';

  @override
  String get tasksListRetry => 'Try again';

  @override
  String get tasksPriorityFilterAll => 'All';

  @override
  String get tasksPriorityFilterTitle => 'Priority';

  @override
  String get tasksPriorityP0Description => 'Urgent (ASAP)';

  @override
  String get tasksPriorityP1Description => 'High (Soon)';

  @override
  String get tasksPriorityP2Description => 'Medium (Default)';

  @override
  String get tasksPriorityP3Description => 'Low (Whenever)';

  @override
  String get tasksPriorityPickerTitle => 'Select priority';

  @override
  String get tasksQuickFilterUnassignedLabel => 'Unassigned';

  @override
  String get tasksSavedFilterDeleteConfirmTooltip => 'Tap again to delete';

  @override
  String get tasksSavedFilterDeleteTooltip => 'Delete saved filter';

  @override
  String get tasksSavedFilterDragHandleSemantics => 'Drag to reorder';

  @override
  String get tasksSavedFilterDueTodayMarker => 'Has tasks due today';

  @override
  String get tasksSavedFilterOverdueMarker => 'Has overdue tasks';

  @override
  String get tasksSavedFilterRenameSemantics => 'Rename saved filter';

  @override
  String get tasksSavedFiltersAllShort => 'All';

  @override
  String get tasksSavedFiltersAllTasks => 'All tasks';

  @override
  String get tasksSavedFiltersCustom => 'Custom';

  @override
  String get tasksSavedFiltersDeleteConfirmAction => 'Delete';

  @override
  String tasksSavedFiltersDeleteConfirmMessage(String name) {
    return 'Delete the saved filter \'$name\'? This can\'t be undone.';
  }

  @override
  String tasksSavedFiltersDeleteConfirmNamed(String name) {
    return 'Confirm delete $name';
  }

  @override
  String tasksSavedFiltersDeleteNamed(String name) {
    return 'Delete $name';
  }

  @override
  String get tasksSavedFiltersDone => 'Done';

  @override
  String get tasksSavedFiltersEdit => 'Edit';

  @override
  String get tasksSavedFiltersFilterNameLabel => 'Filter name';

  @override
  String get tasksSavedFiltersGroupSemantics => 'Task filters';

  @override
  String get tasksSavedFiltersManageTooltip => 'Manage task filters';

  @override
  String tasksSavedFiltersPinNamed(String name) {
    return 'Pin $name';
  }

  @override
  String get tasksSavedFiltersPinnedOnly => 'Pinned only';

  @override
  String get tasksSavedFiltersPinnedOnlyEmpty =>
      'No pinned filters yet. Turn off Pinned only and pin the filters you want to keep in view.';

  @override
  String get tasksSavedFiltersRailButton => 'Views';

  @override
  String tasksSavedFiltersRenameNamed(String name) {
    return 'Rename $name';
  }

  @override
  String get tasksSavedFiltersReorderHelper =>
      'Drag to set the order. The first five filters appear in the sidebar.';

  @override
  String get tasksSavedFiltersReorderHelperPinned =>
      'Drag to set the order. Pinned filters appear in the sidebar.';

  @override
  String get tasksSavedFiltersSaveAsNewButtonLabel => 'Save as new…';

  @override
  String get tasksSavedFiltersSaveAsNewDescription =>
      'Keep the existing filter unchanged and create a separate one.';

  @override
  String get tasksSavedFiltersSaveAsNewTitle => 'Save as a new filter';

  @override
  String get tasksSavedFiltersSaveButtonLabel => 'Save filter…';

  @override
  String get tasksSavedFiltersSaveChoiceIntro =>
      'Choose whether to update the saved filter or create a separate one.';

  @override
  String get tasksSavedFiltersSaveChoiceTitle => 'Save filter';

  @override
  String get tasksSavedFiltersSaveError =>
      'Couldn\'t save this filter. Try again.';

  @override
  String get tasksSavedFiltersSavePageHelper =>
      'Give this filter a short name. You can reorder it later in Task filters.';

  @override
  String get tasksSavedFiltersSavePopupCancel => 'Cancel';

  @override
  String get tasksSavedFiltersSavePopupHint => 'e.g. Blocked or on hold';

  @override
  String get tasksSavedFiltersSavePopupSave => 'Save';

  @override
  String get tasksSavedFiltersSavePopupTitle => 'Name this filter';

  @override
  String get tasksSavedFiltersSheetTitle => 'Task filters';

  @override
  String get tasksSavedFiltersShowLess => 'Show fewer';

  @override
  String tasksSavedFiltersShowMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more saved filters',
      one: '1 more saved filter',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String tasksSavedFiltersUnpinNamed(String name) {
    return 'Unpin $name';
  }

  @override
  String get tasksSavedFiltersUpdateButtonLabel => 'Update filter';

  @override
  String get tasksSavedFiltersUpdateExistingDescription =>
      'Replace its saved criteria with the current filter configuration.';

  @override
  String get tasksSavedFiltersUpdateExistingTitle => 'Update existing filter';

  @override
  String get tasksSavedFilterToastDeleted => 'Filter deleted';

  @override
  String tasksSavedFilterToastSaved(String name) {
    return 'Saved \'$name\'';
  }

  @override
  String tasksSavedFilterToastUpdated(String name) {
    return 'Updated \'$name\'';
  }

  @override
  String get tasksSearchNoLinkedTasks =>
      'No linked tasks found for this pull request.';

  @override
  String get tasksSearchResultsSection => 'Results';

  @override
  String get tasksShowCreationDate => 'Show creation date on cards';

  @override
  String get tasksShowDueDate => 'Show due date on cards';

  @override
  String get tasksSortByCreationDate => 'Created';

  @override
  String get tasksSortByDueDate => 'Due date';

  @override
  String get tasksSortByLabel => 'Sort by';

  @override
  String get tasksSortByPriority => 'Priority';

  @override
  String get taskStatusAll => 'All';

  @override
  String get taskStatusBlocked => 'Blocked';

  @override
  String get taskStatusDone => 'Done';

  @override
  String get taskStatusGroomed => 'Groomed';

  @override
  String get taskStatusInProgress => 'In progress';

  @override
  String get taskStatusLabel => 'Status:';

  @override
  String get taskStatusOnHold => 'On Hold';

  @override
  String get taskStatusOpen => 'Open';

  @override
  String get taskStatusRejected => 'Rejected';

  @override
  String get taskTitleEmpty => 'No title';

  @override
  String get taskTitlePrompt => 'Name this task';

  @override
  String get taskUntitled => '(untitled)';

  @override
  String get thinkingDisclosureCopied => 'Reasoning copied';

  @override
  String get thinkingDisclosureCopy => 'Copy reasoning';

  @override
  String get thinkingDisclosureHide => 'Hide reasoning';

  @override
  String get thinkingDisclosureShow => 'Show reasoning';

  @override
  String get thinkingDisclosureStateCollapsed => 'collapsed';

  @override
  String get thinkingDisclosureStateExpanded => 'expanded';

  @override
  String get timeEntryItemEnd => 'End';

  @override
  String get timeEntryItemRunning => 'Running';

  @override
  String get timeEntryItemStart => 'Start';

  @override
  String get timelineDayToday => 'Today';

  @override
  String get timelineDayYesterday => 'Yesterday';

  @override
  String get timelineLoadOlder => 'Load older';

  @override
  String get timelineRetryTranscription => 'Retry';

  @override
  String get timelineShowLess => 'Show less';

  @override
  String get timelineShowMore => 'Show more';

  @override
  String get timelineTranscribing => 'Transcribing…';

  @override
  String get timelineTranscriptionFailed => 'Transcription failed';

  @override
  String get timelineTranscriptMissing => 'Not transcribed';

  @override
  String timeTunnelAddToEvent(String title) {
    return 'Add to $title';
  }

  @override
  String timeTunnelAfter(String memory) {
    return 'After: $memory';
  }

  @override
  String get timeTunnelAllMonths => 'All months';

  @override
  String get timeTunnelAllOfDay => 'All of that day';

  @override
  String timeTunnelAround(String title) {
    return 'Around $title';
  }

  @override
  String get timeTunnelBackToToday => 'Back to today';

  @override
  String timeTunnelBefore(String memory) {
    return 'Before: $memory';
  }

  @override
  String get timeTunnelBegins => 'Where it begins';

  @override
  String get timeTunnelBiographer => 'Biographer';

  @override
  String get timeTunnelBiographerBusy => 'One moment…';

  @override
  String get timeTunnelBiographerChanged =>
      'Something changed in the meantime. Try again.';

  @override
  String get timeTunnelBiographerEmpty => 'What should be different?';

  @override
  String get timeTunnelBiographerHint => 'Say it in your own words';

  @override
  String get timeTunnelBiographerNoModel =>
      'There is no AI model to use yet. Choose a default profile in the settings, or write it yourself.';

  @override
  String get timeTunnelBiographerReady => 'This is how it could read.';

  @override
  String get timeTunnelBiographerShorter => 'Make it shorter';

  @override
  String timeTunnelBiographerTitle(String month) {
    return 'About $month';
  }

  @override
  String get timeTunnelBiographerWriteNow => 'Write it now';

  @override
  String timeTunnelChapter(String month) {
    return 'Your $month';
  }

  @override
  String timeTunnelChapterChangedSince(String date) {
    return 'Confirmed on $date, changed since';
  }

  @override
  String get timeTunnelChapterConfirm => 'Confirm';

  @override
  String timeTunnelChapterConfirmedOn(String date) {
    return 'Confirmed on $date';
  }

  @override
  String get timeTunnelChapterDeleteMessage =>
      'The text and its earlier versions are removed on every device. Your notes and the conversation stay.';

  @override
  String get timeTunnelChapterDeleteTitle => 'Delete this text?';

  @override
  String get timeTunnelChapterEdit => 'Edit the text';

  @override
  String get timeTunnelChapterGoOn => 'Go on talking';

  @override
  String timeTunnelChapterOffer(String month) {
    return 'What was $month like for you? Tell me about it, and I\'ll help you put it into a few sentences.';
  }

  @override
  String get timeTunnelChapterTalk => 'Talk about it';

  @override
  String get timeTunnelChooseQuote => 'Choose a passage';

  @override
  String get timeTunnelChooseQuoteHint => 'Tap the words worth hearing again.';

  @override
  String timeTunnelChooseSpan(String shown) {
    return '$shown, choose what to fly through';
  }

  @override
  String get timeTunnelEmpty =>
      'This year is still open dark space. Events you record, time you log on a project and check-ins with people will light it up.';

  @override
  String get timeTunnelEventAround => 'Everything around it';

  @override
  String get timeTunnelEverything => 'Everything';

  @override
  String timeTunnelFirstEntry(String date) {
    return 'First entry, $date';
  }

  @override
  String get timeTunnelFlight => 'Flight';

  @override
  String get timeTunnelFlyThrough => 'Fly through';

  @override
  String timeTunnelFlyThroughMonth(String month) {
    return 'Fly through $month';
  }

  @override
  String timeTunnelGoalAverage(String goal, String value) {
    return '$goal: avg. $value';
  }

  @override
  String timeTunnelGoalPerDay(String goal, String value) {
    return '$goal: avg. $value a day';
  }

  @override
  String timeTunnelGoalPerWeek(String goal, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times that week',
      one: 'once that week',
    );
    return '$goal: $_temp0';
  }

  @override
  String get timeTunnelGoTo => 'Go to';

  @override
  String timeTunnelGoToYear(String year) {
    return 'Go to $year';
  }

  @override
  String get timeTunnelKeepQuiet => 'Keep this quiet';

  @override
  String timeTunnelLightHint(String goal) {
    return '$goal: warmer in its good weeks';
  }

  @override
  String get timeTunnelLightTitle => 'What lights the year';

  @override
  String get timeTunnelLoadError =>
      'The year could not be read on this device.';

  @override
  String get timeTunnelMakeEvent => 'Make it an event';

  @override
  String get timeTunnelMattered => 'This one mattered';

  @override
  String timeTunnelMemories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count memories',
      one: 'One memory',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelMonthBannerCta => 'Look back';

  @override
  String timeTunnelMonthBannerHeadline(String month) {
    return 'Your $month is ready.';
  }

  @override
  String timeTunnelMonthBannerSemanticLabel(String month) {
    return 'Banner about your $month';
  }

  @override
  String get timeTunnelMonthEmpty => 'No memories';

  @override
  String get timeTunnelMonthNoteFailed =>
      'The note could not be saved. Your words are still here.';

  @override
  String timeTunnelMonthNoteHint(String month) {
    return 'How was $month?';
  }

  @override
  String get timeTunnelMonthNotes => 'Your notes';

  @override
  String get timeTunnelMonthOthers => 'Also this month';

  @override
  String get timeTunnelMonths => 'Months';

  @override
  String get timeTunnelMonthTime => 'Where the time went';

  @override
  String get timeTunnelNewerMemory => 'Newer memory';

  @override
  String get timeTunnelNextMemory => 'Next memory';

  @override
  String get timeTunnelNothingTracked => 'No time tracked';

  @override
  String get timeTunnelOlderMemory => 'Older memory';

  @override
  String get timeTunnelOpenCheckIn => 'Open check-in';

  @override
  String get timeTunnelOpenDay => 'Open day';

  @override
  String get timeTunnelOpenEvent => 'Open event';

  @override
  String get timeTunnelOpenPerson => 'Open person';

  @override
  String get timeTunnelOpenProject => 'Open project';

  @override
  String get timeTunnelOpenReport => 'Open the report';

  @override
  String get timeTunnelOurTime => 'Our time';

  @override
  String get timeTunnelOwnWords => 'In your own words';

  @override
  String get timeTunnelPicturedPosts => 'Only posts with photos or videos';

  @override
  String get timeTunnelPlay => 'Play my year';

  @override
  String get timeTunnelPlayRecording => 'Play the whole recording';

  @override
  String get timeTunnelQuieted =>
      'Kept quiet. It stays a point of light until you tap it.';

  @override
  String get timeTunnelQuietMemory => 'Quiet memory';

  @override
  String timeTunnelRailLabel(String year) {
    return 'Memories of $year';
  }

  @override
  String get timeTunnelRemoveQuote => 'Remove this quote';

  @override
  String get timeTunnelReport => 'Report';

  @override
  String get timeTunnelShowEverything => 'Show everything';

  @override
  String get timeTunnelShowIn => 'Show in time tunnel';

  @override
  String get timeTunnelShowPosts => 'Show social media posts';

  @override
  String get timeTunnelShowQuiet => 'Show quiet memories';

  @override
  String get timeTunnelShowQuietHint => 'Until you leave the tunnel';

  @override
  String get timeTunnelShowThatWeek => 'Show all of that week';

  @override
  String get timeTunnelShowTime => 'Show tracked time';

  @override
  String get timeTunnelShowTimeHint =>
      'The hours of each week, with the memories';

  @override
  String timeTunnelStepsPerDay(String steps) {
    return 'Avg. $steps steps a day';
  }

  @override
  String timeTunnelSummaryProjectDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Project, $count days',
      one: 'Project, one day',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryProjectWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Project, $count weeks',
      one: 'Project, one week',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trip, $count days',
      one: 'Trip, one day',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelSummaryTripWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trip, $count weeks',
      one: 'Trip, one week',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelThatWeek => 'That week';

  @override
  String get timeTunnelThisWeek => 'This week';

  @override
  String get timeTunnelTick => 'Light tick';

  @override
  String get timeTunnelTickHint => 'A short tap for each memory you pass';

  @override
  String get timeTunnelTitle => 'Time tunnel';

  @override
  String get timeTunnelTogetherToday => 'The two of you, today';

  @override
  String timeTunnelTracked(String time) {
    return '$time tracked';
  }

  @override
  String get timeTunnelTrailAll => 'All';

  @override
  String get timeTunnelViewOptions => 'View options';

  @override
  String timeTunnelWeeksBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks back',
      one: 'One week back',
    );
    return '$_temp0';
  }

  @override
  String timeTunnelWith(String name) {
    return 'With $name';
  }

  @override
  String timeTunnelYearsBack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years back',
      one: 'One year back',
    );
    return '$_temp0';
  }

  @override
  String get timeTunnelYourDay => 'Your day';

  @override
  String tinyAsrModelSize(String size) {
    return '$size MB';
  }

  @override
  String get tinyAsrProviderDescription =>
      'Transcribe speech on this device without a server. Download the languages you speak, then select one in your inference profile.';

  @override
  String get tinyAsrSearchHint => 'Search languages';

  @override
  String get transcriptCorrectionNotSaved =>
      'Your answer could not be saved. Try again.';

  @override
  String transcriptCorrectionSemantics(String heard, String term) {
    return '$heard, suggested correction: $term';
  }

  @override
  String get transcriptCorrectionsHint =>
      'Your words stay as they are until you accept a correction.';

  @override
  String get transcriptCorrectionsHintSummaryWaits =>
      'Your words stay as they are until you accept a correction. The summary waits for your answer.';

  @override
  String transcriptCorrectionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Did I hear these right?',
      one: 'Did I hear this right?',
    );
    return '$_temp0';
  }

  @override
  String transcriptLanguageLabel(String language) {
    return 'Language: $language';
  }

  @override
  String transcriptModelLabel(String provider, String model) {
    return 'Model: $provider, $model';
  }

  @override
  String ttsModelDownloadConfirm(String size) {
    return 'Download ($size)';
  }

  @override
  String ttsModelDownloadMessage(String size) {
    return 'Reading aloud runs on this device and needs a one-time $size download of the voice model. Wi-Fi is recommended.';
  }

  @override
  String get ttsModelDownloadTitle => 'Download the voice model?';

  @override
  String unifiedGoalsArchivedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Archived goals · $count',
      one: 'Archived goal · 1',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsEmptyInvitation =>
      'Tell your coach what you want this year. It becomes a goal with one first step.';

  @override
  String get unifiedGoalStatusAchieved => 'Goal reached';

  @override
  String get unifiedGoalStatusAtRisk => 'At risk';

  @override
  String get unifiedGoalStatusRecovering => 'Getting back on pace';

  @override
  String unifiedGoalSummaryAllOnTrack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count habits on track — nothing needed today.',
      one: 'Your habit is on track — nothing needed today.',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalSummaryNoData =>
      'Nothing recorded yet. Record a habit or add something to track.';

  @override
  String unifiedGoalSummaryPartial(int onTrack, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$onTrack of $total habits on track',
      one: '$onTrack of 1 habit on track',
    );
    return '$_temp0';
  }

  @override
  String get unifiedGoalsUngroupedHabitsHeader => 'Not in a goal';

  @override
  String get unlinkButton => 'Unlink';

  @override
  String unlinkTaskConfirmNamed(String title) {
    return 'Unlink “$title”? The task itself is not deleted.';
  }

  @override
  String get unlinkTaskFailedMessage =>
      'Couldn\'t unlink the task. Please try again.';

  @override
  String get unlinkTaskTitle => 'Unlink Task';

  @override
  String get videoCannotPlay => 'This video can\'t be played.';

  @override
  String get videoExitFullScreen => 'Exit full screen';

  @override
  String get videoFullScreen => 'Full screen';

  @override
  String get videoNotOnThisDevice =>
      'This video isn\'t on this device yet. One that is too large for your sync server stays on the device it was added on.';

  @override
  String get videoPause => 'Pause video';

  @override
  String get videoPlay => 'Play video';

  @override
  String get videoStaysOnThisDevice =>
      'Too large for your sync server, so this video stays on this device.';

  @override
  String get videoTimeline => 'Video timeline';

  @override
  String get viewMenuTitle => 'View';

  @override
  String get viewMenuZoomIn => 'Zoom In';

  @override
  String get viewMenuZoomOut => 'Zoom Out';

  @override
  String get viewMenuZoomReset => 'Actual Size';

  @override
  String get voiceAutoSend => 'Send when I finish speaking';

  @override
  String get voiceNoteInboxDismiss => 'Keep as note';

  @override
  String get voiceNoteInboxKept => 'Taken off this list';

  @override
  String get voiceNoteInboxKeptDescription =>
      'The recording is still in your logbook.';

  @override
  String get voiceNoteInboxMakeTask => 'Make it a task';

  @override
  String get voiceNoteInboxMakeTaskFailed => 'Couldn\'t make the task';

  @override
  String get voiceNoteInboxMakeTaskFailedDescription =>
      'The voice note is still here.';

  @override
  String get voiceNoteInboxTitle => 'Voice notes without a task';

  @override
  String get voiceNoteInboxUntitled => 'Not transcribed yet';

  @override
  String get whatsNewBadgeNew => 'NEW';

  @override
  String get whatsNewDoneButton => 'Done';

  @override
  String get whatsNewSkipButton => 'Skip';

  @override
  String get yearInSpaceTitle => 'Year in space';

  @override
  String get yearInSpaceUnavailable =>
      'The year in space needs 3D graphics, which did not start on this device.';
}

/// The translations for English, as used in the United Kingdom (`en_GB`).
class AppLocalizationsEnGb extends AppLocalizationsEn {
  AppLocalizationsEnGb() : super('en_GB');

  @override
  String get agentControlsReanalyzeButton => 'Re-analyse';

  @override
  String get agentsPageEmpty =>
      'No goal agents yet. Create one and it will quietly watch your progress.';

  @override
  String agentSummaryBackfillAudioSummary(Object date) {
    return 'Summarise the recording from $date in task context';
  }

  @override
  String agentSummaryBackfillAudioSummaryEvent(Object date) {
    return 'Summarise the recording from $date in event context';
  }

  @override
  String get aiRunningAnalyzingImage => 'Analysing image';

  @override
  String get aiRunningSummarizingRecording => 'Summarising recording';

  @override
  String get aiSetupWizardCreatesOptimized =>
      'Creates optimised models, prompts, and a test category';

  @override
  String get categoryAutomaticInferenceDescription =>
      'Transcribe new audio, analyse new images, summarise pull requests and describe documents you edit in this category automatically';

  @override
  String get categoryCreationError =>
      'Failed to create category. Please try again.';

  @override
  String get categoryDeleteConfirmation =>
      'This action cannot be undone. All entries in this category will remain but will no longer be categorised.';

  @override
  String get categoryFavoriteDescription => 'Mark this category as a favourite';

  @override
  String get colorLabel => 'Colour';

  @override
  String get companionCardCustomize => 'Customise';

  @override
  String get companionSettingsCharacterDescription =>
      'Who keeps you company. Each has their own outfits; skin, hair colour and sass stay as you set them.';

  @override
  String get companionSettingsEyeColourGrey => 'Grey';

  @override
  String get companionSettingsEyeColourLabel => 'Eye colour';

  @override
  String get companionSettingsHairColourGrey => 'Grey';

  @override
  String get companionSettingsHairColourLabel => 'Hair colour';

  @override
  String get configFlagEnableAiStreaming =>
      'Enable AI streaming for task actions';

  @override
  String get configFlagEnableAiStreamingDescription =>
      'Stream AI responses for task-related actions. Turn off to buffer responses and keep the UI smoother.';

  @override
  String get configFlagEnableDashboardsPage => 'Enable Dashboards page';

  @override
  String get configFlagEnableDashboardsPageDescription =>
      'Show the Dashboards page in the main navigation. View your data and insights in customisable dashboards.';

  @override
  String get configFlagEnableHabitsPage => 'Enable Habits page';

  @override
  String get configFlagEnableLogging => 'Enable logging';

  @override
  String get configFlagEnableMatrix => 'Enable Matrix sync';

  @override
  String get configFlagRecordLocationDescription =>
      'Automatically record your location with new entries. This helps with location-based organisation and search.';

  @override
  String get configFlagResendAttachments => 'Resend attachments';

  @override
  String get configFlagResendAttachmentsDescription =>
      'Enable this to automatically resend failed attachment uploads when the connection is restored.';

  @override
  String get conflictsResolved => 'Resolved';

  @override
  String get conflictsUnresolved => 'Unresolved';

  @override
  String get createCategoryTitle => 'Create category';

  @override
  String get createEntryLabel => 'Create new entry';

  @override
  String get createEntryTitle => 'Add';

  @override
  String get customColor => 'Custom Colour';

  @override
  String get dashboardActiveLabel => 'Active';

  @override
  String get dashboardAddChartsTitle => 'Charts';

  @override
  String get dashboardAddHabitButton => 'Habit Charts';

  @override
  String get dashboardAddHabitTitle => 'Habit Charts';

  @override
  String get dashboardAddHealthButton => 'Health Charts';

  @override
  String get dashboardAddHealthTitle => 'Health Charts';

  @override
  String get dashboardAddMeasurementButton => 'Measurement Charts';

  @override
  String get dashboardAddSurveyButton => 'Survey Charts';

  @override
  String get dashboardAddSurveyTitle => 'Survey Charts';

  @override
  String get dashboardAddWorkoutButton => 'Workout Charts';

  @override
  String get dashboardAddWorkoutTitle => 'Workout Charts';

  @override
  String get dashboardAggregationLabel => 'Aggregation Type:';

  @override
  String get dashboardCategoryLabel => 'Category';

  @override
  String get dashboardCopyHint => 'Save & Copy dashboard config';

  @override
  String get dashboardDeleteHint => 'Delete dashboard';

  @override
  String get dashboardDeleteQuestion => 'Do you want to delete this dashboard?';

  @override
  String get dashboardDescriptionLabel => 'Description (optional)';

  @override
  String get dashboardNameLabel => 'Dashboard name';

  @override
  String get dashboardNotFound => 'Dashboard not found';

  @override
  String get dashboardPrivateLabel => 'Private';

  @override
  String dayMarkLegendJudged(String verdict) {
    return 'judged $verdict';
  }

  @override
  String get documentSkillCustomizedBadge => 'Customised';

  @override
  String get doneButton => 'Done';

  @override
  String get editMenuTitle => 'Edit';

  @override
  String get editorPlaceholder => 'Enter notes…';

  @override
  String get entryActions => 'Actions';

  @override
  String get entryLabelsActionSubtitle =>
      'Assign labels to organise this entry';

  @override
  String get entryTypeLabelChecklistItem => 'To Do';

  @override
  String get eventNameLabel => 'Event:';

  @override
  String get eventsAutomaticInferenceNoProfile =>
      'This event\'s category has no AI profile that analyses photos or transcribes voice memos automatically, so its photos and voice memos aren\'t processed on their own.';

  @override
  String get eventsAutomaticInferenceOff =>
      'Automatic inference is off for this event\'s category, so its photos won\'t be analysed and its voice memos won\'t be transcribed on their own.';

  @override
  String get favoriteLabel => 'Favourite';

  @override
  String get fileMenuNewEllipsis => 'New ...';

  @override
  String get fileMenuNewEntry => 'New Entry';

  @override
  String get fileMenuNewScreenshot => 'Screenshot';

  @override
  String get fileMenuNewTask => 'Task';

  @override
  String get fileMenuTitle => 'File';

  @override
  String get frontChatEmpty =>
      'Ask about a task, a goal, a project or a person, or tell what happened. The right agent answers, and nothing is filed until you tap.';

  @override
  String get frontDoorInboxInstead => 'Where should this go instead?';

  @override
  String get frontDoorLeaveIt => 'Leave it, nothing is made';

  @override
  String get frontDoorLeft => 'Left here in the thread';

  @override
  String get frontDoorNewProject => 'New project…';

  @override
  String get frontDoorNotThis => 'Somewhere else';

  @override
  String get frontDoorStartGoal => 'Start a goal…';

  @override
  String get githubNoSummaryYet => 'Not summarised yet.';

  @override
  String get githubSummarize => 'Summarise';

  @override
  String get githubSummarizeAgain => 'Summarise again';

  @override
  String get githubSummaryAutomaticOff =>
      'Automatic summaries are off for this task\'s category. Tap Summarise to write one.';

  @override
  String goalAttainmentLabel(int percent) {
    return '$percent% of target';
  }

  @override
  String goalBannerSemanticLabel(String goalTitle) {
    return 'Goal banner for $goalTitle';
  }

  @override
  String get goalCreateFailed => 'Saving the goal failed — please try again.';

  @override
  String get goalCreateHabitCountLabel => 'Times per week (each habit)';

  @override
  String get goalCreateHabitsLabel => 'Habits to watch';

  @override
  String get goalCreateNameLabel => 'Name';

  @override
  String get goalCreateStatementLabel => 'Goal statement';

  @override
  String get goalCreateStepsTargetLabel => 'Average steps per day';

  @override
  String get goalCreateTypeHabits => 'Habit routine';

  @override
  String get goalCreateTypeSteps => 'Daily steps (rolling week)';

  @override
  String get goalCreateValidationMissing =>
      'Give the goal a name and at least one criterion.';

  @override
  String get goalDetailTimelineTitle => 'Interactions';

  @override
  String get habitActiveFromLabel => 'Start date';

  @override
  String get habitArchivedLabel => 'Archived';

  @override
  String get habitCategoryHint => 'Select a category';

  @override
  String get habitCategoryLabel => 'Category';

  @override
  String get habitDeleteQuestion => 'Do you want to delete this habit?';

  @override
  String get habitEditorBack => 'Back';

  @override
  String get habitPriorityLabel => 'Priority';

  @override
  String habitReflectInGoal(String goal) {
    return 'Reflect on this day in $goal';
  }

  @override
  String get habitsCompletedHeader => 'Completed';

  @override
  String get habitsFilterAll => 'All';

  @override
  String get habitsFilterCompleted => 'Done';

  @override
  String get habitsFilterOpenNow => 'Due';

  @override
  String get habitsFilterPendingLater => 'Later';

  @override
  String get habitShowAlertAtLabel => 'Show alert at';

  @override
  String get habitShowFromLabel => 'Show from';

  @override
  String get habitsOpenHeader => 'Due now';

  @override
  String get habitsPendingLaterHeader => 'Later today';

  @override
  String get inferenceProfileSkillAnalyzeImage => 'Analyse Image';

  @override
  String get inferenceProfileSkillAnalyzeImageTaskContext =>
      'Analyse Image (Task Context)';

  @override
  String get inferenceProfileSkillSummarizeRecording => 'Summarise Recording';

  @override
  String get journalCopyImageLabel => 'Copy image';

  @override
  String get journalDateFromLabel => 'Date from:';

  @override
  String get journalDateInvalid => 'Invalid Date Range';

  @override
  String get journalDateNowButton => 'Now';

  @override
  String get journalDateSaveButton => 'Save';

  @override
  String get journalDateToLabel => 'Date to:';

  @override
  String get journalDeleteHint => 'Delete entry';

  @override
  String get journalDeleteQuestion =>
      'Do you want to delete this journal entry?';

  @override
  String get journalDurationLabel => 'Duration';

  @override
  String get journalHideMapHint => 'Hide map';

  @override
  String get journalLinkedFromLabel => 'Linked from:';

  @override
  String get journalLinkFromHint => 'Link from';

  @override
  String get journalLinkToHint => 'Link to';

  @override
  String get journalPrivateTooltip => 'private only';

  @override
  String get journalSearchHint => 'Search journal…';

  @override
  String get journalShowMapHint => 'Show map';

  @override
  String get journalToggleFlaggedTitle => 'Flagged';

  @override
  String get journalTogglePrivateTitle => 'Private';

  @override
  String get journalToggleStarredTitle => 'Favourite';

  @override
  String get journalUnlinkHint => 'Unlink';

  @override
  String get journalUnlinkQuestion =>
      'Are you sure you want to unlink this entry?';

  @override
  String get maintenanceDeleteEditorDb => 'Delete editor drafts database';

  @override
  String get maintenanceDeleteEditorDbDescription =>
      'Delete editor drafts database';

  @override
  String get maintenanceDeleteSyncDb => 'Delete sync database';

  @override
  String get maintenanceDeleteSyncDbDescription => 'Delete sync database';

  @override
  String get maintenancePurgeDeleted => 'Purge deleted items';

  @override
  String get maintenancePurgeDeletedDescription =>
      'Purge all deleted items permanently';

  @override
  String get maintenanceRecreateFts5 => 'Recreate full-text index';

  @override
  String get maintenanceRecreateFts5Description =>
      'Recreate full-text search index';

  @override
  String get maintenanceSyncDefinitions =>
      'Sync measurables, dashboards, habits, categories, AI settings';

  @override
  String get maintenanceSyncDefinitionsDescription =>
      'Sync measurables, dashboards, habits, categories, and AI settings';

  @override
  String get measurableDeleteQuestion =>
      'Do you want to delete this measurable data type?';

  @override
  String get measurableNotFound => 'Measurable not found';

  @override
  String get navTabTitleCalendar => 'DailyOS';

  @override
  String get navTabTitleHabits => 'Habits';

  @override
  String get navTabTitleInsights => 'Insights';

  @override
  String get navTabTitleJournal => 'Logbook';

  @override
  String get navTabTitleSettings => 'Settings';

  @override
  String get navTabTitleTasks => 'Tasks';

  @override
  String get outboxMonitorLabelError => 'error';

  @override
  String get outboxMonitorLabelPending => 'pending';

  @override
  String get outboxMonitorLabelSent => 'sent';

  @override
  String get outboxMonitorNoAttachment => 'no attachment';

  @override
  String get outboxMonitorRetries => 'retries';

  @override
  String get outboxMonitorRetry => 'retry';

  @override
  String get relationshipCadenceOnTrack => 'On track';

  @override
  String relationshipDueDay(String day) {
    return 'Due $day';
  }

  @override
  String get relationshipJustAdded => 'Just added';

  @override
  String get saveLabel => 'Save';

  @override
  String get searchHint => 'Search…';

  @override
  String get selectColor => 'Select a colour';

  @override
  String get sessionRatingEnergyQuestion => 'How energised did you feel?';

  @override
  String get settingsAboutAppInformation => 'App Information';

  @override
  String get settingsAboutAppTagline => 'Your Personal Journal';

  @override
  String get settingsAboutBuildType => 'Build Type';

  @override
  String get settingsAboutJournalEntries => 'Journal Entries';

  @override
  String get settingsAboutPlatform => 'Platform';

  @override
  String get settingsAboutTitle => 'About Lotti';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutYourData => 'Your Data';

  @override
  String get settingsAdvancedMaintenanceSubtitle =>
      'Perform maintenance tasks to optimise application performance';

  @override
  String get settingsAdvancedTitle => 'Advanced Settings';

  @override
  String get settingsCategoriesEmptyStateHint =>
      'Create a category to organise your entries';

  @override
  String get settingsCelebrationsCustomizeTitle => 'Customise';

  @override
  String get settingsCelebrationsCustomizeTooltip => 'Customise this style';

  @override
  String get settingsCelebrationsKnobClearCenter => 'Centre gap';

  @override
  String get settingsLabelsColorHeading => 'Colour';

  @override
  String get settingsLabelsSubtitle => 'Organise tasks with coloured labels';

  @override
  String get settingsSyncConflictsSubtitle =>
      'Resolve synchronisation conflicts to ensure data consistency';

  @override
  String get settingsSystemHealthSubtitle =>
      'Analyse recent logs and copy a shareable report';

  @override
  String get systemHealthDomainsDescription =>
      'The domains switched on here are the ones analysed, the same setting that decides what gets logged. Slow queries are included when slow-query logging is on.';
}
