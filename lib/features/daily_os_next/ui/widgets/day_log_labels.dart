import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/listen_data.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

IconData dayLogIcon(DayLogKind kind) => switch (kind) {
  .recording => LottiIcons.mic,
  .time => LottiIcons.timer,
  .photo => LottiIcons.image,
  .video => LottiIcons.video,
  .note => LottiIcons.note,
  .listening => LottiIcons.music,
};

String dayLogKind(BuildContext context, DayLogKind kind) => switch (kind) {
  .recording => context.messages.eventsVoiceNote,
  .time => context.messages.eventsTimelineTimeRecording,
  .photo => context.messages.eventsTimelinePhoto,
  .video => context.messages.entryTypeLabelJournalVideo,
  .note => context.messages.eventsTimelineNote,
  .listening => context.messages.entryTypeLabelListen,
};

/// The task an entry is on, or else what kind of entry it is.
String dayLogTitle(BuildContext context, DayLogEntry entry) =>
    entry.task?.data.title ??
    (entry.listens.isEmpty
        ? dayLogKind(context, entry.kind)
        : listenCounts(context.messages, entry.listens));

/// "12 songs · 1 episode".
String listenCounts(AppLocalizations messages, List<ListenEntry> listens) {
  final episodes = listens.where((it) => it.data.isEpisode).length;
  final songs = listens.length - episodes;
  return [
    if (songs > 0) messages.listenSongCount(songs),
    if (episodes > 0) messages.listenEpisodeCount(episodes),
  ].join(' · ');
}

/// What tells it from others of its kind: its task, or how its words begin.
String dayLogGist(BuildContext context, DayLogEntry entry) =>
    entry.task == null && entry.words.isNotEmpty && entry.listens.isEmpty
    ? entry.words.split('\n').first
    : dayLogTitle(context, entry);
